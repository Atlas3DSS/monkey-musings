import VerifiedLedgerZK.DunbarFractal

namespace VerifiedLedgerZK

/-!
# Theorem 7: Bi-Directional Freedom of Association (Exit, Quorum Removal & Non-Confiscation)

Formalizes the complete voluntary lifecycle of membership inside Dunbar-150 fractal groups so that
consensus guarantees freedom of association in *every* direction — join, unilateral exit,
supermajority consensus removal, and clean forking — without hostage-taking, unilateral dictator
kicks, vested-stake confiscation, or cross-group retaliation:

1. **Unilateral Voluntary Exit (`voluntary_exit_unconditional`)**:
   Any active member of group `g` can exit `g` unilaterally in a single step with zero permission
   from admins or peers; immediately transitions their status in `g` to `exited` (`¬ isActive`).
2. **Zero Dictator Kick / Quorum-Only Removal (`removal_requires_quorum`)**:
   Removal of member `m` from group `g` requires `votes * denom ≥ activeCount * numer`
   (e.g., `2/3` supermajority of verified active members in `g`, with `1` nullifier = `1` vote).
   A single admin or minority (`votes = 1` when `activeCount ≥ 2` and `numer = 2, denom = 3`, or
   any `votes * denom < activeCount * numer`) strictly cannot remove a member.
3. **Non-Confiscation of Vested Rights (`disassociation_preserves_vested_equity`)**:
   Neither voluntary exit nor consensus removal alters any member's already-vested civic equity
   or accrued dividend entitlement (`vestedEquity` is invariant under both transitions).
4. **Cross-Group & Fork Isolation (`disassociation_preserves_other_scopes`)**:
   Exiting or being removed from group `g` leaves every other group `g' ≠ g` — including every
   other scoped identity nullifier, active membership, and ability to form/join a clean fork
   `g_fork ≠ g` — completely unchanged.
5. **Sybil-Safe Lifecycle & Mutual-Consent Re-Entry (`reentry_requires_mutual_consent_and_fresh_epoch`)**:
   Within the same scope epoch, nullifier replay blocks Sybil duplication; re-entering group `g`
   after exit or removal requires BOTH the member's voluntary consent AND a fresh epoch/rejoin
   authorization (so removed members cannot spam-rejoin without group consent, and exited members
   cannot be forced back in without self-consent).
-/

/-- Membership lifecycle state of a verified citizen inside a specific group scope. -/
inductive MemberStatus where
  | none
  | active
  | exited
  | removed
  deriving DecidableEq

/-- Multi-group association ledger separating group membership from vested equity and epoch nullifiers. -/
structure AssociationState (Group Member Epoch : Type) where
  /-- Current membership status per `(group, member)`. -/
  status : Group → Member → MemberStatus
  /-- Already-vested civic equity / accrued dividend balance per member (non-confiscatable). -/
  vestedEquity : Member → Nat
  /-- Per-group active verified member count (bounded by Dunbar-150). -/
  activeCount : Group → Nat
  /-- Per-group constitutional removal threshold numerator/denominator (e.g. `2 / 3`). -/
  removalNumer : Group → Nat
  removalDenom : Group → Nat
  /-- Scoped epoch nullifier consumption `(group, epoch, member)`. -/
  nullifierUsed : Group → Epoch → Member → Prop

/-- Whether `m` is currently an active member of group `g`. -/
def isActive {Group Member Epoch : Type}
    (st : AssociationState Group Member Epoch) (g : Group) (m : Member) : Prop :=
  st.status g m = .active

/-- Constitutional supermajority check: `yesVotes * denom ≥ activeCount * numer` (with `yesVotes > 0`). -/
def meetsRemovalQuorum {Group Member Epoch : Type}
    (st : AssociationState Group Member Epoch) (g : Group) (yesVotes : Nat) : Prop :=
  0 < yesVotes ∧ yesVotes * st.removalDenom g ≥ st.activeCount g * st.removalNumer g

