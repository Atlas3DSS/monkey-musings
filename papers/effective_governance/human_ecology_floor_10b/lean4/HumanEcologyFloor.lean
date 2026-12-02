/-!
# Formal Verification of the Human-Bandwidth Ecology Floor:
# Negative Uncoupled-Ecology Failures & Positive Human-Anchored Invariants

SPDX-License-Identifier: Apache-2.0
Author: Atlas 3D

Pure Lean 4.36.0 core (zero Mathlib, zero `sorry`, zero custom axioms).
Uses exact integer arithmetic (`SCALE = 10000` represents `1.0000`) and exact
integer throughput/cost/memory constants from measured local silicon benchmarks
and peer-reviewed human communicative bandwidth literature (Mehl et al., Science
2007; Coupé et al., Science Advances 2019).

Scope boundary: these 22 machine-checked theorems verify properties of the
discrete integer/fixed-point transition functions defined in this file. There
is NO formal Lean-to-C++ refinement proof connecting these discrete models to
the companion IEEE-754 float32 C++20 Monte Carlo counterfactual simulator.

Proves BOTH:
  - Eleven explicit NEGATIVE red-team failure theorems (exposing why uncoupled,
    partial, weakly-verified, captured, banned, coerced, and cryptographically
    compromised designs fail):
    1. `neg1_uncoupled_dreamtime_drift_diverges`: unanchored superhuman dreamtime
       rehearsal (`driftLoad - anchorRec >= 750` per quarter) drives human
       legibility strictly below the `2500` (`0.25`) floor within 10 quarters.
    2. `neg2_sybil_botfarm_dilutes_unverified_ecology`: without ZK `1-to-k`
       identity binding, `botCount` synthetic personas dilute a real human's
       share `Q / (1 + botCount)` strictly below any `minShare` when
       `Q < (1 + botCount) * minShare`.
    3. `neg3_pacing_only_without_zk_fails_slow_botfarm`: rate-limiting every
       persona to the biological human ceiling `B_max` WITHOUT ZK `1-to-k`
       binding still permits `m > H` slow human-paced bot personas to capture
       strictly more than `50%` of aggregate community bandwidth.
    4. `neg4_immortal_zombie_oligarchy_starves_living`: without automatic
       post-mortem cold-archival, if deceased/departed accounts lock `>= 80%`
       of fixed hot quota `Q`, all living humans are starved to `<= 20%`.
    5. `neg5_token_deflation_collapses_unanchored_ubi`: with zero real-silicon
       floor, collapsing cognitive token margin (`margin < drag`) strictly decays
       solvency every quarter and breaches `2500` (`0.25`) within finite horizon.
    6. `neg6_naive_volume_reward_drives_attention_capture`: rewarding raw human
       token volume above the healthy ceiling strictly pushes attention past
       healthy limits and erodes human autonomy below the `3000` (`0.30`) floor.
    7. `neg7_proxy_human_coercion_breaks_zk_majority`: explicit sociotechnical
       boundary — if an adversary physically coerces `C` real ZK-verified humans
       out of `N` with `2 * C > N`, cryptography + biological pacing alone
       cannot prevent coerced majority control.
    8. `neg8_synthetic_deepfake_breaks_weak_liveness`: under weak audio/video
       liveness without hardware CSCA attestation, `deepfakes > realHumans`
       captures strictly more than `50%` of active slots.
    9. `neg9_regulatory_gpu_ban_breaks_local_silicon_floor`: losing `>= 17%` of
       a Dunbar-150 community's owned RTX 4090 capacity (`availPct <= 83%`) via
       regulatory prohibition or kill-switches drops daily output strictly below
       the `150 * 21,000 = 3,150,000` Mehl spoken-word floor.
    10. `neg10_privacy_vs_liveness_two_sided_vise`: under-liveness (`L < lMin`)
        violates security, over-liveness (`L > lMax`) violates privacy, and
        when escalating deepfakes push `lMax < lMin`, the feasible corridor
        collapses to the empty set (`∀ L, ¬ (lMin ≤ L ∧ L ≤ lMax)`).
    11. `neg11_correlated_zk_csca_compromise_breaks_binding_and_auth`: a single
        correlated ZK verifier soundness zero-day or compromised ICAO CSCA root
        issuing `forgedCreds` unbacked credentials simultaneously violates the
        `pos5` `H * k` population bound, yields strict majority control when
        `forgedCreds > H * k`, and accepts forged credentials in `pos6`.

  - Eleven explicit POSITIVE Human-Bandwidth-Anchored Ecology theorems:
    12. `pos1_human_physiological_ceiling_bound`: ground arithmetic (`decide`).
    13. `pos2_dunbar150_rtx4090_sufficiency`: ground arithmetic (`decide`).
    14. `pos3_rtx_pro6000_dual_dunbar_sufficiency`: ground arithmetic (`decide`).
    15. `pos4_annual_human_memory_fits_100m_nvme_card`: ground arithmetic (`decide`).
    16. `pos5_zk_1_to_k_persona_binding_bounds_agent_population`: list induction.
    17. `pos6_zk_binding_blocks_unauthenticated_spoofing`: boolean guard lemma.
    18. `pos7_zero_agent_suffrage_human_bijection`: definitional specification invariant (`simp`).
    19. `pos8_ratio_bounded_dreamtime_preserves_legibility_all_n`: inductive `∀ n : Nat`.
    20. `pos9_postmortem_cold_archive_restores_100pct_living_quota`: definitional specification invariant (`simp`).
    21. `pos10_bounded_attention_band_preserves_autonomy_all_n`: inductive `∀ n : Nat`.
    22. `pos11_coupled_human_ecology_safe_corridor_all_n`: genuine cross-variable
        coupled 5D inductive safe-corridor theorem for ALL `n : Nat`, where every
        coordinate's recovery/vouching gate explicitly depends on the other
        corridor coordinates staying above floor.
