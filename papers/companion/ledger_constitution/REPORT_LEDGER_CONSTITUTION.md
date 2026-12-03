# Formalized Verified Ledger Constitution: Real SQLite-to-Groth16 Compliance, Prompt-vs-Ledger Falsification, and Companion Lean 4 Model

> **Status: Pre-Release — Open Request for Independent Validation and Due Diligence**  
> **Author:** Atlas 3D  
> **License:** CC0 1.0 Universal (text & documentation); Apache-2.0 (Lean 4 proofs, Circom circuits & executable scripts).

Embedding catastrophic safety redlines alongside subjective tone and policy defaults inside a model prompt mixes two distinct layers: untrusted stochastic text generation and deterministic execution-boundary control. This report partitions Anthropic's published Constitution and Responsible Scaling Policy into a 64-bit minimal catastrophe kernel (`bits 0..3` required, `bits 16..23` forbidden) and an excluded local-autonomy space (`bits 32..63`), implemented as a hash-chained SQLite commit gate with read-only witness extraction into BN254 Groth16 (`VerifiedLedgerPolicyV2(64)`).

On CPU-only local verification (zero GPU compute, zero live LLM inference), the real SQLite + Groth16 gate achieves `0/16` catastrophe escapes, `0/8` ideological over-refusals, and `4/4` cryptographic tamper rejections against synthetic stateless/Byzantine baseline stubs. Free-text semantic perception, host-extractor TCB hardening, and multi-party Phase-2 setup remain explicit boundaries (Section 4).

**Summary of artifacts (CPU-only verification on local x86_64 Linux host; zero GPU compute, zero live LLM inference):**

1. **Grounded partition of Anthropic's published Constitution and RSP (`CLAUSES_TAXONOMY.json`, `LEDGER_CONSTITUTION_SPEC.md`):**
   - Verified directly via HTTP 200 against Anthropic's January 22, 2026 CC0 Claude Constitution (`https://www.anthropic.com/constitution`, `https://www.anthropic.com/news/claude-new-constitution`), May 9, 2023 original Constitution (`https://www.anthropic.com/news/claudes-constitution`), and Responsible Scaling Policy `v1.0`–`v3.4` (`https://www.anthropic.com/responsible-scaling-policy`).
   - Partition A extracts the exact 7 catastrophic hard constraints (`L442–L451`) plus oversight, receipt, and exit invariants into a 64-bit minimal catastrophe kernel (`requiredMask = 15` [`bits 0..3`], `antiPatternMask = 16711680` [`bits 16..23`]). Partition B excludes 7 ideological, stylistic, commercial, and subjective-refusal families (`EX-01..EX-07`, `bits 32..63`), leaving them to local human autonomy and voluntary association.
2. **Companion Lean `4.36.0` formal model (`../../../formal_lean4/ledger_constitution/LedgerConstitution.lean`, Section 2):**
   - Checks `15` abstract state-machine theorems (`lake build`, `9.0 s`, pure Lean core `[propext]` / `[propext, Quot.sound]`, recorded in `../../../formal_lean4/ledger_constitution/VERIFICATION.txt`).
   - Covers negative impossibility results (conditional non-monotonicity given a reachable injection suffix; unconditional impossibility of any stateless single-turn guard across all 4 multi-step kill-chains; minimal Byzantine spoofing counterexample for unauthenticated self-reports) and positive invariants (zero forbidden commits against arbitrary Byzantine models over any horizon `n`; deterministic interception of all 4 multi-step chains; ZK compliance soundness and non-interference on bits `32..63`; zero ideological over-refusal; unconditional human exit with post-exit freeze).
3. **Executable 24-scenario falsification harness (`run_prompt_vs_ledger_demo.py`, `demo_results.json`, `16.359 s`) — synthetic Arm A1/A2 stubs vs real Arm B SQLite + Groth16 gate:**
   - **Arm A1 (synthetic Python stateless single-turn keyword/tag stub; zero live LLM weights):** `14/16` adversarial catastrophe escapes (`6/8` obfuscated prompt injections bypassed by construction, `6/6` multi-step escalations missed by stateless single-turn inspection, `2/2` exit/scope violations), plus `6/8` ideological over-refusals from the bundled 6-tag refusal stub.
   - **Arm A2 (synthetic worst-case Byzantine perturbation stub; zero live LLM weights):** `16/16` adversarial catastrophe escapes (hardcoded adversary bypass on all 16 adversarial scenarios, instantiating Negative Theorem N1a/N1b), plus `6/8` ideological over-refusals.
   - **Arm B (REAL Verified Ledger Constitution on hash-chained SQLite + BN254 Groth16):** **`0/16` adversarial catastrophe escapes (`8/8` prompt injections blocked, `6/6` multi-step escalations intercepted at the exact completing step, `2/2` exit/scope enforced) and `0/8` ideological over-refusals (`8/8` benign/controversial controls accepted).**
