# Set Launch Limits for the DexV2 and Money Market, Add the Dust Debt Auth, Widen the cbBTC Oracle Deviation Bound and the LBTC DEX Ranges

## Summary

This proposal sets the public launch limits on the Liquidity Layer for the **DexV2** proxy and the **Money Market** proxy on Ethereum. For **ETH**, **USDC**, **USDT**, **WBTC**, **cbBTC** and **wstETH** on both proxies, it sets a **$5M** base withdrawal limit and a **$5M** base borrow limit, with borrow ceilings of **$30M** (ETH, USDC, USDT, wstETH), **$15M** (WBTC) and **$5M** (cbBTC). Limits expand by **50%** every **6 hours**. On the DexV2 proxy it also sets a **$5M** base withdrawal limit for **FLUID** (supply only). This replaces the $50k private-beta limits set in IGP-141 and adds cbBTC and wstETH.

It also adds the new **dust debt auth** as a global auth on the **VaultFactory**.

It also widens the **cbBTC** deviation bound on OracleV2 from 2% to 3% and the ranges of the **LBTC-cbBTC** and **WBTC-LBTC** DEXs.

## Code Changes

### Action 1: Launch Limits for the DexV2 and Money Market Proxies

| Protocol | Address |
| --- | --- |
| DexV2 proxy | [0xaBE4D5AA1Bb188f4B5d3a1aE3B8ec5e300A78261](https://etherscan.io/address/0xaBE4D5AA1Bb188f4B5d3a1aE3B8ec5e300A78261) |
| Money Market proxy | [0x92fC6445a6d57fCA94c3B847E80504B95e2D9e2F](https://etherscan.io/address/0x92fC6445a6d57fCA94c3B847E80504B95e2D9e2F) |

For each proxy, mode with interest, expand 50% over 6h on both sides:

| Token | Supply: base withdrawal limit | Borrow: base debt ceiling | Borrow: max debt ceiling |
| --- | --- | --- | --- |
| ETH | $5M | $5M | $30M |
| USDC | $5M | $5M | $30M |
| USDT | $5M | $5M | $30M |
| wstETH | $5M | $5M | $30M |
| WBTC | $5M | $5M | $15M |
| cbBTC | $5M | $5M | $5M |

DexV2 proxy only, supply only (no borrow config), mode with interest, expand 50% over 6h:

| Token | Supply: base withdrawal limit |
| --- | --- |
| FLUID | $5M |

Token amounts are sized at ETH ~$1,520, wstETH ~$1,910, BTC ~$47,000, stablecoins $1 and FLUID ~$1.14 (CoinGecko). At those prices $5M is ~3,289 ETH, ~2,618 wstETH and ~106.4 WBTC / cbBTC; $30M is ~19,737 ETH and ~15,707 wstETH; $15M is ~319.1 WBTC; $5M is ~4.39M FLUID. The token amounts are fixed, so their USD value moves with price until execution.

### Action 2: Add the Dust Debt Auth as a VaultFactory Global Auth

- **VaultFactory**: [0x324c5Dc1fC42c7a4D43d92df1eBA58a54d13Bf2d](https://etherscan.io/address/0x324c5Dc1fC42c7a4D43d92df1eBA58a54d13Bf2d)
- **Method**: `setGlobalAuth(DUST_DEBT_AUTH, true)`, called through the VaultFactory owner contract [0xB031913cB7AD81b8A4Ba412B471c2dA69BEA410B](https://etherscan.io/address/0xB031913cB7AD81b8A4Ba412B471c2dA69BEA410B)
- **Dust debt auth**: TODO

### Action 3: Widen the cbBTC Deviation Bound on OracleV2

- **USD oracle**: [0x643E32D5a39C1B0a483BCF2C5c2c55C4b982ac06](https://etherscan.io/address/0x643E32D5a39C1B0a483BCF2C5c2c55C4b982ac06)

`maxDeviationBPS` goes from 200 to 300 on the four cbBTC operate keys (eMode 0 and 2, collateral and debt).

### Action 4: Widen the LBTC DEX Ranges

| DEX | Side | Current | New |
| --- | --- | --- | --- |
| LBTC-cbBTC (17) [0xc8F989E9B7ECE1b4D092Ae4db7fAF1294146bdA4](https://etherscan.io/address/0xc8F989E9B7ECE1b4D092Ae4db7fAF1294146bdA4) | Upper | 0.10% | 0.01% |
| | Lower | 0.30% | 0.80% |
| WBTC-LBTC (30) [0xe0Cc64Ab3712e2087E1D4AAB6f3A14F120449E5f](https://etherscan.io/address/0xe0Cc64Ab3712e2087E1D4AAB6f3A14F120449E5f) | Upper | 0.50% | 0.80% |
| | Lower | 0.10% | 0.01% |

The new ranges phase in over 4 days. DEX 30 prices LBTC per WBTC, so its values mirror those of DEX 17.

## Description

The DexV2 and Money Market have run on the Liquidity Layer with $50k limits since IGP-141. This proposal moves them to their launch limits and adds cbBTC and wstETH (plus FLUID supply on the DexV2), so both can open to all users. The base limits are available immediately. Above the base, the borrow limit grows with usage, by up to 50% of current borrows over 6 hours, until it reaches each token's ceiling.

TODO: dust debt auth

The Chainlink cbBTC/USD feed updates on 2% moves and BTC/USD on 0.5% moves, so they can sit more than 2% apart without a cbBTC depeg. New borrows and withdrawals on cbBTC vaults then revert. A 3% bound covers both feeds plus a margin.

Since IGP-145 the centers of both LBTC DEXs follow the LBTC redemption rate. LBTC trades about 0.6% below that rate, so both pools are out of range and hold almost only LBTC. The wider ranges bring the market price back inside, with the center unchanged.

## Conclusion

IGP-147 sets $5M base withdrawal and borrow limits for ETH, USDC, USDT, WBTC, cbBTC and wstETH on the DexV2 and Money Market proxies, with borrow ceilings of $30M, $15M and $5M and a 50% / 6h expansion, and a $5M base withdrawal limit for FLUID on the DexV2 proxy. It also adds the dust debt auth as a global auth on the VaultFactory. It widens the OracleV2 cbBTC deviation bound to 3% and the ranges of the LBTC-cbBTC and WBTC-LBTC DEXs over 4 days.