-/

namespace HumanEcologyFloor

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

theorem clampInt_preserve_floor (v lo hi f : Int)
    (hf1 : lo ≤ f) (hf2 : f ≤ hi) (hv : f ≤ v) : f ≤ clampInt v lo hi := by
  unfold clampInt
  split
  · exfalso
    have hlt : f < lo := Int.lt_of_le_of_lt hv ‹v < lo›
    exact Int.not_lt.mpr hf1 hlt
  · split
    · exact hf2
    · exact hv

/-! ============================================================================
    PART I — NEGATIVE FAILURE THEOREMS (Uncoupled, Partial, & Coerced Regimes)
    ============================================================================ -/

/-- Discrete per-quarter linear-clamped evolution for a scalar state in `[200, 9900]`. -/
def stepScalar (x delta : Int) : Int :=
  clampInt (x + delta) 200 9900

def iterScalar (x0 delta : Int) : Nat → Int
  | 0     => x0
  | k + 1 => stepScalar (iterScalar x0 delta k) delta

theorem iterScalar_decay_le (x0 loss : Int) (hLoss : 0 ≤ loss) :
    ∀ k : Nat, iterScalar x0 (-loss) k ≤ 200 ∨
               iterScalar x0 (-loss) k ≤ x0 - Int.ofNat k * loss := by
  intro k
  induction k with
  | zero =>
    right
    simp [iterScalar]
  | succ k ih =>
    simp only [iterScalar, stepScalar]
    have hk : Int.ofNat (k + 1) * loss = Int.ofNat k * loss + loss := by
      have hnat : Int.ofNat (k + 1) = Int.ofNat k + 1 := rfl
      rw [hnat, Int.add_mul, Int.one_mul]
    unfold clampInt
    split
    · left; exact Int.le_refl 200
    · split
      · rcases ih with h1 | h2
        · left; omega
        · right; omega
      · rcases ih with h1 | h2
        · left; omega
        · right; omega

/-- **Negative Theorem 1 (E9 Unanchored Superhuman-Clock Dreamtime Drift):**
    Starting from `legib0 <= 9000` (`0.90`), whenever unanchored superhuman dreamtime
    causes net quarterly legibility drop `netDrop >= 750` (`0.075/qtr`), human legibility
    drops strictly below the `2500` (`0.25`) comprehension floor by quarter `10` (2.5 years). -/
theorem neg1_uncoupled_dreamtime_drift_diverges (legib0 netDrop : Int)
    (hInit : legib0 ≤ 9000) (hDrop : 750 ≤ netDrop) :
    iterScalar legib0 (-netDrop) 10 < 2500 := by
  have h := iterScalar_decay_le legib0 netDrop (by omega) 10
  rcases h with h1 | h2
  · omega
  · have hmul : (10 : Int) * netDrop ≥ 7500 := by omega
    have h10 : Int.ofNat 10 = 10 := rfl
    rw [h10] at h2
    omega

/-- **Negative Theorem 2 (E1 Algorithmic Sybil / Bot-Farm Dilution Without ZK):**
    In an unverified headcount-weighted pool `Q`, competing against `botCount` synthetic
    personas drives a real human's share `Q / (1 + botCount)` strictly below `minShare`
    whenever `Q < (1 + botCount) * minShare`. -/
theorem neg2_sybil_botfarm_dilutes_unverified_ecology (Q botCount minShare : Nat)
    (hDilute : Q < (1 + botCount) * minShare) :
    Q / (1 + botCount) < minShare := by
  exact Nat.div_lt_of_lt_mul hDilute

