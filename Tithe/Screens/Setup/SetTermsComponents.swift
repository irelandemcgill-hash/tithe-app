import Foundation

/// Path-card destination resolution (Task 3, pure-logic half). The card
/// LAYOUT — corner radius, scrim, photo, chevron, the skye dot — is deferred:
/// the comps it is transcribed from (`SetTermsA.dc.html` /
/// `SetTermsADark.dc.html`) are not on disk and could not be fetched, so
/// building that view now would ship a screen the founder never approved.
/// This file holds only the piece that does not depend on the comp: what the
/// destination line says.
enum TermsPathCard {

    /// What the path card's destination line says the member's redirect is
    /// going to, for `method`.
    ///
    /// Absence over invention (spec §2.3): returns `nil` whenever there is
    /// nothing real to report, rather than a placeholder or a plausible-
    /// looking fake. Substituting a fallback prompt for that `nil` — "Link
    /// ... account", "Not chosen", a HealthKit connect CTA — is the CARD's
    /// job, not this function's; that layout is the deferred half of Task 3.
    ///
    /// Pure: takes every fact as a parameter. In particular `healthVerified`
    /// is supplied by the caller from `HealthKitService.hasVerifiedReadAccess`
    /// (HealthKitService.swift:133) — this function never queries HealthKit
    /// itself, so "verified" keeps exactly the one definition documented at
    /// HealthKitService.swift:250.
    static func destination(
        for method: TitheMethod,
        account: LinkedAccount?,
        charity: Charity?,
        healthVerified: Bool
    ) -> String? {
        switch method {
        case .future:
            return account?.displayName
        case .cause:
            return charity?.name
        case .wellbeing:
            return healthVerified ? CopyBank.Permissions.Done.rowHealth : nil
        }
    }
}
