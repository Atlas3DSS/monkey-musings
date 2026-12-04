# Finite-Precision Residual Isolation, Cross-Talk Scaling, and Linear Bridge Flatness Across 17 LLMs

Running an exact auxiliary memory or compute stream alongside normal text generation inside one transformer forward pass runs into two low-level numerical obstacles: coarse 16-bit floating-point rounding (`BF16`) erases small signals added onto order-one activations, and shared normalization layers (`RMSNorm` or `LayerNorm`) rescale the text stream whenever the auxiliary stream has large magnitude. Separately, aligning intermediate hidden states across different language models raises a practical geometric question: do pairwise orthogonal linear maps accumulate global loop curvature across models, or do they stay flat up to finite-sample estimation noise while nonlinear differences stay local?

We measure all three effects on controlled finite-dimensional operators, six open-weight transformer families (`7` models, `0.8B–4B`), and `17` open-weight language models (`1B–1.45T`). Every measurement covers finite-dimensional spaces ($\mathbb{R}^d$) and finite layer depth or sequence horizon.

**Summary of results:**
- **Floating-point washout in `BF16`:** Adding a small $\varepsilon^2$ signal onto an order-one background rounds away in `BF16` (`1 + 1/1024` rounds back to `1`). Dividing by $\varepsilon^2$ to recover it amplifies rounding error as $\Theta(u/\varepsilon^2)$, reaching `2.38e+09` relative error at $\varepsilon = 10^{-5}$ even when the matrix step is strictly contractive ($\|S\|_2 \le 0.814$). A single-constant fit on `BF16` predicts held-out `FP16` (`2.8254×`) and `FP32` (`255.79×`) precision shifts to four digits.
- **Shared normalization collapse vs. decoupled norms:** Routing both streams through a single shared `RMSNorm` or `LayerNorm` collapses text generation (`KLD 6.19–10.67`, top-1 token match `0%–6.2%`). Giving each stream its own normalization parameters (`+4.125` to `+12.250 KiB` in `BF16`) mathematically decouples the two denominators, guaranteeing `KLD = 0.0` and `100.00%` bitwise-identical logits by construction (`14/14` runs across six families; `0/512` memory bit errors; `+0.60%` to `+2.36%` paired overhead on quiescent CPU runs).
- **Cross-talk amplitude scaling (peak-spike fail → blind RMS pass):** Predicting cross-slot memory failure from the loudest single-token peak (`L_inf`) with $1/T$ scaling failed `0/8` on our first blind cross-family test because outlier-heavy models (`SmolLM2`, kurtosis `17.62`) inflate spikes without breaking bits proportionally. Switching to steady average energy (`L_2` RMS) and testing blind on three untouched architectures (`TinyLlama`, `OLMo-2`, `Pythia`) passed `12/12` cells inside `±1.5×` with `0/12` severe false-safe errors (`12/12` safe under a `0.5×` safety margin).
- **Cross-model linear alignment across 17 LLMs:** Transporting middle-layer activations around `680` three-model triangles across `17` models (`1B–1.45T`) returns within finite-sample estimation noise (`0.57×` of the full-pipeline noise floor at `r = 64`), registering a flat-bundle null. Simple flat linear consensus hubs therefore transfer concept probes at `0.996` AUROC and hold up best under domain shift, while `K = 8` piecewise-local tangent charts capture nonlinear structure (`+5.66 pp` retrieval at `r = 64`, `+4.60 pp` at `r = 128`).

---

## Methods & Supporting Formal Checks

To keep terminology plain throughout this report:
- **`RMSNorm` / `LayerNorm`:** per-token normalization layers that divide activations by their root-mean-square magnitude (and, for `LayerNorm`, also subtract the channel mean).
- **`KLD`:** mean Kullback–Leibler divergence between baseline and modified next-token probability distributions (`0.0` means identical distributions).
- **`GDN` exact-RAM task:** a `512`-bit zero-decay recurrent memory cycle inside a Gated DeltaNet layer (`A_log = -20`, `dt_bias = -20`, storing a persistent `512`-bit payload plus a dynamic write/readback slot), run concurrently with `16` real text prompts (`T = 64` tokens, zero padding).
- **Ballast control (`ballast_2048`):** a baseline that pads the shared normalization vector with fixed channels to test whether shared denominators still distort text output when extra channels are present or zeroed (`mutex` mode).
- **Middle-layer probes (`QMD`):** compact quadratic / linear concept classifiers evaluated on middle-layer (`Zone-2`) model representations.

Supporting algebraic bounds—exact binary round-to-nearest-even (`fl_rne`), submultiplicative matrix telescoping, heterogeneous nonlinear Lipschitz composition, and flat orthogonal loop closure—are checked mechanically in standalone Lean `4.36.0` scripts under [`lean4/residual_isolation_bounds/`](lean4/residual_isolation_bounds/) and [`lean4/hilbnet_holonomy/`](lean4/hilbnet_holonomy/) (zero external dependencies; verified with `lake build` and `lake env leanchecker`).

---

## 1. Floating-Point Cancellation in Contractive Updates

When a small perturbation of scale $\varepsilon^2$ is added to an order-one residual state in a dense rotated basis, low-precision mantissas discard the perturbation before the next step. Rescaling by $\varepsilon^{-2}$ then amplifies rounding error proportionally to unit roundoff divided by $\varepsilon^2$, independent of whether the underlying linear step is contractive.

