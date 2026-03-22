# Architecture

**Analysis Date:** 2026-03-22

## Pattern Overview

**Overall:** MVVM with State Management via ObservableObject + EnvironmentObject

**Key Characteristics:**
- SwiftUI reactive UI driven by published state objects
- Deep linking for external integrations (Plaid, Every.org)
- Dual-mode services (mock/live) for development and production
- Centralized state propagation via environment objects
- Separation of concerns: Views, Services, Models, Utilities

## Layers

**Presentation Layer:**
- Purpose: SwiftUI views that respond to state changes
- Location: `Tithe/Screens/`, `Tithe/Views/`, `OnboardingContainerView.swift`, `DashboardView.swift`
- Contains: Screen flows, navigation, UI components
- Depends on: State objects, Services
- Used by: SwiftUI runtime

**State Management Layer:**
- Purpose: Central state holding via ObservableObject
- Location: `Tithe/OnboardingState.swift` (onboarding progression, user settings, charity selection)
- Contains: @Published properties, persistence hooks
- Depends on: Models, Store classes
- Used by: All presentation views via @EnvironmentObject

**Service Layer:**
- Purpose: Business logic, external integrations, platform features
- Location: `Tithe/Services/`
- Contains: BankConnectionService, DonationService, HealthKitService, NotificationService
- Depends on: Models, configuration, platform frameworks
- Used by: Views via @EnvironmentObject or direct instantiation

**Data/Persistence Layer:**
- Purpose: Local storage via UserDefaults and Keychain-equivalent
- Location: `Tithe/Services/LinkedAccountStore.swift`, `DonationStore` (embedded in DonationService)
- Contains: Load/save methods for accounts and donation history
- Depends on: Models
- Used by: Services and State objects

**Model Layer:**
- Purpose: Data structures with business logic
- Location: `Tithe/Models/`
- Contains: Charity, LinkedAccount, DonationResult, DonationState, PlaidLinkState, PlaidLinkError, WorkoutRecord
- Depends on: None (pure data)
- Used by: All other layers

**Utility Layer:**
- Purpose: Shared helpers and constants
- Location: `Tithe/Utilities/CopyBank.swift`, `Tithe/Theme.swift`
- Contains: Notification copy, color definitions, typography, button styles
- Depends on: SwiftUI
- Used by: Services, Views

## Data Flow

**Onboarding Flow:**

1. User launches app → `TitheApp.swift` checks `onboardingState.isOnboardingComplete`
2. If incomplete, present `OnboardingContainerView`
3. Container switches screens based on `onboardingState.currentScreen` enum
4. Each screen (Screen1_Opening through Screen7_Welcome) calls `onboardingState.advance()`
5. State updates trigger screen transitions and UserDefaults persistence
6. Selected charity, tithe amount, method are all stored in `onboardingState` with `didSet` hooks
7. When `.welcome` screen completes, `completeOnboarding()` sets `isOnboardingComplete = true`
8. App switches to `NavigationStack { DashboardView() }`

**Bank Connection Flow:**

1. User initiates connection on Screen5_MethodSetup
2. Call `bankService.fetchLinkToken()` (mocked in DEBUG, live against backend in RELEASE)
3. Mock mode: Simulates delay, returns mock LinkedAccount, updates `linkState = .success(account)`
4. Live mode: POSTs to Firebase function endpoint, receives link token, sets `linkState = .ready(token)`
5. Plaid UI presented via `PlaidLinkView` (native SwiftUI wrapper)
6. User completes Plaid Link → `bankService.handleSuccess(publicToken:...)` called
7. Public token exchanged via Firebase function (async, non-blocking)
8. LinkedAccount saved to shared app group container via `LinkedAccountStore`
9. `onboardingState.linkedAccount` updated → UserDefaults + app group container synced

**Donation Flow:**

1. User taps charity on Screen4_ChooseTithe
2. Call `donationService.startDonation(charity: amount:)`
3. Mock mode: Simulates donation, fires success notification
4. Live mode: Generates Every.org URL with tithe://donation-complete redirect, opens in Safari
5. User completes donation on Every.org, redirected to tithe://donation-complete deep link
6. Deep link caught by `TitheApp.handleDeepLink(_:)` → calls `donationService.handleDonationComplete()`
7. `DonationResult` created and persisted to app group container
8. `donationState = .completed(result)` fires success notification via `NotificationService`

**Health Data Flow:**

1. DashboardView instantiates HealthKitService, requests authorization
2. Mock mode (DEBUG): Immediately grants authorization, loads mock workout data
3. Live mode (RELEASE): Prompts user via system dialog, queries HealthKit APIs
4. `fetchActiveCaloriesToday()`: Queries cumulative active energy from today's start
5. `fetchWorkoutsThisWeek()`: Queries all workouts since start of calendar week
6. Data published via @Published properties → DashboardView updates UI reactively
7. User can call `hasFulfilledTithe(targetCalories:)` to check if wellbeing tithe complete

**Notification Flow:**

