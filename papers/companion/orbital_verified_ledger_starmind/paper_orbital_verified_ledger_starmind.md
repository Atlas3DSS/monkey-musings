# Verified-Ledger Orbital Compute Swarms: Blackout-Invariant Conjunction Safety, Radiation-Thermal Compute Efficiency, Optical ISL Rollups, and Formal Phase Boundaries

**Epistemic Boundary (`ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`):** Claims in this paper are separated into three layers. **Layer A** fixes constants from public orbital catalogs, spacecraft configurations, radiation/thermal models, and terrestrial silicon benchmarks (`CelesTrak 2026-12-02`, `nasa/astrobee` Apache-2.0, ESA Kelvins CDM bounds, NASA AP9/NEPP, SpaceX FCC File `SAT-LOA-20260108-000161`). **Layer B** runs deterministic CPU continuous-time 3D Hill–Clohessy–Wiltshire (`HCW`) and discrete-event radiation/ISL Monte Carlo simulations (**not flight-qualified hardware**, not a substitute for 6-DOF attitude/slosh/J2/drag flight software, proton-beam qualification, or flat-sat testing). **Layer C** checks rational-arithmetic phase boundaries in core Lean `4.36.0` (`lake env leanchecker`). Every failed gate, null sensitivity, and physical boundary is reported verbatim.

---

## Plain-English Overview: Air-Traffic Control in a 128-Byte Receipt

*(Boundary — `ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`: swarm, radiation, and optical link results below come from CPU simulations anchored to public orbital catalogs and terrestrial GPU benchmarks, paired with machine-checked rational proofs—not flight-qualified hardware.)*

Low-Earth orbit (`500–1,002 km`) breaks terrestrial cluster assumptions. Spacecraft lose ground-gateway contact `94.78%–96.57%` of the time, wait `15 s` to re-aim cross-seam optical terminals, cross South Atlantic Anomaly (`SAA`) proton belts, and reject heat through finite deployable radiators (`175 kW / 160 m²`). Broadcasting planned trajectories all-to-all (`O(N^2)` consensus) saturates inter-satellite bandwidth and propellant, colliding in `100%` of calm and stressed runs.

Air-traffic control inside a `128`-byte `SHA-256` receipt removes all-to-all chatter. Each spacecraft requests a pre-verified, non-overlapping space-time corridor lease backed by a terminal safe-hold slot. Under `70%` radio blackout (`10 s` delay) or `64` planners hallucinating identically ($\rho = 1.0$), every craft finishes its cleared corridor or coasts safely. Across `360` nominal-actuator 3D orbital episodes, Verified-Ledger leases logged `0/360` collisions (`min sep 3.16 m`), cut propellant $\Delta v$ by `10.4%–23.5%`, and reduced traffic `8,403×–21,504×` (`4,502×` NACK-charged; fixed-6-lane congestion pulls `N = 64` throughput to `79.0%`).

Receipt discipline also maps compute and link limits:

- **Radiation & radiator yield:** Because radiator rejection scales linearly with area, verified tasks per `kW·hr` and per `m²·hr` scale identically. Cleaved `50%` hot-core inference with `0.639 ms` recurrent rollback outperforms uncheckpointed Stock `2.70×–5.75×` at `T = 1,024` and `3×` TMR `8.14×–9.01×` across all `14` single-stream cells—while logging a `1.77×–1.93×` batch-matched null. Commit gates caught `10,000/10,000` (`100%`) KV and receipt flips, yet `50,000` normal-range `FP16` weight flips caused `0%` `NaN` traps and escaped into prose, proving hardware SECDED ECC plus `SHA-256` scrubbing (`18.78% -> 0.0115%` MC / `0.0113%` analytical, `1,633×` cut) remain mandatory.
- **Optical laser rollups:** Across `144` satellites (`6` shells), `200`-byte hash-chained receipts reached `100.00%` `6`-hop completion versus `2.50%` for `13.06 MB` raw KV (`65,004.3×` compression). Two hard boundaries remain: a sparse `72`-satellite CelesTrak subset capped at `92.00%` (failing `95%`), and `3`-hop cold-KV reopens breach `95%` SLA at `0.86%/hop`.

Cryptography stops at broken hardware (`Wall #2`): even with `100%` valid receipts, collisions begin sharply once physical error exceeds software margin (`1.00 m` IMU, `0.012 m/s²` thruster, `20.0 m` CDM; $\delta_{\text{crit}} = \delta_{\text{margin}}$). For zero-IP global Space Traffic Management, hash-only `STARKs + SLH-DSA` receipts verify separation without revealing propulsion or model weights, while ground radars and optical telescopes narrow physical spoofing in open LEO. Non-cooperative dead debris and deliberate kinetic anti-satellite (`ASAT`) weapons remain outside cryptographic enforcement.

---

## Summary of Results

Proliferated LEO (`500–1,002 km`) compute constellations face four coupled operational constraints: `94.78%–96.57%` ground-gateway blackouts (`15 s` cross-seam pointing acquisition), `100×–1,000×` higher SAA proton fluxes than the `400 km` ISS orbit, radiator-limited cooling (`175 kW` average across `160 m²`), and confidentiality across sovereign or commercial operators. Across four simulation and formal stages (`1,388` 3D HCW episodes, `4,000`-task/cell radiation sweeps, `400`-workflow 6-hop optical ISL trials, and `388,244` exact-rational checks), five findings hold:

1. **Blackout- and hallucination-invariant conjunction safety (Stage 1):** Across `360` nominal-actuator 3D HCW episodes (`N ∈ {8, 16, 32, 64}`, up to `70%` packet loss / `10 s` delay, `2%–5%` SEU flips, correlated neural hallucinations up to $\rho = 1.0$, live CelesTrak shells, and `75 m` formation scale), disjoint corridor leases recorded `0/360` collisions (`min sep 3.16 m >= 2.00 m`; `114.64 m >= 85.00 m` formation). Traffic drops `8,403×–21,504×` (`4,502×` NACK-charged; `909×` all-6-lane charged) and $\Delta v$ drops `10.4%–23.5%`, whereas local MPC and coupled consensus collide in `312/312` stressed runs and `48/48` blackout-free runs.
2. **Sharp physical fault boundaries under valid receipts (`Wall #2`, Stage 1):** At `0%` blackout and `100%` valid `SHA-256` receipts, physical hardware faults break safety sharply once error exceeds margin: unmodeled IMU bias causes collisions at `δ_crit = 1.00 m` (after silent docking failure from `0.50 m`), stuck thrusters break safety at `a_crit = 0.012 m/s²` (`60%` of $a_{\max}$), and `75 m` formation CDM bias breaks at `δ_crit = 20.0 m` matching ESA Kelvins radial covariance bounds.
3. **Radiator-area compute yield and mandatory hardware ECC (Stage 2):** At `175 kW / 160 m²` (`340.96 K / 67.81 °C` two-sided), cleaved `50%` hot-core inference with `0.639 ms` recurrent rollback yields `2.70×–5.75×` vs Stock and `8.14×–9.01×` vs `3×` TMR across all `14` single-stream cells (`T = 1,024`), while quiet batch-matched adaptive mode (`77.42 vs 35.17 tok/s`) yields only `1.77×–1.93×` (`< 2×`). Commit gates catch `10,000/10,000` (`100.00%`) KV/`M_t`/receipt flips (`0` poisoned commits), whereas `50,000` normal-range `FP16` waking-weight flips produce `0%` `NaN`/`Inf` traps (`27.96%` top-1 flips on exponent bits), keeping SECDED ECC plus periodic `SHA-256` scrubbing mandatory (`18.78% -> 0.0115%` MC / `0.0113%` analytical, `1,633×` cut).
4. **Optical ISL rollups and reopen latency walls (Stage 3):** On a 144-satellite 6-shell constellation (`4`-terminal ephemeris-aware routing, `T_acq = 15.0 s`, `25.0 s` SLA), `200 B` receipts reach `100.00%` (`400/400`) completion vs `2.50%` (`10/400`) for `13.06 MB` raw KV (`+97.50 pp`, `65,004.3×` per-hop compression). On a sparse `72`-satellite CelesTrak subset, completion stalls at `92.00%` (`368/400`, `7.00%` coverage floor), and ephemeris-blind routing falls to `94.75%`. Triggering `3`-hop cold-KV reopens breaches `95%` SLA at `0.86%/hop` (`2.00%/hop` pipelined for `13.06 MB`) and reaches `1.0×` traffic parity at `33.33%/hop` (`13.06 MB`) / `4.65%–4.87%/hop` (cold archive).
5. **Zero-IP Space Traffic Management & hash-only `{CRH}` receipts (Section 6):** Open-sky radar/optical tracking constrains cooperative physical spoofing to tracking covariance bounds while leaving non-cooperative dead debris and kinetic ASATs outside cryptography. Because receipt tamper-evidence requires only `{CRH}`, cross-operator deployments should instantiate on hash-based **STARKs / FRI** and **NIST FIPS 205 (SLH-DSA)**.

### Consolidated Stage Summary

| Stage / Pillar | Scope (`ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`) | Headline Measurement | Honest Failure / Boundary |
|---|---|---|---|
| **Stage 1: 3D HCW Conjunction & Corridor Ledger** | `1,388` continuous-time 3D HCW episodes; CelesTrak `2026-12-02` + `nasa/astrobee` + ESA Kelvins + `75 m` truss | `0/360` collisions (`min sep 3.16 m`); `8,403×`–`21,504×` BW compression (`4,502×` NACK-charged); `114.6%` (`N=32`) / `79.0%` (`N=64`) throughput | Fixed 6-lane congestion causes `5,098` conflict rejects at `N=64`; Wall #2 breaks at `δ_crit = 1.00 m`, `a_crit = 0.012 m/s²`, `20.0 m` CDM |
| **Stage 2: LEO Radiation SEU & Radiator Efficiency** | `4,000` tasks/cell MC; NASA AP9/NEPP + Stefan-Boltzmann `175 kW / 160 m²` + `5` terrestrial silicon JSONs | `2.70×–5.75×` vs Stock & `8.14×–9.01×` vs `3×` TMR (`T=1,024`); `10,000/10,000` commit-gate SEU catch; `1,633×` ECC+scrub poison cut | Quiet batch-matched adaptive `1.77×–1.93×` `< 2×` vs Stock; `100%` unverified prose weight-flip escape (`0%` `NaN` traps) without ECC |
| **Stage 3: Optical Laser ISL Churn & Receipt Rollups** | `400` 6-hop workflows × `2,401` steps (`12,000 s`); Kepler+J2 on 6-shell `144`-sat & live `72`-sat CelesTrak GP | 6-shell: `100.00%` vs `2.50%` raw KV (`65,004.3×` compression); gateways `94.78%–96.57%` offline; `p_reopen_95sla* = 0.86%/hop` | Sparse 72-sat fails `95%` at `92.00%` (`7.00%` coverage floor); ephem-blind drops to `94.75%`; `T_acq = 30 s` collapses both arms (`4.0%`); archive parity at `4.65%–4.87%` |
| **Stage 4: Formal Phase Boundaries** | Core Lean `4.36.0` (`OrbitalVerifiedLedger.lean`), `49/49` checked decls, `0` custom axioms, `388,244` exact checks | `0` mismatches (`2.220e-16` float parity); exact `q ∈ (0.003247, 0.65)` `2×` window (`1×` TMR at `0.825`) | `q = 0` gives `1.905× < 2×` dense; `q >= 0.65` drops below `2×` TMR (`q >= 0.825` `1×` overtake); `δ_crit = δ_margin` sharp |

---

## 1. Epistemic Grounding: Layer A Public Data & Audited Terrestrial Silicon

Every simulation parameter in Sections 2–4 traces directly to public catalogs or local benchmark bundles:

| Domain | Authoritative Layer A Reference | Exact Constants Used |
|---|---|---|
| **LEO Orbital Catalogs** | CelesTrak Live GP (`2026-12-02` / `2026-12-03T05:40:43Z`) | Starlink: `11,178` objects (`107` in `500–1,002 km`, `3,310` in `480–1,020 km`; median `515.34 km`, $n = 0.0011031\text{ rad/s}$, $T = 5,696.0\text{ s}$, $v_{\text{circ}} = 7.6041\text{ km/s}$); ISS ZARYA (`NORAD 25544`): `417.63 km` ($T = 5,575.3\text{ s}$); Iridium-NEXT: `80` objects (`777.67 km`, $T = 6,024.2\text{ s}$); OneWeb: `651` objects (`3` in `480–1,020 km`). |
| **Free-Flyer GNC Configs** | NASA `nasa/astrobee` (`Apache-2.0`, commit `bf43a42d5f89bf0679e51ab25e7a9b7800313e9c`) | Mass $m = 9.584\text{ kg}$; `difficult` mode $a_{\max} = 0.0200\text{ m/s}^2$, $v_{\max} = 0.4000\text{ m/s}$ (`nominal`: `0.0175 m/s²`, `0.2000 m/s`); `tolerance_pos = 0.05 m`, `time_buffer = 10.0 s`; hard-body keep-out diameter $d_{\min} = 2.0\text{ m}$ (`1.0 m` keep-out radius per craft). |
| **Conjunction Covariance** | ESA Kelvins CDM Benchmark (Uriot et al. 2022, *Astrodynamics* 6(2)) | Operational RTN screening bounds: `t_sigma_r <= 20 m`, `t_sigma_t <= 2,000 m`, `t_sigma_n <= 10 m`. |
| **Orbital Compute Bus & Thermal Physics** | SpaceX FCC File `SAT-LOA-20260108-000161` (`Nov 25, 2026`) `AI1`; CODATA 2019 $\sigma = 5.670374419 \times 10^{-8}\text{ W m}^{-2}\text{ K}^{-4}$ | `500–1,002 km` shells (`30°` / SSO), `75 m × 30 m` wingspan (`40.39 m` half-diagonal -> $d_{\min} = 85.0\text{ m}$ formation keep-out), `210 kW` solar array, `175 kW` avg / `250 kW` peak payload, `160 m²` deployable radiator, `72` Rubin GPUs (`2.431 kW` & `2.222 m²`/slot, `1.094 kW/m²`). At $\varepsilon = 0.90, T_{\text{sink}} = 230\text{ K}$: two-sided `320 m²` reaches **`340.96 K` (`67.81 °C`)** avg / **`366.83 K` (`93.68 °C`)** peak; one-sided `160 m²` reaches `394.54 K` (`121.39 °C`) avg / `427.55 K` (`154.40 °C`) peak. |
| **LEO / SAA Radiation** | NASA `AE9/AP9/IRENE`, HPE `SBC-2` (`400 km`), NASA `NEPP` / IEEE `TNS`, Hochschild et al. (2021), Dixit et al. (2021) | `400 km` ISS SAA ($E > 50\text{ MeV}$): `10^1–10^2 p/cm²/s`; `500–1,002 km` SAA rises `100×–1,000×` (`10^3–10^5 p/cm²/s`). At mid cross-section $\sigma = 3.162 \times 10^{-15}\text{ cm}^2/\text{bit}$, unmitigated Stock HBM hits `338.5 SEU/GPU-hr` (`400 km`), `33,854` (`800 km`), and `338,538` (`1,002 km`) vs `191,374 SEU/GPU-hr` (`-43.47%`) on cleaved `CM50`; `10^-3` SECDED residual spans `0.191–338.5 SDC/GPU-hr`, bracketing `r_sdc ∈ [10^-6, 10^-2] SDC/(token·hr)`. |

Terrestrial silicon baselines anchored in the radiation/thermal and ISL stages include:
- **Cleaved `50%` hot-core (`CM50`) vs. Stock:** `19.570 GiB` (`-43.47%`, `0.0 GiB` CPU spill) vs Stock `34.619 GiB` (`12.75 GiB` spill); single-stream HumanEval+ `11.95` vs `3.59 tok/s` (`3.329×`), `K = 4` verify-and-rollback `89.63%` vs `85.98%` (`+3.66 pp`); batch smoke `B = 32` `77.42` vs `B = 28` `35.17 tok/s` (`2.201×`). Honest prose trade-off: MMLU-Pro Non-STEM drops `-38.0 pp` (`76.0% -> 38.0%`).
- **Paged experts generalist (`Arm3`):** `K = 32/128` cuts active VRAM `-58.37%` (`12,630 -> 5,258 MiB`) at `+4.98%` precopy speed (`69.61 vs 66.31 tok/s`, vs `160.23` unpaged); `K = 64/128` cuts `-39.18%` (`108.03 tok/s`), `0` greedy mismatches.
- **Dual-stream rollback & seam verification:** `M_t` FP16 snapshot+restore `0.639 ms` median (`0.668 ms` p95), `320.01 KiB` vs `11,520.0 KiB` KV (`36.00×`), `0.0` KLD / `1.0000` bitwise under Separate-Norm. Seam verification gives `+42.43%` pooled OOD KLD repair (`0/3` sink collapse), while thin zero-shot greedy seam gates failed.
- **Receipt rollup payloads:** `797`-token scratchpad KV = `13,058,048 B` (`13.06 MB`) collapsed to `200 B` SHA-256 receipt; full `5,451`-token cold archive = `89,309,184 B` (`89.31 MB` decimal / `85.17 MiB` binary; unit sensitivity in Section 4.2).

---

## 2. Stage 1 — 3D HCW Orbital Conjunction, Blackout Safety & Wall #2 Physical Faults

**Simulation Scope (`ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`):** Continuous-time 3D HCW relative orbital mechanics (`1,388` episodes, `300 s` horizon, `75 m × 30 m` bay layout with `4.6 m` station spacing at `N = 64`) compares **Arm 0** (Naive Local MPC, `64-B` beacons), **Arm 1** (Decentralized Coupled $O(N^2)$ Consensus broadcasting `1,024-B` 20-step trajectories every `2.0 s`), and **Arm 2** (Verified-Ledger disjoint space-time bubble leases + `128-B` `SHA-256` receipts + safe-hold rollback, $c_{\text{ip}} = 0$).

### 2.1 Scaling, Bandwidth Compression & Fixed-Lane Congestion (`0%` Blackout, `12` Episodes/Cell)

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

- **Why decentralized consensus fails even at `0%` blackout:** Head-on closure at $v_{\text{rel}} = 0.72\text{ m/s}$ under $2 a_{\max} = 0.040\text{ m/s}^2$ requires $d_{\text{brake}} = v_{\text{rel}}^2 / (4 a_{\max}) = 6.48\text{ m}$, exceeding the `3.68 m` avoidance trigger radius. Reactive oscillations exhaust the `4.00 m/s` propellant budget (`mean_dv = 3.99–4.00 m/s`), leaving depleted craft drifting (`89` to `1,601` collided pairs).
- **Conservative NACK-charged traffic & propellant savings:** Disjoint C² arcs eliminate avoidance chatter, cutting $\Delta v$ by **`10.4%–23.5%`** (`3.05–3.58 m/s`) with `O(N)` `2 × 128 B` request/ACK receipts (`8,403×` at `N = 32`, `21,504×` at `N = 64`). Charging `256 B` per rejected conflict at `N = 64` (`424.83` conflicts/episode) keeps **`4,502×`** compression (`134.3 KiB`; `4,211×` at `N = 32`); charging all `6` fixed lanes per conflict yields **`909×`** (`665.4 KiB`; `705×` at `70%` blackout), well above `50×`.
- **Fixed-lane congestion limit:** Across `6` fixed radial lanes (`±3.5, ±7.0, ±10.5 m`), conflict rejections jump `18.5×` from `275` (`N = 8`) to `5,098` (`N = 64`), reducing relative throughput from `139.9%` (`N = 8`) to `79.0%` (`N = 64`). Fixed-6-lane geometry approaches `50%` deadlock near `N ≈ 96–128` unless lane count scales with `N`.