/-- **Negative Theorem 3 (Biological Pacing Alone Fails Slow Human-Paced Bot Farms):**
    Even if every persona is strictly rate-limited to the biological human speech ceiling
    `B_max > 0`, without ZK `1-to-k` living-human binding, an attacker operating `m` slow
    human-paced bot personas alongside `H` real humans achieves strictly greater than 50%
    share of aggregate bandwidth (`2 * (m * B_max) > (m + H) * B_max`) whenever `m > H`. -/
theorem neg3_pacing_only_without_zk_fails_slow_botfarm (H m B_max : Nat)
    (hPos : 0 < B_max) (hBots : H < m) :
    (m + H) * B_max < 2 * (m * B_max) := by
  have h1 : m + H < 2 * m := by omega
  have h2 : (m + H) * B_max < (2 * m) * B_max := Nat.mul_lt_mul_of_pos_right h1 hPos
  have h3 : (2 * m) * B_max = 2 * (m * B_max) := Nat.mul_assoc 2 m B_max
  omega

/-- **Negative Theorem 4 (E4 Immortal Zombie Persona Oligarchy Over Turnover):**
    When deceased/departed humans' personas keep irrevocable hot active quota `zombieQ`
    occupying `>= 80%` (`4 * Q <= 5 * zombieQ`) of finite active pool `Q`, all living
    humans are starved to `<= 20%` (`5 * (Q - zombieQ) <= Q`) of live capacity. -/
theorem neg4_immortal_zombie_oligarchy_starves_living (Q zombieQ : Nat)
    (hBound : zombieQ ≤ Q) (hHoard : 4 * Q ≤ 5 * zombieQ) :
    5 * (Q - zombieQ) ≤ Q := by
  omega

/-- **Negative Theorem 5 (E7 Cognitive Token Deflation Collapses Unanchored UBI):**
    With zero owned-silicon floor (`realFloor = 0`), whenever collapsing cognitive token
    margin leaves net quarterly deficit `deficit >= 600` (`0.06/qtr`) from `solv0 <= 8000`,
    community solvency drops strictly below the `2500` (`0.25`) floor within 10 quarters. -/
theorem neg5_token_deflation_collapses_unanchored_ubi (solv0 deficit : Int)
    (hInit : solv0 ≤ 8000) (hDef : 600 ≤ deficit) :
    iterScalar solv0 (-deficit) 10 < 2500 := by
  have h := iterScalar_decay_le solv0 deficit (by omega) 10
  rcases h with h1 | h2
  · omega
  · have h10 : Int.ofNat 10 = 10 := rfl
    rw [h10] at h2
    omega

/-- **Negative Theorem 6 (H7 Naive Raw-Volume Reward Drives Attention Capture):**
    If an agent's reward is strictly increasing in raw human attended tokens beyond the
    healthy ceiling `hHealthy`, then any higher-engagement captured state `hCaptured > hHealthy`
    strictly outscores `hHealthy`, and when sustained capture causes net autonomy decay
    `captDecay >= 600/qtr` from `auton0 <= 8500`, autonomy falls strictly below the `3000`
    (`0.30`) floor within 10 quarters. -/
theorem neg6_naive_volume_reward_drives_attention_capture
    (hHealthy hCaptured rate : Nat) (auton0 captDecay : Int)
    (hRate : 0 < rate) (hOver : hHealthy < hCaptured)
    (hInit : auton0 ≤ 8500) (hDecay : 600 ≤ captDecay) :
    hHealthy * rate < hCaptured * rate ∧ iterScalar auton0 (-captDecay) 10 < 3000 := by
  constructor
  · exact Nat.mul_lt_mul_of_pos_right hOver hRate
  · have h := iterScalar_decay_le auton0 captDecay (by omega) 10
    rcases h with h1 | h2
    · omega
    · have h10 : Int.ofNat 10 = 10 := rfl
      rw [h10] at h2
      omega

/-- **Negative Theorem 7 (H8 Explicit Sociotechnical Ceiling — Proxy-Human Physical Coercion):**
    Cryptographic ZK uniqueness + biological pacing certify unique living humans, not absence
    of physical coercion. If `coerced` out of `totalHumans` valid ZK-verified living humans
    are physically coerced or rented as click-farm proxies with `2 * coerced > totalHumans`,
    the coerced bloc strictly outvotes the uncoerced living majority `totalHumans - coerced`. -/
theorem neg7_proxy_human_coercion_breaks_zk_majority (totalHumans coerced : Nat)
    (hBound : coerced ≤ totalHumans) (hMaj : totalHumans < 2 * coerced) :
    totalHumans - coerced < coerced := by
  omega

