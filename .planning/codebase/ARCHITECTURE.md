# Architecture

**Analysis Date:** 2026-05-27 (updated from 2026-03-22)

## Pattern Overview

**Overall:** MVVM with State Management via ObservableObject + EnvironmentObject

**Key Characteristics:**
- SwiftUI reactive UI driven by published state objects
- SwiftData (SchemaV3) for local persistence (sessions, habits, completions)
- Firebase Auth for user identity
- Firestore real-time listeners for community features
- StoreKit 2 for subscription management
- Family Controls / DeviceActivity for app shield enforcement
- App Group for cross-process state sharing (main app + 3 extensions)
- Centralized state propagation via environment objects

## Layers

**Presentation Layer:**
- Purpose: SwiftUI views that respond to state changes
- Location: `Tithe/Screens/`, `Tithe/Screens/Habits/`, `Tithe/Screens/Community/`, `Tithe/Screens/Paywall/`
- Contains: Onboarding (Screen1-12), Dashboard, Session flow, Settings, Habits, Community, Paywall
- Depends on: State objects, Services, TitheDesignSystem
- Used by: SwiftUI runtime

**State Management Layer:**
- Purpose: Central state holding via ObservableObject
- Location: `Tithe/OnboardingState.swift` (onboarding), `Tithe/Services/*.swift` (feature services)
- Contains: @Published properties, persistence hooks, phase state machines
- Depends on: Models, Store classes
- Used by: All presentation views via @EnvironmentObject

**Service Layer:**
- Purpose: Business logic, external integrations, platform features
- Location: `Tithe/Services/`
- Key services:
  - **AuthService** — Firebase Auth (sign-in, session persistence)
  - **SessionService** — Focus session lifecycle, timer, wall-clock persistence
  - **ShieldEnforcementService** — ManagedSettingsStore + DeviceActivityCenter
  - **ConsequenceService** — Tithe method dispatch (savings, charity, fitness)
  - **CommunityService** — Firestore real-time listeners for community stats + friends
  - **SubscriptionService** — StoreKit 2 product loading, purchase, restore
  - **HealthKitService** — Active calories, workouts, fitness goal verification
  - **BankConnectionService** — Plaid Link integration (ACH transfers)
  - **NotificationService** — Local notifications (session complete, daily reminders, trial upsell)
  - **FitnessDebtManager** — 3-day carry-forward debt tracking for wellbeing method
- Depends on: Models, platform frameworks (FamilyControls, HealthKit, StoreKit, Firebase)
- Used by: Views via @EnvironmentObject

**Data/Persistence Layer:**
- Purpose: SwiftData for structured data, App Group UserDefaults for cross-process state
- Location: `Tithe/Models/Schema/` (SwiftData), `Tithe/Utilities/AppGroup.swift`
- Contains:
  - **SchemaV3**: FocusSession, WorthyHabit, HabitCompletion, ConsequenceRecord, SessionPreset
  - **SessionStore**: Records completed focus sessions to SwiftData
  - **ConsequenceStore**: Records triggered consequences
  - **App Group**: Shared UserDefaults for main app + shield/monitor/config extensions
- Depends on: Models
- Used by: Services and State objects

**Model Layer:**
- Purpose: Data structures and enums
- Location: `Tithe/Models/`
- Contains: Charity, FocusSession, SessionPhase, TitheMethod, FitnessDebt, FitnessGoalType, TrialStats, CommunityStats, FriendStatus, HabitCategory, CuratedHabit, StressSource, PacePreference
- Depends on: None (pure data)
- Used by: All other layers

**Design System Layer:**
- Purpose: Centralized visual tokens and brand identity (NVA palette)
- Location: `Tithe/Design/TitheDesignSystem.swift`, `Tithe/Utilities/CopyBank.swift`
- Contains:
  - **TitheColors**: 30+ semantic tokens (adaptive light/dark), raw NVA palette (Skye, Rouge, Cream, Espresso)
  - **TitheTypography**: 30 font tokens (Romelu Vomelu display, Royale Couture Sans body, Luxurious Script accent) with Dynamic Type `relativeTo:`
  - **TitheSpacing / TitheRadius / TitheAnimation / TitheOpacity / TitheShadow**: Spacing scale, corner radii, animation curves, opacity levels
  - **CopyBank**: Centralized user-facing copy organized by domain (Community, SubscriptionCopy, etc.)
- Depends on: SwiftUI
- Used by: All presentation views

## Extension Targets

The app ships with 3 extension targets that share code via App Group:

1. **ShieldConfigExtension** — Customizes the shield UI shown when blocked apps are opened. Reads `shieldQuote` from App Group.
2. **DeviceActivityMonitorExtension** — Receives `intervalDidStart` / `intervalDidEnd` callbacks from DeviceActivityCenter. Applies/clears shields as a backup to the main app.
3. **ShieldActionExtension** — Handles user taps on shield buttons (e.g., "Take My Tithe" early exit). Writes `earlyExitRequested` flag to App Group.

## Data Flow

**Session Lifecycle (state machine):**

```
.idle → .setup → .active(scheduledEnd:) → .completed
                                        ↘ .earlyExitPending → .earlyExit
                                                             ↘ .fitnessExitDecision → .earlyExit
```

1. User configures session (duration, apps) in SessionSetupView
2. `SessionService.startSession()` persists wall-clock `scheduledEnd` to App Group
3. `ShieldEnforcementService.applyShields()` applies ManagedSettingsStore shields immediately
4. DeviceActivityCenter monitoring starts as backup (extension applies on `intervalDidStart`)
5. Timer ticks every second, updates `remainingSeconds`
6. On natural completion: shields cleared, FocusSession recorded to SwiftData, notification fired
7. On early exit: Gate 2 UI shown, consequence triggered based on TitheMethod

**Community Flow:**

1. CommunityView.onAppear → `CommunityService.startListening(uid:)`
2. Firestore snapshot listener on `stats/global` → updates `CommunityStats`
3. Firestore snapshot listener on `users/{uid}/connections` → builds friend list (capped at 20)
4. Per-friend snapshot listeners on `users/{friendId}` → tracks `isInSession` for live status
5. CommunityView.onDisappear / scenePhase .background → `stopListening()` removes all listeners
6. Session events written to `users/{uid}/sessionEvents/{UUID}` trigger Cloud Functions

**Subscription Flow:**

1. `SubscriptionService.setup()` loads StoreKit 2 products (annual + monthly)
2. PaywallView / UpsellModalView present plan cards with trial eligibility
3. `purchase(product)` calls StoreKit 2 `Product.purchase()`
4. Transaction listener verifies entitlements, updates `isSubscribed`
5. `restore()` calls `AppStore.sync()` for purchase restoration

**Authentication Flow:**

1. TitheApp checks `AuthService.currentUser` on launch
2. Sign-in via Firebase Auth (email/password or Apple Sign In)
3. Auth state persisted by Firebase SDK
4. `currentUser.uid` used as Firestore path prefix for all user data

## Key Abstractions

**SessionPhase State Machine:**
Purpose: Type-safe representation of the focus session lifecycle
Pattern: Enum with associated values (`.active(scheduledEnd: Date)`) prevents invalid state transitions

**ShieldEnforcementProtocol:**
Purpose: Testability for shield operations (ManagedSettingsStore, DeviceActivityCenter)
Pattern: Protocol with concrete `ShieldEnforcementService` and injectable mock for unit tests

**ConsequenceServiceProtocol:**
Purpose: Dispatch consequence based on TitheMethod (.future, .cause, .wellbeing)
Pattern: Protocol allowing `NoOpConsequenceService` default for testing

**Copy Banks:**
Purpose: Centralize user-facing text and enforce brand voice (observational, never motivational)
Pattern: Nested enums within `CopyBank` struct, organized by domain

## Error Handling

**Strategy:** Explicit state enums + non-fatal logging via `TitheLog`

**Patterns:**

1. **State-Based Errors:** Services publish error messages via @Published properties
2. **Graceful Degradation:** Firestore listener errors logged, not thrown. Community features degrade gracefully.
3. **TitheLog:** Structured logging via `os.Logger` categories (`.session`, `.community`, `.auth`, `.subscription`)
4. **User-Facing Errors:** Alert modals with recovery actions. Error copy centralized in CopyBank.

## Cross-Cutting Concerns

**Logging:** `TitheLog` enum with category-based `os.Logger` instances. Replaces prior `print()` pattern.

**Authentication:** Firebase Auth. `AuthService.currentUser?.uid` gates all user-specific Firestore paths.

**Persistence:**
- **SwiftData (SchemaV3):** Focus sessions, habits, habit completions, consequence records, presets
- **App Group UserDefaults:** Cross-process session state, shield quotes, blocked apps, tithe method
- **Firebase/Firestore:** Community stats, friend connections, session events (server-side)

**Subscriptions:** StoreKit 2. Two products: annual (`tithe.annual`) and monthly (`tithe.monthly`). 14-day trial. Paywall shown pre-trial and on trial expiry.

---

*Architecture analysis updated: 2026-05-27*
