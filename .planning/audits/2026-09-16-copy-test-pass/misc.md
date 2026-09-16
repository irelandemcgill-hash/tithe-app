# Misc (unclaimed rows) — three-question test

**Slice:** 52 strings · **Fail:** 3 · **Exempt:** 2 · **A11Y:** 4 · **Pass:** 43

> **Slice composition does not match the dispatch.** The dispatch described this slice as
> "shared primitives, alerts, notifications, widgets and the Live Activity, and any row whose
> file column is empty or points somewhere unusual." The CSV carries none of that except the
> shared primitives and two alerts. Every one of the 52 rows has a populated, resolvable
> `redesign file:line`; there are **no** unplaceable rows, and `grep -i` over
> `slices/misc.csv` returns **zero** notification, widget or Live Activity rows (they are in
> `home-obligation.csv`, `onboarding.csv` and `settings-profile-community.csv`, one each).
> **P-26 and P-27/FD-75 therefore have no target here** and are not argued.
>
> What the slice actually is: the pre-commit onboarding spine (manifesto beats, the four-step
> audit, the fitness branch, the fork, the Screen Time gate, bank-link choose) plus the
> Redesign component primitives and two integration flows. Groups below are by where the
> member meets the string, per the dispatch.

---

## Failures

### Manifesto beats — the "price" chain (`ProblemScreen.swift`, `ThesisScreen.swift`, `TaglineScreen.swift`)

| string | constant + file:line | fails | why | recommendation |
|---|---|---|---|---|
| "They set the price. You have been\npaying it." | `ProblemScreen.Copy.sub` — `Tithe/Screens/Redesign/ProblemScreen.swift:69` | 1, 2 — and 3 on repetition | Three consecutive statement screens run one metaphor: `ThesisScreen.swift:41` "Your attention has a price.", then this sub, then `TaglineScreen.swift:36` "With Tithe, you get to set the price." The thesis already established that attention has a price and the headline directly above this line (`:57`, "someone who profits when you stay") already establishes who set it and that the member has been paying. The sub restates its own headline in the previous screen's vocabulary; only the tagline's turn ("you get to set the price") adds a term. | **DEDUPE** — against `ThesisScreen.Copy.headline` (`ThesisScreen.swift:41`), two screens earlier, also in this slice. The tagline's turn survives either way. |

### Paywall alert (`RedesignPaywallFlow.swift`)

| string | constant + file:line | fails | why | recommendation |
|---|---|---|---|---|
| "something interrupted" | `RedesignPaywallFlow.Copy.alertTitle` — `Tithe/Screens/Redesign/Integration/RedesignPaywallFlow.swift:52` | 1, 2 — 3 outright | The title names no act and no state: it would fit any alert in the app. The state is carried entirely by the body, which is the bridge/StoreKit message (`RedesignPaywallFlowModel.swift:90`, `:94`, `:112` — the `.pending` and `.failed` payloads), so the title is the only line on a two-line surface that says nothing. It cannot be cut — `.alert(_:isPresented:)` requires a title — so this is a rewrite, not a cut. | **REWRITE** — intent: name which act did not complete (the trial did not start), still without fault or alarm. Shipped twin at `Screen13_Paywall.swift:126`; a rewrite changes both. |

### Paywall plan cards (`ConvergenceContentBlocks.swift`)

| string | constant + file:line | fails | why | recommendation |
|---|---|---|---|---|
| "Billed every month" | `RedesignPlan.note` (`.monthly`) — `Tithe/Components/Redesign/ConvergenceContentBlocks.swift:45` | 1, 2, 3 | The founder's definition pattern exactly. The card already reads "Monthly" (`:29`) with the price beside it (`TithePlanCard`, `:110-125`), and the screen's own footnote already states the binding terms in full — `PaywallScreen.swift:56`, "Fourteen days free. Then $9.99 a month, renewing until you cancel. Cancel any time in Settings." The line is a definition of the word above it. | **CUT** — but see the note below on the pair: the Annual note in the same slot does carry a figure, so cutting only this one leaves the two cards asymmetric. Founder's call whether the slot survives on one card. |

---

## Marginal — examined and kept

