/-!
# Zero-IP Coalition Cooperation Model up to the 1/rho Upper Bound

Pure Lean 4.36.0 core formalization (zero external dependencies, zero unfinished holes, zero custom postulates),
verified via `lake clean && lake build`, `lake env leanchecker CoalitionCoop`,
and `CheckAxioms.lean`.

Summary of proved theorems:
  - **(T1) Coalition Saturation, 1/rho Upper Bound, (1-eps) Threshold, Clone Dilution, & Bloc Bridge:**
    * `t1_nEff_lt_inv_rho`: `N_eff(M, rho) = M / (1 + (M - 1) * rho) < 1 / rho` for `M ≥ 1, 0 < rho < 1`.
    * `t1_nEff_eq_one_at_rho_one`: `N_eff(M, 1) = 1` (complete correlation collapse).
    * `t1_capture_ratio_exact`: `N_eff(M, rho) / (1 / rho) = (M * rho) / (1 + (M - 1) * rho) < 1`.
    * `t1_capture_threshold_iff`: exact equivalence
      `1 - eps ≤ captureRatio M rho ↔ ((1 - eps) * (1 - rho)) / (eps * rho) ≤ M`.
    * `t1_capture_threshold_exists`: constructive finite integer `M_eps : Nat` capturing `≥ 1 - eps` of `1 / rho`.
    * `t1_clone_dilution_strict_lt`: `B` base architectures × `c ≥ 2` clones (`rho_clone > rho_cross`)
      yield strictly lower `N_eff` than `B * c` genuinely diverse architectures.
    * `t1_clone_ceiling_strict_lt`: for all `c ≥ 1`, `N_eff_clone < cloneCeiling < 1 / rho_cross`.
    * `t1_concrete_six_vs_fifty_clones`: concrete witness proving infinite clones of `6` base families
      at `(rho_cross = 0.15, rho_clone = 0.85)` stay strictly below `M = 12` genuinely diverse labs.
    * `t1_bridge_strict_sandwich`: for `0 < gamma < 1`, the `3+3` Thin CVE Bridge strictly improves
      over the `3+3` split while staying strictly below the full `M = 6` diverse coalition.
  - **(T2) Repeated-Game SPNE Basin Expansion via Zero-IP Sharing & ZK-Receipt Reciprocity:**
    * `t2_spneHolds_iff_present_value`: exact equivalence `u_D * (1 - delta) ≤ u_C ↔ u_D ≤ u_C / (1 - delta)`.
    * `t2_spne_iff_deltaStarConstG`: exact SPNE equivalence for fixed temptation `g_def > 0`.
    * `t2_zero_ip_strictly_expands_basin_constG`: `0 < delta*(0) < delta*(c_ip) < 1` for `0 < c_ip < Delta_R - c_share`.
    * `t2_spne_iff_deltaStarSavedIp`: exact SPNE equivalence when defecting avoids paying `c_ip`.
    * `t2_zero_ip_strictly_expands_basin_savedIp`: `delta*_saved(0) < delta*_saved(c_ip)` for all `c_ip > 0`.
    * `t2_high_ip_cost_total_collapse`: whenever `c_ip ≥ Delta_R - c_share`, cooperation fails SPNE for
      EVERY discount factor `delta < 1` (total equilibrium collapse).
    * `t2_strict_basin_separation_witness`: constructive `delta ∈ (0, 1)` where zero-IP (`c_ip = 0`)
      is an SPNE while IP-leaking (`c_ip > 0`) collapses into defection.
    * `t2_zk_receipt_lowers_threshold`: lowering temptation from `g_open` to `g_zk < g_open`
      strictly expands the SPNE discount-factor basin.
  - **(T3) Local Read-Only Conformal Poison-Rejection Safety Bound & Zero Weight Mutation:**
    * `t3_read_only_zero_mutation`: any arbitrarily adversarial read-only detector leaves host weights
      and forward outputs identically unchanged (`0` weight mutation, `0` model steering).
    * `t3_conformal_fpCount_le`: exact finite-sample combinatorial bound `fpCount L k ≤ L.length - k`
      for ANY rational score list `L` (arbitrary ties, arbitrary Byzantine scores).
    * `t3_conformal_fpr_bound`: exact exchangeable benign false-positive rate
      `FPR(d, xs, k) ≤ (n + 1 - k) / (n + 1)` for ANY adversarial detector `d : X → Rat`.
    * `t3_conformal_fpr_tight_general`: general exact tightness theorem proving equality
      `(n + 1 - k) / (n + 1)` on strictly increasing benign scores for ALL `n` and `k ≤ n + 1`.
    * `t3_conformal_fpr_tight_witness`: concrete specialization `(n = 199, k = 196) → 4 / 200 = 1 / 50`.
    * `t3_byzantine_ensemble_conformal_safety`: even if ALL `M` external coalition contributors are
      Byzantine, joint local read-only conformal calibration preserves `FPR ≤ (n + 1 - k) / (n + 1)`
      AND strictly zero host weight mutation.
-/

namespace CoalitionCoop

/-! ## 0. Pure Lean 4.36.0 `Rat` Order and Algebraic Helpers -/

private theorem rat_le_of_lt {a b : Rat} (h : a < b) : a ≤ b := Rat.le_of_lt h

private theorem rat_ne_of_lt {a b : Rat} (h : a < b) : a ≠ b :=
  (Rat.lt_iff_le_and_ne.mp h).2

private theorem rat_ne_of_gt {a b : Rat} (h : b < a) : a ≠ b :=
  fun heq => rat_ne_of_lt h heq.symm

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

private theorem rat_add_le_add_right {a b c : Rat} (h : a ≤ b) : a + c ≤ b + c := by
  rw [Rat.add_comm a c, Rat.add_comm b c]
  exact Rat.add_le_add_left.mpr h

private theorem rat_add_le_add {a b c d : Rat} (hab : a ≤ b) (hcd : c ≤ d) :
    a + c ≤ b + d :=
  Rat.le_trans (rat_add_le_add_right hab) (Rat.add_le_add_left.mpr hcd)

private theorem rat_add_lt_add_left {a b c : Rat} (h : a < b) : c + a < c + b := by
  rw [Rat.lt_iff_le_and_ne] at h ⊢
  refine ⟨Rat.add_le_add_left.mpr h.1, ?_⟩
  intro heq
  exact h.2 (by grind)

private theorem rat_add_lt_add_right {a b c : Rat} (h : a < b) : a + c < b + c := by
  rw [Rat.add_comm a c, Rat.add_comm b c]
  exact rat_add_lt_add_left h

private theorem rat_add_pos_of_pos_of_nonneg {a b : Rat} (ha : (0 : Rat) < a) (hb : (0 : Rat) ≤ b) :
    (0 : Rat) < a + b := by
  have h1 : a + 0 ≤ a + b := Rat.add_le_add_left.mpr hb
  rw [Rat.add_zero] at h1
  exact rat_lt_of_lt_of_le ha h1

private theorem rat_add_pos_of_nonneg_of_pos {a b : Rat} (ha : (0 : Rat) ≤ a) (hb : (0 : Rat) < b) :
    (0 : Rat) < a + b := by
  rw [Rat.add_comm]
  exact rat_add_pos_of_pos_of_nonneg hb ha

private theorem rat_add_nonneg {a b : Rat} (ha : (0 : Rat) ≤ a) (hb : (0 : Rat) ≤ b) :
    (0 : Rat) ≤ a + b := by
  have h := rat_add_le_add ha hb
  simpa only [Rat.zero_add] using h

private theorem rat_sub_nonneg_of_le {a b : Rat} (h : a ≤ b) : (0 : Rat) ≤ b - a := by
  have h1 := rat_add_le_add_right (c := -a) h
  simpa [Rat.add_neg_cancel, Rat.sub_eq_add_neg] using h1

private theorem rat_le_of_sub_nonneg {a b : Rat} (h : (0 : Rat) ≤ b - a) : a ≤ b := by
  have h1 := rat_add_le_add_right (c := a) h
  have hr : b - a + a = b := by grind
  rw [Rat.zero_add, hr] at h1
  exact h1

