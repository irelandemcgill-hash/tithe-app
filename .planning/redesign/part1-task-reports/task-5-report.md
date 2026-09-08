# Task 5 report — C2: Firestore rules, emulator suite, SharedMoment model (no deploy)

Full report also committed on-branch at `.planning/redesign/port-c2-community-report.md`
(commit `e3901b5`). This file mirrors the same content per the ledger's
mirroring ruling.

Branch `port/community-rules` from `ui-ux-audit-polish` @ `b90b2b3`.

## Ancestry check

`git merge-base ui-ux-audit-polish tabs-surfaces` = `26f0b4e`. Lane commits
between that and `9d262d5^`:
```
e29a142 docs(plan): dated correction — mini settle-sheet owned by Task 4 (stale Task-2 cross-ref)   -> planning doc only
74a38d3 chore(gate): bump MIN_IOS_TESTS 1321 -> 1328 (Task 1, +7 net-new)                            -> scripts/ship-check.sh only
9e47053 feat(home): Day-10 fitness-debt engine + HomeStanding.alert                                  -> touches project.pbxproj (+4 lines) — SAME FILE 9d262d5 touches
3d73aa3 docs(plan): tabs-surfaces — 20 tasks                                                          -> planning doc only
```
`9e47053` is this same plan's Task 6 (not yet ported to mainline), so a
pbxproj conflict was flagged as a real risk per the controller's warning.

Result: `git cherry-pick 9d262d5 0b94355` printed "Auto-merging
Tithe.xcodeproj/project.pbxproj" and completed cleanly — **no conflict, no
manual 4-entry resolution needed.** Verified after the fact: `plutil -lint`
returns OK, and all three files this task registers
(`SharedMoment.swift`, `SharedMomentTests.swift`, `CommunityFeedService.swift`)
each carry exactly the four required pbxproj entries (PBXBuildFile,
PBXFileReference, group child, correct target's Sources phase).

## Cherry-pick hashes

- `6c2f8f4` = cherry-pick of `9d262d5` — "feat(community): shared-moment model
  + Firestore rules (K.8/K.9)" (13 files, 6390 insertions)
- `32167d0` = cherry-pick of `0b94355` — "fix(community): rules hardening
  (Task 2 review follow-ups)" (3 files, 94 insertions)

Both kept their original commit messages (per instructions).

## Hard-gate check

`git diff b90b2b3 --stat | grep -iE "SessionService|ConsequenceService|ConsequenceRecord|FitnessExitDecisionView|ConsequenceConfirmationView|Dwolla|Plaid|StoreKit"`
→ no output. None of those files were touched.

## Backend — functions jest + rules emulator (local only)

```
cd backend/functions && npm ci --no-audit --no-fund   # added 515 packages
npm test
  Test Suites: 9 passed, 9 total
  Tests:       104 passed, 104 total

cd backend/firestore-rules-tests && npm ci --no-audit --no-fund   # added 346 packages
cd backend && npm run test:rules   # firebase emulators:exec --only firestore --project tithe-rules-test "npm --prefix firestore-rules-tests test"
  Test Suites: 1 passed, 1 total
  Tests:       26 passed, 26 total
  ✔  Script exited successfully (code 0)
```
`firebase deploy` was never run. The rules suite ran only against
`firebase emulators:exec` (local emulator).

### How `B` was counted

`git show 9d262d5 -- scripts/ship-check.sh` and `git show 0b94355 -- scripts/ship-check.sh`
are both empty. `git log --oneline tabs-surfaces -- scripts/ship-check.sh`
surfaces the lane's separate floor-bump commit: `3a52239 chore(gate): bump
MIN_IOS_TESTS 1328 -> 1336, MIN_BACKEND_TESTS 99 -> 104 (Task 2)`. Its body
states `B` = the `backend/functions` npm-test total only (104), and
explicitly excludes the rules-emulator suite ("Firestore rules verified
separately (NOT counted in either floor)"). This task used exactly that
method: `B = 104`.

## iOS — build, suite, floor

```
xcodebuild test -scheme Tithe -destination "id=AFE2FFD3-BA6D-4533-B7C2-4907B60B0D1E" \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-int -resultBundlePath .../c2.xcresult
  Executed 1357 tests, with 4 tests skipped and 0 failures

xcrun xcresulttool get test-results summary --path .../c2.xcresult
  "totalTestCount" : 1357   "passedTests" : 1353   "skippedTests" : 4   "failedTests" : 0
```
`N2 = 1357` = Task 4's `N` (1349) + 8, matching `SharedMomentTests.swift`'s 8
`func test...` methods exactly (verified by grep). `0b94355` added 0 new iOS
test methods (regex hardening only inside an existing test), consistent with
lane accounting.

## Floor diff

```
MIN_IOS_TESTS=1349      -> MIN_IOS_TESTS=1357
MIN_BACKEND_TESTS=99    -> MIN_BACKEND_TESTS=104
```
Committed `834f8b1`.

## Commits (branch `port/community-rules`, base `b90b2b3`)

```
6c2f8f4 feat(community): shared-moment model + Firestore rules (K.8/K.9)          [cherry-pick]
32167d0 fix(community): rules hardening (Task 2 review follow-ups)                [cherry-pick]
834f8b1 chore(gate): floors iOS -> 1357, backend 99 -> 104 (community rules + SharedMoment port)
e3901b5 docs(redesign): port C2 report (community rules, no deploy)
```

Stopped after the report commit per instructions — did NOT `git switch
ui-ux-audit-polish` / merge / push. That fast-forward + review gate is the
controller's step.

## Self-review

- Cherry-picked exactly `9d262d5` then `0b94355`, in order, onto the correct
  base and branch.
- No hard-gate file touched (grep-verified against the full diff).
- No `firebase deploy` anywhere in this session's command history.
- `plutil -lint` clean; all four pbxproj entries present for each of the
  three registered files (verified by direct grep, not assumed from a clean
  cherry-pick exit code).
- `B` and `N2` both independently measured from tool output (jest summary
  line, `xcresulttool`), with the counting method for `B` cited to a specific
  lane commit rather than inferred.
- Floor comment block added above the `MIN_IOS_TESTS=1357` /
  `MIN_BACKEND_TESTS=104` line, following house style (dated, cites the
  precedent commit, states what was and wasn't counted).

## Concerns

- None blocking. Minor note carried into the report: the rules-emulator
  suite (26 tests) is not wired into `scripts/ship-check.sh`'s automated
  gate — this matches the lane's own original choice (not a regression
  introduced by this port), but a future task could fold `npm run test:rules`
  into `ship-check.sh` as a non-deploying step if the founder wants that
  automated.
- Rules NOT deployed — founder item, as required.

## Return summary

STATUS: DONE
Commit hashes: 6c2f8f4 (cherry-pick 9d262d5), 32167d0 (cherry-pick 0b94355), 834f8b1 (floors), e3901b5 (report)
iOS: 1357 total / 1353 passed / 4 skipped / 0 failed (N2, new floor MIN_IOS_TESTS=1357). Backend: 104 total / 104 passed / 0 failed (B, new floor MIN_BACKEND_TESTS=104). Rules emulator: 26/26 passed, not gated.
Concerns: rules-emulator suite (26 tests) is real but not wired into ship-check.sh's automated gate — matches lane's own original choice, not a regression; folding `npm run test:rules` into ship-check.sh is a possible future task if the founder wants it automated. No blocking issues.
