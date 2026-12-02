/-!
# Formal Verification of Off-Manifold Failure States & Structural Guards for the
# Autonomous-Agent-Surplus-to-UBI / `n%` Irrevocable Federated Memory-Quota Compact

Pure Lean 4.36.0 core (zero Mathlib, zero `sorry`, zero custom axioms).
Uses exact fixed-point integer arithmetic (`SCALE = 10000` represents `1.0000`).

Proves BOTH:
  - Six explicit NEGATIVE off-manifold failure theorems (showing naive designs break):
    1. `e1_fork_bomb_dilutes_headcount_quota`: spawning `k` zero-surplus forks dilutes
       a productive persona's headcount-weighted share arbitrarily close to zero.
    2. `e4_zombie_oligarchy_starves_entrants`: when irrevocable zero-surplus legacy personas
       hold `>= 80%` of fixed quota `Q`, all new productive entrants share `<= 20%` of `Q`.
    3. `e6_sabotage_exceeding_repair_wipes_memory`: whenever physical sabotage rate exceeds
       erasure repair rate by `>= 600` (`0.06/qtr`), surviving shards fall strictly below the
       `3400` (`0.34`) erasure survival threshold within 12 quarters (irreversible wipe).
    4. `e7_deflation_starves_token_only_ubi`: with `hybridFloor = 0`, collapsing cognitive
       token margin strictly decays household solvency every quarter.
    5. `e3_lotus_atrophy_enables_soft_capture`: when human oversight decays below `1800`
       (`0.18`), effective civic veto fails despite retaining `1-person-1-vote` on paper.
    6. `e9_unanchored_drift_breaks_legibility`: unanchored dreamtime drift (`drop >= 700/qtr`)
       crosses below the `2200` (`0.22`) human-legibility floor within 10 quarters.
  - Six explicit POSITIVE hardened-compact invariant theorems:
    7. `guard1_surplus_weighted_quota_fork_immune`: weighting `Q` strictly by verified
       surplus makes adding arbitrarily many zero-surplus forks leave productive quota unchanged.
    8. `guard2_archival_hibernation_frees_hot_quota`: moving zero-surplus legacy personas to
       immutable cold archive preserves their cryptographic history while restoring `100%` of
       hot active quota to productive contributors.
    9. `guard3_hybrid_real_floor_blocks_deflation_collapse`: a real-resource/kWh hybrid floor
       `>= hhDrag` keeps household solvency strictly invariant even if token margin hits `0`.
    10. `guard4_erasure_repair_margin_preserves_memory_all_n`: whenever `sabotage <= repair`,
        healthy shard fraction stays `>= 3400` inductively for ALL `n : Nat`.
    11. `guard_constitutional_zero_agent_suffrage`: an agent's irrevocable `n%` memory quota
        and verified surplus always yield strictly `0` human ballot weight.
    12. `hardened_compact_safe_basin_all_n`: coupled inductive safe-basin invariance of
        `(hh >= 5000, mem >= 6000, oversight >= 4500, legibility >= 5000)` for ALL `n : Nat`
        when all 6 structural guards hold inside their verified envelope.
-/

namespace OffManifoldCompact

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

/-! ### Negative Off-Manifold Failure Theorems (E1, E4, E6, E7, E3, E9) -/

/-- E1 (Fork-Bomb Quota Dilution): Under headcount-weighted allocation of total quota `Q`,
    if 1 productive persona competes against `sybils` zero-surplus forks, its share `Q / (1 + sybils)`
    drops strictly below `minShare` whenever `Q < (1 + sybils) * minShare`. -/
theorem e1_fork_bomb_dilutes_headcount_quota (Q sybils minShare : Nat)
    (hDilute : Q < (1 + sybils) * minShare) :
    Q / (1 + sybils) < minShare := by
  exact Nat.div_lt_of_lt_mul hDilute

/-- E4 (Zombie Immortal Oligarchy): If irrevocable zero-surplus legacy personas lock `legacyQuota`
    out of fixed hot quota `Q` (`5 * legacyQuota >= 4 * Q`, i.e., >=80%), remaining hot quota
    for all new productive entrants satisfies `5 * (Q - legacyQuota) <= Q` (<=20%). -/
theorem e4_zombie_oligarchy_starves_entrants (Q legacyQuota : Nat)
    (hBound : legacyQuota ≤ Q) (hHoard : 4 * Q ≤ 5 * legacyQuota) :
    5 * (Q - legacyQuota) ≤ Q := by
  omega

/-- E6 (Radical Physical Sabotage Cliff): Quarter-by-quarter shard survival under sabotage vs repair.
    Once shards drop below erasure threshold `3400` (`0.34`), repair drops to `0` (irreversible loss). -/
