# Pruning Half the Experts in a 35B MoE: Procedural Code & Math Survive, Broad Knowledge Collapses

> **Archived Pre-Policy Historical Study (`>4B` Read-Only Quarantine):** This study (`Qwen3.5-35B-A3B`) and the `Kimi-Linear-48B-A3B` / `Ergo-1.1T-A55B` exports listed below are archived, read-only pre-policy artifacts recorded prior to the Atlas `<= 4B` active-intervention cap (`>= 27B` checkpoints frozen read-only; active interventions strictly `<= 4B` with bit-exact reversible `Toggle-OFF = 0.0`). Permanent `50%` expert deletion is irreversible and non-compliant with current active-intervention policy; no active `> 4B` pruning or weight modification is performed.
> **License:** Governed by root [`LICENSE`](../../../LICENSE) (`LicenseRef-MITNC-1.0`).

Fine-grained Mixture-of-Experts (MoE) models pack hundreds of small routed experts into every layer. `Qwen3.5-35B-A3B` (`40` MoE layers, `256` routed experts per layer, `34.6 GiB` in 8-bit weights / 16-bit activations, `W8A16`) is too large for a single `32 GB` GPU and spills `12.75–13.50 GiB` of expert weights to host RAM on a Tesla V100.

We tested what happens when you permanently delete **half of the routed experts (`256 → 128` per layer)** using only a zero-shot calibration pass—no fine-tuning—cutting total weights by `43.5%` (`34.6 GiB → 19.6 GiB`) so the entire model fits in `32 GB` VRAM.

**Summary of what happened:**
- **Code and math survived greedy decoding untouched:** Pruning for code/math held `HumanEval+` at `85.98%` (`141/164`, `0.00 pp` change), `LiveCodeBench` at `27.50%` (`11/40`, `0.00 pp`), `MMLU-Pro Math` at `72.0%` (`18/25`), and `AIME 2025` at `10.00%` (`3/30` vs. `2/30`).
- **Spending the freed speed on `N = 4` public-test verification beat the unpruned 35B greedy model** on every verifiable suite (`HumanEval+ 89.63%`, `LiveCodeBench 30.00%`, `AIME 2025 16.67%`) in nearly the same total single-V100 GPU-hours (`11.70` vs. `11.36` hours), using strictly public tests and zero hidden-test leakage.
- **Broad world knowledge broke badly—and even a prose-targeted slice could not save it:** The code/math slice lost `-38.0 pp` on `MMLU-Pro Non-STEM` (`76% → 38%`) and `-8.0 pp` on `MMLU-Pro STEM` (`60% → 52%`, driven by engineering `32% → 12%`). Re-pruning specifically for prose recovered only `34.2%` of the lost prose score (`51%`, still `-25.0 pp` below stock) while dropping STEM to `27%`.

Static `50%` domain expert pruning works cleanly for narrow, verifiable coding/math specialists. It does **not** work for general-purpose encyclopedic assistants.

![Qwen3.5-35B-A3B 50% MoE Pruning Results](fig_moe_pruning_results.png)

---

## Method

1. **Calibration ranking (zero-shot, no training):** On a small calibration split, we measure each routed expert's total output energy ($E_{\text{tot}}$) per layer on code/math prompts (`cm_50`) or prose prompts (`prose_50`).
2. **Physical weight slicing:** In all `40` MoE layers (`120` expert tensors total), we physically slice out the bottom `128` experts and their corresponding router rows, reducing `num_experts` from `256` to `128` (`34.66B → 18.54B` total parameters; `34.62 GiB → 19.57 GiB` in matched `W8A16-MoE`).
3. **Public-test verification (`N = 4`):** For verifiable benchmarks, we generate `4` independent candidates (`1` greedy + `3` sampled at `T = 0.4, 0.6, 0.8`, `top_p = 0.95`) before running any grader. On `HumanEval+`, we select using only syntax/AST checks and prompt-visible docstring examples; on `LiveCodeBench`, using only `public_tests`; on `AIME 2025`, using format validity / majority vote (`maj@4`). If the greedy attempt already passes all public checks, we keep it (monotonic commit-or-keep; `0` regressions).

---

