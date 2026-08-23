import XCTest
@testable import Tithe

// MARK: - Mock Dependencies

/// Tracks which dispatch method was called on ConsequenceService.
final class MockConsequenceDispatcher {
    var savingsCallCount = 0
    var charityCallCount = 0
    var fitnessCallCount = 0
    var lastSavingsAmount: Double?
    var lastCharityAmount: Double?
    var lastFitnessGoal: CompoundFitnessGoal?
}

// MARK: - ConsequenceServiceTests

final class ConsequenceServiceTests: XCTestCase {

    var testDefaults: UserDefaults!
    var consequenceStore: ConsequenceStore!
    var dispatcher: MockConsequenceDispatcher!
    var service: ConsequenceService!

    override func setUp() async throws {
        try await super.setUp()
        testDefaults = UserDefaults(suiteName: "test.consequence.service")
        testDefaults.removePersistentDomain(forName: "test.consequence.service")
        // Clear dedup guard and settlement / awaiting-donation flags from AppGroup
        // so each test starts with a clean slate. ConsequenceService reads these
        // from the real App Group; tests must purge them before each run.
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.consequenceTriggeredSessionId)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.settlingRecordId)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.awaitingDonationSince)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.awaitingDonationAmount)
        consequenceStore = ConsequenceStore(defaults: testDefaults)
        dispatcher = MockConsequenceDispatcher()

        let d = dispatcher!
        let store = consequenceStore!
        service = await MainActor.run {
            ConsequenceService(
                consequenceStore: store,
                onTriggerSavings: { amount in
                    d.savingsCallCount += 1
                    d.lastSavingsAmount = amount
                },
                onTriggerCharity: { amount in
                    d.charityCallCount += 1
                    d.lastCharityAmount = amount
                },
                onTriggerFitness: { goal, _ in
                    d.fitnessCallCount += 1
                    d.lastFitnessGoal = goal
                }
            )
        }
    }

    override func tearDown() async throws {
        testDefaults.removePersistentDomain(forName: "test.consequence.service")
        // Restore AppGroup to clean state for subsequent test suites.
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.consequenceTriggeredSessionId)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.settlingRecordId)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.awaitingDonationSince)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.awaitingDonationAmount)
        testDefaults = nil
        consequenceStore = nil
        dispatcher = nil
        service = nil
        try await super.tearDown()
    }

    // MARK: - Routing Tests

    func testTriggerFutureRoutsToSavings() async {
        await service.trigger(
            method: .future,
            titheAmount: 5.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        XCTAssertEqual(dispatcher.savingsCallCount, 1, ".future should call savings handler once")
        XCTAssertEqual(dispatcher.charityCallCount, 0)
        XCTAssertEqual(dispatcher.fitnessCallCount, 0)
        XCTAssertEqual(dispatcher.lastSavingsAmount ?? 0, 5.0, accuracy: 0.001)
    }

    func testTriggerCauseRoutsToCharity() async {
        await service.trigger(
            method: .cause,
            titheAmount: 10.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        XCTAssertEqual(dispatcher.charityCallCount, 1, ".cause should call charity handler once")
        XCTAssertEqual(dispatcher.savingsCallCount, 0)
        XCTAssertEqual(dispatcher.fitnessCallCount, 0)
        XCTAssertEqual(dispatcher.lastCharityAmount ?? 0, 10.0, accuracy: 0.001)
    }

    func testTriggerWellbeingRoutsToFitness() async {
        let goal = CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 8000))
        await service.trigger(
            method: .wellbeing,
            titheAmount: 0,
            fitnessGoal: goal,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        XCTAssertEqual(dispatcher.fitnessCallCount, 1, ".wellbeing should call fitness handler once")
        XCTAssertEqual(dispatcher.savingsCallCount, 0)
        XCTAssertEqual(dispatcher.charityCallCount, 0)
        XCTAssertEqual(dispatcher.lastFitnessGoal?.primary.type, .steps)
        XCTAssertEqual(dispatcher.lastFitnessGoal?.primary.target ?? 0, 8000, accuracy: 0.001)
    }

    // MARK: - Compound Goal Recording

    /// A compound wellbeing goal records the primary metric as the headline and
    /// captures the secondary metric on the same record (backward-compatible fields).
    func testTriggerWellbeingCompoundCapturesSecondary() async {
        let goal = CompoundFitnessGoal(
            primary: FitnessGoal(type: .steps, target: 8000),
            secondary: FitnessGoal(type: .exerciseMinutes, target: 30)
        )
        await service.trigger(
            method: .wellbeing,
            titheAmount: 0,
            fitnessGoal: goal,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        let record = consequenceStore.loadAll().first
        XCTAssertEqual(record?.goalType, .steps)
        XCTAssertEqual(record?.amountOrGoal ?? 0, 8000, accuracy: 0.001)
        XCTAssertEqual(record?.secondaryGoalType, .exerciseMinutes)
        XCTAssertEqual(record?.secondaryAmountOrGoal ?? 0, 30, accuracy: 0.001)
        XCTAssertEqual(dispatcher.lastFitnessGoal?.secondary?.type, .exerciseMinutes)
    }

    func testTriggerNilMethodRecordsOwedAndDoesNotCrash() async {
        // Should not crash and should NOT call any dispatch handler
        await service.trigger(
            method: nil,
            titheAmount: 5.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        XCTAssertEqual(dispatcher.savingsCallCount, 0)
        XCTAssertEqual(dispatcher.charityCallCount, 0)
        XCTAssertEqual(dispatcher.fitnessCallCount, 0)
    }

    // MARK: - Record Persistence

    func testTriggerFutureCreatesRecordInStore() async {
        await service.trigger(
            method: .future,
            titheAmount: 5.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        let records = consequenceStore.loadAll()
        XCTAssertFalse(records.isEmpty, "trigger() should write a record to the store")
    }

    func testTriggerNilMethodRecordsOwedOutcome() async {
        await service.trigger(
            method: nil,
            titheAmount: 5.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        let records = consequenceStore.loadAll()
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(records[0].outcome, .owed, "nil method should record .owed outcome")
    }

    func testTriggerCauseRecordsMethodInStore() async {
        await service.trigger(
            method: .cause,
            titheAmount: 12.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        let records = consequenceStore.loadAll()
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(records[0].method, .cause)
        XCTAssertEqual(records[0].amountOrGoal, 12.0, accuracy: 0.001)
    }

    // MARK: - Last Outcome

    func testLastOutcomeUpdatesAfterTrigger() async {
        await service.trigger(
            method: .future,
            titheAmount: 5.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        let outcome = await service.lastOutcome
        XCTAssertNotNil(outcome)
    }

    func testLastOutcomeIsOwedForNilMethod() async {
        await service.trigger(
            method: nil,
            titheAmount: 5.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )
        let outcome = await service.lastOutcome
        XCTAssertEqual(outcome, .owed)
    }

    // MARK: - Settlement Deep-Link Branching
    //
    // These tests verify the handle*Donation* + recovery paths route correctly
    // when `settlingRecordId` is present in the App Group (settlement attempt)
    // vs absent (fresh consequence). The fresh-consequence behavior is
    // unchanged from prior coverage; these focus on the settle branches.

    @MainActor
    func testHandleDonationCompleteWithSettlingRecordIdMarksRecordSettled() async {
        // Seed an outstanding owed charity record and prime AppGroup with its id.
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
        AppGroup.defaults.set(Date().timeIntervalSince1970, forKey: AppGroup.Keys.awaitingDonationSince)
        AppGroup.defaults.set(12, forKey: AppGroup.Keys.awaitingDonationAmount)

        // Fire the deep-link complete callback.
        service.handleDonationComplete()

        // Record is settled: outcome flipped to .completed, settledAt non-nil.
        let updated = consequenceStore.loadAll().first(where: { $0.id == owed.id })
        XCTAssertEqual(updated?.outcome, .completed)
        XCTAssertNotNil(updated?.settledAt, "Settlement deep-link must stamp settledAt")
        XCTAssertTrue(consequenceStore.outstandingOwed().isEmpty,
                      "Settled record drops out of outstandingOwed()")

        // Settling persistence cleared.
        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.settlingRecordId))
        XCTAssertEqual(AppGroup.defaults.double(forKey: AppGroup.Keys.awaitingDonationSince), 0)
        XCTAssertEqual(AppGroup.defaults.double(forKey: AppGroup.Keys.awaitingDonationAmount), 0)

        // A second consequence record was NOT written — settle updates in
        // place rather than appending. This is the key difference from the
        // fresh-consequence branch.
        XCTAssertEqual(consequenceStore.loadAll().count, 1,
                       "Settle path must not append a duplicate record")
    }

    @MainActor
    func testHandleDonationExitWithSettlingRecordIdClearsPersistenceLeavesOutstanding() async {
        let owed = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .cause,
            amountOrGoal: 10,
            goalType: nil,
            outcome: .owed
        )
        consequenceStore.append(owed)
        AppGroup.defaults.set(owed.id.uuidString, forKey: AppGroup.Keys.settlingRecordId)
        AppGroup.defaults.set(Date().timeIntervalSince1970, forKey: AppGroup.Keys.awaitingDonationSince)
        AppGroup.defaults.set(10, forKey: AppGroup.Keys.awaitingDonationAmount)

        service.handleDonationExit()

        // Persistence cleared.
        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.settlingRecordId))
        XCTAssertEqual(AppGroup.defaults.double(forKey: AppGroup.Keys.awaitingDonationSince), 0)

        // Original record still outstanding — exit means user abandoned the
        // fulfill flow, no money moved, obligation persists.
        let remaining = consequenceStore.outstandingOwed()
        XCTAssertEqual(remaining.count, 1)
        XCTAssertEqual(remaining.first?.id, owed.id)
        XCTAssertNil(remaining.first?.settledAt)

        // No new owed record was written — settle exit must not double-count.
        XCTAssertEqual(consequenceStore.loadAll().count, 1)
    }

    @MainActor
    func testRecoverFromStaleSettlementBeforeTimeoutLeavesPersistenceIntact() async {
        // User opened donation, briefly switched back to Tithe before completing.
        // The deep link may still arrive — recovery must not clear settling state.
        let owed = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .cause,
            amountOrGoal: 10,
            goalType: nil,
            outcome: .owed
        )
        consequenceStore.append(owed)
        AppGroup.defaults.set(owed.id.uuidString, forKey: AppGroup.Keys.settlingRecordId)
        // 30 seconds ago — well under the 5-minute timeout.
        AppGroup.defaults.set(Date().timeIntervalSince1970 - 30, forKey: AppGroup.Keys.awaitingDonationSince)
        AppGroup.defaults.set(10, forKey: AppGroup.Keys.awaitingDonationAmount)

        service.recoverFromStaleAwaitingDonation()

        // All persistence preserved — the user might still come back.
        XCTAssertNotNil(AppGroup.defaults.string(forKey: AppGroup.Keys.settlingRecordId))
        XCTAssertGreaterThan(AppGroup.defaults.double(forKey: AppGroup.Keys.awaitingDonationSince), 0)
        XCTAssertEqual(consequenceStore.outstandingOwed().count, 1)
        XCTAssertNil(consequenceStore.outstandingOwed().first?.settledAt)
    }

    @MainActor
    func testRecoverFromStaleSettlementAfterTimeoutClearsAndLeavesOutstanding() async {
        let owed = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .cause,
            amountOrGoal: 10,
            goalType: nil,
            outcome: .owed
        )
        consequenceStore.append(owed)
        AppGroup.defaults.set(owed.id.uuidString, forKey: AppGroup.Keys.settlingRecordId)
        // 6 minutes ago — past the 5-minute timeout. User abandoned.
        AppGroup.defaults.set(Date().timeIntervalSince1970 - 360, forKey: AppGroup.Keys.awaitingDonationSince)
        AppGroup.defaults.set(10, forKey: AppGroup.Keys.awaitingDonationAmount)

        service.recoverFromStaleAwaitingDonation()

        // Settling state cleared on timeout.
        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.settlingRecordId))
        XCTAssertEqual(AppGroup.defaults.double(forKey: AppGroup.Keys.awaitingDonationSince), 0)

        // Original record still outstanding — never marked settled because
        // no money moved.
        XCTAssertEqual(consequenceStore.outstandingOwed().count, 1)
        XCTAssertNil(consequenceStore.outstandingOwed().first?.settledAt)

        // No new owed record appended.
        XCTAssertEqual(consequenceStore.loadAll().count, 1)
    }

    @MainActor
    func testHandleDonationCompleteWithoutSettlingFallsThroughToFreshConsequenceGuard() async {
        // Phase is .idle (default), no settling state. Fresh consequence path
        // should respect its guard and no-op rather than writing a record.
        let countBefore = consequenceStore.loadAll().count
        service.handleDonationComplete()
        XCTAssertEqual(consequenceStore.loadAll().count, countBefore,
                       "Idle phase + no settlement = no record written")
    }

    // MARK: - Nil-Charity Guard (build 23 — the charity P0)

    /// A .cause member with NO charity selected must be recorded VISIBLY as
    /// `.owed` — never the pre-23 behavior: falling through to the legacy
    /// closure path as a silent, invisible `.pending` (not outstanding, not
    /// settleable, no UI). The closure must NOT fire: that is the exact silent
    /// fall-through this guard exists to close.
    func testTriggerCharity_nilCharity_recordsOwedNotSilentPending() async {
        let donationSvc = await MainActor.run { DonationService(mode: .mock) }
        await MainActor.run { donationSvc.selectedCharity = nil }
        let store = consequenceStore!
        let d = dispatcher!
        let svc = await MainActor.run {
            ConsequenceService(
                consequenceStore: store,
                donationService: donationSvc,
                onTriggerCharity: { amount in
                    d.charityCallCount += 1
                    d.lastCharityAmount = amount
                }
            )
        }

        await svc.trigger(
            method: .cause,
            titheAmount: 25.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )

        let records = store.loadAll()
        XCTAssertEqual(records.count, 1, "The obligation must be recorded")
        XCTAssertEqual(records.first?.method, .cause)
        XCTAssertEqual(records.first?.outcome, .owed,
                       "Visible .owed — settleable from the ledger — never silent .pending")
        XCTAssertEqual(records.first?.amountOrGoal ?? 0, 25.0, accuracy: 0.001)
        XCTAssertTrue(records.first?.isOutstanding ?? false,
                      "Must surface in the unsettled ledger + standing line")
        XCTAssertEqual(d.charityCallCount, 0,
                       "The legacy closure path must NOT fire when a DonationService exists")
        let phase = await MainActor.run { svc.consequencePhase }
        XCTAssertEqual(phase, .confirmed(.owed),
                       "Confirmation cover presents the owed state to the member")
    }

    /// Regression pair: WITH a charity selected, the mock-mode service path
    /// completes immediately and records `.completed` — proving the guard only
    /// intercepts the nil case.
    func testTriggerCharity_withCharity_serviceMockPathCompletes() async {
        let donationSvc = await MainActor.run { DonationService(mode: .mock) }
        await MainActor.run { donationSvc.selectedCharity = Charity.curated[0] }
        let store = consequenceStore!
        let svc = await MainActor.run {
            ConsequenceService(consequenceStore: store, donationService: donationSvc)
        }

        await svc.trigger(
            method: .cause,
            titheAmount: 10.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "test-user"
        )

        let records = store.loadAll()
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(records.first?.outcome, .completed,
                       "Mock donation completes immediately when a charity exists")
    }

    // MARK: - P0-2: settlement completes with no consequence phase (audit 2026-08-06)

    /// THE regression this suite previously could not catch. A ledger fulfilment
    /// is driven by SettlementService, which cannot set `consequencePhase` — it is
    /// `private(set)` here. The deep-link router used to require
    /// `.awaitingDonation` before calling this method, so on the settle path it
    /// called DonationService instead, `markingSettled` never ran, and the member
    /// paid Every.org while the record stayed `.owed`.
    ///
    /// The old suite passed because it invoked this method directly, bypassing the
    /// router. This test pins the property that made the bug possible: settlement
    /// must resolve with the phase at `.idle`.
    @MainActor
    func testSettlementCompletes_whenNoConsequencePhaseIsActive() {
        let owed = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .cause,
            amountOrGoal: 10,
            goalType: nil,
            outcome: .owed
        )
        consequenceStore.append(owed)
        AppGroup.defaults.set(owed.id.uuidString, forKey: AppGroup.Keys.settlingRecordId)

        // Exactly the state a ledger fulfilment leaves behind: settling key set,
        // no consequence phase whatsoever.
        XCTAssertEqual(service.consequencePhase, .idle, "precondition: no fresh consequence in flight")

        service.handleDonationComplete()

        let settled = consequenceStore.loadAll().first { $0.id == owed.id }
        XCTAssertEqual(settled?.outcome, .completed,
                       "a paid settlement must close the obligation, not leave it owed")
        XCTAssertNotNil(settled?.settledAt, "settledAt is the sole closure for a charity settlement")
        XCTAssertEqual(consequenceStore.outstandingOwed().count, 0,
                       "the ledger must stop inviting a second donation for money already given")
        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.settlingRecordId),
                     "settling state must not outlive the settlement")
    }

    /// A fresh consequence is never a settlement. An abandoned fulfil attempt used
    /// to leave `settlingRecordId` set with nothing clearing it, so the NEXT
    /// donation's callback closed that old record and never wrote the new one.
    @MainActor
    func testTriggerCharity_clearsStaleSettlingKey() async {
        let stale = UUID()
        AppGroup.defaults.set(stale.uuidString, forKey: AppGroup.Keys.settlingRecordId)

        await service.triggerCharity(amount: 10)

        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.settlingRecordId),
                     "a fresh charity consequence must not inherit an abandoned settle attempt")
    }

    /// Ending a session closes the settle window too.
    @MainActor
    func testResetForNewSession_clearsStaleSettlingKey() {
        AppGroup.defaults.set(UUID().uuidString, forKey: AppGroup.Keys.settlingRecordId)

        service.resetForNewSession()

        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.settlingRecordId),
                     "a settle attempt must not outlive the session that followed it")
    }

    // MARK: - Ruling H: the break owes; it never moves (Slice 4, Task 5)
    //
    // Tithe never moves money on an early exit. `triggerSavings` collapses to
    // ONE path regardless of injection mode: call the notification hook,
    // record `.owed`, done. `savingsService.initiateTransfer` — the only
    // thing that could ever move money — is never reached from the break.

    /// Closure/test-injection path (the file's default `service` fixture).
    /// Mirrors `testTriggerFutureRoutsToSavings` but pins the outcome, which
    /// that routing test never did — pre-Ruling-H this path recorded
    /// `.pending`, encoding "a transfer is in flight" for a break that never
    /// initiates one.
    func testSavingsBreak_recordsOwedNeverPending_closurePath() async {
        await service.trigger(
            method: .future,
            titheAmount: 25.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "u1"
        )

        let records = consequenceStore.loadAll()
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(records[0].method, .future)
        XCTAssertEqual(records[0].outcome, .owed,
                       "Visible .owed — settleable from the ledger — never silent .pending (Ruling H)")
        XCTAssertTrue(records[0].isOutstanding)
        XCTAssertNil(records[0].settledAt)
        XCTAssertEqual(dispatcher.savingsCallCount, 1, "the dispatch hook still fires")
    }

    /// Service-injection path with a REAL `SavingsConsequenceService` and a
    /// legacy POA authorization string present — the exact condition that
    /// used to route into `initiateTransfer`. `LinkedAccountStore` reads the
    /// real Keychain with no injectable seam (confirmed: `KeychainService` is
    /// static, no test double), so this test does not seed a linked account —
    /// it doesn't need to. The collapsed `triggerSavings` no longer reads
    /// `linkedAccountStore` or the authorization string at all; the account
    /// state is irrelevant to the outcome now.
    ///
    /// The discriminating signal is `onTriggerSavings` firing exactly once
    /// even though a `savingsService` IS injected: the OLD branching
    /// (`guard let savingsService = savingsService else { closure path }`)
    /// would have taken the SERVICE branch the instant a savingsService is
    /// present and never called the closure at all, regardless of Keychain
    /// state. `savingsService.transferState` staying `.idle` corroborates
    /// that `initiateTransfer` — the only call that could move money — never
    /// ran (it would have flipped to `.initiating` then `.completed`/`.failed`).
    ///
    /// Mutant that must die: restore the `guard let savingsService = savingsService
    /// else { ... }` branch (routing an injected savingsService into the old
    /// linked-account/authorization/initiateTransfer chain instead of always
    /// calling the closure). Under that mutant `savingsCallCount` stays 0.
    func testSavingsBreak_initiatesNoTransfer_servicePath() async {
        // Even WITH an authorization text present — the text no longer
        // authorizes anything Tithe does.
        UserDefaults.standard.set("legacy text", forKey: "tithe.poa.authorizationText")
        defer { UserDefaults.standard.removeObject(forKey: "tithe.poa.authorizationText") }

        let store = consequenceStore!
        let d = dispatcher!
        let savings = await MainActor.run { SavingsConsequenceService(mode: .mock) }
        let svc = await MainActor.run {
            ConsequenceService(
                consequenceStore: store,
                savingsService: savings,
                onTriggerSavings: { amount in
                    d.savingsCallCount += 1
                    d.lastSavingsAmount = amount
                }
            )
        }

        await svc.trigger(
            method: .future,
            titheAmount: 25.0,
            fitnessGoal: nil,
            sessionScheduledEnd: Date(),
            userId: "u1"
        )

        let records = store.loadAll()
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(records[0].method, .future)
        XCTAssertEqual(records[0].outcome, .owed)
        XCTAssertTrue(records[0].isOutstanding)
        XCTAssertNil(records[0].settledAt)
        XCTAssertEqual(d.savingsCallCount, 1,
                       "the collapsed path calls the hook even with a savingsService injected")
        let transferState = await MainActor.run { savings.transferState }
        XCTAssertEqual(transferState, .idle, "Tithe never initiates a transfer")
    }
}
