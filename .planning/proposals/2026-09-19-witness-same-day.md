# FD-123(a) — a transfer made the same day as the exit can never be witnessed

**Status: NOT APPLIED.** The rule below is **PROPOSED**. The founder has not ruled on it.
Nothing here is deployed, nothing here is merged into the lane, and no money moved or was
simulated at any point.

| | |
|---|---|
| Date | 2026-09-19 |
| Decision row | FD-123(a), `.planning/FOUNDER-OPEN-DECISIONS.md:152` |
| Code branch | `proposal/witness-same-day` @ `bf82969` (from lane head `c781e39`) |
| Docs branch | `proposal/witness-same-day-docs` (this file + the patch only) |
| Patch | `.planning/proposals/2026-09-19-witness-same-day.patch` (353 lines) |
| Backend tests | **112 passed, 9 suites** (baseline on the lane: 104) |
| Swift tests | written, **NOT RUN** — no `xcodebuild` in this session |
| Digest re-pin needed | **No.** No file in `TitheTests/MoneyPathDigestPinTests.swift` is touched. |
| Deploy | the founder's step, and the founder's alone |

---

## 1. The defect, in the code

`backend/functions/witnessRule.js:57` (as deployed 2026-08-23):

```js
if (candidate.date < incurredAt) return false;
```

Two different units are being compared.

- `candidate.date` is **UTC midnight** of Plaid's date-only `date` field.
  `backend/functions/transactionsSync.js:39-41` — `toEpochSeconds(dateString)` is
  `Date.parse(dateString) / 1000`, and `transactionsSync.js:50` puts its result on the
  candidate. Plaid's `date` is `YYYY-MM-DD`; JS parses a bare date as UTC midnight.
- `incurredAt` is the exit's **full timestamp** in epoch seconds.
  `Tithe/Services/WitnessCheckService.swift:117` sends
  `record.triggeredAt.timeIntervalSince1970`; `backend/functions/index.js:193,200-201`
  receives and validates it; `index.js:318-319` passes it to `firstMatch`.

So for any exit not at exactly 00:00:00 UTC, a transfer posted **the same day** carries a
date strictly less than `incurredAt` and is refused. Every retry is refused identically —
the comparison is deterministic, so "check again later" never helps.

Worse for an evening exit. 9 PM Eastern is 01:00 UTC the **next** day, so even flooring
`incurredAt` to its own UTC day would not save the member: their local date is a day behind
the exit's UTC date. This is why the proposal is a grace **day** and not a floor.

The backend's own fixture dates its settling transfer at `INCURRED + 3_600`
(`__tests__/witnessRule.test.js:93`) — a 1970-epoch number line where both sides are bare
integers. The unit mismatch is invisible to every pin in the pre-existing suite. That is how
this shipped.

**Verified-in-code.** Every claim in this section cites a line I read.

## 2. The member stories, before and after

`exit` is wall-clock; `transfer` is the date Plaid reports. Obligation $25 into the linked
destination account, exact amount, money in.

| # | Member story | Exit (UTC) | Transfer date | Today | Proposed |
|---|---|---|---|---|---|
| 1 | Exits 3 PM Eastern, moves the money that afternoon | 2026-09-19 19:00 | 2026-09-19 | **noMatch** | match |
| 2 | Exits 9 PM Eastern, moves the money that evening | 2026-09-20 01:00 | 2026-09-19 | **noMatch** | match |
| 3 | Exits 11:30 PM Pacific, moves the money that night | 2026-09-20 06:30 | 2026-09-19 | **noMatch** | match |
| 4 | An unrelated credit two days before the exit | 2026-09-19 19:00 | 2026-09-17 | noMatch | noMatch |
| 5 | Moves the money on their seventh day | 2026-09-19 19:00 | 2026-09-26 | match | match |
| 6 | Moves the money on the ninth day | 2026-09-19 19:00 | 2026-09-28 | noMatch | noMatch |
| 7 | Right amount, wrong account (checking, not the destination) | 2026-09-20 01:00 | 2026-09-19 | noMatch | noMatch |
| 8 | $24.99 instead of $25 | 2026-09-20 01:00 | 2026-09-19 | noMatch | noMatch |
| 9 | Money **out** of the destination account | 2026-09-20 01:00 | 2026-09-19 | noMatch | noMatch |

