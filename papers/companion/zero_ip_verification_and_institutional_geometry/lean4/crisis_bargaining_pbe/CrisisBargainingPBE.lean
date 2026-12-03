/-!
# Formal-IR Crisis Bargaining Perfect Bayesian Equilibrium (PBE)
# for the Fearon (1995) Inspection-Espionage Tradeoff & Exact Failure Walls (W1-W4)

Pure Lean 4.36.0 core formalization (zero external dependencies, zero unfinished holes, zero custom postulates,
zero kernel-bypass reflection tactics), verified by `lake clean && lake build`, `lake env leanchecker CrisisBargainingPBE`,
and `CheckAxioms.lean`.

Theoretical literature anchors:
  - Fearon (1995), "Rationalist Explanations for War", International Organization 49(3): 379-414.
  - Powell (2006), "War as a Commitment Problem", International Organization 60(1): 169-203.
  - Schultz (2001), Democracy and Coercive Diplomacy, Cambridge University Press.
  - Spaniel (2019), Bargaining over the Bomb, Cambridge University Press.
  - Ladha (1992), "The Condorcet Jury Theorem, Free Speech, and Correlated Votes", AJPS 36(3): 617-634.
-/

namespace CrisisBargainingPBE

/-! ## 0. Pure Lean 4.36.0 `Rat` Order and Linear-Optimization Helpers -/

private theorem rat_sub_zero (a : Rat) : a - 0 = a := by
  rw [Rat.sub_eq_add_neg, Rat.neg_zero, Rat.add_zero]

private theorem rat_sub_self (a : Rat) : a - a = 0 := by
  rw [Rat.sub_eq_add_neg, Rat.add_neg_cancel]

private theorem rat_inv_one : (1 : Rat)⁻¹ = 1 := by
  have h := Rat.mul_inv_cancel (1 : Rat) (by decide)
  rw [Rat.one_mul] at h
  exact h

private theorem rat_neg_sub (a b : Rat) : -(a - b) = b - a := by
  rw [Rat.sub_eq_add_neg, Rat.neg_add, Rat.neg_neg, Rat.add_comm, ← Rat.sub_eq_add_neg]

private theorem rat_sub_sub_self_left (a b : Rat) : a - (a - b) = b := by
  rw [Rat.sub_eq_add_neg, rat_neg_sub, Rat.sub_eq_add_neg,
      Rat.add_comm b (-a), ← Rat.add_assoc, Rat.add_neg_cancel, Rat.zero_add]

private theorem rat_add_sub_cancel (a b : Rat) : a + (b - a) = b := by
  rw [Rat.sub_eq_add_neg, Rat.add_comm b (-a), ← Rat.add_assoc, Rat.add_neg_cancel, Rat.zero_add]

private theorem rat_sub_add_cancel (a b : Rat) : (a - b) + b = a := by
  rw [Rat.sub_eq_add_neg, Rat.add_assoc, Rat.add_comm (-b) b, Rat.add_neg_cancel, Rat.add_zero]

private theorem rat_sub_add_sub (a b c : Rat) : (a - b) + (b - c) = a - c := by
  rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, Rat.sub_eq_add_neg,
      Rat.add_assoc, ← Rat.add_assoc (-b) b (-c), Rat.add_comm (-b) b,
      Rat.add_neg_cancel, Rat.zero_add]

private theorem rat_sub_sub_eq_sub_add (a b c : Rat) : a - b - c = a - (b + c) := by
  rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, Rat.neg_add, Rat.add_assoc]

private theorem rat_add_swap (a b c : Rat) : a + (b + c) = b + (a + c) := by
  rw [← Rat.add_assoc, Rat.add_comm a b, Rat.add_assoc]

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

private theorem rat_add_le_add {a b c d : Rat} (hab : a ≤ b) (hcd : c ≤ d) : a + c ≤ b + d :=
  Rat.le_trans (rat_add_le_add_right hab) (rat_add_le_add_left hcd)

private theorem rat_add_lt_add_left {a b c : Rat} (h : a < b) : c + a < c + b := by
  rw [Rat.lt_iff_le_and_ne] at h ⊢
  refine ⟨rat_add_le_add_left h.1, ?_⟩
  intro heq
  have h1 := congrArg (fun t => (-c) + t) heq
  rw [← Rat.add_assoc, ← Rat.add_assoc, Rat.add_comm (-c) c, Rat.add_neg_cancel,
      Rat.zero_add, Rat.zero_add] at h1
  exact h.2 h1

private theorem rat_add_lt_add_right {a b c : Rat} (h : a < b) : a + c < b + c := by
  rw [Rat.add_comm a c, Rat.add_comm b c]
  exact rat_add_lt_add_left h

private theorem rat_add_pos_of_pos_of_nonneg {a b : Rat} (ha : (0 : Rat) < a) (hb : (0 : Rat) ≤ b) :
    (0 : Rat) < a + b := by
  have h1 : a + 0 ≤ a + b := rat_add_le_add_left hb
  rw [Rat.add_zero] at h1
  exact rat_lt_of_lt_of_le ha h1

private theorem rat_add_pos {a b : Rat} (ha : (0 : Rat) < a) (hb : (0 : Rat) < b) :
    (0 : Rat) < a + b :=
  rat_add_pos_of_pos_of_nonneg ha (Rat.le_of_lt hb)

private theorem rat_add_nonneg {a b : Rat} (ha : (0 : Rat) ≤ a) (hb : (0 : Rat) ≤ b) :
    (0 : Rat) ≤ a + b := by
  have h := rat_add_le_add ha hb
  rw [Rat.add_zero] at h
  exact h

private theorem rat_sub_pos_iff {a b : Rat} : (0 : Rat) < b - a ↔ a < b := by
  constructor
  · intro h
    have h1 := rat_add_lt_add_right (c := a) h
    rw [Rat.zero_add, rat_sub_add_cancel] at h1
    exact h1
  · intro h
    have h1 := rat_add_lt_add_right (c := -a) h
    rw [Rat.add_neg_cancel, ← Rat.sub_eq_add_neg] at h1
    exact h1

private theorem rat_sub_nonneg_iff {a b : Rat} : (0 : Rat) ≤ b - a ↔ a ≤ b :=
  (Rat.le_iff_sub_nonneg a b).symm

private theorem rat_neg_le_neg {a b : Rat} (h : a ≤ b) : -b ≤ -a := by
  have h1 := rat_add_le_add_right (c := -a) h
  rw [Rat.add_neg_cancel] at h1
  have h2 := rat_add_le_add_left (c := -b) h1
  rw [Rat.add_zero, ← Rat.add_assoc, Rat.add_comm (-b) b, Rat.add_neg_cancel, Rat.zero_add] at h2
  exact h2

private theorem rat_sub_le_sub_left {a b c : Rat} (h : b ≤ c) : a - c ≤ a - b := by
  rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg]
  exact rat_add_le_add_left (rat_neg_le_neg h)

private theorem rat_sub_le_sub_right {a b c : Rat} (h : a ≤ b) : a - c ≤ b - c := by
  rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg]
  exact rat_add_le_add_right h

private theorem rat_sub_nonneg_le {a b : Rat} (hb : (0 : Rat) ≤ b) : a - b ≤ a := by
  have h := rat_sub_le_sub_left (a := a) hb
  rw [rat_sub_zero] at h
  exact h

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

private theorem rat_mul_lt_mul_of_pos_right {a b c : Rat} (hab : a < b) (hc : (0 : Rat) < c) :
    a * c < b * c := by
  rw [Rat.mul_comm a c, Rat.mul_comm b c]
  exact Rat.mul_lt_mul_of_pos_left hab hc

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

private theorem rat_div_self {a : Rat} (h : a ≠ 0) : a / a = 1 := by
  rw [Rat.div_def]
  exact Rat.mul_inv_cancel a h

private theorem rat_zero_div (a : Rat) : (0 : Rat) / a = 0 := by
  rw [Rat.div_def, Rat.zero_mul]

private theorem rat_div_one (a : Rat) : a / (1 : Rat) = a := by
  rw [Rat.div_def, rat_inv_one, Rat.mul_one]

private theorem rat_mul_sub (a b c : Rat) : a * (b - c) = a * b - a * c := by
  rw [Rat.sub_eq_add_neg, Rat.mul_add, Rat.mul_neg, ← Rat.sub_eq_add_neg]

private theorem rat_sub_mul (a b c : Rat) : (a - b) * c = a * c - b * c := by
  rw [Rat.sub_eq_add_neg, Rat.add_mul, Rat.neg_mul, ← Rat.sub_eq_add_neg]

/-- Linear mix rewrite: `x * a + (1 - x) * b = b + x * (a - b)`. -/
private theorem rat_mix_eq (x a b : Rat) :
    x * a + (1 - x) * b = b + x * (a - b) := by
  rw [rat_sub_mul, Rat.one_mul, rat_mul_sub]
  rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg]
  rw [Rat.add_comm (x * a) (b + -(x * b))]
  rw [Rat.add_assoc b (-(x * b)) (x * a)]
  rw [Rat.add_comm (-(x * b)) (x * a)]

