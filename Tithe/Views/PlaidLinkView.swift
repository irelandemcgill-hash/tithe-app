import SwiftUI
import LinkKit

/// A SwiftUI wrapper that presents Plaid Link using a real link token.
/// On success, extracts institution/account info and calls the completion handler.
/// On exit, calls the exit handler.
///
/// Stores the active `Handler` reference on `BankConnectionService` so the app can
/// call `continue(from:)` when an OAuth redirect arrives via `tithe://plaid-oauth`.
struct PlaidLinkView: UIViewControllerRepresentable {

    let linkToken: String
    let bankService: BankConnectionService
    let onSuccess: (String, String, String, String, String, String) -> Void  // publicToken, institution, accountName, mask, type, accountId
    let onExit: () -> Void

    func makeUIViewController(context: Context) -> UIViewController {
        let vc = UIViewController()
        vc.view.backgroundColor = .clear

        // Build the Plaid Link configuration with OAuth redirect URI
        var linkConfiguration = LinkTokenConfiguration(
            token: linkToken
        ) { success in
            // Extract account metadata
            let publicToken = success.publicToken
            let institutionName = success.metadata.institution.name
            let account = success.metadata.accounts.first
            let accountName = account?.name ?? "Account"
            let accountMask = account?.mask ?? "****"
            let accountType = account?.subtype.description ?? "checking"
            // The Plaid account_id the user selected. Threaded all the way to the
            // backend exchangePublicToken so the Dwolla funding source + identity
            // match target this specific account. Empty string only if Link returns
            // no account (should not happen for Auth product).
            let accountId = account?.id ?? ""

            onSuccess(publicToken, institutionName, accountName, accountMask, accountType, accountId)
        }

        linkConfiguration.onExit = { (linkExit: LinkExit) in
            if let error = linkExit.error {
                TitheLog.plaid.error("Plaid Link error: \(error.localizedDescription)")
            }
            onExit()
        }

        let result = Plaid.create(linkConfiguration)
        switch result {
        case .success(let handler):
            // Store reference so TitheApp can call handler.continue(from:) on OAuth redirect
            bankService.activeHandler = handler
            // Present Plaid Link on the next run loop so the VC is in the hierarchy
            DispatchQueue.main.async {
                handler.open(presentUsing: PresentationMethod.viewController(vc))
            }
        case .failure(let error):
            TitheLog.plaid.error("Failed to create Plaid handler: \(error.localizedDescription)")
            DispatchQueue.main.async {
                onExit()
            }
        }

        return vc
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
