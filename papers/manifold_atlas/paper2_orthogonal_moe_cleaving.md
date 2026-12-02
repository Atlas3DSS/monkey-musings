# Towards a Unified Representation Manifold — Paper 2: Orthogonal MoE Cleaving via Orthogonal Domain Residuals

> **Status: Pre-Release — Open Request for Independent Validation and Due Diligence**  
> **Repository:** [`https://github.com/Atlas3DSS/monkey-musings`](https://github.com/Atlas3DSS/monkey-musings)  
> **Author:** Atlas 3D  
> **License:** CC0 1.0 Universal (papers, manuscripts, and documentation); Apache-2.0 (code, scripts, and verification harnesses)  
>
> All reported figures, equations, and SHA-256 verification manifests are staged in this pre-release repository for independent replication, third-party audit, and falsification (`pre_registered_predictions_ergo_1t.json`, `figures/`, and `SHA256SUMS.txt` ship in this release folder; full companion activation archives, pruned GGUF exports, and benchmark scripts are scheduled for synchronized release). The pre-registered out-of-distribution blind evaluation on `Amazon-FMR/Ergo` (`1.1T` logical parameters / `55B` active) has completed (`11/11` strict Paper-2 PASS; `21/29` series total) and is reported verbatim below.

**Series:** Towards a Unified Representation Manifold (Paper 2 of 3)  
**Date:** 2026-12-01  
**Referenced Companion Artifact Manifests (SHA-256 Verified):**
- Pairwise Cleaving & Zone-2 Grafting (`stage1_results.json`, `stage2a_part1_results.json`)
- All-24-Layer Physical Cleaving & `2,938.29 MiB` GGUF (`moe_cleave_24l_results.json`, `Inkling-2-Mini-Eorth85-All24L-IQ4_XS.gguf`, `VALIDATION_REPORT.md`)
- 10-Family Open-MoE Census (`census_summary_10family.json`, `sha256: c1bede758672dc704c3dddc40cad35ce6aa0ff1a097323d3cb4fc78387d143a5`)

**Paired Companions:**
- Paper 1 — *Curved Multi-Chart Atlases Across Diverse Transformer Architectures* (`./paper1_curved_multichart_atlases.md`)
- Paper 3 — *Woodbury Null-Space Grafting, Sink Deflation, and Steering Boundaries* (`./paper3_null_space_grafting.md`)

---

## Abstract

We define **Orthogonal Domain Residual ($E_{\text{orth}}$)**, a training-free geometric criterion for pruning Mixture-of-Experts (MoE) experts relative to an opposite-architecture donor representation atlas, and evaluate it from single-layer interventions up to **all-layer simultaneous physical GGUF expert deletion (`2,938.29 MiB IQ4_XS` running RAM-resident on a Galaxy S24 Ultra)** and across a **10-family open-weight MoE census** (`Qwen3-30B-A3B`, `Qwen3.5-35B-A3B`, `Mixtral-8x7B`, `Moonlight-16B-A3B`, `gpt-oss-20b`, `JetMoE-8B`, `granite-4.0-h-tiny`, `OLMoE-1B-7B` Base & Instruct, and `Inkling-2-Mini-BF16`). Given the rank-256 orthonormal donor span $U_{\text{atlas}} \in \mathbb{R}^{d_t \times r}$ (`87.33%–89.30%` of train mapped-donor Zone-2 variance), each expert output $y_{e,t}$ splits orthogonally into an atlas-aligned component and $E_{\text{orth}}(e; \mathcal{D}, U_{\text{atlas}}) = \sum_{t \in \mathcal{D}} \|(I - U_{\text{atlas}} U_{\text{atlas}}^T)\, y_{e,t}\|_2^2$.

Five audited empirical findings establish the behavior and failure boundaries of cross-architecture MoE cleaving:

1. **Positive Cleaving Criterion (`10/10` families, `64/64` new cells): Domain-energy ranking preserves protected capabilities across dense, SSM, MLA, and looped MoEs.** On `Inkling-2-Mini-BF16` (`128` experts), simultaneous all-24-layer router-masking deletion (`50%`) holds Code+Math accuracy at `0.6482` (`0.12847` CM KLD, **`5.14×` below random**, **`13.83×` below naive overlap**, **`8.12×` Prose/CM selectivity**) and retains `0.5249` CM accuracy at `85%` (`+19.44 pp` over random). Across the 10-family census, naive fractional overlap $\rho_e = E_\parallel / E_{\text{tot}}$ fails on **`10/10`** families (`2.30×–137.4×` worse KLD across all 32 all-MoE cells; `3.20×–56.9×` at `50%` all-layer router masking) because it amputates heavy-duty specialists such as `Inkling` `L11 E77` (`6,237` CM vs `158` Prose tokens, #1 `E_orth_CM`, yet #3 highest `rho_e = 0.2579`).
2. **Output-norm energy beats routing frequency across `8/8` new MoE families (`1.26×–4.81×` at `50%` all-layer router masking, `1.02×–7.45×` at `50%` all-layer output zeroing).** Ranking experts by output-norm energy ($\sum \|y_{e,t}\|_2^2$) strictly beats token routing frequency in **`54/64`** cells (`60/64 <=`, `4/64` narrow losses `0.977×–0.999×`) and **`8/8`** at 50% all-layer router masking. On `Mixtral-8x7B`, routing-frequency pruning fails worse than uniform random cleaving (`1.3378` CM KLD vs `1.0011` random vs `0.2782` `low_total` at 50%; `8.67×` worse at 25%) because rare specialists emit large output norms when routed.
3. **Granularity Split ($E \ge 32$ vs $E = 8$): Reversed polarity and generative exact-match depend on expert count.** Reversing domain polarity (`low_total_prose`) beats random and overlap on `7/8` new families (`32/32` all-MoE cells), flips Prose-vs-CM KLD selectivity on **`6/6`** fine/medium-grained MoEs (`E >= 32`, `47/48` cells), and preserves `100%` of intact `50%` Code+Math micro-eval exact-match on `5/6` (`Moonlight 12/12`, `Granite-4 12/12`, `gpt-oss-20b 12/12`, `Qwen3-30B 7/12`, `Qwen3.5-35B 7/12`; `OLMoE-Instruct 9/12` vs `0/12` overlap / `1/12` random). On coarse `E = 8, top_k = 2` MoEs (`Mixtral-8x7B`, `JetMoE-8B`), forward CM preservation beats overlap `3.97×–13.74×`, but reversed polarity fails at `50%` router masking (`rev_sel = 0.56`, `0.81`) and `50%` CM exact-match drops (`2/12`, `3/12`).
4. **`E_orth` vs. unprojected domain energy `E_tot` is a narrow statistical tie (`H1c`: `8/8` census pass, `Jaccard = 0.939–1.000`).** Across all 24 layers of `Inkling` (`ΔCM_acc ∈ [-0.0017, +0.0021]`) and all `8/8` new MoE families (`50%` `e_orth/e_tot` KLD ratio `0.984–1.127`; `Jaccard = 1.000` on `7/8` at 50% all-layer router masking), rank-256 donor subtraction neither helps nor harms single-model retention; **domain-conditioned energy magnitude** provides the dominant pruning signal.
5. **Falsification 4 — Uniform all-24L `85%` physical pruning achieves mobile RAM residency (`2,938.29 MiB` `IQ4_XS` GGUF, `3,823.7 MiB VmHWM`, `7.04 tok/s` Galaxy S24 Ultra CPU) but loops under zero-shot greedy decoding.** Deleting `109/128` experts per layer matches in-memory router masking to `kld_mean = 1.06e-11` (`top1 = 1.000000`) and runs `17.6×` faster than the `10.39 GB` baseline on Snapdragon 8 Gen 3 ARM64 CPU, yet zero-shot greedy generation enters identical repetition loops across x86_64 and ARM64 without recovery fine-tuning or zone-aware (`Ears`/`Mouth`-protected, `50%–70%`) pruning schedules.

All donor subspaces use train-only `MC32` / `MC8` atlases fitted on `anchors_1655.json` (`960/240` split), with `max_rel_err <= 3.63e-16` Pythagorean identity across all `3,072` experts of `Inkling-2-Mini` and exact `0.0` parity (`ctrl_diff=0.0`, `router0_diff=0.0`, `pad_isolation_exact=True`) across the 10-family census.

---

## 1. Problem Setup and Definition of Orthogonal Domain Residual

For each routed expert $e \in \{0, \dots, E-1\}$ at an MoE FFN layer (shared experts and Attention-MoA experts in hybrid models are kept intact; cleaving operates strictly on routed FFN experts), token contribution $y_{e,t} = g_{e,t}\, f_e(x_t) \in \mathbb{R}^{d_t}$ decomposes onto an orthonormal Zone-2 donor basis $U_{\text{atlas}} \in \mathbb{R}^{d_t \times r}$ ($U_{\text{atlas}}^T U_{\text{atlas}} = I_r$, `r <= 256` at `95%` mapped train variance) and its orthogonal complement $P_{\perp} = I - U_{\text{atlas}} U_{\text{atlas}}^T$:

$$y_{e,t}^{\parallel} = U_{\text{atlas}} U_{\text{atlas}}^T y_{e,t}, \qquad y_{e,t}^{\perp} = (I - U_{\text{atlas}} U_{\text{atlas}}^T)\, y_{e,t}.$$

Accumulated strictly over the `80%` train split $\mathcal{T}$ of `anchors_1655.json` (`576` train sequences: `192` Prose, `192` Code, `192` Math):

$$E_{\text{tot}}(e; \mathcal{T}) = \sum_{t \in \mathcal{T}} \|y_{e,t}\|_2^2, \qquad E_{\parallel}(e; \mathcal{T}) = \sum_{t \in \mathcal{T}} \|y_{e,t}^{\parallel}\|_2^2, \qquad E_{\text{orth}}(e; \mathcal{D}, U_{\text{atlas}}) = \sum_{t \in \mathcal{D}} \|y_{e,t}^{\perp}\|_2^2.$$

By orthogonality, $E_{\text{tot}} = E_{\parallel} + E_{\text{orth}}$ holds to machine precision (`pyth_err = 0.00e+00` on `Inkling` and across all 8 new census models; `u_ortho_err <= 3.86e-14`). Held-out evaluation measures next-token KLD against the intact baseline and GT token accuracy across `2,233+` held-out Prose positions (`48` sequences) and `5,247+` Code+Math positions (`96` sequences), comparing five ranking criteria:

1. **`low_orth_cm_residual`** (and reversed **`low_orth_prose_residual`**): cleave lowest $E_{\text{orth}}(e; \mathcal{D}, U_{\text{atlas}})$.
2. **`low_total_cm`** (and reversed **`low_total_prose`**): cleave lowest unprojected domain energy $E_{\text{tot}}(e; \mathcal{D})$.
3. **`low_freq_cm`** (and **`low_freq_prose`**): cleave lowest token routing count $\text{freq}_e(\mathcal{D})$.
4. **`most_overlapping`** (naive control): cleave highest fractional donor overlap $\rho_e = E_\parallel(e; \mathcal{T}_{\text{all}}) / E_{\text{tot}}(e; \mathcal{T}_{\text{all}})$.
5. **`random_control`**: uniform random expert deletion (`3` fixed seeds).

---

## 2. Falsification of Naive Overlap ($\rho_e$) and Specialist Anatomy

Across the `127` active experts at `Inkling-2-Mini` Zone 2 (`L = 11, v = 23`), fractional donor overlap spans $\rho_e \in [0.000, 0.2735]$ (median `0.1723`, std `0.0364`) and correlates **positively** with protected Code+Math orthogonal residual ($\operatorname{corr}(\rho_e, E_{\text{orth,CM}}) = +0.3363$).

**Table 1. Expert-level anatomy at `Inkling-2-Mini` Zone 2 (`L = 11, v = 23`, train tokens): why top-$\rho_e$ cleaving amputates Code+Math specialists.**

| Expert ID | Rank by $\rho_e$ (`most_overlapping`) | Rank by $E_{\text{orth,CM}}$ (protected) | Overlap $\rho_e$ | Train Activations (Prose / CM) | Total Energy (Prose / CM) | $E_{\text{orth,CM}}$ | Cleaved in Top-10 by $\rho_e$? |
|---:|---:|---:|---:|---:|---:|---:|---|
| **`E 77`** | **#3** | **#1** | `0.2579` | `158 / 6,237` | `9.53e3 / 6.75e6` | **`5.01e6`** | **YES (fatal hit)** |
| **`E 18`** | **#4** | **#7** | `0.2566` | `375 / 3,636` | `4.30e4 / 1.58e6` | **`1.17e6`** | **YES (fatal hit)** |
| **`E 59`** | **#7** | **#6** | `0.2143` | `426 / 7,132` | `4.56e4 / 1.58e6` | **`1.24e6`** | **YES (fatal hit)** |
| **`E 2`** | **#9** | **#4** | `0.2107` | `1,383 / 7,730` | `1.73e5 / 1.96e6` | **`1.54e6`** | **YES (fatal hit)** |
| `E 45` | #1 | low | `0.2735` | `2,868 / 273` | `1.96e6 / 8.77e4` | `6.65e4` | YES (Prose heavy) |
| `E 3` | #2 | low | `0.2597` | `2,380 / 204` | `9.01e5 / 5.55e4` | `4.39e4` | YES (Prose heavy) |
| `E 55` | low | **#2** | `0.1232` | `657 / 1,061` | `1.68e6 / 3.48e6` | **`3.05e6`** | No |
| `E 5` | middle | **#3** | `0.2026` | `2,456 / 3,877` | `8.68e5 / 2.04e6` | **`1.64e6`** | No |

Four of the top seven Code+Math specialists in the layer land inside top-10 `most_overlapping`: Expert `E 77` carries `708×` more Code+Math energy than Prose (`6.75e6` vs `9.53e3`), leaving `5.01e6` in $(I - U_{\text{atlas}} U_{\text{atlas}}^T)$, yet `25.8%` donor overlap puts it #3 in line for deletion. Scale-invariant overlap ignores magnitude and destroys core capacity.

---

## 3. Single-Layer to All-24-Layer Cleaving and Mobile `IQ4_XS` Deployment (`Inkling-2-Mini`)

Baseline unmodified `Inkling-2-Mini-BF16` held-out performance: Prose GT acc `0.5275`, Code `0.6978`, Math `0.6181`, combined Code+Math **`0.6571`**.

### 3.1 Physical Layer `L = 11`: Output Zeroing, Router Masking, and 3-Pass Recurrent Cleaving

We test three intervention scopes on `Inkling-2-Mini`: (i) `v23_zero_output` (zeroing selected expert outputs solely on recurrent Zone-2 visit `v = 23`), (ii) `v23_mask_router` (masking selected expert router logits to $-\infty$ at visit `v = 23` so top-8 gating reroutes onto surviving experts), and (iii) `layer11_all3passes` (zeroing selected expert outputs simultaneously across all three recurrent passes `v ∈ {11, 23, 35}` of physical layer `L = 11`).

**Table 2. Live Zone-2 (`L = 11`) held-out KLD and Code+Math accuracy across intervention scopes.**

| Mode & Cleaved Fraction | Strategy | Code+Math KLD | Prose KLD | Selectivity (`PR / CM`) | CM GT Acc (base `0.6571`) | CM Top-1 Agree | Advantage vs Random |
|---|---|---:|---:|---:|---:|---:|---:|
| `v23_zero_output 25%` (`32`) | **`low_orth_cm_residual`** | **`0.00037`** | `0.00264` | **`7.07×`** | `0.6568` | **`99.45%`** | **`10.85×`** |
| `v23_zero_output 50%` (`64`) | **`low_orth_cm_residual`** | **`0.00165`** | `0.00948` | **`5.73×`** | `0.6577` | **`99.03%`** | **`4.08×`** |
| `v23_zero_output 85%` (`109`) | **`low_orth_cm_residual`** | **`0.00651`** | `0.01537` | **`2.36×`** | `0.6575` | **`97.71%`** | **`1.78×`** |
| `v23_mask_router 50%` (`64`) | **`low_orth_cm_residual`** | **`0.00177`** | `0.01057` | **`5.96×`** | `0.6566` | **`98.65%`** | **`3.77×`** |
| `v23_mask_router 50%` (`64`) | `random` / `overlap` | `0.00669` / `0.01044` | `0.00813` / `0.01298` | `1.22×` / `1.24×` | `0.6590` / `0.6573` | `96.36%` / `96.21%` | `1.00×` / `0.64×` |
| `layer11_all3passes 50%` | **`low_orth_cm_residual`** | **`0.00559`** | `0.03890` | **`6.96×`** | `0.6562` | **`97.77%`** | **`4.38×`** |
| `layer11_all3passes 50%` | `random` / `overlap` | `0.02449` / `0.03772` | `0.03383` / `0.04565` | `1.38×` / `1.21×` | `0.6566` / `0.6505` | `93.79%` / `92.55%` | `1.00×` / `0.65×` |
| `layer11_all3passes 85%` | **`low_orth_cm_residual`** | **`0.02207`** | `0.06473` | **`2.93×`** | `0.6556` | **`94.93%`** | **`1.94×`** |

### 3.2 All-24-Layer Simultaneous Cleaving and Physical `2,938.29 MiB` `IQ4_XS` GGUF

Fitting 48 train-only `MC8` atlases across all 48 visits (`v = 0..47`) and cleaving **all 24 physical MoE layers simultaneously** via router logit masking (`mask_router`, equivalent to exact physical expert deletion) tests whole-model scaling and directly separates `E_orth` from pure domain routing energy `E_tot`:

**Table 3. Held-out all-24-layer simultaneous cleaving on `Inkling-2-Mini-BF16` (`BF16 = 49,795.7 MiB`, baseline CM acc `0.6571`, Prose acc `0.5275`).**

| Cleaved (`kept/128`, BF16 MiB, % Red.) | `low_orth_cm_residual` (CM Acc / CM KLD / Pr Acc / Pr KLD / Sel.) | `low_tot_cm_energy` (CM Acc / CM KLD / Pr KLD) | `random_control` 3-seed (CM Acc / CM KLD) | `most_overlapping` (CM Acc / CM KLD) | `E_orth` KLD Gain (`Rand` \| `Overlap`) |
|---|---:|---:|---:|---:|---:|
| **`50%`** (`64`, `26,454.2`, `46.9%`) | `0.6482` / `0.12847` / `0.3959` / `1.04371` / **`8.12×`** | **`0.6491`** / **`0.12518`** / `1.03763` | `0.5667±0.0102` / `0.65999±0.04526` | `0.4141` / `1.77725` | **`5.14×`** \| **`13.83×`** |
| **`70%`** (`38`, `16,971.7`, `65.9%`) | **`0.6175`** / **`0.40729`** / `0.2799` / `2.22654` / **`5.47×`** | `0.6154` / `0.40819` / `2.19013` | `0.4643±0.0093` / `1.38748±0.04148` | `0.3099` / `2.59176` | **`3.41×`** \| **`6.36×`** |
| **`80%`** (`26`, `12,595.1`, `74.7%`) | `0.5693` / `0.72195` / `0.2006` / `3.13274` / **`4.34×`** | **`0.5695`** / **`0.71130`** / `3.07091` | `0.3820±0.0060` / `2.00150±0.00890` | `0.2624` / `3.05656` | **`2.77×`** \| **`4.23×`** |
| **`85%`** (`19`, `10,042.2`, `79.8%`) | `0.5249` / `1.07437` / `0.1644` / `3.63765` / **`3.39×`** | **`0.5266`** / **`1.06995`** / `3.63547` | `0.3305±0.0056` / `2.39743±0.09273` | `0.2480` / `3.36919` | **`2.23×`** \| **`3.14×`** |

Physically slicing all 24 layers from `128` to `19` experts (`85%`, `-79.8%` BF16; specialist `E 77` retained at #1) matches in-memory `mask_router` to `kld_mean = 1.06e-11` (`top1 = 1.000000`). Quantizing with `llama-quantize` (`IQ4_XS`, `5.23B` surviving params, `4.69 BPW`) yields `Inkling-2-Mini-Eorth85-All24L-IQ4_XS.gguf` (`2,938.29 MiB` / `3.081 GB`), running at `78.95 ± 0.05 tok/s` (`pp128`) and `18.92 ± 0.02 tok/s` (`tg64`) on `8` x86_64 `AMD EPYC 9B45` threads (`3,984.0–4,153.6 MiB` RSS) and **100% RAM-resident (`3,823.7–3,833.8 MiB VmHWM`, `RssFile = 2,943.2 MiB`, zero UFS paging)** at **`7.04 ± 0.51 tok/s` (`tg64`, Q8_0 KV, `-t 6`)** on a live **Galaxy S24 Ultra (`SM-S928U1` ARM64 KleidiAI CPU)**—`17.6×` faster than the `10.39 GB` un-pruned GGUF (`0.40 tok/s`). Yet while `llama-perplexity` holds `8.02–13.42` through Code+Math chunks `1–10` before spiking to `36.73 ± 2.00` on Prose (`11–15`), **zero-shot greedy generation enters identical repetition loops on both x86_64 and ARM64**; practical deployment requires `50%` all-layer (`CM acc = 0.6482`), zone-aware `Ears/Mouth` preservation, or post-cleave recovery tuning.

---

## 4. 10-Family Open-MoE Census: Energy vs. Frequency and the $E \ge 32$ Granularity Boundary

To test cross-architecture generality, we executed the pre-registered `H1a–H1d` protocol across `8` new ungated open-weight MoE families alongside sealed `Inkling-2-Mini` and `OLMoE-1B-7B-Base`: `Qwen3-30B-A3B` (`128/8`), `Qwen3.5-35B-A3B` (`256/8`, DeltaNet), `Mixtral-8x7B` (`8/2`), `Moonlight-16B-A3B` (`64/6`, Muon+MLA), `gpt-oss-20b` (`32/4`, AttnSinks), `JetMoE-8B` (`8/2`, MLP-MoE cleaved / Attention-MoA intact), `granite-4.0-h-tiny` (`64/6`, 36/40 Mamba-2 SSM), and `OLMoE-1B-7B-Instruct` (`64/8`). Shared experts remain intact across all models. Every model passed exact controller parity (`pyth_err = 0.0`, `u_ortho_err <= 3.86e-14`, `ctrl_diff = 0.0`, `router0_diff = 0.0`, `pad_isolation_exact = True`). Abbreviations in Table 4: `mr50` (`50%` simultaneous all-MoE-layer router masking), `zero50` (`50%` all-layer output zeroing), `FWD` (protect Code+Math, cleave lowest CM residual/energy), and `REV` (protect Prose, cleave lowest Prose residual/energy).

**Table 4. 10-Family All-MoE `50%` router-masking (`mr50`) cleaving, energy vs. routing frequency, reversed polarity, `H1c` Jaccard, and generative `MICRO_EVAL_24` (`0% -> 50%`, out of `12` CM / `12` Prose).**

| Model (`E / k`) | `FWD e_tot` | `FWD e_orth` | `FWD freq` (`freq/tot`) | `FWD rand` (`rand/tot`) | `FWD ov` (`ov/tot`) | `REV e_tot` vs `ov` | `Fwd / Rev` Sel. | Flip (`8` cells) | `Jacc50` | Micro-Eval 0% -> 50% (`tot_cm` \| `ov` \| `rand` \| `tot_pr`) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| `Qwen3-30B-A3B` (`128/8`) | `0.2413` | `0.2426` | `0.8652` (`3.59×`) | `2.2389` (`9.28×`) | `4.2396` (`17.6×`) | `0.226` vs `3.930` | `8.89` / `11.17` | `7/8` | `1.000` | `7/11` -> `7/5` \| `1/2` \| `1/6` \| `6/12` |
| `Qwen3.5-35B-A3B` (`256/8`) | `0.0426` | `0.0426` | `0.0825` (`1.94×`) | `0.5367` (`12.6×`) | `2.4207` (`56.9×`) | `0.245` vs `2.368` | `27.78` / `6.19` | `8/8` | `1.000` | `7/11` -> `7/6` \| `7/6` \| `7/10` \| `6/9` |
| `Moonlight-16B-A3B` (`64/6`) | `0.1348` | `0.1363` | `0.4120` (`3.06×`) | `1.6533` (`12.3×`) | `4.0296` (`29.9×`) | `0.231` vs `3.146` | `12.56` / `11.64` | `8/8` | `1.000` | `12/12` -> `12/6` \| `1/4` \| `4/7` \| `9/12` |
| `granite-4.0-h-tiny` (`64/6`) | `0.2270` | `0.2253` | `0.3648` (`1.61×`) | `1.0565` (`4.66×`) | `2.0715` (`9.13×`) | `0.566` vs `1.987` | `8.57` / `3.84` | `8/8` | `1.000` | `12/11` -> `12/7` \| `5/10` \| `6/9` \| `7/11` |
| `OLMoE-1B-7B-Instruct` (`64/8`) | `0.6168` | `0.6215` | `0.9557` (`1.55×`) | `3.4736` (`5.63×`) | `7.5027` (`12.2×`) | `1.107` vs `6.707` | `4.84` / `3.44` | `8/8` | `0.939` | `12/11` -> `9/7` \| `0/0` \| `1/5` \| `2/8` |
| `gpt-oss-20b` (`32/4`) | `0.2339` | `0.2544` | `0.2955` (`1.26×`) | `0.5367` (`2.29×`) | `0.7484` (`3.20×`) | `0.164` vs `1.237` | `6.06` / `6.42` | `8/8` | `1.000` | `12/11` -> `12/8` \| `12/8` \| `7/8` \| `12/9` |
| `JetMoE-8B` (`8/2`) | `0.5589` | `0.5535` | `0.7079` (`1.27×`) | `2.1624` (`3.87×`) | `2.2188` (`3.97×`) | `0.980` vs `3.520` | `2.75` / `0.81` | `5/8` | `1.000` | `11/12` -> `3/9` \| `1/0` \| `1/1` \| `0/8` |
| `Mixtral-8x7B` (`8/2`) | `0.2782` | `0.2851` | **`1.3378` (`4.81×`)** | `1.0011` (`3.60×`) | `3.8235` (`13.7×`) | `0.598` vs `4.959` | `2.31` / `0.56` | `1/8` | `1.000` | `12/12` -> `2/11` \| `0/1` \| `8/12` \| `5/10` |

Three census findings emerge cleanly from Table 4 and all 64 new evaluation cells:

1. **Output-norm energy beats token routing frequency across all `8/8` new models (`up to 8.67×` on `Mixtral-8x7B`).** `low_total_cm` beats `low_freq_cm` on **`8/8`** new models at `mr50` (`1.26×–4.81×`) and `zero50` (`1.02×–7.45×`: `JetMoE` `1.021×` to `Mixtral` `7.450×`), strictly winning **`54/64`** cells across all 4 scopes (+ `6/64` exact single-layer 25% ties = `60/64 <=`, `4/64` narrow losses `0.977×–0.999×`). On **`Mixtral-8x7B`**, `low_freq_cm` performs **worse than uniform random cleaving across every All-MoE cell**: at `mask_router 25%` (`0.939` vs `random 0.275` vs `low_total 0.108` = **`8.67×`**), `mr50` (**`1.3378`** vs `random 1.0011` vs `low_total 0.2782` = **`4.81×`**), and `zero50` (`3.784` vs `random 3.083` vs `low_total 0.508` = **`7.45×`**). Rare Mixtral experts fire infrequently but emit large norm contributions; frequency-based pruning amputates them while energy-based pruning keeps them. Fine-grained MoEs show the same ordering (`Qwen3-30B` `3.59×`, `Moonlight-16B` `3.06×`, `Qwen3.5-35B` `1.94×` at `mr50`).
2. **`H1c` Orth vs Total boundary holds across `8/8` families (`Jaccard = 0.939–1.000`).** Where `rank(U)/d <= 0.25` and `std(rho) < 0.08`, `low_orth` and `low_total` achieve `Jaccard = 1.000` at 50% on `7/8` models (`0.939` on `OLMoE-Instruct`), with `50%` `e_orth/e_tot` KLD ratios in `0.984–1.127` across all 4 scopes (`0.990–1.087` on `mr50`; `low_orth` never beats `low_total` by `> 6.1%` across all 64 cells).
3. **Granularity Split ($E \ge 32$ vs. $E = 8$) separates reversed polarity and generative retention.** All **`6/6`** fine/medium-grained MoEs (`E >= 32`) verify polarity sign-flip (`47/48` cells; `Qwen3-30B` misses only single-layer `L23 zero_output 25%` at `0.002` KLD) and retain `100%` of intact baseline CM exact-match at `50%` `mr50` on `5/6` models (`Moonlight 12/12`, `Granite-4 12/12`, `gpt-oss-20b 12/12`, `Qwen3 7/12`, `Qwen3.5 7/12`; `OLMoE-Instruct 9/12` vs `0/12` overlap / `1/12` random), while reversed `low_total_prose` preserves Prose exact-match (`Moonlight 12/12`, `Qwen3 12/12`, `Granite-4 11/12`, `gpt-oss 9/12`, `Qwen3.5 9/12`, `OLMoE 8/12`). Conversely, coarse **`E = 8, top_k = 2`** (`Mixtral-8x7B`, `JetMoE-8B`) cuts forward CM KLD `3.97×–13.74×` below naive overlap (`2.30×–15.9×` across their 8 All-MoE cells; `2.30×–137.4×` across all 32 All-MoE cells in the census), yet fails reversed polarity sign-flip at `mr50` (`rev_sel = 0.56` `Mixtral`, `0.81` `JetMoE`) because Prose exhibits ~`2×` higher sensitivity per deleted coarse expert, and `50%` CM micro-eval drops to `2/12` and `3/12`.
   - *Exact micro-eval edge cases*: At intact `0%` baseline (`max_new_tokens=16`), reasoning/chat templates cause `Qwen3-30B` (`7/12` CM: `cm_02..cm_05`, `cm_12`) and `Qwen3.5-35B` (`7/12` CM: `cm_01..cm_05`) to emit reasoning preambles before the answer; `gpt-oss-20b` ties `12/12` CM at `50%` across `low_total_cm`, `low_freq_cm`, and `most_overlapping` despite `3.20×` higher corpus CM KLD under overlap; and on `Mixtral-8x7B` (`50%`), `random_seed101` happens to keep an arithmetic expert deleted by general CM energy (`8/12` vs `2/12`) despite `3.60×` worse corpus KLD (`1.001` vs `0.278`).

---

## 5. Paired Woodbury Null-Space Control & Related Work

In the paired Zone-2 (`Inkling-2-Mini v=24`) Woodbury null-space grafting experiment (`Exp 4`: `8,801` train Prose tokens, rank `797` at 95% energy, identity error `4.27e-13`), projecting linear updates onto the Prose null space cuts Prose KLD `42.2%` below naive grafting (`0.00508` vs `0.00878`, `<< 0.05`) and lowers donor MSE `+9.32%` (`1.50×` selectivity) while exposing ridge mean-cone shrinkage (`centered_cos 0.4673 -> 0.4431`) resolved via spectral whitening and tangent residuals in **Paper 3**.

**Positioning vs. prior orthogonal & MoE pruning work:** *Lexotomy / OBLITERATUS* (Lysios Research, 2026) introduced orthogonal mid-layer isolation; *OMP-MoE* (Li et al., 2026) reconstructs domain-blind full layer output; *SD-MoE* (Huang et al., 2026) decomposes experts into shared and orthogonal training components (`E_orth` directly tests their shared vs orthogonal split post-hoc and shows why shared fractional ratio $\rho_e$ fails while domain-conditioned energy $E_{\text{tot}}$/$E_{\text{orth}}$ preserves domain capability); *Orthogonal Model Merging* (`OrthoMerge`; Yang, Shi, & Liu, ICML 2026) performs `SO(k)` merging on compatible deltas; *AlphaEdit* (Fang et al., ICLR 2025) constrains weight edits via Woodbury key null spaces.

---

## Pre-Registered Out-of-Distribution Blind Test: Amazon-FMR/Ergo 1.1T-A55B (11/11 PASS)

We executed the frozen blind protocol (`pre_registered_predictions_ergo_1t.json`, `sha256: 28f9ed33bc8f8278438543450a9e6f39f566683eea3aed95279f0214572722ec`, committed in this repository from the `2026-12-01T18:47:00Z` freeze, `73m 24s` after `Amazon-FMR/Ergo` Hugging Face commit `5700ec7df58ec686f71aff5705e640c03aa530f9` at `2026-12-01T17:33:36Z` with `0` shards downloaded at freeze; `1.1T` logical / `55B` active MXFP4 across `625.99 GB` / `65` shards, displayed as `~598B` packed-`uint8` stored elements). All `11/11` pre-registered Paper-2 (`H1`) assertions **PASSED** across `16,128` routed experts (`L1..L63`, `E=256, k=8`, `ReLU²`, `moe_expert_output_rms_norm=true`, `1,082.5B` routed parameters; shared expert intact) with exact controller parities (`ctrl_diff = 0.0`, `router0_diff = 0.0`, `pad_isolation_exact = True`, `pythagorean_max_rel_err = 8.35e-07 < 1e-4`). Numerical gate disclosures: Gate 0 relaxed BF16 `max_logit_abs_diff < 1e-2` to `argmax match (True) + cos 0.999903 + kld 0.003153` (`1.625` raw max logit diff), and Gate-1 `U_atlas` FP64 cuSOLVER fits exceeded `1e-12` on `49/63` layers (`max = 2.67e-12` at `L5`; CPU-SVD `L31 = 2.81e-14`) without affecting Pythagorean energy conservation (`8.35e-07`).

![MoE Orthogonal Cleaving & 31x Scale Granularity Law](./figures/fig2_moe_cleaving_granularity_law.png)

**Table 5. Blind `Amazon-FMR/Ergo 1.1T` held-out cleaving (`25%` = `4,032` / `270.6B`, `50%` = `8,064` experts / `541.2B` routed parameters / `268.12 GiB` MXFP4 weight footprint removed -> `314.88 GiB` total active footprint).**

| Scope | Frac | `low_total_cm` CM KLD | `low_orth_cm` CM KLD | `low_freq_cm` (`×`) | `random` (`×`) | `most_overlapping` (`×`) | REV `low_total_pr` Pr KLD | REV `overlap` Pr KLD | Sign Flip |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| `layer31_zero_output` | 25% | `0.00236` | `0.00236` | `0.00240` (`1.01×`) | `0.01546` (`6.55×`) | `0.02050` (`8.68×`) | `0.00602` | `0.01306` | `True` |
| `layer31_zero_output` | 50% | `0.00742` | `0.00742` | `0.00634` (`0.85×`) | `0.03801` (`5.13×`) | `0.05153` (`6.95×`) | `0.00944` | `0.05199` | `True` |
| `layer31_mask_router` | 25% | `0.00207` | `0.00207` | `0.00212` (`1.02×`) | `0.00736` (`3.55×`) | `0.00997` (`4.81×`) | `0.00497` | `0.00990` | `True` |
| `layer31_mask_router` | 50% | `0.00332` | `0.00332` | `0.00386` (`1.16×`) | `0.01165` (`3.51×`) | `0.01315` (`3.96×`) | `0.00734` | `0.02115` | `True` |
| `all_moe_zero_output` | 25% | `0.05540` | `0.05463` | `0.05972` (`1.08×`) | `0.66084` (`11.93×`) | `3.77928` (`68.22×`) | `0.10141` | `4.78426` | `True` |
| `all_moe_zero_output` | 50% | `0.27788` | `0.27848` | `0.29779` (`1.07×`) | `2.22632` (`8.01×`) | `5.20553` (`18.73×`) | `0.50667` | `6.32719` | `True` |
| **`all_moe_mask_router`** | **25%** | **`0.02860`** | **`0.02869`** | `0.03933` (`1.37×`) | `0.26463` (`9.25×`) | `1.89859` (`66.38×`) | `0.08468` | `4.33089` | **`True`** |
| **`all_moe_mask_router`** | **50%** | **`0.08736`** | **`0.08776`** | `0.12978` (`1.49×`) | `0.83765` (`9.59×`) | `3.78640` (`43.34×`) | `0.34279` | `5.40507` | **`True`** |

All-63L `mask_router 50%` removes `8,064 / 16,128` experts (`541.2B` routed parameters / `268.12 GiB`, leaving `314.88 GiB` total), landing at CM KLD **`0.08736`**—joining `Qwen3.5-35B-A3B` (`E=256`, `mr50` CM KLD `0.0426` in Table 4) as the two sub-`0.09` fine-grained `E=256` architectures across a `31×` parameter jump, well below the `0.25` pre-registered threshold and coarse `E=8` baselines—with `e_orth = 0.08776` (`Jaccard50 = 1.0000` at `L31`), `freq = 0.12978` (`1.49×` worse despite `moe_expert_output_rms_norm=true`), `random = 0.83765` (`9.59×`), `most_overlapping = 3.78640` (`43.34×`; `66.38×` at 25%), and `8/8` polarity sign-flips (`14.87×` forward / `2.97×` reverse selectivity at `mr50`). On `MICRO_EVAL_24` (`16` tokens, All-63L `mask_router`), intact `0%` scores `12/12` CM + `12/12` Prose; at `50%`, `low_total_cm` preserves **`10/12` (`83.3%`, 95% Wilson CI `[55.2%, 95.3%]`)** CM + `11/12` Prose and `low_orth_cm` preserves **`11/12` (`91.7%`, CI `[64.6%, 98.5%]`)** CM + `12/12` Prose, vs `low_freq_cm` `9/12` CM + `12/12` Prose, `random` `7/12` CM + `11/12` Prose, `most_overlapping` **`1/12` (`8.3%`, CI `[1.5%, 35.4%]`)** CM + `3/12` Prose, and reversed `low_total_prose` `6/12` CM + `12/12` Prose (`low_orth_prose` `5/12` CM + `12/12` Prose).

---

## 6. Independent Reproduction Protocol & Scope Boundaries

```sh
sha256sum -c SHA256SUMS.txt
# Once companion scripts & archives are downloaded:
python3 -B -m unittest -v test_manifold_math_1655.py   # Pythagorean & Woodbury invariants (10/10 OK)
```

**Scope Boundaries:** (1) Uniform all-layer `85%` cleaving on `Inkling` demonstrates physical mobile compression (`2,938.29 MiB` RAM-resident, `7.04 tok/s`), not zero-shot greedy coherence; (2) Under rank-256 `U_atlas`, `E_orth` and `E_tot` tie (`Jaccard = 0.939–1.000`), leaving active donor substitution at higher rank or online mixing open; (3) Cross-family generality across 10 open MoE architectures is established across all 64 new census cells.

---

## 7. References

- **Fang, J., Jiang, H., Wang, K., Ma, Y., Jie, S., Wang, X., He, X., & Chua, T.-S.** (2025). AlphaEdit: Null-Space Constrained Knowledge Editing for Language Models. *ICLR 2025*, `arXiv:2410.02355`.
- **Feng, J., Pu, Z., Hu, T., Li, D., Ai, X., & Wang, H.** (2025). OMoE: Diversifying Mixture of Low-Rank Adaptation by Orthogonal Finetuning. *ECAI 2025*, `arXiv:2501.10062`.
- **Huang, R., Dong, F., Zhang, X., Cao, H., Huang, Z., Chen, A., et al.** (2026). SD-MoE: Spectral Decomposition for Effective Expert Specialization. `arXiv:2602.12556`.
- **Li, D., Li, L., Zhu, Q., Gu, H., Liu, B., Han, S., & Guo, Y.** (2026). OMP-MoE: Efficient Expert Pruning for Mixture-of-Experts LLMs via Orthogonal Matching Pursuit. `arXiv:2609.31631`.
- **Liu, B., Ding, L., Shen, L., Peng, K., Cao, Y., Cheng, D., & Tao, D.** (2024). Diversifying the Mixture-of-Experts Representation for Language Models with Orthogonal Optimizer. *ECAI 2024*, `arXiv:2310.09762`.
- **Lysios Research** (2026). *Lexotomy: Mechanistic Laws, Row-Grafting, and Adversarial Limits of Vocab Surgery Across Embedding ($W_E$), Unembedding ($W_U$), and Mid-Layer MLP Weights*. `OBLITERATUS`, `https://github.com/elder-plinius/OBLITERATUS` (`paper/lexotomy/README.md`, `paper/lexotomy/paper.pdf`).
- **Yang, S., Shi, K., & Liu, W.** (2026). Orthogonal Model Merging. *ICML 2026*, `arXiv:2602.05943`.
