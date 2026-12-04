/-!
# Hilbert-Bundle Holonomy, Orthogonal Cellular-Sheaf Dirichlet Energy,
# and Householder O(r) Reflection Parameterization

Pure Lean 4.36.0 formalization (zero Mathlib, zero unproven holes, zero custom axioms)
verified by both `lake build` and `leanchecker`.

Upstream Attribution:
  1. Kartik Tandon, Julian Gould, Tanishq Bhatia, Francesca Dominici, Alejandro Ribeiro,
     & Claudio Battiloro, "Consistent Geometric Deep Learning via Hilbert Bundles and
     Cellular Sheaves" (`clabat9/hilbnet`, MIT License, NeurIPS 2026 Spotlight,
     arXiv:2605.06395) — Householder O(r) edge-transport parameterization
     (`transport_param_type="direct"`) and cellular sheaf Laplacian energy.
  2. Builds algebraically on the pure `CommRing`/`Field`/`OrderedField Rat`/`Vec`/`Mat`
     formalization conventions of the companion `ResidualIsolationBounds.lean` library.
-/

namespace HilbNetHolonomy

/-! ## 0. Conditional Helpers -/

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
def rtwo : K := CommRing.add CommRing.one CommRing.one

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
  unfold rsub; rw [neg_zero, add_zero]

theorem sub_add_cancel (a b : K) : CommRing.add (rsub a b) b = a := by
  unfold rsub; rw [CommRing.add_assoc, neg_add_cancel, add_zero]

theorem rsub_eq_zero_iff {a b : K} : rsub a b = CommRing.zero ↔ a = b := by
  constructor
  · intro h
    have h1 := congrArg (fun t => CommRing.add t b) h
    rw [sub_add_cancel, CommRing.zero_add] at h1
    exact h1
  · intro h; rw [h, rsub_self]

theorem rsub_mul (a b c : K) :
    CommRing.mul (rsub a b) c = rsub (CommRing.mul a c) (CommRing.mul b c) := by
  unfold rsub; rw [add_mul, neg_mul]

theorem mul_rsub (a b c : K) :
    CommRing.mul a (rsub b c) = rsub (CommRing.mul a b) (CommRing.mul a c) := by
  unfold rsub; rw [CommRing.mul_add, mul_neg]

theorem neg_rsub (a b : K) : CommRing.neg (rsub a b) = rsub b a := by
  apply add_left_cancel (a := rsub a b)
  rw [CommRing.add_neg_cancel]
  unfold rsub
  rw [CommRing.add_assoc, ← CommRing.add_assoc (CommRing.neg b) b, neg_add_cancel, CommRing.zero_add,
      CommRing.add_neg_cancel]

end RingLemmas

section FieldLemmas
variable {K : Type} [Field K]

theorem inv_mul_cancel (a : K) (ha : a ≠ CommRing.zero) :
    CommRing.mul (Field.inv a) a = CommRing.one := by
  rw [CommRing.mul_comm]
  exact Field.mul_inv_cancel a ha

theorem mul_ne_zero {a b : K} (ha : a ≠ CommRing.zero) (hb : b ≠ CommRing.zero) :
    CommRing.mul a b ≠ CommRing.zero := by
  intro h
  have h1 : CommRing.mul (Field.inv b) (CommRing.mul (Field.inv a) (CommRing.mul a b)) =
      CommRing.mul (Field.inv b) (CommRing.mul (Field.inv a) CommRing.zero) := by
    rw [h]
  rw [← CommRing.mul_assoc (Field.inv a) a b, inv_mul_cancel a ha, CommRing.one_mul,
      inv_mul_cancel b hb, mul_zero, mul_zero] at h1
  exact Field.zero_ne_one h1.symm

end FieldLemmas

section OrderedFieldLemmas
variable {K : Type} [OrderedField K]

theorem add_le_add_right {a b c : K} (h : OrderedField.le a b) :
    OrderedField.le (CommRing.add a c) (CommRing.add b c) := by
  rw [CommRing.add_comm a c, CommRing.add_comm b c]
  exact OrderedField.add_le_add_left h

theorem add_le_add {a b c d : K} (hab : OrderedField.le a b) (hcd : OrderedField.le c d) :
    OrderedField.le (CommRing.add a c) (CommRing.add b d) :=
  OrderedField.le_trans (add_le_add_right hab) (OrderedField.add_le_add_left hcd)

theorem neg_nonneg_of_nonpos {a : K} (h : OrderedField.le a CommRing.zero) :
    OrderedField.le CommRing.zero (CommRing.neg a) := by
  have h1 := OrderedField.add_le_add_left (c := CommRing.neg a) h
  rw [neg_add_cancel, add_zero] at h1
  exact h1

theorem mul_nonneg {a b : K} (ha : OrderedField.le CommRing.zero a)
    (hb : OrderedField.le CommRing.zero b) : OrderedField.le CommRing.zero (CommRing.mul a b) := by
  have h := OrderedField.mul_le_mul_of_nonneg_left hb ha
  rw [mul_zero] at h
  exact h

theorem sq_nonneg (a : K) : OrderedField.le CommRing.zero (CommRing.mul a a) := by
  cases OrderedField.le_total CommRing.zero a with
  | inl ha => exact mul_nonneg ha ha
  | inr ha =>
    have hna := neg_nonneg_of_nonpos ha
    have hm := mul_nonneg hna hna
    rw [neg_mul, mul_neg, neg_neg] at hm
    exact hm

