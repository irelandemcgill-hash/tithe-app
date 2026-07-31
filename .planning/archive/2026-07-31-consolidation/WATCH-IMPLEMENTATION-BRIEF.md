# Apple Watch — implementation-ready brief
*2026-07-06 · conditional check: no `TitheWatch` target exists in Tithe.xcodeproj (verified) → per the standing decision (NORTH-STAR-SYNTHESIS §2, Path B), this is the build-ready brief, not the build.*

## The 2-minute founder action that opens the track
Xcode → File → New → Target → **Watch App for iOS App** → Product Name `TitheWatch` → bundle id `com.takeyourtithe.tithe.watchkitapp` → Interface SwiftUI, "Watch App" (not legacy WatchKit) → Finish. Commit the generated shell untouched. Everything below is then eng-autonomous.

## What gets built inside the shell (vision §5: "presence on the wrist")

**1. The session, on the wrist.**
- `WatchSessionBridge` (phone side): `WCSession` activation in a small service owned by `TitheApp`; publishes `SessionService.phase` transitions + the stake line via `updateApplicationContext` (survives the watch being asleep; last-writer-wins is exactly right for phase state). The existing single-seam pattern extends: `syncPlatformSurfaces` gains one call.
- Watch app: mirrors phase → a single screen that is either *ready* (Begin, duration pills 15/25/45) or *held* (the countdown, the stake line in clear register, no pause button — a commitment doesn't pause). Start requests flow watch→phone via `sendMessage` with a `transferUserInfo` fallback; the PHONE remains the source of truth and the only session starter (the watch requests, the phone commits — keeps every existing invariant, shields, and App Group write on one device).
- The stake on the wrist: the same composed consequence line the Live Activity uses (`SessionLiveActivityController.currentConsequenceLine()` — move to a shared composer when this lands).

**2. The wellbeing consequence, completed from the wrist.**
- The watch reads its own HealthKit (steps/active-calories/exercise-minutes live on the watch first) and shows ring-style progress against the fitness goal keys already in the App Group contract (`tithe.fitness.*` — mirror the values into `applicationContext` from the phone, since extensions' App Group ≠ watch storage).
- Completion still adjudicated by the phone's `FitnessConsequenceService` (single adjudicator, no divergence); the watch is a live progress surface + a place the workout is *felt*, not a second judge.

**3. Complications / watch face.**
- One `WidgetKit` accessory family set (the watch shares the WidgetKit stack `TitheWidgets` already uses): corner/circular = hours-reclaimed number; rectangular = in-session countdown when active. Reuses the Ledger snapshot keys — but note the watch cannot read the iOS App Group; the complication data flows via `applicationContext` into the watch app's own defaults. Budget a thin `WatchLedgerStore`.

**4. Explicit refusals (restraint on a 40mm canvas):** no notifications from the watch, no haptic nudges mid-session, no rings-style celebration, no standalone-watch sessions in v1 (phone-adjudicated only), no complications that badge or count down when no session exists.

## Build sequence (one eng day + QA, after the shell exists)
1. Shell commit → bridge service + applicationContext schema (phone) → watch UI (ready/held) → start-request round trip in simulator pairs.
2. Fitness progress mirror + watch HealthKit read (device-only QA — sim HealthKit on watch is unreliable).
3. Complications + Ledger mirror.
4. Device QA pass (pairing, background delivery, session survives watch reboot) — folds into the founder's Phase 8/9 hardware runbook.

## Risks to hold
- WCSession delivery is best-effort when the watch app isn't installed/running — the phone must never *depend* on the watch (it doesn't; the watch is a mirror with a request channel).
- watchOS HealthKit permissions are a separate grant — the priming copy exists (Screen10 register) but the watch ask needs its own copy line (CMO, one line).
- Target adds a second platform to every future CI/test invocation — scheme discipline (the watch scheme stays out of the `Tithe` test plan).

---

## Watch app icon — placeholder shipped, Daniel to replace (added 2026-07-06)

**Status:** the watch target now carries the existing 1024×1024 app-icon mark as a
placeholder (`TitheWatch/Assets.xcassets/AppIcon.appiconset/`) so App Store Connect
validation never blocks an upload. The mark is circular-mask-safe as-is (farthest
stroke ≈ 338px from center vs. the 512px inscribed circle).

**Handoff to Daniel — one asset:**
- 1024×1024 PNG, no alpha, sRGB.
- watchOS renders it inside a **circle** — design to the inscribed circle, not the
  square; nothing meaningful outside ~80% of the diameter (Home Screen honeycomb
  crops hard).
- Espresso ground / cream mark matches the wrist app's palette; a dedicated watch
  cut of the mark (slightly larger optical size than the iOS icon) is the usual
  move, but the iOS mark re-centered is acceptable.
- Drop-in replacement path: overwrite
  `TitheWatch/Assets.xcassets/AppIcon.appiconset/AppIcon1024.png` — no project
  changes needed.
- Not urgent for build health; upgrade whenever the Clarity/Profile handoff wraps.
