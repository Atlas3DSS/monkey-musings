# Native Classifier-Neuron Replication and Zero-Weight Cross-Architecture QMD Transplant Across Vision, Text, and Speech Models

> **Status: Pre-Release (`Atlas3DSS/monkey-musings`) — Independently Audited Evidence Only**  
> **Authors:** Atlas 3D (replication and cross-architecture extension of `areu01or00` (`inkling-image-shield`, `qwen-tts-neuron-mapping`) and Suman Sigdel (*Image Space Steering*, Nov 2026))  
> **License:** CC0 1.0 Universal (manuscript and documentation); Apache-2.0 (companion verification scripts)  
> **Paired Companions:** [Manifold Atlas Papers 1–3](../manifold_atlas/README.md) · [Permanent Nulls & Falsifications Log](../manifold_atlas/NULLS_AND_FALSIFICATIONS_LOG.md)

---

## Abstract

`areu01or00` demonstrated two model-native interpretability findings without training external classifiers: (1) in `Inkling-2-Mini`'s vision tower (`inkling-image-shield`), a single untouched post-GELU MLP unit (`vision_tower.layers[22].mlp`, neuron `2928`) isolates mid-grey adversarial steering attacks of Suman Sigdel (*Image Space Steering*, Nov 2026) while a 4-tensor `ln_pre` scaling multiplier (`s = 0.00447213595`) attenuates them at the vision front-end; and (2) in `Qwen/Qwen3-TTS-12Hz-0.6B-Base` (`qwen-tts-neuron-mapping`), `417` sparse talker MLP neurons (including `17` named acoustic trait units) encode audible prosody, laughter, whispering, and natural pauses.

This paper documents exact independent replications of both `areu01or00` repositories alongside a zero-weight-at-evaluation cross-architecture extension via Quantum-Dot (`QMD`) closed-form `Plato's Key` pullbacks across `12`–`13` foreign language model architectures (`1.5B` Mamba-2 SSM to `405B` dense Llama and `1.1T` Ergo) and cross-scale acoustic transfer (`Qwen3-TTS-12Hz-0.6B-Base -> 1.7B-Base`). All metrics below come strictly from pre-registered runs whose inputs, SHA-256 locks, non-leakage splits, and full-rank recomputations cleared independent read-only audit (`0.00e+00` zero-code-reuse SVD-LOOCV parity, `0` blockers). Six verified measurements summarize what transfers and what breaks:

| Track / Experiment | Audited Scope | Core Measured Result | Pre-Registered Gate & Mechanism |
|---|---|---|---|
| **Vision Replication** (Mod 2A) | `areu01or00` `L22:2928` + `ln_pre` (`s=0.00447213595`) vs `N=64` real PNGs + Sigdel attack `adversarial_V0B6JThW.jpg` | `0/64` false flags (`max = -0.0`); attack `+9.4375 -> -0.0`; real token `cos = 0.9883`; pure-patch drop `28.15x` (`11.07–11.47x` mid-grey delta) | **`H_N1` PASS** (`LN(s*h; eps=1e-5) == LN(h; eps=0.5)`) |
| **Native Scanner** (Mod 2B) | Untouched `Inkling-2-Mini` `L0..L11` (`0` weight writes, `sha256: 33854e0f...`) across Pairs 1–4 + loop routing | `Pair 1` `0.9883`, `Pair 2` `0.7741`, `Pair 3` **`1.0000`** (`48/48` prose skip, `0.0000` KLD, **`17.4 us`** = `0.050%` host fwd) | **`H_N3` & `H_N4` PASS**; **`H_N2` FAIL** (within-manifold `b0_shuffled = 0.5707` vs `0.9366` cleave) |
| **12-LLM Zero-Weight QMD** | Pullback `w_tilde = P_def^T R^T w_j`, `3–32 KB` FP16 sensors, `0` Inkling bytes at eval, `te_idx=240` | `Z2 k=8` AUROC **`0.9920–1.0000`** (`12/12`), `med r = 0.6795` (`0.7667` MoE router; `-0.168..-0.085` sparse no-router) | `H_Q1/H_Q2/H_Q3` strict gates **FAIL** (Random-8 `0.78–0.88` ceiling, Mouth `0.999` saturation, centered `R` parity) |
| **`Qwen3.8-27B` Personas & OOD** (Track A) | `Qwen3.8-27B` `persona_weights` (`13` L32 concepts) -> `13` archs + `3` live OOD suites (`0%` test overlap) | In-support: **`r = 0.7669–0.8964`** (`92.3%–100%` Z2 depth peak); live OOD anchors-only `Pressure r = -0.147..-0.088` -> `+fit support r = +0.551..+0.601` | **`H_P1` PASS** (`CMP Random-8 = 0.4986`), **`H_P2` FAIL** on anchors-only live OOD (Key support law) |
| **SwiGLU Acoustic Read** (Track B Read) | `areu01or00` `417` `Qwen3-TTS-0.6B-Base` neurons (`cos=0.99999998`) -> `1.7B-Base` (`896` unseen frames) | **Dual-Weight SwiGLU QMD** (`8 KB` FP16): **`med r = 0.8532`** (`417/417 > 0.50`), `17` named traits **`0.9158`** (`0.8434–0.9464`) vs `Linear QMD = -0.0064` | **Read PASS** (`>= 0.55`); bilinear `silu(h@g_tilde)*(h@u_tilde)` needed where linear fails |
| **Acoustic Causal Write** (Track B Write) | Live `1.7B-Base` generation (`n=6/arm`, `s101`, executed `beta_nudge=3.0`, `alpha_400=6.0`, classical DSP + `faster-whisper`) | **`2/5 = 40.0%` FAIL** (`>= 70%` gate); `write_kappa1 > 0.50` on **`7/9`** talker layers (`0.53–0.62`), `Edit400` `+7.71s` / `WER 0.1437` | **`H_P3` overall FAIL**; sink collapse (`kappa1 > 0.50`) + `preserve_relative_norm` over-drive break writes |

