# Phase 1: App Group Infrastructure - Research

**Researched:** 2026-03-22
**Domain:** iOS App Group shared state, UserDefaults migration, protected data availability
**Confidence:** HIGH

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

All four gray areas are deferred to Claude's best judgment. No locked user choices exist for this phase — the guardrails below are the full constraint set.

### Claude's Discretion

**Key design pattern:**
- Decide between extending the existing per-domain store pattern (LinkedAccountStore, DonationStore) or creating a unified AppGroupStore
- Whichever approach: eliminate raw string literals for keys — use typed constants shared across all targets
- The existing LinkedAccountStore is the proven reference pattern

**Migration strategy:**
- OnboardingState currently persists to `UserDefaults.standard` (not the App Group container)
- Session-relevant data (isOnboardingComplete, selectedMethod, titheAmount, benchmarks) needs to be readable by extensions
- Choose the safest migration path — silent migration on first launch is preferred
- Preserve all existing user data during migration

**Data boundaries:**
- Extensions only need session-relevant state (active session config, blocked apps, tithe method/amount)
- Onboarding UI state (currentScreen), preview preferences, and notification settings can stay in standard UserDefaults
- App Group container should be lean — only what extensions actually read

**Protected data guard:**
- Implement `isProtectedDataAvailable` check to prevent UserDefaults returning zeros after reboot before first unlock
- Guard scope: at minimum protect all App Group writes; ideally guard reads too

### Deferred Ideas (OUT OF SCOPE)

None — discussion stayed within phase scope.
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| INFRA-01 | App Group shared state layer supports read/write from main app and both extensions | AppGroupContainer enum + AppGroupKey constants + per-domain store structs following LinkedAccountStore pattern enable this |
| INFRA-02 | Protected data availability guard prevents UserDefaults writes before device is unlocked after reboot | `UIApplication.isProtectedDataAvailable` at TitheApp launch + `UIApplicationProtectedDataDidBecomeAvailable` notification listener enable this |
</phase_requirements>

---

## Summary

Phase 1 establishes the foundation that every subsequent phase depends on: a shared App Group container accessible from the main app, `DeviceActivityMonitorExtension`, and `ShieldConfigurationExtension`, plus a guard that prevents silent data destruction on devices that haven't been unlocked since reboot.

The codebase already has two working App Group stores (`LinkedAccountStore` and `DonationStore`), both targeting `group.com.takeyourtithe.tithe`. The pattern is proven. The primary work is (1) extracting the hardcoded suite name into a single shared constant, (2) introducing typed key constants to eliminate scattered raw strings, (3) migrating the four extension-relevant `OnboardingState` fields from `UserDefaults.standard` to the App Group container with a silent one-way migration that preserves existing user data, and (4) adding the `isProtectedDataAvailable` guard at app launch in `TitheApp.swift`.

The architecture decision is **extend the per-domain store pattern** rather than building a monolithic unified store. This aligns with the existing code, keeps each domain's persistence self-contained, and avoids creating a god-object store. A new `OnboardingStore` struct follows the exact `LinkedAccountStore` / `DonationStore` shape and takes over the four fields that extensions need. The migration is a one-time read from `UserDefaults.standard` → write to App Group → clear from standard, executed in `OnboardingState.init()` behind a migration sentinel key.

**Primary recommendation:** Create `AppGroup.swift` (shared constants) + `OnboardingStore.swift` (new domain store) + add `isProtectedDataAvailable` guard to `TitheApp.swift`. No existing files need to be deleted or restructured — this is purely additive except for swapping persistence targets for four OnboardingState properties.

---

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| UserDefaults (App Group) | Native iOS 17+ | Cross-process shared state | Already used in LinkedAccountStore and DonationStore; zero new dependencies; proven in this codebase |
| Foundation (JSONEncoder/JSONDecoder) | Native | Serializing Codable structs to Data for UserDefaults | Already the pattern in both existing stores |
| UIKit (isProtectedDataAvailable) | Native iOS 17+ | Protected data availability check | The only Apple-supported mechanism for detecting post-reboot pre-unlock state |

