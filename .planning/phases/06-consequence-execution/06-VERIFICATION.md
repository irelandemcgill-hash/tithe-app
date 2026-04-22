---
phase: 06-consequence-execution
verified: 2026-03-25T00:00:00Z
status: gaps_found
score: 16/17 must-haves verified
gaps:
  - truth: "Triggering consequence twice for same early exit does not create duplicate records"
    status: failed
    reason: "hasTriggeredForSession property exists and is reset in resetForNewSession(), but trigger() never reads it as a guard. A second call to trigger() for the same session will dispatch and append a duplicate ConsequenceRecord."
    artifacts:
      - path: "Tithe/Services/ConsequenceService.swift"
        issue: "trigger() method (lines 113-151) has no guard checking hasTriggeredForSession before dispatching. The dedup property is defined at lines 69-80 and cleared at line 320, but is never set on trigger entry nor checked."
    missing:
      - "Add guard at the start of trigger(): read hasTriggeredForSession and return early if already set for the current session"
      - "Set hasTriggeredForSession = sessionId (or a fixed sentinel UUID) at the start of trigger() after the guard passes"
      - "The session ID needs to be passed into trigger() or stored separately — current signature does not include a session ID parameter"
---

# Phase 6: Consequence Execution Verification Report

**Phase Goal:** Early exit from a focus session triggers the correct consequence flow (savings transfer, charity donation, or fitness goal prompt) matching the user's selected tithe method, and every triggered consequence is recorded.
**Verified:** 2026-03-25
**Status:** gaps_found — 1 gap
**Re-verification:** No — initial verification

---

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | ConsequenceService.trigger() dispatches to correct flow based on TitheMethod | VERIFIED | ConsequenceService.swift lines 130-151: switch on method routes .future → triggerSavings, .cause → triggerCharity, .wellbeing → onTriggerFitness closure |
| 2 | ConsequenceStore persists records to App Group and loads them back correctly | VERIFIED | ConsequenceStore.swift: append() loads existing array, appends, re-encodes; loadAll() decodes from key "tithe.consequence.records"; injectable UserDefaults for test isolation |
| 3 | Multiple consequence records accumulate without overwriting | VERIFIED | ConsequenceStore.append() loads existing array before appending — strictly additive. ConsequenceStoreTests covers 3-append accumulation case |
| 4 | HealthKitService can query steps today and exercise minutes today | VERIFIED | HealthKitService.swift: fetchStepsToday() (line 120), fetchExerciseMinutesToday() (line 145), both with DEBUG mock returns (4500, 22); hasFulfilledFitnessGoal() covers all 4 FitnessGoalType cases |
| 5 | Nil selectedMethod is handled defensively (records as .owed, does not crash) | VERIFIED | trigger() lines 114-128: guard let method = method else records .owed with .future fallback method and returns |
| 6 | A user who selected .future and exits early sees savings transfer confirmation (mock in sandbox) | VERIFIED | SavingsConsequenceService mock mode: 1s Task.sleep + returns true. ConsequenceService.triggerSavings() on success: appends .completed record, sets consequencePhase = .confirmed(.completed). TitheApp presents ConsequenceConfirmationView when isConsequenceConfirmed = true |
| 7 | A user who selected .future but has no linked bank account gets consequence recorded as .owed | VERIFIED | ConsequenceService.triggerSavings() service path (lines 186-199): LinkedAccountStore.load() == nil guard records .owed without calling initiateTransfer() |
| 8 | A user who selected .cause and exits early is taken to Every.org donation via SFSafariViewController | VERIFIED | ConsequenceService.triggerCharity() calls donationService.startDonation(). DonationService (pre-existing) handles Every.org Safari presentation. Deep link routing in TitheApp.handleDeepLink() directs tithe://donation-complete and tithe://donation-exit to ConsequenceService |
| 9 | Incomplete charity donation recorded as .owed in consequence ledger | VERIFIED | ConsequenceService.handleDonationExit() (lines 298-312): appends ConsequenceRecord with .owed outcome |
| 10 | Completed savings transfer recorded as .completed in consequence ledger | VERIFIED | ConsequenceService.triggerSavings() (lines 207-218): outcome = success ? .completed : .owed; record appended with that outcome |
| 11 | Branded confirmation card auto-dismisses to Dashboard after 3-4 seconds | VERIFIED | ConsequenceConfirmationView.swift: .onAppear Task.sleep(for: .seconds(3.5)) then dismiss(). Court Green background, Cream text, TitheTypography, dynamic icons and titles by outcome |
| 12 | Triggering consequence twice for same early exit does not create duplicate records | FAILED | hasTriggeredForSession property exists (lines 69-80) and is reset in resetForNewSession() (line 320), but trigger() never reads or sets it. No guard prevents a second trigger() call from dispatching and appending a duplicate record. |
| 13 | A user who selected .wellbeing and exits early enters fitness consequence state — shields remain up | VERIFIED | SessionService.confirmEarlyExit() (lines 213-238): .wellbeing branch does NOT clear ManagedSettingsStore, dispatches consequence, sets phase = .fitnessConsequenceActive |
| 14 | HealthKit is polled every 30 seconds to check fitness goal progress | VERIFIED | FitnessConsequenceService.startGoalPolling(): Timer.publish(every: 30, on: .main, in: .common).autoconnect(). simulatePollTick() test hook confirmed in tests |
| 15 | When fitness goal is met, shields are cleared and consequence recorded as .completed | VERIFIED | FitnessConsequenceService.handleGoalMet(): ManagedSettingsStore(named: .titheSession).clearAllSettings(), appends .completed record, fitnessState = .completed |
| 16 | When session timer expires before goal met, shields are cleared and consequence recorded as .expired | VERIFIED | FitnessConsequenceService.handleExpired(): appends .expired record. DeviceActivityMonitorExtension.intervalDidEnd owns shield clearing on expiry path |
| 17 | Fitness shield shows progress toward goal instead of "Take My Tithe" button | VERIFIED | ShieldConfigurationProvider: isFitness reads "tithe.session.titheMMethod", returns ShieldConfiguration with fitnessSubtitleText ("X / Y steps toward your goal") and secondaryButtonLabel: nil |

