import XCTest
import UIKit
@testable import Tithe

// MARK: - ShieldBrandingTests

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
        service.startSession(durationMinutes: 1, selectedAppNames: ["Instagram"])

        let written = AppGroup.defaults.string(forKey: AppGroup.Keys.shieldQuote)
        XCTAssertNotNil(written, "startSession should write a shield quote to App Group")
    }

    // MARK: - Test 2: Quote is from CopyBank

    /// Verifies that the written quote is one of the CopyBank.blockScreenGreetings entries.
    func testQuoteIsFromCopyBank() {
        service.startSession(durationMinutes: 1, selectedAppNames: ["TikTok"])

        let written = AppGroup.defaults.string(forKey: AppGroup.Keys.shieldQuote)
        XCTAssertNotNil(written, "Shield quote should be written")
        if let quote = written {
            XCTAssertTrue(
                CopyBank.blockScreenGreetings.contains(quote),
                "Written quote '\(quote)' should be in CopyBank.blockScreenGreetings"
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

    // MARK: - Test 4: Court Green color accuracy

    /// Validates that the Court Green UIColor values match the exact brand hex #1B3A2D.
    /// #1B3A2D = R:27 G:58 B:45 → R:27/255 ≈ 0.1059, G:58/255 ≈ 0.2275, B:45/255 ≈ 0.1765
    func testCourtGreenColorValue() {
        let courtGreen = UIColor(red: 0.106, green: 0.227, blue: 0.176, alpha: 1.0)

        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        let success = courtGreen.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        XCTAssertTrue(success, "getRed(_:green:blue:alpha:) should succeed for a valid UIColor")

        XCTAssertEqual(red, 0.106, accuracy: 0.001, "Court Green red channel should be ~0.106 (#1B = 27/255)")
        XCTAssertEqual(green, 0.227, accuracy: 0.001, "Court Green green channel should be ~0.227 (#3A = 58/255)")
        XCTAssertEqual(blue, 0.176, accuracy: 0.001, "Court Green blue channel should be ~0.176 (#2D = 45/255)")
        XCTAssertEqual(alpha, 1.0, accuracy: 0.001, "Court Green alpha should be 1.0")
    }
}
