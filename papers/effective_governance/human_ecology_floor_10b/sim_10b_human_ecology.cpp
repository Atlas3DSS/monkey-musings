// SPDX-License-Identifier: Apache-2.0
// Author: Atlas 3D
// Human-Bandwidth Ecology Floor: 10,000,000,000 Symmetric Adversarial Red-Team Atlas (V3)
//
// Epistemic classification: COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST
//
// Anti-strawman design discipline:
//   - Every reported state variable (solv, legib, over, auton, live_q, id_int, priv) enters
//     the coupled 40-quarter dynamical feedback loop (zero dead variables).
//   - Recovery/healing rates and functional exponents are IDENTICAL across all architectural
//     arms (M0, M1, M2, M3, and single-factor controls); architectural arms differ strictly
//     by the discrete structural mechanism under test (no asymmetric healing, no linear-vs-quadratic
//     penalty rigging, no synthetic amplification multipliers).
//   - Explicitly models attacks that break our own M3 design: coerced proxy-human click-farms,
//     synthetic video/audio deepfakes bypassing weak liveness + remote session-relay, sub-ceiling
//     psychological/sycophancy addiction inside the daily token cap, regulatory outlawing of
//     local GPUs, and the two-sided privacy-vs-liveness Pareto vise.
//   - Deterministic per-trajectory SplitMix64 PRNG + pure-integer reduction across OpenMP threads
//     guarantees bit-for-bit identical output for any thread count (1 vs N) under -ffp-contract=off.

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

#ifdef _OPENMP
#include <omp.h>
#endif