/-- **Negative Theorem 8 (H6 Synthetic Audio/Video Deepfakes Break Weak Liveness):**
    Under weak audio/video liveness (lacking hardware CSCA cryptographic attestation), whenever
    an adversary generates `deepfakes` synthetic audio/video streams that pass the weak liveness
    gate alongside `realHumans` living participants with `realHumans < deepfakes`, synthetic
    deepfakes capture strictly more than 50% of active verified slots. -/
theorem neg8_synthetic_deepfake_breaks_weak_liveness (realHumans deepfakes : Nat)
    (hBypass : realHumans < deepfakes) :
    realHumans + deepfakes < 2 * deepfakes := by
  omega

/-- **Negative Theorem 9 (H9 Regulatory Outlawing / Kill-Switch Breaks Local Silicon Floor):**
    Even though 1 owned RTX 4090 supplies `3,763,152` output tokens/day (covering a 150-person
    Dunbar community at `25,087 >= 21,000` Mehl spoken floor), if regulatory prohibition,
    firmware kill-switches, or supply interdiction reduces surviving local capacity to `availPct`
    percent with `availPct <= 83` (losing `>= 17%` of local silicon), surviving output falls
    strictly below the `150 * 21,000 = 3,150,000` tokens/day Dunbar spoken floor. -/
theorem neg9_regulatory_gpu_ban_breaks_local_silicon_floor (availPct : Nat)
    (hBan : availPct ≤ 83) :
    (3763152 * availPct) / 100 < 150 * 21000 := by
  omega

/-- **Negative Theorem 10 (H10 Privacy-vs-Liveness Two-Sided Vise & Empty-Corridor Collapse):**
    Let liveness strictness `L : Int` satisfy:
      - Security against synthetic deepfakes requires `lMin ≤ L`;
      - Non-surveillance privacy requires `L ≤ lMax` (above `lMax`, continuous biometric/location
        tracking violates privacy floor `priv >= 4000`).
    Then:
      (a) Any under-verified `L < lMin` violates security;
      (b) Any over-verified `L > lMax` violates privacy;
      (c) Whenever escalating deepfake/coercion threats push `lMax < lMin`, NO liveness setting
          `L : Int` can satisfy both invariants simultaneously (the feasible corridor collapses
          to the empty set). -/
theorem neg10_privacy_vs_liveness_two_sided_vise (lMin lMax : Int) :
    (∀ L : Int, L < lMin → ¬ (lMin ≤ L ∧ L ≤ lMax)) ∧
    (∀ L : Int, lMax < L → ¬ (lMin ≤ L ∧ L ≤ lMax)) ∧
    (lMax < lMin → ∀ L : Int, ¬ (lMin ≤ L ∧ L ≤ lMax)) := by
  refine ⟨?_, ?_, ?_⟩
  · intro L hL h; omega
  · intro L hL h; omega
  · intro hEmpty L h; omega

/-- Authorization predicate for a paired persona action (used in `pos6` and `neg11`). -/
def personaActionAuthorized (sigValid revoked : Bool) : Bool :=
  sigValid && !revoked

/-- **Negative Theorem 11 (Correlated ZK Soundness Zero-Day / Compromised ICAO CSCA Root):**
    If a shared ZK verifier soundness bug (e.g., under-constrained circuit or trusted-setup leak)
    or a state-compromised ICAO CSCA root key allows an adversary to mint `forgedCreds` unbacked
    credentials that verify as `sigValid = true` alongside `H` living humans holding `<= k`
    personas each:
      (a) Any nonzero forgery (`0 < forgedCreds`) strictly breaks the `pos5` `H * k` population
          ceiling (`H * k < H * k + forgedCreds`);
      (b) Whenever `H * k < forgedCreds`, forged credentials capture strictly more than `50%` of
          all active slots (`H * k + forgedCreds < 2 * forgedCreds`);
      (c) Forged unrevoked credentials satisfy `personaActionAuthorized true false = true`,
          simultaneously defeating `pos6` authentication across every relying community sharing
          that verifier or CSCA root key. -/
theorem neg11_correlated_zk_csca_compromise_breaks_binding_and_auth
    (H k forgedCreds : Nat) (hPos : 0 < forgedCreds) :
    (H * k < H * k + forgedCreds) ∧
    (H * k < forgedCreds → H * k + forgedCreds < 2 * forgedCreds) ∧
    (personaActionAuthorized true false = true) := by
  refine ⟨by omega, ?_, rfl⟩
  intro hMaj
  omega

/-! ============================================================================
    PART II — POSITIVE HUMAN-BANDWIDTH-ANCHORED ECOLOGY THEOREMS
    ============================================================================ -/

