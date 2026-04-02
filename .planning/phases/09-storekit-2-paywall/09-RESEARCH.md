# Phase 9: StoreKit 2 Paywall - Research

**Researched:** 2026-04-02
**Domain:** StoreKit 2 subscriptions, SwiftUI paywall, UNUserNotifications, App Group entitlement sharing
**Confidence:** HIGH

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**Paywall Screen Design**
- Fully custom PaywallView — no SubscriptionStoreView. Full brand control over every pixel.
- Headline: "Not everyone stays. You should."
- Plan layout: Stacked cards, annual on top (dominant, highlighted, "Recommended" badge + "4 months free"), monthly below (smaller, understated). Vertical scroll.
- CTA button copy: "Accept my invitation." — membership acceptance framing, not a purchase.
- Pricing: $9.99/month, $79.99/year (annual = ~$6.67/mo)
- Brand styling: Court Green palette, RomeluVomelu headlines, RoyaleCouture-Sans body, consistent with rest of app.
- Compliance: Restore purchases button, terms/privacy links — added manually (not via SubscriptionStoreView).

**Paywall Placement and Gating**
- During trial (~day 10): Soft dismissible Dashboard card appears. "Your trial ends in X days" with subtle "View plans" link. Not a modal, not aggressive.
- Post-trial: Full app gate. Paywall is the first and only screen. User cannot access Dashboard, Settings, or any feature until they subscribe.
- "View my history" link on the paywall — they can still see their session history and stats. Data is never held hostage, but the app is.
- 4-gate routing in TitheApp:
  1. `!onboardingComplete` → Onboarding
  2. `!authenticated` → SignInView
  3. `!subscribed && trialExpired` → PaywallView (with "View my history")
  4. Else → Dashboard

**Post-Trial Notifications**
- Continue at reduced frequency: 1 notification per week for 30 days post-trial, then stop entirely.
- Framing: Streak and progress-based, not subscription-based. "Your 12-day streak is fading" not "Subscribe now for $9.99."
- Final message at 30 days: "Your data is still here." Then silence.

**Day 11-14 Upsell Modal**
- Fires days 11, 12, 13, and 14 of the trial — unless user subscribes, at which point it stops.
- Format: Full-screen modal, same layout each day. Copy evolves with countdown urgency.
- Stats approach: Forward-projected extrapolation. Take user's actual trial data (hours focused, sessions completed) and project it forward to 3, 6, 9, and 12 months.
  - Example: "In 12 days, you've reclaimed 6.5 hours. In 3 months, that's 48 hours. In 12 months, that's 192 hours — 8 full days you own."
- Method-personalized closing tagline:
  - Savings: "That's $X invested in your future."
  - Fitness: "That's X workouts you showed up for."
  - Charity: "That's $X given to causes you believe in."
- Push notification tone: Identity-framed, all 4 days. Speaks to who they're becoming, not what they're losing. Copy evolves but tone stays consistent.
  - Example: "You showed up 8 times. That's not a trial — that's a habit."

### Claude's Discretion
- Exact day 11-14 push notification copy (identity-framed direction is locked, specific wording is flexible)
- Exact day 10 Dashboard card design and copy
- Loading states and error handling for StoreKit purchase flow
- Restore purchases UX flow
- Manage subscription entry point design in Settings

### Deferred Ideas (OUT OF SCOPE)
None — discussion stayed within phase scope.
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| PAY-01 | StoreKit 2 paywall with 14-day free trial, monthly ($9.99) and annual ($79.99) plans | SubscriptionService with Product.products(), Transaction.updates, currentEntitlements, StoreKit config file |
| PAY-02 | Annual plan highlighted as recommended with "4 months free" framing | Custom PaywallView card layout; annual savings calculation ($79.99 vs $119.88) |
| PAY-03 | Post-trial hard wall prevents new sessions (history remains viewable) | 4-gate routing in TitheApp; SubscriptionService.isSubscribed + trialExpired state; App Group boolean write |
| PAY-04 | Day 12-13 upsell surfaces push notification + in-app modal with dynamic trial stats | UNCalendarNotificationTrigger scheduled on trial start; UpsellModalView; SessionStore stat projection |
</phase_requirements>

