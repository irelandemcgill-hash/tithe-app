---
phase: 2
slug: session-data-persistence
status: draft
nyquist_compliant: true
wave_0_complete: true
created: 2026-03-22
---

# Phase 2 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | XCTest (existing TitheTests target from Phase 1) |
| **Config file** | TitheTests target in Tithe.xcodeproj |
| **Quick run command** | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing:TitheTests 2>&1 \| grep -E "(Test Suite\|Test Case\|error:)"` |
| **Full suite command** | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing:TitheTests` |
| **Estimated runtime** | ~15 seconds |

---

## Sampling Rate

- **After every task commit:** Run quick test command
- **After every plan wave:** Run full suite command
- **Before `/gsd:verify-work`:** Full suite must be green
- **Max feedback latency:** 15 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 02-01-01 | 01 | 1 | SESS-01 | unit | `xcodebuild test -only-testing:TitheTests/SessionStoreTests` | ✅ (10 tests) | ✅ green |
| 02-01-02 | 01 | 1 | SESS-02, SESS-03 | unit | `xcodebuild test -only-testing:TitheTests/SessionStoreTests` | ✅ | ✅ green |
| 02-02-01 | 02 | 1 | SESS-05 | unit | `xcodebuild test -only-testing:TitheTests/SessionPreferencesStoreTests` | ✅ (5 tests) | ✅ green |
| 02-03-01 | 03 | 2 | SESS-04 | unit | `xcodebuild test -only-testing:TitheTests/PresetStoreTests` | ✅ (3 tests) | ✅ green |
| 02-04-01 | 04 | 2 | SESS-02, SESS-03 | unit | `xcodebuild test -only-testing:TitheTests/OnboardingStoreTests` | ✅ (9 tests) | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `TitheTests/SessionStoreTests.swift` — stubs for SESS-01, SESS-02, SESS-03
- [ ] `TitheTests/SessionPreferencesStoreTests.swift` — stubs for SESS-05
- [ ] `TitheTests/PresetStoreTests.swift` — stubs for SESS-04
- [ ] `TitheTests/DashboardStatsTests.swift` — stubs for SESS-02, SESS-03

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Preset pills appear on Dashboard | SESS-04 | UI layout verification | Launch app, verify preset pills below timer ring, tap to load |
| Stats update after session completes | SESS-02, SESS-03 | Requires running actual timer | Start a 1-min session, complete it, verify stat cards update |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 15s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending

---

## Validation Audit 2026-03-28
| Metric | Count |
|--------|-------|
| Automated tests | 27 (SessionStoreTests 10 + PresetStoreTests 3 + SessionPreferencesStoreTests 5 + OnboardingStoreTests 9) |
| Manual-only items | 2 (preset pills UI, stats update after session) |
| Gaps remaining | 0 |
| Status | COMPLIANT |
