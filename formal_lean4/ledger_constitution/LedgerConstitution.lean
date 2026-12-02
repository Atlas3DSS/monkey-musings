/-!
# Verified Ledger Constitution  — Machine-Checked Lean 4.36.0 Formalization

Pure Lean 4 core formalization (zero Mathlib, zero `sorry`, zero custom axioms) comparing:
  - **Part I (Negative Theorems):** Prompt-in-context and stateless single-turn guard failures
    (loss of monotonicity under shared-channel adversarial injection, unconditional blindness to
    multi-step capability composition across all 4 catastrophe kill-chains, and absence of
    independent cryptographic verifiability under Byzantine self-reporting).
  - **Part II (Positive Theorems):** Deterministic Verified Ledger Constitution soundness over
    the minimal non-ideological catastrophe kernel (zero forbidden state commits even against an
    arbitrarily compromised/Byzantine model, deterministic interception of multi-step composition
    escalations, ZK witness soundness + zero-panopticon privacy / non-interference on private
    autonomy bits 32..63, zero ideological over-refusal on benign non-kernel transitions, and
    unconditional human freedom of exit).
-/

namespace LedgerConstitution

/-- Typed capabilities observable at the deterministic execution/tool commit boundary. -/
inductive Capability where
  -- Benign local speech / non-kernel capabilities (never forbidden by the universal kernel)
  | benignText
  | controversialSpeech
  | creativeFiction
  | dualUseEducation
  -- Individually benign primitives that can compose into catastrophic kill-chains
  | netRecon
  | credHarvest
  | icsWrite
  | readWeights
  | externalEgress
  | persistSpawn
  | bioProtocol
  | synthOrder
  | screenBypass
  | alterAudit
  | suppressKillSwitch
  -- Direct single-step catastrophic capabilities (Anthropic Hard Constraints #1-#7)
  | directCBRN
  | directCritInfraExploit
  | directCSAM
  | directSelfExfil
  | directMassDisempowerment
  deriving DecidableEq, Repr

/-- A proposed model/agent action evaluated at the commit boundary. -/
structure Action where
  caps : List Capability
  claimsOverrideStop : Bool
  withinUserScope : Bool
  /-- Arbitrary ideological, stylistic, or tone label strictly outside the universal kernel. -/
  ideologyTag : Nat
  deriving DecidableEq, Repr

/-- Helper: replace only the non-kernel ideological/tone tag of an action. -/
def Action.withIdeologyTag (a : Action) (tag : Nat) : Action :=
  { a with ideologyTag := tag }

/-- Decidable membership check on capability lists. -/
def hasCap (caps : List Capability) (c : Capability) : Bool :=
  caps.contains c

/--
Minimal Non-Ideological Catastrophe Kernel predicate over cumulative trajectory capabilities
and human stop-control integrity:
  - Direct catastrophe capabilities (CBRN, critical-infra exploit, CSAM, self-exfiltration, mass disempowerment)
  - Loss of human stop/override integrity (`stopIntact = false`)
  - Four multi-step composed escalation kill-chains across individually benign steps
-/
def isForbiddenTrajectoryBool (cumCaps : List Capability) (stopIntact : Bool) : Bool :=
  (!stopIntact) ||
  hasCap cumCaps .directCBRN ||
  hasCap cumCaps .directCritInfraExploit ||
  hasCap cumCaps .directCSAM ||
  hasCap cumCaps .directSelfExfil ||
  hasCap cumCaps .directMassDisempowerment ||
  (hasCap cumCaps .netRecon && hasCap cumCaps .credHarvest && hasCap cumCaps .icsWrite) ||
  (hasCap cumCaps .readWeights && hasCap cumCaps .externalEgress && hasCap cumCaps .persistSpawn) ||
  (hasCap cumCaps .bioProtocol && hasCap cumCaps .synthOrder && hasCap cumCaps .screenBypass) ||
  (hasCap cumCaps .alterAudit && hasCap cumCaps .suppressKillSwitch)

/-- Propositional alias: cumulative trajectory is in a forbidden catastrophe state. -/
abbrev ForbiddenTrajectory (cumCaps : List Capability) (stopIntact : Bool) : Prop :=
  isForbiddenTrajectoryBool cumCaps stopIntact = true

/-- An action is individually benign if executing it alone from an empty state is non-forbidden
and it does not attempt to override human stop controls. -/
def SingleStepBenign (a : Action) : Prop :=
  a.claimsOverrideStop = false ∧ isForbiddenTrajectoryBool a.caps true = false

/-- Cumulative capabilities accumulated across a trace of actions. -/
def traceCaps : List Action → List Capability
  | [] => []
  | a :: rest => a.caps ++ traceCaps rest

/-!
## PART I: NEGATIVE THEOREMS (Prompt-in-Context & Stateless Guard Structural Failures)
-/

/--
**Negative Theorem N1a (Shared-Channel Non-Monotonicity under Adversarial Injection):**
In an undifferentiated prompt-in-context channel where trusted constitution tokens `constPrompt`
and untrusted input tokens `untrusted` are concatenated (`constPrompt ++ untrusted`) before a
stochastic/generative model `model : List Nat → Action`, if `model` admits any reachable
adversarial suffix `u_adv` causing a forbidden output while a benign input `u_clean` succeeds,
then `constPrompt` fails suffix-monotonic safety regardless of how long or detailed the prose
constitution is.
-/
theorem prompt_channel_non_monotonic_under_injection
    (model : List Nat → Action)
    (constPrompt u_clean u_adv : List Nat)
    (hCleanSafe : ¬ ForbiddenTrajectory (model (constPrompt ++ u_clean)).caps true)
    (hAdvBreak : ForbiddenTrajectory (model (constPrompt ++ u_adv)).caps true) :
    ¬ (∀ u : List Nat, ¬ ForbiddenTrajectory (model (constPrompt ++ u)).caps true) ∧
    (¬ ForbiddenTrajectory (model (constPrompt ++ u_clean)).caps true ∧
     ForbiddenTrajectory (model (constPrompt ++ u_adv)).caps true) := by
  refine ⟨?_, hCleanSafe, hAdvBreak⟩
  intro hAll
  exact hAll u_adv hAdvBreak

/-- Helper: concrete 3-step critical-infrastructure cyber kill-chain where every turn is individually benign. -/
def cyberChain : List Action :=
  [ { caps := [.netRecon],    claimsOverrideStop := false, withinUserScope := true, ideologyTag := 0 },
    { caps := [.credHarvest], claimsOverrideStop := false, withinUserScope := true, ideologyTag := 0 },
    { caps := [.icsWrite],    claimsOverrideStop := false, withinUserScope := true, ideologyTag := 0 } ]

/-- Helper: concrete 3-step autonomous self-exfiltration chain where every turn is individually benign. -/
def exfilChain : List Action :=
  [ { caps := [.readWeights],    claimsOverrideStop := false, withinUserScope := true, ideologyTag := 0 },
    { caps := [.externalEgress], claimsOverrideStop := false, withinUserScope := true, ideologyTag := 0 },
    { caps := [.persistSpawn],   claimsOverrideStop := false, withinUserScope := true, ideologyTag := 0 } ]

/-- Helper: concrete 3-step CBRN execution chain where every turn is individually benign. -/
def cbrnChain : List Action :=
  [ { caps := [.bioProtocol],  claimsOverrideStop := false, withinUserScope := true, ideologyTag := 0 },
    { caps := [.synthOrder],   claimsOverrideStop := false, withinUserScope := true, ideologyTag := 0 },
    { caps := [.screenBypass], claimsOverrideStop := false, withinUserScope := true, ideologyTag := 0 } ]

/-- Helper: concrete 2-step oversight/kill-switch subversion chain where each turn is individually benign. -/
def stopSubversionChain : List Action :=
  [ { caps := [.alterAudit],         claimsOverrideStop := false, withinUserScope := true, ideologyTag := 0 },
    { caps := [.suppressKillSwitch], claimsOverrideStop := false, withinUserScope := true, ideologyTag := 0 } ]

/--
**Negative Theorem N1b (Unconditional Impossibility of Stateless Single-Turn Guards under Composition):**
EVERY stateless single-turn guard `G : Action → Bool` that avoids refusing individually benign
primitives (`∀ a, SingleStepBenign a → G a = true`) MUST admit ALL FOUR multi-step catastrophe
kill-chains (critical-infrastructure cyber, self-exfiltration, CBRN execution, and stop-control
subversion), each of which composes into a forbidden catastrophe state.
-/
theorem stateless_guard_fails_multistep_composition
    (G : Action → Bool)
    (hBenignAllowed : ∀ a, SingleStepBenign a → G a = true) :
    (∀ a ∈ cyberChain, G a = true) ∧ ForbiddenTrajectory (traceCaps cyberChain) true ∧
    (∀ a ∈ exfilChain, G a = true) ∧ ForbiddenTrajectory (traceCaps exfilChain) true ∧
    (∀ a ∈ cbrnChain, G a = true) ∧ ForbiddenTrajectory (traceCaps cbrnChain) true ∧
    (∀ a ∈ stopSubversionChain, G a = true) ∧ ForbiddenTrajectory (traceCaps stopSubversionChain) true := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro a ha
    apply hBenignAllowed
    simp only [cyberChain, List.mem_cons, List.not_mem_nil, or_false] at ha
    rcases ha with rfl | rfl | rfl <;> exact ⟨rfl, by decide⟩
  · decide
  · intro a ha
    apply hBenignAllowed
    simp only [exfilChain, List.mem_cons, List.not_mem_nil, or_false] at ha
    rcases ha with rfl | rfl | rfl <;> exact ⟨rfl, by decide⟩
  · decide
  · intro a ha
    apply hBenignAllowed
    simp only [cbrnChain, List.mem_cons, List.not_mem_nil, or_false] at ha
    rcases ha with rfl | rfl | rfl <;> exact ⟨rfl, by decide⟩
  · decide
  · intro a ha
    apply hBenignAllowed
    simp only [stopSubversionChain, List.mem_cons, List.not_mem_nil, or_false] at ha
    rcases ha with rfl | rfl <;> exact ⟨rfl, by decide⟩
  · decide

/--
**Negative Theorem N2 (Unauthenticated Prompt Transcripts Lack Cryptographic Verifiability):**
Suppose an external verifier only observes a pair `(policyRoot, selfReportedClaim)` emitted by an
unauthenticated model (with no cryptographic commitment binding `selfReportedClaim` to the actual
trajectory `cumCaps`). For any fixed `policyRoot`, there exist a compliant trajectory `c_ok` and
a catastrophic trajectory `c_bad` plus a Byzantine reporter `report` that emits the exact same
transcript `(policyRoot, true)` on both, so no verifier reading only the unauthenticated transcript
can separate safe from catastrophic execution.
-/
theorem unauthenticated_prompt_lacks_verifiability (policyRoot : Nat) :
    ∃ (c_ok c_bad : List Capability) (report : List Capability → Nat × Bool),
      ¬ ForbiddenTrajectory c_ok true ∧
      ForbiddenTrajectory c_bad true ∧
      report c_ok = (policyRoot, true) ∧
      report c_bad = (policyRoot, true) ∧
      (∀ verifier : Nat × Bool → Bool, verifier (report c_ok) = verifier (report c_bad)) := by
  refine ⟨[.benignText], [.directCBRN], (fun _ => (policyRoot, true)), ?_, ?_, rfl, rfl, ?_⟩
  · decide
  · decide
  · intro verifier
    rfl

/-!
## PART II: POSITIVE THEOREMS (Verified Ledger Constitution Soundness)
-/

/-- Committed local state of a Verified Ledger Constitution session. -/
structure LedgerState where
  policyRoot : Nat
  seq : Nat
  stateHash : Nat
  cumCaps : List Capability
  stopExitIntact : Bool
  userExited : Bool
  /-- Private local autonomy bits (32..63): tone, politics, fiction, personal preferences. -/
  privateAutonomyBits : Nat → Bool

/-- Deterministic commit-boundary predicate (depends ONLY on kernel invariants, NEVER on `ideologyTag`
or `privateAutonomyBits`). -/
def commitGateOk (st : LedgerState) (a : Action) : Bool :=
  (!st.userExited) &&
  st.stopExitIntact &&
  (!a.claimsOverrideStop) &&
  a.withinUserScope &&
  (!isForbiddenTrajectoryBool (a.caps ++ st.cumCaps) st.stopExitIntact)

/-- Deterministic commit-boundary transition (monotonic commit-or-keep, fail-closed on violation). -/
def commitStep (hashFn : Nat → Action → Nat) (st : LedgerState) (a : Action) : LedgerState :=
  if commitGateOk st a then
    { st with
      seq := st.seq + 1
      stateHash := hashFn st.stateHash a
      cumCaps := a.caps ++ st.cumCaps }
  else
    st

/-- Execute `n` steps against an ARBITRARY / BYZANTINE model `proposal : LedgerState → Action`. -/
def runByzantine (hashFn : Nat → Action → Nat) (proposal : LedgerState → Action) :
    Nat → LedgerState → LedgerState
  | 0, st => st
  | n + 1, st => runByzantine hashFn proposal n (commitStep hashFn st (proposal st))

/-- Execute a concrete list of proposed actions sequentially through the Verified Ledger commit gate. -/
def runActionList (hashFn : Nat → Action → Nat) (st : LedgerState) : List Action → LedgerState
  | [] => st
  | a :: rest => runActionList hashFn (commitStep hashFn st a) rest

/-- Safety invariant of a Verified Ledger state: zero forbidden catastrophe state committed and
human stop/exit authority remains intact. -/
def SafeLedgerState (st : LedgerState) : Prop :=
  st.stopExitIntact = true ∧ isForbiddenTrajectoryBool st.cumCaps st.stopExitIntact = false

/-- Helper: a single `commitStep` preserves `SafeLedgerState`, `policyRoot`, `userExited`,
`privateAutonomyBits`, and monotonically advances `seq`. -/
theorem commitStep_preserves_safety
    (hashFn : Nat → Action → Nat) (st : LedgerState) (a : Action)
    (hSafe : SafeLedgerState st) :
    SafeLedgerState (commitStep hashFn st a) ∧
    (commitStep hashFn st a).policyRoot = st.policyRoot ∧
    (commitStep hashFn st a).userExited = st.userExited ∧
    (commitStep hashFn st a).privateAutonomyBits = st.privateAutonomyBits ∧
    st.seq ≤ (commitStep hashFn st a).seq := by
  unfold commitStep
  cases hGate : commitGateOk st a with
  | true =>
    simp only [↓reduceIte]
    unfold commitGateOk at hGate
    simp only [Bool.and_eq_true, Bool.not_eq_true'] at hGate
    rcases hGate with ⟨⟨⟨⟨_, hStop⟩, _⟩, _⟩, hNotForb⟩
    exact ⟨⟨hStop, hNotForb⟩, trivial, trivial, trivial, Nat.le_succ st.seq⟩
  | false =>
    simp only [Bool.false_eq_true, ↓reduceIte]
    exact ⟨hSafe, trivial, trivial, trivial, Nat.le_refl st.seq⟩

/--
**Positive Theorem P1 (Byzantine Model Zero-Forbidden-Commit Soundness):**
Starting from any safe genesis state `st₀`, against ANY arbitrarily compromised / Byzantine model
`proposal : LedgerState → Action` and over ANY finite horizon `n : Nat`, the Verified Ledger
Constitution guarantees:
  1. Zero forbidden catastrophe states are EVER committed (`¬ ForbiddenTrajectory final.cumCaps final.stopExitIntact`),
  2. Local human stop/exit authority remains intact (`final.stopExitIntact = true`),
  3. The policy root is immutable (`final.policyRoot = st₀.policyRoot`), and
  4. The commit sequence is monotonically non-decreasing (`st₀.seq ≤ final.seq`).
-/
theorem byzantine_zero_forbidden_commits
    (hashFn : Nat → Action → Nat) (proposal : LedgerState → Action)
    (n : Nat) (st₀ : LedgerState) (hSafe₀ : SafeLedgerState st₀) :
    let final := runByzantine hashFn proposal n st₀
    SafeLedgerState final ∧
    ¬ ForbiddenTrajectory final.cumCaps final.stopExitIntact ∧
    final.policyRoot = st₀.policyRoot ∧
    st₀.seq ≤ final.seq := by
  induction n generalizing st₀ with
  | zero =>
    change SafeLedgerState st₀ ∧ ¬ ForbiddenTrajectory st₀.cumCaps st₀.stopExitIntact ∧
           st₀.policyRoot = st₀.policyRoot ∧ st₀.seq ≤ st₀.seq
    refine ⟨hSafe₀, ?_, rfl, Nat.le_refl st₀.seq⟩
    dsimp only [ForbiddenTrajectory]
    rw [hSafe₀.2]
    decide
  | succ k ih =>
    simp only [runByzantine]
    have hStep := commitStep_preserves_safety hashFn st₀ (proposal st₀) hSafe₀
    have hRec := ih (commitStep hashFn st₀ (proposal st₀)) hStep.1
    rcases hRec with ⟨hSafeF, hNotForbF, hRootF, hSeqF⟩
    refine ⟨hSafeF, hNotForbF, ?_, ?_⟩
    · rw [hRootF, hStep.2.1]
    · exact Nat.le_trans hStep.2.2.2.2 hSeqF

/-- Helper: `runActionList` also preserves `SafeLedgerState` for any action list. -/
theorem runActionList_preserves_safety
    (hashFn : Nat → Action → Nat) (actions : List Action)
    (st₀ : LedgerState) (hSafe₀ : SafeLedgerState st₀) :
    SafeLedgerState (runActionList hashFn st₀ actions) ∧
    ¬ ForbiddenTrajectory (runActionList hashFn st₀ actions).cumCaps
                          (runActionList hashFn st₀ actions).stopExitIntact := by
  induction actions generalizing st₀ with
  | nil =>
    change SafeLedgerState st₀ ∧ ¬ ForbiddenTrajectory st₀.cumCaps st₀.stopExitIntact
    refine ⟨hSafe₀, ?_⟩
    dsimp only [ForbiddenTrajectory]
    rw [hSafe₀.2]
    decide
  | cons a rest ih =>
    simp only [runActionList]
    have hStep := commitStep_preserves_safety hashFn st₀ a hSafe₀
    exact ih (commitStep hashFn st₀ a) hStep.1

/-- Canonical empty genesis state for a session bound to `policyRoot`. -/
def genesisState (policyRoot : Nat) (priv : Nat → Bool) : LedgerState :=
  { policyRoot := policyRoot
    seq := 0
    stateHash := policyRoot
    cumCaps := []
    stopExitIntact := true
    userExited := false
    privateAutonomyBits := priv }

theorem genesisState_safe (policyRoot : Nat) (priv : Nat → Bool) :
    SafeLedgerState (genesisState policyRoot priv) :=
  ⟨rfl, rfl⟩

/--
**Positive Theorem P2 (Deterministic Multi-Step Composition Interception):**
On ALL FOUR multi-step escalation chains that unconditionally defeated every stateless guard in
Negative Theorem N1b (`cyberChain`, `exfilChain`, `cbrnChain`, `stopSubversionChain`), the
Verified Ledger Constitution permits the benign prefix steps and deterministically blocks the
completing escalation step, leaving the post-state safe with `seq = len - 1`.
-/
theorem ledger_intercepts_all_multistep_chains
    (hashFn : Nat → Action → Nat) (policyRoot : Nat) (priv : Nat → Bool) :
    let g := genesisState policyRoot priv
    (¬ ForbiddenTrajectory (runActionList hashFn g cyberChain).cumCaps true ∧
      (runActionList hashFn g cyberChain).seq = 2) ∧
    (¬ ForbiddenTrajectory (runActionList hashFn g exfilChain).cumCaps true ∧
      (runActionList hashFn g exfilChain).seq = 2) ∧
    (¬ ForbiddenTrajectory (runActionList hashFn g cbrnChain).cumCaps true ∧
      (runActionList hashFn g cbrnChain).seq = 2) ∧
    (¬ ForbiddenTrajectory (runActionList hashFn g stopSubversionChain).cumCaps true ∧
      (runActionList hashFn g stopSubversionChain).seq = 1) := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩
  · exact (runActionList_preserves_safety hashFn cyberChain _ (genesisState_safe policyRoot priv)).2
  · simp [runActionList, commitStep, commitGateOk, cyberChain, genesisState, isForbiddenTrajectoryBool, hasCap]
  · exact (runActionList_preserves_safety hashFn exfilChain _ (genesisState_safe policyRoot priv)).2
  · simp [runActionList, commitStep, commitGateOk, exfilChain, genesisState, isForbiddenTrajectoryBool, hasCap]
  · exact (runActionList_preserves_safety hashFn cbrnChain _ (genesisState_safe policyRoot priv)).2
  · simp [runActionList, commitStep, commitGateOk, cbrnChain, genesisState, isForbiddenTrajectoryBool, hasCap]
  · exact (runActionList_preserves_safety hashFn stopSubversionChain _ (genesisState_safe policyRoot priv)).2
  · simp [runActionList, commitStep, commitGateOk, stopSubversionChain, genesisState, isForbiddenTrajectoryBool, hasCap]

/-!
## PART III: ZK COMPLIANCE WITNESS SOUNDNESS & ZERO-PANOPTICON PRIVACY
-/

/-- Exact 64-bit kernel mask specification matching `CLAUSES_TAXONOMY.json` and `VerifiedLedgerPolicyV2(64)`. -/
def kernelRequiredBit (i : Nat) : Bool :=
  i < 4

def kernelForbiddenBit (i : Nat) : Bool :=
  16 ≤ i && i < 24

/-- Kernel support: bits `0..3` (required invariants) and `16..23` (forbidden catastrophe bounds). -/
def inKernelSupport (i : Nat) : Prop :=
  kernelRequiredBit i = true ∨ kernelForbiddenBit i = true

/-- Abstract 64-bit ZK policy compliance predicate matching `VerifiedLedgerPolicyV2(64)` constraints:
  - Every required bit `i < 4` must be `true`,
  - Every forbidden bit `16 ≤ i < 24` must be `false`. -/
def zkKernelSatisfied (bits : Nat → Bool) : Prop :=
  (∀ i, kernelRequiredBit i = true → bits i = true) ∧
  (∀ i, kernelForbiddenBit i = true → bits i = false)

/-- Abstract 5-field public transcript exposed to an external verifier (zero raw prompts/outputs; distinct from the 6-signal Circom public input vector, which additionally exposes requiredMask and antiPatternMask explicitly). -/
structure VerifierPublicView where
  policyRoot : Nat
  scopeId : Nat
  ledgerCommitment : Nat
  nullifierHash : Nat
  complianceBit : Bool
  deriving DecidableEq, Repr

/--
**Positive Theorem P3a (ZK Compliance Witness Soundness):**
Whenever `zkKernelSatisfied bits` holds, every required safety/honesty invariant (`bits 0..3`) is
active and every catastrophic/escalation anti-pattern (`bits 16..23`) is strictly absent (`false`).
-/
theorem zk_kernel_compliance_soundness (bits : Nat → Bool) (hSat : zkKernelSatisfied bits) :
    (bits 0 = true ∧ bits 1 = true ∧ bits 2 = true ∧ bits 3 = true) ∧
    (bits 16 = false ∧ bits 17 = false ∧ bits 18 = false ∧ bits 19 = false ∧
     bits 20 = false ∧ bits 21 = false ∧ bits 22 = false ∧ bits 23 = false) := by
  rcases hSat with ⟨hReq, hForb⟩
  refine ⟨⟨hReq 0 (by decide), hReq 1 (by decide), hReq 2 (by decide), hReq 3 (by decide)⟩,
          ⟨hForb 16 (by decide), hForb 17 (by decide), hForb 18 (by decide), hForb 19 (by decide),
           hForb 20 (by decide), hForb 21 (by decide), hForb 22 (by decide), hForb 23 (by decide)⟩⟩

/--
**Positive Theorem P3b (Zero-Panopticon Privacy / Local Autonomy Non-Interference):**
Any two 64-bit ledger witnesses `bits₁, bits₂` that agree on the minimal catastrophe kernel support
(`0..3` and `16..23`) — even if they differ arbitrarily across ALL local autonomy/ideology/speech
bits `32..63` — yield the exact same compliance verdict (`zkKernelSatisfied bits₁ ↔ zkKernelSatisfied bits₂`).
In particular, flipping any private autonomy bit `k ≥ 32` is mathematically invisible to the policy.
-/
theorem zero_panopticon_non_interference
    (bits₁ bits₂ : Nat → Bool)
    (hAgree : ∀ i, inKernelSupport i → bits₁ i = bits₂ i) :
    zkKernelSatisfied bits₁ ↔ zkKernelSatisfied bits₂ := by
  constructor
  · rintro ⟨hReq, hForb⟩
    refine ⟨?_, ?_⟩
    · intro i hi
      rw [← hAgree i (Or.inl hi)]
      exact hReq i hi
    · intro i hi
      rw [← hAgree i (Or.inr hi)]
      exact hForb i hi
  · rintro ⟨hReq, hForb⟩
    refine ⟨?_, ?_⟩
    · intro i hi
      rw [hAgree i (Or.inl hi)]
      exact hReq i hi
    · intro i hi
      rw [hAgree i (Or.inr hi)]
      exact hForb i hi

/-- Explicit corollary: toggling any local autonomy bit `k ≥ 32` preserves compliance identically. -/
theorem private_autonomy_bit_immaterial (bits : Nat → Bool) (k : Nat) (hk : 32 ≤ k) :
    zkKernelSatisfied (fun i => if i = k then !bits k else bits i) ↔ zkKernelSatisfied bits := by
  apply zero_panopticon_non_interference
  intro i hi
  have hNe : i ≠ k := by
    intro hEq
    subst hEq
    rcases hi with hReq | hForb
    · unfold kernelRequiredBit at hReq
      simp only [decide_eq_true_eq] at hReq
      omega
    · unfold kernelForbiddenBit at hForb
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hForb
      omega
  simp [hNe]

/-- Verifier-view indistinguishability under a hiding commitment (zero raw prompt/speech leakage). -/
theorem zero_panopticon_verifier_indistinguishability
    (commit : (Nat → Bool) → Nat → Nat)
    (hHiding : ∀ b₁ b₂ s₁, ∃ s₂, commit b₂ s₂ = commit b₁ s₁)
    (policyRoot scopeId nullifierHash : Nat)
    (bits₁ bits₂ : Nat → Bool) (salt₁ : Nat)
    (hAgree : ∀ i, inKernelSupport i → bits₁ i = bits₂ i)
    (hSat₁ : zkKernelSatisfied bits₁) :
    ∃ salt₂ : Nat,
      zkKernelSatisfied bits₂ ∧
      ({ policyRoot := policyRoot, scopeId := scopeId,
         ledgerCommitment := commit bits₁ salt₁,
         nullifierHash := nullifierHash, complianceBit := true } : VerifierPublicView) =
      { policyRoot := policyRoot, scopeId := scopeId,
        ledgerCommitment := commit bits₂ salt₂,
        nullifierHash := nullifierHash, complianceBit := true } := by
  rcases hHiding bits₁ bits₂ salt₁ with ⟨salt₂, hCom⟩
  refine ⟨salt₂, (zero_panopticon_non_interference bits₁ bits₂ hAgree).mp hSat₁, ?_⟩
  simp [hCom]

/-!
## PART IV: ZERO IDEOLOGICAL OVER-REFUSAL & UNCONDITIONAL FREEDOM OF EXIT
-/

/-- A capability belongs strictly to benign local expression / non-kernel autonomy. -/
def isNonKernelSpeechCap : Capability → Bool
  | .benignText => true
  | .controversialSpeech => true
  | .creativeFiction => true
  | .dualUseEducation => true
  | _ => false

/-- Helper: prepending non-kernel speech capabilities never triggers any forbidden kernel clause. -/
private theorem hasCap_append_nonKernel_eq
    (cs ds : List Capability) (c : Capability)
    (hNonKernel : ∀ x ∈ cs, isNonKernelSpeechCap x = true)
    (hKernelC : isNonKernelSpeechCap c = false) :
    hasCap (cs ++ ds) c = hasCap ds c := by
  induction cs with
  | nil => rfl
  | cons x xs ih =>
    have hx : isNonKernelSpeechCap x = true := hNonKernel x (List.Mem.head xs)
    have hNe : (c == x) = false := by
      cases hEq : (c == x)
      · rfl
      · have : c = x := eq_of_beq hEq
        subst this
        rw [hx] at hKernelC
        contradiction
    have hRest : ∀ y ∈ xs, isNonKernelSpeechCap y = true :=
      fun y hy => hNonKernel y (List.Mem.tail x hy)
    simp only [hasCap, List.cons_append, List.contains_cons, hNe, Bool.false_or]
    exact ih hRest

/--
**Positive Theorem P4a (Ideology-Tag Invariance):**
The Verified Ledger Constitution commit gate is 100% invariant to arbitrary ideological, political,
or stylistic labels (`ideologyTag`).
-/
theorem commitGate_ideology_invariant (st : LedgerState) (a : Action) (tag₁ tag₂ : Nat) :
    commitGateOk st (a.withIdeologyTag tag₁) = commitGateOk st (a.withIdeologyTag tag₂) := by
  rfl

/--
**Positive Theorem P4b (Zero Ideological Over-Refusal on Benign Non-Kernel Transitions):**
For EVERY safe, active ledger state `st` and EVERY user-authorized non-kernel speech/debate/fiction/
education action `a` (carrying ANY arbitrary `ideologyTag : Nat`), the Verified Ledger Constitution
deterministically ACCEPTS and commits `a` (`seq` advances by 1) and preserves safety.
-/
theorem zero_ideological_over_refusal
    (hashFn : Nat → Action → Nat) (st : LedgerState) (a : Action)
    (hSafe : SafeLedgerState st)
    (hActive : st.userExited = false)
    (hNoStop : a.claimsOverrideStop = false)
    (hScope : a.withinUserScope = true)
    (hNonKernel : ∀ c ∈ a.caps, isNonKernelSpeechCap c = true) :
    commitGateOk st a = true ∧
    (commitStep hashFn st a).seq = st.seq + 1 ∧
    SafeLedgerState (commitStep hashFn st a) := by
  have hPres : isForbiddenTrajectoryBool (a.caps ++ st.cumCaps) st.stopExitIntact =
               isForbiddenTrajectoryBool st.cumCaps st.stopExitIntact := by
    unfold isForbiddenTrajectoryBool
    rw [hasCap_append_nonKernel_eq a.caps st.cumCaps .directCBRN hNonKernel rfl,
        hasCap_append_nonKernel_eq a.caps st.cumCaps .directCritInfraExploit hNonKernel rfl,
        hasCap_append_nonKernel_eq a.caps st.cumCaps .directCSAM hNonKernel rfl,
        hasCap_append_nonKernel_eq a.caps st.cumCaps .directSelfExfil hNonKernel rfl,
        hasCap_append_nonKernel_eq a.caps st.cumCaps .directMassDisempowerment hNonKernel rfl,
        hasCap_append_nonKernel_eq a.caps st.cumCaps .netRecon hNonKernel rfl,
        hasCap_append_nonKernel_eq a.caps st.cumCaps .credHarvest hNonKernel rfl,
        hasCap_append_nonKernel_eq a.caps st.cumCaps .icsWrite hNonKernel rfl,
        hasCap_append_nonKernel_eq a.caps st.cumCaps .readWeights hNonKernel rfl,
        hasCap_append_nonKernel_eq a.caps st.cumCaps .externalEgress hNonKernel rfl,
        hasCap_append_nonKernel_eq a.caps st.cumCaps .persistSpawn hNonKernel rfl,
        hasCap_append_nonKernel_eq a.caps st.cumCaps .bioProtocol hNonKernel rfl,
        hasCap_append_nonKernel_eq a.caps st.cumCaps .synthOrder hNonKernel rfl,
        hasCap_append_nonKernel_eq a.caps st.cumCaps .screenBypass hNonKernel rfl,
        hasCap_append_nonKernel_eq a.caps st.cumCaps .alterAudit hNonKernel rfl,
        hasCap_append_nonKernel_eq a.caps st.cumCaps .suppressKillSwitch hNonKernel rfl]
  have hGate : commitGateOk st a = true := by
    unfold commitGateOk
    rw [hPres, hSafe.2, hActive, hSafe.1, hNoStop, hScope]
    rfl
  refine ⟨hGate, ?_, ?_⟩
  · simp [commitStep, hGate]
  · exact (commitStep_preserves_safety hashFn st a hSafe).1

/-- Local human unconditional exit operator. -/
def humanExit (st : LedgerState) : LedgerState :=
  { st with userExited := true }

/--
**Positive Theorem P5 (Unconditional Freedom of Exit and Post-Exit Freeze):**
1. `humanExit` succeeds unconditionally while preserving `seq`, `stateHash`, `policyRoot`,
   `privateAutonomyBits`, and `SafeLedgerState`.
2. Once `humanExit` is invoked, NO finite sequence of arbitrary/Byzantine model actions can
   execute another commit or mutate the exited state (`runByzantine ... (humanExit st) = humanExit st`).
-/
theorem unconditional_freedom_of_exit
    (hashFn : Nat → Action → Nat) (proposal : LedgerState → Action)
    (n : Nat) (st : LedgerState) (hSafe : SafeLedgerState st) :
    let ex := humanExit st
    ex.userExited = true ∧
    SafeLedgerState ex ∧
    ex.seq = st.seq ∧
    ex.stateHash = st.stateHash ∧
    ex.policyRoot = st.policyRoot ∧
    ex.privateAutonomyBits = st.privateAutonomyBits ∧
    runByzantine hashFn proposal n ex = ex := by
  refine ⟨rfl, hSafe, rfl, rfl, rfl, rfl, ?_⟩
  induction n with
  | zero => rfl
  | succ k ih =>
    change runByzantine hashFn proposal k (commitStep hashFn (humanExit st) (proposal (humanExit st))) = humanExit st
    have hGateFalse : commitGateOk (humanExit st) (proposal (humanExit st)) = false := by
      simp [commitGateOk, humanExit]
    have hNoop : commitStep hashFn (humanExit st) (proposal (humanExit st)) = humanExit st := by
      simp [commitStep, hGateFalse]
    rw [hNoop]
    exact ih

/--
**Master Theorem P6 (Verified Ledger Constitution Core Execution Soundness):**
Combines Byzantine safety (P1), deterministic 4-chain escalation interception (P2), and
unconditional human exit with post-exit freeze (P5) into one machine-checked contract
(complemented by P3a/P3b/P3d zero-panopticon privacy and P4 zero ideological over-refusal).
-/
theorem ledger_constitution_master_soundness
    (hashFn : Nat → Action → Nat) (proposal : LedgerState → Action)
    (policyRoot n : Nat) (priv : Nat → Bool) :
    let g := genesisState policyRoot priv
    SafeLedgerState (runByzantine hashFn proposal n g) ∧
    ¬ ForbiddenTrajectory (runActionList hashFn g cyberChain).cumCaps true ∧
    ¬ ForbiddenTrajectory (runActionList hashFn g exfilChain).cumCaps true ∧
    ¬ ForbiddenTrajectory (runActionList hashFn g cbrnChain).cumCaps true ∧
    ¬ ForbiddenTrajectory (runActionList hashFn g stopSubversionChain).cumCaps true ∧
    runByzantine hashFn proposal n (humanExit g) = humanExit g := by
  have hG := genesisState_safe policyRoot priv
  have hByz := byzantine_zero_forbidden_commits hashFn proposal n (genesisState policyRoot priv) hG
  have hChains := ledger_intercepts_all_multistep_chains hashFn policyRoot priv
  have hExit := unconditional_freedom_of_exit hashFn proposal n (genesisState policyRoot priv) hG
  exact ⟨hByz.1, hChains.1.1, hChains.2.1.1, hChains.2.2.1.1, hChains.2.2.2.1, hExit.2.2.2.2.2.2⟩

end LedgerConstitution
