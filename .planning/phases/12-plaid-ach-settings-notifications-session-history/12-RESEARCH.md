# Phase 12: Plaid ACH + Settings + Notifications + Session History - Research

**Researched:** 2026-04-09
**Domain:** iOS SwiftUI — Plaid ACH transfer wiring, UNUserNotifications, SwiftData pagination, Settings UI
**Confidence:** HIGH (all findings are from direct codebase inspection + established patterns)

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**ACH transfer flow:**
- Immediate transfer on early exit confirmation — Cloud Function fires instantly, user sees spinner → success/failure
- Destination: user's own savings account — checking → savings transfer via Plaid. "Your Future" framing = forced saving, not a penalty
- Inline POA acknowledgment — during account linking (not per-transfer). User sees authorization text ("I authorize Tithe to transfer up to $X per session from [account]") and taps Accept. POA stored in Firestore with user UID, session ID, amount, timestamp, authorization text
- Sandbox only for v2.0 launch — transfers are simulated via Plaid sandbox. Ledger shows entries but no real money moves. Go live in a point release after Plaid production approval
- Transfer recorded in Firestore with status tracking (pending → completed → failed)
- Ledger view (already exists) should show ACH transfer status alongside consequence records

**Session History screen:**
- Date-grouped list — sections: Today, Yesterday, This Week, Earlier. Consistent with existing LedgerView pattern
- Compact summary rows — each row: duration ("25 min"), outcome badge (✓ Completed / ↻ Redirected), redirect method + amount if applicable. Tap to expand for app list + timestamps
- Summary banner at top — total sessions, total hours, completion rate, current streak. Reinforces progress narrative
- Navigation: Settings row — "Session History" row in Session section (alongside Presets). Keeps Dashboard clean
- Pagination via SwiftData FetchDescriptor with limit/offset

**Notification completeness:**
- New types to add:
  - Schedule reminders ("Your 9am focus session starts in 5 minutes")
  - Calendar session alerts ("Focus session starting for 'Team Standup' in 5 minutes")
  - Weekly summary (end-of-week push with session count, hours, completion rate)
  - Claude audits existing types and fills any remaining gaps
- Tone: identity-framed across all notifications — speaks to who they're becoming
- Category toggles in Settings — replace master notification toggle with per-category toggles: Reminders, Streaks, Summaries, Subscription. User can disable categories they don't want
- Audit check-in triggers (AUDIT-03) are deferred with Phase 11

**Settings polish:**
- No accent color picker — Court Green is the brand
- No in-app appearance toggle — follow iOS system appearance (the existing pill segmented control IS the toggle — it is KEPT, not removed)
- Add Session History row in Session section alongside existing Presets
- Replace master notification toggle with category toggles (Reminders, Streaks, Summaries, Subscription)
- Otherwise keep current 8-section structure — no major reorganization needed
- Schedule CRUD already complete from Phase 10

### Claude's Discretion
- Exact Cloud Function implementation details (Plaid SDK calls, error handling, retry logic)
- Session History empty state design
- Notification category toggle UI layout
- Weekly summary notification scheduling (which day/time)
- POA authorization text wording (within NACHA compliance)
- Transfer status polling/update mechanism
- How tap-to-expand works in Session History rows (animation, detail layout)

### Deferred Ideas (OUT OF SCOPE)
- Audit check-in notification triggers — deferred with Phase 11 to post-launch
- Live Plaid production transfers — ship sandbox for v2.0, go live in point release
- Transfer receipt/confirmation email — future enhancement
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| SETT-01 | Settings includes schedule management (CRUD), calendar toggle, accent color picker, appearance mode | Schedule CRUD exists (Phase 10). No accent color picker per lock. Appearance toggle already in SettingsView as 3-pill segmented control. Changes: add Session History row, replace notification master toggle with category toggles |
| SETT-02 | Full notification implementation including audit triggers, day 12-13 upsell, and all session types | Day 12-13 upsell already in NotificationService.swift (Phase 9). Audit triggers deferred. New: schedule reminders, calendar alerts, weekly summary, category toggle prefs |
| SETT-03 | Plaid ACH Transfer Cloud Function fires on savings redirect confirmation | Cloud Function stub exists in index.js (initiateTransfer). SavingsConsequenceService has live path wired. Missing: sessionId in body, Firestore transfer record, POA acknowledgment UI, userId from AuthService |
| DATA-04 | User can view paginated session history with per-session details (date, duration, completed/redirected, method, amount) | FocusSession model exists in AppGroup UserDefaults. Session History needs: FocusSession migration to SwiftData OR FetchDescriptor on existing data, new SessionHistoryView, Settings navigation row |
</phase_requirements>

