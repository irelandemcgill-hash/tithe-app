# FD-127(7) — the community totals trust the client's `amount` with no bound

**Status: NOT APPLIED.** The rule below is **PROPOSED**. The founder has not ruled on it.
Nothing here is deployed, nothing here is merged into the lane, and no money moved or was
simulated at any point.

| | |
|---|---|
| Date | 2026-09-20 |
| Decision row | FD-127(7), `.planning/FOUNDER-OPEN-DECISIONS.md:156` |
| Code branch | `proposal/backend-witness-cooldown-and-totals-cap` @ `6faba45` (stacked on `0a1ba5a`, FD-127(4), from lane head `046dfb3`) |
| Patch | `.planning/proposals/2026-09-20-community-totals-cap.patch` (`backend/` only; applies on top of the FD-127(4) patch or standalone — see §6) |
| `git apply --check` | **Passes**, against a plain extraction of lane head `046dfb3` with the FD-127(4) patch pre-applied (§6) |
| Backend tests | **153 passed, 13 suites** with both proposals applied (baseline on the lane: 130 passed, 10 suites; this proposal alone adds 11 to FD-127(4)'s 142) |
| Swift tests | **None written, none run.** No Swift file is touched. |
| Digest re-pin needed | **No.** No Swift file is touched by this patch (verified: `git diff --stat` against the lane head touches only `backend/`). |
| Deploy | the founder's step, and the founder's alone |

---

## 1. The defect, in the code

`backend/firestore.rules:99-101` — `consequences` is fully client-writable:

```
match /consequences/{consequenceId} {
  allow read, write: if request.auth.uid == uid;
}
```

`backend/functions/index.js:872-919` (`onConsequenceRecord`, a Firestore `onDocumentCreated`
trigger on that exact path) reads `data.amount` from whatever document was just created and
adds it, unbounded, to the community aggregate:

```js
const rawAmount = Number(data.amount);
const amount = (Number.isFinite(rawAmount) && rawAmount > 0) ? rawAmount : null;
...
if (amount !== null) {
  tx.set(shardRef, { redirectDelta: admin.firestore.FieldValue.increment(amount) }, { merge: true });
  next = { ...next, totalRedirectedAllTime: agg.totalRedirectedAllTime + amount };
}
```

(`index.js:881-882,894-896`, pre-patch line numbers.) The only guard is "finite and
positive." A member's own ID token — no other member's data touched, no auth boundary
crossed — can write `{ amount: 999999999, method: "savings" }` into their own
`users/{uid}/consequences/{consequenceId}` and `totalRedirectedAllTime` (and the
per-obligation-method `redirectBreakdown` bucket) move by that amount for **every member who
reads the community aggregate**. `Tithe/Services/OnboardingStore.swift:10-18` (the comment on
`TitheAmountPolicy`) confirms independently what this session verified directly:

> "NO SERVER SURFACE ENFORCES A CEILING TODAY... exactly ONE server surface reads an amount
> at all — `onConsequenceRecord`... a Firestore trigger that validates only POSITIVITY (`> 0`,
> no upper bound) on a client-written value."

**Verified-in-code.** Both citations (`firestore.rules:99-101`, `index.js:872-919`) were read
directly in this session; the client-code comment independently corroborates the same finding
from the other side of the trust boundary.

## 2. The bounds used are the app's own, not invented

`Tithe/Services/OnboardingStore.swift:25-27` (`TitheAmountPolicy`):

```swift
enum TitheAmountPolicy {
    static let floor: Double = 10
    static let cap: Double = 200
```

This is the range every real member consequence's amount comes from — `RedesignAmountPolicy`
(`Tithe/Components/Redesign/BranchContentBlocks.swift:179-186`) reads these same two numbers
as `titheBounds` rather than carrying a second pair, and `scripts/ship-check.sh`'s "Amount
clamp literals" guard (its own comment names `TitheAmountPolicy`/`RedesignAmountPolicy` as the
one sanctioned path) exists specifically so no screen can bypass this policy with an inline
`min(max(`. A real member's Future or Philanthropy consequence amount is a value from this
$10-$200 range; **nothing in the shipped app ever produces an amount outside it.** No number
in this proposal is invented — both bounds are read from the file the app itself enforces
them from.

## 3. The proposed guard and its two constants

