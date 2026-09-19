# FD-123(c) — one witness call checks every outstanding obligation before the cursor advances

**Status: NOT APPLIED.** Nothing here is deployed, nothing here is merged into the lane, and no
money moved or was simulated at any point. The founder converts this; the agent does not.

| | |
|---|---|
| Date | 2026-09-19 |
| Ruling | founder, 2026-09-19, verbatim: **"FD-123 a yes, b yes, c yes"** |
| Decision row | FD-123(c), `.planning/FOUNDER-OPEN-DECISIONS.md:152` |
| Register | `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §T addendum 5 |
| Code branch | `proposal/witness-all-obligations` @ `a45de30` (from lane head `b82c614`) |
| Patch | `.planning/proposals/2026-09-19-witness-all-obligations.patch` |
| Backend tests | **122 passed, 9 suites** (baseline on the lane: 112) |
| Swift tests | **2568 executed**, 4 skipped, on the stacked branch; see the (b) document. 4 new pins here. |
| Digest re-pin needed | **Yes, one** — `SettlementService.swift`. Digest in §8. Not re-pinned here. |
| Release build | `xcodebuild build -configuration Release` for the simulator: **BUILD SUCCEEDED** (run on the stacked branch, the redesign flag ON) |
| Deploy | the founder's step, and the founder's alone |

---

## 1. The ruling

> "FD-123 a yes, b yes, c yes"
> — founder, 2026-09-19

FD-123's own wording for (c), which this implements:

> "One witness call checks ALL of the member's outstanding obligations before the sync cursor
> advances."

(a) is already converted on the lane (`b82c614`). (b) is the stacked proposal,
`2026-09-19-attest-after-window.md`.

## 2. The defect, in the code

Three facts, each read this session against the current lane head.

1. **Candidates are ephemeral.** `backend/functions/transactionsSync.js:79,96-102,112` collects
   the drained rows into a local array and returns them. Nothing persists them; they die when
   the callable returns. That is deliberate — it is the privacy property in §3.3 of the witness
   spec, and `__tests__/witnessCheck.test.js:72-95` enforces it as an enumeration of the
   database.
2. **`/transactions/sync` is a cursor, and it only moves forward.**
   `transactionsSync.js:86-110` pages until `has_more` is false and returns the final
   `next_cursor`. A row already delivered is never delivered again.
3. **The cursor is persisted on EVERY outcome, including `noMatch`.** Pre-patch
   `backend/functions/index.js:321-328`:

   ```js
   if (!match) {
     // No witness-doc write on this path — the cursor persists
     // immediately (Plaid's own rule: only after the full drain, but
     // regardless of outcome — progress is not conditional on a match).
     if (nextCursor) {
       await itemDoc.ref.update({ transactionsCursor: nextCursor });
     }
     return { outcome: "noMatch", refreshUnsupported, capability };
   }
   ```

And the client supplies exactly ONE obligation per call:
`Tithe/Services/WitnessCheckService.swift:113-120` (pre-patch) sends `obligationID`, `amount`,
`incurredAt`, `refresh`; `index.js:193-202` (pre-patch) validates those four and nothing else.

**Why the server cannot fix this alone.** Obligations are not in Firestore. `ConsequenceStore`
is a JSON blob in the App Group's `UserDefaults` (`Tithe/Services/ConsequenceStore.swift:5-14`,
key `tithe.consequence.records`); it makes no Firestore call at all (grepped: no `Firestore`,
no `db.` in that file). The backend has never seen the member's obligation list. So the server
literally cannot enumerate what to check — which is why the closing move has to be the client
naming the list.

**Verified-in-code.** Every claim in this section cites a line read this session.

### The two-obligation scenario, worked

Member has **A = $25** (exited Sep 10) and **B = $40** (exited Sep 12). On Sep 13 they move
**$40** into the linked destination account. One transfer, intended for B.

| Step | Pre-patch |
|---|---|
| 1. App checks **A** | the drain pulls everything new since the cursor, including the $40 credit |
| 2. `firstMatch` for A | looks for $25; the $40 credit fails the amount check (`witnessRule.js:87`) |
| 3. `index.js` noMatch path | writes the advanced cursor. The $40 credit existed only in memory. **Gone.** |
| 4. App checks **B** | `syncCandidates` starts from the NEW cursor; Plaid says nothing about a row it already reported. **noMatch.** |
| 5. Day 7 | B lapses. Under the pre-(b) rules B then gates every session, permanently. |

The member paid. The app drained the evidence and threw it away between two calls it made
itself.

Two partial escapes exist, both luck: a **pending** credit's **posted** form arrives later as a
new row with a new `transaction_id`, and a Plaid `modified` row re-delivers. Neither helps a
credit that posted directly, and neither was designed.

## 3. The design chosen

**Option (i): the client sends its whole outstanding list; the server resolves every entry
against ONE drain, then advances the cursor once.** Plus the piece that makes (i) durable:
**a stored match is replayed** to the obligation it belongs to on that obligation's own next
check.

Request (additive):

```
{ obligationID, amount, incurredAt, refresh,          // unchanged: the PRIMARY
  obligations: [ {obligationID, amount, incurredAt}, … ] }   // NEW, optional, primary first
