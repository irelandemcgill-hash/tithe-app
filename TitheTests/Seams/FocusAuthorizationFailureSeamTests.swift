import XCTest
import FamilyControls
@testable import Tithe

/// SEAM: a thrown `FamilyControlsError` → `FocusAuthorizationFailure` → the words
/// three surfaces show a member whose Screen Time grant did not land.
///
/// The defect this pins was a discarded value. `FocusAuthorizationService`'s
/// device catch branch read, in full, `isAuthorized = false`. The error itself was
/// dropped on the floor, which cost two things at once:
///
///   1. Every failure looked identical to every other one, so all three request
///      surfaces gave the same instruction — "Settings → Screen Time → Tithe →
///      Allow". For a member who is simply not signed into an Apple Account, that
///      instruction cannot work, and the re-authorization gate that carried it is
///      `.interactiveDismissDisabled()`. Cause-blind advice on an undismissable
///      gate is the severe form of this bug.
///   2. Nothing was logged, so a device walk that hit it left no record of WHICH
///      case fired. The founder's walk error is still undiagnosed for that reason.
///
/// WHAT THIS FILE TESTS. `FocusAuthorizationFailure.bucket(for:)` is pure — no
/// state, no I/O, no actor — so it is table-tested directly across all eight
/// `FamilyControlsError` cases in the iOS 26.2 SDK, plus a non-`FamilyControlsError`
/// control. `FocusAuthorizationPrompt.next` — the session-setup alert's state
/// transition — is pure for the same reason and tested the same way. The copy
/// layer is pinned where it is load-bearing: that the four buckets say four
/// different things, and that `.cancelled`'s joined body still equals the three
/// fragments 07b renders separately.
///
/// LIMITATIONS, so no one reads more into this file than it holds:
///   • It does not prove a thrown error reaches `bucket(for:)` at all. That call
///     lives in `requestAuthorization()`'s device-only `#else` branch, behind
///     `AuthorizationCenter.shared` — a non-injectable system singleton with no
///     seam to throw through. The throw → `lastFailure` wiring is REVIEW-ONLY.
///     What is proved is that the decision the branch delegates to is correct.
///   • It does not prove iOS throws `authorizationCanceled` when a member taps
///     "Don't Allow", or `networkError` when offline. That is Apple's behaviour on
///     a physical device; it is covered only by a device walkthrough, and the new
///     `TitheLog.auth` line exists so that walkthrough finally produces evidence.
///   • It does not test the simulator branch, which is unchanged and still treats
///     a throw as a grant. That behaviour is pinned by
///     `FocusEnforcementTests.testSimulatorGrantAuthorizesOnInit` and
///     `testSimulatorGrantSurvivesSceneRecheckAndNeverFabricatesStrikes`.
///   • It does not render any view. That the three surfaces call these functions
///     is review-only.
///   • `FocusAuthorizationPrompt.next` is pure and tested here, but the SwiftUI
///     PRESENTATION it feeds is not. That an identity-carrying optional actually
///     re-presents where a re-armed `Bool` was dropped is a property of SwiftUI's
///     presentation machinery, which no unit test in this suite drives. The state
///     transition is pinned; the binding is REVIEW-ONLY, and belongs on the
///     device-walk checklist: on a device where the grant fails, tap Begin, tap
///     Enable Access, and confirm the alert returns carrying the bucket line and
///     an Open Settings button rather than vanishing.
final class FocusAuthorizationFailureSeamTests: XCTestCase {

    // MARK: - The mapping table

