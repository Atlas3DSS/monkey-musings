// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IChainAnchor, AnchorProof, PolicySpec} from "./IChainAnchor.sol";

/// @notice Minimal interface matching snarkjs-generated `Groth16Verifier.sol` (132 public signals).
interface IGroth16Verifier {
    function verifyProof(
        uint256[2] calldata _pA,
        uint256[2][2] calldata _pB,
        uint256[2] calldata _pC,
        uint256[132] calldata _pubSignals
    ) external view returns (bool);
}

/// @title VerifiedLedgerConsensus
/// @notice Permissionless ZK policy consensus and scoped Sybil-resistant network gating.
/// @dev
///   - Any faction, neocloud, ISP, or governance collective can permissionlessly register
///     a policy `(requiredMask, antiPatternMask)` — consensus instead of dictate.
///   - Nodes prove in zero knowledge (BN254 Groth16 via EVM precompile 0x08) that their
///     private local Verified Ledger satisfies every required bit and contains zero
///     forbidden anti-patterns, without revealing any private ledger entries or PII.
///   - Scoped ZK Nullifier (`Poseidon(2)(identitySecret, scopeId)`) enforces exact
///     1-per-anchor uniqueness per `scopeId` while preserving cross-scope unlinkability.
///     Physical human uniqueness comes from the policy-selected identity anchor
///     (ZK-Passport/eID, hardware key + economic stake, or federated web-of-trust).
///   - `revokeOrKillSnark` explicitly kills stale SNARKs on-chain and permanently bans
///     replay of the killed commitment before fresh re-attestation.
contract VerifiedLedgerConsensus {
    /// @notice BN254 scalar field modulus r.
    uint256 public constant SNARK_SCALAR_FIELD =
        21888242871839275222246405745257275088548364400416034343698204186575808495617;

    /// @notice Number of pattern bits verified by the Groth16 circuit.
    uint256 public constant MASK_BITS = 64;

    /// @notice Maximum valid 64-bit bitmask.
    uint256 public constant MAX_MASK = type(uint64).max;

    /// @notice Real BN254 Groth16 verifier contract using EIP-197 ecPairing precompile (0x08).
    IGroth16Verifier public immutable verifier;

    /// @notice Admin governing only cross-chain `IChainAnchor` adapter registration.
    /// @dev Core policy registration (`registerPolicy`) and attestation (`attestAndLink`)
    ///      are 100% permissionless.
    address public anchorAdmin;

    /// @notice Registered faction/network policies keyed by `policyId`.
    mapping(bytes32 => PolicySpec) public policies;

    /// @notice Prevents two distinct `bytes32` policyIds from colliding modulo `SNARK_SCALAR_FIELD`.
    mapping(uint256 => bool) public usedPolicyFieldIds;

    /// @notice Active consensus link status: `node => policyId => linked`.
    mapping(address => mapping(bytes32 => bool)) public hasPolicyLink;

    /// @notice Active blinded ledger commitment for a linked node: `node => policyId => commitment`.
    mapping(address => mapping(bytes32 => uint256)) public activeCommitment;

    /// @notice Active scoped nullifier hash for a node on a policy: `node => policyId => nullifierHash`.
    mapping(address => mapping(bytes32 => uint256)) public activeNullifier;

    /// @notice Permanently killed commitments that can never be replayed:
    ///         `node => policyId => commitment => killed`.
    mapping(address => mapping(bytes32 => mapping(uint256 => bool))) public killedCommitments;

    /// @notice Scoped ZK nullifier registry: `scopeId => nullifierHash => used`.
    mapping(uint256 => mapping(uint256 => bool)) public usedNullifiers;

    /// @notice Original attesting node bound to a used nullifier within a scope:
    ///         `scopeId => nullifierHash => owner`.
    mapping(uint256 => mapping(uint256 => address)) public nullifierOwner;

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

    event LedgerPolicyVerified(
        address indexed node,
        bytes32 indexed policyId,
        uint256 indexed scopeId,
        uint256 ledgerCommitment,
        uint256 nullifierHash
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

    constructor(address _verifier) {
        if (_verifier == address(0)) revert ZeroAddress();
        verifier = IGroth16Verifier(_verifier);
        anchorAdmin = msg.sender;
    }

    // -------------------------------------------------------------------------
    // Permissionless Policy Registration (Consensus Instead of Dictate)
    // -------------------------------------------------------------------------

    /// @notice Permissionlessly register a faction/neocloud/ISP/governance policy.
    /// @dev Sets `scopeId` equal to the canonical BN254 field ID of `policyId` so every
    ///      policy automatically receives its own isolated Sybil-resistance scope.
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
    /// @dev Allows multiple policies within one faction to share a common Sybil scope
    ///      or distinct factions to assign explicit human-readable scope IDs.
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
    // Real Groth16 On-Chain Attestation & Scoped Sybil Protection
    // -------------------------------------------------------------------------

    /// @notice Verify a real BN254 Groth16 proof on-chain and link `msg.sender` to `policyId`.
    /// @dev Public inputs (`policyFieldId`, `scopeId`, `requiredMaskBits[64]`,
    ///      `antiPatternMaskBits[64]`) are constructed authoritatively from on-chain policy
    ///      storage so callers cannot forge masks, policies, or Sybil scopes.
    function attestAndLink(
        bytes32 policyId,
        uint256 ledgerCommitment,
        uint256 nullifierHash,
        uint256[2] calldata a,
        uint256[2][2] calldata b,
        uint256[2] calldata c
    ) external {
        PolicySpec storage policy = policies[policyId];
        if (!policy.exists) revert PolicyNotFound(policyId);
        if (ledgerCommitment >= SNARK_SCALAR_FIELD) revert FieldElementOutOfRange(ledgerCommitment);
        if (nullifierHash >= SNARK_SCALAR_FIELD) revert FieldElementOutOfRange(nullifierHash);
        if (killedCommitments[msg.sender][policyId][ledgerCommitment]) {
            revert StaleSnarkKilled(policyId, ledgerCommitment);
        }

        uint256 scopeId = policy.scopeId;
        if (usedNullifiers[scopeId][nullifierHash]) {
            // Sybil protection: reject ANY second wallet trying to reuse this nullifier in `scopeId`,
            // and reject duplicate active attestations. Only the exact original node that already
            // killed its stale SNARK via `revokeOrKillSnark` may re-attest with a fresh commitment.
            if (
                nullifierOwner[scopeId][nullifierHash] != msg.sender ||
                hasPolicyLink[msg.sender][policyId]
            ) {
                revert NullifierAlreadyUsed(scopeId, nullifierHash);
            }
        }

        uint256[132] memory pubSignals = _buildPublicSignals(
            ledgerCommitment,
            policy.policyFieldId,
            scopeId,
            nullifierHash,
            policy.requiredMask,
            policy.antiPatternMask
        );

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
    /// @dev Permanently marks `oldCommitment` in `killedCommitments` so the stale SNARK
    ///      can never be replayed. Preserves `usedNullifiers[scopeId][nullifierHash] = true`
    ///      so no Sybil wallet can hijack the nullifier.
    function revokeOrKillSnark(bytes32 policyId, uint256 oldCommitment) external {
        if (!hasPolicyLink[msg.sender][policyId]) {
            revert NoActivePolicyLink(msg.sender, policyId);
        }
        uint256 currentCommitment = activeCommitment[msg.sender][policyId];
        if (currentCommitment != oldCommitment) {
            revert CommitmentMismatch(currentCommitment, oldCommitment);
        }

        hasPolicyLink[msg.sender][policyId] = false;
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

    // -------------------------------------------------------------------------
    // Internal Public Signal Packing (Matches Circom VerifiedLedgerPolicy(64))
    // -------------------------------------------------------------------------

    function _buildPublicSignals(
        uint256 ledgerCommitment,
        uint256 policyFieldId,
        uint256 scopeId,
        uint256 nullifierHash,
        uint256 requiredMask,
        uint256 antiPatternMask
    ) internal pure returns (uint256[132] memory pubSignals) {
        pubSignals[0] = ledgerCommitment;
        pubSignals[1] = policyFieldId;
        pubSignals[2] = scopeId;
        pubSignals[3] = nullifierHash;

        unchecked {
            for (uint256 i = 0; i < MASK_BITS; ++i) {
                pubSignals[4 + i] = (requiredMask >> i) & 1;
                pubSignals[68 + i] = (antiPatternMask >> i) & 1;
            }
        }
    }
}
