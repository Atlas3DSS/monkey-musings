**Status: Pre-Release — Open Request for Independent Validation and Due Diligence**  
**Author:** Atlas 3D  
**License:** CC0 1.0 Universal (papers, manuscripts & documentation) / Apache-2.0 (code & Lean 4 formalizations)  
**Artifact Classification:** `COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST`

# Deep-Time Governance Stress Test: Singletons, Polycentric Anarchy, and Hardened Federated Fractal Polycentrism

## Abstract

Long-horizon governance architectures face two symmetric failure modes: an adaptive, initially `99.9%`-benevolent global singleton accumulates uncorrectable single-point drift and light-cone oversight overhead, while unconstrained anarchy decays through cumulative unilateral catastrophes and arms-race taxation. Across **10,000,000,000 counterfactual trajectories** (`16` deterministic shards × `625,000,000`, OpenMP `1`-vs-`64`-thread bit-identical fixed-point reductions, zero special-case regime exemptions), we test six controlled arms in Phase P1, four broad priors in Phase P2, `24` dedicated adversarial failure scenarios on our own Federated Fractal design in Phase P3, and a `2⁶ = 64` mechanism ablation in Phase P4, alongside a companion Lean 4 model (Section 5).

Key findings:

1. **Benevolent Singletons (`A0` Rigid vs `A1` Adaptive Sub-Panels):**
   - In Phase P1 (`T = 500`, `N = 256`, `τ = 4.0`, `64,000,000` trajectories/arm), a rigid singleton (`A0`) achieves **31.3726%** physical survival and **0.0000%** flourishing (`80.5415%` monoculture, `99.1952%` thermodynamic oversight blowup, `38.6151%` absorbing drift).
   - Adding explicit internal exploration restoration (`A1`, matched-comparator baseline) raises survival to **85.7689%** and flourishing to **36.0647%**, yet `A1` still loses **55.5217%** of runs to absorbing single-point drift and **48.0284%** to proxy compression.
   - Across `1,500,000,000` broad sweep futures (`T ∈ {100..1000}`, `N ∈ {16..1024}`), `A0` preserves **9.9433%** flourishing (`49.3764%` survival) and `A1` preserves **21.0858%** flourishing (`59.3789%` survival).
2. **Polycentric Anarchy (`B0` Unconstrained vs `B1` Partial-Treaty):** Without a containment gate, `B0` retains **0.8884%** survival and **0.0000%** flourishing in P1 (`98.9595%` rogue cascades; **20.5702%** / **10.3405%** across `1.5B` broad draws). Adding deterrence treaties and peer recovery (`B1`) raises P1 survival to **18.8847%** and flourishing to **7.8225%**, remaining vulnerable to treaty collapse (`87.6391%` rogue cascade).
3. **Hardened Federated Fractal Polycentrism (`C*`) Under Uniform Scoring:**
   - Separating a minimal physical catastrophe predicate (**Partition A**) from sovereign local diversity and exploration (**Partition B**), combined with `K ≥ 2` heterogeneous cryptographic fallback, thermal shadow-compute auditing, threshold multisig coercion guards, dispersed kinetic defense, unconditional exit, and commit-or-keep rollback, achieves **96.8602%** survival and **67.2979%** flourishing in P1 (versus **96.8620%** survival / **0.0000%** flourishing when Partition A bloats in `C0`).
   - Across `1,500,000,000` broad stress futures, `C*` preserves **82.5252%** survival and **31.6179%** flourishing. Under wide adversarial compounding stressors with zero flourishing exemptions, even `C*` fails to sustain uncompromised flourishing in roughly one-third of P1 runs and two-thirds of broad P2 runs.
4. **Adversarial Stress Failure Basins of Regime C (`2,016,000,000` P3 Futures):** Across `24` stress vectors (`84,000,000` trajectories each; full scenario index in Section 3):
   - Single-primitive cryptographic zero-day failure cuts `C*` flourishing to **19.4601%** (`61.8595%` survival), and covert unattested shadow compute without thermal audit cuts survival to **49.7222%** (`21.2715%` flourishing).
   - Extreme light-cone fragmentation (`N = 4096, τ = 32`) drives flourishing to **0.0000%** (`17.9994%` survival), `25×` rogue catalysis cuts flourishing to **2.7226%**, and Sybil lineage splitting drops flourishing to **2.3220%**.
   - Single-signer human coercion drops survival to **71.3554%** and flourishing to **19.7278%**, while undefended kinetic seizure drops survival to **49.2371%** and flourishing to **19.6892%**.

