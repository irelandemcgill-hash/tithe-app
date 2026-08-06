import XCTest
@testable import Tithe

// MARK: - WatchStartGuardTests
//
// Pins the P0-1 fix (audit 2026-08-06). The watch may REQUEST a session start,
// but the phone can only honour it with a persisted FamilyActivitySelection —
// app *names* are display strings and cannot raise a shield.
//
// The defect: `canStartRemotely` accepted saved app names, so the watch's Begin
// lit up in a state where the start handler had no tokens. It fell through to a
// names-only overload that applied no shields, started no monitoring, and wrote
// neither `blockedAppsData` nor `sessionIsActive` — while starting the clock and
// arming the full consequence. Because `clearActiveSession()` deletes
// `blockedAppsData` at the end of EVERY session, this was the state every wrist
// start after the first landed in: real countdown, real stake, zero apps blocked.

@MainActor
final class WatchStartGuardTests: XCTestCase {

    override func setUp() {
        super.setUp()
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockedAppsData)
    }

    override func tearDown() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockedAppsData)
        super.tearDown()
    }

    /// Saved app names must NOT qualify. This is the exact state left behind by
    /// every completed session, and the one the old predicate green-lit.
    func testCanStartRemotely_isFalse_whenOnlyAppNamesAreSaved() {
        SessionPreferencesStore().saveSelectedApps(["Instagram", "TikTok"])

        XCTAssertFalse(
            WatchSessionBridge.canStartRemotely,
            "Saved app names cannot raise shields — Begin must stay disabled rather than start an unprotected, consequenced session"
        )
    }

    /// A persisted selection is the only qualifying state.
    func testCanStartRemotely_isTrue_onlyWithPersistedSelection() {
        XCTAssertFalse(WatchSessionBridge.canStartRemotely,
                       "precondition: no selection persisted")

        AppGroup.defaults.set(Data([0x00]), forKey: AppGroup.Keys.blockedAppsData)

        XCTAssertTrue(WatchSessionBridge.canStartRemotely,
                      "a persisted selection is what makes a remote start honourable")
    }

    /// The predicate that lights up Begin and the handler that services it must
    /// agree: whenever Begin is offered, the start has tokens to shield with.
    /// The handler's own guard is in TitheApp's `onStartRequest`; this asserts the
    /// shared precondition both sides read.
    func testBeginAvailabilityMatchesWhatTheStartHandlerRequires() {
        SessionPreferencesStore().saveSelectedApps(["Instagram"])

        let handlerWouldStart = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData) != nil
        XCTAssertEqual(
            WatchSessionBridge.canStartRemotely, handlerWouldStart,
            "Begin must never be offered in a state the start handler will refuse"
        )
    }
}
