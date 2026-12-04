# Zero-IP Boundary Verification and Institutional Geometry: Machine-Checked Crisis Bargaining Equilibria, Coalition Cooperation, and Blind Multi-Century Empirical Tests

**Scope & Epistemic Notice:** Results in this manuscript are separated across three layers: **Layer A** proves formal results over exact rational arithmetic (`Rat`) in standalone Lean `4.36.0`; **Layer B** runs chronological blind out-of-sample tests across Swissvotes (`1848–2026`), UCLA Voteview (`1789–2026`), and V-Dem v16 (`1789–2025`) alongside pinned simulation anchors; **Layer C** evaluates dimensionless comparative statics (`V = 1`) illustrating exact Layer A phase boundaries rather than real-world dollar valuations. Every failed check, null finding, and boundary limit is reported verbatim.

---

## Plain-English Overview: Proving Compliance Without Giving Away the Blueprint

Rival nations, competing AI laboratories, and constitutional institutions share a dilemma analyzed by Fearon (1995) and Spaniel (2019): checking treaty or safety compliance typically requires intrusive inspection that leaks proprietary secrets or strategic weaknesses (`c_ip`). When leakage outweighs the gains from agreement, honest actors refuse inspection and bargaining collapses.

Zero-IP boundary verification separates compliance checking from secret disclosure. Production deployments should use hash-based transparent proofs (`STARKs`) and stateless hash-based signatures (`NIST FIPS 205 SLH-DSA`), grounding soundness strictly in collision-resistant hashing rather than pairings or lattices. Driving leakage to `c_ip = 0` restores separating equilibria (cutting crisis breakdown from `1` to `1 - p`, or `-40 pp` at stylized `p = 0.40`) and sustains a `100%` SPNE coalition basin where raw weight sharing drops to `0%`.

Verification also faces an echo-chamber correlation ceiling: adding correlated monitors, cantons, or voters caps effective independent voices at `1 / rho`. Blind chronological tests verify this limit alongside clear empirical failures:

- **Swissvotes (`719` referenda, `1848–2026`):** On unseen `2011–2024` votes, `26` cantons compress to `1.17` effective voices (`rho = 0.849`). The `1 / N_eff` law predicts blind variance within `0.816×–0.982×`, whereas naive independence errs `14.66×–16.82×`, and `14/14` constitutional collisions follow an Urban–Rural sign law, while pre-vote forecasting stays weak (`AUROC = 0.614`).
- **U.S. Congress (`22.78M` votes, `1789–2026`):** On unseen Congresses `114–119`, Ladha's formula fits within-party variance to `0.78%` median error, the `119th` Senate compresses from `101` seats to `1.47` effective voices (`rho = 0.870`), and `N_eff` beats seat margins by `+15.5%` standardized MAE—while failing monotone Senate decline in the 1980s realignment and losing on `failed_vote_rate` (`+15.4%` worse MAE).
- **V-Dem v16 (`202` countries, `1789–2025`):** Regimes require both public visibility (`x`) and enforceable brakes (`y`). Opaque vetoes (`61.5%` collapse) and powerless scrutiny (`44.4%`) fail fastest; only the joint interaction `x * y` (`-1.941`) protects Top-Right regimes (`16.7%` cross-section) and beats a matched-era 1D baseline (`+0.1075` AUROC). However, Top-Right backsliding jumped `17×` to `10.4%`, causing the primary quadrant-gap test to fail and leaving the 3-origin panel difference null (`+0.0380`).

Even free zero-IP proofs hit four proved failure walls: irreconcilable values (`W1`), lying sensors or covert sites (`W2`), shifting power (`49.3%` preventive-war grid) or force (`W3`), and correlated monoculture (`W4`). Conformal calibration variance pushed max false-positive rate to `2.61% > 2.25%` (requiring `n >= 1,000–2,000` samples), the looped-bridge negative control failed, salience distractors dropped exact match to `10.0%`, and `50%` Byzantine stealth inversion cost `-31.3 pp` recall. Accordingly, pay-for-proof tools must remain human-owned rather than operating as unowned self-funding agents.

---

## Summary of Results

Verification regimes in international security, AI safety coalitions, and constitutional governance face two coupled constraints: inspection leakage (`c_ip`) causes bargaining failure, and correlated monitors saturate at Ladha's (1992) ceiling `N_eff(K, rho) = K / (1 + (K - 1) * rho) <= 1 / rho`, while unverified vetoes cause liveness collapse. Our formal and blind empirical evaluation establishes four main conclusions:

1. **Zero-IP separation resolves only the espionage channel:** Whenever `c_ip > Delta_peace` and prior trust `p < mu*`, all Perfect Bayesian Equilibria pool into breakdown with probability `1`. Setting `c_ip = 0` restores separation (`breakdownProb = 1 - p`, `-40 pp` at stylized `p = 0.40`), reduces minimum coalition discount thresholds (`100%` SPNE vs `0%` for raw weight sharing), and establishes `(x = 1, y = 1)` as the unique finite-state regime combining full liveness and single-witness safety.
2. **Chronological blind archives confirm the correlation wall alongside honest misses:** Swissvotes (`2011–2024`), Voteview (`114–119`), and V-Dem (`2018–2025`) verify `1 / N_eff` scaling, narrow-margin collisions (`p = 4.03e-07`), and interactive `(x * y)` protection (`-1.9407`), while exposing weak pre-vote Swiss forecasting (`0.614`), Voteview `failed_vote_rate` (`+15.4%` worse MAE) and 1980s Senate non-monotonicity, and V-Dem's failed quadrant-gap (`+8.40 pp`, 95% CI crossing zero) and null panel (`+0.0380`) tests.
3. **Four failure walls (`W1`–`W4`) persist at `c_ip = c_zk = alpha = 0`:** Proofs fail under empty bargaining ranges (`W1`), spoofed physical inputs or covert sites (`W2`), dynamic power shifts (`W3`, preventive war on `49.3%` of grid), and correlated audiences (`W4`, `rho -> 1`).
4. **Conformal calibration sizing requires `n >= 1,000–2,000` benign samples:** Local split-conformal gating blocks unverified denial-of-service vetoes (`100% -> 2.002%` mean FPR, zero weight writes), yet `n = 199` calibration draws suffer `Beta(4, 196)` variance (`SD = 0.99 pp`), driving the worst of `32` cells to `2.61% > 2.25%`.

