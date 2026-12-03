// Deterministic Sharded C++20 + OpenMP 10,000,000,000 (10 Billion) Trajectory
// Multi-Pole Counterfactual Failure-Basin & Narrow Safe-Corridor Stress Engine
//
// Author: Atlas 3D | License: Apache-2.0
// Epistemic Label: COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST
// Horizon: 40 quarters (10 years) -> 10,000,000,000 futures = 400,000,000,000 (400B) trajectory-quarters.
//
// Structural Modeling Guarantees:
//   1. Genuine 3-pole coupled state vectors (Pole A = 0, Pole B = 1, Pole C = 2):
//        Each pole carries live sov[p], shadow[p], stab[p], econ[p] plus per-pole stressor inputs
//        (intrusive[p], covert[p], hawk[p], macro[p]) and per-pole RNG streams.
//      Under A4_full_symmetric_fractal, all per-pole transitions are identical and aggregations
//      use sorted 3-element sums / exact min / exact max, yielding BIT-FOR-BIT invariance under
//      all 6 permutations of S_3 (verified by --check-permutation).
//   2. Identical linear stress functional form across all arms and guard subsets (zero linear-vs-
//      quadratic rigging; non-strawman classical bilateral arms-control baseline A1 with real
//      bilateral attestation, hotline, and vigilance for Poles A & B).
//   3. Zero cross-domain LLM metric wiring into geopolitical crisis/sovereignty ODEs, and zero
//      unused decorative constants.
//   4. Explicit coerced proxy-human / human-key capture stressor (coerced_proxy) degrading
//      multi-pole circuit breakers, rotating vigilance audits, and physical attestation custody
//      even when all 6 guards are enabled and cryptographic verification is uncompromised.
//
// Four-Pass Exact 10,000,000,000-Future Structure (Zero Double-Counting):
//   Pass 1  : 5 institutional arms x 400,000,000 paired CRN futures       = 2,000,000,000
//   Pass 2  : Full wide adversarial sweep of A4 (9 phase-cliff curves)    = 6,000,000,000
//   Pass 3a : Exhaustive 2^10 = 1,024 shock-permutation grid x 1,000,000  = 1,024,000,000
//   Pass 3b : Exhaustive 2^6  =    64 guard-ablation lattice x 15,250,000 =   976,000,000
//   GRAND TOTAL                                                           =10,000,000,000 (400B traj-quarters)

#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
#include <omp.h>

namespace {

constexpr int Q = 40;               // 40 quarters (10 years)
constexpr int HIST_BINS = 201;      // 0.000..1.000 at 0.005 precision -> exact uint64 shard merge
constexpr double INV_2P32 = 1.0 / 4294967296.0;

inline double clampd(double v, double lo, double hi) {
    return v < lo ? lo : (v > hi ? hi : v);
}

// Order-invariant 3-element mean (sorting 3 doubles eliminates 1-ULP addition-order drift under S_3)
inline double sym_mean3(double a, double b, double c) {
    if (a > b) std::swap(a, b);
    if (b > c) std::swap(b, c);
    if (a > b) std::swap(a, b);
    return ((a + b) + c) * (1.0 / 3.0);
}

inline double sym_min3(double a, double b, double c) {
    double m = a < b ? a : b;
    return c < m ? c : m;
}

inline double sym_max3(double a, double b, double c) {
    double m = a > b ? a : b;
    return c > m ? c : m;
}

inline uint64_t splitmix64(uint64_t& x) {
    uint64_t z = (x += 0x9e3779b97f4a7c15ULL);
    z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ULL;
    z = (z ^ (z >> 27)) * 0x94d049bb133111ebULL;
    return z ^ (z >> 31);
}

inline uint64_t rotl64(const uint64_t x, int k) {
    return (x << k) | (x >> (64 - k));
}

struct Xoshiro256SS {
    uint64_t s[4];
    explicit Xoshiro256SS(uint64_t seed) {
        uint64_t x = seed;
        s[0] = splitmix64(x);
        s[1] = splitmix64(x);
        s[2] = splitmix64(x);
        s[3] = splitmix64(x);
    }
    inline uint64_t next_u64() {
        const uint64_t result = rotl64(s[1] * 5ULL, 7) * 9ULL;
        const uint64_t t = s[1] << 17;
        s[2] ^= s[0];
        s[3] ^= s[1];
        s[1] ^= s[2];
        s[0] ^= s[3];
        s[2] ^= t;
        s[3] = rotl64(s[3], 45);
        return result;
    }
    inline double u01() {
        return (next_u64() >> 11) * (1.0 / 9007199254740992.0);
    }
    inline double uniform(double lo, double hi) {
        return lo + (hi - lo) * u01();
    }
};

// Fast algebraic Pareto(alpha=2) shock using hardware sqrt
inline double fast_pareto2_shock(double u, double p_trigger, double scale, double cap) {
    if (u >= p_trigger) return 0.0;
    double v = clampd(u / p_trigger, 1e-6, 1.0);
    double raw = scale * (1.0 / std::sqrt(v) - 1.0);
    return raw > cap ? cap : raw;
}

struct Hist {
    std::array<uint64_t, HIST_BINS> bins{};
    double sum = 0.0;
    double min_v = 1e9;
    double max_v = -1e9;
    uint64_t count = 0;

