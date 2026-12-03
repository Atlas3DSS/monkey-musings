# Monkey Musings

Empirical machine-learning notes, open pruned model weights, and verification prototypes from Atlas 3D. The main work studies Mixture-of-Experts (MoE) expert pruning, cross-model activation alignment, and finite-precision residual isolation across open-weight transformers (`0.6B` to `1.45T`). Non-ML companion notes in hardware economics, cryptography, institutional data, and orbital simulation are archived separately at the bottom.

Every note reports failed predictions, null results, and operational limits alongside positive measurements.

---

## Empirical Machine Learning Notes & Open Artifacts

| Artifact | Location | Summary |
|---|---|---|
| **Domain Expert Pruning in a 35B MoE** | [`papers/moe_domain_pruning/README.md`](papers/moe_domain_pruning/README.md) | Zero-shot 50% expert pruning on `Qwen3.5-35B-A3B` (`34.6 → 19.6 GiB` in 8-bit weights / 16-bit activations, `W8A16`) fits on one 32 GB GPU, holds `HumanEval+` (`85.98%`) and `LiveCodeBench` (`27.50%`), reaches `89.63%` with `N=4` public-test verification, and loses `38.0 pp` on broad Non-STEM knowledge. |
| **Finite-Precision Residual Isolation & 17-LLM Alignment** | [`papers/isp_finite_subspace_and_holonomy/paper_isp_finite_subspace_and_holonomy.md`](papers/isp_finite_subspace_and_holonomy/paper_isp_finite_subspace_and_holonomy.md) | `BF16` rounding washout, shared-norm collapse vs. separate-norm decoupling across six families, blind `L_2` RMS cross-talk scaling (`0/8` peak-spike fail → `12/12` RMS pass), and flat linear loop closure across `17` LLMs (`+5.66 pp` retrieval gain from `K=8` local charts). |
| **Cross-Architecture Alignment, MoE Pruning & Sinks** | [`papers/manifold_atlas/README.md`](papers/manifold_atlas/README.md) | Three-paper series on linear alignment, sink deflation, and MoE pruning (`0.6B–1.45T`, `E = 8..896`), including null results on `405B` splicing and permanent block-diffusion merging. |
| **Negative Results & Falsifications Log** | [`papers/manifold_atlas/NULLS_AND_FALSIFICATIONS_LOG.md`](papers/manifold_atlas/NULLS_AND_FALSIFICATIONS_LOG.md) | Consolidated ledger of failed predictions, null runs, and deferred experiments across the ML series. |
| **Native Classifier Neurons & Read-Only Probes** | [`papers/native_neuron_transplant/paper_native_neuron_transplant.md`](papers/native_neuron_transplant/paper_native_neuron_transplant.md), [`papers/neuron_microscope/README.md`](papers/neuron_microscope/README.md) | Replicates native classifier neurons and tests compact cross-model read probes (`3–32 KB` FP16); read transfer works while zero-backprop causal writes fail. Includes a runnable quickstart. |
| **Hash-Chained Rollups & External Audit Boundary** | [`docs/MONKEYSNARKS_AND_COUNTERFACTUAL_SNARKS.md`](docs/MONKEYSNARKS_AND_COUNTERFACTUAL_SNARKS.md) | Host-enforced KV/state rollups, isolated parallel branch evaluation with monotonic rollback, and an optional external Groth16 audit bridge. |

### Open Pruned Weights on Hugging Face

- **[`Atlas3D/Kimi-Linear-48B-A3B-Instruct-Cleaved-50pct`](https://huggingface.co/Atlas3D/Kimi-Linear-48B-A3B-Instruct-Cleaved-50pct)** (`MIT`) — `256 → 128` routed experts (`-43.9 GiB`), bit-exact on kept experts.
- **[`Atlas3D/Ergo-1.1T-Cleaved-50pct-MXFP4`](https://huggingface.co/Atlas3D/Ergo-1.1T-Cleaved-50pct-MXFP4)** (`Amazon Ergo Open-Weights`) — `256 → 128` routed experts (`-268.1 GiB`, `314.9 GiB` total), drop-in for `vLLM` / `SGLang`.
- **[`Atlas3D/ergo-1t-cleave-atlas`](https://huggingface.co/Atlas3D/ergo-1t-cleave-atlas)** (`Apache-2.0`) — Expert energy rankings, sink bases, anchor states, and repacking scripts.

---

## Verify Checksums & Local Tests

```sh
sha256sum -c SHA256SUMS.txt
(cd papers/neuron_microscope && python3 -B -m unittest test_microscope_quickstart.py)
(cd zk_identity_and_voting/v1 && forge test -vv)
(cd zk_identity_and_voting/v2 && forge test -vv)
./formal_lean4/verify_all_lean4.sh
```

---

## Separate Companion Archive (Non-ML Studies & Prototypes)

Evidence types are kept separate so empirical benchmarks, formal scripts, and stylized simulations are never mixed.

| Topic | Evidence Scope | Directory |
|---|---|---|
| **Hardware & Grid Economics** | Single-GPU telemetry (`4090`, `PRO 6000`, `B300`) and public Census/EIA/ERCOT tables | [`papers/effective_capitalism/`](papers/effective_capitalism/README.md) |
| **Audit Ledger & ZK Circuits** | SQLite hash chain, Circom `2.1.6` Groth16 circuits, Solidity `0.8.24` contracts (`35/35` Foundry tests; prototype ceremony) | [`papers/ledger_constitution/`](papers/ledger_constitution/README.md), [`zk_identity_and_voting/`](zk_identity_and_voting/README.md) |
| **Zero-IP Verification & Institutional Data** | Game-theoretic formalizations paired with blind holdout tests on Swissvotes, Voteview, and V-Dem v16 | [`papers/zero_ip_verification_and_institutional_geometry/`](papers/zero_ip_verification_and_institutional_geometry/README.md) |
| **Orbital Swarm & Link Simulations** | CPU simulations anchored to CelesTrak, NASA Astrobee, and ESA Kelvins data (not flight-qualified hardware) | [`papers/orbital_verified_ledger_starmind/`](papers/orbital_verified_ledger_starmind/README.md) |
| **Adversarial Parameter Stress Tests** | Deterministic C++20 sweeps locating failure boundaries (not empirical forecasts) | [`papers/effective_governance/`](papers/effective_governance/README.md) |
| **Mechanized Proof Scripts** | Supporting Lean `4.36.0` proof libraries verified on abstract state models | [`formal_lean4/`](formal_lean4/README.md) |

---

## Licensing

- **Papers, notes, and documentation:** [CC0 1.0 Universal](LICENSE-CC0)
- **Code, scripts, Lean proof files, Circom circuits, and Solidity contracts:** [Apache License 2.0](LICENSE-APACHE-2.0)
