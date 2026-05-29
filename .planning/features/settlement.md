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

## CMO copy — LOCKED (delivered)

| Surface | String | Notes |
|---------|--------|-------|
| Settle action label | `fulfill` | lowercase. "Fulfill" only if iOS forces caps. NOT "pay" (vendor relationship), "resolve"/"clear" (implies dismissal), "settle" (courtroom residue). "fulfill" = completing an obligation already yours; echoes the devotional register of the name. |
| Dashboard standing indicator | `$30 unsettled` / `$30 unsettled across 3 sessions` | Just amount + state. No "you have," no "balance," no headline. A quiet standing LINE below the session section — NOT a badge count, NOT a banner. |
| Ledger aggregate header | `$30 unsettled` | Sits at top of ledger like a running balance in a physical ledger book. The word "aggregate" never appears in UI. |
| Settle success confirmation | `fulfilled.` + lighter detail (`$10 to [charity].` / `$10 moved to savings.`) | One word + period. No celebration, no checkmark animation, no "great work." Shorter/quieter than the fresh-consequence confirmation — this is a debt put to rest, not an acute moment. |
| Settled badge (ledger) | `settled` | NOT "paid"/"complete"/bare checkmark. Warm NVA neutral (parchment/warm gray, espresso text) — NOT green (green celebrates), NOT blue. The badge should *recede*. |

### Ruling A — how the standing indicator avoids being a guilt mechanic (LOCKED)

Three levers: **color, placement, cadence.**
- **Color:** the unsettled indicator is NOT red. Red is a notification/anxiety color — using it would make Tithe do the exact thing the Algorithm Audit reveals. Same warm ledger tone as everything else; slightly warmer at most, never alarmed.
- **Placement:** lives in the ledger (a place the user goes to look) and as a quiet standing line on the dashboard. NOT a home-screen badge count. NOT a banner. NOT in the session-start flow. "It does not come looking for you."
- **Cadence:** ZERO notifications about unsettled obligations. The standing visibility is the entire accountability.
- The obligation is framed as part of the user's OWN ledger — a record of what they said they'd do — never as a debt owed *to the app*. The word "balance" must not appear anywhere in the flow. Reference image: a physical ledger book — the item sits on the page when you open it; the book never chases you.

### Ruling B — the `.owed` confirmation screen (LOCKED)

No "settle now" CTA in that moment — the instant after a consequence fails is the wrong time to ask for money (reads as a collections flow). Revised the detail string only: `"the consequence did not execute. the record remains."` → `"the consequence did not execute. it's in your ledger."` — "your ledger" points toward the fulfill action without teaching. Shipped in Layer 1 commit.

### Three brand-risk rulings (LOCKED — shape Layer 2/3)

1. **NO confirmation modal on the fulfill path.** A secondary "are you sure you want to transfer $10?" makes it a fintech transaction and implies the app thinks you might back out. The user already chose the amount and destination. Run the transfer on tap, or at most a single summary screen with a second "fulfill" tap framed as a *final action, not a confirmation* — no "are you sure," no "cancel" at that stage. **This is an architecture constraint for Layer 2.**
2. **Settled rows must recede, not flip red→green.** Owed rows: present and warm. Settled rows: present but visually receding (closed chapters). Distinct but not alarming. Don't let an undifferentiated ledger erase the owed/settled signal.
3. **Settlement-as-loophole is a product-level watch item.** A user who breaks sessions knowing they'll fulfill later has routed around the commitment. Copy can't fully prevent it ("fulfilled." carries more weight than "done!"), but watch the data: if users fulfill frequently while session-completion rates don't improve, the fix is friction at *entry* (the break decision), NOT at *exit* (the fulfill flow). Flagged for product, not solved in copy.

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
