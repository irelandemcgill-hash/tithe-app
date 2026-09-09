# Final whole-branch review: Part 2 plan 1b (permissions node completion)

Range `fc49cf8..d391dbb` (9 commits), branch `redesign-2026-09`, worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`. Read-only review: `git show`,
`git diff`, `git grep`, file reads, the two full-suite result bundles via `xcrun xcresulttool`,
and the drop files under `$DROP`. No build, no test run, no tree mutation (`git status --short`
empty at `d391dbb` before and after). The 180 KB diff was read in four passes: (1) bridge,
model, flow, container; (2) Debug seed, fixtures, router, and their tests; (3)
`PermissionsScreen.swift` whole-file at HEAD (919 lines) plus the pin and linter tests; (4)
scripts, planning docs, pbxproj, and the Task 1 drop diff.

Verification labels follow CLAUDE.md: verified-in-code (file:line), asserted-by-others
(quarantined with its source), not-yet-checked (said so).

## Strengths

- **The architecture the plan asked for is the architecture that landed.** `PermissionsScreen`
  is a pure function of `PermissionsScreenState` plus four closures with no `@State`
  (`PermissionsScreen.swift:88-92`); the sequence rule lives in exactly one place
  (`next`/`previous`, `:101-116`) and both the model and the router use it. The model owns
  step, in-flight flag, denied line and rows (`RedesignPermissionsFlowModel.swift:10-13`), and
  the bridge folds the post-request fact read into the outcome (`RedesignPermissionsBridge.swift:38-49`)
  so the model never touches a service. That is the app-selection pattern from plan 1a
  applied cleanly.
- **Outcomes are the services' own facts, not the request's return value.** Verified that all
  three services write `isAuthorized` before their `async` request returns
  (`NotificationService.swift:104-117` via `MainActor.run`; `FocusAuthorizationService.swift:280-307`;
  `HealthKitService.swift:203-212` through `applyReadVerification`), so the bridge's read at
  `:40/:44/:48` is fresh, identical in shape to `PermissionsSequenceView.primaryTapped`
  (`:797-820`).
- **PR-3 is implemented through the shipped register, not re-derived.** `rows(includesHealth:facts:)`
  (`RedesignPermissionsFlowModel.swift:65-74`) maps `PermissionsSequence.connectedRows` and takes
  `row.state` for a not-granted row, which `ConnectedRow.init` sets to
  `CopyBank.Permissions.Done.stateOff` (`PermissionsSequenceView.swift:167-179`); the Health row
  disappears off the Fitness path because `includesFitness: includesHealth` is passed through.
  No string is duplicated (ruling Q1 honoured: only `Copy` widened, `Metrics` back to `private`
  at `PermissionsScreen.swift:803`).
- **The Release boundary is handled better than the plan sketched it.** The plan's own
  `seed.map { Self.seededBridge($0) }` would not compile in Release once `seededBridge` is fenced;
  Task 3's `seed()`/`bridge(seed:)`/`facts(seed:)`/`initialDeniedLine(seed:)` split
  (`RedesignPermissionsFlow.swift:50-89`) keeps every `ScreenFixtures`/`OnboardingSeed` token
  inside `#if DEBUG` (`:51`, `:73`, `:85`) and lets Release fall through to `.live` with no
  DEBUG symbol named. `git grep` at HEAD confirms the only non-Debug-directory `ScreenFixtures.`
  code references are those two fenced lines.
- **Real ground-truth findings, corrected at the cause and documented.** The denied device-mock
  flex-shrink (330 to 272pt, `PermissionsScreen.swift:145-169`, `:860-865`), the removed
  unconditional device fill (`:397-408`), the `.health`-scoped pill inversion instead of the
  wrong `.done` one (`:699-717`), and the removal of the redundant `deniedAlertRise` hack rather
  than leaving it at zero. Each carries the measurement that justified it.
- **Test discipline is real.** Both full-suite bundles exist and say what the reports say:
  `task4-fullsuite-1788984758.xcresult` 1926 total, 1920 passed, 2 failed (the two linter pins),
  and `task4-fullsuite-redispatch-1788985882.xcresult` 1926 total, 1922 passed, 4 skipped, 0
  failed. Floor `MIN_IOS_TESTS=1926` (`scripts/ship-check.sh:74`) equals the measured total;
  the +11 arithmetic in `ship-check-history.md` checks out (+3 +1 +8 -1). Every plan-listed
  mutant is recorded as run, seen to fail, and shasum-restored (Task 2 a-d plus the fix-round
  mutant; Task 3 a-e; Task 4 fix-1 a-b with the lint bundles present in the scratchpad). The
  double-tap test now fails in about 2 s under `fulfillment(of:timeout: 2.0)`
  (`RedesignPermissionsFlowModelTests.swift:100-117`) instead of hanging.