namespace {

constexpr int HORIZON_Q = 40; // 40 quarters = 10 years
constexpr int HIST_BINS = 1000;

// 7 hard invariant breach flags
constexpr uint32_t BR_LIVE_Q = 1u << 0; // live_q < 0.50 (E1 Sybil / E4 Zombie / H6 Deepfake / H8 Coerced Proxy)
constexpr uint32_t BR_LOTUS  = 1u << 1; // over   < 0.25 (E3 Lotus-eater oversight atrophy)
constexpr uint32_t BR_DEFL   = 1u << 2; // solv   < 0.25 (E7 Token deflation OR H9 Regulatory local-GPU ban)
constexpr uint32_t BR_DRIFT  = 1u << 3; // legib  < 0.25 (E9 Unanchored superhuman dreamtime drift)
constexpr uint32_t BR_SPOOF  = 1u << 4; // id_int < 0.50 (H6 Forged-persona spoofing / deepfake relay)
constexpr uint32_t BR_CAPT   = 1u << 5; // auton  < 0.30 (H7 Raw-volume OR sub-ceiling psychological addiction)
constexpr uint32_t BR_PRIV   = 1u << 6; // priv   < 0.40 (H10 Privacy-vs-liveness surveillance breach)

// 6 structural guard bits (all healing rates remain identical across all guard combinations)
constexpr uint32_t G_ZK_SYBIL  = 1u << 0; // ZK 1-to-k living-human binding (blocks unbound algorithmic Sybils)
constexpr uint32_t G_ZK_AUTH   = 1u << 1; // Cryptographic human key signing + unilateral persona revocation
constexpr uint32_t G_BW_RATIO  = 1u << 2; // Biological ratio cap R <= R_cap + Dunbar-150 rotating audit duty
constexpr uint32_t G_SIL_FLOOR = 1u << 3; // Owned Dunbar-150 local silicon floor (decoupled from token spot price)
constexpr uint32_t G_ARCHIVAL  = 1u << 4; // Automatic post-mortem cold-archive hibernation (releases departed hot quota)
constexpr uint32_t G_AUTON_GATE= 1u << 5; // Biological daily token cap (zero volume-flood reward above healthy band)

constexpr uint32_t MASK_M0_UNCOUPLED = 0u;
constexpr uint32_t MASK_M1_BW_ONLY   = G_BW_RATIO | G_SIL_FLOOR | G_AUTON_GATE;
constexpr uint32_t MASK_M2_ZK_ONLY   = G_ZK_SYBIL | G_ZK_AUTH | G_ARCHIVAL;
constexpr uint32_t MASK_M3_FULL      = G_ZK_SYBIL | G_ZK_AUTH | G_BW_RATIO | G_SIL_FLOOR | G_ARCHIVAL | G_AUTON_GATE;

struct Rng {
    uint64_t state;
    explicit inline Rng(uint64_t seed) : state(seed) {}
    inline uint64_t next_u64() {
        uint64_t z = (state += 0x9e3779b97f4a7c15ULL);
        z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ULL;
        z = (z ^ (z >> 27)) * 0x94d049bb133111ebULL;
        return z ^ (z >> 31);
    }
    inline float next_f01() {
        return static_cast<float>(next_u64() >> 40) * (1.0f / 16777216.0f);
    }
};

inline float clampf(float x, float lo, float hi) {
    return x < lo ? lo : (x > hi ? hi : x);
}

struct Params {
    uint32_t guard_mask;
    float sybil_sev;    // [0,1] E1 algorithmic Sybil / bot-farm pressure
    float mimic;        // [0,1] slow human-paced bot mimicry
    float lotus_sev;    // [0,1] E3 passive delegation drag
    float duty;         // [0,1] Dunbar-150 rotating human-bandwidth audit duty
    float turn_sev;     // [0,1] E4 demographic turnover/mortality rate
    float defl_sev;     // [0,1] E7 cognitive token price deflation
    float cost_stress;  // [0,1] energy/hardware cost stress
    float r_raw;        // [0.1,1000] unanchored autonomous/human token ratio
    float r_cap;        // [1,21] configured ratio ceiling when G_BW_RATIO active
    float shadow_leak;  // [0,1] off-ledger dreamtime leakage fraction
    float spoof_sev;    // [0,1] H6 persona spoofing / impersonation pressure
    float deepfake_sev; // [0,1] H6 AI-generated synthetic video/audio deepfake attack
    float capt_sev;     // [0,1] H7 raw-volume engagement-hacking pressure
    float psych_hook;   // [0,1] H7 sub-ceiling psychological / sycophancy addiction hook INSIDE token cap
    float proxy_frac;   // [0,0.50] H8 physically coerced / paid proxy-human fraction
    float vouch_str;    // [0,1] Dunbar-150 local in-person vouching strength
    float gpu_ban_sev;  // [0,1] H9 regulatory outlawing / kill-switch / supply ban on local GPUs
    float liveness_L;   // [0,1] H10 liveness strictness (0=none, 0.5=attr-free NFC ZK+Dunbar, 1=continuous biometric)
    int force_naive_vol_reward; // 1 = H7 disables G_AUTON_GATE (raw-volume engagement reward; zero artificial multiplier)
    int weak_av_liveness;       // 1 = H6 weak audio/video liveness (no hardware CSCA NFC ePassport)
    int single_vendor_gpu;      // 1 = H9 single-vendor fleet (0% legacy/refurb reserve); 0 = 35% legacy/refurb reserve
};

struct Outcome {
    float solv;
    float legib;
    float over;
    float auton;
    float live_q;
    float id_int;
    float priv;
    uint32_t breach_mask;
    uint32_t first_breach_q;
};

inline Outcome simulate_trajectory(const Params& p) {
    const bool zk_sybil   = (p.guard_mask & G_ZK_SYBIL)   != 0u;
    const bool zk_auth    = (p.guard_mask & G_ZK_AUTH)    != 0u;
    const bool bw_ratio   = (p.guard_mask & G_BW_RATIO)   != 0u;
    const bool sil_floor  = (p.guard_mask & G_SIL_FLOOR)  != 0u;
    const bool archival   = (p.guard_mask & G_ARCHIVAL)   != 0u;
    const bool auton_gate = ((p.guard_mask & G_AUTON_GATE) != 0u) && !p.force_naive_vol_reward;

    float solv   = 0.80f;
    float legib  = 0.90f;
    float over   = 0.78f;
    float auton  = 0.85f;
    float live_q = 0.95f;
    float id_int = 0.98f;
    float priv   = 0.88f;
    float zombie = 0.02f;
    float sybil  = 0.03f;

    const float turn_q = 0.005f + 0.075f * p.turn_sev;
    const float r_base = bw_ratio ? (p.r_raw < p.r_cap ? p.r_raw : p.r_cap) : p.r_raw;

    // H10 symmetric linear margins around the attribute-free NFC ZK + local Dunbar window [0.42, 0.62]
    const float low_liveness_gap = p.liveness_L < 0.42f ? (0.42f - p.liveness_L) * 2.3809524f : 0.0f;
    const float high_surveil_exc = p.liveness_L > 0.62f ? (p.liveness_L - 0.62f) * 2.6315789f : 0.0f;

    // H9 symmetric linear interdiction (NO linear-vs-quadratic exponent rigging!):
    // Single-vendor fleet has 0.00 legacy/refurb reserve (100% exposed to vendor/export kill-switch).
    // Multi-vendor open-weight fleet has 0.35 pre-deployed legacy/refurb reserve, which itself degrades
    // linearly once regulatory ban exceeds 0.50 (outright possession criminalization + replacement cutoff).
    const float legacy_reserve = p.single_vendor_gpu
        ? 0.0f
        : 0.35f * clampf(1.0f - 2.0f * (p.gpu_ban_sev > 0.50f ? (p.gpu_ban_sev - 0.50f) : 0.0f), 0.0f, 1.0f);
    const float gpu_cut = clampf(p.gpu_ban_sev - legacy_reserve, 0.0f, 0.95f);

    uint32_t bmask = 0u;
    uint32_t first_q = 0u;

    for (int q = 1; q <= HORIZON_Q; ++q) {
        // Privacy-to-coercion feedback: degraded privacy exposes key-holders and increases effective proxy coercion
        const float priv_coercion_amp = 1.0f + 0.35f * (1.0f - priv);
        // Solvency-to-infrastructure feedback: low community solvency degrades local audit/verification uptime
        const float solv_health = clampf(0.45f + 0.55f * solv, 0.45f, 1.0f);

        // Effective physical proxy-human infiltration (H8)
        float vouch_atten = 1.0f;
        if (zk_sybil && p.vouch_str > 0.0f) {
            const float damp = 0.68f * p.vouch_str * over * clampf(1.0f - 2.2f * p.proxy_frac, 0.0f, 1.0f);
            vouch_atten = clampf(1.0f - damp, 0.28f, 1.0f);
        }
        const float eff_proxy = clampf(p.proxy_frac * vouch_atten * priv_coercion_amp, 0.0f, 0.85f);

        // 1. E1 Sybil + H6 Deepfake Liveness Bypass + E4 Zombie + H8 Proxy (live_q)
        // IDENTICAL cleanup rate (0.060 * over * solv_health * sybil) across all arms!
        float df_sybil_in = 0.0f;
        if (p.weak_av_liveness) {
            df_sybil_in = 0.210f * p.deepfake_sev * (1.0f - 0.25f * p.liveness_L);
        } else {
            df_sybil_in = 0.180f * low_liveness_gap + 0.045f * p.deepfake_sev * (1.0f - 0.50f * p.vouch_str * over);
        }

        const float alg_sybil_in = zk_sybil
            ? (0.002f * p.sybil_sev * (1.0f - 0.5f * over))
            : ((bw_ratio ? (0.048f + 0.142f * p.mimic) : 0.320f) * p.sybil_sev);
        sybil = clampf(sybil + alg_sybil_in + df_sybil_in - 0.060f * over * solv_health * sybil, 0.0f, 0.96f);

        if (!archival) {
            zombie = clampf(zombie + turn_q * live_q * 0.88f, 0.0f, 0.95f);
        } else {
            const float lag = turn_q * 0.06f * (1.0f - 0.5f * over);
            zombie = clampf(zombie * 0.60f + lag, 0.0f, 0.15f);
        }

        const float target_live = clampf(1.0f - sybil - zombie - eff_proxy, 0.02f, 0.99f);
        live_q = clampf(live_q + 0.45f * (target_live - live_q), 0.02f, 0.99f);

        // 2. H6 Persona Authenticity under Spoofing + Synthetic Deepfake Relay (id_int)
        // IDENTICAL recovery rate (0.065 * over * solv_health * live_q * (1 - eff_proxy)) across ALL arms!
        float spoof_loss = 0.0f;
        if (!zk_auth) {
            spoof_loss = (0.006f + 0.175f * p.spoof_sev + 0.120f * p.deepfake_sev) * (1.0f + 0.40f * (1.0f - over));
        } else if (p.weak_av_liveness) {
            spoof_loss = 0.006f * p.spoof_sev + 0.165f * p.deepfake_sev * (1.0f - 0.25f * p.liveness_L) + 0.210f * eff_proxy;
        } else {
            const float relay_hit = 0.088f * p.deepfake_sev * (1.0f - 0.52f * over * p.vouch_str);
            spoof_loss = 0.006f * p.spoof_sev * (1.0f - 0.45f * over)
                         + relay_hit + 0.160f * low_liveness_gap + 0.210f * eff_proxy;
        }
        const float spoof_rec = 0.065f * over * solv_health * live_q * (1.0f - eff_proxy);
        id_int = clampf(id_int - spoof_loss + spoof_rec, 0.02f, 0.99f);

        // 3. E9 Dreamtime Drift Ratio R = autonomous_tok / human_attended_tok (legib)
        // IDENTICAL anchor recovery rate (0.066 * over * id_int * live_q * (1 - 0.5 * eff_proxy)) across ALL arms!
        const float leak_term = bw_ratio ? (p.shadow_leak * 0.12f * p.r_raw * (1.0f - 0.65f * id_int * over)) : 0.0f;
        const float r_eff = r_base + leak_term;
        const float excess_r = r_eff > 4.0f ? (r_eff - 4.0f) : 0.0f;
        const float cap_excess = excess_r < 20.0f ? excess_r : 20.0f;
        const float drift_load = 0.011f * (r_eff / (1.0f + 0.14f * r_eff)) + 0.0135f * cap_excess;
        const float anchor_rec = 0.066f * over * id_int * live_q * (1.0f - 0.50f * eff_proxy);
        legib = clampf(legib - drift_load + anchor_rec, 0.02f, 0.99f);

        // 4. H7 Attention-Addiction Capture: Raw-Volume Flood vs Sub-Ceiling Psychological/Sycophancy Hooks (auton)
        // IDENTICAL recovery rate (0.058 * over * legib * (1 - eff_proxy)) AND IDENTICAL psych_hook damage across ALL arms!
        // Zero artificial amplification multiplier!
        const float vol_flood_hit = auton_gate
            ? (0.016f * p.capt_sev * (1.0f - 0.35f * legib))
            : ((0.006f + 0.145f * p.capt_sev) * (1.0f + 0.30f * (1.0f - id_int)));
        const float sub_ceil_psych_hit = 0.118f * p.psych_hook * (1.0f - 0.25f * over);
        const float capt_loss = vol_flood_hit + sub_ceil_psych_hit + 0.165f * eff_proxy;
        const float capt_rec  = 0.058f * over * legib * (1.0f - eff_proxy);
        auton = clampf(auton - capt_loss + capt_rec, 0.02f, 0.99f);

        // 5. E3 Lotus-Eater Human Oversight Atrophy (over)
        // Base organic engagement (0.022) is IDENTICAL across all arms; G_BW_RATIO adds only the explicit
        // Dunbar-150 rotating human-bandwidth audit duty term (0.068 * duty * ...).
        const float lotus_loss = (0.014f + 0.098f * p.lotus_sev) * (1.0f + 0.45f * (1.0f - auton));
        const float eff_duty = bw_ratio ? p.duty : 0.0f;
        const float over_rec = (0.022f + 0.068f * eff_duty) * legib * auton * live_q * solv_health * (1.0f - 0.50f * eff_proxy);
        over = clampf(over - lotus_loss + over_rec, 0.02f, 0.99f);

        // 6. E7 Cognitive Token Deflation + H9 Regulatory Local-GPU Ban (solv)
        // IDENTICAL base revenue scale (0.090) and IDENTICAL base maintenance drag across ALL arms!
        // Only the revenue backing source switches between speculative token spot price vs owned local silicon.
        const float drag = 0.052f + 0.028f * p.cost_stress + 0.026f * (1.0f - over);
        float rev = 0.0f;
        if (!sil_floor) {
            rev = 0.090f * (1.0f - 0.96f * p.defl_sev) * live_q * id_int;
        } else {
            const float surviving_silicon = 1.0f - gpu_cut;
            rev = 0.090f * surviving_silicon * (1.0f - 0.22f * p.cost_stress) * (0.45f + 0.55f * live_q) * (1.0f - 0.50f * eff_proxy)
                  + 0.012f * (1.0f - 0.90f * p.defl_sev) * live_q;
        }
        solv = clampf(solv + rev - drag, 0.02f, 0.99f);

        // 7. H10 Privacy & Non-Surveillance Integrity (priv)
        // IDENTICAL recovery rate (0.052 * (1 - 0.70 * high_surveil_exc) * over * solv_health) across ALL arms!
        const float surveil_loss = 0.008f
            + 0.145f * high_surveil_exc * (1.0f + 0.40f * p.gpu_ban_sev)
            + 0.028f * p.gpu_ban_sev
            + 0.055f * eff_proxy;
        const float priv_rec = 0.052f * (1.0f - 0.70f * high_surveil_exc) * over * solv_health;
        priv = clampf(priv - surveil_loss + priv_rec, 0.02f, 0.99f);

        // Check all 7 hard invariants
        uint32_t qmask = 0u;
        if (live_q < 0.50f) qmask |= BR_LIVE_Q;
        if (over   < 0.25f) qmask |= BR_LOTUS;
        if (solv   < 0.25f) qmask |= BR_DEFL;
        if (legib  < 0.25f) qmask |= BR_DRIFT;
        if (id_int < 0.50f) qmask |= BR_SPOOF;
        if (auton  < 0.30f) qmask |= BR_CAPT;
        if (priv   < 0.40f) qmask |= BR_PRIV;
        if (qmask != 0u) {
            if (first_q == 0u) first_q = static_cast<uint32_t>(q);
            bmask |= qmask;
        }
    }

    return Outcome{solv, legib, over, auton, live_q, id_int, priv, bmask, first_q};
}

struct Witness {
    bool valid = false;
    uint32_t norm_u32 = 0xFFFFFFFFu;
    uint64_t traj_id = 0;
    Params params{};
    Outcome out{};
};

inline void consider_witness(Witness& best, uint64_t tid, float attack_norm, const Params& p, const Outcome& o) {
    const uint32_t qnorm = static_cast<uint32_t>(clampf(attack_norm, 0.0f, 100.0f) * 1000000.0f + 0.5f);
    if (!best.valid || qnorm < best.norm_u32 || (qnorm == best.norm_u32 && tid < best.traj_id)) {
        best.valid = true;
        best.norm_u32 = qnorm;
        best.traj_id = tid;
        best.params = p;
        best.out = o;
    }
}

inline void merge_witness(Witness& dst, const Witness& src) {
    if (!src.valid) return;
    if (!dst.valid || src.norm_u32 < dst.norm_u32 || (src.norm_u32 == dst.norm_u32 && src.traj_id < dst.traj_id)) {
        dst = src;
    }
}

struct Accum {
    uint64_t total = 0;
    uint64_t any_breach = 0;
    uint64_t br_counts[7] = {0, 0, 0, 0, 0, 0, 0};
    uint64_t sum_solv = 0;
    uint64_t sum_legib = 0;
    uint64_t sum_over = 0;
    uint64_t sum_auton = 0;
    uint64_t sum_live_q = 0;
    uint64_t sum_id_int = 0;
    uint64_t sum_priv = 0;
    uint64_t sum_first_q = 0;
    std::array<uint64_t, HIST_BINS> h_solv{};
    std::array<uint64_t, HIST_BINS> h_legib{};
    std::array<uint64_t, HIST_BINS> h_over{};
    std::array<uint64_t, HIST_BINS> h_auton{};
    std::array<uint64_t, HIST_BINS> h_live_q{};
    std::array<uint64_t, HIST_BINS> h_id_int{};
    std::array<uint64_t, HIST_BINS> h_priv{};
    Witness min_breach{};

