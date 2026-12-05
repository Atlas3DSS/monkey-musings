/-
Concise zero-Mathlib, zero-custom-axiom, zero-Classical.choice Lean 4.36.0 formalization
of the Human-AI Three-Zone Decision Partition, Sycophancy Collapse, and Finite Battery Cap.
Cleared-denominator exact Int arithmetic over common positive rational scale S > 0.
-/

namespace HumanAiThreeZone1251

abbrev imin (a b : Int) : Int := if a ≤ b then a else b
abbrev imax (a b : Int) : Int := if a ≤ b then b else a

/-- Scaled expected total losses (multiplied by common positive probability scale `S > 0`). -/
def lossHD (S cH alphaH D L pH : Int) : Int := S * cH + alphaH * D + pH * L
def lossMO (S cA alphaA D L R W pIn pA : Int) : Int := S * cA + alphaA * D + (S - pIn) * (R + W) + pA * L
def lossCP (S cA cH sA alphaA alphaH D L pHA : Int) : Int := S * cA + alphaA * D + sA * cH + alphaH * D + pHA * L

/-- **T1 (`cost_of_human_direct_iff`):** Exact iff condition for screened Co-Proofreading (`A -> H`)
beating or losing to Stage-0 Human-Direct. -/
theorem cost_of_human_direct_iff (S cA cH sA alphaA alphaH D L pH pHA : Int) :
    (lossCP S cA cH sA alphaA alphaH D L pHA < lossHD S cH alphaH D L pH ↔
      S * cA + alphaA * D < (S - sA) * cH + (pH - pHA) * L) ∧
    (lossHD S cH alphaH D L pH < lossCP S cA cH sA alphaA alphaH D L pHA ↔
      (S - sA) * cH + (pH - pHA) * L < S * cA + alphaA * D) := by
  unfold lossCP lossHD
  have h1 : (S - sA) * cH = S * cH - sA * cH := Int.sub_mul S sA cH
  have h2 : (pH - pHA) * L = pH * L - pHA * L := Int.sub_mul pH pHA L
  exact ⟨⟨fun h => by omega, fun h => by omega⟩, ⟨fun h => by omega, fun h => by omega⟩⟩

/-- **T2 (`cost_of_no_human_iff`):** Exact iff condition for Machine-Only strictly losing to
or strictly beating Co-Proofreading, including the zero-factual-error (`pA = pHA = 0`) specialization. -/
theorem cost_of_no_human_iff (S cA cH sA alphaA alphaH D L R W pIn pA pHA : Int) :
    (lossCP S cA cH sA alphaA alphaH D L pHA < lossMO S cA alphaA D L R W pIn pA ↔
      sA * cH + alphaH * D < (S - pIn) * (R + W) + (pA - pHA) * L) ∧
    (lossMO S cA alphaA D L R W pIn pA < lossCP S cA cH sA alphaA alphaH D L pHA ↔
      (S - pIn) * (R + W) + (pA - pHA) * L < sA * cH + alphaH * D) ∧
    (pA = 0 → pHA = 0 →
      (lossCP S cA cH sA alphaA alphaH D L pHA < lossMO S cA alphaA D L R W pIn pA ↔
        sA * cH + alphaH * D < (S - pIn) * (R + W))) := by
  unfold lossCP lossMO
  have h1 : (pA - pHA) * L = pA * L - pHA * L := Int.sub_mul pA pHA L
  refine ⟨⟨fun h => by omega, fun h => by omega⟩, ⟨fun h => by omega, fun h => by omega⟩, ?_⟩
  intro hA hHA
  subst hA; subst hHA
  simp only [Int.zero_mul, Int.add_zero]
  exact ⟨fun h => by omega, fun h => by omega⟩

