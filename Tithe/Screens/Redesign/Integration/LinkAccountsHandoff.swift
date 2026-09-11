import Foundation

// MARK: - LinkAccountsHandoff
//
// Part 2 plan 2, Task 6 v2 (staged proposal on `proposal/link-accounts-live-bridge`; money-path
// HARD GATE, founder converts). Re-based on the witness model 2026-09-11, per the founder's
// rulings of that date: an account is linked when Plaid returns it and the public-token exchange
// succeeds — no funding source, no ACH origination. `Screen9B_LinkAccounts.handleLinkSuccess`
// (shipped) ran this sequence privately, once per screen, before this task moved it here. This
// enum is the ONE shared copy: Screen9B calls it from its own `handleLinkSuccess`, and
// `LinkAccountsLiveBridge` (this task's live conformer) calls it from its own success handling.
// Neither caller duplicates the witness decision logic; neither re-implements it.
//
// The model this now follows is `FUTURE-PATH-SELF-TRANSFER.md`'s verified self-transfer plan:
// Tithe never originates a transfer or holds a funding source; it links the member's own
// accounts read-only, and a later read-only verification pass (Plaid Transactions/balance-delta
// matching, not built by this task) confirms the member's own transfer landed. Dwolla — the
// ACH-origination rail this sequence used to call through `createDwollaFundingSource` — was
// retired 2026-08-06 (priced out at a ~$5k/mo enterprise floor); `createDwollaFundingSource`
// stays in `BankConnectionService` as an honest, logged refusal (never deleted outright, since
// `SettingsView` still calls it — a carried follow-up, not this task's scope) but gains no new
// callers here.
//
// Left OUT of this enum, deliberately: the local linked-account bookkeeping (`BankConnectionService
// .recordLinkedAccount`/`.handleSuccess`) and the mode branch itself. Those run unconditionally in
// the shipped sequence (both mock and live), synchronously, before any await; moving them in here
// would force every caller through an `await`, delaying the mock-mode synchronous account write
// the shipped screen relies on for its own timing. Each caller keeps that bookkeeping inline; this
// enum owns only the mode-conditional witness decision that follows it — the actual money-path
// logic (the shipped code's `if bankService.mode == .live { ... } else { ... }` branches).
enum LinkAccountsHandoff {

    /// SOURCE (checking) witness sequence. Mock mode returns `.linked` immediately: no network,
    /// exactly as shipped — the caller has already recorded the account locally (`handleSuccess`
    /// in mock mode) before calling this. Live mode awaits the Plaid public-token exchange, then
    /// (non-blocking on the result, a fraud signal not a gate) Plaid Identity Match verification,
    /// then resets the link state, and returns `.linked` only when the exchange itself succeeded;
    /// `.failed` otherwise, so a member is never advanced into a source account whose access
    /// token the backend never actually holds.
    ///
    /// The caller must NOT also call `bankService.handleSuccess(...)` in live mode — that method
    /// spawns its own detached `exchangePublicToken` `Task`, which would exchange the same public
    /// token twice. Live callers instead call `bankService.recordLinkedAccount(_:)` for the same
    /// local bookkeeping `handleSuccess` performs, then await this function, which performs the
    /// ONE exchange itself.
    @MainActor
    static func linkSource(bankService: BankConnectionService, account: LinkedAccount, publicToken: String, accountId: String) async -> LinkOutcome {
        guard bankService.mode == .live else { return .linked(account) }
        let ok = await bankService.exchangePublicToken(publicToken, accountId: accountId)
        let _ = await bankService.verifyAccountOwnership(purpose: .source)
        bankService.reset()
        return ok ? .linked(account) : .failed
    }

    /// DESTINATION (savings/investment) witness sequence. Mock mode returns `.linked`
    /// immediately. Live mode exchanges the public token and returns `.linked` only when that
    /// exchange succeeded — no funding source is created or checked; the witness model verifies
    /// the member's own later transfer read-only, not at link time.
    @MainActor
    static func linkDestination(bankService: BankConnectionService, account: LinkedAccount, publicToken: String, accountId: String) async -> LinkOutcome {
        guard bankService.mode == .live else { return .linked(account) }
        let ok = await bankService.exchangePublicToken(publicToken, accountId: accountId)
        return ok ? .linked(account) : .failed
    }

    /// The complete step's three shipped writes (shipped `:481-483`): the member-visible
    /// commitment text and its acceptance timestamp, persisted locally, plus a best-effort
    /// server-side consent record. Shared so `Screen9B_LinkAccounts`'s complete-step Continue
    /// and the live bridge's `recordCommitment()` run exactly one copy. `recordConsent` is
    /// fire-and-forget in both callers, exactly as shipped (the screen advances without waiting
    /// on it).
    @MainActor
    static func recordCommitment(bankService: BankConnectionService, amount: Int, destinationLabel: String) {
        let text = LinkCommitmentText.text(amount: amount, destinationLabel: destinationLabel)
        UserDefaults.standard.set(text, forKey: "tithe.commitment.text")
        UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "tithe.commitment.acceptedAt")
        Task { await bankService.recordConsent(type: "commitment", text: text) }
    }
}
