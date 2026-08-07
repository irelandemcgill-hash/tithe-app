# Verified Self-Transfer — engineering plan

**Status:** REVIEWED, REVISED, DEFECTS CLOSED (`/autoplan` 2026-08-06, corrections same day).
Three independent review voices ran against the first draft (Codex unavailable on this
machine, so single-model — noted, not hidden). 18 defects were found, including three of
the author's own. **All 18 are resolved in the text below**; the register at §10 records
each one and how, so nothing is silently absorbed.

> ## ✅ CLEARED TO BUILD — 2026-08-07
>
> **Counsel gave full clearance** to build this flow (no immediate concerns on money
> transmission, consumer protection incl. the session gate, or the verification asymmetry).
> Standing instruction: *personal information protection at the forefront* — which §5's
> minimisation rules implement and §8's compliance test proves.
>
> **This supersedes the P4 "build after 30 days of data" ruling below**, for one reason:
> the critical path flipped. Legal was the blocker and is now ~a few weeks out; this engine
> is a larger body of work than that. Savings is therefore **in launch scope**, and
> engineering — not counsel — now sets the date.
>
> **Still submission-gating, not build-gating:** Q26(c) disclosure language arrives with the
> privacy policy + ToS. Counsel will also review nuances in depth, so **reversibility is a
> design requirement**: anything they might revise stays server-supplied and versioned (the
> attestation copy already is, §5.3). Detail:
> [`DECISION-2026-08-07-counsel-clearance.md`](DECISION-2026-08-07-counsel-clearance.md).
>
> The telemetry shipped for P4 (`settled`/`owed` by method) still runs and still informs the
> kill criterion in §9.1 — measurement was always worth having; it is no longer a gate.

## Founder rulings at the premise gate (2026-08-06)

| Premise | Ruling |
|---|---|
| **P1** — better product, or rationalization? | **Reframed honestly.** The true statement: *we chose the option enforceable at our stage; it carries a real salience benefit and a real deterrence cost, and we buy the deterrence back with a tooth.* The "silent auto-debit was the weaker product" framing is retired — it arrived the same day as the vendor's price quote and was then declared out of scope for review. |
| **P2** — does V1 have teeth? | **Yes, one.** An unsettled obligation blocks starting a NEW session. Uses existing settlement machinery. **Supersedes designer-brief §101** ("display plus presence, no gate"). |
| **P3** — the recall mechanic | **Keep the act, drop the secrecy.** Screen ③ shows the amount as a quiet reference line and still requires typing it. **Supersedes designer-brief §5③ and §7.** |
| **P4** — build now or after data? | ~~After.~~ **SUPERSEDED 2026-08-07** by counsel clearance — see the box above. Telemetry still runs and still feeds §9.1's kill criterion. |

---

## 1. What we are building, in one paragraph

The member breaks a Future-path session. Tithe shows the amount and their own two linked
accounts, and unlocks nothing. The member leaves, moves their own money at their own bank,
comes back, types the amount, and slides. Apps unlock on that attestation. Tithe then
verifies the real movement against read-only Plaid transaction data inside a bounded
window and resolves the obligation. An unsettled obligation blocks the next session.
Tithe never initiates, holds, routes, or instructs. It witnesses.

**The engineering problem is not the rail. There is no rail.** It is (a) matching a real
bank transfer to an expected one with enough confidence to be fair *in both directions*,
and (b) never punishing a member for our own uncertainty.

**P2 raises the stakes on both.** Once unsettled blocks a session, a false-settle lets
someone off and a false-unsettle locks a paying member out of the product. Under
display-only standing these were bookkeeping errors; now they are the feature.

---

## 2. What Transactions approval changes

| | Balance-delta | Transactions (approved) |
|---|---|---|
| Signal | destination balance rose ~$X in window | actual debit and credit lines with dates and amounts |
| Confuses with | any deposit — paycheck, refund, transfer | little, when we match the pair *and* exclude recurrence |
| Latency | next balance refresh | webhook-driven, forceable via Refresh |
| Same-institution internals | often nets to zero in one balance view | visible as two posted lines |

