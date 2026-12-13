# Adversarial Blind Falsification Dossier: FRM / FERM / FARM & `Atlas3DSS/frm-tools` v0.2

**Date:** 2026-12-13  
**Posture:** `ASSUME CRAP` — default-reject conceptual, statistical, systems, and governance stress test prior to any GitHub v0.2 release.  
**Epistemic Stamp:** `certifies_zero_unknowns: false`  
**Public Edition Provenance Note:** Published edition derived from raw dossier SHA-256 `4eba2bf6c0a85736137aa5f51e9b07eab62652bf3b0d5f1e69aac0c6a93f6d91` with factual/formatting errata corrected (Attack 1B baseline flip rates stated explicitly, collision count `3 -> 4`, Attack 3B `n=500` low-noise boundary and `0.91–5.91 bits` range qualified, all 6 `centaur_circuit_breaker` defects enumerated, `ACM FAT*` italics escaped, GFM table pipes replaced with `abs(...)`, `V-1`/§4.2 flag and field names harmonized, `Atlas3DSS/frm-tools` path normalized, and relative links wired to `supporting/`).  
**Read-Only Inputs Audited:**
- Live `Atlas3DSS/frm-tools` v0.1: `README.md`, `PROTOCOL.md`, `frm_ratchet.py`, `context_failed_1x/README.md`, `context_failed_1x/centaur_circuit_breaker.json`, `examples/sample_batch.json`.
- Cross-domain evidence base: [`supporting/SYNTHESIS_ANTHRO_TOPOLOGY.md`](supporting/SYNTHESIS_ANTHRO_TOPOLOGY.md) (1936–2026), [`supporting/TOP30_CROSS_MAP_AUDIT.md`](supporting/TOP30_CROSS_MAP_AUDIT.md) (`7/22` surviving operational mechanisms; `0/10` topological transfer).
- Quantitative verification: direct exact computations against live `frm_ratchet.py` functions (`exact_mcnemar_p`, `russo_zou_bias_floor`, `FOLD_ALPHA_BUDGET`, exact trinomial power, Bayes PPV under `Axelsson 2000`) plus external empirical counterexamples.

---

## Executive Verdict & Scorecard

Across **7 core pillars** (6 proposed `FRM/FERM/FARM` pillars + Axiom 0 coupled ethnographic harm-search arm + institutional capture addendum) and live `frm_ratchet.py` v0.1 seam checks:

| Audit Target | Verdict | Exact Failure / Survival Seam |
|---|---|---|
| **Pillar 1:** Blind Salting (`frm_salt.py`) | **SPLIT:** `SURVIVED` *(calibration-only, sealed-set, excluded from real Holm/RZ)* · `[x] 1x` *(mixed into `m_total`, or sold as bug-absence proof)* | Mixing 2–8 salts into `m_real=2` (`n=200, fold=2, W=2`) collapses true `+14 pp` power **`46.6% → 19.2% → 5.0%`** (`9.3×` drop) and breaks `fresh_draw` (`m_total==1`). Unsealed post-unblind stripping creates **post-hoc salt-laundering**. Synthetic salts miss uncoupled real faults (`27%` uncoupled in `Just et al. 2014`). |
| **Pillar 2:** Blind Rival-Mechanism Pre-Commitment | **SPLIT:** `SURVIVED` *(single counterfactual table, cross-family or human-authored)* · `[x] 1x` *(same-family LLM Proponent/Skeptic prose pairs)* | Same-family LLMs exhibit correlated errors & self-preference (`Panickssery et al. 2024`; `Estornell & Liu 2024`; `Chen et al. 2024`). Dual prose pre-regs double `C_human` and trigger diplomatic dilution or stalemates (`Cowan et al. 2020`; `Clark et al. 2022`). |
| **Pillar 3:** Upper-Tail Surprisal Interlock (`HALT_AUDIT_REQUIRED`) | **KILLED AS GENERAL BREAKER (`[x] 1x`)** · `SURVIVED` *(narrow diagnostic warning on invariant-violation channels only)* | At `1%` true leak base rate (`TPR=80%`), even a calibrated 6-bit breaker (`FPR=1.56%`) yields **`65.9%` false alarms** (`Axelsson 2000`); stale priors (`FPR=5–30%`) push false alarms to **`86.1%–97.4%`**, inducing `49%–96%` override fatigue (`van der Sijs et al. 2006`). Meanwhile `+3.0 pp` stealth leaks cannot reach `6 bits` at `n=100` (max `2.00 bits`) or `n=200` (max `5.00 bits`), and at `n=500` (`pos-neg=15`) all `neg >= 10` stay `<= 5.91 bits < 6 bits` (`0.91–5.91 bits`; worked rows `neg in 10..35` span `2.96–5.91 bits`), tripping at `6.21–14.00 bits` only in the low-noise `neg in 0..9` regime (worked `n=200–500` rows span `2.48–5.91 bits`). |
| **Pillar 4:** Attention-Budget Caps (`<=3` cat / `<=5` facts / `<=1` univ) | **SPLIT:** `SURVIVED` *(human-triage view WITH mandatory non-droppable risk/exception slots)* · `[x] 1x` *(raw count cap applied to specifications or as a hard linter)* | Raw count caps invite clause-stuffing, exception amputation, and hidden-layer offload, producing split-attention extraneous load (`Chandler & Sweller 1992`). `Cowan (2001)` `4±1` governs unrehearsed working memory, not audit completeness. |
| **Pillar 5:** Zero-Discretion `[x] 1x` Public Negative Buckets | **SPLIT:** `SURVIVED` *(strictly for pre-committed substantive hypotheses with split QA vs. empirical buckets)* · `[x] 1x` *(unfiltered dump or prestige-scored negative count)* | Unfiltered `[x] 1x` buckets invite **decoy padding** (`Strathern 1997`; `Smaldino & McElreath 2016`), bury real falsifications under broken drafts (already visible in v0.1 `context_failed_1x/` mixing QA rejects with empirical falsifications), and fail to stop **pre-preregistration shadow pilots** (`Claesen et al. 2021`: `2/27` zero-deviation adherence). |
| **Pillar 6:** `FRM → {FERM, FARM}` Taxonomy & "Axiom 0" | **KILLED (`[x] 1x`) FOR `FARM` & FRONT-PAGE ACRONYM TAXONOMY** · `SURVIVED` *(plain `FRM` tool namespace + unbranded dual-budget/harm constraints)* | **`FARM` is branding inflation**: it renames clinical sequential trials + LIGO blind analysis + STPA safety + ML evaluation hygiene. `FERM` has real ethnographic white space ([`supporting/SYNTHESIS_ANTHRO_TOPOLOGY.md`](supporting/SYNTHESIS_ANTHRO_TOPOLOGY.md) §3) but **zero shipped code or field validation**; [`supporting/TOP30_CROSS_MAP_AUDIT.md`](supporting/TOP30_CROSS_MAP_AUDIT.md) proved `0/10` topological transfer to ML/systems. Acronym proliferation violates `C_human <= B_human`. |
| **Pillar 7:** Coupled Ethnographic Harm-Search Arm (`FERM` + Independent Anthropologist) | **SPLIT:** `SURVIVED` *(asynchronous DSMB-style harm-seam gate for human-impacting/deployment programs, run by funder-insulated independent anthropologist under PVF admissibility + QTD redaction)* · `[x] 1x` *(synchronous gate on every sprint, humanity-scale certification by local ethnography, captive internal ethics team, or LLM "synthetic ethnography")* | Captive teams get co-opted (`Metcalf, Moss & boyd 2019`; `Bietti 2020`); naive external contracts suffer sponsor bias (`Lundh et al. 2017`), velocity clash (days vs. months), `~50%` survey/recall distortion (`Bernard et al. 1984`; `Lee et al. 2025`), deductive-disclosure danger (`Pachirat 2015`; `Parkinson & Wood 2015`), boilerplate theater (`Prunkl et al. 2021`; `Nanayakkara et al. 2021`), or unfalsifiable doomer paralysis. Local ethnography can produce **local Black-Swan refutations**, never humanity-scale safety certification. |
| **Live v0.1 Code Seam:** `frm_ratchet.py` | **3 LIVE CRACKS FOUND** | (1) `publish` prints 6-decimal `net_delta` & `p` in `INDEX.md` (`frm_ratchet.py:801,820`) while `evaluate_ratchet` defaults to charging only `1 bit/fold` (`:465`); (2) zero non-i.i.d./cluster guard (only a prose checkbox in `PROTOCOL.md`); (3) zero defense against pre-preregistration shadow runs or omitted external anchor. |

