/-!
# Finite-Depth Subspace Obstruction — Formalization Part I:
# Exact Constructive IEEE-754 Binary Round-to-Nearest-Even Semantics (`fl_rne`),
# Abstract Submultiplicative Operator-Norm Telescoping, and Heterogeneous Nonlinear
# Lipschitz Composition

Pure Lean 4.36.0 core formalization (zero Mathlib, zero unproven holes, zero custom axioms),
verified by both `lake build` and `lake env leanchecker ResidualIsolationBounds`.

Summary of proved results:
  1. **Constructive Binary Floating-Point Semantics (`fl_rne`)**:
     - Exact binary floating-point representation `BinaryFloat` (`m * 2^e`, representable at
       significand precision `p : Nat` when `|m| < 2^p`; `p = 8` for BF16, `p = 11` for FP16).
     - Exact computable `floorLog2`, `ulp p x`, `roundNearestEvenNonneg`, and `fl_rne p x` over `Rat`.
     - Proved general theorems:
       * `fl_rne_exact_of_representable`: every dyadic representable `m * 2^e` (`|m| < 2^p`) rounds
         with zero error (`fl_rne p f.toRat = f.toRat`);
       * `fl_rne_exact_zpow2`: every exact power of two `2^k` rounds with zero error for `p ≥ 1`;
       * `fl_rne_abs_error_le_half_ulp`: `|fl_rne p x - x| ≤ (1/2) * ulp p x` for all `p, x`;
       * `fl_rne_rel_error_le_unit_roundoff`: `|fl_rne p x - x| ≤ 2^{-p} * |x|` for `p ≥ 1`.
     - Constructive concrete witnesses (zero external `|E| ≥ c*u` hypotheses):
       * `bf16_background_absorption_exact`: `fl_rne 8 (1 + 1/1024) = 1`, so rescaling
         `(fl_rne 8 (1 + eps^2) - 1) / eps^2` at `eps = 1/32` yields `0` (`|0 - 1| = 1 ≥ 1`);
       * `bf16_power_of_two_exact_scaling`: `fl_rne 8 (1/65536) * fl_rne 8 (65536) = 1`;
       * `fp16_background_absorption_exact`: `fl_rne 11 (1 + 1/8192) = 1` while
         `fl_rne 11 (1 + 1/1024) = 1 + 1/1024 ≠ 1`;
       * `fl_rne_bf16_tie_to_even_witness`: verifies exact IEEE-754 ties-to-even at `1 + 1/256`
         and `1 + 3/256`.
  2. **Abstract Submultiplicative Normed Algebra & Telescoping Leakage Bound**:
     - `SubmultNormedAlgebra K A` abstracts over any unital ring with a submultiplicative operator
       norm (applying identically to spectral `‖·‖_2` on Hilbert/Euclidean spaces AND induced
       `‖·‖_{∞→∞}` on `Mat K N N`).
     - `telescoping_diff_norm_le` and `telescoping_leakage_bound` proved abstractly, plus explicit
       concrete `SubmultNormedAlgebra K (Mat K N N)` instance using `‖·‖_{∞→∞}` and `Rat`
       specialization `telescoping_leakage_bound_inf_rat`.
  3. **Heterogeneous Nonlinear Lipschitz Composition Theorem & Corollaries**:
     - `NormedSpace K V` abstracts over any normed space (with explicit `‖·‖_∞` `Vec K n` instance).
     - `heterogeneous_nonlinear_composition_bound`:
       `‖(F_L ∘ ⋯ ∘ F_1)(x) - (G_L ∘ ⋯ ∘ G_1)(x)‖ ≤ ∑_{l=1}^L (∏_{j=l+1}^L K_j) τ_l ‖h_{l-1}‖`.
     - Corollary 1 (`reduces_to_linear_contraction_L_tau`): `K_j = 1`, `τ_l = τ`, `‖h_{l-1}‖ ≤ 1`
       recovers exact `L * τ`.
     - Corollary 2 (`scale_invariant_tau_budget`): activation-normalized budget `τ̃_l = τ_l ‖h_{l-1}‖`
       is invariant to hidden-state voltage scale `B` and under causal rescaling
       `(‖h'_l‖ = α ‖h_l‖, τ'_l = τ_l / α)`.
-/

namespace ResidualIsolationBounds

/-! ## 0. Non-Deprecated Conditional Rewrite Helpers -/

private theorem ite_pos {α : Sort u} {c : Prop} [Decidable c] {a b : α} (h : c) :
    (if c then a else b) = a := by
  split
  · rfl
  · contradiction

private theorem ite_neg {α : Sort u} {c : Prop} [Decidable c] {a b : α} (h : ¬ c) :
    (if c then a else b) = b := by
  split
  · contradiction
  · rfl

/-! ## 1. Algebraic Typeclasses and Concrete `Rat` Instance -/

class CommRing (K : Type) where
  zero : K
  one : K
  add : K → K → K
  mul : K → K → K
  neg : K → K
  add_assoc : ∀ a b c : K, add (add a b) c = add a (add b c)
  add_comm : ∀ a b : K, add a b = add b a
  zero_add : ∀ a : K, add zero a = a
  add_neg_cancel : ∀ a : K, add a (neg a) = zero
  mul_assoc : ∀ a b c : K, mul (mul a b) c = mul a (mul b c)
  mul_comm : ∀ a b : K, mul a b = mul b a
  one_mul : ∀ a : K, mul one a = a
  mul_add : ∀ a b c : K, mul a (add b c) = add (mul a b) (mul a c)

class Field (K : Type) extends CommRing K where
  inv : K → K
  zero_ne_one : zero ≠ one
  mul_inv_cancel : ∀ a : K, a ≠ zero → mul a (inv a) = one

class OrderedField (K : Type) extends Field K where
  le : K → K → Prop
  lt : K → K → Prop
  le_dec : DecidableRel le
  le_refl : ∀ a : K, le a a
  le_trans : ∀ {a b c : K}, le a b → le b c → le a c
  le_antisymm : ∀ {a b : K}, le a b → le b a → a = b
  le_total : ∀ a b : K, le a b ∨ le b a
  lt_iff_le_and_ne : ∀ {a b : K}, lt a b ↔ le a b ∧ a ≠ b
  add_le_add_left : ∀ {a b c : K}, le a b → le (add c a) (add c b)
  mul_le_mul_of_nonneg_left : ∀ {a b c : K}, le a b → le zero c → le (mul c a) (mul c b)
  zero_lt_one : lt zero one

section RingLemmas
variable {K : Type} [CommRing K]

def rsub (a b : K) : K := CommRing.add a (CommRing.neg b)

def natCast : Nat → K
  | 0 => CommRing.zero
  | n + 1 => CommRing.add (natCast n) CommRing.one

theorem add_zero (a : K) : CommRing.add a CommRing.zero = a := by
  rw [CommRing.add_comm, CommRing.zero_add]

theorem mul_one (a : K) : CommRing.mul a CommRing.one = a := by
  rw [CommRing.mul_comm, CommRing.one_mul]

theorem add_mul (a b c : K) :
    CommRing.mul (CommRing.add a b) c = CommRing.add (CommRing.mul a c) (CommRing.mul b c) := by
  rw [CommRing.mul_comm, CommRing.mul_add, CommRing.mul_comm c a, CommRing.mul_comm c b]

theorem neg_add_cancel (a : K) : CommRing.add (CommRing.neg a) a = CommRing.zero := by
  rw [CommRing.add_comm, CommRing.add_neg_cancel]

theorem add_left_cancel {a b c : K} (h : CommRing.add a b = CommRing.add a c) : b = c := by
  have h1 : CommRing.add (CommRing.neg a) (CommRing.add a b) =
      CommRing.add (CommRing.neg a) (CommRing.add a c) := congrArg (CommRing.add (CommRing.neg a)) h
  rw [← CommRing.add_assoc, ← CommRing.add_assoc, neg_add_cancel, CommRing.zero_add,
      CommRing.zero_add] at h1
  exact h1

theorem mul_zero (a : K) : CommRing.mul a CommRing.zero = CommRing.zero := by
  have h : CommRing.add (CommRing.mul a CommRing.zero) (CommRing.mul a CommRing.zero) =
      CommRing.add (CommRing.mul a CommRing.zero) CommRing.zero := by
    rw [← CommRing.mul_add, CommRing.zero_add, add_zero]
  exact add_left_cancel h

theorem zero_mul (a : K) : CommRing.mul CommRing.zero a = CommRing.zero := by
  rw [CommRing.mul_comm, mul_zero]

theorem neg_zero : CommRing.neg (CommRing.zero : K) = CommRing.zero := by
  have h : CommRing.add (CommRing.zero : K) (CommRing.neg CommRing.zero) =
      CommRing.add CommRing.zero CommRing.zero := by
    rw [CommRing.add_neg_cancel, CommRing.zero_add]
  exact add_left_cancel h

theorem mul_neg (a b : K) : CommRing.mul a (CommRing.neg b) = CommRing.neg (CommRing.mul a b) := by
  have h : CommRing.add (CommRing.mul a b) (CommRing.mul a (CommRing.neg b)) =
      CommRing.add (CommRing.mul a b) (CommRing.neg (CommRing.mul a b)) := by
    rw [← CommRing.mul_add, CommRing.add_neg_cancel, mul_zero, CommRing.add_neg_cancel]
  exact add_left_cancel h

theorem neg_mul (a b : K) : CommRing.mul (CommRing.neg a) b = CommRing.neg (CommRing.mul a b) := by
  rw [CommRing.mul_comm, mul_neg, CommRing.mul_comm]

theorem neg_neg (a : K) : CommRing.neg (CommRing.neg a) = a := by
  have h : CommRing.add (CommRing.neg a) (CommRing.neg (CommRing.neg a)) =
      CommRing.add (CommRing.neg a) a := by
    rw [CommRing.add_neg_cancel, neg_add_cancel]
  exact add_left_cancel h

theorem rsub_self (a : K) : rsub a a = CommRing.zero :=
  CommRing.add_neg_cancel a

theorem rsub_zero (a : K) : rsub a CommRing.zero = a := by
  unfold rsub
  rw [neg_zero, add_zero]

theorem sub_add_cancel (a b : K) : CommRing.add (rsub a b) b = a := by
  unfold rsub
  rw [CommRing.add_assoc, neg_add_cancel, add_zero]

end RingLemmas

section FieldLemmas
variable {K : Type} [Field K]

theorem inv_mul_cancel (a : K) (ha : a ≠ CommRing.zero) :
    CommRing.mul (Field.inv a) a = CommRing.one := by
  rw [CommRing.mul_comm]
  exact Field.mul_inv_cancel a ha

end FieldLemmas

section OrderedFieldLemmas
variable {K : Type} [OrderedField K]

def absK (a : K) : K :=
  @ite _ (OrderedField.le CommRing.zero a) (OrderedField.le_dec CommRing.zero a) a (CommRing.neg a)

def maxK (a b : K) : K :=
  @ite _ (OrderedField.le a b) (OrderedField.le_dec a b) b a

theorem add_le_add_right {a b c : K} (h : OrderedField.le a b) :
    OrderedField.le (CommRing.add a c) (CommRing.add b c) := by
  rw [CommRing.add_comm a c, CommRing.add_comm b c]
  exact OrderedField.add_le_add_left h

theorem add_le_add {a b c d : K} (hab : OrderedField.le a b) (hcd : OrderedField.le c d) :
    OrderedField.le (CommRing.add a c) (CommRing.add b d) :=
  OrderedField.le_trans (add_le_add_right hab) (OrderedField.add_le_add_left hcd)

theorem mul_le_mul_of_nonneg_right {a b c : K} (hab : OrderedField.le a b)
    (hc : OrderedField.le CommRing.zero c) :
    OrderedField.le (CommRing.mul a c) (CommRing.mul b c) := by
  rw [CommRing.mul_comm a c, CommRing.mul_comm b c]
  exact OrderedField.mul_le_mul_of_nonneg_left hab hc

theorem neg_nonneg_of_nonpos {a : K} (h : OrderedField.le a CommRing.zero) :
    OrderedField.le CommRing.zero (CommRing.neg a) := by
  have h1 := OrderedField.add_le_add_left (c := CommRing.neg a) h
  rw [neg_add_cancel, add_zero] at h1
  exact h1

theorem neg_nonpos_of_nonneg {a : K} (h : OrderedField.le CommRing.zero a) :
    OrderedField.le (CommRing.neg a) CommRing.zero := by
  have h1 := OrderedField.add_le_add_left (c := CommRing.neg a) h
  rw [add_zero, neg_add_cancel] at h1
  exact h1

theorem le_of_lt {a b : K} (h : OrderedField.lt a b) : OrderedField.le a b :=
  (OrderedField.lt_iff_le_and_ne.mp h).1

theorem ne_of_lt {a b : K} (h : OrderedField.lt a b) : a ≠ b :=
  (OrderedField.lt_iff_le_and_ne.mp h).2

theorem zero_le_one : OrderedField.le (CommRing.zero : K) CommRing.one :=
  le_of_lt OrderedField.zero_lt_one

theorem mul_nonneg {a b : K} (ha : OrderedField.le CommRing.zero a)
    (hb : OrderedField.le CommRing.zero b) : OrderedField.le CommRing.zero (CommRing.mul a b) := by
  have h := OrderedField.mul_le_mul_of_nonneg_left hb ha
  rw [mul_zero] at h
  exact h

theorem absK_nonneg (a : K) : OrderedField.le CommRing.zero (absK a) := by
  unfold absK
  split
  · assumption
  · rename_i h
    cases OrderedField.le_total CommRing.zero a with
    | inl h1 => exact absurd h1 h
    | inr h2 => exact neg_nonneg_of_nonpos h2

theorem absK_of_nonneg {a : K} (h : OrderedField.le CommRing.zero a) : absK a = a := by
  unfold absK
  exact @ite_pos _ _ (OrderedField.le_dec CommRing.zero a) _ _ h

theorem absK_of_nonpos {a : K} (h : OrderedField.le a CommRing.zero) : absK a = CommRing.neg a := by
  unfold absK
  split
  · rename_i hge
    have ha0 : a = CommRing.zero := OrderedField.le_antisymm h hge
    rw [ha0, neg_zero]
  · rfl

theorem absK_neg (a : K) : absK (CommRing.neg a) = absK a := by
  cases OrderedField.le_total CommRing.zero a with
  | inl ha =>
    rw [absK_of_nonneg ha, absK_of_nonpos (neg_nonpos_of_nonneg ha), neg_neg]
  | inr ha =>
    rw [absK_of_nonpos ha, absK_of_nonneg (neg_nonneg_of_nonpos ha)]

theorem le_absK (a : K) : OrderedField.le a (absK a) := by
  cases OrderedField.le_total CommRing.zero a with
  | inl h => rw [absK_of_nonneg h]; exact OrderedField.le_refl a
  | inr h => rw [absK_of_nonpos h]; exact OrderedField.le_trans h (neg_nonneg_of_nonpos h)

theorem neg_le_absK (a : K) : OrderedField.le (CommRing.neg a) (absK a) := by
  cases OrderedField.le_total CommRing.zero a with
  | inl h => rw [absK_of_nonneg h]; exact OrderedField.le_trans (neg_nonpos_of_nonneg h) h
  | inr h => rw [absK_of_nonpos h]; exact OrderedField.le_refl _

theorem absK_add_le (a b : K) :
    OrderedField.le (absK (CommRing.add a b)) (CommRing.add (absK a) (absK b)) := by
  cases OrderedField.le_total CommRing.zero (CommRing.add a b) with
  | inl h =>
    rw [absK_of_nonneg h]
    exact add_le_add (le_absK a) (le_absK b)
  | inr h =>
    rw [absK_of_nonpos h]
    have hneg : CommRing.neg (CommRing.add a b) = CommRing.add (CommRing.neg a) (CommRing.neg b) := by
      apply add_left_cancel (a := CommRing.add a b)
      rw [CommRing.add_neg_cancel]
      have rearr : CommRing.add (CommRing.add a b) (CommRing.add (CommRing.neg a) (CommRing.neg b)) =
          CommRing.add (CommRing.add a (CommRing.neg a)) (CommRing.add b (CommRing.neg b)) := by
        rw [CommRing.add_assoc, ← CommRing.add_assoc b, CommRing.add_comm b (CommRing.neg a),
            CommRing.add_assoc (CommRing.neg a), ← CommRing.add_assoc]
      rw [rearr, CommRing.add_neg_cancel, CommRing.add_neg_cancel, CommRing.zero_add]
    rw [hneg]
    exact add_le_add (neg_le_absK a) (neg_le_absK b)