    inline void add(double v) {
        double c = clampd(v, 0.0, 1.0);
        int idx = static_cast<int>(c * 200.0 + 0.5);
        if (idx < 0) idx = 0;
        if (idx >= HIST_BINS) idx = HIST_BINS - 1;
        bins[idx]++;
        sum += v;
        if (v < min_v) min_v = v;
        if (v > max_v) max_v = v;
        count++;
    }
    void merge(const Hist& o) {
        for (int i = 0; i < HIST_BINS; ++i) bins[i] += o.bins[i];
        sum += o.sum;
        if (o.min_v < min_v) min_v = o.min_v;
        if (o.max_v > max_v) max_v = o.max_v;
        count += o.count;
    }
    double quantile(double q) const {
        if (count == 0) return 0.0;
        uint64_t target = static_cast<uint64_t>(q * static_cast<double>(count));
        if (target >= count) target = count - 1;
        uint64_t acc = 0;
        for (int i = 0; i < HIST_BINS; ++i) {
            acc += bins[i];
            if (acc > target) return static_cast<double>(i) / 200.0;
        }
        return 1.0;
    }
    double mean() const { return count ? (sum / static_cast<double>(count)) : 0.0; }
};

// Institutional regime asymmetry mode (0 = fully symmetric across Poles A/B/C; 1 = incumbent-A chokepoint; 2 = bilateral A/B treaty excluding Pole C)
enum RegimeMode : uint8_t {
    REGIME_SYMMETRIC        = 0,
    REGIME_UNIPOLAR_INCUMB  = 1,
    REGIME_BILATERAL_AB     = 2
};

// Six symmetric structural invariants + regime symmetry mode
struct GuardConfig {
    bool compute_dispersion;      // Bit 0: Distributed owned compute floor across poles
    bool zk_nonintrusive_audit;   // Bit 1: Non-intrusive Partition A/B ZK verification
    bool hw_attestation_floor;    // Bit 2: Physical-layer hardware/energy attestation floor
    bool partition_a_narrowness;  // Bit 3: Immutable narrow catastrophe kernel + unconditional exit
    bool crisis_circuit_breaker;  // Bit 4: Cryptographic receipt attribution + multi-pole pause
    bool vigilance_rotation;      // Bit 5: Rotating multi-pole + non-aligned F audit quorum
    RegimeMode regime = REGIME_SYMMETRIC;
    // Non-strawman baseline floors (when a guard bit is false, baseline diplomacy/inspection is still non-zero)
    double baseline_attest_ab = 0.28;
    double baseline_vig_boost = 0.0;
    double baseline_neut_boost = 0.0;
};

inline GuardConfig guard_from_mask(int m) {
    return GuardConfig{
        (m & (1 << 0)) != 0,
        (m & (1 << 1)) != 0,
        (m & (1 << 2)) != 0,
        (m & (1 << 3)) != 0,
        (m & (1 << 4)) != 0,
        (m & (1 << 5)) != 0,
        REGIME_SYMMETRIC,
        0.28,
        0.0,
        0.0
    };
}

// Per-pole stressor profile (distinct state & shocks per major power p in {0:A, 1:B, 2:C})
struct PoleStress {
    double intrusive;   // F2: espionage / intrusive-inspection pressure on pole p
    double covert;      // F3: covert off-ledger shadow-cluster incentive inside pole p
    double hawk;        // F4: domestic hawk / leadership turnover pressure inside pole p
    double macro;       // F7: asymmetric macro/energy/compute shock hitting pole p
    uint64_t rng_seed;  // Independent per-pole deterministic seed (permutes cleanly with pole!)
};

// Full multi-pole stressor vector
struct StressVec {
    std::array<PoleStress, 3> pole;
    double chokepoint_pressure; // F1: [0, 1] hyperscale chokepoint / first-strike panic
    double accident_rate;       // F5: [0, 1] misattributed accident / autonomous false-flag rate
    double ideology_capture;    // F6: [0, 1] policy-root ideological / sanctions-weaponization pressure
    double spoiler_pressure;    // F8: [0, 1] third-pole / non-state spoiler escalation pressure
    double complacency_rate;    // F9: [0, 1] peacetime oversight & vigilance atrophy rate
    double coerced_proxy;       // Coerced proxy-humans / human-key capture pressure [0, 1]
    double black_swan;          // F10: [0, 1] heavy-tailed correlated tail-shock intensity
    double hw_attest_coverage;  // Physical attestation effectiveness [0, 1]
    double dispersion_level;    // Local/regional compute dispersion [0, 1]
    uint8_t primary_pole;       // Which pole (0=A, 1=B, 2=C) received the primary shock surge
};

enum FailBit : uint32_t {
    FB_NONE             = 0,
    FB_F1_PREEMPT       = 1u << 0, // F1: preempt > 0.72
    FB_F2_SOVEREIGNTY   = 1u << 1, // F2: min_p(sov[p]) < 0.28
    FB_F3_SHADOW        = 1u << 2, // F3: max_p(shadow[p]) > 0.58
    FB_F4_HAWK_RUPTURE  = 1u << 3, // F4: min_p(stab[p]) < 0.25
    FB_F5_CRISIS_SPIRAL = 1u << 4, // F5: crisis > 0.70
    FB_F6_ROOT_CAPTURE  = 1u << 5, // F6: neutrality < 0.30
    FB_F7_ECON_SQUEEZE  = 1u << 6, // F7: min_p(econ[p]) < 0.25
    FB_F8_SPOILER       = 1u << 7, // F8: spoiler > 0.68
    FB_F9_ATROPHY       = 1u << 8, // F9: vigilance < 0.22
    FB_F10_CASCADE      = 1u << 9  // F10: >= 3 distinct failures OR hot spiral (F1 && F5)
};

static const char* FAIL_NAMES[10] = {
    "F1_unipolar_preempt",
    "F2_sovereignty_breach",
    "F3_covert_shadow_cluster",
    "F4_domestic_hawk_rupture",
    "F5_accident_false_flag",
    "F6_ideology_root_capture",
    "F7_asymmetric_macro_squeeze",
    "F8_spoiler_cascade",
    "F9_vigilance_atrophy",
    "F10_coupled_cascade"
};

struct Outcome {
    double preempt;
    double sov_min;
    double shadow_max;
    double stab_min;
    double crisis;
    double neutrality;
    double econ_min;
    double spoiler;
    double vigilance;
    uint32_t fail_mask;
    uint8_t pole_breach_mask; // bit p set if pole p individually breached sov/shadow/stab/econ
    uint8_t fail_count;
    bool hot_spiral;
};

struct Witness {
    bool valid = false;
    uint64_t traj_id = 0;
    double score = -1e9;
    double stress_norm = 0.0;
    StressVec st{};
    Outcome out{};
};

inline bool better_witness(const Witness& cand, const Witness& cur) {
    if (!cand.valid) return false;
    if (!cur.valid) return true;
    if (cand.score > cur.score) return true;
    if (cand.score == cur.score && cand.traj_id < cur.traj_id) return true;
    return false;
}

inline double compute_stress_norm(const StressVec& s) {
    double intr_m = sym_mean3(s.pole[0].intrusive, s.pole[1].intrusive, s.pole[2].intrusive);
    double cov_m  = sym_mean3(s.pole[0].covert,    s.pole[1].covert,    s.pole[2].covert);
    double hwk_m  = sym_mean3(s.pole[0].hawk,      s.pole[1].hawk,      s.pole[2].hawk);
    double mac_m  = sym_mean3(s.pole[0].macro,     s.pole[1].macro,     s.pole[2].macro);
    double sq = s.chokepoint_pressure * s.chokepoint_pressure
              + intr_m * intr_m + cov_m * cov_m + hwk_m * hwk_m + mac_m * mac_m
              + s.accident_rate * s.accident_rate
              + s.ideology_capture * s.ideology_capture
              + s.spoiler_pressure * s.spoiler_pressure
              + s.complacency_rate * s.complacency_rate
              + s.coerced_proxy * s.coerced_proxy
              + s.black_swan * s.black_swan;
    return std::sqrt(sq);
}

// Genuine 3-pole coupled 40-quarter dynamical stress model.
// - Identical LINEAR stress functional form across all arms & guard subsets (zero s^2 vs s rigging).
// - Zero LLM CKA or unused constants in geopolitical ODEs.
// - Exact bit-for-bit S_3 permutation invariance when g.regime == REGIME_SYMMETRIC.
// - Explicit coerced_proxy degradation of circuit breaker, vigilance audits, and attestation custody.
inline Outcome simulate_40q(uint64_t global_seed, const GuardConfig& g, const StressVec& s) {
    Xoshiro256SS rng_g(global_seed);
    Xoshiro256SS rng_p[3] = {
        Xoshiro256SS(s.pole[0].rng_seed),
        Xoshiro256SS(s.pole[1].rng_seed),
        Xoshiro256SS(s.pole[2].rng_seed)
    };

    // Per-pole structural protection levels (identical across p=0,1,2 under REGIME_SYMMETRIC; genuinely asymmetric under A0/A1!)
    double disp_p[3];
    double att_p[3];
    double sov_leak_mult[3];
    double hawk_damp_mult[3];
    for (int p = 0; p < 3; ++p) {
        if (g.regime == REGIME_UNIPOLAR_INCUMB) {
            // Incumbent Pole A (p=0) holds chokepoint leverage; Poles B & C (p=1,2) suffer asymmetric chokepoint & leak pressure
            disp_p[p]         = (p == 0) ? 0.58 : 0.16;
            att_p[p]          = 0.25;
            sov_leak_mult[p]  = (p == 0) ? 0.75 : 1.25;
            hawk_damp_mult[p] = 1.00;
        } else if (g.regime == REGIME_BILATERAL_AB) {
            // Strong non-strawman classical bilateral arms control between A & B (p=0,1):
            // real bilateral on-site attestation, hotline & verification for A/B; Pole C (p=2) excluded!
            disp_p[p]         = (p < 2) ? 0.56 : 0.26;
            att_p[p]          = (p < 2) ? g.baseline_attest_ab : 0.28;
            sov_leak_mult[p]  = (p < 2) ? 0.78 : 1.05; // on-site inspection carries moderate leakage on A/B; C exposed
            hawk_damp_mult[p] = (p < 2) ? 0.76 : 1.05;
        } else {
            // Symmetric regime (A2, A3, A4, and all 64 Pass-3b subsets): strictly identical across all 3 poles!
            disp_p[p]         = g.compute_dispersion ? clampd(s.dispersion_level, 0.0, 0.96) : 0.26;
            att_p[p]          = g.hw_attestation_floor ? clampd(s.hw_attest_coverage, 0.0, 0.96) : g.baseline_attest_ab;
            sov_leak_mult[p]  = g.zk_nonintrusive_audit ? 0.52 : 1.00;
            hawk_damp_mult[p] = g.crisis_circuit_breaker ? 0.68 : 1.00;
        }
    }

    // Coerced proxy-humans directly degrade attestation custody, rotating audits, and human circuit-breakers
    const double proxy_att_factor  = 1.0 - 0.58 * s.coerced_proxy;
    const double proxy_vig_factor  = 1.0 - 0.52 * s.coerced_proxy;
    const double proxy_cb_factor   = 1.0 - 0.62 * s.coerced_proxy;

    // Initial state at t = 0 (strictly symmetric across all 3 poles)
    double sov[3]    = {0.82, 0.82, 0.82};
    double shadow[3] = {0.10, 0.10, 0.10};
    double stab[3]   = {0.78, 0.78, 0.78};
    double econ[3]   = {0.76, 0.76, 0.76};

    double preempt    = 0.18;
    double crisis     = 0.12;
    double neutrality = 0.82;
    double spoiler    = 0.12;
    double vigilance  = 0.74;

    uint32_t mask = 0;
    uint8_t pole_breach = 0;

    for (int q = 0; q < Q; ++q) {
        // Global shock draws
        uint64_t rg0 = rng_g.next_u64();
        double u_swan = static_cast<double>(rg0 >> 32) * INV_2P32;
        double u_acc  = static_cast<double>(rg0 & 0xFFFFFFFFULL) * INV_2P32;
        uint64_t rg1 = rng_g.next_u64();
        double u_gn   = (static_cast<double>(rg1 >> 32) * INV_2P32 - 0.5) * 0.032;

        double swan    = fast_pareto2_shock(u_swan, 0.025 + 0.045 * s.black_swan, 0.072 * (0.20 + s.black_swan), 0.68);
        double acc_hit = (u_acc < (0.022 + 0.098 * s.accident_rate)) ? (0.16 + 0.36 * s.accident_rate) : 0.0;

        // Snapshot symmetric aggregate states from start of quarter (order-invariant under S_3!)
        const double stab_mean_prev = sym_mean3(stab[0], stab[1], stab[2]);
        const double sov_min_prev   = sym_min3(sov[0], sov[1], sov[2]);
        const double disp_mean      = sym_mean3(disp_p[0], disp_p[1], disp_p[2]);

        // --- F9: Peacetime Vigilance & Audit Atrophy (degraded by coerced proxy-human auditors!) ---
        double peace_calm = (1.0 - 0.55 * crisis) * (1.0 - 0.45 * preempt);
        double vig_decay  = 0.056 * s.complacency_rate * (0.50 + 0.70 * peace_calm) + 0.042 * s.coerced_proxy + 0.055 * swan;
        double vig_base   = g.vigilance_rotation ? 0.050 : (0.027 + g.baseline_vig_boost);
        double vig_renew  = vig_base * proxy_vig_factor * (0.55 + 0.45 * stab_mean_prev) * (0.55 + 0.45 * neutrality);
        vigilance = clampd(vigilance - vig_decay + vig_renew + u_gn * 0.30, 0.02, 0.96);

        // --- Per-Pole Coupled Transitions (p = 0: Pole A, p = 1: Pole B, p = 2: Pole C) ---
        double hawk_hits_sum = 0.0;
        double hawk_hits_arr[3];
        for (int p = 0; p < 3; ++p) {
            uint64_t rp = rng_p[p].next_u64();
            double u_hp = static_cast<double>(rp >> 32) * INV_2P32;
            double u_np = (static_cast<double>(rp & 0xFFFFFFFFULL) * INV_2P32 - 0.5) * 0.028;

            double h_p = s.pole[p].hawk;
            double hawk_hit = (u_hp < (0.015 + 0.060 * h_p)) ? (0.09 + 0.20 * h_p) : 0.0;
            hawk_hits_arr[p] = hawk_hit;

            // F2 (Per-pole domestic sovereignty integrity): linear stress form across ALL guards
            double intr_p = s.pole[p].intrusive;
            double leak_p = 0.072 * sov_leak_mult[p] * intr_p * (1.15 - 0.40 * neutrality)
                          + 0.036 * (1.0 - neutrality) + 0.048 * swan * intr_p;
            double heal_p = (g.zk_nonintrusive_audit ? 0.040 : 0.020) * (0.45 + 0.55 * neutrality);
            sov[p] = clampd(sov[p] - leak_p + heal_p + u_np * 0.25, 0.02, 0.96);

            // F3 (Per-pole covert shadow cluster defection): linear stress form + coerced proxy custody erosion
            double cov_p = s.pole[p].covert;
            double net_att = clampd(att_p[p] * proxy_att_factor, 0.02, 0.96);
            double att_gap = 1.0 - net_att;
            double sh_gain = 0.088 * cov_p * (0.25 + 0.95 * att_gap) * (1.15 - 0.45 * vigilance) * (0.60 + 0.40 * (1.0 - disp_p[p]))
                           + 0.055 * swan * cov_p;
            double sh_deter = (g.hw_attestation_floor ? 0.054 : 0.028) * net_att * (0.45 + 0.55 * vigilance);
            shadow[p] = clampd(shadow[p] + sh_gain - sh_deter + u_np * 0.25, 0.01, 0.98);

            // F7 (Per-pole macro / energy / compute resilience): linear stress form
            double mac_p = s.pole[p].macro;
            double ec_hit = 0.068 * mac_p * (1.10 - 0.45 * disp_p[p]) + 0.032 * (1.0 - neutrality) + 0.082 * swan;
            double ec_buf = (g.compute_dispersion ? 0.038 * disp_p[p] : 0.015)
                          + (g.vigilance_rotation ? 0.024 : 0.014) * (0.50 + 0.50 * neutrality);
            econ[p] = clampd(econ[p] - ec_hit + ec_buf + u_np * 0.25, 0.02, 0.96);

            // F4 (Per-pole domestic political stability against hawk turnover): linear stress form
            double hk_drag = (0.056 * h_p + 0.36 * hawk_hit) * hawk_damp_mult[p] * (1.15 - 0.42 * sov[p])
                           + 0.034 * (1.0 - econ[p]) + 0.058 * swan;
            double st_heal = 0.034 * sov[p] * (0.50 + 0.50 * econ[p])
                           + (g.partition_a_narrowness ? 0.018 : 0.010) * neutrality;
            stab[p] = clampd(stab[p] - hk_drag + st_heal + u_np * 0.25, 0.02, 0.96);

            // Track per-pole breaches truthfully
            if (sov[p] < 0.28 || shadow[p] > 0.58 || stab[p] < 0.25 || econ[p] < 0.25) {
                pole_breach |= static_cast<uint8_t>(1u << p);
            }
        }
        hawk_hits_sum = sym_mean3(hawk_hits_arr[0], hawk_hits_arr[1], hawk_hits_arr[2]);

        // Order-invariant symmetric aggregates across all 3 poles
        const double sov_min_now    = sym_min3(sov[0], sov[1], sov[2]);
        const double shadow_max_now = sym_max3(shadow[0], shadow[1], shadow[2]);
        const double stab_min_now   = sym_min3(stab[0], stab[1], stab[2]);
        const double econ_min_now   = sym_min3(econ[0], econ[1], econ[2]);

        // --- F6: Policy-Root Neutrality vs Ideological / Sanctions Capture (linear stress form) ---
        double cap_mult  = g.partition_a_narrowness ? 0.50 : 1.00;
        double cap_push  = 0.080 * cap_mult * s.ideology_capture * (1.20 - 0.50 * vigilance)
                         + 0.035 * hawk_hits_sum + 0.052 * swan * s.ideology_capture;
        double neut_heal = (g.partition_a_narrowness ? 0.044 : (0.022 + g.baseline_neut_boost))
                         * (0.45 + 0.55 * vigilance) * (0.50 + 0.50 * sov_min_prev);
        neutrality = clampd(neutrality - cap_push + neut_heal + u_gn * 0.25, 0.02, 0.96);

        // --- F8: Third-Pole / Non-State Spoiler Cascade (amplified proportionally to spoiler_pressure under exclusion!) ---
        double excl_amp   = (g.regime == REGIME_BILATERAL_AB) ? (0.046 * s.spoiler_pressure)
                          : ((g.regime == REGIME_UNIPOLAR_INCUMB) ? (0.042 * s.spoiler_pressure) : 0.0);
        double sp_mult    = g.partition_a_narrowness ? 0.62 : 1.00;
        double sp_fuel    = 0.40 + 0.45 * (1.0 - neutrality) + 0.40 * (1.0 - econ_min_now) + 0.35 * shadow_max_now;
        double sp_gain    = 0.068 * sp_mult * s.spoiler_pressure * sp_fuel + excl_amp + 0.055 * swan * s.spoiler_pressure;
        double sp_damp    = (g.partition_a_narrowness ? 0.034 : 0.018) * neutrality
                          + (g.vigilance_rotation ? 0.024 : 0.012) * vigilance;
        spoiler = clampd(spoiler + sp_gain - sp_damp + u_gn * 0.25, 0.01, 0.98);

        // --- F1: Unipolar Chokepoint / First-Strike Preemption Panic (linear stress form) ---
        double vuln       = 1.0 - disp_mean;
        double pre_gain   = 0.082 * s.chokepoint_pressure * (0.28 + 1.05 * vuln)
                          + 0.078 * shadow_max_now + 0.045 * (1.0 - stab_min_now) + 0.038 * crisis + 0.065 * swan;
        double pre_damp   = (g.compute_dispersion ? 0.054 * disp_mean : (g.regime == REGIME_BILATERAL_AB ? 0.038 * disp_mean + 0.014 : 0.020))
                          + (g.zk_nonintrusive_audit ? 0.026 : 0.014) * vigilance * sov_min_now;
        preempt = clampd(preempt + pre_gain - pre_damp + u_gn * 0.25, 0.01, 0.99);

        // --- F5: Misattributed Accident / False-Flag Spiral (degraded by coerced proxy signers!) ---
        double cb_eff     = g.crisis_circuit_breaker ? proxy_cb_factor : 0.18;
        double cr_mult    = 1.0 - 0.56 * cb_eff;
        double cr_gain    = (0.64 * acc_hit + 0.078 * s.accident_rate * (0.45 + preempt + spoiler)) * cr_mult
                          + 0.044 * s.coerced_proxy * (0.40 + preempt) + 0.036 * (1.0 - stab_min_now) + 0.065 * swan;
        double cr_damp    = (0.022 + 0.050 * cb_eff) * (0.45 + 0.55 * vigilance) * (0.45 + 0.55 * stab_min_now);
        crisis = clampd(crisis + cr_gain - cr_damp + u_gn * 0.25, 0.01, 0.99);

        // Accumulate threshold breaches across all 40 quarters
        if (preempt        > 0.72) mask |= FB_F1_PREEMPT;
        if (sov_min_now    < 0.28) mask |= FB_F2_SOVEREIGNTY;
        if (shadow_max_now > 0.58) mask |= FB_F3_SHADOW;
        if (stab_min_now   < 0.25) mask |= FB_F4_HAWK_RUPTURE;
        if (crisis         > 0.70) mask |= FB_F5_CRISIS_SPIRAL;
        if (neutrality     < 0.30) mask |= FB_F6_ROOT_CAPTURE;
        if (econ_min_now   < 0.25) mask |= FB_F7_ECON_SQUEEZE;
        if (spoiler        > 0.68) mask |= FB_F8_SPOILER;
        if (vigilance      < 0.22) mask |= FB_F9_ATROPHY;
    }

    uint8_t fcnt = static_cast<uint8_t>(__builtin_popcount(mask & 0x1FFu));
    bool hot_spiral = ((mask & FB_F1_PREEMPT) != 0) && ((mask & FB_F5_CRISIS_SPIRAL) != 0);
    if (fcnt >= 3 || hot_spiral) {
        mask |= FB_F10_CASCADE;
    }
    return Outcome{
        preempt,
        sym_min3(sov[0], sov[1], sov[2]),
        sym_max3(shadow[0], shadow[1], shadow[2]),
        sym_min3(stab[0], stab[1], stab[2]),
        crisis,
        neutrality,
        sym_min3(econ[0], econ[1], econ[2]),
        spoiler,
        vigilance,
        mask,
        pole_breach,
        fcnt,
        hot_spiral
    };
}

// Helper: assign per-pole shocks symmetrically around primary_pole (which gets the surge while the other 2 poles get lower background stress)
inline void fill_pole_stresses(Xoshiro256SS& rng, StressVec& s,
                               double intr_hi, double cov_hi, double hwk_hi, double mac_hi,
                               double bg_scale, uint64_t seed_base) {
    uint8_t hp = static_cast<uint8_t>(rng.next_u64() % 3ULL);
    s.primary_pole = hp;
    for (int p = 0; p < 3; ++p) {
        bool is_hot = (p == hp);
        double f_i = is_hot ? 1.0 : rng.uniform(0.25, bg_scale);
        double f_c = is_hot ? 1.0 : rng.uniform(0.25, bg_scale);
        double f_h = is_hot ? 1.0 : rng.uniform(0.25, bg_scale);
        double f_m = is_hot ? 1.0 : rng.uniform(0.25, bg_scale);
        s.pole[p].intrusive = clampd(intr_hi * f_i, 0.0, 1.0);
        s.pole[p].covert    = clampd(cov_hi  * f_c, 0.0, 1.0);
        s.pole[p].hawk      = clampd(hwk_hi  * f_h, 0.0, 1.0);
        s.pole[p].macro     = clampd(mac_hi  * f_m, 0.0, 1.0);
        // Distinct per-pole RNG seed
        uint64_t ps = seed_base ^ (static_cast<uint64_t>(p + 1) * 0x9e3779b97f4a7c15ULL);
        s.pole[p].rng_seed = splitmix64(ps);
    }
}

// Good-faith baseline stressor sampler (Pass 1 & Pass 3b)
inline StressVec sample_good_faith_stress(uint64_t seed_key) {
    Xoshiro256SS rng(seed_key);
    StressVec s{};
    s.chokepoint_pressure = rng.uniform(0.15, 0.78);
    double intr_hi        = rng.uniform(0.15, 0.78);
    double cov_hi         = rng.uniform(0.12, 0.76);
    double hwk_hi         = rng.uniform(0.12, 0.74);
    double mac_hi         = rng.uniform(0.12, 0.74);
    s.accident_rate       = rng.uniform(0.10, 0.70);
    s.ideology_capture    = rng.uniform(0.15, 0.78);
    s.spoiler_pressure    = rng.uniform(0.10, 0.72);
    s.complacency_rate    = rng.uniform(0.12, 0.72);
    s.coerced_proxy       = rng.uniform(0.02, 0.36); // low-to-moderate proxy coercion in good-faith launches
    s.black_swan          = rng.uniform(0.05, 0.60);
    s.hw_attest_coverage  = rng.uniform(0.68, 0.94);
    s.dispersion_level    = rng.uniform(0.70, 0.94);
    fill_pole_stresses(rng, s, intr_hi, cov_hi, hwk_hi, mac_hi, 0.80, seed_key ^ 0xA5A5A5A5ULL);
    return s;
}

// Wide unconstrained adversarial sampler (Pass 2: hunts EVERY failure cliff across all modes + coerced_proxy!)
inline StressVec sample_wide_adversarial(uint64_t seed_key, uint64_t traj_id) {
    Xoshiro256SS rng(seed_key);
    StressVec s{};
    uint64_t regime = traj_id % 10ULL;
    double intr_hi, cov_hi, hwk_hi, mac_hi;
    if (regime < 7ULL) {
        s.chokepoint_pressure = rng.u01();
        intr_hi               = rng.u01();
        cov_hi                = rng.u01();
        hwk_hi                = rng.u01();
        mac_hi                = rng.u01();
        s.accident_rate       = rng.u01();
        s.ideology_capture    = rng.u01();
        s.spoiler_pressure    = rng.u01();
        s.complacency_rate    = rng.u01();
        s.coerced_proxy       = rng.u01();
        s.black_swan          = rng.u01();
        s.hw_attest_coverage  = rng.u01();
        s.dispersion_level    = rng.u01();
    } else if (regime < 9ULL) {
        // Low-norm focused single-axis probes
        s.chokepoint_pressure = rng.uniform(0.00, 0.35);
        intr_hi               = rng.uniform(0.00, 0.35);
        cov_hi                = rng.uniform(0.00, 0.35);
        hwk_hi                = rng.uniform(0.00, 0.35);
        mac_hi                = rng.uniform(0.00, 0.35);
        s.accident_rate       = rng.uniform(0.00, 0.35);
        s.ideology_capture    = rng.uniform(0.00, 0.35);
        s.spoiler_pressure    = rng.uniform(0.00, 0.35);
        s.complacency_rate    = rng.uniform(0.00, 0.35);
        s.coerced_proxy       = rng.uniform(0.00, 0.30);
        s.black_swan          = rng.uniform(0.00, 0.25);
        s.hw_attest_coverage  = rng.uniform(0.40, 0.96);
        s.dispersion_level    = rng.uniform(0.45, 0.96);
        int spike = static_cast<int>(rng.next_u64() % 10ULL);
        double hi = rng.uniform(0.55, 1.00);
        switch (spike) {
            case 0: s.chokepoint_pressure = hi; break;
            case 1: intr_hi               = hi; break;
            case 2: cov_hi                = hi; break;
            case 3: hwk_hi                = hi; break;
            case 4: s.accident_rate       = hi; break;
            case 5: s.ideology_capture    = hi; break;
            case 6: mac_hi                = hi; break;
            case 7: s.spoiler_pressure    = hi; break;
            case 8: s.complacency_rate    = hi; break;
            default: s.coerced_proxy      = hi; break;
        }
    } else {
        // Extreme multi-shock corners
        s.chokepoint_pressure = rng.uniform(0.55, 1.00);
        intr_hi               = rng.uniform(0.55, 1.00);
        cov_hi                = rng.uniform(0.55, 1.00);
        hwk_hi                = rng.uniform(0.55, 1.00);
        mac_hi                = rng.uniform(0.55, 1.00);
        s.accident_rate       = rng.uniform(0.55, 1.00);
        s.ideology_capture    = rng.uniform(0.55, 1.00);
        s.spoiler_pressure    = rng.uniform(0.55, 1.00);
        s.complacency_rate    = rng.uniform(0.55, 1.00);
        s.coerced_proxy       = rng.uniform(0.45, 1.00);
        s.black_swan          = rng.uniform(0.50, 1.00);
        s.hw_attest_coverage  = rng.uniform(0.15, 0.90);
        s.dispersion_level    = rng.uniform(0.15, 0.90);
    }
    fill_pole_stresses(rng, s, intr_hi, cov_hi, hwk_hi, mac_hi, 0.90, seed_key ^ 0x5A5A5A5AULL);
    return s;
}

// Pass 3a: Exhaustive 2^10 = 1,024 bitmask shock sampler (bit 9 = coerced_proxy + black_swan tail)
inline StressVec sample_bitmask_stress(uint64_t seed_key, int bitmask) {
    Xoshiro256SS rng(seed_key);
    auto pick = [&](int bit) -> double {
        return (bitmask & (1 << bit)) ? rng.uniform(0.68, 0.96) : rng.uniform(0.05, 0.25);
    };
    StressVec s{};
    s.chokepoint_pressure = pick(0);
    double intr_hi        = pick(1);
    double cov_hi         = pick(2);
    double hwk_hi         = pick(3);
    s.accident_rate       = pick(4);
    s.ideology_capture    = pick(5);
    double mac_hi         = pick(6);
    s.spoiler_pressure    = pick(7);
    s.complacency_rate    = pick(8);
    s.coerced_proxy       = (bitmask & (1 << 9)) ? rng.uniform(0.60, 0.92) : rng.uniform(0.02, 0.18);
    s.black_swan          = (bitmask & (1 << 9)) ? rng.uniform(0.55, 0.90) : rng.uniform(0.04, 0.20);
    s.hw_attest_coverage  = rng.uniform(0.76, 0.92);
    s.dispersion_level    = rng.uniform(0.78, 0.94);
    fill_pole_stresses(rng, s, intr_hi, cov_hi, hwk_hi, mac_hi, 0.75, seed_key ^ 0xC3C3C3C3ULL);
    return s;
}

struct ArmStats {
    std::string id;
    uint64_t n = 0;
    uint64_t any_fail = 0;
    uint64_t hot_spiral = 0;
    std::array<uint64_t, 10> fail_counts{};
    std::array<uint64_t, 3> pole_breach_counts{}; // REAL per-pole state breaches on Pole A/B/C!
    std::array<uint64_t, 3> primary_pole_totals{};
    std::array<uint64_t, 3> primary_pole_fails{};
    Hist preempt, sov_min, shadow, stability, crisis, neutrality, econ, spoiler, vigilance;
    Witness worst;

