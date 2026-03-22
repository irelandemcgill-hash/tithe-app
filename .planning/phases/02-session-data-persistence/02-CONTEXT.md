# Phase 2: Session Data Persistence - Context

**Gathered:** 2026-03-22
**Status:** Ready for planning

<domain>
## Phase Boundary

Record every focus session durably, replace mock dashboard stats with real computed data, persist session preferences across launches, and support saveable session presets. This phase builds the data layer — no blocking/enforcement logic (that's Phase 3-4).

</domain>

<decisions>
## Implementation Decisions

### Dashboard stats display
- Keep existing 3-card layout (Streak / Sessions / Focus) — wire to real data instead of mocks
- Remove weekly bar chart for now — not enough real data to be meaningful at launch
- Focus hours displayed as hours + minutes format ("12h 30m")
- Zero state: Claude's discretion — pick the best approach for the brand

### Session presets UX
- Presets accessible from both Dashboard (quick-select pills below timer) and a management screen in Settings
- Dashboard shows most recent 3 presets; full list with edit/delete in Settings
- User-named presets ("Deep Work", "Morning Focus") — user types a name when saving
- Unlimited presets allowed
- When to save: Claude's discretion — pick the best UX moment (before starting, after completing, or both)

### Session outcome model
- **Streak rule**: Only fully completed sessions (timer reached zero) count toward streak. At least one per day to maintain.
- **Early exit**: Recorded with actual duration + outcome "early_exit" — counts toward total sessions count but NOT toward streak
- **Focus hours**: Claude's discretion — decide whether early-exit actual time counts toward total or only completed sessions
- **System interruption** (crash, call, restart): Claude's discretion — decide between "early_exit" (strict) or a separate "interrupted" outcome (lenient). Pick what's fair and technically feasible.

### Claude's Discretion
- Zero-state Dashboard presentation
- Preset save moment (before session, after session, or both)
- Whether early-exit time counts toward total focus hours
- System interruption outcome classification

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `AppGroup.swift` — shared constants, `AppGroup.defaults`, `AppGroup.Keys` (Phase 1). New session keys go here.
- `OnboardingStore.swift` — per-domain store pattern with save/load/clear. SessionStore should follow this shape.
- `DashboardView.swift` — existing 3-card stats row (`statCard()` helper) and weekly chart. Mock data at lines 251-267.
- `WeeklyEntry` struct in DashboardView — can be removed when weekly chart is removed.
- `Screen6_FirstSession.swift` — has duration selector and app selector UI. Session preferences originate here.

### Established Patterns
- Per-domain store: struct with save/load/clear using `AppGroup.defaults` + `AppGroup.Keys`
- `@Published var ... { didSet { Store().save(...) } }` pattern for auto-persistence
- `DashboardColors` adaptive palette for any new UI (stat cards, preset pills)
- `CormorantGaramond-SemiBold` for stat values, `Inter-Medium` for labels

### Integration Points
- `DashboardView.mockStreak`, `mockTotalSessions`, `mockTotalHours` — replace with real computed properties
- `DashboardView.weeklyData` — remove entirely
- `DashboardView.startSession()` / `stopSession()` — these will write session records
- `NotificationService.shared.fireSessionComplete()` — already called on timer completion

</code_context>

<specifics>
## Specific Ideas

- Preset pills on Dashboard should match the existing brand aesthetic (DashboardColors, corner radius 24, Inter font)
- The 3-card stat layout is proven and users will see it immediately — don't over-design

</specifics>

<deferred>
## Deferred Ideas

- **Onboarding design/copy edits** — user has visual and copy changes for onboarding screens. Batch as a polish phase or add to Phase 7 pre-launch hardening. Don't interrupt feature build for visual tweaks.
- **Weekly activity chart with real data** — removed for now, revisit once users have accumulated enough session history to make it meaningful.

</deferred>

---

*Phase: 02-session-data-persistence*
*Context gathered: 2026-03-22*
