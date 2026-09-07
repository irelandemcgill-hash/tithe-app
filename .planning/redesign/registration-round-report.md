# Reference-registration round, `redesign-2026-09`

Work order: the program-wide reference-registration finding the nav-chrome geometry round
handed to the tool (`nav-geometry-round-report.md` §0 and §5 item 4), then the three measured
layout defects that round filed and did not fix (§5 items 1-3). Written incrementally, one
section per unit, as each is verified. Every number is produced in this session unless it is
labelled *asserted-by-others*.

## Lane

| thing | value |
|---|---|
| worktree | `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09` |
| base | `bc731e2` (the ledger commit after `17f171b`) |
| DerivedData | `~/Library/Developer/Xcode/DerivedData/tithe-redesign-polish` (reused) |
| simulator | `tithe-redesign-p10-sim` (iPhone 16 Pro, iOS 26.2), booted, reused |
| bundle id | `com.takeyourtithe.tithe` |
| gate | FD-11 with FD-16's tier list — photo <= 4.5%, text <= 2.5%; band attribution above 1.0% |
| suite floor at entry | `MIN_IOS_TESTS=1798` |
| shots at entry | `build/shots/` == `build/shots-nav-all/`, byte-identical on all 99 (`cmp`), i.e. the nav round's final captures from binary `a9161a62…` |

---

## PART A · Reference registration — the tool, program-wide

### A.0 What a reference PNG actually contains — measured three ways

The nav round measured, from the app side, that "a markup `top:T` lands at raw reference pt
`T + 2`" and that `compare.mjs` crops one of those two points and keeps the other. This
section measures the same thing from the tool side, decides the crop, and isolates its effect.

**(a) The live DOM** (`_claude_code/tools/zzr-domreg.mjs`, new — same server, viewport,
`deviceScaleFactor: 2`, `scrollIntoView` and waits that `capture-references.mjs` uses).
For all three probed frames — `Flow - Home.dc.html::Default entry`,
`Flow - Session Loop.dc.html::Shield — confirm`, `Flow - Settings.dc.html::History` — the
`[data-screen-label]` element reports **identical** geometry:

```
borderBox   402 x 874        boxSizing border-box     borders T1px R1px B1px L1px
contentBox  400 x 872        clientLeft/clientTop 1/1  padding 0   overflow hidden
```

and the imported screen inside it (the `<dc-import name="Tithe Prototype" node="…"
hint-size="402px,874px">` subtree, e.g. `Flow - Home.dc.html:137`) measures, in the frame's
own border-box coordinates:

```
depth 0  div   top 1   left 1   400 x 874
depth 1  div   top 1   left 1   400 x 874
depth 2  div   top 1   left 0   402 x 874     <- the screen itself
```

**The screen is its full 402pt wide and flush with the border box's LEFT edge, but pushed
down 1px by the TOP border and then clipped at 874.** That asymmetry — full width, offset
height — is the entire defect, and it is why the horizontal axis never carried the error the
vertical one did.

**(b) The raster's own pixels** (`zzr-profile.mjs`, new — first and last six rows and columns,
sampled across the other axis). Identical structure on all three references:

| rows | content |
|---|---|
| 0-1 | page ground `rgb(240,238,230)` (`rgb(250,248,240)` on the paper sheets) — the lip |
| 2-3 | frame border ink `rgb(29,21,21)` |
| 4..1747 | **the screen** — 1744 rows = 872pt |
| 1748-1749 | frame border ink, painted over screen 872..873 |

| cols | content |
|---|---|
| 0-1 | frame border ink, painted over screen x 0..1 |
| 2..801 | screen |
| 802-803 | frame border ink, painted over screen x 400..402 |

804 = 402pt @2x with nothing left over; the border box's 1748 rows = 874pt @2x with nothing
left over. **The scale is exactly 2 px/pt on both axes** — there is no misfit to resample
away. A census of all 99 references (`zzr-census.mjs`) confirms it: every one is 804x1750
with a 1748-row border box and border ink first/last at cols 0/803; 71 carry the lip on top
(`rows 2..1749`) and 28 on the bottom (`rows 0..1747`), which reproduces the split the old
block recorded.

**(c) Landmarks, reference vs build** (`zzr-landmark2.mjs`, new — ink-box top, ink-box mid and
luminance-weighted centroid, so no single threshold artefact carries the claim; build 3x,
reference 2x). Deltas are **reference minus build, in points**:

| node | landmark | OLD crop (border box) | NEW crop (screen origin) |
|---|---|---|---|
| `shieldConfirm` | Tithe wordmark svg (`Tithe Shield.dc.html:113-114`) | top **+1.00** mid **+1.00** cen +1.17 | top **0.00** mid **0.00** cen +0.17 |
| `setHistory` | back chevron svg (20x20 @ screen 78) | top +0.67 mid **+1.00** cen +1.01 | top -0.33 mid **0.00** cen +0.01 |
| `homeIdle` | "Thursday, Aug 28" (screen box top 64) | top 0.00 cen +0.12 | top -1.00 cen **-0.88** |

The two **geometric** landmarks — svg artwork, no font metrics on either side — carried the
full 1pt at the old crop and register to **0.00pt** at the new one. `homeIdle`'s only
top-anchored landmark is a text run and reads the other way; §A.1 separates the two causes.

### A.1 `homeIdle`'s dissenting landmark, resolved by band

A per-100pt-band shift sweep (`zzr-bandshift.mjs`, new — for each band, which reference crop
offset in device rows minimises the diff; `s=0` is the old border-box crop, `s=2` the new
screen-origin one):

```
homeIdle       s=-2   s=-1   s= 0   s= 1   s= 2   s= 3   s= 4
  70-170pt     4.95   3.69   2.36   1.40   1.09*  1.51   2.57
 170-270pt     3.36   2.50   1.59   0.89   0.03*  0.83   1.55
 270-370pt     5.44   3.88   2.35   1.04   0.17*  1.44   2.98
 370-470pt     9.55   7.01   4.20   2.69*  3.22   5.05   7.85
 (…lower bands drift to s=1, then s=0)
shieldConfirm  70-170pt  1.11  0.94  0.72  0.51  0.26*  0.40  0.64
setHistory     70-170pt  1.58  1.18  0.74  0.21  0.13*  0.49  1.10
```

