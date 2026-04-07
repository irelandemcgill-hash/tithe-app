# Phase 10: Scheduled Sessions + Calendar - Research

**Researched:** 2026-04-06
**Domain:** DeviceActivitySchedule recurring schedules, EventKit/BGAppRefreshTask calendar integration, SwiftUI scroll wheel picker
**Confidence:** HIGH (core patterns), MEDIUM (DeviceActivitySchedule weekday quirks, BGAppRefreshTask throttling behavior)

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**Quick Focus experience**
- Quick Focus replaces the existing "Begin Focus" card on Dashboard — one entry point, not two
- Duration picker is an iOS-native scroll wheel (like a time picker) — replaces the current stepper. Feels physical and tactile per brand principles
- Range: 5-120 min in 5-min steps (24 options). Default: 25 min
- Reuses last-used app list silently — no app picker required. "Change apps" link available but not required for starting
- Shows a compact summary before start: "25 min · $10 to savings · 6 apps blocked" + Start button. View-only — not editable inline. To change defaults, go to Settings
- Uses user's default redirect method and amount — not prompted each time
- Presets become Quick Focus shortcuts: tapping a preset pill auto-fills the scroll wheel and shows the compact summary. One tap to start. Presets are saved Quick Focus configs, not a separate flow

**Auto-activation behavior**
- Shields activate immediately at scheduled time — no warning notification, no snooze
- If a manual/Quick Focus session is already running: extend to cover both — if the active session ends before the schedule's end time, continue blocking until the schedule's end time
- No skip option — to change, edit or disable the schedule in Settings
- Each schedule uses its own per-schedule config: app list, redirect method, and amount

**Calendar integration UX**
- Opt-in via Settings toggle: "Sync with Calendar". First toggle requests EventKit `requestFullAccessToEvents` permission
- User tags specific calendars that trigger sessions (e.g., "Work" calendar triggers, "Personal" does not). Calendar picker in Settings after opt-in
- Calendar-triggered sessions use user's default method/amount — no per-calendar config
- BGAppRefreshTask + foreground rescan: background rescan every ~15 min, foreground rescan on app open as fallback
- Calendar-triggered sessions defer to active sessions (never override a running session, per CAL-03)

### Claude's Discretion
- Scroll wheel visual styling (colors, size, font within Tithe design system)
- SessionSource enum design and integration
- Schedule CRUD UI layout (ScheduleEditorView in Settings)
- CalendarEventProxy App Group structure
- BGAppRefreshTask identifier naming and registration
- How "extend to cover both" merges session tracking (one record or two)
- Dashboard "next scheduled session" indicator design

### Deferred Ideas (OUT OF SCOPE)

None — discussion stayed within phase scope
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| SCHED-01 | User can create a focus schedule with day of week, start time, end time, and app list | FocusSchedule SwiftData model already exists with all fields; ScheduleEditorView + FamilyActivityPicker for CRUD |
| SCHED-02 | Each schedule can have its own redirect method and amount | FocusSchedule.redirectMethod (String?) + .redirectAmount (Double) already modeled in SchemaV1 |
| SCHED-03 | Scheduled sessions auto-activate via DeviceActivitySchedule at the configured time | DeviceActivitySchedule with weekday component + repeats:true; one DeviceActivityName per schedule |
| SCHED-04 | User can start a Quick Focus (ad-hoc session with scroll wheel duration picker) | Picker.WheelPickerStyle on array of Int values 5...120 step 5; SessionSource.adHoc through existing SessionService.startSession |
| CAL-01 | User can opt in to calendar integration via Settings toggle (EventKit permission requested on toggle) | EKEventStore.requestFullAccessToEvents(completion:) on iOS 17+; NSCalendarsFullAccessUsageDescription in Info.plist |
| CAL-02 | Confirmed calendar events auto-trigger focus sessions using CalendarEventProxy via App Group | EKEventStore.predicateForEvents with filtered calendarIdentifiers; CalendarEventProxy struct stored as JSON-encoded Data in AppGroup.defaults |
| CAL-03 | Calendar-triggered sessions defer to active sessions (never override a running session) | SessionSource enum priority guard in ScheduleService/CalendarService before calling SessionService.startSession |
| CAL-04 | BGAppRefreshTask rescans calendar every 15 minutes with foreground rescan fallback | BGTaskScheduler.shared.register in TitheApp.init; .backgroundTask(.appRefresh("...")) modifier on scene; reschedule inside handler; foreground rescan in .onChange(scenePhase == .active) |
</phase_requirements>

