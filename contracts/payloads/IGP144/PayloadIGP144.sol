// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.21;
pragma experimental ABIEncoderV2;

import {PayloadIGPMain} from "../common/main.sol";
import {
    AdminModuleStructs as FluidLiquidityAdminStructs
} from "../common/interfaces/IFluidLiquidity.sol";
import {IInfiniteProxy} from "../common/interfaces/IInfiniteProxy.sol";
import {IFluidLiquidityRollback} from "../common/interfaces/IFluidLiquidityRollback.sol";

/// @notice IGP144: Upgrade the Liquidity Layer modules to roll out the DEX v1
///         fix. The DEX v1 smart debt pools are currently paused.
contract PayloadIGP144 is PayloadIGPMain {
    uint256 public constant PROPOSAL_ID = 144;

    address public constant OLD_ROLLBACK_MODULE =
        0x463874c5A102ceEa919D63f748a433304D1bd1c0;
    address public constant OLD_ADMIN_MODULE =
        0x20ad698963BCc194dd3b5A0b5458ac3c52dE9C56;
    address public constant OLD_USER_MODULE =
        0x6a887dad0852b1A8fa5429FB9c7F83a943469F06;
    address public constant OLD_TOKEN_AUTH =
        0x3C27B24E9d7f3F5B9B4914A430C34ac8f8B27006;
    address public constant ROLLBACK_CANCEL_ADMIN_MODULE =
        0xea78faBC13D603895FE9efe8BB4A4F2c56e5698E;
    address public constant ROLLBACK_CANCEL_USER_MODULE =
        0x4bDC8816F2f56914B66EbF3786D78872D3a73Ab7;

    address public constant OLD_DEXV2_PROXY =
        0x4E42f9e626FAcDdd97EDFA537AA52C5024448625;
    address public constant OLD_MONEY_MARKET_PROXY =
        0xe3B7e3f4da603FC40fD889caBdEe30a4cf15DD34;

    address internal constant USDS_ADDRESS =
        0xdC035D45d973E3EC169d2276DDab16f1e407384F;

    uint256 public immutable SETTER_DEADLINE = block.timestamp + 24 hours;

    address public newRollbackModule =
        0xf7401a25E05D04c88cAd7cff08BC196e897a8423;
    address public newAdminModule =
        0x9a6a7B532041765F83b7421C19430BE5865e5252;
    address public newUserModule =
        0xbAbdde2060797e135B79616920cA350AD7c88e94;
    address public newTokenAuth =
        0x2120c7a09AA9D0931a865502D04ff2958C4a20a0;

    bool public newRollbackModuleLocked;
    bool public newAdminModuleLocked;
    bool public newUserModuleLocked;
    bool public newTokenAuthLocked;

    function lockNewRollbackModule() external {
        require(msg.sender == TEAM_MULTISIG, "not-team-multisig");
        newRollbackModuleLocked = true;
    }

    function lockNewAdminModule() external {
        require(msg.sender == TEAM_MULTISIG, "not-team-multisig");
        newAdminModuleLocked = true;
    }

    function lockNewUserModule() external {
        require(msg.sender == TEAM_MULTISIG, "not-team-multisig");
        newUserModuleLocked = true;
    }

    function lockNewTokenAuth() external {
        require(msg.sender == TEAM_MULTISIG, "not-team-multisig");
        newTokenAuthLocked = true;
    }

    function setNewRollbackModule(address newRollbackModule_) external {
        require(msg.sender == TEAM_MULTISIG, "not-team-multisig");
        require(!newRollbackModuleLocked, "locked");
        require(block.timestamp <= SETTER_DEADLINE, "expired");
        newRollbackModule = newRollbackModule_;
    }

    function setNewAdminModule(address newAdminModule_) external {
        require(msg.sender == TEAM_MULTISIG, "not-team-multisig");
        require(!newAdminModuleLocked, "locked");
        require(block.timestamp <= SETTER_DEADLINE, "expired");
        newAdminModule = newAdminModule_;
    }

    function setNewUserModule(address newUserModule_) external {
        require(msg.sender == TEAM_MULTISIG, "not-team-multisig");
        require(!newUserModuleLocked, "locked");
        require(block.timestamp <= SETTER_DEADLINE, "expired");
        newUserModule = newUserModule_;
    }

    function setNewTokenAuth(address newTokenAuth_) external {
        require(msg.sender == TEAM_MULTISIG, "not-team-multisig");
        require(!newTokenAuthLocked, "locked");
        require(block.timestamp <= SETTER_DEADLINE, "expired");
        newTokenAuth = newTokenAuth_;
    }

    function execute() public virtual override {
        super.execute();

        // Action 1: Replace the Liquidity Layer rollback module and register rollbacks for the new Admin and User modules.
        action1();

        // Action 2: Upgrade the Liquidity Layer Admin module.
        action2();

        // Action 3: Upgrade the Liquidity Layer User module.
        action3();

        // Action 4: Update the Liquidity Layer token configs.
        action4();

        // Action 5: Replace the Liquidity Layer token auth.
        action5();

        // Action 6: Restrict and pause the old DexV2 and Money Market proxies at the Liquidity Layer.
        action6();
    }

    function verifyProposal() public view override {}

    function _PROPOSAL_ID() internal view override returns (uint256) {
        return PROPOSAL_ID;
    }

    function action1() internal isActionSkippable(1) {
        IInfiniteProxy proxy_ = IInfiniteProxy(address(LIQUIDITY));
        IFluidLiquidityRollback rollback_ = IFluidLiquidityRollback(
            address(LIQUIDITY)
        );

        proxy_.removeImplementation(OLD_ROLLBACK_MODULE);
        proxy_.addImplementation(_newRollbackModule(), _rollbackSigs());

        _cancelRollback(rollback_, ROLLBACK_CANCEL_ADMIN_MODULE);
        _cancelRollback(rollback_, ROLLBACK_CANCEL_USER_MODULE);

        rollback_.registerRollbackImplementation(
            OLD_ADMIN_MODULE,
            _newAdminModule()
        );
        rollback_.registerRollbackImplementation(
            OLD_USER_MODULE,
            _newUserModule()
        );
    }

    function action2() internal isActionSkippable(2) {
        IInfiniteProxy proxy_ = IInfiniteProxy(address(LIQUIDITY));

        proxy_.removeImplementation(OLD_ADMIN_MODULE);
        proxy_.addImplementation(_newAdminModule(), _adminSigs());
    }

    function action3() internal isActionSkippable(3) {
        IInfiniteProxy proxy_ = IInfiniteProxy(address(LIQUIDITY));

        proxy_.removeImplementation(OLD_USER_MODULE);
        proxy_.addImplementation(_newUserModule(), _userSigs());
    }

    function action4() internal isActionSkippable(4) {
        LIQUIDITY.updateTokenConfigs(_configs());
    }

    function action5() internal isActionSkippable(5) {
        FluidLiquidityAdminStructs.AddressBool[]
            memory auths_ = new FluidLiquidityAdminStructs.AddressBool[](2);
        auths_[0] = FluidLiquidityAdminStructs.AddressBool({
            addr: OLD_TOKEN_AUTH,
            value: false
        });
        auths_[1] = FluidLiquidityAdminStructs.AddressBool({
            addr: _newTokenAuth(),
            value: true
        });
        LIQUIDITY.updateAuths(auths_);
    }

    function action6() internal isActionSkippable(6) {
        address[2] memory protocols_ = [OLD_DEXV2_PROXY, OLD_MONEY_MARKET_PROXY];

        address[] memory tokens_ = new address[](5);
        tokens_[0] = ETH_ADDRESS;
        tokens_[1] = USDC_ADDRESS;
        tokens_[2] = USDT_ADDRESS;
        tokens_[3] = WBTC_ADDRESS;
        tokens_[4] = cbBTC_ADDRESS;

        for (uint256 p = 0; p < protocols_.length; p++) {
            for (uint256 t = 0; t < tokens_.length; t++) {
                setBorrowProtocolLimitsPaused(protocols_[p], tokens_[t]);
                setSupplyProtocolLimitsPaused(protocols_[p], tokens_[t]);
            }
            LIQUIDITY.pauseUserSupply(protocols_[p], tokens_, true, true);
            LIQUIDITY.pauseUserBorrow(protocols_[p], tokens_, true, true);
        }
    }

    function _newRollbackModule() internal view returns (address newRollbackModule_) {
        newRollbackModule_ = PayloadIGP144(ADDRESS_THIS).newRollbackModule();
        require(newRollbackModule_ != address(0), "newRollbackModule-not-set");
    }

    function _newAdminModule() internal view returns (address newAdminModule_) {
        newAdminModule_ = PayloadIGP144(ADDRESS_THIS).newAdminModule();
        require(newAdminModule_ != address(0), "newAdminModule-not-set");
    }

    function _newUserModule() internal view returns (address newUserModule_) {
        newUserModule_ = PayloadIGP144(ADDRESS_THIS).newUserModule();
        require(newUserModule_ != address(0), "newUserModule-not-set");
    }

    function _newTokenAuth() internal view returns (address newTokenAuth_) {
        newTokenAuth_ = PayloadIGP144(ADDRESS_THIS).newTokenAuth();
        require(newTokenAuth_ != address(0), "newTokenAuth-not-set");
    }

    function _cancelRollback(
        IFluidLiquidityRollback rollback_,
        address implementation_
    ) internal {
        if (
            rollback_.getRollbackForImplementation(implementation_).sigs.length > 0
        ) {
            rollback_.cancelRollbackImplementation(implementation_);
        }
    }

    function _rollbackSigs()
        internal
        pure
        returns (bytes4[] memory rollbackSigs_)
    {
        rollbackSigs_ = new bytes4[](11);
        rollbackSigs_[0] = 0x3ff8b31d;
        rollbackSigs_[1] = 0x47e870e6;
        rollbackSigs_[2] = 0x4cc44703;
        rollbackSigs_[3] = 0x52d3667c;
        rollbackSigs_[4] = 0x553fea25;
        rollbackSigs_[5] = 0x981c829f;
        rollbackSigs_[6] = 0xb788f3a1;
        rollbackSigs_[7] = 0xde465d79;
        rollbackSigs_[8] = 0xe7934bb5;
        rollbackSigs_[9] = 0x5b14e41a;
        rollbackSigs_[10] = 0xde3500d3;
    }

    function _adminSigs() internal pure returns (bytes4[] memory adminSigs_) {
        adminSigs_ = new bytes4[](21);
        adminSigs_[0] = 0xeae2c8f1;
        adminSigs_[1] = 0xe8025d77;
        adminSigs_[2] = 0xac862bfa;
        adminSigs_[3] = 0x15a354e2;
        adminSigs_[4] = 0x84badf18;
        adminSigs_[5] = 0xfb161750;
        adminSigs_[6] = 0x0a2e6f3a;
        adminSigs_[7] = 0x5344919e;
        adminSigs_[8] = 0x87dfb1f6;
        adminSigs_[9] = 0x3f66feff;
        adminSigs_[10] = 0xf4bfa000;
        adminSigs_[11] = 0xa5eb43ef;
        adminSigs_[12] = 0x3fad77fc;
        adminSigs_[13] = 0x9dde5977;
        adminSigs_[14] = 0x54bb0c1d;
        adminSigs_[15] = 0x7f7b6002;
        adminSigs_[16] = 0x01b88f86;
        adminSigs_[17] = 0xc2da75f0;
        adminSigs_[18] = 0x02c6bb6a;
        adminSigs_[19] = 0x8f0c2916;
        adminSigs_[20] = 0x8f7e6326;
    }

    function _userSigs() internal pure returns (bytes4[] memory userSigs_) {
        userSigs_ = new bytes4[](2);
        userSigs_[0] = 0xad967e15;
        userSigs_[1] = 0xdacb5419;
    }

    function _configs()
        internal
        pure
        returns (FluidLiquidityAdminStructs.TokenConfig[] memory configs_)
    {
        configs_ = new FluidLiquidityAdminStructs.TokenConfig[](43);
        configs_[0] = _config(ETH_ADDRESS, 1000, 0, 10000);
        configs_[1] = _config(wstETH_ADDRESS, 1000, 0, 9500);
        configs_[2] = _config(USDC_ADDRESS, 1000, 4, 10000);
        configs_[3] = _config(USDT_ADDRESS, 1000, 4, 10000);
        configs_[4] = _config(weETH_ADDRESS, 1000, 0, 10000);
        configs_[5] = _config(sUSDe_ADDRESS, 1000, 16, 10000);
        configs_[6] = _config(WBTC_ADDRESS, 1000, 0, 10000);
        configs_[7] = _config(weETHs_ADDRESS, 1000, 0, 10000);
        configs_[8] = _config(cbBTC_ADDRESS, 1000, 0, 10000);
        configs_[9] = _config(GHO_ADDRESS, 1000, 16, 10000);
        configs_[10] = _config(sUSDs_ADDRESS, 1000, 16, 10000);
        configs_[11] = _config(USDe_ADDRESS, 1000, 16, 10000);
        configs_[12] = _config(lBTC_ADDRESS, 1000, 0, 10000);
        configs_[13] = _config(eBTC_ADDRESS, 1000, 0, 10000);
        configs_[14] = _config(FLUID_ADDRESS, 1000, 0, 10000);
        configs_[15] = _config(rsETH_ADDRESS, 1000, 0, 10000);
        configs_[16] = _config(mETH_ADDRESS, 1000, 0, 10000);
        configs_[17] = _config(tBTC_ADDRESS, 1000, 0, 10000);
        configs_[18] = _config(USDS_ADDRESS, 1000, 16, 10000);
        configs_[19] = _config(USR_ADDRESS, 1000, 16, 10000);
        configs_[20] = _config(deUSD_ADDRESS, 1000, 16, 10000);
        configs_[21] = _config(ezETH_ADDRESS, 1000, 0, 10000);
        configs_[22] = _config(USD0_ADDRESS, 1000, 16, 10000);
        configs_[23] = _config(fxUSD_ADDRESS, 1000, 16, 10000);
        configs_[24] = _config(BOLD_ADDRESS, 1000, 16, 10000);
        configs_[25] = _config(wstUSR_ADDRESS, 1000, 16, 10000);
        configs_[26] = _config(RLP_ADDRESS, 1000, 16, 10000);
        configs_[27] = _config(PAXG_ADDRESS, 1000, 0, 10000);
        configs_[28] = _config(XAUT_ADDRESS, 1000, 0, 10000);
        configs_[29] = _config(iUSD_ADDRESS, 1000, 16, 10000);
        configs_[30] = _config(USDTb_ADDRESS, 1000, 16, 10000);
        configs_[31] = _config(csUSDL_ADDRESS, 1000, 16, 10000);
        configs_[32] = _config(syrupUSDC_ADDRESS, 1000, 4, 10000);
        configs_[33] = _config(syrupUSDT_ADDRESS, 1000, 4, 10000);
        configs_[34] = _config(JRUSDE_ADDRESS, 1000, 16, 10000);
        configs_[35] = _config(SRUSDE_ADDRESS, 1000, 16, 10000);
        configs_[36] = _config(OSETH_ADDRESS, 1000, 0, 10000);
        configs_[37] = _config(REUSD_ADDRESS, 1000, 16, 10000);
        configs_[38] = _config(PST_ADDRESS, 1000, 4, 10000);
        configs_[39] = _config(USDAI_ADDRESS, 1000, 16, 10000);
        configs_[40] = _config(SUSDAI_ADDRESS, 1000, 16, 10000);
        configs_[41] = _config(USDAT_ADDRESS, 1000, 4, 10000);
        configs_[42] = _config(TRUSD_ADDRESS, 1000, 0, 10000);
    }

    function _config(
        address token_,
        uint256 fee_,
        uint256 threshold_,
        uint256 maxUtilization_
    ) internal pure returns (FluidLiquidityAdminStructs.TokenConfig memory) {
        return
            FluidLiquidityAdminStructs.TokenConfig({
                token: token_,
                fee: fee_,
                threshold: threshold_,
                maxUtilization: maxUtilization_
            });
    }
}
