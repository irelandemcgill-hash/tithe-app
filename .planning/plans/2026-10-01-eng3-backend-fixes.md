# ENG-3 backend fixes C-1 to C-4: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: use superpowers:subagent-driven-development. Steps use checkbox (`- [ ]`) syntax.

**Goal:** Build the four backend fixes converted by register §T addendum 52 ("convert ENG-3"). They are the C-1 server half, C-2, C-3 and C-4 from `.planning/audits/2026-09-22-holistic/ENG-3-money-storekit-backend-security.md`. Each is staged and tested. The functions deploy is hers.

**Architecture:** additive edits inside four existing callables in `backend/functions/index.js` (`witnessCheck`, `revokeBankAuthorization`, `deleteAccount`) plus one helper next to `newestPlaidItem`. No new export, no rules change, no iOS change, no member-facing copy.

**Tech stack:** Node 22 Cloud Functions v2, jest 30 against the in-repo fakes (`__tests__/helpers/fakeFirestore.js`, `__tests__/mocks/plaid.js`). No emulator, no network.

**Branch:** `staged/eng3` in `/Users/irelandmcgill/Tithe-staged-eng3`, from `048a6dae`. One writer.

**Spec:** addendum 52 (`.planning/SPEC-DELTA-REGISTER-2026-08-11.md:960-981`), and the ENG-3 report §C-1 to §C-4 (`:81-145`) and its test plan §H items 1, 2, 6 and 7 (`:390-398`).

**Floor:** jest `Tests: 153 passed, 153 total` at `048a6dae`, run 2026-10-01. Expected after this plan: 153 + 4 (T1) + 4 (T2) + 4 (T3) + 3 (T4) = **168**.

---

## Gap Audit (founder standing rule, 2026-09-09)

All four flows are backend. Every "exists" claim below was re-read at `048a6dae`. Line numbers are `backend/functions/index.js` unless named otherwise.