    /// Every `FamilyControlsError` case in the iOS 26.2 SDK, and the bucket it
    /// must land in. Deployment target is iOS 17.0, so `authenticationMethodUnavailable`
    /// (iOS 16+) is reachable without an availability guard and is covered here.
    ///
    /// A mutant that collapses `bucket(for:)` to always-`.generic` fails five of
    /// these eight rows: the three that already expect `.generic` cannot fail it.
    func testEveryFamilyControlsErrorCaseMapsToItsBucket() {
        let table: [(FamilyControlsError, FocusAuthorizationFailure)] = [
            (.authorizationCanceled, .cancelled),
            (.restricted, .restricted),
            (.networkError, .accountOrNetwork),
            (.invalidAccountType, .accountOrNetwork),
            (.authenticationMethodUnavailable, .accountOrNetwork),
            (.unavailable, .generic),
            (.invalidArgument, .generic),
            (.authorizationConflict, .generic),
        ]

        for (error, expected) in table {
            XCTAssertEqual(
                FocusAuthorizationFailure.bucket(for: error),
                expected,
                "\(error) must bucket as \(expected)"
            )
        }
    }

    /// The single most important row, called out on its own because it is the one
    /// a well-meaning simplification deletes first: declining Apple's sheet is not
    /// a fault condition and must not wear the generic failure's words.
    ///
    /// A mutant that drops the `.cancelled` distinction fails this test and the
    /// eight-row table above. Named separately because this is the one that says
    /// WHY the row matters; the table only says the row is wrong.
    func testCancelledIsDistinctFromGeneric() {
        let cancelled = FocusAuthorizationFailure.bucket(for: FamilyControlsError.authorizationCanceled)

        XCTAssertEqual(cancelled, .cancelled)
        XCTAssertNotEqual(cancelled, .generic, "A declined sheet is not an error state")
    }

    /// The actionable buckets must stay actionable. A mutant that folds `.restricted`
    /// or `.accountOrNetwork` into `.generic` sends the member to a Settings pane
    /// that cannot resolve their cause.
    func testActionableBucketsDoNotCollapseIntoGeneric() {
        XCTAssertEqual(FocusAuthorizationFailure.bucket(for: FamilyControlsError.restricted), .restricted)
        XCTAssertEqual(FocusAuthorizationFailure.bucket(for: FamilyControlsError.networkError), .accountOrNetwork)
        XCTAssertEqual(FocusAuthorizationFailure.bucket(for: FamilyControlsError.invalidAccountType), .accountOrNetwork)
    }

    /// An unrecognized error is never reported as something more specific than it
    /// is. This is the contract that keeps a future SDK case, or any unrelated
    /// thrown value, from inheriting another bucket's instruction by accident.
    func testNonFamilyControlsErrorMapsToGeneric() {
        struct ArbitraryError: Error {}

        XCTAssertEqual(FocusAuthorizationFailure.bucket(for: ArbitraryError()), .generic)
        XCTAssertEqual(
            FocusAuthorizationFailure.bucket(for: NSError(domain: "com.example", code: 42)),
            .generic
        )
    }

    // MARK: - Diagnostics

    /// The log line's whole purpose is answering "which case fired" after a device
    /// walk. If `diagnosticName` stopped reporting the SDK case, the Console
    /// capture would go back to being useless without the failure being visible.
    func testDiagnosticNameReportsTheSDKCaseName() {
        XCTAssertEqual(
            FocusAuthorizationFailure.diagnosticName(for: FamilyControlsError.networkError),
            "networkError"
        )
        XCTAssertEqual(
            FocusAuthorizationFailure.diagnosticName(for: FamilyControlsError.authorizationCanceled),
            "authorizationCanceled"
        )
    }

    /// Non-`FamilyControlsError` values still name themselves, so a generic bucket
    /// in the log is distinguishable from an unrecognized throw.
    func testDiagnosticNameReportsTypeForNonFamilyControlsError() {
        struct ArbitraryError: Error {}

        XCTAssertEqual(
            FocusAuthorizationFailure.diagnosticName(for: ArbitraryError()),
            "ArbitraryError"
        )
    }

    /// The bucket travels in the log beside the case name; both must be readable.
    func testEveryBucketHasADistinctLogName() {
        let names = [
            FocusAuthorizationFailure.cancelled.logName,
            FocusAuthorizationFailure.restricted.logName,
            FocusAuthorizationFailure.accountOrNetwork.logName,
            FocusAuthorizationFailure.generic.logName,
        ]

        XCTAssertEqual(Set(names).count, 4, "Log names must not collide")
    }

