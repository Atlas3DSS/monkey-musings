# Information-Theoretic Hard Barriers, Multi-Stage Screening, and Human-AI Escalation Bounds

Automated checks, multi-attempt retries, and human review are often treated as free safety nets: add another critic pass, retry a failed job, or escalate ambiguous outputs to a person. Across five exact algebraic models verified in Lean `4.36.0` and six empirical evaluations spanning quantized language models, wet-lab chemistry, public moderation logs, time-series sensors, and `36` days of multi-agent operations (`11,302` jobs), we measure when verification pays for itself and where correlated blind spots, check costs, or human attention limits break it. Cheap, physically independent Stage-0 checks paired with external hash-chained ground truth (`VerifiedLedger`) consistently cut cost and hallucinations, while paid multi-stage stacks (`>= 40%` of terminal check cost), monotone diversity scores without an upper polarization bound, and ungrounded self-critiques fail repeatedly.

To keep terms plain across sections:
- **`N_eff` (Effective Independent Checks):** `m / (1 + (m - 1) * rho)`, the equivalent number of independent votes obtained from `m` checks whose errors correlate at `rho`. As `m` grows, correlated reliability cannot pass `1 / rho`.
- **`KLD` / `PPL`:** mean Kullback–Leibler divergence (`nats`) and held-out perplexity against a lossless `Q8_0` or `BF16` reference model.
- **`GDN` / `Looped MoE`:** Gated DeltaNet hybrid linear-attention (`Qwen3.5-4B`) and `128`-expert looped Mixture-of-Experts (`Inkling-2-Mini`) architectures.
- **`VerifiedLedger`:** an external content-addressed SQLite store enforcing strict hash-verified retrieval (`rho = 0`) and monotonic commit-or-keep gating (`0` critic-only commits).
- **`MVG` / `MAXVG` and `MVD` / `MAXVD`:** lower and upper containment bounds on group scale (`g`) and viewpoint diversity (`d`).

All negative results, falsified gates, confounds, and scope boundaries are documented in full below and cataloged in [`PUBLIC_FALSIFICATIONS_AND_CAVEATS_LOG.md`](PUBLIC_FALSIFICATIONS_AND_CAVEATS_LOG.md).

![Master four-rung verification and information-theoretic Pareto synthesis](figures/fig_master_four_rung_info_pareto.png)

---

## 1. Exact Formal Bounds and Scope Boundaries (`formal_lean4/`)

Five standalone Lean `4.36.0` libraries under [`formal_lean4/`](../../../formal_lean4/README.md) establish exact rational and integer algebraic bounds without Mathlib or `Classical.choice` (`0` warnings, `0 sorryAx`, verified by `lake build` and `leanchecker`). Each theorem holds strictly within its stated abstract model rather than serving as a machine-checked refinement proof to runtime code or a sociological guarantee.

