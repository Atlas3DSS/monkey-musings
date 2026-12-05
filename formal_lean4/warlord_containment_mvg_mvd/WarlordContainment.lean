/-
Zero-Mathlib, zero-custom-axiom, zero-Classical.choice Lean 4.36.0 formalization of the
Game-Theoretic Rollout & Adaptive Receipt Immune Containment Model (W1-W6, MVG-MAXVG, MVD-MAXVD).
Scope: ANALYTIC_GAME_THEORETIC_ROLLOUT_MODEL_ONLY (explicitly not a sociological guarantee).
-/
namespace WarlordContainment

def chanW1 (rDefect pDet pCut S : Int) : Bool := decide (0 < rDefect ∧ pDet * pCut * S ≤ rDefect * (S * S))
def chanW2 (cVerify bAdopt : Int) : Bool := decide (bAdopt < cVerify)
def chanW3 (rDefect q pDet pCut S : Int) : Bool := decide (0 < rDefect ∧ q * pDet * pCut ≤ rDefect * (S * S))
def chanW4 (m rn rd mvg : Int) : Bool := decide (m * rd < mvg * (rd + (m - 1) * rn))
def chanW5 (u : Bool) : Bool := u

def rWarlordNum (D rDefect cVerify bAdopt q pDet pCut S m rn rd mvg : Int) (u : Bool) : Int :=
  let e1 := if chanW1 rDefect pDet pCut S then rDefect * (S * S) - pDet * pCut * S + 1 else 0
  let e2 := if chanW2 cVerify bAdopt then cVerify - bAdopt else 0
  let e3 := if chanW3 rDefect q pDet pCut S then rDefect * (S * S) - q * pDet * pCut + 1 else 0
  let e4 := if chanW4 m rn rd mvg then mvg * (rd + (m - 1) * rn) - m * rd else 0
  let e5 := if chanW5 u then 1 else 0
  (D - 1) + 2 * (e1 + e2 + e3 + e4 + e5)

def qStarMin (rDefect pDet pCut S : Int) : Int :=
  if decide (rDefect ≤ 0) then 0 else (rDefect * (S * S)) / (pDet * pCut) + 1
def tauSpreadModel (d mvd vSpread : Int) : Int := if decide (d < mvd) then 0 else vSpread * d
def tauBroadcastModel (g d maxvg maxvd mvd vSpread : Int) : Int :=
  let ts := tauSpreadModel d mvd vSpread
  if decide (maxvg < g) || decide (maxvd < d) then g + d + ts + 1 else g + d
def tauImmunizeModel (g d maxvg maxvd mvd tDet vSpread : Int) : Int :=
  tDet + tauBroadcastModel g d maxvg maxvd mvd vSpread
def pCutEffModel (d maxvd pCutBase : Int) : Int := if decide (maxvd < d) then 0 else pCutBase
def immuneContained (g d mvg maxvg mvd maxvd tDet vSpread : Int) : Bool :=
  decide (mvg ≤ g) && decide (tauImmunizeModel g d maxvg maxvd mvd tDet vSpread < tauSpreadModel d mvd vSpread)

def containedWithLimits (g d mvg maxvg mvd maxvd tDet vSpread tauSingleShot : Int) (coercion : Bool) : Bool :=
  let gEff := if coercion then 0 else g
  let tImm := tauImmunizeModel gEff d maxvg maxvd mvd tDet vSpread
  let ts := tauSpreadModel d mvd vSpread
  let tEff := if decide (tauSingleShot ≤ ts) then tauSingleShot else ts
  (!coercion) && decide (mvg ≤ gEff) && decide (tImm < tEff)

