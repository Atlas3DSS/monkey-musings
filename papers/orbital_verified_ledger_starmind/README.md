# Verified-Ledger Orbital Compute Swarms

**Epistemic Boundary (`ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`):** Simulation and analytical package examining blackout-invariant orbital conjunction leases, radiation-thermal compute efficiency, optical inter-satellite link (`ISL`) receipt rollups, and hash-only Space Traffic Management boundaries. Results come from CPU orbital/Monte Carlo simulations anchored to public orbital catalogs and terrestrial GPU benchmarks, alongside rational-arithmetic formal verification scripts—never flight-qualified spacecraft hardware.

## Overview

Proliferated low-Earth orbit (`500–1,002 km`) constellations lose ground-gateway contact `94.78%–96.57%` of the time, incur `15 s` cross-seam laser acquisition delays, cross South Atlantic Anomaly (`SAA`) proton fluxes, and reject heat through finite deployable radiators (`175 kW / 160 m²`). Broadcasting trajectories all-to-all (`O(N^2)` consensus) saturates bandwidth and propellant reserves, causing collisions in `100%` of simulated nominal and stressed runs.

Replacing continuous `O(N^2)` trajectory broadcasts with disjoint space-time corridor leases and `128–200 B` `SHA-256` verification receipts cuts wire traffic `8,403×–21,504×`, achieves `0/360` simulated collisions across `70%` packet blackouts and correlated neural planner hallucinations, and improves single-stream verified throughput per kilowatt-hour and per square meter of radiator. We also report exact failure regimes: quiet batch-matched inference drops below `2×` (`1.77×–1.93×`), unverified prose escapes `100%` of normal-range weight flips without hardware SECDED ECC, sparse `72`-satellite networks fail the `95%` completion target at `92.00%`, and physical sensor/actuator faults break safety sharply once error exceeds software margin.

## Key Results

- **3D HCW orbital conjunction safety (Stage 1):** Across `360` nominal-actuator 3D Hill–Clohessy–Wiltshire episodes grounded in `CelesTrak 2026-12-02`, `nasa/astrobee` (`Apache-2.0`), ESA Kelvins CDM bounds, and `75 m × 30 m` formation geometry, disjoint corridor leases record `0/360` collisions (`min sep = 3.16 m >= 2.00 m`; `114.64 m >= 85.00 m` at `75 m` scale) under `70%` packet loss (`10 s` delay), `2%–5%` SEU flips, and identical neural hallucinations ($\rho = 1.0$). Wire traffic drops `8,403×–21,504×` (`4,502×` NACK-charged; `909×` all-6-lane charged) and propellant $\Delta v$ falls `10.4%–23.5%`, while physical faults trigger collisions at `δ_crit = 1.00 m` IMU bias, `a_crit = 0.012 m/s²` stuck thruster, and `20.0 m` CDM bias.
- **Radiation SEU & radiator efficiency (Stage 2):** Anchored to NASA AP9/NEPP fluxes and CODATA 2019 Stefan-Boltzmann (`340.96 K` two-sided average), cleaved `50%` hot-core inference with recurrent rollback yields `2.70×–5.75×` more verified tasks per `kW·hr` and `m²·hr` than uncheckpointed Stock and `8.14×–9.01×` over `3×` TMR across all `14` single-stream cells (`7,024.8×` vs TMR at `r_sdc = 1e-1`). Under quiet batch-matched mode, adaptive retries add ~`28%` overhead and yield only `1.77×–1.93×` (`< 2×`). Commit gates reject `10,000/10,000` (`100.00%`) KV/`M_t`/receipt upsets, whereas `50,000` normal-range `FP16` waking-weight flips cause `0%` `NaN`/`Inf` traps (`100.00%` prose escape), confirming hardware SECDED ECC plus `SHA-256` scrubbing (`18.78% -> 0.0115%` MC / `0.0113%` analytical, `1,633×` cut) remain mandatory.
- **Optical laser ISL rollups (Stage 3):** On a 144-satellite 6-shell constellation (`94.78%–96.57%` ground-gateway offline), `200 B` hash-chained receipts reach `100.00%` (`400/400`) 6-hop completion vs `2.50%` (`10/400`) for `13.06 MB` raw KV (`65,004.3×` measured per-hop compression). On a sparser `72`-satellite CelesTrak subset, completion caps at `92.00%` (`7.00%` coverage floor), and ephemeris-blind routing drops 6-shell completion to `94.75%`. Downstream `3`-hop cold-KV reopens breach `95%` SLA at `0.86%/hop` (`2.00%` pipelined for `13.06 MB`) and reach `1.0×` traffic parity at `33.33%/hop` (`13.06 MB`) / `4.65%–4.87%/hop` (cold archive).
- **Zero-IP Space Traffic Management & post-quantum hash receipts (Stage 4 + Section 6):** Machine-checked rational proofs establish blackout-invariant 3D safety, hash-only tamper immunity, $\rho = 1$ safety-over-liveness, two-sided `2×` thermal break-even `q ∈ (0.003247, 0.65)` vs `1×` TMR overtake `q = 0.825`, and sharp fault threshold $\delta_{\text{crit}} = \delta_{\text{margin}}$. Production Space Traffic Management receipts should instantiate on hash-based **STARKs / FRI** and **NIST FIPS 205 (SLH-DSA)**, while non-cooperative dead debris and deliberate kinetic ASATs remain outside cryptographic enforcement.

