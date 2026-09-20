import Foundation
import StoreKit

// MARK: - PaywallLiveBridge
//
// PROPOSAL — Part 2 plan 3, Task 2 (money path; the founder converts). The live `PaywallBridge`
// conformer: `Screen13_Paywall`'s private entry, purchase and restore handling reproduced over
// `SubscriptionService`, case for case, so `RedesignPaywallFlow` can render on every launch.
// Nothing in `SubscriptionService.swift` or `Screen13_Paywall.swift` changes; this file calls the
// service's existing public surface exactly as the shipped screen does. The three mappings are
// pure statics so `PaywallLiveBridgeTests` pins them without StoreKit.
//
// Sources, line for line:
//   prepare   `Screen13_Paywall.swift:79-119` (DEBUG forward bypass `:81-86`; `setup()` when
//             products are empty else `refreshSubscriptionStatus()` `:87-97`; already-entitled
//             forward-only advance `:98-113`; cards disabled on `productsUnavailable` `:180-181`,
//             CTA disabled with no selectable product `:227-231`).
//   purchase  `Screen13_Paywall.swift:336-362` (`.subscribed` advances; `.pending` shows the
//             approval message; `.cancelled` stays; a thrown error shows
//             `purchaseError ?? error.localizedDescription`).
//   restore   `Screen13_Paywall.swift:238-256` (`restore()`, then advance iff `isSubscribed`,
//             else surface `purchaseError` when set).
@MainActor
struct PaywallLiveBridge: PaywallBridge {
    let service: SubscriptionService

    func prepare(forwardArrival: Bool) async -> PaywallEntry {
        #if DEBUG
        // DEBUG bypass, `Screen13_Paywall.swift:81-86` verbatim in effect: the scheme's StoreKit
        // test configuration is not set on the simulator, so sandbox purchases hang; forward
        // arrivals clear the paywall in Debug so local development and demo recordings can. Back
        // navigation still shows it. Compiled out of Release; production members always see it.
        if forwardArrival { return .entitled }
        #endif
        if service.products.isEmpty {
            await service.setup()
        } else {
            await service.refreshSubscriptionStatus()
        }
        return Self.entry(isSubscribed: service.isSubscribed, forwardArrival: forwardArrival,
                          productsUnavailable: service.productsUnavailable, productsEmpty: service.products.isEmpty)
    }

    func purchase(_ plan: RedesignPlan) async -> PaywallPurchaseOutcome {
        // Shipped `:337`: with no product to buy the tap is a no-op; the flow's own pill is already
        // disabled in that state (G4), so this stays silent the same way.
        guard let product = service.products.first(where: { $0.id == plan.productID }) else { return .cancelled }
        do {
            return Self.outcome(for: try await service.purchase(product))
        } catch {
            return .failed(message: service.purchaseError ?? error.localizedDescription)
        }
    }

    func restore() async -> PaywallRestoreOutcome {
        await service.restore()
        return Self.restoreOutcome(isSubscribed: service.isSubscribed, purchaseError: service.purchaseError)
    }

    /// Hunt #9 (2026-09-20). The same two facts `Self.entry`'s `productsAvailable` arm already
    /// reads (`:64`), refreshed through the same call the shipped screens' own retry buttons use
    /// (`Screen13_Paywall.swift:234`, `PaywallView.swift:229-232`).
    func refreshProducts() async -> Bool {
        await service.setup()
        return !service.productsUnavailable && !service.products.isEmpty
    }

    // MARK: - pure mappings (pinned)

    static func entry(isSubscribed: Bool, forwardArrival: Bool, productsUnavailable: Bool, productsEmpty: Bool) -> PaywallEntry {
        if isSubscribed && forwardArrival { return .entitled }
        return .ready(productsAvailable: !productsUnavailable && !productsEmpty)
    }

    static func outcome(for serviceOutcome: SubscriptionService.PurchaseOutcome) -> PaywallPurchaseOutcome {
        switch serviceOutcome {
        case .subscribed: return .subscribed
        case .pending: return .pending(message: Copy.pendingApproval)
        case .cancelled: return .cancelled
        }
    }

    static func restoreOutcome(isSubscribed: Bool, purchaseError: String?) -> PaywallRestoreOutcome {
        if isSubscribed { return .entitled }
        if let purchaseError { return .failed(message: purchaseError) }
        return .notEntitled
    }

    /// The shipped approval message, `Screen13_Paywall.swift:346`, verbatim. Existing copy.
    enum Copy {
        static let pendingApproval = "Your purchase needs approval before it can finish. You'll continue automatically once it's confirmed. No need to buy again."
    }
}
