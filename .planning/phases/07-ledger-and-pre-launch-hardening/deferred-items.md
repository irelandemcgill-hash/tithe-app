# Deferred Items — Phase 07

## Pre-existing Test Failures (out of scope for 07-01)

**File:** TitheTests/ConsequenceServiceTests.swift

**Failures (all in same test run, count as 1 xcodebuild failure):**
- `testTriggerFutureRoutsToSavings` — savingsCallCount = 0 expected 1
- `testTriggerCauseRoutsToCharity` — charityCallCount = 0 expected 1
- `testTriggerWellbeingRoutsToFitness` — fitnessCallCount = 0 expected 1
- `testTriggerFutureCreatesRecordInStore` — store is empty after trigger
- `testLastOutcomeUpdatesAfterTrigger` — crashes with Index out of range
- `testLastOutcomeIsOwedForNilMethod` — lastOutcome = nil

**Root cause:** ConsequenceService likely needs the dedup guard or session ID logic that was added in 06-03 to work correctly, and the test fixtures don't reflect that. Not caused by 07-01 changes.

**Discovered:** Phase 07-01 (Task 2 regression check)
**Impact:** Does not affect 07-01 deliverables. Should be investigated and fixed in Phase 07-04 (Pre-launch hardening) or as part of a dedicated fix plan.
