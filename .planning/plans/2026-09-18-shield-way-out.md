# Shield Way Out Implementation Plan (F-26 · FD-113 · FD-114 · FD-117)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Every task is test-first (superpowers:test-driven-development).

**Founder instruction, 2026-09-18, verbatim:** "write the shield plan". Origin, verbatim: "whatever youre doing just blocked my messages app on my actual iphone. please resolve this" … "i deleted it to resolve."

**SUPERSEDED IN PART 2026-09-18 (FD-119).** Task 5 was built, shown to the founder and rejected as wrong logic: a scheduled block is a session, so a member opening Tithe mid-block sees the active-session state, not idle Home with a line. Task 5 is reverted by `plans/2026-09-18-scheduled-blocks-are-sessions.md` Task 0; D-S1, P-46 and P-47 are withdrawn; Part Two below becomes that plan; Task 6 closes THIS plan for Tasks 1 to 4 only. **Status: APPROVED IN PART, 2026-09-18, founder verbatim: "approved, run shield tasks 1-3 first, then the token plan".** Controller reading, stated narrowly: Tasks 1 to 3 run now (they need no strings). Tasks 4 and 5 still wait on the founder's words for P-44 to P-47; Task 6 closes the plan after them. D-S1, D-S3, D-S4 and D-S5 are not answered by this grant and stay open (Task 5 needs D-S1). **UPDATED 2026-09-18, founder verbatim: "strings approved as proposed, D-S1 yes".** P-44 "Reclaiming", P-45 "Until 2:00 PM. Open Tithe to end early." (and its timeless form "Open Tithe to end early."), P-46 "Your schedule is on until 2:00 PM." (timeless form "Your schedule is on."), P-47 "End now" are FINAL as written in this plan. D-S1: ending a schedule's shield from Home is free. Tasks 4, 5 and 6 are therefore unblocked and run after Task 3, before the token plan only if they are ready when Task 3 lands; otherwise the founder's stated order holds (Tasks 1 to 3, then the token plan) and Tasks 4 to 6 follow it. D-S3, D-S4, D-S5 stay open; Task 5 proceeds as written (redesign route only), which is D-S5's recommended answer and is flagged, not assumed closed. Part Two is a staged proposal and is not executed by this plan. ~~WRITTEN, NOT APPROVED.~~

---

# Gap Audit

The flow audited: **a shield goes up on a member's phone → the member meets it → the member understands it → the member ends it or waits → it lifts.** Every claim cites code read on 2026-09-18 at `67883b5`.

## 1 · Gap Audit Checklist

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| S1 | A weekly block starts | `DeviceActivityMonitorExtension.intervalDidStart` (`:34-88`) decodes the schedule's apps and writes `ManagedSettingsStore(named: .titheSession).shield.applications`; sets `tithe.shield.ownerActivity`, `tithe.session.blockingConfirmed`. `SessionService.startSession` is never called: `SessionSource.scheduled` (`ScheduleService.swift:11`) is passed nowhere | The block is a shield with no session: `tithe.session.isActive` stays false, no `FocusSession` row, no consequence terms (`tithe.schedule.{uuid}.redirectMethod` / `.redirectAmount` are written at `ScheduleService.swift:88-89` and read nowhere) | blocks launch | Part Two (proposal) |
| S2 | The member meets the shield | `ShieldConfigurationProvider.makeShieldConfiguration` (`:130-155`): title `ShieldCopy.title` = "In session" always (`ShieldCopy.swift:36`); subtitle falls to "Shielded until it is back on." whenever `sessionIsActive` is false (`:81-95`) | The shield states a session that does not exist, never says why it is up, when it lifts, or where to go | blocks launch | Task 4 |
| S3 | The member tries the shield's button | `ShieldActionExtension` (`:72-94`): both buttons `completionHandler(.close)`; the early-exit action was deleted 2026-04-22 with no replacement. iOS offers a shield no way to open its app (`ShieldActionResponse` is `.none` / `.close` / `.defer`) | The only honest remedy is text on the shield that names the app as the way out | blocks launch | Task 4 |
| S4 | The member opens Tithe | `HomeView.makeInputs` (`:445-466`): `sessionActive: phase.isRunningFocusSession`, `shieldFailure: !isShieldAuthorized`. Nothing in the app target reads `tithe.shield.ownerActivity` or `ManagedSettingsStore(...).shield.applications` | Home cannot know a shield is up. It shows idle, with "Start reclaiming", while Messages is closed | blocks launch | Task 5 |
| S5 | The member disables or deletes the schedule | `ScheduleListView.swift:96-98` (toggle), `:130-136` (delete) → `ScheduleService.unregister` (`:107-122`): `stopMonitoring`, key removal, reminder cancel. No `ManagedSettingsStore` call; `stopMonitoring` delivers no `intervalDidEnd` | The shield outlives the schedule that raised it. The member's one intuitive fix does nothing | blocks launch | Task 2 |
| S6 | The app launches or returns | `TitheApp.swift:954-977` (`.onAppear`): `sessionService.reconcile()` only. `:1053-1092` (scene active): reconcile … `scheduleService.reRegisterAll` (`:1083`) … `calendarService.rescanIfEnabled()` (`:1084`). `reconcile()` (`SessionService.swift:655-740`) resumes or completes a session `startSession` already wrote; it adopts nothing | No sweep for a shield nobody owns. And on a COLD launch `reRegisterAll` and the calendar rescan do not run at all (`.onChange` has no `initial:`), only `reconcile()` | blocks launch | Task 3 |
| S7 | A calendar start fires and the app declines | The extension shields on `tithe.calendar.session.*` (`:68-75`); `CalendarService.triggerIfAllowed` (`:459-494`) can return false (no apps data, `durationMinutes <= 0`, priority lock) | Shield up, no session, until a later rescan succeeds or the padded interval ends | degrades | Task 3 (sweep covers it) |