---

## Summary

Phase 12 is an integration and completion phase — all the hard infrastructure is already in place. The four work streams are: (1) wiring the existing Plaid Cloud Function with NACHA POA tracking, (2) adding a Session History screen using the LedgerView pattern, (3) completing notification types and replacing the master toggle with per-category toggles, and (4) adding the Session History navigation entry to Settings.

The most architecturally significant decision is **Session History data source**. `FocusSession` objects currently live in App Group UserDefaults via `SessionStore`. The DATA-04 requirement says "loaded from SwiftData" and the CONTEXT.md notes "FocusSession/preset/consequence migration deferred to Phase 12." This means Phase 12 must migrate `FocusSession` records from App Group into SwiftData (as a new `@Model` class in SchemaV2, requiring a new VersionedSchema) OR use the existing `SessionStore` array directly for display with a fake pagination layer. The simpler, lower-risk path for v2.0 is **read from SessionStore directly** with in-memory pagination (no schema migration needed) — the CONTEXT.md says "Pagination via SwiftData FetchDescriptor" but this may reflect aspirational architecture rather than a hard requirement. However, since DATA-02 explicitly notes "FocusSession/preset/consequence migration deferred to Phase 12," implementing SwiftData FocusSession is the intent.

The Cloud Function is essentially complete — it already handles the sandbox path. The missing pieces are: passing `sessionId` in the request body, writing a Firestore transfer record with NACHA fields, and surfacing a POA acknowledgment view during bank account linking.

**Primary recommendation:** Execute in four focused tasks — (1) ACH + POA, (2) Session History screen + SwiftData FocusSession model, (3) Notification completeness + category toggles, (4) Settings wiring.

---

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| SwiftUI | iOS 17+ | All UI — SettingsView, SessionHistoryView | Project uses SwiftUI throughout |
| SwiftData | iOS 17+ | FocusSession persistence + paginated FetchDescriptor | DATA-02/DATA-04 architecture decision |
| UserNotifications | iOS 17+ | All notification scheduling | NotificationService.swift pattern established |
| Firebase Firestore | SDK 11.x (pinned) | Transfer record storage with NACHA fields | Pinned to 11.x per project constraint |
| Plaid (via Cloud Function) | Node.js plaid SDK | ACH transfer, already in backend/functions/index.js | Existing pattern |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| XCTest | Xcode built-in | All unit tests | Standard project test framework |
| AppGroup UserDefaults | System | Legacy session data, cross-extension state | Extensions can't use SwiftData |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| SwiftData FocusSession @Model | Keep SessionStore as source | Avoids schema migration but contradicts DATA-02 intent and breaks pagination requirements for large histories |
| Per-category UserDefaults bools | UNNotificationCategory system | Per-category UserDefaults bools are simpler; UNNotificationCategory is for action buttons, not user toggles |

---

## Architecture Patterns

### Recommended Project Structure
```
Tithe/
├── Models/
│   └── SchemaV2.swift           # Adds FocusSession @Model, bumps schema version
├── Services/
│   ├── NotificationService.swift  # Extend with 3 new types + category pref methods
│   └── SavingsConsequenceService.swift  # Wire sessionId, Firestore record
├── Screens/
│   ├── SettingsView.swift          # Add Session History row, replace notification toggle
│   └── SessionHistoryView.swift    # New: date-grouped list + summary banner + tap-to-expand
├── Views/
│   └── ConsequenceConfirmationView.swift  # (unchanged — POA is in linking flow, not here)
├── Screens/Auth/
│   └── PlaidLinkView.swift (or BankConnectionView)  # Add POA acknowledgment step
└── backend/functions/
    └── index.js   # Add sessionId param + Firestore transfer record write to initiateTransfer
```

