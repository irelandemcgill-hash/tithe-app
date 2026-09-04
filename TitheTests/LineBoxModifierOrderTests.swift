import XCTest

// MARK: - LineBoxModifierOrderTests
//
// Phase 9a Task 0(a). A PROGRAM-WIDE source sweep for one ordering rule:
//
//     `.fixedSize(horizontal: false, vertical: true)` must never appear BEFORE
//     `.titheLineBox(…)` in the same modifier chain.
//
// WHY THE ORDER IS LOAD-BEARING. `.titheLineBox` is this app's CSS-line-height
// emulation: it measures the face's own natural line box, works out the leading
// the design's `line-height` multiplier asks for, and applies it as padding plus
// a `lineSpacing`. `.fixedSize(vertical:)` freezes the view at the ideal height
// the modifiers BELOW it report. Placed first, it freezes the height BEFORE the
// line box has widened it, and every line after the first is clipped away — a
// three-line block renders as one line, at the wrong baseline, with the rest of
// the screen pulled up behind it.
//
// It fails silently. The build is green, the linter is green, the copy is
// correct, the tokens are correct — the picture is simply wrong, and only a
// reference diff catches it. `phase8-report.md` §5.2 measured it at **5.19
// percentage points on `commNormal` alone** (8.37% -> 3.18%) and then found 28
// further sites still carrying the wrong order across the Phase 6 and Phase 7
// screens, several on screens whose diffs were inside their gates and so would
// never have been re-examined. That is what makes this a sweep and not a
// per-screen pin: the rule is program-wide, the damage is invisible per screen,
// and the sites were introduced one at a time by hand.
//
// LIMITATION, STATED HONESTLY. Like `MiddleDotBanTests`, this reads the working
// tree located from `#filePath`, so it verifies the checkout rather than the
// built binary, and it FAILS rather than skips when it cannot find the tree — a
// guard that quietly finds nothing to check is the "green suite that proves
// nothing" failure `scripts/ship-check.sh` legislates against.
//
// Named mutant (Phase 9a): the two modifiers swapped back on
// `ObligationScreens.swift`'s `ObLapsedScreen` headline — verified to fail
// `testNoFixedSizePrecedesALineBoxAnywhereInTheApp`, then restored
// byte-identical (`diff` recorded in the Phase 9a report).
final class LineBoxModifierOrderTests: XCTestCase {

    /// Source roots that compile into shipping targets. `TitheTests` is excluded
    /// deliberately: this file quotes both modifiers in order to assert on them.
    private static let sourceRoots = [
        "Tithe",
        "TitheWidgets",
        "TitheWatch",
    ]

    // MARK: - The guard

    func testNoFixedSizePrecedesALineBoxAnywhereInTheApp() throws {
        let root = try Self.repositoryRoot()
        let files = try Self.swiftFiles(under: root)

        XCTAssertGreaterThan(
            files.count, 100,
            "the sweep found \(files.count) Swift files under \(root.path) — that is not this "
            + "app, and a guard that scans nothing passes for the wrong reason"
        )

        // The sweep must actually be looking at chains that use the modifier at
        // all, or a refactor that renamed `.titheLineBox` would leave it green
        // over a codebase it no longer understands.
        var chainsSeen = 0
        var violations: [String] = []
        for file in files {
            let source = try String(contentsOf: file, encoding: .utf8)
            let relative = file.path.replacingOccurrences(of: root.path + "/", with: "")
            let result = Self.scan(source, path: relative)
            chainsSeen += result.lineBoxChains
            violations += result.violations
        }

        XCTAssertGreaterThan(
            chainsSeen, 100,
            "the sweep found only \(chainsSeen) modifier chains containing `.titheLineBox` — "
            + "the redesign has hundreds, so either the tree is wrong or the modifier was "
            + "renamed and this guard is no longer guarding anything"
        )

        XCTAssertEqual(
            violations, [],
            "`.fixedSize` placed before `.titheLineBox` collapses a multi-line box to one "
            + "line, silently. Move the `.fixedSize` after the `.titheLineBox`. Found:\n"
            + violations.joined(separator: "\n")
        )
    }

