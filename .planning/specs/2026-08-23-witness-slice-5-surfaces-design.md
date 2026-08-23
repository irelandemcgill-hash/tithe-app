# The Witness, Slice 5 — surfaces: design

**Status:** founder-approved design (brainstorm 2026-08-23; design-review REVISE round folded in)
**Parent:** `specs/2026-08-13-witness-design.md` (Slice 5 line) · `specs/2026-08-22-witness-slice-4-settlement-design.md` (the lifecycle this renders)
**UI authority:** `TITHE-UI-SPEC-2026-08-11.md` §8.8–8.10, §8.21, §8.22 — the comps already shipped as `HomeOutstandingHero` / `HomeStatusHero` / `HomeSettledHero`, parked behind `TransferEngineGate`.

---

## 1. What this slice is

Slice 4 built the engine; nothing renders it. Home's three transfer hero states exist,
table-tested, behind three `false` constants whose comment says "do not replace a
constant with a store read until the engine actually computes the value." The engine
computes it now. Slice 5:

1. **Wires** the three existing hero states to the real lifecycle.
2. **Fills the gaps** — lapsed, withdrawn, attested, charity, the unlinked member,
   the gate's refusal, the break-moment line — by composing the SAME components
   and copy register. No new comps.
3. **Retires** the Dwolla-era strings those comps still carry.

## 2. Founder rulings encoded (brainstorm 2026-08-23)

| # | Ruling |
|---|---|
| S5-1 | Wire + fill the gaps, comp-faithful. No new comps. |
| S5-2 | The Home outstanding hero's CTA IS "I've made the transfer" → `SettlementService.settle` directly. The Ledger FulfillSheet stays as the second path. |
| S5-3 | Refusal = absence: the Start control hides while gated; the rank-2 hero is the explanation. Refusals from other entry points surface as a one-line notice. |
| S5-4 | Lapsed / withdrawn: plain fact, same card, one changed line, same CTA. No escalation, no red. |
| S5-5 | Attestation capability-driven on the pending card, secondary "Confirm on my word"; never offered when the witness can operate. Attested renders as settled + "on your word". |
| S5-6 | Community stats: **documented dormant, no backend change.** `onConsequenceRecord` fires on creation (nothing is settled at creation) and no client writes those docs; turning the pipeline on is its own brainstorm. Any future writer must call `ObligationPolicy.countsTowardPublicTotal`. |
| S5-A | Architecture A: one pure presenter, `ObligationSurface`. |
| S5-7 | Charity: same card, note "Give $X to <cause> within 7 days.", CTA "Give now" → existing `settleCharity` round trip. Gate holds for both methods. |
| S5-8 | Unlinked member who owes: card routes to linking ("Link account" → Screen9B destination step). Attestation NOT offered there. |
| S5-9 | Break moment: one honest line on `ExitConfirmView` replaces the false Dwolla sentence. No new screen. |

## 3. Review-round corrections (binding)

- **Live capability only.** "Confirm on my word" first runs a free
  `witnessCheck(refresh: false)` and attests off THAT response's capability.
  No capability is ever persisted or trusted across foregrounds. (A cached
  `.notConsented` surviving a relink would let a member attest where the
  witness can operate — a Ruling C leak.)
- **Lapsed/withdrawn defer to `.active`.** Maintenance can close a window
  mid-session; the hero must not displace the End-early control.
- **Grandfathered records** (pre-`witnessLaunchDate`) get no hero and no gate —
  the same filter `gatesNextSession` uses. Ledger only.
- **Multiplicity:** the oldest gating obligation owns the card; when others
  exist the note appends "and N more".
- **No `withdrawnAt` field.** Withdrawn-ness is a one-render notice driven by
  `SettleResult.withdrawn` (the same mechanism as the refusal notice); the
  card itself is plain outstanding. The record model does not change.
- **Re-bill discipline:** after any billed check, a per-record
  `lastBilledCheckAt` (UserDefaults, key `tithe.witness.lastBilledCheck.<recordID>`)
  disables the claim CTA for the remainder of that foreground. A withdrawn
  record legitimately re-bills on the NEXT deliberate claim.
- **Hero values come from the record** (`amountOwed`, `triggeredAt`), never
  from `sessionService.lastSessionDurationSeconds` or the configured stake.
- **Verb:** "put … into", matching the commitment (`02adbdf`).

## 4. `ObligationSurface` — the pure presenter

`Tithe/Services/ObligationSurface.swift`. No I/O, no clock of its own.

```swift
enum ObligationSurface: Equatable {
    case none
    case outstanding(ConsequenceRecord, othersCount: Int)
    case lapsed(ConsequenceRecord, othersCount: Int)
    case pending(ConsequenceRecord)
    case settledRecede(ConsequenceRecord, attested: Bool)
}
```

`static func resolve(records: [ConsequenceRecord], now: Date) -> ObligationSurface`