theorem nonneg_add_eq_zero_left {a b : K}
    (ha : OrderedField.le CommRing.zero a) (hb : OrderedField.le CommRing.zero b)
    (hs : CommRing.add a b = CommRing.zero) : a = CommRing.zero := by
  have hle : OrderedField.le a CommRing.zero := by
    have h1 := OrderedField.add_le_add_left (c := a) hb
    rw [add_zero, hs] at h1
    exact h1
  exact OrderedField.le_antisymm hle ha

theorem nonneg_add_eq_zero_right {a b : K}
    (ha : OrderedField.le CommRing.zero a) (hb : OrderedField.le CommRing.zero b)
    (hs : CommRing.add a b = CommRing.zero) : b = CommRing.zero := by
  rw [CommRing.add_comm] at hs
  exact nonneg_add_eq_zero_left hb ha hs

theorem sq_eq_zero_iff (a : K) : CommRing.mul a a = CommRing.zero ↔ a = CommRing.zero := by
  constructor
  · intro h
    by_cases ha : a = CommRing.zero
    · exact ha
    · exact absurd h (mul_ne_zero ha ha)
  · intro h; rw [h, mul_zero]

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

/-! ## 2. Indexed Vectors, Matrices, Inner Products, and Transpose -/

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
  | succ n ih =>
    simp only [finSum]
    rw [ih (fun i => h i.castSucc), h (Fin.last n)]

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

theorem finSum_sub {n : Nat} (f g : Fin n → K) :
    finSum (fun i => rsub (f i) (g i)) = rsub (finSum f) (finSum g) := by
  apply add_left_cancel (a := finSum g)
  rw [CommRing.add_comm (finSum g) (rsub _ _), sub_add_cancel, ← finSum_add]
  apply finSum_congr; intro i
  rw [CommRing.add_comm, sub_add_cancel]

