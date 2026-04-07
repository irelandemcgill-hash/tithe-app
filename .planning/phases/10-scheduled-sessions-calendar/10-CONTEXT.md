# Phase 10: Scheduled Sessions + Calendar - Context

**Gathered:** 2026-04-07
**Status:** Ready for planning

<domain>
## Phase Boundary

Users can create recurring focus schedules that auto-activate at configured times, start ad-hoc Quick Focus sessions from the Dashboard, and optionally let confirmed calendar events trigger focus sessions. Quick Focus replaces the existing "Begin Focus" card.

</domain>

<decisions>
## Implementation Decisions

### Quick Focus experience
- Quick Focus **replaces** the existing "Begin Focus" card on Dashboard — one entry point, not two
- Duration picker is an **iOS-native scroll wheel** (like a time picker) — replaces the current stepper. Feels physical and tactile per brand principles
- Range: **5-120 min in 5-min steps** (24 options). Default: 25 min
- **Reuses last-used app list** silently — no app picker required. "Change apps" link available but not required for starting
- Shows a **compact summary before start**: "25 min · $10 to savings · 6 apps blocked" + Start button. View-only — not editable inline. To change defaults, go to Settings
- Uses **user's default redirect method and amount** — not prompted each time
- **Presets become Quick Focus shortcuts**: tapping a preset pill auto-fills the scroll wheel and shows the compact summary. One tap to start. Presets are saved Quick Focus configs, not a separate flow

### Auto-activation behavior
- Shields **activate immediately** at scheduled time — no warning notification, no snooze. The user set the schedule; they honor it
- If a manual/Quick Focus session is already running: **extend to cover both** — if the active session ends before the schedule's end time, continue blocking until the schedule's end time
- **No skip option** — to change, edit or disable the schedule in Settings. Aligns with Tithe's commitment philosophy
- Each schedule uses its **own per-schedule config**: app list, redirect method, and amount (already modeled in FocusSchedule SwiftData schema)

### Calendar integration UX
- Opt-in via **Settings toggle**: "Sync with Calendar". First toggle requests EventKit `requestFullAccessToEvents` permission
- **User tags specific calendars** that trigger sessions (e.g., "Work" calendar triggers, "Personal" does not). Calendar picker in Settings after opt-in
- Calendar-triggered sessions use **user's default method/amount** — no per-calendar config. Calendar events just create the time block
- **BGAppRefreshTask + foreground rescan**: background rescan every ~15 min, foreground rescan on app open as fallback. iOS may throttle background tasks but foreground catch-up ensures no missed events
- Calendar-triggered sessions defer to active sessions (never override a running session, per CAL-03)

### Claude's Discretion
- Scroll wheel visual styling (colors, size, font within Tithe design system)
- SessionSource enum design and integration
- Schedule CRUD UI layout (ScheduleEditorView in Settings)
- CalendarEventProxy App Group structure
- BGAppRefreshTask identifier naming and registration
- How "extend to cover both" merges session tracking (one record or two)
- Dashboard "next scheduled session" indicator design

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- **FocusSchedule** (SchemaV1.swift): SwiftData model already exists with dayOfWeek, startTime, endTime, appSelectionData, redirectMethod, redirectAmount, isEnabled. Ready to use.
- **SessionService** (Services/SessionService.swift): Full session lifecycle with DeviceActivitySchedule + ManagedSettingsStore shield enforcement. Reuse `startSession()`, shield apply/remove, reconcile patterns.
- **FamilyActivityPicker**: Already wired in SessionSetupView — serializes FamilyActivitySelection to AppGroup. Reuse for schedule creation.
- **PresetStore** (Services/PresetStore.swift): Manages saved session presets. Adapt to work as Quick Focus shortcuts.
- **SessionPreferencesStore** (Services/SessionPreferencesStore.swift): Stores last-used duration and app names. Source for Quick Focus defaults.

### Established Patterns
- **AppGroup.defaults**: All session state flows through App Group UserDefaults for extension access. Phase 10 schedule keys follow same pattern.
- **One-shot DeviceActivitySchedule**: Phase 4 established pattern — full date components, not repeating. Scheduled sessions will need recurring schedule registration.
- **Shield enforcement**: ManagedSettingsStore named `.titheSession` blocks applicationTokens + categoryTokens.

### Integration Points
- **DashboardView**: Replace "Begin Focus" card (duration stepper + CTA) with Quick Focus scroll wheel card
- **SettingsView**: Add schedule management section + calendar toggle
- **TitheApp.swift**: Root-level `.task` modifier for schedule checking on foreground
- **AppGroup.Keys**: New keys for scheduled session state, calendar sync preference

</code_context>

<specifics>
## Specific Ideas

- Scroll wheel should feel like "a physical detent clicking into place" — consistent with the haptic system (light impact on increment)
- Compact summary before start ("25 min · $10 to savings · 6 apps") uses the same understated typography as the rest of Dashboard — not a modal or alert, just inline text below the wheel
- "Extend to cover both" when scheduled session overlaps an active session means the user stays in focus longer — this is a feature, not a conflict

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 10-scheduled-sessions-calendar*
*Context gathered: 2026-04-07*
