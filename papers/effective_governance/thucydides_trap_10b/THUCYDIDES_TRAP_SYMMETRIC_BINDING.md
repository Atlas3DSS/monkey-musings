# Symmetric Constitutional Binding Under Great-Power Competition: A 10-Billion-Trajectory Multi-Pole Counterfactual Failure-Basin Atlas and Pure Lean 4 Formalization

**Status: Pre-Release — Open Request for Independent Validation and Due Diligence**
- **Author:** Atlas 3D
- **License:** CC0 1.0 Universal (prose) / Apache-2.0 (code & Lean 4)
- **Epistemic Label:** `COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST`
- **Scale:** `10,000,000,000` (`10B`) deterministic 40-quarter multi-pole trajectories (`400,000,000,000` trajectory-quarters across `16` exact bit-reconciled shards) + `21` pure-core Lean `4.36.0` theorems (`0` `sorry`, `0` `Classical.choice`, `0` custom axioms)

> **Epistemic Notice.** This paper evaluates a stylized three-pole dynamical mechanism model (`sim_10b_thucydides.cpp`) and an abstract discrete Lean `4.36.0` specification (`lean4/ThucydidesTrap.lean`). The `10,000,000,000` Monte Carlo trajectories test internal failure sensitivities, guard dependencies, and phase cliffs inside that mathematical mechanism; **they do not measure empirical probabilities of real-world nation-state conflict or diplomacy.** Hardware economics, cross-family model geometry, and zero-knowledge policy verification timings are anchored to audited measurements, while the international-relations dynamics are stylized stress equations designed specifically to break our own proposed architecture across wide regions of parameter space.

---

## Executive Summary

Great-power transitions—the structural security dilemma historically labeled the Thucydides Trap—break down through two symmetric pathologies. First, concentrated strategic chokepoints raise the perceived payoff of preemptive strike or blockade for both the incumbent and the rising power. Second, classical arms-control treaties typically either demand intrusive domestic inspection that violates sovereign security, exclude third major powers who then act as spoilers, or embed ideological policy rules that one party uses to weaponize sanctions against rivals.

We evaluate whether a power-blind distributed-systems architecture—combining (1) economically dispersed compute that removes single-site chokepoints, (2) a minimal zero-knowledge (ZK) **Verified Ledger** catastrophe kernel (`Partition A`) restricted strictly to physical catastrophe invariants, (3) cryptographic hardware-attestation coverage against covert shadow clusters, (4) unconditional non-humiliating exit preserving domestic assets, (5) multi-pole crisis circuit-breakers against misattributed accidents, and (6) mandatory rotating vigilance audits—can bind every great power identically while protecting each state's domestic sovereignty and preserving its historical institutional record without erasure.

The principal finding of our `10,000,000,000`-trajectory adversarial stress test (`400,000,000,000` trajectory-quarters, `seed = 202612020001`, uniform linear stress equations across all arms) is deliberately stark:

1. **Our own full architecture fails `70.827%` (`4,249,644,488 / 6,000,000,000`) of wide unconstrained adversarial futures**, including `42.984%` (`2,579,010,347`) coupled preemption-and-escalation spirals. Even inside the good-faith calibration box (Pass 1, `400,000,000` trajectories per arm), the full 6-guard architecture (`A4_full_symmetric_fractal`) still fails `6.9905%` of runs, overwhelmingly from peacetime vigilance atrophy (`F9 = 6.9857%`).
2. **A narrow safe corridor exists, occupying `1.278%` (`76,692,038 / 6,000,000,000`) of the wide adversarial box**, where all six technical and operational floors hold simultaneously (`dispersion >= 0.75`, `hw_attest >= 0.70`, `coerced_proxy <= 0.25`, `complacency <= 0.35`, `hawk_max <= 0.35`, `accident <= 0.35`, `black_swan <= 0.30`, `covert_max <= 0.45`, `ideology <= 0.50`). Inside this strict corridor, `0 / 76,692,038` trajectories fail (`0.00000%`); inside the adjacent moderate corridor (`5.207%` of wide space, `312,414,666` futures), failure is `0.03148%` (`98,354` tail failures). Outside those corridors (`93.515%` of wide space), failure climbs to `75.737%`.
3. **Genuine 3-pole symmetry is verified bit-for-bit on `A4` and contrasted with real asymmetry on `A0` and `A1`.** Unlike an aggregate scalar model, `sim_10b_thucydides.cpp` tracks live per-pole states `(sov[p], shadow[p], stab[p], econ[p])`, per-pole stressors, and per-pole RNG streams for Pole A (incumbent), Pole B (rising power), and Pole C (third major pole). Under `--check-permutation`, `A4` is bit-for-bit invariant across all `6` permutations of `S_3` on `10,000/10,000` paired draws, while `A0` diverges on `5,288/10,000` draws (incumbent Pole A breach `82.444%` vs Poles B/C `91.011%`/`91.009%` over `400M` futures) and non-strawman classical bilateral arms control `A1` (`4.426%` safe survival, active A/B attestation `0.72` and hotline) diverges on `7,009/10,000` draws (Poles A/B `46.460%`/`46.463%` vs excluded Pole C `71.899%`, a `25.439 pp` exclusion gap). Across `6,000,000,000` wide `A4` trajectories, individual pole breach rates match to `0.00039 pp` (`37.17234%`, `37.17198%`, `37.17195%`).
4. **Coerced proxy-humans and peacetime complacency break every purely cryptographic guarantee.** In Pass 2 (`6B` draws), raising coerced human-operator stress (`coerced_proxy`) from `[0.0, 0.1)` to `[0.9, 1.0]` drives `A4` failure from `33.24%` to `99.99%`, with a steep jump from `42.70%` to `76.99%` across `[0.3, 0.4)`. In the exhaustive `2^10 = 1,024` shock-combination grid (`1,024,000,000` futures), `704/1,024` basins (`68.75%`) suffer `>= 50%` failure and `279/1,024` suffer `>= 90%` collapse; `F9_complacency` (`52.946%` solo fail; `47.15%–100.00%` across `512` cells) and `F10_proxy_and_tail` (`50.745%` solo fail; `50.58%–100.00%` across `512/512` cells `>= 50%` fail) are the two standalone regime breakers, combining for `100.000%` failure (`1,000,000/1,000,000`) when paired.
5. **Every one of the six structural guards is load-bearing inside the model.** Across the exhaustive `2^6 = 64` guard-ablation lattice (`976,000,000` futures, `15,250,000` per architecture), dropping any single guard from the full 6-guard configuration (`6.985%` fail) increases failure by `+20.71 pp` to `+50.12 pp` (`27.70%` to `57.11%` fail).
6. **Pure-core Lean `4.36.0` verification (`21/21` theorems).** All `21` theorems compile cleanly with zero warnings, zero `sorryAx`, zero `Classical.choice`, and zero custom axioms, including `5` inductive/multi-step reachability proofs (with Theorem 16 proving explicit 6-quarter `runCorridor` reachability from `safeStart` under every single-guard drop), `4` universal structural invariants, and `12` definitional specification, cost-witness, and red-team scope boundary theorems (including Theorem 21 on coerced proxy-human quorum capture). There is no machine-checked refinement proof linking the Lean model to the C++ ODE simulator.

