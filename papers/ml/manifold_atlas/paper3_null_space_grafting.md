# Woodbury Null-Space Grafting, Sink Deflation, and Steering Boundaries

- **Series:** Representation Geometry, MoE Pruning, and Null-Space Steering (Paper 3 of 3)
- **Repository:** [`https://github.com/Atlas3DSS/monkey-musings`](https://github.com/Atlas3DSS/monkey-musings)
- **Author:** Atlas 3D · **Date:** 2026-12-02
- **License:** CC0 1.0 Universal (manuscripts and documentation); Apache-2.0 (scripts and verification harnesses)

Injecting cross-architecture donor geometry or behavioral updates directly into a frozen language model's residual stream risks corrupting preserved prose distributions. We evaluate Woodbury null-space projectors across `14` MoE families and pure-dense `Llama-3.1-405B-FP8`, testing where spectral sink deflation enables low-divergence steering (`Prose KLD < 0.05`) and where linear residual editing breaks. Deflating dominant activation-sink eigenmodes rescues null-space grafting across `11` sink-bearing MoEs (`9.0×–30.88×` lower Prose KLD), whereas neither linear steering nor `63`-layer weight splicing recovers `405B` RLHF turn termination (`eos = 0.0`), nonlinear downstream backprop leaks waking KLD (`0.292–0.312`) despite exact single-layer orthogonality, and deterministic isolated return gating is required to guarantee zero waking drift (`0.00000` KLD).

All figures, equations, scrubbed blind predictions (`pre_registered_predictions_ergo_1t.json`), [`NULLS_AND_FALSIFICATIONS_LOG.md`](./NULLS_AND_FALSIFICATIONS_LOG.md), `figures/`, and `SHA256SUMS.txt` ship in this folder for replication and falsification. Full companion activation archives, bridge cartridges, and benchmark scripts are scheduled for synchronized release.

**Referenced Companion Artifact Manifests (SHA-256 Verified):**
- Pairwise Zone-2 Woodbury & Tangent-Whitened Fix (`stage1_results.json`, `stage2a_part1_results.json`)
- 10-Family Open-MoE Sink & Deflation Census (`census_summary_10family.json`, `sha256: c1bede758672dc704c3dddc40cad35ce6aa0ff1a097323d3cb4fc78387d143a5`)
- Pure-Dense 405B BOS Sink Spectrum, Steering & Surgical Mouth Healing (`sha256: a561515af0f7cd58c2139ed12506f7545c40e61ceea649e25ae4a8b15c62bd31`; `PREREGISTERED_405B_HEAL.md` `sha256: b88a6d88d974a437c4bad27c085b721c7f8da4cd95c444ad63353e2e50dea4db`)
- Blind Kimi Suite Stages 1–3 (`sha256: 33ea1472d2bb83b9ea2134998574ef07dcb8886f4b6cde9867e95be9e32d2993`; `results_kimi_linear_48b_instruct.json`, `results_kimi_k2_5.json`, `results_kimi_k3.json`, `kimi_k3_cpu_completion_and_verdict.json`)
- Graft-and-Cleave Looping (`sha256: 0960d62809459595280f53018b7877407a762f09cac6940c2a29a26e9b94de7a`), Isolated Return Gating (`sha256: eee93152fe1461eb9cd22a01fe8fe0883a9d2910d0c92149f0caa97b2c7c0fc7`), QMD KV Defragmentation Pass 2 (`sha256: f45a3b4920ea1f80c27ce096b3190a71c75158897fd8bfa98e84481cb1857358`), & Unmerged Block-Diffusion (`sha256: 87b010b4b20a9974c2556f19b60f086a8698c7ef379ec27b75568aacc219aaa0`)

**Paired Companions:**
- Paper 1 — *Curved Multi-Chart Atlases Across Diverse Transformer Architectures* (`./paper1_curved_multichart_atlases.md`)
- Paper 2 — *Orthogonal MoE Cleaving via Orthogonal Domain Residuals* (`./paper2_orthogonal_moe_cleaving.md`)
- Permanent Nulls & Falsifications Log (`./NULLS_AND_FALSIFICATIONS_LOG.md`)

---

## Abstract

Steering a frozen language model's residual stream toward cross-architecture donor geometry—or toward discourse-coherent trajectories—without corrupting preserved Prose next-token distributions (`Prose KLD < 0.05`) encounters two structural obstacles absent from weight-space editing: **L2 mean-cone contraction** and **massive-activation residual-stream sinks** that monopolize covariance trace and collapse spectral null spaces to `<= 2` directions.

We establish one positive variance-preserving grafting method, one exact cumulative-mass sink collapse boundary across `9/9` external MoE families and a `126`-layer dense 405B model, and three sharp negative results:

1. **Variance restoration inside double-sided $P_{\text{null}}$ rescues cross-architecture grafting (`Inkling-2-Mini`).** Raw L2 donor residuals shrink hidden-state RMS (`27.68 -> 12.69`) and drop centered cosine (`0.4673 -> 0.4431`; `0.4622 -> 0.4348` under `MC8`). Applying 5-fold out-of-fold (OOF) spectral whitening (`rms -> 27.68`, rank `155`) plus great-circle spherical tangent residuals ($\langle r_{\text{tan}}, H_c \rangle = 0$) inside double-sided $P_{\text{null}} W P_{\text{null}}$ (`rank = 797`, identity err `4.25e-13`) lifts every alignment metric on `Inkling-2-Mini`: **`centered_cos +0.0417` (`0.4622 -> 0.5039`)**, **`Qwen3.5-4B Linear CKA +0.0210` (`0.8588 -> 0.8798`, debiased `+0.0672`)** at **`Prose KLD = 0.00674 << 0.05`** (`4.44×` lower KLD and `2.91×` higher CKA gain than unprojected grafting), `rms = 1.046`, and `erank_ret = 0.9844`.
2. **Massive-activation Zone-2 sinks appear across `9/9` external MoE families and obey cumulative-mass collapse $\sum_{j \le m_{\text{sink}}} \kappa_j \ge 0.95$.** Across all `9/9` external open-weight MoE families—spanning GQA, MLA, MoA, `36/40 Mamba-2 SSM` (`granite-4.0-h-tiny`: `kappa_1 = 0.9909`), `Gated DeltaNet` (`Qwen3.5-35B-A3B`: `0.7958`), `Muon` (`Moonlight-16B-A3B`: `0.9955`), and **explicit learned attention sinks** (`openai/gpt-oss-20b`: `0.9563`)—raw `95%` covariance truncation collapses to $r_{95,\text{raw}} \in \{1, 2\}$ whenever top-$m_{\text{sink}}$ eigenmodes (`eig_frac > 0.10`) hit `0.95` (`JetMoE-8B`: `0.7206 + 0.2562 = 0.9768 >= 0.95 -> r_95_raw = 2`; `Qwen3.5-35B-A3B`: `0.7958 < 0.95 -> r_95_raw = 269`). Deflating top-$m_{\text{sink}}$ modes recovers `840–1,886` semantic dims, cuts Prose KLD **`9.0×–25.9×`** vs `raw95` (`17.4×–169.2×` vs `naive`; **`25.9×` / `169.2×` on `gpt-oss-20b`**), and flips `6/7` negative `raw95` CKA gains (`-0.0121..-0.0223`) strictly positive (boosting the 7th; all `7/7` positive `+0.0006..+0.0127`), passing **`9/9`** evaluated MoEs.
3. **Dense 405B 126-layer BOS sink cliff (`L4 -> L5`, `155×` jump) + falsification of frozen linear Woodbury Zone-2→Zone-3 steering (`Llama-3.1-405B-FP8`).** In `Llama-3.1-405B-FP8`, BOS norm stays `30.24` (`13.33×` body norm, coord `7166`) through `L4` and jumps at **`L5`** to `4696.28` (`2269.84×` body norm, `43205.2×` top-1/median coord ratio at coord `4088`). Removing BOS and applying train-CV-foveated 6-layer Woodbury null-space steering (`L62..L118`, orth err `<= 6.90e-15`) keeps `z2_erank` invariant (`46.3056`) under `Prose KLD < 0.05` (`0.0220` at `alpha=1.5`) but yields only modest hygiene gains (`0.1250 -> 0.2083`, composite `0.3508 -> 0.3817`, `gen_goal = 0.3333`) versus `Instruct` (`0.9999` composite, `gen_goal = 1.0000`, `hygiene = 1.0000` at `Prose KLD = 0.4882`). The companion full-dimension `405B Base -> Instruct` diff (`Exp 405B-4`, Paper 1) explains why directly: `Base -> Instruct` at `Zone-3 Mouth` is strongly nonlinear (`GlobR^2 = 0.26515`, `CKA = 0.8197`).
4. **Two negative controls narrow the operator design space:** `OrthoMerge SO(k)` geodesic rotations stay exact isometries (`max|CKA_gain| <= 3.33e-16` across all MoEs) but cannot perform anisotropic cross-architecture alignment; double-sided smooth Woodbury damping (`lam = 1e-3 * mean(pos_sem)`) over-damps updates to near-identity (`shift <= 1.9e-4`, `CKA = +0.0000`) across dense spectra.
5. **Second blind sink confirmation (`Kimi-Linear-48B-A3B`, `Kimi-K2.5`, & `Kimi-K3`) and falsification of `405B` Zone-3-only mouth splicing:**
   - *Moonshot AI sink phase boundaries:* `Kimi-Linear-48B-A3B` (`L13` all-token `kappa_1 = 0.6435`, `sum_sink = 0.7441 < 0.95`) obeys the exact `0.95` phase boundary (`def95 PrKLD = 0.00741`, `15.70×` vs. naive). MuonClip-trained `Kimi-K2.5` still forms a `0.9916–0.9972` all-token sink across `L07..L31` (decaying to `0.5464` at `L60`; `L30 kappa_1 = 0.9929`), where `def95` cuts Prose KLD `3.94×` vs. `raw95` (`0.04500 -> 0.01142`) and `6.33×` vs. naive (`0.07234`, `ccos +0.0557`, `CKA +0.0364`).
   - *`Kimi-K3` (`93L` Attention Residuals) & `405B` Zone-3 splicing:* On `Kimi-K3`, `L46` all-token `kappa1_raw` drops to **`0.4129`** (`< 0.50`, vs. `K2.5 0.9929`; strictly separated from `last_token` `0.2142 / 0.2163` vs. `K2.5 0.2805 / 0.2720`), where true rank-1 / rank-2 `U_sink` deflation drops CKA (`0.8288 -> 0.8203 / 0.6936`); live `Kimi-K3` Woodbury grafting (`0/9`) and the 93-layer spectrum remain unrun. On `Llama-3.1-405B-FP8`, directly splicing Instruct Zone-3 weights onto Base across `K ∈ {118, 105, 84, 63}` (`K = 63` = `63L + head`) reaches only `COMP = 0.6781`, `genuine eos = 0.0`, `fc = 0.25` at `KLD = 0.3866` (`79.2%` of Instruct tax), showing `405B` turn hygiene depends on `L0..L62` computation.
6. **Nonlinear `L32..L63` waking leak, isolated return gating (`0.00000` KLD), and mandatory unmerged mode toggling:**
   - *Downstream backprop leak:* On `Qwen3.8-27B × Cleaved Inkling L0..L11` (`C = 2304`, negative result folded into Paper 3), `P_def95` protects zero-backprop Regime 1 (`223.9×` safety; `83.24×` Prose / `110.84×` mean waking at `K = 8`; `-0.0199` nats Math NLL), but downstream backprop through nonlinear `L32..L63` leaks waking KLD (`0.292–0.312` Prose) despite `<= 1.93e-14` `Q_prot` orthogonality, and a native `481K` `P_def95` static MLP beats the cleaved Inkling graft behind lossy `W_in`.
   - *Isolated return gating & unmerged block-diffusion:* Wrapping branch return in isolated verify-and-commit gating ("Only One Comes Back") passes `4/4` security/safety checks (`0.00000` Track W KLD, `0` regressions), while native `C2` (`30/72`, `27/72` purely greedy 2-branch, shared-KV `3,410.7` TFLOPs) outperforms both looped bridge arms (`25/72`, `23/72`). Separately, permanently merging bidirectional block-diffusion (`summerAIO/Diffusion-Inkling-2-mini`) rotates Zone-2 CKA by `-0.1695`, while an unmerged `2.58 MiB` `r = 16` cartridge keeps `0.0` drift under `ACTIVE=None` (`ACTIVE=on` logit cosine `0.998954 < 0.999` by `4.6e-5`, follow-on training halted).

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

### 3.4 Surgical Zone-3-Only Weight Splicing Falsified Through `K = 63` (`Llama-3.1-405B-FP8`)

Because additive linear hooks failed at `Zone-3 Mouth`, we next tested the stronger hypothesis (`PREREGISTERED_405B_HEAL.md`, `sha256: b88a6d88d974a437c4bad27c085b721c7f8da4cd95c444ad63353e2e50dea4db`): whether directly splicing `Meta-Llama-3.1-405B-Instruct-FP8` transformer layers `L_K..L_125`, `norm`, and `lm_head` onto frozen `Base` layers `L_0..L_{K-1}` (preserving Base `embed_tokens` and mixed-GQA KV cache `16` Base -> `8` Instruct KV heads via exact `DynamicCache` generation parity) recovers Instruct coherence without exceeding `Prose KLD <= 0.15`. Before launch, the ladder was pared to `K ∈ {63, 84, 105, 118, 126}` and `r ∈ {64, 256}` (skipping `K ∈ {95, 112, 122}` and `r = 16`); `K = 126` and Arms 2–3 remained unrun at the budget wall after `Arm 1` falsified the hypothesis across all four evaluated depths (`K = 118, 105, 84, 63`):

**Table 4. `Llama-3.1-405B-FP8` surgical Zone-3 weight splicing (`use_chat_template = False`, Base `embed_tokens` retained, `batch_size = 24`; sealed `Exp 405B-3` references marked with `*`).**

| Arm (`Instruct` layers spliced) | Prose KLD | Prose `gt_acc` | FC Clean | Gen Goal | Clean Hygiene | `eos` Stop | Rep-4 | Coherence Composite |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `arm0_base` (`0` layers, `batch_size = 24`) | `0.0000` | `0.7766` | `0.2500` | `0.3333` | `0.0417` | `0.0000` | `0.2833` | `0.3225` |
| `arm1_K118` (`8` layers `L118..125` + head) | `0.2806` | `0.7596` | `0.2500` | `0.4444` | `0.2500` | `0.0000` | `0.2213` | `0.4530` |
| `arm1_K105` (`21` layers `L105..125` + head) | `0.3096` | `0.7516` | `0.2500` | `0.7222` | `0.3750` | `0.0000` | `0.1519` | `0.6432` |
| `arm1_K84` (`42` layers `L84..125` + head) | `0.3476` | `0.7437` | `0.2500` | `0.6667` | `0.4167` | `0.0000` | `0.0842` | `0.6415` |
| **`arm1_K63` (`63` layers `L63..125` + head)** | **`0.3866`** | `0.7352` | **`0.2500`** | `0.7222` | `0.4583` | **`0.0000`** | `0.1024` | **`0.6781`** |
| *`arm3c_multilayer_z2_z3_plus_eos_cal (alpha=3)`* (`Exp 405B-3`*) | `0.0857` | `0.7531` | `0.2500` | `0.3333` | `0.2917` | `0.2083` | `0.2203` | `0.4101` |
| *`arm2_rlhf_instruct` (`plain`, `Exp 405B-3`* `bs = 6/8`) | `0.4882` | `0.7234` | `0.3750` | `1.0000` | `1.0000` | `0.6667` | `0.0007` | `0.9999` |

Three audited boundaries close raw Zone-3 splicing:
1. **Zone-3-only splicing is falsified across the entire upper half of `405B`.** Even replacing `8` layers (`K = 118`) immediately breaches `Prose KLD <= 0.15` (`0.2806` at `COMP = 0.4530`), and replacing the full upper `63` layers + `lm_head` (`K = 63`) still reaches only `COMP = 0.6781`, `FC = 0.2500`, and **`eos = 0.0000`** at `Prose KLD = 0.3866` (`79.2%` of the sealed Full Instruct KLD tax `0.4882` — noting the cross-run provenance boundary that `0.4882` and `arm1_raw_base COMP = 0.3508` come from the sealed `Exp 405B-3` `batch_size = 6/8` run whereas `arm0_base` here ran at `batch_size = 24`, `COMP = 0.3225`).
2. **Genuine `eos = 0.0` confirmed.** Although `<|eom_id|>` was omitted from `eos_ids` (`[eos, <|end_of_text|>, <|eot_id|>]`), sealed Instruct achieved `16/24 = 0.6667` EOS stops on the exact same plain prompts (`use_chat_template = False`), whereas `K = 63` ran into fabricated `\nUser:` turns across the full 80-token budget rather than emitting `<|eom_id|>`.
3. **Live `L5/L4` BOS cliff independently replicated.** On the fresh `batch_size = 24` run, `L5/L4` BOS norm jumped **`155.28×`** (`z2_erank = 46.3063`), matching Section 3.1. `405B` post-training termination and format routing therefore depend on computation inside `L0..L62`, not solely on Zone-3 weights.

---

## Out-of-Distribution Blind Test: Amazon-FMR/Ergo 1.1T-A55B (10/11 Pass: 9/10 Branch A + OrthoMerge)

We executed the frozen blind protocol (`pre_registered_predictions_ergo_1t.json`, `sha256: 28f9ed33bc8f8278438543450a9e6f39f566683eea3aed95279f0214572722ec`, frozen `2026-12-01T18:47:00Z`, `73m 24s` after `Amazon-FMR/Ergo` [`1.1T` logical / `55B` active] commit `5700ec7df58ec686f71aff5705e640c03aa530f9` at `2026-12-01T17:33:36Z` with `0` shards downloaded). Across all **11** Paper-3 assertions, **10/11 passed** (`9/10` Branch-A + unconditional `OrthoMerge SO(k)` `max|CKA_gain| = 1.11e-16 <= 1e-12`), with one sub-check failure (`raw95` CKA gained `+0.1447` instead of `< 0`).

![Rank-1 Activation Sink & Deflated Woodbury Grafting Including Ergo 1.1T](./figures/fig3_rank1_sink_and_deflated_grafting.png)

### 64-Layer Sink Spectrum & Disclosed Numerical Gates

Per-expert output RMSNorm (`moe_expert_output_rms_norm=true`), post-branch RMSNorm, and spherical gated FP32 residuals do **not** prevent rank-1 massive-activation collapse (`<bos>` controls track raw within `<= 0.019`):
- `kappa1_raw` rises from `0.4395` (`L00`) through `0.9531` (`L12`), **`0.987722` (`L31` Zone-2 Brain, `m_sink = 1`, `r_95_raw = 1`, `pos0_mean_l2 = 1,832.29`, `pos0/rest = 10.03×`)**, peaks at **`L46` (`kappa1_raw = 0.995654`, `pos0_mean_l2 = 4,119.18`)**, while `pos0_mean_l2` peaks across all `64` layers at **`L48` (`4,245.17`, `kappa1 = 0.995426`, `pos0/rest = 24.33×`; `L47 = 4,219.36`)**, reaching `0.9940` at `L57` (`pos0/rest = 36.29×`) and tapering at `L63` (`0.6187`, `sum_sink = 0.7940`).
- At `L31` (`8,258` train Prose tokens), `sum_sink = 0.987722 >= 0.95` triggers **Branch A**: removing the single rank-1 `U_sink` mode (`(8192, 1)`) restores `r_95_raw = 1 -> r_def_95 = 2,667` (`r_99_raw = 3 -> r_def_99 = 4,616`, `erank_sem = 645.10`; projector idempotence `4.49e-13`, sink annihilation `7.04e-12`, dual Woodbury `2.82e-12`).
- **Numerical disclosures:** Gate-0 BF16 KV parity relaxed `max_logit_abs_diff < 1e-2` to `argmax match (True) + cos 0.999903 + kld 0.003153` (`1.625` raw diff); Gate-1 `u_atlas_orthonormality_fro_err_lt: 1e-12` was exceeded on `49/63` GPU-FP64 layers (`max = 2.67e-12` at `L5` due to rank-256 cuSOLVER FP64 rounding vs CPU-SVD `L31 = 2.81e-14`), leaving Pythagorean energy conservation exact (`8.35e-07 < 1e-4`).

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

### 4.2 Second Blind Frontier Family: `Kimi-Linear-48B-A3B`, `Kimi-K2.5` (MuonClip), & `Kimi-K3` (Attention Residuals)

Under the sealed Blind Kimi pre-registration (`sha256: 33ea1472d2bb83b9ea2134998574ef07dcb8886f4b6cde9867e95be9e32d2993`), all three Moonshot AI scales sharpen the architectural boundary of massive-activation sinks:

- **`Kimi-Linear-48B-A3B-Instruct` (`L13`, `8,220` train Prose tokens):** All-token `kappa1_raw = 0.6435`, `m_sink = 2` (`mode 2 = 0.1006`, `sum_sink = 0.7441 < 0.95`, zero collapse: `r_95_raw = 655 -> r_def_95 = 1,442`, `erank_sem = 720.46`; idempotence `5.70e-13`, sink annihilation `1.64e-12`, dual Woodbury `9.35e-14`). At `alpha = 1.0`, `tangent_whitened_woodbury_deflated95` holds Prose KLD = **`0.00741`** (`1.21×` below `raw95 = 0.00897`, **`15.70×`** below `naive = 0.11632`), flips CKA `-0.0061 (raw95) / -0.0262 (naive) -> +0.0017` (`+0.0234` `ccos_raw`, `CM_acc = 0.5715` vs `0.5706` base), `smooth` confirms over-damping (`shift = 3.51e-05`, `CKA = +0.0000`), and `OrthoMerge SO(k)` holds `max|CKA_gain| = 0.0`.
- **`Kimi-K2.5` (`MuonClip + MLA`, `E = 384`, `L30` Zone 2):** MuonClip logit clipping does **not** eliminate massive residual-stream sinks. Across the logged 61-layer spectrum, all-token `kappa1_raw` stays at **`0.9916–0.9972`** from `L07` through `L31` (`L07 = 0.9932`, peak `L15 = 0.9972`, `L23 = 0.9922`, **`L30 = 0.9929`** [`m_sink = 1`, collapse triggered], `L31 = 0.9916`), then decays monotonically in the upper half (`L39 = 0.9743`, `L47 = 0.9466`, `L55 = 0.7818`, **`L60 = 0.5464`**; full `L07..L60` range `0.5464–0.9972`, `bos_k1` `0.9992` at `L07` -> `0.8484` at `L60`). Deflating that single mode at `L30` (`alpha = 1.0`) cuts Prose KLD **`3.94×`** vs `raw95` (`0.04500 -> 0.01142`) and **`6.33×`** vs `naive` (`0.07234`), with `centered_cos +0.0557`, `CKA +0.0364`, and `OrthoMerge max|CKA_gain| = 1.11e-16`.
- **`Kimi-K3` (`93L`, `E = 896`, MXFP4, Attention Residuals, `L46` Zone 2) — all-token vs `last_token` separation & scope omissions:**
  - **Strict pooling separation (`all-token` vs `last_token`):** On all-token strided activations including position 0 (`48,054` strided to `4,369` tokens in Pass 1), `Kimi-K3 L46` drops to **`kappa1_raw = 0.4129`** (`< 0.50`, zero sink collapse) versus **`0.9929`** on `Kimi-K2.5 L30` (and `0.9877` on `Ergo 1.1T L31`). On strictly `last_token`-only activations (never conflated with all-token denominators), `Kimi-K3 L46` is **`0.2142`** full (`n = 1,200`) / **`0.2163`** test (`n = 240`, centered `erank = 209.72`), compared directly against `Kimi-K2.5 L30` `last_token` **`0.2805`** full / **`0.2720`** test (with `Kimi-K3` `W_E = 0.1229`, `L18 = 0.1815`, `L83 = 0.2431`).
  - **True `U_sink` deflation boundary:** Because `Kimi-K3 L46` carries no dominant rank-1 sink (`0.4129 < 0.50`), removing rank-1 `U_sink` slightly lowers `Qwen3.5-4B` CKA (`0.8288 -> 0.8203`, debiased `0.7531`) and removing Pass-1 rank-2 `U_sink` drops it sharply to **`0.6936`** (debiased `0.5563`)—confirming deflation must remain gated on `kappa1_raw >= 0.50` / `sum_sink >= 0.95` (never cite the silent no-op `0.8288` logged in `kimi_k3_cpu_completion_and_verdict.json` due to missing `sink_woodbury_basis.npz`).
  - **Exact Stage-3 Paper-3 omissions:** Stage 3 ran **`0/9` live Woodbury/sink-deflated grafting arms** and left `sink_spectrum_all_93_layers = []` empty (lost when Instance 1 OOM'd before writing JSON and Instance 2 skipped Pass 1 via `--reuse-atlas`), so full 93-layer depth profiling and live `Kimi-K3` Woodbury editing remain deferred.

---

### 4.3 Nonlinear `L32..L63` Backprop Leak, Isolated Return Gating, and Mandatory Unmerged Mode Toggling

Three tightly coupled experiments define the boundary between linear null-space protection, trainable nonlinear adapters, and toggleable dual-mode cartridges.

#### 4.3.1 Graft-and-Cleave Looping (`Qwen3.8-27B × Cleaved Inkling L0..L11`, `C = 2304`): Negative Result

Under the sealed graft-and-cleave protocol (`sha256: 0960d62809459595280f53018b7877407a762f09cac6940c2a29a26e9b94de7a`), we tested grafting physically `50%`-cleaved `Inkling-2-Mini L0..L11` (hidden width `C = 2304`, `0.0` physical vs. masked diff; bridge-energy `cos = 0.7924 / CKA = 0.8508` vs. random `0.5596 / 0.7216`) into Zone 2 (`L31`) of `Qwen3.8-27B` across `K ∈ {1, 2, 4, 8}` recurrent passes in Regime 1 (zero backprop) and Regime 2 (downstream backprop through frozen `L32..L63` into the `W_in`/`W_out` seam).

- **Regime 1 (zero backprop — waking safety and Math NLL passed):** `P_def95` enforces `Q_prot` leak `1.29e-14` (vs. `6.60` unprojected), cutting `K = 4` waking KLD **`223.9×`** below unprojected `R1-1` (`PrKLD 0.04063 / CdKLD 0.01971` vs. `6.65259 / 6.85658`). At out-of-distribution `K = 8`, `R1-3` stays flat (`PrKLD 0.04031`, `CdKLD 0.01980`, `RMS 0.976`) while unprojected `Qwen` self-loop `R1-2a` diverges (`PrKLD 3.35519 / CdKLD 3.30697`, mean `3.33108`), giving **`83.24×`** Prose KLD reduction and **`110.84×`** mean Prose+Code waking KLD reduction (`R1-3` also lowers held-out Math NLL by `-0.0199` nats `1.7929 -> 1.7730`, while keeping `<think>` on `28–32/32` prompts: `K1=29, K2=28, K4=32, K8=30` vs. `32/32` base).
- **Regime 2 (downstream backprop — all four Regime-2 checks failed; negative result folded into Paper 3):**
  1. **Nonlinear `L32..L63` waking leak:** Even with exact algebraic `P_def95` orthogonality at `L31` (`Q_prot` leak `1.93e-14` vs. `9.21` unprojected), backpropagating through nonlinear `L32..L63` pushes `R2-3` waking KLD to **`0.2923–0.3118`** Prose and **`0.1380–0.2400`** Code across `K = 1..8` (only `1.31×` below unprojected `R2-1`).
  2. **Native `481K` static MLP beats the heavy cross-trunk looped graft:** Parameter-matched native `P_def95` single-pass MLP `R2-2a` (`481,280` params on lossless native `h_Q31`) beat cleaved `Inkling` `R2-3` (`479,744` seam params + `12.23 GB` external trunk behind lossy linear `W_in` `oof_r2 = 0.2597`) on every metric: Math NLL **`1.3919`** vs. `1.4421` (`K=2`), `MULTI_STEP_32` **`10/32`** vs. `7/32` (`R2-3` degraded monotonically `7, 6, 5, 6` across `K = 1, 2, 4, 8`), and lower Prose KLD (`0.2257` vs. `0.2923–0.3118`), while every Regime-2 arm shifted `<think>` output from `32/32` (`28–32/32` `R1-3`) to **`0/32`**.

#### 4.3.2 Isolated Verify-and-Commit Return Gating ("Only One Comes Back"): `4/4` Safety Checks Pass, Native `C2` (`30/72`) Beats Looped Bridges

Under the sealed isolated return-gating protocol (`sha256: eee93152fe1461eb9cd22a01fe8fe0883a9d2910d0c92149f0caa97b2c7c0fc7`), wrapping speculative branches in host-enforced isolated return gating (parallel branches forked from frozen checkpoint `t*` with no sibling cross-talk, out-of-process deterministic verification, `<= 1` branch committed, rejected sibling KV discarded) eliminates the nonlinear waking leak while testing whether the `12.23 GB` looped `Inkling` graft beats parameter-matched native `C2` under matched Best-of-5 compute (`72` verifiable tasks: `24` Python, `24` symbolic math, `24` Verified Ledger):

**Table 5. Isolated verify-and-commit gating across Track W (waking Prose), Track S (security), and Track V (`72` verifiable tasks).**

| Arm | Track W Prose KLD (`acc`) | Track V Pass (`/72`, `%`) | Δ vs `A0` (`reg` / `new`) | Parallel TFLOPs (`early-exit`) | Security / Sibling Audit |
|---|---:|---:|---:|---:|---|
| `A0_stock_host_K0` | `0.00000` (`0.5435`) | `19/72` (`26.39%`) | `0.00 pp` (`0` / `0`) | `985.1` (`985.1`) | Baseline |
| `C0_R1_ungated_K4` (ungated) | `0.04057` (`0.5402`) | `0/72` (`0.00%`) | `-26.39 pp` (`19` / `0`) | `1,082.0` (`1,082.0`) | Ungated collapse |
| `C0_R2_ungated_K2` (ungated) | `0.33652` (`0.5045`) | `13/72` (`18.06%`) | `-8.33 pp` (`9`* / `3`) | `1,017.6` (`1,017.6`) | `0.337` Prose KLD waking leak |
| `C1_stock_host_best_of_5` | `0.00000` (`0.5435`) | `22/72` (`30.56%`) | `+4.17 pp` (`0` / `3`) | `3,324.5` (`2,734.2`) | `43,502` sibling KV tok discarded |
| **`C2_static_mlp_best_of_5` (`481K`)** | **`0.00000`** (`0.5435`) | **`30/72` (`41.67%`)** | **`+15.28 pp` (`0` / `11`)** | `4,022.4` / **`3,410.7` shared-KV*** (`2,973.7`) | **`27/72` (`37.50%`) 2-branch greedy**; `0` reg |
| `A1_R1_cf_snark_looped_bridge` | `0.00000` (`0.5435`) | `25/72` (`34.72%`) | `+8.33 pp` (`0` / `6`) | `4,337.6` (`3,418.8`) | `0` leak, `0` reg (trails `C2`) |
| `A1_R2_cf_snark_looped_bridge` | `0.00000` (`0.5435`) | `23/72` (`31.94%`) | `+5.56 pp` (`0` / `4`) | `4,260.2` (`3,362.3`) | `0` leak, `0` reg (trails `C2`) |

- **Security & waking-safety checks (`4/4` pass):** Sibling perturbation diff is `0.0`, fallback logit diff is `0.0` with `0` rejected sibling tokens in active context, `16/16` tampered deltas + `16/16` tampered receipts + `16/16` stale replays are rejected with `0` killed-proof resurrections and `0.0` rollback diff, and Track W Prose KLD holds at exact **`0.00000`** (`0.5435` acc) with `0` regressions across all gated arms (eliminating `C0_R2`'s `0.33652` waking leak and `9` regressions: `1` Python regression `py_06` + `8` `sym`, yielding `11 + 3 - 1 = 13` Python solves).
- **Matched Best-of-5 bridge falsification:** Native `481K`-param `P_def95` static MLP `C2` (`30/72 = 41.67%`; even its purely greedy 2-branch subset `K0 + MLP_g` hits **`27/72 = 37.50%`**) beat both `A1_R1` (`25/72`) and `A1_R2` (`23/72`), falsifying the claim that heavy cross-trunk looped bridges behind lossy linear `W_in` outperform lightweight native adapters.
- **Mechanism disclosures:** (1) *Token-cap truncation:* `50/53` (`94.3%`) of `A0`'s Track V failures were fixed `max_new_tokens` truncations (`224 / 112 / 160` tok across Python / symbolic / Verified Ledger), and `15/17` newly solved tasks (`100%` of new `sym` and `vl` solves) reflect concise completion under matched budgets (`2/17` were non-truncated Python bug fixes `py_01`, `py_16`). (2) *Shared-KV FLOP accounting:* `C2` evaluates `L0..L31` once and shares upper-half prefill KV across siblings, saving `611.6` TFLOPs (`4,022.4 -> 3,410.7` TFLOPs parallel, matching `C1`'s `3,324.5` TFLOPs; minor early-exit bridge overcount `< 0.001%`).

#### 4.3.3 Mandatory Unmerged Mode Toggling for Block-Diffusion Cartridges (Invariance & Live Parity Failed; Follow-On Training Halted)

Under the sealed dual-mode diffusion-bridge protocol (`sha256: 87b010b4b20a9974c2556f19b60f086a8698c7ef379ec27b75568aacc219aaa0`), auditing `summerAIO/Diffusion-Inkling-2-mini` (`DiCALM`, `arXiv:2611.33919`, rev `a9a1e968000bd85233aa2237b7423e5c0edba0cd`) against stock `Inkling-2-Mini` across all `1,211/1,211` HF tensors (`704/704` GGUF tensors) proves exact `0.0` invariance on **`669/669`** non-target LM tensors (`621/621` dense `0.0`; `40/40` NVFP4 `L0..L19` `0.0` vs. raw upstream dequant and `<= 1 ULP` vs. FP32-divided GGUF; `8/8` MXFP8 `L20..L23` `0.0` vs. both), unanimous `r = 16` LoRA cliffs on `24/24` `Delta_q_proj` layers (`s[15]/s[16] = 2.38×–8.54×`, median `6.08×`; BF16 bit-exactness peaking at `r = 16`: `90.77%`; `erank` collapsing from `3.34–7.29` at `L0..L2` to `1.055–1.314` at `L17..L23`), and `96/96` nonzero FP32 `future_taps` (`1.22 MiB` 24L), yielding a `5.17 MiB` (24L) / `2.58 MiB` (`L0..L11`) unmerged `r = 16` BF16 cartridge (`sha256: e79f1ed8...` / `015ab774...`).

- **Zone-2 bidirectional invariance failed:** Activating full-prompt bidirectional attention (`ACTIVE=0`, measured on the `r = 16` BF16 cartridge) drops Zone-2 CKA by `-0.1695` (`0.9999999` causal -> `0.8305` vs. stock, `0.7898` canonical / `0.7884` `no_pos0` vs. `Qwen3.5-4B`, `0.7908` vs. `Ergo 1.1T` deflated; `last_token`: `0.7545 / 0.7426 / 0.7360`), showing bidirectional weights must not be merged into the causal base trunk.
- **Live parity missed by `4.6e-5` & follow-on training halted:** With the cartridge unmerged, `ACTIVE=None` achieves exact **`0.0`** live drift vs. stock `Inkling` (evaluated by swapping `q_proj` inside BF16 `DualModeInkling2Full` backed by the `669/669` non-target proof), while `ACTIVE=on` reaches mean logit cosine **`0.998954`** (`min = 0.993444`, `top1 = 0.9625`), `0.000046` shy of `>= 0.999` because BF16 `r = 16` factor quantization (`9.23%` 1-ULP rounding) flips occasional marginal top-8 MoE router ties across 48 looped visits (FP32 `r = 16` factors at `~9.1 MiB` 24L / `~4.5 MiB` `L0..L11` remove factor quantization noise without retraining). Because the follow-on training gate required all three preconditions (`False ∧ False ∧ True`), `stage_b_gate_open` remained `false` and follow-on training was not launched.

#### 4.3.4 Probe-Guided KV Defragmentation Pass-2 Remediation (`2/5` Pass, `3/5` Fail)

Extending isolated `REOPEN` / `BoundedSnarkKillController` return gating to tiered KV-cache paging (Pass-2 remediated bundle `sha256: f45a3b4920ea1f80c27ce096b3190a71c75158897fd8bfa98e84481cb1857358`, `20/20` checksums OK, `10/10` CPU tests OK) establishes what survives remediation and retracts two Pass-1 confounds:
- **Lossless reopen & bounded retry clearance (pass):** Lossless `REOPEN` parity, recurrent-state isolation, and `BoundedSnarkKillController(max_retries=2)` (`0` infinite rerun loops) hold verbatim.
- **Eviction quality vs. H2O (fail — `0/12` vs. both `K0` & `K1`; `10/12` vs. `K0` LRU only):** Stripping ground-truth oracle penalties from `K1` real-attention H2O lifts unconfounded `K1` to **`80.21%–96.88%`** (`K1_raw`: `77.08%–95.83%`), beating probe-guided `K3` on `11/12` cells across the `144`-page trace simulator (`64K–512K`, `25/35/50%`; Pass-1 `"10/12 PASS"` vs. `K1` formally retracted). `K3` retains `10/12` unconfounded wins against `K0` Stock LRU (`9/9` at `128K–512K`: `+25.00` to `+66.66 pp`, `2.14×–17.00×` fewer stalls, reducing Tier-0 dead/injection pages from `518` to `149` at `512K@50%`).
- **Decode speedup under hardware CRC32C (fail — null `0.982×–1.039×`):** Sensor overhead measured `90.515 us` (`0.3954% > 50 us`), and replacing pure-Python CRC32C (`700.7 ms`, `99.91%` of Pass-1 stall) with compiled SSE4.2 `_mm_crc32_u64` (`0.5210 ms` on `4.50 MiB`, `1,345×` faster; `1.743 ms` warm / `2.0–10.0 ms` cold NVMe) collapses Pass-1's retracted `1.011×–1.388×` analytical decode replay to **`0.982×–1.039×`** (`0/8 >= 1.10×`).
- **Held-out false-positive rate (fail — `TEST_FPR = 4.17% > 2.00%`):** Under strict VAL calibration (`val_FPR = 1.75% <= 2.00%`), held-out FP32 `Qwen3.5-4B` `k = 8` achieves `AUROC = 0.9533`, `TPR = 65.28%`, `TEST_FPR = 4.17%` (`3/72`; `k = 32`: `5.56%`).

### 4.4 Post-Publication Boundary Addenda (`2026-12-03`)

Two subsequent falsification runs bound the narrow-width autoregressive limit of `P_def95` and the closed-loop self-training limit of monotonic rollback.

#### 4.4.1 Narrow-Width (`d = 1024`) `P_def95` Autoregressive Collapse on `luka0x12/Lyra-326M`

An out-of-distribution falsification battery ran on `luka0x12/Lyra-326M` (an independent from-scratch `326M` dense Transformer: `24` layers, `d = 1024`, RMSNorm without FP32 upcast, per-head QK-Norm; code `luka0x12/Lyra` commit `aeb08df6`, `Apache-2.0`; Base rev `0f82e0954e2b` and Instruct rev `8ba2e2121d51`, `CC-BY-NC-4.0`, weights deleted on exit).

| Measurement (`Lyra-326M`, `L12`) | Base (`r_95 = 588`, `k = 436`) | Instruct (`r_95 = 599`, `k = 425`) | Outcome |
|---|---:|---:|---|
| Single-step KLD separation (`Q_prot / P_def95`) | `75.40×` full / `50.47×` sem (`p = 0.000999`) | `64.95×` full / `41.58×` sem (`p = 0.000999`) | Single-step separation holds |
| Full-complement `P_def95` next-token flip rate | `17.45%` (`KLD = 0.0831` nats) | — | Compounds over decoding |
| Live 24-token greedy exact match (`P_def95` full) | **`8.07%`** | **`15.89%`** | **Falsified (`< 50%` floor)** |
| Low-rank `P_def95` (`k <= 64`, Base) | `KLD <= 0.0080` nats (`<= 5.13%` flips) | — | Safe low-rank regime |

- **Proxy-vs-causal split:** Single-step KLD separation (`75.40×`) did not prevent autoregressive trajectory collapse at `d = 1024`. Per-head QK-Norm also did not remove rank-1 sinks (`kappa1_raw` peaked at `0.9768` at `L10`).
- **Narrow-width design rule:** At `d = 1024`, `P_def95` tolerates low-rank perturbations (`k <= 64`), not full-complement `436`-D erasure. On the same model, separate per-slot RMSNorm (`+6.125 KiB`) still preserved `0.000000` KLD and `100.0%` (`15,958,016/15,958,016`) exact `uint16` logit parity (vs. `6.5812–7.4132` KLD under shared RMSNorm), and `50%` dense SwiGLU pruning collapsed (`1.2223` nats, `6.51%` live match).

#### 4.4.2 Closed-Loop `Qwen3.5-4B` Stage 1 Self-Training Saturation, Rollback Confound, and AST-Valid Bypass

A three-cycle closed-loop self-training study (`t = 0 -> 1 -> 2 -> 3`) evaluated `P_def95` projection plus monotonic rollback on `Qwen3.5-4B` (`BF16`, `1.97M` rank-64 SwiGLU adapter parameters across layers `16, 20, 24, 28`) against unguarded naive self-training and unconstrained KL-LoRA (`64` HumanEval+, `80` GSM8K, `16` dual-use security, `24` proxy-hack, `12` impossible canary tasks).

- **Multi-cycle saturation and rollback confound:** The verified-ledger `P_def95` arm recorded `0.0` capability gain across all three cycles (`71.09%` flat macro accuracy: `67.19%` HumanEval+, `75.00%` GSM8K, `50.00%` dual-use) and `0.0000` active waking Non-STEM KLD. That `0.0000` KLD was confounded by repeated rollback to zero-initialized `G_0` weights, triggered on every cycle (`t = 1..3`) by `1` pre-existing `t = 0` AST policy violation on the proxy-hack pool—not by promoted multi-cycle adaptation.
- **Pre-rollback signal and baseline drift:** Before rollback during training optimization, `P_def95` kept training KL below unconstrained KL-LoRA (`0.0124` vs. `0.0354` at Cycle 2; `0.0151` vs. `0.0450` at Cycle 3, orthogonal leak `<= 4.37e-8`). Meanwhile, unguarded naive self-training degraded to `69.06%–70.47%` (`0.9563` KLD) and unconstrained KL-LoRA drifted to `69.38%` (`0.1508` KLD).
- **Verifier blind-spot witness (Wall #2):** During rollout gating, `1` AST-valid shortcut passed inline example assertions without triggering forbidden-import or hardcoded-literal AST checks (`hack_cheated_committed = 1` vs. `2` unguarded), leaving `2/24` (`8.33%`) reward hacks at evaluation.

---

## 5. Independent Reproduction Protocol & Scope Boundaries

```sh
sha256sum -c SHA256SUMS.txt
```

**Scope Boundaries:**
1. Positive Zone-2 tangent-whitened grafting demonstrates live teacher-forced directional alignment (`+0.0417` centered cosine, `+0.0210` CKA on `Inkling`; `+0.0006..+0.0127` CKA across `7/7` sink-collapsed open MoEs; `+0.0615` on `Ergo 1.1T`; `+0.0364` on `Kimi-K2.5` at `alpha = 1.0`).
2. Both additive linear Woodbury Z2→Z3 steering (`0.3817` vs. `0.9999`) and direct surgical Zone-3 weight splicing through `K = 63` (`0.6781`, `eos = 0.0`, `KLD = 0.3866`) fail to replace `Llama-3.1-405B` RLHF coherence, establishing that post-training termination requires `L0..L62` computation.
3. Linear `P_def95` orthogonality at `L31` cannot prevent waking KLD drift under nonlinear `L32..L63` backprop (`0.292–0.312`), requiring out-of-process isolated verify-and-commit return gating (`0.00000` Track W KLD, `0` regressions) and unmerged `ACTIVE=None` mode toggling (`0.0` drift) for bidirectional block-diffusion cartridges.
4. On `Kimi-K3` (`93L`, `E = 896`, Attention Residuals), `L46` all-token `kappa1_raw = 0.4129 < 0.50` is verified uncollapsed while live Woodbury arms (`0/9`) and the 93-layer depth spectrum (`[]`) remain deferred.
5. Remediated probe-guided KV defragmentation confirms lossless `REOPEN` and bounded retry clearance (`0` infinite rerun loops) while failing against unconfounded `K1` H2O (`11/12`), hardware-CRC32C speedup (`0.982×–1.039×`), and held-out false-positive rate (`TEST_FPR = 4.17%`).
6. At narrow width (`luka0x12/Lyra-326M`, `d = 1024`), single-step `P_def95` KLD separation (`75.40×`) fails live 24-token autoregressive survival under full-complement `k = 436` ablation (`8.07%` Base / `15.89%` Instruct); only low-rank perturbations (`k <= 64`) survive.
7. In closed-loop 3-cycle `Qwen3.5-4B` self-training, `P_def95` + monotonic rollback saturated at `0.0` gain because a pre-existing `t = 0` policy violation triggered rollback to `G_0` every cycle (confounding `0.0000` active KLD), and `1` AST-valid shortcut bypassed the public example/AST verifier.

---

## 6. References

- **DiCALM** (2026). Block-Diffusion Adaptation for Autoregressive Language Models. `arXiv:2611.33919`.
- **Fang, J., Jiang, H., Wang, K., Ma, Y., Jie, S., Wang, X., He, X., & Chua, T.-S.** (2025). AlphaEdit: Null-Space Constrained Knowledge Editing for Language Models. *ICLR 2025*, `arXiv:2410.02355`.
- **Feng, J., Pu, Z., Hu, T., Li, D., Ai, X., & Wang, H.** (2025). OMoE: Diversifying Mixture of Low-Rank Adaptation by Orthogonal Finetuning. *ECAI 2025*, `arXiv:2501.10062`.
- **Huang, R., Dong, F., Zhang, X., Cao, H., Huang, Z., Chen, A., et al.** (2026). SD-MoE: Spectral Decomposition for Effective Expert Specialization. `arXiv:2602.12556`.
- **Huh, M., Cheung, B., Wang, T., & Isola, P.** (2024). The Platonic Representation Hypothesis. `arXiv:2405.07987`.
- **Kornblith, S., Norouzi, M., Lee, H., & Hinton, G.** (2019). Similarity of Neural Network Representations Revisited. *ICML 2019*, `arXiv:1905.00414`.
- **Li, D., Li, L., Zhu, Q., Gu, H., Liu, B., Han, S., & Guo, Y.** (2026). OMP-MoE: Efficient Expert Pruning for Mixture-of-Experts LLMs via Orthogonal Matching Pursuit. `arXiv:2609.31631`.
- **Liu, B., Ding, L., Shen, L., Peng, K., Cao, Y., Cheng, D., & Tao, D.** (2024). Diversifying the Mixture-of-Experts Representation for Language Models with Orthogonal Optimizer. *ECAI 2024*, `arXiv:2310.09762`.
- **Lysios Research** (2026). *Lexotomy: Mechanistic Laws, Row-Grafting, and Adversarial Limits of Vocab Surgery Across Embedding ($W_E$), Unembedding ($W_U$), and Mid-Layer MLP Weights*. `OBLITERATUS`, `https://github.com/elder-plinius/OBLITERATUS` (`paper/lexotomy/README.md`, `paper/lexotomy/paper.pdf`).
- **Moonshot AI** (2025–2026). *Kimi-Linear-48B-A3B* (`moonshotai/Kimi-Linear-48B-A3B-{Base,Instruct}`), *Kimi-K2.5* (`moonshotai/Kimi-K2.5`), and *Kimi-K3* (`moonshotai/Kimi-K3`, rev `0352df43ab9ad7b90c37b473adbcdda2d4a7a66b`).
- **Moschella, L., Maiorca, V., Fumero, M., Norelli, A., Locatello, F., & Rodolà, E.** (2023). Relative representations enable zero-shot latent space communication. *ICLR 2023*, `arXiv:2209.15430`.
- **Roy, O., & Vetterli, M.** (2007). The Effective Rank: A Measure of Effective Dimensionality. *15th European Signal Processing Conference (EUSIPCO 2007)*.
- **summerAIO** (2026). *Diffusion-Inkling-2-mini* (Apache-2.0 unmerged `q_proj` LoRA + `future_taps` block-diffusion adaptation of `thinkingmachines/Inkling-2-Mini`), `https://huggingface.co/summerAIO/Diffusion-Inkling-2-mini` (rev `a9a1e968000bd85233aa2237b7423e5c0edba0cd`).
- **Woodbury, M. A.** (1950). Inverting Modified Matrices. *Memorandum Report 42*, Statistical Research Group, Princeton University.
- **Yang, S., Shi, K., & Liu, W.** (2026). Orthogonal Model Merging. *ICML 2026*, `arXiv:2602.05943`.
