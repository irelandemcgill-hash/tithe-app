# The Witness, Slice 3 — the pipe: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development
> to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the consent mean something — sync transactions through a persisted
cursor, match them against an obligation inside the function, store only the match,
and discard everything else. Tested as a property, not promised as a comment.

**Spec:** `.planning/specs/2026-08-17-witness-slice-3-pipe.md` — read §3's three
positions first; §3.3 is the pin that matters most.

**Clearance chain:** counsel cleared the Transactions scope 2026-08-16; founder
granted this lane 2026-08-17 ("yes, kick off Slice 3"). **First `/transactions/sync`
call in production starts Transactions billing — but nothing here deploys; that
moment is the founder's deploy, not this lane.**

**Branch discipline:** branch `witness-slice-3` from the tip of `ui-ux-audit-polish`,
own worktree (`.claude/worktrees/witness-slice-3`), one writer. Liveness check twice
before writing. This lane is **backend-only except one thin client seam** (Task 5).

---

## Standing context every implementer needs

- **The signature layer is untouchable.** `verifyPlaidWebhook` (index.js:1478-1520)
  is production-grade; new webhook types ride BEHIND it. If you are editing crypto,
  you have left scope.
- **`/transactions/sync`, never `/transactions/get`.** Cursor lives on the
  `plaidItems/{itemId}` doc. An empty/absent cursor = first sync (full history at
  the 30-day floor). `has_more` pagination is mandatory — a single-page assumption
  is the classic silent-truncation bug.
- **Plaid mechanics to verify at implementation, then pin** (the Slice 2 correction
  earned this rule its place): exact `/transactions/sync` response shape (`added`,
  `modified`, `removed`, `next_cursor`, `has_more`), `/transactions/refresh` error
  codes (`PRODUCTS_NOT_SUPPORTED`), and the `TRANSACTIONS` webhook codes. Fix this
  plan visibly if the docs disagree.
- **Sign convention (Slice 1, binding):** Plaid positive = money OUT; a credit into
  savings is NEGATIVE. The Node port preserves amounts as received.
- **Backend harness:** jest as before; the plaid mock
  (`__tests__/mocks/plaid.js`) needs `transactionsSync` and `transactionsRefresh`
  added to `__plaidApiMocks` — module-level singletons like the others, so tests
  can assert "the money path never called Plaid."
- **Fake Firestore** (`admin.__fakeDb`) is the discard-proof instrument: §3.3's pin
  enumerates every collection after a full cycle and asserts no transaction docs.
- **House standard:** TDD, RED for the right reason, named mutants, inverse-edit
  reverts, floors computed against the merge-base and verified by execution.

---

## File structure (locked by this plan)

```
backend/functions/witnessRule.js                     ← NEW: the Node port (Task 1)
backend/functions/__tests__/witnessRule.test.js      ← NEW: parity suite (Task 1)
backend/functions/index.js                           ← MODIFY: webhook branch (Task 2), witnessCheck (Task 4)
backend/functions/transactionsSync.js                ← NEW: cursor + pagination + candidate filter (Task 3)
backend/functions/__tests__/transactionsSync.test.js ← NEW (Task 3)
backend/functions/__tests__/witnessCheck.test.js     ← NEW (Task 4)
backend/functions/__tests__/mocks/plaid.js           ← MODIFY: transactionsSync/Refresh mocks (Task 3)
Tithe/Services/WitnessCheckService.swift             ← NEW: thin callable seam, no UI (Task 5)
TitheTests/WitnessCheckServiceTests.swift            ← NEW (Task 5)
```

---

### Task 0 — verify the consequence doc shape (read-only, blocks nothing else)

The spec assumes `users/{uid}/consequences/{id}` carries enough to describe an
obligation (`amount` and `method` are verified; incurred time and settlement state
are not). **Task 4's callable takes the obligation's parameters FROM THE CLIENT**, so
this verification only decides what the stored match can cross-reference.

