# Phase 4: Focus Enforcement - Research

**Researched:** 2026-03-24
**Domain:** Family Controls (DeviceActivity, ManagedSettings, ShieldAction), App Group cross-process communication, permission revocation detection
**Confidence:** MEDIUM-HIGH — API shape confirmed via official docs; several runtime behaviors have known bugs documented by Apple Developer Forums and practitioners.

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

- **Shield appearance:** Full-bleed luxury lifestyle photography (architectural details, leather textures, club interiors, coffee on marble), 10-15 bundled curated photos shipped in app bundle, rotated randomly per session. Static consequence text overlay: "If you leave: $25 to savings" (no timer, no countdown). Tithe logo wordmark. Two Apple-standard shield buttons: "Stay Focused" (primary) and "Take My Tithe" (secondary).
- **Early exit flow (two-gate):** Gate 1: user taps "Take My Tithe" on shield → ShieldActionExtension writes `earlyExitRequested = true` to App Group → removes shields. Gate 2: Tithe app detects flag on foreground → shows 7-second hold + decision screen. Decision: "Pay My Tithe" (triggers consequence) or "Stay Focused" (re-applies shields). ActiveSessionView shows NO exit button — exit only through the shield.
- **Permission revocation — 3-strike system:** Strike 1-3: warning + re-authorization prompt "You've used X of 3 chances." After 3 strikes: consequence triggers automatically + "membership revoked" messaging. Account locked until re-authorization + consequence completion. Strike count persisted in App Group UserDefaults.
- **Re-authorization:** Blocking full-screen modal on app launch when permission is revoked. Single button: "Enable Access" → triggers `AuthorizationCenter.shared.requestAuthorization`.
- **App selection:** Apple's native FamilyActivityPicker. App selection saved as part of presets. FamilyActivitySelection serialized to App Group for extension access.

### Claude's Discretion

- Shield photo selection/rotation logic
- Exact animation timing for 7-second hold progress ring
- Strike counter reset policy (per-session, per-day, or lifetime)
- Extension memory optimization within 5MB Jetsam limit
- DeviceActivitySchedule configuration (one-shot vs repeating)

### Deferred Ideas (OUT OF SCOPE)

- Dynamic photos from Unsplash API (network dependency too risky for extensions)
- User-uploaded shield photos from camera roll
- Custom shield animations (Apple restricts shield UI to basic configuration)
- Social accountability features (sharing focus streaks)
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| FOCUS-01 | Selected apps are blocked for the session duration via ManagedSettingsStore | DeviceActivityMonitorExtension.intervalDidStart reads FamilyActivitySelection from App Group, applies ManagedSettingsStore shields. Named store pattern required. |
| FOCUS-04 | App detects when user ends a focus session before the timer completes (early exit) | Two-gate: ShieldActionExtension writes App Group flag → main app reads on foreground via scenePhase. Also applies to new ShieldActionExtension target (does not exist yet). |
| FOCUS-05 | App detects revoked Screen Time / Family Controls permission and prompts re-authorization before session start | authorizationStatus Combine publisher is the detection mechanism, but has documented false-positive bugs. Polling on scenePhase change is the reliable fallback. Strike system persisted in App Group. |
</phase_requirements>

---

## Summary

Phase 4 wires real Family Controls enforcement into the session flow that Phase 3 built. The app already has `DeviceActivityMonitorExtension` and `ShieldConfigExtension` stubs. The main work is: (1) filling in the extension implementations with real ManagedSettings calls, (2) adding a new `ShieldActionExtension` target that handles the two-gate early exit flow, (3) integrating `FamilyActivityPicker` to replace the text-field app selection in `SessionSetupView`, and (4) implementing the permission revocation strike system.

The entitlement is confirmed approved — all three targets already have `com.apple.developer.family-controls` and the App Group configured. `FamilyActivitySelection` can be serialized via `JSONEncoder`/`JSONDecoder` (it conforms to `Codable`) and stored in the App Group. The biggest implementation risks are: `intervalDidEnd` not firing reliably when `stopMonitoring` is called programmatically (confirmed bug), `authorizationStatus` not reflecting revocation in real time (confirmed bug), and the `DeviceActivitySchedule` `DateComponents` format mattering more than the docs imply.

