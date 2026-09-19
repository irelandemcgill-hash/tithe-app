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

    /// CHANGED 2026-09-19 (register §T, founder verbatim: "B-reduced, freeze new asks, pause token
    /// plan after A1"). This method used to assert `releaseWithFlag == 0` — "REDESIGN_ENABLED must
    /// never appear in a Release block" — which was the correct invariant while Release shipped the
    /// pre-redesign UI. B-reduced ships the redesign, so the invariant INVERTS: the flag must be in
    /// the project's Release configuration too. The tripwire is not removed; it is re-pointed, and
    /// it now fails if the flag is dropped from EITHER configuration.
    ///
    /// Project-level, deliberately. `project.pbxproj` sets
    /// `SWIFT_ACTIVE_COMPILATION_CONDITIONS` in exactly two blocks — the project's own Debug
    /// (`GGG00004`) and Release (`GGG00005`) — and every target inherits through `$(inherited)`.
    /// The five non-app targets carry no flag site (verified 2026-09-19: the token appears in
    /// `Tithe/TitheApp.swift`, `Tithe/Screens/Home/HomeView.swift` and
    /// `Tithe/Screens/SessionSetupView.swift` and nowhere else in any source phase), so the reach
    /// is inert for them.
    ///
    /// *** NAMED MUTANT — deleting the Release line, or the Debug one, dies here. ***
    func test_theFlagIsDefinedInBothProjectConfigurations() throws {
        let pbx = try String(contentsOf: repoRoot.appendingPathComponent("Tithe.xcodeproj/project.pbxproj"), encoding: .utf8)
        let blocks = pbx.components(separatedBy: "isa = XCBuildConfiguration;").dropFirst()
        var debugWithConditions = 0, debugWithFlag = 0
        var releaseWithConditions = 0, releaseWithFlag = 0
        for b in blocks {
            let isDebug = b.contains("name = Debug;"), isRelease = b.contains("name = Release;")
            let hasConditions = b.contains("SWIFT_ACTIVE_COMPILATION_CONDITIONS")
            let hasFlag = b.contains("REDESIGN_ENABLED")
            if isDebug && hasConditions { debugWithConditions += 1; if hasFlag { debugWithFlag += 1 } }
            if isRelease && hasConditions { releaseWithConditions += 1; if hasFlag { releaseWithFlag += 1 } }
        }
        XCTAssertGreaterThan(debugWithConditions, 0, "sweep guard: at least one Debug block sets compilation conditions")
        XCTAssertEqual(debugWithFlag, debugWithConditions, "every Debug block that sets conditions must carry REDESIGN_ENABLED")
        XCTAssertGreaterThan(releaseWithConditions, 0, "sweep guard: at least one Release block sets compilation conditions")
        XCTAssertEqual(releaseWithFlag, releaseWithConditions,
                       "B-reduced (register §T): every Release block that sets conditions must carry REDESIGN_ENABLED — the App Store build IS the redesign")
    }

    /// The Release configuration must NOT gain `DEBUG` along with the flag. Nothing in the diff
    /// suggests it would; this exists because the two tokens sit on the same line in the Debug
    /// block and a copy-paste of that line is the obvious way to make this change wrong. A Release
    /// build that defines DEBUG would ship the seeds, the mock money services, the paywall bypass
    /// and the fixture router — the failure this whole file exists to prevent, inverted.
    func test_theReleaseConfigurationNeverDefinesDEBUG() throws {
        let pbx = try String(contentsOf: repoRoot.appendingPathComponent("Tithe.xcodeproj/project.pbxproj"), encoding: .utf8)
        let blocks = pbx.components(separatedBy: "isa = XCBuildConfiguration;").dropFirst()
        for b in blocks where b.contains("name = Release;") {
            guard let line = b.components(separatedBy: "\n").first(where: { $0.contains("SWIFT_ACTIVE_COMPILATION_CONDITIONS") }) else { continue }
            XCTAssertFalse(line.contains("DEBUG"), "a Release configuration must never define DEBUG:\n\(line)")
        }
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
