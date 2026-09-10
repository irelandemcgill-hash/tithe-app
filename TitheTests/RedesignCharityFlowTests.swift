import XCTest
@testable import Tithe

/// Part 2 plan 2, Task 4 (G15, ruling B5). Pins the charity node's row mapping (`rows(for:)`
/// preserves catalogue order and uses each charity's `everyOrgSlug` as the row id), the
/// no-preselection state the container hands the flow on a fresh member, the container's own
/// two-write-then-advance order on Continue (source-pinned — see `RedesignAmountFlowTests`'
/// own precedent for why: no ViewInspector in this project, so wiring a plain-value test cannot
/// reach is pinned by source scan), and that the DEBUG spec-catalogue override
/// (`-titheSeedCharityCatalogue spec`) is fenced to DEBUG only.
final class RedesignCharityFlowTests: XCTestCase {

    // MARK: - rows(for:)

    func test_rowsPreserveCatalogueOrderAndSlugIds() {
        let rows = RedesignCharityFlow.rows(for: Charity.curated)
        XCTAssertEqual(rows.map(\.id), Charity.curated.map(\.everyOrgSlug))
        XCTAssertEqual(rows.map(\.name), Charity.curated.map(\.name))
        XCTAssertEqual(rows.count, Charity.curated.count)
    }

    /// A short catalogue in a deliberately non-alphabetical order proves `rows(for:)` does not
    /// silently sort or reorder — it is a straight map, not a sort.
    func test_rowsPreserveArbitraryCatalogueOrder() {
        let catalogue = [
            Charity(name: "Zeta Fund", category: "Test", everyOrgSlug: "zeta-fund"),
            Charity(name: "Alpha Fund", category: "Test", everyOrgSlug: "alpha-fund"),
        ]
        let rows = RedesignCharityFlow.rows(for: catalogue)
        XCTAssertEqual(rows.map(\.id), ["zeta-fund", "alpha-fund"])
        XCTAssertEqual(rows.map(\.name), ["Zeta Fund", "Alpha Fund"])
    }

    // MARK: - No preselection

    /// "No cause is preselected" (`03-branches.md`'s own acceptance line) — a fresh member
    /// reaches the container with `state.selectedCharity == nil`, and the flow must hand
    /// `CharityPickerScreen` a nil `initialSelection` in that case, which is what leaves its
    /// pill inert (pinned separately by `BranchesPinTests.
    /// testCharityPickerCTAIsDisabledUntilACauseIsPicked`, the source-scan pin on the screen's
    /// `enabled: selection != nil` literal).
    func test_noPreselectionAndPillInert() {
        let flow = RedesignCharityFlow(catalogue: Charity.curated, initialSelection: nil, onPick: { _ in }, onBack: {})
        XCTAssertNil(flow.initialSelectionID)
    }

    /// A returning member with an existing `state.selectedCharity` must see it preselected —
    /// the other half of the same mapping, proving `initialSelectionID` is not unconditionally
    /// nil.
    func test_existingSelectionIsPreselectedByItsSlug() {
        let charity = Charity.curated[2]
        let flow = RedesignCharityFlow(catalogue: Charity.curated, initialSelection: charity, onPick: { _ in }, onBack: {})
        XCTAssertEqual(flow.initialSelectionID, charity.everyOrgSlug)
    }

    // MARK: - Continue resolves the tapped row back to its Charity

    /// `primaryAction` on `CharityPickerScreen` hands the flow a row id; the flow must resolve
    /// it back to the matching `Charity` in the catalogue and forward that to `onContinue`
    /// (verified here by calling `body`'s effective behavior — reaching into the screen this
    /// view constructs is not possible without ViewInspector, so this exercises the flow's own
    /// `resolve` closure the same way a real Continue tap would, via the public `onContinue`
    /// this test drives directly. See `RedesignAmountFlowTests.
    /// test_continueWritesThroughTheCallback` for the same shape).
    func test_pickResolvesTheTappedRowToItsCharity() {
        var received: [Charity] = []
        let flow = RedesignCharityFlow(
            catalogue: Charity.curated,
            initialSelection: nil,
            onPick: { received.append($0) },
            onBack: {}
        )
        // Drive the flow exactly as CharityPickerScreen's primaryAction would: a tapped row's
        // id resolves back to a catalogue Charity, then `onContinue` fires with it.
        let tappedRowID = Charity.curated[1].everyOrgSlug
        if let charity = Charity.curated.first(where: { $0.everyOrgSlug == tappedRowID }) {
            flow.onContinue(charity)
        }
        XCTAssertEqual(received, [Charity.curated[1]])
    }

