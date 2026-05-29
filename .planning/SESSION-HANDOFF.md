# Session Handoff → Main Tithe App Build

**Written:** end of the Settlement-feature + TestFlight-prep session.
**For:** the next session picking this work up.
**Tree state at handoff:** clean, build green, 264 tests passing, `main` @ `502e272`.

---

## TL;DR

This session did two things: (1) drove TestFlight build-prep all the way to the upload gate and hit a hard **Apple-side block** (Family Controls Distribution entitlement), and (2) shipped the **Settlement feature end-to-end** — Layers 2 and 3 plus inline failure messaging, four commits, all tested.

**Nothing is half-built.** Settlement is feature-complete. TestFlight is one Apple approval away from shipping. Everything in flight has a documented resumption point.

---

## What shipped this session (commits, newest first)

| Commit | What |
|--------|------|
| `502e272` | **Settlement failure messaging** — FulfillSheet renders needsRelink / insufficientFunds / failed inline ("it stays in your ledger"), CTA relabels to "try again" |
| `f907973` | **Settlement Layer 3 UI** — ledger aggregate header, fulfill chip, FulfillSheet (no confirmation modal), `fulfilled.` toast, settled rows recede (warm-neutral, not green), dashboard standing line |
| `d34c012` | **Settlement Layer 2 charity** — deep-link round trip with persisted `settlingRecordId` across app backgrounding |
| `d24a81a` | **Settlement Layer 2 savings** — re-run Dwolla transfer, integrity-bound un-settlement on rail failure |
| `c01e64d` | (prior) build number bump 1 → 2 for TestFlight |
| `6e8a215` | (prior) ~35 call sites migrated to new design tokens |
| `7336446` | (prior) founding-member acknowledgment interstitial |

---

## Authoritative docs (read these, don't reconstruct)

- `.planning/HANDOFF.json` — structured project state, full Settlement architecture, TestFlight resume steps, decisions, blockers.
- `.planning/features/settlement.md` — Settlement design + **locked CMO copy + 3 brand-risk rulings**. All shipped UI derives from this.
- `.planning/features/starting-schedule.md` — Starting Schedule design (next feature), both phases, CMO rulings, technical constraint.

---

## SHIPPED — Settlement feature (complete end-to-end)

**Why it existed:** closed the `.owed` dead-end — a consequence that failed to execute was logged with no path to make good on it. The price wasn't real. Now it is.

**What's live:**
- **Model:** `ConsequenceRecord.settledAt` + `isOutstanding` + `markingSettled` + `updatingTransferStatus(clearSettled:)`. Now `Equatable`.
- **Service:** `SettlementService.settle(record:userId:) -> SettleResult`. Savings re-runs the Dwolla transfer; charity opens Every.org via a deep-link round trip.
- **Integrity:** `settledAt` stamped on transfer-initiate success; `ConsequenceService.checkPendingTransfers` reverts it if Dwolla later fails the transfer. An unfulfilled obligation never silently vanishes.
- **Deep link:** `settlingRecordId` persisted in App Group; deep-link handlers + recovery branch on it to settle the existing record vs write a fresh consequence.
- **UI (ledger):** aggregate `$X unsettled` header, `fulfill` chip on outstanding rows, single-screen FulfillSheet (NO confirmation modal — Ruling 1), `fulfilled.` toast, settled rows recede via `TitheColors.settled` warm-neutral token (NOT green — Ruling 2).
- **UI (dashboard):** quiet standing line below the session card (`$X unsettled` / `across N sessions`) — NOT red/badge/banner/notification (Ruling A).
- **Failure UI:** needsRelink / insufficientFunds / failed surfaced inline in FulfillSheet, brand-register copy, secondaryText not red.

**Tests:** 264 passing. New: SettlementServiceTests (12), ConsequenceServiceTests (+5 deep-link branching), ConsequenceStoreTests (+2 clearSettled).

**One known follow-on:** `needsRelink` points the user to settings rather than launching Plaid Link update-mode inline from the ledger. Deeper task (Plaid Link flow + app-state round trip), not done. User has clear feedback meanwhile.

---

## BLOCKED — TestFlight upload (Apple-side, parallel-safe)

Archive built + signed, distribution cert installed, all 4 distribution profiles installed locally. **Blocked on Apple granting Family Controls (Distribution)** for `com.takeyourtithe.tithe.deviceactivity`.

- The other 3 bundle IDs already have it; deviceactivity lost it when its App ID was deleted+recreated this session (Apple approval is **per-bundle-ID, not team-wide** — lesson logged).
- Ireland **submitted the FC Distribution request** via the pre-filled form. Typical turnaround 2-7 business days.
- deviceactivity App ID config fixed: App Groups enabled, "Family Controls App and Website Usage" unchecked (not the entitlement we need).
- **Scheduled check-in:** `tithe-family-controls-distribution-check` fires **2026-06-03 10:00 PT (Wed)**.

**Resume when approved** (see HANDOFF.json for full steps): enable the toggle → regenerate the deviceactivity profile → re-run `xcodebuild -exportArchive` (no rebuild) → `xcrun altool --upload-app` (needs Ireland's app-specific password) → configure TestFlight groups.

---

## Awaiting Ireland (parallel tracks, none block each other)

1. **Worthy Habits CMO rewrites** — approve / revise / reject 8 strings. A DECISION, not a build:
   - "Your habits live here." → "nothing yet."
   - "Small, repeatable actions that compound…" → "the things you've decided to show up for, every day."
   - "Add your first habit" → "add a habit"
   - "Health & Movement" → "body"
   - "Learning & Growth" → "learning"
   - "Creative Expression" → "making"
   - "Spiritual & Reflective" → "inner life"
   - (8th string — confirm against inventory when implementing)
2. **App Store listing copy** — CMO #1 Q1 brand deliverable, longest pole for public submission. Run through `tithe-cmo`.
3. **Founding-member marketing motion** — name list, handwritten notes, TestFlight curation. App-side infra already shipped.

---

## Clean next actions, in order

1. **Worthy Habits CMO rewrites** (#45) — quick Ireland decision → small copy commit. Recommended first.
2. **Starting Schedule Phase 1** (#50) — next sequenced feature, fully designed in `starting-schedule.md`.
3. **App Store listing copy** (#49) — via `tithe-cmo`.
4. **Settlement needsRelink inline Plaid wiring** — the one known follow-on gap.
5. **TestFlight export+upload** — when Apple approves (~2026-06-03 check-in will prompt).

---

## Watch-item the CMO raised (not code)

Settlement-as-loophole: a user who breaks sessions knowing they'll fulfill later has routed around the commitment. If post-launch data shows frequent fulfilling without improving session-completion, the fix is friction at the *break decision*, not the fulfill flow. Hold as a metric to watch; nothing to build now.

---

## How to work with the CMO

`tithe-cmo` is a registered agent. Brand-touching changes (CopyBank, App Store metadata, notification copy, paywall, onboarding, new user-facing strings) go through it before shipping. It operates from `/Users/irelandmcgill/Desktop/Tithe/strategy/`. Spawn a fresh agent per consult; give it full context each time. Treat its pushback as signal — it caught the streak-mechanic trap twice and the `.owed` product gap that became this Settlement feature.