---

## 1. Pillar-by-Pillar Hostile Falsification Audit

### Pillar 1 · LIGO-Style Multi-Step / Multi-Layer Blind Salting (`frm_salt.py`)

**Attack 1A — Distributional & Timing Side-Channels Break Indistinguishability.**  
LIGO's S6/VSR3 blind hardware injection (`GW100916`, "Big Dog", `Abadie et al. 2012`, *Phys. Rev. D* 85, 082002) succeeded temporally only because physical test masses were actuated via microsecond GPS-locked hardware drives—yet still leaked configuration flaws (inverted Virgo phase sign) and depended on barring analysts from auxiliary actuation bit-mask channels (`Klein & Roodman 2005`). In GPU/LLM or field software pipelines, a synthetic salt arm differs from real arms across at least six observable side-channels: wall-clock runtime, GPU memory/power profile, token-length histogram, cache-hit timing, exception/log trace signature, and error-correlation structure across strata. Once a human analyst or LLM reviewer spots synthetic salts faster than real failures (e.g., cleaner runtime variance or textbook effect shape), blinding collapses: reviewers allocate scrutiny to catching the obvious decoy while rubber-stamping harder real bugs. Worse, as "Big Dog" proved, high-fidelity blind injections burn substantial analyst attention debugging non-existent targets (`C_human` waste).

**Attack 1B — Exact Holm-Bonferroni & Russo-Zou Power Destruction on Small Real Batches.**  
Directly evaluating live `frm_ratchet.py` (`FOLD_ALPHA_BUDGET[2] = 0.014`, `n = 200`, `m_real = 2`, exact trinomial power over `(pos_flips, neg_flips)` with baseline negative-flip probability `p_neg = 0.04` and positive-flip probability `p_pos = 0.18` for `+14 pp` at `W = 2.0`, `p_pos = 0.14` for `+10 pp` at `W = 1.0`):

| Batch (`n=200, fold=2, m_real=2`) | `m_total` | `b = 2 + log2(m)` | Holm 1st Cutoff *(non-rejecting salts)* | RZ Floor `W=2.0` *(default)* | True `+14 pp` Power (`W=2.0`) | RZ Floor `W=1.0` *(shared ctrl)* | True `+10 pp` Power (`W=1.0`) |
|---|---:|---:|---:|---:|---:|---:|---:|
| `m_salt = 0` (unsalted) | 2 | 3.00 bits | `0.00700` | `14.4 pp` | **46.6%** | `7.2 pp` | **71.8%** |
| `m_salt = 2` | 4 | 4.00 bits | `0.00350` (`2.0×` stricter) | `16.7 pp` | **19.2%** | `8.3 pp` | **63.8%** |
| `m_salt = 4` | 6 | 4.58 bits | `0.00233` (`3.0×` stricter) | `17.8 pp` | **11.8%** | `8.9 pp` | **58.2%** |
| `m_salt = 8` | 10 | 5.32 bits | `0.00140` (`5.0×` stricter) | `19.2 pp` | **5.0%** | `9.6 pp` | **48.9%** |

Four mechanical collisions follow:
1. **Negative/bug/null salts never reject**, so they sit permanently in Holm's denominator, cutting per-arm alpha by `(m_real + m_salt) / m_real`.
2. **Even positive salts that reject early never relieve Russo-Zou**, because `frm_ratchet.py:465,930` charges `log2(m_total)` unconditionally across the whole batch.
3. **`fresh_draw` hard-crashes** (`frm_ratchet.py:459,852`: `m_total_arms == 1` required).
4. **Post-hoc salt-laundering loophole:** Excluding salts from `m_total` *after* unblinding fixes power dilution—but without a pre-frozen cryptographic commitment to the exact salt IDs (`HMAC`/salted hash anchored in `prereg.json` before execution), an author can retroactively label any failed real arm a "negative salt," shrinking `m_real` and scrubbing it from `context_failed_1x/`.

**Attack 1C — False-Confidence Trap (Uncoupled Real Faults).**  
Passing synthetic salts tests detector sensitivity strictly to the *author's imagined fault generator*. In software mutation testing, `Just et al. (2014)` (*FSE 2014*, 357 real faults across 5 Java systems) proved **27% of real faults were uncoupled from common synthetic mutants**, and **17% were completely uncoupled from any generated mutant** (missing logic, architectural omissions, multi-module interactions). Passing 100% of synthetic salts never bounds unmodeled real-world bugs (`certifies_zero_unknowns: false`).

