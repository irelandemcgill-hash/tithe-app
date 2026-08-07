import XCTest
@testable import Tithe

/// SEAM: `tithe://` URL → `TitheApp.handleDeepLink` → `ConsequenceService`.
///
/// Audit P0-2 lived exactly here, in the agreement between the router and the
/// service — not inside either one:
///
/// `handleDeepLink` decided the Every.org donation route inline and gated it on
/// `consequencePhase == .awaitingDonation`. Only `triggerCharity` ever sets that
/// phase, and it is `private(set)` on ConsequenceService. Ledger settlements are
/// driven by SettlementService, which therefore cannot set it — so EVERY
/// settlement fell through to the `default` branch, `markingSettled` never ran,
/// and the member paid Every.org while their record stayed `.owed`. The ledger
/// then invited them to pay the same obligation again.
///
/// A unit test for the handler existed and passed the entire time it was broken,
/// because it called `consequenceService.handleDonationComplete()` directly and
/// never went through the router. Testing the two halves separately is what let
/// them disagree.
///
/// `handleDeepLink` is private on a SwiftUI `App` and unreachable from a test
/// process, so both halves of the decision were extracted into types that are
/// reachable. This file pins all three parts, kept together deliberately —
/// splitting them across files would re-create the very arrangement described
/// above, where each half passes alone and the agreement between them is what
/// breaks:
///
///   1. ROUTING (`DeepLinkRoute`) — a `tithe://` URL maps to the right
///      destination. A pure function of the URL.
///   2. FORWARDING (`DeepLinkDispatcher`) — a routed URL reaches its handler,
///      always, and `.plaidOAuth` receives the URL intact. The dispatcher holds
///      closures rather than services, so the P0-2 gate (`where
///      consequenceService.consequencePhase == .awaitingDonation`) has no state
///      to read there and does not compile.
///   3. SETTLEMENT (`ConsequenceService.handleDonationComplete`) — the
///      settlement happens with `consequencePhase` at something other than
///      `.awaitingDonation`. The invariant P0-2 violated.
///
/// LIMITATION: what remains uncovered is the wiring itself — that
/// `handleDeepLink` constructs the dispatcher with the *right* three closures,
/// and that `.onOpenURL` calls `handleDeepLink` at all. That is now three
/// closure references and a call, with no service state in scope to gate on, so
/// re-introducing P0-2 means visibly reaching past the seam rather than adding
/// a `where` clause. Reaching past it is still possible; only exercising the
/// real app against a real `tithe://` redirect would catch it.
@MainActor
final class DeepLinkRouterSeamTests: XCTestCase {

    private var testDefaults: UserDefaults!
    private var consequenceStore: ConsequenceStore!

    private static let suiteName = "test.deeplink.router.seam"

    override func setUp() {
        super.setUp()
        testDefaults = UserDefaults(suiteName: Self.suiteName)
        testDefaults.removePersistentDomain(forName: Self.suiteName)
        consequenceStore = ConsequenceStore(defaults: testDefaults)
        clearAppGroupConsequenceKeys()
    }

    override func tearDown() {
        testDefaults.removePersistentDomain(forName: Self.suiteName)
        clearAppGroupConsequenceKeys()
        testDefaults = nil
        consequenceStore = nil
        super.tearDown()
    }

