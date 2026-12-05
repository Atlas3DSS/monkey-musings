/-
Zero-Mathlib, zero-custom-axiom, zero-sorry Lean 4.36.0 formalization of:
  Group 1: Finite-Depth Orthogonal Kinetic Proofreading (m*) & Correlated-Channel Ceiling
  Group 2: 2x2 Input-Confidence Veto Theorem & Dual Low-p_out Hold/Verify Theorem
  Group 3: Negative-VOI Context Pollution vs. Immutable KV-Snapshot Isolation
  Group 4: Two-Sided Empirical Lamppost Bracket [C_lower, C_upper] & External Breakout

Every mathematical claim is formalized over exact Nat/Int/cleared-denominator rationals (Q),
with zero floating-point arithmetic, zero Classical.choice, and constructive witnesses on
both sides of every threshold.
-/

namespace KineticProofreadingTwoPole1243

/-! ## Section 0: Core Integer Helpers & Exact Positive-Denominator Rationals `Q` -/

private theorem int_mul_lt_mul_right {a b c : Int} (h : a < b) (hc : 0 < c) : a * c < b * c := by
  have h1 : 0 < (b - a) * c := Int.mul_pos (by omega) hc
  have h2 : (b - a) * c = b * c - a * c := Int.sub_mul b a c
  omega

private theorem int_mul_lt_mul_left {a b c : Int} (h : a < b) (hc : 0 < c) : c * a < c * b := by
  rw [Int.mul_comm c a, Int.mul_comm c b]
  exact int_mul_lt_mul_right h hc

private theorem int_lt_of_mul_lt_mul_right {a b c : Int} (h : a * c < b * c) (hc : 0 < c) : a < b := by
  if hab : a < b then
    exact hab
  else
    have h1 : 0 ≤ (a - b) * c := Int.mul_nonneg (by omega) (by omega)
    have h2 : (a - b) * c = a * c - b * c := Int.sub_mul a b c
    omega

private theorem int_mul_le_mul_right {a b c : Int} (h : a ≤ b) (hc : 0 ≤ c) : a * c ≤ b * c := by
  have h1 : 0 ≤ (b - a) * c := Int.mul_nonneg (by omega) hc
  have h2 : (b - a) * c = b * c - a * c := Int.sub_mul b a c
  omega

private theorem int_mul_le_mul_left {a b c : Int} (h : a ≤ b) (hc : 0 ≤ c) : c * a ≤ c * b := by
  rw [Int.mul_comm c a, Int.mul_comm c b]
  exact int_mul_le_mul_right h hc

private theorem int_le_of_mul_le_mul_right {a b c : Int} (h : a * c ≤ b * c) (hc : 0 < c) : a ≤ b := by
  if hab : a ≤ b then
    exact hab
  else
    have h1 : 0 < (a - b) * c := Int.mul_pos (by omega) hc
    have h2 : (a - b) * c = a * c - b * c := Int.sub_mul a b c
    omega

private theorem int_eq_of_mul_eq_mul_right {a b c : Int} (h : a * c = b * c) (hc : 0 < c) : a = b := by
  have h1 : a ≤ b := int_le_of_mul_le_mul_right (by omega) hc
  have h2 : b ≤ a := int_le_of_mul_le_mul_right (by omega) hc
  omega

private theorem int_pow_pos {a : Int} (ha : 0 < a) : ∀ m : Nat, 0 < a ^ m
  | 0 => by simp
  | m + 1 => by
      rw [Int.pow_succ]
      exact Int.mul_pos (int_pow_pos ha m) ha

private theorem int_ofNat_pow (a : Nat) : ∀ m : Nat, ((a ^ m : Nat) : Int) = (a : Int) ^ m
  | 0 => by simp
  | m + 1 => by
      rw [Nat.pow_succ, Int.natCast_mul, int_ofNat_pow a m, Int.pow_succ]

private theorem nat_pow_pos {a : Nat} (ha : 0 < a) : ∀ m : Nat, 0 < a ^ m
  | 0 => by simp
  | m + 1 => by
      rw [Nat.pow_succ]
      exact Nat.mul_pos (nat_pow_pos ha m) ha

private theorem nat_lt_of_mul_lt_mul_right {a b c : Nat} (h : a * c < b * c) : a < b := by
  if hab : a < b then
    exact hab
  else
    have hle : b * c ≤ a * c := Nat.mul_le_mul_right c (by omega)
    omega

/-- Exact rational number represented as `num / den` with strictly positive `den : Nat`. -/
structure Q where
  num : Int
  den : Nat
  den_pos : 0 < den
deriving DecidableEq, Repr

namespace Q

def ofInt (z : Int) : Q := ⟨z, 1, by decide⟩
def ofNat (n : Nat) : Q := ⟨(n : Int), 1, by decide⟩
def mkPos (n : Int) (d : Nat) (hd : 0 < d) : Q := ⟨n, d, hd⟩

def zero : Q := ofInt 0
def one : Q := ofInt 1

def neg (a : Q) : Q := ⟨-a.num, a.den, a.den_pos⟩

def add (a b : Q) : Q :=
  ⟨a.num * (b.den : Int) + b.num * (a.den : Int), a.den * b.den, Nat.mul_pos a.den_pos b.den_pos⟩

def sub (a b : Q) : Q :=
  ⟨a.num * (b.den : Int) - b.num * (a.den : Int), a.den * b.den, Nat.mul_pos a.den_pos b.den_pos⟩

def mul (a b : Q) : Q :=
  ⟨a.num * b.num, a.den * b.den, Nat.mul_pos a.den_pos b.den_pos⟩

def invPos (a : Q) (hpos : 0 < a.num) : Q :=
  ⟨(a.den : Int), a.num.toNat, by omega⟩

def divPos (a b : Q) (hpos : 0 < b.num) : Q :=
  mul a (invPos b hpos)

def pow (a : Q) : Nat → Q
  | 0 => one
  | m + 1 => mul (pow a m) a

def eqv (a b : Q) : Prop := a.num * (b.den : Int) = b.num * (a.den : Int)
def lt (a b : Q) : Prop := a.num * (b.den : Int) < b.num * (a.den : Int)
def le (a b : Q) : Prop := a.num * (b.den : Int) ≤ b.num * (a.den : Int)

def isProb (p : Q) : Prop := 0 ≤ p.num ∧ p.num ≤ (p.den : Int)
def isPos (x : Q) : Prop := 0 < x.num
def isNonneg (x : Q) : Prop := 0 ≤ x.num

instance (a b : Q) : Decidable (eqv a b) := inferInstanceAs (Decidable (a.num * (b.den : Int) = b.num * (a.den : Int)))
instance (a b : Q) : Decidable (lt a b) := inferInstanceAs (Decidable (a.num * (b.den : Int) < b.num * (a.den : Int)))
instance (a b : Q) : Decidable (le a b) := inferInstanceAs (Decidable (a.num * (b.den : Int) ≤ b.num * (a.den : Int)))

theorem den_int_pos (a : Q) : (0 : Int) < (a.den : Int) := by
  have := a.den_pos
  omega

theorem pow_num (a : Q) : ∀ m : Nat, (pow a m).num = a.num ^ m
  | 0 => by simp [pow, one, ofInt]
  | m + 1 => by
      simp only [pow, mul, pow_num a m, Int.pow_succ]

theorem pow_den (a : Q) : ∀ m : Nat, (pow a m).den = a.den ^ m
  | 0 => by simp [pow, one, ofInt]
  | m + 1 => by
      simp only [pow, mul, pow_den a m, Nat.pow_succ]

theorem eqv_refl (a : Q) : eqv a a := rfl

theorem eqv_symm {a b : Q} (h : eqv a b) : eqv b a := h.symm

theorem eqv_trans {a b c : Q} (hab : eqv a b) (hbc : eqv b c) : eqv a c := by
  unfold eqv at *
  have h1 : a.num * (b.den : Int) * (c.den : Int) = b.num * (a.den : Int) * (c.den : Int) := by
    rw [hab]
  have h2 : b.num * (c.den : Int) * (a.den : Int) = c.num * (b.den : Int) * (a.den : Int) := by
    rw [hbc]
  have h3 : (a.num * (c.den : Int)) * (b.den : Int) = (c.num * (a.den : Int)) * (b.den : Int) := by
    calc (a.num * (c.den : Int)) * (b.den : Int)
      _ = a.num * (b.den : Int) * (c.den : Int) := by rw [Int.mul_right_comm]
      _ = b.num * (a.den : Int) * (c.den : Int) := h1
      _ = b.num * (c.den : Int) * (a.den : Int) := by rw [Int.mul_right_comm]
      _ = c.num * (b.den : Int) * (a.den : Int) := h2
      _ = (c.num * (a.den : Int)) * (b.den : Int) := by rw [Int.mul_right_comm]
  exact int_eq_of_mul_eq_mul_right h3 (den_int_pos b)

theorem le_refl (a : Q) : le a a := by
  unfold le
  omega

theorem le_of_lt {a b : Q} (h : lt a b) : le a b := by
  unfold lt le at *
  omega

theorem lt_trans {a b c : Q} (hab : lt a b) (hbc : lt b c) : lt a c := by
  unfold lt at *
  have h1 : a.num * (b.den : Int) * (c.den : Int) < b.num * (a.den : Int) * (c.den : Int) :=
    int_mul_lt_mul_right hab (den_int_pos c)
  have h2 : b.num * (c.den : Int) * (a.den : Int) < c.num * (b.den : Int) * (a.den : Int) :=
    int_mul_lt_mul_right hbc (den_int_pos a)
  have h3 : (a.num * (c.den : Int)) * (b.den : Int) < (c.num * (a.den : Int)) * (b.den : Int) := by
    have e1 : (a.num * (c.den : Int)) * (b.den : Int) = a.num * (b.den : Int) * (c.den : Int) :=
      Int.mul_right_comm _ _ _
    have e2 : b.num * (a.den : Int) * (c.den : Int) = b.num * (c.den : Int) * (a.den : Int) :=
      Int.mul_right_comm _ _ _
    have e3 : c.num * (b.den : Int) * (a.den : Int) = (c.num * (a.den : Int)) * (b.den : Int) :=
      Int.mul_right_comm _ _ _
    omega
  exact int_lt_of_mul_lt_mul_right h3 (den_int_pos b)

theorem lt_of_lt_of_le {a b c : Q} (hab : lt a b) (hbc : le b c) : lt a c := by
  unfold lt le at *
  have h1 : a.num * (b.den : Int) * (c.den : Int) < b.num * (a.den : Int) * (c.den : Int) :=
    int_mul_lt_mul_right hab (den_int_pos c)
  have h2 : b.num * (c.den : Int) * (a.den : Int) ≤ c.num * (b.den : Int) * (a.den : Int) :=
    int_mul_le_mul_right hbc (by have := den_int_pos a; omega)
  have h3 : (a.num * (c.den : Int)) * (b.den : Int) < (c.num * (a.den : Int)) * (b.den : Int) := by
    have e1 : (a.num * (c.den : Int)) * (b.den : Int) = a.num * (b.den : Int) * (c.den : Int) :=
      Int.mul_right_comm _ _ _
    have e2 : b.num * (a.den : Int) * (c.den : Int) = b.num * (c.den : Int) * (a.den : Int) :=
      Int.mul_right_comm _ _ _
    have e3 : c.num * (b.den : Int) * (a.den : Int) = (c.num * (a.den : Int)) * (b.den : Int) :=
      Int.mul_right_comm _ _ _
    omega
  exact int_lt_of_mul_lt_mul_right h3 (den_int_pos b)

theorem lt_of_le_of_lt {a b c : Q} (hab : le a b) (hbc : lt b c) : lt a c := by
  unfold lt le at *
  have h1 : a.num * (b.den : Int) * (c.den : Int) ≤ b.num * (a.den : Int) * (c.den : Int) :=
    int_mul_le_mul_right hab (by have := den_int_pos c; omega)
  have h2 : b.num * (c.den : Int) * (a.den : Int) < c.num * (b.den : Int) * (a.den : Int) :=
    int_mul_lt_mul_right hbc (den_int_pos a)
  have h3 : (a.num * (c.den : Int)) * (b.den : Int) < (c.num * (a.den : Int)) * (b.den : Int) := by
    have e1 : (a.num * (c.den : Int)) * (b.den : Int) = a.num * (b.den : Int) * (c.den : Int) :=
      Int.mul_right_comm _ _ _
    have e2 : b.num * (a.den : Int) * (c.den : Int) = b.num * (c.den : Int) * (a.den : Int) :=
      Int.mul_right_comm _ _ _
    have e3 : c.num * (b.den : Int) * (a.den : Int) = (c.num * (a.den : Int)) * (b.den : Int) :=
      Int.mul_right_comm _ _ _
    omega
  exact int_lt_of_mul_lt_mul_right h3 (den_int_pos b)

theorem le_trans {a b c : Q} (hab : le a b) (hbc : le b c) : le a c := by
  unfold le at *
  have h1 : a.num * (b.den : Int) * (c.den : Int) ≤ b.num * (a.den : Int) * (c.den : Int) :=
    int_mul_le_mul_right hab (by have := den_int_pos c; omega)
  have h2 : b.num * (c.den : Int) * (a.den : Int) ≤ c.num * (b.den : Int) * (a.den : Int) :=
    int_mul_le_mul_right hbc (by have := den_int_pos a; omega)
  have h3 : (a.num * (c.den : Int)) * (b.den : Int) ≤ (c.num * (a.den : Int)) * (b.den : Int) := by
    have e1 : (a.num * (c.den : Int)) * (b.den : Int) = a.num * (b.den : Int) * (c.den : Int) :=
      Int.mul_right_comm _ _ _
    have e2 : b.num * (a.den : Int) * (c.den : Int) = b.num * (c.den : Int) * (a.den : Int) :=
      Int.mul_right_comm _ _ _
    have e3 : c.num * (b.den : Int) * (a.den : Int) = (c.num * (a.den : Int)) * (b.den : Int) :=
      Int.mul_right_comm _ _ _
    omega
  exact int_le_of_mul_le_mul_right h3 (den_int_pos b)

theorem lt_of_eqv_left {a a' b : Q} (he : eqv a a') (h : lt a b) : lt a' b :=
  lt_of_le_of_lt (by unfold eqv le at *; omega) h

theorem lt_of_eqv_right {a b b' : Q} (he : eqv b b') (h : lt a b) : lt a b' :=
  lt_of_lt_of_le h (by unfold eqv le at *; omega)

theorem le_of_eqv_left {a a' b : Q} (he : eqv a a') (h : le a b) : le a' b :=
  le_trans (by unfold eqv le at *; omega) h

theorem le_of_eqv_right {a b b' : Q} (he : eqv b b') (h : le a b) : le a b' :=
  le_trans h (by unfold eqv le at *; omega)

theorem lt_iff_sub_pos (a b : Q) : lt a b ↔ lt zero (sub b a) := by
  unfold lt zero ofInt sub
  simp only [Int.zero_mul, Int.natCast_one, Int.mul_one]
  constructor <;> (intro h; omega)

theorem le_iff_sub_nonneg (a b : Q) : le a b ↔ le zero (sub b a) := by
  unfold le zero ofInt sub
  simp only [Int.zero_mul, Int.natCast_one, Int.mul_one]
  constructor <;> (intro h; omega)

theorem lt_zero_iff (a : Q) : lt a zero ↔ a.num < 0 := by
  unfold lt zero ofInt
  simp only [Int.natCast_one, Int.mul_one, Int.zero_mul]

theorem zero_lt_iff (a : Q) : lt zero a ↔ 0 < a.num := by
  unfold lt zero ofInt
  simp only [Int.natCast_one, Int.mul_one, Int.zero_mul]

theorem zero_le_iff (a : Q) : le zero a ↔ 0 ≤ a.num := by
  unfold le zero ofInt
  simp only [Int.natCast_one, Int.mul_one, Int.zero_mul]

theorem add_eqv_add {a1 a2 b1 b2 : Q} (ha : eqv a1 a2) (hb : eqv b1 b2) :
    eqv (add a1 b1) (add a2 b2) := by
  unfold eqv add at *
  simp only [Int.natCast_mul, Int.add_mul]
  have e1 : a1.num * (b1.den : Int) * ((a2.den : Int) * (b2.den : Int)) =
            (a1.num * (a2.den : Int)) * ((b1.den : Int) * (b2.den : Int)) := by ac_rfl
  have e2 : a2.num * (b2.den : Int) * ((a1.den : Int) * (b1.den : Int)) =
            (a2.num * (a1.den : Int)) * ((b1.den : Int) * (b2.den : Int)) := by ac_rfl
  have e3 : b1.num * (a1.den : Int) * ((a2.den : Int) * (b2.den : Int)) =
            (b1.num * (b2.den : Int)) * ((a1.den : Int) * (a2.den : Int)) := by ac_rfl
  have e4 : b2.num * (a2.den : Int) * ((a1.den : Int) * (b1.den : Int)) =
            (b2.num * (b1.den : Int)) * ((a1.den : Int) * (a2.den : Int)) := by ac_rfl
  rw [e1, e2, e3, e4, ha, hb]

theorem sub_eqv_sub {a1 a2 b1 b2 : Q} (ha : eqv a1 a2) (hb : eqv b1 b2) :
    eqv (sub a1 b1) (sub a2 b2) := by
  unfold eqv sub at *
  simp only [Int.natCast_mul, Int.sub_mul]
  have e1 : a1.num * (b1.den : Int) * ((a2.den : Int) * (b2.den : Int)) =
            (a1.num * (a2.den : Int)) * ((b1.den : Int) * (b2.den : Int)) := by ac_rfl
  have e2 : a2.num * (b2.den : Int) * ((a1.den : Int) * (b1.den : Int)) =
            (a2.num * (a1.den : Int)) * ((b1.den : Int) * (b2.den : Int)) := by ac_rfl
  have e3 : b1.num * (a1.den : Int) * ((a2.den : Int) * (b2.den : Int)) =
            (b1.num * (b2.den : Int)) * ((a1.den : Int) * (a2.den : Int)) := by ac_rfl
  have e4 : b2.num * (a2.den : Int) * ((a1.den : Int) * (b1.den : Int)) =
            (b2.num * (b1.den : Int)) * ((a1.den : Int) * (a2.den : Int)) := by ac_rfl
  rw [e1, e2, e3, e4, ha, hb]

theorem mul_eqv_mul {a1 a2 b1 b2 : Q} (ha : eqv a1 a2) (hb : eqv b1 b2) :
    eqv (mul a1 b1) (mul a2 b2) := by
  unfold eqv mul at *
  simp only [Int.natCast_mul]
  have e1 : a1.num * b1.num * ((a2.den : Int) * (b2.den : Int)) =
            (a1.num * (a2.den : Int)) * (b1.num * (b2.den : Int)) := by
    rw [Int.mul_assoc, Int.mul_left_comm b1.num (a2.den : Int), ← Int.mul_assoc]
  have e2 : a2.num * b2.num * ((a1.den : Int) * (b1.den : Int)) =
            (a2.num * (a1.den : Int)) * (b2.num * (b1.den : Int)) := by
    rw [Int.mul_assoc, Int.mul_left_comm b2.num (a1.den : Int), ← Int.mul_assoc]
  rw [e1, e2, ha, hb]

theorem sub_lt_iff {a b c : Q} : lt (sub a b) c ↔ lt a (add b c) := by
  unfold lt sub add
  simp only [Int.natCast_mul, Int.sub_mul, Int.add_mul]
  have e1 : a.num * (b.den : Int) * (c.den : Int) = a.num * ((b.den : Int) * (c.den : Int)) :=
    Int.mul_assoc _ _ _
  have e2 : b.num * (a.den : Int) * (c.den : Int) = b.num * (c.den : Int) * (a.den : Int) :=
    Int.mul_right_comm _ _ _
  have e3 : c.num * ((a.den : Int) * (b.den : Int)) = c.num * (b.den : Int) * (a.den : Int) := by
    rw [Int.mul_comm (a.den : Int) (b.den : Int), Int.mul_assoc]
  constructor <;> (intro h; omega)

theorem lt_sub_iff {a b c : Q} : lt a (sub b c) ↔ lt (add a c) b := by
  unfold lt sub add
  simp only [Int.natCast_mul, Int.sub_mul, Int.add_mul]
  have e1 : a.num * ((b.den : Int) * (c.den : Int)) = a.num * (c.den : Int) * (b.den : Int) := by ac_rfl
  have e2 : b.num * (c.den : Int) * (a.den : Int) = b.num * ((a.den : Int) * (c.den : Int)) := by ac_rfl
  have e3 : c.num * (b.den : Int) * (a.den : Int) = c.num * (a.den : Int) * (b.den : Int) := by ac_rfl
  constructor <;> (intro h; omega)

theorem lt_divPos_iff {a b c : Q} (hc : 0 < c.num) : lt a (divPos b c hc) ↔ lt (mul a c) b := by
  unfold lt divPos mul invPos
  dsimp only
  simp only [Int.natCast_mul]
  have hcn : ((c.num.toNat : Nat) : Int) = c.num := by omega
  rw [hcn]
  have e1 : a.num * ((b.den : Int) * c.num) = a.num * c.num * (b.den : Int) := by ac_rfl
  have e2 : b.num * (c.den : Int) * (a.den : Int) = b.num * ((a.den : Int) * (c.den : Int)) := by ac_rfl
  rw [e1, e2]

theorem divPos_lt_iff {a b c : Q} (hc : 0 < c.num) : lt (divPos a c hc) b ↔ lt a (mul b c) := by
  unfold lt divPos mul invPos
  dsimp only
  simp only [Int.natCast_mul]
  have hcn : ((c.num.toNat : Nat) : Int) = c.num := by omega
  rw [hcn]
  have e1 : a.num * (c.den : Int) * (b.den : Int) = a.num * ((b.den : Int) * (c.den : Int)) := by ac_rfl
  have e2 : b.num * ((a.den : Int) * c.num) = b.num * c.num * (a.den : Int) := by ac_rfl
  rw [e1, e2]

theorem divPos_le_iff {a b c : Q} (hc : 0 < c.num) : le (divPos a c hc) b ↔ le a (mul b c) := by
  unfold le divPos mul invPos
  dsimp only
  simp only [Int.natCast_mul]
  have hcn : ((c.num.toNat : Nat) : Int) = c.num := by omega
  rw [hcn]
  have e1 : a.num * (c.den : Int) * (b.den : Int) = a.num * ((b.den : Int) * (c.den : Int)) := by ac_rfl
  have e2 : b.num * ((a.den : Int) * c.num) = b.num * c.num * (a.den : Int) := by ac_rfl
  rw [e1, e2]

theorem le_divPos_iff {a b c : Q} (hc : 0 < c.num) : le a (divPos b c hc) ↔ le (mul a c) b := by
  unfold le divPos mul invPos
  dsimp only
  simp only [Int.natCast_mul]
  have hcn : ((c.num.toNat : Nat) : Int) = c.num := by omega
  rw [hcn]
  have e1 : a.num * ((b.den : Int) * c.num) = a.num * c.num * (b.den : Int) := by ac_rfl
  have e2 : b.num * (c.den : Int) * (a.den : Int) = b.num * ((a.den : Int) * (c.den : Int)) := by ac_rfl
  rw [e1, e2]

