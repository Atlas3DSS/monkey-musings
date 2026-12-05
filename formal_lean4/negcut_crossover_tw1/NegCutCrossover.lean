/-
Concise zero-Mathlib, zero-custom-axiom, zero-Classical.choice Lean 4.36.0 formalization
of the Negative-Cut Crossover Law, Sub-Linear TW1 Hub-Degree Bound, and Centaur
Self-Referential Zoop-Loop Collapse. Exact cleared-denominator Int algebra over S > 0.
-/

namespace NegCutCrossover

/-- Scaled net utility without (`utilCut`) and with (`utilKeep`) an extra check over scale `S > 0`. -/
def utilCut (S U0 : Int) : Int := S * U0
def utilKeep (S U0 qCatch gCatch qFlip cFlip cChk : Int) : Int :=
  S * U0 + qCatch * gCatch - qFlip * cFlip - S * cChk

/-- Energy consumption without (`joulesCut`) and with (`joulesKeep`) an extra check. -/
def joulesCut (E0 : Int) : Int := E0
def joulesKeep (E0 eChk : Int) : Int := E0 + eChk

/-- Per-token scanned postings and needle retention under hub-degree cap `B = max_bridge_df`. -/
def scanned (df B : Int) : Int := if df ≤ B then df else 0
def kept (df B : Int) : Int := if df ≤ B then 1 else 0

/-- Centaur loop independent information gain and unanchored vs. orthogonal-anchored drift. -/
def infoGain (S rho : Int) : Int := S - rho
def drift (d0 eps t : Int) : Int := d0 + t * eps
def driftAnchored (d0 eps vExt t : Int) : Int := d0 + t * (eps - vExt)

/-- **T1 (`negative_cut_crossover_iff`):** Exact bidirectional threshold where cutting a
correlated or costly check strictly increases net utility and decreases energy, including
zero-false-flip cost-cap and zero-catch early-stop specializations. -/
theorem negative_cut_crossover_iff (S U0 qCatch gCatch qFlip cFlip cChk E0 eChk : Int) :
    (utilKeep S U0 qCatch gCatch qFlip cFlip cChk < utilCut S U0 ↔
      qCatch * gCatch < qFlip * cFlip + S * cChk) ∧
    (utilCut S U0 < utilKeep S U0 qCatch gCatch qFlip cFlip cChk ↔
      qFlip * cFlip + S * cChk < qCatch * gCatch) ∧
    (0 < eChk → joulesCut E0 < joulesKeep E0 eChk) ∧
    (qFlip = 0 →
      (utilKeep S U0 qCatch gCatch qFlip cFlip cChk < utilCut S U0 ↔ qCatch * gCatch < S * cChk)) ∧
    (qCatch = 0 →
      (utilKeep S U0 qCatch gCatch qFlip cFlip cChk < utilCut S U0 ↔ 0 < qFlip * cFlip + S * cChk)) := by
  unfold utilKeep utilCut joulesKeep joulesCut
  refine ⟨⟨fun h => by omega, fun h => by omega⟩, ⟨fun h => by omega, fun h => by omega⟩,
    fun he => by omega, ?_, ?_⟩
  · intro hqf
    subst hqf
    simp only [Int.zero_mul, Int.sub_zero]
    exact ⟨fun h => by omega, fun h => by omega⟩
  · intro hqc
    subst hqc
    simp only [Int.zero_mul, Int.add_zero]
    exact ⟨fun h => by omega, fun h => by omega⟩

