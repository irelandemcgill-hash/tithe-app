# Architecture Patterns

**Domain:** iOS focus/productivity app with financial consequences and Family Controls enforcement
**Researched:** 2026-03-22
**Confidence:** MEDIUM-HIGH (official Apple docs + community verification; Screen Time API has documented instability)

---

## Context: What This Document Addresses

The app already has SwiftUI MVVM with ObservableObject state management. This document covers the three architectural problems that need solving for the next milestone:

1. **Session data persistence** — replacing mock stats with real streak/session history
2. **Family Controls cross-target communication** — three targets sharing state via App Group
3. **Financial transaction state machines** — consequence flows with Plaid, Every.org, and HealthKit

---

## Recommended Architecture

### Three-Target System Overview

```
┌─────────────────────────────────────────────────────┐
│                   App Group Container                │
│   group.com.irelandmcgill.tithe                     │
│                                                     │
│   UserDefaults(suiteName:)  ←→  FileManager URL     │
│   • session config (blocked apps, duration)         │
│   • session state (active/idle/completed)           │
│   • transaction state                               │
│   • consequence pending flag                        │
└──────────────┬──────────────────────────────────────┘
               │ read/write
       ┌───────┴──────────────────────────────────┐
       │                                          │
┌──────▼──────┐    ┌──────────────┐    ┌─────────▼──────────┐
│  Main App   │    │ShieldConfig  │    │DeviceActivityMonitor│
│  (Tithe)    │    │  Extension   │    │    Extension        │
│             │    │              │    │                     │
│ Reads/writes│    │ Reads only:  │    │ Reads: blocked app  │
│ all state   │    │ quote pool,  │    │   tokens            │
│ Drives UI   │    │ brand theme  │    │ Writes: session     │
│ Triggers    │    │              │    │   lifecycle events  │
│ monitoring  │    │              │    │ Calls: ManagedSettings│
└─────────────┘    └──────────────┘    └────────────────────┘
```

---

## Component Boundaries

### Component 1: Main App Target (`Tithe`)

**Responsibility:**
- All user-facing UI and navigation
- Session configuration (picking blocked apps via FamilyActivityPicker, setting duration)
- Writing session config to App Group before starting monitoring
- Starting/stopping `DeviceActivityCenter` monitoring
- Applying/removing `ManagedSettingsStore` restrictions
- Reading session history from CoreData for dashboard stats
- Triggering consequence flows (Plaid transfer, Every.org donation, HealthKit check)
- Writing consequence outcomes back to App Group

**Communicates with:**
- App Group container (read/write)
- `DeviceActivityCenter` (start/stop monitoring)
- `ManagedSettingsStore` (apply/remove shields — also accessible from extension)
- Firebase Cloud Functions backend
- Plaid, Every.org, HealthKit

**Does NOT do:**
- Apply shields from within itself during a session — delegate that to `DeviceActivityMonitorExtension`
- Read HealthKit or trigger consequence directly from extensions

---

### Component 2: ShieldConfigurationExtension

**Responsibility:**
- Customizing the visual appearance of the shield overlay shown when a blocked app is launched
- Reading brand copy (rotating quotes) from App Group
- Rendering Tithe brand identity (Cormorant Garamond, Court Green palette) on the shield

**Communicates with:**
- App Group container (read only — quote pool, session name for display)

**Does NOT do:**
- Write any state
- Trigger consequences
- Open the main app (no supported API for this — confirmed limitation as of 2025)

**Known constraint:** The `ShieldConfigurationDataSource` extension cannot initiate actions or call back into the main app. Shield button actions (if a "Leave Session" button is shown) are handled by a separate `ShieldActionExtension` target if desired. For Tithe's architecture, tapping the shield should show the consequence warning but not allow exit without triggering the consequence.

---

### Component 3: DeviceActivityMonitorExtension

