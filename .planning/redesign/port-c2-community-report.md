# Port C2 — Firestore rules, emulator suite, SharedMoment model (Task 5)

Branch `port/community-rules` from `ui-ux-audit-polish` @ `b90b2b3`. No deploy — emulator only.

## Ancestry check (before cherry-picking)

`git merge-base ui-ux-audit-polish tabs-surfaces` = `26f0b4e`. Commits between that
merge-base and `9d262d5^` (the lane commit immediately preceding the first
cherry-pick target):

```
e29a142 docs(plan): dated correction — mini settle-sheet owned by Task 4 (stale Task-2 cross-ref)
74a38d3 chore(gate): bump MIN_IOS_TESTS 1321 -> 1328 (Task 1, +7 net-new)
9e47053 feat(home): Day-10 fitness-debt engine + HomeStanding.alert
3d73aa3 docs(plan): tabs-surfaces — 20 tasks
```

`9e47053` touches `Tithe.xcodeproj/project.pbxproj` (`git show --stat 9e47053`
confirms 4 lines) — the same file `9d262d5` also modifies (+8 lines) — so a
pbxproj conflict was expected per the controller's warning (this is the same
`9e47053` Task 6 will port later; it is not yet on mainline). `e29a142`,
`74a38d3`, `3d73aa3` touch only planning docs and `scripts/ship-check.sh`, no
overlap.

In the event, `git cherry-pick 9d262d5 0b94355` reported `Auto-merging
Tithe.xcodeproj/project.pbxproj` and completed with **no conflict markers** —
git's context-based merge resolved the pbxproj hunk cleanly because `9d262d5`'s
four new-file insertions (SharedMoment.swift, SharedMomentTests.swift,
CommunityFeedService.swift's build-file entry was already present via a
different lane, — see below) landed in blocks unaffected by `9e47053`'s
additions. Verified post-cherry-pick (all four required entries present for
each of the three files this task registers):

```
$ grep -n "CommunityFeedService" Tithe.xcodeproj/project.pbxproj
114:  A3E15CDC539722E547F37B2B /* CommunityFeedService.swift in Sources */ = {isa = PBXBuildFile; ...};
774:  F06130A52AC9B1AFEAD57A7D /* CommunityFeedService.swift */ = {isa = PBXFileReference; ...};
1215:  F06130A52AC9B1AFEAD57A7D /* CommunityFeedService.swift */,        (group child)
1931:  A3E15CDC539722E547F37B2B /* CommunityFeedService.swift in Sources */,  (Sources phase)
```
`SharedMoment.swift` (SM100001/SM100002) and `SharedMomentTests.swift`
(SM200001/SM200002) each show the same four-entry pattern (PBXBuildFile,
PBXFileReference, group child, Sources phase — app target for SharedMoment.swift
at the `:1870` phase, TitheTests target for SharedMomentTests.swift at the
`:2057` phase).

```
$ plutil -lint Tithe.xcodeproj/project.pbxproj
Tithe.xcodeproj/project.pbxproj: OK
```

