# Google OAuth verification runbook (#60) — founder console steps

> **☀️ 2026-07-09 UPDATE — CONFIRMED IN CONSOLE: `calendar.app.created` is NON-SENSITIVE.**
> The founder added the scope in Data Access and it landed in the non-sensitive table.
> This collapses Phase B: **no verification review, no scope justification, no demo video,
> no ~10-day wait.** Publishing to production is effectively one click, doable NOW:
> - Publish (Audience page → Publish app) → the 7-day Testing-mode refresh-token expiry
>   lifts immediately; no "unverified app" warning, no 100-user cap (those apply to
>   sensitive/restricted scopes only).
> - The privacy-policy correction (Jul 13, counsel) proceeds on its own track — with no
>   Google reviewer involved, it no longer gates the console side.
> - Search Console domain verification: no longer a blocker (only needed if a logo/brand
>   verification is added later). Still harmless to do.
> **Architectural rule this hands us (record it):** stay on `calendar.app.created` forever
> and keep all calendar READING on EventKit. The moment the two-way epic (#59) asks Google
> for read scopes (calendarlist/events.readonly), those ARE sensitive and the full
> verification burden returns. Write-to-our-own-calendar via Google, read via EventKit =
> never face verification.

*(Original runbook below, kept for reference — Phase B steps 9-11 are now moot for the
current scope set.)*


*2026-07-09. Closes the Google Cloud side of the Calendar integration. Nothing here blocks
Aug 10 (EventKit is the launch calendar path); Phase A is do-anytime, Phase B unlocks when
the corrected privacy policy goes live after counsel (Jul 13). Code prerequisites are DONE:
connect + disconnect shipped and deployed (`disconnectGoogleCalendar` live 2026-07-09);
the disconnect control rides build 14.*

## Phase A — do anytime, ~15 minutes, no dependencies

1. **Sign in** to console.cloud.google.com with the Google account that owns the OAuth
   client. Select the project — the iOS client ID starts `912601660098-…`, which is the
   same project as Firebase (`tithe-app-192e5`).
2. **Confirm the Google Calendar API is enabled** (APIs & Services → Enabled APIs). It
   should be already, since connect works in testing.
3. **OAuth consent screen** (APIs & Services → OAuth consent screen / "Google Auth
   Platform"):
   - User type: **External**.
   - App name **Tithe**, user support email, developer contact email.
   - App domain + Authorized domain: **takeyourtithe.com**. Privacy policy URL: the live
     policy URL (reviewers read it at Phase-B time, so entering it now is fine).
   - **Skip the logo for now** — uploading a logo triggers brand verification on its own;
     add it with the Phase-B submission instead.
4. **Scopes → Add scope** → paste exactly:
   `https://www.googleapis.com/auth/calendar.app.created`
   Note whether the console marks it **sensitive** (expected). That marker decides Phase
   B's weight; either way the steps below hold.
5. **Test users**: confirm your own Google account is listed while the app is in Testing.
6. **Verify domain ownership in Search Console** (search.google.com/search-console →
   takeyourtithe.com → DNS TXT record). Required for verification later; doing it now
   removes the usual Phase-B blocker.

**Operational fact while in Testing status:** Google refresh tokens issued to
Testing-status apps **expire after 7 days**. Any Google Calendar connection made now dies
weekly (silent reconnect needed). Don't be alarmed when a test connection breaks — and
know this expiry lifts when the app moves to "In production" (Phase B), independent of
verification completing.

## Phase B — after counsel (Jul 13) + the corrected privacy policy is live

7. **Publish the corrected policy** (the counsel-pack draft: includes the Google Calendar
   clause with the Limited Use statement and the now-true Settings-disconnect description)
   at the exact URL on the consent screen. (This is #103/#58 — the policy publish is
   itself counsel-gated.)
8. Console → OAuth consent screen → **Publish app** (Testing → In production).
9. When prompted for **sensitive-scope verification**, submit:
   - **Scope justification** (paste-ready):
     > Tithe uses the calendar.app.created scope solely to create and manage one dedicated
     > calendar named "Tithe" in the user's Google account, where the app writes the
     > user's own self-created focus-session schedules so they appear alongside their
     > other calendars. This scope only permits access to calendars the app itself
     > created; Tithe cannot read, modify, or delete the user's other calendars or events.
     > The OAuth flow runs on-device (PKCE); the refresh token is stored server-side only
     > (Google Cloud Functions / Firestore) and never on the user's device. Users can
     > disconnect at any time from the app's Settings, which revokes the token via
     > Google's revocation endpoint and deletes our stored copy. Tithe's use of Google
     > user data adheres to the Google API Services User Data Policy, including the
     > Limited Use requirements.
   - **Demo video** (if requested): screen-record the flow on a device or simulator —
     open Tithe → Profile/Settings → Connect Google Calendar → Google consent screen →
     connected state → then Disconnect (confirmation → disconnected). Upload as an
     unlisted YouTube link.
10. **Timeline**: Google quotes up to ~10 days for sensitive-scope review, often with one
    round of follow-up questions. The app keeps working during review; until verification
    completes, users see the "unverified app" interstitial and grants are capped at 100
    users — irrelevant pre-launch and immaterial for an invite-only cohort.
11. When verification completes: warning gone, cap lifted — and the **two-way Google
    Calendar epic (#59)** is unblocked for post-launch build-out.

## Sequence summary

Phase A (anytime, 15 min) → counsel Jul 13 → policy live → Phase B publish + submit →
~10-day Google review → #59 unblocked. Launch never waits on any of it.