**Refresh Transactions collapses latency.** `attestTransfer` fires `/transactions/refresh`
on both Items and the webhook typically lands in seconds-to-minutes, so a resolution can
arrive while the member is still on the unlock screen. See §6 for how that lands without
becoming a celebration, and §5 for the rate-limit ceiling.

**Both, ranked.** Transactions is primary evidence; balance-delta is the fallback when an
Item lacks Transactions consent or a refresh fails. Transactions alone leaves us blind
whenever Plaid degrades; balance-delta alone throws away the approval.

---

## 3. Data model

### The normalized candidate — one type, one place *(closes D8)*

Every Plaid transaction is normalized **once**, on read, before any comparison:

```
Candidate {
  txnId              string     the POSTED id (never a pending id — see §4)
  pendingTxnId       string?    Plaid's pending_transaction_id, when supplied
  accountId          string
  signedCents        int        NORMALIZED: inflow POSITIVE, outflow NEGATIVE.
                                Plaid reports depository outflow as positive, so this
                                inverts its sign. Every comparison uses this field.
  effectiveDate      LocalDate  account-local calendar date (Plaid `date`)
  effectiveInstant   Instant?   only when the institution supplies `datetime`
  isPending          bool
  recurrenceKey      string     hash(accountId, absCents, cadenceBucket) — no description
}
```

Rules that follow from the type:
- **Integer cents everywhere.** No floats touch money.
- **`TOLERANCE_CENTS = 0` with expected-as-floor.** A candidate qualifies when
  `signedCents >= amountExpectedCents`. Under-transferring never settles; over-transferring
  is handled by allocation (§4). A symmetric band would let a $10-floor member settle with
  $9 and would scale the gaming surface with the amount.
- **Account-local dates.** Timezone comes from the institution, stored on the obligation at
  registration, defaulting to `America/New_York`. All date math happens in that zone.
- **`authorized_date` preferred when present**, else `date`, recorded per candidate so the
  choice is auditable.
- **Never persisted:** `name`, `merchant_name`, `category`, `personal_finance_category`,
  `counterparties`, or any transaction we did not claim. `recurrenceKey` is a hash, not a
  description. Asserted by test, not by memory (§8).

### `expectedTransfers/{uid}_{consequenceRecordId}` — server-owned

Deterministic doc id, created with `create()`, so a double-register is a no-op rather than
two obligations against one transfer *(closes D12)*.

```
userId                  string     auth uid
consequenceRecordId     string     THE bridge to the member's local ledger (D11)
status                  enum       registered | attested | settled | mismatch
                                   | unverifiable | unsettled | unsettled_final
                                   | abandoned
amountExpectedCents     int        server-written only; never from the client (D1)
amountAttestedCents     int?       what the member actually typed — may exceed expected (D16)
sourceItemId/AccountId  string
destItemId/AccountId    string
itemIds                 [string]   [source, dest] — array-contains index (D12)
accountTimezone         string
baselineDestCents       int        balance snapshot at registration
recurrenceFingerprints  [string]   recurring-credit keys on dest, captured BEFORE the
                                   obligation existed (D3) — hashes only
breakAt                 timestamp  the ordering floor: no candidate may predate it (D2)
registeredAt            timestamp
attestedAt              timestamp?
windowEndsAt            timestamp
graceEndsAt             timestamp  windowEndsAt + 14d; unsettled stays reworkable (D6)
matchedDebitTxnId       string?
matchedCreditTxnId      string?
evidenceGrade           enum?      pair | credit_only | balance_delta
itemHealthUnhealthy     bool       set if EITHER item was unhealthy anytime in window (D10)
lastCheckedAt           timestamp?
checkAttempts           int
resolvedAt              timestamp?
```

`reversalTxnIds` is **deleted** from the model. Collecting reversal evidence and
deliberately ignoring it was the worst of both worlds under our own minimization rule; see
§5 for the posture chosen instead.

### `transactionClaims/{plaidTransactionId}` — the double-claim guard

`{ transferIds: [...], userId, allocatedCents, claimedAt }`. A list, not a single id, so one
$80 credit can legitimately settle two $40 obligations *(D7)*. Created **inside** the settle
transaction. `allow read, write: if false` — the client has no reason to read it, and
readable claims would leak obligation existence across tenants *(D12)*.

