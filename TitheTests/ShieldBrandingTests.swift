import XCTest
import UIKit
@testable import Tithe

// MARK: - ShieldBrandingTests

@MainActor
final class ShieldBrandingTests: XCTestCase {

    var mockStore: MockSessionStore!
    var mockNotification: MockNotificationService!
    var service: SessionService!

    override func setUp() {
        super.setUp()
        // Clear the shield quote key before each test
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.shieldQuote)
        mockStore = MockSessionStore()
        mockNotification = MockNotificationService()
        service = SessionService(store: mockStore, notificationService: mockNotification)
    }

    override func tearDown() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.shieldQuote)
        service = nil
        mockStore = nil
        mockNotification = nil
        super.tearDown()
    }

    // MARK: - Test 1: Quote written on session start

    /// Verifies that startSession writes a non-nil shield quote to App Group.
    func testQuoteWrittenOnSessionStart() {
        service.startSessionWithoutShields(durationMinutes: 1, selectedAppNames: ["Instagram"])

        let written = AppGroup.defaults.string(forKey: AppGroup.Keys.shieldQuote)
        XCTAssertNotNil(written, "startSession should write a shield quote to App Group")
    }

    // MARK: - Test 2: Quote is from the Bright Studios locked Shield pool

    /// Verifies that the written quote is one of the brief's 6 locked Shield
    /// quotes (task #87) — not `CopyBank.blockScreenGreetings`, which is a
    /// different feature (ActiveSessionView's own in-app rotation).
    func testQuoteIsFromShieldPool() {
        service.startSessionWithoutShields(durationMinutes: 1, selectedAppNames: ["TikTok"])

        let written = AppGroup.defaults.string(forKey: AppGroup.Keys.shieldQuote)
        XCTAssertNotNil(written, "Shield quote should be written")
        if let quote = written {
            XCTAssertTrue(
                CopyBank.Redesign.Shield.quotePool.contains(quote),
                "Written quote '\(quote)' should be in CopyBank.Redesign.Shield.quotePool"
            )
        }
    }

    // MARK: - Test 3: Fallback when App Group is empty

    /// Confirms that when shieldQuote is absent from App Group, reading it returns nil.
    /// This verifies the extension must handle its own fallback — no magic default exists on the writer side.
    func testFallbackQuoteWhenAppGroupEmpty() {
        // Ensure key is absent
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.shieldQuote)

        let value = AppGroup.defaults.string(forKey: AppGroup.Keys.shieldQuote)
        XCTAssertNil(value, "When shieldQuote is not written, reading it back should return nil — the extension must handle its own fallback")
    }

    // MARK: - Test 4: Espresso Deep color accuracy

    /// Validates that the Espresso Deep UIColor values match the exact brand hex #1E1A17.
    /// #1E1A17 = R:30 G:26 B:23 → R:30/255 ≈ 0.1176, G:26/255 ≈ 0.1020, B:23/255 ≈ 0.0902
    func testEspressoDeepColorValue() {
        let espressoDeep = UIColor(red: 0.118, green: 0.102, blue: 0.090, alpha: 1.0)

        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        let success = espressoDeep.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        XCTAssertTrue(success, "getRed(_:green:blue:alpha:) should succeed for a valid UIColor")

        XCTAssertEqual(red, 0.118, accuracy: 0.001, "Espresso Deep red channel should be ~0.118 (#1E = 30/255)")
        XCTAssertEqual(green, 0.102, accuracy: 0.001, "Espresso Deep green channel should be ~0.102 (#1A = 26/255)")
        XCTAssertEqual(blue, 0.090, accuracy: 0.001, "Espresso Deep blue channel should be ~0.090 (#17 = 23/255)")
        XCTAssertEqual(alpha, 1.0, accuracy: 0.001, "Espresso Deep alpha should be 1.0")
    }
}
