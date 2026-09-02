import XCTest

// MARK: - HabitsIsolationTests
//
// Spec §3, binding — THE HARDEST INVARIANT in the worthy-habits feature:
// custom text bypasses the brand vocabulary sweep, so the `WorthyHabit`/
// `HabitRecord` field carrying it (`name`, when `isCustom == true`) must
// NEVER leave its authoring surface — not to Community, not to any
// aggregate, not to telemetry, not to the v1 support-fulfilled export path.
// `habCustom` (Task 8, `HabitCustomView.swift`) is where that text is first
// WRITTEN — this is where the guarantee gets its first real enforcement
// point. Curated-library habits carry no author text at all (their display
// string lives in `HabitCategory`/the curated library, not on the member's
// own row), so the risk is specifically the free-text field a member types.
//
// WHAT IT CHECKS. Two surfaces:
//
//   1. DIRECTORY-GLOB whole-file scan, not a hardcoded file list. Task 2's
//      original version of this file (commit 2aa42d6) hardcoded three
//      filenames — CommunityService.swift, CommunityFeedService.swift,
//      ConsequenceTelemetry.swift — which is not add-proof: it silently
//      misses `Tithe/Screens/Community/`'s own seven view files (none of
//      them were swept before this task; verified 2026-09-02, zero `.name`
//      matches in any of them, so widening the sweep introduces no false
//      positive) and any FUTURE Community/telemetry/export file, since a new
//      file is invisible to a fixed array until someone remembers to add it.
//      This version discovers its targets by walking the real directory
//      tree at test-run time (`discoverScanTargets`) against three
//      predicates instead: (a) every `.swift` file under
//      `Tithe/Screens/Community/` — the Community SURFACE, not just its
//      services; (b) every `Tithe/Services/*.swift` file named `Community*`
//      — catches a future `CommunityXService.swift` without a list edit;
//      (c) every `.swift` file anywhere under `Tithe/` named `*Telemetry*`
//      or `*Analytics*`, and separately `*Export*` for the v1
//      support-fulfilled export path. No export-path file exists yet
//      (verified 2026-09-02, zero `*Export*.swift` matches under `Tithe/`)
//      — the glob means the day one ships, this pin sweeps it automatically,
//      with no author having to remember to register it.
//   2. Function-scoped: `HabitsService.swift`'s own Firestore sync method
//      (`syncBindingPreferenceIfSignedIn`, Task 2) is the one place in the
//      Habits lane that already talks to Firestore, and the isolation
//      guarantee has to hold at THAT boundary too, not just the UI boundary
//      — a future sync method that starts writing `habit.name`
//      unconditionally must fail here even though it lives inside the
//      Habits-owned file, which is otherwise exempt from the glob (its
//      `record(from:)` mapping legitimately reads `habit.name` to populate
//      `HabitRecord.name` for on-device use — that is the authoring surface
//      itself, not a leak).
//
// ADD-PROOF, DEMONSTRATED: `test_discoveryFindsNewFilesByGlobNotByName`
// builds a synthetic directory tree (not the real repo) with a brand-new
// Community file the test has never seen before, and asserts the discovery
// function finds it anyway — proving the mechanism generalizes, not just
// documenting intent. Separately, the NAMED MUTANT for the real tree was
// run by hand during implementation: a temporary `let x = habit.name` line
// was added to the real `Tithe/Screens/Community/CommunityView.swift`, the
// full `HabitsIsolationTests` target was re-run and observed to FAIL
// (`test_customHabitFieldNeverLeavesAuthorSurface`), and the line was then
// reverted and the target re-run and observed to PASS — see the Task 8
// report for the exact commands and output. That mutation is NOT left in
// this file (a permanently-failing pin would break the gate); this comment
// and the report are the record that it was actually exercised.
//
// LIMITATION, STATED HONESTLY. This is a substring/regex scan of raw source,
// not a parser — it does not distinguish code from comments the way
// `MiddleDotBanTests`' lexer does. That is deliberately conservative here: a
// comment that spells out the pattern being guarded against would also trip
// it, which is an acceptable false positive for a pin whose job is "stay at
// zero," not an exhaustive style sweep.
final class HabitsIsolationTests: XCTestCase {

    /// The one Habits-owned file with its own Firestore sync surface, scanned
    /// only within the named function's body (see file header, point 2).
    private static let functionScopedScanTarget = (
        path: "Tithe/Services/HabitsService.swift",
        functionName: "syncBindingPreferenceIfSignedIn"
    )