**Primary recommendation:** Build shield enforcement using the named `ManagedSettingsStore(named: .titheSession)` pattern. Apply shields in both `intervalDidStart` AND immediately from `SessionService.startSession()` as a belt-and-suspenders guard. The extension is the authoritative blocker, but the main app applying them first prevents the race where the extension callback is delayed.

---

## What Already Exists (Critical Context)

Before planning tasks, understand what Phase 3 and prior phases delivered:

| File | Status | Relevant to Phase 4 |
|------|--------|---------------------|
| `DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.swift` | Stub — empty `intervalDidStart`, stub `intervalDidEnd` that calls `clearAllSettings()` on an anonymous store | Needs full implementation with named store + App Group reads |
| `ShieldConfigExtension/ShieldConfigurationProvider.swift` | Implemented with branded UI and quote rotation | Phase 5 owns the luxury photo overhaul; Phase 4 leaves this largely intact |
| `Tithe/AppGroup.swift` | Complete — all keys defined, `AppGroup.defaults` accessor available | Need to add new keys: `earlyExitRequested`, `strikeCount`, `blockedAppsData` (FamilyActivitySelection encoded) |
| `Tithe/Services/SessionService.swift` | Complete — `startSession()`, `confirmEarlyExit()`, `reconcile()` all work | Need to add: `DeviceActivityCenter.startMonitoring()` call, `ManagedSettingsStore` application, App Group flag polling on foreground |
| `Tithe/Screens/SessionSetupView.swift` | Has text-field app entry (manual app names) — no real `FamilyActivityPicker` | Needs `FamilyActivityPicker` sheet integration; manual text entry removed |
| `Tithe/Screens/ActiveSessionView.swift` | Has "Take My Tithe" button that calls `sessionService.confirmEarlyExit()` directly | Per locked decision, the ONLY exit path is through the shield. The in-app "Take My Tithe" button must be removed. Exit only via shield tap → App Group flag → Gate 2 in main app. |
| `TitheTests/` | XCTest suite with `SessionServiceTests`, `SessionStoreTests`, etc. | New tests needed for permission check and App Group flag round-trip |

**Critical gap discovered:** `ActiveSessionView` currently has a "Take My Tithe" button that calls `sessionService.confirmEarlyExit()` directly. Per the locked decision, this must be removed — the only early exit path is via the shield.

---

## Standard Stack

### Core (all system frameworks — no new SPM dependencies)

| Framework | Version | Purpose | Why |
|-----------|---------|---------|-----|
| FamilyControls | iOS 17+ | Authorization + `FamilyActivityPicker` | Entrypoint for Screen Time API; entitlement already approved |
| DeviceActivity | iOS 17+ | `DeviceActivityCenter.startMonitoring()` + `DeviceActivityMonitorExtension` callbacks | Schedules the enforcement window, fires `intervalDidStart`/`intervalDidEnd` |
| ManagedSettings | iOS 17+ | `ManagedSettingsStore` — applies/removes app shields | The only non-MDM app blocking mechanism on iOS |
| ManagedSettingsUI | iOS 17+ | `ShieldActionDelegate` in new `ShieldActionExtension` | Handles button taps on the shield overlay |

**No new SPM packages required.** All frameworks are system-supplied.

### New Extension Target Required

A `ShieldActionExtension` target does not exist in the project. It must be added in Xcode (File > New Target > Shield Action Extension). This target needs:
- `com.apple.developer.family-controls` entitlement
- `group.com.takeyourtithe.tithe` App Group
- A class subclassing `ShieldActionDelegate`

---

## Architecture Patterns

### Pattern 1: Named ManagedSettingsStore (established from prior research)

Always use a named store to scope restrictions and prevent conflicts with anonymous stores:

```swift
// Source: Apple WWDC22 + ARCHITECTURE.md confirmed pattern
extension ManagedSettingsStore.Name {
    static let titheSession = Self("tithe.focus.session")
}

// In DeviceActivityMonitorExtension:
let store = ManagedSettingsStore(named: .titheSession)
store.shield.applications = selection.applicationTokens
store.shield.applicationCategories = selection.categoryTokens

// Remove on end:
ManagedSettingsStore(named: .titheSession).clearAllSettings()
```

