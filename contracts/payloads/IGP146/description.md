# Remove SOFID Team Multisig Auths, Set SOFID Launch Limits and Restrict Dex V1 Shares

## Summary

This proposal removes the Team Multisig auths on the SOFID-USDC DEX and the SOFID vaults given in IGP-145, sets launch limits for the SOFID protocols ($11M per token on the SOFID-USDC DEX, $8M on fSOFID, $8M base withdrawal and $5M / $10M SOFID borrow on vaults 183 to 191) and reduces or max restricts supply and borrow shares on Dex V1s.

## Code Changes

### Action 1: Remove Team Multisig DEX Auth on the SOFID-USDC DEX

Removes the Team Multisig DEX auth on the SOFID-USDC DEX (DEX 51).

### Action 2: Remove Team Multisig Vault Auth on the SOFID Vaults

Removes the Team Multisig vault auth on the SOFID vaults 183 to 191.

### Action 3: Launch Limits for the SOFID Protocols

Liquidity Layer limits, mode with interest:

| Protocol | Side | Token | Base withdrawal | Base borrow | Max borrow | Expansion |
| --- | --- | --- | --- | --- | --- | --- |
| SOFID-USDC DEX (51) | Smart collateral | SOFID, USDC | $11M each | | | 50% / 1h |
| SOFID-USDC DEX (51) | Smart debt | SOFID, USDC | | $11M each | $11M each | 50% / 1h |
| fSOFID | Supply | SOFID | $8M | | | 50% / 6h |
| SOFID vaults 183 to 191 | Collateral / debt | see below / SOFID | $8M | $5M | $10M | 50% / 6h |

| Vault | Collateral |
| --- | --- |
| 183 | ETH |
| 184 | WBTC |
| 185 | cbBTC |
| 186 | wstETH |
| 187 | weETH |
| 188 | XAUt |
| 189 | PAXG |
| 190 | PST |
| 191 | sUSDai |

The Team Multisig sets the max supply shares on the DEX before Action 1 removes its DEX auth. Token amounts are sized at SOFID, USDC $1, ETH ~$1,510, wstETH ~$1,880, weETH ~$1,670, BTC ~$46,000, XAUt ~$3,640, PAXG ~$3,630, PST ~$1.15 and sUSDai ~$1.13 (CoinGecko).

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

Max restricted to `1` wei:

| DEX | Pair | Side | Current max | Outstanding |
| --- | --- | --- | --- | --- |
| 16 | eBTC-cbBTC | Supply | 88 | 25.0 (~$2.2M) |
| 17 | LBTC-cbBTC | Supply | 160 | 5.0 (~$0.5M) |
| 30 | WBTC-LBTC | Supply | 88 | 10.3 (~$0.9M) |
| 36 | USDe-USDtb | Supply | 12M | 43.8k (~$0.1M) |
| 37 | GHO-USDe | Supply | 10M | 177 |
| 39 | syrupUSDC-USDC | Supply | 10M | 225.3k (~$0.5M) |
| 40 | syrupUSDT-USDT | Supply | 10M | 49.5 |
| 34 | USDC-USDT (concentrated) | Borrow | 5M | 89 |

Shares are 18-decimal. Values are from on-chain DEX storage at block 26657742 and Fluid API share prices on 18 Dec 2026. Where the new max is below outstanding (wstETH-ETH, ETH-osETH and the max restricted DEXes), new supply or borrow is blocked until shares fall under the cap. Existing LPs can still withdraw and debt can still be repaid.

To be defined: USDC-USDT (2), GHO-USDC (4) and GHO-sUSDe (33). GHO-USDC and GHO-sUSDe back vaults with a live Merkl GHO campaign until 7 Jan 2027.

## Description

TODO

## Conclusion

IGP-146 removes the Team Multisig auths on the SOFID-USDC DEX and the SOFID vaults, sets launch limits for the SOFID protocols and reduces or max restricts Dex V1 shares.