theorem absK_mul (a b : K) : absK (CommRing.mul a b) = CommRing.mul (absK a) (absK b) := by
  cases OrderedField.le_total CommRing.zero a with
  | inl ha =>
    cases OrderedField.le_total CommRing.zero b with
    | inl hb =>
      rw [absK_of_nonneg ha, absK_of_nonneg hb, absK_of_nonneg (mul_nonneg ha hb)]
    | inr hb =>
      have hnb := neg_nonneg_of_nonpos hb
      have hprod : OrderedField.le (CommRing.mul a b) CommRing.zero := by
        have h := neg_nonpos_of_nonneg (mul_nonneg ha hnb)
        rw [mul_neg, neg_neg] at h
        exact h
      rw [absK_of_nonneg ha, absK_of_nonpos hb, absK_of_nonpos hprod, mul_neg]
  | inr ha =>
    have hna := neg_nonneg_of_nonpos ha
    cases OrderedField.le_total CommRing.zero b with
    | inl hb =>
      have hprod : OrderedField.le (CommRing.mul a b) CommRing.zero := by
        have h := neg_nonpos_of_nonneg (mul_nonneg hna hb)
        rw [neg_mul, neg_neg] at h
        exact h
      rw [absK_of_nonpos ha, absK_of_nonneg hb, absK_of_nonpos hprod, neg_mul]
    | inr hb =>
      have hnb := neg_nonneg_of_nonpos hb
      have hprod : OrderedField.le CommRing.zero (CommRing.mul a b) := by
        have h := mul_nonneg hna hnb
        rw [neg_mul, mul_neg, neg_neg] at h
        exact h
      rw [absK_of_nonpos ha, absK_of_nonpos hb, absK_of_nonneg hprod, neg_mul, mul_neg, neg_neg]

theorem maxK_le_left (a b : K) : OrderedField.le a (maxK a b) := by
  unfold maxK; split
  · assumption
  · exact OrderedField.le_refl a

theorem maxK_le_right (a b : K) : OrderedField.le b (maxK a b) := by
  unfold maxK; split
  · exact OrderedField.le_refl b
  · rename_i h
    cases OrderedField.le_total a b with
    | inl h1 => exact absurd h1 h
    | inr h2 => exact h2

theorem maxK_lub {a b c : K} (ha : OrderedField.le a c) (hb : OrderedField.le b c) :
    OrderedField.le (maxK a b) c := by
  unfold maxK; split
  · exact hb
  · exact ha

end OrderedFieldLemmas

/-- Concrete non-vacuous instance: Lean 4 core exact rationals `Rat`. -/
instance : CommRing Rat where
  zero := 0
  one := 1
  add := (· + ·)
  mul := (· * ·)
  neg := (- ·)
  add_assoc := Rat.add_assoc
  add_comm := Rat.add_comm
  zero_add := Rat.zero_add
  add_neg_cancel := Rat.add_neg_cancel
  mul_assoc := Rat.mul_assoc
  mul_comm := Rat.mul_comm
  one_mul := Rat.one_mul
  mul_add := Rat.mul_add

instance : Field Rat where
  inv := Rat.inv
  zero_ne_one := by decide
  mul_inv_cancel := Rat.mul_inv_cancel

instance : OrderedField Rat where
  le := (· ≤ ·)
  lt := (· < ·)
  le_dec := inferInstance
  le_refl := fun _ => Rat.le_refl
  le_trans := Rat.le_trans
  le_antisymm := Rat.le_antisymm
  le_total := fun _ _ => Rat.le_total
  lt_iff_le_and_ne := Rat.lt_iff_le_and_ne
  add_le_add_left := fun h => (Rat.add_le_add_left).mpr h
  mul_le_mul_of_nonneg_left := Rat.mul_le_mul_of_nonneg_left
  zero_lt_one := by decide

/-! ## 2. Indexed Finite Sums, Vectors, and Matrices -/

abbrev Vec (K : Type) (n : Nat) := Fin n → K
abbrev Mat (K : Type) (m n : Nat) := Fin m → Fin n → K

section FinSum
variable {K : Type} [CommRing K]

def finSum : {n : Nat} → (Fin n → K) → K
  | 0, _ => CommRing.zero
  | n + 1, f => CommRing.add (finSum (fun i : Fin n => f i.castSucc)) (f (Fin.last n))

theorem finSum_zero (n : Nat) : finSum (fun _ : Fin n => (CommRing.zero : K)) = CommRing.zero := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [finSum, ih, CommRing.zero_add]

theorem finSum_congr {n : Nat} {f g : Fin n → K} (h : ∀ i, f i = g i) : finSum f = finSum g := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [finSum]; rw [ih (fun i => h i.castSucc), h (Fin.last n)]

theorem finSum_add {n : Nat} (f g : Fin n → K) :
    finSum (fun i => CommRing.add (f i) (g i)) = CommRing.add (finSum f) (finSum g) := by
  induction n with
  | zero => simp only [finSum, CommRing.zero_add]
  | succ n ih =>
    simp only [finSum]
    rw [ih (fun i => f i.castSucc) (fun i => g i.castSucc)]
    rw [CommRing.add_assoc, ← CommRing.add_assoc (finSum fun i => g i.castSucc),
        CommRing.add_comm (finSum fun i => g i.castSucc) (f (Fin.last n)),
        CommRing.add_assoc (f (Fin.last n)), ← CommRing.add_assoc]

theorem finSum_smul {n : Nat} (c : K) (f : Fin n → K) :
    finSum (fun i => CommRing.mul c (f i)) = CommRing.mul c (finSum f) := by
  induction n with
  | zero => simp only [finSum, mul_zero]
  | succ n ih => simp only [finSum]; rw [ih (fun i => f i.castSucc), ← CommRing.mul_add]

theorem finSum_mul_right {n : Nat} (f : Fin n → K) (c : K) :
    finSum (fun i => CommRing.mul (f i) c) = CommRing.mul (finSum f) c := by
  have h : (fun i => CommRing.mul (f i) c) = (fun i => CommRing.mul c (f i)) := by
    funext i; exact CommRing.mul_comm (f i) c
  rw [h, finSum_smul, CommRing.mul_comm]

theorem finSum_swap {m n : Nat} (f : Fin m → Fin n → K) :
    finSum (fun i => finSum (fun j => f i j)) = finSum (fun j => finSum (fun i => f i j)) := by
  induction m with
  | zero => simp only [finSum]; rw [finSum_zero]
  | succ m ih =>
    simp only [finSum]
    rw [ih (fun i j => f i.castSucc j), ← finSum_add]