/-- If `a < b`, the unique maximizer of `x * a + (1 - x) * b` on `[0, 1]` is `x = 0`. -/
private theorem mix_argmax_eq_zero {a b x0 : Rat}
    (hab : a < b) (hx0_lo : (0 : Rat) ≤ x0)
    (hmax : ∀ x : Rat, (0 : Rat) ≤ x → x ≤ 1 →
      x * a + (1 - x) * b ≤ x0 * a + (1 - x0) * b) : x0 = 0 := by
  have h0 := hmax 0 Rat.le_refl (by decide)
  rw [Rat.zero_mul, Rat.zero_add, rat_sub_zero, Rat.one_mul, rat_mix_eq] at h0
  have hdiff : (0 : Rat) ≤ x0 * (a - b) := by
    have h1 := rat_add_le_add_left (c := -b) h0
    rw [Rat.add_comm (-b) b, Rat.add_neg_cancel, ← Rat.add_assoc,
        Rat.add_comm (-b) b, Rat.add_neg_cancel, Rat.zero_add] at h1
    exact h1
  have hba : (0 : Rat) < b - a := rat_sub_pos_iff.mpr hab
  by_cases hx0_eq : x0 = 0
  · exact hx0_eq
  · have hx0_pos : (0 : Rat) < x0 := Rat.lt_iff_le_and_ne.mpr ⟨hx0_lo, Ne.symm hx0_eq⟩
    have hprod : (0 : Rat) < x0 * (b - a) := rat_mul_pos hx0_pos hba
    have hsum : x0 * (a - b) + x0 * (b - a) = 0 := by
      rw [← Rat.mul_add, rat_sub_add_sub, rat_sub_self, Rat.mul_zero]
    have hpos : (0 : Rat) < x0 * (a - b) + x0 * (b - a) := by
      rw [Rat.add_comm]
      exact rat_add_pos_of_pos_of_nonneg hprod hdiff
    rw [hsum] at hpos
    exact absurd hpos (by decide)

/-- If `b < a`, the unique maximizer of `x * a + (1 - x) * b` on `[0, 1]` is `x = 1`. -/
private theorem mix_argmax_eq_one {a b x0 : Rat}
    (hba : b < a) (hx0_hi : x0 ≤ 1)
    (hmax : ∀ x : Rat, (0 : Rat) ≤ x → x ≤ 1 →
      x * a + (1 - x) * b ≤ x0 * a + (1 - x0) * b) : x0 = 1 := by
  have hmax' : ∀ y : Rat, (0 : Rat) ≤ y → y ≤ 1 →
      y * b + (1 - y) * a ≤ (1 - x0) * b + (1 - (1 - x0)) * a := by
    intro y hy0 hy1
    have hopt := hmax (1 - y) (rat_sub_nonneg_iff.mpr hy1) (rat_sub_nonneg_le hy0)
    rw [rat_sub_sub_self_left] at hopt
    rw [rat_sub_sub_self_left, Rat.add_comm (y * b), Rat.add_comm ((1 - x0) * b)]
    exact hopt
  have h1mx0 := mix_argmax_eq_zero hba (rat_sub_nonneg_iff.mpr hx0_hi) hmax'
  have h := congrArg (fun t => t + x0) h1mx0
  rw [rat_sub_add_cancel, Rat.zero_add] at h
  exact h.symm

/-- If `a ≤ b`, `x = 0` maximizes `x * a + (1 - x) * b` over `[0, 1]`. -/
private theorem mix_max_at_zero {a b x : Rat}
    (hab : a ≤ b) (hx_lo : (0 : Rat) ≤ x) :
    x * a + (1 - x) * b ≤ (0 : Rat) * a + (1 - 0) * b := by
  rw [Rat.zero_mul, Rat.zero_add, rat_sub_zero, Rat.one_mul, rat_mix_eq]
  have h1 : x * a ≤ x * b := Rat.mul_le_mul_of_nonneg_left hab hx_lo
  have h2 : x * (a - b) ≤ 0 := by
    rw [rat_mul_sub]
    have h3 := rat_sub_le_sub_right (c := x * b) h1
    rw [rat_sub_self] at h3
    exact h3
  have h4 := rat_add_le_add_left (c := b) h2
  rw [Rat.add_zero] at h4
  exact h4

/-- If `b ≤ a`, `x = 1` maximizes `x * a + (1 - x) * b` over `[0, 1]`. -/
private theorem mix_max_at_one {a b x : Rat}
    (hba : b ≤ a) (hx_hi : x ≤ 1) :
    x * a + (1 - x) * b ≤ (1 : Rat) * a + (1 - 1) * b := by
  rw [Rat.one_mul, rat_sub_self, Rat.zero_mul, Rat.add_zero]
  have h1mx : (0 : Rat) ≤ 1 - x := rat_sub_nonneg_iff.mpr hx_hi
  have h1 : (1 - x) * b ≤ (1 - x) * a := Rat.mul_le_mul_of_nonneg_left hba h1mx
  have h2 := rat_add_le_add_left (c := x * a) h1
  have h3 : x * a + (1 - x) * a = a := by
    rw [← Rat.add_mul, rat_add_sub_cancel, Rat.one_mul]
  rw [h3] at h2
  exact h2

/-- Bounds of a convex combination `x * a + (1 - x) * b` when `b ≤ a` and `x ∈ [0, 1]`. -/
private theorem mix_bounds_of_le {a b x : Rat}
    (hba : b ≤ a) (hx_lo : (0 : Rat) ≤ x) (hx_hi : x ≤ 1) :
    b ≤ x * a + (1 - x) * b ∧ x * a + (1 - x) * b ≤ a := by
  constructor
  · rw [rat_mix_eq]
    have hprod : (0 : Rat) ≤ x * (a - b) := rat_mul_nonneg hx_lo (rat_sub_nonneg_iff.mpr hba)
    have h := rat_add_le_add_left (c := b) hprod
    rw [Rat.add_zero] at h
    exact h
  · have h := mix_max_at_one hba hx_hi
    rw [Rat.one_mul, rat_sub_self, Rat.zero_mul, Rat.add_zero] at h
    exact h

/-! ## 1. Formal-IR Crisis Bargaining Signaling Game & Perfect Bayesian Equilibrium (PBE) -/

inductive SenderType where
  | compliant
  | defecting
  deriving DecidableEq, Repr

inductive Signal where
  | verify
  | noVerify
  deriving DecidableEq, Repr

inductive ReceiverAction where
  | accommodate
  | challenge
  deriving DecidableEq, Repr