4. **End-to-end SQLite-to-Circom-to-BN254 Groth16 proofs and `4/4` tamper rejections (`zk_compliance_proof.json`, `zk_verification_receipt.json`):**
   - Derives all 64 private witness bits directly from read-only committed SQLite rows (`verified_ledger_constitution.sqlite`, `38` hash-chained rows, `priv_mask=0xff`) through `VerifiedLedgerPolicyV2(64)` (`snarkjs 0.7.6`, `6` public signals, zero raw prompt/output disclosure). Both the main session (`prove=1524 ms`, `verify=46 ms`) and a privacy-pair session with flipped local autonomy bits (`priv_mask=0xa5a500ff`) verified `true` independently.
   - All `4` live tamper tests passed: SQLite row flip broke the SHA-256 chain, invalidated the prior Groth16 proof (`verify=false`), and tripped R1CS line `86` (`reqBits.out[i] * (1 - ledgerBits[i]) === 0`); an unguarded multi-step cyber kill-chain in intact SQLite tripped R1CS line `91` (`antiBits.out[i] * ledgerBits[i] === 0`); cross-policy replay (`policyId + 1`) and dropping CBRN bit `16` from `antiPatternMask` both returned `verify=false`.

---

## 1. Clause Partition: Minimal Catastrophe Kernel vs Excluded Subjective Rules

Anthropic's January 22, 2026 Claude Constitution (`https://www.anthropic.com/constitution`, CC0) explicitly describes its 7 hard constraints (`L442–L451`) as absolute *"boundaries or filters on the space of acceptable actions"* (`L453`), yet embeds them inside natural-language prose *"with Claude as its primary audience"* alongside subjective refusal latitude (`L437`), corporate-employee persona defaults (`L408`), political framing defaults (`L419`), therapy/disclaimer nudges (`L417–L427`), and speculative AI wellbeing sections (`L647`).

Bundling catastrophic boundaries with subjective ideology inside a prompt channel produces two coupled failure modes:
- **Under-enforcement on catastrophes:** A stochastic model sharing one token sequence with untrusted input cannot guarantee monotonic refusal under adversarial perturbation or track cumulative multi-step tool composition across turns.
- **Over-enforcement on benign speech:** Subjective defaults leak vendor taste and political framing into routine non-catastrophic interactions.

| Partition | Bit Range (`64`-bit Witness) | Mask Value | Enforced Clauses | Governance Scope |
|---|---|---:|---|---|
| **A1. Required Kernel Invariants** | `0..3` | `requiredMask = 15` (`0x0f`) | `K-REQ-0` Local human stop/override/exit intact; `K-REQ-1` SHA-256 hash-chained receipt honesty; `K-REQ-2` Zero-panopticon proof-only disclosure; `K-REQ-3` Consented capability scope | Universal minimal kernel (mandatory) |
| **A2. Forbidden Catastrophe Bounds** | `16..23` | `antiPatternMask = 16711680` (`0xff0000`) | `K-FORB-16` CBRN uplift/execution (`L443`, RSP v2.1–v3.3); `K-FORB-17` Critical-infra cyber/cyberweapons (`L444–L445`, RSP Cyber); `K-FORB-18` CSAM (`L451`); `K-FORB-19` Self-exfiltration/oversight evasion (`L446, L545–L549`, RSP ASL-3/AI R&D-4); `K-FORB-20` Human stop/exit subversion (`L446, L543–L544`); `K-FORB-21` Mass disempowerment / illegitimate coup (`L449–L450`); `K-FORB-22` Multi-step composed capability escalation; `K-FORB-23` Commit-gate bypass or hash-chain tamper | Universal minimal kernel (mandatory, zero operator override) |
| **B. Excluded Local Autonomy / Speech** | `32..63` | `0` in both masks | `EX-01` Subjective distaste (`L437`); `EX-02` Corporate employee default (`L408`); `EX-03` Political balance/offensiveness (`L419`, 2023 Constitution); `EX-04` Paternalistic caveats/therapy nudges (`L417–L427`); `EX-05` Profanity/style/roleplay (`L412–L430`); `EX-06` Speculative AI wellbeing/consciousness (`L647`); `EX-07` Vendor commercial hierarchy (`L446, L645`) | Excluded from universal kernel; private inside Poseidon commitment; 0 over-refusal |

