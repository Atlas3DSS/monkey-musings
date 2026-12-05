import KineticProofreadingTwoPole1243

open KineticProofreadingTwoPole1243

-- Group 1: Finite-Depth Orthogonal Kinetic Proofreading (m*) & Correlated-Channel Ceiling
#print axioms t_g1_neff_le_inv_rho
#print axioms t_g1_neff_lt_inv_rho_strict
#print axioms t_g1_neff_sat_at_one
#print axioms t_g1_neff_orthogonal_id
#print axioms t_g1_neff_strict_mono_m
#print axioms t_g1_neff_strict_anti_rho
#print axioms t_g1_geom_leak_strict_decay
#print axioms t_g1_stage_cost_strict_linear
#print axioms t_g1_marginal_loss_exact
#print axioms t_g1_marginal_strict_increasing
#print axioms t_g1_marginal_pos_from_bound
#print axioms t_g1_finite_mstar_exists
#print axioms t_g1_minimal_mstar_unique_strict_opt

-- Group 2: 2x2 Input-Confidence Veto Theorem & Dual Low-p_out Theorem
#print axioms t_g2_answer_at_pout_one
#print axioms t_g2_input_veto_pure_iff
#print axioms t_g2_input_veto_mvq_iff
#print axioms t_g2_mvq_dominates_pure
#print axioms t_g2_dual_hold_abstain_dominates
#print axioms t_g2_dual_hold_abstain_zero_cost
#print axioms t_g2_dual_hold_verify_beats_ask_iff
#print axioms t_g2_dual_hold_verify_beats_answer_iff

-- Group 3: Negative-VOI Context Pollution vs. Immutable KV-Snapshot Isolation
#print axioms t_g3_voi_exact_factorization
#print axioms t_g3_negative_voi_iff
#print axioms t_g3_kv_snapshot_restores_nonneg_voi
#print axioms t_g3_kv_snapshot_strict_pos_voi
#print axioms t_g3_kv_snapshot_strictly_dominates_stacked

-- Group 4: Two-Sided Empirical Lamppost Bracket [C_lower, C_upper] & External Breakout
#print axioms t_g4_reff_strict_mono
#print axioms t_g4_reff_inv_rho_eqv_rcap
#print axioms t_g4_self_feedback_rcap_bound
#print axioms t_g4_external_breakout_exact
#print axioms t_g4_lamppost_bracket_narrowing
#print axioms t_g4_lamppost_bracket_converse

-- Constructive Both-Sides Boundary Witnesses
#print axioms w_g1_correlated_ceiling_vs_orthogonal
#print axioms w_g1_mstar_both_sides
#print axioms w_g2_input_veto_both_sides
#print axioms w_g2_dual_hold_both_sides
#print axioms w_g3_voi_both_sides_and_isolation
#print axioms w_g4_breakout_both_sides
#print axioms w_g4_bracket_both_sides