Rows 1–3 are the defect. Rows 4 and 6–9 are the guardrails, pinned so the fix cannot
quietly widen them. Row 5 is the deadline question, answered in §4.

## 3. The proposed rule and its one constant

`backend/functions/witnessRule.js:48,58-60,88-96`:

```js
const GRACE_DAYS = 1;

function startOfUTCDay(epochSeconds) {
  return Math.floor(epochSeconds / 86_400) * 86_400;
}
...
  const earliestAllowed = startOfUTCDay(incurredAt) - GRACE_DAYS * 86_400;
  if (candidate.date < earliestAllowed) return false;
  const deadline = incurredAt + WINDOW_DAYS * 86_400;
  return candidate.date <= deadline;
```

**One constant.** A different founder ruling is a one-number change:
`GRACE_DAYS = 0` floors to the exit's own UTC day and keeps story 1 while losing stories 2
and 3; `GRACE_DAYS = 2` would widen the collision surface further for no US benefit. The
number lives beside `WINDOW_DAYS` and carries the same FOUNDER-TUNABLE comment, in both
languages.

**Why a whole day, not a floor.** Plaid's `date` is the *bank's* local posting date. For any
member east of UTC-0 offset zero — which is every US member — an evening exit has already
crossed into the next UTC day. Flooring `incurredAt` alone leaves stories 2 and 3 broken.
One day covers UTC-4 through UTC-10 with room to spare.

### The cost, stated plainly

**A credit of the identical amount into the destination account, dated the calendar day
BEFORE the exit, can now settle the obligation.** A member who happened to move $25 into
savings on Friday and then exits a session on Saturday has that Friday transfer accepted as
the settlement of Saturday's obligation.

What still constrains it, and what does not:

- **Exact amount to the half cent** (`witnessRule.js:87`), and stakes are $10–$200 in $5
  steps. Verified-in-code as a constraint; its strength is a judgement, not a measurement.
- **Destination-account match** (`witnessRule.js:84`) — a credit into checking never counts.
- **`alreadySpent`** (`index.js:309-317`) — and here the honest answer the brief asked for:
  **`alreadySpent` does NOT cover this case.** That set is built only from persisted witness
  documents, i.e. from transfers that *already settled something*. A transfer that pre-dates
  the obligation and settled nothing appears in no witness doc, so it is in no `alreadySpent`
  set, and the grace day admits it freely. `alreadySpent` prevents double-spending a
  settling transfer; it is not a defence against an unrelated one.

So the mitigation stack for the grace day is really two items, not three: exact amount and
exact account. That is the trade the founder is being asked to accept.

## 4. The deadline side — analysed, and deliberately NOT changed

The brief asked whether `incurredAt + 7d` against UTC-midnight dates truncates the last day.

**It does not.** Let `D0 = startOfUTCDay(incurredAt)` and `incurredAt = D0 + t`, `0 ≤ t < 86400`.
Every candidate sits at `D0 + k*86400` for integer `k`. It passes the deadline when
`k*86400 ≤ t + 7*86400`, i.e. `k ≤ 7 + t/86400`, and since `t/86400 < 1` and `k` is an
integer, that is exactly `k ≤ 7`. The seventh UTC day is admitted **whatever hour the exit
happened**, because the date-only field has already discarded the transfer's time of day.
An evening transfer on day seven carries the same epoch as a morning one.

Story 5 in the table above passes on today's deployed code, and it passed on the first red
run before any change. That is the empirical half of this proof.