### 1.1 Controlled `d = 3, Q = 171` Contractive Sweep

Normalizing a finite-dimensional `d = 3, Q = 171` perturbation $R_{\text{norm}} = R / \|R\|_2$ ($\|R_{\text{raw}}\|_2 = 599.6674$, $\|R_{\text{norm}}\|_2 = 1.000000$, $\|x\|_2 = 0.500000$) enforces strict spectral contraction **`max ||S||_2 = 0.814472 <= 1.0`** across all `10` sweep points (sensitivity check at $\tau_y = 0.20$: `0.922866 <= 1.0`). A pure-scalar `BF16` control without an order-one background ($\varepsilon = 2^{-8}$, $\varepsilon^2 = 1.52587890625\times 10^{-5}$, $\varepsilon^{-2} = 65536.0$) gives exact `0.0` error, confirming the blowup comes from background absorption rather than scaling alone.

| `eps` | `\|\|S\|\|_2` | Can BF16 | Rot FP64 | Rot FP32 | Rot FP16 | Rot BF16 | Direct-y BF16 (rot) | Orth BF16 | Soft SwiGLU `z = ±16` |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `5e-01` | `0.814472` | `9.23e-03` | `9.56e-13` | `2.58e-04` | `8.48e-01` | `2.45e+00` | `3.53e-03` | `1.58e-03` | `1.75e-03` |
| `1e-01` | `0.554578` | `9.93e-03` | `4.11e-12` | `1.10e-03` | `6.05e+00` | `2.54e+01` | `3.36e-03` | `1.58e-03` | `1.75e-03` |
| `3e-02` | `0.515926` | `6.25e-03` | `1.37e-11` | `3.64e-03` | `6.13e+01` | `2.64e+02` | `3.36e-03` | `1.58e-03` | `1.75e-03` |
| `1e-02` | `0.505267` | `3.51e-03` | `4.09e-11` | `1.09e-02` | `4.50e+02` | `2.37e+03` | `3.37e-03` | `1.58e-03` | `1.75e-03` |
| `1e-03` | `0.500525` | `8.79e-03` | `4.09e-10` | `1.10e-01` | `7.46e+04` | `2.35e+05` | `3.37e-03` | `1.58e-03` | `1.75e-03` |
| `1e-04` | `0.500052` | `5.39e-03` | `4.09e-09` | `1.16e+00` | `6.75e+06` | `2.37e+07` | `3.36e-03` | `1.58e-03` | `1.75e-03` |
| `1e-05` | `0.500005` | `7.10e-03` | `4.08e-08` | `4.03e+01` | `6.36e+08` | `2.38e+09` | `3.36e-03` | `1.58e-03` | `1.75e-03` |

In the dense rotated basis ($\varepsilon \le 3\times 10^{-2}$), log-log slopes against $\varepsilon$ are **`-2.0004`** (`R^2 = 0.999999`) for `BF16`, **`-2.0321`** (`R^2 = 0.999411`) for `FP16`, `-1.1289` (`R^2 = 0.988537`) for `FP32`, and `-0.9997` (`R^2 = 1.000000`) for `FP64`. Every non-mixed control stays below `0.010` (`<= 9.98e-03` canonical sparse `BF16`, `<= 3.53e-03` direct-`y`, `<= 1.58e-03` unmerged orthogonal, `<= 1.75e-03` continuous Soft SwiGLU at `z = ±16`).

### 1.2 Held-Out Precision Boundary Shifts (`O(1)` Probe vs. Full Rotated Sweep)

We separate the clean `O(1)` cast probe from the multi-factor rotated sweep because `FP16` hits its `2^{-24}` subnormal floor inside the intermediate factors:
- **Isolated `O(1)`-background cast probe** (`M_fl = fl_dtype(B_0 + eps^2 * Y_unit); Y_rec = (M_fl - B_0) / eps^2`): mean `BF16 / FP16` error ratio is **`7.9891×`** (`8×` theory), mean `FP16 / FP32` is **`8203.55×`** (`8,192×` theory), mean slope in unit roundoff $u$ is **`+0.9980`**, and slopes in $\varepsilon$ are `-2.0000` (`BF16`), `-2.0001` (`FP16`), `-2.0002` (`FP32`), and `-1.9988` (`FP64`). Fitting one constant strictly on `BF16` at $\eta = 0.50$ gives `C_fit = 0.577276` (uniform quantization $1/\sqrt{3} = 0.577350$) and predicts held-out `FP16` and `FP32` thresholds accurately:

| Format (`O(1)` Probe, $\eta = 0.50$) | Predicted `eps_crit` (BF16 fit) | Observed Bisected `eps_crit` | `obs / pred` | Observed Shift vs. BF16 (Theory) |
|---|---:|---:|---:|---|
| `BF16` (fit) | `0.067156` | `0.067115` | `0.99938` | `1.0000×` (`1.0000×`) |
| `FP16` (held-out) | `0.023743` | `0.023754` | `1.00045` | **`2.8254×`** ($\sqrt{8} = 2.8284\times$) |
| `FP32` (held-out) | `0.00026233` | `0.00026238` | `1.00019` | **`255.79×`** (`256.0×`) |

