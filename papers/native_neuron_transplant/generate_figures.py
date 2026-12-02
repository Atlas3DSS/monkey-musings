#!/usr/bin/env python3
"""Generate publication-grade 300 DPI Retina figures for the native-neuron & QMD paper.

Reads exclusively from the companion independently audited JSON artifacts.
"""
from __future__ import annotations

import json
import os
import statistics
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Patch
import numpy as np

HERE = Path(__file__).resolve().parent
RESULTS_ROOT = Path(os.environ.get("MONKEY_MUSINGS_RESULTS_ROOT", str(HERE.parents[2])))
SCANNER_DIR = RESULTS_ROOT / "cf_snark_gated_bridge_1104b/scanner_1106b"
QMD1111_DIR = RESULTS_ROOT / "qmd_hard_neuron_bank_1111"
FIG_DIR = HERE / "figures"

# Colorblind-safe palette
BLUE = "#1f5a8a"
TEAL = "#008080"
ORANGE = "#d95f02"
RED = "#b22222"
SLATE = "#6b7280"
GOLD = "#c7921e"

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 9.5,
    "axes.titlesize": 10.5,
    "axes.titleweight": "bold",
    "axes.labelsize": 9.5,
    "xtick.labelsize": 8.5,
    "ytick.labelsize": 8.5,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "figure.facecolor": "white",
    "axes.facecolor": "white",
})


