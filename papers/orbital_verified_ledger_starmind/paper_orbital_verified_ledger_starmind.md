# Verified-Ledger Orbital Compute Swarms: Blackout-Invariant Conjunction Safety, Radiation-Thermal Compute Efficiency, Optical ISL Rollups, and Standalone Lean 4.36.0 Proofs

**Epistemic Boundary (`ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`):** Every claim in this paper is strictly partitioned across three layers: **Layer A** pins public orbital ephemerides, spacecraft flight configurations, space-radiation/thermal envelopes, and audited terrestrial silicon benchmarks (`CelesTrak 2026-12-02`, `nasa/astrobee` Apache-2.0, ESA Kelvins CDM bounds, NASA AP9/NEPP, SpaceX FCC File `SAT-LOA-20260108-000161` `AI1`); **Layer B** executes deterministic pure-CPU continuous-time 3D Hill–Clohessy–Wiltshire (`HCW`) and discrete-event radiation/ISL Monte Carlo simulations (**not flight-qualified hardware**, not a substitute for 6-DOF attitude/slosh/J2/drag flight software, proton-beam qualification, or spacecraft flat-sat testing); **Layer C** proves `23` standalone core-Lean `4.36.0` theorems (`49` audited declarations, zero external dependencies, zero custom axioms, independently checked via `lake env leanchecker`). Every gate failure, null sensitivity, and physical boundary is reported verbatim.

---

## Plain-English Overview: Air-Traffic Control in a 128-Byte Receipt

*(Boundary — `ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`: swarm, radiation, and laser results below come from CPU simulations anchored to public orbital catalogs and terrestrial GPU benchmarks, paired with `23` standalone Lean `4.36.0` theorems—not flight-qualified hardware.)*

Low-Earth orbit (`500–1,002 km`) breaks terrestrial swarm rules. Satellites lose ground-gateway contact `94.78%–96.57%` of the time, wait `15 s` to re-aim cross-seam lasers, cross South Atlantic Anomaly proton storms, and reject heat through a finite radiator (`175 kW / 160 m²`). Broadcasting trajectories all-to-all (`O(N^2)` consensus) saturates links and braking, drains propellant, and collides in `100%` of calm and stressed runs.

Air-traffic control in a `128`-byte `SHA-256` receipt eliminates all-to-all chatter. Each craft requests a pre-verified, non-overlapping space-time corridor lease backed by a safe-hold slot. Under `70%` radio blackout (`10 s` delay) or `64` planners hallucinating identically ($\rho = 1.0$), every craft finishes its cleared corridor or holds safely. Across `360` nominal-actuator 3D orbital episodes, Verified-Ledger leases logged `0/360` collisions (`min sep 3.16 m`), cut propellant $\Delta v$ by `10.4%–23.5%`, and compressed traffic `8,403×–21,504×` (`4,502×` NACK-charged; fixed-6-lane congestion pulls throughput to `79.0%` at `N = 64`).

Receipt discipline maps compute and link limits:

- **Radiation & radiator yield:** Because radiator heat rejection scales linearly with area, verified tasks per `kW·hr` and per `m²·hr` scale identically. Cleaved `50%` hot-core inference with `0.639 ms` rollback (`SNARK-Kill`) yields `>= 2.70×` more verified tasks than Stock (`2.70×–5.75×` at `T = 1,024`) and `>= 8.14×` over `3×` TMR across all `14` single-stream cells—while logging a `1.77×–1.93×` batch-matched null. Commit gates caught `10,000/10,000` (`100%`) KV and receipt flips, yet `50,000` normal-range `FP16` weight flips caused `0%` `NaN` traps and escaped into prose, proving hardware SECDED ECC plus `SHA-256` weight scrubbing stay mandatory (`18.78%` to `0.0115%` MC / `0.0113%` analytical, `1,633×` cut).
- **Optical laser rollups:** Across `144` satellites (`6` shells), `200`-byte hash-chained receipts reached `100.00%` `6`-hop completion versus `2.50%` for `13.06 MB` raw KV (`65,004.3×` compression). Two limits apply: a sparse `72`-satellite CelesTrak subset honestly failed the `95%` gate at `92.00%`, and `3`-hop cold-KV reopens breach `95%` SLA at `0.86%/hop`.

Cryptography stops at broken hardware (`Wall #2`): even with `100%` valid receipts, collisions start sharply once physical error exceeds margin (`1.00 m` IMU, `0.012 m/s²` thruster, `20.0 m` CDM; Lean proves $\delta_{\text{crit}} = \delta_{\text{margin}}$). For zero-IP global Space Traffic Management, hash-only `STARKs + SLH-DSA` receipts verify separation without leaking propulsion or AI weights, while ground radars and optical telescopes watching LEO narrow spoofing to tracking accuracy. Non-cooperative dead debris and deliberate kinetic anti-satellite (`ASAT`) weapons remain permanently outside cryptographic reach.

---

## Executive Summary & Master Scorecard

Proliferated low-Earth orbit (`LEO`, `500–1,002 km`) compute constellations face four coupled constraints that terrestrial data centers never encounter simultaneously: frequent inter-satellite radio blackouts (`94.78%–96.57%` ground-gateway offline fractions and `15 s` cross-seam laser pointing acquisition delays), South Atlantic Anomaly (`SAA`) proton fluxes `100×–1,000×` higher than the `400 km` ISS orbit, radiator-limited heat rejection (`175 kW` average payload across a `160 m²` deployable radiator), and operator reluctance to expose proprietary propulsion or model internals across commercial and sovereign boundaries.

Evaluating a **Verified-Ledger** architecture—combining disjoint space-time corridor leases, hash-only `{CRH}` commit gates, `50%` cleaved hot-core inference with `0.639 ms` recurrent rollback (`SNARK-Kill`), and `200 B` multi-satellite cryptographic receipt rollups—across four coupled stages (`1,388` 3D HCW episodes, `4,000`-task/cell radiation sweeps, `400`-workflow 6-hop optical ISL trials, and `23` Lean `4.36.0` theorems verified over `388,244` exact-rational checks) yields five concrete findings:

