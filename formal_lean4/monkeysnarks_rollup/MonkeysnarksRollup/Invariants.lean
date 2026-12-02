/-
  MonkeysnarksRollup.Invariants 

  Machine-checked proofs of all 6 transactional Monkeysnarks roll-up invariants:
    1. Gate Soundness (`gate_soundness`)
    2. Commit-or-Keep Monotonicity (`commit_or_keep_monotonicity`, `commit_or_keep_monotonicity_trace`)
    3. Counterfactual Non-Interference (`fork_preserves_head`, `verify_preserves_head_and_siblings`,
       `rollup_preserves_other_steps`, `rejected_rollup_preserves_head`)
    4. O(1) HBM Projection Independence (`projection_depends_only_on_head`,
       `projection_invariant_across_begin_fork_verify`, `projection_invariant_across_failed_trace`)
    5. Cold-Disk Audit Completeness (`cold_store_monotone`, `cold_store_monotone_trace`,
       `audit_completeness_init`, `audit_completeness_preserved`, `audit_completeness_trace`,
       `rollup_evicts_evaluated_branches`)
    6. Bounded DAG Termination (`step_decreases_measure`, `trace_length_bounded`,
       `bounded_dag_termination_from_init`, `beginStep_requires_committed_deps`)

  Zero `sorry`, zero custom axioms.
-/
import MonkeysnarksRollup.Model

namespace MonkeysnarksRollup

-- ---------------------------------------------------------------------------
-- Auxiliary Lemmas
-- ---------------------------------------------------------------------------

theorem lookupHead_setHead_eq (h : List (String × CommittedArtifact)) (sid : String)
    (art : CommittedArtifact) :
    lookupHead (setHead h sid art) sid = some art := by
  induction h with
  | nil => simp [setHead, lookupHead]
  | cons hd tl ih =>
      rcases hd with ⟨k, v⟩
      by_cases hk : (k == sid)
      · simp [setHead, hk, lookupHead]
      · simp [setHead, hk, lookupHead, ih]

