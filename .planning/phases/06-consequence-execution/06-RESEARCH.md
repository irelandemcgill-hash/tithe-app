# Phase 6: Consequence Execution - Research

**Researched:** 2026-03-25
**Domain:** SwiftUI consequence dispatch, Plaid sandbox transfer, Every.org WebView, HealthKit polling, CoreData/UserDefaults consequence recording
**Confidence:** HIGH (primary research from reading actual codebase + verified iOS/HealthKit patterns)

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**Savings Flow (.future)**
- Auto-transfer on Gate 2 confirmation — no additional tap after hold-to-confirm
- Plaid sandbox for v1 — Claude decides simulation level
- Bank linking required before selecting savings method — no "owed" state for missing bank
- Preset sessions carry their own tithe amount; quick-start sessions set amount at setup time
- Success: branded confirmation card showing amount transferred, auto-dismiss to Dashboard after 3-4 seconds

**Charity Flow (.cause)**
- In-app WebView (SFSafariViewController) for Every.org donation
- Charity chosen during onboarding — curated list + "Search more" via Every.org
- Auto-close WebView on Every.org callback + branded confirmation card
- Incomplete donations (user closes without completing) recorded as "owed/pending" in ledger
- 100% pass-through — Tithe takes no fee or markup

**Fitness Consequence (.wellbeing) — FUNDAMENTALLY DIFFERENT MODEL**
- Shields CANNOT be removed by paying — physical activity IS the consequence
- No "Take My Tithe" button for fitness users — shield shows progress toward goal
- All 4 HealthKit metrics available: steps, active calories, exercise minutes, specific workout
- No wearable detected → steps only (iPhone pedometer)
- Goal set during onboarding (same pattern as dollar amounts)
- Shield stays until EITHER the fitness goal is met (HealthKit confirms) OR original session timer expires naturally
- Example: 9am-5pm session, 3pm early exit attempt blocked — walk or wait until 5pm

**Consequence Recording**
- Record every triggered consequence: date/time, type (savings/charity/fitness), amount or goal, outcome (completed/pending/missed/owed)
- Storage mechanism and sync strategy at Claude's discretion

### Claude's Discretion
- Savings: failure handling (queue+retry vs mark as owed), safety cap, account detail display
- Charity: charity change path (Settings), amount logic
- Fitness: HealthKit polling frequency, fitness goal UI on shield, confirmation UI
- Consequence recording: storage mechanism (UserDefaults vs CoreData), sync strategy (local-only vs Firebase)

### Deferred Ideas (OUT OF SCOPE)
- Consequence escalation (amount increases with consecutive early exits) — CONS-V2-02
- Plaid production transfers (Auth + Transfer products) — CONS-V2-01
- Consequence history ledger VIEW — Phase 7 (CONS-06)
- Cloud sync for consequence records — evaluate for v2
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| CONS-01 | Early exit triggers savings redirect flow (Plaid transfer initiation, sandbox for v1) | BankConnectionService + PlaidConfiguration already handle link/token. Need new `initiateTransfer()` Cloud Function + `SavingsConsequenceService` that wraps it in sandbox mode. |
| CONS-02 | Early exit triggers charity redirect flow (Every.org donation via Safari) | DonationService + SafariView already exist. Need wiring from `confirmEarlyExit()` dispatch → present SFSafariViewController → handle `tithe://donation-complete` callback. |
| CONS-03 | Early exit triggers fitness redirect flow (HealthKit goal prompt) | HealthKitService exists but lacks step count + exercise minutes queries. Need polling loop, fitness shield variant, and session-timer-expiry auto-clear path. |
| CONS-04 | Consequence type matches user's selected tithe method from onboarding | `OnboardingState.selectedMethod` (TitheMethod enum) already persisted in App Group. Dispatch in `confirmEarlyExit()` reads this property. |
| CONS-05 | Every triggered consequence is recorded with date, type, amount, and outcome | New `ConsequenceRecord` model + `ConsequenceStore` (UserDefaults/App Group, JSON array). |
</phase_requirements>

---

## Summary

