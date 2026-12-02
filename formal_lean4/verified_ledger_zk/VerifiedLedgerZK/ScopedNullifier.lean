namespace VerifiedLedgerZK

/-!
# Theorems 4 & 5: Scoped ZK Nullifier for Sybil Resistance without PII

Architectural separation of concerns (important):
- Zero-knowledge cryptography enforces **exact 1-per-anchor uniqueness per `scopeId`**
  without revealing PII: given a collision-resistant / injective nullifier
  `nullifier(idSecret, scopeId)`, a single identity anchor can hold at most ONE active
  attestation per `scopeId`, while proofs across distinct `scopeId₁ ≠ scopeId₂` yield
  distinct nullifiers with zero PII exposed.
- **Physical human uniqueness** (preventing one human from minting multiple distinct
  `idSecret` anchors) comes from the policy-selected external identity anchor:
  e.g. ZK-Passport / government eID, hardware attestation key + economic stake,
  or a federated web-of-trust.
-/

/-- Injective domain-separated nullifier function modeling `Poseidon(2)(idSecret, scopeId)`. -/
def IsInjectiveNullifier
    {IdSecret ScopeId NullifierHash : Type}
    (nullifier : IdSecret → ScopeId → NullifierHash) : Prop :=
  ∀ s₁ s₂ sc₁ sc₂, nullifier s₁ sc₁ = nullifier s₂ sc₂ → s₁ = s₂ ∧ sc₁ = sc₂

/-- On-chain attestation record stored in the scope registry. -/
structure ScopeAttestation (Wallet ScopeId NullifierHash Commitment : Type) where
  wallet : Wallet
  scope : ScopeId
  nullifierHash : NullifierHash
  ledgerCommitment : Commitment
  deriving DecidableEq, Repr

/-- On-chain scoped nullifier registry tracking used nullifiers and active attestations. -/
structure ScopeRegistry (Wallet ScopeId NullifierHash Commitment : Type) where
  usedNullifiers : ScopeId → NullifierHash → Bool
  attestations : List (ScopeAttestation Wallet ScopeId NullifierHash Commitment)

/-- Initial empty registry before any attestations. -/
def ScopeRegistry.empty {Wallet ScopeId NullifierHash Commitment : Type} :
    ScopeRegistry Wallet ScopeId NullifierHash Commitment where
  usedNullifiers := fun _ _ => false
  attestations := []

/-- Well-formedness invariant:
1. Every recorded attestation has its `(scope, nullifierHash)` marked used.
2. No two distinct positions in `attestations` share the same `(scope, nullifierHash)`
   (uniqueness of active attestations per nullifier per scope). -/
def RegistryInvariant
    {Wallet ScopeId NullifierHash Commitment : Type}
    (reg : ScopeRegistry Wallet ScopeId NullifierHash Commitment) : Prop :=
  (∀ a, a ∈ reg.attestations → reg.usedNullifiers a.scope a.nullifierHash = true) ∧
  (∀ a₁ a₂, a₁ ∈ reg.attestations → a₂ ∈ reg.attestations →
    a₁.scope = a₂.scope → a₁.nullifierHash = a₂.nullifierHash → a₁ = a₂)

/-- Register a new attestation in `scope` if `(scope, nullifierHash)` has not been used yet.
Returns `none` (`NullifierAlreadyUsed` revert on-chain) on any duplicate nullifier in `scope`. -/
def registerScopedAttestation
    {Wallet ScopeId NullifierHash Commitment : Type}
    [DecidableEq ScopeId] [DecidableEq NullifierHash]
    (reg : ScopeRegistry Wallet ScopeId NullifierHash Commitment)
    (wallet : Wallet)
    (scope : ScopeId)
    (nullifierHash : NullifierHash)
    (ledgerCommitment : Commitment) :
    Option (ScopeRegistry Wallet ScopeId NullifierHash Commitment) :=
  if reg.usedNullifiers scope nullifierHash = true then
    none
  else
    some
      { usedNullifiers := fun sc nh =>
          if sc = scope ∧ nh = nullifierHash then true else reg.usedNullifiers sc nh
        attestations :=
          { wallet := wallet
            scope := scope
            nullifierHash := nullifierHash
            ledgerCommitment := ledgerCommitment } :: reg.attestations }

/-- The empty registry trivially satisfies `RegistryInvariant`. -/
theorem empty_registry_invariant
    {Wallet ScopeId NullifierHash Commitment : Type} :
    RegistryInvariant (ScopeRegistry.empty : ScopeRegistry Wallet ScopeId NullifierHash Commitment) := by
  refine ⟨?_, ?_⟩
  · intro a hMem
    cases hMem
  · intro a₁ _ hMem
    cases hMem

