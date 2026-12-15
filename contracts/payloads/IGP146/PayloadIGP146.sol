// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.21;
pragma experimental ABIEncoderV2;

import {PayloadIGPPriceHelpers} from "../common/pricehelpers.sol";
import {IFluidDex} from "../common/interfaces/IFluidDex.sol";

/// @notice IGP146: DexV2 and Money Market launch limits, dust debt auth as a
///         VaultFactory global auth, removal of the Team Multisig auths on the
///         SOFID-USDC DEX and the SOFID vaults given in IGP-145, SOFID
///         launch limits, and restricted max supply and borrow shares on
///         Dex V1s.
contract PayloadIGP146 is PayloadIGPPriceHelpers {
    uint256 public constant PROPOSAL_ID = 146;

    // --- Action 1 ---
    /// @dev DexV2 / Money Market proxies on Ethereum, the same addresses as
    ///      IGP-141 (Liquidity Layer users since IGP-141).
    address public constant DEXV2_LAUNCH_PROXY = 0xaBE4D5AA1Bb188f4B5d3a1aE3B8ec5e300A78261;
    address public constant MONEY_MARKET_LAUNCH_PROXY = 0x92fC6445a6d57fCA94c3B847E80504B95e2D9e2F;

    uint256 public constant LAUNCH_EXPAND_PERCENT = 50 * 1e2; // 50%
    uint256 public constant LAUNCH_EXPAND_DURATION = 6 hours;

    uint256 public constant LAUNCH_BASE_WITHDRAWAL_LIMIT_USD = 5_000_000; // $5M
    uint256 public constant LAUNCH_BASE_BORROW_LIMIT_USD = 5_000_000; // $5M

    uint256 public constant MAX_BORROW_LIMIT_USD_MAJORS = 30_000_000; // $30M: ETH, USDC, USDT, wstETH
    uint256 public constant MAX_BORROW_LIMIT_USD_WBTC = 15_000_000; // $15M
    uint256 public constant MAX_BORROW_LIMIT_USD_CBBTC = 5_000_000; // $5M

    // --- Action 2 ---
    // TODO: set to the deployed dust debt auth before deploying the payload.
    address public constant DUST_DEBT_AUTH = address(0);

    uint256 public constant SOFID_USDC_DEX_ID = 51;

    function execute() public virtual override {
        super.execute();

        // Action 1: DexV2 and Money Market launch limits on the Liquidity Layer.
        action1();

        // Action 2: Add the dust debt auth as a VaultFactory global auth.
        action2();

        // Action 3: Remove Team Multisig DEX auth on the SOFID-USDC DEX.
        action3();

        // Action 4: Remove Team Multisig vault auth on the SOFID vaults (vaults 183 to 191).
        action4();

        // Action 5: Launch limits for the SOFID protocols.
        action5();

        // Action 6: Restrict max supply and borrow shares on Dex V1s.
        action6();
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

    /// @notice Action 1: Liquidity Layer launch limits for the DexV2 proxy
    ///         and the Money Market proxy. For each proxy and each token:
    ///         - supply: base withdrawal limit $5M, mode 1 (with interest),
    ///           expand 50% / 6h
    ///         - borrow: base debt ceiling $5M, max debt ceiling per token,
    ///           mode 1, expand 50% / 6h
    ///         ETH, USDC, USDT and WBTC replace the IGP-141 $50k configs;
    ///         cbBTC and wstETH are new for both proxies.
    ///         FLUID: DexV2 proxy only, supply side only ($5M base withdrawal
    ///         limit, mode 1, expand 50% / 6h).
    function action1() internal isActionSkippable(1) {
        address[2] memory protocols_ = [DEXV2_LAUNCH_PROXY, MONEY_MARKET_LAUNCH_PROXY];

        for (uint256 p = 0; p < protocols_.length; p++) {
            _setLaunchLimitsUSD(protocols_[p], ETH_ADDRESS, MAX_BORROW_LIMIT_USD_MAJORS);
            _setLaunchLimitsUSD(protocols_[p], USDC_ADDRESS, MAX_BORROW_LIMIT_USD_MAJORS);
            _setLaunchLimitsUSD(protocols_[p], USDT_ADDRESS, MAX_BORROW_LIMIT_USD_MAJORS);
            _setLaunchLimitsUSD(protocols_[p], wstETH_ADDRESS, MAX_BORROW_LIMIT_USD_MAJORS);
            _setLaunchLimitsUSD(protocols_[p], WBTC_ADDRESS, MAX_BORROW_LIMIT_USD_WBTC);
            _setLaunchLimitsUSD(protocols_[p], cbBTC_ADDRESS, MAX_BORROW_LIMIT_USD_CBBTC);
        }

        setSupplyProtocolLimits(
            SupplyProtocolConfig({
                protocol: DEXV2_LAUNCH_PROXY,
                supplyToken: FLUID_ADDRESS,
                expandPercent: LAUNCH_EXPAND_PERCENT,
                expandDuration: LAUNCH_EXPAND_DURATION,
                baseWithdrawalLimitInUSD: LAUNCH_BASE_WITHDRAWAL_LIMIT_USD
            })
        );
    }

    /// @notice Action 2: Add the dust debt auth as a VaultFactory global auth.
    function action2() internal isActionSkippable(2) {
        require(DUST_DEBT_AUTH != address(0), "dust debt auth not set");
        VAULT_FACTORY.setGlobalAuth(DUST_DEBT_AUTH, true);
    }

    /// @notice Action 3: Remove Team Multisig DEX auth on the SOFID-USDC DEX.
    function action3() internal isActionSkippable(3) {
        DEX_FACTORY.setDexAuth(getDexAddress(SOFID_USDC_DEX_ID), TEAM_MULTISIG, false);
    }

    /// @notice Action 4: Remove Team Multisig vault auth on the SOFID vaults (vaults 183 to 191).
    function action4() internal isActionSkippable(4) {
        for (uint256 vaultId_ = 183; vaultId_ <= 191; ++vaultId_) {
            VAULT_FACTORY_WRAPPER_OWNER.setVaultAuth(getVaultAddress(vaultId_), TEAM_MULTISIG, false);
        }
    }

    /// @notice Action 5: Launch limits for the SOFID protocols.
    function action5() internal isActionSkippable(5) {
        // TODO
    }

    /// @notice Action 6: Restrict max supply and borrow shares on Dex V1s.
    function action6() internal isActionSkippable(6) {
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
    /// @dev Supply ($5M base withdrawal) + borrow ($5M base, `maxBorrowLimitInUSD_`
    ///      max debt ceiling) config at the Liquidity Layer, mode 1, 50% / 6h.
    function _setLaunchLimitsUSD(
        address protocol_,
        address token_,
        uint256 maxBorrowLimitInUSD_
    ) internal {
        setSupplyProtocolLimits(
            SupplyProtocolConfig({
                protocol: protocol_,
                supplyToken: token_,
                expandPercent: LAUNCH_EXPAND_PERCENT,
                expandDuration: LAUNCH_EXPAND_DURATION,
                baseWithdrawalLimitInUSD: LAUNCH_BASE_WITHDRAWAL_LIMIT_USD
            })
        );
        setBorrowProtocolLimits(
            BorrowProtocolConfig({
                protocol: protocol_,
                borrowToken: token_,
                expandPercent: LAUNCH_EXPAND_PERCENT,
                expandDuration: LAUNCH_EXPAND_DURATION,
                baseBorrowLimitInUSD: LAUNCH_BASE_BORROW_LIMIT_USD,
                maxBorrowLimitInUSD: maxBorrowLimitInUSD_
            })
        );
    }

    // --- BEGIN AUTO-GENERATED PRICES (scripts/verify/prepare-prices.ts) ---
    // fetched: 2026-12-15T13:05:48.131Z, source: coingecko
    function BTC_USD_PRICE()    public pure override returns (uint256) { return 46_000 * 1e2; }
    function ETH_USD_PRICE()    public pure override returns (uint256) { return 1_400 * 1e2; }
    function FLUID_USD_PRICE()  public pure override returns (uint256) { return 0.92 * 1e2; }
    function STABLE_USD_PRICE() public pure override returns (uint256) { return 1 * 1e2; }
    function wstETH_USD_PRICE() public pure override returns (uint256) { return 1_750 * 1e2; }
    // --- END AUTO-GENERATED PRICES ---
}
