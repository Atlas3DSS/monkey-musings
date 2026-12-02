/-
  MonkeysnarksRollup.Model 

  Exact executable host state machine mirroring `rollup_ledger.py` 1:1.
  Pure Lean 4 core (zero external dependencies, zero sorry, zero axioms).
-/

namespace MonkeysnarksRollup

structure StepSpec where
  stepId : String
  dependsOn : List String
  requiredInvariants : List String
  maxRetries : Nat
  maxBranches : Nat
  deriving Repr, DecidableEq

structure PlanDAG where
  planId : String
  sceneBrief : String
  steps : List StepSpec
  deriving Repr, DecidableEq

structure VerificationReceipt where
  stepId : String
  branchId : String
  parentRoot : String
  codeHash : String
  receiptHash : String
  diagnosticsHash : String
  passed : Bool
  passedInvariants : List String
  scoreMicro : Nat
  deriving Repr, DecidableEq

structure CommittedArtifact where
  stepId : String
  branchId : String
  attemptIdx : Nat
  codeHash : String
  receiptHash : String
  passedInvariants : List String
  scoreMicro : Nat
  parentRoot : String
  commitRoot : String
  deriving Repr, DecidableEq

structure BranchOverlay where
  branchId : String
  stepId : String
  parentRoot : String
  attemptIdx : Nat
  codeHash : Option String
  receipt : Option VerificationReceipt
  scratchTokens : Nat
  deriving Repr, DecidableEq

structure StepBudget where
  retriesUsed : Nat
  branchesForked : Nat
  deriving Repr, DecidableEq

structure LedgerState where
  plan : PlanDAG
  head : List (String × CommittedArtifact)
  merkleRoot : String
  budgets : List (String × StepBudget)
  activeBranches : List BranchOverlay
  coldStore : List String
  deriving Repr, DecidableEq

structure WorkerProjection where
  planId : String
  sceneBrief : String
  stepId : String
  parentRoot : String
  depSummaries : List (String × String × Nat)
  currentBest : Option (String × Nat × List String)
  deriving Repr, DecidableEq

inductive Action where
  | beginStep (sid : String)
  | forkBranch (sid : String) (bid : String) (attemptIdx : Nat) (parentRoot : String)
  | verifyBranch (bid : String) (rc : VerificationReceipt) (scratchTokens : Nat)
  | rollupCommitOrKeep (sid : String) (bids : List String) (nextRootIfCommit : String)
  deriving Repr, DecidableEq

-- ---------------------------------------------------------------------------
-- Pure List Helpers
-- ---------------------------------------------------------------------------

def subsetList (xs ys : List String) : Bool :=
  xs.all (fun x => ys.contains x)

def lookupStep (steps : List StepSpec) (sid : String) : Option StepSpec :=
  steps.find? (fun s => s.stepId == sid)

def lookupHead (h : List (String × CommittedArtifact)) (sid : String) : Option CommittedArtifact :=
  match h with
  | [] => none
  | (k, v) :: rest => if k == sid then some v else lookupHead rest sid

def setHead (h : List (String × CommittedArtifact)) (sid : String) (art : CommittedArtifact) :
    List (String × CommittedArtifact) :=
  match h with
  | [] => [(sid, art)]
  | (k, v) :: rest =>
      if k == sid then (sid, art) :: rest else (k, v) :: setHead rest sid art

def lookupBudget (bs : List (String × StepBudget)) (sid : String) : StepBudget :=
  match bs with
  | [] => { retriesUsed := 0, branchesForked := 0 }
  | (k, v) :: rest => if k == sid then v else lookupBudget rest sid

def setBudget (bs : List (String × StepBudget)) (sid : String) (b : StepBudget) :
    List (String × StepBudget) :=
  match bs with
  | [] => [(sid, b)]
  | (k, v) :: rest =>
      if k == sid then (sid, b) :: rest else (k, v) :: setBudget rest sid b

def lookupBranch (brs : List BranchOverlay) (bid : String) : Option BranchOverlay :=
  match brs with
  | [] => none
  | b :: rest => if b.branchId == bid then some b else lookupBranch rest bid

def updateBranch (brs : List BranchOverlay) (bid : String) (nb : BranchOverlay) : List BranchOverlay :=
  match brs with
  | [] => []
  | b :: rest => if b.branchId == bid then nb :: rest else b :: updateBranch rest bid nb

def addCold (store : List String) (h : String) : List String :=
  if store.contains h then store else h :: store

def addCold3 (store : List String) (h1 h2 h3 : String) : List String :=
  addCold (addCold (addCold store h1) h2) h3

-- ---------------------------------------------------------------------------
-- Acyclic DAG Validator (index-rank topological check)
-- ---------------------------------------------------------------------------

def stepRankAux (steps : List StepSpec) (sid : String) (idx : Nat) : Option Nat :=
  match steps with
  | [] => none
  | s :: rest => if s.stepId == sid then some idx else stepRankAux rest sid (idx + 1)

