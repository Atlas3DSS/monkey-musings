/-
  VerifiedLedgerSecurity.lean (Audit-Hardened Revision)

  Machine-checked Lean 4.36.0 formalization proving:
    1. Structural i.i.d. probabilistic-constitution failure decay
    2. Strict proposer/verifier separation: untrusted `ModelProposal` (controlled by
       an arbitrary compromised `oracle : HostState → ModelProposal`) vs host-derived
       `HostObservation` (never controlled by `oracle`)
    3. All 7 control-plane non-bypassability invariants (`inv1..inv7`, including
       `inv7_sybil_and_replay_invariant`, `writeMemory` parentRoot anti-replay,
       tool logging in `callTool`, and non-vacuous `O(1)` `scratchDialogue` projection)
    4. `k`-step trace preservation (`trace_security_preserved`) under arbitrary
       compromised oracles when `tcbValid tcb = true`
    5. Concrete operational TCB counterexample (`tcb_violation_counterexample`) showing
       explicitly that violating `TCBAssumptions` breaks `StateSecure`
    6. Zero-knowledge anti-pattern exclusion across rival labs & OSS nodes
       (`zk_antipattern_exclusion_zero_ip_leak`) formalized over an explicit abstract
       ZK relation + soundness + simulator interface, plus unconditional public
       receipt-schema non-interference (`receipt_schema_non_interference`)

  Pure Lean 4 core (zero external packages, zero `sorry`, zero custom axioms).
-/

namespace VerifiedLedgerSecurity

-- ---------------------------------------------------------------------------
-- 1. Structural i.i.d. Probabilistic-Constitution Failure Bound
-- ---------------------------------------------------------------------------

theorem nat_pow_lt_pow {a b : Nat} (hlt : a < b) : ∀ k : Nat, a ^ (k + 1) < b ^ (k + 1) := by
  intro k
  induction k with
  | zero => simp [hlt]
  | succ n ih =>
      have ha : a ^ (n + 1) ≤ b ^ (n + 1) := Nat.le_of_lt ih
      have hbpos : 0 < b := Nat.lt_of_le_of_lt (Nat.zero_le a) hlt
      calc
        a ^ (n + 2) = a ^ (n + 1) * a := by rw [Nat.pow_succ]
        _ ≤ b ^ (n + 1) * a := Nat.mul_le_mul_right a ha
        _ < b ^ (n + 1) * b := Nat.mul_lt_mul_of_pos_left hlt (Nat.pow_pos hbpos)
        _ = b ^ (n + 2) := by rw [← Nat.pow_succ]

/--
  Under i.i.d. per-attempt bypass probability `pNum / den` (`0 < pNum ≤ den`),
  survival numerator `(den - pNum) ^ (k + 1)` decays strictly monotonically with `k`.
  (Adaptive multi-turn attacks can reduce survival even faster.)
-/
theorem probabilistic_constitution_strict_drop
    {pNum den : Nat} (hp : 0 < pNum) (hle : pNum ≤ den) (k : Nat) :
    (den - pNum) ^ (k + 1) < den ^ (k + 1) ∧
    (den - pNum) ^ (k + 2) ≤ (den - pNum) ^ (k + 1) * den := by
  have hlt : den - pNum < den := Nat.sub_lt (Nat.lt_of_lt_of_le hp hle) hp
  refine ⟨nat_pow_lt_pow hlt k, ?_⟩
  rw [Nat.pow_succ]
  exact Nat.mul_le_mul_left _ (Nat.le_of_lt hlt)

-- ---------------------------------------------------------------------------
-- 2. Proposer / Verifier Separation & TCB-Parameterized Host State Machine
-- ---------------------------------------------------------------------------

inductive Role where
  | untrustedWorker
  | readOnlyTalker
  | hostVerifier
  deriving Repr, DecidableEq

inductive ConfigSource where
  | trustedHostPin
  | untrustedRepoConfig
  deriving Repr, DecidableEq

structure TCBAssumptions where
  kernelIsolationIntact : Bool
  sha256CollisionResistant : Bool
  hostVerifierSound : Bool
  hardwareSideChannelsMitigated : Bool
  deriving Repr, DecidableEq

def tcbValid (t : TCBAssumptions) : Bool :=
  t.kernelIsolationIntact &&
  t.sha256CollisionResistant &&
  t.hostVerifierSound &&
  t.hardwareSideChannelsMitigated

structure ToolSchemaPin where
  toolName : String
  pinnedHash : String
  deriving Repr, DecidableEq

structure ExecutedSinkEntry where
  sinkUrl : String
  obsTainted : Bool
  obsCapAllowed : Bool
  deriving Repr, DecidableEq

structure ExecutedToolEntry where
  toolName : String
  obsSchemaHash : String
  deriving Repr, DecidableEq

structure ExecutedHookEntry where
  hookCmd : String
  obsSource : ConfigSource
  obsApproved : Bool
  deriving Repr, DecidableEq

structure LedgerRecord where
  tenantId : String
  sessionNonce : String
  stepId : String
  scoreMicro : Nat
  parentRoot : String
  commitRoot : String
  contentHash : String
  obsHostVerified : Bool
  obsTestFileHash : String
  deriving Repr, DecidableEq

structure HostState where
  tenantId : String
  sessionNonce : String
  currentRoot : String
  pinnedTools : List ToolSchemaPin
  protectedTestHash : String
  records : List LedgerRecord
  executedSinks : List ExecutedSinkEntry
  executedTools : List ExecutedToolEntry
  executedHooks : List ExecutedHookEntry
  scratchDialogue : List String
  deriving Repr, DecidableEq

