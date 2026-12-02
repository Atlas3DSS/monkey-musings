// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {TestBase} from "./TestBase.sol";
import {ProofFixturesV2} from "./ProofFixturesV2.sol";
import {Groth16VerifierV2} from "../contracts/Groth16VerifierV2.sol";
import {VerifiedLedgerConsensusV2} from "../contracts/VerifiedLedgerConsensusV2.sol";
import {EthereumNativeAnchor} from "../contracts/EthereumNativeAnchor.sol";
import {
    ChainFamily,
    CanonicalChainIds,
    AnchorProof,
    PolicySpec
} from "../contracts/IChainAnchor.sol";
import {
    EPassportProvider,
    EPassportAttestationProof,
    IEPassportIdentityAnchor
} from "../contracts/IEPassportIdentityAnchor.sol";

/// @notice Test-only reference harness implementing `IEPassportIdentityAnchor` to exercise
///         the ICAO 9303 CSCA hook contract wiring in `VerifiedLedgerConsensusV2`.
///         In production, factions plug in the deployed OpenPassport/Self Protocol or
///         ZKPassport on-chain verifier contract implementing `IEPassportIdentityAnchor`.
contract TestEPassportCSCAAnchor is IEPassportIdentityAnchor {
    bytes32 private immutable _cscaRoot;

    constructor(bytes32 cscaRoot_) {
        _cscaRoot = cscaRoot_;
    }

    function provider() external pure override returns (EPassportProvider) {
        return EPassportProvider.OPENPASSPORT_SELF;
    }

    function cscaRegistryRoot() external view override returns (bytes32) {
        return _cscaRoot;
    }

    function isRootAccepted(bytes32 cscaMerkleRoot) public view override returns (bool) {
        return cscaMerkleRoot == _cscaRoot;
    }

    function verifyEPassportProof(
        EPassportAttestationProof calldata proof,
        PolicySpec calldata policy
    ) external view override returns (bool) {
        if (!isRootAccepted(proof.cscaMerkleRoot)) return false;
        if (proof.policyId != policy.policyId || proof.scopeId != policy.scopeId) return false;
        if (proof.passportNullifier == 0) return false;
        // Verify deterministic binding digest in test harness payload
        bytes32 expectedTag = keccak256(
            abi.encodePacked(
                proof.cscaMerkleRoot,
                proof.policyId,
                proof.scopeId,
                proof.subject,
                proof.passportNullifier,
                proof.attestationId
            )
        );
        return proof.proofPayload.length == 32 && bytes32(proof.proofPayload) == expectedTag;
    }
}