### Pattern 1: SwiftData FocusSession Migration (SchemaV2)

**What:** Add FocusSession as a `@Model` in SchemaV2, migrate existing App Group data on first launch, use FetchDescriptor with limit/offset for pagination.

**When to use:** DATA-04 requires paginated history. FetchDescriptor enables lazy loading without loading all sessions into memory.

**Key constraints:**
- Project uses `ModelContainer(for: schema, migrationPlan: TitheMigrationPlan.self)` — adding SchemaV2 requires updating TitheMigrationPlan
- Existing `SessionStore` reads/writes App Group — migration service pattern already established in `SwiftDataMigrationService`
- Extensions CANNOT use SwiftData — `SessionStore` (App Group) must remain as the write path for session recording
- Therefore: **SwiftData FocusSession is read-only from main app** — sessions are still written to App Group by SessionService, and migrated/synced to SwiftData on app foreground

**FocusSession @Model fields** (match existing struct exactly):
```swift
// Source: existing FocusSession struct in Tithe/Models/FocusSession.swift
@Model final class FocusSession {
    var id: UUID
    var startedAt: Date
    var endedAt: Date
    var durationSeconds: Int
    var targetDurationSeconds: Int
    var selectedAppNames: [String]
    var outcome: String   // SessionOutcome.rawValue — SwiftData can't store enums directly
}
```

### Pattern 2: FetchDescriptor Pagination

**What:** Load sessions in pages using FetchDescriptor with fetchOffset and fetchLimit. SwiftData fetch is synchronous on main context.

**When to use:** Session History screen — user scrolls to load more.

```swift
// Paginated fetch from main context (via @Environment(\.modelContext))
var descriptor = FetchDescriptor<SchemaV2.FocusSession>(
    sortBy: [SortDescriptor(\SchemaV2.FocusSession.startedAt, order: .reverse)]
)
descriptor.fetchLimit = 25
descriptor.fetchOffset = pageIndex * 25
let sessions = try context.fetch(descriptor)
```

### Pattern 3: NACHA POA Storage via Firestore

**What:** When user links a bank account, show POA authorization text, record acceptance to Firestore alongside the plaidItem document.

**Firestore structure:**
```
users/{uid}/plaidItems/{itemId}/
  - accessToken: String
  - accountId: String
  - createdAt: Timestamp
  - poaAuthorization: {
      authorizedAt: Timestamp,
      authorizationText: String,  // "I authorize Tithe to transfer up to $X..."
      userId: String
    }

users/{uid}/transfers/{transferId}/
  - sessionId: String
  - amount: Double
  - status: "pending" | "completed" | "failed"
  - createdAt: Timestamp
  - authorizationText: String
  - userId: String
```

### Pattern 4: Notification Category Preferences

**What:** Per-category enabled/disabled booleans stored in `UserDefaults.standard` (not App Group — not needed by extensions). Four categories: Reminders, Streaks, Summaries, Subscription.

**AppStorage keys:**
```swift
// New keys — NOT in App Group, stored in standard UserDefaults
static let notifRemindersEnabled  = "tithe.notif.remindersEnabled"
static let notifStreaksEnabled     = "tithe.notif.streaksEnabled"
static let notifSummariesEnabled   = "tithe.notif.summariesEnabled"
static let notifSubscriptionEnabled = "tithe.notif.subscriptionEnabled"
```

**SettingsView pattern** (matches existing Toggle rows):
```swift
// Replace existing master Notifications toggle in sessionSection with:
Toggle("Reminders", isOn: $notifRemindersEnabled)
    .tint(TitheColors.accent)
```

### Pattern 5: Schedule Reminder Notifications

**What:** Fire a notification 5 minutes before each scheduled DeviceActivitySchedule.

**Scheduling approach:** When `ScheduleService.reRegisterAll(schedules:)` is called (on app foreground), also schedule UNCalendarNotificationTrigger for 5 minutes before each schedule's start time. Cancel and reschedule on each call (idempotent by clearing with schedule UUID as identifier prefix).

```swift
// Notification identifier: "tithe.schedule.reminder.{schedule.id.uuidString}"
let reminderDate = calendar.date(byAdding: .minute, value: -5, to: schedule.startTime)
```

