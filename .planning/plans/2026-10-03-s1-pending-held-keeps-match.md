# S-1: a match held on a still-pending transfer keeps its transfer — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Status: PROPOSED, 2026-10-03.** Founder instruction, verbatim: "land C-5, plan S-1". A request for this plan, not a conversion. **S-1 is money path** (the witness callable, `backend/functions/index.js`). Nothing here is built until she converts it. The words that convert it: **"approve the S-1 plan"** (D1 as recommended unless she says otherwise). The words that land it: **"land S-1"**. The deploy is hers, after landing.

---

## Part 0: Why (verified in code)

A savings obligation A can be settled on a PENDING bank row (`wasPending: true` on its witness doc). On every later check that carries A, the server reconciles A only if this drain brings A's posted form (`index.js:375-399`) or Plaid removes A's pending row (`index.js:418-425`). Otherwise the code deliberately falls through to `firstMatch` (`index.js:426-431`, "Deliberately NOT short-circuited"). `firstMatch` excludes A's own pending id (it is in `alreadySpent`, `index.js:350-358`), so the only thing it can find is a **different** same-amount credit. If it finds one, it overwrites A's doc with that credit (`index.js:444-461`).

The server resolves obligations oldest first (`index.js:260-261`). So when a member with A still pending pays a newer same-amount obligation C and taps "I've made the transfer", A is resolved first and takes C's credit. C answers `noMatch`. Since C-5 (register §T addendum 60) A rides every check, including that billed claim. Both C-5 reviews (payments P2-1, Swift item 1) raised it.

What the member sees: C, which they just paid, shows not yet seen; A silently moves to C's transfer. The total owed stays right. In the paths the payments review traced, it heals when the transfers post (A's own posted row is then free and settles C). It can stay wrong if A's pending transfer is then cancelled: A keeps C's money and C stays owed.

Production has 0 bank links today (her census, 2026-10-03), so it has not happened.

---

## Part 1: Gap Audit (founder standing rule, 2026-09-09)

Scope: one branch of the witness callable (a stored match on a pending row; this drain has neither its posted form nor its removal), end to end: the member's claim or the app-open check → `witnessCheck` → the witness doc → the answer the app applies (`SettlementService.apply`, `ObligationPolicy.applyOther`).

### 1. Gap Audit Checklist

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| G1 | Pending-held A, no posted form, not removed | falls through to `firstMatch` (`index.js:426-431`) | can take a different same-amount credit and overwrite A's doc; a newer obligation loses its own payment until posting | degrades (wrong obligation credited; total right) | this plan, T1 |
| G2 | The answer for A in that branch | whatever `firstMatch` found: `match` with a new transaction, or `noMatch` | after the fix: `noMatch`, doc kept. The app does nothing on `noMatch` for a settled record: primary `apply` returns `.pendingWitness` with no write (`SettlementService.swift:237-238`); `applyOther` returns nil (`ObligationPolicy.swift`, `applyOther`, `.noMatch` arm) | none: no app change | — |
| G3 | A's posted form arrives later | reconcile by `pending_transaction_id` (`index.js:375-399`) | must still work after a `noMatch` answer: the kept doc is what it reconciles against | pinned by T1 | this plan, T1 |
| G4 | A's pending row is removed later | C-2 withdraw (`index.js:418-425`) | must still withdraw after a `noMatch` answer | pinned by T1 | this plan, T1 |
| G5 | A's posted row arrives WITHOUT `pending_transaction_id` (Plaid: rare) and the pending id is NOT in this drain's `removed` | today: `firstMatch` finds the unlinked posted row and moves A to it | after the fix: `noMatch`, A stays on its pending row until the removal arrives (C-2 then P1-1 moves it to the posted row, `index.js:418-425`). Plaid sends the posted row and the removal in the same sync update in practice; not verified at the vendor | polish (delay only) | carried, stated |
| G5 CORRECTED 2026-10-03 (payments review of the build, confirmed in code by the agent) | as above | **Wrong above: not a delay.** P1-1's rescue reads only THIS drain's rows (`index.js:344`, `:420`); the cursor has already moved past the posted row (`:473-475`). If the unlinked posted row arrives in one check and the pending removal in a later one, S-1 answers `noMatch` first and then **withdraws an obligation the member paid** (or, with a newer same-amount obligation in the call, that obligation takes the posted row). Before S-1 this resolved correctly. Plaid's docs: the removal and the posted row "should happen within the same overall update" (not guaranteed); one check reads every page of an update (`transactionsSync.js:84-109`). So it needs Plaid to split one update | degrades (rare; wrong "owed") | **her decision: R1 or R2, see the delivery** |
| G6 | An app that lost a pending match's response (device open, doc pending) | fall-through could re-match a new credit and answer `match` (heals the device by accident) | after the fix: `noMatch` until posting, then `updated` heals it (`index.js:385-398`). D1's alternative heals sooner | polish | D1 |
| G7 | Member-facing surfaces | Home and the claim sheet render from the store | no change: no new state, no string | none | — |

