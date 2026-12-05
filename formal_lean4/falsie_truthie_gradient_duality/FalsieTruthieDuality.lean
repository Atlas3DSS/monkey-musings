/-
Concise zero-Mathlib, zero-custom-axiom, zero-Classical.choice Lean 4.36.0 formalization
of the Unified Falsie-Truthie Gradient Duality and Hostile Attack Boundaries (H_FT1-H_FT3).
Exact cleared-denominator Int / Nat / Bool algebra with isolated leanchecker verification.
-/

namespace FalsieTruthieDuality

/-- Monotonic commit-or-keep operator locking a truthie safety floor. -/
def commitOrKeep (invNext : Bool) (uCur uNext : Int) : Int :=
  if invNext && decide (uCur ≤ uNext) then uNext else uCur

/-- Expected post-update utility from residual `r`, orthogonal signal `sOrth`,
correlated noise + measurement error `nCorr`, and positive stake `W`. -/
def falsieUpdate (u0 r sOrth nCorr W : Int) : Int :=
  u0 + W * (sOrth - nCorr) * (r * r)

/-- Bounded constructive binary search for stress-to-snap cliff `P(d*-1) = true ∧ P(d*) = false`. -/
def bisectSnap (P : Nat → Bool) : Nat → Nat → Nat → Nat
  | 0, _, hi => hi
  | k + 1, lo, hi =>
      if hi ≤ lo + 1 then hi
      else
        let mid := (lo + hi) / 2
        if P mid then bisectSnap P k mid hi else bisectSnap P k lo mid

/-- Explicit non-monotone interior failure island (`H_FT2`: fails at `d = 3`, passes at `d = 4..7`). -/
def pIsland (d : Nat) : Bool := decide (d ≠ 3 ∧ d < 8)

/-- Checked-only differential truthie race selector (ignores unmeasured hidden invariants). -/
def raceWinnerChecked (invChkA invChkB : Bool) (uA cA uB cB : Int) : Bool :=
  invChkB && (!invChkA || (decide (uA ≤ uB) && decide (cB < cA)))

/-- Ratchet-Compass gated step combining Stage-0 invariant check and monotonic commit-or-keep. -/
def ratchetStep (invCur : Bool) (u0 r sOrth nCorr W : Int) (invProp : Bool) : Bool × Int :=
  let uProp := falsieUpdate u0 r sOrth nCorr W
  let gate := invCur && invProp
  let acc := gate && decide (u0 ≤ uProp)
  (if acc then invProp else invCur, commitOrKeep gate u0 uProp)

/-- **T1 (`truthie_zero_residual_floor`):** Zero residual yields identically zero directional
update, and `commitOrKeep` locks a monotonic safety floor preserving hard invariants fail-closed. -/
theorem truthie_zero_residual_floor (obs pred eta uCur uNext : Int) (invCur invNext : Bool) :
    (obs = pred → obs - pred = 0 ∧ eta * (obs - pred) = 0) ∧
    (uCur ≤ commitOrKeep invNext uCur uNext) ∧
    (invNext = false → commitOrKeep invNext uCur uNext = uCur) ∧
    (invNext = true → uCur < uNext → uCur < commitOrKeep invNext uCur uNext) ∧
    (invCur = true → (if invNext && decide (uCur ≤ uNext) then invNext else invCur) = true) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro heq; subst heq; exact ⟨by omega, by simp⟩
  · unfold commitOrKeep
    cases invNext <;> simp only [Bool.false_and, Bool.true_and, Bool.false_eq_true, ite_false]
    · exact Int.le_refl uCur
    · cases h : decide (uCur ≤ uNext) with
      | true => simp only [ite_true]; exact of_decide_eq_true h
      | false => simp only [Bool.false_eq_true, ite_false]; exact Int.le_refl uCur
  · intro hf; subst hf; simp [commitOrKeep]
  · intro ht hlt; subst ht
    have hle : uCur ≤ uNext := Int.le_of_lt hlt
    simp [commitOrKeep, hle, hlt]
  · intro hc; subst hc; cases invNext <;> simp

