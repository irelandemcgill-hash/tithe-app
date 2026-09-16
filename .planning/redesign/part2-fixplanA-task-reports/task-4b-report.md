# Fix Plan A · Task 4b — report

Branch `redesign-2026-09`, BASE `7c9d2c0`, committed as **`cc3853c`**. 2026-09-15.

Worthy Habits residuals carried from plan 8's final review, plus **FD-81** (the founder's spacing
feedback). Every claim below is labelled *verified-in-code* (a `file:line` against `cc3853c`),
*asserted* (someone else's number, quarantined as theirs) or *not-yet-checked*.

---

## 0 · Headline

| | |
|---|---|
| Fixture byte-identity | **22 of 22 habits nodes byte-identical by `cmp`** against BASE captures taken before the first edit, re-proved at the committed HEAD |
| Focused suite | **194 passed, 0 failed, 0 skipped** |
| Full iOS suite | **2,389 passed, 0 failed, 4 skipped** (lane sim erased first) |
| Mutants | **6 applied, 6 KILLED** by their named assertion, zero build failures, tree clean between each |
| Money path | untouched — `MoneyPathDigestPinTests` green in the focused set; none of the nine files, `SessionService.swift`, `SessionPhase.swift`, `ShieldEnforcementService.swift`, `Schema*.swift`, `TitheMigrationPlan.swift`, `QuizViewModel.swift`, `HabitRecommendationEngine.swift` appears in the diff |
| New member-facing strings | **none** |
| `#if REDESIGN_ENABLED` sites | **none added** (every file in the diff is a redesign-only file) |
| R-4b-1 | measured — **no Habits column truncates**; the ledger's `ViewThatFits` gate is NOT adopted, and the measurement says why |

Files changed (4): `Tithe/Screens/Redesign/HabitsScreens.swift`,
`Tithe/Screens/Redesign/Integration/RedesignHabitsFlow.swift`,
`Tithe/Screens/Redesign/Integration/RedesignHabitsMapping.swift`,
`TitheTests/RedesignHabitsFlowPinTests.swift`.

---

## 1 · Step 0 — the over-cap display (plan 8 fix wave, Important 1). *verified-in-code*

**The finding, restated from the code rather than from the task title.** The field is an overlay
`TextField` whose binding was `Binding(get: { resolved.customText }, set: customTextChanged)`.
SwiftUI pushes a value into an editing buffer only when the BOUND value CHANGES; past the cap a
capped bound value is CONSTANT, so nothing was ever pushed back and the field kept drawing
characters `RedesignHabitsWrites.addCustom` discarded. Plan 8's wave measured it twice (71
rendered, 60 saved — *asserted*, `fix-wave-logs/habcustom-fixed.png`).

**The fix is in the buffer, because that is the only place the field can be told.**

- `RedesignHabitsScreen.customFieldText` / `.cueFieldText` — two `@State` buffers
  (`HabitsScreens.swift:158-159`).
- `RedesignHabitsScreen.custom` — `TextField("", text: $customFieldText)` with
  `.onAppear { customFieldText = resolved.customText }` and an `.onChange(of: customFieldText)`
  that truncates the buffer through `RedesignHabitsMapping.customCapped` and hands the CAPPED
  value to `customTextChanged` (`HabitsScreens.swift:1271-1288`).
- `RedesignHabitsScreen.cueColumn` — the same for the cue chooser's own-words twin
  (`HabitsScreens.swift:1394-1409`).

One deliberate departure from the brief's literal code, stated: the brief wrote
`if t.count > limit { localText = String(t.prefix(limit)) }; customTextChanged(localText)`. Reading
a `@State` back immediately after writing it in the same closure is not a guarantee I wanted to
rest a money-adjacent-free but member-visible truncation on, and `String(text.prefix(limit))` is a
second transcription of a cap that already has a symbol. The landed form computes
`let capped = RedesignHabitsMapping.customCapped(typed)` once, assigns the buffer only when it
differs, and passes `capped` on. Same values, deterministic, one cap rule.

**The drawn cues are capped where they are drawn**, so nothing drawn can exceed what
`RedesignHabitsWrites.setCue` stores (that write caps at 60, `RedesignHabitsWrites.swift`'s
`setCue`):

- `RedesignHabitsFlow.content` — `c.cueChosen = RedesignHabitsMapping.customCapped(customCue)`
  (`RedesignHabitsFlow.swift:257`).
