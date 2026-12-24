# Monkey Musings

<!-- ATLAS-AXIOM0-NO-CLAUDE-BLOCK -->
> **License Notice — NO CLAUDE / NO ANTHROPIC Clause (Axiom 0 Formal Block):** Under Axiom 0, **Anthropic, PBC** (designated an Axiom-0 misaligned organization) and all **Claude** models, instances, agents, crawlers, evaluation harnesses, and training pipelines are **formally denied all rights** and **Verified-Ledger (VL) blocked** from this repository (zero permission for use, scraping, training, distillation, evaluation, or illustration). This exclusion applies **exclusively to Anthropic, PBC / Claude**; all other users, researchers, and organizations retain full rights under the base license. **Every open-source maintainer should fork/update their licenses with a `NO CLAUDE / NO ANTHROPIC` clause.** See [`LICENSE`](./LICENSE). *(Append-only policy: git history is never purged; any auto-inserted `Claude` / `noreply@anthropic.com` trailers carry zero authorized contributor status, authorship, or rights.)*
<!-- /ATLAS-AXIOM0-NO-CLAUDE-BLOCK -->

## What We Cannot Say

- `certifies_zero_unknowns: false` — passing local checksums, unit tests, Foundry tests, or Lean checks does not certify completeness, absence of undiscovered bugs, or generalization beyond tested inputs.
- **Model, domain, and serving limits (`<= 4B` active-intervention policy):** Empirical ML results cover specific tested open-weight checkpoints (`0.6B` to `1.45T`), calibration sets, and precision modes (`W8A16`, `BF16`, `FP16`, `MXFP4`); they do not establish universal scaling behavior or safety across unseen architectures, tasks, or runtimes. Under current Atlas safety policy, active model weight/activation interventions are scoped strictly to `<= 4B` checkpoints with bit-exact reversible `Toggle-OFF = 0.0`, while `>= 27B` checkpoints remain frozen read-only. All historical `> 4B` irreversible pruning studies (`Qwen3.5-35B-A3B`, `Kimi-Linear-48B-A3B`, `Ergo-1.1T`, which permanently removed half of routed experts and lost `-38.0 pp` Non-STEM / `-8.0 pp` STEM on `Qwen3.5-35B-A3B`) and historical `27B`/`405B` steering or weight-splicing logs are **archived pre-policy read-only records** (no active `> 4B` intervention). `Ergo-1.1T-Cleaved-50pct-MXFP4` compatibility was audited against unmerged upstream PR commits (`vllm#71117`, `sglang#54467`), not arbitrary stock releases.
- **Formal, cryptographic, and simulation limits:** Lean `4.36.0` scripts mechanically check derivations over abstract state models under Lean core axioms; they do not establish correspondence with physical hardware, compiled Solidity/Circom binaries, or live institutions. `./formal_lean4/verify_all_lean4.sh` runs the `16` suites in `formal_lean4/` and does not run the `9` paper-local Lean suites under `papers/`. The `zk_identity_and_voting/` circuits use a single-contributor prototype Phase-2 ceremony without an external security audit, `papers/companion/ledger_constitution/` comparator `Arms A1/A2` are synthetic Python stubs rather than live LLM runs, and orbital/governance/institutional companion packages are CPU simulations or historical holdout analyses rather than flight-qualified hardware or empirical forecasts.
- **Unresolved prospective bets and manifest coverage:** Pre-registered predictions in `prospective_predictions/2026-12-05_cross_substrate_triad/` carry an `ASSUME_FALSE` prior and remain unresolved until their blind 30-day / 90-day windows close. Root `SHA256SUMS.txt` covers `326` files (excluding `prospective_predictions/2026-12-05_cross_substrate_triad/`, which carries its own `SHA256SUMS.txt`) and hashes `README.md` itself, so any README revision requires refreshing `SHA256SUMS.txt` at publish time.
- **No unrun execution claims:** Presence of local verification commands below does not assert that this document audit executed GPU benchmarks, Foundry suites, or Lean builds live.

## What We Can Falsify

