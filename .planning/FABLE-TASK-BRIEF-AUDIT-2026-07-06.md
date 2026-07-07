# Fable Task Brief — V1 Audit Report (Task 01 + Task 04 partial)

> Date: 2026-07-06 · Branch `ui-ux-audit-polish` · Source brief: `~/Downloads/Tithe_Fable_Task_Brief.md`
> Scope: the two V1 launch-critical items per the brief's phasing — Task 01 (Calendar Integration Audit) and Task 04 partial (UserProfile V2 schema confirmation). Tasks 02/05 and the Task 04 remainder are V1.1 and not covered here.
> Read-only audit. No code was modified.

---

## 0. Conflicts the founder must reconcile first

1. **Which calendar architecture is the launch path?** The task brief audits the EventKit path (Decision Log §4B). But the locked spec (`.planning/specs/google-calendar-integration.md`, founder Q&A 2026-06-04) demoted `CalendarService` (EventKit) to a **dormant device-calendar fallback** and made the launch path a server-side Google Calendar API v3 integration (Cloud Functions, OAuth verification = launch GATE 3). Both exist in code today. The defects below in the EventKit path matter only to the extent that path still ships.
2. **Launch date.** The brief says V1 launches **July 27**; `.planning/FABLE-12H-PROMPT.md` (also dated 2026-07-06) says the target is **Aug 10** with build 9 archived.
3. **Founder-gated fixes.** Several recommended fixes below require SwiftData schema changes or root-navigation changes — both explicitly founder-gated per the repo's standing guardrails. None were made.

---

## 1. TASK 01 — Calendar Integration Audit

### Scope-item verdicts

| # | Item | Verdict |
|---|---|---|
| 1 | Permission Settings-only, never onboarding | PASS |
| 1b | Denied state → sheet + Settings.app deep link | **FAIL — silent failure** |
| 2 | CalendarEventProxy Codable → App Group; extension reads it | **PARTIAL — proxy written but never read (dead pipe)** |
| 2b | Extensions never call EventKit/Plaid/HealthKit/Firestore | PASS |
| 3 | SessionSource stored on every session model | **FAIL — enum exists, never persisted** |
| 3b | Calendar defers to active session | PASS (guard at `CalendarService.swift:90`) |
| 3c | One shared priority guard; one ManagedSettingsStore writer | **FAIL — calendar-only guard; scheduled path unguarded; 4 writers, no arbitration** |
| 4 | BGAppRefreshTask 15-min rescan + foreground fallback | PASS (with caveats) |
| 5 | `event.status == .confirmed` before every trigger | **PARTIAL — see P0 #1 below** |
| 6 | SessionSource.calendar queryable for analytics | **FAIL** |
| 7 | App Group key collisions | PASS (`tithe.calendar.*` namespaced cleanly) |
| 8 | UX copy brand voice | PARTIAL — existing strings pass (no em dashes, second person); two required surfaces (denied sheet, calendar session card) do not exist |
| 9 | Hardcoded strings | FAIL — all calendar copy inline; none in `CopyBank.swift` |
| 10 | Test coverage | PARTIAL/thin — priority-guard test asserts nothing; denied/status-filter untested |

### Decision Log §4B risk/mitigation pairs