/-- Unilateral voluntary exit of member `m` from group `g`: requires zero external approval. -/
def leaveGroup {Group Member Epoch : Type} [DecidableEq Group] [DecidableEq Member]
    (st : AssociationState Group Member Epoch) (g : Group) (m : Member) :
    AssociationState Group Member Epoch where
  status := fun g' m' => if g' = g ∧ m' = m then .exited else st.status g' m'
  vestedEquity := st.vestedEquity
  activeCount := fun g' => if g' = g then st.activeCount g' - 1 else st.activeCount g'
  removalNumer := st.removalNumer
  removalDenom := st.removalDenom
  nullifierUsed := st.nullifierUsed

/-- Consensus removal of member `m` from group `g`, gated strictly by a quorum proof `hQuorum`. -/
def removeMember {Group Member Epoch : Type} [DecidableEq Group] [DecidableEq Member]
    (st : AssociationState Group Member Epoch) (g : Group) (m : Member)
    (yesVotes : Nat) (_hQuorum : meetsRemovalQuorum st g yesVotes) :
    AssociationState Group Member Epoch where
  status := fun g' m' => if g' = g ∧ m' = m then .removed else st.status g' m'
  vestedEquity := st.vestedEquity
  activeCount := fun g' => if g' = g then st.activeCount g' - 1 else st.activeCount g'
  removalNumer := st.removalNumer
  removalDenom := st.removalDenom
  nullifierUsed := st.nullifierUsed

/--
**Theorem 7.1 (`voluntary_exit_unconditional`):**
Any member `m` in group `g` can exit unconditionally via `leaveGroup`:
after exiting, `status g m = .exited`, `¬ isActive (leaveGroup st g m) g m`,
and no external permission hypothesis is required.
-/
theorem voluntary_exit_unconditional
    {Group Member Epoch : Type} [DecidableEq Group] [DecidableEq Member]
    (st : AssociationState Group Member Epoch) (g : Group) (m : Member) :
    (leaveGroup st g m).status g m = .exited ∧
    ¬ isActive (leaveGroup st g m) g m := by
  have hStat : (leaveGroup st g m).status g m = .exited := by
    simp [leaveGroup]
  refine ⟨hStat, ?_⟩
  intro hAct
  unfold isActive at hAct
  rw [hStat] at hAct
  cases hAct

/--
**Theorem 7.2 (`removal_requires_quorum`):**
1. Under any `2/3` constitutional supermajority (`removalNumer g = 2`, `removalDenom g = 3`),
   a single unilateral actor (`yesVotes = 1`) strictly fails quorum whenever `activeCount g ≥ 2`
   (zero dictator kicks).
2. In general, any minority coalition (`yesVotes * denom < activeCount * numer`) strictly fails
   `meetsRemovalQuorum`.
-/
theorem removal_requires_quorum
    {Group Member Epoch : Type}
    (st : AssociationState Group Member Epoch) (g : Group) :
    (st.removalNumer g = 2 → st.removalDenom g = 3 → st.activeCount g ≥ 2 →
      ¬ meetsRemovalQuorum st g 1) ∧
    (∀ yesVotes : Nat, yesVotes * st.removalDenom g < st.activeCount g * st.removalNumer g →
      ¬ meetsRemovalQuorum st g yesVotes) := by
  constructor
  · intro hNum hDen hCnt hQ
    have hGe := hQ.2
    rw [hNum, hDen] at hGe
    omega
  · intro yesVotes hLt hQ
    have hGe := hQ.2
    omega

/--
**Theorem 7.3 (`disassociation_preserves_vested_equity`):**
Neither voluntary exit (`leaveGroup`) nor quorum removal (`removeMember`) can confiscate or
alter ANY member's already-vested civic equity or accrued dividend balance.
-/
theorem disassociation_preserves_vested_equity
    {Group Member Epoch : Type} [DecidableEq Group] [DecidableEq Member]
    (st : AssociationState Group Member Epoch) (g : Group) (m target : Member)
    (yesVotes : Nat) (hQuorum : meetsRemovalQuorum st g yesVotes) :
    (leaveGroup st g m).vestedEquity target = st.vestedEquity target ∧
    (removeMember st g m yesVotes hQuorum).vestedEquity target = st.vestedEquity target :=
  ⟨rfl, rfl⟩