### Pattern 2: Belt-and-Suspenders Shield Application

Apply ManagedSettings from BOTH the main app (immediately) AND the extension (on `intervalDidStart`) to guard against callback delivery delays:

```swift
// In SessionService.startSession() — main app applies immediately:
func startSession(selection: FamilyActivitySelection, durationMinutes: Int) throws {
    // 1. Encode and write FamilyActivitySelection to App Group
    let data = try JSONEncoder().encode(selection)
    AppGroup.defaults.set(data, forKey: AppGroup.Keys.blockedAppsData)

    // 2. Apply shields immediately from main app
    let store = ManagedSettingsStore(named: .titheSession)
    store.shield.applications = selection.applicationTokens
    store.shield.applicationCategories = selection.categoryTokens

    // 3. Write session state
    AppGroup.defaults.set(true, forKey: AppGroup.Keys.sessionIsActive)
    AppGroup.defaults.removeObject(forKey: AppGroup.Keys.earlyExitRequested)

    // 4. Start monitoring (extension will also apply on intervalDidStart)
    try DeviceActivityCenter().startMonitoring(
        DeviceActivityName("tithe.focus.session"),
        during: makeSchedule(durationMinutes: durationMinutes)
    )
}
```

### Pattern 3: DeviceActivitySchedule with Full Date Components (one-shot)

For one-shot sessions, use full date+time components with `repeats: false`. Do NOT mix time-only components for one boundary and full date components for the other — this causes `intervalDidStart` to not fire:

```swift
// Source: Apple Developer Forums thread/729841 — confirmed working pattern
func makeSchedule(durationMinutes: Int) -> DeviceActivitySchedule {
    let now = Date()
    let end = now.addingTimeInterval(Double(durationMinutes * 60))
    let calendar = Calendar.current
    let fullComponents: Set<Calendar.Component> = [.era, .year, .month, .day, .hour, .minute, .second]

    return DeviceActivitySchedule(
        intervalStart: calendar.dateComponents(fullComponents, from: now),
        intervalEnd: calendar.dateComponents(fullComponents, from: end),
        repeats: false
    )
}
```

**Warning:** Mixing time-only start with full-date end (or vice versa) causes `intervalDidStart` to silently not fire.

### Pattern 4: FamilyActivitySelection Serialization

`FamilyActivitySelection` is `Codable`. Use `JSONEncoder`/`JSONDecoder` via the App Group container:

```swift
// Source: Apple Developer Forums thread/723841 — confirmed Codable conformance
// Write (main app, before startMonitoring):
let data = try JSONEncoder().encode(selection)
AppGroup.defaults.set(data, forKey: AppGroup.Keys.blockedAppsData)

// Read (extension — use raw UserDefaults, NOT @AppStorage):
if let data = UserDefaults(suiteName: AppGroup.suiteName)?.data(forKey: "tithe.session.blockedAppsData"),
   let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
    let store = ManagedSettingsStore(named: .titheSession)
    store.shield.applications = selection.applicationTokens
}
```

**Critical:** Never use `@AppStorage` inside the extension. Only `UserDefaults(suiteName:)` direct API. `@AppStorage` inside `DeviceActivityMonitor` crashes on iOS 17 with "Using kCFPreferencesAnyUser with a container is only allowed for System Containers."

### Pattern 5: ShieldActionExtension Two-Gate Flow

The `ShieldActionExtension` handles "Take My Tithe" (secondary button). It writes a flag to App Group and removes shields. The main app reads the flag on next foreground:

```swift
// ShieldActionExtension — subclasses ShieldActionDelegate
class TitheShieldActionExtension: ShieldActionDelegate {
    override func handle(
        action: ShieldAction,
        for application: ApplicationToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        switch action {
        case .primaryButtonPressed:
            // "Stay Focused" — dismiss the shield, return to blocked app
            completionHandler(.close)
        case .secondaryButtonPressed:
            // "Take My Tithe" — write early exit flag, remove shields
            let defaults = UserDefaults(suiteName: "group.com.takeyourtithe.tithe")
            defaults?.set(true, forKey: "tithe.session.earlyExitRequested")
            ManagedSettingsStore(named: .titheSession).clearAllSettings()
            completionHandler(.close)
        @unknown default:
            completionHandler(.defer)
        }
    }
}
```