---

## Summary

Phase 10 introduces three interconnected systems: scheduled recurring focus blocks (DeviceActivitySchedule with weekly recurrence), an ad-hoc Quick Focus flow replacing the current "Begin Focus" card, and optional calendar-driven session triggering via EventKit + BGAppRefreshTask.

The core challenge is that DeviceActivitySchedule with `repeats: true` and a `weekday` component fires once per week reliably — but since each FocusSchedule record maps to one day-of-week, this is exactly the right primitive. Each enabled FocusSchedule gets its own `DeviceActivityName` (e.g., `"tithe.schedule.\(schedule.id.uuidString)"`) and a repeating DeviceActivitySchedule with `weekday` + `hour` + `minute` components. The existing one-shot pattern in `SessionService.makeSchedule` is not suitable for recurrence and must not be used for ScheduleService — scheduled sessions need their own separate monitoring registrations.

The Quick Focus redesign is a contained UI replacement: the stepper in `beginFocusCard` becomes a `Picker` with `.pickerStyle(.wheel)`, wrapped in the same card shape. The existing `SessionService.startSession` pathway is reused unchanged — the only new concept is `SessionSource.adHoc` as metadata on the session record. The compact summary row below the wheel replaces the `showingSetup` fullScreenCover for ad-hoc starts.

Calendar integration requires a single shared `EKEventStore` instance (expensive to initialize, must not be recreated per scan), `requestFullAccessToEvents` on iOS 17+ (replaces deprecated `requestAccess(to:)`), and a `BGAppRefreshTask` registered before app launch completes. iOS will throttle background refresh to no more frequent than ~15 minutes in practice; the foreground rescan on `scenePhase == .active` is the reliability safety net.

**Primary recommendation:** Implement ScheduleService as a new ObservableObject (parallel to SessionService, injected at TitheApp root) that owns all DeviceActivityCenter registrations for schedules and all CalendarService interactions. SessionSource enum lives in ScheduleService.swift for minimal import surface.

---

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| DeviceActivity | iOS 15+ | Schedule-based app blocking with `DeviceActivityCenter.startMonitoring` | Only Apple-approved mechanism for time-based screen blocking |
| EventKit | iOS 17+ | Calendar read access via `EKEventStore.requestFullAccessToEvents` | System-level calendar API; no third-party alternative |
| BackgroundTasks | iOS 13+ | `BGAppRefreshTask` for periodic calendar rescans | Only way to run code in background on iOS outside of push notifications |
| SwiftData | iOS 17 | FocusSchedule model persistence (already established in SchemaV1) | Project decision from Phase 8; SchemaV1 already has FocusSchedule |
| FamilyControls | iOS 15+ | `FamilyActivityPicker` for per-schedule app selection | Already wired in project; reuse pattern from SessionSetupView |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| EventKitUI | iOS 17+ | `EKCalendarChooser` for letting user select which calendars trigger sessions | Wrap in `UIViewControllerRepresentable`; use when building the "choose calendars" picker |
| UISelectionFeedbackGenerator | iOS 10+ | Haptic feedback on wheel picker value change | Use in `onChange` of the duration Picker; matches "physical detent" brand principle |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| DeviceActivitySchedule repeating | Re-register one-shot schedule each week | One-shot requires re-registration after each fire; `repeats: true` with weekday component handles weekly recurrence natively |
| EKCalendarChooser (UIViewControllerRepresentable) | Custom calendar list in SwiftUI | Custom list requires re-querying `eventStore.calendars(for:)` and managing selection state manually; EKCalendarChooser is correct UX, saves implementation |
| BGAppRefreshTask | Silent push notifications | Silent push requires APNs infrastructure; BGAppRefreshTask is self-contained and sufficient for 15-min calendar rescans |

**Installation:**

No new SPM packages needed. All frameworks (`DeviceActivity`, `EventKit`, `EventKitUI`, `BackgroundTasks`) are system frameworks — add to target's "Frameworks, Libraries, and Embedded Content" via Xcode.

---

## Architecture Patterns

