# Payments (Plaid + Dwolla) — Config & Verified Facts

_Last verified 2026-06-03 via `node e2e-money-path.js` (7/0, real sandbox calls, no mocks)._

## Environment config (LOCKED for now: sandbox + sandbox)

- **Plaid sandbox + Dwolla sandbox.** This is the intended config for verification
  and the first TestFlight beta: testers link FAKE banks (`user_good` / `pass_good`)
  and **no real money moves**. Production credentials come later, right before public launch.
- **`PLAID_ENV` and `DWOLLA_ENV` MUST match** (both sandbox, or both production).
  The Plaid→Dwolla processor-token bridge only works within the same environment.
- **Plaid uses a DIFFERENT secret per environment.** `PLAID_CLIENT_ID` is constant;
  `PLAID_SECRET` is sandbox-specific vs production-specific. Switching `PLAID_ENV`
  WITHOUT swapping `PLAID_SECRET` → `INVALID_API_KEYS` on every Plaid call (this was
  the bug: env=sandbox but the production secret was left in place).
- Env lives in `backend/functions/.env` (gitignored). Firebase Gen-2 loads it at
  deploy time, so **a redeploy is required after any `.env` change** for the cloud
  functions to pick it up. Verify deployed env in Cloud Console (Functions → Variables);
  `firebase functions:config:get` does NOT read Gen-2 env.

## Money-rail requirements (discovered, the hard way)

1. **Dwolla customer must be VERIFIED (`type: "personal"`), not `unverified`.**
   Me-to-me ACH (user's checking → user's savings — the `.future`/savings consequence)
   is restricted for unverified customers (`Restricted: Account or customer restricted`).
   Verified personal customers require KYC: `address1, city, state, postalCode,
   dateOfBirth, ssn` (last-4 for personal verified-lite). Sandbox auto-verifies
   valid-looking data.
2. **No `metadata` on the transfer POST.** Dwolla rejects it for this transfer type
   (`Metadata not supported for this type of transfer`). `sessionId` is persisted on
   our own Firestore transfer record instead. (Fixed in `initiateDwollaTransfer`.)
3. Plaid-processor-created funding sources come back `status=verified, type=bank`
   immediately (no micro-deposits needed) — that part is solid.

## How to re-verify anytime

```bash
cd backend/functions && node e2e-money-path.js
```
Direct Plaid+Dwolla sandbox calls, no mock fallbacks. 7/0 = the real rail works.
(`test-pipeline.js` only checks the deployed functions' guard rails, not the real path.)

## Open: verified-customer rework (decision pending)

`createDwollaCustomer` still creates `type: "unverified"`. The savings method needs
verified customers → onboarding must collect KYC (address/DOB/SSN last-4). Likely
scope KYC to savings-method users only (charity send + fitness don't need it).
Pending product decision before implementing + redeploying.