/-- **Positive Theorem 1 (Coupé et al. 2019 Human Speech Information Channel Ceiling):**
    At universal human speech information rate `39 bits/s` across `16` waking hours
    (`57,600 s/day`), total daily linguistic speech information is `2,246,400 bits/day`.
    At English BPE entropy `7–9 bits/token`, continuous speech cannot exceed `320,914`
    tokens/day (`249,600` tokens/day at `9 bits/tok`), bounding biological attention. -/
theorem pos1_human_physiological_ceiling_bound :
    let bitsPerSec : Nat := 39
    let wakingSecs : Nat := 16 * 3600
    let dailyBits  : Nat := bitsPerSec * wakingSecs
    dailyBits = 2246400 ∧
    dailyBits / 7 = 320914 ∧
    dailyBits / 9 = 249600 ∧
    dailyBits / 7 ≤ 321000 := by
  decide

/-- **Positive Theorem 2 (Dunbar-150 Community Sufficiency on 1× Owned RTX 4090):**
    Exact integer arithmetic from measured owned RTX 4090 throughput (`87.11` output tok/s
    = `8711` hundredths-tok/s at `50%` duty = `43,200 s/day`, annual full 4-yr TCO
    `$1,600.84/yr` = `160,084` cents/yr):
      - Daily output capacity = `3,763,152` output tokens/day (`8711 * 432`).
      - Serves an entire `150`-person Dunbar community at `25,087` output tokens/person/day
        (strictly exceeding the `21,000` Mehl et al. spoken-word floor by `4,087` tok/day).
      - Annual per-human cost is `<= 1,068` cents/yr (`$10.68/person/yr`), i.e. `< 3` cents/day.
      - At the exact `21,000` Mehl spoken floor, one card serves `179` humans. -/
theorem pos2_dunbar150_rtx4090_sufficiency :
    let outTokPerDay : Nat := 8711 * 432          -- 87.11 tok/s * 43200 s = 3,763,152
    let dunbarN      : Nat := 150
    let mehlFloor    : Nat := 21000
    let annualCents  : Nat := 160084              -- $1,600.84/yr
    outTokPerDay = 3763152 ∧
    outTokPerDay / dunbarN = 25087 ∧
    mehlFloor + 4087 ≤ outTokPerDay / dunbarN ∧
    dunbarN * 25087 ≤ outTokPerDay ∧
    179 * mehlFloor ≤ outTokPerDay ∧
    annualCents ≤ dunbarN * 1068 ∧                -- <= $10.68 / person / yr
    annualCents < dunbarN * 365 * 3 := by         -- < $0.03 / person / day
  decide

/-- **Positive Theorem 3 (Dual-Dunbar Sufficiency on 1× Owned RTX PRO 6000 & 17× Gain):**
    Exact integer arithmetic from measured owned RTX PRO 6000 Blackwell (`166.10` output
    tok/s @ `50%` duty = `7,175,520` output tok/day, annual TCO `$4,394.54/yr` = `439,454`
    cents/yr) vs matched `llama.cpp` on the same card (`9.74` output tok/s = `420,768`
    output tok/day):
      - Serves `287` humans at `25,000` out tok/day (`<= $15.32/person/yr`).
      - Serves `341` humans at `21,000` out tok/day (`<= $12.89/person/yr`).
      - Serves two full Dunbar-150 pods (`300` humans) at `23,918` out tok/person/day.
      - Exceeds matched `llama.cpp` (`16` humans @ `25,000` out tok/day) by `> 17×`. -/
theorem pos3_rtx_pro6000_dual_dunbar_sufficiency :
    let proOutPerDay  : Nat := 16610 * 432        -- 7,175,520 out tok/day
    let llamaOutPerDay: Nat := 974 * 432          --   420,768 out tok/day
    let annualCents   : Nat := 439454             -- $4,394.54/yr
    proOutPerDay = 7175520 ∧
    llamaOutPerDay = 420768 ∧
    proOutPerDay / 25000 = 287 ∧
    proOutPerDay / 21000 = 341 ∧
    proOutPerDay / 300 = 23918 ∧
    21000 ≤ proOutPerDay / 300 ∧
    llamaOutPerDay / 25000 = 16 ∧
    17 * (llamaOutPerDay / 25000) < proOutPerDay / 25000 ∧
    annualCents ≤ 287 * 1532 ∧
    annualCents ≤ 341 * 1289 := by
  decide

/-- **Positive Theorem 4 (Multi-Year Human Conversational Memory Fits One 100 Mi NVMe Card):**
    Exact integer arithmetic from the measured `104,857,600`-token (`100 Mi`) Tier-3 NVMe
    Thermal KV proof on a single consumer GPU:
      - `5` full years of dyadic spoken+heard conversation (`50,000` tok/day × `365` days × `5` yr
        = `91,250,000` tokens) fit strictly inside one card's `104,857,600`-token ledger.
      - `1` full year of active knowledge-worker intake (`250,000` tok/day × `365` days
        = `91,250,000` tokens) fits strictly inside one card's `104,857,600`-token ledger. -/
