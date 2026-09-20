# Production deploy runbook — CURRENT (rewritten 2026-09-20)

> **The text below the line "SUPERSEDED" is the July plan (Plaid + Dwolla). Dwolla was removed on
> 2026-08-06 and nothing in it is current. Do not follow it.** This section is the runbook for the
> launch deploy. Written by the engineering agent from the code at `1c95c5c`; the founder runs every
> command. The agent never deploys and never sees a secret.

## 0. STOP FIRST — two things found on this Mac on 2026-09-20

1. **`backend/functions/.env` does not exist on this machine.** It is git-ignored
   (`.gitignore:16`), so it did not come across in the September machine migration; only
   `.env.example` is here. Firebase reads that file AT DEPLOY TIME and ships its values with the
   functions. **A `firebase deploy --only functions` from this Mac today would deploy functions
   with no Plaid credentials and with `PLAID_ENV` unset, which the code reads as SANDBOX**
   (`index.js:96-100`: production only when `PLAID_ENV === "production"`). Bank linking would break
   for every member. Recreate the file first (step 2).
2. **The Firebase CLI is not installed** (`firebase: not found`), and `/usr/bin/java` is macOS's
   placeholder, not a Java runtime, so the rules emulator cannot start. Step 1 installs both.

## 1. Tools (once)

```bash
brew install openjdk
```
```bash
npm install -g firebase-tools
```
```bash
firebase login
```
Then check: `firebase projects:list` must show `tithe-app-192e5`.

## 2. Recreate `backend/functions/.env` (you, by hand; never paste values into a chat)