**Score: 16/17 truths verified**

---

## Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `Tithe/Models/ConsequenceRecord.swift` | ConsequenceRecord, ConsequenceOutcome, FitnessGoalType models | VERIFIED | All types present: ConsequenceRecord (Codable, Identifiable), ConsequenceOutcome (.completed/.owed/.expired/.pending), FitnessGoalType (.steps/.activeCalories/.exerciseMinutes/.specificWorkout), FitnessGoal struct |
| `Tithe/Services/ConsequenceStore.swift` | Append-only consequence persistence in App Group UserDefaults | VERIFIED | append(), loadAll(), clear() all implemented; injectable UserDefaults; key "tithe.consequence.records" |
| `Tithe/Services/ConsequenceService.swift` | Orchestrator that dispatches to savings/charity/fitness and records outcomes | VERIFIED (with gap) | Full dispatch logic present; ConsequencePhase enum; triggerSavings/triggerCharity/triggerFitness; handleDonationComplete/Exit; resetForNewSession. Dedup guard property defined but never checked in trigger() |
| `Tithe/Services/SavingsConsequenceService.swift` | Plaid sandbox transfer initiation (mock for v1) | VERIFIED | mock/live dual-mode; initiateTransfer(); TransferState enum; DEBUG defaults to .mock |
| `Tithe/Services/FitnessConsequenceService.swift` | HealthKit polling loop, goal tracking, timer expiry detection | VERIFIED | startGoalPolling(), stopPolling(), simulatePollTick(); handleGoalMet/handleExpired; writes App Group fitness keys |
| `Tithe/Views/ConsequenceConfirmationView.swift` | Branded confirmation card for savings and charity outcomes | VERIFIED | Court Green background, dynamic icon/title/detail by outcome, auto-dismiss 3.5s, manual Continue button |
| `Tithe/Models/SessionPhase.swift` | New fitness consequence phase states | VERIFIED | .fitnessConsequenceActive(scheduledEnd:), .fitnessConsequenceCompleted, .fitnessConsequenceExpired; isActive returns true for fitnessConsequenceActive; isTerminal covers both completed/expired |
| `ShieldConfigExtension/ShieldConfigurationProvider.swift` | Fitness-variant shield with progress display and no secondary button | VERIFIED | isFitness property reads App Group titheMethod; fitness branch: "Keep Moving" title, fitnessSubtitleText, secondaryButtonLabel: nil |
| `TitheTests/ConsequenceStoreTests.swift` | Unit tests for ConsequenceStore CRUD | VERIFIED | 7 tests with isolated UserDefaults suite |
| `TitheTests/ConsequenceServiceTests.swift` | Unit tests for dispatch routing and recording | VERIFIED | 9 tests covering all 3 method routes and nil fallback |
| `TitheTests/HealthKitServiceTests.swift` | Unit tests for HealthKit step/exercise mock data | VERIFIED | 9 tests |
| `TitheTests/FitnessConsequenceTests.swift` | Unit tests for fitness polling, goal met, and timer expiry paths | VERIFIED | 7 tests including testGoalMetStopsPolling, testScheduledEndExpiry, testProgressWrittenToAppGroup, testGoalMetRecordsConsequence, testExpiryRecordsConsequence |
| `backend/functions/index.js` | initiateTransfer Cloud Function endpoint | VERIFIED | exports.initiateTransfer at line 82; loads Plaid accessToken from Firestore, calls plaidClient.transferCreate(), returns { success, transferId } |