**Responsibility:**
- Responding to session lifecycle callbacks: `intervalDidStart`, `intervalDidEnd`
- Reading blocked app tokens from App Group at `intervalDidStart`
- Applying shields via `ManagedSettingsStore(named:)` at session start
- Removing shields via `ManagedSettingsStore(named:).clearAllSettings()` at session end
- Writing a session-ended event to App Group so main app can check consequence status on foreground
- Staying within the 5 MB memory limit (critical hard constraint)

**Communicates with:**
- App Group container (read blocked app tokens, write lifecycle events)
- `ManagedSettingsStore` (apply/remove shields)

**Does NOT do:**
- Trigger Plaid transfers, Every.org donations, or HealthKit queries — these require main app context
- Maintain complex in-memory state — the extension is short-lived and may be terminated

**Critical constraint:** The monitor extension runs in a separate process with a 5 MB memory limit. Heavy work causes Jetsam termination. Write a small event flag to App Group and let the main app do all heavy lifting on next foreground.

---

## Data Flow

### Flow 1: Session Start

```
User taps "Start Session" in DashboardView
    │
    ├── 1. Write to App Group (UserDefaults suiteName):
    │       blocked_app_tokens: [encoded FamilyActivitySelection]
    │       session_duration_seconds: Int
    │       session_start_timestamp: Date
    │       session_state: "active"
    │       consequence_triggered: false
    │
    ├── 2. Call DeviceActivityCenter.startMonitoring(
    │       activityName: "tithe.focus.session",
    │       during: DeviceActivitySchedule(
    │           intervalStart: now,
    │           intervalEnd: now + duration,
    │           repeats: false
    │       )
    │   )
    │
    └── 3. Update SessionViewModel @Published state → UI shows countdown timer
```

### Flow 2: Session Active (Extension Side)

```
DeviceActivityMonitor.intervalDidStart(for:) fires in extension process
    │
    ├── 1. Read App Group: blocked_app_tokens
    ├── 2. Decode FamilyActivitySelection
    ├── 3. let store = ManagedSettingsStore(named: .titheSession)
    │       store.shield.applications = selection.applicationTokens
    │       store.shield.applicationCategories = selection.categoryTokens
    └── 4. Write App Group: session_blocking_confirmed = true
```

### Flow 3: Session Complete (Clean Completion)

```
DeviceActivityMonitor.intervalDidEnd(for:) fires in extension process
    │
    ├── 1. let store = ManagedSettingsStore(named: .titheSession)
    │       store.clearAllSettings()  // lift shields
    ├── 2. Write App Group:
    │       session_state: "completed"
    │       session_end_timestamp: Date
    │       consequence_triggered: false
    │
Main App comes to foreground (or receives local notification)
    │
    ├── 3. Read App Group: session_state == "completed"
    ├── 4. Write completed session to CoreData (SessionRecord)
    ├── 5. Update streak logic
    └── 6. Show completion UI
```

### Flow 4: Early Exit / Consequence Trigger

```
User force-quits monitored app or taps "End Session Early" in main app
    │
    Main App path (user taps "End Early"):
    ├── 1. Show confirmation modal: "Breaking focus early triggers your tithe"
    ├── 2. On confirm:
    │       a. DeviceActivityCenter.stopMonitoring(["tithe.focus.session"])
    │       b. ManagedSettingsStore(named: .titheSession).clearAllSettings()
    │       c. Write App Group: session_state = "broken", consequence_triggered = true
    │       d. Write CoreData: SessionRecord(state: .broken, duration: elapsed)
    │       e. Route to ConsequenceExecutionFlow
    │
    ConsequenceExecutionFlow (runs entirely in main app):
    ├── 3. Read onboardingState.titheMethod
    ├── 4a. [Your Future / Plaid]:
    │        → TransactionStateMachine transitions: .idle → .initiating → .pending → .confirmed/.failed
    │        → Call Firebase Cloud Function to initiate transfer
    │        → Persist TitheTransaction to CoreData
    ├── 4b. [A Worthy Cause / Every.org]:
    │        → DonationStateMachine: .idle → .initiated → .completed/.failed
    │        → Open Every.org URL, await deep link callback tithe://donation-complete
    └── 4c. [Your Wellbeing / HealthKit]:
             → WellbeingStateMachine: .idle → .checking → .sufficient/.insufficient
             → Query HealthKit for activity since session start
             → If insufficient: surface additional fitness goal commitment
```