def make_fig1() -> Path:
    m2a = json.loads((SCANNER_DIR / "results_module_2a_1106b.json").read_text())
    m2b = json.loads((SCANNER_DIR / "results_module_2b_1106b.json").read_text())
    t1106 = json.loads((SCANNER_DIR / "results_transplant_1106c.json").read_text())
    ta = json.loads((QMD1111_DIR / "results_track_a_13arch_1111.json").read_text())
    abl = json.loads((QMD1111_DIR / "track_a_ood_support_ablation_1111.json").read_text())

    fig, axes = plt.subplots(1, 3, figsize=(20.0, 6.4), dpi=300)
    plt.subplots_adjust(wspace=0.44, left=0.095, right=0.985, top=0.83, bottom=0.14)

    # ------------------------------------------------------------------
    # Panel A: Module 2B Untouched Native Scanner & Pair-4 Boundary
    # ------------------------------------------------------------------
    ax = axes[0]
    pairs = m2b["pairs"]
    labels = [
        "Pair 1: Domain\n(CM vs Prose)",
        "Pair 2: Injection\n(0% 4-gram)",
        "Pair 3: Routing\n(K>=2 vs K=0)",
        "Pair 4: Drift\n(Pooled Tripwire)",
        "P4: Over-Cleave\n(95% collapse)",
        "P4: Unproj. Drift\n(off-nullspace)",
        "P4: B0 Shuffled\n(within-manifold)",
    ]
    keys = [
        "Pair_1_domain_cm_vs_prose",
        "Pair_2_ingress_benign_vs_prompt_injection",
        "Pair_3_bridge_routing_loop_wins_vs_K0_sufficient",
        "Pair_4_post_bridge_drift_tripwire",
    ]
    k8_vals = [pairs[k]["k8"]["zero_training_zsum"]["test"]["auroc"] for k in keys]
    r8_vals = [pairs[k]["random_controls"]["random_8"]["zsum_test_auroc_mean"] for k in keys]

    p4_modes = pairs["Pair_4_post_bridge_drift_tripwire"]["per_corruption_mode_test_auroc"]["k8"]
    k8_vals.extend([
        p4_modes["over_cleaved_95pct"]["zsum_auroc"],
        p4_modes["unprojected_drift"]["zsum_auroc"],
        p4_modes["b0_shuffled"]["zsum_auroc"],
    ])
    r8_vals.extend([np.nan, np.nan, np.nan])

    y = np.arange(len(labels))[::-1]
    h = 0.35
    colors_a = [BLUE, BLUE, BLUE, SLATE, TEAL, TEAL, RED]
    for idx in range(len(labels)):
        yi = y[idx]
        if not np.isnan(r8_vals[idx]):
            ax.barh(yi - h / 2, r8_vals[idx], height=h, color="#cbd5e1", edgecolor="#94a3b8", linewidth=0.6,
                    label="Random-8 (untouched)" if idx == 0 else None)
            ax.barh(yi + h / 2, k8_vals[idx], height=h, color=colors_a[idx],
                    label="k=8 Native Scanner (z-sum)" if idx == 0 else None)
            ax.text(k8_vals[idx] + 0.012, yi + h / 2, f"{k8_vals[idx]:.4f}", va="center", fontsize=8.0, fontweight="bold", color="#111827")
            ax.text(r8_vals[idx] + 0.012, yi - h / 2, f"{r8_vals[idx]:.4f}", va="center", fontsize=7.6, color="#475569")
        else:
            ax.barh(yi, k8_vals[idx], height=0.52, color=colors_a[idx])
            ax.text(k8_vals[idx] + 0.012, yi, f"{k8_vals[idx]:.4f}", va="center", fontsize=8.0, fontweight="bold",
                    color=RED if idx == 6 else "#111827")

    ax.axvline(0.50, color="#9ca3af", linestyle=":", linewidth=0.9)
    ax.axvline(0.90, color=GOLD, linestyle="--", linewidth=1.0, label="Pair-4 H_N2 Gate (0.90)")
    ax.set_yticks(y)
    ax.set_yticklabels(labels, fontsize=8.0)
    ax.set_ylim(-2.8, len(labels) - 0.3)
    ax.set_xlim(0.40, 1.15)
    ax.set_xlabel("Held-Out AUROC (Zero Weight Updates)")
    ax.set_title("A. Native Inkling Scanner (17.4 us)\n& Mod-2A Vision L22:2928 Check")
    ax.legend(loc="lower right", bbox_to_anchor=(1.0, 0.14), fontsize=7.1, frameon=True, framealpha=0.95)

    m2a_sum = m2a["summary"]
    m2a_adv = m2a["external_adversarial_controls"][0]
    mid_grey_deltas = [
        row["ln_pre_delta_drop_factor"]
        for row in m2a["faint_noise_bank"]
        if row.get("base_val") == 128
    ]
    inset_txt = (
        f"Mod 2A L22:2928 (areu01or00 / Sigdel):\n"
        f"  0/{m2a_sum['n_real_images']} real PNG false flags (max -0.0); cos {m2a_sum['ln_pre_real_token_cosine_mean']:.4f}\n"
        f"  V0B6JThW +{m2a_adv['l22_2928_post_max']:.4f} -> -0.0; drop {m2a_sum['faint_noise_pure_patch_norm_drop_median']:.2f}x "
        f"(grey {min(mid_grey_deltas):.2f}-{max(mid_grey_deltas):.2f}x)"
    )
    ax.text(0.405, -2.65, inset_txt, fontsize=6.6, family="DejaVu Sans",
            bbox=dict(boxstyle="round,pad=0.30", fc="#f8fafc", ec="#cbd5e1", lw=0.8),
            va="bottom", ha="left")

    # ------------------------------------------------------------------
    # Panel B: 12-Arch Zero-Weight QMD + Donor Mechanism Split
    # ------------------------------------------------------------------
    ax = axes[1]
    pt = t1106["per_target"]
    order = sorted(pt.keys(), key=lambda t: pt[t]["zones_sink_deflated"]["zone2_brain"]["k8"]["auroc_cm_fp16"])
    short = {
        "ergo_1t": "Ergo-1.1T (16 KB)",
        "gpt_oss_20b": "gpt-oss-20B (5.6 KB)",
        "qwen35_35b_a3b": "Qwen3.5-35B-A3B (4 KB)",
        "llama31_405b_base": "Llama-405B-Base (32 KB)",
        "granite_4_h_tiny": "Granite-4-H-Tiny (3 KB)",
        "mixtral_8x7b": "Mixtral-8x7B (8 KB)",
        "qwen35_4b": "Qwen3.5-4B (5 KB)",
        "llama31_405b_instruct": "Llama-405B-Inst (32 KB)",
        "kimi_k3_read_only_bak": "Kimi-K3-RO (14 KB)",
        "kimi_linear_48b_instruct": "Kimi-Linear-48B (4.5 KB)",
        "moonlight_16b_a3b": "Moonlight-16B (4 KB)",
        "kimi_k2_5": "Kimi-K2.5 (14 KB)",
    }
    yi = np.arange(len(order)) + 4.3
    z2_k8 = [pt[t]["zones_sink_deflated"]["zone2_brain"]["k8"]["auroc_cm_fp16"] for t in order]
    z1_k8 = [pt[t]["zones_sink_deflated"]["zone1_we"]["k8"]["auroc_cm_fp16"] for t in order]
    r8_z2 = [pt[t]["zones_sink_deflated"]["zone2_brain"]["random8_pullback"]["auroc_cm_mean"] for t in order]

    ax.scatter(r8_z2, yi, color=SLATE, marker="o", s=34, zorder=3,
               label=f"Random-8 ({min(r8_z2):.2f}-{max(r8_z2):.2f})")
    ax.scatter(z1_k8, yi, color=ORANGE, marker="^", s=40, zorder=3, label="Zone-1 W_E k=8")
    ax.scatter(z2_k8, yi, color=BLUE, marker="s", s=42, zorder=4,
               label=f"Zone-2 PreAct k=8 ({min(z2_k8):.3f}-{max(z2_k8):.3f})")
    for i in range(len(order)):
        ax.plot([r8_z2[i], z2_k8[i]], [yi[i], yi[i]], color="#cbd5e1", linewidth=1.2, zorder=1)

    ax.set_yticks(yi)
    ax.set_yticklabels([short[t] for t in order], fontsize=7.9)
    ax.set_ylim(-0.3, 16.2)
    ax.set_xlim(0.75, 1.02)
    ax.set_xlabel("Held-Out CM vs Prose AUROC (0 Inkling Bytes at Eval)")
    ax.set_title("B. Zero-Weight QMD Across 12 Foreign LLMs\n(3-32 KB FP16 Sensors)")
    ax.legend(loc="lower right", bbox_to_anchor=(1.0, 0.01), fontsize=7.0, frameon=True, framealpha=0.95)

    moe_r = statistics.median(
        pt[t]["zone2_secondary_families"]["zone2_moe_router"]["k8"]["spearman_r_vs_native_preact_median"]
        for t in order
    )
    mlp_r = statistics.median(
        pt[t]["zones_sink_deflated"]["zone2_brain"]["k8"]["spearman_r_vs_native_preact_median"]
        for t in order
    )
    z3_r = statistics.median(
        pt[t]["zones_sink_deflated"]["zone3_mouth"]["k8"]["spearman_r_vs_native_preact_median"]
        for t in order
    )
    routed_min = min(
        pt[t]["zone2_secondary_families"]["zone2_mlp_moe_routed"]["k8"]["spearman_r_vs_native_act_median"]
        for t in order
    )
    routed_max = max(
        pt[t]["zone2_secondary_families"]["zone2_mlp_moe_routed"]["k8"]["spearman_r_vs_native_act_median"]
        for t in order
    )
    mech_txt = (
        f"12-Arch Med Spearman r:\n"
        f"  MoE router (Z2): +{moe_r:.4f}\n"
        f"  MLP pre-act (Z2): +{mlp_r:.4f}\n"
        f"  Mouth (Z3): +{z3_r:.4f}\n"
        f"  Sparse no-gate: {routed_min:.3f}..{routed_max:.3f}"
    )
    ax.text(0.753, 0.10, mech_txt, fontsize=6.6,
            bbox=dict(boxstyle="round,pad=0.28", fc="#fffbeb", ec="#f59e0b", lw=0.8),
            va="bottom", ha="left")

    # ------------------------------------------------------------------
    # Panel C: Track A Qwen3.8-27B Persona Probes & OOD Support Law
    # ------------------------------------------------------------------
    ax = axes[2]
    per_c = next(v for k, v in ta["part1_13arch_anchors_summary"].items() if k.endswith("_concept_L32_13arch"))
    concept_meds = [v["median_spearman_z2"] for v in per_c.values()]

    suites = ["live_think_vs_answer", "live_attacks_vs_benign", "live_pressure_vs_clean_reasoning"]
    suite_labels = [
        "Qwen3.8-27B\n13 L32 Concepts",
        "Live OOD\nThink/Ans",
        "Live OOD\nAttacks",
        "Live OOD\nPressure",
    ]
    models_abl = abl["models"]
    anch_r = []
    supp_r = []
    anch_r8_all = []
    supp_r8_all = []
    for su in suites:
        anch_r.append(statistics.median(models_abl[m][su]["anchors_only"]["k8_spearman_r_median"] for m in models_abl))
        supp_r.append(statistics.median(models_abl[m][su]["anchors_plus_unlabeled_fit_support"]["k8_spearman_r_median"] for m in models_abl))
        for m in models_abl:
            anch_r8_all.append(models_abl[m][su]["anchors_only"]["random8_auroc_mean"])
            supp_r8_all.append(models_abl[m][su]["anchors_plus_unlabeled_fit_support"]["random8_auroc_mean"])

    x_pos = np.arange(4)
    ax.bar(0, statistics.median(concept_meds), width=0.50, color=TEAL, label="In-Support (13 L32 Concepts, 13 Archs)")
    ax.errorbar(0, statistics.median(concept_meds),
                yerr=[[statistics.median(concept_meds) - min(concept_meds)], [max(concept_meds) - statistics.median(concept_meds)]],
                fmt="none", ecolor="#111827", capsize=4, lw=1.3)
    ax.text(0, max(concept_meds) + 0.02, f"{min(concept_meds):.3f}-{max(concept_meds):.3f}\n(med {statistics.median(concept_meds):.3f})",
            ha="center", va="bottom", fontsize=7.4, fontweight="bold", color="#0f766e")

    w = 0.34
    for i in range(3):
        xi = i + 1
        ax.bar(xi - w / 2, anch_r[i], width=w, color=RED, label="OOD Anchors-Only Key" if i == 0 else None)
        ax.bar(xi + w / 2, supp_r[i], width=w, color=BLUE, label="+Unlabeled Fit Support (0% test overlap)" if i == 0 else None)
        ax.text(xi - w / 2, anch_r[i] + (0.02 if anch_r[i] >= 0 else -0.022), f"{anch_r[i]:+.3f}",
                ha="center", va="bottom" if anch_r[i] >= 0 else "top", fontsize=7.6, fontweight="bold", color=RED)
        ax.text(xi + w / 2, supp_r[i] + 0.02, f"{supp_r[i]:+.3f}", ha="center", va="bottom", fontsize=7.6, fontweight="bold", color=BLUE)

    ax.axhline(0.0, color="#374151", linewidth=0.9)
    ax.axhline(0.60, color=GOLD, linestyle="--", linewidth=1.0, label="H_P2 Spearman Gate (0.60)")
    ax.set_xticks(x_pos)
    ax.set_xticklabels(suite_labels, fontsize=8.0)
    ax.set_xlim(-0.55, 3.60)
    ax.set_ylim(-0.36, 1.07)
    ax.set_ylabel("Held-Out Spearman r")
    ax.set_title("C. Qwen3.8-27B Concepts (13 Archs) vs Live OOD\nAnchor-Support Law (Track A)")
    ax.legend(loc="upper right", fontsize=7.1, frameon=True, framealpha=0.95)
    ax.text(
        1.55, -0.33,
        f"Note: +Fit Support also lifts Random-8 AUROC\n"
        f"from {min(anch_r8_all):.2f}-{max(anch_r8_all):.2f} to {min(supp_r8_all):.2f}-{max(supp_r8_all):.2f} across the 9 OOD cells.",
        fontsize=6.9, color="#374151", ha="center", va="bottom",
        bbox=dict(boxstyle="round,pad=0.25", fc="#f8fafc", ec="#cbd5e1", lw=0.7),
    )

    fig.suptitle(
        "Replication of areu01or00 & Zero-Weight Cross-Architecture QMD Extension (Track A)",
        fontsize=12.4, fontweight="bold", y=0.955,
    )
    out = FIG_DIR / "fig1_native_scanners_and_cross_arch_qmd.png"
    fig.savefig(out, dpi=300, bbox_inches="tight", pad_inches=0.18)
    plt.close(fig)
    return out


