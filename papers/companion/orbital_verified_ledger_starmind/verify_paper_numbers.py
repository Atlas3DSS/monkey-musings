#!/usr/bin/env python3
"""
Automated programmatic digit-parity verifier for:
  paper_orbital_verified_ledger_starmind.md

Uses Python standard library only. Locates the four sealed stage JSON files via
wildcard globs under --results-root and verifies that every reported table cell,
headline metric, radiation/thermal constant, ISL crossover, and Lean 4.36.0
declaration count matches the sealed source artifacts verbatim.
"""
from __future__ import annotations

import argparse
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


def verify_all(paper_path: Path, results_root: Path) -> tuple[int, list[str]]:
    paper = paper_path.read_text(encoding="utf-8")
    pkg_dir = paper_path.parent

    s1 = json.loads(find_single(results_root, "stage1_orbital_conjunction_results_*.json").read_text(encoding="utf-8"))
    s2 = json.loads(find_single(results_root, "stage2_radiation_thermal_results_*.json").read_text(encoding="utf-8"))
    s3 = json.loads(find_single(results_root, "stage3_isl_rollups_results_*.json").read_text(encoding="utf-8"))
    s4 = json.loads(find_single(results_root, "orbital_phase_verification_*.json").read_text(encoding="utf-8"))

    checks: list[tuple[str, str]] = []

    def expect(label: str, token: str) -> None:
        checks.append((label, token))

    # ------------------------------------------------------------------
    # 0. Standalone Lean 4.36.0 declaration & theorem counts
    # ------------------------------------------------------------------
    lean_dir = pkg_dir / "lean4" / "orbital_verified_ledger"
    check_txt = (lean_dir / "CheckAxioms.lean").read_text(encoding="utf-8")
    lean_txt = (lean_dir / "OrbitalVerifiedLedger.lean").read_text(encoding="utf-8")
    n_decls = len(re.findall(r"^#print axioms ", check_txt, re.M))
    n_thms = len(re.findall(r"^theorem ", lean_txt, re.M))
    assert n_thms == s4["lean4"]["public_theorems"] == 23, f"Expected 23 theorems, got {n_thms}"
    assert n_decls == s4["lean4"]["declarations_checked"] == 49, f"Expected 49 decls, got {n_decls}"
    expect("Lean public theorems", f"`{n_thms}`")
    expect("Lean audited declarations", f"`{n_decls}/{n_decls}`")
    expect("Lean source lines", f"`{len(lean_txt.splitlines()):,}`")

    # ------------------------------------------------------------------
    # 1. Stage 1 — 3D HCW Orbital Conjunction, Blackouts & Wall #2
    # ------------------------------------------------------------------
    expect("S1 total episodes", f"`{s1['total_episodes']:,}`")
    v1 = s1["verdicts"]
    expect("S1 Arm 2 nominal collisions", f"`{v1['H_SM1a']['arm2_nominal_actuator_collision_episodes']}/{v1['H_SM1a']['arm2_nominal_actuator_episodes']}`")
    expect("S1 Arm 0 stressed", f"`{v1['H_SM1a']['arm0_stressed_collision_episodes']}`")

    sa = s1["sweeps"]["sweep_a_scaling"]
    for n_val in (8, 16, 32, 64):
        for arm_key in ("arm0_mpc", "arm1_coupled", "arm2_ledger"):
            row = sa[f"N={n_val}|{arm_key}"]
            expect(f"S1 N={n_val} {arm_key} coll_eps", f"`{row['collision_episodes']}/{row['episodes']}`")
            expect(f"S1 N={n_val} {arm_key} pairs", f"`{row['total_collided_pairs']:,}`")
            expect(f"S1 N={n_val} {arm_key} sep", f"`{row['min_separation_worst_m']:.2f}`")
            expect(f"S1 N={n_val} {arm_key} tasks", f"`{row['tasks_mean']:.1f} ± {row['tasks_std']:.1f}`")
            expect(f"S1 N={n_val} {arm_key} wire", f"`{row['bytes_wire_kb_mean']:,.1f} KiB`")
            expect(f"S1 N={n_val} {arm_key} dv", f"`{row['mean_dv_m_s']:.2f}`")
        bw = v1["H_SM1b"]["bandwidth_compression_arm1_over_arm2"][f"N={n_val}"]
        tp = v1["H_SM1c"]["blackout_free_throughput_pct_arm2_over_arm1"][f"N={n_val}"]
        expect(f"S1 N={n_val} BW ratio", f"`{int(round(bw)):,}×`")
        expect(f"S1 N={n_val} throughput%", f"`{tp:.1f}%`")

    # Stage 1 Sweeps B, C, E1, E2, D1, D2
    sb70 = s1["sweeps"]["sweep_b_blackout"]["N=64|loss=70%|arm2_ledger"]
    expect("S1 B70 min sep", f"{sb70['min_separation_worst_m']:.2f}")
    expect("S1 B70 tasks", f"{sb70['tasks_mean']:.1f}")
    expect("S1 B70 wire", f"`{sb70['bytes_wire_kb_mean']:.1f} KiB`")

    sc1 = s1["sweeps"]["sweep_c_hallucination"]["N=64|rho=1.0|arm2_ledger"]
    expect("S1 C rho=1.0 min sep", f"{sc1['min_separation_worst_m']:.2f} m")
    expect("S1 C rho=1.0 tasks", f"{sc1['tasks_mean']:.1f}")
    expect("S1 C rho=1.0 hall rej", f"`{sc1['receipts_rejected_hallucination_total']:,}`")

    se2_a2 = s1["sweeps"]["sweep_e2_ai1_scale"]["ai1_50pct_bo|arm2_ledger"]
    expect("S1 E2 AI1 min sep", f"{se2_a2['min_separation_worst_m']:.2f} m")
    expect("S1 E2 AI1 tasks", f"{se2_a2['tasks_mean']:.1f}")

    # Wall #2 thresholds from H_SM1d
    d1_crit = v1["H_SM1d"]["delta_crit_imu_bias_m_astrobee_bay"]
    d2_crit = v1["H_SM1d"]["a_crit_stuck_thruster_m_s2_astrobee_bay"]
    e2_crit = v1["H_SM1d"]["delta_crit_cdm_bias_m_ai1_75m"]
    expect("S1 Wall2 IMU crit", f"{d1_crit:.2f} m")
    expect("S1 Wall2 stuck crit", f"{d2_crit:.3f} m/s²")
    expect("S1 Wall2 CDM crit", f"{e2_crit:.1f} m")

    # ------------------------------------------------------------------
    # 2. Stage 2 — LEO Radiation SEU & Radiator Compute Efficiency
    # ------------------------------------------------------------------
    teq = s2["orbital_thermal_radiation_envelope"]["thermal_equilibrium"]
    expect("S2 2-sided 175kW K", f"{teq['two_sided_320m2']['avg_175kw_T_rad_K']:.2f} K")
    expect("S2 2-sided 175kW C", f"{teq['two_sided_320m2']['avg_175kw_T_rad_C']:.2f} °C")
    expect("S2 2-sided 250kW K", f"{teq['two_sided_320m2']['peak_250kw_T_rad_K']:.2f} K")
    expect("S2 1-sided 175kW K", f"{teq['one_sided_160m2']['avg_175kw_T_rad_K']:.2f} K")
    expect("S2 1-sided 250kW K", f"{teq['one_sided_160m2']['peak_250kw_T_rad_K']:.2f} K")

    h2a = s2["H_SM2a"]
    expect("S2 H_SM2a min vs Stock", f"{h2a['prereg_single_stream_summary']['min_gain_adapt_vs_unckpt']:.2f}×")
    expect("S2 H_SM2a min vs TMR", f"{h2a['prereg_single_stream_summary']['min_gain_adapt_vs_tmr']:.2f}×")

    for row in h2a["sweeps"]["T_1024"]:
        r_tag = f"{row['r_sdc_per_tok_hr']:.0e}"
        expect(f"S2 T1024 {r_tag} Arm0", f"`{row['Arm0_Stock_Unckpt']['verified_tasks_per_kwh']:.3f}`")
        expect(f"S2 T1024 {r_tag} Arm1", f"`{row['Arm1_Stock_TMR_3x']['verified_tasks_per_kwh']:.3f}`")
        expect(f"S2 T1024 {r_tag} Arm2 kWh", f"`{row['Arm2_CM50_SNARK_Adapt']['verified_tasks_per_kwh']:.3f}`")
        expect(f"S2 T1024 {r_tag} Arm2 m2", f"`{row['Arm2_CM50_SNARK_Adapt']['verified_tasks_per_m2_hr']:.3f}`")
        if row["r_sdc_per_tok_hr"] >= 0.1:
            expect("S2 T1024 1e-1 vs Stock", f"`{row['gain_adapt_vs_unckpt']:,.1f}×`")
            expect("S2 T1024 1e-1 vs TMR exact", f"`{row['gain_adapt_vs_tmr']:,.1f}×`")
        else:
            expect(f"S2 T1024 {r_tag} vs Stock", f"`{row['gain_adapt_vs_unckpt']:.2f}×`")
            expect(f"S2 T1024 {r_tag} vs TMR", f"`{row['gain_adapt_vs_tmr']:.2f}×`")

    for row in h2a["sweeps"]["T_4096"]:
        r_tag = f"{row['r_sdc_per_tok_hr']:.0e}"
        expect(f"S2 T4096 {r_tag} Arm0", f"`{row['Arm0_Stock_Unckpt']['verified_tasks_per_kwh']:.3f}`")
        expect(f"S2 T4096 {r_tag} Arm2 kWh", f"`{row['Arm2_CM50_SNARK_Adapt']['verified_tasks_per_kwh']:.3f}`")
        expect(f"S2 T4096 {r_tag} Arm2 m2", f"`{row['Arm2_CM50_SNARK_Adapt']['verified_tasks_per_m2_hr']:.3f}`")

    # Batch-matched null & H_SM2b & H_SM2c
    b_rows = h2a["batch_matched_sensitivity_T1024"]["rows"]
    b_gains = [r["gain_adapt_vs_unckpt"] for r in b_rows]
    expect("S2 batch min gain", f"{min(b_gains):.2f}×")
    expect("S2 batch max gain", f"{max(b_gains):.2f}×")

    h2b = s2["H_SM2b"]
    expect("S2 H_SM2b detected", f"`{h2b['total_detected']:,}/{h2b['n_injected_flips']:,}`")
    expect("S2 H_SM2b det rate", f"`{h2b['detection_rate']*100:.2f}%`")

    h2c = s2["H_SM2c"]
    exp_f = h2c["by_fp16_bit_field"]["exponent_bits_10_14"]
    expect("S2 H_SM2c exp top1%", f"{exp_f['top1_flip']/exp_f['count']*100:.2f}%")
    expect("S2 H_SM2c exp KLD%", f"{exp_f['kld_gt_thresh']/exp_f['count']*100:.2f}%")
    st = h2c["sticky_weight_poison_100_task_window"]
    expect("S2 sticky snark prose", f"`{st['snark_only_no_ecc_no_scrub_prose']['mean_poisoned_tasks_pct']:.2f}%`")
    expect("S2 sticky snark code", f"`{st['snark_only_no_ecc_no_scrub_code']['mean_poisoned_tasks_pct']:.2f}%`")
    expect("S2 sticky scrub prose", f"`{st['snark_plus_sha256_scrub_no_ecc_prose']['mean_poisoned_tasks_pct']:.2f}%`")
    expect("S2 sticky ecc+scrub prose", f"`{st['hw_ecc_plus_snark_plus_scrub_prose']['mean_poisoned_tasks_pct']:.4f}%`")

    # ------------------------------------------------------------------
    # 3. Stage 3 — Optical Laser ISL Churn & Multi-Satellite Rollups
    # ------------------------------------------------------------------
    cr3 = s3["cryptographic_receipt_audit"]
    expect("S3 verify med us", f"`{cr3['host_verify_us_median']:.3f} µs`")
    expect("S3 adv rejected", f"`{cr3['adversarial_attacks_rejected']}/{cr3['adversarial_attacks_total']}`")

    c6 = s3["constellations"]["starmind_6shell_walker_delta"]
    cg = s3["constellations"]["live_gp_subset"]
    expect("S3 6shell gw blackout%", f"`{c6['ground_gateway_contacts']['sat_fraction_in_gateway_blackout_pct']:.2f}%`")
    expect("S3 6shell gw median", f"`{c6['ground_gateway_contacts']['inter_pass_blackout_s']['median']:,.1f} s`")
    expect("S3 live gw blackout%", f"`{cg['ground_gateway_contacts']['sat_fraction_in_gateway_blackout_pct']:.2f}%`")
    expect("S3 live gw median", f"`{cg['ground_gateway_contacts']['inter_pass_blackout_s']['median']:,.1f} s`")

    w6 = c6["workflow_evaluation"]
    wg = cg["workflow_evaluation"]
    expect("S3 6shell raw comp%", f"`{w6['arm_a_raw_kv']['workflow_completion_pct']:.2f}%`")
    expect("S3 6shell rec comp%", f"`{w6['arm_b_monkeysnark_receipt_only']['workflow_completion_pct']:.2f}%`")
    expect("S3 6shell CR meas", f"`{w6['H_SM3a_gate']['measured_per_hop_isl_compression_x']:,.1f}×`")
    expect("S3 6shell CR nom", f"`{w6['H_SM3a_gate']['nominal_payload_compression_x']:,.1f}×`")
    expect("S3 6shell ephem-blind rec%", f"`{w6['ablation_ephemeris_blind']['arm_b_monkeysnark_receipt_only']['workflow_completion_pct']:.2f}%`")
    expect("S3 live raw comp%", f"`{wg['arm_a_raw_kv']['workflow_completion_pct']:.2f}%`")
    expect("S3 live rec comp%", f"`{wg['arm_b_monkeysnark_receipt_only']['workflow_completion_pct']:.2f}%`")
    expect("S3 live CR meas", f"`{wg['H_SM3a_gate']['measured_per_hop_isl_compression_x']:,.1f}×`")
    expect("S3 6shell inf-term rec p95 ms", f"`{w6['ablation_infinite_terminals']['arm_b_monkeysnark_receipt_only']['hop_latency_s_p95']*1000:.1f} ms`")
    expect("S3 live inf-term rec wire KB", f"`{wg['ablation_infinite_terminals']['arm_b_monkeysnark_receipt_only']['total_wire_bytes']/1000:.1f} KB`")

    # Stage 3 H_SM3b reopen crossovers + exact decimal archive parity recomputation
    br13 = w6["H_SM3b_reopen_latency_wall"]["branch_kv_13mb"]
    ar89 = w6["H_SM3b_reopen_latency_wall"]["archive_kv_89mb"]
    expect("S3 13MB 95sla SF", f"`{br13['store_and_forward_95sla_wall']['interpolated_p_reopen_95sla_star']*100:.3f}%`")
    expect("S3 13MB 95sla pipe", f"`{br13['pipelined_95sla_wall']['interpolated_p_reopen_95sla_star']*100:.2f}%`")
    expect("S3 13MB p100x h3", f"`{br13['analytical_crossovers']['p_reopen_100x_compression_h3']*100:.3f}%`")
    expect("S3 13MB parity h3", f"`{br13['analytical_crossovers']['p_reopen_1x_traffic_parity_h3']*100:.2f}%`")
    expect("S3 89MiB p100x h3", f"`{ar89['analytical_crossovers']['p_reopen_100x_compression_h3']*100:.4f}%`")
    expect("S3 89MiB parity h3", f"`{ar89['analytical_crossovers']['p_reopen_1x_traffic_parity_h3']*100:.2f}%`")

    # Exact decimal archive sensitivity (89,309,184 B vs 13,058,048 B, B_rec = 200 B, h_back = 3)
    b_raw = br13["reopen_payload_bytes"]
    b_arch_exact = 89_309_184
    p_parity_exact = (b_raw - 200) / (3 * b_arch_exact)
    expect("S3 exact decimal archive parity", f"`{p_parity_exact*100:.2f}%`")

    # ------------------------------------------------------------------
    # 4. Stage 4 — Formal Verification Checks & Two-Sided Thermal Bounds
    # ------------------------------------------------------------------
    expect("S4 total checks", f"`{s4['summary']['total_checks']:,}`")
    expect("S4 max float err", f"`{s4['t_sm4']['thermal_max_float_err']:.3e}`")
    win = s4["t_sm4"]["audited_2x_window_M16_c050_crb105"]
    expect("S4 q_low 2x", f"{win['q_low_dense_2x']:.6f}")
    expect("S4 q_high 2x", f"{win['q_high_tmr_2x_float']:.2f}")
    expect("S4 q=0 ratio dense", f"{win['witness_q0_ratio_vs_dense']:.3f}×")
    expect("S4 q=0.01 dense", f"`{win['witness_q001_ratio_vs_dense']:.3f}×`")
    expect("S4 q=0.01 TMR", f"`{win['witness_q001_ratio_vs_tmr']:.3f}×`")
    expect("S4 q=0.70 TMR", f"`{win['witness_q070_ratio_vs_tmr']:.3f}×`")
    # Exact 1x TMR overtake: q = 1 - (1/2 * 21/20) / 3 = 33/40 = 0.825
    q_1x = 1.0 - (0.5 * 1.05) / 3.0
    expect("S4 literal 1x TMR overtake", f"{q_1x:.3f}")
    rc = s4["t_sm4"]["reopen_ceilings_200B_13_06MB"]
    expect("S4 p_reopen 100x exact", rc["p_reopen_100x_exact"])
    expect("S4 p_reopen 100x%", f"{rc['p_reopen_100x_float']*100:.4f}%")
    expect("S4 p_reopen sat 1MB%", f"{rc['p_reopen_sat_1MB_link_float']*100:.4f}%")

    failures = [f"MISSING [{label}]: expected {token!r}" for label, token in checks if token not in paper]
    return len(checks), failures


def main() -> int:
    ap = argparse.ArgumentParser(description="Verify digit parity of orbital paper metrics against sealed stage JSONs.")
    ap.add_argument("--paper", type=Path, default=Path(__file__).resolve().parent / "paper_orbital_verified_ledger_starmind.md")
    ap.add_argument("--results-root", type=Path, default=Path(__file__).resolve().parent.parent)
    args = ap.parse_args()

    total, failures = verify_all(args.paper, args.results_root)
    if failures:
        print(f"DIGIT PARITY FAIL: {len(failures)}/{total} mismatches:")
        for msg in failures:
            print("  -", msg)
        return 1
    print(f"DIGIT PARITY PASS: {total}/{total} reported numeric cells and Lean declaration counts verified verbatim against sealed stage JSONs.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
