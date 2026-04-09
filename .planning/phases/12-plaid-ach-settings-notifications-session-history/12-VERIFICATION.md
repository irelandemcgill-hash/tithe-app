---
phase: 12-plaid-ach-settings-notifications-session-history
verified: 2026-04-09T17:00:00Z
status: gaps_found
score: 11/13 truths verified
re_verification: false
gaps:
  - truth: "The transfer request includes the real Firebase UID (not temp-user-id) — in ALL call sites"
    status: partial
    reason: "ConsequenceService and SessionService correctly inject real UID via Auth.auth().currentUser?.uid. However BankConnectionService.swift still hardcodes 'temp-user-id' at lines 141 and 173 for createLinkToken and exchangePublicToken calls. These are a different code path (Plaid setup, not consequence triggering), but the hardcoded string remains in the codebase."
    artifacts:
      - path: "Tithe/Services/BankConnectionService.swift"
        issue: "Lines 141 and 173 still pass 'temp-user-id' literal to backend for createLinkToken and exchangePublicToken"
    missing:
      - "Replace 'temp-user-id' in BankConnectionService with Auth.auth().currentUser?.uid ?? 'unknown' at both call sites"
  - truth: "SavingsConsequenceServiceTests provides substantive test coverage for SETT-03 ACH transfer"
    status: failed
    reason: "Both test methods in SavingsConsequenceServiceTests.swift are empty stubs with only comments. Plan 00 created stubs intentionally, but Plan 01 was supposed to fill them. The test file was never updated beyond the stub state."
    artifacts:
      - path: "TitheTests/SavingsConsequenceServiceTests.swift"
        issue: "testInitiateTransferSignatureAcceptsSessionIdAndAuthorizationText and testTransferFailureReturnsFailedState both have empty bodies — compile and pass vacuously, provide no coverage"
    missing:
      - "Implement testInitiateTransferSignatureAcceptsSessionIdAndAuthorizationText: instantiate SavingsConsequenceService(mode: .mock), call initiateTransfer with sessionId + authorizationText, assert transferState is .completed"
      - "Implement testTransferFailureReturnsFailedState: use a mock that simulates network failure, assert transferState becomes .failed(error:)"
---

# Phase 12: Plaid ACH + Settings + Notifications + Session History — Verification Report

**Phase Goal:** Savings redirects trigger a real ACH transfer via Cloud Function with NACHA-compliant authorization; the Settings screen is complete; all notification types are implemented; users can view paginated session history

**Verified:** 2026-04-09
**Status:** gaps_found
**Re-verification:** No — initial verification

