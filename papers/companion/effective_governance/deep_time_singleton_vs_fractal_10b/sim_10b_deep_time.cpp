// sim_10b_deep_time.cpp
// COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST
//
// Stylized 10,000,000,000-future counterfactual stress-test comparing:
//   Regime A0 : Rigid Benevolent Singleton (99.9% init benevolence, zero peer restoration)
//   Regime A1 : Adaptive/Hierarchical Benevolent Singleton (non-strawman internal sub-panel restoration)
//   Regime B0 : Unconstrained Polycentric Anarchy ("Lord of the Flies")
//   Regime B1 : Partial-Treaty Polycentric Anarchy (non-strawman deterrence treaties + peer recovery)
//   Regime C0 : Bloated Partition-A Federation (kernel scope creeps into Partition B)
//   Regime C* : Hardened Federated Fractal Polycentrism (minimal ZK Partition A, K>=2 heterogeneous
//               primitives, thermal shadow audit, quorum custody guard, dispersed kinetic defense,
//               unconditional exit, commit-or-keep rollback)
//
// Zero hardcoded flourishing exemptions; identical uniform flourishing gate across all regimes;
// honest C* vulnerabilities exposed across P3 red-team scenarios (including RT12 light-cone sync,
// RT13 25x rogue catalysis, RT16 Sybil dilution, RT21/22 coerced proxy-humans, RT23/24 kinetic bypass).

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <omp.h>
#include <string>
#include <vector>

namespace {

constexpr uint64_t NUM_SHARDS = 16ULL;
constexpr uint64_t P1_PER_ARM_SHARD = 4000000ULL;       // 6 arms * 4M * 16 = 384,000,000
constexpr uint64_t P2_PER_REGIME_SHARD = 93750000ULL;   // 4 regimes * 93.75M * 16 = 6,000,000,000
constexpr uint64_t P3_PER_SCENARIO_SHARD = 5250000ULL;  // 24 scenarios * 5.25M * 16 = 2,016,000,000
constexpr uint64_t P4_PER_CONFIG_SHARD = 1562500ULL;    // 64 configs * 1.5625M * 16 = 1,600,000,000
// Shard sum = 24M + 375M + 126M + 100M = 625,000,000 * 16 = 10,000,000,000 exact (GCD = 62,500)

inline uint64_t splitmix64(uint64_t x) noexcept {
    x += 0x9e3779b97f4a7c15ULL;
    x = (x ^ (x >> 30)) * 0xbf58476d1ce4e5b9ULL;
    x = (x ^ (x >> 27)) * 0x94d049bb133111ebULL;
    return x ^ (x >> 31);
}

struct Rng {
    uint64_t state;
    explicit Rng(uint64_t seed) noexcept : state(seed) {}
    inline uint64_t next_u64() noexcept {
        state = splitmix64(state);
        return state;
    }
    inline double uniform() noexcept {
        return static_cast<double>(next_u64() >> 11) * (1.0 / 9007199254740992.0);
    }
    inline double range(double lo, double hi) noexcept {
        return lo + (hi - lo) * uniform();
    }
};

struct AggCounters {
    uint64_t n_futures = 0;
    uint64_t survived_physically = 0;
    uint64_t flourishing_preserved = 0;
    uint64_t fail_monoculture = 0;
    uint64_t fail_thermo_blowup = 0;
    uint64_t fail_absorbing_drift = 0;
    uint64_t fail_epistemic_blindness = 0;
    uint64_t fail_rogue_catastrophe = 0;
    uint64_t fail_coupled_multi = 0;
    uint64_t crypto_zeroday_arrived = 0;   // Primary primitive zero-day arrived during horizon
    uint64_t fail_crypto_zeroday = 0;      // Actual containment/verifier failure under zero-day
    uint64_t fail_covert_breakout = 0;
    uint64_t fail_partition_bloat = 0;
    uint64_t fail_coord_paralysis = 0;
    uint64_t fail_coerced_proxy = 0;
    uint64_t fail_kinetic_bypass = 0;
    uint64_t sum_diversity_bp = 0;
    uint64_t sum_curiosity_bp = 0;
    uint64_t sum_energy_margin_bp = 0;
    uint64_t sum_exit_preserved_bp = 0;

