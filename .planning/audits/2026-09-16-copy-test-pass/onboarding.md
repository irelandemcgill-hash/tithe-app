# Onboarding and branch surfaces — three-question test

**Slice:** 181 strings · **Fail:** 4 · **Exempt:** 23 · **A11Y:** 9 · **Pass:** 145

Counting rule used (stated so the controller can re-bucket): a string is **Pass** if it clears
any one test, including near-misses I recommend `KEEP (marginal)`; **Exempt** only where the test
would otherwise cut it and it belongs to a protected family (consent, subscription/trial
disclosure, permission rationale); **A11Y** for every `accessibilityLabel` and `derived
(VoiceOver)` row. Near-misses are listed below the failures with their `KEEP (marginal)`
recommendation but counted as passes.

This slice is mostly clean. Four strings fail outright. That is not a soft verdict: this is the
surface where the member knows least, so lines that would be furniture later in the app are
carrying real weight here, and test 3 rewards exactly the kind of mechanic-stating copy this
surface is made of.

## Failures

### App selection (`AppSelectionScreen.swift`)

| string | constant + file:line | fails | why | recommendation |
| --- | --- | --- | --- | --- |
| You choose them from your own phone, in the next step. | `AppSelectionScreen.Copy.chooseSub` (appended half), `Tithe/Screens/Redesign/AppSelectionScreen.swift:182` | 1, 2, 3 | The pill directly beneath reads "Choose apps" (`:184`) and the footnote above it already carries the non-obvious half of the same fact, more precisely: "Apple shows the list. Tithe only ever sees a count." (`:183`). What is left is narration of a button the member is looking at. | **CUT** (the appended sentence only — `Copy.sub`, "These apps close while you reclaim.", stays) |
| Chosen one by one in the picker. | `AppSelectionScreen.Copy.appsNote`, `Tithe/Screens/Redesign/AppSelectionScreen.swift:188` | 1, 2, 3 | This note only renders in the `.set` state (`:92`), i.e. to a member who has just come back from the picker where they chose apps one by one. It defines the act they performed seconds ago. The founder's own example pattern. The sibling note on Categories (`:190`) does the opposite and is one of the best lines on the surface. | **CUT** |

### Permissions — Done step (`PermissionsScreen.swift`)

| string | constant + file:line | fails | why | recommendation |
| --- | --- | --- | --- | --- |
| Set the terms. Start reclaiming. | `PermissionsScreen.Copy.doneSub`, `Tithe/Screens/Redesign/PermissionsScreen.swift:794` | 1, 2, 3 | The primary button on the same screen is labelled "Set The Terms" (`Copy.doneCTA`, `:795`). The sub is the button read aloud as a sentence, with "Start reclaiming." added — which the headline "That's all" and the footnote "You can change any of this later in your profile." bracket without help. | **CUT** |

### Sign in — About panel (`SignInScreen.swift`)

| string | constant + file:line | fails | why | recommendation |
| --- | --- | --- | --- | --- |
| The world profits from your attention. It is time you did too. | `SignInScreen.Copy.aboutHeadline`, `Tithe/Screens/Redesign/SignInScreen.swift:446` | 1, 2, 3 | It names no room, states no state, and carries no mechanic — it is the pitch, and the manifesto two screens later makes the same argument at length and on purpose. Note the whole panel is unreachable: the file's own comment (`:397-400`) says the frame wires no visible trigger to `.about`, so nothing in the app opens it. | **CUT** (resolve the panel first — see Notes) |

## Near-misses I am not cutting