> **CORRECTED 2026-09-18 (Task 3 review, ruling R-SH10).** This row's "Owner: Task 3 (sweep covers it)" overstates what shipped: `CalendarService` keeps no stored scanned-event set, so `calendarEventInProgress` is passed `true` at both `TitheApp` call sites, which means a calendar-owned shield is ALWAYS kept by the sweep and clears only at its own padded `intervalDidEnd`. S7 is CARRIED, not closed. Accepted under the plan's own bias-to-keep rule; closing it needs a small read API on `CalendarService`, which is its own change.
| S8 | The member chose Messages | `FamilyActivitySelection` tokens are opaque (`BlockedApps.swift`); the app never sees a bundle identifier. Only the shield extension receives `Application` | No selection-time warning is possible by app identity | degrades | D-S4 |
| S9 | The Next row's Move and Remove (FD-114) | `SchemaV4.FocusSchedule` (`SchemaV4.swift:170-192`) is a weekly row; `ScheduledOccurrence*` is retrospective and immutable (`OccurrenceMerge.merged`, `:15-25`) | No per-occurrence skip exists | polish | Carried |
| S10 | Tests | `ScheduleServiceTests.testDisabledScheduleStopsMonitoring` asserts `stopMonitoringCallCount` only; the mock has no store | Nothing can fail when a shield is stranded | blocks the plan | Tasks 1–3 |
| S11 | `/TITHE.md` | "Last verified against source: 2026-07-31"; no description of scheduled blocks, the monitor extension or the calendar auto-start | The canonical product definition is silent on the subsystem that locked the founder out | degrades | Task 6 |

**Happy-path gaps:** S1, S2, S4. **Error states:** S3, S7, S8. **Branch recovery:** S5, S6 (the two recoveries a member would actually attempt, toggling the schedule off and relaunching the app, both fail today).

## 2 · Interaction model

### Part One — the shield explains itself, the app sees it, and both exits work

**Design decisions.** (1) The shield is truthful by ownership: the provider reads `tithe.shield.ownerActivity`; a session-owned shield keeps today's copy; a schedule-owned shield names its end time and the way out. (2) Home treats a shield it did not start as standing the member must be able to end: one line and one act, above everything except a shield-authorisation failure. (3) Ending it from Home is free (D-S1): there is no session and no terms, so there is nothing to charge; today the alternative is deleting the app. (4) Unregistering a schedule lifts the shield only when that schedule owns it (a session's shield is never touched). (5) A launch-time sweep clears only a shield with NO live session phase and NO owner whose interval contains now; every clear is logged. The sweep is the most dangerous change in this plan, because clearing a legitimate shield breaks the product's one promise, so its policy is a pure function, exhaustive over `SessionPhase`, and biased to keep.

```mermaid
sequenceDiagram
    participant OS as iOS (DeviceActivity)
    participant Ext as MonitorExtension
    participant Store as ManagedSettingsStore(.titheSession)
    participant AG as App Group
    participant Shield as ShieldConfigExtension
    participant M as Member
    participant Home as Tithe Home
    OS->>Ext: intervalDidStart(tithe.schedule.UUID)
    Ext->>Store: shield.applications = schedule's apps
    Ext->>AG: shield.ownerActivity = tithe.schedule.UUID
    M->>Shield: opens Messages
    Shield->>AG: read ownerActivity, schedule.UUID.endMinutes, session.isActive
    Shield-->>M: title + "Until 2:00 PM. Open Tithe to end early." (P-44, P-45)
    M->>Home: opens Tithe
    Home->>AG: read ownerActivity (no live session phase)
    Home->>Store: shield.applications != nil ?
    Home-->>M: standing line + "End now" (P-46, P-47)
    M->>Home: End now
    Home->>Store: clearAllSettings()
    Home->>AG: remove ownerActivity, blockingConfirmed
    Note over OS,Ext: the interval stays registered; intervalDidEnd later finds no owner match and clears nothing new
```

```mermaid
stateDiagram-v2
    [*] --> NoShield
    NoShield --> SessionShield: SessionService.startSession (owner = tithe.focus.session)
    NoShield --> ScheduleShield: extension intervalDidStart (owner = tithe.schedule.UUID)
    NoShield --> CalendarShield: extension intervalDidStart (owner = tithe.calendar.session.*)
    SessionShield --> NoShield: session ends (SessionService clears)
    ScheduleShield --> NoShield: intervalDidEnd (owner matches)
    ScheduleShield --> NoShield: Home "End now"  [NEW]
    ScheduleShield --> NoShield: schedule disabled / deleted while it owns the shield  [NEW]
    CalendarShield --> SessionShield: CalendarService.triggerIfAllowed adopts it
    CalendarShield --> NoShield: padded intervalDidEnd
    ScheduleShield --> Orphan: owner's interval no longer contains now, or owner row gone
    CalendarShield --> Orphan: no event in progress and no session
    SessionShield --> Orphan: phase idle, isActive false, shields still up
    Orphan --> NoShield: launch / foreground sweep  [NEW, logged]
```

### Part Two (staged proposal, NOT executed) — a block's own start is a real session

The calendar path is the template: `CalendarService.ingest` (`:401-444`) → `triggerIfAllowed` → `SessionService.startSession(durationMinutes:activitySelection:source: .calendar)`, run on foreground and by the 15-minute `BGAppRefreshTask`. A `ScheduleService.ingest(schedules:now:)` would do the same with `source: .scheduled`, `durationMinutes` = minutes to the block's end, and the schedule's own selection. Once adopted, the session's `startMonitoring` makes `tithe.focus.session` the owner, the block's `intervalDidEnd` clears nothing, and the session ends the shield. The block then has a `FocusSession` row, counts toward "Reclaimed this month", appears as a completed row on Home (FD-111 ruling 3), and can be ended early from Home like any session.

```mermaid
sequenceDiagram
    participant Ext as MonitorExtension
    participant App as ScheduleService.ingest (foreground / BG refresh)
    participant SS as SessionService
    Ext->>Ext: intervalDidStart → shield up (owner = schedule)
    App->>App: block's interval contains now, no session running
    App->>SS: startSession(durationMinutes: to block end, selection: block's apps, source: .scheduled)
    SS->>SS: applyShields, isActive = true, persistActiveSession, startMonitoring
    Note over SS: owner becomes tithe.focus.session; early exit now carries the member's consequence
```

It needs **no edit to `SessionService.swift`** if the session takes the member's global terms (`startSession` reads `AppGroup.Keys.selectedMethod`, `:379-381`). It needs a `SessionService` edit only if a block should carry ITS OWN `redirectMethod` / `redirectAmount`. Either way it changes what early exit costs during a scheduled block, from "impossible" to "the member's consequence", which is a money-adjacent product decision and the founder's (D-S3). Until the app is opened or the background task fires, a block stays a bare shield; that limit is Apple's (an extension cannot start the app) and is documented, not solved.

## 3 · Component and state specification

**State matrix — the OS shield** (`ShieldConfiguration`, seven knobs, system font only):

| Owner key | `session.isActive` | Title | Subtitle | Button |
|---|---|---|---|---|
| `tithe.focus.session` or absent | true | "In session" (final) | today's composition, unchanged (`ShieldCopy.subtitle`) | "Stay focused" → `.close` |
| `tithe.schedule.{uuid}` | false | **P-44 (proposed)** | **P-45 (proposed)**, with the block's end time | unchanged |
| `tithe.calendar.session.*` | false | P-44 | P-45 without a time (the end is not in the App Group) | unchanged |
| absent | false | "In session" → **P-44** | P-45 without a time | unchanged |

