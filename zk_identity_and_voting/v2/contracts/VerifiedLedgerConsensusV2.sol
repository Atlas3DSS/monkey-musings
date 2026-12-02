// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IChainAnchor, AnchorProof, PolicySpec} from "./IChainAnchor.sol";
import {IEPassportIdentityAnchor, EPassportAttestationProof} from "./IEPassportIdentityAnchor.sol";

/// @notice Minimal interface matching snarkjs-generated `Groth16VerifierV2.sol` (6 public signals).
interface IGroth16VerifierV2 {
    function verifyProof(
        uint256[2] calldata _pA,
        uint256[2][2] calldata _pB,
        uint256[2] calldata _pC,
        uint256[6] calldata _pubSignals
    ) external view returns (bool);
}

/// @title VerifiedLedgerConsensusV2
/// @notice Gas-optimized (6 public inputs, ~4.4x cheaper EIP-197 verification) permissionless
///         ZK policy consensus, scoped Sybil-resistant network gating, explicit on-chain
///         SNARK-Kill, pluggable cross-chain `IChainAnchor` relays, and pluggable ICAO 9303
///         ePassport NFC human-uniqueness anchors (`IEPassportIdentityAnchor`).
/// @dev
///   Public signal layout matching `VerifiedLedgerPolicyV2(64)`:
///     pubSignals[0] = ledgerCommitment
///     pubSignals[1] = policyFieldId   (uint256(policyId) % SNARK_SCALAR_FIELD)
///     pubSignals[2] = scopeId
///     pubSignals[3] = nullifierHash
///     pubSignals[4] = requiredMask    (packed uint64, unpacked via Num2Bits(64) in-circuit)
///     pubSignals[5] = antiPatternMask (packed uint64, unpacked via Num2Bits(64) in-circuit)
contract VerifiedLedgerConsensusV2 {
    /// @notice BN254 scalar field modulus r.
    uint256 public constant SNARK_SCALAR_FIELD =
        21888242871839275222246405745257275088548364400416034343698204186575808495617;

    /// @notice Number of pattern bits verified by the Groth16 V2 circuit.
    uint256 public constant MASK_BITS = 64;

    /// @notice Maximum valid 64-bit bitmask.
    uint256 public constant MAX_MASK = type(uint64).max;

    /// @notice Real BN254 Groth16 V2 verifier contract (6 public inputs via EIP-197 precompile 0x08).
    IGroth16VerifierV2 public immutable verifier;

    /// @notice Admin governing only cross-chain `IChainAnchor` adapter registration.
    /// @dev Core policy registration (`registerPolicy`, `registerPolicyWithScope`,
    ///      `registerPolicyWithEPassportAnchor`) and attestation (`attestAndLink`,
    ///      `attestWithEPassport`) are 100% permissionless.
    address public anchorAdmin;

    /// @notice Registered faction/network policies keyed by `policyId`.
    mapping(bytes32 => PolicySpec) public policies;

    /// @notice Prevents two distinct `bytes32` policyIds from colliding modulo `SNARK_SCALAR_FIELD`.
    mapping(uint256 => bool) public usedPolicyFieldIds;

    /// @notice Optional policy-selected ICAO 9303 ePassport NFC identity anchor verifier
    ///         (OpenPassport/Self Protocol, ZKPassport, or custom CSCA verifier).
    ///         Zero address means no ePassport anchor is required for standard `attestAndLink`.
    mapping(bytes32 => IEPassportIdentityAnchor) public policyEPassportAnchors;

    /// @notice Active consensus link status: `node => policyId => linked`.
    mapping(address => mapping(bytes32 => bool)) public hasPolicyLink;

    /// @notice Whether `node`'s active link on `policyId` is backed by a verified ICAO 9303 ePassport proof.
    mapping(address => mapping(bytes32 => bool)) public hasEPassportHumanAnchor;

    /// @notice Active blinded ledger commitment for a linked node: `node => policyId => commitment`.
    mapping(address => mapping(bytes32 => uint256)) public activeCommitment;

    /// @notice Active scoped nullifier hash for a node on a policy: `node => policyId => nullifierHash`.
    mapping(address => mapping(bytes32 => uint256)) public activeNullifier;

    /// @notice Active scoped ICAO 9303 ePassport nullifier bound to `node` on `policyId`.
    mapping(address => mapping(bytes32 => uint256)) public activeEPassportNullifier;

    /// @notice Permanently killed commitments that can never be replayed:
    ///         `node => policyId => commitment => killed`.
    mapping(address => mapping(bytes32 => mapping(uint256 => bool))) public killedCommitments;

    /// @notice Scoped ZK nullifier registry: `scopeId => nullifierHash => used`.
    mapping(uint256 => mapping(uint256 => bool)) public usedNullifiers;

    /// @notice Original attesting node bound to a used nullifier within a scope:
    ///         `scopeId => nullifierHash => owner`.
    mapping(uint256 => mapping(uint256 => address)) public nullifierOwner;

    /// @notice Scoped ICAO 9303 ePassport nullifier registry: `scopeId => passportNullifier => used`.
    mapping(uint256 => mapping(uint256 => bool)) public usedEPassportNullifiers;

    /// @notice Original attesting node bound to a used ePassport nullifier within a scope.
    mapping(uint256 => mapping(uint256 => address)) public ePassportNullifierOwner;

    /// @notice Pluggable cross-chain verification adapters keyed by canonical `sourceChainId`.
    mapping(bytes32 => IChainAnchor) public chainAnchors;

    /// @notice Verified remote-chain policy links:
    ///         `sourceChainId => sourceSubject => policyId => linked`.
    mapping(bytes32 => mapping(bytes32 => mapping(bytes32 => bool))) public hasExternalPolicyLink;

    /// @notice Active commitment recorded for remote-chain verified links.
    mapping(bytes32 => mapping(bytes32 => mapping(bytes32 => uint256)))
        public externalActiveCommitment;

    // -------------------------------------------------------------------------
    // Events
    // -------------------------------------------------------------------------

    event PolicyRegistered(
        bytes32 indexed policyId,
        uint256 indexed scopeId,
        uint256 policyFieldId,
        uint256 requiredMask,
        uint256 antiPatternMask,
        string metadataUri,
        address indexed creator
    );

    event PolicyEPassportAnchorBound(bytes32 indexed policyId, address indexed ePassportAnchor);

    event LedgerPolicyVerified(
        address indexed node,
        bytes32 indexed policyId,
        uint256 indexed scopeId,
        uint256 ledgerCommitment,
        uint256 nullifierHash
    );

    event EPassportHumanAnchored(
        address indexed node,
        bytes32 indexed policyId,
        uint256 indexed scopeId,
        uint256 passportNullifier,
        bytes32 cscaMerkleRoot,
        address ePassportAnchor
    );

    event SnarkKilled(
        address indexed node,
        bytes32 indexed policyId,
        uint256 oldCommitment,
        uint256 nullifierHash
    );

    event ChainAnchorRegistered(bytes32 indexed sourceChainId, address indexed anchor);

    event ExternalChainAttestationAnchored(
        bytes32 indexed sourceChainId,
        bytes32 indexed sourceSubject,
        bytes32 indexed policyId,
        uint256 scopeId,
        uint256 ledgerCommitment,
        uint256 nullifierHash
    );

    // -------------------------------------------------------------------------
    // Errors
    // -------------------------------------------------------------------------

    error ZeroAddress();
    error UnauthorizedAnchorAdmin();
    error InvalidPolicyId();
    error PolicyAlreadyExists(bytes32 policyId);
    error PolicyFieldIdCollision(uint256 policyFieldId);
    error PolicyNotFound(bytes32 policyId);
    error InvalidMaskRange(uint256 requiredMask, uint256 antiPatternMask);
    error OverlappingPolicyMasks(uint256 requiredMask, uint256 antiPatternMask);
    error InvalidScopeId(uint256 scopeId);
    error FieldElementOutOfRange(uint256 value);
    error StaleSnarkKilled(bytes32 policyId, uint256 commitment);
    error NullifierAlreadyUsed(uint256 scopeId, uint256 nullifierHash);
    error InvalidGroth16Proof();
    error NoActivePolicyLink(address node, bytes32 policyId);
    error CommitmentMismatch(uint256 expectedCommitment, uint256 providedCommitment);
    error AnchorNotRegistered(bytes32 sourceChainId);
    error AnchorChainIdMismatch(bytes32 expectedChainId, bytes32 actualChainId);
    error AnchorScopeMismatch(uint256 expectedScopeId, uint256 providedScopeId);
    error InvalidAnchorProof();
    error EPassportAnchorRequired(bytes32 policyId);
    error EPassportAnchorNotConfigured(bytes32 policyId);
    error EPassportSubjectMismatch(address expectedSubject, address providedSubject);
    error EPassportPolicyMismatch(bytes32 expectedPolicyId, bytes32 providedPolicyId);
    error EPassportScopeMismatch(uint256 expectedScopeId, uint256 providedScopeId);
    error EPassportNullifierAlreadyUsed(uint256 scopeId, uint256 passportNullifier);
    error InvalidEPassportProof();

    constructor(address _verifier) {
        if (_verifier == address(0)) revert ZeroAddress();
        verifier = IGroth16VerifierV2(_verifier);
        anchorAdmin = msg.sender;
    }

    // -------------------------------------------------------------------------
    // Permissionless Policy Registration (Consensus Instead of Dictate)
    // -------------------------------------------------------------------------

    /// @notice Permissionlessly register a faction/neocloud/ISP/governance policy.
    /// @dev Sets `scopeId` equal to the canonical BN254 field ID of `policyId`.
    function registerPolicy(
        bytes32 policyId,
        uint256 requiredMask,
        uint256 antiPatternMask,
        string calldata metadataUri
    ) external {
        uint256 policyFieldId = uint256(policyId) % SNARK_SCALAR_FIELD;
        _registerPolicy(policyId, policyFieldId, policyFieldId, requiredMask, antiPatternMask, metadataUri);
    }

    /// @notice Permissionlessly register a policy bound to an explicit faction `scopeId`.
    function registerPolicyWithScope(
        bytes32 policyId,
        uint256 scopeId,
        uint256 requiredMask,
        uint256 antiPatternMask,
        string calldata metadataUri
    ) external {
        uint256 policyFieldId = uint256(policyId) % SNARK_SCALAR_FIELD;
        _registerPolicy(policyId, policyFieldId, scopeId, requiredMask, antiPatternMask, metadataUri);
    }

    /// @notice Permissionlessly register a policy bound to an ICAO 9303 ePassport NFC
    ///         human-uniqueness verifier (`IEPassportIdentityAnchor`, e.g. OpenPassport/Self
    ///         or ZKPassport verifying against the US State Dept CSCA public key).
    function registerPolicyWithEPassportAnchor(
        bytes32 policyId,
        uint256 scopeId,
        uint256 requiredMask,
        uint256 antiPatternMask,
        address ePassportAnchor,
        string calldata metadataUri
    ) external {
        if (ePassportAnchor == address(0)) revert ZeroAddress();
        uint256 policyFieldId = uint256(policyId) % SNARK_SCALAR_FIELD;
        _registerPolicy(policyId, policyFieldId, scopeId, requiredMask, antiPatternMask, metadataUri);
        policyEPassportAnchors[policyId] = IEPassportIdentityAnchor(ePassportAnchor);
        emit PolicyEPassportAnchorBound(policyId, ePassportAnchor);
    }

    function _registerPolicy(
        bytes32 policyId,
        uint256 policyFieldId,
        uint256 scopeId,
        uint256 requiredMask,
        uint256 antiPatternMask,
        string calldata metadataUri
    ) internal {
        if (policyId == bytes32(0) || policyFieldId == 0) revert InvalidPolicyId();
        if (policies[policyId].exists) revert PolicyAlreadyExists(policyId);
        if (usedPolicyFieldIds[policyFieldId]) revert PolicyFieldIdCollision(policyFieldId);
        if (scopeId == 0 || scopeId >= SNARK_SCALAR_FIELD) revert InvalidScopeId(scopeId);
        if (requiredMask > MAX_MASK || antiPatternMask > MAX_MASK) {
            revert InvalidMaskRange(requiredMask, antiPatternMask);
        }
        if ((requiredMask & antiPatternMask) != 0) {
            revert OverlappingPolicyMasks(requiredMask, antiPatternMask);
        }

        usedPolicyFieldIds[policyFieldId] = true;
        policies[policyId] = PolicySpec({
            policyId: policyId,
            policyFieldId: policyFieldId,
            scopeId: scopeId,
            requiredMask: requiredMask,
            antiPatternMask: antiPatternMask,
            metadataUri: metadataUri,
            creator: msg.sender,
            createdAt: uint64(block.timestamp),
            exists: true
        });

        emit PolicyRegistered(
            policyId,
            scopeId,
            policyFieldId,
            requiredMask,
            antiPatternMask,
            metadataUri,
            msg.sender
        );
    }

    // -------------------------------------------------------------------------
    // Real Groth16 V2 On-Chain Attestation & Scoped Sybil Protection
    // -------------------------------------------------------------------------

    /// @notice Verify a 6-input BN254 Groth16 V2 proof on-chain and link `msg.sender` to `policyId`.
    /// @dev Public inputs (`policyFieldId`, `scopeId`, packed uint64 `requiredMask`, packed uint64
    ///      `antiPatternMask`) are pulled authoritatively from on-chain policy storage.
    function attestAndLink(
        bytes32 policyId,
        uint256 ledgerCommitment,
        uint256 nullifierHash,
        uint256[2] calldata a,
        uint256[2][2] calldata b,
        uint256[2] calldata c
    ) external {
        if (address(policyEPassportAnchors[policyId]) != address(0)) {
            revert EPassportAnchorRequired(policyId);
        }
        _verifyAndLinkLedgerProof(policyId, ledgerCommitment, nullifierHash, a, b, c);
    }

    /// @notice Atomically verify BOTH a 6-input BN254 Groth16 V2 Verified Ledger proof AND an
    ///         ICAO 9303 ePassport NFC chip ZK proof (`IEPassportIdentityAnchor`) with zero PII
    ///         and zero government API calls (e.g., genesis human attestation by `atlas3d.eth`).
    function attestWithEPassport(
        bytes32 policyId,
        uint256 ledgerCommitment,
        uint256 nullifierHash,
        uint256[2] calldata a,
        uint256[2][2] calldata b,
        uint256[2] calldata c,
        EPassportAttestationProof calldata ePassportProof
    ) external {
        PolicySpec storage policy = policies[policyId];
        if (!policy.exists) revert PolicyNotFound(policyId);

        IEPassportIdentityAnchor idAnchor = policyEPassportAnchors[policyId];
        if (address(idAnchor) == address(0)) revert EPassportAnchorNotConfigured(policyId);

        if (ePassportProof.subject != msg.sender) {
            revert EPassportSubjectMismatch(msg.sender, ePassportProof.subject);
        }
        if (ePassportProof.policyId != policyId) {
            revert EPassportPolicyMismatch(policyId, ePassportProof.policyId);
        }
        if (ePassportProof.scopeId != policy.scopeId) {
            revert EPassportScopeMismatch(policy.scopeId, ePassportProof.scopeId);
        }
        if (ePassportProof.passportNullifier >= SNARK_SCALAR_FIELD) {
            revert FieldElementOutOfRange(ePassportProof.passportNullifier);
        }

        uint256 scopeId = policy.scopeId;
        if (usedEPassportNullifiers[scopeId][ePassportProof.passportNullifier]) {
            if (
                ePassportNullifierOwner[scopeId][ePassportProof.passportNullifier] != msg.sender ||
                hasPolicyLink[msg.sender][policyId]
            ) {
                revert EPassportNullifierAlreadyUsed(scopeId, ePassportProof.passportNullifier);
            }
        }

        PolicySpec memory policyMem = policy;
        if (!idAnchor.verifyEPassportProof(ePassportProof, policyMem)) {
            revert InvalidEPassportProof();
        }

        _verifyAndLinkLedgerProof(policyId, ledgerCommitment, nullifierHash, a, b, c);

        usedEPassportNullifiers[scopeId][ePassportProof.passportNullifier] = true;
        ePassportNullifierOwner[scopeId][ePassportProof.passportNullifier] = msg.sender;
        hasEPassportHumanAnchor[msg.sender][policyId] = true;
        activeEPassportNullifier[msg.sender][policyId] = ePassportProof.passportNullifier;

        emit EPassportHumanAnchored(
            msg.sender,
            policyId,
            scopeId,
            ePassportProof.passportNullifier,
            ePassportProof.cscaMerkleRoot,
            address(idAnchor)
        );
    }

    function _verifyAndLinkLedgerProof(
        bytes32 policyId,
        uint256 ledgerCommitment,
        uint256 nullifierHash,
        uint256[2] calldata a,
        uint256[2][2] calldata b,
        uint256[2] calldata c
    ) internal {
        PolicySpec storage policy = policies[policyId];
        if (!policy.exists) revert PolicyNotFound(policyId);
        if (ledgerCommitment >= SNARK_SCALAR_FIELD) revert FieldElementOutOfRange(ledgerCommitment);
        if (nullifierHash >= SNARK_SCALAR_FIELD) revert FieldElementOutOfRange(nullifierHash);
        if (killedCommitments[msg.sender][policyId][ledgerCommitment]) {
            revert StaleSnarkKilled(policyId, ledgerCommitment);
        }

        uint256 scopeId = policy.scopeId;
        if (usedNullifiers[scopeId][nullifierHash]) {
            if (
                nullifierOwner[scopeId][nullifierHash] != msg.sender ||
                hasPolicyLink[msg.sender][policyId]
            ) {
                revert NullifierAlreadyUsed(scopeId, nullifierHash);
            }
        }

        uint256[6] memory pubSignals = [
            ledgerCommitment,
            policy.policyFieldId,
            scopeId,
            nullifierHash,
            policy.requiredMask,
            policy.antiPatternMask
        ];

        bool ok = verifier.verifyProof(a, b, c, pubSignals);
        if (!ok) revert InvalidGroth16Proof();

        usedNullifiers[scopeId][nullifierHash] = true;
        nullifierOwner[scopeId][nullifierHash] = msg.sender;
        hasPolicyLink[msg.sender][policyId] = true;
        activeCommitment[msg.sender][policyId] = ledgerCommitment;
        activeNullifier[msg.sender][policyId] = nullifierHash;

        emit LedgerPolicyVerified(msg.sender, policyId, scopeId, ledgerCommitment, nullifierHash);
    }

    // -------------------------------------------------------------------------
    // Explicit On-Chain SNARK-Kill (No Stale SNARK Retained)
    // -------------------------------------------------------------------------

    /// @notice Explicitly kill a stale SNARK on-chain and revoke network access before
    ///         re-attesting with fresh counterfactual/ledger data.
    function revokeOrKillSnark(bytes32 policyId, uint256 oldCommitment) external {
        if (!hasPolicyLink[msg.sender][policyId]) {
            revert NoActivePolicyLink(msg.sender, policyId);
        }
        uint256 currentCommitment = activeCommitment[msg.sender][policyId];
        if (currentCommitment != oldCommitment) {
            revert CommitmentMismatch(currentCommitment, oldCommitment);
        }

        hasPolicyLink[msg.sender][policyId] = false;
        hasEPassportHumanAnchor[msg.sender][policyId] = false;
        activeCommitment[msg.sender][policyId] = 0;
        killedCommitments[msg.sender][policyId][oldCommitment] = true;

        emit SnarkKilled(
            msg.sender,
            policyId,
            oldCommitment,
            activeNullifier[msg.sender][policyId]
        );
    }

    // -------------------------------------------------------------------------
    // Pure Consensus Gating (No Match -> No Link)
    // -------------------------------------------------------------------------

    /// @notice Returns true iff `policyId` exists and `node` holds a live, unrevoked ZK link.
    function canAccessNetwork(address node, bytes32 policyId) external view returns (bool) {
        return policies[policyId].exists && hasPolicyLink[node][policyId];
    }

    /// @notice Returns true iff `node` holds BOTH a live Verified Ledger ZK link AND a verified
    ///         ICAO 9303 ePassport human-uniqueness anchor on `policyId`.
    function canAccessNetworkWithHumanAnchor(address node, bytes32 policyId)
        external
        view
        returns (bool)
    {
        return policies[policyId].exists &&
            hasPolicyLink[node][policyId] &&
            hasEPassportHumanAnchor[node][policyId];
    }

    // -------------------------------------------------------------------------
    // Chain-Agnostic Cross-Chain Anchor Registry & Relay Hook
    // -------------------------------------------------------------------------

    /// @notice Register or update a pluggable `IChainAnchor` adapter for an external chain.
    function registerChainAnchor(bytes32 sourceChainId, address anchor) external {
        if (msg.sender != anchorAdmin) revert UnauthorizedAnchorAdmin();
        if (anchor == address(0)) revert ZeroAddress();
        bytes32 adapterChainId = IChainAnchor(anchor).sourceChainId();
        if (adapterChainId != sourceChainId) {
            revert AnchorChainIdMismatch(sourceChainId, adapterChainId);
        }
        chainAnchors[sourceChainId] = IChainAnchor(anchor);
        emit ChainAnchorRegistered(sourceChainId, anchor);
    }

    /// @notice Transfer `anchorAdmin` (e.g., to a multisig or DAO timelock before Mainnet).
    function transferAnchorAdmin(address newAdmin) external {
        if (msg.sender != anchorAdmin) revert UnauthorizedAnchorAdmin();
        if (newAdmin == address(0)) revert ZeroAddress();
        anchorAdmin = newAdmin;
    }

    /// @notice Relay and anchor a verified attestation originating on an external chain
    ///         (Base, Arbitrum, Optimism, Solana, Cosmos/IBC, Sui, or Bitcoin L2) through
    ///         its registered `IChainAnchor` verifier.
    function anchorExternalChainAttestation(AnchorProof calldata anchor) external {
        PolicySpec storage policy = policies[anchor.policyId];
        if (!policy.exists) revert PolicyNotFound(anchor.policyId);

        IChainAnchor adapter = chainAnchors[anchor.sourceChainId];
        if (address(adapter) == address(0)) revert AnchorNotRegistered(anchor.sourceChainId);

        if (anchor.scopeId != policy.scopeId) {
            revert AnchorScopeMismatch(policy.scopeId, anchor.scopeId);
        }
        if (anchor.ledgerCommitment >= SNARK_SCALAR_FIELD) {
            revert FieldElementOutOfRange(anchor.ledgerCommitment);
        }
        if (anchor.nullifierHash >= SNARK_SCALAR_FIELD) {
            revert FieldElementOutOfRange(anchor.nullifierHash);
        }
        if (usedNullifiers[policy.scopeId][anchor.nullifierHash]) {
            revert NullifierAlreadyUsed(policy.scopeId, anchor.nullifierHash);
        }

        PolicySpec memory policyMem = policy;
        bool valid = adapter.verifyAnchorProof(anchor, policyMem);
        if (!valid) revert InvalidAnchorProof();

        usedNullifiers[policy.scopeId][anchor.nullifierHash] = true;
        hasExternalPolicyLink[anchor.sourceChainId][anchor.sourceSubject][anchor.policyId] = true;
        externalActiveCommitment[anchor.sourceChainId][anchor.sourceSubject][anchor.policyId] =
            anchor.ledgerCommitment;

        emit ExternalChainAttestationAnchored(
            anchor.sourceChainId,
            anchor.sourceSubject,
            anchor.policyId,
            policy.scopeId,
            anchor.ledgerCommitment,
            anchor.nullifierHash
        );
    }

    /// @notice Consensus gating check for anchored remote-chain subjects.
    function canExternalSubjectAccessNetwork(
        bytes32 sourceChainId,
        bytes32 sourceSubject,
        bytes32 policyId
    ) external view returns (bool) {
        return policies[policyId].exists && hasExternalPolicyLink[sourceChainId][sourceSubject][policyId];
    }
}
