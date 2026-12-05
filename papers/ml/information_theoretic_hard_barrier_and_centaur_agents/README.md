# Information-Theoretic Hard Barriers, Multi-Stage Verification, and Human-AI Escalation Bounds

This companion bundle brings together five standalone Lean `4.36.0` verification suites and six empirical falsification studies measuring when automated checks, multi-stage screening, and human-AI escalation reduce net errors versus when correlated blind spots, check overhead, or human attention limits break them.

All negative results, falsified predictions, operational confounds, and audit caveats are preserved alongside positive measurements. No private paths, internal identifiers, or model binaries are included.

## Contents

- **[`paper_information_theoretic_hard_barrier_and_centaur_agents.md`](paper_information_theoretic_hard_barrier_and_centaur_agents.md)** — Plain-English overview, exact formal bounds, four-rung Pareto synthesis, and empirical results across quantized LLMs (`Qwen3.5-4B`, `Inkling-2-Mini`, `Qwen3.5-0.8B`), wet-lab chemistry (`13,801` raw / `9,049` complete MoleculeNet rows + `1,063` RadonPy polymers), public moderation (`250,000` X Community Notes / `21.79M` ratings + `180` Wikipedia pages), physiological/mechanical time series (`MIT-BIH`, `CWRU`), and `36` days of production multi-agent operations (`11,302` jobs, `8,183` retry sequences).
- **[`PUBLIC_FALSIFICATIONS_AND_CAVEATS_LOG.md`](PUBLIC_FALSIFICATIONS_AND_CAVEATS_LOG.md)** — Complete, unvarnished record of every falsified hypothesis, null finding, confound, and auditor caveat across all eleven underlying studies.
- **`figures/`** — Six 300-DPI summary figures:
  - [`fig_master_four_rung_info_pareto.png`](figures/fig_master_four_rung_info_pareto.png)
  - [`fig_multimodel_atlas_quants.png`](figures/fig_multimodel_atlas_quants.png)
  - [`fig_hostile_unit_economics.png`](figures/fig_hostile_unit_economics.png)
  - [`fig_natural_experiment_notes_wiki.png`](figures/fig_natural_experiment_notes_wiki.png)
  - [`fig_double_blind_cross_substrate.png`](figures/fig_double_blind_cross_substrate.png)
  - [`fig_operations_corpus_vs_laws.png`](figures/fig_operations_corpus_vs_laws.png)

## Supporting Mechanized Lean `4.36.0` Suites

All five proof packages reside under [`formal_lean4/`](../../../formal_lean4/README.md) with zero Mathlib dependencies and zero `Classical.choice` or `sorryAx` axioms:

1. [`formal_lean4/kinetic_proofreading_two_pole/`](../../../formal_lean4/kinetic_proofreading_two_pole/) — Correlated-channel reliability cap (`N_eff <= 1 / rho`), finite optimal proofreading depth (`m*`), `2x2` input-confidence veto + `Hold+Verify` dominance, negative-VOI context pollution vs. immutable snapshots, and the two-sided lamppost bracket.
2. [`formal_lean4/human_ai_three_zone/`](../../../formal_lean4/human_ai_three_zone/) — Exact three-zone division of labor (`Human-Direct`, `Machine-Only`, `Co-Proofreading`), mutual error cutting vs. sycophancy collapse, and the `1 / s_A` (or `1 / rho_AA` under correlated screening) human attention capacity multiplier.
3. [`formal_lean4/negcut_crossover_tw1/`](../../../formal_lean4/negcut_crossover_tw1/) — Exact utility crossover where an extra check destroys net value, sub-linear hub-degree bound (`scanned <= B`), and self-referential loop collapse vs. anchored drift contraction.
4. [`formal_lean4/falsie_truthie_gradient_duality/`](../../../formal_lean4/falsie_truthie_gradient_duality/) — Gradient duality between orthogonal true signal and correlated noise, `247/255` (`96.86%`) interior failure-island miss barrier (`D = 256`), and monotonic `commitOrKeep` ratchet dominance.
5. [`formal_lean4/warlord_containment_mvg_mvd/`](../../../formal_lean4/warlord_containment_mvg_mvd/) — Analytic rollout containment (`W1`–`W5`), `q* -> 0` efficiency collapse under zero-defect ledger verification, `[MVG, MAXVG] x [MVD, MAXVD]` containment window, and coercion/single-shot limits (`scope = ANALYTIC_GAME_THEORETIC_ROLLOUT_MODEL_ONLY`, `sociological_guarantee = false`).

Verify all Lean packages in clean-room mode from the repository root:

```sh
./formal_lean4/verify_all_lean4.sh
```
