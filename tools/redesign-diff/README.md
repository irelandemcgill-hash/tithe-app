# `tools/redesign-diff` — the redesign visual gate's two scripts, tracked

`compare.mjs` and `capture-references.mjs` are the tools the September 2026 iOS
redesign program's visual gate runs on. Every diff percentage in every phase
report (`.superpowers/sdd/2026-09-02-redesign-phase0/phase*-report.md`) was
produced by them.

## Why this directory exists

**The canonical runtime location is the design drop, not this directory:**

```
<drop root>/design_handoff_tithe_app/_claude_code/tools/
```

on this machine, today:

```
/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/_claude_code/tools/
```

That directory is where the tools are actually invoked from — they resolve
`../reference/<node>.png` and `../../../build/shots/<node>.png` relative to
their own file location, and they need the drop's `node_modules`
(`pixelmatch`, `pngjs`, `playwright`). **Run them there. Do not run them from
here** — the relative paths do not resolve from inside this repository.

`<drop root>/scratchpad/` is excluded by `.gitignore:42`, so the drop — and
with it the program's own gate tool — is **not under version control**. The
line-height round (`lineheight-round-report.md` §PART B, §Concerns 5) flagged
that: `6e065ba` is a deliberate *record-only* commit describing a change to
`compare.mjs` whose bytes exist nowhere in this repository's history.

This directory closes that hole. The copies here are the tracked record of what
the gate tool was, so a reviewer can read the masking rules and the thresholds
that produced a reported number without needing the drop on disk.

## The two copies MUST be kept byte-identical

These files are a **mirror**, not a fork. There is exactly one implementation;
this is a second copy of it under version control.

- Change the tool in the **drop** (canonical), then re-copy it here in the same
  commit, and say in the commit body what changed and how it was verified.
- Never edit the copy in this directory and leave the drop behind — the drop is
  what actually runs, so an edit that lives only here changes no number and
  silently makes the tracked record a lie.

## Verifying parity

```bash
tools/redesign-diff/verify-parity.sh
# or against a drop in another location:
tools/redesign-diff/verify-parity.sh /path/to/design_handoff_tithe_app/_claude_code/tools
```

Exit 0 when both files are byte-identical to the drop's, 1 on any drift (it
prints the `diff`), 2 when the drop is not present on this machine — "cannot
check" is reported as its own outcome and never as a pass.

`RedesignDiffToolPinTests` (test target) additionally pins the *tracked* copy's
own gate constants — the island mask fraction, the rounded-frame geometry, the
FD-11 thresholds and the band-attribution floor — so an edit here that changes
what the gate means fails the suite instead of passing quietly. That pin reads
only files inside this repository; it cannot see the drop, which is exactly why
`verify-parity.sh` exists alongside it.

## What each script does

| Script | Job |
|---|---|
| `capture-references.mjs` | Serves the handoff folder over HTTP, opens each `Flow - *.dc.html` sheet in Chromium, scrolls every frame into view (frames mount lazily and screenshot blank otherwise), and captures each `[data-screen-label]` element at 402x874 @2x into `../reference/<nodeId>.png`. |
| `compare.mjs` | Diffs `build/shots/<nodeId>.png` against `../reference/<nodeId>.png` with pixelmatch at threshold 0.1, applying the founder-approved Dynamic Island / status-bar band mask and the rounded-frame corner mask, writes `build/diff/<nodeId>.png`, prints the percentage plus the masked pixel counts, and exits 1 over the FD-11 threshold for that screen (photo 4.5% / text 2.5%, per `photo-screens.json`). |
