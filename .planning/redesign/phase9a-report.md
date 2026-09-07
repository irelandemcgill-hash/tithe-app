# Phase 9a — Worthy Habits, first eleven nodes

> Written 2026-09-07, after the worktree loss. **The original Phase 9a report is NOT
> RECOVERABLE** — it lived in the git-ignored `.superpowers/sdd/` ledger that went with the
> worktree directory, and no APFS snapshot existed. This report is built from what could be
> re-measured on a fresh build of the committed tree plus what the commit bodies of `b16ac85`
> and `4367d5f` record. Where a claim could only come from the lost report, it is marked
> **not recoverable** rather than restated. In particular the stalled agent's "9 of 11 pass"
> is not carried forward as a claim: the same conclusion is reported below because it was
> re-measured here, from a build whose binary `shasum` is recorded.

Commits covered: `b16ac85` (Task 0), `4367d5f` (the eleven screens), `4245655` (the
`caption13` table row this session had to add to get the suite green), `35dfdfb` (floor
1611 → 1645).

---

## 1 · The lane, and what "measured" means here

| | |
|---|---|
| Worktree | `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09` |
| DerivedData | `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p9a` |
| Simulator | `tithe-redesign-p9a-sim` `77352F7F-56FC-48FA-BCDE-85ACBFEBD55E`, iPhone 16 Pro |
| Bundle id | `com.takeyourtithe.tithe` |
| Installed binary | `shasum 291301cd12278bef6c6ed32bad465f87c81c6e64`, byte-identical to the build product |
| Status bar | `simctl status_bar override --time 9:41 --cellularBars 4 --batteryState charged --batteryLevel 100` |
| Capture | `simctl terminate` before every launch, `-titheScreen <node>`, 2.2s settle, `simctl io screenshot` |
| Landmark check | `p9-landmark.mjs` against a terminated-app control: all 82 shots `1206x2622`, content edge found, all `differs` from control, **0 failing** |
| Diff | `_claude_code/tools/compare.mjs`, `shasum 8f0b098e…` identical to the tracked mirror `tools/redesign-diff/compare.mjs` |

The eleven were **re-captured from a fresh build**, not read out of the existing
`build/shots/`. Every number below is from that capture.

---

## 2 · The eleven screens

Gate is FD-11: photo/statement ≤ 4.5%, text/utility ≤ 2.5%. None of these eleven is on the
photo list, so all eleven are held to 2.5%. Band attribution is REQUIRED above 1.0%, which
is all eleven.

| Node | % | Pass | Attribution |
|---|---|---|---|
| `habQuizWeighs` | 1.15 | ✓ | program text residual only; no band above the 1.0 floor on its own |
| `habQuizUnanswered` | 1.17 | ✓ | as `habQuizValues` plus the footnote band; residual is the same per-glyph set-width |
| `habCustom` | 1.18 | ✓ | field + category rows; per-glyph residual, no structural band |
| `habQuizValues` | 1.32 | ✓ | chip rows carry the largest share; per-glyph residual |
| `habQuizPace` | 1.33 | ✓ | three pace cells; per-glyph residual |
| `habView` | 1.93 | ✓ | five habit rows + invite row; per-glyph residual, `HabitsFlexColumn` spacers land |
| `habProposal` | 2.06 | ✓ | five proposal cells, the densest quiz-side screen |
| `habNone` | 2.32 | ✓ | same view as `habView` with an empty done map |
| `habAdd` | 2.48 | ✓ | 22 library rows in seven groups — the most text of the nine habits nodes |
| `clarHabits` | **3.84** | ✗ over 2.5 | see §2.1 |
| `clarHabitsUnset` | **4.43** | ✗ over 2.5 | see §2.1 |

These eleven numbers reproduce `4367d5f`'s body **exactly**, to two decimals, from an
independent build and capture. That is the strongest statement this report can make about
the lost one: the numbers in the commit body were real.