/-- **T1 (`warlord_win_iff_any_W1_to_W5`):** Complete 5-channel decomposition of `R_warlord > 1`
vs containment `R_warlord < 1`. -/
theorem warlord_win_iff_any_W1_to_W5
    (D rDefect cVerify bAdopt q pDet pCut S m rn rd mvg : Int) (u : Bool) :
    (D < rWarlordNum D rDefect cVerify bAdopt q pDet pCut S m rn rd mvg u ↔
      chanW1 rDefect pDet pCut S = true ∨ chanW2 cVerify bAdopt = true ∨
      chanW3 rDefect q pDet pCut S = true ∨ chanW4 m rn rd mvg = true ∨ chanW5 u = true) ∧
    (rWarlordNum D rDefect cVerify bAdopt q pDet pCut S m rn rd mvg u < D ↔
      chanW1 rDefect pDet pCut S = false ∧ chanW2 cVerify bAdopt = false ∧
      chanW3 rDefect q pDet pCut S = false ∧ chanW4 m rn rd mvg = false ∧ chanW5 u = false) := by
  have hch : ∀ (b : Bool) (v : Int), (b = true → 1 ≤ v) →
      let e := if b then v else 0
      0 ≤ e ∧ (b = true → 1 ≤ e) ∧ (b = false → e = 0) := fun b v hv => by
    cases b <;> simp only [ite_true, Bool.false_eq_true, ite_false]
    · exact ⟨Int.le_refl 0, (fun h => by cases h), (fun _ => trivial)⟩
    · exact ⟨by have := hv rfl; omega, (fun _ => hv rfl), (fun h => by cases h)⟩
  unfold rWarlordNum; dsimp only
  have he1 := hch (chanW1 rDefect pDet pCut S) (rDefect * (S * S) - pDet * pCut * S + 1) (fun h => by unfold chanW1 at h; have := (of_decide_eq_true h).2; omega)
  have he2 := hch (chanW2 cVerify bAdopt) (cVerify - bAdopt) (fun h => by unfold chanW2 at h; have := of_decide_eq_true h; omega)
  have he3 := hch (chanW3 rDefect q pDet pCut S) (rDefect * (S * S) - q * pDet * pCut + 1) (fun h => by unfold chanW3 at h; have := (of_decide_eq_true h).2; omega)
  have he4 := hch (chanW4 m rn rd mvg) (mvg * (rd + (m - 1) * rn) - m * rd) (fun h => by unfold chanW4 at h; have := of_decide_eq_true h; omega)
  have he5 := hch (chanW5 u) 1 (fun _ => Int.le_refl 1)
  refine ⟨⟨fun hgt => ?_, fun hor => ?_⟩, ⟨fun hlt => ?_, fun ⟨f1, f2, f3, f4, f5⟩ => ?_⟩⟩
  · cases h1 : chanW1 rDefect pDet pCut S
    · cases h2 : chanW2 cVerify bAdopt
      · cases h3 : chanW3 rDefect q pDet pCut S
        · cases h4 : chanW4 m rn rd mvg
          · cases h5 : chanW5 u
            · have := he1.2.2 h1; have := he2.2.2 h2; have := he3.2.2 h3; have := he4.2.2 h4; have := he5.2.2 h5; omega
            · exact Or.inr (Or.inr (Or.inr (Or.inr rfl)))
          · exact Or.inr (Or.inr (Or.inr (Or.inl rfl)))
        · exact Or.inr (Or.inr (Or.inl rfl))
      · exact Or.inr (Or.inl rfl)
    · exact Or.inl rfl
  · rcases hor with h | h | h | h | h
    · have := he1.2.1 h; omega
    · have := he2.2.1 h; omega
    · have := he3.2.1 h; omega
    · have := he4.2.1 h; omega
    · have := he5.2.1 h; omega
  · refine ⟨?_, ?_, ?_, ?_, ?_⟩
    · cases h : chanW1 rDefect pDet pCut S; rfl; have := he1.2.1 h; omega
    · cases h : chanW2 cVerify bAdopt; rfl; have := he2.2.1 h; omega
    · cases h : chanW3 rDefect q pDet pCut S; rfl; have := he3.2.1 h; omega
    · cases h : chanW4 m rn rd mvg; rfl; have := he4.2.1 h; omega
    · cases h : chanW5 u; rfl; have := he5.2.1 h; omega
  · have := he1.2.2 f1; have := he2.2.2 f2; have := he3.2.2 f3; have := he4.2.2 f4; have := he5.2.2 f5; omega