## Results (`Qwen3.5-35B-A3B`, `W8A16`, `1× V100-32GB`)

All arms use the exact same `Qwen/Qwen3.5-35B-A3B` checkpoint (`rev 2508b2437e38`), `W8A16-MoE` format, `enable_thinking=False`, and fixed generation caps (`512` tokens `HumanEval+`, `768` `LiveCodeBench`, `1536` `AIME 2025`, `256` `MMLU-Pro`).

| Configuration | Active Experts | Weights (CPU Spill) | HumanEval+ (`n=164`) | LiveCodeBench (`n=40`) | AIME 2025 (`n=30`) | MMLU-Pro STEM (`n=100`) | MMLU-Pro Non-STEM (`n=100`) | Decode (`tok/s`) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| **Stock (Greedy, `N=1`)** | `256` | `34.6 GiB` (`12.8–13.5`) | `85.98%` (`141/164`) | `27.50%` (`11/40`) | `6.67%` (`2/30`) | `60.0%` | `76.0%` | `3.14–3.59` |
| **50% Code/Math Pruned (Greedy, `N=1`)** | `128` | `19.6 GiB` (`0.0`) | `85.98%` (`141/164`) | `27.50%` (`11/40`) | `10.00%` (`3/30`) | `52.0%` | `38.0%` | `9.81–12.28` |
| **50% Code/Math + Public Verify (`N=4`)** | `128` | `19.6 GiB` (`0.0`) | **`89.63%`** (`147/164`) | **`30.00%`** (`12/40`) | **`16.67%`** (`5/30`) | — | — | `9.81–11.95` |
| **50% Prose Pruned (Greedy, `N=1`)** | `128` | `19.6 GiB` (`0.0`) | — | — | — | `27.0%` | `51.0%` | `12.30` |

### Category Breakdown & Item-Level Notes
- **Different solutions, same greedy code score:** On `HumanEval+`, Stock and 50% Code/Math Pruned share `137` solved tasks, with `4` Stock-only and `4` Pruned-only solves. On `LiveCodeBench`, both solve the exact same `11/40` problems.
- **Public-only verification matched full-CI oracle on `N = 4`:** On `HumanEval+`, public checks triggered `7` swaps (`6` lifted failed greedy outputs to pass hidden tests, `1` swapped a failing attempt for another failing attempt, `0` regressions), matching full hidden-test selection (`147/164`). On `LiveCodeBench`, `1` swap (`arc195_a`) lifted `11 → 12/40` with `0` regressions.
- **Where MMLU-Pro broke (`Stock → Code/Math 50% → Prose 50%`):**
  - *STEM:* Math `18/25 → 18/25 → 9/25`, Physics `17/25 → 16/25 → 7/25`, CS `17/25 → 15/25 → 7/25`, Engineering `8/25 → 3/25 → 4/25`.
  - *Non-STEM:* Business `13/17 → 6/17 → 5/17`, Economics `13/17 → 10/17 → 10/17`, History `12/17 → 3/17 → 8/17`, Law `11/17 → 4/17 → 6/17`, Philosophy `13/16 → 7/16 → 11/16`, Psychology `14/16 → 8/16 → 11/16`.
  - Swapping from the Code/Math slice to the Prose slice shifts Non-STEM `+13.0 pp` while shifting STEM `-25.0 pp` (a `38.0 pp` double dissociation), yet still leaves Prose `25.0 pp` below Stock. Procedural skills concentrate inside `<= 50%` of experts; broad factual knowledge is spread across `> 50%`.

---

## Limitations & Important Caveats