private theorem rat_sub_pos_of_lt {a b : Rat} (h : a < b) : (0 : Rat) < b - a := by
  have h1 := rat_add_lt_add_right (c := -a) h
  simpa [Rat.add_neg_cancel, Rat.sub_eq_add_neg] using h1

private theorem rat_lt_of_sub_pos {a b : Rat} (h : (0 : Rat) < b - a) : a < b := by
  have h1 := rat_add_lt_add_right (c := a) h
  have hr : b - a + a = b := by grind
  rw [Rat.zero_add, hr] at h1
  exact h1

private theorem rat_mul_nonneg {a b : Rat} (ha : (0 : Rat) ≤ a) (hb : (0 : Rat) ≤ b) :
    (0 : Rat) ≤ a * b := by
  have h := Rat.mul_le_mul_of_nonneg_left hb ha
  simpa only [Rat.mul_zero] using h

private theorem rat_mul_le_mul_of_nonneg_right {a b c : Rat} (hab : a ≤ b) (hc : (0 : Rat) ≤ c) :
    a * c ≤ b * c := by
  rw [Rat.mul_comm a c, Rat.mul_comm b c]
  exact Rat.mul_le_mul_of_nonneg_left hab hc

private theorem rat_mul_pos {a b : Rat} (ha : (0 : Rat) < a) (hb : (0 : Rat) < b) :
    (0 : Rat) < a * b := by
  rw [Rat.lt_iff_le_and_ne]
  refine ⟨rat_mul_nonneg (rat_le_of_lt ha) (rat_le_of_lt hb), ?_⟩
  intro heq
  have hne_a : a ≠ 0 := rat_ne_of_gt ha
  have hne_b : b ≠ 0 := rat_ne_of_gt hb
  have h1 := congrArg (fun t => a⁻¹ * t) heq.symm
  rw [← Rat.mul_assoc, Rat.inv_mul_cancel a hne_a, Rat.one_mul, Rat.mul_zero] at h1
  exact hne_b h1

private theorem rat_mul_lt_mul_of_pos_left {a b c : Rat} (hab : a < b) (hc : (0 : Rat) < c) :
    c * a < c * b := by
  have hprod : (0 : Rat) < c * (b - a) := rat_mul_pos hc (rat_sub_pos_of_lt hab)
  have heq : c * (b - a) = c * b - c * a := by grind
  rw [heq] at hprod
  exact rat_lt_of_sub_pos hprod

private theorem rat_mul_lt_mul_of_pos_right {a b c : Rat} (hab : a < b) (hc : (0 : Rat) < c) :
    a * c < b * c := by
  rw [Rat.mul_comm a c, Rat.mul_comm b c]
  exact rat_mul_lt_mul_of_pos_left hab hc

private theorem rat_inv_pos {a : Rat} (ha : (0 : Rat) < a) : (0 : Rat) < a⁻¹ := by
  have hne : a ≠ 0 := rat_ne_of_gt ha
  cases @Rat.le_total (0 : Rat) a⁻¹ with
  | inl hge =>
    rw [Rat.lt_iff_le_and_ne]
    refine ⟨hge, ?_⟩
    intro heq
    have h1 := Rat.mul_inv_cancel a hne
    rw [← heq, Rat.mul_zero] at h1
    exact (by decide : (0 : Rat) ≠ 1) h1
  | inr hle =>
    have hmul : a * a⁻¹ ≤ a * 0 := Rat.mul_le_mul_of_nonneg_left hle (rat_le_of_lt ha)
    rw [Rat.mul_inv_cancel a hne, Rat.mul_zero] at hmul
    exact absurd hmul (by decide : ¬ ((1 : Rat) ≤ 0))

private theorem rat_div_pos {a b : Rat} (ha : (0 : Rat) < a) (hb : (0 : Rat) < b) :
    (0 : Rat) < a / b := by
  rw [Rat.div_def]
  exact rat_mul_pos ha (rat_inv_pos hb)

private theorem rat_div_one (a : Rat) : a / 1 = a := by grind

private theorem rat_div_lt_div_iff {a b c d : Rat} (hb : (0 : Rat) < b) (hd : (0 : Rat) < d) :
    a / b < c / d ↔ a * d < c * b := by
  have hbn : b ≠ 0 := rat_ne_of_gt hb
  have hdn : d ≠ 0 := rat_ne_of_gt hd
  have hbd : (0 : Rat) < b * d := rat_mul_pos hb hd
  constructor
  · intro h
    have h1 := rat_mul_lt_mul_of_pos_right h hbd
    have hl : (a / b) * (b * d) = a * d := by grind
    have hr : (c / d) * (b * d) = c * b := by grind
    rw [hl, hr] at h1
    exact h1
  · intro h
    have h1 := rat_mul_lt_mul_of_pos_right h (rat_inv_pos hbd)
    have hl : (a * d) * (b * d)⁻¹ = a / b := by grind
    have hr : (c * b) * (b * d)⁻¹ = c / d := by grind
    rw [hl, hr] at h1
    exact h1

private theorem rat_div_le_div_iff {a b c d : Rat} (hb : (0 : Rat) < b) (hd : (0 : Rat) < d) :
    a / b ≤ c / d ↔ a * d ≤ c * b := by
  have hbn : b ≠ 0 := rat_ne_of_gt hb
  have hdn : d ≠ 0 := rat_ne_of_gt hd
  have hbd : (0 : Rat) < b * d := rat_mul_pos hb hd
  constructor
  · intro h
    have h1 := rat_mul_le_mul_of_nonneg_right h (rat_le_of_lt hbd)
    have hl : (a / b) * (b * d) = a * d := by grind
    have hr : (c / d) * (b * d) = c * b := by grind
    rw [hl, hr] at h1
    exact h1
  · intro h
    have h1 := rat_mul_le_mul_of_nonneg_right h (rat_le_of_lt (rat_inv_pos hbd))
    have hl : (a * d) * (b * d)⁻¹ = a / b := by grind
    have hr : (c * b) * (b * d)⁻¹ = c / d := by grind
    rw [hl, hr] at h1
    exact h1

private theorem rat_div_le_iff {a b c : Rat} (hb : (0 : Rat) < b) :
    a / b ≤ c ↔ a ≤ c * b := by
  have h := rat_div_le_div_iff (a := a) (b := b) (c := c) (d := 1) hb (by decide)
  rw [rat_div_one, Rat.mul_one] at h
  exact h

private theorem rat_le_div_iff {a b c : Rat} (hc : (0 : Rat) < c) :
    a ≤ b / c ↔ a * c ≤ b := by
  have h := rat_div_le_div_iff (a := a) (b := 1) (c := b) (d := c) (by decide) hc
  rw [rat_div_one, Rat.mul_one] at h
  exact h

private theorem rat_div_lt_iff {a b c : Rat} (hb : (0 : Rat) < b) :
    a / b < c ↔ a < c * b := by
  have h := rat_div_lt_div_iff (a := a) (b := b) (c := c) (d := 1) hb (by decide)
  rw [rat_div_one, Rat.mul_one] at h
  exact h

private theorem rat_lt_div_iff {a b c : Rat} (hc : (0 : Rat) < c) :
    a < b / c ↔ a * c < b := by
  have h := rat_div_lt_div_iff (a := a) (b := 1) (c := b) (d := c) (by decide) hc
  rw [rat_div_one, Rat.mul_one] at h
  exact h

private theorem rat_natCast_nonneg (n : Nat) : (0 : Rat) ≤ (n : Rat) := by
  induction n with
  | zero => exact Rat.le_refl
  | succ k ih =>
    have h1 : (0 : Rat) ≤ (1 : Rat) := by decide
    have hcast : ((k + 1 : Nat) : Rat) = (k : Rat) + 1 := by simp [Rat.natCast_add]
    rw [hcast]
    exact rat_add_nonneg ih h1

private theorem rat_natCast_pos {n : Nat} (hn : 1 ≤ n) : (0 : Rat) < (n : Rat) := by
  cases n with
  | zero => omega
  | succ k =>
    have hcast : ((k + 1 : Nat) : Rat) = (k : Rat) + 1 := by simp [Rat.natCast_add]
    rw [hcast]
    exact rat_add_pos_of_nonneg_of_pos (rat_natCast_nonneg k) (by decide)

