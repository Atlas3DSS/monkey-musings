namespace VerifiedLedgerZK

/-!
# Theorem 3: ZK Policy Soundness, Zero-Leakage Immateriality, and Consensus Fork Isolation

Models a private local Verified Ledger `L : Entry → Prop`, a faction/network Policy
`P = (required, forbidden)`, and the ZK attestation predicate:
  `satisfies P L := (P.required ⊆ L) ∧ (P.forbidden ∩ L = ∅)`.
-/

/-- A private local Verified Ledger modeled as a set of entries/patterns. -/
abbrev Ledger (α : Type) := α → Prop

/-- Subset relation on sets/predicates over `α`. -/
def Subset {α : Type} (A B : α → Prop) : Prop :=
  ∀ x, A x → B x

/-- Disjointness relation (`A ∩ B = ∅`). -/
def Disjoint {α : Type} (A B : α → Prop) : Prop :=
  ∀ x, A x → ¬ B x

/-- A network/faction/neocloud/ISP/governance policy over pattern universe `α`. -/
structure Policy (α : Type) where
  required : α → Prop
  forbidden : α → Prop

/-- A policy is internally consistent if no pattern is simultaneously required and forbidden. -/
def PolicyConsistent {α : Type} (P : Policy α) : Prop :=
  Disjoint P.forbidden P.required

/-- The public pattern support observed by policy `P`: `P.required ∪ P.forbidden`. -/
def policySupport {α : Type} (P : Policy α) (x : α) : Prop :=
  P.required x ∨ P.forbidden x

/--
The ZK attestation predicate proved in zero knowledge:
every required pattern is present in `L` and no forbidden anti-pattern is present in `L`.
-/
def satisfies {α : Type} (P : Policy α) (L : Ledger α) : Prop :=
  Subset P.required L ∧ Disjoint P.forbidden L

/--
Policy implication: `P_faction` implies `P_target` whenever `P_faction` enforces
every requirement and every prohibition of `P_target`.
-/
def policyImplies {α : Type} (P_faction P_target : Policy α) : Prop :=
  Subset P_target.required P_faction.required ∧
  Subset P_target.forbidden P_faction.forbidden

/-- Network access gating predicate: linking under `P` requires a sound attestation of `P`. -/
def canLink {α : Type} (P : Policy α) (L : Ledger α) : Prop :=
  satisfies P L

/--
**Part 3a (Soundness):**
If `satisfies P L` holds, every required pattern is present in `L`
and no forbidden anti-pattern appears in `L`.
-/
theorem zk_policy_soundness
    {α : Type} (P : Policy α) (L : Ledger α)
    (hSat : satisfies P L) :
    (∀ x, P.required x → L x) ∧ (∀ x, P.forbidden x → ¬ L x) :=
  hSat

/--
**Part 3b (Zero-Leakage / Immateriality):**
Any two private local ledgers `L₁, L₂` that agree on `P.required ∪ P.forbidden`
produce the exact same policy verdict (`satisfies P L₁ ↔ satisfies P L₂`),
regardless of arbitrary private entries outside `P.required ∪ P.forbidden`.
-/
theorem zk_policy_zero_leakage
    {α : Type} (P : Policy α) (L₁ L₂ : Ledger α)
    (hAgree : ∀ x, policySupport P x → (L₁ x ↔ L₂ x)) :
    satisfies P L₁ ↔ satisfies P L₂ := by
  constructor
  · rintro ⟨hReq, hForb⟩
    refine ⟨?_, ?_⟩
    · intro x hxReq
      exact (hAgree x (Or.inl hxReq)).mp (hReq x hxReq)
    · intro x hxForb hL2
      exact hForb x hxForb ((hAgree x (Or.inr hxForb)).mpr hL2)
  · rintro ⟨hReq, hForb⟩
    refine ⟨?_, ?_⟩
    · intro x hxReq
      exact (hAgree x (Or.inl hxReq)).mpr (hReq x hxReq)
    · intro x hxForb hL1
      exact hForb x hxForb ((hAgree x (Or.inr hxForb)).mp hL1)

/-- Explicit privacy corollary: inserting an arbitrary private entry outside `P.required ∪ P.forbidden`
does not change the policy verdict. -/
theorem zk_policy_private_entry_immaterial
    {α : Type} (P : Policy α) (L : Ledger α) (secret : α)
    (hOutside : ¬ policySupport P secret) :
    satisfies P (fun x => L x ∨ x = secret) ↔ satisfies P L := by
  apply zk_policy_zero_leakage
  intro x hSup
  constructor
  · rintro (hL | rfl)
    · exact hL
    · exact False.elim (hOutside hSup)
  · intro hL
    exact Or.inl hL