Copy the template, then fill each value from its own dashboard:
```bash
cp backend/functions/.env.example backend/functions/.env
```
| Name | Where the value comes from |
|---|---|
| `PLAID_CLIENT_ID`, `PLAID_SECRET` | Plaid dashboard → Developers → Keys. Use the **Production** secret |
| `PLAID_ENV` | the literal word `production` |
| `PLAID_REDIRECT_URI` | `https://app.takeyourtithe.com/oauth` (must match the dashboard's allowed redirect URI and `PlaidConfiguration.swift:23`) |
| `PLAID_WEBHOOK_URL` | the deployed `plaidWebhook` function's URL (`https://us-central1-tithe-app-192e5.cloudfunctions.net/plaidWebhook`) |
| `GOOGLE_OAUTH_IOS_CLIENT_ID`, `GOOGLE_OAUTH_REDIRECT_URI` | Google Cloud console → Credentials, the iOS OAuth client |

If the old Mac or a backup still has the previous `.env`, copying that file across is the safest
route: then change nothing except confirming `PLAID_ENV=production`. **No `DWOLLA_*` line belongs
in it any more.** To see what production runs TODAY before you change anything: Firebase console →
Functions → any function → "Source"/"Variables", or `firebase functions:config:get` is NOT where
these live (they are dotenv values, shown per function in the Cloud console under
"Runtime environment variables").

## 3. Before deploying: the tests this machine can now run

```bash
cd backend/functions && npm test
```
Expect `Tests: 153 passed`.
```bash
cd backend && npm run test:rules
```
This has NEVER been run (it needs the Java runtime from step 1). It covers the `users/{uid}`
create branch (FD-127(5)) and the invite keys (FD-129(b)). If anything fails, stop and tell the
agent; do not deploy rules.

## 4. Deploy, functions first

```bash
cd backend && firebase deploy --only functions --project tithe-app-192e5
```
What this deploy carries that production does not have yet: the witness rule's same-day match
(`b82c614`), one check resolving every outstanding obligation plus attest after the window
(`ef24b7c`, `47f6f83`), Plaid Identity dropped (`8d864fc`), the 60-second refresh cooldown
(`168a397`), the community totals cap (`1fb4670`). Nineteen functions are exported
(`index.js`: `getLaunchConfig` … `plaidWebhook`); the CLI lists each as it updates. If it asks to
DELETE a function that is no longer in source, read the name before answering.

Then rules, only after step 3's rules tests are green:
```bash
cd backend && firebase deploy --only firestore:rules --project tithe-app-192e5
```

Hosting needs NO deploy: `tithe-app-192e5.web.app` already serves the association file and
`/oauth`, byte-identical to `backend/public/` (checked 2026-09-20). The custom domain
`app.takeyourtithe.com` is a CNAME in Netlify DNS; its certificate is issued by Firebase.

## 5. Turn savings on (after the functions deploy)

Firestore console → `config/launch` → set `savingsEnabled` to the boolean `true`. The server
treats anything else, including a missing document, as off (`index.js:49-56`), and the app then
shows two paths instead of three (`LaunchConfigService.swift:36-60`). Check both states once:
with it `true`, a fresh install's path screen shows Future; set it `false`, relaunch, Future is
gone; set it back to `true`.

## 6. Verify, then stamp

```bash
curl -sI https://app.takeyourtithe.com/.well-known/apple-app-site-association
```
Expect `HTTP/2 200` and `content-type: application/json`.
```bash
curl -s "https://app-site-association.cdn-apple.com/a/v1/app.takeyourtithe.com"
```
Expect the same JSON (Apple's cache can lag by up to a day; install a fresh build after it
appears, because iOS fetches the file at install).

In the app, Release build, real device: link a bank on the Future path (Plaid must open its
PRODUCTION institution list, not "Platypus"/sandbox banks: that is the visible proof of
`PLAID_ENV`). Then Leg A2 and Leg I of `.planning/QA-RUNSHEET-BUILD29.md`.

Finally append one line per deploy to `backend/functions/DEPLOYED.md` (UTC time, the commit you
deployed from, the scope, who, notes) and commit it the same sitting. If you give the agent the
time and the commit, it will write the line.

## 7. If something goes wrong

Functions: redeploy the previous commit (`git checkout <previous> -- backend/functions` on a
scratch branch, deploy, then return). Rules: the Firebase console keeps rule history with a
one-click rollback. Savings: set `savingsEnabled` to `false`; Future disappears from every path
surface within one launch. Nothing in this runbook moves money: Tithe holds no funds and has no
transfer function.

---

# SUPERSEDED 2026-09-20 — the July plan, kept for history only

# Production Cutover Plan — Plaid + Dwolla → production

**Status:** BLOCKED on Dwolla production approval (in progress, Ireland) **and counsel sign-off**.
Do NOT cut over until production keys are issued AND counsel has reviewed the money-rail changes.
This is the runbook for when they are. Founder-run — the agent never deploys.

---

## 2026-07-06 update — this cutover now ALSO carries the money-hardening + kill-switch

Three reviewed money-path changes landed after this runbook was first written. All are **inert in
production until this deploy**:
- **`658ced1`** — `initiateDwollaTransfer` hardening: required `sessionId`, transactional
  velocity-slot reservation, `create()`-not-`set()` audit write, contained audit-write failure.
  Reviewed twice (internal + adversarial `tithe-payments-eng`).
- **`95ec1ad`** — **savings kill-switch**: server gates on `createDwollaCustomer` +
  `initiateDwollaTransfer` + a `getLaunchConfig` callable, mirrored in-app. **Fails OPEN** —
  absent/error = enabled — so deploying changes nothing until you deliberately set
  `savingsEnabled:false`.
- **`0d5b8da`** — Dwolla customer creation deferred to the savings KYC path (iOS-only; already in
  build ≥ 10). **Counsel is mid-review on this data-sharing change (Q1/Q2) — do not deploy the
  backend before counsel signs off.**
- Pending from the earlier audit (`f549dd9` / `#100`): the **`dwollaWebhook`** + the transfer
  velocity / `transferLookup` firestore rules.

**Gate:** two independent code reviews done/finishing; **counsel review (returns ~Jul 13) is still
required** before this deploy.

### Additions to the steps below
- **Deploy rules too** — step 3's command must be `--only functions,firestore:rules` (the new
  `counters` + `transferLookup` rules are Cloud-Functions-only; without them the velocity counter
  and webhook lookup are unprotected/absent).
- **Webhook secret (one-time):** `openssl rand -hex 32` → add `DWOLLA_WEBHOOK_SECRET=<value>` to
  `backend/functions/.env`; after deploy, create the Dwolla webhook subscription pointing at
  `https://us-central1-tithe-app-192e5.cloudfunctions.net/dwollaWebhook` with the SAME secret
  (Dwolla dashboard → Webhooks). Sandbox + production need separate subscriptions.

