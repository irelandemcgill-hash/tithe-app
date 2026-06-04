# Google OAuth Verification Assets — Tithe Calendar Integration

> Ready-to-use drafts for the Google OAuth verification submission (task #60).
> Authored 2026-06-04. Companion to `google-calendar-integration.md`.
> Two deliverables: (1) per-scope justification text, (2) demo-video script.
> Operational/Google-facing text — clear and factual, not marketing copy.

---

## 0. Scope decision (read first)

Tithe only ever reads/writes a single dedicated calendar it creates ("Tithe"). It never touches the user's other calendars. So request the **narrowest** scope that supports create + two-way on app-made calendars:

**Primary (request this):**
- `https://www.googleapis.com/auth/calendar.app.created` — *sensitive.* Create secondary calendars and fully manage events on calendars the app created. This is the exact match for our model and is materially easier to verify than broad Calendar access.

**Minor (optional, for account display):**
- `https://www.googleapis.com/auth/userinfo.email` — *non-sensitive.* Show the user which Google account is connected and prevent connecting the same account twice. Drop this if you want to minimize the submission; the feature works without it (user identity comes from Firebase Auth).

**Fallback only if `calendar.app.created` can't create/manage the calendar as needed** (verify in implementation before submitting):
- `https://www.googleapis.com/auth/calendar` + `https://www.googleapis.com/auth/calendar.events` — *sensitive, broader, harder to verify.* Do not request these unless Phase 1 proves the narrow scope insufficient.

> Action for Ireland: request `calendar.app.created` (+ optionally `userinfo.email`). Do NOT add the broad scopes unless eng confirms the narrow one is insufficient.

---

## 1. Per-scope justification text

Paste each block into the matching scope's "justification" field on the OAuth consent screen / verification form.

### Scope: `.../auth/calendar.app.created`

> Tithe is a focus app. Users commit to focus sessions, and the app helps them keep those commitments. To let users plan their focus sessions from the calendar they already use, Tithe creates one dedicated secondary calendar named "Tithe" in the user's Google Calendar and keeps it in two-way sync with the user's focus sessions in the app.
>
> The app uses this scope to: (1) create the single "Tithe" calendar when the user connects their account; (2) read events the user adds to that calendar so each becomes a scheduled focus session in the app; and (3) create, update, and delete events on that calendar to reflect focus sessions the user schedules, edits, or cancels inside the app.
>
> Tithe requests `calendar.app.created` specifically because it only ever accesses the single calendar it creates. It does not read, modify, or access any of the user's other calendars or events. A broader scope such as `calendar` or `calendar.events` is not requested because it would grant access to data the app neither needs nor uses. All access is server-side (Google Cloud Functions); the refresh token is stored securely and is never exposed on the user's device. Calendar data is used solely to provide this user-facing scheduling feature, is not sold or shared, is not used for advertising, and is not used to train models. When the user disconnects, the app stops all access, deletes stored tokens, and removes the synced data.

### Scope: `.../auth/userinfo.email` (only if requested)

> Tithe uses the user's email address solely to display which Google account is currently connected (so the user can confirm and manage the connection in Settings) and to prevent the same Google account from being connected twice. The email is not used for marketing, is not sold or shared, and is not used for advertising. User identity for the app itself is handled separately by Firebase Authentication; this scope only labels the Calendar connection.

### Limited Use attestation (paste where the form asks about Limited Use / data handling)

> Tithe's use of information received from Google APIs adheres to the Google API Services User Data Policy, including the Limited Use requirements. Google Calendar data is accessed only to provide the in-app focus-session scheduling feature, is not transferred or sold to third parties, is not used for advertising, and is not used to train generalized AI/ML models. Calendar data and OAuth tokens are deleted when the user disconnects the integration or deletes their account. Human access to this data is prohibited except with the user's consent, for security/abuse/legal purposes, or on aggregated/anonymized data for operations.

---

## 2. Demo-video script

Google requires an unlisted (or public) video for sensitive-scope verification that shows: the OAuth client in action, the consent grant with the requested scopes visible, and how each scope's data is used in the app. Record against a working build (sandbox is fine). Keep it 2–4 minutes, screen-recorded, with the narration below as voiceover or captions.

**Pre-record checklist**
- [ ] Build that can complete the real Google connect flow (Phase 1 done).
- [ ] A Google test account with an empty-ish calendar.
- [ ] Screen recording of the actual device/simulator; the OAuth consent screen must be clearly legible.
- [ ] The OAuth **client ID** must be visible at least once — easiest: show the consent-screen URL (it contains `client_id=`) or the consent screen header that names the app. Google specifically looks for this.

---

**Shot 1 — App identity (0:00–0:20)**
- On screen: Tithe app open, then Settings showing "Connect Google Calendar."
- Narration: "This is Tithe, a focus app published by [legal entity]. Users commit to focus sessions, and Tithe helps them keep those commitments. I'll show how Tithe uses Google Calendar access. Here in Settings, the user taps Connect Google Calendar."

**Shot 2 — OAuth consent grant, scopes visible (0:20–0:50)**
- On screen: tap Connect → the Google account chooser → the **consent screen**. Pause so the requested scope(s) and the app name are clearly readable. If possible, briefly show the URL bar with `client_id=`.
- Narration: "Tithe requests permission to create and manage only the calendars it makes, using the calendar.app.created scope. [If email requested: and the user's email, only to label the connection.] The user reviews and grants access. This is the OAuth client under verification — the client ID is shown here."

**Shot 3 — Calendar creation (0:50–1:20)**
- On screen: back in the app, a "Connected" confirmation; then cut to the user's Google Calendar (web or app) showing a new calendar named **"Tithe"** in the calendar list.
- Narration: "On connect, Tithe creates one dedicated calendar named Tithe in the user's Google Calendar. This is the only calendar Tithe ever touches. It does not access any other calendar."

**Shot 4 — Google → app sync (scope use #1: read) (1:20–1:55)**
- On screen: in Google Calendar, add an event to the Tithe calendar (e.g., "Deep work, 9–10am"). Cut to the app showing that event has become a scheduled focus session.
- Narration: "When the user adds an event to the Tithe calendar, Tithe reads it and turns it into a scheduled focus session in the app. This is why read access to the app-created calendar is needed."

**Shot 5 — App → Google sync (scope use #2: write) (1:55–2:30)**
- On screen: in the app, create or edit a focus session; cut to Google Calendar showing the matching event appear/update on the Tithe calendar. Then delete one in the app and show it disappear from the Tithe calendar.
- Narration: "When the user schedules, edits, or cancels a focus session in the app, Tithe creates, updates, or deletes the matching event on the Tithe calendar. This two-way sync is why create, update, and delete access to the app-created calendar is needed."

**Shot 6 — Disconnect + data deletion (2:30–3:00)**
- On screen: Settings → Disconnect Google Calendar → confirmation that access is revoked and data removed.
- Narration: "When the user disconnects, Tithe stops all access, deletes the stored tokens, and removes the synced data, consistent with Google's Limited Use requirements. Tithe uses Google Calendar data only to provide this scheduling feature — it is never sold, used for ads, or used to train models. Thank you for reviewing."

---

## 3. Submission notes (for Ireland)
- Homepage, privacy policy (with the Calendar + Limited Use clause), and terms must be **live** before submitting.
- The privacy policy URL on the consent screen must be the same domain as the authorized domain (`takeyourtithe.com`), verified in Google Search Console.
- Expect 1+ rounds of follow-up from Google; respond quickly — each round adds days.
- If asked to narrow scope, the answer is easy: we already use the narrowest (`calendar.app.created`).