private theorem rat_natCast_le {m n : Nat} (h : m ≤ n) : (m : Rat) ≤ (n : Rat) := by
  have hdiff : n = m + (n - m) := by omega
  rw [hdiff, Rat.natCast_add]
  have h0 : (m : Rat) + 0 ≤ (m : Rat) + ((n - m : Nat) : Rat) :=
    Rat.add_le_add_left.mpr (rat_natCast_nonneg (n - m))
  simpa only [Rat.add_zero] using h0

private theorem rat_natCast_lt {m n : Nat} (h : m < n) : (m : Rat) < (n : Rat) := by
  have hle : m + 1 ≤ n := by omega
  have h1 : ((m + 1 : Nat) : Rat) ≤ (n : Rat) := rat_natCast_le hle
  have hstep : (m : Rat) < ((m + 1 : Nat) : Rat) := by
    rw [Rat.natCast_add]
    have h0 : (m : Rat) + 0 < (m : Rat) + 1 := rat_add_lt_add_left (by decide)
    have h1 : ((1 : Nat) : Rat) = 1 := rfl
    rw [h1]
    simpa only [Rat.add_zero] using h0
  exact rat_lt_of_lt_of_le hstep h1

private theorem rat_natCast_lt_iff (m n : Nat) : (m : Rat) < (n : Rat) ↔ m < n := by
  constructor
  · intro h
    cases Nat.lt_or_ge m n with
    | inl hlt => exact hlt
    | inr hge =>
      have hle : (n : Rat) ≤ (m : Rat) := rat_natCast_le hge
      exact absurd (Rat.le_antisymm (rat_le_of_lt h) hle) (rat_ne_of_lt h)
  · exact rat_natCast_lt

private theorem rat_intCast_le_natCast (z : Int) : (z : Rat) ≤ (z.toNat : Rat) := by
  cases z with
  | ofNat n =>
    simp only [Int.toNat]
    exact Rat.le_refl
  | negSucc n =>
    simp only [Int.toNat]
    have hneg : ((Int.negSucc n : Int) : Rat) ≤ 0 := by
      have h1 : ((Int.negSucc n : Int) : Rat) = -(((n + 1 : Nat) : Rat)) := by
        simp [Int.negSucc_eq, Rat.intCast_neg, Rat.intCast_natCast]
      rw [h1]
      have hpos : (0 : Rat) ≤ ((n + 1 : Nat) : Rat) := rat_natCast_nonneg (n + 1)
      have h2 := rat_add_le_add_right (c := -(((n + 1 : Nat) : Rat))) hpos
      simpa only [Rat.zero_add, Rat.add_neg_cancel] using h2
    simpa using hneg

private theorem rat_num_div_den (x : Rat) : x = (x.num : Rat) / (x.den : Rat) := by
  have h1 := Rat.num_divInt_den x
  rw [Rat.divInt_eq_div, Rat.intCast_natCast] at h1
  exact h1.symm

private theorem rat_exists_nat_ge (x : Rat) : ∃ N : Nat, 1 ≤ N ∧ x ≤ (N : Rat) := by
  refine ⟨x.num.toNat + 1, by omega, ?_⟩
  have hden_pos : (0 : Rat) < (x.den : Rat) := rat_natCast_pos (Nat.succ_le_of_lt x.den_pos)
  have hden_ge1 : (1 : Rat) ≤ (x.den : Rat) := by
    have : 1 ≤ x.den := Nat.succ_le_of_lt x.den_pos
    simpa using rat_natCast_le this
  have hxeq : x = (x.num : Rat) / (x.den : Rat) := rat_num_div_den x
  have hnum_le : (x.num : Rat) ≤ (x.num.toNat : Rat) := rat_intCast_le_natCast x.num
  have hle1 : (x.num.toNat : Rat) ≤ ((x.num.toNat + 1 : Nat) : Rat) := rat_natCast_le (by omega)
  have hnonneg : (0 : Rat) ≤ ((x.num.toNat + 1 : Nat) : Rat) := rat_natCast_nonneg _
  have hmul : ((x.num.toNat + 1 : Nat) : Rat) * 1 ≤ ((x.num.toNat + 1 : Nat) : Rat) * (x.den : Rat) :=
    Rat.mul_le_mul_of_nonneg_left hden_ge1 hnonneg
  rw [Rat.mul_one] at hmul
  have htarget : (x.num : Rat) / (x.den : Rat) ≤ ((x.num.toNat + 1 : Nat) : Rat) := by
    rw [rat_div_le_iff hden_pos]
    exact Rat.le_trans (Rat.le_trans hnum_le hle1) hmul
  exact Eq.mp (congrArg (fun t => t ≤ ((x.num.toNat + 1 : Nat) : Rat)) hxeq.symm) htarget

/-! ## 1. Theorem Family (T1): Coalition Saturation, 1/rho Upper Bound, Clone Dilution & Bloc Bridge -/

/-- Effective independent detector count for `M` equicorrelated diverse labs with pairwise correlation `rho`. -/
def nEff (M rho : Rat) : Rat := M / (1 + (M - 1) * rho)

/-- Asymptotic infinite-coalition upper bound `1 / rho`. -/
def invRho (rho : Rat) : Rat := 1 / rho

/-- Exact fraction of the `1 / rho` upper bound captured by `M` diverse labs. -/
def captureRatio (M rho : Rat) : Rat := (M * rho) / (1 + (M - 1) * rho)

/-- Exact effective independent count for `B` diverse base families each forked into `c` homogeneous
clones (`M = B * c` total models) with intra-family correlation `rhoClone` and cross-family `rhoCross`. -/
def nEffClone (B c rhoCross rhoClone : Rat) : Rat :=
  (B * c) / (1 + (c - 1) * rhoClone + (B - 1) * c * rhoCross)

/-- Asymptotic ceiling of infinitely many clones (`c → ∞`) of `B` fixed base architectures. -/
def cloneCeiling (B rhoCross rhoClone : Rat) : Rat :=
  B / (rhoClone + (B - 1) * rhoCross)

/-- Expected effective independent count under a `3+3` geopolitical split linked by a Thin Defensive
CVE/Contamination Bridge covering fraction `gamma ∈ (0, 1)` of incidents. -/
def nEffBridgeMix (rho gamma : Rat) : Rat :=
  gamma * nEff 6 rho + (1 - gamma) * nEff 3 rho

private theorem denom_pos {M rho : Rat} (hM : (1 : Rat) ≤ M) (hrho : (0 : Rat) < rho) :
    (0 : Rat) < 1 + (M - 1) * rho := by
  have hM1 : (0 : Rat) ≤ M - 1 := rat_sub_nonneg_of_le hM
  exact rat_add_pos_of_pos_of_nonneg (by decide) (rat_mul_nonneg hM1 (rat_le_of_lt hrho))

/-- **(T1.1)** Strict `1 / rho` upper bound: for any finite diverse coalition `M ≥ 1` and
`0 < rho < 1`, `N_eff(M, rho) < 1 / rho`. -/
theorem t1_nEff_lt_inv_rho {M rho : Rat}
    (hM : (1 : Rat) ≤ M) (hrho0 : (0 : Rat) < rho) (hrho1 : rho < 1) :
    nEff M rho < invRho rho := by
  unfold nEff invRho
  rw [rat_div_lt_div_iff (denom_pos hM hrho0) hrho0, Rat.one_mul]
  have hEq : 1 + (M - 1) * rho - M * rho = 1 - rho := by grind
  exact rat_lt_of_sub_pos (by rw [hEq]; exact rat_sub_pos_of_lt hrho1)

/-- **(T1.2)** Total correlation collapse at `rho = 1`: `N_eff(M, 1) = 1` for every `M ≥ 1`. -/
theorem t1_nEff_eq_one_at_rho_one {M : Rat} (hM : (1 : Rat) ≤ M) :
    nEff M 1 = 1 := by
  unfold nEff
  have hMne : M ≠ 0 := rat_ne_of_gt (rat_lt_of_lt_of_le (by decide) hM)
  grind