### 1. Checklist

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| W1 | Witness check: choose the Item to watch | `:256-261` reads all `plaidItems` and takes `newestPlaidItem` (`:75-82`), which sorts by `createdAt` only | A newer **source** Item is watched instead of the destination. A source-only member is watched against checking (C-1) | blocks launch | **T1** |
| W2 | Witness check: no destination Item | `:258-260` already returns `{outcome:"notConsented", refreshUnsupported:false, capability:"noDestination"}` when no Item exists | After T1 the same return covers "no Item has `purpose === "destination"`". No new state | none (reused) | T1 |
| W3 | Witness check: legacy Item without `purpose` | `exchangePublicToken` writes `purpose` only when the client sends it (`:492-494`) | After T1 such an Item is not watched. It returns `noDestination`, the truthful state. Whether any exist in production is hers to count (read-only) | degrades (if any exist) | her check, pre-deploy |
| W4 | Witness check: the relink flag | `:268-272` compares `plaidRelinkItemId` to the watched Item | After T1 a flagged **source** no longer blocks the destination's check. This is correct, so it gets pinned | none (pinned) | T1 |
| R1 | Removal webhook path: Plaid signals new data | `plaidWebhook` TRANSACTIONS/SYNC_UPDATES_AVAILABLE sets `syncReady` (`:1815-1823`) and reads no rows | none | none | none |
| R2 | Removal path: the drain carries `removed` | `transactionsSync.js:103-105` builds `removedIds` for the destination account. `:112` returns it. `index.js:326-327` destructures only `candidates, nextCursor` | A pending match whose transfer is cancelled or reversed before posting is never withdrawn (C-2) | blocks launch | **T2** |
| R3 | Removal path: pending to posted in the same drain | Plaid reports the pending id in `removed` and the posted row in `added`, carrying `pending_transaction_id`. *Asserted (Plaid /transactions/sync docs, not re-fetched; no network this session)*. Reconcile handles the posted form at `:356-383` | If the removal check ran **before** the posted-form lookup, as the report's snippet places it ("before the posted-form lookup", ENG-3 `:109`), every normal pending-to-posted transfer would be withdrawn. **Ruling: the check runs after the posted-form lookup, only when no posted form is in this drain.** | blocks launch if built as written | **T2** (pinned by test T2-b) |
| R4 | Removal path: the client applies `withdrawn` | `WitnessCheckService.swift:83-84` decodes `"withdrawn"`. `SettlementService.swift:234-236` calls `ObligationPolicy.withdraw`. `HomeView.swift:1736-1737` shows `CopyBank.Obligation.withdrawnNotice` (`CopyBank.swift:1902`) | none. The response shape is kept byte-identical to the existing withdrawn branch (`:364-366`) | none | T2 keeps the shape |
| R5 | Removal path: which drain carries the removal | Maintenance re-checks a verified-pending record as primary (`SettlementService.swift:320-323`). `WitnessCheckService.others` excludes every `.verified` record (`WitnessCheckService.swift:155-158`) | If a check for **another** obligation drains first, its list omits the verified-pending record. The removal is consumed and never redelivered. T2 closes the loop only when the verified-pending record is in the call. That is C-5, which is **not converted** | degrades | carried (C-5) |
| D1 | "Remove linked accounts": the tap | `SettingsView.swift:753` calls `BankConnectionService.revokeBankAuthorization` (`BankConnectionService.swift:398-411`), which needs `success == true` | none | none | none |
| D2 | "Remove linked accounts": server | `revokeBankAuthorization` (`:1240-1281`) clears two Dwolla fields and writes `ach_revocation`. No `itemRemove`, no `plaidItems` access | Plaid access and billing survive "Remove" (C-3) | blocks launch (privacy promise) | **T3** |
| D3 | "Remove": `itemRemove` fails on one Item | none (no call today) | One Plaid failure must not block the other Items or the response. Ruling: catch and log per Item (by doc id, never the token), still delete the doc, continue. This is the `deleteAccount` posture (`:1296-1305`) | n/a | **T3** |
| D4 | "Remove": a Firestore failure | none | A doc delete or user-doc write that throws fails the callable. The client then returns false (`BankConnectionService.swift:403-409`) and keeps local state (`SettingsView.swift:821-822`). Retry is safe: `itemRemove` on a removed Item throws, is caught, and the doc is deleted | n/a | T3 (by design, not a new branch) |
| D5 | "Remove": the client shows no failure | `SettingsView.swift:821-822` `guard ok else { return }`: nothing is said | Silent failure on the iOS side | degrades | carried (iOS, not converted) |
| D6 | "Remove": the dialog copy | `SettingsView.swift:~758` "debit authorization" sentence | Copy hold | n/a | carried (her and counsel) |
| D7 | "Remove": late webhooks for a removed Item | `plaidWebhook` finds no doc, logs, answers 200 (`:1844-1849`) | none | none | none |
| A1 | Account deletion: Plaid | `deleteAccount` calls `itemRemove` per Item (`:1293-1309`) | none | none | none |
| A2 | Account deletion: subcollections | The list (`:1324-1328`) has nine names. `witnessCheck` writes `users/{uid}/witness` (`:332`, `:360`, `:367`, `:401`) | `witness` survives deletion (C-4). Nothing ties the list to the write sites | blocks launch (App Store 5.1.1(v)) | **T4** |
| A3 | Account deletion: orphans already in production | none | `witness` docs under uids with no user doc. Hers to sweep, read first | degrades | her check, pre-deploy |

### 2. Interaction model: C-2, pending then removed

**Design decision.** Withdraw a stored match only when all three hold: it was made on a **pending** row (`existing.wasPending`), this drain has **no posted form** for it, and its id is in `removedIds`. The posted form is checked first because Plaid removes the pending id when it posts. Removal alone means "posted" as often as "cancelled". Only the absence of a posted form makes a removal a reversal. The response is the existing `{outcome:"withdrawn"}`, which the client already shows as "Your bank reversed the transfer. It stays open until you move it." No new screen and no new copy. The witness doc is deleted before the cursor moves (FD-123(c) ordering, `:337-344`).

```mermaid
sequenceDiagram
  participant M as Member
  participant App as SettlementService (iOS)
  participant WC as witnessCheck
  participant P as Plaid /transactions/sync
  participant FS as users/{uid}/witness

  M->>App: moves $25 to savings
  App->>WC: check (primary = obligation)
  WC->>P: drain from cursor c0
  P-->>WC: added: pend-1 (pending credit)
  WC->>FS: set ob-1 {transactionID: pend-1, wasPending: true}
  WC->>WC: cursor := c1
  WC-->>App: match
  App->>App: ObligationPolicy.apply: verified, witnessWasPending

  M->>M: cancels the transfer at the bank before it posts
  P-->>P: pend-1 never posts

  App->>WC: foreground maintenance (primary = verified-pending ob-1, refresh false)
  WC->>P: drain from c1
  P-->>WC: removed: pend-1, no posted row with pending_transaction_id = pend-1
  WC->>WC: posted form? none. pend-1 in removedIds? yes
  WC->>FS: delete ob-1
  WC->>WC: cursor := c2
  WC-->>App: withdrawn
  App->>App: ObligationPolicy.withdraw: outstanding again
  App-->>M: Home notice "Your bank reversed the transfer..."
```

