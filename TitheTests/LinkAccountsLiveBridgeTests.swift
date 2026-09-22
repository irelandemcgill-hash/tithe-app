import XCTest
@testable import Tithe

// MARK: - LinkAccountsHandoffTests
//
// Part 2 plan 2, Task 6 v2 (staged proposal on `proposal/link-accounts-live-bridge`; money-path
// HARD GATE). Covers `LinkAccountsHandoff` (the shared witness sequence) and
// `LinkAccountsLiveBridge` (the `LinkAccountsBridge` conformer over it). Re-based on the witness
// model 2026-09-11: an account is linked when Plaid returns it and the public-token exchange
// succeeds, with no funding source. `FUTURE-PATH-SELF-TRANSFER.md` is the ratified model.
//
// Money-rail coverage posture mirrors `BankConnectionServiceTests`' own doc comment: mock mode
// (zero network) plus pure logic, never a real backend call. `verifyAccountOwnership` and
// `exchangePublicToken` DO call Firebase Functions when `mode == .live`, and `recordConsent` does
// so UNCONDITIONALLY regardless of mode; `FirebaseApp.configure()` runs at the test host's own
// launch (`TitheApp.swift:74`), so a naive `mode: .live` `BankConnectionService` in a test would
// reach the real backend. `RecordingBankConnectionService` below overrides those methods (plus
// `createDwollaFundingSource`, kept ONLY so the witness-model tests can assert ZERO calls reach
// it, the honest-refusal stub is otherwise never exercised here) so the live branch of
// `LinkAccountsHandoff` can be exercised at runtime, deterministically, with zero network.
@MainActor
final class LinkAccountsHandoffTests: XCTestCase {

    private func fixtureAccount(institutionName: String = "Chase", accountName: String = "Checking",
                                 accountMask: String = "4289", accountType: String = "checking") -> LinkedAccount {
        LinkedAccount(institutionName: institutionName, accountName: accountName, accountMask: accountMask, accountType: accountType)
    }

    // MARK: - linkSource

    func test_linkSource_mockMode_returnsLinkedImmediately_noNetwork() async {
        let bankService = BankConnectionService(mode: .mock)
        let account = fixtureAccount()
        let outcome = await LinkAccountsHandoff.linkSource(bankService: bankService, account: account, publicToken: "pub", accountId: "acct-1")
        XCTAssertEqual(outcome, .linked(account))
    }

    func test_linkSource_liveMode_exchangeSucceeds_returnsLinkedAndVerifiesThenResets() async {
        let bankService = RecordingBankConnectionService()
        bankService.stubbedExchangeOK = true
        let account = fixtureAccount()

        let outcome = await LinkAccountsHandoff.linkSource(bankService: bankService, account: account, publicToken: "pub-token", accountId: "acct-1")

        XCTAssertEqual(outcome, .linked(account))
        XCTAssertEqual(bankService.exchangePublicTokenCalls.count, 1)
        XCTAssertEqual(bankService.exchangePublicTokenCalls.first?.publicToken, "pub-token")
        XCTAssertEqual(bankService.exchangePublicTokenCalls.first?.accountId, "acct-1")
        XCTAssertEqual(bankService.verifyAccountOwnershipCalls, [.source])
        XCTAssertEqual(bankService.linkState, .idle, "reset() runs even on success")
        XCTAssertEqual(bankService.createDwollaFundingSourceCalls.count, 0, "witness model: no funding source")
    }

