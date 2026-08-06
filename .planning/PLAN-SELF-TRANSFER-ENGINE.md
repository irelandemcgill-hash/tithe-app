<!-- /autoplan restore point: n/a — plan authored fresh 2026-08-06 -->
# Verified Self-Transfer — engineering plan

**Status:** REVIEWED and REVISED (`/autoplan`, 2026-08-06). Four premises ruled by the
founder at the premise gate; three independent review voices (CEO / eng / design) ran
against the first draft. Codex unavailable on this machine, so review was single-model —
noted, not hidden.

> ## ⚠️ SEQUENCING RULING — do not start Phase A
>
> **P4: telemetry now, build after the data.** `ConsequenceTelemetry` shipped
> outcome-by-method recording today (`settled` / `owed`). The charity path already runs
> the same experiment this feature depends on — member leaves the app, moves real money,
> comes back — under *easier* conditions (card checkout, no bank auth). Watch that
> settled/owed ratio for 30 days after launch. **Build the version that data justifies,
> not this one.** Everything below is the design of record for when that gate opens.

## Founder rulings at the premise gate (2026-08-06)

| Premise | Ruling |
|---|---|
| **P1** — is self-transfer better product, or rationalization? | **Reframed honestly.** Not "the silent debit was weaker product." The true statement: *we chose the option enforceable at our stage; it carries a real salience benefit and a real deterrence cost, and we buy the deterrence back with a tooth.* The "better product" framing is retired — it arrived the same day as the vendor's price quote and was then declared out of scope for review, which is the signature of a rationalization. |
| **P2** — does V1 have teeth? | **Yes, one.** An unsettled obligation blocks starting a NEW session. Zero new infrastructure; uses existing settlement machinery. **This supersedes designer-brief §101's "display plus presence, no gate"** — Daniel must be told, it changes the standing surfaces' job. |
| **P3** — the recall mechanic | **Keep the act, drop the secrecy.** Screen ③ shows the amount as a quiet reference line and still requires the member to type it. No autofill, no prefill, terminal slide unchanged. The secret was never secret: 19 possible values ($10–$100 in $5 steps), revealed on the second attempt, and "Copy transfer details" puts it on the clipboard. **Supersedes designer-brief §5③ and §7.** |
| **P4** — build now or after data? | **After.** See the ruling box above. |

---

## 1. What we are building, in one paragraph

The member breaks a Future-path session. Tithe shows the amount and their own two
linked accounts, and unlocks nothing. The member leaves, moves their own money at
their own bank, comes back, states the amount from memory, and slides. Apps unlock on
that attestation. Tithe then verifies the real movement against read-only Plaid
transaction data inside a bounded window, and resolves the obligation to one of four
states. Tithe never initiates, holds, routes, or instructs. It witnesses.

**The engineering problem is not the rail. There is no rail.** It is (a) matching a
real bank transfer to an expected one with high enough confidence to be fair in both
directions, and (b) never punishing a member for our own uncertainty.

---

## 2. What Transactions approval changes

The brief assumed balance-delta verification with Transactions as a maybe. Both are
now available, and they are not equivalent:

| | Balance-delta | Transactions (approved) |
|---|---|---|
| Signal | destination balance rose by ~$X in the window | an actual debit line and credit line with descriptions, dates, amounts |
| Confuses with | any deposit — paycheck, refund, another transfer | very little; we match the pair |
| Latency | next balance refresh | webhook-driven, and forceable via Refresh |
| Same-institution internal transfers | often invisible (net zero if both accounts are in one balance view) | visible as two posted lines |

**Refresh Transactions is the seamlessness unlock.** Without it, verification waits
for Plaid's scheduled pull (typically a few times daily). With it, `attestTransfer`
fires `/transactions/refresh` on both Items and the webhook usually arrives in
seconds-to-minutes. The member can plausibly see "confirmed" before they put the phone
down. **Design consequence:** the "Unlocked" screen should be built to accommodate a
resolution arriving while the member is still looking at it, without turning it into a
celebration (brand law: the app notices, it never congratulates).