---

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | Cloud Function fires on savings redirect with NACHA fields | VERIFIED | `backend/functions/index.js` lines 90-155: destructures `sessionId` + `authorizationText` from `req.body`, writes Firestore `users/{userId}/transfers/{transferId}` with all NACHA fields |
| 2 | Transfer request includes real Firebase UID (ConsequenceService path) | VERIFIED | `SessionService.swift` lines 230 and 254: `Auth.auth().currentUser?.uid ?? "unknown"` passed to `trigger(userId:)`. `ConsequenceService.triggerSavings` propagates it to `initiateTransfer` |
| 3 | Transfer request includes real Firebase UID (ALL call sites) | PARTIAL | `BankConnectionService.swift` lines 141, 173 still pass literal `"temp-user-id"` for token operations — outside the consequence path but still a gap |
| 4 | SavingsConsequenceService sends sessionId + authorizationText in POST body | VERIFIED | `SavingsConsequenceService.swift` line 88-93: `body` dict explicitly includes `"sessionId": sessionId` and `"authorizationText": authorizationText` |
| 5 | POA acknowledgment sheet appears before Plaid Link opens | VERIFIED | `Screen5_MethodSetup.swift` line 64: `.sheet(isPresented: $showPOAAcknowledgment) { poaAcknowledgmentSheet }`, line 264: "Connect Your Bank" button sets `showPOAAcknowledgment = true` before Plaid Link |
| 6 | POA stored to Firestore and UserDefaults on Accept | VERIFIED | `storePOAAuthorization(amount:)` at line 383: writes to `UserDefaults.standard` key `"tithe.poa.authorizationText"` and to Firestore `users/{uid}/poaAuthorization/current` |
| 7 | Ledger shows ACH transfer status for savings consequences | VERIFIED | `LedgerView.swift` lines 144-150: guards on `record.method == .future` and non-nil `transferStatus`, displays "ACH: [status]" pill with `achStatusColor` |
| 8 | User can navigate to Session History from Settings | VERIFIED | `SettingsView.swift` line 278: `NavigationLink(destination: SessionHistoryView())` with label "Session History" inside `sessionSection` |
| 9 | SessionHistoryView loads paginated sessions via FetchDescriptor | VERIFIED | `SessionHistoryView.swift` lines 327-332: `FetchDescriptor<SchemaV2.FocusSession>` with `fetchLimit = pageSize` (25) and `fetchOffset = page * pageSize` |
| 10 | Sessions grouped by Today/Yesterday/This Week/Earlier | VERIFIED | `SessionHistoryView.groupByDate()` at line 359 implements the four-bucket grouping using calendar date comparisons |
| 11 | Summary banner shows session stats | VERIFIED | `loadStats()` at line 311 loads from `SessionStore`; `summaryBanner` renders a 2x2 grid with total sessions, hours, completion rate, streak |
| 12 | All three new notification types implemented | VERIFIED | `NotificationService.swift`: `scheduleScheduleReminder` (line 383), `scheduleCalendarAlert` (line 429), `scheduleWeeklySummary` (line 451) — all present and substantive |
| 13 | Per-category notification toggles replace master toggle in Settings | VERIFIED | `SettingsView.swift` lines 19-22: four `@AppStorage` properties. `sessionSection` lines 249-269: four `notifToggleRow` calls for Reminders/Streaks/Summaries/Subscription. No master toggle bound to `isAuthorized` present |
| 14 | SavingsConsequenceServiceTests provides substantive ACH test coverage | FAILED | Both test methods are empty stubs (lines 17-24 in `TitheTests/SavingsConsequenceServiceTests.swift`) — tests pass vacuously, provide zero coverage |

**Score:** 11/13 truths verified (1 partial, 1 failed)

---

## Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `backend/functions/index.js` | initiateTransfer with sessionId, authorizationText, Firestore write | VERIFIED | Contains `authorizationText` destructuring and Firestore `.set()` with all NACHA fields |
| `Tithe/Services/SavingsConsequenceService.swift` | Extended initiateTransfer with sessionId + authorizationText | VERIFIED | Contains `sessionId` and `authorizationText` in both signature and POST body |
| `Tithe/Services/ConsequenceService.swift` | Real userId injection, sessionId propagation | VERIFIED | Contains `authService`-equivalent pattern — userId accepted as param, no `temp-user-id` in this file |
| `Tithe/Screens/Screen5_MethodSetup.swift` | POA acknowledgment sheet before Plaid Link | VERIFIED | Contains `showPOAAcknowledgment` state, `poaAcknowledgmentSheet`, `storePOAAuthorization` |
| `Tithe/Screens/LedgerView.swift` | ACH transfer status badges | VERIFIED | Contains `transferStatus` display logic with `.future` method guard |
| `Tithe/Models/ConsequenceRecord.swift` | Optional transferId/transferStatus with backward-compatible decoding | VERIFIED | Both optional fields present; custom `init(from:)` uses `decodeIfPresent` |
| `Tithe/Models/SchemaV2.swift` | FocusSession @Model class | VERIFIED | `@Model final class FocusSession` with all required fields + convenience init |
| `Tithe/Models/TitheMigrationPlan.swift` | SchemaV2 in schemas + lightweight V1→V2 stage | VERIFIED | `[SchemaV1.self, SchemaV2.self]` and `MigrationStage.lightweight(fromVersion: SchemaV1.self, toVersion: SchemaV2.self)` |
| `Tithe/Screens/SessionHistoryView.swift` | Paginated history with date grouping and summary banner | VERIFIED | Full implementation with `FetchDescriptor`, `groupByDate`, summary banner, tap-to-expand |
| `Tithe/Services/SwiftDataMigrationService.swift` | FocusSession migration with sentinel guard | VERIFIED | `migrateFocusSessionsIfNeeded` with sentinel key `tithe.migration.v2_focussessions` |
| `Tithe/Services/NotificationService.swift` | Schedule reminders, calendar alerts, weekly summary, category guards | VERIFIED | All three new methods present; all existing scheduled methods have category guards at top |
| `Tithe/Screens/SettingsView.swift` | Per-category notification toggles, Session History nav link | VERIFIED | `notifRemindersEnabled` @AppStorage present; four toggle rows; SessionHistoryView NavigationLink |
| `TitheTests/SavingsConsequenceServiceTests.swift` | Substantive SETT-03 test coverage | STUB | Both test methods are empty — tests pass with no assertions |

