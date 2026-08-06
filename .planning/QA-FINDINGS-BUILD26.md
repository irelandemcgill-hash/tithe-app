# Build-26 walk findings (2026-08-06, founder-walked, in progress)

## Finding 1 — FIXED same-session (rides build 27)
**Quick-start card duration lied.** 45 selected on the home card + Begin → setup
screen opened with 25 pre-selected. Root cause: the card's Begin fell through to
setup when no app selection was stored, and setup's onAppear read
`sessionService.durationMinutes` (service default 25, only set once a session
starts) — never the card's selection, never the saved preference.

**Founder ruling:** remove the quick-start card entirely; one "Begin a session"
button at the top of the home screen that leads to the setup screen.

**Implemented:**
- DashboardView: card deleted (header/duration/chips/consequence/Begin/background,
  ~180 lines); `beginSessionButton` now sits directly under the greeting and
  routes to setup (`beginSetup()` + cover). PatternsEngine risk line went with
  the card (it was card-only).
- SessionSetupView: pre-selects `SessionPreferencesStore().loadDuration()`
  (falls back to the service value) and saves the chosen duration on Begin —
  setup now owns both sides of the preference.

## Still to walk (from the build-26 runsheet)
Leg A (Keep-going resume ×3 fixes) · Leg B (Begin Focus line — now moot on home,
verify on setup screen + Live Activity) · Leg C (debt "2 days left") ·
Leg D ("$X given") · carried-forward: fitness charity-row checkboxes, charity
money leg end-to-end.
