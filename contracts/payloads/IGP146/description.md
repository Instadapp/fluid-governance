# Add the Dust Debt Auth as a VaultFactory Global Auth and Remove SOFID Team Multisig Auths

## Summary

This proposal adds the new **dust debt auth** as a global auth on the **VaultFactory**, and removes the Team Multisig auths on the SOFID-USDC DEX and the SOFID vaults given in IGP-145, and sets launch limits for the SOFID protocols.

## Code Changes

### Action 1: Add the Dust Debt Auth as a VaultFactory Global Auth

- **VaultFactory**: [0x324c5Dc1fC42c7a4D43d92df1eBA58a54d13Bf2d](https://etherscan.io/address/0x324c5Dc1fC42c7a4D43d92df1eBA58a54d13Bf2d)
- **Method**: `setGlobalAuth(DUST_DEBT_AUTH, true)`
- **Dust debt auth**: TODO

### Action 2: Remove Team Multisig DEX Auth on the SOFID-USDC DEX

Removes the Team Multisig DEX auth on the SOFID-USDC DEX (DEX 51).

### Action 3: Remove Team Multisig Vault Auth on the SOFID Vaults

Removes the Team Multisig vault auth on the SOFID vaults 183 to 191.

### Action 4: Launch Limits for the SOFID Protocols

TODO

## Description

TODO

## Conclusion

IGP-146 adds the dust debt auth as a global auth on the VaultFactory and removes the Team Multisig auths on the SOFID-USDC DEX and the SOFID vaults, and sets launch limits for the SOFID protocols.
