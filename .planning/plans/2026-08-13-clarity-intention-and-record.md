# Clarity Slice 1 — Intention and the Kept Record Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Let a member state one sentence about the life they want their attention to build, with a structured commitment underneath it, and begin recording whether the windows they committed to actually happened.

**Architecture:** Two pure `Codable` values (`Intention`, `ScheduledOccurrence`) behind two App Group JSON stores in the shape of `AuditResultStore`. All decisions live in pure static functions — validation, outcome evaluation, date enumeration, merge — so every rule is pinnable without a view or a simulator. A foreground reconcile walks enabled schedules forward from a watermark and settles past windows exactly once.

**Tech Stack:** Swift, SwiftUI, App Group `UserDefaults`, `Codable`, SwiftData (`SchemaV4.FocusSchedule`, read-only here), XCTest.

**Spec:** `.planning/specs/2026-08-13-clarity-intention-and-record-design.md` — read it first. Founder rulings it encodes: Clarity is the behaviour-design layer; goal representation is free text **plus** a structured commitment; sequencing is keystone-and-plumbing first.

---

## Standing context every implementer needs

- **Authorities:** `.planning/TITHE-UI-SPEC-2026-08-11.md` §2.2 (the voice law — *acknowledge the act, never judge the person*), §2.3 (honest numbers only — *absence is preferable to false completeness*), §3 (core vocabulary and the avoid-list: **no language built around failure**).
- **This slice creates no consequence.** Nothing here charges, carries, notifies or nudges. A window that was not started produces a record entry and nothing else.
- **House verification standard:** TDD, test first, watch it fail for the right reason. Mutation-verify every pin, naming the mutant before applying it. Reverts by **inverse edit only** — `git checkout --`, `git reset --hard`, `git clean` are forbidden in this repo's worktrees. Lane-private `TITHE_DD`; `COMPILATION_CACHE_ENABLE_CACHING=NO` on every `xcodebuild`; the shared `iPhone 17` is for the gate only, `simctl create` your own device and delete it after; `CODE_SIGNING_ALLOWED=NO` on `build-for-testing`, then `test-without-building`.
- **Set `TITHE_DD` as its own statement, never as a command prefix.** `VAR=x xcodebuild … -derivedDataPath "$VAR"` does **not** work: the prefix assignment reaches the child process's environment, but `"$VAR"` on the same command line is expanded by the *current* shell first, where it is still empty. `-derivedDataPath ""` makes xcodebuild silently fall back to Xcode's global DerivedData and create a stray multi-gigabyte tree. Found by Task 1's implementer; it is the cause of every stray tree swept on 2026-08-13. Use:
  ```bash
  export TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-clarity"
  xcodebuild … -derivedDataPath "$TITHE_DD" …
  ```
  The Bash tool does not persist exported vars across separate calls, so re-export in each call that needs it.
- **Two hazards this repo hit on 2026-08-13, both binding here:**
  1. **The silent green.** A test file absent from the target's Sources build phase compiles nothing and runs nothing while every command reports success. This project uses explicit `PBXBuildFile`/`PBXFileReference` entries — every new file needs `project.pbxproj` surgery. **Confirm your own new test names appear in your own run log before trusting a pass.**
  2. **Time-zone-dependent fixtures.** Any date fixture asserting a weekday, day boundary or calendar component pins its zone explicitly. A test that passes only where it was written is not a pin.