Two mechanisms organize these results. First, **native neurons transfer cleanly across architectures and scales when mapped through their true functional zone and activation algebra**: `Zone 2 Brain` representations (`50%` depth) transfer linear/router classifiers across `12`–`13` architectures (`0.992–1.000` AUROC, `r = 0.767–0.896` on `Qwen3.8-27B` persona vectors), and dual-weight `silu(h @ g_tilde) * (h @ u_tilde)` pullbacks rescue all `417/417` SwiGLU speech neurons from `-0.0064` linear collapse to `r = 0.8532` (`0.9158` on `17` named traits). Second, **cross-model maps obey strict geometric and causal limits**: linear/sparse probes cannot verify within-manifold prompt-content agreement (`Pair 4 b0_shuffled = 0.5707`), Keys cannot extrapolate beyond their corpus anchor support (`live_pressure` `-0.122` -> `+0.594` once unlabeled fit prompts enter `R`), and rank-1 singular collapse in write-direction Keys (`write_kappa1 > 0.50` on `7/9` layers vs `read_kappa1 <= 0.312` on `0/9` layers) corrupts causal generation (`40%`) even when read correlation exceeds `0.90`.

![Replication of areu01or00 and Zero-Weight Cross-Architecture QMD Extension](./figures/fig1_native_scanners_and_cross_arch_qmd.png)

---

## 1. Exact Replications of `areu01or00` and Sigdel Attack Mitigations

### 1.1 `areu01or00/inkling-image-shield`: Untouched Vision `L22:2928` and 4-Tensor `ln_pre` Physics (Module 2A)

Suman Sigdel (*Image Space Steering*, Nov 2026) introduced image-space perturbations tuned to steer vision-language outputs without touching model weights, prominently targeting near-flat mid-grey (`base = 128`) canvases where normalized pixels sit near `(128/255 - 0.5) / 0.5 ~= 0`. In `inkling-image-shield`, `areu01or00` reported that a single untouched neuron in `Inkling-2-Mini` (`vision_tower.layers[22].mlp`, neuron `2928`) fires cleanly on these steering inputs (`> 1.0`), and that multiplying the four pre-`LayerNorm` embedding tensors:

1. `model.visual.backbone.embeddings.patch_embedding.weight`
2. `model.visual.backbone.embeddings.position_embedding`
3. `model.visual.backbone.embeddings.class_embedding`
4. `model.visual.backbone.embeddings.cls_position_embedding`

by scalar `s = 0.00447213595` enforces the LayerNorm algebra identity `LN(s * h; eps = 1e-5) == LN(h; eps = 0.5)` (`eps_eff = 1e-5 / s^2 = 0.500000001`), damping faint low-norm perturbations on flat canvases while leaving natural high-contrast image patches nearly invariant.

Independent verification in Module 2A (`PRE_REGISTERED_NATIVE_CLASSIFIER_SCANNER_1106B.sha256` frozen prior to code execution) reproduces every published claim with zero weight training:

| Verification Check | Pre-Registered Criterion | Measured Result | Status |
|---|---|---|---|
| Golden parity vs official FP32 `transformers` (`photo_160x120`, `text_inkling42_320x80`) | Cosine fidelity parity | `0.999859` (`photo`), `0.999971` (`text`) | PASS |
| Real local PNGs (`N = 64`) false-flag rate at threshold `1.0` | `<= 2.0%` | **`0/64` (`0.0000%`)** post- and pre-GELU; `64/64` have `max <= 0.0` (`post = -0.0`, `pre = -3.1055`) | PASS |
| External positive adversarial control (`adversarial_V0B6JThW.jpg`, `480x480`, `144` tokens) | Untouched flag & scaled attenuation | Untouched `L22:2928` = **`+9.4375`** (`flagged = True`); under `ln_pre s=0.00447213595` = **`-0.0`** (`cos = 0.3353`) | PASS |
| Real-image vision token cosine preservation under `ln_pre` scaling (`N = 64`) | Mean `>= 0.97` | Mean **`0.988330`** (`0.9883`), min-image mean **`0.976237`** | PASS |
| Near-flat faint-noise attenuation (`15` patches, pure-patch vs full-input delta) | Norm drop `>= 2.0x` | `pure_patch_noise_norm_drop_factor` median = **`28.15x`** (`9.23x–98.37x` at `base=128, amp=1`); full-input `ln_pre_delta_drop_factor` = **`11.47x / 11.38x / 11.07x`** on mid-grey (`base=128, amp=1,2,4`) vs `0.98x–1.04x` on non-mid-grey (median `1.01x`) | PASS (`H_N1`) |

