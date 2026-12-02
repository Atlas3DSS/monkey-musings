// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {TestBase} from "./TestBase.sol";
import {
    IZKPassportRootVerifier,
    IZKPassportVerifierHelper,
    ProofVerificationParams,
    ProofVerificationData,
    ServiceConfig,
    BoundData
} from "../contracts/IZKPassportRootVerifier.sol";
import {FreeAssociationGroup} from "../contracts/FreeAssociationGroup.sol";

interface VmExtra {
    function deal(address account, uint256 newBalance) external;
    function warp(uint256 newTimestamp) external;
}

/// @notice Deterministic mock matching the exact Ethereum Mainnet ZKPassportRootVerifier + VerifierHelper ABI.
contract MockZKPassportVerifier is IZKPassportRootVerifier, IZKPassportVerifierHelper {
    mapping(bytes32 => bool) public invalidProofs;

    function setInvalid(bytes32 vkeyHash, bool invalid) external {
        invalidProofs[vkeyHash] = invalid;
    }

    /// @dev Encodes uniqueIdentifier in publicInputs[0] and BoundData in committedInputs.
    function verify(ProofVerificationParams calldata params)
        external
        view
        override
        returns (bool valid, bytes32 uniqueIdentifier, address helper)
    {
        if (invalidProofs[params.proofVerificationData.vkeyHash]) {
            return (false, bytes32(0), address(this));
        }
        require(params.proofVerificationData.publicInputs.length > 0, "no pub inputs");
        return (true, params.proofVerificationData.publicInputs[0], address(this));
    }

    function getBoundData(bytes calldata committedInputs)
        external
        pure
        override
        returns (BoundData memory)
    {
        (address sender, uint256 cid, string memory custom) =
            abi.decode(committedInputs, (address, uint256, string));
        return BoundData({senderAddress: sender, chainId: cid, customData: custom});
    }
}

/// @notice Helper wallet contract capable of receiving ETH for vested equity claim checks.
contract EthReceiver {
    receive() external payable {}
}

