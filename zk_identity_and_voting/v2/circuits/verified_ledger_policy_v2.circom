pragma circom 2.1.6;

include "circomlib/circuits/poseidon.circom";
include "circomlib/circuits/bitify.circom";

/*
 * VerifiedLedgerPolicyV2(N)
 *
 * Gas-optimized BN254 Groth16 circuit (6 public inputs instead of 132) preserving
 * the exact mathematical guarantees of VerifiedLedgerPolicy(64):
 *   1. Private Verified Ledger policy compliance against 64-bit required & anti-pattern
 *      masks passed as TWO packed uint64 public inputs and unpacked inside the circuit
 *      via circomlib Num2Bits(64) (simultaneously enforcing bit booleanity and strict
 *      0 <= mask < 2^64 range checks).
 *   2. Poseidon(2) commitment binding the private ledger vector + salt.
 *   3. Scoped ZK Nullifier: Poseidon(2)([identitySecret, scopeId]) for Sybil
 *      resistance (exact 1-per-anchor per scopeId) with cross-scope unlinkability
 *      and zero PII exposure.
 *   4. Policy-ID quadratic binding preventing cross-policy proof replay.
 *
 * Public inputs (6 field elements for N = 64):
 *   [0] ledgerCommitment
 *   [1] policyId
 *   [2] scopeId
 *   [3] nullifierHash
 *   [4] requiredMask     (packed uint64)
 *   [5] antiPatternMask  (packed uint64)
 *
 * Note on Sybil anchor separation:
 *   ZK enforces exact 1-per-anchor uniqueness per scopeId; physical human uniqueness
 *   comes from the policy-selected identity anchor (e.g., ICAO 9303 ePassport NFC chip
 *   via IEPassportIdentityAnchor — OpenPassport / Self Protocol / ZKPassport — hardware
 *   key + economic stake, or federated web-of-trust) that binds `identitySecret`.
 */
template VerifiedLedgerPolicyV2(N) {
    // Public inputs (6 field elements for N = 64)
    signal input ledgerCommitment;
    signal input policyId;
    signal input scopeId;
    signal input nullifierHash;
    signal input requiredMask;
    signal input antiPatternMask;

    // Private inputs (never leave the local host)
    signal input ledgerBits[N];
    signal input salt;
    signal input identitySecret;

    // 1. Booleanity constraints on private ledger bits
    for (var i = 0; i < N; i++) {
        ledgerBits[i] * (1 - ledgerBits[i]) === 0;
    }

    // 2. Unpack public uint64 policy masks inside the circuit via circomlib Num2Bits(N)
    component reqBits = Num2Bits(N);
    reqBits.in <== requiredMask;

    component antiBits = Num2Bits(N);
    antiBits.in <== antiPatternMask;

    // 3. Pack the 64-bit private ledger vector into a single BN254 field element
    signal acc[N + 1];
    acc[0] <== 0;
    var pow2 = 1;
    for (var i = 0; i < N; i++) {
        acc[i + 1] <== acc[i] + ledgerBits[i] * pow2;
        pow2 = pow2 * 2;
    }
    signal ledgerInt;
    ledgerInt <== acc[N];

    // 4. Blinded ledger commitment: Poseidon(2)([ledgerInt, salt]) === ledgerCommitment
    component commitHasher = Poseidon(2);
    commitHasher.inputs[0] <== ledgerInt;
    commitHasher.inputs[1] <== salt;
    commitHasher.out === ledgerCommitment;

    // 5. Scoped ZK nullifier: Poseidon(2)([identitySecret, scopeId]) === nullifierHash
    component nullifierHasher = Poseidon(2);
    nullifierHasher.inputs[0] <== identitySecret;
    nullifierHasher.inputs[1] <== scopeId;
    nullifierHasher.out === nullifierHash;

    // 6. Required pattern check: every bit required by the policy must be 1 in ledgerBits
    for (var i = 0; i < N; i++) {
        reqBits.out[i] * (1 - ledgerBits[i]) === 0;
    }

    // 7. Anti-pattern absence check: every bit forbidden by the policy must be 0 in ledgerBits
    for (var i = 0; i < N; i++) {
        antiBits.out[i] * ledgerBits[i] === 0;
    }

    // 8. Quadratic binding of policyId so Groth16 proofs cannot be replayed across policies
    signal policyIdSquare;
    policyIdSquare <== policyId * policyId;
}

component main {
    public [
        ledgerCommitment,
        policyId,
        scopeId,
        nullifierHash,
        requiredMask,
        antiPatternMask
    ]
} = VerifiedLedgerPolicyV2(64);
