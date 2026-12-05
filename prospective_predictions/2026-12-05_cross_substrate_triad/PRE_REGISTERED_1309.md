# Prospective Cross-Substrate Falsification Protocol (30-Day / 90-Day Blind Predictions)

- **Protocol ID:** `prospective_cross_substrate_falsification_20261205`
- **Prior:** `ASSUME_FALSE` (every prediction defaults to falsified unless unseen future public data clear its pre-committed quantitative threshold).
- **Zero-Unknowns Certification:** `certifies_zero_unknowns = false`.
- **Cryptographic Anchor (Ethereum Mainnet Finalized Block):**
  - Block number `B_0 = 26,562,845`
  - Block hash `0x02c2a34fe0ea0a2e0da6b2fefbbd718c1293c8ce5f949bdc57249f4d3c9a873d`
  - Block UTC timestamp `2026-12-05T08:41:59Z` (Unix `1796460119`)
- **Blind Start Rule:** Every evaluated event, note, proposal, edit, and block begins strictly **after** a safety buffer (`>= 2026-12-06T00:00:00Z` for web/governance streams; `B_start = 26,570,045 = B_0 + 7,200` for Ethereum blocks). Zero evaluated events exist at lock time.

---

## 1. Strict Ethical, Methodological, and Non-Interference Boundaries

1. **Strictly read-only observation:** All measurements query public APIs, official TSV dumps, and public blockchain RPC endpoints read-only. Zero transactions, edits, votes, notes, or probes are submitted to any live network or platform.
2. **Zero price or financial predictions:** Ethereum measurements cover strictly network-state mechanics (reverted gas, slot ordering, EIP-4844 blob-fee dynamics, and public DAO governance turnout). Zero asset-price, trading, or market-direction claims are made.
3. **Signatures and base rates only — zero individual accusations:** Behavioral anomaly detectors measure aggregate statistical signatures (effective-rank collapse, protocol-boundary clustering, externalized revert waste, and false-positive rates on benign shocks). Public logs measure behavioral patterns, not human intent; zero live addresses, accounts, or individuals are labeled malicious or accused.
4. **Immutable scoring:** Every prediction resolves strictly binary (`CONFIRMED` or `FALSIFIED`) under its locked threshold. Unmet predictions remain permanently published alongside confirmed ones; no thresholds, windows, or denominators are altered post-lock.

---

## 2. Three-Track Evaluation Structure (Frozen Global Bets, Prequential Ratchet, and 30-Track Horizon Sweep)

Looking repeatedly at a fixed holdout set leaks test information (adaptive overfitting). This protocol separates three complementary designs so we obtain real daily early signal without leaking a single bit from unseen future evaluation windows:

1. **Track A — Frozen Global Predictions (`P_WIKI1`–`P_WIKI2`, `P_CN1`–`P_CN3`, `P_ETH1`–`P_ETH4`, `P_GOV1`):** Locked at `2026-12-05` and untouched until each window closes. Zero mid-window tuning or parameter adjustment.
2. **Track B — Prequential 30-Day Shannon-Bit Ratchet (`P_ETH5`):** Exploits the one-way arrow of time (Dawid prequential evaluation).
   - Before Day `t` (`t = 1..29`, covering unseen blocks `[B_start + (t-1)*7200, B_start + t*7200 - 1]`) begins, we hash and commit a next-day probabilistic forecast `q_t` over fixed network-state targets.
   - Once Day `t` finalizes, we score exact out-of-sample **Shannon bits saved over naive persistence**:
     `Delta_H_t = H_cross(p_day_t, q_naive_t) - H_cross(p_day_t, q_t)` (in bits, `log2`).
   - Day `t` then enters the causal past for updating Day `t + 1` (pruning latent features with `<= 0` cumulative bits saved). Because Days `t + 1 .. 37` do not exist yet, inspecting Day `t` leaks `0.0` bits from future days, and the cumulative sum `sum_{t=1..29} Delta_H_t` is an anytime-valid out-of-sample score.
   - At the end of Day `29` (strictly prior to block `26,786,046`), the surviving compact state model is **frozen** and evaluated cold with zero updates across the 7-day blind mega-window `B_mega = [26,786,046 .. 26,836,445]` (`50,400` unseen blocks).