- **Reference discipline.** All five reference shasums in the report match the drop
  (`491f8a13...`, `56c86d35...`, `72f0ec29...`, `11eb3c3b...`, `27ebba43...`), all 804x1750; the
  before/after shasum diff shows exactly the four new files plus the two known-noise
  app-selection hashes. The prototype's class-field `state` initializer does bind `this.props`
  in time: `reference/permissionsDenied.png` renders the alert, `permissionsDone.png` the rows
  (looked at, not assumed).
- **Honest process disclosure.** The `git checkout --` incident, the backup-ordering slip, and
  the first Task 4 attempt stopping rather than guessing are all recorded rather than smoothed
  over.

## Issues

### Critical

None. No hard-gate file appears in `git diff --stat fc49cf8..d391dbb`; the `#if REDESIGN_ENABLED`
site list is byte-identical between base and HEAD (two sites, `TitheApp.swift:455` and `:630`,
each with its `#else`); the node is reachable only through the flagged container; nothing in the
diff changes Release behaviour.

### Important

**I-1. The report and the ledger claim PR-2 was proven on device; the cited evidence shows the
fixture line, not the settled line.**
`.planning/redesign/part2-plan1b-report.md` §2 ("seeding a real denial through
`RedesignPermissionsBridge.live` (`-titheSeedPermissions screenTime -titheSeedPermissionsGrants
0,1,1`) rendered the settled Screen Time line") and §3 ("Seeded denial: inline rouge alert with
the settled Screen Time line ... Proves ruling PR-1 and PR-2 on device"), and the ledger's
"Controller live walk (continued)" entry, are wrong on the mechanism and on the string.
- Mechanism: with `-titheSeedPermissions screenTime` present, `seed()` is non-nil
  (`RedesignPermissionsFlow.swift:50-53`), so `bridge(seed:...)` returns `seededBridge`
  (`:57-60`), never `.live`. `seededBridge` returns `ScreenFixtures.permissionsDeniedLine` for a
  Screen Time denial (`:85`).
- String: `scratchpad/redesign-phase0-evidence/part2-plan1b/live-07-denied-alert.png` (viewed)
  reads "Nothing is shielded without it. Open Settings, then Screen Time, and turn on access
  for Tithe." That is the prototype line (`Tithe Permissions.dc.html:150`,
  `ScreenFixtures.swift:353`). The settled `.cancelled` line is `ScreenTimeGate.errorLine`,
  "Access did not complete. You can also turn it on in Settings." (`CopyBank.swift:148`, via
  `ScreenTimeFailure.line(for:)` `:232-235`).
So PR-1 (denial stays, pill re-enabled) is proven on device; PR-2 (settled line through
`PermissionsSequence.deniedLine(for:)` on the real route) is verified-in-code only
(`RedesignPermissionsBridge.swift:40,44,48`), and cannot be proven on a simulator, which never
denies Screen Time (`FocusAuthorizationService.swift:296-302`). The founder-questions update
("stays on the step with the settled denied line") is a code claim and is true; the "proven on
device" claims are not. This matters because the report is the founder's record of what was
verified, and CLAUDE.md's labelling rule forbids exactly this kind of confidence laundering.
Fix: reword §2 and §3 to "PR-1 proven on device; PR-2's real-route line verified-in-code
(`RedesignPermissionsBridge.swift:40`), not-yet-checked on device (a simulator cannot deny
Screen Time); the seeded route intentionally shows the fixture line", correct the ledger line the
same way, and see I-3 for the test that should back the code claim.

**I-2. Race: the model applies the outcome to whatever step is current after the await, not
the step it requested.**
`RedesignPermissionsFlowModel.swift:29-36`: `let outcome = await bridge.request(screen.step)`,
then `move(to: PermissionsScreen.next(after: screen.step, ...))` or `screen.deniedLine = line`
against the post-await `screen.step`. `skip()` and `back()` are `@MainActor` methods with no
`isRequesting` guard (`:43-54`), and the chrome Later and Back buttons are not disabled while
requesting (`PermissionsScreen.swift:293`, `:315`; only the pill at `:731` and the bottom Not now
at `:669` are). The plan's own state matrix (§3.1, "Later (chrome): unchanged", "Back (chrome):
unchanged") specified the chrome that way, so the view is plan-conformant and the gap is the
model's. Consequence if hit: on step 2 with a request in flight, Later moves to Health, the
Notifications grant then returns and `move(to: next(after: .health))` lands on Done, skipping
Health without a request; a denial returning after Back pins the Notifications line onto the
Screen Time step. Practical exposure is low (the three OS sheets are modal on device; on the
simulator the requests resolve before a second tap can land), which is why this is Important
and not Critical. Fix (three lines, in the model): capture `let step = screen.step` before the
await, and after it `guard screen.step == step else { return false }` before applying the
outcome (the isRequesting reset stays unconditional). Add one test: start a gated request, call
`skip()` while it is in flight, release the gate, assert the step is where `skip()` put it and
the stale outcome did not move it again.