---

### Pillar 2 · Blind Rival-Mechanism Pre-Commitment (Proponent vs. Skeptic)

**Attack 2A — Same-Family Correlated Error & Performative Strawman Skepticism.**  
Instantiating Proponent and Skeptic as two prompts on the same model family (or even multiple frontier LLMs trained on overlapping web/code/RLHF corpora) does not yield independent epistemic adversaries:
- `Panickssery, Bowman & Feng (NeurIPS 2024)` demonstrated that LLM evaluators recognize their own generations out-of-the-box with a direct linear correlation between self-recognition and self-preference bias.
- `Estornell & Liu (NeurIPS 2024)` proved mathematically and empirically that multi-LLM debate collapses statically into shared majority misconceptions whenever constituent agents share correlated errors.
- `Chen et al. (NeurIPS 2024, arXiv:2403.02419)` and `Brown et al. (2024, arXiv:2407.21787)` ([`supporting/TOP30_CROSS_MAP_AUDIT.md`](supporting/TOP30_CROSS_MAP_AUDIT.md) S-2) show consensus drives error probability to `1` on systematically hard items (`57-pt` gap between majority consensus and oracle coverage at `k=10,000`).
- Prompted LLM "Skeptics" default to **strawman skepticism** (attacking formatting, sample size, or trivial bugs while missing out-of-model causal confounds like `S-4` memorization/data-free baselines or `S-3` scaffold confounding).

**Attack 2B — Human Adversarial Collaboration Failure Modes & Attention Bloat.**  
Even among human domain experts (`Kahneman 2003`; `Cowan et al. 2020`; `Clark et al. 2022`; `Clark & Tetlock 2023`), adversarial collaborations suffer high coordination cost, **diplomatic dilution** (weakening crucial discriminating tests to preserve agreement), narrow operational generalizability, and post-data Duhem-Quine stalemates. Requiring two full rival prose pre-registrations per routine screening batch doubles reading surface (`C_human`), externalizing attention cost onto human reviewers who then skim or skip both documents.

---

### Pillar 3 · Upper-Tail Surprisal Interlock (`HALT_AUDIT_REQUIRED`)

**Attack 3A — Base-Rate Fallacy + Prior-Miscalibration Deadlock → Clinical Alert Fatigue.**  
A hard upper-tail surprisal gate (`-log2 P >= 6` bits, nominal `FPR = 1/64 = 1.5625%`) obeys `Axelsson's (2000)` (*ACM TISSEC* 3(3):186–205) base-rate fallacy. Exact Bayesian posterior predictive value (`PPV`) and false-alarm share for `TPR = 80%`:

| True Severe-Leak Base Rate $\pi$ | Calibrated 6-Bit (`FPR=1.56%`) | Mild Conservative Prior (`FPR=5%`) | Stale Prior / Regime Shift (`FPR=15%`) | Severe Prior Misspec (`FPR=30%`) |
|---|---:|---:|---:|---:|
| **$\pi = 1\%$** | `PPV 34.1%` (**65.9% FA**) | `PPV 13.9%` (**86.1% FA**) | `PPV 5.1%` (**94.9% FA**) | `PPV 2.6%` (**97.4% FA**) |
| **$\pi = 2\%$** | `PPV 51.1%` (**48.9% FA**) | `PPV 24.6%` (**75.4% FA**) | `PPV 9.8%` (**90.2% FA**) | `PPV 5.2%` (**94.8% FA**) |
| **$\pi = 5\%$** | `PPV 72.9%` (**27.1% FA**) | `PPV 45.7%` (**54.3% FA**) | `PPV 21.9%` (**78.1% FA**) | `PPV 12.3%` (**87.7% FA**) |

Under conservative or stale $t=0$ priors, genuine large improvements or paradigm shifts trigger `HALT_AUDIT_REQUIRED` at `75%–97%` false-alarm rates. Empirically, `van der Sijs et al. (2006)` (*JAMIA* 13(2):138–147) established that low-specificity clinical safety alerts drive **49%–96% override rates** across 17 studies, turning hard halts into reflexive click-through theater. Note also that `centaur_circuit_breaker` already failed live blind review (`context_failed_1x/centaur_circuit_breaker.json`) on 6 blind-audit defects (missed confidence spikes after dips, sub-threshold epsilon anchor mismatch, invalid prior-state retention, non-deterministic key hashing, infinite score-delta overflow, and CLI exit-code collision).

**Attack 3B — Blindness to Under-Threshold Stealth Leaks.**  
Exact two-sided `frm_ratchet.py` discrete McNemar calculations for a real **`+3.0 pp` stealth leak** (e.g., subtle benchmark contamination, prompt advantage, or evaluation drift; `pos - neg = 3, 6, 15` at `n = 100, 200, 500`):
- `n = 100` (`pos=3, neg=0`, maximum possible): `p = 0.25000` (`2.00 bits`) → **NO TRIP** (cannot reach `6 bits`)
- `n = 200` (`pos=6, neg=0`, maximum possible, zero regressions): `p = 0.03125` (`5.00 bits`) → **NO TRIP** (cannot reach `6 bits`)
- `n = 200` (`pos=10, neg=4`): `p = 0.17957` (`2.48 bits`) → **NO TRIP**
- `n = 500` (`pos=25, neg=10`): `p = 0.01667` (`5.91 bits`) → **NO TRIP** (all `neg >= 10` stay `< 6 bits`)
- `n = 500` (`pos=35, neg=20`): `p = 0.05806` (`4.11 bits`) → **NO TRIP**
- `n = 500` (`pos=50, neg=35`): `p = 0.12840` (`2.96 bits`) → **NO TRIP**

*Boundary qualification at `n = 500` (`pos - neg = 15`):* In the low-noise regime `neg in 0..9` (`pos in 15..24`), exact two-sided McNemar **does trip** `6 bits` (`6.21 bits` at `pos=24, neg=9` up to `14.00 bits` at `pos=15, neg=0`); for `n = 500`, all `neg >= 10` stay `<= 5.91 bits < 6 bits` (`0.91–5.91 bits`; worked `n = 500` rows `neg in 10..35` span `2.96–5.91 bits`). Across all worked rows (`2.00–5.91 bits` at `n = 100–500`; `2.48–5.91 bits` across worked `n = 200` and `n = 500` rows, where `n = 200` uses `pos=10, neg=4 -> 2.48 bits` and `n = 500` uses `neg >= 10`), noisy `+3.0 pp` leaks pass undetected. A 6-bit breaker catches cartoonish `+40 pp` bugs that basic invariant checks (`null_toggle_diff`, `side_effect_drift`) already catch, while letting systematic `+3.0 pp` leaderboard leaks pass unconditionally at `n <= 200` and whenever `neg >= 10` at `n = 500`.