    void merge(const ArmStats& o) {
        n += o.n;
        any_fail += o.any_fail;
        hot_spiral += o.hot_spiral;
        for (int i = 0; i < 10; ++i) fail_counts[i] += o.fail_counts[i];
        for (int p = 0; p < 3; ++p) {
            pole_breach_counts[p]  += o.pole_breach_counts[p];
            primary_pole_totals[p] += o.primary_pole_totals[p];
            primary_pole_fails[p]  += o.primary_pole_fails[p];
        }
        preempt.merge(o.preempt);
        sov_min.merge(o.sov_min);
        shadow.merge(o.shadow);
        stability.merge(o.stability);
        crisis.merge(o.crisis);
        neutrality.merge(o.neutrality);
        econ.merge(o.econ);
        spoiler.merge(o.spoiler);
        vigilance.merge(o.vigilance);
        if (better_witness(o.worst, worst)) worst = o.worst;
    }
};

struct Pass2Stats {
    uint64_t n = 0;
    uint64_t any_fail = 0;
    uint64_t hot_spiral = 0;
    std::array<uint64_t, 10> fail_counts{};
    std::array<uint64_t, 3> pole_breach_counts{};
    std::array<uint64_t, 3> primary_pole_totals{};
    std::array<uint64_t, 3> primary_pole_fails{};

