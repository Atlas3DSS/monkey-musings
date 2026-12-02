# Native Classifier-Neuron Replication & Cross-Architecture QMD Transplant

Standalone replication and cross-architecture extension paper grounding `areu01or00`'s two native-neuron releases (`inkling-image-shield` and `qwen-tts-neuron-mapping`) and Suman Sigdel's *Image Space Steering* (Nov 2026) in independently audited experimental bundles.

## Contents

| File | Description |
|---|---|
| `paper_native_neuron_transplant.md` | Standalone engineering paper (Abstract + Sections 1–4, all pre-registered passes & fails, verified parameter/scope clarifications, and the *"What Shared Persona Subspaces Are NOT"* demystification box). |
| `figures/fig1_native_scanners_and_cross_arch_qmd.png` | 300 DPI 3-panel Retina figure: (`A`) native `Inkling` vision/text scanners & `Pair 4` `b0_shuffled` boundary; (`B`) zero-weight `3–32 KB` FP16 `QMD` across `12` foreign LLMs; (`C`) `Qwen3.8-27B` `persona_weights` across `13` archs vs live OOD anchor-support coverage law. |
| `figures/fig2_tts_swiglu_read_write_asymmetry.png` | 300 DPI 3-panel Retina figure: (`A`) `417`-neuron dual-weight `8 KB` FP16 `SwiGLU QMD` (`r=0.8532` all, `0.9158` `17` named traits) vs `Linear QMD = -0.0064`; (`B`) read-key vs write-key `kappa1 > 0.50` sink-collapse asymmetry across `9` talker layers (`L17`, `L20–L27`); (`C`) live causal `1.7B-Base` write outcomes (`2/5 = 40%` FAIL at executed `beta_nudge=3.0`, `alpha_400=6.0`). |
| `generate_figures.py` | Deterministic Matplotlib generator reproducing both Retina figures from the companion audited JSON bundles. |
| `SHA256SUMS.txt` | Cryptographic digest manifest over all files in this paper folder. |

## Verification

```sh
sha256sum -c SHA256SUMS.txt
```

Companion pre-registration manifests (`PRE_REGISTERED_NATIVE_CLASSIFIER_SCANNER_1106B`, `PRE_REGISTERED_QUANTUM_DOT_TRANSPLANT_1106C`, `PRE_REGISTERED_QMD_HARD_NEURON_BANK_1111`), full per-anchor/per-frame JSON traces, and reproduction harnesses are scheduled for synchronized companion archive release alongside the Manifold Atlas papers.