3. **Track C — 30-Track Staggered Horizon Sweep (`P_HORIZON1` & `P_SCALE1`, 1 Track Resolving Every Day for 30 Days):**
   - We run `30` indexed horizon tracks `H_1, H_2, ..., H_30`, resolving **one per day** across all three live substrates (`Ethereum`, `X Community Notes`, `Wikipedia`).
   - Track `H_k` (`k in {1..30}`) collects strictly `k` consecutive days of causal observations (`Days 1..k`), freezes its model with zero tuning on future data, locks its SHA-256 forecast before Day `k + 1` begins, and evaluates **once** on unseen Day `k + 1` (plus a shared fixed cold window `B_mega` so different `k` can also be compared on the exact same future test blocks without calendar-day variance).
   - This maps the live empirical **bit-collection learning curve** `I(k)` = Shannon bits saved as a function of collection horizon `k in {1..30}` in real time — directly identifying the **optimal collection window `k*(N, Y, Z)`** where marginal bits gained from more history balance non-stationary drift (staleness), parameterized across measured network state size `N`, active nodes `Y`, and daily event/activity rate `Z`.

---

## 3. Substrate 1: English Wikipedia (`2026-12-06T00:00:00Z` to `2027-03-06T00:00:00Z`)

**Data source:** English Wikipedia public CC-BY-SA Action API (`list=logevents&letype=protect`, `prop=revisions`, `rvprop=ids|timestamp|tags|size`). Include all newly semi-protected or extended-confirmed-protected mainspace articles (`ns=0`) during the 90-day window that have `>= 20` pre-protection edits in the prior 30 days and `>= 10` post-protection edits in the subsequent 30 days (minimum sample gate `N >= 40` qualifying events; if `N < 40`, extend collection strictly by +30 days once and disclose).

| ID | Pre-Registered Prediction | Exact Binary Pass Condition (`CONFIRMED`) | Explicit Kill-Switch (`FALSIFIED`) |
|---|---|---|---|
| **`P_WIKI1`** | **Protection Drop + Persistent Residual Revert Floor:** Newly protected articles experience a sharp drop in revert rate, yet retain a substantial non-zero residual revert floor rather than approaching zero. | Paired Wilcoxon signed-rank drop `pre_revert_rate > post_revert_rate` with `p < 0.01`, **AND** median (or pooled) post-protection revert rate falls inside `[12.0%, 35.0%]`. | No statistically significant drop (`p >= 0.01`), OR post-protection revert rate collapses `< 5.0%` (no persistent residual floor), OR remains `> 45.0%` (protection ineffective). |
| **`P_WIKI2`** | **Ambiguous-Norm vs. Structured-Governance Loop Ratio:** Over the same 90 days, contested mainspace articles (`ns=0`, matched by edit volume decile) exhibit far higher revert-loop churn per net edit than structured-governance pages (`ns=4` `Wikipedia:` policy/noticeboard pages). | Pooled revert-loop share on volume-matched contested `ns=0` pages is `>= 3.0x` higher than `ns=4` structured-governance pages (`Mann-Whitney p < 1e-4`, `N >= 50` pages per group). | Ratio `< 3.0x` or `p >= 1e-4`. |

---

## 4. Substrate 2: X Community Notes (`2026-12-06T00:00:00Z` to `2027-01-05T00:00:00Z`)

**Data source:** Official public X Community Notes daily TSV dumps (`notes-00000.tsv`, `ratings-*.tsv`, `noteStatusHistory-00000.tsv`), filtered strictly to brand-new notes with `createdAtMillis in [1796515200000, 1799107200000]` and scored once status settles at `2027-01-19T00:00:00Z` (+14-day maturity buffer). Rater ideology/factor coordinates are fit strictly on the preceding historical window (`< 2026-12-06`) via note-disjoint 1-factor ALS so zero future labels leak into rater coordinates.