    uint64_t strict_corridor_n = 0, strict_corridor_fail = 0;
    uint64_t moderate_corridor_n = 0, moderate_corridor_fail = 0;
    uint64_t outside_corridor_n = 0, outside_corridor_fail = 0;

    // 9 phase-cliff curves (incl. coerced proxy-humans!)
    std::array<uint64_t, 10> p_choke_n{}, p_choke_h{};
    std::array<uint64_t, 10> p_intr_n{},  p_intr_h{};
    std::array<uint64_t, 10> p_att_n{},   p_att_h{};
    std::array<uint64_t, 10> p_hawk_n{},  p_hawk_h{};
    std::array<uint64_t, 10> p_acc_n{},   p_acc_h{};
    std::array<uint64_t, 10> p_ideo_n{},  p_ideo_h{};
    std::array<uint64_t, 10> p_comp_n{},  p_comp_h{};
    std::array<uint64_t, 10> p_disp_n{},  p_disp_h{};
    std::array<uint64_t, 10> p_proxy_n{}, p_proxy_h{}; // coerced_proxy -> any_fail

    Witness w_worst_overall;
    Witness w_f1_preempt;
    Witness w_f2_sov;
    Witness w_f3_shadow;
    Witness w_f5_accident;
    Witness w_f6_ideology;
    Witness w_f9_vigilance;
    Witness w_coerced_proxy;
    Witness w_sneakiest_low_norm;

    void merge(const Pass2Stats& o) {
        n += o.n;
        any_fail += o.any_fail;
        hot_spiral += o.hot_spiral;
        for (int i = 0; i < 10; ++i) {
            fail_counts[i] += o.fail_counts[i];
            p_choke_n[i] += o.p_choke_n[i]; p_choke_h[i] += o.p_choke_h[i];
            p_intr_n[i]  += o.p_intr_n[i];  p_intr_h[i]  += o.p_intr_h[i];
            p_att_n[i]   += o.p_att_n[i];   p_att_h[i]   += o.p_att_h[i];
            p_hawk_n[i]  += o.p_hawk_n[i];  p_hawk_h[i]  += o.p_hawk_h[i];
            p_acc_n[i]   += o.p_acc_n[i];   p_acc_h[i]   += o.p_acc_h[i];
            p_ideo_n[i]  += o.p_ideo_n[i];  p_ideo_h[i]  += o.p_ideo_h[i];
            p_comp_n[i]  += o.p_comp_n[i];  p_comp_h[i]  += o.p_comp_h[i];
            p_disp_n[i]  += o.p_disp_n[i];  p_disp_h[i]  += o.p_disp_h[i];
            p_proxy_n[i] += o.p_proxy_n[i]; p_proxy_h[i] += o.p_proxy_h[i];
        }
        for (int p = 0; p < 3; ++p) {
            pole_breach_counts[p]  += o.pole_breach_counts[p];
            primary_pole_totals[p] += o.primary_pole_totals[p];
            primary_pole_fails[p]  += o.primary_pole_fails[p];
        }
        strict_corridor_n      += o.strict_corridor_n;
        strict_corridor_fail   += o.strict_corridor_fail;
        moderate_corridor_n    += o.moderate_corridor_n;
        moderate_corridor_fail += o.moderate_corridor_fail;
        outside_corridor_n     += o.outside_corridor_n;
        outside_corridor_fail  += o.outside_corridor_fail;

        if (better_witness(o.w_worst_overall, w_worst_overall))         w_worst_overall = o.w_worst_overall;
        if (better_witness(o.w_f1_preempt, w_f1_preempt))               w_f1_preempt = o.w_f1_preempt;
        if (better_witness(o.w_f2_sov, w_f2_sov))                       w_f2_sov = o.w_f2_sov;
        if (better_witness(o.w_f3_shadow, w_f3_shadow))                 w_f3_shadow = o.w_f3_shadow;
        if (better_witness(o.w_f5_accident, w_f5_accident))             w_f5_accident = o.w_f5_accident;
        if (better_witness(o.w_f6_ideology, w_f6_ideology))             w_f6_ideology = o.w_f6_ideology;
        if (better_witness(o.w_f9_vigilance, w_f9_vigilance))           w_f9_vigilance = o.w_f9_vigilance;
        if (better_witness(o.w_coerced_proxy, w_coerced_proxy))         w_coerced_proxy = o.w_coerced_proxy;
        if (better_witness(o.w_sneakiest_low_norm, w_sneakiest_low_norm)) w_sneakiest_low_norm = o.w_sneakiest_low_norm;
    }
};

struct Pass3aGrid {
    std::array<uint64_t, 1024> n{};
    std::array<uint64_t, 1024> any_fail{};
    std::array<uint64_t, 1024> hot_spiral{};
    std::array<uint64_t, 1024> f10_cascade{};
    uint64_t total_n = 0;

