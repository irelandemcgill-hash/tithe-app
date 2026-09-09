# Part 2 plan 1b report: the permissions node, completed

Plan: `.planning/plans/2026-09-09-redesign-permissions-node-completion.md`. Branch
`redesign-2026-09`, worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`. Start
HEAD `fc49cf8`. Task 4 base (after fix round 1's lint-allow-list widening, ruling Q10)
`a8889ab`.

## 1. Outcome

The redesign permissions node (`Tithe/Screens/Redesign/PermissionsScreen.swift`) now runs on
real permission facts instead of literals. `PermissionsScreen` is a pure view over one
`PermissionsScreenState` and three action closures; `RedesignPermissionsFlowModel`
(`Tithe/Screens/Redesign/Integration/RedesignPermissionsFlowModel.swift`) owns the step, the
in-flight flag, the denied line, and the derived checklist rows, calling the extended bridge
(`RedesignPermissionsBridge.live`, `Tithe/Screens/Redesign/Integration/
RedesignPermissionsBridge.swift:36-49`) which returns a `PermissionOutcome` read from each
service's own fact. `RedesignPermissionsFlow` (`Integration/RedesignPermissionsFlow.swift`) is
the thin view the container renders at `.familyControls`
(`RedesignOnboardingContainerView.swift:45-53`). Health is skipped entirely off the Fitness
path, a Screen Time or Notifications or Health denial stays on the step with the settled
denied line and a re-request pill, and the Done checklist reads the live grant facts.

The full iOS suite passed at 1926 tests (1922 passed, 4 skipped, 0 failed), the floor moved
1915 to 1926, and `TITHE_SIM=tithe-p2a-sim bash scripts/ship-check.sh` exited 0.

**Final-review fix wave.** The whole-branch final review (`final-review.md`) found 0 Critical,
3 Important, 11 Minor. One fix wave (`final-fix-brief.md`) closed I-1, I-2, I-3, M-1 through
M-6, M-9 and M-11: the model now discards a stale permission outcome if `skip()`/`back()` ran
while the request was in flight (I-2), and latches Done's primary to fire exactly once (M-6);
the bridge's three `isAuthorized -> PermissionOutcome` mappings are pure static functions,
pinned directly against `PermissionsSequence.deniedLine(for:)` (I-3); the seeded denied line
now follows the seeded step instead of always showing the Screen Time fixture text (M-9); the
report's PR-2 "proven on device" claim is corrected to "verified in code" (I-1, see §2/§3);
must-fix SHAs and two report line citations are corrected (M-1, M-4); this commit list gains
the missing `c22c647` (M-2). M-7, M-8 and M-10 are carried rather than fixed, see the new row
below the commit list. The iOS floor moved 1926 to 1931 (+5 new tests). Full rulings Q11-Q18
are reproduced in §6.

**What the full suite found.** The first foreground full-suite run of this plan, at `df4ac76`
(Task 3's own base, before this task's fix round), found two tests that do not pass in
`RedesignDesignLinterTests.swift`: the frozen five-site `.system(size:)` mock-OS-chrome
allow-list found a sixth site (the notification mock's "now" timestamp,
`PermissionsScreen.swift:539` at that revision), and the frozen one-site `.shadow(` allow-list
found a second (the Health mock's cream heart tile, `:579`). Both sites were added by Task 2's
mock-content rebuild (commit `50493db`, ruling Q5) to match the prototype's own device-mock
markup pixel-for-pixel; neither is a defect in the screen. The lesson: Tasks 2 and 3 verified
their own work with `-only-testing:` scoped suites (`PermissionsScreenPinTests`,
`RedesignPermissionsFlowModelTests`, `RedesignPermissionsBridgeTests`, `OnboardingSeedTests`,
plus the fix-round additions), so `RedesignDesignLinterTests` was never exercised against
Task 2's diff until this task's mandated full run. A first Task 4 attempt (`task-4-attempt1-diagnosis.md`
in the SDD workspace, superseded by this one) stopped at that point rather than guess whether
the two new sites should be allow-listed or removed; the controller's ruling (Q10, below)
widened both allow-lists to admit them, on commit `a8889ab`, which this task's full-suite run
confirms is green.

## 2. Five-node table and the two extra captures

All five permissions-node captures are byte-identical (`cmp`) between their seeded route and
their fixture route, meaning the real flow driven by DEBUG launch arguments renders pixel-for-
pixel the same PNG as the prototype's own fixture node for that state:

| node | route (fixture node · seeded args) | cmp | compare.mjs % | tier | pass/fail |
|---|---|---|---|---|---|
| `permissions` | `permissions` · `-titheSeedOnboarding familyControls` | identical | 1.93% | text (2.5%) | pass |
| `permissionsNotifications` | `permissionsNotifications` · `-titheSeedOnboarding familyControls -titheSeedPermissions notifications` | identical | 3.23% | text (2.5%) | over gate, parked residual, ruling Q7 |
| `permissionsHealth` | `permissionsHealth` · `-titheSeedOnboarding familyControls -titheSeedPermissions health -titheSeedMethod wellbeing` | identical | 2.79% | text (2.5%) | over gate, parked residual, ruling Q7 |
| `permissionsDone` | `permissionsDone` · `-titheSeedOnboarding familyControls -titheSeedPermissions done -titheSeedPermissionsGrants 1,1,1 -titheSeedMethod wellbeing` | identical | 2.16% | text (2.5%) | pass |
| `permissionsDenied` | `permissionsDenied` · `-titheSeedOnboarding familyControls -titheSeedPermissions screenTime -titheSeedPermissionsDenied` | identical | 2.18% | text (2.5%) | pass |

Two extra captures, gate-neutral, from Task 1's reference regeneration (plan-1a nodes, whose
reference hashes drifted by rendering noise, not content, when the drop's shared capture tool
regenerated all references for this plan):

| node | compare.mjs % | tier | pass/fail |
|---|---|---|---|
| `appSelection` | 1.47% | text | pass (identical to plan 1a's recorded value) |
| `appSelectionSet` | 1.62% | text | pass (identical to plan 1a's recorded value) |

`permissionsNotifications` and `permissionsHealth` are parked over the 2.5% text gate as
ATTRIBUTED RESIDUALS under ruling Q7: the reviewer's independent 50-row banded diff found no
concentrated band and no misplaced element on either node, density spread across headline,
sub, mock text, footnote, and pill label, consistent with 3x-to-2x resample rounding rather
than a layout defect. They are reported here at their measured numbers, not re-tuned.

**Fixture parity by design, not a bug.** The seeded `permissionsDenied` route and its fixture
node both render the prototype's own step-1 denied text, because
`ScreenFixtures.permissionsDeniedLine` (the fixture route's source) is the prototype's line
verified byte-identical against `Tithe Permissions.dc.html:150`, so the two routes agree. A
REAL denial on the live route, by contrast, shows the settled line through the shipped
function `PermissionsSequence.deniedLine(for:)` (ruling PR-2), not the fixture constant.

**Correction (final review I-1, ruling Q11).** An earlier draft of this section claimed the
controller's live walk "proved this on device." That overstates what was seen: the live walk's
`-titheSeedPermissions screenTime -titheSeedPermissionsGrants 0,1,1` seed takes the seeded
bridge (`RedesignPermissionsFlow.seededBridge`), never `.live`, so `live-07-denied-alert.png`
shows the fixture line, not the settled one. What is actually true: PR-1 (denial stays on the
step, pill re-enables) is proven on device by that same capture. PR-2's settled line on the
real route is verified in code only (`RedesignPermissionsBridge.swift`, the pinned static
mappings `screenTimeOutcome`/`notificationsOutcome`/`healthOutcome` added in the final-review
fix wave, and `RedesignPermissionsBridgeTests.test_liveMappingsUseTheSettledDeniedLines`), and
cannot be checked on a simulator, which never denies Screen Time
(`FocusAuthorizationService.swift:296-302`). The seeded route shows the prototype line by
design, as this section's opening paragraph says.

## 3. The live walk

Controller live walk, build `df4ac76`, real bridge on the simulator (which GRANTS Screen Time
on this environment; `FocusAuthorizationService.swift:302-307` treats a simulator request as
a grant, so the seed argument exists to fake a denial for testing, not because the simulator
denies by default):

- Step 1, before the tap:
  `scratchpad/redesign-phase0-evidence/part2-plan1b/live-01-step1-before-tap.png`.
- Step 1, requesting state, OS Screen Time sheet up, pill dimmed:
  `live-02-step1-denied.png` (the filename is a misnomer left from an earlier pass; the frame
  shows the requesting state, not a denial).
- Step 2, headline whole on three lines with the rebuilt lock-screen mock:
  `live-03-after-screentime.png`. Closes must-fix item 5 (LW-1).
- Step 3 (Fitness path), cream last-step pill fill on Health:
  `live-04-health-step.png`.
- Done, rows derived from the live facts (Screen Time On, Notifications Off, Apple Health
  Off): `live-05-done-rows.png`. Closes must-fix item 1 (LW-2).
- Set The Terms lands on the app-selection choose state:
  `live-06-after-set-the-terms.png`.
- Seeded denial: inline rouge alert with the fixture Screen Time line, pill re-enabled for
  re-request: `live-07-denied-alert.png`. Proves ruling PR-1 on device (denial stays, pill
  re-enabled) and closes must-fix item 3. PR-2's settled line on the real route is verified in
  code, not checkable on a simulator (final review I-1, ruling Q11, see §2's correction).

`live-04-done-rows.png` is a stray duplicate of an earlier capture in the same directory and
should be ignored; `live-04-health-step.png` is the frame actually cited above.

## 4. Gap Audit disposition

Every G-item from the plan's Gap Audit, resolved with a file:line citation or carried with an
owner:

| G# | status | detail |
|---|---|---|
| G1 | none needed | entry from sign-in already correct |
| G2 | resolved | `PermissionsScreen.next(after:includesHealth:)`/`previous(before:includesHealth:)` (`PermissionsScreen.swift:101-116`) skip `.health` off the Fitness path; `RedesignPermissionsBridge.live`'s `requestHealth` is a no-op unless `includesHealth` (`RedesignPermissionsBridge.swift:46-49`) |
| G3 | none needed | handoff to app selection already correct |
| G4 | resolved | Done rows derived from live facts, `RedesignPermissionsFlowModel.rows(includesHealth:facts:)` (`RedesignPermissionsFlowModel.swift:65-73`), reading `PermissionsSequence.connectedRows` |
| G5 | resolved | `PermissionsScreenState.deniedLine`, set from the bridge's outcome in `tapPrimary()` (`RedesignPermissionsFlowModel.swift:25-38`); rendered by `deniedAlert(_:)`, which opens at `PermissionsScreen.swift:682` (corrected from `:675-676`, its doc comment, final review M-4) |
| G6 | resolved | ruling PR-1: denial stays on the step, pill re-enables for re-request (`RedesignPermissionsFlowModel.swift:33-38`) |
| G7 | resolved | same mechanism as G5; Not now still skips via `skip()` (`RedesignPermissionsFlowModel.swift:43-46`) |
| G8 | resolved | `tapPrimary()` guards on `screen.isRequesting` (`RedesignPermissionsFlowModel.swift:26`), sets it true for the awaited request, false after; the pill's `.disabled(state.isRequesting)` is at `PermissionsScreen.swift:734` (corrected from `:669`, which is the secondary Not now button, final review M-4) |
| G9 | resolved | the model awaits the bridge's request and reads the outcome after it returns (`RedesignPermissionsFlowModel.swift:25-38`); no separate re-check is needed because the request itself is the read |
| G10 | none needed | back-inside-the-node behavior unchanged by this plan |
| G11 | none needed | Later/Not now visibility unchanged by this plan |
| G12 | resolved | four new reference nodes and seeded captures (§2); designer-file edits in §5 |
| G13 | resolved | step 2 headline matched by a per-step max width, `Metrics.notificationsHeadlineMaxWidth = 260` (`PermissionsScreen.swift:842`), no embedded line break needed (ruling Q6); confirmed whole on device in `live-03-after-screentime.png` |
| G14 | **carried (Founder)** | the prototype's three denied lines (its own step-specific `denied` text) and the register-settled strings this build actually renders (`CopyBank.Permissions.*`, `PermissionsSequence.deniedLine(for:)`) disagree. This build renders the settled lines (ruling PR-2, FD-10: "old rulings stand"); the prototype's lines, and the rest of the G14 copy-source disagreement (headline/footnote text across all three sources), are not corrected here. The founder decides which strings are final |
| G15 | resolved, divergence recorded | the redesign's Done checklist omits the Health row off the Fitness path (`RedesignPermissionsFlowModel.rows`, gated by `includesHealth`), which follows the shipped register (`PermissionsSequence.connectedRows(includesFitness:...)`) rather than the prototype, which always draws three rows. The register wins per this plan's architecture; recorded as an intentional divergence, not a defect |
| G16 | **carried (Designer)** | membership-revoked gate has no redesign variant; unchanged by this plan, still tracked in `must-fix-before-c7.md` item 4 |
| G17 | **carried (Founder)** | the real on-device app-selection pick remains pending device QA; unchanged by this plan, still tracked in `must-fix-before-c7.md` item 6 |
| G18 | resolved | the DEBUG launch-argument seed (`-titheSeedPermissions <step> [-titheSeedPermissionsDenied] [-titheSeedPermissionsGrants a,b,c]`, `OnboardingSeed.permissions(arguments:)`) reproduces every outcome on a simulator that cannot itself deny Screen Time |

**The `02-onboarding.md` wording (carried, Designer/Founder).** The spec row's "declining
[Screen Time] lands on `gateScreenTime`" (`02-onboarding.md:219`) is read, per ruling PR-1, as
describing the app-level catch (Cover 1, a later plan's node), not an in-node navigation; the
line itself is not edited by this plan and stays a one-line wording carry for whichever future
task touches that spec file.

## 5. Designer-file edits, backups, and reference shasums

All edits are under `DROP = /Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/
design_handoff_tithe_app`, outside the app repo (Task 1, drop files only, no commit in this
repo). Per ruling PR-4 (founder approval carried with this plan, "Subagent-driven, go ahead"),
`Tithe Permissions.dc.html` gained `startStep`/`startDenied` props so four more states render
as reference nodes from the same component, with no visual change to the existing `permissions`
node. `screen-index.json` moved from 100 to 104 nodes; `Flow - Onboarding.dc.html` and
`Flow - All Flows.dc.html` gained the four new frames.

Backups made before editing: `Tithe Permissions.dc.html.pre-plan1b.bak`,
`Flow - Onboarding.dc.html.pre-plan1b.bak`, `Flow - All Flows.dc.html.pre-plan1b.bak`,
`_claude_code/screen-index.json.pre-plan1b.bak`, `_claude_code/06-SCREEN-INDEX.md.pre-plan1b.bak`,
and `_claude_code/reference.pre-plan1b/` (the whole prior reference directory, copied before
regeneration, per the house rule from plan 1a).

Regenerated references, all 804x1750:

- `permissions.png`: unchanged, shasum `491f8a1396e504bdb812a4f102766581d71457b2` before and
  after.
- `permissionsNotifications.png` (new): shasum `56c86d35dfd9771992efe1a8c3974334451965c3`.
- `permissionsHealth.png` (new): shasum `72f0ec29756503aaa80aa6b9ccd8e7424921e838`.
- `permissionsDone.png` (new): shasum `11eb3c3b54f48fb6d3c6f8748006dc35aa867e84`.
- `permissionsDenied.png` (new): shasum `27ebba43e324692584102079cad159c221997bf3`.

`appSelection`/`appSelectionSet` reference hashes drifted by 0 and 4 pixels (pixelmatch)
during this regeneration; the controller's recheck against the existing build shots
(compare.mjs 1.47%/1.62%, §2's extra rows) reproduced plan 1a's own recorded values exactly,
so the drift is gate-neutral render noise from the regeneration pass, not a content change.

Process notes carried for the lane rules: Task 2's implementer ran `git checkout --` on its
own edited file mid-task (uncommitted work lost, then rewritten and re-verified by capture
scores); Task 1's implementer edited a designer file before backing it up, then reverted and
verified the revert byte-identical before re-running the backup. Both are recorded, not
repeated.

**Last-step pill ambiguity (designer note).** Spec prose describes "the last step's CTA
inverts" without saying which step that is off the Fitness path. The prototype's own `last`
rule and the reference PNGs put the cream fill on Health when Health is the last step
(Fitness path) and on Done otherwise; this plan follows the references, not a re-derivation of
the prose.

## 6. Rulings

**PR-1 to PR-4 (Gap Audit, plan lines 41-44), verbatim:**

```text
PR-1 (G6, where recovery happens). Denial stays on the step with the inline denied alert and
the primary pill re-requests, following the prototype (ground truth per 07-DECISIONS §1) and
the shipped behaviour; the spec row's "lands on gateScreenTime" is read as the app-level catch
(cover 1, Task 5 of plan 1), not as an in-node navigation. Cost if wrong: one extra tap for a
member who wants Settings (the denied line names Settings).

PR-2 (G5, which denied strings). The denied lines are the settled ones through
PermissionsSequence.deniedLine(for:) (Screen Time bucketed via CopyBank.ScreenTimeFailure;
Notifications and Health via CopyBank.Permissions), not the prototype's three lines, per FD-10
("old rulings stand"). The prototype's lines are listed in G14 for the founder. Cost if wrong:
three strings to swap.

PR-3 (G4, Done row states). Granted rows keep the prototype's labels (On, Shield only, On); a
not-granted row reads CopyBank.Permissions.Done.stateOff ("Off") with no check, as the shipped
I1 rule requires; the Health row is omitted off the Fitness path (G15). Cost if wrong: one
string and one row.

PR-4 (G12, references for the other states). The designer's component gains two props
(startStep, startDenied) so four more nodes render from the same source (permissionsNotifications,
permissionsHealth, permissionsDone, permissionsDenied); reference/ is backed up before
regeneration (house rule from plan 1a). This is a designer-file edit and needs the founder's
yes with this plan, as FD-19 did. Cost if wrong: four backups to restore.
```

**Q1 to Q10 (`progress.md`), verbatim:**

```text
Ruling Q1: PermissionsScreen.Copy becomes an internal enum Copy (not private) so the model can
read stateOn/stateShieldOnly without duplicating strings, costs nothing; no string is exposed
that was not already in the file.

Ruling Q2: RedesignPermissionsFlow takes focus: and health: through its init only and declares
no @EnvironmentObject; the container passes its own environment objects, costs nothing.

Ruling Q3: the model tests may use a small reference-type recorder (final class Calls { var
list: [String] = [] }) instead of the pointer helper; the assertions stay as written, costs
nothing.

Ruling Q4: the banned-token pin exempts pre-existing FINAL prototype literals that already
carry a banned word, by an explicit allowlist in the test naming each literal and citing the
carry (the step-2 footnote "No reminders. No encouragement. No streaks." joins Gap Audit G14
as a copy contradiction between design-law and the founder-reviewed prototype; not settled
here), costs a looser pin on exactly one string; the founder is told.

Ruling Q5: the whole of PermissionsScreen.swift is in this task's scope, including
notificationsMockContent and healthMockContent: the mock content for steps 2 and 3 must match
permissionsNotifications.png and permissionsHealth.png (their first pixel gate); the
prototype's mock markup is the source (Tithe Permissions.dc.html, the step-specific device
content blocks), costs nothing; the brief's touch list was under-inclusive.

