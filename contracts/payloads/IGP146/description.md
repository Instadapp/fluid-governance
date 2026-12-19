# Launch SOFID Protocols, Set the SOFID Rate Curve, Reduce and Max Restrict Dex V1 Caps, Send the Monthly Grant

## Summary

This proposal sets launch limits for the SOFID protocols ($11M supply per token on the supply-only SOFID-USDC DEX, SOFID borrow limits of up to $25M and $8M base withdrawal on vaults 183 to 189, $8M on fSOFID), removes the Team Multisig auths on the DEX and those vaults given in IGP-145, and sets the SOFID rate curve (4.5% at 85% and 6.5% at 93% utilization). It also reduces Dex V1 caps, including USDC-USDT to ~$30M borrow, GHO-USDC to ~$15M supply and ~$12M borrow and USDai-USDC to ~$5M supply with matching Liquidity Layer limits, max restricts the supply or borrow side of Dex V1s that are winding down, and sends the monthly $350k grant tranche (150k USDC, 200k USDT) from the Fluid Reserve to the Team Multisig.

## Code Changes

### Action 1: SOFID-USDC DEX Launch Limits and Team Multisig Auth Removal

- **DEX**: [0xd1DA69Ef7640eCadaE10c4983A747c15c957beEc](https://etherscan.io/address/0xd1DA69Ef7640eCadaE10c4983A747c15c957beEc) (SOFID-USDC, id 51)

The DEX is supply-only (smart collateral, no smart debt).

| Liquidity Layer limit, per token (SOFID and USDC) | New |
| --- | --- |
| Base withdrawal (mode with interest, expand 50% over 1h) | $11M |
| Borrow | Max restricted to 10 / 20 wei, replacing the dust borrow limits from IGP-145, and borrow and payback paused (`pauseUserBorrow`, as in IGP-144) |

Then removes the Team Multisig DEX auth given in IGP-145. Before this proposal executes, the Team Multisig initializes the DEX's smart collateral and sets its max supply shares.

### Action 2: SOFID Vault Launch Limits and Team Multisig Auth Removal

Liquidity Layer limits for vaults 183 to 189, mode with interest, expand 50% over 6h: $8M base withdrawal of the collateral and per-vault SOFID borrow limits:

| Vault | Collateral | SOFID base borrow | SOFID max borrow |
| --- | --- | --- | --- |
| 183 | ETH | $8M | $25M |
| 184 | WBTC | $8M | $12M |
| 185 | cbBTC | $8M | $25M |
| 186 | wstETH | $8M | $25M |
| 187 | weETH | $8M | $12M |
| 188 | XAUt | $4M | $4M |
| 189 | PAXG | $4M | $4M |

Then removes the Team Multisig vault auth on vaults 183 to 189 given in IGP-145. The PST (190) and sUSDai (191) vaults are not launched yet and keep their IGP-145 dust limits and Team Multisig auth.

### Action 3: fSOFID Launch Limits

- **fSOFID**: [0x471B375133f61577002A51E7c4C2479Dd27F771f](https://etherscan.io/address/0x471B375133f61577002A51E7c4C2479Dd27F771f)

$8M base withdrawal, mode with interest, expand 50% over 6h.

Token amounts in Actions 1 to 3 are sized at SOFID and USDC $1, ETH ~$1,570, wstETH ~$1,960, weETH ~$1,740, BTC ~$47,000, XAUt ~$3,640 and PAXG ~$3,630 (CoinGecko).

### Action 4: SOFID Rate Curve

Replaces SOFID's placeholder curve (20% at 50%, 40% at 80%, 100% at max) on the Liquidity Layer:

| Utilization | 0% | 85% (kink 1) | 93% (kink 2) | 100% |
| --- | --- | --- | --- | --- |
| Borrow rate | 0% | 4.5% | 6.5% | 15% |

### Action 5: Reduce Dex V1 Caps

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

#### USDC-USDT DEX (2): Cap and Liquidity Layer Limits

- **DEX**: [0x667701e51B4D1Ca244F17C78F7aB8744B4C99F9B](https://etherscan.io/address/0x667701e51B4D1Ca244F17C78F7aB8744B4C99F9B) (USDC-USDT, id 2, smart debt only)

| Parameter | Current | Outstanding | New |
| --- | --- | --- | --- |
| Max borrow shares | 20M (~$45.8M) | 19.57M (~$44.8M) | 13.1M (~$30.0M) |

Liquidity Layer borrow limits for the DEX, per token (USDC and USDT), mode with interest, expand 50% over 1h:

| Limit | Current (USDC / USDT) | New |
| --- | --- | --- |
| Base borrow | ~$43.86M / ~$43.58M | $20M |
| Max borrow | ~$131.54M / ~$130.81M | $40M |

Outstanding debt (~$44.8M: 32.2M USDC, 12.6M USDT) is above the new cap, so new borrowing through the DEX is blocked until debt falls under ~$30M. Existing positions can still repay and be liquidated. The max borrow leaves room for a fully one-sided pool at the cap. Share value ($2.289 per borrow share) and usage are from the Fluid API on 19 Dec 2026.

#### GHO-USDC DEX (4): Caps and Liquidity Layer Limits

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

#### USDai-USDC DEX (47): Cap and Liquidity Layer Limits

- **DEX**: [0x4653583Be64eB008d7F34cc6023A81C5033e6f70](https://etherscan.io/address/0x4653583Be64eB008d7F34cc6023A81C5033e6f70) (USDai-USDC, id 47, smart collateral only)

| Parameter | Current | Outstanding | New |
| --- | --- | --- | --- |
| Max supply shares | 4.8M (~$9.8M) | 25 (~$51) | 2.45M (~$5.0M) |
| Liquidity Layer base withdrawal, per token (USDai, USDC) | ~$5.0M / ~$5.1M | | $2.5M |

The base withdrawal sits at half the cap, so one 50% expansion covers a fully one-sided pool. Expansion stays at 50% over 1h. Share value ($2.046 per supply share) is from the Fluid API on 19 Dec 2026.

### Action 6: Max Restrict Dex V1s

Max supply or borrow shares set to `1` wei:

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
| 33 | GHO-sUSDe | Supply | 9.6M | 116.6k (~$0.26M) |
| 34 | USDC-USDT (concentrated) | Borrow | 5M | 89 |

Shares are 18-decimal. Values are from on-chain DEX storage at block 26657742 and Fluid API share prices on 18 Dec 2026. Where the new max is below outstanding (wstETH-ETH, ETH-osETH and the max restricted DEXes), new supply or borrow is blocked until shares fall under the cap. Existing LPs can still withdraw and debt can still be repaid.

GHO-sUSDe (33) is the collateral of vault 125, so the vault takes no new collateral after this action.

### Action 7: Send the Monthly Grant

`withdrawFunds` from the Fluid Reserve [0x264786EF916af64a1DB19F513F24a3681734ce92](https://etherscan.io/address/0x264786EF916af64a1DB19F513F24a3681734ce92) to the Team Multisig `0x4F6F977aCDD1177DCD81aB83074855EcB9C2D49e`, memo "FOUNDATION GRANT":

| Token | Amount | ~USD |
| --- | --- | --- |
| USDC | 150,000 | ~$150k |
| USDT | 200,000 | ~$200k |
| **Total** | | **~$350k** |

This is the monthly tranche of the $350,000/month grant approved in IGP-139. Amounts are fixed in token terms. The Reserve already holds enough USDC and USDT (~162.4k USDC and ~276.7k USDT on 19 Dec 2026), so no revenue is collected. It holds too little GHO this month, so the tranche is paid in USDC and USDT only.

## Description

IGP-145 deployed the SOFID protocols at dust limits and gave the Team Multisig auth on the SOFID-USDC DEX and the SOFID vaults to finish their configuration. Actions 1 to 4 open them for launch with their Liquidity Layer limits and the SOFID rate curve, and hand control back to governance by removing those auths. The Team Multisig sets the SOFID-USDC DEX max shares before this proposal executes. The PST and sUSDai SOFID vaults are not launching yet and stay at dust.

Actions 5 and 6 bring Dex V1 caps in line with current use. Caps drop where the Liquidity Layer is short of the borrowed token (ETH, cbBTC) and where pools hold far less than their cap. Pools that are winding down are max restricted. Existing positions stay untouched: LPs can withdraw and borrowers can repay.

Action 7 pays the monthly tranche of the $350,000/month grant approved in IGP-139.

## Conclusion

IGP-146 launches the SOFID-USDC DEX, the SOFID vaults 183 to 189 and fSOFID with their launch limits, removes the Team Multisig auths on the DEX and those vaults, sets the SOFID rate curve, reduces Dex V1 caps with matching Liquidity Layer limits on USDC-USDT, GHO-USDC and USDai-USDC, max restricts Dex V1s that are winding down, and sends the monthly grant tranche to the Team Multisig.