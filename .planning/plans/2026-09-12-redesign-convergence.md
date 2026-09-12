# Redesign Integration, Part 2, Plan 3: the Convergence section (three nodes)

This plan opens with the Gap Audit required of every plan from 2026-09-09 (`.planning/plans/_GAP-AUDIT-TEMPLATE.md`). The audit covers the whole flow the section's screens sit in: from the last branch screen (`linkComplete`, `fitTarget`, or `charityPicker`), through the paywall, the starting-schedule beat, and the celebration, to `homeIdle`, including every cancel, failure, "later", and back path. Every gap maps to a task or to a carried item with an owner.

Written 2026-09-12 on the new machine (first session after the migration; ship check green at `613d2bd`, suite 2073). Recon was read-only; the load-bearing citations are repeated here. The superpowers SDD skill the earlier plans dispatched through is not installed on this machine; the tasks below are executed in order by the same session with the same per-task report, mutant, and floor discipline, and the ledger lives in `.planning/redesign/part2-plan3-task-reports/sdd-ledger.md`.

---

# Gap Audit: the Convergence section

**Role and goal.** Principal UX and Systems Architect inspecting the redesign's Convergence section (prototype nodes `paywall`, `startingSchedule`, `celebration`; spec `$DROP/_claude_code/screens/04-convergence.md`) against the shipped onboarding state machine, end to end: a member arrives from whichever branch they took, chooses a plan and starts the trial, is handed a draft schedule they accept or decline, sees the arrival statement, and enters Home in its idle state, with every purchase outcome, store failure, restore, "start from nothing", and back tap accounted for. Every "exists" or "missing" claim cites code or the prototype.

**The structural fact.** The three nodes are three routing states, one each: `OnboardingScreen.paywall`, `.startingSchedule`, `.celebration` (`Tithe/OnboardingState.swift:100-102`). Forward: every path's last branch screen advances to `.paywall` (`OnboardingState.swift:756-768`), then `.startingSchedule`, then `.celebration` (default rawValue+1), and celebration exits the machine through `completeOnboarding()` (`Screen14_Celebration.swift:127`), never `advance()` (`OnboardingState.swift:684-688`). Back: `.paywall` returns to the path's last branch screen (`:825-836`); `.startingSchedule` has no back (`showsBackButton` false, `:137`); `.celebration` maps back to `.paywall` in the state machine (`:860-863`) but the shipped screen draws no control. The three redesign screens exist and are router-only (`PaywallScreen.swift`, `StartingScheduleScreen.swift`, `CelebrationScreen.swift`, each header note); the container renders the shipped view for all three cases (`RedesignOnboardingContainerView.swift:141-143`).