### 2. Interaction model (G1)

**Recommended UX decision.** No screen change. The server keeps a pending match on its own transfer until that transfer posts or is cancelled, and never lets it take another credit. The obligation the member just paid is the one that gets their payment.

```mermaid
sequenceDiagram
    autonumber
    actor M as Member
    participant App as App (SettlementService)
    participant F as witnessCheck
    participant P as Plaid
    Note over F: A (older, $20) held on pend-A. C (newer, $20) open.
    M->>P: moves $20 for C at their bank (pend-C)
    M->>App: "I've made the transfer" on C
    App->>F: obligations [C, A] (A rides since C-5)
    F->>P: refresh + drain
    P-->>F: added: [pend-C]
    F->>F: sort oldest first: A, then C
    alt before S-1
        F->>F: A: no posted form, not removed → firstMatch → takes pend-C, overwrites A's doc
        F->>F: C: pend-C spent → noMatch
        F-->>App: C noMatch (claim waits), A match(pend-C)
    else after S-1
        F->>F: A: no posted form, not removed → noMatch, doc kept on pend-A
        F->>F: C: firstMatch → pend-C, doc written
        F-->>App: C match(pend-C), A noMatch
        App->>App: C kept now, A unchanged
    end
```

```mermaid
stateDiagram-v2
    state "Witness doc for A (server)" as Doc {
        [*] --> Pending: firstMatch on a pending row
        Pending --> Pending: neither posted nor removed, S-1 answers noMatch and keeps it
        Pending --> Posted: posted form reconciles (updated)
        Pending --> Gone: pending removed, no live row (C-2 withdrawn)
        Pending --> Posted: pending removed, unlinked posted row settles (P1-1 match)
        Posted --> Posted: later checks replay the stored match
    }
```

Removed by S-1: the transition from Pending to a DIFFERENT credit through `firstMatch`.

### 3. Component and state specification

No new screen or state; no copy. The app already handles every answer this branch can now give (`noMatch`). Pictures: none (no drawn change).

---

**Goal:** A witness match held on a still-pending transfer keeps that transfer until it posts or is removed, and never takes another obligation's credit.

**Architecture:** One guard in `witnessCheck`'s pending branch, after the C-2 removal handling: when the stored pending row is neither posted nor removed in this drain, answer `noMatch` for that obligation and keep its doc. No app change. Founder deploy after landing.

**Tech Stack:** Node 22 Cloud Functions (`firebase-functions` v2), Jest with the in-repo fakes (`__tests__/mocks`).

**Spec:** this plan's Part 0 and Part 1; C-5 plan `.planning/plans/2026-10-03-c5-witness-results.md` ("Carried, not settled", S-1 row as corrected `d7b490db`); the C-5 payments review's P2-1 draft (register §T addendum 60).

## Global Constraints

- Money path is a HARD GATE: build only after "approve the S-1 plan"; land only on "land S-1"; the deploy is hers.
- Backend only: `backend/functions/index.js` and `backend/functions/__tests__/witnessCheck.test.js`. No app file changes; iOS floor unchanged.
- The export set is unchanged: 19 functions, none added or removed.
- Every named mutant is applied, seen to fail, and reverted; recorded in the ledger.
- Worktree `~/Tithe-staged-s1`, branch `staged/s1`, cut from the lane head after C-5's landing. Git: no push, reset, stash, clean, rebase, `checkout --`. Commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Subagent briefs: no background pollers or wait loops, no desktop automation, no banned git, never read `.env`.
- The agent never deploys, never calls Plaid, never reads production. Her pre-deploy check is the read-only `eng3-precheck.js` she has already run.