---

## Summary

Phase 9 implements a complete StoreKit 2 subscription system for the Tithe app: two auto-renewable subscription SKUs (monthly + annual), a 14-day Apple-native free trial, full app gating after trial expiry, a day 11-14 upsell modal with forward-projected stats, identity-framed push notifications, and cross-target subscription status sharing via App Group UserDefaults.

The architecture is a single `SubscriptionService` ObservableObject that owns all StoreKit interaction, subscription state computation, and App Group writes. It follows the same `@StateObject` injection pattern established for `AuthService`, `SessionService`, and others. Extensions never call StoreKit — they only read `AppGroup.defaults.bool(forKey: AppGroup.Keys.isSubscribed)`.

The key complexity points are: (1) computing `trialExpired` from the actual transaction `expirationDate` rather than from a locally-stored start date, so App Store sandbox rescissions and refunds are automatically handled; (2) scheduling day 11-14 notifications at trial start using `UNCalendarNotificationTrigger` relative to the trial's actual expiration date; (3) projecting trial stats forward (hours/sessions extrapolated to 3/6/9/12 months) using `SessionStore` data already available in the app.

**Primary recommendation:** Build `SubscriptionService` as the single source of truth. Wire `Transaction.updates` at app launch. Compute `isInTrial` and `trialExpired` from verified transaction data only. Write App Group boolean after every state change.

---

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| StoreKit (framework) | iOS 17+ (StoreKit 2 API) | Product fetch, purchase, transaction verification, subscription status | Apple-native; no RevenueCat per project decision |
| UserNotifications (framework) | iOS 17+ | Day 11-14 upsell + post-trial notifications | Already used in project via NotificationService |
| SwiftUI | iOS 17+ | PaywallView, UpsellModalView, trial banner card | Existing app stack |
| Foundation | iOS 17+ | Date arithmetic for trial day computation | Standard |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| StoreKitTest | iOS 17+ (Xcode) | Local .storekit configuration file for deterministic testing without network | All development; switched to App Store Connect for TestFlight |
| AppStorage / UserDefaults | iOS 17+ | App Group `isSubscribed` boolean for extension reads | Subscription state that extensions need |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Custom SubscriptionService | RevenueCat SDK | Out of scope per REQUIREMENTS.md "Out of Scope" list — overkill for 2 SKUs |
| Custom PaywallView | SubscriptionStoreView | Out of scope per locked decision — full brand control required |
| UNCalendarNotificationTrigger | BGAppRefreshTask + remote push | Remote push requires server infra; local notifications are sufficient for trial day triggers |

**Installation:** No new packages. StoreKit and UserNotifications are system frameworks. Add `StoreKit.framework` capability is implicit on iOS; ensure Xcode target links it automatically (it does by default).

---

## Architecture Patterns

### Recommended Project Structure
```
Tithe/
├── Services/
│   └── SubscriptionService.swift     # Single source of truth for all StoreKit logic
├── Screens/
│   └── Paywall/
│       ├── PaywallView.swift          # Full custom paywall (post-trial gate + trial-time presentation)
│       ├── PlanCardView.swift         # Reusable annual/monthly plan card component
│       └── UpsellModalView.swift      # Day 11-14 full-screen modal
├── Views/
│   └── TrialBannerCardView.swift      # Day 10 Dashboard soft card
└── AppGroup.swift                     # Add isSubscribed, trialStartDate, subscriptionExpiryDate keys
```

### Pattern 1: SubscriptionService — Observable State Owner