/-- **(T1.3)** Exact coalition capture ratio `N_eff(M, rho) / (1 / rho) = M*rho / (1 + (M-1)*rho)`,
strictly below `1` for `0 < rho < 1`. -/
theorem t1_capture_ratio_exact {M rho : Rat}
    (hM : (1 : Rat) ≤ M) (hrho0 : (0 : Rat) < rho) (hrho1 : rho < 1) :
    nEff M rho / invRho rho = captureRatio M rho ∧ captureRatio M rho < 1 := by
  have hdn : (0 : Rat) < 1 + (M - 1) * rho := denom_pos hM hrho0
  have hdnNe : 1 + (M - 1) * rho ≠ 0 := rat_ne_of_gt hdn
  have hrne : rho ≠ 0 := rat_ne_of_gt hrho0
  constructor
  · unfold nEff invRho captureRatio
    grind
  · unfold captureRatio
    rw [rat_div_lt_iff hdn, Rat.one_mul]
    have hEq : 1 + (M - 1) * rho - M * rho = 1 - rho := by grind
    exact rat_lt_of_sub_pos (by rw [hEq]; exact rat_sub_pos_of_lt hrho1)

/-- **(T1.4)** Exact `(1 - eps)`-capture threshold equivalence:
`captureRatio M rho ≥ 1 - eps ↔ M ≥ ((1 - eps) * (1 - rho)) / (eps * rho)`. -/
theorem t1_capture_threshold_iff {M rho eps : Rat}
    (hM : (1 : Rat) ≤ M) (hrho0 : (0 : Rat) < rho) (_hrho1 : rho < 1)
    (heps0 : (0 : Rat) < eps) (_heps1 : eps < 1) :
    1 - eps ≤ captureRatio M rho ↔ ((1 - eps) * (1 - rho)) / (eps * rho) ≤ M := by
  have hdn : (0 : Rat) < 1 + (M - 1) * rho := denom_pos hM hrho0
  have her : (0 : Rat) < eps * rho := rat_mul_pos heps0 hrho0
  unfold captureRatio
  rw [rat_le_div_iff hdn, rat_div_le_iff her]
  have hident : M * rho - (1 - eps) * (1 + (M - 1) * rho) =
      M * (eps * rho) - (1 - eps) * (1 - rho) := by grind
  constructor
  · intro h
    have hnn := rat_sub_nonneg_of_le h
    rw [hident] at hnn
    exact rat_le_of_sub_nonneg hnn
  · intro h
    have hnn := rat_sub_nonneg_of_le h
    rw [← hident] at hnn
    exact rat_le_of_sub_nonneg hnn

/-- **(T1.5)** Constructive finite threshold existence: for every `rho ∈ (0, 1)` and `eps ∈ (0, 1)`,
there exists a finite coalition size `M_eps : Nat` (`≥ 1`) capturing at least `(1 - eps)` of `1 / rho`. -/
theorem t1_capture_threshold_exists {rho eps : Rat}
    (hrho0 : (0 : Rat) < rho) (hrho1 : rho < 1)
    (heps0 : (0 : Rat) < eps) (heps1 : eps < 1) :
    ∃ M : Nat, 1 ≤ M ∧ 1 - eps ≤ captureRatio (M : Rat) rho := by
  obtain ⟨M, hM1, hMge⟩ := rat_exists_nat_ge (((1 - eps) * (1 - rho)) / (eps * rho))
  refine ⟨M, hM1, ?_⟩
  have hMrat : (1 : Rat) ≤ (M : Rat) := by simpa using rat_natCast_le hM1
  exact (t1_capture_threshold_iff hMrat hrho0 hrho1 heps0 heps1).mpr hMge

/-- **(T1.6)** Clone dilution strict dominance: for `B ≥ 1` base architectures each forked into `c ≥ 2`
clones with intra-family correlation `rhoClone > rhoCross`, `N_eff_clone` is strictly smaller than
`N_eff(B * c, rhoCross)` for `B * c` genuinely diverse architectures. -/
theorem t1_clone_dilution_strict_lt {B c rhoCross rhoClone : Rat}
    (hB : (1 : Rat) ≤ B) (hc : (2 : Rat) ≤ c)
    (hrc0 : (0 : Rat) < rhoCross) (hdiff : rhoCross < rhoClone) :
    nEffClone B c rhoCross rhoClone < nEff (B * c) rhoCross := by
  unfold nEffClone nEff
  have hBpos : (0 : Rat) < B := rat_lt_of_lt_of_le (by decide) hB
  have hcpos : (0 : Rat) < c := rat_lt_of_lt_of_le (by decide) hc
  have hBc1 : (1 : Rat) ≤ B * c := by
    have h1 : (1 : Rat) * 2 ≤ B * c := Rat.le_trans
      (rat_mul_le_mul_of_nonneg_right hB (by decide : (0 : Rat) ≤ 2))
      (Rat.mul_le_mul_of_nonneg_left hc (rat_le_of_lt hBpos))
    have h12 : (1 : Rat) ≤ 1 * 2 := by grind
    exact Rat.le_trans h12 h1
  have hden_div : (0 : Rat) < 1 + (B * c - 1) * rhoCross := denom_pos hBc1 hrc0
  have hc1 : (0 : Rat) < c - 1 :=
    rat_sub_pos_of_lt (rat_lt_of_lt_of_le (by decide : (1 : Rat) < 2) hc)
  have hgap : (0 : Rat) < (c - 1) * (rhoClone - rhoCross) :=
    rat_mul_pos hc1 (rat_sub_pos_of_lt hdiff)
  have hden_eq : (1 + (c - 1) * rhoClone + (B - 1) * c * rhoCross) -
      (1 + (B * c - 1) * rhoCross) = (c - 1) * (rhoClone - rhoCross) := by grind
  have hden_lt : 1 + (B * c - 1) * rhoCross < 1 + (c - 1) * rhoClone + (B - 1) * c * rhoCross :=
    rat_lt_of_sub_pos (by rw [hden_eq]; exact hgap)
  have hden_clone : (0 : Rat) < 1 + (c - 1) * rhoClone + (B - 1) * c * rhoCross :=
    rat_lt_trans hden_div hden_lt
  rw [rat_div_lt_div_iff hden_clone hden_div]
  exact rat_mul_lt_mul_of_pos_left hden_lt (rat_mul_pos hBpos hcpos)

/-- **(T1.7)** Clone ceiling bound: for `B ≥ 1` base architectures and ANY clone multiplicity `c ≥ 1`
with `0 < rhoCross < rhoClone < 1`, `N_eff_clone < cloneCeiling < 1 / rhoCross` strictly. -/
theorem t1_clone_ceiling_strict_lt {B c rhoCross rhoClone : Rat}
    (hB : (1 : Rat) ≤ B) (hc : (1 : Rat) ≤ c)
    (hrc0 : (0 : Rat) < rhoCross) (hdiff : rhoCross < rhoClone) (hrcl1 : rhoClone < 1) :
    nEffClone B c rhoCross rhoClone < cloneCeiling B rhoCross rhoClone ∧
    cloneCeiling B rhoCross rhoClone < invRho rhoCross := by
  have hBpos : (0 : Rat) < B := rat_lt_of_lt_of_le (by decide) hB
  have hcpos : (0 : Rat) < c := rat_lt_of_lt_of_le (by decide) hc
  have hrcl0 : (0 : Rat) < rhoClone := rat_lt_trans hrc0 hdiff
  have hB1 : (0 : Rat) ≤ B - 1 := rat_sub_nonneg_of_le hB
  have hceil_den : (0 : Rat) < rhoClone + (B - 1) * rhoCross :=
    rat_add_pos_of_pos_of_nonneg hrcl0 (rat_mul_nonneg hB1 (rat_le_of_lt hrc0))
  have hc1 : (0 : Rat) ≤ c - 1 := rat_sub_nonneg_of_le hc
  have hclone_den : (0 : Rat) < 1 + (c - 1) * rhoClone + (B - 1) * c * rhoCross := by
    have h1 : (0 : Rat) < 1 + (c - 1) * rhoClone :=
      rat_add_pos_of_pos_of_nonneg (by decide) (rat_mul_nonneg hc1 (rat_le_of_lt hrcl0))
    have h2 : (0 : Rat) ≤ (B - 1) * c * rhoCross :=
      rat_mul_nonneg (rat_mul_nonneg hB1 (rat_le_of_lt hcpos)) (rat_le_of_lt hrc0)
    exact rat_add_pos_of_pos_of_nonneg h1 h2
  constructor
  · unfold nEffClone cloneCeiling
    rw [rat_div_lt_div_iff hclone_den hceil_den]
    have hsub : B * (1 + (c - 1) * rhoClone + (B - 1) * c * rhoCross) -
        (B * c) * (rhoClone + (B - 1) * rhoCross) = B * (1 - rhoClone) := by grind
    exact rat_lt_of_sub_pos (by rw [hsub]; exact rat_mul_pos hBpos (rat_sub_pos_of_lt hrcl1))
  · unfold cloneCeiling invRho
    rw [rat_div_lt_div_iff hceil_den hrc0, Rat.one_mul]
    have hsub : (rhoClone + (B - 1) * rhoCross) - B * rhoCross = rhoClone - rhoCross := by grind
    exact rat_lt_of_sub_pos (by rw [hsub]; exact rat_sub_pos_of_lt hdiff)

