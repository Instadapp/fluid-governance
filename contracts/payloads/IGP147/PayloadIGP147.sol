// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.21;
pragma experimental ABIEncoderV2;

import {PayloadIGPPriceHelpers} from "../common/pricehelpers.sol";
import {IFluidDex} from "../common/interfaces/IFluidDex.sol";
import {IFluidOracleV2} from "../common/interfaces/IFluidOracleV2.sol";

/// @notice IGP147: DexV2 and Money Market launch limits, the dust debt auth as
///         a VaultFactory global auth, a 3% OracleV2 cbBTC deviation bound and
///         wider ranges for the LBTC DEXs.
contract PayloadIGP147 is PayloadIGPPriceHelpers {
    uint256 public constant PROPOSAL_ID = 147;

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

    // --- Action 3 ---
    uint24 public constant CBBTC_MAX_DEVIATION_BPS = 300; // 3%

    function execute() public virtual override {
        super.execute();

        // Action 1: DexV2 and Money Market launch limits on the Liquidity Layer.
        action1();

        // Action 2: Add the dust debt auth as a VaultFactory global auth.
        action2();

        // Action 3: Widen the cbBTC deviation bound on OracleV2 from 2% to 3%.
        action3();

        // Action 4: Widen the ranges of the LBTC-cbBTC and WBTC-LBTC DEXs over 4 days.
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
        VAULT_FACTORY_WRAPPER_OWNER.setGlobalAuth(DUST_DEBT_AUTH, true);
    }

    /// @notice Action 3: Widen the cbBTC deviation bound on OracleV2 from 200
    ///         to 300 bps on all four operate keys (eMode 0 and 2, collateral
    ///         and debt).
    /// @dev The Chainlink cbBTC/USD feed only prints on a 2% move and BTC/USD
    ///      on 0.5%, so the two can sit more than 2% apart without a depeg.
    function action3() internal isActionSkippable(3) {
        uint256[2] memory eModes_ = [uint256(0), 2];
        for (uint256 i = 0; i < eModes_.length; i++) {
            for (uint8 isCollateral_ = 0; isCollateral_ <= 1; isCollateral_++) {
                USD_ORACLE_V2.registerTransientOracleKey(
                    IFluidOracleV2.OracleKey({
                        token: cbBTC_ADDRESS,
                        eMode: eModes_[i],
                        isOperate: 1,
                        isCollateral: isCollateral_
                    })
                );
                USD_ORACLE_V2.enableDeviationCheck(CBBTC_MAX_DEVIATION_BPS);
            }
        }
    }

    /// @notice Action 4: Widen the ranges of the LBTC DEXs over 4 days.
    /// @dev DEX 30 prices LBTC per WBTC, so its sides are mirrored. Reverts
    ///      while a previous range shift is still active on either DEX.
    function action4() internal isActionSkippable(4) {
        // LBTC-cbBTC
        IFluidDex(getDexAddress(17)).updateRangePercents(
            0.01 * 1e4, // upper 0.01%
            0.8 * 1e4, // lower 0.8%
            4 days
        );
        // WBTC-LBTC
        IFluidDex(getDexAddress(30)).updateRangePercents(
            0.8 * 1e4, // upper 0.8%
            0.01 * 1e4, // lower 0.01%
            4 days
        );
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
    // fetched: 2026-12-23T20:50:31.113Z, source: coingecko
    function BTC_USD_PRICE()    public pure override returns (uint256) { return 47_000 * 1e2; }
    function ETH_USD_PRICE()    public pure override returns (uint256) { return 1_520 * 1e2; }
    function FLUID_USD_PRICE()  public pure override returns (uint256) { return 1.14 * 1e2; }
    function STABLE_USD_PRICE() public pure override returns (uint256) { return 1 * 1e2; }
    function wstETH_USD_PRICE() public pure override returns (uint256) { return 1_910 * 1e2; }
    // --- END AUTO-GENERATED PRICES ---
}