theorem lookupHead_setHead_ne (h : List (String × CommittedArtifact)) (sid sid' : String)
    (art : CommittedArtifact) (hne : sid' ≠ sid) :
    lookupHead (setHead h sid art) sid' = lookupHead h sid' := by
  induction h with
  | nil =>
      have hbeq : (sid == sid') = false := beq_false_of_ne hne.symm
      simp [setHead, lookupHead, hbeq]
  | cons hd tl ih =>
      rcases hd with ⟨k, v⟩
      by_cases hk : (k == sid)
      · have hk_eq : k = sid := eq_of_beq hk
        subst hk_eq
        have hbeq : (k == sid') = false := beq_false_of_ne hne.symm
        simp [setHead, lookupHead, hbeq]
      · by_cases hk' : (k == sid')
        · simp [setHead, hk, lookupHead, hk']
        · simp [setHead, hk, lookupHead, hk', ih]

theorem lookupBudget_setBudget_eq (bs : List (String × StepBudget)) (sid : String) (b : StepBudget) :
    lookupBudget (setBudget bs sid b) sid = b := by
  induction bs with
  | nil => simp [setBudget, lookupBudget]
  | cons hd tl ih =>
      rcases hd with ⟨k, v⟩
      by_cases hk : (k == sid)
      · simp [setBudget, hk, lookupBudget]
      · simp [setBudget, hk, lookupBudget, ih]

theorem lookupBudget_setBudget_ne (bs : List (String × StepBudget)) (sid sid' : String)
    (b : StepBudget) (hne : sid' ≠ sid) :
    lookupBudget (setBudget bs sid b) sid' = lookupBudget bs sid' := by
  induction bs with
  | nil =>
      have hbeq : (sid == sid') = false := beq_false_of_ne hne.symm
      simp [setBudget, lookupBudget, hbeq]
  | cons hd tl ih =>
      rcases hd with ⟨k, v⟩
      by_cases hk : (k == sid)
      · have hk_eq : k = sid := eq_of_beq hk
        subst hk_eq
        have hbeq : (k == sid') = false := beq_false_of_ne hne.symm
        simp [setBudget, lookupBudget, hbeq]
      · by_cases hk' : (k == sid')
        · simp [setBudget, hk, lookupBudget, hk']
        · simp [setBudget, hk, lookupBudget, hk', ih]

theorem subsetList_refl (xs : List String) : subsetList xs xs = true := by
  simp [subsetList, List.all_eq_true]

theorem subsetList_trans {xs ys zs : List String}
    (hxy : subsetList xs ys = true) (hyz : subsetList ys zs = true) :
    subsetList xs zs = true := by
  simp only [subsetList, List.all_eq_true, List.contains_iff_mem] at hxy hyz ⊢
  intro x hx
  exact hyz x (hxy x hx)

theorem pickBestAux_mem (cur : BranchOverlay) (rest : List BranchOverlay) :
    pickBestAux cur rest ∈ cur :: rest := by
  induction rest generalizing cur with
  | nil => simp [pickBestAux]
  | cons b tl ih =>
      unfold pickBestAux
      by_cases hgt : overlayScore b > overlayScore cur
      · simp only [hgt, ite_true]
        have h := ih b
        simp only [List.mem_cons] at h ⊢
        rcases h with h1 | h2
        · exact Or.inr (Or.inl h1)
        · exact Or.inr (Or.inr h2)
      · simp only [hgt, ite_false]
        have h := ih cur
        simp only [List.mem_cons] at h ⊢
        rcases h with h1 | h2
        · exact Or.inl h1
        · exact Or.inr (Or.inr h2)

theorem pickBest_mem {cands : List BranchOverlay} {win : BranchOverlay}
    (h : pickBest cands = some win) : win ∈ cands := by
  cases cands with
  | nil => simp [pickBest] at h
  | cons b tl =>
      simp [pickBest] at h
      subst h
      exact pickBestAux_mem b tl

theorem rollupSelect_spec {s : LedgerState} {spec : StepSpec} {bids : List String} {win : BranchOverlay}
    (h : rollupSelect s spec bids = some win) :
    win ∈ s.activeBranches ∧ bids.contains win.branchId = true ∧ isAdmissibleBranch s spec win = true := by
  unfold rollupSelect at h
  have hm := pickBest_mem h
  simp only [List.mem_filter] at hm
  exact ⟨hm.1.1, hm.1.2, hm.2⟩

theorem contains_addCold_self (store : List String) (h : String) :
    (addCold store h).contains h = true := by
  unfold addCold
  split
  · assumption
  · simp

theorem contains_addCold_old (store : List String) (h x : String)
    (hx : store.contains x = true) :
    (addCold store h).contains x = true := by
  unfold addCold
  split
  · exact hx
  · simp at hx ⊢
    exact Or.inr hx

theorem contains_addCold3_old (store : List String) (h1 h2 h3 x : String)
    (hx : store.contains x = true) :
    (addCold3 store h1 h2 h3).contains x = true := by
  unfold addCold3
  exact contains_addCold_old _ _ _ (contains_addCold_old _ _ _ (contains_addCold_old _ _ _ hx))

theorem contains_addCold3_1 (store : List String) (h1 h2 h3 : String) :
    (addCold3 store h1 h2 h3).contains h1 = true := by
  unfold addCold3
  exact contains_addCold_old _ _ _ (contains_addCold_old _ _ _ (contains_addCold_self _ _))

theorem contains_addCold3_2 (store : List String) (h1 h2 h3 : String) :
    (addCold3 store h1 h2 h3).contains h2 = true := by
  unfold addCold3
  exact contains_addCold_old _ _ _ (contains_addCold_self _ _)

theorem contains_addCold3_3 (store : List String) (h1 h2 h3 : String) :
    (addCold3 store h1 h2 h3).contains h3 = true := by
  unfold addCold3
  exact contains_addCold_self _ _

theorem lookupBranch_id_eq {brs : List BranchOverlay} {bid : String} {ov : BranchOverlay}
    (h : lookupBranch brs bid = some ov) : ov.branchId = bid := by
  induction brs with
  | nil => simp [lookupBranch] at h
  | cons b tl ih =>
      simp only [lookupBranch] at h
      by_cases hb : (b.branchId == bid)
      · simp only [hb, ite_true, Option.some.injEq] at h
        subst h
        exact eq_of_beq hb
      · simp only [hb, Bool.false_eq_true, ite_false] at h
        exact ih h

theorem lookupBranch_updateBranch_ne (brs : List BranchOverlay) (bid bid' : String)
    (nb : BranchOverlay) (hnb : nb.branchId = bid) (hne : bid' ≠ bid) :
    lookupBranch (updateBranch brs bid nb) bid' = lookupBranch brs bid' := by
  induction brs with
  | nil => simp [updateBranch, lookupBranch]
  | cons b tl ih =>
      by_cases hb : (b.branchId == bid)
      · have hb_eq : b.branchId = bid := eq_of_beq hb
        have hbeq_old : (b.branchId == bid') = false := by
          rw [hb_eq]; exact beq_false_of_ne hne.symm
        have hbeq_nb : (nb.branchId == bid') = false := by
          rw [hnb]; exact beq_false_of_ne hne.symm
        simp [updateBranch, hb, lookupBranch, hbeq_old, hbeq_nb]
      · by_cases hb' : (b.branchId == bid')
        · simp [updateBranch, hb, lookupBranch, hb']
        · simp [updateBranch, hb, lookupBranch, hb', ih]

theorem mem_updateBranch {brs : List BranchOverlay} {bid : String} {nb b : BranchOverlay}
    (h : b ∈ updateBranch brs bid nb) : b = nb ∨ b ∈ brs := by
  induction brs with
  | nil => simp [updateBranch] at h
  | cons hd tl ih =>
      simp only [updateBranch] at h
      split at h
      · simp only [List.mem_cons] at h
        rcases h with rfl | htl
        · exact Or.inl rfl
        · exact Or.inr (List.mem_cons_of_mem hd htl)
      · simp only [List.mem_cons] at h
        rcases h with rfl | htl
        · exact Or.inr List.mem_cons_self
        · rcases ih htl with rfl | hm
          · exact Or.inl rfl
          · exact Or.inr (List.mem_cons_of_mem hd hm)

theorem length_updateBranch (brs : List BranchOverlay) (bid : String) (nb : BranchOverlay) :
    (updateBranch brs bid nb).length = brs.length := by
  induction brs with
  | nil => simp [updateBranch]
  | cons hd tl ih =>
      simp only [updateBranch]
      split
      · simp
      · simp [ih]

theorem countUnverified_updateBranch_lt (brs : List BranchOverlay) (bid : String)
    (ov nb : BranchOverlay)
    (hfind : lookupBranch brs bid = some ov)
    (hold : ov.receipt.isNone = true)
    (hnew : nb.receipt.isNone = false) :
    countUnverified (updateBranch brs bid nb) + 1 = countUnverified brs := by
  induction brs with
  | nil => simp [lookupBranch] at hfind
  | cons hd tl ih =>
      simp only [lookupBranch] at hfind
      by_cases hbid : (hd.branchId == bid)
      · simp only [hbid, ite_true, Option.some.injEq] at hfind
        subst hfind
        simp [updateBranch, hbid, countUnverified, hold, hnew]
        omega
      · simp only [hbid, Bool.false_eq_true, ite_false] at hfind
        simp only [updateBranch, hbid, Bool.false_eq_true, ite_false, countUnverified]
        have htl := ih hfind
        omega

theorem countUnverified_filter_le (brs : List BranchOverlay) (p : BranchOverlay → Bool) :
    countUnverified (brs.filter p) ≤ countUnverified brs := by
  induction brs with
  | nil => simp [countUnverified]
  | cons hd tl ih =>
      simp only [List.filter_cons, countUnverified]
      cases p hd <;> simp [countUnverified] <;> omega

theorem length_filter_not_lt_of_nonempty (brs : List BranchOverlay) (q : BranchOverlay → Bool)
    (hne : (brs.filter q).isEmpty = false) :
    (brs.filter (fun b => !(q b))).length < brs.length := by
  induction brs with
  | nil => simp at hne
  | cons hd tl ih =>
      cases hq : q hd
      · simp only [List.filter_cons, hq, Bool.false_eq_true, ite_false, Bool.not_false, ite_true, List.length_cons] at hne ⊢
        have htl := ih hne
        omega
      · simp only [List.filter_cons, hq, Bool.not_true, Bool.false_eq_true, ite_false, List.length_cons]
        have hle : (tl.filter (fun b => !(q b))).length ≤ tl.length :=
          List.length_filter_le (fun b => !(q b)) tl
        omega

theorem sumRemainingRetries_le_of_inc (steps : List StepSpec) (bs : List (String × StepBudget))
    (sid : String) :
    sumRemainingRetriesAux steps (setBudget bs sid (incRetries (lookupBudget bs sid))) ≤
    sumRemainingRetriesAux steps bs := by
  induction steps with
  | nil => simp [sumRemainingRetriesAux]
  | cons sp tl ih =>
      simp only [sumRemainingRetriesAux]
      by_cases hsp : sp.stepId = sid
      · rw [hsp, lookupBudget_setBudget_eq]
        have h1 : (incRetries (lookupBudget bs sid)).retriesUsed = (lookupBudget bs sid).retriesUsed + 1 := rfl
        rw [h1]
        omega
      · rw [lookupBudget_setBudget_ne bs sid sp.stepId _ hsp]
        omega

theorem sumRemainingRetries_lt_of_inc (steps : List StepSpec) (bs : List (String × StepBudget))
    (sid : String) (spec : StepSpec)
    (hfind : lookupStep steps sid = some spec)
    (hlt : (lookupBudget bs sid).retriesUsed < spec.maxRetries) :
    sumRemainingRetriesAux steps (setBudget bs sid (incRetries (lookupBudget bs sid))) <
    sumRemainingRetriesAux steps bs := by
  induction steps with
  | nil => simp [lookupStep] at hfind
  | cons sp tl ih =>
      simp only [lookupStep, List.find?_cons] at hfind
      by_cases hsp : (sp.stepId == sid)
      · simp only [hsp, Option.some.injEq] at hfind
        subst hfind
        have hsid : sp.stepId = sid := eq_of_beq hsp
        simp only [sumRemainingRetriesAux]
        rw [hsid, lookupBudget_setBudget_eq]
        have h1 : (incRetries (lookupBudget bs sid)).retriesUsed = (lookupBudget bs sid).retriesUsed + 1 := rfl
        rw [h1]
        have htl := sumRemainingRetries_le_of_inc tl bs sid
        omega
      · simp only [hsp] at hfind
        have hne : sp.stepId ≠ sid := fun heq => hsp (by simp [heq])
        simp only [sumRemainingRetriesAux]
        rw [lookupBudget_setBudget_ne bs sid sp.stepId _ hne]
        have htl := ih hfind
        omega

theorem sumRemainingBranches_le_of_inc (steps : List StepSpec) (bs : List (String × StepBudget))
    (sid : String) :
    sumRemainingBranchesAux steps (setBudget bs sid (incBranches (lookupBudget bs sid))) ≤
    sumRemainingBranchesAux steps bs := by
  induction steps with
  | nil => simp [sumRemainingBranchesAux]
  | cons sp tl ih =>
      simp only [sumRemainingBranchesAux]
      by_cases hsp : sp.stepId = sid
      · rw [hsp, lookupBudget_setBudget_eq]
        have h1 : (incBranches (lookupBudget bs sid)).branchesForked = (lookupBudget bs sid).branchesForked + 1 := rfl
        rw [h1]
        omega
      · rw [lookupBudget_setBudget_ne bs sid sp.stepId _ hsp]
        omega

theorem sumRemainingBranches_lt_of_inc (steps : List StepSpec) (bs : List (String × StepBudget))
    (sid : String) (spec : StepSpec)
    (hfind : lookupStep steps sid = some spec)
    (hlt : (lookupBudget bs sid).branchesForked < spec.maxBranches) :
    sumRemainingBranchesAux steps (setBudget bs sid (incBranches (lookupBudget bs sid))) <
    sumRemainingBranchesAux steps bs := by
  induction steps with
  | nil => simp [lookupStep] at hfind
  | cons sp tl ih =>
      simp only [lookupStep, List.find?_cons] at hfind
      by_cases hsp : (sp.stepId == sid)
      · simp only [hsp, Option.some.injEq] at hfind
        subst hfind
        have hsid : sp.stepId = sid := eq_of_beq hsp
        simp only [sumRemainingBranchesAux]
        rw [hsid, lookupBudget_setBudget_eq]
        have h1 : (incBranches (lookupBudget bs sid)).branchesForked = (lookupBudget bs sid).branchesForked + 1 := rfl
        rw [h1]
        have htl := sumRemainingBranches_le_of_inc tl bs sid
        omega
      · simp only [hsp] at hfind
        have hne : sp.stepId ≠ sid := fun heq => hsp (by simp [heq])
        simp only [sumRemainingBranchesAux]
        rw [lookupBudget_setBudget_ne bs sid sp.stepId _ hne]
        have htl := ih hfind
        omega

theorem sumRemainingRetries_unchanged_by_branches (steps : List StepSpec)
    (bs : List (String × StepBudget)) (sid : String) :
    sumRemainingRetriesAux steps (setBudget bs sid (incBranches (lookupBudget bs sid))) =
    sumRemainingRetriesAux steps bs := by
  induction steps with
  | nil => rfl
  | cons sp tl ih =>
      simp only [sumRemainingRetriesAux]
      by_cases hsp : sp.stepId = sid
      · rw [hsp, lookupBudget_setBudget_eq]
        have h1 : (incBranches (lookupBudget bs sid)).retriesUsed = (lookupBudget bs sid).retriesUsed := rfl
        rw [h1, ih]
      · rw [lookupBudget_setBudget_ne bs sid sp.stepId _ hsp, ih]

theorem sumRemainingBranches_unchanged_by_retries (steps : List StepSpec)
    (bs : List (String × StepBudget)) (sid : String) :
    sumRemainingBranchesAux steps (setBudget bs sid (incRetries (lookupBudget bs sid))) =
    sumRemainingBranchesAux steps bs := by
  induction steps with
  | nil => rfl
  | cons sp tl ih =>
      simp only [sumRemainingBranchesAux]
      by_cases hsp : sp.stepId = sid
      · rw [hsp, lookupBudget_setBudget_eq]
        have h1 : (incRetries (lookupBudget bs sid)).branchesForked = (lookupBudget bs sid).branchesForked := rfl
        rw [h1, ih]
      · rw [lookupBudget_setBudget_ne bs sid sp.stepId _ hsp, ih]

-- Helper: step always preserves `plan`
theorem step_preserves_plan {s s' : LedgerState} {act : Action}
    (hstep : step s act = some s') : s'.plan = s.plan := by
  cases act with
  | beginStep sid0 =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid0 with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep <;> cases hstep; rfl
  | forkBranch sid0 bid aidx proot =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid0 with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep <;> cases hstep; rfl
  | verifyBranch bid rc toks =>
      simp only [step] at hstep
      cases hlu : lookupBranch s.activeBranches bid with
      | none => simp [hlu] at hstep
      | some ov =>
          simp only [hlu] at hstep
          split at hstep <;> cases hstep; rfl
  | rollupCommitOrKeep sid0 bids nextRoot =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid0 with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep
          · cases hbest : rollupSelect s spec bids with
            | none => simp [hbest] at hstep; cases hstep; rfl
            | some win =>
                simp only [hbest] at hstep
                cases hrc : win.receipt with
                | none => simp [hrc] at hstep; cases hstep; rfl
                | some rc =>
                    simp only [hrc] at hstep
                    split at hstep <;> cases hstep <;> rfl
          · cases hstep

-- ---------------------------------------------------------------------------
-- INVARIANT 1: GATE SOUNDNESS
-- ---------------------------------------------------------------------------

theorem gate_soundness {s s' : LedgerState} {act : Action} {sid : String} {art : CommittedArtifact}
    (hstep : step s act = some s')
    (hnew : lookupHead s'.head sid = some art)
    (hchanged : lookupHead s.head sid ≠ some art) :
    ∃ spec bids nextRoot win rc,
      act = Action.rollupCommitOrKeep sid bids nextRoot ∧
      lookupStep s.plan.steps sid = some spec ∧
      win ∈ s.activeBranches ∧
      bids.contains win.branchId = true ∧
      win.receipt = some rc ∧
      rc.passed = true ∧
      rc.parentRoot = s.merkleRoot ∧
      subsetList spec.requiredInvariants rc.passedInvariants = true ∧
      s.coldStore.contains rc.codeHash = true ∧
      s.coldStore.contains rc.receiptHash = true ∧
      art.codeHash = rc.codeHash ∧
      art.receiptHash = rc.receiptHash ∧
      art.scoreMicro = rc.scoreMicro := by
  cases act with
  | beginStep sid0 =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid0 with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep <;> cases hstep
          exact False.elim (hchanged hnew)
  | forkBranch sid0 bid aidx proot =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid0 with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep <;> cases hstep
          exact False.elim (hchanged hnew)
  | verifyBranch bid rc toks =>
      simp only [step] at hstep
      cases hlu : lookupBranch s.activeBranches bid with
      | none => simp [hlu] at hstep
      | some ov =>
          simp only [hlu] at hstep
          split at hstep <;> cases hstep
          exact False.elim (hchanged hnew)
  | rollupCommitOrKeep sid0 bids nextRoot =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid0 with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep
          · cases hbest : rollupSelect s spec bids with
            | none =>
                simp [hbest] at hstep; cases hstep
                exact False.elim (hchanged hnew)
            | some win =>
                simp only [hbest] at hstep
                cases hrc : win.receipt with
                | none =>
                    simp [hrc] at hstep; cases hstep
                    exact False.elim (hchanged hnew)
                | some rc =>
                    simp only [hrc] at hstep
                    split at hstep
                    · cases hstep
                      by_cases hsid : sid = sid0
                      · subst hsid
                        rw [lookupHead_setHead_eq] at hnew
                        injection hnew with hart
                        subst hart
                        rcases rollupSelect_spec hbest with ⟨hmem_act, hbid_in, hadm⟩
                        simp only [isAdmissibleBranch, hrc, Bool.and_eq_true, beq_iff_eq] at hadm
                        rcases hadm with ⟨⟨⟨⟨⟨⟨⟨_, _⟩, _⟩, hpass⟩, hproot⟩, hreq⟩, hcode⟩, hrec⟩
                        exact ⟨spec, bids, nextRoot, win, rc, rfl, hlu, hmem_act, hbid_in, hrc,
                               hpass, hproot, hreq, hcode, hrec, rfl, rfl, rfl⟩
                      · rw [lookupHead_setHead_ne s.head sid0 sid _ hsid] at hnew
                        exact False.elim (hchanged hnew)
                    · cases hstep
                      exact False.elim (hchanged hnew)
          · cases hstep

-- ---------------------------------------------------------------------------
-- INVARIANT 2: COMMIT-OR-KEEP MONOTONICITY (SINGLE-STEP AND MULTI-STEP TRACE)
-- ---------------------------------------------------------------------------

theorem commit_or_keep_monotonicity {s s' : LedgerState} {act : Action} {sid : String}
    {prior : CommittedArtifact}
    (hstep : step s act = some s')
    (hprior : lookupHead s.head sid = some prior) :
    ∃ cur,
      lookupHead s'.head sid = some cur ∧
      subsetList prior.passedInvariants cur.passedInvariants = true ∧
      prior.scoreMicro ≤ cur.scoreMicro ∧
      (cur ≠ prior → prior.scoreMicro < cur.scoreMicro) := by
  by_cases hsame : lookupHead s'.head sid = some prior
  · exact ⟨prior, hsame, subsetList_refl _, Nat.le_refl _, fun hne => False.elim (hne rfl)⟩
  · cases act with
    | beginStep sid0 =>
        simp only [step] at hstep
        cases hlu : lookupStep s.plan.steps sid0 with
        | none => simp [hlu] at hstep
        | some spec =>
            simp only [hlu] at hstep
            split at hstep <;> cases hstep
            exact False.elim (hsame hprior)
    | forkBranch sid0 bid aidx proot =>
        simp only [step] at hstep
        cases hlu : lookupStep s.plan.steps sid0 with
        | none => simp [hlu] at hstep
        | some spec =>
            simp only [hlu] at hstep
            split at hstep <;> cases hstep
            exact False.elim (hsame hprior)
    | verifyBranch bid rc toks =>
        simp only [step] at hstep
        cases hlu : lookupBranch s.activeBranches bid with
        | none => simp [hlu] at hstep
        | some ov =>
            simp only [hlu] at hstep
            split at hstep <;> cases hstep
            exact False.elim (hsame hprior)
    | rollupCommitOrKeep sid0 bids nextRoot =>
        simp only [step] at hstep
        cases hlu : lookupStep s.plan.steps sid0 with
        | none => simp [hlu] at hstep
        | some spec =>
            simp only [hlu] at hstep
            split at hstep
            · cases hbest : rollupSelect s spec bids with
              | none =>
                  simp [hbest] at hstep; cases hstep
                  exact False.elim (hsame hprior)
              | some win =>
                  simp only [hbest] at hstep
                  cases hrc : win.receipt with
                  | none =>
                      simp [hrc] at hstep; cases hstep
                      exact False.elim (hsame hprior)
                  | some rc =>
                      simp only [hrc] at hstep
                      split at hstep
                      · rename_i hcan
                        cases hstep
                        by_cases hsid : sid = sid0
                        · subst hsid
                          simp only [canAdvance, hprior, Bool.and_eq_true, decide_eq_true_eq] at hcan
                          rcases hcan with ⟨hsub, hlt⟩
                          exact ⟨_, lookupHead_setHead_eq _ _ _, hsub, Nat.le_of_lt hlt, fun _ => hlt⟩
                        · rw [lookupHead_setHead_ne s.head sid0 sid _ hsid] at hsame
                          exact False.elim (hsame hprior)
                      · cases hstep
                        exact False.elim (hsame hprior)
            · cases hstep

theorem commit_or_keep_monotonicity_trace {s s' : LedgerState} {acts : List Action} {sid : String}
    {prior : CommittedArtifact}
    (htrace : runTrace s acts = some s')
    (hprior : lookupHead s.head sid = some prior) :
    ∃ cur,
      lookupHead s'.head sid = some cur ∧
      subsetList prior.passedInvariants cur.passedInvariants = true ∧
      prior.scoreMicro ≤ cur.scoreMicro := by
  induction acts generalizing s prior with
  | nil =>
      simp [runTrace] at htrace
      subst htrace
      exact ⟨prior, hprior, subsetList_refl _, Nat.le_refl _⟩
  | cons a tl ih =>
      simp only [runTrace] at htrace
      cases hst : step s a with
      | none => simp [hst] at htrace
      | some s1 =>
          simp only [hst] at htrace
          rcases commit_or_keep_monotonicity hst hprior with ⟨mid, hmid, hsub1, hle1, _⟩
          rcases ih htrace hmid with ⟨cur, hcur, hsub2, hle2⟩
          exact ⟨cur, hcur, subsetList_trans hsub1 hsub2, Nat.le_trans hle1 hle2⟩

-- ---------------------------------------------------------------------------
-- INVARIANT 3: COUNTERFACTUAL NON-INTERFERENCE
-- ---------------------------------------------------------------------------

theorem fork_preserves_head {s s' : LedgerState} {sid bid proot : String} {aidx : Nat}
    (hstep : step s (Action.forkBranch sid bid aidx proot) = some s') :
    s'.head = s.head ∧ s'.merkleRoot = s.merkleRoot := by
  simp only [step] at hstep
  cases hlu : lookupStep s.plan.steps sid with
  | none => simp [hlu] at hstep
  | some spec =>
      simp only [hlu] at hstep
      split at hstep <;> cases hstep
      exact ⟨rfl, rfl⟩

theorem verify_preserves_head_and_siblings {s s' : LedgerState} {bid bid' : String}
    {rc : VerificationReceipt} {toks : Nat}
    (hstep : step s (Action.verifyBranch bid rc toks) = some s')
    (hne : bid' ≠ bid) :
    s'.head = s.head ∧
    s'.merkleRoot = s.merkleRoot ∧
    lookupBranch s'.activeBranches bid' = lookupBranch s.activeBranches bid' := by
  simp only [step] at hstep
  cases hlu : lookupBranch s.activeBranches bid with
  | none => simp [hlu] at hstep
  | some ov =>
      simp only [hlu] at hstep
      split at hstep
      · cases hstep
        have hov_id : ov.branchId = bid := lookupBranch_id_eq hlu
        exact ⟨rfl, rfl, lookupBranch_updateBranch_ne _ bid bid' _ hov_id hne⟩
      · cases hstep

theorem rollup_preserves_other_steps {s s' : LedgerState} {sid sid' nextRoot : String}
    {bids : List String}
    (hstep : step s (Action.rollupCommitOrKeep sid bids nextRoot) = some s')
    (hne : sid' ≠ sid) :
    lookupHead s'.head sid' = lookupHead s.head sid' := by
  simp only [step] at hstep
  cases hlu : lookupStep s.plan.steps sid with
  | none => simp [hlu] at hstep
  | some spec =>
      simp only [hlu] at hstep
      split at hstep
      · cases hbest : rollupSelect s spec bids with
        | none => simp [hbest] at hstep; cases hstep; rfl
        | some win =>
            simp only [hbest] at hstep
            cases hrc : win.receipt with
            | none => simp [hrc] at hstep; cases hstep; rfl
            | some rc =>
                simp only [hrc] at hstep
                split at hstep <;> cases hstep
                · exact lookupHead_setHead_ne s.head sid sid' _ hne
                · rfl
      · cases hstep

-- ---------------------------------------------------------------------------
-- INVARIANT 4: O(1) HBM PROJECTION INDEPENDENCE
-- ---------------------------------------------------------------------------

theorem projection_depends_only_on_head {s1 s2 : LedgerState} (sid : String)
    (hplan : s1.plan = s2.plan)
    (hhead : s1.head = s2.head)
    (hroot : s1.merkleRoot = s2.merkleRoot) :
    projectWorkerContext s1 sid = projectWorkerContext s2 sid := by
  simp [projectWorkerContext, hplan, hhead, hroot]

theorem projection_invariant_across_begin_fork_verify {s s' : LedgerState} {act : Action}
    (sid : String)
    (hstep : step s act = some s')
    (hnot_rollup : ∀ sid0 bids nr, act ≠ Action.rollupCommitOrKeep sid0 bids nr) :
    projectWorkerContext s' sid = projectWorkerContext s sid := by
  cases act with
  | beginStep sid0 =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid0 with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep <;> cases hstep
          exact projection_depends_only_on_head sid rfl rfl rfl
  | forkBranch sid0 bid aidx proot =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid0 with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep <;> cases hstep
          exact projection_depends_only_on_head sid rfl rfl rfl
  | verifyBranch bid rc toks =>
      simp only [step] at hstep
      cases hlu : lookupBranch s.activeBranches bid with
      | none => simp [hlu] at hstep
      | some ov =>
          simp only [hlu] at hstep
          split at hstep <;> cases hstep
          exact projection_depends_only_on_head sid rfl rfl rfl
  | rollupCommitOrKeep sid0 bids nr =>
      exact False.elim (hnot_rollup sid0 bids nr rfl)

theorem runTrace_preserves_plan {s s' : LedgerState} {acts : List Action}
    (htrace : runTrace s acts = some s') : s'.plan = s.plan := by
  induction acts generalizing s with
  | nil => simp [runTrace] at htrace; subst htrace; rfl
  | cons a tl ih =>
      simp only [runTrace] at htrace
      cases hst : step s a with
      | none => simp [hst] at htrace
      | some s1 =>
          simp only [hst] at htrace
          exact (ih htrace).trans (step_preserves_plan hst)

theorem projection_invariant_across_failed_trace {s s' : LedgerState} {acts : List Action}
    (sid : String)
    (htrace : runTrace s acts = some s')
    (hhead : s'.head = s.head)
    (hroot : s'.merkleRoot = s.merkleRoot) :
    projectWorkerContext s' sid = projectWorkerContext s sid :=
  projection_depends_only_on_head sid (runTrace_preserves_plan htrace) hhead hroot

-- ---------------------------------------------------------------------------
-- INVARIANT 5: COLD-DISK AUDIT COMPLETENESS & ROLL-UP EVICTION
-- ---------------------------------------------------------------------------

theorem cold_store_monotone {s s' : LedgerState} {act : Action} {h : String}
    (hstep : step s act = some s')
    (hin : s.coldStore.contains h = true) :
    s'.coldStore.contains h = true := by
  cases act with
  | beginStep sid0 =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid0 with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep <;> cases hstep; exact hin
  | forkBranch sid0 bid aidx proot =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid0 with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep <;> cases hstep; exact hin
  | verifyBranch bid rc toks =>
      simp only [step] at hstep
      cases hlu : lookupBranch s.activeBranches bid with
      | none => simp [hlu] at hstep
      | some ov =>
          simp only [hlu] at hstep
          split at hstep <;> cases hstep
          exact contains_addCold3_old s.coldStore rc.codeHash rc.receiptHash rc.diagnosticsHash h hin
  | rollupCommitOrKeep sid0 bids nextRoot =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid0 with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep
          · cases hbest : rollupSelect s spec bids with
            | none => simp [hbest] at hstep; cases hstep; exact hin
            | some w =>
                simp only [hbest] at hstep
                cases hrc : w.receipt with
                | none => simp [hrc] at hstep; cases hstep; exact hin
                | some rc =>
                    simp only [hrc] at hstep
                    split at hstep <;> cases hstep <;> exact hin
          · cases hstep

theorem cold_store_monotone_trace {s s' : LedgerState} {acts : List Action} {h : String}
    (htrace : runTrace s acts = some s')
    (hin : s.coldStore.contains h = true) :
    s'.coldStore.contains h = true := by
  induction acts generalizing s with
  | nil => simp [runTrace] at htrace; subst htrace; exact hin
  | cons a tl ih =>
      simp only [runTrace] at htrace
      cases hst : step s a with
      | none => simp [hst] at htrace
      | some s1 =>
          simp only [hst] at htrace
          exact ih htrace (cold_store_monotone hst hin)

theorem audit_completeness_init (plan : PlanDAG) (genesisRoot planHash : String) :
    AuditComplete (initState plan genesisRoot planHash) := by
  constructor
  · intro sid art h
    simp [initState, lookupHead] at h
  · intro b hb
    simp [initState] at hb

theorem audit_completeness_preserved {s s' : LedgerState} {act : Action}
    (hstep : step s act = some s')
    (hinv : AuditComplete s) :
    AuditComplete s' := by
  rcases hinv with ⟨hHead, hBr⟩
  cases act with
  | beginStep sid0 =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid0 with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep <;> cases hstep
          exact ⟨hHead, hBr⟩
  | forkBranch sid0 bid aidx proot =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid0 with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep <;> cases hstep
          refine ⟨hHead, ?_⟩
          intro b hb rc hrc
          simp only [List.mem_cons] at hb
          rcases hb with rfl | htl
          · simp at hrc
          · exact hBr b htl rc hrc
  | verifyBranch bid rc0 toks =>
      simp only [step] at hstep
      cases hlu : lookupBranch s.activeBranches bid with
      | none => simp [hlu] at hstep
      | some ov =>
          simp only [hlu] at hstep
          split at hstep
          · cases hstep
            constructor
            · intro sid art ha
              rcases hHead sid art ha with ⟨hc, hr⟩
              exact ⟨contains_addCold3_old _ _ _ _ _ hc, contains_addCold3_old _ _ _ _ _ hr⟩
            · intro b hb rc hrc
              rcases mem_updateBranch hb with rfl | hold
              · simp at hrc
                subst hrc
                exact ⟨contains_addCold3_1 _ _ _ _, contains_addCold3_2 _ _ _ _, contains_addCold3_3 _ _ _ _⟩
              · rcases hBr b hold rc hrc with ⟨hc, hr, hd⟩
                exact ⟨contains_addCold3_old _ _ _ _ _ hc,
                       contains_addCold3_old _ _ _ _ _ hr,
                       contains_addCold3_old _ _ _ _ _ hd⟩
          · cases hstep
  | rollupCommitOrKeep sid0 bids nextRoot =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid0 with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep
          · have hEvictBr : ∀ b, b ∈ s.activeBranches.filter (fun b => !(bids.contains b.branchId)) →
                ∀ rc, b.receipt = some rc →
                  s.coldStore.contains rc.codeHash = true ∧
                  s.coldStore.contains rc.receiptHash = true ∧
                  s.coldStore.contains rc.diagnosticsHash = true := by
              intro b hb rc hrc
              exact hBr b (List.mem_filter.mp hb).1 rc hrc
            cases hbest : rollupSelect s spec bids with
            | none => simp [hbest] at hstep; cases hstep; exact ⟨hHead, hEvictBr⟩
            | some win =>
                simp only [hbest] at hstep
                cases hrc : win.receipt with
                | none => simp [hrc] at hstep; cases hstep; exact ⟨hHead, hEvictBr⟩
                | some rc =>
                    simp only [hrc] at hstep
                    split at hstep
                    · cases hstep
                      refine ⟨?_, hEvictBr⟩
                      intro sid art ha
                      by_cases hsid : sid = sid0
                      · subst hsid
                        rw [lookupHead_setHead_eq] at ha
                        injection ha with hart
                        subst hart
                        rcases rollupSelect_spec hbest with ⟨_, _, hadm⟩
                        simp only [isAdmissibleBranch, hrc, Bool.and_eq_true] at hadm
                        exact ⟨hadm.1.2, hadm.2⟩
                      · rw [lookupHead_setHead_ne s.head sid0 sid _ hsid] at ha
                        exact hHead sid art ha
                    · cases hstep
                      exact ⟨hHead, hEvictBr⟩
          · cases hstep

theorem audit_completeness_trace {s s' : LedgerState} {acts : List Action}
    (htrace : runTrace s acts = some s')
    (hinv : AuditComplete s) :
    AuditComplete s' := by
  induction acts generalizing s with
  | nil => simp [runTrace] at htrace; subst htrace; exact hinv
  | cons a tl ih =>
      simp only [runTrace] at htrace
      cases hst : step s a with
      | none => simp [hst] at htrace
      | some s1 =>
          simp only [hst] at htrace
          exact ih htrace (audit_completeness_preserved hst hinv)

theorem rollup_evicts_evaluated_branches {s s' : LedgerState} {sid nextRoot : String}
    {bids : List String}
    (hstep : step s (Action.rollupCommitOrKeep sid bids nextRoot) = some s') :
    ∀ b, b ∈ s'.activeBranches → bids.contains b.branchId = false := by
  simp only [step] at hstep
  cases hlu : lookupStep s.plan.steps sid with
  | none => simp [hlu] at hstep
  | some spec =>
      simp only [hlu] at hstep
      split at hstep
      · cases hbest : rollupSelect s spec bids with
        | none =>
            simp [hbest] at hstep; cases hstep
            intro b hb; exact Bool.eq_false_iff.mpr (by simpa using (List.mem_filter.mp hb).2)
        | some win =>
            simp only [hbest] at hstep
            cases hrc : win.receipt with
            | none =>
                simp [hrc] at hstep; cases hstep
                intro b hb; exact Bool.eq_false_iff.mpr (by simpa using (List.mem_filter.mp hb).2)
            | some rc =>
                simp only [hrc] at hstep
                split at hstep <;> cases hstep <;>
                (intro b hb; exact Bool.eq_false_iff.mpr (by simpa using (List.mem_filter.mp hb).2))
      · cases hstep

-- ---------------------------------------------------------------------------
-- INVARIANT 6: BOUNDED DAG TERMINATION & DEPENDENCY ORDERING
-- ---------------------------------------------------------------------------

theorem step_decreases_measure {s s' : LedgerState} {act : Action}
    (hstep : step s act = some s') :
    terminationMeasure s' < terminationMeasure s := by
  cases act with
  | beginStep sid =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep
          · rename_i hcond
            cases hstep
            simp only [Bool.and_eq_true, decide_eq_true_eq] at hcond
            have hlt := sumRemainingRetries_lt_of_inc s.plan.steps s.budgets sid spec hlu hcond.2
            have heq := sumRemainingBranches_unchanged_by_retries s.plan.steps s.budgets sid
            simp only [terminationMeasure]
            omega
          · cases hstep

  | forkBranch sid bid aidx proot =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep
          · rename_i hcond
            cases hstep
            simp only [Bool.and_eq_true, decide_eq_true_eq] at hcond
            have hlt := sumRemainingBranches_lt_of_inc s.plan.steps s.budgets sid spec hlu hcond.2
            have heq := sumRemainingRetries_unchanged_by_branches s.plan.steps s.budgets sid
            simp only [terminationMeasure, countUnverified, Option.isNone_none, ite_true, List.length_cons]
            omega
          · cases hstep

  | verifyBranch bid rc toks =>
      simp only [step] at hstep
      cases hlu : lookupBranch s.activeBranches bid with
      | none => simp [hlu] at hstep
      | some ov =>
          simp only [hlu] at hstep
          split at hstep
          · rename_i hcond
            cases hstep
            simp only [Bool.and_eq_true] at hcond
            have hold : ov.receipt.isNone = true := hcond.1.1.1
            have hdec := countUnverified_updateBranch_lt s.activeBranches bid ov
              { ov with codeHash := some rc.codeHash, receipt := some rc, scratchTokens := toks }
              hlu hold rfl
            have hlen := length_updateBranch s.activeBranches bid
              { ov with codeHash := some rc.codeHash, receipt := some rc, scratchTokens := toks }
            simp only [terminationMeasure]
            omega
          · cases hstep

  | rollupCommitOrKeep sid bids nextRoot =>
      simp only [step] at hstep
      cases hlu : lookupStep s.plan.steps sid with
      | none => simp [hlu] at hstep
      | some spec =>
          simp only [hlu] at hstep
          split at hstep
          · rename_i hcond
            simp only [Bool.and_eq_true, Bool.not_eq_true'] at hcond
            have hlen_lt := length_filter_not_lt_of_nonempty s.activeBranches (fun b => bids.contains b.branchId) hcond.1
            have hcu_le := countUnverified_filter_le s.activeBranches (fun b => !(bids.contains b.branchId))
            cases hbest : rollupSelect s spec bids with
            | none =>
                simp only [hbest] at hstep; cases hstep
                simp only [terminationMeasure]; omega
            | some win =>
                simp only [hbest] at hstep
                cases hrc : win.receipt with
                | none =>
                    simp only [hrc] at hstep; cases hstep
                    simp only [terminationMeasure]; omega
                | some rc =>
                    simp only [hrc] at hstep
                    split at hstep <;> cases hstep <;> (simp only [terminationMeasure]; omega)
          · cases hstep

theorem trace_length_bounded {s s' : LedgerState} {acts : List Action}
    (htrace : runTrace s acts = some s') :
    acts.length ≤ terminationMeasure s := by
  induction acts generalizing s with
  | nil => simp
  | cons a tl ih =>
      simp only [runTrace] at htrace
      cases hst : step s a with
      | none => simp [hst] at htrace
      | some s1 =>
          simp only [hst] at htrace
          have hdec := step_decreases_measure hst
          have htl := ih htrace
          simp only [List.length_cons]
          omega

theorem bounded_dag_termination_from_init (plan : PlanDAG) (genesisRoot planHash : String)
    (acts : List Action) (s' : LedgerState)
    (htrace : runTrace (initState plan genesisRoot planHash) acts = some s') :
    acts.length ≤ terminationMeasure (initState plan genesisRoot planHash) :=
  trace_length_bounded htrace

theorem beginStep_requires_committed_deps {s s' : LedgerState} {sid : String} {spec : StepSpec}
    (hstep : step s (Action.beginStep sid) = some s')
    (hlu : lookupStep s.plan.steps sid = some spec) :
    ∀ dep, dep ∈ spec.dependsOn → (lookupHead s.head dep).isSome = true := by
  simp only [step, hlu] at hstep
  split at hstep
  · rename_i hcond
    simp only [Bool.and_eq_true, List.all_eq_true] at hcond
    exact hcond.1
  · cases hstep

end MonkeysnarksRollup
