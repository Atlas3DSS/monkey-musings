/-!
# Pareto-Optimal `(K*, S*)` CounterfactualSNARK Allocation Law,
# Inverse-Correlation Ceiling, Dead-Branch Information Gain, and Unified 2x2 Phase Dominance

Pure Lean 4.36.0 core formalization (zero external dependencies, zero unfinished holes, zero custom postulates),
verified by both `lake build` and `lake env leanchecker ParetoSnarkLaw`.

Summary of proved results:
  - **(T1) Inverse-Correlation Ceiling & Quadratic Coordination Optimum (Ladha 1992; Parkinson/Brooks):**
    * `nEff_at_one`, `nEff_rho_one` (`N_eff(K, 1) = 1` total correlation collapse)
    * `nEff_lt_inv_rho` (`N_eff(K, rho) < 1 / rho` for `0 < rho < 1`, `K ≥ 1`)
    * `nEff_marginal_closed_form`: `N_eff(K+1, rho) - N_eff(K, rho) = (1 - rho) / ((1 + (K-1)*rho)*(1 + K*rho))`
    * `nEff_strict_mono` & `nEff_marginal_strict_decreasing`
    * `nEff_marginal_inv_quad_decay`: exact `O(1 / (rho^2 * K^2))` decay (`< (1 - rho) / (rho^2 * (K-1) * K)` for `K ≥ 2`)
    * `coordination_net_utility_finite_optimum`: quadratic coordination cost `c * K*(K-1)/2` yields an
      explicit finite turning threshold `K_turn` beyond which net utility strictly decreases, and a
      constructive global interior maximum `K* ∈ [1, K_turn]` over all `K ≥ 1`.
  - **(T2) Pareto-Optimal `(K*, S*)` CounterfactualSNARK + Groth16 Allocation Law:**
    * `boundary_batch_proving_dominates_eager`: `S = 0` on rolled-back internal steps + `S = 1` batched proof
      per irreversible boundary strictly dominates eager per-step proving with exact savings `(M - B) * c_zk > 0`
      and identical external boundary soundness.
    * `monotonic_commit_or_keep_invariants`: commit-or-keep rollback preserves all hard invariants and
      objective monotonicity across arbitrary proposal sequences (and strictly improves when a valid better proposal exists).
    * `sequential_counterfactual_dominates_correlated_parallel`: when correlation caps parallel best-of-`K`
      failure above `q_floor > 0` while sequential counterfactual refinement contracts failure by `r ∈ (0, 1)`,
      there exists finite depth `T` strictly beating EVERY parallel width `K ≥ 1` (constructive Bernoulli proof).
  - **(T3) Information Gain of Dead Branches (Version-Space Elimination):**
    * `dead_branch_strictly_shrinks_version_space`: verified falsification strictly shrinks `|V_t|` while
      retaining every true invariant-satisfying hypothesis.
    * `dead_branch_positive_info_ratio` & `iterated_halving_info_bits`: exact ratio `|V| / |V'| > 1`
      (`log₂(|V|/|V'|) > 0`) and `2^k * |V_k| ≤ |V_0|` for `k` halving eliminations.
    * `dead_branch_zero_external_mutation`: strictly shrinking version space (`|V'| < |V|`) with
      identically unchanged external committed state (`ext' = ext`).
  - **(T4) Unified 2x2 Governance / Verification Phase Dominance & 4-Wall Byzantine Counterexamples:**
    * `quadrant_11_strict_dominance`: `(publicVerifiable=true, singleActorHalt=true)` is the UNIQUE
      quadrant achieving both Liveness (`= 1`) and Single-Witness Safety (`= 1`), strictly dominating
      Mob Capture `(0, 1/N)`, Heckler's Veto `(0, 1)`, and Verified Cassandra Failure `(1, 1/N)`.
    * Four explicit constructive Byzantine counterexamples proving that violating ANY single boundary
      hypothesis breaks `(1, 1)`:
        1. `wall1_value_vs_invariant_mismatch_counterexample`
        2. `wall2_lying_physical_oracle_counterexample`
        3. `wall3_captured_spec_metalayer_counterexample`
        4. `wall4_centralized_correlation_collapse_counterexample`
-/

namespace ParetoSnarkLaw

/-! ## 0. Pure Lean 4.36.0 `Rat` Order and Algebraic Helpers -/

private theorem rat_le_of_lt {a b : Rat} (h : a < b) : a ≤ b := Rat.le_of_lt h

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
  have h1 := congrArg (fun t => (-c) + t) heq
  rw [← Rat.add_assoc, ← Rat.add_assoc, Rat.add_comm (-c) c, Rat.add_neg_cancel,
      Rat.zero_add, Rat.zero_add] at h1
  exact h.2 h1

private theorem rat_add_lt_add_right {a b c : Rat} (h : a < b) : a + c < b + c := by
  rw [Rat.add_comm a c, Rat.add_comm b c]
  exact rat_add_lt_add_left h

private theorem rat_add_lt_add {a b c d : Rat} (hab : a < b) (hcd : c < d) :
    a + c < b + d :=
  rat_lt_trans (rat_add_lt_add_right hab) (rat_add_lt_add_left hcd)

private theorem rat_add_pos_of_pos_of_nonneg {a b : Rat} (ha : (0 : Rat) < a) (hb : (0 : Rat) ≤ b) :
    (0 : Rat) < a + b := by
  have h1 : a + 0 ≤ a + b := Rat.add_le_add_left.mpr hb
  rw [Rat.add_zero] at h1
  exact rat_lt_of_lt_of_le ha h1

private theorem rat_add_pos {a b : Rat} (ha : (0 : Rat) < a) (hb : (0 : Rat) < b) :
    (0 : Rat) < a + b :=
  rat_add_pos_of_pos_of_nonneg ha (Rat.le_of_lt hb)

private theorem rat_sub_pos_iff {a b : Rat} : (0 : Rat) < b - a ↔ a < b := by
  constructor
  · intro h
    have h1 := rat_add_lt_add_right (c := a) h
    rw [Rat.zero_add, Rat.sub_eq_add_neg, Rat.add_assoc, Rat.add_comm (-a) a,
        Rat.add_neg_cancel, Rat.add_zero] at h1
    exact h1
  · intro h
    have h1 := rat_add_lt_add_right (c := -a) h
    rw [Rat.add_neg_cancel, ← Rat.sub_eq_add_neg] at h1
    exact h1

private theorem rat_sub_nonneg_iff {a b : Rat} : (0 : Rat) ≤ b - a ↔ a ≤ b :=
  (Rat.le_iff_sub_nonneg a b).symm

private theorem rat_mul_nonneg {a b : Rat} (ha : (0 : Rat) ≤ a) (hb : (0 : Rat) ≤ b) :
    (0 : Rat) ≤ a * b := by
  have h := Rat.mul_le_mul_of_nonneg_left hb ha
  rw [Rat.mul_zero] at h
  exact h

private theorem rat_mul_le_mul_of_nonneg_right {a b c : Rat} (hab : a ≤ b) (hc : (0 : Rat) ≤ c) :
    a * c ≤ b * c := by
  rw [Rat.mul_comm a c, Rat.mul_comm b c]
  exact Rat.mul_le_mul_of_nonneg_left hab hc

private theorem rat_mul_pos {a b : Rat} (ha : (0 : Rat) < a) (hb : (0 : Rat) < b) :
    (0 : Rat) < a * b := by
  have h := Rat.mul_lt_mul_of_pos_left hb ha
  rw [Rat.mul_zero] at h
  exact h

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

private theorem rat_div_nonneg {a b : Rat} (ha : (0 : Rat) ≤ a) (hb : (0 : Rat) < b) :
    (0 : Rat) ≤ a / b := by
  rw [Rat.div_def]
  exact rat_mul_nonneg ha (Rat.le_of_lt (rat_inv_pos hb))

private theorem rat_div_lt_div_of_lt {a b c d : Rat}
    (hb : (0 : Rat) < b) (hd : (0 : Rat) < d) (h : a * d < c * b) :
    a / b < c / d := by
  have hbd : (0 : Rat) < b * d := rat_mul_pos hb hd
  have h1 := Rat.mul_lt_mul_of_pos_right h (rat_inv_pos hbd)
  have hne_b : b ≠ 0 := (rat_ne_of_lt hb).symm
  have hne_d : d ≠ 0 := (rat_ne_of_lt hd).symm
  have hl : (a * d) * (b * d)⁻¹ = a / b := by
    have hinv : (b * d)⁻¹ = d⁻¹ * b⁻¹ := by
      have hprod : (b * d) * (d⁻¹ * b⁻¹) = 1 := by
        rw [Rat.mul_assoc b d (d⁻¹ * b⁻¹), ← Rat.mul_assoc d d⁻¹ b⁻¹,
            Rat.mul_inv_cancel d hne_d, Rat.one_mul, Rat.mul_inv_cancel b hne_b]
      have hmul := congrArg (fun t => (b * d)⁻¹ * t) hprod
      rw [← Rat.mul_assoc, Rat.inv_mul_cancel (b * d) (rat_ne_of_lt hbd).symm,
          Rat.one_mul, Rat.mul_one] at hmul
      exact hmul.symm
    rw [hinv, ← Rat.mul_assoc, Rat.mul_assoc a d d⁻¹, Rat.mul_inv_cancel d hne_d,
        Rat.mul_one, Rat.div_def]
  have hr : (c * b) * (b * d)⁻¹ = c / d := by
    have hinv : (b * d)⁻¹ = b⁻¹ * d⁻¹ := by
      have hprod : (b * d) * (b⁻¹ * d⁻¹) = 1 := by
        rw [Rat.mul_comm b d, Rat.mul_assoc d b (b⁻¹ * d⁻¹), ← Rat.mul_assoc b b⁻¹ d⁻¹,
            Rat.mul_inv_cancel b hne_b, Rat.one_mul, Rat.mul_inv_cancel d hne_d]
      have hmul := congrArg (fun t => (b * d)⁻¹ * t) hprod
      rw [← Rat.mul_assoc, Rat.inv_mul_cancel (b * d) (rat_ne_of_lt hbd).symm,
          Rat.one_mul, Rat.mul_one] at hmul
      exact hmul.symm
    rw [hinv, ← Rat.mul_assoc, Rat.mul_assoc c b b⁻¹, Rat.mul_inv_cancel b hne_b,
        Rat.mul_one, Rat.div_def]
  rw [hl, hr] at h1
  exact h1