### Flow 5: App Group Data Access Pattern

```swift
// Canonical App Group access — shared across all three targets
enum AppGroupContainer {
    static let suiteName = "group.com.irelandmcgill.tithe"

    // UserDefaults for small scalar state
    static var defaults: UserDefaults {
        UserDefaults(suiteName: suiteName)!
    }

    // FileManager URL for larger serialized objects (FamilyActivitySelection)
    static var containerURL: URL {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: suiteName)!
    }
}

// Keys as typed constants (never raw strings in call sites)
enum AppGroupKey {
    static let sessionState = "tithe.session.state"
    static let sessionStartTimestamp = "tithe.session.start"
    static let sessionDurationSeconds = "tithe.session.duration"
    static let blockedAppsData = "tithe.session.blocked_apps"       // JSON encoded
    static let consequenceTriggered = "tithe.consequence.triggered"
    static let sessionBlockingConfirmed = "tithe.blocking.confirmed"
}
```

---

## Session Lifecycle State Machine

```
          ┌─────────┐
          │  .idle  │ ← default, no active session
          └────┬────┘
               │ user taps Start Session
               ▼
        ┌────────────┐
        │ .starting  │ ← writing App Group, calling startMonitoring
        └─────┬──────┘
              │ DeviceActivityMonitor.intervalDidStart fires
              ▼
        ┌───────────┐
        │  .active  │ ← shields applied, countdown running
        └──┬────────┘
           │                          │
    [timer elapses]            [user taps End Early]
           │                          │
           ▼                          ▼
    ┌───────────────┐        ┌─────────────────┐
    │  .completing  │        │  .earlyExit     │
    └───────┬───────┘        └────────┬────────┘
            │                         │
            ▼                         ▼
    ┌───────────────┐        ┌─────────────────┐
    │  .completed   │        │  .consequence   │ ← consequence flow executes
    └───────────────┘        └────────┬────────┘
                                      │
                              [consequence result]
                                      │
                              ┌───────▼────────┐
                              │  .consequenceDone │
                              └────────────────┘
```

**State enum (raw String for App Group serialization):**
```swift
enum FocusSessionState: String, Codable {
    case idle
    case starting
    case active
    case completing
    case completed
    case earlyExit
    case consequence
    case consequenceDone
}
```

---

## Financial Transaction State Machine

Plaid (Your Future) and Every.org (A Worthy Cause) each need their own consequence state machines because their lifecycles are fundamentally different.

### Plaid Transfer State Machine

```
.idle
  │ consequence triggered
  ▼
.initiating          ← Firebase Cloud Function called
  │ function returns success
  ▼
.pending             ← transfer submitted, awaiting Plaid confirmation
  │                  ← poll or webhook (Firebase handles async)
  ├── success ──▶ .confirmed    ← persist to CoreData as TitheTransaction(.confirmed)
  └── failure ──▶ .failed(reason)  ← surface error, offer retry
```

**Key design decisions:**
- For v1 sandbox: treat Firebase function success response as `.confirmed` — no need for full pending/posted lifecycle in sandbox
- For production Plaid (post-launch): implement idempotency key per consequence trigger to prevent double-transfers
- Store `transactionId` and `itemId` in `TitheTransaction` CoreData record from the moment `.initiating` begins
- Never initiate a second transfer if `consequenceTriggered == true` and a record already exists for this session

### Every.org Donation State Machine