    /// NAMED MUTANT (w): "make linkSource ignore the exchange result." The mutation replaces
    /// `return ok ? .linked(account) : .failed` with `return .linked(account)` in
    /// `LinkAccountsHandoff.linkSource`: this test is the one that fails when that happens, since
    /// the stubbed exchange explicitly reports failure here.
    func test_linkSource_liveMode_exchangeFails_returnsFailed() async {
        let bankService = RecordingBankConnectionService()
        bankService.stubbedExchangeOK = false
        let outcome = await LinkAccountsHandoff.linkSource(bankService: bankService, account: fixtureAccount(), publicToken: "pub", accountId: "acct-1")
        XCTAssertEqual(outcome, .failed)
        XCTAssertEqual(bankService.verifyAccountOwnershipCalls, [.source], "identity verification still runs; it is non-blocking, not skipped")
        XCTAssertEqual(bankService.linkState, .idle, "reset() runs when the exchange fails too, exactly as shipped")
        XCTAssertEqual(bankService.createDwollaFundingSourceCalls.count, 0, "witness model: a failing exchange never falls back to a funding source")
    }

    // MARK: - linkDestination

    func test_linkDestination_mockMode_returnsLinkedImmediately_noNetwork() async {
        let bankService = BankConnectionService(mode: .mock)
        let account = fixtureAccount(institutionName: "Ally Bank", accountName: "Savings", accountMask: "7731", accountType: "savings")
        let outcome = await LinkAccountsHandoff.linkDestination(bankService: bankService, account: account, publicToken: "pub", accountId: "acct-1")
        XCTAssertEqual(outcome, .linked(account))
    }

    func test_linkDestination_liveMode_exchangeSucceeds_returnsLinked() async {
        let bankService = RecordingBankConnectionService()
        bankService.stubbedExchangeOK = true
        let account = fixtureAccount(institutionName: "Ally Bank", accountName: "Savings", accountMask: "7731", accountType: "savings")

        let outcome = await LinkAccountsHandoff.linkDestination(bankService: bankService, account: account, publicToken: "pub-token", accountId: "acct-1")

        XCTAssertEqual(outcome, .linked(account))
        XCTAssertEqual(bankService.exchangePublicTokenCalls.count, 1)
        XCTAssertEqual(bankService.exchangePublicTokenCalls.first?.publicToken, "pub-token")
        XCTAssertEqual(bankService.exchangePublicTokenCalls.first?.accountId, "acct-1")
    }

    /// NAMED MUTANT (x): "call createDwollaFundingSource again in linkDestination." The witness
    /// model retires the funding source entirely from this path: this pin asserts ZERO calls,
    /// so reintroducing a `createDwollaFundingSource` call anywhere inside `linkDestination`
    /// fails it (a "the pin must fail" test, per the brief: the mutation is adding a call the
    /// pin says must never happen, not changing a return value).
    func test_linkDestination_liveMode_neverCallsCreateDwollaFundingSource() async {
        let bankService = RecordingBankConnectionService()
        bankService.stubbedExchangeOK = true
        let outcome = await LinkAccountsHandoff.linkDestination(bankService: bankService, account: fixtureAccount(), publicToken: "pub", accountId: "acct-1")
        guard case .linked = outcome else {
            return XCTFail("expected .linked, got \(outcome)")
        }
        XCTAssertEqual(bankService.createDwollaFundingSourceCalls.count, 0, "witness model: linkDestination must never call createDwollaFundingSource")
    }

    func test_linkDestination_liveMode_exchangeFails_returnsFailed() async {
        let bankService = RecordingBankConnectionService()
        bankService.stubbedExchangeOK = false
        let outcome = await LinkAccountsHandoff.linkDestination(bankService: bankService, account: fixtureAccount(), publicToken: "pub", accountId: "")
        XCTAssertEqual(outcome, .failed)
        XCTAssertEqual(bankService.createDwollaFundingSourceCalls.count, 0, "witness model: a failing exchange never falls back to a funding source")
    }

    // MARK: - recordCommitment

