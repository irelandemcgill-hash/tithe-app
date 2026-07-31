import Foundation
import StoreKit

// MARK: - TrialStats

/// Snapshot of a user's trial activity used to project forward how much focus time they'll
/// accumulate if they subscribe.
///
/// Usage:
/// ```swift
/// let stats = TrialStats(trialDays: 12, totalHours: 6.0, totalSessions: 8)
/// let (hours, sessions) = stats.projected(months: 3)  // → ~45.66 hrs, ~60 sessions
/// ```
struct TrialStats {
    let trialDays: Int
    let totalHours: Double
    let totalSessions: Int

    /// Projects the user's trial-period daily rate forward to the requested number of months.
    ///
    /// - Parameter months: Number of calendar months to project (typically 3, 6, 9, or 12).
    /// - Returns: Projected total hours and session count. Returns (0, 0) when `trialDays` is 0
    ///   to guard against division by zero.
    func projected(months: Int) -> (hours: Double, sessions: Int) {
        guard trialDays > 0 else { return (0, 0) }
        let dailyHours = totalHours / Double(trialDays)
        let dailySessions = Double(totalSessions) / Double(trialDays)
        let days = Double(months) * 30.44
        return (hours: dailyHours * days, sessions: Int(dailySessions * days))
    }
}

// MARK: - SubscriptionService

/// Single source of truth for all StoreKit 2 subscription logic.
///
/// Responsibilities:
/// - Fetches monthly and annual product objects from the App Store (or local StoreKit config).
/// - Owns the purchase flow, verifying JWS transactions and finishing them.
/// - Maintains `isSubscribed`, `isInTrial`, `trialExpired`, and related state as `@Published` properties.
/// - Writes `AppGroup.Keys.isSubscribed` after every state refresh so extension targets stay current.
/// - Checks `isEligibleForIntroOffer` when products load to guard upsell copy for returning users.
/// - Listens to `Transaction.updates` for the app's entire lifetime so renewals/cancellations
///   are handled without requiring an app restart.
///
/// Injection:
/// ```swift
/// // TitheApp.swift
/// @StateObject private var subscriptionService = SubscriptionService()
/// // ...
/// .environmentObject(subscriptionService)
/// ```
///
/// - Note: `StoreKit.framework` is linked automatically on iOS; no additional setup required.
@MainActor
final class SubscriptionService: ObservableObject {

    // MARK: - Product IDs

    static let monthlyProductID = "com.takeyourtithe.tithe.subscription.monthly"
    static let annualProductID  = "com.takeyourtithe.tithe.subscription.annual"

    /// Free-trial length in days. Must match the P2W intro offer configured in
    /// App Store Connect (and Tithe-SK.storekit for local testing).
    static let trialDurationDays = 14

    // MARK: - Fallback Prices

    /// Fallback display string shown in paywall fine print when the StoreKit
    /// product lookup fails (network failure, App Store sandbox issues,
    /// products not yet propagated). Mirrors the canonical price configured
    /// in App Store Connect.
    ///
    /// **Single source of truth.** Any consumer that needs to display the
    /// price when `monthlyProduct` is nil should reference these constants
    /// rather than hardcoding a literal — otherwise a regional price change,
    /// promotional period, or future increase would surface stale figures.
    ///
    /// When App Store Connect pricing changes, update these in lockstep with
    /// the `AppStoreMetadata.md` reconciliation.
    static let fallbackMonthlyPrice = "$9.99"
    static let fallbackAnnualPrice  = "$79.99"

    // MARK: - Published State

    /// All subscription products fetched from the App Store / local StoreKit config.
    @Published private(set) var products: [Product] = []

    /// `true` when the user has a verified, non-revoked active subscription entitlement.
    ///
    /// READ THIS WITH `hasResolvedEntitlements`. It is `false` at launch until
    /// `refreshSubscriptionStatus()` finishes, so `!isSubscribed` alone does NOT
    /// mean "not a subscriber" — it also means "we have not looked yet."
    @Published private(set) var isSubscribed: Bool = false