### `processedWebhooks/{itemId}_{webhookCode}_{iat}` — delivery dedupe

Follows the existing `applyCommunityAggregateOnce` pattern. Plaid delivery is at-least-once
and `plaidWebhook` has no dedupe today *(D9)*.

### Rules posture *(corrects D12)*

The draft claimed these follow the `transfers` pattern. They don't: `transfers` is a
**subcollection**, enforced by path. Top-level collections need
`resource.data.userId == request.auth.uid`, which behaves differently for `list` — the
client query must itself be constrained or every list fails. Concretely: `expectedTransfers`
is owner-read / write-denied; `transactionClaims` and `processedWebhooks` are fully denied.

Also required: `titheAmount` and `titheMethod` join the server-managed blocklist at
`firestore.rules:26-36`. Without that, the owner-write rule lets a member set
`titheAmount: 0.01` *(D1)*.

---

## 4. The verification pipeline

```
  BREAK (Future path)
        │
        ▼
  registerExpectedTransfer
    ├─ read amount from the SERVER field only; refuse if absent        (D1)
    ├─ snapshot dest balance
    ├─ pull 90d dest history → store recurrence FINGERPRINTS           (D3)
    ├─ record breakAt as the ordering floor                            (D2)
    ├─ refuse if either Item lacks Transactions consent → unverifiable (D5)
    └─ create() on a deterministic id                                  (D12)
        │
        ▼
  member does the errand ── the backgrounding clock governs UI only, never evidence
        │
        ├── never returns → session resumes/expires → status = abandoned
        │                   (invisible to the member, never standing)  (D14)
        ▼
  attestTransfer ── record amountAttestedCents, status=attested, APPS UNLOCK
        │           └─► /transactions/refresh on both items (best-effort, rate-limited)
        ▼
  ┌──────────── evidence arrives ────────────┐
  │                                           │
  TRANSACTIONS webhook              scheduled sweep (30 min)
  (TRIGGER ONLY — never the source)  over open windows + grace
  │                                           │
  └──────────► runMatcher(uid) ◄──────────────┘
               reads via /transactions/get over an EXPLICIT window     (D4)
               matches across ALL open obligations at once             (D7)
```

### The matcher, as an algorithm *(closes D2, D3, D4, D7, D8)*

```
runMatcher(uid):
  open ← expectedTransfers where userId=uid
                            and status in [attested, mismatch, unsettled]
                            and now <= graceEndsAt
  if open is empty: return

  # STATELESS read. /transactions/get with an explicit window, NOT /transactions/sync:
  # sync's cursor is one-shot, and the webhook and the sweep share it, so whichever ran
  # first would consume the batch and the other would see an empty page and conclude
  # "no candidate". get() is re-readable, which is what a re-runnable matcher needs. (D4)
  window ← [min(open.breakAt) - 2h , max(open.windowEndsAt) + 1d]
  raw    ← plaid.transactionsGet(items(open), window)
  cands  ← raw.map(normalize)          # §3 Candidate — cents, local dates, signed

  for each obligation o in open:
    credits ← cands.filter(c →
        c.accountId == o.destAccountId
    and c.signedCents > 0                          # inflow, post-normalization
    and after(c, o.breakAt)                        # ORDERING: never pre-break     (D2)
    and c.recurrenceKey ∉ o.recurrenceFingerprints # NOT their standing auto-save  (D3)
    and not claimed(c.txnId)
    and not c.isPending )                          # claim posted ids only

  # ALLOCATION over the whole open set, not one obligation at a time.        (D7)
  # A member who owes 40+40 and sensibly sends ONE 80 must settle both; the draft
  # looked for 40, found 80, matched neither, and failed them for behaving better
  # than the model.
  for each credit c in credits (desc by cents):
    subset ← smallest set of open obligations whose summed amountExpectedCents
             equals c.signedCents exactly           # open set capped at 4; brute force
    if subset exists:
        settle(subset, c, grade = pairedDebitExists(c) ? pair : credit_only)
        continue

  # Fallbacks, per obligation, in confidence order:
  #  balance_delta — dest balance rose >= expected since baseline, and no transaction
  #                  evidence is available (missing consent or refresh failure)
  #  mismatch      — a post-break, non-recurring credit landed BELOW expected, or a
  #                  recurrence-keyed credit coincides with the break window. Never
  #                  auto-settled, never auto-punished: the member reconciles.       (D6)
  #  pending held  — an identified pending candidate matches: EXTEND the window rather
  #                  than lapsing. The evidence exists; only the posting is late.     (D6)
  #  unverifiable  — itemHealthUnhealthy at any point in window, or consent missing.
  #                  Never unsettled.                                                (D10)
  #  unsettled     — window lapsed, nothing found. NON-terminal until graceEndsAt;
  #                  a day-4 transfer still settles. Then unsettled_final.           (D6)
```

