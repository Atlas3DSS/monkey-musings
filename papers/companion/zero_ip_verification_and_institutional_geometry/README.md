# Zero-IP Boundary Verification and Institutional Geometry

Formal game-theoretic models, coalition simulations, blind multi-century empirical tests, and machine-checked proofs examining when cryptographic boundary verification restores cooperation—and when structural failures still cause breakdown.

## Overview

Intrusive treaty or AI safety inspections often force compliant actors to leak proprietary weights, blueprints, or strategic vulnerabilities (`c_ip`). Zero-IP boundary verification replaces raw disclosure with cryptographic compliance proofs (`c_ip = 0`).

Across formal equilibria, coalition simulations, and blind chronological tests on Swiss referenda, U.S. Congress roll calls, and V-Dem country-years, eliminating inspection leakage resolves bargaining breakdown only up to an echo-chamber correlation ceiling (`1 / rho`) and four irreducible failure walls. Verification systems must also remain human-custodied rather than deployed as unowned self-funding agents.

## Key Results

- **Bargaining separation and failure walls (Part I-A):** When leakage exceeds peaceful surplus (`c_ip > Delta_peace`), every Perfect Bayesian Equilibrium collapses into pooling breakdown (`1.00`). Setting `c_ip = 0` restores separating equilibria (`98.0%` of positive-surplus grid cells; breakdown falls to `1 - p`, `-40.0 pp` at stylized `p = 0.40`), while four structural walls break even zero-cost proofs: incompatible minimum demands (Wall #1), spoofed physical oracles (Wall #2), exogenous power shifts forcing preventive war on `49.3%` of the grid (Wall #3), and correlated domestic monoculture (Wall #4).
- **Coalition saturation and conformal calibration limits (Part I-B):** Under cross-lab blindspot correlation `rho = 0.15`, `M = 6` diverse labs reach `3.43` effective detectors (`51.4%` of the `6.67` asymptote); forking `6` base families into `50` correlated clones (`3.70`) trails `12` diverse labs (`4.53`). Splitting into `3+3` silos sacrifices `46.15%` of the coalition gain, while sharing only exploit hashes and tripwires recovers `65%–68%`. Zero-IP sensors (`8 KiB`) sustain `100%` repeated-game cooperation where raw weight sharing drops to `0%`, and split-conformal gating cuts DoS false positives to `2.002%`. However, finite-sample calibration variance pushed the worst of `32` cells to `2.61% > 2.25%` (`Beta(4, 196)`, `SD = 0.99 pp`), requiring `n >= 1,000–2,000` local calibration samples, and `50%` Byzantine stealth inversion reduces recall by `-31.3 pp`.
- **Sequential rollback and `2×2` governance dominance (Part I-C):** On `72` coding/reasoning tasks, stock best-of-5 (`30.56%`) implies correlation `rho_eff = 0.8003` (`1.190` effective attempts) versus `rho_eff = 0.4605` with static perturbation (`41.67%`), while the looped-bridge negative control failed (`34.72%` / `31.94%`). On `18` multi-hop trap tasks, sequential verify-and-rollback (`61.11%`) beats parallel fan-out (`27.78%`) by `+33.33 pp`—though a `10×` salience distractor stress test collapsed cascade exact match to `10.0%`. Batched boundary proving (`S* = 1`, Groth16 `1,415 ms` prove / `959 ms` verify) cuts proving overhead `7.34×–9.94×` over `10` internal steps. Only public verification paired with enforceable counterparty brakes (`(1, 1)`) achieves both liveness and safety in finite-state governance, though on Snapshot DAO votes (`n_test = 95`) the bootstrap `95%` CI crosses zero (`[-0.012, +0.225]`).
- **Blind institutional tests (`1789–2026`, Part II):**
  - *Swissvotes (`719` votes, pre-`2010` lock):* Frozen `1979–2010` parameters (`rho_cont = 0.8491`, `N_eff = 1.170 / 26`) predict unseen `2011–2024` variance moments within `0.816×–0.982×` vs `14.66×–16.82×` under naive independence. Collisions concentrate in `<= 5 pp` margins (`10/30` vs `0/85`, Fisher `p = 4.03e-07`), and `14/14` constitutional collisions obey the Urban–Rural sign law, while pre-vote type forecasting remains weak (`AUROC = 0.614`).
  - *UCLA Voteview (`119` Congresses, `22,783,415` votes, pre-`114th` lock):* Blind Ladha within-party variance holds to `0.78%` median error (`24` cells), and the `119th` Senate reaches `N_eff^PR = 1.47 / 101` (`rho = 0.870`). Lagged effective dimensionality outperforms seat margin by `+15.5%` standardized MAE (`+14.6%` / `+14.4%` ablations) but loses on `failed_vote_rate` (`+15.4%` worse MAE) and fails monotone Senate decline during the 1980s realignment (`6.80 -> 7.37`).
  - *V-Dem v16 (`202` countries, `28,092` country-years, pre-`2018` lock):* Only the interaction `x * y = -1.9407` protects regimes (`x = +0.6678, y = +1.3492, rho = +0.5712`); opaque vetoes collapse at `61.5%`. Top-Right regimes jumped `17×` in recent backsliding (`10.4%`), causing the primary `Q00 - Q11` panel gap check to fail (`[-2.61 pp, +18.95 pp]`) and leaving the 3-origin panel `ΔAUROC` null (`+0.0380 [-0.0331, +0.1086]`), alongside clean cross-sectional (`+0.0833`) and matched-era (`+0.1075`) gains.

## Quickstart & Verification

```sh
# 1. Verify SHA-256 integrity manifest
sha256sum -c SHA256SUMS.txt

# 2. Build and kernel-verify the three standalone Lean 4.36.0 libraries
(cd lean4/crisis_bargaining_pbe && lake clean && lake build && lake env leanchecker CrisisBargainingPBE && lake env lean CheckAxioms.lean)
(cd lean4/coalition_coop && lake clean && lake build && lake env leanchecker CoalitionCoop && lake env lean CheckAxioms.lean)
(cd lean4/pareto_snark_law && lake clean && lake build && lake env leanchecker ParetoSnarkLaw && lake env lean CheckAxioms.lean)

# 3. Verify reported numbers against local sibling source JSON bundles (when present)
python3 -B verify_paper_numbers.py --results-root ..
```

## Package Layout

- [paper_zero_ip_verification_and_institutional_geometry.md](paper_zero_ip_verification_and_institutional_geometry.md) — Main manuscript covering formal equilibria, simulations, blind empirical archives, failure walls, and custody boundaries.
- [lean4/crisis_bargaining_pbe/](lean4/crisis_bargaining_pbe/) — Lean `4.36.0` crisis-bargaining proof library (`CrisisBargainingPBE.lean`, `CheckAxioms.lean`).
- [lean4/coalition_coop/](lean4/coalition_coop/) — Lean `4.36.0` coalition saturation, repeated-game SPNE, and conformal safety library (`CoalitionCoop.lean`, `CheckAxioms.lean`).
- [lean4/pareto_snark_law/](lean4/pareto_snark_law/) — Lean `4.36.0` parallel scaling, sequential elimination, and `2×2` governance library (`ParetoSnarkLaw.lean`, `CheckAxioms.lean`).
- [figures/](figures/) — Eight `300`-DPI figures (`fig1_crisis_bargaining_pbe_phase.png` through `fig8_vdem_2x2_blind_test.png`).
- [verify_paper_numbers.py](verify_paper_numbers.py) — Stdlib script checking reported figures against sealed JSON bundles.
- [SHA256SUMS.txt](SHA256SUMS.txt) — SHA-256 manifest for manuscript, Lean sources, figures, and verifier.

## Upstream Data & Licenses

- **Swissvotes (`1848–2026`):** Année Politique Suisse, University of Bern (`https://swissvotes.ch/page/dataset`).
- **UCLA Voteview (`1789–2026`):** Lewis, Poole, Rosenthal, Boche, Rudkin & Sonnet (2026), *Voteview: Congressional Roll-Call Votes Database* (`https://voteview.com/`).
- **V-Dem Country-Year Dataset v16 (`1789–2025`):** Coppedge et al. (2026), `https://doi.org/10.23696/vdemds26` (`vdeminstitute/vdemdata` tag `V16`, commit `f4dd26922e658442524dfd954bf14f7ebe622d5d`), dataset **CC-BY-SA-4.0**, R wrapper **GPL-3.0**.
- **Lean `4.36.0` & `leanchecker`:** Apache-2.0. Standalone proofs and package text released under MIT / Apache-2.0 (V-Dem derived tables and Figure 8 carry **CC-BY-SA-4.0** share-alike attribution).
