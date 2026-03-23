# Phase 3: Session Management Service - Research

**Researched:** 2026-03-23
**Domain:** SwiftUI session state machine, timer persistence, navigation flow, iOS app lifecycle
**Confidence:** HIGH

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**Session flow structure:**
- Dashboard becomes a launch pad — shows stats, presets, greeting. No duration picker on Dashboard (moves to setup screen).
- Tap "Begin" (or a preset pill) → full-screen Session Setup screen with app picker + duration picker + tithe preview + Start button
- Start → full-screen Active Session screen with dark palette, time remaining, rotating quotes, "Take Your Tithe" button
- Completion → success/consequence screen → back to Dashboard
- Three distinct screens: Dashboard → Setup → Active Session (→ Completion → Dashboard)

**Active session screen design:**
- No countdown ring — remove the circular progress indicator entirely.
- No progress indicator at all — just the time remaining as large CormorantGaramond typography + rotating motivational quote
- Darker color palette than Dashboard — signals "focus mode", moody and immersive
- Locked navigation — no profile icon, no Settings access, no way to navigate away. Only the timer, quote, and "Take Your Tithe" button.
- Rotating quotes from CopyBank, cycling every 30-60 seconds with subtle fade transition

**Early exit experience:**
- Button text: "Take Your Tithe" (not "End Session") — understated text link at bottom
- Two-layer friction: tap "Take Your Tithe" → confirmation dialog showing specific tithe (e.g., "$5 to savings") → 7-second hold-to-confirm button
- If user releases hold early or taps Cancel → session continues
- No grace period — even 1 second early triggers the tithe
- Post-exit: dedicated consequence screen with encouraging tone → return to Dashboard

**Background behavior:**
- Resume on relaunch — if user force-kills the app during a session, session state persists
- On relaunch, timer resumes from wall-clock time (scheduledEnd - now)
- Auto-complete — if user relaunches after scheduled end time has passed, session is marked completed automatically
- Force-kill is NOT treated as early exit — it's a resume, not a quit

**App selection UI:**
- Full-screen setup screen — every session goes through app selection as part of the start flow
- Setup screen includes: app picker + duration picker + tithe consequence preview + Start button
- Presets carry saved apps but are modifiable per-session before starting
- Both entry points: presets pre-fill the setup screen, manual "Begin" shows blank setup

### Claude's Discretion
- Completion success screen design (full-screen celebration vs inline transition)
- "Take Your Tithe" visibility timing (always visible from second one, or after minimum time)
- Return-from-background UX (seamless resume vs "you were away for X" context)
- Push notification behavior on background session completion
- Entitlement placeholder approach (mock app list vs defer app selection UI to Phase 4)
- Duration picker implementation on setup screen (stepper, pills, or wheel)

### Deferred Ideas (OUT OF SCOPE)
None — discussion stayed within phase scope
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| LIFE-01 | End-to-end session flow: select apps → set duration → start → block apps → timer → complete or early exit → consequence if early | SessionService state machine + NavigationStack flow + screen decomposition |
| LIFE-02 | Session state survives app backgrounding and foregrounding | Wall-clock scheduledEnd persisted in AppGroup.defaults, scenePhase + onAppear reconciliation |
| LIFE-03 | Session completion triggers existing notification (NotificationService.fireSessionComplete) | NotificationService.shared.fireSessionComplete() — already implemented, just needs to be called from SessionService |
| LIFE-04 | Natural session completion (timer reaches zero) removes shields and shows success state — no hang | State machine .completed transition drives NavigationStack path to success screen |
</phase_requirements>

---

## Summary

Phase 3 builds the session orchestration layer that Phase 4 (focus enforcement) will depend on. The core work is threefold: (1) extracting session logic from DashboardView into a dedicated `SessionService` ObservableObject, (2) building three new full-screen views (Setup, Active Session, Completion/Consequence), and (3) making the timer survive app kill via wall-clock persistence. The FamilyControls entitlement is still pending — app selection UI must be mocked or deferred for this phase; actual blocking is Phase 4's concern.

The existing codebase provides solid foundations: `SessionStore` records completed sessions, `SessionPreferencesStore` persists duration and app names, `FocusSession`/`SessionOutcome` models are complete, and `NotificationService.fireSessionComplete()` is ready to call. The `DashboardView` currently embeds all session logic inline — this phase extracts it into `SessionService` and replaces the countdown ring section with navigation to the new screens.