theorem mul_lt_mul_pos_right {a b c : Q} (h : lt a b) (hc : 0 < c.num) : lt (mul a c) (mul b c) := by
  unfold lt mul at *
  simp only [Int.natCast_mul]
  have hpos : 0 < c.num * (c.den : Int) := Int.mul_pos hc (den_int_pos c)
  have h1 := int_mul_lt_mul_right h hpos
  have e1 : a.num * c.num * ((b.den : Int) * (c.den : Int)) =
            (a.num * (b.den : Int)) * (c.num * (c.den : Int)) := by
    rw [Int.mul_assoc, Int.mul_left_comm c.num (b.den : Int), ← Int.mul_assoc]
  have e2 : b.num * c.num * ((a.den : Int) * (c.den : Int)) =
            (b.num * (a.den : Int)) * (c.num * (c.den : Int)) := by
    rw [Int.mul_assoc, Int.mul_left_comm c.num (a.den : Int), ← Int.mul_assoc]
  rw [e1, e2]
  exact h1

theorem mul_lt_mul_pos_left {a b c : Q} (h : lt a b) (hc : 0 < c.num) : lt (mul c a) (mul c b) := by
  unfold lt mul at *
  simp only [Int.natCast_mul]
  have hpos : 0 < c.num * (c.den : Int) := Int.mul_pos hc (den_int_pos c)
  have h1 := int_mul_lt_mul_right h hpos
  have e1 : c.num * a.num * ((c.den : Int) * (b.den : Int)) =
            (a.num * (b.den : Int)) * (c.num * (c.den : Int)) := by
    rw [Int.mul_comm c.num a.num, Int.mul_comm (c.den : Int) (b.den : Int),
        Int.mul_assoc, Int.mul_left_comm c.num (b.den : Int), ← Int.mul_assoc]
  have e2 : c.num * b.num * ((c.den : Int) * (a.den : Int)) =
            (b.num * (a.den : Int)) * (c.num * (c.den : Int)) := by
    rw [Int.mul_comm c.num b.num, Int.mul_comm (c.den : Int) (a.den : Int),
        Int.mul_assoc, Int.mul_left_comm c.num (a.den : Int), ← Int.mul_assoc]
  rw [e1, e2]
  exact h1

theorem sub_lt_sub_of_le_of_lt {a b c d : Q} (hab : le a b) (hdc : lt d c) : lt (sub a c) (sub b d) := by
  unfold lt le sub at *
  simp only [Int.natCast_mul, Int.sub_mul]
  have h1 : a.num * (b.den : Int) * ((c.den : Int) * (d.den : Int)) ≤
            b.num * (a.den : Int) * ((c.den : Int) * (d.den : Int)) :=
    int_mul_le_mul_right hab (by have := den_int_pos c; have := den_int_pos d; exact Int.mul_nonneg (by omega) (by omega))
  have h2 : d.num * (c.den : Int) * ((a.den : Int) * (b.den : Int)) <
            c.num * (d.den : Int) * ((a.den : Int) * (b.den : Int)) :=
    int_mul_lt_mul_right hdc (Int.mul_pos (den_int_pos a) (den_int_pos b))
  have e1 : a.num * (c.den : Int) * ((b.den : Int) * (d.den : Int)) =
            a.num * (b.den : Int) * ((c.den : Int) * (d.den : Int)) := by
    rw [Int.mul_assoc, Int.mul_left_comm (c.den : Int) (b.den : Int), ← Int.mul_assoc]
  have e2 : b.num * (d.den : Int) * ((a.den : Int) * (c.den : Int)) =
            b.num * (a.den : Int) * ((c.den : Int) * (d.den : Int)) := by
    rw [Int.mul_assoc, Int.mul_left_comm (d.den : Int) (a.den : Int),
        Int.mul_comm (d.den : Int) (c.den : Int), ← Int.mul_assoc]
  have e3 : c.num * (a.den : Int) * ((b.den : Int) * (d.den : Int)) =
            c.num * (d.den : Int) * ((a.den : Int) * (b.den : Int)) := by
    rw [Int.mul_assoc, Int.mul_comm (b.den : Int) (d.den : Int),
        Int.mul_left_comm (a.den : Int) (d.den : Int), ← Int.mul_assoc]
  have e4 : d.num * (b.den : Int) * ((a.den : Int) * (c.den : Int)) =
            d.num * (c.den : Int) * ((a.den : Int) * (b.den : Int)) := by
    rw [Int.mul_assoc, Int.mul_comm (a.den : Int) (c.den : Int),
        Int.mul_left_comm (b.den : Int) (c.den : Int), Int.mul_comm (b.den : Int) (a.den : Int), ← Int.mul_assoc]
  omega

theorem add_sub_add_eqv (a1 b1 a0 b0 : Q) :
    eqv (sub (add a1 b1) (add a0 b0)) (add (sub a1 a0) (sub b1 b0)) := by
  unfold eqv add sub
  simp only [Int.natCast_mul, Int.add_mul, Int.sub_mul]
  have e1 : a1.num * (b1.den : Int) * ((a0.den : Int) * (b0.den : Int)) *
            ((a1.den : Int) * (a0.den : Int) * ((b1.den : Int) * (b0.den : Int))) =
            a1.num * (a0.den : Int) * ((b1.den : Int) * (b0.den : Int)) *
            ((a1.den : Int) * (b1.den : Int) * ((a0.den : Int) * (b0.den : Int))) := by
    ac_rfl
  have e2 : b1.num * (a1.den : Int) * ((a0.den : Int) * (b0.den : Int)) *
            ((a1.den : Int) * (a0.den : Int) * ((b1.den : Int) * (b0.den : Int))) =
            b1.num * (b0.den : Int) * ((a1.den : Int) * (a0.den : Int)) *
            ((a1.den : Int) * (b1.den : Int) * ((a0.den : Int) * (b0.den : Int))) := by
    ac_rfl
  have e3 : a0.num * (b0.den : Int) * ((a1.den : Int) * (b1.den : Int)) *
            ((a1.den : Int) * (a0.den : Int) * ((b1.den : Int) * (b0.den : Int))) =
            a0.num * (a1.den : Int) * ((b1.den : Int) * (b0.den : Int)) *
            ((a1.den : Int) * (b1.den : Int) * ((a0.den : Int) * (b0.den : Int))) := by
    ac_rfl
  have e4 : b0.num * (a0.den : Int) * ((a1.den : Int) * (b1.den : Int)) *
            ((a1.den : Int) * (a0.den : Int) * ((b1.den : Int) * (b0.den : Int))) =
            b0.num * (b1.den : Int) * ((a1.den : Int) * (a0.den : Int)) *
            ((a1.den : Int) * (b1.den : Int) * ((a0.den : Int) * (b0.den : Int))) := by
    ac_rfl
  omega

end Q

/-! ## Section 1 (Group 1): Finite-Depth Orthogonal Kinetic Proofreading (`m*`) & Correlated-Channel Ceiling -/

/-- Exact effective trial count `N_eff(m, rho) = m / (1 + (m - 1) * rho)` for `rho >= 0`. -/
def neff (m : Nat) (rho : Q) (_hnn : 0 ≤ rho.num) : Q :=
  ⟨(m : Int) * (rho.den : Int), rho.den + (m - 1) * rho.num.toNat, by
    have := rho.den_pos
    omega⟩

/-- **G1.1 (Exact Correlated Ceiling):** For all `m >= 1` and `rho in (0, 1]`,
`N_eff(m, rho) <= 1 / rho`. -/
theorem t_g1_neff_le_inv_rho (m : Nat) (hm : 1 ≤ m) (rho : Q)
    (hpos : 0 < rho.num) (hle1 : rho.num ≤ (rho.den : Int)) :
    Q.le (neff m rho (by omega)) (Q.invPos rho hpos) := by
  unfold Q.le neff Q.invPos
  have hto : ((rho.num.toNat : Nat) : Int) = rho.num := by omega
  have hm1 : (((m - 1 : Nat) : Int)) = (m : Int) - 1 := by omega
  simp only [Int.natCast_add, Int.natCast_mul, hto, hm1]
  have hd : (0 : Int) < (rho.den : Int) := Q.den_int_pos rho
  have hstep : (m : Int) * rho.num ≤ (rho.den : Int) + ((m : Int) - 1) * rho.num := by
    have he : ((m : Int) - 1) * rho.num = (m : Int) * rho.num - rho.num := by
      rw [Int.sub_mul, Int.one_mul]
    omega
  have hmul := int_mul_le_mul_left hstep (by omega : (0 : Int) ≤ (rho.den : Int))
  have e1 : (rho.den : Int) * ((m : Int) * rho.num) = (m : Int) * (rho.den : Int) * rho.num := by ac_rfl
  omega

/-- **G1.2 (Strict Correlated Ceiling for `rho < 1`):** For all `m >= 1` and `rho in (0, 1)`,
`N_eff(m, rho) < 1 / rho` strictly; same-channel repetition can never reach `1 / rho`. -/
theorem t_g1_neff_lt_inv_rho_strict (m : Nat) (hm : 1 ≤ m) (rho : Q)
    (hpos : 0 < rho.num) (hlt1 : rho.num < (rho.den : Int)) :
    Q.lt (neff m rho (by omega)) (Q.invPos rho hpos) := by
  unfold Q.lt neff Q.invPos
  have hto : ((rho.num.toNat : Nat) : Int) = rho.num := by omega
  have hm1 : (((m - 1 : Nat) : Int)) = (m : Int) - 1 := by omega
  simp only [Int.natCast_add, Int.natCast_mul, hto, hm1]
  have hd : (0 : Int) < (rho.den : Int) := Q.den_int_pos rho
  have hstep : (m : Int) * rho.num < (rho.den : Int) + ((m : Int) - 1) * rho.num := by
    have he : ((m : Int) - 1) * rho.num = (m : Int) * rho.num - rho.num := by
      rw [Int.sub_mul, Int.one_mul]
    omega
  have hmul := int_mul_lt_mul_left hstep hd
  have e1 : (rho.den : Int) * ((m : Int) * rho.num) = (m : Int) * (rho.den : Int) * rho.num := by ac_rfl
  omega

/-- **G1.3 (Exact Saturation at `rho = 1`):** Perfectly correlated repetition (`rho = 1`)
yields `N_eff(m, 1) = 1` for every `m >= 1`. -/
theorem t_g1_neff_sat_at_one (m : Nat) (hm : 1 ≤ m) (rho : Q)
    (heq1 : rho.num = (rho.den : Int)) :
    Q.eqv (neff m rho (by have := Q.den_int_pos rho; omega)) Q.one := by
  unfold Q.eqv neff Q.one Q.ofInt
  have hd := Q.den_int_pos rho
  have hto : ((rho.num.toNat : Nat) : Int) = (rho.den : Int) := by omega
  have hm1 : (((m - 1 : Nat) : Int)) = (m : Int) - 1 := by omega
  simp only [Int.natCast_add, Int.natCast_mul, hto, hm1, Int.natCast_one, Int.mul_one, Int.one_mul]
  have he : ((m : Int) - 1) * (rho.den : Int) = (m : Int) * (rho.den : Int) - (rho.den : Int) := by
    rw [Int.sub_mul, Int.one_mul]
  omega

/-- **G1.4 (Orthogonal Identity at `rho = 0`):** Independent stages (`rho = 0`) yield `N_eff(m, 0) = m`. -/
theorem t_g1_neff_orthogonal_id (m : Nat) (rho : Q) (hz : rho.num = 0) :
    Q.eqv (neff m rho (by omega)) (Q.ofNat m) := by
  unfold Q.eqv neff Q.ofNat
  have hto : rho.num.toNat = 0 := by omega
  simp only [hto, Nat.mul_zero, Nat.add_zero, Int.natCast_one, Int.mul_one]

/-- **G1.5 (Strict Monotonicity in `m` for `rho < 1`):** Adding a stage strictly increases `N_eff`
whenever `rho < 1`. -/
theorem t_g1_neff_strict_mono_m (m : Nat) (hm : 1 ≤ m) (rho : Q)
    (hnn : 0 ≤ rho.num) (hlt1 : rho.num < (rho.den : Int)) :
    Q.lt (neff m rho hnn) (neff (m + 1) rho hnn) := by
  unfold Q.lt neff
  have hd : (0 : Int) < (rho.den : Int) := Q.den_int_pos rho
  have hto : ((rho.num.toNat : Nat) : Int) = rho.num := by omega
  have hm1 : (((m - 1 : Nat) : Int)) = (m : Int) - 1 := by omega
  have hm0 : (((m + 1 - 1 : Nat) : Int)) = (m : Int) := by omega
  simp only [Int.natCast_add, Int.natCast_mul, Int.natCast_one, hto, hm1, hm0]
  have hbase : (m : Int) * ((rho.den : Int) + (m : Int) * rho.num) <
               ((m : Int) + 1) * ((rho.den : Int) + ((m : Int) - 1) * rho.num) := by
    have eL : (m : Int) * ((rho.den : Int) + (m : Int) * rho.num) =
              (m : Int) * (rho.den : Int) + (m : Int) * (m : Int) * rho.num := by
      rw [Int.mul_add, Int.mul_assoc]
    have eR : ((m : Int) + 1) * ((rho.den : Int) + ((m : Int) - 1) * rho.num) =
              (m : Int) * (rho.den : Int) + (rho.den : Int) + (m : Int) * (m : Int) * rho.num - rho.num := by
      rw [Int.add_mul, Int.one_mul, Int.mul_add, Int.sub_mul, Int.one_mul, Int.mul_sub, Int.mul_assoc]
      omega
    omega
  have hmul := int_mul_lt_mul_left hbase hd
  have e1 : (rho.den : Int) * ((m : Int) * ((rho.den : Int) + (m : Int) * rho.num)) =
            (m : Int) * (rho.den : Int) * ((rho.den : Int) + (m : Int) * rho.num) := by ac_rfl
  have e2 : (rho.den : Int) * (((m : Int) + 1) * ((rho.den : Int) + ((m : Int) - 1) * rho.num)) =
            ((m : Int) + 1) * (rho.den : Int) * ((rho.den : Int) + ((m : Int) - 1) * rho.num) := by ac_rfl
  omega

/-- **G1.6 (Strict Antitonicity in `rho` for `m >= 2`):** Higher inter-stage correlation
strictly lowers `N_eff`. -/
theorem t_g1_neff_strict_anti_rho (m : Nat) (hm : 2 ≤ m) (rho1 rho2 : Q)
    (hnn1 : 0 ≤ rho1.num) (hnn2 : 0 ≤ rho2.num) (hlt : Q.lt rho1 rho2) :
    Q.lt (neff m rho2 hnn2) (neff m rho1 hnn1) := by
  unfold Q.lt neff at *
  have hto1 : ((rho1.num.toNat : Nat) : Int) = rho1.num := by omega
  have hto2 : ((rho2.num.toNat : Nat) : Int) = rho2.num := by omega
  have hm1 : (((m - 1 : Nat) : Int)) = (m : Int) - 1 := by omega
  simp only [Int.natCast_add, Int.natCast_mul, hto1, hto2, hm1, Int.mul_add]
  have hfac : (0 : Int) < (m : Int) * ((m : Int) - 1) := Int.mul_pos (by omega) (by omega)
  have hmul := int_mul_lt_mul_left hlt hfac
  have e0 : (m : Int) * (rho2.den : Int) * (rho1.den : Int) = (m : Int) * (rho1.den : Int) * (rho2.den : Int) := by ac_rfl
  have e1 : (m : Int) * (rho2.den : Int) * (((m : Int) - 1) * rho1.num) =
            (m : Int) * ((m : Int) - 1) * (rho1.num * (rho2.den : Int)) := by ac_rfl
  have e2 : (m : Int) * (rho1.den : Int) * (((m : Int) - 1) * rho2.num) =
            (m : Int) * ((m : Int) - 1) * (rho2.num * (rho1.den : Int)) := by ac_rfl
  omega

/-- **G1.7 (Orthogonal Geometric Leak Decay):** For `0 < eps < 1`, `eps^(m+1) < eps^m` strictly. -/
theorem t_g1_geom_leak_strict_decay (eps : Q) (hpos : 0 < eps.num) (hlt1 : eps.num < (eps.den : Int)) (m : Nat) :
    Q.lt (Q.pow eps (m + 1)) (Q.pow eps m) := by
  unfold Q.lt
  rw [Q.pow_num, Q.pow_den, Q.pow_num, Q.pow_den, Int.pow_succ, Nat.pow_succ, Int.natCast_mul]
  have h1 : 0 < eps.num ^ m := int_pow_pos hpos m
  have h2 : 0 < ((eps.den ^ m : Nat) : Int) := by
    have := nat_pow_pos eps.den_pos m
    omega
  have hfac : 0 < (eps.num ^ m) * ((eps.den ^ m : Nat) : Int) := Int.mul_pos h1 h2
  have hmul := int_mul_lt_mul_left hlt1 hfac
  have e1 : eps.num ^ m * eps.num * ((eps.den ^ m : Nat) : Int) =
            (eps.num ^ m * ((eps.den ^ m : Nat) : Int)) * eps.num := by ac_rfl
  have e2 : eps.num ^ m * (((eps.den ^ m : Nat) : Int) * (eps.den : Int)) =
            (eps.num ^ m * ((eps.den ^ m : Nat) : Int)) * (eps.den : Int) := by ac_rfl
  omega

/-- **G1.8 (Linear Stage Compute Cost):** For `c > 0`, `m * c < (m + 1) * c` with exact increment `c`. -/
theorem t_g1_stage_cost_strict_linear (cStage : Q) (hc : 0 < cStage.num) (m : Nat) :
    Q.lt (Q.mul (Q.ofNat m) cStage) (Q.mul (Q.ofNat (m + 1)) cStage) ∧
    Q.eqv (Q.sub (Q.mul (Q.ofNat (m + 1)) cStage) (Q.mul (Q.ofNat m) cStage)) cStage := by
  constructor
  · unfold Q.lt Q.mul Q.ofNat
    simp only [Nat.one_mul]
    have hstep : (m : Int) * cStage.num < ((m + 1 : Nat) : Int) * cStage.num := by
      have hcast : ((m + 1 : Nat) : Int) = (m : Int) + 1 := by omega
      rw [hcast, Int.add_mul, Int.one_mul]
      omega
    exact int_mul_lt_mul_right hstep (Q.den_int_pos cStage)
  · unfold Q.eqv Q.sub Q.mul Q.ofNat
    simp only [Nat.one_mul, Int.natCast_mul]
    have hcast : ((m + 1 : Nat) : Int) = (m : Int) + 1 := by omega
    rw [hcast, Int.add_mul, Int.one_mul, Int.add_mul]
    have e1 : (m : Int) * cStage.num * (cStage.den : Int) + cStage.num * (cStage.den : Int) -
              (m : Int) * cStage.num * (cStage.den : Int) = cStage.num * (cStage.den : Int) := by omega
    rw [e1]
    ac_rfl

/-- Cumulative false-discard cost across `m` verification stages. -/
def cumAlpha (alpha : Nat → Q) : Nat → Q
  | 0 => Q.zero
  | m + 1 => Q.add (cumAlpha alpha m) (alpha m)

/-- Total kinetic proofreading loss at orthogonal verification depth `m`:
`L(m) = L_err * eps^m + sum_{j=0}^{m-1} alpha(j) + m * c`. -/
def kpLoss (lErr eps : Q) (alpha : Nat → Q) (cStage : Q) (m : Nat) : Q :=
  Q.add (Q.mul lErr (Q.pow eps m)) (Q.add (cumAlpha alpha m) (Q.mul (Q.ofNat m) cStage))

/-- Exact one-step loss difference `L(m + 1) - L(m)`. -/
def kpDelta (lErr eps : Q) (alpha : Nat → Q) (cStage : Q) (m : Nat) : Q :=
  Q.sub (kpLoss lErr eps alpha cStage (m + 1)) (kpLoss lErr eps alpha cStage m)

/-- Closed-form marginal loss `alpha(m) + c - L_err * (1 - eps) * eps^m`. -/
def kpMarginal (lErr eps : Q) (alpha : Nat → Q) (cStage : Q) (m : Nat) : Q :=
  Q.sub (Q.add (alpha m) cStage) (Q.mul (Q.mul lErr (Q.sub Q.one eps)) (Q.pow eps m))