**Pending → posted.** Plaid reissues the id when a pending transaction posts and supplies
`pending_transaction_id`. We claim the **posted** id only; claiming a pending id strands the
claim when the id changes. Institutions supplying no `pending_transaction_id` are matched on
`(accountId, cents, date)` and covered by test.

**Recurrence fingerprints are the load-bearing fix.** They are captured at registration —
*before* the obligation exists — so they cannot be gamed after the fact. Without this, a
member with a standing $40/week checking→savings transfer and a $40 tithe settles every
obligation at `pair`, the highest confidence grade, while doing nothing. That is the modal
behavior of a savings-motivated member, which is exactly the Future-path cohort.

### The settle transaction, written out *(closes D9)*

```
# OUTSIDE the transaction: all Plaid HTTP. Firestore transactions retry and re-run
# their callback; an HTTP call inside would re-fire.
candidate ← (already fetched above)

runTransaction:
    for each o in subset:
        fresh ← get(o.ref)
        if fresh.status is terminal: ABORT      # never regress a resolved obligation
    create(transactionClaims/{candidate.txnId}, {transferIds: subset.ids, ...})
                                                # create(), not set() — the loser fails
    for each o in subset: update(o, status=settled, evidenceGrade, resolvedAt)
commit

on claim-create failure (another run won the race):
    re-run candidate search EXCLUDING the now-claimed id
    if nothing else matches: leave the obligation OPEN — never fall through to unsettled
```

**Kill-switch nuance.** `isSavingsEnabled` gates `registerExpectedTransfer` and
`attestTransfer`. It must **not** gate `runMatcher`: it fails closed on read error, and a
Firestore blip during a sweep must never convert open obligations into `unverifiable`.

### Item health, with history *(closes D10)*

`unverifiable` asks "was *this Item* unhealthy at any point in the window," which today's
data cannot answer: health is a single per-user `plaidNeedsRelink` plus a *singular*
`plaidRelinkItemId`, and `LOGIN_REPAIRED` on any item clears it globally — so with two
Items, a recovering item B silently clears the flag for a still-broken item A. There is also
no history, so an Item that broke and recovered mid-window looks healthy and the member gets
`unsettled` instead of `unverifiable`.

Required: `users/{uid}/plaidItems/{itemId}.health = { state, since, lastErrorCode }` plus
`lastUnhealthyAt`. The matcher stamps `itemHealthUnhealthy` on the obligation as soon as
either Item reports unhealthy, so the verdict survives a later recovery. `plaidNeedsRelink`
stays on the user doc as a derived OR for the iOS banner.

### Transactions consent migration — a real phase *(closes D5)*

`createLinkToken` requests `products: ["auth"]`, so **no currently-linked Item is entitled to
Transactions.** New links get it; existing members need update-mode Link. And
`createRelinkToken` passes no `products` and picks `newestPlaidItem` across all items with no
purpose filter, so it re-links an arbitrary one of the member's two Items.

Required: `products: ["auth","transactions"]` on new link tokens; a per-item
`hasTransactionsConsent` flag; `createRelinkToken` taking a `purpose` and requesting
transactions; and a matcher precondition that an Item without the flag yields `unverifiable`,
never `unsettled`. Confirm with Plaid whether our Data Transparency posture requires a fresh
consent screen rather than a silent product add — that answer changes UX, not just code.