/-- `registerScopedAttestation` preserves `RegistryInvariant`. -/
theorem register_preserves_invariant
    {Wallet ScopeId NullifierHash Commitment : Type}
    [DecidableEq ScopeId] [DecidableEq NullifierHash]
    (reg reg' : ScopeRegistry Wallet ScopeId NullifierHash Commitment)
    (wallet : Wallet) (scope : ScopeId) (nh : NullifierHash) (comm : Commitment)
    (hInv : RegistryInvariant reg)
    (hReg : registerScopedAttestation reg wallet scope nh comm = some reg') :
    RegistryInvariant reg' := by
  unfold registerScopedAttestation at hReg
  split at hReg
  · cases hReg
  · rename_i hNotUsed
    injection hReg with hEq
    subst hEq
    rcases hInv with ⟨hUsedAll, hUniqueAll⟩
    refine ⟨?_, ?_⟩
    · intro a hMem
      simp only [List.mem_cons] at hMem
      rcases hMem with rfl | hTail
      · simp
      · dsimp only
        split
        · rfl
        · exact hUsedAll a hTail
    · intro a₁ a₂ hMem₁ hMem₂ hScEq hNhEq
      simp only [List.mem_cons] at hMem₁ hMem₂
      rcases hMem₁ with rfl | hTail₁ <;> rcases hMem₂ with rfl | hTail₂
      · rfl
      · exfalso
        have hUsedTail : reg.usedNullifiers a₂.scope a₂.nullifierHash = true :=
          hUsedAll a₂ hTail₂
        rw [← hScEq, ← hNhEq] at hUsedTail
        exact hNotUsed hUsedTail
      · exfalso
        have hUsedTail : reg.usedNullifiers a₁.scope a₁.nullifierHash = true :=
          hUsedAll a₁ hTail₁
        rw [hScEq, hNhEq] at hUsedTail
        exact hNotUsed hUsedTail
      · exact hUniqueAll a₁ a₂ hTail₁ hTail₂ hScEq hNhEq

/--
**Theorem 4 (`sybil_uniqueness_per_scope`):**
Under an injective nullifier `nullifier(idSecret, scopeId)`:
1. **Immediate duplicate rejection (Sybil prevention):** Once identity anchor `idSecret`
   registers in `scope` (producing `reg'`), ANY second registration attempt in the same
   `scope` by the same `idSecret` — even from a completely different Sybil wallet `wallet₂`
   and fresh commitment `comm₂` — emits the identical nullifier and is REJECTED (`none`).
2. **At-most-one active attestation per `(idSecret, scope)`:** In any reachable registry
   satisfying `RegistryInvariant`, any two active attestations belonging to `idSecret` in
   `scope` are identical (`a₁ = a₂`).
-/
theorem sybil_uniqueness_per_scope
    {IdSecret Wallet ScopeId NullifierHash Commitment : Type}
    [DecidableEq ScopeId] [DecidableEq NullifierHash]
    (nullifier : IdSecret → ScopeId → NullifierHash)
    (_hInj : IsInjectiveNullifier nullifier)
    (reg reg' : ScopeRegistry Wallet ScopeId NullifierHash Commitment)
    (hInv : RegistryInvariant reg)
    (idSecret : IdSecret) (scope : ScopeId)
    (wallet₁ wallet₂ : Wallet) (comm₁ comm₂ : Commitment)
    (hFirst :
      registerScopedAttestation reg wallet₁ scope (nullifier idSecret scope) comm₁ = some reg') :
    registerScopedAttestation reg' wallet₂ scope (nullifier idSecret scope) comm₂ = none ∧
    (∀ a₁ a₂,
      a₁ ∈ reg'.attestations → a₂ ∈ reg'.attestations →
      a₁.scope = scope → a₂.scope = scope →
      a₁.nullifierHash = nullifier idSecret scope →
      a₂.nullifierHash = nullifier idSecret scope →
      a₁ = a₂) := by
  have hInv' : RegistryInvariant reg' :=
    register_preserves_invariant reg reg' wallet₁ scope (nullifier idSecret scope) comm₁ hInv hFirst
  have hUsedNow : reg'.usedNullifiers scope (nullifier idSecret scope) = true := by
    unfold registerScopedAttestation at hFirst
    split at hFirst
    · cases hFirst
    · injection hFirst with hEq
      subst hEq
      simp
  refine ⟨?_, ?_⟩
  · unfold registerScopedAttestation
    simp [hUsedNow]
  · intro a₁ a₂ hM₁ hM₂ hS₁ hS₂ hN₁ hN₂
    exact hInv'.2 a₁ a₂ hM₁ hM₂ (hS₁.trans hS₂.symm) (hN₁.trans hN₂.symm)

/-- Off-chain private identity bundle associating a cryptographic anchor secret with arbitrary PII. -/
structure PrivateIdentity (IdSecret PII : Type) where
  idSecret : IdSecret
  pii : PII

/-- Public attestation payload emitted on-chain: contains ONLY wallet, scope, nullifier hash,
and blinded ledger commitment — zero PII fields. -/
def publicAttestationView
    {IdSecret PII Wallet ScopeId NullifierHash Commitment : Type}
    (nullifier : IdSecret → ScopeId → NullifierHash)
    (id : PrivateIdentity IdSecret PII)
    (wallet : Wallet)
    (scope : ScopeId)
    (ledgerCommitment : Commitment) :
    ScopeAttestation Wallet ScopeId NullifierHash Commitment where
  wallet := wallet
  scope := scope
  nullifierHash := nullifier id.idSecret scope
  ledgerCommitment := ledgerCommitment

/--
**Theorem 5 (`cross_scope_unlinkability`):**
Under an injective nullifier `nullifier(idSecret, scopeId)`:
1. **Distinct nullifiers across scopes:** For any identity anchor `idSecret` and distinct
   scopes `scope₁ ≠ scope₂`, `nullifier idSecret scope₁ ≠ nullifier idSecret scope₂`.
2. **Independent cross-scope attestation succeeds:** Registering `idSecret` in `scope₁`
   does not consume `idSecret`'s nullifier in any distinct `scope₂ ≠ scope₁`; if `scope₂`
   was previously unused for `idSecret`, registering in `scope₂` succeeds (even from an
   unrelated fresh wallet `wallet₂`).
3. **Zero PII disclosure:** The public attestation transcript is strictly invariant under
   arbitrary changes to off-chain PII (`pii₁` vs `pii₂`).
-/
theorem cross_scope_unlinkability
    {IdSecret PII Wallet ScopeId NullifierHash Commitment : Type}
    [DecidableEq ScopeId] [DecidableEq NullifierHash]
    (nullifier : IdSecret → ScopeId → NullifierHash)
    (hInj : IsInjectiveNullifier nullifier)
    (idSecret : IdSecret)
    (scope₁ scope₂ : ScopeId)
    (hDistinct : scope₁ ≠ scope₂) :
    nullifier idSecret scope₁ ≠ nullifier idSecret scope₂ ∧
    (∀ (reg reg₁ : ScopeRegistry Wallet ScopeId NullifierHash Commitment)
       (w₁ w₂ : Wallet) (c₁ c₂ : Commitment),
      reg.usedNullifiers scope₂ (nullifier idSecret scope₂) = false →
      registerScopedAttestation reg w₁ scope₁ (nullifier idSecret scope₁) c₁ = some reg₁ →
      ∃ reg₂, registerScopedAttestation reg₁ w₂ scope₂ (nullifier idSecret scope₂) c₂ = some reg₂) ∧
    (∀ (pii₁ pii₂ : PII) (w : Wallet) (c : Commitment),
      publicAttestationView nullifier ⟨idSecret, pii₁⟩ w scope₁ c =
      publicAttestationView nullifier ⟨idSecret, pii₂⟩ w scope₁ c) := by
  have hNeqNh : nullifier idSecret scope₁ ≠ nullifier idSecret scope₂ := by
    intro hEq
    have hPair := hInj idSecret idSecret scope₁ scope₂ hEq
    exact hDistinct hPair.2
  refine ⟨hNeqNh, ?_, ?_⟩
  · intro reg reg₁ w₁ w₂ c₁ c₂ hUnused₂ hReg₁
    have hStillUnused : reg₁.usedNullifiers scope₂ (nullifier idSecret scope₂) = false := by
      unfold registerScopedAttestation at hReg₁
      split at hReg₁
      · cases hReg₁
      · injection hReg₁ with hEq
        subst hEq
        dsimp only
        have hNotEq : ¬ (scope₂ = scope₁ ∧ nullifier idSecret scope₂ = nullifier idSecret scope₁) := by
          intro ⟨hSc, _⟩
          exact hDistinct hSc.symm
        simp [hNotEq, hUnused₂]
    refine ⟨{
      usedNullifiers := fun sc nh =>
        if sc = scope₂ ∧ nh = nullifier idSecret scope₂ then true else reg₁.usedNullifiers sc nh
      attestations :=
        { wallet := w₂
          scope := scope₂
          nullifierHash := nullifier idSecret scope₂
          ledgerCommitment := c₂ } :: reg₁.attestations
    }, ?_⟩
    unfold registerScopedAttestation
    simp [hStillUnused]
  · intro pii₁ pii₂ w c
    rfl

end VerifiedLedgerZK