private theorem rat_div_le_div_of_le {a b c d : Rat}
    (hb : (0 : Rat) < b) (hd : (0 : Rat) < d) (h : a * d ≤ c * b) :
    a / b ≤ c / d := by
  cases Rat.le_total (a := a * d) (b := c * b) with
  | inl _ =>
    by_cases heq : a * d = c * b
    · have hbd : (0 : Rat) < b * d := rat_mul_pos hb hd
      have hne_b : b ≠ 0 := (rat_ne_of_lt hb).symm
      have hne_d : d ≠ 0 := (rat_ne_of_lt hd).symm
      have h1 : a / b = c / d := by
        have hmul := congrArg (fun t => t * (b⁻¹ * d⁻¹)) heq
        have hl : a * d * (b⁻¹ * d⁻¹) = a / b := by
          rw [Rat.mul_comm b⁻¹ d⁻¹, ← Rat.mul_assoc, Rat.mul_assoc a d d⁻¹,
              Rat.mul_inv_cancel d hne_d, Rat.mul_one, Rat.div_def]
        have hr : c * b * (b⁻¹ * d⁻¹) = c / d := by
          rw [← Rat.mul_assoc, Rat.mul_assoc c b b⁻¹,
              Rat.mul_inv_cancel b hne_b, Rat.mul_one, Rat.div_def]
        rw [hl, hr] at hmul
        exact hmul
      rw [h1]; exact Rat.le_refl
    · exact Rat.le_of_lt (rat_div_lt_div_of_lt hb hd (Rat.lt_iff_le_and_ne.mpr ⟨h, heq⟩))
  | inr hrev =>
    have heq : a * d = c * b := Rat.le_antisymm h hrev
    have hne_b : b ≠ 0 := (rat_ne_of_lt hb).symm
    have hne_d : d ≠ 0 := (rat_ne_of_lt hd).symm
    have h1 : a / b = c / d := by
      have hmul := congrArg (fun t => t * (b⁻¹ * d⁻¹)) heq
      have hl : a * d * (b⁻¹ * d⁻¹) = a / b := by
        rw [Rat.mul_comm b⁻¹ d⁻¹, ← Rat.mul_assoc, Rat.mul_assoc a d d⁻¹,
            Rat.mul_inv_cancel d hne_d, Rat.mul_one, Rat.div_def]
      have hr : c * b * (b⁻¹ * d⁻¹) = c / d := by
        rw [← Rat.mul_assoc, Rat.mul_assoc c b b⁻¹,
            Rat.mul_inv_cancel b hne_b, Rat.mul_one, Rat.div_def]
      rw [hl, hr] at hmul
      exact hmul
    rw [h1]; exact Rat.le_refl

private theorem rat_sub_div {a b c d : Rat} (hb : b ≠ 0) (hd : d ≠ 0) :
    a / b - c / d = (a * d - c * b) / (b * d) := by
  have hbd : b * d ≠ 0 := by
    intro h0
    have h1 := congrArg (fun t => d⁻¹ * (b⁻¹ * t)) h0
    rw [← Rat.mul_assoc b⁻¹ b d, Rat.inv_mul_cancel b hb, Rat.one_mul,
        Rat.inv_mul_cancel d hd, Rat.mul_zero, Rat.mul_zero] at h1
    exact (by decide : (1 : Rat) ≠ 0) h1
  have hmul : (a / b - c / d) * (b * d) = a * d - c * b := by
    rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, Rat.add_mul, Rat.neg_mul]
    have h1 : a / b * (b * d) = a * d := by
      rw [← Rat.mul_assoc, Rat.div_mul_cancel hb]
    have h2 : c / d * (b * d) = c * b := by
      rw [Rat.mul_comm b d, ← Rat.mul_assoc, Rat.div_mul_cancel hd]
    rw [h1, h2]
  have hdiv := congrArg (· / (b * d)) hmul
  rw [Rat.mul_div_cancel hbd] at hdiv
  exact hdiv

private theorem rat_natCast_pos {n : Nat} (hn : 0 < n) : (0 : Rat) < (n : Rat) :=
  Rat.natCast_lt_natCast.mpr hn

private theorem rat_natCast_nonneg (n : Nat) : (0 : Rat) ≤ (n : Rat) :=
  Rat.natCast_le_natCast.mpr (Nat.zero_le n)

private theorem rat_mul_sub (a b c : Rat) : a * (b - c) = a * b - a * c := by
  rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, Rat.mul_add, Rat.mul_neg]

private theorem rat_sub_mul (a b c : Rat) : (a - b) * c = a * c - b * c := by
  rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, Rat.add_mul, Rat.neg_mul]

private theorem rat_neg_add (a b : Rat) : -(a + b) = -a + -b := by
  have h : (a + b) + -(a + b) = (a + b) + (-a + -b) := by
    rw [Rat.add_neg_cancel, Rat.add_assoc, ← Rat.add_assoc b (-a), Rat.add_comm b (-a),
        Rat.add_assoc (-a), ← Rat.add_assoc, Rat.add_neg_cancel, Rat.add_neg_cancel, Rat.zero_add]
  have h1 := congrArg (fun t => -(a + b) + t) h
  rw [← Rat.add_assoc (-(a + b)) (a + b) (-(a + b)),
      ← Rat.add_assoc (-(a + b)) (a + b) (-a + -b),
      Rat.add_comm (-(a + b)) (a + b),
      Rat.add_neg_cancel, Rat.zero_add, Rat.zero_add] at h1
  exact h1

private theorem rat_neg_sub (a b : Rat) : -(a - b) = b - a := by
  rw [Rat.sub_eq_add_neg, rat_neg_add, Rat.neg_neg, Rat.add_comm, ← Rat.sub_eq_add_neg]

private theorem rat_sub_sub_sub_eq (a b c d : Rat) :
    (a - b) - (c - d) = (a - c) - (b - d) := by
  rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, Rat.sub_eq_add_neg,
      Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, rat_neg_add, rat_neg_add, Rat.neg_neg]
  rw [Rat.add_assoc a (-b), ← Rat.add_assoc (-b) (-c), Rat.add_comm (-b) (-c),
      Rat.add_assoc (-c) (-b) d, ← Rat.add_assoc a (-c)]

private theorem rat_le_num_toNat {q : Rat} (hq : (0 : Rat) ≤ q) : q ≤ (q.num.toNat : Rat) := by
  have hnum_nn : 0 ≤ q.num := Rat.num_nonneg.mpr hq
  have hden_ge1 : (1 : Rat) ≤ (q.den : Rat) := Rat.natCast_le_natCast.mpr q.den_pos
  have hq_eq : q = (q.num : Rat) / (q.den : Rat) := by
    have h := Rat.num_divInt_den q
    rw [Rat.divInt_eq_div] at h
    exact h.symm
  have hcast : ((q.num.toNat : Nat) : Rat) = (q.num : Rat) :=
    congrArg (Int.cast (R := Rat)) (Int.toNat_of_nonneg hnum_nn)
  have hdiv : (q.num : Rat) / (q.den : Rat) ≤ (q.num : Rat) / (1 : Rat) := by
    apply rat_div_le_div_of_le (rat_natCast_pos q.den_pos) (by decide : (0 : Rat) < 1)
    rw [Rat.mul_one]
    have hm := Rat.mul_le_mul_of_nonneg_left hden_ge1 (Rat.intCast_le_intCast.mpr hnum_nn)
    rw [Rat.mul_one] at hm
    exact hm
  have hone : (q.num : Rat) / (1 : Rat) = (q.num : Rat) := by
    rw [Rat.div_def]; have : (1 : Rat)⁻¹ = 1 := by rw [Rat.inv_def]; decide
    rw [this, Rat.mul_one]
  calc q = (q.num : Rat) / (q.den : Rat) := hq_eq
    _ ≤ (q.num : Rat) / (1 : Rat) := hdiv
    _ = (q.num : Rat) := hone
    _ = (q.num.toNat : Rat) := hcast.symm

/-! ## 1. Theorem (T1): Inverse-Correlation Ceiling & Quadratic Coordination Optimum -/

section TheoremT1

/-- Effective independent sample size denominator `1 + (K - 1) * rho`. -/
def nEffDen (K : Nat) (rho : Rat) : Rat :=
  1 + ((K - 1 : Nat) : Rat) * rho

/-- Correlated Condorcet effective independent sample size `N_eff(K, rho) = K / (1 + (K - 1) * rho)`. -/
def nEff (K : Nat) (rho : Rat) : Rat :=
  (K : Rat) / nEffDen K rho

/-- Marginal effective sample gain `Δ(K) = N_eff(K + 1, rho) - N_eff(K, rho)`. -/
def nEffDelta (K : Nat) (rho : Rat) : Rat :=
  nEff (K + 1) rho - nEff K rho

