import XCTest
@testable import Tithe

// MARK: - FocusEnforcementTests

@MainActor
final class FocusEnforcementTests: XCTestCase {

    private let testSuiteName = "test.focus.enforcement"
    private var testDefaults: UserDefaults!
    private var service: FocusAuthorizationService!

    override func setUp() {
        super.setUp()
        testDefaults = UserDefaults(suiteName: testSuiteName)!
        // Clear all keys before each test
        testDefaults.removePersistentDomain(forName: testSuiteName)
        service = FocusAuthorizationService(defaults: testDefaults)
    }

    override func tearDown() {
        testDefaults.removePersistentDomain(forName: testSuiteName)
        testDefaults = nil
        service = nil
        super.tearDown()
    }

    // MARK: - Initialization

    func testInitializesWithZeroStrikeCountAndNotRevoked() {
        XCTAssertEqual(service.strikeCount, 0, "Strike count should be 0 on clean init")
        XCTAssertFalse(service.isMembershipRevoked, "Membership should not be revoked on clean init")
    }

    // MARK: - Strike Incrementing

    func testIncrementStrikeIncreasesCountFromZeroToOne() {
        service.incrementStrike()

        XCTAssertEqual(service.strikeCount, 1, "Strike count should be 1 after one increment")
        // Verify persisted in defaults
        let persisted = testDefaults.integer(forKey: AppGroup.Keys.strikeCount)
        XCTAssertEqual(persisted, 1, "Strike count should be persisted to UserDefaults")
    }

    // MARK: - Membership Revocation after 3 Strikes

    func testMembershipRevokedAfterThreeStrikes() {
        service.incrementStrike()
        service.incrementStrike()
        service.incrementStrike()

        XCTAssertEqual(service.strikeCount, 3, "Strike count should be 3 after three increments")
        XCTAssertTrue(service.isMembershipRevoked, "Membership should be revoked after 3 strikes")
        // Verify persisted
        let persisted = testDefaults.bool(forKey: AppGroup.Keys.membershipRevoked)
        XCTAssertTrue(persisted, "Membership revocation should be persisted to UserDefaults")
    }

    // MARK: - checkAuthorization with Approved Status

    func testCheckAuthorizationWithApprovedDoesNotIncrementStrikes() {
        // Simulate an active session
        testDefaults.set(true, forKey: AppGroup.Keys.sessionIsActive)

        service.checkAuthorization(isApproved: true)

        XCTAssertEqual(service.strikeCount, 0, "Strike count should remain 0 when authorized")
    }

    // MARK: - checkAuthorization with Not Approved Status (Revocation)

    func testCheckAuthorizationWithNotApprovedIncrementsStrike() {
        // Simulate an active session
        testDefaults.set(true, forKey: AppGroup.Keys.sessionIsActive)

        service.checkAuthorization(isApproved: false)

        XCTAssertEqual(service.strikeCount, 1, "Strike count should be 1 after revocation detection")
    }

    func testCheckAuthorizationWithNotApprovedButNoActiveSessionDoesNotIncrementStrike() {
        // No active session
        testDefaults.set(false, forKey: AppGroup.Keys.sessionIsActive)

        service.checkAuthorization(isApproved: false)

        XCTAssertEqual(service.strikeCount, 0, "Strike count should remain 0 when no session is active")
    }

    // MARK: - Reset Strikes

    func testResetStrikesClearsCountToZero() {
        service.incrementStrike()
        service.incrementStrike()
        XCTAssertEqual(service.strikeCount, 2)

        service.resetStrikes()

        XCTAssertEqual(service.strikeCount, 0, "Strike count should be 0 after reset")
        let persisted = testDefaults.integer(forKey: AppGroup.Keys.strikeCount)
        XCTAssertEqual(persisted, 0, "Reset strike count should be persisted")
    }

    // MARK: - Membership Revoked Persists Independently of Strike Reset

    func testMembershipRevokedPersistsAfterStrikeReset() {
        // Get to 3 strikes — revoked
        service.incrementStrike()
        service.incrementStrike()
        service.incrementStrike()
        XCTAssertTrue(service.isMembershipRevoked)

        // Reset strikes (called at session start)
        service.resetStrikes()

        XCTAssertEqual(service.strikeCount, 0, "Strike count should be 0 after reset")
        XCTAssertTrue(service.isMembershipRevoked, "Membership revocation should persist even after strike reset")
    }

    // MARK: - Persisted State Loads on Init

    func testLoadPersistedStateOnInit() {
        // Pre-populate defaults
        testDefaults.set(2, forKey: AppGroup.Keys.strikeCount)
        testDefaults.set(true, forKey: AppGroup.Keys.membershipRevoked)

        // Create a new service that should load persisted state
        let freshService = FocusAuthorizationService(defaults: testDefaults)

        XCTAssertEqual(freshService.strikeCount, 2, "Should load persisted strike count")
        XCTAssertTrue(freshService.isMembershipRevoked, "Should load persisted membership revocation")
    }

    // MARK: - Simulator Grant (sim-only escape hatch; absent from device builds)

    #if targetEnvironment(simulator)
    func testSimulatorGrantAuthorizesOnInit() {
        testDefaults.set(true, forKey: FocusAuthorizationService.simulatorGrantKey)

        let freshService = FocusAuthorizationService(defaults: testDefaults)

        XCTAssertTrue(freshService.isAuthorized, "A persisted simulator grant should authorize at launch")
    }

    func testSimulatorGrantSurvivesSceneRecheckAndNeverFabricatesStrikes() {
        testDefaults.set(true, forKey: FocusAuthorizationService.simulatorGrantKey)
        testDefaults.set(true, forKey: AppGroup.Keys.sessionIsActive)
        let freshService = FocusAuthorizationService(defaults: testDefaults)

        // Scene-active re-check reads the real AuthorizationCenter (never
        // .approved on a simulator) — the grant must hold and no strike land.
        freshService.checkAuthorization(isApproved: false)

        XCTAssertTrue(freshService.isAuthorized, "Simulator grant must survive scene-active re-checks")
        XCTAssertEqual(freshService.strikeCount, 0, "Simulator grant must never fabricate strikes")
    }
    #endif
}
