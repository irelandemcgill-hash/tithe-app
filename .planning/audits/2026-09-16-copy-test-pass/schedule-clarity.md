# Schedule and Clarity — three-question test

**Slice:** 154 strings · **Fail:** 12 · **Exempt:** 3 · **A11Y:** 0 · **Pass:** 139

Mostly clean. The slice is dominated by figures, counts, day letters, event titles and time
formats — test 2 on every one of them — and the Schedule board in particular has almost nothing
to cut. The failures cluster in three places, all on Clarity: the two stat tiles under the lens
card, the insight stack, and the segment labels that name views the member cannot open.

Every judgement below was made with the screen file open (`ClarityScreen.swift`,
`ScheduleScreen.swift`, `AuditContentBlocks.swift`, `AuditNotedScreen.swift`) and, where the
shipped value differs from the fixture, against the live container
(`RedesignClarityTab.swift`, `RedesignScheduleMapping.swift`).

---

## Failures

### Clarity — the stat tiles (`ClarityScreen.swift`, `RedesignClarityMapping.swift`)

The two tiles sit 34pt below the lens card, on the same unbroken scroll as its hero figure.

| string | constant + file:line | fails | why | recommendation |
|---|---|---|---|---|
| `reclaimed all time` | `RedesignClarityScreen.Fixture.stats` · `Tithe/Screens/Redesign/ClarityScreen.swift:723` | 1, 2, 3 | The lens card 34pt above already reads "186h 40m / reclaimed all time" (`:621-622`). Live it is worse than a repeat: `RedesignClarityTab.swift:191` and `:201` both pass the same `allTimeSeconds` through `LedgerNarrative.formatDuration`, so the hero figure and this tile render the identical number under the identical words. The tile states nothing the member has not read on the same screen. | **CUT** (the tile; its figure goes with it) |
| `reclaimed all time` | `RedesignClarityMapping.stats` · `Tithe/Screens/Redesign/Integration/RedesignClarityMapping.swift:114` | 1, 2, 3 | Same string, the live source of the row above. | **CUT** |
| `redirected this week` | `RedesignClarityScreen.Fixture.stats` · `Tithe/Screens/Redesign/ClarityScreen.swift:722` | 3 (2 marginal) | "Redirected" is a fourth verb for a measure this screen already calls reclaimed twice. `RedesignClarityMapping.stats(weekFocusSeconds:allTimeFocusSeconds:)` (`:116-121`) formats BOTH tiles from the same quantity — focus-session seconds — differing only in window. The new verb implies a different measure and explains nothing; the member is left working out whether redirected and reclaimed are the same thing. It is also outside the sanctioned vocabulary (CLAUDE.md: Shielded, Reclaimed, Carried, Settled). | **REWRITE** (intent: the surface's own verb for the measure, the span doing the distinguishing) |
| `redirected this week` | `RedesignClarityMapping.stats` · `Tithe/Screens/Redesign/Integration/RedesignClarityMapping.swift:113` | 3 (2 marginal) | Same string, the live source of the row above. | **REWRITE** |

### Clarity — the insight block (`ClarityScreen.swift`)

Three headline/sub pairs stacked at 26pt (`:745-752`), each headline Bold 20 over a Roman sub.

| string | constant + file:line | fails | why | recommendation |
|---|---|---|---|---|
| `Your attention is clearest before noon.` | `RedesignClarityScreen.Fixture.insights` · `Tithe/Screens/Redesign/ClarityScreen.swift:700` | 3 (as written) | The figure beside it — "18h 34m reclaimed before noon this month." — measures WHEN the member reclaimed, not the quality of their attention. The headline's claim is not in the data under it, and `CopyBank.swift:539-541` states the rule this breaks in its own words: the headline "is a fact about the member's pattern, never a judgment". As a judgement of the person it also runs at the voice law (acknowledge the act, never judge the person). Clearing test 3 on an assertion the screen cannot support is not clearing it. | **REWRITE** (intent: state the measured pattern — when the reclaimed time actually lands — with no claim about attention) |
| `Your mornings stay yours more often than your evenings.` | `RedesignClarityScreen.Fixture.insights` · `Tithe/Screens/Redesign/ClarityScreen.swift:704` | 1, 2, 3 | Third of three stacked lines that deliver one finding — mornings hold, evenings do not — already made by `:700` ("clearest before noon") and implied by `:702` ("Instagram takes the most from your evenings"). By the time the member reaches it there is nothing left to learn. It is also the only headline whose own sub cannot support it: "9 of 10 mornings ran to the end." carries no evening figure, so the comparison is asserted, not shown. The block's own acceptance line is one insight maximum, which the live mapping honours (`RedesignClarityMapping.swift:126-129`) and this fixture does not. | **CUT** (whether its sub is promoted to the line or cut with it is founder-gated) |

### Clarity — segment labels with no control behind them (`ClarityScreen.swift`)

`subTabs` (`:454-464`), `scopes` (`:470-478`) and the lens chips (`:483-496`) are each a `ForEach`
of `Text` / `TitheMicroLabel`. No `Button`, no tap gesture, nothing. The live tab does not wire
them either — `RedesignClarityTab.swift:192-194` passes `Copy.activeScope` / `Copy.activeLens`
straight through with the note "the chips are the node's own static text". The ACTIVE label in
each pair passes test 1 (it names where the member is). The inactive one names a view that does
not exist.

| string | constant + file:line | fails | why | recommendation |
|---|---|---|---|---|
| `Days` | `RedesignClarityScreen.Copy.subTabs` · `Tithe/Screens/Redesign/ClarityScreen.swift:612` | 1, 2, 3 | The inactive sub-tab. Drawn at `inkFaintest` beside "The record" as though it were switchable; it cannot be opened, and nothing behind it exists. It orients the member to a room with no door. | **CUT** while the control is inert |
| `August` | `RedesignClarityScreen.Copy.scopes` · `Tithe/Screens/Redesign/ClarityScreen.swift:615` | 1, 2, 3 | The inactive scope, same reasoning. The active scope "All time" is what tells the member the figure's window; this one advertises a month view that is unreachable. | **CUT** while the control is inert |
| `August` | `RedesignClarityScreen.showsStandardTrack` · `Tithe/Screens/Redesign/ClarityScreen.swift:134` | 1, 2, 3 | The same literal, carried a second time inside the predicate that would reveal the standard track under Time + Month. Goes with the chip above; if the scope chip is cut, the predicate's arm is dead with it. | **CUT** with the row above |
| `Sessions` | `RedesignClarityScreen.Copy.lenses` · `Tithe/Screens/Redesign/ClarityScreen.swift:618` | 1, 2, 3 | The inactive lens. Drawn as a filled capsule chip — the strongest control affordance on the card — over nothing. | **CUT** while the control is inert |

### Schedule — the view segments (`ScheduleScreen.swift`)

`viewSegments` (`:169-190`) is a `ForEach` of `Text` inside a segmented track, selection read from
the static `Copy.selectedView` (`:397`). `RedesignScheduleContent` carries no selected-view field,
so this is inert in the shell and in the live tab alike.

| string | constant + file:line | fails | why | recommendation |
|---|---|---|---|---|
| `Day` | `RedesignScheduleScreen.Copy.views` · `Tithe/Screens/Redesign/ScheduleScreen.swift:395` | 1, 2, 3 | A segment in a drawn segmented control that cannot be selected. The grid below is always the week. | **CUT** while the control is inert |
| `Month` | `RedesignScheduleScreen.Copy.views` · `Tithe/Screens/Redesign/ScheduleScreen.swift:395` | 1, 2, 3 | Same. | **CUT** while the control is inert |

> On all six inert-label rows the cut is one of two honest resolutions; the other is wiring the
> control. That is a founder/controller call, not a copy call — but the current state (a drawn
> affordance with nothing behind it) is the one thing that cannot stand. Flagged as CUT because
> the audit's instrument is the string.

---

## Exempt

| string | constant + file:line | why exempt |
|---|---|---|
| `Calendar access\nis off.` | `RedesignScheduleScreen.Copy.permissionHeadline` · `Tithe/Screens/Redesign/ScheduleScreen.swift:413` | Permission takeover. (Would pass test 2 on its own merits — it states the member's permission state.) |
| `Tithe needs calendar access to shield your events.` | `RedesignScheduleScreen.Copy.permissionSub` · `Tithe/Screens/Redesign/ScheduleScreen.swift:414` | Permission rationale — EventKit access justification. **EXEMPT (legal/compliance).** |
| `Allow access` | `RedesignScheduleScreen.Copy.permissionCta` · `Tithe/Screens/Redesign/ScheduleScreen.swift:415` | The takeover's own consent control. (Would pass test 1.) |

---

## Policy and mechanic lines on this surface (for the cross-surface dedupe)

Lines that state what the app will or will not do. Each passes locally; the controller owns the
cross-surface call.

1. **`Marked on your word. Never verified.`** — `RedesignClarityScreen.Copy.habitsFootnote`,
   `Tithe/Screens/Redesign/ClarityScreen.swift:640`. Clarity's instance of the string already
   filed for dedupe as **FD-85(b)** (Clarity / habits view / a third variant on the hold screen).
   Noted and not re-argued per dispatch. On Clarity it sits directly under the marked rows it
   describes, which is the strongest local position of the three — offered as evidence, not as an
   argument. **DEDUPE** (habits view, hold screen).
2. **`In the terms. The shield holds past the time until all five are marked.`** —
   `Copy.habitsBoundFootnote`, `ClarityScreen.swift:645`. The bound card's only change from the
   chosen card. Pure mechanic, unguessable, and the single most load-bearing sentence on the tab.
   Almost certainly stated at the point of binding too (the terms surface). **DEDUPE candidate** —
   but note this is the state readout at the place the member sees the consequence, so if one
   survives it should probably be this one.
3. **`Morning routine, Deep work and Gym are shielded automatically, every week.`** —
   `RedesignScheduleScreen.Copy.ruleLine`, `ScheduleScreen.swift:401`. The grid and the "3 of 4
   shielded" count already show what is shielded; "automatically, every week" is the recurrence
   mechanic a single week's grid cannot show. Likely restated at schedule setup. **KEEP
   (marginal)**, flagged for the dedupe.
4. **`Nothing is set yet. You set your own Tithe.`** — `AuditEcho.sub`,
   `Tithe/Components/Redesign/AuditContentBlocks.swift:435`. First sentence is test 2 (nothing has
   been committed by answering). Second sentence states the app's posture, not the member's state,
   and it reads like a line the manifesto and the onboarding spine may already carry — this
   surface is spine index 12 (`AuditNotedScreen.swift:50`), so the member has met eleven screens
   before it. **DEDUPE candidate (onboarding slice)** — I cannot see those screens.
5. **`You want {…} back. Nothing is set yet. You set your own Tithe.`** — `AuditEcho.sub`,
   `AuditContentBlocks.swift:437`. The echo clause itself passes cleanly (it reads the member's
   own choices back and is the only acknowledgement of the act). Same dedupe question on the tail.

---

## Notable passes (the lines doing the most work)

1. **`In the terms. The shield holds past the time until all five are marked.`**
   (`ClarityScreen.swift:645`) — the one mechanic on this tab with real consequence, stated where
   the member can act on it. Nothing on the card implies it.
2. **`Nothing is lost. It just can't be shown yet.`**
   (`ClarityScreen.swift:633`) — the unreadable state's sub. An unreadable record looks exactly
   like a deleted record; only this sentence separates them. Pure test 3. (The register's own law
   note on "lost" is a separate, already-filed question.)
3. **`Your events aren't shown. Nothing is changed.`**
   (`ScheduleScreen.swift:418`) — same shape for the calendar: says the failure is a read failure
   and that no shield was silently dropped. Unguessable, and the thing the member most needs.
4. **`Three questions, and Tithe proposes a few. You keep what fits.`**
   (`ClarityScreen.swift:648`) — the unset habits card. Judged in the unset state: it tells the
   member what is behind "Take the values quiz" — length, that Tithe proposes rather than
   assigns, and that nothing is imposed. Three facts a link label cannot carry.
5. **`3 of 4 shielded` / `2 of 5 today`** (`ScheduleScreen.swift:527`,
   `RedesignClarityMapping.swift:156`) — the counts that let the member read their own day and
   week at a glance. Test 2, exactly.

---

## Notes and uncertainties

**1. "Where it went" and "Where it goes" are on the same scroll, one tense apart, meaning
opposite things.** `Copy.whereItWent` (`ClarityScreen.swift:623`) heads the path splits — where
the RECLAIMED time was directed. `auditRows`'s key "Where it goes" (`:716`,
`RedesignClarityMapping.swift:137`) names the platforms the member's attention LEAKS to. Neither
fails the test alone, which is why neither is counted a failure; together they are the most
confusable pair on the tab. Worth a founder look.

**2. The insight block the member actually sees is not the block in the register.** The three
fixture pairs are prototype-only: `RedesignClarityMapping.insights(patternLine:)`
(`:126-129`) returns AT MOST ONE insight, with `sub: nil`, and the live line comes from
`PatternsEngine.weekdayPatternCopy()` → `CopyBank.swift:1499-1501`, which reads
**"Wednesdays are your most focused day."** — an interpretive sentence with no figure beside it at
all. That is the exact shape the copy test is most likely to catch, and it is not in my slice.
Flagging it for whoever owns `CopyBank.Redesign.Clarity`. It also still carries a `// pending
review` marker.

**3. Several strings in this slice cannot reach a live member at all**, so judging them under the
test is close to moot; I passed them on their own terms and note them here instead:
- `Future` / `Fitness` / `Philanthropy` and their hours (`:680-682`) — `RedesignClarityTab.swift`
  passes `splits: []` under ruling T7, so the whole "Where it went" module is absent live.
- `of your 50h standard` / `84%` (`:625-626`) — `standardFraction`/`standardLabel` are `nil` live.
- `Most vulnerable` / `Evenings, after 9` (`:715`) — never synthesized (G15).
- `Shield this` (`:516`) — `RedesignScheduleMapping` sets every agenda row's state to "Shielded"
  (`:161`), and the agenda row is not a `Button` in any case. As drawn it is an instruction to act
  with no control behind it, the same defect as the inert segment labels, but since nothing can
  render it I did not count it a failure. Controller's call.

**4. The live rule line reads differently from the register's.** The fixture names events
("Morning routine, Deep work and Gym"); live, `ScheduleBoardCopy.scheduleName`
(`ScheduleOverviewRow.swift:50-52`) yields daypart names, so the shipped sentence reads more like
"Monday morning, Tuesday morning and Wednesday evening are shielded automatically, every week."
Not a copy-test failure — it is still the member's own state — but the register row is not what
ships, and the founder has only ever reviewed the fixture's version.

**5. `Google Calendar` vs `Calendar`** (`ScheduleScreen.swift:394` vs
`RedesignScheduleMapping.swift:175`) is already filed as P-13 and left alone here.

**6. Bar-row day letters are hardcoded `SMTWTFS`** (`ClarityScreen.swift:711`,
`RedesignClarityMapping.swift:103`) while the Schedule day strip derives its letters from the
locale (`RedesignScheduleMapping.swift:195-199`). Not a copy-test question; noted because the two
surfaces in this slice disagree about week start and about localization.