Ruling Q6: where the prototype's CSS text-wrap: balance wraps a headline differently from
SwiftUI, match the wrap by a per-step headline max width first; if width alone cannot
reproduce it, an embedded line break is permitted with the program's existing copy-integrity
pattern (the string with newlines removed must equal the FINAL copy, pinned), never a
reworded string, costs one pin per embedded break.

Ruling Q7: permissionsNotifications (3.23%) and permissionsHealth (2.79%) are parked as
ATTRIBUTED RESIDUALS: FD-11's band-attribution requirement is met by the reviewer's banded
analysis (no isolated band, no misplaced element), the implementer's grid search sits at the
calibration optimum, and the program already carries 18 such residuals; they are listed in
the report with their numbers for the founder, who may re-tier them (FD-16 precedent) or keep
them open, costs the two nodes reading "over gate" in the scoreboard until then; a real layout
defect would have shown as a band.

Ruling Q8: PermissionsScreen.Metrics returns to private (Q1 authorised only Copy); if a test
needs a Metrics value it reads the source, per the convention BackGlyphPinTests.swift:441-443
records, costs nothing.

Ruling Q9: fix round 1 bounds the double-tap test with a deadline so a regressed guard fails
in seconds with a message, and corrects the two backwards comments (simulator grants; the seed
fakes denials) and the "Task 4" attribution, costs nothing.

