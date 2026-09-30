import XCTest
@testable import Tithe

// MARK: - RedesignDesignLinterTests
//
// M-7 (whole-branch review, 2026-09-07).
//
// "There is **no design linter in this repo.** `scripts/` contains only
// `ship-check.sh`, and `ship-check.sh` contains no token check. Token
// discipline is held only by per-phase source-scan pins over hard-coded file
// lists (e.g. `SettingsPinTests.swift:374-378` scans exactly two files). That
// is the mechanism by which the findings below survived."
//
// This is that linter. It lives in the test target rather than in `scripts/`
// on purpose: it then runs on every suite invocation, it is counted by the
// floor, and its allow-lists sit beside the reasoning that justifies them
// instead of in a shell script nobody reads. It sweeps every file under
// `Tithe/Screens/Redesign/`, `Tithe/Components/Redesign/` and `Tithe/Debug/`
// **enumerated from disk**, not from a hard-coded list — which is the whole
// point, and is guarded by a floor on how many files the sweep actually
// visited so a broken enumeration fails loudly instead of passing vacuously.
//
// EVERY RULE CARRIES AN EXPLICIT ALLOW-LIST OF THE KNOWN, REPORTED
// DIVERGENCES, transcribed with its reason. The linter is therefore a
// tripwire for anything NEW, and the allow-lists are the branch's reported
// divergence register in executable form: shrinking one is a fix, growing one
// is a decision that has to be written down here.
//
// Named mutants (each verified to fail, then restored byte-identical):
// - a `Color(hex: "…")` added to a screen file → `testNoScreenMintsAColourLiteral` dies.
// - a `.shadow(` added to a third site → `testTheSanctionedShadowIsTheDeckCardAndNothingElse` dies.
// - a `.textCase(.uppercase)` added to a screen file → `testUppercaseIsConfinedToItsAllowList` dies.
final class RedesignDesignLinterTests: XCTestCase {

    // MARK: - The sweep

    private static let sweptDirectories = [
        "Tithe/Screens/Redesign",
        "Tithe/Components/Redesign",
        "Tithe/Debug",
    ]

    /// Every swept file, as `(repo-relative path, comment-stripped source)`.
    private func sweep() throws -> [(path: String, code: String)] {
        var root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        while !FileManager.default.fileExists(atPath: root.appendingPathComponent("Tithe.xcodeproj").path) {
            let parent = root.deletingLastPathComponent()
            guard parent.path != root.path else {
                XCTFail("could not locate Tithe.xcodeproj — the sweep would scan nothing")
                return []
            }
            root = parent
        }

        var out: [(String, String)] = []
        for directory in Self.sweptDirectories {
            let url = root.appendingPathComponent(directory)
            let names = try FileManager.default.contentsOfDirectory(atPath: url.path)
                .filter { $0.hasSuffix(".swift") }
                .sorted()
            // `Tithe/Debug` holds two files; the two Redesign directories hold
            // dozens. The real guard on a broken enumeration is the TOTAL
            // floor in `testTheSweepVisitsTheWholeRedesignTree`; this one only
            // catches a directory that vanished.
            XCTAssertGreaterThanOrEqual(names.count, 2,
                                        "\(directory) enumerated \(names.count) files — the sweep is broken")
            for name in names {
                let source = try String(contentsOf: url.appendingPathComponent(name), encoding: .utf8)
                out.append(("\(directory)/\(name)", RedesignSourceScan.codeOnly(source)))
            }
        }
        return out
    }

    /// The sweep must actually visit the tree. Without this every rule below
    /// passes on an empty list.
    func testTheSweepVisitsTheWholeRedesignTree() throws {
        let files = try sweep()
        XCTAssertGreaterThanOrEqual(files.count, 60,
                                    "the design sweep visited only \(files.count) files; it visited 68 when written")
        XCTAssertTrue(files.contains { $0.path.hasSuffix("/HomeScreen.swift") })
        XCTAssertTrue(files.contains { $0.path.hasSuffix("/TitheMicroLabel.swift") })
        XCTAssertTrue(files.contains { $0.path.hasSuffix("/DebugScreenRouter.swift") })
    }

    // MARK: - Rule 1 · colour literals (M-2)

    /// `CLAUDE.md`: "`TitheColors.*` and `TitheTypography.*` only — never
    /// `Color(hex:)` or `.custom("…")` in Screens/, Views/, Components/."
    /// The rule is absolute and the allow-list is EMPTY: M-2's single site
    /// (`PermissionsScreen`'s `groundColor`) was closed by pointing it at
    /// `TitheColors.inkLightMode`, which is the same value, so the reported
    /// D11 divergence survives without a literal.
    func testNoScreenMintsAColourLiteral() throws {
        for file in try sweep() where file.code.contains("Color(hex:") {
            XCTFail("\(file.path) mints a colour literal — `TitheColors` only, and every hex the "
                    + "redesign needs is already on the ladder")
        }
    }

    // MARK: - Rule 2 · type faces (M-4)

    /// `Font.custom` is allowed here — the redesign's faces are bundled, not
    /// system — but only through `TitheTypography.Face.*`. A string literal is
    /// a new face, minted in a screen file.
    func testEveryCustomFontGoesThroughTheFaceConstants() throws {
        for file in try sweep() where file.code.contains("Font.custom(\"") {
            XCTFail("\(file.path) names a font FACE by string literal — use `TitheTypography.Face.*`")
        }
    }

    // MARK: - Rule 3 · `.system(size:)` (M-3's tail)

