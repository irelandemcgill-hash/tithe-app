# UX rulings staged 2026-09-21: captures for R2 (the drag knob's arrow)

STAGED on the unlanded branch `staged/ux-rulings-2026-09-21`. Nothing here is landed and no grant
is implied. Plan: `.planning/plans/2026-09-21-ux-rulings-staged.md`, Task 2.

## What the two pictures are

| File | Tree it was built from | What it shows |
|---|---|---|
| `captures/shieldConfirm-before.png` | `ed93d255`, unedited (captured before any edit on this branch) | The exit fork. The "Take my Tithe" knob is a bare dark circle. |
| `captures/shieldConfirm-after.png` | `782ec43e` plus the Task 2 edit (the commit that carries this file) | The same screen. The knob carries `arrow.right`. |

The one drawn difference is the glyph on the knob. Nothing else on the screen was changed.

## How they were taken (identical for both)

- Simulator: iPhone 17, iOS 26.2 (`3B1D3859-0777-4F3F-AFF6-BEE14DA67F54`).
- Configuration: Debug, scheme `Tithe`, built from `~/Tithe-staged-ux`.
- Text size: `large` (the simulator's setting as found; not changed).
- Status bar: overridden for the capture only (9:41, full bars, charged).
- Data: FIXTURE data, not a live session. Launched with `TITHE_SESSION_PHASE=idle` and
  `-titheScreen shieldConfirm`; the headline, the sub line and the image are the fixture's.
- One `sleep 5` after launch, then `xcrun simctl io <id> screenshot`.

## The change

`Tithe/Components/Redesign/SessionLoopControls.swift`, `TitheKnobConfirm`: an `.overlay` on the knob
`Circle` holding `Image(systemName: "arrow.right")`.

- Size: `Metrics.knobGlyphSize = 19`, the value `TitheSlideToCommit.Metrics.knobGlyphSize` has,
  added to `TitheKnobConfirm.Metrics` under the same name. (The commit slider's knob is 50pt, this
  one is 46pt; the glyph is the same 19pt on both.)
- Ink: `TitheColors.statementInk`, the light ink this file already sets on dark grounds (the
  commit slider's label). On `TitheDark.confirmKnob` it is light on near-black.
- No string added. The glyph is decorative: the control already ignores its children for VoiceOver
  and speaks its label.

Pin: `RedesignDesignLinterTests.test_theConfirmKnobCarriesTheSlidersArrow` (mutant: remove the
overlay; the test fails).

## Not shown

The drag itself (the glyph travels with the knob because the overlay sits before `.offset`).
No picture of a mid-drag state was taken.