New file `backend/functions/consequenceAmountBounds.js` — pure, no network, no persistence,
no clock (mirrors `witnessRule.js`/`refreshCooldown.js`'s shape and test convention):

```js
const AMOUNT_FLOOR = 10;
const AMOUNT_CAP = 200;

function isValidConsequenceAmount(amount) {
  return typeof amount === "number" &&
    Number.isFinite(amount) &&
    amount >= AMOUNT_FLOOR &&
    amount <= AMOUNT_CAP;
}
```

Wiring, `index.js:909-919`:

```js
const rawAmount = Number(data.amount);
const amount = isValidConsequenceAmount(rawAmount) ? rawAmount : null;
if (data.amount !== undefined && data.amount !== null && amount === null) {
  console.warn(
    `[onConsequenceRecord] rejected out-of-bounds amount ${data.amount} for ` +
    `users/${uid}/consequences/${consequenceId} — app bounds are ` +
    `[${AMOUNT_FLOOR}, ${AMOUNT_CAP}] (TitheAmountPolicy, OnboardingStore.swift:26-27)`
  );
}
```

Everything downstream is unchanged: `amount === null` still means "nothing countable on the
dollar side," exactly the same variable the pre-existing code already threaded through the
early-return (`if (amount === null && method === null) return;`) and the shard/aggregate
writes. **One line of logic changed** (`isValidConsequenceAmount(rawAmount)` in place of
`Number.isFinite(rawAmount) && rawAmount > 0`), plus a log line so a rejected write is visible
in Cloud Logging rather than silently vanishing with no trace.

**Two constants, not one**, and deliberately **not shared across languages** the way
`WINDOW_DAYS`/`GRACE_DAYS` are: no Swift code needs to reason about this trigger, so there is
no twin file to keep in parity. The comment in `consequenceAmountBounds.js` states explicitly
that these two numbers must move **with** `TitheAmountPolicy.floor`/`.cap` if the founder ever
changes the app's own stake range — there is no automatic link between the two files, so a
future amount-policy change is a two-file edit, named as a risk rather than solved by this
patch (§7).

## 4. What is bounded and what is not

- **Bounded**: the dollar `amount` field alone — the only field this trigger ever adds to a
  running total.
- **Not touched**: `method`'s own `redirectBreakdown` bucket (`index.js:898-906`) — a plain
  count, not a dollar figure, and a client cannot inflate it beyond "one document, one
  increment" any more than it could before. `causeBreakdown` (charity slug counts) is the
  same shape and is likewise untouched.
- **Not touched**: an amount of exactly `0` or negative was already rejected before this
  patch (`rawAmount > 0`); this proposal narrows the accepted range further, from
  `(0, +Infinity)` to `[10, 200]`, it does not widen anything.
- **Not touched**: `Infinity`/`-Infinity`/`NaN`/non-number `amount` values were already
  rejected by `Number.isFinite` before this patch; this proposal keeps that guard (folded
  into `isValidConsequenceAmount`) and adds the upper/lower bound on top of it.

## 5. Already-written out-of-range documents

**Nothing.** This patch changes only what a *future* trigger invocation does with a
*newly created* document. Any `consequences` document already written with an out-of-bounds
`amount`, and any increment it already applied to `stats/shards/*` or
`community/aggregate.totalRedirectedAllTime`, is untouched — the trigger fires once, on
create, and does not re-process existing documents. If the founder wants the aggregate
corrected for a specific historical inflation, that is a **separate, one-time backfill**
(reading the flagged documents, computing the delta, and writing a correction) — not proposed
or costed here, and itself a money-adjacent write to a founder-facing aggregate that would
need its own review.

## 6. Patch stacking

This proposal's patch (`2026-09-20-community-totals-cap.patch`) was cut as the diff between
this branch's two commits (`0a1ba5a..6faba45`), i.e. it assumes the FD-127(4) cooldown patch
is already applied — both proposals touch the same two lines of `index.js`'s `require` block
(one line each, non-overlapping) but the diff tool computes context relative to the file as
FD-127(4) left it. **Verified**: `git apply --check` was run against a plain (non-git)
extraction of the lane head (`git archive 046dfb3`) with the FD-127(4) patch applied first,
and passes cleanly. If the founder wants FD-127(7) **alone**, without FD-127(4), the two
`require` lines and the doc-comment additions are independent of each other and a
hand-applied version (dropping the one `shouldSkipRefresh`-related line) would be a five
minute edit — not done here since both were asked for together and stack cleanly as given.

## 7. Tests, counts, mutants

### Pure decision — `consequenceAmountBounds.test.js`

4 tests: the two constants themselves (with the FOUNDER-TUNABLE-but-not-auto-linked comment
inline), a value inside the range, values outside the range in both directions, and
non-finite/non-number input (`Infinity`, `-Infinity`, `NaN`, a string, `null`, `undefined`).

### Wiring — new `onConsequenceRecord.test.js` (no prior test file existed for this trigger
at all — confirmed by grep across `__tests__/` before writing this one)

7 tests, run against the same in-process trigger harness `rollupStats.test.js` already uses
(`fns.onConsequenceRecord.run(event)` with the fake Firestore): a normal in-range amount
still counts exactly as before; the floor and cap are themselves valid (inclusive
boundaries); a wildly out-of-bounds amount with no recognized method leaves nothing
countable at all (no aggregate doc even created — the pre-existing early-return); an
out-of-bounds amount is rejected even when the method **is** recognized, and the method
bucket still counts (the amount and method paths are independent, per §4); a negative or
zero amount is rejected (unchanged from before); `Infinity`/`NaN` are rejected, never
coerced; and a fitness/wellbeing record with no amount at all is completely unaffected (the
pre-existing goal-based path).

### Red, then green

First red (before `consequenceAmountBounds.js` existed): module-not-found on the pure test
file; two real behavioral failures on the wiring file once the module existed but the
trigger wasn't yet wired to it (the out-of-bounds amount still counted). After the module and
wiring landed:

```
Test Suites: 13 passed, 13 total
Tests:       153 passed, 153 total
```

142 → 153 (with FD-127(4) already applied on this branch): **11 new** (4 pure + 7 wiring). No
pre-existing pin needed amendment for this proposal.

### Named mutant, killed by hand

| Mutant | Result |
|---|---|
| `isValidConsequenceAmount(rawAmount)` → `(Number.isFinite(rawAmount) && rawAmount > 0)` (the pre-patch guard, restored) | **2 failed** — "a wildly out-of-bounds amount... leaves NOTHING countable" and "an out-of-bounds amount is ignored even when the method is recognized" both die: `totalRedirectedAllTime` becomes `999999999` in both. |

Restored by editor after the run; full suite re-run green at 153.

## 8. What is NOT covered

- **The historical backfill** (§5) — explicitly out of scope, named as a separate, later
  decision if the founder wants it.
- **A two-file drift risk** (§3) — `AMOUNT_FLOOR`/`AMOUNT_CAP` here and
  `TitheAmountPolicy.floor`/`.cap` in Swift have no shared source or parity test the way
  `WINDOW_DAYS`/`GRACE_DAYS` do. A future change to the app's own stake range that does not
  also update `consequenceAmountBounds.js` would silently start rejecting (or under-guarding)
  real member amounts. Worth a comment now; a shared-config approach (e.g. reading the bound
  from a Firestore config doc both sides trust) would close it fully and is not proposed here
  as it is a larger change than "the smallest fix" this task asked for.
- **A member whose amount is legitimately clamped client-side already** (`TitheAmountPolicy.clamp`)
  can never produce an out-of-bounds document through the shipped app; this guard only ever
  fires against a raw API write, which is exactly its intended reach.
- **Rate or volume of malicious writes** — this proposal bounds the *value* of any one
  document's contribution; it does not limit how many documents a client could write. A
  client could still write many documents each at the $200 cap. That is a different problem
  (write-volume abuse) from the one FD-127(7) named (unbounded per-document amount) and is
  not addressed here.

## 9. What only a deploy can prove

- That the Cloud Functions log line actually surfaces in the founder's Cloud Logging view for
  a real rejected write — this session's fake Firestore/trigger harness proves the code path
  runs and the totals stay untouched, not that the `console.warn` reaches production logging
  infrastructure the way the founder would look for it.
- That `applyCommunityAggregateOnce`'s at-least-once dedupe marker behaves identically under
  real Cloud Functions retry semantics when the amount is rejected (the fake transaction
  wrapper in `__tests__/mocks/firebase-admin.js` models the happy path faithfully but not
  every real Firestore transaction contention case).

## 10. Conversion steps (the founder's, not the agent's)

1. **Read** this document. The bounds (§2, §3) are read directly from
   `TitheAmountPolicy.floor`/`.cap` — there is no number to rule on unless the founder wants
   this guard to use a *different* range than the app's own stake range (unusual, since the
   whole point is to mirror what the app can produce).
2. **Apply** on a branch cut from the lane head (after FD-127(4), or standalone per §6):
   ```
   git checkout -b <branch> redesign-2026-09
   git apply .planning/proposals/2026-09-20-witness-refresh-cooldown.patch   # if wanted together
   git apply .planning/proposals/2026-09-20-community-totals-cap.patch
   ```
3. **Backend tests:**
   ```
   cd backend/functions && npm ci && npx jest
   ```
   Expect `153 passed` with both proposals applied; `142 + this proposal's own 11 = 153` is
   the same total either order, since the two patches touch non-overlapping lines within the
   shared `require` block.
4. **Digest re-pin: none required.** No Swift file is touched.
5. **Commit** with a message that says the founder ruled, quoting the grant. This agent wrote
   no approval language and none appears in the branch.
6. **DEPLOY is the founder's step.** `--only functions:onConsequenceRecord` would carry this
   alone.

**One-line grant the founder would give to convert this:**

> "Convert FD-127(7) with the $10-$200 bound as written."

---

*Every claim above is labelled. Sections 1-5 and 7 are verified-in-code and verified-by-test
in this session, with file:line citations read directly, not assumed. Sections 6, 8, 9 state
their own limits plainly. Nothing is applied. Nothing is deployed.*

---

**Controller note, 2026-09-20.** The implementer's patch for this proposal only applied on top of
the witness-refresh cooldown patch (the two add adjacent `require` lines in
`backend/functions/index.js`). Two patches are therefore filed, so either proposal can be converted
without the other:
- `2026-09-20-community-totals-cap-standalone.patch` — applies to the lane head by itself
  (`git apply --check` clean at `046dfb3`; backend suite with it alone: **141 passed, 12 suites**,
  run by the controller in a scratch worktree).
- `2026-09-20-community-totals-cap-after-cooldown.patch` — the original, for converting it AFTER
  `2026-09-20-witness-refresh-cooldown.patch` (both together: 153 passed, 13 suites, the
  implementer's run).