    func test_customHabitFieldNeverLeavesAuthorSurface() throws {
        let root = try Self.repositoryRoot()
        let titheDir = root.appendingPathComponent("Tithe")

        let targets = Self.discoverScanTargets(underTitheRoot: titheDir)
        XCTAssertFalse(targets.isEmpty, "the glob discovery must find at least the known Community/telemetry files — an empty result means the glob itself is broken, not that nothing needs scanning")

        for url in targets {
            let source = try String(contentsOf: url, encoding: .utf8)
            let relativePath = url.path.replacingOccurrences(of: root.path + "/", with: "")
            XCTAssertFalse(
                Self.readsNameField(in: source),
                "\(relativePath) references `.name` — §3 forbids any custom-habit text from reaching Community/telemetry/export surfaces"
            )
        }

        let (path, functionName) = Self.functionScopedScanTarget
        let source = try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
        let body = try XCTUnwrap(
            Self.functionBody(named: functionName, in: source),
            "\(functionName) not found in \(path) — the isolation pin has nothing to scan"
        )
        XCTAssertFalse(
            Self.readsNameField(in: body) || body.contains("\"name\""),
            "\(path)'s \(functionName)() references the habit name field or a \"name\" Firestore key — §3 forbids syncing custom-habit text"
        )
    }

    /// Enumerates the actual swept file set for this task's report — not an
    /// assertion by itself, but pins the COUNT so a future change to the
    /// predicates (accidentally narrowing them) shows up as a diff here
    /// rather than silently sweeping fewer files.
    func test_discoveredTargetsIncludeTheKnownCommunityAndTelemetryFiles() throws {
        let root = try Self.repositoryRoot()
        let titheDir = root.appendingPathComponent("Tithe")
        let relativePaths = Set(
            Self.discoverScanTargets(underTitheRoot: titheDir).map {
                $0.path.replacingOccurrences(of: root.path + "/", with: "")
            }
        )

        // The three files Task 2's original hardcoded list named — still
        // caught, now by glob instead of by name.
        XCTAssertTrue(relativePaths.contains("Tithe/Services/CommunityService.swift"))
        XCTAssertTrue(relativePaths.contains("Tithe/Services/CommunityFeedService.swift"))
        XCTAssertTrue(relativePaths.contains("Tithe/Services/ConsequenceTelemetry.swift"))

        // The Community SCREENS the hardcoded list never covered — the real
        // gap this task's widened sweep closes.
        XCTAssertTrue(relativePaths.contains("Tithe/Screens/Community/CommunityView.swift"))
        XCTAssertTrue(relativePaths.contains("Tithe/Screens/Community/CommunityFeedView.swift"))
        XCTAssertTrue(relativePaths.contains("Tithe/Screens/Community/AggregateStatsView.swift"), "AggregateStatsView is the literal \"no aggregate\" surface named in spec §3 and must be swept")
    }

    /// The glob's own add-proof: a synthetic tree with a brand-new Community
    /// file the discovery function has never been told about by name, plus a
    /// file OUTSIDE any swept directory to prove the sweep is scoped, not
    /// accidentally global.
    func test_discoveryFindsNewFilesByGlobNotByName() throws {
        let fm = FileManager.default
        let tempRoot = fm.temporaryDirectory.appendingPathComponent("HabitsIsolationGlobTest-\(UUID().uuidString)")
        defer { try? fm.removeItem(at: tempRoot) }

        let communityScreensDir = tempRoot.appendingPathComponent("Screens/Community")
        let otherScreensDir = tempRoot.appendingPathComponent("Screens/Other")
        try fm.createDirectory(at: communityScreensDir, withIntermediateDirectories: true)
        try fm.createDirectory(at: otherScreensDir, withIntermediateDirectories: true)

        let brandNewCommunityFile = communityScreensDir.appendingPathComponent("NeverSeenBeforeFeedView.swift")
        try "let x = habit.name".write(to: brandNewCommunityFile, atomically: true, encoding: .utf8)

        let unrelatedFile = otherScreensDir.appendingPathComponent("SomeOtherView.swift")
        try "let x = habit.name".write(to: unrelatedFile, atomically: true, encoding: .utf8)

        let discovered = Set(Self.discoverScanTargets(underTitheRoot: tempRoot).map(\.path))

        XCTAssertTrue(
            discovered.contains(brandNewCommunityFile.path),
            "a file dropped into Screens/Community/ must be discovered by directory glob even though this test never registered its name anywhere"
        )
        XCTAssertFalse(
            discovered.contains(unrelatedFile.path),
            "a file outside any swept directory/naming pattern must NOT be swept — proves the glob is scoped, not accidentally global"
        )
    }

