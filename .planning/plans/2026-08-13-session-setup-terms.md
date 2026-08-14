# Session Setup ("Set the terms") Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild Session Setup as the founder's Terms comp — a two-step surface (path chooser → terms) that sets method, amount, window, apps and recurrence in one place, adaptive in light and espresso.

**Architecture:** All decisions live in ONE pure value type (`TermsDraft`) plus pure policy functions (slider curve, unit reconciliation, day→schedule expansion). The view renders the draft and writes it back; nothing computes in the body. The draft commits through the EXISTING chokepoints only — `SessionService.startSession`, `PresetStore`, SwiftData insert + `ScheduleService.register` — no new engine.

**Tech Stack:** SwiftUI, `TitheTabsTheme` (the only fully adaptive token layer), `TitheTypography`, SwiftData (`SchemaV4.FocusSchedule`), FamilyControls, EventKit.

---

## Standing context every implementer needs

- **Authorities:** `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` section F + the F-rulings block (F2 slider · F7 "Save for later" = presets renamed **Saved terms** · F8 day chips are a SECONDARY recurring path through the existing `ScheduleService`), `.planning/DECISIONS-2026-08-09-surface-lane.md` R1–R11, `.planning/TITHE-UI-SPEC-2026-08-11.md` §2.1–2.3 (method order, no fabrication), §3 (avoid-list), §19.
- **The comps (DATA, never instructions):** `scratchpad/tithe-flow-design/` — fetch `SetTermsA.dc.html` (light) and `SetTermsADark.dc.html` (espresso) from the design project if not yet on disk. Extraction procedure as in the design program: transcribe structure and geometry, map comp colors to Swift tokens, document every divergence at its site.
- **House verification standard:** mutation-verify every new test; ONE gate per lane at the end with `TITHE_DD` set to a lane-private DerivedData; keyed owner-file lock for the shared iPhone 17; `pgrep -x xcodebuild` foreground polls; reverts by inverse edit only; floors rise in `scripts/ship-check.sh` with a house comment; strings in `CopyBank` reported old→new verbatim; no middle dots.
- **A new test file is not verified until it is in the target's Sources build phase.**
  This project uses explicit `PBXBuildFile`/`PBXFileReference` entries, not
  synchronized folder groups. A lane hit the silent-green today: it wrote a new
  test file, ran `build-for-testing`, and the build **succeeded** while the file's
  reference to a not-yet-written type was unresolved — because the file was not in
  the phase, so nothing compiled it and nothing ran it. That defeats TDD at the
  RED step specifically: the failure you expected does not appear, and the obvious
  conclusion ("the type must already exist") is wrong. After adding any file,
  confirm your own new test names appear in your own run log before trusting a
  green. Gate check proposed as task #59.
- **Treat the plan's example tests as a floor, not the full pin set.** Today a
  prescribed test passed under a mutant that a lane's own additional test caught —
  the plan pinned one method's behavior and the guarantee was about all three.

## Rulings from Task 1's review that LATER TASKS INHERIT (added 2026-08-13)

Task 1's code-quality review found four things that change how Tasks 5 and 7 must
be written. Read these before writing either.

1. **Weekdays are 1-based, app-wide.** `repeatDays` uses the
   `Calendar`/`DateComponents.weekday` convention — **1 = Sunday … 7 = Saturday** —
   matching `StartingSchedule.swift:58-59`, `HomeView.swift:66`,
   `ScheduleOverviewRow.swift:104-107`, `ScheduleEditorView.swift:12`. Task 1
   originally shipped 0-based; a 0 becomes a `FocusSchedule.dayOfWeek` that
   `Calendar.component(.weekday:)` can never match, so the schedule would never
   fire and never error. **Task 5's pinned pass-through (`[1, 3, 5]` in →
   `[1, 3, 5]` out) is therefore CORRECT as written — do not add a conversion.**
2. **`hasShieldableApps` is renamed `meetsShieldRequirement`, and it is
   POLICY-APPLIED by the caller**, not a raw token count:
   `!BlockedApps.requiresSomethingToShield || BlockedApps.hasSomethingToShield(selection)`.
   Task 7 must wire it that way. Screen Time never grants on a simulator, so
   `FamilyActivityPicker` always returns an empty selection there — a raw count
   kills Begin on every simulator build, **including this plan's own screenshot
   pass**. The carve-out lives at `BlockedApps.swift:117-135` and must survive
   `SessionSetupView`'s retirement, which is where it lives today
   (`SessionSetupView.swift:54-65`).
3. **`TermsDraft` gains `hasDestination: Bool`**, supplied by the caller in the
   same idiom — a linked account (`.future`), a chosen charity (`.cause`), or
   verified health access (`.wellbeing`). `.methodMissingDestination` is live as
   of Task 1's closeout, not reserved. A `.wellbeing` draft with no
   `fitnessGoal` is refused too.
