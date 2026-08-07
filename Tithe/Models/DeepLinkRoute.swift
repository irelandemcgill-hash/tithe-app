import Foundation

/// The routing decision for a `tithe://` URL, as a pure function of the URL.
///
/// Extracted from `TitheApp.handleDeepLink` so the decision is reachable from a
/// test process — `handleDeepLink` is private on a SwiftUI `App` and is not.
///
/// Audit P0-2 was caused by gating the donation route on `consequencePhase`,
/// which made every ledger settlement unreachable. What this extraction buys is
/// narrow and worth stating precisely: the routing DECISION can no longer read
/// service state, because this type has no service to read. It does NOT prevent
/// the bug — `handleDeepLink` still holds the services and can still gate on
/// them, e.g. `case .donationComplete where consequenceService.consequencePhase
/// == .awaitingDonation`. That forwarding is unpinned by any test; keeping it
/// unconditional is a convention, not an invariant.
enum DeepLinkRoute: Equatable {
    case donationComplete
    case donationExit
    case plaidOAuth

    init?(url: URL) {
        guard url.scheme == "tithe" else { return nil }
        switch url.host {
        case "donation-complete": self = .donationComplete
        case "donation-exit":     self = .donationExit
        case "plaid-oauth":       self = .plaidOAuth
        default:                  return nil
        }
    }
}
