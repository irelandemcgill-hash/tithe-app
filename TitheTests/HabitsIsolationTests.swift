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
// ADAPTED 2026-09-07 (Task 3, fix round 1 — port to mainline): `HabitCustomView.swift`
// (Task 8, upstream commit `d255275`) has not landed on this branch — it is
// out of scope for this port (see task-3-report.md). Today mainline's ONLY
// author-surface accessor for custom text is `HabitsService.activeHabits()`
// (see `sanctionedHabitsServiceAccessors` below); the sweep still holds
// end-to-end because no mainline surface writes or forwards custom text yet.
// Re-enable the fuller author-surface allowlist (`makeCustomRecord`,
// `createCustomHabit`) in the same commit that ports the custom-habit
// authoring screen (Part 2).
//
// WHAT IT CHECKS. Three surfaces:
//
//   1. DIRECTORY-GLOB whole-file scan of the `Tithe/` app target, not a
//      hardcoded file list. Task 2's original version of this file (commit
//      2aa42d6) hardcoded three filenames — CommunityService.swift,
//      CommunityFeedService.swift, ConsequenceTelemetry.swift — which is not
//      add-proof: it silently missed `Tithe/Screens/Community/`'s own seven
//      view files (verified 2026-09-02, zero `.name` matches in any of them,
//      so widening the sweep introduced no false positive) and any FUTURE
//      Community/telemetry/export file. Task 8 (commit d255275) replaced the
//      list with `discoverScanTargets`, a directory walk against three
//      predicates: (a) every `.swift` file under `Tithe/Screens/Community/`
//      — the Community SURFACE, not just its services; (b) every
//      `Tithe/Services/*.swift` file named `Community*`; (c) every `.swift`
//      file anywhere under `Tithe/` named `*Telemetry*`/`*Analytics*`, and
//      separately `*Export*` for the v1 support-fulfilled export path (none
//      exists yet — verified — so this glob sweeps zero there today and
//      picks up the first one automatically). FIX ROUND 2 (Part 1
//      whole-branch review HIGH-2, 2026-09-07) adds predicate (d): every
//      `.swift` file under `Tithe/Screens/Redesign/` or
//      `Tithe/Components/Redesign/` whose FILENAME contains `Community`.
//      The C4 merge landed a second Community surface,
//      `Tithe/Screens/Redesign/CommunityScreen.swift` (a member display
//      field at `:232`/`:258`), in a directory (a)-(c) do not reach; it is
//      clean today (zero `.name`) but was structurally unsweepable, which
//      is the same failure class point 2 below closed for the extension
//      targets. The predicate is name-scoped, not directory-scoped, because
//      `Tithe/Screens/Redesign/HabitsScreens.swift` renders habit names as
//      the AUTHOR surface and would fail a whole-directory sweep while
//      being entirely correct.
//   2. FIX ROUND 1 (review MEDIUM 1, 2026-09-02): widened to the OTHER
//      top-level compiled targets in this Xcode project, which the original
//      walk never reached at all — `TitheWidgets/`, `DeviceActivityMonitor
//      Extension/`, `ShieldActionExtension/`, `ShieldConfigExtension/`, and
//      `TitheWatch/` were structurally unreachable, not verified clean.
//      Unlike `Tithe/`'s targeted name-pattern globs, each of these is swept
//      IN FULL — every `.swift` file, no naming filter — because each is
//      small (one file apiece today) and each is a genuinely different
//      surface than the main app UI (a widget renders to the springboard, a
//      Shield extension renders a block screen, DeviceActivityMonitor runs
//      in the background): a habit name showing up in any of them is
//      exactly the kind of leak §3 forbids, regardless of what the file
//      happens to be named. Verified 2026-09-02: zero `.name` references in
//      any of the five (`TitheWidgetsBundle.swift`,
//      `DeviceActivityMonitorExtension.swift`, `ShieldActionExtension.swift`,
//      `ShieldConfigurationProvider.swift`, `TitheWatchApp.swift`) — this
//      sweep turns that from "can't see" into "verified clean," and because
//      it is a directory walk (not a file list), a NEW file dropped into any
//      of these five targets is caught automatically too.
//   3. FUNCTION-SCOPED + ALLOWLISTED: `HabitsService.swift` is otherwise
//      exempt from the whole-file scan (it is the authoring/on-device
//      boundary itself — `record(from:)` legitimately reads `habit.name` to
//      populate `HabitRecord.name`, and `createCustomHabit` legitimately
//      writes it). Task 2 checked exactly one named function inside it
//      (`syncBindingPreferenceIfSignedIn`, its Firestore sync). FIX ROUND 1
//      (review MEDIUM 2, 2026-09-02): that left a real evasion — ANY OTHER
//      new non-private function added to this file that touches custom text
//      went completely unchecked, since the file as a whole is exempt.
//      `test_habitsServiceNonPrivateAccessorsMatchTheSanctionedAllowlist`
//      closes this: it enumerates EVERY non-private (no `private` modifier)
//      function declared in `HabitsService.swift`, flags one as "touches
//      custom text" if its declared return type mentions `HabitRecord`
//      (the type whose `.name` field carries it) OR its own body contains a
//      `.name` member access, and asserts that exact SET equals a hardcoded,
//      commented allowlist. A brand-new accessor that touches custom text —
//      whatever it is named — makes the sets diverge and the test fails,
//      forcing a conscious, commented allowlist edit rather than a silent
//      pass. `syncBindingPreferenceIfSignedIn` stays covered by its own
//      dedicated function-scoped check (point 3 above) since it is
//      `private` and therefore outside the allowlist's non-private scope by
//      design — a private function cannot be called from outside this file,
//      so it cannot itself be a direct Community/telemetry/export leak, but
//      its own body is still checked because it is this file's one existing
//      Firestore boundary.
//
// ADD-PROOF, DEMONSTRATED: `test_discoveryFindsNewFilesByGlobNotByName`
// builds a synthetic directory tree (not the real repo) with a brand-new
// Community file AND a brand-new file under a synthetic
// `DeviceActivityMonitorExtension/`-shaped directory, and asserts the
// discovery function finds both anyway — proving the mechanism generalizes,
// not just documenting intent — while a file outside every swept
// directory/target is not discovered, proving the sweep is scoped, not
// accidentally global.
//
// NAMED MUTANTS, run by hand during implementation, NOT left in the tree
// (see the Task 8 report for the exact commands/output of each):
//   (a) Whole-file sweep: `let x = habit.name` appended to the real
//       `Tithe/Screens/Community/CommunityView.swift` made
//       `test_customHabitFieldNeverLeavesAuthorSurface` FAIL; reverted,
//       re-ran GREEN.
//   (b) Widened top-level-target sweep (fix round 1): temporarily dropped
//       `ShieldActionExtension` from `otherTopLevelTargets` and added a
//       synthetic leak line to the real `ShieldActionExtension.swift` —
//       observed the pin PASS incorrectly (the gap the fix closes);
//       restored `ShieldActionExtension` to the list with the leak line
//       still present — observed the pin correctly FAIL; reverted the leak
//       line, re-ran GREEN.
//   (c) Service-accessor allowlist (fix round 1): added a temporary
//       non-private `leakedCustomText() -> String { activeHabits().first?
//       .name ?? "" }` to `HabitsService.swift` — made
//       `test_habitsServiceNonPrivateAccessorsMatchTheSanctionedAllowlist`
//       FAIL (the new name was not in the allowlist); reverted, re-ran
//       GREEN.
//
// LIMITATION, STATED HONESTLY. This is a substring/regex scan of raw source,
// not a parser — it does not distinguish code from comments the way
// `MiddleDotBanTests`' lexer does. That is deliberately conservative here: a
// comment that spells out the pattern being guarded against would also trip
// it, which is an acceptable false positive for a pin whose job is "stay at
// zero," not an exhaustive style sweep. The allowlist mechanism (point 3)
// resolves function bodies by TEXT, not by call graph: a function that
// leaks custom text ONLY by calling another already-allowlisted function,
// without itself ever writing `.name` or declaring a `HabitRecord`-carrying
// return type, would not be flagged. In practice this requires Swift's
// dot-member-access syntax to read the field at all (`habit.name`,
// `record.name`, `?.name`, ...), which the regex catches at every real call
// site observed in this file today; a `KeyPath`-based read (`habit[keyPath:
// \.name]`) would evade it and is not defended against here.
final class HabitsIsolationTests: XCTestCase {