| Pair | Verdict |
|---|---|
| A. Competing sessions → calendar defers | PASS (guard exists; untested; fails open if sessionService nil; nothing stops quickFocus stomping a calendar session) |
| B. Silent failure on denied permission | **FAIL — unimplemented** |
| C. Cancelled/tentative events firing | PARTIAL (filter exists but wrong — see P0 #1) |
| D. Extension never calls EventKit; proxy in App Group | PARTIAL (proxy written; **no consumer exists**; triggering happens in main app) |
| E. Same-day additions → 15-min BG rescan + foreground fallback | PASS (iOS best-effort caveat; expiration-handler double-completion race) |

### Prioritized defects (pre-launch, if the EventKit path ships)

**P0**
1. **`.confirmed` filter drops `EKEventStatus.none` events** (`CalendarService.swift:127`). Ordinary personal events with no invitees carry status `.none`, so calendar triggering will not fire for most users' own events. Fix: exclude `.canceled` and `.tentative` explicitly instead of requiring `.confirmed`. Add tests.
2. **Denied permission is a silent failure** (`SettingsView.swift:124-128`). Result of `requestCalendarAccess()` is discarded; toggle stays ON; rescans silently no-op. Fix: on denial flip the toggle off and present a sheet with `UIApplication.openSettingsURLString` (pattern already exists at `Screen7_FamilyControlsPriming.swift:143-144`).
3. **SessionSource never persisted.** No `source` field on any session model (SchemaV1/V2/V3, `FocusSession.swift`); `startSession` takes no source param; history has no calendar session card; analytics requirement fails. Fix requires an additive schema change (founder-gated).

**P1**
4. No shared priority guard — move the is-active check into `SessionService.startSession` as the single choke point implementing scheduled > quickFocus > calendar.
5. **Scheduled sessions shield the wrong app set**: `DeviceActivityMonitorExtension.swift:30` reads `tithe.session.blockedAppsData` (last session's list) instead of the per-schedule `tithe.schedule.{uuid}.appsData` written at `ScheduleService.swift:81`; `scheduleDeferredID` is written by nothing. (Adjacent to calendar scope but breaks the priority model.)
6. Dead proxy pipe: `tithe.calendar.pendingEvent` written (`CalendarService.swift:81`), never read, never cleared — wire the consumer or delete the write.

**P2**
7. Session duration wrong for near-future events: `triggerIfAllowed` starts now with duration = event length, so sessions end before the meeting does (`CalendarService.swift:92-102`).
8. BG task expiration-handler assigned after work dispatch → double `setTaskCompleted` race (`TitheApp.swift:176-181`).
9. Test debt: `testPriorityGuard_activeSession_doesNotTrigger` passes `sessionService: nil` and asserts nothing; denied path, status filtering, toggle gating, 15-min interval all untested.

**P3**
10. Copy centralization: move calendar strings into `CopyBank.swift`; align `Info.plist` permission copy with "redirect" system language. No brand-voice or em-dash violations in existing strings.

---

## 2. TASK 04 (partial) — UserProfile V2 Schema Confirmation

### Verdicts

| Item | Verdict |
|---|---|
| `communityOptIn: Bool` default false | EXISTS but deprecated dead code (`SchemaV1.swift:40`, read by nothing) |
| `profileVisibility: String` | **ABSENT** |
| `valuesFingerprint: [String: String]` | **ABSENT** |
| `membershipTier: String` | **ABSENT** |
| VersionedSchema migration infra | PASS — `TitheMigrationPlan` V1→V2→V3 lightweight; additive SchemaV4 is safe, **no destructive migration needed** |
| CommunityAggregate `/community/aggregate` | ABSENT — a different aggregate ships at `stats/global` (server-side increments: PASS; idempotency: PARTIAL — at-least-once triggers can double-count, no dedupe guard) |
| FocusPresence `users/{uid}/presence` | ABSENT — existing mechanism is `sessionEvents` + server-flipped `isInSession: Bool` |
| Pact stub `/pacts/{pactId}` | ABSENT |
| CuratedCause | ABSENT — nearest analog is hardcoded `Charity` struct (5 entries, has `everyOrgSlug`) |
| Auth check before every Firestore write | PASS (client guards + `firestore.rules` enforce uid match) |
| Extension isolation (no Firestore in extensions) | PASS (zero Firebase imports in all extension targets) |
| valuesFingerprint / membershipTier writers | ABSENT (no recommendation engine output persisted; `SubscriptionService` is StoreKit-local only) |

### Launch-critical findings

**P0 — Community UI ships live today.** `TitheApp.swift:320-327` wires `CommunityView()` in as tab 1 of the shipping TabView (aggregate stats, friends presence, invite links, user search all reachable), with invite deep links auto-navigating to it (`:330-334`). The intended V1 state — `CommunityComingSoonView` inside `RedesignRootTabView.swift` (task #91) — exists but is instantiated nowhere. This directly contradicts the brief's hard rule ("No community UI... until V2"). Fix is small (swap the tab content + park the deep link) but touches root navigation → founder-gated.

**P0 — Privacy: any authenticated user can read any user's email and live in-session status.** `firestore.rules:6` grants `allow read: if request.auth != null` on `users/{uid}`, and `CommunityService.searchUsers` surfaces `isInSession` for arbitrary users by name prefix. Default today is effectively "public to all authed users" — the opposite of the brief's default-private rule. Independent of V2; worth fixing before launch.

**P1 — Opt-in rule violated in spirit.** `displayName`, `email`, and `isInSession` are mirrored to Firestore for every user with no `communityOptIn` check anywhere (the flag is read by zero code paths).

**Latent bug** — client `writeSessionEvent` omits `sessionStartTimestamp`, but the backend "end" handler requires it to compute hours (`index.js:1057-1067`), so `totalHoursFocused` never accrues from real sessions.

### Work required to satisfy the V1 requirement (all founder-gated schema/nav)

1. `SchemaV4`: re-declare `UserProfile` with `profileVisibility: String = "private"`, `membershipTier: String = "standard"`, `valuesFingerprint` (as `Data`-encoded codable — `[String: String]` is not directly `@Model`-storable), and revive `communityOptIn` as a documented live hook (default false).
2. Add V3→V4 lightweight stage to `TitheMigrationPlan`.
3. Do NOT mirror new fields to Firestore yet; mirroring is gated on `communityOptIn == true` (V1.1).
4. Un-ship the community UI (swap in `CommunityComingSoonView`, park invite deep link).
5. Tighten `firestore.rules` so email is not readable by all authenticated users.

### Deferred to V1.1 (per brief phasing)

CommunityAggregate at `/community/aggregate` with `redirectBreakdown`/`causeBreakdown` + idempotency guards; FocusPresence model (evolve the existing `sessionEvents` pipeline — extension isolation already correct); Pact stub + rules entry; CuratedCause (extend `Charity`); opt-in-gated mirroring; `profileVisibility` enforcement in rules and `searchUsers`; tier-evaluation service; fix `sessionStartTimestamp` payload bug.