theorem finSum_single {n : Nat} (idx : Fin n) (c : K) :
    finSum (fun i : Fin n => if i = idx then c else CommRing.zero) = c := by
  induction n with
  | zero => exact Fin.elim0 idx
  | succ n ih =>
    simp only [finSum]
    by_cases hlast : idx = Fin.last n
    · subst hlast
      have hzero : (fun i : Fin n => if i.castSucc = Fin.last n then c else CommRing.zero) =
          (fun _ : Fin n => CommRing.zero) := by
        funext i
        have hne : i.castSucc ≠ Fin.last n := fun h =>
          Nat.ne_of_lt i.isLt (congrArg (Fin.val (n := n + 1)) h)
        exact ite_neg hne
      rw [hzero, finSum_zero, ite_pos rfl, CommRing.zero_add]
    · have hlt : idx.val < n :=
        Nat.lt_of_le_of_ne (Nat.lt_succ_iff.mp idx.isLt) (fun hv => hlast (Fin.ext hv))
      let idx' : Fin n := ⟨idx.val, hlt⟩
      have hcast : idx'.castSucc = idx := Fin.ext rfl
      have hstep : (fun i : Fin n => if i.castSucc = idx then c else CommRing.zero) =
          (fun i : Fin n => if i = idx' then c else CommRing.zero) := by
        funext i
        have hiff : i.castSucc = idx ↔ i = idx' := by
          constructor
          · intro h; apply Fin.ext; exact congrArg (Fin.val (n := n + 1)) h
          · intro h; rw [h, hcast]
        by_cases h : i = idx'
        · rw [ite_pos (hiff.mpr h), ite_pos h]
        · rw [ite_neg (fun h' => h (hiff.mp h')), ite_neg h]
      rw [hstep, ih idx', ite_neg (Ne.symm hlast), add_zero]

theorem finSum_const {n : Nat} (c : K) :
    finSum (fun _ : Fin n => c) = CommRing.mul (natCast n) c := by
  induction n with
  | zero => simp only [finSum, natCast, zero_mul]
  | succ n ih => simp only [finSum, natCast]; rw [ih, add_mul, CommRing.one_mul]

end FinSum

section OrderedFinSum
variable {K : Type} [OrderedField K]

theorem finSum_le_finSum {n : Nat} {f g : Fin n → K} (h : ∀ i, OrderedField.le (f i) (g i)) :
    OrderedField.le (finSum f) (finSum g) := by
  induction n with
  | zero => exact OrderedField.le_refl CommRing.zero
  | succ n ih => simp only [finSum]; exact add_le_add (ih (fun i => h i.castSucc)) (h (Fin.last n))

theorem finSum_nonneg {n : Nat} {f : Fin n → K} (h : ∀ i, OrderedField.le CommRing.zero (f i)) :
    OrderedField.le CommRing.zero (finSum f) := by
  have h1 := finSum_le_finSum h
  rw [finSum_zero] at h1
  exact h1

theorem absK_finSum_le {n : Nat} (f : Fin n → K) :
    OrderedField.le (absK (finSum f)) (finSum (fun i => absK (f i))) := by
  induction n with
  | zero =>
    simp only [finSum]
    rw [absK_of_nonneg (OrderedField.le_refl CommRing.zero)]
    exact OrderedField.le_refl CommRing.zero
  | succ n ih =>
    simp only [finSum]
    exact OrderedField.le_trans (absK_add_le _ _)
      (add_le_add (ih (fun i => f i.castSucc)) (OrderedField.le_refl _))

def finMaxNonneg : {n : Nat} → (Fin n → K) → K
  | 0, _ => CommRing.zero
  | n + 1, f => maxK (finMaxNonneg (fun i : Fin n => f i.castSucc)) (f (Fin.last n))

theorem finMaxNonneg_nonneg {n : Nat} (f : Fin n → K)
    (hf : ∀ i, OrderedField.le CommRing.zero (f i)) :
    OrderedField.le CommRing.zero (finMaxNonneg f) := by
  induction n with
  | zero => exact OrderedField.le_refl CommRing.zero
  | succ n ih =>
    simp only [finMaxNonneg]
    exact OrderedField.le_trans (ih (fun i => f i.castSucc) (fun i => hf i.castSucc))
      (maxK_le_left _ _)

theorem le_finMaxNonneg {n : Nat} (f : Fin n → K) (i : Fin n) :
    OrderedField.le (f i) (finMaxNonneg f) := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
    simp only [finMaxNonneg]
    by_cases hlast : i = Fin.last n
    · subst hlast; exact maxK_le_right _ _
    · have hlt : i.val < n :=
        Nat.lt_of_le_of_ne (Nat.lt_succ_iff.mp i.isLt) (fun hv => hlast (Fin.ext hv))
      let i' : Fin n := ⟨i.val, hlt⟩
      have hcast : i'.castSucc = i := Fin.ext rfl
      rw [← hcast]
      exact OrderedField.le_trans (ih (fun k => f k.castSucc) i') (maxK_le_left _ _)

theorem finMaxNonneg_le_of_forall {n : Nat} {f : Fin n → K} {B : K}
    (hB : OrderedField.le CommRing.zero B) (hf : ∀ i, OrderedField.le (f i) B) :
    OrderedField.le (finMaxNonneg f) B := by
  induction n with
  | zero => exact hB
  | succ n ih =>
    simp only [finMaxNonneg]
    exact maxK_lub (ih (fun i => hf i.castSucc)) (hf (Fin.last n))

end OrderedFinSum

/-! ## 3. Constructive IEEE-754 Binary Round-to-Nearest-Even Operator (`fl_rne`) -/

section RatFloat

/-- Exact integer powers of `2` over `Rat`. -/
def zpow2 (e : Int) : Rat := (2 : Rat) ^ e

private theorem two_ne_zero_rat : (2 : Rat) ≠ 0 := by decide

private theorem rat_lt_trans {a b c : Rat} (hab : a < b) (hbc : b < c) : a < c := by
  rw [Rat.lt_iff_le_and_ne] at hab hbc ⊢
  refine ⟨Rat.le_trans hab.1 hbc.1, ?_⟩
  intro heq
  subst heq
  exact hab.2 (Rat.le_antisymm hab.1 hbc.1)

private theorem rat_lt_of_lt_of_le {a b c : Rat} (hab : a < b) (hbc : b ≤ c) : a < c := by
  rw [Rat.lt_iff_le_and_ne] at hab ⊢
  refine ⟨Rat.le_trans hab.1 hbc, ?_⟩
  intro heq
  subst heq
  exact hab.2 (Rat.le_antisymm hab.1 hbc)

private theorem rat_lt_of_le_of_lt {a b c : Rat} (hab : a ≤ b) (hbc : b < c) : a < c := by
  rw [Rat.lt_iff_le_and_ne] at hbc ⊢
  refine ⟨Rat.le_trans hab hbc.1, ?_⟩
  intro heq
  subst heq
  exact hbc.2 (Rat.le_antisymm hbc.1 hab)

private theorem rat_inv_pos {a : Rat} (ha : (0 : Rat) < a) : (0 : Rat) < a⁻¹ := by
  have hne : a ≠ 0 := (Rat.lt_iff_le_and_ne.mp ha).2.symm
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

private theorem rat_natCast_pos {n : Nat} (hn : 0 < n) : (0 : Rat) < (n : Rat) := by
  have h : ((0 : Nat) : Rat) < (n : Rat) := Rat.natCast_lt_natCast.mpr hn
  exact h

private theorem rat_natCast_ne_zero {n : Nat} (hn : 0 < n) : (n : Rat) ≠ 0 :=
  (Rat.lt_iff_le_and_ne.mp (rat_natCast_pos hn)).2.symm

private theorem rat_pow2_nat_pos (k : Nat) : (0 : Rat) < (2 : Rat) ^ k := by
  have hpow : ((2 ^ k : Nat) : Rat) = (2 : Rat) ^ k := Rat.natCast_pow 2 k
  rw [← hpow]
  exact rat_natCast_pos (Nat.pow_pos (by decide : 0 < 2))

theorem zpow2_ofNat (k : Nat) : zpow2 (k : Int) = (2 : Rat) ^ k := rfl

theorem zpow2_ofNat_natCast (k : Nat) : zpow2 (k : Int) = ((2 ^ k : Nat) : Rat) := by
  rw [zpow2_ofNat, Rat.natCast_pow]
  rfl

theorem zpow2_add (a b : Int) : zpow2 (a + b) = zpow2 a * zpow2 b :=
  Rat.zpow_add two_ne_zero_rat a b

theorem zpow2_neg (a : Int) : zpow2 (-a) = (zpow2 a)⁻¹ :=
  Rat.zpow_neg 2 a

theorem zpow2_sub (a b : Int) : zpow2 (a - b) = zpow2 a / zpow2 b := by
  rw [Int.sub_eq_add_neg, zpow2_add, zpow2_neg, Rat.div_def]

theorem zpow2_zero : zpow2 0 = 1 := rfl

theorem zpow2_pos (e : Int) : (0 : Rat) < zpow2 e := by
  cases e with
  | ofNat k => exact rat_pow2_nat_pos k
  | negSucc k =>
    have h : Int.negSucc k = -((k + 1 : Nat) : Int) := by omega
    rw [h, zpow2_neg, zpow2_ofNat]
    exact rat_inv_pos (rat_pow2_nat_pos (k + 1))

theorem zpow2_ne_zero (e : Int) : zpow2 e ≠ 0 :=
  (Rat.lt_iff_le_and_ne.mp (zpow2_pos e)).2.symm

theorem zpow2_mono {a b : Int} (h : a ≤ b) : zpow2 a ≤ zpow2 b := by
  let d : Nat := (b - a).toNat
  have hb : b = a + (d : Int) := by omega
  rw [hb, zpow2_add, zpow2_ofNat_natCast]
  have h1 : (1 : Rat) ≤ ((2 ^ d : Nat) : Rat) :=
    Rat.natCast_le_natCast.mpr (Nat.pow_pos (by decide : 0 < 2))
  have hm := Rat.mul_le_mul_of_nonneg_left h1 (Rat.le_of_lt (zpow2_pos a))
  rw [Rat.mul_one] at hm
  exact hm

private theorem rat_div_le_div_right {a b c : Rat} (hab : a ≤ b) (hc : (0 : Rat) < c) :
    a / c ≤ b / c := by
  rw [Rat.div_def, Rat.div_def, Rat.mul_comm a c⁻¹, Rat.mul_comm b c⁻¹]
  exact Rat.mul_le_mul_of_nonneg_left hab (Rat.le_of_lt (rat_inv_pos hc))

private theorem rat_div_lt_div_right {a b c : Rat} (hab : a < b) (hc : (0 : Rat) < c) :
    a / c < b / c := by
  rw [Rat.div_def, Rat.div_def]
  exact Rat.mul_lt_mul_of_pos_right hab (rat_inv_pos hc)

private theorem rat_div_le_of_le_mul {a b c : Rat} (hc : (0 : Rat) < c) (h : a ≤ b * c) :
    a / c ≤ b := by
  have h1 := rat_div_le_div_right h hc
  rw [Rat.mul_div_cancel (Rat.lt_iff_le_and_ne.mp hc).2.symm] at h1
  exact h1

private theorem rat_le_div_of_mul_le {a b c : Rat} (hc : (0 : Rat) < c) (h : a * c ≤ b) :
    a ≤ b / c := by
  have h1 := rat_div_le_div_right h hc
  rw [Rat.mul_div_cancel (Rat.lt_iff_le_and_ne.mp hc).2.symm] at h1
  exact h1

private theorem rat_div_lt_of_lt_mul {a b c : Rat} (hc : (0 : Rat) < c) (h : a < b * c) :
    a / c < b := by
  have h1 := rat_div_lt_div_right h hc
  rw [Rat.mul_div_cancel (Rat.lt_iff_le_and_ne.mp hc).2.symm] at h1
  exact h1

private theorem rat_lt_div_of_mul_lt {a b c : Rat} (hc : (0 : Rat) < c) (h : a * c < b) :
    a < b / c := by
  have h1 := rat_div_lt_div_right h hc
  rw [Rat.mul_div_cancel (Rat.lt_iff_le_and_ne.mp hc).2.symm] at h1
  exact h1

private theorem rat_abs_eq_absK (a : Rat) : a.abs = absK a := by
  unfold Rat.abs absK
  rfl

private theorem rat_abs_nonneg (a : Rat) : (0 : Rat) ≤ a.abs := by
  rw [rat_abs_eq_absK]; exact absK_nonneg a

private theorem rat_abs_of_nonneg {a : Rat} (h : (0 : Rat) ≤ a) : a.abs = a := by
  rw [rat_abs_eq_absK]; exact absK_of_nonneg h

private theorem rat_abs_of_nonpos {a : Rat} (h : a ≤ (0 : Rat)) : a.abs = -a := by
  rw [rat_abs_eq_absK]; exact absK_of_nonpos h

private theorem rat_abs_neg (a : Rat) : (-a).abs = a.abs := by
  rw [rat_abs_eq_absK, rat_abs_eq_absK]; exact absK_neg a

private theorem rat_abs_mul (a b : Rat) : (a * b).abs = a.abs * b.abs := by
  rw [rat_abs_eq_absK, rat_abs_eq_absK, rat_abs_eq_absK]; exact absK_mul a b

private theorem rat_eq_num_div_den (a : Rat) : a = (a.num : Rat) / (a.den : Rat) := by
  have h := Rat.num_divInt_den a
  rw [Rat.divInt_eq_div] at h
  exact h.symm

private theorem rat_abs_eq_natAbs_div_den (a : Rat) :
    a.abs = (a.num.natAbs : Rat) / (a.den : Rat) := by
  have heq := rat_eq_num_div_den a
  cases Int.le_total 0 a.num with
  | inl hge =>
    have ha0 : (0 : Rat) ≤ a := Rat.num_nonneg.mp hge
    have hnat : (a.num.natAbs : Int) = a.num := Int.natAbs_of_nonneg hge
    have hcast : ((a.num.natAbs : Nat) : Rat) = (a.num : Rat) :=
      congrArg (Int.cast (R := Rat)) hnat
    rw [rat_abs_of_nonneg ha0, hcast]
    exact heq
  | inr hle =>
    have ha0 : a ≤ (0 : Rat) := by
      cases Rat.le_total (a := (0 : Rat)) (b := a) with
      | inl hpos =>
        have hn0 : a.num = 0 := Int.le_antisymm hle (Rat.num_nonneg.mpr hpos)
        rw [Rat.num_eq_zero.mp hn0]; exact Rat.le_refl
      | inr h => exact h
    have hnat : (a.num.natAbs : Int) = -a.num := Int.ofNat_natAbs_of_nonpos hle
    have hcast : ((a.num.natAbs : Nat) : Rat) = -(a.num : Rat) := by
      have := congrArg (Int.cast (R := Rat)) hnat
      rw [Rat.intCast_neg] at this
      exact this
    rw [rat_abs_of_nonpos ha0, hcast, Rat.div_def, Rat.neg_mul, ← Rat.div_def]
    exact congrArg (fun t => -t) heq

/-- Exact binary floating-point number `m * 2^e` with integer significand `m` and exponent `e`. -/
structure BinaryFloat where
  m : Int
  e : Int

/-- Exact rational value `m * 2^e` represented by a `BinaryFloat`. -/
def BinaryFloat.toRat (f : BinaryFloat) : Rat :=
  (f.m : Rat) * zpow2 f.e

/-- `f` is representable at binary significand precision `p : Nat` (`p=8` BF16, `p=11` FP16)
    when `|m| < 2^p`. -/
def BinaryFloat.Representable (p : Nat) (f : BinaryFloat) : Prop :=
  f.m.natAbs < 2 ^ p

/-- Exact computable binary exponent `⌊log₂ |x|⌋` for nonzero `x : Rat` (and `0` at `x = 0`). -/
def floorLog2 (x : Rat) : Int :=
  let n := x.num.natAbs
  let d := x.den
  if n = 0 then 0
  else
    let diff : Int := (Nat.log2 n : Int) - (Nat.log2 d : Int)
    if zpow2 diff ≤ x.abs then diff else diff - 1

/-- Specification of `floorLog2`: for every `x ≠ 0`, `2^(floorLog2 x) ≤ |x| < 2^(floorLog2 x + 1)`. -/
theorem floorLog2_spec {x : Rat} (hx : x ≠ 0) :
    zpow2 (floorLog2 x) ≤ x.abs ∧ x.abs < zpow2 (floorLog2 x + 1) := by
  have hn_ne : x.num.natAbs ≠ 0 := by
    intro h0
    exact hx (Rat.num_eq_zero.mp (Int.natAbs_eq_zero.mp h0))
  have hd_ne : x.den ≠ 0 := Nat.ne_of_gt x.den_pos
  have hden_pos : (0 : Rat) < (x.den : Rat) := rat_natCast_pos x.den_pos
  let kn : Nat := Nat.log2 x.num.natAbs
  let kd : Nat := Nat.log2 x.den
  let diff : Int := (kn : Int) - (kd : Int)
  have hn_lo : zpow2 (kn : Int) ≤ (x.num.natAbs : Rat) := by
    rw [zpow2_ofNat_natCast]
    exact Rat.natCast_le_natCast.mpr (Nat.log2_self_le hn_ne)
  have hn_hi : (x.num.natAbs : Rat) < zpow2 ((kn + 1 : Nat) : Int) := by
    rw [zpow2_ofNat_natCast]
    exact Rat.natCast_lt_natCast.mpr Nat.lt_log2_self
  have hd_lo : zpow2 (kd : Int) ≤ (x.den : Rat) := by
    rw [zpow2_ofNat_natCast]
    exact Rat.natCast_le_natCast.mpr (Nat.log2_self_le hd_ne)
  have hd_hi : (x.den : Rat) < zpow2 ((kd + 1 : Nat) : Int) := by
    rw [zpow2_ofNat_natCast]
    exact Rat.natCast_lt_natCast.mpr Nat.lt_log2_self
  have habs : x.abs = (x.num.natAbs : Rat) / (x.den : Rat) := rat_abs_eq_natAbs_div_den x
  have hlower_strict : zpow2 (diff - 1) < x.abs := by
    rw [habs]
    apply rat_lt_div_of_mul_lt hden_pos
    have h1 : zpow2 (diff - 1) * (x.den : Rat) < zpow2 (diff - 1) * zpow2 ((kd + 1 : Nat) : Int) :=
      Rat.mul_lt_mul_of_pos_left hd_hi (zpow2_pos (diff - 1))
    have hexp : diff - 1 + ((kd + 1 : Nat) : Int) = (kn : Int) := by
      dsimp [diff]; omega
    rw [← zpow2_add, hexp] at h1
    exact rat_lt_of_lt_of_le h1 hn_lo
  have hupper_strict : x.abs < zpow2 (diff + 1) := by
    rw [habs]
    apply rat_div_lt_of_lt_mul hden_pos
    have h1 : zpow2 (diff + 1) * zpow2 (kd : Int) ≤ zpow2 (diff + 1) * (x.den : Rat) :=
      Rat.mul_le_mul_of_nonneg_left hd_lo (Rat.le_of_lt (zpow2_pos (diff + 1)))
    have hexp : diff + 1 + (kd : Int) = ((kn + 1 : Nat) : Int) := by
      dsimp [diff]; omega
    rw [← zpow2_add, hexp] at h1
    exact rat_lt_of_lt_of_le hn_hi h1
  unfold floorLog2
  rw [ite_neg hn_ne]
  change (zpow2 (if zpow2 diff ≤ x.abs then diff else diff - 1) ≤ x.abs ∧
          x.abs < zpow2 ((if zpow2 diff ≤ x.abs then diff else diff - 1) + 1))
  by_cases hcmp : zpow2 diff ≤ x.abs
  · rw [ite_pos hcmp]
    exact ⟨hcmp, hupper_strict⟩
  · rw [ite_neg hcmp]
    have hlt : x.abs < zpow2 diff := by
      cases Rat.le_total (a := zpow2 diff) (b := x.abs) with
      | inl h => exact absurd h hcmp
      | inr h =>
        rw [Rat.lt_iff_le_and_ne]
        refine ⟨h, ?_⟩
        intro heq; rw [heq] at hcmp; exact hcmp Rat.le_refl
    have hre : diff - 1 + 1 = diff := by omega
    rw [hre]
    exact ⟨Rat.le_of_lt hlower_strict, hlt⟩

theorem floorLog2_eq_of_bounds {x : Rat} (hx : x ≠ 0) {e : Int}
    (hlo : zpow2 e ≤ x.abs) (hhi : x.abs < zpow2 (e + 1)) :
    floorLog2 x = e := by
  have ⟨hfl_lo, hfl_hi⟩ := floorLog2_spec hx
  have hle1 : floorLog2 x ≤ e := by
    by_cases h : floorLog2 x ≤ e
    · exact h
    · have hge : e + 1 ≤ floorLog2 x := by omega
      have hbad : x.abs < x.abs :=
        rat_lt_of_lt_of_le (rat_lt_of_lt_of_le hhi (zpow2_mono hge)) hfl_lo
      exact absurd hbad (fun hlt => (Rat.lt_iff_le_and_ne.mp hlt).2 rfl)
  have hle2 : e ≤ floorLog2 x := by
    by_cases h : e ≤ floorLog2 x
    · exact h
    · have hge : floorLog2 x + 1 ≤ e := by omega
      have hbad : x.abs < x.abs :=
        rat_lt_of_lt_of_le (rat_lt_of_lt_of_le hfl_hi (zpow2_mono hge)) hlo
      exact absurd hbad (fun hlt => (Rat.lt_iff_le_and_ne.mp hlt).2 rfl)
  exact Int.le_antisymm hle1 hle2

/-- Unit in the last place `ulp(p, x) = 2^(⌊log₂ |x|⌋ + 1 - p)` (and `0` at `x = 0`). -/
def ulp (p : Nat) (x : Rat) : Rat :=
  if x = 0 then 0 else zpow2 (floorLog2 x + 1 - (p : Int))

theorem ulp_pos {p : Nat} {x : Rat} (hx : x ≠ 0) : (0 : Rat) < ulp p x := by
  unfold ulp
  rw [ite_neg hx]
  exact zpow2_pos _

theorem ulp_nonneg (p : Nat) (x : Rat) : (0 : Rat) ≤ ulp p x := by
  by_cases hx : x = 0
  · subst hx; unfold ulp; rw [ite_pos rfl]; exact Rat.le_refl
  · exact Rat.le_of_lt (ulp_pos hx)

/-- Exact round-to-nearest-even of a nonnegative rational `y = n / d` to `Nat`. -/
def roundNearestEvenNonneg (y : Rat) : Nat :=
  let n := y.num.toNat
  let d := y.den
  let q := n / d
  let r := n % d
  if 2 * r < d then q
  else if d < 2 * r then q + 1
  else if q % 2 = 0 then q else q + 1

theorem roundNearestEvenNonneg_natCast (m : Nat) :
    roundNearestEvenNonneg (m : Rat) = m := by
  unfold roundNearestEvenNonneg
  have hnum : ((m : Rat).num) = (m : Int) := rfl
  have hden : ((m : Rat).den) = 1 := rfl
  simp only [hnum, hden, Int.toNat_natCast, Nat.div_one, Nat.mod_one]
  rfl

theorem roundNearestEvenNonneg_abs_sub_le_half {y : Rat} (hy : (0 : Rat) ≤ y) :
    (((roundNearestEvenNonneg y : Nat) : Rat) - y).abs ≤ mkRat 1 2 := by
  have hnum_nn : 0 ≤ y.num := Rat.num_nonneg.mpr hy
  have hden_pos : 0 < y.den := y.den_pos
  have hden_rat_pos : (0 : Rat) < (y.den : Rat) := rat_natCast_pos hden_pos
  have hden_ne : (y.den : Rat) ≠ 0 := rat_natCast_ne_zero hden_pos
  let n : Nat := y.num.toNat
  let d : Nat := y.den
  let q : Nat := n / d
  let r : Nat := n % d
  have hn_cast : (n : Rat) = (y.num : Rat) := by
    have h1 : (n : Int) = y.num := Int.toNat_of_nonneg hnum_nn
    exact congrArg (Int.cast (R := Rat)) h1
  have hy_eq : y = (n : Rat) / (d : Rat) := by
    rw [hn_cast]; exact rat_eq_num_div_den y
  have hdivmod : d * q + r = n := Nat.div_add_mod n d
  have hr_lt : r < d := Nat.mod_lt n hden_pos
  have hhalf : mkRat 1 2 = (1 : Rat) / (2 : Rat) := by
    rw [Rat.div_def, Rat.one_mul, Rat.inv_def]; decide
  have h2_pos : (0 : Rat) < (2 : Rat) := by decide
  have hcase_q : 2 * r ≤ d → (((q : Nat) : Rat) - y).abs ≤ mkRat 1 2 := by
    intro h2r
    have hdiff : ((q : Nat) : Rat) - y = -((r : Rat) / (d : Rat)) := by
      rw [hy_eq]
      have hmul_eq : (((q : Nat) : Rat) - (n : Rat) / (d : Rat)) * (d : Rat) = -(r : Rat) := by
        rw [Rat.sub_eq_add_neg, Rat.add_mul, Rat.neg_mul, Rat.div_mul_cancel hden_ne]
        have hnat : ((q * d + r : Nat) : Rat) = (n : Rat) := by
          have : q * d + r = n := by rw [Nat.mul_comm]; exact hdivmod
          exact congrArg (Nat.cast (R := Rat)) this
        rw [← hnat, Rat.natCast_add, Rat.natCast_mul]
        have hneg : -((q : Rat) * (d : Rat) + (r : Rat)) = -((q : Rat) * (d : Rat)) + -(r : Rat) := by
          apply add_left_cancel (K := Rat) (a := (q : Rat) * (d : Rat) + (r : Rat))
          change ((q : Rat) * (d : Rat) + (r : Rat)) + -((q : Rat) * (d : Rat) + (r : Rat)) =
                 ((q : Rat) * (d : Rat) + (r : Rat)) + (-((q : Rat) * (d : Rat)) + -(r : Rat))
          rw [Rat.add_neg_cancel,
              Rat.add_assoc, ← Rat.add_assoc (r : Rat), Rat.add_comm (r : Rat) (-((q : Rat) * (d : Rat))),
              Rat.add_assoc (-((q : Rat) * (d : Rat))), ← Rat.add_assoc,
              Rat.add_neg_cancel, Rat.add_neg_cancel, Rat.zero_add]
        rw [hneg, ← Rat.add_assoc, Rat.add_neg_cancel, Rat.zero_add]
      have hdiv := congrArg (· / (d : Rat)) hmul_eq
      rw [Rat.mul_div_cancel hden_ne] at hdiv
      rw [hdiv, Rat.div_def, Rat.div_def, Rat.neg_mul]
    rw [hdiff, rat_abs_neg]
    have hr_nn : (0 : Rat) ≤ (r : Rat) / (d : Rat) := by
      rw [Rat.div_def]
      exact mul_nonneg (K := Rat) (Rat.natCast_le_natCast.mpr (Nat.zero_le r))
        (Rat.le_of_lt (rat_inv_pos hden_rat_pos))
    rw [rat_abs_of_nonneg hr_nn, hhalf]
    apply rat_div_le_of_le_mul hden_rat_pos
    have hle_rat : ((2 * r : Nat) : Rat) ≤ (d : Rat) := Rat.natCast_le_natCast.mpr h2r
    rw [Rat.natCast_mul] at hle_rat
    have hstep := rat_div_le_div_right hle_rat h2_pos
    rw [Rat.mul_comm ((2 : Nat) : Rat) (r : Rat),
        show ((2 : Nat) : Rat) = (2 : Rat) from rfl,
        Rat.mul_div_cancel (by decide : (2 : Rat) ≠ 0)] at hstep
    rw [Rat.div_def, Rat.one_mul, Rat.mul_comm (2 : Rat)⁻¹ (d : Rat), ← Rat.div_def]
    exact hstep
  have hcase_q1 : d ≤ 2 * r → ((((q + 1 : Nat) : Rat)) - y).abs ≤ mkRat 1 2 := by
    intro h2r
    let s : Nat := d - r
    have hs_add : r + s = d := Nat.add_sub_of_le (Nat.le_of_lt hr_lt)
    have h2s : 2 * s ≤ d := by omega
    have hdiff : ((q + 1 : Nat) : Rat) - y = (s : Rat) / (d : Rat) := by
      rw [hy_eq]
      have hmul_eq : (((q + 1 : Nat) : Rat) - (n : Rat) / (d : Rat)) * (d : Rat) = (s : Rat) := by
        rw [Rat.sub_eq_add_neg, Rat.add_mul, Rat.neg_mul, Rat.div_mul_cancel hden_ne]
        have hnat1 : ((q * d + r : Nat) : Rat) = (n : Rat) := by
          have : q * d + r = n := by rw [Nat.mul_comm]; exact hdivmod
          exact congrArg (Nat.cast (R := Rat)) this
        have hnat2 : (((q + 1) * d : Nat) : Rat) = ((q * d + r : Nat) : Rat) + (s : Rat) := by
          have : (q + 1) * d = (q * d + r) + s := by
            rw [Nat.add_mul, Nat.one_mul, Nat.add_assoc, hs_add]
          rw [← Rat.natCast_add]
          exact congrArg (Nat.cast (R := Rat)) this
        rw [← Rat.natCast_mul, hnat2, hnat1, Rat.add_comm (n : Rat) (s : Rat),
            Rat.add_assoc, Rat.add_neg_cancel, Rat.add_zero]
      have hdiv := congrArg (· / (d : Rat)) hmul_eq
      rw [Rat.mul_div_cancel hden_ne] at hdiv
      exact hdiv
    rw [hdiff]
    have hs_nn : (0 : Rat) ≤ (s : Rat) / (d : Rat) := by
      rw [Rat.div_def]
      exact mul_nonneg (K := Rat) (Rat.natCast_le_natCast.mpr (Nat.zero_le s))
        (Rat.le_of_lt (rat_inv_pos hden_rat_pos))
    rw [rat_abs_of_nonneg hs_nn, hhalf]
    apply rat_div_le_of_le_mul hden_rat_pos
    have hle_rat : ((2 * s : Nat) : Rat) ≤ (d : Rat) := Rat.natCast_le_natCast.mpr h2s
    rw [Rat.natCast_mul] at hle_rat
    have hstep := rat_div_le_div_right hle_rat h2_pos
    rw [Rat.mul_comm ((2 : Nat) : Rat) (s : Rat),
        show ((2 : Nat) : Rat) = (2 : Rat) from rfl,
        Rat.mul_div_cancel (by decide : (2 : Rat) ≠ 0)] at hstep
    rw [Rat.div_def, Rat.one_mul, Rat.mul_comm (2 : Rat)⁻¹ (d : Rat), ← Rat.div_def]
    exact hstep
  unfold roundNearestEvenNonneg
  change ((((if 2 * r < d then q else if d < 2 * r then q + 1 else if q % 2 = 0 then q else q + 1 : Nat) : Rat)) - y).abs ≤ mkRat 1 2
  by_cases h1 : 2 * r < d
  · rw [ite_pos h1]; exact hcase_q (Nat.le_of_lt h1)
  · rw [ite_neg h1]
    by_cases h2 : d < 2 * r
    · rw [ite_pos h2]; exact hcase_q1 (Nat.le_of_lt h2)
    · rw [ite_neg h2]
      have heq : 2 * r = d := by omega
      by_cases h3 : q % 2 = 0
      · rw [ite_pos h3]; exact hcase_q (Nat.le_of_eq heq)
      · rw [ite_neg h3]; exact hcase_q1 (Nat.le_of_eq heq.symm)

/--
Constructive exact IEEE-754 binary round-to-nearest-even floating-point rounding operator
`fl_rne (p : Nat) (x : Rat) : Rat` (`p = 8` for BF16, `p = 11` for FP16; unbounded exponent).
-/
def fl_rne (p : Nat) (x : Rat) : Rat :=
  if x = 0 then 0
  else
    let u := ulp p x
    let mag := ((roundNearestEvenNonneg (x.abs / u) : Nat) : Rat) * u
    if 0 ≤ x then mag else -mag

/--
**Half-ULP Rounding Error Theorem (`fl_rne_abs_error_le_half_ulp`).**
For every significand precision `p : Nat` and every exact rational `x : Rat`:
`|fl_rne p x - x| ≤ (1/2) * ulp(p, x)`.
-/
theorem fl_rne_abs_error_le_half_ulp (p : Nat) (x : Rat) :
    (fl_rne p x - x).abs ≤ mkRat 1 2 * ulp p x := by
  by_cases hx : x = 0
  · subst hx
    unfold fl_rne ulp
    rw [ite_pos rfl, ite_pos rfl, Rat.mul_zero, Rat.sub_eq_add_neg, Rat.add_neg_cancel]
    exact Rat.le_refl
  · unfold fl_rne
    rw [ite_neg hx]
    dsimp only
    have hu_pos : (0 : Rat) < ulp p x := ulp_pos hx
    have hu_ne : ulp p x ≠ 0 := (Rat.lt_iff_le_and_ne.mp hu_pos).2.symm
    have hy_nn : (0 : Rat) ≤ x.abs / ulp p x := by
      rw [Rat.div_def]
      exact mul_nonneg (K := Rat) (rat_abs_nonneg x) (Rat.le_of_lt (rat_inv_pos hu_pos))
    have hstep := roundNearestEvenNonneg_abs_sub_le_half hy_nn
    have hmul := mul_le_mul_of_nonneg_right (K := Rat) hstep (Rat.le_of_lt hu_pos)
    let m : Rat := ((roundNearestEvenNonneg (x.abs / ulp p x) : Nat) : Rat) * ulp p x
    have hmag_err : (m - x.abs).abs ≤ mkRat 1 2 * ulp p x := by
      have hfactor : m - x.abs =
          (((roundNearestEvenNonneg (x.abs / ulp p x) : Nat) : Rat) - x.abs / ulp p x) * ulp p x := by
        dsimp [m]
        rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, Rat.add_mul, Rat.neg_mul,
            Rat.div_mul_cancel hu_ne]
      rw [hfactor, rat_abs_mul, rat_abs_of_nonneg (Rat.le_of_lt hu_pos)]
      exact hmul
    by_cases hge : (0 : Rat) ≤ x
    · rw [ite_pos hge]
      have hxabs : x.abs = x := rat_abs_of_nonneg hge
      rw [hxabs] at hmag_err
      exact hmag_err
    · rw [ite_neg hge]
      have hle : x ≤ (0 : Rat) := by
        cases Rat.le_total (a := (0 : Rat)) (b := x) with
        | inl h => exact absurd h hge
        | inr h => exact h
      have hxabs : x.abs = -x := rat_abs_of_nonpos hle
      have hneg_eq : (-m) - x = -(m - x.abs) := by
        rw [hxabs, Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, Rat.neg_neg]
        apply add_left_cancel (K := Rat) (a := m + x)
        change (m + x) + (-m + -x) = (m + x) + -(m + x)
        rw [Rat.add_neg_cancel,
            Rat.add_assoc, ← Rat.add_assoc x, Rat.add_comm x (-m),
            Rat.add_assoc (-m), ← Rat.add_assoc,
            Rat.add_neg_cancel, Rat.add_neg_cancel, Rat.zero_add]
      change ((-m) - x).abs ≤ mkRat 1 2 * ulp p x
      rw [hneg_eq, rat_abs_neg]
      exact hmag_err

/--
**Higham Relative Rounding Bound (`fl_rne_rel_error_le_unit_roundoff`).**
For every `p ≥ 1` and `x : Rat`, `|fl_rne p x - x| ≤ 2^{-p} * |x|` (`u_BF16 = 2^{-8}`, `u_FP16 = 2^{-11}`).
-/
theorem fl_rne_rel_error_le_unit_roundoff (p : Nat) (x : Rat) :
    (fl_rne p x - x).abs ≤ zpow2 (-(p : Int)) * x.abs := by
  have h1 := fl_rne_abs_error_le_half_ulp p x
  by_cases hx : x = 0
  · subst hx
    unfold ulp at h1
    rw [ite_pos rfl, Rat.mul_zero] at h1
    have h0 : (0 : Rat).abs = 0 := by decide
    rw [h0, Rat.mul_zero]
    exact h1
  · have hfl := (floorLog2_spec hx).1
    have hhalf : mkRat 1 2 = zpow2 (-1) := by
      unfold zpow2
      rw [Rat.zpow_neg]
      change mkRat 1 2 = ((2 : Rat) ^ (1 : Nat))⁻¹
      rw [Rat.inv_def]; decide
    unfold ulp at h1
    rw [ite_neg hx, hhalf, ← zpow2_add] at h1
    have hexp : (-1 : Int) + (floorLog2 x + 1 - (p : Int)) = -(p : Int) + floorLog2 x := by omega
    rw [hexp, zpow2_add] at h1
    have h2 := Rat.mul_le_mul_of_nonneg_left hfl (Rat.le_of_lt (zpow2_pos (-(p : Int))))
    exact Rat.le_trans h1 h2

/--
**Exactness on Dyadic Representables (`fl_rne_exact_of_representable`).**
Every binary floating-point value `f = m * 2^e` with `|m| < 2^p` (`p ≥ 1`) is a fixed point of `fl_rne p`.
-/
theorem fl_rne_exact_of_representable {p : Nat} (f : BinaryFloat)
    (hrep : f.Representable p) :
    fl_rne p f.toRat = f.toRat := by
  by_cases hm : f.m = 0
  · have hz : f.toRat = 0 := by unfold BinaryFloat.toRat; rw [hm]; exact Rat.zero_mul _
    rw [hz]; unfold fl_rne; rw [ite_pos rfl]
  · have hm_pos : f.m.natAbs ≠ 0 := fun h0 => hm (Int.natAbs_eq_zero.mp h0)
    have hx_ne : f.toRat ≠ 0 := by
      unfold BinaryFloat.toRat
      intro h0
      have hcast_ne : (f.m : Rat) ≠ 0 := by
        intro hc
        cases Int.le_total 0 f.m with
        | inl hge =>
          have hpos : (0 : Int) < f.m := by omega
          have hrpos : (0 : Rat) < (f.m : Rat) := Rat.intCast_lt_intCast.mpr hpos
          rw [hc] at hrpos
          exact (Rat.lt_iff_le_and_ne.mp hrpos).2 rfl
        | inr hle =>
          have hneg : f.m < (0 : Int) := by omega
          have hrneg : (f.m : Rat) < (0 : Rat) := Rat.intCast_lt_intCast.mpr hneg
          rw [hc] at hrneg
          exact (Rat.lt_iff_le_and_ne.mp hrneg).2 rfl
      exact mul_ne_zero_local hcast_ne (zpow2_ne_zero f.e) h0
    have habs_toRat : f.toRat.abs = (f.m.natAbs : Rat) * zpow2 f.e := by
      unfold BinaryFloat.toRat
      rw [rat_abs_mul, rat_abs_of_nonneg (Rat.le_of_lt (zpow2_pos f.e))]
      have hma : (f.m : Rat).abs = (f.m.natAbs : Rat) := by
        cases Int.le_total 0 f.m with
        | inl hge =>
          have hr : (0 : Rat) ≤ (f.m : Rat) := Rat.intCast_le_intCast.mpr hge
          rw [rat_abs_of_nonneg hr]
          have h1 : (f.m.natAbs : Int) = f.m := Int.natAbs_of_nonneg hge
          exact (congrArg (Int.cast (R := Rat)) h1).symm
        | inr hle =>
          have hr : (f.m : Rat) ≤ (0 : Rat) := Rat.intCast_le_intCast.mpr hle
          rw [rat_abs_of_nonpos hr]
          have h1 : (f.m.natAbs : Int) = -f.m := Int.ofNat_natAbs_of_nonpos hle
          have h2 : ((f.m.natAbs : Nat) : Rat) = -(f.m : Rat) := by
            have := congrArg (Int.cast (R := Rat)) h1
            rw [Rat.intCast_neg] at this
            exact this
          exact h2.symm
      rw [hma]
    let k : Nat := Nat.log2 f.m.natAbs
    have hk_lt_p : k < p := by
      by_cases h : k < p
      · exact h
      · have hge : p ≤ k := Nat.le_of_not_lt h
        have hpow_le : 2 ^ p ≤ 2 ^ k := Nat.pow_le_pow_right (by decide : 0 < 2) hge
        have hbad : 2 ^ p ≤ f.m.natAbs := Nat.le_trans hpow_le (Nat.log2_self_le hm_pos)
        exact absurd hrep (Nat.not_lt_of_ge hbad)
    have hlo : zpow2 ((k : Int) + f.e) ≤ f.toRat.abs := by
      rw [habs_toRat, zpow2_add, zpow2_ofNat_natCast]
      exact mul_le_mul_of_nonneg_right (K := Rat)
        (Rat.natCast_le_natCast.mpr (Nat.log2_self_le hm_pos)) (Rat.le_of_lt (zpow2_pos f.e))
    have hhi : f.toRat.abs < zpow2 (((k : Int) + f.e) + 1) := by
      rw [habs_toRat]
      have hexp : ((k : Int) + f.e) + 1 = ((k + 1 : Nat) : Int) + f.e := by omega
      rw [hexp, zpow2_add, zpow2_ofNat_natCast]
      exact Rat.mul_lt_mul_of_pos_right
        (Rat.natCast_lt_natCast.mpr Nat.lt_log2_self) (zpow2_pos f.e)
    have hfl : floorLog2 f.toRat = (k : Int) + f.e := floorLog2_eq_of_bounds hx_ne hlo hhi
    let s : Nat := p - (k + 1)
    have hdiv_exact : f.toRat.abs / ulp p f.toRat = ((f.m.natAbs * 2 ^ s : Nat) : Rat) := by
      unfold ulp
      rw [ite_neg hx_ne, hfl, habs_toRat, Rat.div_def, Rat.mul_assoc, ← zpow2_neg, ← zpow2_add]
      have hexp : f.e + -((k : Int) + f.e + 1 - (p : Int)) = (s : Int) := by dsimp [s]; omega
      rw [hexp, zpow2_ofNat_natCast, Rat.natCast_mul]
    unfold fl_rne
    rw [ite_neg hx_ne]
    dsimp only
    rw [hdiv_exact, roundNearestEvenNonneg_natCast]
    have hmag_eq : ((f.m.natAbs * 2 ^ s : Nat) : Rat) * ulp p f.toRat = f.toRat.abs := by
      rw [← hdiv_exact, Rat.div_mul_cancel (Rat.lt_iff_le_and_ne.mp (ulp_pos hx_ne)).2.symm]
    rw [hmag_eq]
    by_cases hge : (0 : Rat) ≤ f.toRat
    · rw [ite_pos hge, rat_abs_of_nonneg hge]
    · rw [ite_neg hge]
      have hle : f.toRat ≤ (0 : Rat) := by
        cases Rat.le_total (a := (0 : Rat)) (b := f.toRat) with
        | inl h => exact absurd h hge
        | inr h => exact h
      rw [rat_abs_of_nonpos hle, Rat.neg_neg]
where
  mul_ne_zero_local {a b : Rat} (ha : a ≠ 0) (hb : b ≠ 0) : a * b ≠ 0 := by
    intro h
    have h1 := congrArg (fun t => b⁻¹ * (a⁻¹ * t)) h
    rw [← Rat.mul_assoc a⁻¹ a b, Rat.inv_mul_cancel a ha, Rat.one_mul,
        Rat.inv_mul_cancel b hb, Rat.mul_zero, Rat.mul_zero] at h1
    exact (by decide : (1 : Rat) ≠ 0) h1

/-- Every exact power of two `2^k` (`k : Int`) is an exact fixed point of `fl_rne p` for `p ≥ 1`. -/
theorem fl_rne_exact_zpow2 {p : Nat} (hp : 1 ≤ p) (k : Int) :
    fl_rne p (zpow2 k) = zpow2 k := by
  let f : BinaryFloat := ⟨1, k⟩
  have hrep : f.Representable p := by
    unfold BinaryFloat.Representable
    have h1 : (1 : Int).natAbs = 1 := rfl
    rw [h1]
    have h2 : 2 ^ 1 ≤ 2 ^ p := Nat.pow_le_pow_right (by decide : 0 < 2) hp
    omega
  have hval : f.toRat = zpow2 k := by
    unfold BinaryFloat.toRat
    exact Rat.one_mul (zpow2 k)
  rw [← hval]
  exact fl_rne_exact_of_representable f hrep

/-! ### Constructive Concrete IEEE-754 Witnesses (Zero External `|E| ≥ c*u` Hypotheses!) -/

private theorem zpow2_neg_nat (k : Nat) : zpow2 (-(k : Int)) = mkRat 1 (2 ^ k) := by
  unfold zpow2
  rw [Rat.zpow_neg]
  have hpow : (2 : Rat) ^ (k : Int) = ((2 ^ k : Nat) : Rat) := zpow2_ofNat_natCast k
  rw [hpow]
  have h : mkRat 1 (2 ^ k) = Rat.divInt 1 ((2 ^ k : Nat) : Int) := rfl
  rw [h, Rat.divInt_eq_div, Rat.div_def]
  exact (Rat.one_mul _).symm

private theorem fl_rne_eval_unit_binade {p : Nat} {x u : Rat} {q : Nat}
    (hlo : (1 : Rat) ≤ x) (hhi : x < (2 : Rat))
    (hu : zpow2 (1 - (p : Int)) = u)
    (hq : roundNearestEvenNonneg (x / u) = q) :
    fl_rne p x = (q : Rat) * u := by
  have hx_pos : (0 : Rat) < x := rat_lt_of_lt_of_le (by decide : (0 : Rat) < 1) hlo
  have hx_ne : x ≠ 0 := (Rat.lt_iff_le_and_ne.mp hx_pos).2.symm
  have hx_ge : (0 : Rat) ≤ x := Rat.le_of_lt hx_pos
  have hx_abs : x.abs = x := rat_abs_of_nonneg hx_ge
  have hfl : floorLog2 x = 0 := by
    apply floorLog2_eq_of_bounds hx_ne
    · rw [hx_abs, zpow2_zero]; exact hlo
    · rw [hx_abs]; exact hhi
  have hulp : ulp p x = u := by
    unfold ulp
    rw [ite_neg hx_ne, hfl]
    have h0 : (0 : Int) + 1 - (p : Int) = 1 - (p : Int) := by omega
    rw [h0, hu]
  unfold fl_rne
  rw [ite_neg hx_ne]
  dsimp only
  rw [hulp, hx_abs, hq, ite_pos hx_ge]

/--
**(a) BF16 Exact Background Absorption (`bf16_background_absorption_exact`).**
Constructively proves WITHOUT external error assumptions that BF16 (`p = 8`) absorbs `2^{-10} = 1/1024`
into an `O(1)` background (`fl_rne 8 (1 + 1/1024) = 1`), so rescaling `(fl_rne 8 (1 + eps^2) - 1) / eps^2`
at `eps = 1/32` (`eps^2 = 1/1024`) yields `0` instead of `1` (`|0 - 1| = 1 ≥ 1`, 100% destruction).
-/
theorem bf16_background_absorption_exact :
    let eps : Rat := mkRat 1 32
    let eps2 : Rat := eps * eps
    let mixed : Rat := fl_rne 8 (1 + eps2)
    let recovered : Rat := (mixed - 1) / eps2
    eps2 = mkRat 1 1024
    ∧ fl_rne 8 (1 + mkRat 1 1024) = 1
    ∧ mixed = 1
    ∧ recovered = 0
    ∧ (recovered - 1).abs = 1
    ∧ (1 : Rat) ≤ (recovered - 1).abs := by
  intro eps eps2 mixed recovered
  have heps2 : eps2 = mkRat 1 1024 := by
    dsimp [eps2, eps]; rw [Rat.mkRat_mul_mkRat]; decide
  have hsum : (1 : Rat) + mkRat 1 1024 = mkRat 1025 1024 := by
    rw [Rat.add_def]; decide
  have hu8 : zpow2 (1 - (8 : Int)) = mkRat 1 128 := by
    have h := zpow2_neg_nat 7
    exact h
  have hdiv : mkRat 1025 1024 / mkRat 1 128 = mkRat 1025 8 := by
    rw [Rat.div_def, Rat.inv_def, Rat.mul_def]; decide
  have hfl1 : fl_rne 8 (1 + mkRat 1 1024) = 1 := by
    rw [hsum]
    have heval := fl_rne_eval_unit_binade (p := 8) (x := mkRat 1025 1024) (u := mkRat 1 128) (q := 128)
      (by decide) (by decide) hu8 (by rw [hdiv]; decide)
    rw [heval, Rat.mul_def]; decide
  have hmixed : mixed = 1 := by
    dsimp [mixed]; rw [heps2, hfl1]
  have hrec : recovered = 0 := by
    dsimp [recovered]; rw [hmixed, Rat.sub_eq_add_neg, Rat.add_neg_cancel, Rat.div_def, Rat.zero_mul]
  have habs : (recovered - 1).abs = 1 := by
    rw [hrec, Rat.sub_def]; decide
  refine ⟨heps2, hfl1, hmixed, hrec, habs, ?_⟩
  rw [habs]; exact Rat.le_refl

/--
**(b) BF16 Power-of-Two Exact Scaling (`bf16_power_of_two_exact_scaling`).**
Constructively proves that without `O(1)` background mixing, small magnitude `eps^2 = 2^{-16}`
and rescaling factor `eps^{-2} = 2^{16}` are exact in BF16 (`fl_rne 8 (1/65536) * fl_rne 8 65536 = 1`,
zero error), isolating background mixing as the causal mechanism.
-/
theorem bf16_power_of_two_exact_scaling :
    fl_rne 8 (mkRat 1 65536) = mkRat 1 65536
    ∧ fl_rne 8 (65536 : Rat) = (65536 : Rat)
    ∧ fl_rne 8 (mkRat 1 65536) * fl_rne 8 (65536 : Rat) = (1 : Rat)
    ∧ fl_rne 8 (fl_rne 8 (mkRat 1 65536) * fl_rne 8 (65536 : Rat)) = (1 : Rat)
    ∧ (fl_rne 8 (mkRat 1 65536) * fl_rne 8 (65536 : Rat) - 1).abs = 0 := by
  have hlo : fl_rne 8 (mkRat 1 65536) = mkRat 1 65536 := by
    have hz : zpow2 (-16) = mkRat 1 65536 := zpow2_neg_nat 16
    rw [← hz]; exact fl_rne_exact_zpow2 (by decide : 1 ≤ 8) (-16)
  have hhi : fl_rne 8 (65536 : Rat) = (65536 : Rat) := by
    have hz : zpow2 16 = (65536 : Rat) := zpow2_ofNat_natCast 16
    rw [← hz]; exact fl_rne_exact_zpow2 (by decide : 1 ≤ 8) 16
  have hprod : fl_rne 8 (mkRat 1 65536) * fl_rne 8 (65536 : Rat) = (1 : Rat) := by
    rw [hlo, hhi, Rat.mul_def]; decide
  have h1 : fl_rne 8 (1 : Rat) = (1 : Rat) := by
    have hz : zpow2 0 = (1 : Rat) := zpow2_zero
    rw [← hz]; exact fl_rne_exact_zpow2 (by decide : 1 ≤ 8) 0
  refine ⟨hlo, hhi, hprod, ?_, ?_⟩
  · rw [hprod, h1]
  · rw [hprod, Rat.sub_def]; decide

/--
**(c) FP16 Exact Background Absorption vs Preservation (`fp16_background_absorption_exact`).**
Constructively proves that FP16 (`p = 11`) absorbs `2^{-13} = 1/8192` into `1` (`fl_rne 11 (1 + 1/8192) = 1`),
while preserving `2^{-10} = 1/1024` exactly (`fl_rne 11 (1 + 1/1024) = 1 + 1/1024 ≠ 1`).
-/
theorem fp16_background_absorption_exact :
    fl_rne 11 (1 + mkRat 1 8192) = 1
    ∧ fl_rne 11 (1 + mkRat 1 1024) = 1 + mkRat 1 1024
    ∧ fl_rne 11 (1 + mkRat 1 1024) ≠ 1 := by
  have hsum1 : (1 : Rat) + mkRat 1 8192 = mkRat 8193 8192 := by
    rw [Rat.add_def]; decide
  have hsum2 : (1 : Rat) + mkRat 1 1024 = mkRat 1025 1024 := by
    rw [Rat.add_def]; decide
  have hu11 : zpow2 (1 - (11 : Int)) = mkRat 1 1024 := zpow2_neg_nat 10
  have hdiv1 : mkRat 8193 8192 / mkRat 1 1024 = mkRat 8193 8 := by
    rw [Rat.div_def, Rat.inv_def, Rat.mul_def]; decide
  have habs : fl_rne 11 (1 + mkRat 1 8192) = 1 := by
    rw [hsum1]
    have heval := fl_rne_eval_unit_binade (p := 11) (x := mkRat 8193 8192) (u := mkRat 1 1024) (q := 1024)
      (by decide) (by decide) hu11 (by rw [hdiv1]; decide)
    rw [heval, Rat.mul_def]; decide
  have hpres : fl_rne 11 (1 + mkRat 1 1024) = 1 + mkRat 1 1024 := by
    let f : BinaryFloat := ⟨1025, -10⟩
    have hf : f.toRat = (1 : Rat) + mkRat 1 1024 := by
      unfold BinaryFloat.toRat
      dsimp [f]
      have hz10 : zpow2 (-10) = mkRat 1 1024 := zpow2_neg_nat 10
      rw [hsum2, hz10, Rat.mul_def]; decide
    rw [← hf]
    exact fl_rne_exact_of_representable f (by unfold BinaryFloat.Representable; decide)
  refine ⟨habs, hpres, ?_⟩
  rw [hpres, hsum2]; decide

/-- Exact IEEE-754 ties-to-even verification on BF16 half-ULP midpoints (`128.5 → 128`, `129.5 → 130`). -/
theorem fl_rne_bf16_tie_to_even_witness :
    fl_rne 8 (1 + mkRat 1 256) = 1
    ∧ fl_rne 8 (1 + mkRat 3 256) = 1 + mkRat 1 64 := by
  have hu8 : zpow2 (1 - (8 : Int)) = mkRat 1 128 := zpow2_neg_nat 7
  have hs1 : (1 : Rat) + mkRat 1 256 = mkRat 257 256 := by rw [Rat.add_def]; decide
  have hs2 : (1 : Rat) + mkRat 3 256 = mkRat 259 256 := by rw [Rat.add_def]; decide
  have hs3 : (1 : Rat) + mkRat 1 64 = mkRat 65 64 := by rw [Rat.add_def]; decide
  have hd1 : mkRat 257 256 / mkRat 1 128 = mkRat 257 2 := by
    rw [Rat.div_def, Rat.inv_def, Rat.mul_def]; decide
  have hd2 : mkRat 259 256 / mkRat 1 128 = mkRat 259 2 := by
    rw [Rat.div_def, Rat.inv_def, Rat.mul_def]; decide
  constructor
  · rw [hs1]
    have heval := fl_rne_eval_unit_binade (p := 8) (x := mkRat 257 256) (u := mkRat 1 128) (q := 128)
      (by decide) (by decide) hu8 (by rw [hd1]; decide)
    rw [heval, Rat.mul_def]; decide
  · rw [hs2, hs3]
    have heval := fl_rne_eval_unit_binade (p := 8) (x := mkRat 259 256) (u := mkRat 1 128) (q := 130)
      (by decide) (by decide) hu8 (by rw [hd2]; decide)
    rw [heval, Rat.mul_def]; decide

end RatFloat

/-! ## 4. Abstract Submultiplicative Normed Algebra & `telescoping_leakage_bound` -/

/--
Abstract unital associative ring equipped with a submultiplicative operator norm `opNorm : A → K`.
Applies identically to `(Mat ℝ N N, ‖·‖_2)` (spectral norm) AND `(Mat K N N, ‖·‖_{∞→∞})`
(instantiated concretely below over any `OrderedField K`, including `Rat`).
-/
class SubmultNormedAlgebra (K A : Type) [OrderedField K] where
  zero : A
  one : A
  add : A → A → A
  neg : A → A
  mul : A → A → A
  add_assoc : ∀ a b c : A, add (add a b) c = add a (add b c)
  add_comm : ∀ a b : A, add a b = add b a
  zero_add : ∀ a : A, add zero a = a
  add_neg_cancel : ∀ a : A, add a (neg a) = zero
  mul_assoc : ∀ a b c : A, mul (mul a b) c = mul a (mul b c)
  one_mul : ∀ a : A, mul one a = a
  mul_one : ∀ a : A, mul a one = a
  mul_add : ∀ a b c : A, mul a (add b c) = add (mul a b) (mul a c)
  add_mul : ∀ a b c : A, mul (add a b) c = add (mul a c) (mul b c)
  opNorm : A → K
  opNorm_zero : opNorm zero = CommRing.zero
  opNorm_one_le : OrderedField.le (opNorm one) CommRing.one
  opNorm_nonneg : ∀ a : A, OrderedField.le CommRing.zero (opNorm a)
  opNorm_add_le : ∀ a b : A, OrderedField.le (opNorm (add a b)) (CommRing.add (opNorm a) (opNorm b))
  opNorm_mul_le : ∀ a b : A, OrderedField.le (opNorm (mul a b)) (CommRing.mul (opNorm a) (opNorm b))

section AbstractTelescoping
variable {K A : Type} [OrderedField K] [SubmultNormedAlgebra K A]

def algSub (a b : A) : A := SubmultNormedAlgebra.add (K := K) a (SubmultNormedAlgebra.neg (K := K) b)

def algPow (a : A) : Nat → A
  | 0 => SubmultNormedAlgebra.one (K := K)
  | k + 1 => SubmultNormedAlgebra.mul (K := K) a (algPow a k)

private theorem alg_add_zero (a : A) :
    SubmultNormedAlgebra.add (K := K) a (SubmultNormedAlgebra.zero (K := K)) = a := by
  rw [SubmultNormedAlgebra.add_comm (K := K), SubmultNormedAlgebra.zero_add (K := K)]

private theorem alg_neg_add_cancel (a : A) :
    SubmultNormedAlgebra.add (K := K) (SubmultNormedAlgebra.neg (K := K) a) a =
      SubmultNormedAlgebra.zero (K := K) := by
  rw [SubmultNormedAlgebra.add_comm (K := K), SubmultNormedAlgebra.add_neg_cancel (K := K)]

private theorem alg_add_left_cancel {a b c : A}
    (h : SubmultNormedAlgebra.add (K := K) a b = SubmultNormedAlgebra.add (K := K) a c) : b = c := by
  have h1 := congrArg (SubmultNormedAlgebra.add (K := K) (SubmultNormedAlgebra.neg (K := K) a)) h
  rw [← SubmultNormedAlgebra.add_assoc (K := K), ← SubmultNormedAlgebra.add_assoc (K := K),
      alg_neg_add_cancel (K := K), SubmultNormedAlgebra.zero_add (K := K),
      SubmultNormedAlgebra.zero_add (K := K)] at h1
  exact h1

private theorem alg_mul_zero (a : A) :
    SubmultNormedAlgebra.mul (K := K) a (SubmultNormedAlgebra.zero (K := K)) =
      SubmultNormedAlgebra.zero (K := K) := by
  have h : SubmultNormedAlgebra.add (K := K)
        (SubmultNormedAlgebra.mul (K := K) a (SubmultNormedAlgebra.zero (K := K)))
        (SubmultNormedAlgebra.mul (K := K) a (SubmultNormedAlgebra.zero (K := K))) =
      SubmultNormedAlgebra.add (K := K)
        (SubmultNormedAlgebra.mul (K := K) a (SubmultNormedAlgebra.zero (K := K)))
        (SubmultNormedAlgebra.zero (K := K)) := by
    rw [← SubmultNormedAlgebra.mul_add (K := K), SubmultNormedAlgebra.zero_add (K := K),
        alg_add_zero (K := K)]
  exact alg_add_left_cancel (K := K) h

private theorem alg_zero_mul (a : A) :
    SubmultNormedAlgebra.mul (K := K) (SubmultNormedAlgebra.zero (K := K)) a =
      SubmultNormedAlgebra.zero (K := K) := by
  have h : SubmultNormedAlgebra.add (K := K)
        (SubmultNormedAlgebra.mul (K := K) (SubmultNormedAlgebra.zero (K := K)) a)
        (SubmultNormedAlgebra.mul (K := K) (SubmultNormedAlgebra.zero (K := K)) a) =
      SubmultNormedAlgebra.add (K := K)
        (SubmultNormedAlgebra.mul (K := K) (SubmultNormedAlgebra.zero (K := K)) a)
        (SubmultNormedAlgebra.zero (K := K)) := by
    rw [← SubmultNormedAlgebra.add_mul (K := K), SubmultNormedAlgebra.zero_add (K := K),
        alg_add_zero (K := K)]
  exact alg_add_left_cancel (K := K) h

private theorem alg_neg_zero :
    SubmultNormedAlgebra.neg (K := K) (SubmultNormedAlgebra.zero (K := K) : A) =
      SubmultNormedAlgebra.zero (K := K) := by
  have h : SubmultNormedAlgebra.add (K := K) (SubmultNormedAlgebra.zero (K := K) : A)
        (SubmultNormedAlgebra.neg (K := K) (SubmultNormedAlgebra.zero (K := K) : A)) =
      SubmultNormedAlgebra.add (K := K) (SubmultNormedAlgebra.zero (K := K) : A)
        (SubmultNormedAlgebra.zero (K := K) : A) := by
    rw [SubmultNormedAlgebra.add_neg_cancel (K := K), SubmultNormedAlgebra.zero_add (K := K)]
  exact alg_add_left_cancel (K := K) h

private theorem alg_mul_neg (a b : A) :
    SubmultNormedAlgebra.mul (K := K) a (SubmultNormedAlgebra.neg (K := K) b) =
      SubmultNormedAlgebra.neg (K := K) (SubmultNormedAlgebra.mul (K := K) a b) := by
  have h : SubmultNormedAlgebra.add (K := K)
        (SubmultNormedAlgebra.mul (K := K) a b)
        (SubmultNormedAlgebra.mul (K := K) a (SubmultNormedAlgebra.neg (K := K) b)) =
      SubmultNormedAlgebra.add (K := K)
        (SubmultNormedAlgebra.mul (K := K) a b)
        (SubmultNormedAlgebra.neg (K := K) (SubmultNormedAlgebra.mul (K := K) a b)) := by
    rw [← SubmultNormedAlgebra.mul_add (K := K), SubmultNormedAlgebra.add_neg_cancel (K := K),
        alg_mul_zero (K := K), SubmultNormedAlgebra.add_neg_cancel (K := K)]
  exact alg_add_left_cancel (K := K) h

private theorem alg_neg_mul (a b : A) :
    SubmultNormedAlgebra.mul (K := K) (SubmultNormedAlgebra.neg (K := K) a) b =
      SubmultNormedAlgebra.neg (K := K) (SubmultNormedAlgebra.mul (K := K) a b) := by
  have h : SubmultNormedAlgebra.add (K := K)
        (SubmultNormedAlgebra.mul (K := K) a b)
        (SubmultNormedAlgebra.mul (K := K) (SubmultNormedAlgebra.neg (K := K) a) b) =
      SubmultNormedAlgebra.add (K := K)
        (SubmultNormedAlgebra.mul (K := K) a b)
        (SubmultNormedAlgebra.neg (K := K) (SubmultNormedAlgebra.mul (K := K) a b)) := by
    rw [← SubmultNormedAlgebra.add_mul (K := K), SubmultNormedAlgebra.add_neg_cancel (K := K),
        alg_zero_mul (K := K), SubmultNormedAlgebra.add_neg_cancel (K := K)]
  exact alg_add_left_cancel (K := K) h

private theorem alg_mul_sub (a b c : A) :
    SubmultNormedAlgebra.mul (K := K) a (algSub (K := K) b c) =
      algSub (K := K) (SubmultNormedAlgebra.mul (K := K) a b) (SubmultNormedAlgebra.mul (K := K) a c) := by
  unfold algSub
  rw [SubmultNormedAlgebra.mul_add (K := K), alg_mul_neg (K := K)]

private theorem alg_sub_mul (a b c : A) :
    SubmultNormedAlgebra.mul (K := K) (algSub (K := K) a b) c =
      algSub (K := K) (SubmultNormedAlgebra.mul (K := K) a c) (SubmultNormedAlgebra.mul (K := K) b c) := by
  unfold algSub
  rw [SubmultNormedAlgebra.add_mul (K := K), alg_neg_mul (K := K)]

theorem alg_opNorm_pow_le_one {a : A}
    (ha : OrderedField.le (SubmultNormedAlgebra.opNorm (K := K) a) CommRing.one) (k : Nat) :
    OrderedField.le (SubmultNormedAlgebra.opNorm (K := K) (algPow (K := K) a k)) CommRing.one := by
  induction k with
  | zero => exact SubmultNormedAlgebra.opNorm_one_le (K := K)
  | succ k ih =>
    simp only [algPow]
    have h1 := SubmultNormedAlgebra.opNorm_mul_le (K := K) a (algPow (K := K) a k)
    have h2 := mul_le_mul_of_nonneg_right ha
      (SubmultNormedAlgebra.opNorm_nonneg (K := K) (algPow (K := K) a k))
    rw [CommRing.one_mul] at h2
    exact OrderedField.le_trans h1 (OrderedField.le_trans h2 ih)

/--
**Abstract Telescoping Contraction Bound (`telescoping_diff_norm_le`).**
In ANY `SubmultNormedAlgebra K A`, if `‖S‖ ≤ 1`, `‖T‖ ≤ 1`, and `‖S - T‖ ≤ τ`, then
`‖S^L - T^L‖ ≤ L · τ` for all `L : Nat`.
-/
theorem telescoping_diff_norm_le (S T : A) {tau : K}
    (hS : OrderedField.le (SubmultNormedAlgebra.opNorm (K := K) S) CommRing.one)
    (hT : OrderedField.le (SubmultNormedAlgebra.opNorm (K := K) T) CommRing.one)
    (hDiff : OrderedField.le (SubmultNormedAlgebra.opNorm (K := K) (algSub (K := K) S T)) tau)
    (L : Nat) :
    OrderedField.le
      (SubmultNormedAlgebra.opNorm (K := K) (algSub (K := K) (algPow (K := K) S L) (algPow (K := K) T L)))
      (CommRing.mul (natCast L) tau) := by
  induction L with
  | zero =>
    simp only [algPow, natCast, zero_mul]
    have h0 : algSub (K := K) (SubmultNormedAlgebra.one (K := K) : A) (SubmultNormedAlgebra.one (K := K)) =
        SubmultNormedAlgebra.zero (K := K) := SubmultNormedAlgebra.add_neg_cancel (K := K) _
    rw [h0, SubmultNormedAlgebra.opNorm_zero (K := K)]
    exact OrderedField.le_refl CommRing.zero
  | succ L ih =>
    have hTele : algSub (K := K) (algPow (K := K) S (L + 1)) (algPow (K := K) T (L + 1)) =
        SubmultNormedAlgebra.add (K := K)
          (SubmultNormedAlgebra.mul (K := K) S (algSub (K := K) (algPow (K := K) S L) (algPow (K := K) T L)))
          (SubmultNormedAlgebra.mul (K := K) (algSub (K := K) S T) (algPow (K := K) T L)) := by
      rw [alg_mul_sub (K := K), alg_sub_mul (K := K)]
      simp only [algPow, algSub]
      rw [SubmultNormedAlgebra.add_assoc (K := K),
          ← SubmultNormedAlgebra.add_assoc (K := K)
            (SubmultNormedAlgebra.neg (K := K) (SubmultNormedAlgebra.mul (K := K) S (algPow (K := K) T L))),
          alg_neg_add_cancel (K := K), SubmultNormedAlgebra.zero_add (K := K)]
    rw [hTele]
    have h1 := SubmultNormedAlgebra.opNorm_add_le (K := K)
      (SubmultNormedAlgebra.mul (K := K) S (algSub (K := K) (algPow (K := K) S L) (algPow (K := K) T L)))
      (SubmultNormedAlgebra.mul (K := K) (algSub (K := K) S T) (algPow (K := K) T L))
    have hLeft : OrderedField.le
        (SubmultNormedAlgebra.opNorm (K := K)
          (SubmultNormedAlgebra.mul (K := K) S (algSub (K := K) (algPow (K := K) S L) (algPow (K := K) T L))))
        (CommRing.mul (natCast L) tau) := by
      have hm := SubmultNormedAlgebra.opNorm_mul_le (K := K) S
        (algSub (K := K) (algPow (K := K) S L) (algPow (K := K) T L))
      have hb := mul_le_mul_of_nonneg_right hS
        (SubmultNormedAlgebra.opNorm_nonneg (K := K) (algSub (K := K) (algPow (K := K) S L) (algPow (K := K) T L)))
      rw [CommRing.one_mul] at hb
      exact OrderedField.le_trans hm (OrderedField.le_trans hb ih)
    have hRight : OrderedField.le
        (SubmultNormedAlgebra.opNorm (K := K)
          (SubmultNormedAlgebra.mul (K := K) (algSub (K := K) S T) (algPow (K := K) T L))) tau := by
      have hm := SubmultNormedAlgebra.opNorm_mul_le (K := K) (algSub (K := K) S T) (algPow (K := K) T L)
      have hPow := alg_opNorm_pow_le_one (K := K) hT L
      have hb1 := OrderedField.mul_le_mul_of_nonneg_left hPow
        (SubmultNormedAlgebra.opNorm_nonneg (K := K) (algSub (K := K) S T))
      rw [mul_one] at hb1
      exact OrderedField.le_trans hm (OrderedField.le_trans hb1 hDiff)
    have hSum := add_le_add hLeft hRight
    have hCast : CommRing.add (CommRing.mul (natCast L) tau) tau = CommRing.mul (natCast (L + 1)) tau := by
      simp only [natCast]; rw [add_mul, CommRing.one_mul]
    rw [hCast] at hSum
    exact OrderedField.le_trans h1 hSum

/--
**Abstract Cross-Slot Telescoping Leakage Bound (`telescoping_leakage_bound`).**
Applies to ANY submultiplicative operator norm (including spectral `‖·‖_2` AND induced `‖·‖_{∞→∞}`):
for contractions `S, T` (`‖S‖ ≤ 1`, `‖T‖ ≤ 1`) with `‖S - T‖ ≤ τ`, contractive projections
`P_A, P_B` (`‖P_A‖ ≤ 1`, `‖P_B‖ ≤ 1`), and `P_B T^L P_A = 0`:
  1. `‖P_B S^L P_A‖ ≤ ‖S^L - T^L‖`;
  2. `‖P_B S^L P_A‖ ≤ L · τ`;
  3. `L · τ ≤ δ → ‖P_B S^L P_A‖ ≤ δ`.
-/
theorem telescoping_leakage_bound (S T PA PB : A) {tau delta : K} (L : Nat)
    (hS : OrderedField.le (SubmultNormedAlgebra.opNorm (K := K) S) CommRing.one)
    (hT : OrderedField.le (SubmultNormedAlgebra.opNorm (K := K) T) CommRing.one)
    (hPA : OrderedField.le (SubmultNormedAlgebra.opNorm (K := K) PA) CommRing.one)
    (hPB : OrderedField.le (SubmultNormedAlgebra.opNorm (K := K) PB) CommRing.one)
    (hDiff : OrderedField.le (SubmultNormedAlgebra.opNorm (K := K) (algSub (K := K) S T)) tau)
    (hT_isol : SubmultNormedAlgebra.mul (K := K) PB (SubmultNormedAlgebra.mul (K := K) (algPow (K := K) T L) PA) =
        SubmultNormedAlgebra.zero (K := K)) :
    OrderedField.le
      (SubmultNormedAlgebra.opNorm (K := K) (SubmultNormedAlgebra.mul (K := K) PB (SubmultNormedAlgebra.mul (K := K) (algPow (K := K) S L) PA)))
      (SubmultNormedAlgebra.opNorm (K := K) (algSub (K := K) (algPow (K := K) S L) (algPow (K := K) T L)))
    ∧
    OrderedField.le
      (SubmultNormedAlgebra.opNorm (K := K) (SubmultNormedAlgebra.mul (K := K) PB (SubmultNormedAlgebra.mul (K := K) (algPow (K := K) S L) PA)))
      (CommRing.mul (natCast L) tau)
    ∧
    (OrderedField.le (CommRing.mul (natCast L) tau) delta →
      OrderedField.le
        (SubmultNormedAlgebra.opNorm (K := K) (SubmultNormedAlgebra.mul (K := K) PB (SubmultNormedAlgebra.mul (K := K) (algPow (K := K) S L) PA)))
        delta) := by
  have hEq : SubmultNormedAlgebra.mul (K := K) PB (SubmultNormedAlgebra.mul (K := K) (algPow (K := K) S L) PA) =
      SubmultNormedAlgebra.mul (K := K) PB
        (SubmultNormedAlgebra.mul (K := K) (algSub (K := K) (algPow (K := K) S L) (algPow (K := K) T L)) PA) := by
    rw [alg_sub_mul (K := K), alg_mul_sub (K := K), hT_isol]
    unfold algSub
    rw [alg_neg_zero (K := K), alg_add_zero (K := K)]
  have hProjBound : OrderedField.le
      (SubmultNormedAlgebra.opNorm (K := K) (SubmultNormedAlgebra.mul (K := K) PB (SubmultNormedAlgebra.mul (K := K) (algPow (K := K) S L) PA)))
      (SubmultNormedAlgebra.opNorm (K := K) (algSub (K := K) (algPow (K := K) S L) (algPow (K := K) T L))) := by
    rw [hEq]
    have h1 := SubmultNormedAlgebra.opNorm_mul_le (K := K) PB
      (SubmultNormedAlgebra.mul (K := K) (algSub (K := K) (algPow (K := K) S L) (algPow (K := K) T L)) PA)
    have h2 := mul_le_mul_of_nonneg_right hPB
      (SubmultNormedAlgebra.opNorm_nonneg (K := K)
        (SubmultNormedAlgebra.mul (K := K) (algSub (K := K) (algPow (K := K) S L) (algPow (K := K) T L)) PA))
    rw [CommRing.one_mul] at h2
    have h3 := SubmultNormedAlgebra.opNorm_mul_le (K := K)
      (algSub (K := K) (algPow (K := K) S L) (algPow (K := K) T L)) PA
    have h4 := OrderedField.mul_le_mul_of_nonneg_left hPA
      (SubmultNormedAlgebra.opNorm_nonneg (K := K) (algSub (K := K) (algPow (K := K) S L) (algPow (K := K) T L)))
    rw [mul_one] at h4
    exact OrderedField.le_trans h1 (OrderedField.le_trans h2 (OrderedField.le_trans h3 h4))
  have hTele := telescoping_diff_norm_le (K := K) S T hS hT hDiff L
  have hLeak := OrderedField.le_trans hProjBound hTele
  exact ⟨hProjBound, hLeak, fun hCert => OrderedField.le_trans hLeak hCert⟩

end AbstractTelescoping

/-! ### Concrete Explicit `‖·‖_{∞→∞}` Instance on `Mat K N N` (Instantiated for `Rat`) -/

section MatrixInstance
variable {K : Type} [OrderedField K]

def matZero {m n : Nat} : Mat K m n := fun _ _ => CommRing.zero
def matId {n : Nat} : Mat K n n := fun i j => if i = j then CommRing.one else CommRing.zero
def matAdd {m n : Nat} (A B : Mat K m n) : Mat K m n := fun i j => CommRing.add (A i j) (B i j)
def matNeg {m n : Nat} (A : Mat K m n) : Mat K m n := fun i j => CommRing.neg (A i j)
def matMul {m n p : Nat} (A : Mat K m n) (B : Mat K n p) : Mat K m p :=
  fun i k => finSum (fun j => CommRing.mul (A i j) (B j k))

/-- Exact induced matrix operator norm `‖M‖_{∞→∞} = max_i ∑_j |M_{ij}|`. -/
def matOpNorm {m n : Nat} (M : Mat K m n) : K :=
  finMaxNonneg (fun i => finSum (fun j => absK (M i j)))

/-- Coordinate projection matrix `P_S` onto predicate `mask : Fin N → Bool`. -/
def projMat {N : Nat} (mask : Fin N → Bool) : Mat K N N :=
  fun i j => if i = j ∧ mask i = true then CommRing.one else CommRing.zero

theorem matOpNorm_nonneg {m n : Nat} (M : Mat K m n) :
    OrderedField.le CommRing.zero (matOpNorm M) :=
  finMaxNonneg_nonneg _ (fun i => finSum_nonneg (fun j => absK_nonneg (M i j)))

theorem rowSum_le_matOpNorm {m n : Nat} (M : Mat K m n) (i : Fin m) :
    OrderedField.le (finSum (fun j => absK (M i j))) (matOpNorm M) :=
  le_finMaxNonneg (K := K) (fun r => finSum (fun j => absK (M r j))) i

theorem matOpNorm_zero {m n : Nat} : matOpNorm (matZero : Mat K m n) = CommRing.zero := by
  apply OrderedField.le_antisymm
  · apply finMaxNonneg_le_of_forall (OrderedField.le_refl CommRing.zero)
    intro i
    have h : (fun j : Fin n => absK (matZero i j : K)) = (fun _ => CommRing.zero) := by
      funext j; exact absK_of_nonneg (OrderedField.le_refl CommRing.zero)
    rw [h, finSum_zero]
    exact OrderedField.le_refl CommRing.zero
  · exact matOpNorm_nonneg matZero

theorem matOpNorm_id_le_one {n : Nat} : OrderedField.le (matOpNorm (matId : Mat K n n)) CommRing.one := by
  apply finMaxNonneg_le_of_forall zero_le_one
  intro i
  have h : (fun j : Fin n => absK (matId i j : K)) =
      (fun j : Fin n => if j = i then CommRing.one else CommRing.zero) := by
    funext j
    simp only [matId]
    by_cases hj : j = i
    · subst hj; rw [ite_pos rfl, absK_of_nonneg zero_le_one]
    · have hne : i ≠ j := fun h => hj h.symm
      rw [ite_neg hne, ite_neg hj, absK_of_nonneg (OrderedField.le_refl CommRing.zero)]
  rw [h, finSum_single]
  exact OrderedField.le_refl CommRing.one

theorem matOpNorm_add_le {m n : Nat} (A B : Mat K m n) :
    OrderedField.le (matOpNorm (matAdd A B)) (CommRing.add (matOpNorm A) (matOpNorm B)) := by
  apply finMaxNonneg_le_of_forall
    (by have h := add_le_add (matOpNorm_nonneg A) (matOpNorm_nonneg B); rw [CommRing.zero_add] at h; exact h)
  intro i
  have h1 : OrderedField.le (finSum (fun j => absK (CommRing.add (A i j) (B i j))))
      (finSum (fun j => CommRing.add (absK (A i j)) (absK (B i j)))) :=
    finSum_le_finSum (fun j => absK_add_le (A i j) (B i j))
  rw [finSum_add] at h1
  exact OrderedField.le_trans h1 (add_le_add (rowSum_le_matOpNorm A i) (rowSum_le_matOpNorm B i))

theorem matOpNorm_mul_le {m n p : Nat} (A : Mat K m n) (B : Mat K n p) :
    OrderedField.le (matOpNorm (matMul A B)) (CommRing.mul (matOpNorm A) (matOpNorm B)) := by
  apply finMaxNonneg_le_of_forall (mul_nonneg (matOpNorm_nonneg A) (matOpNorm_nonneg B))
  intro i
  have h1 : OrderedField.le (finSum (fun k => absK (finSum (fun j => CommRing.mul (A i j) (B j k)))))
      (finSum (fun k => finSum (fun j => CommRing.mul (absK (A i j)) (absK (B j k))))) := by
    apply finSum_le_finSum; intro k
    have htri := absK_finSum_le (fun j => CommRing.mul (A i j) (B j k))
    have heq : (fun j => absK (CommRing.mul (A i j) (B j k))) =
        (fun j => CommRing.mul (absK (A i j)) (absK (B j k))) := by
      funext j; exact absK_mul (A i j) (B j k)
    rw [← heq]; exact htri
  rw [finSum_swap] at h1
  have h2 : OrderedField.le
      (finSum (fun j => finSum (fun k => CommRing.mul (absK (A i j)) (absK (B j k)))))
      (finSum (fun j => CommRing.mul (absK (A i j)) (matOpNorm B))) := by
    apply finSum_le_finSum; intro j
    rw [finSum_smul]
    exact OrderedField.mul_le_mul_of_nonneg_left (rowSum_le_matOpNorm B j) (absK_nonneg (A i j))
  rw [finSum_mul_right] at h2
  have h3 := mul_le_mul_of_nonneg_right (rowSum_le_matOpNorm A i) (matOpNorm_nonneg B)
  exact OrderedField.le_trans h1 (OrderedField.le_trans h2 h3)

theorem matOpNorm_projMat_le_one {N : Nat} (mask : Fin N → Bool) :
    OrderedField.le (matOpNorm (projMat (K := K) mask)) CommRing.one := by
  apply finMaxNonneg_le_of_forall zero_le_one
  intro i
  cases hm : mask i with
  | false =>
    have h : (fun j : Fin N => absK (projMat (K := K) mask i j)) = (fun _ => CommRing.zero) := by
      funext j; simp only [projMat, hm]
      rw [ite_neg (by intro ⟨_, h⟩; cases h), absK_of_nonneg (OrderedField.le_refl CommRing.zero)]
    rw [h, finSum_zero]
    exact zero_le_one
  | true =>
    have h : (fun j : Fin N => absK (projMat (K := K) mask i j)) =
        (fun j : Fin N => if j = i then CommRing.one else CommRing.zero) := by
      funext j; simp only [projMat, hm]
      by_cases hj : j = i
      · subst hj; rw [ite_pos ⟨rfl, trivial⟩, ite_pos rfl, absK_of_nonneg zero_le_one]
      · have hne : ¬ (i = j ∧ True) := fun ⟨h, _⟩ => hj h.symm
        rw [ite_neg hne, ite_neg hj, absK_of_nonneg (OrderedField.le_refl CommRing.zero)]
    rw [h, finSum_single]
    exact OrderedField.le_refl CommRing.one

private theorem matMul_assoc_inst {m n p q : Nat} (A : Mat K m n) (B : Mat K n p) (C : Mat K p q) :
    matMul (matMul A B) C = matMul A (matMul B C) := by
  funext i l; simp only [matMul]
  have h1 : finSum (fun k => CommRing.mul (finSum (fun j => CommRing.mul (A i j) (B j k))) (C k l)) =
      finSum (fun k => finSum (fun j => CommRing.mul (CommRing.mul (A i j) (B j k)) (C k l))) := by
    apply finSum_congr; intro k; rw [← finSum_mul_right]
  have h2 : finSum (fun j => CommRing.mul (A i j) (finSum (fun k => CommRing.mul (B j k) (C k l)))) =
      finSum (fun j => finSum (fun k => CommRing.mul (A i j) (CommRing.mul (B j k) (C k l)))) := by
    apply finSum_congr; intro j; rw [← finSum_smul]
  rw [h1, h2, finSum_swap]
  apply finSum_congr; intro j; apply finSum_congr; intro k
  exact CommRing.mul_assoc (A i j) (B j k) (C k l)

private theorem matId_mul_inst {m n : Nat} (A : Mat K m n) : matMul matId A = A := by
  funext i j; simp only [matMul, matId]
  have h : (fun k : Fin m => CommRing.mul (if i = k then CommRing.one else CommRing.zero) (A k j)) =
      (fun k : Fin m => if k = i then A i j else CommRing.zero) := by
    funext k
    by_cases hk : k = i
    · subst hk; rw [ite_pos rfl, ite_pos rfl, CommRing.one_mul]
    · rw [ite_neg (fun h => hk h.symm), ite_neg hk, zero_mul]
  rw [h, finSum_single]

private theorem matMul_id_inst {m n : Nat} (A : Mat K m n) : matMul A matId = A := by
  funext i j; simp only [matMul, matId]
  have h : (fun k : Fin n => CommRing.mul (A i k) (if k = j then CommRing.one else CommRing.zero)) =
      (fun k : Fin n => if k = j then A i j else CommRing.zero) := by
    funext k
    by_cases hk : k = j
    · subst hk; rw [ite_pos rfl, ite_pos rfl, mul_one]
    · rw [ite_neg hk, ite_neg hk, mul_zero]
  rw [h, finSum_single]

/-- Explicit `SubmultNormedAlgebra` instance for `(Mat K N N, ‖·‖_{∞→∞})`. -/
instance {N : Nat} : SubmultNormedAlgebra K (Mat K N N) where
  zero := matZero
  one := matId
  add := matAdd
  neg := matNeg
  mul := matMul
  add_assoc := fun A B C => by funext i j; exact CommRing.add_assoc (A i j) (B i j) (C i j)
  add_comm := fun A B => by funext i j; exact CommRing.add_comm (A i j) (B i j)
  zero_add := fun A => by funext i j; exact CommRing.zero_add (A i j)
  add_neg_cancel := fun A => by funext i j; exact CommRing.add_neg_cancel (A i j)
  mul_assoc := matMul_assoc_inst
  one_mul := matId_mul_inst
  mul_one := matMul_id_inst
  mul_add := fun A B C => by
    funext i k; simp only [matMul, matAdd]
    have h : (fun j => CommRing.mul (A i j) (CommRing.add (B j k) (C j k))) =
        (fun j => CommRing.add (CommRing.mul (A i j) (B j k)) (CommRing.mul (A i j) (C j k))) := by
      funext j; exact CommRing.mul_add _ _ _
    rw [h, finSum_add]
  add_mul := fun A B C => by
    funext i k; simp only [matMul, matAdd]
    have h : (fun j => CommRing.mul (CommRing.add (A i j) (B i j)) (C j k)) =
        (fun j => CommRing.add (CommRing.mul (A i j) (C j k)) (CommRing.mul (B i j) (C j k))) := by
      funext j; exact add_mul _ _ _
    rw [h, finSum_add]
  opNorm := matOpNorm
  opNorm_zero := matOpNorm_zero
  opNorm_one_le := matOpNorm_id_le_one
  opNorm_nonneg := matOpNorm_nonneg
  opNorm_add_le := matOpNorm_add_le
  opNorm_mul_le := matOpNorm_mul_le

end MatrixInstance

/-- Concrete `Rat` instantiation of `telescoping_leakage_bound` under induced `‖·‖_{∞→∞}`. -/
theorem telescoping_leakage_bound_inf_rat {N : Nat} (S T : Mat Rat N N)
    (maskA maskB : Fin N → Bool) {tau delta : Rat} (L : Nat)
    (hS : matOpNorm S ≤ (1 : Rat))
    (hT : matOpNorm T ≤ (1 : Rat))
    (hDiff : matOpNorm (algSub (K := Rat) S T) ≤ tau)
    (hT_isol : matMul (projMat (K := Rat) maskB) (matMul (algPow (K := Rat) T L) (projMat (K := Rat) maskA)) = matZero) :
    let PA := projMat (K := Rat) maskA
    let PB := projMat (K := Rat) maskB
    matOpNorm (matMul PB (matMul (algPow (K := Rat) S L) PA)) ≤
      matOpNorm (algSub (K := Rat) (algPow (K := Rat) S L) (algPow (K := Rat) T L))
    ∧
    matOpNorm (matMul PB (matMul (algPow (K := Rat) S L) PA)) ≤ (natCast L : Rat) * tau
    ∧
    ((natCast L : Rat) * tau ≤ delta →
      matOpNorm (matMul PB (matMul (algPow (K := Rat) S L) PA)) ≤ delta) :=
  telescoping_leakage_bound (K := Rat) (A := Mat Rat N N)
    S T (projMat (K := Rat) maskA) (projMat (K := Rat) maskB) L
    hS hT (matOpNorm_projMat_le_one (K := Rat) maskA) (matOpNorm_projMat_le_one (K := Rat) maskB)
    hDiff hT_isol

/-! ## 5. Abstract Normed Space & Heterogeneous Nonlinear Lipschitz Composition Theorem -/

/--
Abstract normed space `(V, ‖·‖)` over any `OrderedField K`.
Applies identically to Euclidean/Hilbert `‖·‖_2` AND `ℓ_∞` (`Vec K n` instantiated explicitly below).
-/
class NormedSpace (K V : Type) [OrderedField K] where
  zero : V
  add : V → V → V
  neg : V → V
  add_assoc : ∀ u v w : V, add (add u v) w = add u (add v w)
  add_comm : ∀ u v : V, add u v = add v u
  zero_add : ∀ u : V, add zero u = u
  add_neg_cancel : ∀ u : V, add u (neg u) = zero
  norm : V → K
  norm_zero : norm zero = CommRing.zero
  norm_nonneg : ∀ u : V, OrderedField.le CommRing.zero (norm u)
  norm_add_le : ∀ u v : V, OrderedField.le (norm (add u v)) (CommRing.add (norm u) (norm v))

section VecNormInstance
variable {K : Type} [OrderedField K]

def vecZero {n : Nat} : Vec K n := fun _ => CommRing.zero
def vecAdd {n : Nat} (u v : Vec K n) : Vec K n := fun i => CommRing.add (u i) (v i)
def vecNeg {n : Nat} (u : Vec K n) : Vec K n := fun i => CommRing.neg (u i)

/-- Exact `ℓ_∞` vector norm `‖v‖_∞ = max_i |v_i|`. -/
def vecMaxNorm {n : Nat} (v : Vec K n) : K :=
  finMaxNonneg (fun i => absK (v i))

theorem vecMaxNorm_zero {n : Nat} : vecMaxNorm (vecZero : Vec K n) = CommRing.zero := by
  apply OrderedField.le_antisymm
  · apply finMaxNonneg_le_of_forall (OrderedField.le_refl CommRing.zero)
    intro i
    simp only [vecZero]
    rw [absK_of_nonneg (OrderedField.le_refl CommRing.zero)]
    exact OrderedField.le_refl CommRing.zero
  · exact finMaxNonneg_nonneg _ (fun i => absK_nonneg _)

theorem vecMaxNorm_add_le {n : Nat} (u v : Vec K n) :
    OrderedField.le (vecMaxNorm (vecAdd u v)) (CommRing.add (vecMaxNorm u) (vecMaxNorm v)) := by
  apply finMaxNonneg_le_of_forall
    (by have h := add_le_add (finMaxNonneg_nonneg _ (fun i => absK_nonneg (u i)))
                             (finMaxNonneg_nonneg _ (fun i => absK_nonneg (v i)))
        rw [CommRing.zero_add] at h; exact h)
  intro i
  exact OrderedField.le_trans (absK_add_le (u i) (v i))
    (add_le_add (le_finMaxNonneg (K := K) (fun j => absK (u j)) i)
                (le_finMaxNonneg (K := K) (fun j => absK (v j)) i))

/-- Explicit concrete `NormedSpace` instance `(Vec K n, ‖·‖_∞)` (instantiated for `Rat`). -/
instance {n : Nat} : NormedSpace K (Vec K n) where
  zero := vecZero
  add := vecAdd
  neg := vecNeg
  add_assoc := fun u v w => by funext i; exact CommRing.add_assoc (u i) (v i) (w i)
  add_comm := fun u v => by funext i; exact CommRing.add_comm (u i) (v i)
  zero_add := fun u => by funext i; exact CommRing.zero_add (u i)
  add_neg_cancel := fun u => by funext i; exact CommRing.add_neg_cancel (u i)
  norm := vecMaxNorm
  norm_zero := vecMaxNorm_zero
  norm_nonneg := fun u => finMaxNonneg_nonneg _ (fun i => absK_nonneg (u i))
  norm_add_le := vecMaxNorm_add_le

end VecNormInstance

section NonlinearComposition
variable {K V : Type} [OrderedField K] [NormedSpace K V]

def vsub (u v : V) : V := NormedSpace.add (K := K) u (NormedSpace.neg (K := K) v)

private theorem vsub_self (u : V) : vsub (K := K) u u = NormedSpace.zero (K := K) :=
  NormedSpace.add_neg_cancel (K := K) u

private theorem vsub_triangle_id (u v w : V) :
    vsub (K := K) u w = NormedSpace.add (K := K) (vsub (K := K) u v) (vsub (K := K) v w) := by
  unfold vsub
  rw [NormedSpace.add_assoc (K := K),
      ← NormedSpace.add_assoc (K := K) (NormedSpace.neg (K := K) v) v,
      NormedSpace.add_comm (K := K) (NormedSpace.neg (K := K) v) v,
      NormedSpace.add_neg_cancel (K := K), NormedSpace.zero_add (K := K)]

/-- Forward trajectory of heterogeneous layers `H_0, H_1, ...`: `h_0 = x`, `h_{l+1} = H_l(h_l)`. -/
def traj (H : Nat → V → V) (x : V) : Nat → V
  | 0 => x
  | l + 1 => H l (traj H x l)

/-- Tail product `∏_{j = start}^{L - 1} K_lip(j)` (equals `1` when `L ≤ start`). -/
def rangeProd (K_lip : Nat → K) (start : Nat) : Nat → K
  | 0 => CommRing.one
  | L + 1 =>
    if start ≤ L then CommRing.mul (K_lip L) (rangeProd K_lip start L) else CommRing.one

/-- Tail Lipschitz amplification product `∏_{j = l + 1}^{L - 1} K_lip(j)` after layer `l`. -/
def tailProd (K_lip : Nat → K) (l L : Nat) : K :=
  rangeProd K_lip (l + 1) L

theorem tailProd_self (K_lip : Nat → K) (L : Nat) :
    tailProd K_lip L (L + 1) = CommRing.one := by
  unfold tailProd rangeProd
  have hnot : ¬ (L + 1 ≤ L) := by omega
  rw [ite_neg hnot]

theorem tailProd_succ_lt (K_lip : Nat → K) {l L : Nat} (hl : l < L) :
    tailProd K_lip l (L + 1) = CommRing.mul (K_lip L) (tailProd K_lip l L) := by
  unfold tailProd
  have hle : l + 1 ≤ L := hl
  change (if l + 1 ≤ L then CommRing.mul (K_lip L) (rangeProd K_lip (l + 1) L) else CommRing.one) =
    CommRing.mul (K_lip L) (rangeProd K_lip (l + 1) L)
  rw [ite_pos hle]

theorem tailProd_nonneg {K_lip : Nat → K} {L : Nat}
    (hK : ∀ l, l < L → OrderedField.le CommRing.zero (K_lip l)) (l : Nat) :
    OrderedField.le CommRing.zero (tailProd K_lip l L) := by
  unfold tailProd
  induction L with
  | zero => exact zero_le_one
  | succ L ih =>
    unfold rangeProd
    by_cases hle : l + 1 ≤ L
    · rw [ite_pos hle]
      exact mul_nonneg (hK L (Nat.lt_succ_self L)) (ih (fun j hj => hK j (Nat.lt_succ_of_lt hj)))
    · rw [ite_neg hle]; exact zero_le_one

theorem tailProd_ones (l L : Nat) :
    tailProd (fun _ => (CommRing.one : K)) l L = CommRing.one := by
  unfold tailProd
  induction L with
  | zero => rfl
  | succ L ih =>
    unfold rangeProd
    by_cases hle : l + 1 ≤ L
    · rw [ite_pos hle, CommRing.one_mul, ih]
    · rw [ite_neg hle]

theorem tailProd_le_one {K_lip : Nat → K} {L : Nat}
    (hK_nn : ∀ l, l < L → OrderedField.le CommRing.zero (K_lip l))
    (hK_le : ∀ l, l < L → OrderedField.le (K_lip l) CommRing.one) (l : Nat) :
    OrderedField.le (tailProd K_lip l L) CommRing.one := by
  unfold tailProd
  induction L with
  | zero => exact OrderedField.le_refl CommRing.one
  | succ L ih =>
    unfold rangeProd
    by_cases hle : l + 1 ≤ L
    · rw [ite_pos hle]
      have h1 := mul_le_mul_of_nonneg_right (hK_le L (Nat.lt_succ_self L))
        (tailProd_nonneg (fun j hj => hK_nn j (Nat.lt_succ_of_lt hj)) l)
      rw [CommRing.one_mul] at h1
      exact OrderedField.le_trans h1 (ih (fun j hj => hK_nn j (Nat.lt_succ_of_lt hj))
                                        (fun j hj => hK_le j (Nat.lt_succ_of_lt hj)))
    · rw [ite_neg hle]; exact OrderedField.le_refl CommRing.one

/--
Exact heterogeneous nonlinear horizon error budget:
`∑_{l = 0}^{L - 1} (∏_{j = l + 1}^{L - 1} K_j) · τ_l · ‖h_l‖`
(using 0-based indexing `l = 0, ..., L - 1`, corresponding 1-to-1 with `l = 1, ..., L` and `h_{l-1}`).
-/
def hetCompBound (K_lip tau : Nat → K) (G : Nat → V → V) (x : V) (L : Nat) : K :=
  finSum (fun l : Fin L =>
    CommRing.mul (tailProd K_lip l.val L)
      (CommRing.mul (tau l.val) (NormedSpace.norm (K := K) (traj G x l.val))))

theorem hetCompBound_zero (K_lip tau : Nat → K) (G : Nat → V → V) (x : V) :
    hetCompBound (K := K) K_lip tau G x 0 = CommRing.zero := rfl

theorem hetCompBound_succ (K_lip tau : Nat → K) (G : Nat → V → V) (x : V) (L : Nat) :
    hetCompBound (K := K) K_lip tau G x (L + 1) =
      CommRing.add
        (CommRing.mul (K_lip L) (hetCompBound (K := K) K_lip tau G x L))
        (CommRing.mul (tau L) (NormedSpace.norm (K := K) (traj G x L))) := by
  unfold hetCompBound
  simp only [finSum]
  have hlast : tailProd K_lip (Fin.last L).val (L + 1) = CommRing.one := tailProd_self K_lip L
  rw [hlast, CommRing.one_mul]
  have hpref : (fun i : Fin L =>
      CommRing.mul (tailProd K_lip i.castSucc.val (L + 1))
        (CommRing.mul (tau i.castSucc.val) (NormedSpace.norm (K := K) (traj G x i.castSucc.val)))) =
      (fun i : Fin L =>
      CommRing.mul (K_lip L)
        (CommRing.mul (tailProd K_lip i.val L)
          (CommRing.mul (tau i.val) (NormedSpace.norm (K := K) (traj G x i.val))))) := by
    funext i
    have htp : tailProd K_lip i.castSucc.val (L + 1) = CommRing.mul (K_lip L) (tailProd K_lip i.val L) :=
      tailProd_succ_lt K_lip i.isLt
    rw [htp, CommRing.mul_assoc]
    rfl
  rw [hpref, finSum_smul]
  rfl

/--
**Heterogeneous Nonlinear Lipschitz Composition Theorem (`heterogeneous_nonlinear_composition_bound`).**
For arbitrary heterogeneous layers `F_l, G_l : V → V` on ANY `NormedSpace K V` with:
  - layerwise Lipschitz constants `K_l ≥ 0`: `‖F_l(u) - F_l(v)‖ ≤ K_l · ‖u - v‖`,
  - single-step coupling bounds `‖F_l(u) - G_l(u)‖ ≤ τ_l · ‖u‖`,
  - uncoupled trajectory `h_0 = x`, `h_{l+1} = G_l(h_l)`:
`‖(F_{L-1} ∘ ⋯ ∘ F_0)(x) - (G_{L-1} ∘ ⋯ ∘ G_0)(x)‖ ≤ ∑_{l=0}^{L-1} (∏_{j=l+1}^{L-1} K_j) · τ_l · ‖h_l‖`.
-/
theorem heterogeneous_nonlinear_composition_bound
    (L : Nat) (F G : Nat → V → V) (K_lip tau : Nat → K) (x : V)
    (hK_nn : ∀ l, l < L → OrderedField.le CommRing.zero (K_lip l))
    (hLip : ∀ l, l < L → ∀ u v : V,
      OrderedField.le (NormedSpace.norm (K := K) (vsub (K := K) (F l u) (F l v)))
        (CommRing.mul (K_lip l) (NormedSpace.norm (K := K) (vsub (K := K) u v))))
    (hStep : ∀ l, l < L → ∀ u : V,
      OrderedField.le (NormedSpace.norm (K := K) (vsub (K := K) (F l u) (G l u)))
        (CommRing.mul (tau l) (NormedSpace.norm (K := K) u))) :
    OrderedField.le
      (NormedSpace.norm (K := K) (vsub (K := K) (traj F x L) (traj G x L)))
      (hetCompBound (K := K) K_lip tau G x L) := by
  induction L with
  | zero =>
    simp only [traj, hetCompBound_zero]
    rw [vsub_self (K := K), NormedSpace.norm_zero (K := K)]
    exact OrderedField.le_refl CommRing.zero
  | succ L ih =>
    simp only [traj]
    rw [vsub_triangle_id (K := K) (F L (traj F x L)) (F L (traj G x L)) (G L (traj G x L))]
    have htri := NormedSpace.norm_add_le (K := K)
      (vsub (K := K) (F L (traj F x L)) (F L (traj G x L)))
      (vsub (K := K) (F L (traj G x L)) (G L (traj G x L)))
    have hL_lt : L < L + 1 := Nat.lt_succ_self L
    have h1 := hLip L hL_lt (traj F x L) (traj G x L)
    have h2 := hStep L hL_lt (traj G x L)
    have ih' := ih
      (fun l hl => hK_nn l (Nat.lt_succ_of_lt hl))
      (fun l hl => hLip l (Nat.lt_succ_of_lt hl))
      (fun l hl => hStep l (Nat.lt_succ_of_lt hl))
    have h1' := OrderedField.le_trans h1 (OrderedField.mul_le_mul_of_nonneg_left ih' (hK_nn L hL_lt))
    have hsum := add_le_add h1' h2
    rw [← hetCompBound_succ (K := K)] at hsum
    exact OrderedField.le_trans htri hsum