    /// NAMED MUTANT (q): "skip recordConsent in recordCommitment." The mutation removes the
    /// `Task { await bankService.recordConsent(...) }` line from `LinkAccountsHandoff
    /// .recordCommitment`: this test's `fulfillment(of:timeout:)` times out when that happens,
    /// since nothing ever fulfills the expectation.
    func test_recordCommitment_writesUserDefaultsAndFiresRecordConsent() async {
        let bankService = RecordingBankConnectionService()
        let recorded = expectation(description: "recordConsent called")
        bankService.recordConsentExpectation = recorded
        addTeardownBlock {
            UserDefaults.standard.removeObject(forKey: "tithe.commitment.text")
            UserDefaults.standard.removeObject(forKey: "tithe.commitment.acceptedAt")
        }

        LinkAccountsHandoff.recordCommitment(bankService: bankService, amount: 25, destinationLabel: "Savings")

        await fulfillment(of: [recorded], timeout: 2.0)
        let expectedText = LinkCommitmentText.text(amount: 25, destinationLabel: "Savings")
        XCTAssertEqual(UserDefaults.standard.string(forKey: "tithe.commitment.text"), expectedText)
        XCTAssertNotNil(UserDefaults.standard.object(forKey: "tithe.commitment.acceptedAt"))
        XCTAssertEqual(bankService.recordConsentCalls.count, 1)
        XCTAssertEqual(bankService.recordConsentCalls.first?.type, "commitment")
        XCTAssertEqual(bankService.recordConsentCalls.first?.text, expectedText)
    }
}

// MARK: - LinkAccountsLiveBridgeTests

@MainActor
final class LinkAccountsLiveBridgeTests: XCTestCase {

    // MARK: - requestLink, mock mode (full round trip through fetchLinkToken, zero network)

    func test_requestLink_mockMode_source_returnsLinkedChaseAccount_andNeverPresentsPlaid() async {
        let bankService = BankConnectionService(mode: .mock)
        let bridge = LinkAccountsLiveBridge(bankService: bankService, state: OnboardingState())

        let outcome = await bridge.requestLink(purpose: .source)

        guard case .linked(let account) = outcome else {
            return XCTFail("expected .linked, got \(outcome)")
        }
        XCTAssertEqual(account.institutionName, "Chase")
        XCTAssertEqual(account.accountMask, "4289")
        XCTAssertNil(bridge.pendingLinkToken, "mock mode synthesizes success without presenting Plaid")
    }

    func test_requestLink_mockMode_destination_returnsLinkedAllyAccount_neverVerifies() async {
        let bankService = BankConnectionService(mode: .mock)
        let bridge = LinkAccountsLiveBridge(bankService: bankService, state: OnboardingState())

        let outcome = await bridge.requestLink(purpose: .destination)

        guard case .linked(let account) = outcome else {
            return XCTFail("expected .linked, got \(outcome)")
        }
        XCTAssertEqual(account.institutionName, "Ally Bank")
        XCTAssertFalse(bridge.isVerifyingDestination, "mock mode never sets isVerifyingDestination, mirroring the shipped screen")
    }

    func test_requestLink_tokenFetchFailure_returnsFailed() async {
        let bankService = BankConnectionService(mode: .mock)
        bankService.shouldFailMock = true
        let bridge = LinkAccountsLiveBridge(bankService: bankService, state: OnboardingState())

        let outcome = await bridge.requestLink(purpose: .source)

        XCTAssertEqual(outcome, .failed)
    }

    // MARK: - presentPlaidLink continuation (bypasses fetchLinkToken's own network dependency)

    func test_presentPlaidLink_exited_returnsExitedAndResetsLinkState() async {
        let bankService = BankConnectionService(mode: .mock)
        await bankService.fetchLinkToken() // moves linkState off .idle so handleExit()'s reset is observable
        let bridge = LinkAccountsLiveBridge(bankService: bankService, state: OnboardingState())

        async let outcome = bridge.presentPlaidLink(token: "tok", purpose: .source)
        while bridge.pendingLinkToken == nil { await Task.yield() }
        XCTAssertEqual(bridge.pendingLinkToken, "tok")

        bridge.resolvePresentation(.exited)

        let result = await outcome
        XCTAssertEqual(result, .exited)
        XCTAssertNil(bridge.pendingLinkToken)
        XCTAssertEqual(bankService.linkState, .idle)
    }