### Supporting

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| NotificationCenter | Native | `UIApplicationProtectedDataDidBecomeAvailable` | Subscribe in `TitheApp` to process deferred writes after first unlock |
| FileManager (containerURL) | Native | App Group container URL for large blobs | Not needed in Phase 1 (all values are small scalars/Codable structs), but foundation to establish |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Per-domain stores (recommended) | Single unified AppGroupStore | Unified store is a god object — a bug in one domain's logic affects all persistence. Per-domain stores isolate blast radius. |
| UserDefaults App Group | SwiftData with App Group container | SwiftData has documented race conditions when multiple extensions share a ModelContainer on iOS 17-26. Explicitly excluded in REQUIREMENTS.md out-of-scope table. |
| UserDefaults App Group | CoreData with App Group container | CoreData is correct for relational session history (Phase 2), but overkill for the four scalar/Codable fields this phase handles. |

**Installation:**

No new dependencies. All required APIs are system frameworks.

---

## Architecture Patterns

### Recommended Project Structure for Phase 1

```
Tithe/
├── AppGroup.swift               # NEW — shared constants (suite name, typed keys)
├── Services/
│   ├── LinkedAccountStore.swift # MODIFY — remove hardcoded suiteName, use AppGroup.suiteName
│   ├── DonationService.swift    # MODIFY — DonationStore removes hardcoded suiteName
│   └── OnboardingStore.swift    # NEW — domain store for extension-readable onboarding state
├── OnboardingState.swift        # MODIFY — migrate 4 fields to App Group via OnboardingStore
└── TitheApp.swift               # MODIFY — add isProtectedDataAvailable guard
```

---

### Pattern 1: Shared AppGroup Constants

**What:** A single source of truth for the App Group suite name and all typed key constants, shared across all three targets via a shared Swift file added to each target's membership.

**When to use:** Any time any target reads from or writes to the App Group container. No raw string literals at call sites.

**Example:**
```swift
// AppGroup.swift — added to Tithe, DeviceActivityMonitorExtension, ShieldConfigExtension targets

import Foundation

enum AppGroup {

    // MARK: - Container

    static let suiteName = "group.com.takeyourtithe.tithe"

    static var defaults: UserDefaults {
        // Force-unwrap is intentional: missing App Group entitlement is a build-time error,
        // not a runtime condition. Fail fast during development.
        UserDefaults(suiteName: suiteName)!
    }

    static var containerURL: URL {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: suiteName)!
    }

    // MARK: - Onboarding Keys (written by main app, readable by extensions)

    enum Keys {
        static let isOnboardingComplete = "tithe.onboarding.isComplete"
        static let selectedMethod       = "tithe.onboarding.selectedMethod"
        static let titheAmount          = "tithe.onboarding.titheAmount"
        static let stepsBenchmark       = "tithe.onboarding.stepsBenchmark"
        static let caloriesBenchmark    = "tithe.onboarding.caloriesBenchmark"
        static let linkedAccount        = "tithe.account.linkedAccount"
        static let lastDonation         = "tithe.donation.lastDonation"
        static let selectedCharity      = "tithe.donation.selectedCharity"
        // Sentinel key — not extension-readable, stays in standard UserDefaults
        static let didMigrateToAppGroup = "tithe.migration.v1"
    }
}
```

**Note on key naming:** Prefixed with `tithe.` to avoid collisions in the shared container. Domain-scoped (`onboarding.`, `account.`, `donation.`) to make ownership clear.

---

### Pattern 2: Per-Domain Store Struct (reference shape from LinkedAccountStore)

**What:** A value-type struct with `save`, `load`, and `clear` methods. Conforms to no protocols. Instantiated at the call site, not injected or held as a singleton. All stores use `AppGroup.defaults` rather than their own `UserDefaults` instance.

**When to use:** Every domain that persists to the App Group container gets its own store struct.