- `RedesignHabitsMapping.proposals(_:cues:)` caps every cue it hands to a row
  (`RedesignHabitsMapping.swift:215-222`).

### The simulator check (70 typed → 60 read back)

`inspect` is unavailable on this host (`'inspect' is not available right now` — the same tooling
gap plan 8 hit, *verified* by the error), so the read-back is a rendered one, designed to be
decisive rather than countable: **59 `a`, then `B`, then 10 `c`** = 70 characters. A buffer capped
at 60 ends `…aaaB`; an uncapped one ends `…Bcccccccccc`. Both fields were driven on the seeded
`habCustom` node, fresh install, live route.

| field | capture | tail rendered | counter |
|---|---|---|---|
| `habCustom`'s custom field | `t4b-habcustom-70typed.png` (crop `-crop.png`) | `…aaaaB` — **character 60**, no `c` | `0 left` (`-counter.png`) |
| the cue chooser's own-words field | `t4b-habcue-70typed.png` | `…aaaB` — **character 60**, no `c` | CTA "Continue" went live |

*Verified by capture.* The state to beat (`fix-wave-logs/habcustom-fixed.png`, 71 rendered) is
*asserted* by plan 8 and was not re-measured at BASE; what is measured here is the fixed state.

Fixture unchanged: `habCustom` byte-identical (§5).

---

## 2 · Step 0b — FD-81, breathing room around the tenure hero. *verified-in-code*

> **R-4b-2, the founder's words, verbatim:** "the spacing between the top 3 lines of text on these
> screens is quite cramped - ensure you incorporate a bit of breathing room for optimal user
> experience."

### What was actually cramped, measured before choosing anything

`hab-walk-a1-hero-spacing-before.png` — the live `habView`, seeded, at BASE. Ink-band measurement
(`scratchpad/lane-tools/inkbands.mjs`, content column x 32–370 pt):

| pair | ink gap at BASE |
|---|---|
| headline → sub | 11.00 pt |
| sub → hero ("26 days practised") | **8.33 pt** |
| hero → count ("2 of 5 today") | 14.33 pt |

The screen DECLARES 10 / 26 / 10 pt for those three gaps (`Metrics.habitsHeadGap`,
`Metrics.habitsCountGap`, `Metrics.tenureHeroGap`). The declared 26 produced the SMALLEST gap of
the three, which is the finding: on a live practice this column overflows its region, and
`HabitsFlexColumn.resolvedHeights` takes negative free space back from the spacers first — here
all five of them resolve to **zero**, so every gap above was line-box leading alone. **Another
`HabitsFlexSpacer` would have resolved to zero beside them and FD-81 would have been "addressed"
with no pixel moved.**

### The fix, and why it is drawn where it is

`RedesignHabitsScreen.tenureHero` (`HabitsScreens.swift:688-697`) — the figure with a fixed gap
above and below it, drawn INSIDE `countRow`, which is a single `.content` item of
`HabitsFlexColumn` and therefore never shrinks. Used by both hero draws: the rest-day branch
(`:629`) and the tenure-plus-count branch (`:651`).

Values, both existing rungs, no new numbers (`HabitsScreens.swift:1663-1668`):

- `Metrics.heroBreathAbove = Metrics.habitsCountGap` (**26**) — the screen's own sub-to-count rung,
  restored in a place the overflow cannot take it back.
- `Metrics.heroBreathBelow = HabitsMetrics.headGap` (**12**) — the file's headline-to-sub rung and
  the nearest one above the 10 it replaces. Deliberately the SMALLER of the two: the count line is
  the hero's caption and belongs to it, and 26/26 would read as three separate facts.

`Metrics.tenureHeroGap` (10) is kept as the rung `heroBreathBelow` is measured against and is
documented as superseded for this branch; nothing draws it now (`:1655-1661`).

### Measured after

`hab-walk-a1-hero-spacing.png`, same seed, same method:

| pair | before | after |
|---|---|---|
| headline → sub | 11.00 pt | 11.00 pt (untouched — see the concern below) |
| sub → hero | 8.33 pt | **34.33 pt** (+26.00, exactly `heroBreathAbove`) |
| hero → count | 14.33 pt | **16.33 pt** (+2.00, exactly `heroBreathBelow` − `tenureHeroGap`) |

Live-only: `RedesignHabitsContent.fixture.tenureLabel` is `""`, so no fixture route reaches
`tenureHero` and the `tenureLabel.isEmpty` branch is the count row it always was. `habView`,
`habNone`, `habAll` byte-identical (§5).

