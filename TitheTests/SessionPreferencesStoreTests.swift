import XCTest
@testable import Tithe

final class SessionPreferencesStoreTests: XCTestCase {

    var store: SessionPreferencesStore!

    override func setUp() {
        super.setUp()
        store = SessionPreferencesStore()
        store.clear()
    }

    override func tearDown() {
        store.clear()
        store = nil
        super.tearDown()
    }

    // MARK: - Duration Tests

    func testPersistAndReloadDuration() {
        store.saveDuration(45)
        XCTAssertEqual(store.loadDuration(), 45)
    }

    func testNilWhenAbsent_duration() {
        XCTAssertNil(store.loadDuration(), "loadDuration() must return nil (not 0) when never saved")
    }

    // MARK: - Selected Apps Tests

    func testPersistAndReloadApps() {
        store.saveSelectedApps(["Instagram", "TikTok"])
        let loaded = store.loadSelectedApps()
        XCTAssertEqual(loaded, ["Instagram", "TikTok"])
    }

    func testNilWhenAbsent_apps() {
        XCTAssertNil(store.loadSelectedApps(), "loadSelectedApps() must return nil (not []) when never saved")
    }

    // MARK: - Clear Tests

    func testClear() {
        store.saveDuration(30)
        store.saveSelectedApps(["Twitter"])
        store.clear()
        XCTAssertNil(store.loadDuration())
        XCTAssertNil(store.loadSelectedApps())
    }
}
