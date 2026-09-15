# Plan 8 (Worthy Habits) — Task 0 report

**Branch** `redesign-2026-09` · **code baseline** `2c30fab` · **commit** `078dab0`
**Note:** a docs-only commit by the founder, `a8bac59` (`.planning/STATUS.md`,
`.planning/.continue-here.md`), landed on the branch mid-session and is this commit's parent.
It touches no source, so the 22 baseline captures — taken from a build of `2c30fab` — stand.
**Date** 2026-09-15 · **Simulator** `21BBED78-8619-4DEC-863D-BC0822AC0764` ·
**DerivedData** `tithe-redesign-p3`
**Logs** `.superpowers/sdd/2026-09-14-redesign-worthy-habits/task-0-logs/`

Status: **DONE**, fix round 1 applied 2026-09-15. 155 focused tests green, all 22 node captures
byte-identical (`cmp` silent on every pair), ten named mutants each killed and reverted by
inverse edit.

**Fix round 1 (2026-09-15), two corrections, both dated in place:**
1. **Critical.** §5's `habHold` attribution was wrong — `reference/habHold.png` DOES draw the
   FD-5 line. Re-measured, re-attributed, and both source comments corrected. CONF-20 / CONF-21
   stand as the copy audit found them. See §5.
2. **Important.** The tenure hero and its caption now use founder-FINAL **P-18**'s exact
   strings, which outrank ruling R-2. See §7.7.

---

## 1 · What was built

### 1.1 `Tithe/Screens/Redesign/Integration/RedesignHabitsMapping.swift` (new, 285 lines)

| Symbol | file:line | Note |
|---|---|---|
| `RedesignHabitRowContent` | `:22-40` | `id`, `label`, `cue` (R-1), `tenure`, `marked`. Explicit init with `cue`/`tenure`/`marked` defaulted, so a call site that has only an id and a label stays short. |
| `RedesignPaceContent` | `:42-46` | |
| `RedesignProposalContent` | `:48-51` | |
| `RedesignLibraryGroupContent` | `:53-56` | |
| `RedesignHabitsContent` | `:60-132` | 16 fields incl. `tenureLabel` (R-2). |
| `RedesignHabitsContent.fixture` | `:78-101` | Built FROM `HabitsFixture` + `RedesignHabitsScreen.Copy`, field for field. `tenureLabel: ""`, every row `cue: ""`. |
| `RedesignHabitsContent.fixture(for:)` | `:107-124` | Bakes `marked` (habits AND hold) and `selection` in; every other node is the fixture untouched. |
| `RedesignHabitsResolver.resolve(isUnreadable:activeCount:)` | `:133-139` | unreadable ▷ empty ▷ `.habits(marked: .some)`. |
| `valuesGated(selected:)` | `:146` | `selected.isEmpty` — ruling H3 / FD-54, one chip is enough. |
| `proposalHeadline(count:)` | `:151-157` | P-14. 5 returns `Copy.proposalHeadline` itself, so `habProposal` cannot drift. |
| `proposals(_:)` | `:159-161` | |
| `swapped(proposals:at:library:)` | `:168-180` | Ruling H4. Cycles the row's own category, skips proposed, wraps, returns unchanged when there is no alternate or the index is off the end. |
| `tenure(daysActive:)` | `:184-187` | P-15 · `""` / `"1 day"` / `"n days"`. |
| `tenure(daysPractised:)` | `:191-199` | **P-18 (founder-FINAL)** — `""` / `"1 day practised"` / `"N days practised"`. A DIFFERENT string from the per-row one; corrected in fix round 1. |
| `countLabel(marked:total:)` | `:195-197` | |
| `libraryGroups(_:)` | `:199-206` | `HabitCategory.allCases` order, `displayName`; byte-identical to `HabitsFixture.library`. |
| `addedLabels(activeCuratedIDs:library:)` | `:208-211` | |
| `customCapped(_:)` / `customRemaining(_:)` / `customGated(_:)` | `:215-225` | Ruling H8. |
| `orderedCategories(_:)` | `:238-240` | **R-3 / ecosystem S8 (i)** — a `Set` has no order and the engine walks its input in order, so the chosen categories are sorted by `HabitCategory.allCases` before the engine sees them. |
| `toppedUp(proposals:chosen:stress:pace:library:)` | `:251-280` | **R-3 / FD-54 (c)** — a pure step AFTER the engine. Under-length tops up from categories NOT in `chosen`, sorted by relevance then by the library's own index (a total order, so it is deterministic — `sorted(by:)` is not a stable sort in Swift). Over-length (impossible through the engine) truncates. |
| `stressRelevance(category:stress:)` | `:286-311` | `HabitRecommendationEngine.stressRelevance`'s table, transcribed. **`HabitRecommendationEngine.swift` was NOT touched.** |

