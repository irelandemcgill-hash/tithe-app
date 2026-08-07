import XCTest
@testable import Tithe

/// SEAM: watch bridge → SessionService.
///
/// This boundary shipped audit P0-1: `canStartRemotely` accepted saved app NAMES,
/// so Begin lit up in a state where the start handler had no FamilyActivitySelection
/// tokens to shield with. It fell through to an overload that applied no shields,
/// started no monitoring, and wrote no `sessionIsActive` — while starting the clock
/// and arming the full consequence. Because `clearActiveSession()` deletes
/// `blockedAppsData` at the end of every session, that was the state EVERY wrist
/// start after the first landed in.
///
/// Unit tests passed throughout. The bug was in the agreement between two components.
@MainActor
final class WatchStartSeamTests: XCTestCase {

    override func setUp() {
        super.setUp()
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockedAppsData)
        SessionPreferencesStore().clear()
    }

    override func tearDown() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockedAppsData)
        SessionPreferencesStore().clear()
        super.tearDown()
    }

    /// The invariant: Begin is offered only when the start handler can honour it.
    func testBeginAvailabilityNeverExceedsWhatTheStartHandlerCanHonour() {
        SessionPreferencesStore().saveSelectedApps(["Instagram", "TikTok"])

        let beginIsOffered = WatchSessionBridge.canStartRemotely
        let handlerCanStart = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData) != nil

        XCTAssertFalse(beginIsOffered,
                       "saved app names cannot raise shields — Begin must stay disabled")
        XCTAssertEqual(beginIsOffered, handlerCanStart,
                       "the two sides of this seam must agree in every state")
    }

    /// The same invariant in the qualifying state.
    func testBeginAndHandlerAgreeWhenASelectionIsPersisted() {
        XCTAssertFalse(WatchSessionBridge.canStartRemotely,
                       "precondition: nothing persisted yet — Begin must not be offered")

        AppGroup.defaults.set(Data([0x00]), forKey: AppGroup.Keys.blockedAppsData)

        let beginIsOffered = WatchSessionBridge.canStartRemotely
        let handlerCanStart = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData) != nil

        XCTAssertTrue(beginIsOffered)
        XCTAssertEqual(beginIsOffered, handlerCanStart)
    }
}
