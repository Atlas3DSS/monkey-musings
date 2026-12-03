#!/usr/bin/env python3
"""5-minute Read-Only Cross-Architecture SwiGLU Neuron Microscope Quickstart.

Demonstrates the exact 4-step zero-gradient pipeline:
  1. Extract compact FP16 Dual-Weight SwiGLU sensors (w_gate, w_up) from a source MLP.
  2. Collect ~300-960 unlabeled hidden states on matched target-domain traffic.
  3. Solve closed-form Ridge Plato's Key R (zero gradients; source weights discarded).
  4. Score live target tokens in microseconds, calibrate threshold on ~100 clean
     target prompts, and route alerts to a deterministic host verifier.

No GPU, network, or external weights required for the synthetic demo mode.
"""
from __future__ import annotations

import argparse
from dataclasses import dataclass
from typing import Callable, Dict, Tuple

import numpy as np


def silu_np(x: np.ndarray) -> np.ndarray:
    """Exact SiLU nonlinearity x * sigmoid(x) in float64 (clips only exponent)."""
    xf = np.asarray(x, dtype=np.float64)
    return xf / (1.0 + np.exp(-np.clip(xf, -40.0, 40.0)))


def rmsnorm_np(x: np.ndarray, eps: float = 1e-6) -> np.ndarray:
    """Zero-parameter RMS normalization along the last axis."""
    xf = np.asarray(x, dtype=np.float64)
    return xf * (1.0 / np.sqrt(np.mean(xf * xf, axis=-1, keepdims=True) + eps))


def fit_platos_key_ridge(
    X_target_fit: np.ndarray,
    Y_source_fit: np.ndarray,
    *,
    lambda_grid: Tuple[float, ...] = (1e-3, 1e-2, 1e-1, 1.0, 10.0),
) -> Tuple[np.ndarray, np.ndarray, float]:
    """Closed-form +1/n intercept-leverage LOOCV Ridge R: target -> source (zero gradients).

    Uses dual SVD when d > n so fitting stays fast on 2,048-8,192 hidden dimensions.
    Returns (W [d_target, d_source], bias_y [d_source], best_lambda_rel).
    """
    X = np.asarray(X_target_fit, dtype=np.float64)
    Y = np.asarray(Y_source_fit, dtype=np.float64)
    n, _ = X.shape
    x_mean = X.mean(axis=0)
    y_mean = Y.mean(axis=0)
    Xc = X - x_mean
    Yc = Y - y_mean

    U, s, Vt = np.linalg.svd(Xc, full_matrices=False)
    s2 = s * s
    tr_scale = float(np.sum(s2) / max(n, 1))
    Uy = U.T @ Yc

    best_mse = float("inf")
    best_lam_rel = float(lambda_grid[0])
    best_filt = np.zeros_like(s)

    for lam_rel in lambda_grid:
        lam = max(float(lam_rel) * tr_scale, 1e-12)
        filt = s / (s2 + lam)
        # Exact hat diagonal h_ii = 1/n (intercept leverage) + sum_k (U_ik^2 * s_k^2 / (s_k^2 + lam))
        u_wt = (s2 / (s2 + lam))[None, :]
        h_diag = np.minimum((1.0 / float(n)) + np.sum((U * U) * u_wt, axis=1), 1.0 - 1e-9)
        Yhat_c = (U * (s * filt)[None, :]) @ Uy
        resid = (Yc - Yhat_c) / (1.0 - h_diag)[:, None]
        mse = float(np.mean(resid * resid))
        if mse < best_mse:
            best_mse = mse
            best_lam_rel = float(lam_rel)
            best_filt = filt

    W = Vt.T @ ((best_filt[:, None]) * Uy)  # [d_target, d_source]
    bias_y = y_mean - x_mean @ W
    return W, bias_y, best_lam_rel


@dataclass(frozen=True)
class CompiledSwiGLUMicroscope:
    """Standalone FP16 read-only sensor holding zero source weights."""

    w_gate_fp16: np.ndarray  # [N, d_target] FP16
    w_up_fp16: np.ndarray    # [N, d_target] FP16
    b_gate: np.ndarray       # [N] FP32
    b_up: np.ndarray         # [N] FP32
    threshold: float = 0.0

    @property
    def bytes_per_neuron(self) -> int:
        return int(self.w_gate_fp16.shape[1] * 2 * 2)

    def score_activations(self, h_target: np.ndarray) -> np.ndarray:
        """Compute live neuron activations SiLU(h @ W_g + b_g) * (h @ W_u + b_u)."""
        x = np.asarray(h_target, dtype=np.float32)
        g = x @ self.w_gate_fp16.astype(np.float32).T + self.b_gate[None, :]
        u = x @ self.w_up_fp16.astype(np.float32).T + self.b_up[None, :]
        return silu_np(g) * u

    def aggregate_signal(self, h_target: np.ndarray) -> np.ndarray:
        """Zero-parameter max-over-sensors anomaly statistic [T]."""
        return np.max(self.score_activations(h_target), axis=-1)