/-- **T2 (`verified_efficiency_collapses_q_star`):** Sharp rollout cliff `qStarMin >= 1` for
`rDefect > 0` vs zero-cliff collapse `qStarMin = 0` under verified efficiency (`W1`-`W3` off). -/
theorem verified_efficiency_collapses_q_star
    (D rDefect cVerify bAdopt pDet pCut S m rn rd mvg : Int) (u : Bool)
    (hS : 0 < S) (hDet : 0 < pDet) (hCut : 0 < pCut) :
    (0 < rDefect →
      1 ≤ qStarMin rDefect pDet pCut S ∧ chanW3 rDefect 0 pDet pCut S = true ∧
      chanW3 rDefect (qStarMin rDefect pDet pCut S - 1) pDet pCut S = true ∧
      ∀ q : Int, qStarMin rDefect pDet pCut S ≤ q → chanW3 rDefect q pDet pCut S = false) ∧
    (rDefect ≤ 0 → cVerify ≤ bAdopt →
      qStarMin rDefect pDet pCut S = 0 ∧
      (∀ q : Int, chanW1 rDefect pDet pCut S = false ∧ chanW2 cVerify bAdopt = false ∧
        chanW3 rDefect q pDet pCut S = false) ∧
      (chanW4 m rn rd mvg = false → u = false →
        rWarlordNum D rDefect cVerify bAdopt 0 pDet pCut S m rn rd mvg u < D)) := by
  have hB : 0 < pDet * pCut := Int.mul_pos hDet hCut
  have hSS : 0 < S * S := Int.mul_pos hS hS
  refine ⟨fun hr => ?_, fun hle hc => ?_⟩
  · have hA : 0 < rDefect * (S * S) := Int.mul_pos hr hSS
    have hqdef : qStarMin rDefect pDet pCut S = (rDefect * (S * S)) / (pDet * pCut) + 1 := by
      unfold qStarMin; rw [decide_eq_false (by omega)]; rfl
    cases hAeq : rDefect * (S * S) with
    | negSucc n => rw [hAeq] at hA; exact absurd (Int.lt_trans hA (Int.negSucc_lt_zero n)) (Int.lt_irrefl 0)
    | ofNat a =>
      cases hBeq : pDet * pCut with
      | negSucc n => rw [hBeq] at hB; exact absurd (Int.lt_trans hB (Int.negSucc_lt_zero n)) (Int.lt_irrefl 0)
      | ofNat b =>
        rw [hAeq, hBeq] at hqdef
        have hqval : qStarMin rDefect pDet pCut S = Int.ofNat (a / b) + 1 := hqdef
        clear hqdef
        have hdmI : Int.ofNat (b * (a / b)) + Int.ofNat (a % b) = Int.ofNat a := congrArg Int.ofNat (Nat.div_add_mod a b)
        have hbpos : 0 < b := Int.ofNat_lt.mp (show 0 < Int.ofNat b by rw [← hBeq]; exact hB)
        have hmlI : Int.ofNat (a % b) < Int.ofNat b := Int.ofNat_lt.mpr (Nat.mod_lt a hbpos)
        have hdiv0 : 0 ≤ Int.ofNat (a / b) := Int.natCast_nonneg _
        have hmod0 : 0 ≤ Int.ofNat (a % b) := Int.natCast_nonneg _
        have hcomm : Int.ofNat (a / b) * Int.ofNat b = Int.ofNat (b * (a / b)) := by rw [Nat.mul_comm]; rfl
        refine ⟨by clear hdmI hmlI hcomm hAeq hBeq; omega, ?_, ?_, fun q hq => ?_⟩
        · unfold chanW3; exact decide_eq_true ⟨hr, by rw [Int.zero_mul, Int.zero_mul, hAeq]; exact Int.natCast_nonneg a⟩
        · unfold chanW3
          rw [show qStarMin rDefect pDet pCut S - 1 = Int.ofNat (a / b) by rw [hqval]; omega, Int.mul_assoc, hBeq, hAeq, hcomm]
          exact decide_eq_true ⟨hr, by clear hqval hAeq hBeq hmlI hcomm; omega⟩
        · unfold chanW3
          have hm := Int.mul_le_mul_of_nonneg_right (by rw [hqval] at hq; exact hq : Int.ofNat (a / b) + 1 ≤ q) (show 0 ≤ Int.ofNat b from Int.natCast_nonneg b)
          rw [Int.add_mul, Int.one_mul, hcomm] at hm; rw [Int.mul_assoc, hBeq, hAeq]
          exact decide_eq_false (fun ⟨_, hle⟩ => by clear hqval hAeq hBeq hcomm hdiv0 hmod0; omega)
  · have h1 : chanW1 rDefect pDet pCut S = false := by unfold chanW1; exact decide_eq_false (fun ⟨h, _⟩ => by omega)
    have h2 : chanW2 cVerify bAdopt = false := by unfold chanW2; exact decide_eq_false (by omega)
    have h3 : ∀ q : Int, chanW3 rDefect q pDet pCut S = false := fun _ => by unfold chanW3; exact decide_eq_false (fun ⟨h, _⟩ => by omega)
    refine ⟨by unfold qStarMin; rw [decide_eq_true hle]; rfl, fun q => ⟨h1, h2, h3 q⟩, fun h4 hu => ?_⟩
    exact (warlord_win_iff_any_W1_to_W5 D rDefect cVerify bAdopt 0 pDet pCut S m rn rd mvg u).2.mpr ⟨h1, h2, h3 0, h4, hu⟩