```

Response (additive):

```
{ outcome, refreshUnsupported, capability, match?,    // unchanged: the PRIMARY's answer
  results: { [obligationID]: { outcome, match? } } }  // NEW
```

Server behaviour, in order (`backend/functions/index.js`, this patch):

1. Validate the legacy triple exactly as before, through one shared `validateObligation`.
2. Validate the optional list with the same function; refuse a non-array or more than
   `MAX_OBLIGATIONS_PER_CALL = 25` entries. The list is member data crossing a trust boundary,
   so it is validated like the triple, not trusted like a flag.
3. Dedupe by `obligationID` (primary wins), then sort **earliest `incurredAt` first**, tie-break
   by `obligationID`. Deterministic, and the obligation open longest wins a contested transfer.
4. Drain once. Read the witness collection once, building `alreadySpent` and an `existingByID`
   map in the same pass.
5. For each obligation in order:
   - a stored match with `wasPending: true` runs the existing pending→posted reconcile
     (`updated` / `withdrawn`); when the posted form is not in this drain it **falls through to
     `firstMatch`**, exactly as the pre-patch code did. That fall-through is deliberate: short
     circuiting it to `noMatch` would be a second, unasked-for behaviour change on a money path
     (a pending sighting could no longer be displaced by another same-amount credit), and this
     proposal carries one change only;
   - a stored match with `wasPending: false` is **replayed** as a `match`;
   - otherwise `firstMatch` against the drained candidates, and on a match the witness doc is
     written and the transaction id is added to `alreadySpent` **inside the loop**, so one
     transfer still settles exactly one obligation.
6. **Then** the cursor is persisted, once.
7. The top-level `outcome`/`match` are the primary's, so an older client reads exactly what it
   reads today.

**Why the replay is load-bearing, not a bonus.** Without it (i) is only half a fix. Suppose A is
checked and B's credit is matched and recorded. B's next check drains from the advanced cursor
and sees nothing; `firstMatch` for B finds no candidate, and B's own transaction id is in
`alreadySpent` anyway. B would answer `noMatch` forever while a match document for B sat in
Firestore. The replay is what turns the drain's one sighting into something the member can
still collect. It also closes a second, pre-existing hole nobody had named: **a response lost in
flight after the server wrote the match document was previously unrecoverable** — the client
retried, the cursor had already moved, and the match was gone. Mutant (c2) below is the pin.

### The option rejected, and why

**Option (ii): do not advance the cursor on `noMatch`; re-drain next time.** Backend-only, no
client change, tempting. It does not work, and the scenario shows why in one line.

Run the same two obligations with the credits arriving in the other order — **A's $25 and B's
$40 both in one drain**:

1. Check A. A **matches**. The match path advances the cursor — past B's credit too.
2. Check B. Drain from the new cursor. Nothing. **noMatch, and B's credit is gone.**

So (ii) closes the hole only on the `noMatch` path and leaves it wide open on the `match` path,
which is the more common one (the member usually pays for something). Making the match path
also hold the cursor back is not an escape either: the cursor would then never advance, and
every check would re-drain the member's entire transaction history from an ever-older cursor —
unbounded pages against a cap of 50 (`transactionsSync.js:33`), an unbounded billed function,
and eventually a hard abort. Refresh billing is unaffected either way (`transactionsRefresh` is
one call per check regardless, `index.js` refresh block), but the drain is not free in time or
in Plaid page reads.

(ii) is therefore **insufficient by construction**, not merely weaker. Recorded here so the
question does not get re-opened.

**Also rejected: persist the drained candidates server-side** for the window's lifetime and
match against the stored set. It closes the hole and needs no client change, and it breaks the
promise the consent copy makes ("we keep that match and discard the rest"). The privacy
enumeration test exists precisely to make that impossible to do quietly. Not proposed.

## 4. iOS: yes, it changed — and how little

| File | Change | Pinned? |
|---|---|---|
| `Tithe/Services/WitnessCheckService.swift` | `others(besides:in:now:)` (pure, the selection rule), `payload(for:refresh:others:)` gains the list, `check(…)` passes it | no |
| `Tithe/Services/SettlementService.swift` | the default `onWitnessCheck` closure reads `consequenceStore.loadAll()` and hands the others along — **3 lines plus a comment** | **yes**, §8 |

`others(besides:in:now:)` is pure and picks the member's other `.future` records whose state is
`.outstanding`, `.pendingWitness` or `.lapsed`, excluding the primary, excluding anything before
`ObligationPolicy.witnessLaunchDate` (the same grandfather filter `ObligationSurface.resolve`
uses, `ObligationSurface.swift:20-23`), oldest first. The payload caps the whole list at 25 so
the client never builds a request the server refuses.

**The per-obligation `results` map is NOT consumed by the client in this proposal.** That is a
deliberate stop, and it is why the replay exists. What the member experiences: the transfer is
never lost, and each obligation settles on its own next check instead of all at once. Consuming
the map would mean `SettlementService` writing settlements for records the member did not act
on, in the same tap — a money-path semantics change and a UX question, both of them the
founder's, four days before submission. **Deferred, §11.**

## 5. Member stories, before and after

A = $25 incurred Sep 10, B = $40 incurred Sep 12, both `.future`, destination account linked
and consented.

| # | What the member does | Today (deployed) | With this patch |
|---|---|---|---|
| 1 | Moves $40 for B; taps "I've made the transfer" on **A** first | A noMatch. **B's credit is destroyed.** B never settles, lapses on day 7, gates every session | A noMatch; B's credit is matched and recorded. B settles on B's own next check |
| 2 | Moves $25 for A and $40 for B on the same day; taps **A** | A settles. **B's credit is destroyed** with the same cursor write | A settles; B is matched in the same call and recorded |
| 3 | Moves $25; has two $25 obligations open | whichever obligation is checked first takes it — order is whatever the UI happened to do | the **earlier-incurred** one takes it, every time, by rule |
| 4 | Taps, the network drops after the server recorded the match | the client sees an error; the retry drains from the moved cursor and answers noMatch. **The match is unreachable.** | the retry replays the stored match and settles |
| 5 | One obligation only (the common case) | match / noMatch | identical — same outcome, same match payload, same cursor |
| 6 | Pending credit, posted form arrives next check | `updated`, or `withdrawn` if it contradicts | identical, and now inside the loop so other obligations are still checked in that same call |

## 6. Tests, counts, mutants

Written test-first. Red before green, in that order, in the same sitting.

### Backend (`backend/functions`, jest)

Baseline on the lane: **112 passed, 9 suites**. After: **122 passed, 9 suites**.
First red run: **8 failed, 24 passed** in `witnessCheck.test.js`.

Ten new pins, all in `__tests__/witnessCheck.test.js`, describe block
`FD-123(c) — all outstanding obligations, one drain`:

| Pin | What it holds |
|---|---|
| the credit that settles the OTHER obligation is not discarded by this call | the two-obligation scenario, end to end, including the single cursor write |
| a match recorded for another obligation is returned on ITS own later check | the replay, with an empty drain |
| same-amount twins: one credit settles exactly one, the earlier-incurred | determinism; the ids are deliberately ordered *against* the incurred order so an id-sort would fail |
| §3.3 holds across the whole list: the only new documents are matches | the privacy enumeration, re-stated for N obligations |
| a legacy single-obligation request behaves exactly as it does today | backward compatibility with the installed build |
| pending -> posted reconcile still works with the list present | the reconcile did not regress when it moved into the loop |
| a withdrawal inside the list still REMOVES a document and never adds one | §3.3's second half |
| one transfer still settles one obligation, across calls as well as within one | `alreadySpent`, in-loop and persisted |
| a malformed obligations list is refused at the boundary, before Plaid | six malformed shapes including the 26-entry list |
| the list cannot widen the server's window | the trust boundary: WHAT, never HOW |

**Named mutants, killed by named assertions:**

- **(c1) — check only the primary obligation** (`const toCheck = [primary]`, i.e. revert the
  loop). Applied: **5 tests fail**, led by
  *"the credit that settles the OTHER obligation is not discarded by this call"*, which asserts
  `res.results["ob-B"].outcome === "match"` and the existence of `users/{uid}/witness/ob-B`.
  **Dies.**
- **(c2) — delete the stored-match replay** (fall through to `firstMatch`). Applied: **1 test
  fails**, exactly *"a match recorded for another obligation is returned on ITS own later
  check"*, which drains an empty page and asserts `res.outcome === "match"`. **Dies.** Restored
  and re-verified green after each.

### Swift (`TitheTests`)

Four new pins in `WitnessCheckServiceTests`:

| Pin | What it holds |
|---|---|
| `testThePayloadCarriesEveryOutstandingObligationWithThePrimaryFirst` | the list, its order, and that the legacy triple is untouched |
| `testWithNoOtherObligationsTheListIsJustThePrimary` | the degenerate case is still a list of one |
| `testOthersSelectsOnlyTheMemberOwnUnsettledMoneyObligationsOldestFirst` | fitness excluded, settled excluded, grandfathered excluded, the primary never doubled, oldest first |
| `testTheListIsBoundedSoOneCallCannotGrowWithoutLimit` | 40 in, 25 out — the client never builds a request the server refuses |

**Named mutants:**

- **(c3) — send only the primary** (drop `others` from the payload). Dies on
  `testThePayloadCarriesEveryOutstandingObligationWithThePrimaryFirst`'s
  `XCTAssertEqual(list?.count, 2)`.
- **(c4) — drop the `id != record.id` exclusion** in `others(besides:in:now:)`. Dies on
  `testOthersSelectsOnlyTheMemberOwnUnsettledMoneyObligationsOldestFirst`'s exact array
  assertion — the primary would appear in its own others list.

## 7. Files touched

| File | Lines | Digest-pinned |
|---|---|---|
| `backend/functions/index.js` | the `witnessCheck` callable; one new module-level constant and one validator | no |
| `backend/functions/__tests__/witnessCheck.test.js` | one new describe block | no |
| `Tithe/Services/WitnessCheckService.swift` | `others`, `entry`, `payload`, `check` | no |
| `Tithe/Services/SettlementService.swift` | the default `onWitnessCheck` closure only | **yes** |
| `TitheTests/WitnessCheckServiceTests.swift` | four pins and a fixture helper | no |

No member-facing string is added or changed. No `#if REDESIGN_ENABLED` site is added or removed
(`git diff redesign-2026-09 -- Tithe TitheTests | grep -c REDESIGN_ENABLED` = **0**). None of
`SessionService.swift`, `SessionPhase.swift`, `ShieldEnforcementService.swift`, `Schema*.swift`,
`TitheMigrationPlan.swift`, `LaunchConfigService.swift` is touched.

