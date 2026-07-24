import XCTest
@testable import Tithe

/// The kill-switch mirror's pure seams.
///
/// GOVERNING RULE (inverted 2026-07-24, founder-authorized): only an EXPLICIT
/// `savingsEnabled: true` lights the savings path. Absence, malformed
/// payloads, and cold caches all mean DISABLED — fail closed.
///
/// Why it was inverted: the original contract was fail-OPEN (absence meant
/// enabled) on the theory that the switch existed to darken savings by
/// choice. The `config/launch` doc was then never written, so the savings
/// rail — and with it Screen9A's SSN/DOB collection — was live in production
/// while the published Privacy Policy stated plainly that it was off and that
/// Tithe never asks for government identification. A money path must require
/// deliberate enablement; it must never inherit it from a missing config.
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

    func test_explicitTrue_enables() {
        XCTAssertTrue(LaunchConfigService.savingsEnabled(from: ["savingsEnabled": true]))
    }

    func test_explicitFalse_disables() {
        XCTAssertFalse(LaunchConfigService.savingsEnabled(from: ["savingsEnabled": false]))
    }

    func test_missingKey_meansDisabled() {
        XCTAssertFalse(LaunchConfigService.savingsEnabled(from: [String: Any]()))
    }

    func test_nilPayload_meansDisabled() {
        XCTAssertFalse(LaunchConfigService.savingsEnabled(from: nil))
    }

    /// A payload we cannot parse is not a payload that may enable money
    /// movement. Each of these previously returned `true`.
    func test_malformedPayloads_meanDisabled() {
        XCTAssertFalse(LaunchConfigService.savingsEnabled(from: "savingsEnabled=false"))
        XCTAssertFalse(LaunchConfigService.savingsEnabled(from: ["savingsEnabled": "true"]))
        XCTAssertFalse(LaunchConfigService.savingsEnabled(from: ["savingsEnabled": 1]))
    }

    // MARK: - Cache semantics

    func test_coldCache_meansDisabled() {
        XCTAssertFalse(LaunchConfigService.cachedSavingsEnabled(defaults: scratchDefaults))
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
