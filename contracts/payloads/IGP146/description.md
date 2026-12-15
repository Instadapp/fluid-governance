# Set Launch Limits for the DexV2 and Money Market, Add the Dust Debt Auth, Remove SOFID Team Multisig Auths and Restrict Dex V1 Shares

## Summary

This proposal sets the public launch limits on the Liquidity Layer for the **DexV2** proxy and the **Money Market** proxy on Ethereum. For **ETH**, **USDC**, **USDT**, **WBTC**, **cbBTC** and **wstETH** on both proxies, it sets a **$5M** base withdrawal limit and a **$5M** base borrow limit, with borrow ceilings of **$30M** (ETH, USDC, USDT, wstETH), **$15M** (WBTC) and **$5M** (cbBTC). Limits expand by **50%** every **6 hours**. On the DexV2 proxy it also sets a **$5M** base withdrawal limit for **FLUID** (supply only). This replaces the $50k private-beta limits set in IGP-141 and adds cbBTC and wstETH.

It also adds the new **dust debt auth** as a global auth on the **VaultFactory**, removes the Team Multisig auths on the SOFID-USDC DEX and the SOFID vaults given in IGP-145, sets launch limits for the SOFID protocols and restricts Dex V1 shares.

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

Token amounts are sized at ETH ~$1,400, wstETH ~$1,750, BTC ~$46,000, stablecoins $1 and FLUID ~$0.92 (CoinGecko). At those prices $5M is ~3,571 ETH, ~2,857 wstETH and ~108.7 WBTC / cbBTC; $30M is ~21,429 ETH and ~17,143 wstETH; $15M is ~326.1 WBTC; $5M is ~5.43M FLUID. The token amounts are fixed, so their USD value moves with price until execution.

### Action 2: Add the Dust Debt Auth as a VaultFactory Global Auth

- **VaultFactory**: [0x324c5Dc1fC42c7a4D43d92df1eBA58a54d13Bf2d](https://etherscan.io/address/0x324c5Dc1fC42c7a4D43d92df1eBA58a54d13Bf2d)
- **Method**: `setGlobalAuth(DUST_DEBT_AUTH, true)`
- **Dust debt auth**: TODO

### Action 3: Remove Team Multisig DEX Auth on the SOFID-USDC DEX

Removes the Team Multisig DEX auth on the SOFID-USDC DEX (DEX 51).

### Action 4: Remove Team Multisig Vault Auth on the SOFID Vaults

Removes the Team Multisig vault auth on the SOFID vaults 183 to 191.

### Action 5: Launch Limits for the SOFID Protocols

TODO

### Action 6: Restrict Max Supply and Borrow Shares on Dex V1s

Restricts max supply shares and max borrow shares on Dex V1s.

## Description

The DexV2 and Money Market have run on the Liquidity Layer with $50k limits since IGP-141. This proposal moves them to their launch limits and adds cbBTC and wstETH (plus FLUID supply on the DexV2), so both can open to all users. The base limits are available immediately. Above the base, the borrow limit grows with usage, by up to 50% of current borrows over 6 hours, until it reaches each token's ceiling.

TODO

## Conclusion

IGP-146 sets $5M base withdrawal and borrow limits for ETH, USDC, USDT, WBTC, cbBTC and wstETH on the DexV2 and Money Market proxies, with borrow ceilings of $30M, $15M and $5M and a 50% / 6h expansion, and a $5M base withdrawal limit for FLUID on the DexV2 proxy. It also adds the dust debt auth as a global auth on the VaultFactory, removes the Team Multisig auths on the SOFID-USDC DEX and the SOFID vaults, sets launch limits for the SOFID protocols and restricts Dex V1 shares.