### Kill-switch verification — do BOTH states after the $1 smoke test
1. **Enabled (default):** with no `config/launch` doc (or `savingsEnabled` absent), confirm the
   savings path is offered and the $1 transfer works (the smoke test below already covers this).
2. **Disabled:** in Firestore set doc `config/launch` → `{ savingsEnabled: false }`. Confirm
   (a) `initiateDwollaTransfer` + `createDwollaCustomer` now reject with `failed-precondition`;
   (b) a fresh app launch hides the savings card in Screen6 (the iOS mirror reads `getLaunchConfig`).
   Then **delete the field / set `true`** to re-enable and confirm it returns.
3. This is the launch de-risk: if Dwolla approval slips at the Jul 25 gate, ship with savings dark
   by config — no binary change.

---

## Pre-reqs (confirm before cutover)
- [ ] **Dwolla production** KEY + SECRET issued (from the approved production account).
- [ ] **Plaid production access** confirmed enabled. (Plaid has its own production gate. The
      `.env.bak-pre-plaid-flip` shows a production Plaid secret existed previously, so prod
      access is likely already granted — verify in the Plaid dashboard and grab the current
      **production** secret. `PLAID_CLIENT_ID` is the same across environments.)
- [ ] Production webhook + redirect URIs registered in the Plaid dashboard for production
      (`PLAID_WEBHOOK_URL`, `PLAID_REDIRECT_URI` are already the production app URLs).

## Steps (when keys are in hand)
1. Back up the current sandbox env: copy `backend/functions/.env` → `.env.sandbox-bak`.
2. Edit `backend/functions/.env`:
   - `PLAID_ENV=production`
   - `PLAID_SECRET=<plaid production secret>`  (env and secret MUST match — this was the v1 bug)
   - `DWOLLA_ENV=production`
   - `DWOLLA_KEY=<dwolla prod key>` · `DWOLLA_SECRET=<dwolla prod secret>`
   - keep `PLAID_CLIENT_ID`, `PLAID_REDIRECT_URI`, `PLAID_WEBHOOK_URL`.
3. `firebase deploy --only functions,firestore:rules --project tithe-app-192e5` (user-authorized;
   Gen-2 loads `.env` at deploy, so this propagates the production env; rules ship the new
   `counters` + `transferLookup` locks — see the 2026-07-06 section above).
4. Verify deployed env in Cloud Console (Functions → a function → Variables) shows `production`.

## Verification — READ THIS
**`e2e-money-path.js` is SANDBOX-ONLY** (it mints a Plaid *sandbox* public token; that call
fails in production). It does NOT validate production. Production verification is the **founder
real-money smoke test through the actual app**:
1. Real Plaid Link of a real checking account (+ a savings account for the me-to-me path).
2. Complete the KYC screen with real data → `createDwollaCustomer` returns a **verified**
   customer (watch for `status` = retry/document/suspended — real KYC actually adjudicates,
   unlike sandbox auto-verify).
3. Run a real **$1** savings transfer (checking → savings). (A $1 charity donation on
   Every.org belongs in general launch QA, not here — charity is Dwolla-independent and
   verifies nothing about this cutover; see `.planning/risk/CHARITY-RAIL-PRE-DECISION-MEMO.md`.)
4. Confirm the transfer record + status, and check `firebase functions:log` shows **no `mock`
   lines** and no errors.

## Rollback
Restore `.env.sandbox-bak` → redeploy. Sandbox is non-destructive (no real money), so reverting
is safe at any point.

## Production-specific watch-items
- Real KYC may not auto-verify. `createDwollaCustomer` already returns `status` / `verified`;
  the app must handle non-verified states (prompt to re-enter / fall back). Confirm the KYC
  screen surfaces this.
- Real ACH settles over days (pending → processed); `getDwollaTransferStatus` polling already
  handles this. Don't expect instant "processed" like sandbox.
- `Idempotency-Key` is already set on transfers (no duplicate ACH on retry).
- Plaid production has real bank coverage + stricter rate limits than sandbox.