    /// `true` once `refreshSubscriptionStatus()` has completed at least one pass,
    /// i.e. the subscription booleans above reflect an actual entitlement check
    /// rather than their pre-launch defaults.
    ///
    /// Load-bearing for the Gate 3 paywall in `TitheApp`. That gate fails CLOSED
    /// (no entitlement ⇒ paywall), which is only safe once we have actually
    /// looked. Without this flag a paying subscriber would be shown the hard
    /// paywall on every cold launch for the whole of `setup()` — and `setup()`
    /// awaits `fetchProducts()` (a network call) BEFORE the entitlement check, so
    /// that window is as long as the App Store takes to answer, not milliseconds.
    ///
    /// Never reset to `false`. A later refresh may change the booleans, but the
    /// fact that we have looked at least once is permanent for the session.
    /// `Transaction.currentEntitlements` reads locally-cached entitlements, so
    /// this still flips true offline.
    @Published private(set) var hasResolvedEntitlements: Bool = false

    /// `true` when the user is subscribed AND their current entitlement is in a free-trial period.
    /// Derived from `transaction.offer?.paymentMode == .freeTrial` (iOS 17.2+).
    @Published private(set) var isInTrial: Bool = false

    /// `true` when the user has no active subscription AND `trialStartDate` exists in App Group,
    /// indicating the trial has ended. `false` for brand-new users who have never started a trial.
    @Published private(set) var trialExpired: Bool = false

    /// The expiration date of the user's current subscription or trial period.
    /// Derived from `transaction.expirationDate`; `nil` if not subscribed.
    @Published private(set) var trialExpirationDate: Date? = nil

    /// `true` when at least one subscription product is eligible for a free intro offer.
    /// Used to swap paywall CTA sub-copy for returning users who have already used the trial.
    @Published private(set) var isEligibleForTrial: Bool = false

    /// Last error string from a purchase attempt. `nil` when no error.
    @Published private(set) var purchaseError: String? = nil

    // MARK: - Private

    /// Long-running task that listens for `Transaction.updates` for the app's lifetime.
    /// Stored so it can be cancelled on `deinit`.
    private var updatesTask: Task<Void, Never>?

    /// Tracks whether `trialExpired` was true on the last `refreshSubscriptionStatus()` call.
    /// Used to detect the first moment the trial expires so post-trial notifications are
    /// scheduled exactly once.
    private var previousTrialExpired: Bool = false

    // MARK: - Init / Deinit

    init() {
        // Start the Transaction.updates listener immediately so the service never misses
        // a renewal, cancellation, or billing-retry event.
        updatesTask = Task { [weak self] in
            await self?.listenForTransactionUpdates()
        }
    }

    deinit {
        updatesTask?.cancel()
    }

    // MARK: - Launch Setup

    /// Fetches products, checks subscription status, and evaluates intro-offer eligibility.
    ///
    /// Call once at app launch from `TitheApp` (e.g., `.task { await subscriptionService.setup() }`).
    func setup() async {
        await fetchProducts()
        await refreshSubscriptionStatus()
        await checkTrialEligibility()
    }

    // MARK: - Product Fetch

    /// True after a fetch attempt that produced no purchasable products —
    /// either the request threw (network) or the App Store returned an empty
    /// list (product IDs unknown, or the Paid Applications agreement is not
    /// active in App Store Connect). Drives the paywalls' visible error +
    /// retry state; before 2026-07-11 this failed silently and the paywall
    /// became a dead end (found on-device, build-14 QA walk).
    @Published private(set) var productsUnavailable = false

    /// Injectable fetch seam so tests can drive the empty/throw branches
    /// without StoreKit (build-16 sweep, code-review P1 — this flag is the
    /// only thing between a failed fetch and a dead paywall, and it had
    /// zero coverage). Default hits the real App Store.
    var productFetcher: (Set<String>) async throws -> [Product] = { ids in
        try await Product.products(for: ids)
    }

    /// Fetches the monthly and annual `Product` objects from the App Store or local StoreKit config.
    ///
    /// Products are used by `PaywallView` to display prices via `product.displayPrice`.
    func fetchProducts() async {
        do {
            products = try await productFetcher([
                Self.monthlyProductID,
                Self.annualProductID
            ])
            productsUnavailable = products.isEmpty
        } catch {
            products = []
            productsUnavailable = true
        }
    }

    // MARK: - Intro Offer Eligibility