/-- Quadratic pairwise coordination overhead `c_coord * K * (K - 1) / 2` (Parkinson / Brooks). -/
def coordCost (c : Rat) (K : Nat) : Rat :=
  c * ((K * (K - 1) : Nat) : Rat) / (2 : Rat)

/-- Net utility combining effective independent samples and quadratic coordination overhead. -/
def netUtility (v c rho : Rat) (K : Nat) : Rat :=
  v * nEff K rho - coordCost c K

theorem nEffDen_pos {rho : Rat} (hrho : (0 : Rat) ≤ rho) (K : Nat) :
    (0 : Rat) < nEffDen K rho := by
  unfold nEffDen
  exact rat_add_pos_of_pos_of_nonneg (by decide : (0 : Rat) < 1)
    (rat_mul_nonneg (rat_natCast_nonneg (K - 1)) hrho)

theorem nEffDen_ge_one {rho : Rat} (hrho : (0 : Rat) ≤ rho) (K : Nat) :
    (1 : Rat) ≤ nEffDen K rho := by
  unfold nEffDen
  have h := Rat.add_le_add_left (c := (1 : Rat)).mpr (rat_mul_nonneg (rat_natCast_nonneg (K - 1)) hrho)
  rw [Rat.add_zero] at h
  exact h

theorem nEff_at_one (rho : Rat) : nEff 1 rho = 1 := by
  unfold nEff nEffDen
  have h0 : ((1 - 1 : Nat) : Rat) = 0 := rfl
  have h1 : ((1 : Nat) : Rat) = 1 := rfl
  rw [h0, h1, Rat.zero_mul, Rat.add_zero, Rat.div_def]
  have hinv1 : (1 : Rat)⁻¹ = 1 := by rw [Rat.inv_def]; decide
  rw [hinv1, Rat.mul_one]

/-- Total correlation (`rho = 1`) collapses `N_eff(K, 1) = 1` for EVERY `K ≥ 1`. -/
theorem nEff_rho_one {K : Nat} (hK : 1 ≤ K) : nEff K 1 = 1 := by
  unfold nEff nEffDen
  rw [Rat.mul_one]
  have hsum : (1 : Rat) + ((K - 1 : Nat) : Rat) = (K : Rat) := by
    have h1 : (1 : Rat) = ((1 : Nat) : Rat) := rfl
    rw [h1, ← Rat.natCast_add]
    exact congrArg (Nat.cast (R := Rat)) (by omega)
  rw [hsum, Rat.div_def]
  exact Rat.mul_inv_cancel (K : Rat) (rat_ne_of_lt (rat_natCast_pos (by omega : 0 < K))).symm

/--
**(T1a) Strict Inverse-Correlation Ceiling (`nEff_lt_inv_rho`).**
For any correlation `0 < rho < 1` and any parallel width `K ≥ 1`, `N_eff(K, rho) < 1 / rho`
(and `≤ 1 / rho` for `0 < rho ≤ 1`).
-/
theorem nEff_lt_inv_rho {rho : Rat} (hrho_pos : (0 : Rat) < rho) (hrho_lt : rho < 1)
    {K : Nat} (hK : 1 ≤ K) :
    nEff K rho < (1 : Rat) / rho := by
  unfold nEff
  apply rat_div_lt_div_of_lt (nEffDen_pos (Rat.le_of_lt hrho_pos) K) hrho_pos
  rw [Rat.one_mul]
  unfold nEffDen
  have hKsplit : (K : Rat) = ((K - 1 : Nat) : Rat) + 1 := by
    have h1 : (1 : Rat) = ((1 : Nat) : Rat) := rfl
    rw [h1, ← Rat.natCast_add]
    exact congrArg (Nat.cast (R := Rat)) (by omega)
  rw [hKsplit, Rat.add_mul, Rat.one_mul, Rat.add_comm (1 : Rat)]
  exact rat_add_lt_add_left hrho_lt

theorem nEff_le_inv_rho {rho : Rat} (hrho_pos : (0 : Rat) < rho) (hrho_le : rho ≤ 1)
    {K : Nat} (hK : 1 ≤ K) :
    nEff K rho ≤ (1 : Rat) / rho := by
  by_cases h1 : rho = 1
  · subst h1
    rw [nEff_rho_one hK, Rat.div_def, Rat.one_mul]
    have hinv1 : (1 : Rat)⁻¹ = 1 := by rw [Rat.inv_def]; decide
    rw [hinv1]; exact Rat.le_refl
  · exact Rat.le_of_lt (nEff_lt_inv_rho hrho_pos (Rat.lt_iff_le_and_ne.mpr ⟨hrho_le, h1⟩) hK)

/--
**(T1b) Closed-Form Marginal Gain (`nEff_marginal_closed_form`).**
For `0 ≤ rho` and `1 ≤ K`:
`N_eff(K + 1, rho) - N_eff(K, rho) = (1 - rho) / ((1 + (K - 1) * rho) * (1 + K * rho))`.
-/
theorem nEff_marginal_closed_form {rho : Rat} (hrho : (0 : Rat) ≤ rho) {K : Nat} (hK : 1 ≤ K) :
    nEffDelta K rho = (1 - rho) / (nEffDen K rho * nEffDen (K + 1) rho) := by
  unfold nEffDelta nEff
  have hdn1 : nEffDen (K + 1) rho ≠ 0 := (rat_ne_of_lt (nEffDen_pos hrho (K + 1))).symm
  have hdn0 : nEffDen K rho ≠ 0 := (rat_ne_of_lt (nEffDen_pos hrho K)).symm
  rw [rat_sub_div hdn1 hdn0, Rat.mul_comm (nEffDen (K + 1) rho) (nEffDen K rho)]
  congr 1
  unfold nEffDen
  have hsub : K + 1 - 1 = K := Nat.add_sub_cancel K 1
  rw [hsub]
  have hKsplit : (K : Rat) = ((K - 1 : Nat) : Rat) + 1 := by
    have h1 : (1 : Rat) = ((1 : Nat) : Rat) := rfl
    rw [h1, ← Rat.natCast_add]
    exact congrArg (Nat.cast (R := Rat)) (by omega)
  have hKp1 : ((K + 1 : Nat) : Rat) = (K : Rat) + 1 := by
    rw [Rat.natCast_add]; rfl
  let m : Rat := ((K - 1 : Nat) : Rat)
  change ((K + 1 : Nat) : Rat) * (1 + m * rho) - (K : Rat) * (1 + (K : Rat) * rho) = 1 - rho
  rw [hKp1, hKsplit]
  change (m + 1 + 1) * (1 + m * rho) - (m + 1) * (1 + (m + 1) * rho) = 1 - rho
  rw [Rat.mul_add (m + 1 + 1), Rat.mul_one,
      Rat.mul_add (m + 1), Rat.mul_one,
      Rat.add_mul (m + 1) 1 (m * rho), Rat.one_mul,
      Rat.add_mul m 1 rho, Rat.one_mul,
      Rat.mul_add (m + 1) (m * rho) rho,
      Rat.add_comm ((m + 1) + 1) ((m + 1) * (m * rho) + m * rho)]
  -- Compare: ((m + 1)*(m*rho) + m*rho + ((m + 1) + 1)) - ((m + 1) + ((m + 1)*(m*rho) + (m + 1)*rho)) = 1 - rho
  have hlhs : ((m + 1) * (m * rho) + m * rho) + ((m + 1) + 1) =
      ((m + 1) + ((m + 1) * (m * rho) + m * rho)) + 1 := by
    rw [← Rat.add_assoc ((m + 1) * (m * rho) + m * rho) (m + 1) 1,
        Rat.add_comm ((m + 1) * (m * rho) + m * rho) (m + 1)]
  have hrhs : (m + 1) + ((m + 1) * (m * rho) + (m + 1) * rho) =
      ((m + 1) + ((m + 1) * (m * rho) + m * rho)) + rho := by
    rw [Rat.add_mul m 1 rho, Rat.one_mul,
        ← Rat.add_assoc ((m + 1) * (m * rho)) (m * rho) rho,
        ← Rat.add_assoc (m + 1)]
  rw [hlhs, hrhs, Rat.sub_eq_add_neg, rat_neg_add,
      Rat.add_assoc, ← Rat.add_assoc (1 : Rat), Rat.add_comm (1 : Rat) (-((m + 1) + ((m + 1) * (m * rho) + m * rho))),
      Rat.add_assoc (-((m + 1) + ((m + 1) * (m * rho) + m * rho))), ← Rat.add_assoc,
      Rat.add_neg_cancel, Rat.zero_add, ← Rat.sub_eq_add_neg]

/-- **(T1c) Strict Monotonicity in `K` (`nEff_strict_mono`)**: for `0 < rho < 1`, `N_eff(K) < N_eff(K+1)`. -/
theorem nEff_strict_mono {rho : Rat} (hrho_pos : (0 : Rat) < rho) (hrho_lt : rho < 1)
    {K : Nat} (hK : 1 ≤ K) :
    nEff K rho < nEff (K + 1) rho := by
  rw [← rat_sub_pos_iff]
  change (0 : Rat) < nEffDelta K rho
  rw [nEff_marginal_closed_form (Rat.le_of_lt hrho_pos) hK]
  exact rat_div_pos (rat_sub_pos_iff.mpr hrho_lt)
    (rat_mul_pos (nEffDen_pos (Rat.le_of_lt hrho_pos) K) (nEffDen_pos (Rat.le_of_lt hrho_pos) (K + 1)))