- **A plan's example tests are a floor, not the pin set.** If a mutant survives the tests written here, add the test that kills it and say so.
- Known flake, unrelated: ~8–12 `KeychainServiceTests` / `LinkedAccountStoreTests` / `MigrationTests` / `ProtectedDataGuardTests` failures on freshly created simulators (task #47). Report if seen; do not chase.

---

## File structure (locked by this plan)

```
Tithe/Models/Intention.swift                    ← NEW: the value + Territory + validation (Task 1)
Tithe/Services/IntentionStore.swift             ← NEW: App Group JSON (Task 2)
Tithe/Models/ScheduledOccurrence.swift          ← NEW: the record + Outcome + evaluator (Task 3)
Tithe/Services/ScheduledOccurrenceStore.swift   ← NEW: merge-never-overwrite + decode guard (Task 4)
Tithe/Services/OccurrenceReconciler.swift       ← NEW: enumeration, DST, watermark (Task 5)
Tithe/AppGroup.swift                            ← MODIFY: three keys (Tasks 2, 4, 5)
Tithe/OnboardingState.swift                     ← MODIFY: reset() purges both (Task 6)
Tithe/Screens/AuditHistoryView.swift            ← MODIFY: the capture card in ClarityHomeView (Task 7)
TitheTests/IntentionTests.swift                 ← NEW (Tasks 1, 2, 6)
TitheTests/ScheduledOccurrenceTests.swift       ← NEW (Tasks 3, 4, 5, 6)
scripts/ship-check.sh                           ← MODIFY: floor (Task 8)
```

---

### Task 1: `Intention` — the value the member authors

**Files:**
- Create: `Tithe/Screens/../Models/Intention.swift` → exact path `Tithe/Models/Intention.swift`
- Test: `TitheTests/IntentionTests.swift`
- Modify: `Tithe.xcodeproj/project.pbxproj` (both files — app target Sources for the model, test target Sources for the test)

- [ ] **Step 1: Write the failing tests**

```swift
import XCTest
@testable import Tithe

final class IntentionTests: XCTestCase {

    // MARK: Validation

    func testAnIntentionWithNoSentenceIsRefused() {
        var draft = Intention.fixture()
        draft.statement = "   \n  "
        XCTAssertEqual(draft.blocker, .statementEmpty,
                       "the statement is the member's own words — an intention without one is not member-authored")
    }

    func testAWindowThatEndsBeforeItStartsIsRefused() {
        let start = Date(timeIntervalSince1970: 36_000)
        let draft = Intention.fixture(windowStart: start, windowEnd: start.addingTimeInterval(-60))
        XCTAssertEqual(draft.blocker, .windowInverted)
    }

    func testACommitmentToNoDaysIsRefused() {
        let draft = Intention.fixture(days: [])
        XCTAssertEqual(draft.blocker, .noDays,
                       "a commitment to no days is not a commitment")
    }

    func testADayOutsideTheCalendarBandIsRefused() {
        let draft = Intention.fixture(days: [0, 3])
        XCTAssertEqual(draft.blocker, .dayOutOfBand,
                       "0 is not a weekday Calendar can produce; such a commitment could never be matched")
    }

    func testAValidIntentionHasNoBlocker() {
        XCTAssertNil(Intention.fixture().blocker)
    }

    // MARK: Lifecycle

    func testARetiredIntentionIsNotActive() {
        var intention = Intention.fixture()
        XCTAssertTrue(intention.isActive)
        intention.retiredAt = Date(timeIntervalSince1970: 1)
        XCTAssertFalse(intention.isActive,
                       "retired intentions are kept as history but are not the standing one")
    }

    // MARK: Territory is a persistence key

    func testTerritoryRawValuesAreFrozenPersistenceKeys() {
        // These strings are persisted inside a member's Intention. Renaming a
        // case silently orphans their intention — change this list only
        // alongside a migration.
        XCTAssertEqual(Territory.allCases.map(\.rawValue),
                       ["presence", "deepWork", "fitness", "relationships",
                        "followThrough", "wealth", "creativity", "rest"])
    }

    func testTerritoryOrderIsTheDeclarationOrder() {
        XCTAssertEqual(Territory.allCases.first, .presence)
        XCTAssertEqual(Territory.allCases.last, .rest,
                       "declaration order is the single source for display order (the TitheMethod.allCases precedent)")
    }
}

extension Intention {
    static func fixture(
        statement: String = "I want my evenings back so I can be present with my family.",
        territory: Territory = .presence,
        windowStart: Date = Date(timeIntervalSince1970: 64_800),      // 18:00 UTC
        windowEnd: Date = Date(timeIntervalSince1970: 72_000),        // 20:00 UTC
        days: Set<Int> = [2, 3, 4, 5, 6],                             // Mon–Fri, Calendar convention
        createdAt: Date = Date(timeIntervalSince1970: 1_760_000_000),
        retiredAt: Date? = nil
    ) -> Intention {
        Intention(statement: statement, territory: territory,
                  windowStart: windowStart, windowEnd: windowEnd,
                  days: days, createdAt: createdAt, retiredAt: retiredAt)
    }
}
```

- [ ] **Step 2: Add both files to the Xcode project, then run to verify it fails**

Add `Tithe/Models/Intention.swift` to the **app** target's Sources phase and `TitheTests/IntentionTests.swift` to the **TitheTests** target's Sources phase, mirroring how `Tithe/Models/AuditResult.swift` and `TitheTests/AuditResultStoreTests.swift` are registered. Run `plutil -lint Tithe.xcodeproj/project.pbxproj` and expect `OK`.

```bash
cd /Users/irelandmcgill/Tithe/.claude/worktrees/<lane> && \
export TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-clarity"
xcodebuild build-for-testing -scheme Tithe \
  -destination "platform=iOS Simulator,name=<YOUR OWN DEVICE>" \
  -derivedDataPath "$TITHE_DD" COMPILATION_CACHE_ENABLE_CACHING=NO \
  CODE_SIGNING_ALLOWED=NO 2>&1 | tail -20
```

Expected: `error: cannot find 'Intention' in scope` (and `'Territory'`). **If the build SUCCEEDS, the test file is not in the Sources phase** — fix that before continuing, or every test you write from here runs nowhere.

- [ ] **Step 3: Implement**

```swift
import Foundation

// MARK: - Intention

/// What the member wants their attention to build. The `statement` is theirs:
/// primary wherever an intention appears, never paraphrased, never truncated in
/// a comparison. The structured fields below exist so a later Review stage has
/// something to measure against — they do not replace the sentence (founder
/// ruling 2026-08-13, option B: free text PLUS a structured commitment).
///
/// The boundary this type holds: an intention says WHAT I want and WHEN I will
/// protect it. It does NOT hold shielded apps or the stake — those belong to
/// Terms, and a member changing either has not changed their intention.
///
/// MEMBER DATA — deletion inventory, task #42. Purged by
/// `OnboardingState.reset()`, the live account-deletion path (Task 6).
struct Intention: Codable, Equatable {

    /// Why an intention cannot be committed. `nil` means every guard is
    /// satisfied. Deliberately not named for failure (§3 avoid-list).
    enum Blocker: Equatable {
        case statementEmpty
        case windowInverted
        case noDays
        case dayOutOfBand
    }

    var statement: String
    var territory: Territory
    var windowStart: Date
    var windowEnd: Date
    /// Calendar/`DateComponents.weekday` convention, 1 = Sunday … 7 = Saturday,
    /// matching `StartingSchedule.swift:58-59`, `HomeView.swift:66`,
    /// `ScheduleOverviewRow.swift:104-107` and `TermsDraft.repeatDays`.
    /// `Calendar.component(.weekday:)` never returns 0, so a 0-based set
    /// produces a commitment no window can ever match.
    var days: Set<Int>
    var createdAt: Date
    /// Retired intentions are kept. Seeing what you wanted three months ago is
    /// part of the self-knowledge; deleting it would make the tab amnesiac.
    var retiredAt: Date?

    var isActive: Bool { retiredAt == nil }

    var blocker: Blocker? {
        if statement.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return .statementEmpty }
        if windowEnd <= windowStart { return .windowInverted }
        if days.isEmpty { return .noDays }
        if days.contains(where: { $0 < 1 || $0 > 7 }) { return .dayOutOfBand }
        return nil
    }
}

// MARK: - Territory

/// The suggested territories a member picks from. Suggested, not imposed — the
/// member's own `statement` is what carries meaning.
///
/// Declaration order is the single source for display order, the same rule
/// `TitheMethod.allCases` follows after this repo shipped three different
/// method orders on three consecutive screens.
///
/// Raw values are PERSISTENCE KEYS inside a member's saved intention. Renaming
/// a case orphans it silently; `testTerritoryRawValuesAreFrozenPersistenceKeys`
/// exists to make that a build-time conversation.
enum Territory: String, Codable, CaseIterable {
    case presence
    case deepWork
    case fitness
    case relationships
    /// Act-level by ruling. An earlier draft called this "Discipline —
    /// become someone who does what they said they would do"; §2.2 judges acts,
    /// never the person, and §3 bans discipline scores. A member may describe
    /// themselves however they like in `statement`; the product describes acts.
    case followThrough
    case wealth
    case creativity
    case rest
}
```

- [ ] **Step 4: Run — expect 8 tests passing**

```bash
export TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-clarity"
xcodebuild test-without-building -scheme Tithe \
  -destination "platform=iOS Simulator,name=<YOUR OWN DEVICE>" \
  -only-testing:TitheTests/IntentionTests -derivedDataPath "$TITHE_DD" 2>&1 | tail -20
```

Confirm all eight names appear in this log.

- [ ] **Step 5: Mutation-verify (name each mutant before applying)**

1. Remove the `days.isEmpty` guard → `testACommitmentToNoDaysIsRefused` must fail.
2. Change the band guard to `$0 < 0` → `testADayOutsideTheCalendarBandIsRefused` must fail.
3. Rename `case followThrough` to `case discipline` → the freeze test must fail and name it.

Revert each **by inverse edit**; confirm `git status --porcelain` shows only your intended work.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Models/Intention.swift TitheTests/IntentionTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(clarity): Intention — the sentence a member authors, plus the commitment underneath"
```

---

### Task 2: `IntentionStore` — one door to disk

**Files:**
- Create: `Tithe/Services/IntentionStore.swift`
- Modify: `Tithe/AppGroup.swift` (one key)
- Test (append): `TitheTests/IntentionTests.swift`
- Modify: `Tithe.xcodeproj/project.pbxproj`

- [ ] **Step 1: Add the key** in `AppGroup.Keys`, beside the other member-data keys:

```swift
/// The member's standing intention (Clarity Slice 1). MEMBER DATA —
/// purged by OnboardingState.reset(), the live account-deletion path.
static let clarityIntention = "tithe.clarity.intention"
```

- [ ] **Step 2: Write the failing tests** (append to `IntentionTests.swift`)

```swift
    // MARK: Store

    func testAnEmptyStoreReturnsNilNotABlankIntention() {
        let store = IntentionStore(defaults: Self.freshDefaults())
        XCTAssertNil(store.load(),
                     "no intention is nil — never a blank one the UI would render as the member's own words")
    }

    func testASavedIntentionLoadsBackIdentically() {
        let defaults = Self.freshDefaults()
        let store = IntentionStore(defaults: defaults)
        let intention = Intention.fixture(statement: "I want my mornings back for deep work.",
                                          territory: .deepWork)
        store.save(intention)
        XCTAssertEqual(store.load(), intention,
                       "every part of what the member wrote survives the trip")
    }

    func testACorruptBlobLoadsAsNilNotABlankIntention() {
        let defaults = Self.freshDefaults()
        defaults.set(Data("not json".utf8), forKey: AppGroup.Keys.clarityIntention)
        XCTAssertNil(IntentionStore(defaults: defaults).load(),
                     "a corrupt intention is no intention — never a blank one presented as theirs")
    }

    func testClearRemovesTheIntention() {
        let defaults = Self.freshDefaults()
        let store = IntentionStore(defaults: defaults)
        store.save(.fixture())
        store.clear()
        XCTAssertNil(store.load(),
                     "clear() is the deletion path — a survivor here is member data left standing")
    }

    private static func freshDefaults() -> UserDefaults {
        let name = "tithe.tests.intention.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }
```

- [ ] **Step 3: Run — expect `cannot find 'IntentionStore' in scope`**

- [ ] **Step 4: Implement**

```swift
import Foundation

// MARK: - IntentionStore

/// The one door between `Intention` and disk. Mirrors `AuditResultStore`:
/// App Group defaults, JSON, no observation. Injectable defaults so tests
/// never touch the real suite.
struct IntentionStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = AppGroup.defaults) {
        self.defaults = defaults
    }

    /// Refuses a blocked intention and reports why. THE STORE IS THE
    /// CHOKEPOINT, the way `startSession` is for Terms.
    ///
    /// `TermsDraft` is allowed to hold invalid intermediate states because it
    /// is not `Codable` and never reaches disk — it converts at commit, and
    /// the chokepoint guards it. `Intention` IS the persisted record, so an
    /// unguarded save writes a commitment with no days, or an inverted window,
    /// that Review can never match — and the member is shown a commitment that
    /// cannot be measured, with no error anywhere.
    @discardableResult
    func save(_ intention: Intention) -> Intention.Blocker? {
        if let blocker = intention.blocker { return blocker }
        var kept = all().map { existing -> Intention in
            // At most one un-retired intention. Saving a new active one retires
            // whatever was standing; the retired copy is KEPT.
            guard intention.isActive, existing.isActive else { return existing }
            var retired = existing
            retired.retiredAt = intention.createdAt
            return retired
        }
        kept.append(intention)
        guard let data = try? JSONEncoder().encode(kept) else { return nil }
        defaults.set(data, forKey: AppGroup.Keys.clarityIntention)
        return nil
    }

    /// Every intention the member has ever authored, oldest first.
    func all() -> [Intention] {
        guard let data = defaults.data(forKey: AppGroup.Keys.clarityIntention) else { return [] }
        return (try? JSONDecoder().decode([Intention].self, from: data)) ?? []
    }

    /// The standing intention: nil when none was ever saved, nil when the blob
    /// cannot be decoded, and nil when every stored intention is retired. A
    /// half-decoded intention rendered back as the member's own words is worse
    /// than none — §2.3, absence over false completeness.
    func load() -> Intention? {
        all().last(where: { $0.isActive })
    }

    func clear() {
        defaults.removeObject(forKey: AppGroup.Keys.clarityIntention)
    }
}
```

- [ ] **Step 5: Run — expect 12 tests passing in the file**

- [ ] **Step 6: Mutation-verify** — mutate **only the decode arm** to `?? Intention.fixture()`-style non-nil (use a literal `Intention(statement: "x", territory: .rest, windowStart: Date(), windowEnd: Date().addingTimeInterval(60), days: [1], createdAt: Date(), retiredAt: nil)`); `testACorruptBlobLoadsAsNilNotABlankIntention` must fail while `testAnEmptyStoreReturnsNilNotABlankIntention` stays green. The two arms must be independently covered — the audit lane shipped a store where only one was. Revert by inverse edit.

- [ ] **Step 7: Commit**

```bash
git add Tithe/Services/IntentionStore.swift Tithe/AppGroup.swift TitheTests/IntentionTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(clarity): IntentionStore — App Group persistence for the standing intention"
```

---

### Task 3: `ScheduledOccurrence` and the outcome rule

**Files:**
- Create: `Tithe/Models/ScheduledOccurrence.swift`
- Test: `TitheTests/ScheduledOccurrenceTests.swift`
- Modify: `Tithe.xcodeproj/project.pbxproj`

- [ ] **Step 1: Write the failing tests**

```swift
import XCTest
@testable import Tithe