The main app detects this flag in `TitheApp.onChange(scenePhase)` when `.active`:

```swift
// In TitheApp or SessionService.reconcile():
.onChange(of: scenePhase) { _, newPhase in
    if newPhase == .active {
        sessionService.reconcile()
        sessionService.checkEarlyExitFlag()  // new method
    }
}
```

`checkEarlyExitFlag()` reads `tithe.session.earlyExitRequested`, and if true while session is active, transitions the session phase to show Gate 2 (the 7-second hold + decision screen).

### Pattern 6: Permission Revocation Detection (Polling Fallback Required)

The Combine publisher on `AuthorizationCenter.shared.$authorizationStatus` has a confirmed bug: revocation while app is in foreground returns `.approved` falsely. The status only correctly reflects revocation on the NEXT cold launch, and even then shows `.notDetermined` instead of `.denied`.

**Strategy:** Combine publisher + scenePhase polling, with strike counting as the enforcement mechanism:

```swift
// Source: Apple Developer Forums thread/747915 — confirmed behavior
// In a FocusAuthorizationService (ObservableObject):
func startObservingAuthorization() {
    // Poll on each foreground since Combine fires incorrectly
    // The primary detection is: shields stop working (no extensions fire)
    // Secondary: check status on every .active scenePhase
}

func checkAuthorizationOnForeground() {
    let status = AuthorizationCenter.shared.authorizationStatus
    // .notDetermined or .denied means permission was revoked
    if status != .approved && sessionService.phase.isActive {
        handlePermissionRevocation()
    }
}
```

Because `authorizationStatus` is unreliable, the more reliable signal is detecting that the session ended without `intervalDidEnd` firing — i.e., the scheduled end has passed and `sessionIsActive` is still true in App Group but no shields are active. This is functionally equivalent to revocation detection for Phase 4 purposes.

### Recommended Project Structure Additions

```
DeviceActivityMonitorExtension/
├── DeviceActivityMonitorExtension.swift    # Fill in intervalDidStart/intervalDidEnd
└── (AppGroup.swift via target membership)  # Already shared

ShieldActionExtension/                      # NEW TARGET — must be created
├── ShieldActionExtension.swift             # TitheShieldActionExtension : ShieldActionDelegate
├── ShieldActionExtension.entitlements      # Family Controls + App Group
└── Info.plist

Tithe/
├── AppGroup.swift                          # Add new keys: earlyExitRequested, blockedAppsData, sessionIsActive, strikeCount
├── Services/
│   ├── SessionService.swift                # Add: startMonitoring, ManagedSettings, checkEarlyExitFlag
│   └── FocusAuthorizationService.swift     # NEW: authorization status + strike system
├── Screens/
│   ├── SessionSetupView.swift              # Replace text-field with FamilyActivityPicker
│   └── ActiveSessionView.swift             # Remove "Take My Tithe" button
└── Views/
    └── ReAuthorizationModalView.swift      # NEW: blocking full-screen re-auth prompt
```

### Anti-Patterns to Avoid

