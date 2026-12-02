/-
  TraceReplay.lean (Native Lean 4 Trace Replay Verifier)

  Reads an exported JSON trace produced by `lean4_trace_bridge.py` from any
  `rollup_ledger.py` run, validates `isValidAcyclicPlan`, replays every action through
  the machine-checked `MonkeysnarksRollup.step` kernel, asserts exact parity with
  Python's committed head & Merkle root, and rejects any malformed, non-monotonic,
  stale-root, or budget-violating trace.
-/
import Lean.Data.Json
import MonkeysnarksRollup

open Lean
open MonkeysnarksRollup

def getStr (j : Json) (k : String) : Except String String := do
  let v ← j.getObjVal? k
  v.getStr?

def getNat (j : Json) (k : String) : Except String Nat := do
  let v ← j.getObjVal? k
  v.getNat?

def getBool (j : Json) (k : String) : Except String Bool := do
  let v ← j.getObjVal? k
  v.getBool?

def getStrList (j : Json) (k : String) : Except String (List String) := do
  let v ← j.getObjVal? k
  let arr ← v.getArr?
  arr.toList.mapM (fun x => x.getStr?)

def parseStepSpec (j : Json) : Except String StepSpec := do
  pure {
    stepId := ← getStr j "step_id"
    dependsOn := ← getStrList j "depends_on"
    requiredInvariants := ← getStrList j "required_invariants"
    maxRetries := ← getNat j "max_retries"
    maxBranches := ← getNat j "max_branches"
  }

def parsePlan (j : Json) : Except String PlanDAG := do
  let stepsArr ← (← j.getObjVal? "steps").getArr?
  let steps ← stepsArr.toList.mapM parseStepSpec
  pure {
    planId := ← getStr j "plan_id"
    sceneBrief := ← getStr j "scene_brief"
    steps := steps
  }

def parseReceipt (j : Json) : Except String VerificationReceipt := do
  pure {
    stepId := ← getStr j "step_id"
    branchId := ← getStr j "branch_id"
    parentRoot := ← getStr j "parent_root"
    codeHash := ← getStr j "code_hash"
    receiptHash := ← getStr j "receipt_hash"
    diagnosticsHash := ← getStr j "diagnostics_hash"
    passed := ← getBool j "passed"
    passedInvariants := ← getStrList j "passed_invariants"
    scoreMicro := ← getNat j "score_micro"
  }

def parseAction (j : Json) : Except String Action := do
  let kind ← getStr j "kind"
  match kind with
  | "beginStep" =>
      pure <| Action.beginStep (← getStr j "step_id")
  | "forkBranch" =>
      pure <| Action.forkBranch
        (← getStr j "step_id")
        (← getStr j "branch_id")
        (← getNat j "attempt_idx")
        (← getStr j "parent_root")
  | "verifyBranch" =>
      let rc ← parseReceipt (← j.getObjVal? "receipt")
      pure <| Action.verifyBranch (← getStr j "branch_id") rc (← getNat j "scratch_tokens")
  | "rollupCommitOrKeep" =>
      pure <| Action.rollupCommitOrKeep
        (← getStr j "step_id")
        (← getStrList j "branch_ids")
        (← getStr j "next_root_if_commit")
  | other => throw s!"Unknown action kind: {other}"

structure ExpectedCommit where
  stepId : String
  branchId : String
  codeHash : String
  scoreMicro : Nat

def parseExpectedCommit (j : Json) : Except String ExpectedCommit := do
  pure {
    stepId := ← getStr j "step_id"
    branchId := ← getStr j "branch_id"
    codeHash := ← getStr j "code_hash"
    scoreMicro := ← getNat j "score_micro"
  }

def checkExpected (s : LedgerState) (expRoot : String) (expHead : List ExpectedCommit) : Except String Unit := do
  if s.merkleRoot != expRoot then
    throw s!"FINAL_MERKLE_ROOT_MISMATCH: lean={s.merkleRoot} python={expRoot}"
  if !s.activeBranches.isEmpty then
    throw s!"UNEVICTED_ACTIVE_BRANCHES: count={s.activeBranches.length}"
  if s.head.length != expHead.length then
    throw s!"HEAD_COUNT_MISMATCH: lean={s.head.length} python={expHead.length}"
  for ec in expHead do
    match lookupHead s.head ec.stepId with
    | none => throw s!"MISSING_COMMITTED_STEP: {ec.stepId}"
    | some art =>
        if art.branchId != ec.branchId then
          throw s!"BRANCH_MISMATCH({ec.stepId}): lean={art.branchId} python={ec.branchId}"
        if art.codeHash != ec.codeHash then
          throw s!"CODE_HASH_MISMATCH({ec.stepId}): lean={art.codeHash} python={ec.codeHash}"
        if art.scoreMicro != ec.scoreMicro then
          throw s!"SCORE_MISMATCH({ec.stepId}): lean={art.scoreMicro} python={ec.scoreMicro}"
        if !(s.coldStore.contains art.codeHash && s.coldStore.contains art.receiptHash) then
          throw s!"COLD_AUDIT_MISSING({ec.stepId})"

def replayFile (path : System.FilePath) : IO UInt32 := do
  let raw ← IO.FS.readFile path
  match Json.parse raw with
  | .error err =>
      IO.eprintln s!"JSON_PARSE_ERROR: {err}"
      return 2
  | .ok root =>
      let res : Except String (Nat × Nat × Nat × Nat × String) := do
        let plan ← parsePlan (← root.getObjVal? "plan")
        if !isValidAcyclicPlan plan then
          throw "INVALID_OR_CYCLIC_PLAN_DAG"
        let genesisRoot ← getStr root "genesis_root"
        let planHash ← getStr root "plan_hash"
        let actsArr ← (← root.getObjVal? "actions").getArr?
        let acts ← actsArr.toList.mapM parseAction
        let expRoot ← getStr root "expected_final_root"
        let expArr ← (← root.getObjVal? "expected_head").getArr?
        let expHead ← expArr.toList.mapM parseExpectedCommit

        let s0 := initState plan genesisRoot planHash
        let m0 := terminationMeasure s0
        let mut cur := s0
        let mut idx := 0
        for act in acts do
          let mPrev := terminationMeasure cur
          match step cur act with
          | none => throw s!"KERNEL_REJECTED_ACTION at index {idx}: {repr act}"
          | some nxt =>
              let mNxt := terminationMeasure nxt
              if !(mNxt < mPrev) then
                throw s!"MEASURE_DESCENT_VIOLATION at index {idx}: {mPrev} -> {mNxt}"
              cur := nxt
              idx := idx + 1
        checkExpected cur expRoot expHead
        pure (acts.length, cur.head.length, m0, terminationMeasure cur, cur.merkleRoot)
      match res with
      | .error e =>
          IO.eprintln s!"LEAN4_TRACE_REPLAY_FAIL: {e}"
          return 1
      | .ok (nActs, nHead, m0, mf, finalRoot) =>
          IO.println s!"LEAN4_TRACE_REPLAY_OK=1 actions={nActs} committed={nHead} measure={m0}->{mf} final_root={finalRoot}"
          return 0

def main (args : List String) : IO UInt32 := do
  match args with
  | [tracePath] => replayFile tracePath
  | _ =>
      IO.eprintln "Usage: rollup-replay <exported_trace.json>"
      return 64
