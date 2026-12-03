#!/usr/bin/env node
"use strict";

/**
 * Real BN254 Groth16 Prover & Verifier Bridge for the Verified Ledger Constitution.
 * Author: Atlas 3D | License: Apache-2.0
 *
 * Uses the compiled VerifiedLedgerPolicyV2(64) circuit, proving key, and verification key
 * under VERIFIED_LEDGER_ETH_ROOT (default: ../../../zk_identity_and_voting)/v2/build/
 * (snarkjs 0.7.6 + circomlibjs 0.1.7 Poseidon). ZERO mocks.
 *
 * Modes (argv[2]):
 *   prove         : stdin JSON -> Poseidon commitment + Groth16 fullProve + Groth16 verify + Solidity calldata
 *   verify        : stdin JSON { proof, publicSignals } -> real snarkjs.groth16.verify
 *   expect-reject : stdin JSON -> confirms real snarkjs.groth16.fullProve throws R1CS constraint failure
 */

const fs = require("fs");
const path = require("path");
const crypto = require("crypto");

const ETH_ROOT = process.env.VERIFIED_LEDGER_ETH_ROOT || path.resolve(__dirname, "../../../zk_identity_and_voting");
const PORTABLE_BUILD_PREFIX = "zk_identity_and_voting/v2/build";
const V2_BUILD = path.join(ETH_ROOT, "v2/build");
const WASM_PATH = path.join(V2_BUILD, "verified_ledger_policy_v2_js/verified_ledger_policy_v2.wasm");
const ZKEY_PATH = path.join(V2_BUILD, "verified_ledger_policy_v2_final.zkey");
const VK_PATH = path.join(V2_BUILD, "verification_key_v2.json");

const { buildPoseidon } = require(path.join(ETH_ROOT, "node_modules/circomlibjs"));
const snarkjs = require(path.join(ETH_ROOT, "node_modules/snarkjs"));

function sha256File(p) {
  return crypto.createHash("sha256").update(fs.readFileSync(p)).digest("hex");
}

function bits64ToBigInt(bits) {
  if (!Array.isArray(bits) || bits.length !== 64) {
    throw new Error(`Expected 64-element ledgerBits array, got ${bits ? bits.length : "null"}`);
  }
  let acc = 0n;
  for (let i = 0; i < 64; i++) {
    const b = BigInt(bits[i]);
    if (b !== 0n && b !== 1n) throw new Error(`Non-binary ledgerBit at ${i}: ${bits[i]}`);
    acc += b << BigInt(i);
  }
  return acc;
}

async function buildCircuitInput(poseidon, F, req) {
  const ledgerBits = req.ledgerBits.map((b) => String(b));
  const ledgerInt = bits64ToBigInt(ledgerBits);
  const salt = BigInt(req.salt);
  const identitySecret = BigInt(req.identitySecret);
  const scopeId = BigInt(req.scopeId);
  const policyId = BigInt(req.policyId);
  const requiredMask = BigInt(req.requiredMask);
  const antiPatternMask = BigInt(req.antiPatternMask);

  const ledgerCommitment = F.toObject(poseidon([ledgerInt, salt]));
  const nullifierHash = F.toObject(poseidon([identitySecret, scopeId]));

  return {
    ledgerInt: ledgerInt.toString(),
    ledgerCommitment: ledgerCommitment.toString(),
    nullifierHash: nullifierHash.toString(),
    input: {
      ledgerCommitment: ledgerCommitment.toString(),
      policyId: policyId.toString(),
      scopeId: scopeId.toString(),
      nullifierHash: nullifierHash.toString(),
      requiredMask: requiredMask.toString(),
      antiPatternMask: antiPatternMask.toString(),
      ledgerBits,
      salt: salt.toString(),
      identitySecret: identitySecret.toString(),
    },
  };
}

