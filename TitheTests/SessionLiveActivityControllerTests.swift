import XCTest
@testable import Tithe

/// Regression net for the stake line the Live Activity (and, by shared
/// wording, the Dashboard consequence preview) speaks. These tests exist
/// because the original label mapping matched short strings ("cause")
/// against the store's frozen rawValues ("A Worthy Cause") and silently
/// promised "savings" to every member regardless of method.
@MainActor
final class SessionLiveActivityControllerTests: XCTestCase {

    private var store: OnboardingStore!

    override func setUp() {
        super.setUp()
        store = OnboardingStore()
        store.clear()
    }

    override func tearDown() {
        store.clear()
        store = nil
        super.tearDown()
    }

    func test_charityMethod_speaksCharity() {
        store.saveSelectedMethod(.cause)
        store.saveTitheAmount(12)
        XCTAssertEqual(
            SessionLiveActivityController.currentConsequenceLine(),
            "$12 to charity if you break early"
        )
    }

    func test_wellbeingMethod_speaksGoalNotDollars() {
        store.saveSelectedMethod(.wellbeing)
        store.saveTitheAmount(15)
        XCTAssertEqual(
            SessionLiveActivityController.currentConsequenceLine(),
            "8,000 steps if you break early"
        )
    }

    func test_futureMethod_withoutDestinationType_speaksSavings() {
        store.saveSelectedMethod(.future)
        store.saveTitheAmount(25)
        XCTAssertEqual(
            SessionLiveActivityController.currentConsequenceLine(),
            "$25 to savings if you break early"
        )
    }

    func test_missingAmount_defaultsToPolicyFloorMatchingEveryDisplaySurface() {
        store.saveSelectedMethod(.cause)
        XCTAssertEqual(
            SessionLiveActivityController.currentConsequenceLine(),
            "$\(Int(TitheAmountPolicy.floor)) to charity if you break early"
        )
    }

    func test_missingMethod_fallsBackToSavings() {
        store.saveTitheAmount(15)
        XCTAssertEqual(
            SessionLiveActivityController.currentConsequenceLine(),
            "$15 to savings if you break early"
        )
    }

    func test_futureMethod_withDestinationName_speaksTheMembersWords() {
        store.saveSelectedMethod(.future)
        store.saveTitheAmount(25)
        store.saveDestinationName("the house")
        XCTAssertEqual(
            SessionLiveActivityController.currentConsequenceLine(),
            "$25 to the house if you break early"
        )
    }

    func test_charityMethod_ignoresDestinationName() {
        // The name belongs to the future path only — a charity member's
        // line still names the charity label, never the savings name.
        store.saveSelectedMethod(.cause)
        store.saveTitheAmount(15)
        store.saveDestinationName("the house")
        XCTAssertEqual(
            SessionLiveActivityController.currentConsequenceLine(),
            "$15 to charity if you break early"
        )
    }
}