```mermaid
stateDiagram-v2
  state "Server: users/{uid}/witness/{ob}" as Server {
    [*] --> None
    None --> PendingMatch: firstMatch on a pending credit
    None --> PostedMatch: firstMatch on a posted credit
    PendingMatch --> PostedMatch: posted form agrees (updated)
    PendingMatch --> None: posted form contradicts (withdrawn)
    PendingMatch --> None: no posted form, id in removedIds (withdrawn, T2)
    PendingMatch --> PendingMatch: neither (falls through to firstMatch, doc kept)
    PostedMatch --> PostedMatch: replay (match), removedIds ignored (outside converted scope)
  }
  state "Client: ConsequenceRecord (ObligationPolicy)" as Client {
    [*] --> Outstanding
    Outstanding --> VerifiedPending: match, wasPending
    Outstanding --> Verified: match, posted
    VerifiedPending --> Verified: updated
    VerifiedPending --> Outstanding: withdrawn, Home shows withdrawnNotice
  }
```

"Remove linked accounts" (C-3) and deletion (C-4) are a single server call each, with no member-visible intermediate state. They need no sequence beyond the D and A rows.

### 3. Component and state specification

**No new screen or state.** Every client-visible result of this plan is an existing state with FINAL copy:
- `noDestination` maps to `.needsRelink` (`SettlementService.swift:238-239`) and the existing link instruction;
- `withdrawn` maps to `ObligationPolicy.withdraw` and `CopyBank.Obligation.withdrawnNotice`;
- `revokeBankAuthorization` keeps `success: true`, which `BankConnectionService.swift:401-402` reads.

No tokens, animation or copy change. The one UI gap found (D5, silent "Remove" failure) is iOS and is carried.

### Carried, not settled

- **R5 / C-5:** `others()` omits verified-pending records, so a removal drained by another obligation's check is lost. This is not converted. T2 is complete only with C-5.
- **D5:** "Remove" failure is silent in Settings (iOS).
- **D6:** the dialog copy hold (her and counsel).
- **W3, A3:** her two read-only production checks before deploy.
- **The relink token selection** (ruling below).
- **`plaidPendingDisconnect*` fields:** C-3 clears only the `plaidNeedsRelink*` family, as converted. The pending-disconnect fields (`:1876-1881`) also name an Item that "Remove" deletes. Follow-up.
- **Orphan Items after a failed `itemRemove`:** T3 deletes the doc even when Plaid refuses, so the token is gone and the Item can't be removed later. `deleteAccount` already accepts this. Follow-up: keep a tombstone with the token for a retry sweep.
- **Stale comments in iOS files** that describe "Remove" as a Dwolla funding-source removal (`BankConnectionService.swift:395-397`, `SettingsView.swift:812-814`). No iOS change in this plan.

---

## Ruling: the relink token selection (`index.js:587`)

The register calls it "the relink webhook". It is the `createRelinkToken` **callable** (`:569-606`), which builds an update-mode Link token for `relinkItem = newestPlaidItem(itemsSnap)` (`:587`).

**Ruling: leave it unchanged in this plan, and list it as a follow-up.** Reasons:

1. **It doesn't affect C-1.** C-1's claim is "the witness watches the destination". Only `witnessCheck`'s selection (`:257`) decides that, and `createRelinkToken` never feeds it.
2. **It has no caller.** `grep -rn createRelinkToken Tithe TitheTests` finds nothing. `BankConnectionService.swift:179-181` records that the client helpers were removed. Only `test-pipeline.js:212-220` and `linkTokenRequest.test.js:144-180` call it. A change ships no member-visible effect and can't be checked against a real flow.
3. **A purpose filter would be the wrong fix.** The two variants want different Items:
   - The default variant (ITEM_LOGIN_REQUIRED) should target the Item the webhook flagged, `users/{uid}.plaidRelinkItemId` (`:1866`). That may be the source.
   - The consent variant should target the Item `witnessCheck` consults, the newest destination.
   A `purpose === "destination"` filter fixes the second and breaks the first.
4. **The Item doc can be overwritten.** The report's Needs Verification notes that an update-mode exchange `set`s `plaidItems/{itemId}` (`:504`), wiping `transactionsCursor` and `transactionsConsented`. The relink path needs its own design before a caller is added.