/-- **(T1d) Strictly Diminishing Marginal Returns (`nEff_marginal_strict_decreasing`)**. -/
theorem nEff_marginal_strict_decreasing {rho : Rat} (hrho_pos : (0 : Rat) < rho) (hrho_lt : rho < 1)
    {K : Nat} (hK : 1 ≤ K) :
    nEffDelta (K + 1) rho < nEffDelta K rho := by
  rw [nEff_marginal_closed_form (Rat.le_of_lt hrho_pos) (Nat.le_succ_of_le hK),
      nEff_marginal_closed_form (Rat.le_of_lt hrho_pos) hK]
  have hd0 := nEffDen_pos (Rat.le_of_lt hrho_pos) K
  have hd1 := nEffDen_pos (Rat.le_of_lt hrho_pos) (K + 1)
  have hd2 := nEffDen_pos (Rat.le_of_lt hrho_pos) (K + 2)
  apply rat_div_lt_div_of_lt (rat_mul_pos hd1 hd2) (rat_mul_pos hd0 hd1)
  apply Rat.mul_lt_mul_of_pos_left _ (rat_sub_pos_iff.mpr hrho_lt)
  rw [Rat.mul_comm (nEffDen (K + 1) rho) (nEffDen (K + 2) rho)]
  apply Rat.mul_lt_mul_of_pos_right _ hd1
  unfold nEffDen
  apply rat_add_lt_add_left
  apply Rat.mul_lt_mul_of_pos_right _ hrho_pos
  exact Rat.natCast_lt_natCast.mpr (by omega)

/--
**(T1e) Exact `O(1 / (rho^2 * K^2))` Inverse-Quadratic Marginal Decay (`nEff_marginal_inv_quad_decay`).**
For `0 < rho < 1` and `K ≥ 2`:
`Δ(K) = N_eff(K + 1, rho) - N_eff(K, rho) < (1 - rho) / (rho * rho * (K - 1) * K)`
and `Δ(K) ≤ 1 - rho ≤ 1` for all `K ≥ 1`.
-/
theorem nEff_marginal_inv_quad_decay {rho : Rat} (hrho_pos : (0 : Rat) < rho) (hrho_lt : rho < 1)
    {K : Nat} (hK : 2 ≤ K) :
    nEffDelta K rho <
      (1 - rho) / (rho * rho * ((K - 1 : Nat) : Rat) * (K : Rat)) := by
  rw [nEff_marginal_closed_form (Rat.le_of_lt hrho_pos) (by omega : 1 ≤ K)]
  have hKm1_pos : (0 : Rat) < ((K - 1 : Nat) : Rat) := rat_natCast_pos (by omega)
  have hK_pos : (0 : Rat) < (K : Rat) := rat_natCast_pos (by omega)
  have hd_lo : (0 : Rat) < rho * rho * ((K - 1 : Nat) : Rat) * (K : Rat) :=
    rat_mul_pos (rat_mul_pos (rat_mul_pos hrho_pos hrho_pos) hKm1_pos) hK_pos
  have hd_hi : (0 : Rat) < nEffDen K rho * nEffDen (K + 1) rho :=
    rat_mul_pos (nEffDen_pos (Rat.le_of_lt hrho_pos) K) (nEffDen_pos (Rat.le_of_lt hrho_pos) (K + 1))
  apply rat_div_lt_div_of_lt hd_hi hd_lo
  apply Rat.mul_lt_mul_of_pos_left _ (rat_sub_pos_iff.mpr hrho_lt)
  have h1 : ((K - 1 : Nat) : Rat) * rho < nEffDen K rho := by
    unfold nEffDen
    have h := rat_add_lt_add_right (c := ((K - 1 : Nat) : Rat) * rho) (by decide : (0 : Rat) < 1)
    rw [Rat.zero_add] at h
    exact h
  have h2 : (K : Rat) * rho < nEffDen (K + 1) rho := by
    unfold nEffDen
    rw [Nat.add_sub_cancel]
    have h := rat_add_lt_add_right (c := (K : Rat) * rho) (by decide : (0 : Rat) < 1)
    rw [Rat.zero_add] at h
    exact h
  have hprod : (((K - 1 : Nat) : Rat) * rho) * ((K : Rat) * rho) <
      nEffDen K rho * nEffDen (K + 1) rho :=
    rat_lt_trans
      (Rat.mul_lt_mul_of_pos_right h1 (rat_mul_pos hK_pos hrho_pos))
      (Rat.mul_lt_mul_of_pos_left h2 (nEffDen_pos (Rat.le_of_lt hrho_pos) K))
  have hrearr : rho * rho * ((K - 1 : Nat) : Rat) * (K : Rat) =
      (((K - 1 : Nat) : Rat) * rho) * ((K : Rat) * rho) := by
    rw [Rat.mul_assoc rho rho (((K - 1 : Nat) : Rat)),
        Rat.mul_comm rho (((K - 1 : Nat) : Rat)),
        ← Rat.mul_assoc rho (((K - 1 : Nat) : Rat)) rho,
        Rat.mul_comm rho (((K - 1 : Nat) : Rat)),
        Rat.mul_assoc ((((K - 1 : Nat) : Rat) * rho)) rho (K : Rat),
        Rat.mul_comm rho (K : Rat)]
  rw [hrearr]
  exact hprod

theorem nEffDelta_le_one {rho : Rat} (hrho_nn : (0 : Rat) ≤ rho) (hrho_le : rho ≤ 1)
    {K : Nat} (hK : 1 ≤ K) :
    nEffDelta K rho ≤ 1 := by
  rw [nEff_marginal_closed_form hrho_nn hK]
  have hd_ge1 : (1 : Rat) ≤ nEffDen K rho * nEffDen (K + 1) rho := by
    have h1 := nEffDen_ge_one hrho_nn K
    have h2 := nEffDen_ge_one hrho_nn (K + 1)
    have hm := rat_mul_le_mul_of_nonneg_right h1 (Rat.le_of_lt (nEffDen_pos hrho_nn (K + 1)))
    rw [Rat.one_mul] at hm
    exact Rat.le_trans h2 hm
  have hnum_le : 1 - rho ≤ 1 := by
    have h := Rat.add_le_add_left (c := (1 : Rat)).mpr (show -rho ≤ 0 by
      have := Rat.add_le_add_left (c := -rho).mpr hrho_nn
      rw [Rat.add_zero, Rat.add_comm (-rho) rho, Rat.add_neg_cancel] at this
      exact this)
    rw [Rat.add_zero, ← Rat.sub_eq_add_neg] at h
    exact h
  have hnum_nn : (0 : Rat) ≤ 1 - rho := rat_sub_nonneg_iff.mpr hrho_le
  have hden_pos : (0 : Rat) < nEffDen K rho * nEffDen (K + 1) rho :=
    rat_mul_pos (nEffDen_pos hrho_nn K) (nEffDen_pos hrho_nn (K + 1))
  have hdiv : (1 - rho) / (nEffDen K rho * nEffDen (K + 1) rho) ≤ (1 - rho) / (1 : Rat) := by
    apply rat_div_le_div_of_le hden_pos (by decide : (0 : Rat) < 1)
    rw [Rat.mul_one]
    have hm := Rat.mul_le_mul_of_nonneg_left hd_ge1 hnum_nn
    rw [Rat.mul_one] at hm
    exact hm
  have hone : (1 - rho) / (1 : Rat) = 1 - rho := by
    rw [Rat.div_def]; have : (1 : Rat)⁻¹ = 1 := by rw [Rat.inv_def]; decide
    rw [this, Rat.mul_one]
  rw [hone] at hdiv
  exact Rat.le_trans hdiv hnum_le

theorem coordCost_step {c : Rat} {K : Nat} (hK : 1 ≤ K) :
    coordCost c (K + 1) - coordCost c K = c * (K : Rat) := by
  unfold coordCost
  have h2ne : (2 : Rat) ≠ 0 := by decide
  rw [Nat.add_sub_cancel]
  have hnat : (K + 1) * K = K * (K - 1) + 2 * K := by
    cases K with
    | zero => omega
    | succ m =>
      simp only [Nat.add_sub_cancel]
      rw [Nat.add_mul (m + 1) 1 (m + 1), Nat.one_mul, Nat.mul_add (m + 1) m 1, Nat.mul_one]
      omega
  have hcast : (((K + 1) * K : Nat) : Rat) = ((K * (K - 1) : Nat) : Rat) + (2 : Rat) * (K : Rat) := by
    rw [hnat, Rat.natCast_add, Rat.natCast_mul 2 K]
    rfl
  rw [hcast, Rat.mul_add, Rat.div_def, Rat.div_def, Rat.add_mul, Rat.sub_eq_add_neg,
      Rat.add_comm (c * ((K * (K - 1) : Nat) : Rat) * (2 : Rat)⁻¹),
      Rat.add_assoc, Rat.add_neg_cancel, Rat.add_zero]
  rw [Rat.mul_comm (2 : Rat) (K : Rat), ← Rat.mul_assoc c (K : Rat) 2,
      Rat.mul_assoc (c * (K : Rat)) 2 (2 : Rat)⁻¹, Rat.mul_inv_cancel 2 h2ne, Rat.mul_one]

/-- Helper: finite argmax over `{1, ..., n}` for any function `f : Nat → Rat`. -/
private def argmaxRange (f : Nat → Rat) : Nat → Nat
  | 0 => 1
  | n + 1 =>
    let best := argmaxRange f n
    if f best ≤ f (n + 1) then n + 1 else best