- **Anonymous ManagedSettingsStore:** `ManagedSettingsStore()` with no name causes conflicts. Always use `ManagedSettingsStore(named: .titheSession)`.
- **`@AppStorage` inside the extension:** Crashes on iOS 17. Use raw `UserDefaults(suiteName:)` only.
- **Relying solely on `intervalDidEnd` for early-exit cleanup:** `stopMonitoring()` does not reliably trigger `intervalDidEnd`. The main app must clear shields directly via `ManagedSettingsStore(named: .titheSession).clearAllSettings()` when the user confirms exit.
- **Triggering consequence from the extension:** The extension has a 5 MB Jetsam limit. Write a flag, let the main app handle everything.
- **Opening the main app from ShieldActionExtension:** No supported API exists. `UIApplication.shared.open()` is unavailable in extension context. The App Group flag is the only viable handoff pattern (confirmed by Apple Developer Forum thread/719905).
- **Mixed DateComponents format in DeviceActivitySchedule:** Start and end must use the same format (both full date+time, or both time-only). Mixing causes `intervalDidStart` to silently not fire.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| App blocking | Custom background daemon, MDM profiles | `ManagedSettings` `ManagedSettingsStore` | Only Apple-supported non-MDM blocking on iOS. No alternative exists. |
| App selection UI | Custom app picker with icons | `FamilyActivityPicker` | The only API that provides opaque `ApplicationToken` values required by ManagedSettings |
| Authorization request | Custom alert + Settings deep link | `AuthorizationCenter.shared.requestAuthorization(for: .individual)` | Required by Apple. Must use this exact API. |
| Shield button handling | SwiftUI overlay, notification tap | `ShieldActionDelegate` subclass in extension | The shield is a system overlay. Button taps must be handled in a `ShieldActionExtension`. |

---

## Common Pitfalls

### Pitfall 1: `intervalDidEnd` Does Not Fire When `stopMonitoring()` Is Called
**What goes wrong:** When the user confirms early exit, `SessionService` calls `DeviceActivityCenter().stopMonitoring()`. The extension's `intervalDidEnd` callback may not fire — this is a confirmed iOS bug. Result: shields stay applied after an intentional early exit.
**Prevention:** Always clear `ManagedSettingsStore(named: .titheSession)` directly from the main app on early exit confirmation, do not rely on the extension callback to lift shields.
**Confidence:** HIGH — Confirmed in multiple Apple Developer Forum threads (thread/746416, thread/819242).

### Pitfall 2: `authorizationStatus` Returns `.approved` After Revocation
**What goes wrong:** User revokes Screen Time permission in Settings while app is in foreground. `AuthorizationCenter.shared.authorizationStatus` still returns `.approved`. Even after relaunch it returns `.notDetermined` instead of `.denied`.
**Prevention:** Don't rely on `authorizationStatus` alone. The functional signal is: session is marked active in App Group but `ManagedSettingsStore` has no active shields (they were cleared when Family Controls was revoked). Check authorization status on every `scenePhase == .active` transition using a try-catch on `requestAuthorization` to detect the actual state.
**Confidence:** HIGH — Confirmed by Apple Developer Forums thread/747915, reported as recently as iOS 18.3.1.

### Pitfall 3: `FamilyActivityPicker` Requires `@State var selection: FamilyActivitySelection`
**What goes wrong:** The picker binds to a `FamilyActivitySelection` value. If the binding is not properly wired into the preset save/load flow, selections are lost between sessions.
**Prevention:** On picker dismiss, serialize the selection via `JSONEncoder` and write to both App Group (for extensions) AND to the preset if a preset is active. The `SessionPreferencesStore` already persists app names as `[String]` — this needs to be replaced with the serialized `FamilyActivitySelection`.

### Pitfall 4: `ActiveSessionView` Exit Button Conflicts with Two-Gate Design
**What goes wrong:** `ActiveSessionView` currently has a "Take My Tithe" button that calls `sessionService.confirmEarlyExit()` directly, bypassing Gate 1 (the shield). Per the locked decision, exit is ONLY through the shield.
**Prevention:** Remove the "Take My Tithe" button and the `showConfirmAlert` state from `ActiveSessionView` entirely. The only exit trigger is `checkEarlyExitFlag()` detecting the App Group flag written by `ShieldActionExtension`. The hold-to-confirm UI (Gate 2) stays — it's shown when the flag is detected.

### Pitfall 5: `DeviceActivitySchedule` Consistency Requirement
**What goes wrong:** Using full date+time components for `intervalStart` and time-only components for `intervalEnd` (or vice versa) causes `intervalDidStart` to silently not fire. No error is thrown.
**Prevention:** Use consistent component sets. For one-shot sessions, use full date+time components (`[.era, .year, .month, .day, .hour, .minute, .second]`) for both start and end with `repeats: false`.
**Confidence:** HIGH — Confirmed in Apple Developer Forums thread/729841.