### Recommended Project Structure
```
Tithe/Services/
├── ScheduleService.swift       # DeviceActivityCenter registrations + SessionSource enum + schedule activation
├── CalendarService.swift       # EKEventStore singleton, requestFullAccessToEvents, fetchUpcomingEvents, CalendarEventProxy
Tithe/Screens/
├── Schedules/
│   ├── ScheduleListView.swift  # Embedded in SettingsView; shows all FocusSchedule records
│   └── ScheduleEditorView.swift# Sheet/nav: day picker, time pickers, FamilyActivityPicker, method/amount fields
Tithe/Models/
└── CalendarEventProxy.swift    # Lightweight struct stored in App Group (calendarTitle, startDate, endDate, eventIdentifier)
```

### Pattern 1: Recurring DeviceActivitySchedule per FocusSchedule

**What:** Each `FocusSchedule` record maps to one `DeviceActivityName("tithe.schedule.\(id)")` and one `DeviceActivitySchedule` with `weekday` component + `repeats: true`. Only hour and minute are needed alongside weekday.

**When to use:** On schedule create/edit/enable, and on app launch (re-register all enabled schedules — DeviceActivityCenter registrations do not survive app reinstall).

**Critical constraint:** The existing `makeSchedule` in `SessionService` uses full date components (`era, year, month, day`) which makes a one-shot schedule. For recurring weekly schedules, use only `weekday`, `hour`, `minute` — no year/month/day.

```swift
// Source: Apple Developer Forums thread/742131 + DeviceActivitySchedule docs
func makeWeeklySchedule(for schedule: FocusSchedule) -> DeviceActivitySchedule {
    let cal = Calendar.current
    let startComps = cal.dateComponents([.hour, .minute], from: schedule.startTime)
    let endComps   = cal.dateComponents([.hour, .minute], from: schedule.endTime)

    return DeviceActivitySchedule(
        intervalStart: DateComponents(
            hour:    startComps.hour,
            minute:  startComps.minute,
            weekday: schedule.dayOfWeek   // 1 = Sunday ... 7 = Saturday (Calendar.current)
        ),
        intervalEnd: DateComponents(
            hour:    endComps.hour,
            minute:  endComps.minute,
            weekday: schedule.dayOfWeek
        ),
        repeats: true
    )
}
```

**Important:** `startMonitoring` throws `DeviceActivityCenter.MonitoringError.excessiveActivities` if too many activities are registered concurrently. The documented cap is 20. Re-registering an existing `DeviceActivityName` replaces it (not additive). Always call `stopMonitoring([name])` before re-registering on edit.

### Pattern 2: SessionSource Enum + Priority Guard

**What:** A lightweight enum attached to session start calls that establishes priority. The guard prevents lower-priority sources from overriding active sessions.

**When to use:** ScheduleService and CalendarService both check `sessionService.phase.isActive` before starting a new session. Calendar-source sessions additionally check `sessionService.phase != .idle` (includes any non-idle state, since scheduled sessions may have just activated).

```swift
// Source: Claude's Discretion — no upstream prior art
enum SessionSource: String {
    case adHoc       // Quick Focus — user-initiated, no preset
    case preset      // User tapped a preset pill
    case scheduled   // DeviceActivitySchedule intervalDidStart fired
    case calendar    // CalendarService detected upcoming confirmed event
}

// Priority guard (in CalendarService before triggering):
func triggerIfAllowed(source: SessionSource, ...) {
    guard !sessionService.phase.isActive else {
        // CAL-03: never override a running session
        return
    }
    // For calendar source only — also defer to any non-idle state
    if source == .calendar, sessionService.phase != .idle { return }
    sessionService.startSession(...)
}
```

### Pattern 3: Quick Focus Scroll Wheel Card

**What:** Replace the `Stepper` in `beginFocusCard` with a `Picker` using `.pickerStyle(.wheel)`. The picker's selection binding drives `focusDurationMinutes`. The compact summary row appears below the wheel.

**When to use:** Always on Dashboard — this is the new "Begin Focus" card. No modal/sheet for ad-hoc starts.

```swift
// Source: WheelPickerStyle docs + UISelectionFeedbackGenerator pattern
let durationOptions = stride(from: 5, through: 120, by: 5).map { $0 }  // [5, 10, ... 120]

Picker("Duration", selection: $focusDurationMinutes) {
    ForEach(durationOptions, id: \.self) { mins in
        Text("\(mins) min").tag(mins)
    }
}
.pickerStyle(.wheel)
.frame(height: 120)
.onChange(of: focusDurationMinutes) { _, _ in
    UISelectionFeedbackGenerator().selectionChanged()
    SessionPreferencesStore().saveDuration(focusDurationMinutes)
}
```

