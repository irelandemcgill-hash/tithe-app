# Plan 4 ledger (Home), 2026-09-12

Same session as plan 3, same machine, same lane simulator (`tithe-p3-sim`) and DerivedData.

## Rulings (plan-writer, founder can reverse)

- H1 the seam inside the shipped `HomeView` (three flag sites: surface, refresh read, habits seam plus the surface builder).
- H2 the shipped tab bar stays functional under the flag; `showsTabBar: false` in the shell.
- H3 date "EEEE, MMM d" in the member's locale; monogram = given name's first letter, "T" fallback (PROPOSED).
- H4 every figure through the shipped formatters; an empty string is an absent module.
- H5 the Commit Flow variants' sentences with live numbers; the reclaimed widget only for a pending early exit (never on the live route, since `.completed` is never an early exit).
- H6 `-titheSeedHome <node>` fixture mode on the real route; `-titheSeedHomeUpcoming`, `-titheSeedHomeDebtDays`, `-titheSeedHomeCoverHidden`.
- H7 one locked label per node; the shipped action underneath; soon's "View terms" reaches the schedule.
- H8 the outstanding figure joined to the session that ended within 120 s of the record's trigger, else absent.

## Session rulings

- S1 The frame's "Thursday, Aug 28" is a 2025 date; the test pins 2025-08-28.
- S2 Foundation's narrow no-break space before the meridiem is normalised to a plain space in the attested stamp (a formatting choice, not copy).
- S3 `simctl spawn defaults write group.X` lands in the simulator user's preferences, not the app-group container the app reads (verified against both plists). The obligation seeds therefore accumulated in the container across launches and outranked pending, verified and Day-7. The capture script reinstalls the app per launch and writes the corrupt ledger blob into the container's own plist with `plistlib`.
- S4 Fixture-vs-fixture relaunch is 0 px; seeded-vs-fixture through Gate 4 is 76 to 127 px on glyph edges on eight of nine nodes (`obPending`, the one non-photo node, is 0). Recorded as FD-33's gate question, not tuned.
- S5 Two test runs on the lane DerivedData hung in the runner ("hung before establishing connection"); reruns passed. Plan 3 ledger S7 stands: the gate runs with the script's defaults.
- S6 Task 1's mutants b and c were narrowed to their target tests as in plan 3.

## Commits on the lane

- `3e99c6c` docs(plans): plan 4 with the Gap Audit
- `548216e` feat(redesign): Home mapping; action and tab-bar parameters (Task 1); mutants a to e killed
- `63bf613` feat(redesign): the seam, the seeds, nine captures (Task 2); mutant f killed
- `43ab198` docs(redesign): the review packet (Task 3)
- `d809f18` fix(redesign): bare #else on two flag sites (the first full run tripped `RedesignFlagPinTests`)
- `38ce6ba` chore(gate): floor 2124 -> 2151
- (the report commit follows)
- S7 The first full suite at `43ab198` tripped `RedesignFlagPinTests.test_everyRedesignEnabledIfHasAnElse` on the two new HomeView sites without a bare `#else`; fixed, suite re-measured at 2151/0.
- S8 Ship check: the first attempt at `38ce6ba` with the script's defaults hung the runner (zero tests); `xcrun simctl erase` on the default `iPhone 17` and the same command passed first time (2151/0, backend 104, Release clean). Combined with plan 3's S7 and today's other hangs, the condition is a simulator driven by `simctl launch` since its last erase, not the DerivedData path. Rule: erase the gate device before every ship check on this machine.
