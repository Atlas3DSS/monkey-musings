# Verified Ledger Constitution

> **Status: Pre-Release — Open Request for Independent Validation and Due Diligence**  
> **Author:** Atlas 3D  
> **License:** CC0 1.0 Universal (papers, taxonomy & specification); Apache-2.0 (Lean 4 proofs, Circom circuits & executable scripts).

Bundling catastrophic safety redlines with subjective stylistic and ideological defaults inside a natural-language prompt leaves multi-step tool compositions unguarded while causing over-refusals on benign speech. This pillar specifies and implements a minimal, non-ideological **Verified Ledger Constitution** derived from Anthropic's published January 22, 2026 CC0 Claude Constitution and Responsible Scaling Policy (`v1.0–v3.4`).

Universal catastrophic bounds (`bits 0..3` required invariants, `bits 16..23` forbidden catastrophe/escalation bounds) are enforced at a hash-chained SQLite commit gate proven via BN254 Groth16, while subjective defaults (`bits 32..63`) remain private to local human autonomy. Arm B executes real SQLite commit gating and Groth16 proving (`0/16` catastrophe escapes, `0/8` benign over-refusals, `4/4` tamper rejections), whereas comparator Arms A1/A2 are synthetic Python stubs rather than live LLM inference.

## Contents

- **[REPORT_LEDGER_CONSTITUTION.md](REPORT_LEDGER_CONSTITUTION.md)** — Full Pre-Release technical report with explicit `Epistemic Boundaries & Limitations` separating synthetic Arm A1/A2 stubs from real Arm B SQLite + BN254 Groth16 execution.
- **[CLAUSES_TAXONOMY.json](CLAUSES_TAXONOMY.json)** & **[LEDGER_CONSTITUTION_SPEC.md](LEDGER_CONSTITUTION_SPEC.md)** — Grounded clause partition and 64-bit contract (`requiredMask = 15`, `antiPatternMask = 16711680`).
- **[run_prompt_vs_ledger_demo.py](run_prompt_vs_ledger_demo.py)** & **[zk_prover_bridge.js](zk_prover_bridge.js)** — Executable 24-scenario CPU harness, read-only SQLite-to-64-bit witness extractor, and real BN254 Groth16 prover/verifier (`VerifiedLedgerPolicyV2(64)`).
- **[verified_ledger_constitution.sqlite](verified_ledger_constitution.sqlite)**, **[demo_results.json](demo_results.json)**, **[zk_compliance_proof.json](zk_compliance_proof.json)**, **[zk_verification_receipt.json](zk_verification_receipt.json)** — Sealed real SQLite ledger (`38` hash-chained rows), benchmark summary (`0/16` catastrophe escapes, `0/8` ideological over-refusals in Arm B), real BN254 Groth16 proofs (main + privacy-pair both verified `true`), and `4/4` live cryptographic tamper rejections.
- **Companion Lean 4.36.0 Formal Model (`15` theorems):** [`../../../formal_lean4/ledger_constitution/`](../../../formal_lean4/ledger_constitution/)
- **Circom Circuit & Solidity Verifier:** [`../../../zk_identity_and_voting/v2/`](../../../zk_identity_and_voting/v2/)