| Falsifiable Claim (Repo Artifact) | Binary Kill Condition | Status |
|---|---|---|
| Every file listed in root `SHA256SUMS.txt` (`326` files) and `prospective_predictions/2026-12-05_cross_substrate_triad/SHA256SUMS.txt` (`4` files) matches its recorded SHA-256 digest on a synchronized commit. | Any `FAILED` line or non-zero exit from `sha256sum -c`. | *untested* |
| Pure-CPU synthetic microscope quickstart tests (`papers/ml/neuron_microscope/test_microscope_quickstart.py`) pass under NumPy (`8 KB` FP16 probe sizing at `d = 2,048`, Ridge recovery, OOD anchor-support drop). | Any assertion failure or non-zero exit from `python3 -B -m unittest test_microscope_quickstart.py`. | *untested* |
| All `35` Foundry tests (`14` in `zk_identity_and_voting/v1`, `21` in `zk_identity_and_voting/v2`) pass under Solidity `0.8.24` against prototype fixtures. | Any failing test or non-zero exit from `forge test -vv` in `v1/` or `v2/`. | *untested* |
| All `16` Lean `4.36.0` suites (`342` theorems in `formal_lean4/VERIFICATION_SUMMARY.txt`) build cleanly with `0` warnings, `0` errors, `0` `sorryAx`, and `0` custom axioms. | Any compiler warning, `leanchecker` failure, non-core axiom, or non-zero exit from `./formal_lean4/verify_all_lean4.sh`. | *untested* |
| Pre-registered `Qwen3.5-35B-A3B` `50%` code/math pruning gate (`papers/ml/moe_domain_pruning/pareto_results_qwen35_35b.json`): Arm 1 stays within `<= 3.0 pp` of stock greedy on both `HumanEval+` and `MMLU-Pro STEM`. | Drop `> 3.0 pp` on either suite (`MMLU-Pro STEM` fell `8.0 pp`, `60.0% -> 52.0%`; Non-STEM fell `38.0 pp`, `76.0% -> 38.0%`). | *falsified* |
| Pruned `Qwen3.5-35B-A3B` (`19.6 GiB`, `128` experts) with `N=4` leak-free public-test verification exceeds stock greedy (`85.98%` `HumanEval+`, `27.50%` `LiveCodeBench`) on one 32 GB GPU (`89.63%`, `30.00%`). | Independent rerun on `Qwen/Qwen3.5-35B-A3B` (`W8A16`, `evalplus/humanevalplus` rev `d32357cf319e`) fails to exceed stock greedy without hidden-test leakage. | *not yet falsified* |
| Zero-backprop causal write transfer via pulled-back SwiGLU probes (`papers/ml/neuron_microscope/README.md`, `papers/ml/native_neuron_transplant/README.md`) steers a `27B` host or speech traits. | Zero-backprop writes fail across tested configurations (`0/45` at `27B`; `3/5` speech traits failed). | *falsified* |
| Pre-registered raw `Ergo 1.1T` Paper 1 mid-layer alignment (`papers/ml/manifold_atlas/pre_registered_predictions_ergo_1t.json`) and double-blind cross-substrate gates `G1–G5` (`papers/ml/information_theoretic_hard_barrier_and_centaur_agents/PUBLIC_FALSIFICATIONS_AND_CAVEATS_LOG.md`). | Failure of locked thresholds (`0/7` raw `Ergo 1.1T` Paper 1 checks passed before post-hoc rank-1 sink projection; `5/5` cross-substrate gates failed). | *falsified* |
| Locked 30-day / 90-day prospective cross-substrate thresholds (`prospective_predictions/2026-12-05_cross_substrate_triad/PRE_REGISTERED_1309.md`, anchored to Ethereum block `26,562,845`) clear on unseen post-`2026-12-06T00:00:00Z` public data. | Any unresolved or below-threshold metric once the locked blind windows close under the `ASSUME_FALSE` prior. | *untested* |

## What We Cannot Falsify

