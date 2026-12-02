// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {
    IZKPassportRootVerifier,
    IZKPassportVerifierHelper,
    ProofVerificationParams,
    BoundData
} from "./IZKPassportRootVerifier.sol";

/// @title FreeAssociationGroup — Dunbar-150 Zero-PII Consensus Group with Bi-Directional Exit & Quorum Removal
/// @notice Enforces the 5 Lean-verified Freedom of Association invariants (VerifiedLedgerZK.FreedomOfAssociation):
///   1. Unilateral voluntary exit (leaveGroup) — zero permission required; no hostage-taking.
///   2. Consensus-only removal (proposeRemoval + voteRemoval) — zero dictator kicks; requires constitutional supermajority.
///   3. Non-confiscation of vested civic equity — exiting or removal never forfeits accrued ETH/equity claims.
///   4. Strict cross-group & fork isolation — group scopes are disjoint; anyone can cleanly fork a new group.
///   5. Sybil-safe zero-PII ePassport verification bound to msg.sender + block.chainid via live ZKPassportRootVerifier.
contract FreeAssociationGroup {
    uint256 public constant DUNBAR_CAP = 150;
    uint256 public constant DEFAULT_VOTE_DURATION = 7 days;

    enum MemberStatus {
        None,
        Active,
        Exited,
        Removed
    }

    enum ProposalKind {
        Removal,
        ReentryApproval,
        PolicyProposal
    }

    struct Group {
        uint256 id;
        uint256 parentGroupId; // 0 if root cell, else forked from parentGroupId
        address founder;
        string domain;
        string scope;
        bytes32 policyHash;
        uint256 maxMembers;
        uint256 activeCount;
        uint256 epoch;
        uint16 removalNumer;
        uint16 removalDenom;
        bool exists;
    }

    struct Proposal {
        uint256 id;
        uint256 groupId;
        ProposalKind kind;
        address targetWallet;
        bytes32 targetNullifier;
        bytes32 payloadHash;
        uint256 snapshotActiveCount;
        uint256 yesVotes;
        uint256 deadline;
        bool executed;
    }

    IZKPassportRootVerifier public immutable rootVerifier;
    bool public immutable allowDevMode;

    uint256 public nextGroupId = 1;
    uint256 public nextProposalId = 1;

    mapping(uint256 => Group) internal _groups;
    mapping(bytes32 => uint256) public groupIdByDomainScopeHash;

    // Per-group membership keyed by both wallet and passport nullifier (1 human = 1 seat = 1 vote)
    mapping(uint256 => mapping(address => MemberStatus)) public walletStatus;
    mapping(uint256 => mapping(address => bytes32)) public walletToNullifier;
    mapping(uint256 => mapping(bytes32 => MemberStatus)) public nullifierStatus;
    mapping(uint256 => mapping(bytes32 => address)) public activeNullifierWallet;
    mapping(uint256 => mapping(uint256 => mapping(bytes32 => bool))) public epochNullifierUsed;

    // Mutual-consent re-entry approval after removal: groupId => epoch => nullifier => approved
    mapping(uint256 => mapping(uint256 => mapping(bytes32 => bool))) public reentryApproved;

    // Proposals and 1-nullifier-1-vote tracking
    mapping(uint256 => Proposal) internal _proposals;
    mapping(uint256 => mapping(bytes32 => bool)) public hasVotedProposal;

    // Non-confiscatable vested civic equity / dividend vault (strictly decoupled from group membership!)
    mapping(address => uint256) public vestedEquityWei;

    // === Events ===
    event GroupCreated(
        uint256 indexed groupId,
        uint256 indexed parentGroupId,
        address indexed founder,
        bytes32 policyHash,
        uint256 maxMembers,
        uint16 removalNumer,
        uint16 removalDenom
    );
    event GroupScopeSet(uint256 indexed groupId, string domain, string scope);
    event MemberJoined(
        uint256 indexed groupId,
        uint256 indexed epoch,
        address indexed wallet,
        bytes32 uniqueIdentifier
    );
    event MemberExited(
        uint256 indexed groupId,
        address indexed wallet,
        bytes32 uniqueIdentifier
    );
    event ProposalCreated(
        uint256 indexed proposalId,
        uint256 indexed groupId,
        ProposalKind kind,
        address targetWallet,
        bytes32 targetNullifier,
        uint256 snapshotActiveCount,
        uint256 deadline
    );
    event ProposalVoted(
        uint256 indexed proposalId,
        uint256 indexed groupId,
        bytes32 indexed voterNullifier,
        uint256 yesVotes
    );
    event MemberRemovedByConsensus(
        uint256 indexed proposalId,
        uint256 indexed groupId,
        address indexed targetWallet,
        bytes32 targetNullifier,
        uint256 yesVotes,
        uint256 snapshotActiveCount
    );
    event ReentryApprovedByConsensus(
        uint256 indexed proposalId,
        uint256 indexed groupId,
        uint256 indexed newEpoch,
        bytes32 targetNullifier
    );
    event PolicyProposalPassed(
        uint256 indexed proposalId,
        uint256 indexed groupId,
        bytes32 payloadHash,
        uint256 yesVotes,
        uint256 snapshotActiveCount
    );
    event VestedEquityCredited(address indexed recipient, uint256 amountWei);
    event VestedEquityClaimed(address indexed recipient, uint256 amountWei);

    // === Custom Errors ===
    error ZeroVerifierAddress();
    error InvalidDunbarCap(uint256 requested);
    error InvalidThreshold(uint16 numer, uint16 denom);
    error DuplicateDomainScope(bytes32 key);
    error GroupNotFound(uint256 groupId);
    error DevModeNotAllowed();
    error DomainMismatch();
    error ScopeMismatch();
    error InvalidPassportProof();
    error ZeroNullifier();
    error BoundSenderMismatch(address expected, address actual);
    error BoundChainMismatch(uint256 expected, uint256 actual);
    error GroupAtDunbarCapacity(uint256 groupId, uint256 cap);
    error WalletAlreadyActive(uint256 groupId, address wallet);
    error NullifierAlreadyActive(uint256 groupId, bytes32 nullifier);
    error EpochNullifierAlreadyUsed(uint256 groupId, uint256 epoch, bytes32 nullifier);
    error RemovedMemberNeedsReentryConsent(uint256 groupId, bytes32 nullifier);
    error NotActiveMember(uint256 groupId, address wallet);
    error TargetNotActive(uint256 groupId, address target);
    error TargetNotRemoved(uint256 groupId, bytes32 nullifier);
    error ProposalNotFound(uint256 proposalId);
    error ProposalExpired(uint256 proposalId, uint256 deadline);
    error ProposalAlreadyExecuted(uint256 proposalId);
    error AlreadyVoted(uint256 proposalId, bytes32 voterNullifier);
    error QuorumNotMet(uint256 yesVotes, uint256 snapshotActive, uint16 numer, uint16 denom);
    error NothingToClaim();
    error EthTransferFailed();

    constructor(address _rootVerifier, bool _allowDevMode) {
        if (_rootVerifier == address(0)) revert ZeroVerifierAddress();
        rootVerifier = IZKPassportRootVerifier(_rootVerifier);
        allowDevMode = _allowDevMode;
    }

    // === 1. Group Creation & Voluntary Clean Forking ===

    /// @notice Create a new root Dunbar-150 consensus group.
    function createGroup(
        string calldata domain,
        string calldata scope,
        bytes32 policyHash,
        uint256 maxMembers,
        uint16 removalNumer,
        uint16 removalDenom
    ) external returns (uint256 groupId) {
        return _createGroup(0, domain, scope, policyHash, maxMembers, removalNumer, removalDenom);
    }

    /// @notice Anyone (active, exited, or removed) can cleanly fork a new independent group scope.
    function forkGroup(
        uint256 parentGroupId,
        string calldata newDomain,
        string calldata newScope,
        bytes32 newPolicyHash,
        uint256 maxMembers,
        uint16 removalNumer,
        uint16 removalDenom
    ) external returns (uint256 groupId) {
        if (!_groups[parentGroupId].exists) revert GroupNotFound(parentGroupId);
        return _createGroup(
            parentGroupId,
            newDomain,
            newScope,
            newPolicyHash,
            maxMembers,
            removalNumer,
            removalDenom
        );
    }

    function _createGroup(
        uint256 parentGroupId,
        string calldata domain,
        string calldata scope,
        bytes32 policyHash,
        uint256 maxMembers,
        uint16 removalNumer,
        uint16 removalDenom
    ) internal returns (uint256 groupId) {
        if (maxMembers == 0 || maxMembers > DUNBAR_CAP) revert InvalidDunbarCap(maxMembers);
        // Require strict majority / supermajority (> 50% and <= 100%) so minorities cannot expel members.
        if (
            removalDenom == 0 ||
            removalNumer == 0 ||
            removalNumer > removalDenom ||
            uint256(removalNumer) * 2 <= uint256(removalDenom)
        ) {
            revert InvalidThreshold(removalNumer, removalDenom);
        }

        groupId = nextGroupId++;
        {
            bytes32 dsKey = keccak256(abi.encode(domain, scope));
            if (groupIdByDomainScopeHash[dsKey] != 0) revert DuplicateDomainScope(dsKey);
            groupIdByDomainScopeHash[dsKey] = groupId;
        }

        Group storage g = _groups[groupId];
        g.id = groupId;
        g.parentGroupId = parentGroupId;
        g.founder = msg.sender;
        g.domain = domain;
        g.scope = scope;
        g.policyHash = policyHash;
        g.maxMembers = maxMembers;
        g.epoch = 1;
        g.removalNumer = removalNumer;
        g.removalDenom = removalDenom;
        g.exists = true;

        emit GroupCreated(
            groupId,
            parentGroupId,
            msg.sender,
            policyHash,
            maxMembers,
            removalNumer,
            removalDenom
        );
        emit GroupScopeSet(groupId, domain, scope);
    }

    // === 2. Zero-PII ePassport Join (Sybil-Guarded + Sender/Chain Bound) ===

    /// @notice Join a Dunbar-150 group with a real zero-PII ZKPassport UltraHonk proof bound to msg.sender & chainId.
    function joinWithPassport(
        uint256 groupId,
        ProofVerificationParams calldata params
    ) external returns (bytes32 uniqueIdentifier) {
        Group storage g = _groups[groupId];
        if (!g.exists) revert GroupNotFound(groupId);
        if (g.activeCount >= g.maxMembers) revert GroupAtDunbarCapacity(groupId, g.maxMembers);
        if (walletStatus[groupId][msg.sender] == MemberStatus.Active) {
            revert WalletAlreadyActive(groupId, msg.sender);
        }

        // Enforce strict domain/scope/devMode binding before calling external verifier
        if (params.serviceConfig.devMode && !allowDevMode) revert DevModeNotAllowed();
        if (keccak256(bytes(params.serviceConfig.domain)) != keccak256(bytes(g.domain))) {
            revert DomainMismatch();
        }
        if (keccak256(bytes(params.serviceConfig.scope)) != keccak256(bytes(g.scope))) {
            revert ScopeMismatch();
        }

        // Live cryptographic verification via official ZKPassportRootVerifier
        (bool valid, bytes32 uid, address helper) = rootVerifier.verify(params);
        if (!valid) revert InvalidPassportProof();
        if (uid == bytes32(0)) revert ZeroNullifier();

        // Cryptographically verify proof was bound to THIS wallet and THIS chainId (zero cross-wallet/chain replay)
        BoundData memory bound = IZKPassportVerifierHelper(helper).getBoundData(params.committedInputs);
        if (bound.senderAddress != msg.sender) {
            revert BoundSenderMismatch(msg.sender, bound.senderAddress);
        }
        if (bound.chainId != block.chainid) {
            revert BoundChainMismatch(block.chainid, bound.chainId);
        }

        // Enforce 1-human-1-seat and Sybil epoch guard
        if (nullifierStatus[groupId][uid] == MemberStatus.Active) {
            revert NullifierAlreadyActive(groupId, uid);
        }
        if (epochNullifierUsed[groupId][g.epoch][uid]) {
            revert EpochNullifierAlreadyUsed(groupId, g.epoch, uid);
        }

        // If previously removed by consensus, re-entry strictly requires fresh consensus approval
        if (nullifierStatus[groupId][uid] == MemberStatus.Removed) {
            if (!reentryApproved[groupId][g.epoch][uid]) {
                revert RemovedMemberNeedsReentryConsent(groupId, uid);
            }
            reentryApproved[groupId][g.epoch][uid] = false;
        }

        epochNullifierUsed[groupId][g.epoch][uid] = true;
        walletStatus[groupId][msg.sender] = MemberStatus.Active;
        walletToNullifier[groupId][msg.sender] = uid;
        nullifierStatus[groupId][uid] = MemberStatus.Active;
        activeNullifierWallet[groupId][uid] = msg.sender;
        g.activeCount += 1;

        emit MemberJoined(groupId, g.epoch, msg.sender, uid);
        return uid;
    }

    // === 3. Unilateral Voluntary Exit (ZERO Permission Needed — Anti-Hostage Invariant) ===

    /// @notice Exit a group immediately and unconditionally. Never requires approval; never forfeits vested equity.
    function leaveGroup(uint256 groupId) external {
        Group storage g = _groups[groupId];
        if (!g.exists) revert GroupNotFound(groupId);
        if (walletStatus[groupId][msg.sender] != MemberStatus.Active) {
            revert NotActiveMember(groupId, msg.sender);
        }

        bytes32 uid = walletToNullifier[groupId][msg.sender];
        walletStatus[groupId][msg.sender] = MemberStatus.Exited;
        nullifierStatus[groupId][uid] = MemberStatus.Exited;
        activeNullifierWallet[groupId][uid] = address(0);
        g.activeCount -= 1;

        emit MemberExited(groupId, msg.sender, uid);
    }

    // === 4. Consensus-Only Removal, Mutual-Consent Re-Entry & 1-Human-1-Vote Proposals ===

    /// @notice Propose removing an active member (requires constitutional supermajority to execute; NO dictator kick).
    function proposeRemoval(
        uint256 groupId,
        address targetWallet,
        bytes32 reasonHash
    ) external returns (uint256 proposalId) {
        Group storage g = _groups[groupId];
        if (!g.exists) revert GroupNotFound(groupId);
        if (walletStatus[groupId][msg.sender] != MemberStatus.Active) {
            revert NotActiveMember(groupId, msg.sender);
        }
        if (walletStatus[groupId][targetWallet] != MemberStatus.Active) {
            revert TargetNotActive(groupId, targetWallet);
        }

        bytes32 targetUid = walletToNullifier[groupId][targetWallet];
        proposalId = _createProposal(
            groupId,
            ProposalKind.Removal,
            targetWallet,
            targetUid,
            reasonHash,
            g.activeCount
        );
    }

    /// @notice Propose approving re-entry for a previously removed passport nullifier (advances group epoch on pass).
    function proposeReentryApproval(
        uint256 groupId,
        bytes32 targetNullifier,
        bytes32 reasonHash
    ) external returns (uint256 proposalId) {
        Group storage g = _groups[groupId];
        if (!g.exists) revert GroupNotFound(groupId);
        if (walletStatus[groupId][msg.sender] != MemberStatus.Active) {
            revert NotActiveMember(groupId, msg.sender);
        }
        MemberStatus st = nullifierStatus[groupId][targetNullifier];
        if (st != MemberStatus.Removed && st != MemberStatus.Exited) {
            revert TargetNotRemoved(groupId, targetNullifier);
        }

        proposalId = _createProposal(
            groupId,
            ProposalKind.ReentryApproval,
            address(0),
            targetNullifier,
            reasonHash,
            g.activeCount
        );
    }

    /// @notice Propose a general 1-human-1-vote group consensus decision (e.g. policy update or civic bill).
    function proposePolicy(
        uint256 groupId,
        bytes32 payloadHash
    ) external returns (uint256 proposalId) {
        Group storage g = _groups[groupId];
        if (!g.exists) revert GroupNotFound(groupId);
        if (walletStatus[groupId][msg.sender] != MemberStatus.Active) {
            revert NotActiveMember(groupId, msg.sender);
        }

        proposalId = _createProposal(
            groupId,
            ProposalKind.PolicyProposal,
            address(0),
            bytes32(0),
            payloadHash,
            g.activeCount
        );
    }

    function _createProposal(
        uint256 groupId,
        ProposalKind kind,
        address targetWallet,
        bytes32 targetNullifier,
        bytes32 payloadHash,
        uint256 snapshotActiveCount
    ) internal returns (uint256 proposalId) {
        proposalId = nextProposalId++;
        uint256 deadline = block.timestamp + DEFAULT_VOTE_DURATION;
        _proposals[proposalId] = Proposal({
            id: proposalId,
            groupId: groupId,
            kind: kind,
            targetWallet: targetWallet,
            targetNullifier: targetNullifier,
            payloadHash: payloadHash,
            snapshotActiveCount: snapshotActiveCount,
            yesVotes: 0,
            deadline: deadline,
            executed: false
        });
        emit ProposalCreated(
            proposalId,
            groupId,
            kind,
            targetWallet,
            targetNullifier,
            snapshotActiveCount,
            deadline
        );
    }

    /// @notice Cast a 1-nullifier-1-vote YES vote on an open proposal.
    function voteProposal(uint256 proposalId) external {
        Proposal storage p = _proposals[proposalId];
        if (p.id == 0) revert ProposalNotFound(proposalId);
        if (p.executed) revert ProposalAlreadyExecuted(proposalId);
        if (block.timestamp > p.deadline) revert ProposalExpired(proposalId, p.deadline);
        if (walletStatus[p.groupId][msg.sender] != MemberStatus.Active) {
            revert NotActiveMember(p.groupId, msg.sender);
        }

        bytes32 voterUid = walletToNullifier[p.groupId][msg.sender];
        if (hasVotedProposal[proposalId][voterUid]) revert AlreadyVoted(proposalId, voterUid);

        hasVotedProposal[proposalId][voterUid] = true;
        p.yesVotes += 1;

        emit ProposalVoted(proposalId, p.groupId, voterUid, p.yesVotes);
    }

    /// @notice Execute a proposal ONLY once constitutional supermajority quorum is strictly met.
    function executeProposal(uint256 proposalId) external {
        Proposal storage p = _proposals[proposalId];
        if (p.id == 0) revert ProposalNotFound(proposalId);
        if (p.executed) revert ProposalAlreadyExecuted(proposalId);
        if (block.timestamp > p.deadline) revert ProposalExpired(proposalId, p.deadline);

        Group storage g = _groups[p.groupId];
        if (
            p.yesVotes == 0 ||
            p.yesVotes * uint256(g.removalDenom) < p.snapshotActiveCount * uint256(g.removalNumer)
        ) {
            revert QuorumNotMet(p.yesVotes, p.snapshotActiveCount, g.removalNumer, g.removalDenom);
        }

        p.executed = true;

        if (p.kind == ProposalKind.Removal) {
            // Re-verify target is still active (if they already exited voluntarily, no double decrement)
            if (walletStatus[p.groupId][p.targetWallet] == MemberStatus.Active) {
                walletStatus[p.groupId][p.targetWallet] = MemberStatus.Removed;
                nullifierStatus[p.groupId][p.targetNullifier] = MemberStatus.Removed;
                activeNullifierWallet[p.groupId][p.targetNullifier] = address(0);
                g.activeCount -= 1;
            }
            emit MemberRemovedByConsensus(
                proposalId,
                p.groupId,
                p.targetWallet,
                p.targetNullifier,
                p.yesVotes,
                p.snapshotActiveCount
            );
        } else if (p.kind == ProposalKind.ReentryApproval) {
            g.epoch += 1;
            reentryApproved[p.groupId][g.epoch][p.targetNullifier] = true;
            emit ReentryApprovedByConsensus(proposalId, p.groupId, g.epoch, p.targetNullifier);
        } else {
            g.policyHash = p.payloadHash;
            emit PolicyProposalPassed(
                proposalId,
                p.groupId,
                p.payloadHash,
                p.yesVotes,
                p.snapshotActiveCount
            );
        }
    }

    // === 5. Non-Confiscatable Vested Civic Equity / Dividend Vault ===

    /// @notice Credit vested ETH equity/dividend to any recipient (strictly independent of future exit/removal).
    function creditVestedEquity(address recipient) external payable {
        if (msg.value == 0) revert NothingToClaim();
        vestedEquityWei[recipient] += msg.value;
        emit VestedEquityCredited(recipient, msg.value);
    }

    /// @notice Claim 100% of vested ETH equity at any time — works identically whether Active, Exited, or Removed.
    function claimVestedEquity() external {
        uint256 amount = vestedEquityWei[msg.sender];
        if (amount == 0) revert NothingToClaim();
        vestedEquityWei[msg.sender] = 0;
        (bool ok, ) = msg.sender.call{value: amount}("");
        if (!ok) revert EthTransferFailed();
        emit VestedEquityClaimed(msg.sender, amount);
    }

    // === View Helpers ===

    function getGroup(uint256 groupId) external view returns (Group memory) {
        return _groups[groupId];
    }

    function getProposal(uint256 proposalId) external view returns (Proposal memory) {
        return _proposals[proposalId];
    }

    function isActiveMember(uint256 groupId, address wallet) external view returns (bool) {
        return walletStatus[groupId][wallet] == MemberStatus.Active;
    }

    function meetsQuorum(uint256 proposalId) external view returns (bool) {
        Proposal storage p = _proposals[proposalId];
        if (p.id == 0) return false;
        Group storage g = _groups[p.groupId];
        return p.yesVotes > 0 &&
            p.yesVotes * uint256(g.removalDenom) >= p.snapshotActiveCount * uint256(g.removalNumer);
    }
}
