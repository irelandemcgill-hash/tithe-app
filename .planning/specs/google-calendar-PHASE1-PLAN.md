# Google Calendar — Phase 1 Build Plan (Connect + Tokens + Tithe Calendar)

> Phase 1 of the Calendar epic (task #59). Parent spec: `google-calendar-integration.md`. Authored 2026-06-05.
> Goal of Phase 1: a user connects their Google account once → Tithe creates a dedicated "Tithe" calendar in their account → connection state is stored server-side. No sync yet (that's Phase 2+).

## HARD PREREQUISITE — task #60 (founder, Google Cloud Console)
Phase 1 cannot be tested end-to-end until #60 delivers **one iOS OAuth client ID** from the Google Cloud console (project `tithe-app-192e5`, bundle ID `com.takeyourtithe.tithe`). Native apps use **PKCE**, so there is **no client secret** — the iOS `client_id` is the only credential. It provides: the `client_id` (the server uses it + the PKCE `code_verifier` for the token exchange) and the reversed-client-ID **URL scheme** for `Info.plist`. The OAuth **consent screen** must also be configured (External, scope `calendar.app.created`, your account added as a test user).

The **code/scaffolding below is buildable now in parallel**; only the live OAuth exchange + calendar creation need #60's client ID + configured consent screen to run.

## Proposed implementation decisions (my recommendation — adjust if you disagree)
1. **Google API access: the `googleapis` npm SDK** (needs one `npm install` in `backend/functions`). Cleaner token refresh + Calendar API + (later) `events.watch` than hand-rolled REST. *Alt:* direct REST to `oauth2.googleapis.com/token` + Calendar v3 (no dependency, like the webhook-verification approach, but more code). Recommend the SDK for a flagship feature that makes many Calendar calls across Phases 2–7.
2. **iOS OAuth grant: `ASWebAuthenticationSession`** with a custom-scheme callback (reversed iOS client ID). Standard, ephemeral, self-contained — no reliance on the universal-link round-trip. The existing Plaid universal-link infra (`TitheApp.swift` `.onOpenURL` / `applinks:`) stays the fallback reference.
3. **Connect entry point (Phase 1): Settings only** — a "Connect Google Calendar" row showing connect/connected state. Expand to onboarding / Starting Schedule in a later phase once the flow is proven.

## Build items

### Backend (`backend/functions/index.js` + `firestore.rules`)
- **`connectGoogleCalendar` (onCall)** — receives `{ authCode, codeVerifier }` from the device → exchanges for access + refresh tokens server-side using the **iOS client_id + PKCE code_verifier (no secret)**, with `access_type=offline` for a refresh token → stores the **refresh token** in `users/{uid}/integrations/googleCalendar` (server-only, via Admin SDK) → calls `calendars.insert` to create the dedicated **"Tithe"** secondary calendar → stores `titheCalendarId`. Returns `{ success, calendarCreated, accountEmail? }`. Use `HttpsError` for auth (match the L5 pattern). Log only uid/status — never the token (match the SSN log-hygiene discipline).
- **`getGoogleAccessToken(uid)` helper** — mint a fresh access token from the stored refresh token (used here for calendar creation; reused by Phases 2–3).
- **`.env`** — add `GOOGLE_OAUTH_IOS_CLIENT_ID` and `GOOGLE_OAUTH_REDIRECT_URI` (the reversed-client-ID scheme). **No client secret** (PKCE public client). Gen2 bakes these at deploy.
- **`firestore.rules`** — add `match /users/{uid}/integrations/{doc} { allow read, write: if false; }` (server-only, mirrors the `plaidItems` / `consents` deny rules). The refresh token must never be client-readable.

### iOS
- **`GoogleCalendarService.swift` (NEW)** — `@Published` connection state (`connected`, `titheCalendarId`, `accountEmail`); launches the OAuth grant via `ASWebAuthenticationSession`; captures the auth code; calls `connectGoogleCalendar` via `Functions.functions().httpsCallable` (mirror `BankConnectionService`). NOTE: new file → **pbxproj registration required** (the LegalConsentView fileRef gotcha — register against the correct group/path).
- **Settings connect row** — "Connect Google Calendar" → triggers the flow; shows connected account + a disconnect affordance (disconnect logic is Phase 7, but stub the row).
- **`Info.plist`** — add the reversed-iOS-client-ID URL scheme (from #60) under `CFBundleURLTypes` for the OAuth callback.

### Firestore integration doc shape (`users/{uid}/integrations/googleCalendar`)
`refreshToken` (server-only), `titheCalendarId`, `accountEmail`, `connectedAt`, `scope`, `watchChannel` (placeholder for Phase 2). No access/ID tokens persisted (refresh only).

## Build order
1. **#60 (founder):** create the two OAuth clients → hand me the web client_id/secret + the iOS reversed-client-ID scheme.
2. **Backend:** `connectGoogleCalendar` + `getGoogleAccessToken` + `.env` + firestore.rules; deploy to sandbox.
3. **iOS:** `GoogleCalendarService` + Settings row + `Info.plist` scheme + pbxproj.
4. **Test:** connect round trip → "Tithe" calendar appears in the Google account → app shows connected → refresh token present server-side, denied to client.

## Buildable now (parallel to #60) vs blocked
- **Now:** the `connectGoogleCalendar`/helper function skeletons, firestore.rules deny rule, `GoogleCalendarService` structure, the Settings row, the integration-doc schema. (Won't run end-to-end without #60, but compiles + deploys + is review-ready.)
- **Blocked on #60:** the live token exchange, calendar creation, and any real connect test (needs the client credentials + a verified consent screen).

## Acceptance criteria (Phase 1)
1. User taps "Connect Google Calendar" → Google consent (verified screen via #60) → grants → a calendar named **"Tithe"** appears in their Google account.
2. App shows a connected state (account email).
3. Refresh token stored **server-side only**; `firestore.rules` denies client read/write of the integration doc (verify with the rules simulator / a client read attempt).
4. No token in Cloud Functions logs.
5. Deployed + tested on **sandbox**; production gated as usual.

## Out of scope for Phase 1 (later phases)
Two-way sync + `events.watch` webhooks (Phase 2–3), conflict + in-flight lock (Phase 4), stakes (Phase 5), Starting Schedule seam (Phase 6), disconnect/data-deletion + a11y (Phase 7). NOTE: the published privacy clause (#61) promises disconnect deletion + the in-flight lock — those (Phases 4 + 7) must land before the policy goes live.
