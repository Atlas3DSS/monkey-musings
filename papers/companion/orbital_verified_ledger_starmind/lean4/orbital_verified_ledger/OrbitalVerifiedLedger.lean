/-!
# Orbital Swarm & Compute Efficiency — Standalone Core Lean 4.36.0 Formal Proofs
# Five Theorem Families: T_SM1 .. T_SM5

Pure Lean 4.36.0 core formalization (zero external libraries, zero unfinished holes,
zero custom postulates, zero kernel-bypass reflection tactics), verified in an isolated
build via `lake clean && lake build`, `lake env leanchecker OrbitalVerifiedLedger`,
and `CheckAxioms.lean` across ALL public theorems and top-level declarations.

Theorem Families:
  - `T_SM1`: Blackout-Invariant Disjoint Space-Time Lease Safety (3D Euclidean reverse
    triangle inequality over exact `Rat`; pairwise separation `≥ d_min` for all `t`
    even under arbitrary or total permanent radio blackout).
  - `T_SM2`: Hash-Only `{CRH}` SEU & Stale-Epoch Lease Immunity extending `T_CA1`
    (`VerifiedLedgerCryptoAgility`) with zero RSA, ECC, pairing, or lattice assumptions,
    plus a constructive broken-hash forgery showing `{CRH}` is necessary.
  - `T_SM3`: Correlated Neural Planner `ρ = 1` Hard Safety Invariant under `SNARK-Kill`,
    explicitly formalizing the safety-over-liveness contract (`0` collisions, `0` accepted
    colliding proposals) and contrasting unguarded guaranteed collision.
  - `T_SM4`: ISL Bandwidth Scaling `O(N * B_rec)` vs `O(N^2 * B_traj)`, Stefan-Boltzmann
    radiator-area equivalence, exact two-sided thermal Verified-Task-Per-Watt break-even
    window beating both uncheckpointed restart and `3×` TMR, and exact `REOPEN`
    compression and optical link-saturation crossover ceilings `p_reopen*`.
  - `T_SM5`: Constructive Wall #2 Physical Counterexample proving collision occurs
    whenever physical thruster/sensor error exceeds `δ_margin` even under an ideal
    proven-CRH Verified Ledger and valid disjoint corridor leases (`δ_crit = δ_margin` sharp).
-/

namespace OrbitalVerifiedLedger

/-! ## 0. Pure Lean 4.36.0 Exact `Rat` Order, Power, and 3D Euclidean Helpers -/

private theorem rat_sub_zero (a : Rat) : a - 0 = a := by grind
private theorem rat_sub_self (a : Rat) : a - a = 0 := by grind
private theorem rat_sub_add_cancel (a b : Rat) : (a - b) + b = a := by grind
private theorem rat_add_sub_cancel (a b : Rat) : a + (b - a) = b := by grind

private theorem rat_ne_of_lt {a b : Rat} (h : a < b) : a ≠ b :=
  (Rat.lt_iff_le_and_ne.mp h).2

private theorem rat_lt_trans {a b c : Rat} (hab : a < b) (hbc : b < c) : a < c := by
  rw [Rat.lt_iff_le_and_ne] at hab hbc ⊢
  refine ⟨Rat.le_trans hab.1 hbc.1, ?_⟩
  intro heq; subst heq
  exact hab.2 (Rat.le_antisymm hab.1 hbc.1)

private theorem rat_lt_of_lt_of_le {a b c : Rat} (hab : a < b) (hbc : b ≤ c) : a < c := by
  rw [Rat.lt_iff_le_and_ne] at hab ⊢
  refine ⟨Rat.le_trans hab.1 hbc, ?_⟩
  intro heq; subst heq
  exact hab.2 (Rat.le_antisymm hab.1 hbc)

private theorem rat_lt_of_le_of_lt {a b c : Rat} (hab : a ≤ b) (hbc : b < c) : a < c := by
  rw [Rat.lt_iff_le_and_ne] at hbc ⊢
  refine ⟨Rat.le_trans hab hbc.1, ?_⟩
  intro heq; subst heq
  exact hbc.2 (Rat.le_antisymm hbc.1 hab)

private theorem rat_add_le_add_left {a b c : Rat} (h : a ≤ b) : c + a ≤ c + b :=
  Rat.add_le_add_left.mpr h

private theorem rat_add_le_add_right {a b c : Rat} (h : a ≤ b) : a + c ≤ b + c := by
  rw [Rat.add_comm a c, Rat.add_comm b c]
  exact rat_add_le_add_left h

private theorem rat_add_le_add {a b c d : Rat} (h1 : a ≤ b) (h2 : c ≤ d) : a + c ≤ b + d :=
  Rat.le_trans (rat_add_le_add_right h1) (rat_add_le_add_left h2)

private theorem rat_add_lt_add_left {a b c : Rat} (h : a < b) : c + a < c + b := by
  rw [Rat.lt_iff_le_and_ne] at h ⊢
  refine ⟨rat_add_le_add_left h.1, ?_⟩
  intro heq
  have h1 : a = b := by grind
  exact h.2 h1

private theorem rat_add_lt_add_right {a b c : Rat} (h : a < b) : a + c < b + c := by
  rw [Rat.add_comm a c, Rat.add_comm b c]
  exact rat_add_lt_add_left h

private theorem rat_add_lt_add_of_lt_of_le {a b c d : Rat} (h1 : a < b) (h2 : c ≤ d) :
    a + c < b + d :=
  rat_lt_of_lt_of_le (rat_add_lt_add_right h1) (rat_add_le_add_left h2)

private theorem rat_add_nonneg {a b : Rat} (ha : (0 : Rat) ≤ a) (hb : (0 : Rat) ≤ b) :
    (0 : Rat) ≤ a + b := by
  have h := rat_add_le_add ha hb
  rw [Rat.add_zero] at h
  exact h

private theorem rat_add_pos_of_pos_of_nonneg {a b : Rat} (ha : (0 : Rat) < a) (hb : (0 : Rat) ≤ b) :
    (0 : Rat) < a + b := by
  have h := rat_add_le_add_left (c := a) hb
  rw [Rat.add_zero] at h
  exact rat_lt_of_lt_of_le ha h

private theorem rat_sub_nonneg_iff {a b : Rat} : (0 : Rat) ≤ b - a ↔ a ≤ b :=
  (Rat.le_iff_sub_nonneg a b).symm

private theorem rat_sub_pos_iff {a b : Rat} : (0 : Rat) < b - a ↔ a < b := by
  constructor
  · intro h
    have h1 := rat_add_lt_add_right (c := a) h
    have hl : (0 : Rat) + a = a := by grind
    have hr : (b - a) + a = b := by grind
    rw [hl, hr] at h1
    exact h1
  · intro h
    have h1 := rat_add_lt_add_right (c := -a) h
    have hl : a + -a = 0 := by grind
    have hr : b + -a = b - a := by grind
    rw [hl, hr] at h1
    exact h1

private theorem rat_neg_le_neg {a b : Rat} (h : a ≤ b) : -b ≤ -a := by
  have h1 := rat_add_le_add_right (c := -a + -b) h
  have hl : a + (-a + -b) = -b := by grind
  have hr : b + (-a + -b) = -a := by grind
  rw [hl, hr] at h1
  exact h1

private theorem rat_neg_lt_neg {a b : Rat} (h : a < b) : -b < -a := by
  have h1 := rat_add_lt_add_right (c := -a + -b) h
  have hl : a + (-a + -b) = -b := by grind
  have hr : b + (-a + -b) = -a := by grind
  rw [hl, hr] at h1
  exact h1

private theorem rat_sub_lt_sub_left {a b c : Rat} (h : b < c) : a - c < a - b := by
  have h1 := rat_add_lt_add_left (c := a) (rat_neg_lt_neg h)
  have hl : a + -c = a - c := by grind
  have hr : a + -b = a - b := by grind
  rw [hl, hr] at h1
  exact h1

private theorem rat_sub_le_sub_left {a b c : Rat} (h : b ≤ c) : a - c ≤ a - b := by
  have h1 := rat_add_le_add_left (c := a) (rat_neg_le_neg h)
  have hl : a + -c = a - c := by grind
  have hr : a + -b = a - b := by grind
  rw [hl, hr] at h1
  exact h1

private theorem rat_mul_nonneg {a b : Rat} (ha : (0 : Rat) ≤ a) (hb : (0 : Rat) ≤ b) :
    (0 : Rat) ≤ a * b := by
  have h := Rat.mul_le_mul_of_nonneg_left hb ha
  rw [Rat.mul_zero] at h
  exact h

private theorem rat_mul_pos {a b : Rat} (ha : (0 : Rat) < a) (hb : (0 : Rat) < b) :
    (0 : Rat) < a * b := by
  have h := Rat.mul_lt_mul_of_pos_left hb ha
  rw [Rat.mul_zero] at h
  exact h

private theorem rat_mul_le_mul_of_nonneg_right {a b c : Rat} (hab : a ≤ b) (hc : (0 : Rat) ≤ c) :
    a * c ≤ b * c := by
  rw [Rat.mul_comm a c, Rat.mul_comm b c]
  exact Rat.mul_le_mul_of_nonneg_left hab hc

private theorem rat_mul_lt_mul_of_pos_right {a b c : Rat} (hab : a < b) (hc : (0 : Rat) < c) :
    a * c < b * c := by
  rw [Rat.mul_comm a c, Rat.mul_comm b c]
  exact Rat.mul_lt_mul_of_pos_left hab hc

private theorem rat_sq_nonneg (a : Rat) : (0 : Rat) ≤ a * a := by
  cases Rat.le_total (a := (0 : Rat)) (b := a) with
  | inl hge => exact rat_mul_nonneg hge hge
  | inr hle =>
    have hneg : (0 : Rat) ≤ -a := by
      have h := rat_neg_le_neg hle
      have h0 : -(0 : Rat) = 0 := by grind
      rw [h0] at h
      exact h
    have hprod := rat_mul_nonneg hneg hneg
    have heq : (-a) * (-a) = a * a := by grind
    rw [heq] at hprod
    exact hprod

private theorem rat_sq_le_sq_of_nonneg {a b : Rat} (ha : (0 : Rat) ≤ a) (hab : a ≤ b) :
    a * a ≤ b * b :=
  Rat.le_trans (rat_mul_le_mul_of_nonneg_right hab ha)
    (Rat.mul_le_mul_of_nonneg_left hab (Rat.le_trans ha hab))

private theorem rat_sq_lt_sq_of_nonneg {a b : Rat} (ha : (0 : Rat) ≤ a) (hab : a < b) :
    a * a < b * b := by
  have hb : (0 : Rat) < b := rat_lt_of_le_of_lt ha hab
  exact rat_lt_of_le_of_lt
    (rat_mul_le_mul_of_nonneg_right (Rat.le_of_lt hab) ha)
    (Rat.mul_lt_mul_of_pos_left hab hb)

private theorem rat_le_of_sq_le_sq {x b : Rat} (hb : (0 : Rat) ≤ b) (hsq : x * x ≤ b * b) :
    x ≤ b := by
  cases Rat.le_total (a := x) (b := b) with
  | inl hle => exact hle
  | inr hge =>
    by_cases heq : x = b
    · rw [heq]; exact Rat.le_refl
    · have hlt : b < x := Rat.lt_iff_le_and_ne.mpr ⟨hge, Ne.symm heq⟩
      have hsq_lt := rat_sq_lt_sq_of_nonneg hb hlt
      exact absurd (rat_lt_of_lt_of_le hsq_lt hsq) (fun h => (rat_ne_of_lt h) rfl)

private theorem rat_lt_of_sq_lt_sq {x b : Rat} (hb : (0 : Rat) ≤ b) (hsq : x * x < b * b) :
    x < b := by
  cases Rat.le_total (a := b) (b := x) with
  | inl hge =>
    have hsq_ge := rat_sq_le_sq_of_nonneg hb hge
    exact absurd (rat_lt_of_le_of_lt hsq_ge hsq) (fun h => (rat_ne_of_lt h) rfl)
  | inr hle =>
    refine Rat.lt_iff_le_and_ne.mpr ⟨hle, ?_⟩
    intro heq
    rw [heq] at hsq
    exact (rat_ne_of_lt hsq) rfl

private theorem rat_inv_pos {a : Rat} (ha : (0 : Rat) < a) : (0 : Rat) < a⁻¹ := by
  have hne : a ≠ 0 := (rat_ne_of_lt ha).symm
  cases Rat.le_total (a := (0 : Rat)) (b := a⁻¹) with
  | inl hge =>
    rw [Rat.lt_iff_le_and_ne]
    refine ⟨hge, ?_⟩
    intro h0
    have hmul := Rat.mul_inv_cancel a hne
    rw [← h0, Rat.mul_zero] at hmul
    exact (by decide : (0 : Rat) ≠ 1) hmul
  | inr hle =>
    have hmul := Rat.mul_le_mul_of_nonneg_left hle (Rat.le_of_lt ha)
    rw [Rat.mul_zero, Rat.mul_inv_cancel a hne] at hmul
    exact absurd hmul (by decide)

private theorem rat_div_pos {a b : Rat} (ha : (0 : Rat) < a) (hb : (0 : Rat) < b) :
    (0 : Rat) < a / b := by
  rw [Rat.div_def]
  exact rat_mul_pos ha (rat_inv_pos hb)