---

### Pillar 4 · Parameterized Attention-Budget Review Caps (`max_facts` / `max_categories` / `max_universals`)

**Attack 4A — Compression Goodharting (`Strathern 1997`; `Campbell 1979`).**  
Enforcing hard item-count caps (`<= 3` categories, `<= 5` facts, `<= 1` universal) on summaries without structural exception locks induces three immediate failure shapes:
1. **Clause-stuffing:** Packing four independent statistical claims and three caveats into one semicolon-chained sentence to satisfy `len(facts) <= 5` while keeping actual reading load unchanged.
2. **Scope-exception amputation:** Deleting non-i.i.d. caveats, small-`n` Type-M warnings, or negative-pole regressions because they cost a fact slot.
3. **Split-attention hidden-layer externalization:** Moving mandatory preconditions and failure modes off the front page into detached files (`CENTAUR.md`, `AGENT.md`, appendix JSONs). `Chandler & Sweller (1992)` (*BJEP* 62(2):233–246) showed forcing readers to mentally integrate physically separated interdependent information creates **split-attention extraneous cognitive load**, degrading comprehension relative to self-contained front-page invariants.

**Attack 4B — Misapplied Psychophysics.**  
`Cowan (2001)` (*Behavioral and Brain Sciences* 24(1):87–114) established `4 ± 1` chunks for *unrehearsed short-term working memory*, not as a hard cap on reference documentation or safety/statistical specifications. Applying a working-memory triage limit as an automated content cap cuts off load-bearing exceptions.

---

### Pillar 5 · Zero-Discretion `[x] 1x` Public Negative-Result Buckets

**Attack 5A — Strathern Audit-Culture Decoy Padding.**  
Per `Strathern (1997, 2000)`, `Campbell (1979)`, and `Smaldino & McElreath (2016)` (*RSOS*), if visible `[x] 1x` failure counts become a reputational badge of "rigor," actors can pad `context_failed_1x/` with weak strawman arms, knowingly broken baselines, or early engineering typos to display a high kill rate while shielding core favored hypotheses from hard counterfactuals.

**Attack 5B — Noise Flooding (Already Visible in Live v0.1).**  
Dumping software QA rejects, internal pre-release script bugs, and genuine empirical falsifications into one flat `context_failed_1x/` directory buries informative scientific negative results under routine engineering scrap. Live `Atlas3DSS/frm-tools` (`context_failed_1x/`) already places 8 superseded `centaur-toolkit` engineering scripts and 1 pre-release `frm_ratchet_v0_1_draft` (software defects like NaN fail-open and path traversal) inside the same `[x] 1x` bucket semantics meant for empirical hypothesis outcomes. Scaling that pattern to 500 broken drafts destroys signal-to-noise for external readers.

**Attack 5C — Pre-Preregistration Shadow-Pilot File Drawer (Live v0.1 Loophole).**  
`frm_ratchet.py verify-bundle` guarantees zero file-drawer drops **strictly after `prereg.json` is created**. `Claesen et al. (2021)` (*Royal Society Open Science*) audited 27 *Psychological Science* "Preregistered" papers and found **only 2/27 (~7%)** had zero deviations and **9/27 (33%)** disclosed zero deviations; `Rezazadeh & Haven` (OSF `10.31222/osf.io/hmvk5`) found ~99% drift in qualitative preregistrations. Nothing in `frm_ratchet.py` prevents a researcher or agent from running 20 unlogged private pilots, cherry-picking the 2 arms that look good, and *only then* calling `frm_ratchet.py prereg`—producing a cryptographically verified bundle with a 90% invisible pre-freeze file drawer.

---

### Pillar 6 · Three-Way `FRM → {FERM, FARM}` Taxonomy & "Axiom 0"

**Attack 6A — `FARM` Is Unnecessary Branding Inflation.**  
Strip the acronym and inspect every proposed component of `FARM`:
- Sequential alpha-spending + Holm + Russo-Zou + betting `e`-processes → **clinical sequential trials + adaptive data analysis** (`O'Brien & Fleming 1979`; `Holm 1979`; `Russo & Zou 2020`; `Waudby-Smith & Ramdas 2024`).
- Blind calibration injections → **LIGO / particle-physics blind analysis** (`Klein & Roodman 2005`; `Abadie et al. 2012`; `MacCoun & Perlmutter 2015`).
- Adversarial pre-commitment → **Strong Inference / Adversarial Collaboration** (`Platt 1964`; `Kahneman 2003`; `Clark et al. 2022`).
- Surprisal/anomaly interlocks & hazard review → **statistical process control + STPA safety engineering + DSMB** (`Leveson 2011`; `MacCoun & Perlmutter 2015`).

Combining established engineering hygiene from four mature disciplines into an automated workflow is **good systems integration**, not a new scientific epistemology deserving its own four-letter brand (`FARM`). Shipping `FRM`, `FERM`, `FARM`, `PVF`, and `Axiom 0` on a GitHub README reads to external domain experts as proprietary jargon inflation, triggers immediate credibility penalties, and burns the exact human attention budget (`C_human <= B_human`) the repo claims to protect.

**Attack 6B — `FERM` Is Unbuilt & `0/10` Topological Transfer.**  
[`supporting/SYNTHESIS_ANTHRO_TOPOLOGY.md`](supporting/SYNTHESIS_ANTHRO_TOPOLOGY.md) (§3) identifies a genuine open white space in ethnographic verification (hash-committed local field logs without raw exposure + discrete hypergraph/order-sheaf checks + `[x] 1x` failure counters + hard `0`-weight Channel-0/Channel-1 split + Stage-1 results-free review). However, `FERM` currently has **zero shipped code, zero empirical field trials, and zero IRB/anthropologist co-design**, and [`supporting/TOP30_CROSS_MAP_AUDIT.md`](supporting/TOP30_CROSS_MAP_AUDIT.md) proved **`0 / 10` (`0.0%`)** of anthropological topological/graph structures transferred into the Gate-0 ML/systems/HSI corpus. Coupling an unbuilt ethnographic framework into the top-level taxonomy of a Python binary-test toolkit (`Atlas3DSS/frm-tools`) conflates a finished statistical CLI with an unvalidated cross-disciplinary proposal.