/-- Complete 2-player Bayesian signaling and crisis-bargaining game. -/
structure CrisisGame where
  prior : Rat       -- p = P(compliant) ∈ (0, 1)
  uS_C_acc : Rat    -- Compliant payoff under accommodation
  uS_C_chal : Rat   -- Compliant payoff under challenge / crisis breakdown
  uS_D_acc : Rat    -- Defecting payoff under accommodation (uncontested defection)
  uS_D_chal : Rat   -- Defecting payoff under challenge / breakdown
  uR_C_acc : Rat    -- Receiver payoff accommodating Compliant peer
  uR_C_chal : Rat   -- Receiver payoff challenging Compliant peer (costly mistaken war)
  uR_D_acc : Rat    -- Receiver payoff accommodating Defecting adversary (sucker's payoff)
  uR_D_chal : Rat   -- Receiver payoff challenging Defecting adversary
  c_ip : Rat        -- IP / capability espionage cost leaked by verification
  c_zk : Rat        -- Cryptographic / verification protocol execution cost
  alpha : Rat       -- False-accept probability when Defecting attempts verification ∈ [0, 1]
  c_spoof : Rat     -- Additional physical-oracle spoofing cost for Defecting ≥ 0
  pen_catch : Rat   -- Sanction / domestic audience cost if Defecting is caught failing check ≥ 0

def deltaPeace (g : CrisisGame) : Rat := g.uS_C_acc - g.uS_C_chal
def gainCheat (g : CrisisGame) : Rat := g.uS_D_acc - g.uS_D_chal
def rGainC (g : CrisisGame) : Rat := g.uR_C_acc - g.uR_C_chal
def rGainD (g : CrisisGame) : Rat := g.uR_D_chal - g.uR_D_acc
def muStar (g : CrisisGame) : Rat := rGainD g / (rGainC g + rGainD g)

/-- Standard well-posedness conditions on primitives (note `deltaPeace` is unconstrained so W1 applies). -/
structure WellPosed (g : CrisisGame) : Prop where
  hp_pos : (0 : Rat) < g.prior
  hp_lt_one : g.prior < 1
  hrC_pos : (0 : Rat) < rGainC g
  hrD_pos : (0 : Rat) < rGainD g
  hc_ip_nonneg : (0 : Rat) ≤ g.c_ip
  hc_zk_nonneg : (0 : Rat) ≤ g.c_zk
  hc_spoof_nonneg : (0 : Rat) ≤ g.c_spoof
  hpen_nonneg : (0 : Rat) ≤ g.pen_catch
  halpha_nonneg : (0 : Rat) ≤ g.alpha
  halpha_le_one : g.alpha ≤ 1
  hgain_pos : (0 : Rat) < gainCheat g

/-- Behavioral strategy & belief profile `(σ_C, σ_D, r(V), r(N), μ(V), μ(N))`. -/
structure Profile where
  sigC : Rat
  sigD : Rat
  rVer : Rat
  rNo : Rat
  muVer : Rat
  muNo : Rat

structure ValidProfile (prof : Profile) : Prop where
  hsC_lo : (0 : Rat) ≤ prof.sigC
  hsC_hi : prof.sigC ≤ 1
  hsD_lo : (0 : Rat) ≤ prof.sigD
  hsD_hi : prof.sigD ≤ 1
  hrV_lo : (0 : Rat) ≤ prof.rVer
  hrV_hi : prof.rVer ≤ 1
  hrN_lo : (0 : Rat) ≤ prof.rNo
  hrN_hi : prof.rNo ≤ 1
  hmV_lo : (0 : Rat) ≤ prof.muVer
  hmV_hi : prof.muVer ≤ 1
  hmN_lo : (0 : Rat) ≤ prof.muNo
  hmN_hi : prof.muNo ≤ 1

def probC_ver (g : CrisisGame) (prof : Profile) : Rat := g.prior * prof.sigC
def probD_ver (g : CrisisGame) (prof : Profile) : Rat := (1 - g.prior) * prof.sigD * g.alpha
def probVer (g : CrisisGame) (prof : Profile) : Rat := probC_ver g prof + probD_ver g prof

def probC_no (g : CrisisGame) (prof : Profile) : Rat := g.prior * (1 - prof.sigC)
def probD_no (g : CrisisGame) (prof : Profile) : Rat := (1 - g.prior) * (1 - prof.sigD * g.alpha)
def probNo (g : CrisisGame) (prof : Profile) : Rat := probC_no g prof + probD_no g prof

def euR_acc (g : CrisisGame) (mu : Rat) : Rat := mu * g.uR_C_acc + (1 - mu) * g.uR_D_acc
def euR_chal (g : CrisisGame) (mu : Rat) : Rat := mu * g.uR_C_chal + (1 - mu) * g.uR_D_chal
def euR_mix (g : CrisisGame) (mu r : Rat) : Rat := r * euR_acc g mu + (1 - r) * euR_chal g mu

def euS_C_try (g : CrisisGame) (prof : Profile) : Rat :=
  prof.rVer * g.uS_C_acc + (1 - prof.rVer) * g.uS_C_chal - g.c_ip - g.c_zk

def euS_C_dec (g : CrisisGame) (prof : Profile) : Rat :=
  prof.rNo * g.uS_C_acc + (1 - prof.rNo) * g.uS_C_chal

def euS_C_mix (g : CrisisGame) (prof : Profile) (s : Rat) : Rat :=
  s * euS_C_try g prof + (1 - s) * euS_C_dec g prof

def euS_D_try (g : CrisisGame) (prof : Profile) : Rat :=
  g.alpha * (prof.rVer * g.uS_D_acc + (1 - prof.rVer) * g.uS_D_chal) +
  (1 - g.alpha) * (prof.rNo * g.uS_D_acc + (1 - prof.rNo) * g.uS_D_chal - g.pen_catch) -
  g.c_ip - g.c_zk - g.c_spoof

def euS_D_dec (g : CrisisGame) (prof : Profile) : Rat :=
  prof.rNo * g.uS_D_acc + (1 - prof.rNo) * g.uS_D_chal

def euS_D_mix (g : CrisisGame) (prof : Profile) (s : Rat) : Rat :=
  s * euS_D_try g prof + (1 - s) * euS_D_dec g prof

/-- Exact ex-ante crisis breakdown (challenge/war) probability under profile `prof`. -/
def breakdownProb (g : CrisisGame) (prof : Profile) : Rat :=
  probVer g prof * (1 - prof.rVer) + probNo g prof * (1 - prof.rNo)

/-- Exact Perfect Bayesian Equilibrium (Sequential Rationality + On-Path Bayes' Rule). -/
structure IsPBE (g : CrisisGame) (prof : Profile) : Prop where
  valid : ValidProfile prof
  optC : ∀ s : Rat, (0 : Rat) ≤ s → s ≤ 1 → euS_C_mix g prof s ≤ euS_C_mix g prof prof.sigC
  optD : ∀ s : Rat, (0 : Rat) ≤ s → s ≤ 1 → euS_D_mix g prof s ≤ euS_D_mix g prof prof.sigD
  optR_ver : ∀ r : Rat, (0 : Rat) ≤ r → r ≤ 1 →
    euR_mix g prof.muVer r ≤ euR_mix g prof.muVer prof.rVer
  optR_no : ∀ r : Rat, (0 : Rat) ≤ r → r ≤ 1 →
    euR_mix g prof.muNo r ≤ euR_mix g prof.muNo prof.rNo
  bayes_ver : (0 : Rat) < probVer g prof → prof.muVer = probC_ver g prof / probVer g prof
  bayes_no : (0 : Rat) < probNo g prof → prof.muNo = probC_no g prof / probNo g prof

/-- Separating profile: Compliant verifies (`σ_C = 1`), Defecting declines (`σ_D = 0`). -/
def IsSeparating (prof : Profile) : Prop := prof.sigC = 1 ∧ prof.sigD = 0

/-! ## 2. (P1) Receiver Threshold & Universal Inspection-Espionage Impossibility Theorem -/

/-- Exact Receiver utility difference identity: `EU_R(A|μ) - EU_R(W|μ) = μ*(rGainC+rGainD) - rGainD`. -/
private theorem euR_diff_eq (g : CrisisGame) (mu : Rat) :
    euR_acc g mu - euR_chal g mu = mu * (rGainC g + rGainD g) - rGainD g := by
  unfold euR_acc euR_chal rGainC rGainD
  rw [Rat.mul_add, rat_mul_sub, rat_mul_sub, rat_sub_mul, rat_sub_mul,
      Rat.one_mul, Rat.one_mul]
  -- Group (mu*uR_C_acc - mu*uR_C_chal) + ((uR_D_acc - mu*uR_D_acc) - (uR_D_chal - mu*uR_D_chal))
  have hstep1 :
      (mu * g.uR_C_acc + (g.uR_D_acc - mu * g.uR_D_acc)) -
        (mu * g.uR_C_chal + (g.uR_D_chal - mu * g.uR_D_chal)) =
      (mu * g.uR_C_acc - mu * g.uR_C_chal) +
        ((g.uR_D_acc - mu * g.uR_D_acc) - (g.uR_D_chal - mu * g.uR_D_chal)) := by
    simp only [Rat.sub_eq_add_neg, Rat.neg_add, Rat.neg_neg, Rat.add_assoc]
    rw [rat_add_swap (-(mu * g.uR_D_acc)) (-(mu * g.uR_C_chal)),
        rat_add_swap g.uR_D_acc (-(mu * g.uR_C_chal))]
  have hstep2 :
      (g.uR_D_acc - mu * g.uR_D_acc) - (g.uR_D_chal - mu * g.uR_D_chal) =
      (mu * g.uR_D_chal - mu * g.uR_D_acc) - (g.uR_D_chal - g.uR_D_acc) := by
    simp only [Rat.sub_eq_add_neg, Rat.neg_add, Rat.neg_neg, Rat.add_assoc]
    rw [Rat.add_comm g.uR_D_acc (-(mu * g.uR_D_acc) + (-(g.uR_D_chal) + mu * g.uR_D_chal))]
    simp only [Rat.add_assoc]
    rw [Rat.add_comm (-(mu * g.uR_D_acc)) (-(g.uR_D_chal) + (mu * g.uR_D_chal + g.uR_D_acc))]
    simp only [Rat.add_assoc]
    rw [Rat.add_comm (-(g.uR_D_chal)) (mu * g.uR_D_chal + (g.uR_D_acc + -(mu * g.uR_D_acc)))]
    simp only [Rat.add_assoc]
    rw [Rat.add_comm g.uR_D_acc (-(mu * g.uR_D_acc) + -(g.uR_D_chal))]
    simp only [Rat.add_assoc]
  rw [hstep1, hstep2]
  simp only [Rat.sub_eq_add_neg, Rat.neg_add, Rat.neg_neg, Rat.add_assoc]

/-- Theorem P1a: Exact Receiver sequential-rationality threshold `μ* ∈ (0, 1)`. -/
theorem p1_receiver_threshold_iff (g : CrisisGame) (hw : WellPosed g) (mu : Rat) :
    ((0 : Rat) < muStar g ∧ muStar g < 1) ∧
    (euR_acc g mu < euR_chal g mu ↔ mu < muStar g) ∧
    (euR_chal g mu ≤ euR_acc g mu ↔ muStar g ≤ mu) := by
  have hden : (0 : Rat) < rGainC g + rGainD g := rat_add_pos hw.hrC_pos hw.hrD_pos
  have hneg_diff : euR_chal g mu - euR_acc g mu = rGainD g - mu * (rGainC g + rGainD g) := by
    rw [← rat_neg_sub (euR_acc g mu) (euR_chal g mu), euR_diff_eq, rat_neg_sub]
  refine ⟨⟨?_, ?_⟩, ?_, ?_⟩
  · exact rat_div_pos hw.hrD_pos hden
  · unfold muStar
    rw [rat_div_lt_iff hden, Rat.one_mul]
    have h1 := rat_add_lt_add_right (c := rGainD g) hw.hrC_pos
    rw [Rat.zero_add] at h1
    exact h1
  · constructor
    · intro hlt
      have hpos : (0 : Rat) < euR_chal g mu - euR_acc g mu := rat_sub_pos_iff.mpr hlt
      rw [hneg_diff] at hpos
      unfold muStar
      exact (rat_lt_div_iff hden).mpr (rat_sub_pos_iff.mp hpos)
    · intro hlt
      unfold muStar at hlt
      have hpos : (0 : Rat) < rGainD g - mu * (rGainC g + rGainD g) :=
        rat_sub_pos_iff.mpr ((rat_lt_div_iff hden).mp hlt)
      rw [← hneg_diff] at hpos
      exact rat_sub_pos_iff.mp hpos
  · constructor
    · intro hle
      have hnn : (0 : Rat) ≤ euR_acc g mu - euR_chal g mu := rat_sub_nonneg_iff.mpr hle
      rw [euR_diff_eq] at hnn
      unfold muStar
      exact (rat_div_le_iff hden).mpr (rat_sub_nonneg_iff.mp hnn)
    · intro hle
      unfold muStar at hle
      have hnn : (0 : Rat) ≤ mu * (rGainC g + rGainD g) - rGainD g :=
        rat_sub_nonneg_iff.mpr ((rat_div_le_iff hden).mp hle)
      rw [← euR_diff_eq] at hnn
      exact rat_sub_nonneg_iff.mp hnn

/-- Helper: Any separating PBE (`σ_C = 1, σ_D = 0`) uniquely forces `μ(V)=1, r(V)=1, μ(N)=0, r(N)=0`. -/
private theorem separating_forces_rVer1_rNo0 (g : CrisisGame) (hw : WellPosed g)
    (prof : Profile) (hpbe : IsPBE g prof) (hsep : IsSeparating prof) :
    prof.muVer = 1 ∧ prof.rVer = 1 ∧ prof.muNo = 0 ∧ prof.rNo = 0 := by
  have hpv : (0 : Rat) < probVer g prof := by
    unfold probVer probC_ver probD_ver
    rw [hsep.1, hsep.2, Rat.mul_one, Rat.mul_zero, Rat.zero_mul, Rat.add_zero]
    exact hw.hp_pos
  have hmuV : prof.muVer = 1 := by
    have hb := hpbe.bayes_ver hpv
    unfold probVer probC_ver probD_ver at hb
    rw [hsep.1, hsep.2, Rat.mul_one, Rat.mul_zero, Rat.zero_mul, Rat.add_zero,
        rat_div_self (rat_ne_of_lt hw.hp_pos).symm] at hb
    exact hb
  have hR_strict : euR_chal g prof.muVer < euR_acc g prof.muVer := by
    rw [hmuV]
    apply rat_sub_pos_iff.mp
    rw [euR_diff_eq, Rat.one_mul, Rat.add_comm (rGainC g) (rGainD g),
        Rat.sub_eq_add_neg, Rat.add_assoc, Rat.add_comm (rGainC g) (-rGainD g),
        ← Rat.add_assoc, Rat.add_neg_cancel, Rat.zero_add]
    exact hw.hrC_pos
  have hrV1 : prof.rVer = 1 := mix_argmax_eq_one hR_strict hpbe.valid.hrV_hi hpbe.optR_ver
  have hpn : (0 : Rat) < probNo g prof := by
    unfold probNo probC_no probD_no
    rw [hsep.1, hsep.2, rat_sub_self, Rat.mul_zero, Rat.zero_mul, rat_sub_zero,
        Rat.mul_one, Rat.zero_add]
    exact rat_sub_pos_iff.mpr hw.hp_lt_one
  have hmuN : prof.muNo = 0 := by
    have hb := hpbe.bayes_no hpn
    unfold probC_no at hb
    rw [hsep.1, rat_sub_self, Rat.mul_zero, rat_zero_div] at hb
    exact hb
  have hrN0 : prof.rNo = 0 := by
    have hlt : euR_acc g prof.muNo < euR_chal g prof.muNo := by
      rw [(p1_receiver_threshold_iff g hw prof.muNo).2.1, hmuN]
      exact (p1_receiver_threshold_iff g hw 0).1.1
    exact mix_argmax_eq_zero hlt hpbe.valid.hrN_lo hpbe.optR_no
  exact ⟨hmuV, hrV1, hmuN, hrN0⟩

/-- Helper: Whenever `0 ≤ deltaPeace` and `deltaPeace < c_ip + c_zk`, Compliant strictly prefers `decline`. -/
private theorem compliant_strictly_prefers_decline (g : CrisisGame) (prof : Profile)
    (hv : ValidProfile prof)
    (hdp_nonneg : (0 : Rat) ≤ deltaPeace g)
    (hcost : deltaPeace g < g.c_ip + g.c_zk) :
    euS_C_try g prof < euS_C_dec g prof := by
  have hle : g.uS_C_chal ≤ g.uS_C_acc := rat_sub_nonneg_iff.mp hdp_nonneg
  have hb_ver := (mix_bounds_of_le hle hv.hrV_lo hv.hrV_hi).2
  have hb_no := (mix_bounds_of_le hle hv.hrN_lo hv.hrN_hi).1
  have h1 : euS_C_try g prof ≤ g.uS_C_acc - (g.c_ip + g.c_zk) := by
    unfold euS_C_try
    rw [rat_sub_sub_eq_sub_add]
    exact rat_sub_le_sub_right hb_ver
  have h2 : g.uS_C_acc - (g.c_ip + g.c_zk) < g.uS_C_chal := by
    unfold deltaPeace at hcost
    have ht := rat_add_lt_add_right (c := g.uS_C_chal - (g.c_ip + g.c_zk)) hcost
    rw [rat_sub_add_sub, rat_add_sub_cancel] at ht
    exact ht
  exact rat_lt_of_lt_of_le (rat_lt_of_le_of_lt h1 h2) hb_no

/-- Helper: Algebraic difference `euS_D_try - euS_D_dec` when `rVer = 1, rNo = 0`. -/
private theorem defecting_sep_deviation_diff (g : CrisisGame) :
    g.alpha * g.uS_D_acc + (1 - g.alpha) * (g.uS_D_chal - g.pen_catch) -
      g.c_ip - g.c_zk - g.c_spoof - g.uS_D_chal =
    g.alpha * gainCheat g - (g.c_ip + g.c_zk + g.c_spoof + (1 - g.alpha) * g.pen_catch) := by
  unfold gainCheat
  have hpart1 :
      g.alpha * g.uS_D_acc + (1 - g.alpha) * (g.uS_D_chal - g.pen_catch) - g.uS_D_chal =
      g.alpha * (g.uS_D_acc - g.uS_D_chal) - (1 - g.alpha) * g.pen_catch := by
    rw [rat_mul_sub, rat_mul_sub, rat_sub_mul, Rat.one_mul]
    simp only [Rat.sub_eq_add_neg, Rat.add_assoc]
    -- LHS: a*acc + (chal + (-(a*chal) + (-((1-a)*pen) + -chal)))
    -- RHS: a*acc + (-(a*chal) + -((1-a)*pen))
    rw [Rat.add_comm g.uS_D_chal (-(g.alpha * g.uS_D_chal) + (-((1 + -g.alpha) * g.pen_catch) + -g.uS_D_chal))]
    simp only [Rat.add_assoc]
    rw [Rat.add_comm (-g.uS_D_chal) g.uS_D_chal, Rat.add_neg_cancel, Rat.add_zero]
  -- Move -c_ip - c_zk - c_spoof past -uS_D_chal
  have hshift :
      g.alpha * g.uS_D_acc + (1 - g.alpha) * (g.uS_D_chal - g.pen_catch) -
        g.c_ip - g.c_zk - g.c_spoof - g.uS_D_chal =
      (g.alpha * g.uS_D_acc + (1 - g.alpha) * (g.uS_D_chal - g.pen_catch) - g.uS_D_chal) -
        (g.c_ip + g.c_zk + g.c_spoof) := by
    simp only [Rat.sub_eq_add_neg, Rat.neg_add, Rat.add_assoc]
    rw [Rat.add_comm (-g.c_ip) (-g.c_zk + (-g.c_spoof + -g.uS_D_chal))]
    simp only [Rat.add_assoc]
    rw [Rat.add_comm (-g.c_zk) (-g.c_spoof + (-g.uS_D_chal + -g.c_ip))]
    simp only [Rat.add_assoc]
    rw [Rat.add_comm (-g.c_spoof) (-g.uS_D_chal + (-g.c_ip + -g.c_zk))]
    simp only [Rat.add_assoc]
  rw [hshift, hpart1, rat_sub_sub_eq_sub_add,
      Rat.add_comm ((1 - g.alpha) * g.pen_catch) (g.c_ip + g.c_zk + g.c_spoof)]

/-- Theorem P1b (Fearon 1995 Inspection-Espionage Separating-PBE Impossibility):
    Whenever IP leakage `c_ip > Delta_peace`, NO separating PBE exists. -/
theorem p1_inspection_espionage_no_separating_pbe (g : CrisisGame) (hw : WellPosed g)
    (hdp_nonneg : (0 : Rat) ≤ deltaPeace g) (hcip : deltaPeace g < g.c_ip) :
    ¬ ∃ prof : Profile, IsPBE g prof ∧ IsSeparating prof := by
  rintro ⟨prof, hpbe, hsep⟩
  have hcost : deltaPeace g < g.c_ip + g.c_zk := by
    have h1 : g.c_ip ≤ g.c_ip + g.c_zk := by
      have := rat_add_le_add_left (c := g.c_ip) hw.hc_zk_nonneg
      rw [Rat.add_zero] at this
      exact this
    exact rat_lt_of_lt_of_le hcip h1
  have hstrict := compliant_strictly_prefers_decline g prof hpbe.valid hdp_nonneg hcost
  have hsig0 := mix_argmax_eq_zero hstrict hpbe.valid.hsC_lo hpbe.optC
  rw [hsep.1] at hsig0
  exact (by decide : (1 : Rat) ≠ 0) hsig0

/-- Theorem P1c (Universal Pooling & 100% Crisis Breakdown under High `c_ip` + Distrust `p < μ*`):
    In EVERY PBE (pure or mixed), `σ_C = 0`, `σ_D = 0`, `r(noVerify) = 0`, and `breakdownProb = 1`. -/
theorem p1_high_cip_unique_pooling_breakdown (g : CrisisGame) (hw : WellPosed g)
    (hdp_nonneg : (0 : Rat) ≤ deltaPeace g)
    (hcip : deltaPeace g < g.c_ip)
    (hdistrust : g.prior < muStar g)
    (prof : Profile) (hpbe : IsPBE g prof) :
    prof.sigC = 0 ∧ prof.sigD = 0 ∧ prof.rNo = 0 ∧ breakdownProb g prof = 1 := by
  have hcost_pos : (0 : Rat) < g.c_ip + g.c_zk :=
    rat_add_pos_of_pos_of_nonneg (rat_lt_of_le_of_lt hdp_nonneg hcip) hw.hc_zk_nonneg
  have hcost : deltaPeace g < g.c_ip + g.c_zk := by
    have h1 : g.c_ip ≤ g.c_ip + g.c_zk := by
      have := rat_add_le_add_left (c := g.c_ip) hw.hc_zk_nonneg
      rw [Rat.add_zero] at this
      exact this
    exact rat_lt_of_lt_of_le hcip h1
  -- Step 1: Compliant strictly prefers decline -> sigC = 0
  have hsigC : prof.sigC = 0 :=
    mix_argmax_eq_zero (compliant_strictly_prefers_decline g prof hpbe.valid hdp_nonneg hcost)
      hpbe.valid.hsC_lo hpbe.optC
  -- Step 2: Defecting must also play sigD = 0
  have hsigD : prof.sigD = 0 := by
    by_cases hd0 : prof.sigD = 0
    · exact hd0
    · have hd_pos : (0 : Rat) < prof.sigD :=
        Rat.lt_iff_le_and_ne.mpr ⟨hpbe.valid.hsD_lo, Ne.symm hd0⟩
      have hcost_tot : (0 : Rat) < g.c_ip + g.c_zk + g.c_spoof :=
        rat_add_pos_of_pos_of_nonneg hcost_pos hw.hc_spoof_nonneg
      have hD_strict : euS_D_try g prof < euS_D_dec g prof := by
        by_cases ha0 : g.alpha = 0
        · unfold euS_D_try euS_D_dec
          rw [ha0, Rat.zero_mul, Rat.zero_add, rat_sub_zero, Rat.one_mul]
          have h1 : (prof.rNo * g.uS_D_acc + (1 - prof.rNo) * g.uS_D_chal - g.pen_catch) -
              g.c_ip - g.c_zk - g.c_spoof ≤
              (prof.rNo * g.uS_D_acc + (1 - prof.rNo) * g.uS_D_chal) -
                (g.c_ip + g.c_zk + g.c_spoof) := by
            rw [rat_sub_sub_eq_sub_add, rat_sub_sub_eq_sub_add, ← Rat.add_assoc]
            exact rat_sub_le_sub_right (rat_sub_nonneg_le hw.hpen_nonneg)
          have h2 : (prof.rNo * g.uS_D_acc + (1 - prof.rNo) * g.uS_D_chal) -
              (g.c_ip + g.c_zk + g.c_spoof) <
              (prof.rNo * g.uS_D_acc + (1 - prof.rNo) * g.uS_D_chal) := by
            apply rat_sub_pos_iff.mp
            rw [rat_sub_sub_self_left]
            exact hcost_tot
          exact rat_lt_of_le_of_lt h1 h2
        · have ha_pos : (0 : Rat) < g.alpha :=
            Rat.lt_iff_le_and_ne.mpr ⟨hw.halpha_nonneg, Ne.symm ha0⟩
          have h1mp : (0 : Rat) < 1 - g.prior := rat_sub_pos_iff.mpr hw.hp_lt_one
          have hpv_pos : (0 : Rat) < probVer g prof := by
            unfold probVer probC_ver probD_ver
            rw [hsigC, Rat.mul_zero, Rat.zero_add]
            exact rat_mul_pos (rat_mul_pos h1mp hd_pos) ha_pos
          have hmuV0 : prof.muVer = 0 := by
            have hb := hpbe.bayes_ver hpv_pos
            unfold probC_ver at hb
            rw [hsigC, Rat.mul_zero, rat_zero_div] at hb
            exact hb
          have hrV0 : prof.rVer = 0 := by
            have hlt : euR_acc g prof.muVer < euR_chal g prof.muVer := by
              rw [(p1_receiver_threshold_iff g hw prof.muVer).2.1, hmuV0]
              exact (p1_receiver_threshold_iff g hw 0).1.1
            exact mix_argmax_eq_zero hlt hpbe.valid.hrV_lo hpbe.optR_ver
          have hD_le : g.uS_D_chal ≤ euS_D_dec g prof := by
            unfold euS_D_dec
            exact (mix_bounds_of_le (Rat.le_of_lt (rat_sub_pos_iff.mp hw.hgain_pos))
              hpbe.valid.hrN_lo hpbe.valid.hrN_hi).1
          have h1ma : (0 : Rat) ≤ 1 - g.alpha := rat_sub_nonneg_iff.mpr hw.halpha_le_one
          have hterm1 : g.alpha * (prof.rVer * g.uS_D_acc + (1 - prof.rVer) * g.uS_D_chal) ≤
              g.alpha * euS_D_dec g prof := by
            rw [hrV0, Rat.zero_mul, Rat.zero_add, rat_sub_zero, Rat.one_mul]
            exact Rat.mul_le_mul_of_nonneg_left hD_le hw.halpha_nonneg
          have hterm2 : (1 - g.alpha) * (euS_D_dec g prof - g.pen_catch) ≤
              (1 - g.alpha) * euS_D_dec g prof :=
            Rat.mul_le_mul_of_nonneg_left (rat_sub_nonneg_le hw.hpen_nonneg) h1ma
          have hsum_le :
              g.alpha * (prof.rVer * g.uS_D_acc + (1 - prof.rVer) * g.uS_D_chal) +
              (1 - g.alpha) * (euS_D_dec g prof - g.pen_catch) ≤ euS_D_dec g prof := by
            have hs := rat_add_le_add hterm1 hterm2
            rw [← Rat.add_mul, rat_add_sub_cancel, Rat.one_mul] at hs
            exact hs
          unfold euS_D_try
          change g.alpha * (prof.rVer * g.uS_D_acc + (1 - prof.rVer) * g.uS_D_chal) +
              (1 - g.alpha) * (euS_D_dec g prof - g.pen_catch) - g.c_ip - g.c_zk - g.c_spoof <
              euS_D_dec g prof
          have h1 :
              g.alpha * (prof.rVer * g.uS_D_acc + (1 - prof.rVer) * g.uS_D_chal) +
              (1 - g.alpha) * (euS_D_dec g prof - g.pen_catch) - g.c_ip - g.c_zk - g.c_spoof ≤
              euS_D_dec g prof - (g.c_ip + g.c_zk + g.c_spoof) := by
            rw [rat_sub_sub_eq_sub_add, rat_sub_sub_eq_sub_add, ← Rat.add_assoc]
            exact rat_sub_le_sub_right hsum_le
          have h2 : euS_D_dec g prof - (g.c_ip + g.c_zk + g.c_spoof) < euS_D_dec g prof := by
            apply rat_sub_pos_iff.mp
            rw [rat_sub_sub_self_left]
            exact hcost_tot
          exact rat_lt_of_le_of_lt h1 h2
      exact mix_argmax_eq_zero hD_strict hpbe.valid.hsD_lo hpbe.optD
  -- Step 3: With sigC = 0 and sigD = 0, probNo = 1, muNo = prior < muStar -> rNo = 0 -> breakdown = 1
  have hprobNo : probNo g prof = 1 := by
    unfold probNo probC_no probD_no
    rw [hsigC, hsigD, Rat.zero_mul, rat_sub_zero, Rat.mul_one, Rat.mul_one, rat_add_sub_cancel]
  have hprobVer : probVer g prof = 0 := by
    unfold probVer probC_ver probD_ver
    rw [hsigC, hsigD, Rat.mul_zero, Rat.mul_zero, Rat.zero_mul, Rat.add_zero]
  have hmuNo : prof.muNo = g.prior := by
    have hb := hpbe.bayes_no (by rw [hprobNo]; decide)
    unfold probC_no at hb
    rw [hsigC, rat_sub_zero, Rat.mul_one, hprobNo, rat_div_one] at hb
    exact hb
  have hrNo : prof.rNo = 0 := by
    have hlt : euR_acc g prof.muNo < euR_chal g prof.muNo := by
      rw [(p1_receiver_threshold_iff g hw prof.muNo).2.1, hmuNo]
      exact hdistrust
    exact mix_argmax_eq_zero hlt hpbe.valid.hrN_lo hpbe.optR_no
  have hbrk : breakdownProb g prof = 1 := by
    unfold breakdownProb
    rw [hprobVer, hprobNo, hrNo, Rat.zero_mul, Rat.zero_add, rat_sub_zero, Rat.one_mul]
  exact ⟨hsigC, hsigD, hrNo, hbrk⟩

/-! ## 3. (P2) Zero-IP Boundary Verification Separating-PBE Existence & Strict Breakdown Reduction -/

/-- Canonical separating PBE profile: `C` verifies, `D` declines, `R` accommodates iff `verify`. -/
def sepProfile : Profile :=
  { sigC := 1, sigD := 0, rVer := 1, rNo := 0, muVer := 1, muNo := 0 }

/-- Theorem P2a (Zero-IP Boundary Verification Separating-PBE Existence):
    Under `c_ip = 0`, `c_zk ≤ Delta_peace`, and `α * gain_cheat ≤ c_zk + c_spoof + (1 - α) * pen_catch`,
    `sepProfile` is a valid Perfect Bayesian Equilibrium with exact on-path Bayes beliefs. -/
theorem p2_zero_ip_separating_pbe_exists (g : CrisisGame) (hw : WellPosed g)
    (hcip0 : g.c_ip = 0)
    (hIC_C : g.c_zk ≤ deltaPeace g)
    (hIC_D : g.alpha * gainCheat g ≤ g.c_zk + g.c_spoof + (1 - g.alpha) * g.pen_catch) :
    IsPBE g sepProfile ∧ IsSeparating sepProfile := by
  have h01 : (0 : Rat) ≤ 1 := by decide
  have hval : ValidProfile sepProfile :=
    ⟨h01, Rat.le_refl, Rat.le_refl, h01, h01, Rat.le_refl,
     Rat.le_refl, h01, h01, Rat.le_refl, Rat.le_refl, h01⟩
  have hC_ic : euS_C_dec g sepProfile ≤ euS_C_try g sepProfile := by
    unfold euS_C_dec euS_C_try sepProfile
    simp only [Rat.zero_mul, Rat.zero_add, Rat.one_mul, rat_sub_zero, rat_sub_self,
               Rat.add_zero, hcip0]
    unfold deltaPeace at hIC_C
    have h1 := rat_add_le_add_right (c := g.uS_C_chal - g.c_zk) hIC_C
    rw [rat_add_sub_cancel, rat_sub_add_sub] at h1
    exact h1
  have hD_ic : euS_D_try g sepProfile ≤ euS_D_dec g sepProfile := by
    unfold euS_D_try euS_D_dec sepProfile
    simp only [Rat.zero_mul, Rat.zero_add, Rat.one_mul, rat_sub_zero, rat_sub_self, Rat.add_zero]
    have hdiff := defecting_sep_deviation_diff g
    rw [hcip0, rat_sub_zero, Rat.zero_add] at hdiff
    -- hdiff : LHS - uS_D_chal = alpha * gainCheat - (c_zk + c_spoof + (1-alpha)*pen_catch)
    rw [hcip0, rat_sub_zero]
    apply rat_sub_nonneg_iff.mp
    rw [← rat_neg_sub, hdiff, rat_neg_sub]
    exact rat_sub_nonneg_iff.mpr hIC_D
  have hR_ver : euR_chal g 1 ≤ euR_acc g 1 := by
    rw [(p1_receiver_threshold_iff g hw 1).2.2]
    exact Rat.le_of_lt (p1_receiver_threshold_iff g hw 1).1.2
  have hR_no : euR_acc g 0 ≤ euR_chal g 0 := by
    apply Rat.le_of_lt
    rw [(p1_receiver_threshold_iff g hw 0).2.1]
    exact (p1_receiver_threshold_iff g hw 0).1.1
  have hB_ver : (0 : Rat) < probVer g sepProfile →
      sepProfile.muVer = probC_ver g sepProfile / probVer g sepProfile := by
    intro _
    unfold sepProfile probVer probC_ver probD_ver
    simp only [Rat.mul_one, Rat.mul_zero, Rat.zero_mul, Rat.add_zero]
    exact (rat_div_self (rat_ne_of_lt hw.hp_pos).symm).symm
  have hB_no : (0 : Rat) < probNo g sepProfile →
      sepProfile.muNo = probC_no g sepProfile / probNo g sepProfile := by
    intro _
    unfold sepProfile probNo probC_no probD_no
    simp only [rat_sub_self, Rat.mul_zero, Rat.zero_mul, rat_sub_zero, Rat.mul_one,
               Rat.zero_add, rat_zero_div]
  refine ⟨⟨hval, ?_, ?_, ?_, ?_, hB_ver, hB_no⟩, rfl, rfl⟩
  · intro s _ hs_hi; exact mix_max_at_one hC_ic hs_hi
  · intro s hs_lo _; exact mix_max_at_zero hD_ic hs_lo
  · intro r _ hr_hi; exact mix_max_at_one hR_ver hr_hi
  · intro r hr_lo _; exact mix_max_at_zero hR_no hr_lo

/-- Theorem P2b (Strict Breakdown Reduction & Compliant Welfare Gain of Zero-IP Verification):
    Zero-IP separation achieves `breakdownProb = 1 - p < 1` (strictly reducing war risk by `p > 0`
    compared to `c_ip > Delta_peace` pooling) and strictly increases Compliant welfare when `c_zk < Delta_peace`. -/
theorem p2_zero_ip_strict_breakdown_reduction (g : CrisisGame) (hw : WellPosed g)
    (hcip0 : g.c_ip = 0) (hczk_lt : g.c_zk < deltaPeace g) :
    breakdownProb g sepProfile = 1 - g.prior ∧
    breakdownProb g sepProfile < 1 ∧
    1 - breakdownProb g sepProfile = g.prior ∧
    g.uS_C_chal < euS_C_try g sepProfile := by
  have hbrk : breakdownProb g sepProfile = 1 - g.prior := by
    unfold breakdownProb probVer probNo probC_ver probD_ver probC_no probD_no sepProfile
    simp only [rat_sub_self, rat_sub_zero, Rat.mul_zero, Rat.zero_mul, Rat.mul_one,
               Rat.zero_add, Rat.add_zero]
  refine ⟨hbrk, ?_, ?_, ?_⟩
  · rw [hbrk]
    apply rat_sub_pos_iff.mp
    rw [rat_sub_sub_self_left]
    exact hw.hp_pos
  · rw [hbrk, rat_sub_sub_self_left]
  · unfold euS_C_try sepProfile
    simp only [Rat.one_mul, rat_sub_self, Rat.zero_mul, Rat.add_zero, hcip0, rat_sub_zero]
    unfold deltaPeace at hczk_lt
    have h1 := rat_add_lt_add_right (c := g.uS_C_chal - g.c_zk) hczk_lt
    rw [rat_add_sub_cancel, rat_sub_add_sub] at h1
    exact h1

/-- Theorem P2c (Exact Conformal Soundness Ceiling `α_max`):
    `D`'s incentive-compatibility condition holds iff `α ≤ (c_zk + c_spoof + pen_catch) / (gain_cheat + pen_catch)`. -/
theorem p2_conformal_threshold_exact (g : CrisisGame) (hw : WellPosed g) :
    (g.alpha * gainCheat g ≤ g.c_zk + g.c_spoof + (1 - g.alpha) * g.pen_catch) ↔
    g.alpha ≤ (g.c_zk + g.c_spoof + g.pen_catch) / (gainCheat g + g.pen_catch) := by
  have hden : (0 : Rat) < gainCheat g + g.pen_catch :=
    rat_add_pos_of_pos_of_nonneg hw.hgain_pos hw.hpen_nonneg
  rw [rat_le_div_iff hden, Rat.mul_add]
  have hre : g.c_zk + g.c_spoof + (1 - g.alpha) * g.pen_catch =
      (g.c_zk + g.c_spoof + g.pen_catch) - g.alpha * g.pen_catch := by
    rw [rat_sub_mul, Rat.one_mul]
    simp only [Rat.sub_eq_add_neg, Rat.add_assoc]
  rw [hre]
  constructor
  · intro h
    have h1 := rat_add_le_add_right (c := g.alpha * g.pen_catch) h
    rw [rat_sub_add_cancel] at h1
    exact h1
  · intro h
    have h1 := rat_add_le_add_right (c := -(g.alpha * g.pen_catch)) h
    rw [Rat.add_assoc, Rat.add_neg_cancel, Rat.add_zero, ← Rat.sub_eq_add_neg] at h1
    exact h1

/-! ## 4. (P3) Exact Fearon / Powell / Schultz Failure-Wall Theorems (W1-W4) -/

/-- Theorem W1a (Fearon 1995 #3 / Wall #1 — Issue Indivisibility / Empty Bargaining Range):
    When incompatible minimum demands satisfy `d_S + d_R > V`, NO feasible peaceful split exists. -/
theorem w1_indivisibility_no_feasible_peace (V dS dR : Rat) (h_empty : V < dS + dR) :
    ¬ ∃ xS xR : Rat, xS + xR ≤ V ∧ dS ≤ xS ∧ dR ≤ xR := by
  rintro ⟨xS, xR, hsum, hS, hR⟩
  have h2 : dS + dR ≤ V := Rat.le_trans (rat_add_le_add hS hR) hsum
  exact rat_ne_of_lt (rat_lt_of_lt_of_le h_empty h2) rfl

/-- Theorem W1b (Negative Peaceful Surplus Breaks Separating PBE Even at `c_ip = 0, c_zk = 0, α = 0`):
    If `Delta_peace < 0`, no separating PBE exists regardless of perfect zero-cost verification. -/
theorem w1_negative_surplus_no_separating_pbe (g : CrisisGame) (hw : WellPosed g)
    (hneg : deltaPeace g < 0) :
    ¬ ∃ prof : Profile, IsPBE g prof ∧ IsSeparating prof := by
  rintro ⟨prof, hpbe, hsep⟩
  have ⟨_, hrV1, _, hrN0⟩ := separating_forces_rVer1_rNo0 g hw prof hpbe hsep
  have hC_lt : euS_C_try g prof < euS_C_dec g prof := by
    unfold euS_C_try euS_C_dec
    rw [hrV1, hrN0, Rat.one_mul, rat_sub_self, Rat.zero_mul, Rat.add_zero,
        Rat.zero_mul, Rat.zero_add, rat_sub_zero, Rat.one_mul, rat_sub_sub_eq_sub_add]
    have h1 : g.uS_C_acc - (g.c_ip + g.c_zk) ≤ g.uS_C_acc :=
      rat_sub_nonneg_le (rat_add_nonneg hw.hc_ip_nonneg hw.hc_zk_nonneg)
    have hacc_lt : g.uS_C_acc < g.uS_C_chal := by
      unfold deltaPeace at hneg
      have h0 := rat_add_lt_add_right (c := g.uS_C_chal) hneg
      rw [rat_sub_add_cancel, Rat.zero_add] at h0
      exact h0
    exact rat_lt_of_le_of_lt h1 hacc_lt
  have hsig0 := mix_argmax_eq_zero hC_lt hpbe.valid.hsC_lo hpbe.optC
  rw [hsep.1] at hsig0
  exact (by decide : (1 : Rat) ≠ 0) hsig0

/-- Theorem W2a (Wall #2 — Physical Oracle Spoofing Breaks Separating PBE Even at `c_ip = 0`):
    If Defecting can spoof the physical sensor (`alpha = 1`) at cost `c_ip + c_zk + c_spoof < gain_cheat`,
    NO separating PBE (`σ_C = 1, σ_D = 0`) exists. -/
theorem w2_oracle_spoofing_breaks_separating_pbe (g : CrisisGame) (hw : WellPosed g)
    (hspoof_alpha : g.alpha = 1)
    (hcheap_spoof : g.c_ip + g.c_zk + g.c_spoof < gainCheat g) :
    ¬ ∃ prof : Profile, IsPBE g prof ∧ IsSeparating prof := by
  rintro ⟨prof, hpbe, hsep⟩
  have ⟨_, hrV1, _, hrN0⟩ := separating_forces_rVer1_rNo0 g hw prof hpbe hsep
  have hdev := hpbe.optD 1 (by decide) Rat.le_refl
  unfold euS_D_mix euS_D_try euS_D_dec at hdev
  rw [hsep.2, hrV1, hrN0, hspoof_alpha] at hdev
  simp only [Rat.one_mul, Rat.zero_mul, rat_sub_self, rat_sub_zero, Rat.add_zero, Rat.zero_add] at hdev
  rw [rat_sub_sub_eq_sub_add, rat_sub_sub_eq_sub_add, ← Rat.add_assoc] at hdev
  have hcontrad : gainCheat g ≤ g.c_ip + g.c_zk + g.c_spoof := by
    unfold gainCheat
    have h1 := rat_add_le_add_right (c := (g.c_ip + g.c_zk + g.c_spoof) - g.uS_D_chal) hdev
    rw [rat_sub_add_sub, rat_add_sub_cancel] at h1
    exact h1
  exact rat_ne_of_lt (rat_lt_of_lt_of_le hcheap_spoof hcontrad) rfl

/-- Theorem W2b (Full Spoofing Pooling Restores 100% Crisis Breakdown under Distrust `p < μ*`):
    When `alpha = 1` and both types pool on `verify` (`σ_C = 1, σ_D = 1`), Bayes' rule yields `μ(verify) = p < μ*`,
    forcing `r(verify) = 0` and `breakdownProb = 1`. -/
theorem w2_full_spoof_pooling_restores_breakdown (g : CrisisGame) (hw : WellPosed g)
    (hspoof_alpha : g.alpha = 1) (hdistrust : g.prior < muStar g)
    (prof : Profile) (hpbe : IsPBE g prof) (hpoolC : prof.sigC = 1) (hpoolD : prof.sigD = 1) :
    prof.muVer = g.prior ∧ prof.rVer = 0 ∧ breakdownProb g prof = 1 := by
  have hpv1 : probVer g prof = 1 := by
    unfold probVer probC_ver probD_ver
    rw [hpoolC, hpoolD, hspoof_alpha, Rat.mul_one, Rat.mul_one, Rat.mul_one, rat_add_sub_cancel]
  have hpn0 : probNo g prof = 0 := by
    unfold probNo probC_no probD_no
    rw [hpoolC, hpoolD, hspoof_alpha, Rat.mul_one, rat_sub_self, Rat.mul_zero, Rat.mul_zero, Rat.add_zero]
  have hmuV : prof.muVer = g.prior := by
    have hb := hpbe.bayes_ver (by rw [hpv1]; decide)
    unfold probC_ver at hb
    rw [hpoolC, Rat.mul_one, hpv1, rat_div_one] at hb
    exact hb
  have hrV0 : prof.rVer = 0 := by
    have hlt : euR_acc g prof.muVer < euR_chal g prof.muVer := by
      rw [(p1_receiver_threshold_iff g hw prof.muVer).2.1, hmuV]
      exact hdistrust
    exact mix_argmax_eq_zero hlt hpbe.valid.hrV_lo hpbe.optR_ver
  have hbrk : breakdownProb g prof = 1 := by
    unfold breakdownProb
    rw [hpv1, hpn0, hrV0, Rat.zero_mul, Rat.add_zero, rat_sub_zero, Rat.one_mul]
  exact ⟨hmuV, hrV0, hbrk⟩

/-! ### (W3) Dynamic Power-Shift Commitment Failure (Powell 2006 / Fearon 1995 #2 / Wall #3) -/

/-- Two-period complete-information shifting-power game (full public observability: `c_ip = c_zk = α = 0`). -/
structure ShiftingPowerGame where
  V : Rat       -- per-period divisible pie (> 0)
  delta : Rat   -- common discount factor ∈ (0, 1)
  q1 : Rat      -- declining state R's Period-1 military win probability ∈ (0, 1)
  q2 : Rat      -- declining state R's Period-2 military win probability (0 ≤ q2 < q1)
  kR : Rat      -- R's war cost (> 0)
  kS : Rat      -- S's war cost (> 0)

def uR_fight_t1 (sp : ShiftingPowerGame) : Rat := (1 + sp.delta) * sp.q1 * sp.V - sp.kR
def uS_fight_t1 (sp : ShiftingPowerGame) : Rat := (1 + sp.delta) * (1 - sp.q1) * sp.V - sp.kS

def uR_peace_nocommit (sp : ShiftingPowerGame) (x1 : Rat) : Rat :=
  x1 + sp.delta * (sp.q2 * sp.V - sp.kR)

/-- Exact Powell (2006) identity for `uR_fight_t1 - uR_peace_nocommit(V)`. -/
private theorem powell_diff_identity (sp : ShiftingPowerGame) :
    uR_fight_t1 sp - uR_peace_nocommit sp sp.V =
    sp.delta * (sp.q1 - sp.q2) * sp.V - ((1 - sp.q1) * sp.V + (1 - sp.delta) * sp.kR) := by
  unfold uR_fight_t1 uR_peace_nocommit
  -- Split into V-terms and kR-terms cleanly!
  have h1 : (1 + sp.delta) * sp.q1 * sp.V - sp.V - sp.delta * (sp.q2 * sp.V) =
      sp.delta * (sp.q1 - sp.q2) * sp.V - (1 - sp.q1) * sp.V := by
    rw [Rat.add_mul, Rat.one_mul, Rat.add_mul, rat_mul_sub, rat_sub_mul, rat_sub_mul,
        Rat.one_mul, Rat.mul_assoc sp.delta sp.q2 sp.V]
    simp only [Rat.sub_eq_add_neg, Rat.neg_add, Rat.neg_neg, Rat.add_assoc]
    rw [rat_add_swap (sp.q1 * sp.V) (sp.delta * sp.q1 * sp.V),
        rat_add_swap (sp.q1 * sp.V) (-sp.V),
        Rat.add_comm (sp.q1 * sp.V) (-(sp.delta * (sp.q2 * sp.V))),
        rat_add_swap (-sp.V) (-(sp.delta * (sp.q2 * sp.V)))]
  have h2 : sp.delta * sp.kR - sp.kR = -((1 - sp.delta) * sp.kR) := by
    rw [rat_sub_mul, Rat.one_mul, rat_neg_sub]
  -- Now combine LHS and RHS via the exact V-terms + kR-terms split
  have hL :
      ((1 + sp.delta) * sp.q1 * sp.V - sp.kR) - (sp.V + sp.delta * (sp.q2 * sp.V - sp.kR)) =
      ((1 + sp.delta) * sp.q1 * sp.V - sp.V - sp.delta * (sp.q2 * sp.V)) + (sp.delta * sp.kR - sp.kR) := by
    rw [rat_mul_sub]
    simp only [Rat.sub_eq_add_neg, Rat.neg_add, Rat.neg_neg, Rat.add_assoc]
    rw [Rat.add_comm (-sp.kR) (-sp.V + (-(sp.delta * (sp.q2 * sp.V)) + sp.delta * sp.kR))]
    simp only [Rat.add_assoc]
  rw [hL, h1, h2]
  simp only [Rat.sub_eq_add_neg, Rat.neg_add, Rat.add_assoc]

/-- Theorem W3a (Powell 2006 / Fearon 1995 #2 — Preventive War Under Complete Information):
    Even with full public observability (`c_ip = c_zk = α = 0`) and strictly positive total peaceful
    surplus (`kR + kS > 0`), whenever `δ * (q1 - q2) * V > (1 - q1) * V + (1 - δ) * kR`,
    EVERY feasible Period-1 offer `x1 ≤ V` gives declining state `R` strictly less than preventive war. -/
theorem w3_powell_preventive_war_under_full_observability (sp : ShiftingPowerGame)
    (hkR : (0 : Rat) < sp.kR) (hkS : (0 : Rat) < sp.kS)
    (hshift : (1 - sp.q1) * sp.V + (1 - sp.delta) * sp.kR < sp.delta * (sp.q1 - sp.q2) * sp.V) :
    (uR_fight_t1 sp + uS_fight_t1 sp < (1 + sp.delta) * sp.V) ∧
    (∀ x1 : Rat, x1 ≤ sp.V → uR_peace_nocommit sp x1 < uR_fight_t1 sp) := by
  constructor
  · unfold uR_fight_t1 uS_fight_t1
    have hsum : (1 + sp.delta) * sp.q1 * sp.V + (1 + sp.delta) * (1 - sp.q1) * sp.V =
        (1 + sp.delta) * sp.V := by
      rw [← Rat.add_mul, ← Rat.mul_add, rat_add_sub_cancel, Rat.mul_one]
    have hre : ((1 + sp.delta) * sp.q1 * sp.V - sp.kR) +
        ((1 + sp.delta) * (1 - sp.q1) * sp.V - sp.kS) =
        (1 + sp.delta) * sp.V - (sp.kR + sp.kS) := by
      rw [← hsum]
      simp only [Rat.sub_eq_add_neg, Rat.neg_add, Rat.add_assoc]
      rw [rat_add_swap (-sp.kR)]
    rw [hre]
    apply rat_sub_pos_iff.mp
    rw [rat_sub_sub_self_left]
    exact rat_add_pos hkR hkS
  · intro x1 hx1
    have hmax_offer : uR_peace_nocommit sp x1 ≤ uR_peace_nocommit sp sp.V :=
      rat_add_le_add_right hx1
    have hlt : uR_peace_nocommit sp sp.V < uR_fight_t1 sp := by
      apply rat_sub_pos_iff.mp
      rw [powell_diff_identity]
      exact rat_sub_pos_iff.mpr hshift
    exact rat_lt_of_le_of_lt hmax_offer hlt

/-- Theorem W3b (Binding Period-2 Commitment Restores Pareto-Dominating Peace):
    If `S` can credibly commit to Period-2 split `x2 = q1 * V`, then `(x1 = q1*V, x2 = q1*V)` is
    feasible and strictly preferred to war by BOTH states. -/
theorem w3_enforceable_commitment_restores_peace (sp : ShiftingPowerGame)
    (hV : (0 : Rat) < sp.V) (hq1_lo : (0 : Rat) ≤ sp.q1) (hq1_hi : sp.q1 ≤ 1)
    (hkR : (0 : Rat) < sp.kR) (hkS : (0 : Rat) < sp.kS) :
    let x := sp.q1 * sp.V
    ((0 : Rat) ≤ x ∧ x ≤ sp.V) ∧
    (uR_fight_t1 sp < x + sp.delta * x) ∧
    (uS_fight_t1 sp < (sp.V - x) + sp.delta * (sp.V - x)) := by
  refine ⟨⟨rat_mul_nonneg hq1_lo (Rat.le_of_lt hV), ?_⟩, ?_, ?_⟩
  · have h := rat_mul_le_mul_of_nonneg_right hq1_hi (Rat.le_of_lt hV)
    rw [Rat.one_mul] at h
    exact h
  · unfold uR_fight_t1
    have h1 : sp.q1 * sp.V + sp.delta * (sp.q1 * sp.V) = (1 + sp.delta) * sp.q1 * sp.V := by
      rw [Rat.add_mul, Rat.one_mul, Rat.add_mul, Rat.mul_assoc]
    rw [h1]
    apply rat_sub_pos_iff.mp
    rw [rat_sub_sub_self_left]
    exact hkR
  · unfold uS_fight_t1
    have hvx : sp.V - sp.q1 * sp.V = (1 - sp.q1) * sp.V := by
      rw [rat_sub_mul, Rat.one_mul]
    rw [hvx]
    have h1 : (1 - sp.q1) * sp.V + sp.delta * ((1 - sp.q1) * sp.V) =
        (1 + sp.delta) * (1 - sp.q1) * sp.V := by
      rw [Rat.add_mul, Rat.one_mul, Rat.add_mul, Rat.mul_assoc]
    rw [h1]
    apply rat_sub_pos_iff.mp
    rw [rat_sub_sub_self_left]
    exact hkS

/-! ### (W4) Domestic Audience / Partisan-Correlation Coupling (Schultz 2001 / Ladha 1992 / Wall #4) -/

/-- Ladha (1992) effective independent domestic veto actors `N_eff(K, ρ) = K / (1 + (K - 1) * ρ)`. -/
def nEff (K : Nat) (rho : Rat) : Rat :=
  (K : Rat) / (1 + ((K - 1 : Nat) : Rat) * rho)

/-- Domestic opposition / audience deterrence scaling with independent veto diversity `N_eff - 1`. -/
def audCost (lam : Rat) (K : Nat) (rho : Rat) : Rat :=
  lam * (nEff K rho - 1)

private theorem nat_cast_sub_one {K : Nat} (hK : 1 ≤ K) :
    ((K - 1 : Nat) : Rat) = (K : Rat) - 1 := by
  have h : K = (K - 1) + 1 := (Nat.sub_add_cancel hK).symm
  have hcast : (K : Rat) = ((K - 1 : Nat) : Rat) + 1 := by
    conv => lhs; rw [h]
    rw [Rat.natCast_add]
    rfl
  rw [hcast, Rat.sub_eq_add_neg, Rat.add_assoc, Rat.add_neg_cancel, Rat.add_zero]

private theorem nat_cast_pos_of_one_le {K : Nat} (hK : 1 ≤ K) : (0 : Rat) < (K : Rat) :=
  Rat.natCast_lt_natCast.mpr (Nat.lt_of_lt_of_le (by decide) hK)

private theorem nat_cast_nonneg (n : Nat) : (0 : Rat) ≤ (n : Rat) :=
  Rat.natCast_le_natCast.mpr (Nat.zero_le n)

private theorem denom_pos {K : Nat} {rho : Rat} (hrho : (0 : Rat) < rho) :
    (0 : Rat) < 1 + ((K - 1 : Nat) : Rat) * rho :=
  rat_add_pos_of_pos_of_nonneg (by decide) (rat_mul_nonneg (nat_cast_nonneg (K - 1)) (Rat.le_of_lt hrho))

/-- Theorem W4a (Partisan Monoculture Collapses Domestic Audience Credibility):
    At `ρ = 1`, `N_eff(K, 1) = 1` and `audCost(λ, K, 1) = 0` for EVERY legislature size `K ≥ 1`. -/
theorem w4_partisan_monoculture_collapses_audience (lam : Rat) (K : Nat) (hK : 1 ≤ K) :
    nEff K 1 = 1 ∧ audCost lam K 1 = 0 := by
  have hne : (K : Rat) ≠ 0 := (rat_ne_of_lt (nat_cast_pos_of_one_le hK)).symm
  have hn : nEff K 1 = 1 := by
    unfold nEff
    rw [Rat.mul_one, nat_cast_sub_one hK, rat_add_sub_cancel]
    exact rat_div_self hne
  refine ⟨hn, ?_⟩
  unfold audCost
  rw [hn, rat_sub_self, Rat.mul_zero]

/-- Theorem W4b (`N_eff(K, ρ) ≤ 1 / ρ` Upper Bound on Domestic Veto Diversity). -/
theorem w4_nEff_le_inv_rho (K : Nat) (rho : Rat) (hK : 1 ≤ K)
    (hrho_pos : (0 : Rat) < rho) (hrho_le : rho ≤ 1) :
    nEff K rho ≤ 1 / rho := by
  unfold nEff
  have hd : (0 : Rat) < 1 + ((K - 1 : Nat) : Rat) * rho := denom_pos hrho_pos
  rw [rat_div_le_iff hd]
  have hmul : (1 / rho) * (1 + ((K - 1 : Nat) : Rat) * rho) =
      (1 + ((K - 1 : Nat) : Rat) * rho) / rho := by
    rw [Rat.div_def, Rat.div_def, Rat.one_mul, Rat.mul_comm]
  rw [hmul, rat_le_div_iff hrho_pos, nat_cast_sub_one hK, rat_sub_mul, Rat.one_mul]
  have h1 := rat_add_le_add_right (c := (K : Rat) * rho - rho) hrho_le
  rw [rat_add_sub_cancel] at h1
  exact h1

/-- Theorem W4c (Schultz 2001 + Ladha 1992 Correlation Collapse Kills Separating PBE for ALL `K ≥ 1`):
    When `pen_catch = audCost λ K ρ` and partisan correlation `ρ` is so high that
    `λ * (1 / ρ - 1) * (1 - α) < α * gain_cheat - (c_ip + c_zk + c_spoof)`,
    NO formal legislature size `K ≥ 1` can sustain a separating PBE. -/
theorem w4_high_rho_kills_separating_pbe_for_all_K (g : CrisisGame) (lam rho : Rat) (K : Nat)
    (hw : WellPosed g) (hK : 1 ≤ K)
    (hlam : (0 : Rat) ≤ lam) (hrho_pos : (0 : Rat) < rho) (hrho_le : rho ≤ 1)
    (hpen : g.pen_catch = audCost lam K rho)
    (hcorr_collapse :
      lam * (1 / rho - 1) * (1 - g.alpha) < g.alpha * gainCheat g - (g.c_ip + g.c_zk + g.c_spoof)) :
    ¬ ∃ prof : Profile, IsPBE g prof ∧ IsSeparating prof := by
  rintro ⟨prof, hpbe, hsep⟩
  have ⟨_, hrV1, _, hrN0⟩ := separating_forces_rVer1_rNo0 g hw prof hpbe hsep
  have hpen_ub : g.pen_catch ≤ lam * (1 / rho - 1) := by
    rw [hpen]
    unfold audCost
    exact Rat.mul_le_mul_of_nonneg_left
      (rat_sub_le_sub_right (w4_nEff_le_inv_rho K rho hK hrho_pos hrho_le)) hlam
  have h1ma : (0 : Rat) ≤ 1 - g.alpha := rat_sub_nonneg_iff.mpr hw.halpha_le_one
  have hpen_term_lt : (1 - g.alpha) * g.pen_catch <
      g.alpha * gainCheat g - (g.c_ip + g.c_zk + g.c_spoof) := by
    rw [Rat.mul_comm]
    exact rat_lt_of_le_of_lt (rat_mul_le_mul_of_nonneg_right hpen_ub h1ma) hcorr_collapse
  have hdev := hpbe.optD 1 (by decide) Rat.le_refl
  unfold euS_D_mix euS_D_try euS_D_dec at hdev
  rw [hsep.2, hrV1, hrN0] at hdev
  simp only [Rat.one_mul, Rat.zero_mul, rat_sub_self, rat_sub_zero, Rat.add_zero, Rat.zero_add] at hdev
  have hpos : (0 : Rat) <
      g.alpha * g.uS_D_acc + (1 - g.alpha) * (g.uS_D_chal - g.pen_catch) -
        g.c_ip - g.c_zk - g.c_spoof - g.uS_D_chal := by
    rw [defecting_sep_deviation_diff, ← rat_sub_sub_eq_sub_add]
    exact rat_sub_pos_iff.mpr hpen_term_lt
  have hlt : g.uS_D_chal <
      g.alpha * g.uS_D_acc + (1 - g.alpha) * (g.uS_D_chal - g.pen_catch) -
        g.c_ip - g.c_zk - g.c_spoof := rat_sub_pos_iff.mp hpos
  exact rat_ne_of_lt (rat_lt_of_lt_of_le hlt hdev) rfl

/-- Theorem W4d (Diverse Domestic Veto Checks Restore Separating PBE — Schultz 2001):
    When `c_ip = 0`, `c_zk ≤ Delta_peace`, and diverse domestic opposition supplies enough audience
    cost `audCost λ K ρ` to satisfy `α * gain_cheat ≤ c_zk + c_spoof + (1 - α) * audCost λ K ρ`,
    the separating PBE `sepProfile` exists. -/
theorem w4_diverse_domestic_checks_restore_separation (g : CrisisGame) (lam rho : Rat) (K : Nat)
    (hw : WellPosed g) (hcip0 : g.c_ip = 0) (hczk : g.c_zk ≤ deltaPeace g)
    (hpen : g.pen_catch = audCost lam K rho)
    (haud : g.alpha * gainCheat g ≤ g.c_zk + g.c_spoof + (1 - g.alpha) * audCost lam K rho) :
    IsPBE g sepProfile ∧ IsSeparating sepProfile := by
  rw [← hpen] at haud
  exact p2_zero_ip_separating_pbe_exists g hw hcip0 hczk haud

end CrisisBargainingPBE
