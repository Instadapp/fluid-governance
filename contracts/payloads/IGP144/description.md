# Upgrade the Liquidity Layer Modules to Roll Out the DEX v1 Fix

## Summary

This proposal rolls out the fix for **DEX v1**. The DEX v1 smart debt pools are currently paused. The fix is rolled out through an upgrade of the **Liquidity Layer** modules, in six actions on mainnet: the rollback module is replaced and rollbacks are registered (1), the Admin module (2) and the User module (3) are upgraded, the token configs are updated (4), the token auth is replaced (5) and the old DexV2 and Money Market proxies are restricted and paused at the Liquidity Layer (6).

## Code Changes

All calls go to the Liquidity Layer proxy [0x52Aa899454998Be5b000Ad077a46Bbe360F4e497](https://etherscan.io/address/0x52Aa899454998Be5b000Ad077a46Bbe360F4e497).

The four new addresses are set on the payload by the Team Multisig. They can be changed only within 24 hours of the payload deployment and can be locked earlier.

| New address | Value |
| --- | --- |
| New rollback module | [0xf7401a25E05D04c88cAd7cff08BC196e897a8423](https://etherscan.io/address/0xf7401a25E05D04c88cAd7cff08BC196e897a8423) |
| New Admin module | [0x9a6a7B532041765F83b7421C19430BE5865e5252](https://etherscan.io/address/0x9a6a7B532041765F83b7421C19430BE5865e5252) |
| New User module | [0xbAbdde2060797e135B79616920cA350AD7c88e94](https://etherscan.io/address/0xbAbdde2060797e135B79616920cA350AD7c88e94) |
| New token auth | [0x2120c7a09AA9D0931a865502D04ff2958C4a20a0](https://etherscan.io/address/0x2120c7a09AA9D0931a865502D04ff2958C4a20a0) |

### Action 1: Replace the Rollback Module and Register Rollbacks

| Step | Call |
| --- | --- |
| Remove the old rollback module | `removeImplementation(0x463874c5A102ceEa919D63f748a433304D1bd1c0)` |
| Add the new rollback module | `addImplementation(newRollbackModule, sigs)` with 11 function selectors |
| Cancel pending rollbacks, if registered | `cancelRollbackImplementation` for `0xea78faBC13D603895FE9efe8BB4A4F2c56e5698E` and `0x4bDC8816F2f56914B66EbF3786D78872D3a73Ab7` |
| Register the Admin module rollback | `registerRollbackImplementation(0x20ad698963BCc194dd3b5A0b5458ac3c52dE9C56, newAdminModule)` |
| Register the User module rollback | `registerRollbackImplementation(0x6a887dad0852b1A8fa5429FB9c7F83a943469F06, newUserModule)` |

### Action 2: Upgrade the Admin Module

| Step | Call |
| --- | --- |
| Remove the old Admin module | `removeImplementation(0x20ad698963BCc194dd3b5A0b5458ac3c52dE9C56)` |
| Add the new Admin module | `addImplementation(newAdminModule, sigs)` with 21 function selectors |

### Action 3: Upgrade the User Module

| Step | Call |
| --- | --- |
| Remove the old User module | `removeImplementation(0x6a887dad0852b1A8fa5429FB9c7F83a943469F06)` |
| Add the new User module | `addImplementation(newUserModule, sigs)` with 2 function selectors |

### Action 4: Update the Token Configs

`updateTokenConfigs` is called once with the following 43 entries. With the new Admin module, the third config value is the minimum operate amount exponent.

| Token | Address | fee | minimum operate amount exponent | maxUtilization |
| --- | --- | --- | --- | --- |
| ETH | [0xEeeeeEeeeEeEeeEeEeEeeEEEeeeeEeeeeeeeEEeE](https://etherscan.io/address/0xEeeeeEeeeEeEeeEeEeEeeEEEeeeeEeeeeeeeEEeE) | 1000 | 0 | 10000 |
| wstETH | [0x7f39C581F595B53c5cb19bD0b3f8dA6c935E2Ca0](https://etherscan.io/address/0x7f39C581F595B53c5cb19bD0b3f8dA6c935E2Ca0) | 1000 | 0 | 9500 |
| USDC | [0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48](https://etherscan.io/address/0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48) | 1000 | 4 | 10000 |
| USDT | [0xdAC17F958D2ee523a2206206994597C13D831ec7](https://etherscan.io/address/0xdAC17F958D2ee523a2206206994597C13D831ec7) | 1000 | 4 | 10000 |
| weETH | [0xCd5fE23C85820F7B72D0926FC9b05b43E359b7ee](https://etherscan.io/address/0xCd5fE23C85820F7B72D0926FC9b05b43E359b7ee) | 1000 | 0 | 10000 |
| sUSDe | [0x9D39A5DE30e57443BfF2A8307A4256c8797A3497](https://etherscan.io/address/0x9D39A5DE30e57443BfF2A8307A4256c8797A3497) | 1000 | 16 | 10000 |
| WBTC | [0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599](https://etherscan.io/address/0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599) | 1000 | 0 | 10000 |
| weETHs | [0x917ceE801a67f933F2e6b33fC0cD1ED2d5909D88](https://etherscan.io/address/0x917ceE801a67f933F2e6b33fC0cD1ED2d5909D88) | 1000 | 0 | 10000 |
| cbBTC | [0xcbB7C0000aB88B473b1f5aFd9ef808440eed33Bf](https://etherscan.io/address/0xcbB7C0000aB88B473b1f5aFd9ef808440eed33Bf) | 1000 | 0 | 10000 |
| GHO | [0x40D16FC0246aD3160Ccc09B8D0D3A2cD28aE6C2f](https://etherscan.io/address/0x40D16FC0246aD3160Ccc09B8D0D3A2cD28aE6C2f) | 1000 | 16 | 10000 |
| sUSDS | [0xa3931d71877C0E7a3148CB7Eb4463524FEc27fbD](https://etherscan.io/address/0xa3931d71877C0E7a3148CB7Eb4463524FEc27fbD) | 1000 | 16 | 10000 |
| USDe | [0x4c9EDD5852cd905f086C759E8383e09bff1E68B3](https://etherscan.io/address/0x4c9EDD5852cd905f086C759E8383e09bff1E68B3) | 1000 | 16 | 10000 |
| LBTC | [0x8236a87084f8B84306f72007F36F2618A5634494](https://etherscan.io/address/0x8236a87084f8B84306f72007F36F2618A5634494) | 1000 | 0 | 10000 |
| eBTC | [0x657e8C867D8B37dCC18fA4Caead9C45EB088C642](https://etherscan.io/address/0x657e8C867D8B37dCC18fA4Caead9C45EB088C642) | 1000 | 0 | 10000 |
| FLUID | [0x6f40d4A6237C257fff2dB00FA0510DeEECd303eb](https://etherscan.io/address/0x6f40d4A6237C257fff2dB00FA0510DeEECd303eb) | 1000 | 0 | 10000 |
| rsETH | [0xA1290d69c65A6Fe4DF752f95823fae25cB99e5A7](https://etherscan.io/address/0xA1290d69c65A6Fe4DF752f95823fae25cB99e5A7) | 1000 | 0 | 10000 |
| mETH | [0xd5F7838F5C461fefF7FE49ea5ebaF7728bB0ADfa](https://etherscan.io/address/0xd5F7838F5C461fefF7FE49ea5ebaF7728bB0ADfa) | 1000 | 0 | 10000 |
| tBTC | [0x18084fbA666a33d37592fA2633fD49a74DD93a88](https://etherscan.io/address/0x18084fbA666a33d37592fA2633fD49a74DD93a88) | 1000 | 0 | 10000 |
| USDS | [0xdC035D45d973E3EC169d2276DDab16f1e407384F](https://etherscan.io/address/0xdC035D45d973E3EC169d2276DDab16f1e407384F) | 1000 | 16 | 10000 |
| USR | [0x66a1E37c9b0eAddca17d3662D6c05F4DECf3e110](https://etherscan.io/address/0x66a1E37c9b0eAddca17d3662D6c05F4DECf3e110) | 1000 | 16 | 10000 |
| deUSD | [0x15700B564Ca08D9439C58cA5053166E8317aa138](https://etherscan.io/address/0x15700B564Ca08D9439C58cA5053166E8317aa138) | 1000 | 16 | 10000 |
| ezETH | [0xbf5495Efe5DB9ce00f80364C8B423567e58d2110](https://etherscan.io/address/0xbf5495Efe5DB9ce00f80364C8B423567e58d2110) | 1000 | 0 | 10000 |
| USD0 | [0x73A15FeD60Bf67631dC6cd7Bc5B6e8da8190aCF5](https://etherscan.io/address/0x73A15FeD60Bf67631dC6cd7Bc5B6e8da8190aCF5) | 1000 | 16 | 10000 |
| fxUSD | [0x085780639CC2cACd35E474e71f4d000e2405d8f6](https://etherscan.io/address/0x085780639CC2cACd35E474e71f4d000e2405d8f6) | 1000 | 16 | 10000 |
| BOLD | [0xb01dd87B29d187F3E3a4Bf6cdAebfb97F3D9aB98](https://etherscan.io/address/0xb01dd87B29d187F3E3a4Bf6cdAebfb97F3D9aB98) | 1000 | 16 | 10000 |
| wstUSR | [0x1202F5C7b4B9E47a1A484E8B270be34dbbC75055](https://etherscan.io/address/0x1202F5C7b4B9E47a1A484E8B270be34dbbC75055) | 1000 | 16 | 10000 |
| RLP | [0x4956b52aE2fF65D74CA2d61207523288e4528f96](https://etherscan.io/address/0x4956b52aE2fF65D74CA2d61207523288e4528f96) | 1000 | 16 | 10000 |
| PAXG | [0x45804880De22913dAFE09f4980848ECE6EcbAf78](https://etherscan.io/address/0x45804880De22913dAFE09f4980848ECE6EcbAf78) | 1000 | 0 | 10000 |
| XAUt | [0x68749665FF8D2d112Fa859AA293F07A622782F38](https://etherscan.io/address/0x68749665FF8D2d112Fa859AA293F07A622782F38) | 1000 | 0 | 10000 |
| iUSD | [0x48f9e38f3070AD8945DFEae3FA70987722E3D89c](https://etherscan.io/address/0x48f9e38f3070AD8945DFEae3FA70987722E3D89c) | 1000 | 16 | 10000 |
| USDtb | [0xC139190F447e929f090Edeb554D95AbB8b18aC1C](https://etherscan.io/address/0xC139190F447e929f090Edeb554D95AbB8b18aC1C) | 1000 | 16 | 10000 |
| csUSDL | [0xbEeFc011e94f43b8B7b455eBaB290C7Ab4E216f1](https://etherscan.io/address/0xbEeFc011e94f43b8B7b455eBaB290C7Ab4E216f1) | 1000 | 16 | 10000 |
| syrupUSDC | [0x80ac24aA929eaF5013f6436cdA2a7ba190f5Cc0b](https://etherscan.io/address/0x80ac24aA929eaF5013f6436cdA2a7ba190f5Cc0b) | 1000 | 4 | 10000 |
| syrupUSDT | [0x356B8d89c1e1239Cbbb9dE4815c39A1474d5BA7D](https://etherscan.io/address/0x356B8d89c1e1239Cbbb9dE4815c39A1474d5BA7D) | 1000 | 4 | 10000 |
| jrUSDe | [0xC58D044404d8B14e953C115E67823784dEA53d8F](https://etherscan.io/address/0xC58D044404d8B14e953C115E67823784dEA53d8F) | 1000 | 16 | 10000 |
| srUSDe | [0x3d7d6fdf07EE548B939A80edbc9B2256d0cdc003](https://etherscan.io/address/0x3d7d6fdf07EE548B939A80edbc9B2256d0cdc003) | 1000 | 16 | 10000 |
| osETH | [0xf1C9acDc66974dFB6dEcB12aA385b9cD01190E38](https://etherscan.io/address/0xf1C9acDc66974dFB6dEcB12aA385b9cD01190E38) | 1000 | 0 | 10000 |
| reUSD | [0x5086bf358635B81D8C47C66d1C8b9E567Db70c72](https://etherscan.io/address/0x5086bf358635B81D8C47C66d1C8b9E567Db70c72) | 1000 | 16 | 10000 |
| PST | [0x22aE3D9a738471f405169Af055d31c687087d4c7](https://etherscan.io/address/0x22aE3D9a738471f405169Af055d31c687087d4c7) | 1000 | 4 | 10000 |
| USDai | [0x0A1a1A107E45b7Ced86833863f482BC5f4ed82EF](https://etherscan.io/address/0x0A1a1A107E45b7Ced86833863f482BC5f4ed82EF) | 1000 | 16 | 10000 |
| sUSDai | [0x0B2b2B2076d95dda7817e785989fE353fe955ef9](https://etherscan.io/address/0x0B2b2B2076d95dda7817e785989fE353fe955ef9) | 1000 | 16 | 10000 |
| USDat | [0x23238f20b894f29041f48D88eE91131C395Aaa71](https://etherscan.io/address/0x23238f20b894f29041f48D88eE91131C395Aaa71) | 1000 | 4 | 10000 |
| trUSD | [0xd0580192E98eA6CEB9c7b6191Ed2E27560911697](https://etherscan.io/address/0xd0580192E98eA6CEB9c7b6191Ed2E27560911697) | 1000 | 0 | 10000 |

### Action 5: Replace the Token Auth

| Step | Call |
| --- | --- |
| Remove the old token auth | `updateAuths` with `0x3C27B24E9d7f3F5B9B4914A430C34ac8f8B27006` set to `false` |
| Add the new token auth | `updateAuths` with `newTokenAuth` set to `true` |

### Action 6: Restrict and Pause the Old DexV2 and Money Market Proxies at the Liquidity Layer

| Protocol | Address |
| --- | --- |
| Old DexV2 proxy | [0x4E42f9e626FAcDdd97EDFA537AA52C5024448625](https://etherscan.io/address/0x4E42f9e626FAcDdd97EDFA537AA52C5024448625) |
| Old Money Market proxy | [0xe3B7e3f4da603FC40fD889caBdEe30a4cf15DD34](https://etherscan.io/address/0xe3B7e3f4da603FC40fD889caBdEe30a4cf15DD34) |

For each proxy, for ETH, USDC, USDT, WBTC and cbBTC:

| Step | Call | Effect |
| --- | --- | --- |
| Borrow | `setBorrowProtocolLimitsPaused` | Debt ceiling `10 / 20` (dust), expansion 0.01% over max duration |
| Supply | `setSupplyProtocolLimitsPaused` | Base withdrawal limit `10` (dust), expansion 0.01% over max duration |
| Pause supply | `LIQUIDITY.pauseUserSupply(proxy, tokens, true, true)` | Supply and withdraw paused for all five tokens |
| Pause borrow | `LIQUIDITY.pauseUserBorrow(proxy, tokens, true, true)` | Borrow and payback paused for all five tokens |

## Conclusion

IGP-144 upgrades the Liquidity Layer rollback, Admin and User modules, updates the token configs and replaces the token auth to roll out the fix for DEX v1, whose smart debt pools are currently paused. It also restricts and pauses the old DexV2 and Money Market proxies at the Liquidity Layer.
