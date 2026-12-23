pragma solidity ^0.8.21;

interface IFluidOracleV2 {
    struct OracleKey {
        address token;
        uint256 eMode;
        uint8 isOperate; // 0 = liquidate, 1 = operate
        uint8 isCollateral; // 0 = debt, 1 = collateral
    }

    /// @notice Selects the key that per-key setters act on for the rest of the transaction.
    function registerTransientOracleKey(OracleKey memory key_) external;

    /// @param maxDeviationBPS_ 1e4 = 100%
    function enableDeviationCheck(uint24 maxDeviationBPS_) external;

    function setGuardian(address guardian_, bool allowed_) external;

    function setTokenConfigGovernanceApproved(address token_, bool approved_) external;

    function isTokenConfigGovernanceApproved(address token_) external view returns (bool);
}
