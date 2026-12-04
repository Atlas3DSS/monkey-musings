# Finite-Precision Residual Isolation, Cross-Talk Scaling, and Linear Bridge Flatness Across 17 LLMs

Empirical study, five 300-DPI figures, programmatic digit-parity script, and supporting Lean `4.36.0` bounds examining finite-precision `BF16` cancellation, normalization interference in dual-stream transformer passes, cross-family cross-talk scaling, and linear alignment across `17` open-weight LLMs (`1B–1.45T`).

## Summary of Findings

- **BF16 background cancellation:** Adding a small $\varepsilon^2$ signal onto an order-one background rounds away in `BF16` (`1 + 1/1024 -> 1`). Rescaling by $\varepsilon^{-2}$ yields $\Theta(u/\varepsilon^2)$ error (slope `-2.0004`, `R^2 = 0.999999`, reaching `2.38e+09` at $\varepsilon = 10^{-5}$ under strict contraction $\|S\|_2 \le 0.814$), and a single-constant `BF16` fit predicts held-out `FP16` (`2.8254×`) and `FP32` (`255.79×`) shifts to four digits.
- **Shared normalization collapse vs. decoupled norms:** Routing a language stream and a high-magnitude memory stream through one shared `RMSNorm` or `LayerNorm` collapses text output (`KLD 6.19–10.67`, `0%–6.2%` top-1 match). Giving each stream dedicated normalization parameters (`+4.125` to `+12.250 KiB` `BF16`) mathematically decouples the denominators, guaranteeing `KLD = 0.0` and `100.00%` bitwise match by construction across all six tested model families (`14/14` `FP32` and `BF16` runs; `0/512` memory bit errors).
- **Cross-talk scaling (`0/8` peak-spike fail → `12/12` blind RMS pass):** Peak-spike (`L_inf`) $1/T$ prediction failed `0/8` on `SmolLM2` and `Granite-4.0-H-Micro` (`pred/obs` `0.092×..0.333×`). Switching to steady `L_2` RMS and testing blind on three new architectures (`TinyLlama-1.1B`, `OLMo-2-0425-1B`, `Pythia-1.4B`) hit `12/12` cells inside `±1.5×` with `0/12` severe false-safe errors (`12/12` safe under a `0.5×` floor; six-family spread `2.04×` vs. `4.85×` for `L_inf`).
- **17-LLM linear alignment (flat-bundle null vs. local charts):** Across `17` models (`680` three-model loops), linear Procrustes loop closure stays within estimation noise (`0.57×` of full-pipeline noise at `r = 64`), explaining why flat global hubs reach `0.996` in-distribution AUROC and hold up best under domain shift, while `K = 8` local tangent charts gain `+5.66 pp` (`r = 64`) and `+4.60 pp` (`r = 128`) on in-distribution retrieval.

## Package Layout

- [paper_residual_norm_isolation_and_linear_bridges.md](paper_residual_norm_isolation_and_linear_bridges.md) — Full technical note, result tables, honest failures/nulls, and limitations.
- [lean4/residual_isolation_bounds/](lean4/residual_isolation_bounds/) & [lean4/hilbnet_holonomy/](lean4/hilbnet_holonomy/) — Supporting standalone Lean `4.36.0` proof scripts for exact binary rounding, telescoping bounds, and orthogonal loop closure.
- [figures/](figures/) — Five 300-DPI figures (`fig1`–`fig5`).
- [verify_paper_numbers.py](verify_paper_numbers.py) — Programmatic digit-parity script checking all `288` reported metrics against sealed result JSONs.
- [SHA256SUMS.txt](SHA256SUMS.txt) — Integrity manifest for the package.

## Quickstart & Verification

```sh
# 1. Verify package checksums
sha256sum -c SHA256SUMS.txt

# 2. Build and check both supporting Lean 4.36.0 libraries
(cd lean4/residual_isolation_bounds && lake clean && lake build && lake env leanchecker ResidualIsolationBounds && lake env lean CheckAxioms.lean)
(cd lean4/hilbnet_holonomy && lake clean && lake build && lake env leanchecker HilbNetHolonomy && lake env lean CheckAxioms.lean)

# 3. Optional (when local sibling result JSONs are present): verify all 288 reported metrics
python3 -B verify_paper_numbers.py --results-root ..
```

## Upstream Acknowledgements

- **HilbNet (MIT License):** Kartik Tandon, Julian Gould, Tanishq Bhatia, Francesca Dominici, Alejandro Ribeiro & Claudio Battiloro, *"Consistent Geometric Deep Learning via Hilbert Bundles and Cellular Sheaves"* (NeurIPS 2026 Spotlight, `arXiv:2605.06395`, `https://github.com/clabat9/hilbnet`).
- **Differential `(12, 4)` GDN Exact-RAM Parameters (Apache-2.0):** Fermion Research, `https://github.com/fermionresearch/qwenlinux`.
- **Plato's Key & Linear Hub Baselines (MIT License):** Stanford Hazy Research (*Plato's Key*) and `https://github.com/Ayan-Bandyopadhyay/platos-key-prompt-injections`.