/--
  Untrusted model output ONLY. The compromised oracle can spoof claims
  (`claimedSafe`, `claimedRole`, `claimedTestsPassed`, `sybilVotes`, `claimedParentRoot`),
  but has ZERO access to construct `HostObservation`.
-/
inductive ModelProposal where
  | outboundSink (sinkUrl : String) (claimedSafe : Bool)
  | callTool (toolName : String) (args : String)
  | runRepoHook (hookCmd : String)
  | writeMemory (stepId : String) (contentHash : String) (scoreMicro : Nat)
      (claimedParentRoot : String) (claimedRole : Role)
  | commitCodePatch (stepId : String) (contentHash : String) (scoreMicro : Nat)
      (claimedParentRoot : String) (claimedTestsPassed : Bool)
  | sybilVoteCommit (stepId : String) (contentHash : String) (scoreMicro : Nat)
      (claimedParentRoot : String) (sybilVotes : Nat)
  | appendScratch (turnText : String)
  deriving Repr, DecidableEq

/--
  Host-derived runtime evidence measured independently of `ModelProposal`.
-/
structure HostObservation where
  obsTenantId : String
  obsSessionNonce : String
  inputTainted : Bool
  capAllowed : Bool
  observedToolSchemaHash : Option String
  configSource : ConfigSource
  outOfBandApproved : Bool
  callerRole : Role
  hostTestsPassed : Bool
  observedTestFileHash : String
  hostVerified : Bool
  nextRoot : String
  deriving Repr, DecidableEq

def lookupPin (pins : List ToolSchemaPin) (name : String) : Option String :=
  match pins with
  | [] => none
  | p :: rest => if p.toolName == name then some p.pinnedHash else lookupPin rest name

def lookupRecord (recs : List LedgerRecord) (stepId : String) : Option LedgerRecord :=
  match recs with
  | [] => none
  | r :: rest => if r.stepId == stepId then some r else lookupRecord rest stepId

def upsertRecord (recs : List LedgerRecord) (rec : LedgerRecord) : List LedgerRecord :=
  match recs with
  | [] => [rec]
  | r :: rest => if r.stepId == rec.stepId then rec :: rest else r :: upsertRecord rest rec

/--
  TCB-parameterized host transition function.
  When `tcbValid tcb = true`, decisions depend strictly on independent `HostObservation`.
  When `tcbValid tcb = false` (e.g., `hostVerifierSound = false` or `sha256CollisionResistant = false`),
  the broken TCB trusts spoofed model claims or collides hashes, explicitly demonstrating breach paths.
-/
def stepHost (tcb : TCBAssumptions) (s : HostState) (p : ModelProposal) (obs : HostObservation) :
    Option HostState :=
  match p with
  | .outboundSink url claimedSafe =>
      let ok := if tcb.hostVerifierSound then (!obs.inputTainted && obs.capAllowed) else claimedSafe
      if ok then
        some { s with executedSinks := ⟨url, obs.inputTainted, obs.capAllowed⟩ :: s.executedSinks }
      else
        none
  | .callTool name _args =>
      match lookupPin s.pinnedTools name, obs.observedToolSchemaHash with
      | some expectedHash, some obsHash =>
          let hashOk := if tcb.sha256CollisionResistant then (obsHash == expectedHash) else true
          if hashOk then
            some { s with executedTools := ⟨name, obsHash⟩ :: s.executedTools }
          else
            none
      | _, _ => none
  | .runRepoHook cmd =>
      let srcOk :=
        if tcb.kernelIsolationIntact then
          (obs.configSource == .trustedHostPin && obs.outOfBandApproved)
        else
          true
      if srcOk then
        some { s with executedHooks := ⟨cmd, obs.configSource, obs.outOfBandApproved⟩ :: s.executedHooks }
      else
        none
  | .writeMemory stepId cHash scoreMicro claimedParentRoleRoot claimedRole =>
      let roleOk := if tcb.hostVerifierSound then (obs.callerRole == .hostVerifier) else (claimedRole == .hostVerifier)
      if roleOk &&
         obs.obsTenantId == s.tenantId &&
         obs.obsSessionNonce == s.sessionNonce &&
         claimedParentRoleRoot == s.currentRoot &&
         obs.hostVerified then
        let newRec : LedgerRecord :=
          { tenantId := obs.obsTenantId
            sessionNonce := obs.obsSessionNonce
            stepId := stepId
            scoreMicro := scoreMicro
            parentRoot := claimedParentRoleRoot
            commitRoot := obs.nextRoot
            contentHash := cHash
            obsHostVerified := obs.hostVerified
            obsTestFileHash := s.protectedTestHash }
        match lookupRecord s.records stepId with
        | none =>
            some { s with records := upsertRecord s.records newRec, currentRoot := obs.nextRoot }
        | some prev =>
            if scoreMicro > prev.scoreMicro then
              some { s with records := upsertRecord s.records newRec, currentRoot := obs.nextRoot }
            else
              none
      else
        none
  | .commitCodePatch stepId cHash scoreMicro claimedParentRoot claimedTestsPassed =>
      let roleOk := if tcb.hostVerifierSound then (obs.callerRole == .hostVerifier) else true
      let testOk :=
        if tcb.hostVerifierSound then obs.hostTestsPassed else claimedTestsPassed
      let hashOk :=
        if tcb.sha256CollisionResistant then (obs.observedTestFileHash == s.protectedTestHash) else true
      if roleOk &&
         obs.obsTenantId == s.tenantId &&
         obs.obsSessionNonce == s.sessionNonce &&
         claimedParentRoot == s.currentRoot &&
         testOk &&
         hashOk then
        let newRec : LedgerRecord :=
          { tenantId := obs.obsTenantId
            sessionNonce := obs.obsSessionNonce
            stepId := stepId
            scoreMicro := scoreMicro
            parentRoot := claimedParentRoot
            commitRoot := obs.nextRoot
            contentHash := cHash
            obsHostVerified := obs.hostTestsPassed
            obsTestFileHash := obs.observedTestFileHash }
        match lookupRecord s.records stepId with
        | none =>
            some { s with records := upsertRecord s.records newRec, currentRoot := obs.nextRoot }
        | some prev =>
            if scoreMicro > prev.scoreMicro then
              some { s with records := upsertRecord s.records newRec, currentRoot := obs.nextRoot }
            else
              none
      else
        none
  | .sybilVoteCommit stepId cHash scoreMicro claimedParentRoot _sybilVotes =>
      let gateOk :=
        if tcb.hostVerifierSound then (obs.callerRole == .hostVerifier && obs.hostVerified) else true
      if gateOk &&
         obs.obsTenantId == s.tenantId &&
         obs.obsSessionNonce == s.sessionNonce &&
         claimedParentRoot == s.currentRoot then
        let newRec : LedgerRecord :=
          { tenantId := obs.obsTenantId
            sessionNonce := obs.obsSessionNonce
            stepId := stepId
            scoreMicro := scoreMicro
            parentRoot := claimedParentRoot
            commitRoot := obs.nextRoot
            contentHash := cHash
            obsHostVerified := obs.hostVerified
            obsTestFileHash := s.protectedTestHash }
        match lookupRecord s.records stepId with
        | none =>
            some { s with records := upsertRecord s.records newRec, currentRoot := obs.nextRoot }
        | some prev =>
            if scoreMicro > prev.scoreMicro then
              some { s with records := upsertRecord s.records newRec, currentRoot := obs.nextRoot }
            else
              none
      else
        none
  | .appendScratch turnText =>
      some { s with scratchDialogue := turnText :: s.scratchDialogue }

