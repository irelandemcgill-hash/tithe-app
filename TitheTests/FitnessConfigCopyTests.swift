import XCTest
@testable import Tithe

// MARK: - Task 10: fitness rail single-unit model (OB-2)

/// `Screen11_FitnessConfig`'s two internally-navigated steps (fitGoal →
/// fitTarget, controller ruling R-T10-2 — one `OnboardingScreen` case, no
/// routing-spine change). Copy pins + source-scans, same shape as every
/// other task on the branch. Carried from the retired onboarding-redesign lane's
/// OnboardingRedesignCopyTests.swift (739344a) at the founder's conversion, 2026-09-10.
final class FitnessConfigCopyTests: XCTestCase {

    func testGoalHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.FitnessConfig.goalHeadline, "How do you want it measured?")
    }

    func testTargetHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.FitnessConfig.targetHeadline, "How much?")
    }

    func testFitnessConfigCopyNeverUsesBannedVocabulary() {
        FitnessConfigCopySupport.assertNoBannedVocabulary(
            in: [
                CopyBank.FitnessConfig.goalHeadline,
                CopyBank.FitnessConfig.goalSub,
                CopyBank.FitnessConfig.targetHeadline,
                CopyBank.FitnessConfig.changeableNote,
            ],
            surface: "CopyBank.FitnessConfig"
        )
    }

    /// design-law's 2026-08-28 vocabulary migration additionally banned
    /// "window" member-facing (ship-check.sh's own dated note) — a word
    /// this screen's copy is especially likely to reach for ("your goal
    /// window", "the target window") given its neighbor
    /// `FitnessExitDecisionView`/`SessionService.chooseFitnessEarnBack`
    /// both speak of an earn-back "window" internally. `OnboardingRedesign
    /// CopySupport.bannedWords` does not carry this word (scoped to this
    /// file's OWN pre-existing sweep, task-10-report.md flags widening it
    /// as out of scope), so this pin checks it directly rather than
    /// silently relying on a list that does not include it.
    func testFitnessConfigCopyNeverSaysWindow() {
        let strings = [
            CopyBank.FitnessConfig.goalHeadline,
            CopyBank.FitnessConfig.goalSub,
            CopyBank.FitnessConfig.targetHeadline,
            CopyBank.FitnessConfig.changeableNote,
        ]
        for string in strings {
            XCTAssertFalse(
                string.lowercased().contains("window"),
                "CopyBank.FitnessConfig must not say \"window\" — banned member-facing per design-law's 2026-08-28 vocabulary migration"
            )
        }
    }

    /// The mutant this guards: `Screen11_FitnessConfig.swift` reverting to
    /// raw literals instead of the `CopyBank.FitnessConfig` symbols, or
    /// losing either step of the split.
    func testScreen11UsesTheCopyBankFitnessConfigStrings() throws {
        let source = try FitnessConfigCopySupport.sourceFile("Tithe/Screens/Screen11_FitnessConfig.swift")
        XCTAssertTrue(source.contains("CopyBank.FitnessConfig.goalHeadline"))
        XCTAssertTrue(source.contains("CopyBank.FitnessConfig.goalSub"))
        XCTAssertTrue(source.contains("CopyBank.FitnessConfig.targetHeadline"))
        XCTAssertTrue(source.contains("CopyBank.FitnessConfig.changeableNote"))
        XCTAssertFalse(
            source.contains("Let your body unlock"),
            "the retired compound-model headline literal must not remain"
        )
        XCTAssertFalse(
            source.contains("Add active minutes"),
            "the retired compound-secondary toggle copy must not remain"
        )
    }

    /// R-T10-2, the architectural ruling itself, verified at the source
    /// level: `OnboardingScreen` must gain NO new case for this split, and
    /// `Screen11_FitnessConfig` must manage its own two-step navigation
    /// rather than routing through `OnboardingState`.
    func testScreen11ManagesItsOwnTwoStepNavigation_noNewOnboardingScreenCase() throws {
        let screen11 = try FitnessConfigCopySupport.sourceFile("Tithe/Screens/Screen11_FitnessConfig.swift")
        XCTAssertTrue(
            screen11.contains("enum Step"),
            "the fitGoal/fitTarget split must be an internal step enum, not new OnboardingScreen cases"
        )
        XCTAssertTrue(screen11.contains("case fitGoal"))
        XCTAssertTrue(screen11.contains("case fitTarget"))

        let onboardingState = try FitnessConfigCopySupport.sourceFile("Tithe/OnboardingState.swift")
        XCTAssertFalse(
            onboardingState.contains("case fitGoal") || onboardingState.contains("case fitTarget"),
            "R-T10-2: OnboardingScreen must gain no new case for the fitness split — ResequenceRoutingTests' literal spine arrays must stay untouched"
        )
    }

    /// Writes go through the ONE single-unit write path — never a direct
    /// `saveStepsBenchmark`/`saveActiveMinutesEnabled(true)` call that
    /// could reintroduce the retired compound model at the write site.
    func testScreen11WritesOnlyThroughTheSingleUnitSavePath() throws {
        let source = try FitnessConfigCopySupport.sourceFile("Tithe/Screens/Screen11_FitnessConfig.swift")
        XCTAssertTrue(
            source.contains("saveSingleUnitFitnessGoal(type:"),
            "Screen11 must write through OnboardingStore.saveSingleUnitFitnessGoal, the one path that always retires the compound secondary"
        )
        XCTAssertFalse(
            source.contains("saveActiveMinutesEnabled(true)"),
            "Screen11 must never directly arm the retired compound secondary"
        )
    }
}

// MARK: - Shared test-file plumbing

/// Non-test namespace so every task landing a pin in this file (this
/// slice's designated pin home, per the plan) can share the banned-
/// vocabulary sweep and source-locating helpers without XCTest trying to
/// run them as test cases. Mirrors `LinkFailureCopySupport` — duplicated
/// rather than shared, since there is no test-utilities target in this
/// project.
enum FitnessConfigCopySupport {

    /// design-law.md "Vocabulary (canonical)": "Banned language: failure,
    /// winning/losing, punishment, fines, streaks, discipline, guilt,
    /// 'owed'." Case-insensitive substring match — deliberately blunt, the
    /// same posture as LinkFailureCopySupport's sweep.
    static let bannedWords = [
        "failure", "fail", "winning", "losing", "punishment", "fine", "fines",
        "streak", "discipline", "guilt", "owed",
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
    /// Tithe.xcodeproj), then reads `relativePath` from there. Same
    /// approach as `LinkFailureCopySupport.sourceFile`.
    static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SweepError.rootNotFound(filePath)
    }
}
