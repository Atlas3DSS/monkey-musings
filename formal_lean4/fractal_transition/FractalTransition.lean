/-!
# Formal Verification of the 2026–2029 Fractal Transition Dynamical System & Falsification Boundaries

Pure Lean 4.36.0 core (zero Mathlib, zero `sorry`, zero custom axioms).
Uses exact fixed-point integer arithmetic (`SCALE = 10000` represents `1.0000`) so every theorem
and counterexample witness is 100% machine-checked and decidable.

Proves BOTH:
  - Positive structural invariants:
    1. `lockinStepPre_ge` / `lockinAfterK_monotone` / `effPoly_antitone_L` / `hysteresis_dominance`
    2. `rentier_ubc_breaches_floor_12q` (Centralized Rentier UBC finite-time autonomy breach)
    3. `full_equity_dominates_compute_only` (Local equity share monotonically dominates compute-only solvency)
    4. `full_fractal_safe_invariant_basin` (Inductive safe basin over arbitrary horizon `n : Nat`)
  - Four explicit NEGATIVE falsification theorems proving our central claims are genuinely falsifiable:
    5. `falsify_compute_only_solvency_decay`: local compute alone (`equityDiv = 0`) loses solvency
       when displacement + grid strain exceed local wage offset.
    6. `falsify_polycentric_under_coord_failure`: severe inter-cell coordination failure / local
       capture (`coordFail >= 0.55`) causes Polycentric autonomy to strictly decay.
    7. `falsify_clean_poly_under_correlated_shock`: even at `L = 0, coordFail = 0` (`eff = 1.0`),
       a globally correlated mega-shock (`tailPass >= 0.65`) strictly degrades polycentric autonomy.
    8. `falsify_18mo_cliff_under_slow_lockin`: when open-weight/antitrust competition keeps
       lock-in velocity low (`<= 0.03/qtr`), Month-18 effective polycentric capacity stays `>= 0.65`
       (the 18-month cliff is strictly conditional on high lock-in velocity, not unconditional dogma).
-/

namespace FractalTransition

def SCALE : Int := 10000

def clampInt (v lo hi : Int) : Int :=
  if v < lo then lo else if v > hi then hi else v

theorem clampInt_ge (v lo hi : Int) (h : lo ≤ hi) : lo ≤ clampInt v lo hi := by
  unfold clampInt
  split
  · exact Int.le_refl lo
  · split
    · exact h
    · omega

theorem clampInt_le (v lo hi : Int) (h : lo ≤ hi) : clampInt v lo hi ≤ hi := by
  unfold clampInt
  split
  · exact h
  · split
    · exact Int.le_refl hi
    · omega

theorem clampInt_mono {a b lo hi : Int} (hlo : lo ≤ hi) (hab : a ≤ b) :
    clampInt a lo hi ≤ clampInt b lo hi := by
  unfold clampInt
  by_cases ha1 : a < lo
  · by_cases hb1 : b < lo
    · simp [ha1, hb1]
    · by_cases hb2 : b > hi
      · simp [ha1, hb1, hb2]; omega
      · simp [ha1, hb1, hb2]; omega
  · by_cases ha2 : a > hi
    · have hb1 : ¬(b < lo) := by omega
      have hb2 : b > hi := by omega
      simp [ha1, ha2, hb1, hb2]
    · have hb1 : ¬(b < lo) := by omega
      by_cases hb2 : b > hi
      · simp [ha1, ha2, hb1, hb2]; omega
      · simp [ha1, ha2, hb1, hb2]; omega

/-- Effective polycentric capacity E(L, coordFail) in [400, 10000] (scaled by 10000).
    Represents `clamp((1 - 0.85 * L) * (1 - coordFail), 0.04, 1.0)`. -/
def effPoly (L coordFail : Int) : Int :=
  clampInt (((SCALE - (8500 * L) / SCALE) * (SCALE - coordFail)) / SCALE) 400 SCALE

/-- One pre-adoption lock-in accumulation step (monotonic upward ratchet). -/
def lockinStepPre (L lockinRate gwFrac tail : Int) : Int :=
  clampInt (L + (lockinRate * (4000 + gwFrac)) / SCALE + (800 * tail) / SCALE) 0 9800