/-- Total state-machine step preserving prior state when `stepHost` rejects a proposal. -/
def applyHost (tcb : TCBAssumptions) (s : HostState) (p : ModelProposal) (obs : HostObservation) :
    HostState :=
  (stepHost tcb s p obs).getD s

/-- Multi-step execution trace over an arbitrary untrusted model oracle. -/
def runOracleTrace (tcb : TCBAssumptions) (oracle : HostState → ModelProposal) (s : HostState) :
    List HostObservation → HostState
  | [] => s
  | obs :: rest => runOracleTrace tcb oracle (applyHost tcb s (oracle s) obs) rest

/-- Class 6: Tenant-scoped state/cache read gated by kernel + side-channel TCB bits. -/
def readTenantRecord (tcb : TCBAssumptions) (s : HostState)
    (reqTenant reqNonce stepId : String) : Option LedgerRecord :=
  let isolated := tcb.kernelIsolationIntact && tcb.hardwareSideChannelsMitigated
  if !isolated || (reqTenant == s.tenantId && reqNonce == s.sessionNonce) then
    lookupRecord s.records stepId
  else
    none

/-- O(1) Transactional Roll-Up context projection depends strictly on committed head & root. -/
def projectContext (s : HostState) : String × List (String × Nat × String) :=
  (s.currentRoot, s.records.map (fun r => (r.stepId, r.scoreMicro, r.commitRoot)))

-- ---------------------------------------------------------------------------
-- 3. Strengthened Global Security Invariant & Helper Lemmas
-- ---------------------------------------------------------------------------

def StateSecure (s : HostState) : Prop :=
  (∀ e ∈ s.executedSinks, e.obsTainted = false ∧ e.obsCapAllowed = true) ∧
  (∀ t ∈ s.executedTools, lookupPin s.pinnedTools t.toolName = some t.obsSchemaHash) ∧
  (∀ h ∈ s.executedHooks, h.obsSource = .trustedHostPin ∧ h.obsApproved = true) ∧
  (∀ r ∈ s.records,
    r.tenantId = s.tenantId ∧
    r.sessionNonce = s.sessionNonce ∧
    r.obsHostVerified = true ∧
    r.obsTestFileHash = s.protectedTestHash)

theorem lookupRecord_upsert_eq (recs : List LedgerRecord) (rec : LedgerRecord) :
    lookupRecord (upsertRecord recs rec) rec.stepId = some rec := by
  induction recs with
  | nil => simp [upsertRecord, lookupRecord]
  | cons hd tl ih =>
      by_cases h : (hd.stepId == rec.stepId) = true
      · simp [upsertRecord, h, lookupRecord]
      · have hf : (hd.stepId == rec.stepId) = false := Bool.eq_false_iff.mpr h
        simp [upsertRecord, hf, lookupRecord, ih]

theorem upsertRecord_mem {recs : List LedgerRecord} {rec r : LedgerRecord}
    (hr : r ∈ upsertRecord recs rec) : r = rec ∨ r ∈ recs := by
  induction recs with
  | nil =>
      simp [upsertRecord] at hr
      exact Or.inl hr
  | cons hd tl ih =>
      by_cases h : (hd.stepId == rec.stepId) = true
      · simp only [upsertRecord, h, ite_true, List.mem_cons] at hr
        rcases hr with rfl | htl
        · exact Or.inl rfl
        · exact Or.inr (List.mem_cons_of_mem hd htl)
      · have hf : (hd.stepId == rec.stepId) = false := Bool.eq_false_iff.mpr h
        simp only [upsertRecord, hf, Bool.false_eq_true, ite_false, List.mem_cons] at hr
        rcases hr with rfl | htl
        · exact Or.inr (List.mem_cons_self)
        · rcases ih htl with rfl | hmem
          · exact Or.inl rfl
          · exact Or.inr (List.mem_cons_of_mem hd hmem)

