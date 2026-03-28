---
phase: 06
slug: consequence-execution
status: complete
nyquist_compliant: true
created: 2026-03-25
---

# Phase 6: Consequence Execution - Validation

**Created:** 2026-03-25
**Source:** Extracted from 06-RESEARCH.md Validation Architecture section

---

## Test Framework

| Property | Value |
|----------|-------|
| Framework | XCTest (existing TitheTests target) |
| Config file | Xcode project (no separate config file) |
| Quick run command | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing TitheTests/ConsequenceServiceTests -only-testing TitheTests/ConsequenceStoreTests 2>&1 \| tail -20` |
| Full suite command | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17 Pro' 2>&1 \| tail -30` |

## Phase Requirements to Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| CONS-01 | Savings: `ConsequenceService.trigger(.future, ...)` calls `SavingsConsequenceService.initiateTransfer()`; mock mode returns success without network | unit | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing TitheTests/ConsequenceServiceTests` | Wave 0 (Plan 01) |
| CONS-01 | Savings: ConsequenceRecord written with `.completed` on mock success | unit | same | Wave 0 (Plan 01) |
| CONS-01 | Savings: ConsequenceRecord written with `.owed` on mock failure | unit | same | Wave 0 (Plan 01) |
| CONS-01 | Savings: `triggerSavings()` checks LinkedAccountStore for linked account; if none, records `.owed` and aborts | unit | same | Wave 0 (Plan 01) |
| CONS-02 | Charity: `ConsequenceService.trigger(.cause, ...)` sets `donationService.donationState == .donating` | unit | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing TitheTests/ConsequenceServiceTests` | Wave 0 (Plan 01) |
| CONS-02 | Charity: `handleDonationComplete()` writes ConsequenceRecord with `.completed` | unit | same | Wave 0 (Plan 01) |
| CONS-02 | Charity: `handleDonationExit()` writes ConsequenceRecord with `.owed` | unit | same | Wave 0 (Plan 01) |
| CONS-03 | Fitness: `trigger(.wellbeing, ...)` starts polling loop; goal-not-met means shields remain (state is `.fitnessConsequenceActive`) | unit | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing TitheTests/FitnessConsequenceTests` | Wave 0 (Plan 03) |
| CONS-03 | Fitness: mock HealthKit goal met produces ConsequenceRecord `.completed`, phase `.fitnessConsequenceCompleted` | unit | same | Wave 0 (Plan 03) |
| CONS-03 | Fitness: scheduledEnd passed produces ConsequenceRecord `.expired`, phase `.fitnessConsequenceExpired` | unit | same | Wave 0 (Plan 03) |
| CONS-04 | Dispatch uses `OnboardingState.selectedMethod` — `.future` routes to savings, `.cause` to charity, `.wellbeing` to fitness | unit | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing TitheTests/ConsequenceServiceTests` | Wave 0 (Plan 01) |
| CONS-05 | `ConsequenceStore.append()` persists record; `loadAll()` returns it | unit | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing TitheTests/ConsequenceStoreTests` | Wave 0 (Plan 01) |
| CONS-05 | Multiple records accumulate correctly | unit | same | Wave 0 (Plan 01) |

## Sampling Rate

- **Per task commit:** `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing TitheTests/ConsequenceServiceTests -only-testing TitheTests/ConsequenceStoreTests 2>&1 | tail -20`
- **Per wave merge:** Full suite — all TitheTests
- **Phase gate:** Full suite green before `/gsd:verify-work`

## Wave 0 Test Gaps

- [ ] `TitheTests/ConsequenceServiceTests.swift` — covers CONS-01, CONS-02, CONS-04 (created in Plan 01)
- [ ] `TitheTests/FitnessConsequenceTests.swift` — covers CONS-03 (created in Plan 03)
- [ ] `TitheTests/ConsequenceStoreTests.swift` — covers CONS-05 (created in Plan 01)
- [ ] `TitheTests/HealthKitServiceTests.swift` — covers new step/exercise minute query methods (created in Plan 01)

---

*Phase: 06-consequence-execution*
*Validation plan created: 2026-03-25*

---

## Validation Audit 2026-03-28
| Metric | Count |
|--------|-------|
| Automated tests | 33 (ConsequenceServiceTests 9 + ConsequenceStoreTests 7 + FitnessConsequenceTests 8 + HealthKitServiceTests 9) |
| Manual-only items | 0 |
| Gaps remaining | 0 |
| Status | COMPLIANT |
