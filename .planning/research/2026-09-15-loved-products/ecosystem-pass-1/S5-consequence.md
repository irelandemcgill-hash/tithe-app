# S5 · Consequence and obligation — loved-products scorecard (pass 1, 2026-09-15)

Read-only pass on `redesign-2026-09` at `8c50865`. Every claim below is either **verified**
(a `file:line` under `Tithe/`) or **inferred** (labelled). Nothing was edited, built or run.
`SettlementService`, `ConsequenceService`, `ConsequenceStore`, `ObligationPolicy`,
`ObligationSurface`, `DonationService`, `LinkedAccountStore`, `FitnessExitDecisionView` and
`ConsequenceRecord` were read only — anything touching them is a **proposal**, never a change.

## Surface as read

The redesign draws nine nodes across this surface. **Terminals** (`RedesignTerminalFlow.swift:22-45`):
`conseqCompleted` — "1,500 steps delivered." / "Settled. Nothing is carried."
(`ConsequenceScreens.swift:207-211`); `conseqActive`/`conseqExpired` — one view, two states, eyebrow
"Carried", a hero figure over a 3pt fill, footnote "400 steps was not delivered. It stays on the
record." (`:103-134`); `conseqConfirm` — "TRANSFER PENDING / $25 to <destination>. / Tithe is
watching for it." (`:280-284`), built only for `(.future,.owed)` and `(.cause,.completed)`
(`RedesignExitChain.swift:99-104`), otherwise the shipped `ConsequenceConfirmationView`.
**Obligation**: `obLapsed` — "The 7 days passed. The transfer hasn't moved." / "It stays open until
you move it. Reclaiming cannot start again until it does." (`ObligationScreens.swift:123-126`),
which *replaces* Home (`RedesignHomeFlow.swift:87-97`); `obPending` — figure, "Attested" / "Verified
— Not yet", note "Attested from your side now. Your bank confirms within two business days…"
(`ObPendingScreen.swift:115-122`); `fulfill` — figure + "outstanding", From/Into rows, footnote
"Tithe checks once each time you open it. It cannot move the money for you.", "I've made the
transfer" + a conditional "Confirm on my word" (`ObligationScreens.swift:301-454`); `obDebtSettle`
— a two-card swipe deck, "Carry it forward" / "Give instead" (`:225-253`); `ledger` — "Every
Tithe." over N status rows, status carried in the **word**, only Pending tinted (`:492-558`,
`RedesignObligationMapping.swift:58-73`). Seams: `RedesignFulfillFlow` (claim/attest through the
shipped two entry points), `RedesignLedgerFlow` (store read in `init`, shipped `LedgerView` kept
only for unreadable), `RedesignDebtSettleFlow` (both choices `dismiss()`).

## Scorecard