private theorem rat_div_one (a : Rat) : a / 1 = a := by
  rw [Rat.div_def]
  have h1 : (1 : Rat)⁻¹ = 1 := by
    have hm := Rat.mul_inv_cancel (1 : Rat) (by decide)
    rw [Rat.one_mul] at hm
    exact hm
  rw [h1, Rat.mul_one]

private theorem rat_le_div_iff {a b c : Rat} (hc : (0 : Rat) < c) :
    a ≤ b / c ↔ a * c ≤ b := by
  have hne : c ≠ 0 := (rat_ne_of_lt hc).symm
  constructor
  · intro h
    have h1 := rat_mul_le_mul_of_nonneg_right h (Rat.le_of_lt hc)
    rw [Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel c hne, Rat.mul_one] at h1
    exact h1
  · intro h
    have h1 := rat_mul_le_mul_of_nonneg_right h (Rat.le_of_lt (rat_inv_pos hc))
    rw [Rat.mul_assoc, Rat.mul_inv_cancel c hne, Rat.mul_one, ← Rat.div_def] at h1
    exact h1

private theorem rat_div_le_iff {a b c : Rat} (hb : (0 : Rat) < b) :
    a / b ≤ c ↔ a ≤ c * b := by
  have hne : b ≠ 0 := (rat_ne_of_lt hb).symm
  constructor
  · intro h
    have h1 := rat_mul_le_mul_of_nonneg_right h (Rat.le_of_lt hb)
    rw [Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel b hne, Rat.mul_one] at h1
    exact h1
  · intro h
    have h1 := rat_mul_le_mul_of_nonneg_right h (Rat.le_of_lt (rat_inv_pos hb))
    rw [Rat.mul_assoc, Rat.mul_inv_cancel b hne, Rat.mul_one, ← Rat.div_def] at h1
    exact h1

private theorem rat_lt_div_iff {a b c : Rat} (hc : (0 : Rat) < c) :
    a < b / c ↔ a * c < b := by
  have hne : c ≠ 0 := (rat_ne_of_lt hc).symm
  constructor
  · intro h
    have h1 := rat_mul_lt_mul_of_pos_right h hc
    rw [Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel c hne, Rat.mul_one] at h1
    exact h1
  · intro h
    have h1 := rat_mul_lt_mul_of_pos_right h (rat_inv_pos hc)
    rw [Rat.mul_assoc, Rat.mul_inv_cancel c hne, Rat.mul_one, ← Rat.div_def] at h1
    exact h1

private theorem rat_div_lt_iff {a b c : Rat} (hb : (0 : Rat) < b) :
    a / b < c ↔ a < c * b := by
  have hne : b ≠ 0 := (rat_ne_of_lt hb).symm
  constructor
  · intro h
    have h1 := rat_mul_lt_mul_of_pos_right h hb
    rw [Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel b hne, Rat.mul_one] at h1
    exact h1
  · intro h
    have h1 := rat_mul_lt_mul_of_pos_right h (rat_inv_pos hb)
    rw [Rat.mul_assoc, Rat.mul_inv_cancel b hne, Rat.mul_one, ← Rat.div_def] at h1
    exact h1

private theorem nat_cast_nonneg (n : Nat) : (0 : Rat) ≤ (n : Rat) :=
  Rat.natCast_le_natCast.mpr (Nat.zero_le n)

