# Concerns

## Technical Debt

### HIGH — Screen5_MethodSetup.swift is 733 lines
The largest file in the project handles 3 completely different tithe method flows (Future/Cause/Wellbeing) in a single view. Each flow has its own state, UI, and completion logic. Should be decomposed into 3 separate views.
- **Files**: `Tithe/Screens/Screen5_MethodSetup.swift`
- **Risk**: Difficult to maintain, high merge conflict potential

### HIGH — Hardcoded Firebase Cloud Function URLs
Backend URLs are hardcoded strings with force-unwrap (`URL(string: "...")!`). No environment switching for staging vs production.
- **Files**: `Tithe/Services/PlaidConfiguration.swift`
- **Risk**: Force-unwrap crash if URL is malformed; no staging environment

### MEDIUM — Duplicate color systems
Two separate color palettes exist: `Color.titheGreen` (Theme.swift, onboarding) and `DashboardColors.deepOlive` (DashboardView.swift, post-onboarding). Some colors overlap, some don't.
- **Files**: `Tithe/Theme.swift`, `Tithe/Screens/DashboardView.swift`
- **Risk**: Visual inconsistency, maintenance burden

### MEDIUM — Duplicate persistence layers
`selectedCharity` is persisted in both `OnboardingState` (UserDefaults.standard) and `DonationService` (App Group UserDefaults). `linkedAccount` is persisted in both `OnboardingState` (via LinkedAccountStore) and `BankConnectionService` (via same store). No single source of truth.
- **Files**: `Tithe/OnboardingState.swift`, `Tithe/Services/DonationService.swift`, `Tithe/Services/BankConnectionService.swift`
- **Risk**: Stale data, desync between stores

### LOW — HomeView.swift is dead code
`HomeView.swift` exists but is no longer referenced — replaced by `DashboardView`. Should be deleted.
- **Files**: `Tithe/HomeView.swift`

### LOW — DeviceActivityMonitor extension is a stub
Contains only boilerplate — no actual monitoring logic. Awaiting Family Controls entitlement approval.
- **Files**: `DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.swift`

## Security Concerns

### HIGH — No user authentication
No user identity system exists. Plaid tokens and donation records have no user association. If auth is added later, all existing data is orphaned.
- **Impact**: Cannot associate financial data with users

### HIGH — Plaid public token stored temporarily in memory only
After Plaid Link success, the public token is exchanged via Cloud Function, but the resulting access token storage is unclear. No encrypted keychain usage.
- **Files**: `Tithe/Services/BankConnectionService.swift`, `backend/functions/index.js`

### MEDIUM — Deep link handler has no validation
`handleDeepLink` switches on `url.host` with no input validation. Malicious URLs could trigger unexpected state changes.
- **Files**: `Tithe/TitheApp.swift`

### MEDIUM — Firebase functions have no authentication
Cloud Functions (`createLinkToken`, `exchangePublicToken`) accept unauthenticated HTTP requests. Anyone with the URL can call them.
- **Files**: `backend/functions/index.js`

## Performance Concerns

### MEDIUM — Timer uses 1-second polling
`DashboardView` runs a `Timer.scheduledTimer` firing every 1 second. This prevents the device from entering low-power idle during focus sessions.
- **Files**: `Tithe/Screens/DashboardView.swift`
- **Alternative**: Use `TimelineView` or background task scheduling

### LOW — HealthKit queries run on main thread setup
Authorization requests and health queries are dispatched from main thread. Large query results could cause UI jank.
- **Files**: `Tithe/Services/HealthKitService.swift`

## Missing Critical Features

### Focus enforcement (BLOCKED)
The core product feature — blocking distracting apps — cannot be implemented until Apple approves the Family Controls entitlement (submitted ~March 5). The DeviceActivityMonitor extension is a stub.

### Session history persistence
Dashboard shows mock data (streak: 4, sessions: 23, hours: 12). No actual session data is recorded or persisted. Timer starts/stops are ephemeral.

### Screen6 session preferences
Blocked apps and focus duration selected in `Screen6_FirstSession` are `@State` locals — they vanish when the view disappears.

### HealthKitService not available in onboarding
The wellbeing path in Screen5 has a "Connect Apple Health" button but `HealthKitService` is only injected into the Dashboard branch of TitheApp, not the onboarding branch.

## Fragile Areas

### OnboardingState as god object
`OnboardingState` manages screen navigation, tithe configuration, persistence, AND serves as the data source for Settings. It's a single point of failure — any bug here affects the entire app.

### Plaid Link → Screen5 state machine
The bank connection flow in Screen5 (`handleBankStateChange`) reacts to `BankConnectionService.linkState` changes with nested `if let` chains. Edge cases (timeout, partial success, OAuth redirect) are not handled.

### UserDefaults as primary persistence
All onboarding data lives in `UserDefaults.standard`. No migration strategy exists. If keys change, all user data is silently lost. No backup or export capability.
