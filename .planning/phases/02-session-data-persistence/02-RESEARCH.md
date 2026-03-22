# Phase 2: Session Data Persistence - Research

**Researched:** 2026-03-22
**Domain:** iOS session recording, UserDefaults persistence, stat computation, session presets UX
**Confidence:** HIGH

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- Keep existing 3-card layout (Streak / Sessions / Focus) — wire to real data instead of mocks
- Remove weekly bar chart — `weeklyActivitySection` and `WeeklyEntry` struct both go
- Focus hours displayed as hours + minutes format ("12h 30m")
- Presets accessible from both Dashboard (quick-select pills below timer) and management screen in Settings
- Dashboard shows most recent 3 presets; full list with edit/delete in Settings
- User-named presets ("Deep Work", "Morning Focus") — user types a name when saving
- Unlimited presets allowed
- Streak rule: only fully completed sessions (timer reached zero) count. At least one per day to maintain.
- Early exit: recorded with actual duration + outcome "early_exit" — counts toward total sessions but NOT streak

### Claude's Discretion
- Zero-state Dashboard presentation
- Preset save moment (before session, after session, or both)
- Whether early-exit time counts toward total focus hours
- System interruption outcome classification ("early_exit" strict or separate "interrupted" lenient)

### Deferred Ideas (OUT OF SCOPE)
- Onboarding design/copy edits — batch to Phase 7
- Weekly activity chart with real data — removed entirely for now
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| SESS-01 | Every focus session is recorded with start time, end time, duration, selected apps, and outcome (completed/early-exit) | `SessionStore` using JSON-encoded `[FocusSession]` array in App Group UserDefaults; `FocusSession` struct defined below |
| SESS-02 | Dashboard displays real streak count (consecutive days with at least one completed session) | `SessionStore.computeStreak()` method using calendar day comparison on completed sessions only |
| SESS-03 | Dashboard displays real total sessions and total focus hours (replacing mock data) | `SessionStore.totalSessions`, `SessionStore.totalFocusMinutes` — replaces `mockStreak`, `mockTotalSessions`, `mockTotalHours` |
| SESS-04 | User can save a session preset (blocked apps + duration) for one-tap repeat | `PresetStore` with JSON-encoded `[SessionPreset]`; preset pills on Dashboard + management in Settings |
| SESS-05 | Session preferences from Screen6 (blocked apps, duration) persist across app launches | `SessionPreferencesStore` with two App Group keys for `focusDurationMinutes` (Int) and `selectedAppNames` (Data/JSON) |
</phase_requirements>

---

## Summary

Phase 2 builds the data layer for Tithe's focus sessions. The prior research (STACK.md) confirmed that UserDefaults (App Group) is the right choice — not CoreData, not SwiftData. This phase creates three new per-domain stores following the established `OnboardingStore` pattern: `SessionStore` (session history and computed stats), `PresetStore` (saved presets), and `SessionPreferencesStore` (last-used duration + app selection for SESS-05). All three stores use `AppGroup.defaults` and `AppGroup.Keys`, conforming exactly to the patterns from Phase 1.

The `DashboardView` changes are surgical: remove `mockStreak`, `mockTotalSessions`, `mockTotalHours`, remove `weeklyActivitySection` and `WeeklyEntry`, inject a `SessionStore` object, and add preset pills below the countdown ring. The `startSession()` and `stopSession()` methods gain session-recording calls. A new `SessionStore` class (ObservableObject, not struct) drives the view reactively.

**Primary recommendation:** Three stores (SessionStore, PresetStore, SessionPreferencesStore) + DashboardView wiring. No new dependencies. Stay on UserDefaults/App Group throughout.

---

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| UserDefaults (App Group) | Native iOS 17+ | All session/preset/preference persistence | Confirmed in STACK.md research. Extension-safe, no migration risk, scalar and JSON-blob data fits perfectly. |
| Foundation (JSONEncoder/JSONDecoder) | Native | Encode/decode session arrays and preset arrays as `Data` blobs | Already used for `LinkedAccount` and `DonationResult` in Phase 1 stores. Pattern established. |
| SwiftUI + Combine | Native | `SessionStore` as ObservableObject, `@Published` stats re-render Dashboard automatically | Matches established `BankConnectionService`/`DonationService` patterns. |