## 8. The digest pin

`MoneyPathDigestPinTests` **will fail on this branch**, and that is the tripwire working.
It is deliberately **not** re-pinned here — the new digest is reported so the founder's
conversion commit carries it, which is the point of the mechanism.

| File | Pinned digest (lane) | New digest (this branch) |
|---|---|---|
| `Tithe/Services/SettlementService.swift` | `0944ffbfb9d36e448dd4ef9d3d34e0db9160a3e331087ef1d2fe9e5d13041403` | `d9b34e475f39e788b4d99567b91de680152a8c7b223aa8e0301bac423a7aa7e6` |

No other pinned file changes.

## 9. Backward compatibility — and the ship/deploy order

The app may reach the App Store before or after the founder deploys. Both orders are safe.

| Client | Server | What happens |
|---|---|---|
| **old** (installed build) / **old** (deployed backend) | today's behaviour: one obligation per call, the cursor advances, FD-123(c) stays open. Nothing regresses. |
| **old** client / **new** server | the request has no `obligations` key, so the list is just the primary. Same outcome, same match, same cursor as today. The response gains a `results` key the old client ignores (`WitnessCheckResponse.decode` reads named keys only, `WitnessCheckService.swift:48-85`). |
| **new** client / **old** server | the deployed `witnessCheck` destructures four fields and never looks at `obligations`; an unknown key is ignored. The legacy triple is still sent and still names the primary, so the response is exactly today's. FD-123(c) stays open until the deploy, but **nothing breaks**. |
| **new** client / **new** server | the hole is closed. |

