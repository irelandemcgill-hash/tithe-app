---
phase: 4
slug: focus-enforcement
status: draft
nyquist_compliant: true
created: 2026-03-24
---

# Phase 4: Focus Enforcement — Validation Strategy

## Test Framework

| Property | Value |
|----------|-------|
| Framework | XCTest (existing, iOS 17+) |
| Config | Tithe.xcodeproj scheme "TitheTests" |
| Quick run | `xcodebuild test -scheme Tithe -only-testing:TitheTests/FocusEnforcementTests -destination 'platform=iOS Simulator,name=iPhone 16e'` |
| Full suite | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16e'` |

**Note:** DeviceActivityMonitor and ManagedSettings behavior MUST be tested on physical device. Simulator cannot apply real shields.

## Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | Plan |
|--------|----------|-----------|-------------------|------|
| FOCUS-01 | FamilyActivitySelection encodes/decodes round-trip | unit | `-only-testing:TitheTests/FocusEnforcementTests/testSelectionRoundTrip` | 04-01 |
| FOCUS-01 | App Group writes blockedAppsData before startMonitoring | unit | `-only-testing:TitheTests/FocusEnforcementTests/testBlockedAppsWrittenBeforeMonitoring` | 04-01 |
| FOCUS-04 | checkEarlyExitFlag() transitions to Gate 2 when flag true | unit | `-only-testing:TitheTests/FocusEnforcementTests/testEarlyExitFlagDetected` | 04-02 |
| FOCUS-04 | App Group flag cleared after Gate 2 decision | unit | `-only-testing:TitheTests/FocusEnforcementTests/testEarlyExitFlagCleared` | 04-02 |
| FOCUS-05 | Strike count increments on permission check failure | unit | `-only-testing:TitheTests/FocusEnforcementTests/testStrikeIncrement` | 04-01 |
| FOCUS-05 | After 3 strikes membership revoked + consequence triggered | unit | `-only-testing:TitheTests/FocusEnforcementTests/testThirdStrikeRevokes` | 04-01 |
| FOCUS-05 | Re-auth modal on membershipRevoked launch | manual | Device test | 04-03 |
| FOCUS-01 | Shields block apps during session | manual | Physical device smoke test | 04-02 |

## Sampling Rate

- **Per task commit:** FocusEnforcementTests only
- **Per wave merge:** Full test suite
- **Phase gate:** Full suite green + manual device smoke test

## Wave 0 Gaps

- [ ] `TitheTests/FocusEnforcementTests.swift` — unit tests for FOCUS-01, FOCUS-04, FOCUS-05
- [ ] `FocusAuthorizationService` mock protocol for testability
- [ ] `AppGroup.Keys` additions for Phase 4 keys

---

## Validation Audit 2026-03-28
| Metric | Count |
|--------|-------|
| Automated tests | 8 (FocusEnforcementTests: selection round-trip, blocked apps write, early exit flag, flag cleared, strike increment, third strike revokes, + 2 supporting) |
| Manual-only items | 2 (shields block apps on device, re-auth modal on 3 strikes) |
| Gaps remaining | 0 automatable gaps |
| Status | COMPLIANT |