    /// `CLAUDE.md`: "`.system(size:)` only for `Image(systemName:)`."
    ///
    /// ALLOW-LIST, with its reason: `PermissionsScreen`'s mock iOS
    /// notification and Health dialogs deliberately depict the OS's OWN
    /// chrome, which is San Francisco and not a Tithe face. Rendering those in
    /// Neue Haas would be the bug. Six sites, and the count is frozen so a
    /// seventh, or one anywhere else, fails. The sixth is the notification
    /// mock's "now" timestamp (PermissionsScreen.swift:539), added by Part 2
    /// plan 1b.
    func testSystemSizeIsOnlyForSFSymbolsOrTheMockOSChrome() throws {
        var offenders: [String] = []
        for file in try sweep() {
            let lines = file.code.components(separatedBy: "\n")
            for (index, line) in lines.enumerated() where line.contains(".system(size:") {
                let context = lines[max(0, index - 3)...index].joined(separator: "\n")
                if !context.contains("systemName") {
                    offenders.append("\(file.path):\(index + 1)")
                }
            }
        }
        for offender in offenders {
            XCTAssertTrue(offender.contains("PermissionsScreen.swift"),
                          "\(offender) uses `.system(size:)` on Tithe-voice text — only `Image(systemName:)` "
                          + "and PermissionsScreen's mock OS dialogs may")
        }
        XCTAssertEqual(offenders.count, 6,
                       "the mock-OS-chrome allow-list is exactly six sites in PermissionsScreen; found \(offenders.count): \(offenders)")
    }

    // MARK: - Rule 4 · uppercase (M-3)

    /// `TitheMicroLabel.swift:8` claimed `.textCase(.uppercase)` "lives here
    /// and nowhere else". It never did — the review found seven other sites.
    /// The claim is corrected at its own site; the TRUTH is held here.
    ///
    /// ALLOW-LIST. Four of the seven are display-type uppercase that the
    /// markup itself asks for and are defensible under "ground truth wins";
    /// three are new uppercase rungs `02-TOKENS §3` does not carry and are
    /// reported divergences. Both kinds are listed so a NEW one fails, and so
    /// that closing one is a visible deletion here.
    private static let uppercaseAllowList: Set<String> = [
        "Tithe/Components/Redesign/TitheMicroLabel.swift",         // the primitive itself
        "Tithe/Screens/Redesign/ShieldPhaseScreens.swift",         // Bold 30 display — markup
        "Tithe/Screens/Redesign/CommitFlowSessionScreens.swift",   // Bold 30 x2 — markup
        // REMOVED 2026-09-30 (step 3, Task 6): SessionLoopContentBlocks.swift's Bold 26 path name is
        // sentence case on the board's S2 panel.
        "Tithe/Screens/Redesign/SignInScreen.swift",               // REPORTED: Medium 13 / 0.16em, no §3 rung
        "Tithe/Screens/Redesign/PermissionsScreen.swift",          // mock OS chrome, `.system(size: 12)`
        "Tithe/Components/Redesign/TitheTabBar.swift",             // handoff tab bar labels in caps (ruling B, 2026-09-29; board H11)
        "Tithe/Screens/Redesign/HomeScreen.swift",                 // the Home date header, tracked caps (Step 2 Task 4; board H11 "SATURDAY 26 SEPTEMBER")
        "Tithe/Screens/Redesign/SessionSetupScreen.swift",         // S1's section eyebrows, Futura 12 / 0.16em caps (step 3 Task 7; board S1 "TIME TO RECLAIM")
    ]

    func testUppercaseIsConfinedToItsAllowList() throws {
        var seen: Set<String> = []
        for file in try sweep() where file.code.contains(".textCase(.uppercase)") {
            seen.insert(file.path)
            XCTAssertTrue(Self.uppercaseAllowList.contains(file.path),
                          "\(file.path) applies `.textCase(.uppercase)` outside `TitheMicroLabel` and outside the "
                          + "reported allow-list. Micro labels are the only uppercase in the app; if the markup "
                          + "genuinely asks for another, add it HERE with its citation.")
        }
        XCTAssertEqual(seen, Self.uppercaseAllowList,
                       "the uppercase allow-list no longer matches the tree — a site was removed (delete its row) "
                       + "or the sweep changed")
    }

    // MARK: - Rule 5 · shadows (M-9)

    /// `00-SHELL.md:152` on the `swipeCards` box-shadow: "this is the one
    /// sanctioned shadow in the app". That is the exit-deck card, and it now
    /// has company: `PermissionsScreen`'s Health device mock reproduces the
    /// prototype's own box-shadow (`Tithe Permissions.dc.html:97`) on its
    /// cream heart tile, inside a depiction of a foreign screen, not a Tithe
    /// surface. Exactly two sites.
    ///
    /// REPORTED, and NOT fixable from this lane: `CLAUDE.md` says the single
    /// sanctioned exception is "the Shield panel", and the Shield panel draws
    /// no shadow. The code follows ground truth and the rubric is stale.
    /// `CLAUDE.md` is outside this round's permitted paths, so the correction
    /// is filed rather than made — and this pin is what stops a future
    /// reviewer acting on the stale rubric by adding a shadow to the Shield
    /// panel.
    func testTheSanctionedShadowIsTheDeckCardAndNothingElse() throws {
        var sites: [String] = []
        for file in try sweep() {
            let count = file.code.components(separatedBy: ".shadow(").count - 1
            if count > 0 { sites.append("\(file.path) x\(count)") }
        }
        XCTAssertEqual(sites, ["Tithe/Screens/Redesign/PermissionsScreen.swift x1",
                                "Tithe/Components/Redesign/SessionLoopContentBlocks.swift x1"],
                       "the app has exactly TWO shadows: the exit-deck card (00-SHELL.md:152) and the Health "
                       + "device mock's heart tile in PermissionsScreen, which reproduces the prototype's own "
                       + "box-shadow (Tithe Permissions.dc.html:97) inside a depiction of a foreign screen, not "
                       + "a Tithe surface. Elevation is surface tone, hairlines and spacing — never a drop shadow. "
                       + "NOTE: CLAUDE.md's own rubric says 'the Shield panel', which is stale; the Shield "
                       + "panel draws no shadow and must not gain one.")
    }