## Decision for her

- **D1. What the server answers for the kept pending match.** Recommended: **`noMatch`** (the payments review's draft). The app needs no change: a settled record ignores `noMatch` on both paths. Alternative: replay the stored pending match (`match`, `wasPending: true`), which would heal an app that lost a pending match's response sooner (G6), but the app's primary path re-stamps `settledAt` on every app-open check (`SettlementService.swift:226-228`, C-5 payments P2-3) until that path is guarded, which is an app change for a later build.

## File structure

| File | Change | Responsibility |
|---|---|---|
| `backend/functions/index.js` | modify (money path) | the guard in the pending branch, and the comment it replaces |
| `backend/functions/__tests__/witnessCheck.test.js` | modify | S-1 pins inside the C-2 describe |
| `backend/functions/PENDING-DEPLOY-S1.md` | create | her deploy steps (deleted when `DEPLOYED.md` is stamped) |

---

### Task 0: Worktree

- [ ] **Step 1:**

```bash
git -C ~/Tithe-lane worktree add ~/Tithe-staged-s1 -b staged/s1
ln -s ~/Tithe-lane/backend/functions/node_modules ~/Tithe-staged-s1/backend/functions/node_modules
```

- [ ] **Step 2:** On the lane, record her conversion as register §T addendum 62 (her words verbatim, the D1 answer, the branch) before any code.
- [ ] **Step 3:** Ledger at `~/Tithe-staged-s1/.superpowers/sdd/s1/progress.md` with the base commit.

---

### Task 1: The pending-held match keeps its transfer

**Files:**
- Modify: `backend/functions/index.js:426-431` (the comment block and fall-through after the C-2 removal branch)
- Test: `backend/functions/__tests__/witnessCheck.test.js` (inside `describe("ENG-3 C-2 …")`, before its closing `});`, line 823)

**Interfaces:**
- Consumes: `storePendingMatch()`, `drain()`, `call()`, `settlingTxn()`, `seedConsentedItem()`, `db`, `UID`, `DEST`, `INCURRED` (all in the test file).
- Produces: for an obligation whose witness doc has `wasPending: true`, when this drain carries neither its posted form nor its pending id in `removed`: `results[id] = { outcome: "noMatch" }`, the doc unchanged, and the credit left for the obligations after it.

- [ ] **Step 1: Write the failing tests** (append inside the C-2 describe):

```js
  // S-1 (register §T addendum 62): a match held on a still-pending row keeps that row. Neither
  // posted nor removed in this drain → noMatch, doc kept; never a fresh firstMatch, which could
  // only find ANOTHER obligation's credit (its own pending id is spent).
  function callAll(primary, obligations, extra = {}) {
    return fns.witnessCheck.run({
      data: { ...primary, obligations, ...extra },
      auth: { uid: UID },
      rawRequest: {},
    });
  }
  const OB1 = { obligationID: "ob-1", amount: 25, incurredAt: INCURRED };
  const OB2 = { obligationID: "ob-2", amount: 25, incurredAt: INCURRED + 3_600 };

  test("S-1: a held pending match does not take a newer obligation's same-amount credit", async () => {
    // *** NAMED MUTANT M-S1a — delete the S-1 guard (fall through to firstMatch). Dies here.
    await storePendingMatch();                                  // ob-1 held on pend-1
    drain({ added: [settlingTxn({ transaction_id: "pend-2", pending: true })] });
    const res = await callAll(OB2, [OB2, OB1], { refresh: false });  // the member's check for ob-2
    expect(res.results["ob-1"]).toEqual({ outcome: "noMatch" });
    expect(res.outcome).toBe("match");                          // ob-2, the primary, gets its own payment
    expect(res.match).toEqual(expect.objectContaining({ obligationID: "ob-2", transactionID: "pend-2" }));
    expect(db.__getDoc(`users/${UID}/witness/ob-1`).transactionID).toBe("pend-1");
    expect(db.__getDoc(`users/${UID}/witness/ob-2`).transactionID).toBe("pend-2");
  });

  test("S-1: alone, a held pending match answers noMatch and keeps its doc", async () => {
    await storePendingMatch();
    drain({ added: [settlingTxn({ transaction_id: "other-25", pending: false })] });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("noMatch");
    expect(res.match).toBeUndefined();
    const doc = db.__getDoc(`users/${UID}/witness/ob-1`);
    expect(doc.transactionID).toBe("pend-1");
    expect(doc.wasPending).toBe(true);
  });

  test("S-1: after a kept noMatch, the posted form still reconciles the match", async () => {
    await storePendingMatch();
    drain();                                                    // nothing new: kept
    expect((await call({ refresh: false })).outcome).toBe("noMatch");
    drain({ added: [settlingTxn({ transaction_id: "post-1", pending_transaction_id: "pend-1", pending: false })] });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("updated");
    expect(db.__getDoc(`users/${UID}/witness/ob-1`).transactionID).toBe("post-1");
  });

  test("S-1: after a kept noMatch, a later removal still withdraws", async () => {
    await storePendingMatch();
    drain();
    expect((await call({ refresh: false })).outcome).toBe("noMatch");
    drain({ removed: [{ transaction_id: "pend-1", account_id: DEST }] });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("withdrawn");
    expect(db.__hasDoc(`users/${UID}/witness/ob-1`)).toBe(false);
  });
```

Also tighten the existing test `"a removal of some OTHER transaction leaves the pending match standing"` (line 753): replace `expect(res.outcome).not.toBe("withdrawn");` with `expect(res.outcome).toBe("noMatch");`.

- [ ] **Step 2: Run to see them fail**

```bash
cd ~/Tithe-staged-s1/backend/functions && npx jest __tests__/witnessCheck.test.js 2>&1 | tail -30
```

Expected: `S-1: a held pending match does not take …` FAILS (`results["ob-1"]` is `match` on `pend-2`; `ob-2` is `noMatch`). `S-1: alone …` FAILS (`match` on `other-25`). The posted-form and removal tests pass already (they pin behaviour the guard must keep). The tightened OTHER-removal test passes already (no credit in that drain).

- [ ] **Step 3: Implement.** In `index.js`, replace the comment block and fall-through after the C-2 removal branch:

```js
          // No posted form in this drain: fall through to firstMatch, exactly
          // as the pre-patch code did. Deliberately NOT short-circuited to
          // noMatch — that would be a second, unasked-for behaviour change on
          // a money path, and this proposal carries one change only.
```

with:

```js
          // S-1 (founder conversion, register §T addendum 62): neither posted
          // nor removed in this drain, so the transfer we matched is still
          // pending. Keep the stored match and answer noMatch. A fresh
          // firstMatch here could only find a DIFFERENT credit (our own
          // pending id is spent), and the list is resolved oldest first, so it
          // would take the payment of a newer obligation the member just made.
          // The posted form (above) or the removal (C-2) still resolves it on
          // a later drain. Reached with the pending id removed only when a
          // live row settles it (P1-1): that falls through to the match below.
          if (!removedSet.has(existing.transactionID)) {
            results[ob.obligationID] = { outcome: "noMatch" };
            continue;
          }
```

- [ ] **Step 4: Run.** Same command. Expected: all tests in the file pass. Then the full backend suite:

```bash
cd ~/Tithe-staged-s1/backend/functions && npx jest 2>&1 | tail -5
```

Expected: `Tests: 177 passed, 177 total` (173 + 4).

- [ ] **Step 5: Mutants.** M-S1a: delete the four-line `if (!removedSet.has(...)) { ... }` → the "does not take" and "alone" tests fail. Revert. M-S1b: replace `if (!removedSet.has(existing.transactionID)) {` with `{` (always keep) → the existing P1-1 test "pending id in `removed` with an UNLINKED posted row that settles" fails: the C-2 branch deletes the doc and falls through for the live row, and the guard then answers `noMatch` with no doc left. Revert. (The plain removal case `continue`s inside the C-2 branch and never reaches the guard, so "a later removal still withdraws" is a behaviour pin, not this mutant's killer.) (Moving the guard above the removal branch is NOT a mutant: with its condition it is equivalent there.) Also re-run the existing C-2 named mutants M-C2a and M-P1a against the new code (they must still die). Ledger.

- [ ] **Step 6: Commit**

```bash
git -C ~/Tithe-staged-s1 add backend/functions/index.js backend/functions/__tests__/witnessCheck.test.js
git -C ~/Tithe-staged-s1 commit -m "fix(witness): a match held on a still-pending transfer keeps it; never takes another obligation's credit (S-1, addendum 62)

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 2: Her deploy note, gate, reviews

**Files:**
- Create: `backend/functions/PENDING-DEPLOY-S1.md`

- [ ] **Step 1: The note.**

```markdown
# PENDING, NOT DEPLOYED: S-1 (register §T addendum 62)

For the founder. Staged and tested on `staged/s1`; nothing here has run against any project.
Plan: `.planning/plans/2026-10-03-s1-pending-held-keeps-match.md`.

| Fix | Commit | What production gains |
|---|---|---|
| S-1 | `<T1 commit>` | A witness match held on a still-pending transfer keeps that transfer until it posts or is removed; it never takes a newer obligation's same-amount credit |

Jest: `Tests: 177 passed, 177 total`. The export set is unchanged: 19 functions.

## 1. Before the deploy (yours, read only)
0. The tree: in `~/Tithe-lane`, `git diff d0b7a141..HEAD -- backend/` shows only the S-1 commits and this note (`d0b7a141` is the 2026-10-03 ENG-3 stamp).
1. From `~/Tithe-lane/backend/functions`: `GOOGLE_CLOUD_PROJECT=tithe-app-192e5 node eng3-precheck.js`. If bank links are still 0, no member's witness doc is affected by the change.

## 2. The deploy (yours)
From `~/Tithe-lane/backend`: `firebase deploy --only functions --project tithe-app-192e5`. Expect 19 functions updated, none deleted.

## 3. After: the agent stamps `DEPLOYED.md` and deletes this note in the same commit.
```

(`<T1 commit>` is the hash Task 1 Step 6 printed.)

- [ ] **Step 2: Ship check** under the gate lock:

```bash
mkdir ~/.tithe-gate.lock && cd ~/Tithe-staged-s1 && TITHE_DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-s1" DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer scripts/ship-check.sh; rmdir ~/.tithe-gate.lock
```

Expected: iOS at the lane floor (no app change); backend `Tests: 177 passed, 177 total`; Release build.

- [ ] **Step 3: Reviews (read-only, parallel):** `tithe-payments-eng` on the branch diff against Part 0 and G1 to G6 (in particular: can any drain now leave a pending match unresolved forever; does P1-1 still move a match to an unlinked posted row); `typescript-reviewer` on the diff. Fix rounds keep the mutant discipline. Reports are asserted-by-others until checked in code.

- [ ] **Step 4: Records.** Register addendum 62 gains the result; STATUS and `.continue-here.md` dated entries; launch board row `s1`. Commit the note with them.

- [ ] **Step 5: Hand over.** Lands only on "land S-1" (merge onto the lane, lane ship check). Then her deploy per the note; the agent stamps `DEPLOYED.md`.

---

## Carried, not settled

- **G5:** a posted row without `pending_transaction_id` whose removal arrives in a later sync update: the match waits on the pending row until that update. Plaid documents the pair in one update; not verified at the vendor. **CORRECTED 2026-10-03: not a wait. In that split, S-1 withdraws an obligation the member paid (see the corrected G5 row). Plaid documents the pair "within the same overall update", not guaranteed.**
- **G6 / D1's alternative:** healing an app that lost a pending match's response before posting needs the app's primary path guarded (C-5 P2-3), a later build.
- C-5 P2-2 (serialize witness checks) and P2-3 (guard the primary path) stay proposals for her words.

## Self-review

- Part 0 → T1. G2, G7 need no task (the app already ignores `noMatch` on a settled record; cited). G3, G4 pinned in T1. G5, G6 carried.
- No placeholders except the T1 hash in the note, produced by T1 Step 6.
- Names match the test file (`storePendingMatch`, `drain`, `call`, `settlingTxn`); `callAll` is local to the C-2 describe (the FD-123(c) one is scoped to its own describe).