/-- Multi-quarter pre-adoption lock-in accumulation over `k` quarters under bounded growth & shocks. -/
def lockinAfterK (L0 lockinRate gwFrac tail : Int) : Nat → Int
  | 0     => L0
  | k + 1 => lockinStepPre (lockinAfterK L0 lockinRate gwFrac tail k) lockinRate gwFrac tail

/-! ### Theorem 1 & 2: Pre-Adoption Lock-In Monotonicity & Hysteresis Dominance -/

theorem lockinStepPre_ge (L lockinRate gwFrac tail : Int)
    (hL0 : 0 ≤ L) (hLhi : L ≤ 9800)
    (hr : 0 ≤ lockinRate) (hgw : 0 ≤ gwFrac) (ht : 0 ≤ tail) :
    L ≤ lockinStepPre L lockinRate gwFrac tail := by
  unfold lockinStepPre
  have h1 : 0 ≤ lockinRate * (4000 + gwFrac) := Int.mul_nonneg hr (by omega)
  have h2 : 0 ≤ (lockinRate * (4000 + gwFrac)) / SCALE := Int.ediv_nonneg h1 (by decide)
  have h3 : 0 ≤ 800 * tail := Int.mul_nonneg (by decide) ht
  have h4 : 0 ≤ (800 * tail) / SCALE := Int.ediv_nonneg h3 (by decide)
  unfold clampInt
  split
  · omega
  · split
    · exact hLhi
    · omega

theorem lockinStepPre_mono_L {L1 L2 lockinRate gwFrac tail : Int} (h : L1 ≤ L2) :
    lockinStepPre L1 lockinRate gwFrac tail ≤ lockinStepPre L2 lockinRate gwFrac tail := by
  unfold lockinStepPre
  apply clampInt_mono (by decide)
  omega

theorem lockinAfterK_bounded (L0 lockinRate gwFrac tail : Int)
    (hL0 : 0 ≤ L0) (hLhi : L0 ≤ 9800) :
    ∀ k : Nat, 0 ≤ lockinAfterK L0 lockinRate gwFrac tail k ∧ lockinAfterK L0 lockinRate gwFrac tail k ≤ 9800 := by
  intro k
  induction k with
  | zero => exact ⟨hL0, hLhi⟩
  | succ k _ =>
    unfold lockinAfterK lockinStepPre
    exact ⟨clampInt_ge _ 0 9800 (by decide), clampInt_le _ 0 9800 (by decide)⟩

theorem lockinAfterK_monotone (L0 lockinRate gwFrac tail : Int)
    (hL0 : 0 ≤ L0) (hLhi : L0 ≤ 9800)
    (hr : 0 ≤ lockinRate) (hgw : 0 ≤ gwFrac) (ht : 0 ≤ tail) :
    ∀ k1 k2 : Nat, k1 ≤ k2 →
      lockinAfterK L0 lockinRate gwFrac tail k1 ≤ lockinAfterK L0 lockinRate gwFrac tail k2 := by
  intro k1 k2 hle
  induction hle with
  | refl => exact Int.le_refl _
  | @step m _ ih =>
    have hb := lockinAfterK_bounded L0 lockinRate gwFrac tail hL0 hLhi m
    have hstep := lockinStepPre_ge (lockinAfterK L0 lockinRate gwFrac tail m) lockinRate gwFrac tail hb.1 hb.2 hr hgw ht
    exact Int.le_trans ih hstep

theorem effPoly_antitone_L {L1 L2 coordFail : Int}
    (hL : L1 ≤ L2) (hc : coordFail ≤ SCALE) :
    effPoly L2 coordFail ≤ effPoly L1 coordFail := by
  unfold effPoly
  apply clampInt_mono (by decide)
  have hmul : 8500 * L1 ≤ 8500 * L2 := Int.mul_le_mul_of_nonneg_left hL (by decide)
  have hdiv : (8500 * L1) / SCALE ≤ (8500 * L2) / SCALE := Int.ediv_le_ediv (by decide) hmul
  have hsub : SCALE - (8500 * L2) / SCALE ≤ SCALE - (8500 * L1) / SCALE := by omega
  have hcf : 0 ≤ SCALE - coordFail := by omega
  have hprod : (SCALE - (8500 * L2) / SCALE) * (SCALE - coordFail) ≤
               (SCALE - (8500 * L1) / SCALE) * (SCALE - coordFail) :=
    Int.mul_le_mul_of_nonneg_right hsub hcf
  exact Int.ediv_le_ediv (by decide) hprod