| ID | Pre-Registered Prediction | Exact Binary Pass Condition (`CONFIRMED`) | Explicit Kill-Switch (`FALSIFIED`) |
|---|---|---|---|
| **`P_CN1`** | **Inverted-U Bridging Diversity Peak:** Helpful (`CURRENTLY_RATED_HELPFUL`, `CRH`) conversion rate peaks at intermediate rater-diversity deciles (`D4`–`D7`) rather than monotonically in low-diversity monoculture (`D1`) or maximally polarized (`D10`) clusters. | Quadratic diversity coefficient `beta_2 < 0` (`p < 1e-6`), **AND** peak mid-diversity decile (`D4`–`D7`) exceeds BOTH `D1` and `D10` by `>= +3.0 percentage points` (two-proportion `p < 1e-6`). | Monotone increase/decrease, `beta_2 >= 0`, or either margin `< +3.0 pp`. |
| **`P_CN2`** | **Bridging Latency Tax & Balanced-Arrival Lift:** Reaching `CRH` requires substantially longer time-to-status than `CURRENTLY_RATED_NOT_HELPFUL` (`CRNH`), and notes with balanced early rater arrivals convert at higher rates than skewed early arrivals. | Median `time_to_CRH / time_to_CRNH >= 3.0x` (`Mann-Whitney p < 1e-10`), **AND** balanced first-10-rater arrivals exceed skewed arrivals in `CRH` rate by `>= +2.0 pp` (`p < 1e-4`). | Latency ratio `< 3.0x`, OR balanced-arrival lift `< +2.0 pp`, OR either `p`-value misses threshold. |
| **`P_CN3`** | **Low-Rank Burst Filter Cuts Benign News False Positives:** Flagging coordinated burst clusters via effective-rank (`K_eff`) + arrival-compression cuts false-positive flags on broad organic breaking-news rating spikes by at least `40%` compared with a naive raw rating-velocity threshold matched at equal top-1% burst recall. | At matched recall on held-out synthetic/documented coordinated burst templates (`0` live users accused), `FPR_keff_filter <= 0.60 * FPR_naive_velocity` on organic high-volume `CRH` news notes. | `FPR_keff_filter > 0.60 * FPR_naive_velocity` or recall degrades by `> 5.0 pp`. |

---

## 5. Substrate 3: Ethereum Mainnet Read-Only Network State & Ecosystem Governance

**Block windows (non-overlapping, strictly future):**
- Main 30-day window: `B_main = [26,570,045 .. 26,786,045]` (`216,000` blocks; uniform stratified sample of `>= 21,600` full blocks with receipts — every 10th block — plus contiguous 600-block high-volatility bursts, declared deterministically by `block_number % 10 == 0` so zero cherry-picking is possible).
- Day-30 blind mega-window: `B_mega = [26,786,046 .. 26,836,445]` (`50,400` blocks; deterministic `block_number % 10 == 0` sample of `5,040` blocks).
- DAO governance 60-day window: `2026-12-06T00:00:00Z` to `2027-02-04T00:00:00Z` across public Snapshot + on-chain Governor logs of `5` fixed protocols: `ENS`, `Arbitrum`, `Optimism`, `Aave`, `Uniswap`.