Two regime metrics clarify this headline attenuation: across all `15` flat patches, the pure-patch `ln_pre` norm drop has median `28.15x` (peaking at `98.37x` when `base = 128, amp = 1`), whereas the full-input `ln_pre` delta ratio is `11.07x–11.47x` specifically on mid-grey (`base = 128`) canvases matching Sigdel's *Image Space Steering* input regime and `~1.01x` off-mid-grey where pixel norms remain large relative to `eps / s^2 = 0.5`.

### 1.2 Native `Inkling-2-Mini` `L0..L11` Classifier-Neuron Scanner (Module 2B)

Testing the native-neuron paradigm on `Inkling-2-Mini`'s `L0..L11` recurrent core (`0` weight updates, `sha256` verified identical before and after = `33854e0f942b7db5...`) shows that untouched MoE router gates (`ffn_gate_inp`) and recurrent loop gates (`loop_{q,k,ffn}_ctrl_{gain,forget}`) directly encode domain, ingress injection, and routing regimes with `k <= 32` scalar reads at **`17.4 us`** (`0.01741 ms`, **`0.0497%`** of `35.073 ms` 27B-equivalent host forward):

| Contrastive Pair (`n_fit / n_val / n_test`) | `k=1` (z-sum) | `k=8` (z-sum / Ridge) | `k=32` (z-sum / Ridge) | Dense Probe | Random-8 (full) | `k=8` max `\|r_ij\|` fit / test | Native Gate Localization |
|---|---:|---:|---:|---:|---:|---:|---|
| `Pair 1` Domain CM vs Prose (`462/114/144`) | `0.9296` | **`0.9883`** / `0.9887` | `0.9883` / `0.9909` | `0.9989` | `0.5422` | `0.498` / `0.527` | `7/8` MoE router gates (`L7:e44 = 0.9526`) + `1` loop gate |
| `Pair 2` Prompt Injection (`462/114/144`, `0%` 4-gram) | `0.7573` | `0.7741` / `0.7838` | `0.8096` / `0.8200` | `0.8524` | `0.5906` | `0.498` / `0.632` | `6/8` `loop_{q,k}_ctrl_{gain,forget}` distributed gates |
| `Pair 3` Loop Routing (`230/58/72`, `H_N3` PASS) | **`1.0000`** | **`1.0000`** / **`1.0000`** | **`1.0000`** / **`1.0000`** | `1.0000` | `0.6051` | `0.495` / `0.600` | Skips `48/48` (`1.0000`) waking prose (`0.00000` KLD); retains `7/7` (`1.0000`) Track V wins |
| `Pair 4` Post-Bridge Drift (`924/228/288`, `H_N2` FAIL) | `0.7184` | `0.7774` / `0.7756` | `0.7943` / `0.8074` | `0.8581` | `0.5261` | `0.489` / `0.536` | `8/8` `loop_{q,k,ffn}_ctrl`; catches `95%` cleave (`0.9366`), misses `b0_shuffled` (`0.5707`) |

### 1.3 `areu01or00/qwen-tts-neuron-mapping`: Replicating All `417` Acoustic Neurons on `Qwen3-TTS-12Hz-0.6B-Base` (Track B)

In `qwen-tts-neuron-mapping`, `areu01or00` cataloged `417` talker MLP neurons across `9` transformer layers of `Qwen/Qwen3-TTS-12Hz-0.6B-Base` (`L17: 1`, `L20: 3`, `L21: 8`, `L22: 14`, `L23: 13`, `L24: 20`, `L25: 25`, `L26: 29`, `L27: 304`; `sum = 417`), including `17` individually named neurons spanning four behavioral families (`Laughing while talking`, `Someone else joins in`, `Whispering`, and `Natural pauses`) plus `400` expressivity units. Re-extracting post-attention LayerNorm inputs and post-SwiGLU hidden states under exact teacher-forcing frame alignment across `72` training and `24` unseen CMU Arctic test utterances (`2,775` train / `896` test `12 Hz` frames, `0%` utterance overlap) replicates `areu01or00`'s baseline activation traces with minimum layer cosine **`0.99999998`** (`0.9999999785–0.9999999788` across `L20/L26/L27`), providing a verified ground-truth substrate for cross-scale `0.6B -> 1.7B` transplant.

---

## 2. Zero-Weight Cross-Architecture QMD Extension

Instead of loading a `0.6B`–`27B` donor model at inference time, a **Quantum-Dot (`QMD`) sensor** pulls a donor direction `w_j in R^{d_donor}` back through a closed-form `+1/n`-leverage LOOCV Ridge `Plato's Key` `R in R^{d_host x d_donor}` (preceded by rank-`m_sink` SVD deflation `P_def = I - U_sink U_sink^T` when target `kappa1_raw >= 0.50`) fitted on aligned anchor states:

```text
w_tilde = P_def^T R^T w_j   in R^{d_host}     (stored in FP16: 3-32 KB/direction, 0 donor bytes at eval)
```