### No New Dependencies

Phase 2 requires zero new SPM packages. All primitives exist: `Foundation`, `SwiftUI`, `Combine`, `UserDefaults`.

---

## Architecture Patterns

### Recommended New File Structure

```
Tithe/Services/
├── SessionStore.swift          # ObservableObject; session history + computed stats
├── PresetStore.swift           # struct; save/load/clear presets array
├── SessionPreferencesStore.swift  # struct; save/load last-used duration + apps
Tithe/Views/
├── PresetPillsRow.swift        # Reusable pill row for Dashboard + Settings
Tithe/Screens/
├── PresetsManagementView.swift # Full preset list in Settings
```

### New AppGroup Keys (additions to AppGroup.Keys)

```swift
// MARK: Session

/// Data (JSON-encoded [FocusSession]) — full session history
static let sessionHistory = "tithe.session.history"

// MARK: Session Preferences

/// Int — last-used focus duration in minutes
static let focusDurationMinutes = "tithe.session.focusDurationMinutes"

/// Data (JSON-encoded [String]) — last-used blocked app names
static let selectedAppNames = "tithe.session.selectedAppNames"

// MARK: Presets

/// Data (JSON-encoded [SessionPreset]) — user-saved presets
static let presets = "tithe.preset.presets"
```

### Pattern 1: FocusSession Model

```swift
// Codable struct stored as JSON blob in App Group
struct FocusSession: Codable, Identifiable {
    let id: UUID
    let startedAt: Date
    let endedAt: Date
    let durationSeconds: Int      // actual elapsed, not target
    let targetDurationSeconds: Int
    let selectedAppNames: [String]
    let outcome: SessionOutcome
}

enum SessionOutcome: String, Codable {
    case completed    // timer reached zero — counts toward streak
    case earlyExit    // user tapped End Session before zero
    case interrupted  // system interruption (crash, call, restart)
}
```

**Discretion resolutions (embedded here for planner):**

- **Early-exit time toward focus hours:** YES — count actual elapsed time. Rationale: the user DID focus for that time. Excluding it would make the stat feel punitive and inaccurate. "12h 30m" should reflect real attention time, not just completed session time.
- **System interruption classification:** Use `interrupted` (lenient). Rationale: the user lost a session through no fault of their own. Treating crash/call as `earlyExit` triggers consequence flows they didn't earn. `interrupted` is neither `completed` (no streak) nor `earlyExit` (no consequence). Technically feasible: detect via `scenePhase` transitions + timer state on foreground restore.
- **Zero state Dashboard:** Display stat cards with "0" values (no placeholder art). Use the subtitle line to guide: "Start your first session." in `subtitleLine` when `totalSessions == 0`. Brand voice: composed, not cheerleader. No onboarding-style illustrations in the Dashboard.
- **Preset save moment:** After session completion only. Rationale: saving before starting a session that the user hasn't validated feels premature. After completion, the session is proven — ideal moment to offer "Save this as a preset?" with the session name pre-populated as the duration (e.g. "60 min session"). Before starting is available as a secondary path in Dashboard (user selects preset pills).

### Pattern 2: SessionStore (ObservableObject)