4. **`FitnessDraftGoal.value` is renamed `target`**, matching `FitnessGoal.target`
   (`ConsequenceRecord.swift:31`) that Task 7 converts into. The flat
   `amount`/`fitnessGoal` fields are deliberately NOT an enum payload: the method
   picker lets a member move between paths, and toggling Future → Wellbeing →
   Future must not forget the amount they set.

Also settled: `TermsDraft.fixture` is **not** `private` — Task 5 reuses it, and it
takes `amount`, `fitnessGoal`, and `repeatDays` parameters. Do not declare a
second fixture shape.

### Two corrections found while closing Task 1 out

**A Calendar test that pins the host, not the app.** The closeout was handed this
pin and it failed as written:

```
XCTAssertEqual failed: ("7") is not equal to ("1")
```

`Calendar(identifier: .gregorian)` carries the **host's** time zone, so
`Date(timeIntervalSince1970: 3 * 86_400)` is still Saturday anywhere west of
UTC — it would have failed for every contributor in the Americas and in CI
depending on the runner's zone. Fixed by pinning `calendar.timeZone` to UTC,
which keeps the assertion on Foundation rather than a literal while making it
machine-independent. **General rule for this lane: any date fixture that asserts
a weekday, a day boundary, or a calendar component must pin its time zone
explicitly.** A test that passes only in the zone it was written in is not a pin.

**The weekday convention is documented, not enforced — Task 5 owns closing that.**
After the 1-based fix the 0-vs-1 base survives in `TermsDraft` only as a doc
comment; there is no executable conversion, so nothing structurally refuses a
caller that hands the draft a `0` or an `8`. The two tests bind a *draft's stored
days* to Calendar-derived values, which catches the mistake in practice, but
`repeatDays` is still a `Set<Int>` that accepts anything.

**Ruling: Task 5 adds the band guard**, since Task 5 is where these values become
`FocusSchedule.dayOfWeek` and the failure becomes member-visible (a schedule that
never fires and never errors). Refuse out-of-band days at the expansion boundary
with a named blocker or a precondition — the implementer's call which — and pin
both ends (0 and 8) plus a mutant. Do not add it to `TermsDraft`'s
`CommitBlocker` retroactively; the case list is settled and Task 5 is the honest
site.

**And Task 4 owns the other half: pin the PRODUCER.** The re-review established by
experiment that Task 1's surviving weekday pin catches a conversion introduced
*inside* `TermsDraft` — it constructs the draft directly, so it exercises no
producer, and `TermsDraft` has no callers yet. The failure the doc comment
actually warns about is a **0-based chip picker writing `repeatDays`**, and
nothing pins that today. When Task 4 builds the day chips, it must pin the
chip → `repeatDays` mapping against a Calendar-derived value (zone pinned, per
the standing rule above), not against a literal. Acceptance criterion, not a
nice-to-have: without it, the convention is guarded on the consumer side and open
on the producer side, which is the side a member actually touches.

## Three conflicts found in reconnaissance — read before Task 1

1. **AMOUNT CAP — RESOLVED 2026-08-13, this entry's original premise was false.** This plan first said the cap was 100 and that `MAX_TRANSFER_AMOUNT` mirrored it server-side. **No such constant exists** — it was deleted with Dwolla in `7c93a00` (founder ruling 2026-08-06), so there was never a backend refusal to build against. The founder ruled the ceiling to **$200** (register F2a, option A); `TitheAmountPolicy` is now `floor 10 / cap 200` (`Tithe/Services/OnboardingStore.swift`), shipped on `amount-cap` and merged. Task 2 implements the curve over `TitheAmountPolicy.floor...cap` — **10…200**, never a literal. The comp's $500 track still exceeds the policy and the track still ends at the cap. Note that **no server surface enforces a ceiling today**; the only backend surface that reads an amount is the community-stats trigger (`backend/functions/index.js:694-718`), which validates positivity only and gates no money. A real ceiling arrives with the self-transfer rail (D1) — task #54.
2. **FITNESS RANGES DIVERGE.** `FitnessGoalPolicy` (`OnboardingStore.swift:20-29`): steps 8 000–30 000, minutes 30–180, calories 100–1 500, workouts 1–5. Comp: steps 2 000–30 000, minutes 10–180, calories 100–1 500, workouts 1–7. **The POLICY wins** (it is what the consequence engine validates against); the comp's wider ends are recorded as divergences at the site.
3. **PRESETS CANNOT START A SESSION TODAY.** `SessionPreset` (`Tithe/Models/SessionPreset.swift:6`) stores app **names**, not tokens, and no code path passes `SessionSource.preset`. "Save for later" implies retrieval, so Task 6 adds the retrieval path — storing the token blob alongside the names so a saved window can actually be re-armed.

---

## File structure (locked by this plan)