| Q | Score | Evidence (`file:line`) | One-line reason |
|---|---|---|---|
| Q1 · the cue | **Behind** | `ObligationPolicy.swift:63-65`; `ObligationScreens.swift:426-454`; `CopyBank.swift:1866,1869` | A 7-day clock runs from the moment incurred and is never stated until it has passed — `fulfill` shows amount and destination, never *by when* (verified; F7). |
| Q2 · nothing contingent | **Ahead** | `ObligationScreens.swift:446-453`; `RedesignObligationMapping.swift:45-51,151-156`; no `fee`/`penalty` symbol in `SettlementService`/`ConsequenceService`/`DonationService` (grep, verified) | Every figure on the surface is `record.amountOrGoal` or the member's own set Tithe, moved by the member into their own account or their own cause; the product takes nothing and adds nothing. |
| Q3 · the lapse is not a wound | **At** | `ConsequenceScreens.swift:123-133`; `ObligationScreens.swift:123-126`; `LedgerView.swift:407-438`; `ReceiptView.swift:109` | "It stays on the record." and the R2 collapse to **Carried** (never red, never "Owed") are exactly the bar — but the lapse takes over the whole of Home (`RedesignHomeFlow.swift:87-97`), and the shipped receipt still headlines "What you owe." against the ban (verified). |
| Q4 · value before the ask | **At** | `ObligationScreens.swift:492-543`; `RedesignLedgerFlow.swift:38-47` | The ledger gives the member their record without asking anything; `fulfill` asks only after the session it reports on already happened. |
| Q5 · friction tells the truth | **Behind** | `HomeView.swift:897-934,1312-1333`; `RedesignDebtSettleFlow.swift:27`; `SetupFlowView.swift:116-123`; `SessionService.swift:261-265` | The footnotes are exemplary, but three failure notices have no renderer under the flag, a decision screen decides nothing, and the gate refuses a session in silence (verified; F1, F3, F4). |
| Q6 · timing handed to the member | **At** | no obligation string in `NotificationService` / `CopyBank.Notifications:1019+` (grep, verified); `ObligationPolicy.swift:63-65` | No push on this surface at all, so nothing is an invoice — and equally nothing is a schedule the member can anticipate. |
| Q7 · quiet acknowledgement | **Behind** | `TithePillButton.swift` (no haptic, grep); `RedesignFulfillFlow.swift:94,108`; `ConsequenceConfirmationView.swift:67-72` | Only the claim and the attest fire `TitheHaptics.action()`; every "Done" on this surface is silent, and the redesign drops the shipped confirmation's `playConsequenceAcknowledged()` tone (verified; F8). |
| Q8 · an artefact | **Behind** | `ObligationScreens.swift:492-543`; `TitheGroundScreen.swift:98-127` (no `ScrollView`); `RedesignLedgerFlow.swift:51-66` | The ledger is the one thing here a member would mind losing, and it cannot scroll past roughly six rows and has no empty-state sentence (verified for the missing scroll view; F5). PC-11 is approved and covers the draw, not the truncation. |
| Q9 · a published refusal | **Ahead** | `ObligationScreens.swift:428`; `ObPendingScreen.swift:117`; `:120`; `RedesignObligationMapping.swift:68` | "It cannot move the money for you." / "Verified — Not yet" / a status that reads "On your word" and never "Verified" is a refusal published at the exact moment it costs something. |
| Q10 · the end is the memory | **At** | `RedesignExitChain.swift:99-117`; `ConsequenceConfirmationView.swift:17-19,89-92` | `conseqConfirm` is the calmest possible last screen — for two of four (method, outcome) pairs; the rest fall back to a 64pt glyph that yanks itself away on a 3.5s timer (verified; F8). |

## Findings