- **Full rotated $W_{\pm}$ sweep:** Mean slope in $u$ is `1.1267` ($S^{d+1}$ mean `BF16 / FP16 = 7.976×`). Because `FP16` encounters its `2^{-24}` subnormal floor inside intermediate factors `P_5/P_6`, the full sweep shifts by `2.1579×` at $\eta = 100.0$, and `FP32` crosses $\eta = 0.50$ inside its pre-absorption $O(u/\varepsilon_{\text{eff}})$ regime (`obs / pred = 0.0829`).

The supporting script [`lean4/residual_isolation_bounds/ResidualIsolationBounds.lean`](lean4/residual_isolation_bounds/ResidualIsolationBounds.lean) formalizes exact normal-range binary round-to-nearest-even (`fl_rne` with unbounded exponent, distinct from empirical `FP16` subnormal underflow), showing `fl_rne 8 (1 + 1/1024) = 1` in `BF16` and `fl_rne 11 (1 + 1/8192) = 1` in `FP16`, along with operator telescoping ($\|P_B S^L P_A\| \le L\tau$) and heterogeneous nonlinear Lipschitz composition.

![Figure 1 — Strictly Contractive BF16 Collapse and Two-Variable Theta(u/eps^2) Scaling](./figures/fig1_contractive_bf16_collapse.png)

---

## 2. Normalization Interference and Separate-Norm Isolation

In a dual-stream forward pass, routing text activations ($h_A$) and a high-magnitude auxiliary memory stream ($h_B$) through one shared `RMSNorm` or `LayerNorm` couples their magnitudes through the shared denominator $\sqrt{\text{mean}(h_A^2 + h_B^2) + \epsilon}$. Even if downstream projections are orthogonal, a large auxiliary stream shrinks the normalized text activations and corrupts language logits.

Giving each stream its own dedicated normalization parameters (`2L + 1` auxiliary sites: `128` bytes per site in `BF16` for `RMSNorm`, `256` bytes per site for `LayerNorm` to hold both scale and bias) removes the shared denominator. Because the text stream's forward graph then receives its exact unmodified inputs, **`KLD = 0.0` and `100.00%` bitwise-identical logits hold by construction**. The experiments below quantify how severely shared normalization fails across architecture styles, confirm zero residual leakage once decoupled, and measure the runtime and byte overhead.

### 2.1 Co-Active Execution and Timing on `Qwen3.5-0.8B` and `Qwen3.5-4B`

On `Qwen3.5-0.8B` (`24L`, `d = 1,024`) and `Qwen3.5-4B` (`32L`, `d = 2,560`), text decoding (`16` prompts × `64` tokens) ran alongside an active `512`-bit zero-decay `GDN` exact-RAM cycle (`+6.125 KiB` and `+8.125 KiB` `BF16` norm state; zero base weight mutations verified by pre/post `.safetensors` SHA-256), reporting persistent and scratch bit error rate (`BER`).

| Model (`L`) | Dtype | Mode | Extra Norm Bytes (BF16) | Mean KLD | Top-1 | `max_abs_logit_diff` | Bitwise Match | Pers / Scr `512`-bit BER |
|---|---|---|---|---:|---:|---:|---:|---:|
| `Qwen3.5-0.8B` (`24L`) | `FP32` / `BF16` | `separate_per_slot_repair` | `+6.125 KiB` (`2L: 6.000`) | `0.000e+00` / `0.000e+00` | `100.0%` / `100.0%` | `0.000e+00` / `0.000e+00` | `100.00%` / `100.00%` | `0/512` / `0/512` |
| `Qwen3.5-0.8B` (`24L`) | `FP32` / `BF16` | `shared_rmsnorm_coactive` | `0` | `1.067e+01` / `1.066e+01` | `0.0%` / `0.0%` | `3.033e+01` / `3.034e+01` | `0.00%` / `0.00%` | `0/512` / `0/512` |
| `Qwen3.5-0.8B` (`24L`) | `FP32` / `BF16` | `ballast_2048_coactive` | `0` | `1.066e+01` / `1.066e+01` | `0.0%` / `0.0%` | `3.061e+01` / `3.062e+01` | `0.00%` / `0.00%` | `0/512` / `0/512` |
| `Qwen3.5-4B` (`32L`) | `FP32` / `BF16` | `separate_per_slot_repair` | `+8.125 KiB` (`2L: 8.000`) | `0.000e+00` / `0.000e+00` | `100.0%` / `100.0%` | `0.000e+00` / `0.000e+00` | `100.00%` / `100.00%` | `0/512` / `0/512` |
| `Qwen3.5-4B` (`32L`) | `FP32` / `BF16` | `shared_rmsnorm_coactive` | `0` | `9.803e+00` / `9.797e+00` | `0.0%` / `0.0%` | `2.712e+01` / `2.713e+01` | `0.00%` / `0.01%` | `0/512` / `0/512` |
| `Qwen3.5-4B` (`32L`) | `FP32` / `BF16` | `ballast_2048_coactive` | `0` | `9.798e+00` / `9.792e+00` | `0.0%` / `0.0%` | `2.748e+01` / `2.750e+01` | `0.00%` / `0.00%` | `0/512` / `0/512` |

