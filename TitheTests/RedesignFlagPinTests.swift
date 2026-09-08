import XCTest

/// Part 2 plan 1, Task 1. `REDESIGN_ENABLED` is a compile-time flag that exists ONLY in the
/// project's Debug configuration, so Release ships the untouched path. Two pins:
/// (1) the pbxproj carries the flag in every `name = Debug;` build-settings block that sets
///     `SWIFT_ACTIVE_COMPILATION_CONDITIONS`, and in NO Release block;
/// (2) every `#if REDESIGN_ENABLED` in `Tithe/` is paired with an `#else` before its `#endif`,
///     so the shipped branch always compiles.
final class RedesignFlagPinTests: XCTestCase {
    private var repoRoot: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    }

    func test_flagIsSetInDebugConfigurationsOnly() throws {
        let pbx = try String(contentsOf: repoRoot.appendingPathComponent("Tithe.xcodeproj/project.pbxproj"), encoding: .utf8)
        // Split into build-settings blocks: each `isa = XCBuildConfiguration;` ... `name = X;`
        let blocks = pbx.components(separatedBy: "isa = XCBuildConfiguration;").dropFirst()
        var debugWithConditions = 0, debugWithFlag = 0, releaseWithFlag = 0
        for b in blocks {
            let isDebug = b.contains("name = Debug;"), isRelease = b.contains("name = Release;")
            let hasConditions = b.contains("SWIFT_ACTIVE_COMPILATION_CONDITIONS")
            let hasFlag = b.contains("REDESIGN_ENABLED")
            if isDebug && hasConditions { debugWithConditions += 1; if hasFlag { debugWithFlag += 1 } }
            if isRelease && hasFlag { releaseWithFlag += 1 }
        }
        XCTAssertGreaterThan(debugWithConditions, 0, "sweep guard: expected at least one Debug block with compilation conditions")
        XCTAssertEqual(debugWithFlag, debugWithConditions, "every Debug block that sets conditions must carry REDESIGN_ENABLED")
        XCTAssertEqual(releaseWithFlag, 0, "REDESIGN_ENABLED must never appear in a Release block")
    }

    func test_everyRedesignEnabledIfHasAnElse() throws {
        let root = repoRoot.appendingPathComponent("Tithe")
        let files = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)!
            .compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
        XCTAssertGreaterThan(files.count, 100, "sweep guard")
        var offenders: [String] = []
        var sites = 0
        for f in files {
            let lines = try String(contentsOf: f, encoding: .utf8).components(separatedBy: "\n")
            var depthStack: [(line: Int, isFlag: Bool, sawElse: Bool)] = []
            for (i, raw) in lines.enumerated() {
                let l = raw.trimmingCharacters(in: .whitespaces)
                // Only a BARE `#else` counts as the guaranteed fallback branch. `#elseif ...` also
                // starts with "#else" but does not guarantee compilation when its own condition is
                // false, so it must not satisfy this pin (see Task 1 review, Important 1 / Ruling R6).
                let isBareElse = l.hasPrefix("#else") && !l.hasPrefix("#elseif")
                if l.hasPrefix("#if ") { depthStack.append((i + 1, l.contains("REDESIGN_ENABLED"), false)) }
                else if isBareElse, !depthStack.isEmpty { depthStack[depthStack.count - 1].sawElse = true }
                else if l.hasPrefix("#endif"), let top = depthStack.popLast() {
                    if top.isFlag { sites += 1; if !top.sawElse { offenders.append("\(f.lastPathComponent):\(top.line)") } }
                }
            }
        }
        XCTAssertEqual(offenders, [], "#if REDESIGN_ENABLED without #else:\n" + offenders.joined(separator: "\n"))
        // Task 1 lands zero sites; later tasks add them. Recorded so the count is visible.
        print("REDESIGN_ENABLED sites: \(sites)")
    }
}