- **F1 · high · `HomeView.swift:897-934` + `:1312-1333` + `RedesignFulfillFlow.swift:91-101` ·
  Q5, Q10 · the three money-failure notices have no renderer under the flag.**
  `applyObligationResult` writes `obligationNotice` for `.withdrawn` ("Your bank reversed the
  transfer…"), `.needsRelink` and `.failed` (`:1321-1327`); the only site that renders
  `obligationNotice` is `HomeView.swift:925-934`, which sits inside the `#else` of the
  `#if REDESIGN_ENABLED` at `:897` (verified — the fence closes at `:954`). `RedesignFulfillFlow`
  calls `dismiss()` *before* handing the result back (`:97-100`), so nothing is on screen to carry
  it either. **The member experiences:** they tap "I've made the transfer", the screen closes,
  Home shows the same outstanding card, and nothing anywhere says the bank reversed it, the
  connection expired, or the check failed. **Fixed:** the one moment where the product must be
  most honest becomes honest; the shipped route already is (`LedgerView.swift:657-669,695-704`).
  **Cost:** low (a notice slot on the redesign Home surface, or the failure rendered inline on
  `FulfillScreen` the way `FulfillSheet` already does). **New.**

- **F2 · high · `HomeView.swift:1098-1103` + `:859-865` · Q5 · the Day-7/10 carried alert card is
  a dead control in Release.** The alert card is wrapped in a `Button` that sets
  `isPresentingDebtSettle = true` (`:1099-1101`) in `recordSection`, which is outside every
  `REDESIGN_ENABLED` fence (verified: the enclosing fence closes at `:954`). The only
  `navigationDestination(isPresented: $isPresentingDebtSettle)` is inside
  `#if REDESIGN_ENABLED` (`:859-865`), and its `#else` is empty by design ("Release: nothing, as
  today"). **The member experiences:** on today's TestFlight build, the card that announces a
  carried fitness obligation is tappable and does nothing. **Fixed:** removes a dead tap from the
  one card that reports a live obligation. **Cost:** trivial (draw the card non-interactive in the
  Release branch, as `.carried`/`.settled` already are — `:1097-1098` notes only
  `showCarriedAlert` carries an `onClick`). **New.**

- **F3 · high · `RedesignDebtSettleFlow.swift:27` + `ObligationScreens.swift:225-253` · Q5, Q2 ·
  the settle-the-debt decision decides nothing.** `continueAction: { _ in dismiss() }` — the
  `Choice` the deck settles on is discarded, and the file's own header states the reason (FD-6 is
  founder-gated, and the pin `test_theDebtSettleFlowWritesNothingOnEitherChoice` holds it there).
  **The member experiences:** a screen headed "Choose how to settle it.", a deliberate swipe
  between "Carry it forward" and "Give instead", a "Continue" — and Home exactly as it was.
  **Fixed:** the surface either does what it says or does not ask; a choice that is recorded
  nowhere is the one shape this brand's law cannot carry. **Cost:** medium, and gated — FD-6 is
  the decision, not the code. **New (the FD is known; that the screen ships as a no-op at C7 is
  the finding).**

- **F4 · high · `SessionService.swift:261-265` + `SetupFlowView.swift:116-123` +
  `CopyBank.swift:1873` · Q5, Q3 · the obligation gate refuses a session in silence.**
  `canStartSession` sets `lastStartRefusal = .obligationOutstanding` and returns false; grep finds
  **no reader of `lastStartRefusal` anywhere outside `SessionService`** (verified).
  `commitAndStartSession` discards the `@discardableResult` and `dismiss()`es unconditionally
  (`SetupFlowView.swift:109-123`). The sentence written for this exact moment —
  `CopyBank.Obligation.refusalNotice`, "Your Tithe is due. Reclaiming starts again once you move
  it." — has **no production call site** (grep: `CopyBank.swift:1873` and two test assertions
  only, verified). **The member experiences:** they pick apps, set a duration, tap to start, the
  sheet closes, and Home is unchanged, with no explanation. **Fixed:** the teeth the whole surface
  rests on become legible; `obLapsed` already promises the member this rule exists
  (`ObligationScreens.swift:124`). **Cost:** low (surface the existing string; no new copy).
  **New.** (`refusalNotice` also carries the "due"/"owed" collision PC-14 already covers.)

- **F5 · medium · `ObligationScreens.swift:492-543` + `TitheGroundScreen.swift:98-127` +
  `RedesignLedgerFlow.swift:51-66` · Q8, Q3 · the artefact truncates, and its empty state has no
  sentence.** `LedgerScreen` lays its rows in a plain `VStack` inside `TitheGroundScreen`, which
  contains **no `ScrollView`** (verified by grep over the primitive). The prototype's fixture is
  five rows (`:587-593`); `RedesignObligationMapping.ledgerRows` flattens the member's entire
  history (`:30-40`). At `TitheFactCell`'s tile geometry (16pt padding each side + a 22.44/19.6
  line pair + a 9pt row gap ≈ 87pt a row, `TitheFactCell.swift:221-240`) roughly six rows fit
  between `contentTop: .standard` and the CTA — *inferred* arithmetic, not measured on device.
  Separately, `showsShippedView` returns `isUnreadable` alone (`:72-74`), so a genuinely empty
  ledger renders `LedgerScreen(rows: [])` — the headline "Every Tithe." over nothing, with
  `CopyBank.Ledger.empty` ("Your tithes will appear here.", `CopyBank.swift:366`) reachable only
  on the shipped route. **The member experiences:** a long-tenured member's record stops at the
  sixth row with no way to reach the rest; a new member's ledger reads as a broken screen rather
  than an empty one. **Fixed:** the one artefact on this surface survives tenure — the
  precondition for PC-11 being worth building. **Cost:** low (a scroll container; the empty
  sentence is an existing string). **New; adjacent to PC-11, not covered by it.**