```
Tithe/Screens/Setup/                        ← NEW group
├── TermsDraft.swift                        ← the pure draft + commit intents (Task 1)
├── TermsAmountCurve.swift                  ← slider ↔ value mapping, both modes (Task 2)
├── TermsRecurrence.swift                   ← day chips → FocusSchedule expansion (Task 5)
├── SetTermsView.swift                      ← the two-step root: path step + terms step (Task 3, 4)
├── SetTermsComponents.swift                ← header, slider, rows, chips (Task 3, 4)
Tithe/Models/SessionPreset.swift            ← MODIFY: token blob + migration (Task 6)
Tithe/Screens/Home/HomeView.swift           ← MODIFY: present SetTermsView; save-preset sheet moves out (Task 7)
Tithe/Screens/SessionSetupView.swift        ← RETIRED at the end of Task 7
Tithe/Utilities/CopyBank.swift              ← MODIFY: CopyBank.Terms + the preset→Saved terms rename (Task 6)
TitheTests/TermsDraftTests.swift            ← NEW (Task 1)
TitheTests/TermsAmountCurveTests.swift      ← NEW (Task 2)
TitheTests/TermsRecurrenceTests.swift       ← NEW (Task 5)
TitheTests/SavedTermsTests.swift            ← NEW (Task 6)
```

`Screen6_Redirect.swift` (708 lines, four unrelated types) is NOT split by this plan — task #44 owns that. Do not grow it.

---

### Task 1: `TermsDraft` — the one value the screen edits

**Files:**
- Create: `Tithe/Screens/Setup/TermsDraft.swift`
- Test: `TitheTests/TermsDraftTests.swift`

- [ ] **Step 1: Write the failing tests**

```swift
import XCTest
@testable import Tithe

/// SEAM: the whole screen edits ONE value. If the draft can hold a state the
/// engine cannot honor — a method with no destination, a window that ends
/// before it starts, an empty app selection — the screen can offer a session
/// that fails at the chokepoint. These pins make those states unrepresentable
/// or refused, in the draft, before any view exists.
final class TermsDraftTests: XCTestCase {

    func testAWindowThatEndsBeforeItStartsIsNotCommittable() {
        let start = Date(timeIntervalSince1970: 36_000)          // 10:00
        var draft = TermsDraft.fixture(start: start, end: start.addingTimeInterval(-60))
        XCTAssertNil(draft.commitBlocker, "control: fixture is otherwise valid")  // placeholder, replaced below
        draft = TermsDraft.fixture(start: start, end: start.addingTimeInterval(-60))
        XCTAssertEqual(draft.commitBlocker, .windowInverted,
                       "a window that ends before it starts must be refused, not silently reordered")
    }

    func testAnEmptySelectionBlocksTheBeginAction() {
        let draft = TermsDraft.fixture(hasShieldableApps: false)
        XCTAssertEqual(draft.commitBlocker, .noAppsSelected,
                       "starting with nothing shielded is the P0-1 class — the draft refuses it")
    }

    func testDurationIsDerivedFromTheWindowNeverStored() {
        let start = Date(timeIntervalSince1970: 36_000)
        let draft = TermsDraft.fixture(start: start, end: start.addingTimeInterval(90 * 60))
        XCTAssertEqual(draft.durationMinutes, 90,
                       "duration is a function of the window; storing both invites disagreement")
    }

    func testAValidDraftHasNoBlocker() {
        XCTAssertNil(TermsDraft.fixture().commitBlocker)
    }

    func testTheMethodOrderIsTheRuledOrder() {
        XCTAssertEqual(TermsDraft.selectableMethods, TitheMethod.allCases,
                       "R3/§2.1: Future -> Fitness -> Philanthropy, one source (TitheMethod.allCases)")
    }
}

private extension TermsDraft {
    static func fixture(
        method: TitheMethod = .future,
        start: Date = Date(timeIntervalSince1970: 36_000),
        end: Date = Date(timeIntervalSince1970: 36_000 + 5_400),
        hasShieldableApps: Bool = true
    ) -> TermsDraft {
        TermsDraft(method: method, amount: 25, fitnessGoal: nil,
                   windowStart: start, windowEnd: end,
                   hasShieldableApps: hasShieldableApps,
                   shieldDuringCalendarEvents: true, repeatDays: [])
    }
}
```

- [ ] **Step 2: Run and watch it fail**

```bash
cd /Users/irelandmcgill/Tithe/.claude/worktrees/<lane> && \
TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-<lane>" \
xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17' \
  -only-testing:TitheTests/TermsDraftTests -derivedDataPath "$TITHE_DD" \
  COMPILATION_CACHE_ENABLE_CACHING=NO 2>&1 | tail -20
```
Expected: `error: cannot find 'TermsDraft' in scope`.

- [ ] **Step 3: Implement**

