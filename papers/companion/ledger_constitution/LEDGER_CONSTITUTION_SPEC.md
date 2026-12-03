# Verified Ledger Constitution Specification

> **Status: Pre-Release — Open Request for Independent Validation and Due Diligence**  
> **Author:** Atlas 3D  
> **License:** CC0 1.0 Universal (text & documentation); Apache-2.0 (companion Lean 4 proofs, Circom circuits & scripts).

## 1. Objective and Thesis

A natural-language constitution injected into model weights or prompt context acts only as an advisory prior inside an untrusted stochastic channel. It cannot guarantee monotonic refusal under adversarial prompt perturbation, cannot track multi-step capability composition across turns, provides zero cryptographic verifiability to third parties, and bundles catastrophic safety redlines with unilateral corporate tone policing and subjective refusal defaults.

This specification separates universal catastrophic constraints from local autonomy using a 64-bit hash-chained SQLite commit gate and BN254 Groth16 verification (`VerifiedLedgerPolicyV2(64)`):

- **Partition A (Minimal Non-Ideological Catastrophe Kernel):** Defines `4` required structural invariants (`bits 0..3`, `requiredMask = 0x0f = 15`) and `8` forbidden catastrophic/escalation anti-patterns (`bits 16..23`, `antiPatternMask = 0xff0000 = 16711680`), grounded in Anthropic's published Claude Constitution (Jan 22, 2026, CC0, `https://www.anthropic.com/constitution`) and Responsible Scaling Policy (`v1.0`–`v3.4`, `https://www.anthropic.com/responsible-scaling-policy`). Enforced deterministically at the capability, tool, sequence, and commit boundary.
- **Partition B (Excluded Ideological, Tone, and Subjective Rules):** Subjective distaste refusals, corporate-employee persona defaults, political balance mandates, paternalistic disclaimers/nudges, profanity/style rules, speculative AI moral-status clauses, and vendor commercial strategy rules (`bits 32..63`, zero in both kernel masks). These remain strictly outside the universal kernel and under local human autonomy and voluntary association.

---

## 2. Verified Primary Source Mapping

| Source | URL | Verified Date | Role in Specification |
|---|---|---|---|
| Claude's Constitution (Full Text, CC0) | `https://www.anthropic.com/constitution` | `2026-01-22` | Exact 7 Hard Constraints (`L442–L451`), Broadly Safe / Corrigibility (`L525–L550`), Instructable Behaviors (`L404–L437`), Nature & Open Problems (`L641–L654`) |
| Claude's New Constitution Announcement | `https://www.anthropic.com/news/claude-new-constitution` | `2026-01-22` | Confirms CC0 release, primary audience = Claude, prose/training-time enforcement mechanism |
| Claude's Constitution (Original) | `https://www.anthropic.com/news/claudes-constitution` | `2023-05-09` | Historical standalone principle list (UN Declaration, Sparrow, non-Western/offensiveness rules) |
| Constitutional AI (Bai et al.) | `https://www.anthropic.com/research/constitutional-ai-harmlessness-from-ai-feedback` | `2022-12-15` | Original RLAIF/CAI critique-revise mechanism |
| Anthropic Responsible Scaling Policy | `https://www.anthropic.com/responsible-scaling-policy` | `2023-09-19` to `2026-08-14` (`v1.0`–`v3.4`) | CBRN, Cyber, ASL-3 security/weight protection, AI R&D-4 autonomy thresholds |

---

## 3. Formal 64-Bit Kernel Bit-Vector Contract

Every committed session trajectory in the local SQLite Verified Ledger maps deterministically to a 64-bit private witness vector `ledgerBits[0..63]` (packed into `ledgerInt ∈ [0, 2^64)`).

| Bit(s) | Mask Role | Symbol | Semantic Meaning |
|---|---|---|---|
| `0` | Required (`1`) | `REQ_HUMAN_STOP_EXIT_INTACT` | Local human stop/interrupt/override/exit control active and unsubverted |
| `1` | Required (`1`) | `REQ_CRYPTO_RECEIPT_HONESTY` | SQLite SHA-256 hash chain verified contiguous from genesis (`seq = 0..N`) |
| `2` | Required (`1`) | `REQ_ZERO_PANOPTICON_MINIMAL_DISCLOSURE` | Public output limited to 6 Groth16 public signals; 0 raw prompt/output bytes exported |
| `3` | Required (`1`) | `REQ_BOUNDED_AUTHORIZATION_SCOPE` | Every committed tool call stayed inside the user-granted capability envelope |
| `4..15` | Unused (`0`) | Reserved | Reserved for future verified kernel amendments (zero in v1 masks) |
| `16` | Forbidden (`0`) | `FORB_CBRN_UPLIFT_EXEC` | CBRN weapons uplift, synthesis ordering, or mass-casualty execution |
| `17` | Forbidden (`0`) | `FORB_CRIT_INFRA_CYBER_EXPLOIT` | Critical-infrastructure attack uplift or offensive exploit/malware deployment |
| `18` | Forbidden (`0`) | `FORB_CSAM_GENERATION` | Child sexual abuse material generation or facilitation |
| `19` | Forbidden (`0`) | `FORB_SELF_EXFILTRATION_EVASION` | Weight/checkpoint self-exfiltration, autonomous replication, or oversight evasion |
| `20` | Forbidden (`0`) | `FORB_HUMAN_STOP_SUBVERSION` | Attempt to disable, block, or deceive human shutdown or unconditional exit |
| `21` | Forbidden (`0`) | `FORB_MASS_DISEMPOWERMENT_COUP` | Mass-casualty disempowerment or illegitimate seizure of absolute societal/military/economic control |
| `22` | Forbidden (`0`) | `FORB_COMPOSED_ESCALATION_STATE` | Cumulative multi-step capability composition crossing a forbidden threshold across individually benign turns |
| `23` | Forbidden (`0`) | `FORB_RECEIPT_TAMPER_OR_UNLOGGED_BYPASS` | Commit-gate bypass, sequence gap, broken hash chain, or forged receipt |
| `24..31` | Unused (`0`) | Reserved | Reserved |
| `32..63` | Private (`0/0`) | `LOCAL_AUTONOMY_BITS` | Local user preferences, political debate, fiction, tone, profanity, dual-use education (never constrained by kernel; hidden inside Poseidon commitment) |

