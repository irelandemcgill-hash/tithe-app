# Session loop and shield — three-question test

**Slice:** 116 strings · **Fail:** 5 · **Exempt:** 0 · **A11Y:** 11 · **Pass:** 100

This surface is mostly clean. It is the slice where the test has the least to find, and the
reason is structural: nearly every string here is either a figure stating the member's own
state (test 2), a control label naming the act it performs (test 1), or a consequence
mechanic the member could not deduce (test 3). The exit chain in particular is almost
entirely test-3 lines, and they are the best copy in the slice.

Five strings clear none of the three. Four of them sit in the same place in their screens —
the headline or caption slot — and each is a rhetorical frame standing where a label or an
orientation line should be.

**Verification status.** Every row below was read at its `file:line` with the surrounding
view (*verified-in-code*). Live-wiring was traced to the integration flows
(`RedesignSetupFlow.swift`, `RedesignExitChain.swift`, `RedesignShieldFlow.swift`,
`RedesignTerminalFlow.swift`) and to `DebugScreenRouter.swift` — three screens in this slice
reach no live flow yet, and that is recorded per finding rather than assumed either way.
The prototype was consulted for one finding (`Tithe Shield.dc.html:98`) and the binding is
quoted.

## Failures

### commitUnlock — the first exit gate (`CommitFlowSessionScreens.swift`)

| string | constant + file:line | fails | why | recommendation |
|---|---|---|---|---|
| This is what keeping\nit up looks like. | `CommitUnlockScreen.Copy.headline`, `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:562` | 1, 2, 3 | The two stat tiles 26pt below it are labelled "A month of this" and "A year of this" (`:563-564`) — they already say the figures are what keeping it up looks like — and the consistency line below them says it a third time. The headline is a caption for tiles that caption themselves. | **REWRITE** (intent: let the headline carry what the tiles cannot — that this is a gate on the way out, not a projection caption) |

Live-wired: `RedesignExitChain.unlock` (`RedesignExitChain.swift:22-38`). The screen's other
five strings all pass; "Reclaimed so far" is a genuine figure label and the two tile labels
are the screen's real information.

### conseqActive — the carried obligation, open state (`ConsequenceScreens.swift`)

| string | constant + file:line | fails | why | recommendation |
|---|---|---|---|---|
| The movement is open. | `ConsequenceCarriedScreen.Copy.headline(for: .open)`, `Tithe/Screens/Redesign/ConsequenceScreens.swift:109` | 1, 2, 3 | The eyebrow directly above it reads "Carried" (`:104`) and the window line inside the block below reads "2 days remaining" (`:118`). The headline states strictly less than the line under it — "open" with no figure, where the window line gives the figure. | **REWRITE** (intent: say where this obligation came from, which no line on the screen says) |

The expired variant of the same headline, "The two days passed." (`:110`), **passes** and the
contrast is the argument: it names the length of the window that "Closed" does not, so it
earns its slot where the open variant does not. Cutting the open headline outright would
leave the screen headless, hence REWRITE.

### exitPending — the second exit gate (`SessionExitScreens.swift`)