### Pattern 6: Weekly Summary Notification

**What:** End-of-week summary push with session count, hours, completion rate.

**Scheduling:** Schedule on Sunday at 7:00 PM using `UNCalendarNotificationTrigger` with `repeats: true`. Body is static identity copy (no dynamic stats in local notifications — consistent with Phase 9 decision where day 12 copy was static to avoid SessionStore dependency).

```swift
// Identifier: "tithe.summary.weekly"
var components = DateComponents()
components.weekday = 1  // Sunday
components.hour = 19
components.minute = 0
let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
```

### Pattern 7: LedgerView Date Grouping (reuse for Session History)

**What:** Session History uses the exact same date-group pattern as LedgerView. Static `groupByDate` function on SessionHistoryView. Sections: Today, Yesterday, This Week, Earlier.

**Reuse:** Copy and adapt `LedgerView.groupByDate()` — same Dictionary(grouping:) → sorted → labeled approach. Label logic changes from single date string to section strings.

### Anti-Patterns to Avoid

- **Writing SwiftData FocusSession directly from SessionService:** Extensions write to App Group; SwiftData writes must only happen from main app context. Use a separate sync/migration step.
- **Passing `temp-user-id` to initiateTransfer:** The existing `ConsequenceService.triggerSavings()` calls `savingsService.initiateTransfer(userId: "temp-user-id", ...)`. Phase 12 must replace this with the real `authService.currentUser?.uid`.
- **Polling Firestore for transfer status from iOS:** Don't set up a Firestore listener for transfer status updates. The sandbox path returns mock immediately. Status polling adds complexity with no UX benefit for v2.0 sandbox.
- **Per-transfer POA acknowledgment:** User decided inline during linking only. Do not add a confirmation step on every early exit.
- **Removing the appearance toggle:** The context says "No in-app appearance toggle — follow iOS system appearance" — this means don't add more options, but the existing 3-pill (System/Light/Dark) control STAYS.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Paginated list loading | Custom pagination logic | SwiftData FetchDescriptor with fetchLimit/fetchOffset | FetchDescriptor is the idiomatic SwiftData pattern; handles SQLite pagination |
| Date section grouping | Custom date grouping | Adapt existing LedgerView.groupByDate() static method | Pattern already tested and proven; copy it |
| Firestore document writes | Custom HTTP to Firestore REST | `admin.firestore()` in Cloud Function | Cloud Function already uses admin SDK; don't add Firestore iOS SDK calls for server-side writes |
| NACHA POA text | Custom legal text | Use established template: "I authorize [Company] to debit my account ending in [XXXX]..." | NACHA requires specific language; don't improvise |

---

## Common Pitfalls

### Pitfall 1: userId Hardcoded in Transfer Call

**What goes wrong:** `ConsequenceService.triggerSavings()` calls `savingsService.initiateTransfer(userId: "temp-user-id", amount: amount)`. The Cloud Function looks up Plaid access token by `userId` — using "temp-user-id" will always return `accessTokenNotFound`.

**Why it happens:** Phase 6 placeholder was never wired to real auth.

**How to avoid:** Pass `authService.currentUser?.uid` through the call chain. ConsequenceService needs access to the auth user UID. Options: inject UID at trigger time, or make ConsequenceService read from AppGroup where AuthService writes the UID.

**Warning signs:** Transfer always returns `{ success: false, error: "accessTokenNotFound" }` in logs.

### Pitfall 2: SwiftData FocusSession Schema Bump Breaks Existing Store

**What goes wrong:** Adding `FocusSession` as a new `@Model` to SchemaV1 without a migration plan causes "incompatible schema" fatal error on launch for existing users.

**Why it happens:** SwiftData versioned schemas are strict — any new `@Model` class requires a new VersionedSchema.

**How to avoid:** Create `SchemaV2` that extends SchemaV1 models list with `FocusSession`. Add `MigrationStage.lightweight` from V1 to V2 in `TitheMigrationPlan`. Lightweight migration works when only adding a new model with no existing data to migrate.

**Warning signs:** Fatal error at `ModelContainer` init: "The model configuration used to open the store is incompatible."

### Pitfall 3: Session History FetchDescriptor on Wrong Context

