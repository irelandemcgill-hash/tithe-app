# Worthy Habits — three-question test

**Slice:** 158 strings · **Fail:** 13 · **Exempt:** 0 · **A11Y:** 1 · **Pass:** 144

Counting rules used, so the controller can re-add them: the four lines FD-85 already ruled on are
counted where FD-85 put them — `habitsSub` and `habitsFootnote` in **Fail**, `habitsTitle` in
**Pass** as a KEEP (marginal) — and are listed below for completeness only, not re-litigated.
"Rest day" is NOT in this slice (see §Notes). Where a failure is a pair of lines saying the same
thing on one screen, **one** of the pair is counted as the failure, not both. No legal, consent,
compliance or permission-rationale string appears anywhere in this slice, so **Exempt is honestly
zero**, not unexamined.

The slice is mostly clean. 144 of 158 pass, and the great majority pass on test 2 — the habit
labels, the tenure figures, the counts, the marked/added states, the category names. Every
failure below is prose, and all but one sits in one of three places: the quiz subs, the bind
screen, and the "write your own" chain.

## Failures

### The values quiz (`HabitsScreens.swift`)

| string | constant + file:line | fails | why | recommendation |
| --- | --- | --- | --- | --- |
| Name it plainly. It shapes what's proposed. | `Copy.weighsSub`, `Tithe/Screens/Redesign/HabitsScreens.swift:1487` (drawn `:186-192`) | 1, 2; marginal 3 | Clause 2 restates step 1's own mechanic ("Your habits are drawn from these.", `:1484`) one screen later, and clause 1 asks the member to *name* something on a screen whose only affordance is a grid of seven pre-written chips (`HabitsFixture.weighs`, `HabitsContentBlocks.swift:38`) — there is nothing to name. | **REWRITE** (intent: if this step shapes the proposal differently from step 1, say how; otherwise the step needs no sub) |
| How much practice you want to hold. | `Copy.paceSub`, `HabitsScreens.swift:1490` (drawn `:374-395`) | 1, 2, 3 | It defines "pace" directly above three rows that already define it in the member's own terms — "Gentle / A few small things. / 4 habits", "Moderate / A steady rhythm. / 5 habits", "Ambitious / A full practice. / 6 habits" (`HabitsContentBlocks.swift:55-57`). The headline "Your pace." (`:1489`) carries the orientation. | **CUT** |

### The proposal (`HabitsScreens.swift`)

| string | constant + file:line | fails | why | recommendation |
| --- | --- | --- | --- | --- |
| Keep what fits. Swap what doesn't. | `Copy.proposalSub`, `HabitsScreens.swift:1500` (drawn `:436`) | 1, 2, 3 | It is a caption of the two controls already on the screen: every row carries a "Swap" button (`:496-503`) and the CTA reads "Keep these" (`:1501`). The footnote "Yours to change any time." (`:1502`) carries the one thing the controls do not say, and it stays. | **CUT** |

### The habits view (`HabitsScreens.swift`) — FD-85, listed not re-litigated

