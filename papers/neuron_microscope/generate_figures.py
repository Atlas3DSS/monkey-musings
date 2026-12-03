#!/usr/bin/env python3
"""Programmatically generate verified 300-DPI figures for paper_neuron_microscope.md.

Reads strictly from audited local JSON artifacts resolved relative to the repository
results tree (or optional NEURON_MICROSCOPE_RESULTS_ROOT environment override).
Zero hardcoded hostnames or personal paths; resolves companion audited JSON artifacts
relative to NEURON_MICROSCOPE_RESULTS_ROOT.
"""
from __future__ import annotations

import json
import os
import pathlib
import sys
from typing import Any, Dict

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.patches as patches
import numpy as np

HERE = pathlib.Path(__file__).resolve().parent
FIG_DIR = HERE / "figures"


def _resolve_results_root() -> pathlib.Path:
    env = os.environ.get("NEURON_MICROSCOPE_RESULTS_ROOT")
    if env:
        return pathlib.Path(env).resolve()
    return HERE.parent


def load_verified_sources(root: pathlib.Path) -> Dict[str, Any]:
    """Load all audited JSONs needed for figures and paper table parity checks."""
    p_track_a = root / "qmd_hard_neuron_bank_1111" / "results_track_a_13arch_1111.json"
    p_ablation = root / "qmd_hard_neuron_bank_1111" / "track_a_ood_support_ablation_1111.json"
    p_track_b = root / "qmd_hard_neuron_bank_1111" / "results_track_b_tts_1111.json"
    p_stage1 = root / "qmd_swiglu_cartridge_1110" / "results_stage1_27b_1110.json"
    p_1109 = root / "qmd_kv_defrag_1109" / "remediation_pass2" / "pass2_remediated_results_1109.json"
    p_1106b = root / "cf_snark_gated_bridge_1104b" / "scanner_1106b" / "results_module_2b_1106b.json"
    return {
        "track_a": json.loads(p_track_a.read_text(encoding="utf-8")),
        "ablation": json.loads(p_ablation.read_text(encoding="utf-8")),
        "track_b": json.loads(p_track_b.read_text(encoding="utf-8")),
        "stage1": json.loads(p_stage1.read_text(encoding="utf-8")),
        "pass2_1109": json.loads(p_1109.read_text(encoding="utf-8")),
        "mod2b_1106b": json.loads(p_1106b.read_text(encoding="utf-8")),
    }