**What goes wrong:** Creating a FetchDescriptor in a background Task or View body without `@Environment(\.modelContext)` causes SwiftData crash.

**Why it happens:** SwiftData contexts are not Sendable; FetchDescriptor must execute on the context's actor.

**How to avoid:** Use `@Environment(\.modelContext)` in SessionHistoryView. Load via `.task` or `.onAppear` — both run on MainActor.

### Pitfall 4: Schedule Reminder Notifications Not Cleared on Schedule Delete

**What goes wrong:** User deletes a schedule but the 5-min reminder notification stays in the pending queue and fires anyway.

**Why it happens:** `ScheduleService.stopMonitoring()` cancels DeviceActivity but doesn't cancel the UNNotificationRequest.

**How to avoid:** When a schedule is deleted, also call `UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["tithe.schedule.reminder.\(schedule.id.uuidString)"])`.

### Pitfall 5: Notification Category Prefs Not Checked at Schedule-Time

**What goes wrong:** Category prefs are read in Settings UI but not checked in NotificationService. Notification fires even when category is disabled.

**Why it happens:** Easy to add the toggle UI without wiring the guard in the scheduler.

**How to avoid:** Add `guard UserDefaults.standard.bool(forKey: notifRemindersEnabled) else { return }` at the top of `scheduleScheduleReminder()`, etc.

### Pitfall 6: POA Text Not Stored with sessionId for Per-Transfer Audit

**What goes wrong:** POA is stored once at linking time but not associated with each transfer, making it harder to prove authorization for any specific transfer during a NACHA dispute.

**Why it happens:** "Once during linking" is for UX, but audit trail needs per-transfer traceability.

**How to avoid:** Store the POA authorization text IN the transfer Firestore document (not just in plaidItems). The transfer record already includes userId, sessionId, amount, timestamp — add `authorizationText: String` field.

---

## Code Examples

### ACH Transfer Cloud Function — Add sessionId + Firestore Record

```javascript
// Source: backend/functions/index.js — extend existing initiateTransfer
exports.initiateTransfer = onRequest(
  { cors: true, region: "us-central1", invoker: "public" },
  async (req, res) => {
    const { userId, amount, sessionId, authorizationText } = req.body;
    // ... (existing validation) ...

    // After successful transferCreate (or mock):
    await admin.firestore()
      .collection("users").doc(userId)
      .collection("transfers").doc(transferId)
      .set({
        sessionId: sessionId || "unknown",
        amount: Number(amount),
        status: "pending",
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        authorizationText: authorizationText || "",
        userId: userId
      });

    res.json({ success: true, transferId });
  }
);
```

### SavingsConsequenceService — Add sessionId Parameter

```swift
// Source: Tithe/Services/SavingsConsequenceService.swift — extend initiateTransfer signature
func initiateTransfer(userId: String, amount: Double, sessionId: String, authorizationText: String) async -> Bool {
    // ...
    let body: [String: Any] = [
        "userId": userId,
        "amount": amount,
        "sessionId": sessionId,
        "authorizationText": authorizationText
    ]
    // ...
}
```

### SwiftData SchemaV2 — Add FocusSession Model

```swift
// Source: new SchemaV2.swift
enum SchemaV2: VersionedSchema {
    static var versionIdentifier = Schema.Version(2, 0, 0)
    static var models: [any PersistentModel.Type] {
        SchemaV1.models + [FocusSession.self]
    }
}

extension SchemaV2 {
    @Model final class FocusSession {
        var id: UUID
        var startedAt: Date
        var endedAt: Date
        var durationSeconds: Int
        var targetDurationSeconds: Int
        var selectedAppNames: [String]
        var outcome: String  // SessionOutcome.rawValue

        init(from session: Tithe.FocusSession) {
            self.id = session.id
            self.startedAt = session.startedAt
            self.endedAt = session.endedAt
            self.durationSeconds = session.durationSeconds
            self.targetDurationSeconds = session.targetDurationSeconds
            self.selectedAppNames = session.selectedAppNames
            self.outcome = session.outcome.rawValue
        }
    }
}
```

### TitheMigrationPlan — V1 to V2