**What:** A single `@MainActor` ObservableObject that fetches products, manages purchase flow, maintains `isSubscribed` / `isInTrial` / `trialExpired` / `trialDaysRemaining` computed state, and writes App Group UserDefaults on every state change.

**When to use:** Any view or service that needs subscription awareness reads from this object via `@EnvironmentObject`.

```swift
// Source: Apple Developer Documentation, Transaction.currentEntitlements pattern
@MainActor
final class SubscriptionService: ObservableObject {
    static let monthlyProductID = "com.takeyourtithe.tithe.subscription.monthly"
    static let annualProductID  = "com.takeyourtithe.tithe.subscription.annual"

    @Published private(set) var products: [Product] = []
    @Published private(set) var isSubscribed: Bool = false
    @Published private(set) var isInTrial: Bool = false
    @Published private(set) var trialExpired: Bool = false
    @Published private(set) var trialExpirationDate: Date? = nil

    private var updatesTask: Task<Void, Never>?

    init() {
        updatesTask = Task { await listenForTransactionUpdates() }
    }

    deinit { updatesTask?.cancel() }

    // MARK: - Launch setup (call from TitheApp.init or .onAppear)
    func setup() async {
        await fetchProducts()
        await refreshSubscriptionStatus()
    }

    // MARK: - Product fetch
    func fetchProducts() async {
        do {
            products = try await Product.products(for: [
                Self.monthlyProductID,
                Self.annualProductID
            ])
        } catch {
            products = []
        }
    }

    // MARK: - Purchase
    func purchase(_ product: Product) async throws {
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            let transaction = try verification.payloadValue
            await transaction.finish()
            await refreshSubscriptionStatus()
        case .userCancelled:
            break
        case .pending:
            break
        @unknown default:
            break
        }
    }

    // MARK: - Restore
    func restore() async {
        try? await AppStore.sync()
        await refreshSubscriptionStatus()
    }

    // MARK: - Status refresh (call at launch + on Transaction.updates)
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

            // iOS 17.2+: transaction.offer is populated only when an offer is redeemed
            if transaction.offer?.paymentMode == .freeTrial {
                inTrial = true
            }
        }

        self.isSubscribed = subscribed
        self.isInTrial = subscribed && inTrial
        // trialExpired: no active entitlement AND we have evidence a trial was started
        // Derive from stored trialStartDate in App Group if no current entitlement found
        let trialStarted = AppGroup.defaults.object(forKey: AppGroup.Keys.trialStartDate) != nil
        self.trialExpired = !subscribed && trialStarted
        self.trialExpirationDate = expirationDate

        // Write App Group boolean for extensions
        AppGroup.defaults.set(subscribed, forKey: AppGroup.Keys.isSubscribed)
        if let expiry = expirationDate {
            AppGroup.defaults.set(expiry.timeIntervalSince1970,
                                  forKey: AppGroup.Keys.subscriptionExpiryDate)
        }
    }

    // MARK: - Transaction.updates listener (runs for app lifetime)
    private func listenForTransactionUpdates() async {
        for await _ in Transaction.updates {
            await refreshSubscriptionStatus()
        }
    }

    // MARK: - Trial days remaining (for banner card, modal)
    var trialDaysRemaining: Int {
        guard let expiry = trialExpirationDate, isInTrial else { return 0 }
        return max(0, Calendar.current.dateComponents([.day], from: Date(), to: expiry).day ?? 0)
    }
}
```

### Pattern 2: 4-Gate Routing in TitheApp

**What:** Extend the existing 3-gate routing with a subscription gate between auth and dashboard.

**When to use:** Any time app state changes — onAppear, scenePhase change, transaction update.

```swift
// Source: Existing TitheApp.swift routing pattern + CONTEXT.md decision
} else if subscriptionService.trialExpired && !subscriptionService.isSubscribed {
    // Gate 3: Trial expired — hard paywall
    PaywallView()
        .environmentObject(subscriptionService)
        .environmentObject(sessionService)  // for "View my history" link
} else {
    // Gate 4: Authenticated + entitled — show dashboard
    NavigationStack { DashboardView(healthKit: healthKitService) }
    // ... environmentObjects ...
}
```

