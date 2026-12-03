#!/usr/bin/env python3
"""
Automated programmatic digit-parity verifier for:
  paper_residual_norm_isolation_and_linear_bridges.md

Locates the sealed source JSONs via wildcard globs under --results-root (or explicit CLI flags)
and verifies that every reported table cell and headline metric across Parts I, II, and III
matches the sealed source JSONs verbatim with zero manual transcription discrepancies.
"""
from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path
from typing import Any


def find_single_json(root: Path, pattern: str) -> Path:
    matches = sorted(root.rglob(pattern))
    if not matches:
        raise FileNotFoundError(f"No JSON matching '{pattern}' under {root}")
    return matches[-1]


def fmt_sci(x: float, prec: int = 2) -> str:
    if x == 0.0:
        return f"0.{'0' * prec}e+00"
    return f"{x:.{prec}e}"


def verify_all(paper_path: Path, results_root: Path) -> tuple[int, list[str]]:
    paper = paper_path.read_text(encoding="utf-8")

    s2 = json.loads(find_single_json(results_root, "h_s2_contractive_results_*.json").read_text(encoding="utf-8"))
    s3 = json.loads(find_single_json(results_root, "h_s3_coactive_results_*.json").read_text(encoding="utf-8"))
    s4a = json.loads(find_single_json(results_root, "h_s4a_causal_intervention_*.json").read_text(encoding="utf-8"))
    s4b = json.loads(find_single_json(results_root, "h_s4_cross_family_results_*.json").read_text(encoding="utf-8"))
    l12 = json.loads(find_single_json(results_root, "h_l1_l2_blind_results_*.json").read_text(encoding="utf-8"))
    lpred = json.loads(find_single_json(results_root, "BLIND_PREDICTION_L2_RMS_*.json").read_text(encoding="utf-8"))
    h19 = json.loads(find_single_json(results_root, "hilbnet_holonomy_results_*.json").read_text(encoding="utf-8"))

    checks: list[tuple[str, str]] = []

    def expect(label: str, token: str):
        checks.append((label, token))

    # ------------------------------------------------------------------
    # Part I — H_S2: Contractive sweep, genuine IEEE probe, held-out boundary shifts
    # ------------------------------------------------------------------
    p2 = s2["primary_contractive_sweep_tau_y_0p05"]
    sens2 = s2["sensitivity_contractive_sweep_tau_y_0p20"]
    expect("H_S2 max ||S||_2 primary", f"{p2['max_norm2_S_all_points']:.6f}")
    expect("H_S2 max ||S||_2 sens", f"{sens2['max_norm2_S_all_points']:.6f}")
    expect("H_S2 ||R_raw||_2", f"{p2['norm2_R_raw']:.4f}")
    expect("H_S2 BF16 slope", f"{p2['bf16_rotated_loglog_slope_eps_le_3e2']:.4f}")
    expect("H_S2 BF16 R^2", f"{p2['log10_slopes_vs_eps_le_3e2_by_dtype']['BF16']['r2']:.6f}")
    expect("H_S2 FP16 slope", f"{p2['log10_slopes_vs_eps_le_3e2_by_dtype']['FP16']['slope']:.4f}")
    expect("H_S2 FP32 slope", f"{p2['log10_slopes_vs_eps_le_3e2_by_dtype']['FP32']['slope']:.4f}")
    expect("H_S2 FP64 slope", f"{p2['log10_slopes_vs_eps_le_3e2_by_dtype']['FP64']['slope']:.4f}")

    # Verify every printed eps row in §1.2 table
    printed_eps = {5e-1, 1e-1, 3e-2, 1e-2, 1e-3, 1e-4, 1e-5}
    for row in p2["rows"]:
        if row["eps"] in printed_eps:
            e_tag = f"{row['eps']:.0e}"
            expect(f"H_S2 row {e_tag} ||S||_2", f"{row['norm2_S']:.6f}")
            expect(f"H_S2 row {e_tag} Can BF16", fmt_sci(row["dtypes_canonical_sparse"]["BF16"]["max_rel_fro_err_vs_mpmath_W"], 2))
            expect(f"H_S2 row {e_tag} Rot FP64", fmt_sci(row["dtypes_dense_rotated"]["FP64"]["max_rel_fro_err_vs_mpmath_W"], 2))
            expect(f"H_S2 row {e_tag} Rot FP32", fmt_sci(row["dtypes_dense_rotated"]["FP32"]["max_rel_fro_err_vs_mpmath_W"], 2))
            expect(f"H_S2 row {e_tag} Rot FP16", fmt_sci(row["dtypes_dense_rotated"]["FP16"]["max_rel_fro_err_vs_mpmath_W"], 2))
            expect(f"H_S2 row {e_tag} Rot BF16", fmt_sci(row["dtypes_dense_rotated"]["BF16"]["max_rel_fro_err_vs_mpmath_W"], 2))

    tv = p2["two_variable_theta_u_over_eps2_analysis"]
    o1 = tv["o1_background_isolated_probe"]
    hb = o1["held_out_precision_boundary_shift_check"]
    expect("H_S2 O(1) BF16/FP16", f"{o1['mean_ratio_BF16_over_FP16']:.4f}×")
    expect("H_S2 O(1) FP16/FP32", f"{o1['mean_ratio_FP16_over_FP32']:.2f}×")
    expect("H_S2 O(1) slope_u", f"+{o1['mean_log10_slope_vs_u']:.4f}")
    expect("H_S2 C_fit", f"{hb['C_fit_BF16']:.6f}")
    expect("H_S2 BF16 eps_crit obs", f"{hb['BF16']['eps_crit_obs_bisected']:.6f}")
    expect("H_S2 FP16 eps_crit obs", f"{hb['FP16_held_out']['eps_crit_obs_bisected']:.6f}")
    expect("H_S2 FP16 shift", f"{hb['FP16_held_out']['observed_shift_factor_BF16_over_FP16']:.4f}×")
    expect("H_S2 FP32 eps_crit obs", f"{hb['FP32_held_out']['eps_crit_obs_bisected']:.8f}")
    expect("H_S2 FP32 shift", f"{hb['FP32_held_out']['observed_shift_factor_BF16_over_FP32']:.2f}×")
    expect("H_S2 multi-regime W_+- mean slope_u", f"{tv['mean_W_log10_slope_vs_u']:.4f}")
    expect("H_S2 S^(d+1) BF16/FP16", f"{tv['mean_Sd1_BF16_over_FP16']:.3f}×")

    # ------------------------------------------------------------------
    # Part I — H_S3: Co-active Qwen3.5-0.8B & 4B + LMSYS interleaved timing
    # ------------------------------------------------------------------
    for mkey in ("qwen35_08b", "qwen35_4b"):
        mo = s3["models"][mkey]
        expect(f"H_S3 {mkey} extra KiB", f"+{mo['extra_rmsnorm_bytes']['kib_2L_plus_1_bf16']:.3f} KiB")
        for dt in ("FP32", "BF16"):
            tm = mo["dtypes"][dt]["lmsys_timing"]
            expect(f"H_S3 {mkey} {dt} stock med", f"{tm['stock_unmodified']['median_ms']:.1f} ms")
            expect(f"H_S3 {mkey} {dt} sep med", f"{tm['separate_per_slot_repair']['median_ms']:.1f} ms")
            expect(f"H_S3 {mkey} {dt} paired ov", f"{tm['paired_overhead_median_pct']:+.2f}%")
            expect(f"H_S3 {mkey} {dt} RFL single", f"{tm['repeat_first_last']['single_run_drift_pct']:.2f}%")
            expect(f"H_S3 {mkey} {dt} RFL 3blk", f"{tm['repeat_first_last']['block3_drift_pct']:.2f}%")
            for mn in ("shared_rmsnorm_coactive", "ballast_2048_coactive"):
                wm = mo["dtypes"][dt]["modes"][mn]["waking_metrics"]
                expect(f"H_S3 {mkey} {dt} {mn} KLD", fmt_sci(wm["mean_kld"], 3))

    # ------------------------------------------------------------------
    # Part I — H_S4a & H_S4b
    # ------------------------------------------------------------------
    r_bus = s4a["H_S4a"]["regimes"]["ram_bus_voltage_stream"]
    r_raw = s4a["H_S4a"]["regimes"]["raw_layer0_hidden_stream"]
    expect("H_S4a bus FP32 slope", f"{r_bus['FP32']['log10_slope']:.4f}")
    expect("H_S4a bus FP32 R2", f"{r_bus['FP32']['r2']:.6f}")
    expect("H_S4a bus BF16 slope", f"{r_bus['BF16']['log10_slope']:.4f}")
    expect("H_S4a bus BF16 R2", f"{r_bus['BF16']['r2']:.6f}")
    expect("H_S4a raw FP32 slope", f"{r_raw['FP32']['log10_slope']:.4f}")
    expect("H_S4a raw BF16 slope", f"{r_raw['BF16']['log10_slope']:.4f}")

    sc4b = s4b["H_S4b_blind_scorecard"]
    expect("H_S4b A_stat med", f"{sc4b['A_stat_pred_over_obs_median']:.3f}×")
    expect("H_S4b A_stat min", f"{sc4b['A_stat_pred_over_obs_range'][0]:.3f}×")
    expect("H_S4b A_stat max", f"{sc4b['A_stat_pred_over_obs_range'][1]:.3f}×")
    expect("H_S4b v_inf med", f"{sc4b['v_inf_pred_over_obs_median']:.3f}×")

    # ------------------------------------------------------------------
    # Part II — H_L1 & H_L2: Fresh Blind L2 RMS & 3-Norm Repair
    # ------------------------------------------------------------------
    for dt in ("FP32", "BF16"):
        p1f = lpred["predictors"]["P1_L2_rms_fixed_effects"][dt]
        p3f = lpred["predictors"]["P3_horizon_matched_L_inf_fixed_effects"][dt]
        expect(f"Part II P1 {dt} K", f"{p1f['K']:.6f}")
        expect(f"Part II P1 {dt} gamma", f"{p1f['gamma']:.6f}")
        expect(f"Part II P3 {dt} K", f"{p3f['K']:.6f}")
        expect(f"Part II P3 {dt} gamma", f"{p3f['gamma']:.6f}")

    sram = l12["H_L1_blind_scorecard_ram_bus"]
    p2_key = next(k for k in sram if k.startswith("P2_legacy_") and k.endswith("_L_inf"))
    expect("H_L1 P1 tight", sram["P1_L2_rms"]["tight_1p5x_hits"])
    expect("H_L1 P1 GME", f"{sram['P1_L2_rms']['geom_mean_factor_error']:.3f}×")
    expect("H_L1 P1 max err", f"{sram['P1_L2_rms']['max_factor_error']:.3f}×")
    expect("H_L1 P1 med", f"{sram['P1_L2_rms']['pred_over_obs_median']:.3f}×")
    expect("H_L1 P2 GME", f"{sram[p2_key]['geom_mean_factor_error']:.3f}×")
    expect("H_L1 P2 max err", f"{sram[p2_key]['max_factor_error']:.3f}×")
    expect("H_L1 P3 tight", sram["P3_matched_L_inf"]["tight_1p5x_hits"])
    expect("H_L1 P3 GME", f"{sram['P3_matched_L_inf']['geom_mean_factor_error']:.3f}×")
    expect("H_L1 P3 max err", f"{sram['P3_matched_L_inf']['max_factor_error']:.3f}×")
    expect("H_L1 P1 beats P2", sram["P1_beats_P2_str"])
    expect("H_L1 P1 beats P3", sram["P1_beats_P3_str"])
    expect("H_L1 P1_safe", sram["P1_safe_0p5x_floor_safe_str"])

    # Verify all 12 blind H_L1 cells + all 3 families H_L2 cells verbatim
    for fk in ("tinyllama_1p1b_chat", "olmo2_0425_1b", "pythia_1p4b"):
        fm = l12["unseen_families"][fk]
        expect(f"H_L2 {fk} extra KiB", f"+{fm['extra_norm_bytes']['kib_2L_plus_1_bf16']:.3f} KiB")
        for dt in ("FP32", "BF16"):
            for ts in ("64", "128"):
                c = fm["h_l1_ram_bus_cells"][dt][ts]
                expect(f"H_L1 {fk} {dt} T={ts} tc", f"{c['tau_crit_exact']:.6f}")
                expect(f"H_L1 {fk} {dt} T={ts} P1", f"{c['P1_L2_rms']['pred_over_obs_ratio']:.3f}×")
                expect(f"H_L1 {fk} {dt} T={ts} P2", f"{c[p2_key]['pred_over_obs_ratio']:.3f}×")
                expect(f"H_L1 {fk} {dt} T={ts} P3", f"{c['P3_matched_L_inf']['pred_over_obs_ratio']:.3f}×")
                expect(f"H_L1 {fk} {dt} T={ts} floor", f"{c['P1_safe_0p5x_floor']['floor_over_obs_ratio']:.3f}×")
            sh_k = fm["h_l2_coactive_audit"][dt]["shared_norm_coactive"]["waking_metrics"]["mean_kld"]
            bal_k = fm["h_l2_coactive_audit"][dt]["ballast_2048_coactive"]["waking_metrics"]["mean_kld"]
            mut_k = fm["h_l2_coactive_audit"][dt]["ballast_2048_mutex"]["waking_metrics"]["mean_kld"]
            expect(f"H_L2 {fk} {dt} shared KLD", f"{sh_k:.3f}")
            expect(f"H_L2 {fk} {dt} ballast KLD", f"{bal_k:.3f}")
            expect(f"H_L2 {fk} {dt} mutex KLD", fmt_sci(mut_k, 3))

    h2c = l12["H_L2_gates"]["H_L2c_layernorm_mutex_fp32_kld"]
    expect("H_L2c ratio", f"{h2c['pythia_over_max_rmsnorm_ratio']:.1f}×")

    # 6-family span (FP32 T=64)
    cal08_64 = s4b["qwen35_08b_calibration"]["FP32"]["per_T_08b"]["64"]
    smol_64 = s4b["unseen_families"]["smollm2_1p7b_instruct"]["gdn_blind_cells"]["FP32"]["64"]
    gran_64 = s4b["unseen_families"]["granite_4_0_h_micro"]["gdn_blind_cells"]["FP32"]["64"]
    rms6 = [
        cal08_64["tau_crit_exact"] * cal08_64["v_rms"],
        smol_64["tau_crit_exact"] * smol_64["v_rms"],
        gran_64["tau_crit_exact"] * gran_64["v_rms"],
        l12["unseen_families"]["tinyllama_1p1b_chat"]["h_l1_ram_bus_cells"]["FP32"]["64"]["tau_tilde_rms"],
        l12["unseen_families"]["olmo2_0425_1b"]["h_l1_ram_bus_cells"]["FP32"]["64"]["tau_tilde_rms"],
        l12["unseen_families"]["pythia_1p4b"]["h_l1_ram_bus_cells"]["FP32"]["64"]["tau_tilde_rms"],
    ]
    a6 = [
        cal08_64["tau_crit_exact"] * cal08_64["A_stat"],
        smol_64["tau_crit_exact"] * smol_64["A_stat"],
        gran_64["tau_crit_exact"] * gran_64["A_stat"],
        l12["unseen_families"]["tinyllama_1p1b_chat"]["h_l1_ram_bus_cells"]["FP32"]["64"]["tau_tilde_A_stat"],
        l12["unseen_families"]["olmo2_0425_1b"]["h_l1_ram_bus_cells"]["FP32"]["64"]["tau_tilde_A_stat"],
        l12["unseen_families"]["pythia_1p4b"]["h_l1_ram_bus_cells"]["FP32"]["64"]["tau_tilde_A_stat"],
    ]
    expect("6-family L2 RMS span", f"{max(rms6)/min(rms6):.2f}×")
    expect("6-family L_inf span", f"{max(a6)/min(a6):.2f}×")

    # ------------------------------------------------------------------
    # Part III — H_H2, H_H3, H_H4 (17 LLMs)
    # ------------------------------------------------------------------
    for rk in ("r=32", "r=64", "r=128"):
        rr = h19["H_H2"]["by_rank"][rk]
        expect(f"H_H2 {rk} all med", f"{rr['holonomy_all']['median']:.4f}")
        expect(f"H_H2 {rk} within med", f"{rr['within_family_hol']['median']:.4f}")
        expect(f"H_H2 {rk} cross med", f"{rr['cross_family_hol']['median']:.4f}")
        expect(f"H_H2 {rk} fixed noise", f"{rr['control_a_noise_floor']['n960_fixed_3edge_equiv_median']:.4f}")
        expect(f"H_H2 {rk} full noise", f"{rr['control_a_noise_floor']['n960_full_3edge_equiv_median']:.4f}")
        expect(f"H_H2 {rk} ratio", f"{rr['control_a_noise_floor']['ratio_cross_over_n960_full_3edge']:.2f}×")
        expect(f"H_H2 {rk} excess-MSE r", f"{rr['control_b_two_hop_correlation']['pearson_r_hol_vs_twohop_excess_mse']:.3f}")

    for rk in ("r=16", "r=32", "r=64", "r=128"):
        r3 = h19["H_H3"]["by_rank"][rk]
        expect(f"H_H3 {rk} fixed beta", f"{r3['fixed_basis_slope_beta']['beta']:.3f}")

    for rk in ("r=64", "r=128"):
        r4 = h19["H_H4"]["by_rank"][rk]
        ta = r4["task_a_retrieval"]
        for mname in ("M2_Flat_Global_Hub", "M1_Pairwise_Procrustes", "M3_HilbNet_Sheaf_Filter", "M4_Local_MultiChart"):
            expect(f"H_H4 {rk} {mname} all top1", f"{ta[mname]['all_pairs']['top1_mean']*100:.2f}%")
            expect(f"H_H4 {rk} {mname} all cos", f"{ta[mname]['all_pairs']['cosine_mean']:.4f}")
        tc = r4["task_a_contrasts"]
        expect(f"H_H4 {rk} M3-M2 pp", f"+{tc['M3_minus_M2_all']['mean_diff']*100:.2f} pp")
        expect(f"H_H4 {rk} M4-M2 pp", f"+{tc['M4_minus_M2_all']['mean_diff']*100:.2f} pp")

        # Task B in-dist 12-target cohort & domain-shift all-16
        agg_in = r4["task_b_qmd_indist"]["aggregate"]
        k12 = next(k for k in agg_in if k.endswith("_12"))
        for mname in ("M2_Flat_Global_Hub", "M1_Pairwise_Procrustes", "M3_HilbNet_Sheaf_Filter", "M4_Local_MultiChart"):
            expect(f"H_H4 {rk} TaskB indist {mname} AUROC", f"{agg_in[k12][mname]['auroc_mean']:.4f}")
            expect(f"H_H4 {rk} TaskB indist {mname} F1", f"{agg_in[k12][mname]['f1_mean']:.4f}")
        agg_ds = r4["task_b_qmd_domain_shift"]["aggregate"]["all_16_foreign"]
        for mname in ("M2_Flat_Global_Hub", "M1_Pairwise_Procrustes", "M3_HilbNet_Sheaf_Filter", "M4_Local_MultiChart"):
            expect(f"H_H4 {rk} TaskB domshift {mname} AUROC", f"{agg_ds[mname]['auroc_mean']:.4f}")
            expect(f"H_H4 {rk} TaskB domshift {mname} F1", f"{agg_ds[mname]['f1_mean']:.4f}")

    # Sensitivity checks
    m15 = h19["sensitivity_checks"]["m15_uniform_no_pos0_r64"]
    expect("H_H2 M=15 h_cross", f"{m15['cross_median']:.4f}")
    expect("H_H2 M=15 r", f"{m15['gate_H_H2']['pearson_r_excess_mse_r64']:.3f}")
    ergo = h19["sensitivity_checks"]["ergo_1t_sink_verification"]
    expect("Ergo kappa_1", f"{ergo['last_token_uncentered_kappa1_tr']:.4f}")
    expect("Ergo raw CKA", f"{ergo['raw_last_token_to_qwen35_35b']['cka_tr']:.4f}")
    expect("Ergo deflated CKA", f"{ergo['deflated_rank1_last_token_to_qwen35_35b']['cka_tr']:.4f}")
    expect("Ergo no_pos0 CKA", f"{ergo['no_pos0_mean_pool_to_qwen35_35b']['cka_tr']:.4f}")

    missing: list[str] = []
    for label, tok in checks:
        if tok not in paper:
            missing.append(f"{label}: expected '{tok}'")
    return len(checks), missing


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--paper", type=Path, default=Path(__file__).resolve().parent / "paper_residual_norm_isolation_and_linear_bridges.md")
    ap.add_argument("--results-root", type=Path, required=True, help="Root directory containing the sealed source JSONs")
    args = ap.parse_args()

    total, missing = verify_all(args.paper, args.results_root)
    if missing:
        print(f"DIGIT PARITY FAIL: {len(missing)}/{total} checks missed:")
        for m in missing:
            print("  -", m)
        sys.exit(1)
    print(f"DIGIT PARITY PASS: {total}/{total} reported numeric cells verified verbatim against sealed JSONs.")


if __name__ == "__main__":
    main()