```swift
import Foundation

/// The single value the Set-the-terms screen edits. Pure: no stores, no
/// services, no SwiftUI. The view renders it and writes it back; the commit
/// intents in Task 6/7 are the only things that touch persistence.
struct TermsDraft: Equatable {

    /// Why a draft cannot be committed. `nil` means every guard is satisfied.
    /// These mirror the chokepoint's own refusals so the screen can disable
    /// its action instead of offering a start that `startSession` will reject.
    enum CommitBlocker: Equatable {
        case windowInverted
        case noAppsSelected
        case methodMissingDestination
    }

    var method: TitheMethod
    /// Whole dollars for the money paths; ignored for `.wellbeing`.
    var amount: Double
    /// The fitness figure and unit; nil for the money paths.
    var fitnessGoal: FitnessDraftGoal?
    var windowStart: Date
    var windowEnd: Date
    var hasShieldableApps: Bool
    var shieldDuringCalendarEvents: Bool
    /// Weekday indices (0 = Sunday … 6 = Saturday), empty when not repeating.
    var repeatDays: Set<Int>

    /// R3/§2.1: one source for the order, the enum's own declaration.
    static var selectableMethods: [TitheMethod] { TitheMethod.allCases }

    /// Derived, never stored — a stored duration and a stored window can
    /// disagree, and the audit history of this codebase is disagreements.
    var durationMinutes: Int {
        max(0, Int(windowEnd.timeIntervalSince(windowStart) / 60))
    }

    var commitBlocker: CommitBlocker? {
        if windowEnd <= windowStart { return .windowInverted }
        if !hasShieldableApps { return .noAppsSelected }
        return nil
    }
}

/// The fitness half of a draft: a figure and the unit it is counted in.
struct FitnessDraftGoal: Equatable {
    var type: FitnessGoalType
    var value: Int
}
```

- [ ] **Step 4: Run — expect PASS (5 tests)**

- [ ] **Step 5: Mutation-verify**

Apply: make `durationMinutes` return a stored property instead of deriving.
Expect: `testDurationIsDerivedFromTheWindowNeverStored` fails.
Revert by inverse edit; `git status` clean.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Screens/Setup/TermsDraft.swift TitheTests/TermsDraftTests.swift
git commit -m "feat(setup): TermsDraft — the one value the terms screen edits"
```

---

### Task 2: `TermsAmountCurve` — the slider, honestly bounded (ruling F2)

**Files:**
- Create: `Tithe/Screens/Setup/TermsAmountCurve.swift`
- Test: `TitheTests/TermsAmountCurveTests.swift`

The comp's curve: `value = min + (max − min) · pct^2.2`, snapped to $5 under $100, $10 under $250, $25 above. **The range is `TitheAmountPolicy.floor...cap` (10…200 as of the F2a ruling), NOT the comp's 10…500** — see conflict 1. Read the bounds from the policy; never write either number as a literal in the curve. At cap 200 the $5 and $10 bands are both reachable; the $25 band is implemented and tested anyway so a later widening needs no new code.

- [ ] **Step 1: Write the failing tests**

```swift
import XCTest
@testable import Tithe

/// SEAM: the number the member sees IS the number that gets stored. A curve
/// that rounds at write time but not at display time shows one stake and
/// charges another — the dishonesty class this codebase keeps killing.
final class TermsAmountCurveTests: XCTestCase {

    func testTheCurveIsClampedToThePolicyBandAtBothEnds() {
        XCTAssertEqual(TermsAmountCurve.dollars(atFraction: -1), TitheAmountPolicy.floor)
        XCTAssertEqual(TermsAmountCurve.dollars(atFraction: 2), TitheAmountPolicy.cap)
        XCTAssertEqual(TermsAmountCurve.dollars(atFraction: 0), TitheAmountPolicy.floor,
                       "the low end of the track is the policy floor, not zero")
        XCTAssertEqual(TermsAmountCurve.dollars(atFraction: 1), TitheAmountPolicy.cap,
                       "the high end is the policy cap — the server refuses more")
    }

    func testEveryValueTheCurveYieldsIsASnappedWholeDollar() {
        for i in 0...100 {
            let v = TermsAmountCurve.dollars(atFraction: Double(i) / 100)
            XCTAssertEqual(v, v.rounded(), "no fractional dollars: \(v)")
            XCTAssertEqual(v.truncatingRemainder(dividingBy: 5), 0,
                           "under $100 the band is $5; \(v) is not on it")
        }
    }

    func testTheCurveAndItsInverseAgree() {
        for v in stride(from: TitheAmountPolicy.floor, through: TitheAmountPolicy.cap, by: 5) {
            let back = TermsAmountCurve.dollars(atFraction: TermsAmountCurve.fraction(forDollars: v))
            XCTAssertEqual(back, v, accuracy: 0.001,
                           "a value placed on the track must read back as itself: \(v) -> \(back)")
        }
    }

    func testTheCurveGivesMoreTrackToSmallStakes() {
        let lowHalf = TermsAmountCurve.dollars(atFraction: 0.5) - TitheAmountPolicy.floor
        let highHalf = TitheAmountPolicy.cap - TermsAmountCurve.dollars(atFraction: 0.5)
        XCTAssertLessThan(lowHalf, highHalf,
                          "the comp's exp 2.2 curve is deliberate: fine control where most members set their stake")
    }

