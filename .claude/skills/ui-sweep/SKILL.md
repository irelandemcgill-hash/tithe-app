---
name: ui-sweep
description: Audit many Tithe screens against their design frames and docs/DECISIONS.md and write ranked findings. Use when asked for a UI audit or sweep across a board, a flow or the whole app, or invoked as /ui-sweep. Read-only on source; fixes nothing.
argument-hint: [board, flow or screen list; default all]
---

# ui-sweep: audit many screens, fix none

Scope: $ARGUMENTS (if empty, every frame in `docs/FRAME-MAP.md` that has a view).

This skill reads, captures and reports. It edits no source file. It writes only the findings
file and the side-by-side pictures.

## 1. Load

- Read `docs/DECISIONS.md` and `docs/FRAME-MAP.md`. Audit against ACTIVE rows only. A screen
  that differs from a PENDING or OPEN row is not a defect; list it under "Waits on a ruling".
- Build the list of screens in scope from the frame map: frame, view file, live status.

## 2. Capture

Capture each screen in scope on the iPhone 17 simulator with the status bar pinned to 9:41.
Prefer the live container (DEC-045). Where only the Debug router reaches a state
(`scripts/capture-sweep.sh` captures every router node), use it and label those pictures
"router capture: shows layout, not live wiring". Save a side-by-side, frame left and build
right, both labelled, to `docs/audits/compare/<YYYY-MM-DD>-<frame-id>-<state>.png`. Screens
you could not capture are listed as "not captured" with the reason.

## 3. Audit each screen

Compare frame, capture and code. Record deltas in the same five groups as `screen-fix`:
layout and spacing, type, color and ground, copy, states (empty, loading, error, unreadable).
Also record:

- A live view that is still LEGACY where the frame expects the redesign.
- An ACTIVE decision the screen breaks (name the `DEC-nnn`), including banned or retired
  vocabulary in its strings and hardcoded colours or fonts. For copy, flag where new words
  are needed; never write the replacement.
- A frame that disagrees with an ACTIVE decision. The decision wins; record it as a frame
  conflict for the founder, not as a screen defect.
- A delta that lives in a shared component: name the component and its other consumers from
  `docs/COMPONENTS.md`, since fixing it changes them too.

Every finding cites `file:line`, the frame file and the side-by-side. A finding you could not
check in code is labelled "not checked". For large scopes, split the boards across parallel
read-only agents; give each agent the relevant DECISIONS.md rows by ID and gist in its
prompt, and verify a sample of their findings yourself before writing them down.

## 4. Rank and write

Write `docs/audits/ui-sweep-YYYY-MM-DD.md` (today's date; add a suffix if one exists). Rank
by severity:

1. **Blocks launch**: a member sees the wrong screen, a broken state, or a false statement.
2. **Breaks a decision**: an ACTIVE `DEC-nnn` row is violated on a live surface.
3. **Off the frame**: visible difference in layout, type or colour.
4. **Polish**: small spacing or weight differences.

Each finding gets an ID (`S-01`, `S-02`, …), the screen, the frame, the delta, the citation,
the side-by-side path, the governing decision if any, and the files a fix would touch. End
with: waits on a ruling; frames with no view; views with no frame; not captured; not checked.

## 5. Checkpoint and stop

Update `docs/PLAN.md` (the sweep is done; the fixes are not) and log any decision that came
up as `PENDING` in `docs/DECISIONS.md`. Report the counts per severity and the path of the
findings file, then stop. Fix nothing. When the founder approves specific finding IDs, each
approved screen is fixed with `screen-fix`, one screen at a time, and she approves each
side-by-side.