**Recommendation: leave the deadline alone. No second constant.** Flooring the deadline to
`D0 + 7*86400` would change no real candidate's verdict (both forms admit exactly `k ≤ 7`)
and would only differ for synthetic mid-day candidates that Plaid cannot produce. The diff
stays at one helper and one constant.

One consequence worth naming so it is not a surprise: with the grace day the total admitted
span is up to nine UTC calendar days (grace day, `D0`, and seven more). The member-facing
number stays 7 — `CopyBank.Obligation.giveInstruction` and `lapsedLine`
(`Tithe/Utilities/CopyBank.swift:1866,1869`) both read `WitnessRule.windowDays`, which is
unchanged, so no copy moves and the copy register is untouched.

## 5. Every other comparison of `incurredAt` to a candidate date

Enumerated by grep across `backend/functions` (`incurredAt`, `days_requested`), not by
assumption.

| Site | What it does | Same flaw? |
|---|---|---|
| `witnessRule.js:88-97` (`settles`) | The rule itself | **Yes — this is the defect.** Fixed here. |
| `witnessRule.js:106-130` (`firstMatch`) | Filters `alreadySpent`, delegates to `settles`, then picks the earliest by `date` | No. It compares candidate dates to *each other*, never to `incurredAt`. Inherits the fix. |
| `witnessRule.js:140-159` (`reconcile`) | Pending → posted resolution | **No date comparison at all.** Matches on `pendingTransactionID` (`:141`), sign and amount (`:144-145`). Unaffected by the flaw and unaffected by the fix. |
| `index.js:193,200-201` | Receives and type-validates `incurredAt` | No comparison. |
| `index.js:318-319` | Sole call into `firstMatch` | No comparison of its own. |
| `index.js:275-305` (the reconcile branch) | Finds the posted form by `pendingTransactionID` | No date comparison. |
| `linkTokenRequest.js:34,105` | `transactions: { days_requested: 30 }` | Not a comparison — a history *floor*. 30 days comfortably covers the grace day plus the 7-day window, so the grace day is reachable in the data Plaid will return. Note it is **immutable once Transactions is added to an Item** (`linkTokenRequest.js:93`), so it cannot be widened later for existing members. |

`incurredAt` is compared to a candidate date in exactly **one** place in the whole backend.

## 6. Tests, counts, mutants

### First red (TDD)

Failing cases were added first, with real wall-clock timestamps, each named for the member
story. Against today's deployed rule:

```
● FD-123(a): the transfer the member made the same day › exit 3 PM Eastern, transfer the same afternoon, settles
● FD-123(a): the transfer the member made the same day › exit 9 PM Eastern, transfer that same evening, settles
● FD-123(a): the transfer the member made the same day › exit 11:30 PM Pacific, transfer that same night, settles
Tests:       3 failed, 25 passed, 28 total
```

Exactly the three same-day stories. Stories 4–9 passed unchanged before the fix, which is
the guardrail evidence: the change does not loosen account, amount, direction or the
deadline.

### Green

```
Test Suites: 9 passed, 9 total
Tests:       112 passed, 112 total
```

104 → 112. Eight new pins: seven member stories plus one grace-floor boundary pin. One
existing pin was **amended, not deleted** — see §7.

*Caution on the number:* the brief notes a separate unapplied proposal (`drop-plaid-identity`)
also brings the suite to 112. These are different 112s. This proposal's baseline is 104 on
`redesign-2026-09` and it adds 8. If both land, expect 120, and re-baseline rather than
assuming.

### Mutants, killed by hand

| Mutant | Result |
|---|---|
| `GRACE_DAYS = 1` → `0` | **3 failed** — the 9 PM Eastern and 11:30 PM Pacific stories die, plus the grace-floor pin. (The 3 PM story survives, which is the correct signal: flooring alone fixes daytime exits only.) |
| The grace floor reverted to `if (candidate.date < incurredAt)` | **4 failed** — all three same-day stories die, plus the grace-floor pin. This is the deployed bug, and the suite now refuses it. |
| The floor line deleted entirely (any old credit admitted) | **3 failed** — the two-days-before story and both floor pins die. |

