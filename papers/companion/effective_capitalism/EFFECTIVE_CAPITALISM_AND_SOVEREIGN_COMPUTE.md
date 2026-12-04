# Effective Capitalism: Two-Tranche Municipal Compute Finance, Scored-Window Silicon Economics & Sovereign Data-Center Vehicles

> **Status: Pre-Release — Open Request for Independent Validation and Due Diligence**  
> **Author:** Atlas 3D  
> **License:** CC0 1.0 Universal (text & documentation); Apache-2.0 (companion Lean 4 proofs & code).

---

## Executive Summary

Debt-financed AI neoclouds face a structural CapEx scissors: fixed `10%–14%` special-purpose-vehicle (SPV) debt service and `$120–$180/kW/mo` colocation obligations collide with `-40%` to `-85%/yr` commodity API token-price deflation. This specification evaluates a two-tranche municipal compute finance architecture—self-liquidating non-recourse compute bonds paired with Census-calibrated Civic Equity—using scored-window hardware telemetry, `2022` US Census local finance aggregates, September `2026` EIA electricity tariffs, and a `3,127`-county US panel. Owned local silicon lowers break-even token cost by `6.22×–17.06×` against matched baseline runtimes and pooled municipal capital bonds pass `< 1%` debt-service screens across all `50/50` state-average bases, whereas spot-API-only sovereign vehicles fail in `0 / 3,127` counties and unpooled small counties breach affordability thresholds.

Key findings:

1. **Tranche 1 — Self-Liquidating, Non-Recourse Municipal Compute Bonds:**
   - Outside capital finances pooled physical community compute at market municipal yields (`6.0%–6.5%`), cutting 5-year interest `2.25×` relative to `14%` SPV debt (`$116,824` vs `$262,440` on `$575K` `8× B300`).
   - Bonds are secured strictly by dedicated project cash flows or capped civic-anchor budgets via auto-extending non-recourse waterfalls (`$0` municipal operating-service seizure) and carry zero ballot weight (`capitalVotingPower = 0`). Once principal retires to `$0`, the community owns the hardware debt-free with zero ongoing bond extraction.
2. **Tranche 2 — Census-Calibrated `10%–15%` (`12%` Target) Civic Equity:**
   - Tested against `2022` US Census of Governments local finance aggregates (`$2.345T` revenue / `$2.273T` expenditure: `83.0%` current operations, `3.5%` debt interest, `12.5%` capital outlay), naive `40/60` tax splits starve essential municipal services in `15/51` states.
   - Capping Civic-Equity allocation at `10%–15%` (`12%` target, paid strictly after essential operating floors) preserves `>= 83%–85%` for essential services while minting non-voting, non-confiscatable Civic-Equity Shares paired with equal active-resident dividends and a budget-solvent P2P DEX settlement reserve (`p = R / S`, retired/burned on buyback).
3. **Measured Silicon Efficiency Gap (Scored-Window Power Consistency):**
   - All `11` telemetry streams are filtered strictly to both the active target GPU and the exact scored benchmark window `[start_time..end_time]` (zero warmup/cooldown dilution, zero idle co-logged GPU contamination).
   - **`1× RTX PRO 6000 Blackwell 96 GiB` (`AgentX 900s`, `c=4`):** `atlas-ingine` (`Inkling-2-Mini NVFP4`, `166.10 tok/s`, `362.66 W` scored mean, `0.4580 tok/s/W`, `submission_valid=true`) cuts owned-workstation `50%`-utilization break-even **`17.06×`** vs matched `llama.cpp` (`9.74 tok/s`, `363.54 W` scored) and achieves `17.09×` higher `tok/s/W`. At Dec `2026` NVIDIA direct list (`$16,000`), break-even is **`$2.24/1M`** vs `$38.29/1M` (pre-shock `$11,500`: `$1.68/1M` vs `$28.62/1M`; retail street high `$19,999`: `$2.75/1M`; turnkey workstation `$25,000`: `$3.38/1M`).
   - **Cross-family `Qwen3.8-27B` & `RTX 4090` baselines:** At `$16,000` on `PRO 6000`, `Qwen3.8-27B` sits at `$30.54/1M` (`SGLang 0.5.9`), `$20.01/1M` (`vLLM 0.34.0`), and `$5.41/1M` (`SGLang 0.5.23`; pre-shock `$11,500`: `$22.92` / `$15.07` / `$4.06`). Owned `RTX 4090` (`87.11 tok/s`, `231.24 W` scored) breaks even at **`$1.29/1M`** at Dec `2026` NIB retail (`$4,000`; used `$3,500`: `$1.17/1M`; turnkey host `$5,500`: `$1.65/1M`).
   - **Live rented `1× NVIDIA B300 SXM6 AC (sm_103a)` (`$10.9847/hr` paid cloud rate, `275,040 MiB` HBM3e):** Official `900s` AgentX (`c=4`, `rc=0`, `144/144` OK) records `400.18 tok/s/user`, `140.23 tok/s` aggregate, and `416.12 W` scored (`67.66%` util, `~32.3%` idle, `$21.76/1M`), showing arrival-rate-limited `c=4` leaves a third of a `288 GB` datacenter GPU idle.
   - **Same-silicon `1× B300` matched `c=4` `8K–32K` multi-turn head-to-head (`16/16` exact `OSL=512`, zero idle gaps):** `atlas-ingine` delivers **`347.274 tok/s`** (`521.86 W` scored, `31.03 GiB` VRAM, `$8.79/1M`) vs zero-handicap `llama.cpp` (`-ctk f16 -ub 1024`) at **`55.839 tok/s`** (`393.04 W` scored, `190.90 GiB` VRAM, `$54.64/1M`) — **`6.219×` output speedup**, **`1.328×` active power**, **`4.684×` `tok/s/W`**, and **`6.15×` lower VRAM**.