No hand resolution was required. `git merge-tree` was not run (advisory-only
per Tasks 2/3's ruling; the ancestry/stat check above stood in for it).

## Cherry-picks

```
git switch -c port/community-rules ui-ux-audit-polish
git cherry-pick 9d262d5 0b94355
```

- `6c2f8f4` — "feat(community): shared-moment model + Firestore rules (K.8/K.9)"
  (from `9d262d5`) — 13 files, 6390 insertions: `.gitignore`, `project.pbxproj`,
  `Tithe/Models/SharedMoment.swift`, `Tithe/Services/CommunityFeedService.swift`,
  `TitheTests/SharedMomentTests.swift`, `backend/firestore-rules-tests/*`,
  `backend/firestore.rules`, `backend/functions/__tests__/deleteAccount.test.js`,
  `backend/functions/index.js`, `backend/package.json`.
- `32167d0` — "fix(community): rules hardening (Task 2 review follow-ups)"
  (from `0b94355`) — 3 files, 94 insertions: `TitheTests/SharedMomentTests.swift`
  (isolation-pin regex widened), `backend/firestore-rules-tests/sharedMoments.rules.test.js`
  (+2 negative emulator tests for `sharedAt` spoofing), `backend/firestore.rules`
  (`momentReports.momentId` length cap).

Both commits kept their original messages (not rewritten).

## Hard-gate check

```
$ git diff b90b2b3 --stat | grep -iE "SessionService|ConsequenceService|ConsequenceRecord|FitnessExitDecisionView|ConsequenceConfirmationView|Dwolla|Plaid|StoreKit"
(no output)
```
None of the money-path / consequence files were touched. Full file list is the
13 files above plus `scripts/ship-check.sh` (floor bump, Step 3).

## Step 2 — Backend unit tests + rules emulator suite (local only, no deploy)

```
$ cd backend/functions && npm ci --no-audit --no-fund   # added 515 packages
$ npm test
Test Suites: 9 passed, 9 total
Tests:       104 passed, 104 total
Time:        0.618 s
```

```
$ cd backend/firestore-rules-tests && npm ci --no-audit --no-fund   # added 346 packages
$ cd backend && npm run test:rules   # firebase emulators:exec --only firestore --project tithe-rules-test "npm --prefix firestore-rules-tests test"
Test Suites: 1 passed, 1 total
Tests:       26 passed, 26 total
Time:        1.339 s
✔  Script exited successfully (code 0)
i  emulators: Shutting down emulators.
```
(The `GrpcConnection ... PERMISSION_DENIED` lines in the run's console output
are expected — they are Firestore's client-side warning for the suite's
negative test cases, i.e. writes/deletes the rules correctly reject, not test
failures.)

**`firebase deploy` was never run.** Rules were exercised only against the
local Firestore emulator (`firebase emulators:exec`).

### How `B` (MIN_BACKEND_TESTS) was counted

`git show 9d262d5 -- scripts/ship-check.sh` and `git show 0b94355 -- scripts/ship-check.sh`
are both empty — neither cherry-picked commit touches `ship-check.sh`. Per the
controller's instruction, the lane's floor bump lives in a separate chore
commit: `git log --oneline tabs-surfaces -- scripts/ship-check.sh` surfaces
`3a52239 chore(gate): bump MIN_IOS_TESTS 1328 -> 1336, MIN_BACKEND_TESTS 99 -> 104 (Task 2)`,
whose body states explicitly:

> Backend +5 net-new — ... `npm test` in backend/functions: 104 total (104
> passed, 0 failed). Floor 99 -> 104.
> Firestore rules verified separately (NOT counted in either floor): a new
> real-emulator suite, ... (20 tests, ...) ... run via `npm run test:rules`
> from backend/.

So `B` = the `backend/functions` jest total **only**; the Firestore
rules-emulator suite is verified but deliberately excluded from
`MIN_BACKEND_TESTS`. This report uses exactly that method: `B = 104` (matches
the lane's own number, since `0b94355` added no new `backend/functions` tests —
only rules-test and rules-file changes).

## Step 3 — iOS build, suite, floor

```
$ xcodebuild test -scheme Tithe -destination "id=AFE2FFD3-BA6D-4533-B7C2-4907B60B0D1E" \
    -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-int \
    -resultBundlePath .../c2.xcresult
Test Suite 'All tests' passed ... Executed 1357 tests, with 4 tests skipped and 0 failures

$ xcrun xcresulttool get test-results summary --path .../c2.xcresult
"totalTestCount" : 1357
"passedTests"    : 1353
"skippedTests"   : 4
"failedTests"    : 0
```

`N2 = 1357`. Task 4's floor was `N = 1349`. Delta = 8, matching
`TitheTests/SharedMomentTests.swift`'s 8 `func test...` methods (verified by
`grep -c "func test"` = 8): `testEncodeDecodeRoundTrip`,
`testEncodedPayloadCarriesExactlyTheCodingKeys`,
`testStructCarriesExactlyTheDocumentedFields`,
`testWritableFieldEnumerationExcludesOnlyTheDocumentID`,
`testDecodeToleratesButDoesNotWidenAnUndocumentedFifthField`,
`testAllowedPathLabelsMatchesTheThreeRedirectPaths`,
`testShareWritePathReferencesOnlyTheEnumeratedFields`,
`testShareWritePathNeverMentionsForbiddenSymbols`. `0b94355` added zero new
iOS test methods (only regex hardening inside an existing test), consistent
with the lane's own accounting.

## Floor diff

```
MIN_IOS_TESTS=1349      -> MIN_IOS_TESTS=1357
MIN_BACKEND_TESTS=99    -> MIN_BACKEND_TESTS=104
```
Committed as `834f8b1 chore(gate): floors iOS -> 1357, backend 99 -> 104
(community rules + SharedMoment port)`, with a dated comment block above the
floor lines citing the method and the `3a52239` precedent.

## Commits on this branch (`b90b2b3..port/community-rules`)

```
6c2f8f4 feat(community): shared-moment model + Firestore rules (K.8/K.9)          [cherry-pick of 9d262d5]
32167d0 fix(community): rules hardening (Task 2 review follow-ups)                [cherry-pick of 0b94355]
834f8b1 chore(gate): floors iOS -> 1357, backend 99 -> 104 (community rules + SharedMoment port)
```
(This report's own commit follows.)

## Self-review

- Spec match: cherry-picked exactly `9d262d5` then `0b94355`, in that order,
  onto `port/community-rules` branched from `ui-ux-audit-polish` @ `b90b2b3` —
  matches plan Task 5 Step 1.
- No hard-gate file was touched (checked by name-grep over the full diff stat).
- No `firebase deploy` was run at any point; the rules suite ran only against
  `firebase emulators:exec --only firestore`.
- `plutil -lint` on `project.pbxproj` returns OK; all four required entries
  present for `SharedMoment.swift`, `SharedMomentTests.swift`, and
  `CommunityFeedService.swift` (the last was already fully registered by
  `9d262d5`'s own pbxproj hunk with no lane-ancestor conflict, so no manual
  4-entry authoring was needed this time — verified anyway per the brief's
  instruction).
- Both totals (`N2 = 1357` iOS, `B = 104` backend) were independently derived
  from tool output (`xcresulttool`, `jest`'s summary line), not carried
  forward from the lane's numbers, though they happen to match the lane's own
  count exactly (expected, since mainline's iOS/backend baselines matched the
  lane's baselines at the point these two commits were authored, and no other
  port has since touched `SharedMomentTests.swift` or `backend/functions`).
- Method for `B` is cited to a specific commit (`3a52239`) rather than
  inferred, per the controller's requirement.

## Concerns

- None blocking. One note for Part 2 / future review: the rules-emulator
  suite (26 tests) is real coverage of `backend/firestore.rules` but is not
  wired into `scripts/ship-check.sh`'s automated gate (matching the lane's own
  choice, not a regression introduced here) — a future task could fold
  `npm run test:rules` into `ship-check.sh` as a non-deploying step if the
  founder wants it gated automatically.
- Rules NOT deployed — founder item. This port only adds the rules file and
  its local emulator coverage to the repo; a real deploy of
  `backend/firestore.rules` to a live Firebase project is a separate,
  founder-approved action this task never took and never attempted.