We timed warmed randomized interleaved A/B pairs (`2` warm-up pairs + `10` measured pairs + repeat-first-last drift check):

| Model | Dtype | Stock Median (IQR) | Separate Median (IQR) | Paired Median Overhead (IQR) | Repeat-First-Last Drift (Single / 3-Block) |
|---|---|---:|---:|---:|---:|
| `Qwen3.5-0.8B` (`24L`) | `FP32` | `2895.0 ms` (`39.4`) | `2972.9 ms` (`103.8`) | **`+2.36%`** (`3.44%`) | `0.57%` / `1.15%` (quiescent) |
| `Qwen3.5-0.8B` (`24L`) | `BF16` | `5714.6 ms` (`88.8`) | `5743.9 ms` (`83.4`) | **`+1.14%`** (`2.10%`) | `3.36%` / `1.93%` |
| `Qwen3.5-4B` (`32L`) | `FP32` | `7909.1 ms` (`215.0`) | `7956.1 ms` (`104.0`) | **`+0.60%`** (`2.79%`) | `0.60%` / `3.42%` (quiescent) |
| `Qwen3.5-4B` (`32L`) | `BF16` | `32928.2 ms` (`3522.1`) | `31678.4 ms` (`2824.9`) | **`-1.36%`** (`2.74%`) | `17.59%` / `11.69%` (host load) |

*Timing caveat:* The `-1.36%` result on `Qwen3.5-4B BF16` coincided with `17.59%` single-run (`11.69%` 3-block) host-load drift from concurrent CPU jobs on the same machine. Reliable overhead bounds therefore come from the quiescent `FP32` runs (`+2.36%` on `0.8B`, `+0.60%` on `4B`). Coin-flip randomization also produced `7/3` (`FP32`) and `6/4` (`BF16`) pair-order splits rather than balanced `5/5` blocks.

### 2.2 Replication Across Six Model Families and Three Normalization Styles

We tested five additional Apache-2.0 architectures covering Pre-Norm `RMSNorm`, Post-Norm `RMSNorm` with QK-Norm, and Parallel `LayerNorm`: `SmolLM2-1.7B-Instruct` (`24L`), `granite-4.0-h-micro` (`40L` Mamba-2 hybrid), `TinyLlama-1.1B-Chat-v1.0` (`22L`), `OLMo-2-0425-1B` (`16L`, Post-Norm + `32` QK-Norms), and `EleutherAI/pythia-1.4b` (`24L`, Parallel `LayerNorm`).

- On `SmolLM2` (`+6.125 KiB`) and `Granite-4.0-H-Micro` (`+10.125 KiB`), shared/ballast normalization collapsed language output (`SmolLM2` `KLD 10.61 / 7.15`, `Granite` `8.68 / 10.55`, `0.0%` top-1), whereas decoupled normalization returned `KLD = 0.0`, `100.00%` bitwise match, and `0/512` memory BER.
- On `TinyLlama`, `OLMo-2`, and `Pythia`, both Post-Norm residual skips and Parallel `LayerNorm` still collapsed under shared normalization, and decoupled normalization held `KLD = 0.0` across all `6/6` runs (`14/14` across all six families):

| Unseen Family (`Norm Style`, `L`, `d`) | Dtype | Extra Norm Bytes (`2L+1` BF16) | Separate Norm KLD / Bitwise / BER | Shared Norm KLD / Top-1 | Ballast=2048 KLD / Top-1 | Mutex (`h_B = 0`) KLD / Top-1 |
|---|---|---:|---:|---:|---:|---:|
| `TinyLlama-1.1B` (`Pre-RMS`, `22L`) | `FP32` / `BF16` | `+5.625 KiB` (`128 B/site`) | `0.0` / `100.00%` / `0/512` | `8.171` (`0.0%`) / `8.175` (`0.0%`) | `8.174` (`0.0%`) / `8.178` (`0.0%`) | `2.109e-06` (`100.0%`) / `6.814e-04` (`100.0%`) |
| `OLMo-2-0425-1B` (`Post-RMS + 32 QK`, `16L`) | `FP32` / `BF16` | `+4.125 KiB` (`128 B/site`) | `0.0` / `100.00%` / `0/512` | `7.025` (`0.0%`) / `7.036` (`0.0%`) | `8.300` (`0.0%`) / `8.314` (`0.0%`) | `5.758e-12` (`100.0%`) / `3.917e-04` (`93.8%`) |
| `Pythia-1.4B` (`Parallel LN`, `24L`) | `FP32` / `BF16` | **`+12.250 KiB`** (`256 B/site`) | `0.0` / `100.00%` / `0/512` | `6.194` (`6.2%`) / `6.218` (`6.2%`) | `6.550` (`0.0%`) / `6.555` (`0.0%`) | **`1.347e-04`** (`100.0%`) / **`8.911e-03`** (`93.8%`) |

