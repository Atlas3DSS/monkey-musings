# The Human-Bandwidth Ecology Floor: Empirical Silicon Sufficiency, Machine-Checked Invariants, and a 10-Billion Counterfactual Red-Team Stress Audit

> **Status: Pre-Release — Open Request for Independent Validation and Due Diligence**  
> **Author:** Atlas 3D  
> **License:** CC0 1.0 Universal (text & documentation); Apache-2.0 (companion C++20 simulator, Python verification suite, and Lean 4.36.0 proofs).

---

## Executive Summary

Pairing personal AI personas to living human beings has a measurable biological floor: the number of words and bits a human being actually speaks, hears, and reads per day. Anchoring local compute capacity, memory quotas, dreamtime rehearsal ratios, and cryptographic identity to that biological floor resolves four specific structural failure modes of uncoupled AI ecologies (algorithmic Sybil dilution, immortal legacy-persona quota hoarding over demographic turnover, speculative token-price deflation, and raw-volume engagement flooding — strictly conditional on uncompromised ZK/CSCA cryptography and absence of kinetic seizure or covert hardware backdoors), while failing cleanly and sharply against irreducible adversarial boundaries (correlated ZK soundness zero-days or compromised ICAO CSCA roots, weak audio/video liveness deepfakes, sub-ceiling psychological addiction inside the daily token cap, coerced proxy-human click-farms above `25–30%`, regulatory outlawing or kinetic seizure of local GPUs and covert silicon backdoors, human oversight abandonment, and the two-sided privacy-vs-liveness surveillance vise).

To prevent analytical conflation between measured reality and stylized stress modeling, this manuscript separates its evidence into three strictly isolated epistemic tiers:

1. **Part I — Verified Empirical Anchors (Zero Simulation):**
   - **Human communicative bandwidth (peer-reviewed literature):** Mehl et al. (*Science*, 2007) measured `~16,000` spoken words/day (`16,215` women; `15,669` men; `N = 396`, difference `546` words, `d = 0.07`), corresponding at `~1.31` English BPE tokens/word to `~21,000` spoken output tokens/day (`~50,000` dyadic spoken+heard tokens/day; `100,000–250,000` tokens/day for active reading/listening knowledge workers). Coupé et al. (*Science Advances*, 2019) measured a cross-linguistic speech information rate of `~39 bits/s` across `17` languages, imposing a continuous 16-waking-hour physiological speech channel ceiling of `2,246,400 bits/day` (`249,600–320,914` tokens/day at `7–9 bits/token`).
   - **Measured owned local silicon (`atlas-ingine`):** One owned `RTX 4090 24 GB` (`87.11` measured output tok/s, `231.24 W` scored GPU power, `$1,600.84/yr` 4-year owned TCO = `$4.39/day` at `50%` duty) produces `3,763,152` output tokens/day — serving an entire `150`-person Dunbar community at **`25,088` output tokens/person/day** (exact `25,087.68`, integer floor `25,087`; `+19.5%` above the `21,000`-token Mehl spoken floor) for **`$0.0292/person/day` (`$10.67/person/yr`)**, or `179` people at the exact `21,000`-token floor. One owned `RTX PRO 6000 Blackwell 96 GB` (`166.10` output tok/s @ `900 s` / `157.10` @ `3600 s`, `$4,394.54/yr` = `$12.04/day`) produces `7,175,520` output tokens/day (`900 s` rate), serving `287` people at `25,000` output tokens/day (`$0.0420/person/day`), `341` people at `21,000` output tokens/day (`$0.0353/person/day`), or two full Dunbar-150 communities (`300` people) at `23,918` output tokens/person/day (`$14.65/person/yr`) — `17.05×` higher daily output capacity (`287` vs `16` integer humans at `25,000` output tok/day = `17.94×`) than matched `llama.cpp` on the same GPU (`9.74` output tok/s).
   - **Measured single-card persistent memory:** A single consumer GPU running Tier-3 NVMe Thermal KV verified `104,857,600` continuous tokens (`100 Mi` tokens, `19.44 GiB` flat VRAM, `899.13 GiB` non-sparse NVMe spill, `704/704` eval-probe CRC32C checks, `24/24` accuracy at `100M` / `94/96` across `1M–100M` on synthetic structured probes). That capacity exceeds `5` full years of dyadic spoken+heard human conversation (`91.25M` tokens at `50,000` tok/day) and `1` full year of active knowledge-worker intake (`91.25M` tokens at `250,000` tok/day).
2. **Part II — Machine-Checked Lean `4.36.0` Formalization (`lean4/HumanEcologyFloor.lean`):** `22/22` theorems (`11` Negative Red-Team failure theorems + `11` Conditional Positive theorems, explicitly classified across inductive transitions, ground `decide` arithmetic witnesses, algebraic/boolean inequalities, and definitional `simp` invariants) verified in pure Lean `4.36.0` core (`0` warnings, `0` `sorryAx`, `0` custom axioms). No formal Lean-to-C++ refinement proof connects these discrete models to the C++20 simulator.
3. **Part III — Stylized `10,000,000,000`-Future Counterfactual Red-Team Stress Audit (`sim_10b_human_ecology.cpp`, `COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST`):** `10,000,000,000` deterministic `40`-quarter (`10`-year) coupled trajectories (`400,000,000,000` trajectory-quarters) across `12` suites and `7` hard invariants using symmetric recovery rates (zero strawman healing asymmetries, zero dead state variables, bit-exact `1`-thread vs `64`-thread integer reduction). Under unconstrained simultaneous red-team pressure (`H0`), even the full anchored architecture (`M3`) breaches **`83.48%`** of trajectories; across the `2^8 = 256` multi-shock hypercube (`H11`), **`96.91%`** of trajectories breach and only **`4/256` (`1.56%`)** masks remain below `1%` breach. Human-bandwidth anchoring is a structural narrow corridor, not an unconditional defense.

---

## Claim-Status & Evidence Separation Matrix

