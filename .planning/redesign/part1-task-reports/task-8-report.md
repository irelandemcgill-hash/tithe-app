# Task 8 report — C4: merge `ui-ux-audit-polish` into `redesign-2026-09`

**Status: COMPLETE.** Merge `8632f99`, ledger `a0d1b9b`. Floor 1809 → **1865**.
`18 screen(s) not passing.` (81/99) unchanged; **99/99 nodes at 0 differing pixels**.

- Worktree: `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09`
- Merged FROM: `ui-ux-audit-polish` @ `6e591ff` (main checkout — **unmodified**, still `6e591ff`)
- Lane: DerivedData `~/Library/Developer/Xcode/DerivedData/tithe-redesign-polish`;
  simulator `tithe-redesign-p10-sim` `23488B64-3DF9-4381-A8D9-678B29E32A29` (iPhone 16 Pro, iOS 26.2)
- Merge commit parents: `2eb3caf` (redesign) + `6e591ff` (ship). `--no-ff`. Tree clean after both commits.

---

## 1 · Conflicted files — the complete list

`git merge --no-ff ui-ux-audit-polish` produced **two** conflicts, not the four the recon predicted:

```
Auto-merging CLAUDE.md
Auto-merging Tithe.xcodeproj/project.pbxproj
Auto-merging Tithe/TitheApp.swift
CONFLICT (content): Merge conflict in Tithe/TitheApp.swift
Auto-merging scripts/ship-check.sh
CONFLICT (content): Merge conflict in scripts/ship-check.sh
```

| File | Predicted | Actual | Why |
|---|---|---|---|
| `scripts/ship-check.sh` | conflict | **conflict** | both lanes appended history + moved the floors |
| `Tithe/TitheApp.swift` | conflict | **conflict** | redesign extracted the root; mainline edited it in place |
| `Tithe.xcodeproj/project.pbxproj` | conflict | auto-merged | additions landed in disjoint regions |
| `Tithe/Screens/Habits/HabitsView.swift` | conflict | **no conflict** | mainline never touches the file (absent from `git diff 16affa5 ui-ux-audit-polish --name-only`) |
| `.planning/redesign/progress.md` | maybe | no conflict | mainline has no copy of the file |

**No other file conflicted.** No third-party conflict needed the "keep both intents" fallback.

**Money-path check — clean, not BLOCKED.** No money-path file appears in the merge delta:

```
$ git diff HEAD --name-only | grep -E "SessionService|ConsequenceService|ConsequenceRecord|FitnessExitDecisionView|ConsequenceConfirmationView"
NONE - clean
```

Consistent with the brief's expectation that mainline did not change those files. The two money-path
proposals (`.planning/proposals/2026-09-day10-session-service.{md,patch}`,
`2026-09-fitness-single-unit.{md,patch}`) came across as **proposals only** — not applied.

---

## 2 · Resolutions — the exact hunk chosen

### 2.1 `scripts/ship-check.sh` — kept BOTH history blocks

The conflict was structurally asymmetric: HEAD placed its assignments *above* its new history
(lines 1186–1187, history 1188–1529); mainline placed its history *above* its assignments
(history 1531–1554, assignments 1555–1556).

Resolution — both comment histories retained verbatim in lane order, then **one** pair of assignments:

```
[redesign history 1188–1529 — registration round, polish round, phases …]   ← kept
[mainline history 1531–1554 — worthy-habits, community-rules, Day-10 …]     ← kept
# 2026-09-07 C4 MERGE (ui-ux-audit-polish -> redesign-2026-09): …
#   MIN_BACKEND_TESTS takes mainline's 104 (the redesign lane did not touch the
#   backend suite). MIN_IOS_TESTS re-measured from the MERGED tree with
#   `xcrun xcresulttool get test-results summary`: 1865 total (1861 passed,
#   4 skipped, 0 failed). Floor 1809 -> 1865. The arithmetic is exact —
#   1809 + (1377 - 1321) = 1865 …
MIN_IOS_TESTS=1865
MIN_BACKEND_TESTS=104
```

`MIN_IOS_TESTS` was carried as the **placeholder 1809** through Steps 2–3 and set to the measured
1865 only in Step 4, as instructed. Retention verified by grep, not by eye — each lane's marker line
present exactly once: `redesign REGISTRATION ROUND` 1, `worthy-habits non-visual port onto mainline` 1,
`community-rules port onto mainline` 1, `Day-10 engine half (9e47053` 1. Exactly one
`^MIN_IOS_TESTS` and one `^MIN_BACKEND_TESTS` remain. `bash -n scripts/ship-check.sh` OK.

### 2.2 `Tithe/TitheApp.swift` — ours for the gate, mainline's env object inside `gatedRootContent`

