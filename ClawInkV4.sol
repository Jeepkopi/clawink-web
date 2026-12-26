// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CurveToken {
    string public name;
    string public symbol;
    uint8 public constant decimals = 18;
    uint256 public constant totalSupply = 1_000_000_000 ether;
    uint256 public constant VIRTUAL_RESERVE = 1 ether;

    address public immutable creator;
    address public immutable feeCollector;

    uint256 public reserveBalance;
    uint256 public creatorFees;
    uint256 public platformFees;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    constructor(string memory _name, string memory _symbol, address _creator, address _feeCollector) {
        name = _name;
        symbol = _symbol;
        creator = _creator;
        feeCollector = _feeCollector;
        balanceOf[address(this)] = totalSupply;
        emit Transfer(address(0), address(this), totalSupply);
    }

    function buy(uint256 minTokens) external payable {
        uint256 fee = msg.value / 100;
        uint256 amountIn = msg.value - fee;
        uint256 out = balanceOf[address(this)] * amountIn / (VIRTUAL_RESERVE + reserveBalance + amountIn);
        require(out > 0 && out >= minTokens, "slippage");

        reserveBalance += amountIn;
        _addFee(fee);
        _move(address(this), msg.sender, out);
    }

    function sell(uint256 amount, uint256 minOut) external {
        uint256 gross = (VIRTUAL_RESERVE + reserveBalance) * amount / (balanceOf[address(this)] + amount);
        uint256 fee = gross / 100;
        uint256 out = gross - fee;
        require(out > 0 && out >= minOut, "slippage");

        reserveBalance -= gross;
        _addFee(fee);
        _move(msg.sender, address(this), amount);

        _pay(msg.sender, out);
    }

    function withdrawCreatorFees() external {
        uint256 amount = creatorFees;
        require(amount > 0, "no fees");
        creatorFees = 0;
        _pay(creator, amount);
    }

    function withdrawPlatformFees() external {
        uint256 amount = platformFees;
        require(amount > 0, "no fees");
        platformFees = 0;
        _pay(feeCollector, amount);
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        require(to != address(this) && to != address(0), "bad to");
        _move(msg.sender, to, amount);
        return true;
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        require(to != address(this) && to != address(0), "bad to");
        allowance[from][msg.sender] -= amount;
        _move(from, to, amount);
        return true;
    }

    function _addFee(uint256 fee) private {
        uint256 half = fee / 2;
        creatorFees += half;
        platformFees += fee - half;
    }

    function _pay(address to, uint256 amount) private {
        (bool ok, ) = payable(to).call{value: amount}("");
        require(ok, "send failed");
    }

    function _move(address from, address to, uint256 amount) private {
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
    }
}

contract ClawInkFactory {
    address public immutable feeCollector;
    address[] public allTokens;

    event TokenCreated(address indexed token, string name, string symbol, address indexed creator);

    constructor() {
        feeCollector = msg.sender;
    }

    function createToken(string memory name, string memory symbol) external returns (address) {
        CurveToken token = new CurveToken(name, symbol, msg.sender, feeCollector);
        allTokens.push(address(token));
        emit TokenCreated(address(token), name, symbol, msg.sender);
        return address(token);
    }

    function getTokenCount() external view returns (uint256) {
        return allTokens.length;
    }
}
