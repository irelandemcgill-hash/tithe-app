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

        store.save(account)
        linkedAccount = account
        linkState = .success(account)
        activeHandler = nil

        // In live mode, exchange the public token on the backend.
        // accountId is the Plaid account_id the user selected — required server-side
        // for Dwolla funding-source creation + identity match.
        if mode == .live {
            Task {
                await exchangePublicToken(publicToken, accountId: accountId)
            }
        }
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

    /// Fetches a link token in "update mode" for re-authenticating a stale bank connection.
    /// Called when ITEM_LOGIN_REQUIRED is returned from a transfer or the user taps "Re-authenticate".
    /// On success, sets linkState to .ready with the update-mode link token.
    func fetchRelinkToken() async {
        linkState = .loading

        switch mode {
        case .mock:
            // In mock mode, simulate re-link by going straight to ready
            try? await Task.sleep(for: .seconds(1))
            linkState = .ready("mock-relink-token")
        case .live:
            await liveFetchRelinkToken()
        }
    }

    /// Whether the linked account needs re-authentication (bank connection went stale).
    @Published var needsRelink: Bool = false

    /// Reason for re-link (set by webhook: "ITEM_LOGIN_REQUIRED", "USER_PERMISSION_REVOKED", etc.)
    @Published var relinkReason: String?

    /// Called when a transfer fails with ITEM_LOGIN_REQUIRED — prompts user to re-authenticate.
    func markNeedsRelink() {
        needsRelink = true
    }

    /// Called after successful re-authentication to clear the re-link prompt.
    func clearRelinkNeeded() {
        needsRelink = false
        relinkReason = nil
        // Clear the flag in Firestore so webhook state is reset
        if let uid = Auth.auth().currentUser?.uid {
            let userRef = Firestore.firestore().collection("users").document(uid)
            userRef.updateData([
                "plaidNeedsRelink": false,
                "plaidRelinkItemId": FieldValue.delete(),
                "plaidRelinkReason": FieldValue.delete(),
                "plaidRelinkAt": FieldValue.delete(),
            ]) { error in
                if let error {
                    TitheLog.bank.error("Failed to clear plaidNeedsRelink: \(error.localizedDescription)")
                }
            }
        }
    }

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

    private func liveFetchRelinkToken() async {
        do {
            let callable = Functions.functions().httpsCallable("createRelinkToken")
            let result = try await callable.call([:])

            guard let data = result.data as? [String: Any],
                  let linkToken = data["linkToken"] as? String else {
                linkState = .error(.tokenFetchFailed)
                return
            }

            linkState = .ready(linkToken)

        } catch {
            TitheLog.bank.error("createRelinkToken error: \(error.localizedDescription)")
            linkState = .error(.tokenFetchFailed)
        }
    }

    /// Exchanges a Plaid public token for an access token on the backend.
    /// Passes the current `linkingPurpose` so the backend knows which account role this is.
    /// Internal visibility so Screen9B_LinkAccounts can call it for the destination account.
    func exchangePublicToken(_ publicToken: String, accountId: String = "") async {
        let purposeString: String
        switch linkingPurpose {
        case .source: purposeString = "source"
        case .destination: purposeString = "destination"
        }

        do {
            let callable = Functions.functions().httpsCallable("exchangePublicToken")
            // accountId is the Plaid account_id the user selected in Link. The backend
            // persists it on the plaidItem doc; Dwolla funding-source creation and
            // identity match both target this specific account. Omitted only if Link
            // returned no account id (should not happen for the Auth product).
            var payload: [String: Any] = [
                "publicToken": publicToken,
                "purpose": purposeString
            ]
            if !accountId.isEmpty {
                payload["accountId"] = accountId
            }
            let _ = try await callable.call(payload)

            TitheLog.bank.info("Public token exchanged successfully (purpose: \(purposeString), accountId: \(accountId.isEmpty ? "none" : "set"))")

        } catch {
            // Exchange failed, but account is already saved locally.
            // Log error but don't disrupt the user experience.
            TitheLog.bank.error("Public token exchange error: \(error.localizedDescription)")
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

    /// Outcome of a Dwolla customer create/upgrade. `.verified` is required for the
    /// savings me-to-me ACH path; the other states surface Dwolla's KYC adjudication
    /// (production does not auto-verify like sandbox).
    enum DwollaCustomerResult: Equatable {
        case verified
        case unverified     // created, but not verified (e.g. charity-only, or KYC not conclusive)
        case retry          // KYC data mismatch — the user can correct and resubmit
        case needsDocument  // Dwolla requires a document to verify (handled out of app)
        case suspended      // account restricted/suspended
        case failed         // the call itself failed
    }

    /// Creates a Dwolla customer for the authenticated user.
    /// Called once during onboarding after account creation.
    func createDwollaCustomer(
        firstName: String,
        lastName: String,
        email: String,
        address1: String? = nil,
        city: String? = nil,
        state: String? = nil,
        postalCode: String? = nil,
        dateOfBirth: String? = nil,
        ssn: String? = nil
    ) async -> DwollaCustomerResult {
        do {
            var payload: [String: Any] = [
                "firstName": firstName,
                "lastName": lastName,
                "email": email
            ]
            // KYC fields are sent only when ALL are present. The backend then creates
            // (or upgrades an existing unverified customer) to a VERIFIED Dwolla customer,
            // which is required for the savings me-to-me ACH consequence. Absent → unverified
            // (sufficient for charity). SSN is passed through to Dwolla, never persisted by us.
            if let address1, let city, let state, let postalCode, let dateOfBirth, let ssn,
               !address1.isEmpty, !city.isEmpty, !state.isEmpty,
               !postalCode.isEmpty, !dateOfBirth.isEmpty, !ssn.isEmpty {
                payload["address1"] = address1
                payload["city"] = city
                payload["state"] = state
                payload["postalCode"] = postalCode
                payload["dateOfBirth"] = dateOfBirth
                payload["ssn"] = ssn
            }

            let callable = Functions.functions().httpsCallable("createDwollaCustomer")
            let result = try await callable.call(payload)

            guard let data = result.data as? [String: Any],
                  let success = data["success"] as? Bool, success else {
                TitheLog.bank.error("createDwollaCustomer returned failure")
                return .failed
            }

            // Map Dwolla's KYC adjudication. Sandbox auto-verifies; production may
            // return retry / document / suspended on a created-but-unverified customer.
            let status = (data["status"] as? String)?.lowercased() ?? ""
            let outcome: DwollaCustomerResult
            switch status {
            case "verified": outcome = .verified
            case "retry": outcome = .retry
            case "document": outcome = .needsDocument
            case "suspended", "deactivated": outcome = .suspended
            default: outcome = (data["verified"] as? Bool) == true ? .verified : .unverified
            }
            TitheLog.bank.info("Dwolla customer created (status=\(status.isEmpty ? "nil" : status))")
            return outcome
        } catch {
            TitheLog.bank.error("createDwollaCustomer error: \(error.localizedDescription)")
            return .failed
        }
    }

    /// Creates a Dwolla funding source from the linked Plaid account for the given purpose.
    /// Called after each successful Plaid Link + token exchange.
    func createDwollaFundingSource(purpose: LinkingPurpose, accountName: String? = nil) async -> Bool {
        let purposeString: String
        switch purpose {
        case .source: purposeString = "source"
        case .destination: purposeString = "destination"
        }

        var params: [String: Any] = ["purpose": purposeString]
        if let name = accountName { params["accountName"] = name }

        do {
            let callable = Functions.functions().httpsCallable("createDwollaFundingSource")
            let result = try await callable.call(params)

            guard let data = result.data as? [String: Any],
                  let success = data["success"] as? Bool, success else {
                let errorMsg = (result.data as? [String: Any])?["error"] as? String ?? "unknown"
                TitheLog.bank.error("createDwollaFundingSource failed: \(errorMsg)")
                return false
            }

            TitheLog.bank.info("Dwolla \(purposeString) funding source created")
            return true
        } catch {
            TitheLog.bank.error("createDwollaFundingSource error: \(error.localizedDescription)")
            return false
        }
    }
}
