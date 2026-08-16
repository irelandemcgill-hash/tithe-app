# The Witness — design

**Status:** design, awaiting founder review
**Founder rulings encoded:** ruling H (Tithe witnesses, it never moves) · attestation is available **only where the witness structurally cannot operate**, and is permanently marked (option C)

---

## What this is

The member moves their own money — their checking to their own savings, through their own bank. Tithe verifies it afterward, read-only, through Plaid data the member consented to share.

Founder ruling, verbatim:

> Tithe never initiates a transfer, never transmits funds, never holds funds, and never instructs a financial institution. The app's role is reduced to witnessing that a transfer the user chose to make actually occurred.

Every claim in the product must be written to that shape. Tithe *witnessed* a transfer. It did not make one.

---

## What already exists, verified

| Fact | Detail |
|---|---|
| Link token | `products: ["auth"]`, `required_if_supported_products: ["identity"]` (`index.js:131-132`). **Transactions is not requested.** |
| Accounts linked | **One — the destination.** `LinkedAccount` holds institution, account name, mask, type. The source account is not linked and does not need to be. |
| Webhooks | `ITEM` and `AUTH` only; every other `webhook_type` is explicitly ignored. **`SYNC_UPDATES_AVAILABLE` would be dropped today.** |
| Transfer callables | None. Nothing in `index.js` executes a payment. |
| Obligation teeth | **None.** An unsettled obligation surfaces on Home and in the Ledger. Nothing gates, locks out, or escalates. |

### Locked product decisions this inherits

From `SettlementService`, already in the codebase:

- **Only-fulfill, no self-forgiveness.** There is no dismiss path. The only way to clear an outstanding obligation is for money to actually move.
- **Integrity-bound settlement.** A record is marked settled optimistically and *un-settled* if the movement is later disconfirmed — `settledAt` reverts to nil and the obligation re-surfaces.
- **The charity precedent.** The member leaves for Every.org, acts where Tithe cannot observe, and returns. Exit, timeout and recovery branches all clear the settling state **without** marking the record settled. The obligation stays outstanding until money actually moves.

The witness is the same shape as the charity round trip, with a better return signal.

---

## What Plaid actually provides — researched, not assumed

| Finding | Consequence for this design |
|---|---|
| **`/transactions/refresh` forces an on-demand extraction**, typically <10s, occasionally 30s+ | Removes Plaid's polling latency entirely. Tithe does not wait for the 1–4×/day cycle. |
| **Refresh cannot outrun the bank.** Plaid fetches what the institution has | Bank processing time is untouched. Posting takes "one to five business days," rarely up to fourteen. |
| **Pending transactions ARE returned** by `/transactions/sync`, with a `pending: true` field | The witness does not wait for posting. It can see the credit as soon as the bank records it. **This is what makes the model fast.** |
| **Capital One and USAA provide no pending data** | For those members there is no fast path at all — only the posted transaction, days later. This is the coverage hole the ruling addresses. |
| **Capital One non-depository accounts do not support `/transactions/refresh`** (`PRODUCTS_NOT_SUPPORTED`) | Must be handled as a named state, not an error. |
| **`days_requested`: min 1, default 90, max 730 — but Production elevates anything below 30 to 30** | **The privacy floor is 30 days.** "Ask for as little as possible" bottoms out at a month. Any privacy claim must say 30, not 1. |
| **Sign convention: positive = money OUT, negative = money IN** | A credit into savings arrives as a **negative** amount. Inverting this would witness withdrawals as deposits. Pinned by test. |
| **A pending transaction's name and amount can change before settling** | A witness on a pending transaction is provisional. |
| **`pending_transaction_id` links a posted transaction to its pending original** | Without using it, one transfer looks like two. |
| **Posted date may differ from the date the transaction occurred** | Window matching must key on the pending sighting, not the posted date. |

---

## The two positions this design takes

### 1. Witness the destination side only, at the 30-day floor

A transfer *into* savings is observable as a credit arriving in the account Tithe already has linked. The checking side is unnecessary, so it is not requested.

This matters beyond tidiness. Transactions returns a member's complete financial life — every merchant, category and location. Ingesting that to confirm one $25 credit would contradict the posture this product holds everywhere else, and it lands directly on three open items: the undeclared privacy nutrition label, task #42 (deletion leaves member data standing), and the counsel escalations.

**Server-side, Tithe stores only the match** — the transaction id, amount, date and pending flag of the credit that settled an obligation. Raw transaction history is read, matched, and discarded. It is never persisted, never sent to the client, and never leaves the function.

### 2. Attestation exists only where the witness structurally cannot operate

**Ruling C.** The default path is the witness. Attestation is not a shortcut a member can choose; it becomes available only when Plaid genuinely cannot see the transfer:

- the institution provides no pending data (Capital One, USAA) **and** the transaction has not yet posted
- `/transactions/refresh` is unsupported for the account
- the Item is disconnected or requires re-authentication
- the destination account is not Plaid-linked at all