```
.idle
  │ consequence triggered
  ▼
.initiated           ← Every.org URL opened in Safari
  │ user completes donation on Every.org
  │ deep link tithe://donation-complete received
  ▼
.completed           ← DonationResult persisted to CoreData
  │
  (or)
.abandoned           ← app returned via back button without deep link
                     ← surface retry option
```

### HealthKit Wellbeing State Machine

```
.idle
  │ consequence triggered
  ▼
.checking            ← HealthKit query runs for activity since session start
  │
  ├── sufficient ──▶ .fulfilled    ← tithe already met through physical activity
  └── insufficient ──▶ .deficit(amount)  ← show fitness goal to complete
                          │
                          └── user completes activity later ──▶ .fulfilled
```

---

## Patterns to Follow

### Pattern 1: Named ManagedSettingsStore

Use a named store to avoid conflicts if multiple restriction contexts exist:

```swift
extension ManagedSettingsStore.Name {
    static let titheSession = Self("tithe.focus.session")
}

// Apply in DeviceActivityMonitorExtension:
let store = ManagedSettingsStore(named: .titheSession)
store.shield.applications = selection.applicationTokens

// Remove in same extension (intervalDidEnd) or from main app on stopMonitoring:
ManagedSettingsStore(named: .titheSession).clearAllSettings()
```

**Why named:** Anonymous `ManagedSettingsStore()` can conflict with other stores. Named stores are scoped and clearable independently. (HIGH confidence — Apple WWDC22 pattern.)

### Pattern 2: App Group Write-Before-Start

Always write session configuration to App Group before calling `startMonitoring`. The extension process may start before the main app thread completes writing:

```swift
// In SessionService (main app):
func startSession(selection: FamilyActivitySelection, duration: TimeInterval) throws {
    // 1. Write config first
    let data = try JSONEncoder().encode(selection)
    AppGroupContainer.defaults.set(data, forKey: AppGroupKey.blockedAppsData)
    AppGroupContainer.defaults.set(duration, forKey: AppGroupKey.sessionDurationSeconds)
    AppGroupContainer.defaults.set(Date(), forKey: AppGroupKey.sessionStartTimestamp)
    AppGroupContainer.defaults.set(FocusSessionState.starting.rawValue, forKey: AppGroupKey.sessionState)

    // 2. Then start monitoring
    try DeviceActivityCenter().startMonitoring(...)
}
```

### Pattern 3: Lightweight Extension Work

The DeviceActivityMonitorExtension has a 5 MB hard memory limit. Keep all extension logic minimal:

```swift
// Extension does ONLY this:
override func intervalDidEnd(for activity: DeviceActivityName) {
    super.intervalDidEnd(for: activity)
    ManagedSettingsStore(named: .titheSession).clearAllSettings()
    // Write a flag — main app does everything else
    AppGroupContainer.defaults.set(
        FocusSessionState.completing.rawValue,
        forKey: AppGroupKey.sessionState
    )
}
```

The main app reads this flag on `scenePhase` change to `.active` and handles CoreData writes, streak updates, and consequence routing.

### Pattern 4: Consequence Idempotency Guard

Before triggering any financial consequence, check that it has not already been triggered for this session:

```swift
func triggerConsequence(for sessionId: UUID) {
    // Guard: never double-trigger
    guard !AppGroupContainer.defaults.bool(forKey: AppGroupKey.consequenceTriggered) else {
        return
    }
    AppGroupContainer.defaults.set(true, forKey: AppGroupKey.consequenceTriggered)

    // Now proceed with Plaid/Every.org/HealthKit
}
```

---

## Anti-Patterns to Avoid

### Anti-Pattern 1: Writing FamilyActivitySelection to Standard UserDefaults

**What:** Saving `FamilyActivitySelection` to `UserDefaults.standard` in the main app.
**Why bad:** `DeviceActivityMonitorExtension` runs in a separate process with its own sandbox. It cannot read `UserDefaults.standard` from the main app. The extension will silently have no tokens to block.
**Instead:** Always use `UserDefaults(suiteName: "group.com.irelandmcgill.tithe")` — the shared App Group container.

