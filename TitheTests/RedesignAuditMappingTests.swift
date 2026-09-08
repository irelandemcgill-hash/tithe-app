import XCTest
@testable import Tithe

/// Part 2 plan 1, Task 3. `RedesignAuditMapping` is the pure translation from the redesign
/// audit's local `@State` (a picked platform set, one verdict per platform, a commitment label
/// set) into the shipped `AuditResult`. See that type's own doc comment for why `wants` and
/// `platformVerdicts` must be ordered/keyed the way these tests pin.
final class RedesignAuditMappingTests: XCTestCase {
    func test_verdictsLandInPlatformVerdictsAndPlatformsAreKept() {
        let r = RedesignAuditMapping.result(platforms: ["Instagram", "TikTok"],
                                            ratings: ["Instagram": .notWorthIt, "TikTok": .notSure],
                                            commitments: ["mornings"], now: Date(timeIntervalSince1970: 0))
        XCTAssertEqual(r.selectedPlatforms, ["Instagram", "TikTok"])
        XCTAssertEqual(r.platformVerdicts, ["Instagram": "notWorthIt", "TikTok": "notSure"])
        XCTAssertEqual(r.commitments, ["mornings"])
        XCTAssertEqual(r.ratings, [:], "the redesign has no per-question integer ratings; the legacy field stays empty")
        XCTAssertEqual(r.completedAt, Date(timeIntervalSince1970: 0))
        XCTAssertTrue(r.isRestorable)
    }

    func test_roundTripsThroughTheStoreCodec() throws {
        let r = RedesignAuditMapping.result(platforms: ["X"], ratings: ["X": .worthIt], commitments: [], now: Date(timeIntervalSince1970: 1))
        let data = try JSONEncoder().encode(r); let back = try JSONDecoder().decode(AuditResult.self, from: data)
        XCTAssertEqual(back, r)
    }

    // Ruling R5: `wants` is the commitment labels in `AuditCommitmentOption.allCases`
    // canonical order, never tap/insertion (`Set`) order — `AuditResult.wants`'s own doc
    // comment requires this, and `AuditFlowView.notedEchoLine(for:)` relies on it.
    func test_wantsIsCanonicallyOrderedNotSetOrder() {
        let r = RedesignAuditMapping.result(platforms: [], ratings: [:],
                                            commitments: ["Time with people", "My mornings"],
                                            now: Date(timeIntervalSince1970: 0))
        XCTAssertEqual(r.wants, ["My mornings", "Time with people"])
    }

    // A commitment label matching no `AuditCommitmentOption` case (should never happen from the
    // real UI, which only emits option labels, but the mapping must still be total) is appended,
    // sorted, after the canonically-ordered matches — Ruling R5.
    func test_wantsAppendsUnmatchedLabelsSorted() {
        XCTAssertEqual(RedesignAuditMapping.wants(for: ["mornings"]), ["mornings"])
        XCTAssertEqual(RedesignAuditMapping.wants(for: ["My mornings", "zzz", "aaa"]), ["My mornings", "aaa", "zzz"])
    }

    // Ruling R9: the platforms handed to `AuditRatingsScreen(platforms:)` are ordered by
    // `RedesignAuditPlatform.allCases`, never `.sorted()`.
    func test_orderedPlatformsUsesCanonicalCaseOrderNotAlphabetical() {
        XCTAssertEqual(RedesignAuditMapping.orderedPlatforms(["Reddit", "Instagram", "YouTube"]),
                       ["Instagram", "YouTube", "Reddit"])
    }

    func test_orderedPlatformsAppendsUnmatchedLabelsSorted() {
        XCTAssertEqual(RedesignAuditMapping.orderedPlatforms(["Reddit", "zzz", "aaa"]),
                       ["Reddit", "aaa", "zzz"])
    }

    // MARK: - Functional-check substitute (Task 3, Step 5)
    //
    // The brief's Step 5 asks for a simulator-driven functional check: walk `RedesignAuditFlow`
    // intro → platforms (pick two) → ratings → commitments → noted → primary, then read the
    // saved `AuditResult` back from the App Group suite. That walk requires tapping
    // `TithePillButton` CTAs (Begin/Continue) on the simulator — confirmed, this session, NOT
    // drivable on this machine: synthetic taps via `mcp__Claude_Code_iOS_Simulator__control`
    // register correctly on text buttons ("Skip the audit") and the icon back button (verified —
    // both navigated), but never on a `TithePillButton` (four attempts across two screens,
    // `auditIntro`'s "Begin" and `theDeal`'s "Continue", coordinates cross-checked against the
    // working back-button tap at the same scale). `TithePillButton`'s own
    // `.simultaneousGesture(DragGesture(minimumDistance: 0))` press-state gesture is the likely
    // cause — no `idb`/`cliclick` installed on this machine for a different injection path, and
    // `xcrun simctl` has no tap primitive at all. Per the task's own sanctioned fallback: this
    // test proves the save path the manual walk would have exercised — `RedesignAuditMapping`'s
    // output through the REAL `AuditResultStore` (an isolated App Group suite, never the
    // device's real one), reading back `selectedPlatforms` (the two picks) and
    // `platformVerdicts` (the two verdicts) exactly as the walk would have inspected them.
    func test_theFlowsResultRoundTripsThroughTheRealStoreWithTwoPlatformsAndTwoVerdicts() {
        let store = AuditResultStore(defaults: UserDefaults(suiteName: "test-\(UUID())")!)
        let result = RedesignAuditMapping.result(platforms: ["Instagram", "TikTok"],
                                                 ratings: ["Instagram": .notWorthIt, "TikTok": .worthIt],
                                                 commitments: ["My mornings"],
                                                 now: Date(timeIntervalSince1970: 100))
        store.save(result)
        let loaded = store.load()
        XCTAssertEqual(loaded?.selectedPlatforms, ["Instagram", "TikTok"])
        XCTAssertEqual(loaded?.platformVerdicts, ["Instagram": "notWorthIt", "TikTok": "worthIt"])
        XCTAssertEqual(loaded?.wants, ["My mornings"])
        XCTAssertTrue(loaded?.isRestorable ?? false)
    }
}