/-- **(T1.8)** Concrete non-vacuous witness: at `B = 6, rhoCross = 0.15, rhoClone = 0.85`,
even the infinite-clone ceiling `3.75` is strictly below `M = 12` genuinely diverse labs (`4.5283`). -/
theorem t1_concrete_six_vs_fifty_clones :
    cloneCeiling 6 (3 / 20) (17 / 20) < nEff 12 (3 / 20) := by
  unfold cloneCeiling nEff
  grind

/-- **(T1.9)** Exact `3+3` Split vs Thin Defensive CVE Bridge strict sandwich: for any `rho ∈ (0, 1)`
and bridge coverage `gamma ∈ (0, 1)`, `N_eff(3, rho) < N_eff_bridge(rho, gamma) < N_eff(6, rho)`. -/
theorem t1_bridge_strict_sandwich {rho gamma : Rat}
    (hrho0 : (0 : Rat) < rho) (hrho1 : rho < 1)
    (hg0 : (0 : Rat) < gamma) (hg1 : gamma < 1) :
    nEff 3 rho < nEffBridgeMix rho gamma ∧ nEffBridgeMix rho gamma < nEff 6 rho := by
  have h3lt6 : nEff 3 rho < nEff 6 rho := by
    unfold nEff
    have hd3 : (0 : Rat) < 1 + (3 - 1) * rho := denom_pos (by decide) hrho0
    have hd6 : (0 : Rat) < 1 + (6 - 1) * rho := denom_pos (by decide) hrho0
    rw [rat_div_lt_div_iff hd3 hd6]
    have hdiff : 6 * (1 + (3 - 1) * rho) - 3 * (1 + (6 - 1) * rho) = 3 * (1 - rho) := by grind
    exact rat_lt_of_sub_pos (by rw [hdiff]; exact rat_mul_pos (by decide) (rat_sub_pos_of_lt hrho1))
  have hdiff_pos : (0 : Rat) < nEff 6 rho - nEff 3 rho := rat_sub_pos_of_lt h3lt6
  unfold nEffBridgeMix
  constructor
  · have hEq : (gamma * nEff 6 rho + (1 - gamma) * nEff 3 rho) - nEff 3 rho =
        gamma * (nEff 6 rho - nEff 3 rho) := by grind
    exact rat_lt_of_sub_pos (by rw [hEq]; exact rat_mul_pos hg0 hdiff_pos)
  · have hEq : nEff 6 rho - (gamma * nEff 6 rho + (1 - gamma) * nEff 3 rho) =
        (1 - gamma) * (nEff 6 rho - nEff 3 rho) := by grind
    exact rat_lt_of_sub_pos (by rw [hEq]; exact rat_mul_pos (rat_sub_pos_of_lt hg1) hdiff_pos)

/-! ## 2. Theorem Family (T2): Repeated-Game SPNE Basin Expansion via Zero-IP Sharing & ZK Receipts -/

/-- Per-period cooperative stage payoff relative to solo baseline `u_P = 0`. -/
def stagePayoffCoop (deltaR cShare cIp : Rat) : Rat := deltaR - cShare - cIp

/-- Grim-trigger / receipt-gated exclusion SPNE one-shot deviation condition (`u_D * (1 - delta) ≤ u_C`). -/
def spneHolds (delta uC uD : Rat) : Prop := uD * (1 - delta) ≤ uC

/-- Exact SPNE discount threshold under fixed one-shot temptation `gDef > 0`. -/
def deltaStarConstG (deltaR cShare cIp gDef : Rat) : Rat :=
  gDef / ((deltaR - cShare - cIp) + gDef)

/-- Exact SPNE discount threshold when unilateral defection also avoids paying `cIp`
(`u_D = (deltaR - cShare) + g0`, independent of `cIp`). -/
def deltaStarSavedIp (deltaR cShare cIp g0 : Rat) : Rat :=
  (g0 + cIp) / ((deltaR - cShare) + g0)

/-- Equivalence between `spneHolds` and discounted present value `u_D ≤ u_C / (1 - delta)`. -/
theorem t2_spneHolds_iff_present_value {delta uC uD : Rat} (hd1 : delta < 1) :
    spneHolds delta uC uD ↔ uD ≤ uC / (1 - delta) := by
  unfold spneHolds
  exact (rat_le_div_iff (rat_sub_pos_of_lt hd1)).symm

/-- **(T2.1)** Exact SPNE threshold characterization under fixed temptation `gDef > 0`. -/
theorem t2_spne_iff_deltaStarConstG {delta deltaR cShare cIp gDef : Rat}
    (hnet : (0 : Rat) < deltaR - cShare - cIp) (hg : (0 : Rat) < gDef) :
    spneHolds delta (stagePayoffCoop deltaR cShare cIp) (stagePayoffCoop deltaR cShare cIp + gDef) ↔
    deltaStarConstG deltaR cShare cIp gDef ≤ delta := by
  unfold spneHolds stagePayoffCoop deltaStarConstG
  let uC := deltaR - cShare - cIp
  have hden : (0 : Rat) < uC + gDef := rat_add_pos_of_pos_of_nonneg hnet (rat_le_of_lt hg)
  change (uC + gDef) * (1 - delta) ≤ uC ↔ gDef / (uC + gDef) ≤ delta
  rw [rat_div_le_iff hden]
  have hident : uC - (uC + gDef) * (1 - delta) = delta * (uC + gDef) - gDef := by grind
  constructor
  · intro h
    have hnn := rat_sub_nonneg_of_le h
    rw [hident] at hnn
    exact rat_le_of_sub_nonneg hnn
  · intro h
    have hnn := rat_sub_nonneg_of_le h
    rw [← hident] at hnn
    exact rat_le_of_sub_nonneg hnn

/-- **(T2.2)** Zero-IP sharing strictly expands the SPNE basin (fixed-temptation formulation):
`0 < delta*(0) < delta*(c_ip) < 1` whenever `0 < c_ip < Delta_R - c_share`. -/
theorem t2_zero_ip_strictly_expands_basin_constG {deltaR cShare cIp gDef : Rat}
    (hcIp0 : (0 : Rat) < cIp) (hcIpMax : cIp < deltaR - cShare) (hg : (0 : Rat) < gDef) :
    (0 : Rat) < deltaStarConstG deltaR cShare 0 gDef ∧
    deltaStarConstG deltaR cShare 0 gDef < deltaStarConstG deltaR cShare cIp gDef ∧
    deltaStarConstG deltaR cShare cIp gDef < 1 := by
  unfold deltaStarConstG
  have hnet_ip : (0 : Rat) < deltaR - cShare - cIp := rat_sub_pos_of_lt hcIpMax
  have hnet_0 : (0 : Rat) < deltaR - cShare - 0 := by
    have h0 : deltaR - cShare - 0 = deltaR - cShare := by grind
    rw [h0]
    exact rat_lt_trans hcIp0 hcIpMax
  have hden0 : (0 : Rat) < (deltaR - cShare - 0) + gDef :=
    rat_add_pos_of_pos_of_nonneg hnet_0 (rat_le_of_lt hg)
  have hdenIp : (0 : Rat) < (deltaR - cShare - cIp) + gDef :=
    rat_add_pos_of_pos_of_nonneg hnet_ip (rat_le_of_lt hg)
  refine ⟨rat_div_pos hg hden0, ?_, ?_⟩
  · rw [rat_div_lt_div_iff hden0 hdenIp]
    apply rat_mul_lt_mul_of_pos_left _ hg
    have hsub : ((deltaR - cShare - 0) + gDef) - ((deltaR - cShare - cIp) + gDef) = cIp := by grind
    exact rat_lt_of_sub_pos (by rw [hsub]; exact hcIp0)
  · rw [rat_div_lt_iff hdenIp, Rat.one_mul]
    have hsub : ((deltaR - cShare - cIp) + gDef) - gDef = deltaR - cShare - cIp := by grind
    exact rat_lt_of_sub_pos (by rw [hsub]; exact hnet_ip)