### 1.2 `RedesignClarityMapping.swift`

- `RedesignClarityContent.habitRows` — `:59-64`. A `var` with the fixture rows as its default, declared LAST, so `RedesignClarityTab.swift`'s memberwise call site is unchanged.
- `RedesignClarityMapping.habitRows(records:cues:)` — `:160-177` (signature at `:167`). `(id, name, isCompletedToday)` triples plus an optional `[id: cue]` map, so the file still names no service. No tenure: `Tithe Tabs.dc.html:576` gives the card's row no tenure column.

### 1.3 `HabitsContentBlocks.swift`

- `HabitsMetrics.romanCue135` / `cueGap` — `:368-378` (`romanCue135` at `:375`). Roman 13.5 on the `.caption13` box, 4pt gap. 02-TOKENS §3 has no 13.5 rung: **REPORTED table gap**, cited not rounded.
- `HabitsMarkCircle` — `@Environment(\.accessibilityReduceMotion)` at `:607`, `.animation(...)` at `:629-635`. See §5 for the constant choice.
- `HabitsHabitRow` — `cue` prop `:646-649` (`:649`); label+cue `VStack` `:659-678`; accessibility `:697-705` (value at `:704`).

### 1.4 `HabitsScreens.swift`

| Site | file:line |
|---|---|
| `content: RedesignHabitsContent?` | `:92-96` |
| the seven argument closures | `:108-122` |
| `resolved` | `:126-129` |
| body arms read `resolved` | `:135-176` |
| `valuesGated` (content-driven gate) | `:228-236` |
| quiz chips carry `toggleChip(index)` | `:251-253` |
| pace rows wrapped in a `Button` + `.isSelected` | `:281-288` |
| `paceRow(_ row: RedesignPaceContent, …)` | `:297` |
| proposal headline / rows from `resolved` | `:332-340` |
| `proposalRow(_:index:)` Swap → `swap(index)` | `:354`, `:365` |
| `habitsColumn` (now a `var`) | `:385-387` |
| habits rows: cue, live tenure, `markHabit(row.id)` | `:409-417` |
| `countRow(rows:)` with the P-18 tenure hero and its caption | `:464-502` |
| `Metrics.tenureHeroGap` | `:1289-1292` |
| hold list rows from `resolved` | `:729-736` |
| library groups / rows from `resolved`, row is a `Button`, `.accessibilityValue` | `:987`, `:1026-1064` |
| custom field: the placeholder `Text` keeps its exact treatment, the `TextField` is its OVERLAY | `:1090-1122` |
| custom counter / chips / CTA from `resolved` | `:1133`, `:1145-1152`, `:1160` |

**`HabitsFixture` now appears in `HabitsScreens.swift`'s code in exactly two places**, both the
fixture's own pure derivations that the existing pins assert by name and that
`RedesignHabitsContent.fixture(for:)` is itself built on: `doneSet` (`:501`, `:503`) and
`holdOutstanding` (`:668`). Zero occurrences remain in `ClarityScreen.swift`.

### 1.5 The custom field — how byte-identity was kept

The brief warned this was the likely defect. It was solved by NOT restyling a `TextField` to
match the placeholder: the placeholder is still the same `Text` with the same font, tracking,
box, frame and padding (`:1104-1112`), carrying `.opacity(customText.isEmpty ? 1 : 0)`, and the
live `TextField` is its **overlay** (`:1113-1121`). An overlay is sized by its host, so it cannot
move the column, and an empty unfocused `TextField` draws nothing. `habCustom` is byte-identical.

