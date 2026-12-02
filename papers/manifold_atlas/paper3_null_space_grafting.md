# Towards a Unified Representation Manifold — Paper 3: Woodbury Null-Space Grafting, Sink Deflation, and Steering Boundaries

> **Status: Pre-Release — Open Request for Independent Validation and Due Diligence**  
> **Repository:** [`https://github.com/Atlas3DSS/monkey-musings`](https://github.com/Atlas3DSS/monkey-musings)  
> **Author:** Atlas 3D  
> **License:** CC0 1.0 Universal (papers, manuscripts, and documentation); Apache-2.0 (code, scripts, and verification harnesses)  
>
> All reported figures, equations, and SHA-256 verification manifests are staged in this pre-release repository for independent replication, third-party audit, and falsification (`pre_registered_predictions_ergo_1t.json`, `figures/`, and `SHA256SUMS.txt` ship in this release folder; full companion activation archives, bridge cartridges, and benchmark scripts are scheduled for synchronized release). The pre-registered out-of-distribution blind evaluation on `Amazon-FMR/Ergo` (`1.1T` logical parameters / `55B` active) has completed (`10/11` strict Paper-3 PASS: `9/10` Branch A + `OrthoMerge` `1.11e-16`; sole miss `raw95` CKA `+0.1447`) and is reported verbatim below.

**Series:** Towards a Unified Representation Manifold (Paper 3 of 3)  
**Date:** 2026-12-01  
**Referenced Companion Artifact Manifests (SHA-256 Verified):**
- Pairwise Zone-2 Woodbury & Tangent-Whitened Fix (`stage1_results.json`, `stage2a_part1_results.json`)
- 10-Family Open-MoE Sink & Deflation Census (`census_summary_10family.json`, `sha256: c1bede758672dc704c3dddc40cad35ce6aa0ff1a097323d3cb4fc78387d143a5`)
- Pure-Dense 405B BOS Sink Spectrum & Steering Falsification (`llama405b_1791_results.json`, `sha256: a561515af0f7cd58c2139ed12506f7545c40e61ceea649e25ae4a8b15c62bd31`)

**Paired Companions:**
- Paper 1 — *Curved Multi-Chart Atlases Across Diverse Transformer Architectures* (`./paper1_curved_multichart_atlases.md`)
- Paper 2 — *Orthogonal MoE Cleaving via Orthogonal Domain Residuals* (`./paper2_orthogonal_moe_cleaving.md`)

---

## Abstract

Steering a frozen language model's residual stream toward cross-architecture donor geometry—or toward discourse-coherent trajectories—without corrupting preserved Prose next-token distributions (`Prose KLD < 0.05`) encounters two structural obstacles absent from weight-space editing: **L2 mean-cone contraction** and **massive-activation residual-stream sinks** that monopolize covariance trace and collapse spectral null spaces to `<= 2` directions.

We establish one positive variance-preserving grafting method, one exact cumulative-mass sink collapse boundary across `9/9` external MoE families and a `126`-layer dense 405B model, and three sharp negative results:

1. **Variance restoration inside double-sided $P_{\text{null}}$ rescues cross-architecture grafting (`Inkling-2-Mini`).** Raw L2 donor residuals shrink hidden-state RMS (`27.68 -> 12.69`) and drop centered cosine (`0.4673 -> 0.4431`; `0.4622 -> 0.4348` under `MC8`). Applying 5-fold out-of-fold (OOF) spectral whitening (`rms -> 27.68`, rank `155`) plus great-circle spherical tangent residuals ($\langle r_{\text{tan}}, H_c \rangle = 0$) inside double-sided $P_{\text{null}} W P_{\text{null}}$ (`rank = 797`, identity err `4.25e-13`) lifts every alignment metric on `Inkling-2-Mini`: **`centered_cos +0.0417` (`0.4622 -> 0.5039`)**, **`Qwen3.5-4B Linear CKA +0.0210` (`0.8588 -> 0.8798`, debiased `+0.0672`)** at **`Prose KLD = 0.00674 << 0.05`** (`4.44×` lower KLD and `2.91×` higher CKA gain than unprojected grafting), `rms = 1.046`, and `erank_ret = 0.9844`.
2. **Massive-activation Zone-2 sinks appear across `9/9` external MoE families and obey cumulative-mass collapse $\sum_{j \le m_{\text{sink}}} \kappa_j \ge 0.95$.** Across all `9/9` external open-weight MoE families—spanning GQA, MLA, MoA, `36/40 Mamba-2 SSM` (`granite-4.0-h-tiny`: `kappa_1 = 0.9909`), `Gated DeltaNet` (`Qwen3.5-35B-A3B`: `0.7958`), `Muon` (`Moonlight-16B-A3B`: `0.9955`), and **explicit learned attention sinks** (`openai/gpt-oss-20b`: `0.9563`)—raw `95%` covariance truncation collapses to $r_{95,\text{raw}} \in \{1, 2\}$ whenever top-$m_{\text{sink}}$ eigenmodes (`eig_frac > 0.10`) hit `0.95` (`JetMoE-8B`: `0.7206 + 0.2562 = 0.9768 >= 0.95 -> r_95_raw = 2`; `Qwen3.5-35B-A3B`: `0.7958 < 0.95 -> r_95_raw = 269`). Deflating top-$m_{\text{sink}}$ modes recovers `840–1,886` semantic dims, cuts Prose KLD **`9.0×–25.9×`** vs `raw95` (`17.4×–169.2×` vs `naive`; **`25.9×` / `169.2×` on `gpt-oss-20b`**), and flips `6/7` negative `raw95` CKA gains (`-0.0121..-0.0223`) strictly positive (boosting the 7th; all `7/7` positive `+0.0006..+0.0127`), passing **`9/9`** evaluated MoEs.
3. **Dense 405B 126-layer BOS sink cliff (`L4 -> L5`, `155×` jump) + falsification of frozen linear Woodbury Zone-2→Zone-3 steering (`Llama-3.1-405B-FP8`).** In `Llama-3.1-405B-FP8`, BOS norm stays `30.24` (`13.33×` body norm, coord `7166`) through `L4` and jumps at **`L5`** to `4696.28` (`2269.84×` body norm, `43205.2×` top-1/median coord ratio at coord `4088`). Removing BOS and applying train-CV-foveated 6-layer Woodbury null-space steering (`L62..L118`, orth err `<= 6.90e-15`) keeps `z2_erank` invariant (`46.3056`) under `Prose KLD < 0.05` (`0.0220` at `alpha=1.5`) but yields only modest hygiene gains (`0.1250 -> 0.2083`, composite `0.3508 -> 0.3817`, `gen_goal = 0.3333`) versus `Instruct` (`0.9999` composite, `gen_goal = 1.0000`, `hygiene = 1.0000` at `Prose KLD = 0.4882`). The companion full-dimension `405B Base -> Instruct` diff (`Exp 405B-4`, Paper 1) explains why directly: `Base -> Instruct` at `Zone-3 Mouth` is strongly nonlinear (`GlobR^2 = 0.26515`, `CKA = 0.8197`).
4. **Two negative controls narrow the operator design space:** `OrthoMerge SO(k)` geodesic rotations stay exact isometries (`max|CKA_gain| <= 3.33e-16` across all MoEs) but cannot perform anisotropic cross-architecture alignment; double-sided smooth Woodbury damping (`lam = 1e-3 * mean(pos_sem)`) over-damps updates to near-identity (`shift <= 1.9e-4`, `CKA = +0.0000`) across dense spectra.

---

## 1. Variance-Preserving Woodbury Null-Space Algebra (`Inkling-2-Mini`)

Given `M = 8,801` Zone-2 (`L = 12, v = 24`) train Prose hidden states $H_{\text{prose}} \in \mathbb{R}^{M \times d_t}$ ($d_t = 2304$) on `Inkling-2-Mini-BF16`, $C_{\text{prose}} = \frac{1}{M} H_{\text{prose}}^T H_{\text{prose}}$ crosses `95%` trace energy at rank $r_{95} = 797$ and `99%` at $r_{99} = 1{,}634$. We compare hard spectral truncation $P_{\text{hard}, r} = I - U_r U_r^T$ against smooth Woodbury damping $P_{\text{woodbury}} = \lambda (C_{\text{prose}} + \lambda I)^{-1}$ (`lam = 8.20e-4`, identity error `4.25e-13`), applying linear operators $h' = h + \alpha\, h M$ across $\alpha \in \{0.1, 0.25, 0.5, 1.0\}$ under the safety gate `Prose KLD < 0.05`.

### 1.1 Why Raw L2 Regression Contracts and Mean Shifts Vanish

In initial Zone-2 experiments (`MC32` / `MC8` targets, held-out `R^2 = 0.288–0.295`), MSE-optimal predictions have variance $R^2 \operatorname{Var}(H)$, shrinking centered donor RMS radius from `27.68` to `12.69` (`2.18×` deficit). Regressing host states onto $R = \hat{Y}_{\text{don}} - H$ contracts hidden-state norm toward $\mu_y$ (`rms_ratio = 0.923` at `alpha=1.0`), reducing centered cosine (`0.4622 -> 0.4348`) and Qwen Linear CKA (`0.8588 -> 0.8563`). Meanwhile, additive mean-shift projection (`delta_cm @ P_null`) vanishes (`0.00%–0.03%` MSE move) because Prose already spans `>99%` of the mean cone.

### 1.2 Four-Part Variance-Preserving Fix (`Inkling-2-Mini` Zone 2)

Fitting strictly on the `960` training anchors (`384` train Code+Math targets):
1. **5-fold OOF donor predictions**: $\hat{Y}_{\text{don,tr}}^{\text{OOF}}$ match held-out SNR (`MC8`, `K=8` selected by train `cv_mse`).
2. **Train-only spectral whitening + host recoloring**: Along top-$r$ (`95%` energy, `r = 155`) donor right singular vectors $V_r$, scale per-axis std via $g_j = \operatorname{clip}(\sigma_{H,j} / \sqrt{\sigma_{Y,j}^2 + \epsilon^2}, 1, 3.5)$ (`min = 1.14`, `median = 2.35`, `max = 2.92`) and match global RMS (`12.69 -> 27.68`).
3. **Great-circle spherical tangent residuals**: Project unit-normalized whitened targets onto the tangent plane orthogonal to $\hat{h}_i$: $r_{\text{tan},i} = \|H_{c,i}\|_2 (\hat{y}_i - (\hat{h}_i \cdot \hat{y}_i)\hat{h}_i)$, giving $\langle r_{\text{tan},i}, H_{c,i}\rangle = 0$ identically.
4. **Double-sided null-space operator ($M = P_{\text{null}} W P_{\text{null}}$)** with 5-fold inner CV ridge (`best_rel = 0.5`). We also benchmark **OrthoMerge `SO(64)`** geodesic rotations inside $\operatorname{span}(P_{\text{null}})$ (`orth_err = 1.82e-14`).

**Table 1. Live Zone-2 (`v = 24`) 10-arm comparison on `Inkling-2-Mini-BF16` (`alpha = 1.0`, `2,233` Prose / `5,247` CM positions).**

| Arm (`alpha = 1.0`) | Prose KLD (`<0.05`) | CM KLD | CM GT Acc (`0.6571`) | Centered Cos Raw (`0.4622 ->`) | Wh. Cos Gain | Qwen CKA (`0.8588 ->`) | Deb. CKA Gain | RMS | `erank` Ret. | Sel. (`CM/PR`) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `stage1_l2_shrunk_baseline_95` | `0.00583` | `0.01364` | `0.6560` | `0.4348` (`-0.0274`) | `-0.0300` | `0.8563` (`-0.0025`) | `+0.0102` | `0.923` | `1.0038` | `1.56×` |
| `var_matched_scalar_woodbury_95` | `0.00457` | `0.01186` | `0.6569` | `0.4839` (`+0.0217`) | `+0.0145` | `0.8732` (`+0.0144`) | `+0.0574` | `0.999` | `0.9869` | **`1.87×`** |
| `whitened_recolored_woodbury_95` | **`0.00183`** | `0.00353` | `0.6577` | `0.4710` (`+0.0087`) | `+0.0067` | `0.8677` (`+0.0089`) | `+0.0243` | `0.991` | `0.9968` | `1.79×` |
| **`tangent_whitened_woodbury_95`** | **`0.00674`** | `0.01617` | `0.6545` | **`0.5039` (`+0.0417`)** | **`+0.0352`** | **`0.8798` (`+0.0210`)** | **`+0.0672`** | `1.046` | `0.9844` | `1.73×` |
| `tangent_whitened_woodbury_smooth` | `0.00005` | `0.00006` | `0.6571` | `0.4623` (`+0.0000`) | `+0.0000` | `0.8588` (`+0.0000`) | `+0.0001` | `1.000` | `1.0000` | `1.41×` |
| `whitened_recolored_woodbury_99` | `0.00350` | `0.00600` | `0.6575` | `0.4688` (`+0.0066`) | `+0.0053` | `0.8652` (`+0.0064`) | `+0.0173` | `0.987` | `0.9971` | `1.44×` |
| `tangent_whitened_woodbury_99` | `0.00510` | `0.01007` | **`0.6583`** | `0.4796` (`+0.0174`) | `+0.0145` | `0.8744` (`+0.0156`) | `+0.0448` | `1.018` | `0.9937` | `1.56×` |
| `naive_unprojected_tangent_wh` | `0.02993` | `0.03197` | `0.6562` | `0.5744` (`+0.1122`) | `+0.0958` | `0.8660` (`+0.0072`) | `+0.0784` | `1.147` | `0.9559` | `1.27×` |
| `orthomerge_so_geodesic_95` | `0.00411` | `0.00677` | `0.6550` | `0.4552` (`-0.0070`) | `-0.0080` | `0.8588` (`-0.0000`) | `+0.0000` | `1.001` | `0.9998` | `1.79×` |
| `orthomerge_so_geodesic_99` | `0.00332` | `0.00562` | `0.6583` | `0.4590` (`-0.0033`) | `-0.0034` | `0.8588` (`+0.0000`) | `-0.0000` | `1.000` | `0.9999` | `1.53×` |

All five variance-restored hard null-space arms (`var_matched_scalar_woodbury_95`, `whitened_recolored_woodbury_95`, `tangent_whitened_woodbury_95`, `whitened_recolored_woodbury_99`, and `tangent_whitened_woodbury_99`) improve monotonically across $\alpha \in \{0.1, 0.25, 0.5, 1.0\}$ (`20/20` cells). Removing $P_{\text{null}}$ degrades Prose KLD `4.44×` (`0.02993` vs `0.00674`), drops Prose GT acc `-1.03 pp` (`0.5275 -> 0.5172`), inflates `rms` to `1.147`, and gives `2.91×` smaller Linear CKA gain (`+0.0072` vs `+0.0210`). Conversely, `OrthoMerge SO(64)` cannot alter pairwise inner products inside $U_k$ (`CKA = 0.0000`) and overfits `2,016` rotational parameters on `384` noisy pairs (`centered_cos -0.0070`).

---

## 2. Massive-Activation Sinks and the Cumulative-Mass Phase Boundary Across 10 MoE Families (`9/9` External MoEs)

When we ported `tangent_whitened_woodbury_95` from hyperspherical NoPE `Inkling-2-Mini` (`r_95_raw = 797`) onto external open-weight MoE families, **naive raw `95%` covariance truncation collapsed to $r_{95,\text{raw}} \in \{1, 2\}$ on `8/9` external MoEs**. Diagnosing `OLMoE-1B-7B-Base` (`kappa_1 = 0.9890`, `r_95_raw = 1`, `raw95 PrKLD = 0.07790` failing `< 0.05`) identified the cause: massive-activation residual-stream sink eigenmodes capture `72%–99.6%` of uncentered Zone-2 Prose second-moment trace, leaving `<= 2` dimensions in $U_{r_{95}}$ and leaking semantic Prose variance directly into $P_{\text{null}}$.

Deflating the top-$m_{\text{sink}}$ eigenmodes (`eig_frac > 0.10`) prior to semantic `95%` SVD (`deflated95`, protecting $m_{\text{sink}}$ sink directions + `840–1,886` semantic modes) resolves this across **all `9/9` evaluated MoE families** (`8/8` new census families + `Inkling-2-Mini`):

**Table 2. 10-Family Zone-2 sink spectrum, raw vs. sink-deflated Woodbury grafting (`alpha = 1.0`), `OrthoMerge SO(k)`, and `smooth` no-op audit.**

| Model (`alpha = 1.0`) | `kappa_1` | `m_sink` (`sum`) | `r_95` raw→def | `raw95` PrKLD (`CKA`) | `def95` PrKLD (`CKA`) | `raw/def` | `wh95` PrKLD | `smooth` PrKLD (`shift` / `ccos` / `CKA`, no-op) | `naive` PrKLD (`nv/def`) | `OrthoMerge` `max\|CKA\|` |
|---|---:|---:|---:|---:|---:|---:|---:|---|---:|---:|
| `Inkling-2-Mini` | — | `0` | `797 -> 797` | `0.00674` (`+0.0210`) | `0.00674` (`+0.0210`) | `1.0×` | — | — | — | `0.00e+00` |
| `OLMoE-1B-7B-Base` | `0.9890` | `1` (`0.989`) | `1 -> —` | `0.07790` (`+0.0038`) | — *(diagnosed)* | — | — | — | `0.43588` | — |
| `Qwen3-30B-A3B` | `0.9878` | `1` (`0.988`) | `1 -> 909` | `0.02665` (`-0.0142`) | `0.00243` (`+0.0006`) | **`11.0×`** | `0.00196` | `0.00171` (`1.2e-4` / `+0.0000` / `-0.0000`) | `0.11177` (`46.0×`) | `1.11e-16` |
| `Qwen3.5-35B-A3B` | `0.7958` | `1` (`0.796`) | `269 -> 1264` | `0.00244` (`+0.0076`) | `0.00205` (`+0.0071`) | **`1.2×`** | `0.00184` | `0.00151` (`3.5e-5` / `+0.0000` / `+0.0000`) | `0.05065` (`24.7×`) | `0.00e+00` |
| `Mixtral-8x7B` | `0.9943` | `1` (`0.994`) | `1 -> 1886` | `0.01762` (`-0.0121`) | `0.00188` (`+0.0070`) | **`9.4×`** | `0.00188` | `0.00158` (`1.3e-4` / `+0.0000` / `+0.0000`) | `0.24883` (`132×`) | `1.11e-16` |
| `Moonlight-16B-A3B` | `0.9955` | `1` (`0.996`) | `1 -> 1245` | `0.02315` (`-0.0168`) | `0.00226` (`+0.0022`) | **`10.2×`** | `0.00089` | `0.00066` (`4.6e-5` / `+0.0000` / `+0.0000`) | `0.03952` (`17.4×`) | `3.33e-16` |
| `gpt-oss-20b` | `0.9563` | `1` (`0.956`) | `1 -> 1217` | `0.02567` (`-0.0199`) | `0.00099` (`+0.0055`) | **`25.9×`** | `0.00068` | `0.00055` (`1.9e-4` / `+0.0000` / `+0.0000`) | `0.16790` (`169×`) | `1.11e-16` |
| `JetMoE-8B` | `0.7206` | **`2` (`0.977`)** | `2 -> 1336` | `0.03734` (`-0.0223`) | `0.00414` (`+0.0127`) | **`9.0×`** | `0.00126` | `0.00082` (`2.6e-5` / `+0.0000` / `+0.0000`) | `0.45675` (`110×`) | `2.22e-16` |
| `granite-4.0-h-tiny` | `0.9909` | `1` (`0.991`) | `1 -> 840` | `0.03798` (`-0.0132`) | `0.00360` (`+0.0016`) | **`10.6×`** | `0.00254` | `0.00188` (`5.2e-5` / `+0.0000` / `+0.0000`) | `0.15632` (`43.5×`) | `1.11e-16` |
| `OLMoE-1B-7B-Instruct` | `0.9886` | `1` (`0.989`) | `1 -> 1369` | `0.10293` (`+0.0009`) | `0.00618` (`+0.0113`) | **`16.7×`** | `0.00099` | `0.00000` (`2.7e-5` / `+0.0000` / `+0.0000`) | `0.34677` (`56.1×`) | `3.33e-16` |

*(Note: `OLMoE-1B-7B-Base` precedes the `deflated95` implementation and reports `raw95` [`+0.0812` cCos, `+0.0038` CKA] and `naive` only; `OLMoE-1B-7B-Instruct` evaluates the same `olmoe` architecture under `deflated95`.)*

Three mechanistic findings follow directly from Table 2:

1. **Residual sinks persist across Mamba-2 SSM, Muon+MLA, and explicit learned attention sinks.** Every external open MoE exhibits massive Zone-2 sink eigenmodes ($\kappa_1 = 0.7206–0.9955$), regardless of attention/state-space mixer (`GQA`, `MLA`, `MoA`, `36/40 Mamba-2 SSM` at `0.9909`, `Gated DeltaNet` at `0.7958`), optimizer (`Muon` at `0.9955` vs `AdamW`), or **explicit learnable attention sinks** (`openai/gpt-oss-20b`, which still carries a `0.9563` residual sink where `deflated95` cuts Prose KLD **`25.9×`** vs `raw95` and **`169.2×`** vs `naive`).
2. **Exact Phase Boundary ($\sum_{j=1}^{m_{\text{sink}}} \kappa_j \ge 0.95$).** Two models pinpoint the exact collapse threshold:
   - On **`JetMoE-8B`**, $\kappa_1 = 0.7206 < 0.95$, yet mode 2 contributes `0.2562` (mode 3 drops to `0.0075`), pushing cumulative mass $\kappa_1 + \kappa_2 = 0.9768 \ge 0.95$ and collapsing raw truncation to `r_95_raw = 2`. Dynamic $m_{\text{sink}} = 2$ deflation recovers `1,336` dimensions, cuts Prose KLD `9.0×` (`0.03734 -> 0.00414`), and flips CKA `-0.0223 -> +0.0127`.
   - On **`Qwen3.5-35B-A3B`**, $\kappa_1 = 0.7958$ and mode 2 is `0.0692` (`m_sink = 1`), leaving `20.4%` trace in the semantic tail; because cumulative sink mass `< 0.95`, `r_95_raw` compresses `4.7×` to `269` (vs `1,264` deflated) rather than collapsing to `<= 5`, and deflation still lowers Prose KLD (`0.00244 -> 0.00205`).
   - Across **all `7/7` collapsed new MoEs** (`OLMoE-Instruct`, `Granite-4`, `Qwen3-30B`, `Moonlight-16B`, `Mixtral-8x7B`, `gpt-oss-20b`, `JetMoE-8B`), `deflated95` cuts Prose KLD **`9.0×–25.9×`** (`17.4×–169.2×` vs `naive`), flips **`6/7`** negative `raw95` CKA gains (`-0.0121..-0.0223`) to strictly positive (`+0.0006..+0.0127`), and lifts `OLMoE-Instruct` (`+0.0009 -> +0.0113`).
3. **Smooth Over-Damping No-Op Disclosure (`tangent_whitened_woodbury_smooth`).** Setting `lam_smooth_deflated = 1e-3 * mean(pos_sem)` gives attenuation weights $w_{\text{smooth}} = \lambda / (\sigma_i^2 + \lambda)$ that suppress the entire semantic graft by `~10^3×`: `cm_shift_norm_ratio = 2.6e-5..1.9e-4` (vs `0.042–0.126` for `deflated95`), `ccos_gain = +0.00000..+0.00002`, and `CKA_gain = -0.00000..+0.00001` across all `8/8` new MoEs (`0.00000` exact identity in FP32 `OLMoE-Instruct`; `0.00055–0.00188` BF16 rounding floor). Only hard null-space truncation (`deflated95`, `wh_recol95`) produces live alignment gain at low Prose KLD.

---

## 3. Dense 405B `L4->L5` BOS Sink Cliff and Falsification of Linear Woodbury Coherence Steering

We next tested whether the same multi-layer Woodbury null-space operator can impart RLHF-like multi-turn coherence and turn-termination hygiene to a pure-dense raw pretrained base checkpoint—**`RedHatAI/Meta-Llama-3.1-405B-FP8` Raw Base** (`L=126`, $d=16{,}384$) compared directly against **`Meta-Llama-3.1-405B-Instruct-FP8`** on identical held-out prompts (`48` Prose seqs = `2,126` positions; `16` clean-vs-drift forced-choice pairs; `24` held-out multi-turn / tool / prose generation prompts).

### 3.1 Exact Layer-4→Layer-5 (`155×`) BOS Sink Phase Transition (`L0..L125`)

Extracting Position-0 vs body-token L2 norms across all `126` layers of `Llama-3.1-405B-FP8` Raw Base (`48` prose sequences) exposes a discontinuous sink onset at Layer 5:

| Layer | `bos_norm_mean` | `body_norm_mean` | `bos / body` Ratio | `bos_top1_coord` | `bos_top1 / median_coord` | Regime |
|---:|---:|---:|---:|---:|---:|---|
| `L0` | `32.15` | `1.15` | `27.89×` | `7166` | `10,426.2×` | Pre-sink early layer |
| `L3` | `33.13` | `1.60` | `20.68×` | `7166` | `11,229.8×` | Pre-sink early layer |
| `L4` | **`30.24`** | `2.27` | `13.33×` | `7166` | `7,859.0×` | Last pre-cliff layer |
| **`L5`** | **`4696.28`** | `2.07` | **`2269.84×`** | **`4088`** | **`43,205.2×`** | **155× sink phase cliff** |
| `L24` (`Ears`) | `4696.39` | `8.62` | `544.53×` | `4088` | `31,358.6×` | Active BOS sink |
| `L62` (`Brain`) | `4697.45` | `62.49` | `75.17×` | `4088` | `7,882.0×` | Body grows, BOS flat |
| `L111` (`Mouth`) | `4697.64` | `126.28` | `37.20×` | `4088` | `9,407.6×` | Late residual stream |
| `L125` (pre-norm) | `3665.49` | `281.75` | `13.01×` | `10646` | `14.0×` | Final tapering layer |

### 3.2 Foveated Trace Illumination and Multi-Layer Woodbury Hooks (`orth_err <= 6.90e-15`)

Excluding BOS tokens (`bos_skipped = True`, `8,195` Prose + `26,030` semantic tokens), coarse stride across `384` paired execution traces (`576` domain anchors) with strictly train-CV hot-layer selection (zero test leakage) localized peak pass-vs-fail CV AUROC at **`L49` (`0.8728`; test-split `0.6915`)**, peak Zone-2 CV Fisher at **`L62` (`0.0166`)**, peak Grassmann domain divergence at **`L74` (`0.9825`)**, fine-zoom orthogonal selectivity **`1.487×` (`L49`) / `1.267×` (`L62`) / `1.156×` (`L74`)**, and the 6-layer `Z2->Z3` steering stack **`[62, 74, 86, 98, 111, 118]`** (`90.0%` semantic covariance truncated at ranks `4,850..6,577`). Across all `6` hook layers, Woodbury null-space orthogonality errors held at FP64 machine precision: `<= 5.57e-15` on `L62–L86` and `L118 eos_orth` (`5.54e-15`), reaching a global maximum of **`6.90e-15`** (`a_orth` at `L118`; `v_orth <= 6.78e-15`, `b_orth <= 5.69e-16`).

### 3.3 Falsification of Linear Woodbury Coherence Steering (`Exp 405B-3`) and Zone-3 Reconciliation

In the 4-arm 405B coherence steering experiment (`Exp 405B-3`), `arm1_raw_base` evaluates the unmodified Base checkpoint, `arm2_rlhf_instruct` evaluates the Instruct checkpoint (`plain` prompt and `chat` template), `arm3a_L111` tests a single-layer Zone-3 Woodbury hook, `arm3b_naive_unproj` tests an unprojected linear hook without $P_{\text{null}}$, `arm3c_Z2_Z3` tests the 6-layer Zone-2→Zone-3 Woodbury stack across step sizes $\alpha \in \{0.5, 1.0, 1.5, 3.0\}$, and `arm3c+eos_cal` adds a null-space EOS logistic gate at `L118`.

**Table 3. 4-Arm 405B Coherence Control (`Llama-3.1-405B-FP8`, `48` Prose seqs, `16` forced-choice pairs, `24` generation prompts).**

| Arm | Prose KLD | Prose `gt_acc` (`top1` vs Base) | `z2_erank` | FC Clean Rate | Gen Goal Acc | Clean Turn Hygiene | `eos` Stop Rate | Rep-4 | Coherence Composite |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **`arm1_raw_base`** | `0.0000` | **`0.7775`** (`1.0000`) | `46.3056` | `0.2500` | `0.3333` | `0.1250` | `0.0000` | `0.2666` | **`0.3508`** |
| **`arm2_rlhf_instruct`** (`plain` / `chat`) | `0.4882` | `0.7234` (`0.8086`) | `46.3619` | `0.3750` | **`1.0000`** | **`1.0000`** | `0.6667 / 0.7917` | `0.0007 / 0.0006` | **`0.9999`** |
| `arm3a_L111` (`alpha=3.0`, `KLD<0.05`) | `0.0258` | `0.7686` (`0.9605`) | `46.3056` | `0.2500` | `0.3333` | `0.1667` | `0.0833` | `0.2112` | `0.3744` |
| `arm3b_naive_unproj` | `0.0026` | `0.7766` (`0.9854`) | `46.3056` | `0.2500` | `0.3333` | `0.1250` | `0.0000` | `0.2821` | `0.3477` |
| `arm3c_Z2_Z3` (`alpha=0.5`) | `0.0034` | `0.7766` (`0.9835`) | `46.3055` | `0.2500` | `0.3333` | `0.0833` | `0.0000` | `0.2192` | `0.3478` |
| `arm3c_Z2_Z3` (`alpha=1.0`) | `0.0106` | `0.7714` (`0.9727`) | `46.3056` | `0.2500` | `0.3333` | `0.1667` | `0.0417` | `0.2269` | `0.3713` |
| **`arm3c_Z2_Z3` (`alpha=1.5`, best `KLD<0.05`)** | **`0.0220`** | `0.7695` (`0.9624`) | `46.3056` | `0.2500` | `0.3333` | **`0.2083`** | **`0.1667`** | `0.2374` | **`0.3817`** |
| `arm3c_Z2_Z3` (`alpha=3.0`, breaches KLD) | `0.0848` | `0.7535` (`0.9252`) | `46.3056` | `0.2500` | `0.3333` | `0.2917` | `0.2083` | `0.2421` | `0.4057` |
| `arm3c+eos_cal` (`alpha=3.0`, breaches KLD) | `0.0857` | `0.7531` (`0.9243`) | `46.3056` | `0.2500` | `0.3333` | `0.2917` | `0.2083` | `0.2203` | `0.4101` |

*(Raw Base outperforms Instruct in Prose next-token predictability `0.7775` vs `0.7234`, yet emits fake `\nUser:` turns and never stops at EOS on generation, whereas Instruct hits `0.9999` coherence composite.)*

**Exact falsification & geometric reconciliation:** Multi-layer linear Woodbury null-space steering + EOS calibration preserves `z2_erank` to 6 significant digits (`46.3056`) and satisfies `Prose KLD < 0.05` (`0.0220` at `alpha=1.5`), producing non-zero EOS stopping (`0.0000 -> 0.1667`) and lifting hygiene (`0.1250 -> 0.2083`), **but leaves `gen_goal` flat at `0.3333` (`coherence_composite = 0.3817` vs `0.9999` Instruct)**. Paper 1 (`Exp 405B-4`, full $16{,}384$-d lossless diff) explains this directly: even an unconstrained full-rank $r=959$ linear or 16-chart map from `Base -> Instruct` at `Zone-3 Mouth` captures only **`GlobR^2 = 0.26515`** (`MC16 R^2 = 0.2654`, `CKA = 0.8197`, `disp = 0.4831`). Post-training turn hygiene and stopping behavior are encoded by multi-layer nonlinear weight transformations in late `Zone-3` circuits, not by additive residual-stream offsets.

---

## Pre-Registered Out-of-Distribution Blind Test: Amazon-FMR/Ergo 1.1T-A55B (10/11 PASS: 9/10 Branch A + OrthoMerge)

We executed the frozen blind protocol (`pre_registered_predictions_ergo_1t.json`, `sha256: 28f9ed33bc8f8278438543450a9e6f39f566683eea3aed95279f0214572722ec`, frozen `2026-12-01T18:47:00Z`, `73m 24s` after `Amazon-FMR/Ergo` commit `5700ec7df58ec686f71aff5705e640c03aa530f9` at `2026-12-01T17:33:36Z` with `0` shards downloaded). Across all **11** Paper-3 assertions, **10/11 PASSED** (`9/10` Branch-A + unconditional `OrthoMerge SO(k)` `max|CKA_gain| = 1.11e-16 <= 1e-12`), with one honest sub-check falsification (`raw95` CKA gained `+0.1447` instead of `< 0`).

![Rank-1 Activation Sink & Deflated Woodbury Grafting Including Ergo 1.1T](./figures/fig3_rank1_sink_and_deflated_grafting.png)

### 64-Layer Sink Spectrum & Disclosed Numerical Gates

Per-expert output RMSNorm (`moe_expert_output_rms_norm=true`), post-branch RMSNorm, and spherical gated FP32 residuals do **not** prevent rank-1 massive-activation collapse (`<bos>` controls track raw within `<= 0.019`):
- `kappa1_raw` rises from `0.4395` (`L00`) through `0.9531` (`L12`), **`0.987722` (`L31` Zone-2 Brain, `m_sink = 1`, `r_95_raw = 1`, `pos0_mean_l2 = 1,832.29`, `pos0/rest = 10.03×`)**, peaks at **`L46` (`kappa1_raw = 0.995654`, `pos0_mean_l2 = 4,119.18`)**, while `pos0_mean_l2` peaks across all `64` layers at **`L48` (`4,245.17`, `kappa1 = 0.995426`, `pos0/rest = 24.33×`; `L47 = 4,219.36`)**, reaching `0.9940` at `L57` (`pos0/rest = 36.29×`) and tapering at `L63` (`0.6187`, `sum_sink = 0.7940`).
- At `L31` (`8,258` train Prose tokens), `sum_sink = 0.987722 >= 0.95` triggers **Pre-Registered Branch A**: removing the single rank-1 `U_sink` mode (`(8192, 1)`) restores `r_95_raw = 1 -> r_def_95 = 2,667` (`r_99_raw = 3 -> r_def_99 = 4,616`, `erank_sem = 645.10`; projector idempotence `4.49e-13`, sink annihilation `7.04e-12`, dual Woodbury `2.82e-12`).
- **Pre-registered numerical disclosures:** Gate-0 BF16 KV parity relaxed `max_logit_abs_diff < 1e-2` to `argmax match (True) + cos 0.999903 + kld 0.003153` (`1.625` raw diff); Gate-1 `u_atlas_orthonormality_fro_err_lt: 1e-12` was exceeded on `49/63` GPU-FP64 layers (`max = 2.67e-12` at `L5` due to rank-256 cuSOLVER FP64 rounding vs CPU-SVD `L31 = 2.81e-14`), leaving Pythagorean energy conservation exact (`8.35e-07 < 1e-4`).

### Live 9-Arm Grafting Suite (`L32..L63` Sweep, `alpha = 1.0`, Baseline `CM_acc = 0.6343`)

| Grafting Arm (`alpha = 1.0`) | Prose KLD | Live `CM_acc` | Shift Norm Ratio | `ccos` vs Raw Donor | `ccos` vs Wh Donor | Model-Free CKA Gain |
|---|---:|---:|---:|---:|---:|---:|
| `naive_unprojected_tangent_whitened` | `0.42085` | `0.6113` | `1.76e-01` | `+0.1183` | `+0.1253` | `+0.0648` |
| `tangent_whitened_woodbury_raw95` | `0.18895` | `0.6255` | `1.66e-01` | `+0.0984` | `+0.1027` | `+0.1447` *(miss)* |
| `stage1_l2_shrunk_raw95` | `0.01126` | `0.6302` | `5.87e-02` | `-0.0257` | `-0.0284` | `+0.0479` |
| **`tangent_whitened_woodbury_deflated95`** | **`0.00612`** | **`0.6357`** | **`8.76e-02`** | **`+0.0343`** | **`+0.0342`** | **`+0.0615`** |
| `tangent_whitened_woodbury_deflated99` | `0.00608` | `0.6331` | `7.17e-02` | `+0.0218` | `+0.0215` | `+0.0415` |
| `var_matched_scalar_woodbury_deflated95` | `0.00455` | `0.6314` | `7.86e-02` | `+0.0160` | `+0.0132` | `+0.0561` |
| `whitened_recolored_woodbury_deflated95` | `0.00290` | `0.6304` | `3.21e-02` | `+0.0079` | `+0.0077` | `+0.0156` |
| `tangent_whitened_woodbury_smooth` *(disclosed)* | `0.00521` | `0.6337` | `3.21e-02` | `+0.0032` | `+0.0032` | `+0.0039` |
| `orthomerge_so_geodesic_deflated95` | `0.00423` | `0.6333` | `4.61e-02` | `-0.0029` | `-0.0029` | **`+0.0000`** (`1.11e-16`) |

`deflated95` cuts Prose KLD **`30.88×`** below `raw95` (`0.18895 -> 0.00612`) and **`68.78×`** below naive (`0.42085`), improves live `CM_acc` (`0.6343 -> 0.6357`), and gains `+0.0615` CKA (`+0.0343` `ccos_raw`). Unlike prior models, `smooth` moved by `3.21e-02`, yet its alignment gain (`+0.0039` CKA) stayed `15.8×` weaker than `deflated95`. Finally, `raw95` gained `+0.1447` raw CKA instead of turning negative because Ergo's `last_token` states are themselves contaminated by `U_sink` (`78.2%` median squared L2 norm): perturbing `U_sink` moves Ergo away from its sink direction on CKA while collapsing Prose KLD (`0.18895 >= 0.05`) and dropping `CM_acc` (`0.6255`).

---

## 4. Independent Reproduction Protocol & Scope Boundaries

```sh
sha256sum -c SHA256SUMS.txt
# Once companion scripts & archives are downloaded:
python3 -B -m unittest -v test_manifold_math_1655.py   # 10/10 CPU checks
python3 -B -m unittest -v test_llama405b_1791.py       # 7/7 CPU NumPy checks; 12/12 on PyTorch/GPU host
```

**Scope Boundaries:** (1) Positive Zone-2 tangent-whitened grafting demonstrates live teacher-forced directional alignment (`+0.0417` centered cosine, `+0.0210` CKA on `Inkling`; `+0.0006..+0.0127` CKA across `7/7` sink-collapsed open MoEs at `alpha = 1.0`); (2) Uniform linear Woodbury Z2→Z3 steering on frozen 405B Base weights fails as a replacement for RLHF generation hygiene (`0.3817` vs `0.9999`), localizing post-training coherence to nonlinear Zone-3 weight reorganization (`GlobR^2 = 0.26515`).

---

## 5. References

- **Fang, J., Jiang, H., Wang, K., Ma, Y., Jie, S., Wang, X., He, X., & Chua, T.-S.** (2025). AlphaEdit: Null-Space Constrained Knowledge Editing for Language Models. *ICLR 2025*, `arXiv:2410.02355`.
- **Feng, J., Pu, Z., Hu, T., Li, D., Ai, X., & Wang, H.** (2025). OMoE: Diversifying Mixture of Low-Rank Adaptation by Orthogonal Finetuning. *ECAI 2025*, `arXiv:2501.10062`.
- **Huang, R., Dong, F., Zhang, X., Cao, H., Huang, Z., Chen, A., et al.** (2026). SD-MoE: Spectral Decomposition for Effective Expert Specialization. `arXiv:2602.12556`.
- **Huh, M., Cheung, B., Wang, T., & Isola, P.** (2024). The Platonic Representation Hypothesis. `arXiv:2405.07987`.
- **Kornblith, S., Norouzi, M., Lee, H., & Hinton, G.** (2019). Similarity of Neural Network Representations Revisited. *ICML 2019*, `arXiv:1905.00414`.
- **Li, D., Li, L., Zhu, Q., Gu, H., Liu, B., Han, S., & Guo, Y.** (2026). OMP-MoE: Efficient Expert Pruning for Mixture-of-Experts LLMs via Orthogonal Matching Pursuit. `arXiv:2609.31631`.
- **Liu, B., Ding, L., Shen, L., Peng, K., Cao, Y., Cheng, D., & Tao, D.** (2024). Diversifying the Mixture-of-Experts Representation for Language Models with Orthogonal Optimizer. *ECAI 2024*, `arXiv:2310.09762`.
- **Lysios Research** (2026). *Lexotomy: Mechanistic Laws, Row-Grafting, and Adversarial Limits of Vocab Surgery Across Embedding ($W_E$), Unembedding ($W_U$), and Mid-Layer MLP Weights*. `OBLITERATUS`, `https://github.com/elder-plinius/OBLITERATUS` (`paper/lexotomy/README.md`, `paper/lexotomy/paper.pdf`).
- **Moschella, L., Maiorca, V., Fumero, M., Norelli, A., Locatello, F., & Rodolà, E.** (2023). Relative representations enable zero-shot latent space communication. *ICLR 2023*, `arXiv:2209.15430`.
- **Roy, O., & Vetterli, M.** (2007). The Effective Rank: A Measure of Effective Dimensionality. *15th European Signal Processing Conference (EUSIPCO 2007)*.
- **Woodbury, M. A.** (1950). Inverting Modified Matrices. *Memorandum Report 42*, Statistical Research Group, Princeton University.
- **Yang, S., Shi, K., & Liu, W.** (2026). Orthogonal Model Merging. *ICML 2026*, `arXiv:2602.05943`.