    /// Checks whether any subscription product is still eligible for the intro (free-trial) offer.
    ///
    /// Result is stored in `isEligibleForTrial`. Paywall CTA sub-copy should reflect this: show
    /// "Start your 14-day free trial" only when `isEligibleForTrial` is `true`.
    func checkTrialEligibility() async {
        var eligible = false
        for product in products {
            if let subscription = product.subscription {
                let isEligible = await subscription.isEligibleForIntroOffer
                if isEligible {
                    eligible = true
                    break
                }
            }
        }
        isEligibleForTrial = eligible
    }

    // MARK: - Purchase

    /// Initiates a purchase flow for the provided product.
    ///
    /// On success:
    /// - Verifies the transaction via StoreKit 2 JWS.
    /// - Calls `transaction.finish()` to prevent re-delivery.
    /// - Writes `trialStartDate` to App Group if this is the user's first trial purchase.
    /// - Calls `refreshSubscriptionStatus()` to update all published state.
    ///
    /// - Parameter product: The `Product` to purchase (monthly or annual).
    /// - Throws: `VerificationResult.VerificationError` if the transaction fails JWS verification.
    /// Outcome of a purchase attempt, so callers can give the right feedback
    /// instead of a silent dead-end. A `.pending` purchase (Ask to Buy / SCA)
    /// previously did nothing visible; callers can now tell the user it will
    /// complete on its own (the Transaction.updates listener flips isSubscribed
    /// on approval).
    enum PurchaseOutcome {
        case subscribed   // entitlement is active now
        case pending      // awaiting external approval; resolves via Transaction.updates
        case cancelled    // user dismissed the purchase sheet
    }

    @discardableResult
    func purchase(_ product: Product) async throws -> PurchaseOutcome {
        purchaseError = nil
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            let transaction = try verification.payloadValue
            await transaction.finish()

            // Store trialStartDate sentinel the first time a trial starts.
            // This is only a "trial was ever started" marker — NOT the source of truth for gating.
            // On iOS 17.0/17.1 we cannot inspect offer.paymentMode, so we write the sentinel
            // conservatively whenever a first-time purchase completes and no sentinel exists yet.
            if AppGroup.defaults.object(forKey: AppGroup.Keys.trialStartDate) == nil {
                var isTrialPurchase = true  // assume trial on first purchase
                if #available(iOS 17.2, *) {
                    isTrialPurchase = (transaction.offer?.paymentMode == .freeTrial)
                }
                if isTrialPurchase {
                    AppGroup.defaults.set(
                        Date().timeIntervalSince1970,
                        forKey: AppGroup.Keys.trialStartDate
                    )
                }
            }

            await refreshSubscriptionStatus()

            // Schedule upsell notifications on first trial purchase.
            // After refreshSubscriptionStatus(), isInTrial reflects the new state.
            if isInTrial, let expiry = trialExpirationDate {
                NotificationService.shared.scheduleTrialUpsellNotifications(
                    trialExpirationDate: expiry
                )
            }

            // Cancel all subscription notifications when user becomes a paid subscriber
            // (i.e., subscribed but no longer in the trial free period).
            if isSubscribed && !isInTrial {
                NotificationService.shared.cancelAllSubscriptionNotifications()
            }
            return .subscribed

        case .userCancelled:
            return .cancelled

        case .pending:
            // Awaiting external approval (Ask to Buy / SCA). The
            // Transaction.updates listener will catch the approval and refresh
            // entitlement state; callers surface an interim message so the user
            // isn't left on a dead spinner.
            return .pending