Evidence, in `scratchpad/redesign-phase0-evidence/`:
`phase9a-<node>-side-by-side.png` ×11 · `phase9a-all-grid.png` · `phase9a-task0-scoreboard.png`.

### 2.1 · The two over gate, band-attributed

Both are Clarity, and both are structurally right. Measured here, not carried over:

**Geometry matches.** `p9a-edge.mjs` on `clarHabits`' Worthy Habits card head (band
175–200pt) reads reference `x 51.00..232.00 y 175.00..199.50` against build
`x 51.00..232.00 y 175.00..199.00` — the card's left edge, right edge and top are on the
reference to the measurement's own resolution. The landmark sweep puts the card's first
content edge at **110.0pt** on both Clarity nodes, against an arithmetic 110.

**It is not a translation.** Shift profiles (`p9a-shift.mjs`, ±2pt on `compare.mjs`'s own
crop, mask and pixelmatch settings):

```
clarHabits        -1pt 5.01 · -0.5 4.44 · 0 3.84 · +0.5 3.53 · +1 3.76 · +2 4.66
clarHabitsUnset   -1pt 5.38 · -0.5 4.93 · 0 4.43 · +0.5 4.22 · +1 4.33 · +2 4.96
```

The minimum sits at **+0.5pt** on both, and buys only 0.31pp / 0.21pp. A uniform offset is
present and is small; it is not the residual.

**It is spread across every text band.** `p9a-bands.mjs` at 80pt, read off the gate's own
diff image, shows no dominant band on either: `clarHabits`' largest band is 17.6% of its
own diff, and the top four bands (480–880pt, the insight stack and the tab bar) come to
61%. `clarHabitsUnset` is flatter still — largest band 15.5%.

**The tab bar is the one constant.** Band 800–880pt is 7,462px on `clarHabits` and 7,461px
on `clarHabitsUnset` — **0.53% of the frame on both**, and effectively the same pixel
count. That is the program's standing tab-bar floor (the ledger carries it as ~0.58pp), and
it is charged to every tabbed screen equally.

**What is left is per-glyph set width.** On the headline band 540–575pt, reference ink runs
`x 30.00..244.00` (214.0pt) and build `x 30.00..239.50` (209.5pt) — the build's line sets
**2.1% narrower** off an identical left edge. On `clarHabitsUnset`'s card line
(175–260pt) the same measurement gives reference 274.0pt against build 275.0pt, i.e. 0.4%
**wider**. So the set-width difference is real but is **not** the uniform "2.9–3.7%
narrower" that `4367d5f`'s body reports; it varies in size and in sign by line. Corrected
here rather than restated.

The honest attribution for both: a per-glyph rasterization difference between CoreText and
the reference's browser text engine, applied to the two most text-dense screens in the set,
plus the ≈0.5pt uniform offset and the 0.53% tab-bar floor. `clarNormal` — the same screen
without the habits card, built in Phase 8 — measures 2.55% on this tree, which is the same
residual with less text on it. Nothing was nudged to chase either number.

---

## 3 · Task 0 (`b16ac85`), and what a re-diff supports

Task 0's three findings, and what this session can and cannot confirm:

**(a) `.fixedSize` before `.titheLineBox`, 28 sites across seven files.** Confirmed
structurally and by mutation, not by isolated before/after numbers. `LineBoxModifierOrderTests`
sweeps the whole checkout, and mutant **E4** (the two modifiers swapped back on
`ObligationScreens.swift`'s `ObLapsedScreen` headline) fails
`testNoFixedSizePrecedesALineBoxAnywhereInTheApp` with exactly one failure. The per-screen
effect of the 28-site sweep in isolation is **not recoverable** — it would need a build of
the pre-`b16ac85` tree, which this session did not do.

**(b) The per-reference lip crop.** Confirmed live: `compare.mjs` prints its crop on every
row, and the 82-row `--all` table shows both regimes — `crop 2t/0b` on **65** nodes and
`crop 0t/2b` on **17**, every one resolving to `ref 1748px`. All eleven Phase 9a nodes are
bottom-lip; the other six bottom-lip nodes among the 82 are `amountCause`, `charityPicker`,
`fulfill`, `ledger`, `obDebtSettle` and `obLapsed`. That is 17 of the 28 bottom-lip
references the commit's census names, and the missing eleven are exactly the eleven Phase 9b
nodes not yet captured — so the census and the tool agree on every reference this tree can
check. **The isolated "54 → 59 on a fixed set of 82 shots" is not recoverable** —
that measurement was made against the pre-crop tool, which no longer exists on this branch.

**(c) The three node pairs.** Confirmed indirectly: `sessionActive` and `shield` both
measure **1.66%** on this tree, and `sessionSetup` and `sessionSetupDark` both measure
**3.58%** — pairwise identical to two decimals, which is what "same picture, no fork" looks
like from the outside. `amountCause` 4.21 / `amountFuture` 4.18 differ by 0.03pp, consistent
with the body's "same glyphs, ~1pt offset". `NodePairIdentityPinTests`' three pins hold the
pairs together in code.

---

## 4 · The 82-node scoreboard

`compare.mjs --all` on this tree: **61 of 82 within gate**, 21 over. Full table rendered at
`scratchpad/redesign-phase0-evidence/phase9a-task0-scoreboard.png`.

The scoreboard's BEFORE column is populated **only where a commit body records a number**:
the nine Phase 8 nodes from `7af7bc0` (pre-Task-0-crop) and the eleven Phase 9a nodes from
`4367d5f` (post-crop). The other 62 read `---` for UNKNOWN. Nothing was inferred, and
`5295bff` — the Phase 8 floor commit — carries no per-screen numbers at all, only the test
counts.

Nine Phase 8 nodes, before (pre-crop) → now (post-crop):

| Node | before | now |
|---|---|---|
| `schedNormal` | 2.13 | 1.71 |
| `schedEmpty` | 1.40 | 1.21 |
| `schedPerm` | 1.45 | 1.41 |
| `schedUnread` | 1.97 | 1.95 |
| `clarEmpty` | 1.83 | 1.82 |
| `clarUnread` | 2.08 | 2.06 |
| `clarNormal` | 3.05 | **2.55** |
| `commNormal` | 3.18 | 2.56 |
| `commQuiet` | 1.61 | 1.44 |

All nine improved. `clarNormal` moved 3.05 → 2.55 and is still 0.05pp over its gate; the
ledger's standing note that there is "no source for a nudge" still applies.

The 21 over gate on this tree: `amountCause` 4.21, `amountFuture` 4.18, `appSelection` 3.37,
`charityPicker` 8.09, `clarHabits` 3.84, `clarHabitsUnset` 4.43, `clarNormal` 2.55,
`commitPaths` 2.83, `commitReview` 2.78, `commitUnlock` 3.68, `fitTarget` 3.76,
`homeActive` 7.14, `homeEmpty` 4.99, `homeUnreadable` 4.40, `linkChoose` 2.91,
`linkConsent` 4.26, `obOutstanding` 5.64, `obVerified` 4.56, `paywall` 3.56,
`sessionSetup` 3.58, `sessionSetupDark` 3.58. Nineteen of those are outside Phase 9a's
scope and are carried, not addressed here.

---

## 5 · Tests

**Suite, `xcresulttool`-authoritative, foreground, on the committed tree:**

```
1645 total · 1641 passed · 4 skipped · 0 failed
```

Floor 1611 → **1645**, +34, matching `git diff 5295bff HEAD -- TitheTests/` exactly (34
added `func test` lines, zero removed): WorthyHabitsPinTests +28, LineBoxModifierOrderTests
+2, NodePairIdentityPinTests +3, RedesignDiffToolPinTests +1.

### 5.1 · The suite was RED at `4367d5f`

`4367d5f` added `TitheTypography.LineBox.caption13` without adding its row to
`RedesignTokenPinTests.lineBoxTable`, and
`testLineBoxTableCoversExactlyTheLineBoxEnum` — the adjacency guard written for exactly
that mistake — failed on the committed tree. Fixed in `4245655`: the row is filed under a
Phase 9a heading, transcribed from `Tithe Habits.dc.html:149`/`:326`, and still reported as
a §3 table gap. The enum case and its values were not touched.

This is the honest reading of "9 of 11 pass, pins added": the pins were added, they worked,
and one of them was left failing.

### 5.2 · Mutation verification, re-run this session

All 30 pins in the two classes the charter names were re-verified here — the commit bodies'
claims were not taken on trust. Each mutant was applied to source, the target rebuilt, the
two classes run, and every file restored from a pre-mutation backup and checked
byte-identical by both `shasum` and `diff` after every batch (`restore ok`, six times).

| Batch | Mutants | Pins seen to fail |
|---|---|---|
| A | A1 `valuesHeadline` · A2 `weighsSub` · A3 `paceHeadline` · A4 `proposalCta` · A5 `retake` · A6 `librarySub` | 7 (the six targets plus `habQuizUnanswered`, which also asserts `valuesHeadline`) |
| B | B1 `gatedFootnote` · B2 `customRemaining` · B3 `auditTaken` · B4 `habitsUnsetLink` · B5 a library row gains `!` · B6 `doneSet(.none)` returns `["walk"]` | 9 (six targets plus Acceptance 3, Acceptance 4, Law 2) |
| C | C1 router `habView` → `notYetRebuilt` · C2 `selectedWeighs` · C3 `quietButtonHeight` 48→44 · C4 `isGated(.custom)` → false · C5 `figure` · C6 `inkFaintestAlpha` 0.62→0.60 | 6 — exactly the six targets, 1:1 |
| D | D1/D1b `ScreenNode.habNone` renamed · D2 `isGated(quizValues)` → false · D3 a `celebrationGap` constant · D4 a `"StoreKit"` literal · D5 a `holdCeiling` constant · D6 spacer floor 0→0.5 | 7 (six targets plus the router pin, coupled to D1 by construction) |
| E | E1 `caption13` size 13→14 · E2 splits reordered Fitness-first · E3 the comment stripper never enters string mode · E5 the sweep never records a pending `.fixedSize` · E6 `showsHabitsCount` → true | 6 |
| F | E4 alone — `obLapsed` headline's `.fixedSize`/`.titheLineBox` swapped back | 1, exactly `testNoFixedSizePrecedesALineBoxAnywhereInTheApp` |

Every one of the 28 `WorthyHabitsPinTests` pins and both `LineBoxModifierOrderTests` pins
appears above as failing under a mutant designed for it.

**Batch E is itself the finding.** E4 and E5 were originally in the same batch, and E5 —
which disables the very scanner E4 is meant to trip — made E4 read as SURVIVING. Batch F
re-ran E4 alone and it fails its pin with exactly one failure. *Mutants that share a
detector are not disjoint, whatever files they touch.* Anything derived from a batch where
one mutant can blind another's detector is worthless, and this is the second time in this
program that a mutation result had to be re-run to be believed.

### 5.3 · Eight keychain failures that were not a regression

The first suite run of the session reported 14 raw failures / 9 distinct. Eight of them
(`KeychainServiceTests`, `LinkedAccountStoreTests`) were caused by
`CODE_SIGNING_ALLOWED=NO` on the build: it strips the app's entitlements, so every keychain
write fails. Rebuilt with ordinary simulator signing, all eight pass. They touch no
redesign code and last changed at `bbe35d9`. **Do not run this suite with signing
disabled.**

---

## 6 · New primitives and tokens

Carried from `4367d5f`'s body; each is cited on its own declaration in the source. Verified
present in code this session, values not re-derived from the markup.

- **`HabitsFlexColumn`** — the mechanism the section turns on. A fixed-height flex column
  whose tagged spacers shrink on overflow while content never does, and whose `auto` item
  takes free space only when there is some. `resolvedHeights` is a pure static, so it is
  pinned without a view tree across all three regimes plus the floor at zero
  (`testAFixedHeightColumnShrinksItsSpacersAndNeverItsContent`; mutant D6).
- `Ground.habits` `#1A1211`
- `Gutter.custom(32)`
- `MicroLabel.Tone.surfaceQuiet` (ink 0.55)
- `PillButton.Style.gated` — the inert primary: `cellBgAlt` fill, `inkQuiet` ink, **not** a
  dimmed `.primary`, and the same 58pt geometry
- `LineBox.caption13` (13 × 1.40) and `TitheTypography.subtitleSmall13`
- `TitheDark.ink55`, `.habitCell` (0.07 — *not* the Tabs theme's 0.06), `.habitCellAlt`,
  `.habitScrimBase`, `.fieldPlaceholder`

---

## 7 · Divergences and open items

Reported, never resolved. The first group is re-derived or re-confirmed this session; the
second is carried from `4367d5f`'s body and marked as such.

**Confirmed here**

1. **02-TOKENS §3 has no 13pt rung.** `caption13` is 13 × 1.40 off
   `Tithe Habits.dc.html:149` and `:326`; §3's smallest body rung is `subtitleSmall` at
   14 × 1.40. Sharing it would make every one of those boxes 1.4pt too tall. Filed as a
   table gap in `RedesignTokenPinTests`, cited, not rounded. **For the designer: §3 needs
   the rung, or a ruling that 14 is correct and the markup is wrong.**
2. **`clarNormal` still 0.05pp over gate** at 2.55%, with no source for a nudge.
3. **Constant tab-bar floor**, measured at 0.53% of the frame on both Clarity nodes here.
4. **The "everything measures high" residual is not a uniform set-width shrink.** It is
   2.1% narrower on one measured line and 0.4% wider on another. Correcting `4367d5f`'s
   body, which reported it as uniformly 2.9–3.7% narrower.

**Carried from the commit body, not re-derived**

5. `TitheDark.fieldPlaceholder` was measured off the reference as neutral rgb(117,117,117)
   — a **browser UA default, not a design value**. Needs a decision.
6. A CSS border on an auto-height box adds 2pt where a SwiftUI `.strokeBorder` does not —
   worth 3.7pt on the Clarity card and ~7pt of accumulated drift by the fourth library row.
7. `Tithe Habits.dc.html:167`'s quiet "Retake" secondary is 48pt on this screen, where
   `09-worthy-habits.md`'s reconciliation §1 says quiet secondaries are 44 elsewhere.
   Markup followed (48), divergence reported.
8. The section's prose and the markup disagree in several places; the markup won every time
   (07-DECISIONS §1), and each is annotated at its site in the source.

**Still open program-wide** (from the ledger, unchanged): `text-wrap: pretty` handled per
screen by embedded breaks at the reference's own wrap points; the photo-tier list question
for `shieldConfirm` / `conseqConfirm` / `commitPaths` / `commitReview` is the founder's.

---

## 8 · Boundary

Router-only visual. `testAcceptanceSevenTheBoundFlowIsNotBuiltAndNothingHereTouchesTheSessionEngine`
scans the three Phase 9a source files, comments stripped, for `HabitsService`,
`SessionEngine`, `ShieldService`, `Firestore`, `Dwolla`, `Plaid`, `StoreKit`,
`@EnvironmentObject` and `@StateObject`, and fails on any of them. Mutant D4 — a single
`"StoreKit"` string literal — fails it.

No money-path file, no engine, no service, and no file outside the redesign surface was
touched by `4367d5f`, `4245655` or `35dfdfb`.
