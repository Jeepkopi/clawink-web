// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// ClawInk V6 untuk BNB Smart Chain: token langsung diperdagangkan di PancakeSwap v3.
// Bedanya dengan ClawInkV6.sol: bentuk slot0 pool PancakeSwap, dan WBNB dibaca dari PancakeSwap.
// Seluruh suplai menjadi likuiditas yang terkunci selamanya.
// Fee swap 1%: PancakeSwap mengambil 32% darinya, sisanya dibagi dua pembuat token dan platform.

interface IPositionManager {
    function WETH9() external view returns (address);

    struct MintParams {
        address token0;
        address token1;
        uint24 fee;
        int24 tickLower;
        int24 tickUpper;
        uint256 amount0Desired;
        uint256 amount1Desired;
        uint256 amount0Min;
        uint256 amount1Min;
        address recipient;
        uint256 deadline;
    }

    struct CollectParams {
        uint256 tokenId;
        address recipient;
        uint128 amount0Max;
        uint128 amount1Max;
    }

    function createAndInitializePoolIfNecessary(address token0, address token1, uint24 fee, uint160 sqrtPriceX96)
        external payable returns (address pool);

    function mint(MintParams calldata params)
        external payable returns (uint256 tokenId, uint128 liquidity, uint256 amount0, uint256 amount1);

    function collect(CollectParams calldata params)
        external payable returns (uint256 amount0, uint256 amount1);
}

interface IPool {
    function slot0() external view returns (uint160, int24, uint16, uint16, uint16, uint32, bool);
}

interface IERC20Min {
    function transfer(address to, uint256 value) external returns (bool);
    function balanceOf(address owner) external view returns (uint256);
}

// ERC-20 biasa: suplai tetap, tanpa pemilik, tanpa pajak, tidak bisa dicetak lagi
contract ClawToken {
    string public name;
    string public symbol;
    uint8 public constant decimals = 18;
    uint256 public constant totalSupply = 1_000_000_000 ether;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    constructor(string memory _name, string memory _symbol) {
        name = _name;
        symbol = _symbol;
        balanceOf[msg.sender] = totalSupply;
        emit Transfer(address(0), msg.sender, totalSupply);
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        _move(msg.sender, to, amount);
        return true;
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        uint256 allowed = allowance[from][msg.sender];
        if (allowed != type(uint256).max) allowance[from][msg.sender] = allowed - amount;
        _move(from, to, amount);
        return true;
    }

    function _move(address from, address to, uint256 amount) private {
        require(to != address(0), "bad to");
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
    }
}

// Pabrik sekaligus pengunci likuiditas. Posisi Uniswap dipegang kontrak ini,
// dan sengaja TIDAK ADA fungsi untuk menarik likuiditas atau memindahkan posisi.
contract ClawInkFactoryBSC {
    struct Launch {
        address creator;
        address pool;
        uint256 positionId;
    }

    uint24 public constant POOL_FEE = 10000; // 1%
    // Harga awal sekitar 0,000000001 ETH per token (nilai seluruh suplai sekitar 1 BNB)
    int24 private constant START_TICK = 207200;
    int24 private constant MAX_TICK = 887200;
    uint160 private constant SQRT_AT_MINUS_START = 2510809139091789284100322;
    uint160 private constant SQRT_AT_PLUS_START = 2500031419217008302293562112940196;
    address private constant BURN = 0x000000000000000000000000000000000000dEaD;

    address public immutable feeCollector;
    IPositionManager public immutable positionManager;
    address public immutable weth;

    address[] public allTokens;
    mapping(address => Launch) public launches;

    event TokenCreated(address indexed token, string name, string symbol, address indexed creator, address pool);
    event FeesCollected(address indexed token, uint256 wethAmount, uint256 tokenAmount);

    constructor(address _positionManager) {
        require(_positionManager.code.length > 0, "bad config");
        positionManager = IPositionManager(_positionManager);
        // Di BSC ini WBNB. Nama "weth" dipertahankan supaya website-nya sama.
        address wrapped = IPositionManager(_positionManager).WETH9();
        require(wrapped.code.length > 0, "bad config");
        weth = wrapped;
        feeCollector = msg.sender;
    }

    // salt: angka acak apa saja. Kalau gagal dengan "bad price", ulangi dengan salt lain.
    function createToken(string memory name, string memory symbol, bytes32 salt) external returns (address) {
        bytes32 finalSalt = keccak256(abi.encode(msg.sender, salt, block.prevrandao));
        address token = address(new ClawToken{salt: finalSalt}(name, symbol));

        (address pool, uint256 positionId) = _addLiquidity(token);

        launches[token] = Launch(msg.sender, pool, positionId);
        allTokens.push(token);
        emit TokenCreated(token, name, symbol, msg.sender, pool);
        return token;
    }

    // Boleh dipanggil siapa saja. Uangnya hanya bisa pergi ke pembuat token dan platform.
    function collectFees(address token) external {
        Launch memory info = launches[token];
        require(info.creator != address(0), "unknown token");

        (uint256 amount0, uint256 amount1) = positionManager.collect(
            IPositionManager.CollectParams(info.positionId, address(this), type(uint128).max, type(uint128).max)
        );
        (uint256 wethAmount, uint256 tokenAmount) = token < weth ? (amount1, amount0) : (amount0, amount1);

        _split(weth, info.creator, wethAmount);
        _split(token, info.creator, tokenAmount);
        emit FeesCollected(token, wethAmount, tokenAmount);
    }

    function getTokenCount() external view returns (uint256) {
        return allTokens.length;
    }

    function _addLiquidity(address token) private returns (address pool, uint256 positionId) {
        bool tokenIsFirst = token < weth;
        IPositionManager.MintParams memory p;
        p.token0 = tokenIsFirst ? token : weth;
        p.token1 = tokenIsFirst ? weth : token;
        p.fee = POOL_FEE;
        p.tickLower = tokenIsFirst ? -START_TICK : -MAX_TICK;
        p.tickUpper = tokenIsFirst ? MAX_TICK : START_TICK;
        if (tokenIsFirst) p.amount0Desired = ClawToken(token).totalSupply();
        else p.amount1Desired = ClawToken(token).totalSupply();
        p.recipient = address(this);
        p.deadline = block.timestamp;

        uint160 price = tokenIsFirst ? SQRT_AT_MINUS_START : SQRT_AT_PLUS_START;
        pool = positionManager.createAndInitializePoolIfNecessary(p.token0, p.token1, POOL_FEE, price);
        // Tolak kalau ada yang lebih dulu membuat pool dengan harga lain
        (uint160 current, , , , , , ) = IPool(pool).slot0();
        require(current == price, "bad price");

        ClawToken(token).approve(address(positionManager), type(uint256).max);
        (positionId, , , ) = positionManager.mint(p);

        // Sisa pembulatan dibuang
        uint256 dust = ClawToken(token).balanceOf(address(this));
        if (dust > 0) ClawToken(token).transfer(BURN, dust);
    }

    function _split(address asset, address creator, uint256 amount) private {
        if (amount == 0) return;
        uint256 half = amount / 2;
        if (half > 0) require(IERC20Min(asset).transfer(creator, half), "transfer failed");
        require(IERC20Min(asset).transfer(feeCollector, amount - half), "transfer failed");
    }
}