def stepRank (steps : List StepSpec) (sid : String) : Option Nat :=
  stepRankAux steps sid 0

def uniqueStepIds : List StepSpec → Bool
  | [] => true
  | s :: rest => !(rest.any (fun r => r.stepId == s.stepId)) && uniqueStepIds rest

/-- Checks unique step IDs, positive retry/branch budgets, and strict topological order
    (every dependency appears strictly earlier in `plan.steps`). -/
def isValidAcyclicPlan (plan : PlanDAG) : Bool :=
  uniqueStepIds plan.steps &&
  plan.steps.all (fun s =>
    decide (s.maxRetries > 0) &&
    decide (s.maxBranches > 0) &&
    s.dependsOn.all (fun dep =>
      match stepRank plan.steps dep, stepRank plan.steps s.stepId with
      | some rd, some rs => decide (rd < rs)
      | _, _ => false))

-- ---------------------------------------------------------------------------
-- O(1) HBM Worker Context Projection (Depends ONLY on Plan + Committed Head)
-- ---------------------------------------------------------------------------

def projectWorkerContext (s : LedgerState) (sid : String) : WorkerProjection :=
  let depIds :=
    match lookupStep s.plan.steps sid with
    | some spec => spec.dependsOn
    | none => []
  let depSums := depIds.filterMap (fun dep =>
    match lookupHead s.head dep with
    | some art => some (dep, art.codeHash, art.scoreMicro)
    | none => none)
  let curBest :=
    match lookupHead s.head sid with
    | some art => some (art.codeHash, art.scoreMicro, art.passedInvariants)
    | none => none
  { planId := s.plan.planId
    sceneBrief := s.plan.sceneBrief
    stepId := sid
    parentRoot := s.merkleRoot
    depSummaries := depSums
    currentBest := curBest }

-- ---------------------------------------------------------------------------
-- Initial State & Admissibility / Monotonicity Predicates
-- ---------------------------------------------------------------------------

def initState (plan : PlanDAG) (genesisRoot : String) (planHash : String) : LedgerState :=
  { plan := plan
    head := []
    merkleRoot := genesisRoot
    budgets := plan.steps.map (fun s => (s.stepId, { retriesUsed := 0, branchesForked := 0 }))
    activeBranches := []
    coldStore := [planHash] }

def isAdmissibleBranch (s : LedgerState) (spec : StepSpec) (b : BranchOverlay) : Bool :=
  match b.receipt with
  | none => false
  | some rc =>
      (b.stepId == spec.stepId) &&
      (rc.stepId == spec.stepId) &&
      (rc.branchId == b.branchId) &&
      rc.passed &&
      (rc.parentRoot == s.merkleRoot) &&
      subsetList spec.requiredInvariants rc.passedInvariants &&
      s.coldStore.contains rc.codeHash &&
      s.coldStore.contains rc.receiptHash

def overlayScore (b : BranchOverlay) : Nat :=
  match b.receipt with
  | some rc => rc.scoreMicro
  | none => 0

def pickBestAux (cur : BranchOverlay) (rest : List BranchOverlay) : BranchOverlay :=
  match rest with
  | [] => cur
  | b :: tail =>
      if overlayScore b > overlayScore cur then pickBestAux b tail else pickBestAux cur tail

def pickBest (cands : List BranchOverlay) : Option BranchOverlay :=
  match cands with
  | [] => none
  | b :: rest => some (pickBestAux b rest)

def rollupSelect (s : LedgerState) (spec : StepSpec) (bids : List String) : Option BranchOverlay :=
  pickBest ((s.activeBranches.filter (fun b => bids.contains b.branchId)).filter (isAdmissibleBranch s spec))

def canAdvance (prior : Option CommittedArtifact) (rc : VerificationReceipt) : Bool :=
  match prior with
  | none => true
  | some p => subsetList p.passedInvariants rc.passedInvariants && decide (rc.scoreMicro > p.scoreMicro)

-- ---------------------------------------------------------------------------
-- Atomic Transactional State Transition Kernel
-- ---------------------------------------------------------------------------

def incRetries (b : StepBudget) : StepBudget :=
  { retriesUsed := b.retriesUsed + 1, branchesForked := b.branchesForked }

def incBranches (b : StepBudget) : StepBudget :=
  { retriesUsed := b.retriesUsed, branchesForked := b.branchesForked + 1 }