**Recommendation: use both, ranked.** Transactions is the primary evidence. Balance-delta
becomes a corroborating signal and the fallback when an Item's Transactions consent is
missing or a refresh fails. Building only Transactions leaves us blind whenever Plaid
degrades; building only balance-delta throws away the approval we just got.

---

## 3. Data model

### `expectedTransfers/{transferId}` — server-owned, client-write denied

```
userId                  string     auth uid
sessionId               string     the session whose break created this
status                  enum       registered | attested | settled | unsettled
                                   | unverifiable | mismatch
amountExpected          number     dollars, from the member's configured tithe
amountAttested          number?    what the member typed from memory
sourceItemId            string     Plaid item (checking)
sourceAccountId         string     Plaid account
destItemId              string     Plaid item (savings/brokerage)
destAccountId           string
baselineSourceBalance   number     snapshot at registration
baselineDestBalance     number     snapshot at registration
registeredAt            timestamp
attestedAt              timestamp?
windowEndsAt            timestamp  registeredAt + verification window
matchedDebitTxnId       string?    the claimed source-side transaction
matchedCreditTxnId      string?    the claimed destination-side transaction
evidenceGrade           enum?      pair | credit_only | balance_delta
reversalTxnIds          [string]   log-only; never member-facing
lastCheckedAt           timestamp?
checkAttempts           number
resolvedAt              timestamp?
```

### `transactionClaims/{plaidTransactionId}` — the double-claim guard

One document per claimed Plaid transaction, holding `{ transferId, userId, claimedAt }`.
Written in the **same transaction** as the settle. This is what stops two obligations
from both claiming a single $40 credit — the second write fails on `create()` and that
obligation stays open. Without this, a member with two outstanding obligations who
makes one transfer settles both.

### Rules posture

`expectedTransfers` and `transactionClaims` follow the `transfers` collection pattern
already in `firestore.rules`: **client read of own docs, client write denied entirely.**
Every mutation is server-side.

---

## 4. The verification pipeline

```
  BREAK (Future path)
        │
        ▼
  registerExpectedTransfer  ── snapshot balances, set window, status=registered
        │                      (server-side amount; client never supplies it)
        ▼
  member does the errand ── backgrounding clock governs the UI, not this pipeline
        │
        ▼
  attestTransfer ── record amountAttested, status=attested, APPS UNLOCK
        │           └─► POST /transactions/refresh on BOTH items (best-effort)
        ▼
  ┌─────────────── evidence arrives ───────────────┐
  │                                                 │
  Plaid TRANSACTIONS webhook            scheduled sweep (backstop)
  (SYNC_UPDATES_AVAILABLE)              every 30 min over open windows
  │                                                 │
  └────────────────► runMatcher(transferId) ◄───────┘
                            │
        ┌───────────────────┼───────────────────┬──────────────────┐
        ▼                   ▼                   ▼                  ▼
     SETTLED            MISMATCH           UNSETTLED         UNVERIFIABLE
  pair or credit     amount landed      window lapsed,    item login_required
  matched, claim     but wrong          no candidate      or refresh failing
  written                                                  → prompt re-link
```

### Matcher algorithm (deterministic, no ML, auditable)

For an open `expectedTransfer`, over transactions in `[registeredAt − 1d, windowEndsAt]`:

1. **Candidate credits** on `destAccountId`: amount within tolerance of `amountExpected`,
   not present in `transactionClaims`.
2. **Candidate debits** on `sourceAccountId`: same amount test, same claim test.
3. **Pair** a debit and credit within 3 calendar days of each other → `evidenceGrade: pair`.
   Highest confidence. Settle.
4. **Credit only** (no matching debit — common for same-institution internals that post
   as one line, or when the source Item lacks Transactions) → `evidenceGrade: credit_only`.
   Settle. *This honors packet decision #2: the money reached their savings, and that IS
   the consequence.*