### Pattern 3: Day 11-14 Notifications Scheduled at Trial Start

**What:** When the user completes their first purchase (entering the free trial), schedule 4 calendar-based notifications for days 11, 12, 13, 14 of the trial period.

**When to use:** Call once inside `purchase()` success path, guarded by "not already scheduled" flag in App Group.

```swift
// Source: UNUserNotificationCenter calendar trigger pattern
func scheduleTrialUpsellNotifications(trialExpirationDate: Date) {
    let center = UNUserNotificationCenter.current()
    let calendar = Calendar.current

    // Days 11, 12, 13, 14 = days before expiry: 3, 2, 1, 0
    let daysBeforeExpiry = [3, 2, 1, 0]

    for daysBack in daysBeforeExpiry {
        guard let notificationDate = calendar.date(
            byAdding: .day, value: -daysBack, to: trialExpirationDate
        ) else { continue }

        let dayNumber = 14 - daysBack  // days 11-14
        let content = UNMutableNotificationContent()
        content.title = "Tithe"
        content.body = upsellNotificationCopy(day: dayNumber)
        content.sound = .default

        let components = calendar.dateComponents([.year, .month, .day, .hour], from: notificationDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: "tithe.upsell.day\(dayNumber)",
            content: content,
            trigger: trigger
        )
        center.add(request)
    }
}
```

### Pattern 4: Forward-Projected Stats for UpsellModalView

**What:** Take `SessionStore` actual trial data and project to 3, 6, 9, 12 months. Display in the upsell modal.

**When to use:** UpsellModalView init, driven by trialDaysElapsed and SessionStore.

```swift
// Source: SessionStore.totalFocusMinutes + sessions.count (existing properties)
struct TrialStats {
    let trialDays: Int
    let totalHours: Double
    let totalSessions: Int

    func projected(months: Int) -> (hours: Double, sessions: Int) {
        guard trialDays > 0 else { return (0, 0) }
        let dailyHours = totalHours / Double(trialDays)
        let dailySessions = Double(totalSessions) / Double(trialDays)
        let days = Double(months) * 30.44
        return (hours: dailyHours * days, sessions: Int(dailySessions * days))
    }
}
```

### Anti-Patterns to Avoid

- **Storing trial start date locally as the source of truth for gating:** App Store can rescind the trial (refund, fraud detection). Always derive `isSubscribed` and `trialExpired` from `Transaction.currentEntitlements`, not from a locally-written start date. The App Group `trialStartDate` is only used to detect "trial was ever started" for showing the expired paywall vs. the new-user paywall.
- **Calling StoreKit from extension targets:** Extensions must never import StoreKit or call any StoreKit API. They read only from App Group UserDefaults.
- **Forgetting `transaction.finish()`:** Not calling finish causes StoreKit to re-deliver the transaction on every app launch via `Transaction.updates`. Always finish after verifying and delivering content.
- **Hardcoding prices in the PaywallView:** Always use `product.displayPrice` for the price string — this picks up the correct locale and currency. Only the plan structure ($9.99/mo, $79.99/yr) is locked by user decision; always display what comes from the Product object.
- **Checking intro offer eligibility to show "14 days free" copy:** The paywall always shows the trial offer because the copy is locked by brand decision. However, check `product.subscription?.isEligibleForIntroOffer` to conditionally show "Start your 14-day trial" vs "Subscribe" on the CTA for returning users who have already used the trial.
- **Scheduling upsell notifications more than once:** Guard with an App Group boolean `tithe.subscription.upsellNotificationsScheduled`. If already true, skip scheduling.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| JWS transaction verification | Custom signature verification | `VerificationResult.payloadValue` — StoreKit 2 does it automatically | Cryptographic signing is done by Apple; incorrect manual verification is a security and reliability failure |
| Subscription status persistence | Custom Keychain/SwiftData subscription record | `Transaction.currentEntitlements` — always current from App Store | App Store is the source of truth; local caches go stale on refunds/rescissions |
| Receipt validation | Server-side receipt parsing | Not needed with StoreKit 2 — `Transaction` objects are JWS-signed and verified client-side | Receipt validation is a StoreKit 1 pattern; StoreKit 2 handles this automatically |
| Sandbox test accounts | Multiple Apple IDs | Xcode StoreKit Configuration File (`.storekit`) | Local testing with accelerated renewals, no Apple ID switching required |
| Intro offer eligibility tracking | Custom "has seen trial" UserDefaults flag | `product.subscription?.isEligibleForIntroOffer` — Apple tracks eligibility per subscription group | Apple enforces one-trial-per-subscription-group; trust their flag |

