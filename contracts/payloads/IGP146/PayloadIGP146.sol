// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.21;
pragma experimental ABIEncoderV2;

import {PayloadIGPPriceHelpers} from "../common/pricehelpers.sol";
import {IFluidDex} from "../common/interfaces/IFluidDex.sol";
import {AdminModuleStructs as FluidLiquidityAdminStructs} from "../common/interfaces/IFluidLiquidity.sol";

/// @notice IGP146: removal of the Team Multisig auths on the SOFID-USDC DEX
///         and the SOFID vaults given in IGP-145, SOFID launch limits, and
///         reduced or max restricted supply and borrow shares on Dex V1s,
///         the SOFID rate curve, and reduced GHO-USDC DEX caps and Liquidity
///         Layer limits.
contract PayloadIGP146 is PayloadIGPPriceHelpers {
    uint256 public constant PROPOSAL_ID = 146;

    uint256 public constant SOFID_USDC_DEX_ID = 51;
    uint256 public constant GHO_USDC_DEX_ID = 4;

    // --- Action 3 ---
    uint256 public constant SOFID_DEX_LIMIT_USD = 11_000_000; // $11M
    uint256 public constant SOFID_FTOKEN_BASE_WITHDRAWAL_USD = 8_000_000; // $8M
    uint256 public constant SOFID_VAULT_BASE_WITHDRAWAL_USD = 8_000_000; // $8M

    function execute() public virtual override {
        super.execute();

        // Action 1: Remove Team Multisig DEX auth on the SOFID-USDC DEX.
        action1();

        // Action 2: Remove Team Multisig vault auth on the SOFID vaults (vaults 183 to 189).
        action2();

        // Action 3: Launch limits for the SOFID protocols.
        action3();

        // Action 4: Reduce or max restrict max supply and borrow shares on Dex V1s.
        action4();

        // Action 5: SOFID rate curve on the Liquidity Layer.
        action5();

        // Action 6: Reduce GHO-USDC DEX caps and Liquidity Layer limits.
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

    /// @notice Action 1: Remove Team Multisig DEX auth on the SOFID-USDC DEX.
    function action1() internal isActionSkippable(1) {
        DEX_FACTORY.setDexAuth(getDexAddress(SOFID_USDC_DEX_ID), TEAM_MULTISIG, false);
    }

    /// @notice Action 2: Remove Team Multisig vault auth on the SOFID vaults (vaults 183 to 189).
    ///         The PST (190) and sUSDai (191) vaults stay at dust limits with
    ///         Team Multisig auth until they launch.
    function action2() internal isActionSkippable(2) {
        for (uint256 vaultId_ = 183; vaultId_ <= 189; ++vaultId_) {
            VAULT_FACTORY_WRAPPER_OWNER.setVaultAuth(getVaultAddress(vaultId_), TEAM_MULTISIG, false);
        }
    }

    /// @notice Action 3: Launch limits for the SOFID protocols.
    ///         - SOFID-USDC DEX: $11M base withdrawal per token, $11M base and
    ///           max borrow per token
    ///         - fSOFID: $8M base withdrawal
    ///         - SOFID vaults 183 to 189: $8M base withdrawal of the collateral,
    ///           SOFID borrow per vault:
    ///           ETH, cbBTC, wstETH: $8M base / $25M max
    ///           weETH: $8M base / $12M max
    ///           PAXG: $4M base / $4M max
    ///           WBTC, XAUt: $5M base / $10M max
    function action3() internal isActionSkippable(3) {
        setDexLimits(
            DexConfig({
                dex: getDexAddress(SOFID_USDC_DEX_ID),
                tokenA: SOFID_ADDRESS,
                tokenB: USDC_ADDRESS,
                smartCollateral: true,
                smartDebt: true,
                baseWithdrawalLimitInUSD: SOFID_DEX_LIMIT_USD,
                baseBorrowLimitInUSD: SOFID_DEX_LIMIT_USD,
                maxBorrowLimitInUSD: SOFID_DEX_LIMIT_USD
            })
        );

        setSupplyProtocolLimits(
            SupplyProtocolConfig({
                protocol: getFTokenAddress(SOFID_ADDRESS),
                supplyToken: SOFID_ADDRESS,
                expandPercent: 50 * 1e2,
                expandDuration: 6 hours,
                baseWithdrawalLimitInUSD: SOFID_FTOKEN_BASE_WITHDRAWAL_USD
            })
        );

        _setSofidVaultLimitsUSD(183, ETH_ADDRESS, 8_000_000, 25_000_000);
        _setSofidVaultLimitsUSD(184, WBTC_ADDRESS, 5_000_000, 10_000_000);
        _setSofidVaultLimitsUSD(185, cbBTC_ADDRESS, 8_000_000, 25_000_000);
        _setSofidVaultLimitsUSD(186, wstETH_ADDRESS, 8_000_000, 25_000_000);
        _setSofidVaultLimitsUSD(187, weETH_ADDRESS, 8_000_000, 12_000_000);
        _setSofidVaultLimitsUSD(188, XAUT_ADDRESS, 5_000_000, 10_000_000);
        _setSofidVaultLimitsUSD(189, PAXG_ADDRESS, 4_000_000, 4_000_000);
    }

    /// @notice Action 4: Reduce max supply and borrow shares on Dex V1s, and
    ///         max restrict the supply or borrow side on others.
    function action4() internal isActionSkippable(4) {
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

        // FLUID-ETH (old, paused), USDC-ETH, eBTC-cbBTC, LBTC-cbBTC, WBTC-LBTC,
        // USDe-USDtb, GHO-USDe, syrupUSDC-USDC, syrupUSDT-USDT
        uint256[9] memory supplyDexIds_ = [uint256(10), 12, 16, 17, 30, 36, 37, 39, 40];
        for (uint256 i = 0; i < supplyDexIds_.length; i++) {
            IFluidDex(getDexAddress(supplyDexIds_[i])).updateMaxSupplyShares(1);
        }

        // USDC-ETH, USDC-USDT concentrated
        IFluidDex(getDexAddress(12)).updateMaxBorrowShares(1);
        IFluidDex(getDexAddress(34)).updateMaxBorrowShares(1);

        // TODO: USDC-USDT (2) and GHO-sUSDe (33) caps not decided yet;
        //       GHO-sUSDe carries a live Merkl GHO campaign.
    }

    /// @notice Action 5: SOFID rate curve: 0% at 0, 4.5% at the 85% kink,
    ///         6.5% at the 93% kink, 15% at 100% utilization.
    function action5() internal isActionSkippable(5) {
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

    /// @notice Action 6: Reduce the GHO-USDC DEX (4) caps to ~$15M supply and
    ///         ~$12M borrow, and its Liquidity Layer limits per token to $8M
    ///         base withdrawal, $7M base borrow and $14M max borrow.
    function action6() internal isActionSkippable(6) {
        address dex_ = getDexAddress(GHO_USDC_DEX_ID);

        IFluidDex(dex_).updateMaxSupplyShares(6_600_000 * 1e18);
        IFluidDex(dex_).updateMaxBorrowShares(5_200_000 * 1e18);

        setDexLimits(
            DexConfig({
                dex: dex_,
                tokenA: GHO_ADDRESS,
                tokenB: USDC_ADDRESS,
                smartCollateral: true,
                smartDebt: true,
                baseWithdrawalLimitInUSD: 8_000_000,
                baseBorrowLimitInUSD: 7_000_000,
                maxBorrowLimitInUSD: 14_000_000
            })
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
