# Tithe Calendar & Scheduling — Adoption Plan from the Structured Research

**Prepared 2026-08-02 (Phase 3 of 3).** Companion to
[`docs/research/STRUCTURED_RESEARCH.md`](../research/STRUCTURED_RESEARCH.md). Every repo
claim below was verified by direct read on 2026-08-02 against branch
`ui-ux-audit-polish`; every recommendation names the files it touches. Launch context:
RC not yet cut, submission targeted Aug 1–10 — the pre-launch tier is deliberately
near-empty.

**Standing constraints honored throughout:** brand law (no streaks, urgency, social
comparison, unread indicators, trend/history metrics, engagement bait); the money-path
hard gate (consequence/redirect logic never changes without explicit founder approval);
SwiftData schema migrations are founder-gated; voice is observational ("the app notices;
it never coaches").

---

## 0. What actually exists today (grounding — verified, with discrepancies)

The brief's context section describes a scheduling surface that is substantially
**not** what ships. Code is truth; four discrepancies matter for this plan:

1. **"Intentions" do not exist.** There is no scheduled-intention entity anywhere
   (repo-wide grep: the word appears only as the adverb "intentionally").
   `FocusSession.sessionIntent` is a why-note captured at *live* session start
   (`Tithe/Services/SessionIntentInput.swift`), not a future commitment. Scheduling is
   exactly one shape: **weekly-recurring `SchemaV4.FocusSchedule`** (weekday 1–7 +
   start/end time + apps + enabled flag). **One-off dated sessions cannot be
   represented.** There is additionally the calendar trigger (below) and the onboarding
   Starting Schedule intake that *creates* FocusSchedule rows
   (`StartingScheduleFlowView` → `StartingScheduleBuilder.build()` →
   `ScheduleService.register`).
2. **There is no "circle," and nothing about schedules ever leaves the device.** The
   client's complete Firestore surface (grep of `db.collection`/`db.document`):
   `users` search, `users/{uid}/connections` read, `users/{uid}/sessionEvents` write,
   `stats/global` listener, friend-doc listener, `users/{uid}/presence/current` write.
   No schedule path exists. The friends/presence surface (`CommunityView`,
   `FriendsListView`, `CommunityService.startListening`) is built but unreachable from
   any live root, and `writePresence` hard-returns unless `profile.communityOptIn`
   (`CommunityService.swift:397`) — a field with **no UI writer anywhere**, so presence
   writes are a permanent no-op today. "Now and next, never before" is currently
   "nothing, for nobody."
3. **Notifications are not "none / default off."** `ScheduleService.register()`
   schedules a **5-minutes-before local reminder for every enabled schedule**
   (`ScheduleService.swift:85-95` → `NotificationService.scheduleScheduleReminder`,
   `NotificationService.swift:275`), and the gating preference
   `notifRemindersEnabled` **defaults to `true`** (`NotificationService.swift:40`).
   A session-completion notification also exists. There is no session-invitation
   mechanism of any kind (`inviteTokens` are friend-connection links, not session
   invites).
4. **"Broken is opaque" is true at the data layer — vacuously.** `writeSessionEvent`
   sends only `type` ("start"/"end") + timestamps, **no outcome field**
   (`CommunityService.swift:350-364`); an early exit and a completion are
   byte-identical server-side. Nothing displays it anyway (see #2).

Additional verified facts the plan builds on:

- Views: `ScheduleMonthView` is the live Schedule tab root (`TitheApp.swift:388`);
  `ScheduleDayView` is its drill-down; `ScheduleListView` (reachable via Settings →
  My Schedules) owns **deletion** (swipe → `unregister` + `modelContext.delete`,
  `ScheduleListView.swift:135-136`); `ScheduleEditorView` is the single create/edit
  surface (defaults: Monday, 9:00–10:00, method "future", $10 —
  `ScheduleEditorView.swift:12-16`). Month/day chevrons are **decorative — no month
  paging exists** (`ScheduleMonthView.swift:147-148`).
- Runtime: registration = one weekly-repeating `DeviceActivitySchedule` named
  `tithe.schedule.{uuid}` + three per-schedule App Group keys (`.appsData`,
  `.redirectMethod`, `.redirectAmount`). The extension applies shields at
  `intervalDidStart`, **defers to any live session** (writes
  `tithe.schedule.deferredScheduleID`), and uses per-schedule `.appsData` with
  fallback to the member's default `blockedAppsData`.
- **Dead money-adjacent UI (finding):** per-schedule `.redirectMethod` /
  `.redirectAmount` are written by the editor and ScheduleService but **read by
  nothing at runtime** — the consequence path always uses the global
  `selectedMethod`/`titheAmount`. `ScheduleOverviewRow`'s own doc comment records the
  founder ruling: *one method per member at launch*. The editor UI contradicts the
  ruling and the runtime.
- **Dead flag (finding):** `scheduleDeferredID` is written by the extension and read
  by nothing in the main app — a deferred (skipped) scheduled block vanishes silently.
- Calendar trigger: `CalendarService.rescanIfEnabled()` (EventKit, opt-in via
  `enableCalendarSync`, flag written only after permission) → confirmed events
  starting within 15 min → `triggerIfAllowed` → `SessionService.startSession(source:
  .calendar)` with duration = now→event-end and the member's default app list
  (`CalendarService.swift:169-193`). Google Calendar is a read-only source hint;
  tokens live server-side under `integrations` (Cloud Functions only).
- Adjacent built-but-unwired assets this plan can consume instead of building new:
  `GoalStore` + `GoalAttributionEngine` (zero consumers), `PresetPillsRow` (orphaned
  view), `SessionPreset`/`PresetStore` (store live, pills unmounted).

---

## 1. Adopt (each item: mechanic → problem → translation → files → effort)

### A1. Kill or wire the dead per-schedule Method/Amount controls — **pre-launch**

- **Structured mechanic:** none — this is audit fallout the plan cannot skip, because
  every later item builds on the schedule editor.
- **Problem in Tithe's terms:** the editor lets a member set "this Tuesday block
  redirects $25 to charity" and the runtime will charge her **global** method/amount
  instead. On a money app, UI that misdescribes the consequence is a trust defect, not
  polish.
- **Translation:** remove the Method/Amount pickers from `ScheduleEditorView` and stop
  writing the two dead App Group keys; the block inherits the member's standing
  redirect, and the editor *says so* in one observational line ("Uses your standing
  redirect — $10 to your Future."). The alternative direction — wiring per-schedule
  redirects into the consequence path — contradicts the recorded founder ruling (one
  method per member) and touches consequence dispatch, so it is not proposed; if the
  founder wants it, it is a founder-gated money-path project, not a cleanup.
- **Files:** `Tithe/Screens/Schedules/ScheduleEditorView.swift` (:15-16, :131-…,
  save()), `Tithe/Services/ScheduleService.swift` (:82-83, :110-111),
  `Tithe/Models/SchemaV4.swift` fields stay (schema untouched — values just go unused),
  `TitheTests/ScheduleServiceTests.swift`.
- **Effort: S.** **Tier: pre-launch** — it is deletion-only, no schema change, no new
  behavior, and it removes a live misrepresentation before App Review. Requires
  founder sign-off (money-adjacent display).

### A2. Tap-a-gap-to-commit (Structured's "Add Task in a free time slot" + 15-min default)

- **Mechanic:** in Structured, empty timeline space is directly tappable and the editor
  opens pre-filled with that slot; a new task defaults to a small duration, so planning
  the next block costs two taps.
- **Problem:** Tithe's `ScheduleDayView` renders scheduled blocks but empty time is
  inert; creating a block means opening the editor cold, whose defaults (Monday 9:00)
  usually describe the wrong slot. The cost of *claiming* the next hour is the whole
  reason a member wouldn't.
- **Translation:** tap an empty stretch on the day board → `ScheduleEditorView` opens
  pre-filled (that weekday, that start, 60-min default, member's default apps).
  Nothing else: no suggestion engine, no "you have free time!" prompt — the gap is
  tappable, never advertised. Quiet affordance only visible on the tapped state.
- **Files:** `Tithe/Screens/Schedules/ScheduleDayView.swift` (gap hit-testing + row),
  `Tithe/Screens/Schedules/ScheduleEditorView.swift` (prefill init),
  `Tithe/Screens/Schedules/ScheduleOverviewRow.swift` (shared board components if the
  gap renders there).
- **Effort: S–M.** **Tier: fast follow** — pure additive UI, but it's new interaction
  surface and the RC window is closed.

### A3. A Replan analog for deferred blocks — consume `scheduleDeferredID`

- **Mechanic:** Structured's Replan — unfinished items are presented **one at a time**
  with four calm verbs (reschedule / done / inbox / let it go), nothing automatic, an
  explicit "let it go," opt-in prompt.
- **Problem:** when a scheduled block is skipped because a live session already owned
  the store, the extension records it (`scheduleDeferredID`) and Tithe then does
  **nothing** — the block silently didn't happen. Silence here isn't calm, it's a data
  leak in the member's own commitment record.
- **Translation — what gets stripped:** no swipe-verb carnival, no colored emoji
  actions, no daily prompt, no notification. On the next app open after a deferral,
  the day board shows one quiet line on the affected block: "This block gave way to a
  live session." with exactly two actions: **Keep next week** (default, does nothing —
  the weekly schedule already repeats) and **Let it go** (disables/deletes via the
  existing `ScheduleListView` paths). One decision, no queue, no badge, disappears
  once acted on or after the day passes. This is "the app notices" in its purest form.
- **Files:** `Tithe/AppGroup.swift` (typed accessor for `scheduleDeferredID` — key
  exists at :293), `Tithe/TitheApp.swift` scene-active handler (read+clear flag),
  `Tithe/Screens/Schedules/ScheduleDayView.swift` (the one-line state),
  `Tithe/Services/ScheduleService.swift` (disable path exists via `unregister`),
  `TitheTests/` new coverage.
- **Effort: M.** **Tier: fast follow.** Brand-law check: no unread indicator (the note
  lives in place, no badge), no guilt copy, no history metric (yesterday's note
  expires).

### A4. Month paging (fix the decorative chevrons)

- **Mechanic:** Structured's month view is navigable (swipe between months); its whole
  value is *seeing commitments at distance*.
- **Problem:** Tithe's month board renders only the current month; the chevrons are
  documented as "decorative until month paging lands"
  (`ScheduleMonthView.swift:147-148`). A member cannot look at next month at all.
- **Translation:** wire the existing chevrons + horizontal swipe to page months.
  Nothing else changes; dots stay dots (Tithe's month view already shows *future*
  commitments only, which is the "now and next" posture — do not add past-density
  rendering, see Rejected R7).
- **Files:** `Tithe/Screens/Schedules/ScheduleMonthView.swift` (month state, paging,
  `MonthBoardMetrics`), `Tithe/Screens/Schedules/ScheduleDayView.swift` (date-driven
  init already exists).
- **Effort: S.** **Tier: fast follow.**

### A5. One-off dated sessions ("this Thursday 2–4pm, once")

- **Mechanic:** Structured's atomic unit is a *dated* block; recurrence is the add-on.
  Tithe has it inverted: recurrence is the only unit.
- **Problem:** a member who wants to protect one specific afternoon must create a
  permanent weekly schedule and remember to delete it — the commitment shape most
  people actually make (one appointment with themselves) is unrepresentable.
- **Translation:** an optional `oneOffDate: Date?` on the schedule concept. When set,
  registration uses a **non-repeating** `DeviceActivitySchedule` (the session
  machinery already supports one-shot scheduling — `ShieldEnforcementService.
  makeSchedule(durationMinutes:)` builds exactly this shape for live sessions) and the
  record self-cleans after the window passes. Editor grows a "Just once" toggle
  (default off, keeping weekly as the primary shape — Tithe's point of view is
  *practice*, not calendar management).
- **Two valid directions, tradeoff stated:**
  - **(a) Schema change** — add the field to `FocusSchedule` in a SchemaV5. Clean
    model, real migration cost, **founder-gated** (schema migrations are a hard stop
    per the engineering method) and V4 lightweight-migration precedent applies.
  - **(b) No schema change** — a parallel lightweight store (App Group JSON, like
    `PresetStore`) for one-offs, rendered alongside `@Query` results on the boards.
    Ships without migration risk; costs a second source of truth the boards must merge
    forever.
  - (a) is the honest long-term model; (b) is the reversible experiment. Founder
    picks.
- **Files:** `Tithe/Models/SchemaV4.swift` (+`TitheMigrationPlan.swift`, direction a)
  **or** new `Tithe/Services/OneOffScheduleStore.swift` (direction b);
  `Tithe/Services/ScheduleService.swift` (`makeWeeklySchedule` gains a one-shot
  variant); `ScheduleEditorView`, `ScheduleDayView`, `ScheduleMonthView`,
  `ScheduleListView`; `DeviceActivityMonitorExtension.swift` (interval-end cleanup);
  `TitheTests/ScheduleServiceTests.swift`.
- **Effort: L.** **Tier: later** (schema/founder gates; highest-value item in this
  plan once launch settles).

### A6. The intentions inbox — undated commitments (Structured's inbox, Tithe-shaped)

- **Mechanic:** Structured's inbox is pressure-free capture: things that matter but
  have no date yet; checkable in place; schedulable when ready. Its most-praised
  non-timeline feature (research §5).
- **Problem:** Tithe has nowhere to hold "I owe my thesis two hours this week" before
  it has a slot. The member either schedules immediately or loses the commitment.
- **Translation — what gets stripped:** no counts anywhere (an inbox with a number on
  it is an unread indicator — banned), no aging, no sort-by-staleness, no due dates
  (see R5). A flat, quiet list of named commitments; each row offers "Claim a time" →
  prefilled editor (A2's init). Voice: "Waiting for a time," not "overdue."
- **Two valid directions, tradeoff stated:**
  - **(a) Consume the built-but-unwired Goals layer** — `GoalStore` +
    `GoalAttributionEngine` already exist with tests and zero consumers, and Clarity's
    "Goals" card currently fakes it (renders the Habits card instead). Intentions =
    Goals with a "claim a time" action; one concept, and Clarity's dead card becomes
    real. Risk: couples the Schedule tab to Clarity's semantics before Clarity's
    design has founder/Daniel direction.
  - **(b) A dedicated lightweight store on the Schedule tab** — new small store +
    section above the month board. Cleaner separation, but builds a *third* unwired
    capture concept next to `GoalStore` and `PresetStore`, which is how this codebase
    accreted dead surfaces in the first place.
  - Recommendation lean: (a), *after* checking with the product designer — but both
    are presented because (a) has a dependency on Clarity's direction.
- **Files (a):** `Tithe/Services/GoalStore.swift` (exists), `Tithe/Screens/Schedules/
  ScheduleMonthView.swift` (section mount), `ScheduleEditorView.swift` (prefill from
  goal), `Screens/AuditHistoryView.swift:160-222` (`ClarityHomeView`'s Goals card
  becomes real). **Files (b):** new store + same view mounts.
- **Effort: M–L.** **Tier: later.**

### A7. Calendar-trigger visibility (make the existing automation legible)

- **Mechanic:** Structured imports calendar events *inline* so the plan and the
  calendar are one surface. Tithe's analog already ships (the EventKit trigger) but is
  invisible until the moment it fires a session.
- **Problem:** a member with calendar sync on has commitments Tithe knows about that
  appear nowhere on her Schedule boards — then a session "starts itself." Legibility,
  not new automation, is the gap.
- **Translation:** render upcoming *confirmed* events from the already-fetched window
  as hairline ghost rows on `ScheduleDayView` (title + time only, no RSVP data, local
  render only, nothing persisted, nothing sent anywhere). No new fetch scope —
  `fetchUpcomingEvents` and `calendarSelectedIDs` already bound it.
- **Files:** `Tithe/Services/CalendarService.swift` (expose the scanned proxies),
  `Tithe/Screens/Schedules/ScheduleDayView.swift` (ghost row),
  `Tithe/Views/CalendarChooserView.swift` untouched.
- **Effort: M.** **Tier: later** — valuable, but it widens the day board's data
  sources and deserves design time; the trigger works without it.

---

## 2. Surfaced for founder ruling (brand-law conflicts I am not resolving)

Per the brief's stop condition, these are flagged, not planned:

- **C1 — The 5-minute schedule reminder defaults ON** (`NotificationService.swift:40`),
  contradicting the brief's stated posture ("default off"). Case to keep: it reminds
  the member of *her own* commitment — arguably the one notification that serves the
  practice. Case to flip: Tithe's Algorithm Audit teaches notification re-entry as a
  manipulation vector, and a default-on notification is a default the member never
  chose. Either answer is one line in `registerDefaultPreferences`; the ruling is
  what's needed, plus a Settings toggle audit (`SettingsView` session section) either
  way.
- **C2 — Cycle-aware planning (Structured's free Cycle Season / Energy Monitor).**
  Aimed at exactly Tithe's demographic, and the research's only mainstream planner
  feature framed on energy rhythm rather than throughput. But: an energy *monitor* is
  a trend/history metric (banned), and phase-based scheduling suggestions are coaching
  ("the app notices; it never coaches"). If any version survives, it is a quiet,
  member-entered phase note on the day board with zero suggestions — and whether even
  that passes brand law is a founder call, likely with the CMO. Not planned in any
  tier.
- **C3 — Broken-session opacity is currently guaranteed by a missing field.**
  `sessionEvents` carries no outcome, which today *enforces* "the light goes out
  identically." Any future circle/presence work that adds outcome data would convert
  a brand promise from structural to policy-based. No action now; recorded so a future
  presence effort doesn't add the field casually.

---

## 3. Rejected (mandatory)

| # | Structured mechanic | One-line reason |
|---|---|---|
| R1 | **Structured AI day-drafting** ("plan my day for me," AI edit badges) | Coaching machine — violates "the app notices; it never coaches," and it's an upsell surface first. |
| R2 | **Review-prompt + scholarship-for-reviews growth strategy** (Starter Story) | Manufactured social proof; the Algorithm Audit teaches members to distrust exactly this. |
| R3 | **Check-off celebration styling / dopamine framing** | Tithe's completion is deliberately non-celebratory (bare completion, Decisions #28/#29); variable-reward adjacent. |
| R4 | **Premium icon packs / color-collection customization as retention** | Collection mechanics — engagement bait adjacent; Tithe's design tokens are locked anyway. |
| R5 | **Due dates on inbox items** (Structured's top user request) | Due-date pressure is an urgency mechanic — banned. Undated means undated (A6). |
| R6 | **Auto-move/auto-bump of missed blocks** (requested; Structured also refuses) | Silent forgiveness erases the weight of the commitment; recovery must be a member decision (A3). |
| R7 | **Past-density visualizations** (month view as done/not-done texture, energy overlays) | Trend/history metrics — banned; Tithe's month board stays future-facing ("now and next"). |
| R8 | **Multiple alerts per task + custom notification ladders** | Notification re-entry surface; one quiet reminder at most, pending C1. |
| R9 | **In-app usage counters as social proof** ("600K+ tasks daily") | Broadcast/status-through-display — against "quiet proof, not broadcast." |
| R10 | **Streak-like anything** | Banned outright; noted only because Structured's *absence* of streaks is evidence the model works without them. |
| R11 | **Shared schedules / schedule broadcast to friends** (requested feature there) | No live circle exists (verified §0.2), presence is dormant by design, and scheduled-item visibility would need new wire surface — out of scope and brand-risky. |

---

## 4. Tier summary with justification

**Pre-launch (August — RC imminent, so deletion-only):**
- **A1** dead Method/Amount controls (S, founder sign-off) — removes a live
  misrepresentation about money before App Review; strictly reduces code.

**Fast follow (first post-launch builds):**
- **A2** tap-a-gap prefill (S–M) — smallest planning-friction win, no new concepts.
- **A3** deferred-block notice (M) — closes an existing silent data loss with one
  quiet decision; consumes a flag that already ships.
- **A4** month paging (S) — finishes shipped UI whose affordance already exists.
- **C1 ruling** implementation (S) — whichever way the founder rules.

**Later (design-involved or gated):**
- **A5** one-off sessions (L; schema/founder gate; two directions).
- **A6** intentions inbox (M–L; two directions; Clarity dependency).
- **A7** calendar ghost rows (M; design pass).
- **C2** cycle-aware — only if the founder rules any version brand-legal.

**Sequencing logic:** pre-launch takes only what makes the shipped app *more* honest
with zero new behavior; fast-follow items each finish something already half-shipped
(a tappable board, a written-but-unread flag, chevrons that exist); later items are
the ones that create new commitment shapes and therefore deserve the designer and the
founder at the table.
