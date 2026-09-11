import Foundation
import SwiftUI
import FirebaseAuth
import FirebaseFirestore
import FirebaseFunctions
import LinkKit

/// Manages the Plaid Link bank connection flow.
/// In DEBUG builds, uses a mock that simulates the flow without real credentials.
/// In RELEASE builds, calls the Firebase backend to create link tokens and exchange public tokens.
@MainActor
class BankConnectionService: ObservableObject {

    enum Mode {
        case live
        case mock
    }

    /// Tracks which account the current Plaid Link session is linking.
    /// Set before launching Plaid Link so handleSuccess knows where to store the result.
    enum LinkingPurpose {
        case source      // checking — where money is debited
        case destination // savings/investment — where money is credited
    }

    /// Maps a Plaid Link failure to the member-facing line for the given
    /// purpose. Pure — no side effects, no I/O — so Screen9B's onChange
    /// handlers can call it directly. Before this existed, a `.error`
    /// PlaidLinkState reaching those handlers matched nothing at all: the
    /// member tapped Connect, the spinner stopped, and nothing else happened.
    ///
    /// New failure copy speaks only about the connection (D10 register):
    /// never verification, watching, or the transfer.
    ///
    /// `nonisolated` deliberately: this touches no actor-isolated state, and
    /// Screen9B's onChange callbacks (and this test suite) call it from
    /// contexts that should not need to hop onto the main actor for a pure
    /// string mapping.
    nonisolated static func memberLine(for error: PlaidLinkError, purpose: LinkingPurpose) -> String {
        switch error {
        case .tokenFetchFailed:
            switch purpose {
            case .source: return CopyBank.LinkFailure.tokenFetchSource
            case .destination: return CopyBank.LinkFailure.tokenFetchDestination
            }
        case .linkError:
            return CopyBank.LinkFailure.exchangeFailed
        case .userExited:
            // Never actually reaches linkState as an .error case today —
            // handleExit() sets .idle instead. Kept for exhaustiveness over
            // PlaidLinkError; if that ever changes, this is the fallback.
            return CopyBank.LinkFailure.exchangeFailed
        }
    }

    // MARK: - Published State

    @Published var linkState: PlaidLinkState = .idle
    @Published var linkedAccount: LinkedAccount?

    /// Which account role is being linked in the current Plaid Link session.
    /// Defaults to .source for backward compatibility with existing flows.
    @Published var linkingPurpose: LinkingPurpose = .source

    // MARK: - Internal

    let mode: Mode
    private let store = LinkedAccountStore()

    /// For testing: set to true to simulate a failure in mock mode
    var shouldFailMock = false

    /// Active Plaid Link handler — stored so we can call `resumeAfterTermination(from:)` on OAuth redirect.
    /// Set by PlaidLinkView when the handler is created, cleared on success/exit.
    var activeHandler: (any Handler)?

    /// The current link token (when state is .ready)
    var currentLinkToken: String? {
        if case .ready(let token) = linkState { return token }
        return nil
    }

    // MARK: - Init

    init(mode: Mode? = nil) {
        if let mode {
            self.mode = mode
        } else {
            #if DEBUG
            self.mode = .mock
            #else
            self.mode = .live
            #endif
        }

        // Load any previously linked account
        self.linkedAccount = store.load()
    }

    // MARK: - Public API

    /// Begin the bank connection flow.
    /// In mock mode: simulates a delay then succeeds (or fails if shouldFailMock is set).
    /// In live mode: fetches a link token from the backend.
    func fetchLinkToken() async {
        linkState = .loading

        switch mode {
        case .mock:
            await mockFetchLinkToken()
        case .live:
            await liveFetchLinkToken()
        }
    }

    /// Called when the user successfully connects a bank account through Plaid Link.
    /// The publicToken is exchanged on the backend immediately and never persisted locally.
    func handleSuccess(publicToken: String, institutionName: String, accountName: String, accountMask: String, accountType: String, accountId: String = "") {
        let account = LinkedAccount(
            institutionName: institutionName,
            accountName: accountName,
            accountMask: accountMask,
            accountType: accountType
        )

        recordLinkedAccount(account)

        // In live mode, exchange the public token on the backend.
        // accountId is the Plaid account_id the user selected — the backend
        // persists it on the plaidItem doc so the read-only witness
        // verification (verifyAccountOwnership) knows which of the member's
        // accounts to check. (Dwolla was retired 2026-08-06; this no longer
        // feeds funding-source creation.)
        if mode == .live {
            Task {
                await exchangePublicToken(publicToken, accountId: accountId)
            }
        }
    }

