import HashChainedRollup

-- Axiom audit for all 6 transactional hash-chained roll-up invariants .
-- Expected: zero sorryAx, zero custom axioms (only standard Lean core axioms at most).

#print axioms HashChainedRollup.gate_soundness
#print axioms HashChainedRollup.commit_or_keep_monotonicity
#print axioms HashChainedRollup.commit_or_keep_monotonicity_trace
#print axioms HashChainedRollup.fork_preserves_head
#print axioms HashChainedRollup.verify_preserves_head_and_siblings
#print axioms HashChainedRollup.rollup_preserves_other_steps
#print axioms HashChainedRollup.projection_depends_only_on_head
#print axioms HashChainedRollup.projection_invariant_across_begin_fork_verify
#print axioms HashChainedRollup.projection_invariant_across_failed_trace
#print axioms HashChainedRollup.cold_store_monotone
#print axioms HashChainedRollup.cold_store_monotone_trace
#print axioms HashChainedRollup.audit_completeness_init
#print axioms HashChainedRollup.audit_completeness_preserved
#print axioms HashChainedRollup.audit_completeness_trace
#print axioms HashChainedRollup.rollup_evicts_evaluated_branches
#print axioms HashChainedRollup.step_decreases_measure
#print axioms HashChainedRollup.trace_length_bounded
#print axioms HashChainedRollup.bounded_dag_termination_from_init
#print axioms HashChainedRollup.beginStep_requires_committed_deps
