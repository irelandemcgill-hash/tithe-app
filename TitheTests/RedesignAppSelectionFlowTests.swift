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

    /// Ruling P6 (2026-09-08 final-review wave, I2): the shipped simulator-only escape hatch
    /// (`Screen8_AppSelection.swift:36-48`'s own pattern) must stay narrowly fenced — a source
    /// pin, not a runtime test, because a simulator never actually exercises the `#else` branch
    /// (there is none; the whole hatch is absent from device builds by construction, so the only
    /// way to prove it is device-inert is to prove it never left the fence). Named mutant target:
    /// moving the `.onChange(of: isPickerPresented)` hatch (or just its `onComplete()` call)
    /// outside `#if targetEnvironment(simulator)` / `#endif` must fail this pin.
    func test_simulatorEscapeHatchStaysInsideTheSimulatorFence() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift")
        guard let fenceStart = source.range(of: "#if targetEnvironment(simulator)"),
              let fenceEnd = source.range(of: "#endif", range: fenceStart.upperBound..<source.endIndex) else {
            XCTFail("could not locate the #if targetEnvironment(simulator) / #endif fence in RedesignAppSelectionFlow.swift")
            return
        }
        let fenced = source[fenceStart.upperBound..<fenceEnd.lowerBound]
        XCTAssertTrue(fenced.contains(".onChange(of: isPickerPresented)"),
                       "the simulator-only picker-dismiss hatch must live inside the #if targetEnvironment(simulator) fence")
        XCTAssertTrue(fenced.contains("onComplete()"),
                       "the hatch's onComplete() call must live inside the #if targetEnvironment(simulator) fence")
        XCTAssertEqual(source.components(separatedBy: ".onChange(of: isPickerPresented)").count - 1, 1,
                        "exactly one .onChange(of: isPickerPresented) hatch is expected in this file, and it must be the fenced one")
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

    /// Source pin discovered running this task's own named mutant (2026-09-08 final-review
    /// wave, I1): "make `upgradedToEntireCategory` always rebuild" was supposed to fail
    /// `test_upgradeIsIdentityWhenAlreadyTrue` above, but it did not — `FamilyActivitySelection`
    /// has structural `Equatable`, and rebuilding from an already-true, empty-token input
    /// produces a value structurally equal to the original, so the runtime assertion cannot
    /// tell "returned the same instance" from "built an equal one anyway" (the same "tokens
    /// cannot be minted in a test" limitation `test_setStateUsesTheShippedShieldPredicate`
    /// already documents for a different function). Closed with a source pin instead of a
    /// stronger runtime assertion, since none is possible here.
    func test_upgradeIsIdentityGuardIsPresentInSource() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift")
        XCTAssertTrue(source.contains("guard !s.includeEntireCategory else { return s }"),
                      "upgradedToEntireCategory must early-return the SAME instance when includeEntireCategory is already true")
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
    /// Hunt #23 (2026-09-20). `onChange(of: selection)` persisted only when the new selection had
    /// something to shield (`RedesignAppSelectionFlow.swift:38-40`), so deselecting everything left
    /// the OLD selection on file: the screen said "choose" while a session still shielded
    /// yesterday's apps. An empty selection is a decision and is persisted.
    ///
    /// Tokens cannot be minted in a test process (see `test_setStateUsesTheShippedShieldPredicate`
    /// above), so "a real non-empty selection gets overwritten by an empty one" is a source pin —
    /// the behavioural half proves the empty case round-trips honestly through `persist`/`load`
    /// and reads as nothing-to-shield, once the source proves it is no longer discarded.
    /// *** NAMED MUTANT (empty-selection-discarded) — restore the `if Self.state(for: new) !=
    ///     .choose` guard around `Self.persist(new, into: defaults)`: dies on the source
    ///     assertion below. ***
    @MainActor
    func test_anEmptySelectionIsPersistedLikeAnyOther() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift")
        guard let onChangeRange = source.range(of: ".onChange(of: selection) { _, new in"),
              let bodyEnd = source.range(of: "\n        }", range: onChangeRange.upperBound..<source.endIndex) else {
            XCTFail("could not locate the selection onChange body in RedesignAppSelectionFlow.swift")
            return
        }
        let body = source[onChangeRange.upperBound..<bodyEnd.lowerBound]
        XCTAssertTrue(body.contains("Self.persist(new, into: defaults)"), "the onChange must still persist")
        XCTAssertFalse(body.contains("!= .choose"),
                        "an empty selection (state == .choose) is a decision too and must be persisted, not discarded")

        let defaults = UserDefaults(suiteName: "test.\(#function)")!
        defaults.removePersistentDomain(forName: "test.\(#function)")
        RedesignAppSelectionFlow.persist(FamilyActivitySelection(includeEntireCategory: true), into: defaults)
        let back = RedesignAppSelectionFlow.load(from: defaults)
        XCTAssertFalse(BlockedApps.hasSomethingToShield(back ?? FamilyActivitySelection()),
                       "the empty selection the member just made is what is on file")
    }

    func test_persistsUnderTheShippedKeyOnly() {
        let suite = UserDefaults(suiteName: "RedesignAppSelectionFlowTests-\(UUID().uuidString)")!
        RedesignAppSelectionFlow.persist(FamilyActivitySelection(includeEntireCategory: true), into: suite)
        XCTAssertEqual(
            suite.dictionaryRepresentation().keys.filter { $0.hasPrefix("tithe.session.") }.sorted(),
            [AppGroup.Keys.blockedAppsData]
        )
    }
}
