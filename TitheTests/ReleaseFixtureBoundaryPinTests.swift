import XCTest

/// Release-compile boundary (integration plan Part 1, Task 1). `ScreenFixtures` is
/// `#if DEBUG` in its entirety (`Tithe/Debug/ScreenFixtures.swift`). A redesign screen
/// that reads it AT ALL — as a default property value, wrapped inside another call, or
/// inline in a view body — cannot compile in Release. This sweep reads the source tree
/// from disk and fails on any `ScreenFixtures.` token under `Tithe/Screens/Redesign/`
/// or `Tithe/Components/Redesign/` that is not inside a `#if DEBUG` region (a `#Preview`
/// alone is NOT enough — previews compile in Release, integration plan Part 1 Task 1) or
/// a comment.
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
///
/// The second round removed a `#Preview` exemption that this pin carried from its first
/// draft (Part 1 whole-branch review, HIGH-1). That exemption encoded the premise Task 1
/// disproved: `#Preview` bodies DO compile in Release, and wrapping them in `#if DEBUG`
/// is what made Release build. While the exemption stood, a `ScreenFixtures.` reference
/// added to any of the ~40 redesign files whose previews carry no `#if DEBUG` kept this
/// pin green and broke the Release build. The only exemptions now are the ones that
/// genuinely cannot reach the Release compiler: a `#if DEBUG` region (which may of course
/// contain a `#Preview`) and a comment.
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

    /// A line is exempt iff ANY enclosing `#if` frame's CURRENT arm is debug-only, or it is a
    /// comment. Everything else that names `token` is an offender — **including a line inside an
    /// unfenced `#Preview` block**, which is the breach class Task 1 hit for real (Release
    /// failed with ~20 errors until the previews were fenced).
    ///
    /// Final-review wave (m3): parameterized over `token` so the same walker also sweeps
    /// `OnboardingSeed.` (`Tithe/Debug/OnboardingSeed.swift` is `#if DEBUG` in its entirety,
    /// same boundary class as `ScreenFixtures.swift`) without duplicating the walker.
    ///
    /// Fix round 1 (ruling F-2, controller): this was a flat depth counter that only tracked
    /// `#if DEBUG`/`#endif` and never reset on a bare `#else`, so the Release-compiled `#else` arm
    /// of a `#if DEBUG` block was wrongly treated as exempt (`test_offendingLinesHandlesThe
    /// FenceShapesInTheFlagSiteFiles`'s `debugElseArmIsOffending` case, first RED against that
    /// counter — see `task-1-report.md`). Replaced with a stack of per-`#if` frames. `#else` /
    /// `#elseif` flip a frame's debug-only status only when the ACTIVE condition in that frame is
    /// exactly `DEBUG` or `!DEBUG`; any other condition (`REDESIGN_ENABLED`, `DEBUG || X`, …) is
    /// conservatively never debug-only in ANY of its arms — this can only make the sweep report
    /// MORE sites, never fewer.
    private struct DebugFrame { var isDebug = false; var isBangDebug = false; var armIsDebugOnly = false }

    private func offendingLines(in file: URL, token: String = "ScreenFixtures.") throws -> [Int] {
        let lines = try String(contentsOf: file, encoding: .utf8).components(separatedBy: "\n")
        var offenders: [Int] = []
        var stack: [DebugFrame] = []
        for (i, raw) in lines.enumerated() {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("#if ") {
                let cond = line.dropFirst(4).trimmingCharacters(in: .whitespaces)
                stack.append(DebugFrame(isDebug: cond == "DEBUG", isBangDebug: cond == "!DEBUG", armIsDebugOnly: cond == "DEBUG"))
            } else if line.hasPrefix("#elseif "), !stack.isEmpty {
                let cond = line.dropFirst(8).trimmingCharacters(in: .whitespaces)
                stack[stack.count - 1] = DebugFrame(isDebug: cond == "DEBUG", isBangDebug: cond == "!DEBUG", armIsDebugOnly: cond == "DEBUG")
            } else if line.hasPrefix("#else"), var f = stack.last {
                f.armIsDebugOnly = f.isDebug ? false : (f.isBangDebug ? true : f.armIsDebugOnly)
                stack[stack.count - 1] = f
            } else if line.hasPrefix("#endif"), !stack.isEmpty {
                stack.removeLast()
            }
            if stack.contains(where: { $0.armIsDebugOnly }) { continue }
            if line.hasPrefix("//") { continue }
            if line.contains(token) { offenders.append(i + 1) }
        }
        return offenders
    }

    func test_noScreenFixturesReferencesOutsideDebug() throws {
        let files = try swiftFiles(under: "Tithe/Screens/Redesign") + swiftFiles(under: "Tithe/Components/Redesign")
        XCTAssertGreaterThan(files.count, 40, "sweep guard: the redesign dirs should hold >40 files")
        var report: [String] = []
        for f in files.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            for line in try offendingLines(in: f, token: "ScreenFixtures.") { report.append("\(f.lastPathComponent):\(line)") }
        }
        XCTAssertEqual(report, [], "Release-compile boundary breached (\(report.count) site(s)):\n"
                       + report.joined(separator: "\n"))
    }

    /// m3 (final-review wave): `OnboardingSeed.` breaches the same boundary — the type is
    /// `#if DEBUG` in its entirety (`Tithe/Debug/OnboardingSeed.swift:1,...,#endif`), so any
    /// reference to it outside a `#if DEBUG` fence or a comment cannot compile in Release. Its
    /// only production call site (`OnboardingState.swift`'s `init`) is already fenced (Ruling
    /// R4); this sweeps the redesign dirs the same way `ScreenFixtures.` is swept, in case a
    /// future screen reaches for the seed directly.
    func test_noOnboardingSeedReferencesOutsideDebug() throws {
        let files = try swiftFiles(under: "Tithe/Screens/Redesign") + swiftFiles(under: "Tithe/Components/Redesign")
        XCTAssertGreaterThan(files.count, 40, "sweep guard: the redesign dirs should hold >40 files")
        var report: [String] = []
        for f in files.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            for line in try offendingLines(in: f, token: "OnboardingSeed.") { report.append("\(f.lastPathComponent):\(line)") }
        }
        XCTAssertEqual(report, [], "Release-compile boundary breached (\(report.count) site(s)):\n"
                       + report.joined(separator: "\n"))
    }

    /// Every shape the boundary has actually been breached in, plus the two exemptions.
    /// Lines 1 and 2 are the plain default and a reference WRAPPED in another call — the
    /// wrapped form is the one the first draft of this pin could not see. Line 5 is the
    /// UNFENCED `#Preview`, which the second draft could not see (Part 1 review HIGH-1):
    /// it compiles in Release and breaks it. Line 3 (a comment) and lines 7-9 (a preview
    /// inside a `#if DEBUG` fence, the sanctioned house form) stay exempt.
    func test_sweepDetectsAPlantedOffender() throws {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("planted-\(UUID()).swift")
        try """
        struct X { var a: String = ScreenFixtures.dateLabel }
        struct Y { var a: Double = Double(ScreenFixtures.fitnessStepTarget) }
        // a comment naming ScreenFixtures.dateLabel is not an offender
        struct Z { var a: String }
        #Preview("unfenced") { Z(a: ScreenFixtures.dateLabel) }
        #if DEBUG
        #Preview("fenced") {
            Z(a: ScreenFixtures.dateLabel)
        }
        #endif
        """.write(to: tmp, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tmp) }
        XCTAssertEqual(try offendingLines(in: tmp, token: "ScreenFixtures."), [1, 2, 5])
    }

    /// m3 (final-review wave): the same shapes, planted with `OnboardingSeed.` instead, proving
    /// the parameterized walker catches an offender of the new token exactly like the original.
    func test_sweepDetectsAPlantedOnboardingSeedOffender() throws {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("planted-seed-\(UUID()).swift")
        try """
        struct X { var a: OnboardingScreen? = OnboardingSeed.screen(named: "thesis") }
        struct Y { var a: Bool = OnboardingSeed.isRevokedScreenTimeSeeded(arguments: []) }
        // a comment naming OnboardingSeed.screen is not an offender
        struct Z { var a: String }
        #Preview("unfenced") { Z(a: "\\(OnboardingSeed.screen(named: "thesis"))") }
        #if DEBUG
        #Preview("fenced") {
            Z(a: "\\(OnboardingSeed.screen(named: "thesis"))")
        }
        #endif
        """.write(to: tmp, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tmp) }
        XCTAssertEqual(try offendingLines(in: tmp, token: "OnboardingSeed."), [1, 2, 5])
    }

    /// Part 2 plan 2, Task 5. `RedesignOnboardingContainerView.swift`'s `.linkAccounts` case is
    /// the first call site to reference `OnboardingSeed.link(...)`. The generic sweep above
    /// already covers it (the swept token is `OnboardingSeed.`, not method-specific), but this
    /// pins that the new call site exists and stays fenced, so it is not silently invisible to
    /// `test_noOnboardingSeedReferencesOutsideDebug`'s own coverage.
    func test_linkSeedCallSiteInTheContainerStaysInsideDebug() throws {
        let file = repoRoot.appendingPathComponent("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift")
        let source = try String(contentsOf: file, encoding: .utf8)
        XCTAssertTrue(source.contains("OnboardingSeed.link(arguments:"),
                      "the container must call OnboardingSeed.link(arguments:) for the .linkAccounts seed check")
        XCTAssertEqual(try offendingLines(in: file, token: "OnboardingSeed."), [],
                       "OnboardingSeed. must stay inside #if DEBUG in the container")
    }

    /// Every type that is `#if DEBUG` from the first line of its own file, so any reference to one
    /// outside a `#if DEBUG` fence or a comment cannot compile in Release. Verified 2026-09-19 by
    /// reading line 1 (or the first directive) of each file under `Tithe/Debug/`:
    /// `HabitsSeed.swift:1`, `HomeSeed.swift:1`, `ObligationSeed.swift:1`, `OnboardingSeed.swift:1`,
    /// `ScheduleSeed.swift:1`, `SessionSeed.swift:1`, `TabSeed.swift:1`,
    /// `ScreenFixtures.swift:17`, `DebugScreenRouter.swift:20`.
    ///
    /// Fix round 2 (review, Important 2): `.value(after:` closes the same class of gap for a
    /// HELPER, not a type — `Array<String>.value(after:)` is an `extension` defined at
    /// `Tithe/Debug/DebugScreenRouter.swift:824-836`, itself inside that file's whole-file
    /// `#if DEBUG` (`:20`...`:838`), so it does not exist outside a DEBUG build either. Grepped
    /// `Tithe/Debug/*.swift` for any OTHER `extension` of a non-Debug type: this is the only one.
    /// Grepped every `.value(after:` call site in `Tithe/`: every caller lives in `Tithe/Debug/`
    /// except `Tithe/TitheApp.swift:1012`, which is already inside that file's `#if DEBUG`
    /// (`:1001`...`#else`:1034...`:1036`) — confirmed clean, not a real hit.
    static let debugOnlyTokens = [
        "ScreenFixtures.", "OnboardingSeed.", "HomeSeed.", "SessionSeed.",
        "ObligationSeed.", "TabSeed.", "HabitsSeed.", "ScheduleSeed.", "DebugScreenRouter",
        ".value(after:",
    ]

    /// The three files that carry all 32 `#if REDESIGN_ENABLED` sites (8 / 21 / 3 as of 2026-09-19).
    /// They were outside this sweep while the flag was Debug-only, because a flag arm and a DEBUG
    /// arm were the same arm. Once the flag is in Release they are the likeliest breach site in the
    /// repo: a seed read placed inside a flag arm but outside a DEBUG fence compiles in Debug,
    /// passes every existing pin, and fails the Release build.
    static let flagSiteFiles = [
        "Tithe/TitheApp.swift",
        "Tithe/Screens/Home/HomeView.swift",
        "Tithe/Screens/SessionSetupView.swift",
    ]

    /// Fix round 2 (review, Important 1): four more production files name a `debugOnlyTokens`
    /// token today, each inside a plain `#if DEBUG` (grepped 2026-09-19; none carries
    /// `#if REDESIGN_ENABLED`, so this list is kept SEPARATE from `flagSiteFiles` rather than
    /// merged into it). READ by this pin only — never edited. `Tithe/Services/SessionService.swift`
    /// is one of the ten money-path digest-pinned files (`MoneyPathDigestPinTests.swift:21-34`);
    /// it is swept here exactly like the other three, never mutated.
    static let otherDebugSeedFiles = [
        "Tithe/OnboardingState.swift",
        "Tithe/Services/FocusAuthorizationService.swift",
        "Tithe/Services/ModelContainerLoader.swift",
        "Tithe/Services/SessionService.swift",
        // Philanthropy coming soon plan (2026-10-01), T9: `TabSeed.opensMethodSwitcher`, read inside
        // a plain `#if DEBUG` on the method switcher's presentation. Swept, not exempted.
        "Tithe/Screens/SettingsView.swift",
    ]

    func test_noDebugOnlySeedIsNamedOutsideADebugFenceAnywhereTheFlagReaches() throws {
        var files = try swiftFiles(under: "Tithe/Screens/Redesign") + swiftFiles(under: "Tithe/Components/Redesign")
        files += Self.flagSiteFiles.map { repoRoot.appendingPathComponent($0) }
        files += Self.otherDebugSeedFiles.map { repoRoot.appendingPathComponent($0) }
        // Re-measured 2026-09-19 (fix round 2, review Important 3 — corrects the original
        // report's "45/48", which was never actually counted): `find Tithe/Screens/Redesign
        // Tithe/Components/Redesign -name '*.swift' | wc -l` is 90 + 25 = 115; + 3 flag-site files
        // + 4 other-debug-seed files = 122 today. The guard stays a loose floor (its job is
        // catching a path typo collapsing the sweep to near-zero, not pinning the exact count).
        XCTAssertGreaterThan(files.count, 100, "sweep guard: the redesign dirs (115) + 3 flag-site "
                              + "files + 4 other-debug-seed files = 122 today")
        var report: [String] = []
        for f in files.sorted(by: { $0.path < $1.path }) {
            for token in Self.debugOnlyTokens {
                for line in try offendingLines(in: f, token: token) {
                    report.append("\(f.lastPathComponent):\(line) — \(token)")
                }
            }
        }
        XCTAssertEqual(report, [], "Release-compile boundary breached (\(report.count) site(s)):\n"
                       + report.joined(separator: "\n"))
    }

    /// The sweep is only a sweep if it opens the files it claims to. A path typo would leave this
    /// green forever.
    func test_everyFlagSiteFileExistsAndCarriesFlagSites() throws {
        var total = 0
        for path in Self.flagSiteFiles {
            let source = try String(contentsOf: repoRoot.appendingPathComponent(path), encoding: .utf8)
            let sites = source.components(separatedBy: "\n")
                .filter { $0.trimmingCharacters(in: .whitespaces).hasPrefix("#if REDESIGN_ENABLED") }.count
            XCTAssertGreaterThan(sites, 0, "\(path) should carry flag sites")
            total += sites
        }
        XCTAssertEqual(total, 32, "the three flag-site files carry 32 #if REDESIGN_ENABLED directives (8 + 21 + 3)")
    }

    /// Fix round 2 (review, Important 1): the same "a path typo would leave this green forever"
    /// guard as `test_everyFlagSiteFileExistsAndCarriesFlagSites`, for `otherDebugSeedFiles`. These
    /// four are not flag sites, so the assertion is presence of a token, not a site count.
    func test_everyOtherDebugSeedFileExistsAndNamesAToken() throws {
        for path in Self.otherDebugSeedFiles {
            let source = try String(contentsOf: repoRoot.appendingPathComponent(path), encoding: .utf8)
            XCTAssertTrue(Self.debugOnlyTokens.contains(where: source.contains),
                          "\(path) should name at least one DEBUG-only token")
        }
    }

    /// Fix round 2 (review, Important 1, the "better than a hand list" option): makes the scope
    /// self-maintaining. Any production file outside `Tithe/Debug/` that names a `debugOnlyTokens`
    /// token anywhere (comment or code — this is a COVERAGE check, not a fence check) must already
    /// be inside one of the three swept sets, or a reference moved to a new file would silently
    /// shrink the sweep instead of failing loudly.
    func test_everyFileNamingADebugOnlySeedIsInASweptSet() throws {
        let swept = Set(try (swiftFiles(under: "Tithe/Screens/Redesign") + swiftFiles(under: "Tithe/Components/Redesign")
            + Self.flagSiteFiles.map { repoRoot.appendingPathComponent($0) }
            + Self.otherDebugSeedFiles.map { repoRoot.appendingPathComponent($0) }).map(\.path))
        let root = repoRoot.appendingPathComponent("Tithe")
        let e = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)!
        var missed: [String] = []
        for case let url as URL in e where url.pathExtension == "swift" && !url.path.contains("/Tithe/Debug/") {
            let source = try String(contentsOf: url, encoding: .utf8)
            if Self.debugOnlyTokens.contains(where: source.contains) && !swept.contains(url.path) {
                missed.append(url.lastPathComponent)
            }
        }
        XCTAssertEqual(missed, [], "files naming a DEBUG-only token outside every swept set: \(missed)")
    }

    /// The walker must find a seed named inside a flag arm that has no DEBUG fence around it — the
    /// precise shape that a Debug-only flag made impossible and a Release flag makes possible.
    func test_sweepDetectsASeedInsideAnUnfencedFlagArm() throws {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("planted-flag-\(UUID()).swift")
        try """
        #if REDESIGN_ENABLED
        let a = HomeSeed.node(arguments: [])
        #else
        let a: String? = nil
        #endif
        // a comment naming SessionSeed.node is not an offender
        #if REDESIGN_ENABLED
        #if DEBUG
        let b = TabSeed.node(arguments: [])
        #endif
        #endif
        """.write(to: tmp, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tmp) }
        XCTAssertEqual(try offendingLines(in: tmp, token: "HomeSeed."), [2])
        XCTAssertEqual(try offendingLines(in: tmp, token: "SessionSeed."), [])
        XCTAssertEqual(try offendingLines(in: tmp, token: "TabSeed."), [])
    }

    /// `offendingLines` pins every `#if` shape actually present in the flag-site files (grepped
    /// 2026-09-19) PLUS the general frame cases ruling F-2 (fix round 1, controller) required to
    /// prove the walker's fix: a compound `#if DEBUG || X` was searched for in `TitheApp.swift`,
    /// `HomeView.swift`, `SessionSetupView.swift` and is not present, so it is not pinned; the
    /// `#elseif`-after-`#if DEBUG` shape and the non-DEBUG-nested-inside-DEBUG shape (cases (e),
    /// (f) below) are likewise not present in those three files today (checked) but are pinned
    /// anyway because they exercise the walker's general correctness, not a specific file.
    ///
    /// Fix round 1 (ruling F-2): the first draft of this test found the walker's depth counter
    /// never reset on a bare `#else`, so the Release-compiled `#else` arm of a `#if DEBUG` block
    /// was wrongly treated as exempt (case (a) below FAILED against that walker: it expected `[4]`
    /// and got `[]` — see `task-1-report.md`, "Fix round 1" section, for the recorded RED output).
    /// The walker was rewritten as a stack of per-`#if` frames to fix it; every case below is
    /// GREEN against the rewritten walker.
    func test_offendingLinesHandlesTheFenceShapesInTheFlagSiteFiles() throws {
        struct Case { let name: String; let source: String; let token: String; let expected: [Int] }
        let cases: [Case] = [
            // (b) `#if DEBUG` / `#endif` alone: the `#if DEBUG` arm itself stays exempt.
            Case(name: "debugArmIsExempt", source: """
                #if DEBUG
                let a = HomeSeed.node(arguments: [])
                #endif
                """, token: "HomeSeed.", expected: []),
            // (a) `#if DEBUG` / `#else` / `#endif`: the `#else` arm is the RELEASE-compiled branch
            // and is NOT debug-only (ruling F-2). Real shape: HomeView.swift:203,225,227 (whose
            // real `#else` carries no debug-only token today — confirmed clean by the sweep test
            // above; this table case is what proves the walker would catch one if it did).
            Case(name: "debugElseArmIsOffending", source: """
                #if DEBUG
                let a = 1
                #else
                let b = HomeSeed.node(arguments: [])
                #endif
                """, token: "HomeSeed.", expected: [4]),
            // (c) `#if !DEBUG` / `#endif`: the `!DEBUG` arm is Release-only (offending); its own
            // `#else` is exactly `DEBUG` (exempt). Real shape: TitheApp.swift:119,143 (clean today).
            Case(name: "bangDebugArmOffendingElseExempt", source: """
                #if !DEBUG
                let a = HomeSeed.node(arguments: [])
                #else
                let b = HomeSeed.node(arguments: [])
                #endif
                """, token: "HomeSeed.", expected: [2]),
            // `#if REDESIGN_ENABLED` / `#else` / `#endif` alone, no DEBUG fence at all: a token in
            // the flag arm is not exempt. Real shape: SessionSetupView.swift:410,463,471.
            Case(name: "flagArmAloneIsNotExempt", source: """
                #if REDESIGN_ENABLED
                let a = HomeSeed.node(arguments: [])
                #else
                let b = 1
                #endif
                """, token: "HomeSeed.", expected: [2]),
            // `#if REDESIGN_ENABLED` containing `#if DEBUG` / `#else` / `#endif`, then the outer
            // `#else` / `#endif`: the inner DEBUG fence exempts its own body regardless of the
            // outer flag arm around it. Real shape: HomeView.swift:1759,1761,1769,1771,1773,1774.
            Case(name: "debugNestedInsideFlagArmStillExempt", source: """
                #if REDESIGN_ENABLED
                #if DEBUG
                let a = SessionSeed.node(arguments: [])
                #else
                let b = 1
                #endif
                #else
                #endif
                """, token: "SessionSeed.", expected: []),
            // (d) the SAME real nesting (HomeView.swift:1759-1774), checked from the other side:
            // a token in the OUTER `#else` (release, not-REDESIGN_ENABLED AND not the inner DEBUG
            // arm) is offending — the inner DEBUG fence does not reach past its own `#endif`.
            Case(name: "outerElseOfFlagArmWithNestedDebugIsOffending", source: """
                #if REDESIGN_ENABLED
                #if DEBUG
                let a = 1
                #endif
                #else
                let b = HomeSeed.node(arguments: [])
                #endif
                """, token: "HomeSeed.", expected: [6]),
            // (e) the reverse nesting — a non-DEBUG `#if X` / `#else` / `#endif` nested INSIDE a
            // `#if DEBUG` arm — is not present in the three flag-site files today (checked), but
            // both inner arms must stay exempt: they are enclosed by the outer `#if DEBUG` frame
            // regardless of the inner condition or which inner arm is active.
            Case(name: "nonDebugNestedInsideDebugArmBothArmsExempt", source: """
                #if DEBUG
                #if SOME_FLAG
                let a = HomeSeed.node(arguments: [])
                #else
                let b = HomeSeed.node(arguments: [])
                #endif
                #endif
                """, token: "HomeSeed.", expected: []),
            // (f) `#elseif` after `#if DEBUG` is not present in the three flag-site files today
            // (checked), but the `#elseif` arm is a different, non-`DEBUG` condition and so is
            // offending, exactly like a bare `#else` would be.
            Case(name: "elseifAfterDebugIsOffending", source: """
                #if DEBUG
                let a = 1
                #elseif SOMETHING
                let b = HomeSeed.node(arguments: [])
                #endif
                """, token: "HomeSeed.", expected: [4]),
            // A doc comment naming the token in prose is not an offender at any nesting depth.
            // Real shape: this very file's own header (`:21-27`) names `HomeSeed.` in a `///`
            // comment while explaining this boundary.
            Case(name: "docCommentNamingTokenIsNotExempt", source: """
                /// See HomeSeed.node for the seed this guards.
                let a = 1
                """, token: "HomeSeed.", expected: []),
        ]
        for c in cases {
            let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("scanner-\(c.name)-\(UUID()).swift")
            try c.source.write(to: tmp, atomically: true, encoding: .utf8)
            defer { try? FileManager.default.removeItem(at: tmp) }
            XCTAssertEqual(try offendingLines(in: tmp, token: c.token), c.expected, c.name)
        }
    }
}