**The top band minimises at the new origin on all three nodes**, and on `homeIdle` the
170-270 and 270-370pt bands land at **0.03%** and **0.17%** there — 200pt of screen matching
almost exactly. The whole-frame sweep agrees (`zzr-shift.mjs`): homeIdle 2.149% at the old
crop against **1.298%** at the new one, its global minimum.

So the screen IS registered at the new origin and `homeIdle`'s date label is drawn ~0.9pt low
**by the build** — a line-box defect of the same family as PART B.1, not a registration one.
**Stated rather than hidden: this crop does not fix it.** The drift of the LOWER bands toward
`s=0`/`s=1` on `shieldConfirm` and `setHistory` is the same thing accumulating down a column;
it is why two nodes read very slightly worse after the change (§A.3).

### A.2 The horizontal axis — measured, and NOT cropped

The work order asked whether the left border is inside or outside the raster. It is **inside**
(cols 0-1 are border ink, §A.0(b)) — but it **overpaints** the screen instead of displacing
it (§A.0(a): the screen is `left:0`, 402 wide, inside a 400-wide content box). A column-shift
sweep over the top-registered band (`zzr-colshift.mjs`, new) puts the minimum at shift 0 on
every node where the signal is unambiguous:

```
homeIdle        s=-1 5.39   s=0 1.07*   s=+1 4.87
shieldConfirm   s=-1 0.27   s=0 0.17*   s=+1 0.22
setHistory      s=-1 3.92   s=0 3.38*   s=+1 3.65
```

**Cropping columns would create a horizontal error that does not currently exist.** No column
is cropped. The four columns of border ink that overpaint the screen's own edges are left in
the diff as the honest cost they are (they sit under the corner mask at top and bottom and
are ~4 x 1744px of ink elsewhere).

### A.3 The decision, and what it gives up

**Decision.** Find the frame's border box by its border ink on the centre column (unchanged —
the lip sits on either end and a page-ground colour test cannot tell them apart), then take
the **1744 rows that start one CSS px (2 device rows) below the border box's top edge**. That
is the screen's own origin. Vertically the crop is `4t/2b` on a top-lip reference and `2t/4b`
on a bottom-lip one; horizontally there is no crop. **No resample of the reference.** The shot
is sampled to the frame's full 804 x 1748 at the exact integer 2 px/pt and only then sliced to
1744 rows, so both sides hold screen points 0..872 at the same scale from the same origin.

**Is there a true misfit?** No — the scale is exactly 2 px/pt on both axes (§A.0(b)), so the
"402pt -> 804px minus 2 border px" worry does not arise. There IS a 2pt vertical
**truncation**: the frame clips the screen at border-box 874 = screen 873, and the bottom
border stroke overpaints screen 872..873, so the reference has never held the screen's last
2pt in comparable form. The old crop compared those 2pt anyway — against the wrong rows, since
everything was 1pt out. They are now dropped, the same way the lip, the island band and the
corner lunes are dropped. **The compared grid goes from 804 x 1748 (874pt) to 804 x 1744
(872pt): 402 x 2pt of every screen is no longer compared.**

**Residual at the landmarks: 0.00pt (box mid) on both geometric landmarks — `shieldConfirm`
+0.17pt and `setHistory` +0.01pt by centroid, both well inside the 0.5pt bar. `homeIdle`'s
text landmark is -0.88pt by centroid and that residual is on the build side (§A.1).**

**Masks.** Both the island band and the four corner arcs are re-anchored to the frame's
**border box** (`frameTopRow = -2` in the new grid) so they cover exactly the physical region
they covered before; only the grid they are expressed in moved. The printed mask total goes
100,834px -> **98,954px** (island 98,088 -> 96,480, corner 2,746 -> 2,474): the island loses
the 2 border rows that are no longer in the grid, and the bottom corner lunes lose their last
2pt for the same reason. Both counts are still printed on every row, as is the crop.

### A.4 Effect, isolated on the EXISTING shots

`node compare.mjs --all` was run twice over the SAME `build/shots/` (the nav round's final
captures — nothing was rebuilt, recaptured or edited between the two runs; the pre-change
tool was kept verbatim as `_claude_code/tools/zzr-compare-before.mjs`). All 99 rows:

| node | tier | before | after | delta | was | now |
|---|---|---|---|---|---|---|
| `amountCause` | text | 4.21% | 3.96% | -0.25 | FAIL | FAIL |
| `amountFuture` | text | 4.18% | 3.93% | -0.25 | FAIL | FAIL |
| `appSelection` | text | 3.37% | 2.85% | -0.52 | FAIL | FAIL |
| `auditCommitments` | text | 2.34% | 1.83% | -0.51 | PASS | PASS |
| `auditIntro` | photo | 1.81% | 1.52% | -0.29 | PASS | PASS |
| `auditNoted` | photo | 2.00% | 1.34% | -0.66 | PASS | PASS |
| `auditPlatforms` | text | 2.49% | 2.00% | -0.49 | PASS | PASS |
| `auditRatings` | text | 2.27% | 2.12% | -0.15 | PASS | PASS |
| `celebration` | photo | 1.61% | 1.33% | -0.28 | PASS | PASS |
| `charityPicker` | text | 8.09% | 7.82% | -0.27 | FAIL | FAIL |
| `clarEmpty` | text | 1.82% | 1.64% | -0.18 | PASS | PASS |
| `clarHabits` | text | 3.84% | 3.77% | -0.07 | FAIL | FAIL |
| `clarHabitsBound` | text | 4.01% | 3.76% | -0.25 | FAIL | FAIL |
| `clarHabitsUnset` | text | 4.43% | 4.34% | -0.09 | FAIL | FAIL |
| `clarNormal` | text | 2.55% | 2.03% | -0.52 | FAIL | PASS |
| `clarUnread` | text | 2.06% | 1.88% | -0.18 | PASS | PASS |
| `commNormal` | photo | 2.56% | 2.15% | -0.41 | PASS | PASS |
| `commQuiet` | photo | 1.43% | 1.07% | -0.36 | PASS | PASS |
| `commitPaths` | photo | 2.82% | 2.38% | -0.44 | PASS | PASS |
| `commitReview` | photo | 2.77% | 1.02% | -1.75 | PASS | PASS |
| `commitUnlock` | text | 3.67% | 3.68% | +0.01 | FAIL | FAIL |
| `conseqActive` | text | 1.32% | 1.15% | -0.17 | PASS | PASS |
| `conseqCompleted` | text | 0.92% | 0.59% | -0.33 | PASS | PASS |
| `conseqConfirm` | photo | 1.67% | 0.84% | -0.83 | PASS | PASS |
| `conseqExpired` | text | 1.09% | 0.91% | -0.18 | PASS | PASS |
| `exitConfirm` | text | 0.74% | 0.55% | -0.19 | PASS | PASS |
| `exitPending` | text | 0.84% | 0.66% | -0.18 | PASS | PASS |
| `fitGoal` | text | 2.33% | 2.02% | -0.31 | PASS | PASS |
| `fitTarget` | text | 3.78% | 3.56% | -0.22 | FAIL | FAIL |
| `fitnessExit` | text | 2.05% | 1.54% | -0.51 | PASS | PASS |
| `fork` | photo | 2.50% | 2.23% | -0.27 | PASS | PASS |
| `fulfill` | text | 2.49% | 1.70% | -0.79 | PASS | PASS |
| `gateScreenTime` | text | 1.68% | 1.40% | -0.28 | PASS | PASS |
| `habAdd` | text | 2.48% | 1.98% | -0.50 | PASS | PASS |
| `habAll` | text | 2.30% | 1.36% | -0.94 | PASS | PASS |
| `habBind` | text | 3.20% | 2.45% | -0.75 | FAIL | PASS |
| `habCustom` | text | 1.18% | 1.17% | -0.01 | PASS | PASS |
| `habEmpty` | text | 0.69% | 0.51% | -0.18 | PASS | PASS |
| `habHold` | text | 1.87% | 1.35% | -0.52 | PASS | PASS |
| `habHoldClear` | text | 1.17% | 0.93% | -0.24 | PASS | PASS |
| `habLifted` | photo | 0.96% | 0.79% | -0.17 | PASS | PASS |
| `habNone` | text | 2.32% | 1.38% | -0.94 | PASS | PASS |
| `habProposal` | text | 2.06% | 1.86% | -0.20 | PASS | PASS |
| `habQuizPace` | text | 1.33% | 0.77% | -0.56 | PASS | PASS |
| `habQuizUnanswered` | text | 1.17% | 0.98% | -0.19 | PASS | PASS |
| `habQuizValues` | text | 1.32% | 0.83% | -0.49 | PASS | PASS |
| `habQuizWeighs` | text | 1.15% | 0.72% | -0.43 | PASS | PASS |
| `habUnreadable` | text | 1.15% | 0.83% | -0.32 | PASS | PASS |
| `habView` | text | 1.93% | 1.40% | -0.53 | PASS | PASS |
| `habViewBound` | text | 2.04% | 1.48% | -0.56 | PASS | PASS |
| `habViewLight` | photo | 2.85% | 1.81% | -1.04 | PASS | PASS |
| `homeActive` | photo | 7.14% | 6.14% | -1.00 | FAIL | FAIL |
| `homeActiveBound` | photo | 6.98% | 5.73% | -1.25 | FAIL | FAIL |
| `homeEmpty` | text | 4.99% | 4.35% | -0.64 | FAIL | FAIL |
| `homeFailure` | photo | 2.02% | 1.60% | -0.42 | PASS | PASS |
| `homeIdle` | photo | 2.14% | 1.30% | -0.84 | PASS | PASS |
| `homeReclaimed` | photo | 2.56% | 1.68% | -0.88 | PASS | PASS |
| `homeSoon` | photo | 4.09% | 2.96% | -1.13 | PASS | PASS |
| `homeUnreadable` | text | 4.45% | 3.88% | -0.57 | FAIL | FAIL |
| `howItWorks` | photo | 3.02% | 3.03% | +0.01 | PASS | PASS |
| `ledger` | text | 1.32% | 1.02% | -0.30 | PASS | PASS |
| `linkChecking` | text | 1.72% | 1.71% | -0.01 | PASS | PASS |
| `linkChoose` | text | 2.93% | 2.84% | -0.09 | FAIL | FAIL |
| `linkComplete` | text | 1.74% | 1.57% | -0.17 | PASS | PASS |
| `linkConsent` | text | 4.09% | 3.76% | -0.33 | FAIL | FAIL |
| `manifesto` | photo | 2.67% | 1.74% | -0.93 | PASS | PASS |
| `obDayTen` | photo | 4.46% | 3.94% | -0.52 | PASS | PASS |
| `obDebtSettle` | text | 1.24% | 0.91% | -0.33 | PASS | PASS |
| `obLapsed` | text | 1.95% | 1.30% | -0.65 | PASS | PASS |
| `obOutstanding` | photo | 5.64% | 5.28% | -0.36 | FAIL | FAIL |
| `obPending` | photo | 1.62% | 1.56% | -0.06 | PASS | PASS |
| `obVerified` | photo | 4.61% | 3.99% | -0.62 | FAIL | PASS |
| `pathConcrete` | photo | 1.69% | 1.24% | -0.45 | PASS | PASS |
| `paywall` | text | 2.74% | 2.38% | -0.36 | FAIL | PASS |
| `permissions` | text | 2.26% | 2.17% | -0.09 | PASS | PASS |
| `problem` | photo | 2.93% | 1.59% | -1.34 | PASS | PASS |
| `profile` | photo | 2.62% | 2.56% | -0.06 | PASS | PASS |
| `schedEmpty` | text | 1.20% | 0.92% | -0.28 | PASS | PASS |
| `schedNormal` | text | 1.70% | 1.49% | -0.21 | PASS | PASS |
| `schedPerm` | text | 1.41% | 1.18% | -0.23 | PASS | PASS |
| `schedUnread` | text | 1.95% | 1.76% | -0.19 | PASS | PASS |
| `sessionActive` | text | 1.66% | 1.67% | +0.01 | PASS | PASS |
| `sessionComplete` | photo | 1.36% | 0.85% | -0.51 | PASS | PASS |
| `sessionSetup` | text | 3.58% | 3.62% | +0.04 | FAIL | FAIL |
| `sessionSetupDark` | text | 3.58% | 3.62% | +0.04 | FAIL | FAIL |
| `setData` | text | 2.18% | 2.10% | -0.08 | PASS | PASS |
| `setDelete` | text | 1.47% | 1.34% | -0.13 | PASS | PASS |
| `setHistory` | text | 1.03% | 1.00% | -0.03 | PASS | PASS |
| `setLinked` | text | 1.29% | 1.21% | -0.08 | PASS | PASS |
| `setPresets` | text | 0.79% | 0.62% | -0.17 | PASS | PASS |
| `shield` | text | 1.66% | 1.67% | +0.01 | PASS | PASS |
| `shieldConfirm` | photo | 2.01% | 2.12% | +0.11 | PASS | PASS |
| `shieldEnded` | text | 1.32% | 1.48% | +0.16 | PASS | PASS |
| `signIn` | photo | 1.48% | 1.38% | -0.10 | PASS | PASS |
| `splash` | photo | 0.30% | 0.33% | +0.03 | PASS | PASS |
| `startingSchedule` | text | 1.51% | 1.54% | +0.03 | PASS | PASS |
| `tagline` | photo | 1.69% | 1.27% | -0.42 | PASS | PASS |
| `theDeal` | photo | 2.53% | 2.38% | -0.15 | PASS | PASS |
| `thesis` | photo | 1.33% | 0.86% | -0.47 | PASS | PASS |