The conflict was one branch of the gate chain: HEAD `gatedRootContent` (1 line) vs mainline's 215-line
inline tab shell. Took **ours**, then applied mainline's one live delta to the shell inside
`gatedRootContent`:

```swift
            .environmentObject(communityService)
            .environmentObject(auditService)
            // Attestation-only habits register (C1 port, mainline). Supplied to the
            // tab shell only — the `#if DEBUG` DebugScreenRouter branch above
            // deliberately does NOT receive it, so no router screen may depend on it.
            .environmentObject(habitsService)
```

**Nothing of mainline's was lost.** Mainline's entire `TitheApp.swift` delta versus the merge-base is
exactly three hunks, and all three are in the result — verified by diffing the merge output back
against the redesign HEAD, which shows precisely those three and nothing else:

| Mainline hunk | Landed how |
|---|---|
| `@StateObject private var habitsService: HabitsService` (:31) | auto-merged |
| `HabitsService()` + `configure(modelContext: container.mainContext)` + `_habitsService = StateObject(...)` in `init` (:274–281) | auto-merged |
| `.environmentObject(habitsService)` on the root | **hand-applied** to `gatedRootContent`'s tab shell (:594) |

The `#if DEBUG` `DebugScreenRouter` branch is **untouched** and deliberately does not receive the
environment object, so no router screen may depend on it. Verified live, not assumed: the DEBUG path
launches (`simctl launch … --args -titheScreen homeIdle` → pid 92005) and all 99 router nodes captured.

### 2.3 `Tithe.xcodeproj/project.pbxproj` — auto-merged, then verified by set comparison

Auto-merged, so no `--ours`/`--theirs` was used and nothing was hand-dropped. Because "it built" is
not proof both sides survived, I set-compared the `… in Sources` registrations across all three trees:

```
ours=399  theirs=301  merged=408
in OURS but MISSING from merged:    (none)
in THEIRS but MISSING from merged:  (none)
in merged but in NEITHER parent:    (none)
```

408 = 399 + the 9 files genuinely new from mainline: `HabitsService`, `SchemaV5`, `SharedMoment`,
`HabitsServiceTests`, `SchemaV5Tests`, `HabitsIsolationTests`, `HabitsQuizCopyTests`,
`SharedMomentTests`, `FitnessDebtDayTenTests`. The other mainline-touched files
(`AuditResult`, `FitnessDebt`, `HabitCategory`, `StartingScheduleBuilder`, `OnboardingState`,
`CommunityFeedService`, `AuditResultStoreTests`, `StartingScheduleBuilderTests`) already existed at
the merge-base and were content-merged, so they needed no new registration — confirmed with
`git cat-file -e 16affa5:<path>` for each.

The six files registered more than twice are the intentional multi-target shares, and their counts are
**identical in all three trees** (`AppGroup.swift:6 ManagedSettingsStore+Tithe.swift:6 ShieldCopy.swift:4
Theme.swift:4 TitheDesignSystem.swift:4 TitheSessionAttributes.swift:4`) — so the merge introduced no
duplicate registration, the failure mode that would surface as a duplicate symbol.

**Verification results:**

- `plutil -lint Tithe.xcodeproj/project.pbxproj` → `OK`
- `xcodebuild -list -project Tithe.xcodeproj` → parses; 7 targets (Tithe, ShieldConfigExtension,
  DeviceActivityMonitorExtension, TitheTests, ShieldActionExtension, TitheWidgets, TitheWatch),
  configurations Debug/Release, 7 schemes
- Debug build → `** BUILD SUCCEEDED **`, 0 `error:`, **0 duplicate-symbol errors**

### 2.4 `Tithe/Screens/Habits/HabitsView.swift` — no conflict; redesign patch intact

Mainline does not modify this file, so the redesign's `.faintPreRedesign` call-site patch stands
unchanged (`grep -c faintPreRedesign` → 2, same as pre-merge). No action needed.

---

## 3 · Full suite — N4 and the arithmetic

Foreground, merged tree, lane DerivedData, `-resultBundlePath "$DD/c4.xcresult"`.
`xcodebuild test -scheme Tithe -destination id=23488B64-…` → `** TEST SUCCEEDED **`.

```
$ xcrun xcresulttool get test-results summary --path "$DD/c4.xcresult"
  "totalTestCount" : 1865
  "passedTests"    : 1861
  "skippedTests"   : 4
  "failedTests"    : 0
  "result"         : "Passed"
```

**N4 = 1865.** Arithmetic, exact:

```
1809  redesign floor (2eb3caf)
+ (1377 − 1321) = +56   tests the mainline ports added over their own pre-port base
= 1865                  ✓ measured 1865
```

