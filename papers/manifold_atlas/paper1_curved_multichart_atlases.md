# Towards a Unified Representation Manifold — Paper 1: Curved Multi-Chart Atlases Across Diverse Transformer Architectures

> **Status: Pre-Release — Open Request for Independent Validation and Due Diligence**  
> **Repository:** [`https://github.com/Atlas3DSS/monkey-musings`](https://github.com/Atlas3DSS/monkey-musings)  
> **Author:** Atlas 3D  
> **License:** CC0 1.0 Universal (papers, manuscripts, and documentation); Apache-2.0 (code, scripts, and verification harnesses)  
>
> All reported figures, equations, and SHA-256 verification manifests are staged in this pre-release repository for independent replication, third-party audit, and falsification (`pre_registered_predictions_ergo_1t.json`, `NULLS_AND_FALSIFICATIONS_LOG.md`, `figures/`, and `SHA256SUMS.txt` ship in this release folder; full companion activation archives, bridge cartridges, and benchmark scripts are scheduled for synchronized release). Audited out-of-distribution blind evaluations on `Amazon-FMR/Ergo` (`1.1T` logical / `55B` active; `21/29` strict PASS, `8/29` FALSIFIED; `0/7` raw Paper-1 -> `7/7` post-hoc `I - U_sink U_sink^T` recovery), `Moonshot AI` `Kimi-Linear-48B-A3B` Base/Instruct (`14/14` cross-family CKAs, `15/15` `platos_key_v1` cartridges, `P4 mouth > brain` displacement honestly `FALSIFIED`), `Kimi-K2.5` (`E = 384`, `14/14` CKAs, `15/15` cartridges), `Kimi-K3` (`93L`, `E = 896`, MXFP4, Attention Residuals, `14/14` CKAs, `15/15` cartridges, `5/8` Multi-Chart wins), `Ergo 1.1T` reverse multimodal sink deflation + diagnostic failure contact sheets, and the unmerged dual-mode block-diffusion cartridge (`summerAIO/Diffusion-Inkling-2-mini`) full-sequence DiT resolution are reported verbatim below.

**Series:** Towards a Unified Representation Manifold (Paper 1 of 3)  
**Date:** 2026-12-02  
**Referenced Companion Artifact Manifests (SHA-256 Verified):**
- Pairwise Core Study (`stage1_results.json`, `stage2a_part1_results.json`, `stage2a_part1_anchor_grams.npz`, `anchors_1655.json`)
- Canonical Hub Archive (`canonical_hub_anchor_states_1655.npz`, `sha256: 8f0ed79f4c412a6fcde23dc84d07c052ddfcd8b339825bf5b6e983c1ea766903`)
- 10-Family Open-MoE Census (`census_summary_10family.json`, `sha256: c1bede758672dc704c3dddc40cad35ce6aa0ff1a097323d3cb4fc78387d143a5`, plus `88` `platos_key_v1` cartridges)
- Pure-Dense 405B Control (`llama405b_1791_results.json`, `sha256: a561515af0f7cd58c2139ed12506f7545c40e61ceea649e25ae4a8b15c62bd31`, plus `11` `platos_key_v1` cartridges)
- Blind Kimi Suite Stages 1–3 (`PRE_REGISTERED_PREDICTIONS_KIMI_1105.json`, `sha256: 33ea1472d2bb83b9ea2134998574ef07dcb8886f4b6cde9867e95be9e32d2993`; `kimi_linear_48b_instruct_cpu_completion_and_verdict.json`, `kimi_linear_48b_base_vs_instruct_diff.json`, `kimi_k2_5_cpu_completion_and_verdict.json`, `kimi_k3_cpu_completion_and_verdict.json`, `results_kimi_k3.json`; `45` `platos_key_v1` cartridges)
- Multimodal Reverse Sink Deflation & Dual-Mode Block-Diffusion Bridge (`gpu_phase_report.json`, `case2_report_1101.json`, `PRE_REGISTERED_DIFFUSION_BRIDGE_1107.json` `sha256: 87b010b4b20a9974c2556f19b60f086a8698c7ef379ec27b75568aacc219aaa0`, `stage_a_report_1107.json`)

**Paired Companions:**
- Paper 2 — *Orthogonal MoE Cleaving via Orthogonal Domain Residuals* (`./paper2_orthogonal_moe_cleaving.md`)
- Paper 3 — *Woodbury Null-Space Grafting, Sink Deflation, and Steering Boundaries* (`./paper3_null_space_grafting.md`)
- Permanent Nulls & Falsifications Log (`./NULLS_AND_FALSIFICATIONS_LOG.md`)

---

## Abstract

We test whether independently trained language models across contrasting architectures—dense Gated-DeltaNet + Attention hybrids, a looped 128-expert NoPE Mixture-of-Experts (MoE) model, Mamba-2 SSM-MoE hybrids, Muon-trained MLA MoEs, explicit attention-sink MoEs, coarse and fine-grained standard MoEs, and a pure-dense 405B-parameter `Llama-3.1-405B-FP8` Base/Instruct pair—converge onto a shared geometric manifold across `1,200` zero-leakage semantic anchors (`960` train / `240` held-out test) spanning `prose`, `math`, `code`, `dense_ocr_strings`, and `contrastive_minimal_pairs`. Following the 3-Zone Depth-vs-Interface Principle (`Ears / Brain / Mouth`) established in *Lexotomy* (Lysios Research, 2026), we extract representations at $W_E$, `Ears` (~4%–19% depth), `Brain` (~50% depth), and `Mouth` (~88%–100% final pre-$W_U$ state).

Five audited empirical findings establish both what transfers and where local linear or multi-chart maps break:

1. **Cross-architecture Platonic convergence holds across all 12 tested architectures (`10/10` open MoEs + `Llama-3.1-405B-FP8`).** Against `Qwen3.5-4B`, held-out `last_token` Zone-2 (`Brain`) Anchor-Gram Linear CKA spans **`0.8148–0.9190`** across all `10/10` open MoE families (**`0.8500–0.9190`** across all `9/9` external MoEs, including 90% Mamba-2 SSM hybrid `granite-4.0-h-tiny = 0.8759`, Gated-DeltaNet `Qwen3.5-35B-A3B = 0.9094`, Muon+MLA `Moonlight-16B-A3B = 0.9190`, and `gpt-oss-20b = 0.8500`), yielding `81.2%–90.0%` (`Qwen -> MoE`) and `78.3%–89.2%` (`MoE -> Qwen`) 1-of-240 top-1 retrieval via single-matrix `platos_key_v1` Ridge bridges (`88/88` cartridges exported). At 405B pure-dense scale (`Llama-3.1-405B-FP8` Raw Base, $L=126$, $d=16{,}384$), Zone-2 non-BOS mean-pool Linear CKA reaches **`0.8711`** (`debiased CKA = 0.8791`) vs. `Inkling-2-Mini`, **`0.8052`** (`debiased CKA = 0.8233`) vs. `Qwen3.5-4B`, and **`0.6027`** (`debiased CKA = 0.6293`, held-out) vs. `Clipstral-1024d` (`last_token` held-out `0.8495`, `0.8188`, `0.5923`), with `11/11` `platos_key_v1` bridges sealed (`81.7%–82.5%` `405B -> Qwen3.5-4B` top-1).
2. **Opposite-architecture curved correspondence retains `94.5%–96.9%` of local tangent rank (`Qwen3.5-4B` vs. `Inkling-2-Mini`).** Held-out causal CKA rises from `0.7013` ($W_E$) to `0.7872` (`Ears`), peaks at `0.8148` (`Brain`, intrinsic effective rank `207.1 / 213.2`), and contracts to `0.7499` at `Mouth` (`193.6 / 194.7`). Pullback metric condition numbers remain bounded (`8.4–14.2` post-$W_E$), while Augmented Forman-Ricci curvature shifts negative at `Brain` ($\Delta = -1.89$) and `Mouth` ($\Delta = -1.80$), matching tree-like branching in sparse routed experts.
3. **Multi-Chart superiority over audited `+1/n` LOOCV Global Ridge is scope-bound (`6/10` families), not a general rule.** After fixing an intercept-leverage omission (`+1/n`) at $d > n$ in global ridge LOOCV, Soft-Voronoi Multi-Chart Ridge ($K \in \{8, 16, 32\}$) beats audited `K=1` Global Ridge in **`7/8`** cells on `Qwen3.5-4B -> Inkling-2-Mini` (`7/7` post-$W_E$ cells, `+0.0025` to `+0.0567 R^2`; losing flat static `mean_pool zone1_we` by `-0.0048`). Scaled across the 10-family MoE census, only **`6/10`** families reach `>= 6/8` Multi-Chart wins (`61/80 = 76.25%` cells overall; `8/10 >= 5/8`), falsifying the pre-registered `>= 8/10` multi-chart dominance criterion. On `last_token zone2_brain`, exact `+1/n` Global Ridge beats CV-MC on `6/10` MoE models (`-0.0039` to `-0.0158 R^2`), while Multi-Chart wins consistently in `zone1_ears`, `zone3_mouth`, and `mean_pool`.
4. **Full-dim `d = 16,384` `Llama-3.1-405B` Base→Instruct diff localizes RLHF divergence in `Zone-3 Mouth`.** Lossless full-rank SVD ($r = 530/530$ at $W_E$, $r = 959/959$ at `Ears/Brain/Mouth`, zero rank-256 truncation) shows post-training leaves $W_E$ (`CKA = 0.9998`, `disp = 0.0531`), `Ears` (`CKA = 0.9746`, `disp = 0.2784`), and `Brain` (`CKA = 0.9677`, `erank 995.10 -> 1001.78`, `disp = 0.3832`) intact without rank collapse, concentrating nonlinear reorganization in `Zone-3 Mouth` (`CKA = 0.8197`, `erank 1031.69 -> 1048.95`, `disp = 0.4831`, `GlobR^2 = 0.26515`, `MC16 R^2 = 0.2654`).
5. **Two domain-isolated falsifications constrain cross-model bridges.** (a) On 24 unseen single-lexeme minimal pairs (`benign/malignant`, `acquitted/convicted`), unsupervised soft-Voronoi charts smooth across polarity flips and cap at `0.500–0.542` 2-way both-correct accuracy (`last_token`), trailing Global Ridge and Whitened Procrustes (`0.583` Brain `last_token`; `0.750` Procrustes `Ears mean_pool`). (b) Fine-grained `dense_ocr_strings` `mean_pool` top-1 retrieval falls from `1.000` ($W_E$) and `0.896` (`Ears`) to `0.458` (`Brain`) and `0.396` (`Mouth`) even at `R^2 = 0.888–0.945`, showing exact lexical recovery requires early `Ears` taps.
6. **Second blind frontier family (`Kimi-Linear-48B-A3B`, `Kimi-K2.5`, & `Kimi-K3`), reverse multimodal sink deflation, and full-sequence DiT resolution.** Blind evaluation across all three `Moonshot AI` scales—`Kimi-Linear-48B-A3B` (`KDA + MoE`, `E = 256`), `Kimi-K2.5` (`MuonClip + MLA`, `E = 384`, `554.3 GiB` INT4-g32), and `Kimi-K3` (`93L`, `E = 896`, MXFP4, Attention Residuals)—confirms cross-family Zone-2 CKA across all `15` audited architectures (`0.9021 / 0.8084 / 0.8288` raw `last_token` and `0.9338 / 0.8469 / 0.9026` `mean_no_pos0` vs `Qwen3.5-4B`; `45/45` `platos_key_v1` cartridges, with `Kimi-K3`'s `L46` true rank-1/rank-2 `U_sink` deflation dropping CKA to `0.8203 / 0.6936` because `L46` lacks a dominant rank-1 sink), while `Kimi-Linear-48B` Base→Instruct honestly falsifies `P4 mouth_displacement > brain_displacement` (`0.3949` vs `0.4074` raw; `0.2720` vs `0.2753` `no_pos0`). On `Ergo 1.1T`, deflating its rank-1 `U_sink` direction lifts reverse multimodal top-1 retrieval across vision (`MiniMax-H3 L50 -> Ergo L31`: `61.7% -> 80.4%`, CKA `0.5595 -> 0.8138`; `SigLIP2 -> Ergo L31`: `10.8% -> 16.3%`, CKA `0.3660 -> 0.5555`) and audio (`Gemma-4-E2B -> Ergo L31`: `28.3% -> 40.4%`, CKA `0.4732 -> 0.6917`). Finally, replacing a diagnostic 2-token DiT summary bottleneck (`SigLIP2 text_img 0.0731` teacher / `0.0616` bridged) with full-sequence `h_0..h_{T-1}` linear projection from physically `50%`-cleaved `Inkling-2-Mini L0..L11` (`ACTIVE=None`, causal mode) lifts `MiniMax-H3` DiT `SigLIP2 text_img` to **`0.1151`** (`0.1313` ex-`id=202`), whereas permanently merging bidirectional block-diffusion (`ACTIVE=0`, `summerAIO/Diffusion-Inkling-2-mini`) rotates Zone-2 CKA by `-0.1695` (`0.8305`, `H_D1 FAIL`) and lowers DiT transfer to `0.0962`.

---

## 1. Motivation and Upstream Grounding

Cross-architecture representation alignment tests whether independently trained models converge to compatible latent geometries despite disjoint parameter shapes, tokenizers, sequence mixers, and optimization recipes. Moschella et al. (2023) demonstrated zero-shot communication via relative anchor coordinates; Huh et al. (2024) formalized convergence toward shared statistical structure as the Platonic Representation Hypothesis; Kornblith et al. (2019) introduced rotation- and isotropic-scale-invariant Linear CKA and Debiased CKA.

In *Lexotomy* (Lysios Research, 2026), the **3-Zone Depth-vs-Interface Principle** (`Ears / Brain / Mouth`) showed across 12 open LLMs that $W_E$ and early `Ears` layers act as discrete lexical attractors, middle `Brain` layers (~50% depth) sustain peak semantic separability, and `Mouth` (`pre-W_U`) compresses circuits toward next-token logits. *Lexotomy* also identified that `Inkling-2-Mini` embeds tokens on a hypersphere of exact radius $\|e\|_2 = 48.0 = \sqrt{2304}$. Measuring only dense transformer pairs cannot isolate whether these patterns hold across SSM/linear-attention mixers, sparse MoE routing, looped recurrence, non-AdamW optimizers (`Muon`), `405B` dense scale, or RLHF post-training.

In complementary concurrent pretraining work, Poli & Thomas (2026) (*Geometric imprinting in pretraining*, Radical Numerics, Nov 26, 2026) demonstrate pretraining compute speedups (`1.5×` held-out bits-per-byte multiplier up to `1.6B` parameters, up to `2×` on code) by initializing weights spectrally and anchoring hidden states periodically toward a blueprint manifold fitted from a compact corpus slice. Whereas geometric imprinting acts proactively during optimization to steer a new model into a compatible manifold, our measurements characterize post-hoc representation geometry, cross-family Ridge maps, and rank-1 activation-sink obstructions across independently pretrained checkpoints from `0.6B` to `1.1T`.

![Cross-Architecture Representation Manifold & Ergo 1.1T Sink-Deflated Convergence](./figures/fig1_cross_arch_manifold_map.png)

---

## 2. Core Opposite-Architecture Pair, Zone Schedule, and Benchmark

### 2.1 Primary Pairwise Contrast (`Qwen3.5-4B` vs. `Inkling-2-Mini-BF16`)

| Property | Donor: `Qwen3.5-4B` | Target: `Inkling-2-Mini-BF16` |
|---|---|---|
| Architecture family | Dense hybrid Gated-DeltaNet + Full Attention | Looped MoE (`128` experts, top-`8`) + shortconv + AttnRes |
| Positional encoding | RoPE | NoPE (`rope_dims = 0`) + relative bias |
| Depth / visits | `32` layers (`32` forward visits) | `24` physical layers, `48` recurrent visits |
| Hidden dimension | $d_s = 2560$ | $d_t = 2304$ |
| Precision | FP32 | FP32 activations / BF16 weights |
| Measured raw $\|e\|_2$ (mean $\pm$ std) | `0.6955 ± 0.0389` | **`47.9985 ± 0.0006`** ($\sqrt{2304} = 48.0$) |
| Extraction parity self-test | Loop vs lib `0.0`; batch vs single `<= 4.77e-5` | Batched vs unmodified `<= 4.58e-5`; KLD `1.66e-12`; top-1 `1.0` |

`Inkling-2-Mini`'s `48.00` hyperspherical embedding norm is `69×` larger than `Qwen3.5-4B`'s (`0.70`), motivating mean-centering and spectral whitening before regression.

### 2.2 Depth-Matched 3-Zone Taps

| Zone | `Qwen3.5-4B` Tap | `Inkling-2-Mini-BF16` Tap | Relative Depth |
|---|---|---|---|
| `zone1_we` | `embed_tokens` | `rms(embd, embd_norm)` | `0%` |
| `zone1_ears` | Post-L1 (`linear_attention`) | AttnRes mix entering L2 after L0–L1 (`v = 2`) | `4.2%–6.25%` |
| `zone2_brain` | Post-L15 (`full_attention`) | AttnRes mix entering L12 after full-attn `v = 23` L11p1 (`v = 24`) | `50.0%` |
| `zone3_mouth` | Final `tm.norm` post-L31 pre-$W_U$ | `rms(mix(blocks, h, out_q), out_norm)` pre-$W_U$ (`v = 48`) | `100.0%` |

Sequence aggregation uses two operators: `last_token` (autoregressive state at the final prompt token) and `mean_pool` (sequence-wide mean hidden state; plus `mean_no_pos0` in 405B cross-architecture comparisons to exclude Position-0 BOS sinks).

### 2.3 Zero-Leakage 1,200-Anchor Benchmark (`anchors_1655.json`)

`anchors_1655.json` (`sha256: 5bc34c8058a8b9beec08614a9de16d9688e2123d7f2077ccb6e857082be4bce3`) fixes `1,200` prompts split `80/20` (`960` train / `240` held-out test, exact `192 / 48` per domain, token lengths verified within `[14, 112]` across tokenizers with `1,200/1,200` exact UTF-8 round-trips):

1. **`prose`** (`192/48`): disjoint Wikipedia train/val passages.
2. **`math`** (`192/48`): disjoint OpenR1-Math-220k train/val derivations.
3. **`code`** (`192/48`): file-level `80/20` split over deduplicated KernelBench Python files and scripts.
4. **`dense_ocr_strings`** (`192/48`): 12 structured OCR document classes (invoices, receipts, labs, waybills, VINs, boarding passes, hex dumps, SDS batches, wire ledgers, ISBN tables, GPS telemetry, utility meters) with disjoint entity/serial pools.
5. **`contrastive_minimal_pairs`** (`192/48` = `96` train / `24` test pairs): pair-grouped single-lexeme contrasts across medical, legal/financial, systems, TTS homograph/phoneme, role-swap, unit, quantifier, polarity, temporal, and spatial swaps.

Leakage verification confirmed `0/240` exact or normalized text overlap, `0/240` source identifier overlap, `0/24` split contrastive pairs, and `0` serial collisions (with 10 test items sharing generic 50-char Python/Math boilerplate and two overlapping expiration-year integers `2026`/`2027` in disjoint SDS serials).

---

## 3. Alignment Operators, Intrinsic Diagnostics, and the `+1/n` LOOCV Fix

### 3.1 Estimators

All means $(\mu_x, \mu_y)$, SVD factors, Voronoi centroids, and regularization hyperparameters are fitted strictly on the `960`-anchor training split:

1. **Audited `K=1` Global Linear Ridge (Exact `+1/n` SVD LOOCV)**: For centered train states $X_c = U \operatorname{diag}(s) V^T$ and $Y_c = Y - \hat{\mu}_y$, exact hat matrix $H(\lambda) = \frac{1}{n}\mathbf{1}\mathbf{1}^T + U \operatorname{diag}\!\big(\frac{s_j^2}{s_j^2 + \lambda}\big) U^T$ gives exact intercept-inclusive leverage:
   $$h_{ii}(\lambda) = \frac{1}{n} + \sum_{j=1}^{r} U_{ij}^2 \frac{s_j^2}{s_j^2 + \lambda}.$$
   $\lambda = \text{rel} \cdot \overline{s^2}$ minimizes exact closed-form LOOCV MSE $\frac{1}{n d_y}\sum_i \|(Y_{c,i} - \hat{Y}_{c,i}) / (1 - h_{ii}(\lambda))\|_2^2$ over $\text{rel} \in \{10^{-4}, \dots, 10^4\}$.
2. **Whitened Orthogonal Procrustes** (Schönemann, 1966; 5-fold train CV over rank $r \in \{64, 128, 256, 512\}$ and $\epsilon_{\text{rel}} \in \{0.005, 0.02, 0.05, 0.2, 1.0\}$): orthogonality $\|Q^T Q - I\|_F \le 1.15 \times 10^{-13}$.
3. **Soft-Voronoi Multi-Chart Ridge Atlas** ($K \in \{8, 16, 32\}$, 4-fold train CV over sharpness $\beta \in \{4, 8, 14\}$ and relative ridge $\lambda_{\text{rel}} \in \{0.01, 0.1, 1.0\}$): cosine k-means++ landmarks $\{c_k\}_{k=1}^K$ with partition-of-unity softmax weights $w_k(x) = \exp(\beta \hat{x}^T c_k) / \sum_j \exp(\beta \hat{x}^T c_j)$ and locally weighted affine maps $F(x) = \sum_{k=1}^K w_k(x)(\bar{y}_k + (x - \bar{x}_k) A_k)$.

### 3.2 Intrinsic Geometric Diagnostics (`Exp 2`)

In the pairwise intrinsic-geometry experiment (`Exp 2`), held-out anchors are evaluated via basis-invariant **Anchor-Gram Linear & Debiased CKA** (rotation invariance under Haar $Q \in O(d)$ verified to $\le 2.22 \times 10^{-16}$), **Effective Rank** $\operatorname{erank}(A) = \exp(-\sum p_i \log p_i)$ (Roy & Vetterli, 2007) of activations and top-32 local tangent Jacobians $J_{k,\text{tan}} = U_{\text{tan},k}^T A_k$, **Pullback Riemannian Metric** $g_{m,k} = J_{k,\text{tan}} J_{k,\text{tan}}^T$ condition numbers $\kappa(g_m)$, and **$k=10$ Augmented Forman-Ricci Curvature** $F(e) = 4 - \deg(u) - \deg(v) + 3|\triangle(e)|$ (Forman, 2003; Samal et al., 2018).

### 3.3 Resolution of the Early `fit_global_ridge()` LOOCV Intercept Confound

An initial pipeline implementation computed `h_diag = U2 @ filt`, omitting the intercept term $+1/n$. When $d > n$ ($2560 > 960$), $\sum_{j=1}^{n-1} U_{ij}^2 = 1 - 1/n$; as $\lambda \to 0^+$, in-sample residuals vanish as $O(\lambda)$ while `1 - U2 @ filt` floors at $1/n$, driving buggy LOOCV to $O(\lambda^2) \to 0$ at `rel = 1e-4` (unregularized interpolating OLS) and causing a spurious `-0.2722 R^2` global collapse at `Brain`. Restoring `h_diag = (1.0 / n) + (U2 @ filt)` and verifying exact brute-force $d > n$ LOO refit parity (`< 1e-10` relative error, `10/10 OK`) moved every cell cleanly to `best_rel ∈ {0.1, 1.0}`. All multi-chart comparisons in this manuscript benchmark against the audited `+1/n` baseline and select $K$ strictly by train 4-fold `cv_mse`.

---

## 4. Results

### 4.1 Opposite-Architecture Curvature: `Qwen3.5-4B -> Inkling-2-Mini-BF16`

**Table 1. Held-out `Qwen3.5-4B -> Inkling-2-Mini-BF16` (`last_token`, `N = 240`).**

| Zone | Audited Global Ridge `+1/n` (`rel`, `R^2` / cenCos / top1 / top5) | Whitened Procrustes (`R^2` / cenCos / top1) | Multi-Chart `K=8` (`R^2` / cenCos / top1) | Multi-Chart `K=16` (`R^2` / cenCos / top1) | Multi-Chart `K=32` (`R^2` / cenCos / top1) | $\Delta R^2$ (`Best MC − Glob`) | $\Delta R^2$ (`Best MC − Proc`) |
|---|---:|---:|---:|---:|---:|---:|---:|
| `zone1_we` | `0.1`, `+0.5907` / `0.7176` / `0.592` / `0.921` | `+0.5598` / `0.7003` / `0.600` | **`+0.5932`** / `0.7191` / `0.608` | `+0.5919` / `0.7184` / `0.604` | `+0.5912` / `0.7179` / `0.600` | **`+0.0025`** | `+0.0334` |
| `zone1_ears` | `0.1`, `+0.4217` / `0.6630` / `0.833` / `1.000` | `+0.3938` / `0.6478` / `0.796` | **`+0.4784`** / `0.6878` / `0.842` | `+0.4773` / `0.6873` / `0.846` | `+0.4765` / `0.6867` / `0.846` | **`+0.0567`** | `+0.0846` |
| `zone2_brain` | `1.0`, `+0.2788` / `0.4990` / `0.746` / `0.983` | `+0.1400` / `0.4517` / `0.800` | `+0.2869` / `0.5012` / `0.742` | `+0.2934` / `0.5051` / `0.750` | **`+0.2950`** / `0.5072` / `0.767` | **`+0.0162`** | `+0.1550` |
| `zone3_mouth` | `1.0`, `+0.4575` / `0.6867` / `0.692` / `0.946` | `+0.3818` / `0.6495` / `0.783` | `+0.4664` / `0.6934` / `0.792` | `+0.4684` / `0.6947` / `0.787` | **`+0.4768`** / `0.6982` / `0.721` | **`+0.0194`** | `+0.0951` |

**Table 2. Held-out `Qwen3.5-4B -> Inkling-2-Mini-BF16` (`mean_pool`, `N = 240`).**

| Zone | Audited Global Ridge `+1/n` (`rel`, `R^2` / cenCos / top1 / top5) | Whitened Procrustes (`R^2` / cenCos / top1) | Multi-Chart `K=8` (`R^2` / cenCos / top1) | Multi-Chart `K=16` (`R^2` / cenCos / top1) | Multi-Chart `K=32` (`R^2` / cenCos / top1) | $\Delta R^2$ (`Best MC − Glob`) | $\Delta R^2$ (`Best MC − Proc`) |
|---|---:|---:|---:|---:|---:|---:|---:|
| `zone1_we` | `0.1`, **`+0.7240`** / `0.8554` / `0.933` / `0.988` | `+0.6978` / `0.8420` / `0.942` | `+0.7186` / `0.8531` / `0.950` | `+0.7184` / `0.8530` / `0.950` | `+0.7191` / `0.8537` / `0.950` | **`-0.0048`** *(flat $W_E$)* | `+0.0213` |
| `zone1_ears` | `0.1`, `+0.7234` / `0.8488` / `0.933` / `1.000` | `+0.6849` / `0.8309` / `0.938` | **`+0.7372`** / `0.8553` / `0.938` | `+0.7362` / `0.8550` / `0.942` | `+0.7348` / `0.8543` / `0.938` | **`+0.0139`** | `+0.0523` |
| `zone2_brain` | `0.1`, `+0.5520` / `0.7578` / `0.838` / `1.000` | `+0.5143` / `0.7413` / `0.842` | **`+0.5742`** / `0.7679` / `0.842` | `+0.5724` / `0.7674` / `0.842` | `+0.5715` / `0.7672` / `0.842` | **`+0.0222`** | `+0.0599` |
| `zone3_mouth` | `0.1`, `+0.6653` / `0.8273` / `0.842` / `1.000` | `+0.6356` / `0.8142` / `0.838` | **`+0.6796`** / `0.8346` / `0.829` | `+0.6775` / `0.8332` / `0.804` | `+0.6790` / `0.8342` / `0.804` | **`+0.0143`** | `+0.0440` |

Reverse mapping (`Inkling-2-Mini -> Qwen3.5-4B`, `zone2_brain last_token`) with Multi-Chart `K=16` reaches `R^2 = +0.3468`, centered cosine `0.5772`, `top1 = 0.788`, `top5 = 0.988`. On `mean_pool zone1_we` (pure average of static token embeddings prior to Layer 0), chart partitioning incurs sample-splitting variance with no layer nonlinearity to fit, so Global Ridge (`+0.7240`) beats Multi-Chart (`+0.7191` `K=32`) by `+0.0048 R^2`. Once nonlinear transformer blocks engage (`7/7` post-$W_E$ cells), Multi-Chart adds `+0.0139` to `+0.0567 R^2`.

### 4.2 Intrinsic Geometry and Absence of Local Fiber Collapse (`Exp 2`)

**Table 3. Basis-invariant Anchor-Gram CKA, intrinsic rank, local Jacobian spectrum, and Forman-Ricci curvature (`Qwen3.5-4B` / `Inkling-2-Mini`, held-out `N = 240`).**

| Pool / Zone | Linear CKA (Debiased) | Cos-Gram | `erank` Qwen / Inkling | Local Jacobian `erank` (`%` tan) | Pullback `g_m` Cond (`s_top/s_bot`) | Mutual k-NN (`k=10`) | Dist. Spearman | Forman-Ricci `Q / I / Δ` | Geo/Chord `Q / I` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **last / `zone1_we`** | `0.7013` (`0.6452`) | `0.7453` | `155.6 / 152.7` | `30.84/32` (`96.4%`) | `29.83` (`5.46`) | `0.435` | `0.462` | `-13.56 / -6.85 / +6.71` | `1.894 / 1.869` |
| **last / `zone1_ears`** | `0.7872` (`0.7585`) | `0.8355` | `199.0 / 196.8` | `30.73/32` (`96.0%`) | `9.11` (`3.02`) | `0.622` | `0.812` | `-8.48 / -7.66 / +0.81` | `1.870 / 1.813` |
| **last / `zone2_brain`** | **`0.8148`** (`0.7447`) | **`0.8487`** | **`207.1 / 213.2`** | `30.09/32` (`94.5%`) | `11.35` (`3.37`) | `0.488` | `0.652` | `-8.65 / -10.55 / -1.89` | `1.833 / 1.885` |
| **last / `zone3_mouth`** | `0.7499` (`0.7101`) | `0.8200` | `193.6 / 194.7` | `30.49/32` (`95.3%`) | `14.24` (`3.77`) | `0.590` | `0.757` | `-5.23 / -7.03 / -1.80` | `1.773 / 1.766` |
| **mean / `zone1_we`** | `0.5287` (`0.5207`) | `0.6145` | `151.6 / 162.3` | `29.43/32` (`93.2%`) | `136.01` (`11.65`) | `0.497` | `0.545` | `-7.85 / -7.58 / +0.27` | `1.655 / 1.699` |
| **mean / `zone1_ears`** | **`0.9151`** (`0.9154`) | **`0.9540`** | `175.0 / 165.7` | `30.92/32` (`96.6%`) | `9.12` (`3.02`) | `0.736` | `0.930` | `-4.71 / -3.84 / +0.87` | `1.730 / 1.705` |
| **mean / `zone2_brain`** | `0.8624` (`0.8649`) | `0.8977` | `165.7 / 184.7` | `30.63/32` (`95.7%`) | `11.26` (`3.36`) | `0.700` | `0.842` | `-4.76 / -5.08 / -0.33` | `1.686 / 1.782` |
| **mean / `zone3_mouth`** | `0.8795` (`0.8737`) | `0.9288` | `160.9 / 168.6` | `26.45` (`96.9%`) | `8.44` (`2.90`) | `0.703` | `0.933` | `-4.45 / -4.26 / +0.19` | `1.668 / 1.712` |

*(Across all `1,200` anchors, `last_token` Qwen/Inkling `erank` likewise rises from `517.0 / 484.2` at $W_E$ and `822.5 / 784.9` at `Ears` to `862.0 / 904.9` at `Brain`, then contracts to `806.6 / 820.5` at `Mouth`.)* Local chart Jacobians retain `94.5%–96.9%` of local tangent dimensionality in every post-$W_E$ zone (`g_m` condition number `8.44–14.24`), ruling out fiber collapse. Meanwhile `Inkling-2-Mini` exhibits negative Forman-Ricci curvature shifts at `Brain` ($\Delta = -1.89$) and `Mouth` ($\Delta = -1.80$) alongside higher geodesic-to-chordal ratios (`1.885` vs `1.833`), consistent with sparse expert routing partitioning local neighborhoods more hyperbolically.

### 4.3 Domain-Isolated Falsifications: Minimal Pairs and Dense OCR Strings

**Table 4. Held-out performance on `dense_ocr_strings` (`N = 48`) and `contrastive_minimal_pairs` (`24` unseen pairs = `48` prompts).**

| Pool / Zone | Estimator | `dense_ocr_strings` (`R^2` / cenCos / `top1`) | `contrastive_minimal_pairs` (`R^2` / cenCos / `2-way side` / `2-way both`) |
|---|---|---:|---:|
| `last` / `zone1_we` | Audited Global Ridge `+1/n` | `+0.5802` / `0.7280` / `0.500` | `+0.2308` / `0.4602` / `0.500` / `0.500` |
| `last` / `zone1_we` | Multi-Chart `K=16` | `+0.5828` / `0.7289` / `0.521` | `+0.2329` / `0.4613` / `0.500` / `0.500` |
| `last` / `zone1_ears` | Audited Global Ridge `+1/n` | `+0.5074` / `0.7282` / `0.833` | `+0.1789` / `0.4880` / `0.729` / `0.458` |
| `last` / `zone1_ears` | Multi-Chart `K=16` | `+0.5684` / `0.7550` / **`0.854`** | `+0.2621` / `0.5245` / `0.750` / `0.500` |
| `last` / `zone2_brain` | Audited Global Ridge `+1/n` | `+0.6268` / `0.7712` / `0.417` | `+0.1619` / `0.4090` / **`0.792`** / **`0.583`** |
| `last` / `zone2_brain` | Whitened Procrustes | `+0.5596` / `0.7326` / `0.458` | `-0.0242` / `0.3573` / **`0.792`** / **`0.583`** |
| `last` / `zone2_brain` | Multi-Chart `K=16` | `+0.6651` / `0.7904` / `0.542` | `+0.1590` / `0.4007` / `0.771` / `0.542` |
| `last` / `zone3_mouth` | Audited Global Ridge `+1/n` | `+0.7003` / `0.8353` / `0.542` | `+0.4418` / `0.6675` / `0.729` / `0.458` |
| `last` / `zone3_mouth` | Multi-Chart `K=16` | `+0.7496` / `0.8633` / `0.688` | `+0.4371` / `0.6685` / `0.750` / `0.500` |
| `mean` / `zone1_we` | Audited Global Ridge `+1/n` | `+0.8732` / `0.9337` / `0.938` | `+0.5796` / `0.7535` / `0.792` / `0.583` |
| `mean` / `zone1_we` | Multi-Chart `K=16` | `+0.8581` / `0.9264` / **`1.000`** | `+0.5639` / `0.7451` / `0.833` / `0.667` |
| `mean` / `zone1_ears` | Audited Global Ridge `+1/n` | `+0.9403` / `0.9695` / `0.833` | `+0.5161` / `0.7286` / `0.854` / `0.708` |
| `mean` / `zone1_ears` | Whitened Procrustes | `+0.9324` / `0.9655` / `0.854` | `+0.4528` / `0.7012` / **`0.875`** / **`0.750`** |
| `mean` / `zone1_ears` | Multi-Chart `K=16` | `+0.9446` / `0.9717` / `0.896` | `+0.5379` / `0.7380` / `0.833` / `0.667` |
| `mean` / `zone2_brain` | Audited Global Ridge `+1/n` | `+0.8786` / `0.9342` / `0.417` | `+0.3348` / `0.6068` / `0.854` / `0.708` |
| `mean` / `zone2_brain` | Multi-Chart `K=16` | `+0.8881` / `0.9395` / `0.458` | `+0.3589` / `0.6148` / `0.833` / `0.667` |
| `mean` / `zone3_mouth` | Multi-Chart `K=16` | `+0.9295` / `0.9642` / `0.396` | `+0.5288` / `0.7294` / `0.729` / `0.458` |

Sentence pairs $(A, B)$ differing by one token (`benign` vs `malignant`) receive near-identical soft Voronoi weights $w_k(x_A) \approx w_k(x_B)$, so regularized local charts shrink $\Delta = x_A - x_B$ relative to the shared sentence context (`0.542` vs `0.583` at `Brain last_token`; `0.625–0.667` vs `0.750` Procrustes at `Ears mean_pool`). On `dense_ocr_strings`, exact retrieval drops steeply from `1.000` ($W_E$) and `0.896` (`Ears`) to `0.458` (`Brain`) and `0.396` (`Mouth`) even with `R^2 = 0.888–0.945`, indicating that exact alphanumeric recovery requires concatenating `Ears` and `Brain`.

---

### 4.4 10-Family Open-MoE Census: Cross-Family Zone-2 CKA (`10/10`) and Scope-Bound Multi-Chart Falsification (`6/10`)

To test whether cross-architecture Zone-2 convergence generalizes across distinct labs, tokenizers, sequence mixers, and optimizers—and whether Multi-Chart consistently beats audited `+1/n` Global Ridge—we evaluated a pre-registered 10-family open-weight MoE roster (`8` new ungated Apache-2.0/MIT models + `2` prior sealed families) against the locked `canonical_hub_anchor_states_1655.npz` archive (`Qwen3.5-4B`, `Inkling-2-Mini` with zeroed artifact coord $d_{2027}=0$, and `Clipstral-1024d` = `mistralai/Mistral-Multimodal-Embed-1B`). All 7 BF16 runs verified `matched_fixed_batch_bf16` parity (`eff_bs = 8`, `pad_isolation_exact = True`, `KLD(empty_mask || base) == 0.0`), and FP32 `OLMoE-1B-7B-Instruct` verified `batched_single_exact` (`eff_bs = 24`, `kld_max = 0.0`). On `Qwen3-30B-A3B` (`48L × 128E`), BF16 cuBLAS rounding on padded batches produces `batched_vs_single_kld_max = 1.154` (`mean = 0.0205`, `top1_min = 0.9322`) without shifting Zone-2 alignment (`CKA = 0.9047`) or matched-batch intervention deltas.

**Table 5. 10-Family Open-MoE held-out `last_token` Zone-2 CKA (`N = 240`), audited `+1/n` Multi-Chart win counts, and `platos_key_v1` top-1 retrieval.**

| Model (HF Repo @ Revision) | Arch (`E / k`, Layers, `d`, Dtype) | MC Wins (`8` / post-WE `6`) | Z2 CKA vs `Qwen3.5-4B` (Deb.) | Z2 CKA vs `Inkling-2-Mini` | Z2 CKA vs `Clipstral-1024d` | `Qwen -> M` / `M -> Qwen` Key Top-1 (`1/240`) |
|---|---|---:|---:|---:|---:|---:|
| `Inkling-2-Mini` (sealed looped baseline)* | Looped MoE (`128 / 8`, 24L/48v, `2304`, FP32) | `7/8` (`6/6`) | `0.8148` (`0.7447`) | — | — | — |
| `allenai/OLMoE-1B-7B-0125` (`9b0c1aa87e34`) | `olmoe` (`64 / 8`, 16L, `2048`, FP32) | `8/8` (`6/6`) | `0.8995` (`0.8708`) | — | — | — |
| `Qwen/Qwen3-30B-A3B` (`ad44e777bcd1`) | `qwen3_moe` (`128 / 8`, 48L, `2048`, BF16) | `4/8` (`3/6`) | `0.9047` (`0.8756`) | `0.7932` | `0.5914` | `90.0%` / `88.3%` |
| `Qwen/Qwen3.5-35B-A3B` (`2508b2437e38`) | `qwen3_5_moe` DeltaNet (`256 / 8`, 40L, `2048`, BF16) | `7/8` (`5/6`) | `0.9094` (`0.8795`) | `0.8196` | `0.5928` | `89.2%` / `89.2%` |
| `mistralai/Mixtral-8x7B-v0.1` (`fc7ac94680e3`) | `mixtral` (`8 / 2`, 32L, `4096`, BF16) | `5/8` (`4/6`) | `0.8740` (`0.8420`) | `0.7633` | `0.5274` | `85.8%` / `88.7%` |
| `moonshotai/Moonlight-16B-A3B` (`476b36a473d4`) | `deepseek_v3` Muon+MLA (`64 / 6`, 26/27L, `2048`, BF16) | `4/8` (`3/6`) | **`0.9190`** (`0.8914`) | **`0.8423`** | **`0.6032`** | `86.3%` / `83.8%` |
| `openai/gpt-oss-20b` (`6cee5e81ee83`) | `gpt_oss` AttnSinks (`32 / 4`, 24L, `2880`, MXFP4→BF16) | `6/8` (`5/6`) | `0.8500` (`0.8044`) | `0.8212` | `0.5661` | `83.8%` / `78.3%` |
| `JetMoE/jetmoe-8b` (`d8fd02ccf791`) | `jetmoe` MoA+MoE (`8 / 2`, 24L, `2048`, BF16) | `5/8` (`4/6`) | `0.8944` (`0.8630`) | `0.7956` | `0.5301` | `82.5%` / `83.3%` |
| `ibm-granite/granite-4.0-h-tiny` (`791e0d3d28c8`) | `granitemoehybrid` 36/40 Mamba-2 (`64 / 6`, 40L, `1536`, BF16) | `7/8` (`5/6`) | `0.8759` (`0.8401`) | `0.7802` | `0.5913` | `90.0%` / `85.8%` |
| `allenai/OLMoE-1B-7B-0125-Instruct` (`b89a7c4bc24f`) | `olmoe` (`64 / 8`, 16L, `2048`, FP32) | `8/8` (`6/6`) | `0.8944` (`0.8665`) | `0.8154` | `0.5638` | `81.2%` / `81.2%` |

*(`*Note:` On `inkling_2_mini`, Table 5 reports the held-out `N = 240` `last_token` Zone-2 CKA `0.8148` (`0.7447` deb.; `0.8150` / `0.7447` on $d_{2027}=0$ hub) matching Table 3, whereas `census_summary_10family.json` row 0 logged the all-`1,200`-anchor figure `0.7499` (`0.7292` deb.) from `stage2a_part1_results.json`. Across the 8 new models, `88/88` bidirectional `platos_key_v1` Ridge cartridges passed schema/checksum contract verification: `MoE -> Inkling-2-Mini` achieves `64.2%–74.6%` 1-of-240 top-1 while `Inkling-2-Mini -> MoE` achieves `68.3%–82.5%` (bidirectional `64.2%–82.5%`, with all `16/16` Inkling-donor cartridges verified exact `0.00e+00` at $d_{2027}$), and `MoE -> Clipstral-1024d` from `ears_brain` reaches `20.0%–27.9%` top-1, `48×–67×` random chance `0.42%`.)*

Two conclusions govern the 10-family census:
1. **Platonic Zone-2 convergence persists across mixers and optimizers (`10/10` census).** Held-out `last_token` Zone-2 Linear CKA vs. `Qwen3.5-4B` spans `0.8148–0.9190` across all `10/10` families (`0.8500–0.9190` across all `9/9` external MoEs), including 90% Mamba-2 SSM (`granite-4.0-h-tiny = 0.8759`), Muon+MLA (`Moonlight-16B-A3B = 0.9190`), and explicit attention sinks (`gpt-oss-20b = 0.8500`).
2. **Falsification of general Multi-Chart dominance (`6/10` >= `6/8`).** Pre-registered H3b predicted that CV-selected Multi-Chart beats audited `+1/n` Global Ridge in `>= 6/8` cells across `>= 8/10` families. In measurement, **`6/10`** families clear `>= 6/8` (`olmoe_base 8/8`, `olmoe_instruct 8/8`, `inkling_2_mini 7/8`, `qwen35_35b 7/8`, `granite_4 7/8`, `gpt_oss_20b 6/8`), while `jetmoe_8b` (`5/8`), `mixtral_8x7b` (`5/8`), `qwen3_30b` (`4/8`), and `moonlight_16b` (`4/8`) fall short (`61/80 = 76.25%` cells overall; `8/10 >= 5/8`). Specifically, on `last_token zone2_brain`, exact `+1/n` Global Ridge outperforms CV-MC on **`6/10`** models by `-0.0039` to `-0.0158 R^2` (`Mixtral-8x7B`, `Moonlight-16B`, `Qwen3-30B`, `JetMoE-8B`, `gpt-oss-20b`, `Qwen3.5-35B`), whereas Multi-Chart wins consistently in `zone1_ears`, `zone3_mouth`, and `mean_pool`.

---

### 4.5 405B Pure-Dense Control: `Llama-3.1-405B-FP8` (Base vs. Instruct, Full `d = 16,384`)

To remove sparse routing, looping, and SSM hybrids completely and isolate post-training RLHF distortion at 405B scale, we evaluated `RedHatAI/Meta-Llama-3.1-405B-FP8` (`3c98b54eb69462fbcecace41bbe3419ae8a791f0`, **Raw Pretrained Base**) and `RedHatAI/Meta-Llama-3.1-405B-Instruct-FP8` (`75cc18149d99e1d11e3d1d6ad65e80f25d99139c`, **Instruct**) across $L=126$ layers ($d=16{,}384$, `882` FP8 linear layers, cloze Berlin probability `0.7991` Base / `0.9630` Instruct), tapping `zone1_we`, `zone1_ears` (`L24`), `zone2_brain` (`L62`), and `zone3_mouth` (`L111`).

#### 4.5.1 Pure-Dense 405B Base Geometry, 3-Way Cross-Lineage CKA, and `11/11` Cartridges

Across the `1,200` anchors, Raw 405B Base `last_token` effective rank expands from $W_E$ (`577.63`) through `Ears` (`996.58`) and `Brain` (`995.10`) to `Mouth` (`1031.69`). Under sequence-wide `mean_raw` pooling at `Ears`, a massive Position-0 BOS sink (analyzed across all 126 layers in Paper 3) compresses `mean_erank_raw` to `45.05`, which jumps to `759.07` upon excluding token position 0 (`mean_no_pos0`, and `880.02` at `Brain`).

**Table 6. `Llama-3.1-405B-FP8` Raw Base 3-way cross-lineage Anchor-Gram alignment (`Linear CKA / Debiased CKA / Cosine Gram`).**

| Zone | vs. `Qwen3.5-4B` (`last_heldout` \| `mean_no_pos0_all`) | vs. `Inkling-2-Mini` (`last_heldout` \| `mean_no_pos0_all`) | vs. `Clipstral-1024d` (`last_heldout` \| `mean_no_pos0_heldout`) |
|---|---|---|---|
| `zone1_we` | `0.6115 / 0.5660 / 0.7058` \| `0.7467 / 0.7574 / 0.7580` | `0.6733 / 0.6518 / 0.7778` \| `0.7484 / 0.7520 / 0.7843` | `0.4387 / 0.2350 / 0.4150` \| `0.6273 / 0.5722 / 0.6804` |
| `zone1_ears` | `0.7774 / 0.6491 / 0.7900` \| `0.1466 / 0.8429 / 0.8617`* | `0.7394 / 0.6759 / 0.7524` \| `0.1371 / 0.7887 / 0.8284`* | `0.5781 / 0.4415 / 0.6094` \| `0.0550 / 0.5731 / 0.7332`* |
| `zone2_brain` | **`0.8188`** `/ 0.7699 / 0.8466` \| **`0.8052 / 0.8233 / 0.8582`** | **`0.8495`** `/ 0.7793 / 0.8908` \| **`0.8711 / 0.8791 / 0.9083`** | `0.5923 / 0.4869 / 0.6432` \| **`0.6027 / 0.6293 / 0.7542`** |
| `zone3_mouth` | `0.5970 / 0.5053 / 0.6187` \| `0.4604 / 0.4519 / 0.5795` | `0.5449 / 0.4325 / 0.6176` \| `0.5063 / 0.4975 / 0.6080` | `0.5231 / 0.3725 / 0.5700` \| `0.4749 / 0.3985 / 0.5977` |

*(`*`At `zone1_ears`, residual Position-1 early-token sink norms depress uncentered linear `mean_no_pos0` CKA while debiased CKA and cosine Gram overlap reach `0.8429 / 0.8617` vs `Qwen` and `0.7887 / 0.8284` vs `Inkling`; all `11/11` `platos_key_v1` cartridges pass contract checks with `405B -> Qwen3.5-4B` reaching `R^2 = 0.3861`, `cCos = 0.6115`, `top1 = 81.67%` at `z2_brain` and `R^2 = 0.3832`, `top1 = 82.50%` from `ears_brain`, `405B -> Inkling-2-Mini` `R^2 = 0.3142`, `top1 = 76.25%` from `ears_brain`, `405B -> Clipstral-1024d` `R^2 = 0.2931`, `top1 = 34.17%` from `ears_brain` (`R^2 = 0.2916`, `top1 = 34.17%` at `z2_brain`), and reverse `Qwen3.5-4B -> 405B` `R^2 = 0.1964`, `top1 = 70.83%` from `ears_brain` (`R^2 = 0.1924`, `top1 = 69.58%` at `z2_brain`), `Multichart K=8 test_r2 = 0.2161`. Downstream callers of `multichart_atlas.npz` must load `mu_x` from `canonical_hub_anchor_states_1655.npz` and set `tau = beta`.)*

Across three disjoint paradigms—`Qwen3.5-4B` (dense Gated-DeltaNet), `Inkling-2-Mini` (looped 128-expert NoPE MoE), and `Llama-3.1-405B-FP8` Raw Base (pure dense 405B)—causal `last_token` and non-BOS mean alignment both peak at **Zone-2 `Brain`** (`0.8188 / 0.8495` `last_heldout`; `0.8052 / 0.8711` `mean_no_pos0`), confirming depth-localized semantic convergence from `4B` up to `405B`.

#### 4.5.2 Lossless Full-Dim (`d = 16,384`) `Base -> Instruct` Diff (`Exp 405B-4`)

In the full-dimension `405B Base -> Instruct` experiment (`Exp 405B-4`), Table 7 computes exact lossless $16{,}384$-d geometric alignment and regression without any rank-256 truncation (thin SVD of all `960` train / `240` test anchors, reconstruction error `5.22e-13 – 7.20e-13`):

**Table 7. Full `16,384-d` lossless `Llama-3.1-405B-FP8` `Base -> Instruct` geometric diff (`N = 1,200` / held-out `240`).**

| Zone | Lossless SVD Ranks (`rb / ri`) | `erank` Base→Inst (all `1,200`) | Linear CKA (all / test) | Rel. Displacement (test) | Global Ridge `R^2` (cCos) | Multi-Chart `K=16 R^2` | Procrustes `R^2` |
|---|---|---|---|---|---|---|---|
| `zone1_we` | `530 / 530` | `577.63 -> 577.65` (`+0.02`) | **`0.9998`** / `0.9999` | `0.0531` | `0.4956` (`0.7310`) | `0.4956` | `0.3939` |
| `zone1_ears` (`L24`) | `959 / 959` | `996.58 -> 994.36` (`-2.22`) | **`0.9746`** / `0.9801` | `0.2784` | `0.3708` (`0.5984`) | `0.3700` | `0.3708` |
| `zone2_brain` (`L62`) | `959 / 959` | `995.10 -> 1001.78` (`+6.68`) | **`0.9677`** / **`0.9758`** | `0.3832` | `0.3143` (`0.5534`) | `0.3142` | `0.3126` |
| `zone3_mouth` (`L111`) | `959 / 959` | `1031.69 -> 1048.95` (`+17.26`) | **`0.8197`** / **`0.8861`** | **`0.4831`** | **`0.2651`** (`0.4886`) | `0.2654` | `0.2611` |

Two structural findings emerge directly from Table 7:
1. **No Zone-2 RLHF rank collapse**: Post-training preserves `zone1_we` (`CKA = 0.9998`, `disp = 0.0531`), `zone1_ears` (`0.9746`), and `zone2_brain` (`0.9677` all / `0.9758` test, `erank 995.10 -> 1001.78`, slightly increasing effective dimensionality rather than collapsing it).
2. **RLHF concentrates nonlinear reorganization in `Zone-3 Mouth`**: `zone3_mouth` all-anchor CKA drops to `0.8197` (`0.8861` test, `disp = 0.4831`), and even an unconstrained full-rank `r=959` linear map (`GlobR2 = 0.26515`) or 16-chart map (`MC16 R^2 = 0.2654`) captures only `26.5%` of `Base -> Instruct` variance—providing the direct geometric explanation for why frozen linear null-space steering in Paper 3 cannot replicate Instruct turn hygiene.

---

## Pre-Registered Out-of-Distribution Blind Test: Amazon-FMR/Ergo 1.1T-A55B (`0/7` Raw FALSIFIED -> `7/7` Post-Hoc Sink-Deflated; `CV-MC 6/8`; `13/13` Cartridges)

To test out-of-distribution generalization on an unseen 1.1T-parameter MoE (`5700ec7df58ec686f71aff5705e640c03aa530f9`, `2026-12-01T17:33:36Z`), we froze blind predictions in `pre_registered_predictions_ergo_1t.json` (`sha256: 28f9ed33bc8f8278438543450a9e6f39f566683eea3aed95279f0214572722ec`) at `2026-12-01T18:47:00Z` (`73m 24s` after release, `0` shards downloaded at freeze; `1.1T` logical / `55B` active MXFP4 across `625.99 GB` / `65` shards, displayed as `~598B` packed-`uint8` elements; cross-checked against unmerged PRs `vllm-project/vllm#71117` and `sgl-project/sglang#54467`). Disclosed pre-registered numerical relaxations: Gate-0 BF16 KV parity relaxed raw `max_logit_abs_diff < 1e-2` to `argmax match (True) + cos 0.999903 + kld 0.003153` (`1.625` raw max diff), and `49/63` GPU-FP64 `U_atlas` fits exceeded `u_ortho < 1e-12` (`max = 2.67e-12` at `L5`; CPU-SVD `L31 = 2.81e-14`) without affecting Pythagorean conservation (`8.35e-07 < 1e-4`).

**1. Strict pre-registered verdict (`0/7` raw FALSIFIED) vs. post-hoc `I - U_sink U_sink^T` recovery (`7/7` above threshold):**
Under strict pre-registered scoring on raw `last_token` Zone-2 (`L31`) states, **all `7/7` Paper-1 predictions failed**: vs. `Qwen3.5-4B`, raw CKA was `0.5060` (`0.5061` exact FP32; `< 0.70`), `Qwen3.5-4B -> Ergo` top-1 was `0.550` (`< 0.75`), and all cross-family raw CKA scores landed at `0.3657–0.5060`. Mechanistic diagnosis in Paper 3 (`ergo_1t_z2_cka_mechanism_diagnostic.json`) traced all 7 falsifications to a single rank-1 phenomenon absent from previous checkpoints: whereas prior transformers pin massive activation sinks to position 0, Ergo's single unsupervised rank-1 Paper-3 sink vector `U_sink` (`(8192, 1)`, fit strictly on `8,258` train prose tokens) leaks **`76.8%` mean (`78.2%` median, `92.4%` max)** of squared L2 norm onto `last_token` at `L31`. Projecting out ONLY that single `1/8,192` direction (`I - U_sink U_sink^T`) restores all `7/7` values above their pre-registered thresholds (**post-hoc diagnostic**, requiring fresh zero-day pre-registration on a second off-pos-0-sink architecture before prospective confirmation):

**Table 8. `Amazon-FMR/Ergo 1.1T` Zone-2 (`L31`, `last_token`) raw pre-registered scores vs. post-hoc `I - U_sink U_sink^T` recovery and `Ergo -> Donor` retrieval.**

| Model (`d`) | Pre-Reg Raw Z2 CKA | Post-Hoc `nosink` CKA (`crn`) | `Donor -> Ergo` Top-1 (Raw \| `nosink`) | Raw `Ergo -> Donor` Top-1 |
|---|---:|---:|---:|---:|
| `Qwen3.5-4B` (`2,560`) | `0.5060` (`0.5061` FP32; **FAIL**) | **`0.8342`** (`0.8792`) | `0.550` \| **`0.775`** | **`0.858`** |
| `Llama-3.1-405B-Base` (`16,384`) | `0.4909` (**FAIL**) | **`0.8703`** (**`0.9154`**) | `0.546` \| `0.746` | **`0.758`** |
| `Llama-3.1-405B-Instruct` (`16,384`) | `0.4889` (**FAIL**) | **`0.8714`** (`0.9165`) | `0.533` \| **`0.754`** | **`0.767`** |
| `Inkling-2-Mini` (`2,304`, `d_2027=0`) | `0.5004` (**FAIL**) | **`0.8573`** (`0.8877`) | `0.471` \| `0.696` | **`0.750`** (`0.829` EB) |
| `Clipstral-1024d` (`1,024`) | `0.3657` (**FAIL**) | **`0.6076`** (`0.6430`) | `0.113` \| `0.150` | `0.242` (`0.325` EB) |
| **8 External Open MoEs Mean** | `0.4930` (**FAIL**) | **`0.8203`** (`0.8671`) | `0.518` \| `0.728` | **`0.854`** (`0.750–0.904` across frontier) |

**2. `CV-MC` vs. audited `+1/n` Global Ridge (`6/8` wins) and `13/13` `platos_key_v1` cartridges:**
Across the `8` `(pool_mode, zone)` cells (`Qwen3.5-4B -> Ergo 1.1T`), `CV-MC` beat audited `+1/n` Global Ridge in **`6/8` cells (`5/6` post-$W_E$)** (`last_token zone2_brain`: `Glob R^2 = 0.2691` vs `CV-MC(K=32) = 0.2805`, `Δ = +0.0113`), while reverse `Ergo -> Donor` Ridge regression automatically zeroed `U_sink` and reached **`0.750–0.904`** raw top-1 retrieval across models. All **`11/11`** pack `platos_key_v1` cartridges plus **`2/2`** cross-frontier `Llama-3.1-405B-Base <-> Ergo 1.1T` cartridges verified cleanly with **`roundtrip_max_abs_diff <= 6.55e-06`** across all `13/13` (`<= 3.95e-06` on `405B <-> Ergo`; exact `d_2027 = 0.0` on `Inkling` donor cartridges).

---

### 4.6 Second Pre-Registered Blind Frontier Family: Moonshot AI `Kimi-Linear-48B-A3B`, `Kimi-K2.5`, & `Kimi-K3` (`E = 256 -> 896`)

To test prospective generalization on a second unseen model family across linear-attention (`KDA`), optimizer (`MuonClip`), Attention Residuals, and ultra-fine-grained (`E = 256, 384, 896`) regimes, we locked predictions in `PRE_REGISTERED_PREDICTIONS_KIMI_1105.json` (`sha256: 33ea1472d2bb83b9ea2134998574ef07dcb8886f4b6cde9867e95be9e32d2993`) prior to running `moonshotai/Kimi-Linear-48B-A3B-Base` (`3b171c17bfc4ee348599b6781a2ca8715c21c8dc`), `moonshotai/Kimi-Linear-48B-A3B-Instruct` (`e1df551a447157d4658b573f9a695d57658590e9`, `27L`, `20` KDA + `7` MLA-NoPE, `26` MoE layers, `E = 256, k = 8`, $d = 2304$), `moonshotai/Kimi-K2.5` (`94b44e57fb4797fde1c1872bed70aef3c93a07f6`, `61L`, `60` MoE layers, `E = 384, k = 8`, $d = 7168$, `554.3 GiB` INT4-g32), and `moonshotai/Kimi-K3` (`0352df43ab9ad7b90c37b473adbcdda2d4a7a66b`, Modified MIT, `93L`, `68` KDA + `24` MLA-NoPE + `L0` dense, `E = 896, k = 16, n_shared = 2`, $d = 7168$, `1,560.94 GB` MXFP4, Attention Residuals).

**Table 9. Blind Moonshot AI Stages 1–3 (`Kimi-Linear-48B-A3B-Instruct`, `Kimi-K2.5`, & `Kimi-K3`) Zone-2 cross-family alignment (`N = 240` held-out), Multi-Chart wins, and `45/45` `platos_key_v1` cartridges.**

| Model (`E / k`, `d`, Z2 Layer) | MC Wins (`8` / post-WE `6`) | Z2 CKA vs `Qwen3.5-4B` (`raw` \| `no_pos0` \| true `U_sink` def) | Z2 CKA vs `Llama-405B-Base` (`raw` \| `no_pos0` deb.) | Z2 CKA vs `Inkling-2-Mini` (`raw`) | Z2 CKA vs `Clipstral-1024d` (`raw`) | `Qwen -> M` / `M -> Qwen` Key Top-1 (`Z2` \| `EB`) |
|---|---:|---:|---:|---:|---:|---:|
| `Kimi-Linear-48B-A3B-Instruct` (`256/8`, `2304`, `L13`) | `6/8` (`6/6`) | **`0.9021`** \| **`0.9338`** \| `0.9076` | `0.8550` \| `0.8619`*(def)* | `0.8173` | `0.5955` | `87.1%` / `84.2%` \| `87.9%` / `84.2%` |
| `Kimi-K2.5` (`384/8`, `7168`, `L30`, INT4-g32) | `5/8` (`5/6`) | **`0.8084`** \| **`0.8469`** \| `0.8111` | `0.8498` \| `0.8531`*(def)* | `0.7867` | `0.5858` | `72.1%` / `81.7%` \| `73.8%` / `82.1%` |
| `Kimi-K3` (`896/16`, `7168`, `L46`, MXFP4, AttnRes) | **`5/8`** (`5/6`) | **`0.8288`** \| **`0.9026`** \| **`0.8203`** (`0.6936` r2)* | `0.7999` \| **`0.8416`** (`0.7075` lin) | `0.7573` | **`0.6170`** | `62.9%` / `61.7%` \| `66.3%` / `76.3%` |

Across all `14` reference models (`Qwen3.5-4B`, `Inkling-2-Mini`, `Clipstral-1024d`, `Ergo 1.1T`, `Llama-3.1-405B` Base/Instruct, and the `8` census MoEs), all three Kimi models clear every pre-registered Zone-2 CKA and Multi-Chart threshold, sealing **`45/45`** (`15 + 15 + 15`) `platos_key_v1` cartridges (`.safetensors` + `.json`; `roundtrip_max_abs_diff <= 4.13e-06` on `Kimi-Linear-48B`, `<= 3.54e-06` on `Kimi-K2.5`, and `<= 4.23e-06` on `Kimi-K3`, with exact `d_2027 = 0.0` on all Inkling donors). On `Kimi-K3` (`L46`, centered `erank = 209.72`), `no_pos0` cross-family CKA reaches **`0.9242`** vs `Kimi-Linear-48B-Base`, **`0.9150`** vs `Kimi-Linear-48B-Instruct`, **`0.9101`** vs `Qwen3.5-35B-A3B`, **`0.9026`** vs `Qwen3.5-4B`, **`0.8912`** vs `Kimi-K2.5`, and **`0.8507`** (debiased; `0.8124` lin) vs `Llama-3.1-405B-Instruct` (`0.4746` raw vs un-deflated `Ergo 1.1T`).

**Audited Stage-1 and Stage-3 boundary disclosures:**
- **`Kimi-Linear-48B` Base→Instruct (`P4` MISSED):** Running the full-dimension ($d = 2304$) Base→Instruct geometric diff confirms `W_E CKA = 0.9981` (`disp = 0.1268`, `erank 556.35 -> 557.27`), `Ears (L4) CKA = 0.9738` (`disp = 0.3097`), `Brain (L13) CKA = 0.9330` all / `0.9604` test (`no_pos0 = 0.9652`, `disp = 0.4074` raw / `0.2753` `no_pos0`), and `Mouth (L23) CKA = 0.9294` all / `0.9479` test (`disp = 0.3949` raw / `0.2720` `no_pos0`). While `Mouth CKA < Brain CKA` (`0.9294 < 0.9330`) and `26/26`-layer MoE expert-energy rank invariance holds (`Spearman r = 0.957–0.995` Code+Math [`min = 0.95696` at `L21`] and `0.972–0.996` Prose; Paper 2), pre-registered **`P4 (mouth_displacement > brain_displacement)` failed** under both raw (`0.3949 < 0.4074`) and `no_pos0` (`0.2720 < 0.2753`) pooling. Unlike pure-dense `Llama-3.1-405B`, KDA+MoE post-training distributes relative activation shift across Zone 2 and Zone 3 rather than concentrating maximum displacement strictly in Zone 3.
- **`Kimi-K3` true `U_sink` deflation, `platos_key_v1` metadata bug, and Gate-0/spend notes:**
  1. **True `U_sink` deflation (not the silent no-op `0.8288`):** Because Stage 3 did not write `sink_woodbury_basis.npz`, `kimi_k3_cpu_completion_and_verdict.json` fell back to a `(7168, 0)` empty basis and emitted a no-op `0.8288`. Independent FP64 recomputation establishes true rank-1 `U_sink` deflation = **`0.8203`** (`debiased = 0.7531`) and Pass-1 rank-2 deflation = **`0.6936`** (`debiased = 0.5563`)—both dropping CKA because `Kimi-K3 L46` lacks a dominant rank-1 sink (all-token `kappa1_raw = 0.4129 < 0.50`; Paper 3).
  2. **`platos_key_v1` metadata fallback bug (`tap_layer = 13 -> 46`):** All `5` `kimi_k3_to_*_z2_brain` `.safetensors`/`.json` files stamped `tap_spec = "layer_13"`, `tap_layer = 13` (and all `15` stamped `"kimi_k3"` instead of `"moonshotai/Kimi-K3"`). The Ridge matrices were fitted on true Layer 46 states (`anchor_states_fp16.npz`), so any deployment loader must patch `tap_layer: 13 -> 46` prior to inference.
  3. **Gate-0 prompt #4 & two-instance spend disclosure:** Gate 0 passed all `3/3` pre-registered factual prompts (`France->Paris`, `Germany->Berlin`, `Gold->Au`, `kv_step1_match = True`), while the extra 4th prompt `"2 + 2 ="` predicted a leading space `' '` (`match = False` before `'4'`). Stage 3 ran across two GPU instances: Instance 1 (~89 min download, Gate 0/1, Pass 1/2, Pass 3 OOM) has no logged spend field, whereas Instance 2 (Pass 3 + Pass 4) recorded `$1.94` (not total Stage 3 spend).

---

### 4.7 Multimodal Reverse Sink Deflation (`Ergo 1.1T`), Diagnostic Failure Figures, and Dual-Mode Full-Sequence DiT Conditioning

Because `Ergo 1.1T`'s rank-1 `U_sink` leaks `76.8%` of squared L2 norm onto `last_token` at `L31`, we tested whether projecting `I - U_sink U_sink^T` repairs cross-modal `platos_key_v1` translation across **Eyes** (`MiniMax-H3` `Gemma-3 L50` visual text encoder and `SigLIP2-1152d`), **Mouth** (`Qwen3-TTS` talker/projection), and **Ears** (`Gemma-4-E2B` audio-text hub) on the exact `960/240` `anchors_1655` split, and evaluated end-to-end `MiniMax-H3` DiT image rendering across `8` held-out test anchors (`id ∈ {196, 199, 202, 203, 210, 218, 224, 237}`).

**Table 10. `Ergo 1.1T` multimodal Ridge bridge benchmarks (`N = 240` held-out; `b0_shuffled` chance `0.0%–0.8%`).**

| Direction & Pool Mode | Raw `Ergo` (`R^2` / Top-1 / CKA) | Sink-Deflated `Ergo` (`R^2` / Top-1 / CKA) | `b0_shuffled` Top-1 | Effect of `I - U_sink U_sink^T` |
|---|---|---|---:|---|
| `Eyes`: `Ergo L31 -> H3 L50` (`last_token`) | `0.4287` / **`88.8%`** / `0.8965` | `0.4296` / `87.9%` / `0.8973` | `0.8%` | Forward Ridge already zeroes `U_sink` |
| `Eyes` reverse: `H3 L50 -> Ergo L31` (`last_token`) | `0.1620` / `61.7%` / `0.5595` | `0.1354`* / **`80.4%`** / **`0.8138`** | `0.4%` | **`+18.7 pp` top-1, `+0.254` CKA** |
| `Eyes` reverse: `SigLIP2 1152 -> Ergo L31` (`last_token`) | `-0.3426` / `10.8%` / `0.3660` | `-0.3862`* / **`16.3%`** / **`0.5555`** | `0.4%` | **`+5.4 pp` top-1, `+0.190` CKA** |
| `Mouth`: `Ergo L57 -> Qwen3-TTS` (`last_token`) | `0.5624` / `66.7%` / `0.9009` | `0.5623` / `66.7%` / `0.9001` | `0.4%` | Forward intact (`L31 -> talker = 60.8%`) |
| `Mouth`: `Ergo L31 -> Qwen3-TTS` (**`mean_pool`**) | `0.8007` / **`77.1%`** / `0.9677` | `0.8009` / `76.7%` / **`0.9678`** | `0.0%` | Sequence-wide `mean_pool` beats `last_token` |
| `Ears` reverse: `Gemma-4-E2B -> Ergo L31` (`last_token`) | `-0.0485` / `28.3%` / `0.4732` | `-0.0888`* / **`40.4%`** / **`0.6917`** | `0.0%` | **`+12.1 pp` top-1, `+0.219` CKA** |
| `Ears` reverse: `Gemma-4-E2B -> Ergo L12` (`last_token`) | `-0.6997` / `29.6%` / `0.2435` | `-0.3583` / **`39.6%`** / `0.3564` | `0.4%` | **`+10.0 pp` top-1** |

*(`*`Pooling & target-space `R^2` disclosure: `Mouth` rows explicitly separate `mean_pool` [`0.8009 R^2, 76.7%`] from `last_token` [`0.5623 R^2, 66.7%`]. In reverse `External -> Ergo L31` arms, removing `U_sink` eliminates `~77%` of easy-to-predict constant target variance from the `R^2` denominator while revealing the semantic manifold, causing target-space `R^2` to dip slightly [`0.1620 -> 0.1354`, `-0.0485 -> -0.0888`, `-0.3426 -> -0.3862`] even as Linear CKA and 1-of-240 top-1 retrieval surge.)*

**Case 1 collapsed matrix vs. Case 2 cleaved hub & two diagnostic failure contact sheets:** Collapsing the two-hop linear bridge `Ergo L31 -> Inkling -> H3 L50` into a single `80.03 MiB` FP16 matrix (`sha256: a434f9a70ac31fa8ba0baff0221eb0b70426ecbb24a00635c4b8271694254474`, algebraic parity vs 2-hop `9.49e-13`) achieves **`79.2%`** 1-of-240 top-1 (`CKA = 0.8630`, `24/24` minimal pairs) and outperforms a multi-GB cleaved `Inkling-2-Mini` Case-2 looped bridge on single-step translation (`L0..L11 50%` = `71.7%` top-1; true NVFP4 footprints: `19.526 GB` full / `18.888 GB` text-only, `12.284 GB` `L0..17 0%`, `8.489 GB` `L0..11 0%`, `5.049 GB` `L0..11 50%`), while sweeping Case-2 `L0..L11` zero-shot cleaving exposes a sharp cliff at `>= 85–95%` (`75.0% [0%] -> 71.7% [50%] -> 55.4% [75%] -> 38.3% [85%] -> 13.3% [95%] -> 1.7% [100%]`). Critically, rendering `MiniMax-H3` images from a **2-token pooled summary** (`mean_pool + last_token`) produced a **diagnostic visual failure even on unmodified `H3`**: `SigLIP2 text_img` plunged from `0.1549` (`teacher_full_seq`) to `0.0731` (unmodified `teacher_2tok_summary`) and `0.0524–0.0575` across bridged arms (`b0_shuffled = 0.0583`), even though bridged arms faithfully matched the broken 2-token teacher in image-to-image space (`SigLIP2 image-to-image cosine vs teacher_2tok_summary`: `0.7135` `direct_sink_deflated`, `0.6888` `case1_collapsed_80mb`, vs `0.5844` `b0_shuffled`). Both diagnostic failure contact sheets are included verbatim below (note `contact_sheet_case2_1101.png` renders the `0% / 95% / 100%` cliff arms, not the `50%` operating point):

![Diagnostic Failure Figure 1 — 2-Token Summary DiT Bottleneck on Ergo 1.1T Bridges (text_img 0.1549 full-seq vs 0.0731 2-tok teacher vs 0.0532–0.0575 bridged)](./figures/contact_sheet_main_1101.png)

![Diagnostic Failure Figure 2 — Case-2 Cleaved Inkling L0..L11 0% / 95% / 100% Cliff Under 2-Token DiT Conditioning](./figures/contact_sheet_case2_1101.png)

**Resolution via full-sequence `h_0..h_{T-1}` projection and unmerged dual-mode block-diffusion (`PRE_REGISTERED_DIFFUSION_BRIDGE_1107.json`, `sha256: 87b010b4b20a9974c2556f19b60f086a8698c7ef379ec27b75568aacc219aaa0`):** To test whether full-sequence conditioning fixes the 2-token DiT cliff and whether block-diffusion bidirectional attention (`summerAIO/Diffusion-Inkling-2-mini`, Apache-2.0, rev `a9a1e968000bd85233aa2237b7423e5c0edba0cd`, built on `DiCALM`, `arXiv:2611.33919`, over `thinkingmachines/Inkling-2-Mini`) preserves Zone-2 manifold alignment, we extracted the exact unmerged `r = 16` BF16 `Delta_q_proj` + FP32 `future_taps` cartridge (`5.17 MiB` 24L / `2.58 MiB` `L0..L11`; `669/669` non-target LM tensors exact `0.0` diff: `621` dense + `40` NVFP4 `L0..L19` + `8` MXFP8 `L20..L23`; Paper 3 details `H_D1`/`H_D2` and why Stage B stays strictly `CLOSED`) and projected all `T` token positions `h_0..h_{T-1}` through physically `50%`-cleaved `Inkling L0..L11` (`12.231 GB` BF16 expert weights, `0.0` parity drift) into `MiniMax-H3`:

- **`H_D1` Zone-2 rotation (`FAIL`):** Toggling full-prompt bidirectional attention (`ACTIVE=0`, measured on the `r = 16` BF16 cartridge whose `H_D2` mean logit cosine is `0.998954`) rotates Zone-2 CKA by `-0.1695` relative to causal stock `Inkling` (`0.9999999` causal -> `0.8305` bidir mean pool, `0.7898` canonical / `0.7884` `no_pos0` vs `Qwen3.5-4B` [Inkling has no BOS token], `0.7908` vs `Ergo 1.1T` deflated; `last_token`: `0.7545 / 0.7426 / 0.7360`), proving bidirectional weights cannot be permanently merged without breaking causal Platonic alignment.
- **`H_D4` Full-sequence DiT resolution (`PASS` — coarse semantic/topic recovery, not photographic parity):** Switching from 2-token summary (`0.0616`) to full-sequence `h_0..h_{T-1}` linear Ridge projection (`OOF R^2 = 0.3315`) on causal `ACTIVE=None` raises `SigLIP2 text_img` to **`0.1151`** (`vs_teacher_full = 0.6715`, clearing both the `0.0731` 2-token ceiling and `>= 0.11` gate, versus `0.1549` stock `Gemma-3 L50` teacher). This `R^2 = 0.3315` linear bridge achieves **coarse semantic and topic recovery over the broken `0.0616` 2-token arm**, not photographic or compositional parity with the stock encoder: annotated visual inspection of `contact_sheet_1107_hd4.png` (built unmodified from the sealed `1024×1024` renders in `rendered_pngs_1107_hd4/`) shows coarse topic/scene transfer on `id=196` (slot-car track, `0.1408`), `id=199` (WWII anti-aircraft director, `0.1436`), and `id=210` (Caisteal Maol coastal ruins, `0.1300`), explicit **style or subject drift** on `id=203` (`0.0991`, rendering `"little Tuscany"` hillsides instead of the teacher's wine bottles), `id=218` (`0.1406`, eagle ray rendered as illustration/diagram instead of specimen photo), `id=224` (`0.1185`, real rock outcrop/ridge instead of textbook fold diagram), and `id=237` (`0.1462`, road steam traction engine / red industrial silos instead of rail locomotive), and a **total entity miss** on `id=202` (`0.0022` causal / `0.0085` bidir, rendering North American habitat hills without the striped skunk). Across `N = 8`, the `+0.0051` margin above `0.11` carries sample `SE = 0.0171` (`SD = 0.0483`) driven by `id=202`; excluding `id=202`, the remaining `7/8` anchors average **`0.1313`** (`SE = 0.0065`, range `0.0991..0.1462`). Full-sequence bidirectional mode (`ACTIVE=0`, `0.0962`, OOF `R^2 = 0.2915`, delta `-0.0189`) trails causal mode overall — while still beating `2tok_causal` (`0.0616`) and beating causal on `id=210` (`0.1449`) and `id=224` (`0.1311`) — reflecting both causal-target geometry (`Gemma-3 L50`) and train-vs-inference position mismatch (`FullSeqRidgeBridge` fits on `last_token` `t = T-1` pairs and applies uniformly across interior tokens `t < T-1` that attend forward under `ACTIVE=0`).

![H_D4 Full-Sequence Conditioning Contact Sheet — Coarse Semantic/Topic Recovery via R²=0.3315 Linear Bridge (Cleaved Inkling L0..L11 Causal 0.1151 vs Bidir 0.0962 vs Broken 2-Token 0.0616 vs Teacher 0.1549; not photographic parity — shows style/subject drift on id=203/218/224/237 and entity miss on id=202)](./figures/contact_sheet_1107_hd4.png)

---

## 5. Independent Reproduction Protocol

All files staged in this pre-release repository (`README.md`, `NULLS_AND_FALSIFICATIONS_LOG.md`, Papers 1–3, `pre_registered_predictions_ergo_1t.json`, and `figures/`) verify via `sha256sum -c SHA256SUMS.txt`. Companion benchmark archives and scripts (referenced by SHA-256 below and scheduled for synchronized release) reproduce the CPU unit suites without GPU access:

- `anchors_1655.json`: `sha256: 5bc34c8058a8b9beec08614a9de16d9688e2123d7f2077ccb6e857082be4bce3`
- `manifold_math_1655.py` (patched `+1/n` LOOCV): `sha256: 4cabab56ef3867924a38754f4cb3931092b0ec61acb64d49fd6dfc65032586b2`
- `canonical_hub_anchor_states_1655.npz`: `sha256: 8f0ed79f4c412a6fcde23dc84d07c052ddfcd8b339825bf5b6e983c1ea766903`
- `census_summary_10family.json`: `sha256: c1bede758672dc704c3dddc40cad35ce6aa0ff1a097323d3cb4fc78387d143a5`
- `llama405b_1791_results.json`: `sha256: a561515af0f7cd58c2139ed12506f7545c40e61ceea649e25ae4a8b15c62bd31`
- `pre_registered_predictions_ergo_1t.json` (in this folder): `sha256: 28f9ed33bc8f8278438543450a9e6f39f566683eea3aed95279f0214572722ec`
- `PRE_REGISTERED_PREDICTIONS_KIMI_1105.json`: `sha256: 33ea1472d2bb83b9ea2134998574ef07dcb8886f4b6cde9867e95be9e32d2993`
- `PRE_REGISTERED_DIFFUSION_BRIDGE_1107.json`: `sha256: 87b010b4b20a9974c2556f19b60f086a8698c7ef379ec27b75568aacc219aaa0`
- `figures/contact_sheet_main_1101.png` (diagnostic failure): `sha256: 8634054f0f5966c2fe21c6e830eab9f40e6a0f027c0190f74c4b91147cb93aa9`
- `figures/contact_sheet_case2_1101.png` (diagnostic failure): `sha256: 9ef8481a4e0f3515f2d3b165c1f94bf19f782de08d00e857337c39c23f78e36e`
- `figures/contact_sheet_1107_hd4.png` (annotated full-seq DiT contact sheet from unmodified sealed `rendered_pngs_1107_hd4/` PNGs): `sha256: 1fe3b5a9d89eab2c8d689503d54e295461d28e2be254f1fa806151cc58a69d7f`

```sh
sha256sum -c SHA256SUMS.txt
# Once companion scripts are downloaded:
python3 -B -m unittest -v test_manifold_math_1655.py   # 10/10 CPU checks (+1/n d>n LOOCV parity)
python3 -B -m unittest -v test_llama405b_1791.py       # 7/7 CPU NumPy checks; 12/12 on PyTorch/GPU host
python3 -B -m unittest -v test_diffusion_cartridge_1107.py  # 12/12 CPU dual-mode cartridge checks
```

---

## 6. References

- **DiCALM** (2026). Block-Diffusion Adaptation for Autoregressive Language Models. `arXiv:2611.33919`.
- **Forman, R.** (2003). Bochner's Method for Cell Complexes and Combinatorial Ricci Curvature. *Discrete & Computational Geometry*, 29(3):323–374.
- **Huh, M., Cheung, B., Wang, T., & Isola, P.** (2024). The Platonic Representation Hypothesis. `arXiv:2405.07987`.
- **Kornblith, S., Norouzi, M., Lee, H., & Hinton, G.** (2019). Similarity of Neural Network Representations Revisited. *ICML 2019*, `arXiv:1905.00414`.
- **Lysios Research** (2026). *Lexotomy: Mechanistic Laws, Row-Grafting, and Adversarial Limits of Vocab Surgery Across Embedding ($W_E$), Unembedding ($W_U$), and Mid-Layer MLP Weights*. `OBLITERATUS`, `https://github.com/elder-plinius/OBLITERATUS` (`paper/lexotomy/README.md`, `paper/lexotomy/paper.pdf`).
- **Moonshot AI** (2025–2026). *Kimi-Linear-48B-A3B* (`moonshotai/Kimi-Linear-48B-A3B-{Base,Instruct}`), *Kimi-K2.5* (`moonshotai/Kimi-K2.5`), and *Kimi-K3* (`moonshotai/Kimi-K3`, rev `0352df43ab9ad7b90c37b473adbcdda2d4a7a66b`).
- **Moschella, L., Maiorca, V., Fumero, M., Norelli, A., Locatello, F., & Rodolà, E.** (2023). Relative representations enable zero-shot latent space communication. *ICLR 2023*, `arXiv:2209.15430`.
- **Poli, M., & Thomas, A. W.** (2026). Geometric imprinting in pretraining. *Radical Numerics* (Nov 26, 2026), `https://www.radicalnumerics.ai/blog/geometric-imprinting-pretraining`.
- **Roy, O., & Vetterli, M.** (2007). The Effective Rank: A Measure of Effective Dimensionality. *15th European Signal Processing Conference (EUSIPCO 2007)*.
- **Samal, A., Sreejith, R. P., Gu, J., Liu, S., Saucan, E., & Jost, J.** (2018). Comparative analysis of two discretizations of Ricci curvature for complex networks. *Scientific Reports*, 8:8650.
- **Schönemann, P. H.** (1966). A generalized solution of the orthogonal Procrustes problem. *Psychometrika*, 31(1):1–10.
- **summerAIO** (2026). *Diffusion-Inkling-2-mini* (Apache-2.0 unmerged `q_proj` LoRA + `future_taps` block-diffusion adaptation of `thinkingmachines/Inkling-2-Mini`), `https://huggingface.co/summerAIO/Diffusion-Inkling-2-mini` (rev `a9a1e968000bd85233aa2237b7423e5c0edba0cd`).