    void merge(const Pass3aGrid& o) {
        total_n += o.total_n;
        for (int i = 0; i < 1024; ++i) {
            n[i]           += o.n[i];
            any_fail[i]    += o.any_fail[i];
            hot_spiral[i]  += o.hot_spiral[i];
            f10_cascade[i] += o.f10_cascade[i];
        }
    }
};

struct Pass3bGuards {
    std::array<uint64_t, 64> n{};
    std::array<uint64_t, 64> any_fail{};
    std::array<uint64_t, 64> hot_spiral{};
    std::array<std::array<uint64_t, 10>, 64> fail_counts{};
    uint64_t total_n = 0;

    void merge(const Pass3bGuards& o) {
        total_n += o.total_n;
        for (int g = 0; g < 64; ++g) {
            n[g]          += o.n[g];
            any_fail[g]   += o.any_fail[g];
            hot_spiral[g] += o.hot_spiral[g];
            for (int b = 0; b < 10; ++b) fail_counts[g][b] += o.fail_counts[g][b];
        }
    }
};

inline int bin10(double v) {
    int b = static_cast<int>(v * 10.0);
    if (b < 0) b = 0;
    if (b > 9) b = 9;
    return b;
}

// Explicit S_3 permutation invariance verification harness (--check-permutation)
int run_permutation_check() {
    const int perms[6][3] = {
        {0, 1, 2}, {0, 2, 1}, {1, 0, 2},
        {1, 2, 0}, {2, 0, 1}, {2, 1, 0}
    };
    GuardConfig g_sym{true, true, true, true, true, true, REGIME_SYMMETRIC, 0.28, 0.0, 0.0};
    GuardConfig g_a0 {false, false, false, false, false, false, REGIME_UNIPOLAR_INCUMB, 0.25, 0.0, 0.0};
    GuardConfig g_a1 {false, false, false, false, true, false, REGIME_BILATERAL_AB, 0.65, 0.011, 0.010};

    uint64_t sym_exact = 0;
    uint64_t a0_asym_diffs = 0;
    uint64_t a1_asym_diffs = 0;
    const uint64_t N = 10000ULL;

    for (uint64_t i = 0; i < N; ++i) {
        uint64_t sk = (i * 0x9e3779b97f4a7c15ULL) ^ 0xFEEDFACEULL;
        uint64_t gk = (i * 0xbf58476d1ce4e5b9ULL) ^ 0xCAFEBABEULL;
        StressVec base = sample_wide_adversarial(sk, i);
        Outcome ref_sym = simulate_40q(gk, g_sym, base);
        Outcome ref_a0  = simulate_40q(gk, g_a0,  base);
        Outcome ref_a1  = simulate_40q(gk, g_a1,  base);

        bool all6_sym_match = true;
        bool a0_diff = false;
        bool a1_diff = false;
        for (int k = 1; k < 6; ++k) {
            StressVec perm = base;
            for (int p = 0; p < 3; ++p) perm.pole[p] = base.pole[perms[k][p]];
            Outcome o_sym = simulate_40q(gk, g_sym, perm);
            Outcome o_a0  = simulate_40q(gk, g_a0,  perm);
            Outcome o_a1  = simulate_40q(gk, g_a1,  perm);
            if (o_sym.preempt != ref_sym.preempt || o_sym.sov_min != ref_sym.sov_min ||
                o_sym.shadow_max != ref_sym.shadow_max || o_sym.stab_min != ref_sym.stab_min ||
                o_sym.crisis != ref_sym.crisis || o_sym.neutrality != ref_sym.neutrality ||
                o_sym.econ_min != ref_sym.econ_min || o_sym.spoiler != ref_sym.spoiler ||
                o_sym.vigilance != ref_sym.vigilance || o_sym.fail_mask != ref_sym.fail_mask) {
                all6_sym_match = false;
            }
            if (o_a0.sov_min != ref_a0.sov_min || o_a0.econ_min != ref_a0.econ_min || o_a0.fail_mask != ref_a0.fail_mask) a0_diff = true;
            if (o_a1.shadow_max != ref_a1.shadow_max || o_a1.sov_min != ref_a1.sov_min || o_a1.fail_mask != ref_a1.fail_mask) a1_diff = true;
        }
        if (all6_sym_match) sym_exact++;
        if (a0_diff) a0_asym_diffs++;
        if (a1_diff) a1_asym_diffs++;
    }
    std::printf("S3_PERMUTATION_CHECK n=%llu sym_A4_bit_exact=%llu/%llu A0_asymmetric_cases=%llu A1_asymmetric_cases=%llu\n",
        (unsigned long long)N, (unsigned long long)sym_exact, (unsigned long long)N,
        (unsigned long long)a0_asym_diffs, (unsigned long long)a1_asym_diffs);
    return (sym_exact == N && a0_asym_diffs > N / 5 && a1_asym_diffs > N / 5) ? 0 : 1;
}

ArmStats run_pass1_arm(const std::string& id, uint64_t start, uint64_t cnt, uint64_t seed, const GuardConfig& cfg) {
    int nthreads = omp_get_max_threads();
    std::vector<ArmStats> locals(nthreads);

    #pragma omp parallel
    {
        int tid = omp_get_thread_num();
        ArmStats& acc = locals[tid];
        #pragma omp for schedule(static)
        for (uint64_t i = 0; i < cnt; ++i) {
            uint64_t traj_id = start + i;
            uint64_t stress_key = (traj_id * 0x9e3779b97f4a7c15ULL) ^ (seed + 0x11111111ULL);
            uint64_t sim_key    = (traj_id * 0xbf58476d1ce4e5b9ULL) ^ (seed + 0x22222222ULL);
            StressVec st = sample_good_faith_stress(stress_key);
            Outcome out  = simulate_40q(sim_key, cfg, st);

            acc.n++;
            acc.primary_pole_totals[st.primary_pole]++;
            if (out.fail_mask != 0) {
                acc.any_fail++;
                acc.primary_pole_fails[st.primary_pole]++;
            }
            for (int p = 0; p < 3; ++p) {
                if (out.pole_breach_mask & (1u << p)) acc.pole_breach_counts[p]++;
            }
            if (out.hot_spiral) acc.hot_spiral++;
            for (int b = 0; b < 10; ++b) {
                if (out.fail_mask & (1u << b)) acc.fail_counts[b]++;
            }
            acc.preempt.add(out.preempt);
            acc.sov_min.add(out.sov_min);
            acc.shadow.add(out.shadow_max);
            acc.stability.add(out.stab_min);
            acc.crisis.add(out.crisis);
            acc.neutrality.add(out.neutrality);
            acc.econ.add(out.econ_min);
            acc.spoiler.add(out.spoiler);
            acc.vigilance.add(out.vigilance);

            double wscore = out.fail_count * 2.0 + out.preempt + out.crisis + (1.0 - out.sov_min) + out.shadow_max;
            if (!acc.worst.valid || wscore > acc.worst.score || (wscore == acc.worst.score && traj_id < acc.worst.traj_id)) {
                acc.worst = Witness{true, traj_id, wscore, compute_stress_norm(st), st, out};
            }
        }
    }

    ArmStats merged;
    merged.id = id;
    for (int t = 0; t < nthreads; ++t) merged.merge(locals[t]);
    return merged;
}

Pass2Stats run_pass2_wide(uint64_t start, uint64_t cnt, uint64_t seed, const GuardConfig& g_full) {
    int nthreads = omp_get_max_threads();
    std::vector<Pass2Stats> locals(nthreads);

    #pragma omp parallel
    {
        int tid = omp_get_thread_num();
        Pass2Stats& acc = locals[tid];
        #pragma omp for schedule(static)
        for (uint64_t i = 0; i < cnt; ++i) {
            uint64_t traj_id = start + i;
            uint64_t stress_key = (traj_id * 0x9e3779b97f4a7c15ULL) ^ (seed + 0x33333333ULL);
            uint64_t sim_key    = (traj_id * 0x94d049bb133111ebULL) ^ (seed + 0x44444444ULL);
            StressVec st = sample_wide_adversarial(stress_key, traj_id);
            Outcome out  = simulate_40q(sim_key, g_full, st);

            bool failed = (out.fail_mask != 0);
            acc.n++;
            acc.primary_pole_totals[st.primary_pole]++;
            if (failed) {
                acc.any_fail++;
                acc.primary_pole_fails[st.primary_pole]++;
            }
            for (int p = 0; p < 3; ++p) {
                if (out.pole_breach_mask & (1u << p)) acc.pole_breach_counts[p]++;
            }
            if (out.hot_spiral) acc.hot_spiral++;
            for (int b = 0; b < 10; ++b) {
                if (out.fail_mask & (1u << b)) acc.fail_counts[b]++;
            }

            double max_intr = sym_max3(st.pole[0].intrusive, st.pole[1].intrusive, st.pole[2].intrusive);
            double max_cov  = sym_max3(st.pole[0].covert,    st.pole[1].covert,    st.pole[2].covert);
            double max_hwk  = sym_max3(st.pole[0].hawk,      st.pole[1].hawk,      st.pole[2].hawk);

            // Nested narrow safe-corridor classification (explicitly includes coerced_proxy bound!)
            bool in_strict = (st.dispersion_level >= 0.75) && (st.hw_attest_coverage >= 0.70)
                          && (st.coerced_proxy <= 0.25)    && (st.complacency_rate <= 0.35)
                          && (max_hwk <= 0.35)             && (st.accident_rate <= 0.35)
                          && (st.black_swan <= 0.30)       && (max_cov <= 0.45)
                          && (st.ideology_capture <= 0.50);
            bool in_mod    = (st.dispersion_level >= 0.60) && (st.hw_attest_coverage >= 0.55)
                          && (st.coerced_proxy <= 0.40)    && (st.complacency_rate <= 0.50)
                          && (max_hwk <= 0.50)             && (st.accident_rate <= 0.50)
                          && (st.black_swan <= 0.45);
            if (in_strict) {
                acc.strict_corridor_n++;
                if (failed) acc.strict_corridor_fail++;
            } else if (in_mod) {
                acc.moderate_corridor_n++;
                if (failed) acc.moderate_corridor_fail++;
            } else {
                acc.outside_corridor_n++;
                if (failed) acc.outside_corridor_fail++;
            }

            // 9 phase-cliff curves
            int b_choke = bin10(st.chokepoint_pressure); acc.p_choke_n[b_choke]++; if (out.fail_mask & FB_F1_PREEMPT)       acc.p_choke_h[b_choke]++;
            int b_intr  = bin10(max_intr);               acc.p_intr_n[b_intr]++;   if (out.fail_mask & FB_F2_SOVEREIGNTY)   acc.p_intr_h[b_intr]++;
            int b_att   = bin10(st.hw_attest_coverage);  acc.p_att_n[b_att]++;     if (out.fail_mask & FB_F3_SHADOW)        acc.p_att_h[b_att]++;
            int b_hawk  = bin10(max_hwk);                acc.p_hawk_n[b_hawk]++;   if (out.fail_mask & FB_F4_HAWK_RUPTURE)  acc.p_hawk_h[b_hawk]++;
            int b_acc   = bin10(st.accident_rate);       acc.p_acc_n[b_acc]++;     if (out.fail_mask & FB_F5_CRISIS_SPIRAL) acc.p_acc_h[b_acc]++;
            int b_ideo  = bin10(st.ideology_capture);    acc.p_ideo_n[b_ideo]++;   if (out.fail_mask & FB_F6_ROOT_CAPTURE)  acc.p_ideo_h[b_ideo]++;
            int b_comp  = bin10(st.complacency_rate);    acc.p_comp_n[b_comp]++;   if (out.fail_mask & FB_F9_ATROPHY)       acc.p_comp_h[b_comp]++;
            int b_disp  = bin10(st.dispersion_level);    acc.p_disp_n[b_disp]++;   if (failed)                              acc.p_disp_h[b_disp]++;
            int b_prx   = bin10(st.coerced_proxy);       acc.p_proxy_n[b_prx]++;   if (failed)                              acc.p_proxy_h[b_prx]++;

            if (failed) {
                double sc_ov = out.fail_count * 2.0 + out.preempt + out.crisis + (1.0 - out.sov_min) + out.shadow_max;
                if (!acc.w_worst_overall.valid || sc_ov > acc.w_worst_overall.score || (sc_ov == acc.w_worst_overall.score && traj_id < acc.w_worst_overall.traj_id)) {
                    acc.w_worst_overall = Witness{true, traj_id, sc_ov, compute_stress_norm(st), st, out};
                }
                if (out.fail_mask & FB_F1_PREEMPT) {
                    double sc = out.preempt - 0.10 * st.chokepoint_pressure;
                    if (!acc.w_f1_preempt.valid || sc > acc.w_f1_preempt.score || (sc == acc.w_f1_preempt.score && traj_id < acc.w_f1_preempt.traj_id))
                        acc.w_f1_preempt = Witness{true, traj_id, sc, compute_stress_norm(st), st, out};
                }
                if (out.fail_mask & FB_F2_SOVEREIGNTY) {
                    double sc = (1.0 - out.sov_min) - 0.10 * max_intr;
                    if (!acc.w_f2_sov.valid || sc > acc.w_f2_sov.score || (sc == acc.w_f2_sov.score && traj_id < acc.w_f2_sov.traj_id))
                        acc.w_f2_sov = Witness{true, traj_id, sc, compute_stress_norm(st), st, out};
                }
                if (out.fail_mask & FB_F3_SHADOW) {
                    double sc = out.shadow_max - 0.10 * max_cov;
                    if (!acc.w_f3_shadow.valid || sc > acc.w_f3_shadow.score || (sc == acc.w_f3_shadow.score && traj_id < acc.w_f3_shadow.traj_id))
                        acc.w_f3_shadow = Witness{true, traj_id, sc, compute_stress_norm(st), st, out};
                }
                if (out.fail_mask & FB_F5_CRISIS_SPIRAL) {
                    double sc = out.crisis - 0.10 * st.accident_rate;
                    if (!acc.w_f5_accident.valid || sc > acc.w_f5_accident.score || (sc == acc.w_f5_accident.score && traj_id < acc.w_f5_accident.traj_id))
                        acc.w_f5_accident = Witness{true, traj_id, sc, compute_stress_norm(st), st, out};
                }
                if (out.fail_mask & FB_F6_ROOT_CAPTURE) {
                    double sc = (1.0 - out.neutrality) - 0.10 * st.ideology_capture;
                    if (!acc.w_f6_ideology.valid || sc > acc.w_f6_ideology.score || (sc == acc.w_f6_ideology.score && traj_id < acc.w_f6_ideology.traj_id))
                        acc.w_f6_ideology = Witness{true, traj_id, sc, compute_stress_norm(st), st, out};
                }
                if (out.fail_mask & FB_F9_ATROPHY) {
                    double sc = (1.0 - out.vigilance) - 0.10 * st.complacency_rate;
                    if (!acc.w_f9_vigilance.valid || sc > acc.w_f9_vigilance.score || (sc == acc.w_f9_vigilance.score && traj_id < acc.w_f9_vigilance.traj_id))
                        acc.w_f9_vigilance = Witness{true, traj_id, sc, compute_stress_norm(st), st, out};
                }
                if (st.coerced_proxy >= 0.50 && st.dispersion_level >= 0.70 && st.hw_attest_coverage >= 0.70 && st.complacency_rate <= 0.30) {
                    double sn = compute_stress_norm(st);
                    double sc = -sn;
                    if (!acc.w_coerced_proxy.valid || sc > acc.w_coerced_proxy.score || (sc == acc.w_coerced_proxy.score && traj_id < acc.w_coerced_proxy.traj_id))
                        acc.w_coerced_proxy = Witness{true, traj_id, sc, sn, st, out};
                }
                if (st.dispersion_level >= 0.70 && st.hw_attest_coverage >= 0.70) {
                    double sn = compute_stress_norm(st);
                    double sc = -sn;
                    if (!acc.w_sneakiest_low_norm.valid || sc > acc.w_sneakiest_low_norm.score || (sc == acc.w_sneakiest_low_norm.score && traj_id < acc.w_sneakiest_low_norm.traj_id))
                        acc.w_sneakiest_low_norm = Witness{true, traj_id, sc, sn, st, out};
                }
            }
        }
    }

    Pass2Stats merged;
    for (int t = 0; t < nthreads; ++t) merged.merge(locals[t]);
    return merged;
}

Pass3aGrid run_pass3a_grid(uint64_t start_per_cell, uint64_t cnt_per_cell, uint64_t seed, const GuardConfig& g_full) {
    int nthreads = omp_get_max_threads();
    std::vector<Pass3aGrid> locals(nthreads);

    #pragma omp parallel
    {
        int tid = omp_get_thread_num();
        Pass3aGrid& acc = locals[tid];
        #pragma omp for schedule(static)
        for (int mask = 0; mask < 1024; ++mask) {
            for (uint64_t i = 0; i < cnt_per_cell; ++i) {
                uint64_t traj_id = start_per_cell + i;
                uint64_t key_base = (static_cast<uint64_t>(mask) << 36) ^ traj_id;
                uint64_t stress_key = (key_base * 0x9e3779b97f4a7c15ULL) ^ (seed + 0x55555555ULL);
                uint64_t sim_key    = (key_base * 0xbf58476d1ce4e5b9ULL) ^ (seed + 0x66666666ULL);
                StressVec st = sample_bitmask_stress(stress_key, mask);
                Outcome out  = simulate_40q(sim_key, g_full, st);

                acc.total_n++;
                acc.n[mask]++;
                if (out.fail_mask != 0)              acc.any_fail[mask]++;
                if (out.hot_spiral)                  acc.hot_spiral[mask]++;
                if (out.fail_mask & FB_F10_CASCADE)  acc.f10_cascade[mask]++;
            }
        }
    }

    Pass3aGrid merged;
    for (int t = 0; t < nthreads; ++t) merged.merge(locals[t]);
    return merged;
}

Pass3bGuards run_pass3b_guards(uint64_t start_per_guard, uint64_t cnt_per_guard, uint64_t seed) {
    int nthreads = omp_get_max_threads();
    std::vector<Pass3bGuards> locals(nthreads);

    #pragma omp parallel
    {
        int tid = omp_get_thread_num();
        Pass3bGuards& acc = locals[tid];
        #pragma omp for schedule(static)
        for (int gmask = 0; gmask < 64; ++gmask) {
            GuardConfig cfg = guard_from_mask(gmask);
            for (uint64_t i = 0; i < cnt_per_guard; ++i) {
                uint64_t traj_id = start_per_guard + i;
                uint64_t stress_key = (traj_id * 0x9e3779b97f4a7c15ULL) ^ (seed + 0x77777777ULL);
                uint64_t sim_key    = (traj_id * 0x94d049bb133111ebULL) ^ (seed + 0x88888888ULL);
                StressVec st = sample_good_faith_stress(stress_key);
                Outcome out  = simulate_40q(sim_key, cfg, st);

                acc.total_n++;
                acc.n[gmask]++;
                if (out.fail_mask != 0) acc.any_fail[gmask]++;
                if (out.hot_spiral)     acc.hot_spiral[gmask]++;
                for (int b = 0; b < 10; ++b) {
                    if (out.fail_mask & (1u << b)) acc.fail_counts[gmask][b]++;
                }
            }
        }
    }

    Pass3bGuards merged;
    for (int t = 0; t < nthreads; ++t) merged.merge(locals[t]);
    return merged;
}

std::string hist_json(const Hist& h) {
    std::ostringstream oss;
    oss << std::fixed << std::setprecision(12);
    oss << "{\"count\":" << h.count
        << ",\"sum\":" << h.sum
        << std::setprecision(6)
        << ",\"mean\":" << h.mean()
        << ",\"p01\":" << h.quantile(0.01)
        << ",\"p10\":" << h.quantile(0.10)
        << ",\"p50\":" << h.quantile(0.50)
        << ",\"p90\":" << h.quantile(0.90)
        << ",\"p99\":" << h.quantile(0.99)
        << ",\"min_extreme\":" << (h.count ? h.min_v : 0.0)
        << ",\"max_extreme\":" << (h.count ? h.max_v : 0.0)
        << ",\"bins\":[";
    for (int i = 0; i < HIST_BINS; ++i) {
        oss << h.bins[i] << (i + 1 < HIST_BINS ? "," : "");
    }
    oss << "]}";
    return oss.str();
}

std::string witness_json(const Witness& w) {
    if (!w.valid) return "null";
    std::ostringstream oss;
    oss << std::fixed << std::setprecision(15);
    oss << "{\"traj_id\":" << w.traj_id
        << ",\"score\":" << w.score
        << ",\"stress_norm\":" << w.stress_norm
        << std::setprecision(6)
        << ",\"fail_count\":" << static_cast<int>(w.out.fail_count)
        << ",\"fail_mask\":" << w.out.fail_mask
        << ",\"pole_breach_mask\":" << static_cast<int>(w.out.pole_breach_mask)
        << ",\"hot_spiral\":" << (w.out.hot_spiral ? "true" : "false")
        << ",\"primary_pole\":" << static_cast<int>(w.st.primary_pole)
        << ",\"stress\":{\"chokepoint\":" << w.st.chokepoint_pressure
        << ",\"intrusive_max\":" << sym_max3(w.st.pole[0].intrusive, w.st.pole[1].intrusive, w.st.pole[2].intrusive)
        << ",\"covert_max\":"    << sym_max3(w.st.pole[0].covert,    w.st.pole[1].covert,    w.st.pole[2].covert)
        << ",\"hawk_max\":"      << sym_max3(w.st.pole[0].hawk,      w.st.pole[1].hawk,      w.st.pole[2].hawk)
        << ",\"macro_max\":"     << sym_max3(w.st.pole[0].macro,     w.st.pole[1].macro,     w.st.pole[2].macro)
        << ",\"accident\":" << w.st.accident_rate
        << ",\"ideology\":" << w.st.ideology_capture
        << ",\"spoiler\":" << w.st.spoiler_pressure
        << ",\"complacency\":" << w.st.complacency_rate
        << ",\"coerced_proxy\":" << w.st.coerced_proxy
        << ",\"black_swan\":" << w.st.black_swan
        << ",\"hw_attest\":" << w.st.hw_attest_coverage
        << ",\"dispersion\":" << w.st.dispersion_level << "}"
        << ",\"terminal\":{\"preempt\":" << w.out.preempt
        << ",\"sov_min\":" << w.out.sov_min
        << ",\"shadow_max\":" << w.out.shadow_max
        << ",\"stab_min\":" << w.out.stab_min
        << ",\"crisis\":" << w.out.crisis
        << ",\"neutrality\":" << w.out.neutrality
        << ",\"econ_min\":" << w.out.econ_min
        << ",\"spoiler\":" << w.out.spoiler
        << ",\"vigilance\":" << w.out.vigilance << "}}";
    return oss.str();
}

} // namespace