/-- **G1.9 (Exact Marginal Loss Rule):** `L(m + 1) - L(m) = alpha(m) + c - L_err * (1 - eps) * eps^m`. -/
theorem t_g1_marginal_loss_exact (lErr eps : Q) (alpha : Nat → Q) (cStage : Q) (m : Nat) :
    Q.eqv (kpDelta lErr eps alpha cStage m) (kpMarginal lErr eps alpha cStage m) := by
  unfold kpDelta kpLoss kpMarginal
  have hca : cumAlpha alpha (m + 1) = Q.add (cumAlpha alpha m) (alpha m) := rfl
  rw [hca]
  have hsplit := Q.add_sub_add_eqv
    (Q.mul lErr (Q.pow eps (m + 1)))
    (Q.add (Q.add (cumAlpha alpha m) (alpha m)) (Q.mul (Q.ofNat (m + 1)) cStage))
    (Q.mul lErr (Q.pow eps m))
    (Q.add (cumAlpha alpha m) (Q.mul (Q.ofNat m) cStage))
  have hcost : Q.eqv
      (Q.sub (Q.add (Q.add (cumAlpha alpha m) (alpha m)) (Q.mul (Q.ofNat (m + 1)) cStage))
             (Q.add (cumAlpha alpha m) (Q.mul (Q.ofNat m) cStage)))
      (Q.add (alpha m) cStage) := by
    have hs := Q.add_sub_add_eqv
      (Q.add (cumAlpha alpha m) (alpha m)) (Q.mul (Q.ofNat (m + 1)) cStage)
      (cumAlpha alpha m) (Q.mul (Q.ofNat m) cStage)
    have ha : Q.eqv (Q.sub (Q.add (cumAlpha alpha m) (alpha m)) (cumAlpha alpha m)) (alpha m) := by
      unfold Q.eqv Q.sub Q.add
      dsimp only
      simp only [Int.natCast_mul, Int.add_mul, Int.sub_mul]
      have e1 : (cumAlpha alpha m).num * ((alpha m).den : Int) * ((cumAlpha alpha m).den : Int) * ((alpha m).den : Int) =
                (cumAlpha alpha m).num * (((cumAlpha alpha m).den : Int) * ((alpha m).den : Int)) * ((alpha m).den : Int) := by ac_rfl
      have e2 : (alpha m).num * ((cumAlpha alpha m).den : Int) * ((cumAlpha alpha m).den : Int) * ((alpha m).den : Int) =
                (alpha m).num * (((cumAlpha alpha m).den : Int) * ((alpha m).den : Int) * ((cumAlpha alpha m).den : Int)) := by ac_rfl
      omega
    have hc : Q.eqv (Q.sub (Q.mul (Q.ofNat (m + 1)) cStage) (Q.mul (Q.ofNat m) cStage)) cStage := by
      unfold Q.eqv Q.sub Q.mul Q.ofNat
      dsimp only
      simp only [Nat.one_mul, Int.natCast_mul]
      have hcast : ((m + 1 : Nat) : Int) = (m : Int) + 1 := by omega
      rw [hcast, Int.add_mul, Int.one_mul, Int.add_mul]
      have e1 : (m : Int) * cStage.num * (cStage.den : Int) + cStage.num * (cStage.den : Int) -
                (m : Int) * cStage.num * (cStage.den : Int) = cStage.num * (cStage.den : Int) := by omega
      rw [e1]
      ac_rfl
    exact Q.eqv_trans hs (Q.add_eqv_add ha hc)
  have hleak : Q.eqv
      (Q.sub (Q.mul lErr (Q.pow eps (m + 1))) (Q.mul lErr (Q.pow eps m)))
      (Q.neg (Q.mul (Q.mul lErr (Q.sub Q.one eps)) (Q.pow eps m))) := by
    unfold Q.eqv Q.sub Q.mul Q.neg Q.one Q.ofInt
    dsimp only
    rw [Q.pow_num, Q.pow_den, Q.pow_num, Q.pow_den, Int.pow_succ, Nat.pow_succ]
    simp only [Int.natCast_mul, Nat.one_mul, Int.one_mul, Int.natCast_one, Int.mul_one, Int.sub_mul, Int.mul_sub, Int.neg_mul]
    have e1 : lErr.num * (eps.num ^ m * eps.num) * (lErr.den * ((eps.den ^ m : Nat) : Int)) *
              (lErr.den * (eps.den : Int) * ((eps.den ^ m : Nat) : Int)) =
              lErr.num * eps.num * eps.num ^ m *
              (lErr.den * ((eps.den ^ m : Nat) : Int) * (lErr.den * (eps.den : Int) * ((eps.den ^ m : Nat) : Int))) := by ac_rfl
    have e2 : lErr.num * eps.num ^ m * (lErr.den * (((eps.den ^ m : Nat) : Int) * (eps.den : Int))) *
              (lErr.den * (eps.den : Int) * ((eps.den ^ m : Nat) : Int)) =
              lErr.num * (eps.den : Int) * eps.num ^ m *
              (lErr.den * ((eps.den ^ m : Nat) : Int) * (lErr.den * (eps.den : Int) * ((eps.den ^ m : Nat) : Int))) := by ac_rfl
    have e3 : lErr.num * (eps.den : Int) * eps.num ^ m *
              (lErr.den * (((eps.den ^ m : Nat) : Int) * (eps.den : Int)) * (lErr.den * ((eps.den ^ m : Nat) : Int))) =
              lErr.num * (eps.den : Int) * eps.num ^ m *
              (lErr.den * ((eps.den ^ m : Nat) : Int) * (lErr.den * (eps.den : Int) * ((eps.den ^ m : Nat) : Int))) := by ac_rfl
    have e4 : lErr.num * eps.num * eps.num ^ m *
              (lErr.den * (((eps.den ^ m : Nat) : Int) * (eps.den : Int)) * (lErr.den * ((eps.den ^ m : Nat) : Int))) =
              lErr.num * eps.num * eps.num ^ m *
              (lErr.den * ((eps.den ^ m : Nat) : Int) * (lErr.den * (eps.den : Int) * ((eps.den ^ m : Nat) : Int))) := by ac_rfl
    omega
  have hcomb := Q.eqv_trans hsplit (Q.add_eqv_add hleak hcost)
  have hneg_add : ∀ x y : Q, Q.eqv (Q.add (Q.neg x) y) (Q.sub y x) := by
    intro x y
    unfold Q.eqv Q.add Q.neg Q.sub
    dsimp only
    simp only [Int.natCast_mul, Int.add_mul, Int.sub_mul, Int.neg_mul]
    have e1 : x.num * (y.den : Int) * ((y.den : Int) * (x.den : Int)) =
              x.num * (y.den : Int) * ((x.den : Int) * (y.den : Int)) := by ac_rfl
    have e2 : y.num * (x.den : Int) * ((y.den : Int) * (x.den : Int)) =
              y.num * (x.den : Int) * ((x.den : Int) * (y.den : Int)) := by ac_rfl
    omega
  exact Q.eqv_trans hcomb (hneg_add _ _)

/-- **G1.10 (Strict Discrete Convexity):** Under nondecreasing false-discard marginal cost
`alpha(m) <= alpha(m + 1)`, marginal loss `kpMarginal` is strictly increasing in `m`. -/
theorem t_g1_marginal_strict_increasing (lErr eps : Q) (alpha : Nat → Q) (cStage : Q)
    (hl : 0 < lErr.num) (hePos : 0 < eps.num) (heLt1 : eps.num < (eps.den : Int))
    (hAlphaMono : ∀ m, Q.le (alpha m) (alpha (m + 1))) (m : Nat) :
    Q.lt (kpMarginal lErr eps alpha cStage m) (kpMarginal lErr eps alpha cStage (m + 1)) := by
  unfold kpMarginal
  have hcostLe : Q.le (Q.add (alpha m) cStage) (Q.add (alpha (m + 1)) cStage) := by
    have ha := hAlphaMono m
    unfold Q.le Q.add at *
    dsimp only at *
    simp only [Int.natCast_mul, Int.add_mul]
    have hcNn : (0 : Int) ≤ (cStage.den : Int) := Int.le_of_lt (Q.den_int_pos cStage)
    have hmul := int_mul_le_mul_right ha (Int.mul_nonneg hcNn hcNn)
    have e1 : (alpha m).num * (cStage.den : Int) * (((alpha (m + 1)).den : Int) * (cStage.den : Int)) =
              (alpha m).num * ((alpha (m + 1)).den : Int) * ((cStage.den : Int) * (cStage.den : Int)) := by ac_rfl
    have e2 : (alpha (m + 1)).num * (cStage.den : Int) * (((alpha m).den : Int) * (cStage.den : Int)) =
              (alpha (m + 1)).num * ((alpha m).den : Int) * ((cStage.den : Int) * (cStage.den : Int)) := by ac_rfl
    have e3 : cStage.num * ((alpha m).den : Int) * (((alpha (m + 1)).den : Int) * (cStage.den : Int)) =
              cStage.num * ((alpha (m + 1)).den : Int) * (((alpha m).den : Int) * (cStage.den : Int)) := by ac_rfl
    omega
  have hCoeffPos : 0 < (Q.mul lErr (Q.sub Q.one eps)).num := by
    unfold Q.mul Q.sub Q.one Q.ofInt
    dsimp only
    simp only [Int.one_mul, Int.natCast_one, Int.mul_one]
    exact Int.mul_pos hl (by omega)
  have hDecay := t_g1_geom_leak_strict_decay eps hePos heLt1 m
  have hGainLt := Q.mul_lt_mul_pos_left hDecay hCoeffPos
  exact Q.sub_lt_sub_of_le_of_lt hcostLe hGainLt

/-- Constructive Bernoulli lower bound on `Nat` (zero `Classical.choice`):
for `1 <= en` and `en < ed`, `en * ed^m >= en^(m+1) + m * en^m * (ed - en)`. -/
private theorem nat_bernoulli_scaled (en ed : Nat) (hge : en ≤ ed) :
    ∀ m : Nat, en ^ (m + 1) + m * en ^ m * (ed - en) ≤ en * ed ^ m
  | 0 => by simp
  | m + 1 => by
      have ih := nat_bernoulli_scaled en ed hge m
      have hmul : (en ^ (m + 1) + m * en ^ m * (ed - en)) * ed ≤ (en * ed ^ m) * ed :=
        Nat.mul_le_mul_right ed ih
      have hdecomp : en + (ed - en) = ed := Nat.add_sub_of_le hge
      have ht1 : en ^ (m + 1) * ed = en ^ (m + 1 + 1) + en ^ (m + 1) * (ed - en) := by
        calc en ^ (m + 1) * ed
          _ = en ^ (m + 1) * (en + (ed - en)) := by rw [hdecomp]
          _ = en ^ (m + 1) * en + en ^ (m + 1) * (ed - en) := Nat.mul_add _ _ _
          _ = en ^ (m + 1 + 1) + en ^ (m + 1) * (ed - en) := by rw [← Nat.pow_succ]
      have ht2 : m * en ^ (m + 1) * (ed - en) ≤ m * en ^ m * (ed - en) * ed := by
        have hstep : m * en ^ m * (ed - en) * en ≤ m * en ^ m * (ed - en) * ed :=
          Nat.mul_le_mul_left _ hge
        have heq : m * en ^ (m + 1) * (ed - en) = m * en ^ m * (ed - en) * en := by
          rw [Nat.pow_succ]
          ac_rfl
        omega
      have ht3 : (m + 1) * en ^ (m + 1) * (ed - en) = en ^ (m + 1) * (ed - en) + m * en ^ (m + 1) * (ed - en) := by
        rw [Nat.add_mul, Nat.one_mul, Nat.add_mul]
        omega
      have hL : (en ^ (m + 1) + m * en ^ m * (ed - en)) * ed =
                en ^ (m + 1) * ed + m * en ^ m * (ed - en) * ed := Nat.add_mul _ _ _
      have hR : (en * ed ^ m) * ed = en * ed ^ (m + 1) := by
        rw [Nat.pow_succ, Nat.mul_assoc]
      omega

/-- Explicit constructive upper bound `mBound` beyond which marginal loss is guaranteed strictly positive. -/
def kpDepthBound (lErr eps cStage : Q) : Nat :=
  lErr.num.toNat * cStage.den * eps.num.toNat

/-- Helper: for every `m >= kpDepthBound`, `kpMarginal m > 0`. -/
theorem t_g1_marginal_pos_from_bound (lErr eps : Q) (alpha : Nat → Q) (cStage : Q)
    (hl : 0 < lErr.num) (hePos : 0 < eps.num) (heLt1 : eps.num < (eps.den : Int))
    (hc : 0 < cStage.num) (hAlphaNn : ∀ m, 0 ≤ (alpha m).num)
    (m : Nat) (hm : kpDepthBound lErr eps cStage ≤ m) :
    Q.lt Q.zero (kpMarginal lErr eps alpha cStage m) := by
  have hGainLtC : Q.lt (Q.mul (Q.mul lErr (Q.sub Q.one eps)) (Q.pow eps m)) cStage := by
    unfold Q.lt Q.mul Q.sub Q.one Q.ofInt
    dsimp only
    rw [Q.pow_num, Q.pow_den]
    simp only [Int.one_mul, Int.natCast_one, Int.mul_one, Nat.one_mul, Int.natCast_mul]
    let en : Nat := eps.num.toNat
    let ed : Nat := eps.den
    let ln : Nat := lErr.num.toNat
    let cn : Nat := cStage.num.toNat
    have hen_eq : (en : Int) = eps.num := by omega
    have hln_eq : (ln : Int) = lErr.num := by omega
    have hcn_eq : (cn : Int) = cStage.num := by omega
    have hgap_eq : ((ed - en : Nat) : Int) = (ed : Int) - (en : Int) := by omega
    have hen_pos : 0 < en := by omega
    have hcn_pos : 0 < cn := by omega
    have hbern := nat_bernoulli_scaled en ed (by omega) m
    have hpow_pos : 0 < en ^ (m + 1) := nat_pow_pos hen_pos (m + 1)
    have hstrict : m * en ^ m * (ed - en) < en * ed ^ m := by omega
    have hcoef_ge1 : 1 ≤ cn * lErr.den * ed :=
      Nat.mul_pos (Nat.mul_pos hcn_pos lErr.den_pos) eps.den_pos
    have hbound : ln * cStage.den * en ≤ cn * lErr.den * ed * m := by
      have hm_le : ln * cStage.den * en ≤ m := hm
      have h1 : m ≤ cn * lErr.den * ed * m := by
        have := Nat.mul_le_mul_right m hcoef_ge1
        omega
      omega
    have hnat_le : (ln * cStage.den * en) * (en ^ m * (ed - en)) ≤
                   (cn * lErr.den * ed * m) * (en ^ m * (ed - en)) :=
      Nat.mul_le_mul_right _ hbound
    have hnat_lt : (cn * lErr.den * ed) * (m * en ^ m * (ed - en)) <
                   (cn * lErr.den * ed) * (en * ed ^ m) :=
      Nat.mul_lt_mul_of_pos_left hstrict (by omega)
    have hnat_comb : (ln * (ed - en) * en ^ m * cStage.den) * en <
                     (cn * (lErr.den * ed * ed ^ m)) * en := by
      have eL : (ln * (ed - en) * en ^ m * cStage.den) * en =
                (ln * cStage.den * en) * (en ^ m * (ed - en)) := by ac_rfl
      have eM : (cn * lErr.den * ed * m) * (en ^ m * (ed - en)) =
                (cn * lErr.den * ed) * (m * en ^ m * (ed - en)) := by ac_rfl
      have eR : (cn * (lErr.den * ed * ed ^ m)) * en =
                (cn * lErr.den * ed) * (en * ed ^ m) := by ac_rfl
      omega
    have hnat_cancel : ln * (ed - en) * en ^ m * cStage.den < cn * (lErr.den * ed * ed ^ m) :=
      nat_lt_of_mul_lt_mul_right hnat_comb
    have hint_lt : ((ln * (ed - en) * en ^ m * cStage.den : Nat) : Int) <
                   ((cn * (lErr.den * ed * ed ^ m) : Nat) : Int) := by omega
    simp only [Int.natCast_mul, int_ofNat_pow, hln_eq, hcn_eq, hgap_eq, hen_eq] at hint_lt
    exact hint_lt
  have hCLeCost : Q.le cStage (Q.add (alpha m) cStage) := by
    unfold Q.le Q.add
    dsimp only
    simp only [Int.natCast_mul, Int.add_mul]
    have ha := hAlphaNn m
    have hcNn : (0 : Int) ≤ (cStage.den : Int) := Int.le_of_lt (Q.den_int_pos cStage)
    have hterm : 0 ≤ (alpha m).num * (cStage.den : Int) * (cStage.den : Int) :=
      Int.mul_nonneg (Int.mul_nonneg ha hcNn) hcNn
    have e1 : cStage.num * (((alpha m).den : Int) * (cStage.den : Int)) =
              cStage.num * ((alpha m).den : Int) * (cStage.den : Int) := by ac_rfl
    omega
  have hGainLtCost := Q.lt_of_lt_of_le hGainLtC hCLeCost
  exact (Q.lt_iff_sub_pos _ _).mp hGainLtCost

/-- Constructive search for the smallest index `<= n` satisfying decidable predicate `P`. -/
def findFirstPos (P : Nat → Bool) : Nat → Nat
  | 0 => 0
  | n + 1 =>
    let k := findFirstPos P n
    if P k then k else n + 1

private theorem findFirstPos_spec (P : Nat → Bool) :
    ∀ n : Nat,
      findFirstPos P n ≤ n ∧
      (∀ j : Nat, j < findFirstPos P n → P j = false) ∧
      (∀ i : Nat, i ≤ n → P i = true → P (findFirstPos P n) = true)
  | 0 => by
      simp only [findFirstPos]
      refine ⟨Nat.le_refl 0, ?_, ?_⟩
      · intro j hj; omega
      · intro i hi hpi
        have h0 : i = 0 := by omega
        subst h0
        exact hpi
  | n + 1 => by
      have ⟨hk_le, hk_min, hk_hit⟩ := findFirstPos_spec P n
      simp only [findFirstPos]
      cases hpk : P (findFirstPos P n) with
      | true =>
        simp only [ite_true]
        refine ⟨by omega, hk_min, fun _ _ _ => hpk⟩
      | false =>
        simp only [Bool.false_eq_true, ite_false]
        refine ⟨Nat.le_refl (n + 1), ?_, ?_⟩
        · intro j hj
          cases hpj : P j with
          | false => rfl
          | true =>
            have hcontra := hk_hit j (by omega) hpj
            rw [hcontra] at hpk
            contradiction
        · intro i hi hpi
          if hin : i ≤ n then
            have hcontra := hk_hit i hin hpi
            rw [hcontra] at hpk
            contradiction
          else
            have hieq : i = n + 1 := by omega
            subst hieq
            exact hpi

/-- Constructive minimal optimal depth `m*` where marginal loss first turns strictly positive. -/
def kpOptimalDepth (lErr eps : Q) (alpha : Nat → Q) (cStage : Q) : Nat :=
  findFirstPos (fun k => decide (Q.lt Q.zero (kpMarginal lErr eps alpha cStage k))) (kpDepthBound lErr eps cStage)

private theorem kpMarginal_strict_mono_ge (lErr eps : Q) (alpha : Nat → Q) (cStage : Q)
    (hl : 0 < lErr.num) (hePos : 0 < eps.num) (heLt1 : eps.num < (eps.den : Int))
    (hAlphaMono : ∀ m, Q.le (alpha m) (alpha (m + 1))) :
    ∀ a b : Nat, a < b → Q.lt (kpMarginal lErr eps alpha cStage a) (kpMarginal lErr eps alpha cStage b) := by
  intro a b hab
  induction b with
  | zero => omega
  | succ k ih =>
    have hstep := t_g1_marginal_strict_increasing lErr eps alpha cStage hl hePos heLt1 hAlphaMono k
    if hak : a = k then
      subst hak
      exact hstep
    else
      exact Q.lt_trans (ih (by omega)) hstep

private theorem kpLoss_step_lt_of_marginal_pos (lErr eps : Q) (alpha : Nat → Q) (cStage : Q) (m : Nat)
    (hpos : Q.lt Q.zero (kpMarginal lErr eps alpha cStage m)) :
    Q.lt (kpLoss lErr eps alpha cStage m) (kpLoss lErr eps alpha cStage (m + 1)) := by
  have heq := Q.eqv_symm (t_g1_marginal_loss_exact lErr eps alpha cStage m)
  have hdelta : Q.lt Q.zero (kpDelta lErr eps alpha cStage m) := Q.lt_of_eqv_right heq hpos
  exact (Q.lt_iff_sub_pos _ _).mpr hdelta

private theorem kpLoss_step_gt_of_marginal_neg (lErr eps : Q) (alpha : Nat → Q) (cStage : Q) (m : Nat)
    (hneg : Q.lt (kpMarginal lErr eps alpha cStage m) Q.zero) :
    Q.lt (kpLoss lErr eps alpha cStage (m + 1)) (kpLoss lErr eps alpha cStage m) := by
  have heq := Q.eqv_symm (t_g1_marginal_loss_exact lErr eps alpha cStage m)
  have hdelta : Q.lt (kpDelta lErr eps alpha cStage m) Q.zero := Q.lt_of_eqv_left heq hneg
  unfold kpDelta Q.lt Q.sub Q.zero Q.ofInt at hdelta
  unfold Q.lt
  simp only [Int.natCast_one, Int.mul_one, Int.zero_mul] at hdelta
  omega

private theorem kpLoss_step_ge_of_marginal_nonpos (lErr eps : Q) (alpha : Nat → Q) (cStage : Q) (m : Nat)
    (hnp : Q.le (kpMarginal lErr eps alpha cStage m) Q.zero) :
    Q.le (kpLoss lErr eps alpha cStage (m + 1)) (kpLoss lErr eps alpha cStage m) := by
  have heq := Q.eqv_symm (t_g1_marginal_loss_exact lErr eps alpha cStage m)
  have hdelta : Q.le (kpDelta lErr eps alpha cStage m) Q.zero := Q.le_of_eqv_left heq hnp
  unfold kpDelta Q.le Q.sub Q.zero Q.ofInt at hdelta
  unfold Q.le
  simp only [Int.natCast_one, Int.mul_one, Int.zero_mul] at hdelta
  omega

private theorem kpLoss_chain_lt_right (f : Nat → Q) (a : Nat)
    (hstep : ∀ k, a ≤ k → Q.lt (f k) (f (k + 1))) :
    ∀ b : Nat, a < b → Q.lt (f a) (f b) := by
  intro b hab
  induction b with
  | zero => omega
  | succ k ih =>
    if hak : a = k then
      subst hak
      exact hstep a (Nat.le_refl a)
    else
      exact Q.lt_trans (ih (by omega)) (hstep k (by omega))

private theorem kpLoss_chain_lt_left (f : Nat → Q) (b : Nat)
    (hstep : ∀ k, k < b → Q.lt (f (k + 1)) (f k)) :
    ∀ d : Nat, d < b → Q.lt (f b) (f d) := by
  intro d hd
  have haux : ∀ k : Nat, k ≤ b - d → d + k ≤ b → 0 < k → Q.lt (f (d + k)) (f d) := by
    intro k
    induction k with
    | zero => intro _ _ h0; omega
    | succ r ih =>
      intro _ hle _
      have hs := hstep (d + r) (by omega)
      if hr0 : r = 0 then
        subst hr0
        simpa using hs
      else
        exact Q.lt_trans hs (ih (by omega) (by omega) (by omega))
  have hres := haux (b - d) (Nat.le_refl _) (by omega) (by omega)
  have heq : d + (b - d) = b := by omega
  rw [heq] at hres
  exact hres

private theorem kpLoss_chain_le_left (f : Nat → Q) (b : Nat)
    (hstep : ∀ k, k < b → Q.le (f (k + 1)) (f k)) :
    ∀ d : Nat, d ≤ b → Q.le (f b) (f d) := by
  intro d hd
  have haux : ∀ k : Nat, d + k ≤ b → Q.le (f (d + k)) (f d) := by
    intro k
    induction k with
    | zero =>
      intro _
      simpa using Q.le_refl (f d)
    | succ r ih =>
      intro hle
      exact Q.le_trans (hstep (d + r) (by omega)) (ih (by omega))
  have hres := haux (b - d) (by omega)
  have heq : d + (b - d) = b := by omega
  rw [heq] at hres
  exact hres