The compact summary below the wheel reads from `onboardingState` (method, amount) and `SessionPreferencesStore` (last app names count):

```swift
Text("\(focusDurationMinutes) min · $\(Int(onboardingState.titheAmount)) to savings · \(appCount) apps blocked")
    .font(TitheTypography.bodyXSmall)
    .foregroundColor(TitheColors.secondaryText)
```

Tapping a preset pill fills `focusDurationMinutes` — no separate setup flow. The "Start" button calls `sessionService.startSession(durationMinutes:activitySelection:)` directly, bypassing `beginSetup()` / `showingSetup`.

### Pattern 4: BGAppRefreshTask Registration in SwiftUI App Lifecycle

**What:** Register the task identifier in `TitheApp.init()` (before scene initialization). Use `.backgroundTask(.appRefresh("tithe.calendar.rescan"))` modifier on the WindowGroup scene. Reschedule the next refresh at the end of each handler.

**Info.plist requirement:** Add `"tithe.calendar.rescan"` (and any other task IDs) to `BGTaskSchedulerPermittedIdentifiers` array in Info.plist. Without this, registration is silently ignored.

```swift
// Source: swiftwithmajid.com + Apple BackgroundTasks docs
// In TitheApp.init():
BGTaskScheduler.shared.register(
    forTaskWithIdentifier: "tithe.calendar.rescan",
    using: nil
) { task in
    Task {
        await calendarService.rescanIfEnabled()
        task.setTaskCompleted(success: true)
        CalendarService.scheduleNextRescan()
    }
    task.expirationHandler = {
        task.setTaskCompleted(success: false)
    }
}

// Static schedule helper (called from handler + scenePhase .background):
static func scheduleNextRescan() {
    let request = BGAppRefreshTaskRequest(identifier: "tithe.calendar.rescan")
    request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)
    try? BGTaskScheduler.shared.submit(request)
}
```

```swift
// In TitheApp.body — attach to WindowGroup:
.onChange(of: scenePhase) { _, newPhase in
    if newPhase == .background {
        CalendarService.scheduleNextRescan()
    }
    if newPhase == .active {
        Task { await calendarService.rescanIfEnabled() }  // foreground fallback
    }
}
```

### Pattern 5: CalendarEventProxy via App Group

**What:** A lightweight `Codable` struct written to `AppGroup.defaults` by the main app's `CalendarService`. Extensions do not need EventKit access — they read only the proxy. The main app writes the proxy on each rescan.

```swift
// Source: Claude's Discretion — following existing AppGroup.Keys pattern
struct CalendarEventProxy: Codable {
    let eventIdentifier: String
    let calendarTitle: String
    let startDate: Date
    let endDate: Date
}

// AppGroup.Keys addition:
static let calendarPendingEvent = "tithe.calendar.pendingEvent"
static let calendarSyncEnabled  = "tithe.calendar.syncEnabled"
static let calendarSelectedIDs  = "tithe.calendar.selectedCalendarIDs"  // [String] — calendarIdentifiers
```

### Anti-Patterns to Avoid

- **Re-using the one-shot `makeSchedule` from SessionService for recurring schedules.** It uses `era, year, month, day, hour, minute, second` — that fires exactly once, never again. Use only `weekday, hour, minute` for recurring weekly schedules.
- **Creating multiple EKEventStore instances.** EKEventStore is expensive to initialize and Apple explicitly recommends a single long-lived instance. Create once in `CalendarService.init()` and keep it as a stored property.
- **Calling `requestFullAccessToEvents` on every app launch.** Request permission exactly once (on Settings toggle). Subsequent calls are no-ops if already granted, but they can surface a confusing second permission prompt on some iOS versions if authorization status changes. Gate the call behind `.notDetermined` check.
- **Registering BGTaskScheduler tasks after `application(_:didFinishLaunchingWithOptions:)` / `TitheApp.init()` completes.** The system silently ignores late registrations. Register in `TitheApp.init()`, not in `.onAppear` or `.task`.
- **Assuming BGAppRefreshTask fires every 15 minutes.** iOS throttles aggressively based on user patterns. The foreground rescan fallback is mandatory, not optional.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Weekly schedule recurrence | Custom cron-like timer + local notification | `DeviceActivitySchedule(repeats: true)` with weekday component | System handles clock changes, DST, device restarts; custom timers won't survive suspension |
| Calendar picker UI | Custom SwiftUI list of `EKCalendar` items | `EKCalendarChooser` wrapped in `UIViewControllerRepresentable` | System chooser handles iCloud vs local vs subscribed calendars, correct display names, accessibility |
| Background periodic execution | `Timer` + `URLSession` background session hack | `BGAppRefreshTask` | BGTaskScheduler is the only sanctioned API; all other approaches violate App Store guidelines |
| App blocking during scheduled session | Writing ManagedSettingsStore from main app | DeviceActivityMonitorExtension `intervalDidStart` callback | Extension fires even when main app is not running; main app apply is belt-and-suspenders only |