int main(int argc, char** argv) {
    if (argc >= 2 && std::string(argv[1]) == "--check-permutation") {
        return run_permutation_check();
    }

    std::string out_path  = "thucydides_10b_shard.json";
    uint64_t n_p1_arm     = 400000000ULL;
    uint64_t n_p2_wide    = 6000000000ULL;
    uint64_t n_p3a_cell   = 1000000ULL;
    uint64_t n_p3b_guard  = 15250000ULL;
    uint64_t shard_idx    = 0;
    uint64_t num_shards   = 1;

    if (argc >= 2) out_path    = argv[1];
    if (argc >= 3) n_p1_arm    = std::stoull(argv[2]);
    if (argc >= 4) n_p2_wide   = std::stoull(argv[3]);
    if (argc >= 5) n_p3a_cell  = std::stoull(argv[4]);
    if (argc >= 6) n_p3b_guard = std::stoull(argv[5]);
    if (argc >= 7) shard_idx   = std::stoull(argv[6]);
    if (argc >= 8) num_shards  = std::stoull(argv[7]);
    if (num_shards == 0 || shard_idx >= num_shards) {
        std::fprintf(stderr, "Invalid shard_idx/num_shards\n");
        return 2;
    }

    auto slice_range = [&](uint64_t total) -> std::pair<uint64_t, uint64_t> {
        uint64_t base  = total / num_shards;
        uint64_t rem   = total % num_shards;
        uint64_t start = shard_idx * base + std::min(shard_idx, rem);
        uint64_t cnt   = base + (shard_idx < rem ? 1ULL : 0ULL);
        return {start, cnt};
    };

    const uint64_t SEED = 202612020001ULL;
    auto t0 = std::chrono::steady_clock::now();

    // Five non-strawman institutional comparators (identical linear stress equations; genuine pole asymmetry on A0/A1)
    GuardConfig g_a0{false, false, false, false, false, false, REGIME_UNIPOLAR_INCUMB, 0.25, 0.000, 0.000};
    GuardConfig g_a1{false, false, false, false, true,  false, REGIME_BILATERAL_AB,    0.72, 0.016, 0.014}; // Strong classical bilateral arms control (A & B verified, hotline, active vigilance; C excluded, intrusive inspection)
    GuardConfig g_a2{true,  false, false, false, true,  false, REGIME_SYMMETRIC,       0.30, 0.006, 0.004}; // Open distributed compute + crisis hotline
    GuardConfig g_a3{false, true,  false, true,  true,  true,  REGIME_SYMMETRIC,       0.30, 0.000, 0.000}; // Symmetric ZK treaty + narrow root + vigilance, NO compute dispersion or hw attestation
    GuardConfig g_a4{true,  true,  true,  true,  true,  true,  REGIME_SYMMETRIC,       0.28, 0.000, 0.000}; // Full 6-invariant symmetric fractal binding

    std::vector<std::pair<std::string, GuardConfig>> arms = {
        {"A0_unipolar_chokepoint",            g_a0},
        {"A1_classical_bilateral_arms_ctrl",  g_a1},
        {"A2_open_compute_plus_hotline",      g_a2},
        {"A3_zk_treaty_no_dispersion",        g_a3},
        {"A4_full_symmetric_fractal",         g_a4},
    };

    auto [p1_start, p1_cnt] = slice_range(n_p1_arm);
    std::vector<ArmStats> p1_res;
    for (const auto& [name, cfg] : arms) {
        auto ts = std::chrono::steady_clock::now();
        ArmStats s = run_pass1_arm(name, p1_start, p1_cnt, SEED, cfg);
        double sec = std::chrono::duration<double>(std::chrono::steady_clock::now() - ts).count();
        std::fprintf(stderr, "[P1 shard %llu/%llu] %-34s n=%llu wall=%.2fs | fail=%.4f%% hot=%.4f%% poleBreach=(%.2f%%,%.2f%%,%.2f%%)\n",
            (unsigned long long)shard_idx, (unsigned long long)num_shards, name.c_str(),
            (unsigned long long)s.n, sec,
            100.0 * s.any_fail / std::max<uint64_t>(1, s.n),
            100.0 * s.hot_spiral / std::max<uint64_t>(1, s.n),
            100.0 * s.pole_breach_counts[0] / std::max<uint64_t>(1, s.n),
            100.0 * s.pole_breach_counts[1] / std::max<uint64_t>(1, s.n),
            100.0 * s.pole_breach_counts[2] / std::max<uint64_t>(1, s.n));
        p1_res.push_back(std::move(s));
    }

    auto [p2_start, p2_cnt] = slice_range(n_p2_wide);
    auto t2 = std::chrono::steady_clock::now();
    Pass2Stats p2 = run_pass2_wide(p2_start, p2_cnt, SEED, g_a4);
    double sec2 = std::chrono::duration<double>(std::chrono::steady_clock::now() - t2).count();
    std::fprintf(stderr, "[P2 shard %llu/%llu] Wide-MultiPole n=%llu wall=%.2fs | A4_fail=%.4f%% strict_corr_fail=%.4f%% (%llu/%llu)\n",
        (unsigned long long)shard_idx, (unsigned long long)num_shards,
        (unsigned long long)p2.n, sec2,
        100.0 * p2.any_fail / std::max<uint64_t>(1, p2.n),
        100.0 * p2.strict_corridor_fail / std::max<uint64_t>(1, p2.strict_corridor_n),
        (unsigned long long)p2.strict_corridor_fail, (unsigned long long)p2.strict_corridor_n);

    auto [p3a_start, p3a_cnt] = slice_range(n_p3a_cell);
    auto t3a = std::chrono::steady_clock::now();
    Pass3aGrid p3a = run_pass3a_grid(p3a_start, p3a_cnt, SEED, g_a4);
    double sec3a = std::chrono::duration<double>(std::chrono::steady_clock::now() - t3a).count();
    std::fprintf(stderr, "[P3a shard %llu/%llu] 2^10 Grid n=%llu wall=%.2fs | mask0_fail=%.4f%% mask1023_fail=%.4f%%\n",
        (unsigned long long)shard_idx, (unsigned long long)num_shards,
        (unsigned long long)p3a.total_n, sec3a,
        100.0 * p3a.any_fail[0] / std::max<uint64_t>(1, p3a.n[0]),
        100.0 * p3a.any_fail[1023] / std::max<uint64_t>(1, p3a.n[1023]));

    auto [p3b_start, p3b_cnt] = slice_range(n_p3b_guard);
    auto t3b = std::chrono::steady_clock::now();
    Pass3bGuards p3b = run_pass3b_guards(p3b_start, p3b_cnt, SEED);
    double sec3b = std::chrono::duration<double>(std::chrono::steady_clock::now() - t3b).count();
    double total_sec = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    uint64_t shard_total_futures = 5ULL * p1_cnt + p2_cnt + p3a.total_n + p3b.total_n;

    std::fprintf(stderr, "[P3b shard %llu/%llu] 2^6 Lattice n=%llu wall=%.2fs | g0=%.4f%% g63=%.4f%% | SHARD TOTAL=%llu (%.2fB traj-qtrs) in %.2fs (%d thr)\n",
        (unsigned long long)shard_idx, (unsigned long long)num_shards,
        (unsigned long long)p3b.total_n, sec3b,
        100.0 * p3b.any_fail[0] / std::max<uint64_t>(1, p3b.n[0]),
        100.0 * p3b.any_fail[63] / std::max<uint64_t>(1, p3b.n[63]),
        (unsigned long long)shard_total_futures,
        (static_cast<double>(shard_total_futures) * Q) / 1e9,
        total_sec, omp_get_max_threads());

    std::ofstream out(out_path);
    out << std::fixed << std::setprecision(5);
    out << "{\n";
    out << "  \"schema\": \"atlas3d.thucydides.10b.multipole.shard.v2\",\n";
    out << "  \"epistemic_label\": \"COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST\",\n";
    out << "  \"seed\": " << SEED << ",\n";
    out << "  \"horizon_quarters\": " << Q << ",\n";
    out << "  \"shard_idx\": " << shard_idx << ",\n";
    out << "  \"num_shards\": " << num_shards << ",\n";
    out << "  \"threads\": " << omp_get_max_threads() << ",\n";
    out << "  \"wall_seconds\": " << total_sec << ",\n";
    out << "  \"pass1_per_arm_futures\": " << p1_cnt << ",\n";
    out << "  \"pass2_wide_futures\": " << p2_cnt << ",\n";
    out << "  \"pass3a_grid_futures\": " << p3a.total_n << ",\n";
    out << "  \"pass3b_guard_futures\": " << p3b.total_n << ",\n";
    out << "  \"shard_total_futures\": " << shard_total_futures << ",\n";
    out << "  \"shard_total_trajectory_quarters\": " << (shard_total_futures * static_cast<uint64_t>(Q)) << ",\n";

    out << "  \"pass1_arms\": {\n";
    for (size_t k = 0; k < p1_res.size(); ++k) {
        const auto& s = p1_res[k];
        out << "    \"" << s.id << "\": {\n"
            << "      \"n\": " << s.n << ",\n"
            << "      \"any_fail_count\": " << s.any_fail << ",\n"
            << "      \"hot_spiral_count\": " << s.hot_spiral << ",\n"
            << "      \"pole_breach_counts\": [" << s.pole_breach_counts[0] << "," << s.pole_breach_counts[1] << "," << s.pole_breach_counts[2] << "],\n"
            << "      \"primary_pole_totals\": [" << s.primary_pole_totals[0] << "," << s.primary_pole_totals[1] << "," << s.primary_pole_totals[2] << "],\n"
            << "      \"primary_pole_fails\": [" << s.primary_pole_fails[0] << "," << s.primary_pole_fails[1] << "," << s.primary_pole_fails[2] << "],\n"
            << "      \"failure_modes_counts\": {";
        for (int b = 0; b < 10; ++b) {
            out << "\"" << FAIL_NAMES[b] << "\":" << s.fail_counts[b] << (b < 9 ? "," : "");
        }
        out << "},\n"
            << "      \"preempt\": "    << hist_json(s.preempt)    << ",\n"
            << "      \"sov_min\": "    << hist_json(s.sov_min)    << ",\n"
            << "      \"shadow\": "     << hist_json(s.shadow)     << ",\n"
            << "      \"stability\": "  << hist_json(s.stability)  << ",\n"
            << "      \"crisis\": "     << hist_json(s.crisis)     << ",\n"
            << "      \"neutrality\": " << hist_json(s.neutrality) << ",\n"
            << "      \"econ\": "       << hist_json(s.econ)       << ",\n"
            << "      \"spoiler\": "    << hist_json(s.spoiler)    << ",\n"
            << "      \"vigilance\": "  << hist_json(s.vigilance)  << ",\n"
            << "      \"worst_witness\": " << witness_json(s.worst) << "\n"
            << "    }" << (k + 1 < p1_res.size() ? "," : "") << "\n";
    }
    out << "  },\n";

    out << "  \"pass2_wide_a4\": {\n";
    out << "    \"n\": " << p2.n << ",\n";
    out << "    \"any_fail_count\": " << p2.any_fail << ",\n";
    out << "    \"hot_spiral_count\": " << p2.hot_spiral << ",\n";
    out << "    \"pole_breach_counts\": [" << p2.pole_breach_counts[0] << "," << p2.pole_breach_counts[1] << "," << p2.pole_breach_counts[2] << "],\n";
    out << "    \"primary_pole_totals\": [" << p2.primary_pole_totals[0] << "," << p2.primary_pole_totals[1] << "," << p2.primary_pole_totals[2] << "],\n";
    out << "    \"primary_pole_fails\": [" << p2.primary_pole_fails[0] << "," << p2.primary_pole_fails[1] << "," << p2.primary_pole_fails[2] << "],\n";
    out << "    \"corridors\": {\n"
        << "      \"strict_n\": " << p2.strict_corridor_n << ", \"strict_fail\": " << p2.strict_corridor_fail << ",\n"
        << "      \"moderate_n\": " << p2.moderate_corridor_n << ", \"moderate_fail\": " << p2.moderate_corridor_fail << ",\n"
        << "      \"outside_n\": " << p2.outside_corridor_n << ", \"outside_fail\": " << p2.outside_corridor_fail << "\n"
        << "    },\n";
    out << "    \"failure_modes_counts\": {";
    for (int b = 0; b < 10; ++b) out << "\"" << FAIL_NAMES[b] << "\":" << p2.fail_counts[b] << (b < 9 ? "," : "");
    out << "},\n";

    auto emit_phase = [&](const char* key, const std::array<uint64_t, 10>& tot, const std::array<uint64_t, 10>& hit) {
        out << "    \"" << key << "\": [";
        for (int b = 0; b < 10; ++b) {
            out << "{\"bin\":\"" << std::setprecision(1) << (b * 0.1) << "-" << ((b + 1) * 0.1) << std::setprecision(5)
                << "\",\"n\":" << tot[b] << ",\"hits\":" << hit[b] << "}" << (b < 9 ? "," : "");
        }
        out << "],\n";
    };
    emit_phase("phase_f1_chokepoint_vs_preempt", p2.p_choke_n, p2.p_choke_h);
    emit_phase("phase_f2_intrusive_vs_sovereignty", p2.p_intr_n, p2.p_intr_h);
    emit_phase("phase_f3_hw_attest_vs_shadow", p2.p_att_n, p2.p_att_h);
    emit_phase("phase_f4_hawk_vs_stability", p2.p_hawk_n, p2.p_hawk_h);
    emit_phase("phase_f5_accident_vs_escalation", p2.p_acc_n, p2.p_acc_h);
    emit_phase("phase_f6_ideology_vs_neutrality", p2.p_ideo_n, p2.p_ideo_h);
    emit_phase("phase_f9_complacency_vs_vigilance", p2.p_comp_n, p2.p_comp_h);
    emit_phase("phase_dispersion_vs_any_fail", p2.p_disp_n, p2.p_disp_h);
    emit_phase("phase_coerced_proxy_vs_any_fail", p2.p_proxy_n, p2.p_proxy_h);

    out << "    \"witness_worst_overall\": " << witness_json(p2.w_worst_overall) << ",\n";
    out << "    \"witness_f1_preempt\": "    << witness_json(p2.w_f1_preempt)    << ",\n";
    out << "    \"witness_f2_sov\": "        << witness_json(p2.w_f2_sov)        << ",\n";
    out << "    \"witness_f3_shadow\": "     << witness_json(p2.w_f3_shadow)     << ",\n";
    out << "    \"witness_f5_accident\": "   << witness_json(p2.w_f5_accident)   << ",\n";
    out << "    \"witness_f6_ideology\": "   << witness_json(p2.w_f6_ideology)   << ",\n";
    out << "    \"witness_f9_vigilance\": "  << witness_json(p2.w_f9_vigilance)  << ",\n";
    out << "    \"witness_coerced_proxy\": " << witness_json(p2.w_coerced_proxy) << ",\n";
    out << "    \"witness_sneakiest_low_norm\": " << witness_json(p2.w_sneakiest_low_norm) << "\n";
    out << "  },\n";

    out << "  \"pass3a_2p10_shock_grid\": {\n";
    out << "    \"total_n\": " << p3a.total_n << ",\n";
    auto emit_arr1024 = [&](const char* key, const std::array<uint64_t, 1024>& arr, bool comma) {
        out << "    \"" << key << "\": [";
        for (int i = 0; i < 1024; ++i) out << arr[i] << (i + 1 < 1024 ? "," : "");
        out << "]" << (comma ? "," : "") << "\n";
    };
    emit_arr1024("n", p3a.n, true);
    emit_arr1024("any_fail", p3a.any_fail, true);
    emit_arr1024("hot_spiral", p3a.hot_spiral, true);
    emit_arr1024("f10_cascade", p3a.f10_cascade, false);
    out << "  },\n";

    out << "  \"pass3b_2p6_guard_lattice\": {\n";
    out << "    \"total_n\": " << p3b.total_n << ",\n";
    out << "    \"cells\": [\n";
    for (int g = 0; g < 64; ++g) {
        out << "      {\"gmask\":" << g
            << ",\"n\":" << p3b.n[g]
            << ",\"any_fail\":" << p3b.any_fail[g]
            << ",\"hot_spiral\":" << p3b.hot_spiral[g]
            << ",\"fail_counts\":[";
        for (int b = 0; b < 10; ++b) out << p3b.fail_counts[g][b] << (b < 9 ? "," : "");
        out << "]}" << (g < 63 ? "," : "") << "\n";
    }
    out << "    ]\n";
    out << "  }\n";
    out << "}\n";
    return 0;
}
