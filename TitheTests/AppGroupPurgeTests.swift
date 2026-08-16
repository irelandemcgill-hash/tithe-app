import XCTest
@testable import Tithe

final class AppGroupPurgeTests: XCTestCase {

    private func freshDefaults() -> UserDefaults {
        let name = "tithe.tests.purge.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    /// THE pin of this design. If the implementation ever regresses to
    /// enumerating `AppGroup.Keys`, this invented key survives and this test
    /// fails by name.
    func testAKeyNobodyHasEverHeardOfIsPurged() {
        let defaults = freshDefaults()
        defaults.set("something", forKey: "tithe.some.future.feature")

        AppGroupPurge.everything(in: defaults)

        XCTAssertNil(defaults.object(forKey: "tithe.some.future.feature"),
                     "the sweep reads the live suite, not a list — a key nobody remembered is deleted anyway")
    }

    /// `schedulePrefix` keys are built at runtime from schedule IDs. No static
    /// enumeration can ever name them, so an enumeration leaves a member's
    /// schedules standing after deletion.
    func testADynamicScheduleKeyIsPurged() {
        let defaults = freshDefaults()
        let dynamicKey = AppGroup.Keys.schedulePrefix + UUID().uuidString
        defaults.set("payload", forKey: dynamicKey)

        AppGroupPurge.everything(in: defaults)

        XCTAssertNil(defaults.object(forKey: dynamicKey),
                     "runtime-constructed keys are exactly what a list cannot cover")
    }

    func testMemberDataKeysArePurged() {
        let defaults = freshDefaults()
        defaults.set("history", forKey: AppGroup.Keys.sessionHistory)
        defaults.set("presets", forKey: AppGroup.Keys.presets)
        defaults.set("Ally Savings", forKey: AppGroup.Keys.destinationName)
        defaults.set("intents", forKey: AppGroup.Keys.declaredIntents)

        AppGroupPurge.everything(in: defaults)

        for key in [AppGroup.Keys.sessionHistory, AppGroup.Keys.presets,
                    AppGroup.Keys.destinationName, AppGroup.Keys.declaredIntents] {
            XCTAssertNil(defaults.object(forKey: key),
                         "\(key) is named in the deletion dialog's promise or is member-typed")
        }
    }

    func testNothingOutsideTheTithePrefixIsTouched() {
        let defaults = freshDefaults()
        defaults.set("keep me", forKey: "com.apple.something")
        defaults.set("keep me too", forKey: "unrelated")
        defaults.set("go", forKey: AppGroup.Keys.sessionHistory)

        AppGroupPurge.everything(in: defaults)

        XCTAssertEqual(defaults.string(forKey: "com.apple.something"), "keep me",
                       "the suite inherits global-domain values — the sweep must not reach outside the app's own data")
        XCTAssertEqual(defaults.string(forKey: "unrelated"), "keep me too")
        XCTAssertNil(defaults.object(forKey: AppGroup.Keys.sessionHistory))
    }

    func testPurgingAnAlreadyEmptySuiteIsHarmless() {
        let defaults = freshDefaults()
        AppGroupPurge.everything(in: defaults)
        XCTAssertTrue(AppGroupPurge.remainingTitheKeys(in: defaults).isEmpty)
    }
}
