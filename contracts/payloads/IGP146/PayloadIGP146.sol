// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.21;
pragma experimental ABIEncoderV2;

import {PayloadIGPPriceHelpers} from "../common/pricehelpers.sol";
import {IFluidDex} from "../common/interfaces/IFluidDex.sol";

/// @notice IGP146: removal of the Team Multisig auths on the SOFID-USDC DEX
///         and the SOFID vaults given in IGP-145, SOFID launch limits, and
///         reduced or max restricted supply and borrow shares on Dex V1s.
contract PayloadIGP146 is PayloadIGPPriceHelpers {
    uint256 public constant PROPOSAL_ID = 146;

    uint256 public constant SOFID_USDC_DEX_ID = 51;

    // --- Action 3 ---
    uint256 public constant SOFID_DEX_LIMIT_USD = 11_000_000; // $11M
    uint256 public constant SOFID_FTOKEN_BASE_WITHDRAWAL_USD = 8_000_000; // $8M
    uint256 public constant SOFID_VAULT_BASE_WITHDRAWAL_USD = 8_000_000; // $8M
    uint256 public constant SOFID_VAULT_BASE_BORROW_USD = 5_000_000; // $5M
    uint256 public constant SOFID_VAULT_MAX_BORROW_USD = 10_000_000; // $10M

    function execute() public virtual override {
        super.execute();

        // Action 1: Remove Team Multisig DEX auth on the SOFID-USDC DEX.
        action1();

        // Action 2: Remove Team Multisig vault auth on the SOFID vaults (vaults 183 to 191).
        action2();

        // Action 3: Launch limits for the SOFID protocols.
        action3();

        // Action 4: Reduce or max restrict max supply and borrow shares on Dex V1s.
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
    ///         - SOFID-USDC DEX: $11M base withdrawal per token, $11M base and
    ///           max borrow per token
    ///         - fSOFID: $8M base withdrawal
    ///         - SOFID vaults 183 to 191: $8M base withdrawal of the collateral,
    ///           $5M base / $10M max SOFID borrow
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

        _setSofidVaultLimitsUSD(183, ETH_ADDRESS);
        _setSofidVaultLimitsUSD(184, WBTC_ADDRESS);
        _setSofidVaultLimitsUSD(185, cbBTC_ADDRESS);
        _setSofidVaultLimitsUSD(186, wstETH_ADDRESS);
        _setSofidVaultLimitsUSD(187, weETH_ADDRESS);
        _setSofidVaultLimitsUSD(188, XAUT_ADDRESS);
        _setSofidVaultLimitsUSD(189, PAXG_ADDRESS);
        _setSofidVaultLimitsUSD(190, PST_ADDRESS);
        _setSofidVaultLimitsUSD(191, SUSDAI_ADDRESS);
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

        // eBTC-cbBTC, LBTC-cbBTC, WBTC-LBTC, USDe-USDtb, GHO-USDe,
        // syrupUSDC-USDC, syrupUSDT-USDT
        uint256[7] memory supplyDexIds_ = [uint256(16), 17, 30, 36, 37, 39, 40];
        for (uint256 i = 0; i < supplyDexIds_.length; i++) {
            IFluidDex(getDexAddress(supplyDexIds_[i])).updateMaxSupplyShares(1);
        }

        // USDC-USDT concentrated
        IFluidDex(getDexAddress(34)).updateMaxBorrowShares(1);

        // TODO: USDC-USDT (2), GHO-USDC (4) and GHO-sUSDe (33) caps not decided
        //       yet; GHO-sUSDe and GHO-USDC carry a live Merkl GHO campaign.
    }

    /**
     * |
     * |     Payload Actions End Here      |
     * |__________________________________
     */
    function _setSofidVaultLimitsUSD(uint256 vaultId_, address supplyToken_) internal {
        setVaultLimits(
            VaultConfig({
                vault: getVaultAddress(vaultId_),
                vaultType: VAULT_TYPE.TYPE_1,
                supplyToken: supplyToken_,
                borrowToken: SOFID_ADDRESS,
                baseWithdrawalLimitInUSD: SOFID_VAULT_BASE_WITHDRAWAL_USD,
                baseBorrowLimitInUSD: SOFID_VAULT_BASE_BORROW_USD,
                maxBorrowLimitInUSD: SOFID_VAULT_MAX_BORROW_USD
            })
        );
    }

    // --- BEGIN AUTO-GENERATED PRICES (scripts/verify/prepare-prices.ts) ---
    // fetched: 2026-12-18T16:56:43.388Z, source: coingecko
    function BTC_USD_PRICE()    public pure override returns (uint256) { return 46_000 * 1e2; }
    function ETH_USD_PRICE()    public pure override returns (uint256) { return 1_510 * 1e2; }
    function PAXG_USD_PRICE()   public pure override returns (uint256) { return 3_630 * 1e2; }
    function PST_USD_PRICE()    public pure override returns (uint256) { return 1.15 * 1e2; }
    function STABLE_USD_PRICE() public pure override returns (uint256) { return 1 * 1e2; }
    function SUSDAI_USD_PRICE() public pure override returns (uint256) { return 1.13 * 1e2; }
    function weETH_USD_PRICE()  public pure override returns (uint256) { return 1_670 * 1e2; }
    function wstETH_USD_PRICE() public pure override returns (uint256) { return 1_880 * 1e2; }
    function XAUT_USD_PRICE()   public pure override returns (uint256) { return 3_640 * 1e2; }
    // --- END AUTO-GENERATED PRICES ---
}
