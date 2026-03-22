# Codebase Structure

## Directory Layout

```
Tithe/
├── Tithe/                          # Main app target
│   ├── TitheApp.swift              # @main entry point, deep link handler
│   ├── OnboardingState.swift       # Central state machine (ObservableObject)
│   ├── OnboardingContainerView.swift # Screen routing container
│   ├── HomeView.swift              # Legacy (replaced by DashboardView)
│   ├── Theme.swift                 # Color palette + typography helpers
│   │
│   ├── Models/
│   │   ├── LinkedAccount.swift     # Bank account model + PlaidLinkState enum
│   │   └── Charity.swift           # Charity model with Every.org slug mapping
│   │
│   ├── Screens/                    # Full-screen views (onboarding + post-onboarding)
│   │   ├── Screen1_Opening.swift
│   │   ├── Screen2_Problem.swift
│   │   ├── Screen3_Promise.swift
│   │   ├── Screen4_ChooseTithe.swift
│   │   ├── Screen5_MethodSetup.swift   # Largest file (733 lines) — 3 method paths
│   │   ├── Screen6_FirstSession.swift
│   │   ├── Screen7_Welcome.swift
│   │   ├── DashboardView.swift     # Post-onboarding main screen
│   │   └── SettingsView.swift      # Settings with tithe config + legal links
│   │
│   ├── Services/                   # Business logic + external API wrappers
│   │   ├── BankConnectionService.swift   # Plaid Link (mock + live modes)
│   │   ├── DonationService.swift         # Every.org donations (mock + live)
│   │   ├── HealthKitService.swift        # Apple Health queries (mock in DEBUG)
│   │   ├── LinkedAccountStore.swift      # App Group UserDefaults persistence
│   │   ├── NotificationService.swift     # Local notification scheduling
│   │   └── PlaidConfiguration.swift      # Firebase Cloud Function endpoints
│   │
│   ├── Views/                      # Reusable UI components + wrappers
│   │   ├── PlaidLinkView.swift     # UIViewControllerRepresentable for LinkKit
│   │   ├── SafariView.swift        # SFSafariViewController wrapper
│   │   ├── PrivacyPolicyView.swift # In-app privacy policy
│   │   └── TermsOfServiceView.swift # In-app terms of service
│   │
│   └── Utilities/
│       └── CopyBank.swift          # Centralized app copy (quotes, prompts, messages)
│
├── ShieldConfigExtension/          # App extension: shield UI customization
│   └── ShieldConfigurationProvider.swift
│
├── DeviceActivityMonitorExtension/ # App extension: device activity monitoring
│   └── DeviceActivityMonitorExtension.swift
│
├── backend/
│   └── functions/                  # Firebase Cloud Functions (Node.js)
│       ├── index.js                # createLinkToken + exchangePublicToken
│       └── package.json
│
└── Tithe.xcodeproj/               # Xcode project (3 targets)
```

## Naming Conventions

### Files
- **Screens**: `Screen{N}_{Name}.swift` for onboarding, descriptive names for post-onboarding (`DashboardView.swift`, `SettingsView.swift`)
- **Services**: `{Domain}Service.swift` (e.g., `BankConnectionService`, `DonationService`)
- **Models**: `{Entity}.swift` (e.g., `LinkedAccount`, `Charity`)
- **Views**: Descriptive name + `View.swift` for reusable components
- **Stores**: `{Entity}Store.swift` for persistence wrappers

### Types
- Views: `struct {Name}: View`
- Services: `class {Name}: ObservableObject` (singletons use `static let shared`)
- Models: `struct {Name}: Codable, Equatable` (or `Identifiable`)
- Enums: `enum {Name}: String, CaseIterable` for user-facing options

## Key Locations

| What | Where |
|------|-------|
| App entry point | `Tithe/TitheApp.swift` |
| State machine | `Tithe/OnboardingState.swift` |
| Color palette (onboarding) | `Tithe/Theme.swift` |
| Color palette (dashboard) | `Tithe/Screens/DashboardView.swift` → `DashboardColors` enum |
| All app copy | `Tithe/Utilities/CopyBank.swift` |
| Deep link handling | `Tithe/TitheApp.swift` → `handleDeepLink(_:)` |
| Backend endpoints | `Tithe/Services/PlaidConfiguration.swift` |
| Firebase functions | `backend/functions/index.js` |
| Entitlements | `Tithe/Tithe.entitlements`, `ShieldConfigExtension/*.entitlements`, `DeviceActivityMonitorExtension/*.entitlements` |

## Adding New Code

- **New screen**: Add to `Tithe/Screens/`, register in `OnboardingContainerView` if onboarding, or navigate via `NavigationLink` if post-onboarding
- **New service**: Add to `Tithe/Services/`, inject as `@StateObject` in `TitheApp` or use singleton `.shared` pattern
- **New model**: Add to `Tithe/Models/`, conform to `Codable` if persisted
- **New reusable view**: Add to `Tithe/Views/`
- **New copy**: Add to `CopyBank.swift` in appropriate section
- **All new .swift files** must be added to Xcode project via `xcodeproj` gem or manual drag — SPM not used for app code