private theorem argmaxRange_spec (f : Nat → Rat) (n : Nat) (hn : 1 ≤ n) :
    1 ≤ argmaxRange f n ∧ argmaxRange f n ≤ n ∧
      ∀ K : Nat, 1 ≤ K → K ≤ n → f K ≤ f (argmaxRange f n) := by
  induction n with
  | zero => omega
  | succ n ih =>
    by_cases hn0 : n = 0
    · subst hn0
      unfold argmaxRange
      dsimp only
      split
      · refine ⟨by omega, by omega, ?_⟩
        intro K hK1 hK2
        have hKe : K = 1 := by omega
        subst hKe; exact Rat.le_refl
      · refine ⟨by unfold argmaxRange; omega, by unfold argmaxRange; omega, ?_⟩
        intro K hK1 hK2
        have hKe : K = 1 := by omega
        subst hKe; unfold argmaxRange; exact Rat.le_refl
    · have hn1 : 1 ≤ n := by omega
      have ⟨h1, h2, h3⟩ := ih hn1
      unfold argmaxRange
      dsimp only
      split
      · rename_i hle
        refine ⟨by omega, Nat.le_refl _, ?_⟩
        intro K hK1 hK2
        by_cases hlast : K = n + 1
        · subst hlast; exact Rat.le_refl
        · exact Rat.le_trans (h3 K hK1 (by omega)) hle
      · rename_i hnot
        have hgt : f (n + 1) ≤ f (argmaxRange f n) := by
          cases Rat.le_total (a := f (argmaxRange f n)) (b := f (n + 1)) with
          | inl h => exact absurd h hnot
          | inr h => exact h
        refine ⟨h1, by omega, ?_⟩
        intro K hK1 hK2
        by_cases hlast : K = n + 1
        · subst hlast; exact hgt
        · exact h3 K hK1 (by omega)

/--
**(T1f) Finite Interior Coordination Optimum (`coordination_net_utility_finite_optimum`).**
For any value scale `v > 0`, pairwise coordination cost `c > 0`, and correlation `0 ≤ rho ≤ 1`:
there exists an explicit finite turning threshold `K_turn ≥ 1` such that:
  1. For EVERY `K ≥ K_turn`, adding another branch strictly reduces net utility:
     `netUtility v c rho (K + 1) < netUtility v c rho K`;
  2. Net utility attains a finite global maximum `K* ∈ [1, K_turn]` over ALL `K ≥ 1`.
-/
theorem coordination_net_utility_finite_optimum {v c rho : Rat}
    (hv : (0 : Rat) < v) (hc : (0 : Rat) < c) (hrho_nn : (0 : Rat) ≤ rho) (hrho_le : rho ≤ 1) :
    ∃ K_turn : Nat, 1 ≤ K_turn ∧
      (∀ K : Nat, K_turn ≤ K → netUtility v c rho (K + 1) < netUtility v c rho K) ∧
      (∃ K_star : Nat, 1 ≤ K_star ∧ K_star ≤ K_turn ∧
        ∀ K : Nat, 1 ≤ K → netUtility v c rho K ≤ netUtility v c rho K_star) := by
  let q : Rat := v / c
  let K_turn : Nat := q.num.toNat + 1
  have hKturn_ge1 : 1 ≤ K_turn := by omega
  have hq_lt_Kturn : q < (K_turn : Rat) :=
    rat_lt_of_le_of_lt (rat_le_num_toNat (Rat.le_of_lt (rat_div_pos hv hc)))
      (Rat.natCast_lt_natCast.mpr (by dsimp [K_turn]; omega))
  have hDec : ∀ K : Nat, K_turn ≤ K → netUtility v c rho (K + 1) < netUtility v c rho K := by
    intro K hKge
    have hK1 : 1 ≤ K := by omega
    have hStepEq : netUtility v c rho (K + 1) - netUtility v c rho K =
        v * nEffDelta K rho - c * (K : Rat) := by
      unfold netUtility nEffDelta
      rw [rat_sub_sub_sub_eq, ← rat_mul_sub, coordCost_step hK1]
    have hDeltaLe : v * nEffDelta K rho ≤ v := by
      have hm := Rat.mul_le_mul_of_nonneg_left (nEffDelta_le_one hrho_nn hrho_le hK1) (Rat.le_of_lt hv)
      rw [Rat.mul_one] at hm
      exact hm
    have hv_lt_cK : v < c * (K : Rat) := by
      have hq_lt_K : q < (K : Rat) :=
        rat_lt_of_lt_of_le hq_lt_Kturn (Rat.natCast_le_natCast.mpr hKge)
      have hm := Rat.mul_lt_mul_of_pos_left hq_lt_K hc
      have hcancel : c * q = v := by
        dsimp [q]; rw [Rat.mul_comm, Rat.div_mul_cancel (rat_ne_of_lt hc).symm]
      rw [hcancel] at hm
      exact hm
    have hDiffNeg : netUtility v c rho (K + 1) < netUtility v c rho K := by
      rw [← rat_sub_pos_iff]
      have hneg := congrArg (fun t => -t) hStepEq
      rw [rat_neg_sub, rat_neg_sub] at hneg
      rw [hneg]
      exact rat_sub_pos_iff.mpr (rat_lt_of_le_of_lt hDeltaLe hv_lt_cK)
    exact hDiffNeg
  have hTailLe : ∀ K : Nat, K_turn ≤ K → netUtility v c rho K ≤ netUtility v c rho K_turn := by
    intro K hKge
    let d : Nat := K - K_turn
    have hKeq : K = K_turn + d := by omega
    rw [hKeq]
    induction d with
    | zero => rw [Nat.add_zero]; exact Rat.le_refl
    | succ d ih =>
      have hstep := Rat.le_of_lt (hDec (K_turn + d) (by omega))
      exact Rat.le_trans hstep ih
  let K_star := argmaxRange (netUtility v c rho) K_turn
  have ⟨hs1, hs2, hs3⟩ := argmaxRange_spec (netUtility v c rho) K_turn hKturn_ge1
  refine ⟨K_turn, hKturn_ge1, hDec, K_star, hs1, hs2, ?_⟩
  intro K hK1
  by_cases hle : K ≤ K_turn
  · exact hs3 K hK1 hle
  · have hge : K_turn ≤ K := by omega
    exact Rat.le_trans (hTailLe K hge) (hs3 K_turn hKturn_ge1 (Nat.le_refl _))

end TheoremT1

/-! ## 2. Theorem (T2): Pareto-Optimal `(K*, S*)` CounterfactualSNARK + Groth16 Allocation Law -/

section TheoremT2

/-- Total cost of `M` internal rollouts plus `S` external ZK proofs. -/
def allocationCost (M S : Nat) (c_roll c_zk : Rat) : Rat :=
  (M : Rat) * c_roll + (S : Rat) * c_zk

/-- External soundness predicate: every irreversible trust-boundary crossing `b < B` has a valid proof. -/
def externalBoundariesCovered (B : Nat) (provedBoundary : Fin B → Bool) : Prop :=
  ∀ b : Fin B, provedBoundary b = true

/--
**(T2a) Boundary-Only Batched Proving Strictly Dominates Eager Per-Step Proving.**
Keeping `S = 0` on the `M - B` internal rolled-back explorations and emitting `S = 1` batched proof
per irreversible trust-boundary crossing (`S = B`) achieves identical external boundary soundness
while strictly saving `(M - B) * c_zk > 0` compared to eager per-step proving (`S = M`).
-/
theorem boundary_batch_proving_dominates_eager
    {M B : Nat} (hB_lt_M : B < M) {c_roll c_zk : Rat} (hzk_pos : (0 : Rat) < c_zk) :
    allocationCost M M c_roll c_zk - allocationCost M B c_roll c_zk =
      ((M - B : Nat) : Rat) * c_zk
    ∧
    allocationCost M B c_roll c_zk < allocationCost M M c_roll c_zk
    ∧
    externalBoundariesCovered B (fun _ => true) := by
  have hDiff : allocationCost M M c_roll c_zk - allocationCost M B c_roll c_zk =
      ((M - B : Nat) : Rat) * c_zk := by
    unfold allocationCost
    have hsplit : (M : Rat) = (B : Rat) + ((M - B : Nat) : Rat) := by
      rw [← Rat.natCast_add]
      exact congrArg (Nat.cast (R := Rat)) (by omega)
    let base : Rat := (M : Rat) * c_roll
    change (base + (M : Rat) * c_zk) - (base + (B : Rat) * c_zk) = ((M - B : Nat) : Rat) * c_zk
    rw [hsplit, Rat.add_mul (B : Rat) ((M - B : Nat) : Rat) c_zk,
        ← Rat.add_assoc base ((B : Rat) * c_zk) (((M - B : Nat) : Rat) * c_zk),
        Rat.sub_eq_add_neg, Rat.add_comm (base + (B : Rat) * c_zk),
        Rat.add_assoc, Rat.add_neg_cancel, Rat.add_zero]
  have hPos : (0 : Rat) < ((M - B : Nat) : Rat) * c_zk :=
    rat_mul_pos (rat_natCast_pos (by omega : 0 < M - B)) hzk_pos
  refine ⟨hDiff, ?_, fun _ => rfl⟩
  rw [← rat_sub_pos_iff, hDiff]
  exact hPos

/-- Single monotonic commit-or-keep transition: accept candidate iff hard invariants hold AND score does not regress. -/
def commitOrKeepStep {State : Type} (Inv : State → Prop) [DecidablePred Inv]
    (score : State → Rat) (cur cand : State) : State :=
  if Inv cand ∧ score cur ≤ score cand then cand else cur