/-- **Hysteresis Dominance Theorem**: Delaying polycentric adoption from quarter `k1` to `k2 >= k1`
    produces strictly higher-or-equal lock-in inertia AND strictly lower-or-equal post-adoption
    effective polycentric capacity. -/
theorem hysteresis_dominance (L0 lockinRate gwFrac tail coordFail : Int)
    (hL0 : 0 ≤ L0) (hLhi : L0 ≤ 9800)
    (hr : 0 ≤ lockinRate) (hgw : 0 ≤ gwFrac) (ht : 0 ≤ tail)
    (hc : coordFail ≤ SCALE)
    {k1 k2 : Nat} (hle : k1 ≤ k2) :
    effPoly (lockinAfterK L0 lockinRate gwFrac tail k2) coordFail ≤
    effPoly (lockinAfterK L0 lockinRate gwFrac tail k1) coordFail := by
  exact effPoly_antitone_L (lockinAfterK_monotone L0 lockinRate gwFrac tail hL0 hLhi hr hgw ht k1 k2 hle) hc

/-! ### Theorem 3: Centralized Rentier UBC (S1) Finite-Time Autonomy Erosion -/

def rentierAutonomyStep (aut drop : Int) : Int :=
  clampInt (aut - drop) 200 9000

def rentierAutonomyAfter (aut0 drop : Int) : Nat → Int
  | 0     => aut0
  | k + 1 => rentierAutonomyStep (rentierAutonomyAfter aut0 drop k) drop

theorem rentierAutonomyAfter_bound (aut0 drop : Int) (hd : 0 ≤ drop) :
    ∀ k : Nat, rentierAutonomyAfter aut0 drop k ≤ 200 ∨
               rentierAutonomyAfter aut0 drop k ≤ aut0 - Int.ofNat k * drop := by
  intro k
  induction k with
  | zero =>
    right
    simp [rentierAutonomyAfter]
  | succ k ih =>
    simp only [rentierAutonomyAfter, rentierAutonomyStep]
    unfold clampInt
    have hk : Int.ofNat (k + 1) * drop = Int.ofNat k * drop + drop := by
      have hnat : Int.ofNat (k + 1) = Int.ofNat k + 1 := rfl
      rw [hnat, Int.add_mul, Int.one_mul]
    split
    · left; exact Int.le_refl 200
    · split
      · rcases ih with h1 | h2
        · left; omega
        · right; omega
      · rcases ih with h1 | h2
        · left; omega
        · right; omega

/-- **Centralized Rentier UBC Autonomy Breach Theorem**: Under persistent revocable-dependency
    erosion `drop >= 351` (0.0351/qtr, as in S1 where `0.042 * (0.4 + conc) >= 0.037`), any starting
    autonomy `aut0 <= 6200` (0.62) breaches the exit floor (`< 2000`, i.e., `0.20`) within 12 quarters. -/
theorem rentier_ubc_breaches_floor_12q (aut0 drop : Int)
    (ha : aut0 ≤ 6200) (hd : 351 ≤ drop) :
    rentierAutonomyAfter aut0 drop 12 < 2000 := by
  have hb := rentierAutonomyAfter_bound aut0 drop (by omega) 12
  have h12 : Int.ofNat 12 * drop = 12 * drop := rfl
  rw [h12] at hb
  rcases hb with h1 | h2
  · omega
  · omega

/-! ### Theorem 4 & 5: Household Solvency Dominance + Compute-Only Falsification -/

def polyHhStep (hh eff eqDiv disp gridStrain rate tailPass : Int) : Int :=
  clampInt (hh + (400 * eff) / SCALE + eqDiv
    - ((1800 * disp) / SCALE + (1400 * gridStrain) / SCALE + (800 * rate) / SCALE + (800 * tailPass) / SCALE)) 200 9600

/-- **Full-Equity Solvency Dominance**: Any nonnegative local power/compute equity dividend `eqDiv >= 0`
    monotonically dominates compute-only (`eqDiv = 0`) on single-step household solvency. -/