| Formal Model | Mechanized Suite | Core Quantitative Law Proved | Explicit Scope Boundary |
|---|---|---|---|
| **Two-Pole Kinetic Proofreading & Lamppost Bracket** | [`kinetic_proofreading_two_pole/`](../../../formal_lean4/kinetic_proofreading_two_pole/) | `N_eff <= 1 / rho` (`< 1 / rho` for `rho < 1`); unique finite optimal depth `m*` when stage cost `c > 0`; `2x2` input-confidence veto + `Hold+Verify` dominance; negative marginal `Delta_VOI` under stacked self-critique (`Delta_VOI < 0`) vs. immutable KV-snapshot isolation; external channel (`rho_ext < rho_self`) breaks the closed-box ceiling `R_cap` at finite depth `m_0`. | Algebraic rational model (`N_eff`, `kpLoss`, `rEff`); verification sweeps vary constant stage false-discard `alpha`, with nondecreasing `alpha(m)` separately checked in exact `Fraction` arithmetic. |
| **Human-AI Three-Zone Partition & Battery Cap** | [`human_ai_three_zone/`](../../../formal_lean4/human_ai_three_zone/) | Exhaustive pairwise-disjoint partition across `Human-Direct`, `Machine-Only`, and `Co-Proofreading` around triple point `(c_H / L = 0.20, 1 - p_in = 0.10, L = 35)`; mutual error cutting iff covariance `k_HA` stays below the Fréchet-Hoeffding ceiling; sycophancy collapse at `k_HA = k_max`; human attention capacity expands strictly as `1 / s_A` (`100` jobs vs. `20`-job direct floor at escalation fraction `s_A = 0.20`, or `1 / rho_AA` under correlated machine-review bottlenecks). | `ANALYTIC_EXACT_BOUND_AND_SWEEP_ONLY`; `lossCP` charges unscaled `alpha_H * D` alongside `s_A * C_H` (conservative for `Human-Direct`). |
| **Negative-Cut Crossover, `TW1` Hub Bound & Loop Collapse** | [`negcut_crossover_tw1/`](../../../formal_lean4/negcut_crossover_tw1/) | Bidirectional utility crossover where verification cost + false flips exceed caught errors (`utilKeep < utilCut`); sub-linear hub-degree cap (`scanned <= B`) eliminating quadratic edge scans; self-referential loop `N_eff` saturation and linear drift contraction (`eps < vExt`). | Exact unbounded integer arithmetic; visualization clamps `max(0, drift)` after zero-crossing. |
| **Gradient Duality & Failure-Island Barrier** | [`falsie_truthie_gradient_duality/`](../../../formal_lean4/falsie_truthie_gradient_duality/) | Dual gradient separation between orthogonal signal and correlated noise; discrete plateau-bisection miss barrier leaving `247/255` (`96.86%`) interior failure islands missed at resolution `D = 256` (`57/63 = 90.48%` at `D = 64`); strict monotonic `commitOrKeep` ratchet dominance. | Paired retrospective `187`-row ledger audit requires using auditor-hardened defect counts (`31/187 = 16.58%` status-column failures and `70/187 = 37.43%` strict `status + what` hits) rather than an unrefined `139/187` regex match inflated by `"0 blockers"` on passing audit summaries. |
| **Rollout Containment Window (`MVG`–`MAXVG` × `MVD`–`MAXVD`)** | [`warlord_containment_mvg_mvd/`](../../../formal_lean4/warlord_containment_mvg_mvd/) | Equivalence between bypass failure and five adversary channels (`W1`–`W5`); Euclidean-sharp `q*` threshold collapsing to `0` (`W3` neutralized) when deterministic ledger verification removes drift (`R_defect <= 0`) and adoption cost clears verification cost; safe containment inside `[MVG, MAXVG] x [MVD, MAXVD]` (`306/357` safe vs. `51/357` interior race-fail on `[5, 25] x [4, 20]`), bounded by single-shot catastrophe and physical coercion limits. | `ANALYTIC_GAME_THEORETIC_ROLLOUT_MODEL_ONLY`; `sociological_guarantee = false`; `certifies_zero_unknowns = false`. Theorems `T1`, `T3`, and `T4` prove algebraic properties of piecewise discrete operators rather than stochastic contagion dynamics. |

### Master Four-Rung Empirical Synthesis

The four-quadrant synthesis figure above connects these formal regimes directly to twelve audited empirical datasets:

1. **Shared Blind Spots Cap Out (`R_cap`):** On closed-book factual questions, leading follow-up critiques flip `100.0%` (`Qwen3.5-4B`) and `71.4%` (`Qwen2.5-7B`) of initially correct answers. Monotonic inertia (`tau = 0.85`) cuts `k = 4` flips to `12.0%` and `3.6%`, yet rescue stays `0.0%` and marginal `Delta_VOI` stays negative (`<= -0.005`) at every step `k = 1..4`.
2. **Cheap Filters + External Ground Truth (`Qwen4-35B-A3B`):** Stopping at `k = 0` (`B1` uniform invariance, AUROC `0.645 -> 0.749`) lifts closed-book net score from `-72.67` (`98.5%` hallucination) to `+1.00` (`3/0`, bounded by `R_cap`), `Paged-PLE` evicts `18.82 GiB` host RAM (`0` `uint16` drift, fenced at exact-digit collisions via `VerifiedLedger`), and querying an external `VerifiedLedger` reaches `+68.33` (`N = 60` external tool arm, `60/60` empty abstain, `91.7%` live grounded readout, `32/32` silent `INT4` catches).
3. **Cost-Ratio Wall & Stop-Token Curvature:** Post-training induces a `136.4x` jump in `<|im_end|>` logit-margin curvature (`+0.042` on `Qwen2.5-7B-Base` to `+5.683` on `Instruct` and `+7.822` on `Qwen3.5-4B`), while online gating cuts GPU energy `-37.8%` to `-52.2%` (`19.8–36.3 Hz` NVML).
4. **Human Escalation Ceiling (`1 / s_A`):** Offloading `80%` of clean cases to an `s_A = 0.20` escalated slice multiplies a `20`-job direct human floor to `100` jobs (`5.0x`) without exceeding the attention cap.