---

## 5. Compliance

### The posture
Tithe never initiates, transmits, custodies, or instructs. The member moves their own money
with their own credentials; Tithe reads consented data afterward. **Counsel CLEARED this to build (2026-08-07)** — full clearance, no immediate concerns on
(a) money transmission, (b) consumer protection incl. the session gate, or (d) the
verification asymmetry. Standing instruction: personal information protection at the
forefront, which §5's minimisation rules implement and §8's compliance test proves.
**Still open:** Q26(c) disclosure language arrives with the privacy policy + ToS in ~a few
weeks, and those remain SUBMISSION gates. Counsel will also review nuances in depth, so
anything they might revise must stay cheap to change — see
[`DECISION-2026-08-07-counsel-clearance.md`](DECISION-2026-08-07-counsel-clearance.md).

### What that requires the code to do
1. **No origination surface may exist.** With Dwolla deleted there is no transfer-initiating
   call in the codebase, and this plan adds none. Asserted by a source-scan test (§8).
2. **Amounts are server-authoritative — and this now requires work.** The draft asserted this
   and was wrong: `titheAmount` is never written to Firestore; it lives only in the App Group,
   clamped client-side. Required: `titheAmount`/`titheMethod` on the rules blocklist, a
   `setTitheAmount` callable that clamps server-side against the same floor/cap policy, and
   `registerExpectedTransfer` reading only that server field and refusing to register if it is
   absent *(D1)*.
3. **Attestation is a consent record** — `self_transfer_attestation` on `recordConsent`. The
   attestation copy lives **server-side** with a version id; `recordConsent` currently takes
   `text` from the client, which would make "the exact text shown" member-controlled *(D12)*.

### Data minimization — a hard requirement
Transactions approval widens what we *can* see, so the posture must narrow what we keep.
**We store claimed transaction IDs, matched amounts, and recurrence hashes. We never persist
descriptions, merchant names, categories, counterparties, or any transaction we did not
claim.** The matcher reads the feed and discards the rest.

This is the whole reason self-transfer beat auto-ACH on privacy — it eliminated SSN and KYC
collection. Replacing that with a warehouse of the member's spending history would trade one
exposure for a worse one. Enforced by test (§8), not by intent.

Gated on activation: privacy policy updated for window-bounded transaction access
(counsel-routed); App Store data declarations updated; retention rule — claimed IDs live as
long as the ledger entry.

**Deletion.** `deleteAccount` purges only its listed subcollections, so top-level
`expectedTransfers`/`transactionClaims` would survive account deletion holding `userId` and
Plaid transaction IDs forever — the same orphan bug already fixed once for `transferLookup`.
Both must be added to the purge *(D12)*.

### Reversals — posture chosen, not deferred
A member could move the money and move it back the same evening. **A settle is provisional
until `graceEndsAt`; a detected reversal of the claimed amount flips it to `mismatch`.** This
matches the existing rail's un-settlement semantics, which already go to real trouble to
un-settle when money didn't stay moved. The alternative — collect `reversalTxnIds` and ignore
them — was worse than either enforcing or not looking.

### Fairness invariants
Every ambiguous outcome resolves in the member's favor: `unverifiable` never touches standing;
`mismatch` is never auto-punished; `unsettled` stays reworkable through grace; `abandoned` is
invisible. **Under P2 these are load-bearing** — they are what stops the session gate from
locking out a member whose bank was merely slow.

### Rate limits
`/transactions/refresh` is rate-limited per Item. Required: exponential backoff, a documented
per-Item daily ceiling, and a hard rule that copy never promises speed — the slow path must be
indistinguishable from the fast one. Plus a per-user daily ceiling on
`registerExpectedTransfer` via the existing `users/{uid}/counters` collection, which was built
for exactly this *(D12)*.

---

## 6. iOS work

### The four screens *(design defects closed inline)*
- **① Pause** — now names the amount in body copy, at body weight. The member must not commit
  before knowing the price *(D13)*.