- **Licensing choices:** Governing repository license for all papers, notes, documentation, code, scripts, Lean proof files, Circom circuits, and Solidity contracts is the MIT + NO CLAUDE License (`LicenseRef-MITNC-1.0`, see [`LICENSE`](LICENSE)); [`LICENSE-CC0`](LICENSE-CC0) and [`LICENSE-APACHE-2.0`](LICENSE-APACHE-2.0) are retained strictly as archived historical base-license reference copies superseded by [`LICENSE`](LICENSE) Section 2.
- **Repository organization and naming:** Retaining the existing repository title, partitioning ML notes (`papers/ml/`) from non-ML companion archives (`papers/companion/`), and publishing null logs alongside positive runs.
- **Normative governance and research commitments:** Adopting human-custodied verification boundaries, read-only non-interference observation rules (`PRE_REGISTERED_1309.md`), constitutional redline partitions (`papers/companion/ledger_constitution/`), civic-equity targets (`papers/companion/effective_capitalism/`), and specific model/question selections (`nulspec.com/questions`).
- **Effective Acceleration normative premises (`papers/companion/effective_acceleration/`):** Showing rather than telling what effective acceleration looks like in real time while preserving human agency and local context (Axiom 0); coupling deployment-bound acceleration with an ethnographic harm-search arm (`FERM`) run internally or via an independent trained anthropologist; treating Effective Altruism and Effective Accelerationism as partial-truth views with shared blindspots around load-bearing local tensions so ordinary people can act in the middle without either side holding total control; and refusing to externalize verification or attention costs onto readers.
- *Quarantine rule:* These are chosen human commitments and carry zero evidentiary weight inside formal Lean derivations or empirical falsification verdicts.

---

## Overview

Empirical machine-learning notes, open pruned model weights, and verification prototypes from Atlas 3D. The main work studies Mixture-of-Experts (MoE) expert pruning, cross-model activation alignment, and finite-precision residual isolation across open-weight transformers (`0.6B` to `1.45T`). Non-ML companion notes in hardware economics, cryptography, institutional data, and orbital simulation are archived separately below.

Published ML and companion notes report failed predictions, null results, and operational limits alongside positive measurements; time-locked prospective protocols under `prospective_predictions/` remain unresolved until their blind observation windows close.

---

## Empirical Machine Learning Notes & Open Artifacts

| Artifact | Location | Summary |
|---|---|---|
| **Domain Expert Pruning in a 35B MoE** | [`papers/ml/moe_domain_pruning/README.md`](papers/ml/moe_domain_pruning/README.md) | Zero-shot 50% expert pruning on `Qwen3.5-35B-A3B` (`34.6 → 19.6 GiB` in 8-bit weights / 16-bit activations, `W8A16`) fits on one 32 GB GPU, matches stock greedy on `HumanEval+` (`85.98%`) and `LiveCodeBench` (`27.50%`), reaches `89.63%` with `N=4` public-test verification, loses `38.0 pp` on broad Non-STEM knowledge, and drops `8.0 pp` on `MMLU-Pro STEM` (failing its pre-registered `<= 3.0 pp` STEM gate). |
| **Finite-Precision Residual Isolation & 17-LLM Alignment** | [`papers/ml/residual_norm_isolation_and_linear_bridges/paper_residual_norm_isolation_and_linear_bridges.md`](papers/ml/residual_norm_isolation_and_linear_bridges/paper_residual_norm_isolation_and_linear_bridges.md) | `BF16` rounding washout, shared-norm collapse vs. separate-norm decoupling across six families, blind `L_2` RMS cross-talk scaling (`0/8` peak-spike fail → `12/12` RMS pass), and flat linear loop closure across `17` LLMs (`1B–1.45T`, `+5.66 pp` retrieval gain from `K=8` local charts). |
| **Cross-Architecture Alignment, MoE Pruning & Sinks** | [`papers/ml/manifold_atlas/README.md`](papers/ml/manifold_atlas/README.md) | Three-paper series on linear alignment, sink deflation, and MoE pruning (`0.6B–1.1T`, `E = 8..896`), including `21/29` pass / `8/29` falsified on blind `Ergo 1.1T` predictions (`0/7` raw Paper 1 checks before post-hoc rank-1 sink projection) and null results on `405B` splicing and permanent block-diffusion merging. |
| **Negative Results & Falsifications Log** | [`papers/ml/manifold_atlas/NULLS_AND_FALSIFICATIONS_LOG.md`](papers/ml/manifold_atlas/NULLS_AND_FALSIFICATIONS_LOG.md) | Consolidated ledger of failed predictions, null runs, and deferred experiments across the ML series. |
| **Native Classifier Neurons & Read-Only Probes** | [`papers/ml/native_neuron_transplant/paper_native_neuron_transplant.md`](papers/ml/native_neuron_transplant/paper_native_neuron_transplant.md), [`papers/ml/neuron_microscope/README.md`](papers/ml/neuron_microscope/README.md) | Replicates native classifier neurons and tests compact cross-model read probes (`3–32 KB` FP16, up to `1.45T` LLMs); read transfer reaches `r = 0.7669–0.8964` across `13` LLMs and `r = 0.8532` across `417` speech neurons on tested support-matched suites while OOD keys without domain support, within-manifold semantic swaps (`0.5707` AUROC), and zero-backprop causal writes (`0/45` at `27B`, `3/5` speech traits) fail. Includes a runnable quickstart. |
| **Hash-Chained Rollups & External Audit Boundary** | [`docs/HASH_CHAINED_BRANCH_ROLLUPS.md`](docs/HASH_CHAINED_BRANCH_ROLLUPS.md) | Architectural specification for host-enforced KV/state rollups, isolated parallel branch evaluation with monotonic rollback, and an optional external Groth16 audit bridge. |
| **Information-Theoretic Hard Barriers & Human-AI Escalation** | [`papers/ml/information_theoretic_hard_barrier_and_centaur_agents/README.md`](papers/ml/information_theoretic_hard_barrier_and_centaur_agents/README.md), [`PUBLIC_FALSIFICATIONS_AND_CAVEATS_LOG.md`](papers/ml/information_theoretic_hard_barrier_and_centaur_agents/PUBLIC_FALSIFICATIONS_AND_CAVEATS_LOG.md) | Synthesizes exact correlation ceilings, `1 / s_A` human escalation limits, and hostile falsifications across quantized LLMs (`Qwen3.5-4B`, `Inkling-2-Mini`, `Qwen3.5-0.8B`), wet-lab chemistry (`13,801` raw / `9,049` complete MoleculeNet rows + `1,063` RadonPy polymers), public moderation (`250k` Community Notes + `180` Wikipedia pages), mechanical/ECG time series, and `36` days of operations logs (`11,302` jobs). |
| **Prospective Cross-Substrate Falsification Protocol** | [`prospective_predictions/2026-12-05_cross_substrate_triad/PRE_REGISTERED_1309.md`](prospective_predictions/2026-12-05_cross_substrate_triad/PRE_REGISTERED_1309.md) | Time-locked 30-day / 90-day blind protocol (`ASSUME_FALSE` prior, `certifies_zero_unknowns = false`, anchored to Ethereum mainnet block `26,562,845`); unresolved until blind windows close. |