Restored by editor after each; full suite re-run green at 112.

## 7. The one pin that moved, and why

`__tests__/witnessRule.test.js` previously pinned:

```js
test("a credit before the obligation existed never settles", () => {
  expect(matches(fixture({ amount: -25, date: INCURRED - 60 }))).toBe(false);
});
```

That **minute** was the defect encoded as a pin. Under the proposal it now returns true, so
the pin had to move or the fix could not land. It is amended in place, with a dated comment
saying what it used to assert and why, to a credit outside the new floor
(`INCURRED - 2*86_400`). Its Swift twin moves identically. This is a deliberate pin change
in the same commit as the rule change, per the house rule that a moved pin carries its own
justification.

The parity header's pin count moved 21 → 28 in the same edit.

## 8. The Swift twin — it carries the same comparison, and it is mirrored

`Tithe/Services/WitnessRule.swift:40` (before):

```swift
guard candidate.date >= incurredAt else { return false }
```

**Identical flaw, same units.** The JS file's header states the contract outright
(`witnessRule.js:9-10`): "this file and the Swift rule implement ONE behavior. Every change
lands in both languages with its twin pins, or in neither." So the change is mirrored:
`graceDays`, `startOfUTCDay(_:)`, and the same guard, with the same comments.

**Two facts the founder should have when weighing this.**

1. **The Swift `settles` / `firstMatch` / `reconcile` are not called by any shipping code
   today.** Grepping `WitnessRule.` across `Tithe/` and `TitheTests/` returns only
   `WitnessRuleTests.swift` for those three symbols. Matching runs server-side. What
   production Swift actually uses from this file is the **window length only**:
   `ObligationPolicy.windowCloses` (`Tithe/Services/ObligationPolicy.swift:64`) and two
   CopyBank strings (`Tithe/Utilities/CopyBank.swift:1866,1869`) read
   `WitnessRule.windowDays`.
2. **So mirroring changes no shipping behaviour on the client.** It is done for the parity
   contract, so the two rules cannot drift, and so that a future move of matching back into
   the app does not silently reintroduce the deployed bug.

`ObligationPolicy.swift` is **not** touched. `windowCloses` is the lapse clock, it measures
from `triggeredAt` forward, and the grace day is a floor *behind* the obligation — the two do
not interact.

### Swift tests: written, NOT RUN

Six member stories plus the moved floor pin and a `graceDays` boundary pin were added to
`TitheTests/WitnessRuleTests.swift`. **They have not been executed** — this session was
instructed to use neither the simulator nor `xcodebuild`, and it used neither.

The controller runs:

```
xcodebuild test -project Tithe.xcodeproj -scheme Tithe \
  -destination 'platform=iOS Simulator,name=tithe-p3-sim' \
  -derivedDataPath <lane DerivedData> \
  -only-testing:TitheTests/WitnessRuleTests
```

Expected: 28 tests pass. If `ISO8601DateFormatter` behaves unexpectedly on the date-only
parse, the helper `plaidDate(_:)` is the only place to look — it sets
`formatOptions = [.withFullDate]` and `timeZone = UTC` deliberately, to reproduce
`transactionsSync.toEpochSeconds` exactly.

### Digests

**No digest-pinned file is touched.** The ten files in
`TitheTests/MoneyPathDigestPinTests.swift:22-33` are unchanged by this patch; `git diff
--name-only` against the lane head returns exactly four files, none of them pinned.
`WitnessRule.swift` is not in the pin table.

For the record, if the founder wants `WitnessRule.swift` added to the table as part of
accepting this (a reasonable ask — it is a money-path rule that had no tripwire), its
SHA-256 on the proposal branch is:

```
1faee8cd2dfc5b6cd08e05ba698b5ebbd89585a030cb068f07b561e9e7d622d2  Tithe/Services/WitnessRule.swift
```

Adding it to the pin table is a **separate founder decision** and is not part of this patch.

---

## 9. FD-123(b) — after day 7, a witnessable member has no way out

**Verdict: the payments reviewer's reading is CONFIRMED, and it is worse than "no way out" —
it is permanent.**

What a member with a linked, consented, refresh-capable account can do on day 8:

- **A later transfer cannot match.** `witnessRule.js:95-96`: the deadline is
  `incurredAt + 7d`, exclusive of anything after. The eighth UTC day is refused forever.
  (Pinned in this proposal as story 6.)
- **The obligation is `.lapsed`.** `Tithe/Services/ObligationPolicy.swift:75` —
  `now <= windowCloses(for: record) ? .pendingWitness : .lapsed`, and `windowCloses` is
  `triggeredAt + 7d` (`:63-65`). Nothing reopens it: `lapse(_:)` (`:143-145`) only clears
  `claimedAt` and stamps `lapsedAt`.
- **Attestation is genuinely refused.** `ObligationPolicy.canAttest` (`:92-97`) returns
  `false` for `.available` and true for the four broken-witness capabilities. The backend
  computes the capability from facts (`backend/functions/index.js:206` sets
  `capability = "available"` as the default and only downgrades it at `:212,224,239,242,254`),
  and `SettlementService.attestWithLiveCapability` (`Tithe/Services/SettlementService.swift:259-270`)
  re-checks it live rather than trusting a cached one. A member whose bank works correctly is
  therefore structurally barred from the "Confirm on my word" path — precisely, and by design
  under Ruling C. The design assumed the witness would eventually see the transfer. Past day
  7 it cannot.
- **Every session is blocked, with no time limit.** `ObligationPolicy.gatesNextSession`
  (`:80-88`) returns true for `.lapsed`; `SessionService.canStartSession` (`:261-265`)
  refuses the start with `lastStartRefusal = .obligationOutstanding`. There is no expiry,
  no decay, no escape hatch anywhere in that path.
- **The lapsed screen states something false.**
  `Tithe/Screens/Redesign/ObligationScreens.swift:156` reads: "It stays open until you move
  it. Reclaiming cannot start again until it does." Past day 7, moving it changes nothing —
  the witness will not look at it. The screen's only CTA is "I've made the transfer"
  (`:157`), which re-claims a window that has already closed. **The copy promises a remedy
  the code does not provide.** That is a truth defect, not a style one, and it is the same
  category as the Health footnote the founder already ruled against.

Net: a member who exits, genuinely intends to pay, and is eight days late is permanently
locked out of their own app with a screen telling them to do something that will not work.
Combined with (a), a member who transferred *on the day of the exit* reaches this state
**having actually paid**.

### The smallest change for the recommended policy