---

## Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `ConsequenceService.swift` | `SavingsConsequenceService.swift` | `initiateTransfer(userId:amount:sessionId:authorizationText:)` | WIRED | Line 215: call passes all four params including `sessionId` from AppGroup and `authorizationText` from UserDefaults |
| `SavingsConsequenceService.swift` | `backend/functions/index.js` | POST body with sessionId + authorizationText | WIRED | Lines 88-93: body dict explicitly contains both fields |
| `Screen5_MethodSetup.swift` | Firestore `users/{uid}/poaAuthorization` | POA acknowledgment stored after Accept | WIRED | Lines 392-401: `db.collection("users").document(uid).collection("poaAuthorization")...setData([...])` |
| `LedgerView.swift` | `ConsequenceRecord.swift` | `transferStatus` field display | WIRED | Line 144: `record.transferStatus` accessed; `achStatusColor` extension used for pill color |
| `SessionHistoryView.swift` | `SchemaV2.swift` | `FetchDescriptor<SchemaV2.FocusSession>` | WIRED | Line 327: `FetchDescriptor<SchemaV2.FocusSession>` with fetchLimit + fetchOffset |
| `SettingsView.swift` | `SessionHistoryView.swift` | NavigationLink in sessionSection | WIRED | Line 278-280: `NavigationLink(destination: SessionHistoryView())` with label "Session History" |
| `TitheApp.swift` | `SwiftDataMigrationService.swift` | `migrateFocusSessionsIfNeeded` on app launch | WIRED | Lines 219-221: called in `.onAppear` after `migrateIfNeeded` |
| `NotificationService.swift` | `UserDefaults.standard` | Category preference bool guard at top of each method | WIRED | `scheduleDailyFocusReminder` line 121, `scheduleStreakNudge` line 147, `scheduleReengagement` line 211, `scheduleTrialUpsellNotifications` line 271, `schedulePostTrialNotifications` line 324 all have guards |
| `SettingsView.swift` | `NotificationService.swift` | `@AppStorage` keys matching `NotificationPreferenceKeys` | WIRED | SettingsView uses `"tithe.notif.remindersEnabled"` etc. matching the enum values in `NotificationPreferenceKeys` |
| `ScheduleService.swift` | `NotificationService.swift` | `scheduleScheduleReminder` called from `register()` | WIRED | Line 89: `NotificationService.shared.scheduleScheduleReminder(...)` in `register()`; line 114: `cancelScheduleReminder` in `unregister()` |
| `TitheApp.swift` | `NotificationService.swift` | `refreshScheduledNotifications()` on foreground | WIRED | Line 241: called inside `.onChange(of: scenePhase)` when phase is `.active` |

---

## Requirements Coverage

| Requirement | Source Plans | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| SETT-03 | 12-00, 12-01 | Plaid ACH Transfer Cloud Function fires on savings redirect confirmation | SATISFIED | Cloud Function accepts sessionId + authorizationText, writes Firestore record; SavingsConsequenceService sends both fields; real UID injected in consequence path |
| SETT-01 | 12-02, 12-03 | Settings includes schedule management, session history, category notification toggles | SATISFIED | Session History NavigationLink in sessionSection; four per-category notification toggles replacing master toggle |
| SETT-02 | 12-03 | Full notification implementation including all session types | SATISFIED | Three new types added (scheduleScheduleReminder, scheduleCalendarAlert, scheduleWeeklySummary); all existing methods have category guards |
| DATA-04 | 12-00, 12-02 | User can view paginated session history with per-session details | SATISFIED | SessionHistoryView with FetchDescriptor pagination (pageSize=25), date grouping, summary banner, tap-to-expand rows |

All four requirement IDs declared across plans are accounted for. No orphaned requirements found.

---

## Anti-Patterns Found

