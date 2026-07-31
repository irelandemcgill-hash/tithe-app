# Ship-Readiness Review — `ui-ux-audit-polish` (29 commits, 88 files)

> 2026-06-04. Consolidated from parallel security-reviewer + code-reviewer passes over `git diff main...HEAD`, then verified against the live repo. This is the launch-hardening body of work (payments, KYC, consent, haptics).
> **Verdict: NOT ship-ready for real money yet.** The Swift/app layer is solid (no crash or data-loss risks). The blockers are all in the **backend money surface** (`backend/functions/index.js`, `backend/firestore.rules`). None block sandbox; all block production real-money.
> **Do not deploy backend to production until the CRITICAL + regulatory-HIGH items clear.** Production deploys remain founder-authorized.
>
> **UPDATE 2026-06-04 (commits e93759b + cffb036 — committed locally, NOT deployed):** Fixed in code — **C1** (firestore.rules block-list), **C2** (server amount cap), **C3** (Plaid webhook ES256 verification, built-in crypto, no new dep), **H1** (Settings re-link recreates Dwolla funding source), **H2** (deleteAccount consents), **H3** (consents deny rule), **H4** (error-code mapping), **H5** (HttpsError). **All CRITICAL + HIGH now resolved in code.** Still open — **M1** cross-user read (deferred, MEDIUM, needs community public-subdoc refactor) + the other MEDIUM/LOW items below. Validate by deploying to **sandbox** + re-running `e2e-money-path.js` (keep test amounts ≤ $100; confirm a real Plaid sandbox webhook still passes verification), then founder-authorize the production deploy.
>
> **SANDBOX VALIDATED 2026-06-04:** Deployed all 18 functions + firestore.rules to `tithe-app-192e5` (sandbox `.env`). Checks: (a) **#64 webhook reject path** — forged POST to plaidWebhook returns **HTTP 401** "Invalid webhook signature" (was 200 before); (b) **e2e-money-path.js — 7 ok / 0 fail** (real Plaid→Dwolla sandbox rail, no regression). Local `.env.bak-pre-plaid-flip` secret backup **deleted** (#68). NOT validated here (need an authenticated client / a genuine signed Plaid webhook): the #64 accept path, and the per-function client paths for #62/#63/#66/#67 — confirm via an on-device sandbox smoke test. **Production deploy NOT performed** — gated on Dwolla production approval (not issued) + counsel; founder-authorized only.

## Clean bills (earned — verified, not assumed)
- **SSN never persisted on-device or logged server-side** — verified in Screen9A, BankConnectionService, and index.js. Lives only in `@State`, snapshotted to a local constant for the Dwolla call, never stored/logged.
- **All money/PII Cloud Functions are `onCall` (authenticated)** — the only `onRequest` is `plaidWebhook` (must be public for Plaid; see C3).
- **ACH debit hard-fail guard works** — no debit proceeds without a stored authorization; both SettlementService and ConsequenceService fall to `.owed`. Cannot be bypassed.
- **Git history is clean** — only `.env.example` was ever committed; the real `.env` / `.env.bak` are gitignored and never tracked.
- **No SQLi / SSRF / insecure deserialization.** Dwolla idempotency primary path is correct. Reduce-motion gating uniform. The haptics migration is correct. No retain cycles in the money path.

---

## CRITICAL — block real-money production

- **C1 — Firestore rules let a client overwrite their own Dwolla funding-source URLs.** `backend/firestore.rules:7-12` blocks only `isInSession`/`plaid*` fields, NOT `dwollaSourceFundingUrl` / `dwollaDestFundingUrl` / `dwollaCustomerUrl`. `initiateDwollaTransfer` (index.js:616-617) reads those to decide what to debit. A malicious client could write a victim's funding-source URL and trigger an ACH debit against an account they don't own. **Fix:** add those fields to the rule block-list (Cloud-Functions-only writes via Admin SDK). Task #62.
- **C2 — No server-side max-amount cap on `initiateDwollaTransfer`** (index.js:604-605). Server only checks `amount > 0`; the $1–$100 limit is client-only. A forged callable request → arbitrarily large ACH debit. The Plaid balance check (index.js:673-676) is non-blocking (logs a warning, proceeds). **Fix:** server-side max cap (e.g. $100 launch) + make the balance check blocking. Task #63.
- **C3 — Plaid webhook has no JWS signature verification** (index.js:1329, `plaidWebhook` onRequest). Anyone who knows the URL can POST a fabricated event (e.g. `ITEM_LOGIN_REQUIRED`) for any `item_id`, flipping `plaidNeedsRelink` on targeted users (phishing/DoS vector). **Fix:** verify the `Plaid-Verification` JWT via `webhook_verification_key/get` before processing; reject failures with 400. Task #64.

## HIGH — fix before launch