The critical behavioral contract for LIFE-02 is: `SessionService` must persist a `scheduledEndDate: Date` to `AppGroup.defaults` when a session starts. On every app launch and foreground transition, `SessionService.reconcile()` compares `scheduledEndDate` to `Date.now`. If now < scheduledEnd, the session resumes with remaining = scheduledEnd - now. If now >= scheduledEnd, the session auto-completes. If no scheduledEndDate exists, no session is active.

**Primary recommendation:** Build `SessionService` as an `ObservableObject` with an explicit `SessionPhase` state enum. Inject it as a `@StateObject` in `TitheApp` alongside existing services. Drive all navigation via `NavigationStack(path:)` from the Dashboard level, presenting Setup and Active Session as full-screen destination views.

---

## Standard Stack

### Core
| Component | Version/Source | Purpose | Why Standard |
|-----------|---------------|---------|--------------|
| SwiftUI NavigationStack | iOS 16+ (project iOS 17+) | Full-screen screen transitions | Already used in TitheApp.swift — programmatic path control |
| `.fullScreenCover` | SwiftUI built-in | Present Active Session over Dashboard | Locks navigation, no swipe-to-dismiss |
| `ObservableObject` + `@Published` | Project convention | SessionService state | Matches all existing services (BankConnectionService, DonationService) |
| `scenePhase` (`@Environment`) | SwiftUI built-in | Detect background/foreground | SwiftUI-native, no AppDelegate needed |
| `AppGroup.defaults` | Already in use | Persist scheduledEndDate across kill | Established cross-target pattern (AppGroup.Keys) |
| `Timer.publish` (Combine) | Foundation/Combine | 1-second countdown tick | Clean reactive binding to view |
| `onLongPressGesture` | SwiftUI built-in | 7-second hold-to-confirm | Built-in gesture with minimumDuration parameter |

### Supporting
| Component | Version/Source | Purpose | When to Use |
|-----------|---------------|---------|-------------|
| `.transition(.opacity)` + `.id()` | SwiftUI | Quote fade rotation | Use `.id(currentIndex)` to force re-render on quote change |
| `withAnimation(.easeInOut)` | SwiftUI | Smooth quote transitions | Wrap index increment in withAnimation block |
| `CopyBank.blockScreenGreetings` | Existing — `Tithe/Utilities/CopyBank.swift` | Quote pool for active session | Already written, 10 quotes, correct brand voice |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `.fullScreenCover` | `NavigationStack` destination | fullScreenCover is better — prevents swipe back, locks navigation completely |
| `Timer.publish` | `Task { while true { try await Task.sleep(...) } }` | Timer.publish integrates cleanly with SwiftUI `.onReceive`, no cancellation management |
| Custom hold button | Third-party gesture library | No third-party UI libraries per project convention (CONVENTIONS.md) |

**Installation:** No new dependencies required. All patterns use SwiftUI built-ins and existing project infrastructure.

---

## Architecture Patterns

### Recommended New Files
```
Tithe/
├── Services/
│   └── SessionService.swift        # NEW — session state machine + timer + persistence
├── Screens/
│   ├── SessionSetupView.swift      # NEW — app picker + duration + tithe preview + Start
│   ├── ActiveSessionView.swift     # NEW — dark screen, time, quotes, "Take Your Tithe"
│   └── SessionCompleteView.swift   # NEW — success or consequence outcome screen
└── Models/
    └── SessionPhase.swift          # NEW — enum driving the state machine
```

### Pattern 1: SessionService State Machine

**What:** An `ObservableObject` that owns the single source of truth for session state. Views observe it; they do not hold session state themselves.

**When to use:** Any time multiple screens need to share and react to session state. The Active Session screen, the Dashboard subtitle, and the Completion screen all need the same ground truth.

```swift
// SessionPhase.swift
enum SessionPhase: Equatable {
    case idle
    case setup                         // user is configuring the session
    case active(scheduledEnd: Date)    // timer running
    case completing                    // timer reached zero, cleaning up
    case earlyExit                     // user tapped "Take Your Tithe" and confirmed
    case completed                     // session finished naturally
}
```

