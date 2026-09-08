# Proposal: Fitness rail single-unit model (OB-2) + engine migration

**Status:** NOT APPLIED. Staged as a proposal only, per the money-path hard gate
(`CLAUDE.md` Engineering Method: "Dwolla / Plaid / StoreKit / settlement /
consequence-execution logic is NEVER changed autonomously — findings are staged
as proposals; the founder converts them with an explicit approval").

**Source commit:** `739344ac9699b844f8894dcb9094670945ef79c0` on branch
`onboarding-redesign` ("feat(onboarding): fitness rail single-unit model (OB-2)
+ engine migration"), Task 10 of the onboarding-redesign plan, controller
rulings R-T10-1 / R-T10-2.

**Patch file:** `.planning/proposals/2026-09-fitness-single-unit.patch`
(`git show 739344a` output, unapplied).

## What OB-2 changes

The commit replaces the shipped fitness-onboarding model — a *compound* goal
config (a primary type plus an optional secondary "active minutes" band,
`CompoundFitnessGoal`) — with a **single-unit** model: the member picks exactly
one measurement (steps / calories / minutes / workouts) and one target range
for that unit, with no secondary. Concretely:

- `Screen11_FitnessConfig.swift` splits into two internal steps under one
  `OnboardingScreen.fitnessConfig` case: `fitGoal` ("How do you want it
  measured?", single-select) and `fitTarget` ("How much?", a unit-appropriate
  range). `OnboardingState.swift` and `OnboardingContainerView.swift` are
  untouched by this design (no new routing-spine case) — this part is
  genuinely non-visual-adjacent in shape but is entangled with the model
  change below, which is why it rides along in one commit rather than
  splitting cleanly like `e322721` did.
- `Tithe/Services/OnboardingStore.swift` gains
  `saveSingleUnitFitnessGoal(type:target:)`, a new write path that always
  clears `activeMinutesEnabled` — i.e. onboarding going forward can no longer
  produce a compound (primary + secondary) record. The in-app Settings fitness
  editor keeps its compound-secondary capability untouched; only the
  onboarding write path changes.
- **`Tithe/Models/ConsequenceRecord.swift`** (+9 lines): `CompoundFitnessGoal
  .fromOnboarding()` calls a new `FitnessGoalMigration
  .migrateLegacyCompoundGoalIfNeeded(defaults)` at the top of its read path.
  This force-migrates a legacy on-disk goal-config record — one with
  `fitnessPrimaryType` absent and `activeMinutesEnabled=true` (the retired
  screen's exact write shape) — to steps-primary, minutes retired. It is a
  no-op for any member not in that exact legacy shape.

## Why this is money-adjacent

`ConsequenceRecord.swift` is the model behind the fitness obligation ledger
that `FitnessConsequenceService` and `SessionService.chooseFitnessEarnBack`
read to decide what a member owes and how they earn it back — the same file
family the branch's hard gate names explicitly
(`Tithe/Models/ConsequenceRecord.swift` is on the never-touch list for this
integration). The migration function the commit adds is scoped to goal
*config* only (never the consequence ledger or an in-flight obligation — the
commit's own tests construct an open/settled compound-shape `ConsequenceRecord`
on the same `UserDefaults` suite the migration runs against and assert it
survives byte-for-byte), but it still edits the file the hard gate names, so
this integration task treats the whole commit as money-adjacent and does not
apply any part of it, consistent with how Task 6 (Day-10 engine half) staged
its own money-path hunks as a proposal rather than judging the migration safe
enough to hand-pick.

## Apply command

> **CORRECTION 2026-09-07 (Part 1 whole-branch review, MEDIUM-1).** The `git apply`
> line below is **NOT** the path. `git apply --check` of the `.patch` on
> `ui-ux-audit-polish` @ `6e591ff` fails three ways, re-measured 2026-09-07:
>
> ```
> error: patch failed: Tithe.xcodeproj/project.pbxproj:10
> error: patch failed: Tithe/Utilities/CopyBank.swift:2569
> error: TitheTests/OnboardingRedesignCopyTests.swift: No such file or directory
> ```
>
> The third is structural, not contextual drift: the patch depends on a test file
> that does not exist on this branch at all, so no amount of `-3`/fuzz rescues it.
> **The real path is the cherry-pick**, and it is verified: `739344a` is still
> reachable (`git branch --contains 739344ac9699b844f8894dcb9094670945ef79c0` →
> `onboarding-redesign`, checked 2026-09-07).

```bash
git cherry-pick 739344ac9699b844f8894dcb9094670945ef79c0
```

The original instruction, kept for the record and superseded by the block above:

```bash
# SUPERSEDED — does not apply on ui-ux-audit-polish, see the correction above
git apply .planning/proposals/2026-09-fitness-single-unit.patch
```

(Run from the repo root on the branch this is being converted into. The `.patch`
file remains useful as a READABLE capture of the change — it is a full `git show`,
commit message plus diff — just not as an input to `git apply`.)

Before applying: re-run `FitnessConsequenceTests` and `FitnessGoalMigrationTests`
(both new in this commit) against the CURRENT `ConsequenceRecord.swift` and
`FitnessConsequenceService`/`SessionService` on the target branch first — those
files may have moved since `739344a` was cut, and the migration's "hard
boundary" claim needs re-verification against the branch that receives it, not
assumed from this commit's own message.

## Why the founder's ruling sits on the Part 2 critical path

The redesign's Fitness screens (rebuilt under `Tithe/Components/Redesign/` per
the redesign design system) render **native units from fixtures today** — the
prototype layer has no live goal-config model wired in yet. When Part 2 wires
the Fitness path's Branches section to real data, it needs an actual
single-unit-vs-compound goal-config model to read from. Two paths exist at
that point:

1. **Adopt this proposal** (single-unit only, matching what the redesign's
   Fitness screens visually imply — one native unit per goal, no compound
   secondary) — requires the founder to approve the `ConsequenceRecord.swift`
   migration.
2. **Keep the shipped compound model** and have the Part 2 wiring task
   render/derive a single displayed unit from the existing compound record
   without changing `ConsequenceRecord.swift` at all.

Either way, this is a founder decision, not an engineering default, because it
touches the consequence ledger's on-disk shape. Recording it here now means
Part 2's Branches-wiring task starts with the decision already framed instead
of re-discovering the same money-adjacent conflict mid-task.