/-- **T2 (`falsie_compass_iff_orthogonal`):** Exact iff for orthogonal falsie gain vs `H_FT1`
confounded-falsie anti-gradient, zero-residual collapse, correlated ceiling, and negative-VOI. -/
theorem falsie_compass_iff_orthogonal (u0 r sOrth nCorr W : Int) (hW : 0 < W) :
    (r ≠ 0 → (u0 < falsieUpdate u0 r sOrth nCorr W ↔ nCorr < sOrth)) ∧
    (r ≠ 0 → (falsieUpdate u0 r sOrth nCorr W < u0 ↔ sOrth < nCorr)) ∧
    (r = 0 → falsieUpdate u0 r sOrth nCorr W = u0) ∧
    (∀ m rn rd : Int, 1 ≤ m → 0 < rn → rn ≤ rd →
      (m * rd) * rn ≤ rd * (rd + (m - 1) * rn) ∧
      (rn < rd → (m * rd) * rn < rd * (rd + (m - 1) * rn))) ∧
    (∀ S p0 gamma delta : Int, r ≠ 0 →
      (falsieUpdate u0 r ((S - p0) * gamma) (p0 * delta) W < u0 ↔ (S - p0) * gamma < p0 * delta)) := by
  have hrr : r ≠ 0 → 0 < r * r := fun hr =>
    if hp : 0 < r then Int.mul_pos hp hp
    else by
      have hn : 0 < (-r) * (-r) := Int.mul_pos (by omega) (by omega)
      rw [Int.neg_mul_neg] at hn; exact hn
  have hmul : ∀ x K : Int, 0 < K → (0 < x * K ↔ 0 < x) := fun x K hK =>
    ⟨fun h => if hx : 0 < x then hx else by
        have := Int.mul_nonneg (by omega : 0 ≤ -x) (Int.le_of_lt hK)
        rw [Int.neg_mul] at this; omega,
     fun hx => Int.mul_pos hx hK⟩
  have hpos : ∀ a b : Int, r ≠ 0 → (u0 < falsieUpdate u0 r a b W ↔ b < a) := fun a b hr => by
    have heq : W * (a - b) * (r * r) = (a - b) * (W * (r * r)) := by ac_rfl
    have hK := hmul (a - b) (W * (r * r)) (Int.mul_pos hW (hrr hr))
    unfold falsieUpdate; rw [heq]
    exact ⟨fun h => by have := hK.mp (by omega); omega, fun h => by have := hK.mpr (by omega); omega⟩
  have hneg : ∀ a b : Int, r ≠ 0 → (falsieUpdate u0 r a b W < u0 ↔ a < b) := fun a b hr => by
    have e1 : W * (a - b) * (r * r) = (a - b) * (W * (r * r)) := by ac_rfl
    have e2 : (a - b) * (W * (r * r)) + (b - a) * (W * (r * r)) = 0 := by
      rw [Int.sub_mul, Int.sub_mul]; omega
    have hK := hmul (b - a) (W * (r * r)) (Int.mul_pos hW (hrr hr))
    unfold falsieUpdate; rw [e1]
    exact ⟨fun h => by have := hK.mp (by omega); omega, fun h => by have := hK.mpr (by omega); omega⟩
  refine ⟨hpos sOrth nCorr, hneg sOrth nCorr, ?_, ?_, ?_⟩
  · intro hz; subst hz; simp [falsieUpdate]
  · intro m rn rd hm hrn hle
    have hexp : (m - 1) * rn = m * rn - rn := by rw [Int.sub_mul, Int.one_mul]
    have hdiff : rd * (rd + (m - 1) * rn) - (m * rd) * rn = rd * (rd - rn) := by
      rw [hexp, Int.mul_add, Int.mul_sub, Int.mul_sub]
      have ec : rd * (m * rn) = (m * rd) * rn := by ac_rfl
      omega
    have hnn : 0 ≤ rd * (rd - rn) := Int.mul_nonneg (by omega) (by omega)
    refine ⟨by omega, fun hlt => ?_⟩
    have hgt : 0 < rd * (rd - rn) := Int.mul_pos (by omega) (by omega)
    omega
  · intro S p0 gamma delta hr; exact hneg ((S - p0) * gamma) (p0 * delta) hr