final class ScheduledOccurrenceTests: XCTestCase {

    /// 1970-01-01, 09:00–11:00 UTC.
    private static let windowStart = Date(timeIntervalSince1970: 32_400)
    private static let windowEnd   = Date(timeIntervalSince1970: 39_600)

    private func session(
        from start: TimeInterval,
        to end: TimeInterval,
        outcome: SessionOutcome
    ) -> FocusSession {
        FocusSession(
            id: UUID(),
            startedAt: Date(timeIntervalSince1970: start),
            endedAt: Date(timeIntervalSince1970: end),
            durationSeconds: Int(end - start),
            targetDurationSeconds: Int(end - start),
            selectedAppNames: [],
            outcome: outcome,
            sessionIntent: nil,
            source: nil,
            fitnessAtRedirectStart: nil,
            fitnessAtUnlock: nil
        )
    }

    func testAWindowThatHasNotPassedIsPending() {
        let outcome = OccurrenceEvaluator.outcome(
            plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
            sessions: [], now: Date(timeIntervalSince1970: 36_000))
        XCTAssertEqual(outcome, .pending,
                       "a window is not judgeable until it has passed")
    }

    func testAPassedWindowWithNoSessionIsNotStarted() {
        let outcome = OccurrenceEvaluator.outcome(
            plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
            sessions: [], now: Date(timeIntervalSince1970: 50_000))
        XCTAssertEqual(outcome, .notStarted)
    }