**I-3. `RedesignPermissionsBridge.live`'s three denied branches, which are the whole of PR-2,
have no test.**
`RedesignPermissionsBridgeTests.swift` covers dispatch on closures (`:12-20`) and the Health
include/exclude no-op on `.live` (`:22-60`), but never asserts a `.denied(line:)` from `.live`
or that the line equals `PermissionsSequence.deniedLine(for:)`. Combined with I-1 there is no
evidence anywhere, test or device, that a real denial renders the settled line. The plan's
mutant (c) covers `.done`, not this. Fix, at least for the two seams that exist: `.live` takes
the concrete `FocusAuthorizationService`, but `NotificationService` is a plain class whose
`isAuthorized` is `@Published var` (`NotificationService.swift:64`), and `HealthKitService`
likewise (`:137`); a test can construct `.live(..., includesHealth: true)` and, without calling
`request`, assert that the closure body's mapping is the shipped function by checking
`PermissionsSequence.deniedLine(for: .notifications) == CopyBank.Permissions.Notifications.denied`
and the same for `.health` and `.screenTime(.cancelled)`. Better: extract the three
`isAuthorized -> PermissionOutcome` mappings into a pure `static func outcome(screenTime:lastFailure:)`
etc. on the bridge and pin those directly, with a mutant that swaps a settled line for the
fixture line.

### Minor

**M-1. `must-fix-before-c7.md` cites the wrong closing commits.** Items 1 and 2 cite
`50493db`, `df4ac76`; item 3 cites `df4ac76`. `df4ac76` is the test-deadline and comment fix
(4 files, no behaviour change). The Done rows derivation and the denial-stays behaviour landed in
`ca8a31b` (model and bridge); the pure-view input and the `next/previous` rule in `c22c647`;
the headline width in `50493db`. The dispatch context told the implementer which SHAs to write,
so this is a controller slip, but the file now records SHAs that do not contain the code they
claim. Fix: item 1 `c22c647`, `ca8a31b`; item 2 `c22c647`, `ca8a31b`; item 3 `ca8a31b`; item 5
`c22c647`, `50493db`.

**M-2. Report §7 omits `c22c647`.** The commit list starts at `50493db`; the first Task 2
commit (`feat(redesign): permissions screen as a pure view ...`, 7 files) is missing. `git log
fc49cf8..d391dbb` has nine commits; the report lists eight including "this task's docs commit".
Fix: add it.

**M-3. `scripts/ship-check-history.md` (new block) cites a file that does not exist.**
"see `.superpowers/sdd/2026-09-09-redesign-permissions-node-completion/task-4-report.md`". The
directory holds `task-4-attempt1-diagnosis.md` and `task-4-fix1-report.md`; the Task 4 review
caught this slip in the report (`d391dbb`) but not here. Fix: point at
`task-4-attempt1-diagnosis.md`.

**M-4. Two report citations point at the wrong line.** §4 G8 cites the pill's
`.disabled(state.isRequesting)` at `PermissionsScreen.swift:669`; that is the secondary Not now
button, the pill is at `:731`. G5 cites `deniedAlert(_:)` at `:675-676`, which is its doc
comment; the function opens at `:679`. Cosmetic, but the report is the citation of record.

**M-5. Stale alias comments.** `PermissionsScreen.swift:7-9` and `:96-99` say Task 3 retires
`typealias Step = PermissionsStep`. Task 3 moved the bridge onto `PermissionsStep` but left the
alias, and `OnboardingFinalScreensPinTests.swift:160-169` still spells `PermissionsScreen.Step`.
Either retire it (move that test onto `PermissionsStep`) or date-correct the two comments.