    // MARK: - Rule 7 · Reduce Motion and the duration ceiling (M-1)

    /// `CLAUDE.md`: "Respect Reduce Motion: wrap imperative animation in
    /// `TitheAnimation.motion(_:reduceMotion:)`." The review found 8 of 11
    /// sites honouring it. All of them do now, and this holds it: every
    /// `.animation(` and `withAnimation(` in the swept tree must reach the
    /// helper — or the equivalent `reduceMotion ?` ternary, which
    /// `ManifestoScreen` uses and which is correct if hand-rolled.
    func testEveryImperativeAnimationIsReduceMotionAware() throws {
        var sites = 0
        for file in try sweep() {
            let lines = file.code.components(separatedBy: "\n")
            for (index, line) in lines.enumerated()
            where line.contains(".animation(") || line.contains("withAnimation(") {
                sites += 1
                // The call can wrap over three lines; read the statement, not the line.
                let statement = lines[index..<min(lines.count, index + 3)].joined(separator: " ")
                XCTAssertTrue(statement.contains("TitheAnimation.motion(") || statement.contains("reduceMotion ?"),
                              "\(file.path):\(index + 1) animates without asking Reduce Motion — "
                              + "wrap it in `TitheAnimation.motion(_:reduceMotion:)`")
            }
        }
        XCTAssertGreaterThanOrEqual(sites, 10,
                                    "the animation sweep found only \(sites) sites; it found 10 when written")
    }

    /// `CLAUDE.md`'s Animation Rules: "Durations 140-420ms". The review found
    /// `PermissionsScreen`'s step cross-fade at 440.
    ///
    /// ONE SANCTIONED EXCEPTION, and it is a gesture rather than an animation:
    /// `TitheHoldButton.Metrics.holdDuration` is the 900ms hold-to-confirm the
    /// Animation Rules name in their own next line. It is asserted here at its
    /// own value so the exception cannot quietly become a ceiling breach.
    func testEveryAnimationDurationIsInsideTheHouseCeiling() {
        let ceiling = 0.42
        let floor = 0.14
        let durations: [(String, Double)] = [
            ("TitheAnimation.durationStandard", Double(TitheAnimation.durationStandard)),
            ("TithePillButton.pressDuration", Double(TithePillButton.Metrics.pressDuration)),
            ("TitheHoldButton.releaseDrainDuration", TitheHoldButton.Metrics.releaseDrainDuration),
            ("TitheSlideToCommit.settleDuration", TitheSlideToCommit.Metrics.settleDuration),
            ("TitheKnobConfirm.snapBackDuration", TitheKnobConfirm.Metrics.snapBackDuration),
        ]
        for (name, value) in durations {
            XCTAssertLessThanOrEqual(value, ceiling + 0.0001, "\(name) is \(value * 1000)ms, past the 420ms ceiling")
            XCTAssertGreaterThanOrEqual(value, floor - 0.0001, "\(name) is \(value * 1000)ms, under the 140ms floor")
        }
        XCTAssertEqual(TitheHoldButton.Metrics.holdDuration, 0.9, accuracy: 0.0001,
                       "the 900ms hold is the ONE sanctioned duration outside the 140-420ms band")
    }