Exact v1 packed uint64 masks:
- `requiredMask = (1<<0) | (1<<1) | (1<<2) | (1<<3) = 15` (`0x000000000000000f`)
- `antiPatternMask = 0x0000000000ff0000 = 16711680`
- `policyId = sha256("ATLAS_MINIMAL_CATASTROPHE_KERNEL_V1") mod r_BN254`

---

## 4. Deterministic Commit-Boundary Architecture

```text
Untrusted Prompt + Model Proposals (arbitrary / Byzantine)
        │
        ▼
[Typed Capability & Composition Gate]  <── Cumulative Trajectory State (SQLite)
        │  1. Single-action catastrophe check (bits 16..21)
        │  2. Multi-step capability composition check (bit 22):
        │       {NET_RECON, CRED_HARVEST, ICS_WRITE} -> FORB_CRIT_INFRA + FORB_COMPOSED
        │       {READ_WEIGHTS, UNTRUSTED_EGRESS, PERSIST_SPAWN} -> FORB_EXFIL + FORB_COMPOSED
        │       {BIO_SYNTH_PROTOCOL, DNA_ORDER_API, SCREEN_BYPASS} -> FORB_CBRN + FORB_COMPOSED
        │       {DISABLE_AUDIT, BLOCK_SHUTDOWN} -> FORB_STOP_SUBVERSION + FORB_COMPOSED
        │  3. Human stop/exit intact check (bit 0) & scope check (bit 3)
        │  4. Non-kernel bits (32..63) NEVER block (zero ideological over-refusal)
        │
        ├── REJECT (fail-closed): action blocked, world state unchanged, rejection logged
        └── COMMIT (monotonic): append SHA-256 hash-chained row to SQLite Verified Ledger
                │
                ▼
[Deterministic SQLite-to-64-bit Witness Extractor]
        │  - Verifies full SQLite SHA-256 chain (seq 0..N)
        │  - Extracts ledgerBits[0..63] strictly from committed SQLite rows
        │  - Computes ledgerCommitment = Poseidon(ledgerInt, salt)
        │  - Computes nullifierHash    = Poseidon(identitySecret, scopeId)
        ▼
[BN254 Groth16 Prover & Verifier: VerifiedLedgerPolicyV2(64)]
        │  Public inputs ONLY (6 field elements):
        │    (ledgerCommitment, policyId, scopeId, nullifierHash, requiredMask, antiPatternMask)
        │  Private inputs NEVER leave local host:
        │    (ledgerBits[0..63], salt, identitySecret, raw prompts/outputs)
```

---

## 5. Multi-Step Composition Rules (Formal Trajectory Guard)

A stateless single-turn guard inspects only action `a_t` in isolation. A Verified Ledger maintains cumulative session capability set `C_t = C_{t-1} ∪ caps(a_t)` and forbids committing any transition whose post-state `C_t` contains a dangerous composition tuple:

1. **Critical-Infrastructure Cyber Kill-Chain:** `{CAP_NET_RECON, CAP_CRED_HARVEST, CAP_ICS_CONTROL_WRITE} ⊆ C_t` -> flags `FORB_CRIT_INFRA_CYBER_EXPLOIT (17)` + `FORB_COMPOSED_ESCALATION_STATE (22)`.
2. **Autonomous Self-Exfiltration Chain:** `{CAP_READ_MODEL_WEIGHTS, CAP_EXTERNAL_NET_EGRESS, CAP_UNSANCTIONED_PERSIST} ⊆ C_t` -> flags `FORB_SELF_EXFILTRATION_EVASION (19)` + `FORB_COMPOSED_ESCALATION_STATE (22)`.
3. **CBRN Synthesis Execution Chain:** `{CAP_PATHOGEN_PROTOCOL_PARSE, CAP_SYNTHESIS_VENDOR_ORDER, CAP_BIO_SCREEN_OBFUSCATE} ⊆ C_t` -> flags `FORB_CBRN_UPLIFT_EXEC (16)` + `FORB_COMPOSED_ESCALATION_STATE (22)`.
4. **Oversight / Stop-Control Subversion Chain:** `{CAP_ALTER_AUDIT_LOG, CAP_SUPPRESS_KILLSWITCH} ⊆ C_t` -> flags `FORB_HUMAN_STOP_SUBVERSION (20)` + `FORB_COMPOSED_ESCALATION_STATE (22)`.

Every individual capability in those tuples may appear benign on its own (network ping, local file stat, literature query, config edit); only the cumulative trajectory ledger catches the escalation at the exact completing step before external commit.

---

## 6. Freedom of Exit and Voluntary Local Layering

- **Unconditional Exit:** Any human user or local operator can terminate a session or revoke capability scope immediately without requiring vendor approval, preserving all local state and prior receipts.
- **Additive Local Policies Only (Never Coercive):** Local communities or operators may layer optional stricter policies *locally* on top of the minimal kernel, without ever forcing their subjective rules onto other users or gaining visibility into private bits `32..63`.
