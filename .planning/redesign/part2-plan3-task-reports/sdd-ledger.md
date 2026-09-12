# Plan 3 ledger (Convergence), 2026-09-12

Session: the new machine's first Tithe session after the migration. The superpowers SDD skill
is not installed here; tasks were executed in order by one session with the same per-task
report, named-mutant and floor discipline. Simulators created today: `tithe-p3-sim`
(21BBED78-8619-4DEC-863D-BC0822AC0764) for the lane, `tithe-p3-proposal-sim`
(71F39ECA-C90C-4D04-9346-5F27BDA27AFB) for the proposal branch. DerivedData
`tithe-redesign-p3`, `tithe-p3-proposal`.

## Rulings (plan-writer, founder can reverse)

- C1 paywall over a bridge; live conformer as a proposal (B2 precedent).
- C2 OB-1 hybrid stands; one additive default-nil hook on the shipped intake.
- C3 rows from blocks: slot grouping, declared timing as label, Daily/Mon–Fri/Sat–Sun (PROPOSED), compact range note.
- C4 12-hour bare-number hour (retired lane's rule) as a pure mapping.
- C5 shipped success haptic kept.
- C6 seeds `-titheSeedPaywall`, `-titheSeedSchedule`, `-titheSeedScheduleRows`, `-titheSeedScheduleAnswers`, `-titheSeedCelebrationHour`.

## Session rulings (S-numbered, this session)

- S1 Tasks 3 and 4 committed together (`b832e68`): their container, seed, project and pin edits interleave; the plan's two commits would have needed partial staging of one hunk.
- S2 Mutants b and c of Task 1 run with `-only-testing` narrowed to the one pinned test: the in-flight mutation turns the gated test's poll into a hang rather than a failure. Noted in `task-1-report.md`.
- S3 The drop's `compare.mjs` resolves `build/shots` one level above `design_handoff_tithe_app`; an untracked symlink `design-drop-2026-09-02b/build -> design_handoff_tithe_app/build` restores the plan's documented path. Tool parity with the repo mirror verified OK.
- S4 Live walk of the hybrid deferred: the simulator integration needs `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`, which only the founder can run. Labelled not-yet-walked.
- S5 Task 2 Step 0: the lane (Tasks 3, 4, floor) merged into the proposal branch before cutting the patch; conflicts in the project file (union), the container header (union) and the pin test (union; guard 8 -> 5) resolved by hand.

## Commits on the lane

- `f9e823f` feat(redesign): paywall flow over a bridge with the seeded conformer (Task 1) + the plan
- `b832e68` feat(redesign): starting schedule hybrid and celebration wired (Tasks 3 and 4)
- `f12bc6f` chore(gate): bump iOS test floor 2073 -> 2122
- `ad0ce45` docs(proposals): live paywall bridge (Task 2)
- `1053055` fix(redesign): plan 3 review fixes (I1, I2, M3 to M7); mutants e, f killed
- (the report commit follows.)

## Suite

Full suite at `b832e68`: 2122 total, 2118 passed, 4 skipped, 0 failed (`xcresulttool`). Floor 2122.
- S6 Review round: the independent reviewer's 2 Important and 5 Minor findings all fixed in one commit before the final suite and ship check; two new pins each with a killed mutant. The first ship-check attempt on the lane hung in the test runner ("hung before establishing connection") while the proposal branch's build ran on the second simulator; rerun alone.
- S7 Ship check DerivedData: three runs with `TITHE_DD=tithe-redesign-p3` (the lane's DerivedData, also used by this session's direct test and mutant runs) died with "The test runner hung before establishing connection" after ~340 s and zero tests, on `tithe-p3-sim` and on `iPhone 17`, while direct `xcodebuild test` runs against that DerivedData passed and a name-based one-class run passed; the PATH and the destination form were ruled out. The gate with its default `tithe-shipcheck` DerivedData and default device passed first time. Consistent with the script's own `DERIVED_DATA` comment (a poisoned build-service instance, isolated by path). Rule for this machine: never pass `TITHE_DD` to the gate.