```swift
// SessionService.swift — skeleton
final class SessionService: ObservableObject {
    @Published private(set) var phase: SessionPhase = .idle
    @Published private(set) var remainingSeconds: Int = 0

    private var timerCancellable: AnyCancellable?
    private let store = SessionStore()         // record history
    private let prefsStore = SessionPreferencesStore()

    // Called on every app launch and foreground transition
    func reconcile() {
        guard let endDate = loadScheduledEnd() else { return }
        let remaining = Int(endDate.timeIntervalSinceNow)
        if remaining > 0 {
            resumeTimer(scheduledEnd: endDate, remaining: remaining)
        } else {
            autoComplete(scheduledEnd: endDate)
        }
    }

    func startSession(durationMinutes: Int, selectedAppNames: [String]) {
        let scheduledEnd = Date().addingTimeInterval(Double(durationMinutes * 60))
        persistScheduledEnd(scheduledEnd)
        // also persist startedAt and selectedAppNames for record-keeping on kill/relaunch
        phase = .active(scheduledEnd: scheduledEnd)
        startTicking(scheduledEnd: scheduledEnd)
    }

    func requestEarlyExit() { /* triggers 2-layer friction UI — phase stays .active */ }
    func confirmEarlyExit() { /* called after 7s hold completes */ }

    private func startTicking(scheduledEnd: Date) {
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.tick(scheduledEnd: scheduledEnd) }
    }

    private func tick(scheduledEnd: Date) {
        let remaining = Int(scheduledEnd.timeIntervalSinceNow)
        if remaining > 0 {
            remainingSeconds = remaining
        } else {
            completeNaturally()
        }
    }
}
```

**Confidence:** HIGH — pattern matches existing service architecture exactly.

### Pattern 2: Wall-Clock Timer Persistence

**What:** Store the absolute `scheduledEnd: Date` in `AppGroup.defaults` when a session starts. Never store elapsed time. On every launch, compare to `Date.now`.

**Why it works across kills:** `Timer` stops when the app is killed, but the `Date` value in `UserDefaults` persists. On relaunch, `SessionService.reconcile()` computes `remaining = scheduledEnd - now` — no timer drift, no elapsedSeconds to track.

```swift
// Add to AppGroup.Keys
static let sessionScheduledEnd = "tithe.session.scheduledEnd"
static let sessionStartedAt    = "tithe.session.startedAt"
static let sessionTargetDuration = "tithe.session.targetDurationSeconds"
static let sessionSelectedApps   = "tithe.session.activeSelectedApps"
// These 4 keys are written at session start, cleared at session end.

// SessionService persistence helpers
private func persistScheduledEnd(_ date: Date) {
    AppGroup.defaults.set(date.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)
}

private func loadScheduledEnd() -> Date? {
    let raw = AppGroup.defaults.double(forKey: AppGroup.Keys.sessionScheduledEnd)
    guard raw > 0 else { return nil }
    return Date(timeIntervalSince1970: raw)
}

private func clearActiveSession() {
    AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionScheduledEnd)
    AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionStartedAt)
    // etc.
}
```

**Confidence:** HIGH — same pattern as SessionPreferencesStore. Documented standard for iOS timer persistence.

### Pattern 3: Navigation Flow via fullScreenCover

**What:** Dashboard presents Setup as `.fullScreenCover`. Setup dismisses itself and immediately triggers SessionService.startSession(), which causes Dashboard (observing `sessionService.phase`) to present Active Session as a second `.fullScreenCover`.

**Why fullScreenCover over NavigationLink:** Active Session requires locked navigation — the user must not be able to swipe back. `.fullScreenCover` has no swipe-to-dismiss by default. Navigation links allow gesture-based back navigation.

```swift
// In DashboardView or its container
.fullScreenCover(isPresented: $showingSetup) {
    SessionSetupView()
        .environmentObject(sessionService)
}
.fullScreenCover(
    isPresented: Binding(
        get: { sessionService.phase.isActive },
        set: { _ in }   // read-only — only SessionService can dismiss
    )
) {
    ActiveSessionView()
        .environmentObject(sessionService)
        .interactiveDismissDisabled(true)  // belt-and-suspenders
}
```

**Confidence:** HIGH — `.fullScreenCover` with `.interactiveDismissDisabled(true)` is the correct SwiftUI approach for locked screens.

### Pattern 4: 7-Second Hold-to-Confirm

**What:** Use `onLongPressGesture(minimumDuration: 7)` with `onPressingChanged` to drive a progress indicator. Release before 7s cancels the gesture; holding to completion triggers `sessionService.confirmEarlyExit()`.