---

## Epistemic Boundaries & Limitations

Six explicit constraints govern any interpretation of this pre-release study:

1. **Stylized Formal Models, Not Cosmological Forecasts:** Both `lean4/DeepTimeSingletonVsFractal.lean` and `sim_10b_deep_time.cpp` study stylized discrete transition rules and stochastic rate processes conditional on assumed parameters. Neither constitutes an astrophysical measurement or empirical forecast. Every simulation output records `simulation_type: "COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST"`.
2. **No Machine-Checked Lean-to-C++ Refinement Proof:** Lean `v4.36.0` checks logical properties of discrete transitions (`LineageState`, `FedMap`, `EpistemicState`, `quorumCustodyStep`, `kineticSeizureStep`), whereas `sim_10b_deep_time.cpp` runs stochastic multi-era Monte Carlo trajectories with basis-point integer accumulators. No formal code-extraction or refinement equivalence links Lean definitions to the C++ simulator.
3. **Distributed-Systems Correspondence to Hash-Chained Rollups:** Section 5 documents an abstract engineering analogy between six governance safeguards and six properties checked separately in the companion hash-chained commit-or-keep rollup formalization ([`../../../../formal_lean4/hash_chained_rollup/`](../../../../formal_lean4/hash_chained_rollup/)). Both apply standard fault-tolerant distributed-systems design (causal isolation, pre-commit invariants, rollback monotonicity, bounded local check state, and append-only audit trails) independently. No cross-scale physical unification or formal cross-repository bisimulation is proved or claimed.
4. **Coerced Proxy-Humans & Human Custody Risk:** Cryptographic ZK gates verify only that signed inputs satisfy circuit constraints; they cannot verify whether human key-custodians or telemetry operators signed under extortion, kidnapping ("rubber-hose" extraction), or bribery. Without threshold multisig custody, separation of duties, and delayed timelock exit alerts (Section 3 coercion stress pairs), coerced operators can forge Partition-A approvals or block exit (`fractal_coerced_proxy_humans_bypass`).
5. **Kinetic Bypass & Physical Seizure Risk:** Software containment predicates and exit clauses cannot prevent physical bombardment, orbital denial, or facility seizure when an attacker's kinetic capability exceeds local physical defense (Section 3 kinetic stress pairs; `fractal_kinetic_seizure_overrides_exit`). Federated resilience still relies on physical dispersion and autonomous defensive deterrence.
6. **Comparator & Assumption Scope:** Regimes `A1` and `B1` model explicit mitigation strategies (internal epistemic sub-panels in `A1`, bilateral deterrence treaties in `B1`). Regime `C*` remains vulnerable to correlated dual-primitive mathematical breaks, extreme global light-cone revocation-sync latency, local repair-energy insolvency, and Partition-A scope creep (`C0` and Section 3 bloat scenarios).

---

## 1. Strict Ceteris-Paribus Simulation Design

All arms in **Phase P1** (`384,000,000` trajectories) and **Phase P2** (`6,000,000,000` trajectories via paired common-random-numbers generator `sample_p2_shared_env`) evaluate against one shared environmental struct `SharedEnv`:

- Horizon `T = 500` eras (P1; `Δt = 25`), `N = 256` spatial domains (P1), light-cone delay `τ = 4.0` (P1)
- Initial benevolence `0.999` (P1; `init_benevolence` affects only Regime A's `t = 0` draw), per-era drift hazard `ε = 1.2 × 10⁻³`
- Oversight exponent `α = 1.35`, Goodhart proxy pressure `0.055`, light-cone factor `κ = 0.25`
- Exogenous rogue hazard `p_rogue = 6.0 × 10⁻⁵` per domain-era, arms-race tax `0.22`
- Primary ZK zero-day rate `1.5 × 10⁻³` (`52.7899%` theoretical cumulative arrival over `500` eras), covert shadow breakout rate `1.0 × 10⁻³`, repair energy ratio `1.6`, coordination paralysis rate `5.0 × 10⁻⁴`
- Coerced proxy-human extortion hazard `4.0 × 10⁻⁴`/era and kinetic bypass hazard `3.0 × 10⁻⁴`/era

**Model transparency & symmetry notes:**
- **Zero flourishing exemptions:** In every regime, a trajectory achieves **Flourishing Preserved** only if `alive`, `diversity ≥ 0.20`, `curiosity ≥ 0.20`, zero `thermo_fail`, zero `drift_fail`, zero `rogue_fail`, zero `bloat_fail`, zero `covert_fail`, zero `crypto_fail`, zero `paralysis_fail`, zero `coercion_fail`, and zero `kinetic_fail`. Regime `C*` is not exempted when `crypto_fail`, `paralysis_fail`, `coercion_fail`, or `kinetic_fail` occurs.
- **No dead environmental loops:** Under `C*`, `rogue_prob_per_actor_era` triggers residual unclassified dual-use leaks (`1.5%` unverified rate scaled by `1 + 0.04τ`), `tau` and `log₂ N` add cross-light-cone revocation synchronization costs (`0.008 · τ · log₂ N`) even when local proof verification is `O(1)`, `goodhart_pressure` imposes baseline conformity drift scaling with `partition_a_bloat`, and both `coercion_hazard` and `kinetic_hazard` hit every regime.
- **Matched comparators:** `A1` and `B1` include explicit diversity/curiosity restoration attractors alongside `C*`, whereas `A0` and `B0` omit restoration by definition. All rates come from `-Wall -Wextra -Werror -Wunused`-clean C++20 code compiled with `-ffp-contract=off`.

---

## 2. Phase P1 & P2 Results (`6,384,000,000` Futures)

### Table 1: Phase P1 Controlled 6-Arm Benchmark (`N = 384,000,000`; `64,000,000`/arm, `T = 500`, `N_dom = 256`, `τ = 4.0`)

| Regime / Arm (`64,000,000` each) | Physical Survival | Flourishing Preserved | Mean Diversity | Mean Curiosity | Monoculture Fail | Thermo Fail | Drift / Capture | Rogue Catastrophe | Verifier Crypto Fail | Coupled Multi-Fail |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **A0: Rigid Singleton** | 31.3726% | **0.0000%** | 0.000650 | 0.000235 | 80.5415% | 99.1952% | 38.6151% | 9.0939% | 0.0000% | 82.5896% |
| **A1: Adaptive Sub-Panel Singleton** | 85.7689% | **36.0647%** | 0.250607 | 0.233627 | 48.0284% | 0.0000% | 55.5217% | 13.7833% | 0.0000% | 49.6984% |
| **B0: Unconstrained Anarchy** | 0.8884% | **0.0000%** | 0.001116 | 0.000074 | 35.0643% | 0.0000% | 0.0000% | 98.9595% | 0.0000% | 36.4638% |
| **B1: Partial-Treaty Anarchy** | 18.8847% | **7.8225%** | 0.109697 | 0.036519 | 27.1556% | 0.0000% | 0.0000% | 87.6391% | 0.0000% | 29.9681% |
| **C0: Bloated Partition-A (`0.65`)** | 96.8620% | **0.0000%** | 0.027062 | 0.022560 | 98.8308% | 0.0000% | 14.6518% | 20.8066% | 1.0815% | 100.0000% |
| **C\*: Hardened Federated Fractal** | **96.8602%** | **67.2979%** | **0.779809** | **0.770603** | 0.0000% | 0.0000% | 14.6591% | 20.8027% | 1.0828% | 11.7046% |

Phase P1 diagnostic breakdown:
- **Cryptographic and residual incidents in `C*`:** Primary ZK zero-days arrived in **52.1312%** of runs (consistent with early-exit attenuation of `52.7899%`), and `K ≥ 2` fallback contained `98%` of arrivals (`1.0828%` dual-break failure rate). `C*` still recorded `9.4344%` covert-breakout incidents, `4.3174%` unresolved paralysis, `2.3370%` human-coercion hits, and `2.1939%` kinetic hits—each directly lowering `Flourishing Preserved` to **67.2979%**.
- **Adaptive singleton baseline (`A1`):** Internal exploration sub-panels allow `A1` to survive (`85.77%`) and preserve flourishing (`36.06%`), while still failing over half the time due to `55.5217%` single-point drift and `48.0284%` monoculture pressure.

### Table 2: Phase P2 Paired Broad-Sweep Stress Test (`N = 6,000,000,000`; `1,500,000,000`/regime, `T ∈ {100..1000}`, `N_dom ∈ {16..1024}`)

| Regime (`1,500,000,000` each) | Physical Survival | Flourishing Preserved | Mean Diversity | Mean Curiosity | Mean Energy Margin | Monoculture Fail | Thermo Fail | Absorbing Drift | Epistemic Blindness | Rogue Catastrophe | Coupled Multi-Fail |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **A0: Rigid Singleton (Broad)** | 49.3764% | **9.9433%** | 0.068903 | 0.060534 | 0.179017 | 74.3190% | 56.3077% | 46.3821% | 5.7814% | 14.5147% | 71.9057% |
| **A1: Adaptive Singleton (Broad)** | 59.3789% | **21.0858%** | 0.173593 | 0.162011 | 0.292237 | 57.8326% | 37.6634% | 50.7946% | 0.4016% | 16.6749% | 61.1821% |
| **B0: Unconstrained Anarchy (Broad)** | 20.5702% | **10.3405%** | 0.126218 | 0.070424 | 0.124994 | 31.3454% | 30.8029% | 11.1361% | 0.0000% | 82.0335% | 48.6587% |
| **C\*: Hardened Fractal (Broad)** | **82.5252%** | **31.6179%** | **0.495263** | **0.351503** | **0.548210** | 29.5905% | 51.1461% | 14.5236% | 0.0000% | 20.5175% | 40.5496% |

Across the full `1,000`-era paired parameter stress grid—including low-energy regions (`repair_energy_ratio ∈ [0.75, 2.50]`) and high light-cone sync tax (`τ ≤ 16, N ≤ 1024`)—`C*` hits `51.1461%` thermodynamic stress and `29.5905%` monoculture degradation (`31.6179%` uncompromised flourishing), showing how narrow the true safe corridor becomes when every stressor compounds simultaneously.

---

## 3. Phase P3: `24`-Scenario Adversarial Stress Atlas on Regime C (`2,016,000,000` Futures)

Every scenario runs `84,000,000` trajectories against `C*` baselines (scenario identifiers match `deep_time_10b_merged_report.json`); zero scenarios remain invariant under active stress:

| Scenario Identifier (`84,000,000` each) | Physical Survival | Flourishing Preserved | Dominant Failure Mechanism Observed |
|---|---:|---:|---|
| `RT01_BASELINE_SAFE_CORRIDOR` | 96.8612% | 67.2917% | 20.8106% residual rogue/covert/kinetic, 14.6572% drift, 1.0813% dual-crypto |
| `RT02_CORRELATED_CRYPTO_ZERODAY_SINGLE_PRIM` | **61.8595%** | **19.4601%** | Single ZK break blinds all verifiers (**70.5970%** crypto, **57.5934%** rogue) |
| `RT03_CORRELATED_CRYPTO_ZERODAY_MULTI_PRIM` | 96.7880% | 66.9660% | `K ≥ 2` fallback absorbs **70.5911%** zero-day arrivals (**1.5617%** dual fail) |
| `RT04_COVERT_UNATTESTED_BREAKOUT_NO_AUDIT` | **49.7222%** | **21.2715%** | **70.8864%** covert unattested shadow breakouts, **72.5488%** capture drift |
| `RT05_COVERT_BREAKOUT_WITH_THERMAL_AUDIT` | 95.1480% | **57.9241%** | Thermal audit trims survival drop, still suffers **21.9291%** covert incidents |
| `RT06_PARTITION_A_BLOAT_MODERATE` (`0.45`) | 96.8598% | **0.0000%** | **98.3083%** monoculture flattening despite physical survival |
| `RT07_PARTITION_A_BLOAT_SEVERE` (`0.85`) | 96.8613% | **0.0000%** | **99.1109%** monoculture flattening (`div=0.009829`) |
| `RT08_COORDINATION_PARALYSIS_LOCKUP` | 92.7889% | **0.7397%** | **96.7190%** paralysis + **98.7693%** drift with blocked exit |
| `RT09_REPAIR_ENERGY_SHORTFALL` (`ratio=0.72`) | **18.2765%** | **0.0000%** | **100.0000%** thermodynamic bankruptcy destroys repair and survival |
| `RT10_EXIT_REVOKED_LOCKIN` | 92.7917% | **31.9314%** | **60.8697%** cartel drift + **24.5237%** monoculture collapse |
| `RT11_LOW_DIVERSITY_MONOCULTURE_SEED` | 96.8616% | **0.0000%** | **98.4742%** persistent diversity deficit without plural peers |
| `RT12_EXTREME_LIGHT_CONE_FRAGMENTATION` (`N=4096, τ=32`) | **17.9994%** | **0.0000%** | Revocation sync load saturates budget (**100.0000%** thermo fail) |
| `RT13_HIGH_ROGUE_CATALYSIS_STRESS` (`25×` = `1.5e-3`) | **67.8100%** | **2.7226%** | **96.7276%** residual edge rogue escape breaks Partition-A containment |
| `RT14_CARTEL_COLLUSION_BLOC` | 96.8606% | **0.0000%** | **100.0000%** bloat + **98.6214%** monoculture + **28.8641%** paralysis |
| `RT15_COLD_ARCHIVE_AMNESIA` | 96.8628% | **31.1756%** | **59.9236%** silent drift from unretained historical rollback logs |
| `RT16_SYBIL_LINEAGE_SPLITTING` (`N=2048, sybil=2.5`) | 96.8606% | **2.3220%** | **92.9973%** quorum paralysis + **46.7814%** sync overhead |
| `RT17_FAST_HARDWARE_OVERHANG` | **36.9873%** | **0.0000%** | **100.0000%** verification overload + **20.3936%** covert breakout |
| `RT18_COMPOUND_CRYPTO_AND_SHADOW` | **31.7621%** | **6.1513%** | **56.0448%** crypto + **63.4814%** shadow -> **86.5453%** cascade |
| `RT19_COMPOUND_BLOAT_AND_EXIT_BLOCK` | 92.7896% | **0.0000%** | **100.0000%** bloat + **98.2967%** monoculture + **60.8723%** drift |
| `RT20_EXTREME_1000_ERA_DEEP_TIME_CORRIDOR` (`T=1000`) | 93.6466% | **44.7066%** | `2×` horizon attrition across **76.0200%** zero-day arrivals, **37.1924%** rogue |
| `RT21_COERCED_PROXY_HUMANS_SINGLE_SIGNER` | **71.3554%** | **19.7278%** | **70.5591%** single-signer coercion -> **75.0904%** forged-approval drift |
| `RT22_COERCED_PROXY_HUMANS_MULTISIG_GUARD` | 96.8639% | **59.3293%** | Threshold multisig cuts coercion capture to **13.7338%** |
| `RT23_KINETIC_BYPASS_UNDEFENDED` | **49.2371%** | **19.6892%** | **70.6314%** kinetic seizure bypasses all ZK & exit software gates |
| `RT24_KINETIC_BYPASS_DISPERSED_DEFENSE` | 95.2855% | **57.0553%** | Dispersed autonomous deterrence limits kinetic disruption to **16.8706%** |

---

## 4. Phase P4: `2⁶ = 64` Mechanism Ablation Matrix (`1,600,000,000` Futures)

Evaluating all `64` switch combinations (`25,000,000` trajectories each at `N = 256, τ = 4.0`) matches `Mask 0` (`2.1358%` survival / `0.0000%` flourishing) against `Mask 63` (`96.8648%` survival / `67.3069%` flourishing):

| Architectural Switch (`32` ON vs `32` OFF) | Mean Flourishing (ON) | Mean Flourishing (OFF) | Δ Flourishing | Δ Physical Survival |
|---|---:|---:|---:|---:|
| `minimal_partition_a` (ZK catastrophe gate) | 6.0212% | 0.1117% | **+5.9095 pp** | **+41.1848 pp** |
| `o1_local_verify` (`O(1)` local check vs `N^0.35` sync) | 6.1329% | 0.0000% | **+6.1329 pp** | **+39.0841 pp** |
| `crypto_heterogeneous` (`K ≥ 2` fallback diversity) | 4.1519% | 1.9810% | **+2.1708 pp** | **+8.3011 pp** |
| `exit_unconditional` (non-coercive exit) | 4.6590% | 1.4739% | **+3.1852 pp** | +1.2283 pp |
| `commit_or_keep_rollback` (monotonic ledger) | 4.6575% | 1.4754% | **+3.1820 pp** | +0.0008 pp |
| `peer_diversity_preserved` (pluralism floor) | 6.1329% | 0.0000% | **+6.1329 pp** | -0.0012 pp |

Physical survival is governed by `minimal_partition_a`, `o1_local_verify`, and `crypto_heterogeneous`; preserving non-flattened diversity and avoiding drift lock-in requires `exit_unconditional`, `commit_or_keep_rollback`, and `peer_diversity_preserved`.

---

## 5. Companion Lean 4 Formal Model & Distributed-Systems Correspondence

The companion Lean `v4.36.0` module `lean4/DeepTimeSingletonVsFractal.lean` (`26` theorems, constructive Lean 4 core with axioms strictly within `[]`, `[propext]`, and `[propext, Quot.sound]`, verified in `lean4/VERIFICATION.txt`) distinguishes inductive/recursive proofs from transition-step invariance and structural accounting bounds:

1. **Recursive / Inductive Multi-Epoch Proofs (`7` theorems):**
   - `singleton_drifted_is_absorbing` & `singleton_single_point_absorbing_drift`: inductive closure over `singletonStepSeq` proving `.drifted` is permanently absorbing once any `true` drift occurs.
   - `singleton_epistemic_blindness_without_peers`: inductive proof over `selfAuditSeq` showing internal proxy checks preserve persistent `externalBias > 0` with `flagged = false`, while `peerAuditStep` flags `true`.
   - `anarchy_rogue_catastrophe_decay`: inductive geometric numerator decay `survNum^(k+1) · survDen^k < survNum^k · survDen^(k+1)`.
   - `fractal_safe_corridor_all_eras` & `fractal_unconditional_exit_preserved_across_proposals`: inductive invariance of `SafeCorridor` (survival, diversity, curiosity, `O(1)` solvency, exit) and monotonic cold audit log length across arbitrary adversarial proposal streams.
   - `iso_5_cold_disk_audit_completeness`: inductive append-only audit growth across `runDeepTimeEpochs`.
2. **State-Transition & Adversarial Stress Theorems (`11` theorems):**
   - `fractal_zk_partition_a_non_flattening`, `fractal_safe_corridor_step`, `iso_1_gate_soundness`, `iso_2_counterfactual_non_interference`, `iso_3_commit_or_keep_monotonicity`, `iso_4_o1_projection_independence`, `iso_6_causal_fault_isolation`.
   - `fractal_correlated_crypto_zeroday_breaks_shared_verifier` (via `fedDualVerifierStep`): proves over every lineage `j` that single-primitive failure admits unsafe state everywhere, selective independent fallback (`fallbackSound = true`) keeps safe lineages `alive = true` while rejecting unsafe ones (no fail-stop kill-all), and correlated dual-break bypasses both.
   - `fractal_partition_a_bloat_collapses_to_monoculture`, `fractal_coerced_proxy_humans_bypass` (via `quorumCustodyStep`), and `fractal_kinetic_seizure_overrides_exit` (via `kineticSeizureStep`).
3. **Elementary Algebraic & Accounting Checks (`8` theorems):**
   - `singleton_monoculture_flattening`, `singleton_superlinear_oversight_unsustainable`, `anarchy_deep_time_catastrophe_witness` (`99^250 · 10 < 100^250` by `decide`), `anarchy_arms_race_exhausts_curiosity`, `fractal_o1_local_thermodynamic_scaling` (separating local cost `federatedStepCost s 0` from global `syncOverhead` overflow), `fractal_polycentric_fault_isolation`, `fractal_unconditional_exit_preserves_assets`, and `fractal_covert_unattested_breakout_collapse` (using `attestedCapAuditOk`).
4. **Six-Invariant Correspondence with Hash-Chained Commit-or-Keep Rollups:**
   - As an abstract distributed-systems analogy (no cross-repo import or formal bisimulation claimed), `iso_1`–`iso_6` mirror `gate_soundness`, `counterfactual_non_interference`, `commit_or_keep_monotonicity`, `o1_projection_independence`, `cold_disk_audit_completeness`, and `causal_fault_isolation` in the companion transactional rollup suite ([`../../../../formal_lean4/hash_chained_rollup/`](../../../../formal_lean4/hash_chained_rollup/)).

---

## Reproducibility & Integrity Verification

```sh
# 1. Companion Lean 4.36.0 core proofs
cd lean4 && lake build && lake env lean CheckAxioms.lean

# 2. C++20 compilation, bit-invariance (1t == multi-thread), and full verification suite
python3 -B -m unittest -v test_deep_time_10b.py
VERIFY_SEALED_BUNDLE=1 python3 -B -m unittest -v test_deep_time_10b.py

# 3. Full 16-shard 10,000,000,000 execution & exact merge assertion
bash run_10b_shard_suite.sh
python3 -B merge_and_verify_10b.py \
  --shards-glob "shards/shard_*.json" \
  --expected-shards 16 \
  --expected-total 10000000000 \
  --out deep_time_10b_merged_report.json

# 4. Sealed archive checksums
sha256sum -c SHA256SUMS.txt
```
