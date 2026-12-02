// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title Exact Ethereum Mainnet ABI for ZKPassportRootVerifier (0x1D000001000EFD9a6371f4d90bB8920D5431c0D8)
/// @notice Matches @zkpassport/sdk v0.22.0 deployed Mainnet contract byte-for-byte.

struct ProofVerificationData {
    bytes32 vkeyHash;
    bytes proof;
    bytes32[] publicInputs;
}

struct ServiceConfig {
    uint256 validityPeriodInSeconds;
    string domain;
    string scope;
    bool devMode;
}

struct ProofVerificationParams {
    bytes32 version;
    ProofVerificationData proofVerificationData;
    bytes committedInputs;
    ServiceConfig serviceConfig;
}

struct BoundData {
    address senderAddress;
    uint256 chainId;
    string customData;
}

interface IZKPassportVerifierHelper {
    function getBoundData(bytes calldata committedInputs) external pure returns (BoundData memory);
}

interface IZKPassportRootVerifier {
    function verify(ProofVerificationParams calldata params)
        external
        view
        returns (bool valid, bytes32 uniqueIdentifier, address helper);
}