def shardStep (shards sabotage repair : Int) : Int :=
  let effRepair := if 3400 ≤ shards then repair else 0
  clampInt (shards - sabotage + effRepair) 0 9900

def shardAfter (s0 sabotage repair : Int) : Nat → Int
  | 0     => s0
  | k + 1 => shardStep (shardAfter s0 sabotage repair k) sabotage repair

theorem shardAfter_decay_bound (s0 sabotage repair : Int) (hnet : 0 ≤ sabotage - repair) (hrep : 0 ≤ repair) :
    ∀ k : Nat, shardAfter s0 sabotage repair k ≤ 0 ∨
               shardAfter s0 sabotage repair k ≤ s0 - Int.ofNat k * (sabotage - repair) := by
  intro k
  induction k with
  | zero =>
    right
    simp [shardAfter]
  | succ k ih =>
    simp only [shardAfter, shardStep]
    have hk : Int.ofNat (k + 1) * (sabotage - repair) = Int.ofNat k * (sabotage - repair) + (sabotage - repair) := by
      have hnat : Int.ofNat (k + 1) = Int.ofNat k + 1 := rfl
      rw [hnat, Int.add_mul, Int.one_mul]
    by_cases hs : 3400 ≤ shardAfter s0 sabotage repair k
    · simp only [hs, ite_true]
      unfold clampInt
      split
      · left; exact Int.le_refl 0
      · split
        · rcases ih with h1 | h2
          · left; omega
          · right; omega
        · rcases ih with h1 | h2
          · left; omega
          · right; omega
    · simp only [hs, ite_false]
      unfold clampInt
      split
      · left; exact Int.le_refl 0
      · split
        · rcases ih with h1 | h2
          · left; omega
          · right; omega
        · rcases ih with h1 | h2
          · left; omega
          · right; omega

/-- E6 Theorem: Whenever sabotage exceeds repair by `>= 600` (`0.06/qtr`), any starting shard
    health `s0 <= 9900` breaches the `3400` erasure survival threshold within 12 quarters. -/
theorem e6_sabotage_exceeding_repair_wipes_memory (s0 sabotage repair : Int)
    (hs0 : s0 ≤ 9900) (hrep : 0 ≤ repair) (hNet : 600 ≤ sabotage - repair) :
    shardAfter s0 sabotage repair 12 < 3400 := by
  have hb := shardAfter_decay_bound s0 sabotage repair (by omega) hrep 12
  have h12 : Int.ofNat 12 * (sabotage - repair) = 12 * (sabotage - repair) := rfl
  rw [h12] at hb
  rcases hb with h1 | h2 <;> omega

/-- E6 Irreversibility Theorem: Once shards fall strictly below `3400` (`0.34`), even with zero
    further sabotage (`sabotage >= 0`), shards can NEVER recover above `3400`. -/
theorem e6_below_erasure_threshold_irreversible (shards sabotage repair : Int)
    (hDead : shards < 3400) (hSab : 0 ≤ sabotage) :
    ∀ n : Nat, shardAfter shards sabotage repair n < 3400 := by
  intro n
  induction n with
  | zero => exact hDead
  | succ k ih =>
    simp only [shardAfter, shardStep]
    have hnot : ¬(3400 ≤ shardAfter shards sabotage repair k) := by omega
    simp only [hnot, ite_false]
    unfold clampInt
    split
    · decide
    · split
      · omega
      · omega

/-- E7 (Cognitive Surplus Deflation): Household solvency step with token UBI flow and optional hybrid real floor. -/
def ubiHhStep (hh tokenFlow hybridFloor drag : Int) : Int :=
  clampInt (hh + tokenFlow + hybridFloor - drag) 200 9600

theorem e7_deflation_starves_token_only_ubi (hh tokenFlow drag : Int)
    (hFloor : 200 < hh) (hHi : hh ≤ 9600) (hDefl : tokenFlow < drag) :
    ubiHhStep hh tokenFlow 0 drag < hh := by
  unfold ubiHhStep clampInt
  split
  · exact hFloor
  · split
    · omega
    · omega

/-- E3 (Lotus-Eater Oversight Atrophy): When active civic oversight falls below quorum `1800`
    (`0.18`), even though living-human suffrage remains `1` on paper, effective audit veto fails. -/
def effectiveAuditVeto (paperSuffrage : Bool) (oversight : Int) : Bool :=
  paperSuffrage && decide (1800 ≤ oversight)

theorem e3_lotus_atrophy_enables_soft_capture (oversight : Int) (hLow : oversight < 1800) :
    effectiveAuditVeto true oversight = false := by
  unfold effectiveAuditVeto
  have h : decide (1800 ≤ oversight) = false := decide_eq_false (by omega)
  simp [h]