- **F6 · medium · `ObPendingScreen.swift:115-122` + `RedesignHomeFlow.swift:136-143` vs
  `HomeView.swift:1027-1044` · Q5, Q9 · the pending surface drops the capability line and the
  attest hatch.** The shipped `HomeStatusHero` shows `CopyBank.Obligation.capabilityLine` (e.g.
  "Your bank disconnected.") and a "Confirm on my word" secondary whenever the last check returned
  a non-available capability (`HomeView.swift:1030-1040`). `ObPendingScreen` takes three strings
  and a `done` closure — no capability parameter, no secondary control (verified) — and states
  flatly "Your bank confirms within two business days, and only then does it read as verified."
  On `.itemDisconnected` / `.notConsented` / `.noDestination` that sentence describes something
  that cannot happen. **The member experiences:** a claim that sits pending for seven days with no
  stated reason and no way out, then lapses. **Fixed:** the redesign's strongest refusal
  ("Verified — Not yet") stops being a promise the witness cannot keep. **Cost:** low-medium (pass
  the capability through; the secondary's copy is the shipped `attestCTA`; a capability sentence
  on this node would be founder copy — a **P-item**). **New.**

- **F7 · medium · `ObligationPolicy.swift:63-65` + `ObligationScreens.swift:426-454` +
  `CopyBank.swift:1866,1869` · Q1, Q6 · the 7-day clock is invisible until it has passed.**
  `windowCloses` is `triggeredAt + 7 days` — "measured from the moment incurred. The member's
  claim extends nothing." The only two member-facing strings that name seven days are the charity
  instruction (`giveInstruction`) and `lapsedLine`, i.e. *after* the window closed. `fulfill`'s
  own copy carries amount, destination and the check footnote — no deadline (verified). A member
  who claims on day six gets one day of witnessing; one who claims on day one gets six; neither is
  told. **The member experiences:** the rule that decides whether their claim is honoured is
  learned only by losing it. **Fixed:** the largest evidenced lever in the rubric (the cue, "by
  when") lands on the one screen where it is load-bearing. **Cost:** low engineering, but the line
  is **founder copy (P-item)**, and stating a deadline on a money surface wants a legal read.
  **New.**

- **F8 · medium · `RedesignExitChain.swift:99-117` + `ConsequenceConfirmationView.swift:17-19,
  67-72,89-92` + `TithePillButton.swift` (no haptic) · Q10, Q7 · the calm ending covers two of
  four cases, and no terminal here acknowledges anything.** `consequenceNodeApplies` is true only
  for `(.future,.owed)` and `(.cause,.completed)`; everything else keeps the shipped view
  (FD-38) — in practice the live fallback is a charity donation that did not complete inside the
  five-minute timeout (`ConsequenceService.swift:71`), which lands on a 64pt `clock.fill`, the
  headline "not completed." and a `Task.sleep(3.5s)` that dismisses the screen out from under the
  member (`:89-92`). On the redesign side, `TithePillButton` fires no haptic (grep, verified), so
  every "Done" on `conseqCompleted`, `conseqExpired`, `conseqConfirm`, `obPending` and `ledger` is
  silent, and the shipped tone at the money moment (`playConsequenceAcknowledged()`, `:71`) is not
  carried over. **The member experiences:** the ending they remember is either taken away on a
  timer or registers as nothing at all. **Fixed:** the peak-end screen belongs to the member, and
  every act gets the non-verbal acknowledgement Fogg's mechanism asks for. **Cost:** trivial for
  the haptic; low for removing the auto-dismiss; medium for a redesign draw of the two uncovered
  outcomes (**FD**, alongside FD-38). **New** (the haptic half is the same class as PC-9, which is
  scoped to Worthy Habits and does not reach this surface).

## Proposed changes (new findings only)

- **S5-a (F1) · eng, small plan.** Render `obligationNotice` in the redesign Home branch, or hold
  `RedesignFulfillFlow` open and draw the `SettleResult` failure inline the way `FulfillSheet`
  already does. No money-path symbol changes; existing strings. *(This one first — it is the only
  finding here where the member is not told that their money did not move.)*
- **S5-b (F2) · eng, trivial.** Make the Day-7/10 alert card non-interactive in the Release
  branch, matching `.carried`/`.settled`.
- **S5-c (F4) · eng + P-item.** Give `lastStartRefusal` a reader and surface
  `CopyBank.Obligation.refusalNotice` at the refused start. The string exists; whether it survives
  the "due"/"owed" review is PC-14's question.
- **S5-d (F5) · eng, low.** Put `LedgerScreen`'s rows in a scroll container; branch a genuinely
  empty ledger onto `CopyBank.Ledger.empty` rather than a bare headline. Precondition for PC-11.
- **S5-e (F6) · eng + P-item.** Pass `WitnessCapability` into `ObPendingScreen`; render the
  shipped `capabilityLine` and the shipped `attestCTA` where the witness cannot operate.
- **S5-f (F7) · P-item, then plan.** One line on `fulfill` naming the close of the window.
- **S5-g (F8) · FD + eng.** Decide the two uncovered (method, outcome) terminals; remove the
  3.5s auto-dismiss from the fallback; add `TitheHaptics` on this surface's Done controls.
- **S5-h (F3) · FD-6.** Nothing to build until FD-6 is ruled; until then, the founder should know
  `obDebtSettle` ships at C7 as a screen that records no choice.
- **Routed, not proposed:** `ReceiptView.swift:109` headlines "What you owe." against the
  2026-08-28 "owed" ban that `CopyBank.swift:924` cites — **founder copy**, and it belongs with
  PC-14's pass over the same class.

## Not verified

- **The row arithmetic in F5** (≈ six rows before truncation) is computed from token values, not
  measured in the simulator. The absence of a `ScrollView` is verified; the exact cut-off is not.
- **Whether `(.future,.completed)` is reachable at all.** `RedesignExitChain.swift:95-98` asserts a
  Future exit ends `.confirmed(.owed)` under the witness model; I did not trace
  `ConsequenceService`'s outcome writers far enough to confirm the `.completed` arm is dead. If it
  is live, F8's fallback also covers a real savings transfer.
- **A lapse asymmetry I could not settle.** `ObligationPolicy.lapse` clears `claimedAt`
  (`:143-145`), so an already-lapsed record re-reads as `.outstanding`; `runWitnessMaintenance`
  applies it only `where record.method == .future` (`SettlementService.swift:298`). Read
  literally, `obLapsed` is transient for a savings obligation and permanent for a charity one.
  This is money-path code — **stated as an observation for the payments lane, not a proposal.**
- **`ObPendingScreen`'s "two business days"** is a factual claim about the member's bank. I did not
  find the code that makes it true or false.
- **`TitheSwipeDeck` is drag-only** (`SessionLoopContentBlocks.swift:200-211`) — no adjustable
  action, no tap target on the inactive card. Whether a VoiceOver member can reach "Give instead"
  on `obDebtSettle` needs the a11y lane, not this pass.
- **Nothing was run.** No build, no simulator, no screenshot diff — per the brief.