The predicted and measured totals agree to the unit, which is the double-count check: a test class
present on both sides would have failed the Debug build with a duplicate symbol before the suite ran,
and a lost class would show as a shortfall here. Neither occurred, so **no duplicate-symbol resolution
was needed and none was made.** 0 failed. The 4 skipped are the pre-existing skips carried on both lanes.

Floor set to `MIN_IOS_TESTS=1865`; `MIN_BACKEND_TESTS=104` from mainline.

## 4 · Release build

```
xcodebuild build -scheme Tithe -configuration Release -destination id=23488B64-… -derivedDataPath "$DD"
** BUILD SUCCEEDED **     (0 error:)
```

No `CODE_SIGNING_ALLOWED=NO` was used anywhere.

---

## 5 · Visual proof — 0 change

**The baseline was re-captured, not inherited.** The `build/shots/` on disk was timestamped
20:13–20:15 while the redesign HEAD commits `67ab8d2`/`2eb3caf` landed at 20:22 — i.e. the existing
shots predated the tip by two commits and were *not* a valid pre-merge baseline. I therefore built
Debug at `2eb3caf` and captured all 99 nodes fresh into `build/shots-pre-c4/` before merging. That
baseline reproduces the stated state exactly:

```
pre-merge (2eb3caf):   18 screen(s) not passing.    80 screen(s) require band attribution (FD-11, >1.0%).
```

After the merge, all 99 nodes were re-captured from the merged Debug binary with the mandated recipe —
status-bar override, terminate → `launch --args -titheScreen <node>` → **`sleep 4`** (the 4.0s settle
the registration round established; 1.6s catches `linkConsent` mid-fade) → `simctl io screenshot`.

**Proof A — `compare.mjs --all` is byte-for-byte identical.** Not merely the same tail line: `diff` of
the whole 182-line pre- and post-merge tables returns **no output**. Every node's percentage, every
band-attribution notice, unchanged.

```
post-merge:            18 screen(s) not passing.    80 screen(s) require band attribution (FD-11, >1.0%).
```

The failing 18 are the same set at the same numbers: `amountCause 3.96 · amountFuture 3.93 ·
appSelection 2.85 · charityPicker 7.82 · clarHabits 3.77 · clarHabitsBound 3.76 · clarHabitsUnset 4.34 ·
commitUnlock 3.68 · fitTarget 3.56 · homeActive 6.14 · homeActiveBound 5.73 · homeEmpty 4.35 ·
homeUnreadable 3.88 · linkChoose 2.84 · linkConsent 2.69 · obOutstanding 5.28 · sessionSetup 3.62 ·
sessionSetupDark 3.62`. Pass count **81/99**, unchanged.

**Proof B — per-node pixel diff against `shots-pre-c4`, pixelmatch `threshold: 0`:**

```
compared: 99
0-px identical: 99
moved: 0
```

**All 99 nodes at 0 differing pixels.** No node moved, so there was no defect to diagnose — no band
histogram or crop was required.

**The null result is a measurement, not a no-op.** A 0-px result from an untested harness proves
nothing, so I sensitivity-checked it: copied the post-merge set, XOR-flipped exactly one byte of one
pixel at the centre of `homeIdle.png`, and re-ran. The harness reported `0-px identical: 98 / moved: 1
/ MOVED homeIdle 1 px` — it detects a single-pixel change, so 99/99 at zero is real. (An earlier
attempt to sensitivity-check against the stale 20:15 capture was inconclusive — that set is *also*
0-px identical, which independently shows `67ab8d2`'s explicit-screen-inputs refactor was itself
visually inert. The synthetic check replaced it.) Scratch artifacts removed afterward.

---

## 6 · What the redesign branch now has

Every engine the Part 2 wiring needs, verified present in code:

| Symbol | File |
|---|---|
| `HabitsService` | `Tithe/Services/HabitsService.swift` |
| `SchemaV5` (**inert**) | `Tithe/Models/SchemaV5.swift` |
| `SharedMoment` | `Tithe/Models/SharedMoment.swift` |
| `CommunityFeedService` | `Tithe/Services/CommunityFeedService.swift` |
| `FitnessStandingKind.alert` | `Tithe/Screens/Home/HomeStateResolver.swift:29` |
| `FitnessDebt` Day-10 half | `Tithe/Models/FitnessDebt.swift` |
| `AuditResult` | `Tithe/Models/AuditResult.swift` |
| `OnboardingState` / `StartingScheduleBuilder` | `Tithe/OnboardingState.swift`, `Tithe/Services/StartingScheduleBuilder.swift` |