```swift
// Source: follows BankConnectionService/DonationService pattern in codebase
class SessionStore: ObservableObject {

    @Published private(set) var sessions: [FocusSession] = []

    init() { sessions = load() }

    // MARK: - Write

    func record(_ session: FocusSession) {
        sessions.append(session)
        save()
    }

    // MARK: - Computed Stats

    var totalSessions: Int { sessions.count }

    var totalFocusMinutes: Int {
        sessions.reduce(0) { $0 + $1.durationSeconds } / 60
    }

    var focusHoursFormatted: String {
        let totalMinutes = totalFocusMinutes
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours == 0 { return "\(minutes)m" }
        if minutes == 0 { return "\(hours)h" }
        return "\(hours)h \(minutes)m"
    }

    var streak: Int {
        computeStreak()
    }

    // MARK: - Streak Logic

    private func computeStreak() -> Int {
        let completedDays = sessions
            .filter { $0.outcome == .completed }
            .map { Calendar.current.startOfDay(for: $0.endedAt) }
        let uniqueDays = Set(completedDays).sorted(by: >)  // newest first

        guard !uniqueDays.isEmpty else { return 0 }

        var streak = 0
        var checkDay = Calendar.current.startOfDay(for: Date())

        for day in uniqueDays {
            if day == checkDay {
                streak += 1
                checkDay = Calendar.current.date(byAdding: .day, value: -1, to: checkDay)!
            } else if day < checkDay {
                break  // gap found
            }
        }
        return streak
    }

    // MARK: - Persistence

    private func save() {
        guard let data = try? JSONEncoder().encode(sessions) else { return }
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.sessionHistory)
    }

    private func load() -> [FocusSession] {
        guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.sessionHistory),
              let decoded = try? JSONDecoder().decode([FocusSession].self, from: data)
        else { return [] }
        return decoded
    }

    func clear() {
        sessions = []
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionHistory)
    }
}
```

### Pattern 3: PresetStore (struct, save/load/clear)

```swift
struct SessionPreset: Codable, Identifiable {
    let id: UUID
    var name: String                  // user-typed, e.g. "Deep Work"
    var durationMinutes: Int
    var selectedAppNames: [String]
    var lastUsedAt: Date?             // for ordering "most recent 3"
}

struct PresetStore {
    func save(_ presets: [SessionPreset]) {
        guard let data = try? JSONEncoder().encode(presets) else { return }
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.presets)
    }

    func load() -> [SessionPreset] {
        guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.presets),
              let decoded = try? JSONDecoder().decode([SessionPreset].self, from: data)
        else { return [] }
        return decoded
    }

    func clear() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.presets)
    }
}
```

### Pattern 4: SessionPreferencesStore (struct)

```swift
struct SessionPreferencesStore {

    func saveDuration(_ minutes: Int) {
        AppGroup.defaults.set(minutes, forKey: AppGroup.Keys.focusDurationMinutes)
    }

    func loadDuration() -> Int? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.focusDurationMinutes) != nil else { return nil }
        return AppGroup.defaults.integer(forKey: AppGroup.Keys.focusDurationMinutes)
    }

    func saveSelectedApps(_ names: [String]) {
        guard let data = try? JSONEncoder().encode(names) else { return }
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.selectedAppNames)
    }

    func loadSelectedApps() -> [String]? {
        guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.selectedAppNames),
              let names = try? JSONDecoder().decode([String].self, from: data)
        else { return nil }
        return names
    }

    func clear() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.focusDurationMinutes)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedAppNames)
    }
}
```

### Pattern 5: DashboardView Wiring

**What changes in DashboardView:**

```swift
// ADD: inject SessionStore
@StateObject private var sessionStore = SessionStore()

// REPLACE mock computed vars with real ones:
// mockStreak → sessionStore.streak
// mockTotalSessions → sessionStore.totalSessions
// mockTotalHours → sessionStore.focusHoursFormatted

// MODIFY statsRow:
statCard(label: "Streak", value: "\(sessionStore.streak)", unit: "days")
statCard(label: "Sessions", value: "\(sessionStore.totalSessions)", unit: "total")
statCard(label: "Focus", value: sessionStore.focusHoursFormatted, unit: "")

// MODIFY startSession() — capture session start:
@State private var sessionStartedAt: Date?

private func startSession() {
    sessionStartedAt = Date()
    elapsedSeconds = 0
    isSessionActive = true
    // ... existing timer setup
}

// MODIFY stopSession() — record session:
private func stopSession(outcome: SessionOutcome = .earlyExit) {
    timer?.invalidate()
    timer = nil
    isSessionActive = false

    if let start = sessionStartedAt {
        let session = FocusSession(
            id: UUID(),
            startedAt: start,
            endedAt: Date(),
            durationSeconds: Int(elapsedSeconds),
            targetDurationSeconds: focusDurationMinutes * 60,
            selectedAppNames: Array(selectedApps),
            outcome: outcome
        )
        sessionStore.record(session)
        sessionStartedAt = nil
        SessionPreferencesStore().saveDuration(focusDurationMinutes)
        SessionPreferencesStore().saveSelectedApps(Array(selectedApps))
    }
}

// Natural completion — call with .completed:
// In the timer block when elapsedSeconds >= totalSeconds:
//   stopSession(outcome: .completed)
//   NotificationService.shared.fireSessionComplete()

// REMOVE:
// mockStreak, mockTotalSessions, mockTotalHours
// weeklyActivitySection computed var
// weeklyData computed var
// barHeight(for:) helper
// weeklyActivitySection call in body VStack

// REMOVE WeeklyEntry struct (end of DashboardView.swift)
```

