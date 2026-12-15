pragma solidity ^0.8.21;

interface IFluidOracleV2 {
    function setGuardian(address guardian_, bool allowed_) external;

    function setTokenConfigGovernanceApproved(address token_, bool approved_) external;

    function isTokenConfigGovernanceApproved(address token_) external view returns (bool);
}