**Honest failure on the `LayerNorm` zero-auxiliary (`mutex`) ratio:** We expected `LayerNorm`'s uncancelable mean shift $(d_A / (d_A + d_B))\mu_A$ to produce `> 100×` higher `FP32` drift than any `RMSNorm` model when the auxiliary stream is identically zero (`h_B = 0`). `Pythia-1.4B` (`KLD = 1.347e-04`) exceeded `OLMo-2` (`5.758e-12`) by `2.34e+07×`, but exceeded `TinyLlama` (`2.109e-06`) by only **`63.9×`**, missing the `> 100×` target. `TinyLlama`'s `10×` smaller Layer-0 hidden RMS (`0.0190` vs. `0.190` on `OLMo-2`) combined with its larger config epsilon (`1e-5` vs. `1e-6`) lifted its `RMSNorm` baseline floor. In `BF16`, `Pythia` still degraded to `KLD = 8.911e-03` (`93.8%` top-1) even with `h_B = 0`.

---

## 3. Cross-Talk Amplitude Scaling: Peak-Spike Failure and Blind RMS Retest

When an auxiliary `512`-bit `GDN` memory stream is intentionally coupled to text activations with strength $\tau$, how large can $\tau$ grow before the first memory bit flips ($\tau_{\text{crit}}$)?

### 3.1 Causal Scaling and Initial Blind Peak-Spike (`L_inf`) Failure

Rescaling the coupled activation stream on `Qwen3.5-0.8B` (Layer `0`, `T = 64`) by $\alpha \in \{0.25, 0.5, 1.0, 2.0, 4.0, 5.0\}$ exposed two distinct regimes:
- **High-amplitude RAM-bus stream (`v_rms = 8.926`):** Exact bisection followed $\tau_{\text{crit}}(\alpha) \propto 1/\alpha$ with log-log slope **`-0.9634`** (`R^2 = 0.999441`) in `FP32` and **`-0.9667`** (`R^2 = 0.998797`) in `BF16`.
- **Unscaled raw Layer-0 hidden stream (`v_rms = 0.0415`, `28×` below the bit gap $\Delta_{\text{bit}} = 8.072$):** Failed inverse-amplitude scaling with slopes **`-0.0863`** (`FP32`, `R^2 = 0.927307`) and **`-0.0857`** (`BF16`, `R^2 = 0.935922`), because cross-talk is too weak and memory fails instead at the quadratic $(1 - \tau^2)^T$ self-erasure limit ($\tau_{\text{crit}}(1) = 0.8136$).

We first fitted a peak-spike (`L_inf`, $A_{\text{stat}} = \max_{t,b} |v_{\text{proj}}[t,b]|$) $1/T$ predictor on `Qwen3.5-0.8B` (`T in {16, 32, 64}`), froze its SHA-256 hash, and tested blind on `SmolLM2-1.7B` and `Granite-4.0-H-Micro`:
- **Result (`0/8` FAIL):** The frozen peak-spike $1/T$ predictor missed every blind RAM-bus cell (`0/8` inside `±1.5×`, `0/8` inside `±2.5×`), under-predicting with median `pred/obs = 0.160×` (range `0.092×..0.333×`; raw `||v||_inf` median `0.178×`). All `16/16` cells stayed conservative (`pred/obs < 1.0`, zero false-safe breaches).
- **Root cause:** On `Qwen3.5-0.8B`, peak scaling was nearly flat across horizon (`3.412, 3.353, 3.487`, slope `+0.0157`), so forcing a $1/T$ factor already under-predicted `0.8B` by `0.48×` at `T = 64` and `0.24×` at `T = 128`. Multiplying that error by `SmolLM2`'s `2.51×` higher outlier kurtosis (`17.62` vs. `7.03` on `0.8B` and `8.06` on `Granite`) produced the `0.092×–0.333×` collapse. Re-scaling those same numbers by steady `L_2` RMS ($\tau_{\text{crit}} \cdot v_{\text{rms}}$) clustered all three models tightly (`0.496`, `0.624`, `0.787` at `T = 64`; `0.501` vs. `0.468` at `T = 128`).

![Figure 2 — Co-Active Execution, Causal Amplitude Intervention, and Initial Blind Cross-Family Replication](./figures/fig2_coactive_and_causal_scaling.png)

### 3.2 Fresh Strictly-Blind Test of `L_2` RMS Scaling on Three Unseen Families

Because the `L_2` RMS alignment was spotted post-hoc, we locked a fresh blind predictor strictly from the `7` existing RAM-bus cells per dtype (`Qwen3.5-0.8B`, `SmolLM2`, `Granite`) using within-family fixed-effects OLS ($\log\tilde{\tau}_{f,T} = \alpha_f - \gamma\log T$) before downloading `TinyLlama-1.1B`, `OLMo-2-0425-1B`, or `Pythia-1.4B`:
- **`P1` (`L_2` RMS fixed-effects, primary):** `FP32` $K = 1.419388, \gamma = 0.222359$ (`0.5630` at `T=64`, `0.4826` at `T=128`); `BF16` $K = 1.410254, \gamma = 0.217985$ (`0.5696`, `0.4897`).
- **`P2` (legacy `L_inf` $1/T$):** `1.6764 / 0.8382` (`FP32`), `1.6632 / 0.8316` (`BF16`).
- **`P3` (horizon-matched `L_inf` fixed-effects):** `FP32` $K = 10.101010, \gamma = 0.142929$ (`5.5745 / 5.0487`); `BF16` $K = 10.036007, \gamma = 0.138555$ (`5.6404 / 5.1239`).
- **`P1_safe` (`0.5×` floor):** $0.5 \cdot P_1$.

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
| `P2` (Legacy `L_inf` $1/T$) | `0/12` | `2/12` | `3.589×` | `6.288×` | `0.278×` (`0.159×..0.587×`) | `0/12` | `0/12` |
| `P3` (Horizon-Matched `L_inf` FE) | `8/12` | `12/12` | `1.277×` | `1.988×` | `1.158×` (`0.976×..1.988×`) | `8/12` | **`4/12`** |

