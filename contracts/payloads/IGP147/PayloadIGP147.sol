// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.21;
pragma experimental ABIEncoderV2;

import {PayloadIGPPriceHelpers} from "../common/pricehelpers.sol";
import {IFluidDex, IFluidAdminDex} from "../common/interfaces/IFluidDex.sol";
import {IFluidOracleV2} from "../common/interfaces/IFluidOracleV2.sol";

/// @notice IGP147: Raise the SOFID supply-side limits to ~$50M, widen the
///         OracleV2 cbBTC deviation bound to 3% and widen the ranges of the
///         LBTC DEXs.
contract PayloadIGP147 is PayloadIGPPriceHelpers {
    uint256 public constant PROPOSAL_ID = 147;

    uint256 public constant SOFID_USDC_DEX_ID = 51;
    uint256 public constant SOFID_FTOKEN_BASE_WITHDRAWAL_USD = 50_000_000; // $50M
    uint256 public constant SOFID_DEX_BASE_WITHDRAWAL_USD = 51_000_000; // $51M per token
    uint256 public constant SOFID_USDC_DEX_SHARES = 25_000_000 * 1e18; // ~$50M at ~$2 per share

    uint24 public constant CBBTC_MAX_DEVIATION_BPS = 300; // 3%

    function execute() public virtual override {
        super.execute();

        // Action 1: Raise the fSOFID, SOFID-USDC DEX and SOFID-USDC smart lending limits.
        action1();

        // Action 2: Widen the cbBTC deviation bound on OracleV2 from 2% to 3%.
        action2();

        // Action 3: Widen the ranges of the LBTC-cbBTC and WBTC-LBTC DEXs over 4 days.
        action3();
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

    /// @notice Action 1: ~$50M limits for fSOFID, the SOFID-USDC DEX (51) and
    ///         its smart lending.
    /// @dev Reverts while the DEX's smart collateral is not initialized. Must
    ///      execute after IGP-146, which sets lower limits.
    function action1() internal isActionSkippable(1) {
        setSupplyProtocolLimits(
            SupplyProtocolConfig({
                protocol: getFTokenAddress(SOFID_ADDRESS),
                supplyToken: SOFID_ADDRESS,
                expandPercent: 50 * 1e2,
                expandDuration: 6 hours,
                baseWithdrawalLimitInUSD: SOFID_FTOKEN_BASE_WITHDRAWAL_USD
            })
        );

        // Per token, so a fully one-sided pool at the share cap stays covered.
        address dex_ = getDexAddress(SOFID_USDC_DEX_ID);
        setDexLimits(
            DexConfig({
                dex: dex_,
                tokenA: SOFID_ADDRESS,
                tokenB: USDC_ADDRESS,
                smartCollateral: true,
                smartDebt: false,
                baseWithdrawalLimitInUSD: SOFID_DEX_BASE_WITHDRAWAL_USD,
                baseBorrowLimitInUSD: 0,
                maxBorrowLimitInUSD: 0
            })
        );
        IFluidDex(dex_).updateMaxSupplyShares(SOFID_USDC_DEX_SHARES);

        IFluidAdminDex.UserSupplyConfig[] memory configs_ = new IFluidAdminDex.UserSupplyConfig[](1);
        configs_[0] = IFluidAdminDex.UserSupplyConfig({
            user: getSmartLendingAddress(SOFID_USDC_DEX_ID),
            expandPercent: 50 * 1e2,
            expandDuration: 6 hours,
            baseWithdrawalLimit: SOFID_USDC_DEX_SHARES
        });
        IFluidDex(dex_).updateUserSupplyConfigs(configs_);
    }

    /// @notice Action 2: Widen the cbBTC deviation bound on OracleV2 from 200
    ///         to 300 bps on all four operate keys (eMode 0 and 2, collateral
    ///         and debt).
    /// @dev The Chainlink cbBTC/USD feed only prints on a 2% move and BTC/USD
    ///      on 0.5%, so the two can sit more than 2% apart without a depeg.
    function action2() internal isActionSkippable(2) {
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

    /// @notice Action 3: Widen the ranges of the LBTC DEXs over 4 days.
    /// @dev DEX 30 prices LBTC per WBTC, so its sides are mirrored. Reverts
    ///      while a previous range shift is still active on either DEX.
    function action3() internal isActionSkippable(3) {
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

    // --- BEGIN AUTO-GENERATED PRICES (scripts/verify/prepare-prices.ts) ---
    // fetched: 2026-12-23T18:45:15.130Z, source: coingecko
    function STABLE_USD_PRICE() public pure override returns (uint256) { return 1 * 1e2; }
    // --- END AUTO-GENERATED PRICES ---
}