---

## 2 · TDD evidence

| Step | Log | Result |
|---|---|---|
| RED | `test-red-1.log` | 11 compile errors, all on the unimplemented half (`RedesignClarityMapping.habitRows`, `RedesignClarityContent.habitRows`). The mapping file itself compiled, so the failure was the behaviour, not a typo. |
| GREEN 1 (full constraint-8 set) | `test-green-1.log` | `Executed 152 tests, with 0 failures` · `** TEST SUCCEEDED **` |
| GREEN 2 (after strengthening the mutant-(g) pin) | `test-green-2.log` | `Executed 21 tests, with 0 failures` |
| GREEN final (round 1) | `test-green-final.log` | `Executed 153 tests, with 0 failures` · `** TEST SUCCEEDED **` |
| GREEN final (**fix round 1**) | `fix1-test-green.log` | `Executed 155 tests, with 0 failures` · `** TEST SUCCEEDED **` |

Classes run: `RedesignHabitsMappingTests`, `WorthyHabitsPinTests`, `HabitsIsolationTests`,
`HabitsServiceTests`, `OtherTabsPinTests`, `HomeCopyPinTests`, `ObligationScreensPinTests`,
`AccessibilitySizeFallbackPinTests`, `RedesignCorpusAccessibilityTests`,
`RedesignTabsMappingTests`, `MoneyPathDigestPinTests`. `MoneyPathDigestPinTests` green: **the
nine money-path files were not touched.** `HabitsIsolationTests`' allowlist was **not** widened
(R-4), and `RedesignHabitsMapping.swift` falls outside every one of its globs by name.

---

## 3 · The pins and their mutants

`RedesignHabitsMappingTests` — 23 tests after fix round 1. Every mutant applied by exact string substitution and
reverted by the **inverse** substitution (script: `scratchpad/lane-tools/plan8-task0-mutants.sh`;
log: `mutants.log`, `mutant-a..h.log`). No `git checkout --`, no stash, no reset.

| # | Mutant | Pin it kills | Result |
|---|---|---|---|
| (a) | `fixture(for:)`'s habits arm uses `doneSet(.some)` instead of `doneSet(marked)` | `testFixtureForAScreenBakesTheDoneSetAndTheSelectionIn` | **KILLED** |
| (b) | `valuesGated` → `selected.count < 2` | `testTheValuesGateIsAtLeastOneNotTwoToFour` | **KILLED** |
| (c) | `swapped` returns the same list | `testSwapCyclesThroughTheCategorysUnproposedLibraryEntriesInOrder` | **KILLED** |
| (d) | `customCapped` drops `.prefix(60)` | `testTheCustomFieldIsCappedCountedAndGated` | **KILLED** |
| (e) | `habitsColumn` draws `RedesignHabitsContent.fixture.habits` + `HabitsFixture.markedHabits` again | `testTheHabitsColumnsDrawFromTheContentAndNeverFromTheFixture` | **KILLED** |
| (f) | the fixture mints `tenureLabel: "40 days"` | `testTheCueAndTheTenureHeroAreAbsentOnEveryFixtureRow` | **KILLED** |
| (g) | `toppedUp` drops `!chosenSet.contains(...)` | `testTheTopUpComesFromTheUNCHOSENCategoriesEvenWhenAChosenOneHasEntriesLeft` | **SURVIVED first, then KILLED** — see below |
| (h) | delete `.accessibilityAction { openItem(item.id) }` from `CommunityScreen.swift`'s feed cell | `testTheCommunityFeedCellsActivationSitsOnTheSameElementAsItsButtonTrait` | **KILLED** |
| (i) | *(fix round 1)* `tenure(daysPractised:)` delegates to `tenure(daysActive:)` — the shipped first-round behaviour | `testTheTenureHeroIsPEighteensOwnStringAndNotThePerRowOne` | **KILLED** |
| (j) | *(fix round 1)* the caption is composed as `"\(count) \(Copy.markedToday)"` — the shipped first-round behaviour | `testThePEighteenCaptionIsTheClarityCardsOwnCountString` | **KILLED** |

### Mutant (g) survived the first pin — the finding, and the fix

