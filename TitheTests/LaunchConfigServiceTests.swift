import XCTest
@testable import Tithe

/// The kill-switch mirror's pure seams. The governing rule under test:
/// only an EXPLICIT `savingsEnabled: false` darkens the savings path —
/// absence, malformed payloads, and cold caches all mean enabled, so
/// adopting the switch changes nothing until it is deliberately thrown.
final class LaunchConfigServiceTests: XCTestCase {

    private var scratchDefaults: UserDefaults!
    private let scratchSuite = "test.launchConfig.scratch"

    override func setUp() {
        super.setUp()
        scratchDefaults = UserDefaults(suiteName: scratchSuite)
        scratchDefaults.removePersistentDomain(forName: scratchSuite)
    }

    override func tearDown() {
        scratchDefaults.removePersistentDomain(forName: scratchSuite)
        scratchDefaults = nil
        super.tearDown()
    }

    // MARK: - Payload mapping

    func test_explicitFalse_disables() {
        XCTAssertFalse(LaunchConfigService.savingsEnabled(from: ["savingsEnabled": false]))
    }

    func test_explicitTrue_enables() {
        XCTAssertTrue(LaunchConfigService.savingsEnabled(from: ["savingsEnabled": true]))
    }

    func test_missingKey_meansEnabled() {
        XCTAssertTrue(LaunchConfigService.savingsEnabled(from: [String: Any]()))
    }

    func test_nilPayload_meansEnabled() {
        XCTAssertTrue(LaunchConfigService.savingsEnabled(from: nil))
    }

    func test_malformedPayloads_meanEnabled() {
        XCTAssertTrue(LaunchConfigService.savingsEnabled(from: "savingsEnabled=false"))
        XCTAssertTrue(LaunchConfigService.savingsEnabled(from: ["savingsEnabled": "false"]))
        XCTAssertTrue(LaunchConfigService.savingsEnabled(from: ["savingsEnabled": 0]))
    }

    // MARK: - Cache semantics

    func test_coldCache_meansEnabled() {
        XCTAssertTrue(LaunchConfigService.cachedSavingsEnabled(defaults: scratchDefaults))
    }

    func test_cachedFalse_survivesRestartRead() {
        LaunchConfigService.cache(false, defaults: scratchDefaults)
        XCTAssertFalse(LaunchConfigService.cachedSavingsEnabled(defaults: scratchDefaults))
    }

    func test_cachedTrue_readsBackTrue() {
        LaunchConfigService.cache(true, defaults: scratchDefaults)
        XCTAssertTrue(LaunchConfigService.cachedSavingsEnabled(defaults: scratchDefaults))
    }
}