- Considers only money obligations at/after `ObligationPolicy.witnessLaunchDate`
  (the gate's own filter).
- Priority: gating states first (`.outstanding` / `.lapsed` from
  `ObligationPolicy.state`) — oldest `triggeredAt` wins, `othersCount` = the
  other gating records; then `.pendingWitness` (oldest); then a record whose
  `settledAt` is within `recedeWindow` (24h) → `.settledRecede`
  (`attested: attestedAt != nil`); else `.none`.
- Withdrawn is NOT a surface state — a withdrawn record derives `.outstanding`
  and renders as such; the one-render notice carries the explanation.
- Capability is not an input — it arrives per-check and lives only in view
  state for the render that follows a check.

`HomeInputs` gains `obligation: ObligationSurface = .none`; `TransferEngineGate`
is deleted. Resolver mapping (order/precedence otherwise unchanged):
`.outstanding`/`.lapsed` → `.outstandingAction` **except when
`sessionActive`** (rank 3 wins for those two); `.pending` → `.transferPending`;
`.settledRecede` → `.transferSettled`.

## 5. The cards

All from existing components; `HomeOutstandingHero` gains `note:` +
label/CTA parameters, `HomeStatusHero` gains `note:` + optional secondary
button, `HomeSettledHero` gains `caption:`.

| Surface | Component | Note line | Primary CTA | Secondary |
|---|---|---|---|---|
| outstanding (savings, linked) | Outstanding | "Put $X from checking into your savings." (destination-aware) | "I've made the transfer" | — |
| outstanding (savings, unlinked) | Outstanding | "Link the account you put it into so Tithe can look." | "Link account" → Screen9B destination step | — |
| outstanding (charity) | Outstanding | "Give $X to <cause> within 7 days." (`WitnessRule.windowDays`) | "Give now" → `settle` (charity round trip) | — |
| lapsed | Outstanding | "The 7 days passed. The transfer is still owed." | as above by method/link | — |
| pending | Status (§8.9 eyebrow) | "Watching for your transfer." | — | "View details" → Ledger |
| pending + non-available capability (this render only) | Status | notConsented → "Tithe isn't allowed to look yet." · refreshUnsupported → "Your bank doesn't let Tithe look right away." · noDestination → "No account to watch." · itemDisconnected → "Your bank disconnected." | "Confirm on my word" → live-capability attest | "View details" |
| settledRecede, verified | Settled | "reached savings" / "reached investments" | Done (dismiss recede) | — |
| settledRecede, attested | Settled | "on your word" | Done | — |

Done on the settled card writes `tithe.witness.recedeDismissed.<recordID>` (app-group
defaults, read by HomeView, not by the pure resolver); HomeView maps a dismissed
`.settledRecede` to `.none`. The 24h `recedeWindow` bounds it either way.

One-render notices (Home, same slot as the refusal line):
withdrawn → "Your bank reversed the transfer. It's still owed." ·
check failed → "Couldn't check just now." ·
refusal from another entry point (`lastStartRefusal == .obligationOutstanding`)
→ "Settle what you owe first."

Retired from `CopyBank.Home`: `toFutureCaption`, `completeTransferCTA`,
`pendingNote`, `settledCaption`. Kept: `outstandingInstruction` (Ledger),
`pendingEyebrow`, `settledLabel`, `viewDetailsCTA`, `doneCTA`.
New section: `CopyBank.Obligation` — every string above, pinned.

**Break moment (S5-9):** `ExitConfirmView.settleCopy`, `.future` case, becomes
"You put it into your savings within 7 days. Tithe looks for the transfer."
(destination-aware). The false "Settles in 1 to 3 business days" sentence dies.

**Start control (S5-3):** hidden when `ObligationPolicy.gatesNextSession` over
the store's outstanding records is true.

## 6. Settlement service deltas

- `attest` is only reachable through a new
  `attestWithLiveCapability(record:) async -> SettleResult` — runs
  `onWitnessCheck(record, false)` (free), then `attest(record:, capability:
  response.capability)`. A thrown check → `.failed`.
- After any billed check (`refresh: true`), stamp
  `tithe.witness.lastBilledCheck.<recordID>` = now (app-group defaults).
  The claim CTA disables when the stamp is younger than the current app
  foreground (cleared on `runWitnessMaintenance`).
- `SettleResult.insufficientFunds` deleted (dead since Slice 4).

## 7. Ledger

- Outstanding / lapsed rows: unchanged fulfill path; lapsed rows add the
  lapsed line under the amount.
- Pending rows: "watching for your transfer" caption replaces the CTA.
- Attested rows: "on your word" caption beside the settled badge; excluded
  from any total that claims verification (`countsTowardPublicTotal` is the
  authority; today's ledger totals are member-local and unchanged).

## 8. Verification affordances

- `TITHE_OBLIGATION_STATE` debug env (DEBUG-only, the `TITHE_START_SCREEN`
  pattern): seeds the store with one record in the named state
  (`outstanding | lapsed | pending | verified | attested | charity`)
  for framebuffer capture and manual walks.
- VoiceOver: every new CTA and note line gets an accessibility label; the
  working state announces "checking".

## 9. Refusals

Never a new comp · never offer attestation off a stored capability · never
render a hero for a grandfathered record · never displace an active session ·
never re-bill from a re-render · never claim money "reached" anywhere the
witness has not verified (§8.9) · never touch the dormant stats pipeline.

## 10. Done means

- `ObligationSurface` table-tested and mutation-verified; resolver precedence
  updated and pinned (lapsed-yields-to-active, grandfather filter, multiplicity).
- All seven card rows render on the simulator via `TITHE_OBLIGATION_STATE`;
  screenshots to the founder.
- Copy pinned verbatim (verb "put", no "authorize/debit", destination- and
  method-aware); Dwolla-era strings gone from `CopyBank.Home` and
  `ExitConfirmView`.
- Live-capability attest pinned (`.available` refused; cached capability
  impossible by construction). `lastBilledCheckAt` pinned.
- Both suites green at the gate; floors by execution.