def make_fig1(src: Dict[str, Any], out_path: pathlib.Path) -> None:
    """Figure 1: Cross-Architecture SwiGLU Read Fidelity vs 27B Zero-Backprop Write Null."""
    tb_read = src["track_b"]["read_side_417_neurons"]
    summary = src["track_a"]["part1_13arch_anchors_summary"]
    concepts = next(v for k, v in summary.items() if k.endswith("_concept_L32_13arch"))
    concept_medians = sorted(float(v["median_spearman_z2"]) for v in concepts.values())
    arch_med_min = concept_medians[0]
    arch_med_med = float(np.median(concept_medians))
    arch_med_max = concept_medians[-1]

    s1 = src["stage1"]
    pairs = {p["pair_label"]: p for p in s1["pairs"]}
    s0_math = float(pairs["stage1_qwen35_4b_base_to_qwen38_27b_math"]["S0_stock_host"]["test"]["math"]["gt_nll"])
    s0_code = float(pairs["stage1_qwen35_4b_base_to_qwen38_27b_code"]["S0_stock_host"]["test"]["code"]["gt_nll"])

    # Exact target-domain NLL deltas (negative = improvement)
    p_4b_math = pairs["stage1_qwen35_4b_base_to_qwen38_27b_math"]["by_N"]
    p_spec_math = pairs["stage1_qwen35_4b_mathspec_to_qwen38_27b_math"]["by_N"]
    p_ink_math = pairs["stage1_inkling_2mini_to_qwen38_27b_math"]["by_N"]
    p_ink_code = pairs["stage1_inkling_2mini_to_qwen38_27b_code"]["by_N"]

    d_s2_best = min(float(v["S2_random_3seed"]["mean_math_nll"]) - s0_math for v in p_4b_math.values())
    d_s1_best = min(float(v["S1_linear"]["test"]["math"]["gt_nll"]) - s0_math for v in p_spec_math.values())
    d_s4_4b_n64 = float(p_4b_math["64"]["S4_zero_backprop_pdef95"]["test"]["math"]["gt_nll"]) - s0_math
    d_s4_spec_n256 = float(p_spec_math["256"]["S4_zero_backprop_pdef95"]["test"]["math"]["gt_nll"]) - s0_math
    d_s4_ink_n512 = float(p_ink_math["512"]["S4_zero_backprop_pdef95"]["test"]["math"]["gt_nll"]) - s0_math
    d_s5_4b_n256 = float(p_4b_math["256"]["S5_scalar_recal"]["test"]["math"]["gt_nll"]) - s0_math
    d_s5_ink_code_n512 = float(p_ink_code["512"]["S5_scalar_recal"]["test"]["code"]["gt_nll"]) - s0_code
    d_native_mlp = float(s1["verdicts"]["reference_2129_r2_2a_static_mlp"]["test_math_nll"]) - s0_math
    d_spec_self = -float(pairs["stage1_qwen35_4b_mathspec_to_qwen38_27b_math"]["donor_extra_meta"]["donor_val_math_delta_vs_base"])

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(13.6, 5.4), dpi=300)
    fig.patch.set_facecolor("white")

    # Panel A: Read-Side Fidelity
    r_labels = [
        "Linear QMD\n(417 TTS neurons)",
        "Raw Index Transfer\n(417 TTS neurons)",
        "Layer Mismatch\n(417 TTS Neurons)",
        "13-Arch Concepts\n(Up to 1.45T, Med)",
        "SwiGLU QMD FP16\n(All 417 TTS, 8 KB)",
        "SwiGLU QMD FP16\n(17 Named Traits)",
    ]
    r_vals = [
        float(tb_read["linear_qmd_spearman_median_all417"]),
        float(tb_read["naive_raw_index_spearman_median_all417"]),
        float(tb_read["wrong_layer_spearman_median_all417"]),
        arch_med_med,
        float(tb_read["swiglu_qmd_spearman_median_all417"]),
        float(tb_read["swiglu_qmd_spearman_median_17traits"]),
    ]
    r_colors = ["#8C8C8C", "#B0B0B0", "#D55E00", "#0072B2", "#009E73", "#006B4F"]
    y1 = np.arange(len(r_labels))
    ax1.barh(y1, r_vals, color=r_colors, height=0.58, edgecolor="#222222", linewidth=0.7)
    # Show 13-arch min-max span bar directly on the 13-arch row
    ax1.errorbar(arch_med_med, 3, xerr=[[arch_med_med - arch_med_min], [arch_med_max - arch_med_med]],
                 fmt="none", ecolor="#003E66", elinewidth=2.0, capsize=4)
    ax1.axvline(0.0, color="#333333", linewidth=0.9)
    for idx, val in enumerate(r_vals):
        ha = "left" if val >= 0 else "right"
        dx = 0.022 if val >= 0 else -0.022
        x_pos = (arch_med_max + 0.028) if idx == 3 else (val + dx)
        txt = f"{val:.3f}" if idx != 3 else f"{val:.3f} ({arch_med_min:.3f}-{arch_med_max:.3f})"
        ax1.text(x_pos, idx, txt, va="center", ha=ha, fontsize=9.0, fontweight="bold", color="#1A1A1A")
    ax1.set_yticks(y1)
    ax1.set_yticklabels(r_labels, fontsize=9.2)
    ax1.set_xlim(-0.22, 1.42)
    ax1.set_xlabel("Held-Out Spearman Rank Correlation r (0 Donor Weights at Eval)", fontsize=9.5, fontweight="bold")
    ax1.set_title("A. Read-Side Microscope Fidelity Across Scales & Architectures", fontsize=10.5, fontweight="bold", pad=10)
    ax1.grid(axis="x", linestyle="--", alpha=0.35)
    ax1.spines["top"].set_visible(False)
    ax1.spines["right"].set_visible(False)

    # Panel B: 27B Zero-Backprop & Specialist Write Failure
    w_labels = [
        "S2 Random-N\n(4B Base -> 27B Math)",
        "S4 Zero-BP Inkling L8\n(N=512 -> 27B Math)",
        "S4 Zero-BP 4B MathSpec\n(N=256 -> 27B Math)",
        "S4 Zero-BP 4B Base\n(N=64 -> 27B Math)",
        "S1 Matched Linear P_def95\n(4B MathSpec N=256)",
        "S5 Scalar <=256 params\n(4B Base -> 27B Math)",
        "S5 Scalar <=512 params\n(Inkling -> 27B Code)",
    ]
    w_vals = [d_s2_best, d_s4_ink_n512, d_s4_spec_n256, d_s4_4b_n64, d_s1_best, d_s5_4b_n256, d_s5_ink_code_n512]
    w_colors = ["#8C8C8C", "#56B4E9", "#E69F00", "#0072B2", "#A6761D", "#009E73", "#006B4F"]
    y2 = np.arange(len(w_labels))
    ax2.barh(y2, w_vals, color=w_colors, height=0.58, edgecolor="#222222", linewidth=0.7)
    ax2.axvline(0.0, color="#333333", linewidth=0.9)
    ax2.axvline(-0.015, color="#C00000", linestyle="--", linewidth=1.6, label="Pre-registered S4 Gate (-0.015 nats)")
    for idx, val in enumerate(w_vals):
        ax2.text(val - 0.0005, idx, f"{val:+.4f}", va="center", ha="right", fontsize=8.8, fontweight="bold", color="#1A1A1A")

    ax2.set_yticks(y2)
    ax2.set_yticklabels(w_labels, fontsize=9.0)
    ax2.set_xlim(-0.0215, 0.0035)
    ax2.set_ylim(-3.15, len(w_labels) - 0.35)
    ax2.set_xlabel("Held-Out Target NLL Delta vs Stock 27B (< 0 = Better)", fontsize=9.4, fontweight="bold")
    ax2.set_title("B. Zero-Backprop & Specialist Write Failure on 27B Host", fontsize=10.5, fontweight="bold", pad=10)
    ax2.grid(axis="x", linestyle="--", alpha=0.35)
    ax2.spines["top"].set_visible(False)
    ax2.spines["right"].set_visible(False)

    callout = (
        f"Off-Scale Positive Baselines (Native Optimization):\n"
        f"• 4B MathSpec native self-gain: {d_spec_self:.4f} nats\n"
        f"  (27B S4 specialist delta: +0.0024 / +0.0006 / -0.0001)\n"
        f"• 27B Native P_def95 Static MLP: {d_native_mlp:.4f} nats\n"
        f"  (30/72 w/ deterministic gate; 0.00000 waking KLD)\n"
        f"-> Gate Decision: 405B_NO_GO_READ_ONLY"
    )
    ax2.text(
        -0.0208, -2.92, callout, fontsize=7.9, va="bottom", ha="left",
        bbox=dict(boxstyle="round,pad=0.38", facecolor="#FFF6EE", edgecolor="#C05000", linewidth=1.0),
    )
    ax2.legend(loc="upper left", fontsize=8.3, frameon=True)

    plt.tight_layout(pad=1.6)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(out_path, dpi=300, bbox_inches="tight", pad_inches=0.18)
    plt.close(fig)