When attested, the record carries an **unverified mark for its entire life**: visible to the member in their own ledger, and **excluded from the public "given to date" total**. That exclusion closes task #54 — one member's self-report can never inflate a number shown to everyone.

This honours *only-fulfill, no self-forgiveness* in substance: attestation is not a dismiss path, it is a claim in the one circumstance where a claim is all that is obtainable — and the claim is permanently distinguishable from a witnessed fact.

---

## Decomposition — five slices, in dependency order

This is not one plan. Each slice produces something testable on its own.

**Slice 1 — The witness rule.** Pure, no network. The types that describe a candidate credit and a match, and the rule that decides whether a given credit settles a given obligation: amount, sign, account, and time window, with pending/posted reconciliation via `pending_transaction_id`. This is where the correctness risk lives — a false positive credits a member who did not pay; a false negative leaves them owing something they did. Pure functions mean every case is pinnable without Plaid, a simulator, or a bank.

**Slice 2 — Consent and enablement.** The link token gains `transactions` at the 30-day floor; the re-link flow for members who already connected an account; the consent copy; the privacy nutrition label reconciliation. **Founder- and counsel-gated** — this is the slice that changes what Tithe collects, and it forces existing members through Link again.

**Slice 3 — The pipe.** `/transactions/refresh` on demand, `SYNC_UPDATES_AVAILABLE` added to the webhook handler (which drops it today), `/transactions/sync` with cursor persistence and pagination, match-and-discard.

**Slice 4 — Settlement and attestation.** Wire the witness to `ConsequenceRecord`: a verified match settles; the structural-fallback attestation path; the permanent unverified mark; the un-settle path when a pending sighting is later contradicted.

**Slice 5 — Surfaces and stats.** The member-facing states the UI spec already names at §8.9 (attested / verified / pending), their Home and Ledger treatment, and the community-stats gating that excludes unverified amounts.

---

## Slice 1 in detail — the witness rule

### `WitnessCandidate`

A credit observed in the linked destination account, reduced to only what the rule needs:

- `transactionID: String`
- `pendingTransactionID: String?` — set when this is the posted version of a sighting already seen
- `accountID: String`
- `amount: Double` — **Plaid's sign convention preserved as received**; a credit is negative
- `date: Date`
- `isPending: Bool`

### `WitnessMatch`

The result of matching a candidate against an outstanding obligation: the obligation's id, the candidate's `transactionID`, the amount witnessed, and whether the sighting was pending or posted.

### The rule

Given an outstanding obligation (amount, the moment it was incurred) and the candidates observed in the destination account, a candidate matches when **all** hold:

1. **It is money in.** `amount < 0` in Plaid's convention. A debit never settles an obligation.
2. **The magnitude equals the obligation** to the cent.
3. **It falls inside the window** — on or after the moment the obligation was incurred, and within a bounded number of days after it.
4. **It is not already spent.** A transaction id that already settled an obligation cannot settle a second one.

Where several candidates match, the **earliest** wins — the member's first qualifying transfer is the one that settled it.

**Deliberately not matched on:** merchant name, category, or description. Those are institution-dependent, unstable between pending and posted, and matching on them would make the rule work at some banks and not others.

### Pending and posted are one sighting, not two

When a posted candidate arrives carrying a `pendingTransactionID` that already produced a match, it is the **same** transfer. It updates the existing match rather than creating a new one. Without this, a single $25 transfer settles two obligations.

If the posted version's amount no longer equals the obligation, the match is **withdrawn** and the obligation re-surfaces — the integrity-bound settlement pattern the codebase already uses.

### Open, deliberately, for founder input in Slice 1's plan

**How wide is the window?** A member might transfer the same evening, or the following weekend. Too narrow strands honest members; too wide risks matching an unrelated transfer of the same amount. This is a product judgement, not a technical one, and it wants a number the founder is comfortable defending.

---

## Testing strategy for Slice 1

Every pin mutation-verified, the mutant named before it is applied.

| Area | Pins |
|---|---|
| Direction | a debit of the right magnitude never matches (mutant: drop the sign check) |
| Magnitude | a near-miss amount never matches |
| Window | before the obligation never matches; beyond the window never matches; a boundary case pinned explicitly |
| Uniqueness | a transaction id that settled one obligation cannot settle another |
| Earliest wins | two qualifying candidates, the earlier is chosen |
| Pending → posted | a posted candidate carrying a known `pendingTransactionID` updates rather than duplicates |
| Withdrawal | a posted amount that no longer matches withdraws the match |

**Binding hazards, both from this repo's own history:** every date fixture pins its time zone explicitly, and a new test file absent from the target's Sources build phase compiles nothing while reporting success.

---

## What this design refuses to do

- **Never initiate, transmit, hold, or instruct.** No transfer callable is added, ever.
- **Never persist raw transaction history.** Match and discard, server-side.
- **Never request the source account.** The destination is sufficient.
- **Never let an unverified amount reach a public total.**
- **Never present attestation as a choice** where the witness can operate.
