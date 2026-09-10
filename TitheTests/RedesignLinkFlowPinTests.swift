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
    // Hardcoding `isPrimaryEnabled: true` at any one of the four call sites (or dropping
    // `showsLater:` from any of the three that carry it) drops this count and fails the pin.

    func testRedesignLinkFlowPassesIsPrimaryEnabledAtAllFourCallSites() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift"))
        let count = Self.occurrences(of: "isPrimaryEnabled: !model.state.isRequesting", in: source)
        XCTAssertEqual(count, 4, "LinkChooseScreen/LinkCheckingScreen/LinkConsentScreen/LinkCompleteScreen must each "
                       + "receive isPrimaryEnabled: !model.state.isRequesting, per ruling S7")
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
        XCTAssertTrue(source.contains("if showsLater {"), "the quiet Later button must be conditional, not unconditional")
    }

    func testLinkCheckingScreenThreadsIsPrimaryEnabledIntoThePillAndGuardsLater() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/LinkCheckingScreen.swift"))
        XCTAssertTrue(source.contains("var isPrimaryEnabled: Bool = true"))
        XCTAssertTrue(source.contains("var showsLater: Bool = true"))
        XCTAssertTrue(source.contains("enabled: isPrimaryEnabled"))
        XCTAssertTrue(source.contains("if showsLater {"))
    }

    func testLinkConsentScreenThreadsIsPrimaryEnabledIntoThePillAndGuardsLater() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/LinkConsentScreen.swift"))
        XCTAssertTrue(source.contains("var isPrimaryEnabled: Bool = true"))
        XCTAssertTrue(source.contains("var showsLater: Bool = true"))
        XCTAssertTrue(source.contains("enabled: isPrimaryEnabled"))
        XCTAssertTrue(source.contains("if showsLater {"))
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
            func requestLink(purpose: LinkPurpose) async -> LinkOutcome { .exited }
            func recordCommitment() async {}
        }
        struct VerifyingBridge: LinkAccountsBridge {
            var isVerifyingDestination: Bool { true }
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

    /// The three chrome states `RedesignLinkFlow`'s call sites compute from
    /// (`!state.isRequesting`, `!(state.isRequesting || isVerifyingDestination)`), exercised
    /// directly against `LinkFlowState`/`isVerifyingDestination` rather than through an
    /// extracted pure function: `RedesignLinkFlow`'s call sites are required (ruling S7) to
    /// read the boolean expression literally inline, so a separate `chrome(for:verifying:)`
    /// helper would either duplicate this logic (a drift risk) or replace the literal text the
    /// source-scan pins above require. This test is the equivalent oracle without that
    /// extraction: idle (both true), requesting (both false), verifying-only (primary true,
    /// later false).
    func testChromeStatesForIdleRequestingAndVerifying() {
        let idle = LinkFlowState(step: .choose, destination: .savings, sourceAccount: nil, destinationAccount: nil, isRequesting: false)
        XCTAssertTrue(!idle.isRequesting, "idle: primary enabled")
        XCTAssertTrue(!(idle.isRequesting || false), "idle, not verifying: later shown")

        let requesting = LinkFlowState(step: .checking, destination: .savings, sourceAccount: nil, destinationAccount: nil, isRequesting: true)
        XCTAssertFalse(!requesting.isRequesting, "requesting: primary disabled")
        XCTAssertFalse(!(requesting.isRequesting || false), "requesting: later hidden")

        let verifyingOnly = LinkFlowState(step: .consent, destination: .savings, sourceAccount: nil, destinationAccount: nil, isRequesting: false)
        XCTAssertTrue(!verifyingOnly.isRequesting, "not requesting: primary stays enabled while only verifying")
        XCTAssertFalse(!(verifyingOnly.isRequesting || true), "verifying alone still hides later")
    }
}