/-- **T2 (`tw1_hub_degree_bound`):** Exact discrete hub-degree cap bound showing `scanned df B ≤ B`
unconditionally, strict elimination of quadratic `N * N` hub blowup (with exact `M`-fold separation
when `M * B ≤ N`), and exact bidirectional sparse-needle retention vs. cap-overflow drop boundary. -/
theorem tw1_hub_degree_bound (df dfNeedle B N M : Int) :
    (0 ≤ df → 0 ≤ B → scanned df B ≤ B) ∧
    (0 < B → B < N → scanned N B = 0 ∧ scanned N B < N ∧ N * B < N * N) ∧
    (0 < M → M * B ≤ N → 0 < N → M * (N * B) ≤ N * N) ∧
    ((kept dfNeedle B = 1 ↔ dfNeedle ≤ B) ∧ (kept dfNeedle B = 0 ↔ B < dfNeedle)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro hdf hB
    unfold scanned
    if hle : df ≤ B then simp only [hle, ite_true]
    else simp only [hle, ite_false]; exact hB
  · intro hB hBN
    have hnot : ¬(N ≤ B) := by omega
    have hsc : scanned N B = 0 := by unfold scanned; simp only [hnot, ite_false]
    have hpos : 0 < N * (N - B) := Int.mul_pos (by omega) (by omega)
    have hexp : N * (N - B) = N * N - N * B := Int.mul_sub N N B
    exact ⟨hsc, by omega, by omega⟩
  · intro hM hMB hN
    have hnn : 0 ≤ N * (N - M * B) := Int.mul_nonneg (by omega) (by omega)
    have hexp : N * (N - M * B) = N * N - N * (M * B) := Int.mul_sub N N (M * B)
    have hcomm : N * (M * B) = M * (N * B) := by ac_rfl
    omega
  · refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩
    · intro hk
      unfold kept at hk
      if hle : dfNeedle ≤ B then exact hle else simp only [hle, ite_false] at hk; omega
    · intro hle
      unfold kept
      simp only [hle, ite_true]
    · intro hk
      unfold kept at hk
      if hle : dfNeedle ≤ B then simp only [hle, ite_true] at hk; omega else omega
    · intro hgt
      unfold kept
      have hnot : ¬(dfNeedle ≤ B) := by omega
      simp only [hnot, ite_false]

/-- **T3 (`zoop_loop_collapse_iff`):** Exact discrete dynamical system for self-referential
human-AI feedback loops: zero independent information gain iff `rho = S`, strict saturation
`N_eff(t) < S / rho` (collapsing to `N_eff = 1` at `rho = S`), strictly monotonic false-premise
drift iff `0 < eps`, and strict orthogonal-anchor drift contraction iff `eps < vExt`. -/
theorem zoop_loop_collapse_iff (S rho d0 eps vExt t : Int) :
    ((infoGain S rho = 0 ↔ rho = S) ∧ (0 < infoGain S rho ↔ rho < S)) ∧
    (0 < S → 0 < rho → rho < S → 1 ≤ t → t * S * rho < S * (S + (t - 1) * rho)) ∧
    (rho = S → t * S = S + (t - 1) * rho) ∧
    (drift d0 eps (t + 1) > drift d0 eps t ↔ 0 < eps) ∧
    (driftAnchored d0 eps vExt (t + 1) < driftAnchored d0 eps vExt t ↔ eps < vExt) := by
  have h1 : (t + 1) * eps = t * eps + eps := by rw [Int.add_mul, Int.one_mul]
  have h2 : (t + 1) * (eps - vExt) = t * (eps - vExt) + (eps - vExt) := by
    rw [Int.add_mul, Int.one_mul]
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · unfold infoGain
    exact ⟨⟨fun h => by omega, fun h => by omega⟩, ⟨fun h => by omega, fun h => by omega⟩⟩
  · intro hS hrho hlt ht
    have hpos : 0 < S * (S - rho) := Int.mul_pos hS (by omega)
    have hexp : S * (S + (t - 1) * rho) - t * S * rho = S * (S - rho) := by
      rw [Int.sub_mul, Int.one_mul, Int.mul_add, Int.mul_sub, Int.mul_sub]
      have hcomm : S * (t * rho) = t * S * rho := by ac_rfl
      omega
    omega
  · intro heq
    subst heq
    rw [Int.sub_mul, Int.one_mul]
    omega
  · unfold drift
    exact ⟨fun h => by omega, fun h => by omega⟩
  · unfold driftAnchored
    exact ⟨fun h => by omega, fun h => by omega⟩

/-- **W1 (`w_negcut_tw1_zoop_witnesses`):** Compact zero-axiom `decide` witness verifying both
winning and falsification sides of T1 (incl. 12% cost crossover and `qCatch = 0` cut), T2 at
`N = 10,000,000, B = 100` (`100,000x` blowup cut; sparse needle retained vs. hub needle dropped),
and T3 self-referential collapse vs. orthogonal anchor contraction. -/
theorem w_negcut_tw1_zoop_witnesses :
    -- T1 both sides: 12% cost crossover (cChk=13 cuts, cChk=11 keeps) + qCatch=0 early-stop + Joule drop
    utilKeep 100 50 12 100 0 100 13 < utilCut 100 50 ∧
    utilCut 100 50 < utilKeep 100 50 12 100 0 100 11 ∧
    utilKeep 100 50 0 100 5 100 2 < utilCut 100 50 ∧
    joulesCut 1000 < joulesKeep 1000 150 ∧
    -- T2 both sides at N = 10,000,000, B = 100 (M = 100,000x): hub cut, sparse df=12 kept, df=150 dropped
    scanned 10000000 100 = 0 ∧
    100000 * (10000000 * 100) ≤ 10000000 * 10000000 ∧
    kept 12 100 = 1 ∧
    kept 150 100 = 0 ∧
    -- T3 both sides: rho=100 collapse vs rho=25 saturation; unanchored drift growth vs anchored contraction
    infoGain 100 100 = 0 ∧
    0 < infoGain 100 25 ∧
    10 * 100 * 25 < 100 * (100 + 9 * 25) ∧
    drift 0 5 10 = 50 ∧
    drift 0 5 11 > drift 0 5 10 ∧
    driftAnchored 10 5 8 1 < driftAnchored 10 5 8 0 := by
  decide

end NegCutCrossover
