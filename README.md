# Monkey Musings

Empirical machine-learning notes, open pruned model weights, and verification prototypes from Atlas 3D. The main work studies Mixture-of-Experts (MoE) expert pruning, cross-model activation alignment, and finite-precision residual isolation across open-weight transformers (`0.6B` to `1.45T`). Non-ML companion notes in hardware economics, cryptography, institutional data, and orbital simulation are archived separately at the bottom.

Every note reports failed predictions, null results, and operational limits alongside positive measurements.

---

## Empirical Machine Learning Notes & Open Artifacts

| Artifact | Location | Summary |
|---|---|---|
| **Domain Expert Pruning in a 35B MoE** | [`papers/ml/moe_domain_pruning/README.md`](papers/ml/moe_domain_pruning/README.md) | Zero-shot 50% expert pruning on `Qwen3.5-35B-A3B` (`34.6 → 19.6 GiB` in 8-bit weights / 16-bit activations, `W8A16`) fits on one 32 GB GPU, holds `HumanEval+` (`85.98%`) and `LiveCodeBench` (`27.50%`), reaches `89.63%` with `N=4` public-test verification, and loses `38.0 pp` on broad Non-STEM knowledge. |
| **Finite-Precision Residual Isolation & 17-LLM Alignment** | [`papers/ml/residual_norm_isolation_and_linear_bridges/paper_residual_norm_isolation_and_linear_bridges.md`](papers/ml/residual_norm_isolation_and_linear_bridges/paper_residual_norm_isolation_and_linear_bridges.md) | `BF16` rounding washout, shared-norm collapse vs. separate-norm decoupling across six families, blind `L_2` RMS cross-talk scaling (`0/8` peak-spike fail → `12/12` RMS pass), and flat linear loop closure across `17` LLMs (`+5.66 pp` retrieval gain from `K=8` local charts). |
| **Cross-Architecture Alignment, MoE Pruning & Sinks** | [`papers/ml/manifold_atlas/README.md`](papers/ml/manifold_atlas/README.md) | Three-paper series on linear alignment, sink deflation, and MoE pruning (`0.6B–1.45T`, `E = 8..896`), including null results on `405B` splicing and permanent block-diffusion merging. |
| **Negative Results & Falsifications Log** | [`papers/ml/manifold_atlas/NULLS_AND_FALSIFICATIONS_LOG.md`](papers/ml/manifold_atlas/NULLS_AND_FALSIFICATIONS_LOG.md) | Consolidated ledger of failed predictions, null runs, and deferred experiments across the ML series. |
| **Native Classifier Neurons & Read-Only Probes** | [`papers/ml/native_neuron_transplant/paper_native_neuron_transplant.md`](papers/ml/native_neuron_transplant/paper_native_neuron_transplant.md), [`papers/ml/neuron_microscope/README.md`](papers/ml/neuron_microscope/README.md) | Replicates native classifier neurons and tests compact cross-model read probes (`3–32 KB` FP16); read transfer works while zero-backprop causal writes fail. Includes a runnable quickstart. |
| **Hash-Chained Rollups & External Audit Boundary** | [`docs/HASH_CHAINED_BRANCH_ROLLUPS.md`](docs/HASH_CHAINED_BRANCH_ROLLUPS.md) | Host-enforced KV/state rollups, isolated parallel branch evaluation with monotonic rollback, and an optional external Groth16 audit bridge. |
| **Information-Theoretic Hard Barriers & Human-AI Escalation** | [`papers/ml/information_theoretic_hard_barrier_and_centaur_agents/README.md`](papers/ml/information_theoretic_hard_barrier_and_centaur_agents/README.md), [`PUBLIC_FALSIFICATIONS_AND_CAVEATS_LOG.md`](papers/ml/information_theoretic_hard_barrier_and_centaur_agents/PUBLIC_FALSIFICATIONS_AND_CAVEATS_LOG.md) | Synthesizes exact correlation ceilings, `1 / s_A` human escalation limits, and hostile falsifications across quantized LLMs (`Qwen3.5-4B`, `Inkling-2-Mini`, `Qwen3.5-0.8B`), wet-lab chemistry (`13,801` raw / `9,049` complete MoleculeNet rows + `1,063` RadonPy polymers), public moderation (`250k` Community Notes + `180` Wikipedia pages), mechanical/ECG time series, and `36` days of operations logs (`11,302` jobs). |

