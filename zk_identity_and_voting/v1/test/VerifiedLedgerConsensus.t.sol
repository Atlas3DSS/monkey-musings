// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {TestBase} from "./TestBase.sol";
import {ProofFixtures} from "./ProofFixtures.sol";
import {Groth16Verifier} from "../contracts/Groth16Verifier.sol";
import {VerifiedLedgerConsensus} from "../contracts/VerifiedLedgerConsensus.sol";
import {EthereumNativeAnchor} from "../contracts/EthereumNativeAnchor.sol";
import {
    ChainFamily,
    CanonicalChainIds,
    AnchorProof
} from "../contracts/IChainAnchor.sol";

/// @title VerifiedLedgerConsensusTest
/// @notice End-to-end Foundry tests exercising REAL BN254 Groth16 proofs (zero mocks)
///         against `Groth16Verifier.sol` (EIP-197 precompile 0x08) and `VerifiedLedgerConsensus.sol`.
contract VerifiedLedgerConsensusTest is TestBase {
    Groth16Verifier internal verifier;
    VerifiedLedgerConsensus internal consensus;
    EthereumNativeAnchor internal baseAnchor;

    address internal constant FACTION_ALPHA_ADMIN = address(0xA101);
    address internal constant FACTION_BETA_ADMIN = address(0xB202);
    address internal constant WALLET_1 = address(0x1111);
    address internal constant WALLET_2 = address(0x2222);
    address internal constant WALLET_3 = address(0x3333);

    function setUp() public {
        verifier = new Groth16Verifier();
        consensus = new VerifiedLedgerConsensus(address(verifier));
        baseAnchor = new EthereumNativeAnchor(
            ChainFamily.EVM_L2,
            CanonicalChainIds.BASE_MAINNET,
            address(verifier)
        );
    }

    function _registerAlpha() internal returns (ProofFixtures.ProofFixture memory f) {
        f = ProofFixtures.alphaValid();
        vm.prank(FACTION_ALPHA_ADMIN);
        consensus.registerPolicyWithScope(
            f.policyId,
            f.scopeId,
            f.requiredMask,
            f.antiPatternMask,
            "ipfs://verified-ledger/faction-alpha-v1"
        );
    }

    function _registerBeta() internal returns (ProofFixtures.ProofFixture memory f) {
        f = ProofFixtures.betaSameIdentity();
        vm.prank(FACTION_BETA_ADMIN);
        consensus.registerPolicyWithScope(
            f.policyId,
            f.scopeId,
            f.requiredMask,
            f.antiPatternMask,
            "ipfs://verified-ledger/faction-beta-strict-v1"
        );
    }

    /// @notice 1. Valid real Groth16 proof registers link, stores commitment & nullifier, emits event.
    function test_RegisterPolicyAndValidGroth16Attestation() public {
        ProofFixtures.ProofFixture memory f = _registerAlpha();

        assertFalse(
            consensus.canAccessNetwork(WALLET_1, f.policyId),
            "unattested wallet must not access network"
        );

        vm.expectEmit(true, true, true, true);
        emit VerifiedLedgerConsensus.LedgerPolicyVerified(
            WALLET_1,
            f.policyId,
            f.scopeId,
            f.ledgerCommitment,
            f.nullifierHash
        );

        vm.prank(WALLET_1);
        consensus.attestAndLink(
            f.policyId,
            f.ledgerCommitment,
            f.nullifierHash,
            f.a,
            f.b,
            f.c
        );

        assertTrue(consensus.canAccessNetwork(WALLET_1, f.policyId), "wallet 1 must be linked");
        assertEq(
            consensus.activeCommitment(WALLET_1, f.policyId),
            f.ledgerCommitment,
            "commitment mismatch"
        );
        assertEq(
            consensus.activeNullifier(WALLET_1, f.policyId),
            f.nullifierHash,
            "nullifier mismatch"
        );
        assertTrue(
            consensus.usedNullifiers(f.scopeId, f.nullifierHash),
            "nullifier must be marked used"
        );
    }

    /// @notice 2. Pure consensus gating: no match / unattested / unregistered policy -> no link.
    function test_NoMatchNoLink_UnattestedAndUnregistered() public {
        ProofFixtures.ProofFixture memory alpha = _registerAlpha();
        ProofFixtures.ProofFixture memory beta = _registerBeta();

        // Wallet 1 attests to Faction Alpha ONLY
        vm.prank(WALLET_1);
        consensus.attestAndLink(
            alpha.policyId,
            alpha.ledgerCommitment,
            alpha.nullifierHash,
            alpha.a,
            alpha.b,
            alpha.c
        );

        assertTrue(consensus.canAccessNetwork(WALLET_1, alpha.policyId), "alpha link active");
        assertFalse(
            consensus.canAccessNetwork(WALLET_1, beta.policyId),
            "linking on alpha must never bypass stricter beta"
        );
        assertFalse(
            consensus.canAccessNetwork(WALLET_2, alpha.policyId),
            "unattested wallet 2 cannot access alpha"
        );
        assertFalse(
            consensus.canAccessNetwork(WALLET_1, keccak256("UNREGISTERED_POLICY")),
            "unregistered policy must return false"
        );
    }

    /// @notice 3. Policy-ID quadratic binding prevents cross-policy replay even with identical masks & scope!
    function test_WrongPolicyReplayReverts() public {
        ProofFixtures.ProofFixture memory alpha = _registerAlpha();

        // Register FACTION_GAMMA with IDENTICAL requiredMask, antiPatternMask, and scopeId as Alpha
        consensus.registerPolicyWithScope(
            ProofFixtures.POLICY_GAMMA,
            alpha.scopeId,
            alpha.requiredMask,
            alpha.antiPatternMask,
            "ipfs://verified-ledger/faction-gamma-identical-masks"
        );

        vm.prank(WALLET_1);
        vm.expectRevert(VerifiedLedgerConsensus.InvalidGroth16Proof.selector);
        consensus.attestAndLink(
            ProofFixtures.POLICY_GAMMA,
            alpha.ledgerCommitment,
            alpha.nullifierHash,
            alpha.a,
            alpha.b,
            alpha.c
        );

        assertFalse(
            consensus.canAccessNetwork(WALLET_1, ProofFixtures.POLICY_GAMMA),
            "replayed proof must not link"
        );
    }

    /// @notice 4a. Tampered Groth16 proof coordinate (off-curve point) MUST fail on-chain ecPairing check.
    function test_TamperedProofCoordinateReverts() public {
        ProofFixtures.ProofFixture memory alpha = _registerAlpha();
        uint256[2] memory badA = [alpha.a[0] ^ 1, alpha.a[1]];

        vm.prank(WALLET_1);
        vm.expectRevert(VerifiedLedgerConsensus.InvalidGroth16Proof.selector);
        consensus.attestAndLink(
            alpha.policyId,
            alpha.ledgerCommitment,
            alpha.nullifierHash,
            badA,
            alpha.b,
            alpha.c
        );
    }

    /// @notice 4b. Valid BN254 curve points from another proof MUST fail pairing equation check cleanly.
    function test_SwappedValidCurvePointProofReverts() public {
        ProofFixtures.ProofFixture memory alpha = _registerAlpha();
        ProofFixtures.ProofFixture memory other = ProofFixtures.betaSameIdentity();

        vm.prank(WALLET_1);
        vm.expectRevert(VerifiedLedgerConsensus.InvalidGroth16Proof.selector);
        consensus.attestAndLink(
            alpha.policyId,
            alpha.ledgerCommitment,
            alpha.nullifierHash,
            other.a,
            other.b,
            other.c
        );
    }

    /// @notice 5. Tampered ledgerCommitment MUST fail on-chain Groth16 verification.
    function test_TamperedCommitmentReverts() public {
        ProofFixtures.ProofFixture memory alpha = _registerAlpha();

        vm.prank(WALLET_1);
        vm.expectRevert(VerifiedLedgerConsensus.InvalidGroth16Proof.selector);
        consensus.attestAndLink(
            alpha.policyId,
            alpha.ledgerCommitment + 1,
            alpha.nullifierHash,
            alpha.a,
            alpha.b,
            alpha.c
        );
    }

    /// @notice 6. Tampered nullifierHash MUST fail on-chain Groth16 verification.
    function test_TamperedNullifierReverts() public {
        ProofFixtures.ProofFixture memory alpha = _registerAlpha();

        vm.prank(WALLET_1);
        vm.expectRevert(VerifiedLedgerConsensus.InvalidGroth16Proof.selector);
        consensus.attestAndLink(
            alpha.policyId,
            alpha.ledgerCommitment,
            alpha.nullifierHash + 1,
            alpha.a,
            alpha.b,
            alpha.c
        );
    }

    /// @notice 7. SCOPED ZK NULLIFIER SYBIL TEST (a):
    ///         Same identity trying to register a 2nd wallet in the SAME scope REVERTS (`NullifierAlreadyUsed`).
    function test_SybilSameIdentitySecondWalletSameScopeReverts() public {
        ProofFixtures.ProofFixture memory first = _registerAlpha();
        ProofFixtures.ProofFixture memory secondAttempt = ProofFixtures.alphaFreshAfterKill();

        assertEq(
            first.nullifierHash,
            secondAttempt.nullifierHash,
            "same identity + same scope must derive identical nullifierHash"
        );

        // Wallet 1 registers cleanly
        vm.prank(WALLET_1);
        consensus.attestAndLink(
            first.policyId,
            first.ledgerCommitment,
            first.nullifierHash,
            first.a,
            first.b,
            first.c
        );

        // Same identity tries to register a 2nd Sybil wallet (WALLET_2) in the same scopeId
        vm.prank(WALLET_2);
        vm.expectRevert(
            abi.encodeWithSelector(
                VerifiedLedgerConsensus.NullifierAlreadyUsed.selector,
                first.scopeId,
                secondAttempt.nullifierHash
            )
        );
        consensus.attestAndLink(
            secondAttempt.policyId,
            secondAttempt.ledgerCommitment,
            secondAttempt.nullifierHash,
            secondAttempt.a,
            secondAttempt.b,
            secondAttempt.c
        );

        assertFalse(
            consensus.canAccessNetwork(WALLET_2, first.policyId),
            "Sybil 2nd wallet must be rejected"
        );
    }

    /// @notice 8. SCOPED ZK NULLIFIER UNLINKABILITY TEST (b):
    ///         Same identity registering in a DIFFERENT faction `scopeId` SUCCEEDS with a different
    ///         `nullifierHash` (even from a fresh unlinkable wallet!).
    function test_SameIdentityDifferentScopeUnlinkableSucceeds() public {
        ProofFixtures.ProofFixture memory alpha = _registerAlpha();
        ProofFixtures.ProofFixture memory beta = _registerBeta();

        assertNotEq(alpha.scopeId, beta.scopeId, "scopes must differ");
        assertNotEq(
            alpha.nullifierHash,
            beta.nullifierHash,
            "nullifiers across distinct scopes must differ (unlinkable)"
        );

        // Identity 1 registers on Faction Alpha (scopeId = 1001) using WALLET_1
        vm.prank(WALLET_1);
        consensus.attestAndLink(
            alpha.policyId,
            alpha.ledgerCommitment,
            alpha.nullifierHash,
            alpha.a,
            alpha.b,
            alpha.c
        );

        // Same Identity 1 registers on Faction Beta (scopeId = 2002) using fresh unlinkable WALLET_2
        vm.prank(WALLET_2);
        consensus.attestAndLink(
            beta.policyId,
            beta.ledgerCommitment,
            beta.nullifierHash,
            beta.a,
            beta.b,
            beta.c
        );

        assertTrue(consensus.canAccessNetwork(WALLET_1, alpha.policyId), "wallet 1 linked on alpha");
        assertTrue(consensus.canAccessNetwork(WALLET_2, beta.policyId), "wallet 2 linked on beta");
        assertFalse(consensus.canAccessNetwork(WALLET_2, alpha.policyId), "wallet 2 isolated from alpha");
        assertFalse(consensus.canAccessNetwork(WALLET_1, beta.policyId), "wallet 1 isolated from beta");
    }

    /// @notice 9. Distinct identity anchor registers cleanly in the same scope.
    function test_DistinctIdentitySameScopeSucceeds() public {
        ProofFixtures.ProofFixture memory id1 = _registerAlpha();
        ProofFixtures.ProofFixture memory id2 = ProofFixtures.alphaSecondIdentity();

        assertNotEq(id1.nullifierHash, id2.nullifierHash, "distinct identities have distinct nullifiers");

        vm.prank(WALLET_1);
        consensus.attestAndLink(
            id1.policyId,
            id1.ledgerCommitment,
            id1.nullifierHash,
            id1.a,
            id1.b,
            id1.c
        );

        vm.prank(WALLET_3);
        consensus.attestAndLink(
            id2.policyId,
            id2.ledgerCommitment,
            id2.nullifierHash,
            id2.a,
            id2.b,
            id2.c
        );

        assertTrue(consensus.canAccessNetwork(WALLET_1, id1.policyId), "id1 linked");
        assertTrue(consensus.canAccessNetwork(WALLET_3, id2.policyId), "id2 linked");
    }

    /// @notice 10. Explicit on-chain SNARK-kill: revokes link, permanently blocks stale SNARK replay,
    ///             blocks Sybil wallet hijack, and allows honest owner fresh re-attestation.
    function test_RevokeOrKillSnarkBlocksReplayAndAllowsFreshReattestation() public {
        ProofFixtures.ProofFixture memory oldProof = _registerAlpha();
        ProofFixtures.ProofFixture memory freshProof = ProofFixtures.alphaFreshAfterKill();

        // 1. Initial attestation
        vm.prank(WALLET_1);
        consensus.attestAndLink(
            oldProof.policyId,
            oldProof.ledgerCommitment,
            oldProof.nullifierHash,
            oldProof.a,
            oldProof.b,
            oldProof.c
        );
        assertTrue(consensus.canAccessNetwork(WALLET_1, oldProof.policyId), "initial link active");

        // 2. Kill stale SNARK on-chain
        vm.expectEmit(true, true, false, true);
        emit VerifiedLedgerConsensus.SnarkKilled(
            WALLET_1,
            oldProof.policyId,
            oldProof.ledgerCommitment,
            oldProof.nullifierHash
        );
        vm.prank(WALLET_1);
        consensus.revokeOrKillSnark(oldProof.policyId, oldProof.ledgerCommitment);

        assertFalse(
            consensus.canAccessNetwork(WALLET_1, oldProof.policyId),
            "killed SNARK must immediately revoke access"
        );
        assertTrue(
            consensus.killedCommitments(WALLET_1, oldProof.policyId, oldProof.ledgerCommitment),
            "old commitment must be permanently recorded as killed"
        );

        // 3. Replaying the killed stale SNARK MUST revert
        vm.prank(WALLET_1);
        vm.expectRevert(
            abi.encodeWithSelector(
                VerifiedLedgerConsensus.StaleSnarkKilled.selector,
                oldProof.policyId,
                oldProof.ledgerCommitment
            )
        );
        consensus.attestAndLink(
            oldProof.policyId,
            oldProof.ledgerCommitment,
            oldProof.nullifierHash,
            oldProof.a,
            oldProof.b,
            oldProof.c
        );

        // 4. Sybil 2nd wallet STILL cannot hijack the nullifier even after revoke
        vm.prank(WALLET_2);
        vm.expectRevert(
            abi.encodeWithSelector(
                VerifiedLedgerConsensus.NullifierAlreadyUsed.selector,
                oldProof.scopeId,
                freshProof.nullifierHash
            )
        );
        consensus.attestAndLink(
            freshProof.policyId,
            freshProof.ledgerCommitment,
            freshProof.nullifierHash,
            freshProof.a,
            freshProof.b,
            freshProof.c
        );

        // 5. Original owner re-attests with fresh commitment & real Groth16 proof -> SUCCEEDS
        vm.prank(WALLET_1);
        consensus.attestAndLink(
            freshProof.policyId,
            freshProof.ledgerCommitment,
            freshProof.nullifierHash,
            freshProof.a,
            freshProof.b,
            freshProof.c
        );

        assertTrue(consensus.canAccessNetwork(WALLET_1, freshProof.policyId), "fresh link active");
        assertEq(
            consensus.activeCommitment(WALLET_1, freshProof.policyId),
            freshProof.ledgerCommitment,
            "must store fresh commitment"
        );
    }

    /// @notice 11. Inconsistent policies (overlapping required & anti-pattern masks or >64 bits) revert.
    function test_InvalidPolicyRegistrationsRevert() public {
        bytes32 p1 = keccak256("OVERLAPPING_POLICY");
        vm.expectRevert(
            abi.encodeWithSelector(
                VerifiedLedgerConsensus.OverlappingPolicyMasks.selector,
                uint256(0x03),
                uint256(0x02)
            )
        );
        consensus.registerPolicy(p1, 0x03, 0x02, "ipfs://bad");

        bytes32 p2 = keccak256("OUT_OF_RANGE_MASK");
        uint256 tooBig = uint256(1) << 64;
        vm.expectRevert(
            abi.encodeWithSelector(
                VerifiedLedgerConsensus.InvalidMaskRange.selector,
                tooBig,
                uint256(0)
            )
        );
        consensus.registerPolicy(p2, tooBig, 0, "ipfs://bad65");
    }

    /// @notice 12. Permissionless 4-arg `registerPolicy` sets default `scopeId = policyFieldId`.
    function test_DefaultFourArgRegisterPolicyPermissionless() public {
        bytes32 ispPolicy = keccak256("ISP_CONSENSUS_POLICY_V1");
        vm.prank(WALLET_3);
        consensus.registerPolicy(ispPolicy, 0x0F, 0xF0, "ipfs://isp-policy-v1");

        (
            bytes32 storedId,
            uint256 fieldId,
            uint256 scopeId,
            uint256 reqMask,
            uint256 antiMask,
            ,
            address creator,
            ,
            bool exists
        ) = consensus.policies(ispPolicy);

        assertTrue(exists, "policy must exist");
        assertEq(storedId, ispPolicy, "policyId mismatch");
        assertEq(fieldId, scopeId, "default scopeId must equal policyFieldId");
        assertEq(reqMask, 0x0F, "requiredMask mismatch");
        assertEq(antiMask, 0xF0, "antiPatternMask mismatch");
        assertEq(creator, WALLET_3, "creator mismatch");
    }

    /// @notice 13. Chain-agnostic cross-chain anchor relay (`IChainAnchor`) verifies real Groth16 proof
    ///             and enforces scoped nullifier uniqueness across bridged attestations too.
    function test_CrossChainAnchorRelayWithRealGroth16Proof() public {
        ProofFixtures.ProofFixture memory alpha = _registerAlpha();
        consensus.registerChainAnchor(CanonicalChainIds.BASE_MAINNET, address(baseAnchor));

        bytes32 remoteSubject = bytes32(uint256(uint160(WALLET_1)));
        AnchorProof memory anchor = AnchorProof({
            sourceChainId: CanonicalChainIds.BASE_MAINNET,
            chainFamily: ChainFamily.EVM_L2,
            policyId: alpha.policyId,
            scopeId: alpha.scopeId,
            ledgerCommitment: alpha.ledgerCommitment,
            nullifierHash: alpha.nullifierHash,
            sourceSubject: remoteSubject,
            proofPayload: abi.encode(alpha.a, alpha.b, alpha.c),
            attestedAt: uint64(block.timestamp)
        });

        consensus.anchorExternalChainAttestation(anchor);

        assertTrue(
            consensus.canExternalSubjectAccessNetwork(
                CanonicalChainIds.BASE_MAINNET,
                remoteSubject,
                alpha.policyId
            ),
            "anchored remote subject must gain consensus access"
        );

        // Replaying the same nullifier via cross-chain anchor MUST revert
        vm.expectRevert(
            abi.encodeWithSelector(
                VerifiedLedgerConsensus.NullifierAlreadyUsed.selector,
                alpha.scopeId,
                alpha.nullifierHash
            )
        );
        consensus.anchorExternalChainAttestation(anchor);
    }
}
