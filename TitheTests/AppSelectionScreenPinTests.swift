import XCTest
@testable import Tithe

/// Part 2 plan 1a (FD-19/FD-20). The screen is pure: two states, approved strings only.
final class AppSelectionScreenPinTests: XCTestCase {
    func test_footnoteIsTheSpecFormulaForTheSetState() {
        XCTAssertEqual(AppSelectionScreen.footnote(for: .set(apps: 4, categories: 1)), "4 selected")
        XCTAssertEqual(AppSelectionScreen.footnote(for: .set(apps: 0, categories: 3)), "0 selected",
                       "the footnote counts apps only; categories are their own row")
        XCTAssertEqual(AppSelectionScreen.footnote(for: .choose), "Apple shows the list. Tithe only ever sees a count.")
    }

    func test_approvedStringsOnlyAndNoShieldedAppList() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let s = try String(contentsOf: root.appendingPathComponent("Tithe/Screens/Redesign/AppSelectionScreen.swift"), encoding: .utf8)
        for approved in ["What gets shielded.", "These apps close while you reclaim.", "You choose them from your own phone, in the next step.",
                         "Apple shows the list. Tithe only ever sees a count.", "Choose apps", "Continue", "Edit selection",
                         "Apps", "Categories", "Chosen one by one in the picker.", "Every app in the category, including ones you install later."] {
            XCTAssertTrue(s.contains("\"\(approved)"), "missing approved string: \(approved)")
        }
        XCTAssertFalse(s.contains("RedesignShieldedApp"), "the fixed eight-app list is gone (FD-19)")
        XCTAssertFalse(s.contains("TitheChoiceList"), "no checkable list before the picker (FD-19)")
        // 2026-09-08 final-review wave (I4): the scan used to split the WHOLE file (comments
        // included) on `"`, so a stray unbalanced quote or an em dash inside a doc comment
        // (this file grew a long header comment in the final-review wave, quoting the
        // prototype's own template strings) could mis-parse the rest of the file into the
        // string-literal parity, or trip the banned-token check on prose that was never a
        // rendered string. `codeOnly` strips everything from the first `//` on each line —
        // same technique `OnboardingFinalScreensPinTests.codeOnly` already established — so
        // the banned-token scan only ever sees actual string literals.
        let codeOnly = Self.codeOnly(s)
        for banned in ["failure", "punishment", "fine", "streak", "discipline", "guilt", "owed", "window", "—", "!"] {
            let strings = codeOnly.components(separatedBy: "\"").enumerated().filter { $0.offset % 2 == 1 }.map(\.element)
            XCTAssertFalse(strings.contains { $0.localizedCaseInsensitiveContains(banned) }, "banned token in a string literal: \(banned)")
        }
    }

    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }
}
