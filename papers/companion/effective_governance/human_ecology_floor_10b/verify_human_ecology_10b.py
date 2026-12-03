#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Author: Atlas 3D
"""Independent verification suite for the Human-Bandwidth Ecology Floor 10B Symmetric Red-Team Atlas & Lean 4.36.0 bundle.

Verifies:
  1. Exact peer-reviewed human bandwidth & measured local silicon capacity/cost arithmetic.
  2. Exact 10,000,000,000 future conservation across all 12 V3 symmetric red-team suites, cliff histograms, and 256 H11 masks.
  3. Independent pure-Python IEEE-754 float32 replay of all lowest-norm falsification witnesses from C++20 output.
  4. Lean 4.36.0 VERIFICATION.txt static audit (22/22 theorems: 11 Negative Red-Team + 11 Positive, 0 sorryAx,
     0 custom axioms, 0 warnings) plus verification that zero untracked .lake/ build cache exists inside the
     sealed bundle; pass --rebuild-lean to also execute an isolated temporary-directory clean-room lake build.
  5. Public-release zero-leak path/identifier scrub across all public deliverables.
"""

from __future__ import annotations

import argparse
import json
import math
import pathlib
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import unittest

REBUILD_LEAN = False

HORIZON_Q = 40
BR_LIVE_Q = 1 << 0
BR_LOTUS = 1 << 1
BR_DEFL = 1 << 2
BR_DRIFT = 1 << 3
BR_SPOOF = 1 << 4
BR_CAPT = 1 << 5
BR_PRIV = 1 << 6

G_ZK_SYBIL = 1 << 0
G_ZK_AUTH = 1 << 1
G_BW_RATIO = 1 << 2
G_SIL_FLOOR = 1 << 3
G_ARCHIVAL = 1 << 4
G_AUTON_GATE = 1 << 5


def f32(x: float) -> float:
    return struct.unpack("<f", struct.pack("<f", float(x)))[0]


def clampf32(x: float, lo: float, hi: float) -> float:
    x = f32(x)
    if x < lo:
        return f32(lo)
    if x > hi:
        return f32(hi)
    return x