Schema inertness re-verified on the merged tree: `HabitsService.swift:93` `private let
isBindingSchemaLive = false`, with both binding accessors guarded (`guard isBindingSchemaLive else …`
at :100 and :110). `SchemaV5` is declared in `TitheMigrationPlan` as a lightweight stage but nothing
enables it. **The schema was not enabled and no rules were deployed.**

## 7 · Commits

| Hash | Message |
|---|---|
| `8632f99` | `merge: ui-ux-audit-polish (habits engine, community rules, Day-10 engine half, onboarding models) into redesign-2026-09; floor -> 1865` |
| `a0d1b9b` | `docs(redesign): ledger — C4 merge landed; Part 2 wiring plans next` |

Both carry the `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>` trailer. `git status --short`
→ 0 after each. The ledger paragraph in `.planning/redesign/progress.md` records the merge hash, N4,
each conflict resolution on its own line, and the unchanged 81/99.

---

## 8 · Self-review

**Brief coverage.** Step 1 merge ✓. Step 2 all four named files addressed — two resolved, two
verified as non-conflicts with evidence rather than assumed ✓; `plutil`, `xcodebuild -list`, Debug
build all run ✓. Step 3 full suite in the foreground via `xcresulttool` ✓, Release ✓, all 99 nodes
re-captured at 4.0s settle ✓, `--all` unchanged ✓, per-node 0-px ✓. Step 4 floor set from the measured
N4 ✓, merge committed with the specified message ✓, dated ledger paragraph + its commit ✓.

**Corrections honoured.** Floors 1809 / `MIN_BACKEND_TESTS=104` / `18 screen(s) not passing.` used
throughout, not the brief's superseded 1793 / 22.

**Rules honoured.** Foreground builds and tests only, each with an explicit timeout. No
`-only-testing:` was used, so the zero-tests-from-a-typo failure mode never applied — and the count
was read from the result bundle regardless. No `CODE_SIGNING_ALLOWED=NO`. **No restricted git op:**
no `reset --hard`, no `checkout --` of a tracked file, no `--ours`/`--theirs` (the pbxproj auto-merged,
so the one narrow allowance was not needed), no `stash drop`, no `clean`, no `push`, no `merge --abort`.
No subagents. The main checkout was read from only — `ui-ux-audit-polish` is still `6e591ff`.

**Where I went beyond the brief, and why.** (a) Re-captured the pre-merge baseline instead of copying
the on-disk `build/shots/`, because those shots predated HEAD by two commits and would have made the
0-px claim a comparison against the wrong tree. (b) Sensitivity-checked the 0-px harness, because an
unexercised comparator returning zero is indistinguishable from a broken one. (c) Set-compared the
pbxproj registrations across all three trees rather than trusting the clean auto-merge plus a green
build, since a silently dropped registration compiles fine and only shows up as a missing test.

**One harness bug, caught and fixed.** My first capture script derived its node list from the output
directory, which I had just emptied — it reported `CAPTURED: 0` rather than silently writing a short
set. Repointed at `shots-pre-c4`; the re-run captured 99/99. Worth noting because a version of that
bug that failed *quietly* would have produced a partial comparison that still printed a pass.

## 9 · Concerns

1. **`MIN_BACKEND_TESTS` moved to 104 but the backend suite was not run here.** The value is taken from
   mainline on the strength of its own reviewed measurement; this task ran only the iOS suite. The
   first `ship-check.sh` run on this branch will be the first time 104 is actually exercised. Low risk
   (mainline verified it), but it is an unverified-here number by construction — flagged rather than
   asserted.
2. **`ship-check.sh` is now 1679 lines**, most of it accreted floor history, and the assignments sit in
   the middle of a ~470-line comment block. It parses and the floors are unique, but the next lane to
   touch it will hit the same awkward conflict shape. Worth folding the history into a sibling document
   at some point; out of scope here, and I did not restructure it, since inventing a new layout during
   a merge is how a history block gets quietly dropped.
3. **`SchemaV5` is declared as a migration stage while inert.** Correct per C1 and unchanged by me, but
   the merge is the first time the inert schema and the redesign's screens share a tree — Part 2 should
   confirm no redesign surface reaches a binding accessor expecting a live store.
4. **The 18 failing screens are pre-existing and untouched by this merge.** They remain the Part 2
   visual backlog; nothing in C4 improved or worsened them, which is exactly the intended outcome for a
   non-visual port merge.
5. **Visual proof covers the DEBUG router's 99 nodes, not the shipping gate chain.** The
   `.environmentObject(habitsService)` I hand-applied lands on the tab shell, which the router path
   never renders — so no screenshot in this task exercises it. It is covered by the Debug and Release
   builds and by the merged suite, but its first *runtime* exercise will be Part 2's wiring. Called out
   because "99/99 at 0 px" should not be read as having visually verified the hunk I wrote by hand.