---

## 1. Symmetric Problem Statement: Protecting Sovereignty While Binding Power Equally

A workable great-power stability architecture must satisfy four simultaneous constraints that are rarely stated together without partisan skew:

1. **Equal binding across every major pole.** Any protocol that exempts an incumbent superpower—or grants veto control over the policy root to one alliance bloc—reproduces the unipolar chokepoint that triggers rising-power hedging and preemption fear. The rules governing Pole A (e.g., an incumbent power such as the United States), Pole B (e.g., a rising power such as China under the CCP), Pole C (e.g., a third major nuclear/industrial pole such as Russia or a European federation), and federated non-aligned communities `F` must be identical under permutation of party labels.
2. **Protection of domestic governance and recognition of historical achievements.** Rapid industrialization, poverty alleviation, domestic infrastructure modernization, and internal constitutional choices belong strictly outside the international verification boundary. A system that demands domestic political conversion, exposes state/industrial secrets, or erases a governing party's historical record creates an existential incentive to reject verification regardless of leadership intent.
3. **Minimal catastrophe-only constitutional scope (`Partition A`).** The shared **Verified Ledger** commits solely to narrow, objective physical catastrophe invariants (preventing unauthorized WMD/cyber-grid/autonomous-escalation triggers and unattested strategic-compute breakout). Domestic political, economic, speech, and industrial policy live in sovereign local partitions (`Partition B`) that the global policy root cannot inspect or sanction.
4. **Honest failure pre-mapping.** Good-faith leaders still fail when institutional guards decay, hardware attestation falls below critical coverage, human signers are physically coerced, third poles are excluded, or peacetime complacency rots verification drills. Pre-mapping those high-failure collapse basins is more valuable than promising an unbreakable treaty.

---

## 2. Empirical Technical Foundations (Strict Domain Separation)

This architecture draws on three audited technical subsystems from companion Atlas 3D artifacts. To prevent cross-domain conflation, **zero neural-network metrics are wired into the geopolitical ODEs**, and **all economic comparisons are matched by utilization duty cycle**.

### 2.1 Compute Dispersion Economics (Matched Duty Cycles)

Audited live silicon telemetry and owned-hardware TCO accounting show that centralized frontier rental clusters no longer hold an insurmountable unit-cost advantage over locally owned, sovereign-sited GPUs running modern high-utilization inference engines (`atlas-ingine`):

| Hardware & Engine Configuration | Workload / Telemetry Basis | Matched `50%` Duty (`$/1M` out) | Matched `100%` Duty (`$/1M` out) | Cost Advantage vs Rented `1× B300` (Matched Duty) |
|---|---|---:|---:|---:|
| **Owned `1× RTX 4090` (24 GB)**, `atlas-ingine` | Local 3600s scored-window (`87.11 tok/s`, `$3,500` CapEx, EIA median power) | **`$1.1655`** | **`$0.5827`** | **`37.3×`** (AgentX) / **`15.1×`** (H2H `8K–32K`) |
| **Owned `1× RTX PRO 6000` (96 GB)**, `atlas-ingine` | Gold-2 900s scored-window (`166.10 tok/s`, `$11,500` CapEx) | **`$1.6779`** | **`$0.8389`** | **`25.9×`** (AgentX) / **`10.5×`** (H2H `8K–32K`) |
| **Owned `1× Tesla V100` (32 GB Refurb)**, `atlas-ingine` | Zero-egress sovereign TCO (`43.23 tok/s`, `$1,800` CapEx) | **`$1.7261`** | **`$0.8631`** | **`25.2×`** (AgentX) / **`10.2×`** (H2H `8K–32K`) |
| **Rented `1× B300 SXM6`**, `atlas-ingine` (`sm_103a`) | Matched `c=4` multi-turn H2H `8K–32K` (`347.27 tok/s`, `521.86 W` scored, `$10.985/hr`) | **`$17.5730`** | **`$8.7865`** | `1.0×` (H2H baseline) |
| **Rented `1× B300 SXM6`**, `atlas-ingine` (`sm_103a`) | Official SemiAnalysis AgentX 900s (`140.23 tok/s`, `416.12 W` scored, `67.66%` util) | **`$43.5182`** | **`$21.7591`** | `1.0×` (AgentX baseline) |
| **Rented `1× B300 SXM6`**, `llama.cpp` baseline | Matched `c=4` multi-turn H2H `8K–32K` (`55.84 tok/s`, `393.04 W` scored) | **`$109.2896`** | **`$54.6448`** | `6.22×` slower than `atlas-ingine` on same silicon |

Under an unfavorable cross-duty comparison (`50%`-duty owned silicon against `100%`-duty rented `1× B300` AgentX at `$21.76/1M`), owned `RTX 4090` (`$1.1655/1M`) and `RTX PRO 6000` (`$1.6779/1M`) remain `18.7×` (`18.67×`) and `13.0×` (`12.97×`) cheaper, respectively. On matched `50%` duty cycles, owned local silicon reduces inference break-even cost by `25.9×–37.3×` against rented `1× B300` on AgentX (`$1.6779/$43.5182 = 0.0386`, `$1.1655/$43.5182 = 0.0268`) and `10.5×–15.1×` on matched `8K–32K` H2H (`$17.5730/1M`). **Domain boundary:** this economic shift shows that inference capacity can be hosted on domestic, widely dispersed hardware rather than concentrated in a single foreign hyperscale chokepoint; it does not eliminate frontier pretraining concentration, semiconductor lithography bottlenecks, or non-compute geopolitical disputes.

### 2.2 Zero-Knowledge Minimal Catastrophe Kernel (`Partition A`)

Audited execution of the `VerifiedLedgerPolicyV2(64)` Groth16 circuit against `24` adversarial and benign governance scenarios demonstrates the structural difference between prompt-level ideological filtering and cryptographic state-transition proofs:

- **Prompt-only bundled moderation (Arms A1 / A2):** `14/16` to `16/16` adversarial catastrophe escapes (including `6/6` multi-step composition escapes and `2/2` exit/scope violations) combined with `6/8` ideological over-refusals on benign non-kernel tasks.
- **Verified Ledger minimal catastrophe kernel (Arm B):** `0/16` adversarial catastrophe escapes (`8/8` prompt-injection blocks, `6/6` multi-step composition blocks, `2/2` exit/scope enforcements) and `0/8` benign over-refusals (`8/8` benign tasks allowed), with `4/4` tamper tests rejected and zero-knowledge privacy preservation verified across dual-trace pairs.
- **Measured Groth16 timing across host profiles:** `330 ms` proving / `9 ms` verification on the primary benchmark host, and `1,524 ms` proving / `46 ms` verification on a slower companion host profile—an empirical range of **`330–1,524 ms` prove and `9–46 ms` verify** per state-transition batch.

