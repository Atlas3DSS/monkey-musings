#!/usr/bin/env python3
"""Unit, physics, red-team, Lean, and archive verification suite for the deep-time bundle."""

from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
import tempfile
import unittest

from merge_and_verify_10b import merge_shards

HERE = os.path.dirname(os.path.abspath(__file__))
CPP_PATH = os.path.join(HERE, "sim_10b_deep_time.cpp")


class DeepTime10BTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.tmpdir = tempfile.TemporaryDirectory()
        cls.bin_path = os.path.join(cls.tmpdir.name, "sim_10b_test")
        subprocess.run(
            [
                "g++", "-O3", "-std=c++20", "-fopenmp", "-ffp-contract=off",
                "-Wall", "-Wextra", "-Werror", "-Wunused",
                CPP_PATH, "-o", cls.bin_path,
            ],
            check=True,
        )

    @classmethod
    def tearDownClass(cls) -> None:
        cls.tmpdir.cleanup()

    def test_bit_invariance_1t_vs_4t(self) -> None:
        out_1t = os.path.join(self.tmpdir.name, "shard0_1t.json")
        out_4t = os.path.join(self.tmpdir.name, "shard0_4t.json")
        subprocess.run([self.bin_path, "--shard", "0", "--scale-div", "3125", "--threads", "1", "--out", out_1t], check=True)
        subprocess.run([self.bin_path, "--shard", "0", "--scale-div", "3125", "--threads", "4", "--out", out_4t], check=True)
        with open(out_1t, encoding="utf-8") as f1, open(out_4t, encoding="utf-8") as f4:
            d1 = json.load(f1)
            d4 = json.load(f4)
        d1.pop("threads_used")
        d4.pop("threads_used")
        self.assertEqual(d1, d4)
        self.assertEqual(d1["simulation_type"], "COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST")
        self.assertEqual(d1["shard_total_futures"], 200_000)

    def test_regime_physics_and_active_redteam_basins(self) -> None:
        shard_paths = []
        for s in range(16):
            p = os.path.join(self.tmpdir.name, f"s_{s}.json")
            subprocess.run([self.bin_path, "--shard", str(s), "--scale-div", "15625", "--threads", "4", "--out", p], check=True)
            shard_paths.append(p)
        report = merge_shards(shard_paths, expected_shards=16, expected_total=640_000)
        self.assertEqual(report["grand_total_futures"], 640_000)
        p1 = {r["label"]: r for r in report["p1_arms"]}
        self.assertIn("REGIME_A1_SINGLETON_ADAPTIVE_SUBPANELS", p1)
        self.assertIn("REGIME_B1_PARTIAL_TREATY_ANARCHY", p1)
        self.assertGreater(p1["REGIME_C_STAR_HARDENED_FRACTAL"]["flourishing_pct"], 55.0)
        self.assertLess(p1["REGIME_C0_BLOATED_PARTITION_A"]["flourishing_pct"], 5.0)

        p3 = {r["label"]: r for r in report["p3_redteam"]}
        base_f = p3["RT01_BASELINE_SAFE_CORRIDOR"]["flourishing_pct"]
        # RT12, RT13, RT16 must all actively degrade C* relative to RT01 (zero no-op red teams!)
        self.assertLess(p3["RT12_EXTREME_LIGHT_CONE_FRAGMENTATION"]["flourishing_pct"], base_f - 5.0)
        self.assertLess(p3["RT13_HIGH_ROGUE_CATALYSIS_STRESS"]["flourishing_pct"], base_f - 5.0)
        self.assertLess(p3["RT16_SYBIL_LINEAGE_SPLITTING"]["flourishing_pct"], base_f - 5.0)
        # Coerced proxy-humans & kinetic bypass ([B2]) must sharply degrade unguarded configurations
        self.assertLess(p3["RT21_COERCED_PROXY_HUMANS_SINGLE_SIGNER"]["flourishing_pct"], base_f - 15.0)
        self.assertLess(p3["RT23_KINETIC_BYPASS_UNDEFENDED"]["flourishing_pct"], base_f - 15.0)

    def test_sealed_bundle_and_lean_verification(self) -> None:
        if os.environ.get("VERIFY_SEALED_BUNDLE") != "1":
            self.skipTest("Set VERIFY_SEALED_BUNDLE=1 after full 10B seal to validate final bundle")
        with open(os.path.join(HERE, "deep_time_10b_merged_report.json"), encoding="utf-8") as fh:
            merged = json.load(fh)
        self.assertEqual(merged["grand_total_futures"], 10_000_000_000)

        sums_path = os.path.join(HERE, "SHA256SUMS.txt")
        self.assertTrue(os.path.exists(sums_path))
        listed = []
        with open(sums_path, encoding="utf-8") as fh:
            for line in fh:
                digest, rel = line.strip().split(None, 1)
                listed.append(rel)
                h = hashlib.sha256()
                with open(os.path.join(HERE, rel), "rb") as tf:
                    h.update(tf.read())
                self.assertEqual(h.hexdigest(), digest, f"SHA mismatch: {rel}")

        on_disk = []
        for root, dirs, files in os.walk(HERE):
            self.assertNotIn(".lake", dirs)
            for fn in files:
                rel = os.path.relpath(os.path.join(root, fn), HERE)
                if rel != "SHA256SUMS.txt":
                    on_disk.append(rel)
        self.assertEqual(sorted(listed), sorted(on_disk))

        # Clean temp-dir Lean 4.36.0 build check (no mutation to bundle)
        elan_bin = shutil.which("elan") or os.path.expanduser("~/.elan/bin/elan")
        if os.path.exists(elan_bin):
            lean_tmp = os.path.join(self.tmpdir.name, "lean_chk")
            shutil.copytree(os.path.join(HERE, "lean4"), lean_tmp)
            subprocess.run([elan_bin, "run", "leanprover/lean4:v4.36.0", "lake", "build"], cwd=lean_tmp, check=True)
            res = subprocess.run(
                [elan_bin, "run", "leanprover/lean4:v4.36.0", "lake", "env", "lean", "CheckAxioms.lean"],
                cwd=lean_tmp, check=True, capture_output=True, text=True,
            )
            self.assertNotIn("sorryAx", res.stdout)


if __name__ == "__main__":
    unittest.main()