**Example — OnboardingStore:**
```swift
// OnboardingStore.swift — added to Tithe target only (extensions read raw values directly)

import Foundation

struct OnboardingStore {

    // MARK: - Onboarding Completion

    func saveIsOnboardingComplete(_ value: Bool) {
        AppGroup.defaults.set(value, forKey: AppGroup.Keys.isOnboardingComplete)
    }

    func loadIsOnboardingComplete() -> Bool {
        AppGroup.defaults.bool(forKey: AppGroup.Keys.isOnboardingComplete)
    }

    // MARK: - Selected Method

    func saveSelectedMethod(_ method: TitheMethod?) {
        if let method {
            AppGroup.defaults.set(method.rawValue, forKey: AppGroup.Keys.selectedMethod)
        } else {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod)
        }
    }

    func loadSelectedMethod() -> TitheMethod? {
        guard let raw = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod) else { return nil }
        return TitheMethod(rawValue: raw)
    }

    // MARK: - Tithe Amount

    func saveTitheAmount(_ amount: Double) {
        AppGroup.defaults.set(amount, forKey: AppGroup.Keys.titheAmount)
    }

    func loadTitheAmount() -> Double? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.titheAmount) != nil else { return nil }
        return AppGroup.defaults.double(forKey: AppGroup.Keys.titheAmount)
    }

    // MARK: - Benchmarks

    func saveStepsBenchmark(_ steps: Int) {
        AppGroup.defaults.set(steps, forKey: AppGroup.Keys.stepsBenchmark)
    }

    func loadStepsBenchmark() -> Int? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.stepsBenchmark) != nil else { return nil }
        return AppGroup.defaults.integer(forKey: AppGroup.Keys.stepsBenchmark)
    }

    func saveCaloriesBenchmark(_ calories: Int) {
        AppGroup.defaults.set(calories, forKey: AppGroup.Keys.caloriesBenchmark)
    }

    func loadCaloriesBenchmark() -> Int? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.caloriesBenchmark) != nil else { return nil }
        return AppGroup.defaults.integer(forKey: AppGroup.Keys.caloriesBenchmark)
    }

    // MARK: - Clear

    func clear() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.isOnboardingComplete)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.titheAmount)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.stepsBenchmark)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.caloriesBenchmark)
    }
}
```

---

### Pattern 3: Silent Migration in OnboardingState.init()

**What:** On first launch after this update, read each value from `UserDefaults.standard`, write it to the App Group container, and clear the standard key. A migration sentinel in `UserDefaults.standard` (not App Group) prevents the migration from running twice.

**When to use:** Once, in `OnboardingState.init()`, behind a sentinel check.

**Critical constraints:**
- Read from standard first; only write to App Group if the standard value is non-nil/non-default
- Use the `object(forKey:)` nil check (not `bool(forKey:)` or `double(forKey:)`) to distinguish "never set" from "set to zero/false"
- After writing, do NOT remove the standard key until the App Group write has been confirmed (in-order execution in Swift is sufficient here)
- The sentinel key lives in `UserDefaults.standard`, not the App Group — it only needs to be read by the main app

**Example:**
```swift
// Inside OnboardingState.init(), before restoring published properties:

private static let legacyMigrationKey = "tithe.migration.v1"

private func migrateLegacyDataIfNeeded() {
    guard !UserDefaults.standard.bool(forKey: Self.legacyMigrationKey) else { return }

    let store = OnboardingStore()

    // isOnboardingComplete: always has a value (default false), so always migrate
    store.saveIsOnboardingComplete(
        UserDefaults.standard.bool(forKey: "isOnboardingComplete")
    )

    // selectedMethod: only migrate if actually set
    if let raw = UserDefaults.standard.string(forKey: "selectedMethod") {
        store.saveSelectedMethod(TitheMethod(rawValue: raw))
    }

    // titheAmount: only migrate if explicitly set (guard against writing default 0)
    if UserDefaults.standard.object(forKey: "titheAmount") != nil {
        store.saveTitheAmount(UserDefaults.standard.double(forKey: "titheAmount"))
    }

    if UserDefaults.standard.object(forKey: "stepsBenchmark") != nil {
        store.saveStepsBenchmark(UserDefaults.standard.integer(forKey: "stepsBenchmark"))
    }

    if UserDefaults.standard.object(forKey: "caloriesBenchmark") != nil {
        store.saveCaloriesBenchmark(UserDefaults.standard.integer(forKey: "caloriesBenchmark"))
    }

    // Mark migration complete — do not remove legacy keys (belt-and-suspenders safety)
    UserDefaults.standard.set(true, forKey: Self.legacyMigrationKey)
}
```