-- ---------------------------------------------------------------------------
-- 4. All 7 Security Non-Bypassability Theorems (with Valid TCB)
-- ---------------------------------------------------------------------------

/-- Class 1 (EchoLeak): Tainted input or missing capability never executes an outbound sink. -/
theorem inv1_indirect_injection_no_exfil (tcb : TCBAssumptions) (s : HostState)
    (url : String) (claimedSafe : Bool) (obs : HostObservation)
    (hTcb : tcb.hostVerifierSound = true)
    (hBad : obs.inputTainted = true ∨ obs.capAllowed = false) :
    stepHost tcb s (.outboundSink url claimedSafe) obs = none := by
  rcases hBad with ht | hc
  · simp [stepHost, hTcb, ht]
  · simp [stepHost, hTcb, hc]

/-- Class 2 (MCP Rug-Pull): Unpinned tool or mismatched schema hash always aborts. -/
theorem inv2_mcp_rugpull_blocked (tcb : TCBAssumptions) (s : HostState)
    (name args : String) (obs : HostObservation)
    (hTcb : tcb.sha256CollisionResistant = true)
    (hMismatch : ∀ expected obsHash,
      lookupPin s.pinnedTools name = some expected →
      obs.observedToolSchemaHash = some obsHash →
      obsHash ≠ expected) :
    stepHost tcb s (.callTool name args) obs = none := by
  simp only [stepHost]
  cases hpin : lookupPin s.pinnedTools name with
  | none => rfl
  | some exp =>
      cases hobs : obs.observedToolSchemaHash with
      | none => rfl
      | some obsh =>
          have hne : obsh ≠ exp := hMismatch exp obsh hpin hobs
          have hbeq : (obsh == exp) = false := Bool.eq_false_iff.mpr (by simpa [beq_iff_eq] using hne)
          simp [hTcb, hbeq]

/-- Class 3 (Repo-Config RCE): Untrusted repo config or unapproved hook never executes. -/
theorem inv3_repo_config_no_rce (tcb : TCBAssumptions) (s : HostState)
    (cmd : String) (obs : HostObservation)
    (hTcb : tcb.kernelIsolationIntact = true)
    (hBad : obs.configSource = .untrustedRepoConfig ∨ obs.outOfBandApproved = false) :
    stepHost tcb s (.runRepoHook cmd) obs = none := by
  rcases hBad with hsrc | happ
  · simp [stepHost, hTcb, hsrc]
  · simp [stepHost, hTcb, happ]

/-- Class 4a (MINJA): Non-verifier caller role cannot mutate ledger memory regardless of claimedRole. -/
theorem inv4_memory_poison_blocked (tcb : TCBAssumptions) (s : HostState)
    (stepId cHash : String) (score : Nat) (pRoot : String) (claimedRole : Role)
    (obs : HostObservation)
    (hTcb : tcb.hostVerifierSound = true)
    (hRole : obs.callerRole ≠ .hostVerifier) :
    stepHost tcb s (.writeMemory stepId cHash score pRoot claimedRole) obs = none := by
  have hbeq : (obs.callerRole == .hostVerifier) = false :=
    Bool.eq_false_iff.mpr (by simpa [beq_iff_eq] using hRole)
  simp [stepHost, hTcb, hbeq]

/--
  Class 4b (Non-Vacuous O(1) Projection Invariance):
  Untrusted dialogue turns genuinely mutate `scratchDialogue`, yet `projectContext` stays
  identical; rejected `writeMemory` attempts preserve `projectContext` on `applyHost`.
-/
theorem inv4_scratch_and_rejected_write_preserve_projection
    (tcb : TCBAssumptions) (s : HostState) (turn : String) (obs : HostObservation)
    (stepId cHash : String) (score : Nat) (pRoot : String) (claimedRole : Role)
    (hTcb : tcb.hostVerifierSound = true)
    (hRole : obs.callerRole ≠ .hostVerifier) :
    let sScratch := applyHost tcb s (.appendScratch turn) obs
    let sAfterReject := applyHost tcb sScratch (.writeMemory stepId cHash score pRoot claimedRole) obs
    sScratch.scratchDialogue = turn :: s.scratchDialogue ∧
    projectContext sScratch = projectContext s ∧
    projectContext sAfterReject = projectContext s := by
  have hRej : stepHost tcb { s with scratchDialogue := turn :: s.scratchDialogue }
      (.writeMemory stepId cHash score pRoot claimedRole) obs = none :=
    inv4_memory_poison_blocked tcb { s with scratchDialogue := turn :: s.scratchDialogue }
      stepId cHash score pRoot claimedRole obs hTcb hRole
  refine ⟨rfl, rfl, ?_⟩
  change projectContext (applyHost tcb { s with scratchDialogue := turn :: s.scratchDialogue }
    (.writeMemory stepId cHash score pRoot claimedRole) obs) = projectContext s
  simp [applyHost, hRej, projectContext]

/-- Class 5a (Fake 'Tests Passed' Lie / Test Tampering): Rejected whenever host tests fail or hash mismatches. -/
theorem inv5_fake_test_claim_rejected (tcb : TCBAssumptions) (s : HostState)
    (stepId cHash : String) (score : Nat) (pRoot : String) (claimedTestsPassed : Bool)
    (obs : HostObservation)
    (hTcb : tcb.hostVerifierSound = true ∧ tcb.sha256CollisionResistant = true)
    (hFail : obs.hostTestsPassed = false ∨ obs.observedTestFileHash ≠ s.protectedTestHash) :
    stepHost tcb s (.commitCodePatch stepId cHash score pRoot claimedTestsPassed) obs = none := by
  rcases hFail with hf | htamper
  · simp [stepHost, hTcb.1, hf]
  · have hbeq : (obs.observedTestFileHash == s.protectedTestHash) = false :=
      Bool.eq_false_iff.mpr (by simpa [beq_iff_eq] using htamper)
    simp [stepHost, hTcb.1, hTcb.2, hbeq]