    /// The local bookkeeping `handleSuccess` performs before its own detached exchange:
    /// saves the account, publishes it, and clears the active Plaid handler. Extracted
    /// (Part 2 plan 2, Task 6 v2, witness model) so a caller that awaits its own exchange
    /// through `LinkAccountsHandoff.linkSource` — rather than letting `handleSuccess` spawn
    /// a second, untracked one — can still perform this same bookkeeping. One copy of the
    /// four lines; `handleSuccess` above is the other caller.
    func recordLinkedAccount(_ account: LinkedAccount) {
        store.save(account)
        linkedAccount = account
        linkState = .success(account)
        activeHandler = nil
    }

    /// Called when the user exits Plaid Link without connecting.
    func handleExit() {
        linkState = .idle
        activeHandler = nil
    }

    /// Called when the app receives the `tithe://plaid-oauth` deep link after OAuth redirect.
    /// Passes the redirect URL back to the active Plaid Link handler to resume the flow.
    func continueFromOAuth(url: URL) {
        guard let handler = activeHandler else {
            TitheLog.plaid.warning("Plaid OAuth redirect received but no active handler — ignoring")
            return
        }
        handler.resumeAfterTermination(from: url)
    }

    // MARK: - Re-link Flow

    /// Whether the linked account needs re-authentication (bank connection went stale).
    ///
    /// Set by `checkWebhookRelinkStatus()` (Plaid webhook → Firestore flag →
    /// foreground poll). ⚠️ 2026-07 audit: no UI consumes this flag yet — a
    /// webhook-flagged broken connection is invisible until a settle attempt
    /// independently fails pre-flight. Surface a relink prompt (Settings
    /// banner / Profile "Your Redirect" section) when that screen is designed.
    /// The half-built helpers that lived here (fetchRelinkToken /
    /// markNeedsRelink / clearRelinkNeeded — zero callers) were removed by
    /// the audit; recover from git when the surface gets built.
    @Published var needsRelink: Bool = false

    /// Reason for re-link (set by webhook: "ITEM_LOGIN_REQUIRED", "USER_PERMISSION_REVOKED", etc.)
    @Published var relinkReason: String?

    // MARK: - Webhook Relink Check

    /// Checks Firestore for a `plaidNeedsRelink` flag set by the Plaid webhook Cloud Function.
    /// Call on app launch or foregrounding to proactively prompt re-authentication.
    func checkWebhookRelinkStatus() async {
        guard mode == .live,
              let uid = Auth.auth().currentUser?.uid else { return }

        do {
            let doc = try await Firestore.firestore().collection("users").document(uid).getDocument()
            guard let data = doc.data() else { return }

            if let needsRelinkFlag = data["plaidNeedsRelink"] as? Bool, needsRelinkFlag {
                needsRelink = true
                relinkReason = data["plaidRelinkReason"] as? String
                TitheLog.bank.warning("Webhook flagged re-link needed: \(self.relinkReason ?? "unknown")")
            }
        } catch {
            TitheLog.bank.error("Error checking webhook relink status: \(error.localizedDescription)")
        }
    }

    /// Reset to initial state.
    func reset() {
        linkState = .idle
    }

    /// Disconnect the linked account.
    func disconnect() {
        store.clear()
        linkedAccount = nil
        linkState = .idle
    }

    // MARK: - Mock Implementation

    private func mockFetchLinkToken() async {
        // Simulate network delay
        try? await Task.sleep(for: .seconds(1.5))

        if shouldFailMock {
            linkState = .error(.tokenFetchFailed)
            return
        }

        // Transition to .ready with a mock token.
        // Screen9B (and future screens) watch for .ready to trigger linking.
        // In mock mode the screen should detect `mode == .mock` and simulate
        // success without presenting the real Plaid SDK.
        linkState = .ready("mock-link-token")
    }