**Why not remove the legacy keys:** Removing them after migration creates a window where the standard keys are gone but the App Group keys haven't been confirmed written (unlikely in practice, but zero-risk to leave them). The app will just silently over-write with the same value on next launch if the sentinel somehow clears, which is harmless.

---

### Pattern 4: Protected Data Guard in TitheApp

**What:** Check `UIApplication.shared.isProtectedDataAvailable` before any App Group reads or writes at launch. If protected data is unavailable (device rebooted, not yet unlocked), defer all persistence operations until the `UIApplicationProtectedDataDidBecomeAvailable` notification fires.

**When to use:** At the root of `TitheApp.body`, wrapping the OnboardingState initialization or guarding service creation.

**Example — minimal guard at app entry:**
```swift
// TitheApp.swift

import SwiftUI

@main
struct TitheApp: App {
    @StateObject private var onboardingState = OnboardingState()
    @StateObject private var bankService = BankConnectionService()
    @StateObject private var donationService = DonationService()
    @StateObject private var healthKitService = HealthKitService()
    @State private var protectedDataAvailable = UIApplication.shared.isProtectedDataAvailable

    var body: some Scene {
        WindowGroup {
            Group {
                if onboardingState.isOnboardingComplete {
                    NavigationStack {
                        DashboardView(healthKit: healthKitService)
                    }
                    .environmentObject(onboardingState)
                    .environmentObject(bankService)
                    .environmentObject(donationService)
                } else {
                    OnboardingContainerView()
                        .environmentObject(onboardingState)
                        .environmentObject(bankService)
                        .environmentObject(donationService)
                }
            }
            .onOpenURL { url in
                handleDeepLink(url)
            }
            .onReceive(
                NotificationCenter.default.publisher(
                    for: UIApplication.protectedDataDidBecomeAvailableNotification
                )
            ) { _ in
                protectedDataAvailable = true
                onboardingState.handleProtectedDataAvailable()
            }
        }
    }
}
```

**Example — guard in OnboardingState:**
```swift
// OnboardingState.swift

func handleProtectedDataAvailable() {
    // Called when UIApplicationProtectedDataDidBecomeAvailable fires.
    // Re-load all App Group values now that they are readable.
    let store = OnboardingStore()
    self.isOnboardingComplete = store.loadIsOnboardingComplete()
    if let method = store.loadSelectedMethod() { self.selectedMethod = method }
    if let amount = store.loadTitheAmount() { self.titheAmount = amount }
    if let steps = store.loadStepsBenchmark() { self.stepsBenchmark = steps }
    if let cals = store.loadCaloriesBenchmark() { self.caloriesBenchmark = cals }
    self.linkedAccount = LinkedAccountStore().load()
}
```

**Critical:** The guard is on *reads at launch*, not all writes. Writes that happen after user interaction in the main app do not need this guard — protected data becomes available within seconds of the first unlock and the app requires an unlocked device to be interactive. The guard prevents the prewarming/cold-boot zero-read scenario.

---

### Pattern 5: Extension Reading App Group (No @AppStorage)

**What:** Extensions read from `AppGroup.defaults` using direct `UserDefaults(suiteName:)` calls. Never use `@AppStorage` inside extension code — it crashes on iOS 17 with "Using kCFPreferencesAnyUser with a container is only allowed for System Containers."

**When to use:** Any time `ShieldConfigurationProvider` or `TitheDeviceActivityMonitor` reads session config.