**Key insight:** StoreKit 2's JWS transaction model eliminates all server-side receipt validation and most local caching patterns that were necessary with StoreKit 1. Trust `Transaction.currentEntitlements` as the live source of truth at every subscription check.

---

## Common Pitfalls

### Pitfall 1: Checking `isInTrial` from a Locally-Stored Start Date
**What goes wrong:** Trial gating becomes incorrect after App Store-side rescissions, refunds, or sandbox resets.
**Why it happens:** Developer writes `trialStartDate` to UserDefaults at purchase time and computes `trialExpired = Date() > trialStartDate + 14.days`. This ignores App Store authority.
**How to avoid:** Always derive `isInTrial` from `transaction.offer?.paymentMode == .freeTrial` on a verified transaction in `Transaction.currentEntitlements`. The local `trialStartDate` is only a "was trial ever started" sentinel for UI purposes (showing expired paywall vs. new user paywall).
**Warning signs:** Trial state doesn't update after a sandbox refund or reset.

### Pitfall 2: Missing `Transaction.updates` Listener
**What goes wrong:** Renewals, cancellations, and billing-retry resolutions are missed. User's subscription state goes stale after launch.
**Why it happens:** Developer only calls `refreshSubscriptionStatus()` on launch but doesn't maintain the long-running async `Transaction.updates` listener.
**How to avoid:** Start the listener in `SubscriptionService.init()` as a `Task` stored in `updatesTask`. Cancel it in `deinit`. Wire it to call `refreshSubscriptionStatus()` on every update.
**Warning signs:** Subscription status doesn't update without a restart.

### Pitfall 3: Not Calling `transaction.finish()`
**What goes wrong:** StoreKit re-delivers the same transaction every time the app launches, causing repeated `refreshSubscriptionStatus()` calls and potential duplicate processing.
**Why it happens:** Developer verifies the transaction but forgets to finish it.
**How to avoid:** Always call `await transaction.finish()` immediately after verifying and recording the transaction.
**Warning signs:** `Transaction.updates` fires repeatedly for the same transaction on each app launch.

### Pitfall 4: App Review Rejection for Missing Restore Purchases
**What goes wrong:** App is rejected by App Store Review (Guideline 3.1.1).
**Why it happens:** Custom paywall views (not using `SubscriptionStoreView`) must manually include a Restore Purchases button — the system doesn't add it automatically.
**How to avoid:** Add a clearly labeled "Restore purchases" button to `PaywallView` that calls `subscriptionService.restore()`. Also add a "Manage subscription" row in SettingsView.
**Warning signs:** Paywall has no restore path visible to a fresh App Review login.

### Pitfall 5: Displaying Hardcoded Price Strings
**What goes wrong:** Prices display incorrectly for non-US App Store territories or after pricing changes.
**Why it happens:** Hardcoding "$9.99/month" strings in PaywallView.
**How to avoid:** Use `product.displayPrice` for all price display. The plan card framing ("4 months free", "Recommended") is brand copy and is fine to hardcode; the actual dollar amount must come from the Product.
**Warning signs:** Prices look correct in US but wrong in Canada, UK, or EU.