theorem finSum_smul {n : Nat} (c : K) (f : Fin n → K) :
    finSum (fun i => CommRing.mul c (f i)) = CommRing.mul c (finSum f) := by
  induction n with
  | zero => simp only [finSum, mul_zero]
  | succ n ih =>
    simp only [finSum]
    rw [ih (fun i => f i.castSucc), ← CommRing.mul_add]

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
        have hne : i.castSucc ≠ Fin.last n := by
          intro h
          have hv : i.val = n := congrArg (Fin.val (n := n + 1)) h
          exact Nat.ne_of_lt i.isLt hv
        exact ite_neg hne
      rw [hzero, finSum_zero, ite_pos rfl, CommRing.zero_add]
    · have hlt : idx.val < n := by
        have hle := Nat.lt_succ_iff.mp idx.isLt
        have hne : idx.val ≠ n := fun hv => hlast (Fin.ext hv)
        exact Nat.lt_of_le_of_ne hle hne
      let idx' : Fin n := ⟨idx.val, hlt⟩
      have hcast : idx'.castSucc = idx := Fin.ext rfl
      have hstep : (fun i : Fin n => if i.castSucc = idx then c else CommRing.zero) =
          (fun i : Fin n => if i = idx' then c else CommRing.zero) := by
        funext i
        have hiff : i.castSucc = idx ↔ i = idx' := by
          constructor
          · intro h; exact Fin.ext (congrArg (Fin.val (n := n + 1)) h)
          · intro h; rw [h, hcast]
        by_cases h : i = idx'
        · rw [ite_pos (hiff.mpr h), ite_pos h]
        · rw [ite_neg (fun h' => h (hiff.mp h')), ite_neg h]
      rw [hstep, ih idx', ite_neg (Ne.symm hlast), add_zero]

end FinSum

section VecMat
variable {K : Type} [CommRing K]

def vecZero {n : Nat} : Vec K n := fun _ => CommRing.zero
def vecAdd {n : Nat} (u v : Vec K n) : Vec K n := fun i => CommRing.add (u i) (v i)
def vecSub {n : Nat} (u v : Vec K n) : Vec K n := fun i => rsub (u i) (v i)
def dot {n : Nat} (u v : Vec K n) : K := finSum (fun i => CommRing.mul (u i) (v i))
def vecNormSq {n : Nat} (u : Vec K n) : K := dot u u

def matId {n : Nat} : Mat K n n := fun i j => if i = j then CommRing.one else CommRing.zero
def matTrans {m n : Nat} (A : Mat K m n) : Mat K n m := fun i j => A j i
def matMul {m n p : Nat} (A : Mat K m n) (B : Mat K n p) : Mat K m p :=
  fun i k => finSum (fun j => CommRing.mul (A i j) (B j k))
def matVec {m n : Nat} (A : Mat K m n) (x : Vec K n) : Vec K m :=
  fun i => finSum (fun j => CommRing.mul (A i j) (x j))

theorem dot_comm {n : Nat} (u v : Vec K n) : dot u v = dot v u := by
  apply finSum_congr; intro i; exact CommRing.mul_comm (u i) (v i)

omit [CommRing K] in
theorem matTrans_matTrans {m n : Nat} (A : Mat K m n) : matTrans (matTrans A) = A := rfl

theorem matMul_assoc {m n p q : Nat} (A : Mat K m n) (B : Mat K n p) (C : Mat K p q) :
    matMul (matMul A B) C = matMul A (matMul B C) := by
  funext i l
  simp only [matMul]
  have h1 : finSum (fun k => CommRing.mul (finSum (fun j => CommRing.mul (A i j) (B j k))) (C k l)) =
      finSum (fun k => finSum (fun j => CommRing.mul (CommRing.mul (A i j) (B j k)) (C k l))) := by
    apply finSum_congr; intro k; rw [← finSum_mul_right]
  have h2 : finSum (fun j => CommRing.mul (A i j) (finSum (fun k => CommRing.mul (B j k) (C k l)))) =
      finSum (fun j => finSum (fun k => CommRing.mul (A i j) (CommRing.mul (B j k) (C k l)))) := by
    apply finSum_congr; intro j; rw [← finSum_smul]
  rw [h1, h2, finSum_swap]
  apply finSum_congr; intro j; apply finSum_congr; intro k
  exact CommRing.mul_assoc (A i j) (B j k) (C k l)

theorem matId_mul {m n : Nat} (A : Mat K m n) : matMul matId A = A := by
  funext i j
  simp only [matMul, matId]
  have h : (fun k : Fin m => CommRing.mul (if i = k then CommRing.one else CommRing.zero) (A k j)) =
      (fun k : Fin m => if k = i then A i j else CommRing.zero) := by
    funext k
    by_cases hk : k = i
    · subst hk; rw [ite_pos rfl, ite_pos rfl, CommRing.one_mul]
    · have hne : i ≠ k := fun h => hk h.symm
      rw [ite_neg hne, ite_neg hk, zero_mul]
  rw [h, finSum_single]

theorem matMul_id {m n : Nat} (A : Mat K m n) : matMul A matId = A := by
  funext i j
  simp only [matMul, matId]
  have h : (fun k : Fin n => CommRing.mul (A i k) (if k = j then CommRing.one else CommRing.zero)) =
      (fun k : Fin n => if k = j then A i j else CommRing.zero) := by
    funext k
    by_cases hk : k = j
    · subst hk; rw [ite_pos rfl, ite_pos rfl, mul_one]
    · rw [ite_neg hk, ite_neg hk, mul_zero]
  rw [h, finSum_single]

theorem matVec_id {n : Nat} (x : Vec K n) : matVec matId x = x := by
  funext i
  simp only [matVec, matId]
  have h : (fun k : Fin n => CommRing.mul (if i = k then CommRing.one else CommRing.zero) (x k)) =
      (fun k : Fin n => if k = i then x i else CommRing.zero) := by
    funext k
    by_cases hk : k = i
    · subst hk; rw [ite_pos rfl, ite_pos rfl, CommRing.one_mul]
    · have hne : i ≠ k := fun h => hk h.symm
      rw [ite_neg hne, ite_neg hk, zero_mul]
  rw [h, finSum_single]

theorem matVec_matMul {m n p : Nat} (A : Mat K m n) (B : Mat K n p) (x : Vec K p) :
    matVec (matMul A B) x = matVec A (matVec B x) := by
  funext i
  simp only [matVec, matMul]
  have h1 : finSum (fun k => CommRing.mul (finSum (fun j => CommRing.mul (A i j) (B j k))) (x k)) =
      finSum (fun k => finSum (fun j => CommRing.mul (CommRing.mul (A i j) (B j k)) (x k))) := by
    apply finSum_congr; intro k; rw [← finSum_mul_right]
  have h2 : finSum (fun j => CommRing.mul (A i j) (finSum (fun k => CommRing.mul (B j k) (x k)))) =
      finSum (fun j => finSum (fun k => CommRing.mul (A i j) (CommRing.mul (B j k) (x k)))) := by
    apply finSum_congr; intro j; rw [← finSum_smul]
  rw [h1, h2, finSum_swap]
  apply finSum_congr; intro j; apply finSum_congr; intro k
  exact CommRing.mul_assoc (A i j) (B j k) (x k)

theorem dot_matVec_left {m n : Nat} (A : Mat K m n) (x : Vec K n) (y : Vec K m) :
    dot (matVec A x) y = dot x (matVec (matTrans A) y) := by
  simp only [dot, matVec, matTrans]
  have h1 : finSum (fun i => CommRing.mul (finSum (fun j => CommRing.mul (A i j) (x j))) (y i)) =
      finSum (fun i => finSum (fun j => CommRing.mul (CommRing.mul (A i j) (x j)) (y i))) := by
    apply finSum_congr; intro i; rw [← finSum_mul_right]
  have h2 : finSum (fun j => CommRing.mul (x j) (finSum (fun i => CommRing.mul (A i j) (y i)))) =
      finSum (fun j => finSum (fun i => CommRing.mul (x j) (CommRing.mul (A i j) (y i)))) := by
    apply finSum_congr; intro j; rw [← finSum_smul]
  rw [h1, h2, finSum_swap]
  apply finSum_congr; intro j; apply finSum_congr; intro i
  rw [CommRing.mul_comm (A i j) (x j), CommRing.mul_assoc]

theorem vecNormSq_eq_of_orthogonal {m n : Nat} (P : Mat K m n)
    (hP : matMul (matTrans P) P = matId) (x : Vec K n) :
    vecNormSq (matVec P x) = vecNormSq x := by
  unfold vecNormSq
  rw [dot_matVec_left, ← matVec_matMul, hP, matVec_id]

theorem vecSub_eq_zero_iff {n : Nat} {u v : Vec K n} : vecSub u v = vecZero ↔ u = v := by
  constructor
  · intro h
    funext i
    have hi : rsub (u i) (v i) = CommRing.zero := congrFun h i
    exact (rsub_eq_zero_iff).mp hi
  · intro h; rw [h]; funext i; exact rsub_self (v i)

end VecMat

section OrderedVecMat
variable {K : Type} [OrderedField K]

theorem finSum_nonneg {n : Nat} {f : Fin n → K} (h : ∀ i, OrderedField.le CommRing.zero (f i)) :
    OrderedField.le CommRing.zero (finSum f) := by
  induction n with
  | zero => exact OrderedField.le_refl CommRing.zero
  | succ n ih =>
    simp only [finSum]
    have h0 := ih (fun i => h i.castSucc)
    have h1 := h (Fin.last n)
    have hs := add_le_add h0 h1
    rw [CommRing.zero_add] at hs
    exact hs

theorem finSum_nonneg_eq_zero_iff {n : Nat} {f : Fin n → K}
    (h : ∀ i, OrderedField.le CommRing.zero (f i)) :
    finSum f = CommRing.zero ↔ ∀ i, f i = CommRing.zero := by
  constructor
  · intro hs
    induction n with
    | zero => intro i; exact Fin.elim0 i
    | succ n ih =>
      simp only [finSum] at hs
      have h0 := finSum_nonneg (fun i : Fin n => h i.castSucc)
      have h1 := h (Fin.last n)
      have hleft := nonneg_add_eq_zero_left h0 h1 hs
      have hright := nonneg_add_eq_zero_right h0 h1 hs
      have hcast := ih (fun i => h i.castSucc) hleft
      intro i
      by_cases hlast : i = Fin.last n
      · rw [hlast]; exact hright
      · have hlt : i.val < n :=
          Nat.lt_of_le_of_ne (Nat.lt_succ_iff.mp i.isLt) (fun hv => hlast (Fin.ext hv))
        have heq : (⟨i.val, hlt⟩ : Fin n).castSucc = i := Fin.ext rfl
        rw [← heq]
        exact hcast ⟨i.val, hlt⟩
  · intro hz
    rw [finSum_congr hz, finSum_zero]

theorem vecNormSq_nonneg {n : Nat} (v : Vec K n) : OrderedField.le CommRing.zero (vecNormSq v) :=
  finSum_nonneg (fun i => sq_nonneg (v i))

theorem vecNormSq_eq_zero_iff {n : Nat} (v : Vec K n) :
    vecNormSq v = CommRing.zero ↔ v = vecZero := by
  unfold vecNormSq dot
  rw [finSum_nonneg_eq_zero_iff (fun i => sq_nonneg (v i))]
  constructor
  · intro h; funext i; exact (sq_eq_zero_iff (v i)).mp (h i)
  · intro h i; rw [h]; exact mul_zero CommRing.zero

end OrderedVecMat

/-! ## 3. Theorem (a): Flat Connection Iff Trivial Cycle Holonomy -/

section FlatBundle
variable {K : Type} [Field K]

/-- Two-sided matrix invertibility over `Mat K n n`. -/
structure InvertibleMat (K : Type) [CommRing K] (n : Nat) where
  val : Mat K n n
  inv : Mat K n n
  mul_inv : matMul val inv = matId
  inv_mul : matMul inv val = matId

/-- Existence of a global flat gauge trivialization `(Φ_A, Φ_B, Φ_C)` realizing
`P_AB = Φ_B Φ_A⁻¹`, `P_BC = Φ_C Φ_B⁻¹`, and `P_CA = Φ_A Φ_C⁻¹`. -/
def FlatTrivialization {n : Nat} (P_AB P_BC P_CA : InvertibleMat K n) : Prop :=
  ∃ (PhiA PhiB PhiC : InvertibleMat K n),
    P_AB.val = matMul PhiB.val PhiA.inv ∧
    P_BC.val = matMul PhiC.val PhiB.inv ∧
    P_CA.val = matMul PhiA.val PhiC.inv

/-- **Theorem (a):** A triangle connection `(P_AB, P_BC, P_CA)` admits a global flat
trivialization if and only if its cycle holonomy `H_ABC = P_CA * P_BC * P_AB` is `I`. -/
theorem flat_connection_iff_trivial_holonomy {n : Nat}
    (P_AB P_BC P_CA : InvertibleMat K n) :
    FlatTrivialization (K := K) P_AB P_BC P_CA ↔
      matMul P_CA.val (matMul P_BC.val P_AB.val) = matId := by
  constructor
  · rintro ⟨PhiA, PhiB, PhiC, hAB, hBC, hCA⟩
    rw [hAB, hBC, hCA]
    -- Reassociate `(PhiA * PhiC_inv) * ((PhiC * PhiB_inv) * (PhiB * PhiA_inv))`
    rw [matMul_assoc PhiC.val PhiB.inv (matMul PhiB.val PhiA.inv)]
    rw [← matMul_assoc PhiB.inv PhiB.val PhiA.inv, PhiB.inv_mul, matId_mul]
    rw [matMul_assoc PhiA.val PhiC.inv (matMul PhiC.val PhiA.inv)]
    rw [← matMul_assoc PhiC.inv PhiC.val PhiA.inv, PhiC.inv_mul, matId_mul]
    exact PhiA.mul_inv
  · intro hHol
    let PhiA : InvertibleMat K n :=
      { val := matId, inv := matId, mul_inv := matId_mul matId, inv_mul := matId_mul matId }
    let PhiB : InvertibleMat K n := P_AB
    let PhiC : InvertibleMat K n :=
      { val := matMul P_BC.val P_AB.val
        inv := matMul P_AB.inv P_BC.inv
        mul_inv := by
          rw [matMul_assoc P_BC.val P_AB.val (matMul P_AB.inv P_BC.inv)]
          rw [← matMul_assoc P_AB.val P_AB.inv P_BC.inv, P_AB.mul_inv, matId_mul]
          exact P_BC.mul_inv
        inv_mul := by
          rw [matMul_assoc P_AB.inv P_BC.inv (matMul P_BC.val P_AB.val)]
          rw [← matMul_assoc P_BC.inv P_BC.val P_AB.val, P_BC.inv_mul, matId_mul]
          exact P_AB.inv_mul }
    refine ⟨PhiA, PhiB, PhiC, ?_, ?_, ?_⟩
    · simp only [PhiA, PhiB]; exact (matMul_id P_AB.val).symm
    · simp only [PhiB, PhiC]
      rw [matMul_assoc P_BC.val P_AB.val P_AB.inv, P_AB.mul_inv, matMul_id]
    · simp only [PhiA, PhiC, matId_mul]
      -- From `P_CA * (P_BC * P_AB) = I`, right-multiply by `P_AB⁻¹ * P_BC⁻¹`.
      have hR := congrArg (fun M => matMul M (matMul P_AB.inv P_BC.inv)) hHol
      rw [matId_mul] at hR
      rw [matMul_assoc P_CA.val (matMul P_BC.val P_AB.val) (matMul P_AB.inv P_BC.inv)] at hR
      rw [PhiC.mul_inv, matMul_id] at hR
      exact hR

end FlatBundle

/-! ## 4. Theorem (b): Orthogonal Sheaf Dirichlet Energy & Harmonic Cycle Fixpoint -/

section SheafEnergy
variable {K : Type} [OrderedField K]

/-- An oriented edge `u -> v` carrying a stalk transport matrix `P_uv : Mat K n n`. -/
structure SheafEdge (K : Type) (n : Nat) where
  src : Nat
  dst : Nat
  transport : Mat K n n

/-- Cellular sheaf Dirichlet energy `∑_{(u,v) ∈ E} ‖P_uv x_u - x_v‖²`. -/
def sheafDirichletEnergy {n : Nat} : List (SheafEdge K n) → (Nat → Vec K n) → K
  | [], _ => CommRing.zero
  | e :: es, x =>
    CommRing.add
      (vecNormSq (vecSub (matVec e.transport (x e.src)) (x e.dst)))
      (sheafDirichletEnergy es x)

theorem sheafDirichletEnergy_nonneg {n : Nat} (edges : List (SheafEdge K n)) (x : Nat → Vec K n) :
    OrderedField.le CommRing.zero (sheafDirichletEnergy edges x) := by
  induction edges with
  | nil => exact OrderedField.le_refl CommRing.zero
  | cons e es ih =>
    simp only [sheafDirichletEnergy]
    have h0 := vecNormSq_nonneg (vecSub (matVec e.transport (x e.src)) (x e.dst))
    have hs := add_le_add h0 ih
    rw [CommRing.zero_add] at hs
    exact hs

/-- **Theorem (b1 & b2):** For an orthogonal cellular sheaf (where edge maps preserve vector norms),
Dirichlet energy satisfies `E(x) ≥ 0`, and `E(x) = 0` iff `P_uv x_u = x_v` on every edge `e ∈ edges`. -/
theorem orthogonal_sheaf_dirichlet_energy_nonneg_and_harmonic_iff {n : Nat}
    (edges : List (SheafEdge K n)) (x : Nat → Vec K n) :
    OrderedField.le CommRing.zero (sheafDirichletEnergy edges x) ∧
      (sheafDirichletEnergy edges x = CommRing.zero ↔
        ∀ e ∈ edges, matVec e.transport (x e.src) = x e.dst) := by
  refine ⟨sheafDirichletEnergy_nonneg edges x, ?_⟩
  induction edges with
  | nil =>
    simp only [sheafDirichletEnergy, List.not_mem_nil, false_implies, implies_true]
  | cons e es ih =>
    simp only [sheafDirichletEnergy]
    have h0 := vecNormSq_nonneg (vecSub (matVec e.transport (x e.src)) (x e.dst))
    have hes := sheafDirichletEnergy_nonneg es x
    constructor
    · intro hsum e' he'
      have hhead : vecNormSq (vecSub (matVec e.transport (x e.src)) (x e.dst)) = CommRing.zero :=
        nonneg_add_eq_zero_left h0 hes hsum
      have htail : sheafDirichletEnergy es x = CommRing.zero :=
        nonneg_add_eq_zero_right h0 hes hsum
      have heq_head : matVec e.transport (x e.src) = x e.dst :=
        vecSub_eq_zero_iff.mp ((vecNormSq_eq_zero_iff _).mp hhead)
      cases he' with
      | head => exact heq_head
      | tail _ hmem => exact (ih.mp htail) e' hmem
    · intro hall
      have heq_head : matVec e.transport (x e.src) = x e.dst := hall e (.head _)
      have htail_eq : ∀ e' ∈ es, matVec e'.transport (x e'.src) = x e'.dst :=
        fun e' hmem => hall e' (.tail _ hmem)
      have hhead0 : vecNormSq (vecSub (matVec e.transport (x e.src)) (x e.dst)) = CommRing.zero :=
        (vecNormSq_eq_zero_iff _).mpr (vecSub_eq_zero_iff.mpr heq_head)
      have htail0 : sheafDirichletEnergy es x = CommRing.zero := ih.mpr htail_eq
      rw [hhead0, htail0, CommRing.zero_add]

/-- **Theorem (b3):** Every harmonic section over a triangle `(A, B, C)` with zero Dirichlet energy
is a fixed point of the cycle holonomy `H_ABC = P_CA P_BC P_AB`.
Hence if `H_ABC x = x → x = 0`, no nonzero harmonic global section can exist. -/
theorem harmonic_section_fixed_by_cycle_holonomy {n : Nat}
    (uA uB uC : Nat) (P_AB P_BC P_CA : Mat K n n) (x : Nat → Vec K n)
    (hZero : sheafDirichletEnergy
      [⟨uA, uB, P_AB⟩, ⟨uB, uC, P_BC⟩, ⟨uC, uA, P_CA⟩] x = CommRing.zero) :
    matVec (matMul P_CA (matMul P_BC P_AB)) (x uA) = x uA := by
  have hall := (orthogonal_sheaf_dirichlet_energy_nonneg_and_harmonic_iff
    [⟨uA, uB, P_AB⟩, ⟨uB, uC, P_BC⟩, ⟨uC, uA, P_CA⟩] x).2.mp hZero
  have hAB : matVec P_AB (x uA) = x uB := hall ⟨uA, uB, P_AB⟩ (by simp)
  have hBC : matVec P_BC (x uB) = x uC := hall ⟨uB, uC, P_BC⟩ (by simp)
  have hCA : matVec P_CA (x uC) = x uA := hall ⟨uC, uA, P_CA⟩ (by simp)
  rw [matVec_matMul, matVec_matMul, hAB, hBC, hCA]

/-- Norm equivalence for orthogonal transport maps: `P^T P = I` preserves stalk norms and inner products. -/
theorem orthogonal_transport_preserves_normSq {n : Nat} (P : Mat K n n)
    (hOrth : matMul (matTrans P) P = matId) (v : Vec K n) :
    vecNormSq (matVec P v) = vecNormSq v :=
  vecNormSq_eq_of_orthogonal P hOrth v

end SheafEnergy

/-! ## 5. Theorem (c): Householder O(r) Reflector Orthogonality, Involutivity & Norm Preservation -/

section Householder
variable {K : Type} [OrderedField K]

/-- Householder reflection matrix `H(v) = I - (2 / ‖v‖²) v v^T` (defined for `‖v‖² ≠ 0`). -/
def householderMat {n : Nat} (v : Vec K n) : Mat K n n :=
  fun i j =>
    rsub (matId i j)
      (CommRing.mul (CommRing.mul rtwo (Field.inv (vecNormSq v))) (CommRing.mul (v i) (v j)))

theorem householder_symm {n : Nat} (v : Vec K n) :
    matTrans (householderMat v) = householderMat v := by
  funext i j
  simp only [matTrans, householderMat, matId]
  have hid : (if j = i then (CommRing.one : K) else CommRing.zero) =
      (if i = j then CommRing.one else CommRing.zero) := by
    by_cases h : j = i
    · rw [ite_pos h, ite_pos h.symm]
    · rw [ite_neg h, ite_neg (fun h' => h h'.symm)]
  rw [hid, CommRing.mul_comm (v j) (v i)]

private theorem finSum_matId_row_mul {n : Nat} (f : Fin n → K) (i : Fin n) :
    finSum (fun k : Fin n => CommRing.mul (matId (K := K) i k) (f k)) = f i := by
  have h : (fun k : Fin n => CommRing.mul (matId (K := K) i k) (f k)) =
      (fun k : Fin n => if k = i then f i else CommRing.zero) := by
    funext k
    simp only [matId]
    by_cases hk : k = i
    · subst hk; rw [ite_pos rfl, ite_pos rfl, CommRing.one_mul]
    · rw [ite_neg (fun h' => hk h'.symm), ite_neg hk, zero_mul]
  rw [h, finSum_single]

private theorem finSum_mul_matId_col {n : Nat} (f : Fin n → K) (j : Fin n) :
    finSum (fun k : Fin n => CommRing.mul (f k) (matId (K := K) k j)) = f j := by
  have h : (fun k : Fin n => CommRing.mul (f k) (matId (K := K) k j)) =
      (fun k : Fin n => if k = j then f j else CommRing.zero) := by
    funext k
    simp only [matId]
    by_cases hk : k = j
    · subst hk; rw [ite_pos rfl, ite_pos rfl, mul_one]
    · rw [ite_neg hk, ite_neg hk, mul_zero]
  rw [h, finSum_single]

private theorem neg_add_dist {K : Type} [CommRing K] (p q : K) :
    CommRing.neg (CommRing.add p q) = CommRing.add (CommRing.neg p) (CommRing.neg q) := by
  apply add_left_cancel (a := CommRing.add p q)
  rw [CommRing.add_neg_cancel, CommRing.add_assoc, ← CommRing.add_assoc q,
      CommRing.add_comm q (CommRing.neg p), CommRing.add_assoc (CommRing.neg p),
      CommRing.add_neg_cancel, add_zero, CommRing.add_neg_cancel]

private theorem rsub_rsub_rsub {K : Type} [CommRing K] (a b c d : K) :
    rsub (rsub a b) (rsub c d) = rsub (CommRing.add a d) (CommRing.add b c) := by
  change CommRing.add (rsub a b) (CommRing.neg (rsub c d)) = _
  rw [neg_rsub]
  unfold rsub
  rw [neg_add_dist]
  rw [CommRing.add_assoc a (CommRing.neg b), ← CommRing.add_assoc (CommRing.neg b) d,
      CommRing.add_comm (CommRing.neg b) d, CommRing.add_assoc d (CommRing.neg b),
      ← CommRing.add_assoc a d]

/-- **Theorem (c):** Any nonzero Householder reflector `H(v) = I - (2 / ‖v‖²) v v^T` satisfies:
1. Symmetry: `H(v)^T = H(v)`
2. Involutivity: `H(v) * H(v) = I`
3. Orthogonality: `H(v)^T * H(v) = I`
4. Exact norm preservation: `‖H(v) x‖² = ‖x‖²`. -/
theorem householder_reflection_orthogonal_and_involutive {n : Nat}
    (v : Vec K n) (hv : vecNormSq v ≠ CommRing.zero) :
    matTrans (householderMat v) = householderMat v ∧
    matMul (householderMat v) (householderMat v) = matId ∧
    matMul (matTrans (householderMat v)) (householderMat v) = matId ∧
    (∀ x : Vec K n, vecNormSq (matVec (householderMat v) x) = vecNormSq x) := by
  have hSymm : matTrans (householderMat v) = householderMat v := householder_symm v
  have hInvol : matMul (householderMat v) (householderMat v) = matId := by
    funext i j
    let s : K := CommRing.mul (rtwo : K) (Field.inv (vecNormSq v))
    have hEntry : ∀ k : Fin n,
        CommRing.mul (householderMat v i k) (householderMat v k j) =
        rsub
          (CommRing.add (CommRing.mul (matId (K := K) i k) (matId (K := K) k j))
            (CommRing.mul (CommRing.mul s s) (CommRing.mul (CommRing.mul (v i) (v j)) (CommRing.mul (v k) (v k)))))
          (CommRing.add
            (CommRing.mul (matId (K := K) i k) (CommRing.mul s (CommRing.mul (v k) (v j))))
            (CommRing.mul (CommRing.mul s (CommRing.mul (v i) (v k))) (matId (K := K) k j))) := by
      intro k
      change CommRing.mul
          (rsub (matId (K := K) i k) (CommRing.mul s (CommRing.mul (v i) (v k))))
          (rsub (matId (K := K) k j) (CommRing.mul s (CommRing.mul (v k) (v j)))) = _
      rw [rsub_mul, mul_rsub, mul_rsub]
      have hdd : CommRing.mul (CommRing.mul s (CommRing.mul (v i) (v k)))
          (CommRing.mul s (CommRing.mul (v k) (v j))) =
          CommRing.mul (CommRing.mul s s)
            (CommRing.mul (CommRing.mul (v i) (v j)) (CommRing.mul (v k) (v k))) := by
        rw [CommRing.mul_assoc s, ← CommRing.mul_assoc (CommRing.mul (v i) (v k)) s,
            CommRing.mul_comm (CommRing.mul (v i) (v k)) s, CommRing.mul_assoc s,
            ← CommRing.mul_assoc s s]
        congr 1
        rw [CommRing.mul_assoc (v i) (v k), ← CommRing.mul_assoc (v k) (v k) (v j),
            CommRing.mul_comm (CommRing.mul (v k) (v k)) (v j), CommRing.mul_assoc (v i) (v j)]
      rw [hdd]
      exact rsub_rsub_rsub _ _ _ _
    simp only [matMul]
    rw [finSum_congr hEntry, finSum_sub, finSum_add, finSum_add]
    have hIdSum : finSum (fun k : Fin n => CommRing.mul (matId (K := K) i k) (matId (K := K) k j)) =
        matId i j :=
      congrFun (congrFun (matId_mul (K := K) (matId (n := n))) i) j
    have hT1 : finSum (fun k : Fin n =>
        CommRing.mul (CommRing.mul s s) (CommRing.mul (CommRing.mul (v i) (v j)) (CommRing.mul (v k) (v k)))) =
        CommRing.mul (CommRing.mul rtwo s) (CommRing.mul (v i) (v j)) := by
      rw [finSum_smul, finSum_smul]
      change CommRing.mul (CommRing.mul s s) (CommRing.mul (CommRing.mul (v i) (v j)) (vecNormSq v)) = _
      rw [← CommRing.mul_assoc (CommRing.mul s s), CommRing.mul_comm (CommRing.mul s s) (CommRing.mul (v i) (v j)),
          CommRing.mul_assoc (CommRing.mul (v i) (v j)) (CommRing.mul s s) (vecNormSq v),
          CommRing.mul_assoc s s (vecNormSq v)]
      have hssv : CommRing.mul s (CommRing.mul s (vecNormSq v)) = CommRing.mul rtwo s := by
        dsimp [s]
        rw [CommRing.mul_assoc rtwo (Field.inv (vecNormSq v)) (vecNormSq v),
            inv_mul_cancel (vecNormSq v) hv, mul_one, CommRing.mul_comm]
      rw [hssv, CommRing.mul_comm]
    have hT2 : finSum (fun k : Fin n =>
        CommRing.mul (matId (K := K) i k) (CommRing.mul s (CommRing.mul (v k) (v j)))) =
        CommRing.mul s (CommRing.mul (v i) (v j)) :=
      finSum_matId_row_mul (fun k => CommRing.mul s (CommRing.mul (v k) (v j))) i
    have hT3 : finSum (fun k : Fin n =>
        CommRing.mul (CommRing.mul s (CommRing.mul (v i) (v k))) (matId (K := K) k j)) =
        CommRing.mul s (CommRing.mul (v i) (v j)) :=
      finSum_mul_matId_col (fun k => CommRing.mul s (CommRing.mul (v i) (v k))) j
    rw [hIdSum, hT1, hT2, hT3]
    have h2 : CommRing.mul (CommRing.mul rtwo s) (CommRing.mul (v i) (v j)) =
        CommRing.add (CommRing.mul s (CommRing.mul (v i) (v j)))
          (CommRing.mul s (CommRing.mul (v i) (v j))) := by
      dsimp [rtwo]
      rw [add_mul, CommRing.one_mul, add_mul]
    rw [h2]
    unfold rsub
    rw [CommRing.add_assoc, CommRing.add_neg_cancel, add_zero]
  have hOrth : matMul (matTrans (householderMat v)) (householderMat v) = matId := by
    rw [hSymm]; exact hInvol
  have hNorm : ∀ x : Vec K n, vecNormSq (matVec (householderMat v) x) = vecNormSq x :=
    fun x => vecNormSq_eq_of_orthogonal (householderMat v) hOrth x
  exact ⟨hSymm, hInvol, hOrth, hNorm⟩

private theorem finSum_two {K : Type} [CommRing K] (f : Fin 2 → K) :
    finSum f = CommRing.add (f 0) (f 1) := by
  simp only [finSum]
  rw [CommRing.zero_add]
  rfl

/-- Concrete nontrivial holonomy witness over any `OrderedField K`:
`H(e_0) * H(e_0 + e_1)` has `(0,0)` entry `0 ≠ 1`, so `H(e_0) * H(e_0 + e_1) ≠ I`. -/
def reflectorX : Vec K 2 := fun i => if i.val = 0 then CommRing.one else CommRing.zero
def reflectorDiag : Vec K 2 := fun _ => CommRing.one

theorem concrete_householder_nontrivial_product :
    matMul (householderMat (K := K) reflectorX) (householderMat (K := K) reflectorDiag) ≠ matId := by
  intro h
  have h00 := congrFun (congrFun h 0) 0
  simp only [matMul, finSum_two, matId, ite_true] at h00
  have hnormX : vecNormSq (K := K) reflectorX = CommRing.one := by
    simp only [vecNormSq, dot, finSum_two, reflectorX]
    change CommRing.add (CommRing.mul CommRing.one CommRing.one) (CommRing.mul CommRing.zero CommRing.zero) = CommRing.one
    rw [mul_one, mul_zero, add_zero]
  have hnormD : vecNormSq (K := K) reflectorDiag = rtwo := by
    simp only [vecNormSq, dot, finSum_two, reflectorDiag]
    rw [mul_one]; rfl
  have hinv1 : Field.inv (CommRing.one : K) = CommRing.one := by
    have h1 := Field.mul_inv_cancel (CommRing.one : K) (Ne.symm Field.zero_ne_one)
    rw [CommRing.one_mul] at h1
    exact h1
  have htwone : (rtwo : K) ≠ CommRing.zero := by
    intro h0
    have hle1 : OrderedField.le CommRing.zero (CommRing.one : K) :=
      (OrderedField.lt_iff_le_and_ne.mp OrderedField.zero_lt_one).1
    have hle2 : OrderedField.le (CommRing.one : K) rtwo := by
      have ha := OrderedField.add_le_add_left (c := CommRing.one) hle1
      rw [add_zero] at ha; exact ha
    rw [h0] at hle2
    exact (OrderedField.lt_iff_le_and_ne.mp OrderedField.zero_lt_one).2
      (OrderedField.le_antisymm hle1 hle2)
  have hinv2 : CommRing.mul (rtwo : K) (Field.inv (rtwo : K)) = CommRing.one :=
    Field.mul_inv_cancel rtwo htwone
  have hx00 : householderMat (K := K) reflectorX 0 0 = rsub CommRing.one rtwo := by
    simp only [householderMat, matId, ite_true, hnormX, hinv1, reflectorX]
    change rsub CommRing.one (CommRing.mul (CommRing.mul rtwo CommRing.one) (CommRing.mul CommRing.one CommRing.one)) = _
    rw [mul_one, mul_one, mul_one]
  have hx01 : householderMat (K := K) reflectorX 0 1 = CommRing.zero := by
    simp only [householderMat, matId, hnormX, hinv1, reflectorX]
    have hne01 : ((0 : Fin 2) ≠ (1 : Fin 2)) := by decide
    change rsub (if (0 : Fin 2) = 1 then CommRing.one else CommRing.zero)
        (CommRing.mul (CommRing.mul rtwo CommRing.one) (CommRing.mul CommRing.one CommRing.zero)) = CommRing.zero
    rw [ite_neg hne01, mul_zero, mul_zero, rsub_zero]
  have hd00 : householderMat (K := K) reflectorDiag 0 0 = CommRing.zero := by
    simp only [householderMat, matId, ite_true, hnormD, reflectorDiag]
    rw [mul_one, mul_one, hinv2, rsub_self]
  rw [hx00, hd00, hx01, mul_zero, zero_mul, CommRing.zero_add] at h00
  exact Field.zero_ne_one h00

end Householder

end HilbNetHolonomy