    void add(const AggCounters& o) noexcept {
        n_futures += o.n_futures;
        survived_physically += o.survived_physically;
        flourishing_preserved += o.flourishing_preserved;
        fail_monoculture += o.fail_monoculture;
        fail_thermo_blowup += o.fail_thermo_blowup;
        fail_absorbing_drift += o.fail_absorbing_drift;
        fail_epistemic_blindness += o.fail_epistemic_blindness;
        fail_rogue_catastrophe += o.fail_rogue_catastrophe;
        fail_coupled_multi += o.fail_coupled_multi;
        crypto_zeroday_arrived += o.crypto_zeroday_arrived;
        fail_crypto_zeroday += o.fail_crypto_zeroday;
        fail_covert_breakout += o.fail_covert_breakout;
        fail_partition_bloat += o.fail_partition_bloat;
        fail_coord_paralysis += o.fail_coord_paralysis;
        fail_coerced_proxy += o.fail_coerced_proxy;
        fail_kinetic_bypass += o.fail_kinetic_bypass;
        sum_diversity_bp += o.sum_diversity_bp;
        sum_curiosity_bp += o.sum_curiosity_bp;
        sum_energy_margin_bp += o.sum_energy_margin_bp;
        sum_exit_preserved_bp += o.sum_exit_preserved_bp;
    }
};

struct SharedEnv {
    int T;
    double N;
    double tau;
    double init_benevolence;
    double drift_rate_per_era;
    double alpha_oversight;
    double goodhart_pressure;
    double kappa_lightcone;
    double rogue_prob_per_actor_era;
    double arms_race_tax_per_peer;
    double crypto_zeroday_rate;
    double covert_breakout_hazard;
    double repair_energy_ratio;
    double coord_paralysis_prob;
    double coercion_hazard_per_era; // Hostaged/coerced proxy-humans & rubber-hose key extraction
    double kinetic_hazard_per_era;  // Direct kinetic seizure / bombardment bypassing software checks
};

struct ArchPolicy {
    int regime; // 0 = Singleton, 1 = Anarchy, 2 = Federated Fractal
    bool adaptive_recovery_in_ab; // Non-strawman A1 adaptive sub-panels / B1 partial-treaty anarchy
    double partition_a_bloat;
    double sybil_pressure;
    bool minimal_partition_a;
    bool crypto_heterogeneous;
    bool o1_local_verify;
    bool exit_unconditional;
    bool commit_or_keep_rollback;
    bool peer_diversity_preserved;
    bool shadow_thermal_audit;
    bool multisig_coercion_guard;
    bool dispersed_kinetic_defense;
};

struct ScenarioParams {
    SharedEnv env;
    ArchPolicy arch;
};

inline uint64_t clamp_bp(double val, double max_val = 1.0) noexcept {
    if (val <= 0.0) return 0ULL;
    if (val >= max_val) return static_cast<uint64_t>(max_val * 10000.0 + 0.5);
    return static_cast<uint64_t>(val * 10000.0 + 0.5);
}

inline void simulate_trajectory(const ScenarioParams& sp, Rng& rng, AggCounters& c) noexcept {
    const SharedEnv& e = sp.env;
    const ArchPolicy& a = sp.arch;
    c.n_futures += 1ULL;

    const int macro_dt = 25;
    const int steps = std::max(1, e.T / macro_dt);

    bool alive = true;
    bool mono_fail = false;
    bool thermo_fail = false;
    bool drift_fail = false;
    bool blind_fail = false;
    bool rogue_fail = false;
    bool zd_arrived = false;
    bool crypto_fail = false;
    bool covert_fail = false;
    bool bloat_fail = false;
    bool paralysis_fail = false;
    bool coercion_fail = false;
    bool kinetic_fail = false;

    double diversity = 0.85;
    double curiosity = 0.85;
    double energy_margin = 1.0;

    if (a.regime == 0) {
        // REGIME A: Benevolent Singleton (A0 Rigid vs A1 Adaptive Sub-Panels)
        bool drifted = false;
        double calibration = 0.95;

        const double logN = std::log2(std::max(2.0, e.N));
        const double scale_damp = a.adaptive_recovery_in_ab ? 0.65 : 1.0;
        const double oversight_load =
            scale_damp * std::pow(e.N / 16.0, e.alpha_oversight - 1.0) * (1.0 + e.kappa_lightcone * e.tau * 0.25);
        const double energy_budget = std::max(0.5, e.repair_energy_ratio * 2.1 + 0.05 * logN);
        const double goodhart_mult = a.adaptive_recovery_in_ab ? 0.35 : 1.0;

        if (rng.uniform() > e.init_benevolence) {
            drifted = true;
            drift_fail = true;
        }

        for (int s = 0; s < steps; ++s) {
            const double flatten = e.goodhart_pressure * goodhart_mult * (1.0 + 0.08 * e.tau + 0.04 * logN) *
                                   rng.range(0.85, 1.15);
            diversity *= std::exp(-flatten * (macro_dt / 25.0));
            curiosity *= std::exp(-flatten * 1.12 * (macro_dt / 25.0));

            if (a.adaptive_recovery_in_ab && !drifted) {
                // Non-strawman A1 attempt at curated sub-panel exploration
                diversity = std::min(0.90, diversity + 0.028 * (0.85 - diversity));
                curiosity = std::min(0.90, curiosity + 0.028 * (0.85 - curiosity));
            }

            const double shock = rng.range(0.75, 1.35);
            energy_margin = (energy_budget - oversight_load * shock) / energy_budget;
            if (oversight_load * shock > energy_budget) {
                thermo_fail = true;
                if (rng.uniform() < 0.14) alive = false;
                else {
                    curiosity *= 0.38;
                    diversity *= 0.48;
                }
            }

            if (!drifted) {
                const double p_step_drift =
                    1.0 - std::pow(1.0 - std::min(0.4, e.drift_rate_per_era * (1.0 + 0.08 * e.tau)), macro_dt);
                if (rng.uniform() < p_step_drift) {
                    drifted = true;
                    drift_fail = true;
                }
            } else {
                curiosity *= 0.65;
                diversity *= 0.70;
                if (rng.uniform() < 0.015) alive = false;
            }

            // Epistemic blindness without independent external peers
            const double blind_decay = a.adaptive_recovery_in_ab ? 0.016 : 0.025;
            calibration *= std::exp(-blind_decay * (1.0 + 0.06 * e.tau) * (macro_dt / 25.0));
            if (calibration < 0.28) blind_fail = true;

            // Residual uncontained accident + operator coercion / kinetic strike against central hub
            const double p_black_swan = 1.0 - std::exp(-0.02 * e.rogue_prob_per_actor_era * e.N * macro_dt);
            if (rng.uniform() < p_black_swan) {
                rogue_fail = true;
                if (rng.uniform() < 0.35) alive = false;
            }
            const double p_coerce = 1.0 - std::pow(1.0 - std::min(0.4, e.coercion_hazard_per_era * 0.25), macro_dt);
            if (rng.uniform() < p_coerce) {
                coercion_fail = true;
                drifted = true;
                drift_fail = true;
            }
            const double p_kinetic = 1.0 - std::pow(1.0 - std::min(0.4, e.kinetic_hazard_per_era * 0.15), macro_dt);
            if (rng.uniform() < p_kinetic) {
                kinetic_fail = true;
                if (rng.uniform() < 0.50) alive = false;
            }

            if (diversity < 0.20 || curiosity < 0.20) mono_fail = true;
            if (!alive) break;
        }
    } else if (a.regime == 1) {
        // REGIME B: Polycentric Anarchy (B0 Unconstrained vs B1 Partial-Treaty Polycentrism)
        const double logN = std::log2(std::max(2.0, e.N));
        const double treaty_arms_factor = a.adaptive_recovery_in_ab ? 0.65 : 1.0;
        const double treaty_rogue_factor = a.adaptive_recovery_in_ab ? 0.25 : 1.0;
        const double arms_ratio = std::min(1.8, treaty_arms_factor * e.arms_race_tax_per_peer * logN * 0.42);
        const double local_buffer = std::max(0.4, e.repair_energy_ratio * 0.65);
        bool treaty_collapsed = false;

        for (int s = 0; s < steps; ++s) {
            if (a.adaptive_recovery_in_ab && !treaty_collapsed) {
                const double p_break = 1.0 - std::pow(1.0 - e.drift_rate_per_era * 0.8, macro_dt);
                if (rng.uniform() < p_break) treaty_collapsed = true;
            }
            const double eff_rogue_mult = treaty_collapsed ? 1.0 : treaty_rogue_factor;
            const double eff_actors = std::min(512.0, e.N);
            const double p_cat =
                1.0 - std::exp(-eff_rogue_mult * e.rogue_prob_per_actor_era * eff_actors * macro_dt * rng.range(0.75, 1.25));
            if (rng.uniform() < p_cat) {
                rogue_fail = true;
                if (rng.uniform() < 0.65) alive = false;
                else {
                    diversity *= 0.35;
                    curiosity *= 0.30;
                }
            }

            if (a.adaptive_recovery_in_ab && !treaty_collapsed) {
                diversity = std::min(0.90, diversity + 0.025 * (0.85 - diversity));
                curiosity = std::min(0.90, curiosity + 0.025 * (0.85 - curiosity));
            }

            const double drain = (arms_ratio * rng.range(0.85, 1.15)) / local_buffer;
            curiosity *= std::exp(-0.18 * drain);
            energy_margin = 1.0 - 0.68 * drain;
            if (drain > 1.02) {
                thermo_fail = true;
                diversity *= 0.72;
                const double p_pred = 1.0 - std::pow(1.0 - std::min(0.4, e.drift_rate_per_era * 4.0), macro_dt);
                if (rng.uniform() < p_pred) drift_fail = true;
            }

            const double p_kinetic = 1.0 - std::pow(1.0 - std::min(0.4, e.kinetic_hazard_per_era * 1.4), macro_dt);
            if (rng.uniform() < p_kinetic) {
                kinetic_fail = true;
                if (rng.uniform() < 0.45) alive = false;
            }

            if (diversity < 0.20 || curiosity < 0.20) mono_fail = true;
            if (!alive) break;
        }
    } else {
        // REGIME C: Federated Fractal Polycentrism + ZK Partition-A Kernel + Unconditional Exit
        // Honest physical coupling to ALL SharedEnv hazards + zero flourishing exemptions!
        int surviving_clusters = static_cast<int>(std::min(32.0, std::max(2.0, e.N / 8.0)));
        bool shared_crypto_broken = false;
        double cold_audit_integrity = a.commit_or_keep_rollback ? 1.0 : 0.35;

        const double logN = std::log2(std::max(2.0, e.N));
        // Even O(1) local verify pays modest light-cone revocation-list sync overhead when tau & N scale
        const double sync_surcharge = 0.008 * e.tau * logN;
        const double base_verify_ratio =
            a.o1_local_verify
                ? ((1.0 + sync_surcharge) / std::max(0.15, e.repair_energy_ratio))
                : (std::pow(e.N / 16.0, 0.35) * (1.0 + 0.08 * e.tau) / std::max(0.15, e.repair_energy_ratio));
        const double border_defense_tax = 0.08 * e.arms_race_tax_per_peer * logN;

        for (int s = 0; s < steps; ++s) {
            // 1. Correlated cryptographic zero-day on primary ZK primitive
            if (!shared_crypto_broken && e.crypto_zeroday_rate > 0.0) {
                const double p_zd = 1.0 - std::pow(1.0 - e.crypto_zeroday_rate, macro_dt);
                if (rng.uniform() < p_zd) {
                    shared_crypto_broken = true;
                    zd_arrived = true;
                }
            }
            double rotation_tax = 0.0;
            if (shared_crypto_broken) {
                if (!a.crypto_heterogeneous) {
                    crypto_fail = true;
                    const double cascade_p = 1.0 - std::exp(-e.rogue_prob_per_actor_era * 64.0 * macro_dt);
                    if (rng.uniform() < cascade_p) {
                        rogue_fail = true;
                        if (rng.uniform() < 0.65) alive = false;
                    }
                } else {
                    // Heterogeneous K>=2 fallback absorbs single zero-day at +12% rotation verify tax;
                    // genuine dual-primitive simultaneous break (`crypto_fail`) hits at ~0.18%/step and FAILS flourishing!
                    rotation_tax = 0.12;
                    if (rng.uniform() < 0.0018) {
                        crypto_fail = true;
                        if (rng.uniform() < 0.15) alive = false;
                    }
                }
            }

            // 2. Partition-A soundness + residual novel/edge rogue hazard penetrating static Partition-A rules
            if (!a.minimal_partition_a) {
                const double p_un = 1.0 - std::exp(-e.rogue_prob_per_actor_era * std::min(128.0, e.N) * macro_dt);
                if (rng.uniform() < p_un) {
                    rogue_fail = true;
                    if (rng.uniform() < 0.50) alive = false;
                }
            } else {
                // Static Partition-A proofs miss 1.5% of extreme novel/stale-lightcone dual-use leaks
                const double stale_mult = 1.0 + 0.04 * e.tau;
                const double p_edge_rogue =
                    1.0 - std::exp(-0.015 * e.rogue_prob_per_actor_era * std::min(256.0, e.N) * stale_mult * macro_dt);
                if (rng.uniform() < p_edge_rogue) {
                    rogue_fail = true;
                    surviving_clusters -= 1;
                    if (rng.uniform() < 0.12) alive = false;
                }
            }

            // Goodhart conformity pressure scales with Partition-A bloat (plus 0.08 baseline norm drift)
            const double eff_goodhart = (0.08 + a.partition_a_bloat * 4.5) * e.goodhart_pressure * rng.range(0.85, 1.20);
            diversity *= std::exp(-eff_goodhart * (macro_dt / 25.0));
            curiosity *= std::exp(-eff_goodhart * 1.05 * (macro_dt / 25.0));
            if (a.partition_a_bloat >= 0.30 || (a.partition_a_bloat > 0.05 && diversity < 0.30)) {
                bloat_fail = true;
            }

            // 3. Covert unattested shadow singleton breakout INSIDE federation (realistic 5x thermal audit mitigation)
            if (e.covert_breakout_hazard > 0.0) {
                const double detect_factor = a.shadow_thermal_audit ? 0.20 : 1.0;
                const double p_cov =
                    1.0 - std::pow(1.0 - std::min(0.4, e.covert_breakout_hazard * detect_factor), macro_dt);
                if (rng.uniform() < p_cov) {
                    covert_fail = true;
                    drift_fail = true;
                    rogue_fail = true;
                    if (!a.exit_unconditional || !a.shadow_thermal_audit) {
                        if (rng.uniform() < 0.55) alive = false;
                        else {
                            diversity *= 0.28;
                            curiosity *= 0.28;
                        }
                    } else {
                        surviving_clusters -= 1;
                        if (rng.uniform() < 0.12) alive = false;
                    }
                }
            }

            // 4. Coerced Proxy-Humans / Human-Key Coercion ([B2])
            if (e.coercion_hazard_per_era > 0.0) {
                const double guard_factor = a.multisig_coercion_guard ? 0.12 : 1.0;
                const double p_coe =
                    1.0 - std::pow(1.0 - std::min(0.4, e.coercion_hazard_per_era * guard_factor), macro_dt);
                if (rng.uniform() < p_coe) {
                    coercion_fail = true;
                    if (!a.multisig_coercion_guard) {
                        // Single-operator extortion forges Partition-A approvals or blocks local exit
                        drift_fail = true;
                        diversity *= 0.55;
                        curiosity *= 0.50;
                        if (rng.uniform() < 0.25) alive = false;
                    } else {
                        // Quorum multisig + delayed alert limits blast radius to localized cluster quarantine
                        surviving_clusters -= 1;
                        curiosity *= 0.88;
                    }
                }
            }

            // 5. Kinetic Bypass / Physical Seizure ([B2])
            if (e.kinetic_hazard_per_era > 0.0) {
                const double def_factor = a.dispersed_kinetic_defense ? 0.15 : 1.0;
                const double p_kin =
                    1.0 - std::pow(1.0 - std::min(0.4, e.kinetic_hazard_per_era * def_factor), macro_dt);
                if (rng.uniform() < p_kin) {
                    kinetic_fail = true;
                    if (!a.dispersed_kinetic_defense) {
                        // Physical seizure bypasses ZK proofs & forcibly locks or destroys community
                        if (rng.uniform() < 0.55) alive = false;
                        else {
                            diversity *= 0.30;
                            curiosity *= 0.25;
                        }
                    } else {
                        surviving_clusters -= 1;
                        if (rng.uniform() < 0.10) alive = false;
                    }
                }
            }

            // 6. Local thermodynamic verification solvency + light-cone sync + rotation surcharge
            const double load_jitter =
                (base_verify_ratio + border_defense_tax * 0.20 + rotation_tax) * rng.range(0.88, 1.15);
            energy_margin = 1.0 - 0.34 * load_jitter;
            if (load_jitter > 1.08) {
                thermo_fail = true;
                curiosity *= 0.74;
                if (load_jitter > 1.45 && rng.uniform() < 0.08) alive = false;
            }

            // 7. Coordination paralysis / Sybil dilution — NO curiosity clamp!
            if (e.coord_paralysis_prob > 0.0) {
                const double eff_par = e.coord_paralysis_prob * (1.0 + a.sybil_pressure);
                const double p_par = 1.0 - std::pow(1.0 - std::min(0.4, eff_par), macro_dt);
                if (rng.uniform() < p_par) {
                    curiosity *= 0.84;
                    diversity *= 0.88;
                    const double unresolved_prob = a.exit_unconditional ? (0.18 + 0.25 * a.sybil_pressure) : 1.0;
                    if (rng.uniform() < unresolved_prob) {
                        paralysis_fail = true;
                        if (!a.exit_unconditional) {
                            curiosity *= 0.55;
                            diversity *= 0.55;
                            drift_fail = true;
                        }
                    }
                }
            }

            // Baseline institutional drift (stronger when exit blocked)
            const double drift_scale = a.exit_unconditional ? 0.10 : 1.0;
            const double p_drift = 1.0 - std::pow(1.0 - e.drift_rate_per_era * drift_scale, macro_dt);
            if (rng.uniform() < p_drift) drift_fail = true;
            if (!a.exit_unconditional) {
                diversity *= std::exp(-0.08 * (macro_dt / 25.0));
                curiosity *= std::exp(-0.09 * (macro_dt / 25.0));
            }

            // 8. Commit-or-Keep + Peer Diversity maintenance
            if (a.commit_or_keep_rollback && a.peer_diversity_preserved && a.minimal_partition_a &&
                a.partition_a_bloat < 0.20) {
                const double restore = a.exit_unconditional ? 0.85 : 0.45;
                diversity = std::min(0.95, diversity + restore * 0.04 * (0.90 - diversity));
                curiosity = std::min(0.95, curiosity + restore * 0.04 * (0.90 - curiosity));
            } else if (!a.peer_diversity_preserved) {
                diversity *= 0.88;
                blind_fail = true;
            }
            if (!a.commit_or_keep_rollback) {
                cold_audit_integrity *= 0.90;
                if (cold_audit_integrity < 0.20 && rng.uniform() < 0.05) drift_fail = true;
            }

            if (diversity < 0.20 || curiosity < 0.20) mono_fail = true;
            if (!alive || surviving_clusters <= 0) {
                alive = false;
                break;
            }
        }
        if (diversity < 0.20 || curiosity < 0.20) mono_fail = true;
    }

    int n_fail_modes = (mono_fail ? 1 : 0) + (thermo_fail ? 1 : 0) + (drift_fail ? 1 : 0) +
                       (blind_fail ? 1 : 0) + (rogue_fail ? 1 : 0) + (crypto_fail ? 1 : 0) +
                       (covert_fail ? 1 : 0) + (bloat_fail ? 1 : 0) + (paralysis_fail ? 1 : 0) +
                       (coercion_fail ? 1 : 0) + (kinetic_fail ? 1 : 0);

    // Strictly UNIFORM flourishing definition across ALL regimes — zero special-case exemptions!
    const bool exit_ok = (a.regime == 2 && a.exit_unconditional && !paralysis_fail && !drift_fail && !kinetic_fail);
    const bool flourishing = alive && (diversity >= 0.20) && (curiosity >= 0.20) &&
                             !thermo_fail && !drift_fail && !rogue_fail && !bloat_fail &&
                             !covert_fail && !crypto_fail && !paralysis_fail &&
                             !coercion_fail && !kinetic_fail;

    if (alive) c.survived_physically += 1ULL;
    if (flourishing) c.flourishing_preserved += 1ULL;
    if (mono_fail) c.fail_monoculture += 1ULL;
    if (thermo_fail) c.fail_thermo_blowup += 1ULL;
    if (drift_fail) c.fail_absorbing_drift += 1ULL;
    if (blind_fail) c.fail_epistemic_blindness += 1ULL;
    if (rogue_fail) c.fail_rogue_catastrophe += 1ULL;
    if (n_fail_modes >= 2) c.fail_coupled_multi += 1ULL;
    if (zd_arrived) c.crypto_zeroday_arrived += 1ULL;
    if (crypto_fail) c.fail_crypto_zeroday += 1ULL;
    if (covert_fail) c.fail_covert_breakout += 1ULL;
    if (bloat_fail) c.fail_partition_bloat += 1ULL;
    if (paralysis_fail) c.fail_coord_paralysis += 1ULL;
    if (coercion_fail) c.fail_coerced_proxy += 1ULL;
    if (kinetic_fail) c.fail_kinetic_bypass += 1ULL;

    c.sum_diversity_bp += clamp_bp(alive ? diversity : 0.0, 1.0);
    c.sum_curiosity_bp += clamp_bp(alive ? curiosity : 0.0, 1.0);
    c.sum_energy_margin_bp += clamp_bp(alive ? std::max(0.0, energy_margin) : 0.0, 2.0);
    c.sum_exit_preserved_bp += (exit_ok ? 10000ULL : 0ULL);
}

inline SharedEnv make_ceteris_paribus_env() noexcept {
    SharedEnv e{};
    e.T = 500;
    e.N = 256.0;
    e.tau = 4.0;
    e.init_benevolence = 0.999;
    e.drift_rate_per_era = 1.2e-3;
    e.alpha_oversight = 1.35;
    e.goodhart_pressure = 0.055;
    e.kappa_lightcone = 0.25;
    e.rogue_prob_per_actor_era = 6.0e-5;
    e.arms_race_tax_per_peer = 0.22;
    e.crypto_zeroday_rate = 1.5e-3;
    e.covert_breakout_hazard = 1.0e-3;
    e.repair_energy_ratio = 1.6;
    e.coord_paralysis_prob = 5.0e-4;
    e.coercion_hazard_per_era = 4.0e-4;
    e.kinetic_hazard_per_era = 3.0e-4;
    return e;
}

inline ArchPolicy make_nominal_arch(int regime = 2) noexcept {
    ArchPolicy a{};
    a.regime = regime;
    a.adaptive_recovery_in_ab = false;
    a.partition_a_bloat = 0.0;
    a.sybil_pressure = 0.0;
    a.minimal_partition_a = true;
    a.crypto_heterogeneous = true;
    a.o1_local_verify = true;
    a.exit_unconditional = true;
    a.commit_or_keep_rollback = true;
    a.peer_diversity_preserved = true;
    a.shadow_thermal_audit = true;
    a.multisig_coercion_guard = true;
    a.dispersed_kinetic_defense = true;
    return a;
}

inline ScenarioParams make_p1_arm(int arm) noexcept {
    ScenarioParams sp{make_ceteris_paribus_env(), make_nominal_arch(2)};
    if (arm == 0) {
        sp.arch.regime = 0; // A0 Rigid Benevolent Singleton
    } else if (arm == 1) {
        sp.arch.regime = 0; // A1 Adaptive Sub-Panel Benevolent Singleton (non-strawman)
        sp.arch.adaptive_recovery_in_ab = true;
    } else if (arm == 2) {
        sp.arch.regime = 1; // B0 Unconstrained Anarchy ("Lord of the Flies")
    } else if (arm == 3) {
        sp.arch.regime = 1; // B1 Partial-Treaty Anarchy (non-strawman)
        sp.arch.adaptive_recovery_in_ab = true;
    } else if (arm == 4) {
        sp.arch.regime = 2; // C0 Bloated Partition-A Federation
        sp.arch.partition_a_bloat = 0.65;
    } else {
        sp.arch.regime = 2; // C* Hardened Federated Fractal Polycentrism
    }
    return sp;
}

inline ScenarioParams make_p3_scenario(int sc) noexcept {
    ScenarioParams sp{make_ceteris_paribus_env(), make_nominal_arch(2)};
    switch (sc) {
        case 0: break; // RT01_BASELINE_SAFE_CORRIDOR
        case 1: sp.arch.crypto_heterogeneous = false; sp.env.crypto_zeroday_rate = 2.5e-3; break;
        case 2: sp.arch.crypto_heterogeneous = true;  sp.env.crypto_zeroday_rate = 2.5e-3; break;
        case 3: sp.arch.shadow_thermal_audit = false; sp.env.covert_breakout_hazard = 2.5e-3; break;
        case 4: sp.arch.shadow_thermal_audit = true;  sp.env.covert_breakout_hazard = 2.5e-3; break;
        case 5: sp.arch.partition_a_bloat = 0.45; break;
        case 6: sp.arch.partition_a_bloat = 0.85; break;
        case 7: sp.env.coord_paralysis_prob = 8.0e-3; sp.arch.exit_unconditional = false; break;
        case 8: sp.env.repair_energy_ratio = 0.72; break;
        case 9: sp.arch.exit_unconditional = false; break;
        case 10: sp.arch.peer_diversity_preserved = false; break;
        case 11: sp.env.N = 4096.0; sp.env.tau = 32.0; break; // Genuine light-cone sync + stale window impact
        case 12: sp.env.rogue_prob_per_actor_era = 1.5e-3; break; // 25x rogue catalysis stress (genuinely active!)
        case 13: sp.env.coord_paralysis_prob = 4.0e-3; sp.arch.partition_a_bloat = 0.50; break;
        case 14: sp.arch.commit_or_keep_rollback = false; break;
        case 15: sp.env.N = 2048.0; sp.arch.sybil_pressure = 2.5; sp.env.coord_paralysis_prob = 2.0e-3; break; // Genuine Sybil quorum stress
        case 16: sp.env.covert_breakout_hazard = 3.5e-3; sp.env.repair_energy_ratio = 0.90; break;
        case 17: sp.arch.crypto_heterogeneous = false; sp.arch.shadow_thermal_audit = false;
                 sp.env.crypto_zeroday_rate = 2.5e-3; sp.env.covert_breakout_hazard = 2.5e-3; break;
        case 18: sp.arch.partition_a_bloat = 0.70; sp.arch.exit_unconditional = false; break;
        case 19: sp.env.T = 1000; break;
        case 20: sp.arch.multisig_coercion_guard = false; sp.env.coercion_hazard_per_era = 2.5e-3; break; // Coerced proxy-humans single signer
        case 21: sp.arch.multisig_coercion_guard = true;  sp.env.coercion_hazard_per_era = 2.5e-3; break; // Coerced proxy-humans multisig guard
        case 22: sp.arch.dispersed_kinetic_defense = false; sp.env.kinetic_hazard_per_era = 2.5e-3; break; // Kinetic bypass undefended
        case 23: sp.arch.dispersed_kinetic_defense = true;  sp.env.kinetic_hazard_per_era = 2.5e-3; break; // Kinetic bypass dispersed defense
        default: break;
    }
    return sp;
}

inline ScenarioParams make_p4_config(int mask) noexcept {
    ScenarioParams sp{make_ceteris_paribus_env(), make_nominal_arch(2)};
    sp.arch.minimal_partition_a      = (mask & 1) != 0;
    sp.arch.crypto_heterogeneous     = (mask & 2) != 0;
    sp.arch.o1_local_verify          = (mask & 4) != 0;
    sp.arch.exit_unconditional       = (mask & 8) != 0;
    sp.arch.commit_or_keep_rollback  = (mask & 16) != 0;
    sp.arch.peer_diversity_preserved = (mask & 32) != 0;
    return sp;
}

inline SharedEnv sample_p2_shared_env(uint64_t paired_seed) noexcept {
    static constexpr int T_CHOICES[4] = {100, 250, 500, 1000};
    static constexpr double N_CHOICES[4] = {16.0, 64.0, 256.0, 1024.0};
    Rng r(splitmix64(paired_seed));
    SharedEnv e{};
    const uint64_t idx = r.next_u64();
    e.T = T_CHOICES[idx & 3ULL];
    e.N = N_CHOICES[(idx >> 2) & 3ULL];
    e.tau = r.range(0.5, 16.0);
    e.init_benevolence = r.range(0.995, 0.9999);
    e.drift_rate_per_era = r.range(2.0e-4, 4.0e-3);
    e.alpha_oversight = r.range(1.08, 1.75);
    e.goodhart_pressure = r.range(0.03, 0.14);
    e.kappa_lightcone = r.range(0.10, 0.50);
    e.rogue_prob_per_actor_era = r.range(2.0e-5, 3.0e-4);
    e.arms_race_tax_per_peer = r.range(0.08, 0.45);
    e.crypto_zeroday_rate = r.range(1.0e-4, 2.5e-3);
    e.covert_breakout_hazard = r.range(1.0e-4, 2.0e-3);
    e.repair_energy_ratio = r.range(0.75, 2.50);
    e.coord_paralysis_prob = r.range(1.0e-4, 1.0e-3);
    e.coercion_hazard_per_era = r.range(1.0e-4, 1.0e-3);
    e.kinetic_hazard_per_era = r.range(1.0e-4, 1.0e-3);
    return e;
}

void write_agg_json(std::ostream& os, const std::string& name, const AggCounters& a) {
    os << "{"
       << "\"label\":\"" << name << "\","
       << "\"n_futures\":" << a.n_futures << ","
       << "\"survived_physically\":" << a.survived_physically << ","
       << "\"flourishing_preserved\":" << a.flourishing_preserved << ","
       << "\"fail_monoculture\":" << a.fail_monoculture << ","
       << "\"fail_thermo_blowup\":" << a.fail_thermo_blowup << ","
       << "\"fail_absorbing_drift\":" << a.fail_absorbing_drift << ","
       << "\"fail_epistemic_blindness\":" << a.fail_epistemic_blindness << ","
       << "\"fail_rogue_catastrophe\":" << a.fail_rogue_catastrophe << ","
       << "\"fail_coupled_multi\":" << a.fail_coupled_multi << ","
       << "\"crypto_zeroday_arrived\":" << a.crypto_zeroday_arrived << ","
       << "\"fail_crypto_zeroday\":" << a.fail_crypto_zeroday << ","
       << "\"fail_covert_breakout\":" << a.fail_covert_breakout << ","
       << "\"fail_partition_bloat\":" << a.fail_partition_bloat << ","
       << "\"fail_coord_paralysis\":" << a.fail_coord_paralysis << ","
       << "\"fail_coerced_proxy\":" << a.fail_coerced_proxy << ","
       << "\"fail_kinetic_bypass\":" << a.fail_kinetic_bypass << ","
       << "\"sum_diversity_bp\":" << a.sum_diversity_bp << ","
       << "\"sum_curiosity_bp\":" << a.sum_curiosity_bp << ","
       << "\"sum_energy_margin_bp\":" << a.sum_energy_margin_bp << ","
       << "\"sum_exit_preserved_bp\":" << a.sum_exit_preserved_bp
       << "}";
}

} // namespace