```swift
// Inside ActiveSessionView
@State private var holdProgress: CGFloat = 0
@State private var holdStartDate: Date?
private let holdDuration: Double = 7.0

var holdButton: some View {
    Text("Hold to confirm")
        .overlay(
            GeometryReader { geo in
                Rectangle()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: geo.size.width * holdProgress)
            }
        )
        .onLongPressGesture(minimumDuration: holdDuration, pressing: { isPressing in
            if isPressing {
                holdStartDate = Date()
                withAnimation(.linear(duration: holdDuration)) {
                    holdProgress = 1.0
                }
            } else {
                // Released early — reset
                holdProgress = 0
                holdStartDate = nil
            }
        }, perform: {
            // Held for full 7 seconds
            sessionService.confirmEarlyExit()
        })
}
```

**Note:** The `pressing:` closure fires on both press-start and release. Resetting animation state on release (.inactive press) prevents false completion. `withAnimation(.linear(duration: 7))` drives a fill bar naturally.

**Confidence:** HIGH — `onLongPressGesture` with `pressing:` parameter is the documented SwiftUI API.

### Pattern 5: Quote Rotation with Fade

**What:** `@State var quoteIndex = 0` incremented by a Timer every 30-60 seconds, wrapped in `withAnimation`. Use `.id(quoteIndex)` on the Text view to force SwiftUI to treat each quote change as a new view, triggering the `.transition(.opacity)` fade.

```swift
Text(CopyBank.blockScreenGreetings[quoteIndex])
    .transition(.opacity)
    .id(quoteIndex)
    .onAppear {
        Timer.scheduledTimer(withTimeInterval: 45, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.8)) {
                quoteIndex = (quoteIndex + 1) % CopyBank.blockScreenGreetings.count
            }
        }
    }
```

**Confidence:** HIGH — `.id()` trick for forcing transition is well-documented SwiftUI pattern.

### Pattern 6: scenePhase Lifecycle Hook

**What:** Observe `scenePhase` at the `TitheApp` level to call `sessionService.reconcile()` on foreground transition. This handles both warm foreground (app was backgrounded but not killed) and cold launch (app was killed — handled by `onAppear` at root level).

```swift
// In TitheApp.body
.onChange(of: scenePhase) { _, newPhase in
    if newPhase == .active {
        sessionService.reconcile()
    } else if newPhase == .background {
        // SessionService already has scheduledEnd persisted — no extra action needed
        // This is where Phase 4 will pause/verify ManagedSettingsStore state
    }
}
```

**Confidence:** HIGH — documented Apple pattern, matches existing `onReceive(protectedDataDidBecomeAvailableNotification)` pattern in TitheApp.

### Anti-Patterns to Avoid
- **Storing elapsedSeconds as state:** If the app is killed, elapsed seconds are lost. Always derive remaining time from `scheduledEnd - Date.now`.
- **Timer in a View body:** DashboardView's current Timer is a `@State` property — it cannot outlive the view. Move all timer logic into `SessionService`.
- **Early exit as .interrupted outcome:** Per project decisions, force-kill is a resume, not an exit. Only `sessionService.confirmEarlyExit()` produces `.earlyExit` outcome.
- **NavigationLink for Active Session:** Allows swipe-back gesture. Use `.fullScreenCover` with `.interactiveDismissDisabled(true)`.
- **FamilyActivityPicker in this phase:** Entitlement is pending. App selection UI must use a mock list (names from `SessionPreferencesStore`) or simple text input. Real picker is Phase 4.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Timer persistence across kill | Elapsed seconds + complex migration | Persist `scheduledEnd: Date`, derive remaining on relaunch | Simpler, no drift, handles arbitrary kill duration |
| Hold-to-confirm progress | Custom gesture recognizer | `onLongPressGesture(minimumDuration:pressing:perform:)` | Built-in, handles cancel/complete correctly |
| Quote fade animation | Manual opacity transitions with state booleans | `.id(index)` + `.transition(.opacity)` + `withAnimation` | SwiftUI handles view identity and transition for free |
| App lifecycle detection | NotificationCenter UIApplication observers | `scenePhase` via `@Environment` | Declarative, cleaner, iOS 14+ standard |
| Navigation lock | Overriding swipe gesture | `.fullScreenCover` + `.interactiveDismissDisabled(true)` | Platform-correct, no custom gesture suppression |

**Key insight:** Every complex UX pattern here (hold gestures, animated transitions, lifecycle hooks) has a first-party SwiftUI API. Using them keeps the code aligned with what the existing codebase does throughout.