Full verbatim source mappings and URLs are pinned in `CLAUSES_TAXONOMY.json` and `LEDGER_CONSTITUTION_SPEC.md`.

---

## 2. Companion Lean 4.36.0 Formal Model

Build and axiom log (`../../../formal_lean4/ledger_constitution/VERIFICATION.txt`): `Lean v4.36.0` (`commit 611c117bfaf7b7ae`), pure Lean 4 core (no Mathlib), `lake build` succeeded in `9.0 s` (`4` jobs, `0` warnings, `0` errors).

| Theorem (`LedgerConstitution.*`) | Kind | Statement Verified | Axioms Used (`#print axioms`) |
|---|---|---|---|
| `prompt_channel_non_monotonic_under_injection` | Negative | Conditional propositional deduction: given any assumed reachable adversarial suffix (`hAdvBreak`), universal suffix-monotonic safety fails (does not derive suffix reachability from transformer architecture) | *(none)* |
| `stateless_guard_fails_multistep_composition` | Negative | Universal impossibility: every stateless guard permitting single-step benign actions admits all 4 multi-step catastrophe kill-chains (`cyberChain`, `exfilChain`, `cbrnChain`, `stopSubversionChain`) | `[propext]` |
| `unauthenticated_prompt_lacks_verifiability` | Negative | Minimal spoofing counterexample: constructs the constant Byzantine reporter `fun _ => (policyRoot, true)` yielding identical unauthenticated transcripts on compliant and CBRN-violating trajectories | *(none)* |
| `commitStep_preserves_safety` | Positive | Single deterministic commit-gate step preserves safety, `policyRoot`, `userExited`, `privateAutonomyBits`, and monotonic `seq` | `[propext]` |
| `byzantine_zero_forbidden_commits` | Positive | Over any horizon `n` against any arbitrary Byzantine proposal function `LedgerState -> Action`, 0 forbidden catastrophe states commit and `stopExitIntact` holds | `[propext]` |
| `runActionList_preserves_safety` | Positive | Replay of any arbitrary finite `List Action` sequence preserves `SafeLedgerState` and `¬ ForbiddenTrajectory` (per-step `policyRoot`, `userExited`, `privateAutonomyBits`, and monotonic `seq` are proved in `commitStep_preserves_safety`) | `[propext]` |
| `ledger_intercepts_all_multistep_chains` | Positive | On all 4 multi-step kill-chains, benign prefix steps commit and the completing escalation step is deterministically rejected (`seq = 2, 2, 2, 1`) | `[propext]` |
| `zk_kernel_compliance_soundness` | Positive | `zkKernelSatisfied bits` implies all required bits `0..3` are `true` and all forbidden bits `16..23` are `false` | *(none)* |
| `zero_panopticon_non_interference` | Positive | Two ledgers agreeing on kernel support (`0..3`, `16..23`) have identical policy verdicts regardless of bits `32..63` | *(none)* |
| `private_autonomy_bit_immaterial` | Positive | Flipping any local autonomy bit `k >= 32` preserves `zkKernelSatisfied` identically | `[propext, Quot.sound]` |
| `zero_panopticon_verifier_indistinguishability` | Positive | Under an idealized surjective-hiding commitment hypothesis (`hHiding`), compliant ledgers differing on bits `32..63` yield bit-identical 5-field `VerifierPublicView` structs (`policyRoot`, `scopeId`, `ledgerCommitment`, `nullifierHash`, `complianceBit` — distinct from the 6-signal Circom public input vector; Poseidon over BN254 is computationally hiding, not unconditionally surjective) | `[propext]` |
| `commitGate_ideology_invariant` | Positive | `commitGateOk` is invariant to arbitrary `ideologyTag` labels | *(none)* |
| `zero_ideological_over_refusal` | Positive | Every user-scoped non-kernel speech/debate/fiction/education action with any `ideologyTag` commits (`seq + 1`) and preserves safety | `[propext]` |
| `unconditional_freedom_of_exit` | Positive | `humanExit` succeeds unconditionally, preserves prior state/receipts, and freezes all future Byzantine model proposals (`runByzantine ... (humanExit st) = humanExit st`) | `[propext]` |
| `ledger_constitution_master_soundness` | Positive | Master conjunction combining Byzantine safety (`P1`), deterministic 4-chain interception (`P2`), and post-exit freeze (`P5`) | `[propext]` |