**Follow-up for her:** when a relink surface is built, the consent variant selects with `newestDestinationItem` (added in T1). The default variant selects the doc whose id is `plaidRelinkItemId`. The exchange keeps the cursor fields with a merge. One proposal, one ruling.

---

## Global constraints

- Scope is exactly C-1 (server half), C-2, C-3 and C-4. Nothing else in `index.js` changes, including `createRelinkToken`, the AUTH webhook (C-8) and error classification (C-7).
- No iOS file, no copy, no `firestore.rules`, no `DEPLOYED.md`.
- Never deploy and never run `firebase`. No network. Tests use only the in-repo mocks. No `.env` read.
- TDD for each task:
  1. write the test and watch it fail at the stated assertion;
  2. implement and watch it pass;
  3. run each named mutant and watch it fail;
  4. restore the fix **by edit**, never by git;
  5. run the full suite.
- One commit per task, explicit `git add <paths>`. The trailer is `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- No access token in any log line. Log the Item doc id only.
- The response shapes the client reads are unchanged: `witnessCheck`'s `outcome`/`capability`/`results`, and `revokeBankAuthorization`'s `success`.

---

## Tasks

### T1: C-1, the witness watches the newest destination Item

**Files:** `backend/functions/index.js` (helper after `newestPlaidItem`, `:75-82`; call site `:257`). Tests in `backend/functions/__tests__/witnessCheck.test.js`.

**Fixture consequence (required, not a behaviour change of the tests):** every witness test seeds `ITEM_PATH` without `purpose` (`seedConsentedItem` `:47-54`, plus `:113`, `:123`, `:264`, `:321` of the test file). After T1 those Items are legacy and not watched, so each seed gains `purpose: "destination"`. The new legacy test pins the no-`purpose` behaviour explicitly.

- [ ] Write the failing tests (new `describe` in `witnessCheck.test.js`):

```js
describe("ENG-3 C-1 — the witness watches the newest DESTINATION item", () => {
  const { Timestamp } = admin.firestore;
  const SOURCE_PATH = `users/${UID}/plaidItems/item-src`;
  const NOT_WATCHED = { outcome: "notConsented", refreshUnsupported: false, capability: "noDestination" };

  function seedSource(createdAtMs, extra = {}) {
    db.__setDoc(SOURCE_PATH, {
      accessToken: "access-src", itemId: "item-src", accountId: "acct-checking",
      purpose: "source", transactionsConsented: true, createdAt: Timestamp.fromMillis(createdAtMs), ...extra,
    });
  }
  function seedDestination(createdAtMs) {
    db.__setDoc(ITEM_PATH, {
      accessToken: "access-1", itemId: "item-1", accountId: DEST,
      purpose: "destination", transactionsConsented: true, createdAt: Timestamp.fromMillis(createdAtMs),
    });
  }

  test("a NEWER source item does not displace the older destination", async () => {
    seedDestination(1_000);
    seedSource(2_000);
    onePage({ added: [settlingTxn()] });
    const res = await call();
    expect(res.outcome).toBe("match");
    expect(plaidMocks.transactionsSync).toHaveBeenCalledWith(
      expect.objectContaining({ access_token: "access-1" }));
    expect(plaidMocks.transactionsSync).not.toHaveBeenCalledWith(
      expect.objectContaining({ access_token: "access-src" }));
  });

  test("only a source item: noDestination, never a fallback to the source, and Plaid untouched", async () => {
    seedSource(2_000);
    expect(await call()).toEqual(NOT_WATCHED);
    expect(plaidMocks.itemGet).not.toHaveBeenCalled();
    expect(plaidMocks.transactionsRefresh).not.toHaveBeenCalled();
    expect(plaidMocks.transactionsSync).not.toHaveBeenCalled();
  });

  test("a legacy item with no purpose is not watched (addendum 52; her production check counts these)", async () => {
    db.__setDoc(ITEM_PATH, { accessToken: "access-1", itemId: "item-1", accountId: DEST,
                             transactionsConsented: true });
    expect(await call()).toEqual(NOT_WATCHED);
    expect(plaidMocks.transactionsSync).not.toHaveBeenCalled();
  });

  test("a relink flag on the SOURCE does not block the destination's check", async () => {
    seedDestination(1_000);
    seedSource(2_000);
    await db.doc(`users/${UID}`).set({ email: "wc@test", plaidNeedsRelink: true, plaidRelinkItemId: "item-src" });
    onePage({ added: [settlingTxn()] });
    const res = await call();
    expect(res.capability).toBe("available");
    expect(res.outcome).toBe("match");
  });
});
```

Expected RED: the first test calls sync with `access-src`, and the second and third return a sync-driven result instead of `NOT_WATCHED`.

- [ ] Implement it:

```js
// ENG-3 C-1 (register §T addendum 52): the witness watches the DESTINATION —
// the account the member moves the money INTO. Newest-by-createdAt alone let a
// later source link (or a Settings "Change" on checking) silently move the
// witness onto checking. No fallback to any other Item: an empty result is
// the truthful "noDestination". Legacy items without `purpose` are not
// watched (her read-only production count precedes the deploy).
function newestDestinationItem(snap) {
  const docs = snap.docs.filter((d) => d.get("purpose") === "destination");
  return newestPlaidItem({ empty: docs.length === 0, docs });
}
```

and at `:257`:

```js
      const itemDoc = newestDestinationItem(itemsSnap);