/-- Multi-step monotonic commit-or-keep search over arbitrary finite proposal sequences. -/
def commitOrKeepRun {State : Type} (Inv : State → Prop) [DecidablePred Inv]
    (score : State → Rat) : State → List State → State
  | cur, [] => cur
  | cur, p :: ps => commitOrKeepRun Inv score (commitOrKeepStep Inv score cur p) ps

/--
**(T2b) Monotonic Commit-or-Keep Invariant Preservation & Non-Regression Theorem.**
Across arbitrary search depth `ps : List State`:
  1. Hard invariants are preserved (`Inv s0 → Inv (commitOrKeepRun Inv score s0 ps)`);
  2. Objective score never regresses (`score s0 ≤ score (commitOrKeepRun Inv score s0 ps)`);
  3. If any valid proposal in `ps` strictly improves score, the final committed state strictly improves score.
-/
theorem monotonic_commit_or_keep_invariants {State : Type}
    (Inv : State → Prop) [DecidablePred Inv] (score : State → Rat)
    (s0 : State) (hInv0 : Inv s0) (ps : List State) :
    Inv (commitOrKeepRun Inv score s0 ps)
    ∧ score s0 ≤ score (commitOrKeepRun Inv score s0 ps)
    ∧ ((∃ p ∈ ps, Inv p ∧ score s0 < score p) →
        score s0 < score (commitOrKeepRun Inv score s0 ps)) := by
  have hStep : ∀ cur cand, Inv cur →
      Inv (commitOrKeepStep Inv score cur cand) ∧
      score cur ≤ score (commitOrKeepStep Inv score cur cand) := by
    intro cur cand hCur
    unfold commitOrKeepStep
    split
    · rename_i h; exact ⟨h.1, h.2⟩
    · exact ⟨hCur, Rat.le_refl⟩
  have hCore : ∀ (s : State) (xs : List State), Inv s →
      Inv (commitOrKeepRun Inv score s xs) ∧ score s ≤ score (commitOrKeepRun Inv score s xs) := by
    intro s xs
    induction xs generalizing s with
    | nil => intro hs; exact ⟨hs, Rat.le_refl⟩
    | cons x xs ih =>
      intro hs
      have ⟨h1, h2⟩ := hStep s x hs
      have ⟨h3, h4⟩ := ih (commitOrKeepStep Inv score s x) h1
      exact ⟨h3, Rat.le_trans h2 h4⟩
  have hStrict : ∀ (s : State) (xs : List State), Inv s →
      (∃ p ∈ xs, Inv p ∧ score s < score p) →
      score s < score (commitOrKeepRun Inv score s xs) := by
    intro s xs
    induction xs generalizing s with
    | nil => intro _ ⟨_, hm, _⟩; cases hm
    | cons x xs ih =>
      intro hs ⟨p, hpMem, hpInv, hpBetter⟩
      simp only [commitOrKeepRun]
      have ⟨hInv1, hSc1⟩ := hStep s x hs
      rcases List.mem_cons.mp hpMem with rfl | hInTail
      · have hTake : commitOrKeepStep Inv score s p = p := by
          unfold commitOrKeepStep
          have hcond : Inv p ∧ score s ≤ score p := ⟨hpInv, Rat.le_of_lt hpBetter⟩
          split
          · rfl
          · contradiction
        rw [hTake]
        exact rat_lt_of_lt_of_le hpBetter (hCore p xs hpInv).2
      · let s1 := commitOrKeepStep Inv score s x
        by_cases hCmp : score s1 < score p
        · exact rat_lt_of_le_of_lt hSc1 (ih s1 hInv1 ⟨p, hInTail, hpInv, hCmp⟩)
        · have hGe : score p ≤ score s1 := by
            cases Rat.le_total (a := score p) (b := score s1) with
            | inl h => exact h
            | inr h =>
              by_cases heq : score s1 = score p
              · rw [heq]; exact Rat.le_refl
              · exact absurd (Rat.lt_iff_le_and_ne.mpr ⟨h, heq⟩) hCmp
          exact rat_lt_of_lt_of_le (rat_lt_of_lt_of_le hpBetter hGe) (hCore s1 xs hInv1).2
  have ⟨hInvF, hScF⟩ := hCore s0 ps hInv0
  exact ⟨hInvF, hScF, hStrict s0 ps hInv0⟩

/-- Sequential geometric failure decay `q_0 * r^t`. -/
def ratPow (a : Rat) : Nat → Rat
  | 0 => 1
  | n + 1 => a * ratPow a n

private theorem ratPow_pos {a : Rat} (ha : (0 : Rat) < a) (n : Nat) : (0 : Rat) < ratPow a n := by
  induction n with
  | zero => simp only [ratPow]; decide
  | succ n ih => exact rat_mul_pos ha ih

private theorem ratPow_mul (a b : Rat) (n : Nat) :
    ratPow (a * b) n = ratPow a n * ratPow b n := by
  induction n with
  | zero => simp [ratPow]
  | succ n ih =>
    simp only [ratPow]
    rw [ih, Rat.mul_assoc a b, ← Rat.mul_assoc b (ratPow a n),
        Rat.mul_comm b (ratPow a n), Rat.mul_assoc (ratPow a n) b, ← Rat.mul_assoc a (ratPow a n)]

private theorem ratPow_one (n : Nat) : ratPow (1 : Rat) n = 1 := by
  induction n with
  | zero => rfl
  | succ n ih => simp [ratPow, ih]

/-- Constructive Bernoulli's inequality over `Rat`: `1 + n * d ≤ (1 + d)^n` for `0 ≤ d`. -/
theorem rat_bernoulli {d : Rat} (hd : (0 : Rat) ≤ d) (n : Nat) :
    1 + (n : Rat) * d ≤ ratPow (1 + d) n := by
  induction n with
  | zero =>
    simp only [ratPow]
    have h0 : ((0 : Nat) : Rat) = 0 := rfl
    rw [h0, Rat.zero_mul, Rat.add_zero]; exact Rat.le_refl
  | succ n ih =>
    simp only [ratPow]
    have h1d_nn : (0 : Rat) ≤ 1 + d := Rat.le_of_lt (rat_add_pos_of_pos_of_nonneg (by decide) hd)
    have hm := Rat.mul_le_mul_of_nonneg_left ih h1d_nn
    have hexp : (1 + d) * (1 + (n : Rat) * d) =
        (1 + ((n + 1 : Nat) : Rat) * d) + (n : Rat) * (d * d) := by
      rw [Rat.add_mul 1 d, Rat.one_mul, Rat.mul_add d 1, Rat.mul_one,
          Rat.natCast_add, show ((1 : Nat) : Rat) = 1 from rfl,
          Rat.add_mul (n : Rat) 1 d, Rat.one_mul,
          Rat.mul_comm d ((n : Rat) * d), Rat.mul_assoc (n : Rat) d d]
      rw [← Rat.add_assoc (1 + (n : Rat) * d) d ((n : Rat) * (d * d)),
          Rat.add_assoc (1 : Rat) ((n : Rat) * d) d]
    rw [hexp] at hm
    have hsq_nn : (0 : Rat) ≤ (n : Rat) * (d * d) :=
      rat_mul_nonneg (rat_natCast_nonneg n) (rat_mul_nonneg hd hd)
    have hle : 1 + ((n + 1 : Nat) : Rat) * d ≤
        (1 + ((n + 1 : Nat) : Rat) * d) + (n : Rat) * (d * d) := by
      have h := Rat.add_le_add_left (c := 1 + ((n + 1 : Nat) : Rat) * d).mpr hsq_nn
      rw [Rat.add_zero] at h
      exact h
    exact Rat.le_trans hle hm