5. **Balance-delta fallback** when neither side yields transactions but destination
   balance rose by ≥ `amountExpected − tolerance` since baseline → `evidenceGrade:
   balance_delta`. Settle, and record the weaker grade for later analysis.
6. **Amount landed but outside tolerance** → `mismatch`, surfaced for reconciliation,
   never auto-punished.
7. **Window lapsed with no candidate** → `unsettled`.
8. **Item unhealthy at any point in the window** (`ITEM_LOGIN_REQUIRED`, `PENDING_EXPIRATION`,
   repeated refresh failure) → `unverifiable`, never `unsettled`. Different word, different
   treatment, no standing impact.

**Pending → posted.** Plaid reissues a `transaction_id` when a pending transaction posts,
supplying `pending_transaction_id`. The matcher claims on the **posted** id, and when it
matches a pending one it holds the settle until it posts (or the window lapses). Claiming a
pending id would strand the claim when the id changes.

**Idempotency.** `runMatcher` is safe to call any number of times: terminal statuses are
never re-opened by it, and every settle goes through the `transactionClaims` create.

---

## 5. Compliance — the part the founder called critical

### The legal posture we are preserving
Tithe never initiates, transmits, custodies, or instructs. The member moves their own
money between their own accounts using their own banking credentials. Tithe reads
consented data afterward. **Counsel Q26 is in flight and this ships behind a kill switch
until it returns.** Nothing here is legal clearance.

### What that requires the code to actually do
1. **No origination surface may exist.** With Dwolla deleted the codebase now has no
   transfer-initiating call at all, and this plan adds none. That property should be
   asserted by a test, not just remembered.
2. **Amounts are server-authoritative.** `registerExpectedTransfer` reads the member's
   configured tithe from their user document. The client never supplies the amount — a
   client-supplied figure is how you get a $0 obligation or a $10,000 one.
3. **Attestation is a consent record.** A new `recordConsent` type (`self_transfer_attestation`)
   captures the exact text shown, the amount attested, and the timestamp — the same
   auditable pattern already used for ACH authorization, minus the debit.

### Data minimization, which is now a live obligation
Transactions approval widens what we can see, and the privacy posture must narrow what we
keep. **We store transaction IDs and matched amounts. We do not store transaction
descriptions, merchant names, categories, counterparties, or any transaction unrelated to
an open obligation.** The matcher reads the feed and discards everything it did not claim.

**This is a hard requirement, not a preference:** the whole reason self-transfer beat
auto-ACH on privacy is that it eliminated SSN and KYC collection. Replacing that with a
warehouse of the member's spending history would trade one exposure for a worse one.

Gated on this shipping:
- Privacy policy updated for window-bounded transaction access (**counsel-routed**)
- App Store data-collection declarations updated (Transactions changes the answer)
- Retention rule: claimed transaction IDs live as long as the ledger entry; unclaimed
  transaction data is never persisted

### Failure-mode fairness
Every ambiguous outcome resolves in the member's favor: `unverifiable` never touches
standing, `mismatch` is never auto-punished, and V1 standing is display-only with no
session gate. The system's uncertainty is Tithe's problem, never the member's.

---

## 6. iOS work

- **Consequence flow (new):** instruction screen, backgrounding clock, attestation with
  recall entry and reveal-on-miss, unlocked screen. Per designer brief v2 §5.
- **Backgrounding clock:** scene-phase driven, 20s server-configurable threshold. Must
  survive the app being killed during the errand — the clock state belongs in the App
  Group, not in a view.
- **`ConsequenceService.future` rewire:** currently fails honestly with no rail (today's
  interim fix). Becomes `registerExpectedTransfer` → instruction flow → `attestTransfer`.
- **Four states in the ledger** including the `unverifiable` ≠ `unsettled` distinction.
- **`needsRelink` surface**, promoted from dormant flag to a verification-integrity
  requirement: a broken Item silently makes every obligation unverifiable.
