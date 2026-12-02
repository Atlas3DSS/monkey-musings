pragma circom 2.1.6;

include "circomlib/circuits/poseidon.circom";

/*
 * VerifiedLedgerPolicy(N)
 *
 * Production-structured BN254 Groth16 circuit for:
 *   1. Private Verified Ledger policy compliance (required & anti-pattern bitmasks)
 *   2. Poseidon(2) commitment binding the private ledger vector + salt
 *   3. Scoped ZK Nullifier: Poseidon(2)([identitySecret, scopeId]) for Sybil
 *      resistance (exact 1-per-anchor per scopeId) with cross-scope unlinkability
 *      and zero PII exposure
 *   4. Policy-ID quadratic binding preventing cross-policy proof replay
 *
 * Note on Sybil anchor separation:
 *   ZK enforces exact 1-per-anchor uniqueness per scopeId; physical human uniqueness
 *   comes from the policy-selected identity anchor (ZK-Passport/eID, hardware key +
 *   economic stake, or federated web-of-trust) that binds `identitySecret`.
 */
template VerifiedLedgerPolicy(N) {
    // Public inputs (132 field elements for N = 64)
    signal input ledgerCommitment;
    signal input policyId;
    signal input scopeId;
    signal input nullifierHash;
    signal input requiredMaskBits[N];
    signal input antiPatternMaskBits[N];

    // Private inputs (never leave the local host)
    signal input ledgerBits[N];
    signal input salt;
    signal input identitySecret;

    // 1. Booleanity constraints on private ledger bits and public mask bits
    for (var i = 0; i < N; i++) {
        ledgerBits[i] * (1 - ledgerBits[i]) === 0;
        requiredMaskBits[i] * (1 - requiredMaskBits[i]) === 0;
        antiPatternMaskBits[i] * (1 - antiPatternMaskBits[i]) === 0;
    }

    // 2. Pack the 64-bit private ledger vector into a single BN254 field element
    signal acc[N + 1];
    acc[0] <== 0;
    var pow2 = 1;
    for (var i = 0; i < N; i++) {
        acc[i + 1] <== acc[i] + ledgerBits[i] * pow2;
        pow2 = pow2 * 2;
    }
    signal ledgerInt;
    ledgerInt <== acc[N];

    // 3. Blinded ledger commitment: Poseidon(2)([ledgerInt, salt]) === ledgerCommitment
    component commitHasher = Poseidon(2);
    commitHasher.inputs[0] <== ledgerInt;
    commitHasher.inputs[1] <== salt;
    commitHasher.out === ledgerCommitment;

    // 4. Scoped ZK nullifier: Poseidon(2)([identitySecret, scopeId]) === nullifierHash
    component nullifierHasher = Poseidon(2);
    nullifierHasher.inputs[0] <== identitySecret;
    nullifierHasher.inputs[1] <== scopeId;
    nullifierHasher.out === nullifierHash;

    // 5. Required pattern check: every bit required by the policy must be 1 in ledgerBits
    for (var i = 0; i < N; i++) {
        requiredMaskBits[i] * (1 - ledgerBits[i]) === 0;
    }

    // 6. Anti-pattern absence check: every bit forbidden by the policy must be 0 in ledgerBits
    for (var i = 0; i < N; i++) {
        antiPatternMaskBits[i] * ledgerBits[i] === 0;
    }

    // 7. Quadratic binding of policyId so Groth16 proofs cannot be replayed across policies
    signal policyIdSquare;
    policyIdSquare <== policyId * policyId;
}

component main {
    public [
        ledgerCommitment,
        policyId,
        scopeId,
        nullifierHash,
        requiredMaskBits,
        antiPatternMaskBits
    ]
} = VerifiedLedgerPolicy(64);