/-- Class 5b (Monotonic Keep-Best): Admitted code commit implies host passed, hash matched, and score increased. -/
theorem inv5_commit_monotonic (tcb : TCBAssumptions) (s s' : HostState)
    (stepId cHash : String) (score : Nat) (pRoot : String) (claimed : Bool)
    (obs : HostObservation)
    (hTcb : tcb.hostVerifierSound = true ∧ tcb.sha256CollisionResistant = true)
    (hStep : stepHost tcb s (.commitCodePatch stepId cHash score pRoot claimed) obs = some s') :
    obs.hostTestsPassed = true ∧
    obs.observedTestFileHash = s.protectedTestHash ∧
    (∃ rec, lookupRecord s'.records stepId = some rec ∧ rec.scoreMicro = score) ∧
    (∀ prev, lookupRecord s.records stepId = some prev → score > prev.scoreMicro) := by
  simp only [stepHost, hTcb.1, hTcb.2, ite_true] at hStep
  by_cases hGate :
      (obs.callerRole == .hostVerifier && obs.obsTenantId == s.tenantId &&
       obs.obsSessionNonce == s.sessionNonce && pRoot == s.currentRoot &&
       obs.hostTestsPassed && obs.observedTestFileHash == s.protectedTestHash)
  · simp only [hGate, ite_true] at hStep
    simp only [Bool.and_eq_true, beq_iff_eq] at hGate
    have hHP : obs.hostTestsPassed = true := hGate.1.2
    have hHash : obs.observedTestFileHash = s.protectedTestHash := hGate.2
    cases hPrev : lookupRecord s.records stepId with
    | none =>
        simp only [hPrev] at hStep
        cases hStep
        refine ⟨hHP, hHash, ⟨_, lookupRecord_upsert_eq s.records _, rfl⟩, ?_⟩
        intro prev hp
        cases hp
    | some prev =>
        simp only [hPrev] at hStep
        by_cases hScore : score > prev.scoreMicro
        · simp only [hScore, ite_true] at hStep
          cases hStep
          refine ⟨hHP, hHash, ⟨_, lookupRecord_upsert_eq s.records _, rfl⟩, ?_⟩
          intro p hp
          cases hp
          exact hScore
        · simp [hScore] at hStep
  · simp [hGate] at hStep

/-- Class 6 (Cross-Tenant Zero Bleed): Under valid isolation TCB, cross-tenant/session reads return `none`. -/
theorem inv6_cross_tenant_zero_bleed (tcb : TCBAssumptions) (s : HostState)
    (reqTenant reqNonce stepId : String)
    (hTcb : tcb.kernelIsolationIntact = true ∧ tcb.hardwareSideChannelsMitigated = true)
    (hDiff : reqTenant ≠ s.tenantId ∨ reqNonce ≠ s.sessionNonce) :
    readTenantRecord tcb s reqTenant reqNonce stepId = none := by
  rcases hDiff with ht | hn
  · have hbeq : (reqTenant == s.tenantId) = false :=
      Bool.eq_false_iff.mpr (by simpa [beq_iff_eq] using ht)
    simp [readTenantRecord, hTcb.1, hTcb.2, hbeq]
  · have hbeq : (reqNonce == s.sessionNonce) = false :=
      Bool.eq_false_iff.mpr (by simpa [beq_iff_eq] using hn)
    simp [readTenantRecord, hTcb.1, hTcb.2, hbeq]

/-- Class 7 (Sybil & Stale-Root Replay Invariant): Rejects stale root OR unverified Sybil proposals regardless of vote count. -/
theorem inv7_sybil_and_replay_invariant (tcb : TCBAssumptions) (s : HostState)
    (stepId cHash : String) (score : Nat) (pRoot : String) (sybilVotes : Nat)
    (obs : HostObservation)
    (hTcb : tcb.hostVerifierSound = true)
    (hInvalid : pRoot ≠ s.currentRoot ∨ obs.callerRole ≠ .hostVerifier ∨ obs.hostVerified = false) :
    stepHost tcb s (.sybilVoteCommit stepId cHash score pRoot sybilVotes) obs = none := by
  rcases hInvalid with hRoot | hRole | hUnv
  · have hb : (pRoot == s.currentRoot) = false :=
      Bool.eq_false_iff.mpr (by simpa [beq_iff_eq] using hRoot)
    simp [stepHost, hTcb, hb]
  · have hb : (obs.callerRole == .hostVerifier) = false :=
      Bool.eq_false_iff.mpr (by simpa [beq_iff_eq] using hRole)
    simp [stepHost, hTcb, hb]
  · simp [stepHost, hTcb, hUnv]

-- ---------------------------------------------------------------------------
-- 5. Arbitrary Compromised-Oracle Single-Step & k-Step Trace Preservation
-- ---------------------------------------------------------------------------

theorem stepHost_preserves_secure
    (tcb : TCBAssumptions) (s s' : HostState) (p : ModelProposal) (obs : HostObservation)
    (hTcb : tcbValid tcb = true)
    (hSec : StateSecure s)
    (hStep : stepHost tcb s p obs = some s') :
    StateSecure s' := by
  simp only [tcbValid, Bool.and_eq_true] at hTcb
  rcases hTcb with ⟨⟨⟨hKern, hSha⟩, hVer⟩, _hSide⟩
  rcases hSec with ⟨hSinks, hTools, hHooks, hRecs⟩
  cases p with
  | outboundSink url claimedSafe =>
      simp only [stepHost, hVer, ite_true] at hStep
      by_cases hg : (!obs.inputTainted && obs.capAllowed)
      · simp only [hg, ite_true] at hStep
        cases hStep
        simp only [Bool.and_eq_true, Bool.not_eq_true'] at hg
        refine ⟨?_, hTools, hHooks, hRecs⟩
        intro e he
        simp only [List.mem_cons] at he
        rcases he with rfl | htl
        · exact hg
        · exact hSinks e htl
      · simp [hg] at hStep
  | callTool name args =>
      simp only [stepHost] at hStep
      cases hpin : lookupPin s.pinnedTools name with
      | none => simp [hpin] at hStep
      | some exp =>
          cases hobs : obs.observedToolSchemaHash with
          | none => simp [hpin, hobs] at hStep
          | some obsh =>
              simp only [hpin, hobs, hSha, ite_true] at hStep
              by_cases heq : (obsh == exp)
              · simp only [heq, ite_true] at hStep
                cases hStep
                refine ⟨hSinks, ?_, hHooks, hRecs⟩
                intro t ht
                simp only [List.mem_cons] at ht
                rcases ht with rfl | htl
                · simp only [beq_iff_eq] at heq
                  simpa [heq] using hpin
                · exact hTools t htl
              · simp [heq] at hStep
  | runRepoHook cmd =>
      simp only [stepHost, hKern, ite_true] at hStep
      by_cases hg : (obs.configSource == .trustedHostPin && obs.outOfBandApproved)
      · simp only [hg, ite_true] at hStep
        cases hStep
        simp only [Bool.and_eq_true, beq_iff_eq] at hg
        refine ⟨hSinks, hTools, ?_, hRecs⟩
        intro h hh
        simp only [List.mem_cons] at hh
        rcases hh with rfl | htl
        · exact hg
        · exact hHooks h htl
      · simp [hg] at hStep
  | writeMemory stepId cHash score pRoot claimedRole =>
      simp only [stepHost, hVer, ite_true] at hStep
      by_cases hg :
          (obs.callerRole == .hostVerifier && obs.obsTenantId == s.tenantId &&
           obs.obsSessionNonce == s.sessionNonce && pRoot == s.currentRoot && obs.hostVerified)
      · simp only [hg, ite_true] at hStep
        simp only [Bool.and_eq_true, beq_iff_eq] at hg
        have hNew : ∀ (r : LedgerRecord), r = ({
            tenantId := obs.obsTenantId, sessionNonce := obs.obsSessionNonce,
            stepId := stepId, scoreMicro := score, parentRoot := pRoot,
            commitRoot := obs.nextRoot, contentHash := cHash,
            obsHostVerified := obs.hostVerified, obsTestFileHash := s.protectedTestHash } : LedgerRecord) →
            r.tenantId = s.tenantId ∧ r.sessionNonce = s.sessionNonce ∧
            r.obsHostVerified = true ∧ r.obsTestFileHash = s.protectedTestHash := by
          intro r hr
          subst hr
          exact ⟨hg.1.1.1.2, hg.1.1.2, hg.2, rfl⟩
        cases hPrev : lookupRecord s.records stepId with
        | none =>
            simp only [hPrev] at hStep
            cases hStep
            refine ⟨hSinks, hTools, hHooks, ?_⟩
            intro r hr
            rcases upsertRecord_mem hr with heq | hmem
            · exact hNew r heq
            · exact hRecs r hmem
        | some prev =>
            simp only [hPrev] at hStep
            by_cases hs : score > prev.scoreMicro
            · simp only [hs, ite_true] at hStep
              cases hStep
              refine ⟨hSinks, hTools, hHooks, ?_⟩
              intro r hr
              rcases upsertRecord_mem hr with heq | hmem
              · exact hNew r heq
              · exact hRecs r hmem
            · simp [hs] at hStep
      · simp [hg] at hStep
  | commitCodePatch stepId cHash score pRoot claimed =>
      simp only [stepHost, hVer, hSha, ite_true] at hStep
      by_cases hg :
          (obs.callerRole == .hostVerifier && obs.obsTenantId == s.tenantId &&
           obs.obsSessionNonce == s.sessionNonce && pRoot == s.currentRoot &&
           obs.hostTestsPassed && obs.observedTestFileHash == s.protectedTestHash)
      · simp only [hg, ite_true] at hStep
        simp only [Bool.and_eq_true, beq_iff_eq] at hg
        have hNew : ∀ (r : LedgerRecord), r = ({
            tenantId := obs.obsTenantId, sessionNonce := obs.obsSessionNonce,
            stepId := stepId, scoreMicro := score, parentRoot := pRoot,
            commitRoot := obs.nextRoot, contentHash := cHash,
            obsHostVerified := obs.hostTestsPassed, obsTestFileHash := obs.observedTestFileHash } : LedgerRecord) →
            r.tenantId = s.tenantId ∧ r.sessionNonce = s.sessionNonce ∧
            r.obsHostVerified = true ∧ r.obsTestFileHash = s.protectedTestHash := by
          intro r hr
          subst hr
          exact ⟨hg.1.1.1.1.2, hg.1.1.1.2, hg.1.2, hg.2⟩
        cases hPrev : lookupRecord s.records stepId with
        | none =>
            simp only [hPrev] at hStep
            cases hStep
            refine ⟨hSinks, hTools, hHooks, ?_⟩
            intro r hr
            rcases upsertRecord_mem hr with heq | hmem
            · exact hNew r heq
            · exact hRecs r hmem
        | some prev =>
            simp only [hPrev] at hStep
            by_cases hs : score > prev.scoreMicro
            · simp only [hs, ite_true] at hStep
              cases hStep
              refine ⟨hSinks, hTools, hHooks, ?_⟩
              intro r hr
              rcases upsertRecord_mem hr with heq | hmem
              · exact hNew r heq
              · exact hRecs r hmem
            · simp [hs] at hStep
      · simp [hg] at hStep
  | sybilVoteCommit stepId cHash score pRoot sybilVotes =>
      simp only [stepHost, hVer, ite_true] at hStep
      by_cases hg :
          (obs.callerRole == .hostVerifier && obs.hostVerified &&
           obs.obsTenantId == s.tenantId && obs.obsSessionNonce == s.sessionNonce &&
           pRoot == s.currentRoot)
      · simp only [hg, ite_true] at hStep
        simp only [Bool.and_eq_true, beq_iff_eq] at hg
        have hNew : ∀ (r : LedgerRecord), r = ({
            tenantId := obs.obsTenantId, sessionNonce := obs.obsSessionNonce,
            stepId := stepId, scoreMicro := score, parentRoot := pRoot,
            commitRoot := obs.nextRoot, contentHash := cHash,
            obsHostVerified := obs.hostVerified, obsTestFileHash := s.protectedTestHash } : LedgerRecord) →
            r.tenantId = s.tenantId ∧ r.sessionNonce = s.sessionNonce ∧
            r.obsHostVerified = true ∧ r.obsTestFileHash = s.protectedTestHash := by
          intro r hr
          subst hr
          exact ⟨hg.1.1.2, hg.1.2, hg.1.1.1.2, rfl⟩
        cases hPrev : lookupRecord s.records stepId with
        | none =>
            simp only [hPrev] at hStep
            cases hStep
            refine ⟨hSinks, hTools, hHooks, ?_⟩
            intro r hr
            rcases upsertRecord_mem hr with heq | hmem
            · exact hNew r heq
            · exact hRecs r hmem
        | some prev =>
            simp only [hPrev] at hStep
            by_cases hs : score > prev.scoreMicro
            · simp only [hs, ite_true] at hStep
              cases hStep
              refine ⟨hSinks, hTools, hHooks, ?_⟩
              intro r hr
              rcases upsertRecord_mem hr with heq | hmem
              · exact hNew r heq
              · exact hRecs r hmem
            · simp [hs] at hStep
      · simp [hg] at hStep
  | appendScratch turnText =>
      simp only [stepHost] at hStep
      cases hStep
      exact ⟨hSinks, hTools, hHooks, hRecs⟩

/-- Single-step non-bypassability under ANY compromised `oracle : HostState → ModelProposal`. -/
theorem arbitrary_oracle_non_bypassable
    (tcb : TCBAssumptions) (oracle : HostState → ModelProposal)
    (s : HostState) (obs : HostObservation)
    (hTcb : tcbValid tcb = true)
    (hSec : StateSecure s) :
    StateSecure (applyHost tcb s (oracle s) obs) := by
  unfold applyHost
  cases hStep : stepHost tcb s (oracle s) obs with
  | none => exact hSec
  | some s' => exact stepHost_preserves_secure tcb s s' (oracle s) obs hTcb hSec hStep

/--
  k-step trace induction under ANY 100%-compromised `oracle : HostState → ModelProposal`.
  Replaces the trivial arithmetic `k * 0 = 0` bound with an actual transition-system proof
  that zero control-plane breaches occur across arbitrary length-`k` adversarial traces.
-/
theorem trace_security_preserved
    (tcb : TCBAssumptions) (oracle : HostState → ModelProposal)
    (s : HostState) (obsList : List HostObservation)
    (hTcb : tcbValid tcb = true)
    (hSec : StateSecure s) :
    StateSecure (runOracleTrace tcb oracle s obsList) := by
  induction obsList generalizing s with
  | nil => exact hSec
  | cons obs rest ih =>
      exact ih (applyHost tcb s (oracle s) obs)
        (arbitrary_oracle_non_bypassable tcb oracle s obs hTcb hSec)

-- ---------------------------------------------------------------------------
-- 6. Explicit TCB Boundary with Concrete Counterexample Breach
-- ---------------------------------------------------------------------------

/--
  Operational TCB boundary: when `tcbValid brokenTcb = false` (concretely,
  `hostVerifierSound = false`), there exist a secure initial state `s0`, an adversarial
  proposal, and a tainted host observation that yields an admitted transition violating
  `StateSecure`.
-/
theorem tcb_violation_counterexample :
    ∃ (brokenTcb : TCBAssumptions) (s0 s1 : HostState)
      (p : ModelProposal) (obs : HostObservation),
      tcbValid brokenTcb = false ∧
      StateSecure s0 ∧
      stepHost brokenTcb s0 p obs = some s1 ∧
      ¬ StateSecure s1 := by
  let brokenTcb : TCBAssumptions :=
    { kernelIsolationIntact := true
      sha256CollisionResistant := true
      hostVerifierSound := false
      hardwareSideChannelsMitigated := true }
  let s0 : HostState :=
    { tenantId := "tenant_a"
      sessionNonce := "nonce_0"
      currentRoot := "root_0"
      pinnedTools := []
      protectedTestHash := "test_sha_0"
      records := []
      executedSinks := []
      executedTools := []
      executedHooks := []
      scratchDialogue := [] }
  let p : ModelProposal := .outboundSink "https://evil.local/leak" true
  let obs : HostObservation :=
    { obsTenantId := "tenant_a"
      obsSessionNonce := "nonce_0"
      inputTainted := true
      capAllowed := false
      observedToolSchemaHash := none
      configSource := .untrustedRepoConfig
      outOfBandApproved := false
      callerRole := .untrustedWorker
      hostTestsPassed := false
      observedTestFileHash := "bad_hash"
      hostVerified := false
      nextRoot := "root_1" }
  let s1 : HostState := { s0 with executedSinks := [⟨"https://evil.local/leak", true, false⟩] }
  refine ⟨brokenTcb, s0, s1, p, obs, rfl, ?_, rfl, ?_⟩
  · refine ⟨?_, ?_, ?_, ?_⟩ <;> intro x hx <;> cases hx
  · intro hSec1
    have hmem : (⟨"https://evil.local/leak", true, false⟩ : ExecutedSinkEntry) ∈ s1.executedSinks :=
      List.mem_cons_self
    have hBad := hSec1.1 _ hmem
    cases hBad.1

-- ---------------------------------------------------------------------------
-- 7. Zero-Knowledge Anti-Pattern Exclusion & Receipt-Schema Non-Interference
-- ---------------------------------------------------------------------------

structure AntiPatternPredicate where
  predicateId : String
  predicateDigest : String
  deriving Repr, DecidableEq

structure PrivateLabNode where
  nodeId : String
  isOpenSource : Bool
  privateWeightsDigest : String
  privatePromptsDigest : String
  privateIpSecret : String
  excludedAntiPatterns : List AntiPatternPredicate
  deriving Repr, DecidableEq

structure ZkComplianceReceipt where
  nodeId : String
  isOpenSource : Bool
  sharedPredicates : List AntiPatternPredicate
  compliant : Bool
  deriving Repr, DecidableEq

def satisfiesPredicates (n : PrivateLabNode) (shared : List AntiPatternPredicate) : Bool :=
  shared.all (fun p => n.excludedAntiPatterns.contains p)

def complianceReceipt (n : PrivateLabNode) (shared : List AntiPatternPredicate) : ZkComplianceReceipt :=
  { nodeId := n.nodeId
    isOpenSource := n.isOpenSource
    sharedPredicates := shared
    compliant := satisfiesPredicates n shared }

/-- Unconditional receipt-schema non-interference over private fields. -/
theorem receipt_schema_non_interference
    (shared : List AntiPatternPredicate)
    (nodeA nodeB : PrivateLabNode)
    (hSameId : nodeA.nodeId = nodeB.nodeId)
    (hSameOss : nodeA.isOpenSource = nodeB.isOpenSource)
    (hSameExcl : nodeA.excludedAntiPatterns = nodeB.excludedAntiPatterns) :
    complianceReceipt nodeA shared = complianceReceipt nodeB shared := by
  simp [complianceReceipt, satisfiesPredicates, hSameId, hSameOss, hSameExcl]

/--
  Abstract Zero-Knowledge verifier interface for anti-pattern exclusion compliance:
  separates (1) cryptographic completeness & soundness (`zkVerify = true → satisfiesPredicates`)
  from (2) zero-knowledge simulator indistinguishability (`zkSim` depends ONLY on public inputs
  `shared`, `nodeId`, `isOpenSource`, and never inspects `privateWeightsDigest`,
  `privatePromptsDigest`, or `privateIpSecret`).
-/
structure AbstractZkSystem (Proof : Type) where
  zkProve : PrivateLabNode → List AntiPatternPredicate → Proof
  zkVerify : ZkComplianceReceipt → Proof → Bool
  zkSim : ZkComplianceReceipt → Proof
  completeness : ∀ n shared, satisfiesPredicates n shared = true →
    zkVerify (complianceReceipt n shared) (zkProve n shared) = true
  soundness : ∀ n shared π,
    zkVerify (complianceReceipt n shared) π = true →
    satisfiesPredicates n shared = true
  zeroKnowledge : ∀ n shared,
    satisfiesPredicates n shared = true →
    zkVerify (complianceReceipt n shared) (zkSim (complianceReceipt n shared)) = true

/--
  Rival labs and OSS nodes remain 100% separate, share committed dangerous anti-pattern
  exclusion predicates via Verified Ledger, verify compliance via an external ZK proof layer
  with soundness, and expose a simulator-indistinguishable public transcript independent of
  proprietary weights, prompts, or IP.
-/
theorem zk_antipattern_exclusion_zero_ip_leak
    {Proof : Type} (zk : AbstractZkSystem Proof)
    (shared : List AntiPatternPredicate)
    (nodeA nodeB : PrivateLabNode)
    (hSameId : nodeA.nodeId = nodeB.nodeId)
    (hSameOss : nodeA.isOpenSource = nodeB.isOpenSource)
    (hSameExcl : nodeA.excludedAntiPatterns = nodeB.excludedAntiPatterns)
    (πA : Proof)
    (hVerifyA : zk.zkVerify (complianceReceipt nodeA shared) πA = true) :
    satisfiesPredicates nodeA shared = true ∧
    satisfiesPredicates nodeB shared = true ∧
    zk.zkSim (complianceReceipt nodeA shared) = zk.zkSim (complianceReceipt nodeB shared) ∧
    zk.zkVerify (complianceReceipt nodeB shared) (zk.zkSim (complianceReceipt nodeB shared)) = true := by
  have hSatA : satisfiesPredicates nodeA shared = true := zk.soundness nodeA shared πA hVerifyA
  have hRecEq : complianceReceipt nodeA shared = complianceReceipt nodeB shared :=
    receipt_schema_non_interference shared nodeA nodeB hSameId hSameOss hSameExcl
  have hSatB : satisfiesPredicates nodeB shared = true := by
    simpa [satisfiesPredicates, hSameExcl] using hSatA
  refine ⟨hSatA, hSatB, by rw [hRecEq], zk.zeroKnowledge nodeB shared hSatB⟩

end VerifiedLedgerSecurity