### Pitfall 6: ShieldActionExtension Must Be a Separate Xcode Target
**What goes wrong:** Developers sometimes try to handle shield actions inside `ShieldConfigurationExtension`. They are separate extension types with separate Info.plist extension point identifiers.
**Prevention:** Create a new Xcode target (File > New Target > Shield Action Extension). Assign the same App Group and Family Controls entitlement as the other extension targets.

### Pitfall 7: `FamilyActivitySelection.applicationTokens` vs Names
**What goes wrong:** Existing `SessionPreferencesStore` stores `selectedAppNames: [String]` (display names). `ManagedSettingsStore` requires `ApplicationToken` values from `FamilyActivitySelection`. These are different and non-interchangeable.
**Prevention:** Phase 4 must replace `selectedAppNames` storage with `FamilyActivitySelection` serialization. The `[String]` display names can be kept separately for UI display, but the `FamilyActivitySelection` is what gets passed to `ManagedSettingsStore`.

---

## Code Examples

### FamilyActivityPicker Integration in SessionSetupView

```swift
// Source: Apple Developer Documentation + Julius Brussee guide (Medium, 2025)
import FamilyControls

struct SessionSetupView: View {
    @State private var activitySelection = FamilyActivitySelection()
    @State private var showPicker = false

    var body: some View {
        Button("Select Apps to Block") {
            showPicker = true
        }
        .familyActivityPicker(
            isPresented: $showPicker,
            selection: $activitySelection
        )
        .onChange(of: activitySelection) { _, newSelection in
            if let encoded = try? JSONEncoder().encode(newSelection) {
                AppGroup.defaults.set(encoded, forKey: AppGroup.Keys.blockedAppsData)
            }
        }
    }
}
```

### DeviceActivityMonitorExtension — intervalDidStart

```swift
// Extension only uses UserDefaults(suiteName:) directly — never @AppStorage
override func intervalDidStart(for activity: DeviceActivityName) {
    super.intervalDidStart(for: activity)
    guard let defaults = UserDefaults(suiteName: "group.com.takeyourtithe.tithe"),
          let data = defaults.data(forKey: "tithe.session.blockedAppsData"),
          let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
    else { return }

    let store = ManagedSettingsStore(named: .titheSession)
    store.shield.applications = selection.applicationTokens
    store.shield.applicationCategories = selection.categoryTokens
    defaults.set(true, forKey: "tithe.session.blockingConfirmed")
}
```

### DeviceActivityMonitorExtension — intervalDidEnd

```swift
override func intervalDidEnd(for activity: DeviceActivityName) {
    super.intervalDidEnd(for: activity)
    // Lift shields — session completed naturally
    ManagedSettingsStore(named: .titheSession).clearAllSettings()
    // Write minimal flag for main app to read on foreground
    UserDefaults(suiteName: "group.com.takeyourtithe.tithe")?
        .set(false, forKey: "tithe.session.sessionIsActive")
}
```

### App Group Keys to Add

```swift
// Add to AppGroup.Keys in AppGroup.swift:
static let blockedAppsData = "tithe.session.blockedAppsData"       // Data — JSON-encoded FamilyActivitySelection
static let sessionIsActive = "tithe.session.isActive"              // Bool
static let earlyExitRequested = "tithe.session.earlyExitRequested" // Bool
static let blockingConfirmed = "tithe.session.blockingConfirmed"   // Bool
static let strikeCount = "tithe.permission.strikeCount"            // Int (0-3)
static let membershipRevoked = "tithe.permission.membershipRevoked" // Bool
```

---

## State of the Art

| Old Approach | Current Approach | Impact for Phase 4 |
|--------------|------------------|-------------------|
| Anonymous `ManagedSettingsStore()` | Named `ManagedSettingsStore(named:)` | Use named store everywhere |
| Text-field app entry in SessionSetupView | `FamilyActivityPicker` | Replace text-field section entirely |
| No `ShieldActionExtension` | New Xcode target required | Must create new target before implementing two-gate flow |
| `authorizationStatus` Combine alone | Combine + scenePhase polling + try/catch | Belt-and-suspenders for revocation detection |
| `selectedAppNames: [String]` only | `FamilyActivitySelection` + display names separately | Migration of existing storage pattern |