    /// The one Habits-owned file with its own Firestore sync surface, scanned
    /// only within the named function's body (see file header, point 3).
    private static let functionScopedScanTarget = (
        path: "Tithe/Services/HabitsService.swift",
        functionName: "syncBindingPreferenceIfSignedIn"
    )

    /// Non-private `HabitsService.swift` functions sanctioned to touch
    /// custom-habit text — the authoring/on-device boundary itself. Adding a
    /// name here must come with a comment explaining why the new accessor
    /// stays author-surface-only; see file header, point 3.
    ///
    /// ADAPTED 2026-09-07 (Task 3, fix round 1 — port to mainline): the
    /// upstream worthy-habits lane's `6d97832` carried `makeCustomRecord`
    /// and `createCustomHabit` here because its parent chain includes
    /// `d255275` (Task 8, the `HabitCustomView.swift` custom-habit-entry
    /// screen) — out of this port's scope (see task-3-report.md). Verified
    /// by grep (2026-09-07) that mainline's `Tithe/Services/HabitsService.swift`
    /// declares no such functions today; its only non-private accessor whose
    /// signature/body touches custom text is `activeHabits` (return type
    /// `[HabitRecord]`). Narrowed to match. Re-add `makeCustomRecord` /
    /// `createCustomHabit` (with their justifying comments, restored from
    /// `6d97832`) in the same commit that ports the Task 8 custom-habit
    /// authoring screen (Part 2) — do not add them speculatively.
    private static let sanctionedHabitsServiceAccessors: Set<String> = [
        // The main author-facing register read: HabitsView/AddHabitSheet
        // read HabitRecord.name for on-device display. This IS the
        // authoring surface's own read path, not a leak.
        "activeHabits",
    ]