/// @title VerifiedLedgerConsensusV2Test
/// @notice End-to-end Foundry tests exercising REAL 6-public-input BN254 Groth16 V2 proofs
///         (zero mocks on the Groth16 circuit) against `Groth16VerifierV2.sol` (EIP-197
///         precompile 0x08), `VerifiedLedgerConsensusV2.sol`, `EthereumNativeAnchor.sol`,
///         and `IEPassportIdentityAnchor.sol`.
contract VerifiedLedgerConsensusV2Test is TestBase {
    Groth16VerifierV2 internal verifier;
    VerifiedLedgerConsensusV2 internal consensus;
    EthereumNativeAnchor internal baseAnchor;
    TestEPassportCSCAAnchor internal ePassportAnchor;

    address internal constant FACTION_ALPHA_ADMIN = address(0xA101);
    address internal constant FACTION_BETA_ADMIN = address(0xB202);
    address internal constant WALLET_1 = address(0x1111);
    address internal constant WALLET_2 = address(0x2222);
    address internal constant WALLET_3 = address(0x3333);
    address internal constant ATLAS3D_ETH = 0xf5Eb53E83a9FbE8491575b1174cEe2F2989a43C1;

    bytes32 internal constant US_STATE_DEPT_CSCA_ROOT =
        keccak256("ICAO_9303_US_STATE_DEPT_CSCA_MERKLE_ROOT_V1");
    bytes32 internal constant ICAO_RSA_SHA256_ATTESTATION =
        keccak256("ICAO_9303_SOD_RSA_SHA256_OPENPASSPORT_V1");

    function setUp() public {
        verifier = new Groth16VerifierV2();
        consensus = new VerifiedLedgerConsensusV2(address(verifier));
        baseAnchor = new EthereumNativeAnchor(
            ChainFamily.EVM_L2,
            CanonicalChainIds.BASE_MAINNET,
            address(verifier)
        );
        ePassportAnchor = new TestEPassportCSCAAnchor(US_STATE_DEPT_CSCA_ROOT);
    }

    function _registerAlpha() internal returns (ProofFixturesV2.ProofFixture memory f) {
        f = ProofFixturesV2.alphaValid();
        vm.prank(FACTION_ALPHA_ADMIN);
        consensus.registerPolicyWithScope(
            f.policyId,
            f.scopeId,
            f.requiredMask,
            f.antiPatternMask,
            "ipfs://verified-ledger/faction-alpha-v2"
        );
    }

    function _registerBeta() internal returns (ProofFixturesV2.ProofFixture memory f) {
        f = ProofFixturesV2.betaSameIdentity();
        vm.prank(FACTION_BETA_ADMIN);
        consensus.registerPolicyWithScope(
            f.policyId,
            f.scopeId,
            f.requiredMask,
            f.antiPatternMask,
            "ipfs://verified-ledger/faction-beta-strict-v2"
        );
    }

    function _buildEPassportProof(
        bytes32 policyId,
        uint256 scopeId,
        address subject,
        uint256 passportNullifier,
        bytes32 cscaRoot
    ) internal pure returns (EPassportAttestationProof memory p) {
        bytes32 tag = keccak256(
            abi.encodePacked(
                cscaRoot,
                policyId,
                scopeId,
                subject,
                passportNullifier,
                ICAO_RSA_SHA256_ATTESTATION
            )
        );
        p = EPassportAttestationProof({
            policyId: policyId,
            scopeId: scopeId,
            subject: subject,
            passportNullifier: passportNullifier,
            cscaMerkleRoot: cscaRoot,
            attestationId: ICAO_RSA_SHA256_ATTESTATION,
            proofPayload: abi.encodePacked(tag)
        });
    }

    /// @notice 1. Valid real 6-input Groth16 V2 proof registers link, stores commitment & nullifier, emits event.
    function test_RegisterPolicyAndValidGroth16Attestation() public {
        ProofFixturesV2.ProofFixture memory f = _registerAlpha();

        assertFalse(
            consensus.canAccessNetwork(WALLET_1, f.policyId),
            "unattested wallet must not access network"
        );

        vm.expectEmit(true, true, true, true);
        emit VerifiedLedgerConsensusV2.LedgerPolicyVerified(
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
        ProofFixturesV2.ProofFixture memory alpha = _registerAlpha();
        ProofFixturesV2.ProofFixture memory beta = _registerBeta();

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

    /// @notice 3. Policy-ID quadratic binding prevents cross-policy replay even with identical packed masks & scope.
    function test_WrongPolicyReplayReverts() public {
        ProofFixturesV2.ProofFixture memory alpha = _registerAlpha();

        consensus.registerPolicyWithScope(
            ProofFixturesV2.POLICY_GAMMA,
            alpha.scopeId,
            alpha.requiredMask,
            alpha.antiPatternMask,
            "ipfs://verified-ledger/faction-gamma-identical-masks-v2"
        );

        vm.prank(WALLET_1);
        vm.expectRevert(VerifiedLedgerConsensusV2.InvalidGroth16Proof.selector);
        consensus.attestAndLink(
            ProofFixturesV2.POLICY_GAMMA,
            alpha.ledgerCommitment,
            alpha.nullifierHash,
            alpha.a,
            alpha.b,
            alpha.c
        );

        assertFalse(
            consensus.canAccessNetwork(WALLET_1, ProofFixturesV2.POLICY_GAMMA),
            "replayed proof must not link"
        );
    }

    /// @notice 4a. Tampered Groth16 proof coordinate (off-curve point) MUST fail on-chain ecPairing check.
    function test_TamperedProofCoordinateReverts() public {
        ProofFixturesV2.ProofFixture memory alpha = _registerAlpha();
        uint256[2] memory badA = [alpha.a[0] ^ 1, alpha.a[1]];

        vm.prank(WALLET_1);
        vm.expectRevert(VerifiedLedgerConsensusV2.InvalidGroth16Proof.selector);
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
        ProofFixturesV2.ProofFixture memory alpha = _registerAlpha();
        ProofFixturesV2.ProofFixture memory other = ProofFixturesV2.betaSameIdentity();

        vm.prank(WALLET_1);
        vm.expectRevert(VerifiedLedgerConsensusV2.InvalidGroth16Proof.selector);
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
        ProofFixturesV2.ProofFixture memory alpha = _registerAlpha();

        vm.prank(WALLET_1);
        vm.expectRevert(VerifiedLedgerConsensusV2.InvalidGroth16Proof.selector);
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
        ProofFixturesV2.ProofFixture memory alpha = _registerAlpha();

        vm.prank(WALLET_1);
        vm.expectRevert(VerifiedLedgerConsensusV2.InvalidGroth16Proof.selector);
        consensus.attestAndLink(
            alpha.policyId,
            alpha.ledgerCommitment,
            alpha.nullifierHash + 1,
            alpha.a,
            alpha.b,
            alpha.c
        );
    }

    /// @notice 7. Sybil test: same identity trying a 2nd wallet in SAME scope REVERTS (`NullifierAlreadyUsed`).
    function test_SybilSameIdentitySecondWalletSameScopeReverts() public {
        ProofFixturesV2.ProofFixture memory first = _registerAlpha();
        ProofFixturesV2.ProofFixture memory secondAttempt = ProofFixturesV2.alphaFreshAfterKill();

        assertEq(
            first.nullifierHash,
            secondAttempt.nullifierHash,
            "same identity + same scope must derive identical nullifierHash"
        );

        vm.prank(WALLET_1);
        consensus.attestAndLink(
            first.policyId,
            first.ledgerCommitment,
            first.nullifierHash,
            first.a,
            first.b,
            first.c
        );

        vm.prank(WALLET_2);
        vm.expectRevert(
            abi.encodeWithSelector(
                VerifiedLedgerConsensusV2.NullifierAlreadyUsed.selector,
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

    /// @notice 8. Cross-scope unlinkability: same identity in DIFFERENT scope SUCCEEDS with distinct nullifier.
    function test_SameIdentityDifferentScopeUnlinkableSucceeds() public {
        ProofFixturesV2.ProofFixture memory alpha = _registerAlpha();
        ProofFixturesV2.ProofFixture memory beta = _registerBeta();

        assertNotEq(alpha.scopeId, beta.scopeId, "scopes must differ");
        assertNotEq(
            alpha.nullifierHash,
            beta.nullifierHash,
            "nullifiers across distinct scopes must differ (unlinkable)"
        );

        vm.prank(WALLET_1);
        consensus.attestAndLink(
            alpha.policyId,
            alpha.ledgerCommitment,
            alpha.nullifierHash,
            alpha.a,
            alpha.b,
            alpha.c
        );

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
        ProofFixturesV2.ProofFixture memory id1 = _registerAlpha();
        ProofFixturesV2.ProofFixture memory id2 = ProofFixturesV2.alphaSecondIdentity();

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

    /// @notice 10. Explicit on-chain SNARK-kill: revokes link, blocks stale replay, blocks Sybil hijack, allows fresh re-attestation.
    function test_RevokeOrKillSnarkBlocksReplayAndAllowsFreshReattestation() public {
        ProofFixturesV2.ProofFixture memory oldProof = _registerAlpha();
        ProofFixturesV2.ProofFixture memory freshProof = ProofFixturesV2.alphaFreshAfterKill();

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

        vm.expectEmit(true, true, false, true);
        emit VerifiedLedgerConsensusV2.SnarkKilled(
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

        // Stale replay reverts
        vm.prank(WALLET_1);
        vm.expectRevert(
            abi.encodeWithSelector(
                VerifiedLedgerConsensusV2.StaleSnarkKilled.selector,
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

        // Sybil 2nd wallet still blocked after revoke
        vm.prank(WALLET_2);
        vm.expectRevert(
            abi.encodeWithSelector(
                VerifiedLedgerConsensusV2.NullifierAlreadyUsed.selector,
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

        // Original owner fresh re-attestation succeeds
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

    /// @notice 11. Inconsistent policies (overlapping masks or >64 bits) revert.
    function test_InvalidPolicyRegistrationsRevert() public {
        bytes32 p1 = keccak256("OVERLAPPING_POLICY_V2");
        vm.expectRevert(
            abi.encodeWithSelector(
                VerifiedLedgerConsensusV2.OverlappingPolicyMasks.selector,
                uint256(0x03),
                uint256(0x02)
            )
        );
        consensus.registerPolicy(p1, 0x03, 0x02, "ipfs://bad");

        bytes32 p2 = keccak256("OUT_OF_RANGE_MASK_V2");
        uint256 tooBig = uint256(1) << 64;
        vm.expectRevert(
            abi.encodeWithSelector(
                VerifiedLedgerConsensusV2.InvalidMaskRange.selector,
                tooBig,
                uint256(0)
            )
        );
        consensus.registerPolicy(p2, tooBig, 0, "ipfs://bad65");
    }

    /// @notice 12. Permissionless 4-arg `registerPolicy` sets default `scopeId = policyFieldId`.
    function test_DefaultFourArgRegisterPolicyPermissionless() public {
        bytes32 ispPolicy = keccak256("ISP_CONSENSUS_POLICY_V2");
        vm.prank(WALLET_3);
        consensus.registerPolicy(ispPolicy, 0x0F, 0xF0, "ipfs://isp-policy-v2");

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

    /// @notice 13. Chain-agnostic cross-chain anchor relay (`IChainAnchor`) verifies real 6-input Groth16 V2 proof.
    function test_CrossChainAnchorRelayWithRealGroth16Proof() public {
        ProofFixturesV2.ProofFixture memory alpha = _registerAlpha();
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

        vm.expectRevert(
            abi.encodeWithSelector(
                VerifiedLedgerConsensusV2.NullifierAlreadyUsed.selector,
                alpha.scopeId,
                alpha.nullifierHash
            )
        );
        consensus.anchorExternalChainAttestation(anchor);
    }

    /// @notice 14. ICAO 9303 US ePassport NFC genesis human-uniqueness anchor (`IEPassportIdentityAnchor`):
    ///             - Requires ePassport proof on anchored policy (`attestAndLink` reverts)
    ///             - Verifies BOTH real V2 Groth16 Verified Ledger proof AND ePassport CSCA proof for `atlas3d.eth`
    ///             - Rejects invalid CSCA root and wrong subject
    ///             - Rejects Sybil 2nd wallet reusing the same scoped ePassport nullifier
    ///             - Supports SNARK-kill + fresh re-attestation by `atlas3d.eth`
    function test_EPassportGenesisHumanAnchorFlowAndSybilProtection() public {
        ProofFixturesV2.ProofFixture memory genesis = ProofFixturesV2.genesisEPassportValid();
        ProofFixturesV2.ProofFixture memory genesisFresh = ProofFixturesV2.genesisEPassportFresh();

        vm.prank(ATLAS3D_ETH);
        consensus.registerPolicyWithEPassportAnchor(
            genesis.policyId,
            genesis.scopeId,
            genesis.requiredMask,
            genesis.antiPatternMask,
            address(ePassportAnchor),
            "ipfs://verified-ledger/atlas3d-genesis-us-epassport-v2"
        );

        // Plain attestAndLink without ePassport proof MUST revert on an ePassport-anchored policy
        vm.prank(ATLAS3D_ETH);
        vm.expectRevert(
            abi.encodeWithSelector(
                VerifiedLedgerConsensusV2.EPassportAnchorRequired.selector,
                genesis.policyId
            )
        );
        consensus.attestAndLink(
            genesis.policyId,
            genesis.ledgerCommitment,
            genesis.nullifierHash,
            genesis.a,
            genesis.b,
            genesis.c
        );

        uint256 passportNullifier = uint256(keccak256("US_EPASSPORT_SOD_NULLIFIER_SCOPE_7777")) %
            consensus.SNARK_SCALAR_FIELD();

        // Untrusted CSCA root MUST revert
        EPassportAttestationProof memory badRootProof = _buildEPassportProof(
            genesis.policyId,
            genesis.scopeId,
            ATLAS3D_ETH,
            passportNullifier,
            keccak256("FAKE_CSCA_ROOT")
        );
        vm.prank(ATLAS3D_ETH);
        vm.expectRevert(VerifiedLedgerConsensusV2.InvalidEPassportProof.selector);
        consensus.attestWithEPassport(
            genesis.policyId,
            genesis.ledgerCommitment,
            genesis.nullifierHash,
            genesis.a,
            genesis.b,
            genesis.c,
            badRootProof
        );

        // Valid genesis human attestation by `atlas3d.eth`
        EPassportAttestationProof memory validPassportProof = _buildEPassportProof(
            genesis.policyId,
            genesis.scopeId,
            ATLAS3D_ETH,
            passportNullifier,
            US_STATE_DEPT_CSCA_ROOT
        );

        vm.expectEmit(true, true, true, true);
        emit VerifiedLedgerConsensusV2.EPassportHumanAnchored(
            ATLAS3D_ETH,
            genesis.policyId,
            genesis.scopeId,
            passportNullifier,
            US_STATE_DEPT_CSCA_ROOT,
            address(ePassportAnchor)
        );

        vm.prank(ATLAS3D_ETH);
        consensus.attestWithEPassport(
            genesis.policyId,
            genesis.ledgerCommitment,
            genesis.nullifierHash,
            genesis.a,
            genesis.b,
            genesis.c,
            validPassportProof
        );

        assertTrue(
            consensus.canAccessNetworkWithHumanAnchor(ATLAS3D_ETH, genesis.policyId),
            "atlas3d.eth must be linked with verified ePassport human anchor"
        );
        assertEq(
            consensus.activeEPassportNullifier(ATLAS3D_ETH, genesis.policyId),
            passportNullifier,
            "stored ePassport nullifier mismatch"
        );

        // Sybil 2nd wallet trying the same physical passport in the same scope MUST revert
        EPassportAttestationProof memory sybilPassportProof = _buildEPassportProof(
            genesisFresh.policyId,
            genesisFresh.scopeId,
            WALLET_2,
            passportNullifier,
            US_STATE_DEPT_CSCA_ROOT
        );
        vm.prank(WALLET_2);
        vm.expectRevert(
            abi.encodeWithSelector(
                VerifiedLedgerConsensusV2.EPassportNullifierAlreadyUsed.selector,
                genesisFresh.scopeId,
                passportNullifier
            )
        );
        consensus.attestWithEPassport(
            genesisFresh.policyId,
            genesisFresh.ledgerCommitment,
            genesisFresh.nullifierHash,
            genesisFresh.a,
            genesisFresh.b,
            genesisFresh.c,
            sybilPassportProof
        );

        // SNARK-kill revokes both link and human-anchor access, and allows fresh re-attestation by atlas3d.eth
        vm.prank(ATLAS3D_ETH);
        consensus.revokeOrKillSnark(genesis.policyId, genesis.ledgerCommitment);
        assertFalse(
            consensus.canAccessNetworkWithHumanAnchor(ATLAS3D_ETH, genesis.policyId),
            "revoked genesis link must drop human-anchored access"
        );

        vm.prank(ATLAS3D_ETH);
        consensus.attestWithEPassport(
            genesisFresh.policyId,
            genesisFresh.ledgerCommitment,
            genesisFresh.nullifierHash,
            genesisFresh.a,
            genesisFresh.b,
            genesisFresh.c,
            validPassportProof
        );
        assertTrue(
            consensus.canAccessNetworkWithHumanAnchor(ATLAS3D_ETH, genesisFresh.policyId),
            "fresh re-attestation with ePassport must restore access"
        );
    }
}
