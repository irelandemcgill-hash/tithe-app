# Device-QA Runbook — the founder's hardware pass
*2026-07-06 · extends `DEVICE_TEST_CHECKLIST.md` (Phases 8/9 remain authoritative for the money flows) with everything added since it was written. Run on a physical iPhone with build 9+; several items below cannot be verified on simulator at all.*

## Before you start (10 min)
- [ ] Build 9 (or later) installed from TestFlight on your device; Sandbox Apple ID signed into App Store settings.
- [ ] Watch paired if you're doing the fitness leg.
- [ ] Settings → Developer → leave OFF; you want member-real behavior.
- [ ] One test bank linked in sandbox (Plaid sandbox credentials from the existing checklist).

## Phase 8/9 — money + Starting Schedule
Run exactly as written in `DEVICE_TEST_CHECKLIST.md`, with ONE addition inside the charity leg:
- [ ] **Charity hand-off (restored this cycle):** early-exit a charity-method session → the in-app Safari sheet must present Every.org with your charity and amount pre-filled. Complete on the sandbox path → app returns via `tithe://donation-complete` → confirmation card. Then repeat and tap Safari's **Close (X)** instead → the obligation must land in the Ledger as owed (exit semantics). Both paths previously silently timed out in Release builds — this is the regression you're guarding.

## New since the checklist — platform surfaces (15 min)
**Live Activity + Dynamic Island** *(device-only; the Island doesn't exist on simulator hardware profiles you'd trust)*
- [ ] Start a session → lock the phone → the Lock Screen shows the espresso activity: "In session", the countdown, and the stake line ("$5 to savings if you break early" — with the correct method label; charity members must see "to charity").
- [ ] On Island devices: compact view shows the countdown; long-press expands to TITHE + countdown + stake.
- [ ] Let the session complete (or early-exit) → the activity must leave the Lock Screen immediately. No lingering countdown.
- [ ] Force-quit the app mid-session, relaunch → activity should re-anchor, not duplicate.

**Widgets**
- [ ] Add the "Hours reclaimed" widget (Home Screen small + Lock Screen rectangular/inline). Number matches the Dashboard's accumulated hours.
- [ ] Complete a session → within a few seconds the widget number updates (the record path forces a snapshot write).
- [ ] VoiceOver on the Home Screen widget reads one utterance: "TITHE, [number], hours reclaimed."

**Privacy redaction** *(new this cycle)*
- [ ] Open the KYC screen (Screen 9A) with fields filled → swipe to the App Switcher → the card must be redacted/blurred, not showing address/DOB/SSN-last-4. Same check on the bank-link screen (9B).

**TitheWatch — the wrist mirror** *(new this cycle; needs the paired Watch + build 11+)*
- [ ] Open TitheWatch with no saved app selection on the phone → Begin is disabled with "Set up your apps on the phone first."
- [ ] With a saved selection: pick a duration on the wrist → Begin → the PHONE starts the session (shields apply) and the watch flips to the countdown with the stake line under it. The line must match the phone's (member-named destination included).
- [ ] Start a session from the phone instead → the watch mirrors it within a few seconds without touching the watch.
- [ ] Let a session run out → the watch shows the quiet "Kept." beat, then returns to ready. An early exit must show NO beat on the wrist — the phone owns that moment.
- [ ] Airplane-mode the watch mid-session → nothing breaks on the phone; the watch re-syncs on reconnect (last-writer-wins context).

## Accessibility spot-checks (10 min)
- [ ] Settings → Accessibility → Display & Text Size → Larger Text → max AX size. Walk: Dashboard (Begin button wraps, never clips) → Sign-in screen → session complete (Return). 
- [ ] **Known open item at AX sizes:** the fork's amount + destination line can collide — the fix is staged awaiting your approval (LAUNCH-HARDENING-REPORT §staged). Look at it once at AX5 so you can judge the staged fix.
- [ ] VoiceOver on the fork: the amount line reads as one utterance ("$5.00 to your Future…").
- [ ] Reduce Motion ON: start/complete a session; reveals should appear without staged motion.

## Notifications + shield (5 min)
- [ ] Weekly summary scheduled (Settings toggles on) → sign out → **no Tithe notifications should fire after sign-out** (new behavior). Sign back in.
- [ ] Mid-session, open a blocked app → the shield shows the session's quote → repeat 3-4 times on the same app (this feeds the trigger-apps instrumentation; nothing user-visible yet — just confirm no jank/crash on repeated shields).

## If anything fails
Note the step + screenshot; everything above maps to a specific commit in this cycle (`git log --oneline` on `ui-ux-audit-polish`) so the offending change is one `git revert` away without touching the rest.