    /// The guard's own mutation evidence, permanently. `scan` IS the test; if it
    /// stopped detecting the ordering, the sweep above would go green across a
    /// codebase full of collapsed boxes, which is exactly the state Phase 8
    /// found the tree in.
    func testTheSweepDetectsTheOrderingAndDoesNotFireOnTheCorrectOne() {
        let wrong = Self.scan(
            """
            Text(x)
                .font(f)
                .fixedSize(horizontal: false, vertical: true)
                .titheLineBox(.bodySmall)
            """,
            path: "F.swift"
        )
        XCTAssertEqual(wrong.violations.count, 1, "the collapsing order must be caught")
        XCTAssertEqual(wrong.lineBoxChains, 1)

        let right = Self.scan(
            """
            Text(x)
                .font(f)
                .titheLineBox(.bodySmall)
                .fixedSize(horizontal: false, vertical: true)
            """,
            path: "F.swift"
        )
        XCTAssertEqual(right.violations, [], "the correct order must not fire")
        XCTAssertEqual(right.lineBoxChains, 1)

        // The real shape the fixes took: a `.frame` sits between the two, and
        // the `.fixedSize` goes last of the three.
        let withFrame = Self.scan(
            """
            Text(x)
                .titheLineBox(.subLarge)
                .frame(maxWidth: m, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            """,
            path: "F.swift"
        )
        XCTAssertEqual(withFrame.violations, [], "an intervening .frame is fine in the right order")

        // Two SEPARATE views, the first ending in `.fixedSize` and the next
        // beginning a new chain that uses `.titheLineBox`, must not be read as
        // one chain — otherwise the sweep invents violations and gets disabled.
        let twoChains = Self.scan(
            """
            VStack {
                Text(a)
                    .titheLineBox(.bodySmall)
                    .fixedSize(horizontal: false, vertical: true)
                Text(b)
                    .titheLineBox(.bodySmall)
            }
            """,
            path: "F.swift"
        )
        XCTAssertEqual(twoChains.violations, [], "a new view starts a new chain")
        XCTAssertEqual(twoChains.lineBoxChains, 2)

        // A chain with no `.titheLineBox` at all is none of this rule's business.
        let unrelated = Self.scan(
            """
            Text(x)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
            """,
            path: "F.swift"
        )
        XCTAssertEqual(unrelated.violations, [], "`.fixedSize` on its own is not a violation")
        XCTAssertEqual(unrelated.lineBoxChains, 0)
    }

    // MARK: - The scanner
    //
    // A modifier chain, for this rule's purposes, is a maximal run of lines whose
    // first non-whitespace character is `.`. That is how every screen file in
    // this repo is written and how `swift-format` keeps them, and it is
    // deliberately syntactic rather than semantic: a rule that has to parse
    // Swift to fire is a rule that stops firing the first time it meets a
    // construct it does not know.
    //
    // Comment lines inside a chain do not break it — several of the fixed sites
    // carry a dated correction between the two modifiers — but a comment cannot
    // itself be a modifier, so `//`-leading lines are skipped rather than
    // treated as chain members.

    struct ScanResult {
        var violations: [String] = []
        /// Chains that contain a `.titheLineBox`, so the sweep can prove it is
        /// looking at something.
        var lineBoxChains = 0
    }

    static func scan(_ source: String, path: String) -> ScanResult {
        var result = ScanResult()

        var inChain = false
        var pendingFixedSizeLine: Int?
        var chainHasLineBox = false

        func closeChain() {
            if chainHasLineBox { result.lineBoxChains += 1 }
            inChain = false
            pendingFixedSizeLine = nil
            chainHasLineBox = false
        }

        for (offset, rawLine) in source.components(separatedBy: "\n").enumerated() {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            let number = offset + 1

            if line.hasPrefix("//") || line.isEmpty { continue }

            guard line.hasPrefix(".") else { closeChain(); continue }

            inChain = true
            if line.hasPrefix(".fixedSize"), pendingFixedSizeLine == nil {
                pendingFixedSizeLine = number
            }
            if line.hasPrefix(".titheLineBox") {
                chainHasLineBox = true
                if let fixedSize = pendingFixedSizeLine {
                    result.violations.append(
                        "\(path):\(fixedSize) — .fixedSize precedes .titheLineBox at :\(number)"
                    )
                    pendingFixedSizeLine = nil
                }
            }
        }
        if inChain { closeChain() }

        return result
    }

    // MARK: - Locating the tree

    private enum SweepError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from):
                return "could not locate Tithe.xcodeproj walking up from \(from) — the line-box "
                     + "order sweep cannot verify a tree it cannot find, and passing without "
                     + "checking is worse than failing"
            }
        }
    }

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

    private static func swiftFiles(under root: URL) throws -> [URL] {
        var found: [URL] = []
        for name in sourceRoots {
            let directory = root.appendingPathComponent(name)
            guard let walker = FileManager.default.enumerator(
                at: directory, includingPropertiesForKeys: nil
            ) else { continue }
            for case let url as URL in walker where url.pathExtension == "swift" {
                found.append(url)
            }
        }
        return found.sorted { $0.path < $1.path }
    }
}
