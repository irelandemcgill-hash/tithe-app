# Task 0 report — take out what was built the wrong way

## Pre-flight

`git status --short` before starting: empty. Proceeded.

## Reverts (newest first)

1. `git revert --no-edit cbdbfee` → commit **afc4f2e** `Revert "docs(copy-register): P-46 and P-47 land their file:line"` — 1 file changed, 3 insertions(+), 3 deletions(-). No conflict.
2. `git revert --no-edit b3f5a05` → commit **3f7e7c2** `Revert "fix(home): Home shows a shield it did not start and ends it (F-26; P-46, P-47)"` — 13 files changed, 27 insertions(+), 648 deletions(-). No conflict.

Both revert commit messages are git's own default first line, unmodified.

## Exact-revert verification

Command:
```
git diff bdcf75e HEAD -- Tithe TitheTests Tithe.xcodeproj ShieldConfigExtension ShieldActionExtension DeviceActivityMonitorExtension TitheWidgets
```
Output: **(empty)**. Confirms the tree for those paths is byte-identical to `bdcf75e`, the commit immediately before the rejected work.

## Copy register edit

File: `.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`

Edited with Python's `csv` module (read with `newline=''`, wrote with `csv.writer(..., lineterminator='\n')` to match the file's existing `\n` line endings — first attempt used the module's default `\r\n` terminator and rewrote all 914 lines; caught via `git diff --stat`, reverted with `git checkout --`, redone correctly).

Three rows changed (status column only + notes column appended), identified by string value + second column == `pending (shield plan Task 5)`:

| row (0-indexed) | string | status before | status after |
|---|---|---|---|
| 911 | `Your schedule is on until 2:00 PM.` | `final` | `withdrawn 2026-09-18 (FD-119)` |
| 912 | `Your schedule is on.` | `final` | `withdrawn 2026-09-18 (FD-119)` |
| 913 | `End now` | `final` | `withdrawn 2026-09-18 (FD-119)` |

Notes column on all three got ` WITHDRAWN 2026-09-18: the Home state these were written for was rejected by the founder as wrong logic (FD-119); never shipped.` appended.

`git diff --stat`: 1 file changed, 3 insertions(+), 3 deletions(-). `git diff` confirmed exactly those three lines changed — no other row touched (the Task 4 "Reclaiming" / "Until 2:00 PM. Open Tithe to end early." / "Open Tithe to end early." rows are untouched, still `final`).

Committed as **1b68fa2** `docs: P-46 and P-47 withdrawn with shield Task 5 (FD-119)`.

## Build gate

`xcodebuild build -project Tithe.xcodeproj -scheme Tithe -destination 'platform=iOS Simulator,id=21BBED78-8619-4DEC-863D-BC0822AC0764' -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3` → **`** BUILD SUCCEEDED **`**.

Log: `task-0-logs/build-scheme.log`.

Warning check vs. the last full-scheme build (`.superpowers/sdd/2026-09-18-shield-way-out/task-2-logs/fix1-build-scheme.log`, 6 warnings, all boilerplate: 4x AppIntents metadata skip, DEBUG_INFORMATION_FORMAT/dSYM note, Crashlytics script-phase note):

This build showed those same 6 boilerplate warnings **plus** 6 Swift compiler warnings in `EditorialImageView.swift`, `TitheTabsTheme.swift` (x2), `AuditDetailView.swift`, `DashboardHabitCard.swift`, `TitheApp.swift`. Verified all five files are **byte-identical to `bdcf75e`** (`git diff bdcf75e HEAD -- <file>` empty for each) and none are in either revert's file list — these are pre-existing warnings in code untouched by this task, surfaced only because this build's incremental-compile scope (different set of invalidated files after the revert's dependency-graph changes) recompiled more of the tree than the baseline log's incremental build did. Not a regression introduced by Task 0.

## Test gate

Lane simulator `21BBED78-8619-4DEC-863D-BC0822AC0764` shut down and erased before the run.

```
xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination 'platform=iOS Simulator,id=21BBED78-8619-4DEC-863D-BC0822AC0764' -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3
```
run in the background, output teed to `task-0-logs/full.log`.

Result line (log line 9527/9529):
```
	 Executed 2452 tests, with 4 tests skipped and 0 failures (0 unexpected) in 30.147 (31.119) seconds
```
`** TEST SUCCEEDED **` at line 9537. Matches the expected **2452 executed, 0 failures** exactly (the rejected Task 5 work had added 6, for 2458).

`scripts/ship-check.sh` not touched.

## Final state

```
$ git status --short
(empty)
```

Commits this task produced, in order: `afc4f2e`, `3f7e7c2`, `1b68fa2`.
