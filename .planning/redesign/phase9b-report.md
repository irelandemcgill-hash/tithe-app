# Phase 9b — Worthy Habits, the remaining eleven

Written 2026-09-07. Commits `54cd91c` (seven view-state nodes), `2962a0e` (four
session-ending nodes), `9182a44` (floor 1645 → 1674).

**The section is complete.** All twenty-two nodes of
`_claude_code/screens/09-worthy-habits.md` are on the DEBUG router and have been
diffed against their reference PNGs.

---

## 1 · The lane

Identical to Phase 9a's (see `phase9a-report.md` §1): DerivedData
`tithe-redesign-p9a`, simulator `tithe-redesign-p9a-sim`
`77352F7F-56FC-48FA-BCDE-85ACBFEBD55E`, bundle id `com.takeyourtithe.tithe`,
status-bar override, `simctl terminate` before every launch, landmark check
against a terminated-app control (**93 shots, 0 failing**), diff by
`_claude_code/tools/compare.mjs` (`shasum 8f0b098e…`, identical to the tracked
mirror). Final capture on the committed tree: installed binary
`shasum 7c9b7ae8466619c8af215f590cf082f408732482`.

---

## 2 · The eleven screens

| Node | % | Pass | Attribution |
|---|---|---|---|
| `habEmpty` | 0.69 | ✓ | best number in the section; one headline, one sub, two actions |
| `habLifted` | 0.96 | ✓ | photo tier (gate 4.5), though it draws no photograph; bottom-anchored, per-glyph residual only |
| `habHoldClear` | 1.17 | ✓ | the hold screen at zero outstanding; shift minimum +0.5pt worth 0.30pp |
| `habUnreadable` | 1.15 | ✓ | per-glyph residual only |
| `habViewBound` | 2.04 | ✓ | the status cell replaces the invitation; residual as `habView` 1.93 |
| `habAll` | 2.30 | ✓ | `habView` with a full done map; residual as `habNone` 2.32 |
| `habViewLight` | 2.85 | ✓ | photo tier (gate 4.5); the paper ground, first use of `HabitsTheme` |
| `habBind` | **3.20** | ✗ over 2.5 | §2.1 — the standing ~1pt offset on the densest fact table in the section |
| `habHold` | **3.68** | ✗ over 2.5 | §2.2 — **the reference is stale.** 1.42% without FD-5's line |
| `clarHabitsBound` | **4.01** | ✗ over 2.5 | §2.3 — the Clarity family residual, between `clarHabits` 3.84 and `clarHabitsUnset` 4.43 |
| `homeActiveBound` | **6.98** | ✗ over 4.5 | §2.4 — `homeActive`'s carried photography difference; the new cell moved it DOWN 0.16pp |

Seven of eleven inside gate. Evidence in `scratchpad/redesign-phase0-evidence/`:
`phase9b-<node>-side-by-side.png` ×11 and `phase9b-all-grid.png`.

**Every Phase 9a number is unchanged to two decimals** after both dispatches —
including through the `HabitsTheme` refactor, which rewrote every colour
reference in both habits files: `clarHabits` 3.84, `clarHabitsUnset` 4.43,
`habQuizValues` 1.32, `habQuizWeighs` 1.15, `habQuizPace` 1.33,
`habQuizUnanswered` 1.17, `habProposal` 2.06, `habView` 1.93, `habNone` 2.32,
`habAdd` 2.48, `habCustom` 1.18.

### 2.1 · `habBind` 3.20

Structurally on the reference. Every line now wraps at the reference's own
point (§4). The shift profile has a real minimum away from zero:

```
-1pt 4.08 · -0.5 3.68 · 0 3.20 · +0.5 2.71 · +1 2.44 · +1.5 2.48
```

