# Finite-Depth Subspace Obstructions, Blind Steady-Hum Cross-Talk Scaling, and Flat-Bundle Cross-Architecture Geometry

**Date:** `2026-12-02` | **Formal Verification:** `22` theorems in pure Lean 4.36.0 + `leanchecker` (`0` Mathlib, `0` `sorry`, standard core axioms only) | **Scope:** Finite-dimensional residual spaces ($\mathbb{R}^d$) and bounded-depth / bounded-horizon trajectories ($L, T$); makes no claim regarding the open invariant subspace problem on separable infinite-dimensional Hilbert spaces.

---

## Plain-English Summary (Two Rooms, One Building)

Running a waking language model alongside a simultaneous exact memory or compute bus inside the same forward pass is like running two rooms inside one building. Four concrete physical constraints decide whether those rooms stay isolated or corrupt each other, and whether representations from one building transfer cleanly to another:

1. **Rough BF16 rounding washout:** Adding a tiny signal ($\varepsilon^2$) onto an order-one background in BF16 wipes the signal out completely (`1 + 1/1024` rounds back to `1`). Dividing by $\varepsilon^2$ to recover the signal blows rounding error up as $\Theta(u/\varepsilon^2)$ — reaching `2.38e+09` relative error at $\varepsilon = 10^{-5}$ even when the operator is strictly contractive ($\|S\|_2 \le 0.814 < 1$).
2. **One shared volume knob vs. separate 4–12 KiB volume knobs:** Routing both rooms through a single shared normalization layer (`RMSNorm` or `LayerNorm`) lets the high-voltage memory bus turn down the waking room's volume until language output collapses (`KLD 6.19–10.67`, `0%–6.2%` top-1 match). Giving each room its own dedicated per-slot normalization parameters (`+4.125` to `+12.250 KiB` BF16 total) restores **`KLD = 0.0`**, **`max_abs_logit_diff = 0.0`**, **`100.00%`** exact bitwise match, and **`0/512`** memory bit errors across all **six** tested model families (`14/14` FP32 and BF16 runs).
3. **Loud clap (`L_inf` peak spike) vs. steady hum (`L_2` RMS):** When predicting how much cross-slot leakage breaks a `512`-bit zero-decay memory bank, measuring the single loudest outlier token (`L_inf` / `A_stat`) failed **`0/8`** on our first blind cross-family test because one outlier-heavy model (`SmolLM2`, kurtosis `17.62`) inflated peak amplitude without breaking bits proportionally. Switching to steady-hum average energy (`L_2` RMS) and retesting strictly blind on three brand-new architectures (`TinyLlama`, `OLMo-2`, `Pythia`) passed **`12/12`** cells inside tight `±1.5×` with **`0/12`** severe false-safe breaches (`12/12` safe under a `0.5×` deployment floor).
4. **Flat hallways across 17 models vs. local concept rooms:** Moving activations around closed `3`-model loops across `17` LLMs (from `1B` up to `1.45T`) returns to the starting point within finite-sample estimation noise (`0.57×` of the full-pipeline noise floor). Cross-LLM orthogonal transport behaves as a **globally flat bundle** — explaining why flat linear consensus hubs transfer `QMD` concept probes at `0.996` AUROC and stay most reliable under domain shift — while real nonlinear cross-model mismatch sits inside **piecewise-local concept neighborhoods** (`+5.66 pp` held-out retrieval gain under `K = 8` local tangent charts).

Every algebraic law behind these findings — exact binary round-to-nearest-even `fl_rne`, submultiplicative operator telescoping, heterogeneous nonlinear Lipschitz composition, and flat-bundle vs. harmonic sheaf holonomy — is machine-checked in standalone Lean 4.36.0 (`22` theorems across [lean4/isp_strict_v3/](lean4/isp_strict_v3/) and [lean4/hilbnet_holonomy/](lean4/hilbnet_holonomy/)).

---

## Master Pre-Registered Scorecard

Pre-registered prediction gate verdicts (`PASS`, `FAIL`, or `NULL`) are reported verbatim with zero post-hoc threshold edits and kept strictly separate from read-only verification status.

| Part | Pre-Registered Gate | Measured Outcome | Pre-Registered Prediction Gate Status | Independent Read-Only Verification |
|---|---|---|---|---|
| **I** | `H_S1` Constructive Lean 4 `fl_rne` + nonlinear composition | `16` theorems (`Lean 4.36.0`, `leanchecker` exit `0`), `0` `sorry`, standard axioms only | **PASS** | Verified read-only (`lake build` + `leanchecker`) |
| **I** | `H_S2` Strictly contractive `d = 3, Q = 171` + $\Theta(u/\varepsilon^2)$ | `max \|\|S\|\|_2 = 0.814472 < 1`, BF16 slope `-2.0004` (`R^2 = 0.999999`), `8/8` checks | **PASS** | Verified read-only (zero-code-reuse parity) |
| **I** | `H_S3` Co-active `Qwen3.5-0.8B` (`24L`) & `4B` (`32L`) + timing | `KLD = 0.0`, `100.00%` bitwise, `0/512` pers & scr BER; paired overhead `+2.36%/+1.14%` (`0.8B`), `+0.60%/-1.36%` (`4B`, RFL caveat in §1.3) | **PASS** | Verified read-only (raw timing arrays matched) |
| **I** | `H_S4a` Causal amplitude intervention (`Qwen3.5-0.8B`, `T = 64`) | RAM-bus (`v_rms = 8.926`): FP32 `-0.9634` (`R^2 = 0.9994`), BF16 `-0.9667` (`R^2 = 0.9988`); Raw L0 (`v_rms = 0.0415`): `-0.0863 / -0.0857` | **RAM-bus PASS / Raw L0 FAIL** | Verified read-only (log-log OLS matched) |
| **I** | `H_S4b` Initial blind cross-family (`SmolLM2` + `Granite-Micro`) | RMSNorm repair `2/2` exact (`KLD = 0.0`); `A_stat` `1/T` windows `0/8` tight `±1.5×`, `0/8` legacy `±2.5×` (med `0.160×`, `16/16` `< 1` floor) | **RMSNorm 2/2 PASS / Coupling FAIL** | Verified read-only (pre-load SHA-256 lock intact) |
| **II** | `H_L1a` / `H_L1b` Fresh blind `L_2` RMS (`12` unseen cells) | **`12/12`** tight `±1.5×` (`>= 9/12`), **`12/12`** legacy `±2.5×` (`>= 11/12`), GME `1.319×`, max err `1.496×`, `0/12` severe false-safe; `0.5×` floor `12/12` SAFE | **PASS / PASS** | Verified read-only (pre-download lock intact) |
| **II** | `H_L1c` Blind `L_2` RMS (`P1`) vs. legacy `1/T` `L_inf` (`P2`) | `P1` wins **`12/12`**, GME `1.319×` vs. `3.589×` (`P2`: `0/12` tight, `2/12` legacy) | **PASS** | Verified read-only (exact recomputation `< 1e-12`) |
| **II** | `H_L1d` Blind `L_2` RMS (`P1`) vs. horizon-matched `L_inf` (`P3`) | `P1` wins `5/12`, GME `1.319×` vs. `1.277×` (`P3` hits `8/12` tight, `4/12` severe false-safe up to `1.988×` on `OLMo-2`) | **FAIL** | Verified read-only (exact mechanism in §2.3) |
| **II** | `H_L2a` / `H_L2b` 3-norm co-active repair & collapse (`TinyLlama`, `OLMo-2`, `Pythia`) | `6/6` exact bitwise repair (`KLD = 0.0`, `0/512` BER); `3/3` families collapse under Shared & BALLAST (`KLD 6.19–8.31`, `top1 0.0%–6.2%`) | **PASS / PASS** | Verified read-only (`5/5` unit tests + parity) |
| **II** | `H_L2c` `LayerNorm` vs. `RMSNorm` mutex (`h_B = 0`) ratio `> 100×` | Pythia FP32 KLD `1.347e-04` vs. TinyLlama `2.109e-06` (`63.9×`) and OLMo-2 `5.758e-12` (`2.34e+07×`) | **FAIL** | Verified read-only (eps + `h0_rms` mechanism in §2.4) |
| **III** | `H_H1` Pure-Lean 4 bundle holonomy & Householder $O(r)$ | `6` theorems (`Lean 4.36.0`, `leanchecker` exit `0`), `0` `sorry`, standard axioms only | **PASS** | Verified read-only (`lake build` + `leanchecker`) |
| **III** | `H_H2` `17`-LLM Zone-2 cycle holonomy (`680` triangles) | `r = 64` cross/full-noise `0.57×` (`0.5087 / 0.8988`, gate `>= 2.0×`), fixed-PCA `1.07×`, 2-hop excess-MSE `r = 0.175` (gate `> 0.30`) | **NULL (FLAT BUNDLE)** | Verified read-only (`18/18` inputs unchanged) |
| **III** | `H_H3` `HilbNet` sheaf Laplacian spectral convergence (`n = 64 -> 512`) | `4/4` monotonic fixed-PCA ($\beta = 0.480\text{--}1.778$; `4/4` on `low_r_rel_err`), `3/4` monotonic e2e-PCA (`4/4` harmonic subspace) | **PASS** | Verified read-only (`7/7` unit tests + parity) |
| **III** | `H_H4` 4-way held-out transfer (`M3` sheaf vs. `M2` flat hub) | `M3 - M2` retrieval `+0.35 pp` (`r = 64`), `+0.37 pp` (`r = 128`, gate `>= +1.0 pp`); `QMD` high-hol `-0.0010` / `-0.0007`. Comparator `M4 - M2 = +5.66 pp` (`r = 64`), `+4.60 pp` (`r = 128`) | **NULL (NO GAIN OVER FLAT HUB)** | Verified read-only (domain-shift & sub-cohorts verified) |