    func testACompletedSessionOverlappingTheWindowIsKept() {
        let outcome = OccurrenceEvaluator.outcome(
            plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
            sessions: [session(from: 33_000, to: 38_000, outcome: .completed)],
            now: Date(timeIntervalSince1970: 50_000))
        XCTAssertEqual(outcome, .kept)
    }

    func testAnInterruptedSessionIsKeptNotEndedEarly() {
        let outcome = OccurrenceEvaluator.outcome(
            plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
            sessions: [session(from: 33_000, to: 34_000, outcome: .interrupted)],
            now: Date(timeIntervalSince1970: 50_000))
        XCTAssertEqual(outcome, .kept,
                       "a crash or an incoming call is not the member ending early — recording it as such blames them for something they did not do (§2.2)")
    }

    func testOnlyAMemberEndingEarlyRecordsEndedEarly() {
        let outcome = OccurrenceEvaluator.outcome(
            plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
            sessions: [session(from: 33_000, to: 34_000, outcome: .earlyExit)],
            now: Date(timeIntervalSince1970: 50_000))
        XCTAssertEqual(outcome, .endedEarly)
    }

    func testASessionEndingExactlyAtTheWindowStartDoesNotOverlap() {
        let outcome = OccurrenceEvaluator.outcome(
            plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
            sessions: [session(from: 20_000, to: 32_400, outcome: .completed)],
            now: Date(timeIntervalSince1970: 50_000))
        XCTAssertEqual(outcome, .notStarted,
                       "touching is not overlapping — a session that ended as the window opened protected none of it")
    }

    func testASettledOccurrenceKnowsItIsSettled() {
        var occurrence = ScheduledOccurrence(
            scheduleID: UUID(), date: Self.windowStart,
            plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
            outcome: .pending, evaluatedAt: nil)
        XCTAssertFalse(occurrence.isSettled)
        occurrence.outcome = .kept
        occurrence.evaluatedAt = Date(timeIntervalSince1970: 50_000)
        XCTAssertTrue(occurrence.isSettled)
    }
}
```

- [ ] **Step 2: Add both files to the project; run — expect `cannot find 'OccurrenceEvaluator' in scope`.** Again: a SUCCEEDING build here means the test file is not in the Sources phase.

- [ ] **Step 3: Implement**

```swift
import Foundation

// MARK: - ScheduledOccurrence

/// What happened to one committed window on one date. A RECORD, never a
/// consequence: nothing here charges, carries, notifies or nudges.
///
/// MEMBER DATA — deletion inventory, task #42. Purged by
/// `OnboardingState.reset()`, the live account-deletion path (Task 6).
struct ScheduledOccurrence: Codable, Equatable {
    var scheduleID: UUID
    /// Start-of-day for the date this occurrence belongs to.
    var date: Date
    var plannedStart: Date
    var plannedEnd: Date
    var outcome: Outcome
    var evaluatedAt: Date?

    /// A settled occurrence is never recomputed. See `OccurrenceMerge`.
    var isSettled: Bool { outcome != .pending && evaluatedAt != nil }
}

/// Deliberately not named for failure (§3 avoid-list). `notStarted` describes
/// what happened; "missed" would name a shortfall, which §2.2 forbids —
/// its own worked example is "7,000 of 10,000 steps delivered", never
/// "you only completed 7,000".
enum Outcome: String, Codable {
    case pending
    case kept
    case endedEarly
    case notStarted
}

// MARK: - OccurrenceEvaluator

enum OccurrenceEvaluator {