At +1pt it is **2.44%, inside the gate**. The eyebrow's own ink measures
`y 145.00..152.00` against the reference's `145.50..152.50` — the build sits
half a point high, which is the program's standing "everything measures high"
residual, present identically on `habProposal` (`145.00..151.50` vs
`145.50..152.50`, and 2.06% passing). No band is over 17.8% of its own diff.
Not nudged: correcting it here would be a per-screen fudge of a program-wide
offset that Phases 5-8 all declined to nudge.

### 2.2 · `habHold` 3.68 — the reference is stale, and by exactly how much

`07-DECISIONS.md §5` (FD-5) settles the shield hold at **ten minutes** and gives
final copy, including a sentence stated once beneath the figure and its caption:

> "The shield lifts in 10 minutes either way."

That sentence is in **neither** `Tithe Habits.dc.html` **nor**
`reference/habHold.png`. Both predate the ruling. It ships anyway — a dated
founder decision outranks an older capture — and the cost was measured rather
than argued. Built with the line suppressed and nothing else changed:

```
habHold WITH FD-5's line     3.68%   ✗
habHold WITHOUT it           1.42%   ✓
```

**2.26pp of that number is the reference, not the build.** The screen is on the
reference; the reference is one sentence out of date.

→ **ACTION FOR THE DESIGNER: regenerate `_claude_code/reference/habHold.png`
from a prototype that carries FD-5's line.** Until then `habHold`'s gate number
is not a like-for-like comparison and should be read as 1.42.

The line is shown only while the shield is actually holding
(`showsHoldCeilingLine` is `outstanding > 0`). At zero the line beside it
already reads "All five marked. The shield can lift.", and a ceiling sentence
there would contradict it — which is why `habHoldClear` measures 1.17 against
the same untouched reference.

### 2.3 · `clarHabitsBound` 4.01

The Clarity family's own residual, measured in `phase9a-report.md` §2.1 and
unchanged: no dominant band (largest 18.3% of its own diff), a 0.53% tab-bar
floor charged to every tabbed screen (band 800-880pt is 7,461px here and 7,461px
on `clarHabitsUnset` — the same pixel count), and a shift minimum at +0.5pt
worth 0.41pp. The card is structurally identical to `clarHabits`; the footnote
is the only thing binding changes, and it wraps one word earlier in the build
than in the reference.

### 2.4 · `homeActiveBound` 6.98 — a carried failure, not a new one

`homeActive` measures **7.14%** on this same tree, with the same ground
photograph and no third cell. `homeActiveBound` is **6.98%**: adding the cell
moved the number DOWN by 0.16pp. Band-attributed against `homeActive`'s own
bands, the 660-770pt band is **13,481px on both nodes, to the pixel** — the
region the cell does not touch is byte-for-byte as different as it was — and the
diff is dominated by the photography bands on both. The placeholder photography
is the whole story, and it is a Phase 5 open item this dispatch inherits.

---

## 3 · What was built, and why none of it is a screen

Not one of the eleven is a new screen, and the code is written so it cannot
become one. `09-worthy-habits.md`'s own table has a **Flow** row, a **States**
row and an **"In the terms"** row — only the Flow row is screens.

| Node | What it actually is |
|---|---|
| `habAll` | `marked: .all` on the habits column |
| `habViewBound` | `bound: true` on the habits column |
| `habViewLight` | `mode: .paper` on the habits column |
| `clarHabitsBound` | `habitsState: .bound` on the Clarity card |
| `homeActiveBound` | `habitsBound: true` on the Home active card |
| `habHoldClear` | `marked: .all` on the hold column |
| `habEmpty` · `habUnreadable` · `habBind` · `habHold` · `habLifted` | five new `Screen` cases |

Several pins assert that two nodes are the **same view**, because the failure
mode here is a fork, not a missing screen.

### `HabitsTheme` — the mechanism this phase adds

`Tithe Habits.dc.html:389-406` is a two-key `THEME` object; `:429` selects
between them; `Tithe Prototype.dc.html:801` passes `paper` on exactly one node.
Threaded through the SwiftUI Environment rather than as a parameter on each of
the nine blocks that need it, with `.espresso` the default — which is why every
Phase 9a number is unchanged, checked rather than asserted.

