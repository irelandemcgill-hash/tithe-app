---
phase: 10
slug: scheduled-sessions-calendar
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-04-07
---

# Phase 10 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | XCTest (existing TitheTests target) |
| **Config file** | Tithe.xcodeproj (shared scheme `Tithe`) |
| **Quick run command** | `xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,name=iPhone 16" -only-testing:TitheTests/ScheduleServiceTests -only-testing:TitheTests/CalendarServiceTests` |
| **Full suite command** | `xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,name=iPhone 16"` |
| **Estimated runtime** | ~30 seconds |

---

## Sampling Rate

- **After every task commit:** Run quick command (ScheduleServiceTests + CalendarServiceTests)
- **After every plan wave:** Run full suite command
- **Before `/gsd:verify-work`:** Full suite must be green
- **Max feedback latency:** 30 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 10-01-01 | 01 | 1 | SCHED-01, SCHED-02 | unit | `xcodebuild test ... -only-testing:TitheTests/ScheduleServiceTests/testScheduleCreation` | ❌ W0 | ⬜ pending |
| 10-01-02 | 01 | 1 | SCHED-03 | unit | `xcodebuild test ... -only-testing:TitheTests/ScheduleServiceTests/testWeeklyScheduleComponents` | ❌ W0 | ⬜ pending |
| 10-01-03 | 01 | 1 | SCHED-04 | unit | `xcodebuild test ... -only-testing:TitheTests/ScheduleServiceTests/testQuickFocusAdHoc` | ❌ W0 | ⬜ pending |
| 10-02-01 | 02 | 1 | SCHED-04 | manual | Scroll wheel picker visual verification | N/A | ⬜ pending |
| 10-03-01 | 03 | 2 | SCHED-01, SCHED-02 | manual | Schedule CRUD UI visual verification | N/A | ⬜ pending |
| 10-04-01 | 04 | 2 | CAL-01 | unit | `xcodebuild test ... -only-testing:TitheTests/CalendarServiceTests/testPermissionGating` | ❌ W0 | ⬜ pending |
| 10-04-02 | 04 | 2 | CAL-02 | unit | `xcodebuild test ... -only-testing:TitheTests/CalendarServiceTests/testProxyRoundTrip` | ❌ W0 | ⬜ pending |
| 10-04-03 | 04 | 2 | CAL-03 | unit | `xcodebuild test ... -only-testing:TitheTests/CalendarServiceTests/testPriorityGuard` | ❌ W0 | ⬜ pending |
| 10-04-04 | 04 | 2 | CAL-04 | unit | `xcodebuild test ... -only-testing:TitheTests/CalendarServiceTests/testReschedule` | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `TitheTests/ScheduleServiceTests.swift` — stubs for SCHED-01, SCHED-02, SCHED-03, SCHED-04
- [ ] `TitheTests/CalendarServiceTests.swift` — stubs for CAL-01, CAL-02, CAL-03, CAL-04
- [ ] Mock protocols for `DeviceActivityCenter` and `EKEventStore` (non-Sendable; protocol wrapper pattern)

*Existing test infrastructure (TitheTests target, XCTest) covers framework needs.*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Scroll wheel duration picker renders correctly | SCHED-04 | SwiftUI visual component | Launch app, verify wheel on Dashboard |
| ScheduleEditorView CRUD flow | SCHED-01, SCHED-02 | Multi-screen navigation | Create/edit/delete schedule in Settings |
| EventKit permission prompt appears | CAL-01 | System dialog, not testable programmatically | Toggle calendar in Settings, verify prompt |
| BGAppRefreshTask fires in background | CAL-04 | Requires device background execution | Set schedule, background app, verify rescan |

---

## Validation Sign-Off

- [ ] All tasks have automated verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 30s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