### 2.2 Radio Blackouts, $\rho = 1.0$ Hallucinations, Cross-Shell Stability & Wall #2 Boundaries

- **Blackout stress (`N = 64`, `p_seu = 0.02`, `p_hall = 0.10`, `10` episodes/cell):** Increasing loss/delay from `0% / 0.5 s` to `70% / 10.0 s` leaves Arm 1 colliding in `40/40` episodes (`1,805` pairs, `minD = 0.01 m`), while Arm 2 records **`0/40` collisions** (`minD = 3.16–3.18 m`), reducing throughput `-30.2%` (`57.3 -> 40.0` tasks) and rejecting `74` corrupted receipts and `1,822` unsafe plans at `70%` blackout (`181.5 KiB`, `3,332×` below Arm 1's `604,800 KiB`).
- **Correlated neural hallucinations (`N = 64`, $\rho \in \{0.0, 0.5, 0.9, 1.0\}$, `25%` loss, `p_seu = 0.05`):** Arm 0 (`40/40`, `13,379` pairs) and Arm 1 (`40/40`, `6,426` pairs) collide in every episode. At **$\rho = 1.0$** (`64` planners hallucinating identically), envelope rollback rejects all `1,359` unsafe proposals and `141` corrupted receipts, holding **`0/10` collisions** (`minD = 3.17 m`, `55.0` vs `39.7` tasks).
- **Cross-shell LEO & `75 m` formation tests (`N = 16`, `50%` blackout, $\rho = 0.9$, `8` episodes/shell):** Arm 2 keeps **`0/8` collisions** across ISS (`417.6 km`, `minD = 3.18 m`), Starlink (`515.3 km`, `3.21 m`), Iridium-NEXT (`777.7 km`, `3.22 m`), and `AI1` `75 m` formation ($d_{\min} = 85.0\text{ m}$, margin `15.0 m`: `0/8` collisions, `minD = 114.64 m`, `20.1` tasks = `2.12×` Arm 1, `26.0 KiB` = `1,385×`), whereas Arm 1 collides in `32/32`.
- **Wall #2 physical hardware fault thresholds (`0%` blackout, `100%` valid `SHA-256` receipts):**
  1. *Unmodeled IMU bias (`N = 32`, `0.60 m` margin):* `0/12` collisions up to `0.80 m`, yet `0.50–0.80 m` causes silent docking misses (`0.0` physical dockings); collisions start at **`δ_crit = 1.00 m`** (`4/12`, `minD = 1.51 m`) and reach `12/12` at `1.50 m` (`36` pairs) and `3.00 m` (`120` pairs).
  2. *Stuck thruster (`N = 32`, `2` faulted craft, $a_{\max} = 0.020\text{ m/s}^2$):* Closed-loop PD absorbs `<= 0.008 m/s²` (`0/12`); collisions onset at **`a_crit = 0.012 m/s²`** (`1/12`, `minD = 1.32 m`), rising to `10/12` at `0.025–0.030 m/s²`.
  3. *`75 m` formation CDM bias (`15.0 m` margin, $d_{\min} = 85.0\text{ m}$):* `0/8` up to `15.0 m`; first collision at **`δ_crit = 20.0 m`** (`1/8`, `minD = 83.85 m`), matching ESA Kelvins' `t_sigma_r <= 20 m` bound.
- **HCW passive coast note:** Over `300 s`, harmonic cross-track motion satisfies $|\cos(nt)| \ge 0.9457$, keeping `4.6 m`-spaced bays `>= 4.35 m` apart unpowered; multi-orbit zero-thrust coasts cross the nodal line near $T/4 \approx 23.7\text{ min}$ without $y$-staggering or `1.6e-5 m/s²` holding thrust.

![Figure 1: 3D HCW Orbital Swarm Conjunction Safety, Bandwidth Scaling, and Wall #2 Physical Fault Boundaries](figures/fig1_orbital_conjunction_and_blackout.png)
*Figure 1 (`figures/fig1_orbital_conjunction_and_blackout.png`): Stage 1 3D HCW simulation (`1,388` episodes, `ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`): separation under `70%` blackout and $\rho = 1.0$ hallucinations (A), `O(N)` vs `O(N^2)` wire scaling (B), fixed-6-lane congestion (C), and Wall #2 hardware fault thresholds despite valid `SHA-256` receipts (D).*

---

## 3. Stage 2 — LEO `500–1,002 km` Radiation SEU & `175 kW / 160 m²` Radiator Efficiency

**Simulation Scope (`ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`):** Discrete-event Monte Carlo (`4,000` tasks/cell, `seed = 20261202`) grounded in terrestrial benchmarks (Section 1), NASA AP9/NEPP HBM flux brackets, and the `175 kW / 160 m²` Stefan-Boltzmann budget (`1.094 kW/m²`, `2.431 kW` & `2.222 m²`/GPU slot).

### 3.1 Verified Tasks per `kW·hr` and per `m²·hr` Radiator

| `r_sdc` [`SDC/(tok·hr)`] | `T = 1,024` `Arm0` Stock (`/kW·hr`) | `T = 1,024` `Arm1` `3× TMR` | `T = 1,024` `Arm2` `CM50+Rollback` (`/kW·hr` \| `/m²·hr`) | `T = 1,024` `Arm2 / Arm0` | `T = 1,024` `Arm2 / TMR` | `T = 4,096` `Arm0` (`/kW·hr`) | `T = 4,096` `Arm2` (`/kW·hr` \| `/m²·hr`) | `T = 4,096` `Arm2 / Arm0` |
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

*(Exact off-grid `r_sdc = 1e-1` burst-tail `Arm2 / TMR` ratio rounds to `7,024.8×` from `7,024.8474`.)*

- **Single-stream radiator gain:** Across all `14` `10^-6 .. 10^-2` cells, `Arm2` clears `>= 2.0×` with minimums **`2.70×`** vs Stock and **`8.14×`** vs `3×` TMR (`Arm2b` greedy `K = 1` rollback reaches `14.577–14.985` tasks/`kW·hr` at `T = 1,024`).
- **Batch-matched null (`1.77×–1.93×` `< 2×`):** At batch smoke throughput (`CM50 B = 32 = 77.42 tok/s` vs `Stock B = 28 = 35.17 tok/s = 2.201×`), adaptive `K = 4` retries add `~28%` token overhead, lowering `Arm2` (`76.89–80.33` tasks/`kW·hr`) to **`1.77×–1.93×`** vs Stock (`40.78–44.03`, while staying `5.32×–5.64×` over TMR `14.20–14.44`). Without CPU-spill penalties, adaptive retries erase the `2×` margin over uncheckpointed Stock unless single-pass `K = 1` rollback or higher radiation flux dominates.
- **Generalist paged experts (`Arm3`):** Paged `K = 32/128` (`-58.37%` active VRAM) reaches `1.641–1.955` tasks/`kW·hr` at `T = 1,024`. Applying the RTX 4090 paged/unpaged factor (`0.434×`) to an already CPU-spilling `32 GiB` rate (`3.59 -> 1.56 tok/s`) double-counts PCIe cost; operationally `Arm3` fits mixed prose+code models into `<= 8–16 GiB` allocations without `CM50`'s `-38.0 pp` prose degradation.

### 3.2 Commit-Gate Interception & Mandatory Hardware ECC Boundary

- **Commit-gate SEU checks (`10,000/10,000` caught):** Injecting `10,000` bit flips (`85%` 1-bit, `15%` 2–4-bit MBUs) into `FP16` KV slices (`1,024 B`, `3,334` flips), `M_t` recurrent state (`512 B`, `3,333` flips), and `128-B` `SHA-256` receipts (`3,333` flips) achieved **`100.00%` rejection** (`0` poisoned commits).
- **Static waking-weight flips (`50,000` `FP16` flips in `128 × 128` weights):**
  - *Why `NaN`/`Inf` trapping fails (`0%` traps, `100.00%` prose escape):* All `50,000` single-bit flips remained finite (`nan_inf_trap_fraction = 0.0`). For $w \sim \mathcal{N}(0, 0.08)$ ($\max |w| < 1.0$), every binary16 exponent stays below `15`, so no single bit flip forms all-ones `exp = 31` (`NaN`/`Inf`); production models with rare outlier weights $|w| \ge 1.0$ will show small non-zero trap rates on outliers while normal weights stay finite.
  - *Bit-field sensitivity:* Exponent flips (`bits 10–14`, `15,598` trials) flipped greedy `top-1` in **`27.96%`** (`4,361`) and drove `KLD >= 0.05` in **`19.95%`** (`3,112`); sign flips (`3,078`) altered `top-1` in `2.05%` (`63`); mantissa flips (`31,324`) altered `top-1` in `0.013%` (`4`).
  - *Sticky `100`-task burst window (`q = 0.004428`, `50`-task `SHA-256` scrub):*

| Protection Stack | Workload Regime | MC Poisoned Tasks (%) | Analytical Expected Poisoned (%) | Silently Escaped Tasks (%) |
|---|---|---:|---:|---:|
| Rollback Only (No ECC, No Scrub) | Unverified Prose | `18.78%` | `19.42%` | **`18.78%`** |
| Rollback Only (No ECC, No Scrub) | Deterministic Code | **`19.81%`** | `19.42%` | `0.00%` *(retries fail stickily until scrubbed)* |
| Rollback + `50`-Task `SHA-256` Scrub (No ECC) | Unverified Prose | `10.56%` | `10.52%` | `10.56%` |
| **Hardware SECDED ECC (`10^-3` res.) + Rollback + Scrub** | **Unverified Prose** | **`0.0115%`** | **`0.0113%`** | **`0.0115%`** (`1,633×` MC cut) |
| **Hardware SECDED ECC (`10^-3` res.) + Rollback + Scrub** | **Deterministic Code** | **`0.00%`** *(Poisson zero-hit)* | **`0.0113%`** | **`0.00%`** *(analytical)* |

*(Analytical expectation under `10^-3` SECDED ECC + `50`-task scrub is **`0.0113%`** (`1.13 × 10^-4`) for both prose and deterministic code; the `N = 2,000`-window code MC run across `200,000` tasks hit `0.00%` because expected $\lambda = 0.886$ has `41.2%` zero-hit probability, while silent code escape stays `0.00%`.)*

![Figure 2: LEO Radiation SEU and Stefan-Boltzmann Radiator Compute Efficiency](figures/fig2_radiation_seu_and_radiator_efficiency.png)
*Figure 2 (`figures/fig2_radiation_seu_and_radiator_efficiency.png`): Stage 2 discrete-event radiation/thermal simulation (`ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`): verified tasks per `kW·hr` (A) and per `m²·hr` (B), commit-gate catch vs static weight escape (C), and SECDED ECC + scrub sticky-poison reduction (D).*

---

## 4. Stage 3 — Optical Laser ISL Topology Churn & Multi-Satellite Receipt Rollups

**Simulation Scope (`ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`):** Vectorized Keplerian + J2 secular propagation (`12,000 s`, `dt = 5.0 s`, `2,401` steps; range `<= 3,500 km`, limb tangent `>= 80 km`, slew `<= 1.5 deg/s`) across a 144-satellite 6-shell `500–1,002 km` Walker-Delta constellation and a sparse 72-satellite CelesTrak GP subset (24 Starlink `43°–53°`, 24 Starlink `70°`, 24 Iridium-NEXT `86.4°`), evaluating `400` 6-hop workflows (`50%` cross-seam, `4` terminals/craft, `100 Mbps / 16 flows = 6.25 Mbps/flow`, `T_acq = 15.0 s`, `25.0 s` hop SLA).

### 4.1 Ground-Gateway Blackouts & Multi-Hop Receipt Completion

Across `6` ground gateways (`el >= 25°`), satellites remain offline **`94.78%`** (6-shell, median blackout `3,152.5 s`, p95 `8,681.0 s`) to **`96.57%`** (live CelesTrak GP, median `4,055.0 s`, p95 `9,870.0 s`) of the orbit, precluding continuous terrestrial orchestration. Binary `200 B` hash-chained receipt frames (`MSRK` header, workflow/hop/satellite IDs, `prev_hash`, `kv_merkle_root`, `step_digest`, `receipt_hash`) verify in **`0.902 µs`** median (`2,000/2,000`) and reject **`500/500` (`100.0%`)** corrupted or forged frames.

| Constellation & Routing Regime | Arm | Workflow Completion | Hop Completion | Median Hop Lat. | p95 Hop Lat. | Handover Drops | Total Wire Traffic | Measured Per-Hop CR (Nominal) | `>=95%` Target |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| **6-Shell `500–1,002 km`** (4-term, ephem-aware) | Raw KV (`13.06 MB`) | `2.50%` (`10/400`) | `57.65%` | `16.724 s` | `31.725 s` | `22` | `11.97 GB` | `1.0×` | Baseline |
| **6-Shell `500–1,002 km`** (4-term, ephem-aware) | **Receipt (`200 B`)** | **`100.00%`** (`400/400`) | **`100.00%`** | **`0.0090 s`** | **`15.011 s`** | **`0`** | **`480.0 KB`** | **`65,004.3×`** (`65,290.2×`) | **PASS** |
| 6-Shell (Ablation: 4-term, ephem-blind) | Receipt (`200 B`) | `94.75%` (`379/400`) | `99.10%` | `0.0091 s` | `15.011 s` | `25` | `465.2 KB` | `65,242.2×` (`65,290.2×`) | FAIL (`-0.25 pp`) |
| 6-Shell (Ablation: infinite pre-locked) | Raw KV / Receipt | `87.25%` / `100.00%` | `97.75%` / `100.00%` | `16.72 s` / `7.0 ms` | `16.73 s` / `11.6 ms` | `38` / `0` | `29.71 GB` / `480.0 KB` | `65,675.3×` (`65,290.2×`) | PASS |
| **Live CelesTrak 72-Sat GP** (4-term, ephem-aware) | Raw KV (`13.06 MB`) | `32.75%` (`131/400`) | `81.90%` | `16.722 s` | `31.725 s` | `47` | `19.08 GB` | `1.0×` | Baseline |
| **Live CelesTrak 72-Sat GP** (4-term, ephem-aware) | **Receipt (`200 B`)** | **`92.00%`** (`368/400`) | **`98.59%`** | **`0.0076 s`** | **`15.011 s`** | **`32`** | **`447.4 KB`** | **`65,131.0×`** (`65,290.2×`) | **FAIL** (sparse 72-sat) |
| Live CelesTrak 72-Sat GP (infinite pre-locked) | Raw KV / Receipt | `80.50%` / `92.00%` | `96.37%` / `98.59%` | `16.72 s` / `7.2 ms` | `16.73 s` / `11.5 ms` | `60` / `32` | `27.77 GB` / `447.0 KB` | `65,515.0×` (`65,290.2×`) | Coverage floor |

- **Why raw KV fails (`2.50%`):** Cross-shell link setup adds `T_acq = 15.0 s`. A `200 B` receipt finishes in `15.008 s <= 25.0 s`, whereas `13.06 MB` KV needs `16.71 s` serialization time (`31.72 s > 25.0 s`), breaching SLA on `97.5%` of workflows.
- **Two honest limits:** Ephemeris-blind routing slews onto setting links (`< 15.0 s` left), triggering `25` wasted PAT slews and dropping completion to `94.75%`; ephemeris-aware filtering (`rem_s > T_acq`) removes all `25` drops. Separately, downsampling `72` of `11,258` active satellites leaves `7.00%` cross-seam zero-degree outage, capping completion at **`92.00%`** even with unlimited pre-locked terminals.

### 4.2 Cold-KV Reopen Latency Wall & Archive Byte-Unit Sensitivity

When downstream checks flag an anomaly with probability `p_reopen` per hop and fetch cold KV over `h_back = 3` backhaul ISL hops, expected payload is `E[B(p)] = B_rec + p * h_back * B_reopen`:

| Reopen Payload Mode | `p_reopen_95sla*` (Store-and-Fwd) | `p_reopen_95sla*` (Pipelined) | `p_100x*` (`h = 3`) | `p_100x*` (`h = 1`) | `p_parity*` (`1.0×`, `h = 3`) | `p_parity*` (`1.0×`, `h = 1`) |
|---|---:|---:|---:|---:|---:|---:|
| **Branch KV (`13,058,048 B` / `13.06 MB`)** | **`0.857%`** (`0.86%`) | **`2.00%`** | **`0.333%`** | `0.998%` | **`33.33%`** | `100.0%` |
| **Cold Archive (spec `93,648,322 B` / `89.31 MiB`)** | **`0.857%`** (`0.86%`) | **`0.857%`** (`0.86%`) | **`0.0464%`** | `0.139%` | **`4.65%`** | `13.94%` |
| *Cold Archive exact decimal (`89,309,184 B` / `89.31 MB`)* | *`0.857%` (unchanged)* | *`0.857%` (unchanged)* | *`0.0487%`* | *`0.146%`* | *`4.87%`* | *`14.62%`* |

- **Decimal-MB vs. binary-MiB check:** The exact audited cold-archive size is `89,309,184 B` (`89.31 MB` decimal / `85.17 MiB` binary), whereas Stage 3's spec interpreted `89.31` as `89.31 MiB` (`93,648,322 B`, `+4.86%`). Using exact `89,309,184 B` leaves completion rates, `13.06 MB` thresholds, and the `0.86%/hop` SLA wall (`114.32 s >> 25 s`) unchanged (`1 - 0.95^(1/6) = 0.851%`), shifting only secondary archive `1.0×` traffic parity from `4.65%` to **`4.87%`**.
- **Link speed & acquisition sensitivity:** Raising links to `1 Gbps` (`62.5 Mbps/flow`) lifts raw `13.06 MB` completion to `100.00%`, but `5%` cold-archive reopens stay capped at `73.75%` (`34.29 s > 25 s`). Conversely, slowing optical acquisition to **`T_acq = 30.0 s > 25.0 s`** collapses both arms (`raw_kv = 2.00%`, `receipt_only = 4.00%`, p95 `30.01 s`).

![Figure 3: LEO Optical Laser ISL Topology Churn and Multi-Satellite Receipt Rollups](figures/fig3_isl_topology_churn_and_rollups.png)
*Figure 3 (`figures/fig3_isl_topology_churn_and_rollups.png`): Stage 3 optical ISL simulation (`ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE`): ISL contact windows vs `94.8%–96.6%` gateway blackouts (A), 6-hop reopen SLA wall at `0.86%/hop` (B), and `100×` / `1.0×` traffic crossovers (C).*

---

## 5. Stage 4 — Formal Phase Boundaries (`OrbitalVerifiedLedger.lean`)

**Verification Scope (`lean4/orbital_verified_ledger/`):** Standalone script [OrbitalVerifiedLedger.lean](lean4/orbital_verified_ledger/OrbitalVerifiedLedger.lean) (`1,540` lines, zero external packages, `lake build` zero warnings/errors, `lake env leanchecker` exit `0`, **`49/49`** declarations checked via `CheckAxioms.lean` with `11` zero-axiom declarations and `0` custom axioms) proves `23` rational-arithmetic statements over `Rat`, cross-checked against **`388,244`** exact `Fraction` evaluations (`0` mismatches, max float64 discrepancy `2.220e-16`):

| Family | Key Identifiers (`OrbitalVerifiedLedger.*`) | Proved Formal Boundary & Modeling Scope |
|---|---|---|
| **Helpers (`2`)** | `rat_bernoulli_sub`, `rat_bernoulli_upper` | Constructive lower/upper Bernoulli bounds $1 - np \le (1 - p)^n$ and $(1 - p)^n(1 + np) \le 1$ for $0 \le p \le 1$. |
| **`T_SM1` (`5`)** | `t_sm1_vec3_lagrange_cauchy_schwarz`, `t_sm1_reverse_triangle_3d`, `t_sm1_blackout_invariant_lease_safety`, `t_sm1_total_permanent_blackout_corollary`, `t_sm1_monotonic_margin_slack` | 3D Euclidean reverse triangle inequality over `Rat^3`: disjoint leases with $d_{\text{sep}} = d_{\min} + 2\delta_{\text{margin}}$ preserve $d_{\min}^2 \le \text{distSq}_3$ under arbitrary or total permanent radio blackout (`9,600` cross-mode + `48,000` blackout checks, `0` collisions). |
| **`T_SM2` (`4`)** | `t_sm2_hash_chain_collision_extractor`, `t_sm2_crh_exact_tamper_evidence`, `t_sm2_seu_and_stale_epoch_lease_immunity`, `t_sm2_constructive_broken_hash_forgery` | Hash-only `{CRH}` tamper-evidence iff and SEU/stale-epoch/tombstone/monotonic-epoch immunity (`0` pairing or lattice assumptions), plus `mod 2` broken-hash forgery showing `{CRH}` necessity. `CollisionResistant2` models ideal injectivity (proved non-vacuous by `IdealDigest`), while `SHA-256` provides advantage $\le q_{\text{hash}}^2 / 2^{256}$ (`1,000/1,000` SEU + `500/500` stale + `500/500` tombstone rejects). |
| **`T_SM3` (`3`)** | `t_sm3_rho1_correlated_hallucination_zero_collisions`, `t_sm3_explicit_safety_liveness_tradeoff`, `t_sm3_unguarded_rho1_guarantees_collision` | Sound envelope gating keeps `0` collisions under arbitrary or identical $\rho = 1$ hallucinations by coasting safely when unsafe proposals are rejected, whereas unguarded execution forces `distSq3 = 0 < dMin^2`. Numerical sweep (`319,200` pair checks) models $0 < \rho < 1$ via uniform simultaneous shocks (`accepted_liveness_rate ≈ 1 - ρ`), while the formal guarantees quantify universally over proposals. |
| **`T_SM4` (`6`)** | `t_sm4_isl_bandwidth_compression_iff`, `t_sm4_radiator_watt_equivalence`, `t_sm4_thermal_breakeven_vs_tmr_iff`, `t_sm4_thermal_breakeven_vs_dense_iff`, `t_sm4_two_sided_seu_window_and_witness`, `t_sm4_reopen_compression_and_saturation_iff` | Exact $O(N B_{\text{rec}})$ vs $O(N^2 B_{\text{traj}})$ scaling (`248×` at `N = 32`, `504×` at `N = 64`, `1,016×` at `N = 128`); radiator-Watt equivalence; two-sided `> 2×` SEU window `q ∈ (0.003247, 0.65)` at `c_core = 1/2, c_rb = 21/20, M = 16` (`q = 0` yields `1.905× < 2×` dense; `q = 0.01` yields `2.215×` dense and `5.657×` TMR; `q >= 13/20 = 0.65` drops below `2×` TMR with `1.714×` at `q = 0.70`; literal `1×` TMR overtake occurs at `q >= 33/40 = 0.825`); exact reopen threshold `p_reopen_100x* = 163/16325 = 0.9985%` (`h_back = 1`) and `1 MB` saturation `7.6554%`. Models `3×` TMR conservatively as `1 / (3 * E_0)` omitting voter power and double-faults. |
| **`T_SM5` (`3`)** | `t_sm5_ideal_crh_instance` *(zero axioms)*, `t_sm5_wall2_concrete_collision_witness`, `t_sm5_wall2_sharp_threshold_general` | Proves `IdealDigest` satisfies `CollisionResistant2` without axioms, constructs an `AI1`-scale collision (`d_min = 100 m`, `δ_margin = 10 m`, `+25 m` fault -> `9,025 < 10,000`), and proves $\delta_{\text{crit}} = \delta_{\text{margin}}$ sharply for all $d_{\min} > 0, \delta_{\text{margin}} \ge 0, \varepsilon > 0$. |

![Figure 4: Formal Safety, Scaling, and Thermal Phase Boundaries for Orbital Compute Swarms](figures/fig4_formal_orbital_phase_boundaries.png)
*Figure 4 (`figures/fig4_formal_orbital_phase_boundaries.png`): Formal orbital phase boundaries (`388,244` verified rational checks, `0` mismatches, not flight-qualified hardware): Wall #2 sharp threshold (A), two-sided `2×` SEU window `q ∈ (0.0032, 0.65)` vs `1×` TMR line (B), `O(N)` vs `O(N^2)` scaling (C), and reopen crossover ceiling (D).*

---

## 6. Zero-IP Global Space Traffic Management & Hash-Only `{CRH}` Receipts

### 6.1 Zero-IP Corridor Coordination & Physical-Oracle Narrowing in Open LEO

Mega-constellation operators and sovereign agencies face the inspection-espionage dilemma (Fearon 1995; Spaniel 2019): sharing high-rate trajectories, thruster gains, or AI model weights leaks proprietary maneuvering capability (`c_ip > Delta_peace`). Disjoint space-time corridor leases backed by `128–200 B` zero-IP proofs let each operator commit only to an outer tube $\mathcal{B}_i(t)$ and terminal safe-hold slot, proving non-intersection at $c_{\text{ip}} = 0$.

Unlike concealed indoor sites, **open LEO narrows Wall #2 sensor spoofing**: active spacecraft move in shared sky continuously monitored by independent ground radars (e.g., Space Surveillance Network, commercial phased arrays) and optical telescopes. Non-cooperative tracking cross-checks physical hulls against committed tubes $\mathcal{B}_i(t)$, bounding undetectable position spoofing to the tracking covariance floor (e.g., ESA Kelvins `t_sigma_r <= 20 m`, aligning with `δ_crit = 20.0 m`).

**Mandatory Hard Disclaimers (Non-Cooperative Debris & Kinetic ASATs):** Zero-IP Space Traffic Management governs **strictly cooperative, actively maneuvering spacecraft**. Two classes remain permanently outside cryptographic reach:
1. **Non-cooperative dead space debris and defunct payloads:** Dead objects hold no keys, request no leases, and cannot maneuver; cooperative operators treat tracked debris covariance ellipsoids solely as external keep-out regions.
2. **Deliberate kinetic anti-satellite (`ASAT`) weapons and intentional interference (Wall #3 kinetic bypass):** Cryptography detects broken commitments or rejects invalid leases; it cannot deflect a hostile interceptor or prevent deliberate kinetic impact.

### 6.2 Hash-Only Post-Quantum `{CRH}` Receipts (`STARKs / FRI` + `NIST FIPS 205 SLH-DSA`)

Because orbital infrastructure operates over `7–15` year lifespans, cryptographic agility against future classical or quantum attacks is essential. Section 5 (`T_SM2`) shows that orbital receipt tamper-evidence, SEU rejection, and stale-epoch replay immunity depend **strictly on collision-resistant hashing (`{CRH}`)**—with zero RSA, elliptic-curve, bilinear-pairing, or structured-lattice assumptions. Production cross-operator orbital deployments should instantiate zero-IP boundary receipts on **hash-based transparent proofs (STARKs / FRI)** paired with **NIST FIPS 205 stateless hash-based signatures (SLH-DSA)** rather than pairings (`BN254 / BLS12-381`), in alignment with December 2, 2026 CISA/NSA/ONCD PQC migration guidance.

---

## 7. Conclusion & Flight-Qualification Boundary

Across four simulation and formal stages grounded in public orbital catalogs and terrestrial benchmarks, disjoint corridor leases, cleaved hot-core rollback, and `200 B` `{CRH}` receipt rollups separate communications, hallucination, and single-event resiliency from hardware limits: `0/360` simulated 3D HCW collisions (`8,403×–21,504×` traffic cut; `4,502×` NACK-charged), `2.70×–5.75×` single-stream radiator efficiency (`8.14×–9.01×` vs `3×` TMR, while batch-adaptive yields `1.77×–1.93×`), `100.00%` 6-hop 6-shell optical ISL completion (`65,004.3×` compression, bounded by `0.86%/hop` SLA breach and `4.65%–4.87%` cold-archive parity), and `388,244` exact rational checks (`0` mismatches). Equally clear are the failure boundaries: hardware SECDED ECC plus `SHA-256` scrubbing stay mandatory for static weights, physical sensor/thruster errors break safety sharply at $\delta_{\text{crit}} = \delta_{\text{margin}}$, and non-cooperative debris plus kinetic ASATs remain outside cryptography.

**All simulation metrics in Stages 1–3 remain strictly `ORBITAL_SIMULATION_NOT_FLIGHT_QUALIFIED_HARDWARE` and require full 6-DOF attitude/guidance validation, proton-beam single-event testing, and flight flat-sat qualification before orbital deployment.**

---

## Reproduce

All `23` Lean `4.36.0` propositions compile and pass `leanchecker` in ~`2` seconds on CPU without external dependencies:

```bash
# 1. Verify cryptographic manifest
sha256sum -c SHA256SUMS.txt

# 2. Build, leancheck, and axiom-audit all 49 declarations in OrbitalVerifiedLedger
(cd lean4/orbital_verified_ledger \
  && lake clean && lake build \
  && lake env leanchecker OrbitalVerifiedLedger \
  && lake env lean CheckAxioms.lean)

# 3. Optional (when sibling simulation JSON directories are present): check digit parity
python3 -B verify_paper_numbers.py --results-root ..
```

---

## Citations, Data Provenance, and Licenses

- **CelesTrak GP Catalogs (`2026-12-02` / `2026-12-03`):** T. S. Kelso, *CelesTrak GP Data* (`https://celestrak.org/NORAD/elements/`): `celestrak_starlink_gp.json` (`11,178` objects), `celestrak_stations_gp.json` (`ISS ZARYA`, `NORAD 25544`), `celestrak_iridium_next_gp.json` (`80` objects), `celestrak_oneweb_gp.json` (`651` objects).
- **NASA Astrobee (`Apache-2.0`):** NASA Ames Research Center, `nasa/astrobee` (`https://github.com/nasa/astrobee`, commit `bf43a42d5f89bf0679e51ab25e7a9b7800313e9c`): `worlds/iss.config`, `choreographer.config`, `geometry.config`, `gnc.config`.
- **ESA Kelvins Collision Avoidance Benchmark:** Uriot, T., Izzo, D., Simões, L. F., Abay, R., Chamieh, N., Martinez, M. C., et al. (2022). "Spacecraft Collision Avoidance Challenge: Design and Results of a Machine Learning Competition." *Astrodynamics*, 6(2), 121–140.
- **Space Radiation & SDC Literature:** NASA `AE9/AP9/IRENE`; NASA `NEPP` / IEEE *TNS*; HPE *Spaceborne Computer-2* (`400 km` ISS); Hochschild et al. (2021), *HotOS*; Dixit et al. (2021), `arXiv:2102.11245`.
- **Orbital Bus & Thermal Public Filing:** SpaceX FCC Application `SAT-LOA-20260108-000161` (`Nov 25, 2026`) `AI1` (`500–1,002 km`, `75 m × 30 m`, `175 kW` avg / `250 kW` peak, `160 m²` radiator); CODATA 2019 Stefan-Boltzmann constant.
- **Formal-IR & Post-Quantum References:** Fearon (1995), *International Organization* 49(3); Spaniel (2019), *Bargaining over the Bomb*; NIST FIPS 205 (2024), *SLH-DSA*; CISA/NSA/ONCD (December 2, 2026), *Post-Quantum Cryptography Migration Guidance*.
- **Licenses:** Lean `4.36.0` and `leanchecker` under **Apache-2.0**; standalone proofs, verification script, figures, and manuscript text under **MIT / Apache-2.0**.