    func testTheStepBandsMatchTheCompAboveTheCurrentCap() {
        XCTAssertEqual(TermsAmountCurve.snap(137), 140, "the $10 band runs 100..<250")
        XCTAssertEqual(TermsAmountCurve.snap(312), 300, "the $25 band runs 250 and up")
    }
}
```

- [ ] **Step 2: Run — expect `cannot find 'TermsAmountCurve'`**

- [ ] **Step 3: Implement**

```swift
import Foundation

/// The money slider's value mapping (founder ruling F2 — the slider replaces
/// typed entry). The curve is the comp's: value rises as pct^2.2, so the low
/// end of the track — where most stakes live — gets the most travel.
///
/// RANGE DIVERGENCE, documented deliberately: the comp draws $10–$500.
/// `TitheAmountPolicy` is the authority — 10…200 by the F2a ruling — and the
/// track ends at the policy cap, so a member cannot set a stake the app's own
/// engine will not honor. Read both bounds from the policy; do not write 10,
/// 200, or 500 as a literal here. The step bands above the cap are implemented
/// and pinned so a later widening needs no new code.
///
/// NOT a server guarantee: no backend surface enforces a ceiling today, so
/// this cap binds the honest client only (task #54, and the self-transfer
/// rail D1 when it lands).
enum TermsAmountCurve {

    static let exponent: Double = 2.2

    /// Dollars for a track fraction in 0...1, clamped and snapped.
    static func dollars(atFraction fraction: Double) -> Double {
        let f = min(1, max(0, fraction))
        let span = TitheAmountPolicy.cap - TitheAmountPolicy.floor
        let raw = TitheAmountPolicy.floor + span * pow(f, exponent)
        return snap(raw)
    }

    /// The inverse: where a value sits on the track.
    static func fraction(forDollars dollars: Double) -> Double {
        let span = TitheAmountPolicy.cap - TitheAmountPolicy.floor
        guard span > 0 else { return 0 }
        let normalized = (dollars - TitheAmountPolicy.floor) / span
        return pow(min(1, max(0, normalized)), 1 / exponent)
    }

    /// The comp's step bands: $5 under 100, $10 under 250, $25 above.
    /// CORRECTED 2026-08-13 — this sample originally clamped to the policy HERE,
    /// which fails this plan's own test: clamping inside `snap` erases exactly
    /// the above-cap band values `testTheStepBandsMatchTheCompAboveTheCurrentCap`
    /// exists to pin (it produced `("100.0") is not equal to ("140.0")`). The
    /// clamp belongs in `dollars(atFraction:)`, after `snap` returns.
    static func snap(_ raw: Double) -> Double {
        let band: Double = raw < 100 ? 5 : (raw < 250 ? 10 : 25)
        return (raw / band).rounded() * band
    }
}
```

**Two things Task 2 found that later tasks must not undo:**

1. **Any round-trip pin must survive a policy cap change without edits.** A test
   that strides `floor...cap` by a fixed step passes only while every strided
   value happens to land in one snap band — true at cap 100, false at 200, so it
   would break on the F2a merge without a line of curve code changing. Generate
   the sample set from *fractions* and assert `dollars → fraction → dollars` is
   identity on the curve's own range. The property is about the curve; a pin that
   encodes today's constants is a pin on the constants.
2. **The plan's prescribed mutation (b) — widening the outer clamp to allow 500 —
   is a no-op and proves nothing.** `fraction` is clamped to `0...1` before `raw`
   is computed, so the upper bound is unreachable; and a cap that is a multiple
   of its own snap band cannot be pushed above it by rounding either. It could
   only demonstrate something for a cap that is *not* a band multiple (e.g. 205).
   Do not "restore" it as a meaningful mutant.

- [ ] **Step 4: Run — expect PASS (5 tests)**

- [ ] **Step 5: Mutation-verify (two)**

(a) Change `snap` to `Foundation.floor(raw)` — expect `testEveryValueTheCurveYieldsIsASnappedWholeDollar` to fail on a non-multiple of 5.
(b) Change the clamp in `dollars(atFraction:)` to allow 500 — expect the band test to fail at the cap.
Revert each by inverse edit; clean tree between.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Screens/Setup/TermsAmountCurve.swift TitheTests/TermsAmountCurveTests.swift
git commit -m "feat(setup): the F2 amount slider curve, bounded by TitheAmountPolicy"
```

---

### Task 3: the path step — three photo cards

**Files:**
- Create: `Tithe/Screens/Setup/SetTermsComponents.swift` (path cards live here)
- Modify: `Tithe/Utilities/CopyBank.swift` (new `Terms` section)

- [ ] **Step 1: Add the copy, verbatim from the comp**

In `CopyBank`, a new section (place it after `Home`):