/-- **G1.11 (Constructive Existence of Finite Optimal Depth `m*`):**
For any `L_err > 0`, `0 < eps < 1`, `c > 0`, and nondecreasing `alpha >= 0`,
`m* = kpOptimalDepth` exists constructively (zero `Classical.choice`) such that:
(1) `L(m) < L(m + 1)` strictly for all `m >= m*` (every extra stage degrades loss),
(2) `L(m + 1) <= L(m)` for all `m < m*`, and
(3) `L(m*) <= L(m)` globally for all `m : Nat`. -/
theorem t_g1_finite_mstar_exists (lErr eps : Q) (alpha : Nat → Q) (cStage : Q)
    (hl : 0 < lErr.num) (hePos : 0 < eps.num) (heLt1 : eps.num < (eps.den : Int))
    (hc : 0 < cStage.num) (hAlphaNn : ∀ m, 0 ≤ (alpha m).num)
    (hAlphaMono : ∀ m, Q.le (alpha m) (alpha (m + 1))) :
    let mStar := kpOptimalDepth lErr eps alpha cStage
    (∀ m : Nat, mStar ≤ m → Q.lt (kpLoss lErr eps alpha cStage m) (kpLoss lErr eps alpha cStage (m + 1))) ∧
    (∀ m : Nat, m < mStar → Q.le (kpLoss lErr eps alpha cStage (m + 1)) (kpLoss lErr eps alpha cStage m)) ∧
    (∀ m : Nat, Q.le (kpLoss lErr eps alpha cStage mStar) (kpLoss lErr eps alpha cStage m)) := by
  intro mStar
  let P : Nat → Bool := fun k => decide (Q.lt Q.zero (kpMarginal lErr eps alpha cStage k))
  let B : Nat := kpDepthBound lErr eps cStage
  have hBpos : Q.lt Q.zero (kpMarginal lErr eps alpha cStage B) :=
    t_g1_marginal_pos_from_bound lErr eps alpha cStage hl hePos heLt1 hc hAlphaNn B (Nat.le_refl B)
  have hPB : P B = true := by
    simp only [P, decide_eq_true_eq]
    exact hBpos
  have ⟨_, hMin, hHit⟩ := findFirstPos_spec P B
  have hPStar : P mStar = true := hHit B (Nat.le_refl B) hPB
  have hMargStar : Q.lt Q.zero (kpMarginal lErr eps alpha cStage mStar) := by
    simp only [P, decide_eq_true_eq] at hPStar
    exact hPStar
  have hUp : ∀ m : Nat, mStar ≤ m →
      Q.lt (kpLoss lErr eps alpha cStage m) (kpLoss lErr eps alpha cStage (m + 1)) := by
    intro m hm
    have hMargM : Q.lt Q.zero (kpMarginal lErr eps alpha cStage m) := by
      if heq : mStar = m then
        subst heq
        exact hMargStar
      else
        exact Q.lt_trans hMargStar (kpMarginal_strict_mono_ge lErr eps alpha cStage hl hePos heLt1 hAlphaMono mStar m (by omega))
    exact kpLoss_step_lt_of_marginal_pos lErr eps alpha cStage m hMargM
  have hDown : ∀ m : Nat, m < mStar →
      Q.le (kpLoss lErr eps alpha cStage (m + 1)) (kpLoss lErr eps alpha cStage m) := by
    intro m hm
    have hPmFalse : P m = false := hMin m hm
    have hNotLt : ¬ Q.lt Q.zero (kpMarginal lErr eps alpha cStage m) := by
      simp only [P, decide_eq_false_iff_not] at hPmFalse
      exact hPmFalse
    have hNonpos : Q.le (kpMarginal lErr eps alpha cStage m) Q.zero := by
      unfold Q.lt Q.le Q.zero Q.ofInt at *
      simp only [Int.zero_mul, Int.natCast_one, Int.mul_one] at *
      omega
    exact kpLoss_step_ge_of_marginal_nonpos lErr eps alpha cStage m hNonpos
  refine ⟨hUp, hDown, ?_⟩
  intro m
  if hle : m ≤ mStar then
    exact kpLoss_chain_le_left (kpLoss lErr eps alpha cStage) mStar hDown m hle
  else
    exact Q.le_of_lt (kpLoss_chain_lt_right (kpLoss lErr eps alpha cStage) mStar hUp m (by omega))

/-- **G1.12 (Unique Global Strict Optimality of `m*`):**
Whenever `m*` has strictly positive marginal loss (`kpMarginal m* > 0`) and either `m* = 0`
or `kpMarginal (m* - 1) < 0`, `m*` strictly beats every other depth `m ≠ m*`:
every step below `m*` strictly improves loss and every step at or above `m*` strictly degrades loss. -/
theorem t_g1_minimal_mstar_unique_strict_opt (lErr eps : Q) (alpha : Nat → Q) (cStage : Q)
    (hl : 0 < lErr.num) (hePos : 0 < eps.num) (heLt1 : eps.num < (eps.den : Int))
    (hAlphaMono : ∀ m, Q.le (alpha m) (alpha (m + 1))) (mStar : Nat)
    (hBelow : mStar = 0 ∨ Q.lt (kpMarginal lErr eps alpha cStage (mStar - 1)) Q.zero)
    (hAt : Q.lt Q.zero (kpMarginal lErr eps alpha cStage mStar)) :
    (∀ m : Nat, m < mStar → Q.lt (kpLoss lErr eps alpha cStage (m + 1)) (kpLoss lErr eps alpha cStage m)) ∧
    (∀ m : Nat, mStar ≤ m → Q.lt (kpLoss lErr eps alpha cStage m) (kpLoss lErr eps alpha cStage (m + 1))) ∧
    (∀ m : Nat, m ≠ mStar → Q.lt (kpLoss lErr eps alpha cStage mStar) (kpLoss lErr eps alpha cStage m)) := by
  have hDown : ∀ m : Nat, m < mStar →
      Q.lt (kpLoss lErr eps alpha cStage (m + 1)) (kpLoss lErr eps alpha cStage m) := by
    intro m hm
    cases hBelow with
    | inl h0 => omega
    | inr hPrev =>
      have hMargM : Q.lt (kpMarginal lErr eps alpha cStage m) Q.zero := by
        if hlast : m = mStar - 1 then
          rw [hlast]
          exact hPrev
        else
          exact Q.lt_trans (kpMarginal_strict_mono_ge lErr eps alpha cStage hl hePos heLt1 hAlphaMono m (mStar - 1) (by omega)) hPrev
      exact kpLoss_step_gt_of_marginal_neg lErr eps alpha cStage m hMargM
  have hUp : ∀ m : Nat, mStar ≤ m →
      Q.lt (kpLoss lErr eps alpha cStage m) (kpLoss lErr eps alpha cStage (m + 1)) := by
    intro m hm
    have hMargM : Q.lt Q.zero (kpMarginal lErr eps alpha cStage m) := by
      if heq : mStar = m then
        subst heq
        exact hAt
      else
        exact Q.lt_trans hAt (kpMarginal_strict_mono_ge lErr eps alpha cStage hl hePos heLt1 hAlphaMono mStar m (by omega))
    exact kpLoss_step_lt_of_marginal_pos lErr eps alpha cStage m hMargM
  refine ⟨hDown, hUp, ?_⟩
  intro m hne
  if hlt : m < mStar then
    exact kpLoss_chain_lt_left (kpLoss lErr eps alpha cStage) mStar hDown m hlt
  else
    exact kpLoss_chain_lt_right (kpLoss lErr eps alpha cStage) mStar hUp m (by omega)

/-! ## Section 2 (Group 2): `2x2` Input-Confidence Veto Theorem & Dual Low-`p_out` Theorem -/

/-- Expected utility of blind answering under joint `(p_in, p_out)`:
`p_in * p_out * R_right - p_in * (1 - p_out) * C_wf - (1 - p_in) * C_wi`. -/
def uAnswer (pIn pOut rRight cWf cWi : Q) : Q :=
  Q.sub
    (Q.sub (Q.mul (Q.mul pIn pOut) rRight) (Q.mul (Q.mul pIn (Q.sub Q.one pOut)) cWf))
    (Q.mul (Q.sub Q.one pIn) cWi)

/-- Pure-cost clarification action `-C_ask`. -/
def uAskPure (cAsk : Q) : Q := Q.neg cAsk

/-- 1-line MVQ Ask-then-Answer utility at `p_out = 1`: `R_right - C_ask`. -/
def uAskMvq (rRight cAsk : Q) : Q := Q.sub rRight cAsk

/-- Internal Hold/Abstain action `-C_hold`. -/
def uHoldAbstain (cHold : Q) : Q := Q.neg cHold

/-- Internal Hold+Verify action resolving `p_out -> 1` at cost `C_hold` without asking user. -/
def uHoldVerify (pIn rRight cWi cHold : Q) : Q :=
  Q.sub (Q.sub (Q.mul pIn rRight) (Q.mul (Q.sub Q.one pIn) cWi)) cHold

/-- **G2.1 (Exact `p_out = 1` Reduction):** At 100% factual output confidence (`p_out = 1`),
`C_wf` vanishes identically and `U_answer(p_in, 1) = p_in * R_right - (1 - p_in) * C_wi`. -/
theorem t_g2_answer_at_pout_one (pIn rRight cWf cWi : Q) :
    Q.eqv (uAnswer pIn Q.one rRight cWf cWi)
          (Q.sub (Q.mul pIn rRight) (Q.mul (Q.sub Q.one pIn) cWi)) := by
  unfold uAnswer
  have hzero : Q.eqv (Q.mul (Q.mul pIn (Q.sub Q.one Q.one)) cWf) Q.zero := by
    unfold Q.eqv Q.mul Q.sub Q.one Q.zero Q.ofInt
    simp only [Int.natCast_one, Int.mul_one, Int.sub_self, Int.mul_zero, Int.zero_mul]
  have hone : Q.eqv (Q.mul (Q.mul pIn Q.one) rRight) (Q.mul pIn rRight) := by
    unfold Q.eqv Q.mul Q.one Q.ofInt
    simp only [Int.mul_one, Nat.mul_one]
  have hsub0 : Q.eqv (Q.sub (Q.mul (Q.mul pIn Q.one) rRight) (Q.mul (Q.mul pIn (Q.sub Q.one Q.one)) cWf))
                     (Q.mul pIn rRight) := by
    have hs := Q.sub_eqv_sub hone hzero
    have hrz : ∀ x : Q, Q.eqv (Q.sub x Q.zero) x := by
      intro x
      unfold Q.eqv Q.sub Q.zero Q.ofInt
      simp only [Int.natCast_one, Int.mul_one, Int.zero_mul, Int.sub_zero, Nat.mul_one]
    exact Q.eqv_trans hs (hrz _)
  exact Q.sub_eqv_sub hsub0 (Q.eqv_refl _)

private theorem q_pout1_linear_form (pIn rRight cWi : Q) :
    Q.eqv (Q.sub (Q.mul pIn rRight) (Q.mul (Q.sub Q.one pIn) cWi))
          (Q.sub (Q.mul pIn (Q.add rRight cWi)) cWi) := by
  unfold Q.eqv Q.sub Q.mul Q.add Q.one Q.ofInt
  simp only [Nat.one_mul, Int.one_mul, Int.natCast_one, Int.mul_one, Int.natCast_mul, Int.sub_mul, Int.add_mul, Int.mul_add]
  have e1 : pIn.num * rRight.num * ((pIn.den : Int) * (cWi.den : Int)) *
            ((pIn.den : Int) * ((rRight.den : Int) * (cWi.den : Int)) * (cWi.den : Int)) =
            pIn.num * rRight.num * (cWi.den : Int) * (cWi.den : Int) *
            ((pIn.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (cWi.den : Int))) := by ac_rfl
  have e2 : (pIn.den : Int) * cWi.num * ((pIn.den : Int) * (rRight.den : Int)) *
            ((pIn.den : Int) * ((rRight.den : Int) * (cWi.den : Int)) * (cWi.den : Int)) =
            cWi.num * ((pIn.den : Int) * ((rRight.den : Int) * (cWi.den : Int))) *
            ((pIn.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (cWi.den : Int))) := by ac_rfl
  have e3 : pIn.num * cWi.num * ((pIn.den : Int) * (rRight.den : Int)) *
            ((pIn.den : Int) * ((rRight.den : Int) * (cWi.den : Int)) * (cWi.den : Int)) =
            pIn.num * cWi.num * (rRight.den : Int) * (cWi.den : Int) *
            ((pIn.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (cWi.den : Int))) := by ac_rfl
  have e4 : pIn.num * (rRight.num * (cWi.den : Int)) * (cWi.den : Int) *
            ((pIn.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (cWi.den : Int))) =
            pIn.num * rRight.num * (cWi.den : Int) * (cWi.den : Int) *
            ((pIn.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (cWi.den : Int))) := by ac_rfl
  have e5 : pIn.num * (cWi.num * (rRight.den : Int)) * (cWi.den : Int) *
            ((pIn.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (cWi.den : Int))) =
            pIn.num * cWi.num * (rRight.den : Int) * (cWi.den : Int) *
            ((pIn.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (cWi.den : Int))) := by ac_rfl
  omega

/-- **G2.2 (Exact `2x2` Input-Confidence Veto Theorem — Pure Clarification Cutoff):**
Even at 100% factual confidence (`p_out = 1`), pure-cost clarification (`-C_ask`) strictly dominates
blind answering `U_answer(p_in, 1)` iff `p_in < (C_wi - C_ask) / (R_right + C_wi)`. -/
theorem t_g2_input_veto_pure_iff (pIn rRight cWf cWi cAsk : Q)
    (hden : 0 < (Q.add rRight cWi).num) :
    Q.lt (uAnswer pIn Q.one rRight cWf cWi) (uAskPure cAsk) ↔
    Q.lt pIn (Q.divPos (Q.sub cWi cAsk) (Q.add rRight cWi) hden) := by
  have heq := Q.eqv_trans (t_g2_answer_at_pout_one pIn rRight cWf cWi) (q_pout1_linear_form pIn rRight cWi)
  have h1 : Q.lt (uAnswer pIn Q.one rRight cWf cWi) (uAskPure cAsk) ↔
            Q.lt (Q.sub (Q.mul pIn (Q.add rRight cWi)) cWi) (Q.neg cAsk) :=
    ⟨Q.lt_of_eqv_left heq, Q.lt_of_eqv_left (Q.eqv_symm heq)⟩
  have haddNeg : Q.eqv (Q.add cWi (Q.neg cAsk)) (Q.sub cWi cAsk) := by
    unfold Q.eqv Q.add Q.neg Q.sub
    dsimp only
    simp only [Int.neg_mul, ← Int.sub_eq_add_neg]
  rw [h1, Q.lt_divPos_iff hden, Q.sub_lt_iff]
  exact ⟨Q.lt_of_eqv_right haddNeg, Q.lt_of_eqv_right (Q.eqv_symm haddNeg)⟩

private theorem q_one_sub_divPos_eqv (g d : Q) (hd : 0 < d.num) :
    Q.eqv (Q.sub Q.one (Q.divPos g d hd)) (Q.divPos (Q.sub d g) d hd) := by
  unfold Q.eqv Q.sub Q.divPos Q.mul Q.invPos Q.one Q.ofInt
  dsimp only
  have hto : ((d.num.toNat : Nat) : Int) = d.num := by omega
  simp only [Nat.one_mul, Int.one_mul, Int.natCast_one, Int.mul_one, Int.natCast_mul, hto, Int.sub_mul]
  have e1 : (g.den : Int) * d.num * ((d.den : Int) * (g.den : Int) * d.num) =
            d.num * (g.den : Int) * (d.den : Int) * ((g.den : Int) * d.num) := by ac_rfl
  have e2 : g.num * (d.den : Int) * ((d.den : Int) * (g.den : Int) * d.num) =
            g.num * (d.den : Int) * (d.den : Int) * ((g.den : Int) * d.num) := by ac_rfl
  omega

private theorem q_sub_lt_sub_right {a b c : Q} (h : Q.lt a b) : Q.lt (Q.sub a c) (Q.sub b c) := by
  unfold Q.lt Q.sub at *
  dsimp only at *
  simp only [Int.natCast_mul, Int.sub_mul]
  have hmul := int_mul_lt_mul_right h (Int.mul_pos (Q.den_int_pos c) (Q.den_int_pos c))
  have e1 : a.num * (c.den : Int) * ((b.den : Int) * (c.den : Int)) =
            a.num * (b.den : Int) * ((c.den : Int) * (c.den : Int)) := by ac_rfl
  have e2 : b.num * (c.den : Int) * ((a.den : Int) * (c.den : Int)) =
            b.num * (a.den : Int) * ((c.den : Int) * (c.den : Int)) := by ac_rfl
  have e3 : c.num * (a.den : Int) * ((b.den : Int) * (c.den : Int)) =
            c.num * (b.den : Int) * ((a.den : Int) * (c.den : Int)) := by ac_rfl
  omega

private theorem q_sub_le_sub_left {a c1 c2 : Q} (h : Q.le c2 c1) : Q.le (Q.sub a c1) (Q.sub a c2) := by
  unfold Q.le Q.sub at *
  dsimp only at *
  simp only [Int.natCast_mul, Int.sub_mul]
  have haNn : (0 : Int) ≤ (a.den : Int) := Int.le_of_lt (Q.den_int_pos a)
  have hmul := int_mul_le_mul_right h (Int.mul_nonneg haNn haNn)
  have e1 : a.num * (c1.den : Int) * ((a.den : Int) * (c2.den : Int)) =
            a.num * (c2.den : Int) * ((a.den : Int) * (c1.den : Int)) := by ac_rfl
  have e2 : c1.num * (a.den : Int) * ((a.den : Int) * (c2.den : Int)) =
            c1.num * (c2.den : Int) * ((a.den : Int) * (a.den : Int)) := by ac_rfl
  have e3 : c2.num * (a.den : Int) * ((a.den : Int) * (c1.den : Int)) =
            c2.num * (c1.den : Int) * ((a.den : Int) * (a.den : Int)) := by ac_rfl
  omega

/-- **G2.3 (Exact `2x2` Input-Confidence Veto Theorem — Full 1-Line MVQ Ask Cutoff):**
At `p_out = 1`, asking a 1-line MVQ (`R_right - C_ask`) strictly dominates blind answering
iff `p_in < 1 - C_ask / (R_right + C_wi)`. -/
theorem t_g2_input_veto_mvq_iff (pIn rRight cWf cWi cAsk : Q)
    (hden : 0 < (Q.add rRight cWi).num) :
    Q.lt (uAnswer pIn Q.one rRight cWf cWi) (uAskMvq rRight cAsk) ↔
    Q.lt pIn (Q.sub Q.one (Q.divPos cAsk (Q.add rRight cWi) hden)) := by
  have heq := Q.eqv_trans (t_g2_answer_at_pout_one pIn rRight cWf cWi) (q_pout1_linear_form pIn rRight cWi)
  have h1 : Q.lt (uAnswer pIn Q.one rRight cWf cWi) (uAskMvq rRight cAsk) ↔
            Q.lt (Q.sub (Q.mul pIn (Q.add rRight cWi)) cWi) (Q.sub rRight cAsk) :=
    ⟨Q.lt_of_eqv_left heq, Q.lt_of_eqv_left (Q.eqv_symm heq)⟩
  have hrhs_eqv : Q.eqv (Q.add cWi (Q.sub rRight cAsk)) (Q.sub (Q.add rRight cWi) cAsk) := by
    unfold Q.eqv Q.add Q.sub
    simp only [Int.natCast_mul, Int.add_mul, Int.sub_mul]
    have e1 : cWi.num * ((rRight.den : Int) * (cAsk.den : Int)) *
              ((rRight.den : Int) * (cWi.den : Int) * (cAsk.den : Int)) =
              cWi.num * (rRight.den : Int) * (cAsk.den : Int) *
              ((cWi.den : Int) * ((rRight.den : Int) * (cAsk.den : Int))) := by ac_rfl
    have e2 : rRight.num * (cAsk.den : Int) * (cWi.den : Int) *
              ((rRight.den : Int) * (cWi.den : Int) * (cAsk.den : Int)) =
              rRight.num * (cWi.den : Int) * (cAsk.den : Int) *
              ((cWi.den : Int) * ((rRight.den : Int) * (cAsk.den : Int))) := by ac_rfl
    have e3 : cAsk.num * (rRight.den : Int) * (cWi.den : Int) *
              ((rRight.den : Int) * (cWi.den : Int) * (cAsk.den : Int)) =
              cAsk.num * ((rRight.den : Int) * (cWi.den : Int)) *
              ((cWi.den : Int) * ((rRight.den : Int) * (cAsk.den : Int))) := by ac_rfl
    omega
  have hcut_eqv := q_one_sub_divPos_eqv cAsk (Q.add rRight cWi) hden
  rw [h1, Q.sub_lt_iff]
  constructor
  · intro h
    have h2 := Q.lt_of_eqv_right hrhs_eqv h
    have h3 := (Q.lt_divPos_iff hden).mpr h2
    exact Q.lt_of_eqv_right (Q.eqv_symm hcut_eqv) h3
  · intro h
    have h2 := Q.lt_of_eqv_right hcut_eqv h
    have h3 := (Q.lt_divPos_iff hden).mp h2
    exact Q.lt_of_eqv_right (Q.eqv_symm hrhs_eqv) h3

/-- **G2.4 (Full 1-Line MVQ Strictly Dominates Pure Clarification):** For `R_right > 0`,
`-C_ask < R_right - C_ask`. -/
theorem t_g2_mvq_dominates_pure (rRight cAsk : Q) (hr : 0 < rRight.num) :
    Q.lt (uAskPure cAsk) (uAskMvq rRight cAsk) := by
  unfold Q.lt uAskPure uAskMvq Q.neg Q.sub
  simp only [Int.natCast_mul, Int.sub_mul, Int.neg_mul]
  have hpos : 0 < rRight.num * (cAsk.den : Int) * (cAsk.den : Int) :=
    Int.mul_pos (Int.mul_pos hr (Q.den_int_pos cAsk)) (Q.den_int_pos cAsk)
  have e1 : cAsk.num * ((rRight.den : Int) * (cAsk.den : Int)) =
            cAsk.num * (rRight.den : Int) * (cAsk.den : Int) := by ac_rfl
  omega

