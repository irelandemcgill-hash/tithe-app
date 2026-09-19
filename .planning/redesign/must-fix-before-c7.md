# Must-fix before C7

Started by Ruling R21 (final-review wave, Part 2 plan 1's cold-start/onboarding wiring). A
short tracked list of items surfaced during Tasks 1-5 and the final-review fix wave that are
screen changes or behavior gaps this plan's wiring could not close on its own. Each line: the
finding, the file that owns the fix, and whether the fix is a screen change or a wiring
change. Full context for each is in `.planning/redesign/part2-plan1-founder-questions.md` and
`.planning/redesign/part2-plan1-report.md`.

> **DATED NOTE, 2026-09-19 (Release-flag plan Task 4 close-out).** **C7 (flag removal) is
> deferred past submission**, by register §T's ruling ("B-reduced, freeze new asks, pause token
> plan after A1"): B-reduced ships the redesign with the flag ON in Release
> (`e5e2b66`, `Tithe.xcodeproj/project.pbxproj:3238,3294`), not by deleting the flag and its 32
> `#else` arms. Those 32 arms (`HomeView.swift` 21, `TitheApp.swift` 8, `SessionSetupView.swift` 3
> — corrected from "33 in `TitheApp.swift` 9" the same day, see
> `.planning/audits/2026-09-18-launch-critical-path.md`'s own dated correction) stay in place as
> the entire rollback surface: `git revert <flip sha>` restores the pre-redesign Release UI in one
> commit only because every `#else` arm is still there to revert onto (plan ruling D-R6). This
> note changes nothing about C7's scope when it eventually runs — it only records that it does not
> run before submission. **The list's other 12 open items below are unchanged by this plan** (this
> Task was scoped to gates and registers only; it did not re-walk or re-verify items 4, 6-9,
> 12-16, 21-22, some of which the same day's other conversions may have partly addressed — see
> `.planning/redesign/part2-release-flag-report.md` for what this session actually touched).

1. **DONE (commits `c22c647`, `ca8a31b`, final review M-1). LW-2, the permissions Done checklist is static.** It
   shows Screen Time ON, Notifications SHIELD ONLY, and Apple Health ON regardless of the
   member's real outcomes; the shipped sequence re-reads the three services and reflects what
   actually happened. `PermissionsScreen` takes no state input at all, so this cannot be fixed
   by wiring alone.
   Owner: `Tithe/Screens/Redesign/PermissionsScreen.swift`. **Screen change**, needs props
   threaded from `focusAuthService`/`NotificationService`/`healthKitService`. Closed by Part 2
   plan 1b: the Done checklist is now derived from `RedesignPermissionsFlowModel`'s live
   outcomes. See `.planning/redesign/part2-plan1b-report.md`.

2. **DONE (commits `c22c647`, `ca8a31b`, final review M-1). Health-by-path, the screen still walks the step even
   off the Fitness path.** `RedesignPermissionsBridge.live`'s `requestHealth` is now a no-op
   unless `selectedMethod == .wellbeing` (Ruling R18, this wave), so no OS prompt fires on
   Future or Cause, but the screen itself has no path input, so a member on those paths still
   sees and taps through a dead Health step.
   Owner: `Tithe/Screens/Redesign/PermissionsScreen.swift`. **Screen change**, needs an
   `includesFitness`/path input so the step is skipped visually, not only at the OS-call level.
   Closed by Part 2 plan 1b: the sequence skips Health entirely off the Fitness path (G15,
   register wins over the prototype). See `.planning/redesign/part2-plan1b-report.md`.

3. **DONE (commit `ca8a31b`, final review M-1). Screen Time denial must block inside the node, not only at the
   Gate 4 shell.** `PermissionsScreen` advances past a Screen Time denial instead of blocking
   and routing to the gate the way the shipped `PermissionsSequenceView` does. Cover 1
   (`GateScreenTimeScreen`) only catches this once the member reaches the Gate 4 shell; under
   the flag a member who denies can still reach `appSelection`, `amount`, `linkAccounts`, and
   `paywall` first (Ruling R21 corrects the plan's original, narrower cost estimate), and a
   member who abandons onboarding before the shell never sees a gate at all.
   Owner: `Tithe/Screens/Redesign/PermissionsScreen.swift` (or a wiring change at the
   container that awaits the request's outcome before advancing, if the screen's own advance
   timing cannot change). **Screen change preferred; wiring change possible with screen input.**
   Closed by Part 2 plan 1b (ruling PR-1): denial stays on the step with the inline denied
   alert, and the primary pill re-requests. See `.planning/redesign/part2-plan1b-report.md`.

4. **Membership-revoked gate has no redesign variant.** Cover 1 currently shows the SHIPPED
   `ReAuthorizationModalView` for a revoked member (Ruling R22, this wave's fix, F5) because
   the redesign has no revoked-member surface of its own, a visual style jump inside an
   otherwise redesigned flow.
   Owner: `Tithe/Screens/Redesign/GateScreenTimeScreen.swift` (a variant, or a new screen).
   **Screen change**, the designer needs to draw a revoked-member state.

5. **DONE (commits `c22c647`, `50493db`, final review M-1). LW-1, Notifications step headline truncates on device.** "The
   shield arrives when you reach for t…" is cut off mid-word; a `lineLimit`/measure defect in
   the screen itself, not a wiring issue. The fixture capture for `permissions` only captures
   step 1 (Screen Time), so this never showed up in any byte-identity or `compare.mjs` check.
   Owner: `Tithe/Screens/Redesign/PermissionsScreen.swift`. **Screen change.** Closed by Part 2
   plan 1b: the headline wrap is matched by a per-step max width (260pt); it renders whole on
   device (live-03-after-screentime.png). See `.planning/redesign/part2-plan1b-report.md`.

6. **The on-device appSelection pick is pending device QA.** Real tokens minted by Apple's
   picker, the resulting counts shown on `appSelectionSet`, and persistence with
   `includeEntireCategory: true` are all proven only through simulator seeding and unit-level
   helper tests (`RedesignAppSelectionFlowTests`); a simulator mints no tokens, so a genuine
   pick, its counts, and its persisted `FamilyActivitySelection` cannot be exercised end to end
   until a real device is used.
   Owner: `Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift`. Wiring proven on
   simulator only; see `.planning/redesign/part2-plan1a-report.md` §3.

7. **The link flow's live bridge is a staged proposal, not converted.** Part 2 plan 2 Task 5
   wires all four link nodes (`linkChoose`, `linkChecking`, `linkConsent`, `linkComplete`)
   through `RedesignLinkFlow` over a `LinkAccountsBridge`, but only the DEBUG seeded conformer
   ships on the lane. Until the proposal is converted, the flagged build shows the shipped
   `Screen9B_LinkAccounts` for `.linkAccounts` on every real launch; the four redesign nodes
   are captured only on the DEBUG `-titheSeedLink` route. Task 6 cut the live bridge
   (`LinkAccountsLiveBridge`, `LinkAccountsHandoff`) as a patch on the throwaway branch
   `proposal/link-accounts-live-bridge` (reviewed, fix round closed), reproducing the shipped
   Dwolla/Plaid sequence exactly; the shipped `createDwollaFundingSource` returns false today
   (Dwolla retired), so live linking cannot succeed on either the shipped screen or the bridge
   until the backend cutover (gate 5).
   Owner: **Founder** (convert the proposal). Once converted, the container flip to
   `RedesignLinkFlow` over `LinkAccountsLiveBridge` is already inside the patch, a one-commit
   apply. See `.planning/proposals/2026-09-10-link-accounts-live-bridge.md` and
   `.planning/redesign/part2-plan2-report.md`.

8. **The starting-schedule intake is in shipped chrome under the flag.** Part 2 plan 3 Task 3
   wires `startingSchedule` as OB-1's hybrid: the shipped three-question intake
   (`StartingScheduleFlowView`, mist ground, `AppColor`/`AppFont` tokens) runs first and hands
   its draft to the node-grammar reveal (`StartingScheduleScreen`). The prototype draws no
   intake node, so a member on the flagged build sees one old-chrome screen between
   `paywall` and the reveal, the same visual style jump class as item 4. Evidence:
   `$DROP/build/shots/startingSchedule-intake.png`.
   Owner: **Founder (FD-28)**, then Designer. Either a drawn intake node in the section's
   grammar, or the FD-28 alternative (derive the draft from the audit's commitments, no intake),
   closes it. **Screen change or product ruling**, not wiring.

9. **The paywall's live bridge is a staged proposal, not converted.** Part 2 plan 3 Task 1 wires
   `paywall` through `RedesignPaywallFlow` over a `PaywallBridge`, but only the DEBUG seeded
   conformer ships on the lane. Until the proposal is converted, the flagged build shows the
   shipped `Screen13_Paywall` for `.paywall` on every real launch; the redesign node is captured
   only on the DEBUG `-titheSeedPaywall` route. Task 2 cut the live bridge (`PaywallLiveBridge`,
   the shipped `Screen13_Paywall` entry, purchase and restore handling over
   `SubscriptionService`, case for case) as a patch on the throwaway branch
   `proposal/paywall-live-bridge`.
   Owner: **Founder** (convert the proposal; it can travel with item 7's link bridge). Once
   converted, the container flip is inside the patch, a one-commit apply. See
   `.planning/proposals/2026-09-12-paywall-live-bridge.md`.

10. ~~**Home's action labels and record sheet diverge from the shipped Home (FD-31, FD-32).**~~ **Closed 2026-09-13:** the founder ruled the nodes stand as drawn; the shipped variants retire under the redesign (no designer draw).
    Part 2 plan 4 wires all eleven Home states behind the flag, but the node draws one obligation
    CTA where the shipped Home draws three, no attest affordance on pending, and a record sheet
    without the monthly standard, redirect tiles, upcoming cell and insight. Wiring passes the
    right shipped action under the one label; the copy and the sheet are the founder's and the
    designer's. **Copy and screen change**, not wiring.
    Owner: **Founder (FD-31, FD-32)**, then Designer.

11. ~~**Two Home states are masked by shipped covers (FD-33).**~~ **Closed 2026-09-13:** the covers are the surfaces; both nodes stay Debug-only; the in-shell gate is byte-identical or glyph-edge only. `homeFailure` renders only behind
    cover 1 and `homeReclaimed` only behind the terminal cover; neither is reachable on the live
    route. Owner: **Founder**, with the Session-loop plan (the covers are that plan's nodes).

12. **The session terms builder is the shipped view under the flag (FD-34).** Part 2 plan 5 keeps
    `SessionSetupView` for `sessionSetup`; the router-only node holds no state and draws no app
    picker. The second screen in old-but-same-prototype chrome, beside item 8. Owner: **Founder
    (FD-34)**, then Designer if the node is to be rebuilt.

13. **The shield has no hide affordance (FD-35).** Under the flag a member cannot return to Home
    while a session runs; the shipped chevron is the precedent. **Screen change.** Owner: Designer,
    after the founder's word.

14. **Fitness exit variants and the earn-back branch have no redesign draw (FD-36).** The node
    shows for a first break; the shipped view otherwise. Owner: **Founder (FD-36)**, then Designer.

15. **No in-app money terminal under the flag (FD-37).** The lane auto-returns to idle on a money
    early exit; the founder may prefer the receipt or a drawn terminal. Owner: **Founder (FD-37)**.

16. **`conseqConfirm` covers two of the outcome/path pairs (FD-38).** A cause whose donation did
    not complete keeps the shipped view; the Future wording is proposed (P-4). Owner: **Founder**.


17. **DONE (commit `3824374`).** **After the money gate, Home under the flag shows idle over an owed record (2026-09-13 live
    walk, W1).** `confirmTitheAndExit` fires the trigger in an unawaited `Task`
    (`Tithe/Services/SessionService.swift:610-618`) and sets `.earlyExit` first (`:643`); the
    record is appended later (`ConsequenceService.swift:191-206`). Ruling L9's auto-return and
    the terminal refresh (`HomeView.swift:1494-1505`) run before the append, cover 5's Done
    (`acknowledge`) finds the phase already idle, and nothing refreshes Home until the next
    foreground. The shipped receipt masks this; the flagged path does not. **Wiring change**:
    refresh Home when `consequencePhase` becomes `.confirmed`, or move the auto-return there;
    pin with an end-to-end money exit under the flag. Owner: **Eng (plan 5 fix wave)**. Plan 5's
    plan text claimed the trigger was awaited; corrected today. See
    `.planning/redesign/part2-live-walks-2026-09-13.md`.
    Closed by the fix plan `2026-09-13-redesign-fixes-17-19` Task 1: Home now refreshes on
    `consequencePhase == .confirmed`, pinned by 2 new tests in `RedesignSessionLoopFlowPinTests`;
    walked PASS on the simulator.

18. **DONE (commits `902ccff`, `9ce89c9`, `a07c8d6`).** **In-shell nodes lose their bottom control under the shipped tab bar on the live route
    (2026-09-13, W2).** `obPending`'s Done pill sits under the shipped bar (which also renders
    light over the dark node) and `obDayTen`'s alert card is cut at the bar; plan 4's own
    `obPending-live.png` shows it. The pending Done is the state's only route to the ledger
    (H7). Cause not yet checked (the fixture route hides the bar, `HomeView.swift:186`; the live
    route keeps it, H2). **Wiring or screen change.** Owner: **Eng**, carried as the Obligation
    plan's Task 0 because `obLapsed` sits on the same seam.

19. **DONE (commit `d6118cb`).** **The record sliver draws its label over an empty figure (2026-09-13, W3).**
    `RedesignHomeScreen.showsRecord` is state-based (`HomeScreen.swift:230-232`) and the card,
    `HomeIdleScreen` and `HomeSoonScreen` draw the reclaimed label with an empty value; plan 4's
    H4 (an empty string is an absent module) is not honoured on the live route. Do NOT #8.
    **Screen change** (guard on the value). Owner: **Eng (plan 4 fix wave)**.
    Closed by the fix plan `2026-09-13-redesign-fixes-17-19` Task 2: the reclaimed record module
    now disappears with no record, pinned by 2 new tests in `RedesignHomeMappingTests`.

20. **DONE (commit `ded202c`).** **The Day-7 card's window line is the node's literal "carried 10 days" (2026-09-13, W4).**
    `HomeScreen.swift:661` draws `Copy.carriedTenDays` for any debt age; the shipped card says
    the real count (`CopyBank.Home.carriedDaysLabel`). Under FD-22 the alert starts at day 7.
    **Wiring change** (pass the label through content; fixture stays "carried 10 days"). Owner:
    **Eng**, closed by the Obligation plan's Task 2.

21. **The wellbeing path has the analogous refresh race, not closed by must-fix 17 (2026-09-13
    final review).** `trigger` on `.wellbeing` appends a `.pending` record and never reaches
    `.confirmed` (`ConsequenceService.swift:181-205`); `fitnessDebtRevision` bumps only on
    close/lapse/settle. Today the fitness terminal cover's Done refreshes after the append, so
    nothing is broken; recorded so the gap is not lost. Owner: **Eng**, with plan 6 or the
    FD-36 work.

22. **A lapsed money obligation reads as outstanding again after the first foreground (2026-09-13,
    plan 6 Task 2 walk).** `SettlementService.runWitnessMaintenance` (`Tithe/Services/SettlementService.swift:295-303`,
    run on every `.active`, `TitheApp.swift:994`) applies `ObligationPolicy.lapse` to a `.lapsed`
    record, which sets `lapsedAt` and clears `claimedAt` (`ObligationPolicy.swift:143-145`);
    `ObligationPolicy.state(of:now:)` (`:67-77`) never reads `lapsedAt`, so the record resolves to
    `.outstanding` from then on. The lapsed surfaces (Home's lapsed line, the ledger's lapsed
    caption, the redesign's `obLapsed`) show only between the window closing and the next
    foreground; walked: Home rendered `obLapsed`, "View details" opened the ledger, the same
    record read OUTSTANDING. Whether "lapsed" is meant to persist (state reads `lapsedAt`) or to
    be a one-time reset to a fresh claim is a policy question on the money path. **Proposal**,
    never a lane edit. Owner: **Eng mainline, via `.planning/proposals/`**, founder converts.

23. **DONE (commit `2259fc2`, plan 7 Task 0).** **The lane's money-path gate has no test tripwire (plan 6 final review).** The plan's
    git-backed pin was reshaped to a source scan (R-a); a digest pin (SHA-256 of
    `SettlementService.swift`, `ConsequenceService.swift`, `ConsequenceStore.swift`,
    `ObligationPolicy.swift`, `ObligationSurface.swift`, `DonationService.swift`,
    `LinkedAccountStore.swift`, `FitnessExitDecisionView.swift`, `ConsequenceRecord.swift` pinned
    as constants, updated only in a commit that says why) is implementable through
    `RedesignSourceScan`. Owner: **Eng, plan 7 Task 0**.
    Closed by plan 7 Task 0: `TitheTests/MoneyPathDigestPinTests.swift`, the pin
    `test_everyMoneyPathFileMatchesItsPinnedDigest` — SHA-256 of each of the nine files read
    through `RedesignSourceScan.sourceFile`, compared against the table pinned at `46204a7`, with
    the failure message naming the rule ("a money-path edit needs the founder's word and a new pin
    in the same commit"). Mutant: one byte changed in `ObligationPolicy.swift` (a `// MARK:`
    comment) — the pin died on that path, reverted. Green in the plan 7 full suite (2251/0) and in
    the ship check. Digests are regenerated by `scratchpad/lane-tools/money-path-digest.sh`. See
    `.planning/redesign/part2-plan7-report.md` §1 and §6.

24. **DONE (commit `c79da52`, fix plan A Task 3, row A12, 2026-09-15). W7, the red hairlines on the
    shipped terms builder under the flag.** The 2026-09-13 live walk recorded two thin red rules
    across `SessionSetupView` on the flagged build and left the cause *not-yet-checked*, suspecting
    a debug tint. It was one: `TitheDesignSystem.showThirds()` applied `ThirdsOverlay`
    (`Color.red.opacity(0.7)`, the one banned colour) **unconditionally** inside its `#if DEBUG`,
    on eight shipped session views — `CommitUnlockView`, `CommitReviewView`, `SessionSetupView`,
    `SessionCompleteView`, `CommitPathsView`, `ActiveSessionView`, `EarlyExitDecisionView`,
    `ExitConfirmView`. Not a redesign defect and nothing to do with FD-34: every DEBUG build drew
    them, and the flagged build is a DEBUG build.
    Closed by making the overlay **opt-in**: `showThirds()` now reads `-titheShowThirds`, the bare
    `#else self #endif` is intact, and all eight call sites stay, so the tool is preserved rather
    than deleted (ruling R-K). Proved by capture, not by reading: the same seeded `sessionSetup`
    screen with the two rules (BASE), without them (after), and with them again under
    `-titheShowThirds` — `sessionSetup-t3base-seeded.png`, `sessionSetup-t3after-plain.png`,
    `sessionSetup-t3after-thirds.png`. Pin `test_theThirdsGridIsOptIn`, mutant (e) restores the
    unconditional overlay and dies on it. See `.planning/redesign/part2-fixplanA-report.md` §2 (A12)
    and §9.
