# The Witness, Slice 4 — the consequence moment under Ruling H: design

**Status:** founder-approved design (brainstorm 2026-08-22, approach A); counsel sees
the commitment wording before it ships
**Parent:** `specs/2026-08-13-witness-design.md` (Ruling H · attestation option C)
**Upstream, merged:** Slice 1 (the rule) · Slice 2 (consent, `11c9968`) · Slice 3 (the
pipe, `eeee177`). Deploy of 2+3 pending, founder-run.
**Resolves:** `FINDING-2026-08-20-ach-authorization-contradicts-ruling-h.md`

---

## 1. What this slice is

Tithe can now witness a transfer. Nothing yet turns a witnessed transfer into a
settled obligation, and the consequence moment is still built for a world where
Tithe moved the money: an ACH debit authorization at onboarding, a Dwolla transfer
at settlement. Slice 4 rebuilds the moment for Ruling H:

1. **The commitment** — the member's own promise replaces the ACH authorization.
2. **The teeth** — an outstanding obligation gates the next session.
3. **The check** — the witness settles a savings obligation; the member's claim
   lifts the gate provisionally while the witness keeps looking.
4. **Attestation** — only where the witness structurally cannot operate (Ruling C),
   permanently unverified, never counted publicly.

Savings settlement becomes structurally what charity settlement already is: the
member acts where Tithe cannot see, and a return signal settles the record. The
witness is a better return signal than a deep link.

## 2. Founder rulings encoded (brainstorm 2026-08-22)

| # | Ruling |
|---|---|
| S4-1 | **Structural teeth.** An outstanding money obligation blocks starting a new focus session until witnessed or attested. |
| S4-2 | **A commitment, not a permission.** The member states, first person, what they will do; Tithe looks for it. Replaces the ACH authorization. |
| S4-3 | **Both checks.** Auto (free) when Plaid signals fresh data; manual (billed Refresh) when the member says "I've made the transfer." |
| S4-4 | **Provisional lift.** The member's claim lifts the gate for the window; the witness keeps looking; an unmatched window closes back to outstanding. The record is never settled on a word alone. |
| S4-5 | **Approach A.** The witness becomes the savings rail inside `SettlementService`; decisions live in a pure `ObligationPolicy`. |

## 3. What exists today — verified in code, 2026-08-22

| Fact | Evidence |
|---|---|
| `SettlementService.settle(record:)` routes by method; `.future` → `settleSavings` (Dwolla-era: initiates a transfer Tithe can no longer make); `.cause` → `settleCharity` (Every.org round trip; exit/timeout/recovery clear the settling state WITHOUT settling). | `SettlementService.swift:144-161, 314` |
| Integrity-bound revert exists as a record method returning a new instance: `updatingTransferStatus(_, outcome: .owed, clearSettled:)` sets `settledAt` back to nil. | `ConsequenceService.swift:332` |
| `ConsequenceStore.update(id:mutate:)` is "the single supported mutation" — `(ConsequenceRecord) -> ConsequenceRecord`. It refuses writes when the ledger failed to decode. | `ConsequenceStore.swift:96-121` |
| `ConsequenceStore.outstandingOwed()` already means "savings or charity, owed, unsettled". | `ConsequenceStore.swift:122` |
| **Two** session start entry points: `startSession(…)` and `startSessionWithoutShields(…)`, both `-> Bool`. | `SessionService.swift:220, 382` |
| `ConsequenceRecord` is append-only with backward-compatible optional fields (the `settledAt` discipline); Dwolla fields `transferId/transferStatus/transferSessionId` still decode. | `ConsequenceRecord.swift:140-176` |
| The ACH authorization (`achAuthorizationText`) is written to `tithe.poa.authorizationText` and read by settlement plumbing; its text authorizes Tithe to debit and transfer. | `Screen9B_LinkAccounts.swift` (~360), the finding |
| `WitnessCheckService` decodes `match / noMatch / notConsented / unknown` + `refreshUnsupported`; `witnessCheck` always calls `transactionsRefresh`. | Slice 3, `f236b03` / `258e5a2` |
| `WitnessRule.windowDays == 7`, founder-tunable, mirrored in Node. | Slice 1 / Slice 3 Task 1 |