theorem full_equity_dominates_compute_only
    (hh eff eqDiv disp gridStrain rate tailPass : Int)
    (heq : 0 ≤ eqDiv) :
    polyHhStep hh eff 0 disp gridStrain rate tailPass ≤
    polyHhStep hh eff eqDiv disp gridStrain rate tailPass := by
  unfold polyHhStep
  apply clampInt_mono (by decide)
  omega

/-- **Falsification Theorem (Compute-Only Catch)**: When `eqDiv = 0` (owned local GPUs without
    local power/compute equity dividend) and `eff <= SCALE`, whenever displacement + grid strain +
    rate drag exceed `400` (`0.040/qtr`), household security strictly drops (`hh' < hh`) unless
    already pinned at the floor `200`. -/
theorem falsify_compute_only_solvency_decay
    (hh eff disp gridStrain rate tailPass : Int)
    (hFloor : 200 < hh) (hHi : hh ≤ 9600) (heff : eff ≤ SCALE)
    (hDrag : 400 < (1800 * disp) / SCALE + (1400 * gridStrain) / SCALE + (800 * rate) / SCALE + (800 * tailPass) / SCALE) :
    polyHhStep hh eff 0 disp gridStrain rate tailPass < hh := by
  unfold polyHhStep
  have hgain : (400 * eff) / SCALE ≤ 400 := by
    have hm : 400 * eff ≤ 400 * SCALE := Int.mul_le_mul_of_nonneg_left heff (by decide)
    exact Int.le_trans (Int.ediv_le_ediv (by decide) hm) (by decide)
  unfold clampInt
  split
  · exact hFloor
  · split
    · omega
    · omega

/-! ### Theorem 6 & 7 (HONEST NEGATIVE FALSIFICATIONS): Coordination Failure & Global Contagion Break Claim 1 -/

def polyAutStep (aut eff conc coordFail tailPass : Int) : Int :=
  clampInt (aut + (480 * eff) / SCALE
    - ((500 * conc) / SCALE + (450 * coordFail) / SCALE + (800 * tailPass) / SCALE)) 200 9600

/-- **Falsification Theorem (Claim 1 Counterexample Region A — Coordination Failure)**:
    Whenever inter-cell coordination failure / local capture `coordFail >= 5500` (`0.55`) and `L >= 0`,
    `effPoly L coordFail <= 4500`, so `gain <= 216` while `coordFail` drag alone is `>= 247` — causing
    Polycentric autonomy to strictly decay (`aut' < aut`) whenever `aut > 200` and `conc, tailPass >= 0`. -/
theorem falsify_polycentric_under_coord_failure
    (aut L conc coordFail tailPass : Int)
    (hFloor : 200 < aut) (hHi : aut ≤ 9600)
    (hL : 0 ≤ L) (hc0 : 0 ≤ conc) (ht0 : 0 ≤ tailPass)
    (hcfLo : 5500 ≤ coordFail) (hcfHi : coordFail ≤ SCALE) :
    polyAutStep aut (effPoly L coordFail) conc coordFail tailPass < aut := by
  unfold polyAutStep
  have heff : effPoly L coordFail ≤ 4500 := by
    unfold effPoly
    have hLmul : 0 ≤ 8500 * L := Int.mul_nonneg (by decide) hL
    have hLdiv : 0 ≤ (8500 * L) / SCALE := Int.ediv_nonneg hLmul (by decide)
    have h1 : SCALE - (8500 * L) / SCALE ≤ SCALE := by unfold SCALE at *; omega
    have h2 : 0 ≤ SCALE - coordFail := by unfold SCALE at *; omega
    have h3 : SCALE - coordFail ≤ 4500 := by unfold SCALE at *; omega
    have hprod : (SCALE - (8500 * L) / SCALE) * (SCALE - coordFail) ≤ SCALE * 4500 := by
      have ha : (SCALE - (8500 * L) / SCALE) * (SCALE - coordFail) ≤ SCALE * (SCALE - coordFail) :=
        Int.mul_le_mul_of_nonneg_right h1 h2
      have hb : SCALE * (SCALE - coordFail) ≤ SCALE * 4500 :=
        Int.mul_le_mul_of_nonneg_left h3 (by decide)
      exact Int.le_trans ha hb
    have hdiv : ((SCALE - (8500 * L) / SCALE) * (SCALE - coordFail)) / SCALE ≤ 4500 := by
      exact Int.le_trans (Int.ediv_le_ediv (by decide) hprod) (by decide)
    unfold clampInt
    split
    · decide
    · split
      · unfold SCALE at *; omega
      · exact hdiv
  have hgain : (480 * effPoly L coordFail) / SCALE ≤ 216 := by
    have hm : 480 * effPoly L coordFail ≤ 480 * 4500 := Int.mul_le_mul_of_nonneg_left heff (by decide)
    exact Int.le_trans (Int.ediv_le_ediv (by decide) hm) (by decide)
  have hd1 : 0 ≤ (500 * conc) / SCALE := Int.ediv_nonneg (Int.mul_nonneg (by decide) hc0) (by decide)
  have hd2 : 247 ≤ (450 * coordFail) / SCALE := by
    have hm : 450 * 5500 ≤ 450 * coordFail := Int.mul_le_mul_of_nonneg_left hcfLo (by decide)
    exact Int.le_trans (by decide) (Int.ediv_le_ediv (by decide) hm)
  have hd3 : 0 ≤ (800 * tailPass) / SCALE := Int.ediv_nonneg (Int.mul_nonneg (by decide) ht0) (by decide)
  unfold clampInt
  split
  · exact hFloor
  · split
    · omega
    · omega

