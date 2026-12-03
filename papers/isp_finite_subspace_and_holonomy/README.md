# Finite-Depth Subspace Obstructions, Blind Steady-Hum Cross-Talk Scaling, and Flat-Bundle Cross-Architecture Geometry

Standalone public paper, `22` machine-checked Lean 4.36.0 theorems across two zero-Mathlib libraries, automated programmatic digit-parity verifier, and five 300-DPI figures for:

> **Finite-Depth Subspace Obstructions, Blind Steady-Hum Cross-Talk Scaling, and Flat-Bundle Cross-Architecture Geometry**

## Key Results

- **Constructive IEEE-754 RNE & strictly contractive BF16 collapse (Part I):** `16` standalone Lean 4.36.0 + `leanchecker` theorems prove exact binary round-to-nearest-even (`fl_rne`), submultiplicative telescoping, and heterogeneous nonlinear Lipschitz composition (`0` Mathlib, `0` `sorry`). On strictly contractive `d = 3, Q = 171` sweeps (`max ||S||_2 = 0.814472 < 1`), dense rotated BF16 error scales as $\Theta(u/\varepsilon^2)$ (slope `-2.0004`, `R^2 = 0.999999`), and a BF16-only fit on the genuine IEEE `O(1)`-background probe predicts held-out precision boundary shifts to four digits (`FP16 2.8254×` vs. $\sqrt{8}$, `FP32 255.79×` vs. `256×`).
- **Complete fail-to-retest arc for cross-family cross-talk & 6-family bitwise repair (Parts I & II):** Initial blind peak-spike (`L_inf`) $1/T$ prediction failed **`0/8`** (`pred/obs` `0.092×..0.333×`, `16/16` conservative floor). Switching to within-family fixed-effects `L_2` RMS ("steady hum") and retesting strictly blind on three new Apache-2.0 architectures (`TinyLlama-1.1B`, `OLMo-2-0425-1B`, `Pythia-1.4B`) hit **`12/12`** tight `±1.5×` (`0/12` severe false-safe; `0.5×` floor `12/12` safe; `6`-family spread `2.04×` vs. `4.85×` for `L_inf`). Separate per-slot normalization (`+4.125` to `+12.250 KiB` BF16; `2×` per-site bytes for `LayerNorm`) achieved **`KLD = 0.0`**, **`100.00%`** bitwise match, and **`0/512`** persistent & scratch BER on all **`6/6`** model families (`14/14` FP32/BF16 runs) across Pre-Norm RMSNorm, Post-Norm RMSNorm (+ QK-Norm), and Parallel LayerNorm.
- **17-LLM flat-bundle holonomy null & local multi-chart transfer (Part III):** `6` standalone Lean 4.36.0 + `leanchecker` theorems formalize flat connections, orthogonal sheaf Dirichlet energy, and Householder $O(r)$ transport. Across `17` LLMs up to `1.45T` (`680` triangles), Zone-2 cycle holonomy lies inside estimation noise (`0.57×` full-pipeline noise at `r = 64`, `NULL`), explaining why flat global hubs (`M2`) achieve `0.996` in-distribution `QMD` AUROC and stay most resilient under domain shift, while real cross-architecture geometric gain lives in piecewise-local concept charts (`M4`: **`+5.66 pp`** at `r = 64`, **`+4.60 pp`** at `r = 128`).

## Package Layout

- [paper_isp_finite_subspace_and_holonomy.md](paper_isp_finite_subspace_and_holonomy.md) — Main standalone paper with plain-English Two Rooms summary, complete formal/empirical scorecards, honest failures/nulls, and 5-minute reproduction guide.
- [lean4/isp_strict_v3/](lean4/isp_strict_v3/) — Standalone Lean 4.36.0 library (`IspStrictV3.lean`, `CheckAxioms.lean`, `lakefile.toml`, `lean-toolchain`; `16` theorems).
- [lean4/hilbnet_holonomy/](lean4/hilbnet_holonomy/) — Standalone Lean 4.36.0 library (`HilbNetHolonomy.lean`, `CheckAxioms.lean`, `lakefile.toml`, `lean-toolchain`; `6` theorems).
- [figures/fig1_contractive_bf16_collapse.png](figures/fig1_contractive_bf16_collapse.png) — Strictly contractive BF16 collapse and $\Theta(u/\varepsilon^2)$ precision scaling (300 DPI).
- [figures/fig2_coactive_and_causal_scaling.png](figures/fig2_coactive_and_causal_scaling.png) — Co-active execution, causal amplitude intervention, and initial blind `L_inf` fail (300 DPI).
- [figures/fig3_blind_l2_rms_and_6family_repair.png](figures/fig3_blind_l2_rms_and_6family_repair.png) — Fresh blind `L_2` RMS `12/12` retest, 6-family spread, and 6-family separate-norm repair (300 DPI).
- [figures/fig4_multimodel_holonomy_matrix.png](figures/fig4_multimodel_holonomy_matrix.png) — 17-LLM pairwise cycle holonomy matrix and Control A noise floor (300 DPI).
- [figures/fig5_sheaf_convergence_and_transfer.png](figures/fig5_sheaf_convergence_and_transfer.png) — HilbNet sheaf spectral convergence and 4-way held-out transfer (300 DPI).
- [verify_paper_numbers.py](verify_paper_numbers.py) — Automated programmatic digit-parity verifier checking reported paper tables directly against sealed result JSONs.
- [SHA256SUMS.txt](SHA256SUMS.txt) — Integrity manifest across paper, Lean 4 sources, figures, and verification script.

## Quickstart & Verification

```sh
# 1. Verify SHA-256 integrity manifest
sha256sum -c SHA256SUMS.txt

# 2. Compile and kernel-verify both standalone Lean 4.36.0 libraries
(cd lean4/isp_strict_v3 && lake clean && lake build && lake env leanchecker IspStrictV3 && lake env lean CheckAxioms.lean)
(cd lean4/hilbnet_holonomy && lake clean && lake build && lake env leanchecker HilbNetHolonomy && lake env lean CheckAxioms.lean)

# 3. Optional (when local sibling result JSON directories are present): verify every reported numeric metric
python3 -B verify_paper_numbers.py --results-root ..
```

## Upstream Acknowledgements

- **HilbNet (MIT License):** Kartik Tandon, Julian Gould, Tanishq Bhatia, Francesca Dominici, Alejandro Ribeiro & Claudio Battiloro, *"Consistent Geometric Deep Learning via Hilbert Bundles and Cellular Sheaves"* (NeurIPS 2026 Spotlight, `arXiv:2605.06395`, `https://github.com/clabat9/hilbnet`).
- **Differential `(12, 4)` GDN Exact-RAM Parameters (Apache-2.0):** Fermion Research, `https://github.com/fermionresearch/qwenlinux` (zero GPLv2 artifacts touched).
- **Plato's Key & Linear Hub Baselines (MIT License):** Stanford Hazy Research (*Plato's Key*) and `https://github.com/Ayan-Bandyopadhyay/platos-key-prompt-injections`.
- **Finite-Dimensional Lemma 3.1/3.2 Reference:** `2612.invariant-subspace-problem-counterexample` (unpeer-reviewed preprint; finite-dimensional scope only).
