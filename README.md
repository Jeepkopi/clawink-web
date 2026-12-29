# ClawInk

**Multi-chain token launcher, designed to be fairer for everyone.**

Website: https://clawink.vercel.app/

> ⚠️ **Testnet only. Not audited.** Use test money and a practice wallet. Do not use these contracts with real funds.

## How it works

1. Anyone creates a token by choosing a name and a symbol.
2. The full supply (1 billion) goes into a Uniswap v3 pool (PancakeSwap v3 on BSC), 1% fee tier, so the token can be traded right away.
3. The liquidity position is held by the factory contract. The contract has no function to withdraw or move it.
4. Trading fees are split 50:50 between the token creator and the platform. Anyone can trigger the payout.

| Network | Creator | Platform | Kept by the DEX |
|---|---|---|---|
| Base, Arbitrum | 0.5% | 0.5% | none |
| BSC | 0.34% | 0.34% | PancakeSwap keeps 0.32% |

## Fairness

- **No free allocation.** The creator buys like everyone else.
- **Locked liquidity.** Nobody can pull it, including us.
- **Fixed supply.** No mint function, no owner, no transfer tax.
- **Selling is never restricted.**

## Features

- Create, buy, and sell from the website
- A page for each token with price, market cap, and a shareable link
- Token list with search
- Optional logo, description, and social links, stored on-chain and editable only by the creator
- Safety check read from the blockchain: locked liquidity, fixed supply, creator wallet balance
- Wallet connection for injected wallets (tested with MetaMask on all three networks and OKX Wallet on Arbitrum Sepolia)
- English and Indonesian

## Contracts

| Network | Contract | Address |
|---|---|---|
| Base Sepolia | Factory (`ClawInkV6.sol`) | [`0xC5C0f4cC2e7087eA371B5547b9229F68e7f05E42`](https://sepolia.basescan.org/address/0xC5C0f4cC2e7087eA371B5547b9229F68e7f05E42#code) |
| Base Sepolia | Token info (`ClawInkInfo.sol`) | [`0xf44cCa8Db397B4495395b8E910D2534e17f2C394`](https://sepolia.basescan.org/address/0xf44cCa8Db397B4495395b8E910D2534e17f2C394#code) |
| Arbitrum Sepolia | Factory (`ClawInkV6.sol`) | [`0x320E974FFD3c3BaC3A714004Ac119783E8097FBA`](https://sepolia.arbiscan.io/address/0x320E974FFD3c3BaC3A714004Ac119783E8097FBA#code) |
| Arbitrum Sepolia | Token info (`ClawInkInfo.sol`) | [`0xC16a34c9eb0ef1c674116F7D95EcCd8dE1F5527e`](https://sepolia.arbiscan.io/address/0xC16a34c9eb0ef1c674116F7D95EcCd8dE1F5527e#code) |
| BSC Testnet | Factory (`ClawInkBSC.sol`) | [`0x320E974FFD3c3BaC3A714004Ac119783E8097FBA`](https://testnet.bscscan.com/address/0x320E974FFD3c3BaC3A714004Ac119783E8097FBA) |
| BSC Testnet | Token info (`ClawInkInfo.sol`) | [`0x4b79DB868B3bf75426dd7DCdEaFe544B39eefE39`](https://testnet.bscscan.com/address/0x4b79DB868B3bf75426dd7DCdEaFe544B39eefE39) |

Base and Arbitrum contracts are source-verified on their explorers. BSC contracts are not verified yet.

`ClawInkV4.sol` is an earlier experiment and is not used by the website. Older contracts from early experiments exist on mainnet. **Do not use them.**

## Known limitations

- The contracts have not been audited.
- A safety check does not guarantee that a token is safe. A creator can use other wallets, and prices can drop sharply.
- Prices are shown in the network's test coin (ETH or tBNB).

## Planned

- Launch protection: a maximum of 2% of supply per wallet during the first 5 minutes, on buys and transfers. Selling stays unrestricted. **Not built yet.** It will slow down hoarding, but cannot stop someone who uses many wallets.
- WalletConnect, to connect from a regular mobile browser
- A security audit before any mainnet launch

## Built with

Solidity, Uniswap v3, PancakeSwap v3, ethers.js, and plain HTML hosted on Vercel.