## Quickstart & Verification

```sh
# 1. Verify SHA-256 integrity manifest
sha256sum -c SHA256SUMS.txt

# 2. Build, leancheck, and axiom-audit the Lean 4.36.0 proof library
(cd lean4/orbital_verified_ledger && lake clean && lake build && lake env leanchecker OrbitalVerifiedLedger && lake env lean CheckAxioms.lean)

# 3. Verify reported numbers against local sibling simulation JSONs (when present)
python3 -B verify_paper_numbers.py --results-root ..
```

## Package Layout

- [paper_orbital_verified_ledger_starmind.md](paper_orbital_verified_ledger_starmind.md) — Main manuscript detailing simulation groundings, 4-stage empirical findings, honest failure modes, Zero-IP Global STM, and reproduction steps.
- [lean4/orbital_verified_ledger/](lean4/orbital_verified_ledger/) — Standalone core-Lean `4.36.0` verification library (`OrbitalVerifiedLedger.lean`, `CheckAxioms.lean`).
- [figures/](figures/) — Four `300`-DPI figures (`fig1_orbital_conjunction_and_blackout.png` through `fig4_formal_orbital_phase_boundaries.png`).
- [verify_paper_numbers.py](verify_paper_numbers.py) — Python-stdlib script verifying reported metrics verbatim against sealed stage JSONs.
- [SHA256SUMS.txt](SHA256SUMS.txt) — SHA-256 manifest covering manuscript, Lean sources, figures, and verification script.

## Upstream Data & Licenses

- **CelesTrak GP Catalogs (`2026-12-02` / `2026-12-03`):** T. S. Kelso (`https://celestrak.org/NORAD/elements/`).
- **NASA Astrobee (`Apache-2.0`):** `https://github.com/nasa/astrobee` (commit `bf43a42d5f89bf0679e51ab25e7a9b7800313e9c`).
- **ESA Kelvins CDM Benchmark:** Uriot et al. (2022), *Astrodynamics* 6(2), 121–140.
- **NASA AP9/NEPP & SpaceX FCC Public Filing:** NASA `AE9/AP9/IRENE`, NASA `NEPP` / IEEE `TNS`, SpaceX FCC File `SAT-LOA-20260108-000161` (`Nov 25, 2026`).
- **Lean `4.36.0` & `leanchecker`:** Apache-2.0. Standalone Lean proofs, verification script, figures, and manuscript text released under MIT / Apache-2.0.