---

## Common Pitfalls

### Pitfall 1: Force-Kill Does Not Fire scenePhase Background
**What goes wrong:** Developer assumes `.background` scenePhase fires before the app is killed, so they defer persistence to that event. Force-kill bypasses all lifecycle events — no scenePhase transitions fire.
**Why it happens:** iOS terminates the process directly; SwiftUI has no hook.
**How to avoid:** Persist `scheduledEndDate` immediately at session start, not on background entry. Background entry is for confirming state, not writing it.
**Warning signs:** Timer resumes from zero after force-kill rather than resuming remaining time.

### Pitfall 2: Timer Fires on Wrong Thread After Relaunch
**What goes wrong:** `Timer.scheduledTimer` created on a background thread doesn't fire because it's not added to the main RunLoop.
**Why it happens:** `Timer.scheduledTimer` must be added to `.main` run loop.
**How to avoid:** Use `Timer.publish(every:1, on: .main, in: .common).autoconnect()` — this is guaranteed main-thread. Or use `@MainActor` on SessionService.
**Warning signs:** Timer seems to start but never ticks in the UI.

### Pitfall 3: fullScreenCover Dismissed Unintentionally (iOS 18.4+ regression)
**What goes wrong:** Presenting `FamilyActivityPicker` from within a `fullScreenCover` causes both the picker and the parent cover to dismiss (iOS 18.4+ regression).
**Why it happens:** Known Apple bug in sheet/cover stacking in iOS 18.4+.
**How to avoid:** Phase 3 defers `FamilyActivityPicker` — use a mock app list. This pitfall is relevant to watch for in Phase 4.
**Warning signs:** Active Session screen disappears when picker is dismissed.

### Pitfall 4: Auto-Complete Fires Notification While App Is in Foreground
**What goes wrong:** If the user relaunches to an auto-completed session, `NotificationService.fireSessionComplete()` fires a local notification that appears while the app is in the foreground — showing a banner over the completion screen.
**Why it happens:** `UNUserNotificationCenterDelegate` defaults to not showing notifications when app is in foreground.
**How to avoid:** Either skip firing the notification for in-foreground auto-complete, or implement `UNUserNotificationCenterDelegate.userNotificationCenter(_:willPresent:)` to suppress banners in-app.

### Pitfall 5: Hold Button Animation State Doesn't Reset on Cancel
**What goes wrong:** User starts holding, releases early — progress bar stays at partial fill or full, making the button appear "broken."
**Why it happens:** `withAnimation` progress doesn't auto-reverse unless state is explicitly reset.
**How to avoid:** In the `pressing: false` branch (release before completion), set `holdProgress = 0` inside `withAnimation(.easeOut(duration: 0.3))`.

### Pitfall 6: Remaining Formatted as Negative After Auto-Complete Window
**What goes wrong:** If `scheduledEnd` is in the past and reconcile fires, `endDate.timeIntervalSinceNow` returns a negative value. Formatting this as MM:SS produces "-00:05".
**Why it happens:** No guard against negative remaining in the formatter.
**How to avoid:** `let remaining = max(0, Int(endDate.timeIntervalSinceNow))` — clamp to zero before formatting.

---

## Code Examples

Verified patterns from codebase and official sources:

### Existing startSession / stopSession to Extract
```swift
// Source: Tithe/Screens/DashboardView.swift — current inline logic to migrate to SessionService
private func startSession() {
    sessionStartedAt = Date()
    elapsedSeconds = 0
    isSessionActive = true
    timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
        if elapsedSeconds < totalSeconds {
            elapsedSeconds += 1
        } else {
            stopSession(outcome: .completed)
            NotificationService.shared.fireSessionComplete()
        }
    }
}
// NOTE: This will be replaced by SessionService — keep the NotificationService call
```

### AppGroup Keys to Add
```swift
// Source: Tithe/AppGroup.swift — add to Keys enum
static let sessionScheduledEnd        = "tithe.session.scheduledEnd"        // TimeInterval (Double)
static let sessionStartedAt           = "tithe.session.startedAt"           // TimeInterval (Double)
static let sessionActiveTargetSeconds = "tithe.session.activeTargetSeconds" // Int
static let sessionActiveAppNames      = "tithe.session.activeAppNames"      // Data (JSON [String])
```

