# Fable Task Brief — Delivery Overview

> For the founder. Everything below is implemented, tested, and committed locally on `ui-ux-audit-polish`. Nothing was pushed. Nothing was deployed. The companion audit (the "before" picture) is `.planning/FABLE-TASK-BRIEF-AUDIT-2026-07-06.md`.

---

## The one-paragraph version

All four task packages from the July 2026 brief are implemented: the calendar integration is hardened end to end (Task 01), the Algorithm Audit is now a personalization engine with a values fingerprint and session-start recommendations (Task 02), the full V2 community schema exists client and server side with the privacy hard rules enforced (Task 04), and the dashboard carries the Attention Ledger narrative layer with a Sunday recap (Task 05). Two launch-critical problems the audit surfaced were fixed on the way: the community UI that was accidentally shipping live, and a Firestore rule that let any signed-in user read any other user's email. **467 tests, 0 failures. 8 commits. Nothing pushed, nothing deployed — both are yours.**

## Decisions I made under your delegation

1. **EventKit is the launch calendar path.** Security: on-device only, no OAuth tokens in server custody, no webhook attack surface, no Limited Use review. Market/timing: no Google verification gate in front of Aug 10, and EventKit already reads Google calendars synced to the phone, so "your calendar starts your sessions" works day one for every user. The locked Google API two-way spec stays the post-verification flagship; nothing here forecloses it — `GoogleCalendarService` and its Settings UI are untouched.
2. **Launch date Aug 10** used everywhere a date mattered (the brief said July 27; you confirmed Aug 10).
3. **SchemaV4 as a true snapshot.** The repo's schema pattern had never modified an existing model. I froze V1–V3 as history and re-declared the changed models in V4 so existing TestFlight stores migrate in place (lightweight stage, all new fields defaulted or optional). This is now the house rule: never edit a shipped schema class; new fields mean a new snapshot.

## What shipped, by commit

| Commit | What it is |
|---|---|
| `8281263` | **SchemaV4 foundation.** UserProfile gains the V2 hooks (`profileVisibility` default private, `membershipTier`, `valuesFingerprint`; `communityOptIn` revived as a live gate). FocusSession gains `source` (adHoc / preset / scheduled / calendar) and per-redirect fitness deltas. One session priority lock in `SessionService.startSession` — every entry point (dashboard, watch, presets, calendar, scheduled) funnels through it; calendar always defers. |
| `0f0057e` | **Community UI un-shipped.** Tab 1 now hosts the coming-soon state (task #91's locked V1 behavior); the full CommunityView stays code-complete for the V2 cutover. Invite links are stored, never resolved. Plus a BG-task double-completion race fix. |
| `370ccc7` | **Task 01 — calendar hardening.** The launch blocker: filtering *for* `.confirmed` silently dropped ordinary personal events (status `.none`), so calendar triggering never fired for typical users — now cancelled and tentative are explicitly excluded per the decision log. Denied permission is no longer silent: the toggle can never persist ON without access, and denial gets a sheet with an Open Settings deep link. Sessions now run to the event's end, not the event's length. Scheduled windows shield their own app list, defer to an active session, and can no longer tear down another session's shields. Calendar sessions carry a quiet marker in history. |
| `43e21a4` | **Task 04 — community V2 foundation.** Client schema (CommunityAggregate, FocusPresence, Pact, CuratedCause with five brand-voice impact statements). Presence writes are hard-gated on `communityOptIn` — V1 writes nothing for anyone. Backend: `/community/aggregate` maintained by exactly-once transactions (a retried Cloud Function can never double-count); the hours-never-accrued bug fixed on both ends. Rules: **your email is no longer readable by every signed-in user**; presence visibility defaults private; pacts locked until V2. Money-path functions verified byte-identical. |
| `675aed0` | **Task 02 — personalization engine.** Three new audit questions with their own scales. The engine applies your brief's mapping rules verbatim, falls back to fingerprint + context (staged calendar event title, time of day), and refuses to recommend anything unconfigured or already selected — silence over noise. Session-start card: one sentence, one CTA, dismissible for the day, never modal. The 30-day check-in no longer sends the push notification the brief forbids; prior commitments appear as completion toggles before new questions. "Add [platform] to your Tithe block list" now opens FamilyActivityPicker and persists before marking complete. |
| `d062742` | **Task 05 — Attention Ledger.** Computed on dashboard load, never stored. Charity line pulls the cause category through CuratedCause with the generic fallback. Fitness line reports real per-redirect deltas and only claims "more than last month" when it is literally true. Savings projection is quarter × 4 with advice language banned by test. Sunday recap card: four sentences, witness register, dismissible until next Sunday, no notifications. Hero and practice hierarchy untouched. |
| `936353f` | **Brand-voice sweep.** Eight em-dash strings across shipping surfaces rewritten (two were recent designed beats — flagging for your design eye: the sign-in kicker "No account needed, until now." and the Family Controls "…, and nothing charged."). Logs, comments, and the fitness prototype view left alone. |

## Verification

- Baseline before any change: build + 412 tests green.
- After every batch: full build; after each phase: full suite. Final: **467 tests, 4 skipped (pre-existing), 0 failures** on iPhone 17 Pro simulator, plus a post-sweep build. `node --check` passes on the functions bundle.
- 55 of the 467 tests are new this run (calendar guards and status filter, community models and privacy strings, recommendation decision table, ledger math and copy bans).

## What needs you

1. **Deploy** `backend/functions` and `backend/firestore.rules` (aggregate, presence/pact rules, the email-exposure fix). The rules change only tightens; safe to deploy first and immediately. Consider a Firestore TTL on `aggregateProcessed.processedAt`.
2. **Push** the branch when you are ready; all 8 commits are local.
3. **Two designed beats** reworded in the em-dash sweep (above) deserve your eye.
4. **V2 cutover notes** (when the time comes): swap `CommunityView()` back into tab 1, un-park `tithe.pendingInviteToken`, and move the friends listeners off direct `users/{uid}` reads (now owner-only) onto a public-profile projection gated by `communityOptIn`/`profileVisibility`.

## Known limits, stated plainly

- BGAppRefresh is best-effort; iOS does not guarantee the 15-minute cadence. The foreground rescan is the reliable half.
- `activeUsersNow` can drift up if a start never gets an end; the next end clamps it, and `stats/global.liveMemberCount` remains authoritative.
- The presence privacy gate is enforced in code and documented, but `CommunityService`'s Firestore handle is not injectable, so that one guard has no unit test. A protocol seam is the V2 fix.
- `NotificationService.scheduleAuditCheckIn` is now dead code (its only caller was removed with the forbidden push). Left in place for its owner to delete.
- Scheduled sessions run in the extension; a foreground reconciler that attributes them a `.scheduled` history record via `scheduleDeferredID` is wired on the extension side but not yet consumed by the app. Post-launch polish.

*Tithe — your attention should always go somewhere worthy.*
