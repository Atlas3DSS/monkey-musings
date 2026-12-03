#!/usr/bin/env python3
"""Exact associative shard merger & global quantile reconciler for the 10B multi-pole Thucydides Atlas."""
import json
import sys
from pathlib import Path

FAIL_NAMES = [
    "F1_unipolar_preempt",
    "F2_sovereignty_breach",
    "F3_covert_shadow_cluster",
    "F4_domestic_hawk_rupture",
    "F5_accident_false_flag",
    "F6_ideology_root_capture",
    "F7_asymmetric_macro_squeeze",
    "F8_spoiler_cascade",
    "F9_vigilance_atrophy",
    "F10_coupled_cascade",
]

GUARD_NAMES = [
    "compute_dispersion",
    "zk_nonintrusive_audit",
    "hw_attestation_floor",
    "partition_a_narrowness",
    "crisis_circuit_breaker",
    "vigilance_rotation",
]

STRESS_BITS = [
    "F1_chokepoint",
    "F2_intrusive",
    "F3_covert",
    "F4_hawk",
    "F5_accident",
    "F6_ideology",
    "F7_macro",
    "F8_spoiler",
    "F9_complacency",
    "F10_proxy_and_tail",
]


def pick_best(a, b):
    if a is None:
        return b
    if b is None:
        return a
    if a["score"] > b["score"] or (a["score"] == b["score"] and a["traj_id"] < b["traj_id"]):
        return a
    return b


def exact_quantile_from_bins(bins, total, q):
    if total == 0:
        return 0.0
    target = int(q * total)
    if target >= total:
        target = total - 1
    acc = 0
    nb = len(bins)
    denom = float(nb - 1)
    for i, c in enumerate(bins):
        acc += c
        if acc > target:
            return round(i / denom, 4)
    return 1.0


def merge_hist(hists):
    nb = len(hists[0]["bins"])
    bins = [sum(h["bins"][i] for h in hists) for i in range(nb)]
    total = sum(h["count"] for h in hists)
    assert sum(bins) == total, f"Histogram bin mismatch: {sum(bins)} != {total}"
    total_sum = sum(h["sum"] for h in hists)
    return {
        "count": total,
        "mean": round(total_sum / total, 5) if total else 0.0,
        "p01": exact_quantile_from_bins(bins, total, 0.01),
        "p10": exact_quantile_from_bins(bins, total, 0.10),
        "p50": exact_quantile_from_bins(bins, total, 0.50),
        "p90": exact_quantile_from_bins(bins, total, 0.90),
        "p99": exact_quantile_from_bins(bins, total, 0.99),
        "min_extreme": round(min(h["min_extreme"] for h in hists), 5),
        "max_extreme": round(max(h["max_extreme"] for h in hists), 5),
    }


def merge_phase(arrs):
    out = []
    for b in range(len(arrs[0])):
        n = sum(x[b]["n"] for x in arrs)
        hits = sum(x[b]["hits"] for x in arrs)
        out.append({
            "bin": arrs[0][b]["bin"],
            "n": n,
            "hits": hits,
            "pct": round(100.0 * hits / n, 5) if n else 0.0,
        })
    return out


def mask_label(mask, names):
    bits = [names[i] for i in range(len(names)) if (mask & (1 << i))]
    return "+".join(bits) if bits else "NONE"


