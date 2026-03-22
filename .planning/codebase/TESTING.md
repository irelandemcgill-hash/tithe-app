# Testing

## Current State

**No tests exist.** The project has zero test files — no unit tests, no UI tests, no integration tests.

## Test Targets

The Xcode project does not include dedicated test targets (no `TitheTests/` or `TitheUITests/` directories).

## Mock Infrastructure

While no formal tests exist, the codebase has mock-mode support built into services that could support testing:

### BankConnectionService
- `Mode` enum: `.mock` (default in DEBUG) vs `.live`
- `shouldFailMock` flag for simulating failures
- Mock flow returns a fake Chase Checking account after 1.5s delay

### DonationService
- `Mode` enum: `.mock` vs `.live`
- Mock donation simulates 2s async delay, returns success

### HealthKitService
- `#if DEBUG` returns sample data (8,432 steps, 245 calories, sample workouts)
- Production path uses real HKHealthStore queries

### NotificationService
- Singleton with `@Published var isAuthorized` — can be observed in tests
- No mock mode, but stateless scheduling methods

## Coverage Gaps

| Area | Risk | Priority |
|------|------|----------|
| OnboardingState persistence | Values silently lost on edge cases | High |
| Service mock/live mode switching | Could hit production APIs in DEBUG | High |
| Model encoding/decoding (Charity, LinkedAccount) | Codable conformance untested | Medium |
| Deep link handling | Malformed URLs unhandled | Medium |
| HealthKit authorization flow | Auth state not tested | Medium |
| Screen navigation flow | Onboarding sequence integrity | Low |
| Timer accuracy in DashboardView | Timer drift unverified | Low |

## Recommendations

1. **Add XCTest target** to Xcode project
2. **Priority tests**: OnboardingState persistence round-trip, Codable model encoding, BankConnectionService state machine
3. **Leverage existing mock modes** — services already support dependency injection patterns via `Mode` enum
4. **SwiftUI previews** serve as informal visual tests — each screen has `#Preview` blocks (though DashboardView preview is missing an environmentObject injection)
