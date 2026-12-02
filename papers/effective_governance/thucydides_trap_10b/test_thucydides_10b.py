#!/usr/bin/env python3
"""Independent verification test suite for the 10-Billion-Trajectory Thucydides Trap
Counterfactual Atlas and Pure Lean 4.36.0 Formalization.

Read-only with respect to the sealed bundle: all C++ compilation, permutation checks,
small-scale bit-invariance gates, and Lean 4 builds execute inside temporary directories,
leaving zero unlisted files in this bundle directory.
"""
import hashlib
import importlib.util
import json
import os
import re
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent
REPO_ROOT = ROOT.parent.parent

SOURCE_PINS = {
    "sovereign_dc_econ_results.json": (
        REPO_ROOT / "results/sovereign_dc_econ_proof_20261201/sovereign_dc_econ_results.json",
        "25da36d05f91383bee2280ed2768a6090765e473a421b48ab5ace938b2f9aa85",
    ),
    "calibration_summary.json": (
        REPO_ROOT / "results/b300_sm103a_agentx_calibration_20261201/calibration_summary.json",
        "e63bc5a773b0faa3618261cd525fc411ad8b5558ca6c4dbfe3fd94dd9bacfcf3",
    ),
    "census_summary_10family.json": (
        REPO_ROOT / "results/moe_law_census_20261201/census_summary_10family.json",
        "c1bede758672dc704c3dddc40cad35ce6aa0ff1a097323d3cb4fc78387d143a5",
    ),
    "llama405b_1791_results.json": (
        REPO_ROOT / "results/manifold_atlas_llama405b_1791/llama405b_1791_results.json",
        "a561515af0f7cd58c2139ed12506f7545c40e61ceea649e25ae4a8b15c62bd31",
    ),
    "demo_results_2034.json": (
        REPO_ROOT / "results/ledger_constitution_2034/demo_results_2034.json",
        "70a1da065fa8b200f4f2e9852fcaaf564e413b0ced1ef9fc886842346b67133d",
    ),
}

EXPECTED_THEOREMS = [
    "ThucydidesTrap.unipolar_chokepoint_first_strike_dominates",
    "ThucydidesTrap.intrusive_inspection_forces_sovereignty_defection",
    "ThucydidesTrap.ideological_root_capture_fractures_treaty",
    "ThucydidesTrap.covert_shadow_cluster_breaks_unattested_treaty",
    "ThucydidesTrap.complacency_atrophy_opens_blindspot",
    "ThucydidesTrap.bilateral_exclusion_creates_third_pole_spoiler",
    "ThucydidesTrap.protocol_power_blind_permutation_symmetry",
    "ThucydidesTrap.zk_partition_a_protects_domestic_sovereignty",
    "ThucydidesTrap.historical_achievement_non_erasure",
    "ThucydidesTrap.distributed_compute_kills_first_strike_payoff",
    "ThucydidesTrap.unconditional_non_humiliating_exit_preserves_assets",
    "ThucydidesTrap.crisis_circuit_breaker_blocks_single_fault_spiral",
    "ThucydidesTrap.cross_pole_bridge_preserves_model_pluralism",
    "ThucydidesTrap.safe_corridor_step_preserves_basin",
    "ThucydidesTrap.safe_corridor_invariant_all_n",
    "ThucydidesTrap.single_guard_drop_reaches_collapse_basin",
    "ThucydidesTrap.empirical_silicon_cost_dilution_witness",
    "ThucydidesTrap.verified_10b_atlas_reconciliation_witness",
    "ThucydidesTrap.exogenous_kinetic_dispute_escapes_compute_mechanism",
    "ThucydidesTrap.correlated_tcb_bug_breaks_zk_and_attestation_guarantees",
    "ThucydidesTrap.coerced_proxy_humans_defeat_multi_pole_quorum",
]