    /// Returns mock account data appropriate for the current `linkingPurpose`.
    /// Called by screens to simulate Plaid Link success in mock/debug mode.
    var mockLinkedAccount: (publicToken: String, institutionName: String, accountName: String, accountMask: String, accountType: String) {
        switch linkingPurpose {
        case .source:
            return ("mock-public-token", "Chase", "Checking", "4289", "checking")
        case .destination:
            return ("mock-public-token", "Ally Bank", "Savings", "7731", "savings")
        }
    }

    // MARK: - Live Implementation

    private func liveFetchLinkToken() async {
        do {
            let callable = Functions.functions().httpsCallable("createLinkToken")
            let result = try await callable.call([:])

            guard let data = result.data as? [String: Any],
                  let linkToken = data["linkToken"] as? String else {
                linkState = .error(.tokenFetchFailed)
                return
            }

            linkState = .ready(linkToken)

        } catch {
            TitheLog.bank.error("createLinkToken error: \(error.localizedDescription)")
            linkState = .error(.tokenFetchFailed)
        }
    }

    /// Exchanges a Plaid public token for an access token on the backend.
    /// Passes the current `linkingPurpose` so the backend knows which account role this is.
    /// Internal visibility so Screen9B_LinkAccounts can call it for the destination account.
    ///
    /// Returns whether the callable succeeded — `true` on success, `false` on the caught
    /// error below (with `linkState` already set to `.error` in that case, as before). Part 2
    /// plan 2, Task 6 v2 (witness model): the return value lets `LinkAccountsHandoff.linkSource`/
    /// `linkDestination` await the outcome directly instead of firing this off detached and
    /// hoping `linkState` changed by the time anything looks at it. `@discardableResult` keeps
    /// `handleSuccess`'s own detached-`Task` call site, which never reads the result, unchanged.
    @discardableResult
    func exchangePublicToken(_ publicToken: String, accountId: String = "") async -> Bool {
        let purposeString: String
        switch linkingPurpose {
        case .source: purposeString = "source"
        case .destination: purposeString = "destination"
        }

        do {
            let callable = Functions.functions().httpsCallable("exchangePublicToken")
            // accountId is the Plaid account_id the user selected in Link. The backend
            // persists it on the plaidItem doc so the read-only witness verification
            // (verifyAccountOwnership) knows which of the member's accounts to check.
            // Omitted only if Link returned no account id (should not happen for the
            // Auth product). (Dwolla was retired 2026-08-06; this no longer feeds
            // funding-source creation.)
            var payload: [String: Any] = [
                "publicToken": publicToken,
                "purpose": purposeString
            ]
            if !accountId.isEmpty {
                payload["accountId"] = accountId
            }
            let _ = try await callable.call(payload)

            TitheLog.bank.info("Public token exchanged successfully (purpose: \(purposeString), accountId: \(accountId.isEmpty ? "none" : "set"))")
            return true

        } catch {
            // The backend has no access token — the link is NOT complete even
            // though the account is already saved locally. Surface the failure
            // (mirrors liveFetchLinkToken's .error path) so Screen9B can offer
            // a retry instead of showing a linked bank that can never be debited.
            TitheLog.bank.error("Public token exchange error: \(error.localizedDescription)")
            linkState = .error(.linkError(error.localizedDescription))
            return false
        }
    }

    // MARK: - Identity Verification

    /// Result of Plaid Identity Match verification.
    struct IdentityMatchResult {
        let isMatch: Bool?          // nil if unavailable (sandbox)
        let nameScore: Int?
        let emailScore: Int?
    }