1. **Blackout- and Hallucination-Invariant Conjunction Safety (`Stage 1` + `T_SM1`/`T_SM3`):** Across all `360` nominal-actuator 3D HCW episodes (`N ∈ {8, 16, 32, 64}`, up to `70%` packet loss with `10 s` link delay, `2%–5%` SEU receipt flips, correlated neural-planner hallucinations up to $\rho = 1.0$, three live CelesTrak LEO shells, and `75 m`-wingspan formation scale), Verified-Ledger disjoint corridor leases recorded **`0/360` collisions** (worst-case separation `3.16 m >= 2.00 m` bay floor; `114.64 m >= 85.00 m` formation floor) while cutting inter-craft wire traffic **`8,403×`–`21,504×`** vs coupled all-to-all consensus (`4,502×` under conservative NACK-charged accounting; `909×` charging all `6` lanes separately) and reducing $\Delta v$ by **`10.4%–23.5%`**. Both naive local MPC and coupled all-to-all consensus collided in **`312/312` (`100%`)** stressed episodes and `48/48` blackout-free runs.
2. **Sharp Wall #2 Physical Fault Boundaries (`Stage 1` + `T_SM5`):** With `100%` valid `SHA-256` receipts and `0%` blackout, physical actuator and sensor faults cleanly break safety once error exceeds the software margin: unmodeled IMU position bias triggers collisions at **`δ_crit = 1.00 m`** (`0.60 m` margin, with silent docking failure already at `0.50 m`), stuck thruster valves break safety at **`a_crit = 0.012 m/s²`** (`60%` of $a_{\max} = 0.020\text{ m/s}^2$), and `75 m` formation CDM bias breaks at **`δ_crit = 20.0 m`** (`15.0 m` margin, matching ESA Kelvins' radial covariance ceiling). Lean theorem `t_sm5_wall2_sharp_threshold_general` proves $\delta_{\text{crit}} = \delta_{\text{margin}}$ sharply for every $d_{\min} > 0, \delta_{\text{margin}} \ge 0, \varepsilon > 0$.
3. **Radiator-Area Compute Yield & Mandatory Hardware ECC Boundary (`Stage 2` + `T_SM4`):** Because Stefan-Boltzmann heat rejection scales linearly with effective radiator area (`340.96 K / 67.81 °C` two-sided `320 m²` at `175 kW`), every $\gamma$-fold increase in verified tasks per `kW·hr` maps identically to verified tasks per `m²·hr` radiator (`t_sm4_radiator_watt_equivalence`). Across all `14` pre-registered single-stream cells (`r_sdc ∈ [10^-6, 10^-2]`, `T ∈ {1,024, 4,096}`), cleaved `50%` hot-core + adaptive `SNARK-Kill` yields **`2.70×–5.75×`** over uncheckpointed Stock and **`8.14×–9.01×`** over `3×` TMR at `T = 1,024` (`H_SM2a: PASS`), while honestly recording **`EFFICIENCY_GAIN_BELOW_2X_NULL`** (`1.77×–1.93×` vs Stock, `5.32×–5.64×` vs TMR) in quiet batch-matched adaptive mode (`77.42 vs 35.17 tok/s`). Commit-gate SEU injection catches **`10,000/10,000` (`100.00%`)** KV/`M_t`/receipt upsets (`0` poisoned commits, `H_SM2b: PASS`), whereas `50,000` single-bit flips in normal-range `FP16` waking weights produce **`0%` `NaN`/`Inf` traps** and `100.00%` unverified prose escape (`27.96%` top-1 flips on exponent bits), proving hardware SECDED ECC plus periodic `SHA-256` weight scrubbing remain mandatory (`H_SM2c: ECC_VS_LEDGER_BOUNDARY`, reducing sticky prose poisoning from `18.78%` to `0.0115%`, analytical `0.0113%`, `1,633×` reduction).
4. **Optical Laser ISL Receipt Rollups & Exact `REOPEN` Saturation Wall (`Stage 3` + `T_SM4`):** On a 144-satellite 6-shell `500–1,002 km` Walker-Delta constellation (`4`-terminal ephemeris-aware routing, `100 Mbps / 16 flows = 6.25 Mbps/flow`, `T_acq = 15.0 s`, `25.0 s` hop SLA), `200 B` hash-chained receipts achieve **`100.00%`** (`400/400`) 6-hop completion vs **`2.50%`** (`10/400`) for `13.06 MB` raw KV (`+97.50 pp`, **`65,004.3×`** measured per-hop compression; `H_SM3a: PASS`), whereas the sparse 72-satellite CelesTrak subsample honestly **fails** the `95%` completion gate at **`92.00%`** (`368/400`, `65,131.0×` compression) due to a `7.00%` geometric coverage floor, and ephemeris-blind routing drops 6-shell completion to `94.75%`. Whenever downstream anomalies trigger `3`-hop cold-KV reopens, 6-hop `95%` SLA breaches sharply at **`p_reopen_95sla* = 0.86%/hop`** (`2.00%/hop` pipelined for `13.06 MB`, pinned at `0.86%/hop` for cold archive), `100×` compression breaks at **`0.333%/hop`** (`13.06 MB`) / **`0.0464%/hop`** (cold archive), and `1.0×` traffic parity hits at **`33.33%/hop`** / **`4.65%`–`4.87%/hop`** (`H_SM3b: REOPEN_LATENCY_WALL`).
5. **Zero-IP Space Traffic Management & Hash-Only `{CRH}` Security (`Section 6`):** Independent ground radar and optical telescope tracking in open LEO narrows Wall #2 physical spoofing for cooperative spacecraft (while leaving non-cooperative dead debris and deliberate kinetic ASATs strictly outside cryptographic reach). Because `T_SM2` relies solely on collision-resistant hashing (`{CRH}`), production cross-operator orbital receipts should instantiate on hash-based transparent proofs (**STARKs / FRI**) and **NIST FIPS 205 (SLH-DSA)** signatures rather than classical pairings or lattices.

### Master Scorecard (All Four Audited Stages — Verbatim Pre-Registered Verdicts)

| Stage / Pillar | Evaluation Basis (`ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`) | Headline Verified Measurement | Pre-Registered Verdict | Disclosed Failure / Boundary |
|---|---|---|---|---|
| **Stage 1: 3D HCW Conjunction & Corridor Ledger** | `1,388` continuous-time 3D HCW episodes; CelesTrak `2026-12-02` + `nasa/astrobee` + ESA Kelvins + `AI1` `75 m` truss | `0/360` collisions (`min sep 3.16 m`); `8,403×`–`21,504×` BW compression (`4,502×` NACK-charged); `114.6%` (`N=32`) / `79.0%` (`N=64`) throughput | `H_SM1a`–`H_SM1d`: **PASS** | Fixed 6-lane congestion hits `5,098` conflict rejects at `N=64`; Wall #2 breaks at `δ_crit = 1.00 m`, `a_crit = 0.012 m/s²`, `20.0 m` CDM |
| **Stage 2: LEO Radiation SEU & Radiator Efficiency** | `4,000` tasks/cell MC; NASA AP9/NEPP + Stefan-Boltzmann `175 kW / 160 m²` + `5` audited terrestrial silicon JSONs | `2.70×–5.75×` vs Stock & `8.14×–9.01×` vs `3×` TMR (`T=1,024`); `10,000/10,000` commit-gate SEU catch; `1,633×` ECC+scrub poison cut | `H_SM2a`: **PASS** (primary) / **`BELOW_2X_NULL`** (batch); `H_SM2b`: **PASS**; `H_SM2c`: **BOUNDARY** | Quiet batch-matched adaptive `1.77×–1.93×` `< 2×` vs Stock; `100%` unverified prose weight-flip escape (`0%` `NaN` traps) without ECC |
| **Stage 3: Optical Laser ISL Churn & Receipt Rollups** | `400` 6-hop workflows × `2,401` steps (`12,000 s`); Kepler+J2 on 6-shell `144`-sat & live `72`-sat CelesTrak GP | 6-shell: `100.00%` vs `2.50%` raw KV (`65,004.3×` compression); gateways `94.78%–96.57%` offline; `p_reopen_95sla* = 0.86%/hop` | `H_SM3a`: **PASS** (6-shell) / **FAIL** (sparse 72-sat `92.00%`); `H_SM3b`: **WALL MEASURED** | Sparse 72-sat caps at `92.00%` (`7.00%` coverage floor); ephem-blind drops to `94.75%`; `T_acq = 30 s` collapses both arms (`4.0%`); archive parity at `4.65%–4.87%` |
| **Stage 4: Standalone Lean `4.36.0` Proofs (`T_SM1`–`T_SM5`)** | `23` public theorems, `49/49` audited decls, `0` external deps, `lake env leanchecker` exit `0`, `388,244` exact checks | `0` custom axioms (`11` zero-axiom decls); `0` mismatches (`2.220e-16` float parity); exact `q ∈ (0.003247, 0.65)` `2×` window (`1×` TMR at `0.825`) | **`T_SM1`–`T_SM5`: PASS** (`23/23` theorems) | `q = 0` yields `1.905× < 2×` dense; `q >= 0.65` drops below `2×` TMR (`q >= 0.825` literal `1×` overtake); `δ_crit = δ_margin` sharp |

---

## 1. Epistemic Grounding: Layer A Public Data & Audited Terrestrial Silicon

Every simulation parameter in Sections 2–4 traces verbatim to immutable Layer A sources:

| Domain | Authoritative Layer A Reference | Exact Constants Used |
|---|---|---|
| **LEO Orbital Catalogs** | CelesTrak Live GP (`2026-12-02` / `2026-12-03T05:40:43Z`) | Starlink: `11,178` objects (`107` in `500–1,002 km`, `3,310` in `480–1,020 km`; median `515.34 km`, $n = 0.0011031\text{ rad/s}$, $T = 5,696.0\text{ s}$, $v_{\text{circ}} = 7.6041\text{ km/s}$); ISS ZARYA (`NORAD 25544`): `417.63 km` ($T = 5,575.3\text{ s}$); Iridium-NEXT: `80` objects (`777.67 km`, $T = 6,024.2\text{ s}$); OneWeb: `651` objects (`3` in `480–1,020 km`). |
| **Free-Flyer GNC Configs** | NASA `nasa/astrobee` (`Apache-2.0`, commit `bf43a42d5f89bf0679e51ab25e7a9b7800313e9c`) | Mass $m = 9.584\text{ kg}$; `difficult` mode $a_{\max} = 0.0200\text{ m/s}^2$, $v_{\max} = 0.4000\text{ m/s}$ (`nominal`: `0.0175 m/s²`, `0.2000 m/s`); `tolerance_pos = 0.05 m`, `time_buffer = 10.0 s`; hard-body keep-out diameter $d_{\min} = 2.0\text{ m}$ (`1.0 m` keep-out radius per craft). |
| **Conjunction Covariance** | ESA Kelvins CDM Benchmark (Uriot et al. 2022, *Astrodynamics* 6(2)) | Operational RTN screening bounds: `t_sigma_r <= 20 m`, `t_sigma_t <= 2,000 m`, `t_sigma_n <= 10 m`. |
| **Orbital Compute Bus & Thermal Physics** | SpaceX FCC File `SAT-LOA-20260108-000161` (`Nov 25, 2026`) `AI1` / NVIDIA `Kyber Galaxy`; CODATA 2019 $\sigma = 5.670374419 \times 10^{-8}\text{ W m}^{-2}\text{ K}^{-4}$ | `500–1,002 km` shells (`30°` / SSO), `75 m × 30 m` wingspan (`40.39 m` half-diagonal -> $d_{\min} = 85.0\text{ m}$ formation keep-out), `210 kW` solar array, `175 kW` avg / `250 kW` peak payload, `160 m²` deployable radiator, `72` Rubin GPUs (`2.431 kW` & `2.222 m²`/slot, `1.094 kW/m²`). At $\varepsilon = 0.90, T_{\text{sink}} = 230\text{ K}$: two-sided `320 m²` reaches **`340.96 K` (`67.81 °C`)** avg / **`366.83 K` (`93.68 °C`)** peak; one-sided `160 m²` reaches `394.54 K` (`121.39 °C`) avg / `427.55 K` (`154.40 °C`) peak. |
| **LEO / SAA Radiation** | NASA `AE9/AP9/IRENE`, HPE `SBC-2` (`400 km`), NASA `NEPP` / IEEE `TNS`, Hochschild et al. (2021), Dixit et al. (2021) | `400 km` ISS SAA ($E > 50\text{ MeV}$): `10^1–10^2 p/cm²/s`; `500–1,002 km` SAA rises `100×–1,000×` (`10^3–10^5 p/cm²/s`). At mid cross-section $\sigma = 3.162 \times 10^{-15}\text{ cm}^2/\text{bit}$, unmitigated Stock HBM hits `338.5 SEU/GPU-hr` (`400 km`), `33,854` (`800 km`), and `338,538` (`1,002 km`) vs `191,374 SEU/GPU-hr` (`-43.47%`) on cleaved `CM50`; `10^-3` SECDED MBU/SEFI residual spans `0.191–338.5 SDC/GPU-hr`, bracketing `r_sdc ∈ [10^-6, 10^-2] SDC/(token·hr)`. |
| **Audited Terrestrial Silicon** | Local GPU benchmarks on cleaved MoE, paged experts, dual-stream rollback, seam verification, and scratchpad receipt rollups | **Cleaved `50%` Hot-Core (`CM50`):** `19.570 GiB` (`-43.47%`, `0.0 GiB` CPU spill) vs Stock `34.619 GiB` (`12.75 GiB` spill); single-stream HumanEval+ `11.95` vs `3.59 tok/s` (`3.329×`), `SNARK-Kill` `K=4` `89.63%` vs `85.98%` (`+3.66 pp`); batch smoke `B=32` `77.42` vs `B=28` `35.17 tok/s` (`2.201×`); honest prose caveat: MMLU-Pro Non-STEM drops `-38.0 pp` (`76.0% → 38.0%`). **Paged Experts Generalist:** `K=32/128` cuts active VRAM `-58.37%` (`12,630 → 5,258 MiB`) at `+4.98%` precopy speed (`69.61 vs 66.31 tok/s`, vs `160.23` unpaged), `K=64/128` `-39.18%` (`108.03 tok/s`), `0` greedy mismatches. **Dual-Stream Rollback:** `M_t` FP16 snapshot+restore `0.639 ms` median (`0.668 ms` p95), `320.01 KiB` vs `11,520.0 KiB` KV (`36.00×`), `0.0` KLD / `1.0000` bitwise under Separate-Norm. **Seam Verification:** `+42.43%` pooled OOD KLD repair (`0/3` sink collapse), while thin zero-shot greedy seam gates returned `HONEST_FAIL_OR_NULL`. **Receipt Rollup Payloads:** `797`-token scratchpad KV = `13,058,048 B` (`13.06 MB`) collapsed to `200 B` SHA-256 receipt; full `5,451`-token cold archive = `89,309,184 B` (`89.31 MB` decimal / `85.17 MiB` binary; see Section 4.2 for unit-sensitivity audit). |

---

## 2. Stage 1 — 3D HCW Orbital Conjunction, Blackout Safety & Wall #2 Physical Faults

**Simulation Scope (`ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`):** Continuous-time 3D Hill–Clohessy–Wiltshire relative orbital mechanics (`1,388` episodes, `300 s` horizon, bay layout matching the `75 m × 30 m` `AI1` truss with `4.6 m` station spacing at `N = 64`) compares **Arm 0** (Naive Local MPC, `64-B` beacons), **Arm 1** (Decentralized Coupled $O(N^2)$ Consensus broadcasting `1,024-B` 20-step trajectories every `2.0 s`), and **Arm 2** (Verified-Ledger disjoint space-time bubble leases + `128-B` `SHA-256` receipts + `SNARK-Kill` safe-hold rollback, $c_{\text{ip}} = 0$).

### 2.1 Scaling, Bandwidth Compression & Fixed-Lane Congestion (Sweep A: `0%` Blackout, `12` Episodes/Cell)

| Swarm `N` | Arm | Colliding Episodes | Total Collided Pairs | Worst Min Sep (m) | Tasks / 300 s (Mean ± SD) | Wire Traffic / 300 s | Mean Δv (m/s) | Arm 1 / Arm 2 BW Ratio | Arm 2 / Arm 1 Throughput |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `8` | Arm 0 (Local MPC) | `12/12` | `174` | `0.01` | `16.2 ± 0.4` | `1,050.0 KiB` | `4.00` | — | — |
| `8` | Arm 1 (Coupled $O(N^2)$) | `12/12` | `89` | `0.52` | `13.6 ± 1.4` | `8,400.0 KiB` | `4.00` | — | — |
| `8` | **Arm 2 (Verified Ledger)** | **`0/12`** | **`0`** | **`3.18`** | **`19.0 ± 1.0`** | **`5.8 KiB`** | **`3.58`** | **`1,450×`** | **`139.9%`** |
| `16` | Arm 0 (Local MPC) | `12/12` | `536` | `0.02` | `31.1 ± 0.6` | `4,500.0 KiB` | `3.99` | — | — |
| `16` | Arm 1 (Coupled $O(N^2)$) | `12/12` | `245` | `0.07` | `22.8 ± 2.2` | `36,000.0 KiB` | `4.00` | — | — |
| `16` | **Arm 2 (Verified Ledger)** | **`0/12`** | **`0`** | **`3.19`** | **`30.2 ± 2.2`** | **`10.2 KiB`** | **`3.40`** | **`3,534×`** | **`132.5%`** |
| `32` | Arm 0 (Local MPC) | `12/12` | `1,489` | `0.01` | `56.5 ± 2.7` | `18,600.0 KiB` | `3.93` | — | — |
| `32` | Arm 1 (Coupled $O(N^2)$) | `12/12` | `669` | `0.20` | `38.8 ± 1.7` | `148,800.0 KiB` | `4.00` | — | — |
| `32` | **Arm 2 (Verified Ledger)** | **`0/12`** | **`0`** | **`3.17`** | **`44.5 ± 2.7`** | **`17.7 KiB`** | **`3.20`** | **`8,403×`** | **`114.6%`** |
| `64` | Arm 0 (Local MPC) | `12/12` | `4,354` | `0.00` | `93.4 ± 3.5` | `75,600.0 KiB` | `3.67` | — | — |
| `64` | Arm 1 (Coupled $O(N^2)$) | `12/12` | `1,601` | `0.08` | `68.5 ± 2.1` | `604,800.0 KiB` | `3.99` | — | — |
| `64` | **Arm 2 (Verified Ledger)** | **`0/12`** | **`0`** | **`3.17`** | **`54.1 ± 6.1`** | **`28.1 KiB`** | **`3.05`** | **`21,504×`** | **`79.0%`** |