4. **Verified Failure Boundaries (`8/8` Verified Failing) & Mandatory Multi-County Pooling:**
   - Spot-API-only sovereign vehicles fail everywhere (`0 / 3,127` counties viable at Year 5).
   - Standardized pooled tiers (`22.5K` towns and `250K` regional co-ops) pass `< 1%` bond debt-service and `< 2%` all-in screens across all `50/50` state-average bases (`49` states + DC, excl. CT). Unpooled single counties breach `> 1%` debt service in `11.96%–78.38%` of counties (`374–2,451`), and intra-state income scaling breaches `> 2%` all-in in `4–111` counties on heavier and `4090` tiers (`0` on `8× B200` and `$5.6M` `GB300`).
5. **Two-Way Non-Dictate Symmetry:**
   - Capital cannot coerce community ballots, water/cooling standards, or zoning, and communities cannot expropriate contracted investor yield or block capital from building in welcoming jurisdictions. Companion formal models of these accounting and symmetry invariants are checked in Lean 4 (Section 6).

---

## 1. Two-Tranche Architecture & Formal Accounting Invariants

### Tranche 1: Non-Recourse Auto-Extending Compute Bonds (`EffectiveCapitalism.lean`)
- **Waterfall Conservation (`compute_waterfall_exact_conservation`):** Gross compute revenue allocates strictly in priority order: (1) metered power, O&M, and hardware refresh escrow (`100%` funded before debt service), (2) senior bond debt service (`6.0%–6.5%`), and (3) residual community dividend surplus.
- **Essential-Services Immunity (`non_recourse_essential_services_immunity`, `nonrecourse_essential_services_invariance`):** Under token-price deflation or revenue shortfall, bondholders hold a non-recourse lien solely on project cash flows (with maturity auto-extension) and **`$0`** recourse against municipal essential-service tax budgets. In paired `-70%/yr` stress runs (`n = 5,000`), rigid fixed-coupon municipal debt triggered `24.96%` service raids (`$43,741` avg raided) versus **`0.00%` (`$0` seized)** under non-recourse auto-extension (`83.08%` full retirement, `+6.14%` median IRR).
- **Self-Liquidation & Zero Ballot Capture (`bond_self_liquidation_zero_permanent_extraction`, `bond_principal_monotone_retirement`, `two_tranche_zero_capital_ballot_capture`, `debt_free_ownership_at_maturity`):** Principal retires monotonically to `$0`, leaving `100%` debt-free community ownership and strictly `0` capital voting power (`1` resident = `1` ballot; non-resident bondholders = `0` ballots).

### Tranche 2: Census-Calibrated `10%–15%` Civic Equity & Budget-Solvent P2P DEX
- **Operating Floor Lock (`calibrated_tax_split_conservation_and_ops_floor`, `tax_backed_compute_bond_preserves_83pct_essential_ops`, `county_tax_floor_conservation`):** Per `$100.00` of Tier-1 local tax revenue, `$87.06+` (`>= 83%–85%` hard floor) funds essential operations, `~$0.94` (median standardized screen) services the maturing compute bond + refresh reserve, and up to `$12.00` (`10%–15%` safe band) enters the Municipal Capital & Infrastructure Trust to mint non-voting Civic-Equity Shares at `$1.00` par strictly from settled cash.
- **Equal Resident Dividend vs. Vested Share Retention:** Active residency dividends (`P / n`) and free Universal Basic Compute (`30%` capacity) follow active territorial residency, while already-vested Civic-Equity Shares are non-confiscatable upon exit (`disassociation_preserves_vested_equity`).
- **Budget-Solvent Rural DEX Reserve (`macro_ubi_pool_exact_conservation_and_non_overdraft`, `dex_floor_backstop_solvency_and_zero_muni_drain`):**
  - The top-tier macro stabilization pool splits `75%` universal flat UBI, `20%` rules-based distress stabilization, and `5%` rural DEX liquidity reserve with an upfront `8`-quarter countercyclical buffer.
  - Rural redemptions settle strictly from already-settled liquid cash $R$ at $p = R / S$ (`k * p <= R` for all `0 <= k <= S`, `$0` municipal drain), with redeemed shares permanently burned (`S' = S - k`, `R' = R - kp`, preserving $R'/S' = R/S$). *Epistemic limit:* $p = R/S$ guarantees **reserve budget solvency**, not a fixed minimum economic price during severe fiscal contractions.