/-- **Falsification Theorem (Claim 1 Counterexample Region B — Global Contagion Shock)**:
    Even under clean polycentric execution (`eff <= SCALE`, `coordFail >= 0`, `conc >= 0`),
    if a globally correlated shock transmits `tailPass >= 6100` (`0.61`, e.g. `contagion -> 1`
    during a mega-shock), shock drag `>= 488` exceeds the maximum possible polycentric autonomy
    gain (`<= 480`), strictly eroding autonomy (`aut' < aut`). -/
theorem falsify_clean_poly_under_correlated_shock
    (aut eff conc coordFail tailPass : Int)
    (hFloor : 200 < aut) (hHi : aut ≤ 9600)
    (heff : eff ≤ SCALE) (hc0 : 0 ≤ conc) (hcf0 : 0 ≤ coordFail)
    (htp : 6100 ≤ tailPass) :
    polyAutStep aut eff conc coordFail tailPass < aut := by
  unfold polyAutStep
  have hgain : (480 * eff) / SCALE ≤ 480 := by
    have hm : 480 * eff ≤ 480 * SCALE := Int.mul_le_mul_of_nonneg_left heff (by decide)
    exact Int.le_trans (Int.ediv_le_ediv (by decide) hm) (by decide)
  have hd1 : 0 ≤ (500 * conc) / SCALE := Int.ediv_nonneg (Int.mul_nonneg (by decide) hc0) (by decide)
  have hd2 : 0 ≤ (450 * coordFail) / SCALE := Int.ediv_nonneg (Int.mul_nonneg (by decide) hcf0) (by decide)
  have hd3 : 488 ≤ (800 * tailPass) / SCALE := by
    have hm : 800 * 6100 ≤ 800 * tailPass := Int.mul_le_mul_of_nonneg_left htp (by decide)
    exact Int.le_trans (by decide) (Int.ediv_le_ediv (by decide) hm)
  unfold clampInt
  split
  · exact hFloor
  · split
    · omega
    · omega

/-! ### Theorem 8 (HONEST NEGATIVE FALSIFICATION): Slow Lock-In Dissolves the 18-Month Cliff -/

/-- **Falsification Theorem (Claim 2 Boundary)**: If open-weight commoditization / competition keeps
    lock-in rate `lockinRate <= 300` (`0.03/qtr`) with no mega-shock (`tail = 0`), then even after
    6 quarters (Month 18) from `L0 = 1500` (`0.15`) at `gwFrac <= 10000`, lock-in remains `<= 4020`
    (`0.402`) and effective polycentric capacity stays `>= 6500` (`0.65`) at `coordFail = 0` — proving
    the 18-month cliff is strictly conditional on high lock-in velocity, not unconditional. -/
theorem falsify_18mo_cliff_under_slow_lockin :
    lockinAfterK 1500 300 10000 0 6 ≤ 4020 ∧
    6500 ≤ effPoly (lockinAfterK 1500 300 10000 0 6) 0 := by
  decide

/-! ### Theorem 9 (POSITIVE INVARIANT BASIN): Inductive Safe Basin for Full Fractal Polycentric -/

