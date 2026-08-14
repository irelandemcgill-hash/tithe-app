# Payments (Plaid + Dwolla) — Config & Verified Facts

> ## ⚠ HISTORICAL — Dwolla was removed on 2026-08-06
>
> **Correction added 2026-08-13.** Every statement below about `initiateDwollaTransfer`
> and its transfer controls describes a code path that **no longer exists**. The whole
> Dwolla integration, including the callable and its `MAX_TRANSFER_AMOUNT` constant, was
> deleted in `7c93a00` by founder ruling (2026-08-06). This document is kept as the
> record of what that rail did; it is **not** a description of the current backend.
>
> Two claims here have actively misled since:
> - **"Per-call cap — `MAX_TRANSFER_AMOUNT` (currently $100), hard reject above"** —
>   the symbol does not exist. **No server surface enforces an amount ceiling today.**
>   The only backend surface that reads an amount is the community-stats trigger
>   (`index.js:694-718`), which checks positivity only, has no upper bound, and gates
>   no money (task #54).
> - **"All server-side and authoritative even for stale clients"** — nothing below is
>   authoritative for anything now. The tithe amount cap is **$200** and lives solely in
>   the client's `TitheAmountPolicy` (founder ruling F2a, 2026-08-13). A real ceiling
>   arrives with the self-transfer rail (D1), not before.
>
> I read the deleted constant out of this file and told the founder a backend ceiling
> existed, which framed a ruling on a false premise. That is why this banner is here
> rather than a quiet edit further down.

_Env facts verified 2026-06-03 via `node e2e-money-path.js` (7/0, real sandbox calls, no mocks).
The transfer controls, kill-switch, and customer-creation deferral below were added/hardened in
**2026-07** and are **not yet re-verified end-to-end against a live sandbox** — re-run the e2e +
add emulator coverage before the next production deploy (see "Before deploying")._

## Environment config (LOCKED for now: sandbox + sandbox)

- **Plaid sandbox + Dwolla sandbox.** This is the intended config for verification
  and the first TestFlight beta: testers link FAKE banks (`user_good` / `pass_good`)
  and **no real money moves**. Production credentials come later, right before public launch.
- **`PLAID_ENV` and `DWOLLA_ENV` MUST match** (both sandbox, or both production).
  The Plaid→Dwolla processor-token bridge only works within the same environment.
- **Plaid uses a DIFFERENT secret per environment.** `PLAID_CLIENT_ID` is constant;
  `PLAID_SECRET` is sandbox-specific vs production-specific. Switching `PLAID_ENV`
  WITHOUT swapping `PLAID_SECRET` → `INVALID_API_KEYS` on every Plaid call.
- Env lives in `backend/functions/.env` (gitignored). Firebase Gen-2 loads it at
  deploy time, so **a redeploy is required after any `.env` change**. Verify deployed
  env in Cloud Console (Functions → Variables); `firebase functions:config:get` does
  NOT read Gen-2 env.

## Money-rail requirements (discovered, the hard way)

1. **Dwolla customer must be VERIFIED (`type: "personal"`), not `unverified`.**
   Me-to-me ACH (user's checking → user's savings — the `.future`/savings consequence)
   is restricted for unverified customers. Verified personal customers require KYC:
   `address1, city, state, postalCode, dateOfBirth, ssn` (last-4 for personal
   verified-lite). Sandbox auto-verifies valid-looking data. **SSN is last-4 only,
   pass-through, never persisted or logged.**
2. **No `metadata` on the transfer POST.** Dwolla rejects it for this transfer type.
   `sessionId` is persisted on our own Firestore transfer record instead.
3. Plaid-processor-created funding sources come back `status=verified, type=bank`
   immediately (no micro-deposits needed).

## Dwolla customer creation — deferred to the savings/KYC path (2026-07, `0d5b8da`)

- `AuthService` **no longer** creates a Dwolla customer at sign-up (the eager background
  Task was removed). Members on the charity (`.cause`, routed to Every.org) or wellbeing
  (`.fitness`, Apple-Watch-verified, no money) paths share **nothing** with Dwolla.
- The Dwolla customer is created — or upgraded to verified — **only** at KYC submit
  (`Screen9A_KYCCollection.swift:249` → `createDwollaCustomer`), which the savings
  (`.future`) path requires. Verified this keeps the savings rail intact.
- Data-minimization decision (2026-07-06). **Legacy note:** members who signed up
  before this change already have Dwolla customers; those + any pre-deferral unverified
  customers fold into the `deleteAccount` purge (counsel Q2, queued — untouched for now).

## Transfer controls in `initiateDwollaTransfer` (the real ACH money path)

All server-side and authoritative even for stale clients:

- **Per-call cap** — `MAX_TRANSFER_AMOUNT` (currently **$100**), hard reject above.
- **`sessionId` required** (review F5) — rejects missing / non-string / `"unknown"`.
  Guarantees the Dwolla `Idempotency-Key` is always `tithe-transfer-<uid>-<sessionId>`,
  so a retry (network blip, double-tap) dedupes to the SAME transfer rather than moving
  money twice. The sole client caller (`SavingsConsequenceService`) always sends a real
  sessionId (fresh consequence = session UUID; settlement = `settle-<recordId>`).
- **Duplicate-session dedup** — before any POST, an existing non-failed transfer for the
  same sessionId short-circuits (returns it, no new POST).
- **Velocity limit — 10 transfers / user / hour**, two layers:
  (a) a rolling-window count over the audit records, and
  (b) a **transactional slot reservation** (review F1) incremented in a Firestore
  transaction BEFORE the Dwolla POST — closes the parallel-burst window the rolling
  count alone can't (records are written only after Dwolla succeeds). The slot is
  released on every non-transfer exit. **2026-07 review fixes:** a 2xx Dwolla success
  with no `Location` header no longer falls into the release path (it was handing
  capacity back for a real transfer — now returns success-with-unknown-id, slot stays
  consumed); and an idempotent retry that Dwolla dedupes now releases its duplicate slot
  (was double-counting). Both were rate-limit *accuracy*, never money integrity. The
  counter doc is Cloud-Functions-only (`firestore.rules` → `users/{uid}/counters` deny-all).
- **Audit-write containment** (review F2) — the Firestore transfer-record write is in
  its own try/catch: a Firestore failure AFTER Dwolla succeeded never reports a real
  transfer as failed (webhook/polling reconciles). It uses `create()` not `set()`
  (review F6) so a retry can't regress a webhook-delivered terminal status back to
  `pending`.
- **Balance check** — non-blocking Plaid balance read; insufficient funds rejects before
  the POST (and releases the slot).

## Savings kill-switch (`config/launch.savingsEnabled`) — 2026-07, `95ec1ad`

- Turns the savings/`.future` rail dark **server-side, no binary change**: write
  `{ savingsEnabled: false }` to the Firestore doc `config/launch`.
- **Fails OPEN at every layer** — absent doc/field, read error, unreachable network, or
  malformed payload all mean ENABLED (today's shipped behavior). Adopting the code
  changes nothing until someone deliberately writes `false`.
- Backend `isSavingsEnabled()` gates `createDwollaCustomer` + `initiateDwollaTransfer`
  (throw `failed-precondition` when off — authoritative). `getLaunchConfig`
  (unauthenticated; returns only the boolean) mirrors it to iOS `LaunchConfigService`,
  which hides the savings card in `Screen6_Redirect`. Charity + fitness are NEVER gated.
- Throwing the switch is a real money-stopping action for savings — flip it deliberately.

## Dwolla webhook (`dwollaWebhook`) — ACH status push

- HMAC-SHA256-verified (`X-Request-Signature-SHA-256`), **fails closed**. Maps
  `_completed / _failed / _cancelled` → `processed / failed / cancelled`; other topics
  are acked-and-ignored. Needs `DWOLLA_WEBHOOK_SECRET` in `.env` + a Dwolla subscription
  pointed at the deployed URL with the same secret (founder setup).
- **Gap:** ACH returns/reversals (R-codes) can arrive under un-mapped topics — polling
  (`getDwollaTransferStatus`) remains the backstop; do not treat the webhook as complete
  coverage for returns.

## Before deploying (NOTHING in this section is live yet)

- **The agent never runs `firebase deploy`.** Deploy is a founder action, gated on
  counsel review + Dwolla **production approval** (both pending as of 2026-07-06). None
  of the 2026-07 changes are on the live rail.
- Re-run `cd backend/functions && node e2e-money-path.js` (real sandbox, no mocks) and
  add emulator coverage for the velocity counter + the kill-switch gate before the
  production cutover.
- The transactional velocity counter is reasoned-correct and syntax-clean (`node -c`)
  but has **not** been emulator-load-tested under real concurrency.

## How to re-verify anytime

```bash
cd backend/functions && node e2e-money-path.js
```
Direct Plaid+Dwolla sandbox calls, no mock fallbacks. 7/0 = the real rail works.
(`test-pipeline.js` only checks the deployed functions' guard rails, not the real path.)
