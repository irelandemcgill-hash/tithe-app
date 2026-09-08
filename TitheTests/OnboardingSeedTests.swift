import XCTest
@testable import Tithe

final class OnboardingSeedTests: XCTestCase {
    func test_seedSetsScreenAndMethod() {
        let state = OnboardingState()
        let applied = OnboardingSeed.apply(to: state, arguments: ["x", "-titheSeedOnboarding", "theDeal", "-titheSeedMethod", "cause"])
        XCTAssertTrue(applied)
        XCTAssertEqual(state.currentScreen, .theDeal)
        XCTAssertEqual(state.selectedMethod, .cause)
        XCTAssertFalse(state.isOnboardingComplete)
    }
    func test_noArgumentIsNoOp() {
        let state = OnboardingState()
        let before = state.currentScreen
        XCTAssertFalse(OnboardingSeed.apply(to: state, arguments: ["x"]))
        XCTAssertEqual(state.currentScreen, before)
    }
    func test_everyScreenNameResolves() {
        for s in OnboardingScreen.allCases { XCTAssertEqual(OnboardingSeed.screen(named: "\(s)"), s) }
    }

    // MARK: - Task 3: audit sub-flow seeding

    func test_auditStepReadsTheFlag() {
        XCTAssertEqual(OnboardingSeed.auditStep(arguments: ["x", "-titheSeedAuditStep", "commitments"]), "commitments")
    }

    func test_auditStepIsNilWhenTheFlagIsAbsent() {
        XCTAssertNil(OnboardingSeed.auditStep(arguments: ["x"]))
    }

    func test_auditPlatformsParsesTheCommaSeparatedList() {
        XCTAssertEqual(OnboardingSeed.auditPlatforms(arguments: ["x", "-titheSeedAuditPlatforms", "Instagram,TikTok"]),
                       ["Instagram", "TikTok"])
    }

    func test_auditPlatformsIsNilWhenTheFlagIsAbsent() {
        XCTAssertNil(OnboardingSeed.auditPlatforms(arguments: ["x"]))
    }

    // MARK: - Task 5: cover 1 (gateScreenTime) revoked-Screen-Time seed

    func test_revokedScreenTimeSeedDetectsTheFlag() {
        XCTAssertTrue(OnboardingSeed.isRevokedScreenTimeSeeded(arguments: ["x", "-titheSeedRevokedScreenTime"]))
    }

    func test_revokedScreenTimeSeedIsFalseWhenAbsent() {
        XCTAssertFalse(OnboardingSeed.isRevokedScreenTimeSeeded(arguments: ["x", "-titheSeedOnboarding", "theDeal"]))
    }

    func test_revokedScreenTimeSeedIgnoresAnUnrelatedArgument() {
        // Guards the exact-match contract: a similarly-named or partially-matching argument
        // must not be mistaken for the flag itself.
        XCTAssertFalse(OnboardingSeed.isRevokedScreenTimeSeeded(arguments: ["x", "-titheSeedRevoked"]))
        XCTAssertFalse(OnboardingSeed.isRevokedScreenTimeSeeded(arguments: ["x", "-titheSeedRevokedScreenTimeExtra"]))
    }
}
