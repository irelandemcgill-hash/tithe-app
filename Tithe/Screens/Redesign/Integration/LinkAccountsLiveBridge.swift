import Foundation

// MARK: - LinkAccountsLiveBridge
//
// Part 2 plan 2, Task 6 v2 (staged proposal on `proposal/link-accounts-live-bridge`, cut from the
// lane's Task 5 head; money-path HARD GATE, founder converts). The live `LinkAccountsBridge`
// conformer Task 5's own doc comment named as follow-up work: this type is what would let
// `RedesignLinkFlow` render on every launch, not only a DEBUG `-titheSeedLink` one. NOT wired
// into the LANE's container: landing that wiring is the founder's conversion step, not this
// branch's.
//
// Re-based on the witness model 2026-09-11 (founder rulings that date): the sequence below is
// Plaid link, then public-token exchange, then read-only verification: no funding source, no
// ACH origination. `FUTURE-PATH-SELF-TRANSFER.md` is the ratified model; Dwolla, the rail this
// sequence used to call through, was retired 2026-08-06.
//
// Presents Plaid the way `Screen9B_LinkAccounts` does (`:95-114`): a `.sheet` over
// `PlaidLinkView`. Since this type is not itself a View, it cannot own that sheet, so it exposes
// `pendingLinkToken` (published) so `RedesignLinkFlow` can attach the sheet and forward Plaid's
// own `onSuccess`/`onExit` callbacks back through `resolvePresentation(_:)`, which resumes the
// continuation `presentPlaidLink(token:purpose:)` is suspended on.
@MainActor
final class LinkAccountsLiveBridge: ObservableObject, LinkAccountsBridge {

    /// What `resolvePresentation(_:)` hands back to the suspended `presentPlaidLink` call.
    /// Mirrors `PlaidLinkView`'s own `onSuccess`/`onExit` closure shapes exactly (`:14-15`).
    enum PlaidPresentationResult {
        case success(publicToken: String, institutionName: String, accountName: String, accountMask: String, accountType: String, accountId: String)
        case exited
    }

    private let bankService: BankConnectionService
    private let state: OnboardingState

    /// Observed by `RedesignLinkFlow`'s sheet: non-nil while Plaid should be presented.
    @Published var pendingLinkToken: String?

    /// Hides "I'll do this later" the same shipped moment `Screen9B_LinkAccounts` does
    /// (`:470-474`, `:583`): only while a LIVE destination link is verifying. Mock mode never
    /// sets this true, matching the shipped screen's own mode-gated `isVerifyingDestination`.
    @Published private(set) var isVerifyingDestination = false

    /// W-2 / F2 (whole-plan review, 2026-09-19). The member-facing line for the outcome
    /// `requestLink` is about to return. It was already being computed on the token-fetch arm
    /// below and handed to `TitheLog` alone: the redesign route swallowed every failure while
    /// the two shipped surfaces on the same rail showed it. Published now so
    /// `RedesignLinkFlowModel` can carry it to the step that failed.
    ///
    /// Every value comes from `BankConnectionService.memberLine(for:purpose:)`, the same mapper
    /// `Screen9B_LinkAccounts.linkFailureLine` (`:651-656`) and `SettingsView.linkFailureLine`
    /// (`:964-969`) use — no string is written here. Cleared at the start of every attempt, so a
    /// stale line can never explain a new outcome, and left nil for `.linked` and for `.exited`.
    @Published private(set) var failureLine: String?

    private var pendingContinuation: CheckedContinuation<PlaidPresentationResult, Never>?

    /// Task 6 fix round 1 (review I2): true while `requestLink` is between its
    /// `fetchLinkToken()` call and its return, so a second concurrent call refuses instead of
    /// re-setting `linkingPurpose`/refetching underneath the first caller.
    private var isRequestInFlight = false

    /// Task 6 fix round 1 (review I1): bumped by `abandonPresentation()`. `requestLink` reads
    /// this before and after its `fetchLinkToken()` await; a mismatch means the flow that made
    /// the request is gone, so the fetch's result (a link token that would otherwise trigger an
    /// unbidden Plaid presentation on the NEXT visit to `.linkAccounts`) is discarded.
    private var generation = 0

    init(bankService: BankConnectionService, state: OnboardingState) {
        self.bankService = bankService
        self.state = state
    }

    // MARK: - LinkAccountsBridge

