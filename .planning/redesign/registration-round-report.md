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