---

## Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| SessionService.swift | ConsequenceService.swift | capturedConsequenceService.trigger() in confirmEarlyExit() | WIRED | Lines 230-235 (.wellbeing path) and lines 252-258 (standard path) both fire trigger() in Task blocks |
| ConsequenceService.swift | SavingsConsequenceService.swift | savingsService.initiateTransfer() | WIRED | Line 205 in triggerSavings() service path; guarded behind LinkedAccountStore.load() check |
| ConsequenceService.swift | DonationService.swift | donationService.startDonation() | WIRED | Line 231 in triggerCharity() |
| TitheApp.swift | ConsequenceService.swift | @StateObject initialization and .environmentObject | WIRED | TitheApp.init() constructs ConsequenceService with all dependencies (lines 32-45); .environmentObject(consequenceService) at line 110 |
| FitnessConsequenceService.swift | HealthKitService.swift | healthKitService.hasFulfilledFitnessGoal() | WIRED | FitnessConsequenceService.performPollTick() line 145 calls hasFulfilledFitnessGoal(goal); protocol-based injection via HealthKitServiceProtocol |
| FitnessConsequenceService.swift | AppGroup.swift | AppGroup.defaults.set(fitnessGoalCurrent) | WIRED | FitnessConsequenceService.startGoalPolling() lines 89-91 write fitnessGoalCurrent/Target/Type; performPollTick() line 142 updates current on each tick |
| ShieldConfigurationProvider.swift | AppGroup.swift | Reads tithe.session.titheMMethod key | WIRED | isFitness property (line 31) reads "tithe.session.titheMMethod" directly from UserDefaults(suiteName:) |
| SessionService.swift | FitnessConsequenceService.swift | confirmEarlyExit routes .wellbeing to fitness consequence | WIRED (indirect) | SessionService.confirmEarlyExit() calls consequenceService.trigger(method: .wellbeing, ...) which calls onTriggerFitness closure wired in TitheApp.init() to fitnessConsequenceSvc.startGoalPolling() |
| TitheApp.swift | FitnessConsequenceService.swift | @StateObject injection and .environmentObject | WIRED | _fitnessConsequenceService = StateObject(wrappedValue: fitnessConsequenceSvc); .environmentObject(fitnessConsequenceService) at line 111; .onChange observer at lines 173-181 |

---

## Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| CONS-01 | 06-02 | Early exit triggers savings redirect flow (Plaid transfer initiation, sandbox for v1) | SATISFIED | SavingsConsequenceService mock mode + ConsequenceService.triggerSavings() + linked-account guard + ConsequenceConfirmationView |
| CONS-02 | 06-02 | Early exit triggers charity redirect flow (Every.org donation via Safari) | SATISFIED | ConsequenceService.triggerCharity() -> DonationService.startDonation() -> deep link callbacks -> handleDonationComplete/Exit() |
| CONS-03 | 06-03 | Early exit triggers fitness redirect flow (HealthKit goal prompt) | SATISFIED | FitnessConsequenceService polling + shields-remain path in SessionService.confirmEarlyExit() + fitness shield variant |
| CONS-04 | 06-01 | Consequence type matches user's selected tithe method from onboarding | SATISFIED | ConsequenceService.trigger() reads TitheMethod from App Group key selectedMethod; switches on method; each branch records a ConsequenceRecord with the correct method field |
| CONS-05 | 06-01 | Every triggered consequence is recorded with date, type, amount, and outcome | SATISFIED | All trigger paths (savings/charity/fitness/nil) append ConsequenceRecord with id, triggeredAt, method, amountOrGoal, goalType?, outcome to ConsequenceStore |