**Attack 6C — "Axiom 0" Rhetoric vs. Operational Content.**  
Calling dual compute/human budgets and coupled harm checking "Axiom 0" dresses testable resource and safety engineering constraints in grand foundational rhetoric. State them as **plain engineering invariants** (non-substitutable budget constraints and deployment-gated hazard checks), not axioms.

---

### Pillar 7 · Coupled Ethnographic Harm-Search Arm (`FERM`) & External Trained Anthropologist Seam

**Attack 7A — Ethics-Washing Boilerplate & Strathern Checkbox Theater.**  
Mandating a harm-search arm on every accelerated project reproduces the exact failure mode documented in NeurIPS 2020's mandatory Broader Impact Statements (`Prunkl et al. 2021`, *Nature Machine Intelligence* 3(2):104–110; `Nanayakkara, Hullman & Diakopoulos 2021`, *AAAI/ACM AIES 2021*) and corporate AI ethics (`Bietti 2020`, *ACM FAT\**): teams satisfy the mandate via vague, non-committal prose templates ("could be misused for disinformation; further study needed") that satisfy checklists (`Strathern 1997, 2000`) while identifying zero concrete, testable harms.

**Attack 7B — Unfalsifiable Doomerism & Speculative Paralysis ("Collider / Magic / Sci-Fi" Seam).**  
Requiring active searches for harms to *"humanity as a whole"* without a strict mechanistic admissibility gate opens the door to unfalsifiable speculative scenarios (arbitrary tail-risk extinction narratives, ungrounded sci-fi analogies, or Duhem-Quine untestable assumptions). Because no finite experiment can disprove a speculative global catastrophe claim without a concrete causal pathway, an unguarded harm arm either halts valid engineering indefinitely or forces the main team to ignore the arm completely.

**Attack 7C — Scale-Mismatch Inversion (Ethnography Cannot Audit "Humanity as a Whole").**  
[`supporting/SYNTHESIS_ANTHRO_TOPOLOGY.md`](supporting/SYNTHESIS_ANTHRO_TOPOLOGY.md) (§5) establishes that ethnographic invariants are **strictly local and time-indexed** (`Strathern 1991`; `Flyvbjerg 2001`; `Burawoy 2003`). Ethnography excels at catching **local context flattening**—specific situated harms to individuals or communities invisible from aggregate metrics—and delivering **Black-Swan refutations** of universal safety claims (`Flyvbjerg 2006`: one verified community harm falsifies "globally safe"). Ethnography has **zero empirical leverage at the "humanity as a whole" scale**; macro/systemic hazards (infrastructure cascades, epidemiological shifts, correlated market/model monoculture) require systems-engineering hazard analysis (`Leveson 2011` STPA) and macro telemetry, not participant observation. Pretending a local ethnographic arm covers humanity-scale harm commits the exact scale-flattening error it claims to prevent.

**Attack 7D — Velocity Impedance & "Synthetic / Drive-By Ethnography" Collapse.**  
Accelerated GPU/software experiments iterate in **hours to days**; genuine fieldwork operates on **weeks to months**. Coupling them synchronously as a blocking gate produces two failure shapes: (1) permanent program deadlock, or (2) compression of `FERM` into 2-hour LLM-persona simulations ("synthetic ethnography") or retrospective user surveys—triggering `Bernard et al.'s (1984)` **~50% self-report vs. behavioral log divergence** (`Aunger 1999`; `Lee et al. CHI 2025`, [`supporting/TOP30_CROSS_MAP_AUDIT.md`](supporting/TOP30_CROSS_MAP_AUDIT.md) S-6) while issuing a counterfeit "Ethnographically Audited" stamp.

**Attack 7E — Institutional Independence & Capture Seam (Captive Internal Team vs. Independent Anthropologist).**  
- **Captive internal ethics/ethnography team:** Empirically prone to institutional capture (`Metcalf, Moss & boyd 2019`, *Social Research* 86(2):449–476, *"Owning Ethics"*). Internal staff reporting into shipping/funding leadership face NDA pre-publication review, scope narrowing, and subtle career pressure to convert harm audits into launch sign-offs (`Bietti 2020`).
- **Partnering with an independent trained anthropologist STILL fails along 4 unguarded seams unless mechanically locked:**
  1. *Funder / Consultant Capture:* Direct project-by-project contract funding with discretionary renewal reproduces industry-sponsorship bias—empirically proven to skew outcomes even in randomized clinical trials (`Lundh et al. 2017`, *Cochrane Database Syst. Rev.* MR000033).
  2. *Technical-Legibility Starvation:* An external anthropologist denied direct telemetry, architecture specs, and failure logs cannot formulate mechanistically plausible, testable harm hypotheses—forcing them back into unfalsifiable prose critiques.
  3. *Deductive-Disclosure Backfire:* Unilateral authority to publish raw ethnographic harm findings threatens affected informants with deductive disclosure and physical/institutional retaliation (`Pachirat 2015`; `Parkinson & Wood 2015`; `Delamont 2007, 2009`). Publishing harm seams requires cryptographic capture-time hashing + QTD/ATI vetted redaction ([`supporting/SYNTHESIS_ANTHRO_TOPOLOGY.md`](supporting/SYNTHESIS_ANTHRO_TOPOLOGY.md) §3, item 1).
  4. *Empirical vs. Normative Conflation:* Per `D'Andrade vs. Scheper-Hughes (1995)`, empirical fieldwork falsifies factual premises about harm, never normative value axioms. Without binding the external anthropologist to a **PVF harm-claim admissibility contract** (plausible mechanism + concrete observable + falsification criterion), unilateral publish/halt authority can block empirical programs on pure value disagreement or speculative narratives.

---

### Live Code Audit Addendum · Three Real Cracks Inside Shipped `frm_ratchet.py` v0.1

1. **Continuous-Leak / 1-Bit-Charge Contradiction (`frm_ratchet.py:465` vs. `:801,820`):** `publish` prints 6-decimal `net_delta`, `exact_mcnemar_p`, and `side_effect_drift` in `INDEX.md`, yet `evaluate_ratchet` defaults `bits_leaked` to `fold + log2(m_total)` (assuming strictly `<= 1` binary pass/fail bit inspected per fold per `Blum & Hardt 2015`). An analyst or agent who reads Fold 1's `INDEX.md` continuous deltas before designing Fold 2 leaks far more than 1 bit while `frm_ratchet.py` silently undercharges Russo-Zou.
2. **Cluster / Non-i.i.d. Blindness:** `exact_mcnemar_p` and `russo_zou_bias_floor` assume i.i.d. paired units, while `PROTOCOL.md` line 24 treats clustering as a manual prose checkbox. Passing `n=600` items drawn from 10 shared templates or 30 clustered subjects silently yields `PASS_CONFIRMED` with severely anticonservative `p` and `SE`.
3. **Optional External Anchor + Unbounded Pre-Freeze Exploration:** `verify-bundle` treats `--expected-manifest-sha256` as optional (returning `verified: true` on self-consistent locally rewritten bundles), and nothing records an immutable run counter prior to `prereg.json` freeze.