/-- **T3 (`immune_containment_window_iff`):** All 4 surrounding failstates outside
`[mvg, maxvg] × [mvd, maxvd]` and the exact containment biconditional for novel formation `W5`. -/
theorem immune_containment_window_iff
    (g d mvg maxvg mvd maxvd tDet vSpread pCutBase : Int) (hg : 0 ≤ g) (hd : 0 ≤ d) (htDet : 0 < tDet) :
    (g < mvg → immuneContained g d mvg maxvg mvd maxvd tDet vSpread = false) ∧
    (maxvg < g → tauSpreadModel d mvd vSpread ≤ tauImmunizeModel g d maxvg maxvd mvd tDet vSpread) ∧
    (d < mvd → tauSpreadModel d mvd vSpread = 0 ∧
      tauSpreadModel d mvd vSpread ≤ tauImmunizeModel g d maxvg maxvd mvd tDet vSpread) ∧
    (maxvd < d → pCutEffModel d maxvd pCutBase = 0 ∧
      tauSpreadModel d mvd vSpread ≤ tauImmunizeModel g d maxvg maxvd mvd tDet vSpread) ∧
    (immuneContained g d mvg maxvg mvd maxvd tDet vSpread = true ↔
      mvg ≤ g ∧ g ≤ maxvg ∧ mvd ≤ d ∧ d ≤ maxvd ∧
      tauImmunizeModel g d maxvg maxvd mvd tDet vSpread < tauSpreadModel d mvd vSpread) := by
  have hmaxvg : maxvg < g → tauSpreadModel d mvd vSpread ≤ tauImmunizeModel g d maxvg maxvd mvd tDet vSpread := fun h => by
    unfold tauImmunizeModel tauBroadcastModel
    rw [show (decide (maxvg < g) || decide (maxvd < d)) = true by rw [decide_eq_true h]; rfl]; simp only [ite_true]; omega
  have hminvd : d < mvd → tauSpreadModel d mvd vSpread = 0 ∧
      tauSpreadModel d mvd vSpread ≤ tauImmunizeModel g d maxvg maxvd mvd tDet vSpread := fun h => by
    have hts : tauSpreadModel d mvd vSpread = 0 := by unfold tauSpreadModel; rw [decide_eq_true h]; rfl
    refine ⟨hts, ?_⟩; unfold tauImmunizeModel tauBroadcastModel; rw [hts]
    cases (decide (maxvg < g) || decide (maxvd < d)) <;> simp only [ite_true, Bool.false_eq_true, ite_false] <;> omega
  have hmaxvd : maxvd < d → pCutEffModel d maxvd pCutBase = 0 ∧
      tauSpreadModel d mvd vSpread ≤ tauImmunizeModel g d maxvg maxvd mvd tDet vSpread := fun h => by
    refine ⟨by unfold pCutEffModel; rw [decide_eq_true h]; rfl, ?_⟩; unfold tauImmunizeModel tauBroadcastModel
    rw [show (decide (maxvg < g) || decide (maxvd < d)) = true by rw [decide_eq_true h, Bool.or_true]]; simp only [ite_true]; omega
  refine ⟨fun h => by unfold immuneContained; rw [decide_eq_false (by omega)]; rfl,
    hmaxvg, hminvd, hmaxvd, ⟨fun h => ?_, fun ⟨h1, _, _, _, h5⟩ => ?_⟩⟩
  · unfold immuneContained at h
    cases hg1 : decide (mvg ≤ g) <;> cases ht1 : decide (tauImmunizeModel g d maxvg maxvd mvd tDet vSpread < tauSpreadModel d mvd vSpread) <;>
      simp [hg1, ht1] at h
    have hge := of_decide_eq_true hg1; have hlt := of_decide_eq_true ht1
    refine ⟨hge, if h1 : maxvg < g then by have := hmaxvg h1; omega else by omega,
      if h2 : d < mvd then by have := (hminvd h2).2; omega else by omega,
      if h3 : maxvd < d then by have := (hmaxvd h3).2; omega else by omega, hlt⟩
  · unfold immuneContained; rw [decide_eq_true h1, decide_eq_true h5]; rfl

