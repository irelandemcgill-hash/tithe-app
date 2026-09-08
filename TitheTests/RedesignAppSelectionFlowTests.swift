import XCTest
import FamilyControls
@testable import Tithe

final class RedesignAppSelectionFlowTests: XCTestCase {
    func test_emptySelectionIsTheChooseState() {
        XCTAssertEqual(RedesignAppSelectionFlow.state(for: FamilyActivitySelection(includeEntireCategory: true)), .choose)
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

    /// Deviation from the brief's literal assertion, disclosed in the task report: the app
    /// boots in full to host this test target, and `SettingsView`'s `@AppStorage("tithe.notif.*"
    /// /* etc */)` default values register into `UserDefaults`'s process-wide REGISTRATION
    /// domain (`UserDefaults.register(defaults:)`), which — unlike actual writes, confirmed
    /// isolated by a throwaway probe during development — is visible from every
    /// `UserDefaults(suiteName:)` instance in the process, including a brand-new unentitled
    /// suite, before `persist` ever runs. Diffing the suite's "tithe."-prefixed keys before and
    /// after `persist` cancels that pre-existing, unrelated noise while still asserting exactly
    /// what the brief's test intends: `persist` writes ONLY `AppGroup.Keys.blockedAppsData`,
    /// nothing else. This still fails exactly when mutant (b) (Step 5) writes under the wrong
    /// key string.
    func test_persistsUnderTheShippedKeyOnly() {
        let suite = UserDefaults(suiteName: "RedesignAppSelectionFlowTests-\(UUID().uuidString)")!
        let beforeKeys = Set(suite.dictionaryRepresentation().keys.filter { $0.hasPrefix("tithe.") })
        RedesignAppSelectionFlow.persist(FamilyActivitySelection(includeEntireCategory: true), into: suite)
        XCTAssertNotNil(suite.data(forKey: AppGroup.Keys.blockedAppsData))
        let afterKeys = Set(suite.dictionaryRepresentation().keys.filter { $0.hasPrefix("tithe.") })
        XCTAssertEqual(afterKeys.subtracting(beforeKeys), [AppGroup.Keys.blockedAppsData])
    }
}
