import XCTest
@testable import Tithe

// MARK: - CharityPickerPillClearanceTests
//
// Task 12 gate fix: `Screen9C_CharityPicker`'s fixed "CONTINUE" pill overlapped
// the third charity card's subtitle on initial render (gate-evidence
// `18-charityPicker.png`, disclosure 5 in `gate-packet.md`). `Screen9C_
// CharityPicker` is a SwiftUI view with real geometry (`ScrollView`,
// `.onGeometryChange`) that XCTest cannot meaningfully drive — same posture
// `StatementScreenTests` documents for `StatementScreen` — so this file is a
// source-scan pin, matching that file's house convention (own duplicated
// `sourceFile` helper, no shared test-utilities target).
//
// ROOT CAUSE: a bottom padding applied to the ScrollView's CONTENT only
// widens the scrollABLE range — the last card's on-screen position at
// initial render (scroll offset zero) is a function of everything ABOVE it
// (header + earlier cards), never of trailing padding after it. The old code
// applied `pillClearance` as `.padding(.bottom, pillClearance)` INSIDE the
// scrolled VStack, so it did nothing for unscrolled content tall enough to
// reach the pill's fixed screen position — exactly what the third card did.
//
// THE FIX pins two things: (1) `pillClearance` insets the ScrollView's own
// FRAME (`.padding(.bottom, pillClearance)` applied to the ScrollView itself,
// clipping its viewport above the pill at every scroll offset, including
// zero) rather than only its content; (2) the state's default value is
// composed from named `Space` design tokens plus the pill's own known
// geometry, not a bare magic pixel literal (the old `116`).
//
// NAMED MUTANT: revert `.padding(.bottom, pillClearance)` from the
// ScrollView's own frame back onto the inner VStack's content (the exact
// pre-fix shape) — `testPillClearanceInsetsTheScrollViewsFrameNotJustItsContent`
// dies. Restored byte-identical after verification.

final class CharityPickerPillClearanceTests: XCTestCase {

    // MARK: - Frame inset (the structural fix)

    /// The pill's measured clearance must be applied to the ScrollView's own
    /// frame — immediately after the ScrollView closes — not buried inside
    /// its scrolled content. This is the exact adjacency the fix introduced:
    /// the `.animation` modifier that used to be the LAST thing before the
    /// content's own `.padding(.bottom, pillClearance)` is now followed by
    /// the ScrollView's closing brace and THEN `.padding(.bottom,
    /// pillClearance)` outside it.
    func testPillClearanceInsetsTheScrollViewsFrameNotJustItsContent() throws {
        let source = try CharityPickerTestSupport.charityPickerSource()
        XCTAssertTrue(
            source.range(
                of: #"\.animation\(AppMotion\.dropdown,\s*value:\s*selection\?\.id\)\s*\}\s*\.padding\(\.bottom,\s*pillClearance\)"#,
                options: .regularExpression
            ) != nil,
            "pillClearance must inset the ScrollView's own frame (applied immediately after its closing brace), not just its scrolled content — a content-only inset does nothing at initial render, before any scroll has happened"
        )
    }

    /// The inverse of the above: the OLD, broken shape had `pillClearance`
    /// as the scrolled content's own trailing padding, immediately followed
    /// by the `.animation` modifier that closes the content chain. If a
    /// future edit reintroduces that ordering (even alongside a correct
    /// frame inset elsewhere) the mechanism has regressed to content-only.
    func testPillClearanceIsNotAppliedAsTheScrollContentsOwnTrailingPadding() throws {
        let source = try CharityPickerTestSupport.charityPickerSource()
        XCTAssertNil(
            source.range(
                of: #"\.padding\(\.bottom,\s*pillClearance\)\s*\.animation\(AppMotion\.dropdown"#,
                options: .regularExpression
            ),
            "pillClearance must not be the scroll content's own trailing padding (the pre-fix shape) — it must inset the ScrollView's frame instead"
        )
    }

    // MARK: - Safe-area-relative default (not a magic pixel)

    /// The old default was a bare literal, `116`, with no traceable
    /// derivation. Guards against that literal (or the bug it produced)
    /// silently returning.
    func testPillClearanceDefaultIsNotTheOldMagicPixelLiteral() throws {
        let source = try CharityPickerTestSupport.charityPickerSource()
        XCTAssertFalse(
            source.contains("= 116"),
            "the old hardcoded pillClearance default (116) must not reappear in Screen9C_CharityPicker"
        )
    }

    /// The replacement default must be composed from named `Space` tokens
    /// (safe-area-relative design tokens) referencing the pill's own known
    /// padding, not a fresh unexplained pixel count.
    func testPillClearanceDefaultIsComposedFromSpaceTokens() throws {
        let source = try CharityPickerTestSupport.charityPickerSource()
        XCTAssertTrue(
            source.contains("pillClearanceEstimate"),
            "the default must be a named, derived constant rather than an inline literal"
        )
        guard let range = source.range(of: #"pillClearanceEstimate:\s*CGFloat\s*=\s*[^\n]+"#, options: .regularExpression) else {
            XCTFail("could not find the pillClearanceEstimate derivation")
            return
        }
        let derivation = String(source[range])
        XCTAssertTrue(derivation.contains("Space.lg"), "the estimate must account for the pill's own top padding (Space.lg)")
        XCTAssertTrue(derivation.contains("Space.xxl"), "the estimate must account for the pill's own bottom padding (Space.xxl)")
    }

    /// `Screen9C_CharityPicker`'s state must still start from that derived
    /// estimate (not a fresh literal reintroduced at the `@State` site).
    func testPillClearanceStateDefaultsToTheDerivedEstimate() throws {
        let source = try CharityPickerTestSupport.charityPickerSource()
        XCTAssertTrue(
            source.contains("@State private var pillClearance: CGFloat = Screen9C_CharityPicker.pillClearanceEstimate"),
            "pillClearance must default to the derived, named estimate, not a literal"
        )
    }
}

// MARK: - Shared test-file plumbing
//
// Duplicated (not shared with `StatementScreenTestSupport`/`OnboardingRedesignCopySupport`)
// per this project's own stated convention (no test-utilities target) — see
// `StatementScreenTests.swift`'s own doc comment for the same posture.

enum CharityPickerTestSupport {

    private enum SweepError: Error, CustomStringConvertible {
        case rootNotFound(String)
        case structNotFound
        var description: String {
            switch self {
            case .rootNotFound(let from):
                return "could not locate Tithe.xcodeproj walking up from \(from)"
            case .structNotFound:
                return "could not locate Screen9C_CharityPicker's struct body in Screen6_Redirect.swift"
            }
        }
    }

    /// The full `Screen6_Redirect.swift` source.
    static func fullSource(from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent("Tithe/Screens/Screen6_Redirect.swift"), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SweepError.rootNotFound(filePath)
    }

    /// Isolated to `Screen9C_CharityPicker`'s own struct body — scans must
    /// never accidentally match `MethodSwitcherSheet`'s separate
    /// `pillClearance` (same file, same mechanism, explicitly out of this
    /// task's scope — the brief pins this screen only).
    static func charityPickerSource(from filePath: String = #filePath) throws -> String {
        let full = try fullSource(from: filePath)
        guard let startRange = full.range(of: "struct Screen9C_CharityPicker: View {") else {
            throw SweepError.structNotFound
        }
        let remainder = full[startRange.lowerBound...]
        guard let endRange = remainder.range(of: "\n}\n\n// MARK: - Method Switcher") else {
            throw SweepError.structNotFound
        }
        return String(remainder[remainder.startIndex..<endRange.lowerBound])
    }
}
