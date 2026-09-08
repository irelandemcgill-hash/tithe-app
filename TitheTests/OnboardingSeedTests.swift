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
}