- **② Instruction** — amount leads, route beneath, Open Bank and Copy details as equal
  courtesies. **Adds a "Stay in the session" control** in the same position and weight as ①'s
  "Stay Focused," so the honest exit is continuous across both screens. Backing out registers
  no obligation *(D13)*. The return line states the contract: *"Return here and tell us the
  amount"* — a memory test you aren't told about is a gotcha. Route stacks vertically into
  From/To above a Dynamic Type threshold rather than wrapping an arrow-joined line into
  nonsense; the button label truncates the institution, never the verb.
- **③ Attestation** — per **P3**, the amount is shown as a quiet reference line and the member
  still types it. No autofill, no prefill, no remembered value; terminal slide unchanged. The
  teeth line moves **above** the slider — the clause defining what the member agrees to must
  precede the control they agree with, and it is the `recordConsent` payload. Accepts any entry
  **≥ expected** and records it truthfully; only a short entry blocks *(D16)*.
- **④ Unlocked** — carries one flat factual line about accumulation: *"That's $340 you've moved
  to [account] this year."* Stated, never celebrated: no progress bar, no color, no icon, no
  haptic. This is the one fact that reframes the flow from fine to deposit, and no screen
  currently says it *(D18)*.

### Fast resolution, handled deliberately
④ is a screen that **dismisses**, never one that **resolves**. If settlement lands while the
member is looking, the status line changes once, in place, to past tense — "Confirmed." No
icon, no green, no haptic, no motion beyond a reduce-motion-honoring cross-fade. Layout must
not shift; the dismiss control must not move; the screen never auto-dismisses. No spinner, no
progress, no copy promising speed — otherwise the *slow* path starts reading as suspicion by
contrast.

### Mechanics
- **Backgrounding clock:** scene-phase driven, 20s server-configurable, state in the App Group
  so it survives app kill. **Cumulative** across the errand, so a member who bounces to Messages
  for a 2FA code isn't penalized. On a **second** return under threshold, ② gains one low-key
  line — *"I already moved it"* — advancing to ③. Silence about a state we have wrong reads as
  broken, and the alternative teaches the member to stare at a home screen for 20 seconds, which
  is the spoof we already concede we cannot prevent *(D17)*.
- **Re-entry:** an open errand renders as ② on any launch, with the return line as the only
  status. Never drop a cold-launching member onto ③ *(D14)*.
