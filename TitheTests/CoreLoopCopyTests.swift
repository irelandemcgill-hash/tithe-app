import XCTest
@testable import Tithe

// MARK: - CoreLoopCopyTests
//
// Task 6 of the core-loop rebuild (spec §4.1 sessionSetup / "Set the terms",
// SetTermsADark). Pins every verbatim string CopyBank.SetTerms carries and
// sweeps the whole block for the D10 banned vocabulary — the same posture
// LinkFailureCopyTests established for a different surface's new-copy lane,
// kept as its own self-contained support enum here rather than sharing that
// file's helper: LinkFailureCopySupport's list additionally bans
// verify/verified/watch/watching/transfer, a rule scoped to THAT lane's
// connection-only register, not this one.

final class CoreLoopCopyTests: XCTestCase {

    // MARK: - Verbatim pins (spec §4.1)

    func testHeroBodyLineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.SetTerms.heroBodyLine, "What's your attention worth?")
    }

    func testMoneySliderRangeLabelsArePinnedVerbatim() {
        XCTAssertEqual(CopyBank.SetTerms.rangeLowMoney, "$10")
        XCTAssertEqual(CopyBank.SetTerms.rangeHighMoney, "$200")
    }

    func testTimeToReclaimSectionCopyIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.SetTerms.timeToReclaimEyebrow, "Time to reclaim")
        XCTAssertEqual(CopyBank.SetTerms.dateRowLabel, "Date")
        XCTAssertEqual(CopyBank.SetTerms.startsRowLabel, "Starts")
        XCTAssertEqual(CopyBank.SetTerms.endsRowLabel, "Ends")
        XCTAssertEqual(CopyBank.SetTerms.lengthRowLabel, "Length")
    }

    func testCalendarSuggestionCopyIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.SetTerms.calendarSuggestionEyebrow, "From your calendar")
        XCTAssertEqual(CopyBank.SetTerms.useThisTimeCTA, "Use this time")
    }

    func testShieldedSectionCopyIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.SetTerms.shieldedEyebrow, "Shielded")
        XCTAssertEqual(CopyBank.SetTerms.shieldDuringCalendarEvents, "Shield during calendar events")
    }

    func testRecurringSectionCopyIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.SetTerms.recurringEyebrow, "Recurring")
        XCTAssertEqual(CopyBank.SetTerms.repeatsRowLabel, "Repeats")
        XCTAssertEqual(CopyBank.SetTerms.doesNotRepeat, "Does not repeat")
    }

    func testCTALabelIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.SetTerms.ctaLabel, "Start reclaiming")
    }

    // MARK: - Template pins (spec §4.1) — the substituted value is live
    // session data, never a fixed string; these pin the wording AROUND it.

    func testMoneyConsequenceLineMatchesTemplate() {
        XCTAssertEqual(
            CopyBank.SetTerms.moneyConsequenceLine(amount: 25, path: "Future"),
            "End early and $25 redirects to your Future."
        )
        XCTAssertEqual(
            CopyBank.SetTerms.moneyConsequenceLine(amount: 10, path: "Philanthropy"),
            "End early and $10 redirects to your Philanthropy."
        )
    }

    func testFitnessConsequenceLineMatchesTemplate() {
        XCTAssertEqual(
            CopyBank.SetTerms.fitnessConsequenceLine(unit: "steps"),
            "End early and the remaining steps carry forward."
        )
        XCTAssertEqual(
            CopyBank.SetTerms.fitnessConsequenceLine(unit: "active minutes"),
            "End early and the remaining active minutes carry forward."
        )
    }

    // MARK: - Fitness unit row labels (spec §4.1 order)

    func testFitnessUnitRowLabelsArePinnedVerbatimInSpecOrder() {
        XCTAssertEqual(
            [CopyBank.SetTerms.unitSteps, CopyBank.SetTerms.unitCalories,
             CopyBank.SetTerms.unitMinutes, CopyBank.SetTerms.unitWorkouts],
            ["Steps", "Calories", "Minutes", "Workouts"]
        )
    }

    // MARK: - Banned-vocab sweep (D10 register)
    //
    // Every static string in CopyBank.SetTerms, named explicitly so a future
    // addition to the block is reviewed against this list rather than
    // silently exempted — the same discipline SignInErrorCopyTests and
    // LinkFailureCopyTests apply to their own new-copy surfaces. The two
    // template functions are represented by a sample call each.

    func testSetTermsCopyNeverUsesBannedVocabulary() {
        let strings: [String] = [
            CopyBank.SetTerms.heroBodyLine,
            CopyBank.SetTerms.rangeLowMoney,
            CopyBank.SetTerms.rangeHighMoney,
            CopyBank.SetTerms.timeToReclaimEyebrow,
            CopyBank.SetTerms.dateRowLabel,
            CopyBank.SetTerms.startsRowLabel,
            CopyBank.SetTerms.endsRowLabel,
            CopyBank.SetTerms.lengthRowLabel,
            CopyBank.SetTerms.calendarSuggestionEyebrow,
            CopyBank.SetTerms.useThisTimeCTA,
            CopyBank.SetTerms.shieldedEyebrow,
            CopyBank.SetTerms.shieldDuringCalendarEvents,
            CopyBank.SetTerms.recurringEyebrow,
            CopyBank.SetTerms.repeatsRowLabel,
            CopyBank.SetTerms.doesNotRepeat,
            CopyBank.SetTerms.ctaLabel,
            CopyBank.SetTerms.unitSteps,
            CopyBank.SetTerms.unitCalories,
            CopyBank.SetTerms.unitMinutes,
            CopyBank.SetTerms.unitWorkouts,
            CopyBank.SetTerms.moneyConsequenceLine(amount: 25, path: "Future"),
            CopyBank.SetTerms.fitnessConsequenceLine(unit: "steps"),
        ]
        CoreLoopCopySupport.assertNoBannedVocabulary(in: strings, surface: "CopyBank.SetTerms")
    }

    // MARK: - commitPaths (spec §4.2, Task 7)

    func testCommitPathsEyebrowIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.CommitPaths.eyebrow, "Where it redirects")
    }

    /// Band labels are NOT duplicated in `CopyBank.CommitPaths` — they come
    /// from `CopyBank.Redesign.Onboarding.redirectLabel(for:)`, the same
    /// source `SessionSetupView`'s own path pill uses, so a rename there
    /// can't silently drift from these band titles (DRY, same discipline
    /// `SessionSetupView.pathShortLabel`'s doc comment states for itself).
    /// This pins the rendered (uppercased) form the 27px band label shows.
    func testCommitPathsBandLabelsArePinnedVerbatim() {
        XCTAssertEqual(CopyBank.Redesign.Onboarding.redirectLabel(for: .future).uppercased(), "FUTURE")
        XCTAssertEqual(CopyBank.Redesign.Onboarding.redirectLabel(for: .wellbeing).uppercased(), "FITNESS")
        XCTAssertEqual(CopyBank.Redesign.Onboarding.redirectLabel(for: .cause).uppercased(), "PHILANTHROPY")
    }

    /// Design law (spec §4.2): Future → Fitness → Philanthropy, in that exact
    /// order — "three peers in fixed order." `CommitPathsView.bandOrder` is
    /// the view's own exposed inventory; this is the mutant-killing order pin
    /// (brief Step 5: swapping the array must fail this test).
    func testCommitPathsBandOrderIsFutureFitnessPhilanthropy() {
        XCTAssertEqual(CommitPathsView.bandOrder, [.future, .wellbeing, .cause])
    }

    // MARK: - commitReview ("Your Tithe", spec §4.3, CL-7, Task 7)

    func testCommitReviewHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.CommitReview.headline, "Your Tithe")
    }

    func testCommitReviewFactCellTripletIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.CommitReview.factSetValueEyebrow, "YOU SET THE VALUE")
        XCTAssertEqual(CopyBank.CommitReview.setValueMoney(amount: 25), "$25")
        XCTAssertEqual(CopyBank.CommitReview.factMoveEyebrow, "YOU MOVE IT")
        XCTAssertEqual(CopyBank.CommitReview.factMoveValue, "only if you end early")
        XCTAssertEqual(CopyBank.CommitReview.factVerifyEyebrow, "TITHE VERIFIES")
        XCTAssertEqual(CopyBank.CommitReview.factVerifyValue, "and never touches your money")
    }

    func testCommitReviewHonestyLineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.CommitReview.honestyLine, "Nothing moves unless you end early.")
    }

    func testCommitReviewSlideLabelsArePinnedVerbatim() {
        XCTAssertEqual(CopyBank.CommitReview.slideLabel, "Slide to commit")
        XCTAssertEqual(CopyBank.CommitReview.slideReleaseLabel, "Release to commit")
    }

    // MARK: - commitReview typography wave (Task 18(c), dated scope addition, 2026-09-01)

    /// Verified against this screen's own governing artifact,
    /// `Tithe Commit Flow.dc.html`'s `isReview` branch (`font-weight:700`
    /// on its headline div, consistent across every drop) — see
    /// `title34Bold`'s own doc comment in `TitheDesignSystem.swift` for the
    /// full reasoning, including the documented text/size divergence this
    /// task does not touch. Mutant: reverting the font back to `title34`
    /// dies against this pin.
    func testCommitReviewHeadlineUsesTitle34Bold() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Screens/CommitReviewView.swift")
        XCTAssertTrue(
            source.contains(".font(TitheType.title34Bold)"),
            "CommitReviewView's headline must render through title34Bold (Task 18(c))"
        )
    }

    // MARK: - Banned-vocab sweep (D10 register) — commitPaths/commitReview

    func testCommitPathsAndReviewCopyNeverUsesBannedVocabulary() {
        let strings: [String] = [
            CopyBank.CommitPaths.eyebrow,
            CopyBank.CommitReview.headline,
            CopyBank.CommitReview.factSetValueEyebrow,
            CopyBank.CommitReview.setValueMoney(amount: 25),
            CopyBank.CommitReview.factMoveEyebrow,
            CopyBank.CommitReview.factMoveValue,
            CopyBank.CommitReview.factVerifyEyebrow,
            CopyBank.CommitReview.factVerifyValue,
            CopyBank.CommitReview.honestyLine,
            CopyBank.CommitReview.slideLabel,
            CopyBank.CommitReview.slideReleaseLabel,
        ]
        CoreLoopCopySupport.assertNoBannedVocabulary(in: strings, surface: "CopyBank.CommitPaths/CommitReview")
    }

    // MARK: - shield (spec §4.4, CL-5/CL-8, Task 8)

    func testShieldDialSubtitleIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Shield.dialSubtitle, "left to reclaim")
    }

    func testShieldControlLabelsArePinnedVerbatim() {
        XCTAssertEqual(CopyBank.Shield.stayFocused, "Stay focused")
        XCTAssertEqual(CopyBank.Shield.unlockOptions, "Unlock options")
    }

    /// TEMPLATE pin — the comp's own markup is `Redirecting to {{ pathName
    /// }}` with NO trailing period; `path` is live destination data, never a
    /// fixed string.
    func testShieldRedirectingToMatchesTemplate() {
        XCTAssertEqual(
            CopyBank.Shield.redirectingTo(path: "Future"),
            "Redirecting to Future"
        )
        XCTAssertEqual(
            CopyBank.Shield.redirectingTo(path: "the house"),
            "Redirecting to the house"
        )
    }

    func testShieldDefaultSessionNameIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Shield.defaultSessionName, "In session")
    }

    func testShieldCopyNeverUsesBannedVocabulary() {
        let strings: [String] = [
            CopyBank.Shield.defaultSessionName,
            CopyBank.Shield.redirectingTo(path: "Future"),
            CopyBank.Shield.dialSubtitle,
            CopyBank.Shield.stayFocused,
            CopyBank.Shield.unlockOptions,
        ]
        CoreLoopCopySupport.assertNoBannedVocabulary(in: strings, surface: "CopyBank.Shield")
    }

    /// File-ownership border pin (Task 18(b), §L.1/§L.2, 2026-09-01):
    /// `ActiveSessionView` is a Home/session-loop surface, Tabs-owned per
    /// the plan's Global Constraints — mirrors
    /// `testCommitUnlockViewStaysOnCtaLabel15NotTouchedByThisTask` above.
    /// Both the primary pill (`stayFocused`, tracked uppercase) and the
    /// secondary text button (`unlockOptions`) must still reference
    /// `ctaLabel15`.
    func testActiveSessionViewStaysOnCtaLabel15NotTouchedByThisTask() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Screens/ActiveSessionView.swift")
        XCTAssertFalse(
            source.contains("ctaLabel17"),
            "ActiveSessionView is Tabs-owned — this task must not introduce ctaLabel17 here"
        )
        XCTAssertTrue(
            source.contains(".font(TitheType.ctaLabel15)\n                    .tracking(TitheType.Tracking.ctaLabel15)"),
            "ActiveSessionView's primary pill (stayFocused) must still be font+tracking ctaLabel15"
        )
    }

    // MARK: - commitUnlock (spec §4.5, CL-3/CL-4, Task 9)

    func testCommitUnlockEyebrowAndHeadlineArePinnedVerbatim() {
        XCTAssertEqual(CopyBank.CommitUnlock.reclaimedSoFarEyebrow, "Reclaimed so far")
        XCTAssertEqual(CopyBank.CommitUnlock.headline, "This is what keeping it up looks like.")
    }

    func testCommitUnlockTileEyebrowsArePinnedVerbatim() {
        XCTAssertEqual(CopyBank.CommitUnlock.monthTileEyebrow, "A month of this")
        XCTAssertEqual(CopyBank.CommitUnlock.yearTileEyebrow, "A year of this")
    }

    /// TEMPLATE pin (spec §4.5, comp verbatim) — `year` is the same live
    /// figure the year tile renders, never a fixed example string.
    func testCommitUnlockYearLineMatchesTemplate() {
        XCTAssertEqual(
            CopyBank.CommitUnlock.yearLine(year: "39h"),
            "39h a year is a language begun, an instrument learnt, a body retrained. One evening a week does that."
        )
        XCTAssertEqual(
            CopyBank.CommitUnlock.yearLine(year: "2h"),
            "2h a year is a language begun, an instrument learnt, a body retrained. One evening a week does that."
        )
    }

    func testCommitUnlockCTALabelsArePinnedVerbatim() {
        XCTAssertEqual(CopyBank.CommitUnlock.keepReclaimingCTA, "Keep reclaiming")
        XCTAssertEqual(CopyBank.CommitUnlock.endNowCTA, "End now")
    }

    /// File-ownership border pin (Task 18(b), §L.1/§L.2, 2026-09-01):
    /// `CommitUnlockView` is a Home/session-loop surface, Tabs-owned per
    /// the plan's Global Constraints — this task does NOT touch it, and
    /// because the `ctaLabel15`/`ctaLabel17` fix is a token SPLIT (not a
    /// redefinition), nothing here changes automatically ("TABS inherits
    /// by merge order" was the corrected premise — see `ctaLabel17`'s own
    /// doc comment). Both the primary pill (`keepReclaimingCTA`, tracked
    /// uppercase) and the secondary text button (`endNowCTA`) must still
    /// reference `ctaLabel15` — documents the boundary, not an oversight.
    func testCommitUnlockViewStaysOnCtaLabel15NotTouchedByThisTask() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Screens/CommitUnlockView.swift")
        XCTAssertFalse(
            source.contains("ctaLabel17"),
            "CommitUnlockView is Tabs-owned — this task must not introduce ctaLabel17 here"
        )
        XCTAssertTrue(
            source.contains(".font(TitheType.ctaLabel15)\n                    .tracking(TitheType.Tracking.ctaLabel15)"),
            "CommitUnlockView's primary pill (keepReclaimingCTA) must still be font+tracking ctaLabel15"
        )
    }

    func testCommitUnlockCopyNeverUsesBannedVocabulary() {
        let strings: [String] = [
            CopyBank.CommitUnlock.reclaimedSoFarEyebrow,
            CopyBank.CommitUnlock.headline,
            CopyBank.CommitUnlock.monthTileEyebrow,
            CopyBank.CommitUnlock.yearTileEyebrow,
            CopyBank.CommitUnlock.yearLine(year: "39h"),
            CopyBank.CommitUnlock.keepReclaimingCTA,
            CopyBank.CommitUnlock.endNowCTA,
        ]
        CoreLoopCopySupport.assertNoBannedVocabulary(in: strings, surface: "CopyBank.CommitUnlock")
    }

    // MARK: - commitUnlock no-currency tripwire (spec §8, Task 9)
    //
    // ABSOLUTE refusal, stated twice over: no currency figure of any kind
    // may ever render on commitUnlock — the cost only appears later in the
    // chain (exitConfirm, §4.7), after the member has already decided to
    // leave. This is DELIBERATELY separate from the D10 banned-vocabulary
    // sweep above (that sweep bans WORDS; this one bans a single CHARACTER,
    // which "banned vocabulary" would never catch). Two checks: every
    // `CopyBank.CommitUnlock` string, AND the view source file itself, so a
    // hardcoded currency literal slipped into a `Text("…")` call — which
    // would never touch `CopyBank` at all — still dies here.

    func testCommitUnlockCopyContainsNoCurrencyCharacter() {
        let strings: [String] = [
            CopyBank.CommitUnlock.reclaimedSoFarEyebrow,
            CopyBank.CommitUnlock.headline,
            CopyBank.CommitUnlock.monthTileEyebrow,
            CopyBank.CommitUnlock.yearTileEyebrow,
            CopyBank.CommitUnlock.yearLine(year: "39h"),
            CopyBank.CommitUnlock.keepReclaimingCTA,
            CopyBank.CommitUnlock.endNowCTA,
        ]
        for s in strings {
            XCTAssertFalse(
                s.contains("$"),
                "CopyBank.CommitUnlock must never render a currency figure (spec §8): \"\(s)\""
            )
        }
    }

    func testCommitUnlockViewSourceContainsNoCurrencyCharacter() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Screens/CommitUnlockView.swift")
        XCTAssertFalse(
            source.contains("$"),
            "CommitUnlockView.swift must never carry a currency literal (spec §8)"
        )
    }

    // MARK: - timerStyle retirement (spec §4.4/§5, CL-5)
    //
    // "the dial is the only style now" — the TestFlight elapsed/countdown
    // comparison toggle and its `tithe.session.timerStyle` UserDefaults key
    // are retired outright, not just hidden. Source-scan, same posture as
    // `LinkFailureCopyTests.testScreen9BWiresBothOnChangeSitesToTheMapper`:
    // SwiftUI `@AppStorage` reads aren't observable through XCTest without
    // mounting a live view, so this reads the source the way the compiler
    // does and asserts the WIRING (the `@AppStorage` declaration itself) is
    // gone everywhere in the app target — a doc comment is allowed to name
    // the retired key for historical context (several already do, in this
    // same task's diff), so the scan checks for the load-bearing attribute
    // syntax, not a bare substring match on the key name.
    func testTimerStyleKeyIsNoLongerReadAnywhereInTheAppTarget() throws {
        let appFiles = try CoreLoopCopySupport.swiftFiles(underRelativeDirectory: "Tithe")
        let wiring = "@AppStorage(\"tithe.session.timerStyle\")"
        var offenders: [String] = []
        for relativePath in appFiles {
            let source = try CoreLoopCopySupport.sourceFile(relativePath)
            if source.contains(wiring) {
                offenders.append(relativePath)
            }
        }
        XCTAssertTrue(
            offenders.isEmpty,
            "the retired tithe.session.timerStyle @AppStorage wiring still exists in: \(offenders.joined(separator: ", "))"
        )
    }

    // MARK: - exitPending (spec §4.6, Task 10) — EarlyExitDecisionView,
    // gate 2 of the exit chain

    func testExitPendingEyebrowAndHeadlineArePinnedVerbatim() {
        XCTAssertEqual(CopyBank.ExitPending.stillYoursEyebrow, "still yours")
        XCTAssertEqual(CopyBank.ExitPending.headline, "What will you spend it on?")
    }

    func testExitPendingControlLabelsArePinnedVerbatim() {
        XCTAssertEqual(CopyBank.ExitPending.keepGoingCTA, "Keep going")
        XCTAssertEqual(CopyBank.ExitPending.holdToStepAwayLabel, "Hold to step away")
    }

    func testExitPendingCopyNeverUsesBannedVocabulary() {
        let strings: [String] = [
            CopyBank.ExitPending.stillYoursEyebrow,
            CopyBank.ExitPending.headline,
            CopyBank.ExitPending.keepGoingCTA,
            CopyBank.ExitPending.holdToStepAwayLabel,
        ]
        CoreLoopCopySupport.assertNoBannedVocabulary(in: strings, surface: "CopyBank.ExitPending")
    }

    // MARK: - exitPending view-config pin (Task 10 brief, Step 5's mutant)
    //
    // `EarlyExitDecisionView` must wire `HoldToConfirm` at the spec-locked
    // 900ms (§4.6) — NOT override it — so the control's own default
    // (`HoldConfirmModel(duration: 0.9)`, Task 3) is what actually fires.
    // XCTest can't mount the view and read a `HoldToConfirm`'s private
    // `duration` off a live gesture, so this reads the source the way the
    // compiler does, same posture as `testTimerStyleKeyIsNoLongerReadAnywhere
    // InTheAppTarget` above: the mutant this task's brief calls out (900ms →
    // 300ms in the view's model wiring) changes the literal this test reads,
    // so the pin dies exactly when the wiring drifts from the spec.
    func testEarlyExitDecisionViewWiresHoldToConfirmAtTheDefault900ms() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Views/EarlyExitDecisionView.swift")
        XCTAssertTrue(
            source.contains("static let holdToStepAwayDuration: Double = 0.9"),
            "EarlyExitDecisionView must wire HoldToConfirm at the spec-locked 900ms (§4.6) default"
        )
    }

    // MARK: - exitPending "Keep going" sentence-case fix (Task 17 §L.1(d), 2026-09-01)
    //
    // The one CTA in the exit-chain family the 2026-08-30 sentence-case
    // fix-wave missed (`ExitConfirmView.swift`'s own doc comment on its
    // `controls` names that wave). Matches `ExitConfirmView.controls`'s
    // primary button exactly: no `.textCase(.uppercase)`, no
    // `.tracking(...)`, `minHeight: 58` (was 60). No `CopyBank` string
    // changed — rendering-only. Source-scan, same posture as
    // `testEarlyExitDecisionViewWiresHoldToConfirmAtTheDefault900ms` above:
    // XCTest can't read a live view's `.textCase`/`.tracking` modifiers off
    // a mounted `Text`, so this reads the source the way the compiler
    // does — the mutant this guards (re-adding `.textCase(.uppercase)`,
    // `.tracking(TitheType.Tracking.ctaLabel15)`, or `minHeight: 60` to the
    // "Keep going" button) dies against this pin.
    func testEarlyExitDecisionViewKeepGoingButtonIsSentenceCaseNotUppercase() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Views/EarlyExitDecisionView.swift")
        guard let controlsRange = source.range(of: "private var controls: some View {"),
              let keepGoingRange = source.range(of: "Text(CopyBank.ExitPending.keepGoingCTA)", range: controlsRange.upperBound..<source.endIndex),
              let buttonEndRange = source.range(of: "\n            }\n", range: keepGoingRange.upperBound..<source.endIndex) else {
            XCTFail("could not locate the Keep going button's label block")
            return
        }
        let keepGoingButtonBlock = source[keepGoingRange.lowerBound..<buttonEndRange.upperBound]
        XCTAssertFalse(
            keepGoingButtonBlock.contains(".textCase(.uppercase)"),
            "the Keep going button must not force uppercase — sentence case, matching ExitConfirmView.controls's primary button"
        )
        XCTAssertFalse(
            keepGoingButtonBlock.contains(".tracking(TitheType.Tracking.ctaLabel15)"),
            "the Keep going button must not carry the uppercase-tracking modifier"
        )
        XCTAssertFalse(
            keepGoingButtonBlock.contains("minHeight: 60"),
            "the Keep going button's minHeight must be 58 (matching ExitConfirmView.controls), not the prior 60"
        )
        XCTAssertTrue(
            keepGoingButtonBlock.contains("minHeight: 58"),
            "the Keep going button must render at minHeight: 58, matching ExitConfirmView.controls's primary button exactly"
        )
    }

    // MARK: - exitPending typography wave (Task 18(b), §L.1/§L.2, 2026-09-01)

    /// A primary filled pill — retargeted `ctaLabel15` -> `ctaLabel17`.
    /// Verified against this screen's own node (`node-exitPending.html`
    /// `data-dc-tpl="253"`, "Keep going", 17px/700/0.02em). Reuses the same
    /// block-extraction posture as
    /// `testEarlyExitDecisionViewKeepGoingButtonIsSentenceCaseNotUppercase`
    /// above.
    func testEarlyExitDecisionViewKeepGoingButtonUsesCtaLabel17() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Views/EarlyExitDecisionView.swift")
        guard let controlsRange = source.range(of: "private var controls: some View {"),
              let keepGoingRange = source.range(of: "Text(CopyBank.ExitPending.keepGoingCTA)", range: controlsRange.upperBound..<source.endIndex),
              let buttonEndRange = source.range(of: "\n            }\n", range: keepGoingRange.upperBound..<source.endIndex) else {
            XCTFail("could not locate the Keep going button's label block")
            return
        }
        let keepGoingButtonBlock = source[keepGoingRange.lowerBound..<buttonEndRange.upperBound]
        XCTAssertTrue(
            keepGoingButtonBlock.contains(".font(TitheType.ctaLabel17)"),
            "the Keep going button must render through ctaLabel17 (Task 18(b))"
        )
        XCTAssertTrue(
            keepGoingButtonBlock.contains(".tracking(TitheType.Tracking.ctaLabel17)"),
            "the Keep going button must carry the ctaLabel17 tracking modifier"
        )
    }

    /// Task 18 review fix round, Finding 1 (2026-09-01): the review's
    /// spot-check of `statement38`'s real consumers found a genuine
    /// weight-and-size defect on this screen's headline — verified against
    /// this screen's own node (`node-exitPending.html` `data-dc-tpl="79"`,
    /// `font-weight:700;font-size:34px;letter-spacing:-0.03em`), the
    /// identical defect class Task 18(a) found for sessionComplete.
    func testEarlyExitDecisionViewHeadlineUsesTitle34BoldNotStatement38() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Views/EarlyExitDecisionView.swift")
        XCTAssertTrue(
            source.contains(".font(TitheType.title34Bold)"),
            "EarlyExitDecisionView's headline must render through title34Bold (Task 18 review fix round)"
        )
        XCTAssertTrue(
            source.contains(".tracking(TitheType.Tracking.exitPendingHeadline34)"),
            "EarlyExitDecisionView's headline must carry the exitPendingHeadline34 tracking modifier"
        )
        XCTAssertFalse(
            source.contains(".font(TitheType.statement38)"),
            "EarlyExitDecisionView's headline must not fall back to the shared statement38 (Face.regular) — that would silently lose the node's bold weight"
        )
    }

    // MARK: - exitConfirm (spec §4.7, Task 10) — ExitConfirmView, the money
    // gate

    func testExitConfirmEyebrowIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.ExitConfirm.dueEyebrow, "Your Tithe is due")
    }

    /// TEMPLATE pin — spec §4.7's own example is the `.savings` case
    /// ("Into your savings, moved by you."); the `.investments` case is the
    /// SAME differentiation `OnboardingState.destinationType.label` already
    /// draws elsewhere in the app (`CopyBank.Obligation.breakMomentLine`),
    /// kept here rather than collapsed to the spec's literal example —
    /// both cases pinned per the Task 10 brief's own instruction.
    func testExitConfirmFutureHeadlineMatchesTemplateForBothDestinations() {
        XCTAssertEqual(
            CopyBank.ExitConfirm.futureHeadline(destination: "savings"),
            "Into your savings, moved by you."
        )
        XCTAssertEqual(
            CopyBank.ExitConfirm.futureHeadline(destination: "investments"),
            "Into your investments, moved by you."
        )
    }

    /// TEMPLATE pin (spec §4.7, verbatim) — `cause` is the member's live
    /// chosen charity name, never a fixed mock string (spec §8).
    func testExitConfirmCauseHeadlineMatchesTemplate() {
        XCTAssertEqual(
            CopyBank.ExitConfirm.causeHeadline(cause: "Direct Relief"),
            "To Direct Relief, given by you."
        )
        XCTAssertEqual(
            CopyBank.ExitConfirm.causeHeadline(cause: "your cause"),
            "To your cause, given by you."
        )
    }

    func testExitConfirmControlLabelsArePinnedVerbatim() {
        XCTAssertEqual(CopyBank.ExitConfirm.moveAndStepAwayCTA, "Move it and step away")
        XCTAssertEqual(CopyBank.ExitConfirm.goBackCTA, "Go back")
    }

    func testExitConfirmCopyNeverUsesBannedVocabulary() {
        let strings: [String] = [
            CopyBank.ExitConfirm.dueEyebrow,
            CopyBank.ExitConfirm.futureHeadline(destination: "savings"),
            CopyBank.ExitConfirm.futureHeadline(destination: "investments"),
            CopyBank.ExitConfirm.causeHeadline(cause: "Direct Relief"),
            CopyBank.ExitConfirm.moveAndStepAwayCTA,
            CopyBank.ExitConfirm.goBackCTA,
        ]
        CoreLoopCopySupport.assertNoBannedVocabulary(in: strings, surface: "CopyBank.ExitConfirm")
    }

    // MARK: - exitConfirm typography wave (Task 18(b), §L.1/§L.2, 2026-09-01)
    //
    // The primary pill ("Move it and step away") retargets to `ctaLabel17`
    // (verified against `node-exitConfirm.html` data-dc-tpl="261", 17px/
    // 700/0.02em). The quiet secondary text button ("Go back") STAYS on
    // `ctaLabel15` — the node renders the secondary role smaller and
    // unbolded (e.g. `node-linkChecking.html`'s "I'll do this later",
    // data-dc-tpl="263", 16px/regular/untracked), so this is the primary/
    // secondary split holding, not an oversight.

    func testExitConfirmPrimaryCTAUsesCtaLabel17AndSecondaryStaysOnCtaLabel15() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Views/ExitConfirmView.swift")
        guard let controlsRange = source.range(of: "private var controls: some View {"),
              let primaryRange = source.range(of: "Text(CopyBank.ExitConfirm.moveAndStepAwayCTA)", range: controlsRange.upperBound..<source.endIndex),
              let primaryEndRange = source.range(of: "\n            }\n", range: primaryRange.upperBound..<source.endIndex) else {
            XCTFail("could not locate the primary CTA's label block")
            return
        }
        let primaryBlock = source[primaryRange.lowerBound..<primaryEndRange.upperBound]
        XCTAssertTrue(
            primaryBlock.contains(".font(TitheType.ctaLabel17)"),
            "the primary CTA (moveAndStepAwayCTA) must render through ctaLabel17 (Task 18(b))"
        )
        XCTAssertTrue(
            primaryBlock.contains(".tracking(TitheType.Tracking.ctaLabel17)"),
            "the primary CTA must carry the ctaLabel17 tracking modifier"
        )

        guard let secondaryRange = source.range(of: "Text(CopyBank.ExitConfirm.goBackCTA)", range: primaryEndRange.upperBound..<source.endIndex),
              let secondaryEndRange = source.range(of: "\n            }\n", range: secondaryRange.upperBound..<source.endIndex) else {
            XCTFail("could not locate the secondary CTA's label block")
            return
        }
        let secondaryBlock = source[secondaryRange.lowerBound..<secondaryEndRange.upperBound]
        XCTAssertTrue(
            secondaryBlock.contains(".font(TitheType.ctaLabel15)"),
            "the quiet secondary CTA (goBackCTA) must stay on ctaLabel15 — the node renders this role smaller and unbolded"
        )
        XCTAssertFalse(
            secondaryBlock.contains("ctaLabel17"),
            "the quiet secondary CTA (goBackCTA) must not be retargeted to ctaLabel17"
        )
    }

    /// Task 18 review fix round, Finding 1 (2026-09-01): the review's
    /// spot-check of `statement38`'s real consumers found a genuine
    /// weight-and-size defect on this screen's headline — verified against
    /// this screen's own node (`node-exitConfirm.html` `data-dc-tpl="79"`,
    /// `font-weight:700;font-size:34px;letter-spacing:-0.03em`), the
    /// identical defect class Task 18(a) found for sessionComplete.
    func testExitConfirmHeadlineUsesTitle34BoldNotStatement38() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Views/ExitConfirmView.swift")
        XCTAssertTrue(
            source.contains(".font(TitheType.title34Bold)"),
            "ExitConfirmView's headline must render through title34Bold (Task 18 review fix round)"
        )
        XCTAssertTrue(
            source.contains(".tracking(TitheType.Tracking.exitConfirmHeadline34)"),
            "ExitConfirmView's headline must carry the exitConfirmHeadline34 tracking modifier"
        )
        XCTAssertFalse(
            source.contains(".font(TitheType.statement38)"),
            "ExitConfirmView's headline must not fall back to the shared statement38 (Face.regular) — that would silently lose the node's bold weight"
        )
    }

    // MARK: - Routing re-assertion (spec §4.7 — wellbeing never reaches
    // exitConfirm)
    //
    // The authoritative pin for this lives in `SessionServiceTests`
    // (`testEarnBack_refusesToLock_whenHealthReadsAreUnverified` and its
    // siblings assert `confirmEarlyExit()` on a `.wellbeing` session lands
    // on `.fitnessExitDecision`, never `.earlyExitConfirm` — unchanged by
    // this task). This is the COPY-side half of that same guarantee:
    // `ExitConfirmView`'s own `headline` switch has no fitness-labeled case
    // to author a wrong line into, by construction (`.wellbeing`/`.none`
    // fall into one shared, empty, unreachable branch — see the view's own
    // doc comment). Source-scanned so a future edit that added a
    // fitness-specific case here (implying this screen might render for
    // wellbeing after all) would have to touch a test, not slip in silently.
    func testExitConfirmViewHasNoFitnessSpecificHeadlineCase() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Views/ExitConfirmView.swift")
        XCTAssertFalse(
            source.contains("case .wellbeing:"),
            "ExitConfirmView must not carry a dedicated wellbeing case — that path never reaches this screen (spec §4.7)"
        )
    }

    // MARK: - AX5 reachability fallback (both exit gates — code-review fix)
    //
    // The pre-rebuild `ExitConfirmView` carried a `ScrollView` +
    // `dynamicTypeSize.isAccessibilitySize` fallback for a 2026-07-06 QA
    // finding: "at AX5 the fixed layout clipped BOTH actions off-screen — a
    // member at the largest type size could neither confirm nor decline on
    // the money screen." This task's first pass replaced both exit-gate
    // bodies with a fixed `GeometryReader` + `Spacer` layout with no AX
    // branch — the exact shape that produced the original bug — on BOTH
    // `EarlyExitDecisionView` and `ExitConfirmView`. The fix factors the
    // fallback into a single shared `ExitGateBody` (in
    // `EarlyExitDecisionView.swift`, consumed by both views) that branches
    // on `dynamicTypeSize.isAccessibilitySize`: the thirds layout at
    // standard sizes, a `ScrollView` at accessibility sizes so the figure,
    // headline, and BOTH actions stay reachable regardless of how tall
    // Dynamic Type makes them. Source-scanned (XCTest can't drive a live
    // `dynamicTypeSize` environment value without mounting a view) — the
    // mutant this guards: deleting the `isAccessibilitySize` branch (or the
    // `ScrollView` inside it) from `ExitGateBody` reproduces the original
    // bug silently unless a test reads for it.

    func testEarlyExitDecisionViewUsesTheSharedExitGateBodyWithAX5Fallback() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Views/EarlyExitDecisionView.swift")
        XCTAssertTrue(
            source.contains("ExitGateBody {"),
            "EarlyExitDecisionView must render through ExitGateBody, the shared AX5-fallback scaffold"
        )
    }

    func testExitConfirmViewUsesTheSharedExitGateBodyWithAX5Fallback() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Views/ExitConfirmView.swift")
        XCTAssertTrue(
            source.contains("ExitGateBody {"),
            "ExitConfirmView must render through ExitGateBody, the shared AX5-fallback scaffold"
        )
    }

    /// The scaffold itself: asserts the accessibility branch actually wraps
    /// content in a `ScrollView` (not just checks `isAccessibilitySize`
    /// somewhere) — a mutant that kept the property read but dropped the
    /// `ScrollView` around `accessibilityLayout` would still clip actions at
    /// AX5 while passing a weaker "mentions isAccessibilitySize" pin.
    func testExitGateBodyBranchesOnAccessibilitySizeIntoAScrollView() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Views/EarlyExitDecisionView.swift")
        XCTAssertTrue(
            source.contains("dynamicTypeSize.isAccessibilitySize"),
            "ExitGateBody must branch on dynamicTypeSize.isAccessibilitySize (AX5 reachability fallback)"
        )
        XCTAssertTrue(
            source.contains("private var accessibilityLayout: some View {") &&
            source.range(of: "private var accessibilityLayout: some View \\{[^}]*ScrollView", options: .regularExpression) != nil,
            "ExitGateBody's accessibility branch must wrap content in a ScrollView so both actions stay reachable at AX5"
        )
    }

    // MARK: - sessionComplete (spec §4.8, Task 11) — SessionCompleteView, .completed

    /// TEMPLATE pin (spec §4.8, verbatim) — `duration` is the session's own
    /// `TitheType.fmtDur`-formatted elapsed time, never a fixed example.
    func testSessionCompleteHeadlineMatchesTemplate() {
        XCTAssertEqual(CopyBank.SessionComplete.headline(duration: "2h"), "2h reclaimed.")
        XCTAssertEqual(CopyBank.SessionComplete.headline(duration: "45m"), "45m reclaimed.")
    }

    func testSessionCompleteSubIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.SessionComplete.sub, "Finished on its own. Nothing is due.")
    }

    func testSessionCompleteCTAIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.SessionComplete.doneCTA, "Done")
    }

    /// The view's own static composes THROUGH the CopyBank template — this is
    /// the wiring half of the pin above, not just the copy half.
    func testSessionCompleteViewComposesTheHeadlineThroughCopyBank() {
        XCTAssertEqual(
            SessionCompleteView.completedHeadline(seconds: 7_200),
            CopyBank.SessionComplete.headline(duration: TitheType.fmtDur(7_200))
        )
    }

    // MARK: - Vocabulary completion (spec §5) — the last member-facing
    // "window" strings

    /// The Screen Time permission line — the LAST member-facing "window"
    /// string on the permission surfaces. ¹Controller draft; founder may
    /// reword at the pre-merge gate, pin updated then.
    func testScreenTimePermissionLineNoLongerSaysWindow() {
        XCTAssertEqual(
            CopyBank.ScreenTimeFailure.cancelledHeadline,
            "Tithe needs Screen Time access to protect your time."
        )
    }

    /// The `.fitnessConsequenceExpired` no-debt fallback — the other of the
    /// two known-straggler "window" strings the brief names. ¹Controller
    /// draft; founder may reword at the pre-merge gate, pin updated then.
    func testSessionCompleteExpiredFallbackNoLongerSaysWindow() {
        XCTAssertEqual(CopyBank.SessionComplete.expiredFallback, "The time closed. The gap carries forward.")
        XCTAssertEqual(SessionCompleteView.expiredDetail(debt: nil), CopyBank.SessionComplete.expiredFallback)
    }

    /// D10 sweep, extended to the two surfaces this task's vocabulary-
    /// completion pass touches — "window" doubly banned here since it is the
    /// specific word spec §5 purges from both lines.
    func testSessionCompleteAndPermissionCopyNeverUsesBannedVocabulary() {
        let strings: [String] = [
            CopyBank.SessionComplete.headline(duration: "2h"),
            CopyBank.SessionComplete.sub,
            CopyBank.SessionComplete.doneCTA,
            CopyBank.SessionComplete.expiredFallback,
            CopyBank.ScreenTimeFailure.cancelledHeadline,
        ]
        CoreLoopCopySupport.assertNoBannedVocabulary(in: strings, surface: "CopyBank.SessionComplete/ScreenTimeFailure")
    }

    // MARK: - sessionComplete thirds pin (Task 11 brief, Step 5's mutant)
    //
    // Spec §4.8: the headline's TOP edge anchors at `Thirds.lower`, and this
    // screen is explicitly EXEMPT from the centered `Thirds.upper`
    // figure-at-top layout the exit gates use. XCTest can't read a live
    // GeometryReader-derived spacer height without mounting the view, so this
    // is a source scan, same posture as `testEarlyExitDecisionViewWiresHold
    // ToConfirmAtTheDefault900ms`. The mutant this guards (brief Step 5):
    // moving the anchor to `Thirds.upper` flips both assertions.

    func testSessionCompleteViewAnchorsHeadlineAtThirdsLowerNotUpper() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Screens/SessionCompleteView.swift")
        XCTAssertTrue(
            source.contains("Thirds.lower"),
            "SessionCompleteView must anchor its headline's top edge at Thirds.lower (spec §4.8, y=583/874)"
        )
        XCTAssertFalse(
            source.contains("Thirds.upper"),
            "SessionCompleteView is exempt from the centered decision layout (spec §4.8) — it must not anchor at Thirds.upper"
        )
    }

    // MARK: - sessionComplete imagery mount (spec §4.8/§6, Task 11)
    //
    // Task 18(a) verification pass (§L.1/§L.2, 2026-09-01): the session-loop
    // delta report (`scratchpad/all-flows-delta-sessionloop.md:151-184`)
    // claimed the new node dropped this photo — WRONG, disproven directly
    // against `node-sessionComplete.html:4` (a real ~106KB embedded JPEG the
    // report's own grep missed). This pin — already load-bearing since
    // Task 11 — is now ALSO the §L.2 reversal's tripwire: it must never go
    // green on a removed mount.

    func testSessionCompleteViewMountsTheSessionCompleteGroundSlot() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Screens/SessionCompleteView.swift")
        XCTAssertTrue(
            source.contains("EditorialImageView(slot: .sessionCompleteGround)"),
            "SessionCompleteView must render the full-bleed photo through EditorialImageView(slot: .sessionCompleteGround) (spec §4.8; §L.2 reversal, Task 18(a): the node's photo mount is KEPT, not removed)"
        )
    }

    func testSessionCompleteGroundSlotIsMounted() {
        XCTAssertTrue(
            ImagerySlot.sessionCompleteGround.contract.mounted,
            "Task 11 mounts sessionCompleteGround on SessionCompleteView — the registry flag must agree (§L.2 reversal, Task 18(a): still mounted)"
        )
    }

    // MARK: - sessionComplete typography wave (Task 18, 2026-09-01)

    /// The CTA is a primary filled pill — retargeted `ctaLabel15` ->
    /// `ctaLabel17` (Task 18(b), §L.1/§L.2). Verified against this screen's
    /// own node (`node-sessionComplete.html` data-dc-tpl="261", 17px/700/
    /// 0.02em). Source-scan, same posture as the imagery-mount pin above.
    func testSessionCompleteDoneButtonUsesCtaLabel17() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Screens/SessionCompleteView.swift")
        XCTAssertTrue(
            source.contains(".font(TitheType.ctaLabel17)"),
            "SessionCompleteView's Done button must render through ctaLabel17 (Task 18(b))"
        )
        XCTAssertTrue(
            source.contains(".tracking(TitheType.Tracking.ctaLabel17)"),
            "SessionCompleteView's Done button must carry the ctaLabel17 tracking modifier"
        )
    }

    /// Task 18(a) verification-pass finding: the node draws this headline
    /// BOLD (`node-sessionComplete.html` data-dc-tpl="77",
    /// `font-weight:700;letter-spacing:-0.038em`), a build gap the
    /// automated delta report never flagged. Retargeted `statement38` ->
    /// the dedicated `sessionCompleteHeadline38` (not `statement38` in
    /// place — that token's other two consumers, commitUnlock/exitPending,
    /// are unverified by this task).
    func testSessionCompleteHeadlineUsesTheDedicatedBoldToken() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Screens/SessionCompleteView.swift")
        XCTAssertTrue(
            source.contains(".font(TitheType.sessionCompleteHeadline38)"),
            "SessionCompleteView's headline must render through the dedicated bold sessionCompleteHeadline38 token (Task 18(a))"
        )
        XCTAssertFalse(
            source.contains(".font(TitheType.statement38)"),
            "SessionCompleteView's headline must not fall back to the shared statement38 (Face.regular) — that would silently lose the node's bold weight"
        )
    }

    // MARK: - sessionComplete AX5 reachability (Task 11 brief)
    //
    // Same posture as the exit gates' own AX5 pins above: SessionCompleteBody
    // is this screen's OWN scaffold (not ExitGateBody — see that struct's doc
    // comment for why the two shapes diverge), so it needs its own source-scan
    // pin that the Done CTA stays reachable at AX5.

    func testSessionCompleteBodyBranchesOnAccessibilitySizeIntoAScrollView() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Screens/SessionCompleteView.swift")
        XCTAssertTrue(
            source.contains("dynamicTypeSize.isAccessibilitySize"),
            "SessionCompleteBody must branch on dynamicTypeSize.isAccessibilitySize (AX5 reachability fallback)"
        )
        XCTAssertTrue(
            source.contains("private var accessibilityLayout: some View {") &&
            source.range(of: "private var accessibilityLayout: some View \\{[^}]*ScrollView", options: .regularExpression) != nil,
            "SessionCompleteBody's accessibility branch must wrap content in a ScrollView so the Done CTA stays reachable at AX5"
        )
    }

    // MARK: - StatementContinueCTA typography wave (Task 18(b), §L.1/§L.2, 2026-09-01)
    //
    // The shared onboarding-statement primary-pill CTA (`Tithe/Components/
    // StatementChrome.swift`) — retargeted `ctaLabel15` -> `ctaLabel17`.
    // Enumerated every call site by grep before trusting the task brief's
    // "six screens" scope claim (house method): fifteen call sites across
    // ten files, not six — every one verified individually against its own
    // node before this shared retarget (see `StatementContinueCTA`'s own
    // doc comment for the full per-file/per-node accounting; CORRECTED
    // 2026-09-01, Task 18 review Finding 2 — this comment originally said
    // "sixteen", off by one against a direct grep count).

    func testStatementContinueCTAUsesCtaLabel17() throws {
        let source = try CoreLoopCopySupport.sourceFile("Tithe/Components/StatementChrome.swift")
        XCTAssertTrue(
            source.contains(".font(TitheType.ctaLabel17)"),
            "StatementContinueCTA must render through ctaLabel17 (Task 18(b))"
        )
        XCTAssertTrue(
            source.contains(".tracking(TitheType.Tracking.ctaLabel17)"),
            "StatementContinueCTA must carry the ctaLabel17 tracking modifier"
        )
        XCTAssertFalse(
            source.contains(".font(TitheType.ctaLabel15)"),
            "StatementContinueCTA must not still reference ctaLabel15 — this is a full retarget, not an addition"
        )
    }

    // MARK: - OS shield overlay (spec §4.9, Task 12) — ShieldConfigExtension's
    // ShieldCopy, a shared-target file (compiled into Tithe AND
    // ShieldConfigExtension, mirroring AppGroup.swift's pattern) rather than
    // CopyBank.swift, which the extension cannot reasonably import — see
    // ShieldCopy.swift's own doc comment.

    func testShieldOverlayTitleIsPinnedVerbatim() {
        XCTAssertEqual(ShieldCopy.title, "In session")
    }

    func testShieldOverlayStandardSubtitleIsPinnedVerbatim() {
        XCTAssertEqual(ShieldCopy.standardSubtitle, "Shielded until it is back on.")
    }

    /// TEMPLATE pin — the progress figures are live HealthKit-derived data
    /// (current/target from the App Group), never a fixed example; this pins
    /// the wording AROUND them, same pattern as
    /// `CopyBank.SetTerms.fitnessConsequenceLine(unit:)`.
    func testShieldOverlayFitnessSubtitleMatchesTemplate() {
        XCTAssertEqual(
            ShieldCopy.fitnessSubtitle(primaryProgress: "120 / 200 calories", secondaryProgress: nil),
            "120 / 200 calories. Shielded until it is back on."
        )
        XCTAssertEqual(
            ShieldCopy.fitnessSubtitle(primaryProgress: "4,000 / 7,000 steps", secondaryProgress: "15 / 30 minutes"),
            "4,000 / 7,000 steps and 15 / 30 minutes. Shielded until it is back on."
        )
    }

    func testShieldOverlayUnitLabelsArePinnedVerbatim() {
        XCTAssertEqual(ShieldCopy.unitLabel(for: "activeCalories"), "calories")
        XCTAssertEqual(ShieldCopy.unitLabel(for: "exerciseMinutes"), "minutes")
        XCTAssertEqual(ShieldCopy.unitLabel(for: "specificWorkout"), "workouts")
        XCTAssertEqual(ShieldCopy.unitLabel(for: nil), "steps")
        XCTAssertEqual(ShieldCopy.unitLabel(for: "somethingUnrecognized"), "steps")
    }

    func testShieldOverlayPrimaryButtonLabelIsPinnedVerbatim() {
        XCTAssertEqual(ShieldCopy.primaryButtonLabel, "Stay focused")
    }

    /// D10 sweep, including "window" — the specific word spec §4.9 calls out
    /// this surface must avoid (the OS shield's own subtitle historically
    /// used a rotating "attention value" quote pool, not a fixed state line;
    /// this task replaces that with the fixed, pinnable strings above).
    /// Mutant (brief Step 5): sneaking "window" into `standardSubtitle`
    /// fails both this sweep and `testShieldOverlayStandardSubtitleIsPinnedVerbatim`.
    func testShieldOverlayCopyNeverUsesBannedVocabulary() {
        let strings: [String] = [
            ShieldCopy.title,
            ShieldCopy.standardSubtitle,
            ShieldCopy.fitnessSubtitle(primaryProgress: "120 / 200 calories", secondaryProgress: nil),
            ShieldCopy.fitnessSubtitle(primaryProgress: "4,000 / 7,000 steps", secondaryProgress: "15 / 30 minutes"),
            ShieldCopy.primaryButtonLabel,
        ]
        CoreLoopCopySupport.assertNoBannedVocabulary(in: strings, surface: "ShieldCopy")
    }

    // MARK: - OS shield overlay wiring pin (Task 12 brief) — XCTest can't
    // instantiate `ShieldConfigurationDataSource` outside an extension host,
    // so this reads the source the way the compiler does, same posture as
    // `testEarlyExitDecisionViewWiresHoldToConfirmAtTheDefault900ms`: the
    // mutant this guards is the provider silently reverting to a hardcoded
    // literal instead of consuming `ShieldCopy`.

    func testShieldConfigurationProviderConsumesShieldCopy() throws {
        let source = try CoreLoopCopySupport.sourceFile("ShieldConfigExtension/ShieldConfigurationProvider.swift")
        XCTAssertTrue(source.contains("ShieldCopy.title"))
        XCTAssertTrue(source.contains("ShieldCopy.standardSubtitle"))
        XCTAssertTrue(source.contains("ShieldCopy.fitnessSubtitle"))
        XCTAssertTrue(source.contains("ShieldCopy.primaryButtonLabel"))
    }

    /// Espresso-dark ground token pin (spec §4.9/§5, `TitheDark.ground` =
    /// `#1A1211`) — the extension can't import `TitheDesignSystem.swift`
    /// (SwiftUI `Color`-typed, and the established pattern in this very file
    /// is to hardcode a `UIColor` duplicate — see the file's own "Brand
    /// Colors" doc comment), so this pins the literal hex the provider must
    /// carry instead of the stale pre-rebuild `#1E1A17`.
    func testShieldConfigurationProviderUsesTheEspressoGroundToken() throws {
        let source = try CoreLoopCopySupport.sourceFile("ShieldConfigExtension/ShieldConfigurationProvider.swift")
        XCTAssertTrue(
            source.contains("1A1211"),
            "ShieldConfigurationProvider must use the espresso-dark ground token #1A1211 (spec §4.9/§5)"
        )
        XCTAssertFalse(
            source.contains("1E1A17"),
            "ShieldConfigurationProvider must not carry the stale pre-rebuild background hex #1E1A17"
        )
    }

    /// This restyle keeps the primary button's dismiss-only action semantics
    /// unchanged (spec §4.9 — restyle, not a behavior change) and keeps
    /// `secondaryButtonLabel: nil`; documented as an in-file APPROXIMATION
    /// delta. Source-scanned so a future edit can't silently start rendering
    /// a second button whose label wouldn't match what
    /// `ShieldActionExtension.handle(action:.secondaryButtonPressed:)`
    /// actually does.
    func testShieldConfigurationProviderKeepsSecondaryButtonNilAndDocumentsTheApproximation() throws {
        let source = try CoreLoopCopySupport.sourceFile("ShieldConfigExtension/ShieldConfigurationProvider.swift")
        XCTAssertTrue(
            source.contains("APPROXIMATION"),
            "ShieldConfigurationProvider must carry the in-file APPROXIMATION note (Task 12 brief)"
        )
        XCTAssertTrue(
            source.contains("secondaryButtonLabel: nil"),
            "ShieldConfigurationProvider must keep secondaryButtonLabel nil — this task is a restyle, not a behavior change"
        )
    }
}

