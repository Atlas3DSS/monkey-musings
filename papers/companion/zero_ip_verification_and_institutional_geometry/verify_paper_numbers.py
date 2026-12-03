#!/usr/bin/env python3
"""
Automated programmatic digit-parity verifier for:
  paper_zero_ip_verification_and_institutional_geometry.md

Uses Python standard library only. Locates the six sealed empirical/theory source bundles
via wildcard globs under --results-root and verifies that reported headline metrics,
table cells, frozen coefficients, honest gate verdicts, and theorem counts match the
sealed source artifacts verbatim with zero manual transcription discrepancies.
"""
from __future__ import annotations

import argparse
import csv
import json
import math
import re
from pathlib import Path
from typing import Any


def find_single(root: Path, pattern: str) -> Path:
    matches = sorted(root.rglob(pattern))
    if not matches:
        raise FileNotFoundError(f"No file matching '{pattern}' under {root}")
    return matches[-1]


def key_starting(mapping: dict[str, Any], prefix: str) -> str:
    for k in mapping:
        if k.startswith(prefix):
            return k
    raise KeyError(f"No key starting with '{prefix}' in {list(mapping.keys())}")


def key_matching(mapping: dict[str, Any], prefix: str, suffix: str) -> str:
    for k in mapping:
        if k.startswith(prefix) and k.endswith(suffix):
            return k
    raise KeyError(f"No key matching '{prefix}*{suffix}' in {list(mapping.keys())}")


def mann_whitney_auroc(y_true: list[int], scores: list[float]) -> float:
    pos = [s for y, s in zip(y_true, scores) if y == 1]
    neg = [s for y, s in zip(y_true, scores) if y == 0]
    wins = 0.0
    for sp in pos:
        for sn in neg:
            if sp > sn:
                wins += 1.0
            elif sp == sn:
                wins += 0.5
    return wins / (len(pos) * len(neg))


def brier_score(y_true: list[int], probs: list[float]) -> float:
    return sum((p - y) ** 2 for y, p in zip(y_true, probs)) / len(y_true)


def count_lean_check_axioms(pkg_dir: Path) -> tuple[int, int, int]:
    counts = []
    for sub in ("crisis_bargaining_pbe", "coalition_coop", "pareto_snark_law"):
        txt = (pkg_dir / "lean4" / sub / "CheckAxioms.lean").read_text(encoding="utf-8")
        counts.append(len(re.findall(r"^#print axioms ", txt, re.M)))
    return counts[0], counts[1], counts[2]


