// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {PolicySpec} from "./IChainAnchor.sol";

/// @title IEPassportIdentityAnchor
/// @notice Pluggable ICAO 9303 ePassport NFC chip ZK proof verifier hook for Sybil-resistant
///         physical human uniqueness with ZERO PII and ZERO government API calls.
/// @dev
///   Designed to plug directly into real ICAO 9303 ePassport ZK verifiers such as:
///     - OpenPassport / Self Protocol (Groth16 over NFC SOD + DSC + CSCA Merkle root)
///     - ZKPassport (Noir / UltraHonk over NFC chip Active/Passive Authentication)
///     - Any custom ICAO 9303 CSCA verifier
///
///   Flow (100% local on the user's phone — e.g. genesis attestation by `atlas3d.eth`):
///     1. Phone reads the US (or other ICAO 9303) ePassport NFC chip locally (BAC/PACE) and
///        verifies the Document Security Object (SOD) signed by the Document Signer Certificate
///        (DSC), which chains to the public US Department of State CSCA key in the ICAO PKD.
///     2. Phone locally generates a zero-knowledge proof binding:
///          - valid signature chain to an accepted CSCA Merkle root (`cscaMerkleRoot`),
///          - deterministic scoped `passportNullifier` for `policy.scopeId` (1-human-per-scope,
///            unlinkable across distinct scopes),
///          - target wallet `subject` (`msg.sender`, e.g. `atlas3d.eth`) and `policy.policyId`,
///          - ZERO personally identifiable information (no name, DOB, passport number, or photo)
///            and ZERO calls to any government server or centralized KYC API.
///     3. `VerifiedLedgerConsensusV2.attestWithEPassport` verifies BOTH the 6-input V2 Groth16
///        Verified Ledger compliance proof and this `IEPassportIdentityAnchor` proof atomically.
enum EPassportProvider {
    OPENPASSPORT_SELF,
    ZKPASSPORT,
    CUSTOM_ICAO_9303
}

/// @notice Canonical ICAO 9303 ePassport ZK attestation envelope passed to `IEPassportIdentityAnchor`.
struct EPassportAttestationProof {
    /// @notice Policy ID bound inside the ePassport ZK proof to prevent cross-policy replay.
    bytes32 policyId;
    /// @notice Scoped Sybil domain matching `policy.scopeId`.
    uint256 scopeId;
    /// @notice Attesting Ethereum wallet bound inside the ZK proof (must equal `msg.sender`).
    address subject;
    /// @notice Deterministic scoped nullifier derived from the NFC chip SOD + `scopeId` (zero PII).
    uint256 passportNullifier;
    /// @notice ICAO PKD / US State Dept CSCA Merkle root against which the DSC certificate chained.
    bytes32 cscaMerkleRoot;
    /// @notice Provider / circuit attestation identifier (e.g., ICAO 9303 RSA-SHA256 / ECDSA).
    bytes32 attestationId;
    /// @notice Provider-specific ZK proof payload (OpenPassport/Self Groth16 or ZKPassport proof).
    bytes proofPayload;
}

/// @notice Pluggable ICAO 9303 CSCA ePassport ZK verifier interface.
interface IEPassportIdentityAnchor {
    /// @notice Returns which ePassport ZK protocol adapter implements this anchor.
    function provider() external view returns (EPassportProvider);

    /// @notice Returns the canonical active ICAO PKD / CSCA Merkle root (e.g., US State Dept CSCA).
    function cscaRegistryRoot() external view returns (bytes32);

    /// @notice Returns true iff `cscaMerkleRoot` is an accepted current or historical CSCA root.
    function isRootAccepted(bytes32 cscaMerkleRoot) external view returns (bool);

    /// @notice Verifies a zero-knowledge ICAO 9303 ePassport proof for `proof.subject` under `policy`.
    /// @dev Implementations MUST verify:
    ///        1. `isRootAccepted(proof.cscaMerkleRoot)` is true,
    ///        2. the cryptographic ZK proof in `proof.proofPayload` validates the DSC -> CSCA chain,
    ///        3. `proof.subject`, `proof.policyId`, `proof.scopeId`, and `proof.passportNullifier`
    ///           are cryptographically bound as public inputs of the proof.
    function verifyEPassportProof(
        EPassportAttestationProof calldata proof,
        PolicySpec calldata policy
    ) external view returns (bool);
}