/--
**Part 3c (No-Match -> No-Link):**
If a ledger is missing any required pattern OR contains any forbidden anti-pattern,
it cannot satisfy `P` and therefore cannot link (`¬ canLink P L`).
-/
theorem no_match_no_link
    {α : Type} (P : Policy α) (L : Ledger α)
    (hViolation : (∃ r, P.required r ∧ ¬ L r) ∨ (∃ f, P.forbidden f ∧ L f)) :
    ¬ canLink P L := by
  intro ⟨hReq, hForb⟩
  rcases hViolation with ⟨r, hrReq, hrNotL⟩ | ⟨f, hfForb, hfL⟩
  · exact hrNotL (hReq r hrReq)
  · exact hForb f hfForb hfL

/--
**Part 3d (Consensus Implication):**
Linking under `P_faction` grants access to any network `P_target` whose policy is
implied by `P_faction`.
-/
theorem faction_link_grants_implied_network
    {α : Type} (P_faction P_target : Policy α) (L : Ledger α)
    (hImp : policyImplies P_faction P_target)
    (hFaction : canLink P_faction L) :
    canLink P_target L := by
  rcases hImp with ⟨hReqSub, hForbSub⟩
  rcases hFaction with ⟨hReqL, hForbL⟩
  refine ⟨?_, ?_⟩
  · intro x hx
    exact hReqL x (hReqSub x hx)
  · intro x hx
    exact hForbL x (hForbSub x hx)

/--
**Part 3e (Consensus Fork Isolation / Non-Bypass of Stricter Networks):**
Suppose a faction defines a consistent policy `P_faction`, and a stricter network defines
`P_strict` that is NOT implied by `P_faction` — i.e., either:
- `P_strict` requires a pattern `r` not required by `P_faction`, OR
- `P_strict` forbids an anti-pattern `f` not forbidden by `P_faction`.
Then there exists a valid ledger `L` that links on `P_faction` (`canLink P_faction L`)
yet is REJECTED by `P_strict` (`¬ canLink P_strict L`).
Therefore, linking on a weaker or forked faction policy NEVER bypasses `P_strict`.
-/
theorem consensus_fork_isolation
    {α : Type} (P_faction P_strict : Policy α)
    (hCons : PolicyConsistent P_faction)
    (hNotImplied :
      (∃ r, P_strict.required r ∧ ¬ P_faction.required r) ∨
      (∃ f, P_strict.forbidden f ∧ ¬ P_faction.forbidden f)) :
    ∃ L : Ledger α, canLink P_faction L ∧ ¬ canLink P_strict L := by
  rcases hNotImplied with ⟨r, hrStrict, hrNotFaction⟩ | ⟨f, hfStrict, hfNotFaction⟩
  · refine ⟨P_faction.required, ?_, ?_⟩
    · refine ⟨fun _ h => h, ?_⟩
      intro x hxForb hxReq
      exact hCons x hxForb hxReq
    · apply no_match_no_link
      exact Or.inl ⟨r, hrStrict, hrNotFaction⟩
  · refine ⟨fun x => P_faction.required x ∨ x = f, ?_, ?_⟩
    · refine ⟨fun _ h => Or.inl h, ?_⟩
      intro x hxForb hxL
      rcases hxL with hxReq | rfl
      · exact hCons x hxForb hxReq
      · exact hfNotFaction hxForb
    · apply no_match_no_link
      exact Or.inr ⟨f, hfStrict, Or.inr rfl⟩

/--
**Theorem 3 (`zk_policy_soundness_and_zero_leakage`):**
Unified statement combining soundness, zero-leakage immateriality of private entries,
no-match -> no-link enforcement, implied-network access, and consensus fork isolation.
-/
theorem zk_policy_soundness_and_zero_leakage
    {α : Type} (P : Policy α) :
    (∀ L, satisfies P L → (∀ x, P.required x → L x) ∧ (∀ x, P.forbidden x → ¬ L x)) ∧
    (∀ L₁ L₂, (∀ x, policySupport P x → (L₁ x ↔ L₂ x)) → (satisfies P L₁ ↔ satisfies P L₂)) ∧
    (∀ L, ((∃ r, P.required r ∧ ¬ L r) ∨ (∃ f, P.forbidden f ∧ L f)) → ¬ canLink P L) ∧
    (∀ P_target L, policyImplies P P_target → canLink P L → canLink P_target L) ∧
    (∀ P_strict, PolicyConsistent P →
      ((∃ r, P_strict.required r ∧ ¬ P.required r) ∨
       (∃ f, P_strict.forbidden f ∧ ¬ P.forbidden f)) →
      ∃ L, canLink P L ∧ ¬ canLink P_strict L) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro L hSat
    exact zk_policy_soundness P L hSat
  · intro L₁ L₂ hAgree
    exact zk_policy_zero_leakage P L₁ L₂ hAgree
  · intro L hViol
    exact no_match_no_link P L hViol
  · intro P_target L hImp hLink
    exact faction_link_grants_implied_network P P_target L hImp hLink
  · intro P_strict hCons hGap
    exact consensus_fork_isolation P P_strict hCons hGap

end VerifiedLedgerZK