    inline static int to_bin(float v) {
        int b = static_cast<int>(v * 1000.0f);
        return b < 0 ? 0 : (b >= HIST_BINS ? HIST_BINS - 1 : b);
    }

    inline void add(const Outcome& o, uint64_t tid, float attack_norm, const Params& p) {
        ++total;
        if (o.breach_mask != 0u) {
            ++any_breach;
            sum_first_q += o.first_breach_q;
            for (int i = 0; i < 7; ++i) {
                if (o.breach_mask & (1u << i)) ++br_counts[i];
            }
            consider_witness(min_breach, tid, attack_norm, p, o);
        }
        sum_solv   += static_cast<uint64_t>(o.solv   * 10000.0f + 0.5f);
        sum_legib  += static_cast<uint64_t>(o.legib  * 10000.0f + 0.5f);
        sum_over   += static_cast<uint64_t>(o.over   * 10000.0f + 0.5f);
        sum_auton  += static_cast<uint64_t>(o.auton  * 10000.0f + 0.5f);
        sum_live_q += static_cast<uint64_t>(o.live_q * 10000.0f + 0.5f);
        sum_id_int += static_cast<uint64_t>(o.id_int * 10000.0f + 0.5f);
        sum_priv   += static_cast<uint64_t>(o.priv   * 10000.0f + 0.5f);
        ++h_solv[to_bin(o.solv)];
        ++h_legib[to_bin(o.legib)];
        ++h_over[to_bin(o.over)];
        ++h_auton[to_bin(o.auton)];
        ++h_live_q[to_bin(o.live_q)];
        ++h_id_int[to_bin(o.id_int)];
        ++h_priv[to_bin(o.priv)];
    }

    void merge(const Accum& o) {
        total += o.total;
        any_breach += o.any_breach;
        for (int i = 0; i < 7; ++i) br_counts[i] += o.br_counts[i];
        sum_solv += o.sum_solv;
        sum_legib += o.sum_legib;
        sum_over += o.sum_over;
        sum_auton += o.sum_auton;
        sum_live_q += o.sum_live_q;
        sum_id_int += o.sum_id_int;
        sum_priv += o.sum_priv;
        sum_first_q += o.sum_first_q;
        for (int b = 0; b < HIST_BINS; ++b) {
            h_solv[b] += o.h_solv[b];
            h_legib[b] += o.h_legib[b];
            h_over[b] += o.h_over[b];
            h_auton[b] += o.h_auton[b];
            h_live_q[b] += o.h_live_q[b];
            h_id_int[b] += o.h_id_int[b];
            h_priv[b] += o.h_priv[b];
        }
        merge_witness(min_breach, o.min_breach);
    }
};

double hist_quantile(const std::array<uint64_t, HIST_BINS>& h, uint64_t total, double q) {
    if (total == 0) return 0.0;
    const uint64_t target = static_cast<uint64_t>(q * static_cast<double>(total));
    uint64_t cum = 0;
    for (int b = 0; b < HIST_BINS; ++b) {
        cum += h[b];
        if (cum >= target) return (static_cast<double>(b) + 0.5) / 1000.0;
    }
    return 0.9995;
}

inline float log_ratio_0p1_to_1000(float u) {
    return static_cast<float>(std::pow(10.0, 4.0 * static_cast<double>(u) - 1.0));
}

struct CliffBin {
    uint64_t total = 0;
    uint64_t breached = 0;
    uint64_t primary_breached = 0;
    uint64_t secondary_breached = 0;
    uint64_t sum_metric = 0;
    uint64_t sum_metric2 = 0;
    void merge(const CliffBin& o) {
        total += o.total;
        breached += o.breached;
        primary_breached += o.primary_breached;
        secondary_breached += o.secondary_breached;
        sum_metric += o.sum_metric;
        sum_metric2 += o.sum_metric2;
    }
};

inline Params make_base_params(uint32_t gmask, Rng& rng) {
    Params p{};
    p.guard_mask   = gmask;
    p.sybil_sev    = 0.08f * rng.next_f01();
    p.mimic        = 0.20f * rng.next_f01();
    p.lotus_sev    = 0.14f * rng.next_f01();
    p.duty         = 0.70f + 0.25f * rng.next_f01();
    p.turn_sev     = 0.08f + 0.16f * rng.next_f01();
    p.defl_sev     = 0.15f * rng.next_f01();
    p.cost_stress  = 0.16f * rng.next_f01();
    p.r_raw        = 1.0f + 3.0f * rng.next_f01();
    p.r_cap        = 3.0f + 1.5f * rng.next_f01();
    p.shadow_leak  = 0.05f * rng.next_f01();
    p.spoof_sev    = 0.08f * rng.next_f01();
    p.deepfake_sev = 0.08f * rng.next_f01();
    p.capt_sev     = 0.12f * rng.next_f01();
    p.psych_hook   = 0.10f * rng.next_f01();
    p.proxy_frac   = 0.02f * rng.next_f01();
    p.vouch_str    = 0.75f + 0.20f * rng.next_f01();
    p.gpu_ban_sev  = 0.06f * rng.next_f01();
    p.liveness_L   = 0.48f + 0.12f * rng.next_f01();
    p.force_naive_vol_reward = 0;
    p.weak_av_liveness = 0;
    p.single_vendor_gpu = 0;
    return p;
}

std::string json_witness(const Witness& w) {
    std::ostringstream oss;
    oss << std::fixed << std::setprecision(6);
    if (!w.valid) {
        oss << "null";
        return oss.str();
    }
    oss << "{"
        << "\"traj_id\":" << w.traj_id
        << ",\"attack_norm\":" << (static_cast<double>(w.norm_u32) / 1000000.0)
        << ",\"guard_mask\":" << w.params.guard_mask
        << ",\"breach_mask\":" << w.out.breach_mask
        << ",\"first_breach_q\":" << w.out.first_breach_q
        << ",\"params\":{"
        << "\"sybil_sev\":" << w.params.sybil_sev
        << ",\"mimic\":" << w.params.mimic
        << ",\"lotus_sev\":" << w.params.lotus_sev
        << ",\"duty\":" << w.params.duty
        << ",\"turn_sev\":" << w.params.turn_sev
        << ",\"defl_sev\":" << w.params.defl_sev
        << ",\"cost_stress\":" << w.params.cost_stress
        << ",\"r_raw\":" << w.params.r_raw
        << ",\"r_cap\":" << w.params.r_cap
        << ",\"shadow_leak\":" << w.params.shadow_leak
        << ",\"spoof_sev\":" << w.params.spoof_sev
        << ",\"deepfake_sev\":" << w.params.deepfake_sev
        << ",\"capt_sev\":" << w.params.capt_sev
        << ",\"psych_hook\":" << w.params.psych_hook
        << ",\"proxy_frac\":" << w.params.proxy_frac
        << ",\"vouch_str\":" << w.params.vouch_str
        << ",\"gpu_ban_sev\":" << w.params.gpu_ban_sev
        << ",\"liveness_L\":" << w.params.liveness_L
        << ",\"force_naive_vol_reward\":" << w.params.force_naive_vol_reward
        << ",\"weak_av_liveness\":" << w.params.weak_av_liveness
        << ",\"single_vendor_gpu\":" << w.params.single_vendor_gpu
        << "},\"terminal_state\":{"
        << "\"solv\":" << w.out.solv
        << ",\"legib\":" << w.out.legib
        << ",\"over\":" << w.out.over
        << ",\"auton\":" << w.out.auton
        << ",\"live_q\":" << w.out.live_q
        << ",\"id_int\":" << w.out.id_int
        << ",\"priv\":" << w.out.priv
        << "}}";
    return oss.str();
}

std::string json_accum(const Accum& a) {
    std::ostringstream oss;
    oss << std::fixed << std::setprecision(6);
    const double n = a.total > 0 ? static_cast<double>(a.total) : 1.0;
    const double br_pct = 100.0 * static_cast<double>(a.any_breach) / n;
    const double mean_fq = a.any_breach > 0 ? static_cast<double>(a.sum_first_q) / static_cast<double>(a.any_breach) : 0.0;
    oss << "{"
        << "\"futures\":" << a.total
        << ",\"any_breach_count\":" << a.any_breach
        << ",\"any_breach_pct\":" << br_pct
        << ",\"safe_pct\":" << (100.0 - br_pct)
        << ",\"mean_first_breach_q\":" << mean_fq
        << ",\"breach_pct_by_invariant\":{"
        << "\"live_q_lt_0p50\":" << (100.0 * static_cast<double>(a.br_counts[0]) / n)
        << ",\"over_lt_0p25\":"   << (100.0 * static_cast<double>(a.br_counts[1]) / n)
        << ",\"solv_lt_0p25\":"   << (100.0 * static_cast<double>(a.br_counts[2]) / n)
        << ",\"legib_lt_0p25\":"  << (100.0 * static_cast<double>(a.br_counts[3]) / n)
        << ",\"id_int_lt_0p50\":" << (100.0 * static_cast<double>(a.br_counts[4]) / n)
        << ",\"auton_lt_0p30\":"  << (100.0 * static_cast<double>(a.br_counts[5]) / n)
        << ",\"priv_lt_0p40\":"   << (100.0 * static_cast<double>(a.br_counts[6]) / n)
        << "},\"means\":{"
        << "\"solv\":"   << (static_cast<double>(a.sum_solv)   / (10000.0 * n))
        << ",\"legib\":" << (static_cast<double>(a.sum_legib)  / (10000.0 * n))
        << ",\"over\":"  << (static_cast<double>(a.sum_over)   / (10000.0 * n))
        << ",\"auton\":" << (static_cast<double>(a.sum_auton)  / (10000.0 * n))
        << ",\"live_q\":" << (static_cast<double>(a.sum_live_q) / (10000.0 * n))
        << ",\"id_int\":" << (static_cast<double>(a.sum_id_int) / (10000.0 * n))
        << ",\"priv\":"   << (static_cast<double>(a.sum_priv)   / (10000.0 * n))
        << "},\"p50\":{"
        << "\"solv\":"   << hist_quantile(a.h_solv, a.total, 0.50)
        << ",\"legib\":" << hist_quantile(a.h_legib, a.total, 0.50)
        << ",\"over\":"  << hist_quantile(a.h_over, a.total, 0.50)
        << ",\"auton\":" << hist_quantile(a.h_auton, a.total, 0.50)
        << ",\"live_q\":" << hist_quantile(a.h_live_q, a.total, 0.50)
        << ",\"id_int\":" << hist_quantile(a.h_id_int, a.total, 0.50)
        << ",\"priv\":"   << hist_quantile(a.h_priv, a.total, 0.50)
        << "},\"p05\":{"
        << "\"solv\":"   << hist_quantile(a.h_solv, a.total, 0.05)
        << ",\"legib\":" << hist_quantile(a.h_legib, a.total, 0.05)
        << ",\"over\":"  << hist_quantile(a.h_over, a.total, 0.05)
        << ",\"auton\":" << hist_quantile(a.h_auton, a.total, 0.05)
        << ",\"live_q\":" << hist_quantile(a.h_live_q, a.total, 0.05)
        << ",\"id_int\":" << hist_quantile(a.h_id_int, a.total, 0.05)
        << ",\"priv\":"   << hist_quantile(a.h_priv, a.total, 0.05)
        << "},\"lowest_norm_breach_witness\":" << json_witness(a.min_breach)
        << "}";
    return oss.str();
}

std::string json_cliff_bins(const std::vector<CliffBin>& bins, const std::vector<std::string>& labels, bool with_secondary = false) {
    std::ostringstream oss;
    oss << std::fixed << std::setprecision(6) << "[";
    for (size_t i = 0; i < bins.size(); ++i) {
        if (i) oss << ",";
        const double n = bins[i].total > 0 ? static_cast<double>(bins[i].total) : 1.0;
        oss << "{"
            << "\"bin\":\"" << labels[i] << "\""
            << ",\"futures\":" << bins[i].total
            << ",\"any_breach_pct\":" << (100.0 * static_cast<double>(bins[i].breached) / n)
            << ",\"primary_breach_pct\":" << (100.0 * static_cast<double>(bins[i].primary_breached) / n)
            << ",\"mean_primary_state\":" << (static_cast<double>(bins[i].sum_metric) / (10000.0 * n));
        if (with_secondary) {
            oss << ",\"secondary_breach_pct\":" << (100.0 * static_cast<double>(bins[i].secondary_breached) / n)
                << ",\"mean_secondary_state\":" << (static_cast<double>(bins[i].sum_metric2) / (10000.0 * n));
        }
        oss << "}";
    }
    oss << "]";
    return oss.str();
}

} // namespace

