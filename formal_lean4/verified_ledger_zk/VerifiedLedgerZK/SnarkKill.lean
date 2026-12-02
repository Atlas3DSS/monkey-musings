namespace VerifiedLedgerZK

/-!
# Theorem 2: SNARK-Kill & Monotonic Commit-or-Keep Transition

Models the Host fault/disagreement recovery loop:
1. Detect disagreement/fault and immediately kill the stale SNARK (invalidate active proof
   and append its ID to the immutable killed-proof set).
2. Escalate a bounded `≤ B`-token micro-ticket to the Sky model.
3. Re-run fresh blind counterfactuals using the returned data to obtain a candidate proposal.
4. Apply monotonic commit-or-keep: commit ONLY if the verifier passes every hard invariant
   (`candidate.hardInvariantsPassed ≥ s.hardInvariantsPassed`) and strictly improves the
   target objective (`candidate.objectiveScore > s.objectiveScore`); otherwise keep the
   pre-existing verified state with `proof = .none` (never resurrecting the killed SNARK).
-/

/-- Active proof slot held by the Host. -/
inductive ProofSlot where
  | none
  | active (proofId : Nat) (digest : Nat)
  deriving DecidableEq, Repr

/-- Bounded micro-ticket escalated to the Sky model (`tokens ≤ B`). -/
structure SkyMicroTicket (B : Nat) where
  tokens : Nat
  payloadDigest : Nat
  boundProof : tokens ≤ B

/-- Candidate proposal produced by re-running fresh blind counterfactuals. -/
structure CounterfactualCandidate where
  hardInvariantsPassed : Nat
  objectiveScore : Nat
  verifierPassed : Bool
  freshProofId : Nat
  freshDigest : Nat

/-- Host state tracked across SNARK-kill / escalation / commit-or-keep transitions. -/
structure HostState where
  hardInvariantsPassed : Nat
  objectiveScore : Nat
  proof : ProofSlot
  killedProofIds : List Nat
  lastTicketTokens : Nat
  deriving DecidableEq, Repr

/-- Invariant: no proof whose ID is in `killedProofIds` is currently active. -/
def NoKilledProofActive (s : HostState) : Prop :=
  ∀ pid digest, s.proof = ProofSlot.active pid digest → pid ∉ s.killedProofIds

/-- Step 1: Kill any currently active stale SNARK immediately upon fault/disagreement. -/
def killStaleSnark (s : HostState) : HostState :=
  match s.proof with
  | ProofSlot.none =>
      { s with proof := ProofSlot.none }
  | ProofSlot.active oldId _ =>
      { s with
        proof := ProofSlot.none
        killedProofIds := oldId :: s.killedProofIds }

/-- Step 2–4: After killing the stale SNARK and escalating a bounded micro-ticket,
apply monotonic commit-or-keep to the fresh counterfactual candidate. -/
def snarkKillCommitOrKeep
    (B : Nat)
    (s : HostState)
    (ticket : SkyMicroTicket B)
    (cand : CounterfactualCandidate) : HostState :=
  let sKilled := killStaleSnark s
  let isFresh := !sKilled.killedProofIds.contains cand.freshProofId
  if cand.verifierPassed = true ∧
     cand.hardInvariantsPassed ≥ sKilled.hardInvariantsPassed ∧
     cand.objectiveScore > sKilled.objectiveScore ∧
     isFresh = true then
    { hardInvariantsPassed := cand.hardInvariantsPassed
      objectiveScore := cand.objectiveScore
      proof := ProofSlot.active cand.freshProofId cand.freshDigest
      killedProofIds := sKilled.killedProofIds
      lastTicketTokens := ticket.tokens }
  else
    { sKilled with lastTicketTokens := ticket.tokens }

private theorem killStaleSnark_hardInvariants (s : HostState) :
    (killStaleSnark s).hardInvariantsPassed = s.hardInvariantsPassed := by
  cases h : s.proof <;> simp [killStaleSnark, h]

private theorem killStaleSnark_objective (s : HostState) :
    (killStaleSnark s).objectiveScore = s.objectiveScore := by
  cases h : s.proof <;> simp [killStaleSnark, h]

private theorem killStaleSnark_proof_none (s : HostState) :
    (killStaleSnark s).proof = ProofSlot.none := by
  cases h : s.proof <;> simp [killStaleSnark, h]

private theorem killStaleSnark_records_old
    (s : HostState) (oldId oldDigest : Nat)
    (hOld : s.proof = ProofSlot.active oldId oldDigest) :
    oldId ∈ (killStaleSnark s).killedProofIds := by
  simp [killStaleSnark, hOld]

private theorem killStaleSnark_preserves_killed
    (s : HostState) (pid : Nat) (hMem : pid ∈ s.killedProofIds) :
    pid ∈ (killStaleSnark s).killedProofIds := by
  cases h : s.proof with
  | none =>
      simp [killStaleSnark, h, hMem]
  | active oldId oldDigest =>
      simp [killStaleSnark, h, hMem]

