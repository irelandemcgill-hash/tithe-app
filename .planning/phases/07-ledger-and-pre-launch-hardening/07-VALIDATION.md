---
phase: 07
slug: ledger-and-pre-launch-hardening
status: complete
nyquist_compliant: true
created: 2026-03-25
---

# Phase 07: Ledger and Pre-Launch Hardening - Validation

**Created:** 2026-03-25
**Source:** 07-RESEARCH.md Validation Architecture section

---

## Test Framework

| Property | Value |
|----------|-------|
| Framework | XCTest (native) |
| Config file | Tithe.xcodeproj (scheme: TitheTests) |
| Quick run command | `xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,name=iPhone 16" -only-testing:TitheTests/KeychainServiceTests 2>&1 \| tail -20` |
| Full suite command | `xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,name=iPhone 16" 2>&1 \| tail -40` |

## Phase Requirements to Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| CONS-06 | LedgerView shows all ConsequenceRecords grouped by date | unit (view model logic) | `xcodebuild test ... -only-testing:TitheTests/LedgerViewTests` | Wave 0 |
| INFRA-03 | KeychainService save/load/clear cycle | unit | `xcodebuild test ... -only-testing:TitheTests/KeychainServiceTests` | Wave 0 |
| INFRA-03 | LinkedAccountStore migrates from App Group to Keychain on first load | unit | `xcodebuild test ... -only-testing:TitheTests/LinkedAccountStoreTests` | Wave 0 |
| INFRA-04 | Review notes document exists and contains required sections | manual | n/a -- document review | N/A |

## Sampling Rate

- **Per task commit:** `xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,name=iPhone 16" -only-testing:TitheTests/KeychainServiceTests -only-testing:TitheTests/LinkedAccountStoreTests 2>&1 | tail -20`
- **Per wave merge:** Full suite
- **Phase gate:** Full suite green before `/gsd:verify-work`

## Wave 0 Gaps

- [ ] `TitheTests/KeychainServiceTests.swift` -- covers INFRA-03 save/load/clear/overwrite
- [ ] `TitheTests/LinkedAccountStoreTests.swift` -- covers INFRA-03 migration (App Group to Keychain) and clear on Keychain path
- [ ] `TitheTests/LedgerViewTests.swift` -- covers CONS-06 grouping logic (groupedRecords computed property), empty state, and row formatting helpers

Note: `ConsequenceStoreTests.swift` already exists and covers `ConsequenceStore` -- `LedgerView` tests only need to cover the grouping/formatting logic, not persistence.

---

## Validation Audit 2026-03-28
| Metric | Count |
|--------|-------|
| Automated tests | 16 (KeychainServiceTests 5 + LinkedAccountStoreTests 5 + LedgerViewTests 6) |
| Manual-only items | 1 (review notes document exists) |
| Gaps remaining | 0 automatable gaps |
| Status | COMPLIANT |