    /// The window's outcome, or `.pending` when it has not yet passed.
    ///
    /// Deliberately THRESHOLD-FREE — no "counts as kept if ≥70% overlap". Any
    /// threshold is a number we would invent, inside the one feature whose
    /// entire purpose is telling a member the truth about themselves (§2.3).
    ///
    /// `source` is deliberately NOT consulted: an ad-hoc session covering a
    /// committed window counts. The member committed to protecting that time,
    /// not to pressing a particular button.
    static func outcome(
        plannedStart: Date,
        plannedEnd: Date,
        sessions: [FocusSession],
        now: Date
    ) -> Outcome {
        guard now >= plannedEnd else { return .pending }

        // Strict inequalities: a session that ends exactly as the window opens
        // protected none of it.
        let overlapping = sessions.filter {
            $0.startedAt < plannedEnd && $0.endedAt > plannedStart
        }
        if overlapping.isEmpty { return .notStarted }

        // `.interrupted` is a system interruption — a crash, a call, a restart.
        // Folding it into `.endedEarly` would record the member as having quit
        // because the app fell over. They showed up; the system failed.
        if overlapping.contains(where: { $0.outcome == .completed || $0.outcome == .interrupted }) {
            return .kept
        }
        return .endedEarly
    }
}
```

- [ ] **Step 4: Run — expect 7 tests passing**

- [ ] **Step 5: Mutation-verify**

1. Drop `|| $0.outcome == .interrupted` → `testAnInterruptedSessionIsKeptNotEndedEarly` must fail.
2. Change `$0.endedAt > plannedStart` to `>=` → `testASessionEndingExactlyAtTheWindowStartDoesNotOverlap` must fail.
3. Change the `guard now >= plannedEnd` to `now >= plannedStart` → `testAWindowThatHasNotPassedIsPending` must fail.

Revert each by inverse edit.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Models/ScheduledOccurrence.swift TitheTests/ScheduledOccurrenceTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(clarity): ScheduledOccurrence and the threshold-free outcome rule"
```

---

### Task 4: the store, and the invariant that history is never rewritten

**Files:**
- Create: `Tithe/Services/ScheduledOccurrenceStore.swift`
- Modify: `Tithe/AppGroup.swift` (one key)
- Test (append): `TitheTests/ScheduledOccurrenceTests.swift`
- Modify: `Tithe.xcodeproj/project.pbxproj`

- [ ] **Step 1: Add the key**

```swift
/// What happened to each committed window (Clarity Slice 1). MEMBER DATA —
/// purged by OnboardingState.reset(), the live account-deletion path.
static let clarityOccurrences = "tithe.clarity.occurrences"
```

- [ ] **Step 2: Write the failing tests** (append)

```swift
    // MARK: Merge — a settled occurrence is never rewritten

    func testAnIncomingOccurrenceNeverOverwritesASettledOne() {
        let id = UUID()
        let day = Date(timeIntervalSince1970: 0)
        let settled = ScheduledOccurrence(scheduleID: id, date: day,
                                          plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
                                          outcome: .kept, evaluatedAt: Date(timeIntervalSince1970: 50_000))
        let contradicting = ScheduledOccurrence(scheduleID: id, date: day,
                                                plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
                                                outcome: .notStarted, evaluatedAt: Date(timeIntervalSince1970: 90_000))

        let merged = OccurrenceMerge.merged(existing: [settled], incoming: [contradicting])

        XCTAssertEqual(merged.count, 1)
        XCTAssertEqual(merged.first?.outcome, .kept,
                       "a record of what a member did must never acquire the ability to rewrite their history")
    }

    func testAnOccurrenceForANewDayIsAppended() {
        let id = UUID()
        let dayOne = Date(timeIntervalSince1970: 0)
        let dayTwo = Date(timeIntervalSince1970: 86_400)
        let first = ScheduledOccurrence(scheduleID: id, date: dayOne,
                                        plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
                                        outcome: .kept, evaluatedAt: Date(timeIntervalSince1970: 50_000))
        let second = ScheduledOccurrence(scheduleID: id, date: dayTwo,
                                         plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
                                         outcome: .notStarted, evaluatedAt: Date(timeIntervalSince1970: 140_000))

        let merged = OccurrenceMerge.merged(existing: [first], incoming: [second])

        XCTAssertEqual(merged.count, 2)
    }

    func testTwoSchedulesOnTheSameDayAreBothKept() {
        let day = Date(timeIntervalSince1970: 0)
        let morning = ScheduledOccurrence(scheduleID: UUID(), date: day,
                                          plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
                                          outcome: .kept, evaluatedAt: Date(timeIntervalSince1970: 50_000))
        let evening = ScheduledOccurrence(scheduleID: UUID(), date: day,
                                          plannedStart: Date(timeIntervalSince1970: 64_800),
                                          plannedEnd: Date(timeIntervalSince1970: 72_000),
                                          outcome: .notStarted, evaluatedAt: Date(timeIntervalSince1970: 80_000))

        let merged = OccurrenceMerge.merged(existing: [morning], incoming: [evening])

        XCTAssertEqual(merged.count, 2,
                       "identity is schedule AND day — two windows on one date are two records")
    }

    // MARK: Store

    func testAnEmptyOccurrenceStoreReturnsNoRecords() {
        XCTAssertTrue(ScheduledOccurrenceStore(defaults: Self.freshOccurrenceDefaults()).all().isEmpty,
                      "no history is an empty list — an empty history is a valid state, unlike a corrupt one")
    }

    func testRecordedOccurrencesLoadBackIdentically() {
        let defaults = Self.freshOccurrenceDefaults()
        let store = ScheduledOccurrenceStore(defaults: defaults)
        let occurrence = ScheduledOccurrence(scheduleID: UUID(), date: Date(timeIntervalSince1970: 0),
                                             plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
                                             outcome: .kept, evaluatedAt: Date(timeIntervalSince1970: 50_000))
        store.record([occurrence])
        XCTAssertEqual(store.all(), [occurrence])
    }

    func testACorruptHistoryIsNeverOverwritten() {
        let defaults = Self.freshOccurrenceDefaults()
        defaults.set(Data("not json".utf8), forKey: AppGroup.Keys.clarityOccurrences)
        let store = ScheduledOccurrenceStore(defaults: defaults)

        XCTAssertTrue(store.all().isEmpty, "an unreadable history reads as empty")

        store.record([ScheduledOccurrence(scheduleID: UUID(), date: Date(timeIntervalSince1970: 0),
                                          plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
                                          outcome: .kept, evaluatedAt: Date(timeIntervalSince1970: 50_000))])

        XCTAssertEqual(defaults.data(forKey: AppGroup.Keys.clarityOccurrences),
                       Data("not json".utf8),
                       "refusing to write over an unreadable history follows SessionStore.swift:121 — a decode failure must not become data loss")
    }

    private static func freshOccurrenceDefaults() -> UserDefaults {
        let name = "tithe.tests.occurrences.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }
```