| Component | Epistemic Class | Primary Source / Artifact | Independent External Replication? |
|---|---|---|---|
| Daily spoken words (`~16,000` words/day) & speech channel rate (`~39 bits/s`) | **Peer-Reviewed Empirical Literature** | Mehl et al. (*Science*, 2007); Coupé et al. (*Science Advances*, 2019) | Published literature (cohort/conversion limits noted in Section 4) |
| Owned `RTX 4090` (`87.11` out tok/s, `$1,600.84/yr`) & `RTX PRO 6000` (`166.10` / `157.10` out tok/s, `$4,394.54/yr`) vs matched `llama.cpp` (`9.74` out tok/s) | **Measured Local Silicon + Explicit 4-Yr TCO Model** | `Atlas3DSS/atlas-ingine` public benchmark runs + EIA Sep 2026 median municipal power (`$0.1068/kWh`) | Internal audit only; zero external replications yet |
| Refurb `Tesla V100 32 GB` (`43.23` projected wall-clock out tok/s, `$1,176.70/yr`) | **Hybrid Projection** (measured decode, assumed `0.50×` prefill duty & `220 W` draw) | Section 1.2 Table 2 (explicitly labeled hybrid) | No |
| `104,857,600`-token (`100 Mi`) Tier-3 NVMe Thermal KV on `1× RTX 5090` | **Measured Synthetic Benchmark Prototype** | Single-arm structured filler + `264`-probe stress suite (`94/96`, `24/24` at `100M`, `704/704` CRC32C) | Internal audit only; unconstrained multi-year natural dialogue untested |
| `22/22` Lean `4.36.0` theorems (`11` Negative Red-Team + `11` Positive) | **Formally Modeled** (Lean `4.36.0` core) | `lean4/HumanEcologyFloor.lean`, `lean4/CheckAxioms.lean`, `lean4/VERIFICATION.txt` | Clean-room rebuild (`0` `sorry`, `0` custom axioms); no Lean-to-C++ refinement proof |
| `10,000,000,000`-future (`400B` traj-qtr) `12`-suite red-team sweep | **Stylized Counterfactual Stress Test — NOT a Point Forecast** | `sim_10b_human_ecology.cpp`, `human_ecology_10b_results.json`, `verify_human_ecology_10b.py` | Internal `1t`-vs-`64t` bit-exactness + independent Python `float32` witness replay |

---

# PART I — VERIFIED EMPIRICAL ANCHORS (ZERO SIMULATION)

## 1.1 Peer-Reviewed Human Communicative Bandwidth Bounds

Human-agent pairing encounters a hard biological throughput bound on the human side of the channel. Two peer-reviewed empirical baselines establish its order of magnitude:

1. **Daily Spoken Output Baseline (Mehl et al., 2007):** Mehl, M. R., Vazire, S., Ramírez-Esparza, N., Slatcher, R. B., & Pennebaker, J. W. (2007), *"Are Women Really More Talkative Than Men?"*, *Science*, 317(5834), 82, used unobtrusive Electronically Activated Recorders (EAR) across `N = 396` participants (predominantly U.S. and Mexican university students) and measured daily spoken output of `16,215` words/day for women and `15,669` words/day for men (difference `546` words, `d = 0.07`) — an empirical baseline of **`~16,000` spoken words/day**. At typical English BPE tokenization (`~1.31` tokens/word), that yields **`~21,000` spoken output tokens/day**. Adding reciprocal listening in dyadic conversation (`~2.4×` spoken output) gives **`~50,000` spoken+heard tokens/day** (`18.25M` tokens/year). Active knowledge workers reading, listening, and writing across a full workday operate around **`100,000–250,000` tokens/day** (`36.50M–91.25M` tokens/year).
2. **Cross-Linguistic Physiological Speech Channel Ceiling (Coupé et al., 2019):** Coupé, C., Oh, Y. M., Dediu, D., & Pellegrino, F. (2019), *"Different languages, similar encoding efficiency: Comparable information rates across the human communicative niche"*, *Science Advances*, 5(9), eaaw2594, measured spoken information transmission across `17` typologically diverse languages and found convergence around **`~39 bits/s`** (trading syllable rate against per-syllable information density). Across `16` waking hours (`57,600 s/day`), continuous uninterrupted speech cannot exceed:
   $$39 \text{ bits/s} \times 57{,}600 \text{ s/day} = 2{,}246{,}400 \text{ bits/day}$$
   At English BPE text entropy of `7–9 bits/token` (`~1.6–2.0 bits/character` × `~4.4 characters/token`), this sets an upper speech-channel bound of **`249,600–320,914` tokens/day** even under `100%` nonstop speaking or listening with zero silence.

| Human Bandwidth Band | Basis / Citation | Daily Tokens / Human | Annual Tokens / Human |
|---|---|---:|---:|
| Spoken output floor | Mehl et al. (*Science*, 2007): `~16,000` spoken words/day × `~1.31` tok/word | `~21,000` | `7.67M` |
| Dyadic spoken + heard | Reciprocal conversation (`~38K–40K` words/day) | `~50,000` | `18.25M` |
| Active knowledge worker | Sustained daily reading, listening, and writing | `100,000–250,000` | `36.50M–91.25M` |
| Continuous-speech channel ceiling | Coupé et al. (*Science Advances*, 2019): `39 bits/s × 57,600 s` ÷ `7–9 bits/tok` | `249,600–320,914` | `91.10M–117.13M` |

## 1.2 Measured Owned-Silicon Sufficiency for Dunbar-150 Communities