// MARK: - Shared test-file plumbing

/// Non-test namespace, mirroring `LinkFailureCopySupport`'s shape but kept
/// local to this lane — see the file header for why the two lists diverge.
enum CoreLoopCopySupport {

    /// D10 core register — the eleven words the brief calls out for this
    /// sweep. Case-insensitive substring match, deliberately blunt.
    static let bannedWords = [
        "failure", "fail", "winning", "losing", "punishment", "fine",
        "streak", "discipline", "guilt", "owed", "window",
    ]

    static func assertNoBannedVocabulary(in strings: [String], surface: String,
                                          file: StaticString = #filePath, line: UInt = #line) {
        let joined = strings.joined(separator: " \u{2029} ").lowercased()
        for word in bannedWords {
            XCTAssertFalse(
                joined.contains(word),
                "\(surface) contains the banned word \"\(word)\" — member-facing copy must not say it",
                file: file, line: line
            )
        }
    }

    private enum SweepError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from):
                return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    /// Walks up from this file to the repo root (the directory holding
    /// Tithe.xcodeproj) — same approach as `LinkFailureCopySupport
    /// .sourceFile`/`MiddleDotBanTests.repositoryRoot`, duplicated locally
    /// rather than shared (no test-utilities target in this project).
    private static func repositoryRoot(from filePath: String = #filePath) throws -> URL {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return directory
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SweepError.rootNotFound(filePath)
    }

    static func sourceFile(_ relativePath: String) throws -> String {
        let root = try repositoryRoot()
        return try String(contentsOf: root.appendingPathComponent(relativePath), encoding: .utf8)
    }

    /// Every `.swift` file under `relativeDirectory` (recursive), as paths
    /// relative to the repo root — for a retirement sweep that must cover
    /// "everywhere in the app target" rather than a fixed, easy-to-miss file
    /// list.
    static func swiftFiles(underRelativeDirectory relativeDirectory: String) throws -> [String] {
        let root = try repositoryRoot()
        let base = root.appendingPathComponent(relativeDirectory)
        guard let enumerator = FileManager.default.enumerator(
            at: base, includingPropertiesForKeys: nil
        ) else {
            return []
        }
        var results: [String] = []
        for case let url as URL in enumerator where url.pathExtension == "swift" {
            let relative = url.path.replacingOccurrences(of: root.path + "/", with: "")
            results.append(relative)
        }
        return results
    }
}