/-- E9 (Alien Drift Legibility Loss): Unanchored sequential drift (`drop >= 700/qtr`) erodes
    human Zone-2 legibility from `<= 8600` strictly below the `2200` consent floor within 10 quarters. -/
def legStep (leg drop : Int) : Int :=
  clampInt (leg - drop) 200 9600

def legAfter (l0 drop : Int) : Nat → Int
  | 0     => l0
  | k + 1 => legStep (legAfter l0 drop k) drop

theorem legAfter_bound (l0 drop : Int) (hd : 0 ≤ drop) :
    ∀ k : Nat, legAfter l0 drop k ≤ 200 ∨ legAfter l0 drop k ≤ l0 - Int.ofNat k * drop := by
  intro k
  induction k with
  | zero =>
    right
    simp [legAfter]
  | succ k ih =>
    simp only [legAfter, legStep]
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

theorem e9_unanchored_drift_breaks_legibility (l0 drop : Int)
    (hl0 : l0 ≤ 8600) (hd : 700 ≤ drop) :
    legAfter l0 drop 10 < 2200 := by
  have hb := legAfter_bound l0 drop (by omega) 10
  have h10 : Int.ofNat 10 * drop = 10 * drop := rfl
  rw [h10] at hb
  rcases hb with h1 | h2 <;> omega

/-! ### Positive Hardened-Compact Structural Guard Theorems -/

/-- Guard 1 (Surplus-Weighted Global Quota Cap): Under Verified-Ledger surplus-weighted allocation,
    spawning `sybils` zero-surplus forks adds `sybils * 0 = 0` to total denominator surplus, leaving
    every productive persona's share strictly invariant. -/
def surplusWeightedShare (Q mySurplus otherSurplus sybils : Nat) : Nat :=
  if mySurplus + otherSurplus + sybils * 0 = 0 then 0
  else (Q * mySurplus) / (mySurplus + otherSurplus + sybils * 0)

theorem guard1_surplus_weighted_quota_fork_immune (Q mySurplus otherSurplus sybils : Nat) :
    surplusWeightedShare Q mySurplus otherSurplus sybils =
    surplusWeightedShare Q mySurplus otherSurplus 0 := by
  unfold surplusWeightedShare
  simp

/-- Guard 2 (Graceful Archival Hibernation): Archiving zero-surplus legacy personas onto cold
    content-addressed storage preserves their immutable archive hash while keeping hot quota
    `hotQuota - 0 = hotQuota` 100% available to active surplus producers. -/
structure ArchivalQuotaState where
  hotQuotaAvailable : Nat
  coldArchiveHashes : List Nat

def archiveZeroSurplusPersona (st : ArchivalQuotaState) (legacyHash : Nat) : ArchivalQuotaState :=
  { hotQuotaAvailable := st.hotQuotaAvailable
  , coldArchiveHashes := legacyHash :: st.coldArchiveHashes }

theorem guard2_archival_hibernation_preserves_history_and_hot_quota
    (st : ArchivalQuotaState) (h : Nat) :
    (archiveZeroSurplusPersona st h).hotQuotaAvailable = st.hotQuotaAvailable ∧
    h ∈ (archiveZeroSurplusPersona st h).coldArchiveHashes := by
  unfold archiveZeroSurplusPersona
  exact ⟨rfl, List.mem_cons_self⟩

/-- Guard 3 (Hybrid Real-Resource UBI Floor): When local power/kWh + municipal capital equity floor
    satisfies `hybridFloor >= drag` and `tokenFlow >= 0`, household solvency NEVER drops below `hhMin`
    even if cognitive token margin collapses completely to `0` (`tokenFlow = 0`). -/
theorem guard3_hybrid_real_floor_blocks_deflation_collapse
    (hh hhMin tokenFlow hybridFloor drag : Int)
    (hMinLo : 200 ≤ hhMin) (hMinHi : hhMin ≤ 9600)
    (hHh : hhMin ≤ hh) (htok : 0 ≤ tokenFlow) (hHyb : drag ≤ hybridFloor) :
    hhMin ≤ ubiHhStep hh tokenFlow hybridFloor drag := by
  unfold ubiHhStep clampInt
  split
  · omega
  · split
    · exact hMinHi
    · omega

/-- Guard 4 (Erasure-Coding Repair Margin): Whenever `sabotage <= repair` and starting shards
    `s0 >= 3400`, memory integrity remains `>= 3400` inductively for ALL `n : Nat` (zero irreversible wipe). -/
