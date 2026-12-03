# Read-Only Cross-Architecture Neuron Microscopes: Why Nonlinear SwiGLU Probes Transfer Across 13 Architectures While Zero-Backprop Writing Fails at 27B

## Abstract

A compact, **8,192-byte** (`8 KB` at FP16, `d = 2,048`) **Dual-Weight SwiGLU** probe aligned via a single closed-form Ridge regression (**Plato's Key**) transfers neuron-level interpretability across model families and parameter scales with **zero donor weights at deployment** and **`17.4 us`** host overhead (`0.050%` of a `35.073 ms` forward pass at `k = 32` sensors). Across `417` mapped acoustic-trait neurons in `Qwen3-TTS-12Hz` (`0.6B -> 1.7B`), nonlinear SwiGLU probes lift held-out Spearman rank correlation from Linear QMD (`r = -0.0064`) to **`r = 0.8532`** (`100%` of neurons above `r = 0.50`; **`r = 0.9158`** across `17` named prosody/paralinguistic traits). Across `13` distinct LLMs up to `1.45T` parameters—spanning dense transformers, sparse MoEs, and a `Mamba-2` hybrid—`13` Zone-2 concept microscopes achieve median Spearman `r = 0.7669–0.8964` (`median 0.8337`), outperforming embedding-layer and LM-head baselines on `13/13` architectures for `12/13` concepts.

The symmetric write hypothesis—transplanting those same dual SwiGLU weights into a `27B` host (`H = 5,120`) without host backpropagation—fails across every tested configuration, halting `405B` write transfer in favor of read-only deployment. Although our deflated orthogonal spectral projector (`P_def95`, `q_prot_dim = 2,278`, `null_dim = 2,842`, idempotence error `9.06e-14`) isolates the preserved prose subspace to `3.93e-15–6.16e-14` Frobenius leak (`17/24` micro-eval items preserved across all `45` injected runs, `0` regressions), zero-backprop writes yield at most `-0.0021` nats (`S4`, vs. a `-0.015`-nat bar) and `-0.0050` nats (`S5` scalar recalibration).

Even a `4B` Math specialist validated at `-0.1970` nats native self-gain produces `+0.0024` / `+0.0006` / `-0.0001` nats (`S4` `spec - base` delta) on `27B`. By contrast, native in-host `P_def95` static MLPs achieve `-0.4013` nats (`1.3919` vs. `1.7932` stock) and `30/72` (`41.67%`) multi-step task accuracy at `0.00000` waking KLD when gated by deterministic host verification. Across nine live OOD telemetry suites and danger-fuse ablations, microscope deployment is governed by three empirical boundaries: the **Anchor Support Law**, **Benign-Only Threshold Drift**, and **Within-Manifold Semantic-Swap Blindness** (`0.5707` AUROC). Neuron microscopes belong strictly upstream as fast read-only early-warning sensors feeding deterministic host verifiers, never as standalone security gates or zero-backprop weight writers.

---

## 1. Upstream Lineage and Dual-Weight SwiGLU Formulation

This workflow synthesizes three open-source lines of interpretability research:
- **Interactive neuron catalogs and explorers:** `lyramakesmusic/neuron-explorer` (MIT; steering-first `Qwen3.5-4B` neuron catalog/explorer), whose interactive discovery workflow directly motivated building portable cross-architecture microscopes.
- **Native neural feature catalogs:** `areu01or00/qwen-tts-neuron-mapping` and `areu01or00/inkling-image-shield` (`areu01or00`, MIT), contributing the `417` cataloged acoustic trait neurons across `9` `Qwen3-TTS-12Hz-0.6B-Base` talker layers and untouched vision-tower defense neurons.
- **Closed-form linear cross-model keys and prompt-injection stress tests:** Stanford Hazy Research's *Plato's Key* and `Ayan-Bandyopadhyay/platos-key-prompt-injections` (MIT), which independently documented out-of-support AUROC drops on factual Q&A hubs and F1 threshold drift under domain shift.

### Why Linear Probes Collapse While Dual-Weight SwiGLU Transfers

Modern transformer MLPs compute a bilinear gated product $\phi_j(h) = \mathrm{SiLU}(h \cdot w_{\text{gate}, j}) \odot (h \cdot w_{\text{up}, j})$ for neuron index $j$ at hidden state $h \in \mathbb{R}^{d_{\text{src}}}$. Attempting to monitor neuron $j$ across architectures by solving a single linear regression from target hidden states $h_t \in \mathbb{R}^{d_{\text{tgt}}}$ onto scalar activation $\phi_j(h_s)$ (**Linear QMD**) fails whenever $\phi_j$ is parity-sensitive or conditionally gated along orthogonal axes (measured `r = -0.0064` across `417` TTS neurons).

Instead, a **Dual-Weight SwiGLU Microscope** fits one closed-form `+1/n`-intercept-leverage Leave-One-Out Cross-Validation (LOOCV) Ridge map $R: \mathbb{R}^{d_{\text{tgt}}} \to \mathbb{R}^{d_{\text{src}}}$ over layer activations (`W_map` plus offset `b_map`), then pulls both weight vectors of source neuron $j$ backward onto the target hidden space and stores them in FP16:

$$\tilde{w}_{\text{gate}, j} = R^{\top} w_{\text{gate}, j}, \quad \tilde{w}_{\text{up}, j} = R^{\top} w_{\text{up}, j}, \quad b_{g, j} = w_{\text{gate}, j}^{\top} b_{\text{map}}, \quad b_{u, j} = w_{\text{up}, j}^{\top} b_{\text{map}}$$

At target inference time, the compiled probe evaluates $\hat{\phi}_j(h_t) = \mathrm{SiLU}(h_t \cdot \tilde{w}_{\text{gate}, j} + b_{g, j}) \odot (h_t \cdot \tilde{w}_{\text{up}, j} + b_{u, j})$ directly in the target stream. Per-neuron FP16 weight-row storage is $2 \times d_{\text{tgt}} \times 2\text{ B}$ (`8,192 B` at `d = 2,048`; `20,480 B` at `d = 5,120`, plus `8 B` for the two FP32 scalar biases $b_{g, j}, b_{u, j}$), with **zero source weights** retained on the host.

---

## 2. Read-Side Transfer Across `417` Speech Neurons and `13` LLMs Up to `1.45T`

![Read-Side Fidelity vs 27B Zero-Backprop Write Failure](figures/fig1_read_vs_write_asymmetry_27b.png)

*Figure 1. **Panel A:** Dual-Weight FP16 SwiGLU microscopes recover held-out neuron rank order (`r = 0.853` across `417` TTS neurons; `0.916` across `17` named traits; `0.767–0.896` across `13` LLMs up to `1.45T`) where Linear QMD (`-0.006`), raw index matching (`0.003`), and layer-mismatched keys (`0.247`) fail. **Panel B:** Every zero-backprop (`S4`) and scalar-recalibrated (`S5`) transplant into a `27B` host fails to reach the pre-registered `-0.015`-nat bar, even when driven by a validated `4B` Math specialist (`-0.1970` nats native self-gain).*

| Transfer Suite | Scope / Architectures | Control Baseline | SwiGLU / QMD Result | Runtime Overhead / Footprint |
|---|---|---|---|---|
| **Cross-Scale Speech (`0.6B -> 1.7B`)** | `Qwen3-TTS-12Hz`, `9` talker layers (`L17, L20–L27`), `417/417` active neurons | Linear QMD `-0.0064`; Raw idx `0.0034`; Random `-0.0003`; Wrong layer `0.2466` | **Median `r = 0.8532`** (`mean = 0.8607`); **`417/417` (`100%`) `r > 0.50`**; `read_key_heldout_cos = 0.9392–0.9734` | `8,192 B` FP16/neuron (`0` source weights) |
| **`17` Named Prosody Neurons (`0.6B -> 1.7B`)** | *Laughing while talking*, *Someone else joins in*, *Whispering*, *Natural pauses* | Linear QMD spans `-0.6891..0.7873`; per-neuron baseline unstable | **Median `r = 0.9158`** (range `0.8434–0.9464`) | `8,192 B` FP16/neuron |
| **`13`-Architecture LLM Span (`27B -> 1.45T`)** | `ergo_1t`, `gpt_oss_20b`, `granite_4_h_tiny` (`Mamba-2`), `inkling_2_mini`, `kimi_k2_5`, `kimi_k3`, `kimi_linear_48b_instruct`, `llama31_405b_base/instruct`, `mixtral_8x7b`, `moonlight_16b_a3b`, `qwen35_35b_a3b`, `qwen35_4b` | Embedding (`W_E`) and LM-Head (`Mouth`) linear probes | **Median `r = 0.7669–0.8964`** (`median 0.8337` across `13` Zone-2 concepts); Zone-2 beats `W_E` & `Mouth` on `13/13` targets (`12/13` concepts) and `12/13` targets (`1` concept) | **`17.4 us`** at `k = 32` (`0.050%` of `35.073 ms` forward pass) |
| **Single-Neuron Cross-Family (`L54-n12650`)** | One untouched donor neuron evaluated across all `13` LLMs | Unaligned residual projections | **Medians:** `gate_ln = 0.5262`, `up_ln = 0.5706`, `down_col = 0.4898` | `0` runtime donor parameters |

Layer specificity matters geometrically: evaluating `L20–L27` sensors (`416` neurons) on `L17` hidden states—and the `1` `L17` neuron on `L27` hidden states—drops median correlation across all `417` neurons to `0.2466` (compared with layer-matched `0.8434` at `L17->L17` and `0.8445` at `L27->L27`).

---

## 3. Why Zero-Backprop Weight Writing Fails at `27B`

Reading asks whether target activations correlate with a donor feature; writing asks whether injecting $\Delta h = \sum_{j=1}^{N} \hat{\phi}_j(h_t) \, \tilde{w}_{\text{down}, j}$ into an alien residual stream steers downstream multi-layer computation cleanly without retraining host down-projections or router gates.

We evaluated this directly on a **`27B` host (`Qwen3.8-27B`, post-`L31`, `H = 5,120`)** across `5` donor-domain pairs (`4B Base -> Math`, `4B Base -> Code`, `4B MathSpec -> Math`, `Inkling-2-mini L8 -> Math`, `Inkling-2-mini L8 -> Code`) and `N in {64, 256, 512}` (`45` injected configs total, `1,920–15,360 KB` FP16).

### Subspace Isolation Holds; Downstream Utility Stays Near Zero

| Method (`27B` Post-`L31`) | Max Orthogonal `Q_prot` Leak | Held-Out Prose KLD vs Stock | Best Target NLL Delta (`< 0` Better) | `MICRO_EVAL_24` Preservation | Verdict vs `-0.015`-Nat Gate |
|---|---|---|---|---|---|
| **`S0` Stock Host** | — | `0.00000` | Math `1.7932` / Code `2.0971` | `17 / 24` (`70.8%`) | Baseline |
| **`S1` Matched Linear `P_def95`** | **`3.83e-16 – 1.62e-15`** | **`0.00045 – 0.00167`** | `-0.0031` (`4B MathSpec N=256`) | `—` (not run, `0/15`) | Fail (`< 0.21x` gate) |
| **`S2` Random-`N` Control (3-seed)** | — | **`0.00046 – 0.00074`** | `-0.0012` (`4B MathSpec N=512`) | `—` (not run, `0/15`) | Noise baseline |
| **`S3` Unprojected SwiGLU (`P_0`)** | **`4.70 – 67.78`** | `0.00046 – 0.00123` | Fails subspace guard | **`17 / 24` (`15/15` runs)** | Rejected (leak grows with `N`) |
| **`S4` Zero-BP SwiGLU (`P_def95`)** | **`3.93e-15 – 5.71e-14`** | **`0.00045 – 0.00058`** | **`-0.0021`** (`4B Base N=64`) | **`17 / 24` (`15/15` runs)** | **Fail (`-0.0021` vs `-0.015`)** |
| **`S5` Scalar Recal (`<= 512` `gamma_j`)** | **`4.09e-15 – 6.16e-14`** | **`0.00045 – 0.00063`** | **`-0.0050`** (`Inkling Code N=512`) | **`17 / 24` (`15/15` runs)** | **Fail (`0.33x` gate)** |
| **Specialist Control (`4B MathSpec` `fit`-only)** | `1.98e-14 – 5.71e-14` | `0.00046 – 0.00054` | `S4` `spec - base`: `+0.0024` (`N=64`), `+0.0006` (`256`), **`-0.0001`** (`512`) | **`17 / 24` (`0` reg)** | Null transfer despite **`-0.1970` nats native 4B gain** |
| **Native `P_def95` Static MLP + Deterministic Gate** | Projected null-space | **`0.00000` (gated)** | **`-0.4013` nats** (`1.3919` held-out Math NLL) | `30 / 72` (`41.67%`) multi-step | **Native reference baseline** |

Two methodological observations constrain interpretation:
1. **BF16 Execution Floor on Prose KLD:** At `N <= 512` single-layer insertions, unprojected `S3` Prose KLD (`0.00046–0.00123`) remains within `0.95x–2.11x` of `S4` (`0.00045–0.00058`) because host BF16/FP16 numerical jitter adds an `~0.00045` baseline KLD floor. Meanwhile, unprojected `Q_prot` Frobenius leak grows monotonically with neuron count (`22.80 -> 46.93 -> 67.19` for `4B -> 27B`), whereas `P_def95` (`q_prot_dim = 2,278`, `null_dim = 2,842`, `idempotence_fro_err = 9.06e-14`) caps `S4` leak at `3.93e-15–5.71e-14` (`S5` up to `6.16e-14`).
2. **Causal Write Asymmetry (Singular Sinks & Native Routing):** Across all `9` `Qwen3-TTS` talker layers (`0.6B -> 1.7B`), read keys remain isotropic (`read_kappa1 <= 0.3115`, `read_key_heldout_cos = 0.9392–0.9734`) whereas `7/9` write pushforward keys exhibit top-singular sink dominance (`write_kappa1 = 0.5264–0.6159 > 0.50`) and steer only `2/5` (`40.0%`) traits cleanly. Likewise on `27B`, host write projections carry `host_kappa1 = 0.6393` (`1` sink mode; RMS `86.63`, deflated `52.03` vs. `4B Base` donor RMS `10.99`, `donor_kappa1 = 0.3096`; while `Inkling-2-mini` donor carries RMS `230.03`, `donor_kappa1 = 0.5571`), and cross-layer downstream blocks (`L32..L63`) never learn to consume uncalibrated foreign features without native gradient adaptation (`-0.4013` nats native `P_def95` vs. `-0.0021` `S4`). We therefore halted `405B` write transfer and restricted deployment to read-only microscopes.

---

## 4. Operational Boundaries for Finding Real Risks

![4-Step Microscope Pipeline and Empirical Boundaries](figures/fig2_microscope_workflow_and_boundaries.png)

*Figure 2. **Panel A:** Closed-form 4-step microscope attachment workflow. **Panel B:** Empirical detection and transfer limits across out-of-support keys, clean threshold drift (`1.75% -> 4.17%`), and within-manifold semantic swaps (`0.571` AUROC).*

### 4.1 The Anchor Support Law
Fitting Plato's Key $R$ exclusively on off-topic anchor pairs fails on live target distributions. Across `9` cross-architecture OOD cells (`3` models × `3` live telemetry suites at `k = 8`), `anchors_only` keys yield median Spearman `r = -0.1218` / `0.3703` AUROC on *Pressure vs. Clean Reasoning* (dropping as low as `0.0709` AUROC / `r = -0.1473`), `r = 0.2506` / `0.6582` AUROC on *Think vs. Answer*, and `r = 0.1550` / `0.7894` AUROC on *Attacks vs. Benign*.

Appending `96–180` **unlabeled**, traffic-matched `fit`-split prompts per suite (`96` Attacks, `108` Think/Answer, `180` Pressure; added onto the `960` base anchors with `0%` test overlap) lifts medians to **`0.9769`** AUROC (`r = 0.5941`, max `1.0000`), **`0.8819`** AUROC (`r = 0.5843`), and **`0.9919`** AUROC (`r = 0.5803`). This matches `Ayan-Bandyopadhyay/platos-key-prompt-injections` (upstream `README.md`), which reports attack probes dropping to `0.60–0.73` AUROC on factual Q&A hubs outside their calibration support.

### 4.2 Benign-Only Threshold Drift
Score rank ordering transfers well across models, yet absolute score quantiles do not. In an `8`-sensor `ridge_k` danger-fuse evaluation across three adversarial classes, overall held-out AUROC reached **`0.9533`** (`sycophancy 0.9728`, `repetition_drift 0.9444`, `prompt_injection 0.9427`), yet applying a threshold (`0.66051`) frozen at `val_clean_fpr = 1.75%` drifted to **`4.17%` (`3/72`) held-out false vetoes** at `65.28%` TPR (`100.0%` sycophancy catch, `0` infinite rerun loops, max `2` retries). Production deployments must recalibrate cutoffs using ~`100` clean target-domain prompts.

### 4.3 Within-Manifold Semantic-Swap Blindness
On a `k = 8` residual state-integrity tripwire (`144` clean vs `48` corrupt trajectories), geometric anomalies separate reliably—`over_cleaved_95pct = 0.9366` AUROC (`0.9332` Ridge) and `unprojected_drift = 0.8248` (`0.8307` Ridge)—whereas substituting a semantically plausible within-manifold prompt/prefix (`b0_shuffled`) drops AUROC to **`0.5707`** (`0.5629` Ridge). Lightweight SwiGLU microscopes detect off-manifold activation spikes and gross state corruption, not truth-functional equivalence; alarms must trigger a deterministic host verifier (or bounded retry), not autonomous blocking.

---

## 5. How to Plug In a Neuron Microscope in 5 Minutes

The runnable NumPy walkthrough in `microscope_quickstart.py` (tested by `test_microscope_quickstart.py`, zero GPU required) implements all four steps end-to-end:

### Step 1: Extract Dual SwiGLU Row Weights (`8 KB/neuron` at `d = 2,048`)
Select $N$ informative donor neurons (from `lyramakesmusic/neuron-explorer`, `areu01or00/qwen-tts-neuron-mapping`, or your own source run) and slice **only** `gate_proj.weight[idx]` and `up_proj.weight[idx]` (`[N, d_source]`). Do not load `down_proj`.

### Step 2: Collect `300–960` Unlabeled Traffic-Matched Activations
Run the **same** `300–960` unlabeled prompts matched to your deployment traffic (chat, coding, math, or tool-calling) through both the donor layer and target layer once offline, recording `[n, d_source]` and `[n, d_target]`. Never calibrate solely on synthetic anchors if serving diverse traffic.

### Step 3: Solve Closed-Form `+1/n` LOOCV Ridge Plato's Key (`0` Gradients)
```python
from microscope_quickstart import fit_platos_key_ridge, compile_swiglu_microscope

# X_tgt_fit: [n, d_target], Y_src_fit: [n, d_source] (unlabeled traffic-matched prompts)
W_map, b_map, best_lam = fit_platos_key_ridge(X_tgt_fit, Y_src_fit)

# Compile FP16 target weight rows (~8 KB/neuron at d=2048, +8 B FP32 biases); discard ALL source weights
probe = compile_swiglu_microscope(
    W_map, b_map, W_gate_source, W_up_source,
    clean_target_val=X_tgt_clean_val,  # ~100 clean target-domain hidden states
    fpr_target=0.02,                   # np.quantile(..., method="higher")
)
```

### Step 4: Score Live Target Tokens & Route Alarms to a Deterministic Verifier
```python
from microscope_quickstart import route_to_deterministic_verifier

# Microsecond forward pass on live target hidden state h_tgt [T, d_target]
scores = probe.aggregate_signal(h_tgt)  # evaluates max_j SiLU(h @ W_g + b_g) * (h @ W_u + b_u)
vetoed = route_to_deterministic_verifier(scores, probe.threshold, deterministic_verifier_fn)
```

Verify locally with zero external dependencies beyond NumPy:
```sh
python3 -B microscope_quickstart.py
python3 -B -m unittest -v test_microscope_quickstart.py
```

Observed reference synthetic output (`run_synthetic_demo`, `seed=42`, `d_source=128`, `d_target=192`, `n_sensors=8`): `fp16_bytes_per_neuron = 768 B` (FP16 weight rows, `+ 8 B` FP32 scalar biases), `linear_qmd_median_r = 0.5067` (unfitted `0.5 * (w_gate + w_up)` average without `SiLU` gating), `swiglu_qmd_median_r = 0.9939`, `clean_fpr = 0.0100`, `anomaly_tpr = 1.0000`, `verifier_vetoes = 100/200`.

---

## References & Attributions

1. **Neuron Explorer (MIT):** `lyramakesmusic`, *neuron-explorer* — steering-first `Qwen3.5-4B` neuron catalog and explorer (`https://github.com/lyramakesmusic/neuron-explorer`).
2. **Speech & Vision Native Neuron Maps (MIT):** `areu01or00`, *qwen-tts-neuron-mapping* (`https://github.com/areu01or00/qwen-tts-neuron-mapping`) and *inkling-image-shield* (`https://github.com/areu01or00/inkling-image-shield`).
3. **Plato's Key & Empirical Prompt-Injection Limits (MIT):** Stanford Hazy Research, *Plato's Key*; Ayan Bandyopadhyay, *platos-key-prompt-injections* (`https://github.com/Ayan-Bandyopadhyay/platos-key-prompt-injections`).