| string | constant + file:line | fails | why | recommendation |
| --- | --- | --- | --- | --- |
| Small, repeatable actions that compound. | `Copy.habitsSub`, `HabitsScreens.swift:1508` | 1, 2, 3 | FD-85 (a). Definition, to a member who has just chosen five. | **CUT** (founder's own ruling) |
| Marked on your word. Never verified. | `Copy.habitsFootnote`, `HabitsScreens.swift:1510` | 3 on repeat | FD-85 (b). See §Policy lines — the family is larger than the three variants FD-85 names. | **DEDUPE** (Clarity; hold screen; **and** `customNote` + `bindFacts` below) |

### Habits in the terms — `habBind` (`HabitsScreens.swift:784-818`)

This screen states two of its own four facts twice, in one scroll, with nothing between them but
a toggle and a micro label. Confirmed against the prototype
(`scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/Tithe Habits.dc.html:170-200`),
where the sub, the fact table and the footnote are one column.

| string | constant + file:line | fails | why | recommendation |
| --- | --- | --- | --- | --- |
| The shield holds past the time until you've marked them. (Your Tithe stays exactly as you set it.) | `Copy.bindSub`, `HabitsScreens.swift:1573-1574` (drawn `:790`) | 3 on repeat | Sentence 1 is the same sentence as the fact row 12 lines below it — "When the time ends → The shield holds until you've marked all five." (`:1609`). Sentence 2 ("Your Tithe stays exactly as you set it.") is NOT a repeat and must survive whichever way this is resolved. | **DEDUPE** (against `Copy.bindFacts` row 2 on this same screen; the fact table is the more precise of the two — it says *five*) |
| You can end a session early at any time. The terms you\nset still apply. | `Copy.bindFootnote`, `HabitsScreens.swift:1588-1589` (drawn `:808-814`) | 3 on repeat | Verbatim in meaning with the fact row directly above the CTA — "If you end now → The terms you set apply, the same as any early exit." (`:1610`). The member reads the same sentence twice within ~60pt. | **DEDUPE** (against `Copy.bindFacts` row 3 on this same screen) |
| Only that you marked them. It never checks the act. | `Copy.bindFacts` "What Tithe sees", `HabitsScreens.swift:1611` | 3 on repeat | The fourth statement of the attestation policy on this one surface (see §Policy lines). It is the *best* of them — it is the only one that answers "what does Tithe see" while money is on the table — so it should probably be the one that survives here. | **DEDUPE** (attestation family; recommend this one wins on `habBind`) |

### The library sheet (`HabitsScreens.swift:1096-1183`)

| string | constant + file:line | fails | why | recommendation |
| --- | --- | --- | --- | --- |
| 22 habits, written small on purpose. | `Copy.librarySub`, `HabitsScreens.swift:1534` (drawn `:1114`) | 3 (second clause) | "22 habits" is legitimate scope for a sheet that scrolls (`:1151-1161`) and should stay. "written small on purpose" is the founder's own finding in another coat: it explains that the habits are small to a member reading twenty-two habits that are visibly small ("Read ten pages", "Clear one surface", `HabitsContentBlocks.swift:113,117`). | **REWRITE** (intent: keep the count as scope, drop the rationale) |
| Nothing here says it the way you would. | `Copy.writeYourOwnLine`, `HabitsScreens.swift:1536` (drawn `:1192-1195`) | 1, 2; marginal 3 | Genuinely close. It is the case for the control rather than the control ("Write your own" already says what happens), which makes it decoration by the letter of the test — but it is the one line that tells a member a habit may be worded arbitrarily, and it sits at the top of a list that might otherwise read as closed. | **KEEP (marginal)** |

### Write your own — `habCustom` (`HabitsScreens.swift:1262-1380`)

This screen says "in your own words" three times before the member reaches the field.

| string | constant + file:line | fails | why | recommendation |
| --- | --- | --- | --- | --- |
| Your own words | `Copy.customEyebrow`, `HabitsScreens.swift:1542` (drawn `:1264`) | 1 (duplicated), 2, 3 | The eyebrow and the headline directly beneath it ("Write your own.", `:1543`) are the same fact. Every other eyebrow in this file names something the headline does not — "The values quiz" over a question, "From your answers" over "Five habits, proposed.", "Optional" over "Put your habits in the terms." This one is the headline again, smaller. | **CUT** |
| Small enough to do today. Worded however you'd say it. | `Copy.customSub`, `HabitsScreens.swift:1544` (drawn `:1268`) | 3 (second clause) | Clause 1 is a real constraint a member cannot infer and must keep. Clause 2 is the third statement of "your own words" on one screen, after the eyebrow and the headline. | **REWRITE** (intent: keep the size constraint, drop the third restatement) |
| Tithe can hold this, but never check it. | `Copy.customNote`, `HabitsScreens.swift:1546` (drawn `:1316`) | 3 on repeat | A fifth variant of the attestation policy, in the same section as the other four. It may be a member's FIRST encounter with it if they enter via the library rather than the habits view, so this is an ordering question, not an obvious cut. | **DEDUPE** (attestation family — see §Policy lines) |

## Policy and mechanic lines on this surface (for the cross-surface dedupe)

**The attestation policy — five statements on this surface, not the three FD-85 names.** In the
order a member meets them on the ordinary route:

1. `Copy.habitsFootnote:1510` — "Marked on your word. Never verified." (habits view)
2. `Copy.customNote:1546` — "Tithe can hold this, but never check it." (write your own)
3. `Copy.bindFacts:1611` — "Only that you marked them. It never checks the act." (habBind)
4. `Copy.holdFootnote:1639` — "Marked on your word. Tithe never checks." (hold)
5. `Copy.liftedSub:1648` — "Five habits marked, on your word. Nothing redirected." (lifted)

Plus `ClarityScreen.swift`, which FD-85 already names and which is not in my slice. **Number 5
should not be counted as a repeat** — "Nothing redirected." is the member's money state at that
moment (test 2) and "on your word" is doing grammatical work inside it, not restating a policy.
That leaves four statements of one policy in one section, and the ruling FD-85 asks for needs to
cover four, not two.

**The "shield holds until marked" mechanic — four statements**, two of which are mutually
exclusive by construction and two of which are not:

- `Copy.inviteLine:1530` — "Optional. The shield holds until they're marked." (unbound habits view)
- `Copy.statusLine:1567` — "The shield holds past the time until all five are marked." (bound habits view)
  — exclusive with the line above (`showsStatusCell` / `showsInviteRow`, `:737-738`), so the member
  meets one, never both. Both pass locally.
- `Copy.bindSub:1573` and `Copy.bindFacts:1609` — **both on `habBind`, at once**. Filed as a failure above.

**Other mechanic lines that pass here and the controller should check elsewhere:**
`Copy.holdCeilingLine:1637` ("The shield lifts in 10 minutes either way." — FD-5; the single most
load-bearing line in the section), `Copy.bindFootnote:1588` / `Copy.bindFacts:1610` (early exit
costs nothing new), `Copy.bindStateOn/Off:1577-1578`, `Copy.proposalFootnote:1502` ("Yours to
change any time."), `Copy.unreadableSub:1660` ("Nothing is lost.").

## Notable passes (the lines doing the most work)

1. `Copy.holdCeilingLine:1637` — "The shield lifts in 10 minutes either way." Test 3, outright. A
   member staring at a held shield cannot infer a ceiling exists, and without it the screen reads
   as an open-ended hold.
2. `Copy.unreadableSub:1660` — "Nothing is lost. It just can't be shown yet." Test 3 on the one
   screen where a member's first thought is that their practice is gone.
3. `Copy.bindStateOff:1578` — "Off. Your Tithe holds the terms alone." Test 2, and it names what
   the OTHER half of the toggle means without a second sentence.
4. `Copy.gatedFootnote:1495` — "Choose at least one to continue." The only thing the blocked state
   adds (`:299-305`), and it is the reason the inert CTA is not a dead end.
5. `Copy.customPlaceholder:1545` — "Take a 10-minute walk". A placeholder that demonstrates the
   rule ("small enough to do today") instead of asserting it.

## Notes and uncertainties

1. **Eight shipped member-facing strings on this surface are in no slice of this audit.** P-16's
   cue strings — `Copy.cuePrompt` "When?" (`:1516`) and the five `Copy.cueOptions` (`:1517-1518`) —
   and P-18's rest-day strings — `Copy.restDayTitle` "Rest day" (`:1525`) and `Copy.restDayLine`
   "Today is not counted." (`:1526`). I grepped every slice in
   `.planning/audits/2026-09-16-copy-test-pass/slices/`; none carries them. My dispatch named "the
   cue screens" and "the rest day" as part of this slice, and FD-85 (c) rules on "Rest day" — so
   the ruling is being made on a string the pass never covered. They are late (FD-57 and FD-63
   both landed 2026-09-15, after the design drop), which is almost certainly why the register
   extract missed them. **They are not in my 158 and not in my fail count.** Flagging rather than
   smuggling them in.
2. **On the cue screen specifically**, the code already reports its own copy gap
   (`HabitsScreens.swift:1386-1393`): the screen carries P-16's strings "and NOTHING ELSE" — no
   eyebrow, no sub, and the own-words field has no placeholder because minting one would be new
   member-facing copy. Read against the three-question test that restraint is right, but a screen
   whose entire orientation is the word "When?" may fail test 1 for a member who arrived by long
   press. Worth the founder's eye, out of scope for my count.
3. **`paceSub` is my least certain CUT.** "want to hold" does carry an idea the rows do not —
   that the pace is an ongoing commitment rather than a one-session setting. I still judged it a
   fail because the three rows and their counts are the screen's actual answer, but if the founder
   reads it as the only line that makes the choice feel durable, KEEP (marginal) is defensible.
4. **The bind-screen duplications are the highest-value fix in this slice**, and they are cheaper
   than they look: the fact table is the more precise statement in both pairs, so the resolution is
   to thin the sub and the footnote, not to touch the table. That also leaves `habBind` with a
   shorter head block, which is the direction FD-81 pushed the habits view.
5. **I did not judge the empty state against the populated screen.** `Copy.emptySub:1653` ("The
   values quiz proposes a few. You keep what fits.") is judged in the EMPTY state, where it passes
   test 3 by telling the member what the CTA will do. Note it contains "You keep what fits.", which
   survives independently if `proposalSub` is cut — the two are not the same string and the cut of
   one does not orphan the other.
6. `Copy.unreadableSub`'s "lost" already carries a law-check flag in the register (winning/losing
   family, marked prototype-final, decision D-item). Not my remit, restated so it is not lost
   between passes.
7. **A11Y (1):** "Back" (`HabitsContentBlocks.swift:455`, `accessibilityLabel` on the chrome's back
   button, register status `derived (VoiceOver)`). The glyph is a drawn path with no text, so this
   restates nothing VoiceOver would otherwise read. Correct as it stands.