- [ ] **Step 3: Run — expect `cannot find 'OccurrenceMerge' in scope`**

- [ ] **Step 4: Implement**

```swift
import Foundation

// MARK: - OccurrenceMerge

enum OccurrenceMerge {

    /// Existing records always win. An occurrence is identified by its schedule
    /// AND its date, so two windows on one day are two records.
    ///
    /// THIS IS THE LOAD-BEARING INVARIANT OF THE SLICE. This codebase has
    /// already shipped a bug where the foreground reconcile destroyed live
    /// state (P0-3, `reconcile()` wiping the fitness earn-back phase on every
    /// foreground). A record of what a member did must never acquire the
    /// ability to rewrite their history.
    static func merged(
        existing: [ScheduledOccurrence],
        incoming: [ScheduledOccurrence]
    ) -> [ScheduledOccurrence] {
        var result = existing
        for candidate in incoming {
            let alreadyRecorded = result.contains {
                $0.scheduleID == candidate.scheduleID && $0.date == candidate.date
            }
            if !alreadyRecorded { result.append(candidate) }
        }
        return result
    }
}

// MARK: - ScheduledOccurrenceStore

/// The one door between the occurrence record and disk.
///
/// Diverges from `IntentionStore` in one deliberate way: an unreadable blob
/// reads as an EMPTY list rather than nil, because no history is a valid state
/// — but the store then refuses to WRITE, so a decode failure can never become
/// silent data loss. This is the guard `SessionStore.swift:121` already carries
/// for the same reason.
final class ScheduledOccurrenceStore {
    private let defaults: UserDefaults
    private var loadFailed = false

    init(defaults: UserDefaults = AppGroup.defaults) {
        self.defaults = defaults
    }

    func all() -> [ScheduledOccurrence] {
        guard let data = defaults.data(forKey: AppGroup.Keys.clarityOccurrences) else { return [] }
        guard let decoded = try? JSONDecoder().decode([ScheduledOccurrence].self, from: data) else {
            loadFailed = true
            return []
        }
        return decoded
    }

    func record(_ incoming: [ScheduledOccurrence]) {
        let existing = all()
        guard !loadFailed else { return }
        let merged = OccurrenceMerge.merged(existing: existing, incoming: incoming)
        guard let data = try? JSONEncoder().encode(merged) else { return }
        defaults.set(data, forKey: AppGroup.Keys.clarityOccurrences)
    }

    func clear() {
        defaults.removeObject(forKey: AppGroup.Keys.clarityOccurrences)
        loadFailed = false
    }
}
```

- [ ] **Step 5: Run — expect 13 tests passing in the file**

- [ ] **Step 6: Mutation-verify**

1. In `merged`, replace the `alreadyRecorded` skip with an overwrite (`result.removeAll { … }; result.append(candidate)`) → `testAnIncomingOccurrenceNeverOverwritesASettledOne` must fail. **This is the most important mutant in the slice — quote its failure verbatim.**
2. Drop `&& $0.date == candidate.date` from the identity check → `testAnOccurrenceForANewDayIsAppended` must fail.
3. Remove the `guard !loadFailed` from `record` → `testACorruptHistoryIsNeverOverwritten` must fail.

Revert each by inverse edit.

- [ ] **Step 7: Commit**

```bash
git add Tithe/Services/ScheduledOccurrenceStore.swift Tithe/AppGroup.swift TitheTests/ScheduledOccurrenceTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(clarity): occurrence store — settled history is never rewritten"
```

---

### Task 5: enumeration, daylight saving, and the watermark

**Files:**
- Create: `Tithe/Services/OccurrenceReconciler.swift`
- Modify: `Tithe/AppGroup.swift` (one key)
- Test (append): `TitheTests/ScheduledOccurrenceTests.swift`
- Modify: `Tithe.xcodeproj/project.pbxproj`

- [ ] **Step 1: Add the key**

```swift
/// Last date the occurrence record was evaluated through (Clarity Slice 1).
/// On first run this is set to TODAY — the record begins when the feature
/// ships and never backfills. `SchemaV4.FocusSchedule` has no creation date,
/// and judging windows from before the feature existed would hold a member to
/// a commitment the app was not yet keeping.
static let clarityOccurrenceWatermark = "tithe.clarity.occurrenceWatermark"
```

- [ ] **Step 2: Write the failing tests** (append)

```swift
    // MARK: Enumeration

    /// Every calendar test pins its zone. A test that passes only in the zone
    /// it was written in is not a pin — this lane shipped one on 2026-08-13.
    private static func utc() -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    func testEnumerationYieldsOnlyDatesMatchingTheSchedulesWeekday() {
        let calendar = Self.utc()
        // 1970-01-01 was a Thursday (weekday 5).
        let from = Date(timeIntervalSince1970: 0)
        let through = Date(timeIntervalSince1970: 14 * 86_400)

        let thursdays = OccurrenceReconciler.datesNeedingOccurrences(
            scheduleDayOfWeek: 5, after: from, through: through, calendar: calendar)

        XCTAssertEqual(thursdays.count, 2, "two Thursdays fall strictly after day 0 and on/before day 14")
        for day in thursdays {
            XCTAssertEqual(calendar.component(.weekday, from: day), 5)
        }
    }

    func testEnumerationExcludesTheWatermarkDayItself() {
        let calendar = Self.utc()
        let thursday = Date(timeIntervalSince1970: 0)
        let dates = OccurrenceReconciler.datesNeedingOccurrences(
            scheduleDayOfWeek: 5, after: thursday, through: thursday, calendar: calendar)
        XCTAssertTrue(dates.isEmpty,
                      "the watermark day is already evaluated — re-enumerating it would re-judge settled history")
    }

    // MARK: Daylight saving

    func testAWindowThatDoesNotExistOnASpringForwardDayProducesNoOccurrence() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        // 2026-03-08: clocks jump 02:00 -> 03:00 in America/New_York.
        var components = DateComponents()
        components.year = 2026; components.month = 3; components.day = 8
        let day = calendar.date(from: components)!

        // A window nominally at 02:30, which does not exist on this date.
        let nominalStart = calendar.date(from: DateComponents(hour: 2, minute: 30))!
        let nominalEnd = calendar.date(from: DateComponents(hour: 2, minute: 45))!

        let window = OccurrenceReconciler.plannedWindow(
            on: day, startTime: nominalStart, endTime: nominalEnd, calendar: calendar)

        XCTAssertNil(window,
                     "§2.3 absence over invention — a window that could not have happened is not one a member failed to keep")
    }

    func testANormalDayProducesAWindowAtTheScheduledTime() {
        let calendar = Self.utc()
        var components = DateComponents()
        components.year = 2026; components.month = 6; components.day = 10
        let day = calendar.date(from: components)!
        let nominalStart = calendar.date(from: DateComponents(hour: 9, minute: 0))!
        let nominalEnd = calendar.date(from: DateComponents(hour: 11, minute: 0))!

        let window = OccurrenceReconciler.plannedWindow(
            on: day, startTime: nominalStart, endTime: nominalEnd, calendar: calendar)

        XCTAssertNotNil(window)
        XCTAssertEqual(calendar.component(.hour, from: window!.start), 9)
        XCTAssertEqual(calendar.component(.hour, from: window!.end), 11)
    }
```