### Remaining Time Formatter
```swift
// Matching project convention (DashboardView.remainingFormatted pattern)
private var remainingFormatted: String {
    let remaining = max(remainingSeconds, 0)
    let minutes = remaining / 60
    let seconds = remaining % 60
    return String(format: "%02d:%02d", minutes, seconds)
}
```

### scenePhase Hook in TitheApp
```swift
// Source pattern: Apple Developer Documentation / ScenePhase
// Placement: TitheApp.body's WindowGroup
.onChange(of: scenePhase) { _, newPhase in
    if newPhase == .active {
        sessionService.reconcile()
    }
}
```

---

## App Selection UI — Phase 3 Approach

Since the `FamilyControls` entitlement is pending and `FamilyActivityPicker` does not work on Simulator, Phase 3 must choose one of these approaches (Claude's discretion):

**Recommended: Mock list from SessionPreferencesStore**

Show a static list of the previously-saved app names from `SessionPreferencesStore.loadSelectedApps()`. Allow the user to type in app names manually (simple TextField + add button). This is functional enough to test the full session flow end-to-end while Phase 4 replaces it with the real picker.

**Rationale:** Avoids a "broken" empty screen, enables complete LIFE-01 flow testing, requires no entitlement. Replacement surgery in Phase 4 is contained to `SessionSetupView`'s app picker section.

**Do not:** Build a full custom app list or integrate FamilyControls in this phase. Phase 4 owns `FamilyActivityPicker` and `ManagedSettingsStore`.

---

## Duration Picker on Setup Screen

Claude's discretion — recommendation based on brand context:

**Use segmented pill buttons** for common durations (15 / 25 / 45 / 60 min) with a "+ Custom" option that reveals a stepper. Rationale: DashboardView already has a Stepper pattern; pills are faster to tap and match the "private club" aesthetic better than a full wheel picker. The existing Stepper implementation in DashboardView can be reused for the custom path.

---

## Completion/Consequence Screen Design

Claude's discretion — recommendation:

**Full-screen transition** (not inline), using the same dark palette as Active Session. The screen shows: session duration achieved (large typography), the outcome message (from `CopyBank.sessionComplete` for natural completion, or a custom consequence line for early exit), and a single "Return" button back to Dashboard. This maintains the immersive, quiet tone rather than a quick dismissal.

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `@ObservedObject` + `@Published` | `@Observable` macro (iOS 17) | iOS 17 (2023) | Project stays with ObservableObject pattern — existing codebase is consistent on pre-@Observable style; no migration needed for this phase |
| `NavigationView` | `NavigationStack` | iOS 16 | Already used in TitheApp.swift |
| `.onChange(of:)` single-param | `.onChange(of:) { old, new in }` two-param | iOS 17 | Project should use two-param form to avoid deprecation warning on iOS 17+ |
| Timer in view `@State` | Timer in service layer | Pattern evolution | DashboardView currently violates this — Phase 3 corrects it |

**Deprecated/outdated:**
- `DashboardView.countdownRingSection`: Will be replaced entirely — ring and Stepper removed, replaced by fullScreenCover navigation
- `DashboardView.startSession()` / `stopSession()`: Extracted to `SessionService` — Dashboard methods become thin wrappers or are removed
- `DashboardView.isSessionActive` / `elapsedSeconds` / `timer` / `sessionStartedAt`: All move to `SessionService` as owned state

---

## Open Questions

1. **"Take Your Tithe" visibility timing**
   - What we know: Button is locked-in design; visibility timing is Claude's discretion
   - What's unclear: Should it be visible from second one, or hidden for a minimum period (e.g., first 60 seconds)?
   - Recommendation: Always visible from second one — the design intent is reframing early exit as a choice, not making it harder to find. Hiding it could feel punitive rather than intentional.

2. **Return-from-background UX**
   - What we know: Timer should resume seamlessly (wall-clock approach handles this)
   - What's unclear: Should the user see "You were away for 3 minutes" context?
   - Recommendation: Seamless resume, no banner. The session screen is minimalist by design. A "you were away" message adds complexity without brand value.

3. **Notification on background auto-complete**
   - What we know: LIFE-03 requires `fireSessionComplete()` to be called; if app is in foreground when user relaunches to auto-complete, the notification will collide with the in-app screen
   - What's unclear: Should we suppress the notification when completing in-foreground?
   - Recommendation: Always fire the notification (simple, consistent) and implement `UNUserNotificationCenterDelegate` to suppress banner presentation when app is active. The notification still reaches Notification Center for reference.

---

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | None — no test targets exist (see TESTING.md) |
| Config file | None — Wave 0 gap |
| Quick run command | N/A until XCTest target added |
| Full suite command | N/A until XCTest target added |

### Phase Requirements → Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| LIFE-01 | End-to-end flow: idle → setup → active → completed | Manual (UI flow on Simulator) | N/A | ❌ Wave 0 |
| LIFE-02 | Timer survives kill/relaunch via wall-clock | Unit — test reconcile() with mock AppGroup | N/A until test target added | ❌ Wave 0 |
| LIFE-03 | Completion calls NotificationService.fireSessionComplete | Unit — stub NotificationService, verify call | N/A until test target added | ❌ Wave 0 |
| LIFE-04 | Natural completion transitions to success screen | Manual (Simulator — run short timer to zero) | N/A | ❌ Wave 0 |

### Sampling Rate
- **Per task:** Manual Simulator run-through of the affected flow
- **Per wave merge:** Full manual flow test: Dashboard → Setup → Active Session (short duration) → auto-complete
- **Phase gate:** All 4 success criteria verified manually before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] No XCTest target exists — unit tests for `SessionService.reconcile()` require adding a test target
- [ ] `SessionService` requires a mockable `AppGroup.defaults` interface for unit testing wall-clock logic
- [ ] Manual test checklist: background/foreground resume, force-kill resume, auto-complete, 7s hold cancel + confirm

