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

    // MARK: - Purge coverage + legacy-key migration (2026-08-29)
    //
    // `AppGroupPurge.everything()` sweeps by the literal `tithe.` prefix — a
    // generic sweep, not a maintained key list (see its doc comment). The
    // July 2026 shapes of `lastFiredKey` and the local counter keys carried
    // no such prefix, so both survived account deletion, violating the
    // founder ruling "nothing survives account deletion" (2026-08-13). The
    // funnel keys added 2026-08-29 shipped correctly prefixed and pinned
    // this in `testPendingBufferAndCompleteMarkerAreSweptByAppGroupPurge`;
    // these tests close the same gap for the older keys, plus the one-time
    // read-old/write-new/delete-old migration that keeps a July member's
    // counters and armed-vs-rearmed gating intact across the rekey.

    func testMarkerAndEveryLocalKeyCarryTheTithePrefix() {
        XCTAssertTrue(ConsequenceTelemetry.lastFiredKey.hasPrefix(AppGroupPurge.prefix),
                      "lastFiredKey must be purge-visible: \(ConsequenceTelemetry.lastFiredKey)")
        for event: ConsequenceTelemetry.Event in [.armed, .fired, .rearmed, .settled, .owed] {
            for method: TitheMethod? in [.future, .cause, .wellbeing, nil] {
                let key = ConsequenceTelemetry.localKey(event, method)
                XCTAssertTrue(key.hasPrefix(AppGroupPurge.prefix),
                              "counter key must be purge-visible: \(key)")
            }
        }
    }

    func testCountersAndMarkerAreSweptByAppGroupPurge() {
        ConsequenceTelemetry.recordFired(method: .cause, defaults: defaults)
        XCTAssertEqual(ConsequenceTelemetry.localCount(.fired, method: .cause, defaults: defaults), 1, "sanity: counted")
        XCTAssertNotNil(defaults.object(forKey: ConsequenceTelemetry.lastFiredKey), "sanity: marker set")

        AppGroupPurge.everything(in: defaults)

        XCTAssertEqual(ConsequenceTelemetry.localCount(.fired, method: .cause, defaults: defaults), 0,
                       "counters must not survive account deletion")
        XCTAssertNil(defaults.object(forKey: ConsequenceTelemetry.lastFiredKey),
                     "the fired marker must not survive account deletion")
    }

    /// The legacy literals are hardcoded here on purpose — they pin the
    /// exact shapes the July 2026 build persisted, independent of whatever
    /// constants the implementation now uses.
    func testLegacyUnprefixedCountersMigrateAdditivelyOnFirstRecord() {
        defaults.set(3, forKey: "telemetry.fired.cause")
        defaults.set(2, forKey: "telemetry.armed.none")
        // A count already sitting under the new key (unreachable in the
        // normal flow, since every entry point migrates first — but the
        // migration must be safe against it, not silently destructive).
        defaults.set(1, forKey: ConsequenceTelemetry.localKey(.fired, .cause))

        ConsequenceTelemetry.record(.fired, method: .cause, defaults: defaults)

        XCTAssertEqual(ConsequenceTelemetry.localCount(.fired, method: .cause, defaults: defaults), 5,
                       "legacy 3 + pre-existing 1 + this increment = 5; the merge is additive, never a clobber")
        XCTAssertEqual(ConsequenceTelemetry.localCount(.armed, method: nil, defaults: defaults), 2,
                       "every legacy counter migrates, not just the one being written")
        XCTAssertNil(defaults.object(forKey: "telemetry.fired.cause"), "legacy key must be deleted after migration")
        XCTAssertNil(defaults.object(forKey: "telemetry.armed.none"), "legacy key must be deleted after migration")
    }

    func testLocalCountReadsMigrateLegacyKeys() {
        defaults.set(5, forKey: "telemetry.settled.future")
        XCTAssertEqual(ConsequenceTelemetry.localCount(.settled, method: .future, defaults: defaults), 5)
        XCTAssertNil(defaults.object(forKey: "telemetry.settled.future"))
    }

    /// Silent-failure-hunter finding (2026-08-29, CRITICAL): the migration
    /// runs lazily from telemetry call sites, so a member who updates and
    /// deletes their account BEFORE any telemetry entry point fires would
    /// still have the legacy unprefixed keys sitting outside the purge's
    /// prefix sweep. The purge itself must therefore migrate first — this
    /// seeds legacy keys and calls ONLY the purge, no telemetry API.
    func testPurgeSweepsLegacyKeysWithoutAnyPriorTelemetryCall() {
        defaults.set(Date(), forKey: "telemetry.lastFiredAt")
        defaults.set(7, forKey: "telemetry.fired.cause")

        AppGroupPurge.everything(in: defaults)

        XCTAssertNil(defaults.object(forKey: "telemetry.lastFiredAt"),
                     "a legacy marker must not survive account deletion even when no telemetry call ever migrated it")
        XCTAssertNil(defaults.object(forKey: "telemetry.fired.cause"),
                     "a legacy counter must not survive account deletion even when no telemetry call ever migrated it")
    }

    /// The armed/rearmed gate reads the marker — a fire recorded by the
    /// July build under the legacy key must still yield exactly one
    /// rearmed on the first post-update session start.
    func testLegacyLastFiredMarkerStillGatesRearmedAfterMigration() {
        defaults.set(Date(), forKey: "telemetry.lastFiredAt")

        ConsequenceTelemetry.recordSessionStart(defaults: defaults)
        XCTAssertEqual(ConsequenceTelemetry.localCount(.rearmed, method: nil, defaults: defaults), 1,
                       "a legacy-key fire must still be seen by the rearmed gate")
        XCTAssertNil(defaults.object(forKey: "telemetry.lastFiredAt"), "legacy marker must be deleted after migration")

        ConsequenceTelemetry.recordSessionStart(defaults: defaults)
        XCTAssertEqual(ConsequenceTelemetry.localCount(.armed, method: nil, defaults: defaults), 1,
                       "the migrated marker is consumed exactly once")
        XCTAssertEqual(ConsequenceTelemetry.localCount(.rearmed, method: nil, defaults: defaults), 1)
    }
}
