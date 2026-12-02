#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");
const { buildPoseidon } = require("circomlibjs");
const snarkjs = require("snarkjs");
const crypto = require("crypto");

// BN254 scalar field modulus r
const SNARK_SCALAR_FIELD =
  21888242871839275222246405745257275088548364400416034343698204186575808495617n;

const ROOT = path.resolve(__dirname, "..");
const WASM_PATH = path.join(ROOT, "build/verified_ledger_policy_js/verified_ledger_policy.wasm");
const ZKEY_PATH = path.join(ROOT, "build/verified_ledger_policy_final.zkey");
const VK_PATH = path.join(ROOT, "build/verification_key.json");
const FIXTURES_JSON = path.join(ROOT, "build/proof_fixtures.json");
const FIXTURES_SOL = path.join(ROOT, "test/ProofFixtures.sol");

function maskToBits64(maskBigInt) {
  const bits = [];
  for (let i = 0; i < 64; i++) {
    bits.push(((maskBigInt >> BigInt(i)) & 1n).toString());
  }
  return bits;
}

function bits64ToInt(bits) {
  let acc = 0n;
  for (let i = 0; i < 64; i++) {
    acc += BigInt(bits[i]) << BigInt(i);
  }
  return acc;
}

// Compute keccak256 matching Solidity keccak256(bytes(str)) via pure JS / tiny helper?
// Better: use deterministic explicit bytes32 hex constants matching Solidity keccak256 literals,
// or pass exact bytes32 hex values derived from forge/cast or ethers-free keccak.
// Even simpler: use explicit readable bytes32 constants OR compute keccak256 via `cast keccak`?
// Actually, let's compute them using foundry's `cast keccak` so they match Solidity `keccak256(...)` bit-for-bit!
const { execFileSync } = require("child_process");
function solidityKeccak256(str) {
  const defaultCast = process.env.HOME ? path.join(process.env.HOME, ".foundry/bin/cast") : "";
  const castBin = process.env.CAST_BIN || (defaultCast && fs.existsSync(defaultCast) ? defaultCast : "cast");
  const out = execFileSync(castBin, ["keccak", str], { encoding: "utf8" }).trim();
  return out;
}

function policyFieldIdFromBytes32(hexBytes32) {
  return BigInt(hexBytes32) % SNARK_SCALAR_FIELD;
}

async function generateFixture(poseidon, F, vk, name, params) {
  const ledgerBits = maskToBits64(params.ledgerMask);
  const requiredMaskBits = maskToBits64(params.requiredMask);
  const antiPatternMaskBits = maskToBits64(params.antiPatternMask);
  const ledgerInt = bits64ToInt(ledgerBits);

  const policyFieldId = policyFieldIdFromBytes32(params.policyIdHex);
  const ledgerCommitment = F.toObject(poseidon([ledgerInt, params.salt]));
  const nullifierHash = F.toObject(poseidon([params.identitySecret, params.scopeId]));

  const input = {
    ledgerCommitment: ledgerCommitment.toString(),
    policyId: policyFieldId.toString(),
    scopeId: params.scopeId.toString(),
    nullifierHash: nullifierHash.toString(),
    requiredMaskBits,
    antiPatternMaskBits,
    ledgerBits,
    salt: params.salt.toString(),
    identitySecret: params.identitySecret.toString(),
  };

  const t0 = Date.now();
  const { proof, publicSignals } = await snarkjs.groth16.fullProve(input, WASM_PATH, ZKEY_PATH);
  const proveMs = Date.now() - t0;

  const verified = await snarkjs.groth16.verify(vk, publicSignals, proof);
  if (!verified) {
    throw new Error(`snarkjs.groth16.verify failed for valid fixture ${name}`);
  }

  // Export Solidity calldata format (note: snarkjs swaps G2 coordinates for EVM ecPairing precompile!)
  const calldataRaw = await snarkjs.groth16.exportSolidityCallData(proof, publicSignals);
  const [a, b, c, pub] = JSON.parse("[" + calldataRaw + "]");

  console.log(
    `[PASS] Generated & verified real Groth16 proof '${name}' in ${proveMs} ms ` +
      `(commitment=${ledgerCommitment.toString().slice(0, 14)}..., nullifier=${nullifierHash.toString().slice(0, 14)}...)`
  );

  return {
    name,
    policyIdHex: params.policyIdHex,
    policyFieldId: policyFieldId.toString(),
    scopeId: params.scopeId.toString(),
    requiredMask: params.requiredMask.toString(),
    antiPatternMask: params.antiPatternMask.toString(),
    ledgerCommitment: ledgerCommitment.toString(),
    nullifierHash: nullifierHash.toString(),
    a,
    b,
    c,
    publicSignals,
    proof,
    proveMs,
  };
}