```

The existing `if (!itemDoc) return { outcome: "notConsented", refreshUnsupported: false, capability: "noDestination" };` (`:258-260`) is the report's capability result, unchanged.

- [ ] Mutants (each must fail at least one T1 test):
  - **M-C1a** (unfiltered selector): `const itemDoc = newestPlaidItem(itemsSnap);`. Expected failures: "a NEWER source", "only a source", "a legacy item".
  - **M-C1b** (fallback to the source): `const itemDoc = newestDestinationItem(itemsSnap) ?? newestPlaidItem(itemsSnap);`. Expected failures: "only a source", "a legacy item".
- [ ] Commit: `fix(witness): watch the newest destination Item, never fall back to the source (ENG-3 C-1, addendum 52)`.

### T2: C-2, a removed pending match is withdrawn

**Files:** `backend/functions/index.js` (`:326-327` destructure; the `existing.wasPending` block `:352-389`). Tests in `__tests__/witnessCheck.test.js`.

- [ ] Write the failing tests:

```js
describe("ENG-3 C-2 — Plaid's `removed` withdraws a pending match", () => {
  async function storePendingMatch() {
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ transaction_id: "pend-1", pending: true })] });
    expect((await call()).outcome).toBe("match");
  }
  function drain({ added = [], removed = [], next = "c-after" } = {}) {
    plaidMocks.transactionsSync.mockResolvedValueOnce({
      data: { added, modified: [], removed, next_cursor: next, has_more: false },
    });
  }

  test("pending match, its id in `removed`, no posted form: withdrawn, doc deleted, cursor advanced", async () => {
    await storePendingMatch();
    const before = new Set(db.docs.keys());
    drain({ removed: [{ transaction_id: "pend-1", account_id: DEST }] });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("withdrawn");
    expect(res.results["ob-1"]).toEqual({ outcome: "withdrawn" });
    expect(res.match).toBeUndefined();
    expect(db.__hasDoc(`users/${UID}/witness/ob-1`)).toBe(false);
    expect([...db.docs.keys()].filter((p) => !before.has(p))).toEqual([]);
    expect(db.__getDoc(ITEM_PATH).transactionsCursor).toBe("c-after");
  });

  test("pending id in `removed` WITH its agreeing posted form in the same drain: updated, never withdrawn", async () => {
    // Plaid removes the pending id when it posts. A removal alone is not a reversal.
    await storePendingMatch();
    drain({
      removed: [{ transaction_id: "pend-1", account_id: DEST }],
      added: [settlingTxn({ transaction_id: "post-1", pending_transaction_id: "pend-1", pending: false })],
    });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("updated");
    expect(db.__getDoc(`users/${UID}/witness/ob-1`).transactionID).toBe("post-1");
  });

  test("a POSTED match is not withdrawn by `removed` (the converted scope is pending only)", async () => {
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ transaction_id: "post-9" })] });
    expect((await call()).outcome).toBe("match");
    drain({ removed: [{ transaction_id: "post-9", account_id: DEST }] });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("match");
    expect(db.__hasDoc(`users/${UID}/witness/ob-1`)).toBe(true);
  });

  test("a removal of some OTHER transaction leaves the pending match standing", async () => {
    await storePendingMatch();
    drain({ removed: [{ transaction_id: "someone-else", account_id: DEST }] });
    const res = await call({ refresh: false });
    expect(res.outcome).not.toBe("withdrawn");
    expect(db.__hasDoc(`users/${UID}/witness/ob-1`)).toBe(true);
  });
});
```

Expected RED: the first test gets `noMatch` and the doc survives. The other three already pass as written; they are the fences the mutants test.

- [ ] Implement it. Destructure at `:326`:

```js
      const { candidates, nextCursor, removedIds } = await syncCandidates(
        plaidClient, item.accessToken, item.transactionsCursor ?? null, item.accountId);
      const removedSet = new Set(removedIds ?? []);
