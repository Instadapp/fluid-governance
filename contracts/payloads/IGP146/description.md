# Remove SOFID Team Multisig Auths, Set SOFID Launch Limits and Rate Curve, Restrict Dex V1 Shares and Reduce GHO-USDC Limits

## Summary

This proposal removes the Team Multisig auths on the SOFID-USDC DEX and the SOFID vaults 183 to 189 given in IGP-145, sets launch limits for the SOFID protocols ($11M per token on the SOFID-USDC DEX, $8M on fSOFID, $8M base withdrawal and SOFID borrow limits of up to $25M on vaults 183 to 189), reduces or max restricts supply and borrow shares on Dex V1s, sets the SOFID rate curve (4.5% at 85% and 6.5% at 93% utilization) and reduces the GHO-USDC DEX caps to ~$15M supply and ~$12M borrow with matching Liquidity Layer limits.

## Code Changes

### Action 1: Remove Team Multisig DEX Auth on the SOFID-USDC DEX

Removes the Team Multisig DEX auth on the SOFID-USDC DEX (DEX 51).

### Action 2: Remove Team Multisig Vault Auth on the SOFID Vaults

Removes the Team Multisig vault auth on the SOFID vaults 183 to 189. The PST (190) and sUSDai (191) vaults are not launched yet and keep their IGP-145 dust limits and Team Multisig auth.

### Action 3: Launch Limits for the SOFID Protocols

Liquidity Layer limits, mode with interest:

| Protocol | Side | Token | Base withdrawal | Base borrow | Max borrow | Expansion |
| --- | --- | --- | --- | --- | --- | --- |
| SOFID-USDC DEX (51) | Smart collateral | SOFID, USDC | $11M each | | | 50% / 1h |
| SOFID-USDC DEX (51) | Smart debt | SOFID, USDC | | $11M each | $11M each | 50% / 1h |
| fSOFID | Supply | SOFID | $8M | | | 50% / 6h |
| SOFID vaults 183 to 189 | Collateral / debt | see below / SOFID | $8M | see below | see below | 50% / 6h |

| Vault | Collateral | SOFID base borrow | SOFID max borrow |
| --- | --- | --- | --- |
| 183 | ETH | $8M | $25M |
| 184 | WBTC | $5M | $10M |
| 185 | cbBTC | $8M | $25M |
| 186 | wstETH | $8M | $25M |
| 187 | weETH | $8M | $12M |
| 188 | XAUt | $5M | $10M |
| 189 | PAXG | $4M | $4M |

The Team Multisig sets the max supply shares on the DEX before Action 1 removes its DEX auth. Token amounts are sized at SOFID, USDC $1, ETH ~$1,570, wstETH ~$1,960, weETH ~$1,740, BTC ~$47,000, XAUt ~$3,640 and PAXG ~$3,630 (CoinGecko).

### Action 4: Reduce or Max Restrict Max Supply and Borrow Shares on Dex V1s

Reduced caps:

| DEX | Pair | Side | Current max | Outstanding | New max |
| --- | --- | --- | --- | --- | --- |
| 1 | wstETH-ETH | Supply | 9,000 (~$27.3M) | 8,760 (~$26.5M) | 7,200 (~$21.8M) |
| 1 | wstETH-ETH | Borrow | 8,100 (~$24.3M) | 7,906 (~$23.7M) | 6,480 (~$19.4M) |
| 3 | WBTC-cbBTC | Borrow | 80 (~$7.2M) | 35.6 (~$3.2M) | 50 (~$4.5M) |
| 43 | ETH-osETH | Supply | 4,560 (~$13.3M) | 3,022 (~$8.8M) | 3,000 (~$8.8M) |
| 15 | sUSDe-USDT | Supply | 40M (~$89.3M) | 90.2k (~$0.2M) | 4.5M (~$10.1M) |
| 18 | USDe-USDT | Supply | 40M (~$86.7M) | 779k (~$1.7M) | 4.6M (~$10.0M) |

wstETH-ETH drops 20% on both sides because ETH liquidity is short, and WBTC-cbBTC borrow drops because cbBTC liquidity is short.

Smart-lending-only DEXes (no vault uses them), supply capped at ~$300k each:

| DEX | Pair | Current max | Outstanding | New max |
| --- | --- | --- | --- | --- |
| 23 | USD0-USDC | 6M (~$12.7M) | 8.1k (~$17k) | 140k (~$296k) |
| 24 | fxUSD-USDC | 6M (~$13.0M) | 11.6k (~$25k) | 140k (~$302k) |
| 35 | iUSD-USDe | 8M (~$16.4M) | 6.7k (~$14k) | 150k (~$307k) |
| 41 | USDe-jrUSDe | 4.8M (~$10.2M) | 1.3k (~$2.7k) | 140k (~$297k) |
| 42 | srUSDe-USDe | 4.8M (~$10.2M) | 243 (~$500) | 140k (~$296k) |
| 49 | USDat-USDC | 4.8M (~$9.7M) | 89 (~$180) | 150k (~$303k) |

Max restricted to `1` wei:

| DEX | Pair | Side | Current max | Outstanding |
| --- | --- | --- | --- | --- |
| 10 | FLUID-ETH (old pool, already paused) | Supply | 1.955M | 8.2 |
| 12 | USDC-ETH | Supply | 500k | 844k (~$0.7M) |
| 12 | USDC-ETH | Borrow | 500k | 122k (~$0.3M) |
| 16 | eBTC-cbBTC | Supply | 88 | 25.0 (~$2.2M) |
| 17 | LBTC-cbBTC | Supply | 160 | 5.0 (~$0.5M) |
| 30 | WBTC-LBTC | Supply | 88 | 10.3 (~$0.9M) |
| 36 | USDe-USDtb | Supply | 12M | 43.8k (~$0.1M) |
| 37 | GHO-USDe | Supply | 10M | 177 |
| 39 | syrupUSDC-USDC | Supply | 10M | 225.3k (~$0.5M) |
| 40 | syrupUSDT-USDT | Supply | 10M | 49.5 |
| 34 | USDC-USDT (concentrated) | Borrow | 5M | 89 |

Shares are 18-decimal. Values are from on-chain DEX storage at block 26657742 and Fluid API share prices on 18 Dec 2026. Where the new max is below outstanding (wstETH-ETH, ETH-osETH and the max restricted DEXes), new supply or borrow is blocked until shares fall under the cap. Existing LPs can still withdraw and debt can still be repaid.

To be defined: USDC-USDT (2) and GHO-sUSDe (33). GHO-sUSDe backs a vault with a live Merkl GHO campaign until 7 Jan 2027. GHO-USDC (4) is covered in Action 6.

### Action 5: SOFID Rate Curve

Replaces SOFID's placeholder curve (20% at 50%, 40% at 80%, 100% at max) on the Liquidity Layer:

| Utilization | 0% | 85% (kink 1) | 93% (kink 2) | 100% |
| --- | --- | --- | --- | --- |
| Borrow rate | 0% | 4.5% | 6.5% | 15% |

### Action 6: Reduce GHO-USDC DEX Caps and Liquidity Layer Limits

- **DEX**: [0xdE632C3a214D5f14C1d8ddF0b92F8BCd188fee45](https://etherscan.io/address/0xdE632C3a214D5f14C1d8ddF0b92F8BCd188fee45) (GHO-USDC, id 4)

| Parameter | Current | Outstanding | New |
| --- | --- | --- | --- |
| Max supply shares | 8.64M (~$19.6M) | 3.12M (~$7.05M) | 6.6M (~$14.9M) |
| Max borrow shares | 21.6M (~$49.8M) | 2.86M (~$6.60M) | 5.2M (~$12.0M) |

Liquidity Layer limits for the DEX, per token (GHO and USDC), mode with interest, expand 50% over 1h:

| Limit | Current (GHO / USDC) | New |
| --- | --- | --- |
| Base withdrawal | ~$11.85M / ~$11.76M | $8M |
| Base borrow | ~$23.98M / ~$23.67M | $7M |
| Max borrow | ~$53.25M / ~$52.57M | $14M |

Base limits sit at about half the caps, so one 50% expansion covers a fully one-sided pool, and the max borrow leaves ~$2M of headroom above the ~$12M borrow cap. Current usage stays below the new base limits (1.88M GHO and 5.17M USDC supplied, 4.84M GHO and 1.76M USDC borrowed). Share values ($2.264 per supply share, $2.304 per borrow share) and usage are from the Fluid API on 19 Dec 2026.

## Description

TODO

## Conclusion

IGP-146 removes the Team Multisig auths on the SOFID-USDC DEX and the SOFID vaults 183 to 189, sets launch limits for the SOFID protocols, reduces or max restricts Dex V1 shares, sets the SOFID rate curve and reduces the GHO-USDC DEX caps and Liquidity Layer limits.