**Sources.** Container `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift:141-143`. Redesign screens `PaywallScreen.swift:23-128` (reads `subscriptionService.products` only; pinned never to call `purchase`, `ConvergencePinTests.swift:103-110`), `StartingScheduleScreen.swift:21-129` (`rows: [RedesignScheduleRow]`, default `RedesignScheduleRow.draft`, the frame's three literal rows), `CelebrationScreen.swift:44-97` (`startHour: Int?`, `primaryAction`, no back). Shipped: `Screen13_Paywall.swift` (DEBUG forward-arrival bypass `:81-86`; products setup/refresh `:87-97`; already-entitled forward-only auto-advance `:98-113`; annual default `:114-119`; purchase outcomes `:336-362`; restore `:238-256`; products-unavailable state `:180-208`; fine print `:274-281`; back `:139`), `StartingScheduleFlowView.swift` (intake `:88-135`, reveal `:143-186`, `buildDraft` `:190-206`, `acceptAll` `:207-226`, "Not now" `finish()` `:228-231`), `StartingScheduleBuilder.swift:99-133` (`build`), `:147-149` (`earliestStartHour`), `Screen14_Celebration.swift` (haptic `:150-153`, `completeOnboarding` `:127`), `OnboardingState.swift:269-283` (`startingScheduleEarliestHour`, no writer on this lane: `grep -rn startingScheduleEarliestHour Tithe` returns only the declaration), `SubscriptionService.swift:239-330` (`PurchaseOutcome`, `purchase`, `restore`), `TitheApp.swift:475-495` (Gate 3 hard paywall `PaywallView`). Seeds `Tithe/Debug/OnboardingSeed.swift`; fixtures `ScreenFixtures.swift:106, 113`; router `DebugScreenRouter.swift:110, 289-294, 514-519`. Rulings of record: OB-1 (`.planning/specs/2026-08-31-onboarding-redesign-design.md:28`, founder, the intake quiz survives; ported to the lane only as the `OnboardingState` property, `port-c3-engines-report.md:56, 208`), `07-DECISIONS.md` §7 (paywall footnote), FD-11 (thresholds), ruling B2 (plan 2: duplicating a shipped private money-path handler in a second place is a money-path edit and goes to a proposal).

## 1 · Gap Audit Checklist

Severity: **blocks** (must land before the flag is shown to a person or before C7), **degrades**, **polish**.

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| G1 | Paywall renders | Redesign `PaywallScreen` (live prices from `subscriptionService.products`, `:96-99`); container renders shipped `Screen13_Paywall` (`:141`) | Not wired. `PaywallScreen.primaryAction` hands back a `RedesignPlan` and nothing consumes it | blocks | Task 1 (seeded route), Task 2 (live, proposal) |
| G2 | Start the trial: purchase outcomes | Shipped `handlePurchase` (`Screen13_Paywall.swift:336-362`): `.subscribed` advances once; `.pending` shows the approval alert and the later `isSubscribed` change advances (`:129-133`); `.cancelled` stays; a thrown error shows `purchaseError ?? localizedDescription` under the "something interrupted" alert (`:107-111`) | Redesign screen has no in-flight state (pill stays tappable during a purchase) and no error surface | blocks | Task 1: pill disabled while requesting (`isPrimaryEnabled`, plan 1b precedent); the shipped alert strings reused verbatim on a system `.alert` (existing copy, not new) |
| G3 | Paywall entry | Shipped `.task` (`:79-119`): DEBUG forward bypass; `setup()` or `refreshSubscriptionStatus()`; already-entitled forward-only advance; annual default | Redesign has no entry step; a seeded capture must not auto-advance, and a real launch must keep every one of these | blocks | Task 1 (`prepare()` on the bridge; seeded returns `.ready`), Task 2 (live mirrors `:79-119` verbatim, bypass included) |
| G4 | Store unreachable | Shipped dims and disables the cards, names the condition, offers Try again (`:180-208`, the 2026-07-11 dead-CTA finding) | Redesign node draws no such state; with no product the pill would be a silent no-op with fallback prices showing | blocks launch | Task 1 disables the pill when no product is available on the live route (bridge fact); the message and retry are a designer draw, **FD-30** (carried) |
| G5 | Restore purchases | Shipped `QuietAction("Restore purchases")` (`:238-256`); App Store Review Guideline 3.1.1 requires it (the shipped comment `:305-307`) | The prototype draws no restore control on `paywall` | blocks launch | **Founder / Designer, FD-29** (carried). The bridge exposes `restore()` so the control is a one-line add once drawn |
| G6 | Paywall back | Shipped `state.goBack()` (`:139`) routes by path (`OnboardingState.swift:825-836`) | Redesign `backAction` unwired | blocks | Task 1 |
| G7 | Post-onboarding hard paywall | Gate 3 renders the shipped `PaywallView` for an unentitled member after onboarding (`TitheApp.swift:475-495`) | No redesign node exists for this surface; after C7 it is the one paywall still in shipped chrome | degrades (after C7) | Designer (carried; not a Convergence node) |
| G8 | Starting schedule: where the answers come from | Shipped runs a three-question intake (timing, amount, days, `StartingScheduleFlowView.swift:88-135`) and builds the draft from them (`StartingScheduleBuilder.build`); the redesign draws one reveal node whose sub reads "A draft, based on what you told us" and no intake node (`Flow - Convergence.dc.html`; `04-convergence.md`); OB-1 (founder, 2026-08-31) ruled the hybrid: the quiz survives, the reveal renders in the node grammar | The lane has neither the hybrid nor a derivation; the redesign container shows the whole shipped intake+reveal | blocks | ruling C2; Task 3; **FD-28** registers the alternative (derive timing from the audit's own commitments: "My mornings", "Focus at work", "Evenings at home" are the intake's timing choices by another name) |
| G9 | Reveal rows | `StartingScheduleScreen` renders `RedesignScheduleRow` (label, value, note); the shipped draft is `[StartingScheduleBlock]`, one per day per slot, unnamed (`StartingScheduleBuilder.swift:112-131`) | No mapping from blocks to rows: grouping per slot, the coverage value ("Mon–Fri"/"Daily"), the note's time format, the label | blocks | ruling C3; Task 3 (pure mapping, pinned) |
| G10 | "Looks right" | Shipped `acceptAll()` writes one `FocusSchedule` per block through `modelContext.insert` and `scheduleService.register` (`:207-226`), fires the commit haptic, advances. OB-1's celebration handoff (`state.startingScheduleEarliestHour = StartingScheduleBuilder.earliestStartHour(in: draft)`) exists only on the retired lane (`origin/onboarding-redesign`, `StartingScheduleFlowView.swift:232` there); the property was ported, its writer was not | Redesign primary unwired; the earliest-hour handoff has no writer on the lane | blocks | Task 3 |
| G11 | "Start from nothing" | Shipped "Not now" calls `finish()` (`:228-231`): `onFinish` (`state.advance()`) and nothing written; the section's acceptance line says an empty schedule, never a zero-filled one | Redesign secondary unwired | blocks | Task 3 |
| G12 | Starting schedule back | Shipped: no back (`showsBackButton` false, `OnboardingState.swift:137`, "no re-entry, duplicate schedules"); the redesign reveal draws the spine's back chevron (`StartingScheduleScreen.swift:47`) | In the hybrid, back on the reveal returns to the intake (internal); the intake keeps the shipped no-back | degrades | Task 3 |
| G13 | Celebration renders and exits | Redesign `CelebrationScreen(startHour:primaryAction:)`; shipped `Screen14_Celebration` reads the stake summary from state and exits via `state.completeOnboarding()` (`:127`) | Not wired; the hour must come from the accepted draft, 12-hour bare number (the retired lane's `CopyBank.Celebration.reclaimLine(startHour24:)`: `hour24 % 12 == 0 ? 12 : hour24 % 12`), while the redesign `Copy.sub(hour:)` prints its argument raw | blocks | ruling C4; Task 4 |
| G14 | Celebration haptic | Shipped fires `TitheHaptics.success()` once on appear (`:150-153`) | Redesign screen fires none | polish | ruling C5; Task 4 (parity, in the container's `onAppear`, guarded once) |
| G15 | Celebration back | State maps `.celebration` back to `.paywall` (`OnboardingState.swift:860-863`); neither screen draws a control (`back: false`, `Tithe Prototype.dc.html:1279`) | None | — | — |
| G16 | Seeds | `-titheSeedOnboarding paywall|startingSchedule|celebration` land the container on the case (`OnboardingSeed.swift:20-33`); nothing seeds a paywall outcome, the reveal step or its rows, or a celebration hour | Sub-step seeds missing; a seeded `startingSchedule` capture would land on the shipped intake, a seeded `celebration` on the no-draft variant | degrades (Debug) | Tasks 1, 3, 4 |
| G17 | Visual residuals on record | `paywall` 2.38% (registration round, PASS; coverage matrix carries an older 3.59 with "pre-Phase-9 report lost"), `startingSchedule` 1.54% PASS, `celebration` 1.33% PASS (photo) (`registration-round-report.md:188, 253, 275`) | Screen-build residuals, unchanged by wiring | degrades | recorded; not re-tuned here (FD-16 precedent) |

**Rulings this plan makes (recorded here; the founder can reverse them):**

- **C1 (G1, G2, G3, the paywall and the money path).** The paywall is wired as `RedesignPaywallFlow` over a `PaywallBridge` protocol (`prepare`, `purchase(plan)`, `restore`, `isProductAvailable(plan)`). This plan ships the DEBUG seeded conformer and the flow model with tests, so the node renders and captures through the real container on a seeded launch, with the pill disabled while a request is in flight and the shipped alert strings on a system alert. The LIVE conformer reproduces `Screen13_Paywall`'s private entry, purchase, restore, and DEBUG-bypass handling verbatim against `SubscriptionService`; per ruling B2 that duplication is a money-path edit (StoreKit is on the hard-gate list), so it is staged as a proposal with a patch cut on a throwaway branch (Task 2) for the founder to convert, exactly as the link bridge was. Until conversion the flagged build shows the shipped `Screen13_Paywall` on every real launch. Cost if wrong: the container flip is one line either way, and the founder can convert this and the link bridge together.
- **C2 (G8, the intake).** OB-1 stands: the shipped intake survives and the reveal renders in the node grammar. The shipped `StartingScheduleFlowView` gains one additive, default-nil hook, `onDraft: ((IntakeAnswers, [StartingScheduleBlock]) -> Void)?`; when set, `buildDraft()` hands the answers and draft out instead of switching to its own reveal, and nothing else in the view changes (Release behaviour identical when nil; the shipped container never sets it). `RedesignStartingScheduleFlow` renders that view for the intake step and `StartingScheduleScreen` for the reveal. The intake is therefore the one screen in this section still in shipped chrome under the flag, the same acknowledged class as the revoked-member gate (`must-fix-before-c7.md` item 4); it is listed there as item 8 with the designer, and FD-28 offers the founder the no-intake alternative (derive the timing from the audit's commitments, default the amount and days). Cost if wrong: delete the hook and the intake step; the reveal, writes, and mapping are unchanged either way.
- **C3 (G9, rows from blocks).** Pure `RedesignScheduleRowMapping.rows(answers:blocks:)`: blocks are grouped by (startHour, startMinute, durationMinutes) in first-appearance order, one row per group. Label = `CopyBank.StartingSchedule.timingLabel(answers.timing)` (existing shipped copy; a two-block amount yields two rows with the same label and different notes, flagged for the founder under FD-28). Value = the group's day set: all seven "Daily", exactly Monday to Friday "Mon–Fri" (both frame-verbatim), exactly Saturday and Sunday "Sat–Sun" (PROPOSED, the frame draws no weekend draft), anything else the abbreviated weekday names joined by ", " (total, never produced by the intake's three choices). Note = the compact range the frame draws, "7:00–8:30 AM": en dash, no spaces, one meridiem when both ends share it, both when they do not ("11:30 AM–1:00 PM"), a formatter rule rather than new copy. The fixture route keeps `RedesignScheduleRow.draft` so the reference gate is unchanged; a DEBUG `-titheSeedScheduleRows spec` renders those same three literal rows on the seeded route for byte-identity, and the live route is captured beside it with the difference labelled (B3/B5 precedent).
- **C4 (G13, the hour).** `RedesignCelebrationMapping.displayHour(from24:)` implements the retired lane's rule exactly (0 and 12 read 12; otherwise `hour24 % 12`), pinned with a non-7 mutant; the container passes `displayHour(from24: state.startingScheduleEarliestHour)`, nil when no draft was accepted, and the screen drops the line (its own pinned behaviour).
- **C5 (G14).** The shipped success haptic is kept, fired once from the container's `.celebration` case on appear; it is not visual copy and the law's "no celebration" is about what is drawn and said.
- **C6 (G16, seeds).** `-titheSeedPaywall ready|entitled|unavailable [-titheSeedPaywallOutcome subscribed|pending|cancelled|failed]`, `-titheSeedSchedule intake|reveal [-titheSeedScheduleRows spec] [-titheSeedScheduleAnswers <timing>,<amount>,<days>]`, `-titheSeedCelebrationHour <0-23>`; all `#if DEBUG`, parse-only, "no crash on a bad seed".

## 2 · Interaction models

### 2.1 Paywall (seeded now, live after the Task 2 conversion)

Design decisions: the redesign screen is the only chrome; the App Store's own sheet is presented over it by the live bridge exactly as the shipped screen presents it; the pill is disabled from the tap until the bridge returns; a cancelled purchase stays on the screen with the pill re-enabled and no new copy; pending shows the shipped approval message and the later entitlement change advances; an error shows the shipped alert; entry mirrors the shipped `.task` (already entitled on a forward arrival advances without a tap).

```mermaid
sequenceDiagram
    participant M as Member
    participant V as RedesignPaywallFlow (view)
    participant F as RedesignPaywallFlowModel
    participant B as PaywallBridge
    participant S as SubscriptionService / OnboardingState
    V->>F: onAppear: prepare()
    F->>B: prepare()
    B->>S: setup() or refreshSubscriptionStatus() (live only)
    alt already entitled, forward arrival
        B-->>F: .entitled
        F->>S: advance() (once)
    else ready
        B-->>F: .ready(productsAvailable)
        F-->>V: pill enabled iff productsAvailable
    end
    M->>V: Start the trial (plan)
    V->>F: startTrial(plan)
    F->>F: isRequesting = true (pill disabled)
    F->>B: purchase(plan)
    B->>S: purchase(product) (live only)
    alt subscribed
        B-->>F: .subscribed
        F->>S: advance() (once)
    else pending
        B-->>F: .pending(message)
        F-->>V: alert(message); pill enabled
        Note over F,S: a later entitlement change calls F.entitlementChanged(true) and advances once
    else cancelled
        B-->>F: .cancelled
        F-->>V: pill enabled, nothing else
    else failed
        B-->>F: .failed(message)
        F-->>V: alert(message); pill enabled
    end
```

```mermaid
stateDiagram-v2
    state "UI: RedesignPaywallFlow" as UI {
        [*] --> preparing
        preparing --> ready : prepare() returned .ready
        preparing --> [*] : prepare() returned .entitled (advance)
        ready --> requesting : Start the trial (pill disabled)
        requesting --> ready : cancelled
        requesting --> alert : pending or failed
        alert --> ready : OK
        requesting --> [*] : subscribed (advance)
        ready --> [*] : entitlement changed to true (advance)
        ready --> lastBranchScreen : Back (state.goBack)
    }
    state "System" as SYS {
        noEntitlement --> entitled : Transaction verified (live only)
    }
```

### 2.2 Starting schedule (hybrid, ruling C2)

```mermaid
sequenceDiagram
    participant M as Member
    participant I as StartingScheduleFlowView (shipped intake, onDraft set)
    participant F as RedesignStartingScheduleFlowModel
    participant R as StartingScheduleScreen (reveal)
    participant W as ScheduleWriter (modelContext + ScheduleService)
    participant S as OnboardingState
    M->>I: answer three questions, Build it
    I->>F: onDraft(answers, blocks)
    F-->>R: rows = mapping(answers, blocks); step = reveal
    alt Looks right
        M->>R: primary
        R->>F: accept()
        F->>W: write(blocks) (insert + register per block, shipped order)
        F->>S: startingScheduleEarliestHour = earliestStartHour(blocks)
        F->>S: advance()
    else Start from nothing
        M->>R: secondary
        R->>F: startFromNothing()
        F->>S: startingScheduleEarliestHour = nil; advance()
    else Back
        M->>R: back
        R->>F: back()
        F-->>I: step = intake (answers kept by the shipped view's own @State)
    end
    Note over M,S: "Not now" on the intake is the shipped finish(): onFinish = advance, nothing written
```

```mermaid
stateDiagram-v2
    [*] --> intake
    intake --> reveal : Build it (onDraft)
    intake --> [*] : Not now (advance, nothing written)
    reveal --> intake : Back
    reveal --> [*] : Looks right (rows written, hour handed off, advance)
    reveal --> [*] : Start from nothing (nothing written, hour nil, advance)
```

### 2.3 Celebration

Synchronous: `CelebrationScreen(startHour: displayHour(from24: state.startingScheduleEarliestHour), primaryAction: { state.completeOnboarding() })`; success haptic once on appear. No diagram needed.

## 3 · Component and state specification

**Paywall state matrix.** `TithePillButton` (`Copy.cta`): enabled iff `!isRequesting && productsAvailable`; the plans block keeps its own selection state; the compliance footnote follows the selection (existing). System alert: title "something interrupted", button "OK", message from the bridge (shipped strings, `Screen13_Paywall.swift:107-111`, `:346-347`). No spinner (transitions absorb wait states; the disabled pill is the in-flight signal, plan 1b precedent). Tokens unchanged: `TitheColors.creamInk`, `TitheTypography.headlineBold`, `TitheOpacity.faint`, gutter `.dense`; the disabled pill uses `TithePillButton`'s own `enabled` treatment.

**Starting schedule reveal.** `StartingScheduleScreen(rows:)` unchanged: `TitheFactCell(style: .tile, emphasis: .label, tone: .soft)` per row, `Metrics.rowGap` 9, CTAs `Copy.cta` / `Copy.secondary`. Empty `rows` renders no cells (pinned). The intake keeps the shipped `AuditMistGround` chrome (ruling C2; must-fix item 8).

**Celebration.** Unchanged; `startHour` nil drops the sub line (pinned).

**Interaction rules.** Dissolve transitions only (existing container). Back on the reveal is the spine chevron; the intake shows none. No new user-facing strings except the PROPOSED "Sat–Sun" value, which ships only when the intake's weekends choice produces it and is listed for the founder.

---

## Global Constraints

- Money-path HARD GATE (never modified on the lane): everything Dwolla/Plaid/StoreKit/settlement/consequence-execution, including `Tithe/Services/SubscriptionService.swift`, `Screen13_Paywall.swift`, `PaywallView.swift`, `Screen9B_LinkAccounts.swift`, `BankConnectionService.swift`, `DonationService.swift`, `SessionService.swift`, `ConsequenceService.swift`. Task 2 edits nothing on the lane: it cuts its patch on the throwaway branch `proposal/paywall-live-bridge` and stages it under `.planning/proposals/`. `PaywallScreen.swift` keeps its pin: never `.purchase(`, never `Transaction.`.
- Untouched on the lane: `OnboardingState.swift` (no new case; the existing `startingScheduleEarliestHour` gets its writer through the container, not a new property), `TitheDesignSystem.swift`, `CopyBank.swift`. `StartingScheduleFlowView.swift` gains ONE additive default-nil parameter (ruling C2) and nothing else; the shipped container's call site is unchanged.
- No new `#if REDESIGN_ENABLED` site; Release behaviour byte-identical (`RedesignOnboardingContainerPinTests.test_unwiredCasesFallBackToTheShippedViews` reads the `#else` branch for `.paywall`, exactly as it does for `.linkAccounts`).
- Copy is FINAL. Strings the section may render: the three screens' existing `Copy` literals, `CopyBank.StartingSchedule.timingLabel`, the shipped alert strings, the frame's "Mon–Fri"/"Daily". "Sat–Sun" is PROPOSED and listed. No banned words, no "window", no em dashes, no exclamation points, no emoji in anything new.
- No `ScreenFixtures` outside `Tithe/Debug/`; `OnboardingSeed` and every seed read only under `#if DEBUG` (`ReleaseFixtureBoundaryPinTests`).
- Visual gate: for each of the three nodes the seeded-route shot is byte-identical (`cmp`) to the fixture-route shot; compare.mjs percentages recorded and compared with G17 (no node may get worse). Live-route captures for `startingSchedule` (a real intake draft) beside the fixture capture, difference labelled.
- Builds and tests foreground with timeouts where they fit the shell's 10-minute cap, otherwise detached with a log and a watch; counts only from `xcrun xcresulttool get test-results summary --path <bundle>`; unique `-resultBundlePath` per run; every pin has a named mutant, run, seen to fail, restored `shasum`-verified; floor `MIN_IOS_TESTS` (`scripts/ship-check.sh`, currently 2073) equals the measured total exactly at the end, one `chore(gate):` commit, history line in `scripts/ship-check-history.md`.
- Lane: `/Users/irelandmcgill/Tithe`, branch `redesign-2026-09`; DerivedData `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3`; simulator `tithe-p3-sim` `21BBED78-8619-4DEC-863D-BC0822AC0764` (iPhone 16 Pro, iOS 26.5); bundle id `com.takeyourtithe.tithe`; `DROP=/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app` (restored 2026-09-12 from the iCloud migration zip); status-bar override per `$DROP/_claude_code/05-VISUAL-VERIFICATION.md` §2.
- Capture recipe: `xcrun simctl spawn "$UDID" defaults write group.com.takeyourtithe.tithe tithe.onboarding.isComplete -bool false; xcrun simctl launch --terminate-running-process "$UDID" com.takeyourtithe.tithe --args <ARGS>; sleep 4; xcrun simctl io "$UDID" screenshot --type=png "$DROP/build/shots/<node>.png"`.
- `$DROP` is read-only. ANY restricted git op (`reset --hard`, `checkout -- <tracked file you did not edit>`, `stash`, `clean`, `push`) = STOP and report BLOCKED. Every commit ends with `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.

---

## File structure

| file | responsibility |
|---|---|
| `Tithe/Screens/Redesign/Integration/PaywallBridge.swift` | `PaywallBridge` protocol, `PaywallEntry`, `PaywallPurchaseOutcome`, `PaywallRestoreOutcome`; DEBUG `SeededPaywallBridge` |
| `Tithe/Screens/Redesign/Integration/RedesignPaywallFlowModel.swift`, `RedesignPaywallFlow.swift` | entry, purchase, restore, alert, once-only advance, entitlement change |
| `Tithe/Screens/Redesign/PaywallScreen.swift` | `isPrimaryEnabled: Bool = true` (additive; fixture unchanged) |
| `Tithe/Screens/Schedules/StartingScheduleFlowView.swift` | `onDraft` hook (additive, default nil) |
| `Tithe/Screens/Redesign/Integration/RedesignScheduleRowMapping.swift` | blocks to rows (ruling C3), pure |
| `Tithe/Screens/Redesign/Integration/RedesignStartingScheduleFlowModel.swift`, `RedesignStartingScheduleFlow.swift` | intake to reveal, accept writes through `ScheduleWriter`, start from nothing, back, hour handoff |
| `Tithe/Screens/Redesign/Integration/RedesignCelebrationMapping.swift` | `displayHour(from24:)` (ruling C4), pure |
| `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` | `.paywall` renders the flow only on a DEBUG `-titheSeedPaywall` launch (shipped fallback otherwise, same shape as `.linkAccounts`); `.startingSchedule` and `.celebration` render the flows on every launch |
| `Tithe/Debug/OnboardingSeed.swift` | `paywall`, `schedule`, `celebrationHour` seeds |
| `.planning/proposals/2026-09-12-paywall-live-bridge.{md,patch}` | Task 2 |
| Tests: `RedesignPaywallFlowModelTests`, `PaywallSeededBridgeTests`, `RedesignScheduleRowMappingTests`, `RedesignStartingScheduleFlowModelTests`, `RedesignCelebrationMappingTests`, `OnboardingSeedTests` (+), `RedesignOnboardingContainerPinTests` (`wiredCases` + `startingSchedule`, `celebration`; guard 8 to 6) | pins |
| `.planning/redesign/part2-plan3-report.md`, `part2-plan3-task-reports/` | report, ledger, task reports |

---

### Task 1: Paywall over a bridge (seeded; live bridge in Task 2)

**Files:** create `Integration/PaywallBridge.swift`, `Integration/RedesignPaywallFlowModel.swift`, `Integration/RedesignPaywallFlow.swift`; modify `PaywallScreen.swift` (`isPrimaryEnabled`), container `.paywall`, `OnboardingSeed.swift`; tests `RedesignPaywallFlowModelTests.swift`, `PaywallSeededBridgeTests.swift`, `OnboardingSeedTests.swift` (+).

**Interfaces.** `enum PaywallEntry: Equatable { case entitled; case ready(productsAvailable: Bool) }`. `enum PaywallPurchaseOutcome: Equatable { case subscribed; case pending(message: String); case cancelled; case failed(message: String) }`. `enum PaywallRestoreOutcome: Equatable { case entitled; case notEntitled; case failed(message: String) }`. `protocol PaywallBridge { func prepare(forwardArrival: Bool) async -> PaywallEntry; func purchase(_ plan: RedesignPlan) async -> PaywallPurchaseOutcome; func restore() async -> PaywallRestoreOutcome }`. `struct PaywallFlowState: Equatable { var productsAvailable: Bool; var isRequesting: Bool; var alertMessage: String? }`. `RedesignPaywallFlowModel(bridge:forwardArrival:onAdvance:onBack:)` with `prepare()`, `startTrial(_:)`, `restore()`, `entitlementChanged(_:)`, `dismissAlert()`, `back()`; `onAdvance` fires at most once (shipped `hasAdvanced` guard `:349-353`). `RedesignPaywallFlow(bridge:forwardArrival:initialSelection:onAdvance:onBack:)` renders `PaywallScreen(initialSelection:primaryAction:backAction:isPrimaryEnabled:)` with `.alert("something interrupted", isPresented:) { Button("OK", role: .cancel) }`. Container: `#if DEBUG if let seed = OnboardingSeed.paywall(arguments:) { RedesignPaywallFlow(bridge: SeededPaywallBridge(seed), forwardArrival: !state.lastNavigationWasBack, initialSelection: ScreenFixtures.redesignPlanSelection, onAdvance: { state.advance() }, onBack: { state.goBack() }) } else { Screen13_Paywall() } #else Screen13_Paywall() #endif`.

- [ ] **Step 1: Failing tests.** `test_prepareEntitledOnForwardArrivalAdvancesOnce`; `test_prepareEntitledOnBackArrivalDoesNotAdvance`; `test_prepareReadySetsProductsAvailable`; `test_subscribedAdvancesOnceEvenIfEntitlementChangeAlsoFires`; `test_pendingShowsMessageAndLaterEntitlementAdvances`; `test_cancelledStaysWithPillEnabled`; `test_failedShowsMessage`; `test_secondTapWhileRequestingIsIgnored`; `test_staleOutcomeAfterBackIsDiscarded`; `test_restoreEntitledAdvances_notEntitledStays_failedShowsMessage`; seeded bridge contract per `-titheSeedPaywall`/`-titheSeedPaywallOutcome`; seed parse tests.
- [ ] **Step 2: Implement.** Model mirrors `RedesignLinkFlowModel`'s guards (in-flight, stale-step). Screen gains `isPrimaryEnabled` (default true; `ConvergencePinTests` unchanged).
- [ ] **Step 3: Captures.** Fixture (`-titheScreen paywall`) vs seeded (`-titheSeedOnboarding paywall -titheSeedMethod future -titheSeedPaywall ready`): `cmp` byte-identical; compare.mjs recorded against 2.38%.
- [ ] **Step 4: Mutants.** (a) remove the once-only guard kills `test_subscribedAdvancesOnce…`; (b) drop `isRequesting = true` kills `test_secondTapWhileRequesting…`; (c) make `.entitled` advance on a back arrival kills `test_prepareEntitledOnBackArrival…`. Commit `feat(redesign): paywall flow over a bridge with the seeded conformer; pill disabled in flight (plan 3 Task 1)`.

### Task 2: Live paywall bridge, staged as a proposal (money path; founder converts)

**Files (throwaway branch `proposal/paywall-live-bridge` only):** create `Integration/PaywallLiveBridge.swift`; modify container `.paywall` (renders the flow on every launch over the live bridge; the DEBUG seeded branch stays for captures); tests `PaywallLiveBridgeTests.swift` (outcome mapping over an injected purchase closure, no StoreKit network). Lane: `.planning/proposals/2026-09-12-paywall-live-bridge.md` and `.patch`.

- [ ] **Step 1:** `PaywallLiveBridge(service: SubscriptionService)`: `prepare` = `#if DEBUG` forward bypass (`Screen13_Paywall.swift:81-86` verbatim) then `setup()`/`refreshSubscriptionStatus()` (`:87-97`) then `.entitled` iff `isSubscribed && forwardArrival` (`:98-113`) else `.ready(productsAvailable: !products.isEmpty)`; `purchase` = product lookup by `plan.productID`, `service.purchase(product)` outcome mapped case-for-case (`:336-362`, pending message verbatim), thrown error to `.failed(service.purchaseError ?? error.localizedDescription)`; `restore` = `service.restore()` then `.entitled` iff `isSubscribed`, `.failed(purchaseError)` when set, else `.notEntitled` (`:238-256`). Entitlement change: the flow observes `service.isSubscribed` and calls `entitlementChanged` (`:129-133`).
- [ ] **Step 2:** patch = `git diff redesign-2026-09..<head> -- Tithe Tithe.xcodeproj TitheTests`; `git apply --check` clean from the lane; doc lists what moves, what changes, the review, and the one-commit apply. Commit on the lane: `docs(proposals): live paywall bridge over SubscriptionService, staged for founder conversion (plan 3 Task 2)`.

### Task 3: Starting schedule, hybrid

**Files:** modify `StartingScheduleFlowView.swift` (`onDraft`), create `Integration/RedesignScheduleRowMapping.swift`, `Integration/RedesignStartingScheduleFlowModel.swift`, `Integration/RedesignStartingScheduleFlow.swift`; modify container `.startingSchedule`, `OnboardingSeed.swift`, `RedesignOnboardingContainerPinTests` (`wiredCases`); tests `RedesignScheduleRowMappingTests.swift`, `RedesignStartingScheduleFlowModelTests.swift`, `OnboardingSeedTests` (+).

**Interfaces.** `struct ScheduleWriter { var write: ([StartingScheduleBlock]) -> Void }`; the container supplies the shipped `acceptAll` body (`:207-226`) over its `modelContext` and `scheduleService`, plus `TitheHaptics.commit()`. `enum StartingScheduleStep { case intake, reveal }`. `struct StartingScheduleFlowState: Equatable { var step; var answers: IntakeAnswers?; var draft: [StartingScheduleBlock]; var rows: [RedesignScheduleRow] }`. `RedesignStartingScheduleFlowModel(initial:writer:setEarliestHour:onComplete:)` with `receiveDraft(answers:blocks:)`, `accept()`, `startFromNothing()`, `back()`. `RedesignStartingScheduleFlow(writer:setEarliestHour:onComplete:)` renders `StartingScheduleFlowView(onSuede: true, onFinish: onComplete, onDraft: model.receiveDraft)` on `.intake` and `StartingScheduleScreen(rows:primaryAction:secondaryAction:backAction:)` on `.reveal`. `RedesignScheduleRowMapping.rows(answers:blocks:)`, `coverageLabel(days:)`, `timeRange(startHour:startMinute:durationMinutes:)`, all pure.

- [ ] **Step 1: Failing tests.** Mapping: `test_weekdayDraftGroupsFiveBlocksIntoOneRow`, `test_twoBlockAmountYieldsTwoRowsInSlotOrder`, `test_coverageLabelsDailyMonFriSatSunAndFallback`, `test_timeRangeSharesMeridiemAndSplitsAcrossNoon` (8:00+30 → "8:00–8:30 AM"; 11:30+90 → "11:30 AM–1:00 PM"; 20:00+45 → "8:00–8:45 PM"), `test_emptyDraftYieldsNoRows`. Model: `test_receiveDraftMovesToRevealWithRows`, `test_acceptWritesBlocksSetsEarliestHourThenAdvances` (recorder order), `test_startFromNothingWritesNothingSetsNilThenAdvances`, `test_backFromRevealReturnsToIntake`. Hook: `test_shippedViewCallSiteDoesNotSetOnDraft` (source scan of `OnboardingContainerView.swift`). Seeds: parse tests.
- [ ] **Step 2: Implement.** Seeded route: `-titheSeedSchedule reveal -titheSeedScheduleRows spec` renders `RedesignScheduleRow.draft`; `-titheSeedScheduleAnswers morning,coupleBlocks,weekdays` builds a real draft through `StartingScheduleBuilder.build` with an `AuditSignal` from the seeded state.
- [ ] **Step 3: Captures.** Fixture vs seeded (spec rows): `cmp` byte-identical; `startingSchedule-live.png` from the seeded answers beside it, labelled. Live walk on the simulator: intake, Build it, reveal rows, Looks right, App Group keys and `FocusSchedule` count read back; a second walk with Start from nothing (no rows written).
- [ ] **Step 4: Mutants.** (a) skip the `setEarliestHour` call kills the accept test; (b) group by day instead of slot kills the grouping test; (c) always print both meridiems kills the time-range test. Commit `feat(redesign): starting schedule hybrid, shipped intake handing its draft to the reveal node; accept writes, hour handoff (plan 3 Task 3)`.

### Task 4: Celebration

**Files:** create `Integration/RedesignCelebrationMapping.swift`; modify container `.celebration`, `OnboardingSeed.swift`, `RedesignOnboardingContainerPinTests` (`wiredCases`); tests `RedesignCelebrationMappingTests.swift`, `OnboardingSeedTests` (+).

- [ ] **Step 1: Failing tests.** `test_displayHourMapsMidnightNoonAndAfternoon` (0→12, 7→7, 12→12, 18→6, 23→11, nil→nil).
- [ ] **Step 2: Implement.** Container: `CelebrationScreen(startHour: RedesignCelebrationMapping.displayHour(from24: state.startingScheduleEarliestHour), primaryAction: { state.completeOnboarding() }).onAppear { fire the success haptic once }`. Seed `-titheSeedCelebrationHour 7` sets `state.startingScheduleEarliestHour` in `OnboardingSeed.apply` when the seeded screen is `.celebration`.
- [ ] **Step 3: Captures.** Fixture vs seeded (`-titheSeedOnboarding celebration -titheSeedCelebrationHour 7`): `cmp` byte-identical; compare.mjs against 1.33% (photo gate).
- [ ] **Step 4: Mutant.** Hardcode 7 in the mapping kills the 18→6 assertion. Commit `feat(redesign): celebration wired to the accepted draft's earliest hour; Enter Tithe completes onboarding (plan 3 Task 4)`.

### Task 5: Suite, floor, report, register

**Files:** `scripts/ship-check.sh`, `scripts/ship-check-history.md`, create `.planning/redesign/part2-plan3-report.md`, modify `.planning/FOUNDER-OPEN-DECISIONS.md` (FD-28 intake source, FD-29 restore control, FD-30 store-unreachable state; all Open), `.planning/redesign/must-fix-before-c7.md` (item 8: intake in shipped chrome; item 9: paywall live bridge pending conversion), `.planning/STATUS.md`, `.planning/.continue-here.md`, `.planning/redesign/progress.md`.

- [ ] **Step 1:** full suite, floor to the exact total, history line, `chore(gate):` commit; ship check exit 0.
- [ ] **Step 2:** report: outcome; three-node table (node, route, seeded args, cmp, compare.mjs %, G17 %, pass/fail); the live-route capture beside its fixture with the difference labelled; live walks; Gap Audit disposition G1 to G17; rulings C1 to C6; commits; carried items with owners. Commit `docs(redesign): Part 2 plan 3 report (Convergence); register FD-28 to FD-30; status`.

---

## Self-review

**Gap coverage.** G1, G2, G3, G6 → T1 (and T2 for the live route). G4 → T1 (pill) + FD-30. G5 → FD-29. G7 carried (designer). G8 → C2, T3, FD-28. G9, G10, G11, G12 → T3. G13, G14 → T4. G15 needs nothing. G16 → T1, T3, T4. G17 recorded.

**Placeholder scan.** Every task names its files, interfaces, tests, mutants, and commit. Task 2's bridge copies the shipped handler's outcome handling line for line; nothing invented.

**Type consistency.** `PaywallBridge`, `PaywallEntry`, `PaywallPurchaseOutcome`, `PaywallRestoreOutcome`, `PaywallFlowState`, `RedesignPaywallFlowModel`, `RedesignPaywallFlow`, `SeededPaywallBridge`, `PaywallLiveBridge`, `ScheduleWriter`, `StartingScheduleStep`, `StartingScheduleFlowState`, `RedesignStartingScheduleFlowModel`, `RedesignStartingScheduleFlow`, `RedesignScheduleRowMapping`, `RedesignCelebrationMapping` are named identically across tasks and the file table.

**Founder items surfaced with this plan.** FD-28 (intake: keep the shipped quiz under the flag, or derive from the audit; plus the duplicate row label on two-block amounts and the PROPOSED "Sat–Sun"), FD-29 (restore control), FD-30 (store-unreachable state), the Task 2 conversion (can travel with the link bridge), G7 (post-onboarding hard paywall has no node), C6 device QA.
