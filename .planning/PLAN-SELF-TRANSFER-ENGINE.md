<!-- /autoplan restore point: n/a — plan authored fresh 2026-08-06 -->
# Verified Self-Transfer — engineering plan

**Status:** draft for review (`/autoplan`, 2026-08-06)
**Product basis, ratified, not re-litigated here:** `.planning/FUTURE-PATH-SELF-TRANSFER.md`
(Decisions #23–#27, flow v2) and `.planning/SELF-TRANSFER-DESIGNER-BRIEF.md` v2.
**Changed today:** Dwolla deleted (`7c93a00`). **Plaid Transactions APPROVED**, plus
optional **Refresh Transactions** — both are new since the brief was written.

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