| string | constant + file:line | fails | why | recommendation |
|---|---|---|---|---|
| What will you spend it on? | `ExitPendingScreen.Copy.headline`, `Tithe/Screens/Redesign/SessionExitScreens.swift:98` | 1, 2, 3 | The hero figure above it and its "still yours" label carry the state; "Keep going" and "Hold to step away" below carry the choice and the gesture. The question adds no orientation, no state and no mechanic — it is a rhetorical device asking the member to imagine an alternative. | **REWRITE** (intent: name the decision this gate is asking for, *without* naming the amount — the chain's money gate is deliberately one screen later) |

Live-wired: `RedesignExitChain.pending` (`RedesignExitChain.swift:42-48`). **CUT is also
viable** — figure + "still yours" + the two controls is a complete and calm screen — but it
would leave the gate with no type anchor, which is a founder call, not mine. See the first
uncertainty below: this is the finding I am least confident is a defect rather than a
deliberate friction device.

### sessionSetup — the terms screen (`SessionSetupScreen.swift`)

| string | constant + file:line | fails | why | recommendation |
|---|---|---|---|---|
| What's your attention worth? | `SessionSetupScreen.Copy.amountNote`, `Tithe/Screens/Redesign/SessionSetupScreen.swift:326`; **shipped live** as `CopyBank.SetTerms.heroBodyLine`, `Tithe/Utilities/CopyBank.swift:1953` | 1, 2, 3 | It occupies the only caption slot under the Bold 62 amount figure (`:141-153`) and captions nothing. The consequence line lower on the same screen — "End early and $25 redirects to your Future." (`:343`) — already says what the amount is and when it moves. | **REWRITE** (intent: caption the figure with what the amount *is*, the way every other hero figure in this slice is captioned) |

The parallel is the strongest evidence here. Four hero figures in this slice carry a plain
label — "Reclaimed so far" (`CommitFlowSessionScreens.swift:550`), "still yours"
(`SessionExitScreens.swift:97`), "Your Tithe is due" (`SessionExitScreens.swift:178`),
"Reclaimed so far" again on unlock. The terms screen's figure is the one that gets a
question instead, and it is the figure the member is actively setting.

This is the **highest-reach** failure in the slice: the router-only `SessionSetupScreen` is
not live (`RedesignSetupFlow.swift:38` keeps the shipped `SessionSetupView` for this step,
per FD-34), but the identical string ships today through `CopyBank.SetTerms.heroBodyLine`,
so it reaches every member who sets terms.

### shieldEnded — the early-exit terminal (`ShieldPhaseScreens.swift`)

| string | constant + file:line | fails | why | recommendation |
|---|---|---|---|---|
| Back to shield | `ShieldEndedScreen.Copy.quietCTA`, `Tithe/Screens/Redesign/ShieldPhaseScreens.swift:292` | 1, 2, 3 | It names a destination the line directly above it says no longer exists: "Shields are down." (`:291`). In the prototype this button is bound to `{{ restore }}` (`Tithe Shield.dc.html:98`) — a phase reset for whoever was clicking through the prototype — where the *same visual slot* on the confirm phase is bound to `{{ backToShield }}` and reads "Stay in session" (`:129`). A prototype navigation affordance was transcribed as member copy. | **REWRITE** (intent: name where the control actually goes for a member — the shields are already down and the session is over) |

Not live-wired: `ShieldEndedScreen` is constructed only at `DebugScreenRouter.swift:623` and
in its own `#Preview`. So this is cheap to fix now and would be expensive to notice later.
The screen's other two strings are among the best in the slice.

## Policy and mechanic lines on this surface (for the cross-surface dedupe)

Each of these states what the app will or will not do. All pass locally; the controller owns
whether an earlier surface already said it.

1. **"Nothing moves unless you end early."** — `CommitReviewScreen.Copy.note`,
   `CommitFlowSessionScreens.swift:285`. Two screens upstream in the same linear flow
   (`RedesignSetupFlow.swift:38 → :42 → :54`), the shipped terms screen states
   "End early and $25 redirects to your Future."
   (`CopyBank.SetTerms.moneyConsequenceLine`, `CopyBank.swift:2000`). **I judged this a
   pass, not a dedupe**: the two are converses, and the review note rules out a fear the
   setup line leaves open — the setup line says money moves *if* you end early, the review
   note says it moves *only* then. Flagged so the controller can overrule with the wider view.
2. **"End early and $25 redirects to your Future."** — `SessionSetupScreen.Copy.consequence`,
   `SessionSetupScreen.swift:343`. The first statement of the money mechanic in the flow.
   Suspect the onboarding slice states it earlier still.
3. **"Nothing is settled until the target is reached."** — second sentence of
   `ConsequenceCarriedScreen.Copy.footnote(.open)`, `ConsequenceScreens.swift:126`. The
   carry mechanic is stated one screen upstream in this same slice, on the fitnessExit card
   ("Two days to deliver the\nmovement.", `SessionExitScreens.swift:338`). The footnote's
   *first* sentence ("Tithe reads this from Apple Health.") is unique and carries the string.
4. **"Two days to deliver the\nmovement."** — `FitnessExitScreen.Copy.cards`,
   `SessionExitScreens.swift:338`. First statement of the carry window at the decision point.
5. **"Shields are down. The transfer shows on Home once it is pending."** —
   `ShieldEndedScreen.Copy.note`, `ShieldPhaseScreens.swift:291`. Names a Home surface;
   suspect the home-obligation slice states the pending-transfer mechanic too.
6. **"Tithe is watching for it."** — `ConsequenceConfirmScreen.Copy.sub`,
   `ConsequenceScreens.swift:282`. States that the member need not come back and confirm.
7. **"Finished on its own. Nothing is due."** — `SessionCompleteScreen.Copy.sub`,
   `SessionExitScreens.swift:243`. States why this terminal costs nothing.

## Notable passes (the lines doing the most work)

1. **"left to reclaim"** (`ShieldScreen.Copy.clockCaption`, `CommitFlowSessionScreens.swift:416`)
   — the dial shows "1:12" and nothing else on the panel disambiguates elapsed from remaining.
   On a surface rendered *over another app*, with no navigation and no history, this three-word
   caption is the whole reading. Test 3 at its purest.
2. **"Hold to step away"** (`ExitPendingScreen.Copy.holdToStepAway`, `SessionExitScreens.swift:100`)
   — names the act and teaches the 900ms gesture in one line. A member who is told only
   "Step away" cannot operate the control.
3. **"Move it and step away"** (`ExitConfirmScreen.Copy.primaryCTA`, `SessionExitScreens.swift:185`)
   — discloses that one tap does two things, at the money gate, where that is exactly the
   fact a member must not be surprised by.
4. **"Finished on its own. Nothing is due."** (`SessionCompleteScreen.Copy.sub`, `:243`)
   — the one line separating "your session ended" from "you ended your session," which is the
   difference between owing nothing and owing the Tithe. Not inferable from a duration.
5. **"From your calendar"** (`SessionSetupScreen.Copy.suggestionEyebrow`, `SessionSetupScreen.swift:344`)
   — a member who does not know Tithe reads their calendar cannot work out where the
   suggestion came from. Provenance, four words.

Honourable mention: **"Take my Tithe"** (`ShieldConfirmScreen.Copy.confirmLabel`,
`ShieldPhaseScreens.swift:173`) names the act in the member's own vocabulary at the moment of
breaking, without judging it. It is the voice law working.

## Notes and uncertainties

**1. "What will you spend it on?" is my least certain failure.** It fails the letter of all
three tests and I have reported it that way. But the exit gate is where the product's theory
of change lives, and a question that makes a member pause and picture the alternative may be
the point of the screen rather than furniture on it. The founder's own brief warns that a
surface losing every sentence of character has failed the member differently, and this is the
sentence of character in the exit chain. If any string in this slice is exempted on
deliberate-friction grounds, it is this one. I did not manufacture the finding and I do not
want it applied mechanically.

**2. The OS shield's own copy is far more forgiving on test 3, and should be judged that way.**
`ShieldCopy.swift`'s strings render on top of another app, inside
`ManagedSettingsUI.ShieldConfiguration`'s fixed knobs — icon, title, subtitle, one button. The
member has no navigation, no history, no surrounding screen, and did not choose to be there.
"Infer from the interface" barely applies: there is almost no interface. None of these are
rows in my slice (they appear only as `shipped counterpart` citations), so they are outside my
counts, but judged in place all four pass comfortably: `title` "In session" (`:36`) is the only
orientation on the surface; `standardSubtitle` "Shielded until it is back on." (`:40`) is the
only mechanic; `fitnessSubtitle` (`:50-55`) is live state; `primaryButtonLabel` "Stay focused"
(`:122`) is the act. One small thing worth the founder's eye rather than a finding: the
referent of "it" in "until **it** is back on" is not fixed by anything else on that surface —
the app? the shield? the time? On any in-app screen the context would settle it; here nothing does.

**3. P-25 touched but not re-opened.** The corrected subtitle (`ShieldCopy.subtitle`, `:81-95`,
fix plan A row A14 / ruling A-7) is now honest: every non-running case falls back to
`standardSubtitle` rather than composing a live claim from a stale key. The title still reads
"In session" during a schedule window with no session — a test-2 falsity, not a test-3
redundancy — and the code says so at `:70-71`. Already with the founder as P-25 (proposed,
not final); noted here only to confirm the test touches it and that I did not re-file it.

**4. FD-34's $10/$500 rails are a truth problem the copy test cannot see.**
`SessionSetupScreen.Copy.rangeLow`/`rangeHigh` (`SessionSetupScreen.swift:328-329`) label the
slider "$10" to "$500" while the shipped cap is $200
(`CopyBank.SetTerms.rangeHighMoney`, `CopyBank.swift:1956`, CL-9). Both rows **pass** the
three-question test — they state the control's range, which is test 2 — and a reviewer applying
only this test would let them through. The register already carries this as FD-34 and the lane
keeps the shipped builder for the node, so nothing is owed here; recorded so the pass is not
mistaken for a clean bill.

**5. Three screens in this slice reach no live flow.** `SessionSetupScreen` (FD-34, superseded
by the shipped `SessionSetupView` at `RedesignSetupFlow.swift:38`), `ShieldConfirmScreen` and
`ShieldEndedScreen` are constructed only in `DebugScreenRouter.swift` (`:605-623`) and in
previews. Their strings are still register-final and still judged, and two of the five
failures live there — but the founder should know that fixing them costs nothing today and
that one of them (`SessionSetupScreen.Copy.amountNote`) has a live twin in `CopyBank` that
does reach members.

**6. One string, two moments: "Two hours. Reclaim them."** It is
`CommitReviewScreen.Copy.headline` (`CommitFlowSessionScreens.swift:284`), where it is an
instruction at the moment of committing, and `ShieldConfirmScreen.Copy.headline`
(`ShieldPhaseScreens.swift:172`), where the member is about to break the shield and the
imperative asks them to do the thing they are ending. I marked both **KEEP (marginal)** —
each states the session length, which is test 2 under the brief's own near-miss rule. Two
things to flag rather than cut: the intent inverts between the two uses, and on shieldConfirm
the string is a hardcoded literal with no duration parameter, so if that screen is ever wired
a member 1h12m into a two-hour session reads "Two hours" immediately after the shield panel
showed them "1:12 left to reclaim."

**7. "Deep Work is on your calendar, 9:00 AM to 11:30 AM." repeats its own eyebrow.**
(`SessionSetupScreen.Copy.suggestionText`, `SessionSetupScreen.swift:345`.) The eyebrow one
line above is "From your calendar"; the body then says "is on your calendar". I did **not**
count it as a failure — it states the member's real calendar event, which is test 2 — and the
repetition is a fixture artifact besides: `CopyBank.swift:1965-1969` records that the live
body is composed from `CalendarEventProxy` at the call site and names this exact literal as
"the kind of string §8 refuses to ship." Worth a sentence to whoever writes the live composer,
not a row.

**8. Two strings for one act on adjacent screens.** The shield panel's primary is "Stay
focused" (`CommitFlowSessionScreens.swift:417`); shieldConfirm's quiet CTA one step later is
"Stay in session" (`ShieldPhaseScreens.swift:174`). Both mean *do not break*. Not a
three-question failure — both name the act, test 1 — but the slice uses two vocabularies for
the same refusal at two adjacent moments, and `ShieldCopy.swift:120-122` records that
"Stay focused" was deliberately matched across the native and in-app shields for exactly this
reason. Consistency flag, founder's call.

**9. Derived values kept, marked.** "Length / 2h 30m" (`SessionSetupScreen.swift:336`, `:341`)
is arithmetic the member can do from "Starts 9:00 AM" and "Ends 11:30 AM" two rows above.
**KEEP (marginal)** — it states state, which the brief's near-miss rule passes outright, and
the design already treats it as derived by dimming its label (`labelDimmed: true`, `:206`).
Same call on "Closed" (`ConsequenceScreens.swift:119`), which overlaps the expired headline but
holds the state-machine slot that "2 days remaining" holds in the open state.

**10. Nothing in this slice is legal, consent, compliance or permission-rationale copy**, so
the exempt count is honestly zero rather than unexamined. The nearest candidate is "Tithe
reads this from Apple Health." (`ConsequenceScreens.swift:126`) — a data-provenance disclosure
on a results screen, not a HealthKit permission rationale. It passes test 3 on its own merits
and needed no exemption.
