import Foundation

// MARK: - PaywallFlowState / RedesignPaywallFlowModel
//
// Part 2 plan 3, Task 1 (G1, G2, G3, G6; ruling C1). Drives `PaywallScreen` from a
// `PaywallBridge` rather than StoreKit directly, mirroring `Screen13_Paywall`'s own rules
// case for case: leave the paywall exactly once however many success paths fire (`:349-353`,
// `hasAdvanced`); an already-entitled member advances only on a forward arrival (`:98-113`,
// `:129-133`); a pending purchase shows the approval message and the later entitlement change
// advances (`:341-347`); a cancelled purchase stays with nothing shown (`:348`); an error shows
// its message (`:355-359`). The pill is disabled while any request is in flight (plan 1b's
// `isRequesting` pattern) and while no product is available (G4, the 2026-07-11 dead-CTA class).

struct PaywallFlowState: Equatable {
    /// `prepare()` has returned. Until then the primary is disabled, so a tap can never race the
    /// entry sequence (the shipped screen's `.task` runs before its CTA is meaningful).
    var isPrepared: Bool
    var productsAvailable: Bool
    var isRequesting: Bool
    /// The one alert the section shows, under the shipped title (`Screen13_Paywall.swift:107`).
    var alertMessage: String?
    /// Leaves the paywall exactly once (`Screen13_Paywall.swift:349-353`, the shipped screen's own
    /// `@State hasAdvanced`). Published with the rest so the pill reads disabled on the render
    /// after an advance from any path (review M3).
    var hasAdvanced: Bool
    /// Hunt #9 (2026-09-20). True only while a "Try again" refresh is in flight — the shipped
    /// screens' own `isRetryingProducts` (`Screen13_Paywall.swift:230`, `PaywallView.swift:216`).
    var isRetrying: Bool = false
    /// U-10 (UX audit group 3, PROPOSAL 2026-09-20). True only while `startTrial`'s own
    /// `bridge.purchase(plan)` is in flight — narrower than `isRequesting` (which also covers
    /// `prepare()`/`restore()`/`retryProducts()`) because the purchase pill is the one control
    /// that needed a working state distinct from "disabled" (U-10's whole finding).
    var isPurchasing: Bool = false

    static let initial = PaywallFlowState(isPrepared: false, productsAvailable: false, isRequesting: false, alertMessage: nil, hasAdvanced: false)
}

@MainActor
final class RedesignPaywallFlowModel: ObservableObject {
    @Published private(set) var state: PaywallFlowState = .initial

    private let bridge: PaywallBridge
    /// `!state.lastNavigationWasBack` at the time the node appeared — the shipped screen reads
    /// the same flag at each of its three auto-advance sites, and it cannot change while the
    /// member is on this screen.
    private let forwardArrival: Bool
    private let onAdvance: () -> Void
    private let onBack: () -> Void
    /// Set by `back()`: an outcome that lands after the member left this node is discarded
    /// rather than advancing the state machine from whichever screen they are on now (the
    /// stale-outcome guard `RedesignLinkFlowModel` applies per step; here the node has one step
    /// and leaving it is the only way the answer can go stale).
    private var hasLeft = false

    init(bridge: PaywallBridge, forwardArrival: Bool, onAdvance: @escaping () -> Void, onBack: @escaping () -> Void) {
        self.bridge = bridge
        self.forwardArrival = forwardArrival
        self.onAdvance = onAdvance
        self.onBack = onBack
    }

    /// The pill's enabled state: prepared, a product to buy, nothing OTHER than the purchase
    /// itself in flight.
    ///
    /// CORRECTED 2026-09-20 (fix round 1, reviewer, U-10). This used to read `!state.isRequesting`
    /// outright — which, once `startTrial()` started setting `state.isPurchasing` alongside
    /// `state.isRequesting`, meant the pill went `enabled: false` for the ENTIRE purchase window,
    /// the same window `isWorking` (`PaywallScreen.isPurchasing`, read from this) is supposed to
    /// keep looking enabled. `enabled: false` overrides `isWorking`'s full-strength fill at the
    /// pill (`TithePillButton.body`'s `.disabled(!enabled)`), so the CTA drew dimmed regardless of
    /// `isWorking` — caught only by looking at the recaptured screenshot, not by any pin.
    /// `!isRequesting || isPurchasing` reads "not requesting anything, OR the one thing it is
    /// requesting is the purchase itself" — so `prepare()`/`restore()`/`retryProducts()` still
    /// disable the pill exactly as before (none of them touch `isPurchasing`), and only the
    /// purchase's own window stops folding into `enabled`.
    var isPrimaryEnabled: Bool {
        state.isPrepared && state.productsAvailable && (!state.isRequesting || state.isPurchasing) && !state.hasAdvanced
    }

    /// W-3 / F1 (whole-plan review, 2026-09-19). `restore()`'s own guard, drawn: prepared, and
    /// nothing in flight. `productsAvailable` is deliberately NOT part of it — a returning
    /// subscriber needs restore most when the store could not list products, and the shipped
    /// screen keeps its own restore reachable in that state too (`Screen13_Paywall.swift:225-240`
    /// draws the unavailable notice and the restore control on the same screen).
    var isRestoreEnabled: Bool {
        state.isPrepared && !state.isRequesting && !state.hasAdvanced && !state.isRetrying
    }