### Pattern 6: Preset Pills on Dashboard

```swift
// New private var in DashboardView — appears below countdownRingSection in body
private var presetPillsRow: some View {
    let recentPresets = PresetStore().load()
        .sorted { ($0.lastUsedAt ?? .distantPast) > ($1.lastUsedAt ?? .distantPast) }
        .prefix(3)

    return Group {
        if recentPresets.isEmpty {
            EmptyView()  // no pills until user has saved at least one preset
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Array(recentPresets)) { preset in
                        Button(preset.name) {
                            applyPreset(preset)
                        }
                        .font(.custom("Inter-Medium", size: 13))
                        .foregroundColor(primaryText)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(surfaceColor)
                        .cornerRadius(24)
                    }
                }
                .padding(.horizontal, 24)
            }
        }
    }
}

private func applyPreset(_ preset: SessionPreset) {
    focusDurationMinutes = preset.durationMinutes
    selectedApps = Set(preset.selectedAppNames)
    // update lastUsedAt
    var presets = PresetStore().load()
    if let idx = presets.firstIndex(where: { $0.id == preset.id }) {
        presets[idx].lastUsedAt = Date()
        PresetStore().save(presets)
    }
}
```

### Anti-Patterns to Avoid

- **Do not compute streak by counting days in a loop over all sessions.** Use `Set<Date>` of calendar days for O(n) uniqueness, then sort and check consecutive days. The approach above is correct.
- **Do not put SessionStore as a struct.** It must be `class: ObservableObject` so `@Published var sessions` triggers SwiftUI re-renders when a session is recorded.
- **Do not decode sessionHistory inside DashboardView.** All persistence logic lives in SessionStore. DashboardView only reads `sessionStore.streak`, `sessionStore.totalSessions`, etc.
- **Do not use `Date()` for streak day boundaries without `Calendar.current.startOfDay`.** Raw `Date` comparison fails across time zones — always normalize to start-of-day.
- **Do not save presets from Screen6.** Screen6 is onboarding; it doesn't write to PresetStore. Preferences (duration, apps) go to SessionPreferencesStore.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| JSON encoding of session/preset arrays | Custom serialization | `JSONEncoder` / `JSONDecoder` | Codable handles nested types, dates, optionals correctly. Foundation built-in. |
| Date calendar math | Manual day arithmetic | `Calendar.current.startOfDay(for:)` + `Calendar.current.date(byAdding:)` | DST, leap years, locale differences — Calendar handles all of these correctly. |
| Reactive Dashboard updates | Manual refresh | `@Published` on `SessionStore.sessions` + `@StateObject` in DashboardView | Combine/SwiftUI pipeline handles this. No manual notification needed. |

---

## Common Pitfalls

### Pitfall 1: Streak Counts Sessions Instead of Days

**What goes wrong:** Streak becomes total completed sessions, not consecutive calendar days.
**Why it happens:** Looping over sessions and counting without deduplicating by calendar day.
**How to avoid:** Extract unique `startOfDay` dates from completed sessions using `Set`. Then walk backward from today checking each consecutive day.
**Warning signs:** Streak increments by more than 1 when user completes two sessions in one day.

