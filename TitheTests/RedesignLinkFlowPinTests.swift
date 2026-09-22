import XCTest
@testable import Tithe

// MARK: - RedesignLinkFlowPinTests
//
// Task 5 fix round 1 (ruling S7). The review's one Important finding: the requesting state
// (pill disabled, Later hidden) was enforced only in `RedesignLinkFlowModel`, never visually:
// the four link screens carried no `enabled`/visibility hook to receive it. S7 threads
// `isPrimaryEnabled: Bool = true` (all four screens) and `showsLater: Bool = true`
// (`LinkChooseScreen`, `LinkCheckingScreen`, `LinkConsentScreen`; `LinkCompleteScreen` never
// had a Later action) into the screens' own pills, and has `RedesignLinkFlow` pass
// `!model.state.isRequesting` / `!(model.state.isRequesting || model.isVerifyingDestination)`
// at the four call sites. Every default stays `true` so the fixture-route captures (Step 4 of
// this fix round) remain byte-identical.
//
// This is a source-scan pin, same shape as `BranchesPinTests`' own router-only-boundary sweep:
// it reads the actual `.swift` text rather than instantiating views (these four screens are
// plain structs with closures for actions; there is no observable "pill enabled" state to probe
// without a snapshot renderer).
final class RedesignLinkFlowPinTests: XCTestCase {