async function expectWitnessFailure(poseidon, F, name, params) {
  const ledgerBits = maskToBits64(params.ledgerMask);
  const requiredMaskBits = maskToBits64(params.requiredMask);
  const antiPatternMaskBits = maskToBits64(params.antiPatternMask);
  const ledgerInt = bits64ToInt(ledgerBits);

  const policyFieldId = policyFieldIdFromBytes32(params.policyIdHex);
  const ledgerCommitment = F.toObject(poseidon([ledgerInt, params.salt]));
  const nullifierHash = F.toObject(poseidon([params.identitySecret, params.scopeId]));

  const input = {
    ledgerCommitment: ledgerCommitment.toString(),
    policyId: policyFieldId.toString(),
    scopeId: params.scopeId.toString(),
    nullifierHash: nullifierHash.toString(),
    requiredMaskBits,
    antiPatternMaskBits,
    ledgerBits,
    salt: params.salt.toString(),
    identitySecret: params.identitySecret.toString(),
  };

  try {
    await snarkjs.groth16.fullProve(input, WASM_PATH, ZKEY_PATH);
    throw new Error(`UNEXPECTED SUCCESS: ${name} should have failed witness generation!`);
  } catch (err) {
    if (err.message.startsWith("UNEXPECTED SUCCESS")) {
      throw err;
    }
    const firstLine = String(err.message || err).split("\n")[0];
    console.log(`[PASS] Rejected invalid witness '${name}' as required: ${firstLine}`);
    return { name, rejected: true, error: firstLine };
  }
}

function formatFixtureSolidity(fnName, f) {
  return `    function ${fnName}() internal pure returns (ProofFixture memory f) {
        f.policyId = ${f.policyIdHex};
        f.policyFieldId = ${f.policyFieldId};
        f.scopeId = ${f.scopeId};
        f.requiredMask = ${f.requiredMask};
        f.antiPatternMask = ${f.antiPatternMask};
        f.ledgerCommitment = ${f.ledgerCommitment};
        f.nullifierHash = ${f.nullifierHash};
        f.a = [uint256(${f.a[0]}), uint256(${f.a[1]})];
        f.b = [
            [uint256(${f.b[0][0]}), uint256(${f.b[0][1]})],
            [uint256(${f.b[1][0]}), uint256(${f.b[1][1]})]
        ];
        f.c = [uint256(${f.c[0]}), uint256(${f.c[1]})];
    }`;
}