1. Services and views call methods on `NotificationService.shared` singleton
2. Copy centralized in `NotificationService.Copy` enum (organized by notification type)
3. `fireSessionComplete()` called after focus timer ends → immediate local notification
4. `scheduleDailyFocusReminder()` called during setup → repeating daily notification
5. All notifications use brand voice: "composed, unhurried, direct. No exclamation marks, no emojis."
6. Identifiers use reverse domain naming: `tithe.focus.reminder`, `tithe.streak.nudge`, etc.

**State Management:**

- `OnboardingState`: Persists onboarding progress, selected method, tithe amount, benchmarks, and selected charity to UserDefaults
- `BankConnectionService`: Maintains linkState (idle/loading/ready/success/error) and persists LinkedAccount to app group
- `DonationService`: Holds donationState and selected charity, with dual-mode mock/live logic
- `HealthKitService`: Caches today's calories and this week's workouts, with mock data for Simulator
- All state updates are @MainActor to ensure UI thread safety

## Key Abstractions

**State Enum Pattern:**

Purpose: Represent flow stages with associated values
Examples: `PlaidLinkState`, `DonationState`, `OnboardingScreen`
Pattern: Associated enums (e.g., `.ready(linkToken)`, `.completed(result)`) allow type-safe state representation

**Dual-Mode Services:**

Purpose: Enable development without live credentials or external systems
Examples: `BankConnectionService.Mode`, `DonationService.Mode`, `HealthKitService` (DEBUG conditional)
Pattern: Constructor chooses mode based on build configuration, routes calls accordingly

**Persistence Stores:**

Purpose: Isolate UserDefaults and app group container logic
Examples: `LinkedAccountStore`, `DonationStore`
Pattern: Struct with save/load/clear methods, handles serialization via JSONEncoder/Decoder

**Copy Banks:**

Purpose: Centralize user-facing text and enforce brand voice
Examples: `NotificationService.Copy`, `CopyBank.swift` (utility file)
Pattern: Enum with static string arrays, organized by category/context

## Entry Points

**App Entry Point:**
- Location: `TitheApp.swift`
- Triggers: App launch
- Responsibilities:
  - Instantiate state objects as @StateObject
  - Check onboarding completion status
  - Route to OnboardingContainerView or DashboardView
  - Handle deep links from external URLs
  - Set up environment objects for dependency injection

**Onboarding Entry Point:**
- Location: `OnboardingContainerView.swift`
- Triggers: `isOnboardingComplete == false`
- Responsibilities:
  - Switch screen based on currentScreen enum
  - Apply transitions and animations
  - Show/hide progress dots
  - Manage screen lifecycle

**Dashboard Entry Point:**
- Location: `DashboardView.swift`
- Triggers: `isOnboardingComplete == true`
- Responsibilities:
  - Display countdown focus timer
  - Show health stats and weekly activity
  - Manage focus session lifecycle
  - Provide navigation to settings

**Backend Entry Points:**
- Location: `/backend/functions/index.js`
- Triggers: HTTP POST requests from iOS app
- Endpoints:
  - `createLinkToken`: Generates Plaid link token for bank connection
  - `exchangePublicToken`: Securely exchanges Plaid public token for access token

## Error Handling

**Strategy:** Explicit state enums with error cases + user-friendly messages

**Patterns:**

1. **State-Based Errors:**
   - `PlaidLinkState.error(PlaidLinkError)` – Plaid Link errors with brand voice messages
   - `DonationState.failed` – Donation completion failed
   - Services publish error messages to @Published properties

2. **Graceful Degradation:**
   - Mock mode in DEBUG never fails (unless `shouldFailMock` is set)
   - Live mode backend failures don't crash – print warnings, retry on next attempt
   - HealthKit authorization failures show user-friendly message in errorMessage property

3. **Error Display:**
   - Views check for error state and display modal/alert with recovery suggestion
   - PlaidLinkError conforms to LocalizedError for system alerts
   - NotificationService errors logged but not user-facing (background operation)

4. **Logging:**
   - Backend logs via console.error
   - iOS prints warnings via print() with [Tithe] prefix
   - User-facing errors never include technical details

## Cross-Cutting Concerns

**Logging:**
- Backend: console.error for exceptions, console.log for request details
- iOS: print() with [Tithe] prefix (e.g., "[Tithe] Warning: Public token exchange failed")
- No centralized logging framework; simple print statements

**Validation:**
- Input validation on backend: userId, publicToken presence checks
- Frontend validation: Enum-based state prevents invalid transitions
- No runtime validation framework; early return pattern used

**Authentication:**
- Frontend: userId placeholder ("temp-user-id") – awaits real auth system integration
- Backend: No auth currently; TODO comment indicates Firebase auth should be added
- Plaid uses client-side user ID for transaction isolation

**Persistence:**
- UserDefaults: Simple scalar values, settings (tithe amount, benchmarks, onboarding status)
- App Group Container: Sensitive data (linked account, donation history) shared across extensions
- JSONEncoder/Decoder: Custom Codable conformance for complex types
- No encryption; future iteration should use Keychain for secrets

---

*Architecture analysis: 2026-03-22*
