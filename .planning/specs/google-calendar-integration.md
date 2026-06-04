# Spec — Google Calendar Two-Way Integration (Epic)

> Status: BACKLOG-READY · Authored 2026-06-04 · Branch `ui-ux-audit-polish` · Repo `/Users/irelandmcgill/Tithe`
> Substrate: **Direct Google Calendar API v3** (server-side via Firebase Cloud Functions Gen2, project `tithe-app-192e5`)
> All product decisions below are LOCKED via founder Q&A (2026-06-04). Do not re-litigate without the founder.
> Companion tracking: `LAUNCH-ROADMAP.md` (third launch gate), `COUNSEL-HANDOFF.md` (Limited Use review), task tracker #59–#63.

---

## Context

Tithe is a focus app: the user commits to a focus session, and breaking it early triggers a real consequence (me-to-me savings ACH, charity donation, or an Apple-Watch-verified workout). Today, sessions are created in-app (manual setup, presets, or the Starting Schedule). There is no way to drive sessions from where most users already plan their day — their calendar.

Google Calendar two-way sync closes that gap and is a flagship launch feature: a dedicated "Tithe" calendar where any event the user drops on it becomes a committed, consequence-backed focus session, and any session Tithe creates shows up on their real calendar. The founder considers this a primary opportunity area, not a nice-to-have.

**Why now:** launch must-have for the ~July 1 soft arrival. The founder chose full Google OAuth verification before launch (not testing-mode), which makes Google verification a **third external launch gate** alongside Dwolla production approval and Apple Family Controls distribution. That choice routes part of the critical path through the website and counsel, not just engineering (see Dependency Chain).

## Verified Current State (2026-06-04)

There is already calendar scaffolding in the repo, but it is a **different, simpler feature** on a different substrate:

| File | What it does today | Fate under this spec |
|---|---|---|
| `Tithe/Services/CalendarService.swift` | EventKit (`EKEventStore`). Reads the **device** calendar, read-only, one-way, 15-min `BGAppRefreshTask` polling. `triggerIfAllowed` starts a session from the next event using the user's default blocked-apps list. No OAuth, no write-back, no stakes. | **Relegated to a dormant "device calendar" fallback.** Not deleted, not extended. Direct Google API is the launch path. Decide retire-vs-keep at GA. |
| `Tithe/Models/CalendarEventProxy.swift` | Plain `Codable` struct: `eventIdentifier`, `calendarTitle`, `startDate`, `endDate`. | Reusable shape; the Google path adds its own model (`TitheCalendarEvent`) with stake + sync metadata. |
| `AppGroup.Keys` | `calendarSyncEnabled`, `calendarPendingEvent`, `calendarSelectedIDs`, `blockedAppsData`. | New keys for the Google path (account connection state, Tithe calendarId, sync token, stake template). |

