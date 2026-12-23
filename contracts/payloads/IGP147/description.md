# Raise SOFID Limits, Widen the cbBTC Oracle Deviation Bound and Widen the LBTC DEX Ranges

## Summary

This proposal raises the supply-side limits for fSOFID, the SOFID-USDC DEX and its smart lending to ~$50M. It also widens the cbBTC deviation bound on OracleV2 from 2% to 3% and the ranges of the LBTC-cbBTC and WBTC-LBTC DEXs.

## Code Changes

### Action 1: Raise SOFID Limits

| Limit | New |
| --- | --- |
| fSOFID base withdrawal | $50M |
| SOFID-USDC DEX (51) base withdrawal, per token | $51M |
| SOFID-USDC DEX (51) max supply shares | 25M (~$50M) |
| SOFID-USDC smart lending base withdrawal at the DEX | 25M shares (~$50M) |

### Action 2: Widen the cbBTC Deviation Bound on OracleV2

- **USD oracle**: [0x643E32D5a39C1B0a483BCF2C5c2c55C4b982ac06](https://etherscan.io/address/0x643E32D5a39C1B0a483BCF2C5c2c55C4b982ac06)

`maxDeviationBPS` goes from 200 to 300 on the four cbBTC operate keys (eMode 0 and 2, collateral and debt).

### Action 3: Widen the LBTC DEX Ranges

| DEX | Side | Current | New |
| --- | --- | --- | --- |
| LBTC-cbBTC (17) [0xc8F989E9B7ECE1b4D092Ae4db7fAF1294146bdA4](https://etherscan.io/address/0xc8F989E9B7ECE1b4D092Ae4db7fAF1294146bdA4) | Upper | 0.10% | 0.01% |
| | Lower | 0.30% | 0.80% |
| WBTC-LBTC (30) [0xe0Cc64Ab3712e2087E1D4AAB6f3A14F120449E5f](https://etherscan.io/address/0xe0Cc64Ab3712e2087E1D4AAB6f3A14F120449E5f) | Upper | 0.50% | 0.80% |
| | Lower | 0.10% | 0.01% |

The new ranges phase in over 4 days. DEX 30 prices LBTC per WBTC, so its values mirror those of DEX 17.

## Description

IGP-146 sets the SOFID launch limits. This proposal raises them so deposits of up to ~$50M can be withdrawn without waiting for limits to expand.

The Chainlink cbBTC/USD feed updates on 2% moves and BTC/USD on 0.5% moves, so they can sit more than 2% apart without a cbBTC depeg. New borrows and withdrawals on cbBTC vaults then revert. A 3% bound covers both feeds plus a margin.

Since IGP-145 the centers of both LBTC DEXs follow the LBTC redemption rate. LBTC trades about 0.6% below that rate, so both pools are out of range and hold almost only LBTC. The wider ranges bring the market price back inside, with the center unchanged.

## Conclusion

IGP-147 raises the SOFID supply-side limits to ~$50M, widens the OracleV2 cbBTC deviation bound to 3% and widens the ranges of the LBTC-cbBTC and WBTC-LBTC DEXs over 4 days.
