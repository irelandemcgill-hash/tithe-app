import XCTest
import FamilyControls
@testable import Tithe

final class RedesignAppSelectionFlowTests: XCTestCase {
    func test_emptySelectionIsTheChooseState() {
        XCTAssertEqual(RedesignAppSelectionFlow.state(for: FamilyActivitySelection(includeEntireCategory: true)), .choose)
    }

    /// Ruling P4 (fix round 1, review Important 1): tokens cannot be minted in a test, so the
    /// `.set` branch of `state(for:)` cannot be driven directly. This pins the source text
    /// instead — same source-scan convention `HomeIdleScreenPinTests`/`DebugScreenRouterPinTests`
    /// use. `state(for:)` must call the shipped predicate `BlockedApps.hasSomethingToShield(`
    /// (the one definition of "is there something to shield?" also used by
    /// `SessionService.startSession` and `SessionSetupView.hasApps`, `BlockedApps.swift:45-56`)
    /// and must NOT reference `webDomainTokens` inside `state(for:)`'s body — a web-only
    /// selection is not shielded by `ShieldEnforcementService.applyShields`, so counting web
    /// domains there would report `.set` for a selection that shields nothing.
    func test_setStateUsesTheShippedShieldPredicate() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift")
        XCTAssertTrue(source.contains("BlockedApps.hasSomethingToShield("),
                       "state(for:) must key .set off BlockedApps.hasSomethingToShield, not a local token count")
        guard let stateRange = source.range(of: "static func state(for s: FamilyActivitySelection) -> AppSelectionScreenState {"),
              let bodyEnd = source.range(of: "\n    }", range: stateRange.upperBound..<source.endIndex) else {
            XCTFail("could not locate state(for:) body in RedesignAppSelectionFlow.swift")
            return
        }
        let body = source[stateRange.upperBound..<bodyEnd.lowerBound]
        XCTAssertFalse(body.contains("webDomainTokens"),
                        "state(for:) must not count webDomainTokens; web domains are not shielded by applyShields")
    }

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

    func test_upgradeSetsIncludeEntireCategoryAndKeepsTokens() {
        // Tokens cannot be minted in a test; empty sets prove the flag flips and the sets are copied.
        let old = FamilyActivitySelection(includeEntireCategory: false)
        let new = RedesignAppSelectionFlow.upgradedToEntireCategory(old)
        XCTAssertTrue(new.includeEntireCategory)
        XCTAssertEqual(new.applicationTokens, old.applicationTokens)
        XCTAssertEqual(new.categoryTokens, old.categoryTokens)
        XCTAssertEqual(new.webDomainTokens, old.webDomainTokens)
    }

    func test_upgradeIsIdentityWhenAlreadyTrue() {
        let s = FamilyActivitySelection(includeEntireCategory: true)
        XCTAssertEqual(RedesignAppSelectionFlow.upgradedToEntireCategory(s), s)
    }

    func test_encodeRoundTripsThroughTheShippedCodecAndKeepsTheFlag() throws {
        let s = FamilyActivitySelection(includeEntireCategory: true)
        let data = try XCTUnwrap(RedesignAppSelectionFlow.encode(s))
        let back = try JSONDecoder().decode(FamilyActivitySelection.self, from: data)
        XCTAssertEqual(back, s)
        XCTAssertTrue(back.includeEntireCategory)
    }

    /// Ruling P5 (fix round 1, review Important 2): the prior diff-based assertion
    /// (`afterKeys.subtracting(beforeKeys) == [blockedAppsData]`) would not catch a mutant that
    /// wrote an ADDITIONAL key into one already present in the registration domain (e.g. a wrong
    /// `persist` that also touches `"tithe.session.isActive"`, already registered elsewhere) —
    /// a same-key overwrite leaves nothing in the before/after diff. Root cause of the original
    /// literal assertion's flakiness (still true, still why a plain equality against the suite's
    /// full `dictionaryRepresentation()` fails): the app boots in full to host this test target,
    /// and several `@AppStorage("tithe.notif.*"/"tithe.haptics.*"/"tithe.audio.*")` default
    /// values register into `UserDefaults`'s process-wide REGISTRATION domain, visible from
    /// every `UserDefaults(suiteName:)` instance including a brand-new suite. None of those
    /// registered keys use the `"tithe.session."` prefix (verified: `grep -rn '@AppStorage.*
    /// tithe\.session\.' Tithe/` — no matches), and `AppGroup.Keys.blockedAppsData` is the only
    /// `"tithe.session."`-prefixed key this test ever touches, so filtering to that prefix and
    /// asserting exact equality is both noise-free and strictly stronger than the diff form: it
    /// catches a mutant that persists under a wrong-but-already-registered key too.
    func test_persistsUnderTheShippedKeyOnly() {
        let suite = UserDefaults(suiteName: "RedesignAppSelectionFlowTests-\(UUID().uuidString)")!
        RedesignAppSelectionFlow.persist(FamilyActivitySelection(includeEntireCategory: true), into: suite)
        XCTAssertEqual(
            suite.dictionaryRepresentation().keys.filter { $0.hasPrefix("tithe.session.") }.sorted(),
            [AppGroup.Keys.blockedAppsData]
        )
    }
}