- [ ] **Step 3: Run — expect `cannot find 'OccurrenceReconciler' in scope`**

- [ ] **Step 4: Implement**

```swift
import Foundation

// MARK: - OccurrenceReconciler

/// Turns enabled schedules into settled occurrences, once each.
///
/// Materialises BACKWARD from a watermark rather than forward at
/// schedule-creation time: forward materialisation drifts the moment a schedule
/// changes and leaves orphans when one is deleted.
enum OccurrenceReconciler {

    /// Start-of-day dates strictly after `after` and on or before `through`
    /// whose weekday matches the schedule's.
    ///
    /// `SchemaV4.FocusSchedule.dayOfWeek` is a single `Int` — one schedule is
    /// ONE weekday, not a set.
    static func datesNeedingOccurrences(
        scheduleDayOfWeek: Int,
        after: Date,
        through: Date,
        calendar: Calendar
    ) -> [Date] {
        var result: [Date] = []
        var cursor = calendar.startOfDay(for: after)
        let end = calendar.startOfDay(for: through)

        while cursor < end {
            guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
            if cursor > end { break }
            if calendar.component(.weekday, from: cursor) == scheduleDayOfWeek {
                result.append(cursor)
            }
        }
        return result
    }

    /// The concrete window for a scheduled time-of-day on a given date, or nil
    /// when that clock time does not exist on that date.
    ///
    /// Daylight saving, spring forward: the nominal time is skipped entirely by
    /// the calendar. §2.3 — absence over invention. A window that could not
    /// have happened is not a window a member failed to keep, so it produces no
    /// record at all rather than a `.notStarted` they could never have avoided.
    ///
    /// Fall back (the time occurs twice): `Calendar` returns the FIRST, which
    /// is what we want — the earlier of two identical clock readings is the one
    /// a member would have acted on.
    static func plannedWindow(
        on day: Date,
        startTime: Date,
        endTime: Date,
        calendar: Calendar
    ) -> (start: Date, end: Date)? {
        let dayComponents = calendar.dateComponents([.year, .month, .day], from: day)
        let startClock = calendar.dateComponents([.hour, .minute], from: startTime)
        let endClock = calendar.dateComponents([.hour, .minute], from: endTime)

        var startComponents = DateComponents()
        startComponents.year = dayComponents.year
        startComponents.month = dayComponents.month
        startComponents.day = dayComponents.day
        startComponents.hour = startClock.hour
        startComponents.minute = startClock.minute

        var endComponents = startComponents
        endComponents.hour = endClock.hour
        endComponents.minute = endClock.minute

        guard let start = calendar.date(from: startComponents),
              let end = calendar.date(from: endComponents),
              calendar.component(.hour, from: start) == startClock.hour,
              calendar.component(.hour, from: end) == endClock.hour
        else { return nil }

        return (start, end)
    }
}
```

> **Note on the nil check:** `Calendar.date(from:)` does not return nil for a skipped clock time — it snaps to the nearest valid instant. The `component(.hour,) == hour` re-read is what actually detects the skip, which is why it is there and must not be "simplified away".

- [ ] **Step 5: Run — expect 17 tests passing in the file**

- [ ] **Step 6: Mutation-verify**

1. Change `while cursor < end` so the watermark day is included → `testEnumerationExcludesTheWatermarkDayItself` must fail.
2. Remove the two `component(.hour,) ==` re-read guards → `testAWindowThatDoesNotExistOnASpringForwardDayProducesNoOccurrence` must fail.

Revert each by inverse edit.

- [ ] **Step 7: Commit**

```bash
git add Tithe/Services/OccurrenceReconciler.swift Tithe/AppGroup.swift TitheTests/ScheduledOccurrenceTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(clarity): occurrence enumeration, DST handling, watermark key"
```

---

### Task 6: deletion, on the path a member's tap actually runs

**Files:**
- Modify: `Tithe/OnboardingState.swift` (`reset()`)
- Modify: `Tithe/Services/OnboardingStore.swift` (`clear()`)
- Test (append): `TitheTests/IntentionTests.swift`

**Read this before writing the test.** `OnboardingStore.clear()` has **zero production callers** — every call site is in tests. The live path is `OnboardingState.reset()` (`Tithe/OnboardingState.swift:486`), called once, from `SettingsView.swift:436`, immediately after `authService.deleteAccount()`; and `AuthService.deleteAccount()` touches **no App Group defaults at all**. A pin on `clear()` alone proves nothing. This is documented as task #42, where `SettingsView.swift:445` promises deletion covers "session history, and all associated data" while several keys survive.

- [ ] **Step 1: Write the failing test**

```swift
    func testDeletingTheAccountPurgesTheIntentionAndTheRecord() {
        IntentionStore().save(.fixture())
        ScheduledOccurrenceStore().record([
            ScheduledOccurrence(scheduleID: UUID(), date: Date(timeIntervalSince1970: 0),
                                plannedStart: Date(timeIntervalSince1970: 32_400),
                                plannedEnd: Date(timeIntervalSince1970: 39_600),
                                outcome: .kept, evaluatedAt: Date(timeIntervalSince1970: 50_000))
        ])

        // reset() is what SettingsView:436 calls after deleteAccount().
        // clear() has no production callers, so pinning it alone pins nothing.
        OnboardingState().reset()

        XCTAssertNil(IntentionStore().load(),
                     "task #42: Delete Account must leave no intention standing")
        XCTAssertTrue(ScheduledOccurrenceStore().all().isEmpty,
                      "task #42: Delete Account must leave no record of a member's windows standing")
    }
```