- **Arbitrage-Free R&D Tax Incentives (`rd_super_deduction_non_arbitrageable`, `calibrated_21pct_1067_rd_super_deduction_safe`):** Replaces `>100%` direct-credit arbitrage with either a `106.7%` R&D super-deduction (`22.41%` tax shield at `21%` statutory rate) or a `6.7%` incremental credit (`27.7%` combined shield, strictly `< 100%`), noting accurately that statutory US IRC §41 ASC (`14%`) applies only to QREs exceeding `50%` of the prior 3-year average.

---

## 2. Measured Silicon & Scored-Window Power Unit Economics

Owned-node total cost of ownership (TCO) combines sealed telemetry—`tok/s` and mean GPU watts filtered strictly to both the active target GPU and the exact scored benchmark window `[start_time..end_time]` across all `11` CSV streams—with fixed workstation assumptions (`PUE = 1.25`, `8%/yr` O&M, `+150 W` host chassis share, EIA Sept `2026` median municipal tariff `$0.1068/kWh`).

Headline owned-card rows below use **Dec 2026 live supply-shock pricing** (`$16,000` NVIDIA direct list for `RTX PRO 6000 Blackwell`, `$4,000` NIB street for `RTX 4090`). The sensitivity table immediately following covers the full range from the pre-shock `$11,500` / `$3,500` cost-bundle baseline through `$19,999` street high and `$25,000` / `$5,500` turnkey hosts.

