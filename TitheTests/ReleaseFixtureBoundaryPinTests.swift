import XCTest

/// Release-compile boundary (integration plan Part 1, Task 1). `ScreenFixtures` is
/// `#if DEBUG` in its entirety (`Tithe/Debug/ScreenFixtures.swift`). A redesign screen
/// that reads it AT ALL — as a default property value, wrapped inside another call, or
/// inline in a view body — cannot compile in Release. This sweep reads the source tree
/// from disk and fails on any `ScreenFixtures.` token under `Tithe/Screens/Redesign/`
/// or `Tithe/Components/Redesign/` that is not inside a `#Preview` block, a `#if DEBUG`
/// region, or a comment.
///
/// The first round of this task shipped a narrower check (`line.contains("= ScreenFixtures.")`).
/// It was strengthened after enumeration found four sites the literal-default form cannot
/// see — `AmountFutureScreen.swift`'s two `RedesignAmountPolicy.clamped(Double(truncating:
/// ScreenFixtures.futureAmount …))` defaults and `FitTargetScreen.swift`'s two
/// `Double(ScreenFixtures.fitnessStepTarget)` ones — plus eleven body-level reads in
/// `HomeScreen.swift` that are not defaults at all. A pin that stays green while Release
/// fails to compile is not a pin, so the token itself is what is swept.
///
/// Comments are exempt because a comment cannot breach a compile boundary, and six doc
/// comments in these directories legitimately name `ScreenFixtures.<constant>` in prose
/// while explaining exactly this boundary.
final class ReleaseFixtureBoundaryPinTests: XCTestCase {

    private var repoRoot: URL {
        // TitheTests/ReleaseFixtureBoundaryPinTests.swift → repo root
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    }

    private func swiftFiles(under dir: String) throws -> [URL] {
        let root = repoRoot.appendingPathComponent(dir)
        let e = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)!
        return e.compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
    }

    /// Lines that are inside `#Preview { … }`, between `#if DEBUG` and `#endif`, or are
    /// comments are exempt. Everything else that names `ScreenFixtures.` is an offender.
    private func offendingLines(in file: URL) throws -> [Int] {
        let lines = try String(contentsOf: file, encoding: .utf8).components(separatedBy: "\n")
        var offenders: [Int] = []
        var debugDepth = 0
        var previewBraceDepth = 0
        var inPreview = false
        for (i, raw) in lines.enumerated() {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("#if DEBUG") { debugDepth += 1 }
            if line.hasPrefix("#endif") && debugDepth > 0 { debugDepth -= 1 }
            if line.hasPrefix("#Preview") { inPreview = true; previewBraceDepth = 0 }
            if inPreview {
                previewBraceDepth += line.filter { $0 == "{" }.count
                previewBraceDepth -= line.filter { $0 == "}" }.count
                if previewBraceDepth <= 0 && line.contains("}") { inPreview = false }
                continue
            }
            if debugDepth > 0 { continue }
            if line.hasPrefix("//") { continue }
            if line.contains("ScreenFixtures.") { offenders.append(i + 1) }
        }
        return offenders
    }

    func test_noScreenFixturesReferencesOutsideDebug() throws {
        let files = try swiftFiles(under: "Tithe/Screens/Redesign") + swiftFiles(under: "Tithe/Components/Redesign")
        XCTAssertGreaterThan(files.count, 40, "sweep guard: the redesign dirs should hold >40 files")
        var report: [String] = []
        for f in files.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            for line in try offendingLines(in: f) { report.append("\(f.lastPathComponent):\(line)") }
        }
        XCTAssertEqual(report, [], "Release-compile boundary breached (\(report.count) site(s)):\n"
                       + report.joined(separator: "\n"))
    }

    /// Both shapes the boundary has actually been breached in: the plain default and a
    /// reference WRAPPED in another call. The wrapped form is the one the first draft of
    /// this pin could not see.
    func test_sweepDetectsAPlantedOffender() throws {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("planted-\(UUID()).swift")
        try """
        struct X { var a: String = ScreenFixtures.dateLabel }
        struct Y { var a: Double = Double(ScreenFixtures.fitnessStepTarget) }
        // a comment naming ScreenFixtures.dateLabel is not an offender
        #Preview("y") { Y() }
        """.write(to: tmp, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tmp) }
        XCTAssertEqual(try offendingLines(in: tmp), [1, 2])
    }
}
