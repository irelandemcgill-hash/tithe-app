import SwiftUI

/// Part 2 plan 3, Task 1 (G1, G2, G3, G6; ruling C1). Thin renderer over
/// `RedesignPaywallFlowModel` — wires the model's published `state` and its intents to
/// `PaywallScreen`'s parameters, runs the entry sequence once on appear, and shows the section's
/// one alert under the shipped title and dismiss (`Screen13_Paywall.swift:107-111`, existing
/// copy, not new). Rendered by the container's `.paywall` case ONLY on a DEBUG
/// `-titheSeedPaywall` launch, alongside the shipped `Screen13_Paywall()` fallback
/// (`RedesignOnboardingContainerView.swift`); the live bridge that would let this render on
/// every launch is Task 2's staged proposal.
///
/// `subscriptionService.isSubscribed` is READ here, the same way `PaywallScreen` already reads
/// `subscriptionService.products`: the shipped `.onChange(of: isSubscribed)` (`:129-133`) is
/// what lets a pending purchase, once approved, advance the member without another tap. Reading
/// a published fact is not a money-path edit; the model applies the shipped forward-only rule.
struct RedesignPaywallFlow: View {
    @EnvironmentObject var subscriptionService: SubscriptionService
    @StateObject private var model: RedesignPaywallFlowModel
    private let initialSelection: RedesignPlan
    /// FD-130(c), landed (register §T addendum 14: "paywall option A"). Sheet presentation lives
    /// here, not on `PaywallScreen` — this file
    /// already owns the section's one alert the same way. Mirrors `PaywallView.swift:93-101`'s
    /// own two sheets exactly: same two views, same `NavigationStack` wrapper.
    @State private var showTerms = false
    @State private var showPrivacy = false

    init(bridge: PaywallBridge, forwardArrival: Bool, initialSelection: RedesignPlan,
         onAdvance: @escaping () -> Void, onBack: @escaping () -> Void) {
        self.initialSelection = initialSelection
        _model = StateObject(wrappedValue: RedesignPaywallFlowModel(bridge: bridge, forwardArrival: forwardArrival,
                                                                     onAdvance: onAdvance, onBack: onBack))
    }

    var body: some View {
        PaywallScreen(
            initialSelection: initialSelection,
            primaryAction: { plan in Task { await model.startTrial(plan) } },
            backAction: { model.back() },
            isPrimaryEnabled: model.isPrimaryEnabled,
            // W-3 / F1 (FD-29; Guideline 3.1.1). The model's `restore()` already handles all
            // three outcomes the shipped screen handles (`Screen13_Paywall.swift:256-292`):
            // entitled advances through the same once-only gate a purchase uses, failed shows
            // its message in the alert below, not-entitled shows nothing. This is the control
            // that reaches it.
            restoreAction: { Task { await model.restore() } },
            isRestoreEnabled: model.isRestoreEnabled,
            // Hunt #9 fix round 1 (2026-09-20; ruling T3-1). The store-unreachable state and its
            // retry: the model owns `retryProducts()`, a separate intent from `prepare()`
            // (once-only by design). `showsPlans` — not `isPrimaryEnabled` above — decides
            // whether the cards/footnote draw at all; keeping the two separate is what a prior
            // capture got wrong (the CTA rendered enabled in the unreachable state because a
            // different call site conflated the two).
            productsAvailable: model.showsPlans,
            isRetrying: model.state.isRetrying,
            retryAction: { Task { await model.retryProducts() } },
            // FD-130(c), landed. Read directly off the environment's service, the same way
            // `.onChange(of: subscriptionService.isSubscribed)` below already does — a published
            // fact, not a call. `setup()` (in `PaywallLiveBridge.prepare()`) populates it before
            // this ever renders a footnote.
            isEligibleForTrial: subscriptionService.isEligibleForTrial,
            termsAction: { showTerms = true },
            privacyAction: { showPrivacy = true },
            // FD-129(a). Read directly off the environment's published `products`, the same way
            // `priceLabel`/`isEligibleForTrial` above already do — a published fact, not a call.
            // The App Store can return only one of the two subscriptions (one still "Waiting for
            // Review"); this is what keeps a card from ever being drawn for the other one.
            visiblePlans: RedesignPlan.visiblePlans(loadedProductIDs: Set(subscriptionService.products.map(\.id))),
            // U-10 (UX audit group 3, PROPOSAL 2026-09-20). A read-through published fact, the
            // same shape every other input here already reads.
            isPurchasing: model.isPurchasing
        )
        .task { await model.prepare() }
        .onChange(of: subscriptionService.isSubscribed) { _, isSubscribed in
            model.entitlementChanged(isSubscribed)
        }
        .alert(Copy.alertTitle, isPresented: Binding(
            get: { model.state.alertMessage != nil },
            set: { if !$0 { model.dismissAlert() } }
        )) {
            Button(Copy.alertDismiss, role: .cancel) {}
        } message: {
            Text(model.state.alertMessage ?? "")
        }
        .sheet(isPresented: $showTerms) {
            NavigationStack { TermsOfServiceView() }
                .titheTypeCeiling()
        }
        .sheet(isPresented: $showPrivacy) {
            NavigationStack { PrivacyPolicyView() }
                .titheTypeCeiling()
        }
    }

    /// The shipped alert chrome, verbatim (`Screen13_Paywall.swift:107-108`): the title names
    /// what happened without assigning fault or performing alarm; the dismiss stays "OK".
    private enum Copy {
        static let alertTitle = "something interrupted"
        static let alertDismiss = "OK"
    }
}
