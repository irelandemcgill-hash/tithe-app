# Home and obligation — three-question test

**Slice:** 123 strings · **Fail:** 5 · **Exempt:** 0 · **A11Y:** 0 · **Pass:** 118

This surface is mostly clean, and that is the honest read. It is the surface where money is
stated, and nearly every line on it is either a figure of the member's own state (test 2) or a
mechanic about when money moves, what is still open, or what an act commits them to (test 3).
The five failures below are the only lines that carry neither.

Judged in context: every screen file was opened and read as a whole screen, in the order the
member meets the lines. Where a line could be read as reassurance about money, I resolved in
favour of keeping it.

## Failures

### homeReclaimed — Home, just reclaimed (`HomeCommitFlowScreens.swift`)

| string | constant + file:line | fails | why | recommendation |
| --- | --- | --- | --- | --- |
| Finished at 21:22. | `HomeReclaimedScreen.subLine`, `Tithe/Screens/Redesign/HomeCommitFlowScreens.swift:76` | 1, 2, 3 (as shipped) | The parameter carries a fixture literal as its DEFAULT and the live route never overrides it — `RedesignHomeFlow.swift:187-198` passes `dateLabel`, `heroLine`, `reclaimedValueLabel`, `comparisonLabel`, `widgetValue`, `widgetLabel`, `notice`, and no `subLine` — so every member who finishes a session reads 21:22 as their own end time whatever the clock said. A line that states a fact about the member's own session, stating a fact that is not theirs, clears no test. | **REWRITE** — intent: the session's real end time from the record, and no line at all when there is no stamp (the screen's own `widget` already follows that rule at `:109`) |

### obOutstanding — Home, transfer outstanding (`HomeScreen.swift`)

| string | constant + file:line | fails | why | recommendation |
| --- | --- | --- | --- | --- |
| Complete the transfer you set. | `RedesignHomeScreen.Copy.completeTransferNote`, `Tithe/Screens/Redesign/HomeScreen.swift:1024` (drawn `:538`) | 1, 2, 3 | The card above it already reads `$25` (`:527`) / "to Future" (`:533`), and the pill immediately below it reads "Complete transfer" (`:543`). The sentence is the button in prose. What the card genuinely does NOT say is the part a member cannot infer — that the transfer has a deadline and that reclaiming is blocked until it moves; that fact appears only after it lapses, on `ObLapsedScreen.Copy.sub` (`ObligationScreens.swift:156`). | **REWRITE** — intent: replace the restatement with the fact the card omits (what stays blocked, or by when), not another naming of the button |

### fulfill, linked state (`ObligationScreens.swift`)

| string | constant + file:line | fails | why | recommendation |
| --- | --- | --- | --- | --- |
| Tithe watches for it to arrive. | `FulfillScreen.Copy.sub(for: .linked)`, `Tithe/Screens/Redesign/ObligationScreens.swift:484` (drawn `:403`) | 3 (and 1, 2) | The footnote two blocks below on the same screen — "Tithe checks once each time you open it. It cannot move the money for you." (`:471`, drawn `:422`) — states this mechanic, more precisely, and partly contradicts it: "watches" reads as continuous monitoring, and the footnote says the check happens only when the member opens the app. The weaker line carries no information the stronger one does not, and the two together leave the cadence ambiguous on a money screen. Note `CopyBank.Obligation.watchingLine` ("Tithe is watching for it.") is a third shipped sibling of the same claim. | **REWRITE** — intent: say what the check actually is, in step with the footnote, or let the footnote carry it alone |

### homeIdle — Home, default entry, Commit-Flow variant (`HomeIdleScreen.swift`)

| string | constant + file:line | fails | why | recommendation |
| --- | --- | --- | --- | --- |
| And what it's worth. | `HomeIdleScreen.Copy.subLine`, `Tithe/Screens/Redesign/HomeIdleScreen.swift:326` (drawn `:168`) | 1, 2, 3 | It completes the hero couplet and carries nothing operational: no figure, no amount, no mechanic. It is the second half of a proposition the member meets twice more as a real question — `CopyBank.SetTerms.heroBodyLine` ("What's your attention worth?", `CopyBank.swift`, SetTerms §16), where it is actionable, and Home's own empty headline "Start with what your attention is worth." (`HomeScreen.swift:1040`). Brand voice is honoured and it is still furniture. The hero line above it survives on its own. | **DEDUPE** — against the SetTerms hero body line (schedule-clarity / onboarding slice) and Home's own empty headline |

### homeFailure — Home, Screen Time access off (`HomeScreen.swift`)

| string | constant + file:line | fails | why | recommendation |
| --- | --- | --- | --- | --- |
| Tithe can't shield anything without it. | `RedesignHomeScreen.Copy.failureSub`, `Tithe/Screens/Redesign/HomeScreen.swift:1019` (drawn `:494`) | 1, 2, 3 | Third statement of one fact. The eyebrow directly above reads "Nothing is shielded" (`:1002`), the headline reads "Screen Time access is off." (`:1018`), and the pill reads "Restore access" (`:1020`). Stacking the state on the cause IS the statement of the dependency; the sentence names it a third time. This is the weakest of the five and I say so — if the controller wants to keep one line of explanation on a failure screen, keep this and cut nothing. | **CUT** |

### Considered and declined — KEEP (marginal)

Listed so the controller can see what I looked at and chose not to cut.

| string | constant + file:line | why it stands |
| --- | --- | --- |
| Decide\nwhere your\nattention goes. | `HomeIdleScreen.Copy.heroLine:324` | The screen's type anchor and it names the act the pill below performs. Headline naming the room. |
| Your time is still yours. | `RedesignHomeScreen.Copy.idleHeadline:1033` | States the idle state (nothing running, nothing shielded) in voice. Test 2, loosely but really. |
| Settled | `RedesignHomeScreen.Copy.settled:1037` | Sits under "reached Future" (`:1036`) and is close to it, but "reached Future" is the money arriving and "Settled" is the obligation closing — on a surface that distinguishes attested from verified, that gap is load-bearing. |
| Transfer pending | `ObPendingScreen.Copy.eyebrow:147` | The screen's status anchor above a figure; the cells below say "Verified / Not yet" but never name the state itself. |
| Move it into your savings. | `FulfillScreen.Copy.headline(.linked):477` | The instruction and the type anchor. See the truth note below about "savings". |
| Choose how to settle it. / Every Tithe. / Start with what your attention is worth. | `ObligationScreens.swift:259`, `:546`; `HomeScreen.swift:1040` | Headlines naming the room. The empty headline is judged in the EMPTY state, where it is the screen. |
| Thursday, Aug 28 | `HomeIdleScreen.dateLabel:42` | Orientation in time on a screen whose chrome hides the status bar. Data, not copy. |

## Policy and mechanic lines on this surface (for the cross-surface dedupe)

Each passes test 3 locally. Flagged because each states a policy or a mechanic that another
surface may already state.

- **"Future if ended early"** — `HomeScreen.swift:1029`, the active-session tile label. The
  early-exit stake mechanic in three words. Near-certainly restated on SetTerms' consequence line
  and on the session/exit screens.
- **"%@ to %@ if it ends early"** — `RedesignHomeMapping.Copy.upcomingNoteFormat:338`. The same
  mechanic on the upcoming cell. Different Home state, so not a within-surface duplicate, but the
  same proposition as the tile above and as SetTerms.
- **"It stays open until you move it. Reclaiming cannot start again until it does."** —
  `ObligationScreens.swift:156`. The blocking policy. `CopyBank.Obligation.refusalNotice` ("Your
  Tithe is due. Reclaiming starts again once you move it.", `CopyBank.swift` §Obligation) is the
  same policy, and it lands on Home as a notice (`HomeView.swift:911`). Two statements of one rule
  on two surfaces a member can hold at once.
- **"Tithe cannot see it arrive until the account is linked."** — `ObligationScreens.swift:485`.
  `CopyBank.Obligation.linkInstruction` ("Link the account you put it into, so Tithe can see it
  arrive.") is the same fact and is one of the six fix-plan-A Home notices
  (`HomeView.swift:1445`). Dedupe candidate across Home notice ↔ fulfill sub.
- **"Tithe checks once each time you open it. It cannot move the money for you."** —
  `ObligationScreens.swift:471`. The check cadence and the non-custody fact. Likely also stated in
  link consent / onboarding.
- **"Attested from your side now. Your bank confirms within two business days, and only then does
  it read as verified."** — `ObPendingScreen.swift:148`. The verification timeline. If the ledger
  or a receipt surface states the two-day window again, this is the one that should keep it.
- **"habits to mark before the shield lifts"** — `HomeScreen.swift:1001`. The habits deadline
  mechanic on Home; cross-surface with the habits slice.
- **"Stays open. No deadline changes." / "Settled now, to a cause of your choosing."** —
  `ObligationScreens.swift:275`, `:280`. What each settle option does.
- **"Your first session starts the count."** — `HomeScreen.swift:1041`. Empty-state mechanic,
  judged in the empty state.
- **"Keep it open, or settle it another way"** — `HomeScreen.swift:1046`. Names the two options
  behind a chevron; the chevron cannot.

## Notable passes (the lines doing the most work)

1. **"Attested from your side now. Your bank confirms within two business days, and only then does
   it read as verified."** (`ObPendingScreen.swift:148`) — the only place on the surface where the
   attested/verified gap and its timeline exist at all. The two cells below it ("Attested: Today
   9:22 PM" / "Verified: Not yet") cannot say "two business days."
2. **"Tithe checks once each time you open it. It cannot move the money for you."**
   (`ObligationScreens.swift:471`) — corrects the largest false assumption available on this
   surface, on the screen where the member is about to act.
3. **"It stays open until you move it. Reclaiming cannot start again until it does."**
   (`ObligationScreens.swift:156`) — the whole consequence, stated once, as fact, with no judgment
   and no colour.
4. **"Future if ended early"** (`HomeScreen.swift:1029`) — three words carrying the stake mechanic
   on a screen the redesign deliberately keeps calm.
5. **"habits to mark before the shield lifts"** (`HomeScreen.swift:1001`) — a count plus the
   deadline it runs against, with nothing that reads as owed.

## Notes and uncertainties

**1. The six money-failure notices are not rows in this slice.** The dispatch asked me to judge
them, so: the four strings fix plan A wires are `CopyBank.Obligation.withdrawnNotice`,
`.linkInstruction`, `.checkFailedNotice` and `.refusalNotice` (`CopyBank.swift` §Obligation),
written at `HomeView.swift:842, 911, 1443, 1445, 1447` and drawn by the six redesign captions
(`HomeScreen.swift:804`, `HomeIdleScreen.swift:294`, `HomeCommitFlowScreens.swift:308`,
`ObPendingScreen.swift:105`, `ObligationScreens.swift:102`). **All four pass test 3 outright** —
each says a thing the interface structurally cannot show (a bank reversed a transfer, a check did
not run, a start was refused). None appears as a row in `home-obligation.csv`, so none is counted
above. Two of them restate a fact a screen they can land on already carries: `linkInstruction` vs
the fulfill not-linked sub, and `refusalNotice` vs `obLapsed`'s sub. That is a dedupe question, not
a cut — the notice and the screen are not always seen together.

**2. Twelve rows are not sentences.** Rows 37–41 are interpolation fragments the register
generator extracted (`(m)`, `(appCount)`, `(hours) `, `(minutes) `,
`(day.string(from: claimedAt)) (clock)`); rows 52–57 are pluralisation nouns
(minute/minutes/hour/hours/app/apps); row 42 is the monogram fallback letter "T". I counted them as
passes — they are member data under test 2 — but they cannot meaningfully fail the test, and the
controller may want them excluded from the denominator. If excluded, the slice is 111 and the fail
rate is 5/111.

**3. A truth risk on the money path, reported not proposed.** `FulfillScreen.Copy.headline(.linked)`
hard-codes "savings" ("Move it into your savings.", `ObligationScreens.swift:477`) while the
destination can be something else — `ObPendingScreen`'s own header note records the ground-truth
destination as "Vanguard brokerage" (`ObPendingScreen.swift:18-21`), and `RedesignFulfillFlow`
resolves a real destination name for the rows drawn directly below the headline
(`RedesignFulfillFlow.swift:36-56`). The headline can therefore name a destination type the rows on
the same screen contradict. This is not a three-question-test failure and I am not proposing copy;
it is a money-path surface, so it is surfaced for the founder.

**4. A second fallback that asserts a fact.** `RedesignObligationMapping.fulfillRowValues`
(`:114-116`) falls back to the literal "Checking" for the From row when the source account record
is missing. Same class as note 3, smaller stakes.

**5. Status column.** Four rows carry `proposed` status rather than `final` (P-5 `carriedEyebrow`,
P-6 `Outstanding`, P-7 `Completed`/`Carried`, P-8 `Opened …`, plus the two plan-6 fallbacks
`Closed` and `Checking`). All pass the test; I judged the words as written, not the status.

**6. Confidence.** Failures 1–3 I hold firmly. Failure 4 ("And what it's worth.") is a judgment
call against a prototype line the founder has seen — I flag it because the founder's own first
finding was a prototype line, and because the same proposition appears twice more where it is
actionable. Failure 5 is the weakest of the five and I would not defend it hard.

**7. Not checked.** I did not run the simulator or capture screenshots; this is a read of the
shipping code against the slice. The `Finished at 21:22.` finding (failure 1) is a code-level
verification — parameter default plus the live call site — and would be trivially confirmed by a
`justReclaimed` capture on the live route if the controller wants a picture.