**Pass count: 77 of 99 -> 81 of 99.** By tier: photo 29/33 -> 30/33 · text 48/66 -> 51/66.
**89 nodes improved, 10 worsened, mean -0.371pp.**
Four flipped to PASS — `clarNormal`, `habBind`, `obVerified`, `paywall` — and **none flipped to FAIL**.
The band-attribution population falls 92 -> 80.

**Ten biggest movers, each way.**

| improved | before -> after | | worsened | before -> after |
|---|---|---|---|---|
| `commitReview` | 2.77 -> 1.02 (-1.75) | | `shieldEnded` | 1.32 -> 1.48 (+0.16) |
| `problem` | 2.93 -> 1.59 (-1.34) | | `shieldConfirm` | 2.01 -> 2.12 (+0.11) |
| `homeActiveBound` | 6.98 -> 5.73 (-1.25) | | `sessionSetupDark` | 3.58 -> 3.62 (+0.04) |
| `homeSoon` | 4.09 -> 2.96 (-1.13) | | `sessionSetup` | 3.58 -> 3.62 (+0.04) |
| `habViewLight` | 2.85 -> 1.81 (-1.04) | | `startingSchedule` | 1.51 -> 1.54 (+0.03) |
| `homeActive` | 7.14 -> 6.14 (-1.00) | | `splash` | 0.30 -> 0.33 (+0.03) |
| `habNone` | 2.32 -> 1.38 (-0.94) | | `commitUnlock` | 3.67 -> 3.68 (+0.01) |
| `habAll` | 2.30 -> 1.36 (-0.94) | | `shield` | 1.66 -> 1.67 (+0.01) |
| `manifesto` | 2.67 -> 1.74 (-0.93) | | `sessionActive` | 1.66 -> 1.67 (+0.01) |
| `homeReclaimed` | 2.56 -> 1.68 (-0.88) | | `howItWorks` | 3.02 -> 3.03 (+0.01) |

Every one of the ten regressions is **+0.16pp or smaller** and none crosses a gate. They are
the §A.1 effect: on a screen whose lower bands have accumulated build-side leading drift, the
old 1pt reference error was partly cancelling that drift, and removing the error uncovers it.
`shieldEnded` (+0.16) and `shieldConfirm` (+0.11) are the two largest; both still pass.

Evidence: `redesign-phase0-evidence/reg-scoreboard.png` — the full 99-row table, before and
after, with the four PASS flips and the "flipped to FAIL: none" line rendered into it.

### A.5 Parity and scope

`tools/redesign-diff/verify-parity.sh` — **OK on all three tracked files** after the mirror
copy (`compare.mjs 4bed6bc92d1bde7b`, was `3224b42c16fcc438`; `capture-references.mjs` and
`photo-screens.json` unchanged). `capture-references.mjs` was NOT changed: the reference PNGs
are correct as shot, and the registration belongs to the reader, not the shooter. No reference
PNG was regenerated or edited. No screen file, no test, no simulator capture was touched by
Part A.

---

## PART B · the three measured layout defects

### B.0 Lane reproduction