    /// ConsequenceService reads these from the REAL App Group, not from the
    /// injected store, so they must be purged around every test in this file.
    private func clearAppGroupConsequenceKeys() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.consequenceTriggeredSessionId)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.settlingRecordId)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.awaitingDonationSince)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.awaitingDonationAmount)
    }

    // MARK: - Routing

    /// The success redirect Every.org is handed in `DonationService`'s
    /// `success_url`. Routing it wrong is what P0-2 cost money on.
    func testDonationCompleteURLRoutes() {
        XCTAssertEqual(DeepLinkRoute(url: URL(string: "tithe://donation-complete")!),
                       .donationComplete,
                       "tithe://donation-complete is Every.org's success redirect — it must reach the donation-complete handler")
    }

    /// Every.org's `exit_url` — the member backed out without giving.
    func testDonationExitURLRoutes() {
        XCTAssertEqual(DeepLinkRoute(url: URL(string: "tithe://donation-exit")!),
                       .donationExit,
                       "tithe://donation-exit means the member abandoned the flow — the obligation must stay outstanding, not silently settle")
    }

    /// Plaid's OAuth return leg. Misrouting it strands a half-linked bank
    /// account, which is the rail a `.future` consequence moves money on.
    func testPlaidOAuthURLRoutes() {
        XCTAssertEqual(DeepLinkRoute(url: URL(string: "tithe://plaid-oauth")!),
                       .plaidOAuth,
                       "tithe://plaid-oauth is Plaid's OAuth return — it must reach BankConnectionService")
    }

    /// An unrecognized host on our own scheme must produce no route at all.
    /// `handleDeepLink` breaks on nil, so a typo'd or future host is inert
    /// rather than falling into a money handler.
    func testUnknownTitheHostDoesNotRoute() {
        XCTAssertNil(DeepLinkRoute(url: URL(string: "tithe://unknown")!),
                     "an unrecognized tithe:// host must not resolve to any handler")
    }

    /// Universal links reach the app through `handleUniversalLink`, a separate
    /// path with its own `https` host and path-component rules. `DeepLinkRoute`
    /// must decline them outright — a scheme check that let `https` through
    /// would give two handlers a claim on the same URL.
    func testHTTPSURLDoesNotRoute() {
        XCTAssertNil(DeepLinkRoute(url: URL(string: "https://example.com")!),
                     "only the tithe:// scheme is this router's business — https belongs to handleUniversalLink")
    }

    // MARK: - Forwarding

    /// Records which handler `DeepLinkDispatcher` actually called. Counting all
    /// three per case is the point: P0-2 was not a wrong-handler bug, it was a
    /// NO-handler bug, and only asserting the other two stayed at zero
    /// distinguishes "forwarded correctly" from "forwarded twice" or
    /// "forwarded to the wrong money path".
    private struct DispatchLog {
        var donationComplete = 0
        var donationExit = 0
        var plaidOAuth = 0
        var plaidOAuthURLs: [URL] = []
    }

    /// Builds a dispatcher writing into `box`. Mirrors the construction in
    /// `TitheApp.handleDeepLink`, minus the services.
    private func makeDispatcher(into box: LogBox) -> DeepLinkDispatcher {
        DeepLinkDispatcher(
            onDonationComplete: { box.log.donationComplete += 1 },
            onDonationExit: { box.log.donationExit += 1 },
            onPlaidOAuth: { url in
                box.log.plaidOAuth += 1
                box.log.plaidOAuthURLs.append(url)
            }
        )
    }

    /// Reference box so the three closures share one log.
    private final class LogBox {
        var log = DispatchLog()
    }

    func testDispatchDonationCompleteCallsOnlyThatHandler() {
        let box = LogBox()
        makeDispatcher(into: box).dispatch(URL(string: "tithe://donation-complete")!)

        XCTAssertEqual(box.log.donationComplete, 1,
                       "the success redirect must reach handleDonationComplete exactly once — P0-2 was this call never happening")
        XCTAssertEqual(box.log.donationExit, 0,
                       "a completed donation must not also fire the exit handler")
        XCTAssertEqual(box.log.plaidOAuth, 0,
                       "a donation redirect must never reach the bank-linking path")
    }

    func testDispatchDonationExitCallsOnlyThatHandler() {
        let box = LogBox()
        makeDispatcher(into: box).dispatch(URL(string: "tithe://donation-exit")!)

        XCTAssertEqual(box.log.donationExit, 1,
                       "backing out of Every.org must reach handleDonationExit exactly once")
        XCTAssertEqual(box.log.donationComplete, 0,
                       "an abandoned donation must never fire the completion handler — that would settle an obligation no money was paid on")
        XCTAssertEqual(box.log.plaidOAuth, 0,
                       "a donation redirect must never reach the bank-linking path")
    }

    func testDispatchPlaidOAuthCallsOnlyThatHandler() {
        let box = LogBox()
        makeDispatcher(into: box).dispatch(URL(string: "tithe://plaid-oauth")!)

        XCTAssertEqual(box.log.plaidOAuth, 1,
                       "the OAuth return must reach BankConnectionService exactly once")
        XCTAssertEqual(box.log.donationComplete, 0,
                       "a bank-linking redirect must never fire a donation handler")
        XCTAssertEqual(box.log.donationExit, 0,
                       "a bank-linking redirect must never fire a donation handler")
    }

    /// Plaid's OAuth continuation carries `oauth_state_id` in the query string;
    /// `BankConnectionService.continueFromOAuth(url:)` needs the whole URL to
    /// resume the Link session. A dispatcher that reconstructed the URL from
    /// its route — or dropped the query — would strand a half-linked bank
    /// account, which is the rail a `.future` consequence moves money on.
    func testDispatchPassesTheOriginalPlaidURLThrough() {
        let original = URL(string: "tithe://plaid-oauth?oauth_state_id=abc-123&link_session_id=xyz-789")!
        let box = LogBox()
        makeDispatcher(into: box).dispatch(original)

        XCTAssertEqual(box.log.plaidOAuthURLs, [original],
                       "the handler must receive the ORIGINAL URL — dropping the query strands the OAuth continuation")
    }

    func testDispatchIgnoresUnknownHost() {
        let box = LogBox()
        makeDispatcher(into: box).dispatch(URL(string: "tithe://unknown")!)

        XCTAssertEqual(box.log.donationComplete + box.log.donationExit + box.log.plaidOAuth, 0,
                       "an unrecognized tithe:// host must fire nothing at all")
    }

    func testDispatchIgnoresForeignScheme() {
        let box = LogBox()
        makeDispatcher(into: box).dispatch(URL(string: "https://example.com/donation-complete")!)

        XCTAssertEqual(box.log.donationComplete + box.log.donationExit + box.log.plaidOAuth, 0,
                       "a non-tithe scheme must fire nothing — even when its path resembles a known host")
    }

    // MARK: - Settlement

    /// EXTENDS existing coverage — this is not new ground, and should not be
    /// read as the only thing standing between us and P0-2.
    ///
    /// `ConsequenceServiceTests.testSettlementCompletes_whenNoConsequencePhaseIsActive`
    /// and `.testHandleDonationCompleteWithSettlingRecordIdMarksRecordSettled`
    /// both already pin that `handleDonationComplete()` settles the record, and
    /// both are killed by the obvious mutant (`guard case .awaitingDonation` on
    /// the settlement branch). Both, however, run with the phase at its `.idle`
    /// default.
    ///
    /// The one thing this test adds: it drives the phase to `.confirmed(.owed)`
    /// via `trigger(method: nil, ...)` first, which kills a narrower mutant the
    /// other two survive — a guard that admits `.idle` but rejects `.confirmed`.
    /// That is also the real production shape of the incident: a member whose
    /// earlier consequence already resolved comes back to the ledger later to
    /// settle an outstanding obligation.
    func testDonationCompleteSettlesRegardlessOfConsequencePhase() async {
        let service = ConsequenceService(consequenceStore: consequenceStore)

        // Drive the phase away from .awaitingDonation via a real code path.
        await service.trigger(
            method: nil,
            titheAmount: 5,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        // Tripwire, not an invariant: if `consequenceTriggeredSessionId` survives
        // in the App Group from another suite, `trigger` returns early at its
        // dedup guard, the phase stays `.idle`, and this test silently decays
        // into a duplicate of testSettlementCompletes_whenNoConsequencePhaseIsActive
        // while still passing. This line is what makes that loud.
        XCTAssertEqual(service.consequencePhase, .confirmed(.owed),
                       "trigger() did not advance the phase — the dedup guard likely returned early on a stale consequenceTriggeredSessionId, which would reduce this test to the .idle case already covered elsewhere")

        // A separate outstanding charity obligation, settled from the ledger.
        let owed = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .cause,
            amountOrGoal: 12,
            goalType: nil,
            outcome: .owed
        )
        consequenceStore.append(owed)
        AppGroup.defaults.set(owed.id.uuidString, forKey: AppGroup.Keys.settlingRecordId)

        service.handleDonationComplete()

        let updated = consequenceStore.loadAll().first { $0.id == owed.id }
        XCTAssertEqual(updated?.outcome, .completed,
                       "the member paid Every.org — the record must not stay .owed just because the phase wasn't .awaitingDonation")
        XCTAssertNotNil(updated?.settledAt,
                        "settledAt is the sole closure for a charity obligation; without it the ledger will ask the member to pay twice")
        XCTAssertFalse(consequenceStore.outstandingOwed().contains { $0.id == owed.id },
                       "a settled obligation must drop out of outstandingOwed() — that list is what the ledger offers to settle")
    }
}
