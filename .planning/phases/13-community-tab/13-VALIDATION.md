---
phase: 13
slug: community-tab
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-04-09
---

# Phase 13 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | XCTest (existing TitheTests target) |
| **Config file** | Xcode project — TitheTests target |
| **Quick run command** | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:TitheTests/CommunityServiceTests` |
| **Full suite command** | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16 Pro'` |
| **Estimated runtime** | ~45 seconds |

---

## Sampling Rate

- **After every task commit:** Run `xcodebuild test -scheme Tithe -only-testing TitheTests/CommunityServiceTests`
- **After every plan wave:** Run `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16 Pro'`
- **Before `/gsd:verify-work`:** Full suite must be green
- **Max feedback latency:** 45 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 13-00-01 | 00 | 0 | COMM-01, COMM-02, COMM-03, COMM-05 | stub | `xcodebuild test -only-testing TitheTests/CommunityServiceTests -only-testing TitheTests/CommunityModelsTests` | 13-00-PLAN.md creates | ⬜ pending |
| 13-01-01 | 01 | 1 | COMM-01, COMM-04 | manual | Firebase Console Rules Playground | N/A | ⬜ pending |
| 13-02-01 | 02 | 1 | COMM-02, COMM-05 | unit | `xcodebuild test -only-testing TitheTests/CommunityServiceTests -only-testing TitheTests/CommunityModelsTests` | W0 | ⬜ pending |
| 13-03-01 | 03 | 2 | COMM-01, COMM-02, COMM-05 | unit | `xcodebuild test -only-testing TitheTests/CommunityServiceTests` | W0 | ⬜ pending |
| 13-04-01 | 04 | 3 | COMM-03 | unit | `xcodebuild test -only-testing TitheTests/CommunityServiceTests` | W0 | ⬜ pending |
| 13-05-01 | 05 | 4 | ALL | checkpoint | Visual QA | N/A | ⬜ pending |

*Status: ⬜ pending / ✅ green / ❌ red / ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `TitheTests/CommunityServiceTests.swift` — stubs for COMM-01 (stats parsing), COMM-02 (friends sorted), COMM-03 (invite token parsing), COMM-05 (listener cleanup)
- [ ] `TitheTests/CommunityModelsTests.swift` — CommunityStats + FriendStatus parsing from mock Firestore data

**Wave 0 plan:** `13-00-PLAN.md` (wave 0, no dependencies)

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Firestore security rules deny client isInSession write | COMM-04 | Requires Firestore Rules Playground | Firebase Console -> Rules Playground -> simulate client write with isInSession field -> verify DENIED |
| Universal Link opens app from Safari | COMM-03 | Requires real device + domain | Open tithe.app/invite/test-token in Safari -> verify app opens |
| AASA file served with correct Content-Type | COMM-03 | Requires curl/swcutil validation | `curl -I https://tithe.app/.well-known/apple-app-site-association` -> verify application/json |
| Breathing glow animation | COMM-01 | Visual verification | Open Community tab -> verify pulsing glow on live member count |
| Tab bar dot indicator | COMM-02 | Visual verification | Have a friend start a session -> verify green dot appears on Community tab |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 45s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
