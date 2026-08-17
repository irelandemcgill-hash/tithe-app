# The Witness, Slice 3 — the pipe: design

**Status:** design — no founder gates identified; one cost-policy position flagged (§5)
**Parent:** `.planning/specs/2026-08-13-witness-design.md` (Ruling H · attestation option C)
**Upstream:** Slice 1 (the rule, Swift, merged) · Slice 2 (consent, merged `11c9968`,
deploy pending). **This slice makes the consent mean something: data flows, matches
land, raw history dies in the function.**
**Founder grant for this lane:** "yes, kick off Slice 3" (working session, 2026-08-17).
Deploy remains founder-run. Billing note: first `/transactions/sync` call activates
Transactions billing ($0.30/connected account/month, founder-approved Aug 6).

---

## 1. What this slice is

Consent (Slice 2) lets Plaid share transactions; nothing in Tithe asks for them yet.
Slice 3 is the asking:

1. The **webhook** stops dropping `SYNC_UPDATES_AVAILABLE` — Plaid's "new data is
   ready" signal becomes a routed event instead of a logged discard.
2. **`/transactions/sync`** with a **persisted cursor** and pagination — the only
   correct way to read; never `/transactions/get`.
3. **`/transactions/refresh`** on demand — collapses Plaid's polling latency to
   seconds-to-minutes when an obligation is actually being checked.
4. **Match-and-discard, server-side** — candidates are matched against an outstanding
   obligation inside the function; only the match is stored; raw history is never
   persisted, never sent to the client, never leaves the function.

## 2. What exists today — verified in code, 2026-08-17

| Fact | Evidence |
|---|---|
| Webhook dispatch drops everything except ITEM and AUTH: `if (webhook_type !== "ITEM" && webhook_type !== "AUTH")` → ignore. This is the one line the signal dies on. | `index.js:1553` |
| The webhook's **signature layer is already production-grade**: ES256 JWS verify, alg pinning, replay guard (5 min), raw-body hash. Slice 3 touches NONE of it — new types ride the existing verified path. | `index.js:1478-1520` |
| `plaidItems/{itemId}` docs carry `accessToken`, `itemId`, `createdAt`, optional `purpose`, `accountId` — the natural home for the sync cursor. | `index.js:193-210` |
| **Firestore holds consequence records**: `users/{uid}/consequences/{id}` with at least `amount` and `method` (the stats trigger reads both). Settlement fields (`settledAt`, incurred time) **unverified — Task 0 of the plan verifies the full doc shape before anything depends on it.** | `index.js:687-712` |
| The witness rule exists in **Swift only** (`WitnessRule.swift`, pure, 21 pins). Node has no matching logic. | Slice 1 merge `6b1fdc3` |
| `witnessConsentGranted` gates the client; server-side the Item's granted products are the authority. | Slice 2, `f3e535f` |

## 3. The three positions this design takes

### 3.1 Matching runs server-side — so the rule is ported to Node, pin-for-pin

The parent spec's privacy rule ("raw transaction history … never leaves the function")
makes server-side matching non-negotiable: candidates exist only inside the function.
But the rule was built in Swift. Therefore Slice 3 **ports `WitnessRule` to Node** —
and the port's test suite **mirrors every Slice 1 pin one-for-one** (direction,
magnitude, window, uniqueness, earliest-wins, pending→posted, withdrawal), same
fixtures, same mutants. Both files carry a parity header naming the other: a rule
change that lands in one language without the other is a drift bug the suites are
built to catch. The Swift rule stays — Slice 4's client-side reconciliation uses it.

### 3.2 Pull-first, webhook-assisted — refresh only with a purpose

`/transactions/refresh` is called **only** when an obligation is actually being
checked (the witness callable, §4) — never on a schedule, never speculatively.
`SYNC_UPDATES_AVAILABLE` marks the item as having fresh data; the next check drains
it via the cursor. This keeps Refresh billing proportional to real verification
moments and honors the consent copy: Tithe looks *for the transfer you said you'd
make*, not at everything, always.

### 3.3 Match-and-discard is a tested property, not a comment

The pin that matters most in this slice: **after a full sync-and-match cycle, the
fake Firestore contains zero transaction documents** — only the match (transaction
id, amount, date, pending flag) on the witness record, and the advanced cursor on the
item. A mutant that persists candidates "for debugging" must die loudly.

## 4. Shape of the pipe (one callable, one webhook branch)

```
witnessCheck (callable, auth'd)
  ← client passes the obligation's parameters (amount, incurredAt, windowDays)
    — the member's own obligation, nothing sensitive crossing that wasn't theirs
  1. load plaidItem (consented item; else NOT_CONSENTED → attestation path)
  2. /transactions/refresh  (on-demand; PRODUCTS_NOT_SUPPORTED → named state)
  3. /transactions/sync from stored cursor, paginate has_more, collect candidates
     (destination account only, credits only — filtered in-function)
  4. run the ported rule against the obligation
  5. persist: cursor always; the match if found (users/{uid}/witness/{obligationId})
  6. discard candidates; return match | noMatch | notConsented | refreshUnsupported

plaidWebhook: TRANSACTIONS/SYNC_UPDATES_AVAILABLE
  → set plaidItems/{itemId}.syncReady = true (a hint, not a data pull —
    the webhook handler still reads no transactions)
```

Client-side in this slice: **nothing member-visible.** A thin service method calling
`witnessCheck` lands so Slice 4 has a seam, but no UI consumes it yet.

## 5. Flagged position (proceeding unless overruled)

**Refresh cadence = on-demand only, no background schedule.** Cheapest, most honest
reading of the consent copy; a member who never breaks focus generates zero
Transactions traffic beyond the monthly per-account fee. If launch data shows
verification latency hurting, a scheduled refresh is a one-line policy change —
behind a config flag, deployable then, not now.

## 6. Scope refusals

- **No settlement.** The match is stored; nothing marks a `ConsequenceRecord`
  settled — that is Slice 4, where un-settle/withdrawal also lives.
- **No surfaces.** No UI states, no Ledger changes (Slice 5).
- **No attestation flow** — Slice 4; this slice only *names* the structural-fallback
  states the callable returns.
- **Never initiate, transmit, hold, instruct. No transfer callable, ever.**
- **No deploy.** Staged and tested; founder deploys and stamps.

## 7. Done means

- A consented sandbox item can be checked end-to-end in the jest harness: webhook
  hint → witnessCheck → match stored, cursor advanced, **zero raw transactions at
  rest** — pinned, mutation-verified.
- The Node rule's parity suite mirrors all Slice 1 pins, green.
- The webhook accepts TRANSACTIONS without touching the signature layer, pinned.