Ruling Q10: both linter allow-lists are extended to admit the two mock-chrome sites, and
PermissionsScreen.swift is NOT changed, the prototype is ground truth (07-DECISIONS §1) and
carries both the "now" timestamp and the tile's box-shadow:0 14px 34px rgba(0,0,0,0.34)
(Tithe Permissions.dc.html:97); the linter's own stated reason for its .system(size:)
allow-list (a device mock depicts the OS's chrome, not Tithe's voice) applies to a mock's
shadow exactly as it applies to its font, and removing the 70pt tile's 34px blur would move
permissionsHealth (2.79%, already an attributed residual) further from its reference; the
"one sanctioned shadow" rule (00-SHELL.md:152) governs Tithe's own elevation, which the mock
is not, costs two wider allow-list rows the founder may narrow, and a mutant per pin proves
each still bites.
```

**Q11 to Q18 (`progress.md`, final whole-branch review fix wave), verbatim:**

```text
Ruling Q11: I-1 accepted; the report (§2, §3), the founder-questions note and this ledger's
live-walk entry are reworded to "PR-1 proven on device; PR-2 verified in code, not checkable
on a simulator; the seeded route shows the fixture line by design", costs nothing, the
founder's record must not overstate what was seen.

Ruling Q12: I-2 accepted as the reviewer's three-line fix (capture the step before the await,
discard a stale outcome after it) plus one gated test; M-11 folds in because the post-await
block is rewritten as one screen write, costs one test.