private theorem not_mem_of_not_contains_eq_true
    (xs : List Nat) (x : Nat) (h : (!xs.contains x) = true) :
    x ∉ xs := by
  simpa using h

/--
**Theorem 2 (`snark_kill_monotonic_commit_or_keep`):**
For every Host state `s`, every bounded Sky micro-ticket (`tokens ≤ B`), and every
fresh counterfactual candidate `cand`, the resulting state
`s' := snarkKillCommitOrKeep B s ticket cand` satisfies ALL FIVE safety properties:
1. **Hard invariants never degrade:** `s'.hardInvariantsPassed ≥ s.hardInvariantsPassed`.
2. **Objective never regresses:** `s'.objectiveScore ≥ s.objectiveScore`.
3. **Micro-ticket escalation stays bounded:** `s'.lastTicketTokens ≤ B`.
4. **No killed SNARK is ever active:** `NoKilledProofActive s'`.
5. **Every previously active stale SNARK is permanently killed and never retained:**
   if `s.proof = .active oldId oldDigest`, then `oldId ∈ s'.killedProofIds`
   and `∀ d, s'.proof ≠ .active oldId d`.
-/
theorem snark_kill_monotonic_commit_or_keep
    (B : Nat)
    (s : HostState)
    (ticket : SkyMicroTicket B)
    (cand : CounterfactualCandidate) :
    let s' := snarkKillCommitOrKeep B s ticket cand
    s'.hardInvariantsPassed ≥ s.hardInvariantsPassed ∧
    s'.objectiveScore ≥ s.objectiveScore ∧
    s'.lastTicketTokens ≤ B ∧
    NoKilledProofActive s' ∧
    (∀ oldId oldDigest, s.proof = ProofSlot.active oldId oldDigest →
      oldId ∈ s'.killedProofIds ∧ ∀ d, s'.proof ≠ ProofSlot.active oldId d) := by
  dsimp only [snarkKillCommitOrKeep]
  split
  · rename_i hAccept
    rcases hAccept with ⟨_hVer, hHard, hObj, hFresh⟩
    have hHard' : cand.hardInvariantsPassed ≥ s.hardInvariantsPassed := by
      rw [killStaleSnark_hardInvariants] at hHard
      exact hHard
    have hObj' : cand.objectiveScore ≥ s.objectiveScore := by
      rw [killStaleSnark_objective] at hObj
      exact Nat.le_of_lt hObj
    have hNotMem : cand.freshProofId ∉ (killStaleSnark s).killedProofIds :=
      not_mem_of_not_contains_eq_true _ _ hFresh
    have hNoKilled : NoKilledProofActive
        { hardInvariantsPassed := cand.hardInvariantsPassed
          objectiveScore := cand.objectiveScore
          proof := ProofSlot.active cand.freshProofId cand.freshDigest
          killedProofIds := (killStaleSnark s).killedProofIds
          lastTicketTokens := ticket.tokens } := by
      intro pid digest hEq
      cases hEq
      exact hNotMem
    refine ⟨hHard', hObj', ticket.boundProof, hNoKilled, ?_⟩
    intro oldId oldDigest hOld
    have hInKilled : oldId ∈ (killStaleSnark s).killedProofIds :=
      killStaleSnark_records_old s oldId oldDigest hOld
    refine ⟨hInKilled, ?_⟩
    intro d hEq
    exact hNoKilled oldId d hEq hInKilled
  · have hHard' : (killStaleSnark s).hardInvariantsPassed ≥ s.hardInvariantsPassed := by
      rw [killStaleSnark_hardInvariants]
      exact Nat.le_refl _
    have hObj' : (killStaleSnark s).objectiveScore ≥ s.objectiveScore := by
      rw [killStaleSnark_objective]
      exact Nat.le_refl _
    have hNone : (killStaleSnark s).proof = ProofSlot.none :=
      killStaleSnark_proof_none s
    have hNoKilled : NoKilledProofActive { killStaleSnark s with lastTicketTokens := ticket.tokens } := by
      intro pid digest hEq
      dsimp only at hEq
      rw [hNone] at hEq
      cases hEq
    refine ⟨hHard', hObj', ticket.boundProof, hNoKilled, ?_⟩
    intro oldId oldDigest hOld
    have hInKilled : oldId ∈ (killStaleSnark s).killedProofIds :=
      killStaleSnark_records_old s oldId oldDigest hOld
    refine ⟨hInKilled, ?_⟩
    intro d hEq
    dsimp only at hEq
    rw [hNone] at hEq
    cases hEq

/-- Killed-proof log grows monotonically across every recovery transition. -/
theorem snark_kill_killed_set_monotone
    (B : Nat)
    (s : HostState)
    (ticket : SkyMicroTicket B)
    (cand : CounterfactualCandidate)
    (pid : Nat)
    (hMem : pid ∈ s.killedProofIds) :
    pid ∈ (snarkKillCommitOrKeep B s ticket cand).killedProofIds := by
  unfold snarkKillCommitOrKeep
  dsimp only
  split <;> exact killStaleSnark_preserves_killed s pid hMem

end VerifiedLedgerZK