/-- **G2.5 (Exact Dual Theorem — Low `p_out` Internal Hold/Abstain Dominance):**
Whenever `p_out < (C_wf - C_hold) / (R_right + C_wf)`, `p_in in (0, 1]`, `C_hold <= C_wi`,
and `C_hold < C_ask`, internal Hold/Abstain (`-C_hold`) strictly dominates both blind answering
and pure-cost user Ask (`-C_ask`). -/
theorem t_g2_dual_hold_abstain_dominates (pIn pOut rRight cWf cWi cAsk cHold : Q)
    (hpInPos : 0 < pIn.num) (hpInLe1 : pIn.num ≤ (pIn.den : Int))
    (hden : 0 < (Q.add rRight cWf).num)
    (hHoldLeWi : Q.le cHold cWi) (hHoldLtAsk : Q.lt cHold cAsk)
    (hpOutLt : Q.lt pOut (Q.divPos (Q.sub cWf cHold) (Q.add rRight cWf) hden)) :
    Q.lt (uAnswer pIn pOut rRight cWf cWi) (uHoldAbstain cHold) ∧
    Q.lt (uAskPure cAsk) (uHoldAbstain cHold) := by
  constructor
  · have hFactPos : Q.lt (Q.sub (Q.mul pOut (Q.add rRight cWf)) cWf) (Q.neg cHold) := by
      have h1 := (Q.lt_divPos_iff hden).mp hpOutLt
      have haddNeg : Q.eqv (Q.add cWf (Q.neg cHold)) (Q.sub cWf cHold) := by
        unfold Q.eqv Q.add Q.neg Q.sub
        dsimp only
        simp only [Int.neg_mul, ← Int.sub_eq_add_neg]
      exact Q.sub_lt_iff.mpr (Q.lt_of_eqv_right (Q.eqv_symm haddNeg) h1)
    have hInnerEqv : Q.eqv
        (Q.sub (Q.mul (Q.mul pIn pOut) rRight) (Q.mul (Q.mul pIn (Q.sub Q.one pOut)) cWf))
        (Q.mul pIn (Q.sub (Q.mul pOut (Q.add rRight cWf)) cWf)) := by
      unfold Q.eqv Q.sub Q.mul Q.add Q.one Q.ofInt
      simp only [Nat.one_mul, Int.one_mul, Int.natCast_one, Int.mul_one, Int.natCast_mul, Int.sub_mul, Int.mul_sub, Int.add_mul, Int.mul_add]
      have e1 : pIn.num * pOut.num * rRight.num * ((pIn.den : Int) * (pOut.den : Int) * (cWf.den : Int)) *
                ((pIn.den : Int) * ((pOut.den : Int) * ((rRight.den : Int) * (cWf.den : Int)) * (cWf.den : Int))) =
                pIn.num * pOut.num * rRight.num * (cWf.den : Int) * (cWf.den : Int) *
                ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (cWf.den : Int))) := by ac_rfl
      have e2 : pIn.num * (pOut.den : Int) * cWf.num * ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int)) *
                ((pIn.den : Int) * ((pOut.den : Int) * ((rRight.den : Int) * (cWf.den : Int)) * (cWf.den : Int))) =
                pIn.num * (cWf.num * ((pOut.den : Int) * ((rRight.den : Int) * (cWf.den : Int)))) *
                ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (cWf.den : Int))) := by ac_rfl
      have e3 : pIn.num * pOut.num * cWf.num * ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int)) *
                ((pIn.den : Int) * ((pOut.den : Int) * ((rRight.den : Int) * (cWf.den : Int)) * (cWf.den : Int))) =
                pIn.num * pOut.num * cWf.num * (rRight.den : Int) * (cWf.den : Int) *
                ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (cWf.den : Int))) := by ac_rfl
      have e4 : pIn.num * (pOut.num * (rRight.num * (cWf.den : Int)) * (cWf.den : Int)) *
                ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (cWf.den : Int))) =
                pIn.num * pOut.num * rRight.num * (cWf.den : Int) * (cWf.den : Int) *
                ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (cWf.den : Int))) := by ac_rfl
      have e5 : pIn.num * (pOut.num * (cWf.num * (rRight.den : Int)) * (cWf.den : Int)) *
                ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (cWf.den : Int))) =
                pIn.num * pOut.num * cWf.num * (rRight.den : Int) * (cWf.den : Int) *
                ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (cWf.den : Int))) := by ac_rfl
      omega
    have hAnsEqv : Q.eqv (uAnswer pIn pOut rRight cWf cWi)
        (Q.sub (Q.mul pIn (Q.sub (Q.mul pOut (Q.add rRight cWf)) cWf)) (Q.mul (Q.sub Q.one pIn) cWi)) :=
      Q.sub_eqv_sub hInnerEqv (Q.eqv_refl _)
    have hTerm1 : Q.lt (Q.mul pIn (Q.sub (Q.mul pOut (Q.add rRight cWf)) cWf))
                       (Q.mul pIn (Q.neg cHold)) :=
      Q.mul_lt_mul_pos_left hFactPos hpInPos
    have hTerm2 : Q.le (Q.mul (Q.sub Q.one pIn) cHold) (Q.mul (Q.sub Q.one pIn) cWi) := by
      unfold Q.le Q.mul Q.sub Q.one Q.ofInt at *
      simp only [Nat.one_mul, Int.one_mul, Int.natCast_one, Int.mul_one, Int.natCast_mul]
      have hfac : 0 ≤ ((pIn.den : Int) - pIn.num) * (pIn.den : Int) :=
        Int.mul_nonneg (by omega) (by have := Q.den_int_pos pIn; omega)
      have hmul := int_mul_le_mul_left hHoldLeWi hfac
      have e1 : ((pIn.den : Int) - pIn.num) * (pIn.den : Int) * (cHold.num * (cWi.den : Int)) =
                ((pIn.den : Int) - pIn.num) * cHold.num * ((pIn.den : Int) * (cWi.den : Int)) := by ac_rfl
      have e2 : ((pIn.den : Int) - pIn.num) * (pIn.den : Int) * (cWi.num * (cHold.den : Int)) =
                ((pIn.den : Int) - pIn.num) * cWi.num * ((pIn.den : Int) * (cHold.den : Int)) := by ac_rfl
      omega
    have hComb : Q.lt (Q.sub (Q.mul pIn (Q.sub (Q.mul pOut (Q.add rRight cWf)) cWf)) (Q.mul (Q.sub Q.one pIn) cWi))
                      (Q.sub (Q.mul pIn (Q.neg cHold)) (Q.mul (Q.sub Q.one pIn) cHold)) :=
      Q.lt_of_lt_of_le (q_sub_lt_sub_right hTerm1) (q_sub_le_sub_left hTerm2)
    have hHoldEqv : Q.eqv (Q.sub (Q.mul pIn (Q.neg cHold)) (Q.mul (Q.sub Q.one pIn) cHold)) (uHoldAbstain cHold) := by
      unfold Q.eqv uHoldAbstain Q.sub Q.mul Q.neg Q.one Q.ofInt
      simp only [Nat.one_mul, Int.one_mul, Int.natCast_one, Int.mul_one, Int.natCast_mul, Int.mul_neg, Int.sub_mul, Int.neg_mul]
      have e1 : pIn.num * cHold.num * ((pIn.den : Int) * (cHold.den : Int)) * (cHold.den : Int) =
                pIn.num * cHold.num * ((pIn.den : Int) * (cHold.den : Int) * (cHold.den : Int)) := by ac_rfl
      have e2 : (pIn.den : Int) * cHold.num * ((pIn.den : Int) * (cHold.den : Int)) * (cHold.den : Int) =
                cHold.num * ((pIn.den : Int) * (cHold.den : Int) * ((pIn.den : Int) * (cHold.den : Int))) := by ac_rfl
      omega
    exact Q.lt_of_eqv_left (Q.eqv_symm hAnsEqv) (Q.lt_of_eqv_right hHoldEqv hComb)
  · unfold Q.lt uAskPure uHoldAbstain Q.neg at *
    simp only [Int.neg_mul]
    omega

/-- **G2.6 (Zero-Cost Abstain Specialization):** At `C_hold = 0`, pure abstain strictly dominates
blind answering whenever `p_out < C_wf / (R_right + C_wf)` (`C_wi >= 0`, `C_ask > 0`, `p_in in (0, 1]`). -/
theorem t_g2_dual_hold_abstain_zero_cost (pIn pOut rRight cWf cWi cAsk : Q)
    (hpInPos : 0 < pIn.num) (hpInLe1 : pIn.num ≤ (pIn.den : Int))
    (hden : 0 < (Q.add rRight cWf).num)
    (hWiNn : 0 ≤ cWi.num) (hAskPos : 0 < cAsk.num)
    (hpOutLt : Q.lt pOut (Q.divPos cWf (Q.add rRight cWf) hden)) :
    Q.lt (uAnswer pIn pOut rRight cWf cWi) (uHoldAbstain Q.zero) ∧
    Q.lt (uAskPure cAsk) (uHoldAbstain Q.zero) := by
  have hSubZ : Q.eqv (Q.divPos cWf (Q.add rRight cWf) hden)
                     (Q.divPos (Q.sub cWf Q.zero) (Q.add rRight cWf) hden) := by
    unfold Q.eqv Q.divPos Q.mul Q.sub Q.zero Q.ofInt
    simp only [Int.natCast_one, Int.mul_one, Int.zero_mul, Int.sub_zero, Nat.mul_one]
  exact t_g2_dual_hold_abstain_dominates pIn pOut rRight cWf cWi cAsk Q.zero
    hpInPos hpInLe1 hden
    (by unfold Q.le Q.zero Q.ofInt; simp only [Int.zero_mul, Int.natCast_one, Int.mul_one]; exact hWiNn)
    (by unfold Q.lt Q.zero Q.ofInt; simp only [Int.zero_mul, Int.natCast_one, Int.mul_one]; exact hAskPos)
    (Q.lt_of_eqv_right hSubZ hpOutLt)

/-- **G2.7 (Exact Dual Hold+Verify vs. Ask+Verify Cutoff):**
Internal Hold+Verify (`U_answer(p_in, 1) - C_hold`) strictly beats Ask+Verify (`R_right - C_ask`)
iff `p_in > 1 - (C_ask - C_hold) / (R_right + C_wi)`. -/
theorem t_g2_dual_hold_verify_beats_ask_iff (pIn rRight cWi cAsk cHold : Q)
    (hden : 0 < (Q.add rRight cWi).num) :
    Q.lt (uAskMvq rRight cAsk) (uHoldVerify pIn rRight cWi cHold) ↔
    Q.lt (Q.sub Q.one (Q.divPos (Q.sub cAsk cHold) (Q.add rRight cWi) hden)) pIn := by
  unfold uAskMvq uHoldVerify
  have hlin := q_pout1_linear_form pIn rRight cWi
  have h1 : Q.lt (Q.sub rRight cAsk) (Q.sub (Q.sub (Q.mul pIn rRight) (Q.mul (Q.sub Q.one pIn) cWi)) cHold) ↔
            Q.lt (Q.sub rRight cAsk) (Q.sub (Q.sub (Q.mul pIn (Q.add rRight cWi)) cWi) cHold) :=
    ⟨Q.lt_of_eqv_right (Q.sub_eqv_sub hlin (Q.eqv_refl _)),
     Q.lt_of_eqv_right (Q.sub_eqv_sub (Q.eqv_symm hlin) (Q.eqv_refl _))⟩
  have hcut_eqv := q_one_sub_divPos_eqv (Q.sub cAsk cHold) (Q.add rRight cWi) hden
  have hlhs_eqv : Q.eqv (Q.add (Q.add (Q.sub rRight cAsk) cHold) cWi)
                        (Q.sub (Q.add rRight cWi) (Q.sub cAsk cHold)) := by
    unfold Q.eqv Q.add Q.sub
    simp only [Int.natCast_mul, Int.add_mul, Int.sub_mul]
    have e1 : rRight.num * (cAsk.den : Int) * (cHold.den : Int) * (cWi.den : Int) *
              ((rRight.den : Int) * (cWi.den : Int) * ((cAsk.den : Int) * (cHold.den : Int))) =
              rRight.num * (cWi.den : Int) * ((cAsk.den : Int) * (cHold.den : Int)) *
              ((rRight.den : Int) * (cAsk.den : Int) * (cHold.den : Int) * (cWi.den : Int)) := by ac_rfl
    have e2 : cAsk.num * (rRight.den : Int) * (cHold.den : Int) * (cWi.den : Int) *
              ((rRight.den : Int) * (cWi.den : Int) * ((cAsk.den : Int) * (cHold.den : Int))) =
              cAsk.num * (cHold.den : Int) * ((rRight.den : Int) * (cWi.den : Int)) *
              ((rRight.den : Int) * (cAsk.den : Int) * (cHold.den : Int) * (cWi.den : Int)) := by ac_rfl
    have e3 : cHold.num * ((rRight.den : Int) * (cAsk.den : Int)) * (cWi.den : Int) *
              ((rRight.den : Int) * (cWi.den : Int) * ((cAsk.den : Int) * (cHold.den : Int))) =
              cHold.num * (cAsk.den : Int) * ((rRight.den : Int) * (cWi.den : Int)) *
              ((rRight.den : Int) * (cAsk.den : Int) * (cHold.den : Int) * (cWi.den : Int)) := by ac_rfl
    have e4 : cWi.num * ((rRight.den : Int) * (cAsk.den : Int) * (cHold.den : Int)) *
              ((rRight.den : Int) * (cWi.den : Int) * ((cAsk.den : Int) * (cHold.den : Int))) =
              cWi.num * (rRight.den : Int) * ((cAsk.den : Int) * (cHold.den : Int)) *
              ((rRight.den : Int) * (cAsk.den : Int) * (cHold.den : Int) * (cWi.den : Int)) := by ac_rfl
    omega
  rw [h1, Q.lt_sub_iff, Q.lt_sub_iff]
  constructor
  · intro h
    have h2 := Q.lt_of_eqv_left hlhs_eqv h
    have h3 := (Q.divPos_lt_iff hden).mpr h2
    exact Q.lt_of_eqv_left (Q.eqv_symm hcut_eqv) h3
  · intro h
    have h2 := Q.lt_of_eqv_left hcut_eqv h
    have h3 := (Q.divPos_lt_iff hden).mp h2
    exact Q.lt_of_eqv_left (Q.eqv_symm hlhs_eqv) h3

/-- **G2.8 (Exact Dual Hold+Verify vs. Blind Answer Cutoff):**
Internal Hold+Verify strictly beats blind answering iff the expected factual-error gain
exceeds internal verification cost: `p_in * (1 - p_out) * (R_right + C_wf) > C_hold`. -/
theorem t_g2_dual_hold_verify_beats_answer_iff (pIn pOut rRight cWf cWi cHold : Q) :
    Q.lt (uAnswer pIn pOut rRight cWf cWi) (uHoldVerify pIn rRight cWi cHold) ↔
    Q.lt cHold (Q.mul (Q.mul pIn (Q.sub Q.one pOut)) (Q.add rRight cWf)) := by
  have hDiffEqv : Q.eqv
      (Q.sub (uHoldVerify pIn rRight cWi cHold) (uAnswer pIn pOut rRight cWf cWi))
      (Q.sub (Q.mul (Q.mul pIn (Q.sub Q.one pOut)) (Q.add rRight cWf)) cHold) := by
    unfold uHoldVerify uAnswer
    -- Direct algebraic equivalence via cleared-denominator cancellation of `(1 - pIn) * cWi`:
    have hCancel : Q.eqv
        (Q.sub (Q.sub (Q.mul pIn rRight) (Q.mul (Q.sub Q.one pIn) cWi))
               (Q.sub (Q.sub (Q.mul (Q.mul pIn pOut) rRight) (Q.mul (Q.mul pIn (Q.sub Q.one pOut)) cWf))
                      (Q.mul (Q.sub Q.one pIn) cWi)))
        (Q.mul (Q.mul pIn (Q.sub Q.one pOut)) (Q.add rRight cWf)) := by
      have hsub_cancel : ∀ x y z : Q, Q.eqv (Q.sub (Q.sub x z) (Q.sub y z)) (Q.sub x y) := by
        intro x y z
        unfold Q.eqv Q.sub
        simp only [Int.natCast_mul, Int.sub_mul]
        have e1 : x.num * (z.den : Int) * ((y.den : Int) * (z.den : Int)) * ((x.den : Int) * (y.den : Int)) =
                  x.num * (y.den : Int) * ((x.den : Int) * (z.den : Int) * ((y.den : Int) * (z.den : Int))) := by ac_rfl
        have e2 : z.num * (x.den : Int) * ((y.den : Int) * (z.den : Int)) * ((x.den : Int) * (y.den : Int)) =
                  z.num * (y.den : Int) * ((x.den : Int) * (z.den : Int)) * ((x.den : Int) * (y.den : Int)) := by ac_rfl
        have e3 : y.num * (z.den : Int) * ((x.den : Int) * (z.den : Int)) * ((x.den : Int) * (y.den : Int)) =
                  y.num * (x.den : Int) * ((x.den : Int) * (z.den : Int) * ((y.den : Int) * (z.den : Int))) := by ac_rfl
        omega
      have hc1 := hsub_cancel
        (Q.mul pIn rRight)
        (Q.sub (Q.mul (Q.mul pIn pOut) rRight) (Q.mul (Q.mul pIn (Q.sub Q.one pOut)) cWf))
        (Q.mul (Q.sub Q.one pIn) cWi)
      have hc2 : Q.eqv
          (Q.sub (Q.mul pIn rRight)
                 (Q.sub (Q.mul (Q.mul pIn pOut) rRight) (Q.mul (Q.mul pIn (Q.sub Q.one pOut)) cWf)))
          (Q.mul (Q.mul pIn (Q.sub Q.one pOut)) (Q.add rRight cWf)) := by
        unfold Q.eqv Q.sub Q.mul Q.add Q.one Q.ofInt
        simp only [Nat.one_mul, Int.one_mul, Int.natCast_one, Int.mul_one, Int.natCast_mul, Int.sub_mul, Int.mul_sub, Int.add_mul, Int.mul_add]
        have e1 : pIn.num * rRight.num * ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (cWf.den : Int))) *
                  ((pIn.den : Int) * (pOut.den : Int) * ((rRight.den : Int) * (cWf.den : Int))) =
                  pIn.num * (pOut.den : Int) * (rRight.num * (cWf.den : Int)) *
                  ((pIn.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (cWf.den : Int)))) := by ac_rfl
        have e2 : pIn.num * pOut.num * rRight.num * ((pIn.den : Int) * (pOut.den : Int) * (cWf.den : Int)) * ((pIn.den : Int) * (rRight.den : Int)) *
                  ((pIn.den : Int) * (pOut.den : Int) * ((rRight.den : Int) * (cWf.den : Int))) =
                  pIn.num * pOut.num * (rRight.num * (cWf.den : Int)) *
                  ((pIn.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (cWf.den : Int)))) := by ac_rfl
        have e3 : pIn.num * (pOut.den : Int) * cWf.num * ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int)) * ((pIn.den : Int) * (rRight.den : Int)) *
                  ((pIn.den : Int) * (pOut.den : Int) * ((rRight.den : Int) * (cWf.den : Int))) =
                  pIn.num * (pOut.den : Int) * (cWf.num * (rRight.den : Int)) *
                  ((pIn.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (cWf.den : Int)))) := by ac_rfl
        have e4 : pIn.num * pOut.num * cWf.num * ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int)) * ((pIn.den : Int) * (rRight.den : Int)) *
                  ((pIn.den : Int) * (pOut.den : Int) * ((rRight.den : Int) * (cWf.den : Int))) =
                  pIn.num * pOut.num * (cWf.num * (rRight.den : Int)) *
                  ((pIn.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (rRight.den : Int) * ((pIn.den : Int) * (pOut.den : Int) * (cWf.den : Int)))) := by ac_rfl
        omega
      exact Q.eqv_trans hc1 hc2
    have hsub_shift : ∀ a b c : Q, Q.eqv (Q.sub (Q.sub a c) b) (Q.sub (Q.sub a b) c) := by
      intro a b c
      unfold Q.eqv Q.sub
      simp only [Int.natCast_mul, Int.sub_mul]
      have e1 : a.num * (c.den : Int) * (b.den : Int) * ((a.den : Int) * (b.den : Int) * (c.den : Int)) =
                a.num * (b.den : Int) * (c.den : Int) * ((a.den : Int) * (c.den : Int) * (b.den : Int)) := by ac_rfl
      have e2 : c.num * (a.den : Int) * (b.den : Int) * ((a.den : Int) * (b.den : Int) * (c.den : Int)) =
                c.num * ((a.den : Int) * (b.den : Int)) * ((a.den : Int) * (c.den : Int) * (b.den : Int)) := by ac_rfl
      have e3 : b.num * ((a.den : Int) * (c.den : Int)) * ((a.den : Int) * (b.den : Int) * (c.den : Int)) =
                b.num * (a.den : Int) * (c.den : Int) * ((a.den : Int) * (c.den : Int) * (b.den : Int)) := by ac_rfl
      omega
    exact Q.eqv_trans (hsub_shift _ _ _) (Q.sub_eqv_sub hCancel (Q.eqv_refl _))
  rw [Q.lt_iff_sub_pos (uAnswer pIn pOut rRight cWf cWi) (uHoldVerify pIn rRight cWi cHold),
      Q.lt_iff_sub_pos cHold (Q.mul (Q.mul pIn (Q.sub Q.one pOut)) (Q.add rRight cWf))]
  exact ⟨Q.lt_of_eqv_right hDiffEqv, Q.lt_of_eqv_right (Q.eqv_symm hDiffEqv)⟩

/-! ## Section 3 (Group 3): Negative-VOI Context Pollution vs. Immutable KV-Snapshot Isolation -/

/-- Binary decision utility `U(p) = p * R - (1 - p) * L`. -/
def uDecision (p r l : Q) : Q :=
  Q.sub (Q.mul p r) (Q.mul (Q.sub Q.one p) l)

/-- Post-prompt accuracy under in-context counterfactual stacking with repair rate `gamma`
and sycophancy flip rate `delta`: `p_stacked = p_0 * (1 - delta) + (1 - p_0) * gamma`. -/
def pStacked (p0 gamma delta : Q) : Q :=
  Q.add (Q.mul p0 (Q.sub Q.one delta)) (Q.mul (Q.sub Q.one p0) gamma)

/-- Post-branch accuracy under immutable read-only KV-snapshot isolation (`delta_main = 0`). -/
def pIsolated (p0 gamma : Q) : Q :=
  pStacked p0 gamma Q.zero

/-- Gross marginal value of information `Delta_VOI_gross = U(p_after) - U(p_0)`. -/
def deltaVoiGross (pAfter p0 r l : Q) : Q :=
  Q.sub (uDecision pAfter r l) (uDecision p0 r l)

private theorem uDecision_diff_eqv (p1 p0 r l : Q) :
    Q.eqv (Q.sub (uDecision p1 r l) (uDecision p0 r l)) (Q.mul (Q.sub p1 p0) (Q.add r l)) := by
  unfold Q.eqv uDecision Q.sub Q.mul Q.add Q.one Q.ofInt
  simp only [Nat.one_mul, Int.one_mul, Int.natCast_one, Int.mul_one, Int.natCast_mul, Int.sub_mul, Int.add_mul, Int.mul_add]
  have e1 : p1.num * r.num * ((p1.den : Int) * (l.den : Int)) * ((p0.den : Int) * (r.den : Int) * ((p0.den : Int) * (l.den : Int))) *
            ((p1.den : Int) * (p0.den : Int) * ((r.den : Int) * (l.den : Int))) =
            p1.num * (p0.den : Int) * (r.num * (l.den : Int)) *
            ((p1.den : Int) * (r.den : Int) * ((p1.den : Int) * (l.den : Int)) * ((p0.den : Int) * (r.den : Int) * ((p0.den : Int) * (l.den : Int)))) := by ac_rfl
  have e2 : (p1.den : Int) * l.num * ((p1.den : Int) * (r.den : Int)) * ((p0.den : Int) * (r.den : Int) * ((p0.den : Int) * (l.den : Int))) *
            ((p1.den : Int) * (p0.den : Int) * ((r.den : Int) * (l.den : Int))) =
            (p0.den : Int) * l.num * ((p0.den : Int) * (r.den : Int)) * ((p1.den : Int) * (r.den : Int) * ((p1.den : Int) * (l.den : Int))) *
            ((p1.den : Int) * (p0.den : Int) * ((r.den : Int) * (l.den : Int))) := by ac_rfl
  have e3 : p1.num * l.num * ((p1.den : Int) * (r.den : Int)) * ((p0.den : Int) * (r.den : Int) * ((p0.den : Int) * (l.den : Int))) *
            ((p1.den : Int) * (p0.den : Int) * ((r.den : Int) * (l.den : Int))) =
            p1.num * (p0.den : Int) * (l.num * (r.den : Int)) *
            ((p1.den : Int) * (r.den : Int) * ((p1.den : Int) * (l.den : Int)) * ((p0.den : Int) * (r.den : Int) * ((p0.den : Int) * (l.den : Int)))) := by ac_rfl
  have e4 : p0.num * r.num * ((p0.den : Int) * (l.den : Int)) * ((p1.den : Int) * (r.den : Int) * ((p1.den : Int) * (l.den : Int))) *
            ((p1.den : Int) * (p0.den : Int) * ((r.den : Int) * (l.den : Int))) =
            p0.num * (p1.den : Int) * (r.num * (l.den : Int)) *
            ((p1.den : Int) * (r.den : Int) * ((p1.den : Int) * (l.den : Int)) * ((p0.den : Int) * (r.den : Int) * ((p0.den : Int) * (l.den : Int)))) := by ac_rfl
  have e5 : p0.num * l.num * ((p0.den : Int) * (r.den : Int)) * ((p1.den : Int) * (r.den : Int) * ((p1.den : Int) * (l.den : Int))) *
            ((p1.den : Int) * (p0.den : Int) * ((r.den : Int) * (l.den : Int))) =
            p0.num * (p1.den : Int) * (l.num * (r.den : Int)) *
            ((p1.den : Int) * (r.den : Int) * ((p1.den : Int) * (l.den : Int)) * ((p0.den : Int) * (r.den : Int) * ((p0.den : Int) * (l.den : Int)))) := by ac_rfl
  omega

