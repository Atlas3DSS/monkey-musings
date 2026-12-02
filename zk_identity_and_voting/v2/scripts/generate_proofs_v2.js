#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");

const ETH_ROOT = path.resolve(__dirname, "../..");
const V2_ROOT = path.resolve(__dirname, "..");

const { buildPoseidon } = require(path.join(ETH_ROOT, "node_modules/circomlibjs"));
const snarkjs = require(path.join(ETH_ROOT, "node_modules/snarkjs"));

// BN254 scalar field modulus r
const SNARK_SCALAR_FIELD =
  21888242871839275222246405745257275088548364400416034343698204186575808495617n;

const WASM_PATH = path.join(V2_ROOT, "build/verified_ledger_policy_v2_js/verified_ledger_policy_v2.wasm");
const ZKEY_PATH = path.join(V2_ROOT, "build/verified_ledger_policy_v2_final.zkey");
const VK_PATH = path.join(V2_ROOT, "build/verification_key_v2.json");
const FIXTURES_JSON = path.join(V2_ROOT, "build/proof_fixtures_v2.json");
const FIXTURES_SOL = path.join(V2_ROOT, "test/ProofFixturesV2.sol");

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

function solidityKeccak256(str) {
  const defaultCast = process.env.HOME ? path.join(process.env.HOME, ".foundry/bin/cast") : "";
  const castBin = process.env.CAST_BIN || (defaultCast && fs.existsSync(defaultCast) ? defaultCast : "cast");
  return execFileSync(castBin, ["keccak", str], { encoding: "utf8" }).trim();
}

function policyFieldIdFromBytes32(hexBytes32) {
  return BigInt(hexBytes32) % SNARK_SCALAR_FIELD;
}

async function generateFixture(poseidon, F, vk, name, params) {
  const ledgerBits = maskToBits64(params.ledgerMask);
  const ledgerInt = bits64ToInt(ledgerBits);

  const policyFieldId = policyFieldIdFromBytes32(params.policyIdHex);
  const ledgerCommitment = F.toObject(poseidon([ledgerInt, params.salt]));
  const nullifierHash = F.toObject(poseidon([params.identitySecret, params.scopeId]));

  // V2 circuit: ONLY 6 public inputs (requiredMask and antiPatternMask are packed uint64!)
  const input = {
    ledgerCommitment: ledgerCommitment.toString(),
    policyId: policyFieldId.toString(),
    scopeId: params.scopeId.toString(),
    nullifierHash: nullifierHash.toString(),
    requiredMask: params.requiredMask.toString(),
    antiPatternMask: params.antiPatternMask.toString(),
    ledgerBits,
    salt: params.salt.toString(),
    identitySecret: params.identitySecret.toString(),
  };

  const t0 = Date.now();
  const { proof, publicSignals } = await snarkjs.groth16.fullProve(input, WASM_PATH, ZKEY_PATH);
  const proveMs = Date.now() - t0;

  if (publicSignals.length !== 6) {
    throw new Error(`Expected exactly 6 public signals in V2, got ${publicSignals.length}`);
  }

  const verified = await snarkjs.groth16.verify(vk, publicSignals, proof);
  if (!verified) {
    throw new Error(`snarkjs.groth16.verify failed for valid V2 fixture ${name}`);
  }

  // Export Solidity calldata format (snarkjs swaps G2 coordinates for EVM ecPairing precompile)
  const calldataRaw = await snarkjs.groth16.exportSolidityCallData(proof, publicSignals);
  const [a, b, c, pub] = JSON.parse("[" + calldataRaw + "]");

  console.log(
    `[PASS] Generated & verified real V2 Groth16 proof '${name}' (6 public inputs) in ${proveMs} ms ` +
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
    pubHex: pub,
    publicSignals,
    proof,
    proveMs,
  };
}