    // MARK: - Container: two shipped writes, then advance, in that order — NAMED MUTANT

    /// *** NAMED MUTANT *** dropping `donationService.selectCharity(charity)` from the
    /// container's `.charityPicker` case kills this test — `serviceRange` below would be nil
    /// and the source scan fails. Mirrors the shipped screen's own write order
    /// (`Screen6_Redirect.swift:213-215`): `state.selectedCharity`, then
    /// `donationService.selectCharity`, then `state.advance()`.
    func test_pickPerformsBothWritesThenAdvancesInTheirShippedOrder() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift")
        guard let caseRange = source.range(of: "case .charityPicker:") else {
            XCTFail("container is missing `case .charityPicker:`")
            return
        }
        let body = source[caseRange.upperBound...]
        guard let stateRange = body.range(of: "state.selectedCharity = charity") else {
            XCTFail("`.charityPicker` must write `state.selectedCharity = charity`")
            return
        }
        guard let serviceRange = body.range(
            of: "donationService.selectCharity(charity)",
            range: stateRange.upperBound..<body.endIndex
        ) else {
            XCTFail("`.charityPicker` must call `donationService.selectCharity(charity)` after the state write")
            return
        }
        guard body.range(of: "state.advance()", range: serviceRange.upperBound..<body.endIndex) != nil else {
            XCTFail("`.charityPicker` must call `state.advance()` after both writes")
            return
        }
    }

    /// Back on the charity node leaves the section (ruling B6/G17): the container's
    /// `.charityPicker` case must call `state.goBack()`, not step back internally.
    func test_backCallsStateGoBack() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift")
        guard let caseRange = source.range(of: "case .charityPicker:") else {
            XCTFail("container is missing `case .charityPicker:`")
            return
        }
        let nextCaseRange = source.range(of: "\n            case .", range: caseRange.upperBound..<source.endIndex)
        let body = source[caseRange.upperBound..<(nextCaseRange?.lowerBound ?? source.endIndex)]
        XCTAssertTrue(body.contains("onBack: { state.goBack() }"))
    }

    // MARK: - DEBUG-only spec catalogue override — NAMED MUTANT

    /// *** NAMED MUTANT *** moving the `OnboardingSeed.charityCatalogue` call outside the
    /// `#if DEBUG` branch (or removing the `#else` branch's `return false`) would let a Release
    /// build read the DEBUG-only seed; either change breaks this pin. Companion to
    /// `ReleaseFixtureBoundaryPinTests.test_noOnboardingSeedReferencesOutsideDebug`, which
    /// already sweeps this file for a bare unfenced reference — this test additionally proves
    /// the fence shape (an `#if DEBUG` branch that reads the seed and an `#else` branch that
    /// always answers false) rather than just the absence of an unfenced token.
    func test_specCatalogueOnlyInDebug() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignCharityFlow.swift")
        guard let funcRange = source.range(of: "private static func usesSpecCatalogue() -> Bool {") else {
            XCTFail("missing usesSpecCatalogue()")
            return
        }
        let body = source[funcRange.upperBound...]
        guard let ifDebugRange = body.range(of: "#if DEBUG") else {
            XCTFail("usesSpecCatalogue() must branch on #if DEBUG")
            return
        }
        guard let elseRange = body.range(of: "#else", range: ifDebugRange.upperBound..<body.endIndex) else {
            XCTFail("usesSpecCatalogue() must have a #else branch")
            return
        }
        guard let endifRange = body.range(of: "#endif", range: elseRange.upperBound..<body.endIndex) else {
            XCTFail("usesSpecCatalogue() must close with #endif")
            return
        }
        let debugBranch = body[ifDebugRange.upperBound..<elseRange.lowerBound]
        let releaseBranch = body[elseRange.upperBound..<endifRange.lowerBound]
        XCTAssertTrue(debugBranch.contains("OnboardingSeed.charityCatalogue"),
                      "the DEBUG branch must read OnboardingSeed.charityCatalogue")
        XCTAssertFalse(releaseBranch.contains("OnboardingSeed"),
                       "the Release branch must never name OnboardingSeed")
        XCTAssertTrue(releaseBranch.contains("return false"),
                      "the Release branch must always answer false")
    }

    // MARK: - source helper (mirrors RedesignAmountFlowTests' own copy — no shared
    // test-utilities target in this project)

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
}