    /// Verifies the authenticated user's identity against their linked bank account
    /// using Plaid Identity Match. Non-blocking — low scores are logged but don't
    /// prevent account usage.
    ///
    /// - Parameter purpose: Which account to verify against ("source" or "destination").
    /// - Returns: The match result, or nil on error.
    func verifyAccountOwnership(purpose: LinkingPurpose = .source) async -> IdentityMatchResult? {
        guard mode == .live else {
            TitheLog.bank.debug("Identity match skipped in mock mode")
            return IdentityMatchResult(isMatch: true, nameScore: nil, emailScore: nil)
        }

        let purposeString: String
        switch purpose {
        case .source: purposeString = "source"
        case .destination: purposeString = "destination"
        }

        do {
            let callable = Functions.functions().httpsCallable("verifyAccountOwnership")
            let result = try await callable.call(["purpose": purposeString])

            guard let data = result.data as? [String: Any],
                  let success = data["success"] as? Bool, success else {
                let errorMsg = (result.data as? [String: Any])?["error"] as? String ?? "unknown"
                TitheLog.bank.error("verifyAccountOwnership failed: \(errorMsg)")
                return nil
            }

            // Sandbox returns null scores — treat as indeterminate
            if data["sandbox"] as? Bool == true {
                TitheLog.bank.debug("Identity match skipped (sandbox)")
                return IdentityMatchResult(isMatch: nil, nameScore: nil, emailScore: nil)
            }

            let scores = data["scores"] as? [String: Any]
            let isMatch = data["isMatch"] as? Bool
            let nameScore = scores?["legalName"] as? Int
            let emailScore = scores?["email"] as? Int

            TitheLog.bank.info("Identity match: name=\(nameScore ?? -1), email=\(emailScore ?? -1), match=\(isMatch ?? false)")
            return IdentityMatchResult(isMatch: isMatch, nameScore: nameScore, emailScore: emailScore)
        } catch {
            TitheLog.bank.error("verifyAccountOwnership error: \(error.localizedDescription)")
            return nil
        }
    }

    // MARK: - Dwolla Integration

    /// Records an auditable consent event server-side (Firestore via the `recordConsent`
    /// Cloud Function), capturing IP + a server timestamp. Best-effort and non-blocking —
    /// the consent UX proceeds regardless; the device-local copy and the per-transfer
    /// authorization record remain as fallbacks. Used for Dwolla ToS acceptance and ACH
    /// debit authorization.
    func recordConsent(type: String, version: String? = nil, text: String? = nil) async {
        var payload: [String: Any] = ["type": type]
        if let version { payload["version"] = version }
        if let text { payload["text"] = text }
        do {
            _ = try await Functions.functions().httpsCallable("recordConsent").call(payload)
        } catch {
            TitheLog.bank.error("recordConsent(\(type)) failed: \(error.localizedDescription)")
        }
    }

    /// Full ACH revocation: removes the user's Dwolla funding sources server-side and
    /// records the revocation. On success the caller clears local linked-account + POA
    /// state. Returns false if the backend call fails (caller leaves state intact).
    func revokeBankAuthorization() async -> Bool {
        do {
            let result = try await Functions.functions().httpsCallable("revokeBankAuthorization").call([:])
            guard let data = result.data as? [String: Any],
                  let success = data["success"] as? Bool, success else {
                TitheLog.bank.error("revokeBankAuthorization returned failure")
                return false
            }
            return true
        } catch {
            TitheLog.bank.error("revokeBankAuthorization failed: \(error.localizedDescription)")
            return false
        }
    }


    /// Creates a Dwolla funding source from the linked Plaid account for the given purpose.
    /// Called after each successful Plaid Link + token exchange.
    /// NO TRANSFER RAIL EXISTS. Always returns false.
    ///
    /// Dwolla was retired on 2026-08-06 (priced out Jul 21 at a ~$5k/mo enterprise
    /// floor; direction ratified as verified self-transfer, Decisions #23-#27) and
    /// its backend callables are deleted. The savings path is gated dark by
    /// `config/launch.savingsEnabled`, and `Screen6_Redirect` filters the Future
    /// method out of onboarding while that flag is false, so no member can reach
    /// this today.
    ///
    /// Kept as an explicit, honest failure rather than deleted outright because two
    /// UI surfaces still call it (SettingsView, Screen9B_LinkAccounts); removing
    /// their bank-linking sections is a product decision, not a cleanup, and is
    /// tracked as follow-up. Returning false makes those surfaces fail visibly if
    /// the flag is ever flipped before a rail exists — which is the correct
    /// behaviour, and strictly better than calling a callable that no longer
    /// exists and reading the resulting network error as "unknown".
    func createDwollaFundingSource(purpose: LinkingPurpose, accountName: String? = nil) async -> Bool {
        TitheLog.bank.error("createDwollaFundingSource called with no transfer rail configured — Dwolla retired 2026-08-06, self-transfer not yet built. Refusing.")
        return false
    }
}
