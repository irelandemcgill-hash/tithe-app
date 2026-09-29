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

    // MARK: - Step 2, D3: the full-screen gate or H1 on Home

    /// The founder's D3 as a truth table. Rows: never granted → gate; granted and off, not
    /// revoked mid-session → H1 (no gate); granted and off, revoked during a shielded session →
    /// gate; granted and on → neither (even with a stale latch); a revoked membership keeps
    /// today's gate whatever else is true.
    /// *** NAMED MUTANTS: `d3-never` (drop `!hasEverBeenAuthorized ||`), `d3-midsession` (drop
    /// `|| revokedDuringShieldedSession`), `d3-on` (drop the `isAuthorized` early return),
    /// `d3-revoked` (drop the `isMembershipRevoked` early return). Each kills one row. ***
    func testTheGateRuleFollowsD3() {
        let rows: [(authorized: Bool, ever: Bool, midSession: Bool, revoked: Bool, gate: Bool, why: String)] = [
            (false, false, false, false, true,  "never granted: the gate"),
            (false, true,  false, false, false, "granted, now off, not mid-session: H1 on Home, no gate"),
            (false, true,  true,  false, true,  "granted, turned off during a shielded session: the gate"),
            (true,  true,  false, false, false, "granted and on: neither"),
            (true,  true,  true,  false, false, "granted and on, stale latch: neither"),
            (true,  true,  false, true,  true,  "revoked membership: today's gate, unchanged"),
            (false, true,  false, true,  true,  "revoked membership, access off: today's gate, unchanged"),
        ]
        for row in rows {
            XCTAssertEqual(
                ScreenTimeGate.showsFullScreenGate(isAuthorized: row.authorized,
                                                   hasEverBeenAuthorized: row.ever,
                                                   revokedDuringShieldedSession: row.midSession,
                                                   isMembershipRevoked: row.revoked),
                row.gate, row.why)
        }
    }

    /// The service's half: a grant is recorded (and persisted), an off-state after it is H1, a
    /// foreground mid-session raises the gate and holds it, and the next grant lowers it.
    func testTheServiceRecordsTheGrantAndTheMidSessionRevocation() {
        #if targetEnvironment(simulator)
        XCTAssertFalse(testDefaults.bool(forKey: FocusAuthorizationService.simulatorGrantKey))
        #endif
        XCTAssertFalse(service.hasEverBeenAuthorized)
        XCTAssertTrue(service.showsFullScreenGate, "a fresh install that never granted access sees the gate")

        service.checkAuthorization(isApproved: true)
        XCTAssertTrue(service.hasEverBeenAuthorized)
        XCTAssertTrue(testDefaults.bool(forKey: AppGroup.Keys.screenTimeEverAuthorized), "the grant is persisted")
        XCTAssertFalse(service.showsFullScreenGate)

        service.checkAuthorization(isApproved: false)
        XCTAssertTrue(service.hasEverBeenAuthorized, "a revocation never erases the grant")
        service.recordForeground(shieldedSessionRunning: false)
        XCTAssertFalse(service.showsFullScreenGate, "off after a grant, no session running: H1, not the gate")

        service.recordForeground(shieldedSessionRunning: true)
        XCTAssertTrue(service.showsFullScreenGate, "off during a shielded session: the gate")
        service.recordForeground(shieldedSessionRunning: false)
        XCTAssertTrue(service.showsFullScreenGate, "the latch holds across a later foreground")
        XCTAssertTrue(FocusAuthorizationService(defaults: testDefaults).wasRevokedDuringShieldedSession,
                      "the latch holds across a relaunch")

        service.checkAuthorization(isApproved: true)
        XCTAssertFalse(service.wasRevokedDuringShieldedSession, "the next grant lowers the latch")
        XCTAssertFalse(testDefaults.bool(forKey: AppGroup.Keys.screenTimeRevokedMidSession))
        XCTAssertFalse(service.showsFullScreenGate)
    }

    /// "Revoked while the app was in the background during a shielded hour", when the session
    /// has already ended by the time the member returns: the background note carries it.
    /// *** NAMED MUTANT: `d3-note` (`recordForeground` ignores the background note). ***
    func testALeaveDuringAShieldedHourRaisesTheGateEvenIfTheSessionEndedWhileAway() {
        service.checkAuthorization(isApproved: true)
        service.noteBackground(shieldedSessionRunning: true)
        service.checkAuthorization(isApproved: false)
        service.recordForeground(shieldedSessionRunning: false)
        XCTAssertTrue(service.showsFullScreenGate, "left mid-session, came back to access off: the gate")
        XCTAssertFalse(testDefaults.bool(forKey: AppGroup.Keys.screenTimeBackgroundedMidSession), "the note is consumed")

        service.checkAuthorization(isApproved: true)
        service.noteBackground(shieldedSessionRunning: false)
        service.checkAuthorization(isApproved: false)
        service.recordForeground(shieldedSessionRunning: false)
        XCTAssertFalse(service.showsFullScreenGate, "left outside a shielded hour: H1 on Home")
    }

    /// A grant persisted by an earlier launch is read back, so a member who granted and then
    /// turned access off lands on H1 after a relaunch, not the gate.
    func testAPersistedGrantIsReadOnInit() {
        testDefaults.set(true, forKey: AppGroup.Keys.screenTimeEverAuthorized)
        let fresh = FocusAuthorizationService(defaults: testDefaults)
        XCTAssertTrue(fresh.hasEverBeenAuthorized)
        if !fresh.isAuthorized {
            XCTAssertFalse(fresh.showsFullScreenGate)
        }
    }

    /// Source scan: the app's cover presents on the D3 rule and nothing else; the cold launch and
    /// every foreground record the session state AFTER schedule adoption (a phase read above
    /// `ingest(` is a second start gate, which `ScheduleWiringTests` forbids); going to the
    /// background notes it; and H1's "Restore access" on the live route opens Settings, as the
    /// gate's own CTA does.
    /// *** NAMED MUTANTS: `d3-cover` (the binding back to `isMembershipRevoked ||
    /// !isAuthorized`), `d3-bg` (the background note removed), `d3-restore` (`restoreAccess`
    /// back to `requestAuthorization()`). ***
    func testTheAppWiresTheD3Rule() throws {
        let app = try Self.source("Tithe/TitheApp.swift")
        XCTAssertTrue(app.contains("get: { focusAuthService.showsFullScreenGate }"))
        XCTAssertFalse(app.contains("get: { focusAuthService.isMembershipRevoked || !focusAuthService.isAuthorized }"))
        let record = "focusAuthService.recordForeground(shieldedSessionRunning: sessionService.phase.isRunningFocusSession)"
        for (label, from, to) in [("cold launch", "await subscriptionService.setup()", ".alert("),
                                  ("foreground", "if newPhase == .active {", "if newPhase == .background {")] {
            let lo = try XCTUnwrap(app.range(of: from))
            let hi = try XCTUnwrap(app.range(of: to, range: lo.upperBound..<app.endIndex))
            let block = app[lo.upperBound..<hi.lowerBound]
            let ingest = try XCTUnwrap(block.range(of: "scheduleService.ingest("), label)
            let recorded = try XCTUnwrap(block.range(of: record), "\(label): the D3 record is missing")
            XCTAssertLessThan(ingest.lowerBound, recorded.lowerBound, "\(label): the D3 record sits below adoption")
        }
        let bg = try XCTUnwrap(app.range(of: "if newPhase == .background {"))
        XCTAssertTrue(app[bg.upperBound...].prefix(700).contains(
            "focusAuthService.noteBackground(shieldedSessionRunning: sessionService.phase.isRunningFocusSession)"))
        let home = try Self.source("Tithe/Screens/Home/HomeView.swift")
        let restore = try XCTUnwrap(home.range(of: "restoreAccess: {\n"))
        let body = home[restore.upperBound...].prefix(200)
        XCTAssertTrue(body.contains("UIApplication.openSettingsURLString"), "H1's Restore access opens Settings")
        XCTAssertFalse(body.contains("requestAuthorization"))
    }

    private static func source(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while !FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
            let parent = directory.deletingLastPathComponent()
            guard parent.path != directory.path else { throw CocoaError(.fileNoSuchFile) }
            directory = parent
        }
        return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
    }
}