Recommended policy (the founder's own tentative wording in FD-123): *once the window has
passed, the member may confirm on their word.* The smallest expression of that is **one
line**, because the refusal is already funnelled through a single pure function:

`Tithe/Services/ObligationPolicy.swift` — change `canAttest(_:)` to take the derived state
as well as the capability, and allow attestation when the state is `.lapsed` regardless of
capability. Everything downstream already routes through it: `SettlementService.attest`
(`:272-290`) treats a nil return as *the* refusal and never infers one locally, and
`RedesignFulfillFlow.attest()` (`:105`) is the only UI entry point.

Files the change would touch, **all hard-gated, none touched by this proposal**:

| File | Why |
|---|---|
| `Tithe/Services/ObligationPolicy.swift` | the rule itself — **digest-pinned**, would need a re-pin |
| `Tithe/Services/SettlementService.swift` | passes the state into the new signature — **digest-pinned**, re-pin |
| `Tithe/Screens/Redesign/ObligationScreens.swift` | the lapsed screen gains the attest CTA |
| `Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift` | routes the new CTA |
| `TitheTests/ObligationPolicyTests.swift` | the pins |
| `TitheTests/MoneyPathDigestPinTests.swift` | two new digests |

And a **copy decision**, which is the founder's alone: the lapsed screen's `sub` line
(register string, status `final`) becomes false-by-omission once attestation is available,
and `CopyBank.Obligation.attestCTA` ("Confirm on my word",
`Tithe/Utilities/CopyBank.swift:1877`) would appear on a surface it was not written for.
Under the copy rule that is a P-number proposal, not an engineering edit.

**(b) is out of scope for this patch by instruction and stays that way.**

## 10. FD-123(c) — checking obligation A can destroy obligation B's transfer

**Verdict: CONFIRMED, with a concrete mechanism.** The credit is not "consumed" by a match —
it is discarded by the **cursor**, which advances on every outcome including `noMatch`.

The mechanism, in three code facts:

1. **Candidates are ephemeral.** `transactionsSync.js:96-102,112` collects them into a local
   array and returns them. Nothing persists them. They die when the function returns.
2. **`/transactions/sync` returns changes since the cursor**, and the drain runs the cursor
   forward to `next_cursor` across all pages (`transactionsSync.js:107-109,112`). A row
   already delivered is not delivered again.
3. **The cursor is persisted even when nothing matched.** `backend/functions/index.js:324-328`
   — on the `noMatch` path, `if (nextCursor) await itemDoc.ref.update({ transactionsCursor:
   nextCursor }); return { outcome: "noMatch", ... }`. The comment above it is explicit that
   "progress is not conditional on a match."

### The two-obligation scenario

Member has two outstanding Future obligations: **A = $25** (exited Sep 10) and **B = $40**
(exited Sep 12). On Sep 13 they move **$40** into the linked savings account. One transfer,
intended for B.

1. The app checks **A** first (any order the UI happens to use — Home resolves the gating
   record, and the maintenance sweep in `SettlementService.runWitnessMaintenance` iterates
   `consequenceStore.loadAll()`). The drain pulls everything new since the stored cursor,
   including the $40 credit, and advances the cursor past it.
2. `firstMatch` for A looks for **$25**. The $40 credit fails the amount check
   (`witnessRule.js:87`). No match.
3. `index.js:326` writes the advanced cursor. The $40 credit — which existed only in that
   function's memory — is gone.
4. The app checks **B** for $40. `syncCandidates` starts from the *new* cursor. Plaid returns
   nothing about a transaction it has already reported. **noMatch.**
5. B never settles. B lapses on day 7. B gates every session forever (see §9).

The member paid. The app took their money's evidence and threw it away between two calls it
made itself.

**Two partial escapes, both luck rather than design:** if the credit was **pending** when A
checked, its **posted** form later arrives as a new row with a new `transaction_id`, giving B
a second chance; and a Plaid `modified` row re-delivers. Neither is a mechanism anyone
designed, and neither helps a credit that posted directly.

The shape of a real fix (not proposed here, not costed here): either persist the drained
candidates for the window's lifetime and match every outstanding obligation against the
stored set, or match **all** outstanding obligations in one call before advancing the cursor.
The second is smaller and keeps the privacy boundary where it is — the candidates still never
leave the function. Both are money-path changes needing the founder's word and their own
proposal.

---

## 11. Conversion steps (the founder's, not the agent's)

1. **Read** this document and rule on `GRACE_DAYS`. If the ruling differs, change the one
   constant in **both** `backend/functions/witnessRule.js:48` and
   `Tithe/Services/WitnessRule.swift:36`, and the two pins that assert it.
2. **Apply** on a branch cut from the lane head:
   ```
   git checkout -b <branch> redesign-2026-09
   git apply .planning/proposals/2026-09-19-witness-same-day.patch
   ```
   `git apply --check` has been run against a clean checkout of `redesign-2026-09` and
   passes.
3. **Backend tests:**
   ```
   cd backend/functions && npm ci && npx jest
   ```
   Expect `112 passed`.
4. **Swift tests** (not run here):
   ```
   xcodebuild test -project Tithe.xcodeproj -scheme Tithe \
     -destination 'platform=iOS Simulator,name=tithe-p3-sim' \
     -derivedDataPath <lane DerivedData> \
     -only-testing:TitheTests/WitnessRuleTests
   ```
   Expect 28 tests.
5. **Digest re-pin: none required.** No pinned file is in the patch. (If the founder also
   wants `WitnessRule.swift` added to the pin table, the digest is in §8 — separate decision.)
6. **Commit** with a message that says the founder ruled, quoting the grant. This agent wrote
   no approval language and none appears in the branch.
7. **DEPLOY is the founder's step.** The agent has not deployed and will not. The deploy
   appends one stamp line to `backend/functions/DEPLOYED.md` in the same sitting, per
   ENGINEERING-METHOD §Multi-session governance and the file's own header rule.

**On timing.** The broken rule is **live** (deployed 2026-08-23) and it breaks the central
mechanic of the Future path for the most common member behaviour — paying immediately. The
founder may reasonably deploy this ahead of the 2026-09-26 cutover rather than waiting for
it. The patch is backend-only in effect (§8: the Swift half changes no shipping behaviour),
it touches one pure function, and a `--only functions:witnessCheck` deploy would carry it.
That is a judgement for the founder, offered as one.

## 12. What the 2026-09-24 hardware walk must show

The simulator cannot prove this. It needs a real bank, a real transfer and real Plaid
latency.

**The walk:**

1. Start a session, exit early on the Future path, incur an obligation. **Note the wall-clock
   time and the device time zone** — an evening exit (after ~8 PM Eastern) is the case the
   grace day exists for and is the one worth doing.
2. Move the exact amount at the same bank, into the linked destination account, **the same
   day**.
3. Tap "I've made the transfer" (`CopyBank.Obligation.claimCTA`).
4. Expected end state: `outcome: "match"`, the obligation `.verified`, the session gate
   lifted.

**The latency caveat, and it is the important part.** A real ACH or internal transfer may not
appear in Plaid Transactions for **hours, or a full business day**. So:

> **A `noMatch` on the first check is NOT a failure of this fix.**

The walk is only conclusive when the transfer has actually surfaced in Plaid. Distinguish the
two by checking again after the transfer is visible at the bank — and specifically re-check
**the next day**, because that is the case today's deployed rule can never pass and the
proposed rule must.

Capture, at minimum: the exit timestamp with time zone, the transfer's Plaid `date` when it
surfaces, the `outcome` of each check, and the elapsed time from transfer to first match.

**What the member sees while waiting, and whether the copy is honest about it.**
`CopyBank.Obligation.pendingEyebrow` = "Transfer pending"
(`Tithe/Utilities/CopyBank.swift:423`) and `watchingLine` = "Tithe is watching for it."
(`:1872`). Both are **true and honest for the wait**: they state a state, they promise no
timing, and they do not claim the transfer was seen. Under the three-question test they
answer "what is my current state." Nothing needs changing there.

What the member is **not** told is that their bank may take a day to report it, so a member
who checks twice in ten minutes and sees "Transfer pending" both times has no way to know
whether that is normal. That is a **gap, not a false statement** — the copy is honest by
omission-of-promise rather than dishonest. Whether to add a latency line is a copy decision
(P-number, founder's), and the three-question test arguably favours adding one: it explains
something the member could not reasonably infer from the interface. **Raised here, not
written.** No member-facing string is changed by this patch.

---

*Every claim above is labelled. Sections 1–8 and 10 are verified-in-code with file:line
citations I read in this session. Section 9 re-verifies the payments reviewer's reading
against the code and confirms it. The Swift half is written and NOT RUN. The rule is
PROPOSED. Nothing is applied.*
