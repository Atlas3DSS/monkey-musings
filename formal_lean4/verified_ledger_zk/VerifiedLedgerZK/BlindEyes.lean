namespace VerifiedLedgerZK

/-!
# Theorem 1: Blind-Eye Noninterference (Spy-Kids Counterfactual Array)

Models an array of counterfactual "blind eyes" indexed by `ι`.
Each eye `i` evaluates purely as a function of the frozen world state `t*`
and its own assigned thermal fovea slice `slices i`. No inter-eye channel
connects any eye's internal scratchpad or output to another eye.
-/

/-- Full state of the Spy-Kids counterfactual array at frozen state `t*`. -/
structure EyeArrayState (ι FrozenState FoveaSlice InternalState EyeOutput : Type) where
  /-- Frozen checkpoint state `t*` shared read-only across the counterfactual array. -/
  frozenState : FrozenState
  /-- Per-eye assigned thermal fovea slice. -/
  slices : ι → FoveaSlice
  /-- Arbitrary internal state / scratchpad held by each eye. -/
  peerInternals : ι → InternalState
  /-- Prior or concurrent outputs emitted by each eye. -/
  peerOutputs : ι → EyeOutput

/--
Architectural execution semantics of the blind-eye array:
eye `i` depends strictly on `(arr.frozenState, arr.slices i)` with zero inter-eye channel.
-/
def runBlindEye
    {ι FrozenState FoveaSlice InternalState EyeOutput : Type}
    (evalEye : FrozenState → FoveaSlice → EyeOutput)
    (arr : EyeArrayState ι FrozenState FoveaSlice InternalState EyeOutput)
    (i : ι) : EyeOutput :=
  evalEye arr.frozenState (arr.slices i)

/--
**Theorem 1 (`blind_eye_noninterference`):**
For any eye `i` and any two counterfactual array configurations `arr₁, arr₂`
that agree on the frozen state `t*` and on eye `i`'s assigned thermal fovea slice,
eye `i` produces the exact same output regardless of arbitrary modifications
to any other eye's internal state, slice, or output.
-/
theorem blind_eye_noninterference
    {ι FrozenState FoveaSlice InternalState EyeOutput : Type}
    (evalEye : FrozenState → FoveaSlice → EyeOutput)
    (arr₁ arr₂ : EyeArrayState ι FrozenState FoveaSlice InternalState EyeOutput)
    (i : ι)
    (hFrozen : arr₁.frozenState = arr₂.frozenState)
    (hSlice : arr₁.slices i = arr₂.slices i) :
    runBlindEye evalEye arr₁ i = runBlindEye evalEye arr₂ i := by
  unfold runBlindEye
  rw [hFrozen, hSlice]

/-- Permute all eyes according to an index map `π : ι → ι`. -/
def permuteArray
    {ι FrozenState FoveaSlice InternalState EyeOutput : Type}
    (π : ι → ι)
    (arr : EyeArrayState ι FrozenState FoveaSlice InternalState EyeOutput) :
    EyeArrayState ι FrozenState FoveaSlice InternalState EyeOutput where
  frozenState := arr.frozenState
  slices := fun j => arr.slices (π j)
  peerInternals := fun j => arr.peerInternals (π j)
  peerOutputs := fun j => arr.peerOutputs (π j)

/--
Permuting peer eyes via any index map `π` that fixes eye `i` (`π i = i`)
leaves eye `i`'s output completely unchanged.
-/
theorem blind_eye_peer_permutation_invariance
    {ι FrozenState FoveaSlice InternalState EyeOutput : Type}
    (evalEye : FrozenState → FoveaSlice → EyeOutput)
    (arr : EyeArrayState ι FrozenState FoveaSlice InternalState EyeOutput)
    (π : ι → ι)
    (i : ι)
    (hFix : π i = i) :
    runBlindEye evalEye (permuteArray π arr) i = runBlindEye evalEye arr i := by
  apply blind_eye_noninterference
  · rfl
  · simp [permuteArray, hFix]

/-- Overwrite internal states and outputs across all eyes while leaving `t*` and `slices i` intact. -/
def perturbPeers
    {ι FrozenState FoveaSlice InternalState EyeOutput : Type}
    [DecidableEq ι]
    (arr : EyeArrayState ι FrozenState FoveaSlice InternalState EyeOutput)
    (i : ι)
    (altSlices : ι → FoveaSlice)
    (altInternals : ι → InternalState)
    (altOutputs : ι → EyeOutput) :
    EyeArrayState ι FrozenState FoveaSlice InternalState EyeOutput where
  frozenState := arr.frozenState
  slices := fun j => if j = i then arr.slices i else altSlices j
  peerInternals := altInternals
  peerOutputs := altOutputs

/--
Explicit zero-covert-channel corollary: replacing every peer eye `j ≠ i`'s slice
and replacing all eyes' internal state and output tables cannot alter eye `i`'s output.
-/
theorem blind_eye_zero_covert_channel
    {ι FrozenState FoveaSlice InternalState EyeOutput : Type}
    [DecidableEq ι]
    (evalEye : FrozenState → FoveaSlice → EyeOutput)
    (arr : EyeArrayState ι FrozenState FoveaSlice InternalState EyeOutput)
    (i : ι)
    (altSlices : ι → FoveaSlice)
    (altInternals : ι → InternalState)
    (altOutputs : ι → EyeOutput) :
    runBlindEye evalEye (perturbPeers arr i altSlices altInternals altOutputs) i =
      runBlindEye evalEye arr i := by
  apply blind_eye_noninterference
  · rfl
  · simp [perturbPeers]

end VerifiedLedgerZK
