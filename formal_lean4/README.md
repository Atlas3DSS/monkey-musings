# Formal Lean 4 Verification Suites

> **Status: Pre-Release — Open Request for Independent Validation and Due Diligence**  
> **Author:** Atlas 3D  
> **License:** Apache-2.0 (all `.lean`, `lakefile.*`, and `verify_all_lean4.sh` files); CC0 1.0 Universal (documentation).

This directory contains eleven standalone Lean `4.36.0` verification suites covering the abstract state-machine, financial-accounting, cryptographic-protocol, and dynamical-system models referenced by the companion papers in this repository. Each suite compiles from scratch against Lean `4.36.0` core (`leanprover/lean4:v4.36.0`) with no external Mathlib dependencies. Every theorem is scoped strictly to its abstract Lean model and does not constitute a machine-checked refinement proof to Circom R1CS constraints, EVM bytecode, or C++/Python runtime code.

## One-Command Clean-Room Verification

```sh
./verify_all_lean4.sh
```

`verify_all_lean4.sh` copies each suite (excluding any `.lake` cache) into an isolated temporary directory, runs `lake build`, rejects any compiler warning or error, runs `lake env lean CheckAxioms.lean`, and verifies every theorem's `#print axioms` output against Lean 4 core only (`propext`, `Classical.choice`, `Quot.sound`, or no axioms; zero `sorryAx` and zero custom axioms), leaving `0` `.lake/` directories behind.

## Suite Inventory (`VERIFICATION_SUMMARY.txt`)

| Suite | Audited Theorems | Scope Verified |
|---|---:|---|
| **[`verified_ledger_zk/`](verified_ledger_zk/)** | `53` | `BlindEyes`, `SnarkKill`, `PolicyConsensus`, `ScopedNullifier`, `DunbarFractal`, `ManifoldObstructions`, `FreedomOfAssociation`, `CentralGatekeeper`, `EffectiveCapitalism` |
| **[`ledger_constitution/`](ledger_constitution/)** | `15` | Minimal non-ideological catastrophe kernel: negative prompt-channel/stateless impossibility theorems, positive Byzantine safety, 4-chain interception, zero-panopticon non-interference, zero ideological over-refusal, and unconditional human exit |
| **[`sovereign_dc_econ_proof/`](sovereign_dc_econ_proof/)** | `16` | Two-way non-dictate symmetry, discrete integer DSCR/efficiency-rescue/financing-scissors/Jevons invariants, conditional county tax-floor conservation, and `50`-state / `F5` / `F8` integer threshold witnesses |
| **[`off_manifold_compact/`](off_manifold_compact/)** | `13` | `7` negative off-manifold failure theorems (`E1/E3/E4/E6/E7/E9`) and `6` structural guard invariants (including `guard_constitutional_zero_agent_suffrage`) |
| **[`fractal_transition/`](fractal_transition/)** | `16` | Dynamical transition monotonicity, hysteresis dominance, negative falsification theorems (`coordFail`, `S2a`, slow lock-in), safe invariant basin, and `5` concrete trajectory witnesses |
| **[`monkeysnarks_rollup/`](monkeysnarks_rollup/)** | `19` | Hash-chained transactional commit-or-keep rollup invariants, projection invariance across failed branches, cold-store monotonicity, audit completeness, bounded DAG termination, and native `TraceReplay` |
| **[`verified_ledger_security/`](verified_ledger_security/)** | `19` | Strict `ModelProposal`/`HostObservation` separation, `7`-class LLM control-plane invariance under an arbitrary worst-case model oracle, probabilistic-constitution decay, TCB counterexample, and ZK anti-pattern exclusion |
| **[`omni_wallet_formal/`](omni_wallet_formal/)** | `64` | Stateful-hash-signature hardware monotonic counter zero-leaf-reuse, concurrent CAS vs check-then-increment leaf-reuse counterexample, and fail-closed custody policy enforcement (`OmniWalletFormal`, `OmniWalletFormal_v2`, `ConcurrentCounterAddendum`) |
| **[`thucydides_trap/`](thucydides_trap/)** | `21` | Symmetric four-pole constitutional binding (`S_4` permutation invariance over `Pole`), 6-guard corridor reachability, single-guard-drop failure proofs, and exogenous-kinetic / correlated-TCB / coerced proxy-human scope boundaries (constructive core, no `Classical.choice`) |
| **[`human_ecology_floor/`](human_ecology_floor/)** | `22` | `11` negative adversarial failure theorems (ZK zero-day, CSCA compromise, coerced proxy-human quorum, regulatory GPU ban, privacy-vs-liveness vise) and `11` conditional positive human-bandwidth anchoring invariants |
| **[`deep_time_singleton_vs_fractal/`](deep_time_singleton_vs_fractal/)** | `26` | Deep-time singleton drift/oversight scaling, polycentric anarchy cascades, Partition A vs Partition B federated fractal invariants, and coerced-signer / kinetic-seizure scope boundaries (constructive core, no `Classical.choice`) |
| **Total** | **`284`** | **11/11 suites pass clean-room `lake build` and axiom checks (`0` warnings, `0` errors)** |

## Epistemic Scope

Every theorem holds strictly conditional on its stated abstract Lean 4 model and host/hardware trusted computing base (TCB). None of these suites includes a machine-checked refinement proof linking abstract Lean specifications to Circom R1CS gates, EVM Solc bytecode, or C++/Python runtime implementations; implementation alignment is validated separately via Foundry tests, Circom/Groth16 tamper suites, and deterministic differential tests.