### Anti-Pattern 2: Triggering Consequence Inside Extension

**What:** Calling Plaid, Every.org, or HealthKit APIs from within `DeviceActivityMonitorExtension`.
**Why bad:** Extensions have 5 MB memory limit, no persistent network connections, limited lifecycle. Firebase SDK alone likely exceeds available memory. Extension will be Jetsam-killed.
**Instead:** Write a state flag to App Group. Main app reads flag on foreground, executes consequence logic.

### Anti-Pattern 3: Anonymous ManagedSettingsStore Shared Across Targets

**What:** Both main app and extension using `ManagedSettingsStore()` (no name).
**Why bad:** All writes go to the same anonymous store. Main app clearing settings on stopMonitoring also clears extension-applied shields and vice versa. Ordering becomes unpredictable.
**Instead:** Use `ManagedSettingsStore(named: .titheSession)` consistently in both targets.

### Anti-Pattern 4: Relying on intervalDidStart as the Sole Blocking Mechanism

**What:** Only applying shields in `intervalDidStart` callback, never verifying state.
**Why bad:** There is a known iOS bug where `DeviceActivityMonitor` callbacks may not fire reliably. Apps have been rebuilt because shields silently stop working after a few sessions.
**Instead:** Also apply `ManagedSettingsStore` restrictions from the main app immediately when `startMonitoring` is called. Let the extension confirm — don't let it be the single point of failure.

### Anti-Pattern 5: Opening Main App from Shield

**What:** Trying to open the main app from `ShieldConfigurationExtension` or `ShieldActionExtension` to show the consequence flow.
**Why bad:** No supported API exists for extensions to open the parent app (confirmed by Apple developer forum thread with open Feedback request FB17261679).
**Instead:** Use a local notification from the extension to surface a "Your tithe has been triggered" message. Main app handles it when foregrounded.

### Anti-Pattern 6: Storing Consequence State Only in Memory

**What:** Keeping `consequenceTriggered = true` only in a ViewModel @Published property.
**Why bad:** App can be backgrounded, killed, or crash between consequence trigger and execution. State is lost.
**Instead:** Write consequence state to both App Group (for cross-target visibility) and CoreData (for durability) before executing any financial operation.

---

## Persistence Layer Architecture

### What Goes Where

| Data | Store | Rationale |
|------|-------|-----------|
| Session config (blocked apps, duration) | App Group UserDefaults | Extension needs it; small data |
| Active session state enum | App Group UserDefaults | Extension writes it; main app reads it |
| Consequence triggered flag | App Group UserDefaults | Guard against double-trigger |
| FamilyActivitySelection (encoded) | App Group UserDefaults (JSON) | Extension reads tokens from here |
| User preferences (tithe method, amount) | UserDefaults.standard (existing) | Main app only, no extension access needed |
| Session history (date, duration, outcome) | CoreData (main app only) | Queryable, relational, scales |
| Streak count + last session date | UserDefaults.standard | Simple scalar, fast read at launch |
| TitheTransaction records (Plaid) | CoreData | Durable, idempotency check, history |
| DonationResult records (Every.org) | CoreData | Replaces current DonationStore |
| Quote pool for shield | App Group UserDefaults | ShieldConfigExtension reads it |

### CoreData Schema (Session Layer)

```
SessionRecord
├── id: UUID
├── startedAt: Date
├── endedAt: Date?
├── plannedDurationSeconds: Int
├── actualDurationSeconds: Int
├── state: String  (completed | broken | abandoned)
├── titheMethod: String  (savings | charity | wellbeing)
└── titheTriggerred: Bool

TitheTransaction  (Plaid / savings path)
├── id: UUID
├── sessionId: UUID  (foreign key → SessionRecord)
├── initiatedAt: Date
├── confirmedAt: Date?
├── amount: Decimal
├── state: String  (initiating | pending | confirmed | failed)
└── plaidTransferId: String?

DonationRecord  (Every.org / charity path)
├── id: UUID
├── sessionId: UUID
├── initiatedAt: Date
├── completedAt: Date?
├── amount: Decimal
├── charitySlug: String
└── state: String  (initiated | completed | abandoned)
```

