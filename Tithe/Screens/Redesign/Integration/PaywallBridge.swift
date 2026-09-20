import Foundation

// MARK: - PaywallBridge
//
// Part 2 plan 3, Task 1 (G1, G2, G3; ruling C1). `Screen13_Paywall` reaches StoreKit through
// its own private handlers — entry (`.task`, `:79-119`), `handlePurchase` (`:336-362`) and the
// restore action (`:238-256`) — money-path code this plan's HARD GATE forbids touching or
// duplicating on the lane (ruling B2, plan 2). `PaywallBridge` is the seam
// `RedesignPaywallFlowModel` calls through instead: a live conformer (Task 2, staged as a
// proposal on a throwaway branch, founder converts) reproduces those handlers over
// `SubscriptionService`. THIS task ships only the DEBUG seeded conformer below, so the node
// renders and captures through the real container on a seeded launch while the flag still
// shows the shipped screen to a real member.

/// What the bridge found on entry. `.entitled` is the shipped already-entitled case
/// (`Screen13_Paywall.swift:98-113`: a reinstall with an active subscription, a persisted
/// StoreKit-testing trial) and, in a DEBUG build, the shipped forward-arrival bypass
/// (`:81-86`); the model applies the shipped forward-only rule before advancing on it.
/// `.ready(productsAvailable:)` is the normal case; `false` is the shipped
/// `productsUnavailable` state (`:180-208`), which disables the primary (G4).
enum PaywallEntry: Equatable {
    case entitled
    case ready(productsAvailable: Bool)
}

/// `SubscriptionService.PurchaseOutcome` (`SubscriptionService.swift:239-243`) plus the thrown
/// error path (`Screen13_Paywall.swift:356-359`), as the model needs them: a message travels
/// with `.pending` and `.failed` because the shipped screen shows one under its alert in
/// both cases (`:346-347`, `:357`).
enum PaywallPurchaseOutcome: Equatable {
    case subscribed
    case pending(message: String)
    case cancelled
    case failed(message: String)
}

/// The shipped restore action's three ends (`Screen13_Paywall.swift:240-255`): an entitlement
/// came back, nothing came back, or the sync reported an error.
enum PaywallRestoreOutcome: Equatable {
    case entitled
    case notEntitled
    case failed(message: String)
}

protocol PaywallBridge {
    /// The shipped entry sequence in the live conformer (Task 2); the seeded conformer below
    /// returns its seeded entry immediately.
    func prepare(forwardArrival: Bool) async -> PaywallEntry
    /// Presents the App Store sheet in the live conformer; the seeded conformer returns the
    /// seeded outcome immediately, with no sheet.
    func purchase(_ plan: RedesignPlan) async -> PaywallPurchaseOutcome
    /// `AppStore.sync()` through `SubscriptionService.restore()` in the live conformer. The
    /// redesign node draws no restore control (FD-29); the seam exists so the control is a
    /// one-line add once it is drawn.
    func restore() async -> PaywallRestoreOutcome
    /// Hunt #9 (2026-09-20). Products only. Deliberately NOT `prepare(forwardArrival:)`, whose
    /// `.entitled` arm can advance the member: a member tapping "Try again" asked for a price
    /// list, not a navigation. Returns whether a product is now available.
    func refreshProducts() async -> Bool
}

#if DEBUG
/// `-titheSeedPaywall ready|entitled|unavailable [-titheSeedPaywallOutcome
/// subscribed|pending|cancelled|failed]` (`OnboardingSeed.paywall(arguments:)`). `prepare`
/// returns the seeded entry regardless of arrival direction (the model owns the forward-only
/// rule); `purchase` returns the seeded outcome for either plan; `restore` reports `.entitled`
/// only when the seeded entry is `.entitled`. This type does not read `ScreenFixtures` itself
/// so it stays usable from a plain unit test with its own values.
struct SeededPaywallBridge: PaywallBridge {
    let entry: PaywallEntry
    let purchaseOutcome: PaywallPurchaseOutcome

    func prepare(forwardArrival: Bool) async -> PaywallEntry { entry }
    func purchase(_ plan: RedesignPlan) async -> PaywallPurchaseOutcome { purchaseOutcome }
    func restore() async -> PaywallRestoreOutcome { entry == .entitled ? .entitled : .notEntitled }
    func refreshProducts() async -> Bool { entry == .ready(productsAvailable: true) }
}
#endif