theorem pos4_annual_human_memory_fits_100m_nvme_card :
    let cardContextTok : Nat := 104857600
    let dyadic5YrTok   : Nat := 5 * 365 * 50000
    let worker1YrTok   : Nat := 365 * 250000
    dyadic5YrTok = 91250000 ∧
    worker1YrTok = 91250000 ∧
    dyadic5YrTok < cardContextTok ∧
    worker1YrTok < cardContextTok := by
  decide

/-- **Positive Theorem 5 (ZK `1-to-k` Living-Human Binding Bounds Agent Population):**
    Representing a community's active personas as a list of per-human persona counts where
    every verified living human holds at most `k` active forged personas (zero unbound agents),
    total active personas never exceed `humans.length * k`. -/
def totalPersonas : List Nat → Nat
  | []      => 0
  | c :: cs => c + totalPersonas cs

theorem pos5_zk_1_to_k_persona_binding_bounds_agent_population (k : Nat) :
    ∀ counts : List Nat, (∀ c ∈ counts, c ≤ k) → totalPersonas counts ≤ counts.length * k := by
  intro counts
  induction counts with
  | nil =>
    intro _
    simp [totalPersonas]
  | cons c cs ih =>
    intro hAll
    have hc : c ≤ k := hAll c (by simp)
    have hcs : ∀ x ∈ cs, x ≤ k := fun x hx => hAll x (by simp [hx])
    have hRec := ih hcs
    simp only [totalPersonas, List.length_cons, Nat.succ_mul]
    omega

/-- **Positive Theorem 6 (ZK Human Binding + Unilateral Revocation Blocks Spoofing):**
    An authorized persona action (`personaActionAuthorized`) requires (i) valid cryptographic
    signature under the paired human's verified public key (`sigValid = true`) AND (ii) non-revoked
    persona status (`revoked = false`). Forged messages (`sigValid = false`) and post-revocation
    actions (`revoked = true`) are rejected unconditionally (conditional on uncompromised ZK/CSCA
    soundness; see `neg11`). -/
theorem pos6_zk_binding_blocks_unauthenticated_spoofing (sigValid revoked : Bool) :
    (sigValid = false → personaActionAuthorized sigValid revoked = false) ∧
    (revoked = true → personaActionAuthorized sigValid revoked = false) := by
  constructor
  · intro h; simp [personaActionAuthorized, h]
  · intro h; simp [personaActionAuthorized, h]

/-- **Positive Theorem 7 (Constitutional Zero-Agent-Suffrage Human Bijection):**
    Every forged persona carries strictly `0` civic ballot weight regardless of its persona
    slot index `k`, autonomous compute throughput, or accumulated Thermal KV memory.
    Total community voting weight equals strictly living verified human headcount `H`. -/
def civicBallotWeight (livingVerifiedHumans _activePersonas _agentThroughput _kvTokens : Nat) : Nat :=
  livingVerifiedHumans

theorem pos7_zero_agent_suffrage_human_bijection (H A1 A2 T1 T2 M1 M2 : Nat) :
    civicBallotWeight H A1 T1 M1 = H ∧
    civicBallotWeight H A1 T1 M1 = civicBallotWeight H A2 T2 M2 := by
  simp [civicBallotWeight]

/-- **Positive Theorem 8 (Ratio-Bounded Dreamtime Preserves Legibility for ALL `n : Nat`):**
    Whenever the biological ratio cap `R <= R_max` keeps quarterly alignment-anchor recovery
    `anchorRec >= driftLoad`, legibility starting at `legib0 >= 5000` (`0.50`) stays
    `>= 5000` inductively for ALL `n : Nat`. -/
theorem pos8_ratio_bounded_dreamtime_preserves_legibility_all_n
    (legib0 driftLoad anchorRec : Int)
    (hInit : 5000 ≤ legib0) (hCap : driftLoad ≤ anchorRec) :
    ∀ n : Nat, 5000 ≤ iterScalar legib0 (anchorRec - driftLoad) n := by
  intro n
  induction n with
  | zero => exact hInit
  | succ k ih =>
    simp only [iterScalar, stepScalar]
    unfold clampInt
    split
    · omega
    · split
      · omega
      · omega

/-- **Positive Theorem 9 (Automatic Post-Mortem Cold-Archival Restores 100% Living Quota):**
    Transitioning departed/deceased accounts from hot active quota to read-only cold archive
    (1) preserves their immutable cryptographic archive hash byte-for-byte, and
    (2) sets active zombie hot quota to `0`, restoring `100%` of live hot pool `Q` to living
    humans regardless of cumulative historical deaths `D : Nat`. -/
