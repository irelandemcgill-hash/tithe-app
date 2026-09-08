# Task 6 report: C3a — Day-10 engine half; money-path hunks become a proposal

**Branch:** `port/day10-engine` from `ui-ux-audit-polish` @ `e3901b5`
**Commit:** `84cd7b13980f307f82795b8d2a7dcc0454c0b7dd`

## Ancestry check

`git merge-base ui-ux-audit-polish tabs-surfaces` = `26f0b4ef158122bccb7eeeac42fa8f115e90f803`.

Checked `git log --oneline $MB..9e47053^ -- <file>` for all 9 files to be ported
(`Tithe/Models/FitnessDebt.swift`, `Tithe/Screens/Home/HomeStateResolver.swift`,
`Tithe/Screens/Home/HomeComponents.swift`, `Tithe/Screens/Home/HomeView.swift`,
`Tithe/Utilities/CopyBank.swift`, `Tithe.xcodeproj/project.pbxproj`,
`TitheTests/FitnessDebtDayTenTests.swift`, `TitheTests/HomeStateResolverTests.swift`,
`TitheTests/HomeViewTests.swift`) — **zero lane commits** touch any of them between the
merge-base and `9e47053^`. `9e47053` is the first lane commit touching these files.

Note: `Tithe/Models/FitnessDebt.swift` already exists on `ui-ux-audit-polish` (added by
pre-redesign shipped history: `3740648`, `c5aa26d`, `c1017ca`, `480cb49`, `49f4094` —
none of which are lane commits; they predate the merge-base). This matches the brief's
expectation: the `9e47053` hunk to `FitnessDebt.swift` **modifies** an existing file, it
does not add one.

## Cherry-pick and restore

```
git switch -c port/day10-engine ui-ux-audit-polish
git cherry-pick -n 9e47053
```

Result: **clean auto-merge, no conflicts** — `Tithe.xcodeproj/project.pbxproj` auto-merged
without manual intervention (exit code 0, no `<<<<<<<` markers). All 12 files from the
original commit staged: 9 target files (M) plus the 3 gated files (M/M/M) plus new file
`TitheTests/FitnessDebtDayTenTests.swift` (A).

```
git restore --staged --worktree Tithe/Services/SessionService.swift Tithe/Views/FitnessExitDecisionView.swift TitheTests/SessionServiceTests.swift
```

**Empty-diff proof** (ran immediately after restore):

```
$ git diff --stat -- Tithe/Services/SessionService.swift Tithe/Views/FitnessExitDecisionView.swift TitheTests/SessionServiceTests.swift
(no output)
```

Confirmed empty both in the working tree (`git diff --stat`) and, again, at commit time
against the index (`git diff --cached --stat -- <same 3 files>` before committing — also
empty). The three gated files carry **zero diff** in the resulting commit.

## Conflict resolution / pbxproj

No manual conflict resolution was needed — the cherry-pick's auto-merge of
`project.pbxproj` succeeded cleanly with git's own merge driver, so the "resolve by hand"
contingency in the task decisions did not arise.

Verified anyway, per the decision note:
- `plutil -lint Tithe.xcodeproj/project.pbxproj` → `OK`
- Four consistent entries for `FitnessDebtDayTenTests.swift` confirmed at lines 34
  (`PBXBuildFile`), 471 (`PBXFileReference`), 1370 (group membership), 1989 (`Sources`
  build phase) — `grep -c` = 4.

## Build result

`xcodebuild build -scheme Tithe -destination "id=AFE2FFD3-BA6D-4533-B7C2-4907B60B0D1E" -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-int` → **BUILD SUCCEEDED** (exit code 0, no `error:` lines). No hunk in `HomeView.swift`/`HomeComponents.swift` references anything only the `SessionService`/`FitnessExitDecisionView` hunks add — `.alert` derivation (`HomeView.fitnessStanding(for:now:)`) reads only `FitnessDebt.isPastAlertThreshold(now:)`, which lives in the ported `FitnessDebt.swift` hunk itself. **Nothing needed to be moved into the proposal beyond the three files already excluded.**

## Test results

Three target test classes (`-only-testing:TitheTests/FitnessDebtDayTenTests -only-testing:TitheTests/HomeStateResolverTests -only-testing:TitheTests/HomeViewTests`):

| Class | Executed | Failed |
|---|---|---|
| `FitnessDebtDayTenTests` | 4 | 0 |
| `HomeStateResolverTests` | 6 | 0 |
| `HomeViewTests` | 12 | 0 |
| **Subtotal** | **22** | **0** |

Full suite (`xcodebuild test`, result bundle `c3a.xcresult`, via `xcrun xcresulttool get test-results summary`):

```
"totalTestCount" : 1363
"passedTests" : 1359
"failedTests" : 0
"skippedTests" : 4
```