    func test_presentPlaidLink_success_mockModeBankService_returnsLinkedAndClearsPendingToken() async {
        let bankService = BankConnectionService(mode: .mock)
        let bridge = LinkAccountsLiveBridge(bankService: bankService, state: OnboardingState())

        async let outcome = bridge.presentPlaidLink(token: "tok", purpose: .source)
        while bridge.pendingLinkToken == nil { await Task.yield() }

        bridge.resolvePresentation(.success(
            publicToken: "pub", institutionName: "Chase", accountName: "Checking",
            accountMask: "4289", accountType: "checking", accountId: "acct-1"
        ))

        let result = await outcome
        guard case .linked(let account) = result else {
            return XCTFail("expected .linked, got \(result)")
        }
        XCTAssertEqual(account.institutionName, "Chase")
        XCTAssertNil(bridge.pendingLinkToken)
    }

    /// Witness model: the only live-mode await left in `linkDestination` is the public-token
    /// exchange (no funding source), so `isVerifyingDestination` must hold true across THAT
    /// await now. Gates `exchangePublicToken` (rather than the retired `createDwollaFundingSource`
    /// gate this test used before the re-base) to prove the flag is set before the exchange is
    /// entered and cleared only once it resolves.
    func test_presentPlaidLink_destination_liveMode_isVerifyingDestinationTrueWhileExchangeIsInFlight() async {
        let bankService = RecordingBankConnectionService()
        bankService.stubbedExchangeOK = true
        bankService.gateExchange = true
        let bridge = LinkAccountsLiveBridge(bankService: bankService, state: OnboardingState())

        XCTAssertFalse(bridge.isVerifyingDestination)
        async let outcome = bridge.presentPlaidLink(token: "tok", purpose: .destination)
        while bridge.pendingLinkToken == nil { await Task.yield() }

        bridge.resolvePresentation(.success(
            publicToken: "pub", institutionName: "Ally Bank", accountName: "Savings",
            accountMask: "7731", accountType: "savings", accountId: "acct-2"
        ))

        // Wait until exchangePublicToken has actually been entered, proving isVerifyingDestination
        // was set true before the gate (not merely before the resolve chain started), then hold
        // there and assert, before releasing the gate.
        while bankService.exchangePublicTokenCalls.isEmpty { await Task.yield() }
        XCTAssertTrue(bridge.isVerifyingDestination, "must be true while the exchange is in flight")

        bankService.openExchangeGate()
        let result = await outcome

        guard case .linked = result else {
            return XCTFail("expected .linked, got \(result)")
        }
        XCTAssertFalse(bridge.isVerifyingDestination, "cleared once resolution completes")
    }

    // MARK: - abandonPresentation (Task 6 fix round 1, review I1)

    /// Test (a) from the review's I1 fix: start `presentPlaidLink`, abandon while it is
    /// suspended waiting on Plaid, expect `.exited`, a cleared `pendingLinkToken`, and the bank
    /// service reset to `.idle`, exactly as a real Plaid exit would leave it.
    func test_abandonPresentation_duringPresentPlaidLink_returnsExitedAndClearsState() async {
        let bankService = BankConnectionService(mode: .mock)
        await bankService.fetchLinkToken() // moves linkState off .idle so the reset is observable
        let bridge = LinkAccountsLiveBridge(bankService: bankService, state: OnboardingState())

        async let outcome = bridge.presentPlaidLink(token: "tok", purpose: .source)
        while bridge.pendingLinkToken == nil { await Task.yield() }

        bridge.abandonPresentation()

        let result = await outcome
        XCTAssertEqual(result, .exited)
        XCTAssertNil(bridge.pendingLinkToken)
        XCTAssertEqual(bankService.linkState, .idle)
    }