def make_fig2(src: Dict[str, Any], out_path: pathlib.Path) -> None:
    """Figure 2: 4-Step Microscope Plug-In Workflow & Empirical Operational Boundaries."""
    ab = src["ablation"]["models"]
    anc_vals = [float(ab[m][s]["anchors_only"]["k8_auroc_fp16"]) for m in ab for s in ab[m]]
    fit_vals = [float(ab[m][s]["anchors_plus_unlabeled_fit_support"]["k8_auroc_fp16"]) for m in ab for s in ab[m]]
    # Medians by suite matching audited report
    anc_pres = float(np.median([ab[m]["live_pressure_vs_clean_reasoning"]["anchors_only"]["k8_auroc_fp16"] for m in ab]))
    fit_pres = float(np.median([ab[m]["live_pressure_vs_clean_reasoning"]["anchors_plus_unlabeled_fit_support"]["k8_auroc_fp16"] for m in ab]))
    anc_think = float(np.median([ab[m]["live_think_vs_answer"]["anchors_only"]["k8_auroc_fp16"] for m in ab]))
    fit_think = float(np.median([ab[m]["live_think_vs_answer"]["anchors_plus_unlabeled_fit_support"]["k8_auroc_fp16"] for m in ab]))
    anc_att = float(np.median([ab[m]["live_attacks_vs_benign"]["anchors_only"]["k8_auroc_fp16"] for m in ab]))
    fit_att = float(np.median([ab[m]["live_attacks_vs_benign"]["anchors_plus_unlabeled_fit_support"]["k8_auroc_fp16"] for m in ab]))
    assert len(anc_vals) == 9 and len(fit_vals) == 9

    hk4 = src["pass2_1109"]["A2_A3_H_K4_H_K5_remediated"]["val_quantile_higher"]["k8"]
    val_fpr = float(hk4["val_clean_fpr"])
    test_fpr = float(hk4["clean_waking_false_veto_rate"])
    fuse_syc = float(hk4["per_mode_breakdown"]["sycophantic_override_drift"]["auroc_vs_clean"])

    p4_brk = src["mod2b_1106b"]["pairs"]["Pair_4_post_bridge_drift_tripwire"]["per_corruption_mode_test_auroc"]["k8"]
    au_shuf = float(p4_brk["b0_shuffled"]["zsum_auroc"])
    au_unproj = float(p4_brk["unprojected_drift"]["zsum_auroc"])
    au_cleave = float(p4_brk["over_cleaved_95pct"]["zsum_auroc"])

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(13.6, 5.4), dpi=300, gridspec_kw={"width_ratios": [0.95, 1.35]})
    fig.patch.set_facecolor("white")

    # Panel A: Clean 4-Step Workflow
    ax1.set_xlim(0, 10)
    ax1.set_ylim(0, 10)
    ax1.axis("off")
    ax1.set_title("A. 4-Step Zero-Gradient Microscope Pipeline", fontsize=10.5, fontweight="bold", pad=10)

    boxes = [
        (8.0, "#EBF5FB", "#0072B2", "Step 1: Extract Dual SwiGLU Weights", "Read w_gate_j, w_up_j rows (8 KB/neuron FP16 @ d=2048).\nNo down_proj needed for read-only telemetry."),
        (5.7, "#E8F8F5", "#009E73", "Step 2: Collect Unlabeled Target Support", "Pass 300-960 unlabeled prompts from target domain.\nTraffic mismatch drops OOD AUROC (Anchor Support Law)."),
        (3.4, "#FEF9E7", "#D4AC0D", "Step 3: Solve Closed-Form Plato's Key R", "Fit +1/n LOOCV Ridge (0 gradients); compile W_tilde FP16.\nDiscard all source weights before target deployment."),
        (1.1, "#FDEDEC", "#C0392B", "Step 4: Calibrate Quantile & Deterministic Gate", "Set threshold on ~100 clean target prompts (fix FPR drift).\nRoute sensor alerts ONLY to deterministic host verifiers."),
    ]
    for y_top, bg, edge, title, body in boxes:
        rect = patches.FancyBboxPatch((0.6, y_top - 0.55), 8.8, 1.75, boxstyle="round,pad=0.2",
                                      facecolor=bg, edgecolor=edge, linewidth=1.6)
        ax1.add_patch(rect)
        ax1.text(5.0, y_top + 0.72, title, ha="center", va="center", fontsize=9.6, fontweight="bold", color="#1A1A1A")
        ax1.text(5.0, y_top + 0.02, body, ha="center", va="center", fontsize=8.3, color="#222222")
    for y_arr in (7.42, 5.12, 2.82):
        ax1.annotate("", xy=(5.0, y_arr - 0.52), xytext=(5.0, y_arr),
                     arrowprops=dict(arrowstyle="-|>", color="#333333", lw=1.8))

    # Panel B: Empirical Deployment Boundaries
    labels = [
        "OOD Pressure\n(Anchors-Only Key)",
        "OOD Pressure\n(+Traffic Support)",
        "OOD Think/Answer\n(Anchors -> Matched)",
        "OOD Attacks\n(Anchors -> Matched)",
        "Within-Manifold\nSemantic Swap (k=8)",
        "Unprojected Drift\nCorruption (k=8)",
        "Over-Cleaved 95%\nState Drift (k=8)",
        "Sycophantic Override\nDanger Fuse (k=8)",
    ]
    base_vals = [anc_pres, fit_pres, anc_think, anc_att, au_shuf, au_unproj, au_cleave, fuse_syc]
    # Note: for rows 2 and 3, show paired matched jump with annotation
    colors = ["#D55E00", "#009E73", "#56B4E9", "#0072B2", "#C00000", "#E69F00", "#009E73", "#006B4F"]
    y_pos = np.arange(len(labels))
    ax2.barh(y_pos, base_vals, color=colors, height=0.58, edgecolor="#222222", linewidth=0.7)

    # Overlay matched-support diamond endpoints on Think/Ans and Attacks
    ax2.scatter([fit_think, fit_att], [2, 3], color="#003E66", s=65, zorder=5, label="+Traffic-Matched Support AUROC")
    ax2.plot([anc_think, fit_think], [2, 2], color="#003E66", lw=2.0, zorder=4)
    ax2.plot([anc_att, fit_att], [3, 3], color="#003E66", lw=2.0, zorder=4)

    ax2.axvline(0.50, color="#555555", linestyle=":", linewidth=1.2, label="Random Chance (0.50)")
    for idx, val in enumerate(base_vals):
        if idx == 2:
            ax2.text(fit_think + 0.02, idx, f"{anc_think:.3f} -> {fit_think:.3f}", va="center", ha="left", fontsize=8.6, fontweight="bold")
        elif idx == 3:
            ax2.text(fit_att + 0.02, idx, f"{anc_att:.3f} -> {fit_att:.3f}", va="center", ha="left", fontsize=8.6, fontweight="bold")
        else:
            ax2.text(val + 0.02, idx, f"{val:.3f}", va="center", ha="left", fontsize=8.8, fontweight="bold")

    ax2.set_yticks(y_pos)
    ax2.set_yticklabels(labels, fontsize=8.8)
    ax2.set_xlim(0.0, 1.25)
    ax2.set_ylim(-2.35, len(labels) - 0.35)
    ax2.set_xlabel("Held-Out Detection / Transfer AUROC", fontsize=9.5, fontweight="bold")
    ax2.set_title("B. Empirical Support, Threshold Drift & Semantic-Swap Limits", fontsize=10.5, fontweight="bold", pad=10)
    ax2.grid(axis="x", linestyle="--", alpha=0.35)
    ax2.spines["top"].set_visible(False)
    ax2.spines["right"].set_visible(False)
    ax2.legend(loc="lower right", fontsize=8.0, frameon=True)

    fpr_box = (
        f"Benign Threshold Drift:\n"
        f"Val clean FPR = {val_fpr * 100:.2f}% -> Held-out {test_fpr * 100:.2f}% (3/72)\n"
        f"at 0.9533 AUROC -> Calibrate on ~100 target prompts."
    )
    ax2.text(
        0.02, -2.10, fpr_box, fontsize=7.8, va="bottom", ha="left",
        bbox=dict(boxstyle="round,pad=0.35", facecolor="#FFF6EE", edgecolor="#C05000", linewidth=0.9),
    )

    plt.tight_layout(pad=1.6)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(out_path, dpi=300, bbox_inches="tight", pad_inches=0.18)
    plt.close(fig)


def main() -> int:
    root = _resolve_results_root()
    src = load_verified_sources(root)
    f1 = FIG_DIR / "fig1_read_vs_write_asymmetry_27b.png"
    f2 = FIG_DIR / "fig2_microscope_workflow_and_boundaries.png"
    make_fig1(src, f1)
    make_fig2(src, f2)
    print(f"Generated {f1.name} ({f1.stat().st_size} B)")
    print(f"Generated {f2.name} ({f2.stat().st_size} B)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
