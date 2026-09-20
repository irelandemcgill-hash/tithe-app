import XCTest

/// The redesign container must switch over EVERY `OnboardingScreen` case (exhaustive switch, no
/// `default:`), and every case not yet wired must render the SAME shipped view the shipped
/// container renders (fallback parity), so nothing disappears behind the flag.
final class RedesignOnboardingContainerPinTests: XCTestCase {
    private var repoRoot: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }
    private func source(_ rel: String) throws -> String { try String(contentsOf: repoRoot.appendingPathComponent(rel), encoding: .utf8) }

    func test_switchIsExhaustiveWithNoDefault() throws {
        let s = try source("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift")
        XCTAssertTrue(s.contains("switch state.currentScreen {"))
        XCTAssertFalse(s.contains("default:"), "exhaustive switch required — a new OnboardingScreen case must be routed deliberately")
        let enumSrc = try source("Tithe/OnboardingState.swift")
        // Only OnboardingScreen's cases (the enum starts at `enum OnboardingScreen` and ends at its first `}` line)
        let start = enumSrc.range(of: "enum OnboardingScreen")!.lowerBound
        let body = enumSrc[start...]
        let bodyEnd = body.range(of: "\n}")!.lowerBound
        let enumBody = String(body[..<bodyEnd])
        let screenCases = enumBody.components(separatedBy: "\n").compactMap { line -> String? in
            let t = line.trimmingCharacters(in: .whitespaces)
            guard t.hasPrefix("case ") else { return nil }
            let name = String(t.dropFirst(5).prefix { $0.isLetter || $0.isNumber })
            guard !name.isEmpty else { return nil }
            return name
        }
        XCTAssertGreaterThan(screenCases.count, 20, "sweep guard")
        for c in screenCases { XCTAssertTrue(s.contains("case .\(c):"), "container is missing `case .\(c):`") }
    }

    /// Ruling R23 (final-review wave): instead of a hand-picked list of expected shipped
    /// expressions (which silently stops checking anything the moment the shipped container
    /// changes a fallback's exact text), this derives the expectation from
    /// `Tithe/OnboardingContainerView.swift` itself — for every `OnboardingScreen` case NOT in
    /// the wired set below, the redesign container's `case` body must equal the shipped
    /// container's `case` body, comments and whitespace stripped. Plan 2 edits exactly these
    /// wired cases next, so a hand list would need to be revised by hand at the same time; this
    /// pin does not.
    private static let wiredCases: Set<String> = [
        "manifesto", "thesis", "problem", "tagline", "howItWorks", "redirect", "pathConcrete",
        "theDeal", "algorithmAudit", "familyControls", "signIn",
        // 2026-09-08 (FD-19, Part 2 plan 1a task 3): `appSelection` now renders
        // `RedesignAppSelectionFlow`, not the shipped `Screen8_AppSelection()` — no longer
        // eligible for fallback-parity comparison.
        "appSelection",
        // 2026-09-10 (Part 2 plan 2, Task 2, G3/G4): `amount` now renders `RedesignAmountFlow`,
        // not the shipped `Screen9_Amount()` — no longer eligible for fallback-parity comparison.
        "amount",
        // 2026-09-10 (Part 2 plan 2, Task 3, G12/G13/G14/G19): `fitnessConfig` now renders
        // `RedesignFitnessFlow`, not the shipped `Screen11_FitnessConfig()`: no longer eligible
        // for fallback-parity comparison.
        "fitnessConfig",
        // 2026-09-10 (Part 2 plan 2, Task 4, G15, ruling B5): `charityPicker` now renders
        // `RedesignCharityFlow`, not the shipped `Screen9C_CharityPicker()`: no longer eligible
        // for fallback-parity comparison.
        "charityPicker",
        // 2026-09-12 (Part 2 plan 3, Task 2 CONVERTED, ruling C1): `paywall` now renders
        // `RedesignPaywallFlow` over `PaywallLiveBridge` on every launch, not the shipped
        // `Screen13_Paywall()`: no longer eligible for fallback-parity comparison.
        "paywall",
        // 2026-09-12 (Part 2 plan 3, Task 3, G8 to G12, rulings C2/C3): `startingSchedule` now
        // renders `RedesignStartingScheduleFlow` (the OB-1 hybrid) on every launch, not the bare
        // shipped `StartingScheduleFlowView(...)`: no longer eligible for fallback-parity comparison.
        "startingSchedule",
        // 2026-09-12 (Part 2 plan 3, Task 4, G13/G14, rulings C4/C5): `celebration` now renders
        // `CelebrationScreen` over the accepted draft's hour, not the shipped
        // `Screen14_Celebration()`: no longer eligible for fallback-parity comparison.
        "celebration",
        // 2026-09-10 (Part 2 plan 2, Task 6, staged proposal on
        // `proposal/link-accounts-live-bridge`, this branch only): `.linkAccounts` now renders
        // `RedesignLinkFlow` with the live bridge on every non-seeded launch (Release included),
        // not the shipped `Screen9B_LinkAccounts()` fallback: no longer eligible for
        // fallback-parity comparison. THIS DIFFERS FROM THE LANE, where `.linkAccounts` is
        // deliberately absent from this set (the lane's `#else` branch is still the bare shipped
        // call): this branch's own container flip is the money-path conversion this task
        // proposes, not something the lane itself does.
        "linkAccounts",
    ]

    /// Parses `switch state.currentScreen { case .name: <body> case .name2: ... }` into a
    /// case-name -> normalized-body map. A case body runs from the line after its `case .name:`
    /// label to the line before the next `case .name:` label (or the switch's own closing
    /// brace, whichever comes first). Normalization: drop lines that are blank or a `//`
    /// comment once any trailing `// ...` inline comment is also stripped, then trim leading
    /// and trailing whitespace on what remains and join with "\n". This is a source-level parse
    /// (brace-depth tracked from `switch state.currentScreen {`'s own opening brace to find its
    /// matching close), not a regex over the whole file — nested `{`/`}` inside a case body
    /// (closures, `Button { } label: { }`) do not confuse the switch's own boundary because the
    /// scan only inspects TOP-LEVEL `case .name:` label lines within it, never braces.
    private func caseBodies(in source: String) throws -> [String: String] {
        guard let switchRange = source.range(of: "switch state.currentScreen {") else {
            throw XCTSkip("no `switch state.currentScreen {` found")
        }
        let afterOpenBrace = switchRange.upperBound
        var depth = 1
        var index = afterOpenBrace
        while depth > 0 {
            guard index < source.endIndex else { throw XCTSkip("unbalanced braces in switch") }
            let ch = source[index]
            if ch == "{" { depth += 1 } else if ch == "}" { depth -= 1 }
            if depth == 0 { break }
            index = source.index(after: index)
        }
        let switchBody = String(source[afterOpenBrace..<index])
        let lines = switchBody.components(separatedBy: "\n")

        // A `case .name:` label may carry its body on the SAME line (the redesign container's
        // style, e.g. `case .amount: Screen9_Amount()`) or on following lines (the shipped
        // container's style, one statement per line). `inlineRest` captures whatever follows
        // the label's own colon on its own line, so both styles normalize the same way.
        var markers: [(name: String, lineIndex: Int, inlineRest: String)] = []
        for (i, raw) in lines.enumerated() {
            let t = raw.trimmingCharacters(in: .whitespaces)
            guard t.hasPrefix("case ."), let colonRange = t.range(of: ":") else { continue }
            let name = String(t[t.index(t.startIndex, offsetBy: 6)..<colonRange.lowerBound])
            guard !name.isEmpty, name.allSatisfy({ $0.isLetter || $0.isNumber }) else { continue }
            let inlineRest = String(t[colonRange.upperBound...])
            markers.append((name, i, inlineRest))
        }

        var bodies: [String: String] = [:]
        for (m, marker) in markers.enumerated() {
            let bodyEnd = m + 1 < markers.count ? markers[m + 1].lineIndex : lines.count
            let bodyLines = [marker.inlineRest] + lines[(marker.lineIndex + 1)..<bodyEnd]
            bodies[marker.name] = normalizeCaseBody(bodyLines)
        }
        return bodies
    }

    /// Strips comments and blank lines exactly as before, plus one addition (Part 2 plan 2,
    /// Task 5): for a `#if DEBUG ... #else ... #endif` region, this drops the DEBUG-only branch
    /// and keeps only the `#else` branch's own lines — the code Release actually compiles. The
    /// `.linkAccounts` case wraps its DEBUG seed check in exactly this shape (a `-titheSeedLink`
    /// launch renders `RedesignLinkFlow`; otherwise, and always in Release, the bare shipped
    /// `Screen9B_LinkAccounts()`), so a fallback-parity comparison must read what Release
    /// ACTUALLY renders, not the raw DEBUG-inclusive source text — the pin's own doc comment
    /// says every unwired case "must render the SAME shipped view the shipped container
    /// renders," which for `.linkAccounts` in Release is exactly `Screen9B_LinkAccounts()`. A
    /// case with no `#if DEBUG` region (every other case today) is unaffected: `inDebugOnlyBranch`
    /// never turns true, so every line still passes through as before.
    private func normalizeCaseBody(_ lines: [String]) -> String {
        var out: [String] = []
        var inDebugOnlyBranch = false
        for raw in lines {
            var l = raw
            if let commentRange = l.range(of: "//") { l = String(l[..<commentRange.lowerBound]) }
            let trimmed = l.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("#if DEBUG") { inDebugOnlyBranch = true; continue }
            if trimmed.hasPrefix("#else") { inDebugOnlyBranch = false; continue }
            if trimmed.hasPrefix("#endif") { inDebugOnlyBranch = false; continue }
            if inDebugOnlyBranch { continue }
            if trimmed.isEmpty { continue }
            out.append(trimmed)
        }
        return out.joined(separator: "\n")
    }

    func test_unwiredCasesFallBackToTheShippedViews() throws {
        let redesignBodies = try caseBodies(in: try source("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift"))
        let shippedBodies = try caseBodies(in: try source("Tithe/OnboardingContainerView.swift"))

        let unwired = Set(shippedBodies.keys).subtracting(Self.wiredCases)
        // 2026-09-10 DATED CORRECTION (Part 2 plan 2, Task 4): the floor moved 9 -> 8 as
        // `charityPicker` joined `wiredCases` above, one fewer case left eligible for
        // fallback-parity comparison. Same reasoning as Tasks 2 and 3's own additions to
        // `wiredCases` — this guard tracks the count down as each node is wired, it does not
        // hold a case back from being wired.
        // 2026-09-12 DATED CORRECTION (Part 2 plan 3, Tasks 3 and 4): the floor moved 8 -> 6 as
        // `startingSchedule` and `celebration` joined `wiredCases` above. Same reasoning as the
        // plan 2 correction: this guard tracks the count down as nodes are wired.
        //
        // 2026-09-10 DATED CORRECTION (Part 2 plan 2, Task 6, staged proposal on
        // `proposal/link-accounts-live-bridge`, THIS BRANCH ONLY): the proposal's own round moved
        // the floor 8 -> 7 as `linkAccounts` joined `wiredCases` above.
        //
        // 2026-09-12 DATED CORRECTION (Part 2 plan 3, Task 2, staged proposal on
        // `proposal/paywall-live-bridge`): that proposal's own round moved the floor 6 -> 5 as
        // `paywall` joined `wiredCases` above.
        //
        // 2026-09-19 REBASE ARITHMETIC (link v3 + paywall v2, both rebased onto lane head
        // `abda1d4`): the decrements above are independent and compose — the lane's 6
        // (startingSchedule, celebration) minus this stack's two further wired cases
        // (`linkAccounts`, `paywall`) = 4. NOTE both proposals independently wrote 5 for their
        // own single-proposal case, so a textual merge silently keeps 5; 5 is wrong once BOTH
        // are applied. Not a lane change: on the lane itself both cases are still unwired and
        // this guard stays at 6 there.
        XCTAssertGreaterThanOrEqual(unwired.count, 4, "sweep guard: expected at least 4 unwired cases to compare")

        for name in unwired.sorted() {
            guard let shipped = shippedBodies[name] else {
                XCTFail("shipped container is missing case .\(name):"); continue
            }
            guard let redesign = redesignBodies[name] else {
                XCTFail("redesign container is missing case .\(name):"); continue
            }
            XCTAssertEqual(redesign, shipped, "case .\(name): body diverges from the shipped fallback")
        }
    }

    /// U-2 (UX audit 2026-09-20): `ForkScreen` draws its back arrow through
    /// `TitheOnboardingSpineChrome(index: 5, backAction: backAction)` (`ForkScreen.swift`), but
    /// the container's `.redirect:` case constructed it with no `backAction:` argument — the
    /// arrow was wired to the property's own no-op default. Every neighbouring case passes
    /// `backAction: { state.goBack() }`; `.redirect:` now does too.
    ///
    /// *** NAMED MUTANT (U-2-fork-back-arrow) — drop the `backAction:` argument from the
    ///     `.redirect:` case's `ForkScreen(...)` call: dies here. ***
    func test_redirectCaseWiresForkScreensBackAction() throws {
        // Review, 2026-09-20: comment-stripped, so a comment quoting the call cannot satisfy the pin.
        let containerBodies = try caseBodies(in: RedesignSourceScan.codeOnly(try source("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift")))
        let redirectBody = try XCTUnwrap(containerBodies["redirect"], "container is missing case .redirect:")
        XCTAssertTrue(redirectBody.contains("backAction: { state.goBack() }"),
                      "case .redirect: must pass backAction: { state.goBack() } to ForkScreen, matching its neighbours")

        let forkSource = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/ForkScreen.swift"))
        XCTAssertTrue(forkSource.contains("backAction: @escaping () -> Void = {}"),
                      "ForkScreen's init must accept a backAction parameter for the container to pass")
    }
}
