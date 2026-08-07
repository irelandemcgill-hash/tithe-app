import Foundation

/// Forwards a routed deep link to its handler.
///
/// Holds closures, not services. A service-state gate — the shape of audit P0-2,
/// where the donation route was gated on `consequencePhase == .awaitingDonation`
/// and every ledger settlement therefore fell through — cannot be written here,
/// because there is no service in scope to read. The App supplies the closures;
/// this type can only decide *whether to call one*, and DeepLinkRouterSeamTests
/// pins that it always does.
///
/// Pairs with `DeepLinkRoute`, which decides *which* handler. Between them the
/// two halves of the seam that P0-2 opened up are both reachable from a test
/// process; `TitheApp.handleDeepLink` is left holding only the wiring.
@MainActor
struct DeepLinkDispatcher {
    let onDonationComplete: () -> Void
    let onDonationExit: () -> Void
    let onPlaidOAuth: (URL) -> Void

    /// Routes `url` and forwards it. Unconditional by construction: there is no
    /// state here to condition on.
    func dispatch(_ url: URL) {
        switch DeepLinkRoute(url: url) {
        case .donationComplete: onDonationComplete()
        case .donationExit:     onDonationExit()
        // The ORIGINAL url, not a reconstruction — Plaid's OAuth continuation
        // carries `oauth_state_id` in the query string and a lossy hand-off
        // here would strand a half-linked bank account.
        case .plaidOAuth:       onPlaidOAuth(url)
        case nil:               break
        }
    }
}
