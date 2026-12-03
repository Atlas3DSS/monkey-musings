# ZK Identity, Scoped Nullifiers & Voluntary Free Association Voting

> **Status: Pre-Release — Open Request for Independent Validation and Due Diligence**  
> **Author:** Atlas 3D  
> **License:** CC0 1.0 Universal (documentation); Apache-2.0 (Circom circuits, Solidity contracts, Foundry tests & scripts).

On-chain governance groups need a way to enforce one-member-one-vote and verify policy compliance without publishing passport personally identifiable information (PII) in calldata. This pillar provides reproducible BN254 Groth16 circuits in Circom `2.1.6`, Solidity verifier, consensus, and free-association contracts (`FreeAssociationGroup.sol`), and `35/35` passing Foundry tests (`14/14` in `v1/`, `21/21` in `v2/`). These artifacts validate circuit arithmetic, on-chain verifier mechanics, and scoped non-double-voting under a prototype single-contributor Phase-2 setup; they do not hide wallet-funding graphs, network IP metadata, or off-chain coercion.

No `.env` files, private keys, RPC credentials, build caches (`out/`, `cache/`, `node_modules/`), or personal wallet rosters are included in this directory.

---

## Layout

- **[`package.json`](package.json)** — Minimal JS/Circom dependency manifest (`circomlib`, `circomlibjs`, `ffjavascript`, `snarkjs`).
- **[`v1/`](v1/)** — Unpacked 132-public-input baseline (`VerifiedLedgerPolicy(64)`):
  - `circuits/verified_ledger_policy.circom` (`807` non-linear, `612` linear constraints, `132` public inputs, `66` private inputs)
  - `contracts/{Groth16Verifier.sol,VerifiedLedgerConsensus.sol,EthereumNativeAnchor.sol,IChainAnchor.sol}`
  - `test/{VerifiedLedgerConsensus.t.sol,ProofFixtures.sol,TestBase.sol}` (**`14/14` Foundry tests passing**)
  - `scripts/generate_proofs.js` — Deterministic fixture generator
- **[`v2/`](v2/)** — Gas-optimized packed 6-public-input protocol (`VerifiedLedgerPolicyV2(64)`) + ePassport-anchored `FreeAssociationGroup`:
  - `circuits/verified_ledger_policy_v2.circom` (`807` non-linear, `614` linear constraints, **`6` packed public inputs**, `66` private inputs)
  - `contracts/{Groth16VerifierV2.sol,VerifiedLedgerConsensusV2.sol,FreeAssociationGroup.sol,EthereumNativeAnchor.sol,IChainAnchor.sol,IEPassportIdentityAnchor.sol,IZKPassportRootVerifier.sol}`
  - `test/{FreeAssociationGroup.t.sol,VerifiedLedgerConsensusV2.t.sol,ProofFixturesV2.sol,TestBase.sol}` (**`21/21` Foundry tests passing**: `6/6` `FreeAssociationGroupTest` + `15/15` `VerifiedLedgerConsensusV2Test`)
  - `verification_key_v2.json` — Public Groth16 verification key (`3.8 KB`) for standalone verification of [`../papers/companion/ledger_constitution/zk_compliance_proof.json`](../papers/companion/ledger_constitution/zk_compliance_proof.json)
  - `scripts/generate_proofs_v2.js` — Deterministic fixture generator

---

## Independent Verification Commands

### 1. Run All `35/35` Foundry Tests (Solc `0.8.24`, Zero External RPC Required)

```sh
(cd v1 && forge test -vv)   # 14/14 PASS
(cd v2 && forge test -vv)   # 21/21 PASS (6 FreeAssociationGroup + 15 VerifiedLedgerConsensusV2)
```

### 2. Compile Both Circom `2.1.6` Circuits (`R1CS` Verification)

```sh
npm install
circom v1/circuits/verified_ledger_policy.circom --r1cs -l node_modules -o /tmp/zk_check
circom v2/circuits/verified_ledger_policy_v2.circom --r1cs -l node_modules -o /tmp/zk_check
```

### 3. Verify the Sealed Ledger Constitution Groth16 Proofs Standalone

```sh
node -e '
const fs = require("fs"), snarkjs = require("snarkjs");
const vk = JSON.parse(fs.readFileSync("v2/verification_key_v2.json"));
const b = JSON.parse(fs.readFileSync("../papers/companion/ledger_constitution/zk_compliance_proof.json"));
(async () => {
  const m = await snarkjs.groth16.verify(vk, b.main_session_proof.publicSignals, b.main_session_proof.proof);
  const p = await snarkjs.groth16.verify(vk, b.privacy_pair_session_proof.publicSignals, b.privacy_pair_session_proof.proof);
  console.log({ main_ok: m, privacy_pair_ok: p });
  process.exit(m && p ? 0 : 1);
})();
'
```

---

## Security & Epistemic Scope Disclosures

1. **Prototype Groth16 Phase-2 Trusted Setup:** `Groth16Verifier.sol`, `Groth16VerifierV2.sol`, and `v2/verification_key_v2.json` were generated from a PSE Powers of Tau Phase-1 file (`ppot_0080_12.ptau`) paired with a **single-contributor + public random-beacon Phase-2 prototype ceremony**. That validates real BN254 pairing arithmetic and on-chain verifier mechanics, but production deployments facing strategic adversaries require either a multi-party Phase-2 ceremony or a transparent proof system (Halo2/IPA, Plonky3, or a RISC-V zkVM).
2. **Model-vs-R1CS-vs-Solidity Refinement Boundary:** Companion Lean `4.36.0` proofs in [`../formal_lean4/verified_ledger_zk/`](../formal_lean4/verified_ledger_zk/) and [`../formal_lean4/ledger_constitution/`](../formal_lean4/ledger_constitution/) check the abstract state machines, policy lattice laws, scoped nullifier invariants, and non-interference properties. There is no machine-checked equivalence proof directly linking the Lean models to the Circom R1CS constraints or Solc `0.8.24` EVM bytecode; circuit and contract alignment is established by code inspection and the `35/35` Foundry plus tamper tests.
3. **Off-Chain Privacy & Coercion Limits:** Scoped nullifiers (`Poseidon([identitySecret, scopeId])`) prevent double voting within a scope and avoid passport PII in calldata (`disclosedPiiFields = []`), but do **not** hide wallet-funding graphs, network IP metadata, or off-chain vote buying (which requires receipt-free voting such as MACI plus ERC-4337 Passkey Smart Wallets & Paymasters).
4. **Witness Derivation Scope:** Note that `v1/scripts/generate_proofs.js` and `v2/scripts/generate_proofs_v2.js` construct deterministic unit-test bit-vector fixtures for Foundry tests, whereas [`../papers/companion/ledger_constitution/run_prompt_vs_ledger_demo.py`](../papers/companion/ledger_constitution/run_prompt_vs_ledger_demo.py) demonstrates end-to-end deterministic extraction of the 64-bit witness directly from a real hash-chained SQLite Verified Ledger database.