| string | constant + file:line | why it is close | recommendation |
|---|---|---|---|
| "Every app was\ndesigned by\nsomeone who\nprofits when\nyou stay." | `ProblemScreen.Copy.headline:57` | Clears neither 1 nor 2, and it is an argument rather than a mechanic — but it is the whole screen (headline + CTA only, `:17-45`), it is not a definition the member already holds, and it is the premise the rest of onboarding turns on. Cutting it deletes a beat, which is a product decision, not a copy edit. | **KEEP (marginal)** |
| "Your attention has a price." | `ThesisScreen.Copy.headline:41` | Same shape. First statement of the frame, so it is the occurrence that earns test 3; the repetition cost lands on the ProblemScreen sub above, not here. | **KEEP (marginal)** |
| "What gets shielded." | `RedesignAppSelectionFlow.Copy.pickerHeader:110` | Byte-identical to `AppSelectionScreen.Copy.headline:180` (onboarding slice) — but it renders on Apple's out-of-process `FamilyActivityPicker` sheet (`RedesignAppSelectionFlow.swift:36`), a surface with no Tithe chrome of any kind. It is the only thing naming the room there. Test 1. | **KEEP (marginal)** |
| "$6.67 a month, billed yearly" | `RedesignPlan.note` (`.annual`) — `:44` | Unlike its Monthly twin it supplies a figure that is not on the screen: the card shows $79.99 and the footnote shows $79.99 a year, so the monthly-equivalent is a derived number the member would have to compute. Carries the code's own staleness caveat (`:37-43`) if the live StoreKit price ever diverges from the $79.99 fallback. | **KEEP (marginal)** |

---

## Exempt — never recommend a cut

| string | constant + file:line | what it is |
|---|---|---|
| "Tithe needs Screen Time access to shield your time. Nothing is shielded until it is back on." | `GateScreenTimeScreen.Copy.sub` — `Tithe/Screens/Redesign/GateScreenTimeScreen.swift:114` | **EXEMPT (legal/compliance)** — Family Controls permission rationale. It would pass test 3 on its own merits anyway: the second sentence states a consequence (shields are inert, not merely paused) that nothing on the screen shows. |
| "Apple shows the list. Tithe only ever sees a count." | `RedesignAppSelectionFlow.Copy.pickerFooter` — `.../Integration/RedesignAppSelectionFlow.swift:111` | **EXEMPT (legal/compliance)** — a privacy representation about what data the app receives, made at the moment the member hands over their app list. Noted for the controller, *not* as a cut: it is verbatim identical to `AppSelectionScreen.Copy.chooseFootnote:183` (onboarding slice), which the member read one tap earlier. Both instances are the same representation and neither should be removed; the picker instance is the one in front of them while they actually select. |

---

## A11Y

| string | constant + file:line | judgement |
|---|---|---|
| "Checking for your transfer" | `RedesignFulfillFlow.swift:66` | **A11Y** — not redundant. It replaces "I've made the transfer" while the witness check is in flight; the sighted cue is opacity 0.5 plus `.disabled` (`:70-71`), which VoiceOver cannot read. Carries state nothing else announces. |
| "(name), (destination)" | `TithePathPanel` — `Tithe/Components/Redesign/SessionLoopContentBlocks.swift:438` | **A11Y** — the label itself is a faithful combination of the two visible texts, so it restates nothing wrongly. **But the element is incomplete:** the panel is a selectable row (`CommitFlowSessionScreens.swift:87-96`, `isSelected: path == selected`) whose only selection cue is a 9pt dot (`:424-428`), and it carries no `.isSelected` trait — so a chosen path and an unchosen one announce identically. Its sibling `TithePathCell` on ForkScreen does add the trait (`OnboardingContentBlocks.swift:234`). Copy is fine; the trait is the gap. |
| "Back" | `TitheSessionChrome` — `SessionLoopControls.swift:130` | **A11Y** — glyph-only button (`TitheBackGlyph`), no visible text to restate. Keep. Incidental: the same literal is hardcoded a second time at `CommitFlowSessionScreens.swift:74` rather than sharing a constant. |
| "Tithe" | `TitheMarkAccessibility.label` — `TitheMarkAccessibility.swift:49` | **A11Y** — applied only to wordmark/logo images (`SignInScreen.swift:189`, `:536`, and three component sites), never beside a visible "Tithe" text label, so it restates nothing. Matches the corpus's own `role="img" aria-label="Tithe"`. Keep. |

---

## Policy and mechanic lines on this surface (for the cross-surface dedupe)

Each of these states what the app will or will not do. All pass locally as first occurrences on
their own screen; the controller should check whether a later surface repeats them.

1. **"This sets where your Tithe goes. You can change it later."** — `ForkScreen.swift:128`.
   Two mechanics: what the path selection binds, and that it is reversible. The reversibility
   half is the likely repeat — check Settings / path-change surfaces.
2. **"This is what is carried if you step\naway early."** — `FitTargetScreen.swift:114`. The
   consequence mechanic. Check the Future-path amount screen (same `TitheAmountBlock` grammar)
   and the commit/terms surfaces for the same sentence; each path's first statement should
   survive.
3. **"Tithe needs Screen Time access to shield your time. Nothing is shielded until it is back
   on."** — `GateScreenTimeScreen.swift:114`. Exempt, but check for a duplicate rationale on the
   priming screen.
