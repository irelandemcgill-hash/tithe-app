import FamilyControls
import XCTest
@testable import Tithe

/// SEAM: WatchSessionBridge.canStartRemotely → TitheApp.onStartRequest.
///
/// Three consecutive audit findings lived at this exact boundary. Each time, the
/// predicate and the handler asked a SHORTER question than "can this selection
/// actually raise a shield?":
///
///   1. NAMES vs TOKENS (P0-1): saved app *names* lit up Begin; the handler needs
///      FamilyActivitySelection tokens and had none. Fully-consequenced session,
///      zero apps blocked.
///   2. PRESENT vs DECODES: the P0-1 fix checked only that `blockedAppsData` had
///      bytes. Corrupt or stale bytes are "present" but don't decode — same shape,
///      narrower window.
///   3. DECODES vs HAS-SOMETHING-TO-SHIELD: an empty `FamilyActivitySelection`
///      decodes cleanly and shields nothing. Deselecting every app in Setup
///      (SessionSetupView's `.onChange`) persists exactly that, unguarded.
///
/// `BlockedApps.persistedSelection` is now the one place that answers "is there
/// something to shield?" — `canStartRemotely` and `onStartRequest` both read it,
/// so a fourth disagreement at this seam is no longer possible by construction.
/// This file exercises that shared answer through the predicate.
///
/// LIMITATION: `FamilyActivitySelection`'s tokens are opaque handles issued by the
/// Screen Time daemon — they cannot be synthesized in a unit test process, only
/// chosen by a real `FamilyActivityPicker` on a real device. This file can
/// therefore only assert the NEGATIVE space (every way Begin must stay off); it
/// cannot construct the positive case (a real, non-empty selection that makes
/// Begin come on). That path is covered manually: `.planning/QA-RUNSHEET-BUILD27.md`,
/// Leg E ("The watch"), steps 16–17.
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

    /// No bytes persisted in `blockedAppsData` at all — the state after every
    /// completed session (`clearActiveSession` deletes that key), and the exact
    /// case P0-1 shipped in because saved app NAMES alone used to satisfy the
    /// old predicate even though they were never written here.
    func testBeginIsNotOfferedWhenOnlyAppNamesAreSaved() {
        SessionPreferencesStore().saveSelectedApps(["Instagram", "TikTok"])

        XCTAssertFalse(WatchSessionBridge.canStartRemotely,
                       "saved app names cannot raise shields — Begin must stay disabled")
    }

    /// Bytes are present but do not decode — the gap the P0-1 fix reopened in
    /// miniature by checking presence instead of decodability.
    func testBeginIsNotOfferedForUndecodableSelectionData() {
        AppGroup.defaults.set(Data([0x00]), forKey: AppGroup.Keys.blockedAppsData)

        XCTAssertFalse(WatchSessionBridge.canStartRemotely,
                       "Begin must not be offered for a selection the handler cannot decode")
    }

    /// A valid, decodable selection with nothing chosen — the gap this fix closes.
    /// Reachable in production: SessionSetupView persists whatever the picker
    /// returns, unguarded, so deselecting every app overwrites a good selection
    /// with exactly this.
    func testBeginIsNotOfferedForASelectionWithNothingToShield() {
        let encoded = try! JSONEncoder().encode(FamilyActivitySelection())
        AppGroup.defaults.set(encoded, forKey: AppGroup.Keys.blockedAppsData)

        XCTAssertFalse(WatchSessionBridge.canStartRemotely,
                       "an empty selection decodes cleanly but shields nothing — Begin must stay disabled")
    }
}