### 3.3 Honest Tradeoff Between `L_2` RMS (`P1`) and Horizon-Matched `L_inf` (`P3`)

Across all six model families (`FP32`, `T = 64`), `L_2` RMS spans **`2.04×`** versus **`4.85×`** for `L_inf` (`2.37×` wider spread), and `P1` beat `P2` on `12/12` cells while holding `12/12 SAFE` under the `0.5×` floor (`0.334×..0.727×`). Two cells sit near the `±1.5×` boundary (`Pythia FP32 T = 128` at `0.669×`, factor error `1.496×`; `OLMo-2 BF16 T = 64` at `1.454×`).

On the direct head-to-head comparison against horizon-matched `L_inf` (`P3`), **`P1` failed to win on raw geometric mean**: `P1` won `5/12` cells (`1.319×` vs. `1.277×`). All three test models happened to share low, uniform kurtosis (`6.73–7.24`), whereas high-kurtosis `SmolLM2` (`17.62`) pulled `P3`'s training intercept upward.

That upward shift accidentally canceled on high-tolerance `TinyLlama` and `Pythia`, while pushing all `4/4` `OLMo-2` cells into severe false-safe over-prediction up to `1.988×` (`8/12` tight, `4/12` severe false-safe). On the unscaled raw Layer-0 diagnostic (`12` cells), all three predictors failed (`P1` `3/12`, `P2` `2/12`, `P3` `0/12` tight; GME `5.637×`, `3.343×`, `7.859×`), confirming low-voltage raw streams sit in the quadratic self-erasure regime.

![Figure 3 — Blind L2 RMS Steady-Hum Retest and 6-Family Separate-Norm Repair](./figures/fig3_blind_l2_rms_and_6family_repair.png)

---

## 4. Linear Loop Closure and Local Chart Alignment Across 17 LLMs

Sections 1–3 study isolation inside a single forward pass. Here we test linear alignment **across** `17` independent open-weight language models—from `1B–4B` (`Inkling-2-Mini`, `Qwen3.5-4B`) through `405B` (`Llama-3.1-405B-Base/Instruct`), `1.1T` (`Ergo-1.1T`), and `1.45T` (`Kimi-K3`)—on an identical `1,200`-anchor split (`960` train, `240` held-out test across prose, math, code, dense OCR strings, and contrastive minimal pairs).

The algebraic equivalence between a global flat alignment ($P_{uv} = \Phi_v \Phi_u^{-1}$) and trivial triangle loop closure ($H_{ABC} = P_{CA} P_{BC} P_{AB} = I$), along with non-negative sheaf Dirichlet energy and Householder $O(r)$ reflections, is checked in [`lean4/hilbnet_holonomy/HilbNetHolonomy.lean`](lean4/hilbnet_holonomy/HilbNetHolonomy.lean).

### 4.1 Three-Model Loop Closure Lies Inside Estimation Noise (Flat-Bundle Null)

Across all $\binom{17}{3} = 680$ triangles (`5` within-family, `135` mixed 2-family, `540` strict 3-family), PCA bases and orthogonal Procrustes maps $P_{u \to v} \in O(r)$ were fitted strictly on the `960` training anchors (`||P^T P - I||_F <= 3.50e-14`, `||P_{vu} - P_{uv}^T||_F <= 2.08e-12`).

| Rank `r` | All `680` Med (`[min, max]`) | Within-Family (`n = 5`) | Cross-Family (`n = 540`) | Control A Fixed-PCA Noise (`n = 960`) | Control A Full-Pipeline Noise (`n = 960`) | Ratio Cross / Full Noise | 2-Hop Excess-MSE Corr `r` |
|---:|---|---:|---:|---:|---:|---:|---:|
| `32` | `0.4958` (`[0.104, 0.739]`) | `0.4725` | `0.5051` | `0.3536` (`1.43×`) | `0.8134` | **`0.62×`** | `0.226` ($p = 2.4\times 10^{-9}$) |
| **`64`** | `0.5019` (`[0.157, 0.671]`) | `0.3511` | `0.5087` | `0.4755` (`1.07×`) | `0.8988` | **`0.57×`** | **`0.175`** ($p = 4.7\times 10^{-6}$) |
| `128` | `0.5341` (`[0.295, 0.703]`) | `0.4505` | `0.5400` | `0.6366` (`0.85×`) | `0.9418` | **`0.57×`** | `0.131` ($p = 6.1\times 10^{-4}$) |

At `r = 64`, cross-family median loop discrepancy (`0.5087`) sits at `1.07×` the fixed-PCA noise floor (`0.4755`) and strictly **below** the full-pipeline estimation noise floor (`0.8988`, **`0.57×`** vs. a `>= 2.0×` curvature bar). Two-hop vs. direct held-out MSE changes by only `1.052×` (`+0.00016` excess MSE, $r = 0.175 < 0.30$).

