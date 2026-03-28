---
phase: 1
slug: app-group-infrastructure
status: draft
nyquist_compliant: false
wave_0_complete: true
created: 2026-03-22
---

# Phase 1 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | XCTest (built into Xcode) |
| **Config file** | none — Wave 0 creates TitheTests target |
| **Quick run command** | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing:TitheTests 2>&1 \| grep -E "(Test Suite|Test Case|error:)"` |
| **Full suite command** | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing:TitheTests` |
| **Estimated runtime** | ~10 seconds |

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
| 01-01-01 | 01 | 0 | — | setup | Create TitheTests target | ✅ | ✅ green |
| 01-02-01 | 02 | 1 | INFRA-01 | unit | `xcodebuild test -only-testing:TitheTests/AppGroupTests` | ✅ (10 tests) | ✅ green |
| 01-02-02 | 02 | 1 | INFRA-01 | unit | (covered by AppGroupTests) | ✅ | ✅ green |
| 01-03-01 | 03 | 1 | INFRA-02 | unit | `xcodebuild test -only-testing:TitheTests/ProtectedDataGuardTests` | ✅ (7 tests) | ✅ green |
| 01-04-01 | 04 | 2 | INFRA-01 | unit | `xcodebuild test -only-testing:TitheTests/MigrationTests` | ✅ (15 tests) | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `TitheTests/` — XCTest target added to Xcode project
- [ ] `TitheTests/AppGroupStoreTests.swift` — stubs for INFRA-01
- [ ] `TitheTests/ProtectedDataGuardTests.swift` — stubs for INFRA-02
- [ ] `TitheTests/MigrationTests.swift` — stubs for migration verification

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Extension reads App Group value | INFRA-01 | Extensions can't be unit tested in Simulator | Deploy to physical device, verify ShieldConfigExtension reads session state written by main app |
| Reboot data preservation | INFRA-02 | Requires actual device reboot | Write session data, reboot device, verify data intact on relaunch |

---

## Validation Sign-Off

- [ ] All tasks have automated verify or Wave 0 dependencies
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
| Automated tests | 32 (AppGroupTests 10 + ProtectedDataGuardTests 7 + MigrationTests 15) |
| Manual-only items | 2 (extension reads App Group, reboot persistence) |
| Gaps remaining | 0 automatable gaps |
| Status | PARTIAL (manual device tests outstanding) |