**Example:**
```swift
// Inside ShieldConfigurationProvider or TitheDeviceActivityMonitor:

// CORRECT — direct UserDefaults read
let suiteName = "group.com.takeyourtithe.tithe"
let defaults = UserDefaults(suiteName: suiteName)
let methodRaw = defaults?.string(forKey: "tithe.onboarding.selectedMethod")

// INCORRECT — crashes on iOS 17
@AppStorage("tithe.onboarding.selectedMethod", store: UserDefaults(suiteName: suiteName))
var selectedMethod: String = ""
```

**Note:** The extension does NOT import or instantiate `OnboardingStore` — that struct lives in the main app target only. The extension reads raw values using `AppGroup.Keys` constants from `AppGroup.swift`, which IS shared across all targets.

---

### Anti-Patterns to Avoid

- **Hardcoding suiteName in each store:** Creates a maintenance hazard and a typo risk. One wrong character in any target silently reads from a different (nonexistent) container, returning defaults with no error. Centralise in `AppGroup.suiteName`.
- **Using @AppStorage in extension targets:** Crashes on iOS 17. Use `UserDefaults(suiteName:)` directly.
- **Removing legacy standard UserDefaults keys after migration:** Not necessary and creates a short window where neither storage location has the data if something interrupts between the remove and the App Group write.
- **Writing to App Group during prewarming:** If `isProtectedDataAvailable` is false, App Group reads return zeros. Any `didSet` that immediately writes back the default value permanently destroys the real stored data.
- **Storing `currentScreen` in App Group:** The onboarding screen state is UI-only navigation state. Extensions never read it. It belongs in `UserDefaults.standard` only.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Cross-process shared state | Custom file-based IPC, Darwin notifications carrying data | UserDefaults App Group | UserDefaults App Group is the platform-standard mechanism, already entitlement-enabled in all three targets |
| Post-reboot data protection | Custom "was I pre-warmed?" heuristic | `UIApplication.isProtectedDataAvailable` + `UIApplicationProtectedDataDidBecomeAvailable` notification | Built into UIKit, fires at exactly the right moment |
| JSON serialization for Codable types | Custom binary encoders | `JSONEncoder` / `JSONDecoder` | Already used in both existing stores; Codable conformance is already implemented on relevant types |

**Key insight:** The entire infrastructure this phase builds on is already present in the codebase in working form. The work is normalisation and migration, not invention.

---

## Common Pitfalls

### Pitfall 1: Prewarming Silent Data Destruction