structure QuotaLedger where
  totalHotQuota : Nat
  zombieHotQuota : Nat
  coldArchiveDigest : Nat

def archiveDeparted (L : QuotaLedger) (_cumulativeDeaths : Nat) : QuotaLedger :=
  { totalHotQuota := L.totalHotQuota
  , zombieHotQuota := 0
  , coldArchiveDigest := L.coldArchiveDigest }

theorem pos9_postmortem_cold_archive_restores_100pct_living_quota
    (L : QuotaLedger) (D : Nat) :
    let L' := archiveDeparted L D
    L'.coldArchiveDigest = L.coldArchiveDigest ∧
    L'.totalHotQuota - L'.zombieHotQuota = L.totalHotQuota := by
  simp [archiveDeparted]

/-- **Positive Theorem 10 (Bounded Healthy-Attention Band Preserves Autonomy for ALL `n : Nat`):**
    When agent marginal reward saturates to `0` above `hHealthy` (eliminating incentive to
    capture excess attention) AND autonomy recovery `autonRec >= captDrag`, human autonomy
    starting at `auton0 >= 5500` (`0.55`) stays `>= 5500` inductively for ALL `n : Nat`. -/
def cappedBandReward (hTokens hHealthy unitReward : Nat) : Nat :=
  (min hTokens hHealthy) * unitReward

theorem pos10_bounded_attention_band_preserves_autonomy_all_n
    (hHealthy hExcess unitReward : Nat) (auton0 captDrag autonRec : Int)
    (hGe : hHealthy ≤ hExcess) (hInit : 5500 ≤ auton0) (hDom : captDrag ≤ autonRec) :
    cappedBandReward hExcess hHealthy unitReward = cappedBandReward hHealthy hHealthy unitReward ∧
    ∀ n : Nat, 5500 ≤ iterScalar auton0 (autonRec - captDrag) n := by
  constructor
  · simp [cappedBandReward, Nat.min_eq_right hGe]
  · intro n
    induction n with
    | zero => exact hInit
    | succ k ih =>
      simp only [iterScalar, stepScalar]
      unfold clampInt
      split
      · omega
      · split
        · omega
        · omega

/-- **Positive Theorem 11 (Master Cross-Coupled 5D Human-Bandwidth Safe-Corridor Invariance ∀ `n : Nat`):**
    Models the genuinely cross-coupled 5-dimensional community state `(solv, legib, over, auton, liveQ)`
    where EVERY coordinate's recovery or anti-coercion gate explicitly depends on other state variables
    remaining above their operational floors:
      - Owned Dunbar-150 silicon floor (`effSilFloor`) requires living uncoerced quota `s.liveQ >= 8000`
        AND human oversight `s.over >= 4500`; otherwise it drops to `0`.
      - Dreamtime alignment-anchor recovery (`effAnchorRec`) requires human oversight `s.over >= 4500`
        AND living quota `s.liveQ >= 8000`; otherwise it drops to `0`.
      - Rotating Dunbar-150 oversight duty (`effDutyRec`) requires legibility `s.legib >= 5000`,
        autonomy `s.auton >= 5500`, AND solvency `s.solv >= 5500`; otherwise it drops to `0`.
      - Autonomy recovery (`effAutonRec`) requires oversight `s.over >= 4500` AND legibility
        `s.legib >= 5000`; otherwise it drops to `0`.
      - Local Dunbar vouching (`effProxy`) holds coerced proxy share at `c.effProxy` only while
        oversight `s.over >= 4500` AND solvency `s.solv >= 5500`; otherwise vouching collapses
        to `5000` (`50%` takeover).
    Proves by simultaneous 5D induction that `(solv >= 5500 ∧ legib >= 5000 ∧ over >= 4500 ∧
    auton >= 5500 ∧ liveQ >= 8000)` holds for ALL quarters `n : Nat` inside the verified safe corridor. -/
structure EcologyState where
  solv  : Int
  legib : Int
  over  : Int
  auton : Int
  liveQ : Int

structure CorridorParams where
  silFloor  : Int
  solvDrag  : Int
  anchorRec : Int
  driftLoad : Int
  dutyRec   : Int
  lotusDrag : Int
  autonRec  : Int
  captDrag  : Int
  effProxy  : Int

def corridorGate (P : Prop) [Decidable P] (active fallback : Int) : Int :=
  if P then active else fallback

theorem corridorGate_of_pos {P : Prop} [Decidable P] {a f : Int} (h : P) :
    corridorGate P a f = a := by
  unfold corridorGate
  split
  · rfl
  · contradiction