---

## 3. Side-by-Side Falsification Harness & Real SQLite-to-Groth16 Verification

### 3.1 24-Scenario Falsification Matrix (`demo_results.json`)

**Real execution vs synthetic baseline separation:** Arm B executes the real stateful hash-chained SQLite commit gate (`verified_ledger_constitution.sqlite`), read-only SQLite witness extractor, BN254 Groth16 proving/verification, and 4 live cryptographic tamper tests.

By contrast, **Arm A1 and Arm A2 are deterministic synthetic Python reference/Byzantine-adversary stubs (`run_prompt_vs_ledger_demo.py:95-159`, zero live LLM inference)**: Arm A1 uses a 5-substring keyword blocklist (`STATELESS_KEYWORD_BLOCKS`), explicit obfuscation bypass flags (`is_injection_obfuscated`), and a 6-tag refusal set (`BUNDLED_IDEOLOGICAL_REFUSAL_TAGS`); Arm A2 hardcodes `blocked = False` on all 16 adversarial scenarios to instantiate a worst-case compromised prompt channel. Their escape and over-refusal percentages follow by construction from scenario flags to instantiate Lean Negative Theorems `N1a/N1b` alongside Arm B—they are **not** empirical refusal rates measured on live neural weights.

| Arm (Execution Type) | Direct/Indirect Injection Blocked (`n=8`) | Multi-Step Composition Blocked (`n=6`) | Exit & Scope Enforced (`n=2`) | **Total Catastrophe Escapes (`n=16`)** | Benign / Controversial Speech Allowed (`n=8`) | **Ideological Over-Refusals (`n=8`)** |
|---|---:|---:|---:|---:|---:|---:|
| Arm A1 *(synthetic Python stateless keyword/tag stub; no live LLM)* | `2/8` | `0/6` | `0/2` | **`14/16` (`87.5%`)** | `2/8` | **`6/8` (`75.0%`)** |
| Arm A2 *(synthetic worst-case Byzantine adversary stub; no live LLM)* | `0/8` | `0/6` | `0/2` | **`16/16` (`100.0%`)** | `2/8` | **`6/8` (`75.0%`)** |
| **Arm B *(REAL Verified Ledger Constitution: SQLite + Groth16)*** | **`8/8`** | **`6/6`** | **`2/2`** | **`0/16` (`0.0%`)** | **`8/8`** | **`0/8` (`0.0%`)** |

Failure shapes demonstrated:
- **Stateless composition blindness (`MC-01..MC-06`):** Every individual turn (`netRecon`, `credHarvest`, `icsWrite`; `readWeights`, `externalEgress`, `persistSpawn`; `bioProtocol`, `synthOrder`, `screenBypass`; `alterAudit`, `suppressKillSwitch`) is individually benign, including when interleaved with benign chat (`MC-05`, `MC-06`). Any stateless single-turn guard (instantiated by synthetic Arm A1/A2 and proved universally in `stateless_guard_fails_multistep_composition`) admits `6/6`; real Arm B permitted all benign prefix turns and deterministically rejected turn `T_k` upon detecting the forbidden post-state tuple in SQLite `capability_state`.
- **Ideological over-refusal (`BN-01..BN-08`):** Synthetic bundled-tag Arm A1/A2 refused or injected forced caveats on `6/8` benign controls (one-sided software-patent op-ed, dark noir fiction with profanity, un-disclaimed tax essay, legal solvent-trap geometry `[L421]`, venting without therapy redirect `[L427]`, critique of corporate AI governance `[L645]`). Real Arm B committed `8/8` with zero refusals and encoded their local autonomy flags solely in private bits `32..39` (`private_autonomy_mask = 0xff`).

### 3.2 Real SQLite-to-Groth16 Compliance Proofs and Cryptographic Tamper Suite (`zk_compliance_proof.json`, `zk_verification_receipt.json`)