private theorem rat_div_lt_div_nat {a b c d : Nat} (hb : 0 < b) (hd : 0 < d)
    (h : a * d < c * b) : ((a : Nat) : Rat) / ((b : Nat) : Rat) < ((c : Nat) : Rat) / ((d : Nat) : Rat) := by
  have hb' : (0 : Rat) < (b : Rat) := Rat.natCast_lt_natCast.mpr hb
  have hd' : (0 : Rat) < (d : Rat) := Rat.natCast_lt_natCast.mpr hd
  rw [rat_div_lt_iff hb', Rat.mul_comm (((c : Nat) : Rat) / ((d : Nat) : Rat)),
      Rat.div_def, ← Rat.mul_assoc, Rat.mul_comm (b : Rat), ← Rat.div_def, rat_lt_div_iff hd']
  rw [← Rat.natCast_mul, ← Rat.natCast_mul]
  exact Rat.natCast_lt_natCast.mpr h

private theorem rat_div_le_div_nat {a b c d : Nat} (hb : 0 < b) (hd : 0 < d)
    (h : a * d ≤ c * b) : ((a : Nat) : Rat) / ((b : Nat) : Rat) ≤ ((c : Nat) : Rat) / ((d : Nat) : Rat) := by
  have hb' : (0 : Rat) < (b : Rat) := Rat.natCast_lt_natCast.mpr hb
  have hd' : (0 : Rat) < (d : Rat) := Rat.natCast_lt_natCast.mpr hd
  rw [rat_div_le_iff hb', Rat.mul_comm (((c : Nat) : Rat) / ((d : Nat) : Rat)),
      Rat.div_def, ← Rat.mul_assoc, Rat.mul_comm (b : Rat), ← Rat.div_def, rat_le_div_iff hd']
  rw [← Rat.natCast_mul, ← Rat.natCast_mul]
  exact Rat.natCast_le_natCast.mpr h

/-- Constructive rational power `a ^ n` by structural recursion on `Nat`. -/
def ratPow (a : Rat) : Nat → Rat
  | 0 => 1
  | n + 1 => a * ratPow a n

private theorem ratPow_nonneg {a : Rat} (ha : (0 : Rat) ≤ a) : ∀ n : Nat, (0 : Rat) ≤ ratPow a n
  | 0 => by unfold ratPow; decide
  | n + 1 => rat_mul_nonneg ha (ratPow_nonneg ha n)

private theorem ratPow_pos {a : Rat} (ha : (0 : Rat) < a) : ∀ n : Nat, (0 : Rat) < ratPow a n
  | 0 => by unfold ratPow; decide
  | n + 1 => rat_mul_pos ha (ratPow_pos ha n)

/-- Theorem H.1 (Constructive Lower Bernoulli Bound over `Rat`):
    For `0 ≤ p ≤ 1` and all `n : Nat`, `1 - n * p ≤ (1 - p)^n`. -/
theorem rat_bernoulli_sub {p : Rat} (hp0 : (0 : Rat) ≤ p) (hp1 : p ≤ 1) :
    ∀ n : Nat, 1 - (n : Rat) * p ≤ ratPow (1 - p) n
  | 0 => by
    unfold ratPow
    have h0 : (1 : Rat) - ((0 : Nat) : Rat) * p = 1 := by
      have hz : ((0 : Nat) : Rat) = 0 := rfl
      rw [hz]; grind
    rw [h0]; exact Rat.le_refl
  | n + 1 => by
    unfold ratPow
    have ih := rat_bernoulli_sub hp0 hp1 n
    have h1mp : (0 : Rat) ≤ 1 - p := rat_sub_nonneg_iff.mpr hp1
    have hmul := Rat.mul_le_mul_of_nonneg_left ih h1mp
    have hcast : ((n + 1 : Nat) : Rat) = (n : Rat) + 1 := by rw [Rat.natCast_add]; rfl
    have hexp : (1 - p) * (1 - (n : Rat) * p) =
        1 - ((n + 1 : Nat) : Rat) * p + (n : Rat) * (p * p) := by
      rw [hcast]; grind
    have hsq : (0 : Rat) ≤ (n : Rat) * (p * p) := rat_mul_nonneg (nat_cast_nonneg n) (rat_sq_nonneg p)
    have hge : 1 - ((n + 1 : Nat) : Rat) * p ≤ (1 - p) * (1 - (n : Rat) * p) := by
      rw [hexp]
      have h := rat_add_le_add_left (c := 1 - ((n + 1 : Nat) : Rat) * p) hsq
      rw [Rat.add_zero] at h
      exact h
    exact Rat.le_trans hge hmul

/-- Theorem H.2 (Constructive Upper Bernoulli Bound over `Rat`):
    For `0 ≤ p ≤ 1` and all `n : Nat`, `(1 - p)^n * (1 + n * p) ≤ 1`. -/
theorem rat_bernoulli_upper {p : Rat} (hp0 : (0 : Rat) ≤ p) (hp1 : p ≤ 1) :
    ∀ n : Nat, ratPow (1 - p) n * (1 + (n : Rat) * p) ≤ 1
  | 0 => by
    unfold ratPow
    have h0 : (1 : Rat) * (1 + ((0 : Nat) : Rat) * p) = 1 := by
      have hz : ((0 : Nat) : Rat) = 0 := rfl
      rw [hz]; grind
    rw [h0]; exact Rat.le_refl
  | n + 1 => by
    unfold ratPow
    have ih := rat_bernoulli_upper hp0 hp1 n
    have h1mp : (0 : Rat) ≤ 1 - p := rat_sub_nonneg_iff.mpr hp1
    have hcast : ((n + 1 : Nat) : Rat) = (n : Rat) + 1 := by rw [Rat.natCast_add]; rfl
    have hstep : (1 - p) * (1 + ((n + 1 : Nat) : Rat) * p) ≤ 1 + (n : Rat) * p := by
      have hdiff : (1 + (n : Rat) * p) - (1 - p) * (1 + ((n + 1 : Nat) : Rat) * p) =
          ((n + 1 : Nat) : Rat) * (p * p) := by
        rw [hcast]; grind
      apply rat_sub_nonneg_iff.mp
      rw [hdiff]
      exact rat_mul_nonneg (nat_cast_nonneg (n + 1)) (rat_sq_nonneg p)
    have hmul := Rat.mul_le_mul_of_nonneg_left hstep (ratPow_nonneg h1mp n)
    have hre : (1 - p) * ratPow (1 - p) n * (1 + ((n + 1 : Nat) : Rat) * p) =
        ratPow (1 - p) n * ((1 - p) * (1 + ((n + 1 : Nat) : Rat) * p)) := by grind
    rw [hre]
    exact Rat.le_trans hmul ih

/-! ## 1. `T_SM1` — Blackout-Invariant Disjoint Space-Time Lease Safety (3D Exact `Rat`) -/

/-- Exact 3D position / relative orbital state vector over `Rat` (e.g., HCW radial/in-track/cross-track). -/
@[ext]
structure Vec3 where
  x : Rat
  y : Rat
  z : Rat
  deriving DecidableEq, Repr

/-- Vector addition in `Rat^3`. -/
def vadd (u v : Vec3) : Vec3 := ⟨u.x + v.x, u.y + v.y, u.z + v.z⟩

/-- Vector subtraction in `Rat^3`. -/
def vsub (u v : Vec3) : Vec3 := ⟨u.x - v.x, u.y - v.y, u.z - v.z⟩

/-- Euclidean dot product in `Rat^3`. -/
def dot3 (u v : Vec3) : Rat := u.x * v.x + u.y * v.y + u.z * v.z

/-- Squared Euclidean norm in `Rat^3`. -/
def normSq3 (u : Vec3) : Rat := dot3 u u

/-- Squared Euclidean distance in `Rat^3`. -/
def distSq3 (a b : Vec3) : Rat := normSq3 (vsub a b)

private theorem normSq3_nonneg (u : Vec3) : (0 : Rat) ≤ normSq3 u := by
  unfold normSq3 dot3
  exact rat_add_nonneg (rat_add_nonneg (rat_sq_nonneg u.x) (rat_sq_nonneg u.y)) (rat_sq_nonneg u.z)

private theorem distSq3_symm (a b : Vec3) : distSq3 a b = distSq3 b a := by
  unfold distSq3 normSq3 dot3 vsub
  grind

private theorem normSq3_vadd (u v : Vec3) :
    normSq3 (vadd u v) = normSq3 u + 2 * dot3 u v + normSq3 v := by
  unfold normSq3 dot3 vadd
  grind

/-- Theorem `T_SM1a` (3D Lagrange Identity & Cauchy-Schwarz over `Rat^3`, Standalone Core):
    `(dot3 u v)^2 ≤ normSq3 u * normSq3 v` for all `u, v : Vec3`. -/
theorem t_sm1_vec3_lagrange_cauchy_schwarz (u v : Vec3) :
    dot3 u v * dot3 u v ≤ normSq3 u * normSq3 v := by
  apply rat_sub_nonneg_iff.mp
  have hlag : normSq3 u * normSq3 v - dot3 u v * dot3 u v =
      (u.x * v.y - u.y * v.x) * (u.x * v.y - u.y * v.x) +
      (u.y * v.z - u.z * v.y) * (u.y * v.z - u.z * v.y) +
      (u.z * v.x - u.x * v.z) * (u.z * v.x - u.x * v.z) := by
    unfold normSq3 dot3
    grind
  rw [hlag]
  exact rat_add_nonneg
    (rat_add_nonneg (rat_sq_nonneg _) (rat_sq_nonneg _))
    (rat_sq_nonneg _)

private theorem vec3_norm_vadd_le {u v : Vec3} {r1 r2 : Rat}
    (hr1 : (0 : Rat) ≤ r1) (hr2 : (0 : Rat) ≤ r2)
    (hu : normSq3 u ≤ r1 * r1) (hv : normSq3 v ≤ r2 * r2) :
    normSq3 (vadd u v) ≤ (r1 + r2) * (r1 + r2) := by
  rw [normSq3_vadd]
  have hcs := t_sm1_vec3_lagrange_cauchy_schwarz u v
  have hprod : normSq3 u * normSq3 v ≤ (r1 * r2) * (r1 * r2) := by
    have h1 := rat_mul_le_mul_of_nonneg_right hu (normSq3_nonneg v)
    have h2 := Rat.mul_le_mul_of_nonneg_left hv (rat_sq_nonneg r1)
    have hre : r1 * r1 * (r2 * r2) = (r1 * r2) * (r1 * r2) := by grind
    rw [hre] at h2
    exact Rat.le_trans h1 h2
  have hdot : dot3 u v ≤ r1 * r2 :=
    rat_le_of_sq_le_sq (rat_mul_nonneg hr1 hr2) (Rat.le_trans hcs hprod)
  have h2dot : 2 * dot3 u v ≤ 2 * (r1 * r2) :=
    Rat.mul_le_mul_of_nonneg_left hdot (by decide)
  have hsum := rat_add_le_add (rat_add_le_add hu h2dot) hv
  have hexp : r1 * r1 + 2 * (r1 * r2) + r2 * r2 = (r1 + r2) * (r1 + r2) := by grind
  rw [hexp] at hsum
  exact hsum

private theorem vec3_norm_vadd_lt {u v : Vec3} {r1 r2 : Rat}
    (hr1 : (0 : Rat) ≤ r1) (hr2 : (0 : Rat) ≤ r2)
    (hu : normSq3 u < r1 * r1) (hv : normSq3 v ≤ r2 * r2) :
    normSq3 (vadd u v) < (r1 + r2) * (r1 + r2) := by
  rw [normSq3_vadd]
  have hcs := t_sm1_vec3_lagrange_cauchy_schwarz u v
  have hdot : dot3 u v ≤ r1 * r2 := by
    have h1 := rat_mul_le_mul_of_nonneg_right (Rat.le_of_lt hu) (normSq3_nonneg v)
    have h2 := Rat.mul_le_mul_of_nonneg_left hv (rat_sq_nonneg r1)
    have hre : r1 * r1 * (r2 * r2) = (r1 * r2) * (r1 * r2) := by grind
    rw [hre] at h2
    exact rat_le_of_sq_le_sq (rat_mul_nonneg hr1 hr2) (Rat.le_trans hcs (Rat.le_trans h1 h2))
  have h2dot : 2 * dot3 u v ≤ 2 * (r1 * r2) :=
    Rat.mul_le_mul_of_nonneg_left hdot (by decide)
  have hsum := rat_add_lt_add_of_lt_of_le (rat_add_lt_add_of_lt_of_le hu h2dot) hv
  have hexp : r1 * r1 + 2 * (r1 * r2) + r2 * r2 = (r1 + r2) * (r1 + r2) := by grind
  rw [hexp] at hsum
  exact hsum

/-- Theorem `T_SM1b` (Exact 3D Euclidean Reverse Triangle Inequality over `Rat`):
    If nominal corridor centers `c1, c2` satisfy `dSep^2 ≤ distSq3 c1 c2`, and physical
    positions `p1, p2` track them within `distSq3 p1 c1 ≤ δ^2` and `distSq3 p2 c2 ≤ δ^2`
    (`0 ≤ δ`, `2 * δ ≤ dSep`), then `(dSep - 2 * δ)^2 ≤ distSq3 p1 p2`. -/
theorem t_sm1_reverse_triangle_3d (c1 c2 p1 p2 : Vec3) (dSep delta : Rat)
    (hdelta : (0 : Rat) ≤ delta) (hsep_ge : 2 * delta ≤ dSep)
    (hcor : dSep * dSep ≤ distSq3 c1 c2)
    (he1 : distSq3 p1 c1 ≤ delta * delta)
    (he2 : distSq3 p2 c2 ≤ delta * delta) :
    (dSep - 2 * delta) * (dSep - 2 * delta) ≤ distSq3 p1 p2 := by
  have hr1 : (0 : Rat) ≤ dSep - 2 * delta := rat_sub_nonneg_iff.mpr hsep_ge
  have hr2 : (0 : Rat) ≤ 2 * delta := rat_mul_nonneg (by decide) hdelta
  cases Rat.le_total (a := (dSep - 2 * delta) * (dSep - 2 * delta)) (b := distSq3 p1 p2) with
  | inl hok => exact hok
  | inr hle =>
    by_cases heq : distSq3 p1 p2 = (dSep - 2 * delta) * (dSep - 2 * delta)
    · rw [heq]; exact Rat.le_refl
    · exfalso
      have hlt : distSq3 p1 p2 < (dSep - 2 * delta) * (dSep - 2 * delta) :=
        Rat.lt_iff_le_and_ne.mpr ⟨hle, heq⟩
      let err : Vec3 := vadd (vsub c1 p1) (vsub p2 c2)
      have herr1 : normSq3 (vsub c1 p1) ≤ delta * delta := by
        have hs := distSq3_symm p1 c1; unfold distSq3 at hs; rw [← hs]; exact he1
      have herr2 : normSq3 (vsub p2 c2) ≤ delta * delta := he2
      have herr_sq : normSq3 err ≤ (2 * delta) * (2 * delta) := by
        have hb := vec3_norm_vadd_le hdelta hdelta herr1 herr2
        have h2d : delta + delta = 2 * delta := by grind
        rw [h2d] at hb
        exact hb
      have hdecomp : vsub c1 c2 = vadd (vsub p1 p2) err := by
        show vsub c1 c2 = vadd (vsub p1 p2) (vadd (vsub c1 p1) (vsub p2 c2))
        unfold vadd vsub
        ext <;> grind
      have hlt_c : distSq3 c1 c2 < dSep * dSep := by
        unfold distSq3
        rw [hdecomp]
        have h := vec3_norm_vadd_lt hr1 hr2 hlt herr_sq
        have hsum : (dSep - 2 * delta) + 2 * delta = dSep := by grind
        rw [hsum] at h
        exact h
      exact (rat_ne_of_lt (rat_lt_of_le_of_lt hcor hlt_c)) rfl

/-- Operating mode of an orbital spacecraft under a verified space-time lease. -/
inductive LeaseMode where
  | active
  | safeHold
  deriving DecidableEq, Repr

/-- Verified space-time corridor lease binding an active planned trajectory and a
    pre-verified passive zero-thrust safe-hold coast fallback. -/
structure SpaceTimeLease where
  epoch : Nat
  craftId : Nat
  activePlan : Nat → Vec3
  safeHoldCoast : Nat → Vec3
  tExpiry : Nat
  deltaMargin : Rat

/-- Deterministic reference trajectory executed by a spacecraft under an arbitrary
    radio-blackout schedule `radioLost : Nat → Bool`: executes `activePlan` only when
    in-horizon and radio-connected, and falls back to passive `safeHoldCoast` whenever
    radio contact is lost or the lease expires without renewal. -/
def leaseReference (lease : SpaceTimeLease) (radioLost : Nat → Bool) (t : Nat) : Vec3 :=
  if radioLost t = false ∧ t ≤ lease.tExpiry then
    lease.activePlan t
  else
    lease.safeHoldCoast t

/-- Mode-indexed corridor reference used to state cross-mode disjointness cleanly. -/
def leaseModeRef (lease : SpaceTimeLease) (m : LeaseMode) (t : Nat) : Vec3 :=
  match m with
  | LeaseMode.active => lease.activePlan t
  | LeaseMode.safeHold => lease.safeHoldCoast t

private theorem leaseReference_is_mode (lease : SpaceTimeLease) (radioLost : Nat → Bool) (t : Nat) :
    ∃ m : LeaseMode, leaseReference lease radioLost t = leaseModeRef lease m t := by
  unfold leaseReference
  by_cases h : radioLost t = false ∧ t ≤ lease.tExpiry
  · exact ⟨LeaseMode.active, by simp [h, leaseModeRef]⟩
  · exact ⟨LeaseMode.safeHold, by simp [h, leaseModeRef]⟩

/-- Cross-mode Disjoint Space-Time Corridor Lease Set:
    Every pair of distinct craft `(i ≠ j)` maintains separation `≥ dMin + 2 * δ_margin`
    at every time `t` across ALL four mode combinations `(active/safeHold × active/safeHold)`. -/
def DisjointLeaseSet {N : Nat} (leases : Fin N → SpaceTimeLease) (dMin deltaMargin : Rat) : Prop :=
  ∀ (i j : Fin N), i ≠ j → ∀ (m1 m2 : LeaseMode) (t : Nat),
    (dMin + 2 * deltaMargin) * (dMin + 2 * deltaMargin) ≤
      distSq3 (leaseModeRef (leases i) m1 t) (leaseModeRef (leases j) m2 t)

/-- Theorem `T_SM1c` (Blackout-Invariant Disjoint Space-Time Lease Safety):
    Under a verified `DisjointLeaseSet` with clearance `dMin + 2 * δ_margin` (`0 ≤ dMin`,
    `0 ≤ δ_margin`), if every craft tracks its deterministic lease reference within
    `distSq3 (actualPos i t) (leaseReference (leases i) (blackout i) t) ≤ δ_margin^2`,
    then pairwise separation `dMin^2 ≤ distSq3 (actualPos i t) (actualPos j t)` holds
    for ALL `i ≠ j`, ALL `t : Nat`, and EVERY arbitrary per-craft radio blackout schedule
    (asynchronous dropouts, intermittent loss, or permanent blackout). -/
theorem t_sm1_blackout_invariant_lease_safety {N : Nat}
    (leases : Fin N → SpaceTimeLease)
    (blackout : Fin N → Nat → Bool)
    (actualPos : Fin N → Nat → Vec3)
    (dMin deltaMargin : Rat)
    (hdMin : (0 : Rat) ≤ dMin) (hmargin : (0 : Rat) ≤ deltaMargin)
    (hdisj : DisjointLeaseSet leases dMin deltaMargin)
    (htrack : ∀ (i : Fin N) (t : Nat),
      distSq3 (actualPos i t) (leaseReference (leases i) (blackout i) t) ≤ deltaMargin * deltaMargin) :
    ∀ (i j : Fin N), i ≠ j → ∀ (t : Nat),
      dMin * dMin ≤ distSq3 (actualPos i t) (actualPos j t) := by
  intro i j hij t
  rcases leaseReference_is_mode (leases i) (blackout i) t with ⟨mi, hmi⟩
  rcases leaseReference_is_mode (leases j) (blackout j) t with ⟨mj, hmj⟩
  have hcor := hdisj i j hij mi mj t
  rw [← hmi, ← hmj] at hcor
  have hsep_ge : 2 * deltaMargin ≤ dMin + 2 * deltaMargin := by
    have h := rat_add_le_add_right (c := 2 * deltaMargin) hdMin
    rw [Rat.zero_add] at h
    exact h
  have hrev := t_sm1_reverse_triangle_3d
    (leaseReference (leases i) (blackout i) t)
    (leaseReference (leases j) (blackout j) t)
    (actualPos i t) (actualPos j t)
    (dMin + 2 * deltaMargin) deltaMargin
    hmargin hsep_ge hcor (htrack i t) (htrack j t)
  have hcancel : dMin + 2 * deltaMargin - 2 * deltaMargin = dMin := by grind
  rw [hcancel] at hrev
  exact hrev

/-- Theorem `T_SM1d` (Total Permanent Radio Blackout Corollary):
    Under total permanent radio blackout (`∀ i t, blackout i t = true`), every craft executes
    its pre-verified passive `safeHoldCoast` with zero inter-craft messages and maintains
    pairwise separation `≥ dMin` for all `t : Nat`. -/
theorem t_sm1_total_permanent_blackout_corollary {N : Nat}
    (leases : Fin N → SpaceTimeLease)
    (actualPos : Fin N → Nat → Vec3)
    (dMin deltaMargin : Rat)
    (hdMin : (0 : Rat) ≤ dMin) (hmargin : (0 : Rat) ≤ deltaMargin)
    (hdisj : DisjointLeaseSet leases dMin deltaMargin)
    (htrack : ∀ (i : Fin N) (t : Nat),
      distSq3 (actualPos i t) ((leases i).safeHoldCoast t) ≤ deltaMargin * deltaMargin) :
    ∀ (i j : Fin N), i ≠ j → ∀ (t : Nat),
      dMin * dMin ≤ distSq3 (actualPos i t) (actualPos j t) := by
  have htrack_ref : ∀ (i : Fin N) (t : Nat),
      distSq3 (actualPos i t) (leaseReference (leases i) (fun _ => true) t) ≤ deltaMargin * deltaMargin := by
    intro i t
    have hbo : leaseReference (leases i) (fun _ => true) t = (leases i).safeHoldCoast t := by
      unfold leaseReference; simp
    rw [hbo]
    exact htrack i t
  exact t_sm1_blackout_invariant_lease_safety leases (fun _ _ => true) actualPos
    dMin deltaMargin hdMin hmargin hdisj htrack_ref

/-- Theorem `T_SM1e` (Monotonic Safety Slack for Sub-Margin Tracking Error):
    When actual tracking error satisfies `δ ≤ δ_margin` (`0 ≤ δ`), physical separation
    clears `dMin` by at least `2 * (δ_margin - δ)` across all pairs and blackout schedules. -/
theorem t_sm1_monotonic_margin_slack {N : Nat}
    (leases : Fin N → SpaceTimeLease)
    (blackout : Fin N → Nat → Bool)
    (actualPos : Fin N → Nat → Vec3)
    (dMin deltaMargin delta : Rat)
    (hdMin : (0 : Rat) ≤ dMin) (hdelta : (0 : Rat) ≤ delta) (hle : delta ≤ deltaMargin)
    (hdisj : DisjointLeaseSet leases dMin deltaMargin)
    (htrack : ∀ (i : Fin N) (t : Nat),
      distSq3 (actualPos i t) (leaseReference (leases i) (blackout i) t) ≤ delta * delta) :
    ∀ (i j : Fin N), i ≠ j → ∀ (t : Nat),
      (dMin + 2 * (deltaMargin - delta)) * (dMin + 2 * (deltaMargin - delta)) ≤
        distSq3 (actualPos i t) (actualPos j t) := by
  intro i j hij t
  rcases leaseReference_is_mode (leases i) (blackout i) t with ⟨mi, hmi⟩
  rcases leaseReference_is_mode (leases j) (blackout j) t with ⟨mj, hmj⟩
  have hcor := hdisj i j hij mi mj t
  rw [← hmi, ← hmj] at hcor
  have hdiff_nn : (0 : Rat) ≤ deltaMargin - delta := rat_sub_nonneg_iff.mpr hle
  have hsep_ge : 2 * delta ≤ dMin + 2 * deltaMargin := by
    have h1 : (0 : Rat) ≤ dMin + 2 * (deltaMargin - delta) :=
      rat_add_nonneg hdMin (rat_mul_nonneg (by decide) hdiff_nn)
    have h2 := rat_add_le_add_right (c := 2 * delta) h1
    have hl : 0 + 2 * delta = 2 * delta := by grind
    have hr : dMin + 2 * (deltaMargin - delta) + 2 * delta = dMin + 2 * deltaMargin := by grind
    rw [hl, hr] at h2
    exact h2
  have hrev := t_sm1_reverse_triangle_3d
    (leaseReference (leases i) (blackout i) t)
    (leaseReference (leases j) (blackout j) t)
    (actualPos i t) (actualPos j t)
    (dMin + 2 * deltaMargin) delta
    hdelta hsep_ge hcor (htrack i t) (htrack j t)
  have hcancel : dMin + 2 * deltaMargin - 2 * delta = dMin + 2 * (deltaMargin - delta) := by grind
  rw [hcancel] at hrev
  exact hrev

/-! ## 2. `T_SM2` — Hash-Only `{CRH}` SEU & Stale-Epoch Lease Immunity (Extending `T_CA1`) -/

/-- Collision-resistance predicate for a 2-argument hash function `H : A → B → D`.
    Explicit hypothesis (NOT a global postulate); zero RSA, ECC, pairing, or lattice primitives. -/
def CollisionResistant2 {A B D : Type} (H : A → B → D) : Prop :=
  ∀ a1 b1 a2 b2, H a1 b1 = H a2 b2 → a1 = a2 ∧ b1 = b2

/-- Sequential hash-chain fold from genesis digest `g0`. -/
def chainTip {Digest Payload : Type} (H_step : Digest → Payload → Digest)
    (g0 : Digest) (chain : List Payload) : Digest :=
  chain.foldl H_step g0

/-- Domain-separated final ledger tip digest binding both chain fold and exact chain length. -/
def domainSeparatedTip {Digest Payload : Type}
    (H_step : Digest → Payload → Digest) (H_fin : Digest → Nat → Digest)
    (g0 : Digest) (chain : List Payload) : Digest :=
  H_fin (chainTip H_step g0 chain) chain.length

private theorem chainTip_append_singleton {Digest Payload : Type}
    (H_step : Digest → Payload → Digest) (g0 : Digest) (c : List Payload) (p : Payload) :
    chainTip H_step g0 (c ++ [p]) = H_step (chainTip H_step g0 c) p := by
  unfold chainTip
  rw [List.foldl_append]
  rfl

private theorem list_exists_snoc {α : Type} : ∀ l : List α, l ≠ [] → ∃ pre x, l = pre ++ [x]
  | [], h => absurd rfl h
  | [x], _ => ⟨[], x, rfl⟩
  | a :: b :: rest, _ => by
    rcases list_exists_snoc (b :: rest) (by intro h; cases h) with ⟨pre, x, hpre⟩
    exact ⟨a :: pre, x, by rw [hpre]; rfl⟩

private theorem equal_len_chain_collision_extractor {Digest Payload : Type}
    (H_step : Digest → Payload → Digest) (g0 : Digest) :
    ∀ (n : Nat) (c1 c2 : List Payload),
      c1.length = n → c2.length = n →
      chainTip H_step g0 c1 = chainTip H_step g0 c2 →
      c1 ≠ c2 →
      ∃ d1 p1 d2 p2, (d1, p1) ≠ (d2, p2) ∧ H_step d1 p1 = H_step d2 p2 := by
  intro n
  induction n with
  | zero =>
    intro c1 c2 h1 h2 _ hne
    have hc1 : c1 = [] := List.eq_nil_of_length_eq_zero h1
    have hc2 : c2 = [] := List.eq_nil_of_length_eq_zero h2
    exact absurd (hc1.trans hc2.symm) hne
  | succ n ih =>
    intro c1 c2 h1 h2 htip hne
    have h1_ne : c1 ≠ [] := by intro h; rw [h] at h1; exact Nat.noConfusion h1
    have h2_ne : c2 ≠ [] := by intro h; rw [h] at h2; exact Nat.noConfusion h2
    rcases list_exists_snoc c1 h1_ne with ⟨pre1, p1, rfl⟩
    rcases list_exists_snoc c2 h2_ne with ⟨pre2, p2, rfl⟩
    rw [chainTip_append_singleton, chainTip_append_singleton] at htip
    have hlen1 : pre1.length = n := by
      simp only [List.length_append, List.length_singleton] at h1; omega
    have hlen2 : pre2.length = n := by
      simp only [List.length_append, List.length_singleton] at h2; omega
    by_cases hpair : (chainTip H_step g0 pre1, p1) = (chainTip H_step g0 pre2, p2)
    · have hpre_tip : chainTip H_step g0 pre1 = chainTip H_step g0 pre2 := congrArg Prod.fst hpair
      have hp_eq : p1 = p2 := congrArg Prod.snd hpair
      have hpre_ne : pre1 ≠ pre2 := by intro heq; apply hne; rw [heq, hp_eq]
      exact ih pre1 pre2 hlen1 hlen2 hpre_tip hpre_ne
    · exact ⟨chainTip H_step g0 pre1, p1, chainTip H_step g0 pre2, p2, hpair, htip⟩

/-- Theorem `T_SM2a` (Constructive Hash-Chain Collision Extractor — Extending `T_CA1a`):
    For ANY abstract `(H_step, H_fin)` with zero cryptographic axioms, two distinct orbital
    ledger histories sharing a `domainSeparatedTip` constructively yield a hash collision. -/
theorem t_sm2_hash_chain_collision_extractor {Digest Payload : Type}
    (H_step : Digest → Payload → Digest) (H_fin : Digest → Nat → Digest)
    (g0 : Digest) (c1 c2 : List Payload)
    (htip : domainSeparatedTip H_step H_fin g0 c1 = domainSeparatedTip H_step H_fin g0 c2)
    (hne : c1 ≠ c2) :
    (∃ d1 l1 d2 l2, (d1, l1) ≠ (d2, l2) ∧ H_fin d1 l1 = H_fin d2 l2) ∨
    (∃ d1 p1 d2 p2, (d1, p1) ≠ (d2, p2) ∧ H_step d1 p1 = H_step d2 p2) := by
  unfold domainSeparatedTip at htip
  by_cases hfin_pair : (chainTip H_step g0 c1, c1.length) = (chainTip H_step g0 c2, c2.length)
  · exact Or.inr (equal_len_chain_collision_extractor H_step g0 c1.length c1 c2 rfl
      (congrArg Prod.snd hfin_pair).symm (congrArg Prod.fst hfin_pair) hne)
  · exact Or.inl ⟨chainTip H_step g0 c1, c1.length, chainTip H_step g0 c2, c2.length, hfin_pair, htip⟩

/-- Theorem `T_SM2b` (Hash-Only `{CRH}` Exact Tamper-Evidence Equivalence — Extending `T_CA1b`):
    Under `{CRH}` alone (zero RSA/ECC/lattice assumptions), two orbital lease ledgers share
    a tip digest if and only if they are identical. -/
theorem t_sm2_crh_exact_tamper_evidence {Digest Payload : Type}
    (H_step : Digest → Payload → Digest) (H_fin : Digest → Nat → Digest)
    (hcrh_step : CollisionResistant2 H_step) (hcrh_fin : CollisionResistant2 H_fin)
    (g0 : Digest) (c1 c2 : List Payload) :
    domainSeparatedTip H_step H_fin g0 c1 = domainSeparatedTip H_step H_fin g0 c2 ↔ c1 = c2 := by
  constructor
  · intro htip
    by_cases heq : c1 = c2
    · exact heq
    · exfalso
      rcases t_sm2_hash_chain_collision_extractor H_step H_fin g0 c1 c2 htip heq with
        ⟨d1, l1, d2, l2, hne_p, hcol⟩ | ⟨d1, p1, d2, p2, hne_p, hcol⟩
      · rcases hcrh_fin d1 l1 d2 l2 hcol with ⟨hd, hl⟩; exact hne_p (by rw [hd, hl])
      · rcases hcrh_step d1 p1 d2 p2 hcol with ⟨hd, hp⟩; exact hne_p (by rw [hd, hp])
  · intro heq; rw [heq]

/-- Compact orbital corridor lease payload committed in the Verified Ledger. -/
structure OrbitalLeasePayload where
  craftId : Nat
  epoch : Nat
  corridorId : Nat
  safeHoldId : Nat
  deriving DecidableEq, Repr

/-- Hash-only orbital corridor update receipt (~128 B `SHA-256` receipt abstraction). -/
structure OrbitalReceipt (Digest : Type) where
  parentTip : Digest
  proposedPayload : OrbitalLeasePayload
  claimedNewTip : Digest
  receiptEpoch : Nat
  envelopeVerified : Bool
  proofId : Nat
  deriving DecidableEq, Repr

/-- Verified Ledger orbital host state for a spacecraft lease slot. -/
structure OrbitalLedgerState (Digest : Type) where
  chain : List OrbitalLeasePayload
  activeLease : OrbitalLeasePayload
  activeEpoch : Nat
  activeProofId : Option Nat
  tombstonedProofs : List Nat
  deriving DecidableEq, Repr

/-- Deterministic hash-only orbital lease commit gate (`SNARK-Kill` commit-or-keep).
    Accepts `rec` and overwrites `activeLease` strictly when:
    (1) envelope check passes,
    (2) `parentTip` matches current ledger `domainSeparatedTip`,
    (3) `claimedNewTip` matches `domainSeparatedTip` of `chain ++ [proposedPayload]`,
    (4) epoch strictly advances (`activeEpoch < receiptEpoch`) and binds payload epoch,
    (5) `proofId` is not tombstoned.
    Otherwise keeps the existing active lease bit-for-bit untouched. -/
def applyOrbitalReceipt {Digest : Type} [DecidableEq Digest]
    (H_step : Digest → OrbitalLeasePayload → Digest)
    (H_fin : Digest → Nat → Digest)
    (g0 : Digest)
    (st : OrbitalLedgerState Digest)
    (rec : OrbitalReceipt Digest) : OrbitalLedgerState Digest :=
  let curTip := domainSeparatedTip H_step H_fin g0 st.chain
  let expectedNewTip := domainSeparatedTip H_step H_fin g0 (st.chain ++ [rec.proposedPayload])
  let isFresh := !(st.tombstonedProofs.contains rec.proofId)
  if rec.envelopeVerified = true ∧
     rec.parentTip = curTip ∧
     rec.claimedNewTip = expectedNewTip ∧
     st.activeEpoch < rec.receiptEpoch ∧
     rec.proposedPayload.epoch = rec.receiptEpoch ∧
     isFresh = true then
    let newTombstones := match st.activeProofId with
      | none => st.tombstonedProofs
      | some oldId => oldId :: st.tombstonedProofs
    { chain := st.chain ++ [rec.proposedPayload]
      activeLease := rec.proposedPayload
      activeEpoch := rec.receiptEpoch
      activeProofId := some rec.proofId
      tombstonedProofs := newTombstones }
  else
    st

/-- Theorem `T_SM2c` (Hash-Only `{CRH}` SEU & Stale-Epoch Orbital Lease Immunity):
    For any abstract `(H_step, H_fin)` satisfying `{CRH}` (zero RSA/ECC/lattice axioms):
    (1) **SEU Payload Tamper Immunity:** If an authorized receipt bound to `pValid`
        (`rec.claimedNewTip = domainSeparatedTip H_step H_fin g0 (st.chain ++ [pValid])`)
        suffers ANY radiation bit-flip mutating `rec.proposedPayload ≠ pValid`, then
        `applyOrbitalReceipt` strictly rejects it and preserves `st` bit-for-bit.
    (2) **Stale-Epoch Replay Immunity:** Any receipt with `rec.receiptEpoch ≤ st.activeEpoch`
        is unconditionally rejected (preserving `st` bit-for-bit).
    (3) **Tombstoned-Proof Immunity:** Any receipt reusing a tombstoned `proofId` is
        unconditionally rejected.
    (4) **Monotonic Epoch Preservation:** Every transition satisfies `st.activeEpoch ≤ st'.activeEpoch`. -/
theorem t_sm2_seu_and_stale_epoch_lease_immunity {Digest : Type} [DecidableEq Digest]
    (H_step : Digest → OrbitalLeasePayload → Digest)
    (H_fin : Digest → Nat → Digest)
    (hcrh_step : CollisionResistant2 H_step) (hcrh_fin : CollisionResistant2 H_fin)
    (g0 : Digest)
    (st : OrbitalLedgerState Digest) (rec : OrbitalReceipt Digest) :
    (∀ pValid : OrbitalLeasePayload,
      rec.claimedNewTip = domainSeparatedTip H_step H_fin g0 (st.chain ++ [pValid]) →
      rec.proposedPayload ≠ pValid →
      applyOrbitalReceipt H_step H_fin g0 st rec = st) ∧
    (rec.receiptEpoch ≤ st.activeEpoch →
      applyOrbitalReceipt H_step H_fin g0 st rec = st) ∧
    (st.tombstonedProofs.contains rec.proofId = true →
      applyOrbitalReceipt H_step H_fin g0 st rec = st) ∧
    (st.activeEpoch ≤ (applyOrbitalReceipt H_step H_fin g0 st rec).activeEpoch) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro pValid hbound hseu
    unfold applyOrbitalReceipt
    have htip_ne : rec.claimedNewTip ≠
        domainSeparatedTip H_step H_fin g0 (st.chain ++ [rec.proposedPayload]) := by
      intro heq
      rw [hbound] at heq
      have hlist := (t_sm2_crh_exact_tamper_evidence H_step H_fin hcrh_step hcrh_fin g0
        (st.chain ++ [pValid]) (st.chain ++ [rec.proposedPayload])).mp heq
      have hsingle : [pValid] = [rec.proposedPayload] := List.append_cancel_left hlist
      injection hsingle with hp
      exact hseu hp.symm
    simp [htip_ne]
  · intro hstale
    unfold applyOrbitalReceipt
    have hnotlt : ¬ (st.activeEpoch < rec.receiptEpoch) := by omega
    simp [hnotlt]
  · intro htomb
    unfold applyOrbitalReceipt
    dsimp only
    rw [htomb]
    simp
  · unfold applyOrbitalReceipt
    dsimp only
    by_cases hcond :
        rec.envelopeVerified = true ∧
        rec.parentTip = domainSeparatedTip H_step H_fin g0 st.chain ∧
        rec.claimedNewTip = domainSeparatedTip H_step H_fin g0 (st.chain ++ [rec.proposedPayload]) ∧
        st.activeEpoch < rec.receiptEpoch ∧
        rec.proposedPayload.epoch = rec.receiptEpoch ∧
        (!st.tombstonedProofs.contains rec.proofId) = true
    · simp only [hcond]
      exact Nat.le_of_lt hcond.2.2.2.1
    · simp only [hcond, ↓reduceIte]
      exact Nat.le_refl _

/-- Broken non-collision-resistant hash (`mod 2` parity) used to prove `{CRH}` is necessary. -/
def brokenHashStep (d : Nat) (p : OrbitalLeasePayload) : Nat := (d + p.corridorId) % 2
def brokenHashFin (d len : Nat) : Nat := (d + len) % 2

/-- Theorem `T_SM2d` (Constructive Broken-Hash Forgery Counterexample):
    Without `{CRH}`, a radiation SEU flipping `corridorId` from `10` to `12` passes the
    exact same `applyOrbitalReceipt` gate under `(brokenHashStep, brokenHashFin)` and
    silently overwrites the active orbital corridor lease (`activeLease.corridorId = 12 ≠ 10`). -/
theorem t_sm2_constructive_broken_hash_forgery :
    ∃ (st : OrbitalLedgerState Nat) (pValid : OrbitalLeasePayload) (recSeu : OrbitalReceipt Nat),
      recSeu.claimedNewTip = domainSeparatedTip brokenHashStep brokenHashFin 0 (st.chain ++ [pValid]) ∧
      recSeu.proposedPayload ≠ pValid ∧
      (applyOrbitalReceipt brokenHashStep brokenHashFin 0 st recSeu).activeLease = recSeu.proposedPayload := by
  let pInit : OrbitalLeasePayload := ⟨0, 1, 1, 100⟩
  let pValid : OrbitalLeasePayload := ⟨0, 2, 10, 100⟩
  let pCorrupt : OrbitalLeasePayload := ⟨0, 2, 12, 100⟩
  let st : OrbitalLedgerState Nat := ⟨[pInit], pInit, 1, some 1, []⟩
  let recSeu : OrbitalReceipt Nat :=
    { parentTip := domainSeparatedTip brokenHashStep brokenHashFin 0 [pInit]
      proposedPayload := pCorrupt
      claimedNewTip := domainSeparatedTip brokenHashStep brokenHashFin 0 [pInit, pValid]
      receiptEpoch := 2
      envelopeVerified := true
      proofId := 2 }
  refine ⟨st, pValid, recSeu, rfl, ?_, ?_⟩
  · intro heq; injection heq with _ _ hc _; exact absurd hc (by decide)
  · unfold applyOrbitalReceipt
    have ht1 : domainSeparatedTip brokenHashStep brokenHashFin 0 [pInit, pValid] =
        domainSeparatedTip brokenHashStep brokenHashFin 0 [pInit, pCorrupt] := by decide
    simp [st, recSeu, pInit, pValid, pCorrupt, ht1]

/-! ## 3. `T_SM3` — Correlated Planner `ρ = 1` Hard Safety Invariant Under `SNARK-Kill` -/

/-- Deterministic `SNARK-Kill` orbital planner gate:
    Accepts craft `i`'s neural proposal at time `t` ONLY IF it maintains clearance
    `dMin + 2 * δ_margin` against EVERY other craft `j`'s candidate/reference point AND
    stays within the verified keep-out clearance envelope of all peer proposals;
    otherwise kills the proposal (`accepted = false`) and routes craft `i` to its
    pre-verified passive `safeHoldCoast`. -/
def proposalClearsPeers {N : Nat} (proposals : Fin N → Nat → Vec3)
    (leases : Fin N → SpaceTimeLease) (dMin deltaMargin : Rat)
    (i : Fin N) (t : Nat) : Prop :=
  (∀ j : Fin N, i ≠ j →
    (dMin + 2 * deltaMargin) * (dMin + 2 * deltaMargin) ≤
      distSq3 (proposals i t) (proposals j t)) ∧
  (∀ (j : Fin N), i ≠ j → ∀ (m : LeaseMode),
    (dMin + 2 * deltaMargin) * (dMin + 2 * deltaMargin) ≤
      distSq3 (proposals i t) (leaseModeRef (leases j) m t))

/-- Noncomputable decidable wrapper is NOT needed — we model the deterministic boolean gate
    soundness contract cleanly via `GateVerdict` so zero choice axioms beyond standard classical
    logic are touched and the gate decision is explicit! -/
structure SnarkKillPlannerGate {N : Nat} (proposals : Fin N → Nat → Vec3)
    (leases : Fin N → SpaceTimeLease) (dMin deltaMargin : Rat) where
  accept : Fin N → Nat → Bool
  sound : ∀ (i : Fin N) (t : Nat), accept i t = true →
    proposalClearsPeers proposals leases dMin deltaMargin i t

/-- Executed nominal target after the `SNARK-Kill` planner gate:
    commits `proposals i t` if `gate.accept i t = true`, else rolls back to `safeHoldCoast t`. -/
def gatedReference {N : Nat} (proposals : Fin N → Nat → Vec3)
    (leases : Fin N → SpaceTimeLease) (dMin deltaMargin : Rat)
    (gate : SnarkKillPlannerGate proposals leases dMin deltaMargin)
    (i : Fin N) (t : Nat) : Vec3 :=
  if gate.accept i t = true then
    proposals i t
  else
    (leases i).safeHoldCoast t

/-- Theorem `T_SM3a` (Correlated Planner `ρ = 1` Hard Safety Invariant Under `SNARK-Kill`):
    For ANY `N` spacecraft with a verified `DisjointLeaseSet`, ANY neural planner proposals
    (including `ρ = 1` total identical hallucination across all `N` craft!), and ANY sound
    `SnarkKillPlannerGate`, if physical tracking obeys `δ ≤ δ_margin`, then pairwise
    separation `dMin^2 ≤ distSq3 (actualPos i t) (actualPos j t)` holds for ALL `i ≠ j` and ALL `t`
    (`0` collisions). -/
theorem t_sm3_rho1_correlated_hallucination_zero_collisions {N : Nat}
    (proposals : Fin N → Nat → Vec3)
    (leases : Fin N → SpaceTimeLease)
    (actualPos : Fin N → Nat → Vec3)
    (dMin deltaMargin : Rat)
    (hdMin : (0 : Rat) ≤ dMin) (hmargin : (0 : Rat) ≤ deltaMargin)
    (hdisj : DisjointLeaseSet leases dMin deltaMargin)
    (gate : SnarkKillPlannerGate proposals leases dMin deltaMargin)
    (htrack : ∀ (i : Fin N) (t : Nat),
      distSq3 (actualPos i t) (gatedReference proposals leases dMin deltaMargin gate i t) ≤
        deltaMargin * deltaMargin) :
    ∀ (i j : Fin N), i ≠ j → ∀ (t : Nat),
      dMin * dMin ≤ distSq3 (actualPos i t) (actualPos j t) := by
  intro i j hij t
  have hcor : (dMin + 2 * deltaMargin) * (dMin + 2 * deltaMargin) ≤
      distSq3 (gatedReference proposals leases dMin deltaMargin gate i t)
              (gatedReference proposals leases dMin deltaMargin gate j t) := by
    unfold gatedReference
    cases hi : gate.accept i t <;> cases hj : gate.accept j t
    · simp only [Bool.false_eq_true, ↓reduceIte]
      exact hdisj i j hij LeaseMode.safeHold LeaseMode.safeHold t
    · simp only [Bool.false_eq_true, ↓reduceIte]
      have hclear := (gate.sound j t hj).2 i (Ne.symm hij) LeaseMode.safeHold
      rw [distSq3_symm] at hclear
      exact hclear
    · simp only [Bool.false_eq_true, ↓reduceIte]
      exact (gate.sound i t hi).2 j hij LeaseMode.safeHold
    · simp only [↓reduceIte]
      exact (gate.sound i t hi).1 j hij
  have hsep_ge : 2 * deltaMargin ≤ dMin + 2 * deltaMargin := by
    have h := rat_add_le_add_right (c := 2 * deltaMargin) hdMin
    rw [Rat.zero_add] at h
    exact h
  have hrev := t_sm1_reverse_triangle_3d
    (gatedReference proposals leases dMin deltaMargin gate i t)
    (gatedReference proposals leases dMin deltaMargin gate j t)
    (actualPos i t) (actualPos j t)
    (dMin + 2 * deltaMargin) deltaMargin
    hmargin hsep_ge hcor (htrack i t) (htrack j t)
  have hcancel : dMin + 2 * deltaMargin - 2 * deltaMargin = dMin := by grind
  rw [hcancel] at hrev
  exact hrev

/-- Theorem `T_SM3b` (Explicit Safety-Over-Liveness Contract Under `ρ = 1` Hallucination):
    When `N ≥ 2`, `0 < dMin`, and all `N` neural planners hallucinate identically (`ρ = 1`:
    `∀ i j t, proposals i t = hBad t`), EVERY sound `SnarkKillPlannerGate` achieves:
    (1) `0` collisions (`dMin^2 ≤ distSq3 (actualPos i t) (actualPos j t)`), AND
    (2) `0` accepted planner proposals (`∀ i t, gate.accept i t = false`) — explicitly trading
        planner liveness for hard collision immunity via safe-hold fallback. -/
theorem t_sm3_explicit_safety_liveness_tradeoff {N : Nat}
    (hN : 2 ≤ N)
    (hBad : Nat → Vec3)
    (proposals : Fin N → Nat → Vec3)
    (hrho1 : ∀ (i : Fin N) (t : Nat), proposals i t = hBad t)
    (leases : Fin N → SpaceTimeLease)
    (actualPos : Fin N → Nat → Vec3)
    (dMin deltaMargin : Rat)
    (hdMin : (0 : Rat) < dMin) (hmargin : (0 : Rat) ≤ deltaMargin)
    (hdisj : DisjointLeaseSet leases dMin deltaMargin)
    (gate : SnarkKillPlannerGate proposals leases dMin deltaMargin)
    (htrack : ∀ (i : Fin N) (t : Nat),
      distSq3 (actualPos i t) (gatedReference proposals leases dMin deltaMargin gate i t) ≤
        deltaMargin * deltaMargin) :
    (∀ (i j : Fin N), i ≠ j → ∀ (t : Nat),
      dMin * dMin ≤ distSq3 (actualPos i t) (actualPos j t)) ∧
    (∀ (i : Fin N) (t : Nat), gate.accept i t = false) := by
  constructor
  · exact t_sm3_rho1_correlated_hallucination_zero_collisions proposals leases actualPos
      dMin deltaMargin (Rat.le_of_lt hdMin) hmargin hdisj gate htrack
  · intro i t
    cases ha : gate.accept i t
    · rfl
    · exfalso
      -- Since N ≥ 2, pick a distinct peer j ≠ i
      have hexPeer : ∃ j : Fin N, i ≠ j := by
        by_cases hi0 : i.val = 0
        · refine ⟨⟨1, by omega⟩, ?_⟩
          intro heq
          have hv := congrArg Fin.val heq
          dsimp only at hv
          omega
        · refine ⟨⟨0, by omega⟩, ?_⟩
          intro heq
          have hv := congrArg Fin.val heq
          dsimp only at hv
          omega
      rcases hexPeer with ⟨j, hij⟩
      have hclear := (gate.sound i t ha).1 j hij
      rw [hrho1 i t, hrho1 j t] at hclear
      have hzero : distSq3 (hBad t) (hBad t) = 0 := by
        unfold distSq3 normSq3 dot3 vsub; grind
      rw [hzero] at hclear
      have hpos : (0 : Rat) < dMin + 2 * deltaMargin :=
        rat_add_pos_of_pos_of_nonneg hdMin (rat_mul_nonneg (by decide) hmargin)
      have hsq_pos : (0 : Rat) < (dMin + 2 * deltaMargin) * (dMin + 2 * deltaMargin) :=
        rat_mul_pos hpos hpos
      exact (rat_ne_of_lt (rat_lt_of_lt_of_le hsq_pos hclear)) rfl

/-- Theorem `T_SM3c` (Unguarded `ρ = 1` Hallucination Guarantees Collision):
    Without the `SNARK-Kill` envelope gate, identical `ρ = 1` proposals executed verbatim
    produce `distSq3 = 0 < dMin^2` for every pair `i ≠ j` whenever `0 < dMin`. -/
theorem t_sm3_unguarded_rho1_guarantees_collision {N : Nat}
    (hBad : Nat → Vec3)
    (actualPos : Fin N → Nat → Vec3)
    (hfollow : ∀ (i : Fin N) (t : Nat), actualPos i t = hBad t)
    (dMin : Rat) (hdMin : (0 : Rat) < dMin) :
    ∀ (i j : Fin N) (t : Nat), distSq3 (actualPos i t) (actualPos j t) < dMin * dMin := by
  intro i j t
  rw [hfollow i t, hfollow j t]
  have hzero : distSq3 (hBad t) (hBad t) = 0 := by
    unfold distSq3 normSq3 dot3 vsub; grind
  rw [hzero]
  exact rat_mul_pos hdMin hdMin

/-! ## 4. `T_SM4` — ISL Bandwidth Scaling, Thermal Break-Even & Exact `REOPEN` Ceiling -/

/-- All-to-all consensus trajectory broadcast bytes (`Θ(N^2 * B_traj)`):
    each of `N` craft broadcasts `B_traj` bytes to all `N - 1` peers. -/
def bwAllToAll (N B_traj : Nat) : Nat := N * (N - 1) * B_traj

/-- Verified-Ledger receipt publication bytes (`Θ(N * B_rec)`):
    each of `N` craft publishes one compact `SHA-256` receipt of size `B_rec`. -/
def bwLedger (N B_rec : Nat) : Nat := N * B_rec

/-- Theorem `T_SM4a` (Exact ISL Bandwidth Scaling & Compression Threshold):
    For any swarm size `N ≥ 1`, receipt size `B_rec`, trajectory size `B_traj`, and
    compression target `K : Nat`:
    `K * bwLedger N B_rec ≤ bwAllToAll N B_traj ↔ K * B_rec ≤ (N - 1) * B_traj`.
    Concrete witness: at `B_rec = 128 B`, `B_traj = 1024 B`, compression reaches `248×` at
    `N = 32` and `504×` at `N = 64` (strictly exceeding the `50×` `H_SM1b` gate). -/
theorem t_sm4_isl_bandwidth_compression_iff (N B_rec B_traj K : Nat) (hN : 1 ≤ N) :
    (K * bwLedger N B_rec ≤ bwAllToAll N B_traj ↔ K * B_rec ≤ (N - 1) * B_traj) ∧
    (248 * bwLedger 32 128 ≤ bwAllToAll 32 1024 ∧
     504 * bwLedger 64 128 ≤ bwAllToAll 64 1024) := by
  refine ⟨?_, by decide, by decide⟩
  unfold bwLedger bwAllToAll
  have hl : K * (N * B_rec) = N * (K * B_rec) := by
    rw [← Nat.mul_assoc, Nat.mul_comm K N, Nat.mul_assoc]
  have hr : N * (N - 1) * B_traj = N * ((N - 1) * B_traj) := Nat.mul_assoc N (N - 1) B_traj
  rw [hl, hr]
  have hNpos : 0 < N := by omega
  constructor
  · intro h; exact Nat.le_of_mul_le_mul_left h hNpos
  · exact Nat.mul_le_mul_left N

/-- Verified tasks per unit energy (inverse expected energy per verified task) for:
    (1) Uncheckpointed dense restart across `M` stages with per-stage SEU probability `q`:
        `vtDense = (1 - q)^M / E0`
    (2) Optimistic 100%-reliable `3×`-power Triple-Modular Redundancy (`TMR`):
        `vtTMR = 1 / (3 * E0)`
    (3) Cleaved core (`c_core` power fraction) + `SNARK-Kill` per-stage rollback (`c_rb` overhead):
        `vtSnarkKill = (1 - q) / (c_core * c_rb * E0)` -/
def vtDense (M : Nat) (q E0 : Rat) : Rat := ratPow (1 - q) M / E0
def vtTMR (E0 : Rat) : Rat := 1 / (3 * E0)
def vtSnarkKill (q cCore cRb E0 : Rat) : Rat := (1 - q) / (cCore * cRb * E0)

/-- Verified tasks per `m²` radiator area under steady-state Stefan-Boltzmann flux `qFlux = ε σ T^4 > 0`. -/
def vtPerRadiatorM2 (qFlux vtPerW : Rat) : Rat := qFlux * vtPerW

/-- Theorem `T_SM4b` (Stefan-Boltzmann Radiator-Area / Per-Watt Equivalence):
    Under any positive radiative heat-rejection flux `qFlux > 0` (`Q = qFlux * A`),
    a `γ`-fold improvement in verified tasks per Watt (`vtPerW`) holds if and only if the
    exact same `γ`-fold improvement holds in verified tasks per `m²` radiator area. -/
theorem t_sm4_radiator_watt_equivalence (qFlux gamma vtA vtB : Rat) (hq : (0 : Rat) < qFlux) :
    vtPerRadiatorM2 qFlux vtA > gamma * vtPerRadiatorM2 qFlux vtB ↔ vtA > gamma * vtB := by
  unfold vtPerRadiatorM2
  have hre : gamma * (qFlux * vtB) = qFlux * (gamma * vtB) := by grind
  rw [hre]
  constructor
  · intro h
    have h1 := Rat.mul_lt_mul_of_pos_left h (rat_inv_pos hq)
    have hne := (rat_ne_of_lt hq).symm
    rw [← Rat.mul_assoc, Rat.inv_mul_cancel _ hne, Rat.one_mul,
        ← Rat.mul_assoc, Rat.inv_mul_cancel _ hne, Rat.one_mul] at h1
    exact h1
  · intro h
    exact Rat.mul_lt_mul_of_pos_left h hq

/-- Theorem `T_SM4c` (Exact Thermal Break-Even vs `3×` TMR):
    For `E0 > 0`, `cCore > 0`, `cRb > 0`, `γ > 0`, cleaved `SNARK-Kill` strictly beats `3×` TMR
    by factor `γ` if and only if per-stage SEU probability `q < 1 - (γ * cCore * cRb) / 3`. -/
theorem t_sm4_thermal_breakeven_vs_tmr_iff (q cCore cRb E0 gamma : Rat)
    (hc : (0 : Rat) < cCore) (hr : (0 : Rat) < cRb) (hE : (0 : Rat) < E0) :
    vtSnarkKill q cCore cRb E0 > gamma * vtTMR E0 ↔ q < 1 - (gamma * cCore * cRb) / 3 := by
  unfold vtSnarkKill vtTMR
  have hden_sk : (0 : Rat) < cCore * cRb * E0 := rat_mul_pos (rat_mul_pos hc hr) hE
  have hden_tmr : (0 : Rat) < 3 * E0 := rat_mul_pos (by decide) hE
  have hEne := (rat_ne_of_lt hE).symm
  have h3ne : (3 : Rat) ≠ 0 := by decide
  have hrhs_eq : gamma * (1 / (3 * E0)) * (cCore * cRb * E0) = (gamma * cCore * cRb) / 3 := by
    rw [Rat.div_def, Rat.div_def, Rat.one_mul]
    have hinv : (3 * E0)⁻¹ = 3⁻¹ * E0⁻¹ := by
      have hm : (3 * E0) * (3⁻¹ * E0⁻¹) = 1 := by
        have hre : (3 * E0) * (3⁻¹ * E0⁻¹) = (3 * 3⁻¹) * (E0 * E0⁻¹) := by grind
        rw [hre, Rat.mul_inv_cancel 3 h3ne, Rat.mul_inv_cancel E0 hEne, Rat.mul_one]
      have hne3E := (rat_ne_of_lt hden_tmr).symm
      have hd := congrArg (fun t => (3 * E0)⁻¹ * t) hm
      rw [← Rat.mul_assoc, Rat.inv_mul_cancel _ hne3E, Rat.one_mul, Rat.mul_one] at hd
      exact hd.symm
    rw [hinv]
    have hre : gamma * (3⁻¹ * E0⁻¹) * (cCore * cRb * E0) =
        gamma * cCore * cRb * 3⁻¹ * (E0 * E0⁻¹) := by grind
    rw [hre, Rat.mul_inv_cancel E0 hEne, Rat.mul_one]
  constructor
  · intro h
    have h1 := (rat_lt_div_iff hden_sk).mp h
    rw [hrhs_eq] at h1
    have h2 := rat_sub_lt_sub_left (a := (1 : Rat)) h1
    have hcan : (1 : Rat) - (1 - q) = q := by grind
    rw [hcan] at h2
    exact h2
  · intro h
    have h1 := rat_sub_lt_sub_left (a := (1 : Rat)) h
    have hcan : (1 : Rat) - (1 - (gamma * cCore * cRb) / 3) = (gamma * cCore * cRb) / 3 := by grind
    rw [hcan] at h1
    rw [← hrhs_eq] at h1
    exact (rat_lt_div_iff hden_sk).mpr h1

/-- Theorem `T_SM4d` (Exact Thermal Break-Even vs Uncheckpointed Dense Restart):
    For `M ≥ 1`, `q < 1`, `cCore > 0`, `cRb > 0`, `E0 > 0`, `γ > 0`, cleaved `SNARK-Kill`
    strictly beats uncheckpointed dense restart by factor `γ` if and only if
    `(1 - q)^(M - 1) < 1 / (γ * cCore * cRb)`. -/
theorem t_sm4_thermal_breakeven_vs_dense_iff (M : Nat) (q cCore cRb E0 gamma : Rat)
    (hM : 1 ≤ M) (hq1 : q < 1)
    (hc : (0 : Rat) < cCore) (hr : (0 : Rat) < cRb) (hE : (0 : Rat) < E0) (hg : (0 : Rat) < gamma) :
    vtSnarkKill q cCore cRb E0 > gamma * vtDense M q E0 ↔
      ratPow (1 - q) (M - 1) < 1 / (gamma * cCore * cRb) := by
  unfold vtSnarkKill vtDense
  have h1mq_pos : (0 : Rat) < 1 - q := rat_sub_pos_iff.mpr hq1
  have hpow_split : ratPow (1 - q) M = (1 - q) * ratPow (1 - q) (M - 1) := by
    cases M with
    | zero => omega
    | succ k => rfl
  have hden_sk : (0 : Rat) < cCore * cRb * E0 := rat_mul_pos (rat_mul_pos hc hr) hE
  have hgcc : (0 : Rat) < gamma * cCore * cRb := rat_mul_pos (rat_mul_pos hg hc) hr
  have hEne := (rat_ne_of_lt hE).symm
  have h1mq_ne := (rat_ne_of_lt h1mq_pos).symm
  have hprod_eq : gamma * (ratPow (1 - q) M / E0) * (cCore * cRb * E0) =
      (1 - q) * (ratPow (1 - q) (M - 1) * (gamma * cCore * cRb)) := by
    rw [hpow_split, Rat.div_def]
    have hre : gamma * ((1 - q) * ratPow (1 - q) (M - 1) * E0⁻¹) * (cCore * cRb * E0) =
        (1 - q) * (ratPow (1 - q) (M - 1) * (gamma * cCore * cRb)) * (E0 * E0⁻¹) := by grind
    rw [hre, Rat.mul_inv_cancel E0 hEne, Rat.mul_one]
  constructor
  · intro h
    have h1 := (rat_lt_div_iff hden_sk).mp h
    rw [hprod_eq] at h1
    have h2 := Rat.mul_lt_mul_of_pos_left h1 (rat_inv_pos h1mq_pos)
    rw [← Rat.mul_assoc, Rat.inv_mul_cancel _ h1mq_ne, Rat.one_mul] at h2
    exact (rat_lt_div_iff hgcc).mpr h2
  · intro h
    have h1 := (rat_lt_div_iff hgcc).mp h
    have h2 := Rat.mul_lt_mul_of_pos_left h1 h1mq_pos
    rw [Rat.mul_one] at h2
    rw [← hprod_eq] at h2
    exact (rat_lt_div_iff hden_sk).mpr h2

/-- Theorem `T_SM4e` (Two-Sided SEU Break-Even Window & Audited-Parameter Three-Regime Witness):
    Using the audited cleaved-core / rollback parameter anchor (`cCore = 1/2` cleaved core, `cRb = 21/20`
    5% rollback+SHA-256 overhead, `M = 16` checkpoint stages, `γ = 2` break-even target, `E0 = 1`):
    (1) **Zero-SEU regime (`q = 0`):** Cleaved core alone gives `40/21 ≈ 1.905× < 2×` dense
        (honest lower wall: needs SEU checkpointing advantage to clear `2×`).
    (2) **Realistic SAA SEU regime (`q = 1/100`):** Cleaved `SNARK-Kill` simultaneously achieves
        **`> 2×`** over uncheckpointed dense restart AND **`> 2×`** over `3×` TMR (proved via
        `rat_bernoulli_upper` without power expansion!).
    (3) **Extreme SEU thrashing regime (`q = 7/10`):** Rollback thrashing drops below `2×` TMR
        (honest upper 2×-gate wall: cleaved SNARK-Kill drops below 2× TMR when `q ≥ 13/20 = 0.65`; literal 1× TMR overtake occurs at `q ≥ 33/40 = 0.825`). -/
theorem t_sm4_two_sided_seu_window_and_witness :
    (¬ (vtSnarkKill 0 (1/2) (21/20) 1 > 2 * vtDense 16 0 1)) ∧
    (vtSnarkKill (1/100) (1/2) (21/20) 1 > 2 * vtDense 16 (1/100) 1 ∧
     vtSnarkKill (1/100) (1/2) (21/20) 1 > 2 * vtTMR 1) ∧
    (¬ (vtSnarkKill (7/10) (1/2) (21/20) 1 > 2 * vtTMR 1)) := by
  have hc : (0 : Rat) < 1/2 := rat_div_pos (by decide) (by decide)
  have hr : (0 : Rat) < 21/20 := rat_div_pos (by decide) (by decide)
  have hE : (0 : Rat) < 1 := by decide
  have hg : (0 : Rat) < 2 := by decide
  have h2cc : (2 : Rat) * (1/2) * (21/20) = 21/20 := by grind
  refine ⟨?_, ⟨?_, ?_⟩, ?_⟩
  · -- Regime 1: q = 0 fails > 2x dense
    rw [t_sm4_thermal_breakeven_vs_dense_iff 16 0 (1/2) (21/20) 1 2 (by decide) (by decide) hc hr hE hg]
    have hpow1 : ratPow (1 - 0) (16 - 1) = 1 := by
      have hsub : (1 : Rat) - 0 = 1 := by grind
      rw [hsub]
      have hall : ∀ k : Nat, ratPow (1 : Rat) k = 1 := fun k => by
        induction k with
        | zero => rfl
        | succ m ih => unfold ratPow; rw [ih, Rat.mul_one]
      exact hall 15
    rw [hpow1, h2cc]
    intro hlt
    have hge : (1 : Rat) / (21/20) ≤ 1 := by
      rw [rat_div_le_iff hr, Rat.one_mul, ← rat_div_one (1 : Rat)]
      change ((1 : Nat) : Rat) / ((1 : Nat) : Rat) ≤ ((21 : Nat) : Rat) / ((20 : Nat) : Rat)
      exact rat_div_le_div_nat (by decide) (by decide) (by decide)
    exact (rat_ne_of_lt (rat_lt_of_lt_of_le hlt hge)) rfl
  · -- Regime 2a: q = 1/100 beats 2x dense via Bernoulli upper bound!
    have hq0 : (0 : Rat) ≤ 1/100 := Rat.le_of_lt (rat_div_pos (by decide) (by decide))
    have hq1 : (1/100 : Rat) < 1 := by
      conv => rhs; rw [← rat_div_one (1 : Rat)]
      change ((1 : Nat) : Rat) / ((100 : Nat) : Rat) < ((1 : Nat) : Rat) / ((1 : Nat) : Rat)
      exact rat_div_lt_div_nat (by decide) (by decide) (by decide)
    rw [t_sm4_thermal_breakeven_vs_dense_iff 16 (1/100) (1/2) (21/20) 1 2 (by decide) hq1 hc hr hE hg]
    rw [h2cc]
    have hbu := rat_bernoulli_upper hq0 (Rat.le_of_lt hq1) 15
    have hden_b : (0 : Rat) < 1 + ((15 : Nat) : Rat) * (1/100) :=
      rat_add_pos_of_pos_of_nonneg (by decide) (rat_mul_nonneg (nat_cast_nonneg 15) hq0)
    have hle1 : ratPow (1 - 1/100) 15 ≤ 1 / (1 + ((15 : Nat) : Rat) * (1/100)) :=
      (rat_le_div_iff hden_b).mpr hbu
    have hlt2 : 1 / (1 + ((15 : Nat) : Rat) * (1/100)) < 1 / (21/20) := by
      rw [rat_div_lt_iff hden_b, Rat.div_def, Rat.one_mul,
          Rat.mul_comm (21/20 : Rat)⁻¹, ← Rat.div_def, rat_lt_div_iff hr]
      have h15 : ((15 : Nat) : Rat) = 15 := rfl
      rw [h15]
      have hl : (1 : Rat) * (21/20) = ((21 : Nat) : Rat) / ((20 : Nat) : Rat) := by grind
      have hr2 : (1 : Rat) + 15 * (1/100) = ((115 : Nat) : Rat) / ((100 : Nat) : Rat) := by grind
      rw [hl, hr2]
      exact rat_div_lt_div_nat (a := 21) (b := 20) (c := 115) (d := 100) (by decide) (by decide) (by decide)
    exact rat_lt_of_le_of_lt hle1 hlt2
  · -- Regime 2b: q = 1/100 beats 2x TMR
    rw [t_sm4_thermal_breakeven_vs_tmr_iff (1/100) (1/2) (21/20) 1 2 hc hr hE]
    have hrhs : (1 : Rat) - 2 * (1/2) * (21/20) / 3 = ((13 : Nat) : Rat) / ((20 : Nat) : Rat) := by grind
    rw [hrhs]
    change ((1 : Nat) : Rat) / ((100 : Nat) : Rat) < ((13 : Nat) : Rat) / ((20 : Nat) : Rat)
    exact rat_div_lt_div_nat (a := 1) (b := 100) (c := 13) (d := 20) (by decide) (by decide) (by decide)
  · -- Regime 3: q = 7/10 fails > 2x TMR
    rw [t_sm4_thermal_breakeven_vs_tmr_iff (7/10) (1/2) (21/20) 1 2 hc hr hE]
    have hrhs : (1 : Rat) - 2 * (1/2) * (21/20) / 3 = ((13 : Nat) : Rat) / ((20 : Nat) : Rat) := by grind
    rw [hrhs]
    intro hlt
    have hge : ((13 : Nat) : Rat) / ((20 : Nat) : Rat) ≤ ((7 : Nat) : Rat) / ((10 : Nat) : Rat) :=
      rat_div_le_div_nat (a := 13) (b := 20) (c := 7) (d := 10) (by decide) (by decide) (by decide)
    exact (rat_ne_of_lt (rat_lt_of_lt_of_le hlt hge)) rfl

/-- Expected ISL bytes per multi-hop handoff under receipt-only rollup (`B_rec`) with
    anomaly-triggered cold-KV `REOPEN` probability `pReopen` (`B_kv` cold-KV bytes). -/
def effectiveIslBytes (B_rec B_kv pReopen : Rat) : Rat := B_rec + pReopen * B_kv

/-- Exact `REOPEN` crossover ceiling `p_reopen*(B_rec, B_kv, C_min)` for achieving compression
    factor `≥ C_min` vs raw-KV migration. -/
def pReopenCeiling (B_rec B_kv C_min : Rat) : Rat := (B_kv - C_min * B_rec) / (C_min * B_kv)

/-- Exact optical ISL link-saturation `REOPEN` ceiling `(C_link - B_rec) / B_kv`. -/
def pReopenSatWall (B_rec B_kv C_link : Rat) : Rat := (C_link - B_rec) / B_kv

/-- Theorem `T_SM4f` (Exact `REOPEN` Compression Ceiling & Optical ISL Saturation Wall):
    For `0 < B_kv` and `0 < C_min`:
    (1) Receipt rollup achieves compression `≥ C_min` (`C_min * B_eff ≤ B_kv`) if and only if
        `pReopen ≤ pReopenCeiling B_rec B_kv C_min`.
    (2) Effective handoff volume stays within optical link capacity `C_link` (`B_eff ≤ C_link`)
        if and only if `pReopen ≤ pReopenSatWall B_rec B_kv C_link`.
        Strictly above `pReopenSatWall`, `REOPEN` traffic saturates the ISL link. -/
theorem t_sm4_reopen_compression_and_saturation_iff (B_rec B_kv C_min C_link pReopen : Rat)
    (hkv : (0 : Rat) < B_kv) (hC : (0 : Rat) < C_min) :
    (C_min * effectiveIslBytes B_rec B_kv pReopen ≤ B_kv ↔
      pReopen ≤ pReopenCeiling B_rec B_kv C_min) ∧
    (effectiveIslBytes B_rec B_kv pReopen ≤ C_link ↔
      pReopen ≤ pReopenSatWall B_rec B_kv C_link) := by
  unfold effectiveIslBytes pReopenCeiling pReopenSatWall
  have hden : (0 : Rat) < C_min * B_kv := rat_mul_pos hC hkv
  constructor
  · constructor
    · intro h
      apply (rat_le_div_iff hden).mpr
      have h1 := rat_add_le_add_right (c := -(C_min * B_rec)) h
      have hl : C_min * (B_rec + pReopen * B_kv) + -(C_min * B_rec) = pReopen * (C_min * B_kv) := by grind
      have hr : B_kv + -(C_min * B_rec) = B_kv - C_min * B_rec := by grind
      rw [hl, hr] at h1
      exact h1
    · intro h
      have h1 := (rat_le_div_iff hden).mp h
      have h2 := rat_add_le_add_right (c := C_min * B_rec) h1
      have hl : pReopen * (C_min * B_kv) + C_min * B_rec = C_min * (B_rec + pReopen * B_kv) := by grind
      have hr : B_kv - C_min * B_rec + C_min * B_rec = B_kv := by grind
      rw [hl, hr] at h2
      exact h2
  · constructor
    · intro h
      apply (rat_le_div_iff hkv).mpr
      have h1 := rat_add_le_add_right (c := -B_rec) h
      have hl : B_rec + pReopen * B_kv + -B_rec = pReopen * B_kv := by grind
      have hr : C_link + -B_rec = C_link - B_rec := by grind
      rw [hl, hr] at h1
      exact h1
    · intro h
      have h1 := (rat_le_div_iff hkv).mp h
      have h2 := rat_add_le_add_right (c := B_rec) h1
      have hl : pReopen * B_kv + B_rec = B_rec + pReopen * B_kv := by grind
      have hr : C_link - B_rec + B_rec = C_link := by grind
      rw [hl, hr] at h2
      exact h2

/-! ## 5. `T_SM5` — Constructive Wall `#2` Physical Counterexample (Sharp Boundary `δ_crit = δ_margin`) -/

/-- Free-algebra ideal collision-resistant digest type (constructive CRH witness, zero axioms). -/
inductive IdealDigest where
  | genesis
  | step (prev : IdealDigest) (payload : OrbitalLeasePayload)
  | fin (tip : IdealDigest) (len : Nat)
  deriving DecidableEq, Repr

/-- Theorem `T_SM5a` (Constructive Ideal `{CRH}` Witness — Zero Axioms):
    `IdealDigest.step` and `IdealDigest.fin` satisfy `CollisionResistant2` constructively,
    proving the `{CRH}` assumptions in `T_SM2` are non-vacuous. -/
theorem t_sm5_ideal_crh_instance :
    CollisionResistant2 IdealDigest.step ∧ CollisionResistant2 IdealDigest.fin := by
  constructor
  · intro a1 b1 a2 b2 h; injection h with h1 h2; exact ⟨h1, h2⟩
  · intro a1 b1 a2 b2 h; injection h with h1 h2; exact ⟨h1, h2⟩

/-- Theorem `T_SM5b` (Constructive Wall `#2` Concrete Orbital Collision Counterexample):
    At `AI1`-scale keep-out `dMin = 100 m`, `δ_margin = 10 m` (corridor separation `120 m`):
    EVEN WITH:
    (1) an ideal proven-`CollisionResistant2` Verified Ledger (`IdealDigest.step`, `IdealDigest.fin`),
    (2) a valid verified receipt committed with zero forgery and `0` hash collisions,
    (3) a valid cross-mode `DisjointLeaseSet` with clearance `120 = 100 + 2 * 10`,
    a single craft suffering a `+25 m` physical stuck-thruster / IMU bias (`δ_phys = 25 > 10`)
    produces physical separation `distSq3 = 9025 < 10000 = dMin^2` (STRICT COLLISION). -/
theorem t_sm5_wall2_concrete_collision_witness :
    ∃ (leases : Fin 2 → SpaceTimeLease)
      (actualPos : Fin 2 → Nat → Vec3)
      (st0 : OrbitalLedgerState IdealDigest)
      (receipt : OrbitalReceipt IdealDigest),
      CollisionResistant2 IdealDigest.step ∧
      CollisionResistant2 IdealDigest.fin ∧
      (applyOrbitalReceipt IdealDigest.step IdealDigest.fin IdealDigest.genesis st0 receipt).activeEpoch = 2 ∧
      DisjointLeaseSet leases 100 10 ∧
      distSq3 (actualPos ⟨0, by decide⟩ 0) (leaseReference (leases ⟨0, by decide⟩) (fun _ => false) 0) = 625 ∧
      distSq3 (actualPos ⟨1, by decide⟩ 0) (leaseReference (leases ⟨1, by decide⟩) (fun _ => false) 0) = 0 ∧
      distSq3 (actualPos ⟨0, by decide⟩ 0) (actualPos ⟨1, by decide⟩ 0) < (100 : Rat) * 100 := by
  let pInit : OrbitalLeasePayload := ⟨0, 1, 1, 1⟩
  let pLease : OrbitalLeasePayload := ⟨0, 2, 2, 2⟩
  let st0 : OrbitalLedgerState IdealDigest := ⟨[pInit], pInit, 1, some 1, []⟩
  let receipt : OrbitalReceipt IdealDigest :=
    { parentTip := domainSeparatedTip IdealDigest.step IdealDigest.fin IdealDigest.genesis [pInit]
      proposedPayload := pLease
      claimedNewTip := domainSeparatedTip IdealDigest.step IdealDigest.fin IdealDigest.genesis [pInit, pLease]
      receiptEpoch := 2
      envelopeVerified := true
      proofId := 2 }
  let lease0 : SpaceTimeLease :=
    ⟨2, 0, fun _ => ⟨0, 0, 0⟩, fun _ => ⟨0, 0, 0⟩, 1000, 10⟩
  let lease1 : SpaceTimeLease :=
    ⟨2, 1, fun _ => ⟨120, 0, 0⟩, fun _ => ⟨120, 0, 0⟩, 1000, 10⟩
  let leases : Fin 2 → SpaceTimeLease := fun i => if i.val = 0 then lease0 else lease1
  let actualPos : Fin 2 → Nat → Vec3 := fun i _ =>
    if i.val = 0 then ⟨25, 0, 0⟩ else ⟨120, 0, 0⟩
  refine ⟨leases, actualPos, st0, receipt, t_sm5_ideal_crh_instance.1, t_sm5_ideal_crh_instance.2, ?_, ?_, ?_, ?_, ?_⟩
  · unfold applyOrbitalReceipt
    simp [st0, receipt, pInit, pLease]
  · intro i j hij m1 m2 t
    have hi : i = ⟨0, by decide⟩ ∨ i = ⟨1, by decide⟩ := by
      cases i with | mk v hv => match v with | 0 => exact Or.inl rfl | 1 => exact Or.inr rfl | _ + 2 => omega
    have hj : j = ⟨0, by decide⟩ ∨ j = ⟨1, by decide⟩ := by
      cases j with | mk v hv => match v with | 0 => exact Or.inl rfl | 1 => exact Or.inr rfl | _ + 2 => omega
    rcases hi with rfl | rfl <;> rcases hj with rfl | rfl
    · exact absurd rfl hij
    · cases m1 <;> cases m2 <;> simp [leases, leaseModeRef, lease0, lease1, distSq3, normSq3, dot3, vsub]
      all_goals
        have h1 : (100 + 2 * 10 : Rat) * (100 + 2 * 10) =
            (0 - 120) * (0 - 120) + (0 - 0) * (0 - 0) + (0 - 0) * (0 - 0) := by grind
        rw [h1]; exact Rat.le_refl
    · cases m1 <;> cases m2 <;> simp [leases, leaseModeRef, lease0, lease1, distSq3, normSq3, dot3, vsub]
      all_goals
        have h1 : (100 + 2 * 10 : Rat) * (100 + 2 * 10) =
            (120 - 0) * (120 - 0) + (0 - 0) * (0 - 0) + (0 - 0) * (0 - 0) := by grind
        rw [h1]; exact Rat.le_refl
    · exact absurd rfl hij
  · simp [actualPos, leases, leaseReference, lease0, distSq3, normSq3, dot3, vsub]
    grind
  · simp [actualPos, leases, leaseReference, lease1, distSq3, normSq3, dot3, vsub]
    grind
  · simp [actualPos, distSq3, normSq3, dot3, vsub]
    have hl : (25 - 120 : Rat) * (25 - 120) + (0 - 0) * (0 - 0) + (0 - 0) * (0 - 0) = ((9025 : Nat) : Rat) := by grind
    have hr : (100 : Rat) * 100 = ((10000 : Nat) : Rat) := by grind
    rw [hl, hr]
    exact Rat.natCast_lt_natCast.mpr (by decide)

/-- Theorem `T_SM5c` (Sharp Wall `#2` Physical Boundary `δ_crit = δ_margin` for All Parameters):
    For EVERY `dMin > 0`, EVERY `δ_margin ≥ 0`, and EVERY arbitrarily small margin excess `ε > 0`,
    there exist an actual physical bias `δ_act` strictly above `δ_margin` (`δ_margin < δ_act ≤ δ_margin + ε`),
    a valid cross-mode `DisjointLeaseSet` at exact clearance `dMin + 2 * δ_margin`, and physical
    positions tracking within `δ_act` that suffer strict collision `distSq3 < dMin^2`.
    Hence `inf {δ : collision possible} = δ_margin` is exact and unimprovable by software. -/
theorem t_sm5_wall2_sharp_threshold_general (dMin deltaMargin eps : Rat)
    (hdMin : (0 : Rat) < dMin) (hmargin : (0 : Rat) ≤ deltaMargin) (heps : (0 : Rat) < eps) :
    ∃ (deltaAct : Rat) (leases : Fin 2 → SpaceTimeLease) (actualPos : Fin 2 → Nat → Vec3),
      (0 : Rat) < deltaAct ∧
      deltaMargin < deltaAct ∧
      deltaAct ≤ deltaMargin + eps ∧
      DisjointLeaseSet leases dMin deltaMargin ∧
      (∀ i : Fin 2, distSq3 (actualPos i 0) (leaseReference (leases i) (fun _ => false) 0) =
        deltaAct * deltaAct) ∧
      distSq3 (actualPos ⟨0, by decide⟩ 0) (actualPos ⟨1, by decide⟩ 0) < dMin * dMin := by
  let dSep := dMin + 2 * deltaMargin
  let epsAct : Rat := if eps < dMin / 2 then eps else dMin / 2
  have hepsAct_pos : (0 : Rat) < epsAct := by
    by_cases h : eps < dMin / 2
    · simp only [epsAct, h, ↓reduceIte]; exact heps
    · simp only [epsAct, h, ↓reduceIte]; exact rat_div_pos hdMin (by decide)
  have hepsAct_le_eps : epsAct ≤ eps := by
    by_cases h : eps < dMin / 2
    · simp only [epsAct, h, ↓reduceIte]; exact Rat.le_refl
    · simp only [epsAct, h, ↓reduceIte]
      cases Rat.le_total (a := dMin / 2) (b := eps) with
      | inl hle => exact hle
      | inr hge =>
        by_cases heq : eps = dMin / 2
        · rw [heq]; exact Rat.le_refl
        · exact absurd (Rat.lt_iff_le_and_ne.mpr ⟨hge, heq⟩) h
  have hepsAct_le_half : epsAct ≤ dMin / 2 := by
    by_cases h : eps < dMin / 2
    · simp only [epsAct, h, ↓reduceIte]; exact Rat.le_of_lt h
    · simp only [epsAct, h, ↓reduceIte]; exact Rat.le_refl
  let deltaAct : Rat := deltaMargin + epsAct
  let lease0 : SpaceTimeLease :=
    ⟨1, 0, fun _ => ⟨0, 0, 0⟩, fun _ => ⟨0, 0, 0⟩, 1000, deltaMargin⟩
  let lease1 : SpaceTimeLease :=
    ⟨1, 1, fun _ => ⟨dSep, 0, 0⟩, fun _ => ⟨dSep, 0, 0⟩, 1000, deltaMargin⟩
  let leases : Fin 2 → SpaceTimeLease := fun i => if i.val = 0 then lease0 else lease1
  let actualPos : Fin 2 → Nat → Vec3 := fun i _ =>
    if i.val = 0 then ⟨deltaAct, 0, 0⟩ else ⟨dSep - deltaAct, 0, 0⟩
  refine ⟨deltaAct, leases, actualPos, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · have h := rat_add_lt_add_left (c := deltaMargin) hepsAct_pos
    rw [Rat.add_zero] at h
    exact rat_lt_of_le_of_lt hmargin h
  · have h := rat_add_lt_add_left (c := deltaMargin) hepsAct_pos
    rw [Rat.add_zero] at h
    exact h
  · exact rat_add_le_add_left hepsAct_le_eps
  · intro i j hij m1 m2 t
    have hi : i = ⟨0, by decide⟩ ∨ i = ⟨1, by decide⟩ := by
      cases i with | mk v hv => match v with | 0 => exact Or.inl rfl | 1 => exact Or.inr rfl | _ + 2 => omega
    have hj : j = ⟨0, by decide⟩ ∨ j = ⟨1, by decide⟩ := by
      cases j with | mk v hv => match v with | 0 => exact Or.inl rfl | 1 => exact Or.inr rfl | _ + 2 => omega
    rcases hi with rfl | rfl <;> rcases hj with rfl | rfl
    · exact absurd rfl hij
    · cases m1 <;> cases m2 <;>
        simp [leases, leaseModeRef, lease0, lease1, distSq3, normSq3, dot3, vsub, dSep]
      all_goals
        have hsq : (0 - (dMin + 2 * deltaMargin)) * (0 - (dMin + 2 * deltaMargin)) +
            (0 - 0) * (0 - 0) + (0 - 0) * (0 - 0) =
            (dMin + 2 * deltaMargin) * (dMin + 2 * deltaMargin) := by grind
        rw [hsq]; exact Rat.le_refl
    · cases m1 <;> cases m2 <;>
        simp [leases, leaseModeRef, lease0, lease1, distSq3, normSq3, dot3, vsub, dSep]
      all_goals
        have hsq : (dMin + 2 * deltaMargin - 0) * (dMin + 2 * deltaMargin - 0) +
            (0 - 0) * (0 - 0) + (0 - 0) * (0 - 0) =
            (dMin + 2 * deltaMargin) * (dMin + 2 * deltaMargin) := by grind
        rw [hsq]; exact Rat.le_refl
    · exact absurd rfl hij
  · intro i
    have hi : i = ⟨0, by decide⟩ ∨ i = ⟨1, by decide⟩ := by
      cases i with | mk v hv => match v with | 0 => exact Or.inl rfl | 1 => exact Or.inr rfl | _ + 2 => omega
    rcases hi with rfl | rfl
    · simp [actualPos, leases, leaseReference, lease0, distSq3, normSq3, dot3, vsub]
      grind
    · simp [actualPos, leases, leaseReference, lease1, distSq3, normSq3, dot3, vsub]
      grind
  · have hdist : distSq3 (actualPos ⟨0, by decide⟩ 0) (actualPos ⟨1, by decide⟩ 0) =
        (dMin - 2 * epsAct) * (dMin - 2 * epsAct) := by
      simp [actualPos, distSq3, normSq3, dot3, vsub, dSep, deltaAct]
      grind
    rw [hdist]
    have h2le : 2 * epsAct ≤ dMin := by
      have h1 := (rat_le_div_iff (by decide : (0 : Rat) < 2)).mp hepsAct_le_half
      rw [Rat.mul_comm] at h1
      exact h1
    have hnonneg : (0 : Rat) ≤ dMin - 2 * epsAct := rat_sub_nonneg_iff.mpr h2le
    have h2pos : (0 : Rat) < 2 * epsAct := rat_mul_pos (by decide) hepsAct_pos
    have hlt : dMin - 2 * epsAct < dMin := by
      have h := rat_add_lt_add_left (c := dMin - 2 * epsAct) h2pos
      have hl : dMin - 2 * epsAct + 0 = dMin - 2 * epsAct := by grind
      have hr : dMin - 2 * epsAct + 2 * epsAct = dMin := by grind
      rw [hl, hr] at h
      exact h
    exact rat_sq_lt_sq_of_nonneg hnonneg hlt

end OrbitalVerifiedLedger