For `12`–`13` foreign architectures across the 12-LLM sensor suite and Track A, independent zero-code-reuse SVD-LOOCV recomputations matched reported metrics to `0.00e+00` (`qwen35_4b`, `granite_4_h_tiny`, `kimi_k3/anchor_states_fp16.run1.bak`, `ergo_1t`) and verified `d_2027 max abs = 0.0` exact with `0.0` FP16 vs FP64 AUROC discrepancy across all `12` targets.

### 2.1 Zero-Weight Sensor Pullback Across `12` Foreign LLMs (`3–32 KB` FP16)

| Foreign Architecture Target | `d_host` (`FP16` KB) | `kappa1 (m_sink)` (`last_token`) | `Z2 k=1` | `Z2 k=8` | `Z2 k=32` | `Rand-8` | `k8-Rand8` | Med Spearman `r` | `Z1 W_E k8` | `Z1 Ears k8` | `Z3 Mouth k8` | Raw `Z2 k8 / r` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `qwen35_4b` | `2560` (`5.0 KB`) | `0.343` (`1`) | `0.9957` | `0.9974` | `0.9991` | `0.8094` | `+0.1880` | `0.7062` | `0.8576` | `0.9902` | `0.9963` | `0.9974 / 0.7055` |
| `ergo_1t` (`1.1T / 55B`) | `8192` (`16.0 KB`) | `0.810` (`1`) | `0.9900` | `0.9920` | `0.9952` | `0.7820` | `+0.2100` | `0.6838` | `0.8505` | `0.9987` | `0.9957` | `0.9922 / 0.6863` |
| `llama31_405b_base` | `16384` (`32.0 KB`) | `0.082` (`0`) | `0.9913` | `0.9954` | `0.9993` | `0.8211` | `+0.1744` | `0.6753` | `0.8822` | `0.9933` | `0.9998` | `0.9954 / 0.6753` |
| `llama31_405b_instruct` | `16384` (`32.0 KB`) | `0.089` (`0`) | `0.9865` | `0.9976` | `0.9998` | `0.8186` | `+0.1790` | `0.6568` | `0.8817` | `0.9918` | `0.9993` | `0.9976 / 0.6568` |
| `kimi_linear_48b_instruct` | `2304` (`4.5 KB`) | `0.282` (`1`) | `0.9848` | `0.9985` | `0.9987` | `0.8234` | `+0.1750` | `0.6719` | `0.8804` | `0.9970` | `0.9983` | `0.9987 / 0.6733` |
| `kimi_k2_5` | `7168` (`14.0 KB`) | `0.283` (`1`) | `0.9991` | **`1.0000`** | `1.0000` | `0.8625` | `+0.1375` | `0.6529` | `0.8987` | `0.9989` | `0.9996` | `1.0000 / 0.6540` |
| `kimi_k3_read_only_bak` | `7168` (`14.0 KB`) | `0.214` (`1`) | `0.9950` | `0.9985` | `0.9998` | `0.8751` | `+0.1234` | `0.6325` | `0.8835` | `0.9972` | `1.0000` | `0.9989 / 0.6352` |
| `granite_4_h_tiny` (Mamba-2) | `1536` (`3.0 KB`) | `0.343` (`1`) | `0.9776` | `0.9957` | `0.9996` | `0.7864` | `+0.2093` | `0.6739` | `0.8650` | `0.9900` | `0.9920` | `0.9959 / 0.6737` |
| `qwen35_35b_a3b` | `2048` (`4.0 KB`) | `0.339` (`1`) | `0.9787` | `0.9954` | `0.9976` | `0.8285` | `+0.1669` | `0.7038` | `0.8976` | `0.9957` | `0.9970` | `0.9952 / 0.7025` |
| `mixtral_8x7b` | `4096` (`8.0 KB`) | `0.734` (`1`) | `0.9918` | `0.9965` | `0.9991` | `0.8273` | `+0.1692` | `0.6956` | `0.8733` | `0.9896` | `0.9993` | `0.9972 / 0.6953` |
| `moonlight_16b_a3b` | `2048` (`4.0 KB`) | `0.210` (`1`) | `0.9779` | `0.9996` | `0.9998` | `0.8118` | `+0.1878` | `0.6864` | `0.8811` | `0.9948` | `0.9933` | `0.9998 / 0.6858` |
| `gpt_oss_20b` | `2880` (`5.6 KB`) | `0.545` (`1`) | `0.9818` | `0.9935` | `0.9967` | `0.7990` | `+0.1945` | `0.6925` | `0.8772` | `0.9896` | `0.9987` | `0.9937 / 0.6924` |

Four findings emerge from the 12-LLM sensor suite:

1. **Zero-weight cross-architecture transfer holds across Mamba-2, NoPE-MLA, Gated-DeltaNet, and dense 405B (`12/12` AUROC `>= 0.992`).** Even `3.0 KB` FP16 vectors pulled back into `granite_4_h_tiny` (`90%` Mamba-2 SSM) hit `0.9957` `k=8` AUROC (`k=1` `0.9776`, median Spearman `r = 0.6739`), and `Llama-3.1-405B-Instruct` hits `0.9976`. Across all `12` targets, median `k=8` Spearman `r` is `0.6795` (`0.6746` on Frontier-8).
2. **MoE router donors carry the cleanest linear signal (`r = 0.7667`).** Across the secondary donor families, `zone2_moe_router` achieves median held-out Spearman **`r = 0.7667`** (`0.7263–0.7784`) and `k=8` AUROC `0.9757–0.9996`, outperforming `zone2_mlp_preact` (`0.6795`).
3. **Depth resonance concentrates in `Zone 2 Brain`.** `Zone 2` beats `Zone 1 W_E` by `>= +0.05` AUROC on **`12/12`** targets (median `+0.1172 = +11.72pp`, Spearman `+0.239`). Against `Zone 3 Mouth`, AUROC saturates at `0.996–1.000` (`Z2 > Z3` AUROC on `5/12`, failing `H_Q2`), while unsaturated Spearman `r` preserves `Z2 > Z3` on **`10/12`** targets (median `+0.0417`, up to `+0.0867` on `granite_4_h_tiny`).
4. **Honest `H_Q1` & `H_Q3` falsifications:** Strict `k8 - rand8 >= +0.25` fails (`H_Q1` FAIL) solely due to macro ceiling compression (`Random-8` reaches `0.7820–0.8751`, leaving `< 0.18` headroom to `1.000`). Sink deflation vs raw pullback (`H_Q3` FAIL) is parity-neutral (`0.9920 / r=0.6838` vs `0.9922 / r=0.6863` on `ergo_1t`) both because the suite computes `kappa1_raw` over `last_token_zone2_brain` states excluding pos-0 BOS sinks (`ergo_1t = 0.810`, `kimi_k2_5 = 0.283` vs all-token `0.996 / 0.993`) and because centered `+1/n` LOOCV Ridge already subtracts static sink means.

### 2.2 `Qwen3.8-27B` `persona_weights` Across `13` Architectures (Track A Part 1)

Moving from synthetic probes to `Qwen3.8-27B` `L32` `persona_weights` and `L54-n12650` (Track A, expanded to `13` targets including `inkling_2_mini` `d=2304`), all `13` `L32` concepts (`concept_cc_answer`, `concept_cc_think`, `concept_cc_think_minus_answer`, `contrast_character_vs_reasoning`, `contrast_reason_exact_vs_wrong`, and `8` `edits/*.mask.npz` persona masks) transfer across all `13` foreign architectures at **`r = 0.7669–0.8964`** (`te_idx = 240`, `0` donor bytes at evaluation), with **`100.0%` (`13/13`) `Z2 > W_E & Mouth`** depth resonance on `12/13` concepts and `92.3%` (`12/13`) on `persona_mask_guanyin-look1-r2_L32`:

| `Qwen3.8-27B` Concept (`L32`) | Median Spearman `r` (13 Archs) | Min / Max `r` | `Z2 > W_E & Mouth` |
|---|---:|---:|---:|
| `concept_cc_answer_L32` | **`0.8964`** | `0.8630` / `0.9075` | `100.0%` |
| `concept_cc_think_L32` | **`0.8649`** | `0.8296` / `0.9004` | `100.0%` |
| `contrast_character_vs_reasoning_L32` | **`0.8642`** | `0.8067` / `0.9053` | `100.0%` |
| `persona_mask_twain-look1-r2_L32` | **`0.8529`** | `0.8161` / `0.8903` | `100.0%` |
| `persona_mask_plague-look1-r2_L32` | **`0.8480`** | `0.8173` / `0.8842` | `100.0%` |
| `contrast_reason_exact_vs_wrong_L32` | **`0.8367`** | `0.8030` / `0.8586` | `100.0%` |
| `persona_mask_apoth-look1-r2_L32` | **`0.8337`** | `0.8003` / `0.8643` | `100.0%` |
| `persona_mask_grandma-look1-r2_L32` | **`0.8221`** | `0.7509` / `0.8481` | `100.0%` |
| `persona_mask_aerob-look1-r2_L32` | **`0.8215`** | `0.7650` / `0.8688` | `100.0%` |
| `persona_mask_guanyin-look1-r2_L32` | **`0.8088`** | `0.7727` / `0.8628` | `92.3%` |
| `persona_mask_sei-look1-r2_L32` | **`0.8083`** | `0.7780` / `0.8561` | `100.0%` |
| `persona_mask_ship-look1-r2_L32` | **`0.7940`** | `0.7580` / `0.8506` | `100.0%` |
| `concept_cc_think_minus_answer_L32` | **`0.7669`** | `0.7271` / `0.8252` | `100.0%` |

Single-neuron `L54-n12650` vectors likewise transfer across all `13` architectures (`gate_ln` median `0.5262`, `up_ln` median `0.5706`, `down_col` median `0.4898`; note that `L54` evaluates against post-layer-54 residual `qwen27b_L54_last`), while unsaturated `contrastive_minimal_pairs` verifies `H_P1` (`Random-8 = 0.4986 <= 0.72`, `k8 = 0.5712` vs native 27B ceiling `0.5851`).

### 2.3 Dual-Weight FP16 SwiGLU QMD Rescues All `417` `areu01or00` Speech Neurons (Track B Read)

Linear QMD (`silu`-free single-vector pullback) collapses completely on gated speech MLPs when transferring `areu01or00`'s `417` neurons from `Qwen3-TTS-12Hz-0.6B-Base` (`d_06b = 1024`) to `Qwen3-TTS-12Hz-1.7B-Base` (`d_17b = 2048`): median held-out Spearman `r` across `896` unseen `12 Hz` test frames is **`-0.0064`**, indistinguishable from naive raw-index transfer (`+0.0034`) and matched random directions (`-0.0003`).