## 4. The lifecycle — one clock, one window

An obligation is incurred when focus breaks on a savings session. Its window is
**`incurredAt + WitnessRule.windowDays`** — the same constant the matching rule uses.
A transfer landing after the window is neither matched by the rule nor accepted by the
policy. There is no second clock: the member's claim extends nothing. The member hears
it once, at the break: *move $X within 7 days.*

```
outstanding ──(claim: "I've made the transfer")──▶ pendingWitness
    ▲                                                    │
    │ window closes unmatched  ──── LAPSED ──────────────┤
    │                                                    │ witness matches
    │◀── posted form contradicts the match (WITHDRAWN) ──┤
    │                                                    ▼
    │                                                 verified ── counts publicly
    │
    └──(witness structurally cannot operate, Ruling C)──▶ attested ── never counts publicly
```

| State | Gate | `settledAt` | Public total |
|---|---|---|---|
| outstanding | **blocks** | nil | — |
| pendingWitness | lifted | nil | — |
| verified | lifted | set | **counts** |
| lapsed | **blocks** | nil | — |
| attested | lifted | set | never |

Withdrawal and lapse both revert `settledAt` to nil — the integrity-bound pattern
already in the codebase.

## 5. Data — store facts, derive state

`ConsequenceRecord` gains optional, backward-compatible fields (all `decodeIfPresent`):

- `claimedAt: Date?` — the member's "I've made the transfer"
- `witnessedTransactionID: String?` · `witnessWasPending: Bool?` — the match
- `attestedAt: Date?` — Ruling C, permanent
- `lapsedAt: Date?` — the last window close that found nothing

**No stored state enum.** `ObligationPolicy.state(of:now:)` derives the lifecycle
state from these facts plus `settledAt` and `now`, so a record can never be in a state
its facts do not support. The Dwolla fields keep decoding for legacy records and are
never written again.

## 6. `ObligationPolicy` — the pure module

No I/O, no clock of its own. Table-tested and mutation-verified like `WitnessRule`.

- `state(of: record, now:) -> ObligationState`
- `windowCloses(for: record) -> Date` — `incurredAt + WitnessRule.windowDays` days
- `gatesNextSession(records:, now:) -> Bool` — any money obligation `outstanding` or
  `lapsed`, **excluding grandfathered records (§9)**
- `canAttest(_ capability: WitnessCapability) -> Bool` — **false** for `.available`;
  true only for `.notConsented`, `.refreshUnsupported`, `.noDestination`,
  `.itemDisconnected`
- `countsTowardPublicTotal(_ record) -> Bool` — verified only
- Transitions, each `(ConsequenceRecord, …) -> ConsequenceRecord`, slotting into
  `ConsequenceStore.update(id:mutate:)`: `claim(now:)` · `apply(match:now:)` ·
  `lapse(now:)` · `withdraw()` · `attest(now:)`

`SessionService` gains one shared precondition, `canStartSession`, called by **both**
start entry points. A gate with a side door is not a gate; a pin asserts both refuse.

## 7. The commitment (S4-2)

`CopyBank.Commitment` replaces `achAuthorizationText`. First person, templated with the
stake; stored as `tithe.commitment.text` + `tithe.commitment.acceptedAt`. The old
`tithe.poa.authorizationText` key is left unread. The checkbox stays.

**Draft for founder ruling (counsel sees the final):**

> When I end a session early, I move $X from my checking to my savings within 7
> days. Tithe looks for the transfer. It never makes it.

Also corrected on the same screen: "$X moves from checking to savings" → agentless
"moves" becomes the member's act. Founder wording.

## 8. The check (S4-3, S4-4)

