// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ChainFamily, IEthereumNativeAnchor, AnchorProof, PolicySpec} from "./IChainAnchor.sol";
import {IGroth16Verifier} from "./VerifiedLedgerConsensus.sol";

/// @title EthereumNativeAnchor
/// @notice Reference `IEthereumNativeAnchor` implementation verifying ABI-encoded BN254 Groth16
///         proofs directly via the deployed `Groth16Verifier` (EIP-197 precompile 0x08).
/// @dev Can be instantiated for Ethereum Native or any EVM L2 chain ID whose proof payload
///      carries the raw Groth16 `(a, b, c)` tuple for trustless direct verification.
contract EthereumNativeAnchor is IEthereumNativeAnchor {
    ChainFamily private immutable _chainFamily;
    bytes32 private immutable _sourceChainId;
    IGroth16Verifier private immutable _verifier;

    error ZeroAddress();

    constructor(ChainFamily family_, bytes32 sourceChainId_, address verifier_) {
        if (verifier_ == address(0)) revert ZeroAddress();
        _chainFamily = family_;
        _sourceChainId = sourceChainId_;
        _verifier = IGroth16Verifier(verifier_);
    }

    function chainFamily() external view override returns (ChainFamily) {
        return _chainFamily;
    }

    function sourceChainId() external view override returns (bytes32) {
        return _sourceChainId;
    }

    function groth16Verifier() external view override returns (address) {
        return address(_verifier);
    }

    /// @notice Verifies `anchor.proofPayload` (ABI-encoded `(uint256[2], uint256[2][2], uint256[2])`)
    ///         against the canonical `policy` bitmasks, `policyFieldId`, and `scopeId`.
    function verifyAnchorProof(AnchorProof calldata anchor, PolicySpec calldata policy)
        external
        view
        override
        returns (bool)
    {
        if (anchor.sourceChainId != _sourceChainId) return false;
        if (anchor.chainFamily != _chainFamily) return false;
        if (anchor.policyId != policy.policyId) return false;
        if (anchor.scopeId != policy.scopeId) return false;

        (uint256[2] memory a, uint256[2][2] memory b, uint256[2] memory c) =
            abi.decode(anchor.proofPayload, (uint256[2], uint256[2][2], uint256[2]));

        uint256[132] memory pubSignals;
        pubSignals[0] = anchor.ledgerCommitment;
        pubSignals[1] = policy.policyFieldId;
        pubSignals[2] = policy.scopeId;
        pubSignals[3] = anchor.nullifierHash;

        unchecked {
            for (uint256 i = 0; i < 64; ++i) {
                pubSignals[4 + i] = (policy.requiredMask >> i) & 1;
                pubSignals[68 + i] = (policy.antiPatternMask >> i) & 1;
            }
        }

        return _verifier.verifyProof(a, b, c, pubSignals);
    }
}