> **CORRECTED 2026-09-18 (Task 4, ruling R-SH12): the last row is wrong as written.** The no-session
> shield copy (P-44, P-45) is shown ONLY when `tithe.session.isActive` is false AND the owner key has
> the SCHEDULE or CALENDAR prefix. An ABSENT owner, or a session-owned shield with the flag false
> (the Fitness earn-back lock's exact shape — flag false by design, session-owned or stale owner,
> consequence still running), renders TODAY'S copy unchanged, never P-44/P-45 — because "Open Tithe
> to end early." would misdescribe a shield the app cannot explain. As shipped: `ShieldCopy.title(isActive:ownerIsForeign:)` / `.foreignSubtitle(endsAt:)`, `ShieldConfigExtension/ShieldConfigurationProvider.swift:181`.

**State matrix — Home's foreign-shield standing** (redesign route; a page section like the carried-Fitness standing, never a `HomeState`, so `HomeStateResolver`'s pinned precedence is untouched):

| Condition | Section | Act |
|---|---|---|
| shields up, no live session phase, owner = schedule in its interval | one line, **P-46**, with the end time | **P-47** → lift |
| shields up, no live session phase, owner calendar or absent | P-46 without a time | P-47 → lift |
| a session is running, or no shields | absent (empty modules disappear) | — |

**Hierarchy and tokens:** the section sits directly under the date row, above the hero: `TitheMicroLabel`-free (design law §4, an eyebrow only when it adds information); line in `TitheTypography.subLarge` (19 Roman) `TitheColors.creamInk`; the act a `TithePillButton(.outlineDark)` at `TitheLayout.ctaHeight` inside `TitheSpacing.gutter`; no card, no icon, no rouge (this is not a failure state). After the token migration these become `TitheTextStyle.body`, `textPrimaryOnDark`, `.outline`.

**Interaction rules:** the act is a plain tap, not a hold: nothing is being forfeited (D-S1). On tap: clear, `TitheHaptics.selection()`, the section fades out (≤ 420ms, `TitheAnimation.motion(_:reduceMotion:)`), Home re-reads on the next `TimelineView` tick. VoiceOver: the line and the act are one container with the act as a button; label = the line, no hint minted.

## Carried, not settled

- **S9 / FD-114** Move and Remove: no engine; dropped from Home v1 (recommended in FD-114); a skip-one-occurrence store is its own plan.
- **Essential apps (S8):** decision D-S4.
- **The shipped (non-redesign) Home** gets Tasks 2–4 (services and the OS shield are route-independent) but not Task 5's section (D-S5).
- **`ShieldEnforcementService` builds its own `DeviceActivityCenter()`** rather than taking the protocol: untouched here.
- **Fix wave `d3395b7`/`f30a28e` (2026-09-18):** B-14 — minimum 15 minutes to adopt; standing read
  removed; lookup throws on an unreadable canonical record. (The adoption and lookup code lives in
  the scheduled-blocks plan; noted here too because B-15 of the same wave deleted
  `ForeignShieldService.standing(phase:now:)`/`struct Standing` — Task 5's own read, left with zero
  callers after the Home line it served was reverted under FD-119.)

---

**Goal:** A member who meets a Tithe shield can always learn why it is up and when it lifts, and can always end it from Tithe; a shield can never outlive the thing that raised it.

**Architecture:** Pure policies first (ownership, interval membership, orphan verdict), each pinned without Family Controls; then three thin integrations that call them (`ScheduleService.unregister`, a launch/foreground sweep in `TitheApp`, the shield provider); then Home's standing section. `SessionService.swift`, `SessionPhase.swift`, `ShieldEnforcementService.swift` and the monitor extension are READ, never edited, in Part One.

**Tech Stack:** Swift 5.9, SwiftUI, XCTest, ManagedSettings, DeviceActivity, FamilyControls. Family Controls does not enforce on a simulator, so every task's behaviour is proven on pure functions and mocks, and the plan ends with a HARDWARE leg.

**Spec:** F-26 (`.planning/QA-FINDINGS-BUILD29.md`), FD-113 / FD-114 / FD-117 (`.planning/FOUNDER-OPEN-DECISIONS.md`), `.planning/design/design-law.md` §1, §3, §7, §8.

## Global Constraints