The one asymmetry worth stating: **shipping the app first is harmless; deploying the backend
first is also harmless.** Neither half depends on the other to function.

## 10. Conversion steps (the founder's, not the agent's)

1. Read this document. The ruling is already given ("c yes"); what is open is §11.
2. Apply on a branch cut from the lane head:
   ```
   git checkout -b <branch> redesign-2026-09
   git apply .planning/proposals/2026-09-19-witness-all-obligations.patch
   ```
   `git apply --check` has been run against a clean checkout of `redesign-2026-09` and passes.
3. Backend: `cd backend/functions && npm ci && npx jest` — expect **122 passed**.
4. Swift: `xcodebuild test -scheme Tithe -destination "id=<sim>" -derivedDataPath <lane DD>
   -only-testing:TitheTests/WitnessCheckServiceTests`.
5. **Re-pin** `SettlementService.swift` in `TitheTests/MoneyPathDigestPinTests.swift` with the
   digest in §8, **in the same commit**, with a message quoting the founder's grant. This agent
   wrote no approval language and none appears in the branch.
6. **DEPLOY is the founder's step.** The agent has not deployed and will not. The deploy appends
   one stamp line to `backend/functions/DEPLOYED.md` in the same sitting, per ENGINEERING-METHOD
   §Multi-session governance and that file's own header rule.