private theorem pStacked_sub_p0_eqv (p0 gamma delta : Q) :
    Q.eqv (Q.sub (pStacked p0 gamma delta) p0) (Q.sub (Q.mul (Q.sub Q.one p0) gamma) (Q.mul p0 delta)) := by
  unfold Q.eqv pStacked Q.sub Q.add Q.mul Q.one Q.ofInt
  simp only [Nat.one_mul, Int.one_mul, Int.natCast_one, Int.mul_one, Int.natCast_mul, Int.sub_mul, Int.mul_sub, Int.add_mul]
  have e1 : p0.num * (delta.den : Int) * ((p0.den : Int) * (gamma.den : Int)) * (p0.den : Int) *
            ((p0.den : Int) * (gamma.den : Int) * ((p0.den : Int) * (delta.den : Int))) =
            p0.num * ((p0.den : Int) * (delta.den : Int) * ((p0.den : Int) * (gamma.den : Int))) *
            ((p0.den : Int) * (gamma.den : Int) * ((p0.den : Int) * (delta.den : Int))) := by ac_rfl
  have e2 : p0.num * delta.num * ((p0.den : Int) * (gamma.den : Int)) * (p0.den : Int) *
            ((p0.den : Int) * (gamma.den : Int) * ((p0.den : Int) * (delta.den : Int))) =
            p0.num * delta.num * ((p0.den : Int) * (gamma.den : Int)) *
            ((p0.den : Int) * (delta.den : Int) * ((p0.den : Int) * (gamma.den : Int)) * (p0.den : Int)) := by ac_rfl
  have e3 : (p0.den : Int) * gamma.num * ((p0.den : Int) * (delta.den : Int)) * (p0.den : Int) *
            ((p0.den : Int) * (gamma.den : Int) * ((p0.den : Int) * (delta.den : Int))) =
            (p0.den : Int) * gamma.num * ((p0.den : Int) * (delta.den : Int)) *
            ((p0.den : Int) * (delta.den : Int) * ((p0.den : Int) * (gamma.den : Int)) * (p0.den : Int)) := by ac_rfl
  have e4 : p0.num * gamma.num * ((p0.den : Int) * (delta.den : Int)) * (p0.den : Int) *
            ((p0.den : Int) * (gamma.den : Int) * ((p0.den : Int) * (delta.den : Int))) =
            p0.num * gamma.num * ((p0.den : Int) * (delta.den : Int)) *
            ((p0.den : Int) * (delta.den : Int) * ((p0.den : Int) * (gamma.den : Int)) * (p0.den : Int)) := by ac_rfl
  omega

/-- **G3.1 (Exact Gross VOI Factorization):**
`Delta_VOI_gross(p_stacked, p_0) = ((1 - p_0) * gamma - p_0 * delta) * (R + L)`. -/
theorem t_g3_voi_exact_factorization (p0 gamma delta r l : Q) :
    Q.eqv (deltaVoiGross (pStacked p0 gamma delta) p0 r l)
          (Q.mul (Q.sub (Q.mul (Q.sub Q.one p0) gamma) (Q.mul p0 delta)) (Q.add r l)) :=
  Q.eqv_trans (uDecision_diff_eqv _ _ _ _) (Q.mul_eqv_mul (pStacked_sub_p0_eqv p0 gamma delta) (Q.eqv_refl _))

private theorem q_mul_sub_lt_zero_iff (x y s : Q) (hs : 0 < s.num) :
    Q.lt (Q.mul (Q.sub x y) s) Q.zero ↔ Q.lt x y := by
  unfold Q.lt Q.mul Q.sub Q.zero Q.ofInt
  dsimp only
  simp only [Int.natCast_one, Int.mul_one, Int.zero_mul]
  constructor
  · intro hlt
    have hmul : (x.num * (y.den : Int) - y.num * (x.den : Int)) * s.num < 0 * s.num := by
      simp only [Int.zero_mul]
      exact hlt
    have hneg := int_lt_of_mul_lt_mul_right hmul hs
    omega
  · intro hxy
    have hneg : x.num * (y.den : Int) - y.num * (x.den : Int) < 0 := by omega
    have hmul := int_mul_lt_mul_right hneg hs
    simp only [Int.zero_mul] at hmul
    exact hmul

/-- **G3.2 (Exact Negative-VOI Context-Pollution Theorem):**
Under in-context counterfactual stacking (`R + L > 0`), gross VOI is strictly negative
(violating naive Blackwell monotonicity) iff `p_0 * delta > (1 - p_0) * gamma`. -/
theorem t_g3_negative_voi_iff (p0 gamma delta r l : Q) (hStake : 0 < (Q.add r l).num) :
    Q.lt (deltaVoiGross (pStacked p0 gamma delta) p0 r l) Q.zero ↔
    Q.lt (Q.mul (Q.sub Q.one p0) gamma) (Q.mul p0 delta) := by
  have heq := t_g3_voi_exact_factorization p0 gamma delta r l
  have h1 : Q.lt (deltaVoiGross (pStacked p0 gamma delta) p0 r l) Q.zero ↔
            Q.lt (Q.mul (Q.sub (Q.mul (Q.sub Q.one p0) gamma) (Q.mul p0 delta)) (Q.add r l)) Q.zero :=
    ⟨Q.lt_of_eqv_left heq, Q.lt_of_eqv_left (Q.eqv_symm heq)⟩
  rw [h1]
  exact q_mul_sub_lt_zero_iff (Q.mul (Q.sub Q.one p0) gamma) (Q.mul p0 delta) (Q.add r l) hStake

/-- **G3.3 (Immutable KV-Snapshot Restores Nonnegative VOI Universally):**
When counterfactual probes execute on an immutable read-only KV snapshot with monotonic
commit-or-keep (`delta_main = 0`), `Delta_VOI_gross >= 0` for all `p_0 in [0, 1]`, `gamma >= 0`, `R + L >= 0`. -/
theorem t_g3_kv_snapshot_restores_nonneg_voi (p0 gamma r l : Q)
    (hp0Le1 : p0.num ≤ (p0.den : Int)) (hGammaNn : 0 ≤ gamma.num) (hStakeNn : 0 ≤ (Q.add r l).num) :
    Q.le Q.zero (deltaVoiGross (pIsolated p0 gamma) p0 r l) := by
  have heq := t_g3_voi_exact_factorization p0 gamma Q.zero r l
  have hZeroTerm : Q.eqv (Q.sub (Q.mul (Q.sub Q.one p0) gamma) (Q.mul p0 Q.zero))
                         (Q.mul (Q.sub Q.one p0) gamma) := by
    unfold Q.eqv Q.sub Q.mul Q.zero Q.ofInt
    simp only [Int.mul_zero, Int.zero_mul, Int.sub_zero, Nat.mul_one, Int.natCast_mul]
    ac_rfl
  have hIsoEqv := Q.eqv_trans heq (Q.mul_eqv_mul hZeroTerm (Q.eqv_refl _))
  have hNonneg : Q.le Q.zero (Q.mul (Q.mul (Q.sub Q.one p0) gamma) (Q.add r l)) := by
    unfold Q.le Q.mul Q.sub Q.one Q.zero Q.ofInt
    simp only [Int.zero_mul, Int.natCast_one, Int.mul_one, Int.one_mul]
    exact Int.mul_nonneg (Int.mul_nonneg (by omega) hGammaNn) hStakeNn
  exact Q.le_of_eqv_right (Q.eqv_symm hIsoEqv) hNonneg

/-- **G3.4 (Strict Positive VOI under Immutable KV-Snapshot):**
Whenever `p_0 < 1`, `gamma > 0`, and `R + L > 0`, immutable KV-snapshot isolation achieves
strictly positive gross VOI (`Delta_VOI_gross > 0`). -/
theorem t_g3_kv_snapshot_strict_pos_voi (p0 gamma r l : Q)
    (hp0Lt1 : p0.num < (p0.den : Int)) (hGammaPos : 0 < gamma.num) (hStakePos : 0 < (Q.add r l).num) :
    Q.lt Q.zero (deltaVoiGross (pIsolated p0 gamma) p0 r l) := by
  have heq := t_g3_voi_exact_factorization p0 gamma Q.zero r l
  have hZeroTerm : Q.eqv (Q.sub (Q.mul (Q.sub Q.one p0) gamma) (Q.mul p0 Q.zero))
                         (Q.mul (Q.sub Q.one p0) gamma) := by
    unfold Q.eqv Q.sub Q.mul Q.zero Q.ofInt
    simp only [Int.mul_zero, Int.zero_mul, Int.sub_zero, Nat.mul_one, Int.natCast_mul]
    ac_rfl
  have hIsoEqv := Q.eqv_trans heq (Q.mul_eqv_mul hZeroTerm (Q.eqv_refl _))
  have hPos : Q.lt Q.zero (Q.mul (Q.mul (Q.sub Q.one p0) gamma) (Q.add r l)) := by
    unfold Q.lt Q.mul Q.sub Q.one Q.zero Q.ofInt
    simp only [Int.zero_mul, Int.natCast_one, Int.mul_one, Int.one_mul]
    exact Int.mul_pos (Int.mul_pos (by omega) hGammaPos) hStakePos
  exact Q.lt_of_eqv_right (Q.eqv_symm hIsoEqv) hPos

private theorem q_mul_sub_diff_eqv (a b s : Q) :
    Q.eqv (Q.sub (Q.mul a s) (Q.mul (Q.sub a b) s)) (Q.mul b s) := by
  unfold Q.eqv Q.sub Q.mul
  dsimp only
  simp only [Int.natCast_mul, Int.sub_mul]
  have e1 : a.num * s.num * ((a.den : Int) * (b.den : Int) * (s.den : Int)) * ((b.den : Int) * (s.den : Int)) =
            a.num * (b.den : Int) * s.num * ((a.den : Int) * (s.den : Int)) * ((b.den : Int) * (s.den : Int)) := by ac_rfl
  have e2 : b.num * (a.den : Int) * s.num * ((a.den : Int) * (s.den : Int)) * ((b.den : Int) * (s.den : Int)) =
            b.num * s.num * ((a.den : Int) * (s.den : Int) * ((a.den : Int) * (b.den : Int) * (s.den : Int))) := by ac_rfl
  omega

/-- **G3.5 (Exact KV-Snapshot Dominance Margin):**
Immutable KV-snapshot isolation exceeds in-context stacking by exact margin `p_0 * delta * (R + L)`,
strictly dominating in-context stacking whenever `p_0 > 0`, `delta > 0`, and `R + L > 0`. -/
theorem t_g3_kv_snapshot_strictly_dominates_stacked (p0 gamma delta r l : Q)
    (hp0Pos : 0 < p0.num) (hDeltaPos : 0 < delta.num) (hStakePos : 0 < (Q.add r l).num) :
    Q.eqv (Q.sub (deltaVoiGross (pIsolated p0 gamma) p0 r l) (deltaVoiGross (pStacked p0 gamma delta) p0 r l))
          (Q.mul (Q.mul p0 delta) (Q.add r l)) ∧
    Q.lt (deltaVoiGross (pStacked p0 gamma delta) p0 r l) (deltaVoiGross (pIsolated p0 gamma) p0 r l) := by
  have hIsoEq := t_g3_voi_exact_factorization p0 gamma Q.zero r l
  have hStkEq := t_g3_voi_exact_factorization p0 gamma delta r l
  have hZeroTerm : Q.eqv (Q.sub (Q.mul (Q.sub Q.one p0) gamma) (Q.mul p0 Q.zero))
                         (Q.mul (Q.sub Q.one p0) gamma) := by
    unfold Q.eqv Q.sub Q.mul Q.zero Q.ofInt
    simp only [Int.mul_zero, Int.zero_mul, Int.sub_zero, Nat.mul_one, Int.natCast_mul]
    ac_rfl
  have hIsoSimp := Q.eqv_trans hIsoEq (Q.mul_eqv_mul hZeroTerm (Q.eqv_refl _))
  have hDiff := q_mul_sub_diff_eqv (Q.mul (Q.sub Q.one p0) gamma) (Q.mul p0 delta) (Q.add r l)
  have hExact := Q.eqv_trans (Q.sub_eqv_sub hIsoSimp hStkEq) hDiff
  refine ⟨hExact, ?_⟩
  have hMarginPos : Q.lt Q.zero (Q.mul (Q.mul p0 delta) (Q.add r l)) := by
    unfold Q.lt Q.mul Q.zero Q.ofInt
    simp only [Int.zero_mul, Int.natCast_one, Int.mul_one]
    exact Int.mul_pos (Int.mul_pos hp0Pos hDeltaPos) hStakePos
  exact (Q.lt_iff_sub_pos _ _).mpr (Q.lt_of_eqv_right (Q.eqv_symm hExact) hMarginPos)

/-! ## Section 4 (Group 4): Two-Sided Empirical Lamppost Bracket `[C_lower, C_upper]` -/

/-- Exact rational reliability `R_eff(k, N_eff) = (k * N_eff) / (1 + k * N_eff)`. -/
def rEff (k nEff : Q) (hk : 0 < k.num) (hn : 0 ≤ nEff.num) : Q :=
  Q.divPos (Q.mul k nEff) (Q.add Q.one (Q.mul k nEff)) (by
    unfold Q.add Q.mul Q.one Q.ofInt
    simp only [Int.one_mul, Int.natCast_one, Int.mul_one]
    have hd : (0 : Int) < ((k.den * nEff.den : Nat) : Int) := by
      have := Nat.mul_pos k.den_pos nEff.den_pos
      omega
    have hkn : 0 ≤ k.num * nEff.num := Int.mul_nonneg (by omega) hn
    omega)

/-- Closed-box reliability ceiling `R_cap(k, rho_self) = k / (rho_self + k)`. -/
def rCap (k rhoSelf : Q) (hk : 0 < k.num) (hr : 0 < rhoSelf.num) : Q :=
  Q.divPos k (Q.add rhoSelf k) (by
    unfold Q.add
    dsimp only
    have h1 : 0 < rhoSelf.num * (k.den : Int) := Int.mul_pos hr (Q.den_int_pos k)
    have h2 : 0 < k.num * (rhoSelf.den : Int) := Int.mul_pos hk (Q.den_int_pos rhoSelf)
    omega)

/-- Exact minimal breakout depth `m_0 = floor((1 - rho_ext) / (rho_self - rho_ext)) + 1`. -/
def mBreakout (rhoExt rhoSelf : Q) : Nat :=
  ((rhoExt.den - rhoExt.num.toNat) * rhoSelf.den) /
    (rhoSelf.num.toNat * rhoExt.den - rhoExt.num.toNat * rhoSelf.den) + 1

private theorem q_mul_one_add_lt_iff (a b : Q) :
    Q.lt (Q.mul a (Q.add Q.one b)) (Q.mul b (Q.add Q.one a)) ↔ Q.lt a b := by
  unfold Q.lt Q.mul Q.add Q.one Q.ofInt
  dsimp only
  simp only [Nat.one_mul, Int.one_mul, Int.natCast_one, Int.mul_one, Int.natCast_mul, Int.mul_add, Int.add_mul]
  have e1 : a.num * (b.den : Int) * ((b.den : Int) * (a.den : Int)) =
            a.num * (b.den : Int) * ((a.den : Int) * (b.den : Int)) := by ac_rfl
  have e2 : a.num * b.num * ((b.den : Int) * (a.den : Int)) =
            b.num * a.num * ((a.den : Int) * (b.den : Int)) := by ac_rfl
  have hpos : 0 < (a.den : Int) * (b.den : Int) := Int.mul_pos (Q.den_int_pos a) (Q.den_int_pos b)
  constructor
  · intro h
    have h1 : a.num * (b.den : Int) * ((a.den : Int) * (b.den : Int)) <
              b.num * (a.den : Int) * ((a.den : Int) * (b.den : Int)) := by omega
    exact int_lt_of_mul_lt_mul_right h1 hpos
  · intro h
    have h1 := int_mul_lt_mul_right h hpos
    omega

/-- **G4.1 (Strict Monotonicity of Reliability `R_eff`):**
For `k > 0` and `x, y >= 0`, `x < y ↔ R_eff(k, x) < R_eff(k, y)`. -/
theorem t_g4_reff_strict_mono (k x y : Q) (hk : 0 < k.num) (hx : 0 ≤ x.num) (hy : 0 ≤ y.num) :
    Q.lt x y ↔ Q.lt (rEff k x hk hx) (rEff k y hk hy) := by
  unfold rEff
  have hdx : 0 < (Q.add Q.one (Q.mul k x)).num := by
    unfold Q.add Q.mul Q.one Q.ofInt
    simp only [Int.one_mul, Int.natCast_one, Int.mul_one]
    have hd : (0 : Int) < ((k.den * x.den : Nat) : Int) := by
      have := Nat.mul_pos k.den_pos x.den_pos; omega
    have hkx : 0 ≤ k.num * x.num := Int.mul_nonneg (by omega) hx
    omega
  have hdy : 0 < (Q.add Q.one (Q.mul k y)).num := by
    unfold Q.add Q.mul Q.one Q.ofInt
    simp only [Int.one_mul, Int.natCast_one, Int.mul_one]
    have hd : (0 : Int) < ((k.den * y.den : Nat) : Int) := by
      have := Nat.mul_pos k.den_pos y.den_pos; omega
    have hky : 0 ≤ k.num * y.num := Int.mul_nonneg (by omega) hy
    omega
  rw [Q.divPos_lt_iff hdx]
  have hrhs : Q.eqv (Q.mul (Q.divPos (Q.mul k y) (Q.add Q.one (Q.mul k y)) hdy) (Q.add Q.one (Q.mul k x)))
                    (Q.divPos (Q.mul (Q.mul k y) (Q.add Q.one (Q.mul k x))) (Q.add Q.one (Q.mul k y)) hdy) := by
    unfold Q.eqv Q.divPos Q.mul Q.invPos
    simp only [Int.natCast_mul]
    ac_rfl
  have hStep : Q.lt (Q.mul k x) (Q.mul (Q.divPos (Q.mul k y) (Q.add Q.one (Q.mul k y)) hdy) (Q.add Q.one (Q.mul k x))) ↔
               Q.lt (Q.mul (Q.mul k x) (Q.add Q.one (Q.mul k y))) (Q.mul (Q.mul k y) (Q.add Q.one (Q.mul k x))) := by
    constructor
    · intro h
      exact (Q.lt_divPos_iff hdy).mp (Q.lt_of_eqv_right hrhs h)
    · intro h
      exact Q.lt_of_eqv_right (Q.eqv_symm hrhs) ((Q.lt_divPos_iff hdy).mpr h)
  rw [hStep, q_mul_one_add_lt_iff (Q.mul k x) (Q.mul k y)]
  constructor
  · intro h
    exact Q.mul_lt_mul_pos_left h hk
  · intro h
    unfold Q.lt Q.mul at *
    simp only [Int.natCast_mul] at h
    have hpos : 0 < k.num * (k.den : Int) := Int.mul_pos hk (Q.den_int_pos k)
    have e1 : k.num * x.num * ((k.den : Int) * (y.den : Int)) =
              x.num * (y.den : Int) * (k.num * (k.den : Int)) := by ac_rfl
    have e2 : k.num * y.num * ((k.den : Int) * (x.den : Int)) =
              y.num * (x.den : Int) * (k.num * (k.den : Int)) := by ac_rfl
    exact int_lt_of_mul_lt_mul_right (by omega) hpos

/-- Helper: `R_eff(k, 1 / rho_self) = R_cap(k, rho_self)`. -/
theorem t_g4_reff_inv_rho_eqv_rcap (k rhoSelf : Q) (hk : 0 < k.num) (hr : 0 < rhoSelf.num) :
    Q.eqv (rEff k (Q.invPos rhoSelf hr) hk (by unfold Q.invPos; dsimp only; have := Q.den_int_pos rhoSelf; omega))
          (rCap k rhoSelf hk hr) := by
  unfold Q.eqv rEff rCap Q.divPos Q.mul Q.invPos Q.add Q.one Q.ofInt
  dsimp only
  have htoR : ((rhoSelf.num.toNat : Nat) : Int) = rhoSelf.num := by omega
  have h1Pos : 0 < ((k.den * rhoSelf.num.toNat : Nat) : Int) + k.num * (rhoSelf.den : Int) := by
    have hkd : 0 < k.den := k.den_pos
    have hrn : 0 < rhoSelf.num.toNat := by omega
    have hkm : 0 < k.num * (rhoSelf.den : Int) := Int.mul_pos hk (Q.den_int_pos rhoSelf)
    have hdm : 0 < k.den * rhoSelf.num.toNat := Nat.mul_pos hkd hrn
    omega
  have h2Pos : 0 < rhoSelf.num * (k.den : Int) + k.num * (rhoSelf.den : Int) := by
    have h1 := Int.mul_pos hr (Q.den_int_pos k)
    have h2 := Int.mul_pos hk (Q.den_int_pos rhoSelf)
    omega
  have hto1 : (((((k.den : Int) * rhoSelf.num + k.num * (rhoSelf.den : Int)).toNat : Nat) : Int)) =
              (k.den : Int) * rhoSelf.num + k.num * (rhoSelf.den : Int) := by
    simp only [Int.natCast_mul, htoR] at h1Pos
    omega
  have hto2 : (((rhoSelf.num * (k.den : Int) + k.num * (rhoSelf.den : Int)).toNat : Nat) : Int) =
              rhoSelf.num * (k.den : Int) + k.num * (rhoSelf.den : Int) := by omega
  simp only [Nat.one_mul, Int.one_mul, Int.natCast_one, Int.mul_one, Int.natCast_mul, htoR, hto1, hto2]
  have eSum : (k.den : Int) * rhoSelf.num + k.num * (rhoSelf.den : Int) =
              rhoSelf.num * (k.den : Int) + k.num * (rhoSelf.den : Int) := by
    rw [Int.mul_comm (k.den : Int) rhoSelf.num]
  rw [eSum]
  ac_rfl

theorem neff_num_nonneg (m : Nat) (rho : Q) (hnn : 0 ≤ rho.num) :
    0 ≤ (neff m rho hnn).num := by
  unfold neff
  exact Int.mul_nonneg (by omega) (by have := Q.den_int_pos rho; omega)

theorem q_pos_of_pos_le {a b : Q} (ha : 0 < a.num) (hle : Q.le a b) : 0 < b.num := by
  unfold Q.le at hle
  have h1 : 0 < a.num * (b.den : Int) := Int.mul_pos ha (Q.den_int_pos b)
  if hp : 0 < b.num then exact hp
  else
    have := Q.den_int_pos a
    have h := int_mul_le_mul_right (by omega : b.num ≤ 0) (by omega : (0 : Int) ≤ (a.den : Int))
    simp only [Int.zero_mul] at h
    omega