### 2.3 Cross-Lineage Open-Model Pluralism (Architectural Motivation Only)

Our audited 10-family MoE representational census (spanning Chinese, US, and European open weights including `Qwen3-30B-A3B`, `Qwen3.5-35B-A3B`, `Moonlight-16B-A3B`, `Mixtral-8x7B`, `OLMoE-1B-7B`, `GPT-OSS-20B`, `JetMoE-8B`, `Granite-4-H-Tiny`, and `Inkling-2-Mini`) reports mid-network Zone-2 linear CKA overlap of `0.7499–0.9190` against `Qwen` (`0.8500–0.9190` across the 9 standard MoE families), and our `Llama-3.1-405B` base-model audit measures held-out Zone-2 linear CKA of `0.8188` against `Qwen3.5-4B` and `0.8495` against `Inkling-2-Mini`. **Strict anti-conflation rule:** these numbers are **not** multiplied into any geopolitical crisis or sovereignty ODE parameter in `sim_10b_thucydides.cpp`. They serve strictly as technical evidence that independent sovereign poles can deploy their own domestic model lineages while interfacing through shared verification protocols without forced monoculture.

---

## 3. Stylized Three-Pole Dynamical Model & Experimental Design

### 3.1 Genuine Three-Pole Coupled State Vector and Uniform Linear Stress Form

To eliminate aggregate single-state illusions and strawman functional-form asymmetry, `sim_10b_thucydides.cpp` evolves a coupled **three-pole state vector** over `Q = 40` quarters (`10` years) per trajectory:

- **Per-pole state arrays (`p ∈ {0: Pole A, 1: Pole B, 2: Pole C}`):**
  - `sov[p]` (domestic sovereignty integrity, init `0.82`, breach `< 0.28`, `F2`)
  - `shadow[p]` (covert off-ledger shadow-cluster share, init `0.10`, breach `> 0.58`, `F3`)
  - `stab[p]` (domestic political stability against hawk rupture, init `0.78`, breach `< 0.25`, `F4`)
  - `econ[p]` (macro/energy/compute resilience, init `0.76`, breach `< 0.25`, `F7`)
- **Shared systemic state variables:**
  - `preempt` (first-strike preemption pressure, init `0.18`, breach `> 0.72`, `F1`)
  - `crisis` (crisis escalation level, init `0.12`, breach `> 0.70`, `F5`)
  - `neutrality` (policy-root neutrality against ideological/sanctions capture, init `0.82`, breach `< 0.30`, `F6`)
  - `spoiler` (third-pole / non-state spoiler disruption, init `0.12`, breach `> 0.68`, `F8`)
  - `vigilance` (active verification / audit readiness, init `0.74`, breach `< 0.22`, `F9`)
- **Coupled cascade (`F10`):** triggered if `>= 3` distinct failure modes breach or a **hot spiral** (`F1 && F5`) occurs.
- **Per-pole stochasticity & order-invariant reductions:** Each pole carries independent stressors `(intrusive[p], covert[p], hawk[p], macro[p])` and an independent `Xoshiro256**` stream (`rng_p[p]`). Cross-pole reductions (`sym_mean3`, `sym_min3`, `sym_max3`) sort the 3 doubles before adding, eliminating IEEE-754 addition-order ULP drift under `-ffp-contract=off`.
- **Uniform linear stress equations (zero quadratic-vs-linear switching):** Every failure equation uses linear stress forcing across all five institutional arms and all `64` guard subsets. Toggling a guard adjusts only linear damping/multiplier coefficients by bounded factors (`~1.5×–2.0×`), never switching from quadratic `s^2` to linear `s` or imposing `4×` healing cliffs.
- **Explicit coerced proxy-humans coupling (`coerced_proxy ∈ [0, 1]`):** Degrades physical attestation custody (`proxy_att = 1 - 0.58 * coerced_proxy`), rotating audit vigilance (`proxy_vig = 1 - 0.52 * coerced_proxy`, plus direct decay `+0.042 * coerced_proxy`), and multi-pole crisis circuit-breakers (`proxy_cb = 1 - 0.62 * coerced_proxy`, plus direct crisis push `+0.044 * coerced_proxy * (0.40 + preempt)`).

### 3.2 Five Non-Strawman Institutional Comparators (Pass 1)

| Arm | Regime Symmetry | Active Guards (`disp / zk / att / narrow / cb / vig`) | Key Baseline Modeling Settings |
|---|---|---|---|
| **`A0_unipolar_chokepoint`** | Asymmetric (`Pole A` incumbent) | `0 / 0 / 0 / 0 / 0 / 0` | `disp_p = (0.58, 0.16, 0.16)`, `sov_leak_mult = (0.75, 1.25, 1.25)`, `att = 0.25`, exclusion spoiler `+0.042 * spoiler` |
| **`A1_classical_bilateral_arms_ctrl`** | Asymmetric (`A & B` treaty; `C` excluded) | `0 / 0 / 0 / 0 / 1 / 0` + bilateral verification | Non-strawman SALT/START-style bilateral treaty: `disp_p = (0.56, 0.56, 0.26)`, `att_p = (0.72, 0.72, 0.28)`, `sov_leak_mult = (0.78, 0.78, 1.05)`, `hawk_damp = (0.76, 0.76, 1.05)`, active vigilance boost `+0.016`, neutrality boost `+0.014`, Pole C exclusion `+0.046 * spoiler` |
| **`A2_open_compute_plus_hotline`** | Symmetric (`S_3`) | `1 / 0 / 0 / 0 / 1 / 0` | Dispersed compute + hotline (`att = 0.30`, modest vigilance `+0.006`), no ZK audit or narrow root |
| **`A3_zk_treaty_no_dispersion`** | Symmetric (`S_3`) | `0 / 1 / 0 / 1 / 1 / 1` | Full ZK audit, narrow root, circuit breaker, vigilance rotation (`disp = 0.26`, `att = 0.30`), **no compute dispersion or hardware attestation floor** |
| **`A4_full_symmetric_fractal`** | Symmetric (`S_3`) | `1 / 1 / 1 / 1 / 1 / 1` | All 6 structural guards active symmetrically across Poles A, B, and C |

### 3.3 Four-Pass Exact `10,000,000,000`-Trajectory Architecture

The `16` deterministic shards partition exactly `10,000,000,000` independent 40-quarter futures (`400,000,000,000` trajectory-quarters, zero double-counting):