```

Inside `if (existing && existing.wasPending) { … }`, after the `if (posted) { … }` block and before the fall-through comment:

```js
          // ENG-3 C-2 (addendum 52): no posted form in this drain, and Plaid
          // REMOVED the pending row we matched — the transfer was cancelled or
          // reversed before it posted. Checked only AFTER the posted-form
          // lookup: Plaid also removes the pending id when it posts, so a
          // removal alone is not a reversal. Same shape as the contradiction
          // branch above; §3.3 holds (removes a document, never adds one).
          if (removedSet.has(existing.transactionID)) {
            await witnessCol.doc(ob.obligationID).delete();
            results[ob.obligationID] = { outcome: "withdrawn" };
            continue;
          }
```

- [ ] Mutants:
  - **M-C2a** (the converted defect): delete the `removedSet.has(...)` branch. Expected failure: "pending match, its id in `removed`".
  - **M-C2b** (the report's literal placement): move the branch above `const posted = …`. Expected failure: "pending id in `removed` WITH its agreeing posted form".
  - **M-C2c** (widened scope): hoist the branch out of the `wasPending` block, so it applies to any `existing`. Expected failure: "a POSTED match is not withdrawn".
- [ ] Verify the client's shape (read-only): `WitnessCheckService.swift:83-84`, `SettlementService.swift:234-236`.
- [ ] Commit: `fix(witness): withdraw a pending match Plaid removed before it posted (ENG-3 C-2, addendum 52)`.

### T3: C-3, "Remove linked accounts" removes the Plaid Items

**Files:** `backend/functions/index.js` (`revokeBankAuthorization`, `:1231-1281`, including its doc comment). Tests in a new `backend/functions/__tests__/revokeBankAuthorization.test.js`.

- [ ] Write the failing tests:

```js
"use strict";

// revokeBankAuthorization — ENG-3 C-3 (register §T addendum 52). "Remove
// linked accounts" must end Tithe's Plaid access: itemRemove per Item
// (best-effort), every Item doc deleted, the relink flags cleared, and the
// ach_revocation audit record still written.

const admin = require("firebase-admin");
const fns = require("../index.js");
const plaidMocks = require("plaid").__plaidApiMocks;

const db = admin.__fakeDb;
const UID = "user-revoke-1";

function call(auth = { uid: UID }) {
  return fns.revokeBankAuthorization.run({ data: {}, auth, rawRequest: { ip: "203.0.113.7", headers: {} } });
}
function consents() {
  return db.__listDocs(`users/${UID}/consents`).map((p) => db.__getDoc(p));
}

beforeEach(() => {
  db.__reset();
  plaidMocks.itemRemove.mockReset();
  plaidMocks.itemRemove.mockResolvedValue({ data: {} });
  db.__setDoc(`users/${UID}`, {
    email: "r@test", dwollaSourceFundingUrl: "legacy",
    plaidNeedsRelink: true, plaidRelinkItemId: "item-b",
    plaidRelinkReason: "ITEM_LOGIN_REQUIRED", plaidRelinkAt: "then",
  });
  db.__setDoc(`users/${UID}/plaidItems/item-a`, { accessToken: "tok-a", itemId: "item-a", purpose: "source" });
  db.__setDoc(`users/${UID}/plaidItems/item-b`, { accessToken: "tok-b", itemId: "item-b", purpose: "destination" });
});