The first version of the FD-54 (c) pin drove `toppedUp` **through the engine**. That cannot
observe the rule: `HabitRecommendationEngine.recommend` only under-fills when the chosen
categories are *already exhausted*, so the `!proposedIDs.contains` filter alone reproduces the
right answer and the `!chosenSet.contains` filter is dead weight in that case. The mutant passed
the suite.

Fixed by pinning the pure function **directly** on the case the ruling actually describes — a
chosen category with entries still left (`toppedUp(proposals: [health[0]], chosen:
[.healthAndMovement], stress: [], pace: .gentle)`), which must top up from Social & Connection
and never from Health & Movement (`RedesignHabitsMappingTests.swift:180-196`). Mutant re-run:
`mutant-g.log` → `Test Case '...testTheTopUpComesFromTheUNCHOSENCategoriesEvenWhenAChosenOneHasEntriesLeft' failed`,
`** TEST FAILED **`. Reverted; `grep -c chosenSet.contains` back to 1.

The engine-driven test was kept as the arithmetic half
(`testOneCategoryAtAmbitiousIsToppedUpToSixFromTheUnchosenValues`), with the determinism pin
(`testEqualInputsReturnAnEqualProposalAcrossTenCalls`, ten calls) beside it.

### The R-6 pin (plan 7's parked residual)

`RedesignCorpusAccessibilityTests.testTheCommunityFeedCellsActivationSitsOnTheSameElementAsItsButtonTrait`
(`:322-367`). A **source** scan, scoped by brace-matched body of `feedCell`'s caller (`var feed`
in `CommunityScreen.swift`), because "the action is on the SAME element as the trait" is a fact
about where two modifiers sit, which a rendered tree cannot report. It asserts the trait, the
action, and that nothing sits between them. The live button pin above it stays green under the
mutant — which is exactly why this one was needed.

A defect found while writing it: the brace-matched extractor's first draft matched
`func feed` against **`func feedCell`** and would have scanned the wrong body. Fixed with
`\b`-bounded regex on both sides (`RedesignHabitsMappingTests.swift:301-306`) and noted in the
helper's own comment.

---

## 4 · Byte-identity — all 22 nodes

Method: `scratchpad/lane-tools/capture-habits22.sh <suffix>` — fresh install per suffix, status
bar pinned 9:41, `-titheScreen <node>`, 4s settle, `xcrun simctl io screenshot`. Shots in
`$DROP/build/shots/<node>-{base,after,final}.png`.

- `base` = a build of HEAD `2c30fab` (`build-head.log`, exit 0), captured **before** any screen edit.
- `after` = the post-change build.
- `final` = re-captured after every mutant was reverted, to prove the tree that ships is the tree that was measured.

`cmp -s` on all 22 pairs, **base vs after** and **base vs final**:

| node | base↔after | base↔final |
|---|---|---|
| clarHabits | IDENTICAL | IDENTICAL |
| clarHabitsUnset | IDENTICAL | IDENTICAL |
| habQuizValues | IDENTICAL | IDENTICAL |
| habQuizWeighs | IDENTICAL | IDENTICAL |
| habQuizPace | IDENTICAL | IDENTICAL |
| habQuizUnanswered | IDENTICAL | IDENTICAL |
| habProposal | IDENTICAL | IDENTICAL |
| habView | IDENTICAL | IDENTICAL |
| habNone | IDENTICAL | IDENTICAL |
| habAdd | IDENTICAL | IDENTICAL |
| habCustom | IDENTICAL | IDENTICAL |
| habAll | IDENTICAL | IDENTICAL |
| habEmpty | IDENTICAL | IDENTICAL |
| habUnreadable | IDENTICAL | IDENTICAL |
| habViewLight | IDENTICAL | IDENTICAL |
| habBind | IDENTICAL | IDENTICAL |
| habViewBound | IDENTICAL | IDENTICAL |
| clarHabitsBound | IDENTICAL | IDENTICAL |
| homeActiveBound | IDENTICAL | IDENTICAL |
| habHold | IDENTICAL | IDENTICAL |
| habHoldClear | IDENTICAL | IDENTICAL |
| habLifted | IDENTICAL | IDENTICAL |

