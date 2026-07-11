# Build-14 hardware QA runsheet (updated 2026-07-11; applies to 2.0 (14) — same walk as 13 + one new leg)

**New leg for 14 (Google Calendar):** Settings → Disconnect Google Calendar (confirmation
sheet → disconnects; this exercises the newly deployed revoke path) → Connect again → the
fresh token is minted under the production-status consent screen (no 7-day expiry). Mark a
calendar note ~9 days out: still connected = expiry-lift confirmed.

**Vehicle:** TestFlight 2.0 (13) — uploaded from archive `Tithe-2.0-build13-2fd1c11.xcarchive`.
**Update over your existing install** — the upgrade IS the real-data SchemaV4 migration test
(passed on-sim against a real V3 store; your phone is the final word). Build 13 adds over 12:
the App Privacy manifest fixes, the full accessibility batch (4 AX5 flow-blockers + VoiceOver
fixes + paywall contrast), and consequence telemetry.

**One added leg for 13:** in iOS Settings, crank Text Size to the largest accessibility size
once and confirm sign-in, session setup, and the paywall all scroll and stay usable (the AX5
fixes on real hardware), then set it back.

Machine-verified already (don't re-test): suite 467/0/4 ×2 · V3→V4 migration liveness on sim ·
kill-switch fail-open live in prod · Live Activity + Island rendering (sim, build-10 era) ·
42 backend guard tests.

## 0. The upgrade itself (2 min) — FIRST, before anything else
- Update via TestFlight over the old build. App opens, **your history/ledger/schedule are intact**.
- If anything is missing/blank: STOP, do not delete/reinstall (that destroys the evidence) — tell the session; we pull the store.

## 1. Phase 8 — money destinations (~12 min, sandbox rails)
- **8.2 savings regression:** arm a short session with a $ stake → break early → confirm exit screen (check the AX5 fix: crank Text Size to max once — both buttons reachable/scrollable) → owed/settled state lands in Ledger.
- **8.3 charity round trip:** stake → break → Every.org hand-off opens with amount context → complete a $1 real donation → return → Ledger settles.
- **8.4 charity abandon:** trigger hand-off → close Safari WITHOUT donating → records **owed**, dignified return, no crash → re-settle from Ledger works → shields tore down.
- **8.1 investments:** brokerage-destination link + confirm graceful failure copy if the flow can't complete (this leg is the #69 open item — notes > perfection).

## 2. Phase 9 — Starting Schedule (~5 min)
- **9.1** fresh-ish pass: final-beat placement after the audit; schedule saves; **9.2** re-run from Settings edits it.
- Scheduled window fires → shields the *per-schedule* app list (not last session's) — this is the extension fix.

## 3. Platform surfaces (~8 min)
- **Live Activity + Dynamic Island** on the physical lock screen: countdown + stake line; label matches your chosen path (the build-10 "savings" mislabel must be GONE for charity/fitness).
- **Widget:** "hours reclaimed" renders post-session.
- **Watch leg** (paired Watch): watch app installs · shows ready view (pills gated until phone setup) · empty-state line reads "Your apps aren't set up yet. That happens on the phone." · start from phone → wrist mirrors countdown + stake · full-course completion shows the "Kept." beat.
- **Calendar:** create a plain (no-invitee) calendar event starting in ~2 min with sync ON → session triggers (the `.none`-status fix); deny calendar permission once in Settings → toggle reverts + recovery sheet deep-links.

## 4. New-feature spot checks (~5 min)
- Dashboard: unsettled line is now TAPPABLE → LedgerView. Receipt "Back to history" lands on history (not Dashboard).
- Session-start card shows a personalization line when the audit has data; predictive-friction line only if an hour is genuinely high-risk (may be silent — correct).
- Sunday recap card renders if it's in-window; ledger narrative section reads honestly (no advice language).
- Paywall: annual listed first + pre-selected, monthly one tap away, both prices visible.

## One console act only you should do (30 sec, whenever)
Firestore console → doc `config/launch` → `{ savingsEnabled: false }` → app hides the savings
path in onboarding → delete the doc → path returns. (OFF state is already test-pinned; this is
the live-flip confirmation. Deliberately human.)

**Log tailing on request:** while you walk any leg, a session can live-tail your device via
`devicectl` — say the word and plug in.