| Platform & Engine | Epistemic Class | Model | Valid? | Output `tok/s` | Scored Mean W (Full W) | Annual Full Cost | Break-Even `$/1M` Out (`30% / 50% / 70%`) | Output `tok/s/W` (Scored) |
|---|---|---|---|---:|---|---:|---|---:|
| `1× RTX 4090` (`$4,000`, `4 yr`) — **`atlas-ingine`** (Local 3600s) | `MEASURED_SILICON` | `Inkling-2-Mini` | Yes | `87.11` | `231.24 W` (`224.45`) | `$1,765.84` | `$2.14 / $1.29 / $0.92` | `0.3767` |
| `1× PRO 6000` (`$16,000`, `4 yr`) — **`atlas-ingine`** (900s) | `MEASURED_SILICON` | `Inkling-2-Mini` | Yes | **`166.10`** | **`362.66 W`** (`336.80`) | `$5,879.54` | **`$3.74 / $2.24 / $1.60`** | **`0.4580`** |
| `1× PRO 6000` (`$16,000`, `4 yr`) — **`atlas-ingine`** (3600s) | `MEASURED_SILICON` | `Inkling-2-Mini` | Yes | `157.10` | `400.00 W` (`404.33`) | `$5,923.20` | `$3.99 / $2.39 / $1.71` | `0.3927` |
| `1× PRO 6000` (`$16,000`, `4 yr`) — **`llama.cpp`** (900s) | `MEASURED_SILICON` | `Inkling-2-Mini` | No | `9.74` | `363.54 W` (`372.42`) | `$5,880.56` | `$63.82 / $38.29 / $27.35` | `0.0268` |
| `1× PRO 6000` (`$16,000`, `4 yr`) — **`SGLang 0.5.9`** (900s)* | `MEASURED_SILICON` | `Qwen3.8-27B` | No | `12.35` | `421.72 W` (`434.85`) | `$5,948.60` | `$50.90 / $30.54 / $21.81` | `0.0293` |
| `1× PRO 6000` (`$16,000`, `4 yr`) — **`vLLM 0.34.0`** (900s)* | `MEASURED_SILICON` | `Qwen3.8-27B` | Yes | `19.04` | `473.78 W` (`475.03`) | `$6,009.49` | `$33.36 / $20.01 / $14.30` | `0.0402` |
| `1× PRO 6000` (`$16,000`, `4 yr`) — **`SGLang 0.5.23`** (900s)* | `MEASURED_SILICON` | `Qwen3.8-27B` | Yes | `69.83` | `431.40 W` (`448.34`) | `$5,959.92` | `$9.02 / $5.41 / $3.87` | `0.1619` |
| `1× PRO 6000` (`$16,000`, `4 yr`) — **`atlas-ingine`** (PR #127)* | `MEASURED_SILICON` | `Qwen3.8-27B` | Yes | `23.41` | `390.31 W` (`—`) | `$5,911.87` | `$26.69 / $16.02 / $11.44` | `0.0600` |
| `1× Tesla V100` (`$1,800`, `3 yr`) — **`atlas-ingine`**† | `HYBRID` | `Inkling-2-Mini` | Yes | `43.23`† | `220.00 W`† | `$1,176.70` | `$2.88 / $1.73 / $1.23` | `0.1965` |

**Dec 2026 Supply-Shock & Turnkey CapEx Sensitivity (`atlas-ingine`, `Inkling-2-Mini`, exact same `4`-yr formula):**

| Card & CapEx Tier | CapEx | Annual Full Cost | Hourly Cost | Break-Even `30% / 50% / 70%` (`/1M` out) | vs. Rented `B300` (`$10.98/hr`) |
|---|---:|---:|---:|---|---:|
| `1× PRO 6000` — Pre-shock archive baseline | `$11,500` | `$4,394.54` | `$0.50` | `$2.80 / $1.68 / $1.20` | `21.9×` cheaper |
| **`1× PRO 6000` — Dec 2026 NVIDIA direct list (headline)** | **`$16,000`** | **`$5,879.54`** | **`$0.67`** | **`$3.74 / $2.24 / $1.60`** | **`16.4×` cheaper** |
| `1× PRO 6000` — Dec 2026 third-party retail street high | `$19,999` | `$7,199.21` | `$0.82` | `$4.58 / $2.75 / $1.96` | `13.4×` cheaper |
| `1× PRO 6000` — Full turnkey 1-GPU EPYC workstation | `$25,000` | `$8,849.54` | `$1.01` | `$5.63 / $3.38 / $2.41` | `10.9×` cheaper |
| `1× RTX 4090` — Used street baseline | `$3,500` | `$1,600.84` | `$0.18` | `$1.94 / $1.17 / $0.83` | `60.1×` cheaper |
| **`1× RTX 4090` — Dec 2026 NIB retail street (headline)** | **`$4,000`** | **`$1,765.84`** | **`$0.20`** | **`$2.14 / $1.29 / $0.92`** | **`54.5×` cheaper** |
| `1× RTX 4090` — Full turnkey 4090 host | `$5,500` | `$2,260.84` | `$0.26` | `$2.74 / $1.65 / $1.18` | `42.6×` cheaper |

*\*Cross-family baselines (`Qwen3.8-27B` dense vs `Inkling-2-Mini` sparse MoE). The `PR #127` row (commit `403c5db`, merged as `419f888`, `64` valid AgentX requests, `390.31 W` scored mean; full-window watts not separately logged) supersedes the earlier `PR #124` measurement (`13.72` tok/s, `329.30 W`, `$27.00/1M` at 50%), beating `vLLM 0.34.0` (`$20.01/1M`) while still trailing `SGLang 0.5.23` (`$5.41/1M`). †Zero-egress V100 run measures `86.47 tok/s` decode and `13,256 MiB` VRAM with `0` logged power fields (`0.50×` prefill duty and `220 W` GPU draw are explicit hybrid estimates).*

**Live `1× NVIDIA B300 SXM6 AC (sm_103a)` Cloud Calibration (`CALIBRATED_1XB300_MEASURED`, `$10.9847/hr` paid rate, `275,040 MiB` HBM3e):**
- Official `900s` AgentX (`atlas-ingine@cf3313b3`, `c=4`, `max_ctx=589,824`, `rc=0`, `144/144` OK): `140.23 tok/s` agg (`400.18 tok/s/user` avg, `p99=644.5`, `TTFT p50=268.5 ms`), `416.12 W` scored mean (`67.66%` util, `~32.3%` idle), `93.57 GiB` peak VRAM → **`$21.76/1M`** at 100%-duty cloud rental.
- Same-silicon matched `c=4` `8K–32K` multi-turn H2H (`16/16` exact `OSL=512`, zero idle gaps): `atlas-ingine` **`347.274 tok/s`** (`521.86 W` scored, `31.03 GiB` VRAM, **`$8.79/1M`**) vs zero-handicap `llama.cpp` (`-ctk f16 -ub 1024`) **`55.839 tok/s`** (`393.04 W` scored, `190.90 GiB` VRAM, **`$54.64/1M`**) = **`6.219×` output speedup, `1.328×` active power, `4.684×` `tok/s/W`, `6.15×` lower VRAM**.

---

## 3. Stranded Neocloud Scissors vs. Three-Scope US County Sovereign Vehicles

### 3.1 Neocloud SPV Grid (`8× B300`, `324` Cells: `3` Util × `4` Rates × `3` Colo × `3` Depr × `3` Defl)

| Arm, Regime & Epistemic Class | Yr-0 Price | Median BE (`$/1M`) | Median `Y1 / Cum` DSCR | `Cum >= 1.0` | `Cum >= 1.5` | `All Yrs >= 1.0` | `Cum >= 1.5` by Defl (`-40 / -65 / -85%`) |
|---|---:|---:|---|---:|---:|---:|---|
| **Arm 1 (`1×`, high-batch, `PARAMETRIC`)** | `$5.00` | `$8.173` | `0.19 / -0.25` | `0.0%` | `0.0%` | `0.0%` | `0.0% / 0.0% / 0.0%` |
| **Live Calibrated `c=4` Mode II (`6.22×`, `1.328×` W, `HYBRID`)** | `$5.00` | **`$6.525`** | `0.38 / -0.19` | **`0.0%`** | **`0.0%`** | **`0.0%`** | `0.0% / 0.0% / 0.0%` |
| **Arm 2 Mode I Organic (`17.05×`, $\varepsilon=0.5$, `PARAMETRIC`)** | `$5.00` | `$0.478` | `0.18 / -0.23` | **`0.0%`** | **`0.0%`** | **`0.0%`** | `0.0% / 0.0% / 0.0%` |
| Arm 2 Mode I Organic (`17.05×`, $\varepsilon=2.0$, `PARAMETRIC`) | `$5.00` | `$0.478` | `1.04 / 1.19` | `56.2%` | `39.2%` | `9.0%` | `84.3% / 33.3% / 0.0%` |
| Arm 2 Mode II Re-Util (`5.0×`, $\varepsilon=1.5$, `PARAMETRIC`) | `$5.00` | `$1.631` | `3.52 / 0.93` | `45.1%` | `33.3%` | `0.0%` | `100.0% / 0.0% / 0.0%` |
| Arm 2 Mode II Re-Util (`13.45×`, $\varepsilon=1.5$, `PARAMETRIC`) | `$5.00` | `$0.606` | `10.36 / 3.42` | `100.0%` | **`88.0%`** | `25.9%` | `100.0% / 100.0% / 63.9%` |
| Arm 2 Mode II Re-Util (`17.05×`, $\varepsilon=1.5$, full price, `PARAMETRIC`) | `$5.00` | `$0.478` | `13.27 / 4.50` | `100.0%` | **`100.0%`** | `33.3%` | `100.0% / 100.0% / 100.0%` |
| **Arm 2 Mode II Re-Util (`17.05×`, `50%` Day-1 price cut, `PARAMETRIC`)** | **`$2.50`** | `$0.478` | `6.38 / 1.96` | `68.5%` | **`64.2%`** | `13.0%` | `100.0% / 92.6% / 0.0%` |

*Table 3.1 reports `324`-cell grid medians (`$8.173/1M` brute-force high-batch; `$6.525/1M` calibrated `c=4`; exact `All Yrs >= 1.0` for Mode I `ε=2.0` is `29/324 = 8.95%`, rounded to `9.0%`). The companion reference-SPV summary in [`../effective_governance/FRACTAL_GOVERNANCE_AND_SOVEREIGN_COMPUTE.md`](../effective_governance/FRACTAL_GOVERNANCE_AND_SOVEREIGN_COMPUTE.md) quotes the single mid-grid reference SPV point (`50%` util, `12%` SPV, `$150/kW/mo`, `5 yr`: `$8.31/1M` high-batch; `$40.91 → $6.63/1M` calibrated `c=4`).*

### 3.2 Three-Scope Sovereign Vehicle Panel (`50` State Tax Bases / `3,127` US Counties, Excl. CT)

Data granularity: county population (`pop_t`, Census PEP 2023) and median household income (`med_inc_2023`, Census SAIPE 2023) are observed per county (`n = 3,127`, `326.3M` residents); local tax revenue, local government admin expenditure (Census 2022 `22slsstab1.xlsx`), and blended commercial/industrial electricity tariffs (EIA Table 5.6.A, Sept 2026) are observed at state level (`49` states + DC) and mapped onto counties.

| Sovereign Vehicle (Epistemic Class) | Pooled Tier Pop | CapEx / Res | `50`-State Pooled DS `%` Tax (`med / max`) | `50`-State Screen `<1%` DS / `<2%` All-In (Max All-In) | Unpooled Actual `pop_t` `>1%` DS (`count`) | Income-Scaled Pooled Max DS / All-In (`>1% / >2%`) | Civic Anchor Share (`Y1 / Y5`) | Anchored Viable (`3,127` panel) | Spot-API-Only `Y5 >= 1` |
|---|---:|---:|---|---|---|---|---|---:|---:|
| **`1× 8×B200` (`$465K`)** (`PARAMETRIC`) | `22.5K` | `$20.67` | `0.228% / 0.463%` | `50/50` / `50/50` (`1.049%`) | `374` (`11.96%`) | `0.775%` / `1.754%` (`0 / 0`) | `94.7% / 99.9%` | **`3,092 (98.88%)`** | `0 / 3,127` |
| **`1× 8×B300` (`$575K`)** (`HYBRID 1×B300`) | `22.5K` | `$25.56` | `0.282% / 0.573%` | `50/50` / `50/50` (`1.306%`) | `474` (`15.16%`) | `0.958%` / **`2.184%`** (`0 / 4`) | `94.4% / 99.9%` | **`2,566 (82.06%)`** | `0 / 3,127` |
| **`150× RTX 4090` (`$675K`)** (`MEASURED`) | `22.5K` | `$30.00` | `0.331% / 0.672%` | `50/50` / `50/50` (`1.781%`) | `572` (`18.29%`) | **`1.124%` / `2.977%`** (`7 / 111`) | `75.1% / 99.5%` | `790 (25.26%)`* | `0 / 3,127` |
| **`GB300 NVL72` (`$5.6M`)** (`HYBRID 1×B300`) | `250K` | `$22.40` | `0.247% / 0.502%` | `50/50` / `50/50` (`1.133%`) | `2,274` (`72.72%`) | `0.839%` / `1.895%` (`0 / 0`) | `95.6% / 99.9%` | **`2,976 (95.17%)`** | `0 / 3,127` |
| **`GB300` Turnkey (`$8.0M`)** (`HYBRID 1×B300`) | `250K` | `$32.00` | `0.353% / 0.717%` | `50/50` / `50/50` (`1.601%`) | `2,451` (`78.38%`) | **`1.199%` / `2.677%`** (`13 / 49`) | `95.6% / 99.9%` | **`1,084 (34.67%)`** | `0 / 3,127` |

*\*`150× RTX 4090` (`57.2 kW` incl. host) draws `$48,490/yr` median power vs `$17,451/yr` for `8× B300` and accrues a `4-yr` refresh reserve (`$168.8K/yr`) vs `5-yr` (`$115K/yr`). Closed-loop adiabatic dry cooling (`PUE 1.20`) vs open-loop river cooling (`PUE 1.10`) on a `250K` `GB300 NVL72` adds an energy-only delta of `$11,889/yr` (`$0.0476/res/yr`), excluding dry-cooler/CDU/facility CapEx that shifts project capital toward the `$8.0M` turnkey stress case (`34.67%` viability).*

---

## 4. Eight Verified Adversarial Failure Regimes (`F1–F8`)

| ID | Target Regime | Measured Failure Outcome | Structural Cause |
|---|---|---|---|
| **F1** | Arm 2 `8× B300`, inelastic $\varepsilon = 0.5$, even at `17.05×` | `Cum DSCR = -0.209` (`0%` of `324` cells) | Efficiency cannot manufacture inelastic demand against fixed SPV debt. |
| **F2** | Arm 2 `8× B300`, `-85%/yr` deflation at `5×` floor | Saturates at `t = 0.95 yr`, `Cum DSCR = -0.163` | Post-saturation revenue collapses at `-85%/yr`. |
| **F3** | Arm 2 `GB300` `$8.0M` turnkey + `3-yr` obsolescence at `5×` | `Cum DSCR = 0.065` (underwater Year 1) | `$3.45M/yr` debt service overwhelms `5×` efficiency gain. |
| **F4** | Arm 3 Sovereign vehicles on spot external API alone | **`0 / 3,127` counties viable** (`Y5 = -1.287`) | Local civic/SMB revenue anchoring (`94%–99.9%`) is mandatory. |
| **F5** | Single `22.5K` town buying `$5.6M` `GB300 NVL72` alone | `DS = 2.853%` median local tax (`> 2.8×` ceiling) | Regional `250K` pooling is mandatory for liquid-cooled racks. |
| **F6** | Standalone pooled `8× B300` in low-tax/low-admin counties | **`561 / 3,127` (`17.94%`) non-viable** (min `Y5 = 0.373`) | Weakest tail requires wider pooling or mutual walkaway. |
| **F7** | High-tariff grids (HI `$0.4298`, CA `$0.2728/kWh`) | Hawaii `8× B300` power = `$54,704/yr` (`4.02×` US median) | Congested/island grids require behind-the-meter renewables or hydro. |
| **F8** | Unpooled actual `pop_t` or income-scaled county tax | Unpooled `>1%` DS: `374–2,451`; income-scaled `>2%` all-in: `4–111` | State-average screens are not universal county feasibility proofs. |

---

## 5. Real-World Grid Grounding: Flexible Community Compute & Texas ERCOT Demand Response

A recurring objection to community-owned AI compute is grid strain during seasonal utility peaks. Empirical power-systems research and Texas **ERCOT** operational milestones show that **dispatchable load flexibility** changes the capacity math materially—provided hardware classes and state-persistence boundaries are distinguished strictly:

1. **Historical Bitcoin ASIC Large Flexible Loads (`>= 75 MW`) vs. AI GPU Inference:** Historically, ERCOT's Large Flexible Load (LFL) demand-response fleet was dominated by cryptocurrency mining facilities running stateless **SHA-256 ASICs** (e.g., Riot Platforms, Lancium) that shed `>= 75 MW` almost instantaneously because hashing holds no long-horizon session state. **Those historical ASIC records must not be conflated with consumer or datacenter AI GPUs**, where abrupt power cuts drop active jobs unless inference state is cleanly checkpointed.
2. **August 24, 2026 Live ERCOT 4CP GPU Inference Curtailment Milestone:** On August 24, 2026, **Luxor Energy** (via its ERCOT Qualified Scheduling Entity, QSE) and **Bentaus** (via its **Ziani™** power-asset orchestration platform) completed the first live closed-loop response of an AI inference GPU to an **ERCOT Four Coincident Peak (4CP)** curtailment signal, dropping GPU power draw to **`~25%` in under `500 ms`** without dropping active inference workloads via checkpoint/pause/resume ([PR Newswire primary release](https://www.prnewswire.com/news-releases/luxor-energy-and-bentaus-complete-first-ai-gpu-response-to-ercot-4cp-signals-302857859.html); [Yahoo Finance mirror](https://finance.yahoo.com/energy/articles/luxor-energy-bentaus-complete-first-150000701.html)).
3. **Curtailment-Enabled Grid Headroom & Statutory Framework:**
   - **Duke University Nicholas Institute (Feb 2025):** Tyler H. Norris, Tim Profeta, Dalia Patiño-Echeverri, and Adam Cowie-Haskell (*Rethinking Load Growth: Assessing the Potential for Integration of Large Flexible Loads in US Power Systems*, NI R 25-01, [`nicholasinstitute.duke.edu/publications/rethinking-load-growth`](https://nicholasinstitute.duke.edu/publications/rethinking-load-growth)) show that curtailing **`0.25%–1.0%` of annual operating hours (`22–88 hrs/yr`)** unlocks **`76–126 GW`** of new flexible-load headroom across the `22` largest U.S. balancing authorities (roughly up to `~15 GW` in ERCOT) without premature bulk generation and transmission overbuild.
   - **Princeton University ORFEUS / Vatic ERCOT Simulations:** Research by Princeton's **ORFEUS** group (Operational Risk Financialization of Electricity Under Stochasticity, René Carmona & Ronnie Sircar, [`orfeus.princeton.edu`](https://orfeus.princeton.edu/)) using the open-source **Vatic** unit-commitment/dispatch simulator ([`github.com/PrincetonUniversity/Vatic`](https://github.com/PrincetonUniversity/Vatic)) demonstrates that adding tens of gigawatts of *inflexible* data-center demand to ERCOT drives sharp wholesale scarcity spikes, whereas targeted peak curtailment (`~0.5%` of hours) sharply dampens scarcity costs while highlighting the boundary where demand response alone must pair with clean capacity or behind-the-meter generation (matching our high-tariff boundary `F7`).
   - **Texas Senate Bill 6 (89th Legislature, signed June 20, 2025):** Enacted [`SB 6`](https://capitol.texas.gov/BillLookup/History.aspx?LegSess=89R&Bill=SB6) (implemented via PUCT `16 TAC §25.194`) codifies mandatory firm load-shed curtailment readiness, interconnection security, and Energy Emergency Alert (EEA) curtailment/backup-dispatch authority for new `>= 75 MW` ERCOT interconnections after December 31, 2025.
4. **Architectural Alignment With Audited Owned-Card Duty Cycles & Thermal-KV Persistence:**
   - **Built-in `50%` duty slack:** Section 2 owned-workstation break-evens (`$1.29/1M` on owned `1× RTX 4090` at `$4,000`, `$2.24/1M` on owned `1× PRO 6000` at `$16,000`; pre-shock `$1.17` / `$1.68`) already assume `50%` annual utilization (`4,380` idle hours/yr)—exceeding the `22–88 hrs/yr` (`0.25%–1.0%`) peak-shaving window by `50×–200×` without degrading break-even unit economics.
   - **Lossless long-context pause via CRC32C NVMe persistence:** In a live `100M`-token (`104,857,600` tok) Tier-3 NVMe Thermal-KV verification on `1×` consumer `RTX 5090` (`Atlas3DSS/atlas-ingine@965944cd`), `899.13 GiB` (`409,205` cold KV pages) spilled to NVMe with `704 / 704` eval-probe CRC32C integrity checks passed (`0` CRC errors, `0` I/O errors, `24/24` accuracy at `100M`). Persisting paged long-context state on NVMe with per-page CRC32C checks provides the primitive needed for single-card nodes to pause during utility curtailment windows without dropping long sessions.

---

## 6. Post-Publication Boundary Addendum: Two-Sided EA/EC Steelman and Backlog Falsification (`2026-12-03`)

Two subsequent empirical studies tested pure Effective Capitalism (EC), pure Effective Altruism / public funding (EA), and hybrid Verified-Ledger controls head-to-head across public registries (`ClinicalTrials.gov` v2, `ForecastBench`, `OSF` Replication Markets, `EvalPlus`, `ggml-org/llama.cpp`, and `vllm-project/vllm`) to establish exact boundaries where market incentives break and where hybrid governance overhead loses.

| Public Archive & Test | Where Market / EC Leads | Verified Boundary Where Pure EC or Naive Pruning Breaks |
|---|---|---|
| **ClinicalTrials.gov v2** (`N = 4,792` status + `N = 12,000` Phase 1–3) | `INDUSTRY` prunes terminated trials on scientific grounds `2.5×–4.0×` more often (`22.82%` in `2k` / `26.38%` in `12k` vs. `5.72%` / `10.61%` `OTHER` and `6.15%` / `8.26%` `NIH`) | `INDUSTRY` posts the **worst `SUSPENDED` zombie-parking rate** (`57.78%` unverified `>= 3 yr`, `40.99%` `>= 5 yr`, `n = 405`) vs. `OTHER` (`46.66%`, `p = 0.001`) and **`NIH` (`13.16%`, `5/38`)**; `73.62%`–`77.18%` of `INDUSTRY` terminations are `OPS_CENSORED`. `NIH` leads Phase-1 exploratory share (`45.63%` vs. `36.92%` `INDUSTRY` / `28.61%` `OTHER`) and terminated `v = 1` results posting (`58.46%` vs. `45.07%` / `33.05%`). |
| **ForecastBench** (`ALL N = 34,872`, matched `n = 57`) & **OSF** (`N = 103`) | Pooled Markets (`n = 1,538`, `Brier = 0.08574`) beat pooled Superforecasters (`0.11840`) and Public Crowds (`0.15449`), and beat academic surveys `70`–`33` on OSF `r2c73` | On exact question-matched `2024-07-21` long-horizon questions (`n = 57`), calibrated Superforecaster medians reverse the order and beat Prediction Markets **`43`–`13`–`1`** (`Brier = 0.08302` vs. `0.12861`, `diff = +0.04559`, `p = 0.01199`). |
| **GitHub Trackers** (`llama.cpp` + `vLLM`, `N = 2,800` issues) | `llama.cpp` clean human closures finish faster (`45.29 h` vs. `332.37 h` median) | Linear backlog-clutter knees were **falsified** (`vLLM` `K_open` up to `2,141`, TTFR Spearman `rho = -0.068`, `p = 0.597`). Indexed triage (`vLLM`, `n = 1,360` closed) achieves **`64.12%`** clean human closure (`2.79%` reopen) vs. **`50.76%`** under aggressive stale-bot culling (`llama.cpp`, `n = 1,377`: `49.24%` bot `OPS_CENSORED`, `4.43%` reopen; `+13.36 pp`, `p = 0.001`). |
| **EvalPlus Frontier** (`pass_plus >= 70%`, `214` evals) | Market competition pushes raw capability (`88.58%` vs. `81.34%` base pass) | Proprietary API models (`n = 21` evals) still exhibit higher weak-verifier leakage (`alpha_weak = 0.45668`) than open-weight models (`n = 27`, `0.26982`, `p = 0.001`); both leak roughly half of failing `MBPP+` tasks (`59.07%` vs. `48.97%`). |

- **Hybrid governance overhead boundary:** Formal analysis (`Lean 4.36.0`, `12` theorems, zero `Classical.choice`) proves hybrid governance strictly reduces net welfare below Pure EC whenever overhead exceeds prevented externality damage (`c_gov > c_gov*`), and performs strictly worst of all three regimes when the gate is captured (`L_cap > 0`).
- **Minimal Viable Overlap:** Only three shared invariants are formally necessary (`v = 1` failure tombstones, `OPS_CENSORED`-separated pruning, and `P_test > 0` external spot-checks with correlation tripwires); domain allocation choices outside those three invariants are strictly better left unconstrained.

---

## 7. Epistemic Boundaries & Limitations

1. **Affordability screen vs. realized municipal demand:** The `50/50` state-average `<1%` DS / `<2%` all-in screen establishes affordability strictly under stated pooling, `6.5%` municipal rate, and civic-anchor budget assumptions. It does **not** prove any individual county has uncommitted tax headroom, municipal bond-issuance capacity, or realized productivity savings exceeding cost (tested in the companion 90-day field pilot protocol in [`../effective_governance/FRACTAL_GOVERNANCE_AND_SOVEREIGN_COMPUTE.md`](../effective_governance/FRACTAL_GOVERNANCE_AND_SOVEREIGN_COMPUTE.md)).
2. **Per-row epistemic classes (`MEASURED` vs `HYBRID` vs `PARAMETRIC`):** `1× RTX 4090`, `1× PRO 6000`, and `1× B300` rows reflect direct scored-window hardware measurements; `8× B300` and `GB300` rows are hybrid multi-GPU scalings from `1× B300`; `8× B200` and high-batch (`225/275 tok/s/GPU`) rows are parametric sensitivity bounds, not measured 8-GPU benchmarks.
3. **Grid-curtailment integration scope:** Section 5 cites external ERCOT studies and milestones (`Duke Nicholas Institute`, `Princeton ORFEUS/Vatic`, `Texas SB 6`, `Luxor + Bentaus`) alongside `atlas-ingine` NVMe CRC32C persistence (`704/704`) and `50%`-duty break-even economics. Two hardware gaps remain untested:
   - ERCOT `>= 75 MW` SB 6 / 4CP transmission frameworks apply to transmission-level large loads rather than standalone sub-kilowatt nodes unless aggregated through a municipal utility, Virtual Power Plant (VPP), or QSE.
   - `atlas-ingine` has not yet been tested end-to-end against a live utility QSE curtailment signal (a target for the 90-day municipal field pilot).
4. **Formal Lean 4 scope:** Companion Lean `4.36.0` proofs in [`EffectiveCapitalism.lean`](../../../formal_lean4/verified_ledger_zk/VerifiedLedgerZK/EffectiveCapitalism.lean) (`14` theorems) and [`SovereignDCEconProof.lean`](../../../formal_lean4/sovereign_dc_econ_proof/SovereignDCEconProof.lean) (`16` theorems; `30` total) check algebraic/policy conservation and exact integer threshold witnesses over abstract `Nat`/`Bool` models; they do not verify off-chain municipal law, real-world political lobbying, or unmodeled capital market liquidity freezes.