/--
**Corollary 1 (`reduces_to_linear_contraction_L_tau`).**
Setting `K_j = 1`, `τ_l = τ` (`τ ≥ 0`), and `‖h_l‖ ≤ 1` for all `l < L` recovers the exact
contractive horizon bound `L · τ` (and `hetCompBound` collapses identically to `L · τ` when `‖h_l‖ = 1`).
-/
theorem reduces_to_linear_contraction_L_tau
    (L : Nat) (F G : Nat → V → V) {tau0 : K} (htau0 : OrderedField.le CommRing.zero tau0) (x : V)
    (hLip : ∀ l, l < L → ∀ u v : V,
      OrderedField.le (NormedSpace.norm (K := K) (vsub (K := K) (F l u) (F l v)))
        (NormedSpace.norm (K := K) (vsub (K := K) u v)))
    (hStep : ∀ l, l < L → ∀ u : V,
      OrderedField.le (NormedSpace.norm (K := K) (vsub (K := K) (F l u) (G l u)))
        (CommRing.mul tau0 (NormedSpace.norm (K := K) u)))
    (hTraj : ∀ l, l < L → OrderedField.le (NormedSpace.norm (K := K) (traj G x l)) CommRing.one) :
    OrderedField.le
      (NormedSpace.norm (K := K) (vsub (K := K) (traj F x L) (traj G x L)))
      (CommRing.mul (natCast L) tau0) := by
  have hMain := heterogeneous_nonlinear_composition_bound (K := K)
    L F G (fun _ => CommRing.one) (fun _ => tau0) x
    (fun _ _ => zero_le_one)
    (fun l hl u v => by rw [CommRing.one_mul]; exact hLip l hl u v)
    hStep
  have hBound : OrderedField.le
      (hetCompBound (K := K) (fun _ => CommRing.one) (fun _ => tau0) G x L)
      (CommRing.mul (natCast L) tau0) := by
    unfold hetCompBound
    have hterm : OrderedField.le
        (finSum (fun l : Fin L =>
          CommRing.mul (tailProd (fun _ => (CommRing.one : K)) l.val L)
            (CommRing.mul tau0 (NormedSpace.norm (K := K) (traj G x l.val)))))
        (finSum (fun _ : Fin L => tau0)) := by
      apply finSum_le_finSum
      intro l
      rw [tailProd_ones, CommRing.one_mul]
      have h1 := OrderedField.mul_le_mul_of_nonneg_left (hTraj l.val l.isLt) htau0
      rw [mul_one] at h1
      exact h1
    rw [finSum_const] at hterm
    exact hterm
  exact OrderedField.le_trans hMain hBound