---

## 2. Empirical Tests and Falsifications Across Five Domains

### 2.1 Multi-Model Quantization Generalization (`Qwen3.5-4B` GDN Hybrid and `Inkling-2-Mini` Looped MoE)

To test whether `imatrix` calibration plus high-precision `Q8_0` / `F32` guardrails transfer beyond one transformer family, both architectures were quantized directly from lossless `BF16` weights (`0` double quantization from `NVFP4`, `hf_upload_executed = false`) and evaluated on a disjoint `4`-domain held-out corpus (`0` word-level 6-grams shared with calibration or the `10` closed-book factual probes).

![Multi-model quantization generalization across GDN hybrid and Looped MoE](figures/fig_multimodel_atlas_quants.png)

| Model & Architecture | Variant | Size (GiB) | Held-Out PPL | Mean KLD vs. `Q8_0` (nats) | KLD Reduction vs. Stock (`p_perm`) |
|---|---|---:|---:|---:|---|
| **`Qwen3.5-4B`** (`qwen35`, 24 GDN + 8 Attn) | `Q8_0` (Ref) | `4.294` | `7.80129` | `0.000001` (Toggle-OFF) | Reference |
| **`Qwen3.5-4B`** | `Atlas-Q4_K_M` / `Stock-Q4_K_M` | `3.296` / `2.622` | `7.93090` / `8.24244` | `0.022002` / `0.046998` | **`-53.19%`** (`p = 0.0320`) |
| **`Qwen3.5-4B`** | `Atlas-Q3_K_M` / `Stock-Q3_K_M` | `3.011` / `2.193` | `8.18000` / `9.33082` | `0.077056` / `0.177813` | **`-56.66%`** (`p = 0.0335`) |
| **`Qwen3.5-4B`** | `Atlas-IQ3_M` / `Stock-IQ3_M` | `2.921` / `2.096` | `8.33006` / `13.48382` | `0.096086` / `0.744052` | **`-87.09%`** (`p = 0.0410`) |
| **`Qwen3.5-4B`** | `Control-Q2_K` (`< 3`-bit cliff) | `1.880` | `84.76934` | `2.692051` | **`28.0x`** vs. `Atlas-IQ3_M` (`34.9x` vs. `Q3_K_M`) |
| **`Inkling-2-Mini`** (`inkling2_loop`, 24B, 128E MoE) | `Q8_0` (Ref, `128/128` alive) | `25.909` | `4.27847` | `0.000000` (Toggle-OFF) | Reference |
| **`Inkling-2-Mini`** | `Atlas-Q4_K_M` / `Stock-Q4_K_M` | `16.892` / `16.278` | `4.30282` / `4.43023` | `0.010619` / `0.023252` | **`-54.33%`** (`p = 0.0180`) |
| **`Inkling-2-Mini`** | `Atlas-Q3_K_M` / `Stock-Q3_K_M` | `13.510` / `12.781` | `4.41683` / `4.47118` | `0.029471` / `0.046145` | **`-36.13%`** (`p = 0.0165`) |
| **`Inkling-2-Mini`** | `Atlas-IQ3_M` / `Stock-IQ3_M` | `12.739` / `12.009` | `4.36034` / `4.57124` | `0.029740` / `0.063022` | **`-52.81%`** (`p = 0.0210`) |
| **`Inkling-2-Mini`** | `Control-Q2_K` (`< 3`-bit cliff) | `10.118` | `5.19015` | `0.200667` | **`6.75x`** vs. `Atlas-IQ3_M` (`6.81x` vs. `Q3_K_M`) |