- **H1 — Settings destination re-link never recreates the Dwolla funding source.** `SettingsView.swift:470-476` calls `exchangePublicToken` but not `createDwollaFundingSource(.destination)` (the onboarding path Screen9B:517-520 does). After changing the savings account in Settings, `dwollaDestFundingUrl` is stale → transfers credit the OLD account or fail. **Fix:** call `createDwollaFundingSource(purpose:.destination)` after the Settings re-link. Task #65.
- **H2 — `deleteAccount` does not delete the `consents` subcollection** (index.js:1280). The list omits `consents` (added this session via recordConsent/revokeBankAuthorization). After account deletion, ACH authorization text + IP addresses persist. Regulatory (CCPA/GDPR, App Store 5.1.1). **Fix:** add `"consents"` to the subcollections array. Task #66.
- **H3 — `consents` subcollection has no explicit Firestore rule.** Falls through to the `users/{uid}` write rule → a client can tamper with / delete their own consent audit records, undermining the server-authoritative trail `recordConsent` was built for. **Fix:** `match /users/{uid}/consents/{id} { allow read, write: if false; }` (Admin SDK bypasses rules). Task #62 (bundle with firestore.rules).
- **H4 — Raw Dwolla/Plaid `error.message` returned to the client** (index.js:559, 724, 817, 465, 578, 754, 296). Leaks operational/account-status detail. `insufficientFunds` is already mapped well — apply the same pattern everywhere. **Fix:** map to a fixed set of client codes; log raw server-side only. Task #67.
- **H5 — `throw new Error("unauthenticated")` instead of `HttpsError`** on 11 callables (index.js:66,119,189,312,381,484,598,773,1001,1059,1239). Client receives `functions/internal`, masking auth failures on the money path. recordConsent/revokeBankAuthorization already use HttpsError correctly. **Fix:** `throw new HttpsError("unauthenticated", ...)`. Task #67 (bundle with error mapping).

## MEDIUM (tracked here, not launch-gating)
- **M1 — Any authenticated user can read any other user's doc** (`firestore.rules:6`, `allow read: if request.auth != null`) — exposes financial metadata (dwollaCustomerUrl, identityVerified, etc.). Fix: `request.auth.uid == uid`; project public display fields into a separate sub-doc for the community feature. (Bundle with #62.)
- **M2 — Haptics Settings toggle missing.** `HapticPreferenceKeys.enabled` is registered + gated, and the design-system comment says "Surfaced in Settings beside Session Sounds," but SettingsView has no toggle. (Gap from this session's haptics work.) Fix: add `@AppStorage(HapticPreferenceKeys.enabled)` toggle row, or correct the comment.
- **M3 — Dwolla ToS consent recorded only on `.verified`** (Screen9A:244-249) — acceptance undocumented if Dwolla returns retry/unverified. Fix: record once whenever the box was checked at submit.
- **M4 — Idempotency fallback not transfer-unique** (index.js:690-693): `tithe-transfer-{uid}-{amount}` when sessionId missing → same-amount transfers in 24h dropped as dup. Fix: timestamp/UUID fallback, or require sessionId.
- **M5 — KYC fields not format-validated server-side** (index.js:390-394) — SSN/DOB/ZIP accepted as any truthy string before hitting Dwolla. Fix: regex-validate before the Dwolla call.
- **M6 — `authorizationText` in UserDefaults, not Keychain** (Screen9B:433, ConsequenceService:227, SettlementService:173) — jailbreak-manipulable client-side (server record is authoritative). Fix: Keychain for defense-in-depth.
- **M7 — consent IP capture uses spoofable `x-forwarded-for` fallback** (index.js:1163-1164, 1222-1223) + `createDwollaCustomer` falls back to `127.0.0.1` (index.js:395). Fix: use only `rawRequest.ip`; allow null over spoofable.

## LOW
- L1 — invite token uses `Math.random()` not `crypto.randomBytes` (index.js:1019) — large space + 48h expiry make it low-risk.
- L2 — `TitheHaptics.play` allocates a generator per call without `.prepare()` (TitheDesignSystem.swift:463-479) — ~5ms latency, perceptible on `.consequence`. Consider cached prepared generators.
- L3 — KYC DOB picker has no 18+ lower bound (Screen9A:109-112) → confusing submit-and-fail. Fix: cap the picker at -18y.
- L4 — force-unwrapped URL literals (LegalConsentView:8-11, Privacy/TermsView) — compile-time constants, never crash; tidy later.
- L5 — `keepAliveReviewer` hardcoded reviewer UID (index.js:25) — non-secret; gate behind env flag, disable post-review.

## Local hygiene (NOT a repo leak)
- **`backend/functions/.env.bak-pre-plaid-flip`** holds a Plaid PRODUCTION secret on disk. **Never committed** (gitignored, history verified clean). Risk is local-only. **Action:** delete the `.bak` (keep the live `.env` for deploys); rotate the Plaid prod secret only if this machine/file was ever shared. Task #68.

---

## Suggested sequence
1. Backend money-safety (founder-authorized deploy): C1, C2, H2, H3, H5, H4, M1 — all in index.js + firestore.rules, one focused PR, redeploy + re-run `e2e-money-path.js`.
2. C3 webhook verification (same PR or fast-follow).
3. App: H1 (Settings funding source), M2 (haptics toggle), M3 (consent-on-retry).
4. Mediums/lows as polish before submission.
5. Local: delete the `.env.bak`.

Tasks logged: #62–#68 (blockers + secret hygiene). Mediums/lows tracked in this doc.