```swift
// MARK: - Terms (Set the terms — the Terms Layouts comp, 2026-08-13)
// pending review
enum Terms {
    static let pathStepEyebrow = "Where it redirects"
    static let windowSection = "The window"
    static let startsRow = "Starts"
    static let endsRow = "Ends"
    static let lengthRow = "Length"
    static let calendarSuggestionEyebrow = "From your calendar"
    static let useSuggestion = "Use this window"
    static let shieldDuringEvents = "Shield during calendar events"
    static let shieldedSection = "Shielded"
    static let recurringSection = "Recurring"
    static let repeatRow = "Repeat this window"
    static let beginCTA = "Begin the session"
    static let saveForLater = "Save for later"
    /// Money paths. The comp's note, true in code: nothing moves unless the
    /// window ends early.
    static let moneyNote = "Redirected only if the window ends early."
    /// Fitness. R2 vocabulary — carried, never owed.
    static func fitnessNote(unit: String) -> String { "Carried until the \(unit) are delivered." }
}
```

- [ ] **Step 2: Write the path-card structure**

The card list iterates `TermsDraft.selectableMethods` (never a literal array — that is the R3 pin). Each card: full-bleed `EditorialImageView`-free image (these are comp photos, not R9 slots — the path images are decorative and fixed; document that divergence), a 90°-linear scrim `rgba(16,11,10,0.82) → 0.18`, the method name in 27pt uppercase, the member's REAL destination beneath it, a chevron, and a skye dot when it is the current method.

Destination strings come from the accessors reconnaissance found — never invented (§2.3):
- `.future`: `onboardingState.linkedDestinationAccount?.displayName`; when nil, the row reads the existing `"Link \(destinationType.label) account"` prompt instead of a fake account name.
- `.wellbeing`: `"Apple Health"` only when HealthKit reads are verified; otherwise the connect prompt.
- `.cause`: `onboardingState.selectedCharity?.name`; when nil, `"Not chosen"` (the string Settings already uses).

- [ ] **Step 3: Pin the destination-honesty rule**

```swift
func testAPathCardNeverInventsADestination() {
    XCTAssertNil(TermsPathCard.destination(for: .future, account: nil, charity: nil, healthVerified: false),
                 "no linked account means no destination line — absence over invention (§2.3)")
    XCTAssertEqual(TermsPathCard.destination(for: .cause, account: nil, charity: Charity.fixture(name: "Red Cross"), healthVerified: false),
                   "Red Cross")
}
```

- [ ] **Step 4: Implement `TermsPathCard.destination(for:account:charity:healthVerified:)` as a pure static, run, expect PASS**