- [x] **VERIFIED 2026-08-17 — the assumption was wrong, and the design survives it:**
      no call site in `Tithe/`, `TitheWatch/`, or the extensions writes
      `users/{uid}/consequences` today. The rules comment ("ConsequenceService
      writes these", firestore.rules:66) is stale — current `ConsequenceService.swift`
      holds no Firestore write. Consequences live in SwiftData ONLY.
      Consequence for this lane: `witnessCheck` MUST take the obligation's
      parameters from the client (already the design, §4) — the server cannot
      discover obligations. Consequence beyond this lane, **flagged for founder**:
      `onConsequenceRecord` (index.js:687) triggers on a collection nothing
      populates, so the community stats shards' `redirectDelta` may never have
      been fed by consequences — the public "given to date" pipeline may be
      dormant. Verify before trusting any community total. Not this lane's fix.

### Task 1 — the Node witness rule, pin-for-pin with Swift

**What:** port `WitnessRule` + `WitnessCandidate`/`WitnessMatch` semantics to
`witnessRule.js`. Pure functions, no Firestore, no Plaid.

- [ ] **RED:** `witnessRule.test.js` mirrors EVERY Slice 1 pin — direction (a debit
      never matches), magnitude-to-the-cent, window (before-incurred never; beyond
      never; boundary pinned), uniqueness (a spent transaction id cannot settle a
      second obligation), earliest-wins, pending→posted via `pending_transaction_id`
      (updates, never duplicates), withdrawal (posted amount mismatch withdraws).
      Same 1970-epoch fixtures. Header comment in BOTH files names the parity
      contract and the sibling file.
- [ ] **GREEN**, then the Slice 1 mutants re-run against the port: drop-sign-check ·
      near-miss-amount · boundary-off-by-one · duplicate-settlement · latest-wins ·
      duplicate-on-posted · never-withdraw. Each named, killed, reverted.

### Task 2 — the webhook stops dropping the signal

**What:** `index.js:1553` admits `TRANSACTIONS`; `SYNC_UPDATES_AVAILABLE` sets
`syncReady: true` on the matching `plaidItems` doc (collectionGroup lookup by
`item_id`, the pattern line 1561 already uses). **The handler reads no transactions.**

- [ ] **RED:** callable-level webhook pins — TRANSACTIONS/SYNC_UPDATES_AVAILABLE
      flips `syncReady` on the right item *(mutant: flip on every item)* · other
      TRANSACTIONS codes are logged and ignored · ITEM/AUTH behavior byte-identical
      *(mutant: collapse the dispatch — kills the ITEM pin)* · an unverified
      signature still rejects before any of this *(existing pin extended, not moved)*.
- [ ] **GREEN**, mutation pass.

### Task 3 — the sync engine: cursor, pagination, candidate filter

> **DOCS VERIFIED 2026-08-17 (the mandated check) — two mechanics the sketch lacked:**
> - `removed` entries are OBJECTS: `{transaction_id, account_id}` — not bare ids.
> - **`TRANSACTIONS_SYNC_MUTATION_DURING_PAGINATION`**: if the underlying data
>   mutates mid-drain, "the entire pagination request loop must be restarted
>   beginning with the cursor for the first page" — the ORIGINAL stored cursor,
>   not the failed page's. Bounded restarts, then throw.
> - Cursor persistence rule, quoted: store the cursor "only after successfully
>   processing all pages for a complete update batch" — the engine RETURNS the
>   final cursor and the caller persists it after the drain; the engine never
>   writes Firestore.

**What (as corrected):** `transactionsSync.js` — `syncCandidates(plaidClient,
accessToken, storedCursor, destinationAccountID)`: loop `/transactions/sync` until
`!has_more`, restart from the ORIGINAL cursor on mid-drain mutation (bounded),
filter added+modified to the destination account's credits, map to the rule's
candidate shape (dates = UTC midnight epoch of Plaid's `date`), return
`{candidates, nextCursor, removedIds}`. Candidates exist only in memory; the
engine touches no Firestore.

- [ ] **RED:** multi-page pagination drains to `!has_more` *(mutant: read one page —
      the silent-truncation killer)* · cursor threads through pages and returns the
      LAST `next_cursor` *(mutant: return the first)* · filter keeps only credits on
      the destination account *(mutants: keep debits; keep other accounts)* ·
      `modified` updates and `removed` propagates · absent cursor = first sync.
- [ ] **GREEN** (mock `transactionsSync` added to the plaid mock), mutation pass.

### Task 4 — witnessCheck: refresh, sync, match, discard

> **CORRECTED 2026-08-17 before RED — two deviations from the sketch:**
> - **The callable does NOT accept `windowDays`.** A client-supplied window
>   would let a compromised client widen the collision surface until an
>   unrelated same-amount transfer matched. The window is the SERVER'S law:
>   `WINDOW_DAYS` in witnessRule.js, founder-tunable, in both languages.
> - **The consent guard's authority is Plaid's `consented_products`**
>   (verified verbatim from /item/get docs: products "the user has consented
>   to ... via Data Transparency Messaging"). Guard order: the plaidItem
>   doc's `transactionsConsented` flag short-circuits; when absent, ONE
>   /item/get asks Plaid, and a true answer is written back to the doc —
>   a backend-reported fact, exactly spec position 3.2's authority. No flag,
>   no consent, ZERO transaction calls.

**What (as corrected):** the callable — auth'd; takes `{obligationID, amount,
incurredAt}`; consent guard as above; `/transactions/refresh` best-effort
(`PRODUCTS_NOT_SUPPORTED` → flagged, sync continues); sync via Task 3; match via
Task 1 with the spent-set loaded from `users/{uid}/witness/*`; persist cursor
always + the match if found to `users/{uid}/witness/{obligationID}`; return
`{outcome: "match"|"noMatch"|"notConsented", refreshUnsupported: bool, match?}`.

- [ ] **RED, the §3.3 pin FIRST:** after a full match cycle, enumerate the fake
      Firestore — the ONLY new documents are the witness match and the cursor
      update; **zero transaction docs at rest** *(mutant: persist candidates "for
      debugging" — must die loudly)*.
- [ ] More pins: unauthenticated rejects before Plaid · unconsented item returns
      `notConsented` and calls neither refresh nor sync *(mutant: sync anyway —
      reading without consent is the one thing this product must never do)* ·
      a match settles nothing (no consequence doc is touched — Slice 4's boundary,
      pinned here) · refresh failure does not abort the sync path · the same
      transaction id cannot match a second obligation across calls (uniqueness
      persisted via the witness collection, not memory).
- [ ] **GREEN**, mutation pass.

### Task 5 — the client seam (no UI)

**What:** `WitnessCheckService.swift` — one method wrapping the callable, decoding
`match | noMatch | notConsented | refreshUnsupported` into a typed result. No view
consumes it; Slice 4 will.

- [ ] **RED:** decode pins for all four outcomes + unknown-outcome safety (an
      unrecognized server string decodes as a named `.unknown`, never a crash,
      never a match) *(mutant: default to .match — the lie that settles unpaid
      obligations)*. pbxproj 4-entry rule; names in the run log.
- [ ] **GREEN**, mutation pass.

---

## Gate ritual (close of lane)

- [ ] Backend + full iOS suites on the lane tip; floor bump vs merge-base
      (backend 34 + new; iOS 1043 + Task 5's), verified by execution.
- [ ] `merge(witness-slice-3)` into `ui-ux-audit-polish` after founder review.
- [ ] `.continue-here.md` + `STATUS.md` same-session; gate #1 → Slices 1–3 merged.
- [ ] **Founder-run, never this lane:** `firebase deploy` (which now carries BOTH
      Slice 2's token changes and this pipe — one deploy, one stamp) · the sandbox
      end-to-end walk with a real Plaid sandbox item before that deploy.

## What this lane refuses to do

Settlement (Slice 4) · surfaces (Slice 5) · attestation flow (Slice 4) · scheduled
refresh (flagged position, §5 of the spec) · crypto/signature edits · deploy, ever.