- **Shield-during-errand** (Decision #26): setup-time bank-app picker mints a token we
  subtract from the shield set while an errand is open; web fallback for skippers.
- **Screen9B rework:** the ACH debit authorization is wrong copy for a debit Tithe never
  makes. Screen9A KYC stays deleted.

---

## 7. Sequencing

| Phase | Contents | Gate |
|---|---|---|
| **A** | `expectedTransfers` + `transactionClaims` + rules; `registerExpectedTransfer`; `attestTransfer`; matcher; TRANSACTIONS webhook branch; scheduled sweep; `getVerificationStatus`. Deployed dark. | Backend tests incl. matcher edge cases |
| **B** | Refresh Transactions wiring + latency measurement in sandbox | A green |
| **C** | iOS consequence flow, four states, needsRelink, shield-during-errand | A+B green, designer feedback in |
| **D** | Privacy policy + App Store declarations; counsel Q26 answered | **Blocks activation, not build** |
| **E** | Sandbox e2e → production Plaid cutover → kill-switch flip | All above |

Launch posture unchanged: **savings stays dark at launch.** Phase A can proceed in
parallel with the P0 fix work because it ships behind the flag and touches no live path.

---

## 8. Risks I want the review to attack

1. **Matcher false-settle.** A member who did not transfer gets credited by a coincidental
   deposit. Mitigated by pair-matching, but `credit_only` is deliberately permissive.
   Is packet decision #2 still right now that Transactions gives us the pair?
2. **Matcher false-unsettle.** A compliant member is marked unsettled because their bank
   posts slowly or oddly. This is the one that damages trust. Window length is the lever.
3. **Same-institution internals.** The case most likely to produce no usable transaction
   pair. Balance-delta may also net to zero within one institution's view. Needs explicit
   handling, not a footnote.
4. **Double-claim across concurrent obligations.** Guarded by `transactionClaims`, but
   the guard must be inside the settle transaction or it is theatre.
5. **The clock is spoofable** by leaving the app for 20 seconds without doing anything.
   Known and accepted: the design prices the errand, it does not prove it, and Plaid is
   the real check. Worth confirming nobody expects otherwise.
6. **Refresh rate limits.** `/transactions/refresh` is rate-limited per Item. A member
   breaking sessions repeatedly could exhaust it. Need a backoff and a documented ceiling.
7. **Transaction data retention** could quietly widen as the matcher evolves.
8. **Standing with no gate may be too soft** to produce follow-through, which is the whole
   product risk of self-transfer versus auto-ACH. V1.1 decision, but worth naming now.

---

# REVIEW FINDINGS — must be fixed before any of this is built

Three independent voices reviewed the draft above. Every claim below was verified
against the code by hand before it entered this list. **Sections 3–7 above are the
pre-review draft and still contain the defects named here** — they are kept as written
so the corrections are legible, not silently absorbed.

## Defects in my own draft (author's errors, verified)

| # | Defect | Evidence |
|---|---|---|
| **D1** | **§5.2's "amounts are server-authoritative" is false.** `titheAmount` is never written to Firestore — it lives only in the App Group, clamped client-side. Grep for `titheAmount` + `setData`/`collection(` returns nothing. And the obvious fix doesn't restore authority: `firestore.rules:24-36` lets the owner write any non-blocklisted field, and `titheAmount` isn't on the blocklist, so a member could set it to `0.01`. | `OnboardingStore.swift:71-72`, `firestore.rules:24-36` |
| **D2** | **The matcher window admits pre-break credits.** §4 scans `[registeredAt − 1d, windowEndsAt]` and settles on `credit_only`, so yesterday's paycheck or refund settles today's obligation. | `PLAN…md:131` (this file, §4) |
| **D3** | **Recurring transfers false-settle at the HIGHEST confidence grade.** A member with a standing $40/week checking→savings auto-save and a $40 tithe gets a matched debit *and* credit → `evidenceGrade: pair` → settle, having done nothing. `transactionClaims` does not help: it stops one credit settling two obligations, not a *new* recurring credit settling a new obligation every week. This is not an edge case — it is the modal behavior of a savings-motivated member, i.e. exactly who picks the Future path. | §4 steps 1–3 |
| **D4** | **`/transactions/sync` destroys the evidence it delivers.** The cursor is stateful and one-shot; advancing it consumes updates permanently. The webhook path and the 30-min sweep share a per-item cursor, so whichever runs first consumes the batch and the other sees an empty page. §4's "safe to call any number of times" is false under a shared cursor. | Plaid sync semantics |
| **D5** | **No existing Plaid Item has Transactions consent.** Link requests `products: ["auth"]` only, so Transactions applies to NEW links; every already-onboarded member needs update-mode Link. `createRelinkToken` passes no `products` and picks `newestPlaidItem` over all items with no purpose filter, so it re-links an arbitrary one of the member's two Items. The plan has no migration phase. | `backend/functions/index.js:131-132`, `:363-408` |
| **D6** | **`unsettled` and `mismatch` are terminal with no exit.** A member whose bank posts on day 4 is permanently unsettled; a `mismatch` is "surfaced for reconciliation" with no reconciliation function, surface, or member action anywhere in the plan. §5's "every ambiguous outcome resolves in the member's favor" is violated by the mechanism most likely to fire. | §4.7, §4.6 |
| **D7** | **No partial or aggregate allocation.** Member owes $40 + $40 and sensibly sends one $80 transfer: the matcher looks for $40, finds $80, matches neither, and both lapse to `unsettled` — punishing a member for behaving *better* than the model. | §4.1–4.3 |
| **D8** | **Units, dates, signs, and tolerance are all unspecified.** Plaid `date` is a bank-local `YYYY-MM-DD` string with no time; `datetime` is institution-optional. Depository accounts report outflow **positive** and inflow **negative**, so §4's "amount within tolerance" never matches a credit as written. Tolerance is leaned on twice and never given a value. Amounts are modelled as `number` (dollars), inviting float comparison on money. | §3, §4 |
| **D9** | **Idempotency is asserted, not designed.** `plaidWebhook` has no dedupe today and returns 200 on error specifically to stop retries. Plaid HTTP calls cannot live inside a Firestore transaction (transactions retry and re-run the callback). The claim-create loser's behavior is undefined — it must not fall through to `unsettled`. | `index.js:1488-1633`, `:1600`; compare `applyCommunityAggregateOnce` `:483-504` |
| **D10** | **`unverifiable` cannot be computed from the flags that exist.** Item health is a single per-user `plaidNeedsRelink` + singular `plaidRelinkItemId`; `LOGIN_REPAIRED` on *any* item clears it globally, so with two Items a recovering item B silently clears the flag for still-broken item A. There is no history, so an Item that broke and recovered mid-window looks healthy and the member gets `unsettled` instead of `unverifiable` — the exact inversion §5 forbids. | `index.js:1543-1548`, `:1586-1591` |
| **D11** | **The member's ledger and the server doc share no identifier.** The ledger is a UserDefaults JSON blob keyed by a client-minted UUID; `expectedTransfers` has `userId` and `sessionId` and no link to it. Worse, that `sessionId` is not a session id — `hasTriggeredForSession = UUID()` mints a fresh random UUID. Sessions aren't in Firestore at all. Also `ConsequenceOutcome` has four cases and none express `unverifiable`/`mismatch`; it's `Codable` off a persisted blob, so adding cases is a migration that can trip the write-refusal guard and freeze the ledger. | `ConsequenceService.swift:128`, `ConsequenceStore.swift:14,24,40-53`, `ConsequenceRecord.swift:6-15` |
| **D12** | **Deletion, rules, indexes, abuse.** Top-level `expectedTransfers`/`transactionClaims` survive `deleteAccount` (which purges only the listed subcollections), holding `userId` and Plaid transaction ids forever — contradicting §5's retention rule and repeating the orphan bug already fixed once for `transferLookup`. The §3 rules claim is wrong: `transfers` is a *subcollection* enforced by path; a top-level collection needs `resource.data.userId == request.auth.uid`, which behaves differently for `list`. `registerExpectedTransfer` is client-callable with no ceiling and each call costs Plaid fetches. `recordConsent` takes `text` from the client, so §5.3's "captures the exact text shown" is member-controlled. | `index.js:1096-1099`, `firestore.rules:61-64`, `index.js:988,1000` |

## Design-side gaps (all member-facing, all currently undefined)

**D13 — Screen ② has no exit.** The brief says the honest exit "is always present" and that the two paths are "do the transfer or stay in the session," but screen ②'s composition lists only Open Bank, Copy details, and a static line. The price also appears one screen *after* the commit, so the real decision point is the screen with no way back. Reads as a trap, in a paid app that disables the member's phone.

**D14 — The never-returns member is punished for staying honest.** Nothing defines what happens when a member taps Open Bank and never comes back. Today they'd lapse to `unsettled` — standing on the ledger, dashboard, and shield — for choosing to stay in the session. And the errand-window shield exemption has nothing that closes it: a permanently unshielded bank app, which is the one thing a screen-time product cannot get wrong. Needs an `abandoned` status and a hard exemption ceiling (~30 min).

**D15 — No non-gesture commit path, and this is a regression.** `FUTURE-PATH-SELF-TRANSFER.md` §P2 already required an "attestation control (non-gesture a11y path)"; v2 dropped it. The existing `SlideToAct` hangs its VoiceOver action on an *adjacent* button (`AppControls.swift:660,760`) — a pattern that does not transfer to screen ③, which has no adjacent control. Ship it as-is and the only commit action is invisible to VoiceOver, with an 85%-of-track drag required from anyone with a tremor, Switch Control, or Voice Control — while their apps are locked.

**D16 — `amountAttested` can never differ from `amountExpected`.** The brief requires exact match to unlock, so the field is a passphrase, not an attestation, and the `mismatch` state it feeds is unreachable from the member's side. A member whose bank enforced a $25 minimum, or who rounded up, must type a figure they know is false to get their apps back — in a flow whose §5 calls attestation a consent record.

**D17 — The compliant fast-returner is told they did nothing.** Twenty seconds is achievable with a warm bank app and Face ID. That member returns having genuinely done the errand and sees the instruction screen again, unchanged. Silence about a state the app has *right* reads as restraint; silence about a state the app has *wrong* reads as broken — and their only recourse is to leave and stare at a home screen for 20 seconds, which teaches the exact spoof the plan already concedes it cannot prevent.

**D18 — The flow never states the fact that redeems it.** The brief's own §1 says "the consequence makes the member richer," then no screen says so. Every string is compliance framing while the member's savings just went up. One flat line on ④ — the accumulated total, stated not celebrated — reframes the whole arc from fine to deposit, without a word of encouragement.

## What the rulings change

- **P2's tooth** (unsettled blocks a new session) means the matcher's output now *matters*, which raises the bar on D3 and D6: a false-settle now lets someone off, and a false-unsettle now locks someone out of their own product. Both must be fixed before the gate ships, not after.
- **P3's ruling** deletes the recall-secrecy mechanic and with it D16's contradiction — showing the amount makes a truthful attestation possible.
- **P4's ruling** means none of this is built yet, so every defect above is free to fix. That is the point of the sequencing.

## Prerequisites before Phase A can begin

1. Rewrite §4 as pseudocode over a normalized candidate type: integer cents, account-local `LocalDate` + optional `Instant`, a named tolerance constant, an ordering constraint against the break, and recurrence-fingerprint exclusion. Half a day, and it will surface more defects before any code.
2. Resolve D1, D4, D5 in the same pass — each changes what Phase A can even be tested against.
3. Close the member-facing state machine (D13–D18) *with design in the room*. D14, D16, and D7 all change `expectedTransfers`, and §7 sequences iOS after the backend — so each would otherwise land as rework on shipped code.
4. Tell Daniel that P2 supersedes brief §101 and P3 supersedes §5③/§7.