/--
**Corollary 2 (`scale_invariant_tau_budget`).**
Normalizing per-layer coupling by activation amplitude `τ̃_l := τ_l · ‖h_l‖` (matching the
empirical `‖v‖_∞` normalization):
  1. If `∀ l < L, τ_l · ‖h_l‖ ≤ τ_bar` (for example `‖h_l‖ ≤ B` and `τ_l = τ_bar / B` for any
     activation voltage ceiling `B > 0`), then the horizon deviation is bounded by
     `(∑_{l=0}^{L-1} ∏_{j=l+1}^{L-1} K_j) · τ_bar` (and by `L · τ_bar` when `K_l ≤ 1`),
     strictly invariant to the hidden activation scale `B`;
  2. **Causal amplitude rescaling invariance (`τ_crit(α) = τ_crit(1) / α`)**: for any positive
     scale factor `α > 0`, rescaling the coupled activation trajectory `‖h'_l‖ = α · ‖h_l‖`
     while inversely scaling coupling `τ'_l = τ_l · α⁻¹` preserves `hetCompBound` identically!
-/
theorem scale_invariant_tau_budget
    (L : Nat) (F G : Nat → V → V) (K_lip tau : Nat → K) (x : V) (tauBar : K)
    (hK_nn : ∀ l, l < L → OrderedField.le CommRing.zero (K_lip l))
    (hLip : ∀ l, l < L → ∀ u v : V,
      OrderedField.le (NormedSpace.norm (K := K) (vsub (K := K) (F l u) (F l v)))
        (CommRing.mul (K_lip l) (NormedSpace.norm (K := K) (vsub (K := K) u v))))
    (hStep : ∀ l, l < L → ∀ u : V,
      OrderedField.le (NormedSpace.norm (K := K) (vsub (K := K) (F l u) (G l u)))
        (CommRing.mul (tau l) (NormedSpace.norm (K := K) u)))
    (hNormBudget : ∀ l, l < L →
      OrderedField.le (CommRing.mul (tau l) (NormedSpace.norm (K := K) (traj G x l))) tauBar) :
    OrderedField.le
      (NormedSpace.norm (K := K) (vsub (K := K) (traj F x L) (traj G x L)))
      (CommRing.mul (finSum (fun l : Fin L => tailProd K_lip l.val L)) tauBar)
    ∧
    ((∀ l, l < L → OrderedField.le (K_lip l) CommRing.one) →
      OrderedField.le CommRing.zero tauBar →
      OrderedField.le
        (NormedSpace.norm (K := K) (vsub (K := K) (traj F x L) (traj G x L)))
        (CommRing.mul (natCast L) tauBar))
    ∧
    (∀ (G' : Nat → V → V) (x' : V) (alpha : K),
      OrderedField.lt CommRing.zero alpha →
      (∀ l, l < L → NormedSpace.norm (K := K) (traj G' x' l) =
        CommRing.mul alpha (NormedSpace.norm (K := K) (traj G x l))) →
      hetCompBound (K := K) K_lip (fun l => CommRing.mul (tau l) (Field.inv alpha)) G' x' L =
        hetCompBound (K := K) K_lip tau G x L) := by
  have hMain := heterogeneous_nonlinear_composition_bound (K := K) L F G K_lip tau x hK_nn hLip hStep
  have hScale : OrderedField.le
      (hetCompBound (K := K) K_lip tau G x L)
      (CommRing.mul (finSum (fun l : Fin L => tailProd K_lip l.val L)) tauBar) := by
    unfold hetCompBound
    rw [← finSum_mul_right]
    apply finSum_le_finSum
    intro l
    exact OrderedField.mul_le_mul_of_nonneg_left (hNormBudget l.val l.isLt)
      (tailProd_nonneg hK_nn l.val)
  have hPart1 := OrderedField.le_trans hMain hScale
  refine ⟨hPart1, ?_, ?_⟩
  · intro hK_le hTauBar_nn
    have hSumLe : OrderedField.le
        (finSum (fun l : Fin L => tailProd K_lip l.val L))
        (natCast L) := by
      have h1 : OrderedField.le
          (finSum (fun l : Fin L => tailProd K_lip l.val L))
          (finSum (fun _ : Fin L => (CommRing.one : K))) :=
        finSum_le_finSum (fun l => tailProd_le_one hK_nn hK_le l.val)
      rw [finSum_const, mul_one] at h1
      exact h1
    exact OrderedField.le_trans hPart1 (mul_le_mul_of_nonneg_right hSumLe hTauBar_nn)
  · intro G' x' alpha hAlphaPos hTrajScale
    have hAlphaNe : alpha ≠ CommRing.zero := (ne_of_lt hAlphaPos).symm
    unfold hetCompBound
    apply finSum_congr
    intro l
    rw [hTrajScale l.val l.isLt]
    have hcancel : CommRing.mul (CommRing.mul (tau l.val) (Field.inv alpha))
        (CommRing.mul alpha (NormedSpace.norm (K := K) (traj G x l.val))) =
        CommRing.mul (tau l.val) (NormedSpace.norm (K := K) (traj G x l.val)) := by
      rw [CommRing.mul_assoc (tau l.val), ← CommRing.mul_assoc (Field.inv alpha) alpha,
          inv_mul_cancel alpha hAlphaNe, CommRing.one_mul]
    rw [hcancel]

end NonlinearComposition

/-- Concrete `Rat` `ℓ_∞` specialization of `heterogeneous_nonlinear_composition_bound`. -/
theorem heterogeneous_nonlinear_composition_bound_inf_rat {n : Nat}
    (L : Nat) (F G : Nat → Vec Rat n → Vec Rat n) (K_lip tau : Nat → Rat) (x : Vec Rat n)
    (hK_nn : ∀ l, l < L → (0 : Rat) ≤ K_lip l)
    (hLip : ∀ l, l < L → ∀ u v : Vec Rat n,
      vecMaxNorm (vsub (K := Rat) (F l u) (F l v)) ≤ K_lip l * vecMaxNorm (vsub (K := Rat) u v))
    (hStep : ∀ l, l < L → ∀ u : Vec Rat n,
      vecMaxNorm (vsub (K := Rat) (F l u) (G l u)) ≤ tau l * vecMaxNorm u) :
    vecMaxNorm (vsub (K := Rat) (traj F x L) (traj G x L)) ≤
      hetCompBound (K := Rat) K_lip tau G x L :=
  heterogeneous_nonlinear_composition_bound (K := Rat) (V := Vec Rat n) L F G K_lip tau x hK_nn hLip hStep

end ResidualIsolationBounds