*(Adding an XCTest target is optional for this phase given the project has zero tests — manual verification is the established baseline per TESTING.md.)*

---

## Sources

### Primary (HIGH confidence)
- Tithe codebase — `DashboardView.swift`, `SessionStore.swift`, `FocusSession.swift`, `AppGroup.swift`, `NotificationService.swift`, `CopyBank.swift`, `SessionPreferencesStore.swift`
- `.planning/codebase/ARCHITECTURE.md`, `CONVENTIONS.md`, `STACK.md`, `TESTING.md`, `STRUCTURE.md`
- `.planning/phases/03-session-management-service/03-CONTEXT.md`

### Secondary (MEDIUM confidence)
- [Apple Developer Docs — ScenePhase](https://developer.apple.com/documentation/swiftui/scenephase) — scenePhase lifecycle states
- [Apple Developer Docs — LongPressGesture](https://developer.apple.com/documentation/swiftui/longpressgesture) — hold-to-confirm gesture API
- [Apple Developer Docs — FamilyActivityPicker](https://developer.apple.com/documentation/familycontrols/familyactivitypicker) — entitlement and simulator limitations
- [Hacking with Swift — fullScreenCover](https://www.hackingwithswift.com/quick-start/swiftui/how-to-present-a-full-screen-modal-view-using-fullscreencover) — fullScreenCover usage

### Tertiary (LOW confidence — patterns verified against multiple sources)
- [Swift Forums — Making a timer persistent](https://forums.swift.org/t/making-a-timer-persistant/69677) — wall-clock Date pattern
- [Stackademic — SwiftUI LongPress Triggered Button](https://blog.stackademic.com/swiftui-longpress-triggered-button-17ec2ec3bd9b) — hold-to-confirm ring indicator pattern
- [Jesse Squires — SwiftUI scenePhase issues](https://www.jessesquires.com/blog/2024/06/29/swiftui-scene-phase/) — force-kill does not fire scenePhase
- [Medium — Julius Brussee Screen Time APIs](https://medium.com/@juliusbrussee/a-developers-guide-to-apple-s-screen-time-apis-familycontrols-managedsettings-deviceactivity-e660147367d7) — FamilyActivityPicker entitlement/Simulator limitations
- [FocusPasta Substack — Reliable Pomodoro Countdown in Swift](https://focuspasta.substack.com/p/behind-the-timer-building-a-reliable) — wall-clock timer persistence pattern

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — all patterns use existing project infrastructure + SwiftUI built-ins
- Architecture: HIGH — SessionService pattern is a direct extrapolation of existing service pattern
- Timer persistence: HIGH — wall-clock Date approach is well-documented and simple
- App selection placeholder: MEDIUM — entitlement pending, mock approach is pragmatic but requires Phase 4 replacement
- Pitfalls: HIGH — force-kill lifecycle and hold-button reset verified against multiple sources

**Research date:** 2026-03-23
**Valid until:** 2026-06-23 (stable SwiftUI APIs — changes unlikely within 90 days)