**22 of 22 byte-identical. Zero differing pairs.** Logs: `capture-base.log`, `capture-after.log`,
`capture-final.log`.

**Fix round 1 re-check (2026-09-15).** The tree was rebuilt after the P-18 correction and the two
comment corrections, all 22 nodes re-captured as `-fix1`, and `cmp`'d against the same `base`
shots: **22 of 22 IDENTICAL, `differing: 0`** (`capture-fix1.log`). `tenureLabel` stays `""` on
every fixture, so the P-18 hero and its caption are unreachable from the fixture route and
cannot move a capture.

---

## 5 · Step 6a — the `habHold` re-measurement and the corrected comment

> ⚠️ **CORRECTED 2026-09-15, fix round 1.** The first version of this section said
> `reference/habHold.png` "predates FD-5" and "shows no such line", and attributed every diff
> band to the FD-5 sentence being absent from the reference. **That was wrong, and it was wrong
> in the way this project has a standing rule against: I inherited the claim from the comment I
> was sent to correct and from a band scan that was consistent with it, instead of opening the
> picture.** The reviewer opened it; so have I now. The section below is the re-measurement.

**What the reference actually draws.** `_claude_code/reference/habHold.png` draws
"The shield lifts in 10 minutes either way." directly beneath "habits left to mark" — the same
sentence, in the same place, as this build. Confirmed by eye (the PNG is in this session's
transcript) and by ink extents (below). **CONF-20 / CONF-21 stand exactly as the copy audit
found them: the reference is CURRENT, the markup carries the string at
`Tithe Habits.dc.html:212`, and the build agrees with both. There is no stale reference and no
divergence to regenerate.**

**Re-measurement** (`_claude_code/tools/compare.mjs habHold`, the current build against
`_claude_code/reference/habHold.png`):

```
habHold   1.35%  ✓   crop 2t/4b -> screen 1744px  mask 98,954px (island 96,480 + corner 2,474)
          ⚠ band-attribution REQUIRED (FD-11) — diff exceeds 1.0%
```

Inside FD-11's gate, over the 1.0% attribution floor.

**Band attribution, redone.** Two measurements, both on compare.mjs's own registration
(reference cropped to the screen's origin, shot nearest-neighbour sampled to 2 px/pt, the same
island and corner masks). Tools written for this:
`_claude_code/tools/plan8-habhold-bands.mjs` and `plan8-habhold-runs.mjs`; log
`task-0-logs/habhold-bands.log`.

**(1) A vertical-shift sweep per band (±12 device rows).** If a band were displaced — which is
what a missing or inserted line does — it would minimise at a non-zero shift. None does:

| band (pt) | diff at shift 0 | best | at shift | reduction |
|---|---|---|---|---|
| 145-152 | 1,287 | 1,102 | +12px | 14% |
| 234-246 | 2,500 | 2,350 | −1px | 6% |
| 260-272 | 4,695 | 4,410 | +12px | 6% |
| 289-309 | 10,729 | 10,356 | +1px | 3% |
| 319-339 | 7,814 | 7,270 | +1px | 7% |
| 694-706 | 4,625 | 4,237 | +1px | 8% |

No band is explained by displacement. **Nothing on this screen is in the wrong place.**

**(2) Ink extents of each text run, reference vs build** (first/last inked row and column, and
inked-pixel count, at the same registration):

| run | Δ rows (top/bottom) | Δ cols (left/right) | Δ ink |
|---|---|---|---|
| SHIELD HOLDING eyebrow | 0 / +1 px | 0 / **−3 px** | −3.4% |
| "habits left to mark" | −1 / −1 px | −1 / **−10 px** | −1.1% |
| **FD-5 "The shield lifts in 10 minutes either way."** | **+1 / 0 px** | 0 / **−21 px** | +5.4% |
| `holdLine` line 1 | 0 / 0 px | 0 / **−16 px** | −1.5% |
| `holdLine` line 2 | +1 / +1 px | 0 / **−12 px** | −2.9% |
| "Marked on your word. Tithe never checks." | +1 / +1 px | 0 / **−18 px** | +0.8% |
| "Lift the shield" (gated pill label) | +2 / +1 px | +1 / −1 px | **−16.6%** |