4. **"Apple shows the list. Tithe only ever sees a count."** — already confirmed duplicated
   verbatim across `RedesignAppSelectionFlow.swift:111` and `AppSelectionScreen.swift:183`.
   Exempt; flagged for the controller's ledger, not for cutting.
5. **"Fourteen days free. Then … renewing until you cancel. Cancel any time in Settings."** —
   `PaywallScreen.swift:56` (context, not a row in this slice). The binding subscription
   disclosure that makes the Monthly card's note redundant.

---

## Notable passes (the lines doing the most work)

1. **"This is what is carried if you step\naway early."** (`FitTargetScreen.swift:114`) — the
   strongest test-3 pass in the slice. A slider and a step figure cannot possibly tell the
   member what happens if they stop early. This is the line the whole fitness branch rests on.
2. **"Slide to commit" / "Release to commit"** (`SessionLoopControls.swift:330-331`) — the
   control is a track and a knob, and the code confirms a tap does nothing (`:305-311`). The
   idle label is the only thing that teaches the gesture; the armed label states the control's
   own state. Tests 3 and 2.
3. **"Four questions about where your attention\nalready goes."** (`AuditIntroScreen.swift:69`) —
   tells the member the length and subject of a flow whose end they cannot see. Test 3, and it
   is what makes "Skip the audit" an informed choice rather than a blind one.
4. **"Screen Time access was turned off."** (`GateScreenTimeScreen.swift:113`) — names the
   member's state in one clause, with no fault attached. Test 2, textbook.
5. **"All that apply."** (`AuditPlatformsScreen.swift:108`, `AuditCommitmentsScreen.swift:84`) —
   I expected the second occurrence to be a repetition failure and it is not.
   `TitheChoiceList` (multi) and `TitheSingleChoiceList` (single) render the **identical**
   `TitheChoiceRow` visual (`AuditContentBlocks.swift:68-96`, `:98-113`), and the member meets a
   single-select list in between (`FitGoalScreen.swift:30`). Nothing on either screen
   distinguishes multi from single, so this is the only disambiguator on each. Both pass test 3.

---

## Notes and uncertainties

- **The dispatch's slice description is wrong, not the CSV.** Worth correcting before the
  controller reconciles: whoever splits the surfaces should know that notifications, widgets and
  the Live Activity landed in the three surface slices, not here. If they were meant to be
  pulled out into `misc`, that pull did not happen and those strings are being judged as
  in-app copy inside other slices — which is the wrong standard for a lock screen.
- **The manifesto beats are the real question in this slice, and it is above my pay grade.**
  Applied literally, the three-question test cuts every statement screen in onboarding
  (`ProblemScreen`, `ThesisScreen`, `TaglineScreen`): none tells the member where they are or
  what their state is, and each is an argument rather than a mechanic. I have kept all three
  and filed only the one internal repetition, because I read "explain something I could not
  reasonably infer from the interface" as covering a premise the interface does not carry. If
  the founder reads test 3 more narrowly, this slice's fail count goes from 3 to 5 and the
  question becomes whether the manifesto survives — that is a product decision, not a copy
  audit's to make, and I flag it rather than take it.
- **"Billed every month" and its Annual twin are one design element, not two strings.** My CUT
  applies to the Monthly note alone on the test's merits. Cutting one of a two-card pair leaves
  an empty slot; the honest options are cut both (and let the footnote carry the terms) or keep
  both. I have not chosen for the founder.
- **Three labels for one act.** "Skip the audit" (`AuditIntroScreen.swift:71`), "Later"
  (`AuditPlatformsScreen.swift:110`) and "I'll do this later" (`LinkChooseScreen.swift:101`) are
  three spellings of *defer this step* inside one onboarding run. Each passes test 1 on its own
  screen so none is a failure, but it is a consistency question the controller may want to put
  to the founder alongside the register.
- **Ten instances of "Continue."** All pass test 1 and the repetition is consistency, not
  redundancy; I have not counted them as findings. Flagging only so the count of 43 passes is
  not read as a soft audit — roughly a quarter of this slice is one CTA label.
- **This slice is mostly clean.** 43 of 52 pass outright. The onboarding spine's copy is
  disciplined: nearly every string is a question naming a decision, a control label, or a
  mechanic the interface cannot show. The three failures are real but small, and two of them
  (the alert title, the Monthly note) are inherited shipped strings rather than redesign work.
- **Not checked:** I did not open the prototype nodes. Every judgement above is against the
  shipping Swift at the cited line, which is the standard the method doc sets, and the brief is
  explicit that prototype provenance is not a pass. Where the prototype would have mattered is
  the manifesto question, and that is a founder call regardless of what the node says.
