# Phase 1: App Group Infrastructure - Context

**Gathered:** 2026-03-22
**Status:** Ready for planning

<domain>
## Phase Boundary

Build the shared App Group state layer and protected data guard so the main app, DeviceActivityMonitorExtension, and ShieldConfigurationExtension can all safely read and write cross-process state. This is pure infrastructure — no UI changes, no new features.

</domain>

<decisions>
## Implementation Decisions

### Claude's Discretion — Best Practices

User defers all four gray areas to Claude's best judgment with the goal of optimal outcomes. The following guardrails apply:

**Key design pattern:**
- Decide between extending the existing per-domain store pattern (LinkedAccountStore, DonationService store) or creating a unified AppGroupStore
- Whichever approach: eliminate raw string literals for keys — use typed constants shared across all targets
- The existing LinkedAccountStore at `Tithe/Services/LinkedAccountStore.swift` is the proven reference pattern

**Migration strategy:**
- OnboardingState currently persists to `UserDefaults.standard` (not the App Group container)
- Session-relevant data (isOnboardingComplete, selectedMethod, titheAmount, benchmarks) needs to be readable by extensions
- Choose the safest migration path — silent migration on first launch is preferred over requiring users to re-onboard
- Preserve all existing user data during migration

**Data boundaries:**
- Extensions only need session-relevant state (active session config, blocked apps, tithe method/amount)
- Onboarding UI state (currentScreen), preview preferences, and notification settings can stay in standard UserDefaults
- The App Group container should be lean — only what extensions actually read

**Protected data guard:**
- Implement `isProtectedDataAvailable` check to prevent UserDefaults returning zeros after device reboot before first unlock
- Guard scope: at minimum, protect all App Group writes; ideally guard reads too so the app doesn't display stale defaults
- Research confirmed this is a real iOS 17+ issue that silently destroys data

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `LinkedAccountStore` (`Tithe/Services/LinkedAccountStore.swift`): Working App Group store with save/load/clear pattern using JSONEncoder. Reference implementation for any new stores.
- `DonationService` store (lines 130-166 of `Tithe/Services/DonationService.swift`): Second App Group store with same suite name, stores selected charity.

### Established Patterns
- App Group suite name: `"group.com.takeyourtithe.tithe"` — hardcoded in LinkedAccountStore and DonationService
- Persistence: `@Published var ... { didSet { UserDefaults.standard.set(...) } }` pattern in OnboardingState
- Services as `ObservableObject` with `@Published` properties
- `// MARK: -` section organization in all files

### Integration Points
- `OnboardingState.init()` — reads from UserDefaults.standard on launch (migration point)
- `TitheApp.swift` — creates all @StateObject services (protected data guard entry point)
- All 3 entitlements files already declare `group.com.takeyourtithe.tithe`
- `ShieldConfigurationProvider.swift` and `DeviceActivityMonitorExtension.swift` — stub extensions that will need to read from App Group

</code_context>

<specifics>
## Specific Ideas

No specific requirements — defer to best practices for iOS App Group shared state patterns. The only hard constraint is that existing user data must not be lost during migration.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope.

</deferred>

---

*Phase: 01-app-group-infrastructure*
*Context gathered: 2026-03-22*