        @unknown default:
            return .cancelled
        }
    }

    // MARK: - Restore

    /// Triggers App Store sync to re-deliver all current entitlements, then refreshes state.
    ///
    /// Required by App Store Review Guideline 3.1.1 — always expose a Restore Purchases button
    /// in `PaywallView`.
    func restore() async {
        purchaseError = nil
        do {
            try await AppStore.sync()
        } catch {
            // A swallowed sync failure previously made the App-Store-required
            // Restore button a silent dead-end tap. Surface it via the same
            // published error the paywalls already display.
            purchaseError = error.localizedDescription
        }
        await refreshSubscriptionStatus()
    }

    // MARK: - Subscription Status Refresh

    /// Iterates `Transaction.currentEntitlements` to compute the canonical subscription state.
    ///
    /// This is the ONLY place subscription booleans are written. All other code reads
    /// `@Published` properties from this service.
    ///
    /// After computing state, writes `AppGroup.Keys.isSubscribed` and
    /// `AppGroup.Keys.subscriptionExpiryDate` so extension targets stay current.
    func refreshSubscriptionStatus() async {
        var subscribed = false
        var inTrial = false
        var expirationDate: Date? = nil

        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            guard transaction.revocationDate == nil else { continue }
            guard transaction.productID == Self.monthlyProductID
                    || transaction.productID == Self.annualProductID else { continue }

            subscribed = true
            expirationDate = transaction.expirationDate

            // iOS 17.2+: `transaction.offer` is non-nil only when an offer was redeemed.
            // On iOS 17.0/17.1, we cannot inspect the offer payment mode; inTrial stays false
            // and the App Group sentinel is used to derive trialExpired instead.
            if #available(iOS 17.2, *) {
                if transaction.offer?.paymentMode == .freeTrial {
                    inTrial = true
                }
            }
        }

        // "Trial expired" must require the 14-day trial WINDOW to have actually
        // elapsed — not merely that a trial was once started and no entitlement is
        // currently detected. Otherwise a user who JUST started a trial during
        // onboarding (or a transient entitlement-detection gap right afterward) is
        // falsely flagged expired and hard-paywalled the instant they finish
        // onboarding, before ever reaching the dashboard.
        let trialStart = AppGroup.defaults.object(forKey: AppGroup.Keys.trialStartDate) as? Double
        let trialWindowElapsed: Bool = {
            guard let trialStart else { return false }
            let trialEnd = Date(timeIntervalSince1970: trialStart).addingTimeInterval(TimeInterval(Self.trialDurationDays * 24 * 60 * 60))
            return Date() >= trialEnd
        }()
        let newlyExpired = !subscribed && trialWindowElapsed

        self.isSubscribed = subscribed
        self.isInTrial = subscribed && inTrial

        // trialExpired: no active entitlement AND the 14-day trial window has elapsed.
        // Distinguishes genuinely-post-trial users (show the expired paywall) from
        // brand-new users AND just-started-trial users (who must NOT be paywalled).
        self.trialExpired = newlyExpired
        self.trialExpirationDate = expirationDate

        // Schedule post-trial notifications on the first status refresh where trial has expired.
        // previousTrialExpired ensures this only fires once (not on every subsequent launch).
        if newlyExpired && !previousTrialExpired {
            if let startInterval = AppGroup.defaults.object(forKey: AppGroup.Keys.trialStartDate) as? Double {
                let startDate = Date(timeIntervalSince1970: startInterval)
                let expiry = Calendar.current.date(byAdding: .day, value: 14, to: startDate) ?? Date()
                NotificationService.shared.schedulePostTrialNotifications(trialExpirationDate: expiry)
            }
        }
        previousTrialExpired = newlyExpired

        // Cancel all subscription notifications when user has an active paid subscription
        // (handles auto-renewals, restores, and entitlement recovery detected via updates listener).
        if subscribed && !inTrial {
            NotificationService.shared.cancelAllSubscriptionNotifications()
        }

        // The entitlement check has now actually run. Set LAST so no observer can
        // read `hasResolvedEntitlements == true` alongside stale booleans, and
        // set unconditionally — "we looked" is true even when the answer is
        // "no entitlement", which is precisely the case Gate 3 must act on.
        hasResolvedEntitlements = true

        // Write App Group booleans for extension targets.
        AppGroup.defaults.set(subscribed, forKey: AppGroup.Keys.isSubscribed)
        if let expiry = expirationDate {
            AppGroup.defaults.set(
                expiry.timeIntervalSince1970,
                forKey: AppGroup.Keys.subscriptionExpiryDate
            )
        }
    }

    // MARK: - Trial Days Remaining

    /// Number of calendar days remaining until the trial or subscription expires.
    ///
    /// Returns `0` when not in trial or when `trialExpirationDate` is `nil`.
    var trialDaysRemaining: Int {
        guard let expiry = trialExpirationDate, isInTrial else { return 0 }
        return max(
            0,
            Calendar.current.dateComponents([.day], from: Date(), to: expiry).day ?? 0
        )
    }

    // MARK: - Transaction.updates Listener

    /// Long-running async loop that processes all incoming transaction updates.
    ///
    /// Called once from `init()` and kept alive for the app's entire lifetime.
    /// Handles: renewals, cancellations, billing-retry resolutions, and refunds.
    private func listenForTransactionUpdates() async {
        for await _ in Transaction.updates {
            await refreshSubscriptionStatus()
        }
    }
}