**M-6. `onComplete` has no latch.** `tapPrimary()` returns `true` on every Done tap
(`RedesignPermissionsFlowModel.swift:27`), and the flow calls `onComplete()` per `true`
(`RedesignPermissionsFlow.swift:30`). Two taps that both fire before the container re-renders
would call `state.advance()` twice and skip app selection. In practice the enqueued Task runs
before the next touch is delivered, and the shipped `PermissionsSequenceView.primaryTapped`
(`:784-788`) and the sibling redesign flows share the shape, so this is consistent with the
codebase rather than a regression. A `private var hasCompleted` set on the first `true` and
checked first is cheap, testable, and closes the brief's "fires exactly once" requirement
positively rather than by timing.

**M-7. Named-mutant coverage stops at the plan's list.** `test_grantedWalksScreenTimeNotificationsHealthDone`,
`test_screenTimeDenialStaysOnTheStepWithTheLineThenRetries`, `test_backFollowsTheSequence`,
and `test_seededInitialStateRendersWithoutRequesting` have no dedicated mutant (mutant (a)
incidentally killed the first); the `DebugScreenRouterPinTests` 100 to 104 edit records no
mutant run. The implementers followed the plan's (a)-(e) list exactly, so this is a plan-level
gap, not a deviation; noting it against the "every new pin has a named mutant" standard.

**M-8. New code comments carry em dashes.** 81 added lines under `Tithe/` and `TitheTests/`
contain an em dash (58 in `PermissionsScreen.swift`, the rest spread over the flow, model,
bridge, seed, router, container, and four test files). The plan's Global Constraints say "no
... em dashes ... in anything new"; the `.md` files comply, the Swift comments do not, and the
Task 2 and Task 3 reviews passed them. The file's pre-existing comment style is em-dash heavy,
so this reads as house convention colliding with a plan sentence written for member-facing text.
Either the controller rules the constraint applies to prose files and strings (and says so in
the ledger), or a mechanical sweep of the added lines is done. No behavioural effect.

**M-9. `-titheSeedPermissionsDenied` on a non-Screen-Time step seeds the Screen Time prototype
line onto that step** (`RedesignPermissionsFlow.swift:73` uses the one fixture constant
regardless of `seed.step`). DEBUG-only, and no capture uses it that way, but a future
`-titheSeedPermissions notifications -titheSeedPermissionsDenied` capture would render a wrong
line silently. A one-line switch on `seed.step` (fixture line for `.screenTime`, the settled
lines for the other two, exactly as `seededBridge` already does at `:86-87`) fixes it.

**M-10. `PermissionsScreen.swift` is now 919 lines** (was 529), over the 800-line ceiling in
the user's global coding-style rules; roughly half is provenance commentary. Not a plan
constraint and other screen files in the tree are similar, so this is a recommendation for a
later plan (move the three mock-content views into a sibling file), not a blocker.

**M-11. `tapPrimary` emits two `objectWillChange` per outcome** (`isRequesting = false` at
`:31`, then `step`/`deniedLine` at `:33-36`), so one frame can render the pill enabled on the
old step. Harmless at 420 ms; a single `var next = screen; ...; screen = next` write would make
it atomic. Nit.

## Constraint-by-constraint

1. Hard gate: none of the listed files, nor any Dwolla/Plaid/StoreKit/settlement file, nor
   `FocusAuthorizationService.swift`, `NotificationService.swift`, `HealthKitService.swift`,
   `PermissionsSequenceView.swift`, `CopyBank.swift`, `TitheDesignSystem.swift` appears in
   `git diff --stat fc49cf8..d391dbb`. Verified.
2. Flag and boundary: `REDESIGN_ENABLED` sites identical at base and HEAD; bare `#else` on both
   (`RedesignFlagPinTests` also pins this). `OnboardingSeed.swift` and `ScreenFixtures.swift`
   remain `#if DEBUG` whole-file; the only new consumers are `RedesignPermissionsFlow.swift:51,73,85`,
   each inside a `#if DEBUG` region; `facts(seed:)` (`:63-67`) references no DEBUG symbol and
   its seed branch is dead in Release. Verified.
3. Copy: the added-string scan of the `Tithe/` diff finds no banned token, em dash, exclamation
   point or emoji in any string literal. The only string literal that is new to
   `PermissionsScreen.swift` versus base is the mock's `"now"` (`:538`), prototype OS-chrome
   content under ruling Q5; every other mock literal already existed at `fc49cf8`. Member-facing
   strings the node can render are `Copy`'s pre-existing literals, `Copy.stateOn`/`stateShieldOnly`
   (moved, not new), `CopyBank.Permissions.Done.stateOff` via `row.state`, and
   `PermissionsSequence.deniedLine(for:)`. The "streaks" footnote is the Q4 allow-listed carry
   (`PermissionsScreenPinTests.swift:22-33`), byte-verbatim from base (`fc49cf8:446`). Verified.