/-- **T3 (`mutual_error_cutting_and_sycophancy_collapse`):** Under joint covariance `pHA = pH*pA + kHA`
(scaled by `S^2`), proves Frechet-Hoeffding bounds, exact iff strict mutual error cutting, exact margins,
and co-monotonic sycophancy collapse (at least one margin = 0; both = 0 when `pH = pA`). -/
theorem mutual_error_cutting_and_sycophancy_collapse (S pH pA kHA : Int) :
    let pHA := pH * pA + kHA
    let kCut := imin (pH * (S - pA)) (pA * (S - pH))
    let kMax := S * imin pH pA - pH * pA
    ((imax 0 (S * (pH + pA - S)) ≤ pHA ∧ pHA ≤ S * imin pH pA) ↔
      (imax 0 (S * (pH + pA - S)) - pH * pA ≤ kHA ∧ kHA ≤ kMax)) ∧
    (((pHA < S * pH ∧ pHA < S * pA) ↔ kHA < kCut) ∧
      S * pH - pHA = pH * (S - pA) - kHA ∧ S * pA - pHA = pA * (S - pH) - kHA) ∧
    (kHA = kMax →
      pHA = S * imin pH pA ∧ (S * pH - pHA = 0 ∨ S * pA - pHA = 0) ∧
      (pH = pA → S * pH - pHA = 0 ∧ S * pA - pHA = 0)) := by
  intro pHA kCut kMax
  have eH : pH * (S - pA) = S * pH - pH * pA := by rw [Int.mul_sub, Int.mul_comm pH S]
  have eA : pA * (S - pH) = S * pA - pH * pA := by rw [Int.mul_sub, Int.mul_comm pA S, Int.mul_comm pA pH]
  refine ⟨⟨fun h => ⟨by omega, by omega⟩, fun h => ⟨by omega, by omega⟩⟩, ⟨?_, by omega, by omega⟩, ?_⟩
  · constructor
    · intro ⟨h1, h2⟩
      unfold kCut imin
      if hle : pH * (S - pA) ≤ pA * (S - pH) then simp only [hle, ite_true]; omega
      else simp only [hle, ite_false]; omega
    · intro hlt
      unfold kCut imin at hlt
      if hle : pH * (S - pA) ≤ pA * (S - pH) then
        simp only [hle, ite_true] at hlt; exact ⟨by omega, by omega⟩
      else
        simp only [hle, ite_false] at hlt; exact ⟨by omega, by omega⟩
  · intro hEq
    refine ⟨by omega, ?_, ?_⟩
    · dsimp only [pHA, kMax, imin] at hEq ⊢
      if hle : pH ≤ pA then simp only [hle, ite_true] at hEq; exact Or.inl (by omega)
      else simp only [hle, ite_false] at hEq; exact Or.inr (by omega)
    · intro hpeq; subst hpeq
      dsimp only [pHA, kMax, imin] at hEq ⊢
      simp only [Int.le_refl, ite_true] at hEq
      exact ⟨by omega, by omega⟩