---

## Common Pitfalls

### Pitfall 1: DeviceActivitySchedule registrations lost after app reinstall
**What goes wrong:** All `startMonitoring` registrations are process-scoped. A fresh install or TestFlight update has no active monitoring until the app registers again.
**Why it happens:** DeviceActivityCenter state does not persist to the App Group or Keychain.
**How to avoid:** On every app foreground (in `onChange(scenePhase == .active)`), call `ScheduleService.reRegisterAll()` which fetches all enabled `FocusSchedule` records from SwiftData and calls `startMonitoring` for each. This is idempotent — re-registering a name replaces the existing schedule.
**Warning signs:** Scheduled sessions failing to activate after app update on device.

### Pitfall 2: EventKit `requestFullAccessToEvents` on iOS 17 requires new Info.plist key
**What goes wrong:** App crashes or permission dialog never appears on iOS 17+.
**Why it happens:** iOS 17 deprecated `NSCalendarsUsageDescription` for full-access requests. The new required key is `NSCalendarsFullAccessUsageDescription`. Without it, the permission request silently fails.
**How to avoid:** Add `NSCalendarsFullAccessUsageDescription` (not `NSCalendarsUsageDescription`) to Info.plist before calling `requestFullAccessToEvents`.
**Warning signs:** `EKAuthorizationStatus` stays `.notDetermined` after the dialog should have appeared; no permission dialog shown.

### Pitfall 3: Scheduled session fires while a manual session is running
**What goes wrong:** `DeviceActivityMonitorExtension.intervalDidStart` fires and attempts to start a new session, overriding the active one.
**Why it happens:** The extension cannot observe `SessionService.phase` directly — it reads only App Group UserDefaults.
**How to avoid:** In `intervalDidStart`, read `AppGroup.defaults.bool(forKey: AppGroup.Keys.sessionIsActive)`. If `true`, write a deferred flag (e.g., `tithe.schedule.deferredScheduleID`) and return without starting a new session. When the active session ends, `ScheduleService` checks for deferred activation and either starts or discards based on current time vs schedule end time. This implements the "extend to cover both" behavior.
**Warning signs:** User reports seeing two consecutive shield activations without going idle.

### Pitfall 4: BGAppRefreshTask identifier not in BGTaskSchedulerPermittedIdentifiers
**What goes wrong:** BGTaskScheduler registration appears to succeed but tasks never fire, even in the Xcode debug mode that simulates task launch.
**Why it happens:** The identifier string in `register(forTaskWithIdentifier:)` must exactly match a value in the `BGTaskSchedulerPermittedIdentifiers` array in Info.plist. Mismatches are silently ignored.
**How to avoid:** Add `"tithe.calendar.rescan"` to Info.plist `BGTaskSchedulerPermittedIdentifiers` at the same time as writing the registration code.
**Warning signs:** `e -l objc -- (void)[[BGTaskScheduler sharedScheduler] _simulateLaunchForTaskWithIdentifier:@"tithe.calendar.rescan"]` in Xcode console does nothing.

### Pitfall 5: EKEventStore non-Sendable in Swift Concurrency context
**What goes wrong:** Swift 6 / strict concurrency mode flags `EKEventStore` usage across actor boundaries.
**Why it happens:** `EKEventStore` is a non-Sendable class.
**How to avoid:** Confine all `EKEventStore` calls to `@MainActor` in `CalendarService`. Since `CalendarService` is `ObservableObject` and used from SwiftUI, `@MainActor` confinement is natural. Avoid `Task.detached` patterns with the event store. Note: project is not yet on Swift 6 strict mode per STATE.md (Firebase SDK pin at 11.x implies Xcode/Swift 5.x baseline).

