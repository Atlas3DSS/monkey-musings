# Read-Only Cross-Architecture Neuron Microscopes

Monitor interpretable MLP neurons across different model families and parameter scales without loading donor weights at inference time. We align a small pair of FP16 SwiGLU weight rows (`8 KB` per neuron at `d = 2,048`) through a closed-form Ridge alignment matrix (**Plato's Key**), test read-side transfer across `417` speech neurons and `13` LLMs up to `1.45T`, and test whether the same pulled-back weights can steer a `27B` host without backpropagation. Read-only monitoring transfers cleanly (`r = 0.8532` speech, `r = 0.7669–0.8964` LLMs), whereas zero-backprop weight writing fails at `27B` across all `45` tested configurations.

Standalone paper, reproducible 5-minute Python walkthrough, CPU unit tests, and 300-DPI figure pipeline for:

> **Read-Only Cross-Architecture Neuron Microscopes: Why Nonlinear SwiGLU Probes Transfer Across 13 Architectures While Zero-Backprop Writing Fails at 27B**

## Key Results

- **Read-side transfer without runtime donor weights:** `8,192 B` (`8 KB` FP16 at `d = 2,048`) Dual-Weight SwiGLU probes ($\mathrm{SiLU}(h W \tilde{w}_{\text{gate}}) \odot (h W \tilde{w}_{\text{up}})$) aligned via a closed-form `+1/n`-intercept-leverage LOOCV Ridge Plato's Key lift linear probes (`r = -0.0064`) to **`r = 0.8532`** across `417` `Qwen3-TTS-12Hz` (`0.6B -> 1.7B`) neurons (**`r = 0.9158`** across `17` named traits) and **`r = 0.7669–0.8964`** (`median 0.8337`) across `13` LLMs up to `1.45T` at **`17.4 us`** host overhead.
- **Zero-backprop writing falsified at `27B`:** Even with an exact deflated orthogonal projector (`P_def95`, `q_prot_leak = 3.93e-15–6.16e-14`, `0.00045–0.00058` Prose KLD, `17/24` micro-eval items intact), zero-backprop SwiGLU (`S4`, best `-0.0021` nats) and scalar recalibration (`S5`, best `-0.0050` nats) miss the `-0.015`-nat bar, and transplanting a validated `4B` Math specialist (`-0.1970` nats natively) yields `+0.0024 / +0.0006 / -0.0001` nats (`S4` `spec - base`) on `27B`, halting `405B` write transfer in favor of read-only deployment.
- **Deployment rules:** Match calibration prompts to deployment traffic (**Anchor Support Law**), recalibrate binary score cutoffs on ~`100` clean target prompts (**Benign Threshold Drift**: `1.75% -> 4.17%`), and route alarms to deterministic host verifiers (**Within-Manifold Semantic-Swap Blindness**: `0.5707` AUROC).

## Package Layout

- [paper_neuron_microscope.md](paper_neuron_microscope.md) — Main standalone paper and 4-step "How to Plug In a Neuron Microscope in 5 Minutes" guide.
- [microscope_quickstart.py](microscope_quickstart.py) — Self-contained NumPy implementation of all 4 steps (`Dual-Weight SwiGLU` extraction, traffic-matched calibration, closed-form `+1/n` LOOCV Ridge Plato's Key, clean quantile gating).
- [test_microscope_quickstart.py](test_microscope_quickstart.py) — CPU unit tests (`unittest`, zero GPU/network required).
- [generate_figures.py](generate_figures.py) — Reproducible 300-DPI Matplotlib figure generator reading audited result JSONs (`NEURON_MICROSCOPE_RESULTS_ROOT` optional override).
- [figures/fig1_read_vs_write_asymmetry_27b.png](figures/fig1_read_vs_write_asymmetry_27b.png) — Cross-architecture read fidelity vs `27B` zero-backprop write failure.
- [figures/fig2_microscope_workflow_and_boundaries.png](figures/fig2_microscope_workflow_and_boundaries.png) — 4-step workflow and empirical operational boundaries.
- [SHA256SUMS.txt](SHA256SUMS.txt) — Integrity manifest across paper, code, and figures.

## Quickstart & Verification

```sh
# 1. Run the 5-minute CPU quickstart demo (NumPy only)
python3 -B microscope_quickstart.py

# 2. Run the CPU test suite
python3 -B -m unittest -v test_microscope_quickstart.py

# 3. Regenerate 300-DPI figures from audited local results
python3 -B generate_figures.py

# 4. Verify integrity checksums
sha256sum -c SHA256SUMS.txt
```

## Upstream Acknowledgements

- **Neuron Explorer (MIT):** `lyramakesmusic/neuron-explorer` (`https://github.com/lyramakesmusic/neuron-explorer`) — steering-first `Qwen3.5-4B` neuron catalog and explorer inspiring this microscope workflow.
- **Native Neuron Maps (MIT):** `areu01or00/qwen-tts-neuron-mapping` & `areu01or00/inkling-image-shield` (`https://github.com/areu01or00/qwen-tts-neuron-mapping`).
- **Plato's Key & Prompt-Injection Evaluation (MIT):** Stanford Hazy Research (*Plato's Key*) and `Ayan-Bandyopadhyay/platos-key-prompt-injections` (`https://github.com/Ayan-Bandyopadhyay/platos-key-prompt-injections`).