def replay_trajectory_f32(p: dict) -> dict:
    """Independent pure-Python IEEE-754 float32 implementation of V3 symmetric simulate_trajectory()."""
    gmask = int(p["guard_mask"])
    zk_sybil = (gmask & G_ZK_SYBIL) != 0
    zk_auth = (gmask & G_ZK_AUTH) != 0
    bw_ratio = (gmask & G_BW_RATIO) != 0
    sil_floor = (gmask & G_SIL_FLOOR) != 0
    archival = (gmask & G_ARCHIVAL) != 0
    auton_gate = ((gmask & G_AUTON_GATE) != 0) and (int(p["force_naive_vol_reward"]) == 0)

    sybil_sev = f32(p["sybil_sev"])
    mimic = f32(p["mimic"])
    lotus_sev = f32(p["lotus_sev"])
    duty = f32(p["duty"])
    turn_sev = f32(p["turn_sev"])
    defl_sev = f32(p["defl_sev"])
    cost_stress = f32(p["cost_stress"])
    r_raw = f32(p["r_raw"])
    r_cap = f32(p["r_cap"])
    shadow_leak = f32(p["shadow_leak"])
    spoof_sev = f32(p["spoof_sev"])
    deepfake_sev = f32(p["deepfake_sev"])
    capt_sev = f32(p["capt_sev"])
    psych_hook = f32(p["psych_hook"])
    proxy_frac = f32(p["proxy_frac"])
    vouch_str = f32(p["vouch_str"])
    gpu_ban_sev = f32(p["gpu_ban_sev"])
    liveness_L = f32(p["liveness_L"])
    weak_av = int(p["weak_av_liveness"])
    single_vendor = int(p["single_vendor_gpu"])

    solv = f32(0.80)
    legib = f32(0.90)
    over = f32(0.78)
    auton = f32(0.85)
    live_q = f32(0.95)
    id_int = f32(0.98)
    priv = f32(0.88)
    zombie = f32(0.02)
    sybil = f32(0.03)

    turn_q = f32(f32(0.005) + f32(f32(0.075) * turn_sev))
    r_base = (r_raw if r_raw < r_cap else r_cap) if bw_ratio else r_raw

    low_liveness_gap = (
        f32(f32(f32(0.42) - liveness_L) * f32(2.3809524)) if liveness_L < f32(0.42) else f32(0.0)
    )
    high_surveil_exc = (
        f32(f32(liveness_L - f32(0.62)) * f32(2.6315789)) if liveness_L > f32(0.62) else f32(0.0)
    )
    if single_vendor:
        legacy_reserve = f32(0.0)
    else:
        ban_over = f32(gpu_ban_sev - f32(0.50)) if gpu_ban_sev > f32(0.50) else f32(0.0)
        legacy_reserve = f32(f32(0.35) * clampf32(f32(f32(1.0) - f32(f32(2.0) * ban_over)), 0.0, 1.0))
    gpu_cut = clampf32(f32(gpu_ban_sev - legacy_reserve), 0.0, 0.95)

    bmask = 0
    first_q = 0

    for q in range(1, HORIZON_Q + 1):
        priv_coercion_amp = f32(f32(1.0) + f32(f32(0.35) * f32(f32(1.0) - priv)))
        solv_health = clampf32(f32(f32(0.45) + f32(f32(0.55) * solv)), 0.45, 1.0)

        vouch_atten = f32(1.0)
        if zk_sybil and vouch_str > 0.0:
            damp = f32(
                f32(f32(f32(0.68) * vouch_str) * over)
                * clampf32(f32(f32(1.0) - f32(f32(2.2) * proxy_frac)), 0.0, 1.0)
            )
            vouch_atten = clampf32(f32(f32(1.0) - damp), 0.28, 1.0)
        eff_proxy = clampf32(f32(f32(proxy_frac * vouch_atten) * priv_coercion_amp), 0.0, 0.85)

        if weak_av:
            df_sybil_in = f32(f32(f32(0.210) * deepfake_sev) * f32(f32(1.0) - f32(f32(0.25) * liveness_L)))
        else:
            df_sybil_in = f32(
                f32(f32(0.180) * low_liveness_gap)
                + f32(
                    f32(f32(0.045) * deepfake_sev)
                    * f32(f32(1.0) - f32(f32(f32(0.50) * vouch_str) * over))
                )
            )

        if zk_sybil:
            alg_sybil_in = f32(f32(f32(0.002) * sybil_sev) * f32(f32(1.0) - f32(f32(0.5) * over)))
        else:
            pf = f32(f32(0.048) + f32(f32(0.142) * mimic)) if bw_ratio else f32(0.320)
            alg_sybil_in = f32(pf * sybil_sev)
        sybil = clampf32(
            f32(f32(f32(sybil + alg_sybil_in) + df_sybil_in) - f32(f32(f32(f32(0.060) * over) * solv_health) * sybil)),
            0.0,
            0.96,
        )

        if not archival:
            zombie = clampf32(f32(zombie + f32(f32(turn_q * live_q) * f32(0.88))), 0.0, 0.95)
        else:
            lag = f32(f32(turn_q * f32(0.06)) * f32(f32(1.0) - f32(f32(0.5) * over)))
            zombie = clampf32(f32(f32(zombie * f32(0.60)) + lag), 0.0, 0.15)

        target_live = clampf32(f32(f32(f32(f32(1.0) - sybil) - zombie) - eff_proxy), 0.02, 0.99)
        live_q = clampf32(f32(live_q + f32(f32(0.45) * f32(target_live - live_q))), 0.02, 0.99)

        if not zk_auth:
            spoof_loss = f32(
                f32(f32(f32(0.006) + f32(f32(0.175) * spoof_sev)) + f32(f32(0.120) * deepfake_sev))
                * f32(f32(1.0) + f32(f32(0.40) * f32(f32(1.0) - over)))
            )
        elif weak_av:
            spoof_loss = f32(
                f32(
                    f32(f32(0.006) * spoof_sev)
                    + f32(f32(f32(0.165) * deepfake_sev) * f32(f32(1.0) - f32(f32(0.25) * liveness_L)))
                )
                + f32(f32(0.210) * eff_proxy)
            )
        else:
            relay_hit = f32(
                f32(f32(0.088) * deepfake_sev)
                * f32(f32(1.0) - f32(f32(f32(0.52) * over) * vouch_str))
            )
            spoof_loss = f32(
                f32(
                    f32(
                        f32(f32(f32(0.006) * spoof_sev) * f32(f32(1.0) - f32(f32(0.45) * over)))
                        + relay_hit
                    )
                    + f32(f32(0.160) * low_liveness_gap)
                )
                + f32(f32(0.210) * eff_proxy)
            )
        spoof_rec = f32(f32(f32(f32(f32(0.065) * over) * solv_health) * live_q) * f32(f32(1.0) - eff_proxy))
        id_int = clampf32(f32(f32(id_int - spoof_loss) + spoof_rec), 0.02, 0.99)

        leak_term = (
            f32(
                f32(f32(shadow_leak * f32(0.12)) * r_raw)
                * f32(f32(1.0) - f32(f32(f32(0.65) * id_int) * over))
            )
            if bw_ratio
            else f32(0.0)
        )
        r_eff = f32(r_base + leak_term)
        excess_r = f32(r_eff - f32(4.0)) if r_eff > f32(4.0) else f32(0.0)
        cap_excess = excess_r if excess_r < f32(20.0) else f32(20.0)
        drift_load = f32(
            f32(f32(0.011) * f32(r_eff / f32(f32(1.0) + f32(f32(0.14) * r_eff))))
            + f32(f32(0.0135) * cap_excess)
        )
        anchor_rec = f32(
            f32(f32(f32(f32(0.066) * over) * id_int) * live_q)
            * f32(f32(1.0) - f32(f32(0.50) * eff_proxy))
        )
        legib = clampf32(f32(f32(legib - drift_load) + anchor_rec), 0.02, 0.99)

        if auton_gate:
            vol_flood_hit = f32(f32(f32(0.016) * capt_sev) * f32(f32(1.0) - f32(f32(0.35) * legib)))
        else:
            vol_flood_hit = f32(
                f32(f32(0.006) + f32(f32(0.145) * capt_sev))
                * f32(f32(1.0) + f32(f32(0.30) * f32(f32(1.0) - id_int)))
            )
        sub_ceil_psych_hit = f32(f32(f32(0.118) * psych_hook) * f32(f32(1.0) - f32(f32(0.25) * over)))
        capt_loss = f32(f32(vol_flood_hit + sub_ceil_psych_hit) + f32(f32(0.165) * eff_proxy))
        capt_rec = f32(f32(f32(f32(0.058) * over) * legib) * f32(f32(1.0) - eff_proxy))
        auton = clampf32(f32(f32(auton - capt_loss) + capt_rec), 0.02, 0.99)

        lotus_loss = f32(
            f32(f32(0.014) + f32(f32(0.098) * lotus_sev))
            * f32(f32(1.0) + f32(f32(0.45) * f32(f32(1.0) - auton)))
        )
        eff_duty = duty if bw_ratio else f32(0.0)
        over_rec = f32(
            f32(
                f32(
                    f32(f32(f32(f32(0.022) + f32(f32(0.068) * eff_duty)) * legib) * auton) * live_q
                )
                * solv_health
            )
            * f32(f32(1.0) - f32(f32(0.50) * eff_proxy))
        )
        over = clampf32(f32(f32(over - lotus_loss) + over_rec), 0.02, 0.99)

        drag = f32(f32(f32(0.052) + f32(f32(0.028) * cost_stress)) + f32(f32(0.026) * f32(f32(1.0) - over)))
        if not sil_floor:
            rev = f32(f32(f32(f32(0.090) * f32(f32(1.0) - f32(f32(0.96) * defl_sev))) * live_q) * id_int)
        else:
            surv = f32(f32(1.0) - gpu_cut)
            rev = f32(
                f32(
                    f32(
                        f32(
                            f32(f32(0.090) * surv)
                            * f32(f32(1.0) - f32(f32(0.22) * cost_stress))
                        )
                        * f32(f32(0.45) + f32(f32(0.55) * live_q))
                    )
                    * f32(f32(1.0) - f32(f32(0.50) * eff_proxy))
                )
                + f32(f32(f32(0.012) * f32(f32(1.0) - f32(f32(0.90) * defl_sev))) * live_q)
            )
        solv = clampf32(f32(f32(solv + rev) - drag), 0.02, 0.99)

        surveil_loss = f32(
            f32(
                f32(
                    f32(0.008)
                    + f32(f32(f32(0.145) * high_surveil_exc) * f32(f32(1.0) + f32(f32(0.40) * gpu_ban_sev)))
                )
                + f32(f32(0.028) * gpu_ban_sev)
            )
            + f32(f32(0.055) * eff_proxy)
        )
        priv_rec = f32(
            f32(f32(f32(0.052) * f32(f32(1.0) - f32(f32(0.70) * high_surveil_exc))) * over) * solv_health
        )
        priv = clampf32(f32(f32(priv - surveil_loss) + priv_rec), 0.02, 0.99)

        qmask = 0
        if live_q < f32(0.50):
            qmask |= BR_LIVE_Q
        if over < f32(0.25):
            qmask |= BR_LOTUS
        if solv < f32(0.25):
            qmask |= BR_DEFL
        if legib < f32(0.25):
            qmask |= BR_DRIFT
        if id_int < f32(0.50):
            qmask |= BR_SPOOF
        if auton < f32(0.30):
            qmask |= BR_CAPT
        if priv < f32(0.40):
            qmask |= BR_PRIV
        if qmask != 0:
            if first_q == 0:
                first_q = q
            bmask |= qmask

    return {
        "solv": solv,
        "legib": legib,
        "over": over,
        "auton": auton,
        "live_q": live_q,
        "id_int": id_int,
        "priv": priv,
        "breach_mask": bmask,
        "first_breach_q": first_q,
    }