    // MARK: - Copy

    /// Four buckets exist to say four different things. If any two collapsed, the
    /// mapping would still be correct and the member would still be misdirected,
    /// which is the failure mode this whole change exists to remove.
    func testEveryBucketRendersDistinctCopy() {
        let buckets: [FocusAuthorizationFailure] = [.cancelled, .restricted, .accountOrNetwork, .generic]

        let headlines = buckets.map { CopyBank.ScreenTimeFailure.headline(for: $0) }
        let bodies = buckets.map { CopyBank.ScreenTimeFailure.body(for: $0) }
        let lines = buckets.map { CopyBank.ScreenTimeFailure.line(for: $0) }

        XCTAssertEqual(Set(headlines).count, 4, "Each bucket needs its own headline")
        XCTAssertEqual(Set(bodies).count, 4, "Each bucket needs its own body")
        XCTAssertEqual(Set(lines).count, 4, "Each bucket needs its own one-line form")
    }

    /// The Settings path must differ where the cause differs. Sending a member who
    /// is not signed in to the Screen Time pane is the original defect in miniature.
    func testSettingsHintPointsAtTheBucketsActualCause() {
        XCTAssertEqual(
            CopyBank.ScreenTimeFailure.settingsHint(for: .restricted),
            "Settings → Screen Time → Content & Privacy Restrictions"
        )
        XCTAssertEqual(
            CopyBank.ScreenTimeFailure.settingsHint(for: .accountOrNetwork),
            "Settings → Apple Account"
        )
        XCTAssertNotEqual(
            CopyBank.ScreenTimeFailure.settingsHint(for: .accountOrNetwork),
            CopyBank.ScreenTimeFailure.settingsHint(for: .cancelled),
            "A sign-in failure must not be sent to the Screen Time pane"
        )
    }

    /// 07b renders `.cancelled`'s body as three fragments so the middle one can
    /// carry the oxblood accent; `body(for:)` returns the joined form for every
    /// other consumer. This pins the two representations together so an edit to
    /// one cannot silently diverge from the other.
    func testCancelledBodyJoinMatchesItsFragments() {
        XCTAssertEqual(
            CopyBank.ScreenTimeFailure.body(for: .cancelled),
            CopyBank.ScreenTimeFailure.cancelledBodyLead
                + CopyBank.ScreenTimeFailure.cancelledBodyAccent
                + CopyBank.ScreenTimeFailure.cancelledBodyTail
        )
    }

    /// `.cancelled` carried 07b's shipped words verbatim under a byte-identical
    /// preservation rule. UI spec §6 (2026-08-11) supersedes it: "hold" is retired
    /// product language, so the headline is the spec's own recommended direction
    /// and the lead no longer restates it. The pin stays a pin — this is a
    /// deliberate update to it, not its removal, and the cause-specific buckets
    /// below are untouched.
    ///
    /// PIN UPDATE (core-loop rebuild Task 11, spec §5 vocabulary completion):
    /// "...protect your window." → "...protect your time." — the last
    /// member-facing "window" string on the permission surfaces. Also pinned
    /// in `CoreLoopCopyTests.testScreenTimePermissionLineNoLongerSaysWindow`.
    func testCancelledCopyMatchesTheSpecDirection() {
        XCTAssertEqual(
            CopyBank.ScreenTimeFailure.headline(for: .cancelled),
            "Tithe needs Screen Time access to protect your time."
        )
        XCTAssertFalse(
            CopyBank.ScreenTimeFailure.body(for: .cancelled)
                .localizedCaseInsensitiveContains("hold"),
            "§6 retires 'hold' from this screen's language, body included"
        )
        XCTAssertEqual(
            CopyBank.ScreenTimeFailure.body(for: .cancelled),
            "Screen Time permission is what lets Tithe shield the apps you choose while a session runs. No access, no commitment, and nothing charged."
        )
        XCTAssertEqual(
            CopyBank.ScreenTimeFailure.settingsHint(for: .cancelled),
            "Settings → Screen Time → Tithe → Allow"
        )
        XCTAssertEqual(
            CopyBank.ScreenTimeFailure.line(for: .cancelled),
            CopyBank.ScreenTimeGate.errorLine
        )
    }

