# Attribution register — the 24 over-gate screens

H-5 of the whole-branch review. FD-11 accepts a screen over 1.0% only with its residual band
*named*. The Phase 9a/9b/10 reports did that for seven nodes; the reports for Phases 1–8 were
lost with the worktree, so seventeen had **no surviving attribution** and the ledger's class
summary was a reconstruction from commit bodies.

This register replaces that reconstruction with measurement. Every row was produced in this
session on the tree at `d15316d`+ (final capture, binary
`shasum 16c7c871061e82881b9040ce5ccb27e37ac96df5`), from a fresh signed build on
`tithe-redesign-p10-sim`.

**Method, per row.** The band histogram is read off **the gate's own diff image**
(`build/diff/<node>.png`, magenta = differing) in tenths of the 874pt frame, so the numbers
reconcile with `compare.mjs` by construction rather than by re-implementing its mask and crop.
The dominant band is then cropped **reference against build in the gate's own geometry** (the
reference's lip rows dropped exactly as `compare.mjs` drops them, the 3x shot resampled to the
2x reference grid by the same nearest-neighbour rule) and read — by row-ink run extents, by
cream-run scans for cards, and by eye.

**Mechanism vocabulary** (the standard forms): *offset N pt with source line* · *missing or
extra element* · *N pt wider or narrower* · *per-glyph rasterisation* · *photography
placeholder* · *tab-bar floor*.

Program pass count: **75 of 99** at entry and at exit. `paywall` improved 3.59 → 2.74 and is
the only over-gate screen this round moved; it remains 0.24pp over.

---

## The register