---

## Suggested Build Order

The following order respects data dependencies and isolates risk.

### Phase 1: App Group Infrastructure

Build before anything else. Everything else depends on it.

- Create App Group identifier in both Apple Developer portal and Xcode capabilities for all three targets
- Implement `AppGroupContainer` enum with `defaults` and `containerURL`
- Implement `AppGroupKey` constants
- Implement `FocusSessionState` enum with `rawValue` string serialization
- Verify App Group reads correctly from both main app and a test extension invocation

**Why first:** Extension targets cannot function without App Group. Building this foundation independently allows testing before the full session flow exists.

### Phase 2: Session Data Persistence (CoreData)

Build before session management — dashboard needs this to show real stats.

- Add CoreData stack (persistent container in App Group container URL)
- Implement `SessionRecord` entity
- Replace `DashboardView` mock stats with CoreData queries
- Implement streak calculation from `SessionRecord` history
- Migrate `DonationStore` plist data into `DonationRecord` CoreData entity

**Why second:** The dashboard can be unblocked immediately and validates the persistence layer before the more complex session + extension work.

### Phase 3: Session Management Service

- Implement `SessionService` as `@MainActor` ObservableObject
- Wrap `DeviceActivityCenter` start/stop with App Group write-before-start pattern
- Implement `FocusSessionState` state machine transitions
- Wire `DashboardView` countdown timer to `SessionService`
- Handle `scenePhase` transitions to detect when main app returns to foreground after extension writes

**Why third:** Depends on App Group (Phase 1) and CoreData (Phase 2) being complete. Session service is the orchestrator.

### Phase 4: DeviceActivityMonitorExtension

- Implement `intervalDidStart`: read tokens from App Group, apply `ManagedSettingsStore`
- Implement `intervalDidEnd`: clear `ManagedSettingsStore`, write `completing` state to App Group
- Test on physical device (Simulator cannot run extensions properly)
- Verify 5 MB memory budget is not exceeded

**Why fourth:** Depends on App Group structure being finalized in Phase 1. Requires physical device for meaningful testing. Extension work is the highest-risk phase due to API instability.

### Phase 5: ShieldConfigurationExtension

- Implement quote rotation reading from App Group
- Apply Tithe brand styling (Cormorant display font, Court Green palette, heritage copy)
- Test shield appearance on physical device

**Why fifth:** Lower risk than the monitor extension. Mostly cosmetic. Depends on App Group structure.

### Phase 6: Consequence Flows

- Implement consequence idempotency guard pattern
- Wire Plaid transfer state machine (`TransactionStateMachine`) to existing `BankConnectionService`
- Wire Every.org donation state machine to existing `DonationService`
- Implement HealthKit consequence check in `WellbeingStateMachine`
- Implement early-exit modal in `DashboardView` with confirmation before triggering
- Test full loop: start session → break early → consequence executes → record in CoreData

**Why last:** Depends on session management (Phase 3) being complete and the consequence trigger point being established. Financial consequence execution is the highest-stakes user-facing flow.

---

## Scalability Considerations

| Concern | At v1 Launch | Post-Launch |
|---------|--------------|-------------|
| Session history volume | CoreData with no sync cap; fine for local-only | If multi-device added, CloudKit sync via NSPersistentCloudKitContainer |
| Plaid transfer reliability | Firebase function, sandbox only | Add webhook verification, idempotency keys, production Plaid Transfer API |
| Extension memory | Minimal work, flag-based | No change needed — keep extensions thin |
| Token randomization bug | ManagedSettingsStore.clearAllSettings() + re-apply on each start | Monitor Apple bug tracker; consider ShieldActionExtension fallback path |

