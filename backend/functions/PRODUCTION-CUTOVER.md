# Production Cutover Plan — Plaid + Dwolla → production

**Status:** BLOCKED on Dwolla production approval (in progress, Ireland). Do NOT cut over until
production keys are issued. This is the runbook for when they are.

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
3. `firebase deploy --only functions --project tithe-app-192e5` (user-authorized; Gen-2 loads
   `.env` at deploy, so this propagates the production env).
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
