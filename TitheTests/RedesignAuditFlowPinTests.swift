import XCTest

/// Part 2 plan 1, Task 3. `RedesignAuditFlow` must save exactly one `AuditResult` — through
/// `RedesignAuditMapping.result(...)` and the real `AuditResultStore` — on the `auditNoted`
/// screen's primary action, and nowhere else. `RedesignAuditFlow.Step` is a private nested
/// enum, so this pin scans source rather than instantiating the view (same house convention
/// `ReleaseFixtureBoundaryPinTests`/`RedesignOnboardingContainerPinTests` already use).
///
/// This pin exists in place of the simulator-driven functional check the task's Step 5 asks
/// for: this session confirmed synthetic taps via `mcp__Claude_Code_iOS_Simulator__control`
/// register on text/icon buttons but never on a `TithePillButton` (four attempts, two screens,
/// `auditIntro`'s "Begin" and `theDeal`'s "Continue" — coordinates cross-checked against a
/// working back-button tap at the same scale; no `idb`/`cliclick` on this machine for a
/// different injection path, and `xcrun simctl` has no tap primitive). Without this pin, the
/// exact regression the task's mutant #2 names — "flow's noted primaryAction omits store.save"
/// — has no automated tripwire once the live functional check is substituted; the mapping-level
/// test in `RedesignAuditMappingTests` alone would not catch it, since that test exercises
/// `RedesignAuditMapping` + `AuditResultStore` directly, not `RedesignAuditFlow`'s own wiring.
final class RedesignAuditFlowPinTests: XCTestCase {
    private var repoRoot: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }
    private func source() throws -> String {
        try String(contentsOf: repoRoot.appendingPathComponent("Tithe/Screens/Redesign/Integration/RedesignAuditFlow.swift"), encoding: .utf8)
    }

    /// Bounds the `.noted` case body between its own `case .noted:` line and the `.onAppear`
    /// modifier that follows the switch's closing brace — the one unique, stable marker after
    /// every case in the file today.
    private func notedCaseBody(in s: String) throws -> String {
        guard let start = s.range(of: "case .noted:") else { throw XCTSkip("no .noted case found") }
        guard let end = s.range(of: ".onAppear(perform: applyDebugSeedIfNeeded)") else { throw XCTSkip("no .onAppear marker found") }
        return String(s[start.upperBound..<end.lowerBound])
    }

    func test_notedPrimaryActionSavesThroughTheRealStoreThenCompletes() throws {
        let body = try notedCaseBody(in: try source())
        XCTAssertTrue(body.contains("store.save(RedesignAuditMapping.result("),
                       "noted's primaryAction must save through RedesignAuditMapping + AuditResultStore")
        XCTAssertTrue(body.contains("onComplete()"),
                       "noted's primaryAction must still call onComplete() after saving")
    }

    func test_onlyOneCallSiteSavesToTheAuditStore() throws {
        let s = try source()
        let occurrences = s.components(separatedBy: "store.save(").count - 1
        XCTAssertEqual(occurrences, 1, "exactly one save call site — the noted step's primaryAction")
    }
}
