#!/usr/bin/env python3
"""Generate the 2-panel Qwen3.5-35B-A3B 50% MoE pruning figure from pareto_results_qwen35_35b.json."""
import json
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "pareto_results_qwen35_35b.json"
OUT = ROOT / "fig_moe_pruning_results.png"

d = json.loads(DATA.read_text(encoding="utf-8"))
a0 = d["arms"]["arm0_stock"]
a1 = d["arms"]["arm1_cm50_greedy"]
a2 = d["arms"]["arm2_cm50_public_verify_n4"]
a3 = d["arms"]["arm3_prose50_modular_slice"]
tp = d["throughput_tok_per_s"]

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 10,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "axes.edgecolor": "#444444",
    "axes.linewidth": 0.9,
})

fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(13.2, 5.1), gridspec_kw={"width_ratios": [1.55, 1.0]})

# Panel A: Benchmark accuracy across 5 suites
suites = [
    "HumanEval+\n(n=164)",
    "LiveCodeBench\n(n=40)",
    "AIME 2025\n(n=30)",
    "MMLU-Pro\nSTEM (n=100)",
    "MMLU-Pro\nNon-STEM (n=100)",
]
stock = [
    a0["humaneval_plus_pct"],
    a0["livecodebench_pct"],
    a0["aime25_pct"],
    a0["mmlu_pro_stem_pct"],
    a0["mmlu_pro_nonstem_prose_pct"],
]
cm50 = [
    a1["humaneval_plus_pct"],
    a1["livecodebench_pct"],
    a1["aime25_pct"],
    a1["mmlu_pro_stem_pct"],
    a1["mmlu_pro_nonstem_prose_pct"],
]
cm50_v = [
    a2["humaneval_plus_arm2a_public_only_pct"],
    a2["livecodebench_arm2a_public_only_pct"],
    a2["aime25_maj4_leak_free_pct"],
    np.nan,
    np.nan,
]
prose50 = [
    np.nan,
    np.nan,
    np.nan,
    a3["mmlu_pro_stem_pct"],
    a3["mmlu_pro_nonstem_prose_pct"],
]

x = np.arange(len(suites))
w = 0.25

b0 = ax1.bar(x - w, stock, width=w, color="#4C566A", label="Stock 256 experts (34.6 GiB, N=1)")
b1 = ax1.bar(x, cm50, width=w, color="#2E86AB", label="50% Code/Math Pruned (19.6 GiB, N=1)")
b2 = ax1.bar(x[:3] + w, cm50_v[:3], width=w, color="#1B9E77", label="50% Code/Math + Public Verify (N=4)")
b3 = ax1.bar(x[3:] + w, prose50[3:], width=w, color="#D95F02", label="50% Prose Pruned (19.6 GiB, N=1)")

for bars in (b0, b1, b2, b3):
    for bar in bars:
        h = bar.get_height()
        if np.isnan(h):
            continue
        ax1.text(
            bar.get_x() + bar.get_width() / 2.0,
            h + 1.3,
            f"{h:.1f}%",
            ha="center",
            va="bottom",
            fontsize=7.6,
            color="#222222",
        )

ax1.axvline(2.5, color="#BBBBBB", linestyle="--", linewidth=1.0)
ax1.text(1.0, 99.5, "Verifiable Code & Math", ha="center", va="top", fontsize=9.2, fontweight="bold", color="#333333")
ax1.text(3.5, 99.5, "Broad Knowledge (MMLU-Pro)", ha="center", va="top", fontsize=9.2, fontweight="bold", color="#333333")

ax1.set_xticks(x)
ax1.set_xticklabels(suites, fontsize=9)
ax1.set_ylabel("Accuracy (%)")
ax1.set_ylim(0, 105)
ax1.grid(axis="y", linestyle=":", alpha=0.45)
ax1.set_axisbelow(True)
ax1.set_title("A. Accuracy: Stock vs. 50% Domain-Pruned Slices", fontsize=11, fontweight="bold", pad=34)
ax1.legend(
    loc="lower center",
    bbox_to_anchor=(0.5, 1.01),
    ncol=2,
    frameon=False,
    fontsize=8.2,
    columnspacing=1.0,
)

# Panel B: Decode throughput on 1x V100-32GB
tasks = ["AIME 2025\n(bs=10 matched)", "HumanEval+\n(bs 16→32)", "LiveCodeBench\n(bs 10→20)", "MMLU-Pro\n(bs 14→32)"]
tp_stock = [tp["arm0_aime25_b0"], tp["arm0_humaneval_b0"], tp["arm0_lcb_b0"], tp["arm0_mmlu_pro"]]
tp_cm50 = [tp["arm1_aime25_b0"], tp["arm1_humaneval_b0"], tp["arm1_lcb_b0"], tp["arm1_mmlu_pro"]]

y = np.arange(len(tasks))
h = 0.34
ax2.barh(y + h / 2, tp_stock, height=h, color="#4C566A", label="Stock (12.8–13.5 GiB CPU spill)")
ax2.barh(y - h / 2, tp_cm50, height=h, color="#2E86AB", label="50% Pruned (0 GiB spill)")

for i, (s, c) in enumerate(zip(tp_stock, tp_cm50)):
    ax2.text(s + 0.25, y[i] + h / 2, f"{s:.2f}", va="center", ha="left", fontsize=8.5, color="#444444")
    ax2.text(c + 0.25, y[i] - h / 2, f"{c:.2f} ({c/s:.2f}×)", va="center", ha="left", fontsize=8.6, fontweight="bold", color="#1A5276")

ax2.set_yticks(y)
ax2.set_yticklabels(tasks, fontsize=8.8)
ax2.invert_yaxis()
ax2.set_xlabel("Decode Throughput (tokens / s, 1× V100-32GB)")
ax2.set_xlim(0, 17.5)
ax2.grid(axis="x", linestyle=":", alpha=0.45)
ax2.set_axisbelow(True)
ax2.set_title("B. Single-V100 Throughput (W8A16)", fontsize=11, fontweight="bold", pad=10)
ax2.legend(loc="lower right", frameon=True, facecolor="white", framealpha=0.92, fontsize=8.3)

fig.suptitle("Qwen3.5-35B-A3B: Zero-Shot 50% MoE Expert Pruning (1× Tesla V100-32GB, enable_thinking=False)", fontsize=12.2, fontweight="bold", y=0.99)
plt.tight_layout(rect=[0, 0, 1, 0.95])
fig.savefig(OUT, dpi=220)
print(f"WROTE {OUT}")