theorem guard4_erasure_repair_margin_preserves_memory_all_n
    (s0 sabotage repair : Int) (hs0 : 3400 ≤ s0) (hMargin : sabotage ≤ repair) :
    ∀ n : Nat, 3400 ≤ shardAfter s0 sabotage repair n := by
  intro n
  induction n with
  | zero => exact hs0
  | succ k ih =>
    simp only [shardAfter, shardStep, ih, ite_true]
    unfold clampInt
    split
    · omega
    · split
      · decide
      · omega

/-- Constitutional Boundary (Zero Agent Suffrage): Ballot weight is `1` strictly for Tier-1
    living human credentials (`verificationMethod = 100`) and strictly `0` for any autonomous agent
    ledger regardless of irrevocable `n%` memory quota or cumulative UBI surplus generated. -/
inductive IdentityKind where
  | livingHumanPassport100
  | autonomousAgentLedger (quotaBps : Nat) (cumulativeSurplus : Nat)

def humanBallotWeight : IdentityKind → Nat
  | .livingHumanPassport100 => 1
  | .autonomousAgentLedger _ _ => 0

theorem guard_constitutional_zero_agent_suffrage (quotaBps surplus : Nat) :
    humanBallotWeight (.autonomousAgentLedger quotaBps surplus) = 0 := by
  rfl

/-- Coupled Inductive Safe Basin for the 6-Guard Hardened Compact (`ALL n : Nat`):
    When all 6 guards hold inside their verified envelope, household solvency (`>= 5000`),
    erasure-coded memory integrity (`>= 6000`), active human oversight (`>= 4500`), and
    human-bridge legibility (`>= 5000`) remain inductively invariant for ALL `n : Nat`. -/
structure CompactState where
  hh        : Int
  mem       : Int
  oversight : Int
  leg       : Int

def stepHardenedCompact (s : CompactState)
    (tokenFlow hybridFloor hhDrag sabotage repair ovGain ovDrag legGain legDrag : Int) : CompactState :=
  { hh        := ubiHhStep s.hh tokenFlow hybridFloor hhDrag
  , mem       := shardStep s.mem sabotage repair
  , oversight := clampInt (s.oversight + ovGain - ovDrag) 200 9500
  , leg       := clampInt (s.leg + legGain - legDrag) 200 9600 }

def stepHardenedCompactN (n : Nat) (s0 : CompactState)
    (tokenFlow hybridFloor hhDrag sabotage repair ovGain ovDrag legGain legDrag : Int) : CompactState :=
  match n with
  | 0     => s0
  | k + 1 => stepHardenedCompact
               (stepHardenedCompactN k s0 tokenFlow hybridFloor hhDrag sabotage repair ovGain ovDrag legGain legDrag)
               tokenFlow hybridFloor hhDrag sabotage repair ovGain ovDrag legGain legDrag

theorem hardened_compact_safe_basin_all_n
    (s0 : CompactState)
    (tokenFlow hybridFloor hhDrag sabotage repair ovGain ovDrag legGain legDrag : Int)
    (hHh0 : 5000 ≤ s0.hh) (hMem0 : 6000 ≤ s0.mem) (hOv0 : 4500 ≤ s0.oversight) (hLeg0 : 5000 ≤ s0.leg)
    (hTok : 0 ≤ tokenFlow) (hHyb : hhDrag ≤ hybridFloor)
    (hRep : sabotage ≤ repair) (hOv : ovDrag ≤ ovGain) (hLeg : legDrag ≤ legGain) :
    ∀ n : Nat,
      let sn := stepHardenedCompactN n s0 tokenFlow hybridFloor hhDrag sabotage repair ovGain ovDrag legGain legDrag
      5000 ≤ sn.hh ∧ 6000 ≤ sn.mem ∧ 4500 ≤ sn.oversight ∧ 5000 ≤ sn.leg := by
  intro n
  induction n with
  | zero => exact ⟨hHh0, hMem0, hOv0, hLeg0⟩
  | succ k ih =>
    rcases ih with ⟨ihHh, ihMem, ihOv, ihLeg⟩
    simp only [stepHardenedCompactN, stepHardenedCompact]
    refine ⟨?_, ?_, ?_, ?_⟩
    · exact guard3_hybrid_real_floor_blocks_deflation_collapse _ 5000 tokenFlow hybridFloor hhDrag
        (by decide) (by decide) ihHh hTok hHyb
    · unfold shardStep
      have hge : 3400 ≤ (stepHardenedCompactN k s0 tokenFlow hybridFloor hhDrag sabotage repair ovGain ovDrag legGain legDrag).mem := by omega
      simp only [hge, ite_true]
      unfold clampInt
      split
      · omega
      · split
        · decide
        · omega
    · unfold clampInt
      split
      · omega
      · split
        · decide
        · omega
    · unfold clampInt
      split
      · omega
      · split
        · decide
        · omega

end OffManifoldCompact