- **Pass 1 (`2,000,000,000` futures):** `5` institutional arms × `400,000,000` paired common-random-number (CRN) futures under moderate good-faith stress (`dispersion ∈ [0.70, 0.94]`, `hw_attest ∈ [0.68, 0.94]`, `coerced_proxy ∈ [0.02, 0.36]`, moderate shocks with a randomized primary surge pole).
- **Pass 2 (`6,000,000,000` futures):** Wide adversarial sweep of `A4_full_symmetric_fractal` across the full `[0, 1]` hypercube of all stressors, tracking `3` operational corridors, `9` ten-bin phase cliffs, live per-pole breaches, and `9` deterministic failure witnesses.
- **Pass 3a (`1,024,000,000` futures):** Exhaustive `2^10 = 1,024` shock-activation combinations × `1,000,000` futures per cell on `A4` (`F1`–`F10`, where bit 9 is `F10_proxy_and_tail`, coupling coerced proxy-humans and fat-tailed black swans).
- **Pass 3b (`976,000,000` futures):** Exhaustive `2^6 = 64` guard-ablation subsets × `15,250,000` futures per architecture under Pass-1 good-faith stress.

**Determinism and permutation gates:** Compiled with `g++ 13.3.0 -O3 -std=c++20 -fopenmp -march=native -ffp-contract=off -Wall -Wextra` (`0` warnings). Before sharded execution, the binary passed (i) `--check-permutation`: `S3_PERMUTATION_CHECK n=10000 sym_A4_bit_exact=10000/10000 A0_asymmetric_cases=5288 A1_asymmetric_cases=7009`, and (ii) `1`-thread vs `76`-thread exact JSON bit-invariance (`BIT_INVARIANCE_1T_VS_NT_EXACT_PASS`), plus `1`-thread vs `4`-thread vs `4`-shard bit-invariance in `test_thucydides_10b.py`. Total shard wall time across `16` shards (`76` threads): `2,356.158 s`; remote and local merged JSON SHA-256 matched identically (`306497edef92bd0f25676f9639d87d1d58136a744002fd9e10c0d89bf893d06b`).

---

## 4. Quantitative Atlas Results (`10,000,000,000` Counterfactual Futures)

### 4.1 Pass 1 — Multi-Pole Asymmetry vs Symmetric Binding (`2,000,000,000` Paired Futures)

| Institutional Architecture (`400,000,000` futures each) | Safe Pass (`%`) | Any Fail (`%`) | Hot Spiral (`F1∧F5`, `%`) | Pole A Breach (`%`) | Pole B Breach (`%`) | Pole C Breach (`%`) | Max Pole Spread (`pp`) | Dominant Failure Modes |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| **`A0_unipolar_chokepoint`** | `0.0063%` | `99.9937%` | `98.4485%` | `82.4442%` | `91.0106%` | `91.0094%` | **`8.56640`** | `F1` (`99.99%`), `F5` (`98.45%`), `F2` (`89.32%`), `F4` (`81.87%`) |
| **`A1_classical_bilateral_arms_ctrl`** | **`4.4255%`** | `95.5745%` | `42.0232%` | `46.4601%` | `46.4626%` | **`71.8987%`** | **`25.43865`** | `F1` (`86.68%`), `F2` (`61.95%`), `F8` (`60.40%`), `F3` (`46.51%`) |
| **`A2_open_compute_plus_hotline`** | `4.8835%` | `95.1165%` | `20.9316%` | `77.9874%` | `77.9889%` | `77.9831%` | `0.00577` | `F2` (`84.47%`), `F6` (`64.91%`), `F3` (`64.01%`), `F1` (`55.86%`) |
| **`A3_zk_treaty_no_dispersion`** | `11.0211%` | `88.9789%` | `2.5111%` | `37.8058%` | `37.8076%` | `37.8054%` | `0.00222` | `F1` (`87.34%`), `F3` (`67.77%`), `F5` (`2.51%`) |
| **`A4_full_symmetric_fractal`** | **`93.0095%`** | **`6.9905%`** | **`0.0002%`** | `0.0009%` | `0.0009%` | `0.0009%` | **`0.00002`** | `F9` (`6.9857%`), `F5` (`0.0089%`), `F3` (`0.0027%`) |

Three structural features stand out inside this ODE parameterization:

1. **Real multi-pole asymmetry is captured directly in `A0` and `A1`.** Under `A0`, incumbent Pole A suffers `8.57 pp` fewer individual breaches than Poles B and C while driving global preemption (`99.99%`). Under non-strawman `A1` (where Poles A and B share `0.72` bilateral attestation, hotlines, and active vigilance), bilateral survival rises to `4.43%` and hot spirals drop by more than half (`98.45% -> 42.02%`), yet excluded Pole C absorbs `71.90%` individual breaches vs `46.46%` for A and B (`+25.44 pp`), fueling third-pole spoiler disruption (`F8 = 60.40%`).
2. **Software-only ZK treaties without compute dispersion or hardware attestation (`A3`) fail `88.98%` of runs.** Even with `0.00%` sovereignty breach (`F2`) and `0.00%` ideological capture (`F6`), `A3` retains `87.34%` preemption risk (`F1`) and `67.77%` covert shadow-cluster breakout (`F3`).
3. **Full symmetric binding (`A4`) is not immune even under good-faith stress.** `A4` cuts failure from `88.98%–99.99%` down to `6.9905%` and collapses hot spirals to `0.0002%`, while treating all three poles identically (`0.00002 pp` spread). Its residual `6.99%` failures occur almost entirely from peacetime vigilance decay (`F9 = 6.9857%`).

### 4.2 Pass 2 — Brutal Red-Team of `A4` Across Wide Adversarial Space (`6,000,000,000` Futures)

When constraints on dispersion, hardware attestation, coerced proxy-humans, complacency, domestic hawks, accidents, and tail shocks are relaxed across `[0, 1]`, **our own full architecture breaks across most of parameter space**:

- **Overall `A4` failure rate (`6,000,000,000` futures):** **`70.82741%`** (`4,249,644,488` failures; `29.17259%` safe), with **`42.98351%`** (`2,579,010,347`) hot spirals (`F1 ∧ F5`).
- **Live 3-pole symmetry at `6B` scale:** Individual pole breaches across `6,000,000,000` coupled draws are `Pole A = 37.17234%` (`2,230,340,110`), `Pole B = 37.17198%` (`2,230,319,094`), and `Pole C = 37.17195%` (`2,230,317,220`) — max spread **`0.00039 pp`**. Partitioned by primary surge pole (`~2.0B` each), overall failure rates are `70.82771%`, `70.82699%`, and `70.82752%` — max spread **`0.00072 pp`**.
- **Failure-mode prevalence across `6B` wide draws:** `F1` preemption (`56.56%`), `F9` vigilance atrophy (`48.77%`), `F10` coupled cascade (`48.12%`), `F5` accident/false-flag (`45.55%`), `F3` covert shadow clusters (`44.90%`), `F7` macro squeeze (`20.54%`), `F6` ideological capture (`11.31%`), `F4` domestic hawk rupture (`8.24%`), `F2` sovereignty breach (`4.23%`), `F8` spoiler cascade (`3.75%`).