No orphaned requirements: CONS-01 through CONS-05 are the only Phase 6 requirements in REQUIREMENTS.md traceability table. All five are claimed by plans and all five have implementation evidence.

---

## Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `Tithe/Services/ConsequenceService.swift` | 69-80, 320 | Incomplete guard: `hasTriggeredForSession` is defined and reset but never read or set in `trigger()` | Blocker | A second confirmEarlyExit() call (e.g. if a bug triggers it twice, or on rapid state transitions) will dispatch and append a second ConsequenceRecord with the same method and amount. The plan explicitly required dedup. |
| `Tithe/TitheApp.swift` | 86 | `// TODO: Handle Plaid OAuth redirect when live SDK is integrated` | Info | Plaid live OAuth not wired — expected for v1 sandbox-only. Not a blocker for phase goal. |

---

## Human Verification Required

### 1. Savings flow end-to-end in Simulator

**Test:** Start a session with .future method selected in onboarding. Tap the blocked app to trigger the shield. Tap "Take My Tithe", confirm early exit at Gate 2. Observe app behavior after confirmation.
**Expected:** ConsequenceConfirmationView appears with Court Green background and "Transfer initiated" / checkmark. View auto-dismisses to Dashboard after ~3.5 seconds. ConsequenceStore has a new record.
**Why human:** Mock transfer path (1s sleep) and UI presentation require running the app. The `isConsequenceConfirmed` computed property in TitheApp triggers the fullScreenCover — need to confirm it fires at the right moment in the session flow.

### 2. Charity flow — deep link callback routing

**Test:** Start a session with .cause method. Exit early. Confirm at Gate 2. Observe SFSafariViewController opening. Exit Safari without donating (simulating tithe://donation-exit).
**Expected:** ConsequenceConfirmationView shows "Noted" / clock icon. ConsequenceRecord has .owed outcome.
**Why human:** Deep link routing from Safari back to the app requires device/simulator testing. The routing logic in handleDeepLink() checks consequencePhase == .awaitingDonation — need to verify the timing of phase state when the deep link fires.

### 3. Fitness shield variant display

**Test:** Start a session with .wellbeing method. While session is active, open a blocked app. Observe the shield screen.
**Expected:** Shield shows "Keep Moving" title, progress text like "0 / 3000 steps toward your goal", and NO "Take My Tithe" secondary button.
**Why human:** ShieldConfigExtension renders in a separate process — can only be verified visually on device/simulator with an active session.

### 4. Fitness consequence flow completion

**Test:** Start a session with .wellbeing method. Trigger early exit. Verify shields remain. Wait for mock HealthKit to report goal met (in DEBUG, stepsToday = 4500 — set goal below 4500 via stepsBenchmark).
**Expected:** App Group fitnessGoalCurrent updates; when hasFulfilledFitnessGoal returns true, shields clear and ConsequenceConfirmationView or fitness-complete state appears.
**Why human:** FitnessConsequenceService's 30-second polling timer makes this difficult to trigger deterministically outside of unit tests. Requires either waiting 30 seconds with a low benchmark or direct test hook invocation.

---

## Gaps Summary

One gap blocks full goal achievement: the duplicate trigger dedup guard is a stub. The `hasTriggeredForSession` computed property exists in ConsequenceService (backed by AppGroup.defaults) and is correctly cleared in `resetForNewSession()`, but `trigger()` never reads it to short-circuit and never writes it on first trigger. This means rapid double-invocations of `confirmEarlyExit()` (which fires `trigger()` in an unguarded Task block) would result in two ConsequenceRecords for the same exit event.

The fix is small: add a guard at the top of `trigger()` to read `hasTriggeredForSession` and return early if non-nil, then set it to a UUID immediately after the guard passes. Since `trigger()` accepts no session ID parameter, the dedup should use a fixed sentinel UUID (e.g., a UUID generated once per trigger call and compared against the stored value, or simply treat any non-nil stored value as "already triggered"). Alternatively, the session UUID from the FocusSession created in `confirmEarlyExit()` could be threaded through as an additional parameter.

All 15 other truths are fully verified. CONS-01 through CONS-05 all have implementation evidence. 131 tests pass per the Plan 03 summary.

---

_Verified: 2026-03-25_
_Verifier: Claude (gsd-verifier)_