Consequence + scheduling surface this integration reuses (do NOT reinvent):
- `ConsequenceService.swift`, `SavingsConsequenceService.swift`, `FitnessConsequenceService.swift`, `DonationService.swift`, `SettlementService.swift` — the consequence/settlement engine.
- `BankConnectionService.swift` — Dwolla; also the **revoke/disconnect pattern** to mirror (Legal L2, commit 6ab9372).
- `SessionService.swift` (`phase.isActive`), `FocusSession.swift` — the live-session model + the in-flight signal for the lock.
- `ScheduleService.swift`, `StartingScheduleBuilder.swift`, `Models/StartingSchedule.swift` — the Starting Schedule (#50) this feeds. Note the locked CMO rule baked into `StartingSchedule.swift`: schedules are built from **declared** intake signal, never **measured** signal, and are static with no app-driven escalation. The Calendar seam must not violate this.
- `OnboardingState.swift`, `Models/ConsequenceRecord.swift` — consequence type + amount config to reuse for the stake template.

Backend: Firebase Cloud Functions Gen2, project `tithe-app-192e5` (us-central1), Gen2 bakes `.env` at deploy. Existing functions: `recordConsent`, `revokeBankAuthorization`, `createDwollaCustomer`, Dwolla transfer path. OAuth + Calendar API calls follow this server-side pattern — client secret never on device.

## Goals

1. A user connects their Google account once; Tithe creates a dedicated "Tithe" calendar in their Google account.
2. Any event on the Tithe calendar becomes a committed focus session with a consequence (two-way: Google → Tithe).
3. Any session Tithe creates/edits/cancels is reflected on the Tithe calendar (two-way: Tithe → Google).
4. Stakes are deliberate, never accidental: default template + per-block override, with a Settings toggle to "prompt per block."
5. A live commitment cannot be moved or deleted via the calendar to dodge a consequence (in-flight lock).
6. The Starting Schedule (#50) can publish its generated blocks to the Tithe calendar.
7. Ships in the arrival build, fully Google-verified, with a clean consent screen (no "unverified app" warning).

## Non-Goals (v1)

- Multi-calendar read or syncing arbitrary user calendars. v1 is the single dedicated Tithe calendar only. (Post-v1.)
- "Smart scheduling around your meetings" — reading the broader calendar to place sessions around real events. **Edges toward measured signal; CMO-gated; explicitly v2.** Flag, do not build.
- Non-Google providers (Apple/EventKit beyond the dormant fallback, Outlook, CalDAV generic). v2+.
- Multiple Google accounts per user. v1 is one account.

## Locked Requirements

- **R1 — Substrate.** Direct Google Calendar API v3, server-side via Cloud Functions. Client secret server-only; device gets short-lived state only.
- **R2 — Session identity.** A dedicated "Tithe" Google calendar (created via `calendars.insert` on connect). Events on it ARE focus sessions. No keyword/color/title heuristics. Store `titheCalendarId` per user.
- **R3 — Stakes.** Tithe calendar = consequences ON. Default = a **stake template** (consequence type + amount, reusing the consequence model) applied to every synced block, with **per-block override**. A Settings **toggle** switches the default to "prompt me per block." Per-block stake round-trips via the Google event's `extendedProperties.private` (so it survives external edits) mirrored to the Tithe record.
- **R4 — Conflict resolution.** Last-write-wins by comparing Google event `updated` vs the Tithe record `updatedAt`. **EXCEPT** an in-flight session is **locked**: from the moment a session is active (`SessionService.phase.isActive`, i.e. scheduled start through end) calendar-side edits/deletes to that event are rejected — the webhook detects the change to a locked event and **writes the Tithe truth back to Google** (Tithe wins for locked sessions) and notifies the user. Clear register: "This session is in progress. Your commitment stands — it can't be moved or cancelled here."
- **R5 — Starting Schedule seam.** Google Calendar is an INPUT to the Starting Schedule, realized as: (a) Starting Schedule output blocks are WRITTEN to the Tithe calendar as events (Tithe → Google); (b) events the user creates on the Tithe calendar become focus sessions (Google → Tithe). Reading the user's *other* calendars to infer intensity is forbidden (violates the declared-not-measured rule in `StartingSchedule.swift`).
- **R6 — Timing/verification.** Launch must-have; full Google OAuth verification before launch.

## Assumptions to Confirm

- A1 — Single Google account per user at launch. (Multi-account post-v1.)
- A2 — Recurring events supported; each instance is its own session/consequence.
- A3 — Timezone follows the device; all-day events are ignored (not focus blocks).
- A4 — Minimum block duration mirrors in-app session minimums; sub-minimum events are ignored with a one-time explainer.

## Architecture

### OAuth (server-side authorization-code flow)
1. iOS opens Google sign-in via `ASWebAuthenticationSession` → returns an auth code (no client secret on device).
2. Code posts to a Cloud Function `connectGoogleCalendar` → exchanges for access + refresh tokens → stores the refresh token in Firestore under `users/{uid}/integrations/googleCalendar` (server-only, security-rules locked, encrypted at rest). Never returned to the device.
3. Same function calls `calendars.insert` to create the "Tithe" calendar; stores `titheCalendarId`.
4. Scopes: `https://www.googleapis.com/auth/calendar` (or the narrower `calendar.events` + `calendar.app.created` if it covers calendar creation — pick the **minimum** that supports create + two-way; narrower scope eases verification). These are **sensitive** scopes → verification gate.

### Sync mechanism (two-way)
- **Google → Tithe:** Cloud Function registers a push channel (`events.watch`) on the Tithe calendar → HTTP webhook function `googleCalendarWebhook` receives change pings → runs incremental sync (`events.list` with stored `syncToken`) → upserts focus sessions (Firestore + app SwiftData `FocusSession`/`FocusSchedule` on next pull). **Watch channels expire (~7 days)** — a scheduled function renews them. Polling fallback (every N min) for missed pings.
- **Tithe → Google:** session create/edit/cancel in-app → Cloud Function `pushSessionToCalendar` → `events.insert/patch/delete` on the Tithe calendar.
- **Loop prevention:** Tithe-originated events carry a `source: tithe` + `revision` marker in `extendedProperties.private`. The webhook ignores changes whose revision matches the last Tithe write (don't re-process our own writes).
- **In-flight lock enforcement point:** the webhook handler. On a change to an event whose Tithe session is active, revert by re-writing the Tithe state to Google and emit a push notification.

### Data model (new)
- `TitheCalendarEvent` (Swift model + Firestore doc): `googleEventId`, `titheCalendarId`, `startDate`, `endDate`, `stake` (type+amount, nullable when prompt-per-block and unconfirmed), `status` (`pending`/`armed`/`active`/`completed`/`broken`/`cancelled`), `source`, `revision`, `updatedAt`.
- `GoogleCalendarSyncSettings`: `connected`, `titheCalendarId`, `stakeTemplate` (type+amount), `stakeMode` (`template` | `promptPerBlock`), `syncToken`, `watchChannel{id,resourceId,expiry}`.

## User Flows

1. **Connect:** Settings → Connect Google Calendar → Google consent (verified screen) → Tithe calendar created → confirmation. Set the default stake template inline.
2. **Add a block (Google → Tithe):** user drops an event on the Tithe calendar → webhook → if `stakeMode=template`, session armed with the template stake; if `promptPerBlock`, session is `pending` and the user gets a notification to confirm the stake before it arms.
3. **Run/break:** session runs via the existing engine; breaking early fires the existing consequence path. No new consequence logic.
4. **Edit before start:** moving/resizing the event in Google syncs to Tithe (last-write-wins). Editing in Tithe syncs to Google.
5. **Edit during (locked):** attempt to move/delete in Google → reverted, user notified, commitment stands.
6. **Disconnect/revoke:** Settings → Disconnect → stop watch channels, delete the refresh token, optionally delete the Tithe calendar (ask), purge synced events (Limited Use data deletion). Mirror the Dwolla `revokeBankAuthorization` pattern; already-owed consequences stand.

## Dependency Chain (the cost of "verify before launch")

Google OAuth verification for sensitive scopes is a **launch-pacing external gate**. It requires, and is blocked by, work outside engineering:

| Dependency | Owner | Status | Blocks |
|---|---|---|---|
| Google Cloud OAuth consent screen config + scope selection + **verification submission** (privacy-policy URL, homepage, **demo video** of the grant, per-scope justification, Limited Use attestation) | Founder | NOT STARTED — **start immediately** | The verified consent screen at launch |
| Published privacy policy at `takeyourtithe.com/privacy` with a **Google Calendar data clause + "Limited Use" disclosure** | Counsel (review) + copywriter (draft) + design team (publish) | Privacy clauses drafted (counsel-gated, L7 / #58); **Calendar clause is NEW** | Verification submission |
| Website live (homepage + privacy page must resolve) | Design team | Not live yet | Verification submission |
| Counsel review of Calendar data handling / Limited Use | Counsel | NEW hand-off item | Sign-off to ship |

**Net:** verification can take days to weeks; submission can't even start until the privacy clause is drafted and the website (homepage + privacy page) is live. To hold a ~July 1 date, the founder must kick off the Google Cloud console + verification track now, and the website/privacy track gets more urgent.

## Phased Build

- **Phase 0 — External gate (parallel, START NOW):** Google Cloud project + consent screen + scopes; draft Calendar privacy clause + Limited Use; website homepage + privacy live; submit verification. *AC: verification submitted; clause drafted and sent to counsel.*
- **Phase 1 — Connect + tokens + Tithe calendar:** `connectGoogleCalendar` function, token storage, `calendars.insert`, connect UI. *AC: a user can connect, a "Tithe" calendar appears in their Google account, refresh token stored server-side and never on device.*
- **Phase 2 — Google → Tithe (one-way):** `events.watch` + `googleCalendarWebhook` + incremental sync + channel renewal + polling fallback; events become armed sessions with the template stake. *AC: an event added to the Tithe calendar produces an armed focus session within one sync cycle; a deleted event cancels its session.*
- **Phase 3 — Tithe → Google (write-back):** `pushSessionToCalendar`; loop prevention via revision markers. *AC: a session created/edited/cancelled in-app appears/updates/disappears on the Tithe calendar without echo loops.*
- **Phase 4 — Conflict + in-flight lock:** last-write-wins by timestamp; lock active sessions; revert + notify on locked-event edits. *AC: editing a pre-start event syncs by most-recent; editing/deleting an in-progress session's event is reverted and the user is notified; the consequence still fires if broken.*
- **Phase 5 — Stakes:** template default + per-block override via `extendedProperties.private`; Settings toggle template vs prompt-per-block; pending-confirmation flow. *AC: template applies to new blocks; an override on one block persists across external edits; toggling to prompt-per-block leaves new blocks `pending` until confirmed.*
- **Phase 6 — Starting Schedule seam:** publish generated blocks to the Tithe calendar (Tithe → Google); confirm declared-not-measured rule intact. *AC: accepting a Starting Schedule writes its blocks to the Tithe calendar as armed sessions; no other-calendar reads occur.*
- **Phase 7 — Polish + revoke + a11y:** Settings (connect/disconnect/revoke + data deletion mirroring Dwolla L2), edge cases (recurring, timezone, all-day, sub-minimum), tokens via design system, warm/clear copy (money = clear register) routed through tithe-cmo/tithe-copywriter, VoiceOver + reduced-motion. *AC: full disconnect stops channels + deletes token + purges data; all new UI uses tokens; copy approved.*

## Risks

- **Verification timeline (gate).** Mitigation: start Phase 0 now; the soft date absorbs slip; narrowest scope eases review.
- **Token security.** Refresh tokens are sensitive. Server-only storage, locked Firestore rules, no device exposure, log only uid/status (mirror the SSN log-hygiene discipline from L5.3).
- **Webhook reliability.** Watch channels expire (~7d) and pings can be missed. Mitigation: scheduled renewal + polling fallback + `syncToken` incremental reconciliation.
- **Sync loops.** Tithe write → webhook → re-process. Mitigation: revision markers in `extendedProperties.private`.
- **Duplicate sessions / timezone / recurring expansion.** Mitigation: idempotent upserts keyed by `googleEventId` (+ instance id for recurring); device-tz normalization; explicit all-day exclusion.
- **In-flight lock races.** Edit lands exactly at session start. Mitigation: server-authoritative lock keyed on session state at webhook-process time; revert-and-notify is the safe default.
- **Starting Schedule rule violation.** Any "read the calendar to size the schedule" creep breaks the locked CMO declared-not-measured rule. Mitigation: hard non-goal; seam is write-out + dedicated-calendar-read only.

## Files Reference (anticipated)

| File | Change |
|---|---|
| `backend/functions/index.js` | New: `connectGoogleCalendar`, `googleCalendarWebhook`, `pushSessionToCalendar`, `renewCalendarWatch` (scheduled), `disconnectGoogleCalendar` |
| `Tithe/Services/GoogleCalendarService.swift` | NEW — client side of connect/sync/settings (distinct from the dormant EventKit `CalendarService`) |
| `Tithe/Models/TitheCalendarEvent.swift`, `GoogleCalendarSyncSettings.swift` | NEW models |
| `Tithe/Services/SessionService.swift` | Expose lock state; arm sessions from synced events |
| `Tithe/Services/ScheduleService.swift`, `StartingScheduleBuilder.swift` | Phase 6 seam: publish blocks to the Tithe calendar |
| `Tithe/Services/CalendarService.swift` (EventKit) | Mark dormant/fallback; do not extend |
| Settings views | Connect/disconnect/revoke, stake template, mode toggle |
| `Tithe/Utilities/CopyBank.swift` | New consent + sync + lock copy (clear register for money/lock) |
| `.entitlements` / Info.plist | Associated domains / URL scheme for OAuth callback if needed |

## Out of Scope (restated)

Multi-calendar read; smart-scheduling-around-meetings (v2, CMO-gated); non-Google providers; multi-account; extending the EventKit device-calendar path.

## Related

- #50 Starting Schedule Phase 1 (the seam) · #58 Legal L7 privacy publish (dependency) · LAUNCH-ROADMAP.md (third gate) · COUNSEL-HANDOFF.md (Limited Use review) · DWOLLA revoke pattern (commit 6ab9372)