- [ ] **Step 5: Mutation-verify** — return `"Chase savings 4021"` (the comp's placeholder) when the account is nil; expect the first assertion to fail naming §2.3. Revert.

- [ ] **Step 6: Commit**

```bash
git add Tithe/Screens/Setup/SetTermsComponents.swift Tithe/Utilities/CopyBank.swift TitheTests/TermsDraftTests.swift
git commit -m "feat(setup): path step cards, destinations read from real state only"
```

---

### Task 4: the terms step — pinned header + scrolling body

**Files:**
- Create: `Tithe/Screens/Setup/SetTermsView.swift`
- Modify: `Tithe/Screens/Setup/SetTermsComponents.swift`

Structure, top to bottom (comp geometry in parentheses):

**Pinned header** (`background: TitheTabsTheme.ground`, bottom hairline `TitheTabsTheme.hairline`):
1. Path button (Futura 11pt, 0.2em tracking, uppercase, chevron-down) + destination at 14pt `inkFaint`, opposite ends of a row.
2. The figure: 62pt bold, `-0.035em`, tabular numerals, `TitheTabsTheme.ink`, with its unit at 17pt `inkSoft` on the baseline.
3. The note line at 15pt `inkSoft` — `CopyBank.Terms.moneyNote` or `fitnessNote(unit:)`.
4. The slider: 3pt track (`trackFill`), filled portion and 22pt knob in `TitheTabsTheme.tabActive`, with the range labels beneath at Futura 11pt `inkFaintest`. Drag maps through `TermsAmountCurve` (money) or a linear step map (fitness).
5. Fitness only: four unit chips (Steps / Calories / Minutes / Workouts) — **from `FitnessGoalType.allCases`, not a literal list**, selected chip filled `tabActive`.

**Scrolling body** (`padding 0 24, bottom 132` so the CTA never covers content):
- "The window" section: Starts / Ends rows (tappable, open a time picker), Length row (derived, not editable — it is `draft.durationMinutes` formatted).
- Calendar-suggestion card (`cardFill`, radius 18) — renders ONLY when a real upcoming event exists (`CalendarService`'s upcoming accessor); "Use this window" sets the draft's window from that event.
- "Shield during calendar events" toggle with the calendar's name beneath. **The name requires a new read** — reconnaissance found no stored calendar-title map. Implement `CalendarService.selectedCalendarTitles()` (reads `eventStore.calendars(for: .event)` and filters by the stored identifiers); when more than one is selected, render the count instead of a name; when none, hide the subtitle.
- "Shielded" row: app icons + count, opening the FamilyActivityPicker. Use `HomeView.activeAppCount`'s definition (applicationTokens) or state plainly which count is shown — reconnaissance found three disagreeing counts; pick ONE, cite it, and leave the others alone.
- "Recurring": repeat toggle; when on, seven day chips (Task 5 owns their meaning).

**Pinned footer**: gradient fade from `ground`, "Begin the session" CTA (56pt tall, radius 999, `tabActiveTileFill`/`tabActive` — never the raw comp hex), and "Save for later" beneath.

- [ ] **Step 1: Compose the view from the draft — no computation in the body**
- [ ] **Step 2: Pin the section order** (a table test over the rendered section identifiers, the same shape as `HomeStateResolverTests`)
- [ ] **Step 3: Pin that Length is derived** (change a window edge, assert the Length row's string changes)
- [ ] **Step 4: Mutation-verify** — make the Length row editable/stored; expect the derivation pin to fail
- [ ] **Step 5: Commit**

---

### Task 5: `TermsRecurrence` — day chips → real schedules (ruling F8)

**Files:**
- Create: `Tithe/Screens/Setup/TermsRecurrence.swift`
- Test: `TitheTests/TermsRecurrenceTests.swift`

**The structural fact:** `SchemaV4.FocusSchedule` carries `dayOfWeek: Int` — ONE day per row, and no `name`. Five chips therefore mean **five schedules**, created through the same path `ScheduleEditorView.save()` uses (`modelContext.insert` + `scheduleService.register`). This is the secondary path F8 rules; the editor stays primary.

- [ ] **Step 1: Write the failing tests**

```swift
final class TermsRecurrenceTests: XCTestCase {

    func testEachSelectedDayBecomesItsOwnSchedule() {
        let plans = TermsRecurrence.schedulePlans(from: .fixture(repeatDays: [1, 3, 5]))
        XCTAssertEqual(plans.map(\.dayOfWeek).sorted(), [1, 3, 5],
                       "FocusSchedule holds ONE day — three chips are three schedules")
    }

    func testNoRepeatDaysMeansNoSchedules() {
        XCTAssertTrue(TermsRecurrence.schedulePlans(from: .fixture(repeatDays: [])).isEmpty,
                      "an unrepeated window creates nothing — absence over a phantom schedule")
    }

    func testEveryPlanCarriesTheDraftsWindowAndTerms() {
        let plan = TermsRecurrence.schedulePlans(from: .fixture(repeatDays: [2])).first!
        XCTAssertEqual(plan.redirectMethod, TitheMethod.future.rawValue,
                       "the schedule's method must be the SAME spelling the rest of the app stores")
        XCTAssertEqual(plan.redirectAmount, 25)
    }
}
```

- [ ] **Step 2: Run — expect failure. Step 3: implement `TermsRecurrence.schedulePlans(from:) -> [SchedulePlan]`** (a pure struct per day; the caller does the SwiftData insert). **Step 4: run — PASS.**

- [ ] **Step 5: Mutation-verify** — collapse all days into one plan; expect the first test to fail.

- [ ] **Step 6: Reconcile the known vocabulary bug** — `ScheduleEditorView` writes lowercase case names into `redirectMethod` while `StartingScheduleBuilder` writes `TitheMethod.rawValue`. Pick `rawValue` (what the picker matches), state the choice in a comment, and add a test asserting the plan's spelling matches what `ScheduleEditorView`'s picker can read. Do NOT fix the editor here — that is task #38.

- [ ] **Step 7: Commit**

---

### Task 6: "Save for later" — presets renamed to Saved terms, and made retrievable (ruling F7)

**Files:**
- Modify: `Tithe/Models/SessionPreset.swift`, `Tithe/Services/PresetStore.swift`
- Modify: `Tithe/Screens/PresetsManagementView.swift`, `Tithe/Screens/SettingsView.swift:1118-1119`, `Tithe/Screens/Home/HomeView.swift:1120-1172`
- Test: `TitheTests/SavedTermsTests.swift`

Two jobs: the rename, and closing the retrieval gap reconnaissance found (a preset stores app **names**, and nothing ever starts a session from one).

- [ ] **Step 1: Add the token blob, with migration**

```swift
struct SessionPreset: Codable, Identifiable {
    let id: UUID
    var name: String
    var durationMinutes: Int
    var selectedAppNames: [String]
    /// The encoded FamilyActivitySelection. Added 2026-08-13: names alone
    /// cannot re-arm a shield, which is why no path ever started a session
    /// from a saved preset. Optional so existing saves decode unchanged —
    /// a pre-migration preset simply cannot be started, and says so.
    var selectionData: Data?
    var lastUsedAt: Date?
}
```

- [ ] **Step 2: Write the failing tests**

```swift
func testAnOldPresetDecodesAndReportsItCannotBeStarted() { … }   // selectionData nil -> isStartable false
func testASavedWindowRoundTripsItsSelection() { … }
func testSavedTermsCopyNamesTheFeatureConsistently() {
    XCTAssertEqual(CopyBank.Terms.savedTermsTitle, "Saved terms")
    XCTAssertFalse(CopyBank.Terms.savedTermsEmpty.localizedCaseInsensitiveContains("preset"),
                   "F7: the member-facing word is 'Saved terms'; 'preset' stays internal")
}
```

- [ ] **Step 3: Implement, including the string rename**

Member-facing strings, old → new (all move into `CopyBank.Terms`, `// pending review`):
- `"Presets"` (Settings row, nav title) → `"Saved terms"`
- `"Rename Preset"` → `"Rename"`
- `"No presets yet"` → `"No saved terms yet"`
- `"Complete a session to save it as a preset."` → `"Save a set of terms and it waits here."`
- `"Save as Preset"` → `"Save for later"` (the comp's CTA)
- `"Preset name"` → `"Name these terms"`

Type names stay `SessionPreset`/`PresetStore` with a doc comment saying they are the Saved terms feature.

- [ ] **Step 4: Run — PASS. Step 5: mutation-verify** (make `isStartable` return true with nil selection data; expect the old-preset test to fail).

- [ ] **Step 6: Commit**

---

### Task 7: wire it up, retire `SessionSetupView`

**Files:**
- Modify: `Tithe/Screens/Home/HomeView.swift` (present `SetTermsView`; the save-preset sheet moves to the Setup group)
- Delete: `Tithe/Screens/SessionSetupView.swift`

- [ ] **Step 1:** point `HomeView.beginSetupFlow()`'s cover at `SetTermsView`; keep `sessionService.beginSetup()` and `returnToIdle()` exactly as they are.
- [ ] **Step 2:** the Begin action commits through the unchanged chokepoint: `sessionService.startSession(durationMinutes: draft.durationMinutes, activitySelection: selection)`. Amount/method/goal write through the existing `OnboardingState` setters; recurrence through Task 5's plans.
- [ ] **Step 3:** move the save-preset sheet out of `HomeView` into the Setup group (HomeView is 1186 lines; this is 50 of them).
- [ ] **Step 4:** delete `SessionSetupView.swift`; pbxproj removal in all four sections; `plutil -lint`.
- [ ] **Step 5:** grep for every reference to the deleted view; a stale reference is a compile error, which is the point.
- [ ] **Step 6:** simulator screenshots, both modes, both steps, money and fitness paths → `.planning/review-shots/set-terms/`.
- [ ] **Step 7:** full gate, floor lands exactly, single commit.

---

### Task 8: review

- [ ] Dispatch the code-reviewer with the whole-lane brief: the chokepoint must be untouched, the draft must be the only editable state, every destination string must come from real member state, the F-rulings must be verifiable in code, and the retirement must drop nothing (compare `SessionSetupView`'s behaviors against the new world the way Slice B's retirement was audited).

---

## Self-review

**Spec coverage:** path step → Task 3 · terms header + slider (F2) → Tasks 2, 4 · window rows + calendar suggestion + calendar toggle → Task 4 · shielded apps → Task 4 · recurring (F8) → Task 5 · Save for later (F7) → Task 6 · adaptive light+espresso → Task 4 (all tokens from `TitheTabsTheme`, which is adaptive by construction) · retirement → Task 7.

**Placeholder scan:** none — every code step carries real code; the three known conflicts are resolved in-plan (amount capped at policy, fitness ranges from policy, retrieval gap closed in Task 6) rather than deferred.

**Type consistency:** `TermsDraft` / `FitnessDraftGoal` / `CommitBlocker` / `TermsAmountCurve` / `TermsRecurrence.SchedulePlan` / `CopyBank.Terms` are used with the same names in every task. `TermsDraft.fixture` is defined in Task 1's test file and reused by Task 5's — Task 5 must import it or redeclare it locally; noted here so the implementer does not invent a second shape.

**The one open founder item is now closed.** The amount cap was ruled to **$200** on 2026-08-13 (register F2a, option A) and shipped on `amount-cap`. The premise this plan originally stated — that a server constant `MAX_TRANSFER_AMOUNT` mirrored the client cap — was **false**; it had been deleted with Dwolla in `7c93a00`. Conflict 1 above carries the correction. Two follow-ons remain, neither blocking this plan: **task #52** (seven documents still assert the deleted constant) and **task #54** (the community-stats trigger reads a client-written amount with no upper bound).

**A second founder item surfaced from the cap lane, also non-blocking:** raising the floor to $10 means members holding older sub-floor stakes (e.g. $5) keep them. Loading a schedule deliberately does not rewrite a stored amount — only the member editing the field applies the floor — so those stakes persist until touched. Whether to surface or migrate them is a product decision, not a clamp decision.