    /// Test (b) from the review's I1 fix: start `requestLink` on a mock service (its
    /// `fetchLinkToken()` sleeps 1.5s), abandon before that fetch resolves, and expect `.exited`
    /// with `pendingLinkToken` never set, proving the generation check discards the fetch's
    /// result rather than presenting Plaid for a flow that is already gone.
    func test_abandonPresentation_duringRequestLinkFetch_returnsExitedAndNeverPresentsPlaid() async {
        let bankService = BankConnectionService(mode: .mock)
        let bridge = LinkAccountsLiveBridge(bankService: bankService, state: OnboardingState())

        async let outcome = bridge.requestLink(purpose: .source)
        while bankService.linkState != .loading { await Task.yield() }

        bridge.abandonPresentation()

        let result = await outcome
        XCTAssertEqual(result, .exited)
        XCTAssertNil(bridge.pendingLinkToken, "the abandoned fetch's result never triggers a presentation")
    }

    // MARK: - Audit A2 (2026-09-22, PROPOSED patch, unapplied on the branch)
    //
    // The bridge's source branch called `bankService.recordLinkedAccount(_:)` BEFORE awaiting
    // the exchange, so a public token the backend never exchanged still left a linked account
    // in the Keychain; relaunch then skipped the link step for a bank Tithe cannot witness. The
    // record must follow a `.linked` outcome, and a `.failed` one must leave the store empty.
    // Same Keychain-clearing discipline as `LinkedAccountStoreTests`.

    private func clearSourceKeychain() {
        KeychainService.clear()
        KeychainService.clear(key: .source)
    }

    func test_presentPlaidLink_source_liveMode_exchangeFails_leavesLinkedAccountStoreEmpty() async {
        clearSourceKeychain()
        defer { clearSourceKeychain() }
        let bankService = RecordingBankConnectionService()
        bankService.stubbedExchangeOK = false
        let bridge = LinkAccountsLiveBridge(bankService: bankService, state: OnboardingState())

        async let outcome = bridge.presentPlaidLink(token: "tok", purpose: .source)
        while bridge.pendingLinkToken == nil { await Task.yield() }
        bridge.resolvePresentation(.success(
            publicToken: "pub", institutionName: "Chase", accountName: "Checking",
            accountMask: "4289", accountType: "checking", accountId: "acct-1"
        ))

        let result = await outcome
        XCTAssertEqual(result, .failed)
        XCTAssertNil(LinkedAccountStore().load(), "a failed exchange must never be remembered as a linked account")
        XCTAssertNil(bankService.linkedAccount, "the service must not publish an account the backend cannot witness")
        XCTAssertEqual(bankService.linkState, .idle, "no partial link state survives a failed exchange")
    }

    func test_presentPlaidLink_source_liveMode_exchangeSucceeds_recordsLinkedAccount() async {
        clearSourceKeychain()
        defer { clearSourceKeychain() }
        let bankService = RecordingBankConnectionService()
        bankService.stubbedExchangeOK = true
        let bridge = LinkAccountsLiveBridge(bankService: bankService, state: OnboardingState())
        let expected = LinkedAccount(institutionName: "Chase", accountName: "Checking", accountMask: "4289", accountType: "checking")

        async let outcome = bridge.presentPlaidLink(token: "tok", purpose: .source)
        while bridge.pendingLinkToken == nil { await Task.yield() }
        bridge.resolvePresentation(.success(
            publicToken: "pub", institutionName: "Chase", accountName: "Checking",
            accountMask: "4289", accountType: "checking", accountId: "acct-1"
        ))

        let result = await outcome
        XCTAssertEqual(result, .linked(expected))
        XCTAssertEqual(LinkedAccountStore().load(), expected, "a successful exchange is recorded, once")
        XCTAssertEqual(bankService.linkedAccount, expected)
        XCTAssertEqual(bankService.exchangePublicTokenCalls.count, 1, "exactly one exchange")
    }