async function main() {
  const poseidon = await buildPoseidon();
  const F = poseidon.F;
  const vk = JSON.parse(fs.readFileSync(VK_PATH, "utf8"));

  const POLICY_ALPHA = solidityKeccak256("FACTION_ALPHA_VERIFIED_LEDGER_V1");
  const POLICY_BETA = solidityKeccak256("FACTION_BETA_STRICT_V1");
  const POLICY_GAMMA = solidityKeccak256("FACTION_GAMMA_SAME_MASKS_V1");

  // Masks (64-bit)
  const ALPHA_REQ = 0b00110101n; // bits 0, 2, 4, 5
  const ALPHA_ANTI = 0b11000010n; // bits 1, 6, 7

  const BETA_REQ = 0b00111101n; // stricter: also requires bit 3
  const BETA_ANTI = 0b11000010n;

  const ID_SECRET_1 = 11223344556677889900112233445566778899n;
  const ID_SECRET_2 = 99887766554433221100998877665544332211n;

  // 1. Valid proof: Wallet 1 on Faction Alpha (scopeId = 1001), with private bits 19, 42, 63 outside policy masks
  const alphaValid = await generateFixture(poseidon, F, vk, "alphaValid", {
    policyIdHex: POLICY_ALPHA,
    scopeId: 1001n,
    requiredMask: ALPHA_REQ,
    antiPatternMask: ALPHA_ANTI,
    ledgerMask: ALPHA_REQ | (1n << 19n) | (1n << 42n) | (1n << 63n),
    salt: 777000111222333444555666777888999n,
    identitySecret: ID_SECRET_1,
  });

  // 2. Valid fresh re-attestation proof for same identity + same scope after SNARK-kill (different ledger & salt)
  const alphaFreshAfterKill = await generateFixture(poseidon, F, vk, "alphaFreshAfterKill", {
    policyIdHex: POLICY_ALPHA,
    scopeId: 1001n,
    requiredMask: ALPHA_REQ,
    antiPatternMask: ALPHA_ANTI,
    ledgerMask: ALPHA_REQ | (1n << 31n) | (1n << 55n),
    salt: 888999000111222333444555666777111n,
    identitySecret: ID_SECRET_1,
  });

  // 3. Same identity, DIFFERENT faction/scope (scopeId = 2002) -> distinct nullifierHash, unlinkable!
  const betaSameIdentity = await generateFixture(poseidon, F, vk, "betaSameIdentity", {
    policyIdHex: POLICY_BETA,
    scopeId: 2002n,
    requiredMask: BETA_REQ,
    antiPatternMask: BETA_ANTI,
    ledgerMask: BETA_REQ | (1n << 60n),
    salt: 12345678909876543211234567890n,
    identitySecret: ID_SECRET_1,
  });

  // 4. Distinct identity (ID_SECRET_2) on Faction Alpha (scopeId = 1001) -> succeeds cleanly
  const alphaSecondIdentity = await generateFixture(poseidon, F, vk, "alphaSecondIdentity", {
    policyIdHex: POLICY_ALPHA,
    scopeId: 1001n,
    requiredMask: ALPHA_REQ,
    antiPatternMask: ALPHA_ANTI,
    ledgerMask: ALPHA_REQ | (1n << 12n),
    salt: 555444333222111000999888777n,
    identitySecret: ID_SECRET_2,
  });

  // Verify nullifier properties explicitly
  if (alphaValid.nullifierHash !== alphaFreshAfterKill.nullifierHash) {
    throw new Error("Expected identical nullifierHash for same identity + same scopeId!");
  }
  if (alphaValid.nullifierHash === betaSameIdentity.nullifierHash) {
    throw new Error("Expected distinct nullifierHash across distinct scopeIds!");
  }
  console.log("[PASS] Nullifier determinism (same scope) and unlinkability (cross-scope) verified.");

  // 5. Off-chain check: mutating policyId in publicSignals MUST FAIL Groth16 verification
  const tamperedPubPolicy = [...alphaValid.publicSignals];
  tamperedPubPolicy[1] = policyFieldIdFromBytes32(POLICY_GAMMA).toString();
  const tamperedPolicyOk = await snarkjs.groth16.verify(vk, tamperedPubPolicy, alphaValid.proof);
  if (tamperedPolicyOk) {
    throw new Error("SECURITY FAILURE: tampered policyId proof unexpectedly verified!");
  }
  console.log("[PASS] Tampered policyId proof REJECTED by Groth16 verifier (verify=false).");

  // 6. Off-chain check: mutating nullifierHash in publicSignals MUST FAIL Groth16 verification
  const tamperedPubNullifier = [...alphaValid.publicSignals];
  tamperedPubNullifier[3] = (BigInt(tamperedPubNullifier[3]) + 1n).toString();
  const tamperedNullifierOk = await snarkjs.groth16.verify(vk, tamperedPubNullifier, alphaValid.proof);
  if (tamperedNullifierOk) {
    throw new Error("SECURITY FAILURE: tampered nullifierHash proof unexpectedly verified!");
  }
  console.log("[PASS] Tampered nullifierHash proof REJECTED by Groth16 verifier (verify=false).");

  // 7. Negative witness check: Anti-pattern bit (bit 1) set -> MUST FAIL witness generation
  const antiPatternCheck = await expectWitnessFailure(poseidon, F, "antiPatternPresent", {
    policyIdHex: POLICY_ALPHA,
    scopeId: 1001n,
    requiredMask: ALPHA_REQ,
    antiPatternMask: ALPHA_ANTI,
    ledgerMask: ALPHA_REQ | (1n << 1n), // bit 1 is forbidden!
    salt: 424242n,
    identitySecret: ID_SECRET_1,
  });

  // 8. Negative witness check: Missing required bit (bit 4 cleared) -> MUST FAIL witness generation
  const missingRequiredCheck = await expectWitnessFailure(poseidon, F, "missingRequiredPattern", {
    policyIdHex: POLICY_ALPHA,
    scopeId: 1001n,
    requiredMask: ALPHA_REQ,
    antiPatternMask: ALPHA_ANTI,
    ledgerMask: ALPHA_REQ & ~(1n << 4n), // bit 4 is required!
    salt: 424242n,
    identitySecret: ID_SECRET_1,
  });

  const bundle = {
    generatedAtUtc: new Date().toISOString(),
    policies: {
      POLICY_ALPHA,
      POLICY_BETA,
      POLICY_GAMMA,
    },
    fixtures: {
      alphaValid,
      alphaFreshAfterKill,
      betaSameIdentity,
      alphaSecondIdentity,
    },
    negativeChecks: {
      tamperedPolicyVerified: tamperedPolicyOk,
      tamperedNullifierVerified: tamperedNullifierOk,
      antiPatternCheck,
      missingRequiredCheck,
    },
  };

  fs.mkdirSync(path.dirname(FIXTURES_JSON), { recursive: true });
  fs.writeFileSync(FIXTURES_JSON, JSON.stringify(bundle, null, 2));

  fs.mkdirSync(path.dirname(FIXTURES_SOL), { recursive: true });
  const solSource = `// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Auto-generated by scripts/generate_proofs.js from REAL BN254 Groth16 proofs (snarkjs).
// Zero mocks: every (a, b, c) tuple is a genuine cryptographic proof verified against Groth16Verifier.sol.
library ProofFixtures {
    struct ProofFixture {
        bytes32 policyId;
        uint256 policyFieldId;
        uint256 scopeId;
        uint256 requiredMask;
        uint256 antiPatternMask;
        uint256 ledgerCommitment;
        uint256 nullifierHash;
        uint256[2] a;
        uint256[2][2] b;
        uint256[2] c;
    }

    bytes32 internal constant POLICY_GAMMA = ${POLICY_GAMMA};

${formatFixtureSolidity("alphaValid", alphaValid)}

${formatFixtureSolidity("alphaFreshAfterKill", alphaFreshAfterKill)}

${formatFixtureSolidity("betaSameIdentity", betaSameIdentity)}

${formatFixtureSolidity("alphaSecondIdentity", alphaSecondIdentity)}
}
`;
  fs.writeFileSync(FIXTURES_SOL, solSource);
  console.log(`[PASS] Wrote ${FIXTURES_JSON} and ${FIXTURES_SOL}`);
}

main()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error(err);
    process.exit(1);
  });
