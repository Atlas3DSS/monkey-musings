#!/usr/bin/env python3
"""Pure-CPU unit tests for microscope_quickstart.py (zero external deps beyond NumPy)."""
from __future__ import annotations

import pathlib
import sys
import unittest

import numpy as np

sys.dont_write_bytecode = True

HERE = pathlib.Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import microscope_quickstart as MQ


class TestMicroscopeQuickstart(unittest.TestCase):
    def test_fp16_memory_and_zero_source_weights(self) -> None:
        rng = np.random.default_rng(7)
        d_src, d_tgt, n = 512, 2048, 4
        W_map = rng.normal(0.0, 0.05, size=(d_tgt, d_src))
        bias = np.zeros(d_src, dtype=np.float64)
        Wg_src = rng.normal(size=(n, d_src))
        Wu_src = rng.normal(size=(n, d_src))
        probe = MQ.compile_swiglu_microscope(W_map, bias, Wg_src, Wu_src)
        self.assertEqual(probe.bytes_per_neuron, 8192)  # 2 * 2048 * 2 B = 8 KB FP16
        self.assertEqual(probe.w_gate_fp16.dtype, np.float16)
        self.assertEqual(probe.w_up_fp16.dtype, np.float16)
        self.assertEqual(probe.w_gate_fp16.shape, (n, d_tgt))

    def test_primal_and_dual_ridge_recovery(self) -> None:
        rng = np.random.default_rng(11)
        for n_fit, d_tgt, d_src in ((320, 64, 48), (120, 256, 64)):
            Z = rng.normal(size=(n_fit + 80, 16))
            P_t = rng.normal(size=(16, d_tgt))
            P_s = rng.normal(size=(16, d_src))
            X = 0.5 + Z @ P_t + 0.02 * rng.normal(size=(n_fit + 80, d_tgt))
            Y = -0.3 + Z @ P_s + 0.02 * rng.normal(size=(n_fit + 80, d_src))
            W, by, _ = MQ.fit_platos_key_ridge(X[:n_fit], Y[:n_fit])
            Y_pred = X[n_fit:] @ W + by
            r = MQ.spearman_r(Y_pred[:, 0], Y[n_fit:, 0])
            self.assertGreater(r, 0.95)

    def test_anchor_support_shift_drops_and_matched_recovers(self) -> None:
        """Verifies the Anchor Support Law: OOD traffic shift degrades blind key, matched support recovers."""
        rng = np.random.default_rng(101)
        d_src, d_tgt = 64, 96
        Z_gen = rng.normal(size=(400, 12))
        P_t = np.linalg.qr(rng.normal(size=(d_tgt, 24)))[0].T
        P_s = np.linalg.qr(rng.normal(size=(d_src, 24)))[0].T

        # Domain A spans first 12 latents; Domain B spans orthogonal next 12 latents
        Za = np.hstack([Z_gen, np.zeros_like(Z_gen)])
        Zb = np.hstack([np.zeros_like(Z_gen), rng.normal(size=(400, 12))])
        Ha_t, Ha_s = Za @ P_t, Za @ P_s
        Hb_t, Hb_s = Zb @ P_t, Zb @ P_s

        Wg = P_s[12:16].copy()
        Wu = P_s[12:16].copy()
        true_b = MQ.silu_np(Hb_s[200:] @ Wg.T) * (Hb_s[200:] @ Wu.T)

        # Anchor-only map (Domain A only) fails on orthogonal Domain B traffic
        Wa, ba, _ = MQ.fit_platos_key_ridge(Ha_t[:300], Ha_s[:300])
        pa = MQ.compile_swiglu_microscope(Wa, ba, Wg, Wu)
        ra = float(np.median([MQ.spearman_r(pa.score_activations(Hb_t[200:])[:, j], true_b[:, j]) for j in range(4)]))

        # Unlabeled traffic-matched calibration anchors (fit slice only) recover > 0.95 r
        Wm, bm, _ = MQ.fit_platos_key_ridge(np.vstack([Ha_t[:200], Hb_t[:200]]), np.vstack([Ha_s[:200], Hb_s[:200]]))
        pm = MQ.compile_swiglu_microscope(Wm, bm, Wg, Wu)
        rm = float(np.median([MQ.spearman_r(pm.score_activations(Hb_t[200:])[:, j], true_b[:, j]) for j in range(4)]))
        self.assertLess(abs(ra), 0.30)
        self.assertGreater(rm, 0.95)

    def test_silu_positive_unclipped(self) -> None:
        val_pos = float(MQ.silu_np(np.array([50.0]))[0])
        self.assertAlmostEqual(val_pos, 50.0, places=12)
        val_neg = float(MQ.silu_np(np.array([-50.0]))[0])
        self.assertAlmostEqual(val_neg, 0.0, places=12)

    def test_walkthrough_steps_1_to_4_verbatim(self) -> None:
        from microscope_quickstart import (
            compile_swiglu_microscope,
            fit_platos_key_ridge,
            route_to_deterministic_verifier,
        )

        rng = np.random.default_rng(123)
        P_s = rng.normal(size=(32, 48))
        X_tgt_fit = rng.normal(size=(160, 64))
        Y_src_fit = X_tgt_fit[:, :32] @ P_s
        W_gate_source = rng.normal(size=(4, 48))
        W_up_source = W_gate_source.copy()  # SiLU(z)*z > 0 on large activations
        X_tgt_clean_val = rng.normal(size=(100, 64))
        h_tgt = rng.normal(size=(20, 64))
        # Drive positions 3 and 11 strongly along fitted source direction 0
        anom_src = 40.0 * (W_gate_source[0] / np.linalg.norm(W_gate_source[0]))
        anom_tgt_prefix = anom_src @ np.linalg.pinv(P_s)
        h_tgt[3, :32] = anom_tgt_prefix
        h_tgt[11, :32] = anom_tgt_prefix

        W_map, b_map, _ = fit_platos_key_ridge(X_tgt_fit, Y_src_fit)
        probe = compile_swiglu_microscope(
            W_map, b_map, W_gate_source, W_up_source,
            clean_target_val=X_tgt_clean_val,
            fpr_target=0.02,
        )
        scores = probe.aggregate_signal(h_tgt)
        called = []

        def deterministic_verifier_fn(idx: int) -> bool:
            called.append(idx)
            return idx in {3, 11}

        vetoed = route_to_deterministic_verifier(scores, probe.threshold, deterministic_verifier_fn)
        self.assertEqual(vetoed.dtype, np.bool_)
        self.assertEqual(vetoed.shape, (20,))
        self.assertTrue(bool(vetoed[3]) and bool(vetoed[11]))
        self.assertEqual(called, sorted(called))
        self.assertTrue(all(scores[idx] > probe.threshold for idx in called))

    def test_synthetic_end_to_end_demo(self) -> None:
        res = MQ.run_synthetic_demo()
        self.assertGreater(res["swiglu_qmd_spearman_r"], 0.90)
        self.assertGreater(res["swiglu_qmd_spearman_r"], res["linear_qmd_spearman_r"] + 0.30)
        self.assertLessEqual(res["clean_target_fpr"], 0.10)
        self.assertGreater(res["anomaly_tpr"], 0.50)


if __name__ == "__main__":
    unittest.main()