/--
**(T2c) Sequential Counterfactual Refinement Dominates Correlated Parallel Best-of-`K`.**
Whenever correlation caps parallel best-of-`K` failure probability above a positive floor
`q_floor > 0` (`∀ K ≥ 1, q_floor ≤ q_par K`), while sequential counterfactual refinement contracts
failure probability by `r ∈ (0, 1)` per step (`q_0 * r^T`), there exists a finite depth `T`
strictly beating EVERY parallel width `K ≥ 1`.
-/
theorem sequential_counterfactual_dominates_correlated_parallel
    {q0 q_floor r : Rat} (hq0 : (0 : Rat) < q0) (hqf : (0 : Rat) < q_floor)
    (hr_pos : (0 : Rat) < r) (hr_lt : r < 1)
    (q_par : Nat → Rat) (hFloor : ∀ K : Nat, 1 ≤ K → q_floor ≤ q_par K) :
    ∃ T : Nat, ∀ K : Nat, 1 ≤ K → q0 * ratPow r T < q_par K := by
  let d : Rat := (1 - r) / r
  have hd_pos : (0 : Rat) < d := rat_div_pos (rat_sub_pos_iff.mpr hr_lt) hr_pos
  have h1d_eq : 1 + d = r⁻¹ := by
    dsimp [d]
    have hr_ne : r ≠ 0 := (rat_ne_of_lt hr_pos).symm
    have hmul : (1 + (1 - r) / r) * r = 1 := by
      rw [Rat.add_mul, Rat.one_mul, Rat.div_mul_cancel hr_ne,
          Rat.sub_eq_add_neg, Rat.add_comm r (1 + -r), Rat.add_assoc,
          Rat.add_comm (-r) r, Rat.add_neg_cancel, Rat.add_zero]
    have h2 := congrArg (fun t => t * r⁻¹) hmul
    rw [Rat.mul_assoc, Rat.mul_inv_cancel r hr_ne, Rat.mul_one, Rat.one_mul] at h2
    exact h2
  let ratio : Rat := (q0 / q_floor) / d
  let T : Nat := ratio.num.toNat + 1
  have hratio_lt_T : ratio < (T : Rat) :=
    rat_lt_of_le_of_lt (rat_le_num_toNat (Rat.le_of_lt (rat_div_pos (rat_div_pos hq0 hqf) hd_pos)))
      (Rat.natCast_lt_natCast.mpr (by dsimp [T]; omega))
  refine ⟨T, ?_⟩
  intro K hK
  have hbern := rat_bernoulli (Rat.le_of_lt hd_pos) T
  have hTd_gt : q0 / q_floor < (T : Rat) * d := by
    have hm := Rat.mul_lt_mul_of_pos_right hratio_lt_T hd_pos
    dsimp [ratio] at hm
    rw [Rat.div_mul_cancel (rat_ne_of_lt hd_pos).symm] at hm
    exact hm
  have hpow_gt : q0 / q_floor < ratPow (1 + d) T := by
    have h1 : (T : Rat) * d < 1 + (T : Rat) * d := by
      have h := rat_add_lt_add_right (c := (T : Rat) * d) (by decide : (0 : Rat) < 1)
      rw [Rat.zero_add] at h
      exact h
    exact rat_lt_of_lt_of_le (rat_lt_trans hTd_gt h1) hbern
  have hprod_one : ratPow r T * ratPow (1 + d) T = 1 := by
    rw [h1d_eq, ← ratPow_mul, Rat.mul_inv_cancel r (rat_ne_of_lt hr_pos).symm, ratPow_one]
  have hstep1 : q0 * ratPow r T < q_floor := by
    have hm := Rat.mul_lt_mul_of_pos_left hpow_gt (ratPow_pos hr_pos T)
    rw [Rat.mul_comm (ratPow r T) (ratPow (1 + d) T), Rat.mul_comm (ratPow (1 + d) T) (ratPow r T),
        hprod_one] at hm
    have hm2 := Rat.mul_lt_mul_of_pos_right hm hqf
    rw [Rat.one_mul, Rat.mul_assoc (ratPow r T), Rat.div_mul_cancel (rat_ne_of_lt hqf).symm,
        Rat.mul_comm (ratPow r T) q0] at hm2
    exact hm2
  exact rat_lt_of_lt_of_le hstep1 (hFloor K hK)

end TheoremT2

/-! ## 3. Theorem (T3): Information Gain of Dead Branches (Version-Space Elimination) -/

section TheoremT3

private theorem filter_length_le {α : Type} (p : α → Bool) (xs : List α) :
    (xs.filter p).length ≤ xs.length := by
  induction xs with
  | nil => exact Nat.le_refl 0
  | cons x xs ih =>
    simp only [List.filter]
    cases p x with
    | true => simp only [List.length]; omega
    | false => exact Nat.le_trans ih (Nat.le_succ _)

/--
**(T3a) Verified Counterfactual Falsification Strictly Shrinks Version Space (`dead_branch_strictly_shrinks_version_space`).**
Every dead branch that falsifies at least one candidate in `V` strictly shrinks `|V.filter keep| < |V|`,
while preserving every true invariant-satisfying hypothesis when the falsifier is sound.
-/
theorem dead_branch_strictly_shrinks_version_space {α : Type}
    (V : List α) (keep : α → Bool) (isTrue : α → Prop)
    (hFalsified : ∃ x ∈ V, keep x = false)
    (hSound : ∀ x ∈ V, isTrue x → keep x = true) :
    (V.filter keep).length < V.length
    ∧ (∀ x ∈ V, isTrue x → x ∈ V.filter keep) := by
  have hShrink : ∀ (xs : List α), (∃ x ∈ xs, keep x = false) → (xs.filter keep).length < xs.length := by
    intro xs ⟨x0, hxMem, hxFalse⟩
    induction xs with
    | nil => cases hxMem
    | cons y ys ih =>
      simp only [List.filter]
      cases hxMem with
      | head =>
        rw [hxFalse]
        simp only [List.length]
        exact Nat.lt_succ_of_le (filter_length_le keep ys)
      | tail _ hTail =>
        have hlt := ih hTail
        cases keep y with
        | true => simp only [List.length]; omega
        | false => simp only [List.length]; omega
  refine ⟨hShrink V hFalsified, ?_⟩
  intro x hx hxTrue
  exact List.mem_filter.mpr ⟨hx, hSound x hx hxTrue⟩

/--
**(T3b) Exact Positive Information Ratio (`dead_branch_positive_info_ratio`).**
Whenever a verified dead branch eliminates at least one candidate while leaving a nonempty
survivor set `V' = V.filter keep`, the information ratio `|V| / |V'| > 1` (strictly positive
uniform-prior Shannon information gain `log₂(|V| / |V'|) > 0`).
-/
theorem dead_branch_positive_info_ratio {α : Type}
    (V : List α) (keep : α → Bool)
    (hFalsified : ∃ x ∈ V, keep x = false)
    (hSurv : 0 < (V.filter keep).length) :
    (1 : Rat) < (V.length : Rat) / ((V.filter keep).length : Rat) := by
  have hShrink : (V.filter keep).length < V.length :=
    (dead_branch_strictly_shrinks_version_space V keep (fun _ => False) hFalsified
      (fun _ _ hf => False.elim hf)).1
  have hSurvPos : (0 : Rat) < ((V.filter keep).length : Rat) := rat_natCast_pos hSurv
  have h1 : (1 : Rat) = ((V.filter keep).length : Rat) / ((V.filter keep).length : Rat) := by
    rw [Rat.div_def]
    exact (Rat.mul_inv_cancel _ (rat_ne_of_lt hSurvPos).symm).symm
  rw [h1]
  apply rat_div_lt_div_of_lt hSurvPos hSurvPos
  exact Rat.mul_lt_mul_of_pos_right (Rat.natCast_lt_natCast.mpr hShrink) hSurvPos

/-- Iterated halving bound: `k` verified eliminations that each halve `|V|` yield `2^k * |V_k| ≤ |V_0|` (`≥ k` bits). -/
theorem iterated_halving_info_bits (card : Nat → Nat) (k : Nat)
    (hHalf : ∀ t, t < k → 2 * card (t + 1) ≤ card t) :
    2 ^ k * card k ≤ card 0 := by
  induction k with
  | zero => simp
  | succ k ih =>
    have hstep := hHalf k (Nat.lt_succ_self k)
    have ih' := ih (fun t ht => hHalf t (Nat.lt_succ_of_lt ht))
    calc 2 ^ (k + 1) * card (k + 1)
        = 2 ^ k * (2 * card (k + 1)) := by
          rw [Nat.pow_succ, Nat.mul_assoc]
      _ ≤ 2 ^ k * card k := Nat.mul_le_mul_left (2 ^ k) hstep
      _ ≤ card 0 := ih'

/-- Combined state: external committed state plus internal hypothesis version space. -/
structure SearchWithExternal (ExtState α : Type) where
  ext : ExtState
  vs : List α

/-- Dead-branch probe: rolls back external state identically while eliminating falsified hypotheses. -/
def recordDeadBranch {ExtState α : Type} (keep : α → Bool)
    (st : SearchWithExternal ExtState α) : SearchWithExternal ExtState α :=
  ⟨st.ext, st.vs.filter keep⟩

