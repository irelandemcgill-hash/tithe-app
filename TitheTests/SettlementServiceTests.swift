import XCTest
@testable import Tithe

// MARK: - SettlementServiceTests
//
// Verifies the savings-path settlement flow:
//   - eligibility gates (non-outstanding / fitness records get .notEligible)
//   - missing linked account short-circuits to .needsRelink
//   - successful transfer marks settled (settledAt stamped, outcome flips to
//     .completed, transferStatus = "pending") and the record drops out of
//     outstandingOwed()
//   - SavingsConsequenceService failure states translate cleanly into the
//     SettleResult equivalents
//   - now() injection is honored deterministically
//
// Tests use closure injection (`onInitiateSavingsTransfer`) so they do not
// touch the real Dwolla backend, the real Keychain, or the real App Group.

final class SettlementServiceTests: XCTestCase {

    var testDefaults: UserDefaults!
    var appGroupDefaults: UserDefaults!
    var store: ConsequenceStore!

    override func setUp() {
        super.setUp()
        testDefaults = UserDefaults(suiteName: "test.settlement.service")
        testDefaults.removePersistentDomain(forName: "test.settlement.service")
        appGroupDefaults = UserDefaults(suiteName: "test.settlement.appgroup")
        appGroupDefaults.removePersistentDomain(forName: "test.settlement.appgroup")
        store = ConsequenceStore(defaults: testDefaults)
    }

    override func tearDown() {
        testDefaults.removePersistentDomain(forName: "test.settlement.service")
        appGroupDefaults.removePersistentDomain(forName: "test.settlement.appgroup")
        testDefaults = nil
        appGroupDefaults = nil
        store = nil
        super.tearDown()
    }

    // MARK: - Helpers