- **Shield-during-errand** (Decision #26): setup-time bank-app picker mints the token we subtract
  while an errand is open, web fallback for skippers. **Hard 30-minute ceiling that re-shields
  regardless** — a permanently unshielded app is the one thing a screen-time product cannot get
  wrong *(D14)*.
- **Accessibility, restored from `FUTURE-PATH-SELF-TRANSFER.md` §P2 and dropped by brief v2**
  *(D15)*: the ③ slide track is a real accessibility element with `.isButton` and a named custom
  action ("I moved it") — the existing `SlideToAct` hangs its VoiceOver action on an *adjacent*
  button, a pattern that does not transfer to a screen with no adjacent control. Plus a non-drag
  commit (press-and-hold ~1s) for Switch Control, Voice Control, and tremor, carrying over the
  existing velocity-flick forgiveness. Reduce-motion throughout.
- **Ledger bridge** *(D11)*: `consequenceRecordId` on the obligation is the join key — today the
  two ledgers share no identifier, and the `sessionId` you'd bridge on is a fresh random UUID
  (`hasTriggeredForSession = UUID()`), not a session id. `ConsequenceOutcome` gains the new
  states with **tolerant decoding** (unrecognized rawValues map to `.owed`), because it is
  `Codable` off a persisted blob and a decode failure trips the write-refusal guard and freezes
  the member's ledger.
- **`mismatch` reconciliation surface** *(D6)*: shows both figures, one action to accept the real
  amount, one to dispute. A state with no exit is a support-ticket generator.
- **`unverifiable` surface**: reads as Tithe's problem in Tithe's voice, offers relink as the only
  action. If an Item is already unhealthy at registration, ④ says "we'll add it to your ledger,"
  not "we'll confirm it landed" — do not promise what we know we cannot do.
- **P2 session gate:** an `unsettled_final` obligation blocks starting a new session, with a clear
  path to settle. Uses existing settlement machinery.
- **Multiple obligations** *(D8-design)*: obligations **add rather than stack** — breaking with one
  open increases the existing obligation. Keeps ③ unambiguous and makes "$240" a single legible
  number instead of six rows.
- **Screen9B rework:** the ACH debit authorization is wrong copy for a debit Tithe never makes.
  Screen9A KYC stays deleted.

---

## 7. Sequencing

| Phase | Contents | Gate |
|---|---|---|
| **0** | ✅ **DONE** — outcome telemetry shipped | — |
| **0.5** | **30 days of charity settled/owed data after launch** | **P4 — blocks everything below** |
| **A** | `setTitheAmount` + rules blocklist; Transactions consent migration (link products, per-item flag, purposeful relink); per-item health with history | D1/D5/D10 are prerequisites, not features |
| **B** | Collections + rules + indexes; `registerExpectedTransfer`; `attestTransfer`; the matcher per §4; `/transactions/get` reads; webhook trigger + dedupe marker; sweep; `getVerificationStatus`; deleteAccount purge | The §8 test suite |
| **C** | Refresh wiring + backoff + latency measurement | B green |
| **D** | iOS: four screens, four states, reconciliation, relink, accessibility, session gate, ledger bridge | B+C green, designer feedback on the superseded sections |
| **E** | Privacy policy + App Store declarations; counsel Q26 | **Blocks activation, not build** |
| **F** | Sandbox e2e → Plaid production cutover → kill-switch flip | All above |

**The member-facing state model must be closed with design in the room before B merges.** D14,
D16, and D7 all change `expectedTransfers`, and iOS is sequenced after the backend — so each
would otherwise land as rework on shipped code.

---

## 8. Tests — the deliverable of Phase B, not a gate on it

The backend has 18 tests across 2 suites. This becomes the largest suite in the repo; budget
60–80 tests, table-driven over synthetic Plaid fixtures.

**Matcher correctness.** Exact match settles · under-expected rejects · over-expected allocates ·
**a recurring $40 weekly credit does NOT settle — write this test first** · pre-break credit does
not settle · pending-only at window end does not lapse · pending→posted claims the posted id ·
pending→posted with no `pending_transaction_id` · same-institution single-line internal ·
balance-delta where both accounts are at one institution and the delta nets to zero · inbound
third-party deposit matching the amount (decide, then test the decision).

**Allocation.** One $80 credit settles two $40 obligations · one $40 credit against two $40
obligations settles exactly one and leaves the other OPEN (not unsettled) · $20+$20 against one
$40 obligation.

**Boundaries.** Transaction dated exactly `windowEndsAt` · member in HST/AKST transferring after
6pm local · `date` vs `authorized_date` divergence · DST transition inside the window · sign
convention on depository and brokerage destinations.

**Concurrency.** Webhook and sweep simultaneously → one settle, one no-op · duplicate webhook
delivery → no double claim · matcher against a settled doc is a no-op · matcher against
`unsettled` inside grace CAN settle · against `unsettled_final` cannot.

**Fairness.** Unhealthy item anytime in window → `unverifiable`, and assert it never returns
`unsettled` for that input · unhealthy then repaired mid-window → still `unverifiable` · Item
without Transactions consent → `unverifiable` · day-4 transfer inside grace settles.

**Compliance invariants — assert, don't remember.** A source scan asserting no
`transferCreate`/`transfers/create`/origination call exists anywhere in `functions/` · a test that
persisted matcher output contains no `name`, `merchant_name`, `category`,
`personal_finance_category`, or `counterparties` key, run against a fixture where those fields ARE
populated so it fails if someone widens the write.

**Security.** Client-supplied amount is ignored · double register yields one doc · user A
referencing user B's item fails · `attestTransfer` on another user's obligation fails · emulator
rules tests proving client writes to all three new collections are denied.

---

## 9. Risks that survive the fixes

1. **Follow-through is the product risk, not a bug.** Auto-ACH enforced 100%; this enforces when
   someone chooses to. P2's tooth is the mitigation and P4's telemetry is the measurement.
   **Commit the kill criterion in writing before building:** if verified completion is under 60%
   at 30 days, Future is retired or converted to a charged backstop.
2. **The clock is spoofable** — leave for 20s, do nothing. Known and accepted: the design *prices*
   the errand, it does not prove it; Plaid is the real check. Nobody should expect otherwise.
3. **Recurrence fingerprints could over-exclude.** A member whose auto-save happens to match their
   tithe amount may see their genuine errand excluded and land in `mismatch`. Fair direction (never
   auto-punished), but it will generate reconciliation traffic. Measure it.
4. **Same-institution internals** remain the weakest evidence case even with Transactions.
5. **A card-to-cause backstop** would restore near-100% compliance and was raised as the
   highest-leverage alternative to P2's session gate. Not chosen; revisit if completion comes in
   low. Needs a card on file, setup consent, counsel, and an Apple review read.
6. **Retention could quietly widen** as the matcher evolves. The §8 minimization test is the guard.

---

## 10. Defect register — all 18 closed

| # | Defect | Resolution |
|---|---|---|
| D1 | "Server-authoritative amounts" false — `titheAmount` never in Firestore, and rules would let a member write `0.01` | §5.2 + §3 rules: blocklist, `setTitheAmount` callable, register refuses without the server field. **Phase A prerequisite** |
| D2 | Window admitted pre-break credits (`registeredAt − 1d`) | `breakAt` ordering floor; `after(c, o.breakAt)` in the matcher |
| D3 | **Recurring auto-save false-settled at the HIGHEST grade** | `recurrenceFingerprints` captured at registration, before the obligation exists; excluded in the credit filter |
| D4 | `/transactions/sync` cursor is one-shot and shared by webhook + sweep | `/transactions/get` over an explicit window; webhook demoted to trigger only |
| D5 | No existing Item has Transactions consent; relink picks an arbitrary item | Migration promoted to Phase A: link products, per-item flag, purposeful relink, `unverifiable` precondition |
| D6 | `unsettled`/`mismatch` terminal with no exit | `graceEndsAt` (+14d) keeps unsettled reworkable → `unsettled_final`; identified-pending extends the window; reconciliation surface in §6 |
| D7 | No aggregate allocation — one $80 for two $40s failed both | Subset-sum allocation across the whole open set; `transactionClaims.transferIds` is a list |
| D8 | Units, dates, signs, tolerance unspecified | §3 `Candidate` type: integer cents, normalized sign, account-local dates, `TOLERANCE_CENTS = 0` expected-as-floor |
| D9 | Idempotency asserted, not designed | Settle transaction written out; `processedWebhooks` marker; claim-loser leaves the obligation open |
| D10 | `unverifiable` uncomputable — per-user flag, global clear, no history | Per-item health with `lastUnhealthyAt`; `itemHealthUnhealthy` stamped on the obligation |
| D11 | Ledger and server share no id; `sessionId` is a random UUID; outcome enum can't express new states | `consequenceRecordId` as the join key; tolerant `Codable` decoding |
| D12 | Deletion orphans, wrong rules pattern, missing indexes, register abuse, client-supplied consent text | Purge added; owner-read rules for top-level; `itemIds` array-contains; deterministic id + counters ceiling; server-side attestation copy |
| D13 | Screen ② had no exit; price appeared after the commit | Amount on ①; "Stay in the session" on ② |
| D14 | Never-returns member accrued a debt and kept an unshielded bank app | `abandoned` status (invisible, no standing); hard 30-min shield-exemption ceiling; ② as the re-entry state |
| D15 | No non-gesture commit path — a regression from §P2 | Real accessibility element + named custom action + press-and-hold alternative |
| D16 | `amountAttested` could never differ from expected — a passphrase, not an attestation | Accept ≥ expected, record truthfully; only short entries block (with P3 showing the amount) |
| D17 | Compliant fast-returner told they did nothing | Cumulative clock; second sub-threshold return offers "I already moved it" |
| D18 | The flow never stated that the consequence makes the member richer | One flat accumulation line on ④, stated not celebrated |