/-- **(T2.3)** Exact SPNE threshold when defection avoids paying `cIp` (`u_D = (Delta_R - c_share) + g0`). -/
theorem t2_spne_iff_deltaStarSavedIp {delta deltaR cShare cIp g0 : Rat}
    (hnet0 : (0 : Rat) < deltaR - cShare) (hg0 : (0 : Rat) < g0) :
    spneHolds delta (stagePayoffCoop deltaR cShare cIp) ((deltaR - cShare) + g0) ↔
    deltaStarSavedIp deltaR cShare cIp g0 ≤ delta := by
  unfold spneHolds stagePayoffCoop deltaStarSavedIp
  let base := deltaR - cShare
  have hden : (0 : Rat) < base + g0 := rat_add_pos_of_pos_of_nonneg hnet0 (rat_le_of_lt hg0)
  change (base + g0) * (1 - delta) ≤ base - cIp ↔ (g0 + cIp) / (base + g0) ≤ delta
  rw [rat_div_le_iff hden]
  have hident : (base - cIp) - (base + g0) * (1 - delta) = delta * (base + g0) - (g0 + cIp) := by grind
  constructor
  · intro h
    have hnn := rat_sub_nonneg_of_le h
    rw [hident] at hnn
    exact rat_le_of_sub_nonneg hnn
  · intro h
    have hnn := rat_sub_nonneg_of_le h
    rw [← hident] at hnn
    exact rat_le_of_sub_nonneg hnn

/-- **(T2.4)** Strict SPNE basin expansion for ALL `cIp > 0` in the IP-avoidance free-rider game:
`delta*_saved(0) < delta*_saved(c_ip)`. -/
theorem t2_zero_ip_strictly_expands_basin_savedIp {deltaR cShare cIp g0 : Rat}
    (hnet0 : (0 : Rat) < deltaR - cShare) (hg0 : (0 : Rat) < g0) (hcIp0 : (0 : Rat) < cIp) :
    deltaStarSavedIp deltaR cShare 0 g0 < deltaStarSavedIp deltaR cShare cIp g0 := by
  unfold deltaStarSavedIp
  have hden : (0 : Rat) < (deltaR - cShare) + g0 :=
    rat_add_pos_of_pos_of_nonneg hnet0 (rat_le_of_lt hg0)
  rw [rat_div_lt_div_iff hden hden]
  apply rat_mul_lt_mul_of_pos_right _ hden
  rw [Rat.add_zero]
  have h := rat_add_lt_add_left (c := g0) hcIp0
  simpa only [Rat.add_zero] using h

/-- **(T2.5)** High IP-leakage total collapse theorem: whenever `c_ip ≥ Delta_R - c_share`,
`delta*_saved(c_ip) ≥ 1` and NO discount factor `delta < 1` can sustain cooperative SPNE. -/
theorem t2_high_ip_cost_total_collapse {delta deltaR cShare cIp g0 : Rat}
    (hnet0 : (0 : Rat) < deltaR - cShare) (hg0 : (0 : Rat) < g0)
    (hhigh : deltaR - cShare ≤ cIp) (hd1 : delta < 1) :
    (1 : Rat) ≤ deltaStarSavedIp deltaR cShare cIp g0 ∧
    ¬ spneHolds delta (stagePayoffCoop deltaR cShare cIp) ((deltaR - cShare) + g0) := by
  have hden : (0 : Rat) < (deltaR - cShare) + g0 :=
    rat_add_pos_of_pos_of_nonneg hnet0 (rat_le_of_lt hg0)
  have hge1 : (1 : Rat) ≤ deltaStarSavedIp deltaR cShare cIp g0 := by
    unfold deltaStarSavedIp
    rw [rat_le_div_iff hden, Rat.one_mul, Rat.add_comm (deltaR - cShare) g0]
    exact Rat.add_le_add_left.mpr hhigh
  refine ⟨hge1, ?_⟩
  intro hspne
  have hle := (t2_spne_iff_deltaStarSavedIp hnet0 hg0).mp hspne
  have hlt : delta < deltaStarSavedIp deltaR cShare cIp g0 := rat_lt_of_lt_of_le hd1 hge1
  exact rat_ne_of_lt hlt (Rat.le_antisymm (rat_le_of_lt hlt) hle)

/-- **(T2.6)** Constructive basin-separation witness: for any `c_ip > 0` (`0 < Delta_R - c_share`, `0 < g0`),
there exists a concrete discount factor `delta ∈ (0, 1)` where zero-IP sharing IS an SPNE while
IP-leaking sharing collapses into defection. -/
theorem t2_strict_basin_separation_witness {deltaR cShare cIp g0 : Rat}
    (hnet0 : (0 : Rat) < deltaR - cShare) (hg0 : (0 : Rat) < g0) (hcIp0 : (0 : Rat) < cIp) :
    ∃ delta : Rat, (0 : Rat) < delta ∧ delta < 1 ∧
      spneHolds delta (stagePayoffCoop deltaR cShare 0) ((deltaR - cShare) + g0) ∧
      ¬ spneHolds delta (stagePayoffCoop deltaR cShare cIp) ((deltaR - cShare) + g0) := by
  let d0 := deltaStarSavedIp deltaR cShare 0 g0
  let dIp := deltaStarSavedIp deltaR cShare cIp g0
  have hden : (0 : Rat) < (deltaR - cShare) + g0 :=
    rat_add_pos_of_pos_of_nonneg hnet0 (rat_le_of_lt hg0)
  have hd0_pos : (0 : Rat) < d0 := by
    show (0 : Rat) < (g0 + 0) / ((deltaR - cShare) + g0)
    rw [Rat.add_zero]
    exact rat_div_pos hg0 hden
  have hd0_lt1 : d0 < 1 := by
    show (g0 + 0) / ((deltaR - cShare) + g0) < 1
    rw [Rat.add_zero, rat_div_lt_iff hden, Rat.one_mul]
    have h := rat_add_lt_add_right (c := g0) hnet0
    simpa only [Rat.zero_add] using h
  have hd0_lt_dIp : d0 < dIp := t2_zero_ip_strictly_expands_basin_savedIp hnet0 hg0 hcIp0
  cases @Rat.le_total dIp 1 with
  | inl hIp_le1 =>
    refine ⟨(d0 + dIp) / 2, ?_, ?_, ?_, ?_⟩
    · exact rat_div_pos
        (rat_add_pos_of_pos_of_nonneg hd0_pos (rat_le_of_lt (rat_lt_trans hd0_pos hd0_lt_dIp)))
        (by decide)
    · rw [rat_div_lt_iff (by decide : (0 : Rat) < 2), Rat.one_mul]
      have h2 : d0 + dIp < 1 + 1 :=
        rat_lt_of_lt_of_le (rat_add_lt_add_right hd0_lt1) (Rat.add_le_add_left.mpr hIp_le1)
      have h11 : (1 : Rat) + 1 = 2 := by grind
      rwa [h11] at h2
    · rw [t2_spne_iff_deltaStarSavedIp hnet0 hg0]
      change d0 ≤ (d0 + dIp) / 2
      rw [rat_le_div_iff (by decide : (0 : Rat) < 2)]
      have h2d0 : d0 * 2 = d0 + d0 := by grind
      rw [h2d0]
      exact Rat.add_le_add_left.mpr (rat_le_of_lt hd0_lt_dIp)
    · rw [t2_spne_iff_deltaStarSavedIp hnet0 hg0]
      intro hle
      have hlt : (d0 + dIp) / 2 < dIp := by
        rw [rat_div_lt_iff (by decide : (0 : Rat) < 2)]
        have h2d : dIp * 2 = dIp + dIp := by grind
        rw [h2d]
        exact rat_add_lt_add_right hd0_lt_dIp
      exact rat_ne_of_lt hlt (Rat.le_antisymm (rat_le_of_lt hlt) hle)
  | inr h1_le_Ip =>
    refine ⟨(d0 + 1) / 2, ?_, ?_, ?_, ?_⟩
    · exact rat_div_pos (rat_add_pos_of_pos_of_nonneg hd0_pos (by decide)) (by decide)
    · rw [rat_div_lt_iff (by decide : (0 : Rat) < 2), Rat.one_mul]
      have h2 : d0 + 1 < 1 + 1 := rat_add_lt_add_right hd0_lt1
      have h11 : (1 : Rat) + 1 = 2 := by grind
      rwa [h11] at h2
    · rw [t2_spne_iff_deltaStarSavedIp hnet0 hg0]
      change d0 ≤ (d0 + 1) / 2
      rw [rat_le_div_iff (by decide : (0 : Rat) < 2)]
      have h2d0 : d0 * 2 = d0 + d0 := by grind
      rw [h2d0]
      exact Rat.add_le_add_left.mpr (rat_le_of_lt hd0_lt1)
    · rw [t2_spne_iff_deltaStarSavedIp hnet0 hg0]
      intro hle
      have hlt1 : (d0 + 1) / 2 < 1 := by
        rw [rat_div_lt_iff (by decide : (0 : Rat) < 2), Rat.one_mul]
        have h2 : d0 + 1 < 1 + 1 := rat_add_lt_add_right hd0_lt1
        have h11 : (1 : Rat) + 1 = 2 := by grind
        rwa [h11] at h2
      have hlt : (d0 + 1) / 2 < dIp := rat_lt_of_lt_of_le hlt1 h1_le_Ip
      exact rat_ne_of_lt hlt (Rat.le_antisymm (rat_le_of_lt hlt) hle)