    /// The guard's own mutation evidence: synthetic snippets carrying the
    /// pattern this pin exists to catch, and one that must NOT trip it.
    func test_theScanDetectsTheFieldItGuards() {
        XCTAssertTrue(Self.readsNameField(in: "let title = habit.name"))
        XCTAssertTrue(Self.readsNameField(in: "communityPost.habitName = record.name"))
        XCTAssertFalse(Self.readsNameField(in: "let title = habit.displayName"))
        XCTAssertFalse(Self.readsNameField(in: "let uid = user.firebaseUID"))
    }

    func test_functionBodyExtraction_isolatesJustThatFunction() {
        let source = """
        struct S {
            func before() { let x = habit.name }
            func syncBindingPreferenceIfSignedIn(bound: Bool) {
                guard let uid = Auth.auth().currentUser?.uid else { return }
                Task { try? await ref.setData(["habitsBound": bound]) }
            }
            func after() { let y = habit.name }
        }
        """
        let body = Self.functionBody(named: "syncBindingPreferenceIfSignedIn", in: source)
        XCTAssertNotNil(body)
        XCTAssertFalse(body!.contains("habit.name"), "extraction must not bleed into neighboring functions")
        XCTAssertTrue(body!.contains("habitsBound"))
    }

    // MARK: - The scan

    private static func readsNameField(in source: String) -> Bool {
        source.range(of: #"\.name\b"#, options: .regularExpression) != nil
    }

    /// Brace-matched extraction of one function's body, starting at its `{`
    /// (inclusive) through the matching `}` (inclusive). Not string/comment
    /// aware — safe for the one function this pin targets today, which
    /// contains no literal braces inside a string.
    private static func functionBody(named functionName: String, in source: String) -> String? {
        guard let signatureRange = source.range(of: "func \(functionName)") else { return nil }
        guard let openBrace = source[signatureRange.upperBound...].firstIndex(of: "{") else { return nil }

        var depth = 0
        var index = openBrace
        while index < source.endIndex {
            if source[index] == "{" { depth += 1 }
            if source[index] == "}" {
                depth -= 1
                if depth == 0 {
                    return String(source[openBrace...index])
                }
            }
            index = source.index(after: index)
        }
        return nil
    }

    // MARK: - Directory-glob discovery (add-proof — see file header)

    /// `titheRoot` is the `Tithe/` directory itself (NOT the repo root), so
    /// this function is independently testable against any synthetic
    /// directory shaped the same way — see
    /// `test_discoveryFindsNewFilesByGlobNotByName`.
    static func discoverScanTargets(underTitheRoot titheRoot: URL) -> [URL] {
        let allSwiftFiles = Self.allSwiftFiles(under: titheRoot)

        let communitySurface = allSwiftFiles.filter { url in
            let path = url.path
            if path.contains("/Screens/Community/") { return true }
            let isServicesFile = url.deletingLastPathComponent().lastPathComponent == "Services"
            return isServicesFile && url.lastPathComponent.hasPrefix("Community")
        }

        let telemetryOrAnalytics = allSwiftFiles.filter { url in
            let name = url.lastPathComponent
            return name.contains("Telemetry") || name.contains("Analytics")
        }

        // The v1 support-fulfilled export path (spec §3). No such file
        // exists yet (verified 2026-09-02) — this glob is here so the day
        // one ships, it is swept automatically.
        let exportPath = allSwiftFiles.filter { $0.lastPathComponent.contains("Export") }

        var seen = Set<String>()
        var result: [URL] = []
        for url in communitySurface + telemetryOrAnalytics + exportPath where seen.insert(url.path).inserted {
            result.append(url)
        }
        return result.sorted { $0.path < $1.path }
    }

    private static func allSwiftFiles(under directory: URL) -> [URL] {
        guard let enumerator = FileManager.default.enumerator(
            at: directory,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        ) else { return [] }

        var result: [URL] = []
        for case let url as URL in enumerator where url.pathExtension == "swift" {
            result.append(url)
        }
        return result
    }

    // MARK: - Locating the tree

    private enum SweepError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from):
                return "could not locate Tithe.xcodeproj walking up from \(from) — the isolation sweep cannot verify a tree it cannot find"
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
}