theorem q_pos_of_nonneg_lt {a b : Q} (ha : 0 ≤ a.num) (hlt : Q.lt a b) : 0 < b.num := by
  unfold Q.lt at hlt
  have h0 : 0 ≤ a.num * (b.den : Int) := Int.mul_nonneg ha (by have := Q.den_int_pos b; omega)
  if hp : 0 < b.num then exact hp
  else
    have := Q.den_int_pos a
    have h := int_mul_le_mul_right (by omega : b.num ≤ 0) (by omega : (0 : Int) ≤ (a.den : Int))
    simp only [Int.zero_mul] at h
    omega

/-- **G4.2 (Correlated Closed-Box Self-Feedback Reliability Cap):**
Under correlated self-feedback `0 < rho_self <= rho <= 1` and `k > 0`:
(1) `R_eff(m, rho) <= R_cap(rho_self) < 1` for all `m >= 1`,
(2) strictly `R_eff(m, rho) < R_cap(rho_self)` whenever `rho < 1`. -/
theorem t_g4_self_feedback_rcap_bound (m : Nat) (hm : 1 ≤ m) (k rhoSelf rho : Q)
    (hk : 0 < k.num) (hrSelfPos : 0 < rhoSelf.num) (hSelfLe : Q.le rhoSelf rho)
    (hRhoLe1 : rho.num ≤ (rho.den : Int)) :
    let hRhoPos : 0 < rho.num := q_pos_of_pos_le hrSelfPos hSelfLe
    let hRhoNn : 0 ≤ rho.num := Int.le_of_lt hRhoPos
    Q.le (rEff k (neff m rho hRhoNn) hk (neff_num_nonneg m rho hRhoNn)) (rCap k rhoSelf hk hrSelfPos) ∧
    Q.lt (rCap k rhoSelf hk hrSelfPos) Q.one ∧
    (rho.num < (rho.den : Int) →
      Q.lt (rEff k (neff m rho hRhoNn) hk (neff_num_nonneg m rho hRhoNn)) (rCap k rhoSelf hk hrSelfPos)) := by
  intro hRhoPos hRhoNn
  have hNeffNn := neff_num_nonneg m rho hRhoNn
  have hInvLe : Q.le (Q.invPos rho hRhoPos) (Q.invPos rhoSelf hrSelfPos) := by
    unfold Q.le Q.invPos at *
    dsimp only at *
    have hto1 : ((rho.num.toNat : Nat) : Int) = rho.num := by omega
    have hto2 : ((rhoSelf.num.toNat : Nat) : Int) = rhoSelf.num := by omega
    rw [hto1, hto2]
    have e1 : (rho.den : Int) * rhoSelf.num = rhoSelf.num * (rho.den : Int) := Int.mul_comm _ _
    have e2 : (rhoSelf.den : Int) * rho.num = rho.num * (rhoSelf.den : Int) := Int.mul_comm _ _
    omega
  have hNeffLeInv : Q.le (neff m rho hRhoNn) (Q.invPos rhoSelf hrSelfPos) :=
    Q.le_trans (t_g1_neff_le_inv_rho m hm rho hRhoPos hRhoLe1) hInvLe
  have hInvNn : 0 ≤ (Q.invPos rhoSelf hrSelfPos).num := by
    unfold Q.invPos
    dsimp only
    have := Q.den_int_pos rhoSelf
    omega
  have hCapEqv := t_g4_reff_inv_rho_eqv_rcap k rhoSelf hk hrSelfPos
  refine ⟨?_, ?_, ?_⟩
  · -- Non-strict bound `R_eff <= R_cap`
    if hlt : Q.lt (neff m rho (by omega)) (Q.invPos rhoSelf hrSelfPos) then
      exact Q.le_of_lt (Q.lt_of_eqv_right hCapEqv ((t_g4_reff_strict_mono k _ _ hk hNeffNn hInvNn).mp hlt))
    else
      have heqv : Q.eqv (neff m rho (by omega)) (Q.invPos rhoSelf hrSelfPos) := by
        unfold Q.le Q.lt Q.eqv at *
        omega
      have hReflEq : Q.eqv (rEff k (neff m rho (by omega)) hk hNeffNn)
                           (rEff k (Q.invPos rhoSelf hrSelfPos) hk hInvNn) := by
        if h1 : Q.lt (rEff k (neff m rho (by omega)) hk hNeffNn) (rEff k (Q.invPos rhoSelf hrSelfPos) hk hInvNn) then
          have := (t_g4_reff_strict_mono k _ _ hk hNeffNn hInvNn).mpr h1
          unfold Q.lt Q.eqv at *; omega
        else if h2 : Q.lt (rEff k (Q.invPos rhoSelf hrSelfPos) hk hInvNn) (rEff k (neff m rho (by omega)) hk hNeffNn) then
          have := (t_g4_reff_strict_mono k _ _ hk hInvNn hNeffNn).mpr h2
          unfold Q.lt Q.eqv at *; omega
        else
          unfold Q.lt Q.eqv at *; omega
      exact Q.le_of_eqv_left (Q.eqv_symm (Q.eqv_trans hReflEq hCapEqv)) (Q.le_refl _)
  · -- Strict ceiling `R_cap < 1`
    unfold Q.lt rCap Q.divPos Q.mul Q.invPos Q.add Q.one Q.ofInt
    have hDenPos : 0 < rhoSelf.num * (k.den : Int) + k.num * (rhoSelf.den : Int) := by
      have h1 := Int.mul_pos hrSelfPos (Q.den_int_pos k)
      have h2 := Int.mul_pos hk (Q.den_int_pos rhoSelf)
      omega
    have hto : (((rhoSelf.num * (k.den : Int) + k.num * (rhoSelf.den : Int)).toNat : Nat) : Int) =
               rhoSelf.num * (k.den : Int) + k.num * (rhoSelf.den : Int) := by omega
    simp only [Int.natCast_one, Int.mul_one, Int.one_mul, Int.natCast_mul, hto, Int.mul_add]
    have hpos : 0 < (k.den : Int) * (rhoSelf.num * (k.den : Int)) :=
      Int.mul_pos (Q.den_int_pos k) (Int.mul_pos hrSelfPos (Q.den_int_pos k))
    have e1 : k.num * ((rhoSelf.den : Int) * (k.den : Int)) =
              (k.den : Int) * (k.num * (rhoSelf.den : Int)) := by ac_rfl
    omega
  · -- Strict bound `R_eff < R_cap` whenever `rho < 1`
    intro hRhoLt1
    have hStrictNeff := Q.lt_of_lt_of_le (t_g1_neff_lt_inv_rho_strict m hm rho hRhoPos hRhoLt1) hInvLe
    exact Q.lt_of_eqv_right hCapEqv ((t_g4_reff_strict_mono k _ _ hk hNeffNn hInvNn).mp hStrictNeff)

private theorem nat_breakout_gt (reN reD rsN rsD m : Nat)
    (hreLtD : reN < reD) (hdiffPos : 0 < rsN * reD - reN * rsD)
    (hm : ((reD - reN) * rsD) / (rsN * reD - reN * rsD) + 1 ≤ m) :
    rsD * (reD + (m - 1) * reN) < m * reD * rsN := by
  have hm1 : 1 ≤ m := Nat.le_trans (Nat.succ_le_succ (Nat.zero_le _)) hm
  have hdiv := Nat.div_add_mod ((reD - reN) * rsD) (rsN * reD - reN * rsD)
  have hmod := Nat.mod_lt ((reD - reN) * rsD) hdiffPos
  have hm_mul : (reD - reN) * rsD < m * (rsN * reD - reN * rsD) := by
    have h1 : (reD - reN) * rsD <
              (((reD - reN) * rsD) / (rsN * reD - reN * rsD) + 1) * (rsN * reD - reN * rsD) := by
      rw [Nat.add_mul, Nat.one_mul, Nat.mul_comm (((reD - reN) * rsD) / (rsN * reD - reN * rsD))]
      omega
    have h2 : (((reD - reN) * rsD) / (rsN * reD - reN * rsD) + 1) * (rsN * reD - reN * rsD) ≤
              m * (rsN * reD - reN * rsD) := Nat.mul_le_mul_right _ hm
    omega
  have hstep1 : m * (rsN * reD) = m * (reN * rsD) + m * (rsN * reD - reN * rsD) := by
    have hadd : reN * rsD + (rsN * reD - reN * rsD) = rsN * reD := by omega
    calc m * (rsN * reD)
      _ = m * (reN * rsD + (rsN * reD - reN * rsD)) := by rw [hadd]
      _ = m * (reN * rsD) + m * (rsN * reD - reN * rsD) := Nat.mul_add _ _ _
  have hstep2 : (reD - reN) * rsD + reN * rsD = reD * rsD := by
    have hadd : reD - reN + reN = reD := by omega
    calc (reD - reN) * rsD + reN * rsD
      _ = (reD - reN + reN) * rsD := by rw [Nat.add_mul]
      _ = reD * rsD := by rw [hadd]
  have hstep3 : rsD * (reD + (m - 1) * reN) + reN * rsD = reD * rsD + m * (reN * rsD) := by
    have hm_split : (m - 1) + 1 = m := by omega
    calc rsD * (reD + (m - 1) * reN) + reN * rsD
      _ = rsD * reD + rsD * ((m - 1) * reN) + reN * rsD := by rw [Nat.mul_add]
      _ = reD * rsD + ((m - 1) + 1) * (reN * rsD) := by
          rw [Nat.add_mul, Nat.one_mul, Nat.mul_comm rsD reD]
          have e : rsD * ((m - 1) * reN) = (m - 1) * (reN * rsD) := by ac_rfl
          omega
      _ = reD * rsD + m * (reN * rsD) := by rw [hm_split]
  have eR : m * reD * rsN = m * (rsN * reD) := by ac_rfl
  omega

private theorem nat_breakout_le (reN reD rsN rsD m : Nat)
    (hreLtD : reN < reD) (hdiffPos : 0 < rsN * reD - reN * rsD)
    (hm1 : 1 ≤ m) (hmLt : m < ((reD - reN) * rsD) / (rsN * reD - reN * rsD) + 1) :
    m * reD * rsN ≤ rsD * (reD + (m - 1) * reN) := by
  have hdiv := Nat.div_add_mod ((reD - reN) * rsD) (rsN * reD - reN * rsD)
  have hm_le : m * (rsN * reD - reN * rsD) ≤ (reD - reN) * rsD := by
    have hmLeDiv : m ≤ ((reD - reN) * rsD) / (rsN * reD - reN * rsD) := by omega
    have h1 := Nat.mul_le_mul_right (rsN * reD - reN * rsD) hmLeDiv
    rw [Nat.mul_comm (((reD - reN) * rsD) / (rsN * reD - reN * rsD))] at h1
    omega
  have hstep1 : m * (rsN * reD) = m * (reN * rsD) + m * (rsN * reD - reN * rsD) := by
    have hadd : reN * rsD + (rsN * reD - reN * rsD) = rsN * reD := by omega
    calc m * (rsN * reD)
      _ = m * (reN * rsD + (rsN * reD - reN * rsD)) := by rw [hadd]
      _ = m * (reN * rsD) + m * (rsN * reD - reN * rsD) := Nat.mul_add _ _ _
  have hstep2 : (reD - reN) * rsD + reN * rsD = reD * rsD := by
    have hadd : reD - reN + reN = reD := by omega
    calc (reD - reN) * rsD + reN * rsD
      _ = (reD - reN + reN) * rsD := by rw [Nat.add_mul]
      _ = reD * rsD := by rw [hadd]
  have hstep3 : rsD * (reD + (m - 1) * reN) + reN * rsD = reD * rsD + m * (reN * rsD) := by
    have hm_split : (m - 1) + 1 = m := by omega
    calc rsD * (reD + (m - 1) * reN) + reN * rsD
      _ = rsD * reD + rsD * ((m - 1) * reN) + reN * rsD := by rw [Nat.mul_add]
      _ = reD * rsD + ((m - 1) + 1) * (reN * rsD) := by
          rw [Nat.add_mul, Nat.one_mul, Nat.mul_comm rsD reD]
          have e : rsD * ((m - 1) * reN) = (m - 1) * (reN * rsD) := by ac_rfl
          omega
      _ = reD * rsD + m * (reN * rsD) := by rw [hm_split]
  have eL : m * reD * rsN = m * (rsN * reD) := by ac_rfl
  omega

/-- **G4.3 (Orthogonal External Verifier Breakout — Tight Constructive `m_0`):**
For any `0 <= rho_ext < rho_self <= 1` and `k > 0`, `m_0 = mBreakout rho_ext rho_self >= 1`
is the exact minimal breakout depth:
(1) For all `m >= m_0`, external `N_eff(m, rho_ext) > 1 / rho_self` and `R_eff(m, rho_ext) > R_cap(rho_self)`,
    strictly beating EVERY closed-box correlated run `(m', rho)` with `m' >= 1, rho_self <= rho <= 1`.
(2) Tightness below `m_0`: for all `1 <= m < m_0`, `N_eff(m, rho_ext) <= 1 / rho_self`
    and `R_eff(m, rho_ext) <= R_cap(rho_self)`. -/
