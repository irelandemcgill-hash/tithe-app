import XCTest
@testable import Tithe

/// Table-tests for the consequence-engagement counters. Uses a scratch
/// UserDefaults suite; the Firestore mirror self-skips (no signed-in user
/// in the unit-test host), matching the ActivationMilestones test posture.
final class ConsequenceTelemetryTests: XCTestCase {

    private var defaults: UserDefaults!
    private let suiteName = "ConsequenceTelemetryTests"

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        super.tearDown()
    }

    // MARK: - Key construction (the frozen-rawValue firewall)

    func testMethodKeysAreCaseDerivedNotRawValues() {
        XCTAssertEqual(ConsequenceTelemetry.methodKey(.future), "future")
        XCTAssertEqual(ConsequenceTelemetry.methodKey(.cause), "cause")
        XCTAssertEqual(ConsequenceTelemetry.methodKey(.wellbeing), "wellbeing")
        XCTAssertEqual(ConsequenceTelemetry.methodKey(nil), "none")
    }

    func testKeysNeverContainSpacesOrRawValueText() {
        for method: TitheMethod? in [.future, .cause, .wellbeing, nil] {
            let local = ConsequenceTelemetry.localKey(.fired, method)
            let field = ConsequenceTelemetry.firestoreField(.fired, method)
            XCTAssertFalse(local.contains(" "), "local key leaked a space: \(local)")
            XCTAssertFalse(field.contains(" "), "field leaked a space: \(field)")
            XCTAssertFalse(field.contains("."), "flat field must not be dotted: \(field)")
        }
        XCTAssertEqual(ConsequenceTelemetry.firestoreField(.armed, .future), "telemetry_armed_future")
    }

    // MARK: - Armed / fired / rearmed lifecycle

    func testSessionStartWithoutPriorFireRecordsArmed() {
        ConsequenceTelemetry.recordSessionStart(defaults: defaults)
        XCTAssertEqual(ConsequenceTelemetry.localCount(.armed, method: nil, defaults: defaults), 1)
        XCTAssertEqual(ConsequenceTelemetry.localCount(.rearmed, method: nil, defaults: defaults), 0)
    }

    func testFiredIncrementsAndSetsMarker() {
        ConsequenceTelemetry.recordFired(method: .cause, defaults: defaults)
        XCTAssertEqual(ConsequenceTelemetry.localCount(.fired, method: .cause, defaults: defaults), 1)
        XCTAssertNotNil(defaults.object(forKey: ConsequenceTelemetry.lastFiredKey))
    }

    func testFirstStartAfterFireIsRearmedExactlyOnce() {
        ConsequenceTelemetry.recordFired(method: .future, defaults: defaults)
        ConsequenceTelemetry.recordSessionStart(defaults: defaults) // consumes marker → rearmed
        ConsequenceTelemetry.recordSessionStart(defaults: defaults) // plain armed
        XCTAssertEqual(ConsequenceTelemetry.localCount(.rearmed, method: nil, defaults: defaults), 1)
        XCTAssertEqual(ConsequenceTelemetry.localCount(.armed, method: nil, defaults: defaults), 1)
        XCTAssertNil(defaults.object(forKey: ConsequenceTelemetry.lastFiredKey))
    }

    func testSessionStartBucketsUnderStoredMethod() {
        defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        ConsequenceTelemetry.recordSessionStart(defaults: defaults)
        XCTAssertEqual(ConsequenceTelemetry.localCount(.armed, method: .wellbeing, defaults: defaults), 1)
    }

    func testCountsAccumulateIndependentlyPerMethod() {
        ConsequenceTelemetry.record(.armed, method: .cause, defaults: defaults)
        ConsequenceTelemetry.record(.armed, method: .cause, defaults: defaults)
        ConsequenceTelemetry.record(.armed, method: .future, defaults: defaults)
        XCTAssertEqual(ConsequenceTelemetry.localCount(.armed, method: .cause, defaults: defaults), 2)
        XCTAssertEqual(ConsequenceTelemetry.localCount(.armed, method: .future, defaults: defaults), 1)
        XCTAssertEqual(ConsequenceTelemetry.localCount(.armed, method: .wellbeing, defaults: defaults), 0)
    }

    func testUnknownStoredStringBucketsAsNone() {
        defaults.set("Some Retired RawValue", forKey: AppGroup.Keys.selectedMethod)
        ConsequenceTelemetry.recordSessionStart(defaults: defaults)
        XCTAssertEqual(ConsequenceTelemetry.localCount(.armed, method: nil, defaults: defaults), 1)
    }
}