**N3a = 1363** (0 failed, 4 skipped, consistent with the pre-existing skip count on
`ui-ux-audit-polish`). This is above the current floor `MIN_IOS_TESTS=1357`; per
instructions **the floor is not bumped in this task** (Task 7 bumps once for C3).
Backend was not touched by this task (no backend files in scope) so `MIN_BACKEND_TESTS=104`
is unaffected and was not re-run.

## Proposal

`.planning/proposals/2026-09-day10-session-service.md` + companion `.patch` (184 lines,
generated via `git show 9e47053 -- Tithe/Services/SessionService.swift Tithe/Views/FitnessExitDecisionView.swift TitheTests/SessionServiceTests.swift`). `git apply --check` on the patch against the committed tree returns exit 0 (clean apply confirmed by dry run, never actually applied).

One-paragraph description of the `SessionService` hunk (verified-in-code from the patch):

> `SessionService.expireStaleFitnessDebtIfNeeded()` (patch lines 107-117) fires on every
> foreground `reconcile()` sweep once onboarding is complete. Its detection guard is
> unchanged: read `FitnessDebtManager.loadStoredDebt()` (the unfiltered accessor for the
> `FitnessDebt` struct persisted as JSON under `AppGroup.Keys.activeFitnessDebt` /
> `"tithe.fitness.activeDebt"`, `Tithe/AppGroup.swift:311`) and check `Date() >=
> debt.endDate` (patch line 113). What changes: the pre-hunk behavior deletes the debt
> record outright via `AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)`
> (patch line 115, removed by this hunk) once the 2-day carry-forward window closes; the
> hunk replaces that deletion with a no-op log line (patch line 116), so the debt now
> survives indefinitely past Day 2 pending explicit settlement. The companion hunk in
> `FitnessExitDecisionView.swift` adds `FitnessDebtManager.clearDebt(defaults:)` (patch
> lines 135-137) as the one remaining way to clear a debt, intended for explicit
> settlement callers (Task 4's "Give instead", Task 2's Community settlement surface) —
> but per the commit message those callers are **not wired in this hunk**. `FitnessDebt`
> is explicitly the record type of a wellbeing-session consequence (its own doc comment
> analogizes it to a money member's Dwolla redirection, and notes `ConsequenceRecord`s
> are minted from its value elsewhere in `SessionService`), so this hunk is a change to
> consequence-execution/settlement lifecycle logic — the money-path hard gate — even
> though the obligation itself is denominated in steps/minutes, not dollars.

The doc also states plainly: `.alert` renders on Home without this hunk (the resolver
reads the standing via `FitnessDebt.isPastAlertThreshold(now:)`; this hunk changes what
the engine writes/clears, not what the resolver reads) — with the caveat that the
pre-existing Day-2 auto-delete (unaffected by holding this hunk back) means a debt is
gone from storage before Day 10 in practice, so `.alert` is wired but not reachable
end-to-end until this proposal (or an equivalent founder-approved fix) is applied. That
caveat is recorded in the proposal doc's "What ships without this hunk" section.

## Self-review

- Three gated files (`SessionService.swift`, `FitnessExitDecisionView.swift`,
  `SessionServiceTests.swift`) carry zero diff in the final commit — verified twice
  (pre-commit working tree, pre-commit staged index).
- No restricted git operation was used — no `reset --hard`, no `checkout --` on a tracked
  file the agent didn't itself just restore per the sanctioned Step 1 pattern, no
  `stash drop`, no `clean`, no `push`.
- `git cherry-pick -n` + `git restore --staged --worktree` used exactly as the brief's
  sanctioned Step 1 describes; no forbidden discard of unrelated work occurred (tree was
  clean before starting, only the cherry-picked hunks were ever staged).
- Build and full-suite test both ran to completion in the foreground with no
  `CODE_SIGNING_ALLOWED=NO` override.
- Counts sourced from `xcrun xcresulttool get test-results summary`, not from log
  scraping.
- Commit message matches the brief's text exactly, including the `Co-Authored-By:
  Claude Fable 5.1 <noreply@anthropic.com>` trailer.
- Stopped after the single commit; did not bump `MIN_IOS_TESTS`/`MIN_BACKEND_TESTS`.
- Did not touch `.claude/worktrees/redesign`.

## Concerns

- The Day-10 `.alert` standing is fully wired on `port/day10-engine` but is not
  reachable end-to-end until the `SessionService` proposal patch is founder-approved and
  applied, because the pre-existing (build-24/audit-P1) Day-2 auto-delete still removes
  the debt from storage before Day 10 arrives. This is a known, accepted, and documented
  consequence of the split (see the proposal's "What ships without this hunk" section),
  not a defect introduced by this task — flagging it so the controller/founder sees it
  called out explicitly rather than discovering it later.
- `git commit` printed a "Your name and email address were configured automatically"
  notice (author resolved to `irelandmcgill@Mac.lan` rather than the configured
  `irelandmcgill@gmail.com`) — informational only, did not touch global git config per
  the safety rules; noting it in case commit authorship attribution matters downstream.