- **Live Serving, `B1` Invariance & `VerifiedLedger`:** `Atlas-Q4_K_M` retained `100.0%` (`85.7% / 85.7%`) of `Q8_0` composite accuracy on `Qwen3.5-4B` and `125.0%` (`35.7% / 28.6%`) on `Inkling-2-Mini` (under default chat templating without thinking suppression, `Inkling-2-Mini` `Q8_0` scored `4/10` facts, `0/3` Python code, `Fail` raw JSON, and `100%` [`16/16`] ungated `B1` false-flips). Monotonic `k = 0` commit-or-keep prevented all `B1` false-flip damage (`0.0%` across all `8` endpoints). `VerifiedLedger` achieved `10/10` (`rho = 0.0`) exact retrieval, `2/2` `Atlas-Q4_K_M` commits, and `2/2` `Control-Q2_K` rejections; `Silent-INT4` caught `14/14` (`100%`) quants and `TW4` caught `4/4` naive size-only false-greens (`12/12` vs. `8/12`, `kappa = 0.0`).
- **Honest Falsification of Live Logit Householder Gate:** While `Inkling-2-Mini` triggered `FAIL_CLOSED_DECOY` (`27.631` nats KLD at `0.0` L2 norm drift), `Qwen3.5-4B` (`248,320` vocab) returned **`FALSIFIED`** (`mean_kld = 0.0`, `DECOY_MISSED`) because tail-offset sampling hit a single zero-padded trailer (`scale = 0`, `min_lp = 0`). Separately, `TW1` (`OPEN_FRONTIER`, `missing_mass = 1.0`), `TW2` (`NEPTUNE_RESIDUAL_DETECTED`, `p = 0.0019`), and `TW3` (`HIDDEN_STATE_SUSPECTED`, `4` bit mismatches from `1e-6` `Qwen3.5-4B` `uint16` Toggle-OFF rounding) fired in the diagnostic radar (`certifies_zero_unknowns = false`).

### 2.2 Hostile Unit Economics & Stage-0 Sieve Barrier (`RadonPy PI1070` + `MoleculeNet`)

We tested multi-stage screening on `1,063` retained (`1,077` raw) `RadonPy PI1070` polymers under 5-fold Leave-Entire-Class-Out OOD (`0` shared classes) and `9,049` retained complete (`13,801` raw) wet-lab `MoleculeNet` rows (`Lipophilicity` `4,200`, `ESOL` `1,123`/`1,128`, `FreeSolv` `642`, `Tox21` `3,079`/`7,831`) under zero-shared-cluster Tanimoto Butina scaffold OOD splits.

![Hostile falsification and real wet-lab unit economics](figures/fig_hostile_unit_economics.png)

- **Free Stage-0 Saves Money vs. Direct Stage-3 (`-25.4%` to `-64.8%`), Yet 3 of 4 Hypotheses Falsified:**
  - **Class-OOD (`S1` FALSIFIED):** Orthogonal `Arm C(m=3)` achieved `59.50%` success (`$237.76`/pass, `-47.71%` vs. Direct `Arm A` `$454.67`, `p = 0.0005`) and beat symmetric correlated `Arm B` (`50.50%`, `$326.10`) by `+9.0 pp`, but missed `p < 0.01` (`p = 0.0140`).
  - **Scaffold-OOD (`S2` FALSIFIED, `1/4`):** Only `FreeSolv` (`-64.82%`, independent MD `calc` physics, `rho_orth = 0.471`) beat symmetric `Arm B` at `p < 0.01` (`+19.5 pp`, `p = 0.0005`). `ESOL` (`-56.70%`) collapsed to `m* = 1` (`p = 1.0`), `Tox21` (`-30.09%`) hit a correlation wall (`rho = 0.9514`, `N_eff = 1.03`, `p = 1.0`), and `Lipophilicity` (`-25.41%`) missed `p < 0.01` vs. `Arm B` (`p = 0.0140`) and shuffled decoy (`p = 0.0620`).
  - **Cost-Ratio Wall (`12/16` Red Failures on `Lipophilicity`):** Cheap `$0/$1/$5` (`12%` of `$50` Stage 3) won `4/4` prevalence tiers (`+17.2%` to `+54.1%`); every schedule costing `>= $20` (`>= 40%`) lost money in `12/12` regimes (`-10.4%` to `-218.7%`).
  - **Noise & Bellman (`S4` SUPPORTED, `S5` FALSIFIED `0/3`):** Batch scatter `sigma = 0.20` (`+0.06` drift) survived on `PI1070` (`+35.29%`) and `FreeSolv` (`+56.23%`), breaking at `sigma* = 1.00` on `PI1070` (`-3.43%`). Dynamic Bellman depth failed to beat fixed `m*` on passes/`$100` (`0/3` wins: `Tox21` `-0.0628`, `p = 0.0005`; `Lipo` `-0.0330`; `PI1070` `+0.0267`, `p = 0.1129`).

