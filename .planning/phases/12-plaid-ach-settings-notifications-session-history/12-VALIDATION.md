---
phase: 12
slug: plaid-ach-settings-notifications-session-history
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-04-09
---

# Phase 12 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | XCTest (Xcode built-in) |
| **Config file** | none — scheme-based |
| **Quick run command** | `xcodebuild test -scheme Tithe -only-testing TitheTests/NotificationServiceTests` |
| **Full suite command** | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17 Pro'` |
| **Estimated runtime** | ~45 seconds |

---

## Sampling Rate

- **After every task commit:** Run `xcodebuild test -scheme Tithe -only-testing TitheTests/{relevant_test_target}`
- **After every plan wave:** Run `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17 Pro'`
- **Before `/gsd:verify-work`:** Full suite must be green
- **Max feedback latency:** 45 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 12-01-01 | 01 | 1 | SETT-03 | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SavingsConsequenceServiceTests` | ❌ W0 | ⬜ pending |
| 12-01-02 | 01 | 1 | SETT-03 | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SavingsConsequenceServiceTests` | ❌ W0 | ⬜ pending |
| 12-02-01 | 02 | 1 | SETT-01 | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SettingsViewTests` | ❌ W0 | ⬜ pending |
| 12-02-02 | 02 | 1 | SETT-01 | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SettingsViewTests` | ❌ W0 | ⬜ pending |
| 12-03-01 | 03 | 1 | SETT-02 | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/NotificationServiceTests` | ✅ (extend) | ⬜ pending |
| 12-03-02 | 03 | 1 | SETT-02 | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/NotificationServiceTests` | ✅ (extend) | ⬜ pending |
| 12-04-01 | 04 | 2 | DATA-04 | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SessionHistoryTests` | ❌ W0 | ⬜ pending |
| 12-04-02 | 04 | 2 | DATA-04 | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/MigrationTests` | ✅ (extend) | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `TitheTests/SavingsConsequenceServiceTests.swift` — stubs for SETT-03 (ACH transfer, POA)
- [ ] `TitheTests/SettingsViewTests.swift` — stubs for SETT-01 (Settings UI assertions)
- [ ] `TitheTests/SessionHistoryTests.swift` — stubs for DATA-04 (pagination, date grouping)

*Existing infrastructure covers NotificationServiceTests and MigrationTests.*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Plaid Link flow completes in sandbox | SETT-03 | Requires Plaid SDK UI interaction | Open Settings → Your Tithe → Link Account → complete sandbox flow |
| Session History visual layout | DATA-04 | Visual/brand verification | Navigate to Settings → Session History → verify date grouping, summary banner, tap-to-expand |
| Notification delivery timing | SETT-02 | Requires real notification scheduling | Schedule a focus session, verify 5-min reminder fires. Complete session, verify summary fires |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 45s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