### Pitfall 6: Wheel picker clipping or height issues
**What goes wrong:** `Picker(.wheel)` renders with unwanted default background or gets clipped inside a card.
**Why it happens:** UIKit WheelPicker has its own intrinsic height (~150pt) and a visible UIPickerView background that bleeds through SwiftUI card backgrounds.
**How to avoid:** Set an explicit `.frame(height: 120)` on the Picker. Use `.colorMultiply(.clear)` or `.background(Color.clear)` to suppress the default picker background. Test both light and dark mode — the picker background is white in light mode and affects card visibility.

---

## Code Examples

### Register Recurring Schedule

```swift
// Source: DeviceActivitySchedule documentation + Apple Developer Forums thread/742131
func register(_ schedule: FocusSchedule) {
    let name = DeviceActivityName("tithe.schedule.\(schedule.id.uuidString)")
    guard schedule.isEnabled else {
        DeviceActivityCenter().stopMonitoring([name])
        return
    }
    let cal = Calendar.current
    let startH = cal.component(.hour,   from: schedule.startTime)
    let startM = cal.component(.minute, from: schedule.startTime)
    let endH   = cal.component(.hour,   from: schedule.endTime)
    let endM   = cal.component(.minute, from: schedule.endTime)

    let deviceSchedule = DeviceActivitySchedule(
        intervalStart: DateComponents(hour: startH, minute: startM, weekday: schedule.dayOfWeek),
        intervalEnd:   DateComponents(hour: endH,   minute: endM,   weekday: schedule.dayOfWeek),
        repeats: true
    )
    do {
        try DeviceActivityCenter().startMonitoring(name, during: deviceSchedule)
    } catch DeviceActivityCenter.MonitoringError.excessiveActivities {
        // Log and surface to user — over the 20-activity cap
        print("[ScheduleService] ExcessiveActivities — cannot register schedule \(schedule.id)")
    } catch {
        print("[ScheduleService] startMonitoring failed: \(error)")
    }
}
```

### Request Calendar Permission (iOS 17+)

```swift
// Source: Apple Developer Documentation — requestFullAccessToEvents
// Requires: NSCalendarsFullAccessUsageDescription in Info.plist
func requestCalendarAccess() async -> Bool {
    let store = CalendarService.shared.eventStore
    let status = EKEventStore.authorizationStatus(for: .event)
    guard status == .notDetermined else {
        return status == .fullAccess
    }
    do {
        return try await store.requestFullAccessToEvents()
    } catch {
        return false
    }
}
```

### Fetch Upcoming Calendar Events

```swift
// Source: EventKit documentation — predicateForEvents
func fetchUpcomingEvents(within minutes: Int = 15) -> [CalendarEventProxy] {
    let store = eventStore
    guard EKEventStore.authorizationStatus(for: .event) == .fullAccess else { return [] }
    let selectedIDs = Set(AppGroup.defaults.stringArray(forKey: AppGroup.Keys.calendarSelectedIDs) ?? [])
    guard !selectedIDs.isEmpty else { return [] }

    let now = Date()
    let end = now.addingTimeInterval(Double(minutes * 60))
    let calendars = store.calendars(for: .event).filter { selectedIDs.contains($0.calendarIdentifier) }
    let predicate = store.predicateForEvents(withStart: now, end: end, calendars: calendars)
    return store.events(matching: predicate).map {
        CalendarEventProxy(
            eventIdentifier: $0.eventIdentifier,
            calendarTitle: $0.calendar.title,
            startDate: $0.startDate,
            endDate: $0.endDate
        )
    }
}
```

### Quick Focus Start (no setup modal)

```swift
// Source: Existing SessionService.startSession pattern
func startQuickFocus(durationMinutes: Int) {
    guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
          let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) else {
        // No saved selection — fall back to showing FamilyActivityPicker
        showActivityPicker = true
        return
    }
    sessionService.startSession(durationMinutes: durationMinutes, activitySelection: selection)
}
```

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `requestAccess(to: .event)` | `requestFullAccessToEvents()` | iOS 17 (2023) | Old method deprecated; must use new method + new Info.plist key |
| `NSCalendarsUsageDescription` | `NSCalendarsFullAccessUsageDescription` | iOS 17 (2023) | Without new key, permission prompt may not appear |
| DeviceActivitySchedule full-date one-shot | `repeats: true` + time-of-day + weekday components | Established pattern | Recurring weekly schedules work natively without re-registration |
| UIApplicationDelegateAdaptor for BGTaskScheduler in SwiftUI | `.backgroundTask(.appRefresh("id"))` scene modifier | SwiftUI 3 / iOS 15 | Register in `TitheApp.init()`, handle via scene modifier |

