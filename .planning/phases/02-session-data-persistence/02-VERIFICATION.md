---
phase: 02-session-data-persistence
verified: 2026-03-22T00:00:00Z
status: gaps_found
score: 10/13 must-haves verified
re_verification: false
gaps:
  - truth: "Session preferences (duration, selected apps) are restored when DashboardView appears"
    status: partial
    reason: "Duration is restored via SessionPreferencesStore().loadDuration() in .onAppear. Selected app names are NOT restored — loadSelectedApps() is never called in DashboardView. App selection wiring is explicitly deferred to Phase 3, but the SESS-05 requirement text covers both duration AND blocked apps. The store and persistence layer are correct; the UI wiring for app names is incomplete."
    artifacts:
      - path: "Tithe/Screens/DashboardView.swift"
        issue: "loadSelectedApps() never called in .onAppear. selectedAppNames hardcoded as [] in both FocusSession recording and preset save sheet."
    missing:
      - "Call SessionPreferencesStore().loadSelectedApps() in .onAppear and restore to a selectedAppNames @State variable (or defer explicitly to Phase 3 with a requirement update)"
  - truth: "No duration picker on Dashboard — user cannot change session length before starting"
    status: failed
    reason: "focusDurationMinutes @State variable exists and is restored from preferences on .onAppear, but there is no UI control on DashboardView for the user to see or change it before starting a session. The ring displays '\(focusDurationMinutes) min' as a label but it is read-only. User identified this during human verification: 'There is currently no way to select the duration of the session for quick start.'"
    artifacts:
      - path: "Tithe/Screens/DashboardView.swift"
        issue: "focusDurationMinutes is displayed as a static Text label, not an interactive control. No Stepper, Picker, or equivalent affordance exists."
    missing:
      - "Add a duration stepper or picker control to the countdownRingSection so users can set session length before starting"
  - truth: "Most recent 3 presets appear as tappable pills below the countdown ring"
    status: partial
    reason: "PresetPillsRow renders pills correctly when presets exist, but renders nothing (no UI at all) on a fresh install before any session is completed. There is no 'Create preset' entry point on Dashboard. The only way to create a preset is after completing a session via the save-preset sheet. User identified this during human verification: 'There should also be an option on this page to create or select a preset focus session that the user makes or made previously.'"
    artifacts:
      - path: "Tithe/Views/PresetPillsRow.swift"
        issue: "body returns nothing when recentPresets.isEmpty — no fallback affordance, no create button, no placeholder message"
    missing:
      - "Show a 'Create preset' or '+' affordance in PresetPillsRow (or in the Dashboard layout) when no presets exist"
      - "Or add a standalone preset creation entry point on Dashboard independent of session completion"
human_verification:
  - test: "Confirm duration picker or stepper renders correctly in Simulator and that tapping Begin uses the updated value"
    expected: "User can change session duration from Dashboard, the ring countdown reflects the new duration, and session records with the correct targetDurationSeconds"
    why_human: "UI interaction and visual layout cannot be verified programmatically"
  - test: "Confirm preset pill create/access flow on a fresh install (no existing presets)"
    expected: "User sees an affordance to create a preset or access preset management from the Dashboard even before completing any session"
    why_human: "UX flow and empty-state discoverability require human inspection"
---

# Phase 2: Session Data Persistence — Verification Report

**Phase Goal:** Every focus session is durably recorded, dashboard stats are computed from real data, and session preferences (including presets) survive app restarts
**Verified:** 2026-03-22
**Status:** gaps_found — 3 gaps, 2 blocking UX affordance issues identified during human verification
**Re-verification:** No — initial verification