async function main() {
  const mode = process.argv[2];
  if (!mode || !["prove", "verify", "expect-reject", "commit"].includes(mode)) {
    console.error("usage: zk_prover_bridge.js <prove|verify|expect-reject|commit>");
    process.exit(2);
  }
  const raw = fs.readFileSync(0, "utf8");
  const req = JSON.parse(raw);
  const vk = JSON.parse(fs.readFileSync(VK_PATH, "utf8"));

  if (mode === "verify") {
    const t0 = Date.now();
    const ok = await snarkjs.groth16.verify(vk, req.publicSignals, req.proof);
    const verifyMs = Date.now() - t0;
    process.stdout.write(
      JSON.stringify({
        ok,
        verifyMs,
        vkPath: `${PORTABLE_BUILD_PREFIX}/verification_key_v2.json`,
        vkSha256: sha256File(VK_PATH),
      }) + "\n"
    );
    process.exit(0);
  }

  const poseidon = await buildPoseidon();
  const F = poseidon.F;
  const built = await buildCircuitInput(poseidon, F, req);

  if (mode === "commit") {
    process.stdout.write(
      JSON.stringify({
        ledgerInt: built.ledgerInt,
        ledgerCommitment: built.ledgerCommitment,
        nullifierHash: built.nullifierHash,
      }) + "\n"
    );
    process.exit(0);
  }

  if (mode === "prove") {
    const t0 = Date.now();
    const { proof, publicSignals } = await snarkjs.groth16.fullProve(built.input, WASM_PATH, ZKEY_PATH);
    const proveMs = Date.now() - t0;
    const t1 = Date.now();
    const verified = await snarkjs.groth16.verify(vk, publicSignals, proof);
    const verifyMs = Date.now() - t1;
    if (!verified) {
      throw new Error("snarkjs.groth16.verify returned false for freshly proved valid witness!");
    }
    const calldataRaw = await snarkjs.groth16.exportSolidityCallData(proof, publicSignals);
    const [a, b, c, pubHex] = JSON.parse("[" + calldataRaw + "]");
    process.stdout.write(
      JSON.stringify({
        ok: true,
        verified,
        proveMs,
        verifyMs,
        circuit: "VerifiedLedgerPolicyV2(64)",
        curve: "bn128",
        protocol: "groth16",
        wasmPath: `${PORTABLE_BUILD_PREFIX}/verified_ledger_policy_v2_js/verified_ledger_policy_v2.wasm`,
        wasmSha256: sha256File(WASM_PATH),
        zkeyPath: `${PORTABLE_BUILD_PREFIX}/verified_ledger_policy_v2_final.zkey`,
        zkeySha256: sha256File(ZKEY_PATH),
        vkPath: `${PORTABLE_BUILD_PREFIX}/verification_key_v2.json`,
        vkSha256: sha256File(VK_PATH),
        ledgerInt: built.ledgerInt,
        ledgerCommitment: built.ledgerCommitment,
        nullifierHash: built.nullifierHash,
        publicSignals,
        proof,
        solidityCalldata: { a, b, c, pubHex },
      }) + "\n"
    );
    process.exit(0);
  }

  if (mode === "expect-reject") {
    const t0 = Date.now();
    try {
      await snarkjs.groth16.fullProve(built.input, WASM_PATH, ZKEY_PATH);
      process.stdout.write(
        JSON.stringify({
          rejected: false,
          error: "UNEXPECTED_SUCCESS: violating witness unexpectedly produced a Groth16 proof",
        }) + "\n"
      );
      process.exit(1);
    } catch (err) {
      const elapsedMs = Date.now() - t0;
      const msg = String(err && err.message ? err.message : err);
      const firstLine = msg.split("\n")[0];
      process.stdout.write(
        JSON.stringify({
          rejected: true,
          elapsedMs,
          ledgerInt: built.ledgerInt,
          ledgerCommitment: built.ledgerCommitment,
          errorLine: firstLine,
        }) + "\n"
      );
      process.exit(0);
    }
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