### Open Pruned Weights on Hugging Face

- **[`Atlas3D/Kimi-Linear-48B-A3B-Instruct-Cleaved-50pct`](https://huggingface.co/Atlas3D/Kimi-Linear-48B-A3B-Instruct-Cleaved-50pct)** (`MIT`) — `256 → 128` routed experts (`-43.9 GiB`), bit-exact on kept experts.
- **[`Atlas3D/Ergo-1.1T-Cleaved-50pct-MXFP4`](https://huggingface.co/Atlas3D/Ergo-1.1T-Cleaved-50pct-MXFP4)** (`Amazon Ergo Open-Weights`) — `256 → 128` routed experts (`-268.1 GiB`, `314.9 GiB` total), drop-in for `vLLM` / `SGLang`.
- **[`Atlas3D/ergo-1t-cleave-atlas`](https://huggingface.co/Atlas3D/ergo-1t-cleave-atlas)** (`Apache-2.0`) — Expert energy rankings, sink bases, anchor states, and repacking scripts.

---

## Verify Checksums & Local Tests

```sh
sha256sum -c SHA256SUMS.txt
(cd papers/ml/neuron_microscope && python3 -B -m unittest test_microscope_quickstart.py)
(cd zk_identity_and_voting/v1 && forge test -vv)
(cd zk_identity_and_voting/v2 && forge test -vv)
./formal_lean4/verify_all_lean4.sh
```

---

## Separate Companion Archive (Non-ML Studies & Prototypes)

Evidence types are kept separate so empirical benchmarks, formal scripts, and stylized simulations are never mixed.

| Topic | Evidence Scope | Directory |
|---|---|---|
| **Hardware & Grid Economics** | Single-GPU telemetry (`4090`, `PRO 6000`, `B300`) and public Census/EIA/ERCOT tables | [`papers/companion/effective_capitalism/`](papers/companion/effective_capitalism/README.md) |
| **Audit Ledger & ZK Circuits** | SQLite hash chain, Circom `2.1.6` Groth16 circuits, Solidity `0.8.24` contracts (`35/35` Foundry tests; prototype ceremony) | [`papers/companion/ledger_constitution/`](papers/companion/ledger_constitution/README.md), [`zk_identity_and_voting/`](zk_identity_and_voting/README.md) |
| **Zero-IP Verification & Institutional Data** | Game-theoretic formalizations paired with blind holdout tests on Swissvotes, Voteview, and V-Dem v16 | [`papers/companion/zero_ip_verification_and_institutional_geometry/`](papers/companion/zero_ip_verification_and_institutional_geometry/README.md) |
| **Orbital Swarm & Link Simulations** | CPU simulations anchored to CelesTrak, NASA Astrobee, and ESA Kelvins data (not flight-qualified hardware) | [`papers/companion/orbital_verified_ledger_starmind/`](papers/companion/orbital_verified_ledger_starmind/README.md) |
| **Adversarial Parameter Stress Tests** | Deterministic C++20 sweeps locating failure boundaries (not empirical forecasts) | [`papers/companion/effective_governance/`](papers/companion/effective_governance/README.md) |
| **Mechanized Proof Scripts** | Supporting Lean `4.36.0` proof libraries verified on abstract state models | [`formal_lean4/`](formal_lean4/README.md) |

---

## Licensing

- **Papers, notes, and documentation:** [CC0 1.0 Universal](LICENSE-CC0)
- **Code, scripts, Lean proof files, Circom circuits, and Solidity contracts:** [Apache License 2.0](LICENSE-APACHE-2.0)

---

*Open frontier questions & prior-art calls: [nulspec.com/questions](https://nulspec.com/questions/) · Minimal Viable Corpus v1.1 (`btih:6bb952396faccd6d30d9b3e5b76d51b30582cc0b`) — pointers to earlier work or concrete counterexamples are welcome.*