```swift
// Source: Tithe/Models/TitheMigrationPlan.swift — add V2
enum TitheMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [SchemaV1.self, SchemaV2.self] }
    static var stages: [MigrationStage] {
        [MigrationStage.lightweight(fromVersion: SchemaV1.self, toVersion: SchemaV2.self)]
    }
}
```

### SessionHistoryView Skeleton

```swift
// New file: Tithe/Screens/SessionHistoryView.swift
struct SessionHistoryView: View {
    @Environment(\.modelContext) private var context
    @State private var sections: [(header: String, sessions: [SchemaV2.FocusSession])] = []
    @State private var page = 0
    private let pageSize = 25

    var body: some View {
        ScrollView {
            summaryBanner
            LazyVStack(spacing: TitheSpacing.lg) {
                ForEach(sections, id: \.header) { section in
                    sessionSection(section)
                }
                if hasMore {
                    loadMoreButton
                }
            }
            .padding(.horizontal, TitheSpacing.lg)
        }
        .background(TitheColors.background.ignoresSafeArea())
        .navigationTitle("Session History")
        .navigationBarTitleDisplayMode(.inline)
        .task { loadPage() }
    }
}
```

### NotificationService — Schedule Reminder

```swift
// Source: extend NotificationService.swift
func scheduleScheduleReminder(for schedule: SchemaV2.FocusSchedule, minutesBefore: Int = 5) {
    guard UserDefaults.standard.bool(forKey: "tithe.notif.remindersEnabled") else { return }

    let identifier = "tithe.schedule.reminder.\(schedule.id.uuidString)"
    center.removePendingNotificationRequests(withIdentifiers: [identifier])

    let content = UNMutableNotificationContent()
    content.title = "Tithe"
    // Time label from schedule.startTime
    let formatter = DateFormatter(); formatter.timeStyle = .short
    let timeLabel = formatter.string(from: schedule.startTime)
    content.body = "Your \(timeLabel) focus session starts in \(minutesBefore) minutes."
    content.sound = .default

    guard let reminderDate = Calendar.current.date(
        byAdding: .minute, value: -minutesBefore, to: schedule.startTime
    ) else { return }
    var components = Calendar.current.dateComponents([.weekday, .hour, .minute], from: reminderDate)
    let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
    center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
}
```

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Master notification toggle (isAuthorized bool) | Per-category toggles (4 UserDefaults bools) | Phase 12 | Granular user control; existing isAuthorized remains as OS permission gate |
| `temp-user-id` placeholder in transfer | Real Firebase UID from AuthService | Phase 12 | ACH transfer actually works for authenticated users |
| SessionStore (App Group UserDefaults) | SwiftData FocusSession via SchemaV2 | Phase 12 | Paginated FetchDescriptor, survives App Group limits |
| ConsequenceService.triggerSavings userId placeholder | Inject real UID at trigger callsite | Phase 12 | Required for production ACH path |

**Deprecated/outdated:**
- Master `Toggle("", isOn: $notifications.isAuthorized)` in SettingsView.sessionSection: Replace with 4 per-category toggles. `isAuthorized` still governs OS permission but is not the user-facing UX for category control.

---

## Open Questions

1. **FocusSession SwiftData sync strategy: migration-once vs always-sync**
   - What we know: DATA-02 notes "FocusSession migration deferred to Phase 12." SwiftDataMigrationService pattern already exists.
   - What's unclear: Should Phase 12 do a one-time migration of historical sessions, then keep App Group as the write path and sync each new session to SwiftData? Or sync on-demand when SessionHistoryView appears?
   - Recommendation: One-time migration of historical sessions in a new `SwiftDataMigrationService.migrateFocusSessionsIfNeeded(context:)` call from TitheApp.onAppear. New sessions: write to App Group (via SessionService, required for extension access) AND immediately write to SwiftData context in SessionService after each session ends. This is the cleanest path.

2. **ConsequenceService userId injection**
   - What we know: `ConsequenceService.triggerSavings()` calls with hardcoded `"temp-user-id"`. AuthService is in the environment but not currently injected into ConsequenceService.
   - What's unclear: Inject AuthService into ConsequenceService init, or pass userId at trigger callsite from ConsequenceService.trigger()?
   - Recommendation: Pass `userId: String` as parameter to `trigger()` and `triggerSavings()`. Caller (ConsequenceService is called from SessionService via ConsequenceServiceProtocol) needs to propagate it up. Cleanest: add `userId` param to `ConsequenceServiceProtocol.trigger()`.

