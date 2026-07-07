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