- **Why decentralized Arm 1 collides even at `0%` blackout (braking saturation + $\Delta v$ exhaustion):** Two spacecraft closing head-on at $v_{\text{rel}} = 0.72\text{ m/s}$ under opposing finite braking $2 a_{\max} = 0.040\text{ m/s}^2$ require stopping distance $d_{\text{brake}} = v_{\text{rel}}^2 / (4 a_{\max}) = 6.48\text{ m}$, exceeding the `3.68 m` coupled avoidance trigger radius. Simultaneously, repeated reactive evasion oscillations exhaust the `4.00 m/s` propellant reserve (`mean_dv = 3.99–4.00 m/s` across all `N`), leaving depleted craft coasting on unforced HCW dynamics (`89` to `1,601` collided pairs).
- **Conservative NACK-charged bandwidth sensitivity & $\Delta v$ savings:** Pre-verified C² radial-arc corridors eliminate reactive evasion oscillations, reducing mean $\Delta v$ by **`10.4%–23.5%`** (`3.05–3.58 m/s`) while replacing $O(N^2)$ periodic broadcasts with $O(N)$ `2 × 128 B` request/ACK receipts per transit leg (`8,403×` at `N = 32`, `21,504×` at `N = 64`). Charging `256 B` (`128-B` request + `128-B` NACK) for every rejected conflict check at `N = 64` (`424.83` conflicts/episode) still yields **`4,502×`** compression (`134.3 KiB`; `4,211×` at `N = 32`), and charging all `6` fixed radial lanes separately over the wire (`6 × 256 B` per conflict) still delivers **`909×`** (`665.4 KiB`; `705×` under `70%` blackout retries)—far clearing the `50×` `H_SM1b` gate.
- **Real fixed-lane congestion limit (`H_SM1c`):** Across `6` fixed radial lanes (`±3.5, ±7.0, ±10.5 m`), Arm 2 lease-conflict rejections jump `18.5×` (`275` at `N = 8` to `5,098` at `N = 64`), pulling Arm 2 / Arm 1 throughput monotonically from `139.9%` (`N = 8`) to `114.6%` (`N = 32`) to `79.0%` (`N = 64`). Extrapolating this slope shows a fixed-6-lane bay hits the `50%` deadlock floor near `N ≈ 96–128` unless radial lane depth scales with $N$.

### 2.2 Radio Blackouts, $\rho = 1.0$ Hallucinations, Cross-Shell Stability & Wall #2 Boundaries

