// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.21;
pragma experimental ABIEncoderV2;

import {PayloadIGPMain} from "../common/main.sol";

/// @notice IGP146: Add the dust debt auth as a VaultFactory global auth.
contract PayloadIGP146 is PayloadIGPMain {
    uint256 public constant PROPOSAL_ID = 146;

    // TODO: set to the deployed dust debt auth before deploying the payload.
    address public constant DUST_DEBT_AUTH = address(0);

    function execute() public virtual override {
        super.execute();

        // Action 1: Add the dust debt auth as a VaultFactory global auth.
        action1();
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

    /**
     * |
     * |     Payload Actions End Here      |
     * |__________________________________
     */
}