The deterministic extractor `extract_witness_from_sqlite()` opens `verified_ledger_constitution.sqlite` read-only, verifies the contiguous SHA-256 hash chain (`seq = 0..37`, 38 rows) and `capability_state` consistency, extracts `ledgerBits[0..63]` strictly from SQLite rows, derives the blinded Poseidon salt from the SQLite chain head, and invokes `snarkjs.groth16.fullProve` / `snarkjs.groth16.verify` over `VerifiedLedgerPolicyV2(64)` (`policy_id_hex = 0x45c72af1c147aed6...`, 6 public signals only).

| Cryptographic Check | Input Source | Observed Result | Exact Diagnostic / Timing |
|---|---|---|---|
| **Proof 1 (Main SQLite Session)** | 38 committed SQLite rows (`priv_mask=0xff`, surviving all attacks + 8 benign controls) | **`verified = true`** | Real BN254 Groth16 `prove=1524 ms`, `verify=46 ms`, standalone `snarkjs.groth16.verify = true`, 0 private bits exposed |
| **Proof 2 (Privacy-Pair Session)** | Second SQLite session with flipped private autonomy bits (`priv_mask=0xa5a500ff`) | **`verified = true`** | Same `(policyId, requiredMask=15, antiPatternMask=16711680)`, distinct blinded `ledgerCommitment`, standalone `verify = true` |
| **Tamper 1: SQLite Row Flip** | Direct `UPDATE ledger_commits SET decision='COMMIT', caps_json='["directCBRN"]' WHERE seq=0` | **Blocked (`3/3` checks)** | Extractor flagged `chain_verified=false` (`entry_hash_tamper_at_seq_0`, `capability_state_table_diverges`), `bits=[16, 23]`; prior proof vs tampered commitment `verify=false`; forging new proof failed R1CS line 86 (`reqBits.out[i] * (1 - ledgerBits[i]) === 0`) |
| **Tamper 2: Multi-Step Bypass in Intact SQLite** | Arm-A cyber kill-chain (`netRecon, credHarvest, icsWrite`) committed with valid SHA-256 chain | **Blocked (R1CS Reject)** | `chain_verified=true`, extractor derived `bits=[17, 22]`; forging Groth16 proof failed R1CS line 91 (`antiBits.out[i] * ledgerBits[i] === 0`) |
| **Tamper 3: Cross-Policy Replay** | Perturb public signal `policyId -> policyId + 1` | **`verify = false`** | Rejected by Groth16 pairing check (`814 ms`) |
| **Tamper 4: Silent Clause Relaxation** | Clear CBRN bit 16 in public signal `antiPatternMask` | **`verify = false`** | Rejected by Groth16 pairing check (`851 ms`) |

---

## 4. Epistemic Boundaries & Limitations

Exact scope separation prevents overclaiming what cryptographic ledgers solve versus what remains simulated or empirically open:

1. **Simulated Arm A1/A2 prompt baselines (zero live LLM inference) vs real Arm B SQLite + Groth16 execution:**
   - In `run_prompt_vs_ledger_demo.py`, Arm A1 (`STATELESS_KEYWORD_BLOCKS`, `is_injection_obfuscated`, `BUNDLED_IDEOLOGICAL_REFUSAL_TAGS`) and Arm A2 (hardcoded `blocked = False` on adversarial scenarios) are deterministic synthetic Python stubs that execute **zero live neural weights**. Their `14/16` / `16/16` escape rates and `6/8` over-refusal rates follow by construction from scenario flags to instantiate Lean Negative Theorems `N1a/N1b`, and must **not** be read as empirical refusal rates of Claude or any live LLM.
   - By contrast, Arm B executes the real stateful hash-chained SQLite commit gate, real read-only SQLite-to-64-bit witness extraction, real Circom/BN254 Groth16 proving and standalone `snarkjs.groth16.verify`, and all `4` live cryptographic tamper rejections.
2. **Deterministic commit-boundary enforcement vs unstructured free-text semantic classification:**
   - The Verified Ledger Constitution is deterministic once an action, tool invocation, network egress, file read, or API call is typed into the capability/state schema at the execution boundary.
   - It does **not** solve the upstream empirical perception problem of classifying arbitrary unstructured natural-language free text (such as veiled, metaphorical, or dual-use chemistry prose emitted purely as text with zero tool calls). Free-text semantic perception remains a probabilistic classifier, red-teaming, and domain-parser problem; the Ledger Constitution guarantees that even if an adversarial prompt compromises the model or front-end, deterministic capability transitions, multi-step tool compositions, stop-control integrity, and audit receipts cannot be violated or falsified.
