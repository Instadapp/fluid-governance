// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.21;
pragma experimental ABIEncoderV2;

import {PayloadIGPPriceHelpers} from "../common/pricehelpers.sol";
import {IFluidDex} from "../common/interfaces/IFluidDex.sol";
import {AdminModuleStructs as FluidLiquidityAdminStructs} from "../common/interfaces/IFluidLiquidity.sol";
import {IFluidReserveContractV2} from "../common/interfaces/IFluidReserveContract.sol";

/// @notice IGP146: SOFID launch limits for the SOFID-USDC DEX, vaults 183 to
///         189 and fSOFID, with removal of the Team Multisig auths given in
///         IGP-145, the SOFID rate curve, reduced Dex V1 caps (with Liquidity Layer
///         limits for USDC-USDT, GHO-USDC and USDai-USDC), max restricted Dex V1s, and the
///         monthly grant to the Team Multisig.
contract PayloadIGP146 is PayloadIGPPriceHelpers {
    uint256 public constant PROPOSAL_ID = 146;

    uint256 public constant SOFID_USDC_DEX_ID = 51;
    uint256 public constant USDC_USDT_DEX_ID = 2;
    uint256 public constant GHO_USDC_DEX_ID = 4;
    uint256 public constant USDAI_USDC_DEX_ID = 47;

    uint256 public constant SOFID_DEX_LIMIT_USD = 11_000_000; // $11M
    uint256 public constant SOFID_FTOKEN_BASE_WITHDRAWAL_USD = 8_000_000; // $8M
    uint256 public constant SOFID_VAULT_BASE_WITHDRAWAL_USD = 8_000_000; // $8M

    /// @notice Monthly tranche of the $350,000/month grant (IGP-139), in stablecoins.
    uint256 public constant MONTHLY_GRANT_USDC = 150_000 * 1e6;
    uint256 public constant MONTHLY_GRANT_USDT = 200_000 * 1e6;

    function execute() public virtual override {
        super.execute();

        // Action 1: SOFID-USDC DEX supply launch limits, borrow paused, and removal of the Team Multisig DEX auth.
        action1();

        // Action 2: SOFID vault launch limits and removal of the Team Multisig vault auth (vaults 183 to 189).
        action2();

        // Action 3: fSOFID launch limits.
        action3();

        // Action 4: SOFID rate curve on the Liquidity Layer.
        action4();

        // Action 5: Reduce Dex V1 caps, with Liquidity Layer limits for USDC-USDT, GHO-USDC and USDai-USDC.
        action5();

        // Action 6: Max restrict Dex V1s.
        action6();

        // Action 7: Send the monthly grant from the Fluid Reserve to the Team Multisig.
        action7();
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

    /// @notice Action 1: SOFID-USDC DEX launch limits ($11M base withdrawal per
    ///         token) and removal of the Team Multisig DEX auth given in
    ///         IGP-145. The DEX is supply-only, so the dust borrow limits
    ///         IGP-145 set are max restricted and borrowing is paused.
    function action1() internal isActionSkippable(1) {
        address dex_ = getDexAddress(SOFID_USDC_DEX_ID);

        setDexLimits(
            DexConfig({
                dex: dex_,
                tokenA: SOFID_ADDRESS,
                tokenB: USDC_ADDRESS,
                smartCollateral: true,
                smartDebt: false,
                baseWithdrawalLimitInUSD: SOFID_DEX_LIMIT_USD,
                baseBorrowLimitInUSD: 0,
                maxBorrowLimitInUSD: 0
            })
        );

        setBorrowProtocolLimitsPaused(dex_, SOFID_ADDRESS);
        setBorrowProtocolLimitsPaused(dex_, USDC_ADDRESS);

        address[] memory borrowTokens_ = new address[](2);
        borrowTokens_[0] = SOFID_ADDRESS;
        borrowTokens_[1] = USDC_ADDRESS;
        LIQUIDITY.pauseUserBorrow(dex_, borrowTokens_, true, true);

        DEX_FACTORY.setDexAuth(dex_, TEAM_MULTISIG, false);
    }

    /// @notice Action 2: SOFID vault launch limits and removal of the Team
    ///         Multisig vault auth given in IGP-145 (vaults 183 to 189).
    ///         $8M base withdrawal of the collateral; SOFID borrow per vault:
    ///         ETH, cbBTC, wstETH: $8M base / $25M max
    ///         WBTC, weETH: $8M base / $12M max
    ///         XAUt, PAXG: $4M base / $4M max
    ///         The PST (190) and sUSDai (191) vaults stay at dust limits with
    ///         Team Multisig auth until they launch.
    function action2() internal isActionSkippable(2) {
        _setSofidVaultLimitsUSD(183, ETH_ADDRESS, 8_000_000, 25_000_000);
        _setSofidVaultLimitsUSD(184, WBTC_ADDRESS, 8_000_000, 12_000_000);
        _setSofidVaultLimitsUSD(185, cbBTC_ADDRESS, 8_000_000, 25_000_000);
        _setSofidVaultLimitsUSD(186, wstETH_ADDRESS, 8_000_000, 25_000_000);
        _setSofidVaultLimitsUSD(187, weETH_ADDRESS, 8_000_000, 12_000_000);
        _setSofidVaultLimitsUSD(188, XAUT_ADDRESS, 4_000_000, 4_000_000);
        _setSofidVaultLimitsUSD(189, PAXG_ADDRESS, 4_000_000, 4_000_000);

        for (uint256 vaultId_ = 183; vaultId_ <= 189; ++vaultId_) {
            VAULT_FACTORY_WRAPPER_OWNER.setVaultAuth(getVaultAddress(vaultId_), TEAM_MULTISIG, false);
        }
    }

    /// @notice Action 3: fSOFID launch limits ($8M base withdrawal).
    function action3() internal isActionSkippable(3) {
        setSupplyProtocolLimits(
            SupplyProtocolConfig({
                protocol: getFTokenAddress(SOFID_ADDRESS),
                supplyToken: SOFID_ADDRESS,
                expandPercent: 50 * 1e2,
                expandDuration: 6 hours,
                baseWithdrawalLimitInUSD: SOFID_FTOKEN_BASE_WITHDRAWAL_USD
            })
        );
    }

    /// @notice Action 4: SOFID rate curve: 0% at 0, 4.5% at the 85% kink,
    ///         6.5% at the 93% kink, 15% at 100% utilization.
    function action4() internal isActionSkippable(4) {
        FluidLiquidityAdminStructs.RateDataV2Params[]
            memory params_ = new FluidLiquidityAdminStructs.RateDataV2Params[](1);
        params_[0] = FluidLiquidityAdminStructs.RateDataV2Params({
            token: SOFID_ADDRESS,
            kink1: 85 * 1e2,
            kink2: 93 * 1e2,
            rateAtUtilizationZero: 0,
            rateAtUtilizationKink1: 4.5 * 1e2,
            rateAtUtilizationKink2: 6.5 * 1e2,
            rateAtUtilizationMax: 15 * 1e2
        });
        LIQUIDITY.updateRateDataV2s(params_);
    }

    /// @notice Action 5: Reduce max supply and borrow shares on Dex V1s. USDC-USDT,
    ///         GHO-USDC and USDai-USDC also get matching Liquidity Layer limits.
    function action5() internal isActionSkippable(5) {
        // wstETH-ETH: -20% on both sides, short on ETH liquidity.
        IFluidDex(getDexAddress(1)).updateMaxSupplyShares(7_200 * 1e18);
        IFluidDex(getDexAddress(1)).updateMaxBorrowShares(6_480 * 1e18);

        // WBTC-cbBTC: borrow ~$7.2M -> ~$4.5M, short on cbBTC liquidity.
        IFluidDex(getDexAddress(3)).updateMaxBorrowShares(50 * 1e18);

        // ETH-osETH
        IFluidDex(getDexAddress(43)).updateMaxSupplyShares(3_000 * 1e18);

        // sUSDe-USDT and USDe-USDT: supply ~$89M / ~$87M -> ~$10M each.
        IFluidDex(getDexAddress(15)).updateMaxSupplyShares(4_500_000 * 1e18);
        IFluidDex(getDexAddress(18)).updateMaxSupplyShares(4_600_000 * 1e18);

        // Smart-lending-only DEXes: supply ~$300k each.
        IFluidDex(getDexAddress(23)).updateMaxSupplyShares(140_000 * 1e18); // USD0-USDC
        IFluidDex(getDexAddress(24)).updateMaxSupplyShares(140_000 * 1e18); // fxUSD-USDC
        IFluidDex(getDexAddress(35)).updateMaxSupplyShares(150_000 * 1e18); // iUSD-USDe
        IFluidDex(getDexAddress(41)).updateMaxSupplyShares(140_000 * 1e18); // USDe-jrUSDe
        IFluidDex(getDexAddress(42)).updateMaxSupplyShares(140_000 * 1e18); // srUSDe-USDe
        IFluidDex(getDexAddress(49)).updateMaxSupplyShares(150_000 * 1e18); // USDat-USDC

        // USDC-USDT (borrow-only): ~$30M borrow; per token $20M base borrow,
        // $40M max borrow.
        address usdcUsdtDex_ = getDexAddress(USDC_USDT_DEX_ID);
        IFluidDex(usdcUsdtDex_).updateMaxBorrowShares(13_100_000 * 1e18);
        setDexLimits(
            DexConfig({
                dex: usdcUsdtDex_,
                tokenA: USDC_ADDRESS,
                tokenB: USDT_ADDRESS,
                smartCollateral: false,
                smartDebt: true,
                baseWithdrawalLimitInUSD: 0,
                baseBorrowLimitInUSD: 20_000_000,
                maxBorrowLimitInUSD: 40_000_000
            })
        );

        // GHO-USDC: ~$15M supply / ~$12M borrow; per token $8M base withdrawal,
        // $7M base borrow, $14M max borrow.
        address ghoUsdcDex_ = getDexAddress(GHO_USDC_DEX_ID);
        IFluidDex(ghoUsdcDex_).updateMaxSupplyShares(6_600_000 * 1e18);
        IFluidDex(ghoUsdcDex_).updateMaxBorrowShares(5_200_000 * 1e18);
        setDexLimits(
            DexConfig({
                dex: ghoUsdcDex_,
                tokenA: GHO_ADDRESS,
                tokenB: USDC_ADDRESS,
                smartCollateral: true,
                smartDebt: true,
                baseWithdrawalLimitInUSD: 8_000_000,
                baseBorrowLimitInUSD: 7_000_000,
                maxBorrowLimitInUSD: 14_000_000
            })
        );

        // USDai-USDC: ~$5M supply; per token $2.5M base withdrawal.
        address usdaiUsdcDex_ = getDexAddress(USDAI_USDC_DEX_ID);
        IFluidDex(usdaiUsdcDex_).updateMaxSupplyShares(2_450_000 * 1e18);
        setDexLimits(
            DexConfig({
                dex: usdaiUsdcDex_,
                tokenA: USDAI_ADDRESS,
                tokenB: USDC_ADDRESS,
                smartCollateral: true,
                smartDebt: false,
                baseWithdrawalLimitInUSD: 2_500_000,
                baseBorrowLimitInUSD: 0,
                maxBorrowLimitInUSD: 0
            })
        );
    }

    /// @notice Action 6: Max restrict the supply or borrow side of Dex V1s.
    function action6() internal isActionSkippable(6) {
        // FLUID-ETH (old, paused), USDC-ETH, eBTC-cbBTC, LBTC-cbBTC, WBTC-LBTC,
        // USDe-USDtb, GHO-USDe, syrupUSDC-USDC, syrupUSDT-USDT, GHO-sUSDe
        uint256[10] memory supplyDexIds_ = [uint256(10), 12, 16, 17, 30, 36, 37, 39, 40, 33];
        for (uint256 i = 0; i < supplyDexIds_.length; i++) {
            IFluidDex(getDexAddress(supplyDexIds_[i])).updateMaxSupplyShares(1);
        }

        // USDC-ETH, USDC-USDT concentrated
        IFluidDex(getDexAddress(12)).updateMaxBorrowShares(1);
        IFluidDex(getDexAddress(34)).updateMaxBorrowShares(1);
    }

    /// @notice Action 7: Transfer the monthly tranche of the $350,000/month
    ///         grant from the Fluid Reserve to the Team Multisig.
    /// @dev IGP-143 Action 4 pattern without `collectRevenue`: the Reserve
    ///      already holds enough USDC and USDT.
    function action7() internal isActionSkippable(7) {
        address[] memory tokens_ = new address[](2);
        uint256[] memory amounts_ = new uint256[](2);

        tokens_[0] = USDC_ADDRESS;
        amounts_[0] = MONTHLY_GRANT_USDC;

        tokens_[1] = USDT_ADDRESS;
        amounts_[1] = MONTHLY_GRANT_USDT;

        IFluidReserveContractV2(address(FLUID_RESERVE)).withdrawFunds(
            tokens_,
            amounts_,
            TEAM_MULTISIG,
            "FOUNDATION GRANT"
        );
    }

    /**
     * |
     * |     Payload Actions End Here      |
     * |__________________________________
     */
    function _setSofidVaultLimitsUSD(
        uint256 vaultId_,
        address supplyToken_,
        uint256 baseBorrowLimitInUSD_,
        uint256 maxBorrowLimitInUSD_
    ) internal {
        setVaultLimits(
            VaultConfig({
                vault: getVaultAddress(vaultId_),
                vaultType: VAULT_TYPE.TYPE_1,
                supplyToken: supplyToken_,
                borrowToken: SOFID_ADDRESS,
                baseWithdrawalLimitInUSD: SOFID_VAULT_BASE_WITHDRAWAL_USD,
                baseBorrowLimitInUSD: baseBorrowLimitInUSD_,
                maxBorrowLimitInUSD: maxBorrowLimitInUSD_
            })
        );
    }

    // --- BEGIN AUTO-GENERATED PRICES (scripts/verify/prepare-prices.ts) ---
    // fetched: 2026-12-19T07:19:16.037Z, source: coingecko
    function BTC_USD_PRICE()    public pure override returns (uint256) { return 47_000 * 1e2; }
    function ETH_USD_PRICE()    public pure override returns (uint256) { return 1_570 * 1e2; }
    function PAXG_USD_PRICE()   public pure override returns (uint256) { return 3_630 * 1e2; }
    function STABLE_USD_PRICE() public pure override returns (uint256) { return 1 * 1e2; }
    function weETH_USD_PRICE()  public pure override returns (uint256) { return 1_740 * 1e2; }
    function wstETH_USD_PRICE() public pure override returns (uint256) { return 1_960 * 1e2; }
    function XAUT_USD_PRICE()   public pure override returns (uint256) { return 3_640 * 1e2; }
    // --- END AUTO-GENERATED PRICES ---
}