Ruling Q13: I-3 accepted in the stronger form: the three isAuthorized -> PermissionOutcome
mappings become pure static functions on the bridge, live calls them, and a test pins each
against PermissionsSequence.deniedLine(for:) with a mutant that swaps a settled line for the
fixture line, costs a small refactor inside a plan-owned file.

Ruling Q14: M-6 accepted (a hasCompleted latch in the model so tapPrimary() returns true once,
with a test) and M-9 accepted (the seeded initial denied line follows the seeded step exactly
as seededBridge does), costs two small edits and one test.

Ruling Q15: M-1 to M-5 accepted as written (citation and comment corrections; the alias
comments are date-corrected rather than the alias retired).

Ruling Q16: M-7 parked, the four tests are behavioural model tests whose assertions read real
state transitions, the plan's named-mutant list (a)-(e) was followed exactly, and the gap is
the plan's; recorded in the report as a carried process item, costs nothing now; a later plan
may add the mutants.

Ruling Q17: M-8 ruled, the Global Constraint's em-dash clause governs strings and prose files
(member-facing copy, reports, planning docs), which comply. Swift comments follow each file's
existing house style and are not swept; new comments written in this wave still avoid em
dashes, costs nothing, consistent with plan 1's P9, which normalised report prose only.

Ruling Q18: M-10 parked, PermissionsScreen.swift at 919 lines is over the global 800-line
guideline; splitting the three mock-content views into a sibling file is deferred to a later
plan and listed in the report's carried items, costs one oversized file until then.
```

## 7. Commits

- `c22c647` feat(redesign): permissions screen as a pure view over state and closures (plan
  1b Task 2), omitted from this list in the first edition of this report (final review M-2)
- `50493db` fix(redesign): permissions mock content for steps 2 and 3 gated, denied alert
  measured, headline wrap matched (plan 1b Task 2)
- `5c45442` fix(redesign): PermissionsScreen.Metrics private again; headline fixedSize pin
  anchored to the headline (Task 2 review)
- `ca8a31b` feat(redesign): permissions flow model, outcomes from the services' facts, denied
  stays, Health by path, Done rows derived, DEBUG state seed (plan 1b)
- `df4ac76` test(redesign): double-tap guard test fails fast under a deadline;
  simulator-grant comments corrected (Task 3 review)
- `a8889ab` test(redesign): widen design-lint allow-lists for the permissions device mocks
  (ruling Q10)
- `7762fc4` chore(gate): bump iOS test floor 1915 -> 1926 (Part 2 plan 1b pins, +11)
- `96a4bd4` docs(redesign): Part 2 plan 1b report (permissions node completed); must-fix list
  updated
- `d391dbb` docs(redesign): plan 1b report cites the first Task 4 attempt by its archived name
- `f7f0998` fix(redesign): permissions model discards a stale outcome after Later or Back and
  completes once; live bridge mappings pinned; seeded denied line follows the step (final
  review fix wave, I-2/I-3/M-6/M-9/M-11)
- `b22e2d7` chore(gate): bump iOS test floor 1926 -> 1931 (plan 1b final-review pins, +5)
- this task's docs commit (below)

Task 1 (drop files only) made no commit in this repo, per its own report.

## 8. Carried process items (final-review fix wave)

- **M-7 (parked, ruling Q16).** `test_grantedWalksScreenTimeNotificationsHealthDone`,
  `test_screenTimeDenialStaysOnTheStepWithTheLineThenRetries`, `test_backFollowsTheSequence`,
  and `test_seededInitialStateRendersWithoutRequesting` have no dedicated mutant. The
  implementers followed the plan's (a)-(e) mutant list exactly, so the gap is the plan's, not a
  deviation; a later plan may add the mutants.
- **M-8 (ruled, Q17).** The Global Constraint's em-dash clause governs strings and prose files
  (member-facing copy, reports, planning docs), which comply. Swift comments follow each
  file's existing house style and are not swept; new comments written in the final-review fix
  wave still avoid em dashes as a matter of care, not because the constraint reaches them.
- **M-10 (parked, ruling Q18).** `PermissionsScreen.swift` is 919 lines, over the global
  800-line guideline; splitting the three mock-content views into a sibling file is deferred to
  a later plan.