### Pitfall 6: Intro Offer Eligibility on Returning Users
**What goes wrong:** A returning user who previously used the trial sees "Start your 14-day free trial" CTA — misleading and potentially a guideline violation.
**Why it happens:** CTA copy is always "Accept my invitation." in this design. However, the trial offer sub-copy ("14 days free, then $9.99/month") should be conditioned on eligibility.
**How to avoid:** Check `await product.subscription?.isEligibleForIntroOffer` when products load. Store result in `SubscriptionService.isEligibleForTrial`. Swap sub-copy on the plan card (not the CTA — the CTA copy is locked).
**Warning signs:** Test with a sandbox account that has already used the trial; offer text still says "14 days free."

### Pitfall 7: Upsell Notifications Scheduled Multiple Times
**What goes wrong:** User receives duplicate notifications on days 11-14.
**Why it happens:** `scheduleTrialUpsellNotifications()` is called on every `refreshSubscriptionStatus()` or every app launch.
**How to avoid:** Guard with a boolean in App Group UserDefaults (`tithe.subscription.upsellNotificationsScheduled`). Set it to `true` immediately after scheduling. Cancel existing upsell notification IDs before re-scheduling if ever needed.
**Warning signs:** Multiple notifications arrive on the same upsell day.

---

## Code Examples

Verified patterns from official sources and verified community implementations:

### Fetching Products
```swift
// Source: Apple Developer Documentation — Product.products(for:)
products = try await Product.products(for: [
    "com.takeyourtithe.tithe.subscription.monthly",
    "com.takeyourtithe.tithe.subscription.annual"
])
```

### Purchase with Verification
```swift
// Source: StoreKit 2 canonical pattern — VerificationResult.payloadValue
let result = try await product.purchase()
if case .success(let verification) = result {
    let transaction = try verification.payloadValue  // throws if unverified
    await transaction.finish()
}
```

### Checking Subscription State at Launch
```swift
// Source: Transaction.currentEntitlements — Apple's recommended entitlement check
for await result in Transaction.currentEntitlements {
    guard case .verified(let transaction) = result else { continue }
    guard transaction.revocationDate == nil else { continue }
    // transaction.expirationDate — use for trial days remaining calculation
    // transaction.offer?.paymentMode == .freeTrial — iOS 17.2+ trial detection
}
```

### Restore Purchases
```swift
// Source: AppStore.sync() — triggers re-delivery of all current entitlements
try? await AppStore.sync()
await refreshSubscriptionStatus()
```

### Checking Intro Offer Eligibility
```swift
// Source: Apple Developer Documentation — isEligibleForIntroOffer
guard let subscription = product.subscription else { return false }
let eligible = await subscription.isEligibleForIntroOffer
```

### App Group Boolean Write (for Extensions)
```swift
// Source: Existing AppGroup.swift pattern (sessionIsActive precedent)
AppGroup.defaults.set(isSubscribed, forKey: AppGroup.Keys.isSubscribed)
```

### Trial Days Remaining Calculation
```swift
// Source: Calendar.dateComponents — standard Foundation pattern
let days = Calendar.current.dateComponents(
    [.day],
    from: Date(),
    to: trialExpirationDate
).day ?? 0
```

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| SKPaymentQueue + delegate callbacks | `product.purchase()` async/await | StoreKit 2 / iOS 15 | Eliminates delegate pattern boilerplate |
| Server-side receipt validation | Client-side JWS verification via `VerificationResult` | StoreKit 2 / iOS 15 | No server needed for 2-SKU app |
| SKProduct, SKPayment | `Product`, `Transaction` types | StoreKit 2 / iOS 15 | Typed, Swift-native APIs |
| SubscriptionStoreView (iOS 17) | Custom PaywallView (this phase) | — | Brand control; project decision to go fully custom |
| `transaction.offerType` (older pattern) | `transaction.offer?.paymentMode` (iOS 17.2+) | iOS 17.2 | More expressive, includes payment mode directly on offer |
| Hardcoded "free trial" detection logic | `isEligibleForIntroOffer` | StoreKit 2 / iOS 15 | Apple tracks per-group eligibility automatically |