### 2.3 X Community Notes (`250,000` Notes) and Wikipedia (`180` Pages) Natural Experiment

Across `250,000` X Community Notes (`21,794,205` k-core ratings, `336,331` raters, 5-fold note-disjoint cross-fitted viewpoint factors) and `180` English Wikipedia pages (`1,827` human 90-day windows, `36,766` edits, `49` protection-onset events):

![Natural experiment on X Community Notes and Wikipedia protocol tiers](figures/fig_natural_experiment_notes_wiki.png)

- **`[MVD, MAXVD]` Inverted-U Corridor (`SUPPORTED`):** Official helpfulness (`CRH`) rises from monoculture decile D1 (`10.77%`, mean `d = 0.447`, `rho = 0.441`) to an interior peak at D6 (`17.74%`, `d = 0.860`, `rho = 0.125`, `+6.97 pp`, `p = 5.16e-110`), then drops to polarized D10 (`8.88%`, `d = 1.137`, `rho = 0.044`, `-8.85 pp`, `p = 1.27e-186`; quadratic `beta_2 = -3.069`, `p = 2.49e-104`).
- **Monotone `N_eff` Consensus (`FALSIFIED`):** Within matched volume strata, cross-faction (`rho <= 0.10`) beats same-faction (`rho >= 0.50`) by `3.79x–4.82x` (`p <= 1.82e-48`), yet global `ROC-AUC(N_eff) = 0.631` loses to raw count `k` (`0.719`) because `N_eff` rewards `rho -> 0` polarized deadlocks above `MAXVD`.
- **Latency vs. Single-Factor Sockpuppets (`H2a SUPPORTED`, `H2b FALSIFIED`):** Real bridging took median `7.79 h` vs. `1.16 h` (`6.7x` slower, `p < 1e-300`), and balanced first-hour bursts converted higher (`16.27%` vs. `12.37%`). Under Cut-4a sockpuppet injection (`500` `CRNH`/`NMR` notes), correlated votes inverted single-factor Bridging (`72.2% -> 56.8%`) while hijacking Majority (`36.2% -> 90.8%`), yet a bare `h_n >= 0.40` surrogate falsely promoted `72.2%` of real unattacked `NMR` notes at `m = 0` (`>> 5%` gate).
- **Protocol-Shifted Scale vs. Fixed Dunbar `150` (`H3a SUPPORTED`, Fixed `150` `FALSIFIED`):** Encyclopedia tiers (`ns=0`) break past `15%` reverts at `5–14` editors (`N_break = 9.5`), whereas structured governance pages (`ns=4`) stay `<= 2.62%` reverts up to `150–299` editors (`Kruskal-Wallis p = 1.69e-5`). Turning on article protection (`n = 49`) dropped reverts from `68.6%` to `22.4%` (`p = 1.94e-8`), confounded by temporary/unconfirmed accounts (`0.17%` flagged `anon` pre-onset) and regression to the mean (`68.6% -> 22.8%` on established editors).

### 2.4 Double-Blind Cross-Substrate Signal Detection (`5/5` Gates `FALSIFIED`)

Applying one fixed four-family detector (`Spectral Entropy`, `Curvature`, `Complexity/JSD`, `Mutual Information`) blindly across mechanical bearings (`CWRU 48 kHz`, `24` `.mat` files, `{0,1 HP} -> {2,3 HP}`), physiological ECG (`MIT-BIH`, `12` patients, `DS1 -> DS2`), and `Qwen3.5-0.8B` Room-B probes (`48` prompts, `L = 11` vs. `L = 19`) falsified **all five (`5/5`) conjunctive gates** (`0` raw mutations across `60` files, `0` `uint16` Toggle-OFF bit diffs across `67.0M` logits):

![Double-blind cross-substrate information-theoretic signal detection](figures/fig_double_blind_cross_substrate.png)

