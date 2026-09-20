---
name: release-config-gaps-hidden-by-debug
description: Readiness audits must trace Release-only branches (#if DEBUG / #else, .mock vs .live, simulator-only gates); green Debug gates and sim passes never exercise them
metadata:
  type: feedback
---

When auditing launch readiness, grep for `#if DEBUG`, `targetEnvironment(simulator)` and mode defaults in services, and read the Release arm. Do not treat a green ship check or a device pass on a Debug build as evidence for Release behaviour.

**Why:** on 2026-09-18 three launch-relevant facts were invisible to every gate because they live only in Release or on hardware: the bank service defaults to `.mock` in Debug and `.live` in Release, and the live link path is gated on a function that is a hard `return false` since Dwolla was retired; `SessionSetupView.canStart` skips the apps gate on the simulator; the redesign flag is Debug-only. A status doc had also mis-attributed the link failure to "backend cutover" when the false is client-side, and said two staged patches "apply clean" when `git apply --check` now fails.

**Second instance, 2026-09-19:** `HealthKitService` gates every read on `#if DEBUG` (not simulator-only), so a Debug build on a PHONE shows mock Health data. The founder's device pass recorded "377 calories" as proof Health was authorised; it was the mock's second tick (347 + 30). Meanwhile the app has never carried the HealthKit entitlement, which no gate checks. A device pass on a Debug build is not hardware evidence for any service with a DEBUG arm, and "real data seen on device" claims in QA docs need the mock values ruled out.

**How to apply:** compare the entitlements file (and a signed build's `Tithe.app.xcent` in DerivedData, readable without building) against every linked capability framework. For any "staged proposal applies clean" claim, run `git apply --check` (read-only). For any "fixed at cutover" claim, find the client call and confirm the failure is actually server-side. Borrowed briefs can be wrong too: the 2026-09-18 brief said a flagged Release build could not link or buy; the code falls back to the shipped screens. Say so in the report. Related: [[launch-deadline-2026-09-28]].
