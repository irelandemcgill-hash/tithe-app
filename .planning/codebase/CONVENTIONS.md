# Code Conventions

## Language & Runtime

- **Swift 5.9+**, iOS 17+ minimum deployment
- **SwiftUI** exclusively — no UIKit views except bridged wrappers (`PlaidLinkView`, `SafariView`)
- **No third-party UI libraries** — all UI is custom SwiftUI

## Code Organization

### MARK Comments
Every file uses `// MARK: -` sections consistently:
```swift
// MARK: - Colors (Adaptive)
// MARK: - Body
// MARK: - Header
// MARK: - Timer Logic
// MARK: - Mock Data (Replace with persisted data)
```

### View Structure Pattern
Views follow a consistent decomposition:
```swift
struct SomeView: View {
    // Properties & state
    @EnvironmentObject var state: OnboardingState
    @State private var localState = false

    // Computed properties (colors, formatting)
    private var backgroundColor: Color { ... }

    // Body
    var body: some View { ... }

    // Extracted sub-views as computed properties
    private var headerSection: some View { ... }
    private var contentSection: some View { ... }

    // Helper functions
    private func handleAction() { ... }
}
```

### Sub-views are `private var`, not separate structs
Most section views are extracted as `private var someSection: some View` within the parent view, not as separate `struct` types. Exceptions: reusable components like `AppToggle`, `DurationPill`, `CharityRow` in Screen5/Screen6.

## State Management

### Injection Pattern
```
TitheApp (@StateObject)
  ├── OnboardingState      → .environmentObject()
  ├── BankConnectionService → .environmentObject()
  ├── DonationService      → .environmentObject()
  └── HealthKitService     → init parameter (not environmentObject)
```

### Persistence Pattern
`OnboardingState` uses `@Published` with `didSet` for UserDefaults persistence:
```swift
@Published var titheAmount: Double {
    didSet { UserDefaults.standard.set(titheAmount, forKey: Keys.titheAmount) }
}
```

Restored in `init()` — `didSet` does NOT fire during `init` in Swift, which is by design.

### Service Patterns
- **Stateful services**: `class Foo: ObservableObject` with `@Published` properties
- **Singletons**: `NotificationService.shared` — used for cross-cutting concerns
- **Stores**: Plain `struct` with `save/load/clear` methods (e.g., `LinkedAccountStore`)
- **Mock mode**: Services use `#if DEBUG` or `Mode.mock` for simulator testing

## Typography

### Two Palette Systems
1. **Onboarding** (`Theme.swift`): `TitheFont.serif()`, `TitheFont.light()`, `TitheFont.medium()`
   - Maps to system serif + system fonts with weight variants
2. **Dashboard** (`DashboardView.swift`): `.custom("CormorantGaramond-SemiBold", size:)`, `.custom("Inter-Regular", size:)`
   - Uses named custom fonts directly

### Color Systems
1. **Onboarding**: `Color.titheGreen`, `Color.titheCream`, etc. (static extensions on `Color`)
2. **Dashboard**: `DashboardColors.deepOlive`, `DashboardColors.courtGreen`, etc. (enum namespace)
3. Both support dark/light via `@Environment(\.colorScheme)`

## Error Handling

- **Services**: `@Published var error: Error?` pattern, no throws in most cases
- **Async operations**: `Task { @MainActor in ... }` for UI updates
- **Network calls**: `guard let` with early return, `try?` for non-critical failures
- **No custom error types** yet — uses string messages or optional chaining

## Animation

- Standard: `.easeInOut(duration: 0.5)` for screen transitions
- Onboarding uses fade-in on appear: `withAnimation(.easeOut(duration: 0.8).delay(0.3))`
- Selection states: `.easeInOut(duration: 0.2)` for pill/toggle interactions

## Brand Voice in Code

- Copy is centralized in `CopyBank.swift` — not inline in views
- No emojis, no em dashes, no exclamation marks
- "Higher Self" voice: composed, direct, elevating