**Deprecated/outdated:**
- `SKPaymentQueue.default().add()`: StoreKit 1 pattern — never use in this project
- `SKPaymentTransactionObserver`: StoreKit 1 delegate — never use
- Server-side App Store receipt validation API (the `/verifyReceipt` endpoint): Deprecated June 2021; use `Transaction` JWS directly
- `AppStore.requestReview()` inside purchase flows: Guideline violation — don't trigger review from paywall

---

## Open Questions

1. **Product IDs — App Store Connect setup status**
   - What we know: Product IDs should follow the existing bundle ID pattern: `com.takeyourtithe.tithe.subscription.monthly` and `com.takeyourtithe.tithe.subscription.annual`
   - What's unclear: Whether the App Store Connect subscription group has been created yet. A local `.storekit` configuration file is required for development regardless.
   - Recommendation: Create the local StoreKit config file as the first task of the phase. App Store Connect setup is a parallel track (required before TestFlight, not before local dev).

2. **Sandbox testing for trial expiry — day 11-14 notification testing**
   - What we know: Sandbox compresses subscription periods (1 month = ~5 minutes). Xcode's StoreKit config file allows manual transaction manipulation via Manage Transactions tool.
   - What's unclear: The exact subscription renewal rate for a 14-day trial in the Xcode config file. The config file lets you set "Subscription Renewal Rate" to compress periods.
   - Recommendation: In the `.storekit` config, set the 14-day trial to a short test interval (e.g., 3 minutes). For notification testing, test the scheduling logic via unit test rather than waiting for real time.

3. **`trialExpired` state on first install (never purchased)**
   - What we know: A brand new user has no transaction history. `Transaction.currentEntitlements` returns empty. `trialStartDate` App Group key is nil.
   - What's unclear: Nothing — this is well-defined: if no `trialStartDate`, show the standard paywall (not the "expired" variant).
   - Recommendation: Two PaywallView modes: `.newUser` (show trial offer, normal CTA) and `.expired` (show "Your trial has ended", same CTA, "View my history" link visible).

---

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | XCTest (built into Xcode) + StoreKitTest |
| Config file | `Tithe.storekit` (Wave 0 creation) |
| Quick run command | `xcodebuild test -scheme Tithe -only-testing TitheTests/SubscriptionServiceTests` |
| Full suite command | `xcodebuild test -scheme Tithe` |

