import XCTest
@testable import Tithe

final class SessionIntentInputTests: XCTestCase {

    // MARK: - Sanitize

    func testSanitizeTrimsWhitespace() {
        XCTAssertEqual(SessionIntentInput.sanitize("  Writing  "), "Writing")
    }

    func testSanitizeClampsToMaxLength() {
        let raw = String(repeating: "a", count: 50)
        let result = SessionIntentInput.sanitize(raw)
        XCTAssertEqual(result.count, SessionIntentInput.maxLength)
    }

    func testSanitizeLeavesShortStringUnchanged() {
        XCTAssertEqual(SessionIntentInput.sanitize("Deep work"), "Deep work")
    }

    func testSanitizeWhitespaceOnlyBecomesEmpty() {
        XCTAssertEqual(SessionIntentInput.sanitize("   "), "")
    }

    // MARK: - Dashboard subline resolution

    func testDashboardSublineUsesIntentWhenProvided() {
        let result = SessionIntentInput.dashboardSubline(intent: "Present with family.", method: .future)
        XCTAssertEqual(result, "Present with family.")
    }

    func testDashboardSublineFallsBackToPathDefaultWhenNil() {
        let result = SessionIntentInput.dashboardSubline(intent: nil, method: .future)
        XCTAssertEqual(result, CopyBank.Redesign.Dashboard.activeDefault(for: .future))
    }

    func testDashboardSublineFallsBackWhenWhitespaceOnly() {
        // Never renders a blank subline — brief: "No empty state shown."
        let result = SessionIntentInput.dashboardSubline(intent: "   ", method: .cause)
        XCTAssertEqual(result, CopyBank.Redesign.Dashboard.activeDefault(for: .cause))
        XCTAssertFalse(result.isEmpty)
    }

    func testDashboardSublineFallsBackToCorrectPathDefault() {
        // "Returning to yourself." — 2026-07-06 founder ruling retired the
        // "earn it back" exchange-rate frame (see CopyBank.Redesign.UnlockFlow).
        XCTAssertEqual(
            SessionIntentInput.dashboardSubline(intent: nil, method: .wellbeing),
            "Returning to yourself."
        )
    }

    func testDashboardSublineSanitizesLongIntent() {
        let raw = String(repeating: "x", count: 50)
        let result = SessionIntentInput.dashboardSubline(intent: raw, method: .future)
        XCTAssertEqual(result.count, SessionIntentInput.maxLength)
    }
}