The FD-5 run measures rows 520-544 in the reference and 521-544 in the build — **present in
both, one device pixel apart.** That row alone disproves the first version of this section.

**The residual, named.** Two causes, and neither is a layout or content difference:

1. **Horizontal set-width drift on six text runs (the bulk of the 1.35%).** Every run starts at
   the same left edge and ends SHORTER in the build, by 3 to 21 device px (1.5 to 10.5pt). The
   build's set width is a little tighter than the browser's at the same point size — the same
   phenomenon `Copy.bindFacts`' own comment already records ("the build's set width is a little
   narrower than the browser's"), which is why that constant carries the reference's wrap points
   as embedded breaks. Cumulative per word, so a whole run's glyphs sit a fraction left of the
   reference's and every one of them differs, while the line itself is the same line in the same
   place. The longest runs show the largest drift, which is the signature.
2. **The gated CTA label's ink density.** "Lift the shield" sits at the same rows and the same
   set width in both, with **16.6% less ink** in the build — the inert pill's label resolving at
   a different effective alpha than the browser's. Measured, not explained; it is 1,854 of the
   18,873 differing pixels (≈9.8%, i.e. ≈0.13 percentage points of the 1.35%). Named here as the
   one band this task did not get to the bottom of, rather than folded into cause 1.

**The comments, corrected.** Both now say the sentence is in the markup AND in the reference,
and both strike the "shows no such line" / "stale reference" claims:

- `HabitsScreens.swift:703-715` (the inline comment in `holdColumn`)
- `HabitsScreens.swift:1238-1250` (the `Copy.holdCeilingLine` doc comment)

**No string changed**, and no reference needs regenerating.

---

## 6 · pbxproj registration

```
python3 scratchpad/lane-tools/pbxadd.py Tithe.xcodeproj/project.pbxproj \
  RedesignClarityTab.swift Tithe/Screens/Redesign/Integration/RedesignHabitsMapping.swift
  → registered RedesignHabitsMapping.swift (anchor RedesignClarityTab.swift)

python3 scratchpad/lane-tools/pbxadd.py Tithe.xcodeproj/project.pbxproj \
  RedesignTabsMappingTests.swift TitheTests/RedesignHabitsMappingTests.swift
  → registered RedesignHabitsMappingTests.swift (anchor RedesignTabsMappingTests.swift)
```