| string | constant + file:line | read | recommendation |
| --- | --- | --- | --- |
| Your time is your own again. | `CelebrationScreen.Copy.headline`, `CelebrationScreen.swift:76` | Fails 1 and 2. It is a rhetorical rendering of the member's new state rather than a fact, and the sub below it ("You start reclaiming tomorrow at 7.") does the informing. But it is the statement screen's only type anchor, and the house rule that acknowledgement is not celebration cuts the other way. Closest call on the surface. | **KEEP (marginal)** |
| Nothing is lost. | `PathConcreteScreen.Copy.headline`, `PathConcreteScreen.swift:53` | Reads as reassurance, but it states the one thing a member most fears and cannot infer: the Tithe is redirected, not forfeited. Already carried as a law-check item for "lost". | **KEEP (marginal)** |
| How it works. | `HowItWorksScreen.Copy.headline`, `HowItWorksScreen.swift:38` | Names the room and nothing else; the numbered list under it is self-evidently a how-it-works list. The most generic headline in the slice. | **KEEP (marginal)** |
| That's all | `PermissionsScreen.Copy.doneHeadline`, `PermissionsScreen.swift:793` | Test 2 read loosely — it states that the permission sequence is over, which the checklist below shows. Survives because the sub beneath it is the line being cut. | **KEEP (marginal)** |
| Your Tithe. | `TheDealScreen.Copy.headline`, `TheDealScreen.swift:58` | Names the subject of the cells beneath it. Orientation, and the type anchor. | **KEEP (marginal)** |
| For those who know / what their attention / is worth. | `ManifestoScreen.Copy` beat 1, `ManifestoScreen.swift:369` | Positioning, not mechanics — the one manifesto beat that states nothing the later beats do not. It is beat 1 of a dedicated, skippable screen. | **KEEP (marginal)** |
| What is this time worth to you? | `AmountFutureScreen.Copy.sub` (first sentence), `AmountFutureScreen.swift:48` | The second sentence ("Choose the amount that moves if you end early.") is a strong test-3 pass; the opening question is framing. Splitting a final two-sentence string for one rhetorical clause is not worth the churn. | **KEEP (marginal)** |
| Or use your email | `SignInScreen.Copy.orEmail`, `SignInScreen.swift:440` | A divider, not a control. It names the route the two fields below belong to, which the Apple button above makes nearly self-evident. | **KEEP (marginal)** |
| Wednesday, 14 August | `PermissionsScreen`, `PermissionsScreen.swift:504` | Set dressing inside the notification device mock. The mock is the explanation; stripping its furniture breaks the picture rather than tightening it. | **KEEP (marginal)** |

## Policy and mechanic lines on this surface (for the cross-surface dedupe)

Named here because the controller, not I, can see the second occurrence.

- **Shield scope.** "It closes only the apps you choose, for the time you set."
  (`PermissionsScreen.swift:771`) and "These apps close while you reclaim."
  (`AppSelectionScreen.swift:181`). Permissions comes first in the flow; App selection is the
  second statement of the same policy. Both pass locally; the permissions one is EXEMPT.
- **Screen Time privacy.** "Apple shows the list. Tithe only ever sees a count."
  (`AppSelectionScreen.swift:183`) and "Your information is confidential and protected by Apple.
  All of your information will stay on your iPhone." (`PermissionsScreen.swift:773`).