/-- **T4 (`irreducible_catastrophe_and_coercion_limits`):** Single-shot irreversible catastrophe
and outside-protocol coercion (`W6`) both defeat adaptive receipt containment. -/
theorem irreducible_catastrophe_and_coercion_limits
    (g d mvg maxvg mvd maxvd tDet vSpread tauSingleShot : Int) (coercion : Bool) (hmvg : 0 < mvg) :
    (coercion = false → tauSingleShot ≤ tauImmunizeModel g d maxvg maxvd mvd tDet vSpread →
      containedWithLimits g d mvg maxvg mvd maxvd tDet vSpread tauSingleShot coercion = false) ∧
    (coercion = true →
      containedWithLimits g d mvg maxvg mvd maxvd tDet vSpread tauSingleShot coercion = false ∧
      (if coercion then 0 else g) < mvg) ∧
    (coercion = false → immuneContained g d mvg maxvg mvd maxvd tDet vSpread = true →
      tauImmunizeModel g d maxvg maxvd mvd tDet vSpread < tauSingleShot →
      containedWithLimits g d mvg maxvg mvd maxvd tDet vSpread tauSingleShot coercion = true) := by
  refine ⟨fun hnc hss => ?_, fun hc => ?_, fun hnc hic hgt => ?_⟩
  · subst hnc; unfold containedWithLimits; simp only [Bool.false_eq_true, ite_false, Bool.not_false, Bool.true_and]
    cases hs : decide (tauSingleShot ≤ tauSpreadModel d mvd vSpread)
    · simp only [Bool.false_eq_true, ite_false]
      have hts : tauSpreadModel d mvd vSpread < tauSingleShot := by have := of_decide_eq_false hs; omega
      rw [show decide (tauImmunizeModel g d maxvg maxvd mvd tDet vSpread < tauSpreadModel d mvd vSpread) = false from decide_eq_false (by omega), Bool.and_false]
    · simp only [ite_true]
      rw [show decide (tauImmunizeModel g d maxvg maxvd mvd tDet vSpread < tauSingleShot) = false from decide_eq_false (by omega), Bool.and_false]
  · subst hc; unfold containedWithLimits; exact ⟨rfl, hmvg⟩
  · subst hnc; unfold immuneContained at hic
    cases hg1 : decide (mvg ≤ g) <;> cases ht1 : decide (tauImmunizeModel g d maxvg maxvd mvd tDet vSpread < tauSpreadModel d mvd vSpread) <;>
      simp [hg1, ht1] at hic
    have hlt := of_decide_eq_true ht1
    unfold containedWithLimits; simp only [Bool.false_eq_true, ite_false, Bool.not_false, Bool.true_and, hg1]
    cases hs : decide (tauSingleShot ≤ tauSpreadModel d mvd vSpread) <;>
      simp only [ite_true, Bool.false_eq_true, ite_false, decide_eq_true hgt, decide_eq_true hlt]

/-- **W1 (`w_rollout_window_and_limits`):** Zero-axiom `decide` witness verifying W1-W5, `q*`,
`[5,25] × [4,20]` window + all 4 failstates + race corner, and both irreducible limits. -/
theorem w_rollout_window_and_limits :
    (10 < rWarlordNum 10 20 5 10 0 5 10 10 10 1 10 5 false) ∧ (rWarlordNum 10 (-5) 5 10 0 5 10 10 10 1 10 5 false < 10) ∧
    (qStarMin 20 5 10 10 = 41 ∧ qStarMin (-5) 5 10 10 = 0) ∧
    (immuneContained 12 10 5 25 4 20 2 4 = true ∧ immuneContained 24 5 5 25 4 20 2 4 = false) ∧
    (immuneContained 3 10 5 25 4 20 2 4 = false ∧ immuneContained 28 10 5 25 4 20 2 4 = false) ∧
    (immuneContained 12 2 5 25 4 20 2 4 = false ∧ immuneContained 12 24 5 25 4 20 2 4 = false) ∧
    (containedWithLimits 12 10 5 25 4 20 2 4 10 false = false ∧ containedWithLimits 12 10 5 25 4 20 2 4 100 true = false ∧
      containedWithLimits 12 10 5 25 4 20 2 4 100 false = true) := by decide
end WarlordContainment