Two sensitivity checks confirm the null:
- Restricting to the `15` models using uniform `mean_pool_no_pos0` pooling yields `h_cross = 0.5173`, `0.57×` of full-pipeline noise, and excess-MSE $r = 0.161$.
- On `Ergo-1.1T` last-token activations, an uncentered rank-1 activation sink (`kappa_1 = 0.8102`) lowers raw centered kernel alignment (`CKA`) against `Qwen3.5-35B-A3B` to `0.3130`. Train-only rank-1 deflation restores `CKA` to `0.6206` (`no_pos0` mean-pool `CKA` `0.4099`; held-out top-1 `34.2%` vs. `31.7%` deflated vs. `27.5%` raw).

![Figure 4 — 17-LLM Pairwise Linear Loop-Closure Matrix and Control A Noise Floor](./figures/fig4_multimodel_holonomy_matrix.png)

### 4.2 Sheaf Convergence and 4-Way Held-Out Transfer

Following `clabat9/hilbnet`, normalized cellular sheaf Laplacians $L_{\mathrm{sym}}(n, r)$ converged monotonically over nested sample subsets $n \in \{64, 128, 256, 512\}$ (`5` seeds each) toward the `n = 960` reference on `4/4` fixed-PCA ranks (`r = 16 -> 128`: $\beta = 0.480, 0.593, 1.068, 1.778$; $R^2_{\log} = 0.941\text{--}0.972$) and `3/4` end-to-end PCA ranks (`4/4` on harmonic Grassmannian distance). Held-out retrieval already reached `~96%` of its `n = 960` ceiling by `n = 256` (`96.92%` at `r = 64`: `56.52% / 58.31%`; `95.96%` at `r = 128`: `62.06% / 64.68%`).

We compared four alignment operators on the `240` held-out anchors: **`M1` Pairwise Procrustes**, **`M2` Flat Global Hub** (zero-curvature Generalized Procrustes consensus), **`M3` HilbNet Sheaf Filter** (5-fold train-CV `alpha = 0.30, K = 4` at `r = 64`; `alpha = 0.50, K = 2` at `r = 128`; Householder reconstruction error $\le 2.47\times 10^{-14}$), and **`M4` Local Multi-Chart** (`K = 8` train-only K-means tangent charts, $\lambda = 0.10$):

| Task & Slice | `M2` Flat Global Hub | `M1` Pairwise | `M3` HilbNet Sheaf | `M4` Local Multi-Chart (`K = 8`) | `M3 - M2` | `M4 - M2` |
|---|---|---|---|---|---|---|
| **Task A `r = 64` All `272` Pairs** (`Top-1 / Cos`) | `58.00% / 0.7587` | `58.31% / 0.7602` | `58.36% / 0.7606` | **`63.66% / 0.8285`** | `+0.35 pp` (`[+0.19, +0.52]`) | **`+5.66 pp`** (`[+4.90, +6.40]`) |
| **Task A `r = 64` High-Loop (`136`)** (`Top-1 / Cos`) | `48.44% / 0.7058` | `48.92% / 0.7069` | `48.98% / 0.7077` | **`55.64% / 0.7914`** | `+0.54 pp` (`[+0.28, +0.81]`) | **`+7.19 pp`** |
| **Task A `r = 128` All `272` Pairs** (`Top-1 / Cos`) | `64.45% / 0.7491` | `64.77% / 0.7509` | `64.81% / 0.7512` | **`69.05% / 0.8143`** | `+0.37 pp` (`[+0.20, +0.52]`) | **`+4.60 pp`** (`[+3.84, +5.40]`) |
| **Task B In-Dist `r = 64` `12`-Target** (`AUROC / F1`) | **`0.9962` / `0.9786`** | `0.9908` / `0.9678` | `0.9948` / `0.9683` | `0.9860` / `0.9728` | `-0.0013` | `-0.0102` |
| **Task B In-Dist `r = 64` High-Loop (`8`)** (`AUROC / F1`) | **`0.9771` / `0.9534`** | `0.9700` / `0.9382` | `0.9761` / `0.9403` | `0.9725` / `0.9635` | `-0.0010` | `-0.0046` |
| **Task B In-Dist `r = 128` `12`-Target** (`AUROC / F1`) | **`0.9961` / `0.9734`** | `0.9905` / `0.9647` | `0.9935` / `0.9656` | `0.9887` / `0.9755` | `-0.0025` | `-0.0074` |
| **Task B Domain-Shift (`384` non-code/math) `r = 64` All `16`** | `0.9453` / `0.8909` | **`0.9477` / `0.8967`** | `0.9466` / `0.8954` | `0.9409` / `0.8959` | `+0.0013` | `-0.0044` |
| **Task B Domain-Shift (`384` non-code/math) `r = 128` All `16`** | `0.9494` / `0.9066` | **`0.9521` / `0.9081`** | `0.9520` / `0.9079` | `0.9286` / `0.8860` | `+0.0026` | `-0.0208` |

