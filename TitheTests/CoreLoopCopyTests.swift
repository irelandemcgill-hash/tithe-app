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