**Manual.** On "I've made the transfer": `ObligationPolicy.claim` → persist →
`witnessCheck(refresh: true)`:
- `match` → `apply(match)` → verified, `settledAt` set
- `noMatch` → stays `pendingWitness`, gate lifted, window running
- `notConsented` → the D1 consent prompt if capability allows; attestation path if not
- `refreshUnsupported` → noted; the sync still ran; stays pending
- `unknown` → never a match; stays pending; logged

**Auto.** On app foreground with any `pendingWitness` record: `witnessCheck(refresh:
false)` for each — the cursor drains, no Refresh call, no bill. **One backend delta:**
`witnessCheck` gains a `refresh` flag (default true for compatibility) that skips
`transactionsRefresh` when false. Pinned.

**Lapse.** On foreground and before any gate check, `ObligationPolicy.lapse` is applied
to every `pendingWitness` record whose window has closed; the gate re-engages.

**Withdraw — the second backend delta.** `witnessRule.js` has `reconcile`, but Slice 3's
`witnessCheck` never calls it: a stored match made on a PENDING sighting is not yet
re-examined when its posted form arrives. Slice 4 wires it: when a stored witness
doc has `wasPending`, candidates carrying that `pendingTransactionID` run through
`reconcile`; `updated` rewrites the stored match to the posted form, `withdrawn`
deletes it and returns a new outcome `withdrawn` (with the obligationID). The client
seam decodes `withdrawn` → `ObligationPolicy.withdraw` → outstanding, gate
re-engages. Pinned server-side (the §3.3 enumeration still holds: withdrawal removes
a doc, it never adds one) and client-side (`withdrawn` is never a match).

## 9. Attestation (Ruling C as code)

`WitnessCapability` is computed **server-side** from facts (`consented_products`,
`PRODUCTS_NOT_SUPPORTED`, item state, destination present) and returned by
`witnessCheck` alongside the outcome. The client never infers it. `canAttest` refuses
`.available` — the UI cannot offer attestation to a member whose bank can be witnessed.
An attested record: `attestedAt` set forever, `settledAt` set (the member is not
gated), `countsTowardPublicTotal` false. The exclusion is a policy function every
future stats surface must call, not a filter someone remembers.

## 10. Migration and scope

- **Grandfather.** Savings obligations incurred before `ObligationPolicy.witnessLaunchDate`
  never gate; the ledger still shows them. Pre-launch this touches only testers, but a
  surprise lockout on upgrade is the wrong first impression of the mechanic.
- **Charity** is gated uniformly — its round trip is unchanged; it gains teeth. A
  position the founder may strike.
- **Fitness** untouched.
- **Surfaces** — the break moment, the outstanding card, pending/verified/attested
  states, the ledger — are **Slice 5**, driven by founder comps. Slice 4 exposes
  state and draws nothing beyond the commitment checkbox text swap.
- **Deploy** stays founder-run; the `refresh` flag rides the same deploy as Slices 2–3.

## 11. Refusals

Never initiate, transmit, hold, instruct · never settle on a word where the witness can
operate · never offer attestation where the witness can operate · never count an
attested amount publicly · never gate a grandfathered obligation · never draw Slice 5's
surfaces · never deploy.

## 12. Done means

- `ObligationPolicy` pinned: state derivation from facts; day-7-inclusive / day-8-refused
  boundary; both start entry points refuse when gated; attestation refused when
  available; lapse; withdraw; grandfather; public-total exclusion. All mutation-verified.
- `SettlementService.settleSavings` runs the witness path through the closure-injected
  seam with a fake `WitnessCheckService`; Dwolla branch deleted.
- Backend: `refresh` flag pinned; `WitnessCapability` returned and pinned; reconcile
  wired — `updated` and `withdrawn` outcomes pinned, §3.3 enumeration re-asserted.
- `CopyBank.Commitment` pinned verbatim once the founder rules the wording;
  `achAuthorizationText` gone; `tithe.poa.authorizationText` unread.
- Both full suites at the gate; floors by execution.
