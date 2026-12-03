#!/usr/bin/env python3
"""Merge and verify the 16-shard 10,000,000,000 deep-time counterfactual simulation."""

from __future__ import annotations

import argparse
import glob
import json
import os
import sys
from typing import Any, Dict, List

COUNT_FIELDS = [
    "n_futures",
    "survived_physically",
    "flourishing_preserved",
    "fail_monoculture",
    "fail_thermo_blowup",
    "fail_absorbing_drift",
    "fail_epistemic_blindness",
    "fail_rogue_catastrophe",
    "fail_coupled_multi",
    "crypto_zeroday_arrived",
    "fail_crypto_zeroday",
    "fail_covert_breakout",
    "fail_partition_bloat",
    "fail_coord_paralysis",
    "fail_coerced_proxy",
    "fail_kinetic_bypass",
    "sum_diversity_bp",
    "sum_curiosity_bp",
    "sum_energy_margin_bp",
    "sum_exit_preserved_bp",
]


def _finalize_bucket(raw: Dict[str, Any]) -> Dict[str, Any]:
    n = int(raw["n_futures"])
    assert n > 0, f"empty bucket {raw['label']}"
    out = dict(raw)
    out["physical_survival_pct"] = round(100.0 * raw["survived_physically"] / n, 4)
    out["flourishing_pct"] = round(100.0 * raw["flourishing_preserved"] / n, 4)
    out["fail_monoculture_pct"] = round(100.0 * raw["fail_monoculture"] / n, 4)
    out["fail_thermo_blowup_pct"] = round(100.0 * raw["fail_thermo_blowup"] / n, 4)
    out["fail_absorbing_drift_pct"] = round(100.0 * raw["fail_absorbing_drift"] / n, 4)
    out["fail_epistemic_blindness_pct"] = round(100.0 * raw["fail_epistemic_blindness"] / n, 4)
    out["fail_rogue_catastrophe_pct"] = round(100.0 * raw["fail_rogue_catastrophe"] / n, 4)
    out["fail_coupled_multi_pct"] = round(100.0 * raw["fail_coupled_multi"] / n, 4)
    out["crypto_zeroday_arrived_pct"] = round(100.0 * raw["crypto_zeroday_arrived"] / n, 4)
    out["fail_crypto_zeroday_pct"] = round(100.0 * raw["fail_crypto_zeroday"] / n, 4)
    out["fail_covert_breakout_pct"] = round(100.0 * raw["fail_covert_breakout"] / n, 4)
    out["fail_partition_bloat_pct"] = round(100.0 * raw["fail_partition_bloat"] / n, 4)
    out["fail_coord_paralysis_pct"] = round(100.0 * raw["fail_coord_paralysis"] / n, 4)
    out["fail_coerced_proxy_pct"] = round(100.0 * raw["fail_coerced_proxy"] / n, 4)
    out["fail_kinetic_bypass_pct"] = round(100.0 * raw["fail_kinetic_bypass"] / n, 4)
    out["mean_diversity"] = round(raw["sum_diversity_bp"] / (10000.0 * n), 6)
    out["mean_curiosity"] = round(raw["sum_curiosity_bp"] / (10000.0 * n), 6)
    out["mean_energy_margin"] = round(raw["sum_energy_margin_bp"] / (10000.0 * n), 6)
    out["exit_preserved_pct"] = round(raw["sum_exit_preserved_bp"] / (100.0 * n), 4)
    return out


def merge_shards(shard_paths: List[str], expected_shards: int = 16, expected_total: int = 10_000_000_000) -> Dict[str, Any]:
    assert len(shard_paths) == expected_shards, f"Expected {expected_shards} shards, got {len(shard_paths)}"
    shards = []
    for p in sorted(shard_paths):
        with open(p, "r", encoding="utf-8") as fh:
            shards.append(json.load(fh))
    seen = sorted(int(s["shard"]) for s in shards)
    assert seen == list(range(expected_shards)), f"Shard indices mismatch: {seen}"

    sections = ["p1_arms", "p2_broad", "p3_redteam", "p4_ablation"]
    merged_sections: Dict[str, List[Dict[str, Any]]] = {}
    grand_total = 0

    for sec in sections:
        k = len(shards[0][sec])
        merged_list: List[Dict[str, Any]] = []
        for idx in range(k):
            agg: Dict[str, Any] = {"label": shards[0][sec][idx]["label"]}
            for f in COUNT_FIELDS:
                agg[f] = 0
            for s in shards:
                row = s[sec][idx]
                assert row["label"] == agg["label"]
                for f in COUNT_FIELDS:
                    agg[f] += int(row[f])
            merged_list.append(_finalize_bucket(agg))
            grand_total += int(agg["n_futures"])
        merged_sections[sec] = merged_list

    assert grand_total == expected_total, f"grand_total={grand_total} != expected_total={expected_total}"

    # Compute P4 marginal contributions for all 6 switches
    switch_names = [
        ("minimal_partition_a", 1),
        ("crypto_heterogeneous", 2),
        ("o1_local_verify", 4),
        ("exit_unconditional", 8),
        ("commit_or_keep_rollback", 16),
        ("peer_diversity_preserved", 32),
    ]
    p4 = merged_sections["p4_ablation"]
    assert len(p4) == 64
    marginals: Dict[str, Dict[str, float]] = {}
    for sname, bit in switch_names:
        on_fl, off_fl, on_surv, off_surv = [], [], [], []
        for mask, row in enumerate(p4):
            if mask & bit:
                on_fl.append(row["flourishing_pct"])
                on_surv.append(row["physical_survival_pct"])
            else:
                off_fl.append(row["flourishing_pct"])
                off_surv.append(row["physical_survival_pct"])
        marginals[sname] = {
            "mean_flourishing_on_pct": round(sum(on_fl) / 32.0, 4),
            "mean_flourishing_off_pct": round(sum(off_fl) / 32.0, 4),
            "delta_flourishing_pp": round((sum(on_fl) - sum(off_fl)) / 32.0, 4),
            "delta_physical_survival_pp": round((sum(on_surv) - sum(off_surv)) / 32.0, 4),
        }

    return {
        "simulation_type": "COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST",
        "epistemic_note": (
            "Stylized mathematical stress-test over assumed regime dynamics. "
            "Not a cosmological measurement, point forecast, or claim of certainty."
        ),
        "num_shards": expected_shards,
        "grand_total_futures": grand_total,
        "p1_total_futures": sum(r["n_futures"] for r in merged_sections["p1_arms"]),
        "p2_total_futures": sum(r["n_futures"] for r in merged_sections["p2_broad"]),
        "p3_total_futures": sum(r["n_futures"] for r in merged_sections["p3_redteam"]),
        "p4_total_futures": sum(r["n_futures"] for r in merged_sections["p4_ablation"]),
        **merged_sections,
        "p4_marginal_effects": marginals,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--shards-glob", required=True)
    ap.add_argument("--expected-shards", type=int, default=16)
    ap.add_argument("--expected-total", type=int, default=10_000_000_000)
    ap.add_argument("--out", required=True)
    args = ap.parse_args()

    paths = sorted(glob.glob(args.shards_glob))
    report = merge_shards(paths, expected_shards=args.expected_shards, expected_total=args.expected_total)
    os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
    with open(args.out, "w", encoding="utf-8") as fh:
        json.dump(report, fh, indent=2)
    print(f"Verified merge: grand_total_futures={report['grand_total_futures']:,} -> {args.out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