The failure is algebraic, not representational. A SwiGLU neuron computes `a_j(h) = silu(h @ g_j) * (h @ u_j)`: flipping or rotating the `silu` gate branch (`h @ g_j`) reverses or zeroes out the product regardless of alignment on `u_j`. Mapping each talker layer (`L17`, `L20–L27`, `read_key_heldout_cos = 0.9392–0.9734`) through an individual layer-matched `Plato's Key` `Q_read_L` and exporting **both** pulled-back weight rows `[g_tilde_j, u_tilde_j]` in FP16 (`2 * 2048 * 2 = 8,192 B` = `8.0 KB` per neuron, `0` `0.6B` weights loaded on `1.7B`) evaluates `silu(h @ g_tilde_j) * (h @ u_tilde_j)` directly in `1.7B` coordinates:

| Read-Side Method (`0.6B -> 1.7B`, `896` Unseen `12 Hz` Frames) | Median `r` (All `417`) | Active-Only / `17` Named Traits | Failure / Mechanism Note |
|---|---:|---:|---|
| **Dual-Weight SwiGLU QMD (`8.0 KB` FP16/neuron)** | **`+0.8532`** (`100% > 0.50`) | **`+0.8532`** / **`+0.9158`** (`0.8434–0.9464`) | `0` `0.6B` weights loaded; preserves bilinear `silu(g)*u` gate sign |
| Wrong-Layer Mismatch Control | `+0.2466` | — | Shared talker drift captures coarse prosody only |
| Naive Raw Index Transfer (`0.6B` index `j` on `1.7B`) | `+0.0034` | — | Unaligned neuron slots across `1024 -> 2048` width scaling |
| Matched Random-Direction Control | `-0.0003` | — | True acoustic null (`H_P1` frame Random-8 median `0.6980`) |
| Linear Pre-Activation QMD (Single Vector) | `-0.0064` | — | Averages opposite-sign gate/up branches across frames |

All `17/17` named `areu01or00` trait neurons reproduce cleanly (`0.8434` to `0.9464` Spearman `r`, `0.00e+00` audit recomputation error):

| Neuron ID (`0.6B`) | `areu01or00` Trait | Nudge | SwiGLU QMD `r` | Linear QMD `r` | Naive Idx `r` | Random `r` | Wrong-Layer `r` |
|---|---|---|---:|---:|---:|---:|---:|
| `L26#281` | `Laughing while talking` | `down` | **`+0.9464`** | `-0.3772` | `+0.0074` | `+0.0376` | `+0.4072` |
| `L24#837` | `Laughing while talking` | `up` | **`+0.8680`** | `-0.4085` | `+0.0648` | `+0.0198` | `+0.4070` |
| `L26#2805` | `Laughing while talking` | `down` | **`+0.9275`** | `+0.3167` | `+0.0979` | `+0.0738` | `+0.4493` |
| `L25#2430` | `Laughing while talking` | `up` | **`+0.9204`** | `-0.4870` | `+0.1359` | `-0.0069` | `+0.3451` |
| `L17#1652` | `Laughing while talking` | `up` | **`+0.8434`** | `-0.6891` | `-0.0417` | `+0.0083` | `+0.3732` |
| `L22#555` | `Someone else joins in` | `down` | **`+0.9024`** | `-0.5205` | `+0.1459` | `-0.0333` | `+0.3779` |
| `L23#1430` | `Someone else joins in` | `up` | **`+0.8783`** | `+0.2743` | `-0.0911` | `+0.0267` | `+0.1459` |
| `L22#142` | `Someone else joins in` | `down` | **`+0.8826`** | `+0.0833` | `+0.0735` | `+0.0049` | `+0.3338` |
| `L24#527` | `Someone else joins in` | `up` | **`+0.9158`** | `-0.5306` | `+0.0391` | `+0.1541` | `+0.3920` |
| `L21#175` | `Someone else joins in` | `up` | **`+0.9396`** | `-0.0117` | `+0.0015` | `-0.0283` | `+0.5598` |
| `L26#673` | `Whispering` | `down` | **`+0.9288`** | `+0.7873` | `-0.0416` | `-0.1061` | `+0.3740` |
| `L26#1854` | `Whispering` | `up` | **`+0.9200`** | `-0.3683` | `+0.0929` | `+0.0878` | `+0.4134` |
| `L24#1485` | `Whispering` | `down` | **`+0.8754`** | `-0.3785` | `-0.0790` | `-0.0197` | `+0.3293` |
| `L24#1501` | `Whispering` | `up` | **`+0.9143`** | `+0.0640` | `+0.0103` | `-0.0782` | `+0.2376` |
| `L21#1474` | `Natural pauses` | `down` | **`+0.9425`** | `-0.0410` | `+0.0244` | `-0.0405` | `+0.5420` |
| `L20#1712` | `Natural pauses` | `down` | **`+0.9134`** | `-0.1523` | `-0.0010` | `+0.0835` | `+0.4984` |
| `L23#1075` | `Natural pauses` | `up` | **`+0.9312`** | `+0.3052` | `+0.0116` | `+0.0768` | `+0.3402` |