def step (s : LedgerState) (act : Action) : Option LedgerState :=
  match act with
  | Action.beginStep sid =>
      match lookupStep s.plan.steps sid with
      | none => none
      | some spec =>
          let depsOk := spec.dependsOn.all (fun dep => (lookupHead s.head dep).isSome)
          let bud := lookupBudget s.budgets sid
          if depsOk && decide (bud.retriesUsed < spec.maxRetries) then
            some { s with budgets := setBudget s.budgets sid (incRetries bud) }
          else
            none

  | Action.forkBranch sid bid attemptIdx parentRoot =>
      match lookupStep s.plan.steps sid with
      | none => none
      | some spec =>
          let bud := lookupBudget s.budgets sid
          let freshId := (lookupBranch s.activeBranches bid).isNone
          if freshId && (parentRoot == s.merkleRoot) && decide (bud.branchesForked < spec.maxBranches) then
            let ov : BranchOverlay :=
              { branchId := bid
                stepId := sid
                parentRoot := parentRoot
                attemptIdx := attemptIdx
                codeHash := none
                receipt := none
                scratchTokens := 0 }
            some { s with
              budgets := setBudget s.budgets sid (incBranches bud)
              activeBranches := ov :: s.activeBranches }
          else
            none

  | Action.verifyBranch bid rc scratchTokens =>
      match lookupBranch s.activeBranches bid with
      | none => none
      | some ov =>
          if ov.receipt.isNone && (rc.branchId == bid) && (rc.stepId == ov.stepId) && (rc.parentRoot == ov.parentRoot) then
            let ov' : BranchOverlay :=
              { ov with
                codeHash := some rc.codeHash
                receipt := some rc
                scratchTokens := scratchTokens }
            let cold' := addCold3 s.coldStore rc.codeHash rc.receiptHash rc.diagnosticsHash
            some { s with
              activeBranches := updateBranch s.activeBranches bid ov'
              coldStore := cold' }
          else
            none

  | Action.rollupCommitOrKeep sid bids nextRootIfCommit =>
      match lookupStep s.plan.steps sid with
      | none => none
      | some spec =>
          let selected := s.activeBranches.filter (fun b => bids.contains b.branchId)
          let allMatchStep := selected.all (fun b => b.stepId == sid)
          if !(selected.isEmpty) && allMatchStep then
            let evictedActive := s.activeBranches.filter (fun b => !(bids.contains b.branchId))
            match rollupSelect s spec bids with
            | some win =>
                match win.receipt with
                | some rc =>
                    if canAdvance (lookupHead s.head sid) rc then
                      let art : CommittedArtifact :=
                        { stepId := sid
                          branchId := win.branchId
                          attemptIdx := win.attemptIdx
                          codeHash := rc.codeHash
                          receiptHash := rc.receiptHash
                          passedInvariants := rc.passedInvariants
                          scoreMicro := rc.scoreMicro
                          parentRoot := s.merkleRoot
                          commitRoot := nextRootIfCommit }
                      some { s with
                        head := setHead s.head sid art
                        merkleRoot := nextRootIfCommit
                        activeBranches := evictedActive }
                    else
                      some { s with activeBranches := evictedActive }
                | none =>
                    some { s with activeBranches := evictedActive }
            | none =>
                some { s with activeBranches := evictedActive }
          else
            none

def runTrace (s : LedgerState) (acts : List Action) : Option LedgerState :=
  match acts with
  | [] => some s
  | a :: rest =>
      match step s a with
      | none => none
      | some s' => runTrace s' rest

-- ---------------------------------------------------------------------------
-- Termination Measure (Strict Descent on Every Valid Step)
-- ---------------------------------------------------------------------------

def countUnverified (brs : List BranchOverlay) : Nat :=
  match brs with
  | [] => 0
  | b :: rest => (if b.receipt.isNone then 1 else 0) + countUnverified rest

def sumRemainingRetriesAux (steps : List StepSpec) (bs : List (String × StepBudget)) : Nat :=
  match steps with
  | [] => 0
  | sp :: rest => (sp.maxRetries - (lookupBudget bs sp.stepId).retriesUsed) + sumRemainingRetriesAux rest bs

def sumRemainingBranchesAux (steps : List StepSpec) (bs : List (String × StepBudget)) : Nat :=
  match steps with
  | [] => 0
  | sp :: rest => (sp.maxBranches - (lookupBudget bs sp.stepId).branchesForked) + sumRemainingBranchesAux rest bs

def terminationMeasure (s : LedgerState) : Nat :=
  4 * sumRemainingRetriesAux s.plan.steps s.budgets +
  4 * sumRemainingBranchesAux s.plan.steps s.budgets +
  2 * countUnverified s.activeBranches +
  s.activeBranches.length

def AuditComplete (s : LedgerState) : Prop :=
  (∀ sid art, lookupHead s.head sid = some art →
      s.coldStore.contains art.codeHash = true ∧
      s.coldStore.contains art.receiptHash = true) ∧
  (∀ b, b ∈ s.activeBranches → ∀ rc, b.receipt = some rc →
      s.coldStore.contains rc.codeHash = true ∧
      s.coldStore.contains rc.receiptHash = true ∧
      s.coldStore.contains rc.diagnosticsHash = true)

end MonkeysnarksRollup
