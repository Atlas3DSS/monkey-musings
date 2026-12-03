# Native Classifier-Neuron Replication & Cross-Architecture Probe Transplant

This standalone paper independently replicates `areu01or00`'s two model-native neuron releases (`inkling-image-shield` and `qwen-tts-neuron-mapping`) alongside Suman Sigdel's *Image Space Steering* (Nov 2026), and extends them to zero-weight cross-architecture monitoring across `12`–`13` language models (`1.5B` to `1.1T`) and cross-scale speech transfer (`Qwen3-TTS-12Hz-0.6B-Base -> 1.7B-Base`).

**Summary of what worked and what failed:** Read-side linear and dual-weight SwiGLU probes transfer cleanly across architectures and scales (`r = 0.767–0.896` across `13` LLMs; `r = 0.8532` across `417` speech neurons and `0.9158` across `17` named traits, vs. `-0.0064` linear collapse) with zero donor weights loaded at inference time. Conversely, linear probes miss within-manifold semantic swaps (`0.5707` AUROC), keys fail out-of-distribution without unlabeled domain-support prompts, and causal speech write steering fails on `3/5` traits (`40.0%`) due to rank-1 singular collapse in write pushforward keys.

## Contents

| File | Description |
|---|---|
| `paper_native_neuron_transplant.md` | Standalone paper (Abstract + Sections 1–4, exact replications, empirical failure boundaries, parameter disclosures, and the *Scope of Shared Persona Subspaces* note). |
| `figures/fig1_native_scanners_and_cross_arch_qmd.png` | 300 DPI 3-panel Retina figure: (`A`) native `Inkling` vision/text scanners & `Pair 4` `b0_shuffled` boundary; (`B`) zero-weight `3–32 KB` FP16 `QMD` across `12` foreign LLMs; (`C`) `Qwen3.8-27B` `persona_weights` across `13` archs vs live OOD anchor-support coverage law. |
| `figures/fig2_tts_swiglu_read_write_asymmetry.png` | 300 DPI 3-panel Retina figure: (`A`) `417`-neuron dual-weight `8 KB` FP16 `SwiGLU QMD` (`r=0.8532` all, `0.9158` `17` named traits) vs `Linear QMD = -0.0064`; (`B`) read-key vs write-key `kappa1 > 0.50` sink-collapse asymmetry across `9` talker layers (`L17`, `L20–L27`); (`C`) live causal `1.7B-Base` write outcomes (`2/5 = 40%` FAIL at executed `beta_nudge=3.0`, `alpha_400=6.0`). |
| `generate_figures.py` | Deterministic Matplotlib generator reproducing both Retina figures from the companion audited JSON bundles. |
| `SHA256SUMS.txt` | Cryptographic digest manifest over all files in this paper folder. |

## Verification

```sh
sha256sum -c SHA256SUMS.txt
```

Companion pre-registration manifests (`PRE_REGISTERED_NATIVE_CLASSIFIER_SCANNER_1106B`, `PRE_REGISTERED_QUANTUM_DOT_TRANSPLANT_1106C`, `PRE_REGISTERED_QMD_HARD_NEURON_BANK_1111`), full per-anchor/per-frame JSON traces, and reproduction harnesses are scheduled for synchronized companion archive release alongside the Manifold Atlas papers.
