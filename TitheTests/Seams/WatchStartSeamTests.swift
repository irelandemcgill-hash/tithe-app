import FamilyControls
import XCTest
@testable import Tithe

/// SEAM: WatchSessionBridge.canStartRemotely → TitheApp.onStartRequest.
///
/// This boundary shipped audit P0-1: `canStartRemotely` accepted saved app NAMES,
/// so Begin lit up in a state where the start handler had no FamilyActivitySelection
/// tokens to shield with. It fell through to an overload that applied no shields,
/// started no monitoring, and wrote no `sessionIsActive` — while starting the clock
/// and arming the full consequence. Because `clearActiveSession()` deletes
/// `blockedAppsData` at the end of every session, that was the state EVERY wrist
/// start after the first landed in.
///
/// The fix for that bug then reintroduced the same shape in miniature: the predicate
/// checked that `blockedAppsData` was merely PRESENT, while the handler requires it to
/// DECODE. Corrupt or stale bytes satisfied "present" but not "decodes" — Begin lit up,
/// the handler refused. `testBeginIsNotOfferedForUndecodableSelectionData` pins that.
///
/// Unit tests passed throughout both incidents. The bug was in the agreement between
/// two components.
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

    /// What the start handler actually requires: a selection that DECODES.
    /// Deliberately mirrors TitheApp.onStartRequest rather than the predicate,
    /// so this test compares two independent answers instead of one answer twice.
    private var handlerCanHonourAStart: Bool {
        guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData) else {
            return false
        }
        return (try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)) != nil
    }

    /// The invariant: Begin is offered only when the start handler can honour it.
    func testBeginAvailabilityNeverExceedsWhatTheStartHandlerCanHonour() {
        SessionPreferencesStore().saveSelectedApps(["Instagram", "TikTok"])

        let beginIsOffered = WatchSessionBridge.canStartRemotely

        XCTAssertFalse(beginIsOffered,
                       "saved app names cannot raise shields — Begin must stay disabled")
        XCTAssertEqual(beginIsOffered, handlerCanHonourAStart,
                       "the two sides of this seam must agree in every state")
    }

    /// The same invariant in the qualifying state.
    func testBeginAndHandlerAgreeWhenASelectionIsPersisted() {
        XCTAssertFalse(WatchSessionBridge.canStartRemotely,
                       "precondition: nothing persisted yet — Begin must not be offered")

        let encoded = try! JSONEncoder().encode(FamilyActivitySelection())
        AppGroup.defaults.set(encoded, forKey: AppGroup.Keys.blockedAppsData)

        let beginIsOffered = WatchSessionBridge.canStartRemotely

        XCTAssertTrue(beginIsOffered)
        XCTAssertEqual(beginIsOffered, handlerCanHonourAStart)
    }

    /// Corrupt bytes are present but undecodable. The predicate must not offer
    /// Begin for a start the handler will refuse.
    func testBeginIsNotOfferedForUndecodableSelectionData() {
        AppGroup.defaults.set(Data([0x00]), forKey: AppGroup.Keys.blockedAppsData)

        XCTAssertFalse(handlerCanHonourAStart, "precondition: these bytes do not decode")
        XCTAssertFalse(WatchSessionBridge.canStartRemotely,
                       "Begin must not be offered for a selection the handler cannot decode")
    }
}