**Deprecated/outdated:**
- `EKEventStore.requestAccess(to: .event, completion:)` — deprecated iOS 17; use `requestFullAccessToEvents(completion:)` instead
- `NSCalendarsUsageDescription` plist key for full event access — use `NSCalendarsFullAccessUsageDescription`

---

## Open Questions

1. **"Extend to cover both" — one session record or two?**
   - What we know: When a scheduled session starts while an ad-hoc session is running, the user should remain in focus until the later of the two end times.
   - What's unclear: Whether to extend the in-flight session's `scheduledEnd` (mutate AppGroup key + restart timer) or let the ad-hoc session complete naturally then start the scheduled session as a new record.
   - Recommendation: Extend the in-flight session — update `AppGroup.Keys.sessionScheduledEnd` to the max of current end and scheduled end, call `startTimer(scheduledEnd:)` with the new end, do not create a second FocusSession record. Keep `SessionSource` on the record as `.adHoc` since the user initiated it. Plan 10-01 should specify this behavior explicitly.

2. **DeviceActivityMonitorExtension access to ScheduleService context**
   - What we know: The extension fires `intervalDidStart` without access to SwiftData or `SessionService`. It can only read AppGroup.defaults.
   - What's unclear: How the extension identifies which FocusSchedule triggered the interval (to load the per-schedule app list).
   - Recommendation: At registration time, write the schedule's `appSelectionData`, `redirectMethod`, and `redirectAmount` to AppGroup.defaults keyed by the schedule's UUID (e.g., `tithe.schedule.\(id).appsData`). The extension reads these keys in `intervalDidStart`. Plan 10-01 should add these AppGroup.Keys.

3. **FamilyActivityPicker in ScheduleEditorView — view model sharing**
   - What we know: `FamilyActivityPicker` uses a `@State var selection: FamilyActivitySelection` binding and must be presented as a sheet (`.familyActivityPicker` modifier or `.sheet` wrapping the picker view).
   - What's unclear: Whether ScheduleEditorView should own the FocusSchedule as a `@Bindable` (requires modelContext injection) or whether edits are staged in local state and committed on save.
   - Recommendation: Stage edits in local `@State` variables, commit to SwiftData on "Save" tap. This avoids live-saving partial schedule state and matches the existing pattern in SessionSetupView.

---

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | XCTest (existing TitheTests target) |
| Config file | Tithe.xcodeproj (shared scheme `Tithe`) |
| Quick run command | `xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,name=iPhone 16" -only-testing:TitheTests/ScheduleServiceTests` |
| Full suite command | `xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,name=iPhone 16"` |

### Phase Requirements → Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| SCHED-01 | FocusSchedule creates with all required fields | unit | `xcodebuild test ... -only-testing:TitheTests/ScheduleServiceTests/testScheduleCreation` | ❌ Wave 0 |
| SCHED-02 | Per-schedule redirectMethod and redirectAmount stored/loaded correctly | unit | `xcodebuild test ... -only-testing:TitheTests/ScheduleServiceTests/testPerScheduleConfig` | ❌ Wave 0 |
| SCHED-03 | DeviceActivitySchedule components are correct (weekday, hour, minute, repeats:true) | unit | `xcodebuild test ... -only-testing:TitheTests/ScheduleServiceTests/testWeeklyScheduleComponents` | ❌ Wave 0 |
| SCHED-04 | Quick Focus SessionSource.adHoc flows through startSession correctly | unit | `xcodebuild test ... -only-testing:TitheTests/ScheduleServiceTests/testQuickFocusAdHoc` | ❌ Wave 0 |
| CAL-01 | CalendarService.requestCalendarAccess gates on .notDetermined only | unit | `xcodebuild test ... -only-testing:TitheTests/CalendarServiceTests/testPermissionGating` | ❌ Wave 0 |
| CAL-02 | CalendarEventProxy encodes/decodes correctly via App Group | unit | `xcodebuild test ... -only-testing:TitheTests/CalendarServiceTests/testProxyRoundTrip` | ❌ Wave 0 |
| CAL-03 | CalendarService.triggerIfAllowed does not start session when phase.isActive | unit | `xcodebuild test ... -only-testing:TitheTests/CalendarServiceTests/testPriorityGuard` | ❌ Wave 0 |
| CAL-04 | BGAppRefreshTask reschedules after completion | unit (mock BGTaskScheduler) | `xcodebuild test ... -only-testing:TitheTests/CalendarServiceTests/testReschedule` | ❌ Wave 0 |

