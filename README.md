# ClawInk

**Multi-chain token launcher, designed to be fairer for everyone.**

Website: https://clawink.vercel.app/

New to crypto? Start with the step-by-step practice guide: https://clawink.vercel.app/belajar.html

> ⚠️ **Testnet only. Not audited.** Use test money and a practice wallet. Do not use these contracts with real funds.

## How it works

1. Anyone creates a token by choosing a name and a symbol.
2. The full supply (1 billion) goes into a Uniswap v3 pool (PancakeSwap v3 on BSC; our own Uniswap v3 deployment on Robinhood testnet), 1% fee tier, so the token can be traded right away.
3. The liquidity position is held by the factory contract. The contract has no function to withdraw or move it.
4. Trading fees are split 50:50 between the token creator and the platform. Anyone can trigger the payout.

| Network | Creator | Platform | Kept by the DEX |
|---|---|---|---|
| Base, Arbitrum, Robinhood | 0.5% | 0.5% | none |
| BSC | 0.34% | 0.34% | PancakeSwap keeps 0.32% |

## Fairness

- **No free allocation.** The creator buys like everyone else.
- **Locked liquidity.** Nobody can pull it, including us.
- **Fixed supply.** No mint function, no owner, no transfer tax.
- **Selling is never restricted.**

## Features

- Create, buy, and sell from the website
- A page for each token with price, market cap, and a shareable link
- Price chart (line or candles; 1h, 24h, 7d, all) and recent trades, read directly from the pool. Long histories may be shown only in part, because public RPC servers limit how far back they can be read
- Token list, search by name or symbol on the selected network, and search by token address across all four networks (tokens from the current ClawInk contracts only)
- "My tokens" view for creators
- A learn page for first-time users: wallet, test money, connecting, creating and trading
- Optional logo, description, and social links, stored on-chain and editable only by the creator
- Safety check read from the blockchain: locked liquidity, fixed supply, creator wallet balance
- Wallet connection for injected wallets (tested with MetaMask on all four networks and OKX Wallet on Arbitrum Sepolia)
- WalletConnect, to connect from a regular mobile browser (tested with MetaMask on BSC Testnet)
- Five languages: Indonesian, English, Chinese, Spanish, Vietnamese (the last three have not been checked by native speakers)

## Contracts

| Network | Contract | Address |
|---|---|---|
| Base Sepolia | Factory (`ClawInkV6.sol`) | [`0xC5C0f4cC2e7087eA371B5547b9229F68e7f05E42`](https://sepolia.basescan.org/address/0xC5C0f4cC2e7087eA371B5547b9229F68e7f05E42#code) |
| Base Sepolia | Token info (`ClawInkInfo.sol`) | [`0xf44cCa8Db397B4495395b8E910D2534e17f2C394`](https://sepolia.basescan.org/address/0xf44cCa8Db397B4495395b8E910D2534e17f2C394#code) |
| Arbitrum Sepolia | Factory (`ClawInkV6.sol`) | [`0x320E974FFD3c3BaC3A714004Ac119783E8097FBA`](https://sepolia.arbiscan.io/address/0x320E974FFD3c3BaC3A714004Ac119783E8097FBA#code) |
| Arbitrum Sepolia | Token info (`ClawInkInfo.sol`) | [`0xC16a34c9eb0ef1c674116F7D95EcCd8dE1F5527e`](https://sepolia.arbiscan.io/address/0xC16a34c9eb0ef1c674116F7D95EcCd8dE1F5527e#code) |
| BSC Testnet | Factory (`ClawInkBSC.sol`) | [`0x320E974FFD3c3BaC3A714004Ac119783E8097FBA`](https://testnet.bscscan.com/address/0x320E974FFD3c3BaC3A714004Ac119783E8097FBA#code) |
| BSC Testnet | Token info (`ClawInkInfo.sol`) | [`0x4b79DB868B3bf75426dd7DCdEaFe544B39eefE39`](https://testnet.bscscan.com/address/0x4b79DB868B3bf75426dd7DCdEaFe544B39eefE39#code) |
| Robinhood Testnet | Factory (`ClawInkV6.sol`) | [`0x9c57d3d02688d62b02e64f89a4fbeffe7403346e`](https://explorer.testnet.chain.robinhood.com/address/0x9c57d3d02688d62b02e64f89a4fbeffe7403346e?tab=contract) |
| Robinhood Testnet | Token info (`ClawInkInfo.sol`) | [`0xc16a34c9eb0ef1c674116f7d95eccd8de1f5527e`](https://explorer.testnet.chain.robinhood.com/address/0xc16a34c9eb0ef1c674116f7d95eccd8de1f5527e?tab=contract) |

The ClawInk factory and token info contracts are source-verified on the explorers of all four testnets.

### Uniswap v3 on Robinhood testnet

We did not find an official Uniswap v3 deployment on this testnet, so we deployed our own from the published Uniswap packages (`pasang.html`). It is **not** an official Uniswap deployment, and its factory is owned by our practice wallet.

| Contract | Address |
|---|---|
| WETH9 | `0x320e974ffd3c3bac3a714004ac119783e8097fba` |
| UniswapV3Factory | `0x355a640b81462b3c2518a1fac4cd77b9d1211c44` |
| NonfungiblePositionManager | `0x3f0214331af62718b4072e3576da46694e62b7cc` |
| SwapRouter02 | `0x63c32f022f1622777106f23cc281a214ecb1e56d` |
| QuoterV2 | `0x7855c89a9a4477941f3284a6b9d792d860abe4f6` |

`ClawInkV4.sol` is an earlier experiment and is not used by the website. Older contracts from early experiments exist on mainnet. **Do not use them.**

## Known limitations

- The contracts have not been audited.
- A safety check does not guarantee that a token is safe. A creator can use other wallets, and prices can drop sharply.
- Prices are shown in the network's test coin (ETH or tBNB).

## Planned

- Launch protection: a maximum of 2% of supply per wallet during the first 5 minutes, on buys and transfers. Selling stays unrestricted. **Not built yet.** It will slow down hoarding, but cannot stop someone who uses many wallets.
- A security audit before any mainnet launch

## Built with

Solidity, Uniswap v3, PancakeSwap v3, ethers.js, and plain HTML hosted on Vercel.