---

## Open Questions

1. **Does `stopMonitoring()` reliably call `intervalDidEnd` in the extension?**
   - What we know: Confirmed unreliable by multiple developer reports. Shields may not be lifted.
   - What's unclear: Whether this is fixed in iOS 18+ or still present in iOS 26.
   - Recommendation: Never rely on `intervalDidEnd` for early-exit cleanup. Always clear `ManagedSettingsStore` from the main app on confirmed exit.

2. **Strike counter reset policy**
   - What we know: This is Claude's Discretion per CONTEXT.md.
   - Recommendation: Per-session reset is easiest to implement and most user-friendly. Lifetime count is most punishing and most defensible for anti-circumvention. Per-day is middle ground. Recommend **per-session** reset (if user re-authorizes during a session, that counts as 1 strike, counter resets at next session start) to start — can be tightened post-launch based on behavior data.

3. **FamilyActivitySelection token stability on device restart**
   - What we know: Tokens can be invalidated by iOS updates, reboots, or spontaneously. Prior research confirmed this.
   - What's unclear: Whether a persisted `FamilyActivitySelection` from before a reboot still applies shields correctly after reboot.
   - Recommendation: On session start, if `FamilyActivitySelection` is loaded from App Group and `applicationTokens.isEmpty`, treat as token invalidation and prompt user to re-select apps before starting the session.

4. **`FamilyActivityPicker` display of app count vs names**
   - What we know: The picker shows selected app count (e.g., "3 Apps") not app names. Display names are not available from `FamilyActivitySelection`.
   - Impact: The `selectedAppNames: [String]` array used for display in `SessionSetupView`, `ActiveSessionView`, and presets must be maintained separately. The picker's selection count can be shown as "X apps blocked."

---

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | XCTest (existing, iOS 17+) |
| Config file | Tithe.xcodeproj scheme "TitheTests" |
| Quick run command | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:TitheTests 2>&1 | tail -20` |
| Full suite command | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16' 2>&1 | tail -30` |

**Note:** All `DeviceActivityMonitor` and `ManagedSettings` behavior MUST be tested on physical device. Simulator cannot apply real shields. Extension callbacks do not fire in Simulator.

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| FOCUS-01 | `FamilyActivitySelection` encodes/decodes round-trip via `JSONEncoder`/`JSONDecoder` | unit | `xcodebuild test -scheme Tithe -only-testing:TitheTests/FocusEnforcementTests/testSelectionRoundTrip` | ❌ Wave 0 |
| FOCUS-01 | App Group writes `blockedAppsData` key before `startMonitoring` | unit | `xcodebuild test -scheme Tithe -only-testing:TitheTests/FocusEnforcementTests/testBlockedAppsWrittenBeforeMonitoring` | ❌ Wave 0 |
| FOCUS-04 | `checkEarlyExitFlag()` transitions session to Gate 2 when App Group flag is true | unit | `xcodebuild test -scheme Tithe -only-testing:TitheTests/FocusEnforcementTests/testEarlyExitFlagDetected` | ❌ Wave 0 |
| FOCUS-04 | App Group flag cleared after Gate 2 decision | unit | `xcodebuild test -scheme Tithe -only-testing:TitheTests/FocusEnforcementTests/testEarlyExitFlagCleared` | ❌ Wave 0 |
| FOCUS-05 | Strike count increments on permission check failure | unit | `xcodebuild test -scheme Tithe -only-testing:TitheTests/FocusEnforcementTests/testStrikeIncrement` | ❌ Wave 0 |
| FOCUS-05 | After 3 strikes, membership revoked flag set and consequence triggered | unit | `xcodebuild test -scheme Tithe -only-testing:TitheTests/FocusEnforcementTests/testThirdStrikeRevokes` | ❌ Wave 0 |
| FOCUS-05 | Re-auth modal presented when `membershipRevoked == true` on app launch | manual | Device test — verify blocking modal appears | n/a |
| FOCUS-01 | Shields actually block apps during session | manual | Physical device — start session, open blocked app, verify shield appears | n/a |

### Sampling Rate