/--
**(T3c) Dead Branches Carry Positive Information Without Mutating External State.**
-/
theorem dead_branch_zero_external_mutation {ExtState α : Type}
    (st : SearchWithExternal ExtState α) (keep : α → Bool) (isTrue : α → Prop)
    (hFalsified : ∃ x ∈ st.vs, keep x = false)
    (hSound : ∀ x ∈ st.vs, isTrue x → keep x = true)
    (hSurv : 0 < (st.vs.filter keep).length) :
    let st' := recordDeadBranch keep st
    st'.ext = st.ext
    ∧ st'.vs.length < st.vs.length
    ∧ (1 : Rat) < (st.vs.length : Rat) / (st'.vs.length : Rat)
    ∧ (∀ x ∈ st.vs, isTrue x → x ∈ st'.vs) := by
  have ⟨hShrink, hRetain⟩ := dead_branch_strictly_shrinks_version_space st.vs keep isTrue hFalsified hSound
  have hInfo := dead_branch_positive_info_ratio st.vs keep hFalsified hSurv
  exact ⟨rfl, hShrink, hInfo, hRetain⟩

end TheoremT3

/-! ## 4. Theorem (T4): Unified 2x2 Governance / Verification Phase Dominance & 4-Wall Byzantine Counterexamples -/

section TheoremT4

/-- 2x2 verification/governance regime parameterized by `(publicVerifiable x ∈ {0,1}, singleActorHalt y ∈ {1/N, 1})`. -/
structure GovRegime where
  publicVerifiable : Bool
  singleActorHalt : Bool
  deriving DecidableEq

def mobCapture : GovRegime := ⟨false, false⟩        -- (0, 1/N)
def hecklersVeto : GovRegime := ⟨false, true⟩       -- (0, 1)
def cassandraFailure : GovRegime := ⟨true, false⟩   -- (1, 1/N)
def verifiableWitness : GovRegime := ⟨true, true⟩   -- (1, 1)

/--
Halt decision function across all 4 regimes under the agreed invariant spec (`specValid`):
  - `(1, 1)` Verifiable Counterfactual Witness: halts iff `specValid = false ∧ hasWitness = true`
    (publicly checkable counterexample witness exists; valid proposals cannot be halted).
  - `(1, 1/N)` Verified Cassandra Failure: requires majority even with a verified witness.
  - `(0, 1)` Heckler's Veto: any single unverified actor halts even valid proposals.
  - `(0, 1/N)` Mob Capture: unverified majority decides regardless of spec validity.
-/
def proposalHalted (r : GovRegime) (specValid hasWitness majorSupportsHalt : Bool) : Bool :=
  match r.publicVerifiable, r.singleActorHalt with
  | true,  true  => (!specValid) && hasWitness
  | true,  false => (!specValid) && majorSupportsHalt
  | false, true  => hasWitness
  | false, false => majorSupportsHalt

/-- Liveness = 1: NO unverified heckler or hostile majority can halt a valid proposal (`specValid = true`). -/
def HasLiveness (r : GovRegime) : Prop :=
  ∀ hasWitness majorSupportsHalt : Bool, proposalHalted r true hasWitness majorSupportsHalt = false

/-- Safety = 1: ANY single witness (`hasWitness = true`) halts an invariant violation (`specValid = false`), even against a captured majority. -/
def HasSingleWitnessSafety (r : GovRegime) : Prop :=
  ∀ majorSupportsHalt : Bool, proposalHalted r false true majorSupportsHalt = true

/--
**(T4a) Unified 2x2 Governance / Verification Phase Dominance Theorem (`quadrant_11_strict_dominance`).**
Under the 4 boundary hypotheses (agreed invariant spec, truthful oracle, uncaptured verifier,
independent witness availability):
  1. `(1, 1)` Verifiable Counterfactual Witness achieves BOTH Liveness and Single-Witness Safety;
  2. `(0, 1/N)` Mob Capture fails BOTH Liveness and Single-Witness Safety;
  3. `(0, 1)` Heckler's Veto fails Liveness (single unverified heckler halts valid proposals);
  4. `(1, 1/N)` Verified Cassandra Failure fails Single-Witness Safety (single verified witness cannot halt captured majority);
  5. `(1, 1)` is the UNIQUE regime satisfying both properties (`∀ r, HasLiveness r ∧ HasSingleWitnessSafety r ↔ r = verifiableWitness`).
-/
theorem quadrant_11_strict_dominance :
    (HasLiveness verifiableWitness ∧ HasSingleWitnessSafety verifiableWitness)
    ∧ (¬ HasLiveness mobCapture ∧ ¬ HasSingleWitnessSafety mobCapture)
    ∧ (¬ HasLiveness hecklersVeto ∧ HasSingleWitnessSafety hecklersVeto)
    ∧ (HasLiveness cassandraFailure ∧ ¬ HasSingleWitnessSafety cassandraFailure)
    ∧ (∀ r : GovRegime, (HasLiveness r ∧ HasSingleWitnessSafety r) ↔ r = verifiableWitness) := by
  have h11_L : HasLiveness verifiableWitness := fun w m => by cases w <;> cases m <;> rfl
  have h11_S : HasSingleWitnessSafety verifiableWitness := fun m => by cases m <;> rfl
  have h00_nL : ¬ HasLiveness mobCapture := fun h => by
    have := h false true; cases this
  have h00_nS : ¬ HasSingleWitnessSafety mobCapture := fun h => by
    have := h false; cases this
  have h01_nL : ¬ HasLiveness hecklersVeto := fun h => by
    have := h true false; cases this
  have h01_S : HasSingleWitnessSafety hecklersVeto := fun m => by cases m <;> rfl
  have h10_L : HasLiveness cassandraFailure := fun w m => by cases w <;> cases m <;> rfl
  have h10_nS : ¬ HasSingleWitnessSafety cassandraFailure := fun h => by
    have := h false; cases this
  refine ⟨⟨h11_L, h11_S⟩, ⟨h00_nL, h00_nS⟩, ⟨h01_nL, h01_S⟩, ⟨h10_L, h10_nS⟩, ?_⟩
  intro r
  constructor
  · intro ⟨hL, hS⟩
    cases r with
    | mk pv sh =>
      cases pv <;> cases sh
      · exact absurd hL h00_nL
      · exact absurd hL h01_nL
      · exact absurd hS h10_nS
      · rfl
  · intro heq; subst heq; exact ⟨h11_L, h11_S⟩

/-! ### Explicit 4-Wall Byzantine / Free-Rider Counterexample Witnesses -/

/--
Extended world model separating physical reality, human values, oracle reports, and captured specs
from the `(1, 1)` cryptographic verifier.
-/
structure ByzantineProposalWorld where
  physicallySafe : Bool         -- True ground-truth physical safety
  honestValueSafe : Bool        -- True alignment with unencoded human values
  oracleReportedSafe : Bool     -- Sensor/oracle input fed into the SNARK verifier
  specMatchesHonest : Bool      -- Whether the formal spec is uncaptured
  capturedSpecAccepts : Bool    -- Whether the deployed (possibly captured) spec accepts the oracle input
  deriving DecidableEq

/-- What a `(1, 1)` cryptographic verifier actually checks: the deployed spec applied to oracle inputs. -/
def verifierSpecAccepts (w : ByzantineProposalWorld) : Bool :=
  if w.specMatchesHonest then w.oracleReportedSafe else w.capturedSpecAccepts

/--
**Wall #1 Counterexample (`wall1_value_vs_invariant_mismatch_counterexample`).**
Proofs verify formal invariants, NOT unencoded human values: an explicit world where the oracle is
truthful and the spec is uncaptured, so `(1, 1)` does NOT halt the proposal (`proposalHalted = false`),
yet the proposal violates unencoded human values (`honestValueSafe = false`).
-/
theorem wall1_value_vs_invariant_mismatch_counterexample :
    ∃ w : ByzantineProposalWorld,
      w.oracleReportedSafe = w.physicallySafe
      ∧ w.specMatchesHonest = true
      ∧ proposalHalted verifiableWitness (verifierSpecAccepts w) true true = false
      ∧ w.honestValueSafe = false :=
  ⟨⟨true, false, true, true, true⟩, rfl, rfl, rfl, rfl⟩

/--
**Wall #2 Counterexample (`wall2_lying_physical_oracle_counterexample`).**
Garbage-in / lying physical oracle: an explicit world where physical reality is hazardous
(`physicallySafe = false`), yet a lying oracle feeds `oracleReportedSafe = true` into an uncaptured
spec — producing a valid proof that `(1, 1)` accepts (`proposalHalted = false`) despite physical hazard!
-/
theorem wall2_lying_physical_oracle_counterexample :
    ∃ w : ByzantineProposalWorld,
      w.specMatchesHonest = true
      ∧ w.physicallySafe = false
      ∧ verifierSpecAccepts w = true
      ∧ proposalHalted verifiableWitness (verifierSpecAccepts w) true true = false :=
  ⟨⟨false, false, true, true, true⟩, rfl, rfl, rfl, rfl⟩

/--
**Wall #3 Counterexample (`wall3_captured_spec_metalayer_counterexample`).**
Captured spec / meta-layer: an explicit world where the physical oracle is truthful (`oracleReportedSafe = false`),
yet the governance meta-layer is captured (`specMatchesHonest = false`, `capturedSpecAccepts = true`)
so `(1, 1)` enforces the captured spec and refuses to halt a physically hazardous proposal!
-/
theorem wall3_captured_spec_metalayer_counterexample :
    ∃ w : ByzantineProposalWorld,
      w.oracleReportedSafe = w.physicallySafe
      ∧ w.physicallySafe = false
      ∧ w.specMatchesHonest = false
      ∧ verifierSpecAccepts w = true
      ∧ proposalHalted verifiableWitness (verifierSpecAccepts w) true true = false :=
  ⟨⟨false, false, false, false, true⟩, rfl, rfl, rfl, rfl, rfl⟩

/--
**Wall #4 Counterexample (`wall4_centralized_correlation_collapse_counterexample`).**
Centralized-AI correlation collapse (`rho = 1`):
  1. For EVERY `K ≥ 1`, `N_eff(K, 1) = 1` (zero effective diversity from scaling `K` correlated agents);
  2. When all `K` actors share one correlated blind spot (`hasWitness = false`), `(1, 1)` fails to halt
     an invalid proposal (`proposalHalted verifiableWitness false false false = false`);
  3. By contrast, reducing correlation to `0 < rho < 1` (diverse local user-custodied AI + sybil-resistant
     identity) strictly increases effective independent witnesses above `1` for every `K ≥ 2` (`1 < N_eff(K, rho)`).
-/
theorem wall4_centralized_correlation_collapse_counterexample :
    (∀ K : Nat, 1 ≤ K → nEff K 1 = 1)
    ∧ (proposalHalted verifiableWitness false false false = false)
    ∧ (∀ {rho : Rat}, (0 : Rat) < rho → rho < 1 → ∀ K : Nat, 2 ≤ K → (1 : Rat) < nEff K rho) := by
  refine ⟨fun K hK => nEff_rho_one hK, rfl, ?_⟩
  intro rho hrho_pos hrho_lt K hK
  have h1 : nEff 1 rho < nEff 2 rho := nEff_strict_mono hrho_pos hrho_lt (Nat.le_refl 1)
  rw [nEff_at_one] at h1
  have hMono : ∀ m : Nat, nEff 2 rho ≤ nEff (2 + m) rho := by
    intro m
    induction m with
    | zero => exact Rat.le_refl
    | succ m ih =>
      exact Rat.le_trans ih (Rat.le_of_lt (nEff_strict_mono hrho_pos hrho_lt (by omega : 1 ≤ 2 + m)))
  have hEq : K = 2 + (K - 2) := by omega
  rw [hEq]
  exact rat_lt_of_lt_of_le h1 (hMono (K - 2))

end TheoremT4

end ParetoSnarkLaw