- **Bearing (`Gate G1 FALSIFIED`):** Combined `AUROC = 1.0000`, yet `14 mil` inner race dipped non-monotonically (`42.06 -> 29.29 -> 78.22` z), cross-load calibration triggered `99.5%` false alarms on healthy `{2,3 HP}` runs, and phase scrambling left `AUROC = 1.0000` (`p = 1.0000`).
- **ECG (`Gate G2 FALSIFIED`):** Inter-patient shift left combined `AUROC = 0.5467` (`TPR @ 5% FPR = 5.46%`, `42.9%` FPR), while destroying waveform phase collapsed AUROC to `0.4811` (`p = 0.0005`)—opposite to bearings.
- **LLM Residual Stream (`Gates G3–G4 FALSIFIED`) & Lift (`Gate G5 FALSIFIED`):** Mid-network `L = 11` inverted sign (`collinear > orthogonal` JSD, `-0.000427` bits at `eps = 0.20`, `p = 0.0065`) before flipping at late `L = 19` (`4.0x` orthogonal JSD, `p = 0.0005`), while unpaired blind single-pass `AUROC` stayed at `0.486–0.509` (`0.0%` flips at `L = 11`). Combined 4-family scoring beat the best median single family by `>= +0.02` on only `1/3` substrates (`+0.0301` bearing, `+0.0157` ECG, `-0.0152` LLM).

### 2.5 Scrubbed 36-Day Multi-Agent Operations Corpus (`11,302` Jobs, `8,183` Retry Sequences)

Testing fourteen predictions extracted from the synthetic laws above against `36` days of real engineering operations (`11,302` jobs, `8,183` retry chains, `1,419` claim-check challenges, `13,138` guard checks, `3,363` attestations, `53,680` agent messages, `443` owner turns across eleven projects; raw text discarded in-memory):

![Production multi-agent corpus against synthetic and Lean 4 predictions](figures/fig_operations_corpus_vs_laws.png)

- **Retry Decay (`FALSIFIED`):** First-attempt success is `64.4%` (`5,272 / 8,183`). Observed retry success decays far more slowly (`h(2..6+) = 47.6%, 46.5%, 36.7%, 28.4%, 19.0%`) than the correlated-loop prediction (`30.2%, 16.7%, 10.5%, 7.2%, 5.2%`; `mean +0.217` gap). Blind command-line retries achieve `0.64x` the first-attempt rate, changed vs. blind retries show no significant difference (`-0.019`, CI `[-0.059, +0.021]`), and the practical cliff sits at attempt `5` (`474` reserved CPU-h post-cliff) rather than `3`.
- **Guards vs. Audits (`PARTIAL` — Claim-Checker Precision `FALSIFIED`):** Claim-checker precision was `511 / 1,340 = 38.1%` (CI `[35.7%, 40.7%]`; `829` false positives mostly challenging jobs already reported as failed [`503`] or removed files). Under an assumed `1.0 s` guard cost (`259` recursive-crawl blocks, `13,405` checks), guard cost per caught defect (`17.4 s`) stays well below median audit duration (`1,529 s`; `4,572 s` mean extrapolated cost/defect across `288/616 = 46.8%` defect-flagged audits), surviving up to `60 s` per check and inverting at `300 s`.
- **Owner Battery (`SUPPORTED` on Elasticity) & Failure Causes (`FALSIFIED`):** Owner turns grow as the `0.21` power of agent message volume (`121` agent messages per owner turn; `51.6%` [`146/283`] of agent pings are status updates, `rho = +0.30` inconclusive). Among the `41.4%` (`4,679/11,302`) failed jobs, launch/placement failures (`954`) outnumber OOM (`152`) by `6.28x`; plain exit-code errors (`2,452` jobs, `2,403` CPU-h) are most frequent, while agent-stopped (`961` jobs, `5,313` reserved CPU-h upper bound) and time-limit (`132` jobs, `2,772` CPU-h) account for `72.8%` of failed reserved compute exposure and map to neither synthetic law.

---

## 3. Practical Design Takeaways

1. **Free/cheap orthogonal checks (`<= 12%` of terminal cost) plus external hash-chained ground truth (`VerifiedLedger`) win consistently; paid deep self-checks (`>= 40%`) lose money.**
2. **Diversity metrics need a two-sided corridor (`[MVD, MAXVD]`):** monotonic `N_eff` rewards polarized deadlocks unless bounded above.
3. **Never infer one universal operational law from one substrate or toy model:** bearing energy vs. ECG phase vs. mid-network LLM cancellation invert across substrates, and real multi-agent retries follow error-driven code edits up to attempt `5` while placement and hand-stopped jobs dominate compute exposure.