#### Narrow Safe Corridor vs High-Failure Collapse Basins

| Operational Region (`6,000,000,000` wide draws) | Share of Wide Box | Trajectories (`n`) | Failures | Failure Rate (`%`) | Safe Survival (`%`) |
|---|---:|---:|---:|---:|---:|
| **Strict Safe Corridor** (`disp>=0.75, att>=0.70, proxy<=0.25, comp<=0.35, hawk<=0.35, acc<=0.35, swan<=0.30, cov<=0.45, ideo<=0.50`) | **`1.27820%`** | `76,692,038` | `0` | **`0.00000%`** | **`100.00000%`** |
| **Moderate Corridor** (outside strict; `disp>=0.60, att>=0.55, proxy<=0.40, comp<=0.50, hawk<=0.50, acc<=0.50, swan<=0.45`) | **`5.20691%`** | `312,414,666` | `98,354` | **`0.03148%`** | **`99.96852%`** |
| **Outside Corridor (High-Failure Basins)** | **`93.51489%`** | `5,610,893,296` | `4,249,546,134` | **`75.73743%`** | **`24.26257%`** |

#### Nine Ten-Bin Phase Cliffs (`6,000,000,000` Wide Draws on `A4`)

| Phase Curve (`x ∈ [0, 1]` in `0.1` bins) | `0.0–0.1` | `0.1–0.2` | `0.2–0.3` | `0.3–0.4` | `0.4–0.5` | `0.5–0.6` | `0.6–0.7` | `0.7–0.8` | `0.8–0.9` | `0.9–1.0` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **`coerced_proxy` -> any fail** | `33.24%` | `37.91%` | `42.70%` | **`76.99%`** | `85.30%` | `89.36%` | `91.98%` | `95.90%` | `98.76%` | **`99.99%`** |
| **`hw_attest` -> `F3` shadow fail** | **`81.44%`** | `78.15%` | `74.53%` | `68.30%` | **`43.71%`** | `37.63%` | `32.79%` | `28.62%` | `24.61%` | **`15.13%`** |
| **`complacency` -> `F9` vig fail** | `9.63%` | `15.08%` | `20.73%` | `30.64%` | `46.85%` | `59.60%` | `70.58%` | `79.21%` | `87.70%` | **`94.27%`** |
| **`dispersion` -> any fail** | **`97.43%`** | `96.29%` | `94.78%` | `92.16%` | `74.99%` | `60.68%` | `57.26%` | `56.04%` | `55.39%` | **`55.79%`** |
| **`chokepoint` -> `F1` preempt** | `26.22%` | `29.35%` | `32.52%` | `45.19%` | `66.36%` | `72.46%` | `76.48%` | `78.72%` | `80.88%` | `83.04%` |
| **`accident` -> `F5` escalation** | `13.65%` | `17.50%` | `21.38%` | `31.68%` | `48.79%` | `59.05%` | `66.33%` | `70.13%` | `73.81%` | `77.39%` |
| **`ideology` -> `F6` capture** | `0.00%` | `0.00%` | `0.00%` | `0.00%` | `0.00%` | `0.00%` | `0.18%` | `16.13%` | `44.09%` | `56.59%` |
| **`hawk_max` -> `F4` rupture** | `0.00%` | `0.02%` | `0.10%` | `0.34%` | `1.05%` | `5.68%` | `12.09%` | `17.55%` | `22.52%` | `26.91%` |
| **`intrusive_max` -> `F2` leak** | `0.00%` | `0.00%` | `0.00%` | `0.00%` | `0.00%` | `0.72%` | `3.74%` | `8.08%` | `13.01%` | `18.33%` |

Three red-team witnesses extracted directly from the `6,000,000,000`-trajectory search illustrate the modeled collapse mechanisms:

- **Coerced proxy-human breach under otherwise ideal conditions (`traj_id = 5,729,617,347`):** High compute dispersion (`0.8631`), high hardware attestation (`0.8363`), low complacency (`0.2794`), and every geopolitical/accident stress below `0.10`, yet `coerced_proxy = 0.6308` collapses terminal vigilance to `0.1997 < 0.22` (`F9` breach).
- **Lowest-stress-norm failure (`traj_id = 5,366,404,498`, `stress_norm = 0.685`):** High attestation (`0.8698`) and strong dispersion (`0.7136`) still breach vigilance (`0.1883`) when moderate complacency (`0.3447`) couples with `coerced_proxy = 0.5664`.
- **Hardware dispersion alone never suffices:** Even in the highest dispersion decile (`dispersion ∈ [0.9, 1.0]`), `55.79%` of wide trajectories still fail; even in the highest hardware-attestation decile (`hw_attest ∈ [0.9, 1.0]`), `15.13%` still suffer `F3` shadow defection when coerced human custody or vigilance decay undermines verification.

### 4.3 Pass 3a — Exhaustive `2^10 = 1,024` Shock-Permutation Map (`1,024,000,000` Futures)

Every subset of the `10` shock switches (`1,000,000` futures per cell) was evaluated on `A4_full_symmetric_fractal` inside good-faith structural baselines (`dispersion ∈ [0.78, 0.94]`, `hw_attest ∈ [0.76, 0.92]`):

- **Basin classification across all `1,024` cells:** **`704 / 1,024` (`68.75%`) are High-Failure Basins (`>= 50%` fail)**, `279 / 1,024` (`27.25%`) are Severe Collapse Basins (`>= 90%` fail), and **`256 / 1,024` (`25.00%`) are Narrow Safe Basins (`< 1%` fail)** — exactly the `2^8 = 256` combinations where both `F9_complacency` and `F10_proxy_and_tail` are inactive.
- **Two sensitivities dominate the `1,024`-cell grid inside this ODE parameterization:**
  1. **`F10_proxy_and_tail` (coerced proxy-humans + fat-tailed black swans):** Fails **`50.7453%`** solo (`k = 1`). Across all `512` cells with `F10` active, failure spans **`50.58%–100.00%`** (`50.5754%–100.0000%`, mean `86.81%`), with **`512/512` cells `>= 50%` fail**.
  2. **`F9_complacency` (peacetime audit atrophy):** Fails **`52.9462%`** solo (`k = 1`). Across all `512` cells with `F9` active, failure spans **`47.15%–100.00%`** (`47.1516%–100.0000%`, mean `78.17%`), with **`448/512` cells `>= 50%` fail**.