**The two grounds are not one ladder at two brightnesses**, and a pin holds the
exact set that differs so a later tidy-up cannot regularise them:

| rung | espresso | paper |
|---|---|---|
| `inkFaint` | 0.70 | **0.68** |
| `rail` | 0.30 | **0.28** |
| `hair` | 0.15 | **0.14** |
| `cellBg` | 0.07 | **0.06** |
| `inkFaintest` | 0.62 | 0.62 |
| `inkQuiet` | 0.55 | 0.55 |
| `cellBgAlt` | 0.10 | 0.10 |

New tokens: `TitheDark.paperGround` / `paperSheet` / `paperInk` / `paperInk68` /
`paperInk62` / `paperInk55` / `paperRail` / `paperHairline` / `paperCell` /
`paperCellAlt` / `paperScrimBase` / `paperScrimAlpha`, each cited on its own
declaration.

### A real bug the paper ground found

"Add a habit" was drawn with `TithePillButton.Style.outlineDark`, whose ink is
permanently CREAM and whose border is `TitheOpacity.light` (0.15). On `#FAF8F0`
that renders the pill **invisible** — and `:166` says
`border:1px solid {{ rail }}`, i.e. **0.30**, so it was also wrong on espresso.
Two new styles carry the markup's own rungs: `.outlineHabits` (0.30, cream ink)
and `.outlineHabitsPaper` (0.28, `#2B1F14` ink).

Measured: the espresso correction moves `habView`, `habNone` and `habAdd` by
**0.00pp**. It was invisible in the diff, which is exactly why it survived
Phase 9a — and why the pin that now holds it asserts the opacity numbers rather
than a picture.

---

## 4 · Wraps

Three embedded breaks at the reference's own measured points, the precedent
`problem` set and Phase 8 repeated — `bindFacts[0].value`, `bindFacts[1].key`
and `bindFootnote`. Each pin asserts the string BOTH ways: the words with the
break removed, and the literal with it in place.

They are worth **0.07pp** on `habBind` (3.27 → 3.20). Small, and taken anyway:
a wrap that disagrees with the reference is a design difference whatever it
costs, and the alternative is a fact table that reads differently from the one
the designer approved.

Not corrected, and reported instead: `habView` / `habAll` / `habViewBound` /
`habViewLight` all break "Text a friend you haven't talked to" one word earlier
than the reference. Same cause, and all four are inside gate.

---

## 5 · Tests

```
1674 total · 1670 passed · 4 skipped · 0 failed
```

Floor 1645 → **1674**, +29, matching
`git diff 35dfdfb HEAD -- TitheTests/` exactly (29 added `func test`, zero
removed): `WorthyHabitsPhase9bPinTests` +17, `WorthyHabitsSessionEndPinTests`
+12.

### 5.1 · Mutants

Thirty mutants in six batches, each applied, built, run against the three habits
pin classes, seen to FAIL its own pin, then every file restored from a
pre-mutation backup and verified byte-identical by `shasum` AND `diff`.

| Batch | Mutants | Pins seen to fail |
|---|---|---|
| G | G1 router `habEmpty` → notYetRebuilt · G2 `emptySub` · G3 `unreadableCta` · G4 `bindHeadline` · G5 `bindFacts[0]` break removed · G6 `bindCta` → the ON label | 7 |
| H | H1 `bindHowItReads` gains `!` · H2 Clarity footnote never swaps · H3 `showsStatusCell` inverted · H4 `paperRail` 0.28→0.30 · H5 `outlineHabitsPaper` border 0.28→0.14 · H6 `Mode.paper.theme` → espresso | 7 |
| I | I1 `emptyCta` = `unreadableCta` · I2 `statusChange` → "Change the schedule" · I3 a `"Color.green"` literal · I4 a `"Firestore"` literal · I5 `doneSet(.all)` drops one | 11 |
| J | J1 router `habLifted` → notYetRebuilt · J2 `holdFootnote` · J3 singular caption at 2 · J4 `holdCtaIsGated` `>= 0` · J5 `endNow` · J6 ceiling line always shown | 6 — exactly the six targets, 1:1 |
| K | K1 a `holdDeadline` TimeInterval · K2 `liftedSub` · K3 `liftedCta` → "Well done" · K4 `showsTenure: true` on the hold list · K5 the `if habitsBound` guard · K6 `liftedFigure` → a count | 6 |
| L | L1 `holdCta` gains `!` | 2 |