/-- **(T2.7)** ZK-receipt reciprocity threshold reduction: reducing one-shot temptation from
`gOpen` to `gZk < gOpen` (for positive net cooperative surplus `netCoop > 0`) strictly lowers
the required discount factor `delta*`. -/
theorem t2_zk_receipt_lowers_threshold {netCoop gZk gOpen : Rat}
    (hnet : (0 : Rat) < netCoop) (hgZk : (0 : Rat) < gZk) (hlt : gZk < gOpen) :
    gZk / (netCoop + gZk) < gOpen / (netCoop + gOpen) := by
  have hd1 : (0 : Rat) < netCoop + gZk := rat_add_pos_of_pos_of_nonneg hnet (rat_le_of_lt hgZk)
  have hd2 : (0 : Rat) < netCoop + gOpen :=
    rat_add_pos_of_pos_of_nonneg hnet (rat_le_of_lt (rat_lt_trans hgZk hlt))
  rw [rat_div_lt_div_iff hd1 hd2]
  have hsub : gOpen * (netCoop + gZk) - gZk * (netCoop + gOpen) = (gOpen - gZk) * netCoop := by grind
  exact rat_lt_of_sub_pos (by rw [hsub]; exact rat_mul_pos (rat_sub_pos_of_lt hlt) hnet)

/-! ## 3. Theorem Family (T3): Local Read-Only Conformal Poison-Rejection Safety Bound -/

/-- Host model state with immutable weights `W` and deterministic forward map `W → X → Y`. -/
structure HostModel (W X Y : Type) where
  weights : W
  forward : W → X → Y

/-- A strictly read-only external detector evaluates inputs to rational scores with zero weight access. -/
abbrev ReadOnlyDetector (X : Type) := X → Rat

/-- Applying a read-only detector with local threshold `tau` returns the host model untouched plus a boolean alert. -/
def applyReadOnlyGatedDetector {W X Y : Type}
    (m : HostModel W X Y) (d : ReadOnlyDetector X) (tau : Rat) (x : X) : HostModel W X Y × Bool :=
  (m, decide (tau < d x))

/-- **(T3.1)** Strict read-only zero-mutation & zero-steering guarantee: for ANY arbitrarily
adversarial detector `d`, host weights and all forward outputs remain identically unchanged. -/
theorem t3_read_only_zero_mutation {W X Y : Type}
    (m : HostModel W X Y) (d : ReadOnlyDetector X) (tau : Rat) (x : X) :
    (applyReadOnlyGatedDetector m d tau x).1.weights = m.weights ∧
    ∀ z : X, (applyReadOnlyGatedDetector m d tau x).1.forward
      (applyReadOnlyGatedDetector m d tau x).1.weights z = m.forward m.weights z := by
  exact ⟨rfl, fun _ => rfl⟩

/-- Number of entries in score list `L` strictly less than `x`. Since `¬ (x < x)`, holding out
an occurrence of `x` leaves the count of strictly smaller elements unchanged. -/
def countStrictlyLess (L : List Rat) (x : Rat) : Nat :=
  (L.filter (fun y => decide (y < x))).length

/-- Value `x` is a strict conformal false positive at order-statistic rank `k` iff at least
`k` elements of the `n + 1` benign scores are strictly less than `x` (equivalently `x > z_(k)`
of the other `n` calibration scores). -/
def isStrictConformalFP (L : List Rat) (k : Nat) (x : Rat) : Bool :=
  decide (k ≤ countStrictlyLess L x)

/-- Count of strict conformal false positives across the `(n + 1)` exchangeable benign points. -/
def fpCount (L : List Rat) (k : Nat) : Nat :=
  (L.filter (isStrictConformalFP L k)).length

private theorem list_exists_min_rat :
    ∀ (L : List Rat), L ≠ [] → ∃ m, m ∈ L ∧ ∀ x ∈ L, m ≤ x
  | [], h => absurd rfl h
  | [a], _ => ⟨a, by simp, fun x hx => by simp at hx; subst hx; exact Rat.le_refl⟩
  | a :: b :: rest, _ => by
    obtain ⟨m, hm_mem, hm_le⟩ := list_exists_min_rat (b :: rest) (by simp)
    cases @Rat.le_total a m with
    | inl ham =>
      refine ⟨a, by simp, ?_⟩
      intro x hx
      cases List.mem_cons.mp hx with
      | inl hxa => subst hxa; exact Rat.le_refl
      | inr hxt => exact Rat.le_trans ham (hm_le x hxt)
    | inr hma =>
      refine ⟨m, List.mem_cons_of_mem a hm_mem, ?_⟩
      intro x hx
      cases List.mem_cons.mp hx with
      | inl hxa => subst hxa; exact hma
      | inr hxt => exact hm_le x hxt

private theorem filter_disjoint_length_le {α : Type} (p q : α → Bool) :
    ∀ (L : List α), (∀ x ∈ L, ¬ (p x = true ∧ q x = true)) →
      (L.filter p).length + (L.filter q).length ≤ L.length
  | [], _ => by simp
  | a :: rest, hdisj => by
    have ih := filter_disjoint_length_le p q rest (fun x hx => hdisj x (List.mem_cons_of_mem a hx))
    have ha := hdisj a (List.mem_cons_self ..)
    cases hp : p a <;> cases hq : q a
    · simp [List.filter, hp, hq]; omega
    · simp [List.filter, hp, hq]; omega
    · simp [List.filter, hp, hq]; omega
    · exact absurd ⟨hp, hq⟩ ha