    private enum SourceScanError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from): return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    private static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SourceScanError.rootNotFound(filePath)
    }

    /// Comments stripped so a doc comment that merely *mentions* `showsLater` (e.g.
    /// `LinkCompleteScreen`'s own "No `showsLater` here" note) never counts as a code
    /// occurrence.
    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }

    private static func occurrences(of needle: String, in haystack: String) -> Int {
        haystack.components(separatedBy: needle).count - 1
    }

    // MARK: - 1 · RedesignLinkFlow.swift call sites (NAMED MUTANT (o))
    //
    // Dropping `showsLater:` from any of the three that carry it drops that count and fails the
    // second pin below. CORRECTED 2026-09-20 (fix round 1, U-10): `isPrimaryEnabled: true` is no
    // longer the mutant for `.checking`/`.consent`/`.complete` — it is the fix (see the dated
    // comment on the pin immediately below). It remains the mutant for `.choose` alone, which
    // ruling S7's original coupling still governs.

    /// CORRECTED 2026-09-20 (fix round 1, reviewer, U-10). This asserted all four call sites
    /// passed `isPrimaryEnabled: !model.state.isRequesting` (ruling S7's original shape). Once
    /// `LinkCheckingScreen`/`LinkConsentScreen`/`LinkCompleteScreen` gained `isWorking:
    /// model.state.isRequesting` (U-10), that same expression ALSO feeding `isPrimaryEnabled`
    /// meant `enabled: false` and `isWorking: true` fired together on every request — and
    /// `TithePillButton`'s `.disabled(!enabled)` dims regardless of `isWorking`, so all three
    /// requesting pills drew dimmed, not working (caught by recapturing `linkChecking-working`
    /// and looking). `isRequesting` on each of those three steps means exactly ITS OWN one
    /// action, which `isWorking` now covers in full, so `isPrimaryEnabled` there is a bare `true`.
    /// `.choose` is untouched — U-10 did not add `isWorking` there, so ruling S7's original
    /// coupling still holds for it alone.
    func testRedesignLinkFlowPassesIsPrimaryEnabledPerRulingS7ExceptWhereIsWorkingNowCoversIt() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift"))
        let oldShapeCount = Self.occurrences(of: "isPrimaryEnabled: !model.state.isRequesting", in: source)
        XCTAssertEqual(oldShapeCount, 1, "only LinkChooseScreen keeps ruling S7's original coupling")
        let newShapeCount = Self.occurrences(of: "isPrimaryEnabled: true", in: source)
        XCTAssertEqual(newShapeCount, 3, "LinkCheckingScreen/LinkConsentScreen/LinkCompleteScreen: isWorking owns the "
                       + "in-flight signal now, so isPrimaryEnabled is unconditional")
    }

    func testRedesignLinkFlowPassesShowsLaterAtTheThreeCallSitesThatHaveALater() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift"))
        let count = Self.occurrences(
            of: "showsLater: !(model.state.isRequesting || model.isVerifyingDestination)",
            in: source
        )
        XCTAssertEqual(count, 3, "LinkChooseScreen/LinkCheckingScreen/LinkConsentScreen must each receive showsLater; "
                       + "LinkCompleteScreen never had a Later action, so it is deliberately excluded, per ruling S7")
    }

    // MARK: - 2 · Each screen threads isPrimaryEnabled into its own pill

    func testLinkChooseScreenThreadsIsPrimaryEnabledIntoThePillAndGuardsLater() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/LinkChooseScreen.swift"))
        XCTAssertTrue(source.contains("var isPrimaryEnabled: Bool = true"))
        XCTAssertTrue(source.contains("var showsLater: Bool = true"))
        XCTAssertTrue(source.contains("enabled: selection != nil && isPrimaryEnabled"),
                      "the existing selection guard must still gate the pill alongside isPrimaryEnabled")
    }

    func testLinkCheckingScreenThreadsIsPrimaryEnabledIntoThePillAndGuardsLater() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/LinkCheckingScreen.swift"))
        XCTAssertTrue(source.contains("var isPrimaryEnabled: Bool = true"))
        XCTAssertTrue(source.contains("var showsLater: Bool = true"))
        XCTAssertTrue(source.contains("enabled: isPrimaryEnabled"))
    }

    func testLinkConsentScreenThreadsIsPrimaryEnabledIntoThePillAndGuardsLater() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/LinkConsentScreen.swift"))
        XCTAssertTrue(source.contains("var isPrimaryEnabled: Bool = true"))
        XCTAssertTrue(source.contains("var showsLater: Bool = true"))
        XCTAssertTrue(source.contains("enabled: isPrimaryEnabled"))
    }

    // MARK: - D13 (UX audit 2026-09-20) — the Later control disappeared instead of disabling
    //
    // `if showsLater { TitheQuietTextButton(...) }` REMOVED the control from its `VStack` while
    // requesting, so the CTA above it (and the notice line above that) jumped up to fill the
    // gap the whole time a request was in flight, then jumped back down. The control now stays
    // in the tree always, `.disabled(!showsLater)` — D12 (landed) makes a disabled
    // `TitheQuietTextButton` visibly dim, so the member still sees the state change, just
    // without anything moving.

    /// *** NAMED MUTANT (D13-link-later-disappears) — put the `if showsLater {` wrapper back
    ///     around any one of the three screens' `TitheQuietTextButton` call: dies here. ***
    func testTheThreeLinkScreensKeepTheLaterControlInTreeAndDisableItInstead() throws {
        for path in [
            "Tithe/Screens/Redesign/LinkChooseScreen.swift",
            "Tithe/Screens/Redesign/LinkCheckingScreen.swift",
            "Tithe/Screens/Redesign/LinkConsentScreen.swift",
        ] {
            let source = Self.codeOnly(try Self.sourceFile(path))
            XCTAssertFalse(source.contains("if showsLater {"),
                           "\(path) must never remove the control from the tree")
            XCTAssertTrue(source.contains("TitheQuietTextButton(title: Copy.secondary, action: secondaryAction)\n                .disabled(!showsLater)"),
                          "\(path) must render the control unconditionally and disable it instead")
        }
    }

    /// `LinkCompleteScreen` never had a Later action: it gains `isPrimaryEnabled` only, no
    /// `showsLater` in code (the doc comment's mention of the word is stripped by `codeOnly`).
    func testLinkCompleteScreenThreadsIsPrimaryEnabledButCarriesNoShowsLater() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/LinkCompleteScreen.swift"))
        XCTAssertTrue(source.contains("var isPrimaryEnabled: Bool = true"))
        XCTAssertTrue(source.contains("enabled: isPrimaryEnabled"))
        XCTAssertFalse(source.contains("showsLater"), "LinkCompleteScreen has no Later action and must not gain showsLater")
    }

    // MARK: - 3 · Defaults keep every fixture-route render pixel-identical
    //
    // Every new parameter defaults to `true` on all four screens: a plain
    // `LinkChooseScreen()`/`LinkCheckingScreen()`/`LinkConsentScreen()`/`LinkCompleteScreen()`
    // (the fixture route, `DebugScreenRouter.swift`) must render exactly as before this fix
    // round.

    func testEveryNewParameterDefaultsToTrue() throws {
        // `LinkChooseScreen` carries an explicit `init`, so its default appears twice (the
        // stored property and the init parameter); the other three rely on the implicit
        // memberwise init, so their default appears once (the stored property only).
        let choose = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/LinkChooseScreen.swift"))
        XCTAssertEqual(Self.occurrences(of: "isPrimaryEnabled: Bool = true", in: choose), 2)
        XCTAssertEqual(Self.occurrences(of: "showsLater: Bool = true", in: choose), 2)

        for path in [
            "Tithe/Screens/Redesign/LinkCheckingScreen.swift",
            "Tithe/Screens/Redesign/LinkConsentScreen.swift",
        ] {
            let source = Self.codeOnly(try Self.sourceFile(path))
            XCTAssertEqual(Self.occurrences(of: "isPrimaryEnabled: Bool = true", in: source), 1, path)
            XCTAssertEqual(Self.occurrences(of: "showsLater: Bool = true", in: source), 1, path)
        }
        let complete = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/LinkCompleteScreen.swift"))
        XCTAssertEqual(Self.occurrences(of: "isPrimaryEnabled: Bool = true", in: complete), 1)
    }

    // MARK: - 4 · RedesignLinkFlowModel exposes isVerifyingDestination

    @MainActor
    func testModelExposesIsVerifyingDestinationFromTheBridge() {
        struct IdleBridge: LinkAccountsBridge {
            var isVerifyingDestination: Bool { false }
            var failureLine: String? { nil }
            func requestLink(purpose: LinkPurpose) async -> LinkOutcome { .exited }
            func recordCommitment() async {}
        }
        struct VerifyingBridge: LinkAccountsBridge {
            var isVerifyingDestination: Bool { true }
            var failureLine: String? { nil }
            func requestLink(purpose: LinkPurpose) async -> LinkOutcome { .exited }
            func recordCommitment() async {}
        }
        let idle = RedesignLinkFlowModel(
            bridge: IdleBridge(),
            initial: LinkFlowState(step: .consent, destination: .savings, sourceAccount: nil, destinationAccount: nil, isRequesting: false),
            saveDestination: { _ in }, setLinked: { _, _ in }, onComplete: {}, onBack: {}
        )
        XCTAssertFalse(idle.isVerifyingDestination)

        let verifying = RedesignLinkFlowModel(
            bridge: VerifyingBridge(),
            initial: LinkFlowState(step: .consent, destination: .savings, sourceAccount: nil, destinationAccount: nil, isRequesting: false),
            saveDestination: { _ in }, setLinked: { _, _ in }, onComplete: {}, onBack: {}
        )
        XCTAssertTrue(verifying.isVerifyingDestination)
    }

    // `testChromeStatesForIdleRequestingAndVerifying` (final review M4) was removed here: it
    // asserted boolean expressions over literal `LinkFlowState` values and reached no production
    // code; the two count pins above it (and the model-level tests in
    // `RedesignLinkFlowModelTests`) are the real proof of the chrome states.
}