    /// Mirrors `Screen9B_LinkAccounts`'s own request sequence: set the purpose, fetch a link
    /// token, then react to the state the fetch actually reached (`:201-216`, `:290-304`). Mock
    /// mode synthesizes success the way `mockLinkSuccess()` does (`:502-511`); live mode presents
    /// Plaid and awaits its outcome.
    ///
    /// Task 6 fix round 1 (review I1, I2): refuses a second concurrent call outright
    /// (`isRequestInFlight`), and returns `.exited` rather than acting on a stale fetch if
    /// `abandonPresentation()` ran while `fetchLinkToken()` was in flight (the generation moved).
    func requestLink(purpose: LinkPurpose) async -> LinkOutcome {
        guard !isRequestInFlight else { return .failed }
        isRequestInFlight = true
        defer { isRequestInFlight = false }
        // W-2: this attempt answers for itself. A line left over from the previous one would
        // explain the wrong outcome on the screen the member is looking at now.
        failureLine = nil

        let requestGeneration = generation
        bankService.linkingPurpose = bankLinkingPurpose(for: purpose)
        await bankService.fetchLinkToken()
        guard requestGeneration == generation else { return .exited }

        switch bankService.linkState {
        case .ready(let token):
            if bankService.mode == .mock {
                return await resolveMockSuccess(purpose: purpose)
            }
            return await presentPlaidLink(token: token, purpose: purpose)
        case .error(let linkError):
            let memberLine = BankConnectionService.memberLine(for: linkError, purpose: bankLinkingPurpose(for: purpose))
            TitheLog.plaid.error("LinkAccountsLiveBridge.requestLink: \(memberLine)")
            failureLine = memberLine
            return .failed
        case .idle, .loading, .success:
            // fetchLinkToken() always resolves to .ready or .error before returning; these
            // three are unreachable in practice, kept only for exhaustiveness over
            // PlaidLinkState. W-2: unreachable is not the same as silent — if one ever does
            // land, the member gets the mapper's generic line rather than a dead tap.
            failureLine = linkFailureLine(purpose: bankLinkingPurpose(for: purpose))
            return .failed
        }
    }

    /// Task 6 fix round 1 (review I1). Called from `RedesignLinkFlow`'s sheet modifier's
    /// `.onDisappear`: the flow (and its `@StateObject` model) is being torn down, but this
    /// bridge is cached for the container's lifetime, so anything still pending here would
    /// otherwise survive to the next visit. Resumes any suspended `presentPlaidLink` as
    /// `.exited` (so it returns instead of leaking its continuation), resets the bank service
    /// the same way a real Plaid exit does, clears `pendingLinkToken` so no stale sheet
    /// reappears, and bumps `generation` so an in-flight `requestLink`'s `fetchLinkToken()`
    /// await notices on return and discards its result.
    func abandonPresentation() {
        pendingContinuation?.resume(returning: .exited)
        pendingContinuation = nil
        bankService.handleExit()
        pendingLinkToken = nil
        generation += 1
    }

    /// The complete step's writes (shipped `:481-483`), through the shared
    /// `LinkAccountsHandoff.recordCommitment` both this bridge and Screen9B call.
    func recordCommitment() async {
        LinkAccountsHandoff.recordCommitment(
            bankService: bankService,
            amount: Int(state.titheAmount),
            destinationLabel: state.destinationType.label
        )
    }

    // MARK: - Mock success (mirrors Screen9B's own mockLinkSuccess, `:502-511`)

    private func resolveMockSuccess(purpose: LinkPurpose) async -> LinkOutcome {
        let mock = bankService.mockLinkedAccount
        return await resolve(
            purpose: purpose,
            publicToken: mock.publicToken,
            institutionName: mock.institutionName,
            accountName: mock.accountName,
            accountMask: mock.accountMask,
            accountType: mock.accountType,
            accountId: ""
        )
    }

    // MARK: - Live presentation

    /// Presents Plaid via `pendingLinkToken` (observed by `RedesignLinkFlow`'s sheet) and
    /// suspends until `resolvePresentation(_:)` resumes it. Not `private`, so tests can drive
    /// the presentation/continuation plumbing directly without a real `fetchLinkToken()` network
    /// round trip (`requestLink` itself is the only production call site).
    func presentPlaidLink(token: String, purpose: LinkPurpose) async -> LinkOutcome {
        // Task 6 fix round 1 (review I2): a second call while one is already pending would
        // overwrite `pendingContinuation`, releasing the first caller's continuation un-resumed.
        guard pendingContinuation == nil else { return .failed }
        let result = await withCheckedContinuation { (continuation: CheckedContinuation<PlaidPresentationResult, Never>) in
            pendingContinuation = continuation
            pendingLinkToken = token
        }
        switch result {
        case .exited:
            bankService.handleExit()
            return .exited
        case .success(let publicToken, let institutionName, let accountName, let accountMask, let accountType, let accountId):
            return await resolve(
                purpose: purpose,
                publicToken: publicToken,
                institutionName: institutionName,
                accountName: accountName,
                accountMask: accountMask,
                accountType: accountType,
                accountId: accountId
            )
        }
    }

    /// Called by `RedesignLinkFlow`'s sheet `onSuccess`/`onExit` closures in production, but not
    /// `private`, so a test can resolve a presentation it started with
    /// `presentPlaidLink(token:purpose:)` directly.
    func resolvePresentation(_ result: PlaidPresentationResult) {
        pendingLinkToken = nil
        pendingContinuation?.resume(returning: result)
        pendingContinuation = nil
    }