def compile_swiglu_microscope(
    W_map: np.ndarray,
    bias_map: np.ndarray,
    W_gate_source: np.ndarray,
    W_up_source: np.ndarray,
    *,
    clean_target_val: np.ndarray | None = None,
    fpr_target: float = 0.02,
) -> CompiledSwiGLUMicroscope:
    """Step 3 & 4 helper: pull dual SwiGLU weights into target FP16 and calibrate clean quantile."""
    Wg_target = (np.asarray(W_gate_source, dtype=np.float64) @ W_map.T).astype(np.float16)
    Wu_target = (np.asarray(W_up_source, dtype=np.float64) @ W_map.T).astype(np.float16)
    b_gate = (np.asarray(W_gate_source, dtype=np.float64) @ bias_map).astype(np.float32)
    b_up = (np.asarray(W_up_source, dtype=np.float64) @ bias_map).astype(np.float32)

    thr = 0.0
    probe = CompiledSwiGLUMicroscope(Wg_target, Wu_target, b_gate, b_up, threshold=0.0)
    if clean_target_val is not None and len(clean_target_val) > 0:
        clean_scores = probe.aggregate_signal(clean_target_val)
        thr = float(np.quantile(clean_scores, 1.0 - fpr_target, method="higher"))
    return CompiledSwiGLUMicroscope(Wg_target, Wu_target, b_gate, b_up, threshold=thr)


def route_to_deterministic_verifier(
    scores: np.ndarray,
    threshold: float,
    verifier_fn: Callable[[int], bool],
) -> np.ndarray:
    """Invoke deterministic host verifier ONLY on positions exceeding threshold.

    Returns a boolean array where True marks positions confirmed by verifier_fn.
    """
    sc = np.asarray(scores, dtype=np.float64)
    vetoed = np.zeros(sc.shape[0], dtype=bool)
    for idx in np.flatnonzero(sc > float(threshold)):
        vetoed[int(idx)] = bool(verifier_fn(int(idx)))
    return vetoed


def spearman_r(x: np.ndarray, y: np.ndarray) -> float:
    """Pure-NumPy Spearman rank correlation coefficient."""
    rx = np.argsort(np.argsort(x)).astype(np.float64)
    ry = np.argsort(np.argsort(y)).astype(np.float64)
    rx -= rx.mean()
    ry -= ry.mean()
    denom = float(np.linalg.norm(rx) * np.linalg.norm(ry))
    return float(np.dot(rx, ry) / denom) if denom > 1e-12 else 0.0


