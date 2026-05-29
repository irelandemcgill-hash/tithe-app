# Feature: Settlement

**Status:** Building. Higher priority than Starting Schedule — this closes a live integrity hole, not a new capability.
**Trigger:** Resolves the `.owed` dead-end the CMO flagged — a consequence that fails to execute is logged and then has no resolution path.

---

## The gap being closed

When a consequence resolves to `.owed`, the obligation is recorded in `ConsequenceStore` and then nothing happens. No retry, no settle path, no way for the user to make good on it. Paths to `.owed`:

1. Savings method, no bank account linked → owed without attempting transfer
2. Savings method, transfer request fails (Dwolla error / needs-relink / insufficient funds) → owed
3. Charity method, donation flow abandoned or 5-min timeout → owed
4. Nil method (defensive) → owed, recorded as `.future`

Fitness (`.wellbeing`) never produces a money-`.owed` — it resolves `.pending` / `.completed` / `.expired`. So settlement targets **savings and charity owed records only.**

---

## Locked decisions (Ireland)

**Collection stance: B — persistent-visible.**
Owed obligations surface as a quiet standing indicator (dashboard + ledger) and stay there until settled. No notification, no auto-charge, no nagging. The standing visibility IS the accountability. "The app notices, it does not coach" applied to money.

**Resolution: only-fulfill, no self-forgiveness.**
Settling means actually fulfilling the obligation (re-run the transfer / complete the donation). There is NO dismiss / mark-resolved button. A user cannot clear an owed obligation except by paying it. The price is real. The standing un-clearable record is the integrity mechanism.

Out of scope by these decisions: auto-retry, owed notifications, self-forgiveness/dismiss.

---

## Architecture — built in layers

### Layer 1 — Model + store queries (copy-independent, pure, tested)

- **`ConsequenceRecord.settledAt: Date?`** — new optional field, backward-compatible Codable (same `decodeIfPresent` pattern as `transferId`/`transferStatus`). Nil = not settled.
- **`ConsequenceRecord.markingSettled(transferId:transferStatus:)`** — copy-with-change: outcome → `.completed`, `settledAt` → now (passed in, since `Date()` in pure code is fine but we inject for testability), transfer fields updated.
- **`ConsequenceStore.outstandingOwed() -> [ConsequenceRecord]`** — records with `outcome == .owed` and `settledAt == nil`, savings/charity only.
- **`ConsequenceStore.outstandingTotal() -> Double`** — sum of `amountOrGoal` over outstanding owed.
- Unit tests in `TitheTests/ConsequenceStoreTests.swift`.

### Layer 2 — Settle router (next pass; more involved)

A `SettlementService` (or extension on `ConsequenceService`) with `settle(record:) async -> SettleResult`:

- **Savings owed** → if bank link stale, route through existing re-link flow first; then `SavingsConsequenceService.initiateTransfer` for `record.amountOrGoal`; on success, `store.update` → `markingSettled`. This is the more synchronous path.
- **Charity owed** → re-open the donation flow (`DonationService.startDonation`) for `record.amountOrGoal`. This is a **deep-link round trip** (open Every.org → return via `tithe://donation-complete`), so it spans app backgrounding. Needs a "settling record id" persisted across the deep-link boundary so the callback marks the *correct* owed record settled. This is the main complexity of the feature — design carefully, do not rush.

### Layer 3 — UI (needs CMO copy, in flight)

- **Dashboard standing indicator** — quiet, persistent outstanding amount until settled (stance B). Framing must read as a standing fact, not a guilt mechanic — CMO owns this tightrope.
- **Ledger** — owed rows get a Settle action; aggregate header shows outstanding total.
- **Settle success confirmation** — distinct from the fresh-tithe confirmation; this is clearing a past debt.
- **Ledger badge** — "Owed" → settled-state label (CMO).

---

## CMO copy (consult in flight, background)

Requested strings: Settle action label, dashboard standing indicator, ledger aggregate header, settle success confirmation, settled badge. Plus two rulings:
- (A) how the standing indicator avoids becoming a guilt mechanic
- (B) whether the `.owed` confirmation screen should point toward settling or stay silent (my lean: stay silent, let the standing record do the work — pushing an immediate settle CTA right after a failed consequence is badly-timed and transactional)

---

## Build order

1. **Layer 1** — model field + store queries + tests. (this pass)
2. **Layer 2** — settle router: savings transfer retry path first (simpler), then charity deep-link round trip with persisted settling-record-id.
3. **Layer 3** — UI: ledger settle affordance + aggregate, dashboard standing indicator, settle confirmation. Wire CMO copy.
4. Verify end-to-end: force an owed state (no linked account), confirm it surfaces, settle it, confirm it flips and the indicator clears.

## Open design notes

- **Charity deep-link settle** is the one genuinely tricky piece. The settling-record-id must survive app backgrounding (App Group), and the existing `handleDonationComplete` deep-link handler needs to distinguish "settling an old owed record" from "completing a fresh consequence."
- **Insufficient-funds owed** that retries and fails again just stays owed — no special state, it remains outstanding. Correct per stance.
- **Re-link mid-settle**: if the bank token is stale, settle routes through re-link, which itself spans app states. Reuse the existing Plaid re-link flow; on return, continue the settle.