| # | node | % | gate | dominant band | mechanism | fix status |
|---|---|---|---|---|---|---|
| 1 | `charityPicker` | **8.09** | 2.5 | 787–874pt, **61.9%** | **Missing or extra element.** The reference renders an ENABLED `Continue`; the build renders a disabled one. The pill's geometry is identical — top edge −1.0pt, height 57.5pt in both — so 61.9% of this screen's diff is one full-width 58pt pill's FILL TONE. | **Reported — needs a design decision** (M-11). Either the reference was captured with a cause selected, or `CharityPickerScreen.swift:11`'s inert-CTA rule contradicts the reference. Not a Swift defect to fix blind. |
| 2 | `homeActive` | 7.14 | 4.5 | 262–350pt, 20.2% | **Photography placeholder.** Diff spread across every band (max 20.2%), no band dominant, text rows aligned. | Design-side; closes when final imagery lands. |
| 3 | `homeActiveBound` | 6.98 | 4.5 | 175–262pt, 20.3% | **Photography placeholder** — `homeActive`'s residual carried. *asserted-by-others* (phase9b-report §2): the 660–770pt band is 13,481px on both nodes to the pixel. | Design-side. |
| 4 | `obOutstanding` | 5.64 | 4.5 | 262–350pt, 21.0% | **Photography placeholder.** Same spread signature as `homeActive`. | Design-side. |
| 5 | `homeEmpty` | 4.99 | 2.5 | 437–524pt, 27.8% | **Photography placeholder.** Dominant-band crop read: the headline's two lines align to 0.0 / −1.0pt with matching heights, and the CTA to −1.0pt / 57.5pt in both; what differs in the band is the photograph behind them. | Design-side. |
| 6 | `obVerified` | 4.61 | 4.5 | 787–874pt, 15.3% | **Photography placeholder + Task-0(b) stroke now registering.** *asserted-by-others* (phase10-report): correcting the outline alpha 0.15 → 0.40 moved this 4.56 → 4.61 while ink sampling proved the fix right. | Accept and record. |
| 7 | `homeUnreadable` | 4.45 | 2.5 | 437–524pt, 29.8% | **Photography placeholder + Task-0(b) stroke** (4.40 → 4.45 on the same correction). | Accept and record. |
| 8 | `clarHabitsUnset` | 4.43 | 2.5 | 524–612pt, 19.1% | **Per-glyph set-width + ≤1pt registration + tab-bar floor.** *asserted-by-others* (phase9a-report §2.1): geometry on the reference, shift minimum at +0.5pt worth 0.3pp, a 0.53% tab-bar floor, and a set-width residual 2.1% narrower on one measured line and 0.4% wider on another. | Tooling / design-side. |
| 9 | `linkConsent` | 4.27 | 2.5 | 175–262pt, 22.9% | **Missing or extra element — glyph substitution**, plus a ~6pt row offset. Measured: the header aligns to −1.0pt, then the consent rows run −6.0pt. Read in the crop: the build draws SF Symbols where `Tithe Link Account.dc.html` draws hand-authored paths — the eye `M2 12s3.6-6 10-6 10 6 10 6-3.6 6-10 6-10-6-10-6Z`, the history glyph `M3 12a9 9 0 1 0 2.7-6.4` + `M3 4v5h5` + `M12 8v4.5l3 1.8`. `LinkConsentScreen.swift:180` (`Image(systemName: systemImage)`), `:209` (`building.columns`). | **Reported, not fixed.** Same class as H-2 and the same fix (port the paths as `Shape`s), but H-2's fix was justified by a measured ink-box mismatch per glyph, and that measurement has not been made for these five. Fixing blind would move `linkChecking` (1.72) and `linkComplete` (1.74), both inside gate. |
| 10 | `amountCause` | 4.21 | 2.5 | 350–437pt, 31.7% | **Offset +13.5pt, the whole `amount` block.** Measured, ink-run tops, reference → build: figure +13.5, caption +14.5, track +13.5, min/max +15.0, steppers +12.5 — with matching heights (76.0/76.0, 12.0/11.5, 2.5/2.5, 11.0/11.5, 51.5/53.0). Above and below it the screen is right: the head runs −0.5 to −1.0pt and the CTA −1.0pt. So the block is centred correctly but its BOX is ~28pt shorter than the reference's, and `justify-content:center` halves that into a 13.5pt drop. | **Reported, NOT fixed.** No constant is wrong: `outerGap 34`, `figureGap 8`, `trackGap 12`, `stepperGap 12` and the `amountFigure` line box (88 × 0.92) all match `Tithe Prototype.dc.html:276-292`. Without a wrong value there is nothing to correct, and the program's own rule forbids an unsourced nudge (see `clarNormal`'s "no source for a nudge"). |
| 11 | `amountFuture` | 4.18 | 2.5 | 350–437pt, 31.9% | Same block, same measurement to the tenth of a point. | As above. |
| 12 | `clarHabitsBound` | 4.01 | 2.5 | 699–787pt, 16.9% | **Per-glyph set-width + registration + tab-bar floor** (Clarity family). *asserted-by-others* (phase9b-report §2). | Tooling. |
| 13 | `clarHabits` | 3.84 | 2.5 | 699–787pt, 19.9% | Same family, same attribution. *asserted-by-others* (phase9a-report §2.1). | Tooling. |
| 14 | `fitTarget` | 3.78 | 2.5 | 350–437pt, 34.8% | **Offset +13.5pt, the `amount` block** — the third screen on the same block, and the same numbers: +13.5 / +14.5 / +13.5 / +10.5, heights matching to 0.5pt. | As row 10. |
| 15 | `commitUnlock` | 3.68 | 2.5 | 699–787pt, 29.8% | **Offset −3.5pt** on the three body rows (three runs, all −3.5 / −3.5 / −3.0, heights matching within 0.5pt) and **+5.0pt** on the CTA (height 57.5 in both). A block that is ~8.5pt shorter than the reference's between those two anchors. | **Reported, not fixed** — no wrong constant identified; same shape as rows 10/11/14. |
| 16 | `appSelection` | 3.37 | 2.5 | 87–175pt, 16.0% | **Per-glyph rasterisation + ≤1pt registration.** Five measured runs across the dominant band: tops 0.0 / −1.0 / −0.5 / −1.0 / −0.5pt, heights matching within 1pt. No band exceeds 16% — the diff is spread, which is the signature of set-width rather than a layout defect. H-2 corrected this screen's back glyph; it was worth 0.01pp. | Tooling. |
| 17 | `sessionSetup` | 3.58 | 2.5 | 262–350pt, 24.5% | **Offset +5.0pt** on the dominant band's two runs (+5.0 / +6.0, heights 20.5/21.5 and 7.0/7.0), plus a second cluster at 699–787pt (19.7%). | **Reported, not fixed** — no wrong constant identified. |
| 18 | `sessionSetupDark` | 3.58 | 2.5 | 262–350pt, 24.5% | Byte-for-byte the same histogram as `sessionSetup` — the two nodes are the same view on two grounds, and the residual is carried, not independent. | As above. |
| 19 | `habBind` | 3.20 | 2.5 | 612–699pt, 20.8% | **≤1pt registration** (the program-wide +0.5pt shift minimum) **+ per-glyph**. *asserted-by-others* (phase9b-report §2). | Tooling. |
| 20 | `linkChoose` | 2.93 | 2.5 | 437–524pt, 31.3% | **Missing or extra element — glyph substitution**, plus a block offset. Read in the crop: the reference draws Lucide `trending-up` (a zigzag with an arrowhead); the build draws a plain diagonal arrow. The choice cards also sit ~25pt lower in the build. | **Reported, not fixed** — same reasoning as row 9. |
| 21 | `commitPaths` | 2.83 | 2.5 | 787–874pt, 33.1% | **Photography placeholder.** The dominant band is a single continuous ink run in both (262.0–343.5 reference, 262.0–343.0 build), i.e. full-bleed photography, not a text row. NOTE: this node sits on photography but is scored at the TEXT tier (2.5) — the photo-tier list is FD-11 territory and this lane is forbidden to change it. | Design-side / founder (the photo-tier question). |
| 22 | `commitReview` | 2.78 | 2.5 | 787–874pt, 35.3% | **Photography placeholder.** Same signature: one continuous run 699.0–873.5 (reference) against 699.0–873.0 (build). Also scored at the text tier while sitting on photography. | Design-side / founder. |
| 23 | `paywall` | **2.74** | 2.5 | 262–350pt, 23.3% | **Two measured defects, BOTH FIXED this round** — see below. Residual: the plan card is 87.0pt against the reference's 89.5 (a line-box-vs-CSS-leading difference of 2.5pt), plus per-glyph. | **FIXED, 3.59 → 2.74 (−0.85pp).** Still 0.24pp over gate. |
| 24 | `clarNormal` | 2.55 | 2.5 | 699–787pt, 30.3% | **Per-glyph set-width + ≤1pt registration + tab-bar floor.** The dominant-band crop shows the same rows in the same order at the same sizes, the build's a few points lower and its digits measurably narrower ("112h 40m"). | Tooling. The ledger's "no source for a nudge" stands, now with a band and a picture behind it. |

---

## The one row that moved: `paywall`

Two separate defects in the dominant band, each with a markup value and a source line.

**1. The plan card was 10.5pt too tall.** `TithePlanCard.Metrics.nameToNoteGap` stood at **18** —
a measured nudge from iterations 1–3, when the build's card came out 76pt against the
reference's 90 because the type had no line boxes. The 2026-09-03 line-height round superseded
every such nudge, and `PaywallScreen`'s own `Metrics` block had its removed then *with a
comment saying so*. **This one was missed because it lives in
`ConvergenceContentBlocks.swift`, not in the screen file.** The markup's value is `gap:5px`
(`Tithe Prototype.dc.html:343`), and the markup's own arithmetic — padding 20+20, border 1+1,
<!-- DATED CORRECTION 2026-09-07 (polish round, LOW-4): was `:342`; re-read at the source, the inner
     column's `gap:5px` is at `:343`. The arithmetic below is unchanged and still reproduces. -->
left column `18 × 1.32 + 5 + 14 × 1.4 = 48.36` — gives **90.36pt**, which is the reference's
89.5 to within measurement.

**2. The whole plans block sat 9pt high.** `Tithe Prototype.dc.html:340` gives the plans
<!-- DATED CORRECTION 2026-09-07 (polish round, LOW-4): was `:339`, which is the `<sc-if>`; the
     wrapper carrying `margin-top:8px` is at `:340`. -->
wrapper its own `margin-top:8px` ON TOP OF the row gap. It was absent.

Measured, cream-run scan at x=44pt in the gate's own geometry:

```
reference           228.0..317.5    height  89.5
build, before       219.5..319.5    height 100.0     3.59%
build, gap fixed    219.5..306.5    height  87.0     4.62%   <- WORSE
build, both fixed   227.5..314.5    height  87.0     2.74%
```

**The middle row is the finding worth carrying.** Correcting the gap ALONE made the screen
measure *worse*, because the over-tall card had been accidentally aligning its BOTTOM edge with
the reference — one defect was masking the other. Only with the missing `margin-top` restored
do the geometry and the number agree. Same class as Phase 10 Task 0(b)'s "correcting a token
can cost pixels, and that is not a regression" — except here the second correction pays it back.

Pinned by `TitheTests/PlanCardGeometryPinTests.swift` (3 tests), including a pin on the
markup's own height arithmetic so a change to any of the four values that feed it fails here
rather than only in a pixel diff. Two mutants, both killed.

---

## What this register changes about the ledger's class summary

The ledger said: "six the Phase 5 placeholder-photography item, three the Clarity-family
residual, the rest the standing per-glyph and registration residuals." Measured, that is
**mostly right and materially incomplete**:

* **Photography** is the largest class — 8 of 24 (`homeActive`, `homeActiveBound`,
  `obOutstanding`, `homeEmpty`, `obVerified`, `homeUnreadable`, `commitPaths`,
  `commitReview`), not six. Two of those eight (`commitPaths`, `commitReview`) sit on
  photography while being scored at the 2.5 text tier, which is the founder's own open
  photo-tier question.
* **Per-glyph / registration** covers 6 (`appSelection`, `clarNormal`, `clarHabits`,
  `clarHabitsUnset`, `clarHabitsBound`, `habBind`).
* **Three classes the summary did not contain at all**, and they are 8 of the 24:
  * a **+13.5pt offset of the shared `amount` block** on `amountFuture`, `amountCause` and
    `fitTarget` — three screens, one block, one number;
  * **glyph substitution** on `linkChoose` and `linkConsent`, the same defect class H-2 fixed
    for the back arrow, still live in the Link family;
  * **one-off block offsets** on `commitUnlock` (−3.5 / +5.0) and `sessionSetup` /
    `sessionSetupDark` (+5.0 / +6.0).
* **`charityPicker`, the worst number in the program at 8.09, is not a residual at all.** It is
  a single state divergence worth 61.9% of its own diff, and it needs a decision, not a fix.

The reconstructed summary should be labelled *asserted-by-others* wherever it is repeated
before this register; from here the twenty-four rows above are measured.

## What is still unattributed to a CONSTANT

Rows 10, 11, 14, 15, 17, 18 and the offset half of rows 9 and 20 have a measured offset and a
named band but **no wrong constant**. Every value in the blocks concerned matches its markup
line. Naming the mechanism is not the same as naming the bug, and this register does not
pretend otherwise: those eight are handed on with their numbers, not closed.