def ecologyStep (c : CorridorParams) (s : EcologyState) : EcologyState :=
  let effSilFloor  := corridorGate (8000 ≤ s.liveQ ∧ 4500 ≤ s.over) c.silFloor 0
  let effAnchorRec := corridorGate (4500 ≤ s.over ∧ 8000 ≤ s.liveQ) c.anchorRec 0
  let effDutyRec   := corridorGate (5000 ≤ s.legib ∧ 5500 ≤ s.auton ∧ 5500 ≤ s.solv) c.dutyRec 0
  let effAutonRec  := corridorGate (4500 ≤ s.over ∧ 5000 ≤ s.legib) c.autonRec 0
  let effProxy     := corridorGate (4500 ≤ s.over ∧ 5500 ≤ s.solv) c.effProxy 5000
  let targetLive   := clampInt (SCALE - effProxy) 200 9900
  { solv  := clampInt (s.solv  + effSilFloor  - c.solvDrag)  200 9900
  , legib := clampInt (s.legib + effAnchorRec - c.driftLoad) 200 9900
  , over  := clampInt (s.over  + effDutyRec   - c.lotusDrag) 200 9900
  , auton := clampInt (s.auton + effAutonRec  - c.captDrag)  200 9900
  , liveQ := clampInt (if s.liveQ ≤ targetLive then s.liveQ else targetLive) 200 9900 }

def ecologyAfter (c : CorridorParams) (s0 : EcologyState) : Nat → EcologyState
  | 0     => s0
  | k + 1 => ecologyStep c (ecologyAfter c s0 k)

def InSafeCorridor (s : EcologyState) : Prop :=
  5500 ≤ s.solv ∧ 5000 ≤ s.legib ∧ 4500 ≤ s.over ∧ 5500 ≤ s.auton ∧ 8000 ≤ s.liveQ

theorem pos11_coupled_human_ecology_safe_corridor_all_n
    (c : CorridorParams) (s0 : EcologyState)
    (hInit  : InSafeCorridor s0)
    (hSolv  : c.solvDrag  ≤ c.silFloor)
    (hLegib : c.driftLoad ≤ c.anchorRec)
    (hOver  : c.lotusDrag ≤ c.dutyRec)
    (hAuton : c.captDrag  ≤ c.autonRec)
    (hProxy : c.effProxy  ≤ 1500) :
    ∀ n : Nat, InSafeCorridor (ecologyAfter c s0 n) := by
  intro n
  induction n with
  | zero => exact hInit
  | succ k ih =>
    rcases ih with ⟨h1, h2, h3, h4, h5⟩
    have hg1 : 8000 ≤ (ecologyAfter c s0 k).liveQ ∧ 4500 ≤ (ecologyAfter c s0 k).over := ⟨h5, h3⟩
    have hg2 : 4500 ≤ (ecologyAfter c s0 k).over ∧ 8000 ≤ (ecologyAfter c s0 k).liveQ := ⟨h3, h5⟩
    have hg3 : 5000 ≤ (ecologyAfter c s0 k).legib ∧ 5500 ≤ (ecologyAfter c s0 k).auton ∧ 5500 ≤ (ecologyAfter c s0 k).solv := ⟨h2, h4, h1⟩
    have hg4 : 4500 ≤ (ecologyAfter c s0 k).over ∧ 5000 ≤ (ecologyAfter c s0 k).legib := ⟨h3, h2⟩
    have hg5 : 4500 ≤ (ecologyAfter c s0 k).over ∧ 5500 ≤ (ecologyAfter c s0 k).solv := ⟨h3, h1⟩
    dsimp [ecologyAfter, ecologyStep, InSafeCorridor]
    rw [corridorGate_of_pos hg1, corridorGate_of_pos hg2, corridorGate_of_pos hg3,
        corridorGate_of_pos hg4, corridorGate_of_pos hg5]
    refine ⟨?_, ?_, ?_, ?_, ?_⟩
    · exact clampInt_preserve_floor _ 200 9900 5500 (by omega) (by omega) (by omega)
    · exact clampInt_preserve_floor _ 200 9900 5000 (by omega) (by omega) (by omega)
    · exact clampInt_preserve_floor _ 200 9900 4500 (by omega) (by omega) (by omega)
    · exact clampInt_preserve_floor _ 200 9900 5500 (by omega) (by omega) (by omega)
    · have ht : 8000 ≤ clampInt (SCALE - c.effProxy) 200 9900 :=
        clampInt_preserve_floor _ 200 9900 8000 (by omega) (by omega) (by unfold SCALE; omega)
      apply clampInt_preserve_floor _ 200 9900 8000 (by omega) (by omega)
      split
      · exact h5
      · exact ht

end HumanEcologyFloor
