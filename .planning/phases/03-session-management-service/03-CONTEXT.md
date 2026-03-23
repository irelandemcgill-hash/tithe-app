# Phase 3: Session Management Service - Context

**Gathered:** 2026-03-23
**Status:** Ready for planning

<domain>
## Phase Boundary

A dedicated SessionService orchestrator owns the session state machine and wires the countdown timer and session lifecycle (start, background, foreground, complete, early exit) to live data. This phase builds the session flow screens and state machine — actual app blocking via ManagedSettingsStore is Phase 4.

</domain>

<decisions>
## Implementation Decisions

### Session flow structure
- Dashboard becomes a **launch pad** — shows stats, presets, greeting. No duration picker on Dashboard (moves to setup screen).
- Tap "Begin" (or a preset pill) → **full-screen Session Setup screen** with app picker + duration picker + tithe preview + Start button
- Start → **full-screen Active Session screen** with dark palette, time remaining, rotating quotes, "Take Your Tithe" button
- Completion → success/consequence screen → back to Dashboard
- Three distinct screens: Dashboard → Setup → Active Session (→ Completion → Dashboard)

### Active session screen design
- **No countdown ring** — remove the circular progress indicator entirely. Not on-brand for a private club aesthetic.
- **No progress indicator at all** — just the time remaining as large CormorantGaramond typography + rotating motivational quote
- **Darker color palette** than Dashboard — signals "focus mode", moody and immersive
- **Locked navigation** — no profile icon, no Settings access, no way to navigate away. Only the timer, quote, and "Take Your Tithe" button.
- **Rotating quotes** from CopyBank, cycling every 30-60 seconds with subtle fade transition

### Early exit experience
- Button text: **"Take Your Tithe"** (not "End Session") — understated text link at bottom of active session screen. Reframes quitting as choosing the consequence.
- **Two-layer friction:** tap "Take Your Tithe" → confirmation dialog showing specific tithe (e.g., "$5 to savings") → 7-second hold-to-confirm button
- If user releases hold early or taps Cancel → session continues, nothing happens
- **No grace period** — even 1 second early triggers the tithe. A commitment is a commitment.
- Post-exit: **dedicated consequence screen** with encouraging tone ("You still focused for 12 minutes. Your $5 goes to savings.") → then return to Dashboard

### Background behavior
- **Resume on relaunch** — if user force-kills the app during a session, session state persists. On relaunch, timer resumes from wall-clock time (scheduledEnd - now).
- **Auto-complete** — if the user relaunches after the scheduled end time has passed, session is marked as completed automatically. User sees success state.
- Force-kill is NOT treated as early exit — it's a resume, not a quit.

### App selection UI
- **Full-screen setup screen** — every session goes through app selection as part of the start flow (not a sheet, not optional)
- Setup screen includes: app picker + duration picker + tithe consequence preview + Start button
- **Presets carry saved apps** but are modifiable per-session before starting
- **Both entry points**: presets pre-fill the setup screen, manual "Begin" shows blank setup

### Claude's Discretion
- Completion success screen design (full-screen celebration vs inline transition)
- "Take Your Tithe" visibility timing (always visible from second one, or after minimum time)
- Return-from-background UX (seamless resume vs "you were away for X" context)
- Push notification behavior on background session completion
- Entitlement placeholder approach (mock app list vs defer app selection UI to Phase 4)
- Duration picker implementation on setup screen (stepper, pills, or wheel)

</decisions>

<specifics>
## Specific Ideas

- "Take Your Tithe" as the exit button label — core brand moment that reframes early exit as choosing your consequence
- Active session screen should feel like putting your phone down at a private members' club — dark, quiet, confident
- The phone isn't meant to be watched during a session — no progress indicators, no animations
- Encouraging post-exit tone: acknowledge effort, state consequence matter-of-factly
- Tithe preview on setup screen reinforces stakes before committing

</specifics>

<code_context>
## Existing Code Insights

### Reusable Assets
- `SessionStore` — records FocusSession with start/end/duration/outcome, computes streak/totalSessions/focusHours
- `PresetStore` — saves/loads SessionPreset (name, duration, selected apps, lastUsedAt)
- `SessionPreferencesStore` — persists duration and selected apps to App Group
- `NotificationService.fireSessionComplete()` — existing push notification for session completion
- `DashboardColors` — adaptive palette (deepOlive/cream). Active session screen needs a darker variant.
- `CopyBank` (in Screen7_Welcome) — existing motivational copy pool. Needs extraction for quote rotation.

### Established Patterns
- Per-domain store: struct with save/load/clear using `AppGroup.defaults` + `AppGroup.Keys`
- `@StateObject` for service injection, `@EnvironmentObject` for shared state
- `CormorantGaramond-SemiBold` for display text, `Inter-Regular/Medium` for body

### Integration Points
- `DashboardView.startSession()` / `stopSession()` — current inline session logic needs extraction to SessionService
- `DashboardView.countdownRingSection` — will be replaced by the new active session screen
- `DashboardView.focusDurationMinutes` + Stepper — duration picker moves to setup screen
- `PresetPillsRow` tap handler — should navigate to setup screen pre-filled with preset data
- `TitheApp.swift` NavigationStack — session flow screens need navigation integration

</code_context>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 03-session-management-service*
*Context gathered: 2026-03-23*
