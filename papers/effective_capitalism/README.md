# Effective Capitalism: Two-Tranche Municipal Compute Finance & Sovereign Silicon Economics

> **Status: Pre-Release — Open Request for Independent Validation and Due Diligence**  
> **Author:** Atlas 3D  
> **License:** CC0 1.0 Universal (papers & documentation); Apache-2.0 (Lean 4 proofs, Circom circuits, Solidity contracts & scripts).

This pillar isolates the financial and silicon-economics specification for **Effective Capitalism**: financing community-owned local and regional AI compute via self-liquidating municipal bonds and Census-calibrated Civic Equity without capital ballot capture or municipal operating-service risk.

## Contents

- **[EFFECTIVE_CAPITALISM_AND_SOVEREIGN_COMPUTE.md](EFFECTIVE_CAPITALISM_AND_SOVEREIGN_COMPUTE.md)** — Full Pre-Release specification and economic audit covering:
  - **Two-Tranche Architecture:** Tranche 1 non-recourse auto-extending revenue/capital bonds retiring to `$0` principal (`0` voting weight) paired with Tranche 2 Census-calibrated `10%–15%` (`12%` target) Civic Equity locking `>= 83%–85%` into essential municipal operations plus an equal resident dividend pool and non-overdraftable P2P DEX liquidity reserve (`p = R / S`).
  - **Live Silicon & Scored-Window Power Audit:** Per-GPU and scored-window filtered telemetry across `1× RTX 4090`, `1× RTX PRO 6000 Blackwell`, and live `1× NVIDIA B300 SXM6 AC (sm_103a)` comparing `atlas-ingine` against `llama.cpp`, `vLLM 0.34.0`, and `SGLang 0.5.9 / 0.5.23`.
  - **Neocloud Scissors vs. Three-Scope US County Panel (`50` State Tax Bases / `3,127` Counties):** Explicit separation of `MEASURED_SILICON`, `CALIBRATED_1XB300_MEASURED`, `HYBRID_1XB300_SCALED_MULTI_GPU`, and `PARAMETRIC_SCALING_BOUNDS_UNMEASURED` rows, plus all `8/8` verified adversarial failure regimes (`F1–F8`).
  - **Two-Way Non-Dictate Symmetry:** Formal protection against both capital coercion of local ballots/zoning and municipal expropriation of investor yield.
  - **Real-World Texas ERCOT Grid Grounding:** Primary-source comparison distinguishing historical `>= 75 MW` SHA-256 Bitcoin ASIC Large Flexible Loads from the August 2026 Luxor Energy + Bentaus live ERCOT 4CP GPU inference curtailment milestone (`~25%` draw in `< 500 ms`), grounded in Duke Nicholas Institute (`0.25%–1.0%` = `22–88 hrs/yr`), Princeton ORFEUS/Vatic, Texas SB 6, and our audited `50%`-duty owned-card economics + `704/704` CRC32C NVMe persistence at `100M` tokens.

## Machine-Checked Lean 4.36.0 Companion Proofs (`30` Theorems, `0 sorry`, `0` Custom Axioms)

Verify directly from scratch via `cd ../../formal_lean4 && ./verify_all_lean4.sh`:

- **[`../../formal_lean4/verified_ledger_zk/VerifiedLedgerZK/EffectiveCapitalism.lean`](../../formal_lean4/verified_ledger_zk/VerifiedLedgerZK/EffectiveCapitalism.lean)** (`14` theorems): `calibrated_tax_split_conservation_and_ops_floor`, `compute_waterfall_exact_conservation`, `non_recourse_essential_services_immunity`, `bond_self_liquidation_zero_permanent_extraction`, `bond_principal_monotone_retirement`, `two_tranche_zero_capital_ballot_capture`, `rd_super_deduction_non_arbitrageable`, `calibrated_21pct_1067_rd_super_deduction_safe`, `effective_capitalism_full_soundness`, `proportional_fork_conservation_and_fair_share`, `no_single_chamber_emergency_treasury_drain`, `macro_ubi_pool_exact_conservation_and_non_overdraft`, `tax_backed_compute_bond_preserves_83pct_essential_ops`, `dex_floor_backstop_solvency_and_zero_muni_drain`.
- **[`../../formal_lean4/sovereign_dc_econ_proof/SovereignDCEconProof.lean`](../../formal_lean4/sovereign_dc_econ_proof/SovereignDCEconProof.lean)** (`16` theorems): `consensus_two_way_symmetry`, `capital_cannot_coerce_provincialism_or_ballot`, `community_cannot_expropriate_or_trap_capital`, `local_veto_cannot_prevent_global_growth`, `mutual_walkaway_preserves_payoff_floor`, `debt_free_ownership_at_maturity`, `dscr_underwater_under_deflation`, `efficiency_rescue_dscr_flip`, `financing_scissors_muni_strictly_dominates_spv`, `jevons_unit_elasticity_revenue_conservation`, `adversarial_inelastic_rescue_still_fails`, `adversarial_post_saturation_cliff`, `county_tax_floor_conservation`, `nonrecourse_essential_services_invariance`, `verified_50_jurisdiction_pooled_bounds_and_falsification_witnesses`, `panel_universal_tax_floor_conservation`.
