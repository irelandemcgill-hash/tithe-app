# Part 2 plan 2 report: the Branches section (nine nodes)

Plan: `.planning/plans/2026-09-10-redesign-branches.md`. Branch `redesign-2026-09`, worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`. Start HEAD `e56c23b`. Task 1 base
`e56c23b`, Task 7 base `c0ff681`.

## 1. Outcome

All nine Branches nodes (`amountFuture`, `amountCause`, `fitGoal`, `fitTarget`,
`charityPicker`, `linkChoose`, `linkChecking`, `linkConsent`, `linkComplete`) are wired behind
`REDESIGN_ENABLED` into the shipped onboarding state machine. Amount, fitness, and charity
render live on every real launch through `RedesignAmountFlow`, `RedesignFitnessFlow`, and
`RedesignCharityFlow`, writing through the shipped store exactly as the shipped screens do
(`state.titheAmount`, `OnboardingStore.saveSingleUnitFitnessGoal`, `state.selectedCharity` plus
`donationService.selectCharity`). The four link nodes are wired as `RedesignLinkFlow` over a
`LinkAccountsBridge` protocol, but only the DEBUG seeded conformer ships on this lane: a real
launch still shows the shipped `Screen9B_LinkAccounts`, because the live bridge (Dwolla/Plaid,
a money-path edit) is staged as a proposal on the throwaway branch
`proposal/link-accounts-live-bridge`, reviewed and its fix round closed, ready for the founder
to convert (`must-fix-before-c7.md` item 7).

Mainline was merged into the lane first (Task 1, C4), bringing the founder-ruled fitness debt
lifecycle (FD-22) and single-unit fitness model (FD-23) across so Fitness could be wired
against the real policy bands rather than the prototype's illustrative numbers.

**Suite and floor.** The full iOS suite on the lane at HEAD (`c0ff681`, before this task's own
gate commit) measured **2068 total, 2064 passed, 4 skipped, 0 failed**
(`xcrun xcresulttool get test-results summary --path
/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/task7/fullsuite-task7-1789087895.xcresult`).
`MIN_IOS_TESTS` moved `1997 -> 2068` (`scripts/ship-check.sh:74`), history line appended to
`scripts/ship-check-history.md`, commit `92902bb`. `TITHE_SIM=tithe-p2a-sim bash
scripts/ship-check.sh` exited 0 against the new floor (iOS 2068/4/0, backend 104/104, Release
build clean, amount-clamp guard clean).

**Final review fix wave (ruling S9, after this task).** The whole-branch final review
(`.superpowers/sdd/2026-09-10-redesign-branches/final-review.md`) found 0 Critical, 3 Important
(I1 to I3) and 9 Minor (M1 to M9) issues; one fix wave addressed I1 to I3 and M1 to M7, M9 (M8 is
parked as test hygiene for a later plan, per S9). See `final-fix-report.md` for the fixes, the
named mutants (t, u, v), and the re-measured floor.

## 2. Nine-node table

Bundle paths and exact numbers are taken from `task-2-report.md`, `task-3-report.md`,
`task-4-report.md`, `task-5-report.md`, `task-5-fix1-report.md`, and `progress.md`'s
corrections S5/S6. Every node's seeded-route capture (through the real container, driven by a
DEBUG launch argument) is byte-identical (`cmp`) to its fixture-route capture. "Registration
round" is the value recorded in `registration-round-report.md`/`attribution-register.md`,
corrected where ruling S5 or S6 applies.

| node | container case | seeded args (after `-titheSeedOnboarding <case> -titheSeedMethod <m>`) | cmp | compare.mjs now | registration-round | pass/fail |
|---|---|---|---|---|---|---|
| amountFuture | `.amount` | amount, future | identical | 3.93% | 3.93% | over 2.5% text gate, attributed residual (amount block ~13.5pt low, `attribution-register.md`) |
| amountCause | `.amount` | amount, cause | identical | 3.96% | 3.96% | over, same residual |
| fitGoal | `.fitnessConfig` | fitnessConfig, wellbeing, `-titheSeedFitness fitGoal` | identical | 2.02% | 2.02% | pass |
| fitTarget | `.fitnessConfig` | fitnessConfig, wellbeing, `-titheSeedFitness fitTarget -titheSeedFitnessUnit steps -titheSeedFitnessDial 500,5000,250,1500` | identical | 3.56% | 3.56% | over, attributed residual; live-route capture at the policy band labelled below |
| charityPicker | `.charityPicker` | charityPicker, cause, `-titheSeedCharityCatalogue spec` | identical | 7.82% | 7.82% (S5 corrects the plan's stated 0.00%) | over, attributed to the FD-13 CTA fill divergence; live-route capture with `Charity.curated` names labelled below |
| linkChoose | `.linkAccounts` (DEBUG seed route only) | linkAccounts, future, `-titheSeedLink choose` | identical | 2.84% | 2.84% | over, attributed (Lucide glyph substitution) |
| linkChecking | same | `-titheSeedLink checking` | identical | 1.71% | 1.71% | pass |
| linkConsent | same | `-titheSeedLink consent` | identical | 2.69% | 2.69% (S6 corrects the plan's stated 4.27%) | over, attributed (SF Symbol glyphs) |
| linkComplete | same | `-titheSeedLink complete` | identical | 1.57% | 1.57% | pass |

**The two live-route captures, beside their fixture captures, difference labelled.**

- `fitTarget-live.png`
  (`/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/part2-plan2/fitTarget-live.png`),
  seeded `fitTarget` with unit `steps` and **no** dial override
  (`-titheSeedOnboarding fitnessConfig -titheSeedMethod wellbeing -titheSeedFitness fitTarget
  -titheSeedFitnessUnit steps`), beside `fitTarget-fixture.png` in the same directory. The
  fixture shows the prototype's illustrative band, 1,500 of 500 to 5,000, fill 30%. The live
  capture shows the founder-ruled policy band, `8,000` of `8,000` to `30,000`, fill **0%**
  (`(8000 - 8000) / (30000 - 8000)`) because the live dial reads
  `FitnessGoalPolicy.range/step/defaultTarget` (ruling B3) and starts at the floor. This is the
  expected divergence the ruling describes, not a defect; the seeded route (with the override)
  is what stays byte-identical to the fixture for the gate.
- `charityPicker-live.png`
  (`/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/build/shots/charityPicker-live.png`),
  the same seed **without** `-titheSeedCharityCatalogue`, beside `charityPicker.png` (the
  fixture, spec-catalogue) in the same directory. The fixture shows the spec's five names
  (`RedesignCause`); the live capture shows the shipped catalogue in `Charity.curated` order:
  Doctors Without Borders, Khan Academy, The Nature Conservancy, Feeding America, St. Jude
  Children's. Only two of the five names overlap the spec's five; which five ship, and the
  every.org slugs for any not already in `Charity.curated`, is FD-24 (carried, Founder).

## 3. Live walks and the seeded-route proof for the rest

**Fitness (live walk, real bridge, no seed beyond the path).** Driven on-device via the
simulator, route `-titheSeedOnboarding fitnessConfig -titheSeedMethod wellbeing` (no fitness
seed, so the flow runs its real `RedesignFitnessFlowModel` against the real
`FitnessGoalPolicy`):

1. Landed on `fitGoal` with Steps pre-selected; tapped Minutes.
   `scratchpad/redesign-phase0-evidence/part2-plan2/fitness-live-01.png`.
2. Continue landed on `fitTarget` showing `30`, caption "minutes", band `30` to `180` (the
   policy band for `exerciseMinutes`, `FitnessGoalPolicy.minutesFloor/Cap`).
   `fitness-live-02.png`.
3. Tapped `+` twice, `30 -> 35 -> 40`. `fitness-live-03.png`.
4. Continue advanced past `.fitnessConfig` straight to `.paywall`. `fitness-live-04.png`.

The App Group's persisted values were read directly off the on-disk plist (`simctl defaults
read` returned a stale cached snapshot missing the fresh keys, a known `simctl`/`cfprefsd`
caching quirk, not a save bug):

```
"tithe.onboarding.fitnessPrimaryType" => "exerciseMinutes"
"tithe.onboarding.activeMinutesBenchmark" => 40
"tithe.onboarding.activeMinutesEnabled" => false
```

All three match the task's acceptance values exactly.

**Amount and charity: seeded-route proof only, no walk beyond the writes.** Both writes are
pinned by named mutants (Task 2's mutant b on the clamp call-through; Task 4's mutant 1 on the
container's two-write-then-advance order), and the seeded-route captures are byte-identical to
their fixtures (§2), so the walk requirement is satisfied by the pinned write path plus the
byte-identical render, per the plan's own scope ("single screens; no async work").

**Link: seeded bridge only.** The live route is the Task 6 proposal, not applied to this lane.
All four link-node captures (§2) are taken through the seeded `SeededLinkAccountsBridge`
conformer over the real container and flow model; the money-path live bridge
(`LinkAccountsLiveBridge`, `LinkAccountsHandoff`) exists only on
`proposal/link-accounts-live-bridge` and is exercised there by its own focused and full-suite
runs (`task-6-report.md`, `task-6-fix1-report.md`), not on this lane.

## 4. Gap Audit disposition (G1 to G20)

| G# | disposition |
|---|---|
| G1 | Done, Task 1. Mainline merge (C4) brought `FitnessGoalPolicy.range/step/defaultTarget`, `OnboardingStore.saveSingleUnitFitnessGoal`, `CopyBank.FitnessConfig`, and the two-step `Screen11_FitnessConfig` onto the lane. |
| G2 | None needed. `nextScreen(after: .appSelection)` and `RedesignPathMapping` already route correctly; nothing in this plan touches entry from app selection. |
| G3 | Done, Task 2. `RedesignAmountFlow` picks `AmountFutureScreen`/`AmountCauseScreen` by `RedesignPathMapping`, seeds from `state.titheAmount`, one clamp (ruling B1). |
| G4 | Done, Task 2. Writes go through `state.titheAmount = value; state.advance()`; the ship-check amount-clamp guard widened to `Tithe/Screens/Redesign/*.swift` and `Integration/*.swift`. |
| G5 | Done (seeded), Task 5; live bridge staged as a proposal, Task 6, pending the founder's conversion. |
| G6 | Done, Task 5. `skip()` matches the shipped `state.advance()` semantics with `linked = false`; hidden while a destination link verifies (ruling S7 makes this visible, not only functional). |
| G7 | Done, Task 5. `.exited` outcome stays on the step, pill re-enables. |
| G8 | Done, Task 5 (functional guard) and ruling S7 (visual: pill disabled, Later hidden while requesting or verifying, on all four link screens). |
| G9 | Ruled, B4 (FD-25 carried). `linkComplete` keeps the prototype's static "Agreed" row; Continue records the same consent the shipped toggle records, before advancing. |
| G10 | Carried, Founder (FD-12). The redesign renders the drop's frame text ("Link financial account"); the counsel-locked shipped CTA reads differently. Not this plan's to resolve. |
| G11 | Done, Task 5. `initialStep(sourceLinked:destinationLinked:)` implements the shipped restore-from-facts rule, pinned by three mutants. |
| G12 | Done, Task 3. `RedesignFitnessMapping` maps `RedesignFitnessUnit` to `FitnessGoalType`; the live dial reads `FitnessGoalPolicy` bounds, never the prototype's illustrative numbers. |
| G13 | Done, Task 3. Writes go through `OnboardingStore.saveSingleUnitFitnessGoal(type:target:)`. |
| G14 | Done, Task 3, ruling B3. A DEBUG `-titheSeedFitnessDial` override reproduces the fixture's illustrative band byte-identically; the live route reads the real policy band, shown labelled in §2. |
| G15 | Done, Task 4, ruling B5; FD-24 (which five causes ship, and slugs) carried, Founder. |
| G16 | Carried, Founder (FD-13). Register hygiene: the reference's CTA-fill contradiction remains open in the register though the pixels agree with the written inert rule. |
| G17 | Done, Tasks 2 to 5, ruling B6. Back on a first branch screen calls `state.goBack()`; later steps step back internally. |
| G18 | Carried, Designer/Founder (C6). Fork's own back path is outside this section, unchanged. |
| G19 | Done, Tasks 3 and 5. `-titheSeedFitness`/`-titheSeedFitnessUnit`/`-titheSeedFitnessDial` and `-titheSeedLink`/`-titheSeedLinkOutcome` implemented and pinned in `OnboardingSeedTests`. |
| G20 | Recorded, with corrections. `charityPicker` corrected 0.00% -> 7.82% (ruling S5); `linkConsent` corrected 4.27% -> 2.69% (ruling S6). Every other residual named in the plan's G20 row is unchanged and not re-tuned, per the Global Constraint. |

## 5. The merge (C4)

**Conflicts.** `git merge --no-ff ui-ux-audit-polish` produced two conflicts, both in
test-count-floor bookkeeping, not the four the brief predicted: `scripts/ship-check.sh`
(floor-line and split-rationale prose; kept the lane's `1931` and its own wording, re-measured
after) and `scripts/ship-check-history.md` (add/add; kept both lanes' entries, mainline's
2026-09-10 FD-23/FD-22 block placed above the lane's newest entry, matching the required
order). `Tithe.xcodeproj/project.pbxproj` and `Tithe/Utilities/CopyBank.swift` auto-merged with
no conflict.

**Parity checks.** Every named hard-gate file (`SessionService.swift`,
`ConsequenceService.swift`, `ConsequenceRecord.swift`, `FitnessExitDecisionView.swift`,
`ConsequenceConfirmationView.swift`, `HealthKitService.swift`, `FitnessDebt.swift`,
`OnboardingStore.swift`, `Screen11_FitnessConfig.swift`, `FitnessConsequenceService.swift`) had
**zero** lane-side changes since the merge-base `6e591ff`, so every one resolved to mainline's
version automatically, with no judgment call. No Dwolla/Plaid/StoreKit/settlement file appears
in the merge's 66-file changed-file list. The pbxproj's `... in Sources` registrations were
set-compared across lane (430), mainline (305), and merged (433) trees: 430 + 4 new mainline
test files - 1 renamed (`FitnessDebtDayTenTests.swift` -> `FitnessDebtThresholdTests.swift`) =
433, exact match, nothing missing or orphaned on either side.

**104-node recheck.** Recaptured all 104 nodes from the merged Debug binary. 99/104 byte-
identical (`cmp`) to the pre-merge set; the 5 that differed (`splash`, `signIn`,
`appSelection`, `obOutstanding`, `clarNormal`) were each investigated at `pixelmatch`
threshold 0 rather than accepted at face value: `signIn`/`appSelection`/`clarNormal` showed 0
changed pixels (sub-visual rasterizer noise); `obOutstanding` showed 83 of 3,162,132 pixels
(0.0026%); `splash` reproduced the exact first-capture-after-`simctl install` non-determinism
Part 1 Task 8's report already documented for the same node (confirmed by two further
recaptures agreeing with each other but not with either sweep's first capture).
`compare.mjs --all` before and after the merge: **identical pass/fail table**, 19 nodes not
passing on both sides, the same 19 nodes, the same percentages to two decimals except
`splash` (0.29% -> 0.28%, still passing, no verdict change). No node's pass/fail status
changed. Full suite on the merged tree: **1997 total (1993 passed, 4 skipped, 0 failed)**, 0
compile fixes needed. Ship check PASS at that floor.

## 6. Rulings

**B1 to B6 (the plan's Gap Audit, `2026-09-10-redesign-branches.md`), verbatim:**

```text
B1 (G3, one amount screen, two headlines). The container's .amount case renders
RedesignAmountFlow, which picks AmountFutureScreen or AmountCauseScreen by RedesignPathMapping
from state.selectedMethod, seeds the value from state.titheAmount, and on Continue writes
state.titheAmount then state.advance(). RedesignAmountPolicy.clamped becomes a call-through to
TitheAmountPolicy.clamp, and the redesign screens' bounds are read from
TitheAmountPolicy.floor/cap, so one clamp exists. Cost if wrong: one call-through to revert.

B2 (G5, the link flow and the money path). The four link nodes are wired as RedesignLinkFlow
over a LinkAccountsBridge protocol (link-token request, Plaid presentation, success handling,
skip, consent record). This plan ships the DEBUG seeded bridge and the flow model with tests,
so every link node renders and captures through the real container on a seeded launch. The
LIVE bridge, which must move Screen9B_LinkAccounts's private success handler into a shared
conformer and flip the container from the shipped screen to the redesign flow, is money-path
(Dwolla funding source, Plaid token exchange) and is staged as a proposal with a patch cut on
a throwaway branch (Task 6); the founder converts it, as with FD-22 and FD-23. Until
conversion the flagged build shows the shipped link screens. Cost if wrong: the container flip
is one line either way.

B3 (G12, G14, the fitness dial). The live dial reads `FitnessGoalPolicy.range/step/defaultTarget`
for the mapped unit (founder-ruled bands), never the prototype's illustrative numbers; the fill
fraction on the live route is `(value − floor) / (cap − floor)` so the dial reads empty at the
floor. The fixture router keeps the prototype's 500 / 5,000 / 250 / 1,500 with the prototype's
`value / max` fill so the reference gate keeps measuring layout. A DEBUG launch argument
`-titheSeedFitnessDial <min>,<max>,<step>,<value>` overrides the live dial so the seeded route
can be captured byte-identical to the fixture route; the report shows a live-route capture at
policy values beside it and labels the difference. Cost if wrong: one override to delete.

B4 (G9, linkComplete). The redesign linkComplete step keeps the prototype's static "Agreed"
row as its VISUAL, and Continue records the same consent the shipped toggle records
(bankService.recordConsent(type: "commitment", text:) with the shipped commitmentText) before
advancing, through the bridge. The consent is therefore recorded on Continue rather than on a
toggle; the member's affirmative act is the Continue tap under a row that reads "Agreed". This
is counsel-adjacent and is listed for the founder (FD-25 candidate) with the recommendation to
keep it; if the founder wants the toggle, the screen gains one row control and the model gains
a hasCommitted gate. Cost if wrong: one toggle.

B5 (G15, the charity catalogue). The picker renders whatever catalogue the flow is given: the
live route renders Charity.curated (the shipped, money-moving list; names are data, not new
copy) in the prototype's layout; the fixture route renders the spec's five names through
RedesignCause so the reference gate holds; a DEBUG argument -titheSeedCharityCatalogue spec
renders the spec names on the seeded route for byte-identity. On Continue the flow performs
the shipped screen's two writes (state.selectedCharity, donationService.selectCharity) then
advances. Which five causes ship, and the every.org slugs for any new ones, is the founder's
(FD-24, carried). Cost if wrong: a catalogue swap.

B6 (G17, G6). Back on a first branch screen calls state.goBack(); later steps step back
internally. "I'll do this later" calls the bridge's skip(), which advances with linked = false
exactly as the shipped skipButton does; the flow hides the later action while a destination
link is verifying (shipped :470-474).
```

**S1 to S8 (the ledger, `progress.md`), verbatim:**

```text
Ruling S1: RedesignAmountFlow takes path, initialValue, onContinue, onBack through init only
(no @EnvironmentObject), per plan 1b's Q2; costs nothing.

Ruling S2: Task 1's visual recheck follows Part 1 Task 8's C4 precedent
(part1-task-reports/task-8-report.md): capture all 104 nodes from the pre-merge Debug binary
into $DROP/build/shots-pre-plan2/, merge, recapture, and compare pre versus post by cmp
(expect 0 px on every node) in addition to compare.mjs against the references; costs one
extra capture pass; a merge-caused pixel change is a finding.

Ruling S3: as plan 1b's Q17, the em-dash clause governs strings and prose files; Swift
comments follow each file's house style and are not swept; the task report is a prose file
and the controller normalised it mechanically (as plan 1's P9 did) rather than spending a fix
round; costs nothing; recorded so the next implementer briefs say "prose files" explicitly.

Ruling S4: both pins encode the pre-wiring rule that the redesign screens never touch amount
policy; ruling B1 (one clamp) supersedes it for exactly one file. Task 2 fix round 1:
NodePairIdentityPinTests asserts the two call sites read RedesignAmountPolicy.titheBounds (the
shared literal is replaced, not dropped); BranchesPinTests keeps the nine screen files free of
TitheAmountPolicy and admits BranchContentBlocks.swift as the single bridge, with a comment
citing B1; costs one narrower pin; a second bridge would still fail.

Ruling S5: the plan's G20 charityPicker figure is corrected to 7.82% (attributed to the FD-13
CTA fill divergence, carried); no re-tune; costs nothing.

Ruling S6: G20's linkConsent figure is corrected to 2.69% (the STATUS "not blocking" list
already carried 2.69%); no re-tune; costs nothing.

Ruling S7: the three link screens (LinkCheckingScreen, LinkConsentScreen, LinkCompleteScreen)
gain isPrimaryEnabled: Bool = true threaded to their pill, and the two screens with a Later
action (LinkChooseScreen, LinkCheckingScreen, plus LinkConsentScreen's quiet later) gain
showsLater: Bool = true; defaults keep the fixture route pixel-identical; RedesignLinkFlow
passes !isRequesting and !(isRequesting || bridge.isVerifyingDestination); the four captures
are re-verified cmp-identical; costs one fix round; the brief's Files list is amended in
spirit by this ruling.

Ruling S8: Task 6 fix round 1 applies the reviewer's I1 and I2 fixes on the proposal branch
(abandonPresentation with a generation counter called from the sheet's onDisappear; an
in-flight guard and a pending-continuation guard), M1 (mock source reset), M3 (drop the four
comment-only hunks from the shipped file), M4 (pin comment), M5 (two doc sentences), and M2
(one sentence in report and doc); the patch is re-cut and re-checked; costs one round; the
lane's Tithe/ tree stays unchanged.
```

The plan's own rulings B1 to B6 (`2026-09-10-redesign-branches.md:46-53`) are quoted verbatim
above: they contain no em dashes, so nothing needed normalising to reproduce them here (final
review M6 corrected an earlier, inaccurate quoting of B3 in this section). The ledger's own
rulings S1 to S8 (`progress.md`) do use em dashes throughout (each ruling ends "... ; costs <N>"
in the source, joined there with an em dash); per ruling S3 itself (the em-dash clause governs
prose files; the controller normalises a report's own prose mechanically rather than spending a
fix round), every em dash in S1 to S8 above is rendered here as a semicolon. No word of either
ruling set is otherwise added, removed, or reworded.

## 7. Commits

This plan's own commits, `e56c23b..HEAD` on `redesign-2026-09` (lane worktree):

- `e56c23b` `docs(plans): Part 2 plan 2, the Branches section (nine nodes) with the Gap Audit preface`
- `db476ac` `merge(mainline): FD-22 debt lifecycle and FD-23 single-unit fitness model into the redesign lane (C4)` (Task 1)
- `fcd8102` `chore(gate): bump iOS test floor 1931 -> 1997 (mainline merge C4)` (Task 1)
- `6992324` `feat(redesign): amount node wired for Future and Philanthropy; one clamp (plan 2 Task 2)`
- `01ddfa8` `feat(redesign): fitness goal and target wired on the founder-ruled bands (plan 2 Task 3)`
- `71f7d87` `test(redesign): amount pins follow ruling B1, one clamp bridge in BranchContentBlocks (plan 2 Task 2 fix round)`
- `d4b7ee7` `docs(plans): plan 2 fitness dial starts at the saved benchmark when one exists (Task 3 review minor)`
- `c57d40a` `feat(redesign): charity picker wired with the shipped catalogue and the two shipped writes (plan 2 Task 4)`
- `93e0824` `feat(redesign): link flow model and seeded bridge; four link nodes capture through the container (plan 2 Task 5)`
- `c726435` `fix(redesign): link screens show the requesting state, pill disabled and Later hidden (plan 2 Task 5 fix round, S7)`
- `a24acdb` `docs(proposals): live link bridge for the redesign link flow, staged for founder conversion` (Task 6, docs only on the lane)
- `c0ff681` `docs(proposals): live link bridge patch re-cut after review fixes (Task 6 fix round 1)` (docs only on the lane)
- `92902bb` `chore(gate): bump iOS test floor 1997 -> 2068 (plan 2 pins, +71)` (Task 7)
- `d578232` `docs(redesign): Part 2 plan 2 report (Branches); register FD-24, FD-25; must-fix; status` (Task 7's own docs commit)
- `26ccb15` `fix(redesign): link complete guarded, charity resolve pinned, fitness currency pin and injected benchmark read (plan 2 final review)` (final review fix wave, S9)
- `0d1a9e8` `chore(gate): bump iOS test floor 2068 -> 2073 (plan 2 final-review pins)` (final review fix wave, S9)
- this section's own docs commit (below) (final review fix wave, S9; see `final-fix-report.md`)

**Task 6's own code**, cut on the throwaway branch `proposal/link-accounts-live-bridge`
(worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/proposal-link`), never merged into this
lane:

- `adbcb8d` `feat(redesign): live link bridge over the shipped Dwolla/Plaid sequence (plan 2 Task 6, staged proposal)`
- `13c12cd` `fix(proposal): live link bridge abandons a pending presentation and guards in-flight requests (Task 6 review I1, I2, M1, M3, M4)`

## 8. Carried items, with owners

- **FD-12** (Founder). `linkConsent`'s CTA string: the redesign renders the drop's frame text
  ("Link financial account"); the counsel-locked shipped `CopyBank.WitnessConsent.cta` reads
  "Link savings or brokerage account." Unresolved before this plan, unchanged by it.
- **FD-13** (Founder). `charityPicker` register hygiene: the reference shows a full-color CTA
  on an unselected screen, contradicting the written "CTA stays inert" rule; the build follows
  the written rule. Open in the register though the pixels agree.
- **FD-24** (Founder, new). Which five causes ship in the charity picker, and the every.org
  slugs for any not already in `Charity.curated`. See §2's `charityPicker-live.png` capture.
- **FD-25** (Founder, new). The `linkComplete` commitment act: Continue-under-a-static-row
  (ruling B4, provisional) versus a member-set toggle. Recommendation: keep B4.
- **C6** (Designer/Founder). `ForkScreen`'s own back path (plan 1 R1) is outside this
  section's scope, unchanged.
- **The Task 6 conversion** (Founder). The live link bridge is reviewed and its fix round
  closed on `proposal/link-accounts-live-bridge`; the founder converts it (as with FD-22,
  FD-23), after which the container flip to `RedesignLinkFlow` over `LinkAccountsLiveBridge`
  is already inside the patch, a one-commit apply.
- **The Dwolla-retired note** (Founder, gate 5). `BankConnectionService
  .createDwollaFundingSource` returns false today (Dwolla retired), mirrored faithfully in the
  live bridge; live linking cannot succeed on either the shipped screen or the bridge until
  the backend cutover.
- **Visual residuals, G20** (recorded, not this plan's to re-tune). `amountFuture` 3.93%,
  `amountCause` 3.96%, `fitTarget` 3.56%, `linkChoose` 2.84%, `charityPicker` 7.82% (S5),
  `linkConsent` 2.69% (S6), all over their gate and attributed, per FD-16 precedent.
- **The designer item** (Designer). No redesign surface exists for a link error line;
  `LinkOutcome.failed` carries no message and the four link screens have no error-line slot. A
  live `.failed` outcome is presently silent to the member beyond the pill re-enabling. Logged
  via `TitheLog.plaid`; flagged in the proposal doc, not this plan's scope.
- **Process note, bundles missing from the Task 6 fix round.** The fix round's re-review found
  its own cited result bundles were not written to disk where cited, so the counts could not
  be reopened independently; the controller's own focused re-run (21/0 on
  `LinkAccountsLiveBridgeTests`, `RedesignLinkFlowModelTests`,
  `RedesignOnboardingContainerPinTests` at `13c12cd`) stands in its place, and the fix round's
  own reported full-suite figure (2084/0) is taken on the report's word, to be re-run on the
  founder's own conversion in any case.
- **Process note, the report em-dash normalisation rule (S3).** The em-dash clause governs
  strings and prose files (member-facing copy, reports, planning docs); Swift comments follow
  each file's own house style and are not swept. Every implementer brief from here forward
  should say "prose files" explicitly rather than leaving it implicit.
- **M8, five copies of the same `sourceFile` source-scan walker** (test hygiene, later plan).
  `RedesignAmountFlowTests`, `RedesignCharityFlowTests`, `RedesignFitnessFlowModelTests`,
  `RedesignLinkFlowModelTests`, and `RedesignLinkFlowPinTests` each carry their own copy of the
  "no shared test-utilities target" `sourceFile`/`codeOnly` walker. Final review ruling S9 parks
  consolidating these into a single `SourceScan.swift` in `TitheTests/` for a later plan rather
  than folding it into this fix wave; costs five duplicated helpers until then.

## 9. What the full suite found

The first full-suite run after Task 2 (at `01ddfa8`, Task 3's own base) showed **2 failures out
of 2027 tests**, both pre-existing pins that Task 2's own change had silently broken and a
scoped `-only-testing:` run had not caught:

- `NodePairIdentityPinTests.testBothAmountScreensAreCallSitesOfTheOneSharedPicker` expected the
  literal `"min: 10, max: 200, step: 5"` twice in `AmountFutureScreen.swift`; Task 2's own
  `test_amountScreensReadBoundsFromThePolicyNotLiterals` had already asserted that exact
  literal was now absent (bounds read from `RedesignAmountPolicy.titheBounds` instead).
- `BranchesPinTests.testNoScreenFileTouchesShippedMoneyPathOrAmountPolicyFiles` asserted none
  of the nine Branches screen files, including `BranchContentBlocks.swift`, referenced
  `TitheAmountPolicy`; Task 2's own `test_clampedCallsThroughToTitheAmountPolicyForTheTitheBounds`
  documents that `RedesignAmountPolicy.clamped` now calls through to `TitheAmountPolicy.clamp`
  for the tithe bounds, per ruling B1.

Both pins encoded the pre-wiring rule that the redesign screens never touch the shipped amount
policy, a rule ruling B1 deliberately supersedes for exactly one file
(`BranchContentBlocks.swift`) as the single sanctioned bridge. Task 2's fix round 1 (ruling S4)
narrowed both pins rather than dropping them: `NodePairIdentityPinTests` now asserts the two
call sites read `RedesignAmountPolicy.titheBounds` (the shared literal is replaced, not
dropped); `BranchesPinTests` keeps the eight screen files free of `TitheAmountPolicy` and
admits `BranchContentBlocks.swift` as the one bridge, asserting `TitheAmountPolicy.clamp`
appears in it exactly once, with a comment citing rulings B1 and S4. A named mutant (inserting
a second `TitheAmountPolicy.clamp` call site in `FitTargetScreen.body`) confirmed the narrowed
pin still bites: `BranchesPinTests` failed as expected, reverted, `shasum` re-verified. The
full suite at `01ddfa8` after the fix round: 2027 total including the fix, and none of the
plan's own subsequent full-suite runs (Task 5: 2059, Task 5 fix round: 2068, this task: 2068)
had a test fail that a scoped run had missed. This is the same class of gap plan 1b's own
report recorded for `RedesignDesignLinterTests` (a scoped run hides a regression a full run
catches); recorded here as the finding this plan's mandated full-suite runs exist to catch,
not as a defect in Task 3.

- Process note (ruling S10): three em dashes in the final fix wave's own commit messages (26ccb15, 149a110) stand unrewritten; future briefs name commit messages as prose files.