### Pitfall 2: `focusDurationMinutes` State Not Restored on App Launch

**What goes wrong:** Dashboard resets to 25-minute default on every launch, ignoring the user's previous session setting.
**Why it happens:** `@State private var focusDurationMinutes: Int = 25` — `@State` is ephemeral.
**How to avoid:** In DashboardView's `.onAppear`, read `SessionPreferencesStore().loadDuration()` and apply. Also read `selectedApps`.
**Warning signs:** Duration and app selection always revert to defaults after backgrounding and returning.

### Pitfall 3: WeeklyEntry Removal Leaves Dead Code

**What goes wrong:** Removing `weeklyActivitySection` from the body but leaving `weeklyData`, `barHeight(for:)`, and `WeeklyEntry` struct — compiler warnings pile up, next developer is confused.
**How to avoid:** Remove all four: the `weeklyActivitySection` call in body, the `weeklyActivitySection` computed var, `weeklyData`, `barHeight(for:)`, and the `WeeklyEntry` struct at the bottom of the file.

### Pitfall 4: UserDefaults Data Key vs. String Key Mismatch

**What goes wrong:** Storing an array as `Data` (JSON) but reading it back with `AppGroup.defaults.string(forKey:)` or `AppGroup.defaults.stringArray(forKey:)`.
**How to avoid:** For `[FocusSession]`, `[SessionPreset]`, and `[String]` (selectedAppNames): always encode to `Data` with `JSONEncoder`, store with `.set(data, forKey:)`, read back with `.data(forKey:)`, decode with `JSONDecoder`.

### Pitfall 5: `@StateObject` vs `@ObservedObject` for SessionStore

**What goes wrong:** Using `@ObservedObject var sessionStore = SessionStore()` in DashboardView — SwiftUI may recreate the store on re-render, losing in-memory session state.
**How to avoid:** Use `@StateObject private var sessionStore = SessionStore()`. SwiftUI owns the lifecycle. If DashboardView needs to receive SessionStore from a parent (e.g., for testing), inject via init parameter with `@ObservedObject`.

### Pitfall 6: Saving Preset Before User Has Named It

**What goes wrong:** Auto-saving a preset immediately after session completion without the user providing a name — generates nameless presets that clutter the list.
**How to avoid:** Show a post-session sheet or inline prompt with a pre-filled name suggestion (e.g., "60 min session") and a "Save as preset" button. User must confirm name before saving. Don't auto-save.

---

## Code Examples

### Stat Card — Focus Hours Format

```swift
// "12h 30m" format for Focus stat card
// Source: Derived from CONTEXT.md decision + standard formatting pattern
var focusHoursFormatted: String {
    let totalMinutes = totalFocusMinutes
    let hours = totalMinutes / 60
    let minutes = totalMinutes % 60
    if hours == 0 && minutes == 0 { return "0m" }
    if hours == 0 { return "\(minutes)m" }
    if minutes == 0 { return "\(hours)h" }
    return "\(hours)h \(minutes)m"
}
```

### Zero State Subtitle

```swift
// DashboardView.subtitleLine — contextual guidance when no sessions exist
private var subtitleLine: String {
    if isSessionActive { return "Your session is in progress." }
    if sessionStore.totalSessions == 0 { return "Start your first session." }
    return "Your attention is yours to direct."
}
```

### Session Record on Natural Completion

```swift
// Inside timer callback in DashboardView.startSession()
timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
    if self.elapsedSeconds < self.totalSeconds {
        self.elapsedSeconds += 1
    } else {
        self.stopSession(outcome: .completed)
        NotificationService.shared.fireSessionComplete()
    }
}
```

### Preset Persistence — Save After Session

```swift
// Post-session sheet action: user confirms name and taps "Save"
func savePreset(name: String, durationMinutes: Int, appNames: [String]) {
    var presets = PresetStore().load()
    let preset = SessionPreset(
        id: UUID(),
        name: name,
        durationMinutes: durationMinutes,
        selectedAppNames: appNames,
        lastUsedAt: nil
    )
    presets.append(preset)
    PresetStore().save(presets)
}
```

