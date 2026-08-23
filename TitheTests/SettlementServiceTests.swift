import XCTest
@testable import Tithe

// MARK: - SettlementServiceTests
//
// Verifies the settlement flow:
//   - eligibility gates (non-outstanding / fitness records get .notEligible)
//   - missing linked account short-circuits to .needsRelink
//   - a WITNESSED match marks settled (settledAt stamped, outcome flips to
//     .completed, witnessedTransactionID recorded) and the record drops out
//     of outstandingOwed()
//   - non-settling witness answers translate cleanly into SettleResult
//     equivalents and leave the obligation outstanding
//   - the charity deep-link round trip
//   - now() injection is honored deterministically
//
// Retargeted for Ruling H (Slice 4, Task 8): Tithe never moves money. The
// savings rail is the witness — the member moves their own money and the
// service looks for it. The Dwolla initiate seam these tests used to drive
// (`onInitiateSavingsTransfer`, `authorizationText`, `savingsService`) no
// longer exists; the witness seam (`onWitnessCheck`) replaces it. Tests use
// closure injection so they touch no network, no Keychain, no App Group.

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

    /// The witness answered "nothing seen" — the default for tests whose
    /// subject is not the witness answer itself.
    private static func noMatch() -> WitnessCheckResponse {
        WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: false, capability: .available)
    }

    @MainActor
    private func makeService(
        hasLinkedAccount: @escaping () -> Bool = { true },
        now: @escaping () -> Date = Date.init,
        witness: @escaping (ConsequenceRecord, Bool) async throws -> WitnessCheckResponse
    ) -> SettlementService {
        SettlementService(
            consequenceStore: store,
            donationService: nil,
            appGroupDefaults: appGroupDefaults,
            now: now,
            hasLinkedAccount: hasLinkedAccount,
            onWitnessCheck: witness
        )
    }

    @MainActor
    private func makeCharityService(
        now: @escaping () -> Date = Date.init,
        openOutcome: @escaping (Double) async -> Bool
    ) -> SettlementService {
        SettlementService(
            consequenceStore: store,
            donationService: nil,
            appGroupDefaults: appGroupDefaults,
            now: now,
            hasLinkedAccount: { true },
            onWitnessCheck: nil,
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

        let service = makeService { _, _ in
            XCTFail("The witness should not be consulted for a non-outstanding record")
            return Self.noMatch()
        }
        let result = await service.settle(record: completed, userId: "user")
        XCTAssertEqual(result, .notEligible)
    }

    @MainActor
    func testSettleOnFitnessRecordReturnsNotEligible() async {
        // Even if outcome is .owed, fitness has no money rail to witness.
        // Construct one anyway to verify the method-based guard.
        let fitness = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .wellbeing,
            amountOrGoal: 5000,
            goalType: .steps,
            outcome: .owed
        )
        let service = makeService { _, _ in Self.noMatch() }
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
            donationService: nil,
            appGroupDefaults: appGroupDefaults,
            hasLinkedAccount: { true },
            onWitnessCheck: nil,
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

        let service = makeService(hasLinkedAccount: { false }) { _, _ in
            XCTFail("The witness should not be consulted when no account is linked")
            return Self.noMatch()
        }
        let result = await service.settle(record: owed, userId: "user")
        XCTAssertEqual(result, .needsRelink)

        // The record must remain outstanding — no partial state, not even a claim.
        XCTAssertEqual(store.outstandingOwed().count, 1)
        XCTAssertNil(store.outstandingOwed().first?.settledAt)
        XCTAssertNil(store.outstandingOwed().first?.claimedAt)
    }

    // MARK: - Successful Savings Settlement (the witness)

    /// Retargeted from the Dwolla initiate path. Ruling H: a settlement is a
    /// SIGHTING, not a transfer — the record is settled by the transaction the
    /// witness actually saw, and its id is recorded on the record.
    @MainActor
    func testSettleSavingsWitnessedMatchMarksRecordSettledAndUpdatesStore() async {
        let owed = makeOwedSavings(amount: 25)
        store.append(owed)

        let frozenNow = Date(timeIntervalSince1970: 1_800_000_000)
        let match = WitnessMatch(obligationID: owed.id.uuidString,
                                 transactionID: "txn-settle-1", amount: 25, wasPending: false)
        let service = makeService(now: { frozenNow }) { record, refresh in
            XCTAssertEqual(record.amountOrGoal, 25, "The record's amount rides through to the witness")
            XCTAssertTrue(refresh, "The member's tap is the BILLED manual check")
            return WitnessCheckResponse(outcome: .match(match), refreshUnsupported: false, capability: .available)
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
        XCTAssertEqual(settledRecord.witnessedTransactionID, "txn-settle-1",
                       "The sighting that settled it is recorded on the record")
        XCTAssertEqual(settledRecord.witnessWasPending, false)

        // The store reflects the same state.
        let reloaded = store.loadAll().first(where: { $0.id == owed.id })
        XCTAssertEqual(reloaded?.outcome, .completed)
        XCTAssertEqual(reloaded?.settledAt, frozenNow)
        XCTAssertEqual(reloaded?.witnessedTransactionID, "txn-settle-1")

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

        let match = WitnessMatch(obligationID: target.id.uuidString,
                                 transactionID: "txn-z", amount: 10, wasPending: false)
        let service = makeService { _, _ in
            WitnessCheckResponse(outcome: .match(match), refreshUnsupported: false, capability: .available)
        }
        _ = await service.settle(record: target, userId: "user")

        let remaining = store.outstandingOwed()
        XCTAssertEqual(remaining.count, 1)
        XCTAssertEqual(remaining.first?.id, other.id)
        XCTAssertEqual(store.outstandingTotal(), 20, accuracy: 0.001)
    }

    // MARK: - Non-Settling Witness Answers

    /// Retargeted from the Dwolla `.needsRelink` transfer outcome. Ruling H's
    /// equivalent: the item has not granted the Transactions consent, so the
    /// witness cannot look — route to the D1 consent prompt and leave the
    /// obligation standing.
    @MainActor
    func testSettleSavingsNotConsentedReturnsNeedsRelink() async {
        let owed = makeOwedSavings()
        store.append(owed)

        let service = makeService { _, _ in
            WitnessCheckResponse(outcome: .notConsented, refreshUnsupported: false, capability: .notConsented)
        }
        let result = await service.settle(record: owed, userId: "user")
        XCTAssertEqual(result, .needsRelink)

        // Record stays outstanding.
        XCTAssertEqual(store.outstandingOwed().count, 1)
        XCTAssertNil(store.outstandingOwed().first?.settledAt)
    }

    /// Retargeted from the Dwolla `.failed(String)` transfer outcome to the
    /// witness call throwing. Ruling H: an unreachable witness never settles;
    /// the message propagates to the UI and the obligation stands.
    @MainActor
    func testSettleSavingsWitnessErrorPropagatesMessage() async {
        let owed = makeOwedSavings()
        store.append(owed)

        let service = makeService { _, _ in
            throw NSError(domain: "witness", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "network down"])
        }
        let result = await service.settle(record: owed, userId: "user")

        XCTAssertEqual(result, .failed("network down"))
        XCTAssertEqual(store.outstandingOwed().count, 1)
        XCTAssertNil(store.outstandingOwed().first?.settledAt)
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
