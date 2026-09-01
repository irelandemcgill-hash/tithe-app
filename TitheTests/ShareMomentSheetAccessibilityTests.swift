import XCTest

// MARK: - ShareMomentSheetAccessibilityTests
//
// Task 4 Step 0 (Tabs & Surfaces, folded from Task 3's review LOW-1):
// `ShareMomentSheet.optInRow` applied `.accessibilityLabel` to a plain
// `HStack` without first collapsing it into one accessibility element via
// `.accessibilityElement(children: .combine)` — a label modifier on a
// container that is not itself an accessibility element has nothing to
// attach to, so it was silently inert. VoiceOver instead walked the row's
// `Text` (no accessible element of its own) and the `.labelsHidden()`
// `Toggle` (an unlabeled switch) as two separate, under-described stops.
//
// WHY THIS IS A SOURCE READ, NOT A HOSTED-VIEW PROBE. A `UIHostingController`
// probe (the technique `TabShellAccessibilityTests` uses) only works there
// because it targets a REAL `UITabBar`/`UITabBarItem` — genuine UIKit
// controls populated at layout time regardless of whether an assistive
// technology is running. `_UIHostingView`'s own internal SwiftUI
// accessibility tree is a different matter: probed directly (dumped via
// `accessibilityElements`/`accessibilityElementCount()` while building this
// fix), `ShareMomentSheet`'s hosting view reported ZERO accessibility
// elements at its root regardless of whether `.combine` was present — the
// tree is computed lazily against a live accessibility client (VoiceOver),
// not eagerly on layout, so that probe cannot distinguish the fixed state
// from the bug it is meant to catch. Reading the modifier chain in the
// working tree, the same idiom `MiddleDotBanTests` uses to locate and read
// source under `Tithe.xcodeproj`, is what is actually testable here: it
// pins BOTH that `.accessibilityElement(children: .combine)` is present AND
// that it comes before `.accessibilityLabel` in the chain — modifier order
// matters, since the label attaches to whatever `.combine` already
// produced.
//
// Mutation contract: removing `.accessibilityElement(children: .combine)`
// from `optInRow`, or reordering it after `.accessibilityLabel`, fails this
// test.
final class ShareMomentSheetAccessibilityTests: XCTestCase {

    func testOptInRowCombinesItsAccessibilityChildrenBeforeLabeling() throws {
        let source = try Self.optInRowSource()

        guard let combineRange = source.range(of: ".accessibilityElement(children: .combine)") else {
            XCTFail(
                "optInRow lost .accessibilityElement(children: .combine) — without it, .accessibilityLabel "
                + "has nothing to attach to and VoiceOver walks the Text and the label-less Toggle as two "
                + "separate, under-described stops instead of one row reading the opt-in prompt plus its "
                + "on/off state"
            )
            return
        }
        guard let labelRange = source.range(of: ".accessibilityLabel(ShareMomentSheetCopy.optInLabel)") else {
            XCTFail("optInRow lost its .accessibilityLabel(ShareMomentSheetCopy.optInLabel) call")
            return
        }

        XCTAssertTrue(
            combineRange.lowerBound < labelRange.lowerBound,
            ".accessibilityElement(children: .combine) must come BEFORE .accessibilityLabel in the modifier "
            + "chain — reordering them means the label attaches to nothing, same defect as omitting .combine"
        )
    }

    // MARK: - Source access (same idiom `MiddleDotBanTests` uses to locate and read the tree)

    private static func optInRowSource() throws -> String {
        let root = try repositoryRoot()
        let file = root.appendingPathComponent("Tithe/Screens/Community/ShareMomentSheet.swift")
        let full = try String(contentsOf: file, encoding: .utf8)

        guard let propertyStart = full.range(of: "private var optInRow: some View {") else {
            throw SweepError.rowNotFound
        }
        guard let propertyEnd = full.range(of: "\n    }", range: propertyStart.upperBound..<full.endIndex) else {
            throw SweepError.rowNotFound
        }
        return String(full[propertyStart.lowerBound..<propertyEnd.upperBound])
    }

    private enum SweepError: Error, CustomStringConvertible {
        case rootNotFound(String)
        case rowNotFound
        var description: String {
            switch self {
            case .rootNotFound(let from):
                return "could not locate Tithe.xcodeproj walking up from \(from) — this guard cannot verify a tree it cannot find"
            case .rowNotFound:
                return "could not locate ShareMomentSheet.optInRow in its own source — the property may have been renamed or restructured"
            }
        }
    }

    /// Walks up from this file until it finds the directory holding
    /// `Tithe.xcodeproj` — identical to `MiddleDotBanTests.repositoryRoot()`,
    /// duplicated locally rather than shared so this file has no
    /// cross-test-file dependency.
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
}