/--
**Theorem 7.4 (`disassociation_preserves_other_scopes`):**
Exiting or being removed from group `g` leaves:
1. every member's status in every other group `g' ≠ g` (including clean forks) untouched,
2. every other peer `m' ≠ m`'s status in `g` untouched, and
3. every scoped nullifier record across every group/epoch untouched.
-/
theorem disassociation_preserves_other_scopes
    {Group Member Epoch : Type} [DecidableEq Group] [DecidableEq Member]
    (st : AssociationState Group Member Epoch) (g g' : Group) (m m' : Member)
    (yesVotes : Nat) (hQuorum : meetsRemovalQuorum st g yesVotes)
    (hDiffGroup : g' ≠ g) (hDiffMember : m' ≠ m) :
    ((leaveGroup st g m).status g' m = st.status g' m) ∧
    ((removeMember st g m yesVotes hQuorum).status g' m = st.status g' m) ∧
    ((leaveGroup st g m).status g m' = st.status g m') ∧
    ((removeMember st g m yesVotes hQuorum).status g m' = st.status g m') ∧
    ((leaveGroup st g m).nullifierUsed = st.nullifierUsed) ∧
    ((removeMember st g m yesVotes hQuorum).nullifierUsed = st.nullifierUsed) := by
  refine ⟨?_, ?_, ?_, ?_, rfl, rfl⟩
  · simp [leaveGroup, hDiffGroup]
  · simp [removeMember, hDiffGroup]
  · simp [leaveGroup, hDiffMember]
  · simp [removeMember, hDiffMember]

/-- Mutual-consent re-entry predicate for a fresh epoch `e` in group `g`:
requires (1) fresh unused scoped nullifier in `(g, e)`, (2) member self-consent, and
(3) group admission consent (required whenever the member was previously removed). -/
def canReenterGroup {Group Member Epoch : Type}
    (st : AssociationState Group Member Epoch)
    (memberConsents : Group → Member → Epoch → Prop)
    (groupConsents : Group → Member → Epoch → Prop)
    (g : Group) (m : Member) (e : Epoch) : Prop :=
  ¬ st.nullifierUsed g e m ∧
  memberConsents g m e ∧
  (st.status g m = .removed → groupConsents g m e)

/--
**Theorem 7.5 (`reentry_requires_mutual_consent_and_fresh_epoch`):**
1. A previously used epoch nullifier (`st.nullifierUsed g e m`) strictly blocks Sybil replay.
2. Without member self-consent (`¬ memberConsents g m e`), no group can force a member back in.
3. After consensus removal (`st.status g m = .removed`), re-entry strictly requires group consent
   (`¬ groupConsents g m e → ¬ canReenterGroup ...`).
-/
theorem reentry_requires_mutual_consent_and_fresh_epoch
    {Group Member Epoch : Type}
    (st : AssociationState Group Member Epoch)
    (memberConsents groupConsents : Group → Member → Epoch → Prop)
    (g : Group) (m : Member) (e : Epoch) :
    (st.nullifierUsed g e m → ¬ canReenterGroup st memberConsents groupConsents g m e) ∧
    (¬ memberConsents g m e → ¬ canReenterGroup st memberConsents groupConsents g m e) ∧
    (st.status g m = .removed → ¬ groupConsents g m e →
      ¬ canReenterGroup st memberConsents groupConsents g m e) := by
  refine ⟨?_, ?_, ?_⟩
  · intro hUsed hCan; exact hCan.1 hUsed
  · intro hNoSelf hCan; exact hNoSelf hCan.2.1
  · intro hRem hNoGrp hCan; exact hNoGrp (hCan.2.2 hRem)

end VerifiedLedgerZK