    /// Before any attempt the session-setup alert has no failure to report, so it
    /// states why the permission is needed rather than inventing a fault.
    func testAlertMessageStatesTheNeedBeforeAnyAttempt() {
        XCTAssertEqual(
            CopyBank.ScreenTimeFailure.alertMessage(for: .explain),
            CopyBank.ScreenTimeGate.body
        )
    }

    /// After a failure the alert carries the reason and the matching next step.
    /// This is the string that closed the silent Begin loop.
    func testAlertMessageCarriesTheFailureAfterAnAttempt() {
        XCTAssertEqual(
            CopyBank.ScreenTimeFailure.alertMessage(for: .failed(.accountOrNetwork)),
            CopyBank.ScreenTimeFailure.line(for: .accountOrNetwork)
        )
        XCTAssertNotEqual(
            CopyBank.ScreenTimeFailure.alertMessage(for: .failed(.accountOrNetwork)),
            CopyBank.ScreenTimeFailure.alertMessage(for: .explain)
        )
    }

    // MARK: - The prompt transition

    /// A landed grant presents nothing. If this returned a prompt, a member who
    /// just succeeded would be handed an alert about a failure that did not happen.
    func testPromptTransitionPresentsNothingAfterASuccessfulGrant() {
        XCTAssertNil(
            FocusAuthorizationPrompt.next(isAuthorized: true, lastFailure: nil)
        )
        // A stale failure from an earlier attempt must not resurrect the alert
        // once the grant has landed.
        XCTAssertNil(
            FocusAuthorizationPrompt.next(isAuthorized: true, lastFailure: .restricted)
        )
    }

    /// Unauthorized with nothing having failed yet is the first ask: say why the
    /// permission is needed, do not report a fault that has not occurred.
    func testPromptTransitionExplainsBeforeAnythingHasFailed() {
        XCTAssertEqual(
            FocusAuthorizationPrompt.next(isAuthorized: false, lastFailure: nil),
            .explain
        )
    }

    /// The transition that closes the silent loop: after a failed attempt the
    /// prompt carries the bucket, which is what makes the next presentation say
    /// something the previous one did not.
    ///
    /// A mutant that returns `.explain` unconditionally fails this test, and the
    /// member is back to an alert that repeats itself with no new information.
    func testPromptTransitionCarriesTheFailureBucket() {
        let buckets: [FocusAuthorizationFailure] = [.cancelled, .restricted, .accountOrNetwork, .generic]

        for bucket in buckets {
            XCTAssertEqual(
                FocusAuthorizationPrompt.next(isAuthorized: false, lastFailure: bucket),
                .failed(bucket),
                "A failed attempt must carry \(bucket) into the prompt"
            )
            XCTAssertNotEqual(
                FocusAuthorizationPrompt.next(isAuthorized: false, lastFailure: bucket),
                .explain,
                "A failed attempt must not repeat the pre-attempt explanation"
            )
        }
    }

    // MARK: - Published state

    /// A freshly constructed service reports no failure. The surfaces branch on
    /// `lastFailure != nil`, so a non-nil default would show a failure to a member
    /// who has not yet asked for anything.
    @MainActor
    func testFreshServiceReportsNoFailure() {
        let defaults = UserDefaults(suiteName: "test.focusAuthFailure.\(UUID().uuidString)")!
        let service = FocusAuthorizationService(defaults: defaults)

        XCTAssertNil(service.lastFailure)
    }
}