- **Per task commit:** `xcodebuild test -scheme Tithe -only-testing:TitheTests/FocusEnforcementTests -destination 'platform=iOS Simulator,name=iPhone 16'`
- **Per wave merge:** Full suite: `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16'`
- **Phase gate:** Full suite green + manual device smoke test (shield appears, early exit two-gate works)

### Wave 0 Gaps

- [ ] `TitheTests/FocusEnforcementTests.swift` — covers FOCUS-01, FOCUS-04, FOCUS-05 unit tests
- [ ] `FocusAuthorizationService.swift` (new service) needs mock protocol for testability, same pattern as `SessionStoreProtocol`
- [ ] `AppGroup.Keys` additions for new Phase 4 keys — must be in place before extension code compiles

---

## Sources

### Primary (HIGH confidence)
- [Apple Developer Docs: DeviceActivityMonitor](https://developer.apple.com/documentation/deviceactivity/deviceactivitymonitor)
- [Apple Developer Docs: ShieldActionDelegate](https://developer.apple.com/documentation/managedsettings/shieldactiondelegate)
- [Apple Developer Docs: ShieldAction.primaryButtonPressed](https://developer.apple.com/documentation/managedsettings/shieldaction/primarybuttonpressed)
- [Apple Developer Docs: AuthorizationCenter.authorizationStatus](https://developer.apple.com/documentation/familycontrols/authorizationcenter/authorizationstatus)
- [Apple Developer Docs: DeviceActivitySchedule](https://developer.apple.com/documentation/deviceactivity/deviceactivityschedule)
- [Apple Developer Forums: Open parent app from ShieldAction extension (thread/719905)](https://developer.apple.com/forums/thread/719905) — confirms `.openParentApp` does not exist
- [Apple Developer Forums: authorizationStatus false-positive bug (thread/747915)](https://developer.apple.com/forums/thread/747915) — confirms revocation detection unreliable
- [Apple Developer Forums: DeviceActivityMonitor extension (thread/746416)](https://developer.apple.com/forums/thread/746416) — confirms `intervalDidEnd` unreliable after `stopMonitoring`
- [Apple Developer Forums: DeviceActivitySchedule DateComponents (thread/729841)](https://developer.apple.com/forums/thread/729841) — confirms full date components required for one-shot sessions
- [Apple Developer Forums: Decode/Encode ApplicationToken (thread/723841)](https://developer.apple.com/forums/thread/723841) — confirms `FamilyActivitySelection` Codable

### Secondary (MEDIUM confidence)
- [Julius Brussee: Developer's Guide to Apple's Screen Time APIs (Medium, 2025)](https://medium.com/@juliusbrussee/a-developers-guide-to-apple-s-screen-time-apis-familycontrols-managedsettings-deviceactivity-e660147367d7) — verified against Apple docs
- [Fredrik Riedel: State of the Screen Time API (2024)](https://riedel.wtf/state-of-the-screen-time-api-2024/) — practitioner post-mortem from "one sec" author
- [Pedro Esli: Using Screen Time API to block apps (2023)](http://pedroesli.com/2023-11-13-screen-time-api/) — ShieldActionDelegate pattern verified against official docs

### Tertiary (LOW confidence — for awareness only)
- [iOS 26 DeviceActivity event premature firing reports (2025)] — not yet independently verified; monitor after iOS 26 beta testing

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — All system frameworks, entitlement already approved, confirmed in official docs
- Architecture patterns: HIGH — Named store, App Group flag, Codable serialization all verified via official sources
- Extension behavior (intervalDidEnd reliability): HIGH — Bugs confirmed by multiple Apple Developer Forum posts
- authorizationStatus revocation detection: HIGH — Confirmed broken as of iOS 18.3.1 by Apple Developer Forums
- DeviceActivitySchedule DateComponents: HIGH — Confirmed via Apple Developer Forum thread with working vs. non-working examples
- Pitfalls: HIGH — All major pitfalls sourced from official Apple forums or confirmed practitioners

**Research date:** 2026-03-24
**Valid until:** 2026-04-24 (Screen Time API is slow-moving; iOS 26 behavior may change in beta — re-check if targeting iOS 26 specifically)