| File | Lines | Pattern | Severity | Impact |
|------|-------|---------|----------|--------|
| `TitheTests/SavingsConsequenceServiceTests.swift` | 17-24 | Empty test bodies — pass vacuously | Warning | SETT-03 test coverage is asserted but not delivered; no regression protection for ACH transfer signature |
| `TitheTests/SettingsViewTests.swift` | 25-27 | `testCategoryTogglesReplacesMasterToggle` is a stub | Info | Minor — the NavigationLink test at line 17 is substantive; the toggle test is vacuous but less critical |
| `Tithe/Services/BankConnectionService.swift` | 141, 173 | `"temp-user-id"` hardcoded for createLinkToken + exchangePublicToken | Warning | Plaid Items are stored in Firestore under the wrong userId; affects any user whose UID differs from this literal |

---

## Human Verification Required

### 1. POA Sheet Triggers Before Plaid Link (Not After)

**Test:** In the onboarding flow with .future method selected, tap "Connect Your Bank". Verify the Authorization sheet appears before the Plaid Link SDK opens. Tap Accept and confirm Plaid Link then opens.
**Expected:** The POA sheet is a gate — Plaid Link must not open until Accept is tapped.
**Why human:** The modal sequencing (`showPOAAcknowledgment = true` → Accept → `bankService.fetchLinkToken()` → `bankService.linkState == .ready` → `showPlaidLink = true`) requires runtime observation to confirm ordering is correct and no race condition exists.

### 2. ACH Transfer Status Badge Renders in Ledger

**Test:** Trigger an early exit on a savings-method session. Navigate to Tithe History (LedgerView). Confirm the latest row shows the "ACH: Pending" badge.
**Expected:** A colored pill reading "ACH: Pending" appears next to the outcome badge for the .future method row.
**Why human:** LedgerView loads records on `.onAppear`; badge rendering requires actual `ConsequenceRecord` with non-nil `transferStatus` to have been written to the store.

### 3. Session History Empty State and Load More

**Test:** Navigate to Settings > Session History on a fresh install (no sessions). Verify empty state message appears. On a device with sessions, scroll to bottom and confirm "Load More" button appears when more than 25 sessions exist.
**Expected:** Empty state message: "No sessions yet. Start your first focus session from the Dashboard." Load More button appears when `hasMore == true`.
**Why human:** Requires a device with known session counts to validate pagination boundary behavior.

### 4. Weekly Summary Notification Fires on Sunday 7pm

**Test:** Temporarily modify the Sunday/7pm trigger to fire in 30 seconds, verify the notification arrives.
**Expected:** "Your Week in Focus" notification with identity-framed copy arrives.
**Why human:** Calendar-based UNNotificationTriggers cannot be validated programmatically without modifying the trigger date or using a test scheduler.

---

## Gaps Summary

Two gaps block full goal achievement:

**Gap 1 (Warning): `BankConnectionService` still hardcodes `"temp-user-id"`**

The consequence path (SessionService → ConsequenceService → SavingsConsequenceService) correctly uses the real Firebase UID. However, `BankConnectionService.swift` at lines 141 and 173 passes `"temp-user-id"` to the backend for `createLinkToken` and `exchangePublicToken`. This means Plaid Items (access tokens, account IDs) are stored in Firestore under `users/temp-user-id/plaidItems` rather than the real UID's subcollection. When `initiateTransfer` later queries `users/{realUID}/plaidItems`, it finds nothing and returns `accessTokenNotFound`. This is a correctness bug in the Plaid account linking flow even though the consequence-triggering path itself is correct.

**Gap 2 (Warning): `SavingsConsequenceServiceTests` are empty stubs**

Plan 01's SUMMARY declares SETT-03 complete and cites the test files, but both test methods in `SavingsConsequenceServiceTests.swift` have empty bodies. They compile and pass vacuously. No actual assertions validate that the extended `initiateTransfer` signature accepts `sessionId` + `authorizationText`, or that transfer failure returns `.failed(error:)`. The core SETT-03 implementation is correct and wired, but the test coverage commitment is unfulfilled.

These two gaps are independent — the first is a runtime correctness issue affecting the Plaid linking flow; the second is a test quality issue. Neither blocks other phase 12 features.

---

_Verified: 2026-04-09_
_Verifier: Claude (gsd-verifier)_