### Phase Requirements → Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| PAY-01 | Products load from StoreKit config; purchase completes and sets isSubscribed | Unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SubscriptionServiceTests/testPurchaseMonthly` | Wave 0 |
| PAY-01 | Transaction.updates listener updates isSubscribed on renewal | Unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SubscriptionServiceTests/testTransactionUpdatesListener` | Wave 0 |
| PAY-02 | Annual plan card renders "Recommended" badge and "4 months free" | UI / Manual | Manual — visual layout test | Manual |
| PAY-03 | Post-trial routing: trialExpired && !subscribed → PaywallView | Unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SubscriptionServiceTests/testTrialExpiredRouting` | Wave 0 |
| PAY-03 | App Group isSubscribed boolean written after purchase | Unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SubscriptionServiceTests/testAppGroupWrite` | Wave 0 |
| PAY-04 | Upsell notifications scheduled correctly on trial start | Unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/NotificationServiceTests/testUpsellNotificationsScheduled` | Wave 0 |
| PAY-04 | Stat projection math: daily rate × target months | Unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/TrialStatsTests/testProjectedStats` | Wave 0 |

### Sampling Rate
- **Per task commit:** `xcodebuild test -scheme Tithe -only-testing TitheTests/SubscriptionServiceTests`
- **Per wave merge:** `xcodebuild test -scheme Tithe`
- **Phase gate:** Full suite green before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] `TitheTests/SubscriptionServiceTests.swift` — covers PAY-01, PAY-03, PAY-03 App Group write
- [ ] `TitheTests/NotificationServiceTests.swift` — extends existing; covers PAY-04 upsell scheduling
- [ ] `TitheTests/TrialStatsTests.swift` — covers PAY-04 stat projection math
- [ ] `Tithe.storekit` configuration file — required for all SubscriptionService tests; defines monthly + annual products with 14-day free trial introductory offer

---

## Sources

### Primary (HIGH confidence)
- [Apple Developer Documentation — Transaction.currentEntitlements](https://developer.apple.com/documentation/storekit/transaction/currententitlements) — subscription status check pattern
- [Apple Developer Documentation — Implementing Introductory Offers](https://developer.apple.com/documentation/storekit/implementing-introductory-offers-in-your-app) — free trial setup
- [Apple Developer Documentation — Setting up StoreKit Testing in Xcode](https://developer.apple.com/documentation/xcode/setting-up-storekit-testing-in-xcode) — local test config
- [Apple Developer Documentation — Product.SubscriptionInfo.Status](https://developer.apple.com/documentation/storekit/product/subscriptioninfo/status-swift.struct) — renewal state
- [Apple Developer Documentation — freeTrial PaymentMode](https://developer.apple.com/documentation/storekit/product/subscriptionoffer/paymentmode-swift.struct/freetrial)
- [Apple Developer Documentation — App Store Connect: Set up introductory offers](https://developer.apple.com/help/app-store-connect/manage-subscriptions/set-up-introductory-offers-for-auto-renewable-subscriptions/) — sandbox/trial setup
- [Apple Developer Documentation — App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) — restore purchases requirement

### Secondary (MEDIUM confidence)
- [Tanaschita — Free Trial Period for StoreKit 2](https://tanaschita.com/20231113-subscriptions-introductory-offers/) — verified against Apple docs: `isEligibleForIntroOffer` pattern
- [Aisultan Askarov / Medium — StoreKit2 + App Group](https://medium.com/@aisultanios/implement-inn-app-subscriptions-using-swift-and-storekit2-serverless-and-share-active-purchases-7d50f9ecdc09) — verified App Group boolean write pattern
- [WWDC25 — What's New in StoreKit and In-App Purchase](https://developer.apple.com/videos/play/wwdc2025/241/) — WWDC 2025 StoreKit updates context
- [WWDC23 — What's New in StoreKit 2 and StoreKit Testing in Xcode](https://developer.apple.com/videos/play/wwdc2023/10140/) — StoreKit config testing

### Tertiary (LOW confidence)
- [DEV Community — StoreKit 2 WWDC 2025 upgrade summary](https://dev.to/arshtechpro/wwdc-2025-whats-new-in-storekit-and-in-app-purchase-31if) — community summary of WWDC25; flagged for validation against official session content

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — StoreKit 2 is the mandated framework; all APIs verified against official docs
- Architecture: HIGH — patterns derived from Apple official documentation and verified against existing project code (TitheApp.swift injection pattern, AppGroup.swift key conventions, NotificationService.swift scheduling patterns)
- Pitfalls: HIGH — restore purchases requirement from App Review Guidelines (official source); transaction.finish() requirement from Apple docs; other pitfalls cross-verified across multiple sources

**Research date:** 2026-04-02
**Valid until:** 2026-07-02 (StoreKit 2 API is stable; WWDC25 introduced new JWS auth for promotional offers — not used in this phase)