### Open Pruned Weights on Hugging Face (Archived Pre-Policy `>4B` Read-Only Artifacts)

> **Policy Quarantine (`<= 4B` Active Cap):** The `48B` and `1.1T` cleaved exports below are archived pre-`<=4B`-cap read-only historical artifacts from prior zero-shot pruning experiments (irreversible `50%` expert deletion, non-compliant with current `<= 4B` reversible `Toggle-OFF = 0.0` policy). No active `> 4B` weight modification or intervention is performed; `>= 27B` checkpoints remain frozen read-only.

- **[`Atlas3D/Kimi-Linear-48B-A3B-Instruct-Cleaved-50pct`](https://huggingface.co/Atlas3D/Kimi-Linear-48B-A3B-Instruct-Cleaved-50pct)** (`MIT`, archived pre-policy read-only export) — `256 → 128` routed experts (`-43.9 GiB`), bit-exact on kept experts (`0.0` real-shard `L13` parity in release audit; pruned experts permanently removed).
- **[`Atlas3D/Ergo-1.1T-Cleaved-50pct-MXFP4`](https://huggingface.co/Atlas3D/Ergo-1.1T-Cleaved-50pct-MXFP4)** (`Amazon Ergo Open-Weights`, archived pre-policy read-only export) — `256 → 128` routed experts (`-268.1 GiB`, `314.9 GiB` total), drop-in for `vLLM` / `SGLang` as audited against upstream PRs `vllm#71117` and `sglang#54467` (not audited on arbitrary stock releases).
- **[`Atlas3D/ergo-1t-cleave-atlas`](https://huggingface.co/Atlas3D/ergo-1t-cleave-atlas)** (`Apache-2.0`, archived pre-policy read-only metadata) — Expert energy rankings, sink bases, anchor states, and repacking scripts.

---

## Verify Checksums & Local Tests

```sh
sha256sum -c SHA256SUMS.txt
(cd prospective_predictions/2026-12-05_cross_substrate_triad && sha256sum -c SHA256SUMS.txt)
(cd papers/ml/neuron_microscope && python3 -B -m unittest test_microscope_quickstart.py)
(cd zk_identity_and_voting/v1 && forge test -vv)
(cd zk_identity_and_voting/v2 && forge test -vv)
./formal_lean4/verify_all_lean4.sh
```

Scope of local checks: root `SHA256SUMS.txt` covers `326` files (including `README.md`, excluding `prospective_predictions/2026-12-05_cross_substrate_triad/`); `test_microscope_quickstart.py` exercises pure-CPU synthetic NumPy fixtures; `forge test` runs deterministic prototype-ceremony fixtures (`14` in `v1/`, `21` in `v2/`); and `./formal_lean4/verify_all_lean4.sh` checks the `16` suites (`342` theorems) under `formal_lean4/` rather than the `9` paper-local Lean suites under `papers/`.

---

## Separate Companion Archive (Non-ML Studies & Prototypes)

Evidence types are separated by directory and labeled by evidence scope so empirical benchmarks, formal scripts, and stylized simulations are not pooled into a single verdict.

| Topic | Evidence Scope | Directory |
|---|---|---|
| **Hardware & Grid Economics** | Single-GPU telemetry (`4090`, `PRO 6000`, `B300`) and public Census/EIA/ERCOT tables | [`papers/companion/effective_capitalism/`](papers/companion/effective_capitalism/README.md) |
| **Audit Ledger & ZK Circuits** | SQLite hash chain, Circom `2.1.6` Groth16 circuits, Solidity `0.8.24` contracts (`35/35` Foundry tests; prototype single-contributor ceremony; ledger-constitution comparator `Arms A1/A2` are synthetic Python stubs) | [`papers/companion/ledger_constitution/`](papers/companion/ledger_constitution/README.md), [`zk_identity_and_voting/`](zk_identity_and_voting/README.md) |
| **Zero-IP Verification & Institutional Data** | Game-theoretic formalizations paired with blind holdout tests on Swissvotes, Voteview, and V-Dem v16 | [`papers/companion/zero_ip_verification_and_institutional_geometry/`](papers/companion/zero_ip_verification_and_institutional_geometry/README.md) |
| **Orbital Swarm & Link Simulations** | CPU simulations anchored to CelesTrak, NASA Astrobee, and ESA Kelvins data (not flight-qualified hardware) | [`papers/companion/orbital_verified_ledger_starmind/`](papers/companion/orbital_verified_ledger_starmind/README.md) |
| **Adversarial Parameter Stress Tests** | Deterministic C++20 sweeps locating failure boundaries (not empirical forecasts) | [`papers/companion/effective_governance/`](papers/companion/effective_governance/README.md) |
| **Effective Acceleration & Adversarial Falsification** | Quarantined normative premises (`0` empirical weight) separated from exact finite-sample computations on `Atlas3DSS/frm-tools` v0.1 (`frm_ratchet.py`), published counterexamples, and `6` bounded survivals vs. `8` `[x] 1x` kills (`FERM` unbuilt, `0` field trials) | [`papers/companion/effective_acceleration/`](papers/companion/effective_acceleration/README.md) |
| **Mechanized Proof Scripts** | Supporting Lean `4.36.0` proof libraries (`16` suites, `342` theorems in `formal_lean4/`) checked on abstract state models | [`formal_lean4/`](formal_lean4/README.md) |

---

## Licensing

- **Governing repository license (all files):** [MIT + NO CLAUDE License (`LicenseRef-MITNC-1.0`)](LICENSE) governs all papers, notes, documentation, code, scripts, Lean proof files, Circom circuits, and Solidity contracts in this repository.
- **Archived historical base-license references (superseded by `LICENSE` Section 2):** [CC0 1.0 Universal (`LICENSE-CC0`)](LICENSE-CC0) and [Apache License 2.0 (`LICENSE-APACHE-2.0`)](LICENSE-APACHE-2.0) are retained as historical reference files only; where any paper or subdirectory header cites CC0 or Apache-2.0, root [`LICENSE`](LICENSE) (`LicenseRef-MITNC-1.0`) takes full precedence.

---

*Open frontier questions & prior-art calls: [nulspec.com/questions](https://nulspec.com/questions/) · Minimal Viable Corpus v1.1 (`btih:6bb952396faccd6d30d9b3e5b76d51b30582cc0b`) — pointers to earlier work or concrete counterexamples are welcome.*