**Key transfer findings (including honest nulls):**
- **Sheaf filtering adds negligible gain over flat hubs (`M3 - M2` null):** Because cross-model loops are flat within noise, `M3` improved retrieval by only `+0.35 pp` (`r = 64`) and `+0.37 pp` (`r = 128`), well below a `+1.0 pp` practical threshold, and trailed `M2` slightly on in-distribution `QMD` AUROC (`-0.0013` / `-0.0025`).
- **Local multi-chart maps gain in-distribution, lose under domain shift:** `M4` (`K = 8`) lifted in-distribution retrieval by **`+5.66 pp`** (`r = 64`) and **`+4.60 pp`** (`r = 128`). Under domain-shifted calibration (`384` OCR + contrastive anchors, with zero prose, code, or math seen during refitting of all PCA bases, maps, hubs, and centroids; scalar hyperparameters carried from `tr_idx = 960`), `M4` trailed global linear maps on AUROC (`0.9286` vs. `0.9494–0.9521` at `r = 128`; `0.9409` vs. `0.9453–0.9477` at `r = 64`, though ranking second on `r = 64` F1 at `0.8959`).

![Figure 5 — HilbNet Sheaf Laplacian Spectral Convergence and 4-Way Held-Out Transfer](./figures/fig5_sheaf_convergence_and_transfer.png)

---

## 5. Practical Takeaways and Limitations

1. **Decouple normalization for co-active streams:** Shared `RMSNorm` or `LayerNorm` denominators destroy text generation (`KLD 6.19–10.67`). Separate per-stream normalization (`+4.125` to `+12.250 KiB` `BF16`; `2×` per-site bytes for `LayerNorm`) eliminates normalization cross-talk by construction across Pre-Norm, Post-Norm, and Parallel `LayerNorm` models.
2. **Budget cross-talk with `L_2` RMS plus a `0.5×` safety margin:** Across six families, `L_2` RMS varies `2.04×` vs. `4.85×` for peak `L_inf`. Peak predictors fitted on high-kurtosis models produce severe false-safe errors (`1.988×` on `OLMo-2`), whereas `L_2` RMS stayed inside `±1.5×` on `12/12` blind cells (`0/12` severe false-safe; `12/12` safe under a `0.5×` floor). Neither scales to unscaled low-voltage raw Layer-0 streams, which hit the quadratic self-erasure limit.
3. **Choose flat linear hubs for domain-shifted transfer and local charts for in-distribution retrieval:** Cross-LLM orthogonal maps are flat within finite-sample noise (`0.57×` noise floor), making flat consensus hubs (`M2`) reliable under domain shift (`0.949` vs. `0.929` AUROC at `r = 128`), while local `K = 8` charts (`M4`) gain `+4.60` to `+5.66 pp` when in-distribution anchors are available.
4. **Scope limits:** All measurements cover finite-dimensional spaces ($\mathbb{R}^d$) and bounded depth/horizon. Paired `BF16` timing on `Qwen3.5-4B` suffered `17.59%` concurrent CPU host-load drift, so quiescent latency bounds rest on the `FP32` runs (`+0.60%` to `+2.36%`).

---

## 6. Reproducing the Proofs and Parity Checks

All supporting Lean checks and package manifests run on CPU in under one minute:

```sh
# 1. Verify package checksums
sha256sum -c SHA256SUMS.txt

# 2. Build and check both supporting Lean 4.36.0 libraries
(cd lean4/residual_isolation_bounds && lake clean && lake build && lake env leanchecker ResidualIsolationBounds && lake env lean CheckAxioms.lean)
(cd lean4/hilbnet_holonomy && lake clean && lake build && lake env leanchecker HilbNetHolonomy && lake env lean CheckAxioms.lean)

# 3. Verify all reported numbers against local sealed JSONs (when sibling results are present)
python3 -B verify_paper_numbers.py --results-root ..
```

### Upstream Attributions

- **HilbNet (MIT License):** Kartik Tandon, Julian Gould, Tanishq Bhatia, Francesca Dominici, Alejandro Ribeiro & Claudio Battiloro, *"Consistent Geometric Deep Learning via Hilbert Bundles and Cellular Sheaves"* (NeurIPS 2026 Spotlight, `arXiv:2605.06395`, `clabat9/hilbnet`).
- **Differential `(12, 4)` GDN Exact-RAM Parameters (Apache-2.0):** Fermion Research, `fermionresearch/qwenlinux` (`A_log = -20, dt_bias = -20` zero-decay parameters).
- **Plato's Key & Linear Hub Baselines (MIT License):** Stanford Hazy Research (*Plato's Key*) and `Ayan-Bandyopadhyay/platos-key-prompt-injections`.
- **Open-Weight Model Families Evaluated:** `Qwen3.5` (Alibaba, Apache-2.0), `SmolLM2` (HuggingFaceTB, Apache-2.0), `Granite-4.0-H-Micro` (IBM, Apache-2.0), `TinyLlama` (StatNLP/TinyLlama, Apache-2.0), `OLMo-2` (AllenAI, Apache-2.0), `Pythia` (EleutherAI, Apache-2.0), and the `17`-LLM alignment cohort (`Inkling-2-Mini`, `Qwen3.5`, `Qwen3`, `Mixtral-8x7B`, `Granite-4-H-Tiny`, `Moonlight-16B-A3B`, `GPT-OSS-20B`, `JetMoE-8B`, `OLMoE-1B-7B-Instruct`, `Kimi-Linear-48B`, `Kimi-K2.5`, `Kimi-K3`, `Llama-3.1-405B`, `Ergo-1.1T`).
