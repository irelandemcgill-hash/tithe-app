import Foundation

// MARK: - LinkAccountsHandoff
//
// Part 2 plan 2, Task 6 (staged proposal on `proposal/link-accounts-live-bridge`; money-path
// HARD GATE, founder converts). `Screen9B_LinkAccounts.handleLinkSuccess` (shipped `:515-613`)
// ran the Dwolla-funding-source-plus-identity-verification sequence (source) and the
// token-exchange-plus-funding-source sequence (destination) privately, once per screen. This
// enum is the ONE shared copy of those two sequences: Screen9B calls it from its own
// `handleLinkSuccess`, and `LinkAccountsLiveBridge` (this task's live conformer) calls it from
// its own success handling. Neither caller duplicates the Dwolla/Plaid decision logic; neither
// re-implements it.
//
// Left OUT of this enum, deliberately: `bankService.handleSuccess(...)` / `bankService
// .activeHandler = nil`, and the mode branch itself. Those run unconditionally in the shipped
// sequence (both mock and live), synchronously, before any await; moving them in here would
// force every caller through an `await`, delaying the mock-mode synchronous account write the
// shipped screen relies on for its own timing. Each caller keeps that one line inline; this enum
// owns only the mode-conditional Dwolla/Plaid decision that follows it, which is the actual
// money-path hazard (the shipped code's `if bankService.mode == .live { ... } else { ... }`
// branches at `:535-611`).
enum LinkAccountsHandoff {

    /// SOURCE (checking) money-path sequence, moved out of `handleLinkSuccess`'s `.source` arm
    /// unchanged (shipped `:535-571`). Mock mode returns `.linked` immediately: no network,
    /// exactly as shipped. Live mode awaits Dwolla funding-source creation, then (non-blocking
    /// on the result) identity verification, then resets the link state, matching the shipped
    /// order exactly, and returns `.linked` only when the funding source was actually created;
    /// `.failed` otherwise, so a member is never advanced into a source account Tithe cannot
    /// debit.
    @MainActor
    static func linkSource(bankService: BankConnectionService, account: LinkedAccount) async -> LinkOutcome {
        guard bankService.mode == .live else { return .linked(account) }
        let ok = await bankService.createDwollaFundingSource(
            purpose: .source,
            accountName: "\(account.institutionName) \(account.accountName)"
        )
        let _ = await bankService.verifyAccountOwnership(purpose: .source)
        bankService.reset()
        return ok ? .linked(account) : .failed
    }

    /// DESTINATION (savings/investment) money-path sequence, moved out of `handleLinkSuccess`'s
    /// `.destination` arm unchanged (shipped `:576-600`). Mock mode returns `.linked`
    /// immediately. Live mode exchanges the public token, then awaits Dwolla funding-source
    /// creation, returning `.linked` only when the destination funding source exists: a
    /// non-ACH-routable brokerage/investment account fails here, exactly as shipped, rather than
    /// advancing into a silently broken setup.
    @MainActor
    static func linkDestination(bankService: BankConnectionService, account: LinkedAccount, publicToken: String, accountId: String) async -> LinkOutcome {
        guard bankService.mode == .live else { return .linked(account) }
        await bankService.exchangePublicToken(publicToken, accountId: accountId)
        let ok = await bankService.createDwollaFundingSource(
            purpose: .destination,
            accountName: "\(account.institutionName) \(account.accountName)"
        )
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