- **Tithe never moves money.** Stated **five** times across two screens:
  `LinkConsentScreen.Copy.eyeTitle` (`:342`), `.eyeBody` (`:343`), `.rewindBody` ("We cannot move
  your money", `:345`), `LinkCompleteScreen.Copy.sub` (`:80`, byte-identical to the eyeTitle) and
  `.footnote` ("It cannot move money on your behalf.", `:91`). All counsel-locked
  (`CopyBank.swift:1812/1815/1818/1848`). No cut recommended; flagged for counsel.
- **The early-exit consequence.** "Step away early and your Tithe moves."
  (`HowItWorksScreen.swift:42`) → "Twenty-five dollars leaves the feed and lands in your savings."
  (`PathConcreteScreen.swift:59`) → "You move it / Only if you end early"
  (`TheDealScreen.swift:75`) → "Choose the amount that moves if you end early."
  (`AmountFutureScreen.swift:48`). Four statements inside onboarding. Each adds something (the
  fact, the figure, who acts, the setting), so I passed all four — but this is the surface's
  densest repetition chain and worth a controller look.
- **Reversibility.** "You can change any of this later in your profile."
  (`PermissionsScreen.swift:796`) and "Change anything now or later."
  (`StartingScheduleScreen.swift:92`). Also "You can change it later." on the fork screen
  (`ForkScreen.swift:128`), which is outside my slice.
- **Notification policy.** "That is all Tithe will ever send you." and "No reminders. No
  encouragement. No streaks." (`PermissionsScreen.swift:778`, `:781`) — two statements of one
  policy on one step. Both EXEMPT as notification rationale; see the D6/D15 note below.
- **Subscription and trial.** `PaywallScreen` footnote (`:103`), `PaywallScreen.Copy.headline`
  (`:115`), `SignInScreen.Copy.aboutBody` (`:447`). Disclosure family, EXEMPT.
- **Shipped-elsewhere strings appearing here as illustration.** "Evening Wind Down Routine
  Starting Soon" and "This is the hour it profits you." (`PermissionsScreen.swift:536`, `:545`)
  are drawn inside the device mock but ship as real notification copy
  (`CopyBank.swift:997-998`) — a cut on the live surface would strand the mock, and vice versa.

## Notable passes (the lines doing the most work)

1. **"Every app in the category, including ones you install later."**
   (`AppSelectionScreen.swift:190`) — the one consequence of picking a category that Apple's own
   picker never shows. Pure test 3.
2. **"each time you reclaim"** (`AmountFutureScreen.swift:49`) — four words that turn the figure
   above it from a total into a rate. Without it the dollar amount is ambiguous in the worst
   possible direction.
3. **"I will move the money myself when a Tithe is due." / "Agreed"**
   (`LinkCompleteScreen.swift:83`, `:90`) — names the commitment and states that the member made
   it. Tests 3 and 2 on one row.
4. **"A draft, based on what you told us. Change anything now or later."**
   (`StartingScheduleScreen.swift:92`) — tells the member the three authoritative-looking rows in
   front of them are provisional and theirs to change. Nothing on the screen shows that.
5. **"You start reclaiming tomorrow at 7."** (`CelebrationScreen.swift:77`) — the only line on the
   final onboarding screen that says what actually happens next, and it correctly disappears
   when there is no draft (`:56`) rather than showing a placeholder.

## Notes and uncertainties

- **The manifesto is the big judgment call, and it is the founder's, not mine.** Twelve of my 145
  passes are manifesto beats (`ManifestoScreen.swift:369-393`). A strict reading of the test cuts
  all twelve: they name no room and state no member state. I passed them on test 3 — the member
  holds none of this argument on screen one, the screen is dedicated and skippable, and beats 4-5
  ("You name the price." / "You decide where the value goes." / "Your future. Your fitness. A
  cause you believe in.") preview the amount mechanic and the three paths before any screen shows
  them. If the controller reads test 3 as strictly "inferable from *this interface*", the
  manifesto is the largest cut available on this surface. Flagging rather than deciding.
- **The About panel is dead.** `SignInScreen.Copy.aboutHeadline` and `.aboutBody` render on a view
  no tap target reaches; the file says the prototype wires none either (`:397-400`). Two register
  strings with final status describe a screen a member cannot open. Resolve the panel before
  resolving the copy — my CUT on the headline is contingent on the panel shipping at all.
- **A live compliance defect I am not allowed to cut and should not bury.**
  `PermissionsScreen.Copy.step3Footnote` (`:822`), "Tithe reads step count and active minutes.
  Nothing else.", is flagged by that file's own header (`:91-96`) as a D8 ruling the drop never
  incorporated: the app also reads calories and workouts, so "Nothing else." is false against
  shipped entitlements. Marked EXEMPT here (Health rationale) — but it is wrong, and this copy
  pass is a reasonable moment to surface it again.
- **A second unincorporated ruling on the same screen.** `Copy.step2Headline/Sub/Footnote`
  (`:809-813`) render the STEPS-fallback register that D6/D15 ruled against
  (`PermissionsScreen.swift:83-90`). Also EXEMPT. If that ruling lands, the notification-policy
  duplication I flagged above may resolve itself.
- **"$25" appears before the member sets an amount.** `PathConcreteScreen.Copy.sub` (`:59`, `:61`)
  and `TheDealScreen.Copy.dealCells` (`:74`, `:80`) both state twenty-five dollars, but the amount
  picker (`AmountFutureScreen`) comes later in the flow. That is a truth question, not a
  copy-test question, and I did not score it — but a member who then picks $50 has been shown a
  number that was never theirs.
- **AmountFuture and AmountCause double-count.** Rows 3-6 and 7-11 of the slice are four
  byte-identical strings rendered by two screens (`AmountFutureScreen.swift:39-50` and `:66-73`).
  A member on the Future branch never sees the Cause screen and vice versa, so this is not
  repetition to any member. The slice's 181 counts eight strings where a member meets four.
- **Cutting "Chosen one by one in the picker." leaves the rows asymmetric** — Apps with no note,
  Categories with one. That is correct: the Categories note carries a fact, the Apps note does
  not, and the house rule is to change the layout rather than keep copy to fill it.
- **Three screens in this slice are counsel-locked in whole or in part** (`LinkConsentScreen`,
  `LinkCompleteScreen`, `LinkCheckingScreen`'s credential sentence) and I recommended no cut on
  any of them. `LinkCompleteScreen.Copy.sub` is byte-identical to `LinkConsentScreen.Copy.eyeTitle`
  two screens earlier in the same branch — the clearest exact duplicate in the slice, marked
  EXEMPT rather than DEDUPE precisely because both are counsel-locked
  (`CopyBank.swift:1812`). It is the one repetition here worth putting in front of counsel.
- Read-only pass. No code, register row, or document was changed.