# Generic leak and hygiene regexes (no literal private infrastructure identifiers embedded).
FORBIDDEN_LEAK_PATTERNS = [
    r"/home/[a-zA-Z0-9_.-]+",
    r"/mnt/[a-zA-Z0-9_.-]+",
    r"\batt-[0-9a-f]{8}\b",
    r"\bjob-[0-9]{10}-[0-9a-f]{6}\b",
    r"#[12][0-9]{3}\b",
    r"\bVast\s*#?\d{6,}\b",
    r"\bsh[i]tty\b",
]


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def load_merger():
    spec = importlib.util.spec_from_file_location("merge_shards_10b", ROOT / "merge_shards_10b.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


class TestThucydides10BAtlas(unittest.TestCase):
    def test_01_empirical_source_pins_verified(self):
        for name, (path, expected) in SOURCE_PINS.items():
            self.assertTrue(path.exists(), f"Missing empirical source {name}: {path}")
            self.assertEqual(sha256_file(path), expected, f"SHA-256 drift in {name}")

    def test_02_exact_10b_shard_reconciliation_in_memory(self):
        merged_path = ROOT / "thucydides_10b_merged_report.json"
        self.assertTrue(merged_path.exists(), "Missing merged 10B report")
        merged = json.loads(merged_path.read_text())

        self.assertEqual(merged["epistemic_label"], "COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST")
        self.assertEqual(merged["horizon_quarters"], 40)
        self.assertEqual(merged["num_shards"], 16)
        self.assertEqual(merged["grand_total_futures"], 10_000_000_000)
        self.assertEqual(merged["grand_total_trajectory_quarters"], 400_000_000_000)
        self.assertEqual(merged["pass_breakdown"], {
            "pass1_5arms_paired_crn": 2_000_000_000,
            "pass2_wide_10mode_a4": 6_000_000_000,
            "pass3a_2p10_shock_grid": 1_024_000_000,
            "pass3b_2p6_guard_lattice": 976_000_000,
        })

        shard_paths = sorted((ROOT / "shards").glob("shard_*.json"))
        self.assertEqual(len(shard_paths), 16)
        remerged = load_merger().merge_shards([str(p) for p in shard_paths])
        self.assertEqual(remerged, merged, "In-memory re-merge diverged from saved thucydides_10b_merged_report.json")

    def test_03_multipole_asymmetry_vs_symmetric_binding(self):
        merged = json.loads((ROOT / "thucydides_10b_merged_report.json").read_text())
        p1 = merged["pass1_arms"]
        expected_arms = {
            "A0_unipolar_chokepoint",
            "A1_classical_bilateral_arms_ctrl",
            "A2_open_compute_plus_hotline",
            "A3_zk_treaty_no_dispersion",
            "A4_full_symmetric_fractal",
        }
        self.assertEqual(set(p1.keys()), expected_arms)
        for arm, row in p1.items():
            self.assertEqual(row["n"], 400_000_000)

        # Genuine multi-pole asymmetry in A0 (incumbent A lower pole breach than B/C)
        pb_a0 = p1["A0_unipolar_chokepoint"]["per_pole_breach_pct"]
        self.assertLess(pb_a0["pole_A"] + 5.0, pb_a0["pole_B"])
        self.assertLess(pb_a0["pole_A"] + 5.0, pb_a0["pole_C"])

        # Non-strawman A1 bilateral treaty: positive survival AND genuine Pole C exclusion asymmetry
        a1 = p1["A1_classical_bilateral_arms_ctrl"]
        self.assertGreater(a1["safe_pass_pct"], 1.0, "A1 bilateral arms control must not be a 0%-survival strawman")
        pb_a1 = a1["per_pole_breach_pct"]
        self.assertGreater(pb_a1["pole_C"], pb_a1["pole_A"] + 15.0)
        self.assertGreater(pb_a1["pole_C"], pb_a1["pole_B"] + 15.0)
        self.assertLess(abs(pb_a1["pole_A"] - pb_a1["pole_B"]), 0.25)

        # Symmetric regimes (A2, A3, A4) exhibit identical pole breach rates within Monte Carlo error
        for sym_arm in ("A2_open_compute_plus_hotline", "A3_zk_treaty_no_dispersion", "A4_full_symmetric_fractal"):
            pb = p1[sym_arm]["per_pole_breach_pct"]
            self.assertLess(pb["max_cross_pole_breach_delta_pp"], 0.10, f"Pole asymmetry in {sym_arm}: {pb}")

        # Full symmetric fractal strictly outperforms incomplete architectures in good-faith regime
        a4 = p1["A4_full_symmetric_fractal"]
        self.assertGreater(a4["any_fail_pct"], 1.0, "Even A4 in good-faith stress must exhibit non-zero failure")
        self.assertLess(a4["hot_spiral_pct"], 1.0)
        for other in ("A0_unipolar_chokepoint", "A1_classical_bilateral_arms_ctrl", "A2_open_compute_plus_hotline", "A3_zk_treaty_no_dispersion"):
            self.assertGreater(p1[other]["any_fail_pct"], a4["any_fail_pct"] + 50.0)

    def test_04_pass2_corridors_coerced_proxy_and_pass3_lattices(self):
        merged = json.loads((ROOT / "thucydides_10b_merged_report.json").read_text())
        p2 = merged["pass2_wide_a4"]
        self.assertEqual(p2["n"], 6_000_000_000)

        # True multi-pole symmetry across 6B wide draws (both pole breach and primary surge pole)
        self.assertLess(p2["per_pole_breach_pct"]["max_cross_pole_breach_delta_pp"], 0.02)
        self.assertLess(p2["primary_surge_pole_symmetry"]["max_delta_pp"], 0.02)
        self.assertGreater(p2["per_pole_breach_pct"]["pole_A"], 5.0)

        # High-failure collapse basins dominate wide unconstrained draws; strict corridor is narrow
        c_strict = p2["corridors"]["strict_corridor"]
        c_mod = p2["corridors"]["moderate_corridor"]
        c_out = p2["corridors"]["outside_corridor"]
        self.assertGreater(p2["any_fail_pct"], 55.0, "Wide adversarial draws must break A4 across most of space")
        self.assertLess(c_strict["fail_pct"], 0.05)
        self.assertLess(c_strict["fail_pct"], c_mod["fail_pct"])
        self.assertLess(c_mod["fail_pct"], c_out["fail_pct"])
        self.assertGreater(c_out["fail_pct"], 70.0)

        # Hardware attestation phase cliff strictly lowers F3 shadow defection
        att_curve = p2["phase_cliffs"]["phase_f3_hw_attest_vs_shadow"]
        self.assertGreater(att_curve[0]["pct"], att_curve[9]["pct"] + 45.0)

        # Coerced proxy-humans phase cliff monotonically drives A4 toward collapse
        cp_curve = p2["phase_cliffs"]["phase_coerced_proxy_vs_any_fail"]
        self.assertGreater(cp_curve[9]["pct"], cp_curve[0]["pct"] + 40.0)
        self.assertGreater(cp_curve[9]["pct"], 95.0)
        self.assertIsNotNone(p2["witnesses"]["coerced_proxy"])

        # Pass 3a: all 1,024 shock combinations populated with 1,000,000 each
        p3a = merged["pass3a_2p10_shock_grid"]
        self.assertEqual(p3a["total_n"], 1_024_000_000)
        self.assertEqual(len(p3a["all_1024_cells"]), 1024)
        for cell in p3a["all_1024_cells"]:
            self.assertEqual(cell["n"], 1_000_000)
        self.assertLess(p3a["all_1024_cells"][0]["any_fail_pct"], 0.05)
        self.assertGreater(p3a["all_1024_cells"][1023]["any_fail_pct"], 99.9)
        self.assertEqual(len(p3a["per_bit_512_summary"]), 10)

        # Pass 3b: all 64 guard architectures populated with 15,250,000 each; all 6 guards load-bearing
        p3b = merged["pass3b_2p6_guard_lattice"]
        self.assertEqual(p3b["total_n"], 976_000_000)
        self.assertEqual(len(p3b["all_64_cells"]), 64)
        for cell in p3b["all_64_cells"]:
            self.assertEqual(cell["n"], 15_250_000)
        self.assertEqual(len(p3b["single_guard_ablations_from_g63"]), 6)
        for ab in p3b["single_guard_ablations_from_g63"]:
            self.assertGreater(ab["delta_fail_pp_vs_full63"], 20.0, f"Guard not load-bearing: {ab}")

    def test_05_cpp_permutation_and_bit_invariance_1t_vs_4t_vs_4shard(self):
        with tempfile.TemporaryDirectory() as td:
            tdp = Path(td)
            bin_path = tdp / "sim_test"
            comp = subprocess.run(
                [
                    "g++", "-O3", "-std=c++20", "-fopenmp", "-ffp-contract=off",
                    "-Wall", "-Wextra", "-o", str(bin_path), str(ROOT / "sim_10b_thucydides.cpp"),
                ],
                check=True,
                capture_output=True,
                text=True,
            )
            self.assertEqual(comp.stderr.strip(), "", f"Compiler warnings: {comp.stderr}")

            # 1) Exact S_3 pole-permutation invariance on A4 AND real asymmetry on A0/A1
            perm = subprocess.run([str(bin_path), "--check-permutation"], check=True, capture_output=True, text=True)
            self.assertIn("sym_A4_bit_exact=10000/10000", perm.stdout)

            # 2) Bit-exact invariance across 1t, 4t, and 4-shard merges
            args = ["2000", "30000", "8", "80"]
            env1 = {**os.environ, "OMP_NUM_THREADS": "1"}
            env4 = {**os.environ, "OMP_NUM_THREADS": "4"}
            subprocess.run([str(bin_path), str(tdp / "s1.json"), *args, "0", "1"], env=env1, check=True, capture_output=True)
            subprocess.run([str(bin_path), str(tdp / "s4.json"), *args, "0", "1"], env=env4, check=True, capture_output=True)
            for s in range(4):
                subprocess.run([str(bin_path), str(tdp / f"sh{s}.json"), *args, str(s), "4"], env=env4, check=True, capture_output=True)

            mod = load_merger()
            m1 = mod.merge_shards([str(tdp / "s1.json")])
            m4 = mod.merge_shards([str(tdp / "s4.json")])
            ms4 = mod.merge_shards([str(tdp / f"sh{s}.json") for s in range(4)])
            for d in (m1, m4, ms4):
                for k in ("shard_wall_seconds", "total_wall_seconds_sum", "shard_threads", "num_shards"):
                    d.pop(k, None)
            self.assertEqual(m1, m4)
            self.assertEqual(m1, ms4)

    def test_06_lean4_clean_build_and_pure_core_axioms(self):
        elan_bin = Path.home() / ".elan/bin"
        env = dict(os.environ)
        if elan_bin.exists():
            env["PATH"] = f"{elan_bin}:{env.get('PATH', '')}"
        lean_src = ROOT / "lean4"
        with tempfile.TemporaryDirectory() as td:
            tdp = Path(td)
            for fname in ("lean-toolchain", "lakefile.lean", "lake-manifest.json", "ThucydidesTrap.lean", "CheckAxioms.lean"):
                src = lean_src / fname
                self.assertTrue(src.exists(), f"Missing Lean file {src}")
                (tdp / fname).write_bytes(src.read_bytes())

            body = (tdp / "ThucydidesTrap.lean").read_text()
            code_only = re.sub(r"/-.*?-/", "", body, flags=re.S)
            code_only = re.sub(r"--[^\n]*", "", code_only)
            self.assertNotRegex(code_only, r"\bsorry\b")
            self.assertNotRegex(code_only, r"\badmit\b")
            self.assertNotRegex(code_only, r"(?m)^\s*axiom\b", msg="Custom axiom found in ThucydidesTrap.lean")

            build = subprocess.run(["lake", "build"], cwd=tdp, env=env, capture_output=True, text=True)
            self.assertEqual(build.returncode, 0, f"lake build failed:\n{build.stdout}\n{build.stderr}")
            self.assertNotIn("warning:", build.stdout + build.stderr)

            chk = subprocess.run(["lake", "env", "lean", "CheckAxioms.lean"], cwd=tdp, env=env, capture_output=True, text=True)
            self.assertEqual(chk.returncode, 0, f"CheckAxioms failed:\n{chk.stdout}\n{chk.stderr}")
            out = chk.stdout
            self.assertNotIn("sorryAx", out)
            self.assertNotIn("Classical.choice", out)
            for thm in EXPECTED_THEOREMS:
                self.assertIn(f"'{thm}'", out)
            for line in out.strip().splitlines():
                if "depends on axioms:" in line:
                    ax = line.split("depends on axioms:")[1].strip()
                    self.assertIn(ax, {"[propext]", "[propext, Quot.sound]", "[Quot.sound]"}, f"Unexpected axiom: {line}")

            saved = (lean_src / "VERIFICATION.txt").read_text().strip()
            self.assertEqual(saved, out.strip())

    def test_07_bundle_wide_hygiene_and_epistemic_labels(self):
        paper = (ROOT / "THUCYDIDES_TRAP_SYMMETRIC_BINDING.md").read_text()
        self.assertIn("Status: Pre-Release — Open Request for Independent Validation and Due Diligence", paper)
        self.assertIn("Atlas 3D", paper)
        self.assertIn("CC0 1.0 Universal", paper)
        self.assertIn("Apache-2.0", paper)
        self.assertIn("COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST", paper)
        self.assertIn("## Epistemic Boundaries & Limitations", paper)
        self.assertIn("10,000,000,000", paper)
        self.assertIn("400,000,000,000", paper)

        # Scan EVERY text/code/JSON artifact in the sealed bundle for internal leaks or profanity
        scan_suffixes = {".md", ".cpp", ".py", ".sh", ".lean", ".json", ".txt"}
        for p in sorted(ROOT.rglob("*")):
            if not p.is_file() or p.suffix not in scan_suffixes:
                continue
            if "__pycache__" in p.parts:
                continue
            text = p.read_text(errors="replace")
            rel = p.relative_to(ROOT).as_posix()
            for pat in FORBIDDEN_LEAK_PATTERNS:
                if p.name == "test_thucydides_10b.py" and pat in text:
                    continue
                self.assertIsNone(
                    re.search(pat, text, re.IGNORECASE),
                    f"Hygiene/leak pattern {pat!r} matched in {rel}!",
                )

    def test_08_sha256sums_complete_and_zero_unlisted(self):
        self.assertFalse((ROOT / "lean4/.lake").exists(), "Unlisted lean4/.lake build cache must not exist in sealed bundle")
        sums_path = ROOT / "SHA256SUMS.txt"
        self.assertTrue(sums_path.exists(), "Missing SHA256SUMS.txt")
        lines = [ln.strip() for ln in sums_path.read_text().splitlines() if ln.strip()]
        listed = set()
        for ln in lines:
            digest, rel = ln.split("  ", 1)
            p = ROOT / rel
            self.assertTrue(p.exists(), f"Missing listed file {rel}")
            self.assertEqual(sha256_file(p), digest, f"SHA-256 mismatch for {rel}")
            listed.add(rel)

        actual = set()
        for p in ROOT.rglob("*"):
            if not p.is_file():
                continue
            rel = p.relative_to(ROOT).as_posix()
            if rel == "SHA256SUMS.txt" or "__pycache__" in rel.split("/"):
                continue
            actual.add(rel)
        self.assertEqual(actual, listed, f"Unlisted/missing files: unlisted={actual - listed}, missing={listed - actual}")


if __name__ == "__main__":
    unittest.main()