- [ ] **Step 2: Run — expect both assertions to fail (the data survives)**

- [ ] **Step 3: Implement.** Add to `OnboardingState.reset()`, beside its existing purges:

```swift
        // task #42 — MEMBER DATA. Clarity Slice 1: the member's standing
        // intention and the record of what happened to their committed windows.
        IntentionStore().clear()
        ScheduledOccurrenceStore().clear()
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.clarityOccurrenceWatermark)
```

Add the same three lines to `OnboardingStore.clear()`'s inventory, with a comment noting `reset()` is the live path and this one exists for its own test suite.

- [ ] **Step 4: Run — expect PASS**

- [ ] **Step 5: Mutation-verify** — remove the three lines from **`reset()`** (the live path, not `clear()`); the test must fail naming #42. Revert by inverse edit.

- [ ] **Step 6: Commit**

```bash
git add Tithe/OnboardingState.swift Tithe/Services/OnboardingStore.swift TitheTests/IntentionTests.swift
git commit -m "fix(clarity): purge the intention and the record on Delete Account — task #42"
```

---

### Task 7: the capture card

**Files:**
- Modify: `Tithe/Screens/AuditHistoryView.swift` (`ClarityHomeView`, the three-card stack at ~:160-220)

**Scope discipline.** There is no comp for this card. Build it by following the **existing** Clarity card structure in that file exactly — same container, same tokens, same spacing rhythm as the audit-entry card. Do not invent geometry, and do not restructure the tab; this card is added alongside the existing three. A designed version needs a comp, which is a separate conversation.

- [ ] **Step 1: Read the existing cards.** Open `ClarityHomeView` and note how the audit-entry card composes its title, body and CTA, and which tokens it uses. Match it.

- [ ] **Step 2: Add the card.** When no active intention exists:

- Title: **What do you want your attention to build?**
- Body: one line explaining that the sentence is theirs, in the register the file's other cards use.
- CTA: **Name it**

When an active intention exists, the card shows `intention.statement` verbatim as its primary text, the window and days beneath it, and an affordance to revise or retire.

**Binding on this card (from the brand review):** any affordance to change a plan is **present unconditionally** — never surfaced only when a member's record looks short. A button that appears only when someone is falling behind *is* the judgment. This rule is written here because Review inherits it.

Statement text must never be paraphrased or truncated in a way that changes meaning; let it wrap.

- [ ] **Step 3: Verify in both appearances.** Build and screenshot the Clarity tab in light and espresso on your own simulator. The card must be legible in both. Attach both screenshots to your report.

- [ ] **Step 4: Commit**

```bash
git add Tithe/Screens/AuditHistoryView.swift
git commit -m "feat(clarity): the capture card — a member names what their attention is for"
```

---

### Task 8: gate

- [ ] **Step 1: Count the delta.** Sum the new test cases across `TitheTests/IntentionTests.swift` and `TitheTests/ScheduledOccurrenceTests.swift` in this lane's full diff. Read the current `MIN_IOS_TESTS` from `scripts/ship-check.sh` yourself rather than trusting any number written here. Raise it by exactly the delta, with a house comment naming the lane, the new tests, and the mutants that verified them.

- [ ] **Step 2: Run the gate under the house protocol.**
  - Acquire the keyed owner-file lock: write `lane=clarity-intention pid=$$ acquired=<ISO time>` to `~/.tithe-gate.lock`. **If it exists and names another lane, do not proceed** — poll until it clears (staleness is mtime >45 min AND no builds running). Never delete another lane's lock.
  - Lane-private `TITHE_DD`, per-run `/tmp` log path. The gate's iOS leg uses the shared `iPhone 17` — the one time that device is correct.
  - **A fresh worktree has no `backend/functions/node_modules`**, and the gate's backend leg fails with `jest: command not found` if so. Run `npm ci` there first.
  - **Verify your own new test names appear in the gate's own iOS log.**
  - Release the lock only after re-reading the owner file and confirming it still names your lane.

- [ ] **Step 3: Commit the floor and report.** Do not merge and do not push.

---

## Self-review

**Spec coverage:** `Intention` + validation → Task 1 · territory copy and act-level naming → Task 1 · store with corrupt→nil → Task 2 · `ScheduledOccurrence` + threshold-free outcome + `interrupted` → Task 3 · never-recompute invariant → Task 4 · watermark, one-weekday-per-schedule, `isEnabled`, DST → Task 5 · deletion on the live path → Task 6 · capture surface → Task 7 · gate → Task 8. **One spec item deliberately has no task:** the spec says a disabled schedule produces no occurrences — that guard belongs in the service that walks schedules, which Task 5's pure functions do not own. **Task 5's implementer must add the `isEnabled` filter at the call site that reads schedules and pin it**; it is called out here rather than left to be discovered.

**Placeholder scan:** none. Every step carries real code or an exact command. Task 7 names structure rather than geometry, deliberately and with the reason stated.

**Type consistency:** `Intention` / `Territory` / `Intention.Blocker` / `ScheduledOccurrence` / `Outcome` / `OccurrenceEvaluator.outcome` / `OccurrenceMerge.merged` / `OccurrenceReconciler.datesNeedingOccurrences` / `plannedWindow` / `IntentionStore` / `ScheduledOccurrenceStore` are used with identical names in every task. `Intention.fixture` is defined in Task 1's test file as a non-private extension and reused in Tasks 2 and 6. The three App Group keys — `clarityIntention`, `clarityOccurrences`, `clarityOccurrenceWatermark` — are added in Tasks 2, 4 and 5 respectively and referenced consistently.

**Known gap, stated rather than hidden:** no task wires the reconciler to a foreground trigger. That is deliberate — the scene-phase reconcile is where P0-3 happened, and attaching to it deserves its own task with its own review rather than being a step inside this plan. The record's plumbing lands here complete and tested; the trigger is the first task of Slice 2, along with the `isEnabled` filter's call site if Task 5 does not reach it.
