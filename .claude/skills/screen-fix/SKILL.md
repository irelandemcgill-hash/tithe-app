---
name: screen-fix
description: Fix one Tithe screen against one design frame. Use when asked to make a single screen match its frame from design_handoff_tithe_launch, or invoked as /screen-fix with a frame ID or screen name.
argument-hint: <frame ID or screen name>
---

# screen-fix: one screen against one frame

Target: $ARGUMENTS

One screen, one frame, one view. If the request names more than one screen, stop and offer
`ui-sweep` instead. The hard rules in `CLAUDE.md` apply throughout. You never mark UI done:
the founder approves the side-by-side.

## 1. Load

- Find the frame and its view in `docs/FRAME-MAP.md`. If the frame has no view, or the map
  marks the live view as LEGACY and a redesign view also exists, stop and ask which file is
  the target.
- Open the frame PNG under `design_handoff_tithe_launch/screenshots/<board>/` and look at it.
- Read the view file and its direct subviews (types it constructs in its own body that live
  in the same feature folder). Shared components in `Tithe/Components/` and `Tithe/Design/`
  are not direct subviews.
- Read the ACTIVE rows of `docs/DECISIONS.md` for UI, copy and brand, plus any row that names
  this screen. A PENDING or OPEN row is not a rule: if the fix depends on one, stop and ask.
  Check `design_handoff_tithe_launch/Findings.md` for the screen's tree.
- Declare the file scope: the exact list of files you may edit. State it before editing.

## 2. Capture the "before" and list the deltas

Capture the screen in the simulator before changing anything (see Visual check below).
Compare frame, code and capture. List every delta under five headings, each with the frame
value, the code value and `file:line`:

1. Layout and spacing
2. Type
3. Color and ground
4. Copy
5. States (empty, loading, error, unreadable)

Where the frame and an ACTIVE decision disagree, the decision wins; list it as a conflict and
do not fix it toward the frame. Show the list and wait for the founder's go before editing.

## 3. Edit

- Edit only files in the declared scope. To touch anything else, stop and ask.
- A shared component is never in scope by default. If the fix needs one changed, stop, list
  its consumers from `docs/COMPONENTS.md` (re-grep to confirm), ask, and if approved add
  every consumer screen to the visual check.
- Tokens only: `TitheColors.*`, `TitheTypography.*` (DEC-025).
- Copy deltas are not yours to fix. A string that differs from the frame, or uses banned or
  retired vocabulary, is listed as left open and needs the founder's words and a P-number in
  the copy register (DEC-021). Never invent replacement copy.
- Stop and ask before anything on the stop list in `CLAUDE.md`.
- If a mid-task instruction contradicts an ACTIVE decision, stop and ask: "Lock this change
  or keep the existing decision?"

## 4. Build, then regression-guard

- Build the `Tithe` scheme. If the same build error survives 2 fix attempts, stop and report
  it with your diagnosis.
- Hand off to the `regression-guard` agent with: the declared file scope, the base commit,
  the test classes that cover this screen, and the DECISIONS.md rows relevant to the change.
  On FAIL, fix inside the scope and run it again, or stop and report.

## 5. Visual check

- Capture the screen after the change, on the iPhone 17 simulator with the status bar pinned
  to 9:41 (`xcrun simctl status_bar <udid> override --time 9:41`), in each drawn state you
  touched. Prefer the live container (DEC-045). If only the Debug router (`-titheScreen
  <node>`) can reach the state, use it and label the picture "router capture: shows layout,
  not live wiring".
- Save a side-by-side, frame on the left and build on the right, both labelled, to
  `docs/audits/compare/<YYYY-MM-DD>-<frame-id>-<state>.png` (before and after as separate
  files, suffix `-before` / `-after`). Do the same for every consumer screen of any shared
  component that changed.
- If you cannot capture (no simulator, the state needs hardware), say so; the look is then
  unverified.

## 6. Checkpoint and report

- Update `docs/PLAN.md` with the state of this item. Log any decision that came up as
  `PENDING` in `docs/DECISIONS.md`.
- Report: deltas fixed, by heading, with `file:line`; deltas left open and why; the build
  result and the regression-guard verdict; the side-by-side paths.
- End with "Awaiting your visual approval", never "done".