theorem t_g4_external_breakout_exact (k rhoExt rhoSelf : Q)
    (hk : 0 < k.num) (hExtNn : 0 ≤ rhoExt.num) (hExtLtSelf : Q.lt rhoExt rhoSelf)
    (hSelfLe1 : rhoSelf.num ≤ (rhoSelf.den : Int)) :
    let hSelfPos : 0 < rhoSelf.num := q_pos_of_nonneg_lt hExtNn hExtLtSelf
    let m0 := mBreakout rhoExt rhoSelf
    1 ≤ m0 ∧
    (∀ m : Nat, m0 ≤ m →
      Q.lt (Q.invPos rhoSelf hSelfPos) (neff m rhoExt hExtNn) ∧
      Q.lt (rCap k rhoSelf hk hSelfPos) (rEff k (neff m rhoExt hExtNn) hk (neff_num_nonneg m rhoExt hExtNn)) ∧
      (∀ m' : Nat, 1 ≤ m' → ∀ rho : Q, ∀ (hSelfLeRho : Q.le rhoSelf rho), rho.num ≤ (rho.den : Int) →
        let hRhoNn : 0 ≤ rho.num := Int.le_of_lt (q_pos_of_pos_le hSelfPos hSelfLeRho)
        Q.lt (neff m' rho hRhoNn) (neff m rhoExt hExtNn) ∧
        Q.lt (rEff k (neff m' rho hRhoNn) hk (neff_num_nonneg m' rho hRhoNn))
             (rEff k (neff m rhoExt hExtNn) hk (neff_num_nonneg m rhoExt hExtNn)))) ∧
    (∀ m : Nat, 1 ≤ m → m < m0 →
      Q.le (neff m rhoExt hExtNn) (Q.invPos rhoSelf hSelfPos) ∧
      Q.le (rEff k (neff m rhoExt hExtNn) hk (neff_num_nonneg m rhoExt hExtNn)) (rCap k rhoSelf hk hSelfPos)) := by
  intro hSelfPos m0
  have hreN : ((rhoExt.num.toNat : Nat) : Int) = rhoExt.num := by omega
  have hrsN : ((rhoSelf.num.toNat : Nat) : Int) = rhoSelf.num := by omega
  have hcrossNat : rhoExt.num.toNat * rhoSelf.den < rhoSelf.num.toNat * rhoExt.den := by
    unfold Q.lt at hExtLtSelf
    rw [← hreN, ← hrsN] at hExtLtSelf
    have hint : ((rhoExt.num.toNat * rhoSelf.den : Nat) : Int) < ((rhoSelf.num.toNat * rhoExt.den : Nat) : Int) := by
      simpa only [Int.natCast_mul] using hExtLtSelf
    omega
  have hreLtD : rhoExt.num.toNat < rhoExt.den := by
    have h2 : rhoSelf.num.toNat * rhoExt.den ≤ rhoSelf.den * rhoExt.den :=
      Nat.mul_le_mul_right rhoExt.den (by omega)
    have h3 : rhoExt.num.toNat * rhoSelf.den < rhoExt.den * rhoSelf.den := by
      have : rhoSelf.den * rhoExt.den = rhoExt.den * rhoSelf.den := Nat.mul_comm _ _
      omega
    exact nat_lt_of_mul_lt_mul_right h3
  have hdiffPos : 0 < rhoSelf.num.toNat * rhoExt.den - rhoExt.num.toNat * rhoSelf.den := by omega
  have hInvNn : 0 ≤ (Q.invPos rhoSelf hSelfPos).num := by
    unfold Q.invPos; dsimp only; have := Q.den_int_pos rhoSelf; omega
  have hCapEqv := t_g4_reff_inv_rho_eqv_rcap k rhoSelf hk hSelfPos
  refine ⟨by simp only [m0, mBreakout]; exact Nat.succ_le_succ (Nat.zero_le _), ?_, ?_⟩
  · intro m hm
    have hExtNeffNn := neff_num_nonneg m rhoExt hExtNn
    have hBreakNeff : Q.lt (Q.invPos rhoSelf hSelfPos) (neff m rhoExt hExtNn) := by
      unfold Q.lt Q.invPos neff
      dsimp only
      have hnat := nat_breakout_gt rhoExt.num.toNat rhoExt.den rhoSelf.num.toNat rhoSelf.den m hreLtD hdiffPos hm
      have hint : ((rhoSelf.den * (rhoExt.den + (m - 1) * rhoExt.num.toNat) : Nat) : Int) <
                  ((m * rhoExt.den * rhoSelf.num.toNat : Nat) : Int) := by omega
      simp only [Int.natCast_mul, Int.natCast_add] at hint
      exact hint
    have hBreakReff : Q.lt (rCap k rhoSelf hk hSelfPos) (rEff k (neff m rhoExt hExtNn) hk hExtNeffNn) :=
      Q.lt_of_eqv_left hCapEqv ((t_g4_reff_strict_mono k _ _ hk hInvNn hExtNeffNn).mp hBreakNeff)
    refine ⟨hBreakNeff, hBreakReff, ?_⟩
    intro m' hm' rho hSelfLeRho hRhoLe1 hRhoNn
    have hBox := t_g4_self_feedback_rcap_bound m' hm' k rhoSelf rho hk hSelfPos hSelfLeRho hRhoLe1
    have hRhoPos : 0 < rho.num := q_pos_of_pos_le hSelfPos hSelfLeRho
    have hBoxNeffLe : Q.le (neff m' rho hRhoNn) (Q.invPos rhoSelf hSelfPos) := by
      have h1 := t_g1_neff_le_inv_rho m' hm' rho hRhoPos hRhoLe1
      have h2 : Q.le (Q.invPos rho hRhoPos) (Q.invPos rhoSelf hSelfPos) := by
        unfold Q.le Q.invPos at *
        dsimp only at *
        have hto1 : ((rho.num.toNat : Nat) : Int) = rho.num := by omega
        have hto2 : ((rhoSelf.num.toNat : Nat) : Int) = rhoSelf.num := by omega
        rw [hto1, hto2]
        have e1 : (rho.den : Int) * rhoSelf.num = rhoSelf.num * (rho.den : Int) := Int.mul_comm _ _
        have e2 : (rhoSelf.den : Int) * rho.num = rho.num * (rhoSelf.den : Int) := Int.mul_comm _ _
        omega
      exact Q.le_trans h1 h2
    exact ⟨Q.lt_of_le_of_lt hBoxNeffLe hBreakNeff, Q.lt_of_le_of_lt hBox.1 hBreakReff⟩
  · -- Tightness below `m0`
    intro m hm1 hmLt
    have hExtNeffNn := neff_num_nonneg m rhoExt hExtNn
    have hLeNeff : Q.le (neff m rhoExt hExtNn) (Q.invPos rhoSelf hSelfPos) := by
      unfold Q.le neff Q.invPos
      dsimp only
      have hnat := nat_breakout_le rhoExt.num.toNat rhoExt.den rhoSelf.num.toNat rhoSelf.den m hreLtD hdiffPos hm1 hmLt
      have hint : ((m * rhoExt.den * rhoSelf.num.toNat : Nat) : Int) ≤
                  ((rhoSelf.den * (rhoExt.den + (m - 1) * rhoExt.num.toNat) : Nat) : Int) := by omega
      simp only [Int.natCast_mul, Int.natCast_add] at hint
      exact hint
    refine ⟨hLeNeff, ?_⟩
    if hlt : Q.lt (neff m rhoExt hExtNn) (Q.invPos rhoSelf hSelfPos) then
      exact Q.le_of_lt (Q.lt_of_eqv_right hCapEqv ((t_g4_reff_strict_mono k _ _ hk hExtNeffNn hInvNn).mp hlt))
    else
      have heqv : Q.eqv (neff m rhoExt hExtNn) (Q.invPos rhoSelf hSelfPos) := by
        unfold Q.le Q.lt Q.eqv at *; omega
      have hReflEq : Q.eqv (rEff k (neff m rhoExt hExtNn) hk hExtNeffNn)
                           (rEff k (Q.invPos rhoSelf hSelfPos) hk hInvNn) := by
        if h1 : Q.lt (rEff k (neff m rhoExt hExtNn) hk hExtNeffNn) (rEff k (Q.invPos rhoSelf hSelfPos) hk hInvNn) then
          have := (t_g4_reff_strict_mono k _ _ hk hExtNeffNn hInvNn).mpr h1
          unfold Q.lt Q.eqv at *; omega
        else if h2 : Q.lt (rEff k (Q.invPos rhoSelf hSelfPos) hk hInvNn) (rEff k (neff m rhoExt hExtNn) hk hExtNeffNn) then
          have := (t_g4_reff_strict_mono k _ _ hk hInvNn hExtNeffNn).mpr h2
          unfold Q.lt Q.eqv at *; omega
        else
          unfold Q.lt Q.eqv at *; omega
      exact Q.le_of_eqv_left (Q.eqv_symm (Q.eqv_trans hReflEq hCapEqv)) (Q.le_refl _)

/-- **G4.4 (Two-Sided Empirical Lamppost Bracket Narrowing):**
For `0 < C_lower`, `0 < C_upper`, compression factor `gamma > 1`, and `C_lower <= C_upper / gamma`,
setting `C_upper' = C_upper / gamma`:
(1) preserves bracket validity `C_lower <= C_upper'`,
(2) strictly lowers the upper bound `C_upper' < C_upper`,
(3) strictly narrows bracket width `C_upper' - C_lower < C_upper - C_lower`,
(4) strictly reduces the lamppost ratio `C_upper' / C_lower < C_upper / C_lower`. -/
theorem t_g4_lamppost_bracket_narrowing (cLower cUpper gamma : Q)
    (hLowPos : 0 < cLower.num) (hUpPos : 0 < cUpper.num) (hGamGt1 : Q.lt Q.one gamma)
    (hGamPos : 0 < gamma.num)
    (hFeas : Q.le cLower (Q.divPos cUpper gamma hGamPos)) :
    let cUp' := Q.divPos cUpper gamma hGamPos
    Q.le cLower cUp' ∧
    Q.lt cUp' cUpper ∧
    Q.lt (Q.sub cUp' cLower) (Q.sub cUpper cLower) ∧
    Q.lt (Q.divPos cUp' cLower hLowPos) (Q.divPos cUpper cLower hLowPos) := by
  intro cUp'
  have hUpStrict : Q.lt cUp' cUpper := by
    rw [Q.divPos_lt_iff hGamPos]
    have h1 := Q.mul_lt_mul_pos_left hGamGt1 hUpPos
    have heq : Q.eqv (Q.mul cUpper Q.one) cUpper := by
      unfold Q.eqv Q.mul Q.one Q.ofInt
      simp only [Int.mul_one, Nat.mul_one]
    exact Q.lt_of_eqv_left heq h1
  have hWidth : Q.lt (Q.sub cUp' cLower) (Q.sub cUpper cLower) := by
    unfold Q.lt Q.sub at *
    simp only [Int.natCast_mul, Int.sub_mul]
    have hmul := int_mul_lt_mul_right hUpStrict (Int.mul_pos (Q.den_int_pos cLower) (Q.den_int_pos cLower))
    have e1 : cUp'.num * (cLower.den : Int) * ((cUpper.den : Int) * (cLower.den : Int)) =
              cUp'.num * (cUpper.den : Int) * ((cLower.den : Int) * (cLower.den : Int)) := by ac_rfl
    have e2 : cUpper.num * (cLower.den : Int) * ((cUp'.den : Int) * (cLower.den : Int)) =
              cUpper.num * (cUp'.den : Int) * ((cLower.den : Int) * (cLower.den : Int)) := by ac_rfl
    have e3 : cLower.num * (cUp'.den : Int) * ((cUpper.den : Int) * (cLower.den : Int)) =
              cLower.num * (cUpper.den : Int) * ((cUp'.den : Int) * (cLower.den : Int)) := by ac_rfl
    omega
  have hRatio : Q.lt (Q.divPos cUp' cLower hLowPos) (Q.divPos cUpper cLower hLowPos) := by
    unfold Q.divPos
    have hInvPos : 0 < (Q.invPos cLower hLowPos).num := by
      unfold Q.invPos; exact Q.den_int_pos cLower
    exact Q.mul_lt_mul_pos_right hUpStrict hInvPos
  exact ⟨hFeas, hUpStrict, hWidth, hRatio⟩

/-- **G4.5 (Converse — Non-Compressive Factor `0 < gamma <= 1` Never Narrows the Bracket):**
For `0 < C_lower`, `0 < C_upper`, and `0 < gamma <= 1`, `C_upper' = C_upper / gamma` never lowers
the upper bound, width, or lamppost ratio; and for `0 < gamma < 1` it strictly widens all three. -/
theorem t_g4_lamppost_bracket_converse (cLower cUpper gamma : Q)
    (hLowPos : 0 < cLower.num) (hUpPos : 0 < cUpper.num)
    (hGamPos : 0 < gamma.num) (hGamLe1 : Q.le gamma Q.one) :
    let cUp' := Q.divPos cUpper gamma hGamPos
    Q.le cUpper cUp' ∧
    Q.le (Q.sub cUpper cLower) (Q.sub cUp' cLower) ∧
    Q.le (Q.divPos cUpper cLower hLowPos) (Q.divPos cUp' cLower hLowPos) ∧
    (Q.lt gamma Q.one →
      Q.lt cUpper cUp' ∧
      Q.lt (Q.sub cUpper cLower) (Q.sub cUp' cLower) ∧
      Q.lt (Q.divPos cUpper cLower hLowPos) (Q.divPos cUp' cLower hLowPos)) := by
  intro cUp'
  have hUpLe : Q.le cUpper cUp' := by
    rw [Q.le_divPos_iff hGamPos]
    unfold Q.le Q.mul Q.one Q.ofInt at *
    dsimp only at *
    simp only [Int.natCast_one, Int.mul_one, Int.one_mul, Int.natCast_mul] at *
    have hUpNn : (0 : Int) ≤ cUpper.num := Int.le_of_lt hUpPos
    have hUpDenNn : (0 : Int) ≤ (cUpper.den : Int) := Int.le_of_lt (Q.den_int_pos cUpper)
    have hmul := int_mul_le_mul_left hGamLe1 (Int.mul_nonneg hUpNn hUpDenNn)
    have e1 : cUpper.num * (cUpper.den : Int) * gamma.num = cUpper.num * gamma.num * (cUpper.den : Int) := by ac_rfl
    have e2 : cUpper.num * (cUpper.den : Int) * (gamma.den : Int) = cUpper.num * ((cUpper.den : Int) * (gamma.den : Int)) := by ac_rfl
    omega
  have hWidthLe : Q.le (Q.sub cUpper cLower) (Q.sub cUp' cLower) := by
    unfold Q.le Q.sub at *
    dsimp only at *
    simp only [Int.natCast_mul, Int.sub_mul]
    have hLowDenNn : (0 : Int) ≤ (cLower.den : Int) := Int.le_of_lt (Q.den_int_pos cLower)
    have hmul := int_mul_le_mul_right hUpLe (Int.mul_nonneg hLowDenNn hLowDenNn)
    have e1 : cUpper.num * (cLower.den : Int) * ((cUp'.den : Int) * (cLower.den : Int)) =
              cUpper.num * (cUp'.den : Int) * ((cLower.den : Int) * (cLower.den : Int)) := by ac_rfl
    have e2 : cUp'.num * (cLower.den : Int) * ((cUpper.den : Int) * (cLower.den : Int)) =
              cUp'.num * (cUpper.den : Int) * ((cLower.den : Int) * (cLower.den : Int)) := by ac_rfl
    have e3 : cLower.num * (cUpper.den : Int) * ((cUp'.den : Int) * (cLower.den : Int)) =
              cLower.num * (cUp'.den : Int) * ((cUpper.den : Int) * (cLower.den : Int)) := by ac_rfl
    omega
  have hRatioLe : Q.le (Q.divPos cUpper cLower hLowPos) (Q.divPos cUp' cLower hLowPos) := by
    unfold Q.le Q.divPos Q.mul Q.invPos at *
    simp only [Int.natCast_mul]
    have hto : ((cLower.num.toNat : Nat) : Int) = cLower.num := by omega
    rw [hto]
    have hpos : 0 ≤ (cLower.den : Int) * cLower.num :=
      Int.mul_nonneg (by have := Q.den_int_pos cLower; omega) (by omega)
    have hmul := int_mul_le_mul_right hUpLe hpos
    have e1 : cUpper.num * (cLower.den : Int) * ((cUp'.den : Int) * cLower.num) =
              cUpper.num * (cUp'.den : Int) * ((cLower.den : Int) * cLower.num) := by ac_rfl
    have e2 : cUp'.num * (cLower.den : Int) * ((cUpper.den : Int) * cLower.num) =
              cUp'.num * (cUpper.den : Int) * ((cLower.den : Int) * cLower.num) := by ac_rfl
    omega
  refine ⟨hUpLe, hWidthLe, hRatioLe, ?_⟩
  intro hGamLt1
  have hUpLt : Q.lt cUpper cUp' := by
    rw [Q.lt_divPos_iff hGamPos]
    have h1 := Q.mul_lt_mul_pos_left hGamLt1 hUpPos
    have heq : Q.eqv (Q.mul cUpper Q.one) cUpper := by
      unfold Q.eqv Q.mul Q.one Q.ofInt; simp only [Int.mul_one, Nat.mul_one]
    exact Q.lt_of_eqv_right heq h1
  have hWidthLt : Q.lt (Q.sub cUpper cLower) (Q.sub cUp' cLower) := by
    unfold Q.lt Q.sub at *
    simp only [Int.natCast_mul, Int.sub_mul]
    have hmul := int_mul_lt_mul_right hUpLt (Int.mul_pos (Q.den_int_pos cLower) (Q.den_int_pos cLower))
    have e1 : cUpper.num * (cLower.den : Int) * ((cUp'.den : Int) * (cLower.den : Int)) =
              cUpper.num * (cUp'.den : Int) * ((cLower.den : Int) * (cLower.den : Int)) := by ac_rfl
    have e2 : cUp'.num * (cLower.den : Int) * ((cUpper.den : Int) * (cLower.den : Int)) =
              cUp'.num * (cUpper.den : Int) * ((cLower.den : Int) * (cLower.den : Int)) := by ac_rfl
    have e3 : cLower.num * (cUpper.den : Int) * ((cUp'.den : Int) * (cLower.den : Int)) =
              cLower.num * (cUp'.den : Int) * ((cUpper.den : Int) * (cLower.den : Int)) := by ac_rfl
    omega
  have hRatioLt : Q.lt (Q.divPos cUpper cLower hLowPos) (Q.divPos cUp' cLower hLowPos) := by
    unfold Q.divPos
    have hInvPos : 0 < (Q.invPos cLower hLowPos).num := by unfold Q.invPos; exact Q.den_int_pos cLower
    exact Q.mul_lt_mul_pos_right hUpLt hInvPos
  exact ⟨hUpLt, hWidthLt, hRatioLt⟩

/-! ## Section 5: Constructive Both-Sides Boundary Witnesses (Exact Arithmetic via `decide`) -/

private def qRat (n : Int) (d : Nat) (hd : 0 < d := by decide) : Q := ⟨n, d, hd⟩

/-! ### Group 1 Witnesses -/

/-- **W-G1a (Correlated Ceiling vs. Orthogonal Breakout):**
At `rho = 1/2`, 100 correlated stages still satisfy `N_eff(100, 1/2) = 200/101 < 2 = 1/rho`,
whereas just 3 orthogonal stages (`rho = 0`) reach `N_eff(3, 0) = 3 > 2`. -/
theorem w_g1_correlated_ceiling_vs_orthogonal :
    Q.eqv (neff 100 (qRat 1 2) (by decide)) (qRat 200 101) ∧
    Q.lt (neff 100 (qRat 1 2) (by decide)) (Q.invPos (qRat 1 2) (by decide)) ∧
    Q.eqv (neff 3 Q.zero (by decide)) (Q.ofNat 3) ∧
    Q.lt (Q.invPos (qRat 1 2) (by decide)) (neff 3 Q.zero (by decide)) := by
  decide

/-- **W-G1b (Finite Optimal Depth `m* = 3` — Both Sides of Optimum):**
For `L_err = 100`, `eps = 1/4`, `alpha(m) = 1`, `c = 2`:
- Below `m* = 3`, each stage strictly lowers loss: `L(3) < L(2) < L(1) < L(0)` (`169/16 < 49/4 < 28 < 100`).
- At and above `m* = 3`, each stage strictly degrades loss: `L(3) < L(4) < L(5)` (`169/16 < 793/64 < 3865/256`).
- Exact sign change in marginal loss: `kpMarginal(2) = -27/16 < 0 < 117/64 = kpMarginal(3)`. -/
theorem w_g1_mstar_both_sides :
    let lErr := Q.ofNat 100
    let eps := qRat 1 4
    let alpha : Nat → Q := fun _ => Q.one
    let cStage := Q.ofNat 2
    Q.eqv (kpLoss lErr eps alpha cStage 0) (Q.ofNat 100) ∧
    Q.eqv (kpLoss lErr eps alpha cStage 1) (Q.ofNat 28) ∧
    Q.eqv (kpLoss lErr eps alpha cStage 2) (qRat 49 4) ∧
    Q.eqv (kpLoss lErr eps alpha cStage 3) (qRat 169 16) ∧
    Q.eqv (kpLoss lErr eps alpha cStage 4) (qRat 793 64) ∧
    Q.eqv (kpLoss lErr eps alpha cStage 5) (qRat 3865 256) ∧
    Q.lt (kpLoss lErr eps alpha cStage 3) (kpLoss lErr eps alpha cStage 2) ∧
    Q.lt (kpLoss lErr eps alpha cStage 2) (kpLoss lErr eps alpha cStage 1) ∧
    Q.lt (kpLoss lErr eps alpha cStage 1) (kpLoss lErr eps alpha cStage 0) ∧
    Q.lt (kpLoss lErr eps alpha cStage 3) (kpLoss lErr eps alpha cStage 4) ∧
    Q.lt (kpLoss lErr eps alpha cStage 4) (kpLoss lErr eps alpha cStage 5) ∧
    Q.lt (kpMarginal lErr eps alpha cStage 2) Q.zero ∧
    Q.lt Q.zero (kpMarginal lErr eps alpha cStage 3) := by
  decide

/-! ### Group 2 Witnesses -/

/-- **W-G2a (Input-Confidence Veto at `p_out = 1` — All Three Regimes):**
With `R = 10, C_wf = 20, C_wi = 20, C_ask = 2, C_hold = 1`:
Cutoffs are `3/5` (pure Ask) and `14/15` (full 1-line MVQ Ask).
- `p_in = 1/2 < 3/5`: `U_answer = -5 < -2 = -C_ask < 8 = U_ask_mvq` (both Ask modes strictly win).
- `p_in = 4/5 in (3/5, 14/15)`: `U_answer = 4 > -2` (beats pure cost) yet `4 < 8` (full MVQ still wins).
- `p_in = 19/20 > 14/15`: `U_answer = 17/2 > 8` (blind answer strictly wins). -/
theorem w_g2_input_veto_both_sides :
    let r := Q.ofNat 10
    let cwf := Q.ofNat 20
    let cwi := Q.ofNat 20
    let cask := Q.ofNat 2
    Q.eqv (uAnswer (qRat 1 2) Q.one r cwf cwi) (Q.ofInt (-5)) ∧
    Q.lt (uAnswer (qRat 1 2) Q.one r cwf cwi) (uAskPure cask) ∧
    Q.lt (uAskPure cask) (uAskMvq r cask) ∧
    Q.eqv (uAnswer (qRat 4 5) Q.one r cwf cwi) (Q.ofNat 4) ∧
    Q.lt (uAskPure cask) (uAnswer (qRat 4 5) Q.one r cwf cwi) ∧
    Q.lt (uAnswer (qRat 4 5) Q.one r cwf cwi) (uAskMvq r cask) ∧
    Q.eqv (uAnswer (qRat 19 20) Q.one r cwf cwi) (qRat 17 2) ∧
    Q.lt (uAskMvq r cask) (uAnswer (qRat 19 20) Q.one r cwf cwi) := by
  decide

/-- **W-G2b (Dual Low-`p_out` Hold/Abstain & Hold+Verify — Both Sides):**
With `R = 10, C_wf = 20, C_wi = 20, C_ask = 2, C_hold = 1`:
- Abstain cutoff `19/30` at `p_in = 19/20`: `p_out = 1/2 < 19/30` gives `U_answer = -23/4 < -1 = U_hold_abstain`
  (and `-2 = U_ask_pure < -1`), whereas `p_out = 4/5 > 19/30` gives `U_answer = 14/5 > -1`.
- Hold+Verify vs Ask+Verify cutoff `29/30`: at `p_in = 39/40 > 29/30`, `U_hold_verify = 33/4 > 8 = U_ask_mvq`
  (beating blind answer at `p_out = 1/2`, losing to blind answer at `p_out = 29/30`),
  whereas at `p_in = 19/20 < 29/30`, `U_hold_verify = 15/2 < 8 = U_ask_mvq`. -/
theorem w_g2_dual_hold_both_sides :
    let r := Q.ofNat 10
    let cwf := Q.ofNat 20
    let cwi := Q.ofNat 20
    let cask := Q.ofNat 2
    let chold := Q.ofNat 1
    Q.eqv (uAnswer (qRat 19 20) (qRat 1 2) r cwf cwi) (qRat (-23) 4) ∧
    Q.lt (uAnswer (qRat 19 20) (qRat 1 2) r cwf cwi) (uHoldAbstain chold) ∧
    Q.lt (uAskPure cask) (uHoldAbstain chold) ∧
    Q.eqv (uAnswer (qRat 19 20) (qRat 4 5) r cwf cwi) (qRat 14 5) ∧
    Q.lt (uHoldAbstain chold) (uAnswer (qRat 19 20) (qRat 4 5) r cwf cwi) ∧
    Q.eqv (uHoldVerify (qRat 39 40) r cwi chold) (qRat 33 4) ∧
    Q.lt (uAskMvq r cask) (uHoldVerify (qRat 39 40) r cwi chold) ∧
    Q.lt (uAnswer (qRat 39 40) (qRat 1 2) r cwf cwi) (uHoldVerify (qRat 39 40) r cwi chold) ∧
    Q.lt (uHoldVerify (qRat 39 40) r cwi chold) (uAnswer (qRat 39 40) (qRat 29 30) r cwf cwi) ∧
    Q.eqv (uHoldVerify (qRat 19 20) r cwi chold) (qRat 15 2) ∧
    Q.lt (uHoldVerify (qRat 19 20) r cwi chold) (uAskMvq r cask) := by
  decide

/-! ### Group 3 Witnesses -/

/-- **W-G3 (Negative-VOI Pollution vs. Positive-VOI Stacking vs. Immutable KV-Snapshot Isolation):**
With `R = 10, L = 20`:
- Context-pollution regime (`p_0 = 4/5, gamma = 1/5, delta = 1/10`): `p_stacked = 19/25 < 4/5`,
  `Delta_VOI_gross = -6/5 < 0` (strictly negative VOI).
- Positive-VOI regime (`p_0 = 1/2, gamma = 3/10, delta = 1/10`): `p_stacked = 3/5 > 1/2`,
  `Delta_VOI_gross = +3 > 0`.
- Immutable KV-snapshot (`p_0 = 4/5, gamma = 1/5, delta_main = 0`): `p_iso = 21/25 > 4/5`,
  `Delta_VOI_gross = +6/5 > 0`, beating stacked by exact margin `12/5`. -/
theorem w_g3_voi_both_sides_and_isolation :
    let r := Q.ofNat 10
    let l := Q.ofNat 20
    Q.eqv (pStacked (qRat 4 5) (qRat 1 5) (qRat 1 10)) (qRat 19 25) ∧
    Q.eqv (deltaVoiGross (pStacked (qRat 4 5) (qRat 1 5) (qRat 1 10)) (qRat 4 5) r l) (qRat (-6) 5) ∧
    Q.lt (deltaVoiGross (pStacked (qRat 4 5) (qRat 1 5) (qRat 1 10)) (qRat 4 5) r l) Q.zero ∧
    Q.eqv (pStacked (qRat 1 2) (qRat 3 10) (qRat 1 10)) (qRat 3 5) ∧
    Q.eqv (deltaVoiGross (pStacked (qRat 1 2) (qRat 3 10) (qRat 1 10)) (qRat 1 2) r l) (Q.ofNat 3) ∧
    Q.lt Q.zero (deltaVoiGross (pStacked (qRat 1 2) (qRat 3 10) (qRat 1 10)) (qRat 1 2) r l) ∧
    Q.eqv (pIsolated (qRat 4 5) (qRat 1 5)) (qRat 21 25) ∧
    Q.eqv (deltaVoiGross (pIsolated (qRat 4 5) (qRat 1 5)) (qRat 4 5) r l) (qRat 6 5) ∧
    Q.lt Q.zero (deltaVoiGross (pIsolated (qRat 4 5) (qRat 1 5)) (qRat 4 5) r l) := by
  decide

/-! ### Group 4 Witnesses -/

/-- **W-G4a (Closed-Box Reliability Ceiling vs. Exact External Breakout `m_0 = 3`):**
With `rho_self = 1/2, rho_ext = 1/10, k = 1`:
- Exact breakout depth `m_0 = 3`, ceiling `1 / rho_self = 2`, `R_cap = 2/3`.
- Below breakout (`m = 2`): `N_eff(2, 1/10) = 20/11 < 2` and `R_eff = 20/31 < 2/3`.
- At breakout (`m = 3`): `N_eff(3, 1/10) = 5/2 > 2 > 2000/1001 = N_eff(1000, 1/2)`
  and `R_eff(3, 1/10) = 5/7 > 2/3 > 2000/3001 = R_eff(1000, 1/2)`. -/
theorem w_g4_breakout_both_sides :
    let k := Q.one
    let rhoSelf := qRat 1 2
    let rhoExt := qRat 1 10
    mBreakout rhoExt rhoSelf = 3 ∧
    Q.eqv (rCap k rhoSelf (by decide) (by decide)) (qRat 2 3) ∧
    Q.eqv (neff 2 rhoExt (by decide)) (qRat 20 11) ∧
    Q.lt (neff 2 rhoExt (by decide)) (Q.invPos rhoSelf (by decide)) ∧
    Q.eqv (rEff k (neff 2 rhoExt (by decide)) (by decide) (by decide)) (qRat 20 31) ∧
    Q.lt (rEff k (neff 2 rhoExt (by decide)) (by decide) (by decide)) (rCap k rhoSelf (by decide) (by decide)) ∧
    Q.eqv (neff 3 rhoExt (by decide)) (qRat 5 2) ∧
    Q.lt (Q.invPos rhoSelf (by decide)) (neff 3 rhoExt (by decide)) ∧
    Q.eqv (rEff k (neff 3 rhoExt (by decide)) (by decide) (by decide)) (qRat 5 7) ∧
    Q.lt (rCap k rhoSelf (by decide) (by decide)) (rEff k (neff 3 rhoExt (by decide)) (by decide) (by decide)) ∧
    Q.eqv (neff 1000 rhoSelf (by decide)) (qRat 2000 1001) ∧
    Q.eqv (rEff k (neff 1000 rhoSelf (by decide)) (by decide) (by decide)) (qRat 2000 3001) ∧
    Q.lt (rEff k (neff 1000 rhoSelf (by decide)) (by decide) (by decide)) (rCap k rhoSelf (by decide) (by decide)) := by
  decide

/-- **W-G4b (Empirical Lamppost Bracket Narrowing vs. Expansion):**
With `C_lower = 10, C_upper = 1000`:
- Compressive `gamma = 5/2 > 1`: `C_upper' = 400`, width shrinks `990 -> 390`, ratio `100 -> 40`, `C_lower <= C_upper'`.
- Expansive `gamma = 4/5 < 1`: `C_upper' = 1250`, width expands `990 -> 1240`, ratio `100 -> 125`. -/
theorem w_g4_bracket_both_sides :
    let cLow := Q.ofNat 10
    let cUp := Q.ofNat 1000
    let cUpContract := Q.divPos cUp (qRat 5 2) (by decide)
    let cUpExpand := Q.divPos cUp (qRat 4 5) (by decide)
    Q.eqv cUpContract (Q.ofNat 400) ∧
    Q.le cLow cUpContract ∧
    Q.eqv (Q.sub cUpContract cLow) (Q.ofNat 390) ∧
    Q.lt (Q.sub cUpContract cLow) (Q.sub cUp cLow) ∧
    Q.eqv (Q.divPos cUpContract cLow (by decide)) (Q.ofNat 40) ∧
    Q.eqv cUpExpand (Q.ofNat 1250) ∧
    Q.eqv (Q.sub cUpExpand cLow) (Q.ofNat 1240) ∧
    Q.lt (Q.sub cUp cLow) (Q.sub cUpExpand cLow) ∧
    Q.eqv (Q.divPos cUpExpand cLow (by decide)) (Q.ofNat 125) := by
  decide

end KineticProofreadingTwoPole1243