---

# Part I: Finite-Depth Subspace Obstruction, Constructive IEEE-754 RNE, and Separate-RMSNorm Repair

## 1.1 Constructive Lean 4.36.0 Formalization (`IspStrictV3.lean`)

[lean4/isp_strict_v3/IspStrictV3.lean](lean4/isp_strict_v3/IspStrictV3.lean) (standalone core Lean 4.36.0, zero Mathlib, zero `sorry`, verified by `lake build` and `lake env leanchecker IspStrictV3`) proves **`16`** exported theorems depending strictly on standard Lean core axioms (`propext`, `Classical.choice`, `Quot.sound`; `telescoping_diff_norm_le` and `telescoping_leakage_bound` use no axioms at all):

1. **Exact constructive binary RNE (`fl_rne`):** Defines computable `floorLog2`, `ulp p x = 2^(floorLog2 x + 1 - p)`, `roundNearestEvenNonneg`, and `fl_rne p x : Rat` (`p = 8` BF16, `p = 11` FP16). Proves `floorLog2_spec`, `fl_rne_abs_error_le_half_ulp` ($\le \frac{1}{2}\mathrm{ulp}$), `fl_rne_rel_error_le_unit_roundoff` ($\le 2^{-p}|x|$), `fl_rne_exact_of_representable`, `fl_rne_exact_zpow2`, and four zero-assumption numerical witnesses:
   - `bf16_background_absorption_exact`: `fl_rne 8 (1 + 1/1024) = 1`, yielding `0` recovered signal (`|0 - 1| = 1`).
   - `bf16_power_of_two_exact_scaling`: `fl_rne 8 (1/65536) * fl_rne 8 65536 = 1` (`0` error without an `O(1)` background).
   - `fp16_background_absorption_exact`: `fl_rne 11 (1 + 1/8192) = 1` while `fl_rne 11 (1 + 1/1024) != 1`.
   - `fl_rne_bf16_tie_to_even_witness`: `128.5 -> 128` and `129.5 -> 130`.
   - **Normal-range scope:** `IspStrictV3.fl_rne` models exact IEEE-754 RNE with an **unbounded exponent** (no overflow or subnormal underflow). It captures normal-range BF16/FP16 background absorption exactly while remaining distinct from the empirical FP16 `2^{-24}` subnormal floor observed in §1.2.
2. **Submultiplicative operator telescoping:** Over abstract `SubmultNormedAlgebra K A` (holding identically for $\|\cdot\|_2$ and $\|\cdot\|_{\infty\to\infty}$, instantiated explicitly on `Mat Rat N N`), proves `telescoping_diff_norm_le` ($\|S^L - T^L\| \le L\tau$) and `telescoping_leakage_bound` ($\|P_B S^L P_A\| \le L\tau \le \delta$).
3. **Heterogeneous nonlinear Lipschitz composition:** Over abstract `NormedSpace K V` (instantiated on `Vec Rat n`), proves `heterogeneous_nonlinear_composition_bound` ($\sum_{l=0}^{L-1}(\prod_{j=l+1}^{L-1} K_j)\tau_l\|h_l\|$), Corollary 1 (`reduces_to_linear_contraction_L_tau`), and Corollary 2 (`scale_invariant_tau_budget`, proving exact invariance under $\|h'_l\| = \alpha \|h_l\|, \tau'_l = \tau_l / \alpha$).

## 1.2 Strictly Contractive BF16 Collapse and Two-Variable $\Theta(u/\varepsilon^2)$ Law

Normalizing the finite-dimensional `d = 3, Q = 171` perturbation $R_{\text{norm}} = R / \|R\|_2$ ($\|R_{\text{raw}}\|_2 = 599.6674$, $\|R_{\text{norm}}\|_2 = 1.000000$, $\|x\|_2 = 0.500000$) enforces strict spectral contraction **`max ||S||_2 = 0.814472 <= 1.0`** across all `10` sweep points (sensitivity at $\tau_y = 0.20$: `0.922866 <= 1.0`), eliminating non-contractive amplification artifacts. Control 0 ($\varepsilon = 2^{-8}$ pure-scalar BF16) produces exact `0.0` error (`eps^2 = 1.52587890625e-05`, `eps^-2 = 65536.0`, product `1.0`).