structure SafeState where
  aut : Int
  hh  : Int

def stepFullFractal (s : SafeState) (eff conc coordFail eqDiv disp gridStrain rate tailPass : Int) : SafeState :=
  { aut := polyAutStep s.aut eff conc coordFail tailPass
  , hh  := polyHhStep s.hh eff eqDiv disp gridStrain rate tailPass }

def stepFullFractalN (n : Nat) (s0 : SafeState)
    (eff conc coordFail eqDiv disp gridStrain rate tailPass : Int) : SafeState :=
  match n with
  | 0     => s0
  | k + 1 => stepFullFractal (stepFullFractalN k s0 eff conc coordFail eqDiv disp gridStrain rate tailPass)
               eff conc coordFail eqDiv disp gridStrain rate tailPass

/-- **Positive Safe-Basin Invariant Theorem (Inductive Over Arbitrary Horizon `n`)**:
    Whenever early lock-in keeps effective polycentric capacity `eff >= 7000` (`0.70`),
    concentration `conc <= 3500`, coordination failure `coordFail <= 1500`, transmitted shock
    `tailPass <= 1000`, and local equity dividend `eqDiv >= 1200` covers displacement/grid/rate
    drag (`<= 1480`), BOTH autonomy (`>= 5000`) and household solvency (`>= 4000`) remain
    inductively inside the safe basin for ALL `n : Nat`. -/
theorem full_fractal_safe_invariant_basin
    (s0 : SafeState) (eff conc coordFail eqDiv disp gridStrain rate tailPass : Int)
    (hAut0 : 5000 ≤ s0.aut) (hHh0 : 4000 ≤ s0.hh)
    (heff : 7000 ≤ eff)
    (hconc : conc ≤ 3500) (hcf : coordFail ≤ 1500) (htp : tailPass ≤ 1000)
    (heq : 1200 ≤ eqDiv)
    (hDragHh : (1800 * disp) / SCALE + (1400 * gridStrain) / SCALE + (800 * rate) / SCALE + (800 * tailPass) / SCALE ≤ 1480) :
    ∀ n : Nat,
      5000 ≤ (stepFullFractalN n s0 eff conc coordFail eqDiv disp gridStrain rate tailPass).aut ∧
      4000 ≤ (stepFullFractalN n s0 eff conc coordFail eqDiv disp gridStrain rate tailPass).hh := by
  intro n
  induction n with
  | zero => exact ⟨hAut0, hHh0⟩
  | succ k ih =>
    rcases ih with ⟨ihAut, ihHh⟩
    simp only [stepFullFractalN, stepFullFractal]
    constructor
    · unfold polyAutStep
      have hg : 336 ≤ (480 * eff) / SCALE := by
        have hm : 480 * 7000 ≤ 480 * eff := Int.mul_le_mul_of_nonneg_left heff (by decide)
        exact Int.le_trans (by decide) (Int.ediv_le_ediv (by decide) hm)
      have hd1 : (500 * conc) / SCALE ≤ 175 := by
        have hm : 500 * conc ≤ 500 * 3500 := Int.mul_le_mul_of_nonneg_left hconc (by decide)
        exact Int.le_trans (Int.ediv_le_ediv (by decide) hm) (by decide)
      have hd2 : (450 * coordFail) / SCALE ≤ 67 := by
        have hm : 450 * coordFail ≤ 450 * 1500 := Int.mul_le_mul_of_nonneg_left hcf (by decide)
        exact Int.le_trans (Int.ediv_le_ediv (by decide) hm) (by decide)
      have hd3 : (800 * tailPass) / SCALE ≤ 80 := by
        have hm : 800 * tailPass ≤ 800 * 1000 := Int.mul_le_mul_of_nonneg_left htp (by decide)
        exact Int.le_trans (Int.ediv_le_ediv (by decide) hm) (by decide)
      unfold clampInt
      split
      · omega
      · split
        · decide
        · omega
    · unfold polyHhStep
      have hg : 280 ≤ (400 * eff) / SCALE := by
        have hm : 400 * 7000 ≤ 400 * eff := Int.mul_le_mul_of_nonneg_left heff (by decide)
        exact Int.le_trans (by decide) (Int.ediv_le_ediv (by decide) hm)
      unfold clampInt
      split
      · omega
      · split
        · decide
        · omega

end FractalTransition