## 11. Open risks, and what the founder must still rule

1. **Consuming `results` client-side — deferred, and it is a product question.** Should one tap
   on obligation A settle obligation B in the same moment, without the member acting on B? It is
   defensible (the money moved) and it is also a surprise. Not built. The replay means nothing
   is lost either way.
2. **The replay changes what a check can answer.** An obligation the client believes outstanding
   can now come back `match` from a document written on an earlier call — including **after its
   7-day window has closed**, if the transfer was witnessed inside it. That is correct, and it
   is new behaviour worth knowing about.
3. **Cost.** One drain now serves N obligations instead of one drain each, so page reads go
   **down**, not up. `transactionsRefresh` billing is unchanged (one per check, same flag).
4. **The 25 cap** is a judgement, not a measurement. A member past 25 unsettled money
   obligations gets the 25 oldest; the rest wait for the next call.
5. **Ordering rule.** Earliest-incurred wins a contested transfer. The alternative (latest first,
   or amount-closest) was not proposed. Say so if you want a different one.

## 12. What the 2026-09-24 hardware walk must show

The simulator cannot prove this. It needs a real bank, two real obligations and a real transfer.

1. Incur **two** Future obligations of **different** amounts on the same linked account.
2. Move the money for the **second** one only.
3. Open the app and tap "I've made the transfer" on the **first** one. It must answer noMatch.
4. Then tap the second one. **It must settle.** Pre-patch it cannot, and that is the whole
   proposal in one tap.
5. Check the Firestore `users/{uid}/witness` collection: exactly one document per settled
   obligation, and nothing else new.
6. Repeat step 3 with the network cut immediately after the tap, then retry: the replay must
   settle it rather than answer noMatch.