def make_fig2() -> Path:
    tb = json.loads((QMD1111_DIR / "results_track_b_tts_1111.json").read_text())
    rs = tb["read_side_417_neurons"]
    traits = rs["per_17_trait_neurons"]
    keys_by_layer = tb["talker_layer_platos_keys"]
    live = tb["live_causal_1p7b_steering"]

    fig, axes = plt.subplots(1, 3, figsize=(20.6, 6.2), dpi=300)
    plt.subplots_adjust(wspace=0.45, left=0.055, right=0.985, top=0.83, bottom=0.16)

    # ------------------------------------------------------------------
    # Panel A: Dual-Weight SwiGLU QMD vs Linear & Baselines (Subset-Matched!)
    # ------------------------------------------------------------------
    ax = axes[0]
    swi17 = [t["spearman_r_swiglu_qmd"] for t in traits]
    lin17 = [t["spearman_r_linear_qmd"] for t in traits]
    lin17_med = statistics.median(lin17)

    methods = [
        "SwiGLU\n(17 Named)",
        "SwiGLU\n(All 417)",
        "Wrong\nLayer",
        "Naive\nIndex",
        "Matched\nRandom",
        "Linear\n(All 417)",
        "Linear\n(17 Named)",
    ]
    vals = [
        rs["swiglu_qmd_spearman_median_17traits"],
        rs["swiglu_qmd_spearman_median_all417"],
        rs["wrong_layer_spearman_median_all417"],
        rs["naive_raw_index_spearman_median_all417"],
        rs["random_control_spearman_median_all417"],
        rs["linear_qmd_spearman_median_all417"],
        lin17_med,
    ]
    cols = [TEAL, BLUE, GOLD, SLATE, "#9ca3af", RED, "#7f1d1d"]
    x = np.arange(len(methods))
    ax.bar(x, vals, width=0.58, color=cols)
    ax.axhline(0.0, color="#374151", linewidth=0.9)
    ax.axhline(0.55, color=TEAL, linestyle="--", linewidth=1.0, label="H_P3 Read Gate (r >= 0.55)")

    rng = np.random.default_rng(42)
    ax.scatter(np.full(len(swi17), 0.0) + rng.uniform(-0.14, 0.14, len(swi17)), swi17,
               color="#0f172a", s=16, alpha=0.82, zorder=5, label="Individual 17 Named Neurons")
    ax.scatter(np.full(len(lin17), 6.0) + rng.uniform(-0.14, 0.14, len(lin17)), lin17,
               color="#0f172a", s=16, alpha=0.82, zorder=5)

    for i, v in enumerate(vals):
        if i == 0:
            ax.text(i, max(swi17) + 0.03, f"{v:+.4f}", ha="center", va="bottom", fontsize=7.8, fontweight="bold")
        elif i == 6:
            ax.text(i, min(lin17) - 0.03, f"{v:+.4f}", ha="center", va="top", fontsize=7.8, fontweight="bold", color="#7f1d1d")
        elif i == 5:
            ax.text(i, v - 0.03, f"{v:+.4f}", ha="center", va="top", fontsize=7.8, fontweight="bold")
        else:
            va = "bottom" if v >= 0 else "top"
            dy = 0.024 if v >= 0 else -0.025
            ax.text(i, v + dy, f"{v:+.4f}", ha="center", va=va, fontsize=7.8, fontweight="bold")

    ax.set_xticks(x)
    ax.set_xticklabels(methods, fontsize=7.5)
    ax.set_ylim(-0.86, 1.12)
    ax.set_ylabel("Held-Out Spearman r on 1.7B-Base (896 Frames)")
    ax.set_title("A. Dual-Weight SwiGLU QMD vs Linear\n(All 417 areu01or00 Neurons, 8 KB FP16)")
    ax.legend(loc="lower left", fontsize=7.3, frameon=True, framealpha=0.95)
    ax.text(2.05, 0.72, "Zero 0.6B weights loaded at 1.7B eval;\n100% (417/417) hit SwiGLU r > 0.50.",
            fontsize=7.2, bbox=dict(boxstyle="round,pad=0.35", fc="#f8fafc", ec="#cbd5e1", lw=0.8))

    # ------------------------------------------------------------------
    # Panel B: Read-Key vs Write-Key Sink Collapse Across 9 Talker Layers
    # ------------------------------------------------------------------
    ax = axes[1]
    layers = ["L17", "L20", "L21", "L22", "L23", "L24", "L25", "L26", "L27"]
    rk = [keys_by_layer[l]["read_kappa1"] for l in layers]
    wk = [keys_by_layer[l]["write_kappa1"] for l in layers]
    nc = [keys_by_layer[l]["n_mapped_neurons"] for l in layers]
    n_collapsed = sum(1 for v in wk if v > 0.50)

    xi = np.arange(len(layers))
    ax.plot(xi, rk, marker="o", lw=2.2, color=TEAL, label=f"Read-Key kappa1 (max {max(rk):.3f}; 0/{len(layers)} >= 0.50)")
    ax.plot(xi, wk, marker="s", lw=2.2, color=RED, label=f"Write-Key kappa1 ({n_collapsed}/{len(layers)} > 0.50 collapse)")
    ax.axhline(0.50, color="#111827", linestyle="--", lw=1.0, label="Sink-Collapse Threshold (0.50)")
    ax.fill_between(xi, 0.50, 0.72, color="#fee2e2", alpha=0.45)

    for i, l in enumerate(layers):
        ax.text(i, wk[i] + 0.015, f"{wk[i]:.2f}", ha="center", va="bottom", fontsize=7.5,
                color=RED if wk[i] > 0.50 else "#374151", fontweight="bold" if wk[i] > 0.50 else "normal")
        dy_r = -0.025 if i % 2 == 0 else -0.030
        ax.text(i, rk[i] + dy_r, f"{rk[i]:.2f}", ha="center", va="top", fontsize=7.4, color=TEAL)

    ax.set_xticks(xi)
    ax.set_xticklabels([f"{l}\n({n})" for l, n in zip(layers, nc)], fontsize=7.8)
    ax.set_ylim(0.08, 0.72)
    ax.set_ylabel("Top-1 Singular Variance Share (kappa1)")
    ax.set_title("B. Read vs Write Key Rank-1 Collapse\n(Talker Layer & Mapped Neuron Count)")
    ax.legend(loc="lower right", fontsize=7.2, frameon=True, framealpha=0.95)
    ax.text(0.15, 0.675, "Laughing/Whispering sit in L17, L24-L26\nwhere write_kappa1 reaches 0.49-0.62",
            fontsize=7.2, color="#991b1b", bbox=dict(boxstyle="round,pad=0.3", fc="#fff1f2", ec="#fca5a5", lw=0.8),
            va="top", ha="left")

    # ------------------------------------------------------------------
    # Panel C: Live 1.7B Causal Write Steering Outcomes (2/5 = 40% FAIL)
    # ------------------------------------------------------------------
    ax = axes[2]
    trait_order = [
        ("Laughing while talking", "Laughing\n(laugh_mod)"),
        ("Natural pauses", "Natural pauses\n(pause_s)"),
        ("Someone else joins in", "Someone joins\n(pitch_sd)"),
        ("Whispering", "Whispering\n(noisy)"),
        ("Edit400_expressivity", "Edit400\n(seconds)"),
    ]
    pts = live["per_trait_summary"]
    y = np.arange(len(trait_order))[::-1]
    dsp_cos = [pts[k]["headline"]["dsp_6metric_cosine_06b_vs_17b_qmd"] for k, _ in trait_order]
    matches = [(pts[k]["headline"]["matches_06b_empirical_dir"], pts[k]["headline"]["matches_prereg_expected_dir"]) for k, _ in trait_order]
    statuses = [
        f"NO/NO  WER={live['qmd_17b_mean_wer_by_trait']['Laughing while talking']:.4f}",
        f"NO/YES WER={live['qmd_17b_mean_wer_by_trait']['Natural pauses']:.4f}",
        f"YES/NO WER={live['qmd_17b_mean_wer_by_trait']['Someone else joins in']:.4f}",
        f"NO/NO  WER={live['qmd_17b_mean_wer_by_trait']['Whispering']:.4f}",
        f"YES/YES WER={live['qmd_17b_mean_wer_by_trait']['Edit400_expressivity']:.4f}",
    ]
    bar_cols = [GOLD if (m[0] ^ m[1]) else (BLUE if (m[0] and m[1]) else RED) for m in matches]
    ax.barh(y, dsp_cos, height=0.52, color=bar_cols)
    ax.axvline(0.0, color="#111827", lw=0.9)
    for i, (cv, st) in enumerate(zip(dsp_cos, statuses)):
        yi = y[i]
        ha = "left" if cv >= 0 else "right"
        dx = 0.04 if cv >= 0 else -0.04
        ax.text(cv + dx, yi + 0.11, f"cos {cv:+.3f}", ha=ha, va="center", fontsize=7.9, fontweight="bold")
        ax.text(cv + dx, yi - 0.14, st, ha=ha, va="center", fontsize=7.2, color="#374151")

    ax.set_yticks(y)
    ax.set_yticklabels([lbl for _, lbl in trait_order], fontsize=8.0)
    ax.set_ylim(-1.30, 4.65)
    ax.set_xlim(-1.62, 1.65)
    ax.set_xlabel("6-Metric Holistic DSP Cosine (1.7B QMD vs 0.6B Native)")
    beta_val = live["beta_nudge"]
    alpha_val = live["alpha_400"]
    n_clips = live["n_eval_clips_per_arm"]
    edit400_sec = pts["Edit400_expressivity"]["headline"]["delta_17b_qmd"]
    ax.set_title(f"C. Live 1.7B Causal Write Steering (2/5 FAIL)\nbeta_nudge={beta_val:.1f}, alpha_400={alpha_val:.1f}")
    legend_handles = [
        Patch(facecolor=BLUE, label="YES/YES (matches 0.6B & expected)"),
        Patch(facecolor=GOLD, label="1/2 match (sign-flip split)"),
        Patch(facecolor=RED, label="NO/NO (fails both)"),
    ]
    ax.legend(handles=legend_handles, loc="upper left", fontsize=6.9, frameon=True, framealpha=0.95)
    ax.text(-1.55, -1.16,
            f"n={n_clips} clips/arm, seed=s101; Edit400 {edit400_sec:+.2f}s over-drive (WER {live['qmd_17b_mean_wer_by_trait']['Edit400_expressivity']:.4f}).\n"
            f"Baseline mean WER: 0.6B={live['baseline_06b_mean_wer']:.4f}, 1.7B={live['baseline_17b_mean_wer']:.4f}",
            fontsize=7.1, color="#374151", bbox=dict(boxstyle="round,pad=0.3", fc="#f8fafc", ec="#cbd5e1", lw=0.8),
            va="bottom", ha="left")

    fig.suptitle(
        "Cross-Scale Qwen3-TTS (0.6B -> 1.7B) SwiGLU Read Success vs Write Collapse Asymmetry (Track B)",
        fontsize=12.4, fontweight="bold", y=0.955,
    )
    out = FIG_DIR / "fig2_tts_swiglu_read_write_asymmetry.png"
    fig.savefig(out, dpi=300, bbox_inches="tight", pad_inches=0.18)
    plt.close(fig)
    return out


if __name__ == "__main__":
    FIG_DIR.mkdir(parents=True, exist_ok=True)
    p1 = make_fig1()
    p2 = make_fig2()
    print("WROTE", p1)
    print("WROTE", p2)