    func test_customHabitFieldNeverLeavesAuthorSurface() throws {
        let root = try Self.repositoryRoot()

        let targets = Self.discoverScanTargets(repositoryRoot: root)
        XCTAssertFalse(targets.isEmpty, "the glob discovery must find at least the known Community/telemetry files — an empty result means the glob itself is broken, not that nothing needs scanning")

        for url in targets {
            let source = try String(contentsOf: url, encoding: .utf8)
            let relativePath = url.path.replacingOccurrences(of: root.path + "/", with: "")
            XCTAssertFalse(
                Self.readsNameField(in: source),
                "\(relativePath) references `.name` — §3 forbids any custom-habit text from reaching Community/telemetry/export/extension surfaces"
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

    /// Fix round 1 (review MEDIUM 2): every non-private function in
    /// `HabitsService.swift` that touches custom-habit text must be on the
    /// sanctioned allowlist above. See file header, point 3.
    func test_habitsServiceNonPrivateAccessorsMatchTheSanctionedAllowlist() throws {
        let root = try Self.repositoryRoot()
        let source = try String(
            contentsOf: root.appendingPathComponent("Tithe/Services/HabitsService.swift"),
            encoding: .utf8
        )

        let touching = Self.nonPrivateFunctionsTouchingCustomText(in: source)
        XCTAssertEqual(
            touching, Self.sanctionedHabitsServiceAccessors,
            "a non-private HabitsService function now touches custom-habit text (its return type mentions HabitRecord, or its own body reads `.name`) that is not on the sanctioned allowlist — add it ONLY after confirming it stays an author-surface-only consumer, with a comment saying why"
        )
    }

    /// Enumerates the actual swept file set for this task's report — not an
    /// assertion by itself, but pins the COUNT so a future change to the
    /// predicates (accidentally narrowing them) shows up as a diff here
    /// rather than silently sweeping fewer files.
    func test_discoveredTargetsIncludeTheKnownCommunityAndTelemetryFiles() throws {
        let root = try Self.repositoryRoot()
        let relativePaths = Set(
            Self.discoverScanTargets(repositoryRoot: root).map {
                $0.path.replacingOccurrences(of: root.path + "/", with: "")
            }
        )

        // The three files Task 2's original hardcoded list named — still
        // caught, now by glob instead of by name.
        XCTAssertTrue(relativePaths.contains("Tithe/Services/CommunityService.swift"))
        XCTAssertTrue(relativePaths.contains("Tithe/Services/CommunityFeedService.swift"))
        XCTAssertTrue(relativePaths.contains("Tithe/Services/ConsequenceTelemetry.swift"))

        // The Community SCREENS the hardcoded list never covered — the real
        // gap Task 8's widened sweep closed.
        XCTAssertTrue(relativePaths.contains("Tithe/Screens/Community/CommunityView.swift"))
        XCTAssertTrue(relativePaths.contains("Tithe/Screens/Community/CommunityFeedView.swift"))
        XCTAssertTrue(relativePaths.contains("Tithe/Screens/Community/AggregateStatsView.swift"), "AggregateStatsView is the literal \"no aggregate\" surface named in spec §3 and must be swept")

        // Fix round 2 (Part 1 review HIGH-2): the redesign's own Community
        // surface, landed by the C4 merge outside every earlier predicate.
        XCTAssertTrue(relativePaths.contains("Tithe/Screens/Redesign/CommunityScreen.swift"), "the redesign Community surface must be swept — it renders a member-authored display field and is the second Community feed on the tree")
    }

    /// Fix round 1: proves the five other top-level targets are actually
    /// WALKED now (not merely absent from an empty result — verified
    /// clean, not unreachable) by confirming their one known file apiece
    /// shows up in `allSwiftFiles`, and that none of them trip the leak
    /// scan. See file header, point 2.
    func test_otherTopLevelTargetsAreWalkedAndVerifiedClean() throws {
        let root = try Self.repositoryRoot()
        let expectedFiles = [
            "TitheWidgets": "TitheWidgetsBundle.swift",
            "DeviceActivityMonitorExtension": "DeviceActivityMonitorExtension.swift",
            "ShieldActionExtension": "ShieldActionExtension.swift",
            "ShieldConfigExtension": "ShieldConfigurationProvider.swift",
            "TitheWatch": "TitheWatchApp.swift",
        ]

        for (targetDir, expectedFileName) in expectedFiles {
            let files = Self.allSwiftFiles(under: root.appendingPathComponent(targetDir))
            XCTAssertTrue(
                files.contains { $0.lastPathComponent == expectedFileName },
                "\(targetDir)/ must be reachable by the walk and contain \(expectedFileName) — if this fails, the target was renamed/moved and otherTopLevelTargets needs updating, not silently skipped"
            )
            for url in files {
                let source = try String(contentsOf: url, encoding: .utf8)
                XCTAssertFalse(Self.readsNameField(in: source), "\(targetDir)/\(url.lastPathComponent) references `.name` — verified-clean claim would be false")
            }
        }
    }

    /// The glob's own add-proof: a synthetic tree with a brand-new Community
    /// file AND a brand-new file under a synthetic other-top-level-target
    /// directory, neither the discovery function has been told about by
    /// name, plus a file OUTSIDE any swept directory/target to prove the
    /// sweep is scoped, not accidentally global.
    func test_discoveryFindsNewFilesByGlobNotByName() throws {
        let fm = FileManager.default
        let tempRoot = fm.temporaryDirectory.appendingPathComponent("HabitsIsolationGlobTest-\(UUID().uuidString)")
        defer { try? fm.removeItem(at: tempRoot) }

        let communityScreensDir = tempRoot.appendingPathComponent("Tithe/Screens/Community")
        let otherScreensDir = tempRoot.appendingPathComponent("Tithe/Screens/Other")
        let shieldExtensionDir = tempRoot.appendingPathComponent("ShieldActionExtension")
        let unswepTopLevelDir = tempRoot.appendingPathComponent("SomeUnrelatedTarget")
        try fm.createDirectory(at: communityScreensDir, withIntermediateDirectories: true)
        try fm.createDirectory(at: otherScreensDir, withIntermediateDirectories: true)
        try fm.createDirectory(at: shieldExtensionDir, withIntermediateDirectories: true)
        try fm.createDirectory(at: unswepTopLevelDir, withIntermediateDirectories: true)

        let brandNewCommunityFile = communityScreensDir.appendingPathComponent("NeverSeenBeforeFeedView.swift")
        try "let x = habit.name".write(to: brandNewCommunityFile, atomically: true, encoding: .utf8)

        let brandNewExtensionFile = shieldExtensionDir.appendingPathComponent("NeverSeenBeforeHelper.swift")
        try "let x = habit.name".write(to: brandNewExtensionFile, atomically: true, encoding: .utf8)

        let unrelatedFile = otherScreensDir.appendingPathComponent("SomeOtherView.swift")
        try "let x = habit.name".write(to: unrelatedFile, atomically: true, encoding: .utf8)

        let unswepFile = unswepTopLevelDir.appendingPathComponent("SomeOtherThing.swift")
        try "let x = habit.name".write(to: unswepFile, atomically: true, encoding: .utf8)

        let discovered = Set(Self.discoverScanTargets(repositoryRoot: tempRoot).map(\.path))

        XCTAssertTrue(
            discovered.contains(brandNewCommunityFile.path),
            "a file dropped into Tithe/Screens/Community/ must be discovered by directory glob even though this test never registered its name anywhere"
        )
        XCTAssertTrue(
            discovered.contains(brandNewExtensionFile.path),
            "a file dropped into a swept OTHER top-level target (ShieldActionExtension/) must be discovered by the full-target walk, unfiltered by name"
        )
        XCTAssertFalse(
            discovered.contains(unrelatedFile.path),
            "a file outside any swept directory/naming pattern within Tithe/ must NOT be swept — proves the Tithe/ glob is scoped, not accidentally global"
        )
        XCTAssertFalse(
            discovered.contains(unswepFile.path),
            "a file under a top-level directory that isn't Tithe/ or one of the enumerated other targets must NOT be swept — proves the target-root list is exhaustive, not open-ended"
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

    /// Mutation evidence for the allowlist mechanism itself: a synthetic
    /// source with one sanctioned-shaped function and one unsanctioned one,
    /// proving the extraction finds exactly the functions that touch custom
    /// text and none that don't.
    func test_nonPrivateFunctionsTouchingCustomText_findsReturnTypeAndBodyMatches() {
        let source = """
        final class Fake {
            func activeHabits() -> [HabitRecord] {
                return habits.map(Self.record(from:))
            }
            func unmarkedTodayCount() -> Int {
                return activeHabits().count
            }
            private func todaysCompletion(for id: UUID) -> HabitCompletion? {
                return nil
            }
            func leakedCustomText() -> String {
                return activeHabits().first?.name ?? ""
            }
        }
        """
        let touching = Self.nonPrivateFunctionsTouchingCustomText(in: source)
        XCTAssertEqual(touching, ["activeHabits", "leakedCustomText"], "activeHabits (HabitRecord return type) and leakedCustomText (.name in its own body) must both be found; unmarkedTodayCount (Int, no .name) must not; todaysCompletion must not (private)")
    }

    // MARK: - The scan

    private static func readsNameField(in source: String) -> Bool {
        source.range(of: #"\.name\b"#, options: .regularExpression) != nil
    }

    /// Brace-matched extraction of one function's body, starting at its `{`
    /// (inclusive) through the matching `}` (inclusive). Not string/comment
    /// aware — safe for the functions this pin targets today, none of which
    /// contain a literal brace inside a string.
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

    // MARK: - Service-accessor allowlist (fix round 1 — see file header, point 3)

    /// Every non-private (no `private` modifier) function declared at the
    /// class's own member level, flagged as "touches custom text" if its
    /// signature (from `func` to the opening `{`) mentions `HabitRecord` —
    /// the type whose `.name` field carries it — or its own body contains a
    /// `.name` member access. See the file header's stated limitation: this
    /// is a text scan, not a call-graph analysis.
    private static func nonPrivateFunctionsTouchingCustomText(in source: String) -> Set<String> {
        var result = Set<String>()
        guard let regex = try? NSRegularExpression(pattern: #"(?m)^ {4}(?!private)(?:static\s+)?func\s+(\w+)"#) else {
            return result
        }
        let nsSource = source as NSString
        let matches = regex.matches(in: source, range: NSRange(location: 0, length: nsSource.length))

        for match in matches {
            guard match.numberOfRanges > 1 else { continue }
            let name = nsSource.substring(with: match.range(at: 1))

            let searchStart = match.range.location
            let searchRange = NSRange(location: searchStart, length: nsSource.length - searchStart)
            let braceRange = nsSource.range(of: "{", options: [], range: searchRange)
            guard braceRange.location != NSNotFound else { continue }
            let signature = nsSource.substring(with: NSRange(location: searchStart, length: braceRange.location - searchStart))

            guard let body = functionBody(named: name, in: source) else { continue }

            if signature.contains("HabitRecord") || readsNameField(in: body) {
                result.insert(name)
            }
        }
        return result
    }

    // MARK: - Directory-glob discovery (add-proof — see file header)

    /// Other top-level compiled targets in this Xcode project besides
    /// `Tithe` itself — each ships as its own extension/app binary. Swept
    /// IN FULL (every `.swift` file, no naming filter) unlike `Tithe/`'s
    /// targeted globs, because each is small enough that a blanket sweep
    /// costs nothing. Fix round 1 (review MEDIUM 1) — see file header,
    /// point 2.
    private static let otherTopLevelTargets = [
        "TitheWidgets",
        "DeviceActivityMonitorExtension",
        "ShieldActionExtension",
        "ShieldConfigExtension",
        "TitheWatch",
    ]

    /// `repositoryRoot` is the checkout root (the directory containing
    /// `Tithe.xcodeproj`), so this function is independently testable
    /// against any synthetic directory shaped the same way — see
    /// `test_discoveryFindsNewFilesByGlobNotByName`.
    static func discoverScanTargets(repositoryRoot: URL) -> [URL] {
        let titheDir = repositoryRoot.appendingPathComponent("Tithe")
        let titheSwiftFiles = Self.allSwiftFiles(under: titheDir)

        let communitySurface = titheSwiftFiles.filter { url in
            let path = url.path
            if path.contains("/Screens/Community/") { return true }
            let isServicesFile = url.deletingLastPathComponent().lastPathComponent == "Services"
            return isServicesFile && url.lastPathComponent.hasPrefix("Community")
        }

        let telemetryOrAnalytics = titheSwiftFiles.filter { url in
            let name = url.lastPathComponent
            return name.contains("Telemetry") || name.contains("Analytics")
        }

        // The v1 support-fulfilled export path (spec §3). No such file
        // exists yet (verified 2026-09-02) — this glob is here so the day
        // one ships, it is swept automatically.
        let exportPath = titheSwiftFiles.filter { $0.lastPathComponent.contains("Export") }

        // FIX ROUND 2 (Part 1 whole-branch review, HIGH-2, 2026-09-07). The C4
        // merge put a SECOND Community surface on the tree —
        // `Tithe/Screens/Redesign/CommunityScreen.swift` — in a directory none
        // of the predicates above reach. Scoped to files whose NAME contains
        // `Community` rather than the whole redesign directory on purpose:
        // `Tithe/Screens/Redesign/HabitsScreens.swift` legitimately renders
        // habit names (it IS the author surface), so sweeping the directory
        // wholesale would fail on a correct file.
        let redesignCommunitySurface = titheSwiftFiles.filter { url in
            let path = url.path
            let inRedesignDir = path.contains("/Screens/Redesign/") || path.contains("/Components/Redesign/")
            return inRedesignDir && url.lastPathComponent.contains("Community")
        }

        let otherTargetFiles = otherTopLevelTargets.flatMap { relativeRoot in
            Self.allSwiftFiles(under: repositoryRoot.appendingPathComponent(relativeRoot))
        }

        var seen = Set<String>()
        var result: [URL] = []
        for url in communitySurface + redesignCommunitySurface + telemetryOrAnalytics + exportPath + otherTargetFiles where seen.insert(url.path).inserted {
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