    /// Hunt #9 fix round 1 (2026-09-20; ruling T3-1). Whether the plan cards AND the footnote
    /// draw at all — a DIFFERENT question from `isPrimaryEnabled`, which only the CTA reads.
    /// True through ordinary first load (nothing wrong learned yet, so today's appearance is
    /// unchanged and the notice never flashes) and once a product is confirmed; false only once
    /// `prepare()` has actually returned with none. The shipped `productsUnavailable` this
    /// mirrors starts `false` too (`SubscriptionService.swift:176`) and only flips after a real
    /// fetch comes back empty. Conflating this with `isPrimaryEnabled` at a call site is exactly
    /// what let the CTA render at full brightness in the unreachable capture the controller
    /// reviewed: the DEBUG single-screen fixture route never wired `isPrimaryEnabled` at all.
    var showsPlans: Bool {
        !state.isPrepared || state.productsAvailable
    }

    /// U-10 (UX audit group 3, PROPOSAL). Read-through so the view never touches `state` directly
    /// for this, matching `isPrimaryEnabled`/`isRestoreEnabled`'s own shape.
    var isPurchasing: Bool { state.isPurchasing }

    /// `startTrial`'s OWN re-entry guard (fix round 1, added alongside `isPrimaryEnabled`'s
    /// relaxation above). Deliberately NOT the same property: `isPrimaryEnabled` now stays `true`
    /// through a purchase's own window so the pill looks enabled (`isWorking` carries the visual
    /// + the tap-blocking there); a SECOND, direct call into `startTrial` — the exact shape
    /// `test_secondTapWhileRequestingIsIgnored` makes, bypassing the pill entirely — must still be
    /// refused while one is already in flight, or two concurrent `bridge.purchase()` calls could
    /// fire. `private`: nothing outside this model reads it.
    private var canStartPurchase: Bool {
        state.isPrepared && state.productsAvailable && !state.isRequesting && !state.hasAdvanced
    }

    // MARK: - intents

    /// The shipped `.task` (`Screen13_Paywall.swift:79-119`) through the bridge. Runs once.
    func prepare() async {
        guard !state.isPrepared, !state.isRequesting else { return }
        state.isRequesting = true
        let entry = await bridge.prepare(forwardArrival: forwardArrival)
        state.isRequesting = false
        guard !hasLeft else { return }
        state.isPrepared = true
        switch entry {
        case .entitled:
            state.productsAvailable = true
            if forwardArrival { advanceOnce() }
        case .ready(let productsAvailable):
            state.productsAvailable = productsAvailable
        }
    }

    /// "Start the trial" for the selected plan: the shipped `handlePurchase` (`:336-362`)
    /// through the bridge. Ignored while disabled (in flight, unprepared, no product) — checked
    /// via `canStartPurchase`, not the view-facing `isPrimaryEnabled` (see that property's own
    /// dated comment for why the two split).
    func startTrial(_ plan: RedesignPlan) async {
        guard canStartPurchase else { return }
        state.isRequesting = true
        state.isPurchasing = true
        let outcome = await bridge.purchase(plan)
        state.isRequesting = false
        state.isPurchasing = false
        guard !hasLeft else { return }
        switch outcome {
        case .subscribed:
            advanceOnce()
        case .pending(let message):
            state.alertMessage = message
        case .cancelled:
            break
        case .failed(let message):
            state.alertMessage = message
        }
    }

    /// The shipped restore action (`:238-256`) through the bridge. No control renders it yet
    /// (FD-29); the intent exists so the control is a one-line add once drawn.
    ///
    /// Fix round 2 (2026-09-20, review finding 3). Missing `!state.isRetrying` let a restore
    /// start while `retryProducts()` was already mid-flight — `retryProducts()` itself guards
    /// against that race in the other direction, but `restore()` did not guard against it in
    /// this one. `isRestoreEnabled` already reads disabled here; this closes the same door in
    /// the intent itself, not just in what the control draws.
    func restore() async {
        guard state.isPrepared, !state.isRequesting, !state.isRetrying else { return }
        state.isRequesting = true
        let outcome = await bridge.restore()
        state.isRequesting = false
        guard !hasLeft else { return }
        switch outcome {
        case .entitled:
            advanceOnce()
        case .notEntitled:
            break
        case .failed(let message):
            state.alertMessage = message
        }
    }

    /// The shipped `.onChange(of: subscriptionService.isSubscribed)` (`:129-133`): an
    /// entitlement that arrives while the member is on the screen (a pending purchase approved,
    /// a restore delivered by the updates listener) advances, forward flow only.
    func entitlementChanged(_ isEntitled: Bool) {
        guard isEntitled, forwardArrival, !hasLeft else { return }
        advanceOnce()
    }

    func dismissAlert() {
        state.alertMessage = nil
    }

    /// Hunt #9. Refreshes the product list and nothing else: never re-runs the entry sequence,
    /// never advances. Ignored while anything is in flight or after the member has left.
    func retryProducts() async {
        guard state.isPrepared, !state.isRequesting, !state.isRetrying, !state.hasAdvanced else { return }
        state.isRetrying = true
        let available = await bridge.refreshProducts()
        state.isRetrying = false
        guard !hasLeft else { return }
        state.productsAvailable = available
    }

    /// Leaves the node (`state.goBack()`, routed by path in `OnboardingState.swift:825-836`).
    /// Callable regardless of `isRequesting`; the stale-outcome guards above discard whatever
    /// lands afterwards.
    func back() {
        hasLeft = true
        onBack()
    }

    // MARK: - private

    /// Leaves the paywall exactly once (`Screen13_Paywall.swift:349-353`).
    private func advanceOnce() {
        guard !state.hasAdvanced else { return }
        state.hasAdvanced = true
        onAdvance()
    }
}