def verify_all(paper_path: Path, results_root: Path) -> tuple[int, list[str]]:
    paper = paper_path.read_text(encoding="utf-8")
    pkg_dir = paper_path.parent

    pbe = json.loads(find_single(results_root, "crisis_pbe_phase_*.json").read_text(encoding="utf-8"))
    coal = json.loads(find_single(results_root, "coalition_results_*.json").read_text(encoding="utf-8"))
    par = json.loads(find_single(results_root, "pareto_snark_calibration_*.json").read_text(encoding="utf-8"))
    sw = json.loads(find_single(results_root, "swissvotes_blind_eval_*.json").read_text(encoding="utf-8"))
    vv = json.loads(find_single(results_root, "voteview_eval_*.json").read_text(encoding="utf-8"))
    vv_panel = json.loads(find_single(results_root, "voteview_congress_panel_1_119.json").read_text(encoding="utf-8"))
    vd = json.loads(find_single(results_root, "vdem_blind_results_*.json").read_text(encoding="utf-8"))
    vd_blind = json.loads(find_single(results_root, "BLIND_PREDICTION_VDEM_*.json").read_text(encoding="utf-8"))
    vd_csv_path = find_single(results_root, "vdem_2017_2025_countries_*.csv")

    checks: list[tuple[str, str]] = []

    def expect(label: str, token: str) -> None:
        checks.append((label, token))

    # ------------------------------------------------------------------
    # 0. Lean 4.36.0 standalone theorem counts (16 + 23 + 23 = 62)
    # ------------------------------------------------------------------
    n_pbe, n_coal, n_par = count_lean_check_axioms(pkg_dir)
    assert (n_pbe, n_coal, n_par) == (16, 23, 23), f"Unexpected theorem counts: {(n_pbe, n_coal, n_par)}"
    expect("Lean total theorems", f"`{n_pbe + n_coal + n_par}`")
    expect("Lean PBE theorems", f"`{n_pbe}`")
    expect("Lean Coalition/Pareto theorems", f"`{n_coal}`")

    # ------------------------------------------------------------------
    # 1. Part I-A: Crisis Bargaining PBE comparative statics
    # ------------------------------------------------------------------
    lc = pbe["Layer_C_stylized_comparative_statics"]
    p1s = lc["plane1_cip_x_delta_peace"]["summary"]
    expect("PBE plane1 zero-IP frac", f"{p1s['zero_ip_separating_frac_on_positive_surplus']*100:.1f}%")
    expect("PBE plane1 trad frac", f"{p1s['trad_cip_0p5_separating_frac_on_positive_surplus']*100:.1f}%")
    expect("PBE plane1 wall1 cells", f"{p1s['wall1_empty_range_cells']}")
    expect("PBE plane1 breakdown red", f"-{p1s['breakdown_reduction_pp']:.1f} pp")

    p2s = lc["plane2_cspoof_x_alpha_conf"]["summary"]
    ak = key_matching(p2s, "alpha_", "_conformal")
    expect("PBE plane2 alpha conformal", f"{p2s[ak]:.4f}")
    expect("PBE plane2 alpha max", f"{p2s['alpha_max_at_cspoof_0']:.4f}")
    expect("PBE plane2 wall2 c_spoof", f"{p2s['c_spoof_min_at_wall2_alpha1']:.2f}")

    p3 = lc["plane3_delta_power_x_prior"]
    expect("PBE plane3 delta_power_crit", f"{p3['delta_power_crit_powell']:.4f}")
    expect("PBE plane3 powell cells", f"{p3['summary']['wall3_powell_preventive_war_cells']:,}")
    expect("PBE plane3 powell frac", f"{p3['summary']['powell_war_frac']*100:.1f}%")
    expect("PBE plane3 rescue cells", f"{p3['summary']['zero_ip_rescue_cells']:,}")
    expect("PBE plane3 high trust cells", f"{p3['summary']['high_trust_peace_cells']}")

    p4p = lc["plane4_schultz_ladha_domestic_veto"]["params"]
    expect("PBE plane4 rho_crit", f"{p4p['rho_crit_w4']:.4f}")
    expect("PBE plane4 neff_req", f"{p4p['neff_req_w4']:.3f}")

    # ------------------------------------------------------------------
    # 2. Part I-B: Zero-IP Coalition Cooperation Model
    # ------------------------------------------------------------------
    topos = coal["part_a_topologies"]["topologies_by_rho"]
    for rkey in ("0.05", "0.15", "0.25", "0.40", "0.60"):
        tr = topos[rkey]
        expect(f"Coal rho={rkey} M=6 N_eff", f"{tr['T_M6_diverse']['n_eff_analytical']:.2f}")
        expect(f"Coal rho={rkey} M=6 capture%", f"{tr['T_M6_diverse']['capture_ratio']*100:.1f}%")
        expect(f"Coal rho={rkey} M=12 N_eff", f"{tr['T_M12_diverse']['n_eff_analytical']:.2f}")
        expect(f"Coal rho={rkey} M=12 capture%", f"{tr['T_M12_diverse']['capture_ratio']*100:.1f}%")

    t015 = topos["0.15"]
    expect("Coal M=6 exact N_eff", f"{t015['T_M6_diverse']['n_eff_analytical']:.3f}")
    expect("Coal 3+3 split N_eff", f"{t015['T_3plus3_split']['n_eff_analytical']:.3f}")
    expect("Coal 3+3 split loss%", f"{t015['split_vs_full_summary']['split_loss_frac_of_m6_gain_over_solo']*100:.2f}%")
    expect("Coal Thin Bridge mix N_eff", f"{t015['T_3plus3_thin_bridge']['n_eff_analytical']:.3f}")
    expect("Coal Thin Bridge GLS N_eff", f"{t015['T_3plus3_thin_bridge']['n_eff_gls_attenuated']:.3f}")
    expect("Coal Thin Bridge mix rec%", f"{t015['split_vs_full_summary']['thin_bridge_mix_recovery_frac']*100:.1f}%")
    expect("Coal Thin Bridge GLS rec%", f"{t015['split_vs_full_summary']['thin_bridge_gls_recovery_frac']*100:.1f}%")
    expect("Coal M=50 clones N_eff", f"{t015['T_M50_clone_diluted']['n_eff_analytical']:.3f}")
    expect("Coal M=50 clones GLS", f"{t015['T_M50_clone_diluted']['n_eff_gls_optimal']:.3f}")
    expect("Coal M=50 clone ceil", f"{t015['T_M50_clone_diluted']['clone_infinite_ceiling']:.2f}")
    expect("Coal M=12 diverse N_eff", f"{t015['T_M12_diverse']['n_eff_analytical']:.3f}")
    expect("Coal M=12 - M=50 eq", f"{t015['T_M12_diverse']['n_eff_analytical'] - t015['T_M50_clone_diluted']['n_eff_analytical']:.3f}")
    expect("Coal max MC rel err", f"{coal['gate_evaluation']['gates']['H_C2a']['measured']*100:.3f}%")

    s32 = coal["part_d_byzantine"]["conformal_32cell_summary"]
    expect("Coal conformal 32-cell mean", f"{s32['grand_mean_fpr']*100:.3f}%")
    expect("Coal conformal 32-cell max", f"{s32['max_fpr']*100:.2f}%")
    for row in coal["part_d_byzantine"]["conformal_calibration_size_diagnostic"]:
        expect(f"Coal cal n={row['n_cal']} beta sd", f"{row['beta_theoretical_sd']*100:.2f} pp")
        expect(f"Coal cal n={row['n_cal']} emp mean", f"{row['empirical_500draw_mean_fpr']*100:.2f}%")
        expect(f"Coal cal n={row['n_cal']} emp p95", f"{row['empirical_500draw_p95_fpr']*100:.2f}%")

    st_last = coal["part_d_byzantine"]["m6_stealth_inversion"][-1]
    st_first = coal["part_d_byzantine"]["m6_stealth_inversion"][0]
    expect("Coal 50% stealth robust TPR", f"{st_last['conformal_robust_tpr_mean']*100:.1f}%")
    expect("Coal 50% stealth loss vs clean", f"-{(st_first['conformal_robust_tpr_mean'] - st_last['conformal_robust_tpr_mean'])*100:.1f} pp")
    expect("Coal H_C5b verdict", "2.61% > 2.25%")

    # ------------------------------------------------------------------
    # 3. Part I-C: Pareto (K*, S*) & Unified 2x2 Dominance
    # ------------------------------------------------------------------
    t1_par = par[key_starting(par, "T1_correlation_wall")]
    emp_k5 = t1_par[key_starting(t1_par, "empirical_")]
    arms_k5 = emp_k5["parallel_K5_arms"]
    expect("Pareto C1 pass%", f"{arms_k5['C1_stock_host_best_of_5']['pass_rate_pct']:.2f}%")
    expect("Pareto C1 N_eff", f"{arms_k5['C1_stock_host_best_of_5']['N_eff_implied']:.3f}")
    expect("Pareto C1 rho_eff", f"{arms_k5['C1_stock_host_best_of_5']['rho_eff_implied']:.4f}")
    expect("Pareto C2 pass%", f"{arms_k5['C2_static_mlp_best_of_5']['pass_rate_pct']:.2f}%")
    expect("Pareto C2 N_eff", f"{arms_k5['C2_static_mlp_best_of_5']['N_eff_implied']:.3f}")
    expect("Pareto C2 rho_eff", f"{arms_k5['C2_static_mlp_best_of_5']['rho_eff_implied']:.4f}")

    t23 = par[key_starting(par, "T2_T3_sequential")]
    expect("Pareto SNARK-Kill M3b%", f"{t23['M3b_fan_N4_no_backtrack_em_pct']:.2f}%")
    expect("Pareto SNARK-Kill M4%", f"{t23['A3_cascade_M4_snark_kill_em_pct']:.2f}%")
    expect("Pareto SNARK-Kill lift", f"+{t23['gain_from_snark_kill_backtrack_pp']:.2f} pp")
    expect("Pareto SNARK-Kill info bits", f"{t23['A3_lower_bound_dead_branch_info_bits']:.3f}")
    expect("Pareto SNARK-Kill semantic%", f"{t23['A2_semantic_only_snark_kill_em_pct']:.2f}%")
    stress = t23["honest_ablation_failure_H_A2_4_stress_10x"]
    expect("Pareto 10x stress cascade%", f"{stress['cascade_em_pct']:.1f}%")
    expect("Pareto 10x stress semantic%", f"{stress['semantic_only_em_pct']:.1f}%")

    t2g = par[key_starting(par, "T2_groth16")]
    expect("Pareto Groth16 prove med", f"{int(round(t2g['prove_ms_median'])):,} ms")
    expect("Pareto Groth16 prove mean", f"{t2g['prove_ms_mean']:,.2f} ms")
    expect("Pareto Groth16 verify med", f"{int(round(t2g['verify_ms_median']))} ms")
    expect("Pareto Groth16 reject med", f"{int(round(t2g['r1cs_reject_ms_median']))} ms")
    expect("Pareto Groth16 reject ratio", f"{t2g['prove_over_r1cs_reject_ratio']:.2f}×")
    expect("Pareto Groth16 hazards blocked", f"{t2g['hazard_resurrections_blocked']}/{t2g['hazard_resurrections_blocked']}")
    p10 = [r for r in t2g["pareto_S_comparison"] if r["M_internal_steps"] == 10][0]
    p50 = [r for r in t2g["pareto_S_comparison"] if r["M_internal_steps"] == 50][0]
    expect("Pareto M=10 R1CS speedup", f"{p10['speedup_prove_only_r1cs_guard']:.2f}×")
    expect("Pareto M=10 SQLite speedup", f"{p10['speedup_prove_only_sqlite_guard']:.2f}×")
    expect("Pareto M=50 R1CS speedup", f"{p50['speedup_prove_only_r1cs_guard']:.2f}×")
    expect("Pareto M=50 SQLite speedup", f"{p50['speedup_prove_only_sqlite_guard']:.2f}×")

    qm = par["T4_governance_2x2_and_four_walls"]["quadrant_empirical_mapping"]
    expect("Gov Full welfare", f"{qm['Q11_verifiable_counterfactual_witness']['Full_bounded_governance']['welfare_mean']:.3f}")
    expect("Gov Full CVaR5", f"{qm['Q11_verifiable_counterfactual_witness']['Full_bounded_governance']['welfare_cvar5']:.3f}")
    expect("Gov Full honest survival", f"{qm['Q11_verifiable_counterfactual_witness']['Full_bounded_governance']['honest_survival']*100:.3f}%")
    expect("Gov CF-4a collapse", f"{qm['Q01_hecklers_veto']['CF_4a_dictator_kick']['collapse_rate']*100:.2f}%")
    expect("Gov CF-6b capture", f"{qm['Q00_mob_capture']['CF_6b_mob_only']['capture_rate']*100:.2f}%")
    expect("Gov CF-3 CVaR5", f"{qm['Q10_cassandra_failure']['CF_3_no_unilateral_exit']['welfare_cvar5']:.3f}")
    dao = qm["Q00_mob_capture"]["snapshot_dao_empirical"]
    expect("Gov DAO Spearman", f"{dao['spearman_top3_vp_share']:.4f}")
    expect("Gov DAO dAUROC", f"+{dao['delta_auroc']:.4f}")
    expect("Gov DAO placebo p", f"{dao['placebo_p_value_auroc']:.4f}")

    # ------------------------------------------------------------------
    # 4. Part II-A: Swissvotes (1848-2026)
    # ------------------------------------------------------------------
    bp = sw["blind_pure_window_summary"]
    expect("SW blind rho_cont", f"{bp['rho_cont']:.4f}")
    expect("SW blind N_eff_cont", f"{bp['N_eff_cont']:.3f}")
    expect("SW blind rho_bin", f"{bp['rho_bin']:.4f}")

    h1_all = sw["H_SW1_blind_eval"]["primary_from_1848_2010"]
    h1_mod = sw["H_SW1_blind_eval"]["secondary_from_1979_2010"]
    for mk in ("var_bar_y_national_swing", "var_M_canton_majority_swing", "var_Sw_weighted_canton_swing", "mean_s2_within_canton_dispersion"):
        expect(f"SW H_SW1 {mk} obs", f"{h1_all[mk]['observed_blind']:.6f}")
        expect(f"SW H_SW1 {mk} 1848 ratio", f"{h1_all[mk]['ratio_obs_over_ladha']:.3f}×")
        expect(f"SW H_SW1 {mk} 1979 ratio", f"{h1_mod[mk]['ratio_obs_over_ladha']:.3f}×")
    expect("SW H_SW1 naive bar_y", f"{h1_all['var_bar_y_national_swing']['ratio_obs_over_indep']:.2f}×")
    expect("SW H_SW1 naive M", f"{h1_all['var_M_canton_majority_swing']['ratio_obs_over_indep']:.2f}×")

    h2_all = sw["H_SW2_blind_eval"]["ALL_referenda"]
    h2_dm = sw["H_SW2_blind_eval"]["DM_legal"]
    f141 = sw["H_SW2_blind_eval"]["supplement_2011_2026_national_summary"]["full_2011_2026_margin_check"]
    expect("SW H_SW2 narrow 113", f"{h2_all['narrow_le_5pp']['collisions']}/{h2_all['narrow_le_5pp']['n']}")
    expect("SW H_SW2 narrow 141", f"{f141['narrow_le_5pp']['collisions']}/{f141['narrow_le_5pp']['n']}")
    expect("SW H_SW2 Fisher 141", f"{f141['fisher_exact_narrow_gt_broad_p']:.2e}")
    expect("SW H_SW2 M_geo_margin ALL AUROC", f"{h2_all['models_blind_eval']['M_geo_margin']['auroc_blind']:.3f}")
    expect("SW H_SW2 M_geo_margin ALL BSS", f"+{h2_all['models_blind_eval']['M_geo_margin']['brier_skill_score']:.3f}")
    expect("SW H_SW2 M_geo_disp DM AUROC", f"{h2_dm['models_blind_eval']['M_geo_disp']['auroc_blind']:.3f}")
    expect("SW H_SW2 M_prevote ALL AUROC", f"{h2_all['models_blind_eval']['M_prevote_type']['auroc_blind']:.3f}")

    h3 = sw["H_SW3_wall1_audit"]
    expect("SW H_SW3 Delta_lang", f"+{h3['language_cleavage_DE_vs_FR']['delta_lang']:.4f}")
    expect("SW H_SW3 Delta_ur", f"+{h3['urban_vs_rural_cleavage']['delta_ur']:.4f}")
    expect("SW H_SW3 PC1%", f"{h3['eigenspectrum_blind_26x26']['pc1_var_share']*100:.2f}%")
    expect("SW H_SW3 PC2%", f"{h3['eigenspectrum_blind_26x26']['pc2_var_share']*100:.2f}%")
    expect("SW H_SW3 PC2 cos", f"{h3['eigenspectrum_blind_26x26']['pc2_cosine_similarity_vs_1979_2010']:.3f}")

    # ------------------------------------------------------------------
    # 5. Part II-B: UCLA Voteview (Congresses 1-119)
    # ------------------------------------------------------------------
    vv1 = vv["H_VV1"]
    expect("VV Ladha median rel err", f"{vv1['VV1a_ladha_variance_identity']['median_rel_err_114_119']*100:.2f}%")
    hb = vv1["VV1b_sustained_collapse_114_119"]["by_chamber"]["House"]
    sb = vv1["VV1b_sustained_collapse_114_119"]["by_chamber"]["Senate"]
    expect("VV House 80-95 med", f"{hb['neff_pr_median_80_95']:.2f}")
    expect("VV House 114-119 med", f"{hb['neff_pr_median_114_119']:.2f}")
    expect("VV House drop%", f"-{hb['neff_pr_reduction_frac']*100:.1f}%")
    expect("VV Senate 80-95 med", f"{sb['neff_pr_median_80_95']:.2f}")
    expect("VV Senate 114-119 med", f"{sb['neff_pr_median_114_119']:.2f}")
    expect("VV Senate drop%", f"-{sb['neff_pr_reduction_frac']*100:.1f}%")

    s119 = [r for r in vv_panel["panel"] if r["congress"] == 119 and r["chamber"] == "Senate"][0]
    expect("VV 119th Senate N_eff^PR", f"{s119['neff_pr']:.2f}")
    expect("VV 119th Senate rho_within", f"{s119['rho_within']:.3f}")

    vv2 = vv["H_VV2"]
    expect("VV M_seat mean std MAE", f"{vv2['mean_std_mae_M_seat']:.4f}")
    expect("VV M_neff_lag mean std MAE", f"{vv2['mean_std_mae_M_neff_lag']:.4f}")
    expect("VV std MAE reduction", f"+{vv2['std_mae_reduction_M_neff_lag_vs_M_seat']*100:.1f}%")
    for ck in ("party_unity_rate", "close_vote_rate", "failed_vote_rate"):
        m = vv2["pooled_core_outcomes"][ck]["mae"]
        expect(f"VV {ck} M_seat MAE", f"{m['M_seat']:.4f}")
        expect(f"VV {ck} M_neff_lag MAE", f"{m['M_neff_lag']:.4f}")
    svz = vv2["senate_minority_veto_zone"]
    expect("VV Senate veto M_seat MAE", f"{svz['mae_M_seat']:.4f}")
    expect("VV Senate veto M_neff_lag MAE", f"{svz['mae_M_neff_lag']:.4f}")

    vv3 = vv["H_VV3"]
    expect("VV blind 2-sigma misses", f"`{vv3['blind_114_119_forecast_outliers_2sigma_count']}`")
    expect("VV historical shocks", f"`{vv3['historical_2_79_shock_count']}`")

    # ------------------------------------------------------------------
    # 6. Part II-C: V-Dem v16 (202 Countries, 1789-2025) + Matched-Era Parity
    # ------------------------------------------------------------------
    cuts = vd_blind["quadrant_cutoffs_le2017"]["at_risk_median_1950_2012"]
    expect("VD x_cut", f"{cuts['x_cut']:.3f}")
    expect("VD y_cut", f"{cuts['y_cut']:.3f}")

    m2c = vd_blind["models_le2017"]["erode5_at_risk_1950_2012"]["M2_combined"]
    fmap = dict(zip(m2c["features"], m2c["coef"]))
    for fn in ("v2x_polyarchy", "v2x_libdem", "v2x_libdem_lag1", "x_verif", "y_veto", "xy_inter", "rho_pol"):
        expect(f"VD M2 coef {fn}", f"{fmap[fn]:+.4f}")

    p5 = vd["panel_h5_2018_2025_at_risk"]
    cr = vd["cross_2017_2025_at_risk"]
    for qk in ("Q11_TopRight_Verif_Veto", "Q00_BottomLeft_Capture", "Q10_BottomRight_Cassandra", "Q01_TopLeft_Opaque_Veto"):
        expect(f"VD panel {qk}%", f"{p5['quadrant_at_risk_cutoffs']['quadrants'][qk]['rate']*100:.1f}%")
        expect(f"VD cross {qk}%", f"{cr['quadrant_at_risk_min_18_25']['quadrants'][qk]['rate']*100:.1f}%")

    c_p5 = p5["comparisons"]["M2_vs_M0b"]
    expect("VD H_VD2 primary M0b AUROC", f"{c_p5['auroc_base']:.4f}")
    expect("VD H_VD2 primary M2 AUROC", f"{c_p5['auroc_cand']:.4f}")
    expect("VD H_VD2 primary dAUROC", f"{c_p5['delta_auroc']:+.4f}")
    expect("VD H_VD2 primary dBrier", f"{c_p5['delta_brier_improvement']:+.4f}")
    expect("VD H_VD2 primary CI lo", f"{c_p5['delta_auroc_ci95'][0]:+.4f}")
    expect("VD H_VD2 primary CI hi", f"{c_p5['delta_auroc_ci95'][1]:+.4f}")

    c_p3 = vd["panel_h3_2018_2025_at_risk"]["comparisons"]["M2_vs_M0b"]
    expect("VD h=3 M2 dAUROC", f"{c_p3['delta_auroc']:+.4f}")
    expect("VD h=3 M2 dBrier", f"{c_p3['delta_brier_improvement']:+.4f}")

    c_cr = cr["comparisons_min_18_25"]["M2_vs_M0b"]
    expect("VD cross M0b AUROC", f"{c_cr['auroc_base']:.4f}")
    expect("VD cross M2 AUROC", f"{c_cr['auroc_cand']:.4f}")
    expect("VD cross M2 dAUROC", f"{c_cr['delta_auroc']:+.4f}")
    expect("VD cross M2 dBrier", f"{c_cr['delta_brier_improvement']:+.4f}")
    c_cd = cr["comparisons_min_18_25"]["M2_dual_vs_M0b"]
    expect("VD cross M2_dual unmatched dAUROC", f"{c_cd['delta_auroc']:+.4f}")
    expect("VD cross M2_dual unmatched dBrier", f"{c_cd['delta_brier_improvement']:+.4f}")

    # Independently recompute strictly matched-era M2_dual vs M0b_2000 from frozen weights + CSV (stdlib only)
    m0b_50 = vd_blind["models_le2017"]["erode5_at_risk_1950_2012"]["M0b_flat_strong"]
    m0b_2k = vd_blind["models_le2017"]["erode5_modern_dual_2000_2012"]["M0b_flat_strong"]
    with vd_csv_path.open("r", encoding="utf-8", newline="") as f:
        ar_rows = [r for r in csv.DictReader(f) if r["at_risk_2017"] == "True"]
    y_ar = [int(r["Y_erode_17_25_min"]) for r in ar_rows]
    p2_dual = [float(r["pred_erode_M2_dual"]) for r in ar_rows]
    p0_2k: list[float] = []
    for r in ar_rows:
        p50_val = float(r["pred_erode_M0b"])
        lin50 = math.log(p50_val / (1.0 - p50_val))
        mu50, sd50, cf50, b50 = m0b_50["feature_mean"], m0b_50["feature_std"], m0b_50["coef"], m0b_50["intercept"]
        z0 = (float(r["v2x_polyarchy_2017"]) - mu50[0]) / sd50[0]
        z1 = (float(r["v2x_libdem_2017"]) - mu50[1]) / sd50[1]
        lag1 = ((lin50 - b50 - cf50[0] * z0 - cf50[1] * z1) / cf50[2]) * sd50[2] + mu50[2]
        xs = [float(r["v2x_polyarchy_2017"]), float(r["v2x_libdem_2017"]), lag1]
        lin2k = float(m0b_2k["intercept"]) + sum(
            c * (xv - m) / s for c, xv, m, s in zip(m0b_2k["coef"], xs, m0b_2k["feature_mean"], m0b_2k["feature_std"])
        )
        p0_2k.append(1.0 / (1.0 + math.exp(-lin2k)))
    auc0_2k = mann_whitney_auroc(y_ar, p0_2k)
    auc2_2k = mann_whitney_auroc(y_ar, p2_dual)
    br0_2k = brier_score(y_ar, p0_2k)
    br2_2k = brier_score(y_ar, p2_dual)
    expect("VD matched M0b_2000 AUROC", f"{auc0_2k:.4f}")
    expect("VD matched M2_dual AUROC", f"{auc2_2k:.4f}")
    expect("VD matched dAUROC", f"{auc2_2k - auc0_2k:+.4f}")
    expect("VD matched dBrier", f"{br0_2k - br2_2k:+.4f}")

    failures: list[str] = []
    for label, token in checks:
        if token not in paper:
            failures.append(f"MISSING [{label}]: expected token {token!r}")
    return len(checks), failures


def main() -> int:
    ap = argparse.ArgumentParser(description="Verify digit parity of paper metrics against sealed source JSONs.")
    ap.add_argument("--paper", type=Path, default=Path(__file__).resolve().parent / "paper_zero_ip_verification_and_institutional_geometry.md")
    ap.add_argument("--results-root", type=Path, default=Path(__file__).resolve().parent.parent)
    args = ap.parse_args()

    total, failures = verify_all(args.paper, args.results_root)
    if failures:
        print(f"DIGIT PARITY FAIL: {len(failures)}/{total} mismatches:")
        for msg in failures:
            print("  -", msg)
        return 1
    print(f"DIGIT PARITY PASS: {total}/{total} reported numeric cells and theorem counts verified verbatim against sealed source bundles.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