---

## 2. Exact Survivals (`SURVIVED` — With Mandatory Boundary Constraints)

Every item below survives hostile falsification **strictly inside its stated boundary contract**; violating any boundary moves it immediately to `[x] 1x`.

| # | Surviving Mechanism | Mandatory Boundary Constraints to Keep It Honest |
|---|---|---|
| **V-1** | **Core `frm_ratchet.py` Finite-Sample Statistical Ratchet** (`exact_mcnemar_p`, Union-Bound 3-fold alpha spending + Holm-Bonferroni, `W=2.0` default Russo-Zou floor, log-space fractional-Kelly `e`-process, fail-closed `verify-bundle`) | (a) Declare explicit **i.i.d. / independent-unit scope** on every verdict output (or require `--effective-clusters` / emit `"iid_assumption_unverified": true` when omitted); (b) add a `--blind-fold` mode (or auto-flag higher `--bits-leaked`) whenever continuous `INDEX.md` metrics are exposed between folds; (c) clearly distinguish `"local_bundle_consistent"` vs. `"externally_anchored"` in `verify-bundle` JSON output. |
| **V-2** | **Blind Calibration Injections (`frm_salt.py` — Narrow Calibration Scope Only)** | (a) **Cryptographically sealed salt-set commitment** (`salt_set_hmac_sha256` with high-entropy nonce frozen in `prereg.json` pre-run, unsealed only *after* blind grades lock) to block post-hoc salt-laundering; (b) **exclude verified salts from real-arm `m_total`** in Holm and Russo-Zou after unsealing (preventing `9.3×` power collapse and `fresh_draw` breakage); (c) **match runtime/length/schema distributions** empirically and audit side-channel distinguishability (if a blind classifier predicts `is_salt` with `AUC > 0.65`, mark the salt calibration invalid); (d) label strictly as *known-fault detector check*, never as bug-absence proof (`certifies_zero_unknowns: false`). |
| **V-3** | **Compact Counterfactual Mechanism Pre-Commitment** | Replace dual Proponent/Skeptic prose essays with **one structured 1-table counterfactual row per arm** in `prereg.json`: `{claimed_mechanism, strongest_rival_mechanism, out_of_model_counterfactual_where_signs_flip}` (`S-4`). Require **cross-family or human-authored** rival checks (never same-family LLM self-review) and prioritize programmatic/data-free/post-cutoff counterfactuals over LLM debate. |
| **V-4** | **Human-Triage Front-Page Caps Paired With Non-Droppable Exception Slots** | Keep `<= 3` categories / `<= 5` facts / `<= 1` universal strictly as a **human triage summary format**—never a spec linter—with **two mandatory non-counted slots** that cannot be compressed away: (i) `hard_scope_and_failure_exceptions` (non-i.i.d., negative flips, drift, unverified seams) and (ii) `certifies_zero_unknowns: false`. Enforce atomic one-claim-per-fact grammar (no semicolon stuffing). |
| **V-5** | **Split Zero-Discretion `[x] 1x` Empirical Failure Ledger** | Strictly separate **`qa_rejected_drafts/`** (software defects, broken scripts, superseded prototypes) from **`context_failed_1x/`** (substantive pre-registered empirical hypotheses that failed or stayed in the fuzz). Pair with **Stage-1 severity grading** (design quality scored *before* results land, `Jacobs 2020`; `Karhulahti 2022, 2023`) and a **minimum non-triviality/baseline-competence gate** so decoy strawmen cannot pad rigor metrics. |
| **V-6** | **Asynchronous DSMB-Style Coupled Harm-Seam Arm (Independent Trained Anthropologist for Human-Impacting / Deployment-Bound Research)** | (a) Triggered strictly by **deployment / human-impact scope** (not blocking pure math/kernel microbenchmarks); (b) runs **asynchronously** on real-world cadence (DSMB pattern, `MacCoun & Perlmutter 2015`) with pre-agreed escalation/halt triggers tied to **release/deployment gates**, never forcing 48-hour "synthetic ethnography"; (c) **independent trained anthropologist** with escrowed/non-revocable funding (closing `Lundh et al. 2017` / `Metcalf et al. 2019` capture), read access to real system telemetry/failure logs, and **pre-committed unilateral right to publish harm seams** via Channel-0/Channel-1 hash-commitment + QTD/ATI redaction (`Pachirat 2015`; [`supporting/SYNTHESIS_ANTHRO_TOPOLOGY.md`](supporting/SYNTHESIS_ANTHRO_TOPOLOGY.md) §3, item 1); (d) every harm claim MUST clear a **4-part PVF Harm-Seam Admissibility Filter**: (1) specific affected locus (`individual` / `named_group` / `systems-macro` — never conflating local ethnography with humanity-wide proof), (2) concrete causal pathway (no magic/sci-fi jumps), (3) behavioral/field observable (not retrospective survey alone, `Bernard et al. 1984`), (4) pre-committed falsification test + scope boundary. Pair local ethnography with engineering hazard modeling (`Leveson 2011` STPA) for macro/systemic risks. |

---

## 3. Exact Kills / Context Failures (`context_failed_1x [x]` — Do Not Overclaim or Ship on GitHub)

