import XCTest
@testable import Tithe

// MARK: - OnboardingRedesignCopyTests
//
// Pin home for the Onboarding Redesign slice's copy fixes (Task 1: theDeal
// headline — "the recorded miss"). Screen6C_TheDeal.swift shipped "Here's
// the deal." as a raw literal, never routed through CopyBank. feedback.md's
// locked vocabulary model (Aug 28, LOCKED section) and spec §3 ("Locked
// copy adoption") both settle on "Your Tithe." as the review-screen
// headline — the member-facing value noun capitalized per design-law.md's
// canonical vocabulary rule ("Tithe" always capitalized when it names the
// value, not the time period).

// MARK: - Task 1: theDeal headline

final class TheDealHeadlineCopyTests: XCTestCase {

    /// Verbatim pin — spec §3's locked string, quoted exactly.
    func testHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.TheDeal.headline, "Your Tithe.")
    }

    /// Capitalization check — design-law.md's canonical vocabulary rule:
    /// the member-facing "Tithe" is always capitalized when it names the
    /// value (as opposed to a generic lowercase use). The pre-redesign
    /// headline never used the word at all; this guards the new one from
    /// landing as the uncapitalized "tithe." the way two other onboarding
    /// surfaces briefly did (spec §3, "Future rail").
    func testHeadlineCapitalizesTheValueNoun() {
        XCTAssertTrue(
            CopyBank.TheDeal.headline.contains("Tithe"),
            "the value noun must appear, capitalized"
        )
        XCTAssertFalse(
            CopyBank.TheDeal.headline.contains(" tithe"),
            "a lowercase 'tithe' mid-string is the capitalization violation this pin exists to catch"
        )
    }

    /// The banned-vocabulary sweep (design-law.md: failure, winning/losing,
    /// punishment, fines, streaks, discipline, guilt, "owed"). A single
    /// two-word headline is a light sweep, but the mechanism is shared with
    /// every future addition to this file — see `OnboardingRedesignCopySupport`.
    func testHeadlineNeverUsesBannedVocabulary() {
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [CopyBank.TheDeal.headline],
            surface: "CopyBank.TheDeal"
        )
    }

    /// The mutant this test exists to kill: Screen6C_TheDeal.swift reverted
    /// to the raw "Here's the deal." literal instead of reading
    /// CopyBank.TheDeal.headline. A pin on the CopyBank string alone cannot
    /// catch that regression — the string would simply go unused — so this
    /// reads the source the way the compiler does (LinkFailureCopyTests'
    /// posture) and asserts the call site actually uses the CopyBank symbol.
    func testScreen6CUsesTheCopyBankHeadline() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen6C_TheDeal.swift")
        XCTAssertTrue(
            source.contains("CopyBank.TheDeal.headline"),
            "Screen6C_TheDeal.swift's headline Text must read CopyBank.TheDeal.headline, not a raw literal"
        )
        XCTAssertFalse(
            source.contains("Here's the deal"),
            "the recorded-miss literal (\"Here's the deal.\") must not remain in Screen6C_TheDeal.swift"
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
enum OnboardingRedesignCopySupport {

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