async function expectWitnessFailure(poseidon, F, name, params) {
  const ledgerBits = maskToBits64(params.ledgerMask);
  const ledgerInt = bits64ToInt(ledgerBits);

  const policyFieldId = policyFieldIdFromBytes32(params.policyIdHex);
  const ledgerCommitment = F.toObject(poseidon([ledgerInt, params.salt]));
  const nullifierHash = F.toObject(poseidon([params.identitySecret, params.scopeId]));

  const input = {
    ledgerCommitment: ledgerCommitment.toString(),
    policyId: policyFieldId.toString(),
    scopeId: params.scopeId.toString(),
    nullifierHash: nullifierHash.toString(),
    requiredMask: params.requiredMask.toString(),
    antiPatternMask: params.antiPatternMask.toString(),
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
    console.log(`[PASS] Rejected invalid V2 witness '${name}' as required: ${firstLine}`);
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

  const POLICY_ALPHA = solidityKeccak256("FACTION_ALPHA_VERIFIED_LEDGER_V2");
  const POLICY_BETA = solidityKeccak256("FACTION_BETA_STRICT_V2");
  const POLICY_GAMMA = solidityKeccak256("FACTION_GAMMA_SAME_MASKS_V2");
  const POLICY_EPASSPORT_GENESIS = solidityKeccak256("ATLAS3D_GENESIS_US_EPASSPORT_POLICY_V2");

  // Masks (64-bit, including high bit 62 in Alpha to prove full uint64 Num2Bits(64) coverage)
  const ALPHA_REQ = 0b00110101n | (1n << 62n); // bits 0, 2, 4, 5, 62
  const ALPHA_ANTI = 0b11000010n | (1n << 61n); // bits 1, 6, 7, 61

  const BETA_REQ = 0b00111101n | (1n << 62n); // stricter: also requires bit 3
  const BETA_ANTI = 0b11000010n | (1n << 61n);

  const GENESIS_REQ = 0b00110101n; // bits 0, 2, 4, 5
  const GENESIS_ANTI = 0b11000010n; // bits 1, 6, 7

  const ID_SECRET_1 = 11223344556677889900112233445566778899n;
  const ID_SECRET_2 = 99887766554433221100998877665544332211n;
  const ID_SECRET_ATLAS3D_GENESIS = 31415926535897932384626433832795028841n;

  // 1. Valid proof: Wallet 1 on Faction Alpha (scopeId = 1001)
  const alphaValid = await generateFixture(poseidon, F, vk, "alphaValid", {
    policyIdHex: POLICY_ALPHA,
    scopeId: 1001n,
    requiredMask: ALPHA_REQ,
    antiPatternMask: ALPHA_ANTI,
    ledgerMask: ALPHA_REQ | (1n << 19n) | (1n << 42n) | (1n << 63n),
    salt: 777000111222333444555666777888999n,
    identitySecret: ID_SECRET_1,
  });

  // 2. Valid fresh re-attestation proof for same identity + same scope after SNARK-kill
  const alphaFreshAfterKill = await generateFixture(poseidon, F, vk, "alphaFreshAfterKill", {
    policyIdHex: POLICY_ALPHA,
    scopeId: 1001n,
    requiredMask: ALPHA_REQ,
    antiPatternMask: ALPHA_ANTI,
    ledgerMask: ALPHA_REQ | (1n << 31n) | (1n << 55n),
    salt: 888999000111222333444555666777111n,
    identitySecret: ID_SECRET_1,
  });

  // 3. Same identity, DIFFERENT faction/scope (scopeId = 2002) -> distinct nullifierHash, unlinkable
  const betaSameIdentity = await generateFixture(poseidon, F, vk, "betaSameIdentity", {
    policyIdHex: POLICY_BETA,
    scopeId: 2002n,
    requiredMask: BETA_REQ,
    antiPatternMask: BETA_ANTI,
    ledgerMask: BETA_REQ | (1n << 60n),
    salt: 12345678909876543211234567890n,
    identitySecret: ID_SECRET_1,
  });

  // 4. Distinct identity (ID_SECRET_2) on Faction Alpha (scopeId = 1001)
  const alphaSecondIdentity = await generateFixture(poseidon, F, vk, "alphaSecondIdentity", {
    policyIdHex: POLICY_ALPHA,
    scopeId: 1001n,
    requiredMask: ALPHA_REQ,
    antiPatternMask: ALPHA_ANTI,
    ledgerMask: ALPHA_REQ | (1n << 12n),
    salt: 555444333222111000999888777n,
    identitySecret: ID_SECRET_2,
  });

  // 5. Genesis ePassport-anchored policy proof (for atlas3d.eth ePassport human-uniqueness test + UI)
  const genesisEPassportValid = await generateFixture(poseidon, F, vk, "genesisEPassportValid", {
    policyIdHex: POLICY_EPASSPORT_GENESIS,
    scopeId: 7777n,
    requiredMask: GENESIS_REQ,
    antiPatternMask: GENESIS_ANTI,
    ledgerMask: GENESIS_REQ | (1n << 16n) | (1n << 48n),
    salt: 20261130000111222333444555666777n,
    identitySecret: ID_SECRET_ATLAS3D_GENESIS,
  });

  // 6. Fresh re-attestation for genesis ePassport-anchored policy after SNARK-kill
  const genesisEPassportFresh = await generateFixture(poseidon, F, vk, "genesisEPassportFresh", {
    policyIdHex: POLICY_EPASSPORT_GENESIS,
    scopeId: 7777n,
    requiredMask: GENESIS_REQ,
    antiPatternMask: GENESIS_ANTI,
    ledgerMask: GENESIS_REQ | (1n << 24n) | (1n << 50n),
    salt: 20261130999888777666555444333222n,
    identitySecret: ID_SECRET_ATLAS3D_GENESIS,
  });

  // Verify nullifier determinism and unlinkability
  if (alphaValid.nullifierHash !== alphaFreshAfterKill.nullifierHash) {
    throw new Error("Expected identical nullifierHash for same identity + same scopeId!");
  }
  if (alphaValid.nullifierHash === betaSameIdentity.nullifierHash) {
    throw new Error("Expected distinct nullifierHash across distinct scopeIds!");
  }
  console.log("[PASS] V2 nullifier determinism (same scope) and unlinkability (cross-scope) verified.");

  // Off-chain negative verifier checks (all 6 public signals cryptographically bound)
  const tamperedPubPolicy = [...alphaValid.publicSignals];
  tamperedPubPolicy[1] = policyFieldIdFromBytes32(POLICY_GAMMA).toString();
  const tamperedPolicyOk = await snarkjs.groth16.verify(vk, tamperedPubPolicy, alphaValid.proof);
  if (tamperedPolicyOk) throw new Error("SECURITY FAILURE: tampered policyId verified!");
  console.log("[PASS] Tampered policyId REJECTED by V2 Groth16 verifier.");

  const tamperedPubNullifier = [...alphaValid.publicSignals];
  tamperedPubNullifier[3] = (BigInt(tamperedPubNullifier[3]) + 1n).toString();
  const tamperedNullifierOk = await snarkjs.groth16.verify(vk, tamperedPubNullifier, alphaValid.proof);
  if (tamperedNullifierOk) throw new Error("SECURITY FAILURE: tampered nullifierHash verified!");
  console.log("[PASS] Tampered nullifierHash REJECTED by V2 Groth16 verifier.");

  const tamperedPubReqMask = [...alphaValid.publicSignals];
  tamperedPubReqMask[4] = (BigInt(tamperedPubReqMask[4]) | (1n << 3n)).toString();
  const tamperedReqMaskOk = await snarkjs.groth16.verify(vk, tamperedPubReqMask, alphaValid.proof);
  if (tamperedReqMaskOk) throw new Error("SECURITY FAILURE: tampered requiredMask verified!");
  console.log("[PASS] Tampered packed requiredMask REJECTED by V2 Groth16 verifier.");

  const tamperedPubAntiMask = [...alphaValid.publicSignals];
  tamperedPubAntiMask[5] = (BigInt(tamperedPubAntiMask[5]) | (1n << 19n)).toString();
  const tamperedAntiMaskOk = await snarkjs.groth16.verify(vk, tamperedPubAntiMask, alphaValid.proof);
  if (tamperedAntiMaskOk) throw new Error("SECURITY FAILURE: tampered antiPatternMask verified!");
  console.log("[PASS] Tampered packed antiPatternMask REJECTED by V2 Groth16 verifier.");

  // Negative witness checks
  const antiPatternCheck = await expectWitnessFailure(poseidon, F, "antiPatternPresent", {
    policyIdHex: POLICY_ALPHA,
    scopeId: 1001n,
    requiredMask: ALPHA_REQ,
    antiPatternMask: ALPHA_ANTI,
    ledgerMask: ALPHA_REQ | (1n << 61n), // high bit 61 is forbidden!
    salt: 424242n,
    identitySecret: ID_SECRET_1,
  });

  const missingRequiredCheck = await expectWitnessFailure(poseidon, F, "missingRequiredPattern", {
    policyIdHex: POLICY_ALPHA,
    scopeId: 1001n,
    requiredMask: ALPHA_REQ,
    antiPatternMask: ALPHA_ANTI,
    ledgerMask: ALPHA_REQ & ~(1n << 62n), // high bit 62 is required!
    salt: 424242n,
    identitySecret: ID_SECRET_1,
  });

  const overflowMaskCheck = await expectWitnessFailure(poseidon, F, "maskOverflow65Bit", {
    policyIdHex: POLICY_ALPHA,
    scopeId: 1001n,
    requiredMask: (1n << 64n) | ALPHA_REQ, // exceeds uint64 -> rejected by Num2Bits(64)!
    antiPatternMask: ALPHA_ANTI,
    ledgerMask: ALPHA_REQ,
    salt: 424242n,
    identitySecret: ID_SECRET_1,
  });

  const bundle = {
    version: "v2",
    publicSignalCount: 6,
    generatedAtUtc: new Date().toISOString(),
    policies: {
      POLICY_ALPHA,
      POLICY_BETA,
      POLICY_GAMMA,
      POLICY_EPASSPORT_GENESIS,
    },
    fixtures: {
      alphaValid,
      alphaFreshAfterKill,
      betaSameIdentity,
      alphaSecondIdentity,
      genesisEPassportValid,
      genesisEPassportFresh,
    },
    negativeChecks: {
      tamperedPolicyVerified: tamperedPolicyOk,
      tamperedNullifierVerified: tamperedNullifierOk,
      tamperedReqMaskVerified: tamperedReqMaskOk,
      tamperedAntiMaskVerified: tamperedAntiMaskOk,
      antiPatternCheck,
      missingRequiredCheck,
      overflowMaskCheck,
    },
  };

  fs.mkdirSync(path.dirname(FIXTURES_JSON), { recursive: true });
  fs.writeFileSync(FIXTURES_JSON, JSON.stringify(bundle, null, 2));

  fs.mkdirSync(path.dirname(FIXTURES_SOL), { recursive: true });
  const solSource = `// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Auto-generated by v2/scripts/generate_proofs_v2.js from REAL BN254 Groth16 V2 proofs (snarkjs).
// Zero mocks: every (a, b, c) tuple is a genuine cryptographic proof verified against Groth16VerifierV2.sol (6 public inputs).
library ProofFixturesV2 {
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

${formatFixtureSolidity("genesisEPassportValid", genesisEPassportValid)}

${formatFixtureSolidity("genesisEPassportFresh", genesisEPassportFresh)}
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