Phase 6 wires `SessionService.confirmEarlyExit()` to three distinct consequence flows and introduces a lightweight consequence ledger (storage only — no UI, that's Phase 7). The codebase already has the raw infrastructure for all three flows: `DonationService`, `HealthKitService`, `BankConnectionService`, and `SafariView` are functional shells. The primary work is dispatch logic, a new `ConsequenceService` orchestrator, extending HealthKitService for missing metrics, and building a fitness-specific shield variant.

The fitness path is architecturally the most complex: it breaks the "consequence resolves immediately" assumption. Instead of transitioning to a confirmation screen, Gate 2 confirms the consequence but the shield stays up and HealthKit is polled until the goal is met OR the session timer expires. This requires a new `SessionPhase` state (`.fitnessConsequenceActive`) and a polling loop separate from the main session timer.

For consequence recording, UserDefaults (App Group, JSON array) is the right choice for v1. CoreData is overkill — it has documented bug surface with extension targets on iOS 17-26, and the ledger is append-only with no complex querying requirements until Phase 7.

**Primary recommendation:** Build a `ConsequenceService` that owns all dispatch + recording. `SessionService.confirmEarlyExit()` calls `consequenceService.trigger(method:amount:goal:)` and transitions to the appropriate phase. Keep extensions (`ShieldConfigExtension`, `ShieldActionExtension`) clean — no consequence logic there.

---

## Standard Stack

### Core
| Library / Framework | Version | Purpose | Why Standard |
|---------------------|---------|---------|--------------|
| HealthKit | iOS 16+ | Steps, active calories, exercise minutes, workout type queries | Only Apple-provided fitness data API |
| SFSafariViewController (SafariServices) | iOS 15+ | In-app browser for Every.org donation | Already used — SafariView wrapper exists |
| Firebase Cloud Functions (Node.js) | v2 (onRequest) | Plaid sandbox transfer initiation endpoint | Already deployed for link/token exchange |
| UserDefaults (App Group) | — | Consequence record persistence | Established pattern throughout project; CoreData excluded (extension bugs) |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| CMPedometer | iOS 15+ | Live step count when no HealthKit wearable | Fallback for no-wearable detection |
| Combine (Timer.publish) | — | HealthKit polling loop | Same pattern as session timer |
| HKObserverQuery | iOS 15+ | Reactive HealthKit update notifications | More battery-efficient than timer polling for real device |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| UserDefaults JSON array | CoreData | CoreData is queried and durable but has documented race conditions with App Group in extensions; overkill for append-only ledger |
| SFSafariViewController | WKWebView | SFSafariViewController is safer (runs in separate process, cookies not shared with app), matches Every.org integration already designed |
| Timer.publish polling | HKObserverQuery | HKObserverQuery is more battery-efficient on device; Timer.publish easier to test with mock clocks |

---

## Architecture Patterns

### Recommended Project Structure

New files this phase:

```
Tithe/Services/
├── ConsequenceService.swift      # Orchestrator — dispatch + record
├── SavingsConsequenceService.swift  # Plaid sandbox transfer initiation
└── FitnessConsequenceService.swift  # HealthKit polling, goal tracking

Tithe/Models/
└── ConsequenceRecord.swift       # ConsequenceRecord + ConsequenceStore

Tithe/Views/
├── ConsequenceConfirmationView.swift  # Branded card (savings + charity)
└── FitnessConsequenceShieldView.swift # NOT a real shield — shown in main app during fitness consequence

ShieldConfigExtension/
└── ShieldConfigurationProvider.swift  # Add fitness-variant configuration (no secondary button)

backend/functions/index.js        # Add initiateTransfer Cloud Function
```

### Pattern 1: Consequence Dispatch from SessionService

**What:** `confirmEarlyExit()` becomes the single dispatch point. It calls `ConsequenceService.trigger()` after recording the session and clearing shields.

**When to use:** Always on Gate 2 hold-to-confirm completion.

**Current state:** `confirmEarlyExit()` records session + transitions to `.earlyExit`. It does NOT yet dispatch consequences.

**Required change:**

```swift
// SessionService.confirmEarlyExit() — add after store.record(session):
let method = onboardingState.selectedMethod   // inject via init or pass as param
await consequenceService.trigger(
    method: method,
    titheMAmount: onboardingState.titheAmount,
    fitnessGoal: onboardingState.activeGoal,   // new computed property
    sessionScheduledEnd: scheduledEnd
)
```

**Injection pattern** — `SessionService` already accepts protocol-typed dependencies in its initializer. Add `ConsequenceServiceProtocol` the same way.

### Pattern 2: Fitness Consequence — New SessionPhase State

**What:** Fitness consequence does not resolve immediately. The session enters `.fitnessConsequenceActive(scheduledEnd:)` rather than `.earlyExit`. Shields stay applied. HealthKit is polled until goal met OR `scheduledEnd` passes.

**When to use:** ONLY when `selectedMethod == .wellbeing`.

**New phase additions to SessionPhase.swift:**

```swift
/// Fitness consequence is active — shields blocking apps while user works toward goal.
/// Terminal when goal is met OR scheduledEnd passes.
case fitnessConsequenceActive(scheduledEnd: Date)

/// Fitness goal met — shields cleared, consequence recorded as .completed.
case fitnessConsequenceCompleted

/// Session timer expired during fitness consequence — shields cleared, consequence recorded as .expired.
case fitnessConsequenceExpired
```

### Pattern 3: ConsequenceRecord Model

**What:** Append-only record persisted in App Group UserDefaults as JSON array.

```swift
struct ConsequenceRecord: Codable, Identifiable {
    let id: UUID
    let triggeredAt: Date
    let method: TitheMethod          // .future | .cause | .wellbeing
    let amountOrGoal: Double         // dollar amount OR step/calorie/minute count
    let goalType: FitnessGoalType?   // nil for savings/charity
    let outcome: ConsequenceOutcome
}

enum ConsequenceOutcome: String, Codable {
    case completed   // transfer confirmed / donation complete / fitness goal met
    case owed        // charity: user closed browser; savings: transfer pending/failed
    case expired     // fitness: session timer expired before goal met
    case pending     // savings: initiated but not yet confirmed
}

enum FitnessGoalType: String, Codable {
    case steps
    case activeCalories
    case exerciseMinutes
    case specificWorkout
}
```

**ConsequenceStore** — mirrors SessionStore pattern:

```swift
struct ConsequenceStore {
    static let key = "tithe.consequence.records"

    func append(_ record: ConsequenceRecord) { ... }  // load → append → save
    func loadAll() -> [ConsequenceRecord] { ... }
    func clear() { ... }
}
```

### Pattern 4: HealthKit Polling for Fitness Consequence

**What:** Poll HealthKit every 30 seconds to check if goal is met. Stop when goal is met OR scheduledEnd passes.

**Battery note:** 30-second polling is acceptable for a session that is actively in progress. HKObserverQuery is the production-ideal alternative but harder to test.

```swift
// FitnessConsequenceService.swift
func startGoalPolling(goal: FitnessGoal, scheduledEnd: Date) {
    pollingCancellable = Timer.publish(every: 30, on: .main, in: .common)
        .autoconnect()
        .sink { [weak self] _ in
            guard let self else { return }
            if Date() >= scheduledEnd {
                self.handleGoalExpired()
                return
            }
            Task { await self.checkGoalMet(goal: goal) }
        }
}
```

### Pattern 5: Plaid Sandbox Transfer (v1)

**What:** The backend already has `exchangePublicToken` storing `access_token` in Firestore. For v1 sandbox, add a new `initiateTransfer` Cloud Function that calls Plaid's sandbox transfer API using the stored access_token.

**Key constraint:** `access_token` NEVER leaves the server. The iOS app sends only `userId + amount`.

**Backend endpoint to add:**

```javascript
// backend/functions/index.js — new export
exports.initiateTransfer = onRequest(
  { cors: true, region: "us-central1", invoker: "public" },
  async (req, res) => {
    const { userId, amount } = req.body;
    // 1. Load access_token from Firestore users/{userId}/plaidItems
    // 2. Call plaidClient.transferCreate() in sandbox
    // 3. Return { success: true, transferId: "..." }
    // 4. On failure: return { success: false, error: "..." }
  }
);
```

**iOS-side:** `SavingsConsequenceService` posts to this endpoint. Mock mode skips the network call and immediately returns success (sandbox simulation at iOS level). Live mode hits the real Cloud Function.

**Note:** `LinkedAccount.publicToken` in the local store is the LINK-phase public token (already exchanged server-side). The server already has the `access_token`. The iOS app has no access_token and needs none.

### Pattern 6: Fitness Shield Variant (ShieldConfigExtension)

**What:** When `selectedMethod == .wellbeing`, the shield must NOT show "Take My Tithe" (secondary button). Instead it should show current fitness progress.

**Problem:** `ShieldConfigurationProvider` runs in an extension. It can only read App Group UserDefaults — no live HealthKit queries.

**Solution:** Main app writes current fitness progress to App Group every 30 seconds (same polling interval). Extension reads it.

```swift
// App Group keys to add:
static let fitnessGoalCurrent = "tithe.fitness.currentProgress"   // Double
static let fitnessGoalTarget  = "tithe.fitness.targetGoal"        // Double
static let fitnessGoalType    = "tithe.fitness.goalType"          // String (FitnessGoalType rawValue)
static let titheMMethod       = "tithe.session.titheMMethod"      // String (TitheMethod rawValue)
```

`ShieldConfigurationProvider` reads `titheMMethod`. If `.wellbeing`, it omits the secondary button and shows progress text instead of "Take My Tithe".

**CRITICAL:** The fitness shield does NOT have a secondary button. `ShieldActionExtension.handleAction()` should NEVER receive `.secondaryButtonPressed` for fitness sessions — but add a guard just in case, reading `titheMMethod` from App Group.

### Anti-Patterns to Avoid

- **Don't run HealthKit queries in extensions.** Extensions have 5MB Jetsam limits and no background execution time. All HealthKit polling runs in the main app only.
- **Don't dispatch consequence from ShieldActionExtension.** The extension only writes `earlyExitRequested` flag. All consequence logic lives in the main app's `ConsequenceService`.
- **Don't use CoreData for consequence records.** Documented SwiftData/CoreData extension race conditions on iOS 17-26. UserDefaults + JSON array is the established project pattern.
- **Don't present SFSafariViewController from the extension.** Safari must be opened from the main app after Gate 2 confirmation.
- **Don't assume `selectedMethod` is non-nil in consequence dispatch.** Guard at call site — if nil, record as `.owed` and return to idle.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| In-app browser for Every.org | Custom WKWebView with JS injection | SFSafariViewController (SafariView.swift already exists) | Separate process, cookie isolation, no custom session handling |
| Plaid transfer API calls | Direct iOS→Plaid API | Firebase Cloud Function (server holds access_token) | Plaid access_token must never reach the client — this is a Plaid requirement |
| Fitness step counting | CMPedometer custom loop | HKStatisticsQuery for `.stepCount` (same pattern as `.activeEnergyBurned` already in HealthKitService) | HealthKit handles sensor fusion across iPhone + wearable automatically |
| Consequence persistence | Custom file-based JSON store | UserDefaults (App Group) with JSON encoder — established pattern in this codebase | SessionStore, DonationStore, OnboardingStore all use this exact pattern |
| HealthKit wearable detection | Custom device enumeration | `HKHealthStore.authorizationStatus(for: HKObjectType)` — if `.notDetermined` for `.heartRate`, treat as no wearable | HealthKit returns authorization state which reflects device capabilities |

---

## Common Pitfalls

### Pitfall 1: Fitness shield secondary button still fires for .wellbeing sessions
**What goes wrong:** `ShieldActionExtension` writes `earlyExitRequested` for ALL secondary button presses. If a fitness user somehow taps a secondary button, the main app would try to trigger a savings/charity consequence instead of ignoring it.
**Why it happens:** `ShieldConfigurationProvider` currently sets `secondaryButtonLabel` unconditionally. Fitness shield must omit it.
**How to avoid:** Read `titheMMethod` from App Group in `ShieldConfigurationProvider.makeShieldConfiguration()`. If `.wellbeing`, pass `nil` for `secondaryButtonLabel`. Add a guard in `ShieldActionExtension.handleAction()` to no-op on secondary if method is `.wellbeing`.
**Warning signs:** Test by triggering a fitness consequence — the shield should show no "Take My Tithe" button.

### Pitfall 2: HealthKit authorization not requested before fitness consequence
**What goes wrong:** HealthKitService is instantiated in TitheApp but `.requestAuthorization()` is only called from onboarding. If the user skips the wellbeing onboarding path, authorization is never requested. First fitness consequence attempt fails silently.
**Why it happens:** `requestAuthorization()` requires user interaction — can't be called silently during consequence dispatch.
**How to avoid:** During onboarding `Screen5_MethodSetup` for `.wellbeing`, call `healthKitService.requestAuthorization()`. At consequence dispatch time, check `healthKitService.isAuthorized` — if false, present an authorization prompt BEFORE starting the fitness consequence.
**Warning signs:** `HealthKitService.isAuthorized == false` when fitness consequence starts.

### Pitfall 3: Donation state desync after app backgrounding during SFSafariViewController
**What goes wrong:** User opens Every.org in Safari, backgrounds the app, returns. `donationService.donationState` may still be `.donating` but the consequence confirmation view is not visible. The deep link callback `tithe://donation-complete` may arrive late.
**Why it happens:** SFSafariViewController does not pause when app backgrounds. The deep link fires via `onOpenURL` in TitheApp, but if the consequence confirmation view was dismissed by a scene phase change, the callback is orphaned.
**How to avoid:** Keep `donationState` in `DonationService` as source of truth. The consequence confirmation view should observe `donationService.donationState` and present reactively (not via a one-shot trigger). On app foreground (`scenePhase == .active`), check `donationState` — if still `.donating`, re-present the pending view.
**Warning signs:** `donationState` is `.donating` after returning from background.

### Pitfall 4: Plaid transfer initiated but access_token not yet in Firestore
**What goes wrong:** User links bank (BankConnectionService.handleSuccess), the main app writes the LinkedAccount locally. `exchangePublicToken` is called server-side asynchronously. If the user exits a focus session very quickly after linking, `initiateTransfer` is called before `exchangePublicToken` completes — Firestore lookup finds no access_token.
**Why it happens:** Token exchange is fire-and-forget (`Task { await exchangePublicToken(...) }` in BankConnectionService, line 83).
**How to avoid:** In mock mode (sandbox v1), this is a non-issue — the mock bypasses the server entirely. In live mode (v2), `initiateTransfer` should return a clear `"accessTokenNotFound"` error that the iOS app handles by recording consequence as `.owed` and displaying a retry message.
**Warning signs:** `initiateTransfer` returns 404/500 immediately after fresh bank link.

### Pitfall 5: Fitness consequence not cleared when session timer expires naturally
**What goes wrong:** User starts fitness consequence (shields up, goal not met). Session's original `scheduledEnd` passes. The `DeviceActivityMonitorExtension.intervalDidEnd` fires and clears shields — but the main app's fitness polling loop is still running, and the `ConsequenceRecord` is never written with `.expired` outcome.
**Why it happens:** `intervalDidEnd` in the extension only clears `sessionIsActive`. It doesn't signal "fitness consequence resolved via timer expiry".
**How to avoid:** The fitness polling loop checks `Date() >= scheduledEnd` on each tick (Pattern 4 above). When it fires `handleGoalExpired()`, it writes the `.expired` ConsequenceRecord and transitions to `.fitnessConsequenceExpired`. The `DeviceActivityMonitorExtension.intervalDidEnd` remains ignorant of fitness state — the main app polling loop is authoritative for fitness consequence resolution.
**Warning signs:** Consequence ledger has no record for a fitness session where the timer ran out.

### Pitfall 6: ConsequenceService not injected to SessionService in TitheApp
**What goes wrong:** `SessionService` needs `ConsequenceService` to dispatch consequences, but TitheApp.swift constructs `SessionService()` with default dependencies. `ConsequenceService` depends on `OnboardingState` (for method + amount) and `HealthKitService`.
**Why it happens:** Service dependency graph has a new node.
**How to avoid:** Add `ConsequenceService` to `TitheApp`'s `@StateObject` set. Pass it into `SessionService`'s initializer via protocol injection (same pattern as `SessionStoreProtocol`). Inject it into views that need to observe consequence state via `.environmentObject`.

---

## Code Examples

Verified patterns from existing codebase:

### HealthKit Step Count Query (extend HealthKitService)

```swift
// Source: mirrors fetchActiveCaloriesToday() pattern in HealthKitService.swift
// Add readTypes entry: HKQuantityType.quantityType(forIdentifier: .stepCount)!
func fetchStepsToday() async -> Double {
    let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
    let now = Date()
    let startOfDay = Calendar.current.startOfDay(for: now)
    let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)

    return await withCheckedContinuation { continuation in
        let query = HKStatisticsQuery(
            quantityType: stepType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) { _, statistics, _ in
            let total = statistics?.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0
            continuation.resume(returning: total)
        }
        healthStore.execute(query)
    }
}
```

### HealthKit Exercise Minutes Query

```swift
// Source: mirrors fetchActiveCaloriesToday() — uses .appleExerciseTime
// Add readTypes entry: HKQuantityType.quantityType(forIdentifier: .appleExerciseTime)!
func fetchExerciseMinutesToday() async -> Double {
    let exerciseType = HKQuantityType.quantityType(forIdentifier: .appleExerciseTime)!
    let now = Date()
    let startOfDay = Calendar.current.startOfDay(for: now)
    let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)

    return await withCheckedContinuation { continuation in
        let query = HKStatisticsQuery(
            quantityType: exerciseType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) { _, statistics, _ in
            let total = statistics?.sumQuantity()?.doubleValue(for: HKUnit.minute()) ?? 0
            continuation.resume(returning: total)
        }
        healthStore.execute(query)
    }
}
```

### ConsequenceStore Append Pattern

```swift
// Source: mirrors SessionStore.record() pattern
struct ConsequenceStore {
    private let key = "tithe.consequence.records"

    func append(_ record: ConsequenceRecord) {
        var records = loadAll()
        records.append(record)
        guard let data = try? JSONEncoder().encode(records) else { return }
        AppGroup.defaults.set(data, forKey: key)
    }

    func loadAll() -> [ConsequenceRecord] {
        guard let data = AppGroup.defaults.data(forKey: key),
              let records = try? JSONDecoder().decode([ConsequenceRecord].self, from: data)
        else { return [] }
        return records
    }
}
```

### Fitness-Aware ShieldConfigurationProvider

```swift
// Source: ShieldConfigurationProvider.swift pattern — add method check
private func makeShieldConfiguration() -> ShieldConfiguration {
    let isFitness = UserDefaults(suiteName: suiteName)?
        .string(forKey: "tithe.session.titheMMethod") == "Your Wellbeing"

    let subtitle: String
    let secondaryLabel: ShieldConfiguration.Label?

    if isFitness {
        let current = UserDefaults(suiteName: suiteName)?.double(forKey: "tithe.fitness.currentProgress") ?? 0
        let target = UserDefaults(suiteName: suiteName)?.double(forKey: "tithe.fitness.targetGoal") ?? 0
        subtitle = "\(Int(current)) / \(Int(target)) steps toward your goal"
        secondaryLabel = nil  // No "Take My Tithe" for fitness
    } else {
        subtitle = activeQuote
        secondaryLabel = ShieldConfiguration.Label(text: "Take My Tithe", color: Self.creamDim)
    }

    return ShieldConfiguration(
        backgroundBlurStyle: .systemUltraThinMaterialDark,
        backgroundColor: Self.courtGreen,
        icon: UIImage(named: "TitheLogo"),
        title: ShieldConfiguration.Label(text: "Stay Focused", color: Self.cream),
        subtitle: ShieldConfiguration.Label(text: subtitle, color: Self.creamFaded),
        primaryButtonLabel: ShieldConfiguration.Label(text: "Stay Focused", color: Self.courtGreen),
        primaryButtonBackgroundColor: Self.cream,
        secondaryButtonLabel: secondaryLabel
    )
}
```

### Consequence Dispatch Skeleton

```swift
// ConsequenceService.swift — @MainActor class
func trigger(method: TitheMethod?, titheAmount: Double, fitnessGoal: FitnessGoal?, sessionScheduledEnd: Date) async {
    guard let method else {
        // No method configured — record as .owed and return
        let record = ConsequenceRecord(id: UUID(), triggeredAt: Date(), method: .future,
                                       amountOrGoal: titheAmount, goalType: nil, outcome: .owed)
        ConsequenceStore().append(record)
        return
    }

    switch method {
    case .future:
        await triggerSavings(amount: titheAmount)
    case .cause:
        await triggerCharity(amount: titheAmount)
    case .wellbeing:
        triggerFitness(goal: fitnessGoal, scheduledEnd: sessionScheduledEnd)
    }
}
```

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Plaid transfer from iOS client | Server-side transfer via Cloud Function (access_token never on device) | Plaid policy (always) | iOS app sends userId+amount only; backend holds credentials |
| WKWebView for external donation flows | SFSafariViewController | iOS 9+ | Runs in separate process; Tithe app cannot observe Safari navigation |
| HealthKit synchronous queries | HKStatisticsQuery with async/await continuation wrapping | Swift 5.5+ | Clean async/await pattern; no callbacks in view layer |
| CoreData for local records | UserDefaults + JSONEncoder | Phase 1 decision (extension safety) | Consistent with all other persistence in this project |

**Deprecated/outdated:**
- SwiftData: Excluded. Documented production bugs with App Group in extension targets on iOS 17-26 (recorded in project STATE.md decision log).
- Plaid iOS SDK transfer product: Not available in sandbox on iOS SDK directly — must route through backend Cloud Functions.

---

## Open Questions

1. **Does `initiateTransfer` Cloud Function need a new Plaid product enabled?**
   - What we know: Current backend uses `products: ["auth"]` in `createLinkToken`. Plaid "Transfer" is a separate product that may require a separate Plaid application tier.
   - What's unclear: Whether sandbox `transfer_create` works with an `auth`-only link token.
   - Recommendation: For v1 sandbox, the iOS mock mode bypasses this entirely. The backend `initiateTransfer` function can be written but only called in live mode (v2). Use mock mode in DEBUG to avoid blocking implementation on Plaid product approval.

2. **Does `hasFulfilledTithe(targetCalories:)` in HealthKitService need generalization for all 4 fitness metrics?**
   - What we know: Current method only checks calories. The phase requires steps, calories, exercise minutes, and specific workout.
   - What's unclear: Whether `hasCompletedWorkoutToday()` already covers "specific workout" or needs workout type filtering.
   - Recommendation: Add `hasFulfilledFitnessGoal(_ goal: FitnessGoal) -> Bool` computed from a `FitnessGoal` struct that encapsulates metric type + target. The existing calorie and workout methods become internal helpers.

3. **What does "no wearable detected" mean technically?**
   - What we know: CONTEXT.md says "if no wearable detected → steps only (iPhone pedometer)". HealthKit returns data from all connected sources (iPhone + Apple Watch).
   - What's unclear: Whether "no wearable" means Apple Watch not paired, or the user hasn't authorized `.heartRate` (a Watch-only metric).
   - Recommendation: Use `HKHealthStore().authorizationStatus(for: HKObjectType.quantityType(forIdentifier: .heartRate)!)`. If `.notDetermined` or `.sharingDenied`, fall back to steps only. This is pragmatic — Heart Rate is Watch-only, so its authorization state is a reliable proxy.

---

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | XCTest (existing TitheTests target) |
| Config file | Xcode project (no separate config file) |
| Quick run command | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16' -testPlan TitheTests 2>&1 | tail -20` |
| Full suite command | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16' 2>&1 | tail -30` |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| CONS-01 | Savings: `ConsequenceService.trigger(.future, ...)` calls `SavingsConsequenceService.initiateTransfer()`; mock mode returns success without network | unit | `xcodebuild test -scheme Tithe ... -only-testing TitheTests/ConsequenceServiceTests` | ❌ Wave 0 |
| CONS-01 | Savings: ConsequenceRecord written with `.completed` on mock success | unit | same | ❌ Wave 0 |
| CONS-01 | Savings: ConsequenceRecord written with `.owed` on mock failure | unit | same | ❌ Wave 0 |
| CONS-02 | Charity: `ConsequenceService.trigger(.cause, ...)` sets `donationService.donationState == .donating` | unit | `xcodebuild test -scheme Tithe ... -only-testing TitheTests/ConsequenceServiceTests` | ❌ Wave 0 |
| CONS-02 | Charity: `handleDonationComplete()` writes ConsequenceRecord with `.completed` | unit | same | ❌ Wave 0 |
| CONS-02 | Charity: `handleDonationExit()` writes ConsequenceRecord with `.owed` | unit | same | ❌ Wave 0 |
| CONS-03 | Fitness: `trigger(.wellbeing, ...)` starts polling loop; goal-not-met → shields remain (state is `.fitnessConsequenceActive`) | unit | `xcodebuild test -scheme Tithe ... -only-testing TitheTests/FitnessConsequenceTests` | ❌ Wave 0 |
| CONS-03 | Fitness: mock HealthKit goal met → ConsequenceRecord `.completed`, phase → `.fitnessConsequenceCompleted` | unit | same | ❌ Wave 0 |
| CONS-03 | Fitness: scheduledEnd passed → ConsequenceRecord `.expired`, phase → `.fitnessConsequenceExpired` | unit | same | ❌ Wave 0 |
| CONS-04 | Dispatch uses `OnboardingState.selectedMethod` — `.future` routes to savings, `.cause` to charity, `.wellbeing` to fitness | unit | `xcodebuild test -scheme Tithe ... -only-testing TitheTests/ConsequenceServiceTests` | ❌ Wave 0 |
| CONS-05 | `ConsequenceStore.append()` persists record; `loadAll()` returns it | unit | `xcodebuild test -scheme Tithe ... -only-testing TitheTests/ConsequenceStoreTests` | ❌ Wave 0 |
| CONS-05 | Multiple records accumulate correctly | unit | same | ❌ Wave 0 |

### Sampling Rate
- **Per task commit:** `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing TitheTests/ConsequenceServiceTests -only-testing TitheTests/ConsequenceStoreTests 2>&1 | tail -20`
- **Per wave merge:** Full suite — all TitheTests
- **Phase gate:** Full suite green before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] `TitheTests/ConsequenceServiceTests.swift` — covers CONS-01, CONS-02, CONS-04
- [ ] `TitheTests/FitnessConsequenceTests.swift` — covers CONS-03 (mock HealthKit, mock timer)
- [ ] `TitheTests/ConsequenceStoreTests.swift` — covers CONS-05
- [ ] `TitheTests/HealthKitServiceTests.swift` — covers new step/exercise minute query methods (mock data path)