/-- **(T3.2)** Exact finite-sample combinatorial rank bound: for ANY list of rational scores `L`
(produced by an arbitrarily adversarial/Byzantine detector, with arbitrary ties) and any `k : Nat`,
at most `L.length - k` entries can be strict conformal false positives. -/
theorem t3_conformal_fpCount_le (L : List Rat) (k : Nat) :
    fpCount L k ≤ L.length - k := by
  unfold fpCount
  cases hF : L.filter (isStrictConformalFP L k) with
  | nil => simp
  | cons hd tl =>
    have hne : L.filter (isStrictConformalFP L k) ≠ [] := by rw [hF]; simp
    obtain ⟨m, hm_mem, hm_min⟩ := list_exists_min_rat (L.filter (isStrictConformalFP L k)) hne
    have hm_prop : isStrictConformalFP L k m = true := (List.mem_filter.mp hm_mem).2
    have hS_ge : k ≤ (L.filter (fun y => decide (y < m))).length := by
      unfold isStrictConformalFP countStrictlyLess at hm_prop
      exact of_decide_eq_true hm_prop
    have hdisj : ∀ y ∈ L, ¬ (decide (y < m) = true ∧ isStrictConformalFP L k y = true) := by
      intro y hy ⟨hylt, hyfp⟩
      have hy_in_F : y ∈ L.filter (isStrictConformalFP L k) := List.mem_filter.mpr ⟨hy, hyfp⟩
      have hm_le_y : m ≤ y := hm_min y hy_in_F
      have hy_lt_m : y < m := of_decide_eq_true hylt
      exact rat_ne_of_lt hy_lt_m (Rat.le_antisymm (rat_le_of_lt hy_lt_m) hm_le_y)
    have hsum := filter_disjoint_length_le (fun y => decide (y < m)) (isStrictConformalFP L k) L hdisj
    rw [hF] at hsum
    omega

/-- Exact leave-one-out / exchangeable benign false-positive rate of detector `d` on `(n + 1)`
benign inputs `xs` calibrated locally at order-statistic rank `k`. -/
def conformalFPR {X : Type} {n : Nat} (d : ReadOnlyDetector X) (xs : Fin (n + 1) → X) (k : Nat) : Rat :=
  (fpCount (List.ofFn (fun i : Fin (n + 1) => d (xs i))) k : Rat) / ((n + 1 : Nat) : Rat)

/-- **(T3.3)** Exact Finite-Sample Local Conformal Poison-Rejection Safety Bound:
for ANY arbitrarily adversarial/Byzantine detector `d : X → Rat`, ANY benign calibration+test sample
`xs : Fin (n + 1) → X`, and ANY rank `k ≤ n`,
`conformalFPR d xs k ≤ (n + 1 - k) / (n + 1)`. -/
theorem t3_conformal_fpr_bound {X : Type} {n : Nat}
    (d : ReadOnlyDetector X) (xs : Fin (n + 1) → X) (k : Nat) :
    conformalFPR d xs k ≤ ((n + 1 - k : Nat) : Rat) / ((n + 1 : Nat) : Rat) := by
  unfold conformalFPR
  have hlen : (List.ofFn (fun i : Fin (n + 1) => d (xs i))).length = n + 1 := List.length_ofFn
  have hcnt : fpCount (List.ofFn (fun i : Fin (n + 1) => d (xs i))) k ≤ n + 1 - k := by
    have h := t3_conformal_fpCount_le (List.ofFn (fun i : Fin (n + 1) => d (xs i))) k
    omega
  have hden : (0 : Rat) < ((n + 1 : Nat) : Rat) := rat_natCast_pos (by omega)
  rw [rat_div_le_div_iff hden hden]
  exact rat_mul_le_mul_of_nonneg_right (rat_natCast_le hcnt) (rat_le_of_lt hden)

private theorem range_filter_lt_length (M m : Nat) :
    ((List.range M).filter (fun j => decide (j < m))).length = Nat.min m M := by
  induction M with
  | zero => simp
  | succ M ih =>
    rw [List.range_succ, List.filter_append, List.length_append, ih]
    by_cases h : M < m
    · simp [List.filter, h, Nat.min_def]; grind
    · simp [List.filter, h, Nat.min_def]; grind

private theorem range_filter_ge_length (M k : Nat) :
    ((List.range M).filter (fun j => decide (k ≤ j))).length = M - k := by
  induction M with
  | zero => simp
  | succ M ih =>
    rw [List.range_succ, List.filter_append, List.length_append, ih]
    by_cases h : k ≤ M
    · simp [List.filter, h]; omega
    · simp [List.filter, h]; omega

private theorem ofFn_val_eq_range (N : Nat) :
    List.ofFn (fun i : Fin N => (i.val : Rat)) = (List.range N).map (fun j : Nat => (j : Rat)) := by
  apply List.ext_getElem
  · simp
  · intro i hi1 hi2
    simp

/-- **(T3.4)** General exact tightness theorem: on distinct strictly increasing benign scores
`i ↦ (i : Rat)` over `Fin (n + 1)`, `conformalFPR` achieves exact equality `(n + 1 - k) / (n + 1)`
for EVERY `n : Nat` and EVERY `k : Nat`. -/
theorem t3_conformal_fpr_tight_general (n k : Nat) :
    conformalFPR (n := n) (fun i : Fin (n + 1) => (i.val : Rat)) (fun i => i) k =
    ((n + 1 - k : Nat) : Rat) / ((n + 1 : Nat) : Rat) := by
  unfold conformalFPR fpCount
  rw [ofFn_val_eq_range (n + 1)]
  have hcount : ∀ j : Nat, j < n + 1 →
      countStrictlyLess ((List.range (n + 1)).map (fun t : Nat => (t : Rat))) (j : Rat) = j := by
    intro j hj
    unfold countStrictlyLess
    rw [List.filter_map, List.length_map]
    have hpred : ((fun y => decide (y < (j : Rat))) ∘ fun t : Nat => (t : Rat)) =
        (fun t : Nat => decide (t < j)) := by
      funext t
      simp only [Function.comp]
      by_cases h : t < j
      · have hr : (t : Rat) < (j : Rat) := (rat_natCast_lt_iff t j).mpr h
        simp [h, hr]
      · have hr : ¬ ((t : Rat) < (j : Rat)) := fun h' => h ((rat_natCast_lt_iff t j).mp h')
        simp [h, hr]
    rw [hpred, range_filter_lt_length (n + 1) j]
    simp only [Nat.min_def]
    grind
  rw [List.filter_map, List.length_map]
  have hfeq : ((List.range (n + 1)).filter
      (isStrictConformalFP ((List.range (n + 1)).map (fun t : Nat => (t : Rat))) k ∘
        fun t : Nat => (t : Rat))) =
      (List.range (n + 1)).filter (fun t : Nat => decide (k ≤ t)) := by
    apply List.filter_congr
    intro t ht
    have hlt : t < n + 1 := List.mem_range.mp ht
    simp only [Function.comp, isStrictConformalFP, hcount t hlt]
  rw [hfeq, range_filter_ge_length (n + 1) k]

/-- **(T3.5)** Concrete tightness specialization for the canonical split-conformal calibration parameters
(`n = 199, k = 196`): exact benign conformal FPR equals `4 / 200 = 1 / 50 = 2.00%`. -/
theorem t3_conformal_fpr_tight_witness :
    conformalFPR (n := 199) (fun i : Fin 200 => (i.val : Rat)) (fun i => i) 196 = 1 / 50 := by
  rw [t3_conformal_fpr_tight_general 199 196]
  grind

/-- **(T3.6)** Byzantine Coalition Ensemble Safety Theorem: for ANY `M` external coalition detectors
`dets : Fin M → ReadOnlyDetector X` (even if ALL `M` are arbitrarily Byzantine) combined by ANY
local aggregator `agg : (Fin M → Rat) → Rat`, local read-only conformal calibration guarantees BOTH
strictly bounded benign FPR `≤ (n + 1 - k) / (n + 1)` AND strictly zero host weight mutation / steering. -/
theorem t3_byzantine_ensemble_conformal_safety {W X Y : Type} {M n : Nat}
    (m : HostModel W X Y)
    (dets : Fin M → ReadOnlyDetector X)
    (agg : (Fin M → Rat) → Rat)
    (xs : Fin (n + 1) → X) (k : Nat) (tau : Rat) (x : X) :
    let dEns : ReadOnlyDetector X := fun inp => agg (fun j => dets j inp)
    conformalFPR dEns xs k ≤ ((n + 1 - k : Nat) : Rat) / ((n + 1 : Nat) : Rat) ∧
    (applyReadOnlyGatedDetector m dEns tau x).1.weights = m.weights ∧
    ∀ z : X, (applyReadOnlyGatedDetector m dEns tau x).1.forward
      (applyReadOnlyGatedDetector m dEns tau x).1.weights z = m.forward m.weights z := by
  intro dEns
  exact ⟨t3_conformal_fpr_bound dEns xs k, t3_read_only_zero_mutation m dEns tau x⟩

end CoalitionCoop