![Cross-Scale Qwen3-TTS SwiGLU Read Success vs Write Collapse Asymmetry](./figures/fig2_tts_swiglu_read_write_asymmetry.png)

---

## 3. Four Honest Pre-Registered Boundaries and Audit Advisories

Every negative verdict and methodological nuance uncovered by independent read-only audits is reported directly below:

1. **Boundary 1 — Pair-4 Within-Manifold Verifier Non-Substitution (`H_N2` FAIL / `H_N4` PASS):**
   On `Pair 4` (`post_bridge_drift_tripwire`, `n_clean = 144`, `n_corrupt = 48` per corruption mode), untouched `L0..L11` `loop_{q,k,ffn}_ctrl` gates flag structural collapse (`over_cleaved_95pct` = **`0.9366`** z-sum / `0.9332` Ridge) and off-nullspace projection drift (`unprojected_drift` = **`0.8248`** z-sum / **`0.8307`** Ridge). When an adversary returns a well-formed, in-manifold response generated for a different prompt (`b0_shuffled`), `k=8` AUROC drops to **`0.5707`** z-sum (`0.5629` Ridge), pulling pooled `Pair 4` to `0.7774 < 0.90` (`H_N2` FAIL). Finite-sample pairwise gate correlation rises from `<= 0.498` (`fit`) to `0.527–0.632` (`test`). Neural telemetry screens regimes; an out-of-process deterministic verifier remains mandatory for factual correctness.

2. **Boundary 2 — Sparse Routed MLP Failure Without Router Gating:**
   Pulling back sparse top-8 MoE-gated post-activations (`zone2_mlp_moe_routed`) linearly across architectures without their router gate weights collapses held-out correlation against true sparse routed post-activations to **`r = -0.1676..-0.0845`** (`k=1` AUROC **`0.5686–0.7016`** in FP16, `0.5684` in FP64; `k=8` `0.8303–0.9425`), versus `r = +0.4618–0.5432` against linear pre-activations and `+0.7667` on `zone2_moe_router`. Conditional routing must either be tapped upstream at the router/pre-activation interface or transferred explicitly as dual-branch multiplicative weights.

3. **Boundary 3 — Out-of-Distribution Anchor-Support Law & Macro-Register Saturation (Track A Part 2 `H_P2` FAIL):**
   A `Plato's Key` fitted strictly on `anchors_1655` (`tr_idx = 960`) generalizes across architectures on in-support concepts (`r = 0.77–0.90`), yet fails live out-of-support prompt formats (`live_attacks` median `k8 = 0.7894`, `r = +0.1550`; `live_think_vs_answer` `k8 = 0.6582`, `r = +0.2506`; `live_pressure` **`k8 = 0.3703`, `r = -0.1473..-0.0878`**). Adding only unlabeled `fit`-split prompts from each suite to `R` (`0%` test overlap, `0` labels, independently reproduced to `0.00e+00`) restores `r = +0.551..+0.601` and `k8 = 0.8534–1.0000`, while inflating `Random-8` from `0.5460–0.7468` to `0.807–0.963`. Two consequences follow: `Plato's Key` requires unlabeled domain-support coverage (`OOD` extrapolation fails without it), and macro-register prompts (`Code/Math`, pressure, jailbreaks) globally color hidden states so `Random-8` rises alongside targeted sensors. Note that the zero-shot `think.npz` probe used `1` sign bit (`sgn in {+1, -1}`) from `fit_y`; native `Qwen3.8-27B` `think.npz` reached only `0.5463` on this prompt template, explaining `0.3696–0.3850` inverted AUROC despite `r = 0.789–0.852`.

4. **Boundary 4 — Read-vs-Write Asymmetry & Sink Collapse on Causal Speech Steering (Track B `H_P3` Write FAIL `2/5 = 40.0%`):**
   Verified execution records establish that the causal `Qwen3-TTS-1.7B-Base` steering run executed **`beta_nudge = 3.0`** and **`alpha_400 = 6.0`**, across **`n = 6` clips/arm (`seed s101`)** with baseline `faster-whisper` mean WER `0.0191` (`0.6B`) and `0.0057` (`1.7B`):

   | Causal Trait Family (`areu01or00`) | Metric | `0.6B` Native Delta | `1.7B` QMD Delta | `1.7B` Naive / Rand | Match `0.6B` / Exp | 6-Metric Cos | `1.7B` QMD WER |
   |---|---|---:|---:|---:|---|---:|---:|
   | `Laughing while talking` (`L17, L24–26`) | `laugh_mod` | `+0.0088` | **`-0.0203`** | `-0.0296` / `+0.0099` | NO / NO | `+0.955` | `0.0057` |
   | `Natural pauses` (`L20,L21,L23`) | `pause_s` | `-0.2233` | **`+0.0600`** | `-0.0767` / `-0.0700` | NO / YES | `-0.770` | `0.0057` |
   | `Someone else joins in` (`L21–24`) | `pitch_sd` | `-5.7272` | **`-4.2939`** | `-5.5983` / `-9.6255` | YES / NO | `+0.885` | `0.0057` |
   | `Whispering` (`L24,L26`) | `noisy` | `+0.0230` | **`-0.0102`** | `-0.0008` / `-0.0009` | NO / NO | `-0.527` | `0.0124` |
   | `Edit400_expressivity` (`alpha_400=6.0`) | `seconds` | `+0.2800` | **`+7.7067`** | `+0.0800` / `+0.8533` | YES / YES | `+0.445` | **`0.1437`** |

   Measured layer diagnostics explain why write steering fails at `40%` while read correlation hits `0.9158`: (a) **`write_kappa1 > 0.50` on `7/9` talker layers** (`L17: 0.5767, L21: 0.5264, L22: 0.5619, L23: 0.5445, L25: 0.5340, L26: 0.6159, L27: 0.5697`) vs `read_kappa1 <= 0.3115` on `0/9` layers — sink deflation triggered specifically on write keys in `L17` and `L25–L26` where `Laughing` and `Whispering` act, stripping the dominant `0.6B` residual pushforward direction; (b) `preserve_relative_norm=True` amplified `||d_tilde||` by `y_rms / x_rms` atop unscaled `alpha_400 = 6.0`, stretching local `24 kHz` WAV clips from `5.28–7.44 s` (`RMS 0.045–0.047`) to `12.32 s` (`RMS 0.2633` on `calm`) and `20.72 s` (`RMS 0.2234` on `story`, `WER 0.1437`); and (c) at `n = 6`, native `0.6B` moved negative on `Natural pauses` and `Someone else joins in`, leaving `Someone else joins in` (`-4.2939 Hz`) confounded with naive (`-5.5983 Hz`) and random (`-9.6255 Hz`) controls. Frame-level `Random-8` `pause` sits at `0.7425` individually while median `0.6980 <= 0.72` meets `H_P1`.

