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
    var store: ConsequenceStore!

    override func setUp() {
        super.setUp()
        testDefaults = UserDefaults(suiteName: "test.settlement.service")
        testDefaults.removePersistentDomain(forName: "test.settlement.service")
        store = ConsequenceStore(defaults: testDefaults)
    }

    override func tearDown() {
        testDefaults.removePersistentDomain(forName: "test.settlement.service")
        testDefaults = nil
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

    @MainActor
    private func makeService(
        hasLinkedAccount: @escaping () -> Bool = { true },
        now: @escaping () -> Date = Date.init,
        savingsOutcome: @escaping (Double, String, String, String) async -> SettlementService.SavingsTransferOutcome
    ) -> SettlementService {
        SettlementService(
            consequenceStore: store,
            savingsService: nil,
            now: now,
            hasLinkedAccount: hasLinkedAccount,
            onInitiateSavingsTransfer: savingsOutcome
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

    @MainActor
    func testSettleOnCharityRecordReturnsFailedUntilImplemented() async {
        // The charity deep-link round trip is the second Layer 2 sub-task.
        // This test pins the explicit-failure contract until then so a UI
        // wiring mistake against the charity path surfaces loudly.
        let charity = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .cause,
            amountOrGoal: 10,
            goalType: nil,
            outcome: .owed
        )
        let service = makeService { _, _, _, _ in .success(transferId: "txn-x") }
        let result = await service.settle(record: charity, userId: "user")
        if case .failed = result {
            // expected
        } else {
            XCTFail("Charity settle should fail explicitly until deep-link path lands; got \(result)")
        }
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
}