### Sampling Rate
- **Per task commit:** `xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,name=iPhone 16" -only-testing:TitheTests/ScheduleServiceTests -only-testing:TitheTests/CalendarServiceTests`
- **Per wave merge:** Full suite — `xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,name=iPhone 16"`
- **Phase gate:** Full suite green before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] `TitheTests/ScheduleServiceTests.swift` — covers SCHED-01, SCHED-02, SCHED-03, SCHED-04
- [ ] `TitheTests/CalendarServiceTests.swift` — covers CAL-01, CAL-02, CAL-03, CAL-04
- [ ] Both files need mock protocols for `DeviceActivityCenter` and `EKEventStore` (non-Sendable; mock via protocol wrapper pattern matching `SessionStoreProtocol` precedent)

---

## Sources

### Primary (HIGH confidence)
- Apple Developer Documentation — `DeviceActivitySchedule` — `repeats` parameter, DateComponents constraints
- Apple Developer Documentation — `requestFullAccessToEvents(completion:)` — iOS 17+ full calendar access API
- Apple Developer Documentation — `EKEventStore` — singleton recommendation, predicateForEvents
- Apple Developer Documentation — `BGTaskScheduler` — registration, `BGTaskSchedulerPermittedIdentifiers`, scheduling
- Apple Developer Documentation — `WheelPickerStyle` — Picker rendering with wheel style
- Existing codebase — `SessionService.swift`, `AppGroup.swift`, `SchemaV1.swift`, `TitheApp.swift`, `DashboardView.swift` — confirmed patterns

### Secondary (MEDIUM confidence)
- [Apple Developer Forums thread/742131 — Multiple Days Schedules](https://developer.apple.com/forums/thread/742131) — weekday component + repeats:true confirmed working for weekly recurrence; one schedule per day-of-week workaround
- [swiftwithmajid.com — Background tasks in SwiftUI](https://swiftwithmajid.com/2022/07/06/background-tasks-in-swiftui/) — `.backgroundTask(.appRefresh)` modifier, rescheduling pattern
- [DeviceActivityCenter.MonitoringError.excessiveActivities](https://developer.apple.com/documentation/deviceactivity/deviceactivitycenter/monitoringerror/excessiveactivities) — confirmed 20-activity cap throws this error
- [Filip Němeček — EKCalendarChooser with SwiftUI](https://nemecek.be/blog/39/how-to-use-ekcalendarchooser-with-swiftui) — UIViewControllerRepresentable wrapper pattern, UINavigationController wrapping requirement

### Tertiary (LOW confidence)
- WebSearch synthesis — BGAppRefreshTask minimum ~15 minute practical interval (iOS throttles based on usage patterns; cannot be guaranteed)
- WebSearch synthesis — EKEventStore non-Sendable behavior in Swift Concurrency contexts (project is on Swift 5.x per Firebase 11.x pin; not immediately blocking)

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — all frameworks are Apple system frameworks with stable APIs; existing codebase already uses FamilyControls + DeviceActivity
- Architecture: HIGH — patterns derived from existing codebase + official docs
- DeviceActivitySchedule recurring behavior: MEDIUM — weekday + repeats:true pattern confirmed by forums but Apple has not published an explicit DateComponents compatibility matrix; test on device before shipping
- BGAppRefreshTask throttling: MEDIUM — 15-minute minimum is documented behavior but iOS throttles unpredictably; foreground rescan is mandatory fallback
- Pitfalls: HIGH — NSCalendarsFullAccessUsageDescription requirement is documented iOS 17 breaking change; other pitfalls derived from codebase analysis

**Research date:** 2026-04-06
**Valid until:** 2026-07-06 (stable APIs; re-check if targeting iOS 18+ features)