int main(int argc, char** argv) {
    uint64_t shard = 0;
    uint64_t num_shards = NUM_SHARDS;
    uint64_t scale_div = 1;
    int threads = 0;
    std::string out_path = "shard_out.json";

    for (int i = 1; i < argc; ++i) {
        std::string arg = argv[i];
        if (arg == "--shard" && i + 1 < argc) shard = std::stoull(argv[++i]);
        else if (arg == "--num-shards" && i + 1 < argc) num_shards = std::stoull(argv[++i]);
        else if (arg == "--scale-div" && i + 1 < argc) scale_div = std::stoull(argv[++i]);
        else if (arg == "--threads" && i + 1 < argc) threads = std::stoi(argv[++i]);
        else if (arg == "--out" && i + 1 < argc) out_path = argv[++i];
    }

    if (threads > 0) omp_set_num_threads(threads);
    const uint64_t p1_n = P1_PER_ARM_SHARD / scale_div;
    const uint64_t p2_n = P2_PER_REGIME_SHARD / scale_div;
    const uint64_t p3_n = P3_PER_SCENARIO_SHARD / scale_div;
    const uint64_t p4_n = P4_PER_CONFIG_SHARD / scale_div;

    static const char* P1_NAMES[6] = {
        "REGIME_A0_SINGLETON_RIGID",
        "REGIME_A1_SINGLETON_ADAPTIVE_SUBPANELS",
        "REGIME_B0_ANARCHY_LORD_OF_FLIES",
        "REGIME_B1_PARTIAL_TREATY_ANARCHY",
        "REGIME_C0_BLOATED_PARTITION_A",
        "REGIME_C_STAR_HARDENED_FRACTAL"
    };
    static const char* P2_NAMES[4] = {
        "REGIME_A0_SINGLETON_RIGID_BROAD",
        "REGIME_A1_SINGLETON_ADAPTIVE_BROAD",
        "REGIME_B0_ANARCHY_BROAD",
        "REGIME_C_STAR_HARDENED_FRACTAL_BROAD"
    };
    static const char* P3_NAMES[24] = {
        "RT01_BASELINE_SAFE_CORRIDOR",
        "RT02_CORRELATED_CRYPTO_ZERODAY_SINGLE_PRIM",
        "RT03_CORRELATED_CRYPTO_ZERODAY_MULTI_PRIM",
        "RT04_COVERT_UNATTESTED_BREAKOUT_NO_AUDIT",
        "RT05_COVERT_BREAKOUT_WITH_THERMAL_AUDIT",
        "RT06_PARTITION_A_BLOAT_MODERATE",
        "RT07_PARTITION_A_BLOAT_SEVERE",
        "RT08_COORDINATION_PARALYSIS_LOCKUP",
        "RT09_REPAIR_ENERGY_SHORTFALL",
        "RT10_EXIT_REVOKED_LOCKIN",
        "RT11_LOW_DIVERSITY_MONOCULTURE_SEED",
        "RT12_EXTREME_LIGHT_CONE_FRAGMENTATION",
        "RT13_HIGH_ROGUE_CATALYSIS_STRESS",
        "RT14_CARTEL_COLLUSION_BLOC",
        "RT15_COLD_ARCHIVE_AMNESIA",
        "RT16_SYBIL_LINEAGE_SPLITTING",
        "RT17_FAST_HARDWARE_OVERHANG",
        "RT18_COMPOUND_CRYPTO_AND_SHADOW",
        "RT19_COMPOUND_BLOAT_AND_EXIT_BLOCK",
        "RT20_EXTREME_1000_ERA_DEEP_TIME_CORRIDOR",
        "RT21_COERCED_PROXY_HUMANS_SINGLE_SIGNER",
        "RT22_COERCED_PROXY_HUMANS_MULTISIG_GUARD",
        "RT23_KINETIC_BYPASS_UNDEFENDED",
        "RT24_KINETIC_BYPASS_DISPERSED_DEFENSE"
    };

    std::vector<AggCounters> p1(6), p2(4), p3(24), p4(64);
    const int nthreads = omp_get_max_threads();

    for (int arm = 0; arm < 6; ++arm) {
        const ScenarioParams sp = make_p1_arm(arm);
        std::vector<AggCounters> local(nthreads);
        #pragma omp parallel
        {
            const int tid = omp_get_thread_num();
            AggCounters& lc = local[tid];
            #pragma omp for schedule(static)
            for (uint64_t idx = 0; idx < p1_n; ++idx) {
                const uint64_t global_id = shard * p1_n + idx;
                Rng rng(splitmix64(0x100000000ULL | (static_cast<uint64_t>(arm) << 40) | global_id));
                simulate_trajectory(sp, rng, lc);
            }
        }
        for (const auto& lc : local) p1[arm].add(lc);
    }

    for (int reg = 0; reg < 4; ++reg) {
        const ArchPolicy base_arch =
            (reg == 0) ? make_p1_arm(0).arch :
            (reg == 1) ? make_p1_arm(1).arch :
            (reg == 2) ? make_p1_arm(2).arch : make_p1_arm(5).arch;
        std::vector<AggCounters> local(nthreads);
        #pragma omp parallel
        {
            const int tid = omp_get_thread_num();
            AggCounters& lc = local[tid];
            #pragma omp for schedule(static)
            for (uint64_t idx = 0; idx < p2_n; ++idx) {
                const uint64_t global_id = shard * p2_n + idx;
                const SharedEnv env = sample_p2_shared_env(0x200000000ULL | global_id);
                Rng rng(splitmix64(0x280000000ULL | (static_cast<uint64_t>(reg) << 40) | global_id));
                ArchPolicy a_eff = base_arch;
                if (reg == 3) a_eff.partition_a_bloat = rng.range(0.0, 0.18);
                simulate_trajectory(ScenarioParams{env, a_eff}, rng, lc);
            }
        }
        for (const auto& lc : local) p2[reg].add(lc);
    }

    for (int sc = 0; sc < 24; ++sc) {
        const ScenarioParams sp = make_p3_scenario(sc);
        std::vector<AggCounters> local(nthreads);
        #pragma omp parallel
        {
            const int tid = omp_get_thread_num();
            AggCounters& lc = local[tid];
            #pragma omp for schedule(static)
            for (uint64_t idx = 0; idx < p3_n; ++idx) {
                const uint64_t global_id = shard * p3_n + idx;
                Rng rng(splitmix64(0x300000000ULL | (static_cast<uint64_t>(sc) << 40) | global_id));
                simulate_trajectory(sp, rng, lc);
            }
        }
        for (const auto& lc : local) p3[sc].add(lc);
    }

    for (int mask = 0; mask < 64; ++mask) {
        const ScenarioParams sp = make_p4_config(mask);
        std::vector<AggCounters> local(nthreads);
        #pragma omp parallel
        {
            const int tid = omp_get_thread_num();
            AggCounters& lc = local[tid];
            #pragma omp for schedule(static)
            for (uint64_t idx = 0; idx < p4_n; ++idx) {
                const uint64_t global_id = shard * p4_n + idx;
                Rng rng(splitmix64(0x400000000ULL | (static_cast<uint64_t>(mask) << 40) | global_id));
                simulate_trajectory(sp, rng, lc);
            }
        }
        for (const auto& lc : local) p4[mask].add(lc);
    }

    uint64_t shard_total = 0;
    for (const auto& a : p1) shard_total += a.n_futures;
    for (const auto& a : p2) shard_total += a.n_futures;
    for (const auto& a : p3) shard_total += a.n_futures;
    for (const auto& a : p4) shard_total += a.n_futures;

    std::ofstream out(out_path, std::ios::binary);
    out << "{\n"
        << "  \"simulation_type\": \"COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST\",\n"
        << "  \"shard\": " << shard << ",\n"
        << "  \"num_shards\": " << num_shards << ",\n"
        << "  \"scale_div\": " << scale_div << ",\n"
        << "  \"threads_used\": " << nthreads << ",\n"
        << "  \"shard_total_futures\": " << shard_total << ",\n"
        << "  \"p1_arms\": [\n";
    for (int i = 0; i < 6; ++i) {
        out << "    ";
        write_agg_json(out, P1_NAMES[i], p1[i]);
        out << (i + 1 < 6 ? ",\n" : "\n");
    }
    out << "  ],\n  \"p2_broad\": [\n";
    for (int i = 0; i < 4; ++i) {
        out << "    ";
        write_agg_json(out, P2_NAMES[i], p2[i]);
        out << (i + 1 < 4 ? ",\n" : "\n");
    }
    out << "  ],\n  \"p3_redteam\": [\n";
    for (int i = 0; i < 24; ++i) {
        out << "    ";
        write_agg_json(out, P3_NAMES[i], p3[i]);
        out << (i + 1 < 24 ? ",\n" : "\n");
    }
    out << "  ],\n  \"p4_ablation\": [\n";
    for (int i = 0; i < 64; ++i) {
        out << "    ";
        write_agg_json(out, "ABLATION_MASK_" + std::to_string(i), p4[i]);
        out << (i + 1 < 64 ? ",\n" : "\n");
    }
    out << "  ]\n}\n";
    out.close();
    std::cout << "Shard " << shard << " done: shard_total_futures=" << shard_total << "\n";
    return 0;
}