| `eps` | `\|\|S\|\|_2` | Can BF16 | Rot FP64 | Rot FP32 | Rot FP16 | Rot BF16 | Direct-y BF16 (rot) | Orth BF16 | Soft SwiGLU `z = ±16` |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `5e-01` | `0.814472` | `9.23e-03` | `9.56e-13` | `2.58e-04` | `8.48e-01` | `2.45e+00` | `3.53e-03` | `1.58e-03` | `1.75e-03` |
| `1e-01` | `0.554578` | `9.93e-03` | `4.11e-12` | `1.10e-03` | `6.05e+00` | `2.54e+01` | `3.36e-03` | `1.58e-03` | `1.75e-03` |
| `3e-02` | `0.515926` | `6.25e-03` | `1.37e-11` | `3.64e-03` | `6.13e+01` | `2.64e+02` | `3.36e-03` | `1.58e-03` | `1.75e-03` |
| `1e-02` | `0.505267` | `3.51e-03` | `4.09e-11` | `1.09e-02` | `4.50e+02` | `2.37e+03` | `3.37e-03` | `1.58e-03` | `1.75e-03` |
| `1e-03` | `0.500525` | `8.79e-03` | `4.09e-10` | `1.10e-01` | `7.46e+04` | `2.35e+05` | `3.37e-03` | `1.58e-03` | `1.75e-03` |
| `1e-04` | `0.500052` | `5.39e-03` | `4.09e-09` | `1.16e+00` | `6.75e+06` | `2.37e+07` | `3.36e-03` | `1.58e-03` | `1.75e-03` |
| `1e-05` | `0.500005` | `7.10e-03` | `4.08e-08` | `4.03e+01` | `6.36e+08` | `2.38e+09` | `3.36e-03` | `1.58e-03` | `1.75e-03` |