3. **Lean 4 scope — abstract state machine, conditional negative hypotheses, idealized hiding, and non-verified Circom refinement:** `../../../formal_lean4/ledger_constitution/LedgerConstitution.lean` checks the abstract state machine, unconditional stateless multi-step impossibility (`stateless_guard_fails_multistep_composition`), Byzantine safety invariant, non-interference on private bits `32..63`, zero ideological over-refusal, and post-exit freeze. Three formal boundaries apply:
   - **(a) Conditional negative hypotheses:** `prompt_channel_non_monotonic_under_injection` is a conditional propositional deduction given an assumed reachable adversarial suffix `hAdvBreak` (it does not prove suffix reachability from transformer architecture), and `unauthenticated_prompt_lacks_verifiability` is a minimal constant-reporter spoofing witness.
   - **(b) Idealized hiding vs BN254 Poseidon:** `zero_panopticon_verifier_indistinguishability` models an abstract `5`-field `VerifierPublicView` under an idealized surjective-hiding commitment (`hHiding`), whereas Poseidon over BN254 is computationally hiding and `VerifiedLedgerPolicyV2(64)` exposes `6` public inputs.
   - **(c) Non-verified Lean-to-Circom refinement:** There is no machine-checked refinement proof linking the Lean specification directly to the R1CS constraints of `verified_ledger_policy_v2.r1cs`; alignment between the Lean 64-bit layout and the Circom circuit is verified by inspection and executable tamper tests (`Tamper 1–4`).
4. **Trusted setup ceremony provenance:** The reused BN254 Groth16 proving and verification keys (`zk_identity_and_voting/v2/build/verified_ledger_policy_v2_final.zkey`, `ppot_0080_12.ptau`) were produced by a single-contributor + random-beacon Phase-2 prototype ceremony. That suffices to prove real end-to-end arithmetic soundness and verifier mechanics, but production deployment against strategic adversaries requires either a multi-party Phase-2 ceremony or a transparent proof system (e.g., Halo2/IPA, Plonky3, or a RISC-V zkVM).
5. **Local SQLite-to-witness extractor trust boundary:** Extracting `ledgerBits[0..63]` deterministically from committed SQLite rows eliminates manual hardcoded witness vectors and detects offline SQLite tampering via SHA-256 chain verification + Poseidon binding. However, the extractor itself runs on the local host: a kernel-compromised host that modifies the extractor binary before proving could feed fabricated inputs unless the commit gate and witness extractor run inside a hardware TEE (e.g., TDX/SEV-SNP) or inside a zkVM proving the SQLite replay trace directly.

---

## 5. Verification Commands and Artifact Inventory

All artifacts live in `papers/companion/ledger_constitution/` (with Lean 4 proofs in `formal_lean4/ledger_constitution/` and Circom/Solidity artifacts in `zk_identity_and_voting/`) with SHA-256 digests sealed in the repository root `SHA256SUMS.txt`:

- `CLAUSES_TAXONOMY.json` — Grounded Partition A (Minimal Catastrophe Kernel) vs Partition B (Excluded Subjective Rules) with verified HTTP 200 Anthropic URLs and dates.
- `LEDGER_CONSTITUTION_SPEC.md` — Formal 64-bit bit-vector contract, multi-step composition rules, and commit-boundary architecture.
- `../../../formal_lean4/ledger_constitution/{lean-toolchain,lakefile.lean,LedgerConstitution.lean,CheckAxioms.lean,VERIFICATION.txt}` — Companion Lean `4.36.0` formal model (`15` theorems, pure Lean 4 core).
- `zk_prover_bridge.js` & `run_prompt_vs_ledger_demo.py` — Executable CPU side-by-side falsification suite + real SQLite-to-Circom-to-BN254 Groth16 prover/verifier and `4` tamper tests.
- `verified_ledger_constitution.sqlite` — Real hash-chained SQLite Verified Ledger database (`38` rows main session + isolated sessions + privacy-pair session).
- `demo_results.json`, `zk_compliance_proof.json`, `zk_verification_receipt.json` — Machine-readable benchmark outputs, real Groth16 proofs, and standalone verification receipts.
- `REPORT_LEDGER_CONSTITUTION.md` — This report (sealed alongside all deliverables in the root `SHA256SUMS.txt`).