**K3 is the one worth recording.** `liftedCta` → "Well done" was aimed at the
session-end copy law and did **not** reach it: "well done" is on Phase 9a's
acceptance-6 forbidden list but was not on the session-end class's own narrower
`neverSaid` list, so a *different* pin caught it. Rather than claim the
coverage, L1 was run alone and does fail it. **Two pins looking at the same
string are not the same pin, and a mutant that fails the wrong one has proved
nothing about the right one.** This is the same class of error as Phase 9a's
batch-E masking, found the same way — by reading which pin failed instead of
counting how many did.

### 5.2 · Five Phase 9a pins corrected in place

Each kept the half of its assertion that never depended on the round, and each
carries a dated ⚠️ note saying what moved:

- `testTheElevenPhaseNineANodesResolveAndTheOtherElevenDoNotYet` — the "not yet"
  list went 11 → 4 → 0. The arithmetic now sums four named lists to 22.
- `testAcceptanceThreeHabEmptyAndHabUnreadableBelongToTheSecondDispatch` — both
  are built; the acceptance line is now held in full by the 9b class.
- `testAcceptanceSevenTheBoundFlowIsNotBuilt…` — the loop is vacuous by design;
  the BOUNDARY scan under it is unchanged and is the half that mattered.
- `testAcceptanceEight…NotMintedHere` — asserted no file carried the ceiling;
  FD-5's copy constant is now on `habHold`, so it asserts the *number* instead.
- `testLawThreeNothingHereChangesAnAmount…` — **"End now instead" moved from
  FORBIDDEN to REQUIRED.** It was right to forbid while the bound flow was
  unbuilt; it is the escape hatch the third law itself names.

A pin that goes quiet because the thing it guarded became legal is worth more
corrected than deleted.

---

## 6 · Divergences — reported, never resolved

1. **`reference/habHold.png` is stale (FD-5).** The reference and the markup
   both predate `07-DECISIONS §5`. Cost measured: 3.68 with the line, 1.42
   without. **Needs a re-capture.**
2. **FD-5's ceiling sub has no node.** §5 says the ceiling route lands on
   `habLifted` with **"Three of five marked, on your word."** — a partial-marks
   variant. The twenty-two nodes contain only the all-marked `habLifted`
   ("Five habits marked, on your word."), which is what the markup and the
   reference show and what is built. The variant is designed and unrendered.
3. **`.outlineDark`'s border was 0.15 where `:166` says `rail` (0.30).** Fixed
   for the Habits section only, by two new styles. **Every other screen in the
   program that draws an outline pill still uses `.outlineDark`'s 0.15** — not
   touched here, because none of them was measured for it.
4. **02-TOKENS §3 has no Roman-15 rung.** `Tithe Habits.dc.html:180`'s bind
   state line sets no `font-weight` and inherits the root Roman where the title
   above it is Bold. Named `HabitsMetrics.romanBody15`, cited, not rounded.
   Joins `caption13`, `bodyMedium15`, `tabLabel`, `dealSentence` on the gap list.
5. **`WORTHY_HABITS.md §4`'s type scale disagrees with the markup twice.** The
   doc gives the hold/lifted headline 26/**1.15**/−0.026 and the unreadable
   headline 30/**1.12**/−0.028; `:212`, `:236` and `:284` all say **1.16** and
   **1.10**/−0.03. Markup followed (`priceFigure` and `homeTitleHeadline`
   exactly), divergence reported.