`git diff --stat Tithe.xcodeproj/project.pbxproj` → `8 ++++++++` (four lines per file, the
anchor's own form). Both files compile into their targets — proved by the test run, not by the
diff.

---

## 7 · Divergences from the brief and the rulings — each stated, none silent

1. **R-5's accessibility value strings.** The ruling's code reads
   `.accessibilityValue(marked ? "Marked" : "Not marked")`, and its parenthetical says "the
   shipped card's own values, read `DashboardHabitCard.swift:106-109` and reuse its strings
   **verbatim**". The two halves conflict: the shipped card reads
   `.accessibilityValue(isDone ? "Completed" : "Not completed")` (`DashboardHabitCard.swift:107`).
   **Followed the code**, per the method's doc-vs-code rule and the ruling's own explicit
   citation: the three habit surfaces now read the same to a screen reader. One line in each of
   two files if the controller wants "Marked"/"Not marked" instead —
   `HabitsContentBlocks.swift:704` and `ClarityScreen.swift:264`.
2. **R-5's animation constant.** The ruling names `TitheAnimation.subtle` and then says "read
   `TitheAnimation` for the right constant; if none is 200ms, use the closest and say so".
   `TitheAnimation.subtle` is **0.30s**; `TitheAnimation.default` is **exactly 0.20s**
   (`TitheDesignSystem.swift:2243`, `:2258`). Used `TitheAnimation.default` — the exact duration
   the ruling asks for. Saying so: there is no 200ms **ease-out** rung; `default` is `easeInOut`,
   the nearest curve. The Animation Rules' 140-420ms / ease-out band is satisfied on duration and
   near-miss on curve; a new `durationDefault`-length ease-out constant was **not** minted here.
3. **The values quiz's gate and footnote are now content-driven.** `Self.isGated(_:)` and
   `Self.footnote(for:)` are unchanged and still pinned by name
   (`WorthyHabitsPinTests.testAcceptanceFour…`), but the body reads `valuesGated`
   (`HabitsScreens.swift:229-236`), which is `RedesignHabitsMapping.valuesGated(selected:)` over
   the content. On every fixture the two agree by construction; with live content only the
   content-driven one can be right. Same treatment for the custom CTA (`resolved.customGated`),
   which the brief already specified.
4. **The mutant-(e) source pin is scoped, not whole-file.** The brief's phrasing was
   "`HabitsScreens.swift`'s code-only source no longer contains `HabitsFixture.habits`". Taken
   literally that breaks `doneSet` and `holdOutstanding`, which are the fixture's own pure
   derivations, are asserted by name in two existing pin files, and are what
   `RedesignHabitsContent.fixture(for:)` is itself built on. The pin instead scans the eleven
   members that DRAW (`quiz`, `pace`, `paceRow`, `proposal`, `proposalRow`, `habitsColumn`,
   `countRow`, `holdColumn`, `library`, `libraryGroup`, `custom`) and then asserts the file's
   TOTAL `HabitsFixture` count equals the count inside those two sanctioned survivors — so a
   third site cannot appear unnoticed. Mutant (e) dies on it.
5. **FD-61 ("day one ends with a mark", the first row's circle in the accent outline) is NOT
   implemented here.** Amendment 2 (iii) resolves FD-61's day one onto the count line, which R-2
   delivers; no controller ruling asked Task 0 for the accent-outline first row, and adding an
   unrequested visual would have moved `habView`/`habNone`. Routed to Task 1.
6. **FD-63 (the rest day) and FD-64 (reword a proposed habit) are not in Task 0.** Amendment 1
   files them as "Task 0/1"; neither appears in the brief's steps or the controller rulings, and
   both need a copy decision. Flagged, not invented.
7. **⚠️ CORRECTED, fix round 1 — ruling R-2's tenure strings are superseded by founder-FINAL
   P-18.** R-2 said `RedesignHabitsMapping.tenure(daysPractised:)` returns `""` / `"1 day"` /
   `"n days"`, i.e. the per-row string, and that the count sits beneath the hero. **P-18**
   (`.planning/FOUNDER-OPEN-DECISIONS.md`, the P-18 row: "**FINAL as drafted, 2026-09-15**
   (Founder…) (FD-62/63): habits hero `<N> days practised` with `<marked> of <total> today`
   beneath") is founder-final copy and outranks a controller ruling — CLAUDE.md's Brand Voice
   Rules make a copy change a founder decision, and the register is where that decision lives.
   The first round shipped R-2's shorthand. Now corrected:
   - `tenure(daysPractised:)` returns `""` (below 1) / `"1 day practised"` / `"N days practised"`
     (`RedesignHabitsMapping.swift:191-199`). It is a separate implementation, not a delegate —
     mutant (i) proves the two cannot collapse.
   - the caption beneath the hero is
     `RedesignClarityMapping.habitsCount(total:unmarkedToday:)` itself
     (`HabitsScreens.swift:489-490`), the SAME producer the Clarity card's header uses, so the
     two surfaces cannot word one fact two ways. The `"\(count) \(Copy.markedToday)"`
     composition the first round invented is gone — mutant (j) proves it cannot come back.
   - **the per-row tenure is unchanged** (`tenure(daysActive:)` → `"12 days"`), and
     `tenureLabel` stays `""` on every fixture, so all 22 captures are unchanged.
8. **⚠️ CORRECTED, fix round 1 — the `habHold` reference claim.** See §5. The first round
   asserted `reference/habHold.png` "shows no such line" and called it stale. It draws the line.
   The claim was inherited from the very comment I was dispatched to correct and from a band scan
   that happened to be consistent with it; the picture was not opened. Both source comments and
   §5 are corrected, and §9.3 is withdrawn.

---

## 8 · Self-review

- **Traced across layers.** `RedesignClarityTab.swift` calls `RedesignClarityContent`'s
  memberwise init positionally-by-label; `habitRows` was therefore declared LAST with a default,
  and the call site compiles unchanged. Verified by grep over every `RedesignHabitsScreen(` and
  `RedesignClarityScreen(` call site (`DebugScreenRouter.swift:707-760`, nine `#Preview`s,
  `RedesignClarityTab.swift:88-97`) before adding a property.
- **Ran everything runnable.** Four test runs, three 22-node capture passes, nine mutant runs,
  one `compare.mjs` measurement, one band scan. No claim in this report rests on reading.
- **Boundary held.** `HabitsScreens.swift` and `ClarityScreen.swift` name no service, no
  `@EnvironmentObject`, no `@StateObject` — `WorthyHabitsPinTests
  .testNothingInThisDispatchReadsAServiceAnEngineOrAPersistedHabit` and
  `testAcceptanceSeven…` green. `@Environment(\.accessibilityReduceMotion)` is not
  `@EnvironmentObject` and does not trip the scan.
- **Copy law.** No member-facing string was written, changed, or regenerated. The two new
  strings in the code are `"Four habits, proposed."` / `"Six habits, proposed."` — P-14's own
  sentence shape, with the five-case returning `Copy.proposalHeadline` itself rather than a
  duplicate literal. `"Completed"`/`"Not completed"` are system-register accessibility values
  reused verbatim from the shipped card, not member copy.
- **Money path.** None of the nine files touched; `MoneyPathDigestPinTests` green in every run.
- **The failure this round taught, written down.** §5's first version asserted a fact about a
  PICTURE from a comment and a derived measurement, without opening the picture. Both inputs
  were consistent with the wrong answer, which is exactly why "reading lies by omission" is a
  rule and why the founder judges pictures. The band scan I ran was real; it just could not
  distinguish "the line is missing" from "the line is there and the glyphs are narrower",
  because I never asked it to. The shift sweep in §5 (2) is the measurement that can, and it is
  now the one on record.
- **Weakest point I know of:** the `toppedUp` relevance table is a *transcription* of
  `HabitRecommendationEngine.stressRelevance` and the two can drift, because the engine is the
  shipped quiz's and a redesign task does not edit it. There is no pin today asserting the two
  tables agree — a pin would have to reach a `private static` function. Recommendation in §9.

---

## 9 · Concerns, for the controller

1. **The cue is not announced to VoiceOver.** R-5 specifies `.accessibilityLabel(label)` on the
   row, which overrides the children — so once Task 1 supplies cues, a screen-reader user gets
   the habit and not its cue. Followed the ruling as written. **Recommendation for Task 1:**
   `label` becomes `cue.isEmpty ? label : "\(label), \(cue)"`, or the cue becomes an
   `.accessibilityHint`. One line, `HabitsContentBlocks.swift:703`.
2. **The transcribed relevance table has no drift pin** (§8). Suggest Task 1 adds a pin that
   compares `RedesignHabitsMapping.toppedUp`'s ordering against
   `HabitRecommendationEngine.recommend`'s on a fixed input set — the only way to notice the
   engine's table changing without reaching a private symbol.
3. **~~`reference/habHold.png` is stale~~ — WITHDRAWN 2026-09-15, fix round 1. It is not.** The
   reference is current and draws the FD-5 line; **CONF-20 / CONF-21 stand as the copy audit
   found them**, and nothing needs regenerating. What remains is the honest residual named in
   §5: `habHold` sits at 1.35% because six text runs set 3-21 device px narrower in the build
   than in the browser, plus the gated CTA label's 16.6% ink difference. The set-width drift is
   a corpus-wide property of the build, not a habHold defect, and the CTA-label band (≈0.13
   percentage points) is the one thing on this screen I did not get to the bottom of — worth a
   look in a later round, not a blocker.
4. **`RedesignHabitsScreen` now carries 8 props + 8 closures.** Task 1's container will pass most
   of them. If it starts to read badly, the fix is a small `Actions` struct, not fewer closures.
5. **The `TextField` overlay** (§1.5) keeps the capture exact but means the placeholder `Text`
   sizes the field: typed text longer than one line at 22pt will clip rather than wrap. It cannot
   happen from the fixture and cannot happen below ~30 characters; Task 1 should measure it with
   a real 60-character entry before shipping the pushed flow.
