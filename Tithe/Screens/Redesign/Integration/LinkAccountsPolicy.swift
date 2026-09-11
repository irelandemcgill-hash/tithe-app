import Foundation

// MARK: - LinkAccountsPolicy
//
// Founder ruling, 2026-09-11: savings-only at V1. Plaid's brokerage/investments coverage
// varies by institution (`FUTURE-PATH-SELF-TRANSFER.md`, Decision #7: "Brokerage: V2 — Plaid
// Investments = separate evaluation; positioning copy stays 'savings or brokerage'...
// verification ships savings-first"), so the Investments destination is hidden from onboarding
// until brokerage verification is proven out, on both link screens (the redesign's
// `LinkChooseScreen` and the shipped `Screen9B_LinkAccounts`).
//
// `brokerageEnabled` is the single switch both `destinations` and `shippedDestinations` read.
// Flipping it back on is a founder decision, recorded in the register alongside this ruling —
// not a code change made independently of that ruling.
enum LinkAccountsPolicy {
    static let brokerageEnabled = false

    /// The redesign `LinkChooseScreen`'s options under the policy. `RedesignLinkDestination
    /// .allCases` stays the type's own full case list (and `LinkChooseScreen`'s fixture-route
    /// default) — this is the policy's narrowed view of it.
    static var destinations: [RedesignLinkDestination] {
        brokerageEnabled ? RedesignLinkDestination.allCases : [.savings]
    }

    /// The shipped `Screen9B_LinkAccounts` destination-choice step's options under the same
    /// policy, mirroring `destinations` above for `DestinationType` rather than
    /// `RedesignLinkDestination`.
    static var shippedDestinations: [DestinationType] {
        brokerageEnabled ? DestinationType.allCases : [.savings]
    }
}