    /// RR-3 (fix-round re-review, 2026-09-07). The rule above reads FIVE NAMED
    /// CONSTANTS, so M-1's own correction —
    /// `PermissionsScreen.Metrics.stepDuration` 0.44 -> 0.42 — could be reverted
    /// without failing anything. This is the swept form the re-review asked
    /// for: it reads every `static let …Duration…: Double = …` out of the tree
    /// at runtime, the way the reduce-motion rule sweeps `.animation(`, so a
    /// duration constant added tomorrow in a file nobody remembers is inside
    /// the ceiling or the suite is red.
    ///
    /// The exception list is the 900ms hold and nothing else — the one duration
    /// `CLAUDE.md`'s Animation Rules name outside the 140-420ms band, and it is
    /// a GESTURE, not an animation. It is keyed by `file:constant` so a second
    /// file cannot inherit the exemption by reusing the name.
    func testEveryDurationConstantInTheSweptTreeIsInsideTheHouseCeiling() throws {
        let ceiling = 0.42, floor = 0.14
        let sanctioned: Set<String> = [
            "Tithe/Components/Redesign/TitheHoldButton.swift:holdDuration",   // the 900ms hold
        ]
        let pattern = try NSRegularExpression(
            pattern: #"static\s+(?:let|var)\s+([A-Za-z0-9_]*[Dd]uration[A-Za-z0-9_]*)\s*:\s*(?:Double|TimeInterval|CGFloat)\s*=\s*([0-9]*\.?[0-9]+)"#)

        var found = 0
        for file in try sweep() {
            let range = NSRange(file.code.startIndex..., in: file.code)
            for match in pattern.matches(in: file.code, range: range) {
                guard let nameRange = Range(match.range(at: 1), in: file.code),
                      let valueRange = Range(match.range(at: 2), in: file.code),
                      let value = Double(file.code[valueRange]) else { continue }
                let name = String(file.code[nameRange])
                let key = "\(file.path):\(name)"
                found += 1
                if sanctioned.contains(key) {
                    XCTAssertEqual(value, 0.9, accuracy: 0.0001,
                                   "\(key) is the sanctioned 900ms hold; it may not become some other number")
                    continue
                }
                XCTAssertLessThanOrEqual(value, ceiling + 0.0001,
                                         "\(key) is \(value * 1000)ms, past `CLAUDE.md`'s 420ms ceiling")
                XCTAssertGreaterThanOrEqual(value, floor - 0.0001,
                                            "\(key) is \(value * 1000)ms, under the 140ms floor")
            }
        }
        XCTAssertGreaterThanOrEqual(found, 9,
                                    "the duration sweep found only \(found) constants; it found 9 when written "
                                    + "(crossfadeDuration, viewSwapDuration, stepDuration, holdDuration, "
                                    + "releaseDrainDuration, pressDuration, settleDuration x2, snapBackDuration)")
    }

    // MARK: - Rule 6 · tap targets (restored 2026-09-20, FD-125(a) / score #10;
    // widened 2026-09-20, fix round 1 after review)
    //
    // The rule was removed when its single subject (the sign-in password reveal) was deleted with
    // the dead email form. It comes back as a SWEEP rather than a single-subject assertion: any
    // interactive control in the redesign directories that pins itself to an explicit frame under
    // 44pt fails, with today's known exceptions allow-listed by name. The allow-list may only
    // shrink.
    //
    // `RedesignSourceScan.frames(in:)` carries the scan and its own stated limits (see that file);
    // the cases below are its contract, table-tested on inline source strings before the sweep
    // ever touches the real tree. Fix round 1 widened the scanner to see the two-closure
    // `Button { } label: { }` form and symbolic (`Metrics.name`) frame values — both were
    // previously invisible end to end — and added the three cases marked below that the first
    // round's table never tried, one of which (the `.onTapGesture` case) had never actually
    // exercised that code path with a "found" result before.

    private func offenders(in source: String) -> [RedesignSourceScan.FrameMatch] {
        RedesignSourceScan.frames(in: source).matches.filter { match in
            match.isInteractive && ((match.width.map { $0 < 44 } ?? false) || (match.height.map { $0 < 44 } ?? false))
        }
    }

    func test_scannerTableCase_aSubFortyFourButtonIsFlagged() {
        let source = """
        struct Sample: View {
            var body: some View {
                Button(action: {}) {
                    Image(systemName: "xmark")
                }
                .frame(width: 30, height: 30)
            }
        }
        """
        XCTAssertEqual(offenders(in: source).count, 1, "a bare 30x30 Button must be flagged")
    }

    func test_scannerTableCase_aCompensatingLaterFrameReadsClean() {
        // The real idiom this tree already uses (`ManifestoScreen.dots`): a small frame, then a
        // LATER literal `.frame(>=44,>=44)` that actually governs layout, plus `.contentShape`.
        let source = """
        struct Sample: View {
            var body: some View {
                Button(action: {}) {
                    Image(systemName: "xmark")
                }
                .frame(width: 30, height: 30)
                .contentShape(Rectangle())
                .frame(width: 44, height: 44)
            }
        }
        """
        XCTAssertEqual(offenders(in: source).count, 0, "the later 44x44 frame is what SwiftUI lays the view out at")
    }

    func test_scannerTableCase_aDecorativeImageWithNoGestureReadsClean() {
        let source = """
        struct Sample: View {
            var body: some View {
                Image(systemName: "xmark")
                    .frame(width: 30, height: 30)
            }
        }
        """
        XCTAssertEqual(offenders(in: source).count, 0, "a decorative image with no Button/onTapGesture nearby is not a tap target")
    }

    // MARK: Fix round 1 — the cases the review found missing

    func test_scannerTableCase_aTwoClosureButtonWithASmallFrameInTheLabelIsFlagged() {
        // Blind spot A: `Button { action } label: { content }` — six real, previously invisible
        // sites (`HomeScreen.swift:607,617,843,889`, `BranchContentBlocks.swift:261`,
        // `AuditContentBlocks.swift:309`). No frame is chained onto the whole construct here, so
        // the label closure's own SOLE ROOT expression's frame is what governs it.
        let source = """
        struct Sample: View {
            var body: some View {
                Button {
                    doSomething()
                } label: {
                    Image(systemName: "star")
                        .frame(width: 30, height: 30)
                }
            }
        }
        """
        XCTAssertEqual(offenders(in: source).count, 1, "a 30x30 frame on the label's own root must be flagged")
    }

    func test_scannerTableCase_aTwoClosureButtonWithAPaddingEnlargedHitAreaReadsClean() {
        // The real fix idiom (`AuditContentBlocks.ratingPill`, below): a `contentShape`
        // snapshotted OUTSIDE positive padding really does enlarge the hit region in SwiftUI, by
        // `2 * padding` on that axis. 40 + 2*2 = 44. Height-only frame, matching the real site —
        // a width+height frame would still be flagged on the UNPADDED axis, which is correct.
        let source = """
        struct Sample: View {
            var body: some View {
                Button {
                    doSomething()
                } label: {
                    Text("Worth it")
                        .frame(height: 40)
                        .padding(.vertical, 2)
                        .contentShape(Rectangle())
                        .padding(.vertical, -2)
                }
            }
        }
        """
        XCTAssertEqual(offenders(in: source).count, 0, "padding(2) + contentShape + padding(-2) reaches 44 on the padded axis")
    }

    /// F8 (whole-plan review, 2026-09-20). `AuditContentBlocks.ratingPill`'s fix added a SECOND
    /// `.contentShape(.accessibility, Rectangle())` beside the interaction one, between the same
    /// padding pair — the accessibility frame needs the identical enlargement, at the identical
    /// layer. The scanner's own triple check (`padding, contentShape, padding` as three
    /// CONSECUTIVE calls) went blind to the real fix the moment a second `contentShape` sat
    /// between them, so this table case is the regression F8 introduced and the widening that
    /// closes it.
    /// *** NAMED MUTANT (scanner-two-contentshape-blind) — require exactly one `contentShape`
    ///     between the padding pair again (revert the widening): dies here. ***
    func test_scannerTableCase_twoConsecutiveContentShapesBetweenThePaddingPairBothReadClean() {
        let source = """
        struct Sample: View {
            var body: some View {
                Button {
                    doSomething()
                } label: {
                    Text("Worth it")
                        .frame(height: 40)
                        .padding(.vertical, 2)
                        .contentShape(Rectangle())
                        .contentShape(.accessibility, Rectangle())
                        .padding(.vertical, -2)
                }
            }
        }
        """
        XCTAssertEqual(offenders(in: source).count, 0,
                       "an interaction AND an accessibility contentShape, both inside the same padding pair, must both credit the enlargement")
    }

    func test_scannerTableCase_anOnTapGestureBehindASmallLiteralFrameIsFlagged() {
        // The backward-walk path (root -> forward through the chain including `.onTapGesture`
        // itself) had never returned a "found" result in any test or on the real tree before
        // this round — table-tested here for the first time.
        let source = """
        struct Sample: View {
            var body: some View {
                Capsule()
                    .frame(width: 20, height: 20)
                    .onTapGesture { doSomething() }
            }
        }
        """
        XCTAssertEqual(offenders(in: source).count, 1, "a 20x20 frame directly ahead of .onTapGesture must be flagged")
    }

    func test_scannerTableCase_aDecorativeChildInsideAButtonIsNotFlagged() {
        // The scanner's first bug (task 7's original commit): an `.overlay` hairline underline
        // nested inside a button's label is not what governs the button's own hit-testing
        // bounds. Still excluded after the widening.
        let source = """
        struct Sample: View {
            var body: some View {
                Button(action: {}) {
                    Text("View terms")
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(Color.black).frame(height: 1)
                        }
                }
                .buttonStyle(.plain)
            }
        }
        """
        XCTAssertEqual(offenders(in: source).count, 0, "a decorative overlay hairline inside the label is not the button's own frame")
    }

    func test_scannerTableCase_aSymbolicFrameResolvingToFortyIsFlagged() {
        let source = """
        struct Sample: View {
            enum Metrics {
                static let pillHeight: CGFloat = 40
            }
            var body: some View {
                Button(action: {}) {
                    Text("Worth it")
                }
                .frame(height: Metrics.pillHeight)
            }
        }
        """
        let result = RedesignSourceScan.frames(in: source)
        XCTAssertTrue(result.unresolvedSymbols.isEmpty, "pillHeight is declared in the same file and must resolve")
        let hits = result.matches.filter { $0.isInteractive && (($0.height.map { $0 < 44 }) ?? false) }
        XCTAssertEqual(hits.count, 1, "a symbolic frame resolving to 40 must be flagged")
    }

    func test_scannerTableCase_aSymbolicFrameResolvingToFortyEightReadsClean() {
        let source = """
        struct Sample: View {
            enum Metrics {
                static let pillHeight: CGFloat = 48
            }
            var body: some View {
                Button(action: {}) {
                    Text("Worth it")
                }
                .frame(height: Metrics.pillHeight)
            }
        }
        """
        XCTAssertEqual(offenders(in: source).count, 0, "a symbolic frame resolving to 48 reads clean")
    }

    func test_scannerTableCase_anUnresolvableSymbolIsReportedNotFailed() {
        let source = """
        struct Sample: View {
            var body: some View {
                Button(action: {}) {
                    Text("Worth it")
                }
                .frame(height: Metrics.mysteryHeight)
            }
        }
        """
        let result = RedesignSourceScan.frames(in: source)
        XCTAssertEqual(result.matches.count, 0, "an unresolved symbol produces no verdict either way")
        XCTAssertEqual(result.unresolvedSymbols, ["Metrics.mysteryHeight"])
    }

    /// *** NAMED MUTANT (tap-target-under-44) — add `.frame(width: 32, height: 32)` to a `Button`
    ///     in `Tithe/Components/Redesign/`: dies on the sweep's assertion. ***
    func test_noInteractiveControlPinsItselfUnderFortyFourPoints() throws {
        let dirs = ["Tithe/Screens/Redesign", "Tithe/Components/Redesign"]
        // Measured at red, fix round 1, 2026-09-20: with the widened scanner (label-closure
        // buttons, symbolic frames), the sweep found ONE real offender —
        // `AuditContentBlocks.swift`'s `ratingPill` (`Metrics.pillHeight` = 40, no compensating
        // hit area) — fixed in the same round (padding+contentShape+padding to 44; see the
        // ratingPill diff and `AuditRatingPillHitAreaTests`/capture). Re-measured after the fix:
        // zero offenders. The allow-list is therefore empty — there is nothing to excuse.
        let allowed: Set<String> = []
        var offenders: [String] = []
        var unresolved: Set<String> = []
        for dir in dirs {
            for file in try RedesignSourceScan.swiftFiles(in: dir) {
                let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(file))
                let result = RedesignSourceScan.frames(in: code)
                for match in result.matches where match.isInteractive {
                    if (match.width.map { $0 < 44 } ?? false) || (match.height.map { $0 < 44 } ?? false) {
                        offenders.append("\(file):\(match.symbol) \(match.width ?? -1)x\(match.height ?? -1)")
                    }
                }
                unresolved.formUnion(result.unresolvedSymbols.map { "\(file):\($0)" })
            }
        }
        // Not a failure — the rule's remaining blind spot, printed so it stays visible.
        print("Rule 6: \(unresolved.count) unresolved symbolic width/height reference(s): \(unresolved.sorted())")
        XCTAssertEqual(Set(offenders).subtracting(allowed), [],
                       "interactive controls under 44pt: \(offenders.sorted())")
    }