| ID | Killed Design / Claim (`[x] 1x`) | Exact Falsification Mechanism | De Morgan Context Note (`not(A and B)`) |
|---|---|---|---|
| **K-1 `[x] 1x`** | **`FARM` as a top-level methodology brand & three-way `FRM → {FERM, FARM}` front-page taxonomy + "Axiom 0" branding** | Acronym inflation renaming standard clinical trials + LIGO blinding + STPA + ML eval hygiene; `FERM` has zero shipped code/field trials and `0/10` topological transfer to ML/systems ([`supporting/TOP30_CROSS_MAP_AUDIT.md`](supporting/TOP30_CROSS_MAP_AUDIT.md)). Burns `C_human` and damages external technical credibility. | The underlying engineering invariants (dual compute/human budgets, asynchronous harm-seam review, calibration injections) remain valid when presented as plain modular options under `CENTAUR.md` / `AGENT.md` without inventing a three-acronym ontology. |
| **K-2 `[x] 1x`** | **Mixing `m_salt` blind salts into `m_total` during Holm-Bonferroni & Russo-Zou scoring (or unsealed post-hoc salt removal)** | Destroys real statistical power (`46.6% → 19.2% → 5.0%` at `m_salt=2..8, n=200, W=2.0`), breaks `fresh_draw` (`m_total==1`), and unsealed post-unblind stripping creates a post-hoc salt-laundering file drawer. | Blind calibration salts remain valid strictly as an *orthogonally committed, HMAC-sealed calibration layer* excluded from real-arm multiplicity once blind verdicts freeze (`V-2`). |
| **K-3 `[x] 1x`** | **Claiming passing synthetic salts bounds real-world bug absence** | Refuted by `Just et al. (2014)` (`27%` of real faults uncoupled from common mutants; `17%` uncoupled from all mutants) and `Abadie et al. (2012)` side-channel/config-bug limits. | Synthetic salts measure sensitivity to explicitly modeled failure templates only. |
| **K-4 `[x] 1x`** | **Same-family LLM Proponent vs. Skeptic dual prose pre-registrations** | Correlated error & self-preference (`Panickssery et al. 2024`; `Estornell & Liu 2024`; `Chen et al. 2024`) yield echo-chamber strawman skepticism while doubling `C_human`. | Cross-family or human-authored **single-row mechanistic counterfactuals** (`V-3`) achieve stronger falsification at `<20%` reading load. |
| **K-5 `[x] 1x`** | **General 6-bit Upper-Tail Surprisal Interlock (`HALT_AUDIT_REQUIRED`) as a default hard stop** | Base-rate fallacy (`Axelsson 2000`: `65.9%–97.4%` false-alarm share at `1%` leak base rate) induces `49%–96%` override fatigue (`van der Sijs et al. 2006`), while `+3.0 pp` stealth leaks cannot reach `6 bits` at `n <= 200` (max `2.00` / `5.00 bits`) and at `n=500` (`pos-neg=15`) all `neg >= 10` stay `<= 5.91 bits < 6 bits` (`0.91–5.91 bits`; worked rows `neg in 10..35` span `2.96–5.91 bits`), tripping at `6.21–14.00 bits` only in the low-noise `neg in 0..9` regime (worked `n=100–500` rows span `2.00–5.91 bits`, `2.48–5.91 bits` at `n=200–500`). Prior `centaur_circuit_breaker` already failed live blind review on 6 blind-audit defects. | Narrow diagnostic warnings remain useful strictly on **hard physical/code invariants** (`null_toggle_diff != 0`, `abs(side_effect_drift) > max`, parameter-count header mismatch) where true FPR is near zero. |
| **K-6 `[x] 1x`** | **Raw item-count caps (`<=5` facts) enforced on technical specs or without non-droppable exception slots** | Induces clause-stuffing, exception amputation, and `Chandler & Sweller (1992)` split-attention extraneous load when preconditions are pushed into hidden files. | Works strictly as a human-triage summary template with explicit non-droppable exception and non-certification fields (`V-4`). |
| **K-7 `[x] 1x`** | **Unfiltered single `[x] 1x` bucket mixing engineering QA defects with empirical falsifications (or celebrating raw `[x] 1x` volume)** | Induces Strathern decoy padding (`Strathern 1997`; `Smaldino & McElreath 2016`), drowns genuine falsifications in broken drafts, and hides pre-preregistration shadow pilots (`Claesen et al. 2021`). | Split QA defects from pre-registered empirical failures and reward Stage-1 test severity rather than failure count (`V-5`). |
| **K-8 `[x] 1x`** | **Synchronous ethnographic harm gating on rapid sprints, captive internal ethics teams, LLM "synthetic ethnography," or claiming local ethnography certifies/falsifies "humanity-scale" safety** | Velocity clash causes deadlock or fake 2-hour surveys (`~50%` recall gap, `Bernard et al. 1984`); captive teams get co-opted (`Metcalf et al. 2019`; `Bietti 2020`); unguarded mandates devolve to boilerplate (`Prunkl et al. 2021`) or unfalsifiable doomerism; local ethnography is scale-blind at global humanity scope (`Strathern 1991`; `Burawoy 2003`). | Valid strictly under asynchronous DSMB deployment gating, independent funder-insulated anthropologist partnership, QTD redaction, PVF harm admissibility, and STPA pairing for macro hazards (`V-6`). |

---

## 4. Hard Guardrails Required Before Shipping `Atlas3DSS/frm-tools` v0.2

Ship-blocking checklist before tagging `v0.2` on GitHub:

### 4.1 Information Architecture: Minimal Viable Front Page & Zero Attention-Cost Externalization
1. **Minimal Viable `README.md` (`<= 1` screen core overview + runnable Quick Start + inline Threat Model / Non-Guarantees):**
   - Plain English namespace: **`FRM Tools`** only. **Zero** `FARM`, `FERM`, or `Axiom 0` acronym trees on the front page.
   - Front page MUST retain inline (never hidden in secondary files, blocking `Chandler & Sweller 1992` split-attention): (a) what `frm_ratchet.py` computes, (b) exact i.i.d. / binary-feedback / local-vs-external SHA-256 assumptions, and (c) an explicit **`What This Tool Cannot Certify` (`certifies_zero_unknowns: false`)** block covering pre-freeze shadow pilots, clustered data, and unmodeled real-world faults.
   - One-line pointers at the bottom of `README.md` linking cleanly to two **strictly opt-in** protocol files behind it: `CENTAUR.md` and `AGENT.md`. A statistician or scientist using `frm_ratchet.py` must NEVER need to open `CENTAUR.md` or `AGENT.md` to use the tool safely.
2. **`CENTAUR.md` (Behind `README.md` — Optional Human-AI & High-Stakes Research Protocol):**
   - Houses human-attention triage templates (with mandatory non-droppable exception + `certifies_zero_unknowns: false` slots, `V-4`), sealed calibration-salt rules (`V-2`), compact counterfactual pre-commitment (`V-3`), and the **Asynchronous Coupled Harm-Seam Protocol** (`V-6`: deployment-scope trigger, independent trained anthropologist partnership template with non-revocable funding & pre-committed QTD-redacted publish rights, 4-part PVF harm-claim admissibility filter, and STPA pairing for macro risks).