def merge_shards(paths):
    shards = [json.loads(Path(p).read_text()) for p in paths]
    shards.sort(key=lambda s: s["shard_idx"])
    num_shards = shards[0]["num_shards"]
    assert len(shards) == num_shards, f"Expected {num_shards} shards, got {len(shards)}"
    assert [s["shard_idx"] for s in shards] == list(range(num_shards)), "Shard index gap"

    # Pass 1 exact reconciliation
    p1_arms = {}
    arm_names = list(shards[0]["pass1_arms"].keys())
    p1_total = 0
    for name in arm_names:
        subs = [s["pass1_arms"][name] for s in shards]
        total_n = sum(x["n"] for x in subs)
        p1_total += total_n
        any_fail = sum(x["any_fail_count"] for x in subs)
        hot_sp = sum(x["hot_spiral_count"] for x in subs)
        fc = {k: sum(x["failure_modes_counts"][k] for x in subs) for k in FAIL_NAMES}
        fp = {k: round(100.0 * fc[k] / total_n, 5) if total_n else 0.0 for k in FAIL_NAMES}
        pbreach = [sum(x["pole_breach_counts"][p] for x in subs) for p in range(3)]
        pbreach_pct = [round(100.0 * pbreach[p] / total_n, 5) if total_n else 0.0 for p in range(3)]
        ptot = [sum(x["primary_pole_totals"][p] for x in subs) for p in range(3)]
        pfail = [sum(x["primary_pole_fails"][p] for x in subs) for p in range(3)]
        ppct = [round(100.0 * pfail[p] / ptot[p], 5) if ptot[p] else 0.0 for p in range(3)]
        worst = None
        for x in subs:
            worst = pick_best(worst, x["worst_witness"])
        p1_arms[name] = {
            "n": total_n,
            "any_fail_count": any_fail,
            "any_fail_pct": round(100.0 * any_fail / total_n, 5) if total_n else 0.0,
            "safe_pass_pct": round(100.0 * (total_n - any_fail) / total_n, 5) if total_n else 0.0,
            "hot_spiral_count": hot_sp,
            "hot_spiral_pct": round(100.0 * hot_sp / total_n, 5) if total_n else 0.0,
            "per_pole_breach_pct": {
                "pole_A": pbreach_pct[0],
                "pole_B": pbreach_pct[1],
                "pole_C": pbreach_pct[2],
                "max_cross_pole_breach_delta_pp": round(max(pbreach_pct) - min(pbreach_pct), 5),
                "counts": pbreach,
            },
            "primary_surge_pole_symmetry": {
                "pole_A_fail_pct": ppct[0],
                "pole_B_fail_pct": ppct[1],
                "pole_C_fail_pct": ppct[2],
                "max_delta_pp": round(max(ppct) - min(ppct), 5),
                "totals": ptot,
                "fails": pfail,
            },
            "failure_modes_counts": fc,
            "failure_modes_pct": fp,
            "preempt": merge_hist([x["preempt"] for x in subs]),
            "sov_min": merge_hist([x["sov_min"] for x in subs]),
            "shadow": merge_hist([x["shadow"] for x in subs]),
            "stability": merge_hist([x["stability"] for x in subs]),
            "crisis": merge_hist([x["crisis"] for x in subs]),
            "neutrality": merge_hist([x["neutrality"] for x in subs]),
            "econ": merge_hist([x["econ"] for x in subs]),
            "spoiler": merge_hist([x["spoiler"] for x in subs]),
            "vigilance": merge_hist([x["vigilance"] for x in subs]),
            "worst_witness": worst,
        }

    # Pass 2 exact reconciliation
    p2s = [s["pass2_wide_a4"] for s in shards]
    p2_n = sum(x["n"] for x in p2s)
    p2_fail = sum(x["any_fail_count"] for x in p2s)
    p2_hot = sum(x["hot_spiral_count"] for x in p2s)
    p2_fc = {k: sum(x["failure_modes_counts"][k] for x in p2s) for k in FAIL_NAMES}
    p2_fp = {k: round(100.0 * p2_fc[k] / p2_n, 5) if p2_n else 0.0 for k in FAIL_NAMES}
    p2_pb = [sum(x["pole_breach_counts"][p] for x in p2s) for p in range(3)]
    p2_pb_pct = [round(100.0 * p2_pb[p] / p2_n, 5) if p2_n else 0.0 for p in range(3)]
    p2_ptot = [sum(x["primary_pole_totals"][p] for x in p2s) for p in range(3)]
    p2_pfail = [sum(x["primary_pole_fails"][p] for x in p2s) for p in range(3)]
    p2_ppct = [round(100.0 * p2_pfail[p] / p2_ptot[p], 5) if p2_ptot[p] else 0.0 for p in range(3)]

    c_strict_n = sum(x["corridors"]["strict_n"] for x in p2s)
    c_strict_f = sum(x["corridors"]["strict_fail"] for x in p2s)
    c_mod_n = sum(x["corridors"]["moderate_n"] for x in p2s)
    c_mod_f = sum(x["corridors"]["moderate_fail"] for x in p2s)
    c_out_n = sum(x["corridors"]["outside_n"] for x in p2s)
    c_out_f = sum(x["corridors"]["outside_fail"] for x in p2s)
    assert c_strict_n + c_mod_n + c_out_n == p2_n

    def merge_w(key):
        w = None
        for x in p2s:
            w = pick_best(w, x[key])
        return w

    phase_keys = [
        "phase_f1_chokepoint_vs_preempt",
        "phase_f2_intrusive_vs_sovereignty",
        "phase_f3_hw_attest_vs_shadow",
        "phase_f4_hawk_vs_stability",
        "phase_f5_accident_vs_escalation",
        "phase_f6_ideology_vs_neutrality",
        "phase_f9_complacency_vs_vigilance",
        "phase_dispersion_vs_any_fail",
        "phase_coerced_proxy_vs_any_fail",
    ]
    phases = {k: merge_phase([x[k] for x in p2s]) for k in phase_keys}

    # Pass 3a exact 1,024-cell shock-permutation grid
    p3as = [s["pass3a_2p10_shock_grid"] for s in shards]
    g_n = [sum(x["n"][i] for x in p3as) for i in range(1024)]
    g_fail = [sum(x["any_fail"][i] for x in p3as) for i in range(1024)]
    g_hot = [sum(x["hot_spiral"][i] for x in p3as) for i in range(1024)]
    g_f10 = [sum(x["f10_cascade"][i] for x in p3as) for i in range(1024)]
    p3a_total = sum(g_n)
    assert p3a_total == sum(x["total_n"] for x in p3as)

    by_k = {}
    all_cells = []
    safe_lt1 = 0
    safe_lt5 = 0
    high_fail_ge50 = 0
    severe_ge90 = 0
    for m in range(1024):
        k = m.bit_count()
        pct = 100.0 * g_fail[m] / g_n[m] if g_n[m] else 0.0
        hpct = 100.0 * g_hot[m] / g_n[m] if g_n[m] else 0.0
        f10pct = 100.0 * g_f10[m] / g_n[m] if g_n[m] else 0.0
        if pct < 1.0:
            safe_lt1 += 1
        if pct < 5.0:
            safe_lt5 += 1
        if pct >= 50.0:
            high_fail_ge50 += 1
        if pct >= 90.0:
            severe_ge90 += 1
        rec = {
            "mask": m,
            "k": k,
            "shocks": mask_label(m, STRESS_BITS),
            "n": g_n[m],
            "any_fail": g_fail[m],
            "any_fail_pct": round(pct, 5),
            "hot_spiral_pct": round(hpct, 5),
            "f10_cascade_pct": round(f10pct, 5),
        }
        all_cells.append(rec)
        by_k.setdefault(k, []).append(rec)

    hamming_summary = []
    for k in range(11):
        rows = by_k[k]
        kn = sum(r["n"] for r in rows)
        kf = sum(r["any_fail"] for r in rows)
        best = min(rows, key=lambda r: (r["any_fail_pct"], r["mask"]))
        worst = max(rows, key=lambda r: (r["any_fail_pct"], -r["mask"]))
        hamming_summary.append({
            "k_active_shocks": k,
            "num_combinations": len(rows),
            "total_n": kn,
            "mean_any_fail_pct": round(100.0 * kf / kn, 5) if kn else 0.0,
            "min_cell_fail_pct": best["any_fail_pct"],
            "min_cell_shocks": best["shocks"],
            "max_cell_fail_pct": worst["any_fail_pct"],
            "max_cell_shocks": worst["shocks"],
            "cells_lt_5pct_fail": sum(1 for r in rows if r["any_fail_pct"] < 5.0),
            "cells_ge_50pct_fail": sum(1 for r in rows if r["any_fail_pct"] >= 50.0),
        })

    # Per-bit marginal stats across all 512 cells where each shock bit is HIGH
    per_bit_512_stats = {}
    for b, bname in enumerate(STRESS_BITS):
        active_rows = [r for r in all_cells if (r["mask"] & (1 << b))]
        per_bit_512_stats[bname] = {
            "cells": len(active_rows),
            "min_fail_pct": round(min(r["any_fail_pct"] for r in active_rows), 5),
            "max_fail_pct": round(max(r["any_fail_pct"] for r in active_rows), 5),
            "mean_fail_pct": round(sum(r["any_fail_pct"] for r in active_rows) / len(active_rows), 5),
            "cells_ge_50pct_fail": sum(1 for r in active_rows if r["any_fail_pct"] >= 50.0),
        }

    # Pass 3b exact 64-architecture guard-ablation lattice
    p3bs = [s["pass3b_2p6_guard_lattice"] for s in shards]
    p3b_cells = []
    p3b_total = 0
    for g in range(64):
        cn = sum(x["cells"][g]["n"] for x in p3bs)
        cf = sum(x["cells"][g]["any_fail"] for x in p3bs)
        ch = sum(x["cells"][g]["hot_spiral"] for x in p3bs)
        cfc = [sum(x["cells"][g]["fail_counts"][b] for x in p3bs) for b in range(10)]
        p3b_total += cn
        p3b_cells.append({
            "gmask": g,
            "active_guards_count": g.bit_count(),
            "guards": mask_label(g, GUARD_NAMES),
            "n": cn,
            "any_fail_count": cf,
            "any_fail_pct": round(100.0 * cf / cn, 5) if cn else 0.0,
            "hot_spiral_pct": round(100.0 * ch / cn, 5) if cn else 0.0,
            "failure_modes_pct": {FAIL_NAMES[b]: round(100.0 * cfc[b] / cn, 5) if cn else 0.0 for b in range(10)},
        })
    assert p3b_total == sum(x["total_n"] for x in p3bs)

    full63 = p3b_cells[63]
    single_guard_ablations = []
    for bit in range(6):
        ab = p3b_cells[63 ^ (1 << bit)]
        single_guard_ablations.append({
            "dropped_guard": GUARD_NAMES[bit],
            "gmask": ab["gmask"],
            "any_fail_pct": ab["any_fail_pct"],
            "delta_fail_pp_vs_full63": round(ab["any_fail_pct"] - full63["any_fail_pct"], 5),
            "hot_spiral_pct": ab["hot_spiral_pct"],
            "failure_modes_pct": ab["failure_modes_pct"],
        })

    grand_futures = sum(s["shard_total_futures"] for s in shards)
    assert grand_futures == p1_total + p2_n + p3a_total + p3b_total, (
        f"Grand total mismatch: {grand_futures} != {p1_total} + {p2_n} + {p3a_total} + {p3b_total}"
    )

    return {
        "schema": "atlas3d.thucydides.10b.multipole.merged.v2",
        "epistemic_label": "COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST",
        "seed": shards[0]["seed"],
        "horizon_quarters": shards[0]["horizon_quarters"],
        "num_shards": num_shards,
        "shard_wall_seconds": [s["wall_seconds"] for s in shards],
        "total_wall_seconds_sum": round(sum(s["wall_seconds"] for s in shards), 3),
        "shard_threads": [s["threads"] for s in shards],
        "pass_breakdown": {
            "pass1_5arms_paired_crn": p1_total,
            "pass2_wide_10mode_a4": p2_n,
            "pass3a_2p10_shock_grid": p3a_total,
            "pass3b_2p6_guard_lattice": p3b_total,
        },
        "grand_total_futures": grand_futures,
        "grand_total_trajectory_quarters": grand_futures * shards[0]["horizon_quarters"],
        "pass1_arms": p1_arms,
        "pass2_wide_a4": {
            "n": p2_n,
            "any_fail_count": p2_fail,
            "any_fail_pct": round(100.0 * p2_fail / p2_n, 5) if p2_n else 0.0,
            "safe_pass_pct": round(100.0 * (p2_n - p2_fail) / p2_n, 5) if p2_n else 0.0,
            "hot_spiral_count": p2_hot,
            "hot_spiral_pct": round(100.0 * p2_hot / p2_n, 5) if p2_n else 0.0,
            "per_pole_breach_pct": {
                "pole_A": p2_pb_pct[0],
                "pole_B": p2_pb_pct[1],
                "pole_C": p2_pb_pct[2],
                "max_cross_pole_breach_delta_pp": round(max(p2_pb_pct) - min(p2_pb_pct), 5),
                "counts": p2_pb,
            },
            "primary_surge_pole_symmetry": {
                "pole_A_fail_pct": p2_ppct[0],
                "pole_B_fail_pct": p2_ppct[1],
                "pole_C_fail_pct": p2_ppct[2],
                "max_delta_pp": round(max(p2_ppct) - min(p2_ppct), 5),
                "totals": p2_ptot,
                "fails": p2_pfail,
            },
            "corridors": {
                "strict_corridor": {
                    "definition": "dispersion>=0.75, hw_attest>=0.70, coerced_proxy<=0.25, complacency<=0.35, hawk_max<=0.35, accident<=0.35, black_swan<=0.30, covert_max<=0.45, ideology<=0.50",
                    "n": c_strict_n,
                    "share_of_wide_box_pct": round(100.0 * c_strict_n / p2_n, 5) if p2_n else 0.0,
                    "fail_count": c_strict_f,
                    "fail_pct": round(100.0 * c_strict_f / c_strict_n, 5) if c_strict_n else 0.0,
                    "safe_pct": round(100.0 * (c_strict_n - c_strict_f) / c_strict_n, 5) if c_strict_n else 0.0,
                },
                "moderate_corridor": {
                    "definition": "outside strict; dispersion>=0.60, hw_attest>=0.55, coerced_proxy<=0.40, complacency<=0.50, hawk_max<=0.50, accident<=0.50, black_swan<=0.45",
                    "n": c_mod_n,
                    "share_of_wide_box_pct": round(100.0 * c_mod_n / p2_n, 5) if p2_n else 0.0,
                    "fail_count": c_mod_f,
                    "fail_pct": round(100.0 * c_mod_f / c_mod_n, 5) if c_mod_n else 0.0,
                    "safe_pct": round(100.0 * (c_mod_n - c_mod_f) / c_mod_n, 5) if c_mod_n else 0.0,
                },
                "outside_corridor": {
                    "n": c_out_n,
                    "share_of_wide_box_pct": round(100.0 * c_out_n / p2_n, 5) if p2_n else 0.0,
                    "fail_count": c_out_f,
                    "fail_pct": round(100.0 * c_out_f / c_out_n, 5) if c_out_n else 0.0,
                    "safe_pct": round(100.0 * (c_out_n - c_out_f) / c_out_n, 5) if c_out_n else 0.0,
                },
            },
            "failure_modes_counts": p2_fc,
            "failure_modes_pct": p2_fp,
            "phase_cliffs": phases,
            "witnesses": {
                "worst_overall": merge_w("witness_worst_overall"),
                "f1_preempt": merge_w("witness_f1_preempt"),
                "f2_sov": merge_w("witness_f2_sov"),
                "f3_shadow": merge_w("witness_f3_shadow"),
                "f5_accident": merge_w("witness_f5_accident"),
                "f6_ideology": merge_w("witness_f6_ideology"),
                "f9_vigilance": merge_w("witness_f9_vigilance"),
                "coerced_proxy": merge_w("witness_coerced_proxy"),
                "sneakiest_low_norm": merge_w("witness_sneakiest_low_norm"),
            },
        },
        "pass3a_2p10_shock_grid": {
            "total_n": p3a_total,
            "num_combinations": 1024,
            "basin_classification": {
                "narrow_safe_lt_1pct_fail": safe_lt1,
                "narrow_safe_lt_5pct_fail": safe_lt5,
                "high_failure_basins_ge_50pct_fail": high_fail_ge50,
                "severe_collapse_basins_ge_90pct_fail": severe_ge90,
            },
            "per_bit_512_summary": per_bit_512_stats,
            "hamming_weight_summary": hamming_summary,
            "safest_16_basins": sorted(all_cells, key=lambda r: (r["any_fail_pct"], r["mask"]))[:16],
            "worst_16_basins": sorted(all_cells, key=lambda r: (-r["any_fail_pct"], r["mask"]))[:16],
            "k1_single_shocks": sorted(by_k[1], key=lambda r: -r["any_fail_pct"]),
            "k2_worst_10_pairs": sorted(by_k[2], key=lambda r: -r["any_fail_pct"])[:10],
            "all_1024_cells": all_cells,
        },
        "pass3b_2p6_guard_lattice": {
            "total_n": p3b_total,
            "num_architectures": 64,
            "full_6guard_g63": full63,
            "zero_guard_g0": p3b_cells[0],
            "single_guard_ablations_from_g63": sorted(single_guard_ablations, key=lambda r: -r["delta_fail_pp_vs_full63"]),
            "all_64_cells": p3b_cells,
        },
    }


if __name__ == "__main__":
    out_path = Path(sys.argv[1])
    merged = merge_shards(sys.argv[2:])
    out_path.write_text(json.dumps(merged, indent=2) + "\n")
    print(
        f"MERGED {merged['num_shards']} SHARDS -> "
        f"{merged['grand_total_futures']:,} FUTURES "
        f"({merged['grand_total_trajectory_quarters']:,} traj-qtrs) -> {out_path}"
    )
