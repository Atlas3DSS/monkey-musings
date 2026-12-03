# Zero-IP Boundary Verification and Institutional Geometry: Machine-Checked Crisis Bargaining Equilibria, Coalition Cooperation, and Blind Multi-Century Empirical Tests

Standalone public paper, `62` machine-checked Lean `4.36.0` theorems across three zero-dependency libraries, automated programmatic digit-parity verifier, and eight `300`-DPI figures for:

> **Zero-IP Boundary Verification and Institutional Geometry: Machine-Checked Crisis Bargaining Equilibria, Coalition Cooperation, and Blind Multi-Century Empirical Tests**

## Key Results

- **Formal-IR crisis bargaining PBE, zero-IP coalitions & Pareto `(K*, S*)` allocation (Part I — `62` Lean `4.36.0` + `leanchecker` theorems):** Three standalone core-Lean libraries (`0` external dependencies, `0` `sorry`, `0` custom axioms) formalize: (A) the Fearon (1995) / Spaniel (2019) inspection-espionage dilemma (`16` theorems: `c_ip > Delta_peace` forces pooling breakdown `1.00`, while `c_ip = 0` opens a separating PBE cutting breakdown to `1 - p`, bounded by four exact failure walls `W1`–`W4`); (B) zero-IP coalition cooperation up to the Ladha $1 / \rho$ ceiling (`23` theorems: `M = 6` captures `51.4%` at `rho = 0.15`, `M = 50` clones `3.70` trail `M = 12` diverse `4.53`, `3+3` Thin CVE Bridge recovers `65%–68%`, zero-IP holds `100%` SPNE vs `0%` raw weight sharing, while honest **`H_C5b: FAIL`** exposes Vovk's `Beta(4, 196)` calibration variance `2.61% > 2.25%` vs `2.002%` grand mean, establishing the `n >= 1,000–2,000` sizing rule); and (C) Pareto `(K*, S*)` counterfactual allocation & finite-state 2×2 governance dominance (`23` theorems: `C1 rho_eff = 0.8003` vs `C2 0.4605`, sequential SNARK-Kill `+33.33 pp`, batched `S* = 1` Groth16 `7.34×–9.94×` speedup, unique `(1, 1)` dominance plus `4` constructive Byzantine counterexamples).
- **Strict chronological blind empirical evidence across three institutional archives (Part II):**
  - **Swissvotes (`1848–2026`, `719` votes, pre-`2010` lock):** Frozen `1979–2010` $1 / N_{\text{eff}}$ law predicts blind `2011–2024` variance moments within `0.816×–0.982×` vs `14.66× / 16.82×` naive `rho = 0` (`H_SW1: PASS`); narrow-margin collisions (`<= 5 pp`: `10/30` vs `> 10 pp`: `0/85`, Fisher `p = 4.03e-07`, `H_SW2: PASS`, distinguishing contemporaneous ballot-closeness envelopes `0.935 / 0.941` from true pre-vote type forecasting `0.614`); `14/14` (`100%`) legal double-majority collisions obey the Urban–Rural Wall #1 sign law (`H_SW3: CONFIRMED`).
  - **UCLA Voteview (`1789–2026`, `119` US Congresses, `22,783,415` votes, pre-`114th` lock):** Blind `114–119` within-party variance matches Ladha's formula to **`0.78%` median relative error** (`24` cells); `119th` Senate collapses to `N_eff^PR = 1.47 / 101` (`rho = 0.870`); frozen `M_neff_lag` beats raw seat margin by `+15.5%` standardized MAE (`+14.6%` / `+14.4%` auditor ablations, `H_VV2: PASS`), while honestly losing on `failed_vote_rate` (`+15.4%` worse MAE) and failing `VV1c` monotonicity on the 1980s Senate realignment (`H_VV1: PARTIAL 2/3`).
  - **V-Dem v16 (`1789–2025`, `202` countries, `28,092` country-years, pre-`2018` lock):** Frozen `<= 2017` `M2` learns the exact protective interaction `x * y = -1.9407` (`x = +0.6678, y = +1.3492, rho = +0.5712`); off-diagonal `Q01` Opaque Veto suffers `61.5%` backsliding (`+44.9 pp` over `Q11`). Preserves honest **`H_VD1: FAIL`** (`Q11` jumped `17×`, straddling `Q00 - Q11` CI) and **`H_VD2: NULL`** on the 3-origin primary panel (`+0.0380 [-0.0331, +0.1086]`) alongside clean `128`-nation cross-section (`+0.0833`) and strictly matched-era `M2_dual` vs `M0b_2000` (`+0.1075 [+0.0116, +0.2015]`, `ΔBrier = +0.0212 [+0.0075, +0.0376]`) wins plus named Wall #1–#4 country outliers (`H_VD3: PASS`).
- **Four Irreducible Failure Walls & Human-Custody Boundary (Part III):** Synthesizes Walls #1–#4 (Value-Invariant Mismatch, Lying Physical Oracle, Powell Commitment / Meta-Layer Capture / Kinetic Bypass, Correlated Audience Collapse) and proves why verifiable pay-for-proof metering must remain human-custodied rather than deployed as unowned self-funding agents.

## Package Layout

- [paper_zero_ip_verification_and_institutional_geometry.md](paper_zero_ip_verification_and_institutional_geometry.md) — Main standalone paper with Executive Summary, Anti-Trap Human-Custody Box, complete formal/empirical scorecards, honest fails/nulls, and 5-minute reproduction guide.
- [lean4/crisis_bargaining_pbe/](lean4/crisis_bargaining_pbe/) — Standalone Lean `4.36.0` library (`CrisisBargainingPBE.lean`, `CheckAxioms.lean`, `lakefile.toml`, `lean-toolchain`; `16` theorems).
- [lean4/coalition_coop/](lean4/coalition_coop/) — Standalone Lean `4.36.0` library (`CoalitionCoop.lean`, `CheckAxioms.lean`, `lakefile.toml`, `lean-toolchain`; `23` theorems).
- [lean4/pareto_snark_law/](lean4/pareto_snark_law/) — Standalone Lean `4.36.0` library (`ParetoSnarkLaw.lean`, `CheckAxioms.lean`, `lakefile.toml`, `lean-toolchain`; `23` theorems).
- [figures/fig1_crisis_bargaining_pbe_phase.png](figures/fig1_crisis_bargaining_pbe_phase.png) — Formal-IR crisis bargaining PBE phase planes (`P1`–`P2`, `W1`–`W4`) with empirical anchors (`300` DPI).
- [figures/fig2_coalition_saturation_1over_rho.png](figures/fig2_coalition_saturation_1over_rho.png) — Zero-IP coalition saturation up to $1 / \rho$, clone dilution, and Thin CVE Bridge (`300` DPI).
- [figures/fig3_coop_stability_and_conformal_safety.png](figures/fig3_coop_stability_and_conformal_safety.png) — SPNE stability basin, free-rider collapse vs ZK reciprocity, and Byzantine split-conformal safety (`300` DPI).
- [figures/fig4_pareto_ks_correlation_wall.png](figures/fig4_pareto_ks_correlation_wall.png) — Inverse-correlation ceiling, Parkinson $O(K^2)$ optimum, and Pareto `(K*, S*)` phase diagram (`300` DPI).
- [figures/fig5_governance_heckler_phase_map.png](figures/fig5_governance_heckler_phase_map.png) — Unified 2×2 governance dominance (Heckler's-Veto inverse) and 4-Wall Byzantine boundaries (`300` DPI).
- [figures/fig6_swissvotes_blind_test.png](figures/fig6_swissvotes_blind_test.png) — Strict blind Swissvotes multi-scale governance test (`1848–2026`, `300` DPI).
- [figures/fig7_voteview_congress_blind_test.png](figures/fig7_voteview_congress_blind_test.png) — Strict blind UCLA Voteview legislative correlation wall (`1789–2026`, `300` DPI).
- [figures/fig8_vdem_2x2_blind_test.png](figures/fig8_vdem_2x2_blind_test.png) — Strict blind V-Dem v16 202-country 2×2 governance phase map (`1789–2025`, `300` DPI).
- [verify_paper_numbers.py](verify_paper_numbers.py) — Automated programmatic digit-parity verifier checking reported paper metrics directly against sealed source JSONs.
- [SHA256SUMS.txt](SHA256SUMS.txt) — Integrity manifest across paper, Lean 4 sources, figures, and verification script.

## Quickstart & Verification

```sh
# 1. Verify SHA-256 integrity manifest
sha256sum -c SHA256SUMS.txt

# 2. Compile and kernel-verify all three standalone Lean 4.36.0 libraries (62 theorems)
(cd lean4/crisis_bargaining_pbe && lake clean && lake build && lake env leanchecker CrisisBargainingPBE && lake env lean CheckAxioms.lean)
(cd lean4/coalition_coop && lake clean && lake build && lake env leanchecker CoalitionCoop && lake env lean CheckAxioms.lean)
(cd lean4/pareto_snark_law && lake clean && lake build && lake env leanchecker ParetoSnarkLaw && lake env lean CheckAxioms.lean)

# 3. Optional (when local sibling empirical source JSON directories are present): verify every reported numeric metric
python3 -B verify_paper_numbers.py --results-root ..
```

## Upstream Data & License Acknowledgements

- **Swissvotes (`1848–2026`):** Année Politique Suisse, University of Bern (`https://swissvotes.ch/page/dataset`).
- **UCLA Voteview (`1789–2026`):** Lewis, Poole, Rosenthal, Boche, Rudkin & Sonnet (2026), *Voteview: Congressional Roll-Call Votes Database* (`https://voteview.com/`).
- **V-Dem Country-Year Dataset v16 (`1789–2025`):** Coppedge et al. (2026), `https://doi.org/10.23696/vdemds26` (`vdeminstitute/vdemdata` tag `V16`, commit `f4dd26922e658442524dfd954bf14f7ebe622d5d`), dataset **CC-BY-SA-4.0**, R wrapper **GPL-3.0**.
- **Lean `4.36.0` & `leanchecker`:** Apache-2.0. Standalone proofs and package prose released under MIT / Apache-2.0 (V-Dem derived empirical tables and Figure 8 carry **CC-BY-SA-4.0** share-alike attribution).