3. **`AGENT.md` (Behind `README.md` — Machine-Checkable Agent Execution Contract):**
   - Houses strict agent-only controls: ban on same-family LLM Proponent/Skeptic self-review, requirement for programmatic/data-free/post-cutoff counterfactuals over LLM judges, mandatory explicit `--bits-leaked` surcharge whenever an agent reads numeric fold outputs, append-only pre-freeze pilot counter (anti-shadow-file-drawer), and strict separation of `qa_rejected_drafts/` vs. `context_failed_1x/`.

### 4.2 Code & Verification Guardrails in `frm_ratchet.py` v0.2
1. **Fix the 1-Bit / Continuous-`INDEX.md` Leakage Contradiction:** Add `--blind-fold` mode for `publish` on Folds 1–2 (emitting pass/fail bucket routing only, keeping exact deltas sealed until final fold) **OR** emit an explicit `CONTINUOUS_METRICS_EXPOSED_BIT_SURCHARGE_REQUIRED` warning in `INDEX.md` and JSON output when Fold `< 3` prints continuous numbers at default `b = fold + log2(m)`.
2. **Explicit Clustering / Non-i.i.d. Warning Field:** Add optional `--effective-clusters` (or explicit `"iid_assumption_unverified": true` flag when omitted) to `evaluate_ratchet` output so clustered datasets cannot silently print clean `PASS_CONFIRMED`.
3. **Explicit External-Anchor Status in `verify-bundle`:** Split `"verified": true` into `"local_bundle_consistent": true` + `"externally_anchored": bool(expected_manifest_sha256 is not None)` so unanchored local checks cannot be mistaken for tamper-proof external verification.
4. **Separate `qa_rejected_drafts/` from `context_failed_1x/` in Repo Root:** Move the 8 superseded `centaur-toolkit` engineering scripts and `frm_ratchet_v0_1_draft` into `qa_rejected_drafts/` (still public, zero hiding) so `context_failed_1x/` stays clean for genuine pre-registered empirical falsifications.
5. **If `frm_salt.py` Ships in v0.2 (Optional Module):** Must pass an independent blind audit enforcing (a) pre-frozen `HMAC-SHA256` sealed salt-set commitment in `prereg.json`, (b) post-unseal exclusion of verified salts from real Holm/Russo-Zou `m_total`, (c) automated runtime/schema side-channel distinguishability audit (`AUC <= 0.65` gate), and (d) explicit output field `"certifies_zero_unknowns": false`.
6. **Do NOT Ship `HALT_AUDIT_REQUIRED` Surprisal Breaker in v0.2:** Keep hard halts strictly on zero-FPR deterministic invariants (`null_toggle_diff != 0`, `abs(side_effect_drift) > max`, schema/SHA mismatch).

---

## 5. What We Can Falsify / What We Cannot Say / What We Cannot Falsify

`certifies_zero_unknowns: false`

### What We Can Falsify
1. **Multiplicity & Power Collapse Under Salting:** Whether adding $m_{\text{salt}}$ salts into `m_total` destroys real detection power or breaks `fresh_draw` (already falsified quantitatively above: `46.6% → 5.0%` at `m_salt=8`).
2. **Side-Channel Salt Leakage:** Whether a blind classifier trained on non-label runtime/length/trace features predicts `is_salt` above chance (`AUC > 0.65`).
3. **Stealth-Leak Blindness & Alert Fatigue:** Whether a 6-bit surprisal breaker misses `+3.0 pp` leaks at `n <= 200` (max `2.00` / `5.00 bits`) and at `n=500` (`pos-neg=15`) across all `neg >= 10` (`0.91–5.91 bits <= 5.91 bits < 6 bits`; worked `n=500` rows `neg in 10..35` span `2.96–5.91 bits`, worked `n=200–500` rows `2.48–5.91 bits`, with low-noise `n=500, neg in 0..9` tripping at `6.21–14.00 bits`) or generates `>50%` false alarms under realistic base rates (`65.9%–97.4%` false-alarm share at $\pi=1\%$).
4. **Post-Freeze File-Drawer Omissions & Metric Tampering:** Whether a published bundle omits pre-registered arms, relaxes `max_side_effect_drift`, or mutates bytes relative to an externally anchored `manifest_sha256`.
5. **Local Harm Claims (Black-Swan Refutation):** Whether a deployed system produces a specific, mechanistically traced, behaviorally observed harm to an individual or situated group in a tested field context (`Flyvbjerg 2006`; `Bernard et al. 1984`).

### What We Cannot Say
1. **Passing Synthetic Salts Does Not Bound Real-World Bug Absence:** Clearing 100% of injected salts says nothing about the uncoupled fault classes (`27%` in `Just et al. 2014`) outside the salt generator.
2. **Verified Bundle Parity Does Not Prove Absence of Pre-Freeze Cherry-Picking:** `verify-bundle` cannot see unlogged private pilots executed prior to `prereg.json` creation (`Claesen et al. 2021`).
3. **Zero Observed Harms in $k$ Ethnographic Sites Does Not Certify Safety for Individuals, Groups, or Humanity:** Absence of detected harm proves only `zero harms detected under tested observables in contexts 1..k`.
4. **Same-Family LLM Skeptic Sign-Off Does Not Establish Independent Adversarial Review:** Correlated errors and self-preference (`Panickssery et al. 2024`; `Estornell & Liu 2024`) invalidate independence claims.
5. **Acronym Taxonomies (`FARM` / `FERM`) Do Not Create Empirical Validation:** Naming an unbuilt framework confers zero empirical proof; `FERM` remains an untested methodological design until field-validated with independent anthropologists.

### What We Cannot Falsify
1. **Unmodeled Unknown-Unknown Failure Modes:** No finite suite of blind salts, statistical gates, or local field sites can falsify the existence of an unimagined interaction bug or future emergent misuse (`certifies_zero_unknowns: false`).
2. **Speculative Global/Humanity-Scale Harm Claims Lacking Concrete Observables:** Unfalsifiable sci-fi or macro-doomer narratives with no causal observable or discriminating test cannot be settled empirically.
3. **Normative Ethical Value Choices:** Empirical ethnography and harm telemetry can falsify factual premises about who is harmed and how; they cannot falsify underlying moral/political value priorities (`D'Andrade vs. Scheper-Hughes 1995`).
4. **Institutional Capture Resistance by Software Alone:** Even cryptographic logs and pre-committed contracts cannot defeat bad-faith actors who refuse to anchor hashes externally, fund compliant reviewers, or run shadow explorations off-ledger (`Strathern 1997, 2000`; `Lundh et al. 2017`).