---

## Known Risks and Open Questions

**Confirmed risks (sourced):**
- iOS sometimes randomly changes `FamilyActivityToken` values, invalidating stored selections. Sessions may fail to shield correctly after this occurs. Mitigation: prompt user to re-select blocked apps if token mismatch detected. (Source: riedel.wtf Screen Time API issues, 2024)
- `DeviceActivityMonitor` callbacks only fire at schedule boundaries. A one-time non-repeating schedule (`repeats: false`) from now to session end is the correct pattern for manual focus sessions — not event-driven.
- `ShieldActionExtension` cannot open the parent app. Consequence flow must run when main app is next foregrounded, not directly from shield button.
- Extension memory limit is a hard 5 MB Jetsam boundary. No exceptions.

**Open questions requiring phase-specific investigation:**
- Can `FamilyActivitySelection` be serialized to JSON reliably, or does it require `NSKeyedArchiver`? The `FamilyActivitySelection` type conforms to `Codable` as of iOS 16, but token stability after serialization round-trips needs verification on device.
- Does `DeviceActivityCenter.stopMonitoring()` reliably fire `intervalDidEnd` in the extension, or does the extension skip the callback when monitoring is stopped programmatically? This affects early-exit consequence timing.
- What is the correct behavior when the user is mid-session and the device is restarted? The `DeviceActivitySchedule` should resume on restart — needs verification.

---

## Sources

- [Apple Developer Docs: DeviceActivityMonitor](https://developer.apple.com/documentation/deviceactivity/deviceactivitymonitor) — HIGH confidence
- [Apple Developer Docs: ManagedSettings](https://developer.apple.com/documentation/managedsettings) — HIGH confidence
- [Apple Developer Docs: ShieldConfigurationDataSource](https://developer.apple.com/documentation/managedsettingsui/shieldconfigurationdatasource) — HIGH confidence
- [Apple Developer Docs: startMonitoring(_:during:events:)](https://developer.apple.com/documentation/deviceactivity/deviceactivitycenter/startmonitoring(_:during:events:)) — HIGH confidence
- [Apple Developer Docs: containerURL(forSecurityApplicationGroupIdentifier:)](https://developer.apple.com/documentation/foundation/filemanager/1412643-containerurl) — HIGH confidence
- [Apple Developer Docs: ShieldAction](https://developer.apple.com/documentation/managedsettings/shieldaction) — HIGH confidence
- [Apple WWDC22: What's New in Screen Time API](https://developer.apple.com/videos/play/wwdc2022/110336/) — HIGH confidence
- [Julius Brussee, Medium: Developer's Guide to Screen Time APIs (April 2025)](https://medium.com/@juliusbrussee/a-developers-guide-to-apple-s-screen-time-apis-familycontrols-managedsettings-deviceactivity-e660147367d7) — MEDIUM confidence (community, verified against Apple docs)
- [Frederik Riedel: State of the Screen Time API (2024)](https://riedel.wtf/state-of-the-screen-time-api-2024/) — MEDIUM confidence (practitioner post-mortem, author builds "one sec" app)
- [Apple Developer Forums: Open parent app from ShieldAction extension](https://developer.apple.com/forums/thread/719905) — HIGH confidence (confirms API limitation)
- [SwiftLee: Core Data and App Extensions](https://www.avanderlee.com/swift/core-data-app-extension-data-sharing/) — MEDIUM confidence (well-regarded community source)
- [Plaid Docs: Transaction states](https://plaid.com/docs/transactions/transactions-data/) — HIGH confidence (official)
- [Fleksy: App Extensions using App Groups](https://www.fleksy.com/blog/communicating-between-an-ios-app-extensions-using-app-groups/) — MEDIUM confidence

---

*Architecture research: 2026-03-22*