---

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | A recorded FocusSession round-trips through JSON encode/decode without data loss | VERIFIED | `testSessionCodable` in SessionStoreTests.swift — encodes and decodes all 7 fields with accuracy check on Date |
| 2 | SessionStore streak counts consecutive calendar days with at least one completed session | VERIFIED | `testStreakConsecutiveDays`, `testStreakBreaksOnGap`, `testEarlyExitExcludedFromStreak` all pass. computeStreak() uses Calendar.current.startOfDay and Set dedup |
| 3 | SessionStore totalSessions counts all sessions regardless of outcome | VERIFIED | `testTotalSessionsCountsAll` — records completed, earlyExit, interrupted; asserts count == 3 |
| 4 | SessionStore totalFocusMinutes sums durationSeconds from all sessions | VERIFIED | `testTotalFocusMinutes` — 1800s + 2700s = 4500s = 75 min. earlyExit sessions included |
| 5 | SessionStore focusHoursFormatted returns correct format strings | VERIFIED | `testFocusHoursFormatted_zero` → "0m", `_minutesOnly` → "45m", `_exactHour` → "1h", `_hoursAndMinutes` → "1h 30m" |
| 6 | Early exit sessions do NOT count toward streak | VERIFIED | `testEarlyExitExcludedFromStreak` — earlyExit today + completed yesterday → streak == 0 |
| 7 | PresetStore save/load/clear round-trips a SessionPreset array through App Group | VERIFIED | `testRoundTrip` and `testClear` in PresetStoreTests.swift pass. Uses AppGroup.defaults + JSONEncoder/Decoder |
| 8 | SessionPreferencesStore persists duration and returns nil when absent | VERIFIED | `testPersistAndReloadDuration`, `testNilWhenAbsent_duration` pass. Uses object(forKey:) != nil guard |
| 9 | Dashboard stat cards show real streak, total sessions, and formatted focus hours from SessionStore | VERIFIED | DashboardView.swift lines 191-193: sessionStore.streak, sessionStore.totalSessions, sessionStore.focusHoursFormatted. @StateObject. No mock vars remain in file |
| 10 | Weekly activity section is completely removed from Dashboard | VERIFIED | grep for weeklyData, mockStreak, WeeklyEntry, barHeight returns no matches in DashboardView.swift |
| 11 | Session preferences (duration) are restored when DashboardView appears | VERIFIED | .onAppear calls SessionPreferencesStore().loadDuration() and sets focusDurationMinutes. Line 88-92 |
| 12 | Session preferences (selected apps) are restored when DashboardView appears | FAILED | loadSelectedApps() is never called in .onAppear. selectedAppNames hardcoded as [] everywhere. App selection wiring deferred to Phase 3 per plan note |
| 13 | Most recent 3 presets appear as tappable pills below the countdown ring (when presets exist) | PARTIAL | PresetPillsRow renders correctly when presets exist. When empty, renders nothing — no create affordance. User identified this as a gap during human verification |

**Score: 10/13 truths verified** (11 fully verified, 1 partial, 1 failed; 2 additional UX gaps identified as separate issues below)

---

## Required Artifacts

### Plan 01 Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `Tithe/Models/FocusSession.swift` | FocusSession struct and SessionOutcome enum | VERIFIED | 24 lines. struct FocusSession: Codable, Identifiable with all 7 required fields. SessionOutcome enum with completed/earlyExit/interrupted |
| `Tithe/Models/SessionPreset.swift` | SessionPreset struct | VERIFIED | 13 lines. struct SessionPreset: Codable, Identifiable with id, name, durationMinutes, selectedAppNames, lastUsedAt |
| `Tithe/Services/SessionStore.swift` | ObservableObject with session history, streak, totalSessions, focusHoursFormatted | VERIFIED | 89 lines (min 60). class SessionStore: ObservableObject. @Published sessions. record(), clear(), totalSessions, totalFocusMinutes, focusHoursFormatted, streak all present |
| `Tithe/Services/PresetStore.swift` | Struct with save/load/clear for preset array | VERIFIED | 24 lines. struct PresetStore with save/load/clear using AppGroup.defaults + JSONEncoder |
| `Tithe/Services/SessionPreferencesStore.swift` | Struct with save/load for duration and app names | VERIFIED | 43 lines. saveDuration/loadDuration with nil-guard, saveSelectedApps/loadSelectedApps, clear() |
| `Tithe/AppGroup.swift` | New Keys for session, presets, preferences | VERIFIED | 4 new keys: sessionHistory, focusDurationMinutes, selectedAppNames, presets — all present with tithe.domain.field naming |