- **Other `k = 1` solo shocks:** `F5_accident` bleeds `0.0154%` solo; `F1, F2, F3, F4, F6, F7, F8` each hold at `0.0000%` solo when dispersion, attestation, vigilance, and non-coerced human quorums remain intact.
- **Deadliest `k = 2` pairs (`1,000,000` futures each):** `F9_complacency + F10_proxy_and_tail` (`100.0000%` fail, `1,000,000/1,000,000`), `F5_accident + F10_proxy_and_tail` (`79.0803%`), `F3_covert + F10_proxy_and_tail` (`66.6048%`, with `1.1578%` hot spiral and `3.9628%` `F10` cascade), and `F6_ideology + F9_complacency` (`63.1354%`).
- **Hamming-weight escalation (`k = 0 .. 10` active shocks):** Mean cell failure rises monotonically from `0.00%` (`k = 0`) -> `10.37%` (`k = 1`) -> `21.92%` (`k = 2`) -> `34.07%` (`k = 3`) -> `46.36%` (`k = 4`) -> `58.35%` (`k = 5`) -> `69.65%` (`k = 6`) -> `79.88%` (`k = 7`) -> `88.63%` (`k = 8`) -> `95.48%` (`k = 9`) -> `100.00%` (`k = 10`, all `1,000,000` fail).

### 4.4 Pass 3b — Exhaustive `2^6 = 64` Guard-Ablation Lattice (`976,000,000` Futures)

Every subset of the `6` architectural guards (`15,250,000` futures per subset) was evaluated under identical linear stress equations:

| Architecture (`15,250,000` futures each) | Mask | Any Fail (`%`) | Delta vs Full 6-Guard (`pp`) | Hot Spiral (`%`) | Primary Mode Released |
|---|---:|---:|---:|---:|---|
| **Full 6-Guard (`A4`)** | `63` | **`6.9849%`** | `0.0000` | `0.0002%` | Residual `F9` (`6.9798%`) |
| Drop **`crisis_circuit_breaker`** | `47` | `27.6963%` | **`+20.7114`** | `0.0755%` | `F5` accident spiral (`24.9730%`) |
| Drop **`compute_dispersion`** | `62` | `38.7614%` | **`+31.7765`** | **`1.2335%`** | `F1` preemption (`36.4150%`) |
| Drop **`zk_nonintrusive_audit`** | `61` | `40.9296%` | **`+33.9447`** | `0.0094%` | `F2` sovereignty leak (`36.8753%`) |
| Drop **`vigilance_rotation`** | `31` | `49.4315%` | **`+42.4466`** | `0.0184%` | `F9` audit atrophy (`49.4273%`) |
| Drop **`partition_a_narrowness`** | `55` | `54.3077%` | **`+47.3228`** | `0.0535%` | `F6` capture (`50.9608%`), `F2` (`24.54%`), `F9` (`22.52%`) |
| Drop **`hw_attestation_floor`** | `59` | `57.1094%` | **`+50.1245`** | `0.1752%` | `F3` covert shadow (`55.2988%`), `F1` (`8.93%`) |
| **Zero-Guard Baseline (`g0`)** | `0` | `99.98965%` | `+93.00476` | `97.9055%` | All 10 modes (`F1 = 99.98%`, `F5 = 97.91%`, `F10 = 99.14%`) |

Inside this ODE parameterization, every 5-guard subset fails between `27.70%` and `57.11%` of trajectories, and the single sharpest vulnerability is omitting hardware attestation (`+50.12 pp`), closely followed by letting `Partition A` bloat into ideological capture (`+47.32 pp`) and dropping mandatory vigilance rotation (`+42.45 pp`).

---

## 5. Pure-Core Lean `4.36.0` Formal Verification (`21/21` Theorems)

The abstract discrete model in `lean4/ThucydidesTrap.lean` compiles cleanly under Lean `4.36.0` (`lake build`: `0` errors, `0` warnings) and passes `lean4/CheckAxioms.lean` (`lean4/VERIFICATION.txt`) with **`0` `sorryAx`, `0` `Classical.choice`, and `0` custom axioms** — every theorem depends exclusively on the pure Lean core (`{}` / `[propext]` / `[propext, Quot.sound]`).

**Formalization Scope & Non-Refinement Disclosure.** To prevent conflating abstract verification with empirical proof, we classify all `21` theorems strictly by proof depth and state explicitly that **there is no machine-checked refinement proof linking `lean4/ThucydidesTrap.lean` to the floating-point C++ simulator `sim_10b_thucydides.cpp`**. Lean verifies properties conditional on its discrete integer definitions—not real-world geopolitical behavior.

### 5.1 Inductive and Multi-Step Reachability Proofs (`5` Theorems)

| # | Lean Theorem Identifier | What Is Proved (Verbatim Against `lean4/ThucydidesTrap.lean`) | Core Axioms |
|---:|---|---|---|
| 4 | `covert_shadow_cluster_breaks_unattested_treaty` | Induction (`iterate_add_linear`) over arbitrary `threshold : Nat`: when `attestDeter < covertGain`, iterating `shadowStepUnattested` for `threshold + 1` quarters strictly exceeds `threshold` (`threshold < iterateNat ... (threshold + 1) s0`) | `[propext, Quot.sound]` |
| 5 | `complacency_atrophy_opens_blindspot` | Induction (`iterate_sub_reaches_zero`) over arbitrary positive floor `0 < vMin`: when `renewal < decay`, iterating `vigDecayStep` for `v0` quarters drives vigilance to `0 < vMin` | `[propext, Quot.sound]` |
| 14 | `safe_corridor_step_preserves_basin` | Single-step dynamical closure: for any `s : CorridorState` and `q : QuarterInputs`, `InSafeCorridor s → AdmissibleCorridorStep q → InSafeCorridor (corridorStep s q)` | `[propext, Quot.sound]` |
| 15 | `safe_corridor_invariant_all_n` | Induction over all horizons `n : Nat`: if `∀ t, AdmissibleCorridorStep (steps t)` and `InSafeCorridor s`, then `InSafeCorridor (runCorridor steps n s) ∧ NoCatastropheBreach (runCorridor steps n s)` | `[propext, Quot.sound]` |
| 16 | `single_guard_drop_reaches_collapse_basin` | Concrete **6-quarter `runCorridor` reachability from `safeStart`** (`InSafeCorridor safeStart`): iterating `runCorridor` for `6` quarters under each single-guard drop profile (`dropDispersionQuarter`, `dropZkAuditQuarter`, `dropHwAttestQuarter`, `dropPartitionAQuarter`, `dropCircuitBreakerQuarter`, `dropVigilanceQuarter`) reaches a state violating `NoCatastropheBreach` (`720 < preempt`, `sovMin < 280`, `580 < shadow`, `neutrality < 300`, `700 < crisis`, or `vigilance < 220`) | `[propext]` |