/-- **T4 (`three_zone_partition_and_energy_cap`):** Exact exhaustive partition and pairwise disjoint
strict-winner zones with exact tie-line boundary iff, plus finite human battery bound and exact `S / sA`
throughput capacity multiplier under screening `0 < sA < S`. -/
theorem three_zone_partition_and_energy_cap (lHD lMO lCP S sA eMax eH : Int)
    (hS : 0 < S) (hsA0 : 0 < sA) (hsALt : sA < S) (hE : 0 < eMax) (heH : 0 < eH) :
    ((lHD ≤ lMO ∧ lHD ≤ lCP) ∨ (lMO ≤ lHD ∧ lMO ≤ lCP) ∨ (lCP ≤ lHD ∧ lCP ≤ lMO)) ∧
    (¬((lHD < lMO ∧ lHD < lCP) ∧ (lMO < lHD ∧ lMO < lCP)) ∧
     ¬((lHD < lMO ∧ lHD < lCP) ∧ (lCP < lHD ∧ lCP < lMO)) ∧
     ¬((lMO < lHD ∧ lMO < lCP) ∧ (lCP < lHD ∧ lCP < lMO))) ∧
    (¬((lHD < lMO ∧ lHD < lCP) ∨ (lMO < lHD ∧ lMO < lCP) ∨ (lCP < lHD ∧ lCP < lMO)) ↔
      ((lHD = lMO ∧ lHD ≤ lCP) ∨ (lHD = lCP ∧ lHD ≤ lMO) ∨ (lMO = lCP ∧ lMO ≤ lHD))) ∧
    ((0 < sA * eH) ∧
     (∀ N : Int, 0 < N → N * (sA * eH) < N * (S * eH)) ∧
     (∀ N : Int, 0 ≤ N → N * eH ≤ eMax → N * (sA * eH) ≤ S * eMax) ∧
     (S * eMax) * eH * sA = (sA * eH) * eMax * S ∧
     eMax * (sA * eH) < (S * eMax) * eH) := by
  have hpart : (lHD ≤ lMO ∧ lHD ≤ lCP) ∨ (lMO ≤ lHD ∧ lMO ≤ lCP) ∨ (lCP ≤ lHD ∧ lCP ≤ lMO) := by
    if h1 : lHD ≤ lMO then
      if h2 : lHD ≤ lCP then exact Or.inl ⟨h1, h2⟩
      else exact Or.inr (Or.inr ⟨by omega, by omega⟩)
    else
      if h3 : lMO ≤ lCP then exact Or.inr (Or.inl ⟨by omega, h3⟩)
      else exact Or.inr (Or.inr ⟨by omega, by omega⟩)
  have hdisj : ¬((lHD < lMO ∧ lHD < lCP) ∧ (lMO < lHD ∧ lMO < lCP)) ∧
      ¬((lHD < lMO ∧ lHD < lCP) ∧ (lCP < lHD ∧ lCP < lMO)) ∧
      ¬((lMO < lHD ∧ lMO < lCP) ∧ (lCP < lHD ∧ lCP < lMO)) :=
    ⟨fun h => by omega, fun h => by omega, fun h => by omega⟩
  have htie : ¬((lHD < lMO ∧ lHD < lCP) ∨ (lMO < lHD ∧ lMO < lCP) ∨ (lCP < lHD ∧ lCP < lMO)) ↔
      ((lHD = lMO ∧ lHD ≤ lCP) ∨ (lHD = lCP ∧ lHD ≤ lMO) ∨ (lMO = lCP ∧ lMO ≤ lHD)) := by
    constructor
    · intro hno
      cases hpart with
      | inl hHD =>
        if h1 : lHD = lMO then exact Or.inl ⟨h1, hHD.2⟩
        else if h2 : lHD = lCP then exact Or.inr (Or.inl ⟨h2, hHD.1⟩)
        else exact False.elim (hno (Or.inl ⟨by omega, by omega⟩))
      | inr hrest =>
        cases hrest with
        | inl hMO =>
          if h1 : lHD = lMO then exact Or.inl ⟨h1, by omega⟩
          else if h2 : lMO = lCP then exact Or.inr (Or.inr ⟨h2, hMO.1⟩)
          else exact False.elim (hno (Or.inr (Or.inl ⟨by omega, by omega⟩)))
        | inr hCP =>
          if h1 : lHD = lCP then exact Or.inr (Or.inl ⟨h1, by omega⟩)
          else if h2 : lMO = lCP then exact Or.inr (Or.inr ⟨h2, by omega⟩)
          else exact False.elim (hno (Or.inr (Or.inr ⟨by omega, by omega⟩)))
    · intro htie_side hstr
      cases htie_side with
      | inl h => cases hstr with | inl s => omega | inr s => cases s with | inl s => omega | inr s => omega
      | inr h => cases h with
        | inl h => cases hstr with | inl s => omega | inr s => cases s with | inl s => omega | inr s => omega
        | inr h => cases hstr with | inl s => omega | inr s => cases s with | inl s => omega | inr s => omega
  have hburn : ∀ N : Int, 0 < N → N * (sA * eH) < N * (S * eH) := by
    intro N hN
    have hpos : 0 < N * ((S - sA) * eH) := Int.mul_pos hN (Int.mul_pos (by omega) heH)
    have hexp : N * ((S - sA) * eH) = N * (S * eH) - N * (sA * eH) := by
      rw [Int.sub_mul, Int.mul_sub]
    omega
  have hfeas : ∀ N : Int, 0 ≤ N → N * eH ≤ eMax → N * (sA * eH) ≤ S * eMax := by
    intro N hN hle
    have h1 : 0 ≤ (eMax - N * eH) * S := Int.mul_nonneg (by omega) (by omega)
    have e1 : (eMax - N * eH) * S = S * eMax - N * (S * eH) := by
      rw [Int.sub_mul, Int.mul_comm eMax S]
      have hmul : N * eH * S = N * (S * eH) := by ac_rfl
      rw [hmul]
    have h2 : 0 ≤ N * ((S - sA) * eH) := Int.mul_nonneg hN (Int.mul_nonneg (by omega) (by omega))
    have e2 : N * ((S - sA) * eH) = N * (S * eH) - N * (sA * eH) := by rw [Int.sub_mul, Int.mul_sub]
    omega
  have hcap : eMax * (sA * eH) < (S * eMax) * eH := by
    have hpos : 0 < eMax * ((S - sA) * eH) := Int.mul_pos hE (Int.mul_pos (by omega) heH)
    have hexp : eMax * ((S - sA) * eH) = (S * eMax) * eH - eMax * (sA * eH) := by
      rw [Int.sub_mul, Int.mul_sub]
      have hmul : eMax * (S * eH) = (S * eMax) * eH := by ac_rfl
      rw [hmul]
    omega
  exact ⟨hpart, hdisj, htie, Int.mul_pos hsA0 heH, hburn, hfeas, by ac_rfl, hcap⟩