---

## Sources

### Primary (HIGH confidence)
- Direct codebase reading — `SessionService.swift`, `DonationService.swift`, `HealthKitService.swift`, `BankConnectionService.swift`, `PlaidConfiguration.swift`, `ShieldConfigurationProvider.swift`, `ShieldActionExtension.swift`, `TitheApp.swift`, `AppGroup.swift`, `OnboardingState.swift`, `backend/functions/index.js`
- `SessionPhase.swift`, `FocusSession.swift`, `LinkedAccount.swift`, `Charity.swift` — data model ground truth

### Secondary (MEDIUM confidence)
- Apple HealthKit documentation patterns — `HKStatisticsQuery` with `.cumulativeSum` and async/await continuation wrapping matches established Apple API patterns; `.appleExerciseTime` and `.stepCount` identifiers are stable HealthKit public API
- Plaid documentation — `transfer_create` sandbox endpoint requires `Auth` product enabled; access_token must remain server-side (documented Plaid requirement)

### Tertiary (LOW confidence — flag for validation)
- "No wearable detection via `.heartRate` authorization status" — pragmatic heuristic, not documented Apple guidance; validate on physical device

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — all libraries are either already used in the codebase or well-established Apple frameworks
- Architecture: HIGH — patterns derived directly from reading existing service implementations; no speculation required
- Pitfalls: HIGH for items 1/2/5/6 (derived from reading actual code); MEDIUM for items 3/4 (inferred from async patterns)
- Validation: HIGH — test framework and conventions match existing TitheTests

**Research date:** 2026-03-25
**Valid until:** 2026-04-25 (stable iOS/HealthKit/Plaid APIs; re-validate if Plaid SDK version changes)