| ID | Pre-Registered Prediction | Exact Binary Pass Condition (`CONFIRMED`) | Explicit Kill-Switch (`FALSIFIED`) |
|---|---|---|---|
| **`P_ETH1`** | **Partial-Certainty Reverted-Gas Loop Divergence:** Reverted-transaction wasted gas fraction (`reverted_gas / total_gas_used`) is substantially higher in contested transition blocks (top decile of `|Delta log(baseFeePerGas)|`) than in steady-state blocks matched on block fullness (`gasUsed / gasLimit` within `+/- 5 pp`). | Matched-fullness ratio `reverted_gas_share(high_|Delta baseFee|) / reverted_gas_share(steady_state) >= 1.50x` (`Mann-Whitney p < 1e-6`, block-clustered bootstrap 95% CI lower bound `> 1.30x`). | Ratio `< 1.50x`, CI crosses `1.30x`, or `p >= 1e-6`. |
| **`P_ETH2`** | **Protocol-Boundary Top-of-Block Clustering:** Reverted transactions and extreme priority-fee outliers (`priority_fee >= 95th percentile` within block) concentrate far more heavily in top-of-block slots (`tx_index <= 2`) than in mid-block slots (`tx_index >= 10`) relative to within-block shuffled null surrogates (`1,000` permutations). | `rate(tx_index <= 2) / rate(tx_index >= 10) >= 2.00x` for both reverted-tx rate and `>= 95th` priority-fee outlier share, exceeding `99.9%` of block-shuffled surrogates (`p < 0.001`). | Either ratio `< 2.00x` or surrogate `p >= 0.001`. |
| **`P_ETH3`** | **EIP-4844 Blob-Fee Target-Crossing Oscillation:** During contiguous episodes where `blobGasUsed` crosses the protocol blob target, block-to-block `Delta blob_count` exhibits statistically significant negative lag-1 autocorrelation (phase-lagged overshoot/undershoot oscillation) compared against stationary phase-randomized surrogates (`1,000` surrogates). | Lag-1 autocorrelation of `Delta blob_count` in target-crossing episodes is `< -0.15` with surrogate `p < 0.005` (two-sided BH-FDR controlled). | Lag-1 autocorrelation `>= -0.15` or surrogate `p >= 0.005` (indicating overdamped or monotone blob batching). |
| **`P_ETH4`** | **Defensive Benign-Control False-Positive Reduction (`0` Accused Addresses):** On unseen blocks, combining effective-rank (`K_eff`) slot-timing compression with time-localization (rejecting single localized benign gas spikes) cuts false-positive anomaly flags on standard high-utilization non-MEV blocks by `>= 40%` vs. naive single-metric gas/volume thresholds while preserving `>= 85%` recall on documented historical exploit/MEV-boundary templates. | `FPR_combined <= 0.60 * FPR_naive_threshold` on benign high-gas control blocks **AND** template recall `>= 0.85` (strictly aggregate rates; zero live addresses named). | `FPR` reduction `< 40%` or template recall `< 0.85`. |
| **`P_ETH5`** | **30-Day Prequential Shannon-Bit Ratchet -> Cold Day-30 Mega-Test:** Daily SHA-256-locked next-day forecasts over Days `1..29` achieve positive net out-of-sample Shannon bits saved over naive persistence on unseen daily block-state distributions (`reverted_gas_share` tail exceedance, `baseFee` volatility regime, and blob-target exceedance), **AND** the frozen Day-30 model maintains positive out-of-sample bits saved (`> 0.05` bits/day, paired block-bootstrap 95% CI `> 0`) on the untouched 7-day blind mega-window `B_mega` while measuring the empirical daily bit-gain plateau. | Cumulative `sum_{t=1..29} Delta_H_t > 0` with `>= 65%` of days positive, **AND** frozen Day-30 model achieves mean `Delta_H_mega >= +0.05` bits/day across `B_mega` (`95%` bootstrap CI lower bound `> 0`), with every daily commit SHA-256 verified strictly pre-block. | Cumulative `Delta_H <= 0`, OR `< 65%` positive days, OR Day-30 blind `Delta_H_mega < +0.05` bits/day (or CI crosses `0`). |
| **`P_GOV1`** | **On-Chain Ecosystem Governance Fatigue & Dead-Letter Mirror (`0` Price Claims):** Across unseen Snapshot/Governor proposals (`2026-12-06` to `2027-02-04`, minimum gate `N >= 30` resolved proposals across `ENS`, `Arbitrum`, `Optimism`, `Aave`, `Uniswap`): (a) top-10 delegates cast `> 50.0%` of total voting weight, (b) `>= 75.0%` Against supermajority vetoes occur in `< 10.0%` of quorum-reaching proposals, and (c) multi-proposal weeks (`>= 3` simultaneous proposals within a protocol) show lower median unique-voter participation than single-proposal weeks. | All three directional/threshold clauses hold simultaneously (`top10_weight_share > 0.50`, `veto_ge75_rate < 0.10`, and `median_voters_multi < median_voters_single`). | Any of the three clauses fails on resolved proposals (if `N < 30`, extend strictly by +30 days once and disclose). |

---

## 6. Track C: 30-Track Staggered Horizon Sweep (`H_1..H_30`), Counterfactual SNARK-Kill Pruning, and `k*(N, Y, Z)` Scaling Law