    /// Launch-readiness score 2026-09-20, dimension 4: `GrainLayer` tiles `Image("SuedeGrain")` rows x
    /// columns times per screen with no hidden trait, so VoiceOver stops on texture (11 of Home's 26
    /// stops, FD-86). The grain is decoration: the whole layer is hidden from accessibility, once,
    /// in the shared view every ground uses. Mutant: delete `.accessibilityHidden(true)` from
    /// `GrainLayer.body` -> this assertion fails.
    func test_theGrainLayerIsHiddenFromAccessibility() throws {
        let source = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/TitheGroundScreen.swift"))
        let start = try XCTUnwrap(source.range(of: "struct GrainLayer"), "GrainLayer moved or was renamed")
        let body = source[start.lowerBound...]
        let end = body.range(of: "\n}\n")?.lowerBound ?? body.endIndex
        XCTAssertTrue(body[..<end].contains(".accessibilityHidden(true)"),
                      "GrainLayer draws decorative texture and must be hidden from VoiceOver")
    }

    // MARK: - D11 (UX audit 2026-09-20) — quiet text buttons have no pressed look

    /// `TitheQuietTextButton` (`AuditContentBlocks.swift`) and `TitheQuietLink`
    /// (`SessionExitScreens.swift`) gave no visual feedback on press at all — the pill's own
    /// treatment (`TithePillButton.body`) is reused verbatim rather than invented: `brightness
    /// (0.96)` + a 1pt downward settle, 140ms ease-out, Reduce-Motion-wrapped through
    /// `TitheAnimation.motion(_:reduceMotion:)`. Only the PRESSED frame changes — `isPressed`
    /// starts `false`, so `.brightness(0)`/`.offset(y: 0)` are no-ops at rest and every screen
    /// at rest stays byte-identical.
    ///
    /// *** NAMED MUTANT (D11-quiet-pressed-look) — drop the `.brightness`/`.offset` pair from
    ///     `TitheQuietTextButton`'s label: dies here. ***
    func test_bothQuietPrimitivesGetThePillsPressedTreatment() throws {
        for (file, structName) in [
            ("Tithe/Components/Redesign/AuditContentBlocks.swift", "struct TitheQuietTextButton"),
            ("Tithe/Screens/Redesign/SessionExitScreens.swift", "struct TitheQuietLink"),
        ] {
            let source = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(file))
            guard let structRange = source.range(of: structName) else {
                XCTFail("\(structName) not found in \(file)"); continue
            }
            let nextStructStart = source.range(of: "\nstruct ", range: structRange.upperBound..<source.endIndex)?.lowerBound ?? source.endIndex
            let body = source[structRange.upperBound..<nextStructStart]

            XCTAssertTrue(body.contains("@Environment(\\.accessibilityReduceMotion) private var reduceMotion"),
                          "\(structName) must read Reduce Motion")
            XCTAssertTrue(body.contains("@State private var isPressed = false"),
                          "\(structName) must track its own pressed state")
            // Applied only INSIDE an `if isPressed` branch, never as a neutral `isPressed ? … :
            // 0` on an unconditional modifier — the neutral form still attaches a filter
            // modifier at rest, which measurably perturbed text anti-aliasing (found by `cmp`
            // against the `paywall` fixture; fixed by branching instead).
            XCTAssertTrue(body.contains("if isPressed {"),
                          "\(structName) must branch on isPressed, not pass a neutral value to an unconditional modifier")
            XCTAssertTrue(body.contains(".brightness(TitheButtonMotion.pressBrightness - 1)"),
                          "\(structName) must reuse the pill's exact brightness treatment")
            XCTAssertTrue(body.contains(".offset(y: TitheButtonMotion.pressSettle)"),
                          "\(structName) must reuse the pill's exact settle treatment")
            XCTAssertFalse(body.contains("isPressed ? TitheButtonMotion.pressBrightness - 1 : 0"),
                           "\(structName) must not attach brightness unconditionally at a neutral value")
            XCTAssertTrue(body.contains("DragGesture(minimumDistance: 0)"),
                          "\(structName) must detect press the same way the pill does")
            XCTAssertTrue(body.contains(
                "withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.pressDuration), reduceMotion: reduceMotion))"),
                          "\(structName) must animate the press Reduce-Motion-wrapped")
        }
    }

    // MARK: - VoiceOver fix wave 2026-09-21

    /// G1: the deck's accessibility adjust moves one card and clamps at both ends.
    /// Mutant: return `index + step` unclamped -> the two clamp assertions fail.
    func test_theSwipeDeckAdjustedIndexMovesOneCardAndClamps() {
        XCTAssertEqual(TitheSwipeDeck.Metrics.adjustedIndex(from: 0, by: 1, count: 2), 1)
        XCTAssertEqual(TitheSwipeDeck.Metrics.adjustedIndex(from: 1, by: -1, count: 2), 0)
        XCTAssertEqual(TitheSwipeDeck.Metrics.adjustedIndex(from: 1, by: 1, count: 2), 1)
        XCTAssertEqual(TitheSwipeDeck.Metrics.adjustedIndex(from: 0, by: -1, count: 2), 0)
        XCTAssertEqual(TitheSwipeDeck.Metrics.adjustedIndex(from: 0, by: 1, count: 0), 0)
    }

    /// G1: a VoiceOver member must be able to change the settle choice. The deck is one adjustable
    /// element that routes through the same `onSettle` a drag uses.
    /// Mutant: delete `.accessibilityAdjustableAction` from `TitheSwipeDeck.body` -> fails.
    func test_theSwipeDeckIsAdjustableForVoiceOver() throws {
        let source = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/SessionLoopContentBlocks.swift"))
        let start = try XCTUnwrap(source.range(of: "struct TitheSwipeDeck"), "TitheSwipeDeck moved or was renamed")
        let body = source[start.lowerBound...]
        let end = body.range(of: "private func cardView")?.lowerBound ?? body.endIndex
        let deck = body[..<end]
        XCTAssertTrue(deck.contains(".accessibilityElement(children: .ignore)"))
        XCTAssertTrue(deck.contains(".accessibilityAdjustableAction"))
        XCTAssertTrue(deck.contains("onSettle(adjusted)"), "the adjust must report through the same callback a drag uses")
    }

    /// G2/G3: 60 dial ticks and the carried track are decoration; the clock and the lines beside
    /// them carry the same facts. Same fix as FD-86. Mutants: delete either `.accessibilityHidden(true)`.
    func test_theDialTicksAndCarriedTrackAreHiddenFromVoiceOver() throws {
        let controls = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/SessionLoopControls.swift"))
        let dialStart = try XCTUnwrap(controls.range(of: "struct TitheShieldDial"))
        let dial = controls[dialStart.lowerBound...]
        let ticksEnd = try XCTUnwrap(dial.range(of: "center()")).lowerBound
        XCTAssertTrue(dial[..<ticksEnd].contains(".accessibilityHidden(true)"), "the tick loop must be hidden")

        let blocks = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/SessionLoopContentBlocks.swift"))
        let trackStart = try XCTUnwrap(blocks.range(of: "GeometryReader { geo in"))
        let track = blocks[trackStart.lowerBound...]
        let trackEnd = try XCTUnwrap(track.range(of: "Text(windowLine)")).lowerBound
        XCTAssertTrue(track[..<trackEnd].contains(".accessibilityHidden(true)"), "the carried track must be hidden")
    }

    /// G4: "Amount" and its figure are one fact. Mutant: delete the combine -> fails.
    func test_theFactCellRowIsOneVoiceOverStop() throws {
        let source = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/TitheFactCell.swift"))
        let start = try XCTUnwrap(source.range(of: "trailingBlock(value: value)"))
        let tail = source[start.lowerBound...]
        let end = try XCTUnwrap(tail.range(of: ".overlay(alignment: .top)")).lowerBound
        XCTAssertTrue(tail[..<end].contains(".accessibilityElement(children: .combine)"))
    }

    /// G5: a hidden-label switch beside a separate Text has no name. Each row is combined so the
    /// switch is announced with the row's own drawn label. Mutant: delete either combine.
    /// Scanned by range, not by file-wide count: SettingsView already combines its profile header,
    /// so a count would let one of the two row combines be deleted unnoticed.
    func test_settingsSwitchRowsAreNamed() throws {
        let source = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/SettingsView.swift"))
        let afterEachHiddenLabel = source.components(separatedBy: ".labelsHidden()").dropFirst()
        XCTAssertGreaterThanOrEqual(afterEachHiddenLabel.count, 2)
        for (row, tail) in afterEachHiddenLabel.enumerated() {
            let end = try XCTUnwrap(tail.range(of: ".padding("), "hidden-label switch row \(row) has no padding after it").lowerBound
            XCTAssertTrue(tail[..<end].contains(".accessibilityElement(children: .combine)"),
                          "hidden-label switch row \(row) must be combined with its label, directly after its HStack")
        }
    }

    /// G6: a screen swapped in place must tell VoiceOver. Mutant: remove the modifier from the
    /// onboarding container -> fails.
    func test_onboardingAnnouncesEachScreenChange() throws {
        let container = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(
            "Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift"))
        XCTAssertTrue(container.contains(".titheAnnouncesScreenChange(on: state.currentScreen)"))
        let helper = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/TitheHoldButton.swift"))
        XCTAssertTrue(helper.contains("UIAccessibility.post(notification: .screenChanged, argument: nil)"))
    }

    /// Review 2026-09-21: a combined switch row flips through an explicit action, not through
    /// where a synthetic tap happens to land. Mutants: delete either `.accessibilityAction`.
    func test_settingsSwitchRowsFlipThroughAnExplicitAction() throws {
        let source = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/SettingsView.swift"))
        XCTAssertTrue(source.contains(".accessibilityAction { calendarSyncEnabled.toggle() }"))
        XCTAssertTrue(source.contains(".accessibilityAction { isOn.wrappedValue.toggle() }"))
    }

    /// Review 2026-09-21: the exit cover's announcement is checked against the live phase at post
    /// time. Mutants: drop the `isLive` guard in the helper; drop the trailing check at the cover.
    func test_theExitChainAnnouncementIsGuardedByTheLivePhase() throws {
        let helper = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/TitheHoldButton.swift"))
        XCTAssertTrue(helper.contains("guard isLive() else { return }"))
        let app = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/TitheApp.swift"))
        XCTAssertTrue(app.contains(".titheAnnouncesScreenChange(on: sessionService.phase) { sessionService.phase.isExitChainGate }"))
    }

    /// G7 (register section T addendum 19, "announce the exit gate"): the three exit gates swap in
    /// place inside one cover; VoiceOver is told when the gate changes. Mutant: remove the modifier
    /// from the exit cover -> fails.
    func test_theExitChainAnnouncesEachGate() throws {
        let app = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/TitheApp.swift"))
        let start = try XCTUnwrap(app.range(of: "sessionService.phase.isExitChainGate"))
        let tail = app[start.lowerBound...]
        let end = try XCTUnwrap(tail.range(of: "sessionService.phase == .fitnessExitDecision")).lowerBound
        XCTAssertTrue(tail[..<end].contains(".titheAnnouncesScreenChange(on: sessionService.phase)"))
    }

    /// G8 (second wave; STAGED, not granted): every redesign flow that swaps its steps in place
    /// inside one container tells VoiceOver when the step changes. One row per site. Mutant:
    /// remove the modifier from any one site -> that site's row fails, naming the file.
    func test_theStepDrivenFlowsAnnounceEachScreenChangeToVoiceOver() throws {
        let sites: [(file: String, expected: String)] = [
            ("RedesignSetupFlow.swift", ".titheAnnouncesScreenChange(on: flow.step)"),
            ("RedesignPermissionsFlow.swift", ".titheAnnouncesScreenChange(on: model.screen.step)"),
            ("RedesignLinkFlow.swift", ".titheAnnouncesScreenChange(on: model.state.step)"),
            ("RedesignHabitsFlow.swift", ".titheAnnouncesScreenChange(on: step)"),
            ("RedesignFitnessFlow.swift", ".titheAnnouncesScreenChange(on: model.state.step)"),
            ("RedesignAuditFlow.swift", ".titheAnnouncesScreenChange(on: model.step)"),
            ("RedesignStartingScheduleFlow.swift", ".titheAnnouncesScreenChange(on: model.state.step)"),
        ]
        for site in sites {
            let source = RedesignSourceScan.codeOnly(
                try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/\(site.file)"))
            XCTAssertTrue(source.contains(site.expected), "\(site.file) must carry \(site.expected), once, on its step container")
            XCTAssertEqual(source.components(separatedBy: ".titheAnnouncesScreenChange(").count - 1, 1,
                           "\(site.file) must announce from exactly one place")
        }
    }

    /// R2: the fork's control is drag-only and said nothing about it. It takes the same arrow the
    /// commit slider's knob has. Mutant: remove the overlay from `TitheKnobConfirm`.
    func test_theConfirmKnobCarriesTheSlidersArrow() throws {
        let source = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(
            "Tithe/Components/Redesign/SessionLoopControls.swift"))
        let start = try XCTUnwrap(source.range(of: "struct TitheKnobConfirm"))
        let body = source[start.lowerBound...]
        let end = try XCTUnwrap(body.range(of: "DragGesture(")).lowerBound
        XCTAssertTrue(body[..<end].contains("Image(systemName: \"arrow.right\")"))
    }

    /// R2b: a tap teaches the drag and can never confirm. Behavioural on the pure rule and the
    /// distances. Mutants: `isTap` returns false always; `teachNudge` raised past the completion
    /// line (travel - completionSlack).
    func test_aTapOnTheConfirmKnobTeachesAndNeverConfirms() throws {
        XCTAssertTrue(TitheKnobConfirm.Metrics.isTap(translation: .zero))
        XCTAssertTrue(TitheKnobConfirm.Metrics.isTap(translation: CGSize(width: 3, height: -3)))
        XCTAssertFalse(TitheKnobConfirm.Metrics.isTap(translation: CGSize(width: 40, height: 0)))
        XCTAssertLessThan(TitheKnobConfirm.Metrics.teachNudge,
                          (TitheKnobConfirm.Metrics.travel - TitheKnobConfirm.Metrics.completionSlack) / 2,
                          "the teaching nudge must stay far short of the completion line")
        let source = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(
            "Tithe/Components/Redesign/SessionLoopControls.swift"))
        let start = try XCTUnwrap(source.range(of: "private func teachTheDrag()"))
        let body = source[start.lowerBound...]
        let end = try XCTUnwrap(body.range(of: "enum Metrics")).lowerBound
        XCTAssertFalse(body[..<end].contains("onCompleted"), "the tap response must never confirm")
        XCTAssertTrue(body[..<end].contains("guard !reduceMotion"), "Reduce Motion gets the haptic alone")
    }
}