    // MARK: - Shared resolution

    /// W-2 / F2. The one seam where the public-token exchange's own failure becomes a line the
    /// member reads. `LinkAccountsHandoff.linkSource`/`linkDestination` answer `.failed` without
    /// a line (they are shared with two shipped screens, which each map it themselves), so the
    /// mapping happens here, identically: `Screen9B_LinkAccounts.linkFailureLine` (`:651-656`)
    /// and `SettingsView.linkFailureLine` (`:964-969`) are the precedent this copies.
    private func resolve(purpose: LinkPurpose, publicToken: String, institutionName: String, accountName: String,
                          accountMask: String, accountType: String, accountId: String) async -> LinkOutcome {
        let outcome = await exchange(purpose: purpose, publicToken: publicToken, institutionName: institutionName,
                                     accountName: accountName, accountMask: accountMask, accountType: accountType,
                                     accountId: accountId)
        if case .failed = outcome {
            failureLine = linkFailureLine(purpose: bankLinkingPurpose(for: purpose))
        }
        return outcome
    }

    /// The member-facing line for a `.failed` outcome, byte-identical in behaviour to the two
    /// shipped copies named above: the live `linkState` error where there is one, falling back
    /// to `.linkError`'s own generic mapping (which ignores its payload) where the handoff has
    /// already reset the state. No string is written here; every value is `CopyBank.LinkFailure`.
    private func linkFailureLine(purpose: BankConnectionService.LinkingPurpose) -> String {
        if case .error(let linkError) = bankService.linkState {
            return BankConnectionService.memberLine(for: linkError, purpose: purpose)
        }
        return BankConnectionService.memberLine(for: .linkError(""), purpose: purpose)
    }

    private func exchange(purpose: LinkPurpose, publicToken: String, institutionName: String, accountName: String,
                          accountMask: String, accountType: String, accountId: String) async -> LinkOutcome {
        let account = LinkedAccount(institutionName: institutionName, accountName: accountName, accountMask: accountMask, accountType: accountType)

        switch purpose {
        case .source:
            // Task 6 v2 (witness model): live mode must NOT call `handleSuccess`: it would
            // spawn its own detached `exchangePublicToken` `Task`, exchanging the same public
            // token a second time alongside the one `LinkAccountsHandoff.linkSource` below
            // awaits. `recordLinkedAccount` performs the same local bookkeeping without the
            // exchange. Mock mode keeps calling `handleSuccess` as shipped: it never exchanges
            // in mock, so there is nothing to double.
            //
            // Audit A2 (2026-09-22, PROPOSED). Live mode records the account only AFTER the
            // awaited exchange answers `.linked`: an account the backend holds no access token
            // for was being saved to the Keychain before the exchange, so a failed link relaunched
            // as a linked one and the link step was skipped. On `.failed` the store, the
            // service's `linkedAccount` and `linkState` (already `.idle` from the handoff's own
            // `reset()`) are left untouched; the spent Plaid handler is cleared either way, the
            // same clear `recordLinkedAccount` used to perform up front (and `.destination`
            // below performs itself).
            if bankService.mode == .live {
                bankService.activeHandler = nil
                let outcome = await LinkAccountsHandoff.linkSource(bankService: bankService, account: account, publicToken: publicToken, accountId: accountId)
                if case .linked = outcome {
                    bankService.recordLinkedAccount(account)
                }
                return outcome
            }
            bankService.handleSuccess(
                publicToken: publicToken,
                institutionName: institutionName,
                accountName: accountName,
                accountMask: accountMask,
                accountType: accountType,
                accountId: accountId
            )
            let outcome = await LinkAccountsHandoff.linkSource(bankService: bankService, account: account, publicToken: publicToken, accountId: accountId)
            // Task 6 fix round 1 (review M1): the shipped mock branch resets `linkState` back
            // to `.idle` after a mock source link (`Screen9B_LinkAccounts.swift`'s own mock
            // branch, outside the handoff); `LinkAccountsHandoff.linkSource` only resets in
            // live mode, so the bridge does the mock-mode reset here itself.
            bankService.reset()
            return outcome

        case .destination:
            bankService.activeHandler = nil
            guard bankService.mode == .live else {
                return await LinkAccountsHandoff.linkDestination(bankService: bankService, account: account, publicToken: publicToken, accountId: accountId)
            }
            isVerifyingDestination = true
            let outcome = await LinkAccountsHandoff.linkDestination(bankService: bankService, account: account, publicToken: publicToken, accountId: accountId)
            isVerifyingDestination = false
            return outcome
        }
    }

    private func bankLinkingPurpose(for purpose: LinkPurpose) -> BankConnectionService.LinkingPurpose {
        purpose == .source ? .source : .destination
    }
}