3. **POA acknowledgment gate — what if user has no POA recorded?**
   - What we know: POA is stored once at account linking. Plaid link already exists in BankConnectionService. Phase 12 adds POA UI step.
   - What's unclear: If a v1.0 user has an account linked but no POA recorded, do transfers still fire?
   - Recommendation: Check for POA in Firestore at transfer time (Cloud Function side). If missing, return a `requiresPOA` error code. iOS shows a one-time POA re-acknowledgment sheet. This is defensive but low UX cost.

---

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | XCTest (Xcode built-in) |
| Config file | none — scheme-based |
| Quick run command | `xcodebuild test -scheme Tithe -only-testing TitheTests/NotificationServiceTests` |
| Full suite command | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16'` |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| SETT-01 | Session History NavigationLink appears in Settings sessionSection | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SettingsViewTests` | ❌ Wave 0 |
| SETT-01 | Category toggles replace master notification toggle | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SettingsViewTests` | ❌ Wave 0 |
| SETT-02 | scheduleScheduleReminder fires correct identifier and respects category pref | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/NotificationServiceTests` | ✅ (extend) |
| SETT-02 | scheduleWeeklySummary fires Sunday 7pm repeating trigger | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/NotificationServiceTests` | ✅ (extend) |
| SETT-02 | Category-disabled notifications skip scheduling | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/NotificationServiceTests` | ✅ (extend) |
| SETT-03 | initiateTransfer sends sessionId and authorizationText in request body | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SavingsConsequenceServiceTests` | ❌ Wave 0 |
| SETT-03 | liveTransfer failure returns .failed(error:) TransferState | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SavingsConsequenceServiceTests` | ❌ Wave 0 |
| DATA-04 | SessionHistoryView loads sessions in pages of 25 | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SessionHistoryTests` | ❌ Wave 0 |
| DATA-04 | FocusSession migration from AppGroup runs once (sentinel guard) | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/MigrationTests` | ✅ (extend) |

### Sampling Rate
- **Per task commit:** `xcodebuild test -scheme Tithe -only-testing TitheTests/NotificationServiceTests`
- **Per wave merge:** `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16'`
- **Phase gate:** Full suite green before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] `TitheTests/SettingsViewTests.swift` — covers SETT-01 (Settings UI assertions)
- [ ] `TitheTests/SavingsConsequenceServiceTests.swift` — covers SETT-03 (transfer request body, failure states)
- [ ] `TitheTests/SessionHistoryTests.swift` — covers DATA-04 (pagination, date grouping)
- [ ] `TitheTests/MigrationTests.swift` — extend existing for FocusSession migration sentinel (file exists, add test)

---

## Sources

### Primary (HIGH confidence)
- Direct codebase inspection — SavingsConsequenceService.swift, ConsequenceService.swift, NotificationService.swift, SettingsView.swift, LedgerView.swift, SessionStore.swift, SchemaV1.swift, TitheApp.swift, backend/functions/index.js, AppGroup.swift, FocusSession.swift
- SwiftData FetchDescriptor pagination — established iOS 17 SwiftData pattern (HIGH confidence from training data, iOS 17+ docs)

### Secondary (MEDIUM confidence)
- NACHA POA requirements — "I authorize [company] to debit my account" language is standard ACH authorization language per NACHA rules; specific wording at Claude's discretion per CONTEXT.md
- UNCalendarNotificationTrigger with weekday component for weekly repeating — established UNUserNotifications pattern

### Tertiary (LOW confidence)
- None — all architecture decisions are grounded in existing codebase inspection and established iOS SDK patterns

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — all libraries already in use in the project
- Architecture: HIGH — patterns derived directly from existing code (LedgerView, SwiftDataMigrationService, NotificationService)
- Pitfalls: HIGH — most derive from actual code gaps found in inspection (temp-user-id, missing category prefs guard, schema migration)

**Research date:** 2026-04-09
**Valid until:** 2026-05-09 (stable iOS patterns + static codebase)