The lane's build product was rebuilt from the Part A tree
(`Tithe.app/Tithe shasum f3f32a09…`; Swift builds are not byte-reproducible, so the binary
hash differs from the nav round's and the CAPTURES are what is checked), installed, the
status bar overridden to the documented values, `simctl terminate` run before every launch,
and **all 99 nodes recaptured** into `build/shots-reg-entry/`. All 99 pass `p9-landmark.mjs`
(real screens, not springboard PNGs). Against the committed `build/shots/`:

```
94 of 99 nodes: 0 differing pixels
splash          1,806 px (0.0571%)  — the known elapsed-time progress fill (nav round §4)
commNormal        165 px (0.0052%)  |
celebration       122 px (0.0039%)  |  max channel delta <= 7 — settle noise
clarHabitsUnset    46 px (0.0015%)  |
shieldConfirm       1 px (0.0000%)  |
```

**One process finding, recorded because it invalidates a naive capture.** At the 1.6s settle
the earlier rounds' loops used, `linkConsent` was captured MID-ANIMATION: two consecutive
captures from the same binary differed by **3,119,790 px (98.66%)**, an amplified-difference
image showing the whole content column at a uniform low delta — a global opacity, i.e. the
screen's own entrance fade still running. At a **4.0s** settle the same node reproduces at
**0 px** against both a repeat capture and the committed shot. Every capture in this round
uses the 4.0s settle.

### B.1 `linkConsent` — the row and head line boxes · CLOSED

#### What the markup says, read at the line

* `:49` — the head, `padding:26px 34px 0`, `text-align:center`.
* `:50` — `font-weight:700;font-size:32px;line-height:1.1;letter-spacing:-0.03em` -> a
  **35.20pt** line box.
* `:51` — a `height:12px` spacer, then `:52`'s 16/1.45 subtitle (which already had its box).
* `:57` — the rows column, `padding:34px 24px 0`, `gap:24px`.
* `:60` — each row's text column, `gap:4px` — the gap measures from the title's BOX.
* `:61`/`:71`/`:81` — the row titles, `font-weight:500;font-size:17px;line-height:1.32`
  -> a **22.44pt** box.
* `:62`/`:72`/`:82` — the row bodies, `font-size:15px;line-height:1.45` (no `font-weight`,
  so the frame root's Roman) -> a **21.75pt** box.

#### The defect

Three `Text`s carried the size and none of them carried a line box, so each rendered at the
face's natural 1.000 em: the head at 32.00pt against 35.20, the row titles at 17.00 against
22.44, the row bodies at 15.00 against 21.75. Because row 2 wraps to three lines, the error
compounded down the column.

Fixed by applying the house treatment at each site: `.titheLineBox(.takeoverHeadline)`
(Bold 32/1.10), `.titheLineBox(.bodyMedium)` (17/1.32) and `.titheLineBox(.bodyMedium15)`
(15/1.45). **No `LineBox` case was minted.** `bodyMedium`'s `face` reads Roman where the row
title is Medium and `bodyMedium15`'s reads Medium where the row body is Roman; that field is
consulted only for the natural em, which this file's own CoreText measurement puts at
**1.000 for all three Neue Haas faces**, so the boxes are identical to the point. The
precedent for minting a twin (`tabLabel` vs `microValue`, `tabEyebrow` vs `microLabel`) is
explicitly a metric one — "same numbers, opposite sign" across Futura's 1.282 em — and there
is no such difference here to prove.

#### Measured — ink-band tops in screen points (`zzr-lines.mjs`; build 3x, reference 2x)

| landmark | build BEFORE | build AFTER | reference | markup |
|---|---|---|---|---|
| head line pitch | **32.00** | **35.33** | 35.00 | 32 x 1.1 = 35.20 |
| head line 1 top | 138.00 | 141.00 | 140.00 | — |
| row 1 body line pitch | **15.00** | **22.00** | 22.00 | 15 x 1.45 = 21.75 |
| row 1 title top | 294.33 | 303.33 | 303.00 | — |
| row 1 body line 1 top | 315.33 | 330.67 | 329.50 | — |
| row 2 title top | 369.33 | 397.67 | 396.00 | — |
| row 2 body line 3 top | 420.33 | 468.33 | 466.50 | — |
| **row 3 title top** | **459.33** | **513.67** | **512.00** | — |

**The accumulated error at row 3 closes from 54.67pt to 1.67pt.** Every one of the ten ink
bands in the rows region now tracks the reference band-for-band; before the fix the build had
drifted a whole row's worth by the bottom of the column.

#### Diff

`node compare.mjs linkConsent`: **3.76% -> 2.69%** (52,691 -> 37,649 differing px) on the
registered grid. Still over the 2.5% text gate. (For continuity with the nav round's own
number: 4.09% was this node under the OLD registration; Part A alone took it to 3.76%.)

**Band attribution (FD-11, REQUIRED — over 1.0%).** `zzr-attrib.mjs`, 50pt bands of screen
points, before and after:

```
band          BEFORE    AFTER    delta    what is in it
150-200pt      8,232    3,681   -4,551    head line 2
450-500pt      7,725    4,054   -3,671    row 2 body
350-400pt      5,322    1,709   -3,613    row 1 body / row 2 head
300-350pt      9,231    6,828   -2,403    row 1
400-450pt      7,253    5,997   -1,256    row 2 body
250-300pt      1,595      621     -974    subtitle / rows top
200-250pt      4,603    3,495   -1,108    subtitle
500-550pt      5,031    6,391   +1,360    row 3  <- see below
550-600pt      1,084    2,230   +1,146    row 3 body
 50-100pt      1,203    1,203       +0    the back/progress row
700-750pt         23       23       +0    |
750-800pt        382      382       +0    |  the bottom block, CTA and
800-850pt        705      705       +0    |  home indicator
850-872pt          6        6       +0    |
  0- 50pt          0        0       +0
600-700pt          0        0       +0
```

Every band outside the head-and-rows column is **byte-identical**, which is this fix's own
scope proof. The two bands that grew are row 3, which the fix MOVED 54pt down into them from
where it had collapsed — the pixels there are new content, not a regression, and the node's
total falls by 15,042.

**Where the residual 2.69% is, measured rather than guessed.** Two causes, neither a line box:

1. **A ~1.0-1.7pt build-side offset on top-anchored text**, visible at every landmark in the
   table above (head 141.00 vs 140.00; row 3 title 513.67 vs 512.00). It is program-wide, not
   this screen's: Part A §A.1 measured the same sign and size on `homeIdle`'s date label while
   that screen's two GEOMETRIC landmarks registered to 0.00pt. Filed in §D.
2. **A wrap divergence on row 2.** The source carries `text-wrap:pretty` and breaks
   "…we do not keep your / transaction history."; SwiftUI's greedy wrap breaks
   "…we do not keep your transaction / history." Visible in the evidence panel. Copy is
   founder-locked, so this is a layout question, not a string one, and it is not fixed here.

Evidence: `redesign-phase0-evidence/reg-linkConsent-side-by-side.png` — **reference | build
before | build after**, screen points x 20..382, y 130..580, the reference panel taken under
this round's own registration so all three are in one coordinate space.

#### Sibling check

`grep -rn "size: 15" Tithe/Screens/Redesign/ Tithe/Components/Redesign/` returns nine hits:
three are `.system(size: 15)` SF-symbol sizings, two are `Font` constants in files
(`ClarityScreen.Fonts.mediumRow`, `HabitsContentBlocks`' two 15pt rungs) whose call sites
already carry `.bodyMedium15`, one is a `TitheMeasure.ch` width, and one is this screen's own
row body. **No sibling `Text` carries this defect.**

#### The pin

`TitheTests/RegistrationLayoutPinTests.swift` (new), 3 tests for this unit, each scoped by a
source SLICE to ONE view so a box applied to the wrong element cannot satisfy the pin for the
right one:

* `testLinkConsentHeadTakesItsMarkupsThirtyTwoOverOnePointOneLineBox`
* `testLinkConsentRowTitleTakesItsMarkupsSeventeenOverOnePointThreeTwoLineBox` — which also
  asserts the two Neue Haas faces share a natural line, because the reuse above is only sound
  while they do.
* `testLinkConsentRowBodyTakesItsMarkupsFifteenOverOnePointFourFiveLineBox` — which names the
  nearest wrong rung (`subtitleSmall`, 14/1.40 = 19.60pt) so a silent downgrade fails here.

**Mutants — 3, one batch, disjoint detectors, all KILLED.** Executed-case count read out of
the result bundle on both runs (1803 of 1803).

| mutant | verdict |
|---|---|
| the head's `.titheLineBox(.takeoverHeadline)` deleted | KILLED — `testLinkConsentHead…` **only** |
| the row body's `.bodyMedium15` -> `.subtitleSmall` | KILLED — `testLinkConsentRowBody…` **only** |
| the row title's `.titheLineBox(.bodyMedium)` deleted | KILLED — `testLinkConsentRowTitle…` **only** |

Exactly 3 failures on the batch run, one per mutant. File restored and `shasum`-verified:
`LinkConsentScreen.swift 32a05f42216dbcd8df711c46943bebf8c2ebd008`.

#### Nothing else moved

All 99 nodes recaptured from the restored build (`build/shots-reg-fix1all/`), all 99 passing
`p9-landmark.mjs`. Against `build/shots-reg-entry/`:

```
94 of 99 nodes: 0 differing pixels
linkConsent  219,960 px (6.9561%)  — this fix, intended
splash         1,806 px            — the elapsed-time progress fill
shieldEnded       54 px  |
tagline           58 px  |  max channel delta <= 9 — settle noise
shieldConfirm      1 px  |
```

**Program pass count 81 of 99 — unchanged**; `linkConsent` was one of the 18 over gate and
still is.

**Suite after this unit: 1803 total · 1799 passed · 4 skipped · 0 failed**
(`xcrun xcresulttool get test-results summary` on `/tmp/reg-r1.xcresult`).

### B.2 / B.3 `manifesto` — the dots row's 44pt buttons and the missing wordmark · CLOSED

Both defects live in the same file and the same capture, so they were measured, fixed and
re-diffed as one unit with four pins and one mutant batch. They remain two distinct source
lines and are reported as two.

#### B.2 · the dots row, read at the line

* `:65` — the bottom block, `padding:0 35px 40px;flex-direction:column;gap:24px;align-items:center`.
* `:66` — the CTA, `height:58px`.
* `:67` — the `role="tablist"` row, `display:flex;flex-direction:row;**gap:0**`.
* `:69` — **every dot is a `width:44px;height:44px` button**…
* `:70` — …containing a `height:5px` bar, centred by the button's own
  `align-items:center;justify-content:center`.

`ManifestoScreen.dots` drew the bars alone at a `dotGap: 6` the source does not have. That is
wrong **three** ways at once, and only the first had been reported:

1. **The row's HEIGHT.** The 44pt button is what holds the bar 19.5pt clear of `:65`'s
   `padding-bottom:40`. Without it the bars sat on the padding.
2. **The row's PITCH.** Five 44pt buttons at gap 0 make a 220pt row whose dot centres are
   44.00pt apart. 22 + 4x5 bars at a 6pt gap make a 66pt row.
3. **The tap TARGET.** The gesture was on the bar: 5pt tall, and 5pt wide on four of the five
   dots. `:69`'s 44 x 44 is the WCAG 2.5.8 target as much as the layout, so the frame now
   carries `.contentShape(Rectangle())` and the gesture moved onto it.

#### B.3 · the wordmark, read at the line

`:46` — `<img src="assets/logo/tithe-wordmark-white.svg" alt="Tithe"
style="position:absolute;left:155px;top:106px;width:92px;height:11.56px;opacity:0.9"/>`.
The build drew **nothing** there.

**No asset was needed and nothing was hand-drawn.** `grep -rn "wordmark"` found
`TitheWordmark` (`SignInScreen.swift:515`) — the type `SignInScreen`, `PermissionsScreen` and
both Shield phases already draw for this same SVG. Its `height` parameter is the INK height
and it derives its width from the asset's own `viewBox="241 502 597 75"`:
**11.56 x 597/75 = 92.02pt**, which is `:46`'s 92 to a hundredth.
`TitheMarkAccessibility.swift:19` already NAMED this markup line as one of its sites — the
a11y round had listed the wordmark; the drawing was the part missing.
`left:155` + `width:92` centres on 201, the frame's own centre, so it is a centred overlay.
Ink: `Color.white`, because the asset is `#FFFFFF` and this screen's own headline already
takes `:55`'s `color:#FFFFFF` (the Shield screens approximate it with `statementInk` and
report that as a divergence precisely because they carry no white elsewhere).

#### Measured — ink, in screen points (`zzr-cols.mjs` / `zzr-lines.mjs` / `zzr-landmark2.mjs`)

| landmark | build BEFORE | build AFTER | reference | markup |
|---|---|---|---|---|
| dot bar, vertical | 829.00..834.00 | **809.67..814.67** | 809.00..814.00 | 874 − 40 − 44 + 19.5 = 809.5 |
| dot centres, x | 179.00 (66pt row) | **113.00 · 157.17 · 201.17 · 245.17 · 289.17** | 113.00 · 157.50 · 201.50 · 245.50 · 289.50 | 5 x 44 at gap 0, centred |
| CTA label ink top | 769.33 | **730.33** | 729.50 | — |
| CTA pill box | 747..805 | **708..766** | 708..766 | 874 − 40 − 44 − 24 − 58 |
| wordmark ink, y | **NO INK** | **106.00..117.67** | 106.00..117.00 | top 106, 11.56 tall |
| wordmark ink, x | **NO INK** | **155.00..247.00** | 155.00..247.00 | left 155, 92.02 wide |
| wordmark glyph runs, x centres | — | 162.00 · 179.00 · 196.67 · 219.33 · 240.83 | 162.00 · 179.00 · 196.50 · 219.50 · 240.75 | — |

The dots moved **19.33pt** up, the CTA label **39.00pt** up, and the wordmark went from
nothing to within **0.33pt** of the reference on both axes.

#### Diff

`node compare.mjs manifesto`: **1.74% -> 1.13%** (24,460 -> 15,896 differing px). Passing on
the photo tier before and after. (Continuity: 2.67% was this node under the OLD registration;
Part A alone took it to 1.74%.)

**Band attribution (FD-11, REQUIRED — over 1.0%).** `zzr-attrib.mjs`, 50pt bands, before/after:

```
band          BEFORE    AFTER    delta    what is in it
700-750pt      4,063    1,535   -2,528    the CTA pill
750-800pt      3,638      941   -2,697    the CTA pill / label
800-850pt      2,158      199   -1,959    the dots row
100-150pt      2,238      858   -1,380    the wordmark
every other band (0-100, 150-700, 850-872)  BYTE-IDENTICAL, 0 delta
```

**Four bands moved, and they are exactly the three elements this unit touched.** Nothing else
on the screen did — including the whole 300-450pt headline block, which carries 10,433 px of
photography-and-type residual unchanged. That is this unit's scope proof.

**Where the residual 1.13% is.** 6,923 + 1,885 + 1,625 px in bands 300-450 — the beat-1
headline over placeholder photography, the photo-tier allowance's own subject — plus a
sub-point offset at each landmark above (dots 0.67pt, CTA label 0.83pt, wordmark 0.67pt at the
ink bottom), which is §D's program-wide text/edge residual and not a placement error.

#### Every manifesto beat node on the router

`Tithe/Debug/DebugScreenRouter.swift` exposes `manifesto` and no per-beat node, and
`_claude_code/screen-index.json` contains exactly one `manifesto` entry. **There is no second
beat node to re-diff** — the same finding the nav round recorded, re-checked here rather than
carried forward. The pins cover the other four beats structurally: the dots row and the
wordmark are beat-independent (neither reads `beatIndex`), so a single capture holds them.

Evidence: `redesign-phase0-evidence/reg-manifesto-side-by-side.png` — **reference | build
before | build after**, two bands (screen y 96..128, the wordmark; y 700..850, the CTA and
dots), x 60..342 at 2x.

#### The pins

`RegistrationLayoutPinTests` grows by 4 — two per defect, split so a wrongly-placed element
fails on its own line rather than sharing a detector with a missing one:

* `testManifestoDotsRowWrapsEveryDotInTheSourcesFortyFourPointButton` — the 44 x 44 frame, the
  `contentShape`, and an ORDER assertion that the gesture sits on the frame and not on the bar.
* `testManifestoDotsRowCarriesTheSourcesOwnZeroRowGap` — `:67`'s gap 0, plus a negative on
  `dotGap` ever coming back.
* `testManifestoDrawsTheWordmarkItsMarkupPlacesOnTheScreen` — the wordmark in the body, the
  reuse of `TitheWordmark`, and `:46`'s 11.56pt ink height.
* `testManifestoWordmarkSitsAtItsMarkupsOwnTopAndOpacity` — `:46`'s 106 and 0.9, with 88 (the
  CHROME row's top) named so the two rows cannot be collapsed.

**Mutants — 4, one batch, disjoint detectors, all KILLED.** Executed-case count read out of
the result bundle on both runs (1807 of 1807).

| mutant | verdict |
|---|---|
| `dotTapTarget` 44 -> 5 | KILLED — `testManifestoDotsRowWrapsEveryDot…` **only** |
| `HStack(spacing: Metrics.dotRowGap)` -> `HStack(spacing: 6)` | KILLED — `testManifestoDotsRowCarriesTheSourcesOwnZeroRowGap` **only** |
| `wordmark` deleted from the ZStack body | KILLED — `testManifestoDrawsTheWordmark…` **only** |
| `wordmarkTop` 106 -> 88 (the chrome row's top) | KILLED — `testManifestoWordmarkSitsAtItsMarkupsOwnTop…` **only** |

Exactly 4 failures on the batch run, one per mutant. File restored and `shasum`-verified:
`ManifestoScreen.swift cb2025e946a468db7f7944972c1989d7f62c71e9`.

#### Nothing else moved

All 99 nodes recaptured from the restored build (`build/shots-reg-final/`), all 99 passing
`p9-landmark.mjs`. Against `build/shots-reg-fix1all/` (the post-B.1 set):

```
95 of 99 nodes: 0 differing pixels
manifesto    25,828 px (0.8168%)  — this unit, intended
habViewLight    148 px  |
tagline          58 px  |  max channel delta <= 9 — settle noise
shieldEnded      54 px  |
```

`node compare.mjs --all` on the final set against the entry set: **three rows move at all** —
`linkConsent` 3.76 -> 2.69, `manifesto` 1.74 -> 1.13, and `splash` 0.29 -> 0.33 (its
elapsed-time progress fill). **Program pass count 81 of 99, unchanged**, and the 18 over gate
are unchanged in membership.

**Suite after this unit: 1807 total · 1803 passed · 4 skipped · 0 failed**
(`/tmp/reg-r2.xcresult`).

---

## C · Whole-programme verification

**Build.** The round's final binary (`Tithe.app/Tithe shasum a654bada9dcaf458c7aa6ff240497dce0263157d`)
is the restored-source build; both mutated files were restored and `shasum`-verified before it
(`LinkConsentScreen.swift 32a05f42216dbcd8df711c46943bebf8c2ebd008`,
`ManifestoScreen.swift cb2025e946a468db7f7944972c1989d7f62c71e9`).

**Captures.** All 99 nodes recaptured into `build/shots-reg-final/`, all 99 passing
`p9-landmark.mjs` (1206x2622, a real content edge below the status band). Against the entry
set: 94 at 0 differing pixels; `linkConsent` and `manifesto` intended; `splash` 1,806 px (its
elapsed-time progress fill, located by the nav round); `shieldConfirm` 1 px.

**`node compare.mjs --all`, three states.** Only three rows move across the whole programme
from the entry set to the final one — the two nodes this round fixed, and `splash`'s progress
fill.

| | pass | photo | text |
|---|---|---|---|
| before Part A (border-box crop, entry shots) | **77 / 99** | 29 / 33 | 48 / 66 |
| after Part A (screen-origin crop, same shots) | **81 / 99** | 30 / 33 | 51 / 66 |
| after Part B (both fixes) | **81 / 99** | 30 / 33 | 51 / 66 |

| node | pre-A | post-A | final |
|---|---|---|---|
| `linkConsent` | 4.09% | 3.76% | **2.69%** |
| `manifesto` | 2.67% | 1.74% | **1.13%** |

The 18 nodes still over gate, unchanged in membership across Part B: `amountCause`
`amountFuture` `appSelection` `charityPicker` `clarHabits` `clarHabitsBound` `clarHabitsUnset`
`commitUnlock` `fitTarget` `homeActive` `homeActiveBound` `homeEmpty` `homeUnreadable`
`linkChoose` `linkConsent` `obOutstanding` `sessionSetup` `sessionSetupDark`.

**Parity.** `tools/redesign-diff/verify-parity.sh` — OK on all three tracked files
(`compare.mjs 4bed6bc92d1bde7b`, `capture-references.mjs 956b1a94432b8466`,
`photo-screens.json de2e830df9132114`). `capture-references.mjs` and the reference PNGs were
NOT touched.

**Project registration.** `Tithe.xcodeproj/project.pbxproj` gained exactly one file —
`RegistrationLayoutPinTests.swift` — as `PBXBuildFile` + `PBXFileReference` + group + Sources
entries, following the previous round's pattern. No target, phase or setting changed.

**Floor.** 1798 -> **1807, +9, exact.** `git diff bc731e2 HEAD -- TitheTests/` gives 9 added
`func test` and 0 removed; the measured suite total is 1807, so the floor equals the
measurement.

**Suite: 1807 total · 1803 passed · 4 skipped · 0 failed**, one foreground run per unit plus a
final confirming run on the committed tree, `xcrun xcresulttool get test-results summary` on a
pinned result bundle each time. Per class: `RedesignDiffToolPinTests 5 (+2)`,
`RegistrationLayoutPinTests 7 (new)`.

**Mutants: 10 across the round, in 3 batches, ALL KILLED, no survivors.** No two mutants in a
batch share a detector; every mutated file was restored and `shasum`-verified; on every run the
executed-case count and the failing tests' own names were read out of the result bundle, never
the verdict.

**Evidence**, in `/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/`:
`reg-scoreboard.png` (the full 99-row Part A before/after with the four PASS flips and the
"flipped to FAIL: none" line rendered into it), `reg-linkConsent-side-by-side.png` and
`reg-manifesto-side-by-side.png` (each **reference | build before | build after**, the
reference panel taken under this round's registration so all three panels share a frame).

**Probes** written this round live in `_claude_code/tools/` beside the earlier rounds'
`zz*`/`zzg*`/`zzn*` probes and are not parity-tracked: `zzr-profile.mjs`, `zzr-domreg.mjs`,
`zzr-domink.mjs`, `zzr-domimg.mjs`, `zzr-census.mjs`, `zzr-shift.mjs`, `zzr-bandshift.mjs`,
`zzr-colshift.mjs`, `zzr-landmark.mjs`, `zzr-landmark2.mjs`, `zzr-lines.mjs`, `zzr-cols.mjs`,
`zzr-edge.mjs`, `zzr-rowscan.mjs`, `zzr-delta.mjs`, `zzr-pxd.mjs`, `zzr-ampdiff.mjs`,
`zzr-attrib.mjs`, `zzr-sbs.mjs`, `zzr-sbs2.mjs`, `zzr-scoreboard.mjs`, plus
`zzr-compare-before.mjs` — a verbatim copy of the pre-registration `compare.mjs`, kept so
Part A's isolation can be re-run.

---

## D · What this round measured and did NOT fix

1. **A ~0.7-1.7pt build-side offset on top-anchored TEXT, program-wide.** Measured this round
   at every text landmark and at none of the geometric ones:

   | node | landmark | kind | reference | build | delta |
   |---|---|---|---|---|---|
   | `shieldConfirm` | Tithe wordmark | svg | 132.00 | 132.00 | **0.00** |
   | `setHistory` | back chevron | svg | 88.00 (mid) | 88.00 | **0.00** |
   | `manifesto` | Tithe wordmark | svg | 106.00 | 106.00 | **0.00** |
   | `homeIdle` | "Thursday, Aug 28" | text | 74.05 (centroid) | 74.93 | **+0.88** |
   | `linkConsent` | head line 1 | text | 140.00 | 141.00 | **+1.00** |
   | `linkConsent` | row 3 title | text | 512.00 | 513.67 | **+1.67** |
   | `manifesto` | CTA label | text | 729.50 | 730.33 | **+0.83** |

   Three svg landmarks at exactly 0.00 and four text landmarks between +0.83 and +1.67 is not
   a registration error — Part A closed that one — it is SwiftUI placing glyphs lower inside
   their line box than CSS does. It is worth roughly 1pt of edge on every text run in the
   programme and is the largest single remaining term in the residuals. It belongs to the type
   layer (`TitheLineBoxModifier`), not to any screen, and it should be measured against
   CoreText's own ascent before anything is changed — a blind half-point nudge would move 99
   screens on a guess.
2. **`linkConsent` is still over its 2.5% gate at 2.69%**, and the largest identified term
   after (1) is a wrap divergence: the source's `text-wrap:pretty` breaks row 2 as
   "…we do not keep your / transaction history." where SwiftUI's greedy wrap breaks it one
   word later. Copy is founder-locked, so the fix is a layout/measure question
   (`TitheSubMeasure`'s `ch` treatment is the existing precedent) and not a string one.
3. **The reference's last 2pt of screen are no longer compared** (Part A §A.3). The frame
   clips at its border box and its bottom border stroke overpaints screen 872..873, so those
   rows never held comparable data — but 402 x 2pt of every node is now formally outside the
   gate, and a bottom-anchored regression inside it would not be caught. `capture-references.mjs`
   could be changed to shoot the imported screen element rather than the framed one, which
   would recover them; that is a change to how every reference is SHOT and is a founder-scoped
   decision, not one to take inside a fix round.
4. **The four columns of frame border ink** (raster cols 0-1 and 802-803) overpaint the
   screen's own edge columns on every reference. Outside the corner mask they are ~4 x 1744px
   of guaranteed mismatch. They are NOT masked, because masking them is a change to what the
   gate measures rather than to where it measures, and this round's remit was registration.
   Measured cost is bounded above by 0.4% of the frame and is largely inside the corner and
   island masks already.
5. **Ten nodes read very slightly worse after Part A** (all +0.16pp or less, none crossing a
   gate; `shieldEnded` +0.16 and `shieldConfirm` +0.11 the largest). The cause is measured in
   §A.1: on a screen whose lower bands carry accumulated build-side leading drift, the old 1pt
   reference error partly cancelled it, and removing the error uncovers it. Each is a real
   type-leading residual on that screen, now visible.
6. **Capture settle time.** The 1.6s settle inherited from earlier loops captures `linkConsent`
   mid-fade (§B.0). Any round that recaptures must use 4.0s or verify a repeat capture at 0 px
   first. The earlier rounds' committed shots happen to be clean; the risk is live.

Carried forward unchanged from the nav-chrome geometry round's open list: RR-1 (the assistive
dwell), `commitReview`'s AX5 contrast, the 18 screens over gate, the two cited SF `arrow.right`
sites, the `Tithe Tabs.dc.html:788` "Calendar"/"Schedule" WCAG 2.5.3 divergence FOR THE
FOUNDER, and the shipped `SplashView`'s unimplemented `role="progressbar"`.

## E · One process note

`RedesignDiffToolPinTests.testReferenceCropIsMeasuredPerReferenceAndNeverAssumesTheLipsEnd`
pins `compare.mjs`'s crop MECHANISM by source substring, so Part A's rename broke it. It was
found by the first suite run after the tool change, and the fix — following the rename and
adding §4/§5 for what the new mechanism must not lose — was folded into the Part A commit by
amending it rather than left as a red commit in the history. Recorded here rather than left to
be discovered from the log.
