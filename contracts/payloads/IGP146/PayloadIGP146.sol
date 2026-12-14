// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.21;
pragma experimental ABIEncoderV2;

import {PayloadIGPMain} from "../common/main.sol";

/// @notice IGP146: Add the dust debt auth as a VaultFactory global auth and
///         remove the Team Multisig auths on the SOFID-USDC DEX and the SOFID
///         vaults given in IGP-145, and set launch limits for the SOFID
///         protocols.
contract PayloadIGP146 is PayloadIGPMain {
    uint256 public constant PROPOSAL_ID = 146;

    // TODO: set to the deployed dust debt auth before deploying the payload.
    address public constant DUST_DEBT_AUTH = address(0);

    uint256 public constant SOFID_USDC_DEX_ID = 51;

    function execute() public virtual override {
        super.execute();

        // Action 1: Add the dust debt auth as a VaultFactory global auth.
        action1();

        // Action 2: Remove Team Multisig DEX auth on the SOFID-USDC DEX.
        action2();

        // Action 3: Remove Team Multisig vault auth on the SOFID vaults (vaults 183 to 191).
        action3();

        // Action 4: Launch limits for the SOFID protocols.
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

    /// @notice Action 1: Add the dust debt auth as a VaultFactory global auth.
    function action1() internal isActionSkippable(1) {
        require(DUST_DEBT_AUTH != address(0), "dust debt auth not set");
        VAULT_FACTORY.setGlobalAuth(DUST_DEBT_AUTH, true);
    }

    /// @notice Action 2: Remove Team Multisig DEX auth on the SOFID-USDC DEX.
    function action2() internal isActionSkippable(2) {
        DEX_FACTORY.setDexAuth(getDexAddress(SOFID_USDC_DEX_ID), TEAM_MULTISIG, false);
    }

    /// @notice Action 3: Remove Team Multisig vault auth on the SOFID vaults (vaults 183 to 191).
    function action3() internal isActionSkippable(3) {
        for (uint256 vaultId_ = 183; vaultId_ <= 191; ++vaultId_) {
            VAULT_FACTORY_WRAPPER_OWNER.setVaultAuth(getVaultAddress(vaultId_), TEAM_MULTISIG, false);
        }
    }

    /// @notice Action 4: Launch limits for the SOFID protocols.
    function action4() internal isActionSkippable(4) {
        // TODO
    }

    /**
     * |
     * |     Payload Actions End Here      |
     * |__________________________________
     */
}