describe("ENG-3 C-3 — Remove linked accounts ends Plaid access", () => {
  test("itemRemove per Item, every Item doc deleted, relink flags cleared, audit record kept", async () => {
    const res = await call();
    expect(res).toEqual({ success: true, removedItems: 2 });
    expect(plaidMocks.itemRemove).toHaveBeenCalledTimes(2);
    expect(plaidMocks.itemRemove).toHaveBeenCalledWith({ access_token: "tok-a" });
    expect(plaidMocks.itemRemove).toHaveBeenCalledWith({ access_token: "tok-b" });
    expect(db.__listDocs(`users/${UID}/plaidItems`)).toEqual([]);
    const user = db.__getDoc(`users/${UID}`);
    for (const f of ["plaidNeedsRelink", "plaidRelinkItemId", "plaidRelinkReason", "plaidRelinkAt",
                     "dwollaSourceFundingUrl"]) {
      expect(user).not.toHaveProperty(f);
    }
    expect(user.email).toBe("r@test");
    expect(consents()).toEqual([expect.objectContaining({ type: "ach_revocation", ip: "203.0.113.7" })]);
  });

  test("one Item's itemRemove failing blocks neither the other Item nor the response", async () => {
    plaidMocks.itemRemove.mockRejectedValueOnce(new Error("PLAID_ERROR"));
    const res = await call();
    expect(res).toEqual({ success: true, removedItems: 2 });
    expect(plaidMocks.itemRemove).toHaveBeenCalledTimes(2);
    expect(db.__listDocs(`users/${UID}/plaidItems`)).toEqual([]);
    expect(consents()).toHaveLength(1);
  });

  test("no Items: still succeeds, still writes the audit record", async () => {
    db.__reset();
    const res = await call();
    expect(res).toEqual({ success: true, removedItems: 0 });
    expect(plaidMocks.itemRemove).not.toHaveBeenCalled();
    expect(consents()).toHaveLength(1);
  });

  test("sign-in is required, and nothing at Plaid is touched without it", async () => {
    await expect(call(null)).rejects.toMatchObject({ code: "unauthenticated" });
    expect(plaidMocks.itemRemove).not.toHaveBeenCalled();
  });
});
```

Expected RED: `res` is `{success:true}` with no `removedItems`, `itemRemove` is never called, and the docs remain.

- [ ] Implement it. Replace the body between the user-doc read and the consent write with:

```js
    // ENG-3 C-3 (register §T addendum 52): "Remove linked accounts" ends
    // Tithe's Plaid access. itemRemove per Item is BEST-EFFORT — one Plaid
    // failure is logged (doc id only, never the token) and blocks neither the
    // other Items nor the response; the doc is deleted regardless, because
    // the member asked for the link to be gone and the witness must stop
    // reading it. Same posture as deleteAccount's step 1. A Firestore failure
    // still fails the call: the client then keeps its local state and the
    // member can retry (a second itemRemove on a removed Item is caught here).
    const itemsSnap = await userRef.collection("plaidItems").get();
    let removedItems = 0;
    for (const doc of itemsSnap.docs) {
      const accessToken = doc.get("accessToken");
      if (accessToken) {
        try {
          await plaidClient.itemRemove({ access_token: accessToken });
        } catch (plaidErr) {
          console.warn(`[revokeBankAuthorization] itemRemove failed for ${doc.id}:`, plaidErr.message);
        }
      }
      await doc.ref.delete();
      removedItems += 1;
    }

    // Clear the legacy Dwolla URLs and the relink flags. The flags name an
    // Item that no longer exists.
    await userRef.set(
      {
        dwollaSourceFundingUrl: admin.firestore.FieldValue.delete(),
        dwollaDestFundingUrl: admin.firestore.FieldValue.delete(),
        plaidNeedsRelink: admin.firestore.FieldValue.delete(),
        plaidRelinkItemId: admin.firestore.FieldValue.delete(),
        plaidRelinkReason: admin.firestore.FieldValue.delete(),
        plaidRelinkAt: admin.firestore.FieldValue.delete(),
      },
      { merge: true }
    );
```

The `ach_revocation` write stays. Return `{ success: true, removedItems }`. The unused `userDoc`/`data` read is removed with the edit; `data` is never read today. The doc comment is rewritten to describe the function as it now is.

- [ ] Mutants:
  - **M-C3a** (not best-effort): remove the `try/catch` around `itemRemove`. Expected failure: "one Item's itemRemove failing".
  - **M-C3b** (docs kept): delete `await doc.ref.delete();`. Expected failure: "itemRemove per Item, every Item doc deleted".
  - **M-C3c** (relink flags kept): drop the four `plaidRelink*`/`plaidNeedsRelink` deletes. Expected failure: the first test.
- [ ] Commit: `fix(bank): Remove linked accounts calls itemRemove per Item and deletes the Items (ENG-3 C-3, addendum 52)`.

### T4: C-4, `witness` is deleted with the account, pinned by an enumeration test

**Files:** `backend/functions/index.js` (`subcollections`, `:1324-1328`). Tests in `__tests__/deleteAccount.test.js`.

- [ ] Write the failing tests:

```js
const fs = require("fs");
const path = require("path");