    // MARK: - In-flight guard (Task 6 fix round 1, review I2)

    /// A second `requestLink` call while the first is still awaiting `fetchLinkToken()` refuses
    /// outright rather than re-setting `linkingPurpose` and refetching underneath the first
    /// caller. The bridge is `@MainActor`, so the second call below runs synchronously up to its
    /// own first suspension point: `requestLink`'s in-flight guard returns before any `await`,
    /// so it resolves without yielding, proving the guard (not scheduling luck) is what
    /// serializes the two calls.
    func test_requestLink_secondConcurrentCall_refusesWhileFirstInFlight() async {
        let bankService = BankConnectionService(mode: .mock)
        let bridge = LinkAccountsLiveBridge(bankService: bankService, state: OnboardingState())

        async let firstOutcome = bridge.requestLink(purpose: .source)
        while bankService.linkState != .loading { await Task.yield() }

        let secondOutcome = await bridge.requestLink(purpose: .source)
        XCTAssertEqual(secondOutcome, .failed, "a second call while one is in flight refuses outright")

        guard case .linked(let account) = await firstOutcome else {
            return XCTFail("expected the first call to still resolve .linked")
        }
        XCTAssertEqual(account.institutionName, "Chase")
    }
}

// MARK: - RecordingBankConnectionService
//
// Overrides the four methods on `BankConnectionService` that would otherwise reach Firebase
// (three of them only in live mode; `recordConsent` unconditionally) so the live branch of
// `LinkAccountsHandoff` and `LinkAccountsLiveBridge` can run at runtime with zero network. Not
// `final` restrictions on the base class prevented this (`BankConnectionService` is an ordinary,
// non-`final` `class`); this is the same subclass-as-test-double technique, applied to the one
// class in this money path that is not protocol-seamed.
//
// `createDwollaFundingSource` is overridden and its calls recorded for one reason only under the
// witness model: several tests below assert ZERO calls reach it (the mutant (x) guard); the
// override itself always refuses, matching the shipped honest-refusal stub.
@MainActor
private final class RecordingBankConnectionService: BankConnectionService {
    var stubbedExchangeOK = true
    var gateExchange = false
    var recordConsentExpectation: XCTestExpectation?

    private(set) var createDwollaFundingSourceCalls: [(purpose: LinkingPurpose, accountName: String?)] = []
    private(set) var verifyAccountOwnershipCalls: [LinkingPurpose] = []
    private(set) var exchangePublicTokenCalls: [(publicToken: String, accountId: String)] = []
    private(set) var recordConsentCalls: [(type: String, text: String?)] = []

    private var exchangeGateContinuation: CheckedContinuation<Void, Never>?

    init() {
        super.init(mode: .live)
    }

    /// Resumes an `exchangePublicToken` call parked mid-flight by `gateExchange`.
    func openExchangeGate() {
        exchangeGateContinuation?.resume()
        exchangeGateContinuation = nil
    }

    override func createDwollaFundingSource(purpose: LinkingPurpose, accountName: String? = nil) async -> Bool {
        createDwollaFundingSourceCalls.append((purpose, accountName))
        return false
    }

    override func verifyAccountOwnership(purpose: LinkingPurpose = .source) async -> IdentityMatchResult? {
        verifyAccountOwnershipCalls.append(purpose)
        return IdentityMatchResult(isMatch: true, nameScore: nil, emailScore: nil)
    }

    override func exchangePublicToken(_ publicToken: String, accountId: String = "") async -> Bool {
        exchangePublicTokenCalls.append((publicToken, accountId))
        if gateExchange {
            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                exchangeGateContinuation = continuation
            }
        }
        return stubbedExchangeOK
    }

    override func recordConsent(type: String, version: String? = nil, text: String? = nil) async {
        recordConsentCalls.append((type, text))
        recordConsentExpectation?.fulfill()
    }
}
