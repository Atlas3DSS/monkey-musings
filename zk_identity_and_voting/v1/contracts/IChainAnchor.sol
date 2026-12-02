// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title Canonical Chain Identifiers and Chain-Agnostic Attestation Anchor Interfaces
/// @notice Provides chain-agnostic structs and pluggable cross-chain verification hooks
///         so Verified Ledger ZK policy consensus is never locked to a single L1/L2.
enum ChainFamily {
    ETHEREUM_NATIVE,
    EVM_L2,
    SOLANA,
    COSMOS_IBC,
    SUI,
    BITCOIN_L2
}

/// @notice Canonical bytes32 chain identifiers for cross-chain anchor routing.
library CanonicalChainIds {
    bytes32 internal constant ETHEREUM_MAINNET = keccak256("eip155:1");
    bytes32 internal constant ETHEREUM_SEPOLIA = keccak256("eip155:11155111");
    bytes32 internal constant BASE_MAINNET = keccak256("eip155:8453");
    bytes32 internal constant ARBITRUM_ONE = keccak256("eip155:42161");
    bytes32 internal constant OPTIMISM_MAINNET = keccak256("eip155:10");
    bytes32 internal constant SOLANA_MAINNET = keccak256("solana:5eykt4UsFv8P8NJdTREpY1vzqKqZKvdp");
    bytes32 internal constant COSMOS_HUB_IBC = keccak256("cosmos:cosmoshub-4");
    bytes32 internal constant SUI_MAINNET = keccak256("sui:mainnet");
    bytes32 internal constant BITCOIN_L2 = keccak256("bitcoin-l2:canonical");
}

/// @notice Canonical on-chain policy specification registered permissionlessly by any
///         faction, neocloud, ISP, or governance collective.
struct PolicySpec {
    bytes32 policyId;
    uint256 policyFieldId;
    uint256 scopeId;
    uint256 requiredMask;
    uint256 antiPatternMask;
    string metadataUri;
    address creator;
    uint64 createdAt;
    bool exists;
}

/// @notice Canonical cross-chain attestation envelope verified by an `IChainAnchor` adapter.
struct AnchorProof {
    bytes32 sourceChainId;
    ChainFamily chainFamily;
    bytes32 policyId;
    uint256 scopeId;
    uint256 ledgerCommitment;
    uint256 nullifierHash;
    /// @dev 32-byte canonical representation of the remote node identity:
    ///      EVM address left-padded, Solana Ed25519 pubkey, Sui 32-byte address,
    ///      Cosmos account hash, or Bitcoin Taproot x-only pubkey.
    bytes32 sourceSubject;
    /// @dev Chain-specific cryptographic proof payload (e.g., Groth16 proof + light-client
    ///      header/storage proof, IBC ICS-23 packet proof, or Sui checkpoint certificate).
    bytes proofPayload;
    uint64 attestedAt;
}

/// @notice Chain-agnostic verification interface for anchoring remote-chain ZK attestations.
interface IChainAnchor {
    /// @notice Returns the chain family handled by this anchor adapter.
    function chainFamily() external view returns (ChainFamily);

    /// @notice Returns the canonical bytes32 source chain identifier handled by this adapter.
    function sourceChainId() external view returns (bytes32);

    /// @notice Verifies an external-chain attestation against the canonical policy spec.
    /// @dev Implementations MUST verify cryptographic validity (light client / bridge / ZK proof)
    ///      and MUST bind `policy.policyId`, `policy.scopeId`, `policy.requiredMask`, and
    ///      `policy.antiPatternMask` so proofs cannot be replayed across policies or scopes.
    function verifyAnchorProof(AnchorProof calldata anchor, PolicySpec calldata policy)
        external
        view
        returns (bool);
}

/// @notice Ethereum Native adapter hook (BN254 Groth16 via EIP-197 ecPairing precompile 0x08).
interface IEthereumNativeAnchor is IChainAnchor {
    /// @notice Returns the local Groth16 verifier address backed by precompile 0x08.
    function groth16Verifier() external view returns (address);
}

/// @notice EVM L2 adapter hook for Base, Arbitrum, and Optimism.
/// @dev Intended to verify L2 state-root / storage inclusion proofs (EIP-1186 `eth_getProof`)
///      against finalized L2 output roots or canonical bridge cross-domain messages.
interface IEvmL2Anchor is IChainAnchor {
    /// @notice Returns the EVM chain ID (e.g., 8453 Base, 42161 Arbitrum One, 10 Optimism).
    function evmChainId() external view returns (uint256);

    /// @notice Returns the canonical L2 consensus contract deployed on the remote EVM L2.
    function remoteConsensusContract() external view returns (address);
}

/// @notice Solana adapter hook (Solana `alt_bn128` syscalls + verified slot/state proof).
/// @dev Intended to verify a Wormhole / light-client VAA or ZK state proof of a Solana program
///      account storing a verified `VerifiedLedgerPolicy` Groth16 attestation.
interface ISolanaAnchor is IChainAnchor {
    /// @notice Returns the 32-byte Solana program ID owning the remote attestation PDA accounts.
    function solanaProgramId() external view returns (bytes32);
}

/// @notice Cosmos / IBC adapter hook (Tendermint/CometBFT light-client + ICS-23 Merkle proof).
/// @dev Intended to verify an IBC packet or CosmWasm contract state proof showing a verified
///      BN254 Groth16 attestation on the source Cosmos chain.
interface ICosmosIbcAnchor is IChainAnchor {
    /// @notice Returns the IBC channel/port binding identifier on the source Cosmos chain.
    function ibcChannelBinding() external view returns (bytes32);
}

/// @notice Sui adapter hook (Sui native `sui::groth16` BN254 verify + Mysten/Mysticeti checkpoint cert).
/// @dev Intended to verify a validator-quorum-signed Sui checkpoint certificate committing to
///      an on-chain Move object emitted after native BN254 Groth16 verification.
interface ISuiAnchor is IChainAnchor {
    /// @notice Returns the 32-byte Sui Move package ID that verifies Groth16 policy attestations.
    function suiPackageId() external view returns (bytes32);
}

/// @notice Bitcoin L2 adapter hook (BitVM2 / Taproot-anchored ZK rollup state proof).
/// @dev Intended to verify a Bitcoin L2 finalized state root / fraud-proof-settled or ZK-proved
///      settlement commitment referencing a verified Groth16 policy attestation.
interface IBitcoinL2Anchor is IChainAnchor {
    /// @notice Returns the canonical Bitcoin L2 settlement commitment / Taproot script root.
    function bitcoinL2SettlementRoot() external view returns (bytes32);
}