4. Test discipline: see Strengths and M-7. Counts read from the bundles, not the reports.
   Verified.
5. Behaviour: PR-1 verified-in-code (`RedesignPermissionsFlowModel.swift:33-36`, only `.granted`
   calls `move`; pill re-enabled by `isRequesting = false` at `:31`). PR-2 verified-in-code on the
   real route (`RedesignPermissionsBridge.swift:40,44,48`) and the seeded route uses the one
   fixture constant (`RedesignPermissionsFlow.swift:85`); not proven on device (I-1), untested
   (I-3). PR-3 verified-in-code (`:65-74`). Health skipped entirely off the Fitness path
   (`PermissionsScreen.swift:101-116`, container passes `state.selectedMethod == .wellbeing` at
   `RedesignOnboardingContainerView.swift:53-54`). Second tap ignored (`:26`, test with deadline).
   `back()`/`skip()` follow `previous`/`next` (`:43-54`). `onComplete` fires from Done only
   (M-6 for the latch). Post-await fact read is fresh (see Strengths). No retain cycle: the model
   holds closures over app-lifetime services, the view holds the model via `@StateObject`, the
   tap's `Task` holds the model only for the request. `@MainActor` consistent: model, bridge
   `request`, and the `.live` closures are all main-actor; test closures run from a main-actor
   caller. Race: I-2.
6. Lint widening: `Tithe Permissions.dc.html:97` carries `box-shadow:0 14px 34px rgba(0,0,0,0.34)`
   verbatim (read); `PermissionsScreen.swift:539` is the sixth `.system(size:)` site and `:579`
   the second `.shadow(` site (read). Both mutants (a third `.shadow(`, a seventh
   `.system(size:)`) are recorded failing with shasum-restored sources in `task-4-fix1-report.md`
   and their bundles exist. Sweep order (Screens before Components) matches `sweptDirectories`
   and the passing run. Verified.
7. Report spot-checks: G13 `:842` exact; G2 `:101-116` and bridge `:46-49` exact; the five
   reference shasums and dimensions match the drop; compare.mjs percentages
   (1.93/3.23/2.79/2.16/2.18) match `task-3-report.md`; must-fix items 1, 2, 3, 5 marked DONE
   and 4, 6 open. Misses: I-1 (PR-2 claim), M-1 (SHAs), M-2 (missing commit), M-4 (two line
   cites).
8. Prose: no em dash, exclamation point or emoji in any added `.md` line (grep over the diff and
   the whole new report). Swift comments: M-8.

## Recommendations

- Land I-1's rewording, M-1, M-2, M-3 and M-4 in one docs commit before merge; they are all
  citation corrections and the report is the founder's record.
- Land I-2 and M-6 together as a small model change with two new tests (stale outcome after
  `skip()`; second Done tap returns false), and I-3's pure outcome mappings with a mutant that
  swaps a settled line for the fixture line. This is under 30 lines of code and closes the only
  behavioural gaps found.
- Ruling Q7 (parking 3.23 percent and 2.79 percent as attributed residuals) is sound given the
  banded analysis and the grid search, and this review does not re-litigate it. One sentence
  under the ruling's own terms: the residuals are now the third and fourth permissions-node
  numbers the founder must re-tier or accept, so a single founder decision on the device-mock
  tier (FD-16 precedent) would be cheaper than parking them one plan at a time.
- Ruling Q10 (widen both allow-lists) is correct on its stated reasoning; the alternative of
  moving the two mock-chrome sites behind a `MockOSChrome` namespace the linter recognises by
  name would let the counts stay frozen at their old values and is worth a line in a later
  linter plan.
- Ruling Q4 (allow-list the "streaks" footnote) is the right call under "copy is FINAL"; G14
  remains the founder's, and the allow-list is the honest way to hold the line until then.
- M-8 needs a one-line controller ruling either way so the next plan's reviewers apply the
  constraint the same way.
- The double-tap test still exercises the guard through an `AsyncStream` gate inside an
  unstructured `Task`; it is bounded now, which was the fix asked for. A future tidy could
  replace the gate with a `CheckedContinuation` held by the test, which reads more directly and
  needs no `for await` loop, but nothing here is wrong.

## Assessment: Ready to merge? With fixes.

No Critical finding and no Release or hard-gate exposure; the node does what the plan asked and
the tests prove most of it. Merge after the citation corrections (I-1, M-1 to M-4) and the small
model hardening plus its tests (I-2, I-3, M-6), all of which are contained, low-risk edits inside
files this plan already owns.