- **Blackout & latency stress (`Sweep B`, `N = 64`, `p_seu = 0.02`, `p_hall = 0.10`, `10` episodes/cell):** Escalating packet loss / link delay from `0% / 0.5 s` to `70% / 10.0 s` leaves Arm 1 colliding in `40/40` episodes (`1,805` pairs, `minD = 0.01 m` at `70%`), whereas Arm 2 maintains **`0/40` collisions** (`minD = 3.16–3.18 m`), gracefully degrading throughput `-30.2%` (`57.3 → 40.0` tasks) while rejecting `74` SEU-corrupted receipts and `1,822` unsafe planner proposals at `70%` blackout (`181.5 KiB`, `3,332×` below Arm 1's `604,800 KiB`).
- **Correlated neural hallucinations (`Sweep C`, `N = 64`, $\rho \in \{0.0, 0.5, 0.9, 1.0\}$, `25%` loss, `p_seu = 0.05`):** Arm 0 (`40/40`, `13,379` pairs) and Arm 1 (`40/40`, `6,426` pairs) collapse completely. Even at **$\rho = 1.0$** (all `64` neural planners hallucinating identically on the same cycle), `SNARK-Kill` tombstones all `1,359` unsafe proposals and `141` corrupted receipts, maintaining **`0/10` collisions** (`minD = 3.17 m`, `55.0` tasks vs Arm 1's `39.7`).
- **Cross-shell LEO & `75 m`-wingspan formation checks (`Sweeps E1–E2`, `N = 16`, `50%` blackout, $\rho = 0.9$, `8` episodes/shell):** Arm 2 achieves **`0/8` collisions** on ISS (`417.6 km`, `minD = 3.18 m`), Starlink (`515.3 km`, `3.21 m`), Iridium-NEXT (`777.7 km`, `3.22 m`), and `AI1` `75 m`-wingspan formation scale ($d_{\min} = 85.0\text{ m}$, $\delta_{\text{margin}} = 15.0\text{ m}$: `0/8` collisions, `minD = 114.64 m`, `20.1` tasks = `2.12×` Arm 1, `26.0 KiB` = `1,385×` compression), whereas Arm 1 collides in `32/32`.
- **Wall #2 physical hardware fault thresholds (`Sweeps D1, D2, E2` — `H_SM1d`, `0%` blackout, `100%` valid `SHA-256` receipts):**
  1. *Unmodeled IMU position bias (`N = 32`, `0.60 m` margin):* `0/12` collisions up to `0.80 m`, yet **`0.50–0.80 m` produces a silent mission-failure band** where physical dockings drop to `0.0` (biased software thinks the craft docked while the hull sits off-station); physical collisions start at **`δ_crit = 1.00 m`** (`4/12`, `minD = 1.51 m`), hitting `12/12` at `1.50 m` (`36` pairs) and `3.00 m` (`120` pairs).
  2. *Stuck thruster valve (`N = 32`, `2` faulted craft, $a_{\max} = 0.020\text{ m/s}^2$):* Closed-loop PD inside the verified bubble absorbs `<= 0.008 m/s²` (`0/12`); collisions onset at **`a_crit = 0.012 m/s²`** (`60%` of $a_{\max}$, `1/12`, `minD = 1.32 m`), escalating to `10/12` at `0.025–0.030 m/s²`.
  3. *`75 m` formation CDM bias (`15.0 m` margin, $d_{\min} = 85.0\text{ m}$):* `0/8` up to `15.0 m`; first collision at **`δ_crit = 20.0 m`** (`1/8`, `minD = 83.85 m`), matching ESA Kelvins' `t_sigma_r <= 20 m` operational filter ceiling.
- **HCW passive cross-track coast disclosure:** Over `300 s`, harmonic cross-track oscillation ($z(t) = z_k \cos nt$) satisfies $|\cos(nt)| \ge 0.9457$, keeping `4.6 m`-spaced stations `>= 4.35 m` apart even at $\mathbf{u} = 0$; multi-orbit zero-thrust coast crosses the $z = 0$ nodal line at $T/4 \approx 23.7\text{ min}$ unless stations are $y$-staggered or held with $1.6 \times 10^{-5}\text{ m/s}^2$ cross-track station-keeping.

![Figure 1: 3D HCW Orbital Swarm Conjunction Safety, Bandwidth Scaling, and Wall #2 Physical Fault Boundaries](figures/fig1_orbital_conjunction_and_blackout.png)
*Figure 1 (`figures/fig1_orbital_conjunction_and_blackout.png`): Stage 1 3D HCW simulation (`1,388` episodes, `ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`): separation under `70%` blackout and $\rho = 1.0$ hallucinations (A), $O(N)$ vs $O(N^2)$ wire scaling (B), fixed-6-lane congestion curve (C), and Wall #2 IMU/thruster/CDM fault thresholds despite `100%` valid `SHA-256` receipts (D).*

---

## 3. Stage 2 — LEO `500–1,002 km` Radiation SEU & `175 kW / 160 m²` Radiator Compute Efficiency

**Simulation Scope (`ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`):** Discrete-event Monte Carlo (`4,000` tasks/cell, `seed = 20261202`) anchored to audited terrestrial silicon (Section 1), NASA AP9/NEPP HBM flux brackets, and the `AI1` `175 kW / 160 m²` Stefan-Boltzmann envelope (`1.094 kW/m²`, `2.431 kW` & `2.222 m²`/GPU slot).

### 3.1 Verified Tasks per `kW·hr` and per `m²·hr` Radiator (`H_SM2a`: `PASS` Primary / Honest Batch Null)

| `r_sdc` [`SDC/(tok·hr)`] | `T = 1,024` `Arm0` Stock (`/kW·hr`) | `T = 1,024` `Arm1` `3× TMR` | `T = 1,024` `Arm2` `CM50+SNARK` (`/kW·hr` \| `/m²·hr`) | `T = 1,024` `Arm2 / Arm0` | `T = 1,024` `Arm2 / TMR` | `T = 4,096` `Arm0` (`/kW·hr`) | `T = 4,096` `Arm2` (`/kW·hr` \| `/m²·hr`) | `T = 4,096` `Arm2 / Arm0` |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `1e-06` *(pre-reg)* | `4.466` | `1.481` | `12.198` \| `13.342` | `2.73×` | `8.24×` | `1.104` | `3.047` \| `3.333` | `2.76×` |
| `1e-05` *(pre-reg)* | `4.458` | `1.447` | `12.281` \| `13.432` | `2.76×` | `8.48×` | `1.106` | `2.990` \| `3.271` | `2.70×` |
| `1e-04` *(pre-reg)* | `4.431` | `1.477` | `12.078` \| `13.211` | `2.73×` | `8.18×` | `0.987` | `3.022` \| `3.305` | `3.06×` |
| `3e-04` *(pre-reg)* | `4.391` | `1.458` | `11.868` \| `12.981` | **`2.70×`** | **`8.14×`** | `0.761` | `2.998` \| `3.279` | `3.94×` |
| `1e-03` *(pre-reg)* | `4.202` | `1.476` | `12.028` \| `13.156` | `2.86×` | `8.15×` | `0.303` | `2.999` \| `3.280` | `9.90×` |
| `3e-03` *(pre-reg)* | `3.534` | `1.431` | `11.941` \| `13.061` | `3.38×` | `8.34×` | `0.023` | `2.897` \| `3.168` | `127.65×` |
| `1e-02` *(pre-reg)* | `2.020` | `1.290` | `11.621` \| `12.710` | `5.75×` | `9.01×` | `0.000` | `2.657` \| `2.906` | **`inf×`** *(TMR `3,303.6×`)* |
| `3e-02` *(burst tail)* | `0.388` | `0.587` | `11.237` \| `12.291` | `28.93×` | `19.14×` | `0.000` | `2.247` \| `2.457` | `inf×` |
| `1e-01` *(burst tail)* | `0.001` | `0.001` | `9.399` \| `10.280` | `6,973.9×` | **`7,024.8×`** | `0.000` | `1.159` \| `1.267` | `inf×` |

*(Note: exact off-grid `r_sdc = 1e-1` burst-tail `Arm2 / TMR` ratio is `7,024.8474 → 7,024.8×`.)*

- **Primary single-stream gate (`H_SM2a: PASS`):** Across all `14` pre-registered `10^-6 .. 10^-2` cells, `Arm2` clears `>= 2.0×` with minimum gains **`2.70×`** vs uncheckpointed Stock and **`8.14×`** vs `3×` TMR (`Arm2b` greedy `K = 1` `SNARK-Kill` reaches `14.577–14.985` tasks/`kW·hr` at `T = 1,024`).
- **Honest batch-matched null (`EFFICIENCY_GAIN_BELOW_2X_NULL`):** Under peak batch smoke throughputs (`CM50 B = 32 = 77.42 tok/s` vs `Stock B = 28 = 35.17 tok/s = 2.201×`), adaptive `K = 4` counterfactual retries add `~28%` token overhead, pulling `Arm2` (`76.89–80.33` tasks/`kW·hr`) down to **`1.77×–1.93×`** vs uncheckpointed single-pass Stock (`40.78–44.03`, while staying `5.32×–5.64×` vs `3×` TMR `14.20–14.44`). In quiet orbits without spill-limited single-stream inference, adaptive retry overhead eliminates the `2×` margin over uncheckpointed Stock unless greedy `K = 1` rollback (`> 2.2×`) or higher SAA hazard dominates.
- **Generalist Paged Experts (`Arm3`, conservative scaling disclosure):** `Arm3` (`Paged K = 32/128`, `-58.37%` active VRAM) yields `1.641–1.955` tasks/`kW·hr` at `T = 1,024`. Applying the RTX 4090 paged/unpaged decode ratio (`0.434×`) directly to an already CPU-spilling `32 GiB` GPU Stock rate (`3.59 → 1.56 tok/s`) conservatively double-counts PCIe transfer; operationally, `Arm3`'s orbital role is fitting mixed prose+code models into tight `<= 8–16 GiB` envelopes without `CM50`'s `-38.0 pp` prose drop.

### 3.2 Commit-Gate Interception (`H_SM2b: PASS`) & Mandatory Hardware ECC Boundary (`H_SM2c`)

- **`H_SM2b` (`10,000/10,000` caught):** Injecting `10,000` bit flips (`85%` 1-bit, `15%` 2–4-bit MBUs) across live `FP16` KV slices (`1,024 B`, `3,334` flips), `M_t` recurrent state (`512 B`, `3,333` flips), and `128-B` `SHA-256` receipts (`3,333` flips) achieved **`100.00%` rejection** (`0` poisoned commits).
- **`H_SM2c` (`ECC_VS_LEDGER_BOUNDARY`, `50,000` `FP16` static waking-weight flips in `128 × 128` weights):**
  - *Exact `NaN`/`Inf` trap scope:* All `50,000` single-bit flips remained finite (`nan_inf_trap_fraction = 0.0`, **`100.00%` unverified prose escape**). This `0%` trap rate holds mathematically for weights drawn from $w \sim \mathcal{N}(0, 0.08)$ because $\max |w| < 1.0$ keeps every binary16 stored exponent strictly below `15` (unbiased `< 0`), preventing any single-bit flip from forming the all-ones `exp = 31` (`NaN`/`Inf`) field; production LLMs containing rare outlier weights $|w| \ge 1.0$ will show a small non-zero trap rate on those outliers while normal-range weights stay `100%` finite.
  - *Exponent vs. mantissa sensitivity:* Exponent flips (`bits 10–14`, `15,598` trials) flipped greedy `top-1` in **`27.96%`** (`4,361`) and drove `KLD >= 0.05` in **`19.95%`** (`3,112`); sign flips (`3,078`) altered `top-1` in `2.05%` (`63`); mantissa flips (`31,324`) altered `top-1` in `0.013%` (`4`).
  - *Sticky `100`-task burst window (`q = 0.004428`, `50`-task `SHA-256` scrub):*

| Protection Stack | Workload Regime | MC Poisoned Tasks (%) | Analytical Expected Poisoned (%) | Silently Escaped Tasks (%) |
|---|---|---:|---:|---:|
| `SNARK-Kill` Only (No ECC, No Scrub) | Unverified Prose | `18.78%` | `19.42%` | **`18.78%`** |
| `SNARK-Kill` Only (No ECC, No Scrub) | Deterministic Code | **`19.81%`** | `19.42%` | `0.00%` *(retries fail stickily until scrubbed)* |
| `SNARK-Kill` + `50`-Task `SHA-256` Scrub (No ECC) | Unverified Prose | `10.56%` | `10.52%` | `10.56%` |
| **Hardware SECDED ECC (`10^-3` res.) + `SNARK-Kill` + Scrub** | **Unverified Prose** | **`0.0115%`** | **`0.0113%`** | **`0.0115%`** (`1,633×` MC cut) |
| **Hardware SECDED ECC (`10^-3` res.) + `SNARK-Kill` + Scrub** | **Deterministic Code** | **`0.00%`** *(Poisson zero-hit)* | **`0.0113%`** | **`0.00%`** *(analytical)* |

*(Analytical vs. finite-sample Poisson note: under `10^-3` SECDED ECC + `50`-task scrub, expected poisoned-task rate is analytically **`0.0113%`** (`1.13 × 10^-4`) for **both** prose and deterministic code; the `N = 2,000`-window code MC draw hit `0.00%` because $\lambda = 0.886$ expected residual flips across `200,000` tasks has `41.2%` zero-hit probability, while silent code escape remains analytically `0.00%`.)*

![Figure 2: LEO Radiation SEU and Stefan-Boltzmann Radiator Compute Efficiency](figures/fig2_radiation_seu_and_radiator_efficiency.png)
*Figure 2 (`figures/fig2_radiation_seu_and_radiator_efficiency.png`): Stage 2 discrete-event radiation/thermal simulation (`ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`): verified tasks per `kW·hr` (A) and per `m²·hr` radiator (B), `10,000`-flip commit-gate catch vs `50,000`-flip static weight escape (C), and mandatory SECDED ECC + scrub sticky-poison mitigation (D).*

---

## 4. Stage 3 — Optical Laser ISL Topology Churn & Multi-Satellite Receipt Rollups

**Simulation Scope (`ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`):** Vectorized Keplerian + J2 secular propagation (`12,000 s` / `~2.0` LEO orbits, `dt = 5.0 s`, `2,401` steps; range `<= 3,500 km`, Earth-limb tangent altitude `>= 80 km`, transverse LOS slew `<= 1.5 deg/s`) across both a 144-satellite 6-shell `500–1,002 km` Walker-Delta constellation (`starmind_6shell_walker_delta`) and a sparse 72-satellite live CelesTrak GP subsample (`live_gp_subset`: 24 Starlink `43°–53°`, 24 Starlink `70°`, 24 Iridium-NEXT `86.4°`), running `400` 6-hop workflows (`50%` cross-seam, `4` optical terminals/spacecraft, `100 Mbps / 16 flows = 6.25 Mbps/flow`, `T_acq = 15.0 s`, `25.0 s` per-hop SLA).

### 4.1 Ground-Gateway Blackouts & Multi-Hop Receipt Verification (`H_SM3a`)

Across `6` global ground gateways (`el >= 25°`), satellites spend **`94.78%`** (6-shell, median blackout `3,152.5 s`, p95 `8,681.0 s`) to **`96.57%`** (live CelesTrak GP, median blackout `4,055.0 s`, p95 `9,870.0 s`) of orbital time offline—ruling out terrestrial orchestration for interactive multi-hop chains. Meanwhile, `200 B` binary `SHA-256` hash-chained receipt frames (`MSRK` header, workflow/hop/satellite IDs, `prev_hash`, `kv_merkle_root`, `step_digest`, `receipt_hash`) verify at **`0.902 µs`** median (`2,000/2,000`) and reject **`500/500` (`100.0%`)** adversarial frames fail-closed.

| Constellation & Routing Regime | Arm | Workflow Completion | Hop Completion | Median Hop Lat. | p95 Hop Lat. | Handover Drops | Total Wire Traffic | Measured Per-Hop CR (Nominal) | `H_SM3a` Gate |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| **6-Shell `500–1,002 km`** (4-term, ephem-aware) | Raw KV (`13.06 MB`) | `2.50%` (`10/400`) | `57.65%` | `16.724 s` | `31.725 s` | `22` | `11.97 GB` | `1.0×` | Baseline |
| **6-Shell `500–1,002 km`** (4-term, ephem-aware) | **Receipt (`200 B`)** | **`100.00%`** (`400/400`) | **`100.00%`** | **`0.0090 s`** | **`15.011 s`** | **`0`** | **`480.0 KB`** | **`65,004.3×`** (`65,290.2×`) | **`PASS`** |
| 6-Shell (Ablation: 4-term, ephem-blind) | Receipt (`200 B`) | `94.75%` (`379/400`) | `99.10%` | `0.0091 s` | `15.011 s` | `25` | `465.2 KB` | `65,242.2×` (`65,290.2×`) | `FAIL (-0.25 pp)` |
| 6-Shell (Ablation: infinite pre-locked) | Raw KV / Receipt | `87.25%` / `100.00%` | `97.75%` / `100.00%` | `16.72 s` / `7.0 ms` | `16.73 s` / `11.6 ms` | `38` / `0` | `29.71 GB` / `480.0 KB` | `65,675.3×` (`65,290.2×`) | `PASS` |
| **Live CelesTrak 72-Sat GP** (4-term, ephem-aware) | Raw KV (`13.06 MB`) | `32.75%` (`131/400`) | `81.90%` | `16.722 s` | `31.725 s` | `47` | `19.08 GB` | `1.0×` | Baseline |
| **Live CelesTrak 72-Sat GP** (4-term, ephem-aware) | **Receipt (`200 B`)** | **`92.00%`** (`368/400`) | **`98.59%`** | **`0.0076 s`** | **`15.011 s`** | **`32`** | **`447.4 KB`** | **`65,131.0×`** (`65,290.2×`) | **`FAIL` (sparse 72-sat)** |
| Live CelesTrak 72-Sat GP (infinite pre-locked) | Raw KV / Receipt | `80.50%` / `92.00%` | `96.37%` / `98.59%` | `16.72 s` / `7.2 ms` | `16.73 s` / `11.5 ms` | `60` / `32` | `27.77 GB` / `447.0 KB` | `65,515.0×` (`65,290.2×`) | Coverage floor |

- **Why raw KV collapses (`2.50%`):** On a 4-terminal spacecraft (`2` standing co-shell + `2` standing cross-seam links), cross-shell re-pointing incurs `T_acq = 15.0 s`. A `200 B` receipt completes in `15.008 s <= 25.0 s`, whereas `13.06 MB` raw KV takes `16.71 s` serialization alone (`31.72 s > 25.0 s` after re-pointing), causing `97.5%` of 6-hop workflows to breach SLA.
- **Two honest failure findings on `H_SM3a`:** (1) Ephemeris-blind routing slews onto setting satellites with `< 15.0 s` remaining contact, causing `25` wasted PAT slews and failing `95%` at `94.75%`; ephemeris-aware filtering (`rem_s > T_acq`) eliminates all `25` drops. (2) Subsampling `72` out of `11,258` active CelesTrak satellites leaves `7.00%` cross-seam zero-degree outage, capping receipt completion at **`92.00%`** identically even with infinite pre-locked terminals.

### 4.2 `H_SM3b`: Exact `REOPEN_LATENCY_WALL` & Archive Byte-Unit Sensitivity

When a receiving satellite flags a receipt anomaly with probability `p_reopen` per hop and pulls cold KV across `h_back = 3` backhaul ISL hops, expected traffic is `E[B(p)] = B_rec + p * h_back * B_reopen`:

| Reopen Payload Mode | `p_reopen_95sla*` (Store-and-Fwd) | `p_reopen_95sla*` (Pipelined) | `p_100x*` (`h = 3`) | `p_100x*` (`h = 1`) | `p_parity*` (`1.0×`, `h = 3`) | `p_parity*` (`1.0×`, `h = 1`) |
|---|---:|---:|---:|---:|---:|---:|
| **Branch KV (`13,058,048 B` / `13.06 MB`)** | **`0.857%`** (`0.86%`) | **`2.00%`** | **`0.333%`** | `0.998%` | **`33.33%`** | `100.0%` |
| **Cold Archive (spec `93,648,322 B` / `89.31 MiB`)** | **`0.857%`** (`0.86%`) | **`0.857%`** (`0.86%`) | **`0.0464%`** | `0.139%` | **`4.65%`** | `13.94%` |
| *Cold Archive exact decimal (`89,309,184 B` / `89.31 MB`)* | *`0.857%` (unchanged)* | *`0.857%` (unchanged)* | *`0.0487%`* | *`0.146%`* | *`4.87%`* | *`14.62%`* |

- **Decimal-MB vs. binary-MiB unit sensitivity (exact archive parity):** The upstream audited cold-archive byte count is exact `89,309,184 B` (`89.31 MB` decimal / `85.17 MiB` binary), whereas Stage 3's frozen spec interpreted `89.31` as binary `89.31 MiB` (`93,648,322 B`, `+4.86%`). Substituting exact `89,309,184 B` changes **zero** `H_SM3a` results, **zero** `13.06 MB` results, and **zero** SLA walls (`p_reopen_95sla*` remains `0.86%/hop` since single-hop transfer takes `114.32 s >> 25 s`, matching the exact 6-hop bound `1 - 0.95^(1/6) = 0.851%`, and `1 Gbps` `5%` archive completion stays `73.75%` since `34.29 s > 25 s`), shifting only the secondary archive `1.0×` traffic parity crossover from `4.65%` to **`4.87%`**.
- **Link goodput & PAT acquisition boundaries:** Upgrading optical links to `1 Gbps` (`62.5 Mbps/flow`) rescues raw `13.06 MB` KV (`100.00%`), yet `5%` cold-archive reopens stay pinned at `73.75%`. Conversely, slowing optical PAT acquisition to **`T_acq = 30.0 s > 25.0 s`** SLA collapses both arms (`raw_kv = 2.00%`, `receipt_only = 4.00%`, p95 `30.01 s`).

![Figure 3: LEO Optical Laser ISL Topology Churn and Multi-Satellite Receipt Rollups](figures/fig3_isl_topology_churn_and_rollups.png)
*Figure 3 (`figures/fig3_isl_topology_churn_and_rollups.png`): Stage 3 optical ISL simulation (`ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`): orbital ISL durations vs `94.8%–96.6%` ground-gateway blackouts (A), 6-hop `REOPEN` latency wall at `0.86%/hop` (B), and exact `100×` compression / `1.0×` parity crossovers (C).*

---

## 5. Stage 4 — Standalone Core-Lean `4.36.0` Formal Proofs (`T_SM1`–`T_SM5`, `23` Theorems)

Library [lean4/orbital_verified_ledger/OrbitalVerifiedLedger.lean](lean4/orbital_verified_ledger/OrbitalVerifiedLedger.lean) (`1,540` lines, zero external dependencies, `lake build` `0` warnings/`0` errors, `lake env leanchecker OrbitalVerifiedLedger` exit `0`, `49/49` declarations verified via `CheckAxioms.lean` with `11` zero-axiom declarations and `0` custom axioms) proves all five theorem families over exact rational arithmetic (`Rat`), cross-checked by **`388,244`** exact `Fraction` evaluations (`0` mismatches, max float64 discrepancy `2.220e-16`):

| Family | Key Lean Theorems (`OrbitalVerifiedLedger.*`) | Proved Formal Boundary & Modeling Scope |
|---|---|---|
| **Helpers (`2`)** | `rat_bernoulli_sub`, `rat_bernoulli_upper` | Constructive lower/upper Bernoulli bounds $1 - np \le (1 - p)^n$ and $(1 - p)^n(1 + np) \le 1$ for $0 \le p \le 1$. |
| **`T_SM1` (`5`)** | `t_sm1_vec3_lagrange_cauchy_schwarz`, `t_sm1_reverse_triangle_3d`, `t_sm1_blackout_invariant_lease_safety`, `t_sm1_total_permanent_blackout_corollary`, `t_sm1_monotonic_margin_slack` | Exact 3D Euclidean reverse triangle inequality over `Rat^3`: cross-mode disjoint leases with clearance $d_{\text{sep}} = d_{\min} + 2\delta_{\text{margin}}$ guarantee $d_{\min}^2 \le \text{distSq}_3$ under arbitrary or permanent total radio blackout (`9,600` cross-mode + `48,000` blackout checks, `0` collisions). |
| **`T_SM2` (`4`)** | `t_sm2_hash_chain_collision_extractor`, `t_sm2_crh_exact_tamper_evidence`, `t_sm2_seu_and_stale_epoch_lease_immunity`, `t_sm2_constructive_broken_hash_forgery` | Hash-only `{CRH}` tamper-evidence iff and 4-part SEU/stale-epoch/tombstone/monotonic-epoch immunity (`0` RSA/ECC/pairing/lattice assumptions), plus `mod 2` broken-hash forgery proving `{CRH}` necessity. *Modeling scope:* `CollisionResistant2` formalizes ideal algebraic injectivity (proved non-vacuous by zero-axiom `IdealDigest`), while concrete `256`-bit `SHA-256` satisfies computational collision resistance up to advantage $\le q_{\text{hash}}^2 / 2^{256}$ (`1,000/1,000` SEU + `500/500` stale + `500/500` tombstone rejects). |
| **`T_SM3` (`3`)** | `t_sm3_rho1_correlated_hallucination_zero_collisions`, `t_sm3_explicit_safety_liveness_tradeoff`, `t_sm3_unguarded_rho1_guarantees_collision` | Sound `SNARK-Kill` envelope gate guarantees `0` collisions under arbitrary or identical $\rho = 1$ hallucinations by trading liveness (`0` accepted colliding proposals -> `safeHoldCoast`), whereas unguarded execution forces `distSq3 = 0 < dMin^2`. *Sweep & blackout scope:* Stage 4's numerical sweep (`319,200` pair checks) parameterizes intermediate $0 < \rho < 1$ as a simultaneous swarm-wide Bernoulli shock (`accepted_liveness_rate ≈ 1 - ρ`) rather than partial-subset correlation, while the Lean theorems quantify universally over all proposals; under blackout, craft lacking peer proposals output `accept = false` and coast safely. |
| **`T_SM4` (`6`)** | `t_sm4_isl_bandwidth_compression_iff`, `t_sm4_radiator_watt_equivalence`, `t_sm4_thermal_breakeven_vs_tmr_iff`, `t_sm4_thermal_breakeven_vs_dense_iff`, `t_sm4_two_sided_seu_window_and_witness`, `t_sm4_reopen_compression_and_saturation_iff` | Exact $O(N B_{\text{rec}})$ vs $O(N^2 B_{\text{traj}})$ iff (`248×` at `N = 32`, `504×` at `N = 64`, `1,016×` at `N = 128`); exact Stefan-Boltzmann radiator-Watt equivalence; exact two-sided `> 2×` SEU break-even window `q ∈ (0.003247, 0.65)` at `c_core = 1/2, c_rb = 21/20, M = 16` (`q = 0` yields `1.905× < 2×` dense; `q = 0.01` yields `2.215×` dense and `5.657×` TMR; **`q >= 13/20 = 0.65` crosses below `2×` TMR** with `1.714×` at `q = 0.70`, whereas **literal `1×` TMR overtake occurs at `q >= 33/40 = 0.825`**); exact `REOPEN` ceiling `p_reopen_100x* = 163/16325 = 0.9985%` (algebraically identical to Stage 3's `h_back = 1` formula and `1/h_back` scaled for `h_back = 3`) and `1 MB` link saturation `7.6554%`. *Modeling scope:* `vtDense` models end-of-task verification, while `vtTMR = 1 / (3 * E_0)` models idealized `100%`-reliable `3×` TMR (conservative in favor of TMR by omitting voter power and `3q^2 - 2q^3` double-faults). |
| **`T_SM5` (`3`)** | `t_sm5_ideal_crh_instance` *(zero axioms)*, `t_sm5_wall2_concrete_collision_witness`, `t_sm5_wall2_sharp_threshold_general` | Proves `IdealDigest` satisfies `CollisionResistant2` with zero axioms, exhibits a concrete `AI1`-scale Wall #2 collision (`d_min = 100 m`, `δ_margin = 10 m`, `+25 m` fault -> `9,025 < 10,000`), and proves $\delta_{\text{crit}} = \delta_{\text{margin}}$ sharply for every $d_{\min} > 0, \delta_{\text{margin}} \ge 0, \varepsilon > 0$. |

![Figure 4: Formal Safety, Scaling, and Thermal Phase Boundaries for Orbital Compute Swarms](figures/fig4_formal_orbital_phase_boundaries.png)
*Figure 4 (`figures/fig4_formal_orbital_phase_boundaries.png`): Stage 4 Lean `4.36.0` exact phase boundaries (`23` theorems, `388,244` verified checks, `0` mismatches, `Not Flight-Qualified Hardware`): Wall #2 sharp threshold (A), two-sided `2×` SEU window `q ∈ (0.0032, 0.65)` vs `1×` TMR line (B), $O(N)$ vs $O(N^2)$ scaling (C), and exact `REOPEN` crossover ceiling (D).*

---

## 6. Zero-IP Global Space Traffic Management & Hash-Only Post-AI-Safe `{CRH}` Receipts

### 6.1 Zero-IP Corridor Coordination & Physical-Oracle Narrowing in Open LEO

Commercial mega-constellation operators and sovereign space agencies face an acute inspection-espionage dilemma (Fearon 1995; Spaniel 2019): exchanging raw high-rate trajectories, guidance gains, thruster profiles, or internal AI weights reveals proprietary orbital-maneuver capabilities (`c_ip > Delta_peace`), pushing operators toward fragmented bilateral screening or opaque unilateral maneuvers. Disjoint space-time corridor leases backed by `128–200 B` zero-IP cryptographic proofs resolve the information-leakage barrier: each operator commits exclusively to a bounded outer tube $\mathcal{B}_i(t)$ and a terminal safe-hold slot, proving pairwise non-intersection without disclosing internal propulsion curves, payload tasking, or model weights ($c_{\text{ip}} = 0$).

Crucially, **LEO exhibits a structural physical-oracle advantage that narrows Wall #2 relative to hidden terrestrial facilities**: unlike concealed indoor laboratories or covert underground sites, active LEO spacecraft orbit in an open sky continuously observed by independent multi-national ground radar networks (e.g., Space Surveillance Network, commercial phased-array radars) and optical telescopes. Independent non-cooperative tracking cross-checks whether an operator's actual physical hull stays inside its committed corridor tube $\mathcal{B}_i(t)$, constraining undetectable physical spoofing to the ground tracking covariance floor (e.g., ESA Kelvins `t_sigma_r <= 20 m`, aligning directly with Stage 1 Sweep E2's `δ_crit = 20.0 m`).

**Mandatory Hard Disclaimers (Non-Cooperative Debris & Kinetic ASATs):** Zero-IP cryptographic Space Traffic Management applies **strictly to cooperative, actively maneuvering spacecraft**. Two threat classes remain permanently outside cryptographic enforcement:
1. **Non-cooperative dead space debris and defunct payloads:** Dead objects hold no keys, issue no corridor leases, and cannot maneuver; cooperative operators can only incorporate independently tracked debris covariance envelopes as external static keep-out obstacles.
2. **Deliberate kinetic anti-satellite (ASAT) weapons and intentional physical interference (Wall #3 kinetic bypass):** Cryptographic verification detects commitment violations after the fact or denies lease acceptance; it cannot physically deflect a hostile interceptor or prevent deliberate kinetic impact.

### 6.2 Hash-Only Post-AI-Safe `{CRH}` Receipts (`STARKs / FRI` + `NIST FIPS 205 SLH-DSA`)

Long-lived orbital constellations remain on orbit for `7–15` years, making cryptographic agility essential against future classical or quantum cryptanalysis. Stage 4 Theorem Family `T_SM2` proves that orbital lease tamper-evidence, SEU rejection, and stale-epoch replay immunity require **collision-resistant hashing (`{CRH}`) alone**—zero RSA, elliptic-curve discrete-log, bilinear pairing, or structured-lattice assumptions. Production cross-operator orbital deployments should therefore instantiate zero-IP boundary proofs on **hash-based transparent proofs (STARKs / FRI)** paired with **NIST FIPS 205 stateless hash-based signatures (SLH-DSA)** rather than elliptic-curve pairings (`BN254 / BLS12-381`), anchoring long-term orbital integrity strictly in `{CRH}` in alignment with the December 2, 2026 CISA/NSA/ONCD post-quantum cryptography migration guidance.

---

## 7. Conclusion & Explicit Flight-Qualification Boundary

Across four independently audited stages grounded in public orbital catalogs and audited terrestrial silicon, Verified-Ledger disjoint leases, cleaved hot-core `SNARK-Kill` rollback, and `200 B` hash-only `{CRH}` receipt rollups cleanly separate blackout/hallucination/SEU resilience from physical hardware walls: `0/360` simulated 3D HCW collisions (`8,403×–21,504×` wire reduction; `4,502×` NACK-charged), `2.70×–5.75×` single-stream radiator compute yield (`8.14×–9.01×` vs `3×` TMR, while honestly logging `1.77×–1.93×` batch-adaptive null), `100.00%` 6-hop 6-shell optical ISL completion (`65,004.3×` compression, bounded by the `0.86%/hop` `REOPEN` SLA wall and `4.65%–4.87%` cold-archive traffic parity wall), and `23` standalone Lean `4.36.0` theorems (`0` custom axioms, `388,244` exact checks). Equally decisive are the proved physical boundaries: hardware SECDED ECC plus `SHA-256` weight scrubbing remain mandatory for static HBM weights (`H_SM2c`), physical sensor/thruster errors break safety sharply at $\delta_{\text{crit}} = \delta_{\text{margin}}$ (`H_SM1d` / `T_SM5`), and non-cooperative debris plus kinetic ASATs remain outside cryptographic reach. **All numerical results in Stages 1–3 remain `ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE` and require full 6-DOF guidance/attitude validation, proton-beam SEE testing, and flight flat-sat qualification prior to orbital deployment.**

---

## Reproduce in 5 Minutes

All `23` Lean `4.36.0` proofs compile and pass independent kernel checking in `~2` seconds on a standard CPU laptop (zero GPU required, zero external Lean dependencies):

```bash
# 1. Verify cryptographic manifest of this standalone publication package
sha256sum -c SHA256SUMS.txt

# 2. Build, leancheck, and axiom-audit all 23 Lean 4.36.0 theorems (49 audited declarations)
(cd lean4/orbital_verified_ledger \
  && lake clean && lake build \
  && lake env leanchecker OrbitalVerifiedLedger \
  && lake env lean CheckAxioms.lean)

# 3. Optional (when local sibling simulation JSON directories are present):
#    verify every reported metric and theorem count verbatim against sealed JSONs (Python stdlib only)
python3 -B verify_paper_numbers.py --results-root ..
```

---

## Citations, Data Provenance, and Licenses

- **CelesTrak GP Catalogs (`2026-12-02` / `2026-12-03`):** T. S. Kelso, *CelesTrak GP Data* (`https://celestrak.org/NORAD/elements/`): `celestrak_starlink_gp.json` (`11,178` objects), `celestrak_stations_gp.json` (`ISS ZARYA`, `NORAD 25544`), `celestrak_iridium_next_gp.json` (`80` objects), `celestrak_oneweb_gp.json` (`651` objects).
- **NASA Astrobee (`Apache-2.0`):** NASA Ames Research Center, `nasa/astrobee` (`https://github.com/nasa/astrobee`, commit `bf43a42d5f89bf0679e51ab25e7a9b7800313e9c`): `worlds/iss.config`, `choreographer.config`, `geometry.config`, `gnc.config`.
- **ESA Kelvins Collision Avoidance Benchmark:** Uriot, T., Izzo, D., Simões, L. F., Abay, R., Chamieh, N., Martinez, M. C., et al. (2022). "Spacecraft Collision Avoidance Challenge: Design and Results of a Machine Learning Competition." *Astrodynamics*, 6(2), 121–140.
- **Space Radiation & Data-Center SDC Literature:** NASA `AE9/AP9/IRENE` radiation belt models; NASA Electronic Parts and Packaging (`NEPP`) Program / IEEE *Transactions on Nuclear Science* HBM SEE characterization; HPE *Spaceborne Computer-2* (`SBC-2`, `400 km` ISS); Hochschild, P. H., et al. (2021), "Cores That Don't Count," *HotOS*; Dixit, H. D., et al. (2021), "Silent Data Corruptions at Scale," *arXiv:2102.11245*.
- **Orbital Bus & Thermal Public Filing:** SpaceX FCC Application File `SAT-LOA-20260108-000161` (`Nov 25, 2026`) `AI1` orbital compute platform (`500–1,002 km`, `75 m × 30 m`, `175 kW` avg / `250 kW` peak, `160 m²` radiator); CODATA 2019 Stefan-Boltzmann constant.
- **Formal-IR & Post-Quantum References:** Fearon, J. D. (1995), "Rationalist Explanations for War," *International Organization* 49(3); Spaniel, W. (2019), *Bargaining over the Bomb*, Cambridge University Press; NIST FIPS 205 (2024), *Stateless Hash-Based Digital Signature Standard (SLH-DSA)*; CISA/NSA/ONCD (December 2, 2026), *Post-Quantum Cryptography Migration Guidance*.
- **Software & Package Licenses:** Lean `4.36.0` and `leanchecker` are licensed under **Apache-2.0**. Original standalone Lean proofs, verification scripts, figures, and manuscript text in this package are released under **MIT / Apache-2.0**.