In the dense rotated basis ($\varepsilon \le 3\times 10^{-2}$), log-log slopes vs. $\varepsilon$ are **`-2.0004`** (`R^2 = 0.999999`) for BF16, **`-2.0321`** (`R^2 = 0.999411`) for FP16, `-1.1289` (`R^2 = 0.988537`) for FP32, and `-0.9997` (`R^2 = 1.000000`) for FP64, while every control stays below `0.010` (canonical sparse BF16 `<= 9.98e-03`, direct-`y` `<= 3.53e-03`, unmerged orthogonal `<= 1.58e-03`, continuous Soft SwiGLU `z = ±16` `<= 1.75e-03`, kept strictly distinct from Lean's exact hard binary selector $g \in \{0, 1\}$).

**Single-regime `O(1)`-background probe vs. multi-regime rotated $W_{\pm}$ boundary shift:** We keep the two empirical precision-scaling regimes strictly separate:
- **Single-regime `O(1)`-background genuine IEEE cast probe** (`M_fl = fl_dtype(B_0 + eps^2 * Y_unit); Y_rec = (M_fl - B_0) / eps^2`, zero injected noise): yields mean `BF16 / FP16` = **`7.9891×`** (`8×` theory), mean `FP16 / FP32` = **`8203.55×`** (`8,192×` theory), mean `slope_u` = **`+0.9980`**, and `slope_eps` = **`-2.0000`** (BF16) / **`-2.0001`** (FP16) / **`-2.0002`** (FP32) / **`-1.9988`** (FP64). Fitting a single constant $C$ **strictly on BF16 ONLY** at tolerance $\eta = 0.50$ gives `C_fit = 0.577276` (vs. uniform quantization $1/\sqrt{3} = 0.577350$) and predicts held-out precision shifts to four significant digits:

| Format (`O(1)` Probe, $\eta = 0.50$) | Predicted `eps_crit` (BF16 fit) | Observed Bisected `eps_crit` | `obs / pred` | Observed Shift vs. BF16 (Theory) |
|---|---:|---:|---:|---|
| `BF16` (fit) | `0.067156` | `0.067115` | `0.99938` | `1.0000×` (`1.0000×`) |
| `FP16` (held-out) | `0.023743` | `0.023754` | `1.00045` | **`2.8254×`** ($\sqrt{8} = 2.8284\times$) |
| `FP32` (held-out) | `0.00026233` | `0.00026238` | `1.00019` | **`255.79×`** (`256.0×`) |

- **Multi-regime full rotated $W_{\pm}$ sweep:** Mean `slope_u` is `1.1267` (`S^(d+1)` mean `BF16 / FP16 = 7.976×`). Because FP16 hits its `2^{-24}` subnormal floor inside the intermediate `P_5/P_6` factors, the full $W_{\pm}$ sweep exhibits a **`2.1579×`** FP16 boundary shift at $\eta = 100.0$, and FP32 crosses $\eta = 0.50$ inside its pre-absorption $O(u/\varepsilon_{\text{eff}})$ regime (`obs / pred = 0.0829`).

![Figure 1 — Strictly Contractive BF16 Collapse and Two-Variable Theta(u/eps^2) Scaling](./figures/fig1_contractive_bf16_collapse.png)

## 1.3 Co-Active Full-Depth Execution (`Qwen3.5-0.8B` & `4B`) and Warmed Interleaved Timing

On `Qwen3.5-0.8B` (`24L`, `d = 1,024`) and `Qwen3.5-4B` (`32L`, `d = 2,560`), waking slot-A language modeling (`N = 16` prompts × `T = 64` real waking tokens, zero padding) ran simultaneously with an active `512`-bit `decay = 1.0` (`A_log = -20, dt_bias = -20`) GDN exact-RAM cycle (persistent `512`-bit payload on row `127` + dynamic scratch write/readback on row `126`) and `2L + 1` slot-B RMSNorm sites, with zero weight mutations verified by pre/post `.safetensors` SHA-256.

| Model (`L`) | Dtype | Mode | Extra Norm Bytes (BF16) | Mean KLD | Top-1 | `max_abs_logit_diff` | Bitwise Match | Pers / Scr `512`-bit BER |
|---|---|---|---|---:|---:|---:|---:|---:|
| `Qwen3.5-0.8B` (`24L`) | `FP32` / `BF16` | `separate_per_slot_repair` | `+6.125 KiB` (`2L: 6.000`) | `0.000e+00` / `0.000e+00` | `100.0%` / `100.0%` | `0.000e+00` / `0.000e+00` | `100.00%` / `100.00%` | `0/512` / `0/512` |
| `Qwen3.5-0.8B` (`24L`) | `FP32` / `BF16` | `shared_rmsnorm_coactive` | `0` | `1.067e+01` / `1.066e+01` | `0.0%` / `0.0%` | `3.033e+01` / `3.034e+01` | `0.00%` / `0.00%` | `0/512` / `0/512` |
| `Qwen3.5-0.8B` (`24L`) | `FP32` / `BF16` | `ballast_2048_coactive` | `0` | `1.066e+01` / `1.066e+01` | `0.0%` / `0.0%` | `3.061e+01` / `3.062e+01` | `0.00%` / `0.00%` | `0/512` / `0/512` |
| `Qwen3.5-4B` (`32L`) | `FP32` / `BF16` | `separate_per_slot_repair` | `+8.125 KiB` (`2L: 8.000`) | `0.000e+00` / `0.000e+00` | `100.0%` / `100.0%` | `0.000e+00` / `0.000e+00` | `100.00%` / `100.00%` | `0/512` / `0/512` |
| `Qwen3.5-4B` (`32L`) | `FP32` / `BF16` | `shared_rmsnorm_coactive` | `0` | `9.803e+00` / `9.797e+00` | `0.0%` / `0.0%` | `2.712e+01` / `2.713e+01` | `0.00%` / `0.01%` | `0/512` / `0/512` |
| `Qwen3.5-4B` (`32L`) | `FP32` / `BF16` | `ballast_2048_coactive` | `0` | `9.798e+00` / `9.792e+00` | `0.0%` / `0.0%` | `2.748e+01` / `2.750e+01` | `0.00%` / `0.00%` | `0/512` / `0/512` |

Under warmed randomized interleaved A/B timing (`2` discarded warm-up pairs + `10` randomized pairs + repeat-first-last drift check), all four runs stay below the `< +5%` overhead bar:

| Model | Dtype | Stock Median (IQR) | Separate Median (IQR) | Paired Median Overhead (IQR) | Repeat-First-Last Drift (Single / 3-Block) |
|---|---|---:|---:|---:|---:|
| `Qwen3.5-0.8B` (`24L`) | `FP32` | `2895.0 ms` (`39.4`) | `2972.9 ms` (`103.8`) | **`+2.36%`** (`3.44%`) | **`0.57%`** / `1.15%` (quiescent) |
| `Qwen3.5-0.8B` (`24L`) | `BF16` | `5714.6 ms` (`88.8`) | `5743.9 ms` (`83.4`) | **`+1.14%`** (`2.10%`) | `3.36%` / `1.93%` |
| `Qwen3.5-4B` (`32L`) | `FP32` | `7909.1 ms` (`215.0`) | `7956.1 ms` (`104.0`) | **`+0.60%`** (`2.79%`) | **`0.60%`** / `3.42%` (quiescent) |
| `Qwen3.5-4B` (`32L`) | `BF16` | `32928.2 ms` (`3522.1`) | `31678.4 ms` (`2824.9`) | **`-1.36%`** (`2.74%`) | **`17.59%`** / `11.69%` (concurrent host load) |

*Timing caveats:* The `Qwen3.5-4B BF16` `-1.36%` paired overhead occurred alongside **`17.59%`** single-run (`11.69%` 3-block) repeat-first-last host-load drift from concurrent CPU workloads on the same machine, so quiescent headline latency bounds rest on the `0.57%` (`0.8B FP32`) and `0.60%` (`4B FP32`) RFL runs. Independent coin flips produced `7/3` (`FP32`) and `6/4` (`BF16`) pair-order splits; balanced `5/5` blocks are preferred for future timing sweeps.

## 1.4 Causal Amplitude Law and the Initial Blind Peak-Spike (`L_inf`) Failure

Holding `Qwen3.5-0.8B`, Layer `0`, `T = 64`, and the `512`-bit `decay = 1.0` GDN RAM task fixed while rescaling the coupled activation stream by $\alpha \in \{0.25, 0.5, 1.0, 2.0, 4.0, 5.0\}$ exposed a clean regime boundary:
- **RAM-bus voltage regime (`v_rms = 8.926`, linear $T\tau^2 \ll 1$):** **PASS** — exact bisection $\tau_{\text{crit}}(\alpha)$ followed $\tau_{\text{crit}}(1)/\alpha$ with log-log slope **`-0.9634`** (`R^2 = 0.999441`) in FP32 and **`-0.9667`** (`R^2 = 0.998797`) in BF16.
- **Raw unmodified Layer-0 hidden stream (`v_rms = 0.0415`, `28×` below $\Delta_{\text{bit}} = 8.072$):** **FAIL** — slope **`-0.0863`** (FP32, `R^2 = 0.927307`) and **`-0.0857`** (BF16, `R^2 = 0.935922`), because cross-talk is so small that memory fails at the quadratic $(1 - \tau^2)^T$ self-erasure wall ($\tau_{\text{crit}}(1) = 0.8136$).

We then fitted a peak-spike (`A_stat := max_{t,b} |v_proj[t,b]|`) $1/T$ calibration strictly on `Qwen3.5-0.8B` (`T in {16, 32, 64}`), froze its SHA-256 lock prior to loading two unseen architectures (`SmolLM2-1.7B-Instruct`, `24L` Llama; `granite-4.0-h-micro`, `40L` Mamba-2 Hybrid), and scored blind:
- **Separate-RMSNorm repair:** **`2/2` PASS** — both unseen families collapsed under Shared/BALLAST (`SmolLM2` `KLD = 10.61/7.15`, `Granite` `8.68/10.55`, `top1 = 0.0%`) and hit exact `KLD = 0.0`, `max_abs_logit_diff = 0.0`, `100.00%` bitwise match, `0/512` BER under Separate Repair (`+6.125 KiB` / `+10.125 KiB` BF16).
- **Frozen `A_stat` $1/T$ coupling windows:** Honest **`0/8` FAIL** (`0/8` tight `±1.5×`, `0/8` legacy `±2.5×`, median `pred/obs = 0.160×`, range `0.092×..0.333×`; `||v||_inf` `0/8`, median `0.178×`; raw L0 diagnostic `2/8` tight, `4/8` legacy with `Granite` `4/4`). All `16/16` blind cells satisfied `pred / obs < 1.0` (`0` false-safe predictions).
- **Exact mechanism diagnosed post-hoc:** On `Qwen3.5-0.8B` itself (`T in {16, 32, 64}`), `tau_tilde_A` was nearly horizon-flat (`3.412, 3.353, 3.487`, slope `+0.0157`). Taking the median `c = 0.07524` (`T = 32`) and extrapolating via worst-case $1/T$ already under-predicted `0.8B` by **`0.48×`** at `T = 64` and **`0.24×`** at `T = 128` before crossing families. Multiplying that $1/T$ offset by `SmolLM2`'s **`2.51×`** higher single-token kurtosis (`A_stat / v_rms = 17.62` vs. `7.03` on `0.8B` and `8.06` on `Granite`) accounts for the full `0.092×–0.333×` conservative floor. Re-expressing those same measurements under **`L_2` RMS** (`tau_crit * v_rms`) clustered all three families tightly: at `T = 64`, `Qwen3.5-0.8B = 0.496`, `Granite = 0.624` (`1.26×`), `SmolLM2 = 0.787` (`1.58×`); at `T = 128`, `Granite = 0.501` vs. `SmolLM2 = 0.468` (**`1.07×`**).

![Figure 2 — Co-Active Execution, Causal Amplitude Intervention, and Initial Blind Cross-Family Replication](./figures/fig2_coactive_and_causal_scaling.png)

---

# Part II: Fresh Strictly-Blind Test of the `L_2` RMS ("Steady Hum") Law and 6-Family Separate-Norm Repair

Because the `L_2` RMS alignment in §1.4 was discovered post-hoc, Part II ran a completely fresh, cryptographically locked blind experiment on **three new Apache-2.0 architectures never touched in Part I**:
1. **`TinyLlama/TinyLlama-1.1B-Chat-v1.0`** (`22L, d = 2,048`) — Pre-Norm `LlamaRMSNorm` (`128 B/site` BF16).
2. **`allenai/OLMo-2-0425-1B`** (`16L, d = 2,048`) — **Post-Norm `Olmo2RMSNorm` + `32` QK-Norms** (`128 B/site` BF16 on `33` residual sites).
3. **`EleutherAI/pythia-1.4b`** (`24L, d = 2,048`) — **Parallel Residual `nn.LayerNorm`** (**`256 B/site` BF16 = `2×` RMSNorm** for `w_B + b_B` on `49` sites).

## 2.1 Pre-Download Blind Predictor Lock

Using strictly the `7` sealed Part-I RAM-bus cells per dtype (`Qwen3.5-0.8B` at `T in {16, 32, 64}`; `SmolLM2-1.7B` and `Granite-4.0-H-Micro` at `T in {64, 128}`), within-family fixed-effects OLS ($\log\tilde{\tau}_{f,T} = \alpha_f - \gamma\log T$, removing both the $1/T$ bias and cross-family Simpson's paradox) produced three frozen head-to-head predictors plus a `0.5×` engineering floor, SHA-256 locked (`2026-12-03T02:23:20Z`) and verified on host (`02:29:18Z`) strictly before downloading any of the three target models (`02:29:18Z–02:33:55Z`):

- **`P1` (`L_2` RMS Steady-Hum FE, primary):** FP32 $K = 1.419388, \gamma = 0.222359 \to \hat{\tilde{\tau}}_{\mathrm{rms}}(64) = 0.5630$, $(128) = 0.4826$; BF16 $K = 1.410254, \gamma = 0.217985 \to 0.5696, 0.4897$.
- **`P2` (Legacy Part-I `L_inf` $1/T$ baseline):** Verbatim `1.6764 / 0.8382` (FP32), `1.6632 / 0.8316` (BF16).
- **`P3` (Horizon-Matched `L_inf` FE comparator, isolating norm choice):** FP32 $K = 10.101010, \gamma = 0.142929 \to 5.5745 / 5.0487$; BF16 $K = 10.036007, \gamma = 0.138555 \to 5.6404 / 5.1239$.
- **`P1_safe` (`0.5×` deployment floor):** $0.5 \cdot P_1$.

## 2.2 Blind 12-Cell `H_L1` Scorecard (`L_2` RMS vs. Legacy & Horizon-Matched `L_inf`)

| Unseen Family | Dtype | `T` | Kurtosis `A/rms` | `tau_crit` | Obs `tau_tilde_rms` | `P1` `L_2` RMS `pred/obs` (`1.5×`) | `P2` Old `L_inf` `pred/obs` | `P3` Matched `L_inf` `pred/obs` (`1.5×`) | `0.5×` Floor |
|---|---|---:|---:|---:|---:|---|---:|---|---:|
| `TinyLlama-1.1B` | `FP32` | `64` | `6.73` | `0.082115` | `0.7315` | `0.770×` (PASS) | `0.341×` | `1.132×` (PASS) | `0.385×` (SAFE) |
| `TinyLlama-1.1B` | `FP32` | `128` | `7.95` | `0.062353` | `0.5567` | `0.867×` (PASS) | `0.189×` | `1.140×` (PASS) | `0.433×` (SAFE) |
| `TinyLlama-1.1B` | `BF16` | `64` | `6.73` | `0.079988` | `0.7125` | `0.799×` (PASS) | `0.347×` | `1.176×` (PASS) | `0.400×` (SAFE) |
| `TinyLlama-1.1B` | `BF16` | `128` | `7.95` | `0.061259` | `0.5469` | `0.895×` (PASS) | `0.191×` | `1.178×` (PASS) | `0.448×` (SAFE) |
| `OLMo-2-0425-1B` | `FP32` | `64` | `7.24` | `0.044871` | `0.3946` | `1.427×` (PASS) | `0.587×` | `1.951×` (FAIL) | `0.713×` (SAFE) |
| `OLMo-2-0425-1B` | `FP32` | `128` | `7.79` | `0.047788` | `0.4267` | `1.131×` (PASS) | `0.252×` | `1.519×` (FAIL) | `0.565×` (SAFE) |
| `OLMo-2-0425-1B` | `BF16` | `64` | `7.24` | `0.044556` | `0.3918` | `1.454×` (PASS) | `0.586×` | `1.988×` (FAIL) | `0.727×` (SAFE) |
| `OLMo-2-0425-1B` | `BF16` | `128` | `7.79` | `0.044812` | `0.4001` | `1.224×` (PASS) | `0.267×` | `1.644×` (FAIL) | `0.612×` (SAFE) |
| `Pythia-1.4B` | `FP32` | `64` | `7.00` | `0.089388` | `0.8069` | `0.698×` (PASS) | `0.297×` | `0.987×` (PASS) | `0.349×` (SAFE) |
| `Pythia-1.4B` | `FP32` | `128` | `7.16` | `0.080828` | `0.7217` | `0.669×` (PASS) | `0.162×` | `0.976×` (PASS) | `0.334×` (SAFE) |
| `Pythia-1.4B` | `BF16` | `64` | `7.00` | `0.091092` | `0.8223` | `0.693×` (PASS) | `0.289×` | `0.980×` (PASS) | `0.346×` (SAFE) |
| `Pythia-1.4B` | `BF16` | `128` | `7.16` | `0.081748` | `0.7299` | `0.671×` (PASS) | `0.159×` | `0.980×` (PASS) | `0.335×` (SAFE) |

| Predictor (`12` Blind RAM-Bus Cells) | Tight `±1.5×` | Legacy `±2.5×` | Geom-Mean Err | Max Factor Err | `pred/obs` Med (Range) | Over-Pred (`> obs`) | Severe False-Safe (`> 1.5×obs`) |
|---|---|---|---|---:|---|---:|---:|
| **`P1` (`L_2` RMS Steady-Hum FE)** | **`12/12`** | **`12/12`** | **`1.319×`** | **`1.496×`** | `0.833×` (`0.669×..1.454×`) | `4/12` | **`0/12`** |
| `P2` (Legacy Part-I `L_inf` $1/T$) | `0/12` | `2/12` | `3.589×` | `6.288×` | `0.278×` (`0.159×..0.587×`) | `0/12` | `0/12` |
| `P3` (Horizon-Matched `L_inf` FE) | `8/12` | `12/12` | `1.277×` | `1.988×` | `1.158×` (`0.976×..1.988×`) | `8/12` | **`4/12`** |

*Edge-cell transparency & raw Layer-0 diagnostic:* Two `P1` cells sit near the `±1.5×` edges (`Pythia FP32 T = 128` at `0.669×`, factor error `1.496×` vs. `1.500×`; `OLMo-2 BF16 T = 64` at `1.454×`). The `0.5×` deployment floor (`P1_safe`) held **`12/12 SAFE`** (`0.334×..0.727×`). On the unscaled raw Layer-0 diagnostic (`12` cells, zero tuning), `P1` hit `3/12` tight / `4/12` legacy (GME `5.637×`), `P2` hit `2/12` / `6/12` (`3.343×`), and `P3` hit `0/12` / `4/12` (`7.859×`), confirming that unscaled low-voltage raw Layer-0 streams saturate the quadratic self-erasure regime.

## 2.3 Why `H_L1d` (`P1` vs. `P3`) Failed Verbatim While `L_2` RMS Remained Safer

Across all **six** distinct model families (Part I + Part II, FP32 `T = 64`), `L_2` RMS steady-hum coupling spans **`2.04×`** versus **`4.85×`** for `L_inf` peak-spike coupling (`2.37×` wider cross-family dispersion under `L_inf`). `H_L1d` failed (`P1` won `5/12` cells; GME `1.319×` vs. `P3` `1.277×`) because all three Part-II test models happened to have low, nearly uniform kurtosis (`6.73`, `7.24`, `7.00`), whereas Part I's high-kurtosis `SmolLM2` (`17.62`) pulled `P3`'s training intercept upward (`K_A = 10.10`). On high-tolerance `TinyLlama` and `Pythia`, that upward bias accidentally canceled near unity; on low-tolerance `OLMo-2`, it drove **`4/4` cells into severe false-safe over-prediction up to `1.988×`** (`8/12` tight, `4/12` severe false-safe), whereas `P1` (`L_2` RMS) kept all `4/4` `OLMo-2` cells inside `±1.5×` (`max 1.454×`, `12/12` tight, `0/12` severe false-safe).

## 2.4 Blind 3-Norm Co-Active Repair (`H_L2a`–`H_L2c`)

| Unseen Family (`Norm Placement`, `L`, `d`) | Dtype | Extra Norm Bytes (`2L+1` BF16) | Separate Repair KLD / Bitwise / BER | Shared Norm KLD / Top-1 | BALLAST=2048 KLD / Top-1 | Mutex (`h_B = 0`) KLD / Top-1 |
|---|---|---:|---:|---:|---:|---:|
| `TinyLlama-1.1B` (`Pre-RMS`, `22L`) | `FP32` / `BF16` | `+5.625 KiB` (`128 B/site`) | `0.0` / `100.00%` / `0/512` | `8.171` (`0.0%`) / `8.175` (`0.0%`) | `8.174` (`0.0%`) / `8.178` (`0.0%`) | `2.109e-06` (`100.0%`) / `6.814e-04` (`100.0%`) |
| `OLMo-2-0425-1B` (`Post-RMS + 32 QK`, `16L`) | `FP32` / `BF16` | `+4.125 KiB` (`128 B/site`) | `0.0` / `100.00%` / `0/512` | `7.025` (`0.0%`) / `7.036` (`0.0%`) | `8.300` (`0.0%`) / `8.314` (`0.0%`) | `5.758e-12` (`100.0%`) / `3.917e-04` (`93.8%`) |
| `Pythia-1.4B` (`Parallel LN`, `24L`) | `FP32` / `BF16` | **`+12.250 KiB`** (`256 B/site`) | `0.0` / `100.00%` / `0/512` | `6.194` (`6.2%`) / `6.218` (`6.2%`) | `6.550` (`0.0%`) / `6.555` (`0.0%`) | **`1.347e-04`** (`100.0%`) / **`8.911e-03`** (`93.8%`) |

1. **Universal 6-family bitwise repair:** Combining Parts I and II, separate per-slot normalization achieves exact `KLD = 0.0`, `max_abs_logit_diff = 0.0`, `100.00%` bitwise match, and `0/512` persistent & scratch BER on all **`6/6`** distinct model families (`7` models, `14/14` FP32/BF16 runs) at `+4.125` to `+12.250 KiB` BF16 total state (`LayerNorm` requires `2×` per-site state for `w_B + b_B`).
2. **Post-Norm and Parallel LayerNorm both collapse when shared:** Even with unnormalized residual skip connections (`OLMo-2`, `KLD 7.03 / 8.30`, `0.0%` top-1) or parallel attention/MLP branches (`Pythia-1.4B`, `KLD 6.19 / 6.55`, `6.2% / 0.0%` top-1), shared normalization breaks waking output.
3. **Honest `H_L2c` failure at `63.9×` vs. `> 100×` gate:** With slot B identically zero (`ballast_2048_mutex`, `FP32`), `Pythia-1.4B` (`LayerNorm`) leaked `KLD = 1.347e-04` — **`2.34e+07×`** higher than `OLMo-2` (`5.758e-12`) and **`63.9×`** higher than `TinyLlama` (`2.109e-06`), missing the `> 100×` threshold against `max(RMSNorm)`. Two factors jointly set `TinyLlama`'s `2.109e-06` floor: its `10×` smaller Layer-0 hidden RMS (`h0_rms = 0.0190` vs. `0.190` on `OLMo-2`, i.e., `100×` smaller mean-square energy) and its `1e-5` RMSNorm epsilon (from model config, vs. `1e-6` on `OLMo-2`). `LayerNorm`'s uncancelable $(d_A/(d_A+d_B))\mu_A$ mean shift still produced `63.9×` higher FP32 mutex drift and `8.911e-03` BF16 KLD (`93.8%` top-1).

![Figure 3 — Blind L2 RMS Steady-Hum Retest and 6-Family Separate-Norm Repair](./figures/fig3_blind_l2_rms_and_6family_repair.png)

---

# Part III: Multi-Model Hilbert-Bundle Holonomy and Local Multi-Chart Transfer Across 17 LLMs

Parts I and II characterize co-active isolation **inside** a single forward pass. Part III tests whether orthogonal transport **across** `17` independent open-weight and frontier LLMs — from `1B–4B` (`Inkling-2-Mini`, `Qwen3.5-4B`) through `405B` (`Llama-3.1-405B-Base/Instruct`), `1.1T` (`Ergo-1.1T`), and `1.45T` (`Kimi-K3`) — exhibits nontrivial global bundle curvature (holonomy) or behaves as a globally flat bundle with local chart distortion. All models were evaluated on an identical disjoint `1,200`-anchor split (`tr_idx = 960` train, `te_idx = 240` test across `prose`, `math`, `code`, `dense_ocr_strings`, and `contrastive_minimal_pairs`), with zero mutations across all `18` read-only input files (`17` `.npz` + `1` `.json`).

## 3.1 Pure-Lean 4.36.0 Bundle Holonomy & Householder Formalization (`HilbNetHolonomy.lean`)

[lean4/hilbnet_holonomy/HilbNetHolonomy.lean](lean4/hilbnet_holonomy/HilbNetHolonomy.lean) (standalone core Lean 4.36.0, zero Mathlib, zero `sorry`, verified by `lake build` and `lake env leanchecker HilbNetHolonomy`) proves **`6`** theorems using standard core axioms only:
1. `flat_connection_iff_trivial_holonomy`: A global flat trivialization $P_{uv} = \Phi_v \Phi_u^{-1}$ exists over triangle $(A,B,C)$ iff cycle holonomy $H_{ABC} = P_{CA} P_{BC} P_{AB} = I$.
2. `orthogonal_sheaf_dirichlet_energy_nonneg_and_harmonic_iff`: Sheaf Dirichlet energy $\mathcal{E}(x) = \sum_{(u,v)\in E}\|P_{uv}x_u - x_v\|_2^2 \ge 0$, vanishing iff $P_{uv}x_u = x_v$ on every edge.
3. `harmonic_section_fixed_by_cycle_holonomy`: Every harmonic section obeys $H_{ABC} x_A = x_A$.
4. `orthogonal_transport_preserves_normSq`, `householder_reflection_orthogonal_and_involutive`, and `concrete_householder_nontrivial_product`: Householder reflections $H(v) = I - \frac{2}{\|v\|_2^2}vv^\top$ are orthogonal, involutive, and norm-preserving, matching `clabat9/hilbnet`'s direct $O(r)$ transport parameterization.

## 3.2 Zone-2 Cycle Holonomy Lies Inside the Estimation Noise Floor (`H_H2 = NULL`)

Across all $\binom{17}{3} = 680$ triangles (`5` within-family, `135` mixed 2-family, `540` strict 3-family), PCA bases $U_m$ and orthogonal Procrustes maps $P_{u\to v} \in O(r)$ were fitted strictly on `tr_idx = 960` (`||P^T P - I||_F <= 3.50e-14`, `||P_{vu} - P_{uv}^T||_F <= 2.08e-12`).

| Rank `r` | All `680` Med (`[min, max]`) | Within-Family (`n = 5`) | Cross-Family (`n = 540`) | Control A Fixed-PCA Noise (`n = 960`) | Control A Full-Pipeline Noise (`n = 960`) | Ratio Cross / Full Noise (`Gate >= 2.0×`) | 2-Hop Excess-MSE Corr `r` (`Gate > 0.30`) |
|---:|---|---:|---:|---:|---:|---:|---:|
| `32` | `0.4958` (`[0.104, 0.739]`) | `0.4725` | `0.5051` | `0.3536` (`1.43×`) | `0.8134` | **`0.62×`** | `0.226` ($p = 2.4\times 10^{-9}$) |
| **`64`** | `0.5019` (`[0.157, 0.671]`) | `0.3511` | `0.5087` | `0.4755` (`1.07×`) | `0.8988` | **`0.57×`** | **`0.175`** ($p = 4.7\times 10^{-6}$) |
| `128` | `0.5341` (`[0.295, 0.703]`) | `0.4505` | `0.5400` | `0.6366` (`0.85×`) | `0.9418` | **`0.57×`** | `0.131` ($p = 6.1\times 10^{-4}$) |

At `r = 64`, cross-family median holonomy (`0.5087`) sits at `1.07×` the fixed-PCA Procrustes noise floor (`0.4755`) and strictly **below** the full-pipeline noise floor (`0.8988`, `0.57×`), while 2-hop vs. direct held-out prediction MSE changes by only `1.052×` (`+0.00016` excess MSE, $r = 0.175 < 0.30$). Restricting strictly to the uniform `M = 15` `mean_pool_no_pos0` subset reproduces the exact null (`h_cross = 0.5173`, cross/full-noise `0.57×`, excess-MSE `r = 0.161`). On `Ergo-1.1T` `last_token`, uncentered rank-1 sink dominance (`kappa_1 = 0.8102`) distorts raw CKA onto `Qwen3.5-35B-A3B` (`0.3130`), recovering to `0.6206` after train-only rank-1 deflation (`no_pos0` mean-pool CKA `0.4099`, held-out top-1 `34.2%` vs. `31.7%` deflated vs. `27.5%` raw).

![Figure 4 — 17-LLM Pairwise Median Cycle Holonomy Matrix and Control A Noise Floor](./figures/fig4_multimodel_holonomy_matrix.png)

## 3.3 Cellular-Sheaf Spectral Convergence (`H_H3 = PASS`) and 4-Way Held-Out Transfer (`H_H4 = NULL`)

Following `clabat9/hilbnet`, normalized cellular sheaf Laplacians $L_{\mathrm{sym}}(n, r)$ converged monotonically across nested subsets $n \in \{64, 128, 256, 512\}$ (`5` seeds each) toward the `n = 960` reference on **`4/4`** fixed-PCA ranks (`r = 16 -> 128`: $\beta = 0.480, 0.593, 1.068, 1.778$; $R^2_{\log} = 0.941\text{--}0.972$; also `4/4` monotonic under pre-registered `low_r_rel_err`, $\beta = 0.533\text{--}1.943$) and **`3/4`** end-to-end PCA ranks (`4/4` monotonic on harmonic Grassmannian distance). Held-out retrieval captured `~96%` of its `n = 960` ceiling by `n = 256` (`96.92%` at `r = 64`: `56.52% / 58.31%`; `95.96%` at `r = 128`: `62.06% / 64.68%`).

Four alignment operators — **`M1` Pairwise Procrustes**, **`M2` Flat Global Hub** (zero-holonomy Generalized Procrustes consensus), **`M3` HilbNet Sheaf Filter** (5-fold train-CV `alpha = 0.30, K = 4` at `r = 64`; `alpha = 0.50, K = 2` at `r = 128`; Householder reconstruction error $\le 2.47\times 10^{-14}$), and **`M4` Local Multi-Chart** ($K = 8$ train-only K-means tangent charts, $\lambda = 0.10$) — were scored on held-out `te_idx = 240`:

| Task & Slice | `M2` Flat Global Hub | `M1` Pairwise | `M3` HilbNet Sheaf | `M4` Local Multi-Chart (`K = 8`) | `M3 - M2` | `M4 - M2` |
|---|---|---|---|---|---|---|
| **Task A `r = 64` All `272` Pairs** (`Top-1 / Cos`) | `58.00% / 0.7587` | `58.31% / 0.7602` | `58.36% / 0.7606` | **`63.66% / 0.8285`** | `+0.35 pp` (`[+0.19, +0.52]`) | **`+5.66 pp`** (`[+4.90, +6.40]`) |
| **Task A `r = 64` High-Hol (`136`)** (`Top-1 / Cos`) | `48.44% / 0.7058` | `48.92% / 0.7069` | `48.98% / 0.7077` | **`55.64% / 0.7914`** | `+0.54 pp` (`[+0.28, +0.81]`) | **`+7.19 pp`** |
| **Task A `r = 128` All `272` Pairs** (`Top-1 / Cos`) | `64.45% / 0.7491` | `64.77% / 0.7509` | `64.81% / 0.7512` | **`69.05% / 0.8143`** | `+0.37 pp` (`[+0.20, +0.52]`) | **`+4.60 pp`** (`[+3.84, +5.40]`) |
| **Task B In-Dist `r = 64` `12`-Target** (`AUROC / F1`) | **`0.9962` / `0.9786`** | `0.9908` / `0.9678` | `0.9948` / `0.9683` | `0.9860` / `0.9728` | `-0.0013` | `-0.0102` |
| **Task B In-Dist `r = 64` High-Hol (`8`)** (`AUROC / F1`) | **`0.9771` / `0.9534`** | `0.9700` / `0.9382` | `0.9761` / `0.9403` | `0.9725` / `0.9635` | `-0.0010` | `-0.0046` |
| **Task B In-Dist `r = 128` `12`-Target** (`AUROC / F1`) | **`0.9961` / `0.9734`** | `0.9905` / `0.9647` | `0.9935` / `0.9656` | `0.9887` / `0.9755` | `-0.0025` | `-0.0074` |
| **Task B Domain-Shift (`384` non-CM) `r = 64` All `16`** | `0.9453` / `0.8909` | **`0.9477` / `0.8967`** | `0.9466` / `0.8954` | `0.9409` / `0.8959` | `+0.0013` | `-0.0044` |
| **Task B Domain-Shift (`384` non-CM) `r = 128` All `16`** | `0.9494` / `0.9066` | **`0.9521` / `0.9081`** | `0.9520` / `0.9079` | `0.9286` / `0.8860` | `+0.0026` | `-0.0208` |

*Domain-shift refit note:* Under domain-shifted calibration (`384` `dense_ocr_strings + contrastive_minimal_pairs` anchors, zero `prose`/`code`/`math` seen at fit time), all PCA bases, Procrustes maps, sheaf Laplacians, flat hubs, K-means centroids, and `M4` charts were refit strictly on those `384` anchors while scalar CV hyperparameters (`best_cand`, `lam = 0.10`) were carried from `tr_idx = 960` (a fixed `K = 2` polar sheaf reference matched within `0.0004` at `r = 64` and identically `0.9521` at `r = 128`). On Task B, `M3 - M2` stayed `<= +0.0026` across printed rows (peaking at `+0.00365` on unprinted `r = 128` domain-shift `12`-target and `+0.00320` on high-holonomy sub-cohorts, all below `+0.005`), while `M4` trailed global flat maps on domain-shift AUROC (`0.9286` vs. `0.9494–0.9521` at `r = 128`; `0.9409` vs. `0.9453–0.9477` at `r = 64`, ranking #2 on `r = 64` F1 behind `M1` `0.8967` and ahead of `M2` `0.8909` and `M3` `0.8954`).

![Figure 5 — HilbNet Sheaf Laplacian Spectral Convergence and 4-Way Held-Out Transfer](./figures/fig5_sheaf_convergence_and_transfer.png)

---

## Engineering Takeaways

1. **Separate per-slot normalization is an exact zero-KLD architectural boundary:** Shared normalization denominators break co-active language logits across Pre-Norm RMSNorm, Post-Norm RMSNorm, and Parallel LayerNorm (`KLD 6.19–10.67`). Dedicated per-slot parameters (`128 B/site` BF16 for RMSNorm, `256 B/site` for LayerNorm) restore `KLD = 0.0` and `100.00%` bitwise match across all six tested architectures.
2. **Use `L_2` RMS steady-hum scaling with a `0.5×` floor for cross-family cross-talk budgets:** Peak `L_inf` norms blow up `4.85×` across families with varying outlier kurtosis and cause severe false-safe predictions (`1.988×` on `OLMo-2`) when fitted on outlier-heavy models. `L_2` RMS compresses six-family spread to `2.04×`, hits `12/12` fresh blind cells inside `±1.5×` (`0/12` severe false-safe), and delivers `12/12` safe deployment margins under a `0.5×` floor.
3. **Keep flat linear hubs for out-of-distribution transfer; use local multi-chart maps for in-distribution precision:** Zone-2 cross-LLM orthogonal transport is globally flat within finite-sample noise (`0.57×` noise ratio), so flat consensus hubs (`M2`) achieve `0.996` in-distribution AUROC and remain more resilient under domain shift (`0.949` vs. `0.929` at `r = 128`), whereas piecewise-local charts (`M4`) unlock `+4.60` to `+5.66 pp` retrieval accuracy when in-distribution anchor support is available.

---

## Reproduce in 5 Minutes

All formal proofs and package integrity checks run on CPU in under one minute with Lean 4.36.0 (`elan` + `lake`) and standard Python 3:

```sh
# 1. Verify package checksums
sha256sum -c SHA256SUMS.txt

# 2. Build and kernel-verify Part I & II Lean 4.36.0 library (16 theorems, 0 Mathlib)
(cd lean4/isp_strict_v3 && lake clean && lake build && lake env leanchecker IspStrictV3 && lake env lean CheckAxioms.lean)

# 3. Build and kernel-verify Part III Lean 4.36.0 library (6 theorems, 0 Mathlib)
(cd lean4/hilbnet_holonomy && lake clean && lake build && lake env leanchecker HilbNetHolonomy && lake env lean CheckAxioms.lean)

# 4. Run automated programmatic digit-parity verifier against sealed source JSONs (optional, if local JSONs are present)
python3 -B verify_paper_numbers.py --results-root ..
```

---

## Scope Boundaries & Upstream Attributions

- **Finite-dimensional scope:** Every theorem and measurement concerns finite-dimensional spaces ($\mathbb{R}^d$) and finite depth/horizon ($L, T$). Nothing in this paper addresses the open invariant subspace problem on separable infinite-dimensional Hilbert spaces.
- **Audit provenance:** Independent zero-code-reuse read-only verification was performed internally across all source bundles, Lean 4 proof terms, figures, and JSON manifests; all proofs and verification scripts are packaged here for external third-party replay.
- **Finite-dimensional Lemma 3.1/3.2 reference:** `2612.invariant-subspace-problem-counterexample` (disclosed as an unpeer-reviewed preprint).
- **HilbNet (MIT License):** Kartik Tandon, Julian Gould, Tanishq Bhatia, Francesca Dominici, Alejandro Ribeiro & Claudio Battiloro, *"Consistent Geometric Deep Learning via Hilbert Bundles and Cellular Sheaves"* (NeurIPS 2026 Spotlight, `arXiv:2605.06395`, `clabat9/hilbnet`).
- **Differential `(12, 4)` GDN Exact-RAM Encoding (Apache-2.0):** Fermion Research, `fermionresearch/qwenlinux` (`A_log = -20, dt_bias = -20` zero-decay parameters; zero GPLv2 disk-image artifacts touched).
- **Plato's Key & Linear Hub Baselines (MIT License):** Stanford Hazy Research (*Plato's Key*) and `Ayan-Bandyopadhyay/platos-key-prompt-injections`.
- **Open-Weight Model Families Evaluated:** `Qwen3.5` (Alibaba, Apache-2.0), `SmolLM2` (HuggingFaceTB, Apache-2.0), `Granite-4.0-H-Micro` (IBM, Apache-2.0), `TinyLlama` (StatNLP/TinyLlama, Apache-2.0), `OLMo-2` (AllenAI, Apache-2.0), `Pythia` (EleutherAI, Apache-2.0), and the `17`-LLM Zone-2 census models (`Inkling-2-Mini`, `Qwen3.5`, `Qwen3`, `Mixtral-8x7B`, `Granite-4-H-Tiny`, `Moonlight-16B-A3B`, `GPT-OSS-20B`, `JetMoE-8B`, `OLMoE-1B-7B-Instruct`, `Kimi-Linear-48B`, `Kimi-K2.5`, `Kimi-K3`, `Llama-3.1-405B`, `Ergo-1.1T`).
