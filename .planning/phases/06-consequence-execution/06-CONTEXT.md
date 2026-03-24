# Phase 6: Consequence Execution - Context

**Gathered:** 2026-03-24
**Status:** Ready for planning

<domain>
## Phase Boundary

Wire early exit triggers to the three consequence flows (savings transfer, charity donation, fitness goal enforcement) matching the user's selected tithe method. Record every triggered consequence with date, type, amount/goal, and outcome. The ledger VIEW is Phase 7 — this phase handles the recording and the execution.

</domain>

<decisions>
## Implementation Decisions

### Savings Flow (.future method)
- Auto-transfer on confirmation — no additional tap after Gate 2 hold-to-confirm
- Plaid sandbox for v1 — Claude decides simulation level
- Bank linking is REQUIRED before selecting savings method — no "owed" state for missing bank
- Preset sessions carry their own tithe amount; quick-start sessions let user choose at setup time
- Success: branded confirmation card showing amount transferred, auto-dismiss to Dashboard after 3-4 seconds
- Claude's discretion: failure handling (queue+retry vs mark as owed), safety cap, account detail display

### Charity Flow (.cause method)
- In-app WebView (SFSafariViewController) for Every.org donation
- Charity chosen during onboarding — curated list + "Search more" via Every.org
- Auto-close WebView on Every.org callback + branded confirmation card
- Incomplete donations (user closes browser without completing) recorded as "owed/pending" in ledger
- 100% pass-through — Tithe takes no fee or markup
- Claude's discretion: charity change path (Settings), amount logic

### Fitness Consequence (.wellbeing method) — FUNDAMENTALLY DIFFERENT MODEL
- Shields CANNOT be removed by paying — the physical activity IS the consequence
- No "Take My Tithe" button on shield for fitness users — shield shows progress toward goal
- All 4 HealthKit metrics available: steps, active calories, exercise minutes, specific workout
- If no wearable detected → steps only (iPhone pedometer)
- Goal amount set during onboarding (same pattern as dollar amounts for other methods)
- Shield stays up until EITHER:
  1. The fitness goal is met (HealthKit data confirms), OR
  2. The original session timer expires naturally
- Example: 9am-5pm session, user tries Instagram at 3pm without hitting 10K steps → blocked. Either go walk or wait until 5pm.
- This makes fitness the "hardest" method — no buyout option
- Claude's discretion: HealthKit polling frequency, fitness goal UI on shield, confirmation UI

### Consequence Recording
- Record for every triggered consequence: date/time, type (savings/charity/fitness), amount or goal, outcome (completed/pending/missed/owed)
- Claude's discretion: storage mechanism (UserDefaults vs CoreData), sync strategy (local-only vs Firebase)

</decisions>

<specifics>
## Specific Ideas

- The fitness consequence model is the key differentiator — no other app ties physical activity to app unblocking
- Preset sessions carry their own tithe settings; quick-start sessions allow per-session configuration
- Every.org integration should use their widget/donate URL with pre-filled amount
- The three methods should feel consistent in confirmation UI (same branded card style) but the fitness flow is structurally different (no instant resolution — shield persists until goal met)

</specifics>

<code_context>
## Existing Code Insights

### Reusable Assets
- `DonationService.swift` (186 lines): Every.org URL generation, redirect callback handling, mock mode for DEBUG
- `HealthKitService.swift` (221 lines): Authorization, calorie queries, workout records, mock data for Simulator
- `PlaidConfiguration.swift` (32 lines): Basic config, needs expansion for transfer flow
- `EarlyExitDecisionView.swift`: Gate 2 hold-to-confirm screen — the trigger point for consequence execution
- `SessionService.confirmEarlyExit()`: The method that fires when user completes Gate 2

### Established Patterns
- `AppGroup.defaults` for cross-target UserDefaults (session state, preferences)
- `@EnvironmentObject` injection from TitheApp.swift for shared services
- Mock/live modes in services (DonationService.Mode, HealthKitService returns mock in DEBUG)
- `OnboardingStore` pattern: load/save to App Group with per-domain stores

### Integration Points
- `SessionService.confirmEarlyExit()` → needs to dispatch to correct consequence flow based on `selectedMethod`
- `OnboardingState.selectedMethod` (TitheMethod enum: .future, .cause, .wellbeing) → determines which flow fires
- `Screen5_MethodSetup.swift` → where tithe amount and method are configured during onboarding
- `ShieldConfigurationExtension` → fitness method needs different shield content (progress toward goal, not "Take My Tithe")
- `ShieldActionExtension` → fitness method needs no secondary button, or different secondary button behavior
- `DeviceActivityMonitorExtension` → fitness method's `intervalDidEnd` should auto-clear shields AND fitness goal tracking

</code_context>

<deferred>
## Deferred Ideas

- Consequence escalation (amount increases with consecutive early exits) — CONS-V2-02
- Plaid production transfers (Auth + Transfer products) — CONS-V2-01
- Consequence history ledger VIEW — Phase 7 (CONS-06)
- Cloud sync for consequence records — evaluate for v2

</deferred>

---

*Phase: 06-consequence-execution*
*Context gathered: 2026-03-24*