6. **`WORTHY_HABITS.md §4`'s button heights.** The doc says primary 56 /
   secondary 48; `09-worthy-habits.md` §2's reconciliation says 58 governs and
   the markup agrees (`:166`, `:226`). 58 built. The quiet secondary is 48 on
   these screens where the reconciliation says 44 elsewhere — the file's own
   value, reported in Phase 9a and unchanged.
7. **`WORTHY_HABITS.md §5.01` gives the Clarity card 20px padding / 20px
   radius**, and §6.19 gives `homeActiveBound`'s cell a 17px/700 figure; both
   were taken from `Tithe Tabs.dc.html` instead, which is the ground truth the
   Phase 8 card was already built from.
8. Carried from Phase 9a and unchanged: `TitheDark.fieldPlaceholder` is a
   browser UA default and needs a design decision; the CSS-border 2pt on
   auto-height boxes; the constant ~0.53% tab-bar floor; the program-wide ~0.5-1pt
   "everything measures high" residual; `clarNormal` 2.55 with no source for a
   nudge.

---

## 7 · Program state

**68 of 93 nodes within gate** (`compare.mjs --all`, 93 captured shots). Was 61
of 82 before Phase 9b.

Still over gate, none of them Phase 9b's to fix except the two named above:
`amountCause` 4.21, `amountFuture` 4.18, `appSelection` 3.37, `charityPicker`
8.09, `clarHabits` 3.84, `clarHabitsBound` 4.01, `clarHabitsUnset` 4.43,
`clarNormal` 2.55, `commitPaths` 2.83, `commitReview` 2.78, `commitUnlock` 3.68,
`fitTarget` 3.76, `habBind` 3.20, `habHold` 3.68, `homeActive` 7.14,
`homeActiveBound` 6.98, `homeEmpty` 4.99, `homeUnreadable` 4.40, `linkChoose`
2.91, `linkConsent` 4.26, `obOutstanding` 5.64, `obVerified` 4.56, `paywall`
3.56, `sessionSetup` 3.58, `sessionSetupDark` 3.58.

Remaining to build: **Phase 10 Settings**, six nodes — `profile`, `setLinked`,
`setPresets`, `setHistory`, `setData`, `setDelete`.

---

## 8 · Section acceptance (`09-worthy-habits.md`)

- [x] All 22 nodes reachable through the DEBUG router and diffed against their
      reference PNGs — 22/22 reachable, 22 numbers recorded, 15 inside gate.
- [x] Primary CTAs at 58pt; copy byte-identical — pinned per screen, both
      dispatches.
- [x] `habEmpty` and `habUnreadable` read differently and neither shows a
      zero-filled count — pinned as a disjoint-string set.
- [x] `habQuizUnanswered` has an inert CTA plus the footnote (Phase 9a).
- [x] `habCustom` accepts 60 characters, files under a category, gates its CTA
      (Phase 9a).
- [x] No streak, badge, celebration or notification nag — source scans over
      four files in three classes.
- [x] Bound sessions hold the shield only past the scheduled end, and "End now
      instead" runs the ordinary early-exit chain.
- [x] Engineering brings a real number for the shield-hold ceiling — FD-5, ten
      minutes, shipped as copy, with the reference divergence reported.

## 9 · Boundary

Router-only visual across both dispatches. Pins scan all four touched files,
comments stripped, for `HabitsService`, `SessionEngine`, `ShieldService`,
`Firestore`, `Dwolla`, `Plaid`, `StoreKit`, `@StateObject` and
`@EnvironmentObject`, and for `Timer` / `TimeInterval` / `DispatchQueue` /
`Date()` on the hold screens. No money-path file, no engine, no service, and no
file outside `Tithe/Screens/Redesign/`, `Tithe/Components/Redesign/`,
`Tithe/Debug/`, `Tithe/Design/TitheDesignSystem.swift`, the test target and the
floor file was touched.