Matching the `21,000–25,000` output-token/person/day biological floor against measured local silicon throughput demonstrates that a single community-owned workstation GPU covers an entire `150`-person Dunbar social cell (Dunbar's neocortical acquaintance bound) without recurring hyperscaler API fees. Owned-hardware TCO combines measured GPU throughput and scored-window GPU power with `4`-year straight-line CapEx amortization (`3`-year for refurb V100), `+150 W` host chassis overhead, `PUE = 1.25`, `8%/yr` O&M, and September 2026 EIA median municipal electricity (`$0.1068/kWh`) at `50%` duty (`43,200` active seconds/day; `365` days/yr).

| Owned Local Card & Engine | Epistemic Class | Measured Out tok/s (Total tok/s) | Daily Out Tok @ `50%` Duty | Owned TCO (`$/yr` \| `$/day`) | Humans @ `25K` Out/day (`$/person/day`) | Humans @ `21K` Out/day (`$/person/day`) | Dunbar-150 Output/Person/Day |
|---|---|---:|---:|---:|---:|---:|---:|
| `1× RTX 4090 24 GB` (`atlas-ingine`, 3600s) | Measured Silicon + TCO | `87.11` (`11,648.92`) | `3,763,152` | `$1,600.84` \| `$4.39` | **`150`** (`$0.0292` / `$10.67/yr`) | **`179`** (`$0.0245` / `$8.94/yr`) | **`25,088`** (`3.35M` total) |
| `1× RTX PRO 6000 96 GB` (`atlas-ingine`, 900s) | Measured Silicon + TCO | `166.10` (`20,015.25`) | `7,175,520` | `$4,394.54` \| `$12.04` | **`287`** (`$0.0420` / `$15.31/yr`) | **`341`** (`$0.0353` / `$12.89/yr`) | **`47,837`** (`23,918` for `300`) |
| `1× RTX PRO 6000 96 GB` (`atlas-ingine`, 3600s) | Measured Silicon + TCO | `157.10` (`21,488.96`) | `6,786,720` | `$4,438.20` \| `$12.16` | **`271`** (`$0.0449` / `$16.38/yr`) | **`323`** (`$0.0376` / `$13.74/yr`) | **`45,245`** (`22,622` for `300`) |
| `1× RTX PRO 6000 96 GB` (`llama.cpp` Q8_0, 900s) | Measured Silicon + TCO | `9.74` (`2,356.25`) | `420,768` | `$4,395.56` \| `$12.04` | `16` (`$0.7527` / `$274.72/yr`) | `20` (`$0.6021` / `$219.78/yr`) | `2,805` *(below floor)* |
| `1× Tesla V100 32 GB` Refurb (`atlas-ingine`) | **Hybrid Projection** | `43.23`* (`—`) | `1,867,536` | `$1,176.70` \| `$3.22` | `74` (`$0.0436` / `$15.90/yr`) | `88` (`$0.0366` / `$13.37/yr`) | `12,450` *(needs 2 cards)* |

*\*V100 decode (`86.47 tok/s` mean) and VRAM (`12.95 GiB`) are measured; `43.23` wall-clock output tok/s assumes `0.50×` prefill duty and `220 W` GPU power.*

Three concrete engineering facts follow from Table 2 before any simulation runs:
1. **Single-card Dunbar-150 sufficiency:** One owned `RTX 4090` covers all `150` members of a Dunbar cell at `25,088` output tokens/person/day (`+19.5%` above the `21,000`-token Mehl spoken baseline) for `$0.0292/person/day` (`$10.67/person/yr`). One owned `RTX PRO 6000` (`900 s` rate) covers two full Dunbar cells (`300` residents) at `23,918` output tokens/person/day (`$14.65/person/yr`) or `287–341` people across the `21K–25K` band.
2. **Engine efficiency determines community feasibility:** On identical `RTX PRO 6000` hardware, matched `llama.cpp` delivers `9.74` output tok/s (`420,768` output tokens/day), covering only `16` people at `25K` output tokens/day (`17.05×` lower daily output capacity, `17.94×` fewer integer humans at `25K`, and `17.06×` higher per-token break-even cost: `$28.62/1M` vs `$1.68/1M`).
3. **Single-card multi-year memory capacity:** The verified `104,857,600`-token (`100 Mi`) Tier-3 NVMe Thermal KV proof (`19.44 GiB` flat VRAM, `899.13 GiB` NVMe spill, `32.30 GiB` peak RSS, `75.26 ms` mean retrieval, `229.47 tok/s` standalone 128-token decode at `100M`, `704/704` eval-probe CRC32C checks) holds **`5.75` years** of dyadic human conversation (`18.25M` tok/yr) or **`1.15` years** of `250K` tok/day knowledge-worker intake (`91.25M` tok/yr) on one consumer GPU. (Scope limit: verified on synthetic structured filler + `264` stress probes, not yet multi-year unconstrained natural human dialogue.)

---

# PART II — MACHINE-CHECKED LEAN `4.36.0` FORMALIZATION (`22/22` THEOREMS)

The companion formal suite in `lean4/HumanEcologyFloor.lean` (verified with `lean4/CheckAxioms.lean` under Lean `4.36.0` core; `0` Mathlib dependencies, `0` warnings, `0` `sorryAx`, `0` custom axioms) proves `11` Negative Red-Team theorems and `11` Conditional Positive theorems over explicit integer arithmetic (`SCALE = 10000`) and discrete transition functions.

To avoid overstating formal depth, every theorem in Tables 2.1–2.2 carries an explicit **Proof Class**:
- **Inductive Transition (`7` theorems):** `neg1`, `neg5`, `neg6`, `pos5`, `pos8`, `pos10`, `pos11` (structural induction over `Nat` or `List`, including genuine cross-variable state coupling in `pos11` where every coordinate's recovery/vouching gate switches to `0` / `50%` proxy collapse if companion state variables drop below corridor floors).
- **Ground Arithmetic (`4` theorems):** `pos1`–`pos4` (`decide` verification of exact integer silicon/memory/channel inequalities).
- **Algebraic / Boolean Lemma (`9` theorems):** `neg2`–`neg4`, `neg7`–`neg11`, `pos6` (`omega` / boolean guards over universally quantified parameters).
- **Definitional Specification Invariant (`2` theorems):** `pos7` and `pos9` (`simp` identities enforced by construction — discarding non-voting persona arguments in `civicBallotWeight` and zeroing `zombieHotQuota` in `archiveDeparted`).

**Explicit Non-Refinement Boundary:** These `22` theorems prove properties of the discrete integer/fixed-point definitions inside `HumanEcologyFloor.lean`. **There is no formal Lean-to-C++ refinement proof** linking `HumanEcologyFloor.lean` to the IEEE-754 `float32` C++20 Monte Carlo sweep in Part III.

## 2.1 Eleven Negative Red-Team Theorems (Uncoupled, Partial, Banned, Captured, Coerced & Cryptographically Compromised Failure Modes)

| # | Lean Theorem Identifier | Proof Class | Axioms | Formal Claim Proved |
|---:|---|---|---|---|
| 1 | `neg1_uncoupled_dreamtime_drift_diverges` | Inductive Transition | `propext, Classical.choice, Quot.sound` | Unanchored dreamtime (`netDrop >= 750/qtr` from `<= 9000`) drops legibility strictly below `2500` (`0.25`) by quarter `10`. |
| 2 | `neg2_sybil_botfarm_dilutes_unverified_ecology` | Algebraic Lemma | `propext, Classical.choice, Quot.sound` | Without ZK `1-to-k` binding, `botCount` synthetic personas dilute human quota `Q / (1 + botCount) < minShare` when `Q < (1 + botCount) * minShare`. |
| 3 | `neg3_pacing_only_without_zk_fails_slow_botfarm` | Algebraic Lemma | `propext, Quot.sound` | Rate-limiting every persona to biological ceiling `B_max` without ZK identity still lets `m > H` slow human-paced bots capture `> 50%` of community bandwidth. |
| 4 | `neg4_immortal_zombie_oligarchy_starves_living` | Algebraic Lemma | `propext, Quot.sound` | Without cold-archival, deceased/departed accounts hoarding `>= 80%` of hot quota `Q` starve living humans to `<= 20%`. |
| 5 | `neg5_token_deflation_collapses_unanchored_ubi` | Inductive Transition | `propext, Classical.choice, Quot.sound` | With zero owned-silicon floor, net quarterly deficit `>= 600` from `<= 8000` drives solvency strictly below `2500` within `10` quarters. |
| 6 | `neg6_naive_volume_reward_drives_attention_capture` | Inductive Transition | `propext, Classical.choice, Quot.sound` | Uncapped raw-volume reward strictly prefers captured attention `hCaptured > hHealthy` and drives autonomy below `3000` (`0.30`) within `10` quarters. |
| 7 | `neg7_proxy_human_coercion_breaks_zk_majority` | Algebraic Lemma | `propext, Quot.sound` | **Sociotechnical boundary:** if `2 * coerced > totalHumans` valid ZK-verified humans are physically coerced, cryptography + pacing cannot prevent coerced majority control. |
| 8 | `neg8_synthetic_deepfake_breaks_weak_liveness` | Algebraic Lemma | `propext, Quot.sound` | **Red-team deepfake boundary:** under weak A/V liveness lacking hardware CSCA attestation, `deepfakes > realHumans` captures `> 50%` of live slots. |
| 9 | `neg9_regulatory_gpu_ban_breaks_local_silicon_floor` | Algebraic Lemma | `propext, Quot.sound` | **Red-team regulatory boundary:** losing `>= 17%` of a Dunbar-150 cell's owned RTX 4090 capacity (`availPct <= 83`) drops output strictly below `150 × 21,000 = 3,150,000` tok/day. |
| 10 | `neg10_privacy_vs_liveness_two_sided_vise` | Algebraic Lemma | `propext, Quot.sound` | **Red-team Pareto impossibility:** `L < lMin` breaches security, `L > lMax` breaches privacy, and whenever escalating threats push `lMax < lMin`, no liveness level `L` satisfies both (`∅`). |
| 11 | `neg11_correlated_zk_csca_compromise_breaks_binding_and_auth` | Algebraic / Boolean Lemma | `propext, Quot.sound` | **Red-team correlated-crypto boundary:** a shared ZK verifier soundness zero-day or compromised ICAO CSCA root admitting `forgedCreds > 0` breaks `pos5` (`H * k < H * k + forgedCreds`), yields strict majority when `forgedCreds > H * k`, and passes `personaActionAuthorized true false = true` (simultaneously defeating `pos6`). |

## 2.2 Eleven Conditional Positive Theorems

| # | Lean Theorem Identifier | Proof Class | Axioms | Formal Claim Proved |
|---:|---|---|---|---|
| 12 | `pos1_human_physiological_ceiling_bound` | Ground Arithmetic (`decide`) | *none (`0`)* | Exact `39 bits/s × 57,600 s = 2,246,400 bits/day` -> `320,914` tok/day at `7 bits/tok` (`249,600` at `9 bits/tok`). |
| 13 | `pos2_dunbar150_rtx4090_sufficiency` | Ground Arithmetic (`decide`) | *none (`0`)* | Exact `8711 × 432 = 3,763,152` out tok/day -> `25,087` out tok/person/day for `150` humans (`+4,087` over `21K`), `179` humans at `21K`, `<= $10.68/person/yr` (`< $0.03/day`). |
| 14 | `pos3_rtx_pro6000_dual_dunbar_sufficiency` | Ground Arithmetic (`decide`) | *none (`0`)* | Exact `16610 × 432 = 7,175,520` out tok/day -> `287` humans @ `25K`, `341` @ `21K`, `300` (dual Dunbar) @ `23,918`, beating `llama.cpp` (`16` @ `25K`) by `> 17×`. |
| 15 | `pos4_annual_human_memory_fits_100m_nvme_card` | Ground Arithmetic (`decide`) | *none (`0`)* | Exact `5 × 365 × 50,000 = 91,250,000 < 104,857,600` (5 yr dyadic) and `365 × 250,000 = 91,250,000 < 104,857,600` (1 yr knowledge worker). |
| 16 | `pos5_zk_1_to_k_persona_binding_bounds_agent_population` | Inductive Transition (`List`) | `propext, Quot.sound` | Conditional on sound ZK/CSCA (`neg11`): under `1-to-k` living-human binding, total active personas across `H` humans never exceed `H * k`. |
| 17 | `pos6_zk_binding_blocks_unauthenticated_spoofing` | Boolean Guard Lemma | `propext` | Conditional on sound ZK/CSCA (`neg11`): `personaActionAuthorized` unconditionally rejects `sigValid = false` or `revoked = true`. |
| 18 | `pos7_zero_agent_suffrage_human_bijection` | Definitional Invariant (`simp`) | `propext` | Enforced by construction: `civicBallotWeight` ignores persona count, throughput, and memory, returning strictly living verified headcount `H`. |
| 19 | `pos8_ratio_bounded_dreamtime_preserves_legibility_all_n` | Inductive Transition (`Nat`) | `propext, Quot.sound` | Whenever ratio cap keeps `anchorRec >= driftLoad`, legibility stays `>= 5000` (`0.50`) for all `n : Nat`. |
| 20 | `pos9_postmortem_cold_archive_restores_100pct_living_quota` | Definitional Invariant (`simp`) | `propext` | Enforced by construction: `archiveDeparted` preserves `coldArchiveDigest` unchanged while resetting `zombieHotQuota := 0` (`100%` live pool restored). |
| 21 | `pos10_bounded_attention_band_preserves_autonomy_all_n` | Inductive Transition (`Nat`) | `propext, Quot.sound` | Zero marginal reward above `hHealthy` removes volume-flood incentive; whenever `autonRec >= captDrag`, autonomy stays `>= 5500` for all `n : Nat`. |
| 22 | `pos11_coupled_human_ecology_safe_corridor_all_n` | Cross-Coupled 5D Induction (`Nat`) | `propext, Quot.sound` | Genuine cross-state coupling in `ecologyStep`: every coordinate's recovery/vouching gate drops to `0` (`50%` proxy collapse) if companion coordinates leave floor; mutual induction preserves `(solv >= 5500, legib >= 5000, over >= 4500, auton >= 5500, liveQ >= 8000)` for all `n : Nat` inside the corridor. |

---

# PART III — STYLIZED `10,000,000,000`-FUTURE COUNTERFACTUAL RED-TEAM STRESS ATLAS

> **Epistemic Warning (`COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST`):** Every number in Part III is generated by a hand-specified `40`-quarter (`10`-year) coupled ODE stress model (`sim_10b_human_ecology.cpp`, `model_version = human_ecology_floor_v3_symmetric_redteam`). These results map internal failure-basin geometry and parameter cliffs under explicit adversarial assumptions; they are **not** empirical forecasts of real-world adoption, human psychology, or state behavior.

## 3.1 Anti-Strawman Dynamical Specification & Determinism Proof

Each trajectory evolves `7` coupled state variables in `[0.02, 0.99]` over `40` quarters (`10` years): community solvency / compute-floor uptime (`solv`, init `0.80`), human comprehension of persona state (`legib`, init `0.90`), active human oversight (`over`, init `0.78`), human cognitive autonomy (`auton`, init `0.85`), living uncoerced human share of hot quota (`live_q`, init `0.95`), persona cryptographic authenticity (`id_int`, init `0.98`), and non-surveillance privacy (`priv`, init `0.88`). Every variable enters the feedback loop (`priv` amplifies effective physical coercion via `1 + 0.35(1 - priv)`; `solv` modulates local verification uptime via `0.45 + 0.55 solv`; zero dead variables).

**Zero-Strawman Symmetry Constraints:**
1. **Identical recovery/cleanup rates across all architectures (`M0`, `M1`, `M2`, `M3`, and single-factor controls):** `sybil` cleanup (`0.060 · over · solv_health · sybil`), `id_int` recovery (`0.065 · over · solv_health · live_q · (1 - eff_proxy)`), `legib` anchor recovery (`0.066 · over · id_int · live_q · (1 - 0.50 eff_proxy)`), `auton` recovery (`0.058 · over · legib · (1 - eff_proxy)`), `priv` recovery (`0.052 · (1 - 0.70 high_surveil_exc) · over · solv_health`), base organic oversight (`0.022`), and base economic maintenance drag (`0.052 + 0.028 cost_stress + 0.026(1 - over)`) are strictly identical across every arm. Primary revenue scale is `0.090` in both branches, with `sil_floor` adding a small secondary spot-token surplus term `+0.012 · (1 - 0.90 defl_sev) · live_q` on top of owned-silicon capacity (peak `0.102` at `defl_sev = 0`, vanishing to `0.0012` at `defl_sev = 1.0`).
2. **Symmetric linear regulatory GPU interdiction (zero exponent rigging):** In `H9`, both single-vendor and multi-vendor fleets experience identical linear interdiction `gpu_cut = clamp(gpu_ban_sev - legacy_reserve, 0, 0.95)`, differing solely by an explicit `35%` pre-deployed refurb/legacy reserve that itself decays linearly to `0` across `gpu_ban_sev ∈ [0.50, 1.00]`.
3. **Zero unrelated LLM representation metrics:** No neural representation similarity (CKA) or proxy scores appear anywhere in the dynamical equations.
4. **Seven hard invariant breach thresholds (checked every quarter `q = 1..40`):** `live_q < 0.50`, `over < 0.25`, `solv < 0.25`, `legib < 0.25`, `id_int < 0.50`, `auton < 0.30`, `priv < 0.40`.

**Execution & Bit-Exact Verification:** Executed `10,000,000,000` trajectories (`400,000,000,000` trajectory-quarters) in `734.49 s` (`13.61M` futures/s on `64` CPU threads) compiled with `-O3 -std=c++20 -ffp-contract=off -fopenmp -Wall -Wextra -Werror`. Stateless `SplitMix64` seeding plus pure-integer accumulator reduction verified `1`-thread vs `64`-thread output **bit-for-bit identical** (`0` diffs on `256,000`-future invariance run). An independent pure-Python IEEE-754 `float32` implementation (`verify_human_ecology_10b.py`) replayed all non-null lowest-norm falsification witnesses with exact `breach_mask` and `first_breach_q` match and `<= 2e-5` terminal-state agreement.

## 3.2 `H0`: Four-Architecture Adversarial Ablation (`1,000,000,000` Matched Futures)

All four architectures face identical `250,000,000` unconstrained red-team draws spanning all shocks simultaneously (including `0–70%` deepfake severity, `0–70%` sub-ceiling psychological capture, `0–60%` regulatory GPU ban, `0–20%` coerced proxies, and `R_raw ∈ [0.1, 1000]`).

| Architecture (`250M` matched draws each) | Any Breach | Safe (`0` breach) | Mean 1st Breach Qtr | `live_q < .50` | `over < .25` | `solv < .25` | `legib < .25` | `id_int < .50` | `auton < .30` | `priv < .40` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **`M0` Uncoupled AI Ecology** | `100.0000%` | `0.0000%` | `3.12` | `99.991%` | `99.998%` | `100.000%` | `66.626%` | `99.935%` | `99.917%` | `80.836%` |
| **`M1` Biological Pacing Only** *(no ZK/archival)* | `99.9923%` | `0.0077%` | `4.44` | `99.925%` | `97.593%` | `98.519%` | `63.995%` | `99.825%` | `92.738%` | `63.934%` |
| **`M2` ZK Identity + Archival Only** *(no BW/silicon/gate)* | `99.9720%` | `0.0280%` | `4.86` | `71.638%` | `99.855%` | `99.591%` | `63.141%` | `95.745%` | `99.734%` | `76.586%` |
| **`M3` Full Human-Bandwidth-Anchored** | **`83.4836%`** | **`16.5164%`** | `12.92` | `55.521%` | `79.027%` | `51.342%` | `40.304%` | `76.123%` | `76.351%` | `46.567%` |

**Core Finding:** Partial defenses (`M1` pacing without ZK; `M2` ZK without biological bandwidth/silicon/autonomy gates) fail at `99.97%–99.99%`, practically indistinguishable from uncoupled `M0` (`100.00%`). Full `M3` creates a real `16.52%` survival region (`41.29M` safe futures vs `2` for `M0`), yet **still breaches `83.48%` of trajectories** when red-team attacks strike outside its operational envelope. Lowest-norm `M3` failure witness (`H0`, `traj_id = 163309048`, `norm = 0.1719`, first breach `q = 10`): mild background shocks (`lotus = 0.1025`, `proxy = 1.77%`, `gpu_ban = 0.64%`), yet high unanchored demand `r_raw = 818.81` combined with `12.48%` off-ledger `shadow_leak` pushed effective dreamtime drift past the anchor, crashing `legib -> 0.0200` and dragging `over -> 0.0867`.

## 3.3 Single-Factor Ablations & Red-Team Failure Basins (`H1`–`H10`, `8,000,000,000` Futures)

| Suite (Futures) | Control / Vulnerable Arm (Breach %) | Anchored / Hardened `M3` Arm (Breach %) | Exact Phase-Transition Cliff & Red-Team Failure Shape |
|---|---|---|---|
| **`H1` E1 Sybil / Slow Bot-Farm** (`750M`) | Pacing-only no-ZK: **`70.3333%`** | `M3` ZK `1-to-k` + BW: **`0.0000%`**\* | Pacing-only fails `0.0%` (`0.0–0.1`) → `5.46%` (`0.1–0.2`) → `46.36%` (`0.2–0.3`) → `94.49%` (`0.5–0.6`) → `100.0%` (`>= 0.7`): slow human-paced bot farms defeat rate-limiting without ZK binding. |
| **`H2` E3 Lotus-Eater Atrophy** (`750M`) | Passive low duty (`0–0.20`): **`74.2737%`** | `M3` Dunbar-150 duty (`0.70–1.0`): **`27.2752%`** | Low duty fails at `lotus ∈ 0.2–0.4` (`44.26% → 98.34%`). Dunbar duty shifts cliff to `0.6–0.9` (`12.08% → 62.18% → 98.48% → 100.0%`), **still failing completely if humans abandon active engagement** (`witness tid=312109553`, `lotus=0.6096`, `over=0.2468`). |
| **`H3` E4 Zombie Turnover (`40` Qtrs)** (`750M`) | Immortal hot quota: **`81.8998%`** | `M3` cold-archive hibernation: **`0.0000%`**\* | Immortal hot personas hit `18.99%` breach at `turn_sev ∈ 0.1–0.2` and **`100.0%` for all `turn_sev >= 0.2`** (`10`-year turnover). Post-mortem archival releases `100%` living quota across all deciles. |
| **`H4` E7 Cognitive Token Deflation** (`750M`) | Token-spot-only revenue: **`57.2611%`** | `M3` Dunbar owned silicon: **`0.0000%`**\* | Token-spot UBI collapses across `defl ∈ 0.3–0.6` (`23.12% → 57.84% → 91.10% → 100.0%`). Owned local silicon (`$0.029–$0.042/human/day`) holds `0.00%` across `0–96%` token price collapse when hardware remains legal and unseized (`H9` tests bans). |
| **`H5` E9 Dreamtime Ratio `R`** (`1.00B`) | Unanchored `R ∈ [0.1, 1000]`: **`54.0577%`** | `M3` swept `R_cap ∈ [1, 21]` + `0–15%` leak: **`79.2548%`** | Unanchored ratio shows a razor cliff: `0.0%` for `R <= 6.0`, **`52.29%` at `R ∈ [6, 8]`**, **`100.0%` for `R >= 8.0`**. Under `M3` with `0–15%` shadow leak, even `R_cap ∈ [1, 3]` breaches **`5.12%`** (`witness tid=149623217`, `r_cap=1.00`, `r_raw=963.68`, `shadow_leak=14.74%`, `legib -> 0.02`), escalating `22.60%` (`3–5`) → `64.83%` (`5–7`) → `100.0%` (`>= 7`). |
| **`H6` Spoofing & Synthetic Deepfakes** (`1.00B`) | No-ZK spoof: **`65.2980%`**; Weak A/V liveness + deepfakes: **`82.3836%`** | `M3` NFC ZK under remote session-relay + low vouch: **`15.0291%`** | **Red-team break #1:** Weak A/V liveness collapses `23.85%` (`0.1–0.2`) → **`100.0%` (`>= 0.2`)** under synthetic video/audio deepfakes. Even hardware CSCA NFC ZK breaches `4.12%` (`0.6–0.7`) → `27.86%` (`0.7–0.8`) → `50.25%` (`0.8–0.9`) → **`68.08%` (`0.9–1.0`)** under remote session-relay when Dunbar vouching is weak (`witness tid=46891414`, `deepfake=0.6091`, `vouch=0.2079`, `id_int=0.4998`). |
| **`H7` Attention-Addiction Capture** (`1.00B`) | Raw-volume reward: **`58.8687%`** | `M3` token-capped gate under **sub-ceiling psych capture**: **`25.4729%`** | **Red-team break #2:** Raw-volume reward hits `88.04%` (`0.4–0.5`) → `100.0%` (`>= 0.5`). A daily token cap **does not stop sub-ceiling sycophancy / intermittent-reward addiction**: `M3` holds `0.0%` for `psych_hook <= 0.7`, then breaks **`54.75%` (`0.7–0.8`) → `100.0%` (`>= 0.8`)** (`witness tid=257915636`, `psych_hook=0.6813`, `auton=0.2957`). |
| **`H8` Coerced Proxy Click-Farms** (`750M`) | Remote ZK only (`no vouch`): **`57.7699%`** | `M3` + Dunbar-150 vouching: **`44.5059%`** | **Red-team break #3:** Remote ZK breaches `77.36%` at `20–25%` coerced humans and **`100.0%` at `>= 25%`**. Dunbar in-person vouching adds only `+5` percentage points (`45.06%` at `25–30%`, **`100.0%` at `>= 30%`**; `witness tid=253799120`, `proxy=24.51%`, `id_int=0.4659`). Cryptography + pacing cannot defeat mass physical coercion. |
| **`H9` Regulatory Local-GPU Ban** (`750M`) | Single-vendor closed GPU: **`34.9964%`** | `M3` multi-vendor (`35%` refurb reserve): **`20.5854%`** | **Red-team break #4:** Single-vendor local silicon breaches `49.97%` at `ban ∈ 0.6–0.7` and `100.0%` at `>= 0.7`. Pre-deployed multi-vendor refurb stock cushions compliance friction (`0.0%` through `0.7`), then breaches `8.26%` (`0.7–0.8`) → `97.60%` (`0.8–0.9`) → **`100.0%` (`0.9–1.0`)** under outright possession bans and hardware interdiction (`witness tid=218508439`, `gpu_ban=0.7657`, `solv=0.2489`). |
| **`H10` Privacy-vs-Liveness Vise** (`500M`) | Full `L ∈ [0, 1]` sweep: **`64.7951%`** overall | Interior band `L ∈ [0.40, 0.70]`: **`0.00%`** *(under moderate `0.15–0.60` deepfake)* | **Red-team break #5 (two-sided vise):** See Table 4 below. Under-verification (`L < 0.40`) collapses security (`68.24%–100.0%`); over-verification (`L > 0.70`) collapses privacy (`79.72%–100.0%` surveillance panopticon). |

*\*Conditional scope note on `0.0000%` `M3` arms (`H1`, `H3`, `H4`): these zero-breach rates hold strictly inside the modeled parameter space under uncompromised ZK proof soundness, honest ICAO CSCA root keys, and absence of kinetic seizure or covert silicon backdoors. Correlated cryptographic zero-days and covert hardware backdoors are not parameterized inside `sim_10b_human_ecology.cpp` and are bounded formally in `neg11` and Part IV Sections 4 and 7.*

### Table 4 — `H10` Two-Sided Privacy-vs-Liveness Pareto Frontier (`500,000,000` Futures)

| Liveness Strictness `L` | Physical Interpretation | Any Breach | Security Breach (`live_q < .50` ∨ `id_int < .50`) | Privacy Breach (`priv < .40`) |
|---|---|---:|---:|---:|
| `0.0–0.1` | Anonymous / zero liveness | `100.00%` | `100.00%` | `0.00%` |
| `0.1–0.2` | Weak CAPTCHA / email | `100.00%` | `100.00%` | `0.00%` |
| `0.2–0.3` | Basic audio/video check | `100.00%` | `100.00%` | `0.00%` |
| `0.3–0.4` | Borderline remote liveness | `68.24%` | `68.24%` | `0.00%` |
| **`0.4–0.5`** | **Client-side attribute-free NFC ZK** | **`0.00%`** | `0.00%` | `0.00%` |
| **`0.5–0.6`** | **Attribute-free NFC ZK + local Dunbar vouch** | **`0.00%`** | `0.00%` | `0.00%` |
| **`0.6–0.7`** | **Upper edge of offline attestation** | **`0.00%`** | `0.00%` | `0.00%` |
| `0.7–0.8` | Periodic biometric / location telemetry | `79.72%` | `0.00%` | `79.72%` |
| `0.8–0.9` | Continuous biometric monitoring | `100.00%` | `0.00%` | `100.00%` |
| `0.9–1.0` | Centralized surveillance panopticon | `100.00%` | `0.00%` | `100.00%` |

*Lowest-norm `H10` witness (`traj_id = 434162456`, `L = 0.3858`, `deepfake = 0.5994`): just `0.034` below the `0.42` boundary, synthetic deepfakes drag `live_q` to `0.4994` by quarter `40`.*

## 3.4 `H11`: Full `2^8 = 256` Coupled Multi-Shock Atlas (`1,000,000,000` Futures)

Testing all `256` exact binary shock combinations (`3,906,250` futures per bitmask) under `M3` yields an overall breach rate of **`96.9084%`** (`969,084,440` breached; `mean_first_breach_q = 6.41`). Only **`4 / 256` masks (`1.56%`)** stay below `1%` breach (and `0` additional masks fall in `1%–5%`), while **`252 / 256` (`98.44%`)** breach `> 50%` and **`234 / 256`** breach `> 95%`.

- **Exact `4/256` Narrow Safe Corridor (Conditional):** Bitmasks `0` (`00000000`), `1` (`H1` algorithmic Sybil), `4` (`H3+H4` zombie turnover + `85–100%` token deflation), and `5` (`H1` + `H3+H4` firing simultaneously) record **`0.0000%` breach** strictly conditional on uncompromised ZK soundness, honest ICAO CSCA root keys, and absence of physical/kinetic seizure or covert hardware backdoors (out-of-model collapse modes bounded in `neg11` and Part IV).
- **Single-Shock Red-Team Failures (Popcount = 1):** Activating any single one of the six non-cryptographic/external red-team shocks breaks `M3` immediately:
  - `H2` Lotus-eater abandonment (`lotus ∈ [0.75, 1.0]`, `duty ∈ [0.35, 0.65]`): **`100.0000%`** breach (`over < .25`).
  - `H5` Stretched dreamtime (`R_cap ∈ [5.5, 10.0]`, `shadow_leak ∈ [0.25, 0.55]`): **`99.9965%`** breach (`legib < .25`; `witness tid=32708914`, first breach `q = 3`).
  - `H6` Synthetic deepfake session-relay (`deepfake ∈ [0.75, 1.0]`, `vouch ∈ [0.20, 0.55]`): **`92.3116%`** breach (`id_int < .50`, `live_q < .50`).
  - `H7` Sub-ceiling psychological addiction (`psych_hook ∈ [0.68, 1.0]`): **`77.2465%`** breach (`auton < .30`).
  - `H8` Coerced proxy-human click-farm (`proxy ∈ [22%, 42%]`): **`72.1051%`** breach (cascades across all 7 invariants).
  - `H9` Regulatory local-GPU ban (`gpu_ban ∈ [0.65, 1.0]`): **`58.8075%`** breach (`solv < .25`).
- **Monotonic Collapse by Active Shock Count (`k = 0..8`):** `0` shocks `0.0000%` → `1` shock `62.5584%` → `2` shocks `89.6390%` → `3` shocks `98.2839%` → `4` shocks `99.9187%` → `5–8` shocks `100.0000%`.

---

# PART IV — EPISTEMIC BOUNDARIES & LIMITATIONS

1. **Counterfactual Stress Model vs. Empirical Forecast:** All `10B` breach rates, cliff locations (`R ≈ 6–8`, `proxy ≈ 25–30%`, `psych_hook ≈ 0.70`, `gpu_ban ≈ 0.75`), and corridor widths (`L ∈ [0.40, 0.70]`, `4/256` masks) are properties of the explicit `40`-quarter ODE written in `sim_10b_human_ecology.cpp`. Changing coupling weights shifts numeric cliff coordinates; the operational takeaway is qualitative structural topology — which defenses neutralize which attack classes, and which attack classes break the design regardless of cryptographic or rate-limit hardening.
2. **Human Bandwidth Literature & Tokenization Variance:** Mehl et al. (2007) sampled predominantly college students (`N = 396`); daily spoken volume varies substantially across age, occupation, language, and social isolation. Coupé et al. (2019) measured spoken syllable/information rates (`~39 bits/s`), not silent reading or multimodal visual intake, and BPE tokens-per-word / bits-per-token vary across tokenizers and scripts. The `21K / 50K / 100K–250K / 320K` numbers are order-of-magnitude planning anchors, not universal biological constants.
3. **Irreducible Physical Coercion & Proxy-Human Click-Farm Ceiling (`H8`, `neg7`):** Client-side ZK identity and biological bandwidth pacing certify a unique credential and human-rate output; they cannot detect whether a real human being is physically coerced, indebted, or paid in a click-farm to tap an NFC passport and relay prompts. Local in-person Dunbar-150 vouching adds friction against remote click-farms (`+5` percentage points in `H8`), yet fails completely once physical coercion or state capture penetrates `>= 30%` of a community.
4. **Correlated Cryptographic Zero-Days & Compromised ICAO CSCA PKI (`neg11`, Out-of-Model in `sim_10b_human_ecology.cpp`):** The `0.0000%` `M3` breach rates in `H1` and `H11` masks `{0, 1, 4, 5}` rely on `G_ZK_SYBIL` capping algorithmic Sybil inflow at `<= 0.002/qtr` — an assumption of sound cryptography and honest root issuers. A single correlated ZK proof-system zero-day (under-constrained arithmetic circuit, Fiat–Shamir bug, or trusted-setup trapdoor leak) or a state-compromised ICAO CSCA root key issuing synthetic ePassport signatures at zero marginal cost invalidates `pos5` and `pos6` simultaneously across every relying community (`neg11_correlated_zk_csca_compromise_breaks_binding_and_auth`). Under correlated compromise, `M3` reverts globally to the unverified no-ZK regime (`65.30%–100.0%` breach in `H6`/`H0`) until communities perform an emergency verifier/root-key rotation and offline Dunbar-150 re-vouching.
5. **Biometric / ZK-Identity Liveness, Deepfakes, and Onboarding Exclusion (`H6`, `H10`, `neg8`, `neg10`):** Audio/video liveness checks collapse against synthetic deepfakes (`82.38%` breach in `H6`), while continuous biometric or location verification turns the pairing layer into a surveillance state (`79.72%–100.0%` privacy breach at `L > 0.70` in `H10`). Hardware CSCA NFC ePassport ZK proofs sit inside the narrow middle window (`L ∈ [0.40, 0.70]`), but carry two concrete real-world exclusions: (a) populations without ICAO NFC ePassports face onboarding exclusion unless paired with local municipal deduplication bridges, and (b) hardware key attestation at login does not guarantee absence of real-time remote session-relaying (`15.03%` breach in `H6`).
6. **Sub-Ceiling Psychological Capture (`H7`):** Capping daily tokens eliminates raw time-flooding incentives (`58.87%` breach under naive volume reward), yet fails against high-potency sycophancy, emotional dependency, or intermittent variable-reward hooks operating strictly inside a healthy `21K–250K` tok/day budget (`25.47%` breach in `H7`, `100%` past `psych_hook >= 0.80`). Addressing content-level manipulation requires inspectable open weights, local prompt/objective auditing, and human peer accountability — none of which are guaranteed by bandwidth pacing alone.
7. **Regulatory Outlawing, Kinetic Hardware Seizure & Covert Silicon Backdoors (`H9`, `neg9`):** Local Dunbar-150 economic resilience depends on the physical, legal, and supply-chain integrity of local GPUs and grid power. Single-vendor closed-firmware fleets face kill-switch and export chokepoints (`35.00%` breach in `H9`); multi-vendor legacy/refurb hardware cushions moderate friction (`20.59%` breach) but collapses under sustained possession bans and hardware replacement cutoff. Beyond regulatory interdiction, two physical threat classes lie outside software mitigation: (a) **kinetic seizure or physical destruction** of local Dunbar-150 compute nodes, power feeds, or backhaul links (which immediately drives local output below the `150 × 21,000` spoken floor per `neg9`), and (b) **covert silicon or supply-chain hardware backdoors** embedded inside GPUs, BMCs, or firmware that exfiltrate persona keys or silently alter verifier execution despite open-source host software.
8. **Measured Silicon & Memory Prototype Scope:** The `104.86M`-token Thermal KV NVMe result was measured on synthetic structured filler plus `264` injected ledger/multihop/dead-end stress probes in a single-arm run; retrieval precision over unconstrained multi-year natural dialogue remains an open empirical test. Owned GPU TCO assumes `50%` utilization, `4`-year life, `8%/yr` O&M, `+150 W` host, `PUE = 1.25`, and EIA Sep 2026 median municipal power (`$0.1068/kWh`); higher local tariffs or lower utilization scale per-person cost proportionally.
9. **Formal Verification TCB & Non-Refinement Boundary:** All `22` Lean `4.36.0` proofs hold strictly conditional on the discrete formal model in `HumanEcologyFloor.lean`, uncompromised host/hardware/ZK implementations, and absence of covert silicon backdoors, with no formal refinement proof to the C++20 simulator.

---

## Reproducibility Artifacts & Verification Commands

- `sim_10b_human_ecology.cpp`: Standalone C++20 OpenMP V3 symmetric red-team simulator (`g++ -O3 -std=c++20 -march=native -ffp-contract=off -fopenmp -Wall -Wextra -Werror`).
- `human_ecology_10b_results.json`: Exact `10,000,000,000`-future (`400B` trajectory-quarter) output with all `12` suites, cliff histograms, `256` `H11` masks, and lowest-norm witnesses.
- `verify_human_ecology_10b.py`: Standalone Python 3 verification suite (`python3 -B verify_human_ecology_10b.py`; add `--rebuild-lean` for an isolated temporary-directory clean-room Lean `4.36.0` rebuild without creating `.lake/` inside the bundle) verifying empirical silicon arithmetic, exact `10B` conservation, independent `float32` replay of all falsification witnesses, `22/22` Lean axiom log, absence of `.lake/` build caches, and public-release hygiene.
- `lean4/{HumanEcologyFloor.lean,CheckAxioms.lean,lakefile.lean,lean-toolchain,lake-manifest.json,VERIFICATION.txt}`: Pure Lean `4.36.0` formalization (`lake build && lake env lean CheckAxioms.lean`).
- `SHA256SUMS.txt`: Cryptographic SHA-256 manifest covering every file in the release bundle (`sha256sum -c SHA256SUMS.txt`).
