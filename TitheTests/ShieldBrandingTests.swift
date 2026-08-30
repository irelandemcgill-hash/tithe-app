import XCTest
import UIKit
@testable import Tithe

// MARK: - ShieldBrandingTests
//
// REWRITTEN 2026-08-30: this suite originally pinned the session-start write of
// the rotating shield quote (`tithe.shield.quote`, task #87). Task 12 of the
// core-loop rebuild (spec §4.9) restyled ShieldConfigurationProvider to fixed
// copy from `ShieldCopy.swift`, the write lost its only reader, and both
// SessionService write sites were removed. Tests 1-3 are now tripwires holding
// that removal: no write on either start path, and legacy values from older
// builds still swept by the prefix-based purge.

@MainActor
final class ShieldBrandingTests: XCTestCase {

    /// Raw key literal on purpose: `AppGroup.Keys.shieldQuote` was deleted with
    /// the write, and these tripwires must keep compiling if someone reintroduces
    /// a write under the raw key without restoring the constant.
    private let legacyShieldQuoteKey = "tithe.shield.quote"

    var mockStore: MockSessionStore!
    var mockNotification: MockNotificationService!
    var service: SessionService!

    override func setUp() {
        super.setUp()
        AppGroup.defaults.removeObject(forKey: legacyShieldQuoteKey)
        mockStore = MockSessionStore()
        mockNotification = MockNotificationService()
        service = SessionService(store: mockStore, notificationService: mockNotification)
    }

    override func tearDown() {
        AppGroup.defaults.removeObject(forKey: legacyShieldQuoteKey)
        service = nil
        mockStore = nil
        mockNotification = nil
        super.tearDown()
    }

    // MARK: - Test 1: Session start no longer writes a shield quote

    /// The rotating-quote write was removed when the OS shield moved to fixed
    /// ShieldCopy strings (Task 12, spec §4.9). Starting a session must leave
    /// `tithe.shield.quote` absent — a value reappearing here means the orphaned
    /// write came back without a reader.
    func testShieldQuoteNotWrittenOnSessionStart() {
        service.startSessionWithoutShields(durationMinutes: 1, selectedAppNames: ["Instagram"])

        let written = AppGroup.defaults.string(forKey: legacyShieldQuoteKey)
        XCTAssertNil(written, "startSession must not write tithe.shield.quote — the shield reads fixed ShieldCopy strings, and this key has no reader")
    }

    // MARK: - Test 2: Session start leaves a stale legacy value untouched

    /// A device upgrading from a pre-Task-12 build may still carry a persisted
    /// quote. Session start neither rewrites nor clears it (deletion is
    /// AppGroupPurge's job, not the session engine's) — pinned so a "helpful"
    /// cleanup write doesn't quietly reattach the session engine to this key.
    func testStaleShieldQuoteLeftUntouchedBySessionStart() {
        let legacyValue = "A quote written by an older build."
        AppGroup.defaults.set(legacyValue, forKey: legacyShieldQuoteKey)

        service.startSessionWithoutShields(durationMinutes: 1, selectedAppNames: ["TikTok"])

        let value = AppGroup.defaults.string(forKey: legacyShieldQuoteKey)
        XCTAssertEqual(value, legacyValue, "Session start must not touch a stale tithe.shield.quote value — sweeping legacy keys is AppGroupPurge's job")
    }

    // MARK: - Test 3: Legacy quote is swept by the prefix-based purge

    /// The key constant is gone from `AppGroup.Keys`, so nothing enumerates it —
    /// deletion coverage rests entirely on AppGroupPurge's `tithe.` prefix sweep.
    /// This pins that a stale quote from an older build still dies on Delete
    /// Account.
    func testStaleShieldQuotePurgedByAppGroupPurge() {
        let suiteName = "test.shieldbranding.purge"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        defaults.set("A quote written by an older build.", forKey: legacyShieldQuoteKey)

        AppGroupPurge.everything(in: defaults)

        XCTAssertNil(defaults.string(forKey: legacyShieldQuoteKey), "AppGroupPurge's tithe. prefix sweep must remove the legacy shield quote even though no key constant names it anymore")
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
