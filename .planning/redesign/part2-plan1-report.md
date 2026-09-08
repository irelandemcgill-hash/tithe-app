# Part 2 plan 1 report: cold start and onboarding wiring

Branch `redesign-2026-09`, worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`.
Tasks 1 through 5, commits `977f2e0..856994b` plus this task's three commits. Lane:
`UDID=A4A9C095-2498-4583-8DB7-53A7713106F0` (`tithe-p2a-sim`, iPhone 16 Pro, iOS 26.2),
`DD=~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a`,
`DROP=/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`.

Spec: `.planning/redesign/2026-09-07-integration-design.md`. This plan wires the cold-start
and onboarding surfaces behind the `REDESIGN_ENABLED` Debug-only compile flag: 18 nodes total
(2 cold-start, 16 onboarding), Release stays on the shipped views, DEBUG seeding lets the
verification loop capture every wired node through the real state machine rather than only
the fixture router.

## 18-node table

Columns: node, route point, seeded args, byte-identical to fixture (cmp), `compare.mjs` %
against the design reference, tier, pass/fail. Tier: `wired` means the node renders a
redesign screen through `RedesignOnboardingContainerView` or cover 1; `shipped (reused)`
means the same view renders regardless of the flag; `shipped (fallback)` means the container
switch falls through to the shipped view because the node is deliberately unwired.

| node | route point | seeded args | byte-identical | compare.mjs % | tier | pass/fail |
|---|---|---|---|---|---|---|
| splash | `TitheApp.swift:1016-1017`, unconditional | n/a | n/a | n/a | shipped (reused) | pass |
| manifesto | Gate 1, `.manifesto` | `-titheSeedOnboarding manifesto` | yes | 1.13% | wired | pass (band attribution) |
| thesis | Gate 1, `.thesis` | `-titheSeedOnboarding thesis` | yes | 0.86% | wired | pass |
| problem | Gate 1, `.problem` | `-titheSeedOnboarding problem` | yes | 1.59% | wired | pass (band attribution) |
| tagline | Gate 1, `.tagline` | `-titheSeedOnboarding tagline` | yes | 1.27% | wired | pass (band attribution) |
| howItWorks | Gate 1, `.howItWorks` | `-titheSeedOnboarding howItWorks` | yes | 3.03% | wired | pass (band attribution) |
| fork | Gate 1, `.redirect` | `-titheSeedOnboarding redirect -titheSeedMethod future` | yes | 2.23% | wired | pass (band attribution; no back path, item 5) |
| pathConcrete | Gate 1, `.pathConcrete` | `-titheSeedOnboarding pathConcrete -titheSeedMethod future` | yes | 1.24% | wired | pass (band attribution) |
| theDeal | Gate 1, `.theDeal` | `-titheSeedOnboarding theDeal -titheSeedMethod future` | yes | 2.38% | wired | pass (band attribution) |
| auditIntro | Gate 1, `.algorithmAudit` (`RedesignAuditFlow`) | `-titheSeedOnboarding algorithmAudit` | yes | 1.52% | wired | pass |
| auditPlatforms | `RedesignAuditFlow`, step `.platforms` | `... -titheSeedAuditStep platforms` | yes | 2.00% | wired | pass |
| auditRatings | `RedesignAuditFlow`, step `.ratings` | `... -titheSeedAuditStep ratings` (fallback platforms) | yes | 2.12% | wired | pass |
| auditCommitments | `RedesignAuditFlow`, step `.commitments` | `... -titheSeedAuditStep commitments` | yes | 1.83% | wired | pass |
| auditNoted | `RedesignAuditFlow`, step `.noted` | `... -titheSeedAuditStep noted` | yes | 1.34% | wired | pass |
| signIn | Gate 1, `.signIn` | `-titheSeedOnboarding signIn` | yes | 1.38% (threshold 4.5%, photo) | wired | pass |
| permissions | Gate 1, `.familyControls` | `-titheSeedOnboarding familyControls` | yes (recaptured, island jitter ruled out) | 2.17% (threshold 4.5%, photo) | wired | pass (LW-1, LW-2 below) |
| appSelection | Gate 1, `.appSelection`, falls to `Screen8_AppSelection()` | n/a (unwired, always shipped) | n/a | n/a | shipped (fallback) | deliberate, founder question 1 |
| gateScreenTime | cover 1, `TitheApp.swift:630-641` | `-titheSeedRevokedScreenTime` (see below) | yes | 1.40% | wired | pass (band attribution; R15 divergence) |

18 rows, matching the plan's self-review count (2 cold-start + 8 statement + 5 audit + 2
auth/permissions + 1 deliberately-shipped appSelection).

## Functional checks (from Tasks 3 and 4, plus this task's live walks)

**Divergence (m4, final-review wave): when the audit saves.** The redesign flow saves its
`AuditResult` on LEAVING `.noted` (`RedesignAuditFlowModel.finish()` runs from `auditNoted`'s
primary action, called immediately before `onComplete()` advances the shipped state machine
past the sub-flow (Task 3 Step 3, a plan-authored choice, not a bug). The shipped
`AuditFlowView` saves on ENTERING its own noted step instead (the moment the screen appears,
before the member taps its own primary control). Both end up with exactly one save per audit
walk under normal use, so this does not change what gets persisted. But a member who reaches
`auditNoted` and then FORCE-QUITS or backgrounds-and-kills the app before tapping through saves
nothing in the redesign flow, whereas the shipped flow would already have saved by that point.
Recorded here as a deliberate divergence and a founder item, not resolved this wave.

**Audit save.** `RedesignAuditFlowModelTests` (7 behavioral tests, Task 3 fix round 1) drive
the model's real intents (`begin`, `pickPlatforms`, `rate`, `pickCommitments`, `finish`) and
assert against a real `AuditResultStore` round trip, replacing an earlier source-scan pin
that only string-matched the save call site. The controller's own live walk (below) confirms
the same behavior through the actual UI.

**Permissions system sheet.** Confirmed live: the FamilyControls system sheet appears over
the Notifications step on a tap (matching Ruling R13's prediction that the bridge fires the
request without awaiting it before the screen advances).

**Sign-in entry point.** `SignInScreen`'s `toSignInWithApple` closure and its
`.onChange(of: authService.currentUser)` mirror `Screen3_SignIn.swift:444` and `:313-314`
verbatim (Ruling R14); the Apple Sign In tap itself was not exercised live (no Apple Account
configured on this simulator), but the entry point is cited by line in the container.

Correction (final-review wave, F2/Ruling R19): "byte-for-byte copy of the shipped path" above
overstated what was actually mirrored at the time this section was written. Three pieces are
mirrored, each cited by line: the tap handler (`Screen3_SignIn.swift:444`), the
`.onChange(of: authService.currentUser)` advance (`:313-314`), and, added this wave, the
forward-arrival skip `.onAppear` (`:306-311`, Ruling R19). Not mirrored, and left as a
screen-owner item: the signed-in button label variant (`Screen3_SignIn.swift:114-115`,
`SignInThreshold.appleLabel(for:isSignedIn:)`). The shipped screen relabels its CTA when the
member is already signed in; `SignInScreen` has no equivalent prop, so a member who is signed
in and navigates back to this node (the one case the forward-skip does not catch, since it
only fires on forward arrival) sees the button's default label regardless of sign-in state.

### Controller live walk: permissions (build 856994b)

From `-titheSeedOnboarding familyControls`: tap "Connect Screen Time" opens the FamilyControls
system sheet over the Notifications step (evidence:
`permissions-screentime-sheet-live.png`), Don't Allow, Not now twice, "Set The Terms" lands on
the shipped `Screen8_AppSelection` (evidence: `permissions-done-advances-to-appSelection-live.png`).
Confirms both R13 (Screen Time denial unhandled at this node) and the `.done` advance path.

### Controller live walk: audit (build 856994b)

From `-titheSeedOnboarding algorithmAudit`: Begin, Instagram and Reddit selected (ratings
rendered Instagram then Reddit, confirming R9's canonical ordering), Not worth it and Not
sure, Continue, Time with people then My mornings selected, Continue (noted screen echoed
"your mornings and time with people", confirming R5's canonical `wants` ordering), Continue,
landed on the redesign `SignInScreen` (`nextScreen(after: .algorithmAudit)`). Evidence:
`audit-noted-continue-lands-live.png`.

App Group defaults key `tithe.audit.result` decoded from the live device
(`/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/part2-plan1/audit-save-live.json`):

```json
{
  "commitments": [
    "Time with people",
    "My mornings"
  ],
  "completedAt": 810572826.501686,
  "platformVerdicts": {
    "Instagram": "notWorthIt",
    "Reddit": "notSure"
  },
  "ratings": {},
  "selectedPlatforms": [
    "Instagram",
    "Reddit"
  ],
  "wants": [
    "My mornings",
    "Time with people"
  ]
}
```

`wants` is in `AuditCommitmentOption.allCases` canonical order (My mornings before Time with
people), not the tap order the member used (Time with people first, then My mornings) or the
`commitments` array's own order, matching Ruling R5's contract exactly.

## Flag sites

Two `#if REDESIGN_ENABLED` sites in `Tithe/`, each with a bare `#else`, confirmed by
`RedesignFlagPinTests.test_everyRedesignEnabledIfHasAnElse` (prints "REDESIGN_ENABLED sites:
2" on a passing run).

Correction (m1, final-review wave): the pin above proves only that a bare `#else` exists at
each site. It does not, and cannot, verify that the modifiers on both branches match. That
claim was, and remains, established by manual diff review of the two branches at each site,
not by any automated pin. Recorded here so the two are not conflated.

1. **Gate 1** (`TitheApp.swift:455-459`, Task 2): `RedesignOnboardingContainerView()` /
   `#else` `OnboardingContainerView()`. Wraps a `Group` carrying the full
   `.environmentObject(...)` chain on both branches (verified by diff review).
2. **Cover 1** (`TitheApp.swift:630-641`, Task 5; content updated this wave, F5/Ruling R22):
   inside the `#if REDESIGN_ENABLED` branch, `GateScreenTimeScreen(primaryAction:
   secondaryAction:)` renders for the plain unauthorized case and the SHIPPED
   `ReAuthorizationModalView()` renders when `focusAuthService.isMembershipRevoked` is true;
   `#else` still renders the shipped `ReAuthorizationModalView()` unconditionally. Every
   branch (both `#if` sub-branches and the `#else`) carries `.environmentObject(focusAuthService)`
   and `.interactiveDismissDisabled()` (verified by diff review), and all three sit inside the
   same `fullScreenCover(isPresented:)` whose binding and non-dismissable `set: { _ in }` are
   unchanged by the flag. The seeded `gateScreenTime` capture never sets `isMembershipRevoked`,
   so it exercises only the unauthorized sub-branch and stays byte-identical to the fixture.

## Cover 1 (gateScreenTime): this task's work

**Route point.** `TitheApp.swift:626` (the edited region, :609-641), the `fullScreenCover` on the Gate 4 shell that
presents when `focusAuthService.isMembershipRevoked || !focusAuthService.isAuthorized`. The
flag wraps only the cover's content; the binding, its `set: { _ in }`, and
`.interactiveDismissDisabled()` are shared by both branches, so the four-cover ceiling is
untouched.

**Ruling R15 (actions).** The spec row (`01-cold-start.md:44`) and the screen's own copy
(`GateScreenTimeScreen.Copy.primaryCTA = "Open Settings"`, `secondaryCTA = "Not now"`) both
give the primary CTA as opening Settings, matching exactly what the shipped modal's own Open
Settings button does (`ReAuthorizationModalView.swift:95-97`). The brief's original
"Restore access, `requestAuthorization()`" instruction was wrong and was not used. The
secondary CTA is a no-op: this cover cannot be dismissed, and the shipped modal it replaces
has no dismiss control either. The spec's own model for this gate is a Home STATE
(`HomeState.shieldFailure`), which the later Home plan owns; this is recorded as a
divergence in the founder questions document, not resolved here.

**Ruling R16 (seeding).** A new DEBUG-only launch argument, `-titheSeedRevokedScreenTime`,
parsed by a pure function, `OnboardingSeed.isRevokedScreenTimeSeeded(arguments:)`
(`Tithe/Debug/OnboardingSeed.swift`), read only inside `FocusAuthorizationService`'s two
existing `#if DEBUG` env-override blocks (`:200-217`, `:230-245` after this task's edit). When
the flag is present, both blocks leave `isAuthorized` false (forcing it false defensively if
the simulator's `AuthorizationCenter` happens to already report `.approved`) instead of
taking their usual force-true branch. `FocusAuthorizationService` references `OnboardingSeed`
only inside its `#if DEBUG` blocks; it is not a money-path file, and only those two blocks
were touched.

The capture combines this flag with the existing `TITHE_SESSION_PHASE` env bypass, which
walks the other boot gates (onboarding complete, Gate 2 auth, Gate 3 paywall) straight to the
Gate 4 shell. `TITHE_SESSION_PHASE=setup` was chosen as the most inert value:
`SessionService.applyDebugSessionPhaseIfNeeded()`'s own switch treats `"setup"` as its
`default: break` case ("setup is driven by HomeView"), so no session phase or Home cover is
set up in competition with cover 1, and `TitheApp`'s `.task` skips StoreKit setup on the same
env var, avoiding an Apple Account system alert that would otherwise sit on top of the
capture.

**Capture.** Recipe: `xcrun simctl terminate` then
`SIMCTL_CHILD_TITHE_SESSION_PHASE=setup xcrun simctl launch "$UDID" com.takeyourtithe.tithe
--args -titheSeedRevokedScreenTime`, `sleep 4`, `xcrun simctl io screenshot`. Status bar
overridden to 9:41, full signal, 100% charged, before every capture.

- Fixture route: `-titheScreen gateScreenTime` (`DebugScreenRouter.swift:427`), captured to
  `$DROP/build/shots-fixture/gateScreenTime.png` (this task; the file did not exist before
  this task ran, unlike the other 17 nodes' fixtures, which were captured in earlier tasks).
- Seeded route: `$DROP/build/shots/gateScreenTime-seeded.png`.
- `cmp` result: silent, exit 0. Byte-identical.
- `compare.mjs gateScreenTime`: 1.40% against the design reference, within threshold, flagged
  for FD-11 band attribution (consistent with the other statement-adjacent screens in this
  plan; not a new residual, the screen file itself was not touched by this task).
- A pre-existing `$DROP/build/shots/gateScreenTime.png` from an earlier batch (dated the day
  before this task ran) was found to already be byte-identical to both the fixture and this
  task's seeded capture, confirming the screen's rendering is stable across the batches that
  built it.

Both `cmp` results were byte-identical; no BLOCKED-BY-BOOT-GATES condition was hit.

## Rulings (ledger, verbatim)

```text
Ruling R1: ForkScreen is called WITHOUT backAction (the screen has none; adding one edits a visual-gated screen) — the fork node's back affordance, if the spec row wants one, is reported in the section report, not improvised — costs a missing back path from the fork in the flagged build if the spec expects one.
Ruling R2: the container pin's case parse must skip names that are empty (lines starting "case ." inside computed properties) — the plan's parser as written fails on OnboardingState.swift:162 — costs nothing beyond a slightly looser sweep (guard >20 cases remains).
Ruling R3: the dead `cases` / `_ = cases` block in the plan's container pin is dropped — the rubric flags dead code, and the substantive assertion is `screenCases` — costs nothing.
Ruling R4: OnboardingSeed.apply runs ONCE, from OnboardingState.init's existing `#if DEBUG` block immediately after applyDebugStartOverridesIfNeeded() (OnboardingState.swift:331), NOT from TitheApp.body — a @Published write in body re-seeds on every render and breaks the functional walks in T3/T4; TitheApp.swift then changes only at Gate 1 — costs a plan file-table drift (the report records it).
Ruling R5: AuditResult.wants is the selected commitments in AuditCommitmentOption.allCases order (canonical, per the model's own doc on wants), keyed by the label strings AuditCommitmentsScreen emits, unknown strings appended sorted; AuditNotedScreen receives the same canonical-ordered [AuditCommitmentOption] — costs a re-order of one array if the founder wants tap order.
Ruling R6: the brief's `#else` walker accepts `#elseif` as an else (hasPrefix("#else")) — the spec requires a literal `#else` shipped branch per site, so the pin must treat only a bare `#else` line as satisfying it (an `#elseif` line does not) — costs nothing; tightens the pin.
Ruling R7: the brief specifies a mutant only for pin 1; the global constraint "every pin has a named mutant" wins — pin 2 gets a temporary `#if REDESIGN_ENABLED … #elseif … #endif` block under Tithe/, seen to fail, removed, shasum-verified — costs one extra build cycle.
Ruling R8: RedesignAuditFlow takes an `onBack` parameter; the intro's backAction calls it (container passes `{ state.goBack() }`, returning to theDeal through the shipped machine) — the spec row names no back control but AuditIntroScreen's spine chrome has one and every other statement screen wires back to goBack — costs one extra closure if the designer says the intro has no back.
Ruling R9: AuditRatingsScreen receives the picked platforms in RedesignAuditPlatform.allCases order (the screen's own fallback order), never `.sorted()`; unknown labels appended sorted — costs nothing (matches the fixture and the spec's own list order).
Ruling R10: when no platform was picked, the flow constructs AuditRatingsScreen without the `platforms:` argument so the screen's own "fallback: the first three" applies (spec auditRatings row) — costs nothing; matches the fixture.
Ruling R11: fix round 1 extracts RedesignAuditFlow's step/answers/save into a `RedesignAuditFlowModel` (ObservableObject, injectable AuditResultStore) so "exactly one AuditResult saved on noted → primary, with the right fields" is a behavioural XCTest; the view becomes a thin switch over the model; the overstated source pin is deleted (or reduced to a plain structural check with honest wording) — costs a small refactor inside the task's own files; seeded captures must remain byte-identical (re-prove all 5).
Ruling R12: PermissionsScreen never invokes `laterAction` or `backAction` (its Later button is `Button(action: advance)`, PermissionsScreen.swift:143; back is internal `goBack`) — the container passes neither (defaults), and the brief's `test_laterAdvances` pin and its mutant (b) are dropped because they would encode a false claim; "Later" skips one step inside the screen exactly as the spec row says — costs nothing; the dead closures are a report item for the designer/final review.
Ruling R13: PermissionsScreen advances itself synchronously on the primary tap (`primaryAction(step); advance()`, :376), so the bridge fires the OS request on the tap and the screen moves on without awaiting the outcome; Screen Time denial is not handled inside the node (the shipped sequence blocks and routes to gateScreenTime) — accepted for this plan because cover 1 (`!focusAuthService.isAuthorized`) is the app-level catch, wired by Task 5; recorded as a behavioural divergence in the section report for the founder — costs a member who declines Screen Time seeing the next permission step before the gate cover, if cover 1 does not present during onboarding (Task 5 verifies which).
Ruling R14: SignInScreen invokes only `toSignInWithApple` (SignInScreen.swift:290); `toCreateAccount` is a dead parameter (declared :52, never called) and the email panel is cosmetic per A8/D9 — the container wires `toSignInWithApple` exactly as Screen3_SignIn.swift:444 (`if authService.currentUser != nil { state.advance() } else { authService.startSignInWithApple() }`) plus the same `.onChange(of: authService.currentUser)` advance (:313-314); no email sheet is presented — costs nothing today; report item.
Ruling R15: gateScreenTime's primary is "Open Settings" → `UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)` exactly as ReAuthorizationModalView.swift:95-97 (the spec row 01-cold-start.md:44 and GateScreenTimeScreen.Copy.primaryCTA both say so; the plan's "Restore access → requestAuthorization()" was wrong); the secondary "Not now" is a no-op in this plan because cover 1's binding is non-dismissable (`set: { _ in }`) and the shipped modal has no dismiss either — the spec models the gate as a Home STATE (HomeState.shieldFailure), which the Home plan owns; reported as a divergence — costs a dead "Not now" in the flag build until Home lands.
Ruling R16: the gate's seeded capture uses a new DEBUG launch arg `-titheSeedRevokedScreenTime`, honoured only inside FocusAuthorizationService's existing `#if DEBUG` env-override blocks (:200-208, :220-225) by NOT forcing isAuthorized = true, combined at launch with the existing `TITHE_SESSION_PHASE` env bypass (which walks the boot gates to the Gate 4 shell where cover 1 hangs, TitheApp.swift:609); the arg parser is pure and pinned; FocusAuthorizationService is not a money-path file — costs one DEBUG-only branch in a service file; if the simulator's AuthorizationCenter reports .approved the seed must also set isAuthorized = false there (implementer verifies which).
Ruling R17: the report's rulings section reproduces the ledger's `Ruling R…` lines byte-for-byte inside a fenced block (a quoted-source block, excepted from the no-em-dash prose rule exactly as the quoted ship-check output already is); resolved facts (cover 1 presents only on the Gate 4 shell; the DEBUG blocks now sit at :200-219 / :228-245) move to prose beneath the block — costs nothing; keeps the record honest.
```

Cover 1 presents only once the member reaches the Gate 4 shell, not during onboarding. The FocusAuthorizationService DEBUG blocks sit at :200-219 and :228-245 after this task's edit. R11's overstated source pin was deleted rather than reduced.

## Deferred minors (from the ledger)

- Task 1: pin 2 scans Tithe/ only; sites under other targets would be unguarded (no such
  sites planned).
- Task 2: fork node has no back path (ForkScreen has no backAction; R1). Report item for the
  founder/designer (founder questions item 5).
- Task 2: `OnboardingSeedTests.test_everyScreenNameResolves` is near-tautological
  (brief-verbatim).
- Task 3: `wants(for:)`/`orderedPlatforms(_:)` share a pattern (39-line file; fine as is).
- Task 3: mutant runs narrated without xcresulttool JSON pasted (fixed in this task's
  reporting style, below).
- Task 3: no automated test instantiates RedesignAuditFlow and drives taps directly (view to
  intent wiring covered by inspection and byte-identical captures); controller live walk now
  complete (see above).
- Task 4: `permissionsBridge` is a computed property rebuilt per access (cheap; clarity only).

## What Plan 2 (Branches) needs

- **The fitness single-unit ruling.** `739344ac9699b844f8894dcb9094670945ef79c0` (reachable
  from `onboarding-redesign`) changes what a Fitness obligation is denominated in; the
  Day-10 hunk in the same proposal set makes a Fitness debt survive indefinitely. The Part 1
  whole-branch review recommended the founder review both proposals together, since approving
  one without the other leaves the Fitness rail half-migrated.
- **The amount screens' clamp unification.** `AmountFutureScreen`/`AmountCauseScreen` already
  agree numerically with `TitheAmountPolicy` (`floor = 10`, `cap = 200`,
  `OnboardingStore.swift:26-27`), but `RedesignAmountPolicy` needs to be wired through to call
  `TitheAmountPolicy.clamp` directly so there is one clamp, not two independently-maintained
  ones (recon row for `AmountFutureScreen`/`AmountCauseScreen`).
- **The charity slug mapping.** `CharityPickerScreen`'s `initialSelection: RedesignCause?`
  needs a mapping onto `DonationService`'s catalogue, which keys charities by
  `every.org/{slug}` (`DonationService.swift:81`); the shipped `charityPicker` node
  (`Screen9C_CharityPicker`, `Screens/Screen6_Redirect.swift:134`) already does this mapping
  and is the reference implementation.
- **The link-account screens.** `LinkChooseScreen.swift` and `LinkConsentScreen.swift` exist
  as redesign screens but are not wired; the shipped `Screen9B_LinkAccounts.swift` remains the
  fallback for `.linkAccounts` in this plan, same pattern as `appSelection`.
- **appSelection's design decision** (founder questions item 1): whether the redesign screen
  becomes a `FamilyActivityPicker` preface (recommended) before Plan 2 or a later plan builds
  it.
- **The permissions Done checklist** (founder questions item 4, LW-2): needs props threaded
  from the three permission services before this screen is shown outside the team, regardless
  of which plan schedules the fix.

## Final-review fix wave (this task)

The whole-branch final review of commits `977f2e0..b9b2240` (Tasks 1-5) found 0 Critical, 7
Important (F1-F7), and 7 Minor findings; four minors were folded into this wave (m1-m4). Full
findings, rulings (R18-R24), and fix detail live in
`.superpowers/sdd/2026-09-08-redesign-integration-part2-plan1-coldstart-onboarding/final-fix-wave-report.md`.
Summary of what changed:

- **F1 (Ruling R18).** `RedesignPermissionsBridge.live(...)` gained an `includesHealth: Bool`
  parameter; `requestHealth` is a no-op when it is false. The container passes
  `state.selectedMethod == .wellbeing`, mirroring the shipped `PermissionsSequence
  .steps(includesFitness:)` gate. `PermissionsScreen` still walks the Health step visually on
  every path (no screen input to hide it), recorded in `must-fix-before-c7.md` item 2.
- **F2 (Ruling R19).** The container's `.signIn` case gained the shipped forward-arrival skip
  (`Screen3_SignIn.swift:306-311`) verbatim: `.onAppear { if authService.currentUser != nil &&
  !state.lastNavigationWasBack { state.advance() } }`.
- **F3 (Ruling R20).** `RedesignAuditFlowModel.finish()`: an empty platform pick adopts the
  rated platforms as the final selection; in every case, a verdict whose key is not in the
  final selection is dropped, mirroring `AuditFlowView.normalizedRatings`.
- **F4 (Ruling R21).** The founder-questions LW-3 item corrected: a member who denies Screen
  Time can reach `appSelection`, `amount`, `linkAccounts`, and `paywall` before cover 1 catches
  them on the Gate 4 shell, not "advances one step" as originally recorded. Started
  `.planning/redesign/must-fix-before-c7.md`.
- **F5 (Ruling R22).** Cover 1's `#if REDESIGN_ENABLED` branch now renders the SHIPPED
  `ReAuthorizationModalView` when `focusAuthService.isMembershipRevoked` is true, and
  `GateScreenTimeScreen` only for the plain unauthorized case (see the corrected Flag sites
  section above).
- **F6 (Ruling R23).** `RedesignOnboardingContainerPinTests.test_unwiredCasesFallBackTo
  TheShippedViews` rewritten to derive its expected fallback bodies from
  `Tithe/OnboardingContainerView.swift` (comments and whitespace stripped) instead of a hand
  list, for every `OnboardingScreen` case outside the wired set. Compares 12 cases (sweep
  guard: at least 9).
- **F7 (Ruling R24).** `RedesignAuditFlowModel.init` hydrates `platforms`/`ratings`/
  `commitments` from `AuditResultStore.load()` when `initialStep == .intro` and the record
  `isRestorable`, mirroring `AuditFlowView.restoreIfNeeded()`. `ratings` decodes via
  `AuditRatingValue(rawValue:)`, dropping unrecognized values.
- **m1.** Flag sites section corrected: the pin proves only that a bare `#else` exists;
  "identical modifiers on both branches" is a manual diff-review claim, not an automated one.
- **m2.** Founder-questions taxonomy sentence corrected; items 5 and 6 given the same A/B/C
  option shape as item 1; three new items added (7: Health-by-path, 8: revoked gate copy, 9:
  empty-pick record).
- **m3.** `ReleaseFixtureBoundaryPinTests`'s walker parameterized over the token it sweeps for;
  a second test sweeps `OnboardingSeed.` the same way `ScreenFixtures.` was already swept,
  plus its own planted-offender proof.
- **m4.** Documented above (Functional checks section): the redesign audit saves on leaving
  `.noted`, the shipped audit saves on entering it: a deliberate divergence, not a bug.

**Mutants (5, all verified to kill their test then restored shasum-identical):** F6
(`Screen11_FitnessConfig()` -> `EmptyView()` in the redesign container), m3 (an unfenced
`OnboardingSeed.screen(named:)` planted in `SignInScreen.swift`), F1 (the `includesHealth`
ternary removed from `.live(...)`), F3 (the empty-pick/stray-verdict normalization removed
from `finish()`), F7 (the hydration block removed from `init`).

**Byte-identity re-proof, 8/8.** All eight nodes whose wiring changed this wave,
`signIn`, `permissions`, the five audit nodes (`auditIntro`, `auditPlatforms`, `auditRatings`,
`auditCommitments`, `auditNoted`), and `gateScreenTime`, were re-captured through the real
route (`-titheSeedOnboarding <node>` / `-titheSeedRevokedScreenTime`, same recipe as Tasks
2-5) against a Debug build installed on `A4A9C095-2498-4583-8DB7-53A7713106F0`, binary
`Tithe.app/Tithe` shasum `ec9c5fae5e30f21b2f5cd32cf199efddfde2d1bd3913c4a2ab277b000b2ab0e4`.
All 8 `cmp` results against `$DROP/build/shots-fixture/` were silent (exit 0), byte-identical.

Before the five audit captures, the App Group's `tithe.audit.result` key was cleared
(`xcrun simctl spawn "$UDID" defaults delete group.com.takeyourtithe.tithe
tithe.audit.result`) so F7's new hydration-on-`.intro` could not pick up a stale record from
an earlier live walk in this same simulator and silently substitute into the `auditIntro`
capture.

**Capture-harness flake found and worked around (not a wiring defect).** The first several
capture attempts for `signIn`/`permissions`/the audit nodes landed on the wrong screen
(`.manifesto`, `currentScreen`'s compile-time default) or past onboarding entirely
(`isOnboardingComplete` read back as `true`) despite `-titheSeedOnboarding` correctly setting
both in `OnboardingState.init()`. Root-caused with a temporary on-screen diagnostic overlay
(never committed): `TitheApp.body`'s `.onReceive(... protectedDataDidBecomeAvailableNotification
...)` calls `onboardingState.handleProtectedDataAvailable()`, which reloads
`isOnboardingComplete` (and `selectedMethod`, benchmarks, etc., but not `currentScreen`) from
`OnboardingStore`, and on the simulator this notification's timing relative to the seed is
not deterministic. A `tithe.onboarding.isComplete = true` value left on disk by an earlier
`TITHE_SESSION_PHASE`-seeded capture in the *same* simulator session (this task's own
`gateScreenTime` node) could then race back in over the seed's in-memory `false`. Worked
around, not fixed (this is Task 2/5 verification-harness infrastructure, out of this wave's
file scope): explicitly reset `tithe.onboarding.isComplete` to `false` via `simctl spawn
defaults write` immediately before every onboarding-node launch, and use `simctl launch
--terminate-running-process` instead of a separate `terminate` + `launch`. Every capture then
succeeded on its first attempt. This is a pre-existing harness timing issue, not a defect in
F1-F7's wiring: the state was proven correct in-app via the diagnostic overlay before the
workaround was found.

## Ship-check floor and gate

Full suite total: **1898** (1894 passed, 4 skipped, 0 failed), independently re-measured by
the controller via `xcodebuild test -scheme Tithe -destination
id=A4A9C095-2498-4583-8DB7-53A7713106F0 -derivedDataPath tithe-redesign-p2a
-resultBundlePath p2a-t5-final-1788881681.xcresult` and confirmed with `xcrun xcresulttool
get test-results summary` (`totalTestCount: 1898`, `passedTests: 1894`, `skippedTests: 4`,
`failedTests: 0`), after both named mutants were verified to kill their pin and restored
shasum-identical, and after Debug and Release builds both reported BUILD SUCCEEDED. This
matches the implementer's original claim exactly, so `MIN_IOS_TESTS=1898` in
`scripts/ship-check.sh` and the `scripts/ship-check-history.md` entry (set from 1866 to
1898, +32 pins across Tasks 1 through 5 and this task's own 3 new `OnboardingSeedTests`
cases) needed no correction. (Both numbers are Task 5's; see below for this fix wave's own
re-measurement.)

**This wave:** full suite total **1907** (1903 passed, 4 skipped, 0 failed), measured via
`xcodebuild test -scheme Tithe -destination id=A4A9C095-2498-4583-8DB7-53A7713106F0
-derivedDataPath tithe-redesign-p2a` and confirmed with `xcrun xcresulttool get test-results
summary` (`totalTestCount: 1907`, `passedTests: 1903`, `skippedTests: 4`, `failedTests: 0`),
after all five named mutants above were verified to kill their test and restored
shasum-identical, and after Debug and Release builds both reported BUILD SUCCEEDED.
`MIN_IOS_TESTS` in `scripts/ship-check.sh` moves 1898 -> 1907 (+9: 2 new
`RedesignPermissionsBridgeTests` cases for F1, 5 new `RedesignAuditFlowModelTests` cases for
F3/F7, 2 new `ReleaseFixtureBoundaryPinTests` cases for m3); `scripts/ship-check-history.md`
carries the matching entry.

`TITHE_SIM=tithe-p2a-sim bash scripts/ship-check.sh` run once in the foreground this wave.
Exit code 0. Tail:

```
=== iOS tests (tithe-p2a-sim) ===
	 Executed 1907 tests, with 4 tests skipped and 0 failures (0 unexpected) in 26.170 (26.661) seconds
	 Executed 1907 tests, with 4 tests skipped and 0 failures (0 unexpected) in 26.170 (26.661) seconds

=== Backend tests ===
Test Suites: 9 passed, 9 total
Tests:       104 passed, 104 total
Snapshots:   0 total
Time:        0.255 s, estimated 1 s
Ran all test suites.

=== Release build ===

=== Amount clamp literals ===

=== VERDICT ===
PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.
```

## Commits

1. `ef9b0a9` `feat(redesign): Screen Time gate behind REDESIGN_ENABLED (cover 1)`: cover 1
   route point, the revoked-Screen-Time seed, the two pins.
2. `77a05a6` `chore(gate): bump iOS test floor 1866 -> 1898 (Part 2 plan 1 pins, +32)`:
   `scripts/ship-check.sh` and `scripts/ship-check-history.md` only.
3. `docs(redesign): Part 2 plan 1 report, rulings section verbatim from the ledger (Task 5
   review)`: this file and `.planning/redesign/part2-plan1-founder-questions.md`.
4. `docs(redesign): Part 2 plan 1 report, rulings section verbatim from the ledger (Task 5
   review)` fix round: rulings block byte-identical to the ledger, two citations corrected.

## Final-review fix wave commits

5. `4d03f43` `fix(redesign): Part 2 plan 1 final-review wave — Health by path, sign-in forward
   skip, empty-pick record, revoked gate, audit hydration, derived fallback pin`: all
   F1-F7/m1-m4 code and test files (this wave).
6. `19d8bf0` `chore(gate): bump iOS test floor 1898 -> 1907 (Part 2 plan 1 final-review wave,
   +9)`: `scripts/ship-check.sh` and `scripts/ship-check-history.md` only.
7. `docs(redesign): Part 2 plan 1 report and founder questions after the final-review wave;
   must-fix-before-C7 list`: this file, `.planning/redesign/part2-plan1-founder-questions.md`,
   and `.planning/redesign/must-fix-before-c7.md`. SHA in `final-fix-wave-report.md` (this doc
   cannot cite its own commit's SHA before it exists).