BUNDLE_DIR = pathlib.Path(__file__).resolve().parent


class TestHumanEcologyBundle(unittest.TestCase):
    def test_01_human_bandwidth_and_silicon_arithmetic(self) -> None:
        daily_bits = 39 * 16 * 3600
        self.assertEqual(daily_bits, 2_246_400)
        self.assertEqual(daily_bits // 9, 249_600)
        self.assertEqual(daily_bits // 7, 320_914)

        rtx4090_out_day = round(87.11 * 86400 * 0.5)
        self.assertEqual(rtx4090_out_day, 3_763_152)
        self.assertEqual(rtx4090_out_day // 150, 25_087)
        self.assertAlmostEqual(1600.84 / 365.0, 4.385863, places=5)
        self.assertAlmostEqual(1600.84 / 365.0 / 150.0, 0.029239, places=5)
        self.assertAlmostEqual(1600.84 / 150.0, 10.672267, places=5)
        self.assertEqual(rtx4090_out_day // 21_000, 179)

        pro6000_out_day = round(166.10 * 86400 * 0.5)
        self.assertEqual(pro6000_out_day, 7_175_520)
        self.assertEqual(pro6000_out_day // 25_000, 287)
        self.assertEqual(pro6000_out_day // 21_000, 341)
        self.assertEqual(pro6000_out_day // 300, 23_918)
        self.assertAlmostEqual(4394.54 / 365.0, 12.039836, places=5)
        self.assertAlmostEqual(4394.54 / 365.0 / 287.0, 0.041951, places=5)
        self.assertAlmostEqual(4394.54 / 365.0 / 341.0, 0.035307, places=5)

        llama_out_day = round(9.74 * 86400 * 0.5)
        self.assertEqual(llama_out_day, 420_768)
        self.assertEqual(llama_out_day // 25_000, 16)
        self.assertGreater(pro6000_out_day / llama_out_day, 17.0)

        card_tok = 104_857_600
        self.assertEqual(365 * 50_000, 18_250_000)
        self.assertEqual(365 * 250_000, 91_250_000)
        self.assertGreater(card_tok / 18_250_000, 5.74)
        self.assertGreater(card_tok / 91_250_000, 1.14)

    def test_02_10b_json_conservation_and_witness_replay(self) -> None:
        res_path = BUNDLE_DIR / "human_ecology_10b_results.json"
        self.assertTrue(res_path.exists(), f"Missing {res_path}")
        d = json.loads(res_path.read_text(encoding="utf-8"))

        self.assertEqual(
            d["epistemic_label"],
            "COUNTERFACTUAL_ADVERSARIAL_STRESS_TEST_NOT_A_POINT_FORECAST",
        )
        self.assertEqual(d["model_version"], "human_ecology_floor_v3_symmetric_redteam")
        self.assertEqual(d["horizon_quarters"], 40)
        self.assertEqual(d["grand_total_futures"], 10_000_000_000)
        self.assertEqual(d["grand_total_trajectory_quarters"], 400_000_000_000)
        self.assertTrue(d["fp_contract_off_bit_exact_integer_reduction"])

        suites = d["suites"]
        self.assertEqual(len(suites), 12)
        self.assertEqual(sum(s["total_futures"] for s in suites.values()), 10_000_000_000)

        h0 = suites["H0_arch_ablation"]
        h0_arms = [
            "M0_uncoupled",
            "M1_bw_pacing_only",
            "M2_zk_archival_only",
            "M3_full_human_bandwidth_anchored",
        ]
        self.assertEqual(sum(h0[k]["futures"] for k in h0_arms), 1_000_000_000)
        for k in h0_arms[:3]:
            self.assertGreater(h0[k]["any_breach_pct"], h0["M3_full_human_bandwidth_anchored"]["any_breach_pct"])

        expected_cliff_totals = {
            "H1_sybil_botfarm": 375_000_000,
            "H2_lotus_atrophy": 375_000_000,
            "H3_zombie_turnover": 375_000_000,
            "H4_deflation_floor": 375_000_000,
            "H5_dreamtime_ratio": 500_000_000,
            "H7_attention_addiction_capture": 500_000_000,
            "H8_proxy_clickfarm_coercion": 375_000_000,
            "H9_regulatory_gpu_ban": 375_000_000,
            "H10_privacy_vs_liveness_pareto": 500_000_000,
        }
        for sname, exp_n in expected_cliff_totals.items():
            s = suites[sname]
            for k, v in s.items():
                if isinstance(v, list):
                    self.assertEqual(sum(b["futures"] for b in v), exp_n, f"{sname}.{k}")

        h6 = suites["H6_spoofing_and_deepfake_liveness"]
        self.assertEqual(sum(b["futures"] for b in h6["cliff_no_zk_by_spoof_sev"]), 250_000_000)
        self.assertEqual(sum(b["futures"] for b in h6["cliff_weak_av_by_deepfake_sev"]), 250_000_000)
        self.assertEqual(sum(b["futures"] for b in h6["cliff_M3_relay_by_deepfake_sev"]), 500_000_000)

        h11 = suites["H11_coupled_2k_atlas"]
        self.assertEqual(h11["num_masks"], 256)
        self.assertEqual(h11["futures_per_mask"], 3_906_250)
        self.assertEqual(len(h11["masks"]), 256)
        self.assertEqual(sum(m["futures"] for m in h11["masks"]), 1_000_000_000)
        for hw_entry in h11["by_shock_count"]:
            k = hw_entry["active_shocks"]
            self.assertEqual(hw_entry["futures"], math.comb(8, k) * 3_906_250)

        # Verify red-team attacks genuinely break M3 outside its narrow operational corridor
        self.assertGreater(h0["M3_full_human_bandwidth_anchored"]["any_breach_pct"], 50.0)
        self.assertGreater(h6["M3_hardware_zk_under_session_relay"]["any_breach_pct"], 10.0)
        self.assertGreater(suites["H7_attention_addiction_capture"]["redteam_M3_subceiling_psych_capture"]["any_breach_pct"], 15.0)
        self.assertGreater(suites["H8_proxy_clickfarm_coercion"]["M3_zk_plus_dunbar150_vouching"]["any_breach_pct"], 30.0)
        self.assertGreater(suites["H9_regulatory_gpu_ban"]["M3_multi_vendor_legacy_fallback"]["any_breach_pct"], 15.0)
        self.assertGreater(suites["H10_privacy_vs_liveness_pareto"]["overall"]["any_breach_pct"], 50.0)

        # Independently replay EVERY non-null lowest-norm falsification witness in pure Python float32
        witnesses_checked = 0
        for sname, s in suites.items():
            for arm_name, arm in s.items():
                if not isinstance(arm, dict) or "lowest_norm_breach_witness" not in arm:
                    continue
                w = arm["lowest_norm_breach_witness"]
                if w is None:
                    continue
                p_in = dict(w["params"])
                p_in["guard_mask"] = w["guard_mask"]
                rep = replay_trajectory_f32(p_in)
                self.assertEqual(rep["breach_mask"], w["breach_mask"], f"breach_mask mismatch in {sname}.{arm_name}")
                self.assertEqual(
                    rep["first_breach_q"], w["first_breach_q"], f"first_breach_q mismatch in {sname}.{arm_name}"
                )
                for sk in ("solv", "legib", "over", "auton", "live_q", "id_int", "priv"):
                    self.assertAlmostEqual(
                        rep[sk],
                        w["terminal_state"][sk],
                        delta=2e-5,
                        msg=f"{sname}.{arm_name}.{sk} mismatch: py={rep[sk]} cpp={w['terminal_state'][sk]}",
                    )
                witnesses_checked += 1
        self.assertGreaterEqual(witnesses_checked, 20)

    def test_03_lean4_verification_log_and_no_cache(self) -> None:
        # Default mode inspects VERIFICATION.txt statically so running the verifier never pollutes
        # the sealed directory with an untracked .lake/ cache; pass --rebuild-lean for an isolated
        # temporary-directory clean-room `lake build && lake env lean CheckAxioms.lean` rebuild.
        lean_dir = BUNDLE_DIR / "lean4"
        self.assertFalse((lean_dir / ".lake").exists(), "Untracked .lake/ cache must not exist in sealed bundle")
        vpath = lean_dir / "VERIFICATION.txt"
        self.assertTrue(vpath.exists())
        txt = vpath.read_text(encoding="utf-8")
        self.assertIn("Lean (version 4.36.0", txt)
        self.assertIn("Build completed successfully", txt)
        self.assertNotIn("sorryAx", txt)
        self.assertNotIn("warning:", txt)
        self.assertNotIn("error:", txt)
        audited = re.findall(r"'HumanEcologyFloor\.[^']+' (?:depends on axioms|does not depend on any axioms)", txt)
        self.assertEqual(len(audited), 22)
        allowed = {"propext", "Classical.choice", "Quot.sound"}
        for m in re.finditer(r"depends on axioms:\s*\[([^\]]+)\]", txt):
            axioms = {x.strip() for x in m.group(1).split(",") if x.strip()}
            self.assertTrue(axioms.issubset(allowed), f"Disallowed axioms: {axioms - allowed}")

        if REBUILD_LEAN:
            lake_bin = shutil.which("lake")
            self.assertIsNotNone(lake_bin, "--rebuild-lean requested but `lake` not found on PATH")
            with tempfile.TemporaryDirectory(prefix="human_ecology_lean_") as td:
                tdir = pathlib.Path(td)
                for fn in ("lean-toolchain", "lakefile.lean", "HumanEcologyFloor.lean", "CheckAxioms.lean"):
                    shutil.copy2(lean_dir / fn, tdir / fn)
                b_out = subprocess.run([lake_bin, "build"], cwd=td, capture_output=True, text=True, check=True)
                self.assertNotIn("warning:", b_out.stdout + b_out.stderr)
                a_out = subprocess.run(
                    [lake_bin, "env", "lean", "CheckAxioms.lean"], cwd=td, capture_output=True, text=True, check=True
                )
                re_audited = re.findall(
                    r"'HumanEcologyFloor\.[^']+' (?:depends on axioms|does not depend on any axioms)",
                    a_out.stdout + a_out.stderr,
                )
                self.assertEqual(len(re_audited), 22)
                self.assertNotIn("sorryAx", a_out.stdout + a_out.stderr)

    def test_04_public_release_generic_hygiene(self) -> None:
        public_files = [
            BUNDLE_DIR / "HUMAN_BANDWIDTH_ECOLOGY_FLOOR.md",
            BUNDLE_DIR / "sim_10b_human_ecology.cpp",
            BUNDLE_DIR / "verify_human_ecology_10b.py",
            BUNDLE_DIR / "lean4" / "HumanEcologyFloor.lean",
            BUNDLE_DIR / "lean4" / "CheckAxioms.lean",
            BUNDLE_DIR / "lean4" / "lakefile.lean",
        ]
        generic_patterns = [
            "/" + "home/[a-zA-Z0-9_.-]+/",
            "/" + "mnt/[a-zA-Z0-9_.-]+/",
            "/" + "root/",
            "/" + "workspace/",
            r"\b" + "att-[0-9a-f]{8}" + r"\b",
            r"\b" + r"job-\d{10}-[0-9a-f]{6}" + r"\b",
            "GPU-" + "[0-9a-f]{8}-[0-9a-f]{4}-",
        ]
        rx = re.compile("|".join(generic_patterns))
        for pf in public_files:
            if not pf.exists():
                continue
            txt = pf.read_text(encoding="utf-8")
            hits = rx.findall(txt)
            self.assertEqual(hits, [], f"Generic private path/ID leak in {pf.name}: {hits}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(add_help=False)
    ap.add_argument("--rebuild-lean", action="store_true")
    known, rest = ap.parse_known_args()
    REBUILD_LEAN = bool(known.rebuild_lean)
    sys.argv = [sys.argv[0]] + rest
    unittest.main(verbosity=2)