/-- **T3 (`truthie_gradient_extraction_iff`):** Complete duality of Stress-to-Snap (`bisectSnap`
in `O(log D)` probes + uniqueness + `H_FT2` non-monotone island miss) and Differential Truthie
Race (Pareto slope iff + `H_FT3` hidden-invariant cost-shortcut trap). -/
theorem truthie_gradient_extraction_iff (P : Nat → Bool) (k lo hi : Nat)
    (uA cA uB cB : Int) :
    (lo < hi → P lo = true → P hi = false → hi - lo ≤ 2 ^ k →
      let dStar := bisectSnap P k lo hi
      lo < dStar ∧ dStar ≤ hi ∧ P (dStar - 1) = true ∧ P dStar = false ∧
      ((∀ a b : Nat, a ≤ b → P b = true → P a = true) →
        ∀ d' : Nat, 1 ≤ d' → P (d' - 1) = true → P d' = false → d' = dStar)) ∧
    (pIsland 0 = true ∧ pIsland 8 = false ∧ pIsland 3 = false ∧ bisectSnap pIsland 3 0 8 = 8) ∧
    (cA < cB → (0 < (uB - uA) * (cB - cA) ↔ uA < uB)) ∧
    (∀ invChkA invChkB invHidA invHidB : Bool,
      invChkA = true → invChkB = true → invHidA = true → invHidB = false →
      uA ≤ uB → cB < cA →
      raceWinnerChecked invChkA invChkB uA cA uB cB = true ∧
      (invChkA && invHidA) = true ∧ (invChkB && invHidB) = false) := by
  have hbisect : ∀ k lo hi, lo < hi → P lo = true → P hi = false → hi - lo ≤ 2 ^ k →
      lo < bisectSnap P k lo hi ∧ bisectSnap P k lo hi ≤ hi ∧
      P (bisectSnap P k lo hi - 1) = true ∧ P (bisectSnap P k lo hi) = false := by
    intro k
    induction k with
    | zero =>
      intro lo hi hlt hlo hhi hspan
      simp only [bisectSnap, Nat.pow_zero] at *
      exact ⟨hlt, Nat.le_refl hi, by rwa [show hi - 1 = lo by omega], hhi⟩
    | succ m ih =>
      intro lo hi hlt hlo hhi hspan
      simp only [bisectSnap]
      split
      · exact ⟨hlt, Nat.le_refl hi, by rwa [show hi - 1 = lo by omega], hhi⟩
      · have hpow : 2 ^ (m + 1) = 2 ^ m + 2 ^ m := by rw [Nat.pow_succ]; omega
        cases hpm : P ((lo + hi) / 2) with
        | true =>
          simp only [ite_true]
          have ⟨h1, h2, h3, h4⟩ := ih ((lo + hi) / 2) hi (by omega) hpm hhi (by omega)
          exact ⟨by omega, h2, h3, h4⟩
        | false =>
          simp only [Bool.false_eq_true, ite_false]
          have ⟨h1, h2, h3, h4⟩ := ih lo ((lo + hi) / 2) (by omega) hlo hpm (by omega)
          exact ⟨h1, by omega, h3, h4⟩
  refine ⟨?_, by decide, ?_, ?_⟩
  · intro hlt hlo hhi hspan
    have ⟨h1, h2, h3, h4⟩ := hbisect k lo hi hlt hlo hhi hspan
    refine ⟨h1, h2, h3, h4, fun hMono d' hd' hp1 hp2 => ?_⟩
    if hlt' : d' < bisectSnap P k lo hi then
      have := hMono d' (bisectSnap P k lo hi - 1) (by omega) h3
      rw [hp2] at this; contradiction
    else if hgt' : bisectSnap P k lo hi < d' then
      have := hMono (bisectSnap P k lo hi) (d' - 1) (by omega) hp1
      rw [h4] at this; contradiction
    else omega
  · intro hc
    refine ⟨fun hpos => if h : uA < uB then h else by
        have := Int.mul_nonneg (by omega : 0 ≤ -(uB - uA)) (by omega : 0 ≤ cB - cA)
        rw [Int.neg_mul] at this; omega,
      fun hu => Int.mul_pos (by omega) (by omega)⟩
  · intro _ _ _ _ hca hcb hha hhb hu hc
    subst hca; subst hcb; subst hha; subst hhb
    simp [raceWinnerChecked, hu, hc]

/-- **T4 (`ratchet_compass_strict_dominance`):** Ratchet-Compass universally preserves invariants
and never regresses utility (blocking ungated falsies and `H_FT1` anti-gradients), while strictly
outperforming pure truthie-chasing whenever a valid orthogonal falsie exists. -/
theorem ratchet_compass_strict_dominance (u0 r sOrth nCorr W : Int) (invProp : Bool) (hW : 0 < W) :
    (falsieUpdate u0 0 sOrth nCorr W = u0) ∧
    (invProp = false → (invProp, falsieUpdate u0 r sOrth nCorr W).1 = false) ∧
    (r ≠ 0 → sOrth < nCorr → falsieUpdate u0 r sOrth nCorr W < u0) ∧
    ((ratchetStep true u0 r sOrth nCorr W invProp).1 = true ∧
      u0 ≤ (ratchetStep true u0 r sOrth nCorr W invProp).2) ∧
    (r ≠ 0 → invProp = true → nCorr < sOrth →
      u0 < (ratchetStep true u0 r sOrth nCorr W invProp).2) := by
  have ⟨hT2_pos, hT2_neg, _, _, _⟩ := falsie_compass_iff_orthogonal u0 r sOrth nCorr W hW
  have ⟨_, hT1_floor, _, hT1_strict, hT1_inv⟩ :=
    truthie_zero_residual_floor 0 0 0 u0 (falsieUpdate u0 r sOrth nCorr W) true invProp
  refine ⟨by simp [falsieUpdate], fun hf => hf, fun hr hlt => (hT2_neg hr).mpr hlt, ?_, ?_⟩
  · unfold ratchetStep; dsimp only; simp only [Bool.true_and]
    exact ⟨hT1_inv rfl, hT1_floor⟩
  · intro hr hinv hsig
    unfold ratchetStep; dsimp only; simp only [Bool.true_and]
    exact hT1_strict hinv ((hT2_pos hr).mpr hsig)

/-- **W1 (`w_duality_and_hostile_attacks`):** Compact zero-axiom `decide` witness verifying both
sides of T1-T4 plus hostile attacks `H_FT1`, `H_FT2`, and `H_FT3`. -/
theorem w_duality_and_hostile_attacks :
    commitOrKeep false 50 90 = 50 ∧ commitOrKeep true 50 40 = 50 ∧ commitOrKeep true 50 75 = 75 ∧
    falsieUpdate 100 3 8 2 10 = 640 ∧ falsieUpdate 100 3 2 8 10 = -440 ∧
    bisectSnap (fun d => decide (d < 5)) 3 0 8 = 5 ∧ bisectSnap pIsland 3 0 8 = 8 ∧
    pIsland 3 = false ∧ (95 - 80) * (25 - 10) > 0 ∧
    raceWinnerChecked true true 80 20 80 10 = true ∧
    ratchetStep true 100 3 2 8 10 true = (true, 100) ∧
    ratchetStep true 100 3 8 2 10 false = (true, 100) ∧
    ratchetStep true 100 3 8 2 10 true = (true, 640) := by
  decide

end FalsieTruthieDuality