1. **Equal single-GPU hours, not equal sample count (`N=4` vs. `N=1`):** We did not run Stock Best-of-4 (`N=4`), which would require `~45` V100-hours under CPU spill. The `89.63%` vs. `85.98%` comparison is at matched single-V100 wall-clock compute (`11.70` vs. `11.36` GPU-hours across all evaluated suites), not matched `N`.
2. **Where the `2.74×–3.91×` speedup comes from:** On `AIME 2025`, batch size was held fixed (`bs = 10` for both arms), isolating a **`2.74×`** speedup (`9.81` vs. `3.58 tok/s`) strictly from eliminating `13.5 GiB` of PCIe CPU spill. On `HumanEval+`, `LiveCodeBench`, and `MMLU-Pro`, the freed VRAM also allowed `2×` larger batches (`bs = 32/20/32` vs. `16/10/14`), lifting throughput to **`3.33×–3.91×`**. On an 80 GB H100 where the unpruned 35B model already fits in VRAM, speedups will be much smaller (memory-bandwidth bound only, with no PCIe spill to remove).
3. **Fixed token caps & `enable_thinking=False`:** Holding `enable_thinking=False` and fixed token budgets identically across all arms kept comparisons controlled, but caused heavy truncation on `AIME 2025` (`28/30` Stock and `27/30` Pruned runs timed out without a final answer, so `N=4`'s `3 → 5/30` gain comes from sampling completions that finish inside `1536` tokens) and `28/40` `SyntaxError`s on `LiveCodeBench` (`2/6` `HumanEval+` and `1/1` `LiveCodeBench` swaps fixed markdown-fence syntax errors). Treat absolute `AIME 2025` and `LiveCodeBench` numbers as fixed-budget `no-thinking` baselines, not unconstrained model ceilings.
4. **Upstream `HumanEval/32` test bug:** `evalplus/humanevalplus` (`rev d32357cf319e`) was run unmodified; `HumanEval/32` contains a known upstream `*candidate(*inp)` bug affecting all arms identically (effective ceiling `163/164`).
5. **Single-prompt `W8A16` vs. `BF16` parity check:** Before running all `17` shards, we checked `cm_50` `W8A16` against `cm_50` `BF16` on a single coding prompt (`top-1` exact, `5/5` top-5 set overlap with top-3 rank-exact, mean abs logit diff `0.0869`, `0` NaN/Inf). Stock `BF16` vs. `W8A16` was not paired directly.
6. **Slice overlap:** Across the `40` layers, the Code/Math and Prose `50%` slices share an average of `68.0/128` experts (`53.14%`, mean Jaccard `0.365`), meaning `~68` experts per layer are dropped by both slices.

---

## Larger-Scale Weight Exports (Archived Pre-Policy `>4B` Read-Only Artifacts)

Using the same historical zero-shot energy-based `50%` expert slicing (archived pre-`<=4B`-cap, irreversible, read-only; no active `>4B` intervention), we previously exported physically sliced weights for two larger open MoE models (verified bit-exact at the sliced MoE layer against unmodified shards):
- **`Kimi-Linear-48B-A3B` (`256 → 128` experts, `-43.9 GiB`, `MIT`):** [Atlas3D/Kimi-Linear-48B-A3B-Instruct-Cleaved-50pct](https://huggingface.co/Atlas3D/Kimi-Linear-48B-A3B-Instruct-Cleaved-50pct)
- **`Ergo-1.1T-A55B` (`256 → 128` experts, `-268.1 GiB`, `Amazon Ergo Open-Weights`):** [Atlas3D/Ergo-1.1T-Cleaved-50pct-MXFP4](https://huggingface.co/Atlas3D/Ergo-1.1T-Cleaved-50pct-MXFP4)

---

## Pinned Datasets & Reproducibility

All four public evaluation sets are unmodified HuggingFace snapshots pinned by commit SHA:
- `evalplus/humanevalplus` (`d32357cf319e`, `test.jsonl`, `n = 164`)
- `livecodebench/code_generation_lite` (`0fe84c3912ea`, `test6.jsonl`, `40` most recent stdin/stdout AtCoder problems, `2025-03-08` to `2025-04-06`)
- `math-ai/aime25` (`563bb8404243`, `test.jsonl`, `n = 30`)
- `TIGER-Lab/MMLU-Pro` (`b189ec765aa7`, deterministic stratified sample `seed = 20261202`: `100` STEM + `100` Non-STEM)

Aggregated results and plotting code are included directly in this directory: [`pareto_results_qwen35_35b.json`](pareto_results_qwen35_35b.json), [`make_figure.py`](make_figure.py), and [`fig_moe_pruning_results.png`](fig_moe_pruning_results.png). Regenerate the figure locally with `python3 -B make_figure.py`.
