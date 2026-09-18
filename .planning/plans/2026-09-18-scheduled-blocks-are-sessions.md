# Scheduled Blocks Are Sessions Implementation Plan (FD-119 · FD-113 · F-26)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Every task is test-first (superpowers:test-driven-development).

**Founder rulings, 2026-09-18, verbatim.** On the Home options drawn for "a schedule is on": "all of these are wrong. If the state your showing is reflecting what a user would see when they open the app mid-session, this is incorrect logic". On what ending a scheduled block early costs: "This depends on what they set up when determining their Tithe in the first place aka their standing terms".

**Status: APPROVED 2026-09-18, founder verbatim: "approved, run the scheduled-blocks plan".** The grant covers Tasks 0 to 5 as written. D-B2 (the editor's per-schedule Method and amount), D-B3 (what happens when the engine refuses the start) and D-B4 (the record starts at adoption) were NOT answered by it: Tasks 2 and 3 build a refusal as "adopt nothing, clear nothing", the record starts at adoption because that is what `startSession` does, and the editor is not touched. ~~WRITTEN, NOT APPROVED.~~

---

# Gap Audit

The flow audited: **a scheduled time arrives → the member's apps close → the member opens Tithe → Tithe shows what is happening → the member keeps going or ends early → it ends → it is on the record.** Every claim cites code read on 2026-09-18 at `35ba61e`.

## 1 · Gap Audit Checklist

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| B1 | The scheduled time arrives | `DeviceActivityMonitorExtension.intervalDidStart` (`:34-88`) shields the schedule's apps and writes `tithe.shield.ownerActivity = tithe.schedule.{uuid}`. An extension cannot launch its app | Nothing tells the session engine. `SessionSource.scheduled` (`ScheduleService.swift:11`) is passed nowhere | blocks launch | Tasks 1–3 |
| B2 | The member opens Tithe mid-block | `TitheApp` `.onAppear` and scene-active: `reconcile()` → `reRegisterAll` → calendar rescan → orphan sweep (shield plan Task 3, `5d5f18d`). `HomeView.makeInputs` (`:518`): `sessionActive: phase.isRunningFocusSession` | No session exists, so Home resolves idle: brand headline, "Start reclaiming", while the member's apps are closed. **The founder: "this is incorrect logic."** | blocks launch | Tasks 2–3 |
| B3 | The model for the fix already ships | `CalendarService.ingest` (`:401-444`) → `startCandidate(in:now:)` (`:317-319`) → `triggerIfAllowed` (`:459-494`) → `SessionService.startSession(durationMinutes:activitySelection:source: .calendar)`, run on foreground and by the `BGAppRefreshTask` registered at `TitheApp.swift:289` | Schedules have no equivalent | — | Tasks 1–3 copy the shape |
| B4 | Terms | `startSession` writes the member's standing method (`SessionService.swift:379-381`, `AppGroup.Keys.selectedMethod`); early exit reads the standing amount (`:610`, `OnboardingStore().loadTitheAmount() ?? TitheAmountPolicy.floor`). **Ruled: standing terms.** | None for the engine: calling `startSession` IS standing terms, with no `SessionService` edit | — | Task 2 |
| B5 | The schedule editor | `ScheduleEditorView.swift:238` a `Picker("Method", …)` and `:226-230` an amount field write `FocusSchedule.redirectMethod` / `.redirectAmount` (`SchemaV4.swift:170-192`); `ScheduleService.register` mirrors them to the App Group (`:88-89`); **nothing reads them** | The member is asked for per-schedule terms that have never had any effect, and under the ruling never will. A money-truth defect on the only schedule editor the app has | degrades (trust) | **D-B2**, founder |
| B6 | Who owns the shield after adoption | `ShieldEnforcementService.applyShields` never writes the owner key (`:45-49`); the extension rewrites it to `tithe.focus.session` only if the session's own `intervalDidStart` lands, and short sessions register no interval (`:57-64`) | After adoption the owner can still name the schedule; the schedule's `intervalDidEnd` would then clear the store and set `tithe.session.isActive = false` from the extension at the block's end, racing the session's own completion | degrades | Task 2 (the app hands ownership to the session at adoption) |
| B7 | Ending early, then reopening | After an early exit `clearShields()` empties the store; the block's interval is still running | The next foreground would adopt the same block again and re-shield a member who just paid to leave | blocks the plan | Task 1 (a consumed-today mark) |
| B8 | The engine refuses the start | `canStartSession` (`SessionService.swift:249-268`): an outstanding obligation, or a phase that is not startable | Shield up, no session possible: F-26 again, now behind an obligation screen | degrades | **D-B3**, founder |
| B9 | The record | `startSession` stamps `startedAt = now` (`:339`, `:384`) | A block adopted when the member opens Tithe at 1:20 records 40 minutes of a 60-minute block; the first 20 were shielded but unwitnessed | degrades (honest numbers) | **D-B4**, founder |
| B10 | The member never opens Tithe | iOS: an extension cannot launch the app; `BGAppRefreshTask` is best-effort | Such a block stays a bare shield and leaves no record | accepted limit | documented, Task 5 |
| B11 | What was built the wrong way | Shield plan Task 5 (`b3f5a05`, `cbdbfee`): a line and "End now" on idle Home | Wrong logic (FD-119) | — | Task 0 reverts it |
| B12 | **ADDED 2026-09-18 (Task 3's recon, ruling B-7): the background-launch hazard, F-27.** A process iOS launches in the BACKGROUND starts with `phase == .idle` and nothing reconciled, while a session may be persisted as running. `canStartSession` gates on phase and the outstanding obligation only (`SessionService.swift:250-259`) | The pre-existing `BGAppRefreshTask` handler ran the calendar rescan unreconciled since it shipped, so it could already call `startSession` over a live persisted session; adding scheduled-block adoption to the same path would have inherited the same hole | blocks the plan | Task 3 (`reconcile()` first, ruling B-7) |

**Happy-path gaps:** B1, B2. **Error states:** B8, B12. **Branch recovery:** B7 (leave early, come back), B10 (never opened).

## 2 · Interaction model

**Design decisions.** (1) **Adoption, not a new surface.** When Tithe is opened (or background-refreshed) during an enabled block that is not yet consumed today, the app starts a real session through the engine's one chokepoint, for the minutes left until the block's end, with the block's apps and `source: .scheduled`. Home then shows the ACTIVE state it already has. Nothing is designed; one state that was unreachable becomes reachable. (2) **Standing terms** by construction: `startSession` reads them. (3) **The session owns the shield from adoption:** the app writes the owner key to the session's activity name at the moment the start succeeds, so the block's `intervalDidEnd` clears nothing and the session's own end does. (4) **Consumed-today:** adoption marks the block consumed for today's date; an early exit does not un-mark it; tomorrow's or next week's occurrence is a new date. (5) **Order on launch and foreground:** `reconcile()` → `reRegisterAll` → **adopt** → calendar rescan → orphan sweep. Adoption before the sweep means a live block is a session by the time the sweep asks "who owns this".

```mermaid
sequenceDiagram
    participant OS as iOS (DeviceActivity)
    participant Ext as MonitorExtension
    participant M as Member
    participant App as TitheApp (launch / foreground / BG refresh)
    participant Sch as ScheduleService.ingest
    participant SS as SessionService
    participant Home as Home
    OS->>Ext: intervalDidStart(tithe.schedule.UUID) at 1:00
    Ext->>Ext: shield the block's apps · owner = tithe.schedule.UUID
    M->>M: opens Messages → shield: "Reclaiming · Until 2:00 PM. Open Tithe to end early."
    M->>App: opens Tithe at 1:20
    App->>SS: reconcile()
    App->>Sch: ingest(schedules, now)
    Sch->>Sch: candidate = enabled ∧ interval contains now ∧ not consumed today
    Sch->>SS: startSession(durationMinutes: 40, selection: block's apps, source: .scheduled)
    SS-->>Sch: true (standing terms written by the engine)
    Sch->>Sch: owner = tithe.focus.session · consumedOn = today
    App->>Home: phase == .active
    Home-->>M: the ACTIVE state: "40m left to reclaim", terms, View terms
    M->>Home: End early → the existing unlock / consequence flow, standing terms
```

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> BareShield: block starts, Tithe not open (extension only)
    BareShield --> Session: Tithe opened or BG refresh → adopt  [NEW]
    Idle --> Session: Tithe open when the block starts → adopt on next foreground tick  [NEW]
    Session --> Completed: block's end (session completes naturally) → on the record
    Session --> EarlyExit: member ends early → standing terms → consumed today
    EarlyExit --> Idle: same block still running → NOT adopted again today
    BareShield --> Idle: block ends, never opened → intervalDidEnd clears · no record (accepted limit)
    BareShield --> Refused: engine refuses (obligation / phase) → D-B3
```

## 3 · Component and state specification

**No new screen, no new string.** The state matrix is Home's existing one: a block in progress resolves `.active` (rank 3, `HomeStateResolver.resolve` `:50-70`), above starting-soon, reclaimed and idle, below shield failure and an outstanding action.

| Moment | Before this plan | After |
|---|---|---|
| Open Tithe mid-block | idle Home, "Start reclaiming" | active session: time left to the block's end, terms cells, View terms |
| Live Activity / Lock Screen | nothing | the session's Live Activity (it rides `startSession`) |
| End early mid-block | impossible | the existing flow, standing terms |
| Reopen after ending early | — | idle Home; the block is consumed for today |
| Block ends on its own | shield lifts, no trace | session completes, counts toward "Reclaimed this month" |
| OS shield text | "In session" (false) | unchanged from shield plan Task 4; after adoption `tithe.session.isActive` is true, so the shield reads "In session" and is, for the first time, true |

**Interaction rules:** none added. Adoption is silent: no sheet, no confirmation, no toast (the founder's FD-111 ruling 2 sets the precedent: "No confirmation sheet … They have already communicated the clearest possible intent").

## Carried, not settled

- B10, the never-opened block. A local notification at the block's START that opens Tithe would shrink it; that is a new member-facing string and a separate decision.
- FD-111's "Start early" (absorb the imminent block) uses this plan's consumed-today mark and duration rule; it is the Home plan's, not this one's.
- A block's OWN terms (D-B2's alternative) and a backdated start (D-B4's alternative) are `SessionService` edits: founder-gated, separate.
- Shield plan carry list (its ledger, "TASK 6 CARRY LIST") closes here in Task 5.

## What execution changed (added 2026-09-18, Task 5 close-out)

Four rulings moved the shipped behaviour from what this plan's steps show verbatim. Kept here
rather than silently folded into the steps above, per the sourcing rule (a document is corrected
visibly and dated, never edited in place).

- **B-6** (a gap in the plan, found by the controller before Task 1 landed): a member who starts a
  MANUAL session before a block and ends it EARLY while the block is running is not re-adopted
  into the rest of that block on the next foreground — they already paid to leave. `ScheduleAdoption.candidate`/`ScheduleService.ingest` gained a `lastEarlyExit: Date?` parameter for this.
- **B-7 / B-13**: the background refresh handler's call order is `scheduleNextRescan()` →
  `reconcile()` → `ingest` → `rescanIfEnabled()` (`Tithe/TitheApp.swift:371,382,391,397`), not the
  plan's Task 3 text as written. `reconcile()` had to move ahead of adoption to close the
  pre-existing F-27 hazard (B12 above), and `scheduleNextRescan()` stayed first because it only
  submits the next wake request and reads no session state, so it can survive the pass being cut
  short by expiration without cost.
- **B-8**: `startScheduledSession` and `liveSessionHoldsShields` are wired in `TitheApp.init()`
  (`Tithe/TitheApp.swift:229-259`), not in `.onAppear` as the plan's Task 3 step said, because a
  background launch may never reach `.onAppear` at all.
- **B-12** (amends B-9, a controller error in the original source choice): `EarlyExitLookup.mostRecent`
  reads the LATER of the SwiftData mirror and the canonical App Group `SessionStore`'s own early-exit
  history, not the mirror alone — the mirror can lag the canonical record during the Fitness
  earn-back lock.
- **Fix wave `d3395b7`/`f30a28e` (2026-09-18):** B-14 — minimum 15 minutes to adopt; standing read
  removed; lookup throws on an unreadable canonical record.

---

**Goal:** A scheduled block is a real session: a member who opens Tithe during one sees the active session, can end early on their standing terms, and gets the time on their record.

**Architecture:** One pure policy (`ScheduleAdoption`) decides which block, for how long, and whether it is consumed; `ScheduleService.ingest` calls the session engine's existing public chokepoint through an injected closure and hands the shield's ownership to the session; `TitheApp` calls it on launch, on foreground and in the existing background refresh. `SessionService.swift`, `SessionPhase.swift`, `ShieldEnforcementService.swift` and both shield extensions are READ, never edited.

**Tech Stack:** Swift 5.9, SwiftUI, SwiftData, XCTest, DeviceActivity, FamilyControls (not enforced on a simulator: behaviour is proven on pure functions and injected doubles, then walked on hardware).

**Spec:** FD-119, FD-113, F-26 (`.planning/FOUNDER-OPEN-DECISIONS.md`, `.planning/QA-FINDINGS-BUILD29.md`); `.planning/design/design-law.md` §3, §5, §7; the shield plan and its ledger.

## Global Constraints

- **Untouched:** the nine money-path files; `Tithe/Services/SessionService.swift`, `Tithe/Models/SessionPhase.swift`, `Tithe/Services/ShieldEnforcementService.swift`, `Tithe/Services/CalendarService.swift`, `DeviceActivityMonitorExtension/`, `ShieldActionExtension/`, `ShieldConfigExtension/`, `Schema*.swift`, `TitheMigrationPlan.swift`, `Tithe/Screens/Home/HomeStateResolver.swift`.
- **Standing terms only.** Adoption passes no method and no amount; it calls `startSession(durationMinutes:activitySelection:source:)` and nothing else decides what early exit costs. `FocusSchedule.redirectMethod` / `.redirectAmount` are not read by this plan.
- **Never a second session.** Adoption runs only through `startSession`, whose own gate refuses while a session is live. A refusal starts nothing and marks nothing consumed (except as D-B3 rules).
- **Never re-shield a member who left.** A block adopted today is not adopted again today, whatever happened to the session.
- **No member-facing string, no new surface, no `#if REDESIGN_ENABLED` site.** This is route-independent service work; both routes get it.
- **Bias to keep** (shield plan) still governs every clear; this plan adds no clear path except D-B3's, if the founder rules it.
- **Pins and mutants:** one named mutant per pin, killed by that pin's assertion with zero build failures, one file per mutant, tree clean between, harness lines teed (`scratchpad/lane-tools/mutant-harness.sh`).
- **Lane:** `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`; simulator `21BBED78-8619-4DEC-863D-BC0822AC0764`; DerivedData `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3`; full suite once per task on an erased lane simulator. Commits end `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`; never push, reset, stash, clean or `checkout --`.

## File structure

| File | Responsibility |
|---|---|
| `Tithe/Models/ScheduleAdoption.swift` (create, app target) | the pure policy: candidate, minutes to end, consumed-today |
| `Tithe/Services/ScheduleService.swift` (modify) | `ingest(schedules:now:)`; the injected start closure; ownership hand-off; the consumed mark |
| `Tithe/AppGroup.swift` (modify) | the consumed-key suffix constant |
| `Tithe/TitheApp.swift` (modify) | wiring and call order on launch, foreground and background refresh |
| `Tithe/Debug/…` (modify, `#if DEBUG`) | a seed that puts a block around now, for simulator evidence |
| `TitheTests/ScheduleAdoptionTests.swift` (create, registered) | every pin in this plan |

---

### Task 0: take out what was built the wrong way

- [ ] `git revert --no-edit cbdbfee` then `git revert --no-edit b3f5a05` (newest first; two revert commits, no history rewritten). Expected: the tree equals `bdcf75e` for every file those commits touched (`git diff bdcf75e HEAD -- Tithe TitheTests` is empty apart from later docs).
- [ ] Copy register: the three P-46 / P-47 rows (now restored to "pending (shield plan Task 5)" by the revert) get status `withdrawn 2026-09-18 (FD-119)`; nothing else in the file changes.
- [ ] Gates: whole scheme builds; full suite on an erased lane simulator: **2452 executed** expected (Task 5 had added 6). `scripts/ship-check.sh` untouched here (the floor is still 2416; it moves in Task 5).
- [ ] Commit the register edit: `docs: P-46 and P-47 withdrawn with shield Task 5 (FD-119)`.

### Task 1: `ScheduleAdoption`, the pure policy

**Files:** Create `Tithe/Models/ScheduleAdoption.swift`, `TitheTests/ScheduleAdoptionTests.swift`; Modify `Tithe/AppGroup.swift`.

**Interfaces — Produces:** `struct ScheduleBlock: Equatable { let id: UUID; let isEnabled: Bool; let interval: ScheduleInterval; let appSelectionData: Data? }`; `enum ScheduleAdoption { static func candidate(in: [ScheduleBlock], now: Date, consumedOn: (UUID) -> String?, calendar: Calendar) -> ScheduleBlock?; static func minutesToEnd(of: ScheduleBlock, now: Date, calendar: Calendar) -> Int?; static func dayStamp(_: Date, calendar: Calendar) -> String }`; `AppGroup.Keys.scheduleConsumedOnSuffix = ".consumedOn"`.

- [ ] **Step 1: failing tests**

```swift
import XCTest
@testable import Tithe

final class ScheduleAdoptionTests: XCTestCase {
    private var cal: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "America/New_York")!; return c }()
    private func date(_ s: String) -> Date { let f = ISO8601DateFormatter(); f.timeZone = cal.timeZone; return f.date(from: s)! }
    // 2026-09-18 is a Friday: Calendar weekday 6.
    private func block(_ id: UUID = UUID(), enabled: Bool = true, start: Int = 13 * 60, end: Int = 14 * 60, apps: Data? = Data([1])) -> ScheduleBlock {
        ScheduleBlock(id: id, isEnabled: enabled, interval: ScheduleInterval(weekday: 6, startMinutes: start, endMinutes: end), appSelectionData: apps)
    }

    func testABlockInProgressIsTheCandidate() {
        let b = block()
        XCTAssertEqual(ScheduleAdoption.candidate(in: [b], now: date("2026-09-18T13:20:00-04:00"), consumedOn: { _ in nil }, calendar: cal), b)
    }
    func testNothingIsACandidateOutsideItsInterval() {
        XCTAssertNil(ScheduleAdoption.candidate(in: [block()], now: date("2026-09-18T12:59:00-04:00"), consumedOn: { _ in nil }, calendar: cal))
        XCTAssertNil(ScheduleAdoption.candidate(in: [block()], now: date("2026-09-18T14:00:00-04:00"), consumedOn: { _ in nil }, calendar: cal))
    }
    func testADisabledBlockIsNeverACandidate() {
        XCTAssertNil(ScheduleAdoption.candidate(in: [block(enabled: false)], now: date("2026-09-18T13:20:00-04:00"), consumedOn: { _ in nil }, calendar: cal))
    }
    func testABlockWithNoAppsIsNeverACandidate() {
        XCTAssertNil(ScheduleAdoption.candidate(in: [block(apps: nil)], now: date("2026-09-18T13:20:00-04:00"), consumedOn: { _ in nil }, calendar: cal),
                     "the engine refuses an empty selection; a block with none is not offered to it")
    }
    func testABlockConsumedTodayIsNotAdoptedAgainToday() {
        let b = block(); let now = date("2026-09-18T13:40:00-04:00")
        XCTAssertNil(ScheduleAdoption.candidate(in: [b], now: now, consumedOn: { _ in "2026-09-18" }, calendar: cal),
                     "a member who ended early is never re-shielded by the same block")
        XCTAssertEqual(ScheduleAdoption.candidate(in: [b], now: now, consumedOn: { _ in "2026-09-11" }, calendar: cal), b,
                       "last Friday's mark does not consume this Friday's block")
    }
    func testTheEarliestStartedOverlappingBlockWins() {
        let a = block(start: 13 * 60, end: 14 * 60), c = block(start: 13 * 60 + 10, end: 15 * 60)
        XCTAssertEqual(ScheduleAdoption.candidate(in: [c, a], now: date("2026-09-18T13:20:00-04:00"), consumedOn: { _ in nil }, calendar: cal), a)
    }
    func testMinutesToEndRoundsDownAndNeverReturnsZeroOrLess() {
        let b = block()
        XCTAssertEqual(ScheduleAdoption.minutesToEnd(of: b, now: date("2026-09-18T13:20:30-04:00"), calendar: cal), 39)
        XCTAssertNil(ScheduleAdoption.minutesToEnd(of: b, now: date("2026-09-18T13:59:30-04:00"), calendar: cal), "under a minute left starts nothing")
    }
    func testTheDayStampIsTheLocalCalendarDay() {
        XCTAssertEqual(ScheduleAdoption.dayStamp(date("2026-09-18T23:59:00-04:00"), calendar: cal), "2026-09-18")
    }
}
```

- [ ] **Step 2: red.** Then **implement** `Tithe/Models/ScheduleAdoption.swift`:

```swift
import Foundation

/// A weekly block as the adoption policy sees it: a value, so the policy is pure and testable
/// without SwiftData. Built from `SchemaV4.FocusSchedule` by `ScheduleService`.
struct ScheduleBlock: Equatable {
    let id: UUID
    let isEnabled: Bool
    let interval: ScheduleInterval
    let appSelectionData: Data?
}

/// Which scheduled block, if any, should become a real session right now (FD-119: a scheduled
/// block IS a session). Pure: every input is passed in.
enum ScheduleAdoption {
    /// Enabled, its interval contains `now`, it names apps, and it has not already been adopted
    /// today. Of several, the one that started earliest.
    static func candidate(in blocks: [ScheduleBlock], now: Date, consumedOn: (UUID) -> String?, calendar: Calendar) -> ScheduleBlock? {
        let today = dayStamp(now, calendar: calendar)
        return blocks
            .filter { $0.isEnabled && $0.appSelectionData != nil && $0.interval.contains(now, calendar: calendar) && consumedOn($0.id) != today }
            .min { $0.interval.startMinutes < $1.interval.startMinutes }
    }

    /// Whole minutes from `now` to the block's end; nil when less than one remains.
    static func minutesToEnd(of block: ScheduleBlock, now: Date, calendar: Calendar) -> Int? {
        guard let end = block.interval.endDate(onOrAfter: now, calendar: calendar) else { return nil }
        let minutes = Int(end.timeIntervalSince(now) / 60)
        return minutes >= 1 ? minutes : nil
    }

    static func dayStamp(_ date: Date, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}
```

`AppGroup.Keys`: `static let scheduleConsumedOnSuffix = ".consumedOn"` beside `schedulePrefix`.
- [ ] **Step 3: mutants** `b1-ignores-consumed`, `b1-ignores-enabled`, `b1-zero-minutes` (`>= 1` → `>= 0`), `b1-latest-wins` (`min` → `max`). Full suite; commit `feat(schedule): the adoption policy — which block becomes a session, for how long, once a day (FD-119)`.

### Task 2: `ScheduleService.ingest` — adopt the block through the engine's chokepoint

**Files:** Modify `Tithe/Services/ScheduleService.swift`; Tests `ScheduleAdoptionTests`.

**Interfaces — Produces:** on `ScheduleService`: `var startScheduledSession: (_ durationMinutes: Int, _ selection: FamilyActivitySelection) -> Bool = { _, _ in false }` (unwired ⇒ adopts nothing); `@MainActor @discardableResult func ingest(schedules: [SchemaV4.FocusSchedule], now: Date = Date(), calendar: Calendar = .autoupdatingCurrent) -> UUID?` (the adopted block's id, or nil); `static func block(from: SchemaV4.FocusSchedule, calendar: Calendar) -> ScheduleBlock`.

- [ ] **Step 1: failing tests** (each builds `FocusSchedule` rows the way `ScheduleServiceTests` does, a Friday 13:00–14:00 block with `appSelectionData = try JSONEncoder().encode(FamilyActivitySelection())`, and injects a recording closure): (a) mid-block, closure returns true ⇒ `ingest` returns the id, the closure saw `39` minutes and a decoded selection, `AppGroup.defaults` holds `tithe.schedule.{uuid}.consumedOn == "2026-09-18"` and `tithe.shield.ownerActivity` equals the session's activity name; (b) closure returns false ⇒ nil, NOT consumed, owner untouched; (c) already consumed today ⇒ the closure is never called; (d) outside the interval ⇒ never called; (e) a service nobody wired adopts nothing; (f) `unregister` also removes `.consumedOn`; (g) selection data that does not decode ⇒ never called, nothing consumed. Every key set is restored in `tearDown` (shield plan ruling R-SH3).
- [ ] **Step 2: implement.**

```swift
/// Starts the adopted block through the session engine's one chokepoint. Injected so this
/// service never imports the engine and tests never need Family Controls. Unwired ⇒ adopts nothing.
var startScheduledSession: (_ durationMinutes: Int, _ selection: FamilyActivitySelection) -> Bool = { _, _ in false }

static func block(from schedule: SchemaV4.FocusSchedule, calendar: Calendar) -> ScheduleBlock {
    ScheduleBlock(
        id: schedule.id, isEnabled: schedule.isEnabled,
        interval: ScheduleInterval(
            weekday: schedule.dayOfWeek,
            startMinutes: calendar.component(.hour, from: schedule.startTime) * 60 + calendar.component(.minute, from: schedule.startTime),
            endMinutes: calendar.component(.hour, from: schedule.endTime) * 60 + calendar.component(.minute, from: schedule.endTime)),
        appSelectionData: schedule.appSelectionData)
}

/// FD-119: a scheduled block is a session. If an enabled block is in progress and has not been
/// adopted today, start a real session for the minutes left to its end, on the member's standing
/// terms (the engine writes them; this passes none). Silent: no sheet, no confirmation.
@MainActor @discardableResult
func ingest(schedules: [SchemaV4.FocusSchedule], now: Date = Date(), calendar: Calendar = .autoupdatingCurrent) -> UUID? {
    let defaults = AppGroup.defaults
    let key: (UUID) -> String = { "\(AppGroup.Keys.schedulePrefix)\($0.uuidString)\(AppGroup.Keys.scheduleConsumedOnSuffix)" }
    let blocks = schedules.map { Self.block(from: $0, calendar: calendar) }
    guard let block = ScheduleAdoption.candidate(in: blocks, now: now, consumedOn: { defaults.string(forKey: key($0)) }, calendar: calendar),
          let minutes = ScheduleAdoption.minutesToEnd(of: block, now: now, calendar: calendar),
          let data = block.appSelectionData,
          let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
    else { return nil }

    guard startScheduledSession(minutes, selection) else {
        TitheLog.schedule.notice("Scheduled block \(block.id) not adopted: the session engine refused the start")
        return nil
    }
    // The session owns the shield from here: the block's intervalDidEnd must clear nothing, and
    // the session's own end clears everything (ShieldEnforcementService.clearShields removes this key).
    defaults.set(Self.sessionActivityName, forKey: AppGroup.Keys.shieldOwnerActivity)
    defaults.set(ScheduleAdoption.dayStamp(now, calendar: calendar), forKey: key(block.id))
    TitheLog.schedule.notice("Scheduled block \(block.id) adopted as a session for \(minutes)m")
    return block.id
}
```

`Self.sessionActivityName` is the raw value of the activity name `ShieldEnforcementService` monitors (`:37`, READ it); expose it as a `static let` on `ScheduleService` and PIN it by value against that file's literal with a source-scan test, as the shield plan pinned the extension's prefixes. `unregister` removes `key(schedule.id)` with the other per-schedule keys. If `FamilyActivitySelection()` with no tokens cannot stand in for a real selection in a test (the ENGINE refuses an empty one, not this function), the tests still hold: the closure is a double.
- [ ] **Step 3: mutants** `b2-consume-on-refusal`, `b2-no-owner-handoff`, `b2-no-consume`, `b2-default-adopts` (default closure returns true). Full suite; commit `feat(schedule): an in-progress block is adopted as a real session on the member's standing terms (FD-119)`.

### Task 3: wiring — launch, foreground, background refresh, in the right order

**Files:** Modify `Tithe/TitheApp.swift` (`.onAppear` `~:954-1010`, scene-active `~:1053-1150`, the `BGAppRefreshTask` handler `~:289-330`); Tests `ScheduleAdoptionTests`.

- [ ] **Step 1: failing source-order pins** (comments stripped, anchors sliced per block as the shield plan's sweep pin does): in `.onAppear` and in the scene-active block the order is `reconcile()` … `reRegisterAll(` … `ingest(` … `sweep(`; `startScheduledSession` is assigned before the first `ingest(`; the assignment calls `startSession(` with `source: .scheduled`; the background refresh handler calls `ingest(`.
- [ ] **Step 2: implement.** Beside the existing `liveSessionHoldsShields` assignment in `.onAppear`:

```swift
scheduleService.startScheduledSession = { [weak sessionService] minutes, selection in
    MainActor.assumeIsolated {
        sessionService?.startSession(durationMinutes: minutes, activitySelection: selection, source: .scheduled) ?? false
    }
}
```

then, after the existing `reRegisterAll(schedules:)` in BOTH blocks and before the calendar rescan `Task`: `scheduleService.ingest(schedules: schedules)`. In the background refresh handler, inside its existing main-actor work and before the calendar rescan: fetch `[SchemaV4.FocusSchedule]` the way the scene-active block does and call `ingest`. Existing statements are neither reordered nor removed. `SessionSource.scheduled` now has its first caller; confirm no `switch` over `SessionSource` exists that would need a case (the shield recon found none).
- [ ] **Step 3: mutants** `b3-ingest-after-sweep`, `b3-unwired`, `b3-wrong-source` (`.adHoc`). Whole scheme builds with no new warnings; full suite; commit `feat(schedule): blocks are adopted on launch, on foreground and in background refresh, before the orphan sweep (FD-119)`.

### Task 4: see it — simulator evidence with a seeded block

- [ ] A `#if DEBUG` seed `-titheSeedScheduleBlockNow <minutesLeft>` beside the `-titheSeedHome*` family: inserts one enabled `FocusSchedule` whose interval contains now and ends `<minutesLeft>` from now, with the same DEBUG app selection `-titheSeedSession` uses (read how that seed satisfies the engine's empty-selection guard and reuse it; if it bypasses `startSession`, this seed must NOT: the point is to watch the real chokepoint run). Seed-count pins updated with stated arithmetic.
- [ ] Captures into the task's `shots-live/`, each OPENED and described: (1) launch with the seed: Home shows the ACTIVE session with the seeded minutes left, not idle; (2) the active cover / terms as any session shows them; (3) end early through the existing flow on the Future path: the consequence screen names the member's STANDING amount (sandbox; no money moves); (4) relaunch inside the same block: idle Home, not re-adopted; (5) the same launch at the text-size ceiling (`accessibility-extra-large` and above all render at `.accessibility1`, `TitheApp.swift:1221`): the active screen as it already ships. A log line for each adoption decision (`TitheLog.schedule`) quoted from the simulator log.
- [ ] The thirteen Home fixture nodes `cmp` byte-identical vs the Task 0 tree. Commit `test(schedule): a seeded block shows the active session on launch, ends on standing terms, and is not adopted twice (FD-119)`.

### Task 5: gates, truth documents, hardware leg — closes this plan AND the shield plan

- [ ] Full suite on an erased lane simulator; `MIN_IOS_TESTS` 2416 → measured, history entry in the SAME commit with arithmetic by task across both plans; `bash scripts/ship-check.sh` PASS on an erased iPhone 17.
- [ ] Everything on the shield plan ledger's "TASK 6 CARRY LIST", amended for FD-119: FD-117 item (1) is closed by THIS plan, not by a Home line; R-SH13 to R-SH15 are void; the calendar-as-"your schedule" question is moot. `/TITHE.md` gains the dated, fully cited section on scheduled blocks, adoption, ownership and the calendar path. F-26 reads: fixed in logic and on a seeded simulator; NOT yet seen on hardware.
- [ ] **Hardware Leg A2** in `.planning/QA-RUNSHEET-BUILD29.md`, harmless app only, never Messages or Phone: (1) schedule a block five minutes out; at its start open the app: the shield reads "Reclaiming" / "Until <time>. Open Tithe to end early."; (2) open Tithe: **the active session screen**, time left to the block's end; open the shielded app again: the shield now reads "In session"; (3) end early: the consequence is your standing terms (sandbox); the app opens; reopen Tithe: idle, not re-shielded; (4) a second block, do NOT open Tithe: at its end the app opens by itself; (5) a third block, open Tithe, let it run out: it completes and "Reclaimed this month" moves; (6) disable a schedule mid-block BEFORE opening Tithe: the app opens (shield plan Task 2); (7) start a manual session, then disable an unrelated schedule: the session's shield HOLDS.
- [ ] Reports for both plans; task reports archived with the commit hash; `STATUS.md`, `.continue-here.md` stamped.

## Decisions this plan needs from the founder

- **D-B1 — ANSWERED.** Standing terms: "what they set up when determining their Tithe in the first place aka their standing terms".
- **D-B2 — the schedule editor asks for terms that do nothing.** `ScheduleEditorView` has a Method picker and an amount field per schedule. Nothing has ever read them, and under D-B1 nothing will. A member can believe a block costs $10 to Future when it costs their standing $25. *Recommended: remove both controls from the editor (it is the only schedule editor; it is a shipped screen, so this reaches Release) and show nothing in their place. Alternative: honour them, which reverses D-B1 and needs a session-engine change.*
- **D-B3 — the engine refuses the start** (an outstanding obligation is the realistic case). The block's shield is then up with no session possible. *Recommended: lift that block's shield and mark it consumed for today, since the engine's own rule says no session may exist; Home already shows the obligation. Alternative: leave it up until the block ends.* Tasks 2–3 build the refusal as "adopt nothing, clear nothing" until this is ruled.
- **D-B4 — the record starts when Tithe adopts the block,** not when the block began. Open Tithe 20 minutes into a 60-minute block and 40 minutes are recorded. *Recommended: accept; it is what the engine witnessed, and background refresh will often adopt sooner. Alternative: backdate to the block's start, a session-engine change.*
- **D-B5 — a block during which Tithe is never opened** stays a bare shield and leaves no record (Apple's limit). *Recommended: accept and document; consider a start-of-block notification later (a new string).*

## Self-review (done at write time)

- **Spec coverage:** FD-119's state → Tasks 1–3 (the active state becomes reachable; nothing is designed); standing terms → Global Constraints + Task 2 (no terms are passed) + Task 4 capture 3; never re-shield → Task 1's consumed mark + Task 4 capture 4; ownership race (B6) → Task 2; the wrong build → Task 0; both plans' close-out → Task 5; B5, B8, B9, B10 → decisions, none silently settled.
- **Placeholders:** none. Two steps tell the implementer to READ a symbol and reuse it (`ShieldEnforcementService`'s activity name; the existing session seed's selection) because copying a private literal or guessing a seed's mechanism would be planning against an assumed API.
- **Type consistency:** `ScheduleBlock` / `ScheduleAdoption` (Task 1) are what `ScheduleService.ingest` (Task 2) calls; `startScheduledSession` (Task 2) is what `TitheApp` assigns (Task 3); `ScheduleInterval` comes from the shield plan's Task 1 as shipped (`contains`, clamped `endDate(onOrAfter:)`).