---

## State of the Art

| Old Approach | Current Approach | Impact |
|--------------|------------------|--------|
| Mock data hardcoded in DashboardView | SessionStore with real UserDefaults persistence | Dashboard shows real stats |
| No session recording | `sessionStore.record()` called in `stopSession()` | SESS-01 fulfilled |
| No preset concept | `PresetStore` + pills on Dashboard | SESS-04 fulfilled |
| Ephemeral `focusDurationMinutes` @State | SessionPreferencesStore persisted to App Group | SESS-05 fulfilled |
| `WeeklyEntry` / bar chart | Removed entirely | Cleaner Dashboard, deferred data problem |

**Confirmed removed:**
- `WeeklyEntry` struct — deleted, deferred requirement
- `weeklyActivitySection` — deleted, deferred requirement
- `mockStreak`, `mockTotalSessions`, `mockTotalHours` — replaced by SessionStore computed props

---

## Validation Architecture

> `nyquist_validation: true` — section included.

### Test Framework

| Property | Value |
|----------|-------|
| Framework | XCTest (native) |
| Config file | `TitheTests` target in `Tithe.xcodeproj` |
| Quick run command | `xcodebuild test -project /Users/irelandmcgill/Tithe/Tithe.xcodeproj -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16e' -only-testing:TitheTests/SessionStoreTests 2>&1 | tail -20` |
| Full suite command | `xcodebuild test -project /Users/irelandmcgill/Tithe/Tithe.xcodeproj -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16e' 2>&1 | tail -20` |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| SESS-01 | `SessionStore.record()` persists and reloads session | unit | `...only-testing:TitheTests/SessionStoreTests/testRecordAndReload` | ❌ Wave 0 |
| SESS-01 | `FocusSession` encodes/decodes correctly | unit | `...only-testing:TitheTests/SessionStoreTests/testSessionCodable` | ❌ Wave 0 |
| SESS-02 | Streak = 0 when no completed sessions | unit | `...only-testing:TitheTests/SessionStoreTests/testStreakZeroWithNoCompleted` | ❌ Wave 0 |
| SESS-02 | Streak = 1 when one completed session today | unit | `...only-testing:TitheTests/SessionStoreTests/testStreakOneToday` | ❌ Wave 0 |
| SESS-02 | Streak breaks on gap day | unit | `...only-testing:TitheTests/SessionStoreTests/testStreakBreaksOnGap` | ❌ Wave 0 |
| SESS-02 | Early exit does not count toward streak | unit | `...only-testing:TitheTests/SessionStoreTests/testEarlyExitExcludedFromStreak` | ❌ Wave 0 |
| SESS-03 | `totalSessions` counts all sessions regardless of outcome | unit | `...only-testing:TitheTests/SessionStoreTests/testTotalSessionsCountsAll` | ❌ Wave 0 |
| SESS-03 | `totalFocusMinutes` sums actual elapsed time | unit | `...only-testing:TitheTests/SessionStoreTests/testTotalFocusMinutes` | ❌ Wave 0 |
| SESS-03 | `focusHoursFormatted` formats as "Xh Ym" | unit | `...only-testing:TitheTests/SessionStoreTests/testFocusHoursFormatted` | ❌ Wave 0 |
| SESS-04 | `PresetStore` save/load/clear round-trip | unit | `...only-testing:TitheTests/PresetStoreTests/testRoundTrip` | ❌ Wave 0 |
| SESS-04 | Preset `lastUsedAt` ordering works for Dashboard pills | unit | `...only-testing:TitheTests/PresetStoreTests/testRecentPresetOrdering` | ❌ Wave 0 |
| SESS-05 | `SessionPreferencesStore` persists duration and app names | unit | `...only-testing:TitheTests/SessionPreferencesStoreTests/testPersistAndReload` | ❌ Wave 0 |
| SESS-05 | Nil returned when nothing saved (not zero) | unit | `...only-testing:TitheTests/SessionPreferencesStoreTests/testNilWhenAbsent` | ❌ Wave 0 |

