---
name: release-build-driving
description: How to drive and inspect a Release (no DEBUG hooks) Tithe build on the simulator — AX tapping by label, reading app state, log pitfalls, shared-Simulator hazard
metadata:
  type: reference
---

Learned 2026-09-19 walking the Release + REDESIGN_ENABLED build on lane sim `tithe-p3-sim` (21BBED78). Re-verify before relying on any of it.

**Tapping without DEBUG hooks.** No idb / cliclick / axe / pyobjc on this Mac. What works: AppleScript + System Events against the Simulator window. The window has a child with subrole `iOSContentGroup` that exposes the iOS accessibility tree (labels, frames). Find an `AXButton` by `description` recursively and `perform action "AXPress"`. `entire contents` returns nothing useful; recurse over `UI elements`. A full dump takes 5-10s.

**ALWAYS address the window by name, never `window 1`.** Other agents boot their own simulators mid-run (an `xcodebuild test` on iPhone 17 Pro E8ABAB3C appeared during this walk), a second Simulator window becomes `window 1`, and your dump/press silently targets THEIR app. Symptom: the tree "jumps back" to an earlier screen and coordinates shift. Use `first window whose name starts with "tithe-p3-sim"`. Screenshots by UDID are unaffected.

**Put the hard rules in the press helper** (refuse labels matching apple / sign in / subscribe / purchase / plaid / link / bank / transfer / donate / pay). Do not hand-bypass it: the harness permission layer denies that, correctly. If a guarded control is local-state-only, describe it from code instead.

**Reading app state:** `xcrun simctl spawn <udid> defaults read <bundle>` reads the sim's GLOBAL domain, not the app sandbox — it will say a key is absent when it is present. Read `$(simctl get_app_container <udid> <bundle> data)/Library/Preferences/<bundle>.plist` with `plutil -p`.

**Logs:** `log stream --predicate 'subsystem CONTAINS "tithe"'` captured nothing; the Release app emitted zero lines under `com.takeyourtithe.tithe` pre-sign-in, and several launch services log only on failure (LaunchConfig success is visible only as the cached `launchConfig.savingsEnabled` key). Use retrospective `log show --last Nm --info --debug --predicate 'process == "Tithe"'`. A true first launch logs ~450 CoreData `Error` lines (App Group `Application Support` dir missing, then recovered) — noise, confirm `default.store` exists.

**Route facts (verify in `OnboardingState.nextScreen(after:)`):** sign-in comes BEFORE familyControls/appSelection (D14); `.intent` is skipped; manifesto Skip goes to beat 5; onboarding position resets to beat 1 on relaunch before sign-in. So a Release sim walk ends at sign-in with ~22 screens. See [[text-size-cap]].

**zsh:** a bare `======` separator in a loop aborts it; put multi-step loops in a bash script file.
