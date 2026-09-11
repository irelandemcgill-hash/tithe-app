import XCTest
@testable import Tithe

// MARK: - LinkAccountsPolicyTests
//
// Part 2 plan 2, Task 6 v2 (staged proposal on `proposal/link-accounts-live-bridge`; money-path
// HARD GATE). Founder ruling 2026-09-11: savings-only at V1. Covers `LinkAccountsPolicy` itself
// (a real behavioral pin: `brokerageEnabled` is a compile-time constant, so this is what a
// runtime assertion over it looks like) plus three source-scan pins proving the three call
// sites that must read the policy actually do, in the shape that keeps every DEBUG-seeded and
// fixture-route render byte-identical to its reference capture.
final class LinkAccountsPolicyTests: XCTestCase {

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

    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }

    // MARK: - 1 · The policy itself (NAMED MUTANT (y))
    //
    // Flipping `LinkAccountsPolicy.brokerageEnabled` to `true` flips both computed lists to
    // every case, failing every assertion below: that is mutant (y).

    func test_destinationsAndShippedDestinationsAreSavingsOnlyWhileBrokerageDisabled() {
        XCTAssertFalse(LinkAccountsPolicy.brokerageEnabled,
                        "V1 ships savings-only (founder ruling 2026-09-11); flipping this is a founder decision")
        XCTAssertEqual(LinkAccountsPolicy.destinations, [.savings])
        XCTAssertEqual(LinkAccountsPolicy.shippedDestinations, [.savings])
    }

    /// The policy narrows the FULL case lists, never invents its own, so a case added to
    /// either enum later is still reachable once `brokerageEnabled` flips, with no second edit
    /// to this type required.
    func test_destinationsAndShippedDestinationsWouldBeEveryCaseIfBrokerageWereEnabled() {
        // Dated correction (M4b, 2026-09-11): this pins the two enums' `allCases`, not the
        // ternary's untaken arm; `brokerageEnabled` is a compile-time constant, so this test
        // cannot flip it at runtime to actually exercise that branch. What it does prove: if
        // `brokerageEnabled` were flipped, `destinations`/`shippedDestinations` would return
        // exactly these two lists, since both are defined as `brokerageEnabled ? allCases : ...`.
        XCTAssertEqual(RedesignLinkDestination.allCases, [.savings, .investments])
        XCTAssertEqual(DestinationType.allCases, [.savings, .investments])
    }

    // MARK: - 2 · LinkChooseScreen's own default stays the FULL case list (source pin)
    //
    // The fixture route and the DEBUG-seeded route both rely on `LinkChooseScreen()`'s implicit
    // default rendering every case: narrowing this default to the policy would silently change
    // those two routes' captures, not just the live route's.

    func test_linkChooseScreenDefaultOptionsIsAllCasesNotThePolicy() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/LinkChooseScreen.swift"))
        XCTAssertTrue(source.contains("var options: [RedesignLinkDestination] = RedesignLinkDestination.allCases"))
        XCTAssertTrue(source.contains("options: [RedesignLinkDestination] = RedesignLinkDestination.allCases"),
                      "the init parameter must carry the same allCases default as the stored property")
        XCTAssertFalse(source.contains("options: [RedesignLinkDestination] = LinkAccountsPolicy"),
                       "LinkChooseScreen's OWN default must stay allCases; only the live bridge route may narrow it")
    }

    // MARK: - 3 · The live bridge route passes the policy list (source pin)
    //
    // Dated correction, Task 6 fix round 2 (review I1, 2026-09-11): the narrowing expression
    // moved from the `.choose` case's `options:` argument into the `chooseOptions` computed
    // property so `chooseInitialSelection` (the I1 clamp) can share it; this pin now reads
    // `chooseOptions`'s body instead of the old inline ternary at the call site.

    func test_redesignLinkFlowPassesPolicyDestinationsOnTheLiveRoute() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift"))
        XCTAssertTrue(source.contains("liveBridge != nil ? LinkAccountsPolicy.destinations : RedesignLinkDestination.allCases"),
                      "chooseOptions must narrow to the policy only when a live bridge is attached, "
                      + "so the DEBUG-seeded route (liveBridge always nil) keeps rendering every case")
        XCTAssertTrue(source.contains("options: chooseOptions"),
                      "the .choose case must pass the shared chooseOptions, not a duplicated inline expression")
    }

    // MARK: - 4 · Screen9B renders the Investments card only under the policy (source pin)

    func test_screen9BGatesTheInvestmentsCardOnThePolicy() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Screen9B_LinkAccounts.swift"))
        XCTAssertTrue(source.contains("if LinkAccountsPolicy.shippedDestinations.contains(.investments) || state.destinationType == .investments {"),
                      "the Investments card must be gated on the policy, with the already-selected-member "
                      + "escape hatch so nobody is stranded on a card that vanished under them")
    }
}