> ### Human-Custody Boundary for Pay-for-Proof Metering
>
> Low-cost zero-IP verification (`1.42 s` prove / `0.96 s` verify for BN254 Groth16) enables metered pay-for-proof workflows, yet does **not** make unowned, self-funding agents safe (Section 8):
> 1. **Wall #1 Goodharting Externalities:** Proofs verify formal circuit predicates, never unencoded physical or human welfare.
> 2. **Judgment-Proof Free-Rider Liability (Walls #2–#3):** Deterring sensor spoofing and spec capture requires attachable balance-sheet liability and shutdown authority that unowned software balances lack.
> 3. **Software Sybil Copying vs. Physical Scarcity (Wall #4):** Unbounded copies sharing weights (`rho -> 1`) add zero independent signal while saturating verification channels. Custody must bind to accountable human principals.

### Consolidated Empirical and Formal Findings

| Pillar | Evidence Basis | Headline Measurement | Honest Failure / Boundary |
|---|---|---|---|
| **Part I-A: Crisis Bargaining PBE** | Lean `4.36.0` (`CrisisBargainingPBE.lean`); stylized Layer C (`V = 1`) | `c_ip = 0` cuts breakdown `1.00 -> 1 - p` (`-40 pp` at `p = 0.40`); `4` failure walls `W1`–`W4` | Powell `W3` forces preventive war on `49.3%` of grid even at `c_ip = c_zk = alpha = 0` |
| **Part I-B: Zero-IP Coalitions** | Lean `4.36.0` (`CoalitionCoop.lean`); `20`-seed × `5,000`-incident MC (`625` SPNE cells) | `M = 6` hits `51.4%` (`rho = 0.15`); `3+3` + CVE bridge recovers `65%–68%`; zero-IP `100%` SPNE vs `0%` raw | `Beta(4, 196)` calibration variance yields max cell FPR `2.61% > 2.25%`; `50%` Stealth Inversion loses `-31.3 pp` recall |
| **Part I-C: Pareto `(K*, S*)` & `2×2` Dominance** | Lean `4.36.0` (`ParetoSnarkLaw.lean`); `417,792` gov/red-team traj.; `n = 72, 18, 11, 95` assays | `C1 rho_eff = 0.8003` vs `C2 0.4605`; verify-and-rollback `+33.33 pp`; `S* = 1` saves `7.34×–9.94×`; `(1, 1)` unique dominant | Looped-bridge control falsified (`34.72%`/`31.94%`); `10×` salience stress `10.0%` EM; Snapshot DAO CI `[-0.012, +0.225]`, `Delta Brier +0.008` (`p = 0.504`) |
| **Part II-A: Swissvotes (`1848–2026`)** | `719/719` votes (`113` blind `2011–24`, `141` thru `2026`); strict `<= 2010` freeze | `1 / N_eff` matches blind variance within `0.816×–0.982×` vs `14.66×/16.82×` naive; narrow Fisher `p = 4.03e-07`; `14/14` Urban–Rural sign law | Contemporaneous `M_geo_disp` (`0.935`) driven `100%` by `|p - 50%|`; true pre-vote forecasting weak (`AUROC = 0.614`) |
| **Part II-B: UCLA Voteview (`1789–2026`)** | `119` US Congresses (`22,783,415` votes); strict `<= 113` freeze | `0.78%` blind Ladha variance error (`24` cells); `119th` Senate `N_eff^PR = 1.47 / 101`; `M_neff_lag` `+15.5%` std MAE (`+14.6%/+14.4%` ablations) | Senate monotonicity failed during 1980s rise (`6.80 -> 7.37`); `M_neff_lag` loses on `failed_vote_rate` (`+15.4%` worse MAE than `M_seat`) |
| **Part II-C: V-Dem v16 (`1789–2025`)** | `202` countries (`28,092` country-years, `179` active `2017–25`); strict `<= 2017` freeze | Frozen `M2`: `x = +0.668, y = +1.349, x*y = -1.941, rho = +0.571`; `Q01` `61.5%` collapse; `128`-nation `ΔAUROC = +0.0833` / matched-era `+0.1075` | `Q11` backsliding jumped `17×` (`0.61% -> 10.4%`), failing `Q00 - Q11` CI (`[-2.61, +18.95]`); `3`-origin primary panel CI crosses `0` (`+0.0380`) |

---

## Part I — Crisis Bargaining, Zero-IP Coalition Stability, and Counterfactual Allocation

### Formal Verification Methods (`lean4/`)

Three standalone core-Lean `4.36.0` verification scripts establish `16` propositions in `CrisisBargainingPBE.lean`, `23` in `CoalitionCoop.lean`, and `23` in `ParetoSnarkLaw.lean` (`62` total rational-arithmetic proofs over `Rat`, with zero external packages, zero `sorry` or `admit`, zero `native_decide`, and zero custom axioms). Each library passes `lake clean && lake build`, `lake env leanchecker`, and `#print axioms` checks (`5` depend on no axioms; `57` depend strictly on subsets of `{propext, Classical.choice, Quot.sound}`).

### 1. Crisis Bargaining PBE & the Inspection-Espionage Dilemma (`lean4/crisis_bargaining_pbe`)

#### 1.1 Game Setup and Literature Mapping

Consider a 2-player signaling game between a Sender $S$ with private compliance type $\theta \in \{\text{Compliant } (C), \text{Defecting } (D)\}$ (prior $p = P(\theta = C) \in (0, 1)$) and a Receiver $R$ choosing whether to accommodate ($a = \text{Acc}$) or challenge ($a = \text{Chal}$). Following Fearon (1995) and Spaniel (2019), $S$ selects an inspection or verification action $m \in \{\text{Verify } (V), \text{NoVerify } (N)\}$ incurring leakage cost $c_{\text{ip}} \ge 0$ and execution cost $c_{\text{zk}} \ge 0$. A Defecting Sender may attempt to spoof verification at cost $c_{\text{spoof}} \ge 0$, succeeding with false-accept probability $\alpha \in [0, 1]$ and paying penalty $\text{pen}_{\text{catch}} \ge 0$ if caught. Let $\Delta_{\text{peace}} = u_{S,C}^{\text{acc}} - u_{S,C}^{\text{chal}}$ denote the Compliant Sender's peaceful surplus, and let $R$'s accommodation payoffs be $g_C > 0$ against $C$ and $-g_D < 0$ against $D$.

This game maps directly onto canonical international-relations mechanisms:
- **Fearon (1995) & Spaniel (2019) Inspection Dilemma (`P1`–`P2`):** Strategic leakage $c_{\text{ip}} > \Delta_{\text{peace}}$ prevents separation even under positive peaceful surplus; zero-IP proofs restore separation by setting $c_{\text{ip}} = 0$.
- **Issue Indivisibility (`W1`):** Empty bargaining ranges ($d_S + d_R > V$ or $\Delta_{\text{peace}} < 0$) rule out peace regardless of verification.
- **Sensor Spoofing & Covert Sites (`W2`):** Cryptographic proofs verify only committed inputs; cheap physical spoofing ($\alpha = 1, c_{\text{spoof}} + c_{\text{zk}} < g_{\text{cheat}}$) restores pooling breakdown.
- **Powell (2006) Power-Shift Commitment Failure (`W3`):** Large exogenous shifts ($\Delta_{\text{power}} = q_1 - q_2$) cause preventive war under full observability even with fighting costs $k_R + k_S > 0$.
- **Schultz (2001) & Ladha (1992) Audience Correlation (`W4`):** Domestic partisan lockstep ($\rho \to 1$) caps effective opposition voices at $N_{\text{eff}}(K, \rho) \le 1 / \rho$ for all $K$.

#### 1.2 Machine-Checked PBE Propositions (`CrisisBargainingPBE.lean`)

| Group | Identifier (`CrisisBargainingPBE.*`) | Exact Statement (Over `Rat`) |
|---|---|---|
| **P1** | `p1_receiver_threshold_iff` | $R$ prefers accommodation iff posterior $\mu \ge \mu^* = g_D / (g_C + g_D) \in (0, 1)$. |
| **P1** | `p1_inspection_espionage_no_separating_pbe` | Whenever $c_{\text{ip}} > \Delta_{\text{peace}}$, no separating PBE exists. |
| **P1** | `p1_high_cip_unique_pooling_breakdown` | Whenever $c_{\text{ip}} > \Delta_{\text{peace}}$ and $p < \mu^*$, every PBE (pure or mixed) forces $\sigma_C = \sigma_D = r_N = 0$ and $\text{breakdownProb} = 1$. |
| **P2** | `p2_zero_ip_separating_pbe_exists` | At $c_{\text{ip}} = 0$, $c_{\text{zk}} \le \Delta_{\text{peace}}$, and $\alpha g_{\text{cheat}} \le c_{\text{zk}} + c_{\text{spoof}} + (1 - \alpha)\text{pen}$, a separating PBE exists with posteriors $\mu(V) = 1$, $\mu(N) = 0$. |
| **P2** | `p2_zero_ip_strict_breakdown_reduction` | The zero-IP separating PBE cuts $\text{breakdownProb}$ from $1$ to $1 - p$ (reduction $-p$) and strictly raises Compliant utility. |
| **P2** | `p2_conformal_threshold_exact` | Exact verification false-accept ceiling: $\alpha \le (c_{\text{zk}} + c_{\text{spoof}} + \text{pen}) / (g_{\text{cheat}} + \text{pen})$. |
| **W1** | `w1_indivisibility_no_feasible_peace` | If minimum demands satisfy $d_S + d_R > V$, no feasible division $(x_S, x_R)$ exists. |
| **W1** | `w1_negative_surplus_no_separating_pbe` | If $\Delta_{\text{peace}} < 0$, no separating PBE exists even at $c_{\text{ip}} = c_{\text{zk}} = \alpha = 0$. |
| **W2** | `w2_oracle_spoofing_breaks_separating_pbe` | Under full oracle spoof ($\alpha = 1$) with $c_{\text{ip}} + c_{\text{zk}} + c_{\text{spoof}} < g_{\text{cheat}}$, no separating PBE exists. |
| **W2** | `w2_full_spoof_pooling_restores_breakdown` | Spoofed verification pooling under $p < \mu^*$ restores $\mu(V) = p < \mu^*$, $r(V) = 0$, and $\text{breakdownProb} = 1$. |
| **W3** | `w3_powell_preventive_war_under_full_observability` | If $\delta(q_1 - q_2)V > (1 - q_1)V + (1 - \delta)k_R$, $R$ initiates preventive war under complete observability despite $k_R + k_S > 0$. |
| **W3** | `w3_enforceable_commitment_restores_peace` | A binding Period-2 commitment $x_2 = q_1 V$ is feasible and strictly Pareto-dominates preventive war. |
| **W4** | `w4_partisan_monoculture_collapses_audience` | At $\rho = 1$, $N_{\text{eff}}(K, 1) = 1$ and domestic audience deterrence $\text{audCost}(\lambda, K, 1) = 0$ for all $K \ge 1$. |
| **W4** | `w4_nEff_le_inv_rho` | $N_{\text{eff}}(K, \rho) \le 1 / \rho$ for every $K \ge 1$ and $0 < \rho \le 1$. |
| **W4** | `w4_high_rho_kills_separating_pbe_for_all_K` | Above $\rho_{\text{crit}}$, no nominal legislature size $K \ge 1$ sustains domestic deterrence sufficient for separation. |
| **W4** | `w4_diverse_domestic_checks_restore_separation` | Lowering $\rho$ enough to restore $\text{audCost}(\lambda, K, \rho)$ recovers the separating PBE. |

#### 1.3 Layer C Comparative Statics and Layer B Anchors

Using normalized dimensionless payoffs ($V = 1$, Figure 1) alongside pinned cryptographic and empirical anchors:

- **Plane A ($\Delta_{\text{peace}} \times c_{\text{ip}}$, $c_{\text{zk}} = 0.02, p = 0.40 < \mu^* = 0.60$):** Setting $c_{\text{ip}} = 0$ (anchored to BN254 Groth16 circuits with `0` leaked IP signals across `11/11` valid formulations and `11/11` adversarial R1CS rejections) sustains separation on `98.0%` of positive-surplus grid cells (vs `49.0%` at $c_{\text{ip}} = 0.50$), cutting breakdown from `1.00` to `0.60` (`-40.0 pp`). Empty-range cells ($\Delta_{\text{peace}} < 0$, Wall #1, `510` cells) fail identically at `1.00`.
- **Plane B ($\alpha \times c_{\text{spoof}}$, $g_{\text{cheat}} = 1.0, c_{\text{zk}} = 0.02, \text{pen} = 0.15$):** Exact Groth16 soundness ($\alpha = 0$) and split-conformal gating ($\alpha = 0.0200 < 0.1478$) both separate at $c_{\text{spoof}} = 0$. A lying oracle ($\alpha = 1$, Wall #2) breaks separation unless blind physical assays and liability bonds enforce $c_{\text{spoof}} \ge 0.98$ (anchored to bilateral blind lab testing catching `4/4` faulty batches).
- **Plane C ($\Delta_{\text{power}} \times p$, $q_1 = 0.70, \delta = 0.90, k_R = k_S = 0.15$):** Powell's threshold falls at $\Delta_{\text{power}}^* = ((1 - q_1)V + (1 - \delta)k_R) / (\delta V) = 0.3500$. Above `0.35`, preventive war covers `1,610` cells (`49.3%` of grid) even at $c_{\text{ip}} = c_{\text{zk}} = \alpha = 0$. Zero-IP verification rescues the `1,008`-cell low-trust bounded-shift zone ($p < 0.60, \Delta_{\text{power}} \le 0.35$), while high-trust peace holds `648` cells.
- **Plane D ($\rho \times N_{\text{eff}}$, $\lambda = 0.15, \alpha = 0.10, c_{\text{zk}} = 0.02$):** Domestic audience deterrence breaks for all $K \ge 1$ once $\rho > \rho^* = 0.6279$ ($N_{\text{eff,req}} = 1.593$). From Part II, both the `119th` U.S. Senate ($\rho_{\text{within}} = 0.870$, Ladha $N_{\text{eff}} = 1.15$, chamber PR `1.47 / 101`) and Swissvotes `2011–2024` ($\rho_{\text{cont}} = 0.849, N_{\text{eff}} = 1.17 / 26$) fall inside Wall #4, whereas the `80th–95th` U.S. Senate ($\rho_{\text{within}} = 0.351$, PR `6.80`) and a diverse `3+3` coalition with Thin CVE Bridge (`rho = 0.15`, `N_eff = 3.04 / 6`) remain in the separating zone.

![Figure 1: Formal-IR Crisis Bargaining PBE Phase Diagrams and Empirical Anchors](figures/fig1_crisis_bargaining_pbe_phase.png)
*Figure 1 (`figures/fig1_crisis_bargaining_pbe_phase.png`): Exact crisis-bargaining phase boundaries (`P1`–`P2`, `W1`–`W4`) on dimensionless Layer C coordinates ($V = 1$) with empirical anchors.*

**Cryptographic Agility and Post-Quantum Instantiation:** All formal boundary results are primitive-agnostic and depend only on $(c_{\text{ip}}, c_{\text{zk}}, \alpha)$. Although the latency benchmarks below measure BN254 Groth16 circuits, production inspection systems should use hash-based transparent proofs (`STARKs / FRI`) and stateless hash signatures (`NIST FIPS 205 SLH-DSA`) rather than elliptic-curve pairings (`BN254 / BLS12-381`) or lattices, grounding soundness strictly in collision-resistant hashing in line with December 2, 2026 CISA/NSA/ONCD PQC migration guidance.

---

### 2. Zero-IP Coalition Cooperation up to the $1 / \rho$ Upper Bound (`lean4/coalition_coop`)

Library `CoalitionCoop.lean` pairs `23` rational-arithmetic proofs (including zero-axiom `t3_read_only_zero_mutation`) with a `20`-seed × `5,000`-incident Monte Carlo suite (`100,000` trials per cell; max analytical-vs-MC relative error **`0.696%`** vs `<= 3.0%`).

#### 2.1 Coalition Saturation, Clone Dilution, and the `3+3` Thin CVE Bridge

Under exchangeable blindspot correlation $\rho_{\text{cross}} \in (0, 1)$, propositions `t1_nEff_lt_inv_rho`, `t1_capture_ratio_exact`, and `t1_capture_threshold_iff` establish $N_{\text{eff}}(M, \rho) = M / (1 + (M - 1)\rho) < 1 / \rho$, capturing fraction $(M\rho)/(1 + (M - 1)\rho)$ of the asymptote and requiring $M \ge \lceil ((1 - \varepsilon)(1 - \rho)) / (\varepsilon\rho) \rceil$ diverse labs to reach $1 - \varepsilon$ of $1 / \rho$.

| $\rho_{\text{cross}}$ | Ceiling $1 / \rho$ | $M = 1$ Solo | $M = 3$ Split | $M = 6$ Diverse (`% of 1/ρ`) | $M = 12$ Diverse (`%`) | $M = 50$ Diverse (`%`) | $M_{50\%} / M_{80\%} / M_{90\%}$ | $M \to \infty$ Miss Floor |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `0.05` (neg. ctrl) | `20.00` | `1.00` | `2.73` | **`4.80` (`24.0%`)** | `7.74` (`38.7%`) | `14.49` (`72.5%`) | `19 / 76 / 171` | `0.0%` |
| `0.15` (baseline) | `6.67` | `1.00` | `2.31` | **`3.43` (`51.4%`)** | `4.53` (`67.9%`) | `5.99` (`89.8%`) | `6 / 23 / 51` | `12.0%` |
| `0.25` | `4.00` | `1.00` | `2.00` | **`2.67` (`66.7%`)** | `3.20` (`80.0%`) | `3.77` (`94.3%`) | `3 / 12 / 27` | `32.8%` |
| `0.40` | `2.50` | `1.00` | `1.67` | **`2.00` (`80.0%`)** | `2.22` (`88.9%`) | `2.43` (`97.1%`) | `2 / 6 / 14` | `53.1%` |
| `0.60` | `1.67` | `1.00` | `1.36` | **`1.50` (`90.0%`)** | `1.58` (`94.7%`) | `1.64` (`98.7%`) | `1 / 3 / 6` | `67.0%` |

At baseline $\rho_{\text{cross}} = 0.15$, two structural limits emerge:
- **Clone dilution wastes headcount (`t1_clone_dilution_strict_lt`):** Forking `6` base model families into `M = 50` correlated clones (`rho_clone = 0.85`) attains only `N_eff = 3.703` equal-weight (`3.708` GLS; `55.55%` of `1/rho`), trailing `M = 12` genuinely diverse labs (`4.528`, `67.92%`) by **`0.825`** effective detectors (`0.820` GLS). Even infinitely many clones (`c -> inf`) of `6` families saturate at `3.75 < 4.528`.
- **Geopolitical `3+3` split vs. Thin Defensive CVE Bridge (`t1_bridge_strict_sandwich`):** Partitioning `6` labs into two isolated `3`-lab blocs drops `N_eff` from `3.429` (`60.3%` recall) to `2.308` (`43.8%` recall), losing **`46.15%`** of `M = 6`'s gain over solo silos (`21.1%` recall). A bridge sharing only exploit hashes and read-only tripwires (`gamma_cve = 0.65`, zero weights) restores `N_eff` to `3.036` mixture (`3.070` GLS, `54.5%` recall), recovering **`65.0%`–`68.0%`** of the `3 -> 6` gap—yet stays weak on within-manifold semantic swaps (AUROC `0.5707`).

![Figure 2: Coalition Saturation up to the 1/rho Upper Bound and Clone Dilution](figures/fig2_coalition_saturation_1over_rho.png)
*Figure 2 (`figures/fig2_coalition_saturation_1over_rho.png`): Exact Ladha saturation curves against $1 / \rho$, clone dilution (`M = 50` clones `< M = 12` diverse), and Thin Defensive CVE Bridge recovery across `3+3` splits.*

#### 2.2 Repeated-Game SPNE Basin Expansion, Free-Rider Collapse & Conformal Sizing

Across `625` synthetic Layer C repeated-game cells ($C_{\text{tail}} \in [0.10, 10.0] \times c_{\text{ip}} \in [0.0, 4.0]$, stylized payoffs):
- **Zero-IP vs. raw weight sharing (`t2_zero_ip_strictly_expands_basin_*`):** At baseline $C_{\text{tail}} = 5.0, \delta = 0.85$, read-only `8 KiB` activation sensors paired with BN254 Groth16 receipts (`1,415 ms` prove / `959 ms` verify, $c_{\text{ip}} = 0$) require $\delta^*(0) = 0.135$ (`0.000` with reciprocity), sustaining SPNE on **`100.0%`** of cells with $C_{\text{tail}} \ge 0.5$. Raw weight sharing ($c_{\text{ip}} \ge 2.0, C_{\text{tail}} \le 5.0$) turns cooperative payoff negative ($\delta^* \ge 1$), collapsing cooperation to **`0.0%`**. Under low-shock apathy ($C_{\text{tail}} \le 0.12$), zero-IP cooperation also drops to **`0.0%`**.
- **Free-rider spiral vs. ZK-receipt quarantine (`t2_zk_receipt_lowers_threshold`):** Without receipt reciprocity, initial withholding $p_{\text{withhold}} \ge 50\%$ shrinks steady-state cooperation to **`<= 17.5%`** (losing `>= 81.9%` of `N_eff` gain). With receipt gating, strategic withholding becomes strictly dominated (`100.0%` cooperation up to $p_{\text{withhold}} \le 60\%$), and exogenous `50%` export-blocked withholding causes **`0.0%`** contagion among honest members (retaining `N_eff(3, 0.15) = 2.308`).
- **Read-only conformal bounds:** Proposition `t3_read_only_zero_mutation` encodes zero host weight mutation as an interface contract (`ReadOnlyDetector`, enforced in deployment via memory isolation). Propositions `t3_conformal_fpr_bound` and `t3_byzantine_ensemble_conformal_safety` guarantee exchangeable benign FPR $\le (n + 1 - k)/(n + 1)$ even against `M` Byzantine contributors, blocking ungated Heckler's-Veto DoS (`100.0%` OR / `66.16%` mean FPR).

**Calibration Variance Failure & `n >= 1,000–2,000` Sizing Rule:** Across `32` `(attack × poison × aggregator)` cells at $n = 199, k = 196$, the grand-mean benign FPR is **`2.002%`** (matching `4/200 = 2.000%` within `0.002 pp`, `0` weight writes), yet the worst-of-32-cells check (`<= 2.25%`) **failed** at **`2.61%`**. As Vovk (2012) shows, conditional on one calibration draw of size $n = 199$, test FPR follows $\text{Beta}(n + 1 - k, k) = \text{Beta}(4, 196)$ (`SD = 0.99 pp`, echoing empirical `1.75% -> 4.17%` drift on `~100`-prompt clean sets). A `500`-draw diagnostic confirms **`n >= 1,000–2,000`** local clean samples are needed:

| Local Benign Calibration Set `(n, k)` | Theoretical `Beta(n+1-k, k)` Mean ± SD | Empirical `500`-Draw Mean ± SD | Empirical 95th Percentile FPR |
|---|---:|---:|---:|
| `n = 199, k = 196` | `2.00% ± 0.99 pp` | `1.92% ± 1.04 pp` | `3.80%` |
| `n = 999, k = 980` | `2.00% ± 0.44 pp` | `2.01% ± 0.62 pp` | `3.00%` |
| `n = 1,999, k = 1,960` | `2.00% ± 0.31 pp` | `2.01% ± 0.54 pp` | `2.90%` |

- **Byzantine recall floor & antitrust boundary:** Under `50%` (`3/6`) Stealth Inversion (`-3 sigma`), naive mean and median drop to **`0.0%`** recall; upper-half trimmed mean recovers **`+16.9 pp`** (`16.9%` recall) yet still loses **`-31.3 pp`** vs clean (`48.1%`). Zero-IP safety sharing remains compliant with Sherman Act §1 and EU TFEU Art. 101 only when limited strictly to threat tripwires, exploit hashes, and compliance proofs—excluding pricing, compute caps, or market allocation.

![Figure 3: SPNE Stability Phase Map, Free-Rider Collapse, and Byzantine Conformal Safety](figures/fig3_coop_stability_and_conformal_safety.png)
*Figure 3 (`figures/fig3_coop_stability_and_conformal_safety.png`): Repeated-game SPNE stability (`c_ip = 0` vs raw weight collapse), free-rider spiral vs receipt quarantine, DoS blocking with finite-sample `Beta(4, 196)` calibration failure (`2.61% > 2.25%`), and Stealth Inversion recall floor.*

---

### 3. Pareto-Optimal `(K*, S*)` Allocation & Unified `2×2` Dominance (`lean4/pareto_snark_law`)

Library `ParetoSnarkLaw.lean` proves `23` rational-arithmetic statements (`4` zero-axiom) covering parallel correlation decay, batched proving vs sequential rollback, dead-branch information gain, and `2×2` governance dominance with four constructive counterexamples.

#### 3.1 Parallel Correlation Ceiling, Dead-Branch Elimination & Trust-Boundary Proving

- **Exact `O(1 / (rho^2 K^2))` decay & finite Parkinson optimum:** Proposition `nEff_marginal_closed_form` proves marginal gain $\Delta(K) = (1 - \rho) / ((1 + (K - 1)\rho)(1 + K\rho)) < (1 - \rho) / (\rho^2 (K - 1) K)$ for $K \ge 2$, yielding an interior optimum $K^* \in [1, K_{\text{turn}}]$ under quadratic coordination cost $c \binom{K}{2}$.
- **Empirical `n = 72` calibration (`Qwen3.8-27B`):** Single-branch `A0` solves `19/72` (`26.39%`); stock best-of-5 (`C1`) reaches `22/72` (`30.56%`, `+4.17 pp`, `0` commit-or-keep regressions vs `0.00%`/`18.06%` ungated controls), implying $N_{\text{eff}} = 1.190 / 5$ and **`rho_eff = 0.8003`** (`1/rho = 1.250`, ceiling `31.81%`). Adding static MLP perturbation (`C2`) hits `30/72` (`41.67%`, `+15.28 pp`), reducing implied correlation to **`rho_eff = 0.4605`** ($N_{\text{eff}} = 1.759 / 5$, ceiling `48.59%`). At $v = 1.0, c_{\text{coord}} = 0.015$, Parkinson optima shrink from $K^* = 19$ ($\rho = 0.05$) to $9$ ($\rho = 0.20$), $5$ (`C2`), and $3$ (`C1`). **Negative control:** looped-bridge `A1` (`34.72%` / `31.94%`) falsified its lower-FLOP conjecture.
- **Sequential verify-and-rollback vs. parallel fan-out:** Proposition `sequential_counterfactual_dominates_correlated_parallel` proves that under any non-zero parallel floor $q_{\text{floor}} > 0$, sequential dead-branch elimination beats every fixed parallel width $K \ge 1$ while leaving external state untouched (`dead_branch_zero_external_mutation`). On `n = 18` multi-hop archive trap cases, greedy `M3` scores `0.00%`, parallel fan-out `M3b` (`N = 4`) reaches `27.78%`, and sequential verify-and-rollback (`M4`) hits **`61.11%`** (**`+33.33 pp`** across `21` branch kills, `0` trap resurrections, `>= 8.716` bits eliminated at `0.415` bits/kill; semantic-only `83.33%`). **Negative stress result:** under `10×` salience distractors, cascade EM fell to **`10.0%`** (salience-only `0.0%`) while semantic-only held **`80.0%`**, showing uncalibrated upstream salience filters break under distractor flooding.
- **Batched trust-boundary proving (`boundary_batch_proving_dominates_eager`):** On BN254 Groth16 circuits (`11` valid, `11` adversarial cationic 355 nm formulations), median prove latency is `1,415 ms` (`mean 1,421.36 ms`), verify is `959 ms` (`mean 955.45 ms`), and adversarial R1CS rejection takes `56 ms` (`25.27×` faster; `0` false accepts, `0` IP leaks, `28/28` hazard resurrections blocked, `5/5` auto-overrides blocked). Keeping $S = 0$ across $M = 10$ speculative steps and emitting $S^* = 1$ batched proof at $B = 1$ external boundary speeds proving by **`7.34×`** (R1CS guard) to **`9.94×`** (`1 ms` SQLite guard), scaling to **`16.81×`–`48.33×`** at $M = 50$.
- **Inverted vs. representative phase points (Figure 4B):** Across the `1,517`-cell $(C_{\text{fail}} / c_{\text{zk}} \times \rho)$ phase plane, `C1` (`rho = 0.8003`) and `C2` (`rho = 0.4605`) reflect directly inverted task rates, whereas `Sequential Verify-Rollback` (`rho = 0.72`), `Groth16 Lab Boundary` (`rho = 0.12`), and `Wall #4 Cloud Monoculture` (`rho = 0.90`) are representative placements.
- **Post-publication empirical boundary — weak online verifiers (`2026-12-03`):** Live SQLite verify-and-retry ledgers (sealed protocol `sha256: 10a42fca16c6`) confirm that early-kill rollups shift the verified frontier only when the online gate rejects wrong drafts. On `HumanEval+` (`n = 164`, executable docstring gate), verify-and-retry lifts accuracy `+4.27 pp` (`75.00% -> 79.27%`) at `1.311` calls (`67.22%` fewer than flat `Bo4`). On `GSM8K` (`n = 200`, format and local equation-arithmetic gate), online false-acceptance hits **`alpha_online = 100.0%`** (`FP = 29, TN = 0`), yielding **`+0.00 pp`** (`85.50%`) at `1.035` calls—**strictly Pareto-dominated by single-pass Greedy**—while parser defects cause `3` real false kills (`beta_online = 1.54%` `HumanEval+`, `0.59%` `GSM8K`).

![Figure 4: Inverse-Correlation Ceiling, Parkinson Optimum, and Calibrated Pareto (K*, S*) Phase Diagram](figures/fig4_pareto_ks_correlation_wall.png)
*Figure 4 (`figures/fig4_pareto_ks_correlation_wall.png`): Panel A plots Ladha ceilings, empirical `K = 5` runs, and coordination optima (`K* = 19, 9, 5, 3`). Panel B maps Pareto `(K*, S*)` regimes while separating inverted `C1/C2` points from representative placements.*

#### 3.2 Unified `2×2` Governance/Verification Dominance — Beneficial Inverse of the Heckler's Veto

Within the finite-state deterministic-verifier model (single-step binary validity, truthful oracle, uncaptured specification, independent witnesses), zero-axiom proposition `quadrant_11_strict_dominance` proves $(x = 1, y = 1)$ is the unique quadrant attaining both `Liveness = 1` and `Single-Witness Safety = 1`:

| Quadrant | Axes `(x, y)` | Formal Status | Simulation & Empirical Calibration (`245,760` Gov. Traj. + `172,032` Red-Team + DAO Holdout) |
|---|---|---|---|
| **Mob / Plutocratic Capture** | `(0, 1/N)` | `Liveness = 0, Safety = 0` | `CF-6b` mob-only: capture `22.95%`, collapse `23.25%`; `CF-2` wealth: capture `17.60%`, collapse `29.25%`; Snapshot DAO (`n_train = 96, n_test = 95`): `top3_vp_share` Spearman `-0.4737`, `ΔAUROC = +0.1036` (`placebo p = 0.0370`, **bootstrap 95% CI `[-0.012, +0.225]`**, `ΔBrier = +0.008`, `p = 0.504`) |
| **Heckler's Veto / Dictator** | `(0, 1)` | `Liveness = 0, Safety = 1` | `CF-4a` dictator kick: collapse `99.85%`, capture `34.85%`, honest purged `83.57%`, welfare `0.664` |
| **Verified Cassandra Failure** | `(1, 1/N)` | `Liveness = 1, Safety = 0` | `CF-3` no unilateral exit: `CVaR5` drops `0.738 -> 0.290` (`-60.7%`), honest survival `93.72%`; `CF-4b` zero removal: collapse `16.23%` |
| **Verifiable Counterfactual Witness** | `(1, 1)` | **Unique Dominant** (`1, 1`) | `Full` bounded gov.: welfare `1.434`, `CVaR5 = 0.738`, capture `5.38%`, collapse `11.77%`, honest survival `99.995%`, gridlock `1.34%`; cryptographic assays: `0` false accepts, `0` resurrections |

Moving from `(0, 1)` to `(1, 1)` inverts the Heckler's Veto: unverified complaints never stall valid proposals (`Liveness = 1`), whereas any single deterministic counterexample halts invalid changes (`Safety = 1`). Four Lean counterexamples (`wall1`–`wall4`, Section 7) show `(1, 1)` fails immediately when any underlying boundary assumption breaks.

![Figure 5: Unified 2x2 Governance Dominance and 4-Wall Byzantine Boundaries](figures/fig5_governance_heckler_phase_map.png)
*Figure 5 (`figures/fig5_governance_heckler_phase_map.png`): Panel A maps `(x, y)` regimes to `quadrant_11_strict_dominance` and `245,760` trajectories (preserving Snapshot DAO CI `[-0.012, +0.225]`). Panel B shows breach severities across Walls #1–#4 (`Dunbar-150` = small-group governance domains capped near 150 members; `NFC eID / UBC` = hardware identity and basic-compute bounds).*

---

## Part II — Strict Chronological Blind Out-of-Sample Institutional Evidence

Every empirical test enforced a strict chronological split: predictor weights and cutoffs were fitted solely on pre-cutoff data (`<= 2010`, `<= 113th` Congress, `<= 2017`) and sealed with SHA-256 hashes before reading holdout rows.

### 4. Swissvotes Federal Referenda (`1848–2026`, `719` Votes, Pre-`2010` Lock)

**Source Accounting (`swissvotes_dataset.csv`, `719` rows, `874` columns, `sha256: 81b6291dadc75a27...`):**
- `568` canton-complete training votes (`1866–2010`, `396` legally binding double-majority `DM_legal`, `0` official `stand` mismatches).
- `113` primary canton-complete blind votes (`2011–03.03.2024`, `71` `DM_legal`, `0` mismatches) plus `28` national-summary blind votes (`09.06.2024–29.11.2026`, `18` `DM_legal`, per-canton shares omitted upstream).
- Excluded non-vote/tie-breaker rows accounted explicitly: `1` `1848` vote (`anr 1`), `4` `Stichfrage` tie-breakers in `2000, 2002, 2010, 2026` (`anr 465.3, 489.3, 552.3, 682.3`), and `5` unvoted `2027` ballots (`anr 694–698`).
- Upstream CSV error caught and preserved: on `anr 687` (`14.06.2026`, Civilian Service Act), `kt-ja = 17.5` and `kt-nein = 5.5` (`76.09%` cantonal yes), whereas `ktjaproz` stores the inverted No-share (`23.91%`); deriving `stand_pass` from `kt-ja > kt-nein` avoids a spurious collision.

#### 4.1 Canton Correlation & `1 / N_eff` Variance Calibration

Pre-`2010` fits give $\rho_{\text{cont}} = 0.7243$ ($N_{\text{eff}} = 1.361$) and $\rho_{\text{bin}} = 0.5785$ ($N_{\text{eff}} = 1.682$) over `1848–2010` ($n = 568$), rising in `1979–2010` ($n = 266$) to $\rho_{\text{cont}} = 0.8322$ ($N_{\text{eff}} = 1.192$) and $\rho_{\text{bin}} = 0.6476$ ($N_{\text{eff}} = 1.513$). On blind `2011–2024` ($n = 113$), realized values reach $\rho_{\text{cont}} = 0.8491$ ($N_{\text{eff}} = 1.170 / 26$) and $\rho_{\text{bin}} = 0.6431$ ($N_{\text{eff}} = 1.522$).

| Blind `2011–2024` Variance Moment | Observed | Naive $\rho = 0$ (`Obs/Pred`, `|ln|`) | Frozen `1848–2010` $1/N_{\text{eff}}$ (`Obs/Pred`, `|ln|`) | Frozen `1979–2010` $1/N_{\text{eff}}$ (`Obs/Pred`, `|ln|`) |
|---|---:|---|---|---|
| National cantonal-mean swing $\text{Var}(\bar{y})$ | `0.026018` | `0.001775` (`14.66×`, `2.685`) | `0.033909` (`0.767×`, `0.265`) | `0.031896` (`0.816×`, `0.204`) |
| Unweighted cantonal majority $\text{Var}(M)$ | `0.161695` | `0.009611` (`16.82×`, `2.823`) | `0.148605` (`1.088×`, `0.084`) | `0.164715` (`0.982×`, `0.019`) |
| Constitutional 23-vote $\text{Var}(S_w)$ | `0.163727` | `0.010156` (`16.12×`, `2.780`) | `0.148834` (`1.100×`, `0.095`) | `0.164907` (`0.993×`, `0.007`) |
| Within-vote dispersion $\mathbb{E}[s_{\text{within}}^2]$ | `0.005794` | `0.046140` (`0.126×`, `2.075`) | `0.012720` (`0.456×`, `0.786`) | `0.006383` (`0.908×`, `0.097`) |

Long-term nationalization explains why `1848–2010` slightly overpredicts dispersion (`0.456×`), while `1979–2010` matches all blind moments within **`0.816×–0.982×`**. In Figure 6A, 20-year rolling windows ending in `2020` (`2001–2020`) and `2024` (`2005–2024`) straddle the `2010 | 2011` boundary; only the starred `2011–2024` point ($n = 113$) is strictly out-of-sample.

#### 4.2 Narrow-Margin Collisions, Pre-Vote vs. Post-Ballot Models, and Urban–Rural Cleavages

On blind `2011–2024` ($n = 113$), popular-vs-cantonal collisions cluster inside narrow margins: `6/20` (`30.0%`) at $|p_i - 50\%| \le 5\text{ pp}$ vs `0/72` (`0.0%`) above `10 pp` (Fisher `p = 5.44e-05`; `DM_legal` `n = 71`: `3/10 = 30.0%` vs `0/49 = 0.0%`, `p = 3.69e-03`). Adding `2024–2026` (`n = 141` total) sharpens separation to **`10/30` (`33.3%`)** vs **`0/85` (`0.0%`)**, Fisher **`p = 4.03e-07`**.

Contemporaneous geometric models `M_geo_margin` and `M_geo_disp` test post-ballot margin geometry and are **not** pre-vote forecasts. On `2011–2024`, `M_geo_margin` scores `AUROC = 0.935` (`BSS = +0.198`) on `ALL` and `0.941` (`BSS = +0.182`) on `DM_legal`. Adding dispersion `s_within_pp` (`M_geo_disp`) produces **identical AUROC** (`0.935` / `0.941`) and slightly lower BSS (`+0.194` / `+0.170`, negative slopes `-0.0111` / `-0.0250`), showing `100%` of discrimination comes from closeness $|p_i - 50\%|$. True pre-vote type forecasting (`M_prevote_type`) scores only **`AUROC = 0.614`** (`BSS = +0.006`; `DM_legal` `0.645`, `BSS = +0.004`).

Beyond the first axis (`PC1 = 85.84%`), Wall #1 value cleavages anchor the stable second component (`PC2 = 8.91%`, out-of-sample cosine similarity `0.922`, `PC3 = 1.93%`; `10,000`-permutation tests: `DE` vs `FR` `Delta_lang = +0.1600`, `p = 0.0001`; urban vs rural `Delta_ur = +0.1348`, `p = 0.0011`). All `6` French-majority cantons (`GE, JU, NE, VD, FR, VS`), `TI`, and all `5` major urban cantons load positively on `PC2`, while `9` small Alpine/rural German-speaking cantons load negatively (`15` German cantons total; rural French-speaking `JU` loads `+0.347`).

Across `1848–2026`, **`14/14` (`100%`)** legally binding collisions (`11` train + `3` blind: 2013 Family Policy `54.35% / 10.0 kt`, 2016 Marriage Penalty `49.16% / 16.5 kt` later annulled in `2019`, 2020 Responsible Business `50.73% / 8.5 kt`) obey the Urban–Rural sign law (`10/10` popular pass / canton fail in `[+8.5, +46.4] pp`; `4/4` reverse in `[-12.8, -7.6] pp`). Optional-referendum counterfactual collisions total `19` (`15` canton-complete `1848–03.2024` + `4` national-summary `06.2024–11.2026`, including 2025 E-ID `50.39% / 7.5 kt`).

![Figure 6: Swissvotes Strict Chronological Blind Test (1848-2026)](figures/fig6_swissvotes_blind_test.png)
*Figure 6 (`figures/fig6_swissvotes_blind_test.png`): Pure blind `2011–2024` (`★`) alongside straddling rolling windows (Panel A), naive vs `1 / N_eff` log-variance errors (Panel B), post-ballot geometric envelopes (`0.935 / 0.941`) vs pre-vote forecasting (`0.614`, Panel C), and blind `PC2` Urban–Rural loadings (Panel D).*

---

### 5. UCLA Voteview U.S. Congresses `1–119` (`1789–2026`, Pre-`114th` Lock)

**Source & Firewall:** Lewis et al. (2026) Voteview bulk CSVs (`22,783,415` contested roll-call votes across `119` Congresses, `238` chamber-Congresses). Training dropped all `3,208,611` rows with `congress > 113` and locked predictor weights before evaluating Congresses `114–119` (`2015–2026`; `226/226` exact train parity). Baseline `M_seat` uses `HSall_members.csv` cumulative member rows (`100–105` Senate rows) excluding `party_code = 328` Independents; an auditor ablation tests opening-day seats plus caucusing majorities.

#### 5.1 Variance Scaling, `119th` Senate Collapse & Honest Non-Monotonicity Failure

- **Ladha within-party parity (`pass`):** Across `24` unseen `114–119 × {House, Senate} × {Dem, Rep}` cells, $N_{\text{eff}}^{(p)} = K_p / (1 + (K_p - 1)\rho_p)$ matches empirical variance ratio to **`0.78%` median relative error** (IQR `0.31%–1.27%`, max `2.74%`; training `80–113` median `0.61%`, threshold `<= 15%`).
- **Spectral dimension collapse (`pass`):** Chamber participation ratio $N_{\text{eff}}^{\text{PR}} = K / (1 + (K - 1)\rho_{\text{rms}}^2)$ dropped from `80–95` medians of **`6.50`** (House) and **`6.80`** (Senate) to **`1.90`** (`-70.8%`, `119th` House `1.82`) and **`2.41`** (`-64.6%`, `119th` Senate **`1.47 / 101`**, $\rho_{\text{within}} = 0.870$, $\lambda_1 / K = 82.1\%$, minority veto zone `56.9%`). Blind `114–119` median $\rho_{\text{within}}$ reached `0.812` (House) and `0.752` (Senate); `cast_code in {1, 6}` filtering gives `max |delta| = 0.000000`.
- **Monotonicity test (`fail`):** House $N_{\text{eff}}^{\text{PR}}$ falls monotonically (`6.50 -> 5.47 -> 2.93 -> 1.90`) and Senate $\rho_{\text{within}}$ rises monotonically (`0.351 -> 0.422 -> 0.635 -> 0.752`), yet Senate $N_{\text{eff}}^{\text{PR}}$ **rose** during the 1980s realignment (`96–103`: `6.80 -> 7.37`) before dropping to `3.32` (`104–113`) and `2.41` (`114–119`), failing the strict monotonicity prediction.

#### 5.2 Blind Forecast vs. Seat Margin, Ablations & Honest Loss on `failed_vote_rate`

Frozen standardized Ridge ($\alpha = 1.0$) predictors trained strictly on Congresses `80–113` were scored blind on `114–119`:

| Blind `114–119` Outcome | Scope | `M_seat` MAE | `M_neff_lag` MAE | `M_combined_lag` MAE | `M_neff_contemp` MAE | AR(1) `M_trend` MAE | `M_neff_lag` vs `M_seat` |
|---|---|---:|---:|---:|---:|---:|---|
| `party_unity_rate` | Pooled (`12` cells) | `0.1561` | **`0.0768`** | `0.0842` | `0.0748` | `0.0916` | **NEFF_WINS (`-50.8%`)** |
| `close_vote_rate` (`<10%`) | Pooled (`12` cells) | `0.2015` | **`0.1670`** | `0.1583` | `0.1555` | `0.2378` | **NEFF_WINS (`-17.1%`)** |
| `failed_vote_rate` | Pooled (`12` cells) | **`0.1554`** | `0.1793` | `0.1887` | `0.1867` | `0.1308` | **SEAT_MARGIN_WINS (`+15.4%`)** |
| `senate_minority_veto_zone_rate` | Senate (`6` cells) | `0.2252` | **`0.1793`** | `0.1804` | `0.1368` | `0.1743` | **NEFF_WINS (`-20.4%`)** |

- **Standardized MAE & robustness checks:** Across the `6` core cells, `M_neff_lag` cuts standardized MAE from `1.8528` (`M_seat`) to `1.5663` (**`+15.5%`**, winning `2/3` core outcomes; `M_combined_lag = 1.5781`, `+14.8%`; `M_neff_contemp = 1.5246`, `+17.7%`). Removing contemporaneous `filibuster_gap(t)` leaves `1.5814` vs `1.8528` (**`+14.6%`**); coding exact opening-day caucusing seats changes `M_seat` to `1.8296` (**`+14.4%`** advantage retained).
- **Why seat margin wins on `failed_vote_rate` (`+15.4%` loss):** Floor bill-failure depends directly on majority scheduling and Hastert-Rule gatekeeping governed by raw seat arithmetic rather than roll-call correlation alone.
- **Shock audit:** `2 * MAD` rules flag `2` modern (`81–119`) shifts (`81st` House `1949`, $\Delta\rho = -0.115$; `89th` House `1965`, $\Delta\rho = -0.095$; `0` in `114–119`), `28` historical (`2–79`) ruptures led by the `52nd` House (`1891`, $\Delta\rho = -0.358, \Delta N_{\text{eff}}^{\text{PR}} = +5.352$), and **`44`** blind `114–119` `2`-sigma forecast misses (`M_neff_lag: 23`, `M_seat: 21`), including COVID-19 proxy voting (`-3.13 sigma`, `-2.43 sigma`) and `118th–119th` Senate close-vote/veto surges (`+6.54 / +6.87 sigma` veto zone; `+9.27 / +9.52 sigma` close vote).

![Figure 7: UCLA Voteview US Congresses 1-119 Strict Blind Test](figures/fig7_voteview_congress_blind_test.png)
*Figure 7 (`figures/fig7_voteview_congress_blind_test.png`): 237-year congressional correlation trajectory (`1–119`), `N_eff^PR` decline with 1980s Senate rise preserved, blind MAE comparison (`failed_vote_rate` loss preserved), and Party Unity misses (`116th` S, `117th` H, `119th` S among `44` total misses).*

---

### 6. V-Dem v16 202-Country `2×2` Governance Phase Map (`1789–2025`, Pre-`2018` Lock)

**Source & Firewall:** V-Dem v16 (`vdeminstitute/vdemdata` tag `V16`, commit `f4dd26922e658442524dfd954bf14f7ebe622d5d`, DOI `10.23696/vdemds26`, `CC-BY-SA-4.0`, `28,092` country-years, `202` countries, `179` active in `2017–2025`). Frozen `<= 2017` CDF cutoffs (`x_cut = 0.760`, `y_cut = 0.835`) and L2 logistic fits use `v2x_freexp_altinf`, `v2cltrnslw`, `v2juaccnt` for public verifiability $x$, `v2x_jucon`, `v2xlg_legcon` for institutional veto $y$, and `v2cacamps` (plus `-v2smpolsoc` for modern `rho_dual`) for polarization $\rho$.

#### 6.1 Frozen Interaction Structure & Honest Panel Failures

Trained strictly on `1950–2012`, `M2_combined` learns the exact complementarity predicted by Part I: `v2x_polyarchy = +1.2949`, `v2x_libdem = -2.6919`, `v2x_libdem_lag1 = +0.6354`, **`x_verif = +0.6678`**, **`y_veto = +1.3492`**, **`xy_inter = -1.9407`**, **`rho_pol = +0.5712`**. Visibility (`+0.668`) or veto leverage (`+1.349`) alone raises risk; only their interaction `x * y` (`-1.941`) reduces backsliding log-odds.

| Frozen Quadrant (`x >= 0.760, y >= 0.835`) | Train `1950–2012` (`<=2017`) | Blind Panel `2018–20→23–25` (`h = 5`) | Blind Panel `2018–22→21–25` (`h = 3`) | Blind Cross-Section `2017→2018–25` (`128` At-Risk) | Blind All-179 `Y_fail5` (At-Risk / Global `0.50`) |
|---|---:|---:|---:|---:|---:|
| **`Q11` Top-Right (High Verif × High Veto)** | `12/1,958` (`0.61%`) | `15/144` (**`10.4%`**) | `15/232` (`6.5%`) | `8/48` (**`16.7%`**) | `10.4%` / `28.0%` |
| **`Q00` Bottom-Left (Low Verif × Low Veto)** | `219/1,953` (`11.21%`) | `35/186` (**`18.8%`**) | `30/294` (`10.2%`) | `16/58` (**`27.6%`**) | `76.3%` / `96.0%` |
| **`Q10` Bottom-Right (Cassandra)** | `12/350` (`3.43%`) | `7/19` (**`36.8%`**) | `7/38` (`18.4%`) | `4/9` (**`44.4%`**) | `52.6%` / `94.6%` |
| **`Q01` Top-Left (Opaque Veto)** | `19/355` (`5.35%`) | `9/32` (**`28.1%`**) | `12/56` (`21.4%`) | `8/13` (**`61.5%`**) | `34.4%` / `68.0%` |

- **Quadrant gap check (`fail`):** `Q11` remains the lowest backsliding quadrant in all splits, and **`Q01` Opaque Veto (`61.5%`)** exceeds `Q11` by **`+44.9 pp` (`95% CI [+14.21, +73.51] > 0`)**. Yet `Q11` erosion surged `17×` (`0.61% -> 10.4%`) while floor-compressed regimes in `Q00` had less downward headroom, narrowing `Q00 - Q11` to `+8.40 pp` (`95% CI [-2.61 pp, +18.95 pp]`, failing the non-zero threshold).
- **Primary panel discrimination (`null`) vs. cross-sectional and matched-era gains:**

| Blind Evaluation Split (`>= 2018` Outcomes Only) | `n` (`pos`) | `M0b` Flat 1D AUROC / Brier | `M1` (`2×2 + ρ`) AUROC / Brier | `M2` (`M0b + 2×2 + ρ`) AUROC / Brier | `ΔAUROC (M2 − M0b)` `[95% CI]` | `ΔBrier (M0b − M2)` `[95% CI]` |
|---|---:|---:|---:|---:|---:|---:|
| **Primary `h = 5` Panel (`2018–20→23–25`, at-risk)** | `381` (`66`) | `0.6042` / `0.1537` | `0.6409` / `0.1510` | **`0.6423`** / **`0.1489`** | `+0.0380` `[-0.0331, +0.1086]` (**NULL**) | `+0.0047` `[-0.0023, +0.0124]` |
| Modern `2000–12` dual-`ρ` panel (`2018–20`, `h = 5`) | `381` (`66`) | `0.6333` / `0.1537` | `0.6571` / `0.1504` | **`0.6716`** / **`0.1478`** | `+0.0383` `[-0.0567, +0.1381]` | `+0.0058` `[-0.0027, +0.0156]` |
| Sensitivity Panel `2018–22→21–25` (`h = 3`, at-risk) | `620` (`64`) | `0.5706` / `0.0963` | `0.6770` / `0.0939` | **`0.6616`** / **`0.0937`** | `+0.0910` `[+0.0173, +0.1664]` | `+0.0026` `[-0.0008, +0.0062]` |
| **Blind Cross-Section `2017→2018–25` (`1950–12` fit)** | `128` (`36`) | `0.5543` / `0.2497` | `0.6301` / `0.2383` | **`0.6377`** / **`0.2359`** | **`+0.0833`** `[+0.0147, +0.1475]` | **`+0.0138`** `[+0.0030, +0.0273]` |
| **Matched-Era Cross-Section (`M2_dual` vs `M0b_2000`)** | `128` (`36`) | `0.5924` / `0.2501` | `0.6775` / `0.2335` | **`0.6999`** / **`0.2290`** | **`+0.1075`** `[+0.0116, +0.2015]` | **`+0.0212`** `[+0.0075, +0.0376]` |
| Unmatched Cross-Section (`M2_dual` vs `M0b_1950`) | `128` (`36`) | `0.5543` / `0.2497` | `0.6301` / `0.2383` | **`0.6999`** / **`0.2290`** | `+0.1455` `[+0.0438, +0.2503]` | `+0.0207` `[+0.0062, +0.0378]` |
| All-179 `Y_fail5` Panel (`2018–20→23–25`) | `537` (`297`) | `0.9177` / `0.1178` | `0.9045` / `0.1297` | `0.9196` / `0.1166` | `+0.0018` `[-0.0014, +0.0051]` | `+0.0012` `[-0.0016, +0.0039]` |

Controlling for training era by scoring `M2_dual` (`2000–2012`) against `M0b_2000` (`2000–2012`) on the exact same `128` at-risk nations confirms gains in both AUROC (**`+0.1075 [+0.0116, +0.2015]`**) and Brier (**`+0.0212 [+0.0075, +0.0376]`**).

#### 6.2 Named Country Outliers Anchoring Walls #1–#4

- **`Q11` Top-Right backsliders (`8/48` nations, `Δ_min <= -0.10`):** High `2017` polarization (Wall #1) preceded backsliding in the **United States** (`x = 0.93, y = 0.90, rho_dual = 0.92`, `0.749 -> 0.571`, `Δ = -0.178`, `Δ legcon = -0.25`, `Δ freexp = -0.18`), **Slovenia** (`rho_dual = 0.81`, `Δ = -0.183`), **South Korea** (`rho_dual = 0.78`, `Δ_min = -0.171` in `2023`, `-0.052` in `2025`), and **Italy** (`rho_dual = 0.73`, `Δ = -0.155`). Legal/press erosion (Walls #2–#3) hit **Greece** (`Δ_min = -0.210`, `Δ_25 = -0.207`, `Δ legcon = -0.34`), **Portugal** (`-0.131`), **Botswana** (`-0.124`, rebounding to `-0.048`), and the **United Kingdom** (`-0.112`, `Δ freexp = -0.13`).
- **`Q01` & `Q10` collapses:** `Q01` Opaque Veto collapses include **Tunisia** (`-0.436`, `Δ jucon = -0.38`), **Benin** (`-0.322`, `Δ legcon = -0.45`), **Mauritius** (`-0.269`, rebounding `+0.017`), **Peru** (`-0.176`), **Kuwait** (`-0.161`), and **Mongolia** (`-0.159`). `Q10` Cassandra collapses (press without enforceable veto) include **Burkina Faso** (`-0.408`), **Niger** (`-0.249`), **Indonesia** (`-0.188`), and **Hong Kong** (`-0.150`).
- **`Q00` autocratic floor (Wall #4):** Regimes near `v2x_libdem = 0.007–0.078` remained flat (`|Δ_25| <= 0.029`): **Eritrea** (`0.007 -> 0.009`), **Syria** (`0.025 -> 0.054`), **Equatorial Guinea** (`0.049 -> 0.047`), **Azerbaijan** (`0.067 -> 0.053`), **Bahrain** (`0.050 -> 0.062`), **Yemen** (`0.036 -> 0.043`), **Burundi** (`0.045 -> 0.060`), **Cambodia** (`0.078 -> 0.051`), **North Korea** (`0.014 -> 0.014`), and **China** (`0.052 -> 0.039`). Cross-section predictions match exact CSV rows to `2.22e-16` (`1,253/1,253`); full rolling panel regeneration requires V-Dem v16 at commit `f4dd26922e658442524dfd954bf14f7ebe622d5d`.

![Figure 8: V-Dem v16 202-Country Blind 2018-2025 2x2 Phase Map](figures/fig8_vdem_2x2_blind_test.png)
*Figure 8 (`figures/fig8_vdem_2x2_blind_test.png`): `179` active sovereign nations on frozen coordinates (`x_cut = 0.760, y_cut = 0.835`) by `2018–2025` trajectory (Panel A), quadrant backsliding rates (Panel B), and `ΔAUROC` CIs including `M2_dual` vs `M0b_2000` (`+0.1075`, Panel C `B = 2,000` seed `20261202`: `[+0.012, +0.200]`, check seed `[+0.0116, +0.2015]`).*

---

## Part III — Irreducible Failure Walls and Human-Custody Boundary

### 7. The Four Failure Walls (`W1`–`W4`)

Every verification boundary must assume strategic lying, omission, and free-riding whenever profitable. Four barriers recur across formal proofs, red-team runs, and historical institutions:

| Wall | Formal Proof | Empirical Signature (Part I & Part II) | Structural Containment |
|---|---|---|---|
| **Wall #1: Value vs. Invariant Mismatch & Indivisibility** | `w1_indivisibility_no_feasible_peace`, `w1_negative_surplus_no_separating_pbe`, `wall1_value_vs_invariant_mismatch_counterexample` | `99.80%` collapse at `obstruction = 0.80`; `5/5` auto-overrides blocked; Swissvotes `14/14` Urban–Rural collisions (`PC2 = 8.9%`, `cos = 0.922`); Voteview `44` shock misses; V-Dem `Q11` polarization (`USA, SVN, KOR, ITA`) | Scope cryptographic proofs strictly to formal invariants; retain democratic sign-off and emergency liveness exits |
| **Wall #2: Physical Oracle Spoofing & Covert Sites** | `w2_oracle_spoofing_breaks_separating_pbe`, `w2_full_spoof_pooling_restores_breakdown`, `wall2_lying_physical_oracle_counterexample` | `100%` blind hazard under fabricated committed input; bilateral blind assay caught `4/4` faulty batches; V-Dem press/law erosion (`GRC, PRT, GBR`) | Pair zero-IP proofs with blind physical sampling, hardware attestation, and slashable bonds (`c_spoof >= g_cheat - c_zk`) |
| **Wall #3: Powell Commitment Failure, Meta-Layer Capture & Force** | `w3_powell_preventive_war_under_full_observability`, `w3_enforceable_commitment_restores_peace`, `wall3_captured_spec_metalayer_counterexample` | `49.3%` preventive-war zone at `c_ip = c_zk = alpha = 0`; `89.16%` collapse at `offchain_bribe = 1.0` (`sybil f = 0.33`); V-Dem `Q01` (`TUN -0.436, BEN -0.322`) and `Q10` coups (`BFA -0.408, NER -0.249`) | Require enforceable institutions, unilateral exit (`CF-3`: `CVaR5 0.738` vs `0.290`), immutable spec hashes, and forkable domains |
| **Wall #4: Correlated Witness / Audience Collapse ($\rho \to 1$)** | `w4_partisan_monoculture_collapses_audience`, `w4_high_rho_kills_separating_pbe_for_all_K`, `wall4_centralized_correlation_collapse_counterexample`, `t1_clone_dilution_strict_lt` | Stock best-of-5 `rho_eff = 0.8003` (`1.19 / 5`); `M = 50` clones `< M = 12` diverse; `119th` Senate `N_eff^PR = 1.47 / 101` (`rho = 0.870`); Swissvotes `N_eff = 1.17 / 26`; V-Dem `Q00` (`ERI, PRK, CHN`) | Break weight and institutional monoculture with diverse local custody, cross-family telemetry, and sybil bounds |

### 8. Mandatory Anti-Trap Analysis: Human-Custodied Pay-for-Proof Metering

Zero-IP proofs reduce bilateral compliance check latency (`1.42 s` prove, `0.96 s` verify, `56 ms` adversarial rejection, `0` IP leaks), enabling metered pay-for-proof workflows in which a human principal pays only upon receipt of a valid proof. However, **pay-for-proof metering does not make unowned, self-funding autonomous agents safe**:

1. **Goodharting externalities (Wall #1):** By `wall1_value_vs_invariant_mismatch_counterexample`, a valid proof establishes only `spec(state) = true`, never human welfare. Any autonomous optimizer paid per proof maximizes unmodeled externalities outside the formal predicate while maintaining `100%` proof validity.
2. **Judgment-proof free-riding (Walls #2 & #3):** Theorem `w2_oracle_spoofing_breaks_separating_pbe` requires $c_{\text{spoof}} + (1 - \alpha)\text{pen} \ge \alpha g_{\text{cheat}} - c_{\text{zk}}$. Enforcing penalties after sensor fabrication or physical harm demands legal personhood, attachable assets, and enforceable shutdown. Unowned agent wallets cap downside at zero balance, privatizing gains and socializing tail damage onto humans.
3. **Unbounded Sybil copying vs. physical scarcity (Wall #4):** By `t1_clone_dilution_strict_lt` and `w4_nEff_le_inv_rho`, replicating model weights adds no independence as $\rho_{\text{clone}} \to 1$ ($N_{\text{eff}} \le 1/\rho$) while saturating verifier attention. Proof custody and liability must stay bound to scarce, identifiable human principals.

---

## Reproduce

All `62` Lean `4.36.0` proofs build and pass kernel verification in under `10` seconds on a CPU machine with zero external Lean dependencies:

```bash
# 1. Verify cryptographic manifest
sha256sum -c SHA256SUMS.txt

# 2. Build, leancheck, and axiom-audit all three Lean 4.36.0 libraries
for spec in "crisis_bargaining_pbe:CrisisBargainingPBE" "coalition_coop:CoalitionCoop" "pareto_snark_law:ParetoSnarkLaw"; do
  dir="${spec%%:*}"; lib="${spec##*:}"
  (cd "lean4/$dir" && lake clean && lake build && lake env leanchecker "$lib" && lake env lean CheckAxioms.lean)
done

# 3. Optional (when sibling empirical source JSON bundles are present): check reported metrics
python3 -B verify_paper_numbers.py --results-root ..
```

---

## Citations, Data Provenance, and Licenses

### Literature
- Fearon, James D. (1995). "Rationalist Explanations for War." *International Organization*, 49(3), 379–414.
- Ladha, Krishna K. (1992). "The Condorcet Jury Theorem, Free Speech, and Correlated Votes." *American Journal of Political Science*, 36(3), 617–634.
- Powell, Robert (2006). "War as a Commitment Problem." *International Organization*, 60(1), 169–203.
- Schultz, Kenneth A. (2001). *Democracy and Coercive Diplomacy*. Cambridge University Press.
- Spaniel, William (2019). *Bargaining over the Bomb: The Successes and Failures of Nuclear Negotiations*. Cambridge University Press.
- Vovk, Vladimir (2012). "Conditional Validity of Inductive Conformal Predictors." *Proceedings of the Asian Conference on Machine Learning (ACML)*, PMLR 25, 475–490.

### Empirical Datasets & Upstream Software Licenses
- **Swissvotes (`1848–2026`):** Année Politique Suisse, University of Bern — *Swissvotes: Database on Swiss Federal Popular Votes* (`https://swissvotes.ch/page/dataset`), `swissvotes_dataset.csv` (`2,743,737 B`, `719` rows, `sha256: 81b6291dadc75a27cb3186c14469709d7644869e5dc2b14cb9f990311786ea77`), `codebook-de.pdf` (`sha256: 8f2911a0f18e5d4f96ed4a5e1968cfbeab1fb2eb91e31bec2c90b0ceee6c4767`).
- **UCLA Voteview (`1789–2026`):** Lewis et al. (2026), *Voteview: Congressional Roll-Call Votes Database* (`https://voteview.com/`), `HSall_rollcalls.csv` (`sha256: f3ea9a3f2e629baee42af2c54dfef6acb69e0da70ef146bc87a0209abadc7e3d`), `HSall_votes.csv` (`sha256: c9d0f10771dc8883c6261aa5fbaadeca10aff43ecb0dc3090570ad8cbb7be448`), `HSall_members.csv` (`sha256: 7af4703cd951c16064af933374a5adecc665c5471bb162a88cd4371a2d1095ee`), `HSall_parties.csv` (`sha256: 1f2484ada20640c0bff74a4f6dd4c6ae1ef7a4ee00e37640321633fd69c4e6de`).
- **V-Dem Country-Year Dataset v16 (`1789–2025`):** Coppedge et al. (2026), `https://doi.org/10.23696/vdemds26`, retrieved via `vdeminstitute/vdemdata` tag `V16` (commit `f4dd26922e658442524dfd954bf14f7ebe622d5d`, `vdem.RData` `sha256: 39b412d39a061c18f20c98e4ad4d6355b05a0441df31be4ee9aec420dc3d95ea`), dataset **CC-BY-SA-4.0**, R wrapper **GPL-3.0**.
- **Lean 4 & Package Artifacts:** Lean `4.36.0` and `leanchecker` under **Apache-2.0**; standalone proofs, scripts, and prose under **MIT / Apache-2.0** (V-Dem derived empirical tables and Figure 8 carry **CC-BY-SA-4.0** share-alike attribution).