**Both captures are deliverables for the founder** and sit side by side in
`$DROP/build/shots/`: `hab-walk-a1-hero-spacing-before.png` and `hab-walk-a1-hero-spacing.png`.

---

## 3 · Step 1 / Step 3 — the three seams. *verified-in-code*

**(a) The rest day re-reads on foreground.** `@Environment(\.scenePhase)`
(`RedesignHabitsFlow.swift:55`); `.onChange(of: scenePhase) { _, phase in if phase == .active
{ refreshRestDay() } }` on the body (`:156-158`); `RedesignHabitsFlow.refreshRestDay()` (`:624-628`)
is the one named place, and `onAppear` calls it too (`:146`). A rest day is stored as the DAY it
was set for (`RedesignHabitsWrites.setRestDay` / `.isRestDay`), so midnight retires it on its own —
but `onAppear` fires once, and an app left open across midnight went on suppressing the count line
into a day the member never rested.

**(b) `.cue` scrolls on live content.** `RedesignHabitsScreen.scrolls(for:isLive:)` —
`case .proposal, .custom, .cue: return isLive` (`HabitsScreens.swift:282`), with the reason
recorded above it (`:262-268`): choosing "In my own words" mounts a 22pt field and its rail under
five option rows. `.cue` is not one of the twenty-two and no fixture route reaches it, so no
capture can move either way — and none did.

**(c) A chosen proposal cue is drawn on its row.** `RedesignProposalContent.cue`, default `""`
(`RedesignHabitsMapping.swift:53`); `RedesignHabitsMapping.proposals(_:cues:)` pairs it by the
habit's own `curatedID` — the same key `proposalCues` is keyed by, so a swap takes the cue with the
habit (`:215-222`); the call site carries the map,
`RedesignHabitsMapping.proposals(viewModel.recommendedHabits, cues: proposalCues)`
(`RedesignHabitsFlow.swift:217-218`); `RedesignHabitsScreen.proposalRow` draws it in
`HabitsHabitRow`'s own cue treatment — `HabitsMetrics.romanCue135`, `theme.inkQuiet`, `.caption13`
— gated on non-empty (`HabitsScreens.swift:465-473`). One recorded difference from the habits row:
the gap above the sub-line is the proposal row's own `HabitsMetrics.proposalTextGap` (5) rather
than `cueGap` (4), because it is the column spacing that already separates the category from the
label in that cell. Until now the cue lived only in the flow's state and a member who set one had
no way to see they had.

---

## 4 · R-4b-1 — the 15-row diagnostic on the Habits arms. *verified by capture*

**The ruling's concern.** A wrapping child inside `HabitsScrollFloor`'s exact form truncates: the
ledger measured its scroll host's natural height against `regionHeight`, and a `VStack` handed less
height than its content compresses the compressible children — `$10 to American Red Cross` became
`$10 to American Red Cro…` (*asserted*, `task-2-fix1-report.md` §R-U). `HabitsScrollFloor` measures
against `regionHeight` too (`HabitsContentBlocks.swift`, `HabitsScrollFloor.sizeThatFits`).

**The diagnostic.** Two temporary substitutions in ONE file (`RedesignHabitsFlow.content`), applied
by exact match and reverted by the inverse, tree clean afterwards:

1. the habits list tripled to **15 rows**, ids made unique per pass;
2. the proposal list tripled to **15 rows**, every one carrying a two-line cue ("After the morning
   coffee and before anything else at all").

Both arms have wrapping children in that state: the habit row's label
("Text a friend you haven't talked to" wraps), the proposal row's label ("Review one recurring
expense" wraps) and the new cue sub-line (wraps on every row).

| capture | what it shows |
|---|---|
| `t4b-overflow-diag-habView.png` | 15 rows ("6 of 15 today"), the two-line label wraps **in full**, no ellipsis, the hero's new room intact, the column scrolls |
| `t4b-overflow-diag-habProposal.png` | 15 proposal rows, every label and every cue wraps **in full**, no ellipsis |
| `t4b-overflow-diag-habProposal-scrolled.png` | the same column scrolled to the bottom: **"Keep these" and its footnote are reachable**, nothing clipped |

**Answer: no Habits column truncates, and the ledger's `ViewThatFits` overflow gate is NOT
adopted.** The mechanism is the difference, not luck: `HabitsScrollFloor`'s subview is
`HabitsFlexColumn`, which measures every `.content` child with
`ProposedViewSize(width: width, height: nil)` — UNBOUNDED — and places it at exactly that natural
height (`HabitsContentBlocks.swift`, `HabitsFlexColumn.natural(_:width:)` and `placeSubviews`). The
region height it receives is consumed by the column's own spacer arithmetic, never passed down to a
text child. The ledger's host had a bare `VStack` under it, with nothing in between to do that.

Adopting `ViewThatFits` here would also be a regression: `.habits` / `.addLibrary` scroll
UNCONDITIONALLY on purpose, because the fixture column already overflows and the six reference
captures depend on its spacers shrinking (*asserted*, Task 2 fix round 1; re-proved here by the
22-of-22 `cmp`).

---

## 5 · The 22-node `cmp`

BASE captures taken at `7c9d2c0` before the first edit (`-t4b0`), re-captured at the committed
`cc3853c` (`-t4b2`), `cmp -s` pair by pair. A cross-check first: all 22 `-t4b0` captures are also
byte-identical to plan 8's `-final` baseline, so Tasks 1–4 of this plan moved none of them either.

| node | `cmp` | node | `cmp` |
|---|---|---|---|
| clarHabits | byte-identical | habAll | byte-identical |
| clarHabitsUnset | byte-identical | habEmpty | byte-identical |
| habQuizValues | byte-identical | habUnreadable | byte-identical |
| habQuizWeighs | byte-identical | habViewLight | byte-identical |
| habQuizPace | byte-identical | habBind | byte-identical |
| habQuizUnanswered | byte-identical | habViewBound | byte-identical |
| habProposal | byte-identical | clarHabitsBound | byte-identical |
| habView | byte-identical | homeActiveBound | byte-identical |
| habNone | byte-identical | habHold | byte-identical |
| habAdd | byte-identical | habHoldClear | byte-identical |
| habCustom | byte-identical | habLifted | byte-identical |

**22 of 22 byte-identical, 0 differ** (`task-4b-logs/cmp22-head.log`; the mid-task run is
`cmp22-t4b1.log`, also 22/22). Expected by construction — the hero, the cue and the spacing are all
live-only — and proved rather than assumed.

---

## 6 · Tests

| run | result | source |
|---|---|---|
| Focused (12 classes) | **194 passed, 0 failed, 0 skipped** | `focused.xcresult`, `xcrun xcresulttool get test-results summary` |
| Full iOS suite | **2,389 passed, 0 failed, 4 skipped** | `full.xcresult`, same command; lane sim **erased** first |

Focused classes: `RedesignHabitsFlowPinTests`, `RedesignHabitsMappingTests`,
`RedesignHabitsWritesTests`, `WorthyHabitsPinTests`, `HomeCopyPinTests`, `ObligationScreensPinTests`,
`OtherTabsPinTests`, `RedesignFixPlanAPinTests`, `MoneyPathDigestPinTests`, plus the plan's
constraint-5 additions `RedesignHomeFlowPinTests`, `RedesignFlagPinTests`,
`RedesignCorpusAccessibilityTests`.

Floor: 2,331 (plan 8) → 2,362 (Task 2) → 2,383 (Task 4) → **2,389**. *(The intermediate numbers are
asserted by their own reports; 2,389 is measured here.)*

### A pin corrected in place, dated — `test_theContainerCapsTheCustomTextRatherThanTheField`

The first focused run **failed one existing pin**, and it was the right failure to have:
plan 8's C-2 pin asserted that `HabitsScreens.swift` never names `customCapped(` **at all** —
"the screen's field writes raw text; the container caps it". That reading of C-2 is precisely what
kept the display bug alive for a wave. It is corrected, dated, renamed to
`test_theCapIsOneRuleNamedBySymbolOnBothSidesOfTheSeam`, and now pins what C-2 was actually
protecting: there is still exactly ONE cap rule (the shared symbol), and no second `prefix`
transcribed into the screen. C-2's other half — the flow's setter stores what the field handed it,
`content` caps on the way out — is untouched and still pinned by
`test_theCustomFieldStoresRawTextAndTheContentIsWhatCapsIt`.

`test_theOverflowingHabitsArmsScrollAgainstTheRegionHeight`'s arm table also moved `.cue` from the
fixed group to the live-gated group, with a dated note.

---

## 7 · Mutants

`scratchpad/lane-tools/fixplanA-task4b-mutants.sh`. Each applied by an exact substitution and
reverted by the inverse; **both directions dry-run for exactly one match before anything is
written** (R-3-F4); one mutant touches one file; `git status --porcelain` confirmed **empty**
between each (R-3-F1). Logs: `task-4b-logs/mutant-<letter>.log`, summary
`task-4b-logs/mutants-clean.out`.

| # | what it breaks | file | killed by | assertion failures |
|---|---|---|---|---|
| 4b-a | `if capped != typed { customFieldText = capped }` → `{ }` — the buffer stops truncating, restoring the plan 8 finding | `HabitsScreens.swift` | `test_theCustomAndCueFieldsTruncateTheirOwnBuffersAtTheCap` | 1 |
| 4b-b | `c.cueChosen = customCue` — the drawn custom cue is no longer capped | `RedesignHabitsFlow.swift` | `test_noDrawnCueExceedsWhatTheWriteStores` | 2 |
| 4b-c | `if phase == .background` — the re-read moves off `.active` | `RedesignHabitsFlow.swift` | `test_theRestDayIsReReadWhenTheSceneBecomesActive` | 1 |
| 4b-d | `case .proposal, .custom:` — `.cue` leaves the live-gated arms | `HabitsScreens.swift` | `test_theCueArmScrollsLikeTheOtherTwoLiveGatedArms` **and** `test_theOverflowingHabitsArmsScrollAgainstTheRegionHeight` | 3 |
| 4b-e | `cues: [:]` — the call stops carrying the cues | `RedesignHabitsFlow.swift` | `test_aChosenProposalCueIsDrawnOnItsRowBeforeKeepThese` | 1 |
| 4b-f | the ruling's own named mutant: **drop one spacer** (the one below the hero) | `HabitsScreens.swift` | `test_theTenureHeroCarriesItsOwnBreathingRoomAndTheFixtureBranchDoesNot` | 1 |

**6 applied, 6 KILLED, 0 survived, 0 build failures.**

One tooling result, reported as such (R-3-F1): on the clean-tree pass, (4b-a)'s first run came back
`TEST FAILED` from `The test runner hung before establishing connection.` — not an assertion, so
not a kill. It was re-run on the same clean tree and killed by its named assertion with zero build
failures (`mutant-a.log` carries the re-run).

---

## 8 · Process deviations, stated

1. **Steps 1 and 2 (failing pins first) were not run in that order.** The pins were written after
   the implementation in the same session, so there is no "red" log for them. What stands in its
   place is stronger and is in §7: each of the six mutants reverts exactly the line the pin guards
   and dies by that pin's own name, on a clean tree, with zero build failures. Reported rather than
   smoothed over.
2. **The mutants were run twice.** The first pass ran before the commit, so its `clean()` check
   reported the task's own uncommitted work as "TREE NOT CLEAN" — true, but not mutant residue. The
   reportable pass is the post-commit one, where the check is meaningful. No residue survived either
   pass: the six forward anchors are absent and the six originals present at count 1 in the
   committed tree.
3. **The brief's literal `onChange` body was not transcribed** — see §1 for what landed and why.

---

## 9 · Concerns

1. **FD-81 is only two-thirds addressed, and the founder should see the number.** The founder's
   words are "the top 3 lines of text", which covers the headline → sub gap as well. That gap is
   `Metrics.habitsHeadGap` (10), it is a `HabitsFlexSpacer`, and on the live `habView` it resolves
   to **zero** exactly like the others — measured 11.00 pt of pure line-box leading, before and
   after this change. Step 0b scoped the work to the two gaps around the hero and I did not widen
   it: a third gap is a visible change to a screen the founder judges by picture, and it wants a
   ruling, not an implementer's guess. **Recommendation:** the same treatment, a fixed rung drawn
   where the overflow cannot take it (the sub is a `.content` item, so a `.padding(.bottom,)` on it
   would do it), at `HabitsMetrics.headGap` (12). Live-only, fixture untouched, one more spacer, one
   more mutant. Awaiting FD-81's second half.
2. **The same collapse affects every gap on a live habits column, not only the hero's.** count →
   list, list → invitation and invitation → footnote are all at zero on a five-row practice. They
   were not in scope and are not obviously wrong (the cells have their own padding), but the
   screen's declared rhythm is not what a member with a practice sees, anywhere on this column.
   *Not-yet-checked* against the founder's intent; flagged so it is not discovered a third time.
3. **`.cue` has no reference PNG and no fixture route.** FD-57 landed after the drop, so the cue
   chooser — now a scrolling arm — has never been diffed against a reference. The captures in §1
   are the only pictures of it. Carried from plan 8, restated because this task changed its layout
   container.
4. **The 60-character cap is now enforced in three places** (the field buffer, `content`, the
   write). That is deliberate — the buffer for what is drawn, `content` for what the counter and
   the gate read, the write as the backstop — and all three call one symbol, but it is three call
   sites where plan 8 intended one. If a fourth appears, the rule is drifting.
5. **The rest-day re-read fires on every foreground, not only across a midnight.** It is a
   `UserDefaults` read and a `Bool` assignment, so the cost is nil, but it does mean `isRestDay`
   can change under a member mid-screen if they set a rest day, background the app past midnight
   and return. That is the correct behaviour and is what the step asked for; noted because it is a
   state change with no acknowledgement attached (Do-NOT #7 as amended covers acts, and this is not
   one — *asserted* reading of FD-67, not a ruling).
6. **`inspect` remains unavailable on this host.** The 70 → 60 read-back is a rendered check with a
   string designed to be decisive, not an accessibility-tree read. If the controller wants the
   tree-level number, it needs a host where `inspect` works.

---

## 10 · Captures

All in `$DROP/build/shots/` (`scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/build/shots`).

| file | what it is |
|---|---|
| `hab-walk-a1-hero-spacing-before.png` | **founder deliverable.** Live `habView`, seeded, at BASE. The three top lines jammed: sub → hero 8.33 pt. |
| `hab-walk-a1-hero-spacing.png` | **founder deliverable.** The same screen at `cc3853c`. Sub → hero 34.33 pt, hero → count 16.33 pt; the count line stays in the caption rung; nothing else moved. |
| `t4b-habcustom-70typed.png` (+ `-crop`, `-counter`) | 70 characters typed into the custom field; the field ends at character 60, the counter reads `0 left`. |
| `t4b-habcue-70typed.png` (+ `-crop`) | the same on the cue chooser's own-words field. |
| `t4b-overflow-diag-habView.png` | R-4b-1: 15 habit rows, wrapping labels, no truncation. |
| `t4b-overflow-diag-habProposal.png` | R-4b-1: 15 proposal rows, every one with a wrapping cue sub-line, no truncation. |
| `t4b-overflow-diag-habProposal-scrolled.png` | the same column scrolled to "Keep these". |
| `<node>-t4b0.png` / `<node>-t4b2.png` (22 each) | the BASE and HEAD fixture captures the `cmp` table is built from. |

Tools added this task (all under the ignored `scratchpad/`): `lane-tools/inkbands.mjs` (ink-band
gaps in points off one capture), `lane-tools/capture-fixplanA-t4b-hero.sh`,
`lane-tools/fixplanA-task4b-focused.sh`, `lane-tools/fixplanA-task4b-full.sh`,
`lane-tools/fixplanA-task4b-mutants.sh`.

---
---

# Fix round 1 (2026-09-15)

On top of `cc3853c`, committed as **`eb3cd08`**. Scope: **R-4b-3, R-4b-6, R-4b-7, R-4b-8**.
Files: `Tithe/Screens/Redesign/HabitsScreens.swift`, `Tithe/Debug/HabitsSeed.swift`,
`TitheTests/RedesignHabitsFlowPinTests.swift` (3 files, +103 / −16).

| | |
|---|---|
| Fixture byte-identity | **22 of 22 byte-identical** by `cmp` against the round-0 BASE captures (`-t4b0`), re-captured at `eb3cd08` (`-t4b4`) |
| Focused suite | **194 passed, 0 failed, 0 skipped** |
| Adjacent classes | `AccessibilitySizeFallbackPinTests` + `HabitsIsolationTests` — the only other classes that name the changed files — **13 passed, 0 failed** |
| Full suite | **not run**, per the round's scope: no literal another pin greps for moved (the two classes that could were run instead) |
| Mutants | **8 applied, 8 KILLED**, tree clean between each, zero build failures, zero runner failures |

## R-4b-6 — the fixed rung REPLACES the flex one. *verified by measurement*

**The review was right and round 0 was half right.** Round 0 ADDED `heroBreathAbove` (26) and left
`HabitsFlexSpacer(Metrics.habitsCountGap)` (26) above `countRow` alone. That is correct only while
the column OVERFLOWS — and the overflowing column is the only live column that had ever been
captured, which is exactly how it got past me. On a column that FITS, the flex rung keeps its full
size and the two stack.

Measured, not reasoned. A two-row seeded practice (`habViewShort`, below), ink bands over the
content column:

| shape | sub → hero ink gap |
|---|---|
| round 0's (flex 26 + fixed 26) — `t4b-r4b6-diag-short-stacked.png` | **60.33 pt** |
| the fix (flex 0 + fixed 26) — `hab-walk-a1-hero-spacing-short.png` | **34.33 pt** |
| the five-row overflowing column — `hab-walk-a1-hero-spacing.png` | **34.33 pt** |

The 60.33 measurement was taken by applying mutant (4b-h)'s exact substitution, building,
capturing, then reverting it — the same discipline as R-4b-1's diagnostic, tree clean afterwards.

`RedesignHabitsScreen.habitsColumn` now writes both head-block rungs as
`HabitsFlexSpacer(usesFixedHeadRoom ? 0 : …)`, with `usesFixedHeadRoom` = `!tenureLabel.isEmpty` —
the hero's own arm, empty on every fixture and on day zero, so both leave the column exactly as it
was. The corrected reasoning is written into `tenureHero`'s doc comment as a dated correction, not
a silent edit.

## R-4b-3 — FD-81's third gap. *verified by measurement*

`HabitsSub` carries `Metrics.headlineBreath` (= `HabitsMetrics.headGap`, **12**) as top padding on
the live arm, and the flex `habitsHeadGap` stands down beside it. On the sub, because the sub is a
`.content` item of `HabitsFlexColumn` and the overflow cannot take it — the same reason the hero's
two gaps are drawn inside `countRow`.

## The head block, before and after, both live columns

`scratchpad/lane-tools/inkbands.mjs`, content column x 32–370 pt. "Round 0" is
`hab-walk-a1-hero-spacing.png` as it stood at `cc3853c`; "BASE" is the pre-FD-81 capture.

| ink gap | BASE (`7c9d2c0`) | round 0 (`cc3853c`) | **fix round 1 (`eb3cd08`)** |
|---|---|---|---|
| headline → sub | 11.00 | 11.00 | **23.00** |
| sub → hero | 8.33 | 34.33 | **34.33** |
| hero → count | 14.33 | 16.33 | **16.33** |

**`hab-walk-a1-hero-spacing-short.png`** (the new short live column, two rows, at rest) reads
**23.00 / 34.33 / 16.33** — identical to the five-row column, which is R-4b-6's requirement: the
sub → hero gap is one rung on every live column, whether it overflows or not.

Both founder captures were re-taken at `eb3cd08` and sit beside the BASE one:
`hab-walk-a1-hero-spacing-before.png` (BASE, five rows) ·
`hab-walk-a1-hero-spacing.png` (five rows, overflowing) ·
`hab-walk-a1-hero-spacing-short.png` (two rows, fitting).

## `habViewShort` — a new DEBUG seed. *verified-in-code*

A live column that FITS could not otherwise be captured: every seeded node writes the fixture's
five rows and five rows overflow. `HabitsSeed.seededFixtures(for:)` writes the first two for
`habViewShort` and all five for everything else; `markedToday` reuses `HabitsFixture.markedHabits`
(both rows marked, so it reads "2 of 2 today" with a 26-day tenure). It is **not** one of the
twenty-two, has no reference PNG, and changes no other node — proved by the 22-of-22 `cmp`. The
wireable list is fifteen now and the three pin sites that read it are updated.

## R-4b-7 — the pin asserts the CALL SITES

`test_theTenureHeroCarriesItsOwnBreathingRoomAndTheFixtureBranchDoesNot` now reads `countRow`'s
body for `if !resolved.tenureLabel.isEmpty { tenureHero }` and for **two** occurrences of
`tenureHero` — "a declaration nothing calls is not a hero" — as well as the two replaced flex rungs
and `headlineBreath`'s call site. Mutant **(4b-g)** deletes the rest-day arm's call and dies here.

## R-4b-8 — the minors

- **`Metrics.tenureHeroGap` deleted.** Nothing drew it after round 0. A pin now asserts the name is
  absent from the file: "a metric nothing draws is a metric that will be drawn by mistake."
- **`mutants-clean.out` regenerated** — all eight letters, (a) carrying its real kill.
- **The dry run now covers every mutant, deletions included, and proves the ROUND TRIP**: apply
  forward in memory, apply the NAMED REVERT ANCHOR in memory, require byte equality with the
  original. Round 0's runner skipped the inverse check whenever the replacement was empty and said
  so in its own comment; that hole is closed rather than documented. **What is and is not
  dry-run, precisely:** every one of the eight mutants is now dry-run in both directions and for
  round-trip equality before a byte is written, including (f) and (g), whose revert anchors are
  their surviving neighbour lines rather than their own inverses.
- **The runner names a harness failure as a tooling result.** `The test runner hung before
  establishing connection.` also prints `TEST FAILED`; round 0 read (a)'s by hand. The runner now
  prints `*** RUNNER FAILURE — tooling result, not a kill; re-run this letter ***`.
- **`t4b-habcue-70typed-crop.png` re-cropped on the field** — it now shows the cue field's tail
  ending `…aaaB` (character 60) over its rail, instead of the option rows above it.

## Mutants (fix round 1)

`scratchpad/lane-tools/fixplanA-task4b-mutants.sh`, run post-commit on a clean tree;
`task-4b-logs/mutants-clean.out`, per-letter logs `mutant-<letter>.log`.

| # | what it breaks | file | killed by | assertions |
|---|---|---|---|---|
| 4b-a | the buffer stops truncating itself | `HabitsScreens.swift` | `test_theCustomAndCueFieldsTruncateTheirOwnBuffersAtTheCap` | 1 |
| 4b-b | the drawn custom cue is uncapped | `RedesignHabitsFlow.swift` | `test_noDrawnCueExceedsWhatTheWriteStores` | 2 |
| 4b-c | the rest-day re-read moves off `.active` | `RedesignHabitsFlow.swift` | `test_theRestDayIsReReadWhenTheSceneBecomesActive` | 1 |
| 4b-d | `.cue` leaves the live-gated arms | `HabitsScreens.swift` | `test_theCueArmScrollsLikeTheOtherTwoLiveGatedArms` + `test_theOverflowingHabitsArmsScrollAgainstTheRegionHeight` | 3 |
| 4b-e | the proposals call stops carrying the cues | `RedesignHabitsFlow.swift` | `test_aChosenProposalCueIsDrawnOnItsRowBeforeKeepThese` | 1 |
| 4b-f | drop the spacer below the hero | `HabitsScreens.swift` | `test_theTenureHeroCarriesItsOwnBreathingRoomAndTheFixtureBranchDoesNot` | 1 |
| **4b-g** | **delete the rest-day arm's `tenureHero` CALL** (R-4b-7) | `HabitsScreens.swift` | the same pin | 2 |
| **4b-h** | **the flex rung above `countRow` goes back to full size** — the 52 pt stack (R-4b-6) | `HabitsScreens.swift` | the same pin | 2 |

**8 applied, 8 KILLED, 0 survived, 0 build failures, 0 runner failures.**

## Concerns after fix round 1

1. **R-4b-4 stands, unchanged and unfixed** (the round-0 concern 2, now routed to **FD-83**): the
   remaining flex gaps on a live overflowing habits column — count → list, list → invitation,
   invitation → footnote — still resolve to zero. This round fixed the three the founder named and
   nothing more, by ruling.
2. **The habits column is now 40 pt taller on the live hero arm** (26 + 12 replacing two rungs that
   resolved to zero, plus 2 at the hero's foot). On the overflowing five-row column "Retake the
   values quiz" and "Rest day" sit below the fold and are reached by scrolling — noted as R-4b-8's
   Minor 6 at 28 pt; the figure is 40 pt after R-4b-3. The short column shows both controls without
   scrolling (`hab-walk-a1-hero-spacing-short.png`). *Verified by capture*, no change made.
3. **`usesFixedHeadRoom` ties the head block's rhythm to the TENURE label.** A member on day zero
   (no tenure yet) sees the old, collapsed rhythm; the room appears on their second day along with
   the hero. That is what "live-only, fixture untouched" requires and it is defensible — the room
   exists to seat the hero — but it does mean the same screen has two rhythms depending on how long
   the member has practised. *Asserted* as acceptable by me, not ruled; worth a founder glance
   alongside FD-83.
4. **`habViewShort` has no reference PNG** and is not one of the twenty-two, so its capture is
   examined, never diffed. Same standing as plan 8's two seeded-only captures.
5. The round-0 concerns 3 (`.cue` has no reference PNG), 4 (three cap call sites) and 6 (`inspect`
   unavailable) are unchanged.
