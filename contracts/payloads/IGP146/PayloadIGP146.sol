// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.21;
pragma experimental ABIEncoderV2;

import {PayloadIGPPriceHelpers} from "../common/pricehelpers.sol";
import {IFluidDex} from "../common/interfaces/IFluidDex.sol";

/// @notice IGP146: removal of the Team Multisig auths on the SOFID-USDC DEX
///         and the SOFID vaults given in IGP-145, SOFID launch limits, and
///         restricted max supply and borrow shares on Dex V1s.
contract PayloadIGP146 is PayloadIGPPriceHelpers {
    uint256 public constant PROPOSAL_ID = 146;

    uint256 public constant SOFID_USDC_DEX_ID = 51;

    function execute() public virtual override {
        super.execute();

        // Action 1: Remove Team Multisig DEX auth on the SOFID-USDC DEX.
        action1();

        // Action 2: Remove Team Multisig vault auth on the SOFID vaults (vaults 183 to 191).
        action2();

        // Action 3: Launch limits for the SOFID protocols.
        action3();

        // Action 4: Restrict max supply and borrow shares on Dex V1s.
        action4();
    }

    function verifyProposal() public view override {}

    function _PROPOSAL_ID() internal view override returns (uint256) {
        return PROPOSAL_ID;
    }

    /**
     * |
     * |     Proposal Payload Actions      |
     * |__________________________________
     */

    /// @notice Action 1: Remove Team Multisig DEX auth on the SOFID-USDC DEX.
    function action1() internal isActionSkippable(1) {
        DEX_FACTORY.setDexAuth(getDexAddress(SOFID_USDC_DEX_ID), TEAM_MULTISIG, false);
    }

    /// @notice Action 2: Remove Team Multisig vault auth on the SOFID vaults (vaults 183 to 191).
    function action2() internal isActionSkippable(2) {
        for (uint256 vaultId_ = 183; vaultId_ <= 191; ++vaultId_) {
            VAULT_FACTORY_WRAPPER_OWNER.setVaultAuth(getVaultAddress(vaultId_), TEAM_MULTISIG, false);
        }
    }

    /// @notice Action 3: Launch limits for the SOFID protocols.
    function action3() internal isActionSkippable(3) {
        // TODO
    }

    /// @notice Action 4: Restrict max supply and borrow shares on Dex V1s.
    function action4() internal isActionSkippable(4) {
        uint256[44] memory supplyDexIds_ = [
            uint256(1), 3, 4, 5, 9, 10, 11, 12, 13, 14, 15,
            16, 17, 18, 19, 20, 21, 22, 23, 24, 26, 27,
            28, 29, 30, 31, 32, 33, 35, 36, 37, 38, 39,
            40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50
        ];
        for (uint256 i = 0; i < supplyDexIds_.length; i++) {
            IFluidDex(getDexAddress(supplyDexIds_[i])).updateMaxSupplyShares(1);
        }

        uint256[9] memory borrowDexIds_ = [uint256(1), 2, 3, 4, 5, 12, 22, 26, 34];
        for (uint256 i = 0; i < borrowDexIds_.length; i++) {
            IFluidDex(getDexAddress(borrowDexIds_[i])).updateMaxBorrowShares(1);
        }
    }

    /**
     * |
     * |     Payload Actions End Here      |
     * |__________________________________
     */
    // --- BEGIN AUTO-GENERATED PRICES (scripts/verify/prepare-prices.ts) ---
    // fetched: 2026-12-15T13:05:48.131Z, source: coingecko
    function BTC_USD_PRICE()    public pure override returns (uint256) { return 46_000 * 1e2; }
    function ETH_USD_PRICE()    public pure override returns (uint256) { return 1_400 * 1e2; }
    function FLUID_USD_PRICE()  public pure override returns (uint256) { return 0.92 * 1e2; }
    function STABLE_USD_PRICE() public pure override returns (uint256) { return 1 * 1e2; }
    function wstETH_USD_PRICE() public pure override returns (uint256) { return 1_750 * 1e2; }
    // --- END AUTO-GENERATED PRICES ---
}
