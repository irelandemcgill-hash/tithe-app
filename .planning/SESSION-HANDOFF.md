# Session Handoff → Main Tithe App Build

**Written:** end of the CMO-collaboration + Settlement/Schedule design session.
**For:** the main Tithe App Build session picking this work up.
**Tree state at handoff:** clean, build green, all tests green, `main` @ `a536a92` (plus this handoff commit on top).

---

## TL;DR

This session did two things: (1) stood up a working collaboration with the `tithe-cmo` agent and ran the entire Wave 2 copy backlog through it, and (2) designed two new features — **Settlement** (started building) and **Starting Schedule** (planned only). Nothing is half-broken. Everything in flight has a documented resumption point.

**The one thing in active mid-build:** Settlement. Layer 1 shipped and tested; Layers 2–3 are designed with CMO copy locked, not yet built.

---

## What shipped this session (commits, newest first)

| Commit | What |
|--------|------|
| `a536a92` | docs: lock CMO Settlement copy + 3 brand-risk rulings into plan |
| `f7c98d0` | **Settlement Layer 1** — `ConsequenceRecord.settledAt`/`isOutstanding`/`markingSettled`, `ConsequenceStore.outstandingOwed()`/`outstandingTotal()`, 12 tests green; also CMO `.owed` confirmation revision ("it's in your ledger.") |
| `cae6b17` | copy(paywall): positioning pass — retired the trial timeline, reframed trial as commitment, brand-register fine print |
| `0e95539` | copy(settings): "Session Reminders" → "Absence Notifications"; CopyBank review queue now empty |
| `32fa80f` | docs: lock Starting Schedule feature design |
| `4047e1e` | copy: InviteLinkView + 6 invite error toasts (CMO rewrites) |
| `a293536` | copy: `.owed` detail, mechanic-verified |
| `2112a2f` | copy: consequence cluster (10/11 CMO rewrites) + closed Paywall coverage gap in inventory |
| `dc2ca79` | copy: DashboardAuditCard rewrites + removed dead `consistencyMilestones` |

Net effect on the product: a large swath of user-facing copy is now CMO-reviewed and brand-locked, plus the foundation of the Settlement feature.

---

## Authoritative docs (read these, don't reconstruct from memory)

- `.planning/features/settlement.md` — Settlement design, layered build plan, **locked CMO copy + 3 brand-risk rulings**. The single source of truth for finishing this feature.
- `.planning/features/starting-schedule.md` — Starting Schedule design, both phases, CMO rulings, technical constraint.
- `.planning/copy/inventory.md` — every user-facing string by surface, with status flags. The CMO review working artifact. Queue is currently empty.
- `.planning/HANDOFF.json` — the structured project state (phases A–F, deferred pre-TestFlight items, CMO strategy recommendations). Has a `pending_brand_review_queue` block — the live channel for new strings.

---

## IN FLIGHT — Settlement feature (resume here)

**Why it exists:** closes the `.owed` dead-end — a consequence that fails to execute (stale bank link, abandoned donation, no linked account) was logged with no path to make good on it. The price wasn't real.

**Locked product decisions (do NOT relitigate):**
- Stance **B (persistent-visible)**: owed surfaces as a quiet standing indicator until settled; no notification, no auto-charge, no nagging.
- **Only-fulfill, no self-forgiveness**: settling means actually paying/donating. No dismiss button. The standing un-clearable record is the accountability.

**Layer 1 — DONE & tested** (`f7c98d0`): model field + store queries.

**Layer 2 — NOT STARTED. The settle router.** This is the next build step.
- Savings owed → re-run Dwolla transfer (re-link first if token stale) → `store.update { $0.markingSettled(...) }`. Simpler; do first.
- Charity owed → re-open donation flow. This is a **deep-link round trip** (`tithe://donation-complete`) that spans app backgrounding. Needs a persisted "settling-record-id" (App Group) so the callback marks the correct owed record settled, distinct from a fresh consequence. **This is the one genuinely tricky piece — design carefully.**
- **HARD CONSTRAINT from CMO:** the fulfill path carries NO confirmation modal. No "are you sure." Run on tap, or at most a single summary screen with a second tap framed as final action. A confirm dialog makes it a fintech transaction.