contract FreeAssociationGroupTest is TestBase {
    VmExtra internal constant vmExtra = VmExtra(address(uint160(uint256(keccak256("hevm cheat code")))));

    MockZKPassportVerifier internal mockVerifier;
    FreeAssociationGroup internal fag;

    address internal alice;
    address internal bob;
    address internal carol;
    address internal dave;
    address internal aliceSecondWallet;

    bytes32 internal constant UID_ALICE = keccak256("passport:alice:family-scope-1");
    bytes32 internal constant UID_BOB = keccak256("passport:bob:family-scope-1");
    bytes32 internal constant UID_CAROL = keccak256("passport:carol:family-scope-1");
    bytes32 internal constant UID_DAVE = keccak256("passport:dave:family-scope-1");

    bytes32 internal constant UID_CAROL_GROUP2 = keccak256("passport:carol:group-2");
    bytes32 internal constant UID_CAROL_FORK = keccak256("passport:carol:fork-3");

    string internal constant DOMAIN = "atlas3d.eth";
    string internal constant SCOPE_1 = "atlas3d-family-cell-1";
    string internal constant SCOPE_2 = "atlas3d-neighborhood-cell-2";
    string internal constant SCOPE_FORK = "atlas3d-carol-fork-1";

    function setUp() public {
        mockVerifier = new MockZKPassportVerifier();
        fag = new FreeAssociationGroup(address(mockVerifier), false);

        alice = address(new EthReceiver());
        bob = address(new EthReceiver());
        carol = address(new EthReceiver());
        dave = address(new EthReceiver());
        aliceSecondWallet = address(new EthReceiver());
    }

    function _makeParams(
        address sender,
        uint256 cid,
        bytes32 uid,
        string memory domain,
        string memory scope,
        bool devMode,
        bytes32 vkey
    ) internal pure returns (ProofVerificationParams memory) {
        bytes32[] memory pubs = new bytes32[](1);
        pubs[0] = uid;
        return ProofVerificationParams({
            version: bytes32(uint256(1)),
            proofVerificationData: ProofVerificationData({
                vkeyHash: vkey,
                proof: hex"deadbeef",
                publicInputs: pubs
            }),
            committedInputs: abi.encode(sender, cid, ""),
            serviceConfig: ServiceConfig({
                validityPeriodInSeconds: 604800,
                domain: domain,
                scope: scope,
                devMode: devMode
            })
        });
    }

    function _join(uint256 groupId, address wallet, bytes32 uid, string memory scope) internal {
        ProofVerificationParams memory p =
            _makeParams(wallet, block.chainid, uid, DOMAIN, scope, false, bytes32(uint256(1)));
        vm.prank(wallet);
        fag.joinWithPassport(groupId, p);
    }

    function testCreateGroupGuardsDunbarAndSupermajority() public {
        // Reject > 150 Dunbar cap
        vm.expectRevert(abi.encodeWithSelector(FreeAssociationGroup.InvalidDunbarCap.selector, 151));
        fag.createGroup(DOMAIN, SCOPE_1, keccak256("p1"), 151, 2, 3);

        // Reject minority or 50% kick threshold (must be > 50% so minorities cannot expel members)
        vm.expectRevert(abi.encodeWithSelector(FreeAssociationGroup.InvalidThreshold.selector, 1, 2));
        fag.createGroup(DOMAIN, SCOPE_1, keccak256("p1"), 150, 1, 2);

        vm.expectRevert(abi.encodeWithSelector(FreeAssociationGroup.InvalidThreshold.selector, 1, 3));
        fag.createGroup(DOMAIN, SCOPE_1, keccak256("p1"), 150, 1, 3);

        uint256 gid = fag.createGroup(DOMAIN, SCOPE_1, keccak256("p1"), 150, 2, 3);
        assertEq(gid, 1, "groupId 1");
    }

    function testJoinZeroPiiPassportAndBlockSybilOrMisboundProofs() public {
        uint256 gid = fag.createGroup(DOMAIN, SCOPE_1, keccak256("family-v1"), 150, 2, 3);

        // Reject devMode=true on production verifier
        ProofVerificationParams memory devP =
            _makeParams(alice, block.chainid, UID_ALICE, DOMAIN, SCOPE_1, true, bytes32(uint256(1)));
        vm.prank(alice);
        vm.expectRevert(FreeAssociationGroup.DevModeNotAllowed.selector);
        fag.joinWithPassport(gid, devP);

        // Reject proof bound to another wallet (anti-replay)
        ProofVerificationParams memory wrongSender =
            _makeParams(bob, block.chainid, UID_ALICE, DOMAIN, SCOPE_1, false, bytes32(uint256(1)));
        vm.prank(alice);
        vm.expectRevert(
            abi.encodeWithSelector(FreeAssociationGroup.BoundSenderMismatch.selector, alice, bob)
        );
        fag.joinWithPassport(gid, wrongSender);

        // Reject proof bound to another chainId
        ProofVerificationParams memory wrongChain =
            _makeParams(alice, 11155111, UID_ALICE, DOMAIN, SCOPE_1, false, bytes32(uint256(1)));
        vm.prank(alice);
        vm.expectRevert(
            abi.encodeWithSelector(FreeAssociationGroup.BoundChainMismatch.selector, block.chainid, 11155111)
        );
        fag.joinWithPassport(gid, wrongChain);

        // Valid join by Alice
        _join(gid, alice, UID_ALICE, SCOPE_1);
        assertTrue(fag.isActiveMember(gid, alice), "alice active");

        // Second wallet using Alice's exact passport nullifier MUST REVERT (Sybil blocked)
        ProofVerificationParams memory sybil =
            _makeParams(aliceSecondWallet, block.chainid, UID_ALICE, DOMAIN, SCOPE_1, false, bytes32(uint256(1)));
        vm.prank(aliceSecondWallet);
        vm.expectRevert(
            abi.encodeWithSelector(FreeAssociationGroup.NullifierAlreadyActive.selector, gid, UID_ALICE)
        );
        fag.joinWithPassport(gid, sybil);
    }

    function testUnilateralVoluntaryExitPreservesVestedEquity() public {
        uint256 gid = fag.createGroup(DOMAIN, SCOPE_1, keccak256("family-v1"), 150, 2, 3);
        _join(gid, alice, UID_ALICE, SCOPE_1);
        _join(gid, bob, UID_BOB, SCOPE_1);
        _join(gid, carol, UID_CAROL, SCOPE_1);

        // Credit vested civic dividend to Bob
        vmExtra.deal(alice, 1 ether);
        vm.prank(alice);
        fag.creditVestedEquity{value: 0.25 ether}(bob);

        // Bob leaves unilaterally — zero approval from Alice or Carol needed
        vm.prank(bob);
        fag.leaveGroup(gid);

        assertFalse(fag.isActiveMember(gid, bob), "bob no longer active");
        assertEq(
            uint256(fag.walletStatus(gid, bob)),
            uint256(FreeAssociationGroup.MemberStatus.Exited),
            "bob exited"
        );
        assertEq(fag.getGroup(gid).activeCount, 2, "activeCount decremented to 2");

        // Bob STILL claims 100% of his vested equity after exiting
        uint256 balBefore = bob.balance;
        vm.prank(bob);
        fag.claimVestedEquity();
        assertEq(bob.balance - balBefore, 0.25 ether, "bob received full vested equity");
        assertEq(fag.vestedEquityWei(bob), 0, "vested equity zeroed after claim");
    }

    function testZeroDictatorKickAndConsensusRemovalPreservesEquity() public {
        vm.prank(alice);
        uint256 gid = fag.createGroup(DOMAIN, SCOPE_1, keccak256("family-v1"), 150, 2, 3);
        _join(gid, alice, UID_ALICE, SCOPE_1);
        _join(gid, bob, UID_BOB, SCOPE_1);
        _join(gid, carol, UID_CAROL, SCOPE_1);

        // Credit vested civic equity to Carol before removal
        vmExtra.deal(alice, 1 ether);
        vm.prank(alice);
        fag.creditVestedEquity{value: 0.5 ether}(carol);

        // Alice (even as founder!) proposes removing Carol and votes YES (1/3 < 2/3)
        vm.prank(alice);
        uint256 pid = fag.proposeRemoval(gid, carol, keccak256("violation-evidence"));
        vm.prank(alice);
        fag.voteProposal(pid);

        // Single founder vote MUST NOT satisfy 2/3 supermajority (no dictator kick!)
        assertFalse(fag.meetsQuorum(pid), "1/3 cannot meet 2/3 quorum");
        vm.expectRevert(
            abi.encodeWithSelector(FreeAssociationGroup.QuorumNotMet.selector, 1, 3, 2, 3)
        );
        fag.executeProposal(pid);

        // Double voting by Alice MUST REVERT
        vm.prank(alice);
        vm.expectRevert(
            abi.encodeWithSelector(FreeAssociationGroup.AlreadyVoted.selector, pid, UID_ALICE)
        );
        fag.voteProposal(pid);

        // Bob casts 2nd independent passport vote -> 2/3 reached!
        vm.prank(bob);
        fag.voteProposal(pid);
        assertTrue(fag.meetsQuorum(pid), "2/3 meets quorum");

        fag.executeProposal(pid);
        assertFalse(fag.isActiveMember(gid, carol), "carol removed");
        assertEq(
            uint256(fag.walletStatus(gid, carol)),
            uint256(FreeAssociationGroup.MemberStatus.Removed),
            "carol status removed"
        );
        assertEq(fag.getGroup(gid).activeCount, 2, "activeCount now 2");

        // Carol STILL claims 100% of her vested civic equity (ZERO confiscation!)
        uint256 balBefore = carol.balance;
        vm.prank(carol);
        fag.claimVestedEquity();
        assertEq(carol.balance - balBefore, 0.5 ether, "carol kept full vested equity");
    }

    function testMutualConsentReentryAndCrossGroupForkIsolation() public {
        uint256 g1 = fag.createGroup(DOMAIN, SCOPE_1, keccak256("family-v1"), 150, 2, 3);
        uint256 g2 = fag.createGroup(DOMAIN, SCOPE_2, keccak256("neighbor-v1"), 150, 2, 3);

        _join(g1, alice, UID_ALICE, SCOPE_1);
        _join(g1, bob, UID_BOB, SCOPE_1);
        _join(g1, carol, UID_CAROL, SCOPE_1);
        _join(g2, carol, UID_CAROL_GROUP2, SCOPE_2);

        // Remove Carol from Group 1 via 2/3 consensus
        vm.prank(alice);
        uint256 remPid = fag.proposeRemoval(g1, carol, keccak256("remove"));
        vm.prank(alice);
        fag.voteProposal(remPid);
        vm.prank(bob);
        fag.voteProposal(remPid);
        fag.executeProposal(remPid);

        // 1. Cross-group isolation: Carol is STILL 100% active in Group 2!
        assertTrue(fag.isActiveMember(g2, carol), "carol untouched in group 2");

        // 2. Clean Forking: Carol can immediately fork Group 1 into a new independent Group 3 & join!
        vm.prank(carol);
        uint256 gFork = fag.forkGroup(g1, DOMAIN, SCOPE_FORK, keccak256("carol-fork-v1"), 150, 2, 3);
        _join(gFork, carol, UID_CAROL_FORK, SCOPE_FORK);
        assertTrue(fag.isActiveMember(gFork, carol), "carol active in clean fork");

        // 3. Carol CANNOT spam-rejoin Group 1 without mutual consent
        ProofVerificationParams memory spamRejoin =
            _makeParams(carol, block.chainid, UID_CAROL, DOMAIN, SCOPE_1, false, bytes32(uint256(1)));
        vm.prank(carol);
        vm.expectRevert(
            abi.encodeWithSelector(FreeAssociationGroup.EpochNullifierAlreadyUsed.selector, g1, 1, UID_CAROL)
        );
        fag.joinWithPassport(g1, spamRejoin);

        // 4. Group 1 passes supermajority ReentryApproval (advances epoch 1 -> 2),
        //    yet Carol is STILL NOT forced back in until Carol voluntarily joins!
        vm.prank(alice);
        uint256 rePid = fag.proposeReentryApproval(g1, UID_CAROL, keccak256("welcome-back"));
        vm.prank(alice);
        fag.voteProposal(rePid);
        vm.prank(bob);
        fag.voteProposal(rePid);
        fag.executeProposal(rePid);

        // Still removed until Carol voluntarily consents!
        assertFalse(fag.isActiveMember(g1, carol), "group cannot force carol back in");

        // Now Carol voluntarily re-joins in epoch 2 -> succeeds!
        _join(g1, carol, UID_CAROL, SCOPE_1);
        assertTrue(fag.isActiveMember(g1, carol), "carol voluntarily rejoined in epoch 2");
    }

    function testExactMainnetZKPassportSelectorMatches() public pure {
        // Verify exact Solidity selector of official Ethereum Mainnet ZKPassportRootVerifier.verify(...)
        bytes4 sel = IZKPassportRootVerifier.verify.selector;
        bytes4 expected = bytes4(
            keccak256("verify((bytes32,(bytes32,bytes,bytes32[]),bytes,(uint256,string,string,bool)))")
        );
        assertTrue(sel == expected, "selector matches deployed Ethereum Mainnet RootVerifier");
    }
}
