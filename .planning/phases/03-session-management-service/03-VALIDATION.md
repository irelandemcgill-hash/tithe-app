---
phase: 03
slug: session-management-service
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-03-23
---

# Phase 03 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | XCTest (existing TitheTests target from Phase 1-2) |
| **Config file** | Tithe.xcodeproj (test target already configured) |
| **Quick run command** | `xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16e' -only-testing:TitheTests 2>&1 \| grep -E "(Test Suite|Executed|error:)"` |
| **Full suite command** | `xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16e' 2>&1 \| grep -E "(Test Suite|Executed|error:)"` |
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
| 03-01-01 | 01 | 1 | LIFE-01, LIFE-02 | unit | `xcodebuild test ...` | ❌ W0 | ⬜ pending |
| 03-01-02 | 01 | 1 | LIFE-01 | manual | Simulator flow test | N/A | ⬜ pending |
| 03-02-01 | 02 | 1 | LIFE-01 | manual | Simulator visual test | N/A | ⬜ pending |
| 03-03-01 | 03 | 2 | LIFE-01, LIFE-04 | unit+manual | `xcodebuild test ...` + Simulator | ❌ W0 | ⬜ pending |
| 03-03-02 | 03 | 2 | LIFE-03 | unit | `xcodebuild test ...` | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `TitheTests/SessionServiceTests.swift` — stubs for reconcile(), state transitions, timer lifecycle
- [ ] Tests for wall-clock persistence: write scheduledEnd, reconcile with mock Date, verify state transition

*Existing test infrastructure from Phase 1-2 covers framework setup.*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| End-to-end flow on Simulator | LIFE-01 | UI navigation flow requires Simulator | Dashboard → tap Begin → Setup screen → Start → Active Session → timer completes → success |
| Background/foreground resume | LIFE-02 | Requires Simulator background/foreground cycle | Start session → Cmd+Shift+H → wait → reopen → timer shows correct remaining |
| Force-kill resume | LIFE-02 | Requires Simulator app termination | Start session → stop app → relaunch → session resumes with correct time |
| Timer reaches zero visually | LIFE-04 | Visual transition requires Simulator | Set 1-min session → wait → verify success state appears automatically |
| 7-second hold-to-confirm | LIFE-01 | Gesture timing requires Simulator | Tap "Take Your Tithe" → hold button → verify progress + cancel on early release |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 15s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