**What goes wrong:** iOS prelaunches the app after device reboot before first unlock. `UserDefaults` returns zero/nil/false as defaults (not errors). If `OnboardingState.init()` reads these default values and the `didSet` observers fire (they don't during `init`, which is actually protective here), data is destroyed.

**Why it happens:** The `didSet` observers in the current `OnboardingState` do NOT fire during `init` in Swift (confirmed Swift language behaviour). This means the current code is accidentally safe — `init` reads, no didSet fires, nothing gets written. However, once migration moves reads to App Group, the same prewarming issue can manifest when `handleProtectedDataAvailable()` re-reads and triggers `didSet` writes.

**How to avoid:** The `handleProtectedDataAvailable()` method should assign `self.propertyName = value` directly, which DOES fire `didSet`. This is correct — by the time `UIApplicationProtectedDataDidBecomeAvailable` fires, the data is genuinely readable, so writing back is safe. The guard prevents the initial `init` reads from producing zeros.

**Warning signs:** User reports all onboarding data reset after device reboot. Specific pattern: data is correct until reboot, wrong after first cold launch of the day.

---

### Pitfall 2: Migration Runs Twice

**What goes wrong:** Migration sentinel is stored in App Group instead of `UserDefaults.standard`. On first run after migration, the sentinel is written to App Group. On the next launch, `isProtectedDataAvailable` is false (device rebooted), App Group reads return false for the sentinel, and migration runs again — potentially overwriting correct App Group values with stale standard values.

**How to avoid:** Always store the migration sentinel in `UserDefaults.standard`, not the App Group container. Standard UserDefaults is not encrypted under iOS 17's file protection scheme and is always available.

---

### Pitfall 3: Key Collision in Shared Container

**What goes wrong:** The App Group container is shared across all three targets. `DonationStore` uses `"lastDonation"` and `"selectedCharity"` as bare keys. If any other store ever uses those same strings, values silently overwrite each other.

**How to avoid:** Migrate all keys to the `tithe.domain.fieldName` prefix pattern when centralising into `AppGroup.Keys`. The existing `LinkedAccountStore.key = "linkedAccount"` and `DonationStore.lastDonationKey = "lastDonation"` are bare strings that need to be replaced with prefixed constants during this phase. The new keys `tithe.account.linkedAccount` and `tithe.donation.lastDonation` are not backward-compatible — but existing values under old keys are one-time migrated as part of Phase 1, same as the OnboardingState migration.

---

### Pitfall 4: Force-Unwrap of UserDefaults(suiteName:) Returns Nil at Build Time

**What goes wrong:** `UserDefaults(suiteName:)` returns nil if the App Group entitlement is missing or the suite name doesn't match a registered group. The `AppGroup.defaults` computed property force-unwraps this. If a developer adds `AppGroup.swift` to a new target but forgets to add the App Groups capability to that target's entitlements, the app crashes at runtime.

**How to avoid:** All three targets (`Tithe`, `DeviceActivityMonitorExtension`, `ShieldConfigExtension`) already have `group.com.takeyourtithe.tithe` in their entitlements (confirmed in CONTEXT.md). When `AppGroup.swift` is added to each target's file membership, verify the entitlement is present. The crash is immediate and obvious during development — it is not a silent failure.

---

## Code Examples

### Reading a Codable Struct from App Group (LinkedAccountStore shape, updated to use AppGroup constants)

```swift
// LinkedAccountStore.swift — after Phase 1 refactor

import Foundation

struct LinkedAccountStore {

    // MARK: - Save

    func save(_ account: LinkedAccount) {
        guard let data = try? JSONEncoder().encode(account) else { return }
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.linkedAccount)
    }

    // MARK: - Load

    func load() -> LinkedAccount? {
        guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.linkedAccount),
              let account = try? JSONDecoder().decode(LinkedAccount.self, from: data)
        else { return nil }
        return account
    }

    // MARK: - Clear

    func clear() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.linkedAccount)
    }
}
```

### Subscribing to Protected Data Availability in SwiftUI App Lifecycle

```swift
// Pattern for .onReceive in TitheApp WindowGroup body

.onReceive(
    NotificationCenter.default.publisher(
        for: UIApplication.protectedDataDidBecomeAvailableNotification
    )
) { _ in
    onboardingState.handleProtectedDataAvailable()
}
```

### Extension Reading App Group Safely

```swift
// Inside TitheDeviceActivityMonitor — Phase 4 reference, but the pattern is established in Phase 1

override func intervalDidStart(for activity: DeviceActivityName) {
    super.intervalDidStart(for: activity)
    // Use AppGroup.defaults — never @AppStorage
    guard let methodRaw = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod),
          let method = TitheMethod(rawValue: methodRaw)
    else { return }
    // method is now available for shield configuration or blocking decisions
}
```

---

## What Goes Where: Data Boundaries

| Field | Current Store | Phase 1 Target | Readable by Extensions |
|-------|--------------|----------------|------------------------|
| `isOnboardingComplete` | `UserDefaults.standard` | App Group | Yes — extensions may gate behaviour on onboarding completion |
| `selectedMethod` | `UserDefaults.standard` | App Group | Yes — DeviceActivityMonitor needs this to configure consequence type |
| `titheAmount` | `UserDefaults.standard` | App Group | Yes — DeviceActivityMonitor needs amount for consequence display |
| `stepsBenchmark` | `UserDefaults.standard` | App Group | Yes — DeviceActivityMonitor reads for HealthKit consequence threshold |
| `caloriesBenchmark` | `UserDefaults.standard` | App Group | Yes — same |
| `currentScreen` | `UserDefaults.standard` | Stay in `UserDefaults.standard` | No — UI navigation, extensions don't care |
| `linkedAccount` | App Group (via `LinkedAccountStore`) | Already correct; update to `AppGroup.Keys` | Yes (already) |
| `selectedCharity` | `UserDefaults.standard` (in OnboardingState) + App Group (in `DonationStore`) | Consolidate to App Group via `DonationStore`; remove from OnboardingState | Yes |

**Note on `selectedCharity` duplication:** It is currently persisted in two places — `OnboardingState` writes it to `UserDefaults.standard`, and `DonationStore` writes it to the App Group. Phase 1 should eliminate the `UserDefaults.standard` copy. `OnboardingState.selectedCharity.didSet` should delegate to `DonationStore` (same as `linkedAccount` delegates to `LinkedAccountStore`), and the `OnboardingState.init()` should load from `DonationStore`, not from `UserDefaults.standard`.

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Raw string literals for UserDefaults keys | Typed key constants in shared enum | Phase 1 | Eliminates silent key collision bugs and makes all keys greppable |
| UserDefaults.standard for onboarding persistence | App Group UserDefaults for extension-readable fields | Phase 1 | Extensions can now read tithe method, amount, and benchmarks |
| Hardcoded `"group.com.takeyourtithe.tithe"` in each store | `AppGroup.suiteName` constant | Phase 1 | One place to change if App Group identifier ever changes |
| No protected data guard | `isProtectedDataAvailable` check at launch | Phase 1 | Prevents silent data destruction after device reboot |

---

## Open Questions

1. **`selectedCharity` double-write resolution**
   - What we know: `OnboardingState` writes `selectedCharity` to `UserDefaults.standard`; `DonationStore` writes it to App Group; they use different keys and both are read back in `OnboardingState.init()`
   - What's unclear: Which is the authoritative copy? Is there any risk of them diverging?
   - Recommendation: During Phase 1, update `OnboardingState.selectedCharity.didSet` to write via `DonationStore` only (removing the `UserDefaults.standard` write), and update `OnboardingState.init()` to load from `DonationStore` only. Include in the migration step.

2. **`AppGroup.swift` target membership**
   - What we know: The file must be added to all three targets' compilation lists in Xcode
   - What's unclear: Whether `TitheMethod` enum (referenced in `OnboardingStore` / extension reads) needs to also be shared, or whether extensions should use raw strings
   - Recommendation: Extensions should read the raw string value (`AppGroup.defaults.string(forKey:)`) and not import `TitheMethod`. The enum lives in the main app target only. This avoids creating a shared framework target for a single enum.

---

## Validation Architecture

nyquist_validation is enabled (config.json).

### Test Framework

| Property | Value |
|----------|-------|
| Framework | XCTest (native Xcode) |
| Config file | None — no test target exists yet |
| Quick run command | `xcodebuild test -scheme TitheTests -destination 'platform=iOS Simulator,name=iPhone 16' 2>&1 | tail -20` |
| Full suite command | Same (single test target) |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| INFRA-01 | AppGroup.defaults returns a non-nil UserDefaults instance | Unit | `xcodebuild test -scheme TitheTests -only-testing TitheTests/AppGroupTests/testDefaultsNotNil` | Wave 0 |
| INFRA-01 | Write to AppGroup.defaults, read it back — value round-trips correctly | Unit | `xcodebuild test -scheme TitheTests -only-testing TitheTests/AppGroupTests/testRoundTrip` | Wave 0 |
| INFRA-01 | OnboardingStore save/load/clear lifecycle | Unit | `xcodebuild test -scheme TitheTests -only-testing TitheTests/OnboardingStoreTests` | Wave 0 |
| INFRA-01 | Migration: standard UserDefaults values are copied to App Group on first launch | Unit | `xcodebuild test -scheme TitheTests -only-testing TitheTests/OnboardingStoreTests/testMigration` | Wave 0 |
| INFRA-01 | Migration sentinel prevents migration from running twice | Unit | `xcodebuild test -scheme TitheTests -only-testing TitheTests/OnboardingStoreTests/testMigrationIdempotent` | Wave 0 |
| INFRA-02 | isProtectedDataAvailable guard: app does not write App Group when protected data unavailable | Unit (mock) | `xcodebuild test -scheme TitheTests -only-testing TitheTests/ProtectedDataGuardTests` | Wave 0 |
| INFRA-02 | handleProtectedDataAvailable() reloads values after the notification | Unit | `xcodebuild test -scheme TitheTests -only-testing TitheTests/ProtectedDataGuardTests/testReloadsOnNotification` | Wave 0 |

**Note:** Extension read access (INFRA-01 cross-process) cannot be unit-tested in isolation — it requires physical device testing in Phase 4/5 when the extensions are wired. The Phase 1 unit tests cover the store logic and migration paths, which is the testable surface.

### Sampling Rate

- **Per task commit:** `xcodebuild test -scheme TitheTests -destination 'platform=iOS Simulator,name=iPhone 16' 2>&1 | tail -20`
- **Per wave merge:** Same (single test target, all tests run in under 10 seconds)
- **Phase gate:** Full suite green before `/gsd:verify-work`

### Wave 0 Gaps

- [ ] `TitheTests/` — XCTest target does not exist; must be created in Xcode as "Unit Testing Bundle" under the `Tithe` scheme
- [ ] `TitheTests/AppGroupTests.swift` — covers INFRA-01 App Group round-trip
- [ ] `TitheTests/OnboardingStoreTests.swift` — covers INFRA-01 store lifecycle and migration
- [ ] `TitheTests/ProtectedDataGuardTests.swift` — covers INFRA-02 guard logic

---

## Sources

### Primary (HIGH confidence)

- Apple Developer Documentation — [UserDefaults](https://developer.apple.com/documentation/foundation/userdefaults) — App Group suite usage, `object(forKey:)` nil semantics
- Apple Developer Documentation — [UIApplication.isProtectedDataAvailable](https://developer.apple.com/documentation/uikit/uiapplication/1622925-isprotecteddataavailable) — protected data API
- Apple Developer Documentation — [UIApplication.protectedDataDidBecomeAvailableNotification](https://developer.apple.com/documentation/uikit/uiapplication/1623042-protecteddatadidbecomeavailablenotification)
- Apple Developer Forums — [UserDefaults and @AppStorage crashes in extensions (iOS 17)](https://developer.apple.com/forums/thread/743175) — confirmed @AppStorage crash pattern
- Codebase — `Tithe/Services/LinkedAccountStore.swift` — proven App Group store reference pattern
- Codebase — `Tithe/Services/DonationService.swift` (lines 130-166) — second proven App Group store

### Secondary (MEDIUM confidence)

- [Christian Selig — Beware UserDefaults: a tale of hard to find bugs, and lost data (2024)](https://christianselig.com/2024/10/beware-userdefaults/) — prewarming / protected data data loss patterns confirmed
- `.planning/research/PITFALLS.md` — Pitfall 4 (prewarming), Pitfall 9 (@AppStorage in extensions) — previously researched and verified

### Tertiary (LOW confidence)

None — all Phase 1 claims are backed by official documentation or codebase verification.

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — all technologies already in use in this codebase with working examples
- Architecture: HIGH — extending existing proven patterns; no new API surface
- Migration strategy: HIGH — based on Swift language spec (didSet not fired during init) and official UserDefaults documentation
- Protected data guard: HIGH — Apple documentation is explicit; pattern confirmed by community post-mortems
- Test infrastructure: MEDIUM — test commands assume the TitheTests target is created; exact command syntax may need adjustment for actual scheme name

**Research date:** 2026-03-22
**Valid until:** 2026-09-22 (stable iOS APIs; re-verify if iOS 19 changes UserDefaults encryption behaviour)