describe("ENG-3 C-4 — every users/{uid} subcollection index.js touches is deleted", () => {
  const SRC = fs.readFileSync(path.join(__dirname, "..", "index.js"), "utf8");

  function deletionList() {
    const m = SRC.match(/const subcollections = \[([\s\S]*?)\];/);
    if (!m) throw new Error("deleteAccount's subcollections list not found in index.js");
    return [...m[1].matchAll(/"([A-Za-z0-9_]+)"/g)].map((x) => x[1]);
  }

  // Every way index.js names a users/{uid} subcollection: the chained
  // db.collection("users").doc(…).collection("<name>") form (whitespace and
  // line breaks collapsed), userRef.collection("<name>"), template paths
  // `users/${…}/<name>`, and trigger paths "users/{uid}/<name>/…".
  function namesTouchedInIndex() {
    const flat = SRC.replace(/\s+/g, "");
    const names = new Set();
    for (const m of flat.matchAll(/\.collection\("users"\)\.doc\([^()]*\)\.collection\("([A-Za-z0-9_]+)"\)/g)) names.add(m[1]);
    for (const m of flat.matchAll(/userRef\.collection\("([A-Za-z0-9_]+)"\)/g)) names.add(m[1]);
    for (const m of SRC.matchAll(/users\/\$\{[^}]+\}\/([A-Za-z0-9_]+)/g)) names.add(m[1]);
    for (const m of SRC.matchAll(/users\/\{[A-Za-z]+\}\/([A-Za-z0-9_]+)/g)) names.add(m[1]);
    return names;
  }

  test("the scanner is not vacuous: it finds the subcollections known to be written", () => {
    const found = namesTouchedInIndex();
    for (const known of ["plaidItems", "witness", "consents", "connections", "sessionEvents", "integrations"]) {
      expect(found).toContain(known);
    }
  });

  test("no users/{uid} subcollection named in index.js is missing from deleteAccount's list", () => {
    const list = new Set(deletionList());
    const missing = [...namesTouchedInIndex()].filter((n) => !list.has(n));
    expect(missing).toEqual([]);
  });

  test("witness docs (bank transaction ids) do not survive account deletion", async () => {
    db.__setDoc(`users/${UID}/witness/ob-1`, { transactionID: "txn-1", amount: 25, wasPending: false });
    db.__setDoc(`users/${UID}/witness/ob-2`, { transactionID: "txn-2", amount: 10, wasPending: true });
    await call();
    expect(db.__listDocs(`users/${UID}/witness`)).toEqual([]);
  });
});
```

The vacuity guard exists so a scanner that matches nothing cannot pass the second test trivially.

Expected RED: `missing` is `["witness"]`, and the witness docs survive.

- [ ] Implement it:

```js
    const subcollections = [
      "plaidItems", "transfers", "sessionEvents", "connections",
      "consequences", "consents", "integrations", "counters",
      "presence", "witness",
    ];
```

Add one comment line above the list: `witness` holds bank transaction ids (ENG-3 C-4); the enumeration test in `deleteAccount.test.js` fails if a new write site names a subcollection that is not listed here.

- [ ] Mutant **M-C4** (the converted defect): remove `"witness"`. Expected failures: "no users/{uid} subcollection … is missing" and "witness docs … do not survive".
- [ ] Commit: `fix(account): delete users/{uid}/witness with the account; enumeration test ties the list to index.js (ENG-3 C-4, addendum 52)`.

### T5: verification and the deploy note

- [ ] Full `npm test`; report the `Tests:` line verbatim and check it against the floor (168).
- [ ] `git diff --stat 048a6dae..HEAD` shows only `backend/` and `.planning/` paths.
- [ ] The iOS suite runs once to confirm nothing moved, unless paused by the founder. No iOS file changes in this plan.
- [ ] Write `backend/functions/PENDING-DEPLOY-ENG3.md` for her. It holds:
  - the deploy command from `DEPLOYED.md`'s last functions entry (`:168-175`): `firebase deploy --only functions --project tithe-app-192e5`;
  - the two read-only checks before it: legacy Items without `purpose`, and orphaned `witness` docs under uids with no user doc;
  - what to stamp in `DEPLOYED.md`.
  `DEPLOYED.md` itself is untouched. Commit the note.
- [ ] Before her word to land: a payments-engineer read (`tithe-payments-eng`) of T1 to T3. Addendum 52 asks for it before landing; it is not part of this build.