### Plan 02 Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `Tithe/Screens/DashboardView.swift` | Session recording, real stats, preference restore, preset pills, save-preset sheet | VERIFIED with gaps | 330 lines (min 200). @StateObject SessionStore. FocusSession recording in stopSession(). .onAppear restores duration. PresetPillsRow wired. savePresetSheet present. Two UX gaps: no duration picker, no preset creation entry point |
| `Tithe/Views/PresetPillsRow.swift` | Reusable horizontal pill row for preset quick-select | VERIFIED | 46 lines (min 20). Loads 3 most-recent presets, renders pills, calls onSelect closure. Hides when empty (gap noted) |

### Plan 03 Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `Tithe/Screens/PresetsManagementView.swift` | Full preset list with edit/delete in Settings | VERIFIED | 154 lines (min 50). Empty state, preset rows with name/duration/app count, rename alert via Binding(get:set:), delete function |
| `Tithe/Screens/SettingsView.swift` | NavigationLink to PresetsManagementView | VERIFIED | Line 126: `NavigationLink(destination: PresetsManagementView())` inside SESSION section settingsGroup. Follows legalSection pattern |

---

## Key Link Verification

### Plan 01 Key Links

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `SessionStore.swift` | `AppGroup.swift` | AppGroup.defaults + AppGroup.Keys.sessionHistory | VERIFIED | AppGroup.defaults.set(data, forKey: AppGroup.Keys.sessionHistory) at line 80. Load at line 84 |
| `PresetStore.swift` | `AppGroup.swift` | AppGroup.defaults + AppGroup.Keys.presets | VERIFIED | AppGroup.defaults.set(data, forKey: AppGroup.Keys.presets) and .data(forKey: AppGroup.Keys.presets) |
| `SessionPreferencesStore.swift` | `AppGroup.swift` | AppGroup.defaults + AppGroup.Keys.focusDurationMinutes | VERIFIED | AppGroup.defaults.set(minutes, forKey: AppGroup.Keys.focusDurationMinutes) and object(forKey:) guard |

### Plan 02 Key Links

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `DashboardView.swift` | `SessionStore.swift` | @StateObject private var sessionStore = SessionStore() | VERIFIED | Line 13 of DashboardView.swift |
| `DashboardView.swift` | `SessionPreferencesStore.swift` | .onAppear restores duration | VERIFIED (partial) | Line 89: SessionPreferencesStore().loadDuration(). App names restore NOT wired |
| `DashboardView.swift` | `PresetStore.swift` | preset pills + save-preset sheet | VERIFIED | PresetStore().load() in PresetPillsRow and save-preset sheet. PresetStore().save() in sheet Save action |
| `DashboardView.swift` | `FocusSession.swift` | FocusSession creation in stopSession | VERIFIED | Lines 287-296: FocusSession(id:startedAt:endedAt:durationSeconds:targetDurationSeconds:selectedAppNames:outcome:) |

### Plan 03 Key Links

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `SettingsView.swift` | `PresetsManagementView.swift` | NavigationLink in session section | VERIFIED | Line 126: NavigationLink(destination: PresetsManagementView()) |
| `PresetsManagementView.swift` | `PresetStore.swift` | PresetStore().load/save for CRUD | VERIFIED | .onAppear: PresetStore().load(). deletePreset: PresetStore().save(). saveRename: PresetStore().save() |

---

## Requirements Coverage

| Requirement | Source Plan(s) | Description | Status | Evidence |
|-------------|---------------|-------------|--------|----------|
| SESS-01 | 02-01, 02-02 | Every focus session is recorded with start time, end time, duration, selected apps, and outcome | VERIFIED | FocusSession struct has all 7 fields. stopSession() creates and records FocusSession with .completed or .earlyExit. 22 unit tests cover persistence and round-trip |
| SESS-02 | 02-01, 02-02 | Dashboard displays real streak count | VERIFIED | SessionStore.computeStreak() verified by 6 tests. DashboardView line 191 uses sessionStore.streak |
| SESS-03 | 02-01, 02-02 | Dashboard displays real total sessions and total focus hours | VERIFIED | SessionStore.totalSessions and focusHoursFormatted verified by tests. DashboardView lines 192-193 wired |
| SESS-04 | 02-01, 02-02, 02-03 | User can save a session preset (blocked apps + duration) for one-tap repeat | PARTIAL | Save path: post-session sheet saves preset (DashboardView). One-tap load: PresetPillsRow. Management: PresetsManagementView accessible via Settings. Gap: no way to create preset from Dashboard before first session completion; preset pills invisible on fresh install |
| SESS-05 | 02-01, 02-02 | Session preferences from Screen6 (blocked apps, duration) persist across app launches | PARTIAL | Duration: SessionPreferencesStore persists and restores focusDurationMinutes correctly. Blocked apps: store layer works (testPersistAndReloadApps passes) but loadSelectedApps() is never called in DashboardView .onAppear — app selection not present on Dashboard yet (deferred to Phase 3 per plan). Additionally, no UI control to change duration on Dashboard before starting |