/-- **W1 (`w_both_sides_three_zone_and_battery`):** Compact constructive witness (0 axioms via `decide`)
proving BOTH sides of T1 and T2 (incl. `pA = 0` losing without H and high `pIn` Machine-Only win),
T3 mutual cutting vs symmetric/asymmetric sycophancy collapse, all 3 strict zones, and 5x battery cap. -/
theorem w_both_sides_three_zone_and_battery :
    -- T1 both sides (S=100, C_H=20, D=20, L=100, alpha_H=5, p_H=20)
    lossCP 100 1 20 20 5 5 20 100 4 < lossHD 100 20 5 20 100 20 ∧
    lossHD 100 20 5 20 100 20 < lossCP 100 15 20 90 20 5 20 100 19 ∧
    -- T2 both sides: p_A = 0 still loses at p_in = 80; Machine-Only wins at p_in = 98, p_A = 2, p_HA = 1
    lossCP 100 1 20 20 5 5 20 100 0 < lossMO 100 1 5 20 100 40 60 80 0 ∧
    lossMO 100 1 5 20 100 40 60 98 2 < lossCP 100 1 20 20 5 5 20 100 1 ∧
    -- T3 mutual error cutting (K=0) vs symmetric (pH=pA=20, K=1600) & asymmetric (pH=20, pA=30, K=1400) collapse
    (20 * 20 + 0 < 100 * 20 ∧ 20 * 20 + 0 < 100 * 20) ∧
    (100 * 20 - (20 * 20 + 1600) = 0 ∧ 100 * 20 - (20 * 20 + 1600) = 0) ∧
    (100 * 20 - (20 * 30 + 1400) = 0 ∧ 100 * 30 - (20 * 30 + 1400) = 1000) ∧
    -- T4 all three strict-winner zones + 5x battery multiplier (E_max=100, e_H=5, s_A=20/100: N_HD=20 vs N_CP=100)
    (lossCP 100 1 20 20 5 5 20 100 4 < lossHD 100 20 5 20 100 20 ∧
     lossCP 100 1 20 20 5 5 20 100 4 < lossMO 100 1 5 20 100 40 60 80 20) ∧
    (lossMO 100 1 5 20 100 40 60 98 2 < lossCP 100 1 20 20 5 5 20 100 1 ∧
     lossMO 100 1 5 20 100 40 60 98 2 < lossHD 100 20 5 20 100 20) ∧
    (lossHD 100 20 5 20 100 20 < lossCP 100 15 20 90 20 5 20 100 19 ∧
     lossHD 100 20 5 20 100 20 < lossMO 100 15 20 20 100 40 60 80 20) ∧
    (20 * 5 ≤ 100 ∧ 100 < 100 * 5 ∧ 100 * (20 * 5) ≤ 100 * 100) := by
  decide

end HumanAiThreeZone1251