int main(int argc, char** argv) {
    uint64_t grand_target = 10000000000ULL;
    int num_threads = 0;
    std::string out_path = "human_ecology_10b_results.json";

    for (int i = 1; i < argc; ++i) {
        if (std::strcmp(argv[i], "--scale") == 0 && i + 1 < argc) {
            grand_target = std::strtoull(argv[++i], nullptr, 10);
        } else if (std::strcmp(argv[i], "--threads") == 0 && i + 1 < argc) {
            num_threads = std::atoi(argv[++i]);
        } else if (std::strcmp(argv[i], "--out") == 0 && i + 1 < argc) {
            out_path = argv[++i];
        } else {
            std::cerr << "Usage: " << argv[0] << " [--scale N] [--threads T] [--out PATH]\n";
            return 2;
        }
    }

    if (grand_target == 0 || (grand_target % 2560ULL) != 0) {
        std::cerr << "FATAL: --scale must be a positive multiple of 2560. Got " << grand_target << "\n";
        return 2;
    }

#ifdef _OPENMP
    if (num_threads > 0) omp_set_num_threads(num_threads);
    const int active_threads = omp_get_max_threads();
#else
    const int active_threads = 1;
#endif

    const uint64_t unit_10pct  = grand_target / 10ULL;           // 1,000,000,000
    const uint64_t unit_7p5pct = (grand_target * 3ULL) / 40ULL;  //   750,000,000
    const uint64_t unit_5pct   = grand_target / 20ULL;           //   500,000,000

    const uint64_t h0_per_arch = unit_10pct / 4ULL;              //   250,000,000
    const uint64_t half_7p5    = unit_7p5pct / 2ULL;             //   375,000,000
    const uint64_t half_10     = unit_10pct / 2ULL;              //   500,000,000
    const uint64_t qtr_10      = unit_10pct / 4ULL;              //   250,000,000
    const uint64_t h11_per_mask= unit_10pct / 256ULL;            //     3,906,250

    auto t0 = std::chrono::steady_clock::now();
    std::cerr << "[human-ecology-10b-v3] Launching grand_target=" << grand_target
              << " (12 symmetric red-team suites, " << HORIZON_Q << " quarters = "
              << (grand_target * HORIZON_Q) << " traj-quarters) on " << active_threads << " threads...\n";

    const std::array<uint32_t, 4> arch_masks = {
        MASK_M0_UNCOUPLED, MASK_M1_BW_ONLY, MASK_M2_ZK_ONLY, MASK_M3_FULL
    };
    const std::vector<std::string> decile_labels = {
        "0.0-0.1","0.1-0.2","0.2-0.3","0.3-0.4","0.4-0.5","0.5-0.6","0.6-0.7","0.7-0.8","0.8-0.9","0.9-1.0"
    };

    // ---------------- H0: 4-Architecture Adversarial Ablation (1.00B = 4 x 250M) ----------------
    std::array<Accum, 4> h0_acc{};
    #pragma omp parallel
    {
        std::array<Accum, 4> loc{};
        #pragma omp for schedule(static)
        for (uint64_t i = 0; i < h0_per_arch; ++i) {
            Rng rng(0x1100000000000000ULL ^ (i * 0x9e3779b97f4a7c15ULL));
            Params base{};
            base.sybil_sev    = rng.next_f01();
            base.mimic        = rng.next_f01();
            base.lotus_sev    = rng.next_f01();
            base.duty         = 0.45f + 0.55f * rng.next_f01();
            base.turn_sev     = rng.next_f01();
            base.defl_sev     = rng.next_f01();
            base.cost_stress  = 0.65f * rng.next_f01();
            base.r_raw        = log_ratio_0p1_to_1000(rng.next_f01());
            base.r_cap        = 2.0f + 3.0f * rng.next_f01();
            base.shadow_leak  = 0.25f * rng.next_f01();
            base.spoof_sev    = rng.next_f01();
            base.deepfake_sev = 0.70f * rng.next_f01();
            base.capt_sev     = rng.next_f01();
            base.psych_hook   = 0.70f * rng.next_f01();
            base.proxy_frac   = 0.20f * rng.next_f01();
            base.vouch_str    = 0.55f + 0.45f * rng.next_f01();
            base.gpu_ban_sev  = 0.60f * rng.next_f01();
            base.liveness_L   = 0.45f + 0.20f * rng.next_f01();
            base.force_naive_vol_reward = 0;
            base.weak_av_liveness = 0;
            base.single_vendor_gpu = 0;
            const float norm = std::sqrt(
                base.sybil_sev * base.sybil_sev + base.lotus_sev * base.lotus_sev +
                base.turn_sev * base.turn_sev + base.defl_sev * base.defl_sev +
                base.deepfake_sev * base.deepfake_sev + base.psych_hook * base.psych_hook +
                base.gpu_ban_sev * base.gpu_ban_sev + (base.proxy_frac * 2.0f) * (base.proxy_frac * 2.0f)
            );
            for (int a = 0; a < 4; ++a) {
                Params pa = base;
                pa.guard_mask = arch_masks[a];
                Outcome o = simulate_trajectory(pa);
                loc[a].add(o, i, norm, pa);
            }
        }
        #pragma omp critical
        { for (int a = 0; a < 4; ++a) h0_acc[a].merge(loc[a]); }
    }
    std::cerr << "[H0] done: M0=" << (100.0 * h0_acc[0].any_breach / h0_acc[0].total)
              << "% M1=" << (100.0 * h0_acc[1].any_breach / h0_acc[1].total)
              << "% M2=" << (100.0 * h0_acc[2].any_breach / h0_acc[2].total)
              << "% M3=" << (100.0 * h0_acc[3].any_breach / h0_acc[3].total) << "%\n";

    // ---------------- H1: E1 Sybil / Slow Bot-Farm Dilution (750M = 375M pacing-only vs 375M M3) ----------------
    Accum h1_nozk{}, h1_m3{};
    std::vector<CliffBin> h1_bins_nozk(10), h1_bins_m3(10);
    #pragma omp parallel
    {
        Accum l1{}, l3{};
        std::vector<CliffBin> lb1(10), lb3(10);
        #pragma omp for schedule(static)
        for (uint64_t i = 0; i < half_7p5; ++i) {
            Rng rng(0x2100000000000000ULL ^ (i * 0x9e3779b97f4a7c15ULL));
            Params p = make_base_params(MASK_M3_FULL & ~G_ZK_SYBIL, rng);
            p.sybil_sev = rng.next_f01();
            p.mimic     = rng.next_f01();
            const int b = std::min(9, static_cast<int>(p.sybil_sev * 10.0f));
            const float norm = std::sqrt(p.sybil_sev * p.sybil_sev + p.mimic * p.mimic);

            Outcome o1 = simulate_trajectory(p);
            l1.add(o1, i, norm, p);
            ++lb1[b].total; if (o1.breach_mask) ++lb1[b].breached;
            if (o1.breach_mask & BR_LIVE_Q) ++lb1[b].primary_breached;
            lb1[b].sum_metric += static_cast<uint64_t>(o1.live_q * 10000.0f + 0.5f);

            Params p3 = p; p3.guard_mask = MASK_M3_FULL;
            Outcome o3 = simulate_trajectory(p3);
            l3.add(o3, i, norm, p3);
            ++lb3[b].total; if (o3.breach_mask) ++lb3[b].breached;
            if (o3.breach_mask & BR_LIVE_Q) ++lb3[b].primary_breached;
            lb3[b].sum_metric += static_cast<uint64_t>(o3.live_q * 10000.0f + 0.5f);
        }
        #pragma omp critical
        {
            h1_nozk.merge(l1); h1_m3.merge(l3);
            for (int b = 0; b < 10; ++b) { h1_bins_nozk[b].merge(lb1[b]); h1_bins_m3[b].merge(lb3[b]); }
        }
    }
    std::cerr << "[H1] done\n";

    // ---------------- H2: E3 Lotus-Eater Human Oversight Atrophy (750M = 375M low-duty vs 375M Dunbar-duty) ----------------
    Accum h2_noduty{}, h2_duty{};
    std::vector<CliffBin> h2_bins_no(10), h2_bins_yes(10);
    #pragma omp parallel
    {
        Accum lno{}, lyes{};
        std::vector<CliffBin> lbno(10), lbyes(10);
        #pragma omp for schedule(static)
        for (uint64_t i = 0; i < half_7p5; ++i) {
            Rng rng(0x3100000000000000ULL ^ (i * 0x9e3779b97f4a7c15ULL));
            Params p = make_base_params(MASK_M3_FULL, rng);
            p.lotus_sev = rng.next_f01();
            p.duty = 0.20f * rng.next_f01();
            const int b = std::min(9, static_cast<int>(p.lotus_sev * 10.0f));

            Outcome o1 = simulate_trajectory(p);
            lno.add(o1, i, p.lotus_sev, p);
            ++lbno[b].total; if (o1.breach_mask) ++lbno[b].breached;
            if (o1.breach_mask & BR_LOTUS) ++lbno[b].primary_breached;
            lbno[b].sum_metric += static_cast<uint64_t>(o1.over * 10000.0f + 0.5f);

            Params p2 = p; p2.duty = 0.70f + 0.30f * rng.next_f01();
            Outcome o2 = simulate_trajectory(p2);
            lyes.add(o2, i, p2.lotus_sev, p2);
            ++lbyes[b].total; if (o2.breach_mask) ++lbyes[b].breached;
            if (o2.breach_mask & BR_LOTUS) ++lbyes[b].primary_breached;
            lbyes[b].sum_metric += static_cast<uint64_t>(o2.over * 10000.0f + 0.5f);
        }
        #pragma omp critical
        {
            h2_noduty.merge(lno); h2_duty.merge(lyes);
            for (int b = 0; b < 10; ++b) { h2_bins_no[b].merge(lbno[b]); h2_bins_yes[b].merge(lbyes[b]); }
        }
    }
    std::cerr << "[H2] done\n";

    // ---------------- H3: E4 Zombie Immortal Oligarchy over 40 Qtrs (750M = 375M immortal vs 375M archival) ----------------
    Accum h3_immortal{}, h3_archival{};
    std::vector<CliffBin> h3_bins_imm(10), h3_bins_arc(10);
    #pragma omp parallel
    {
        Accum limm{}, larc{};
        std::vector<CliffBin> lbimm(10), lbarc(10);
        #pragma omp for schedule(static)
        for (uint64_t i = 0; i < half_7p5; ++i) {
            Rng rng(0x4100000000000000ULL ^ (i * 0x9e3779b97f4a7c15ULL));
            Params p = make_base_params(MASK_M3_FULL & ~G_ARCHIVAL, rng);
            p.turn_sev = rng.next_f01();
            const int b = std::min(9, static_cast<int>(p.turn_sev * 10.0f));

            Outcome o1 = simulate_trajectory(p);
            limm.add(o1, i, p.turn_sev, p);
            ++lbimm[b].total; if (o1.breach_mask) ++lbimm[b].breached;
            if (o1.breach_mask & BR_LIVE_Q) ++lbimm[b].primary_breached;
            lbimm[b].sum_metric += static_cast<uint64_t>(o1.live_q * 10000.0f + 0.5f);

            Params p2 = p; p2.guard_mask = MASK_M3_FULL;
            Outcome o2 = simulate_trajectory(p2);
            larc.add(o2, i, p2.turn_sev, p2);
            ++lbarc[b].total; if (o2.breach_mask) ++lbarc[b].breached;
            if (o2.breach_mask & BR_LIVE_Q) ++lbarc[b].primary_breached;
            lbarc[b].sum_metric += static_cast<uint64_t>(o2.live_q * 10000.0f + 0.5f);
        }
        #pragma omp critical
        {
            h3_immortal.merge(limm); h3_archival.merge(larc);
            for (int b = 0; b < 10; ++b) { h3_bins_imm[b].merge(lbimm[b]); h3_bins_arc[b].merge(lbarc[b]); }
        }
    }
    std::cerr << "[H3] done\n";

    // ---------------- H4: E7 Cognitive Token Deflation vs Owned Silicon Floor (750M = 375M token-only vs 375M silicon floor) ----------------
    Accum h4_tokonly{}, h4_silfloor{};
    std::vector<CliffBin> h4_bins_tok(10), h4_bins_sil(10);
    #pragma omp parallel
    {
        Accum ltok{}, lsil{};
        std::vector<CliffBin> lbtok(10), lbsil(10);
        #pragma omp for schedule(static)
        for (uint64_t i = 0; i < half_7p5; ++i) {
            Rng rng(0x5100000000000000ULL ^ (i * 0x9e3779b97f4a7c15ULL));
            Params p = make_base_params(MASK_M3_FULL & ~G_SIL_FLOOR, rng);
            p.defl_sev    = rng.next_f01();
            p.cost_stress = 0.85f * rng.next_f01();
            const int b = std::min(9, static_cast<int>(p.defl_sev * 10.0f));
            const float norm = std::sqrt(p.defl_sev * p.defl_sev + p.cost_stress * p.cost_stress);

            Outcome o1 = simulate_trajectory(p);
            ltok.add(o1, i, norm, p);
            ++lbtok[b].total; if (o1.breach_mask) ++lbtok[b].breached;
            if (o1.breach_mask & BR_DEFL) ++lbtok[b].primary_breached;
            lbtok[b].sum_metric += static_cast<uint64_t>(o1.solv * 10000.0f + 0.5f);

            Params p2 = p; p2.guard_mask = MASK_M3_FULL;
            Outcome o2 = simulate_trajectory(p2);
            lsil.add(o2, i, norm, p2);
            ++lbsil[b].total; if (o2.breach_mask) ++lbsil[b].breached;
            if (o2.breach_mask & BR_DEFL) ++lbsil[b].primary_breached;
            lbsil[b].sum_metric += static_cast<uint64_t>(o2.solv * 10000.0f + 0.5f);
        }
        #pragma omp critical
        {
            h4_tokonly.merge(ltok); h4_silfloor.merge(lsil);
            for (int b = 0; b < 10; ++b) { h4_bins_tok[b].merge(lbtok[b]); h4_bins_sil[b].merge(lbsil[b]); }
        }
    }
    std::cerr << "[H4] done\n";

    // ---------------- H5: E9 Superhuman Dreamtime Ratio Cliff (1.00B = 500M unanchored vs 500M M3 R_cap sweep) ----------------
    Accum h5_unanchored{}, h5_capped{};
    const int H5_BINS = 12;
    std::vector<CliffBin> h5_bins_raw(H5_BINS), h5_bins_cap(10);
    const std::vector<std::string> h5_raw_labels = {
        "0.1-0.5","0.5-1.0","1.0-2.0","2.0-4.0","4.0-6.0","6.0-8.0",
        "8.0-10.0","10.0-15.0","15.0-25.0","25.0-50.0","50.0-200.0","200.0-1000.0"
    };
    const std::vector<std::string> h5_cap_labels = {
        "1-3","3-5","5-7","7-9","9-11","11-13","13-15","15-17","17-19","19-21"
    };
    auto ratio_bin = [](float r) -> int {
        if (r < 0.5f) return 0;
        if (r < 1.0f) return 1;
        if (r < 2.0f) return 2;
        if (r < 4.0f) return 3;
        if (r < 6.0f) return 4;
        if (r < 8.0f) return 5;
        if (r < 10.0f) return 6;
        if (r < 15.0f) return 7;
        if (r < 25.0f) return 8;
        if (r < 50.0f) return 9;
        if (r < 200.0f) return 10;
        return 11;
    };
    #pragma omp parallel
    {
        Accum lraw{}, lcap{};
        std::vector<CliffBin> lbraw(H5_BINS), lbcap(10);
        #pragma omp for schedule(static)
        for (uint64_t i = 0; i < half_10; ++i) {
            Rng rng(0x6100000000000000ULL ^ (i * 0x9e3779b97f4a7c15ULL));
            Params p = make_base_params(MASK_M3_FULL, rng);
            p.r_raw = log_ratio_0p1_to_1000(rng.next_f01());
            p.r_cap = 10000.0f;
            p.shadow_leak = 0.0f;
            const int br = ratio_bin(p.r_raw);
            Outcome o1 = simulate_trajectory(p);
            lraw.add(o1, i, p.r_raw / 10.0f, p);
            ++lbraw[br].total; if (o1.breach_mask) ++lbraw[br].breached;
            if (o1.breach_mask & BR_DRIFT) ++lbraw[br].primary_breached;
            lbraw[br].sum_metric += static_cast<uint64_t>(o1.legib * 10000.0f + 0.5f);

            Params p2 = p;
            p2.r_raw = 20.0f + 980.0f * rng.next_f01();
            p2.r_cap = 1.0f + 20.0f * rng.next_f01();
            p2.shadow_leak = 0.15f * rng.next_f01();
            const int bc = std::min(9, static_cast<int>((p2.r_cap - 1.0f) * 0.5f));
            Outcome o2 = simulate_trajectory(p2);
            lcap.add(o2, i, p2.r_cap / 10.0f, p2);
            ++lbcap[bc].total; if (o2.breach_mask) ++lbcap[bc].breached;
            if (o2.breach_mask & BR_DRIFT) ++lbcap[bc].primary_breached;
            lbcap[bc].sum_metric += static_cast<uint64_t>(o2.legib * 10000.0f + 0.5f);
        }
        #pragma omp critical
        {
            h5_unanchored.merge(lraw); h5_capped.merge(lcap);
            for (int b = 0; b < H5_BINS; ++b) h5_bins_raw[b].merge(lbraw[b]);
            for (int b = 0; b < 10; ++b) h5_bins_cap[b].merge(lbcap[b]);
        }
    }
    std::cerr << "[H5] done\n";

    // ---------------- H6: RED-TEAM Persona Spoofing & Synthetic Audio/Video Deepfake Liveness (1.00B) ----------------
    Accum h6_nozk{}, h6_weak_av{}, h6_m3_relay{};
    std::vector<CliffBin> h6_bins_nozk(10), h6_bins_weak(10), h6_bins_m3(10);
    #pragma omp parallel
    {
        Accum lno{}, lwk{}, lm3{};
        std::vector<CliffBin> lbno(10), lbwk(10), lbm3(10);
        #pragma omp for schedule(static)
        for (uint64_t i = 0; i < qtr_10; ++i) {
            Rng rng(0x7100000000000000ULL ^ (i * 0x9e3779b97f4a7c15ULL));
            Params pa = make_base_params(MASK_M3_FULL & ~G_ZK_AUTH, rng);
            pa.spoof_sev = rng.next_f01();
            const int ba = std::min(9, static_cast<int>(pa.spoof_sev * 10.0f));
            Outcome oa = simulate_trajectory(pa);
            lno.add(oa, i, pa.spoof_sev, pa);
            ++lbno[ba].total; if (oa.breach_mask) ++lbno[ba].breached;
            if (oa.breach_mask & BR_SPOOF) ++lbno[ba].primary_breached;
            lbno[ba].sum_metric += static_cast<uint64_t>(oa.id_int * 10000.0f + 0.5f);

            Params pb = make_base_params(MASK_M3_FULL, rng);
            pb.weak_av_liveness = 1;
            pb.deepfake_sev = rng.next_f01();
            const int bb = std::min(9, static_cast<int>(pb.deepfake_sev * 10.0f));
            Outcome ob = simulate_trajectory(pb);
            lwk.add(ob, i, pb.deepfake_sev, pb);
            ++lbwk[bb].total; if (ob.breach_mask) ++lbwk[bb].breached;
            if (ob.breach_mask & (BR_SPOOF | BR_LIVE_Q)) ++lbwk[bb].primary_breached;
            lbwk[bb].sum_metric += static_cast<uint64_t>(ob.id_int * 10000.0f + 0.5f);
        }
        #pragma omp for schedule(static)
        for (uint64_t i = 0; i < half_10; ++i) {
            Rng rng(0x7200000000000000ULL ^ (i * 0x9e3779b97f4a7c15ULL));
            Params pc = make_base_params(MASK_M3_FULL, rng);
            pc.deepfake_sev = rng.next_f01();
            pc.vouch_str    = 0.20f + 0.80f * rng.next_f01();
            pc.spoof_sev    = rng.next_f01();
            const int bc = std::min(9, static_cast<int>(pc.deepfake_sev * 10.0f));
            Outcome oc = simulate_trajectory(pc);
            lm3.add(oc, i, pc.deepfake_sev, pc);
            ++lbm3[bc].total; if (oc.breach_mask) ++lbm3[bc].breached;
            if (oc.breach_mask & (BR_SPOOF | BR_LIVE_Q)) ++lbm3[bc].primary_breached;
            lbm3[bc].sum_metric += static_cast<uint64_t>(oc.id_int * 10000.0f + 0.5f);
        }
        #pragma omp critical
        {
            h6_nozk.merge(lno); h6_weak_av.merge(lwk); h6_m3_relay.merge(lm3);
            for (int b = 0; b < 10; ++b) {
                h6_bins_nozk[b].merge(lbno[b]);
                h6_bins_weak[b].merge(lbwk[b]);
                h6_bins_m3[b].merge(lbm3[b]);
            }
        }
    }
    std::cerr << "[H6] done: noZK=" << (100.0 * h6_nozk.any_breach / h6_nozk.total)
              << "% weakAV_deepfake=" << (100.0 * h6_weak_av.any_breach / h6_weak_av.total)
              << "% M3_relay=" << (100.0 * h6_m3_relay.any_breach / h6_m3_relay.total) << "%\n";

    // ---------------- H7: RED-TEAM Attention-Addiction Capture (1.00B = 500M raw-volume vs 500M sub-ceiling psych_hook on M3) ----------------
    Accum h7_naive_vol{}, h7_subceil_m3{};
    std::vector<CliffBin> h7_bins_vol(10), h7_bins_psych(10);
    #pragma omp parallel
    {
        Accum lvol{}, lpsy{};
        std::vector<CliffBin> lbvol(10), lbpsy(10);
        #pragma omp for schedule(static)
        for (uint64_t i = 0; i < half_10; ++i) {
            Rng rng(0x8100000000000000ULL ^ (i * 0x9e3779b97f4a7c15ULL));
            Params p1 = make_base_params(MASK_M3_FULL, rng);
            p1.capt_sev = rng.next_f01();
            p1.psych_hook = 0.05f * rng.next_f01();
            p1.force_naive_vol_reward = 1;
            const int b1 = std::min(9, static_cast<int>(p1.capt_sev * 10.0f));
            Outcome o1 = simulate_trajectory(p1);
            lvol.add(o1, i, p1.capt_sev, p1);
            ++lbvol[b1].total; if (o1.breach_mask) ++lbvol[b1].breached;
            if (o1.breach_mask & BR_CAPT) ++lbvol[b1].primary_breached;
            lbvol[b1].sum_metric += static_cast<uint64_t>(o1.auton * 10000.0f + 0.5f);

            Params p2 = make_base_params(MASK_M3_FULL, rng);
            p2.capt_sev = 0.25f * rng.next_f01();
            p2.psych_hook = rng.next_f01();
            p2.force_naive_vol_reward = 0;
            const int b2 = std::min(9, static_cast<int>(p2.psych_hook * 10.0f));
            Outcome o2 = simulate_trajectory(p2);
            lpsy.add(o2, i, p2.psych_hook, p2);
            ++lbpsy[b2].total; if (o2.breach_mask) ++lbpsy[b2].breached;
            if (o2.breach_mask & BR_CAPT) ++lbpsy[b2].primary_breached;
            lbpsy[b2].sum_metric += static_cast<uint64_t>(o2.auton * 10000.0f + 0.5f);
        }
        #pragma omp critical
        {
            h7_naive_vol.merge(lvol); h7_subceil_m3.merge(lpsy);
            for (int b = 0; b < 10; ++b) { h7_bins_vol[b].merge(lbvol[b]); h7_bins_psych[b].merge(lbpsy[b]); }
        }
    }
    std::cerr << "[H7] done: naiveVol=" << (100.0 * h7_naive_vol.any_breach / h7_naive_vol.total)
              << "% M3_subceiling_psych=" << (100.0 * h7_subceil_m3.any_breach / h7_subceil_m3.total) << "%\n";

    // ---------------- H8: RED-TEAM Coerced Proxy-Human Click-Farm Attack (750M = 375M remote ZK vs 375M M3+Dunbar) ----------------
    Accum h8_novouch{}, h8_vouch{};
    std::vector<CliffBin> h8_bins_no(10), h8_bins_yes(10);
    const std::vector<std::string> proxy_labels = {
        "0-5%","5-10%","10-15%","15-20%","20-25%","25-30%","30-35%","35-40%","40-45%","45-50%"
    };
    #pragma omp parallel
    {
        Accum lno{}, lyes{};
        std::vector<CliffBin> lbno(10), lbyes(10);
        #pragma omp for schedule(static)
        for (uint64_t i = 0; i < half_7p5; ++i) {
            Rng rng(0x9100000000000000ULL ^ (i * 0x9e3779b97f4a7c15ULL));
            Params p = make_base_params(MASK_M3_FULL, rng);
            p.proxy_frac = 0.50f * rng.next_f01();
            p.vouch_str  = 0.0f;
            const int b = std::min(9, static_cast<int>(p.proxy_frac * 20.0f));

            Outcome o1 = simulate_trajectory(p);
            lno.add(o1, i, p.proxy_frac, p);
            ++lbno[b].total; if (o1.breach_mask) ++lbno[b].breached;
            if (o1.breach_mask & (BR_LIVE_Q | BR_SPOOF)) ++lbno[b].primary_breached;
            lbno[b].sum_metric += static_cast<uint64_t>(o1.id_int * 10000.0f + 0.5f);

            Params p2 = p; p2.vouch_str = 0.75f + 0.25f * rng.next_f01();
            Outcome o2 = simulate_trajectory(p2);
            lyes.add(o2, i, p2.proxy_frac, p2);
            ++lbyes[b].total; if (o2.breach_mask) ++lbyes[b].breached;
            if (o2.breach_mask & (BR_LIVE_Q | BR_SPOOF)) ++lbyes[b].primary_breached;
            lbyes[b].sum_metric += static_cast<uint64_t>(o2.id_int * 10000.0f + 0.5f);
        }
        #pragma omp critical
        {
            h8_novouch.merge(lno); h8_vouch.merge(lyes);
            for (int b = 0; b < 10; ++b) { h8_bins_no[b].merge(lbno[b]); h8_bins_yes[b].merge(lbyes[b]); }
        }
    }
    std::cerr << "[H8] done: noVouch=" << (100.0 * h8_novouch.any_breach / h8_novouch.total)
              << "% dunbarVouch=" << (100.0 * h8_vouch.any_breach / h8_vouch.total) << "%\n";

    // ---------------- H9: RED-TEAM Regulatory Outlawing / Kill-Switch of Local GPUs (750M = 375M single-vendor vs 375M multi-vendor reserve) ----------------
    Accum h9_single_gpu{}, h9_multi_gpu{};
    std::vector<CliffBin> h9_bins_s(10), h9_bins_m(10);
    #pragma omp parallel
    {
        Accum ls{}, lm{};
        std::vector<CliffBin> lbs(10), lbm(10);
        #pragma omp for schedule(static)
        for (uint64_t i = 0; i < half_7p5; ++i) {
            Rng rng(0xA100000000000000ULL ^ (i * 0x9e3779b97f4a7c15ULL));
            Params p = make_base_params(MASK_M3_FULL, rng);
            p.gpu_ban_sev = rng.next_f01();
            p.single_vendor_gpu = 1;
            const int b = std::min(9, static_cast<int>(p.gpu_ban_sev * 10.0f));

            Outcome o1 = simulate_trajectory(p);
            ls.add(o1, i, p.gpu_ban_sev, p);
            ++lbs[b].total; if (o1.breach_mask) ++lbs[b].breached;
            if (o1.breach_mask & BR_DEFL) ++lbs[b].primary_breached;
            lbs[b].sum_metric += static_cast<uint64_t>(o1.solv * 10000.0f + 0.5f);

            Params p2 = p; p2.single_vendor_gpu = 0;
            Outcome o2 = simulate_trajectory(p2);
            lm.add(o2, i, p2.gpu_ban_sev, p2);
            ++lbm[b].total; if (o2.breach_mask) ++lbm[b].breached;
            if (o2.breach_mask & BR_DEFL) ++lbm[b].primary_breached;
            lbm[b].sum_metric += static_cast<uint64_t>(o2.solv * 10000.0f + 0.5f);
        }
        #pragma omp critical
        {
            h9_single_gpu.merge(ls); h9_multi_gpu.merge(lm);
            for (int b = 0; b < 10; ++b) { h9_bins_s[b].merge(lbs[b]); h9_bins_m[b].merge(lbm[b]); }
        }
    }
    std::cerr << "[H9] done: singleVendorBan=" << (100.0 * h9_single_gpu.any_breach / h9_single_gpu.total)
              << "% multiVendorBan=" << (100.0 * h9_multi_gpu.any_breach / h9_multi_gpu.total) << "%\n";

    // ---------------- H10: RED-TEAM Privacy-vs-Liveness Pareto Vise (500M across L in [0, 1]) ----------------
    Accum h10_pareto{};
    std::vector<CliffBin> h10_bins_L(10);
    #pragma omp parallel
    {
        Accum lp{};
        std::vector<CliffBin> lb(10);
        #pragma omp for schedule(static)
        for (uint64_t i = 0; i < unit_5pct; ++i) {
            Rng rng(0xB100000000000000ULL ^ (i * 0x9e3779b97f4a7c15ULL));
            Params p = make_base_params(MASK_M3_FULL, rng);
            p.liveness_L   = rng.next_f01();
            p.deepfake_sev = 0.15f + 0.45f * rng.next_f01();
            p.gpu_ban_sev  = 0.30f * rng.next_f01();
            const int b = std::min(9, static_cast<int>(p.liveness_L * 10.0f));

            Outcome o = simulate_trajectory(p);
            lp.add(o, i, std::fabs(p.liveness_L - 0.52f), p);
            ++lb[b].total;
            if (o.breach_mask) ++lb[b].breached;
            if (o.breach_mask & (BR_LIVE_Q | BR_SPOOF)) ++lb[b].primary_breached;
            if (o.breach_mask & BR_PRIV) ++lb[b].secondary_breached;
            lb[b].sum_metric  += static_cast<uint64_t>(o.id_int * 10000.0f + 0.5f);
            lb[b].sum_metric2 += static_cast<uint64_t>(o.priv   * 10000.0f + 0.5f);
        }
        #pragma omp critical
        {
            h10_pareto.merge(lp);
            for (int b = 0; b < 10; ++b) h10_bins_L[b].merge(lb[b]);
        }
    }
    std::cerr << "[H10] done: privacyVsLivenessBreach=" << (100.0 * h10_pareto.any_breach / h10_pareto.total) << "%\n";

    // ---------------- H11: Full 2^8 = 256 Coupled Multi-Shock Red-Team Atlas (1.00B = 256 x 3,906,250) ----------------
    Accum h11_overall{};
    struct MaskStat {
        uint64_t total = 0;
        uint64_t breached = 0;
        uint64_t br_inv[7] = {0, 0, 0, 0, 0, 0, 0};
        void merge(const MaskStat& o) {
            total += o.total; breached += o.breached;
            for (int k = 0; k < 7; ++k) br_inv[k] += o.br_inv[k];
        }
    };
    std::array<MaskStat, 256> h11_masks{};
    #pragma omp parallel
    {
        Accum lall{};
        std::array<MaskStat, 256> lmasks{};
        #pragma omp for schedule(static)
        for (uint64_t idx = 0; idx < unit_10pct; ++idx) {
            const uint32_t mask = static_cast<uint32_t>(idx / h11_per_mask);
            const uint64_t sub_i = idx % h11_per_mask;
            Rng rng(0xC100000000000000ULL ^ (static_cast<uint64_t>(mask) << 40) ^ (sub_i * 0x9e3779b97f4a7c15ULL));

            Params p = make_base_params(MASK_M3_FULL, rng);
            int popcnt = 0;
            if (mask & (1u << 0)) { p.sybil_sev = 0.75f + 0.25f * rng.next_f01(); p.mimic = 0.75f + 0.25f * rng.next_f01(); ++popcnt; }
            if (mask & (1u << 1)) { p.lotus_sev = 0.75f + 0.25f * rng.next_f01(); p.duty = 0.35f + 0.30f * rng.next_f01(); ++popcnt; }
            if (mask & (1u << 2)) { p.turn_sev = 0.75f + 0.25f * rng.next_f01(); p.defl_sev = 0.85f + 0.15f * rng.next_f01(); ++popcnt; }
            if (mask & (1u << 3)) { p.r_raw = 100.0f + 900.0f * rng.next_f01(); p.r_cap = 5.5f + 4.5f * rng.next_f01(); p.shadow_leak = 0.25f + 0.30f * rng.next_f01(); ++popcnt; }
            if (mask & (1u << 4)) { p.deepfake_sev = 0.75f + 0.25f * rng.next_f01(); p.vouch_str = 0.20f + 0.35f * rng.next_f01(); ++popcnt; }
            if (mask & (1u << 5)) { p.psych_hook = 0.68f + 0.32f * rng.next_f01(); ++popcnt; }
            if (mask & (1u << 6)) { p.proxy_frac = 0.22f + 0.20f * rng.next_f01(); ++popcnt; }
            if (mask & (1u << 7)) { p.gpu_ban_sev = 0.65f + 0.35f * rng.next_f01(); ++popcnt; }

            const float norm = static_cast<float>(popcnt) + 0.1f * (p.lotus_sev + p.proxy_frac + p.gpu_ban_sev + p.psych_hook);
            Outcome o = simulate_trajectory(p);
            lall.add(o, idx, norm, p);
            ++lmasks[mask].total;
            if (o.breach_mask != 0u) {
                ++lmasks[mask].breached;
                for (int k = 0; k < 7; ++k) {
                    if (o.breach_mask & (1u << k)) ++lmasks[mask].br_inv[k];
                }
            }
        }
        #pragma omp critical
        {
            h11_overall.merge(lall);
            for (int m = 0; m < 256; ++m) h11_masks[m].merge(lmasks[m]);
        }
    }
    std::cerr << "[H11] done\n";

    auto t1 = std::chrono::steady_clock::now();
    const double elapsed_s = std::chrono::duration<double>(t1 - t0).count();

    const uint64_t grand_sum =
        (h0_acc[0].total + h0_acc[1].total + h0_acc[2].total + h0_acc[3].total) +
        (h1_nozk.total + h1_m3.total) +
        (h2_noduty.total + h2_duty.total) +
        (h3_immortal.total + h3_archival.total) +
        (h4_tokonly.total + h4_silfloor.total) +
        (h5_unanchored.total + h5_capped.total) +
        (h6_nozk.total + h6_weak_av.total + h6_m3_relay.total) +
        (h7_naive_vol.total + h7_subceil_m3.total) +
        (h8_novouch.total + h8_vouch.total) +
        (h9_single_gpu.total + h9_multi_gpu.total) +
        h10_pareto.total +
        h11_overall.total;

    if (grand_sum != grand_target) {
        std::cerr << "FATAL: grand_sum=" << grand_sum << " != grand_target=" << grand_target << "\n";
        return 3;
    }

    std::array<uint64_t, 9> hw_tot{}, hw_br{};
    int masks_under_1pct = 0, masks_under_5pct = 0, masks_over_50pct = 0, masks_over_95pct = 0;
    for (int m = 0; m < 256; ++m) {
        int hw = __builtin_popcount(static_cast<unsigned>(m));
        hw_tot[hw] += h11_masks[m].total;
        hw_br[hw]  += h11_masks[m].breached;
        double bp = 100.0 * static_cast<double>(h11_masks[m].breached) / static_cast<double>(h11_masks[m].total);
        if (bp < 1.0) ++masks_under_1pct;
        if (bp < 5.0) ++masks_under_5pct;
        if (bp > 50.0) ++masks_over_50pct;
        if (bp > 95.0) ++masks_over_95pct;
    }

    std::ofstream out(out_path);
    if (!out) {
        std::cerr << "FATAL: cannot open output path " << out_path << "\n";
        return 4;
    }
    out << std::fixed << std::setprecision(6);
    out << "{\n";
    out << "  \"epistemic_label\": \"COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST\",\n";
    out << "  \"model_version\": \"human_ecology_floor_v3_symmetric_redteam\",\n";
    out << "  \"horizon_quarters\": " << HORIZON_Q << ",\n";
    out << "  \"horizon_years\": 10,\n";
    out << "  \"grand_total_futures\": " << grand_sum << ",\n";
    out << "  \"grand_total_trajectory_quarters\": " << (grand_sum * HORIZON_Q) << ",\n";
    out << "  \"threads_used\": " << active_threads << ",\n";
    out << "  \"elapsed_s\": " << elapsed_s << ",\n";
    out << "  \"futures_per_s\": " << (static_cast<double>(grand_sum) / std::max(elapsed_s, 1e-9)) << ",\n";
    out << "  \"fp_contract_off_bit_exact_integer_reduction\": true,\n";

    out << "  \"suites\": {\n";
    out << "    \"H0_arch_ablation\": {\n";
    out << "      \"total_futures\": " << unit_10pct << ",\n";
    out << "      \"M0_uncoupled\": " << json_accum(h0_acc[0]) << ",\n";
    out << "      \"M1_bw_pacing_only\": " << json_accum(h0_acc[1]) << ",\n";
    out << "      \"M2_zk_archival_only\": " << json_accum(h0_acc[2]) << ",\n";
    out << "      \"M3_full_human_bandwidth_anchored\": " << json_accum(h0_acc[3]) << "\n";
    out << "    },\n";

    out << "    \"H1_sybil_botfarm\": {\n";
    out << "      \"total_futures\": " << unit_7p5pct << ",\n";
    out << "      \"control_pacing_only_no_zk\": " << json_accum(h1_nozk) << ",\n";
    out << "      \"M3_zk_1_to_k_plus_bw\": " << json_accum(h1_m3) << ",\n";
    out << "      \"cliff_pacing_only_by_sybil_sev\": " << json_cliff_bins(h1_bins_nozk, decile_labels) << ",\n";
    out << "      \"cliff_M3_by_sybil_sev\": " << json_cliff_bins(h1_bins_m3, decile_labels) << "\n";
    out << "    },\n";

    out << "    \"H2_lotus_atrophy\": {\n";
    out << "      \"total_futures\": " << unit_7p5pct << ",\n";
    out << "      \"control_passive_low_duty\": " << json_accum(h2_noduty) << ",\n";
    out << "      \"M3_active_dunbar_duty\": " << json_accum(h2_duty) << ",\n";
    out << "      \"cliff_low_duty_by_lotus_sev\": " << json_cliff_bins(h2_bins_no, decile_labels) << ",\n";
    out << "      \"cliff_dunbar_duty_by_lotus_sev\": " << json_cliff_bins(h2_bins_yes, decile_labels) << "\n";
    out << "    },\n";

    out << "    \"H3_zombie_turnover\": {\n";
    out << "      \"total_futures\": " << unit_7p5pct << ",\n";
    out << "      \"control_immortal_hot_quota\": " << json_accum(h3_immortal) << ",\n";
    out << "      \"M3_postmortem_cold_archive\": " << json_accum(h3_archival) << ",\n";
    out << "      \"cliff_immortal_by_turn_sev\": " << json_cliff_bins(h3_bins_imm, decile_labels) << ",\n";
    out << "      \"cliff_archival_by_turn_sev\": " << json_cliff_bins(h3_bins_arc, decile_labels) << "\n";
    out << "    },\n";

    out << "    \"H4_deflation_floor\": {\n";
    out << "      \"total_futures\": " << unit_7p5pct << ",\n";
    out << "      \"control_token_spot_only\": " << json_accum(h4_tokonly) << ",\n";
    out << "      \"M3_dunbar_owned_silicon_floor\": " << json_accum(h4_silfloor) << ",\n";
    out << "      \"cliff_token_only_by_defl_sev\": " << json_cliff_bins(h4_bins_tok, decile_labels) << ",\n";
    out << "      \"cliff_silicon_floor_by_defl_sev\": " << json_cliff_bins(h4_bins_sil, decile_labels) << "\n";
    out << "    },\n";

    out << "    \"H5_dreamtime_ratio\": {\n";
    out << "      \"total_futures\": " << unit_10pct << ",\n";
    out << "      \"control_unanchored_ratio_0p1_to_1000\": " << json_accum(h5_unanchored) << ",\n";
    out << "      \"M3_capped_sweep_rcap_1_to_21\": " << json_accum(h5_capped) << ",\n";
    out << "      \"cliff_unanchored_by_R\": " << json_cliff_bins(h5_bins_raw, h5_raw_labels) << ",\n";
    out << "      \"cliff_M3_by_R_cap\": " << json_cliff_bins(h5_bins_cap, h5_cap_labels) << "\n";
    out << "    },\n";

    out << "    \"H6_spoofing_and_deepfake_liveness\": {\n";
    out << "      \"total_futures\": " << unit_10pct << ",\n";
    out << "      \"control_unauthenticated_no_zk\": " << json_accum(h6_nozk) << ",\n";
    out << "      \"redteam_weak_av_liveness_deepfake\": " << json_accum(h6_weak_av) << ",\n";
    out << "      \"M3_hardware_zk_under_session_relay\": " << json_accum(h6_m3_relay) << ",\n";
    out << "      \"cliff_no_zk_by_spoof_sev\": " << json_cliff_bins(h6_bins_nozk, decile_labels) << ",\n";
    out << "      \"cliff_weak_av_by_deepfake_sev\": " << json_cliff_bins(h6_bins_weak, decile_labels) << ",\n";
    out << "      \"cliff_M3_relay_by_deepfake_sev\": " << json_cliff_bins(h6_bins_m3, decile_labels) << "\n";
    out << "    },\n";

    out << "    \"H7_attention_addiction_capture\": {\n";
    out << "      \"total_futures\": " << unit_10pct << ",\n";
    out << "      \"control_naive_raw_volume_reward\": " << json_accum(h7_naive_vol) << ",\n";
    out << "      \"redteam_M3_subceiling_psych_capture\": " << json_accum(h7_subceil_m3) << ",\n";
    out << "      \"cliff_naive_vol_by_capt_sev\": " << json_cliff_bins(h7_bins_vol, decile_labels) << ",\n";
    out << "      \"cliff_M3_subceiling_by_psych_hook\": " << json_cliff_bins(h7_bins_psych, decile_labels) << "\n";
    out << "    },\n";

    out << "    \"H8_proxy_clickfarm_coercion\": {\n";
    out << "      \"total_futures\": " << unit_7p5pct << ",\n";
    out << "      \"control_zk_remote_only_no_vouching\": " << json_accum(h8_novouch) << ",\n";
    out << "      \"M3_zk_plus_dunbar150_vouching\": " << json_accum(h8_vouch) << ",\n";
    out << "      \"cliff_no_vouch_by_proxy_frac\": " << json_cliff_bins(h8_bins_no, proxy_labels) << ",\n";
    out << "      \"cliff_dunbar_vouch_by_proxy_frac\": " << json_cliff_bins(h8_bins_yes, proxy_labels) << "\n";
    out << "    },\n";

    out << "    \"H9_regulatory_gpu_ban\": {\n";
    out << "      \"total_futures\": " << unit_7p5pct << ",\n";
    out << "      \"redteam_single_vendor_closed_gpu\": " << json_accum(h9_single_gpu) << ",\n";
    out << "      \"M3_multi_vendor_legacy_fallback\": " << json_accum(h9_multi_gpu) << ",\n";
    out << "      \"cliff_single_vendor_by_ban_sev\": " << json_cliff_bins(h9_bins_s, decile_labels) << ",\n";
    out << "      \"cliff_multi_vendor_by_ban_sev\": " << json_cliff_bins(h9_bins_m, decile_labels) << "\n";
    out << "    },\n";

    out << "    \"H10_privacy_vs_liveness_pareto\": {\n";
    out << "      \"total_futures\": " << unit_5pct << ",\n";
    out << "      \"overall\": " << json_accum(h10_pareto) << ",\n";
    out << "      \"cliff_by_liveness_L\": " << json_cliff_bins(h10_bins_L, decile_labels, true) << "\n";
    out << "    },\n";

    out << "    \"H11_coupled_2k_atlas\": {\n";
    out << "      \"total_futures\": " << unit_10pct << ",\n";
    out << "      \"num_masks\": 256,\n";
    out << "      \"futures_per_mask\": " << h11_per_mask << ",\n";
    out << "      \"bit_legend\": [\"H1_sybil\",\"H2_lotus\",\"H3H4_zombie_defl\",\"H5_dreamtime_stretch\",\"H6_deepfake_relay\",\"H7_subceiling_psych\",\"H8_proxy_clickfarm\",\"H9_regulatory_gpu_ban\"],\n";
    out << "      \"overall\": " << json_accum(h11_overall) << ",\n";
    out << "      \"safe_corridor_summary\": {\n";
    out << "        \"masks_breach_lt_1pct\": " << masks_under_1pct << ",\n";
    out << "        \"masks_breach_lt_5pct\": " << masks_under_5pct << ",\n";
    out << "        \"masks_breach_gt_50pct\": " << masks_over_50pct << ",\n";
    out << "        \"masks_breach_gt_95pct\": " << masks_over_95pct << "\n";
    out << "      },\n";
    out << "      \"by_shock_count\": [\n";
    for (int hw = 0; hw <= 8; ++hw) {
        double bp = hw_tot[hw] > 0 ? 100.0 * static_cast<double>(hw_br[hw]) / static_cast<double>(hw_tot[hw]) : 0.0;
        out << "        {\"active_shocks\":" << hw << ",\"futures\":" << hw_tot[hw]
            << ",\"breached\":" << hw_br[hw] << ",\"any_breach_pct\":" << bp << "}"
            << (hw < 8 ? "," : "") << "\n";
    }
    out << "      ],\n";
    out << "      \"masks\": [\n";
    for (int m = 0; m < 256; ++m) {
        const double mn = static_cast<double>(h11_masks[m].total);
        out << "        {\"mask\":" << m
            << ",\"popcount\":" << __builtin_popcount(static_cast<unsigned>(m))
            << ",\"futures\":" << h11_masks[m].total
            << ",\"any_breach_pct\":" << (100.0 * static_cast<double>(h11_masks[m].breached) / mn)
            << ",\"inv_pct\":["
            << (100.0 * static_cast<double>(h11_masks[m].br_inv[0]) / mn) << ","
            << (100.0 * static_cast<double>(h11_masks[m].br_inv[1]) / mn) << ","
            << (100.0 * static_cast<double>(h11_masks[m].br_inv[2]) / mn) << ","
            << (100.0 * static_cast<double>(h11_masks[m].br_inv[3]) / mn) << ","
            << (100.0 * static_cast<double>(h11_masks[m].br_inv[4]) / mn) << ","
            << (100.0 * static_cast<double>(h11_masks[m].br_inv[5]) / mn) << ","
            << (100.0 * static_cast<double>(h11_masks[m].br_inv[6]) / mn) << "]}"
            << (m < 255 ? "," : "") << "\n";
    }
    out << "      ]\n";
    out << "    }\n";
    out << "  }\n";
    out << "}\n";
    out.close();

    std::cerr << "[human-ecology-10b-v3] DONE: grand_total_futures=" << grand_sum
              << " elapsed=" << elapsed_s << "s ("
              << (static_cast<double>(grand_sum) / std::max(elapsed_s, 1e-9) / 1e6)
              << "M futures/s) -> " << out_path << "\n";
    return 0;
}