---

## Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `DashboardView.swift` | 243, 293 | selectedAppNames: [] hardcoded | Warning | Presets and sessions record with empty app lists. App selection wired in Phase 3, but means SESS-04 presets don't capture blocked apps in v2 plans either |
| `PresetPillsRow.swift` | 27 | `if !recentPresets.isEmpty` with no else branch | Warning | Entire preset area invisible on fresh install. No affordance for users who haven't completed a session yet |

No blocker anti-patterns (return null, TODO, empty implementations) found in Phase 2 files.

---

## Human Verification Required

### 1. Duration Picker Flow

**Test:** Build and run in Simulator. On Dashboard, attempt to change session duration before tapping Begin.
**Expected:** A stepper, wheel picker, or equivalent control is visible and interactive. After changing duration, Begin should start a session of the new length.
**Why human:** UI interactivity and layout cannot be verified programmatically. This control does not exist yet — this test will fail until the gap is closed.

### 2. Preset Creation on Fresh Install

**Test:** Delete the app, reinstall (or reset simulator). Navigate to Dashboard. Attempt to create or access a preset before completing any session.
**Expected:** Some affordance exists (e.g., "Create preset", "+", or navigation to PresetsManagementView) that does not require completing a session first.
**Why human:** Empty-state UX discoverability requires visual and navigational inspection. This affordance does not exist yet — this test will fail until the gap is closed.

### 3. Full Session Recording and Stats Update

**Test:** Start a short session (adjust duration if a picker exists), complete it, save as preset named "Test", verify stat cards update.
**Expected:** Streak → 1, Sessions → 1, Focus → appropriate formatted value. Preset pill "Test" appears below ring.
**Why human:** Requires running the live timer and observing real-time UI updates.

---

## Gaps Summary

Three gaps are blocking full phase goal achievement:

**Gap 1 — SESS-05 partial: No duration picker on Dashboard (UX)**
The `focusDurationMinutes` state variable is correctly persisted and restored. However, there is no interactive control on the Dashboard for users to see or change the session duration. The value displayed inside the ring ("25 min") is a static `Text` label. Users cannot adjust duration before starting. This means the "session preferences survive app restarts" goal is invisible to users — the duration is silently restored but there is no way to observe or change it.

**Gap 2 — SESS-05 partial: Selected apps not restored in DashboardView (wiring)**
`SessionPreferencesStore.loadSelectedApps()` is never called in DashboardView's `.onAppear`. The `selectedAppNames` is hardcoded as `[]` in all FocusSession and SessionPreset creation paths. The persistence store layer works correctly (tests pass), but the UI-level wiring is absent. Plan 02-02 explicitly deferred this to Phase 3, noting Dashboard has no app selection state yet — but the SESS-05 requirement covers both duration and blocked apps. A clarification is needed: either update SESS-05 to split the app-names wiring into Phase 3 scope, or Phase 3 must include this wiring.

**Gap 3 — SESS-04 partial: No preset creation entry point on Dashboard before first session completion (UX)**
PresetPillsRow renders nothing on a fresh install. The only way to create a preset is via the post-session save sheet, which only appears after a `.completed` outcome. PresetsManagementView in Settings shows an empty state that says "Complete a session to save it as a preset." — providing no independent creation path. Users have no way to access or discover the preset feature until after their first completed session. This degrades the "one-tap repeat" promise of SESS-04.

---

*Verified: 2026-03-22*
*Verifier: Claude (gsd-verifier)*