**Layer 3 — NOT STARTED. The UI.** CMO copy already locked (in settlement.md):
- Action label `fulfill` · indicator `$30 unsettled` · success `fulfilled.` · badge `settled`
- Ledger: owed rows get the fulfill affordance + aggregate header. Settled rows must visually **recede** (warm neutral, not green).
- Dashboard: quiet standing "unsettled" line, never red, never a badge/banner.

**Verify at the end:** force an owed state (no linked account), confirm it surfaces, fulfill it, confirm it flips to settled and the indicator clears.

---

## PLANNED ONLY — Starting Schedule feature (not started)

Post-audit feature: Tithe hands the user a starting focus schedule built from their audit answers. Fully designed in `.planning/features/starting-schedule.md`.

**Locked decisions:**
- Both phases committed (Phase 1 builder + Phase 2 `DeviceActivityReport` mirror).
- Placement: right after audit + re-runnable in Settings.
- 3–5 multiple-choice intake.
- Static schedule, **no escalation** (escalation = coaching = the streak trap).
- Framing: "a place to start," mirror-not-guide. Internal name `StartingScheduleBuilder` — never "propose/recommend/suggest" in code or UI.
- **Hard technical constraint:** Apple Screen Time API cannot surface app usage to app logic. Generator runs off declared signal (audit answers) only. Reveal copy already authored by CMO (in the doc).

This was sequenced AFTER Settlement. Not blocked by anything else now that the CopyBank queue is clear.

---

## Deferred pre-TestFlight items (in HANDOFF.json → `pre_testflight_deferred`)

1. **Founding member acknowledgment** — "you're here early. we'll remember that." Full-screen interstitial, surface design locked by CMO. ~45 min product work + Ireland's marketing motion (curate list, mail notes). Gate: before public TestFlight build.
2. **Paywall fine-print fallback pricing** — hardcoded "$9.99/month" fallback if StoreKit fails to load; pull from config instead. ~15 min. Consumer-protection edge case.
3. **Q2 community signal** — when built, use "you have been here for 30 days" (non-consecutive), NOT the strategy's original "30 consecutive days" (CMO retracted it as a streak mechanic).

---

## Backend deploy — still pending, unblocked

The invite-cap Cloud Functions (merged `588e0e3`) are deploy-ready since B7 shipped the iOS error surfacing. `firebase deploy --only functions:generateInviteToken,functions:resolveInviteToken,functions:onSessionEvent` whenever ready. Not done yet.

---

## How to work with the CMO going forward

`tithe-cmo` is a registered agent. The working rhythm established this session:
- **Brand-touching changes go through it** before shipping: CopyBank, App Store metadata, notification copy, paywall, onboarding, any new user-facing string.
- It operates from `/Users/irelandmcgill/Desktop/Tithe/strategy/` (4 docs).
- It catches structural brand problems, not just word choices (it caught the streak-mechanic trap twice and the `.owed` product gap). Treat its pushback as signal.
- New strings get added to `inventory.md` + the `pending_brand_review_queue` in HANDOFF.json; CMO clears them; cleared entries move to inventory status flags.
- Spawn a fresh `tithe-cmo` agent per consult (no persistent session); give it full context each time.

---

## One product watch-item the CMO raised (not code)

Settlement could become a loophole — breaking sessions knowing you'll fulfill later. If post-launch data shows frequent fulfilling without improving session-completion, the fix is friction at the *break decision*, not the fulfill flow. Hold as a metric to watch; nothing to build now.

---

## Clean next actions, in order

1. **Settlement Layer 2** — savings retry path first, then charity deep-link round trip. Separate commits (real money movement). Honor the no-modal constraint.
2. **Settlement Layer 3** — ledger + dashboard UI, wire locked CMO copy.
3. **Starting Schedule Phase 1** — intake + builder + post-audit placement.
4. Pre-TestFlight deferred items + backend deploy.