All `30` tracks start simultaneously at `B_start = 26,570,045` (`2026-12-06T00:00:00Z`) and **stack ingest compute**: a single daily read-only stream collects Ethereum blocks, Wikipedia logs, and X Community Notes dumps once per day, feeding `H_1 .. H_30` with zero duplicated RPC/API traffic.

- **No-Free-Lunch Overlap Discipline:** Because `H_1 .. H_30` share nested prefixes `[Day 1 .. Day k]`, they are NOT treated as `30` independent datasets. To eliminate calendar-day variance and prefix-overlap artifacts, every frozen model `H_k` is scored both on its immediate unseen Day `k + 1` (live daily curve) **and** side-by-side on the exact same untouched cold mega-window `B_mega = [26,786,046 .. 26,836,445]` via paired block-bootstrap.
- **Counterfactual SNARK-Kill Monotonic Pruning:** Every candidate latent state invariant `z_j` added inside the daily ratchet is paired against an identical counterfactual branch excluding `z_j` on the exact same unseen Day `k + 1` stream. If `Delta_H(with z_j) - Delta_H(without z_j) <= 0` bits or if `z_j` breaches the benign-control false-positive ceiling, `z_j` is monotonically killed (rolled back to the verified compact state) with its failed SHA-256 receipt preserved permanently.

| ID | Pre-Registered Prediction | Exact Binary Pass Condition (`CONFIRMED`) | Explicit Kill-Switch (`FALSIFIED`) |
|---|---|---|---|
| **`P_HORIZON1`** | **Empirical Diminishing-Returns Saturation / Optimum `k*` Across `k = 1..30` Days:** On the shared untouched cold window `B_mega` (and on live unseen Day `k + 1`), out-of-sample Shannon bits saved `I(k)` rises rapidly across early horizons (`k = 1..7` days) and then either saturates (`>= 90%` of 30-day peak reached strictly before `k = 20` days) or turns downward due to non-stationary drift, defining a finite optimal collection horizon `k* < 30`. | Across `>= 2` of the `3` substrates (Ethereum, Community Notes, Wikipedia), `I(k)` exceeds `0` bits (95% paired block-bootstrap CI `> 0`) **AND** reaches `>= 90%` of its maximum `max_{1..30} I(k)` at a finite `k_90 <= 20` days (showing concave diminishing returns or an interior optimum `k*`). | `I(k)` stays `<= 0` across `k = 1..30`, OR grows linearly without concavity (`k_90 > 20` on `>= 2` substrates, proving 30 days is too short to find saturation). |
| **`P_SCALE1`** | **Cross-Substrate Collection-Horizon Scaling `k*(N, Y, Z)`:** Across the `3` substrates plus stratified sub-networks (e.g., high-activity vs. low-activity Ethereum contract/rollup cohorts and Wikipedia edit-volume strata) spanning at least `2` orders of magnitude in dimensionless event density `Z / N` (daily events per active state unit) and active-node count `Y`, the empirical `90%`-saturation horizon `k_90` scales inversely with activity density (`log k_90` negatively correlated with `log(Z / N)` after accounting for effective rank `K_eff`). | Spearman rank correlation between `k_90` and event density `Z / N` across `>= 6` pre-defined `(substrate, stratum)` cells is negative (`rho <= -0.60`, one-sided permutation `p < 0.05`) with log-log fit `R^2 >= 0.40`. | `rho > -0.60`, `p >= 0.05`, or `R^2 < 0.40` — explicitly falsifying a universal `(N, Y, Z)` collection-time scaling law and proving collection horizon is substrate-specific. |

---

## 7. Verification & Public Accountability Rules

1. **Zero hindsight edits:** `PRE_REGISTERED_1309.md` and `BLOCK_ANCHOR_1309.json` are SHA-256 sealed at `2026-12-05` prior to all evaluation windows.
2. **Independent audit at close:** Every resolved substrate evaluation will undergo independent read-only replay with `>= 95.0%` strict zero-pragma test coverage, zero mocks, byte-exact JSON/figure parity, and public reporting of all `CONFIRMED` and `FALSIFIED` verdicts verbatim.
3. **Failure publication commitment:** If the majority of predictions fail — or if `P_ETH5` hits a zero-bit exogenous noise floor immediately — the falsified scorecard will be published intact in the public nulls ledger as empirical proof of where the models stop generalizing.