### Sampling Rate

- **Per task commit:** `xcodebuild test ... -only-testing:TitheTests/SessionStoreTests`
- **Per wave merge:** Full `xcodebuild test` suite (all 54 existing + new tests)
- **Phase gate:** Full suite green before `/gsd:verify-work`

### Wave 0 Gaps

- [ ] `TitheTests/SessionStoreTests.swift` — covers SESS-01, SESS-02, SESS-03
- [ ] `TitheTests/PresetStoreTests.swift` — covers SESS-04
- [ ] `TitheTests/SessionPreferencesStoreTests.swift` — covers SESS-05
- [ ] `Tithe/Models/FocusSession.swift` — model file (or top of SessionStore.swift if colocated)
- [ ] `Tithe/Models/SessionPreset.swift` — model file (or top of PresetStore.swift if colocated)

*(No framework install needed — `TitheTests` target already exists with 54 passing tests from Phase 1)*

---

## Open Questions

1. **Screen6 app selection uses string names, not FamilyActivitySelection tokens**
   - What we know: `selectedApps: Set<String>` in `Screen6_FirstSession` stores app names like "Instagram", "TikTok". Phase 4 will need real `FamilyActivitySelection` tokens for actual blocking.
   - What's unclear: Should Phase 2 persist app names as strings (current) or start adopting the serialized token format?
   - Recommendation: Persist as `[String]` names in Phase 2. Phase 4 will introduce `FamilyActivitySelection` and will need its own serialization key. Don't conflate the two — they serve different purposes (display vs. enforcement).

2. **Where does post-session "Save as preset?" prompt live?**
   - What we know: User context says preset save moment is Claude's discretion.
   - Recommendation: A `.sheet` presented from DashboardView immediately after `stopSession(outcome: .completed)`. Dismiss the timer ring, show a brief success state, then offer the save prompt. Simple `TextField` for name + confirm button. Skip button dismisses without saving.

3. **PresetsManagementView integration point in Settings**
   - What we know: CONTEXT.md says "full list with edit/delete in Settings". SettingsView already exists (referenced in DashboardView NavigationLink).
   - What's unclear: Whether SettingsView has a NavigationStack or is a flat scroll.
   - Recommendation: Read SettingsView before implementing. Add a `NavigationLink` row for "Presets" that pushes `PresetsManagementView`. Plan task should include reading SettingsView first.

---

## Sources

### Primary (HIGH confidence)
- Phase 1 SUMMARY (01-01-SUMMARY.md) — established store patterns, AppGroup keys, test infrastructure
- AppGroup.swift (codebase) — confirmed key naming convention `tithe.domain.field`, `AppGroup.defaults` accessor
- OnboardingStore.swift (codebase) — canonical save/load/clear pattern for this project
- DashboardView.swift (codebase) — confirmed exact mock vars to replace (lines 253-255), statsRow structure, startSession/stopSession shape
- `.planning/research/STACK.md` — confirmed UserDefaults over CoreData/SwiftData with documented rationale
- `.planning/config.json` — `nyquist_validation: true` confirmed

### Secondary (MEDIUM confidence)
- CONTEXT.md decisions section — user-locked decisions form the constraint envelope
- REQUIREMENTS.md SESS-01 through SESS-05 — canonical requirement text

### Tertiary (LOW confidence)
- None — all claims derived from codebase inspection or locked project decisions

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — confirmed by prior STACK.md research and Phase 1 implementation
- Architecture: HIGH — store patterns directly derived from existing OnboardingStore, LinkedAccountStore
- Pitfalls: HIGH — derived from direct code inspection (DashboardView, Screen6) and established Swift/iOS patterns
- Validation: HIGH — test infrastructure exists, test file list derived from requirements

**Research date:** 2026-03-22
**Valid until:** 2026-04-22 (stable domain — native iOS, no fast-moving dependencies)
