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
            // Hunt #9 (2026-09-20). The store-unreachable state and its retry: the model owns
            // `retryProducts()`, a separate intent from `prepare()` (once-only by design).
            // Before `prepare()` resolves the state machine has not yet learned whether a
            // product exists (`PaywallFlowState.initial.productsAvailable` is `false`) — the
            // shipped `productsUnavailable` this mirrors starts `false` too
            // (`SubscriptionService.swift:176`) and only flips once a fetch has actually come
            // back empty, so "not yet prepared" draws as ready-but-disabled, never as
            // unreachable.
            productsAvailable: !model.state.isPrepared || model.state.productsAvailable,
            isRetrying: model.state.isRetrying,
            retryAction: { Task { await model.retryProducts() } }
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
    }

    /// The shipped alert chrome, verbatim (`Screen13_Paywall.swift:107-108`): the title names
    /// what happened without assigning fault or performing alarm; the dismiss stays "OK".
    private enum Copy {
        static let alertTitle = "something interrupted"
        static let alertDismiss = "OK"
    }
}