    private func makeOwedSavings(amount: Double = 10) -> ConsequenceRecord {
        ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .future,
            amountOrGoal: amount,
            goalType: nil,
            outcome: .owed
        )
    }

    /// A linked account in production also captured a POA authorization at link
    /// time (`Screen9B_LinkAccounts` writes it). The settlement service reads it
    /// as a hard ACH-compliance pre-flight, so the mocked bank state must supply
    /// it — otherwise the savings path short-circuits to `.needsRelink` before
    /// reaching the transfer rail. Tests that want to exercise the missing-auth
    /// branch can override this closure to return nil/empty.
    private static let mockAuthorizationText =
        "I authorize Tithe to debit my linked account for focus-session consequences."

    @MainActor
    private func makeService(
        hasLinkedAccount: @escaping () -> Bool = { true },
        authorizationText: @escaping () -> String? = { mockAuthorizationText },
        now: @escaping () -> Date = Date.init,
        savingsOutcome: @escaping (Double, String, String, String) async -> SettlementService.SavingsTransferOutcome
    ) -> SettlementService {
        SettlementService(
            consequenceStore: store,
            savingsService: nil,
            donationService: nil,
            appGroupDefaults: appGroupDefaults,
            now: now,
            hasLinkedAccount: hasLinkedAccount,
            authorizationText: authorizationText,
            onInitiateSavingsTransfer: savingsOutcome
        )
    }

    @MainActor
    private func makeCharityService(
        now: @escaping () -> Date = Date.init,
        openOutcome: @escaping (Double) async -> Bool
    ) -> SettlementService {
        SettlementService(
            consequenceStore: store,
            savingsService: nil,
            donationService: nil,
            appGroupDefaults: appGroupDefaults,
            now: now,
            hasLinkedAccount: { true },
            onInitiateSavingsTransfer: nil,
            onOpenDonationFlow: openOutcome
        )
    }

    private func makeOwedCharity(amount: Double = 10) -> ConsequenceRecord {
        ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .cause,
            amountOrGoal: amount,
            goalType: nil,
            outcome: .owed
        )
    }

    // MARK: - Eligibility Gates

    @MainActor
    func testSettleOnAlreadySettledRecordReturnsNotEligible() async {
        // Use a non-owed record so isOutstanding is false.
        let completed = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .future,
            amountOrGoal: 10,
            goalType: nil,
            outcome: .completed
        )
        store.append(completed)

        let service = makeService { _, _, _, _ in
            XCTFail("Transfer should not be initiated for a non-outstanding record")
            return .failed("unreachable")
        }
        let result = await service.settle(record: completed, userId: "user")
        XCTAssertEqual(result, .notEligible)
    }

    @MainActor
    func testSettleOnFitnessRecordReturnsNotEligible() async {
        // Even if outcome is .owed, fitness has no money rail to retry.
        // Construct one anyway to verify the method-based guard.
        let fitness = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .wellbeing,
            amountOrGoal: 5000,
            goalType: .steps,
            outcome: .owed
        )
        let service = makeService { _, _, _, _ in .success(transferId: "txn-x") }
        let result = await service.settle(record: fitness, userId: "user")
        XCTAssertEqual(result, .notEligible)
    }

    // MARK: - Charity Path

    @MainActor
    func testSettleCharitySuccessfulOpenReturnsAwaitingDonation() async {
        let owed = makeOwedCharity(amount: 15)
        store.append(owed)

        let frozenNow = Date(timeIntervalSince1970: 1_800_000_000)
        var openedAmount: Double?
        let service = makeCharityService(now: { frozenNow }) { amount in
            openedAmount = amount
            return true
        }

        let result = await service.settle(record: owed, userId: "user")
        XCTAssertEqual(result, .awaitingDonation)
        XCTAssertEqual(openedAmount, 15, "Donation flow opens with the record's amount")

        // Settlement persistence is written before the donation flow opens.
        XCTAssertEqual(
            appGroupDefaults.string(forKey: AppGroup.Keys.settlingRecordId),
            owed.id.uuidString,
            "settlingRecordId names the record being fulfilled"
        )
        XCTAssertEqual(
            appGroupDefaults.double(forKey: AppGroup.Keys.awaitingDonationSince),
            frozenNow.timeIntervalSince1970,
            accuracy: 0.001,
            "awaitingDonationSince stamped from injected clock"
        )
        XCTAssertEqual(
            appGroupDefaults.double(forKey: AppGroup.Keys.awaitingDonationAmount),
            15,
            accuracy: 0.001
        )

        // Record stays outstanding until the deep-link callback flips settledAt.
        XCTAssertEqual(store.outstandingOwed().count, 1)
        XCTAssertNil(store.outstandingOwed().first?.settledAt)
    }

    @MainActor
    func testSettleCharityFailedOpenClearsPersistenceAndReturnsFailed() async {
        let owed = makeOwedCharity(amount: 10)
        store.append(owed)

        let service = makeCharityService { _ in false }
        let result = await service.settle(record: owed, userId: "user")

        if case .failed = result {
            // expected
        } else {
            XCTFail("Expected .failed when donation flow could not open; got \(result)")
        }

        // No orphaned settling state — if open fails, the user shouldn't see
        // a phantom "fulfilling..." state on next foreground.
        XCTAssertNil(appGroupDefaults.string(forKey: AppGroup.Keys.settlingRecordId))
        XCTAssertEqual(appGroupDefaults.double(forKey: AppGroup.Keys.awaitingDonationSince), 0)
        XCTAssertEqual(appGroupDefaults.double(forKey: AppGroup.Keys.awaitingDonationAmount), 0)
    }

    @MainActor
    func testSettleCharityWithoutAnyDonationPathReturnsFailed() async {
        // No closure injection, no donationService — misconfiguration.
        let owed = makeOwedCharity()
        store.append(owed)

        let service = SettlementService(
            consequenceStore: store,
            savingsService: nil,
            donationService: nil,
            appGroupDefaults: appGroupDefaults,
            hasLinkedAccount: { true },
            onInitiateSavingsTransfer: nil,
            onOpenDonationFlow: nil
        )

        let result = await service.settle(record: owed, userId: "user")
        if case .failed = result {
            // expected
        } else {
            XCTFail("Expected .failed when no charity rail is wired; got \(result)")
        }
        XCTAssertNil(appGroupDefaults.string(forKey: AppGroup.Keys.settlingRecordId))
    }

    // MARK: - Pre-flight: No Linked Account

    @MainActor
    func testSettleSavingsWithoutLinkedAccountReturnsNeedsRelink() async {
        let owed = makeOwedSavings(amount: 12)
        store.append(owed)

        let service = makeService(hasLinkedAccount: { false }) { _, _, _, _ in
            XCTFail("Transfer should not be initiated when no account is linked")
            return .failed("unreachable")
        }
        let result = await service.settle(record: owed, userId: "user")
        XCTAssertEqual(result, .needsRelink)

        // The record must remain outstanding — no partial state.
        XCTAssertEqual(store.outstandingOwed().count, 1)
        XCTAssertNil(store.outstandingOwed().first?.settledAt)
    }

    // MARK: - Successful Savings Settlement

    @MainActor
    func testSettleSavingsSuccessMarksRecordSettledAndUpdatesStore() async {
        let owed = makeOwedSavings(amount: 25)
        store.append(owed)

        let frozenNow = Date(timeIntervalSince1970: 1_800_000_000)
        let service = makeService(now: { frozenNow }) { amount, _, sessionId, _ in
            XCTAssertEqual(amount, 25, "Service must pass the record's amount through")
            XCTAssertTrue(sessionId.hasPrefix("settle-"),
                          "Settlement sessionId must namespace-distinguish from a fresh-session id")
            return .success(transferId: "txn-settle-1")
        }
        let result = await service.settle(record: owed, userId: "user-123")

        guard case .settled(let settledRecord) = result else {
            XCTFail("Expected .settled; got \(result)")
            return
        }

        // The returned record reflects the new state.
        XCTAssertEqual(settledRecord.id, owed.id)
        XCTAssertEqual(settledRecord.outcome, .completed)
        XCTAssertEqual(settledRecord.settledAt, frozenNow,
                       "settledAt is stamped from the injected clock")
        XCTAssertEqual(settledRecord.transferId, "txn-settle-1")
        XCTAssertEqual(settledRecord.transferStatus, "pending",
                       "ACH starts pending — checkPendingTransfers reconciles later")

        // The store reflects the same state.
        let reloaded = store.loadAll().first(where: { $0.id == owed.id })
        XCTAssertEqual(reloaded?.outcome, .completed)
        XCTAssertEqual(reloaded?.settledAt, frozenNow)

        // outstandingOwed / outstandingTotal reflect the fulfillment.
        XCTAssertTrue(store.outstandingOwed().isEmpty)
        XCTAssertEqual(store.outstandingTotal(), 0, accuracy: 0.001)
    }

    @MainActor
    func testSettleSavingsSuccessLeavesOtherOutstandingRecordsAlone() async {
        let target = makeOwedSavings(amount: 10)
        let other = makeOwedSavings(amount: 20)
        store.append(target)
        store.append(other)

        let service = makeService { _, _, _, _ in .success(transferId: "txn-z") }
        _ = await service.settle(record: target, userId: "user")

        let remaining = store.outstandingOwed()
        XCTAssertEqual(remaining.count, 1)
        XCTAssertEqual(remaining.first?.id, other.id)
        XCTAssertEqual(store.outstandingTotal(), 20, accuracy: 0.001)
    }

    // MARK: - Failure State Translation

    @MainActor
    func testSettleSavingsNeedsRelinkFromTransferReturnsNeedsRelink() async {
        let owed = makeOwedSavings()
        store.append(owed)

        let service = makeService { _, _, _, _ in .needsRelink }
        let result = await service.settle(record: owed, userId: "user")
        XCTAssertEqual(result, .needsRelink)

        // Record stays outstanding.
        XCTAssertEqual(store.outstandingOwed().count, 1)
        XCTAssertNil(store.outstandingOwed().first?.settledAt)
    }

    @MainActor
    func testSettleSavingsInsufficientFundsSurfacesAvailableBalance() async {
        let owed = makeOwedSavings(amount: 30)
        store.append(owed)

        let service = makeService { _, _, _, _ in .insufficientFunds(available: 17.42) }
        let result = await service.settle(record: owed, userId: "user")

        XCTAssertEqual(result, .insufficientFunds(available: 17.42))
        XCTAssertEqual(store.outstandingOwed().count, 1, "Insufficient-funds keeps obligation outstanding")
    }

    @MainActor
    func testSettleSavingsGenericFailurePropagatesMessage() async {
        let owed = makeOwedSavings()
        store.append(owed)

        let service = makeService { _, _, _, _ in .failed("network down") }
        let result = await service.settle(record: owed, userId: "user")

        XCTAssertEqual(result, .failed("network down"))
        XCTAssertEqual(store.outstandingOwed().count, 1)
    }

    // MARK: - Settle sessionId selection (task #1 — duplicate-transfer window)

    /// Response-loss case: the initiate attempt's outcome is unknown client-side
    /// (transferId nil, transferSessionId persisted) — settle must replay the
    /// ORIGINAL sessionId so the Dwolla idempotency key / server short-circuit
    /// dedupe instead of double-debiting.
    @MainActor
    func testSettleReusesOriginalSessionIdWhenTransferOutcomeUnknown() async {
        let originalSessionId = UUID().uuidString
        let owed = ConsequenceRecord(
            id: UUID(), triggeredAt: Date(), method: .future, amountOrGoal: 10,
            goalType: nil, outcome: .owed,
            transferId: nil, transferStatus: "failed",
            transferSessionId: originalSessionId
        )
        store.append(owed)

        var capturedSessionId: String?
        let service = makeService { _, _, sessionId, _ in
            capturedSessionId = sessionId
            return .success(transferId: "T-replayed")
        }
        _ = await service.settle(record: owed, userId: "user")

        XCTAssertEqual(capturedSessionId, originalSessionId,
                       "Unknown-outcome settle must reuse the original idempotency scope")
    }

    /// Rail-failed case: a real transfer existed and terminally failed
    /// (transferId non-nil). Reusing its key would replay the dead transfer
    /// forever — settle must mint the fresh "settle-" key.
    @MainActor
    func testSettleMintsFreshKeyWhenRailTerminallyFailed() async {
        let owed = ConsequenceRecord(
            id: UUID(), triggeredAt: Date(), method: .future, amountOrGoal: 10,
            goalType: nil, outcome: .owed,
            transferId: "T-dead", transferStatus: "failed",
            transferSessionId: UUID().uuidString
        )
        store.append(owed)

        var capturedSessionId: String?
        let service = makeService { _, _, sessionId, _ in
            capturedSessionId = sessionId
            return .success(transferId: "T-fresh")
        }
        _ = await service.settle(record: owed, userId: "user")

        XCTAssertEqual(capturedSessionId, "settle-\(owed.id.uuidString)",
                       "A terminally failed transfer must never have its key replayed")
    }

    /// Legacy/no-attempt records (transferSessionId nil) keep the pre-task-#1
    /// behavior exactly.
    @MainActor
    func testSettleFallsBackToSettleKeyForLegacyRecords() async {
        let owed = makeOwedSavings()
        store.append(owed)

        var capturedSessionId: String?
        let service = makeService { _, _, sessionId, _ in
            capturedSessionId = sessionId
            return .success(transferId: "T1")
        }
        _ = await service.settle(record: owed, userId: "user")

        XCTAssertEqual(capturedSessionId, "settle-\(owed.id.uuidString)")
    }

    /// Backward compatibility: records persisted before task #1 have no
    /// transferSessionId key — they must decode with nil, not throw.
    func testConsequenceRecordDecodesWithoutTransferSessionIdKey() throws {
        let legacyJSON = """
        {"id":"\(UUID().uuidString)","triggeredAt":773500000,"method":"Your Future",
         "amountOrGoal":10,"outcome":"owed"}
        """.data(using: .utf8)!

        let record = try JSONDecoder().decode(ConsequenceRecord.self, from: legacyJSON)
        XCTAssertNil(record.transferSessionId)
        XCTAssertEqual(record.outcome, .owed)
    }
}