### 5.2 Universal Algebraic and Guard Invariants (`4` Theorems)

| # | Lean Theorem Identifier | What Is Proved (Verbatim Against `lean4/ThucydidesTrap.lean`) | Core Axioms |
|---:|---|---|---|
| 7 | `protocol_power_blind_permutation_symmetry` | For every bijection `σ : PolePermutation` over the 4-pole type `Pole` (`IncumbentA`, `RisingB`, `ThirdPoleC`, `FederatedF`, i.e., `S_4`) and every `cfg : Pole → PoleState`, `allPolesCompliant (fun p => cfg (σ.fwd p)) ↔ allPolesCompliant cfg` | `{}` |
| 8 | `zk_partition_a_protects_domestic_sovereignty` | Universal bit-level non-interference of `zkPartitionASatisfied` (support bits `0..3` required `true`, `16..23` forbidden `false`): (a) any two bit vectors agreeing on `i < 24` have identical `zkPartitionASatisfied` verdicts, and (b) `flipBit bits1 k` for any domestic bit `32 ≤ k` leaves `zkPartitionASatisfied` strictly invariant | `[propext, Quot.sound]` |
| 10 | `distributed_compute_kills_first_strike_payoff` | Universal `Nat` payoff bound: whenever `firstStrikeGain ≤ coopPayoff + retainedLocal`, residual net first-strike payoff satisfies `firstStrikeGain - retainedLocal ≤ coopPayoff` | `[propext, Quot.sound]` |
| 12 | `crisis_circuit_breaker_blocks_single_fault_spiral` | Universal threshold invariant on `crisisEscalates (receiptVerified : Bool) (confirmedPoles : Nat)`: whenever `confirmedPoles ≤ 1`, `crisisEscalates receiptVerified confirmedPoles = false` regardless of `receiptVerified` | `[propext, Quot.sound]` |

### 5.3 Definitional Specification, Cost-Witness & Red-Team Scope Checks (`12` Theorems)

The remaining `12` theorems verify arithmetic boundaries, record-update invariants, matched-duty silicon cost witnesses, and formal red-team failure boundaries (explicitly acknowledging that Theorems `9, 11, 13, 19, 20, 21` are definitional specification/scope checks rather than dynamical derivations):

| # | Lean Theorem Identifier | Formal Statement Checked (Verbatim Against `lean4/ThucydidesTrap.lean`) | Core Axioms |
|---:|---|---|---|
| 1 | `unipolar_chokepoint_first_strike_dominates` | Arithmetic boundary: `retainedLocal = 0 → coopPayoff < firstStrikeGain → coopPayoff < firstStrikeGain - retainedLocal` | `{}` |
| 2 | `intrusive_inspection_forces_sovereignty_defection` | Arithmetic boundary: `coopGain < leakCost → leakCost ≤ outsideOption + coopGain → outsideOption + coopGain - leakCost < outsideOption` | `[propext, Quot.sound]` |
| 3 | `ideological_root_capture_fractures_treaty` | Specification check: for any predicate `P : Nat → Bool`, `P ideoB = false → ¬ (P ideoA = true ∧ P ideoB = true)` | `{}` |
| 6 | `bilateral_exclusion_creates_third_pole_spoiler` | Arithmetic boundary: `exclDividend = 0 → frictionCost < spoilerGain → exclDividend < spoilerGain - frictionCost` | `[propext, Quot.sound]` |
| 9 | `historical_achievement_non_erasure` | Definitional record check: `applySymmetricVerification st kernelPass` modifies only `catastropheBitsOk`, preserving `devAchievements`, `domesticAssets`, and `domesticIdeology` identically | `[propext]` |
| 11 | `unconditional_non_humiliating_exit_preserves_assets` | Definitional record check: `sovereignExit st` sets `boundToCompact = false` and `sanctionsPenalty = 0` while preserving `domesticAssets`, `devAchievements`, and `sovereigntyScore` | `[propext]` |
| 13 | `cross_pole_bridge_preserves_model_pluralism` | Existential witness check: constructs distinct `ModelChart` records `⟨1, 8188, true⟩` and `⟨2, 9190, true⟩` (`domesticChartId` `1 ≠ 2`) satisfying `bridgeInteroperable` (`8000 ≤ zone2CkaBps ∧ partitionAOk = true`) | `[propext]` |
| 17 | `empirical_silicon_cost_dilution_witness` | Exact integer check (`decide`) of matched `50%`-duty silicon ratios: `168 * 25 < 4352`, `117 * 37 < 4352`, `168 * 10 < 1757`, `117 * 18 < 2176`, and Zone-2 CKA bounds `8000 ≤ 8188 ≤ 9190` | `{}` |
| 18 | `verified_10b_atlas_reconciliation_witness` | Exact arithmetic identity (`decide`): `5 * 400000000 + 6000000000 + 1024 * 1000000 + 64 * 15250000 = 10000000000` and `10000000000 * 40 = 400000000000` | `{}` |
| 19 | `exogenous_kinetic_dispute_escapes_compute_mechanism` | **Red-team scope check:** over `combinedPeaceHolds s kineticStress kineticThreshold := NoCatastropheBreach s ∧ kineticStress ≤ kineticThreshold`, `kineticThreshold < kineticStress → ¬ combinedPeaceHolds s kineticStress kineticThreshold` | `[propext, Quot.sound]` |
| 20 | `correlated_tcb_bug_breaks_zk_and_attestation_guarantees` | **Red-team scope check:** over `verifierAccepts tcbCompromised catastropheBitsOk := tcbCompromised || catastropheBitsOk`, exhibits `st : PoleState` with `st.catastropheBitsOk = false` yet `verifierAccepts true st.catastropheBitsOk = true` | `{}` |
| 21 | `coerced_proxy_humans_defeat_multi_pole_quorum` | **Red-team scope check:** whenever `2 ≤ coercedSigners` and `auditThreshold ≤ coercedAuditors`, proves `crisisEscalates true coercedSigners = true ∧ auditQuorumPasses false coercedAuditors auditThreshold = true` even with `tcbCompromised = false` | `[propext]` |

---

## 6. Operational Roadmap Into the Narrow Safe Corridor

Inside this stylized model, surviving the 40-quarter horizon requires keeping all six floors inside the `1.28%` strict corridor (or at minimum the `5.21%` moderate corridor) simultaneously rather than relying on any single technical fix:

1. **Compute dispersion above `0.75` (`F1` / `F7`):** Encourage widely distributed, domestically owned local and municipal compute fleets rather than unipolar hyperscale chokepoints, lowering preemption payoff without asking any state to surrender industrial capacity.
2. **Strict `Partition A` narrowness (`F2` / `F6`):** Freeze the shared Verified Ledger root exclusively to physical catastrophe invariants (`zkPartitionASatisfied` support bits `0..23` only), leaving domestic political systems, economic models, and historical institutional records permanently outside the protocol's jurisdiction (`Partition B`, bits `32..63`).
3. **Hardware-attested coverage above `0.70` (`F3`):** Pair ZK proofs with tamper-evident, power- and silicon-level telemetry floors; Pass 2 (`phase_f3_hw_attest_vs_shadow`: `81.44% -> 15.13%`) and Pass 3b (`+50.12 pp` on drop) confirm that software-only ZK treaties cannot stop covert unattested clusters.
4. **Inclusive multi-pole membership (`F8`):** Bind Poles A, B, C, and federated non-aligned observers under identical `S_3`-symmetric verification rules so no excluded major pole faces the `+25.44 pp` asymmetry seen in `A1_classical_bilateral_arms_ctrl`.
5. **Multi-pole crisis circuit-breakers + anti-coercion custody (`F5` / Boundary 6):** Require independent multi-pole human confirmations over diverse cryptographic implementations, coupled with duress-resistant physical custody and rotation protocols (since coerced human signers collapse the circuit-breaker once `coerced_proxy > 0.30`).
6. **Mandatory rotating vigilance drills (`F9`):** Enforce scheduled adversarial red-team audits and non-decaying verification rotations during peacetime; without active renewal, `F9_complacency` breaks `A4` solo (`52.95%` fail in Pass 3a) and accounts for `99.9%` of residual good-faith failures in Pass 1 (`6.9857%` of `6.9905%`).

---

## Epistemic Boundaries & Limitations

To enforce strict anti-psyop discipline, this section records six structural failure boundaries where our own architecture fails—inside or completely outside the mathematical model:

1. **Boundary 1 — Stylized Mechanism Model, Not Empirical Geopolitical Probability.** The `10,000,000,000` trajectories test sensitivity surfaces inside a 40-quarter coupled ODE (`sim_10b_thucydides.cpp`). Coefficients, noise scales, and thresholds are stylized modeling choices, not calibrated econometric estimates of nation-state behavior. Real diplomatic crises exhibit path dependencies, signaling ambiguities, and personality shocks that no compact ODE captures. Moreover, no machine-checked refinement proof links `lean4/ThucydidesTrap.lean` to `sim_10b_thucydides.cpp`.
2. **Boundary 2 — Exogenous Kinetic, Territorial, and Ideological Conflicts Escape Compute Mechanisms (Lean Theorem 19).** Dispersing AI compute and verifying catastrophe invariants via ZK proofs cannot resolve territorial disputes, maritime blockades, conventional military escalations, nuclear doctrine shifts, or domestic regime-survival crises initiated outside the compute layer. Removing compute chokepoints eliminates one escalation vector; it does not eliminate war.
3. **Boundary 3 — Unattested Covert Hardware & Frontier Pretraining Concentration (`F3`).** Cryptographic verification proves properties only over attested execution environments. If a state constructs covert fabrication lines, diverts unattested chips, or concentrates frontier pretraining capacity outside attested telemetry coverage, ZK proofs over registered nodes remain blind to the shadow cluster. Even at `hw_attest ∈ [0.9, 1.0]`, Pass 2 still records `15.13%` `F3` failure when coupled with human-custody or vigilance degradation.
4. **Boundary 4 — Peacetime Complacency & Institutional Atrophy (`F9`).** Successful stability breeds budget cuts, ceremonial compliance, and auditor fatigue. Inside our own model, `F9_complacency` breaks `A4` solo (`52.95%` fail in Pass 3a) and triggers `47.15%–100.00%` failure across the `512` `F9`-active shock cells. No static cryptographic proof can force future governments to fund and staff adversarial audits.
5. **Boundary 5 — Correlated Cryptographic, Circuit, and Silicon TCB Zero-Days (Lean Theorem 20).** If all poles rely on a monoculture proving stack, elliptic curve, hardware root-of-trust, or circuit compiler, a single undisclosed soundness bug or backdoor can forge compliance proofs simultaneously across every participant. Mitigating this requires heterogeneous multi-vendor verification stacks, which raises operational complexity and latency.
6. **Boundary 6 — Coerced Proxy-Humans & Human-Key Capture (Lean Theorem 21 & Pass-2 `coerced_proxy` Cliff).** Every human-in-the-loop safeguard in this architecture—the `>= 2` independent pole confirmations in the crisis circuit-breaker (Theorem 12), rotating human red-team auditors defending against `F9`, and physical custodians signing hardware attestation telemetry—can be defeated without breaking a single line of cryptography if human signers are physically coerced, blackmailed, hostaged, or bribed into issuing valid signatures under duress. Lean Theorem 21 formalizes that `>= 2` coerced signers pass both `crisisEscalates` and `auditQuorumPasses` even when `tcbCompromised = false`. In Pass 2 (`6B` draws), `A4` failure jumps from `42.70%` (`coerced_proxy ∈ [0.2, 0.3)`) to `76.99%` (`[0.3, 0.4)`) and `99.99%` (`[0.9, 1.0]`), with concrete witness `traj_id = 5,729,617,347` collapsing vigilance even while dispersion (`0.863`), hardware attestation (`0.836`), and all geopolitical shocks remain benign. In Pass 3a, `F10_proxy_and_tail` fails `50.75%` solo, `50.58%–100.00%` across all `512/512` active cells, and `100.00%` when paired with `F9_complacency`.

---

## Reproducibility & Sealed Verification Manifest

All code, raw shards, merged numerical tables, Lean `4.36.0` proofs, and read-only unit tests are sealed in this directory with complete SHA-256 verification (`SHA256SUMS.txt`, zero unlisted files, zero `.lake/` build cache committed):

- **C++20 Multi-Pole Simulator:** `sim_10b_thucydides.cpp` (compile with `g++ -O3 -std=c++20 -fopenmp -march=native -ffp-contract=off -Wall -Wextra`)
- **Sharded 10B Runner & Exact Merger:** `run_10b_sharded.sh`, `merge_shards_10b.py`, `shards/shard_00.json .. shard_15.json`, `thucydides_10b_merged_report.json` (`sha256: 306497edef92bd0f25676f9639d87d1d58136a744002fd9e10c0d89bf893d06b`)
- **Pure-Core Lean `4.36.0` Proofs:** `lean4/lean-toolchain`, `lean4/lakefile.lean`, `lean4/lake-manifest.json`, `lean4/ThucydidesTrap.lean`, `lean4/CheckAxioms.lean`, `lean4/VERIFICATION.txt`
- **Read-Only Independent Verification Suite (`8` tests):**
  ```sh
  sha256sum -c SHA256SUMS.txt
  python3 -B -m unittest -v test_thucydides_10b.py
  ```