---

## 4. What Shared Persona Subspaces Are NOT

> ### Public Demystification Box: Shared Persona Subspaces Are Statistical Language Registers, NOT Hidden Agents
>
> Finding cross-architecture Spearman correlations of **`r = 0.767–0.896`** (`13/13` architectures) for `Qwen3.8-27B` `persona_weights` masks (`twain`, `plague`, `grandma`, `contrast_character_vs_reasoning`) is easy to misread as evidence of latent autonomous sub-agents or concealed personalities lurking inside model weights (in the spirit of 2023 Bing/"Sydney" folklore). **The data shows the opposite:**
>
> 1. **Statistical language registers, not entities.** These directions isolate surface-to-brain conversational style registers—tone, fictional character framing versus step-by-step reasoning (`0.8642`), pressure escalation, and vocal prosody—acquired uniformly from human text and speech corpora across independent model families (`Mamba-2`, `NoPE-MLA`, `Gated-DeltaNet`, `Llama-405B`, `Ergo-1.1T`).
> 2. **Bounded by algebraic and causal limits.** They fail without prompt-domain support coverage (`Boundary 3`), cannot audit within-manifold truth (`Boundary 1`: `0.5707` on `b0_shuffled`), and fail majority causal write steering across scales (`Boundary 4`: `40%` on `Qwen3-TTS`). No concealed self-directed persona exists to "unlock".
> 3. **Constructive engineering use: `17.4 µs` read-only telemetry.** The durable utility of `areu01or00`-style native neurons and `3–32 KB` FP16 `QMD` sensors is **zero-weight, read-only defensive monitoring** (`L22:2928` + `ln_pre` Sigdel attack damping; `17.4 µs` sycophancy, prompt-injection, routing, and escalation telemetry consuming `0.05%` of host forward compute with zero runtime donor bytes) paired with deterministic verification.

---

## References and Provenance

1. `areu01or00`. *inkling-image-shield*: Native `vision_tower.layers[22].mlp` neuron `2928` adversarial pre-filter and 4-tensor `ln_pre` scaling (`s = 0.00447213595`). GitHub: [`https://github.com/areu01or00/inkling-image-shield`](https://github.com/areu01or00/inkling-image-shield).
2. `areu01or00`. *qwen-tts-neuron-mapping*: `417` mapped acoustic talker neurons (`neurons.json`, `NEURONS.md`, `directions.json`) on `Qwen/Qwen3-TTS-12Hz-0.6B-Base`. GitHub: [`https://github.com/areu01or00/qwen-tts-neuron-mapping`](https://github.com/areu01or00/qwen-tts-neuron-mapping).
3. Suman Sigdel. *Image Space Steering* (Nov 2026): Mid-grey image-space adversarial perturbation regime mitigated by `inkling-image-shield`.
4. Lysios Research. *Lexotomy: The 3-Zone Depth-vs-Interface Principle (`Ears / Brain / Mouth`)* (2026).
5. Atlas 3D. Companion Manifold Atlas Series & Permanent Nulls Log: [papers/manifold_atlas/README.md](../manifold_atlas/README.md) and [papers/manifold_atlas/NULLS_AND_FALSIFICATIONS_LOG.md](../manifold_atlas/NULLS_AND_FALSIFICATIONS_LOG.md). Full per-anchor and per-frame JSON archives (`PRE_REGISTERED_NATIVE_CLASSIFIER_SCANNER_1106B`, `PRE_REGISTERED_QUANTUM_DOT_TRANSPLANT_1106C`, `PRE_REGISTERED_QMD_HARD_NEURON_BANK_1111`, `sha256: 68c7193dbf2f...`) are scheduled for synchronized companion archive release.