- **Untouched in Part One:** the nine money-path files; `Tithe/Services/SessionService.swift`, `SessionPhase.swift`, `ShieldEnforcementService.swift`, `Schema*.swift`, `TitheMigrationPlan.swift`, `DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.swift`, `ShieldActionExtension/`. `SessionPhase` is READ exhaustively by the sweep's policy.
- **A shield a live session owns is never cleared by this plan's code.** "Live" = any `SessionPhase` in which shields are legitimately up, including early-exit-pending and the Fitness earn-back lock. The policy switches exhaustively over `SessionPhase`, so a new phase fails to compile until someone decides.
- **Bias to keep.** Every new clear path requires: no live phase AND (`tithe.session.isActive` false) AND (owner absent, or owner's interval does not contain now, or the unregistering activity IS the owner, or the member tapped the act). Anything uncertain keeps the shield.
- **Every clear is logged**: `TitheLog` line plus App Group breadcrumb `tithe.shield.lastForeignClear` = `"<ISO date> <reason>"`.
- **Copy:** P-44 to P-47 are PROPOSED. Tasks 4 and 5 do not start until the founder has marked each final (or reworded it) in the copy register. No other member-facing string changes. Vocabulary per the 2026-09-18 Design Law: no "window", "block", "session" as a new noun, no "shielded" in NEW strings (the term is under review); "end early / end now", "reclaiming", the time range itself.
- **Flags:** services and the shield extension are route-independent (no flag). Task 5's Home section lives under `#if REDESIGN_ENABLED` with a bare `#else`; state the count-pin arithmetic.
- **Pins and mutants:** one named mutant per pin, killed by that pin's assertion with zero build failures, one file per mutant, tree clean between, harness lines teed (`scratchpad/lane-tools/mutant-harness.sh`). Extension-provider tasks run `CoreLoopCopyTests` and `ShieldCopyTests`.
- **Lane:** `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`; simulator `21BBED78-8619-4DEC-863D-BC0822AC0764`; DerivedData `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3`. Full suite once per task on an erased lane simulator. Commits end `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`; never push, reset, stash, clean or `checkout --`.

## File structure

| File | Responsibility |
|---|---|
| `Tithe/Models/ManagedSettingsStore+Tithe.swift` (modify; shared with both extensions) | `ShieldIntervalArbitration.unregisterClears` |
| `Tithe/Models/ScheduleInterval.swift` (create; app + `ShieldConfigExtension` targets) | weekday / minutes interval: `contains(_:)`, `endDate(onOrAfter:)` |
| `Tithe/Models/ShieldOrphanPolicy.swift` (create; app target) | the pure verdict |
| `Tithe/Services/ForeignShieldService.swift` (create) | `ShieldStore` protocol + real store; read standing, lift, sweep |
| `Tithe/Services/ScheduleService.swift` (modify) | unregister lifts an owned shield; register writes the interval keys |
| `Tithe/TitheApp.swift` (modify) | sweep on appear and on active; cold-launch re-registration |
| `Tithe/ShieldCopy.swift`, `ShieldConfigExtension/ShieldConfigurationProvider.swift` (modify) | owner-aware title and subtitle |
| `Tithe/Screens/Redesign/HomeScreen.swift`, `Integration/RedesignHomeFlow.swift`, `Integration/RedesignHomeMapping.swift`, `Tithe/Screens/Home/HomeView.swift` (modify) | the standing section and its act |
| `TitheTests/ShieldWayOutTests.swift` (create, registered in `project.pbxproj`) | every pin in this plan |

---

### Task 1: the three pure policies

**Files:** Modify `Tithe/Models/ManagedSettingsStore+Tithe.swift:16-56`; Create `Tithe/Models/ScheduleInterval.swift`, `Tithe/Models/ShieldOrphanPolicy.swift`, `TitheTests/ShieldWayOutTests.swift`.

**Interfaces — Produces:** `ShieldIntervalArbitration.unregisterClears(ownerActivity:unregisteringActivity:) -> Bool`; `struct ScheduleInterval { weekday, startMinutes, endMinutes; contains(_:calendar:); endDate(onOrAfter:calendar:) }`; `ShieldOrphanPolicy.phaseHoldsShields(_ phase: SessionPhase) -> Bool`; `ShieldOrphanPolicy.verdict(shieldsUp:phaseHoldsShields:sessionIsActiveFlag:ownerActivity:ownerScheduleInInterval:calendarEventInProgress:) -> Verdict` with `enum Verdict: Equatable { case keep, clear(reason: String) }`.

- [ ] **Step 1: failing tests** (`TitheTests/ShieldWayOutTests.swift`)

```swift
import XCTest
@testable import Tithe

final class ShieldWayOutTests: XCTestCase {
    private var cal: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "America/New_York")!; return c }()
    private func date(_ s: String) -> Date { let f = ISO8601DateFormatter(); f.timeZone = cal.timeZone; return f.date(from: s)! }

    // 2026-09-18 is a Friday: Calendar weekday 6.
    func testAScheduleIntervalContainsOnlyItsOwnWeekdayAndMinutes() {
        let block = ScheduleInterval(weekday: 6, startMinutes: 13 * 60, endMinutes: 14 * 60)
        XCTAssertTrue(block.contains(date("2026-09-18T13:00:00-04:00"), calendar: cal))
        XCTAssertTrue(block.contains(date("2026-09-18T13:59:00-04:00"), calendar: cal))
        XCTAssertFalse(block.contains(date("2026-09-18T14:00:00-04:00"), calendar: cal), "the end minute is outside")
        XCTAssertFalse(block.contains(date("2026-09-18T12:59:00-04:00"), calendar: cal))
        XCTAssertFalse(block.contains(date("2026-09-19T13:30:00-04:00"), calendar: cal), "Saturday is not Friday")
    }

    func testAScheduleIntervalNamesItsEnd() {
        let block = ScheduleInterval(weekday: 6, startMinutes: 13 * 60, endMinutes: 14 * 60)
        XCTAssertEqual(block.endDate(onOrAfter: date("2026-09-18T13:20:00-04:00"), calendar: cal), date("2026-09-18T14:00:00-04:00"))
    }

    func testUnregisteringLiftsOnlyAShieldThatScheduleOwns() {
        let mine = "tithe.schedule.AAAA"
        XCTAssertTrue(ShieldIntervalArbitration.unregisterClears(ownerActivity: mine, unregisteringActivity: mine))
        XCTAssertFalse(ShieldIntervalArbitration.unregisterClears(ownerActivity: "tithe.focus.session", unregisteringActivity: mine),
                       "a running session's shield is never lifted by deleting a schedule")
        XCTAssertFalse(ShieldIntervalArbitration.unregisterClears(ownerActivity: "tithe.schedule.BBBB", unregisteringActivity: mine))
        XCTAssertFalse(ShieldIntervalArbitration.unregisterClears(ownerActivity: nil, unregisteringActivity: mine),
                       "no owner is the sweep's case, not unregister's")
    }

    func testTheOrphanVerdictIsBiasedToKeep() {
        typealias P = ShieldOrphanPolicy
        func v(up: Bool = true, holds: Bool = false, flag: Bool = false, owner: String? = nil, inInterval: Bool = false, cal: Bool = false) -> P.Verdict {
            P.verdict(shieldsUp: up, phaseHoldsShields: holds, sessionIsActiveFlag: flag, ownerActivity: owner,
                      ownerScheduleInInterval: inInterval, calendarEventInProgress: cal)
        }
        XCTAssertEqual(v(up: false), .keep)
        XCTAssertEqual(v(holds: true), .keep, "a live phase always keeps")
        XCTAssertEqual(v(flag: true), .keep, "the engine's own flag always keeps")
        XCTAssertEqual(v(owner: "tithe.schedule.A", inInterval: true), .keep)
        XCTAssertEqual(v(owner: "tithe.calendar.session.1.E", cal: true), .keep)
        if case .clear = v(owner: "tithe.schedule.A", inInterval: false) {} else { XCTFail("a schedule outside its interval is an orphan") }
        if case .clear = v(owner: "tithe.calendar.session.1.E", cal: false) {} else { XCTFail() }
        if case .clear = v(owner: nil) {} else { XCTFail("shields up, nobody owns them, nothing is running") }
        if case .clear = v(owner: "tithe.focus.session") {} else { XCTFail("a session-owned shield with no live session") }
    }
}
```

- [ ] **Step 2: run, see red** (`-only-testing:TitheTests/ShieldWayOutTests`; compile red on the missing types is expected, the mutants supply assertion reds).
- [ ] **Step 3: implement.** In `ShieldIntervalArbitration`:

```swift
/// Deleting or disabling a schedule lifts the shield only when THAT schedule's interval raised it
/// (F-26: `stopMonitoring` delivers no `intervalDidEnd`, so nothing else ever would).
static func unregisterClears(ownerActivity: String?, unregisteringActivity: String) -> Bool {
    ownerActivity == unregisteringActivity
}
```

`Tithe/Models/ScheduleInterval.swift`:

```swift
import Foundation

/// A weekly block as `ScheduleService.makeWeeklySchedule` registers it: one Calendar weekday
/// (`FocusSchedule.dayOfWeek`), start and end as minutes after midnight.
struct ScheduleInterval: Equatable {
    let weekday: Int
    let startMinutes: Int
    let endMinutes: Int

    func contains(_ date: Date, calendar: Calendar = .current) -> Bool {
        let c = calendar.dateComponents([.weekday, .hour, .minute], from: date)
        guard let wd = c.weekday, let h = c.hour, let m = c.minute, wd == weekday else { return false }
        let now = h * 60 + m
        return now >= startMinutes && now < endMinutes
    }

    func endDate(onOrAfter date: Date, calendar: Calendar = .current) -> Date? {
        guard contains(date, calendar: calendar) else { return nil }
        return calendar.date(bySettingHour: endMinutes / 60, minute: endMinutes % 60, second: 0, of: date)
    }
}
```

Before relying on "end is after start on one weekday": read `ScheduleEditorView`'s save validation. If it REJECTS `endTime <= startTime`, add a pin on that rejection and keep this type as written. If it ALLOWS an overnight block, `contains` gains the wrap (`wd == weekday && now >= startMinutes || wd == weekday % 7 + 1 && now < endMinutes`) with its own test, and the report says which it was.

`Tithe/Models/ShieldOrphanPolicy.swift`:

```swift
import Foundation

/// Whether a shield that is up should stay up. Pure, and biased to keep: wrongly clearing a live
/// shield breaks the product's promise; wrongly keeping one is what the member's "End now" is for.
enum ShieldOrphanPolicy {
    enum Verdict: Equatable { case keep, clear(reason: String) }

    /// Exhaustive on purpose: a new phase must decide before it compiles.
    static func phaseHoldsShields(_ phase: SessionPhase) -> Bool {
        switch phase {
        // Fill from SessionPhase.swift, one case per line, no `default`. Shields are legitimately up in:
        // .active, every early-exit-pending / confirm phase, .fitnessConsequenceActive (the earn-back lock).
        // They are not in: .idle, .setup, .completed, .earlyExit, .fitnessConsequenceCompleted, .fitnessConsequenceExpired.
        }
    }

    static func verdict(shieldsUp: Bool, phaseHoldsShields: Bool, sessionIsActiveFlag: Bool, ownerActivity: String?,
                        ownerScheduleInInterval: Bool, calendarEventInProgress: Bool) -> Verdict {
        guard shieldsUp else { return .keep }
        if phaseHoldsShields || sessionIsActiveFlag { return .keep }
        guard let owner = ownerActivity else { return .clear(reason: "no owner, no live session") }
        if owner.hasPrefix(AppGroup.Keys.schedulePrefix) {
            return ownerScheduleInInterval ? .keep : .clear(reason: "schedule owner outside its interval")
        }
        if owner.hasPrefix("tithe.calendar.session.") {
            return calendarEventInProgress ? .keep : .clear(reason: "calendar owner with no event in progress")
        }
        return .clear(reason: "session-owned shield with no live session")
    }
}
```

The `switch` body is written from `SessionPhase.swift` as it stands (the case list above is from the recon of `canStartSession`, `:249-268`, and must be checked against the enum, including associated values); add one test per phase group asserting `phaseHoldsShields`. The calendar prefix literal is replaced by `CalendarService`'s own constant if it is reachable from the app target.
- [ ] **Step 4: green; mutants** `s1-unregister-any` (`unregisterClears` returns `true`), `s1-interval-weekday` (drop `wd == weekday`), `s1-verdict-flag` (drop the `sessionIsActiveFlag` keep), `s1-phase-active` (`.active` → false). Each killed by its named test.
- [ ] **Step 5: full suite; commit** `fix(shield): ownership, interval and orphan policies — pure, pinned (F-26)`.

### Task 2: removing a schedule lifts the shield it raised

**Files:** Create `Tithe/Services/ForeignShieldService.swift` (the `ShieldStore` seam only, in this task); Modify `Tithe/Services/ScheduleService.swift:47-49,72-122`; Tests `ShieldWayOutTests`, `ScheduleServiceTests`.

**Interfaces — Produces:** `protocol ShieldStore { var shieldsUp: Bool { get }; func clearAll() }`, `struct ManagedShieldStore: ShieldStore`; `ScheduleService.init(center:shieldStore:)`; App Group keys `tithe.schedule.{uuid}.weekday`, `.startMinutes`, `.endMinutes`.

- [ ] **Step 1: failing tests**

```swift
final class MockShieldStore: ShieldStore { var shieldsUp = true; private(set) var clears = 0; func clearAll() { clears += 1; shieldsUp = false } }

func testDisablingTheOwningScheduleLiftsItsShield() {
    let store = MockShieldStore(); let service = ScheduleService(center: MockDeviceActivityCenter(), shieldStore: store)
    let schedule = makeSchedule()   // the helper ScheduleServiceTests already uses
    AppGroup.defaults.set("\(AppGroup.Keys.schedulePrefix)\(schedule.id.uuidString)", forKey: AppGroup.Keys.shieldOwnerActivity)
    service.unregister(schedule)
    XCTAssertEqual(store.clears, 1)
    XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity))
    XCTAssertNotNil(AppGroup.defaults.string(forKey: "tithe.shield.lastForeignClear"))
}

func testDisablingAScheduleNeverTouchesARunningSessionsShield() {
    let store = MockShieldStore(); let service = ScheduleService(center: MockDeviceActivityCenter(), shieldStore: store)
    AppGroup.defaults.set("tithe.focus.session", forKey: AppGroup.Keys.shieldOwnerActivity)
    service.unregister(makeSchedule())
    XCTAssertEqual(store.clears, 0)
    XCTAssertEqual(AppGroup.defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity), "tithe.focus.session")
}

func testRegisterWritesTheIntervalTheShieldAndHomeRead() {
    let service = ScheduleService(center: MockDeviceActivityCenter(), shieldStore: MockShieldStore())
    let s = makeSchedule(); service.register(s)
    let p = "\(AppGroup.Keys.schedulePrefix)\(s.id.uuidString)"
    XCTAssertEqual(AppGroup.defaults.integer(forKey: "\(p).weekday"), s.dayOfWeek)
    XCTAssertEqual(AppGroup.defaults.object(forKey: "\(p).endMinutes") as? Int,
                   Calendar.current.component(.hour, from: s.endTime) * 60 + Calendar.current.component(.minute, from: s.endTime))
}
```

(Each test removes the keys it set in `tearDown`; `AppGroup.defaults` is shared across the suite.)
- [ ] **Step 2: red.**
- [ ] **Step 3: implement.** `ForeignShieldService.swift`, seam only:

```swift
import ManagedSettings

protocol ShieldStore { var shieldsUp: Bool { get }; func clearAll() }

struct ManagedShieldStore: ShieldStore {
    private var store: ManagedSettingsStore { ManagedSettingsStore(named: .titheSession) }
    var shieldsUp: Bool {
        if let apps = store.shield.applications, !apps.isEmpty { return true }
        if let cats = store.shield.applicationCategories, case .specific(let s, _) = cats, !s.isEmpty { return true }
        return false
    }
    func clearAll() { store.clearAllSettings() }
}
```

(Check the `ActivityCategoryPolicy` pattern against the SDK; `.all` also counts as up.) In `ScheduleService`: `private let shieldStore: ShieldStore`, `init(center: DeviceActivityCenterProtocol = DeviceActivityCenter(), shieldStore: ShieldStore = ManagedShieldStore())`. In `register`, beside the existing three writes:

```swift
let cal = Calendar.current
defaults.set(schedule.dayOfWeek, forKey: "\(prefix)\(uuid).weekday")
defaults.set(cal.component(.hour, from: schedule.startTime) * 60 + cal.component(.minute, from: schedule.startTime), forKey: "\(prefix)\(uuid).startMinutes")
defaults.set(cal.component(.hour, from: schedule.endTime) * 60 + cal.component(.minute, from: schedule.endTime), forKey: "\(prefix)\(uuid).endMinutes")
```

**CORRECTED 2026-09-18 (Task 2 review, ruling R-SH6): the code block below omits two conjuncts this plan's own Global Constraints require, and as written it can clear a LIVE session's shield** (a session started on top of a schedule window leaves the owner key naming the schedule; disabling that schedule then empties the shared store). The lift additionally requires `tithe.session.isActive == false` AND an injected `liveSessionHoldsShields: () -> Bool` (default `{ true }`, wired in `TitheApp` to `ShieldOrphanPolicy.phaseHoldsShields(sessionService.phase)`; the earn-back lock holds shields with the flag false) to return false. The block is kept as written for the record; the shipped code is the corrected one.

In `unregister`, FIRST (before the keys it reads are removed):

```swift
if ShieldIntervalArbitration.unregisterClears(
    ownerActivity: defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity),
    unregisteringActivity: activityName.rawValue) {
    shieldStore.clearAll()
    defaults.removeObject(forKey: AppGroup.Keys.shieldOwnerActivity)
    defaults.set(false, forKey: AppGroup.Keys.blockingConfirmed)
    defaults.set("\(ISO8601DateFormatter().string(from: Date())) schedule unregistered while it owned the shield", forKey: "tithe.shield.lastForeignClear")
    TitheLog.schedule.notice("Lifted the shield owned by \(activityName.rawValue): its schedule was unregistered")
}
```

and the three new keys are removed with the old three. `reRegisterAll` calls `unregister` for every disabled schedule on each foreground, so a schedule disabled on another path heals on the next foreground too.
- [ ] **Step 4: green; mutants** `s2-no-lift` (delete the `clearAll()` call), `s2-lift-always` (replace the predicate with `true` → killed by `…NeverTouchesARunningSessionsShield`), `s2-no-end-key`. Full suite; commit `fix(shield): disabling or deleting a schedule lifts the shield it raised (F-26)`.

### Task 3: the sweep, and the cold-launch gap

**Files:** Modify `Tithe/Services/ForeignShieldService.swift`, `Tithe/TitheApp.swift:954-977,1053-1092`; Tests `ShieldWayOutTests`.

**Interfaces — Produces:** `final class ForeignShieldService` with `struct Standing: Equatable { let endsAt: Date? }`; `func standing(phase: SessionPhase, now: Date) -> Standing?`; `func lift(reason: String)`; `@discardableResult func sweep(phase: SessionPhase, calendarEventInProgress: Bool, now: Date) -> ShieldOrphanPolicy.Verdict`.

- [ ] **Step 1: failing tests** — with a `MockShieldStore` and a private `UserDefaults(suiteName:)` injected as the service's defaults: (a) owner = a schedule whose stored interval contains `now`, phase `.idle` → `standing` non-nil with `endsAt` = the interval's end; `sweep` = `.keep`, zero clears; (b) same owner, `now` after `endMinutes` → `sweep` clears once, owner key removed, breadcrumb written; (c) phase `.active` with anything → `standing` nil and `sweep` `.keep`; (d) `shieldsUp == false` → nil, `.keep`; (e) owner absent, phase `.idle`, shields up → `standing` non-nil with `endsAt == nil`, `sweep` clears; (f) `lift` clears, removes the owner, writes the breadcrumb with the given reason.
- [ ] **Step 2: red.**
- [ ] **Step 3: implement**

```swift
final class ForeignShieldService {
    struct Standing: Equatable { let endsAt: Date? }
    private let store: ShieldStore, defaults: UserDefaults, calendar: Calendar
    init(store: ShieldStore = ManagedShieldStore(), defaults: UserDefaults = AppGroup.defaults, calendar: Calendar = .current) {
        self.store = store; self.defaults = defaults; self.calendar = calendar
    }
    private var owner: String? { defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity) }
    private func ownerInterval() -> ScheduleInterval? {
        guard let owner, owner.hasPrefix(AppGroup.Keys.schedulePrefix),
              let wd = defaults.object(forKey: "\(owner).weekday") as? Int,
              let s = defaults.object(forKey: "\(owner).startMinutes") as? Int,
              let e = defaults.object(forKey: "\(owner).endMinutes") as? Int else { return nil }
        return ScheduleInterval(weekday: wd, startMinutes: s, endMinutes: e)
    }
    /// A shield is up that no live session owns: what Home shows, and what "End now" ends.
    func standing(phase: SessionPhase, now: Date) -> Standing? {
        guard store.shieldsUp, !ShieldOrphanPolicy.phaseHoldsShields(phase),
              !defaults.bool(forKey: AppGroup.Keys.sessionIsActive) else { return nil }
        return Standing(endsAt: ownerInterval()?.endDate(onOrAfter: now, calendar: calendar))
    }
    func lift(reason: String) {
        store.clearAll()
        defaults.removeObject(forKey: AppGroup.Keys.shieldOwnerActivity)
        defaults.set(false, forKey: AppGroup.Keys.blockingConfirmed)
        defaults.set("\(ISO8601DateFormatter().string(from: Date())) \(reason)", forKey: "tithe.shield.lastForeignClear")
        TitheLog.session.notice("Foreign shield lifted: \(reason)")
    }
    @discardableResult
    func sweep(phase: SessionPhase, calendarEventInProgress: Bool, now: Date) -> ShieldOrphanPolicy.Verdict {
        let v = ShieldOrphanPolicy.verdict(
            shieldsUp: store.shieldsUp, phaseHoldsShields: ShieldOrphanPolicy.phaseHoldsShields(phase),
            sessionIsActiveFlag: defaults.bool(forKey: AppGroup.Keys.sessionIsActive), ownerActivity: owner,
            ownerScheduleInInterval: ownerInterval()?.contains(now, calendar: calendar) ?? false,
            calendarEventInProgress: calendarEventInProgress)
        if case .clear(let reason) = v { lift(reason: "sweep: \(reason)") }
        return v
    }
}
```

The owner string IS the App Group key prefix for a schedule (`tithe.schedule.{uuid}` + `.weekday`), which is why `ownerInterval` reads `"\(owner).weekday"`. In `TitheApp`: hold one `ForeignShieldService`. In `.onAppear`, AFTER `sessionService.reconcile()`: fetch the schedules and call `scheduleService.reRegisterAll(schedules:)` and `Task { await calendarService.rescanIfEnabled() }` (closing the cold-launch gap, S6), then `foreignShield.sweep(phase: sessionService.phase, calendarEventInProgress: <see below>, now: Date())`. In the scene-active block: the same `sweep` call placed AFTER step 9 (`reRegisterAll`) and after the calendar rescan's `Task` has been awaited (move the sweep inside that `Task`, after the `await`). `calendarEventInProgress` comes from the calendar service's existing pure `startCandidate(in:now:)` over its last-scanned events; if that state is not reachable without widening `CalendarService`'s API, pass `true` when the owner is a calendar activity (keep) and record the limitation: a bias to keep is this plan's rule.
- [ ] **Step 4: green; mutants** `s3-sweep-ignores-phase`, `s3-standing-during-session`, `s3-no-breadcrumb`; plus a source pin that `TitheApp`'s `.onAppear` contains `reRegisterAll(` and `sweep(` and that both appear after `reconcile()` in source order (mutant: move `sweep` above `reconcile`). Full suite; commit `fix(shield): launch and foreground sweep for a shield nobody owns; schedules re-register on a cold launch (F-26)`.

### Task 4: the shield says why it is up, until when, and where to end it  *(waits on P-44, P-45)*

**Files:** Modify `Tithe/ShieldCopy.swift`, `ShieldConfigExtension/ShieldConfigurationProvider.swift:130-155`; add `ScheduleInterval.swift` to the `ShieldConfigExtension` target in `project.pbxproj`; Tests `ShieldCopyTests`.

- [ ] **Step 1: failing tests** (pure, `ShieldCopyTests`): `ShieldCopy.title(isActive: true)` == "In session"; `title(isActive: false)` == P-44; `foreignSubtitle(endsAt: "2:00 PM")` == P-45 with the time; `foreignSubtitle(endsAt: nil)` == P-45's tail alone; `subtitle(isActive: false, …)` no longer returns `standardSubtitle` when `ownerEndsAt`/foreign is supplied; the existing five subtitle tests stay green for `isActive: true`. `testTheShieldTitleIsUnchanged` is REWRITTEN to pin both titles (it currently pins the defect).
- [ ] **Step 2: implement** with the founder's final words in place of these proposals:

```swift
static let foreignTitle = "Reclaiming"                                    // P-44 FINAL 2026-09-18
static func title(isActive: Bool) -> String { isActive ? title : foreignTitle }
static func foreignSubtitle(endsAt: String?) -> String {                  // P-45 FINAL 2026-09-18
    let way = "Open Tithe to end early."
    guard let endsAt else { return way }
    return "Until \(endsAt). \(way)"
}
```

Provider: `let owner = sharedDefaults?.string(forKey: AppGroup.Keys.shieldOwnerActivity)`; when `!isSessionActive`, build `ScheduleInterval` from `"\(owner).weekday/.startMinutes/.endMinutes"`, format `endDate(onOrAfter: Date())` with `Date.FormatStyle.dateTime.hour().minute()` (the member's locale and 12/24h setting), and pass title and subtitle through the two functions above. Colours, icon, button unchanged.
- [ ] **Step 3: mutants** `s4-title-always-session`, `s4-no-way-out` (drop the "Open Tithe" tail). `CoreLoopCopyTests`, `ShieldCopyTests`, full suite. Commit `fix(shield): a shield no session owns says until when and where to end it (P-44, P-45)`.

### Task 5: Home sees a shield it did not start, and can end it  *(waits on P-46, P-47; redesign route)*

> **SUPERSEDED 2026-09-18 (FD-119).** This task was built (`b3f5a05`, `cbdbfee`), shown to the
> founder and REJECTED as wrong logic, not wrong layout: "a schedule is on" is never the state a
> member who opens Tithe mid-block should see — a scheduled block IS a session, and the member
> should see the active-session state on their standing terms. Task 5's commits are reverted as
> Task 0 of `.planning/plans/2026-09-18-scheduled-blocks-are-sessions.md`; D-S1, P-46 and P-47 are
> withdrawn; R-SH13, R-SH14, R-SH15 are VOID. Left below verbatim for the record; do not build it.

**Files:** Modify `Tithe/Screens/Home/HomeView.swift` (`makeInputs` neighbourhood `:445-466`, `redesignLiveSurface` `:331`), `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift`, `RedesignHomeFlow.swift`, `Tithe/Screens/Redesign/HomeScreen.swift`, `HomeIdleScreen.swift`; Tests `ShieldWayOutTests`, `HomeCopyPinTests` (the pin table grows by the two strings, floor 44 → 46).

- [ ] **Step 1: failing tests:** `RedesignHomeMapping.foreignShieldLine(endsAt:)` returns P-46 with the formatted time and P-46's timeless form for nil; a source pin that `HomeView` builds `foreignShield.standing(phase:now:)` inside the `TimelineView` closure and passes it to `RedesignHomeFlow`; a source pin that the section's act calls `foreignShield.lift(reason: "member ended it from Home")`; `testPhase5ScreensNeverReferenceTheShippedHomeStateMachine` stays green (the screens receive a plain `String?` and a closure, never the service).
- [ ] **Step 2: implement.** `RedesignHomeContent` gains `foreignShieldLine: String? = nil`; `RedesignHomeScreen` and `HomeIdleScreen` gain `endForeignShield: () -> Void = {}` and draw, when the line is non-nil, directly under the date row: the line (`TitheTypography.subLarge`, `TitheColors.creamInk`) and `TithePillButton(Copy.endNow, style: .outlineDark, action: endForeignShield)`, in one `accessibilityElement(children: .contain)`. Defaults keep every fixture node byte-identical (`cmp` the eleven Home fixtures vs BASE). Strings: P-46 PROPOSED "Your schedule is on until 2:00 PM." / "Your schedule is on."; P-47 PROPOSED "End now". The section is drawn in every Home state EXCEPT `.active` (a live session owns the shield) and `.shieldFailure`.
- [ ] **Step 3:** a DEBUG seam `-titheSeedForeignShield <minutesToEnd>` that writes the owner and interval keys and installs a `MockShieldStore`-equivalent DEBUG store reporting `shieldsUp = true` (the simulator cannot raise a real shield); `SessionSeed.nodes.count`-style pins updated with the arithmetic stated. Live captures: Home with the section, Home after End now.
- [ ] **Step 4: mutants** `s5-section-during-session`, `s5-act-does-nothing`. Focused classes incl. `HomeCopyPinTests`, `HomeScreensPinTests`, `RedesignHomeFlowPinTests`; full suite. Commit `fix(home): Home shows a shield it did not start and ends it (F-26; P-46, P-47)`.

### Task 6: gates, truth documents, the Part Two proposal, the hardware leg

> **SUPERSEDED 2026-09-18 (FD-119).** This task is folded into
> `.planning/plans/2026-09-18-scheduled-blocks-are-sessions.md` Task 5, which closes both plans
> together: the gates, `/TITHE.md`, the founder-decisions register pass, the copy register's
> `ShieldCopy.swift` line-number fix, and the hardware leg (as "Leg A2" in
> `.planning/QA-RUNSHEET-BUILD29.md`, amended for adoption — a scheduled block is now the active
> session state, not a Home line with "End now"). This task's own text below is left for the
> record; do not run it separately.

- [ ] Full suite on an erased lane simulator; floor arithmetic in `scripts/ship-check.sh` with the history entry in the same commit; `bash scripts/ship-check.sh` PASS.
- [ ] `/TITHE.md`: a new dated section, every sentence cited, describing scheduled blocks (shield-only today), the monitor extension's ownership key, the calendar auto-start, and what this plan changed. `.planning/FOUNDER-OPEN-DECISIONS.md`: FD-117 items (2), (3), (4) closed with commits; (1) points at the Part Two proposal; FD-113 updated. `STATUS.md`, `.continue-here.md` stamped.
- [ ] `.planning/proposals/2026-09-18-scheduled-blocks-as-sessions.md`: Part Two as specified in the Gap Audit §2, with `ScheduleService.ingest(schedules:now:)` written out against `CalendarService.ingest`, the consumed-occurrence key FD-111's "Start early" needs (`tithe.schedule.{uuid}.consumedOn = yyyy-MM-dd`), the two term options, and the tests it would add. NOT executed.
- [ ] **Hardware leg (added to `.planning/QA-RUNSHEET-BUILD29.md` as Leg A2), to be walked by the founder on a fresh install, with a harmless app selected, never Messages or Phone:** (1) schedule a block five minutes out with one harmless app; at its start open that app: the shield names the end time and says to open Tithe; (2) open Tithe: Home shows the line and End now; tap it: the app opens within seconds; (3) repeat, and instead disable the schedule mid-block: the app opens; (4) repeat, delete the schedule mid-block: the app opens; (5) repeat, force-quit Tithe mid-block, wait past the end, relaunch: no shield, and `tithe.shield.lastForeignClear` is empty (the interval's own end cleared it); (6) start a real session, then disable an unrelated schedule: the session's shield HOLDS (the Leg A promise is intact).

## Decisions this plan needs from the founder

- **D-S1.** Until blocks are real sessions (Part Two), ending a schedule's shield from Home costs nothing. Today it cannot be ended at all. *Recommended: yes.*
- **D-S2.** The four strings: **P-44** the shield's title when no session owns it (proposed "Reclaiming"); **P-45** its line (proposed "Until 2:00 PM. Open Tithe to end early."); **P-46** Home's line (proposed "Your schedule is on until 2:00 PM."); **P-47** the act (proposed "End now"). None uses "shielded", "window", "block" or "session".
- **D-S3.** Convert Part Two? A scheduled block that becomes a session can be ended early, and ending it early then carries the member's consequence. With the member's global terms it needs no `SessionService` edit; with the block's own amount and destination it does.
- **D-S4.** Essential apps. The app cannot know a chosen token is Messages. Options: (a) one standing line under the app picker (a new string); (b) nothing beyond Task 4's line, which every shield now carries. *Recommended: (b) now, (a) with the intake redesign (FD-93).*
- **D-S5.** The shipped (non-redesign) Home gets Tasks 2–4 but not Task 5's section. *Recommended: accept; the shield's own text and both recoveries work on every route.*
- **Order.** This plan is launch-blocking; the token migration is approved to run when the setup-flow plan closes. *Recommended: this plan's Tasks 1–3 first (no strings needed), then the token plan, with Tasks 4–5 slotted in when the strings are final.*

## Self-review (done at write time)

- **Spec coverage:** FD-117 (2) → Task 4; (3) → Task 2; (4) → Task 3; (1) → Task 5 for visibility and ending, Part Two for "a session"; FD-113 → Part Two proposal; FD-114 → carried; F-26's cold-launch finding → Task 3; S10 → Tasks 1–3's seams; S11 → Task 6.
- **Placeholders:** `phaseHoldsShields`'s switch body is specified by rule and case list but must be written against `SessionPhase.swift` as it stands, because an exhaustive switch cannot be copied from a recon summary; the step says so and pins it per phase group. Task 5's view code is described against existing primitives rather than pasted, because it waits on the founder's strings and on the token migration's names; its tests and interfaces are exact.
- **Type consistency:** `ShieldStore` (Task 2) is what `ForeignShieldService` (Task 3) and `ScheduleService` take; `ScheduleInterval` (Task 1) is read by Tasks 3 and 4 from the keys Task 2 writes; `ForeignShieldService.standing` / `lift` (Task 3) are what Task 5 calls.