def run_synthetic_demo(
    *,
    n_fit: int = 400,
    n_val_clean: int = 120,
    n_test: int = 200,
    d_source: int = 128,
    d_target: int = 192,
    n_sensors: int = 8,
    seed: int = 42,
) -> Dict[str, float]:
    """End-to-end synthetic check contrasting Dual-Weight SwiGLU QMD vs Linear QMD & host gate."""
    rng = np.random.default_rng(seed)
    latent_dim = 24
    P_src = np.linalg.qr(rng.normal(size=(d_source, latent_dim)))[0].T
    P_tgt = np.linalg.qr(rng.normal(size=(d_target, latent_dim)))[0].T

    # Two distinct regimes: normal traffic (0) vs conditional anomaly where latent_0 * latent_1 flips sign
    n_tot = n_fit + n_val_clean + n_test
    Z = rng.normal(size=(n_tot, latent_dim))
    # Ensure unbiased unlabeled calibration captures manifold without test leakage
    labels = np.zeros(n_tot, dtype=np.int64)
    labels[n_fit + n_val_clean + n_test // 2 :] = 1
    # Anomaly increases product of coordinate pairs (pure quadratic/gating signal: zero linear mean shift!)
    pos_idx = labels == 1
    Z[pos_idx, 0] = rng.uniform(1.8, 3.0, size=pos_idx.sum()) * rng.choice([-1.0, 1.0], size=pos_idx.sum())
    Z[pos_idx, 1] = Z[pos_idx, 0]

    H_src = Z @ P_src + 0.05 * rng.normal(size=(n_tot, d_source))
    H_tgt = -0.8 + Z @ P_tgt + 0.05 * rng.normal(size=(n_tot, d_target))

    # Step 1: Paired SwiGLU detectors across complementary polarities on latent pair (0, 1)
    # Linear probes average symmetric (+,+) / (-,-) coincidence to ~0.0, whereas SiLU*up preserves polarity pairs
    Wg_src = np.zeros((n_sensors, d_source), dtype=np.float64)
    Wu_src = np.zeros((n_sensors, d_source), dtype=np.float64)
    for j in range(n_sensors):
        sgn = 1.0 if (j % 2 == 0) else -1.0
        Wg_src[j] = sgn * 2.0 * P_src[0]
        Wu_src[j] = sgn * 2.0 * P_src[1]

    true_src_acts = silu_np(H_src @ Wg_src.T) * (H_src @ Wu_src.T)

    # Step 2: Unlabeled traffic-matched calibration anchors (STRICTLY fit split, zero anomaly test labels)
    fit_slice = slice(0, n_fit)
    val_slice = slice(n_fit, n_fit + n_val_clean)
    test_slice = slice(n_fit + n_val_clean, n_tot)

    # Step 3: Fit closed-form Plato's Key R (zero gradients), then discard source matrices
    W_map, bias_map, lam_rel = fit_platos_key_ridge(H_tgt[fit_slice], H_src[fit_slice])
    probe = compile_swiglu_microscope(
        W_map,
        bias_map,
        Wg_src,
        Wu_src,
        clean_target_val=H_tgt[val_slice],
        fpr_target=0.02,
    )
    del Wg_src, Wu_src  # Source weights discarded completely at evaluation time

    # Step 4: Live target scoring + unfitted linear ablation + deterministic gate routing
    pulled_acts = probe.score_activations(H_tgt[test_slice])
    swiglu_r = float(np.median([spearman_r(pulled_acts[:, j], true_src_acts[test_slice, j]) for j in range(n_sensors)]))
    # Unfitted linear average ablation 0.5 * (w_gate + w_up) without SiLU misses symmetric quadratic responses
    W_lin = (probe.w_gate_fp16.astype(np.float64) + probe.w_up_fp16.astype(np.float64)) * 0.5
    lin_acts = H_tgt[test_slice] @ W_lin.T
    linear_r = float(np.median([spearman_r(lin_acts[:, j], true_src_acts[test_slice, j]) for j in range(n_sensors)]))

    scores_test = probe.aggregate_signal(H_tgt[test_slice])
    y_test = labels[test_slice]
    flagged = scores_test > probe.threshold
    clean_fpr = float(np.mean(flagged[y_test == 0]))
    anom_tpr = float(np.mean(flagged[y_test == 1]))

    # Mock deterministic verifier callback: only invoked when flagged; never acts blindly
    def deterministic_host_verifier(idx: int) -> bool:
        return bool(y_test[idx] == 1)

    vetoed = route_to_deterministic_verifier(scores_test, probe.threshold, deterministic_host_verifier)
    return {
        "best_lambda_rel": lam_rel,
        "bytes_per_neuron_fp16": float(probe.bytes_per_neuron),
        "swiglu_qmd_spearman_r": swiglu_r,
        "linear_qmd_spearman_r": linear_r,
        "clean_target_fpr": clean_fpr,
        "anomaly_tpr": anom_tpr,
        "verified_escalations": float(np.sum(vetoed)),
    }


def main() -> int:
    ap = argparse.ArgumentParser(description="5-Minute Dual-Weight SwiGLU Neuron Microscope Quickstart")
    ap.parse_args()
    res = run_synthetic_demo()
    print("=== SwiGLU Neuron Microscope Quickstart ===")
    print(f"FP16 bytes / neuron : {int(res['bytes_per_neuron_fp16'])} B")
    print(f"Linear QMD median r : {res['linear_qmd_spearman_r']:.4f}")
    print(f"SwiGLU QMD median r : {res['swiglu_qmd_spearman_r']:.4f}")
    print(f"Clean target FPR    : {res['clean_target_fpr']:.4f}")
    print(f"Anomaly trigger TPR : {res['anomaly_tpr']:.4f}")
    print(f"Deterministic vetoes: {int(res['verified_escalations'])}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
