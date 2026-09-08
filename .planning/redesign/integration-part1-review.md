# Part 1 whole-branch review — redesign integration (approach C, mainline-first)

**Date:** 2026-09-07
**Reviewer:** final whole-branch gate (read-only; no edits, no subagents, no push)
**Ranges reviewed:** mainline `d518134..6e591ff` (ship branch `ui-ux-audit-polish`);
redesign `467ebd3..2eb3caf` plus merge `8632f99` and ledger `a0d1b9b`
(branch `redesign-2026-09`, worktree tip `a0d1b9b`).
**Plan:** `.planning/plans/2026-09-07-redesign-integration-part1.md`
**Spec:** `.planning/redesign/2026-09-07-integration-design.md`
**Ledger:** `.superpowers/sdd/2026-09-07-redesign-integration-part1/progress.md`

---

## Verdict

**WARN** — 0 CRITICAL, **2 HIGH**, 5 MEDIUM, 7 LOW.

Per the repo code-review standard (`~/.claude/rules/ecc/common/code-review.md`,
"Approve: no CRITICAL or HIGH issues"), two HIGH findings put this at WARN, not
APPROVE. Neither HIGH is a product defect on the tree as it stands today —
both are **tripwires that do not cover the ground they claim to cover** after
the merge changed the tree underneath them. Nothing here is a reason to unwind
a port. Both are cheap to fix and both belong in one fix dispatch before Part 2
starts writing.

Every hard gate holds. Every floor equals its measured total. The merge
arithmetic is exact. Release builds.

---

## 1. Hard gates — ALL HOLD

### Money-path files never modified (verified-in-code, both ranges)

`git diff --name-only` on each range, filtered against the gated list:

| Range | Gated-file hits |
|---|---|
| `d518134..6e591ff` (43 files changed) | **none** |
| `467ebd3..2eb3caf` (19 files changed) | **none** |

No `SessionService.swift`, `ConsequenceService.swift`, `ConsequenceRecord.swift`,
`FitnessExitDecisionView.swift`, `ConsequenceConfirmationView.swift`, and no
Dwolla / Plaid / StoreKit / settlement file appears in either range. The merge
`8632f99` introduces no gated file either (its `--stat` is the union of the two
clean ranges).

The two commits that *wanted* to touch gated files were split correctly:

- `84cd7b1` (Day-10 engine half) held back `SessionService.swift`,
  `FitnessExitDecisionView.swift`, `SessionServiceTests.swift` into
  `.planning/proposals/2026-09-day10-session-service.patch`.
- Task 7 never applied `739344a` at all because it edits
  `Tithe/Models/ConsequenceRecord.swift`; staged whole as
  `.planning/proposals/2026-09-fitness-single-unit.patch`.

**verified-in-code.**

### `CopyBank.WitnessConsent` untouched (measured)

`CopyBank.swift` is modified in the mainline range, but by exactly **one hunk**
at `@@ -487,6 +487,26 @@` — the `carriedDaysLabel(_:)` Day-10 grammar helper.
The `WitnessConsent` enum block hashes identically at both ends:

```
d518134  91e8de4d437bf6d4594909a49af339fe
6e591ff  91e8de4d437bf6d4594909a49af339fe
```

The pledge doc-comment line moves only by the 20-line insertion above it
(`:1820` → `:1840`), byte-identical. **measured.**

### `isBindingSchemaLive` false on both tips (verified-in-code)

- mainline `6e591ff`: `Tithe/Services/HabitsService.swift:93` — `private let isBindingSchemaLive = false`
- redesign `a0d1b9b`: same file:line, same value.

Both accessors guard on it (`:100`, `:110`), and `HabitsServiceTests` pins the
no-op in both directions (`:141`, `:157`).

### No deploy in any touched script path (verified-in-code)

`scripts/ship-check.sh` at the merged tip contains **no** `firebase deploy` and
**no** `git push` — the only `firebase deploy` string in it is inside a history
comment at `:1546` explicitly recording that no deploy was run. Every other
`firebase deploy` occurrence in the repo is in `backend/functions/DEPLOYED.md` /
`PAYMENTS-NOTES.md` / `PRODUCTION-CUTOVER.md`, all documentation.

`backend/firestore.rules:227` now carries the `sharedMoments/{momentId}` block.
`DEPLOYED.md`'s most recent entry does **not** mention `sharedMoments` — the
rules are landed and **never deployed**, exactly as required. (Carried forward
as MEDIUM-4 below: production rules now diverge from the branch.)

### No push (measured)

- `origin/ui-ux-audit-polish` = `2ca3850`; local `ui-ux-audit-polish` = `6e591ff`,
  **50 commits ahead**. `git merge-base --is-ancestor 6e591ff origin/ui-ux-audit-polish`
  → false.
- The three port branches (`port/habits-engine`, `port/community-rules`,
  `port/day10-engine`) exist **locally only**; `git for-each-ref refs/remotes`
  lists no ref for any of them.
- `redesign-2026-09` has **no remote ref at all**.
- The remote reflog's newest entry is `2ca3850` — no push during this program.

### Commit trailers (verified-in-code)

Every commit **authored new** in the mainline range carries
`Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`: `97574d4`,
`7f3ee96`, `5a0e81e`, `b90b2b3`, `834f8b1`, `e3901b5`, `84cd7b1`, `6a37ed4`,
`6f9c147`, `6e591ff`. The merge `8632f99` and the redesign commits `67ab8d2`,
`2eb3caf`, `a0d1b9b` carry it too. Four commits do not — `c5ad04d`, `920316f`,
`32167d0` (no trailer) and `6c2f8f4` (`Claude Fable 5`, not `5.1`) — and all
four are **cherry-picks with inherited upstream messages** (ledger lines 23,
52 map them to lane commits `9d262d5` / `0b94355`). The constraint is
satisfied for authored commits. Recorded as LOW-7.

---

## 2. Cross-task consistency

### Floors equal measured totals — every one (measured)

Read directly out of the retained result bundles with
`xcrun xcresulttool get test-results summary`:

| Bundle | total | passed | skipped | failed | Floor commit | `MIN_IOS_TESTS` |
|---|---|---|---|---|---|---|
| `tithe-int/c1a.xcresult` | 1341 | 1337 | 4 | 0 | (intermediate, T2) | — |
| `tithe-int/c1-final.xcresult` | **1349** | 1345 | 4 | 0 | `5a0e81e` | 1321 → **1349** ✓ |
| `tithe-int/t3-full-2.xcresult` | 1349 | 1345 | 4 | 0 | (T3 corroboration) | ✓ |
| `tithe-int/c2.xcresult` | **1357** | 1353 | 4 | 0 | `834f8b1` | 1349 → **1357** ✓ |
| `tithe-int/c3a.xcresult` | 1363 | 1359 | 4 | 0 | (T6 intermediate) | — |
| `tithe-int/c3.xcresult` | **1377** | 1373 | 4 | 0 | `6f9c147` | 1357 → **1377** ✓ |
| `tithe-redesign-polish/c0-final.xcresult` | **1809** | 1805 | 4 | 0 | `2eb3caf` | 1807 → **1809** ✓ |
| `tithe-redesign-polish/c4.xcresult` | **1865** | 1861 | 4 | 0 | `8632f99` | 1809 → **1865** ✓ |

All eight bundles report `result: Passed`, 0 failures, 4 skipped. Every
`chore(gate):` number equals the *total* (skips included) of the bundle for its
own tip — the gate at `scripts/ship-check.sh:1633` compares
`ios_count -ge MIN_IOS_TESTS`, so total-vs-total is the correct semantics and
the ship-check report's phrase "1377 executed / 4 skipped" is loose wording
around the same 1377, not a second number.

**Merge arithmetic:** 1809 + (1377 − 1321) = 1809 + 56 = **1865**. Exact.
No slack, no double-count.

**Duplicate test classes:** `grep -rhoE "^(final )?class [A-Za-z0-9_]+Tests" TitheTests/ | sort | uniq -d`
on the merged tree returns **empty** across 163 test classes. Nothing was
double-registered by the merge and nothing was lost. **measured.**

### Task 2 interfaces exist on the merged tree — with one seam mismatch

| Plan-named interface | Merged tree | Status |
|---|---|---|
| `HabitsService.configure(modelContext:)` | `Tithe/Services/HabitsService.swift:36`, called `Tithe/TitheApp.swift:279` | ✓ present, wired |
| `HabitRecord` | `Tithe/Services/HabitsService.swift:9` (struct, not a SwiftData model) | ✓ present |
| `HabitCompletionRecord` | `Tithe/Services/HabitsService.swift:21` | ✓ present |
| `SchemaV5.habitsBound` | `Tithe/Models/SchemaV5.swift:115` (default `false`, `:138`) | ✓ present, inert |
| `.environmentObject(habitsService)` | `Tithe/TitheApp.swift:597` | ✓ present — **but tab shell only** |

`RedesignHomeContent` (`Tithe/Screens/Redesign/RedesignHomeContent.swift`, 11
`let String` fields) and `RedesignHomeState`
(`Tithe/Screens/Redesign/RedesignHomeState.swift:30`) both exist and are the
shape Part 2 needs. `RedesignHomeContent.boundHabitsCountLabel` is the field
that will carry habits data.

**The mismatch (MEDIUM-2):** `Tithe/TitheApp.swift:594-597` says in its own
comment, "Supplied to the tab shell only — the `#if DEBUG` DebugScreenRouter
branch above deliberately does NOT receive it, so no router screen may depend
on it." But the redesign is reachable *only* through that router branch
(`Tithe/TitheApp.swift:734`, `DebugScreenRouter(node: node)`, inside `#if DEBUG`
at `:714`), and `RedesignHomeContent.boundHabitsCountLabel` is precisely a
habits value. Part 2's first Home-wiring plan therefore cannot build a real
`RedesignHomeContent` from inside the router as currently fenced. It must
choose: supply `habitsService` to the router branch (and delete that comment),
or construct `RedesignHomeContent` above the router. This is a genuine
cross-task seam neither per-task gate could see — Task 2 wrote the
`environmentObject`, Task 1 wrote the router, and only the merged tree makes
them contradict. **verified-in-code.**

---

## 3. What the adaptations changed

### The allowlist narrowing is correct today

`sanctionedHabitsServiceAccessors` was narrowed from
`{activeHabits, makeCustomRecord, createCustomHabit}` to `{activeHabits}`
(`TitheTests/HabitsIsolationTests.swift:159-165`) with a dated 12-line
justification and an explicit re-widen instruction.

Enumerated on the **merged** tree, the non-private members of `HabitsService.swift` are:

| Symbol | Line | Touches custom text? | On allowlist? |
|---|---|---|---|
| `configure(modelContext:)` | :36 | no | n/a |
| `activeHabits() -> [HabitRecord]` | :41 | **yes** (return type) | **yes** ✓ |
| `unmarkedTodayCount() -> Int` | :54 | no | n/a |
| `isCompletedToday(_:) -> Bool` | :58 | no | n/a |
| `isBound() -> Bool` | :99 | no | n/a |
| `setBound(_:)` | :109 | no | n/a |

No `makeCustomRecord`, no `createCustomHabit`, no other non-private accessor.
The merge brought the redesign's Habits *screens* but no new `HabitsService`
accessor, so `test_habitsServiceNonPrivateAccessorsMatchTheSanctionedAllowlist`
(`:194-207`) is exact — it asserts set equality, so a *narrowing* would fail it
too. The allowlist still guards the custom-text boundary at the service.
**verified-in-code.**

### The sweep's discovery filters do NOT cover the redesign — HIGH-2

`discoverScanTargets` (`TitheTests/HabitsIsolationTests.swift:448-479`) walks
exactly four predicates:

1. any `.swift` under `Tithe/Screens/Community/`
2. any `Tithe/Services/Community*.swift`
3. any file named `*Telemetry*` or `*Analytics*` under `Tithe/`
4. any file named `*Export*` under `Tithe/`
5. plus the two extension targets `ShieldConfigExtension/`, `TitheWatch/`

`Tithe/Screens/Redesign/` and `Tithe/Components/Redesign/` match **none** of
them. And the merged tree now holds, inside those unswept directories:

- **`Tithe/Screens/Redesign/CommunityScreen.swift`** — a Community surface with
  a member-authored display field (`let member: String?` at `:232`,
  `static func displayName(_ member: String?)` at `:258`, rendered at `:139`).
  Zero `.name` references today, so **there is no leak** — but the tripwire
  cannot see this file at all.
- **`Tithe/Screens/Redesign/HabitsScreens.swift`** — renders habit names
  (`Text(row.name)` at `:251`, `TitheMicroLabel(group.name, …)` at `:870`) and
  carries the entire `habCustom` custom-habit authoring node (`:917-970`,
  `Copy.customPlaceholder` at `:1036`).

**Failure scenario:** a Part 2 wiring commit pipes a real `HabitRecord.name`
from `HabitsScreens` into `CommunityScreen`'s `item.line` or `member` field;
the isolation sweep stays green because it never opens either file, and
custom-habit text reaches a Community surface — the exact invariant spec §3
exists to hold. **verified-in-code** (gap confirmed by reading both the
predicates and the files); no leak present today.

The Task 4 review recorded this as a *pre-existing* coverage gap. It is no
longer pre-existing in effect: the merge is what put a second Community surface
and a custom-habit authoring screen outside the swept set.

---

## 4. The two proposals

### `2026-09-day10-session-service` — honest, applies, caveat stated ✓

- **Honesty:** states `Status: proposal only — NOT applied to any branch`;
  names the three held-back files with line counts; describes the behavior
  change precisely (`removeObject(forKey:activeFitnessDebt)` replaced by a
  `TitheLog.session.info` no-op, so a debt survives indefinitely past Day 2)
  and cites `FitnessDebt.swift:5`, `:8`, `:26-28` and `AppGroup.swift:311`.
- **Why money-path:** argued explicitly and correctly — it changes *when and
  how a consequence obligation is discharged*, i.e. consequence-execution
  lifecycle, even though no dollar moves and `ConsequenceRecord` is untouched.
- **Day-2 auto-delete caveat: STATED**, in the §"What ships without this hunk"
  paragraph: "a debt still gets silently removed from `AppGroup.defaults` two
  days after `endDate`, before Day 10, which would make the `.alert` state
  effectively unreachable in practice … until this hunk … is applied."
- **`git apply --check` on mainline `6e591ff`: CLEAN.** **measured.**

### `2026-09-fitness-single-unit` — honest, but the apply command does not apply

- **Honesty:** good. `Status: NOT APPLIED`; names
  `Tithe/Models/ConsequenceRecord.swift` (+9 lines) as the gated file; explains
  the migration is goal-config-scoped but declines to hand-pick it anyway
  ("still edits the file the hard gate names"); frames the founder's two options
  for Part 2's Branches wiring; adds a "re-verify before applying" instruction.
- **`git apply --check` on mainline `6e591ff`: FAILS.** Three errors,
  **measured**:
  ```
  error: patch failed: Tithe.xcodeproj/project.pbxproj:10
  error: patch failed: Tithe/Utilities/CopyBank.swift:2569
  error: TitheTests/OnboardingRedesignCopyTests.swift: No such file or directory
  ```
  The third is structural: the patch depends on a test file that does not exist
  on mainline at all. The document leads with
  `git apply .planning/proposals/2026-09-fitness-single-unit.patch` as the
  primary instruction and offers `git cherry-pick 739344a` only as an
  "alternatively". The primary instruction is not executable.
  `739344ac9699b844f8894dcb9094670945ef79c0` **is** still reachable
  (`git branch --contains` → `onboarding-redesign`), so the fallback works.
  Recorded as MEDIUM-1: the document needs one dated line saying the patch does
  not apply as a patch and the cherry-pick is the real path.

Task 7's review noted "the two proposals should be reviewed TOGETHER by the
founder." Concur — they interact: the Day-10 hunk makes a Fitness debt
survive indefinitely, and the fitness single-unit model changes what a Fitness
obligation is denominated in. Approving one without the other leaves the
Fitness rail half-migrated.

---

## 5. Release boundary — clean, but the pin is blind (HIGH-1)

### Static scan

`grep -rn "ScreenFixtures" Tithe --include='*.swift' | grep -v "^Tithe/Debug/"`
→ **91 hits**, every one of which is either (a) inside a `#Preview` block that
is itself inside a `#if DEBUG … #endif` fence, or (b) inside a `//` comment.
The 11 files carrying live (non-comment) references are exactly the 11 files
`67ab8d2` added a `#if DEBUG` fence to:

`AmountFutureScreen`, `CommitFlowSessionScreens`, `ConsequenceScreens`,
`FitTargetScreen`, `HomeCommitFlowScreens`, `HomeScreen`, `ObPendingScreen`,
`ObligationScreens`, `SessionExitScreens`, `SessionSetupScreen`,
`ShieldPhaseScreens`. Exact match. **verified-in-code.**

### Release build — GREEN (measured)

Run in the foreground on the redesign tip `a0d1b9b`, clean tree:

```
xcodebuild build -scheme Tithe -configuration Release \
  -destination "id=23488B64-3DF9-4381-A8D9-678B29E32A29" \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-polish
→ ** BUILD SUCCEEDED **
```

The fencing is complete for the tree as it stands. **measured.**

### HIGH-1 — the pin exempts the exact breach class it exists to catch

`TitheTests/ReleaseFixtureBoundaryPinTests.swift:41-58`:

```swift
if line.hasPrefix("#if DEBUG") { debugDepth += 1 }
if line.hasPrefix("#endif") && debugDepth > 0 { debugDepth -= 1 }
if line.hasPrefix("#Preview") { inPreview = true; previewBraceDepth = 0 }
if inPreview {
    previewBraceDepth += line.filter { $0 == "{" }.count
    previewBraceDepth -= line.filter { $0 == "}" }.count
    if previewBraceDepth <= 0 && line.contains("}") { inPreview = false }
    continue                    // <-- exits BEFORE the debugDepth check
}
if debugDepth > 0 { continue }
```

The `inPreview` branch `continue`s **before** `debugDepth` is consulted, so a
`ScreenFixtures.` reference inside a `#Preview` block is exempt **whether or
not** that preview is fenced. The file's own doc comment states the exemption
deliberately: "not inside a `#Preview` block, a `#if DEBUG` region, or a
comment."

That exemption encodes the assumption Task 1 **disproved**. The ledger records
it at line 66: "the brief's 'previews compile only in DEBUG' was FALSE, Release
failed with ~20 errors until wrapped." Previews *do* compile in Release. The
pin was written under the false premise and was never corrected after the
discovery, in the same commit that made the discovery.

Concretely: 51 files under the two redesign directories carry `#Preview` blocks;
**40 of them have no `#if DEBUG` anywhere in the file**. Adding one
`ScreenFixtures.foo` reference to any of those 40 previews keeps
`test_noScreenFixturesReferencesOutsideDebug` green and breaks the Release
build. Its own doc comment names the standard it fails: "A pin that stays green
while Release fails to compile is not a pin."

**Failure scenario:** Part 2 adds `#Preview("habCustom") { HabitsScreens(… ScreenFixtures.habitsFixture) }`
to `HabitsScreens.swift` (unfenced); the pin passes, the fast test loop is
green, and Release breaks — caught only by the ~40-minute `ship-check.sh` run,
or by App Store archive.

Mitigation today: `scripts/ship-check.sh` does run a Release build, so the
boundary is still gated end-to-end. That is why this is HIGH and not CRITICAL.
Fix is one line: move the `if debugDepth > 0 { continue }` check **above** the
`inPreview` block, then extend `test_sweepDetectsAPlantedOffender` with an
unfenced-preview case.

### MEDIUM-3 — the house-style ruling does not match the tree

Ledger line 68 rules: "house style — `#Preview` blocks in redesign screen files
are fenced `#if DEBUG … #endif`". On the tree, **11 of 51** such files are
fenced — precisely the ones that had to be, to make Release compile. The ruling
as written describes a convention the tree does not hold, so a future engineer
reading it will either believe unfenced previews are a violation (they are the
majority) or believe fencing is automatic (it is not). Restate it as the
narrower true rule — *a `#Preview` that references `ScreenFixtures` (or anything
else `#if DEBUG`) must be fenced* — which is also exactly what the HIGH-1 pin
fix will then enforce.

---

## 6. Triage — every deferred minor, ruling and plan defect

Legend: **FIX-NOW** = before Part 2 starts · **PART-2** = fix during Part 2's
own work · **ACCEPT** = no action, recorded.

### From the SDD ledger

| # | Item | Ledger line | Disposition | Why |
|---|---|---|---|---|
| 1 | T2 Important — `git checkout -- Package.resolved` on an unedited tracked file | 25, 26 | **ACCEPT** | Reviewer verified the blob identical at `d518134` / `2aa42d6` / tip. Nothing was discarded. Already converted to a standing process rule ("any restricted git op = STOP and report BLOCKED"). Process slip, closed. |
| 2 | T2 Minor — `−3` drift root-caused (HabitsDesignTokenTests correctly excluded) | 25 | **ACCEPT** | Root-caused; floors measured independently and agree. |
| 3 | T2 Minor — `setBound`'s detached Firestore `Task` | 25 | **PART-2** | Real, but unreachable while `isBindingSchemaLive == false` (`HabitsService.swift:110` returns before it). Belongs to the schema-enable plan, which is the only thing that makes it live. |
| 4 | Plan defect — `git merge-tree` 3-positional form fails on git 2.50.1; dry runs are advisory | 24, 27 | **ACCEPT** | Ruled; never gated anything. Carry the corrected `--merge-base=` form into Part 2 briefs. |
| 5 | T3 ruling — sweep taken as a file, not cherry-picked; allowlist narrowed to `{activeHabits}` | 32, 34 | **PART-2** (re-widen) | Correct today (§3). The re-widen trigger — "the same commit that ports the Task 8 custom-habit authoring screen" — has *partly already fired*: the redesign's `habCustom` node is on the merged tree at `HabitsScreens.swift:917`. It is static/fixture-only, so no `HabitsService` function is needed yet. Re-widen with `makeCustomRecord` / `createCustomHabit` in the commit that gives that screen a service call, not before. |
| 6 | T3 ruling — 8 quiz-copy tests deferred | 35, 37 | **PART-2** | Bookkeeping is exemplary: `HabitsQuizCopyTests.swift:25-64` names all eight verbatim with the mainline `file:line` that makes each fail, and self-corrects an earlier miscount. This is the model the other deferral should follow. |
| 7 | Plan defect — cherry-pick sets not self-contained; a ruling carried a transitively-trusted count (9 vs 11) | 38 | **ACCEPT** | Rule already adopted: re-verify counts by inspection before writing them into a ruling. Correctly applied thereafter. |
| 8 | T4 Important — sweep-coverage gap (`discoverScanTargets` walks a named allowlist) | 42, 44 | **FIX-NOW** → **HIGH-2** | Escalated. It was a latent gap at Task 4; the merge made it a live blind spot over a second Community surface. §3. |
| 9 | T4 Minor — history-comment wrap style | 42 | **ACCEPT** | Cosmetic. |
| 10 | T5 Minor — trailer arithmetic on cherry-picks | 53 | **ACCEPT** → LOW-7 | Verified: every authored commit carries `5.1`; the four exceptions are cherry-picks with inherited messages. |
| 11 | T5 plan item — rules-emulator suite (26/26) not in the ship-check gate | 53 | **PART-2** | The lane's own choice, inherited. Worth adding when Community wiring lands, since that is when a rules regression becomes reachable. Not blocking: the rules are undeployed. |
| 12 | T6 Minor — `isPresentingDebtSettle` set but unconsumed | 58 | **PART-2** | Documented as intentional; the destination is owned by lane Task 4. Genuine dead state until Part 2 wires it. |
| 13 | T6 caveat — `.alert` unreachable end-to-end until the SessionService proposal is approved | 57, 58 | **ACCEPT** (founder-gated) | Verified correct and stated in the proposal. Blocks on a founder ruling, not on engineering. |
| 14 | T7 Minor — dead additions until views port; asymmetric coverage | 62 | **LOW** → LOW-3 | `AuditResultStoreTests.swift:246-253` does carry a removal note (I checked; the commit message's claim is true). It just doesn't name the eight methods verbatim the way the quiz file does. One-paragraph upgrade. |
| 15 | Plan defect — T7 Step 2 restore list missed `AuditFlowView.swift` + `TitheDesignSystem.swift` (auto-merged silently) | 61 | **ACCEPT** | Caught by the implementer's diff-vs-base sweep, which is the control that is supposed to catch it. Keep that sweep mandatory in Part 2 briefs. |
| 16 | T1 ruling (a) — `RedesignHomeContent` as the Part 2 Home mapping seam | 49 | **ACCEPT** (good call) | The right shape. See MEDIUM-2 for the one thing it still needs. |
| 17 | T1 Minor — `HomeScreen.swift` 843 lines (>800) | 66, 67 | **ACCEPT** | Measured on the merged tree: it is **not** an outlier. `HabitsScreens.swift` 1272, `HabitsContentBlocks.swift` 949, `HomeScreen.swift` 843, `ClarityScreen.swift` 826. Splitting Home alone would make the codebase *less* consistent. If the 800-line rule is to bind here it should be a deliberate redesign-wide pass, not a Task-1 follow-up. Pre-existing was 823; Task 1 added 20. |
| 18 | T1 Minor — `homeContent(for:)` ignores its `state` parameter | 66, 67 | **PART-2** (hard requirement) | `Tithe/Debug/ScreenFixtures.swift:229-243` returns the same table for every state, and its doc comment says so honestly. It is correct *today* (no fixture varies by state, so the captured pixel is unchanged) and it is the seam. Part 2's Home plan must make it vary, and must add a test that two different states produce two different `RedesignHomeContent` values — otherwise the seam silently stays a constant. |
| 19 | T1 ruling — `#if DEBUG` preview fencing as house style | 68 | **FIX-NOW** → MEDIUM-3 | The ruling as written is not what the tree does (11/51). §5. |
| 20 | Plan defects (T1) — 45→58 sites; "`#Preview` compiles only in DEBUG" false; pins must be token matches | 67 | **FIX-NOW** (the third one) | The token-match lesson was applied to the *default* form but **not** to the preview exemption — which is HIGH-1. This is the single highest-value item in the whole triage. |
| 21 | T8 Important — `habViewLight.png` ±1 RGB AA jitter, rows 67-68, 733 bytes; 98/99 byte-identical | 72, 73 | **ACCEPT** | Ruling stands: reporting precision, not a regression. The comparator table reproduced "18 not passing" exactly. Adopt the corrected standard — future 0-px claims state the byte-identical count per node. |
| 22 | T8 ruling — pre/post capture sets retained | 74 | **ACCEPT** (LOW-6) | Retained, but at `scratchpad/design-drop-2026-09-02b/build/shots-pre-c4`, not the bare `build/shots-pre-c4/` the ruling names. Path-only correction. |
| 23 | T8 note — `MIN_BACKEND_TESTS=104` not re-run on the merged tree | 71 | **ACCEPT** | The redesign lane touched no backend file (confirmed: the redesign range's 19 files are all iOS + `ship-check.sh`), and mainline measured 104/104 at `6e591ff`. Carrying the number is sound. |
| 24 | T8 note — `ship-check.sh` 1682 lines, conflict-prone | 71 | **PART-2** | Confirmed 1682 lines, of which ~1550 are an append-only floor-history comment ledger — and it produced one of the merge's two real conflicts. The fix is mechanical (move history to a sibling `ship-check-history.md`, keep ~130 lines of live script). Do it before Part 2's first floor bump, which is when it will conflict again. |
| 25 | T8 note — `environmentObject` hunk on the tab shell not exercised by the DEBUG router | 71 | **FIX-NOW** → MEDIUM-2 | Escalated: it is not merely "not exercised", it is *deliberately withheld* from the only path that reaches the redesign. §2. |

### Additional items this review found

| # | Item | Disposition |
|---|---|---|
| 26 | Fitness proposal's `git apply` command fails on its target tip | **FIX-NOW** (MEDIUM-1) — one dated line in the `.md` |
| 27 | `sharedMoments` rules landed, production diverged | **PART-2** (MEDIUM-4) — carry explicitly |

---

## 7. Findings, ranked

### CRITICAL — none

### HIGH

**HIGH-1 — The Release-boundary pin exempts unfenced `#Preview` blocks, the
exact breach class Task 1 discovered.**
`TitheTests/ReleaseFixtureBoundaryPinTests.swift:47-52` — the `inPreview`
branch `continue`s before `debugDepth` is checked, so a `ScreenFixtures.`
reference in any of the 40 unfenced-preview redesign files passes the pin.
*Failure scenario:* Part 2 adds a fixture-using `#Preview` to
`HabitsScreens.swift`; pin green, Release build broken, caught only by the
~40-min ship-check or by archive. *verified-in-code* (pin logic + 40/51 file
census); *measured* (Release green today).

**HIGH-2 — The isolation sweep does not walk the redesign directories the merge
brought in, one of which is a Community surface.**
`TitheTests/HabitsIsolationTests.swift:448-479` globs only
`Tithe/Screens/Community/`, `Services/Community*`, `*Telemetry*`/`*Analytics*`/
`*Export*` and the two extension targets. `Tithe/Screens/Redesign/CommunityScreen.swift`
(member display field at `:232`/`:258`) and `Tithe/Screens/Redesign/HabitsScreens.swift`
(habit names at `:251`/`:870`, `habCustom` node at `:917`) are both outside it.
*Failure scenario:* Part 2 pipes a real `HabitRecord.name` into the redesign
Community feed; the sweep never opens the file, and custom-habit text reaches a
Community surface. *verified-in-code*; no leak present today (zero `.name` in
the redesign CommunityScreen).

### MEDIUM

**MEDIUM-1 — The fitness single-unit proposal's primary apply command does not
apply.** `.planning/proposals/2026-09-fitness-single-unit.md` §"Apply command".
`git apply --check` on `6e591ff` fails three ways, including
`TitheTests/OnboardingRedesignCopyTests.swift: No such file or directory`.
*Failure scenario:* the founder approves it, runs the documented command, gets
three errors, and has to reconstruct the cherry-pick path under time pressure.
`739344a` is still reachable via `onboarding-redesign`, so the fallback works.
*measured.*

**MEDIUM-2 — `habitsService` is withheld from the only path that reaches the
redesign.** `Tithe/TitheApp.swift:594-597` vs `:714`/`:734`. Part 2's Home
mapping cannot populate `RedesignHomeContent.boundHabitsCountLabel` from inside
the DEBUG router as currently fenced. *Failure scenario:* the first Part 2
wiring task discovers this mid-task and improvises a decision that the plan
should have made. *verified-in-code.*

**MEDIUM-3 — The `#if DEBUG` preview house-style ruling does not describe the
tree.** Ledger line 68 vs 11-of-51 measured. *Failure scenario:* an engineer
fences (or doesn't) based on a rule that is not enforced and not observed.
*measured.*

**MEDIUM-4 — `backend/firestore.rules` now carries `sharedMoments` (`:227`)
that production does not have.** Correct per the constraint (landed, never
deployed) and `DEPLOYED.md` confirms it. *Failure scenario:* Part 2 exercises
`CommunityFeedService.share()` against production and every write is denied by
rules that only exist on the branch. Must be a named precondition, not a
discovery. *verified-in-code.*

**MEDIUM-5 — `scripts/ship-check.sh` is 1682 lines, ~1550 of them an
append-only history comment, and it was one of the merge's two real conflicts.**
*Failure scenario:* Part 2's first floor bump conflicts again in a file where
the conflict region is 1500 lines of prose. *measured.*

### LOW

1. `AuditResultStoreTests.swift:246-253` records the eight trimmed methods as a
   category, not by name — asymmetric with `HabitsQuizCopyTests.swift:25-64`,
   which names all eight with `file:line` reasons.
2. `HomeScreen.swift` at 843 lines exceeds the 800 guideline — but so do three
   other redesign files (`HabitsScreens.swift` 1272, `HabitsContentBlocks.swift`
   949, `ClarityScreen.swift` 826). House-wide, not Task-1.
3. `ScreenFixtures.homeContent(for:)` (`:229`) ignores `state`; honestly
   documented; must vary in Part 2.
4. `HabitRecord` is a plain `struct` in `HabitsService.swift:9`, not a SwiftData
   `@Model` — matches the attestation-only design, but the plan's "Interfaces"
   wording could read as promising a persisted model. Name it in Part 2's plan.
5. The retained comparator baselines live at
   `scratchpad/design-drop-2026-09-02b/build/shots-pre-c4`, not the
   `build/shots-pre-c4/` the ledger ruling names.
6. `habViewLight.png` ±1 AA jitter — accepted per ruling; the corrected
   reporting standard (per-node byte-identical counts) should be written into
   Part 2's verification section, not just the ledger.
7. Four cherry-picked commits carry no / an older `Co-Authored-By`
   (`c5ad04d`, `920316f`, `32167d0`, `6c2f8f4`). Inherited upstream messages;
   every authored commit is correct. No action.

---

## 8. Ordered fix list — ONE fix dispatch

Read-only review; nothing below was applied. All seven items are on the
redesign worktree unless noted.

1. **HIGH-1 — reorder the pin.** In
   `TitheTests/ReleaseFixtureBoundaryPinTests.swift`, move
   `if debugDepth > 0 { continue }` to sit **above** the `if inPreview { … }`
   block, so a preview inside a `#if DEBUG` region is still exempt but an
   unfenced one is not. Update the doc comment (`:7-9`) to say "inside a
   `#if DEBUG` region (a `#Preview` alone is not enough — previews compile in
   Release, integration plan Part 1 Task 1)". Extend
   `test_sweepDetectsAPlantedOffender` with a fourth planted line: an unfenced
   `#Preview` naming `ScreenFixtures.`, asserted to be reported. Run the class;
   confirm the real sweep still reports `[]` (it will — all 11 live-reference
   files are already fenced). No floor change if the existing test is extended
   rather than added; +1 if added as a new method — measure and bump.

2. **HIGH-2 — widen `discoverScanTargets`.** In
   `TitheTests/HabitsIsolationTests.swift:448-479`, add a fifth predicate:
   any `.swift` under `Tithe/Screens/Redesign/` or `Tithe/Components/Redesign/`
   whose filename contains `Community`. (Scope it to Community rather than the
   whole directory — `HabitsScreens.swift` legitimately renders habit names as
   the author surface, and sweeping it would fail on a correct file.) Update
   `test_discoveredTargetsIncludeTheKnownCommunityAndTelemetryFiles` (`:216-231`)
   to assert `Tithe/Screens/Redesign/CommunityScreen.swift` is discovered.
   Plant a `.name` read in that file, confirm
   `test_customHabitFieldNeverLeavesAuthorSurface` fails, revert byte-identical.
   Update the header's coverage note (`:32-37`).

3. **MEDIUM-1 — correct the fitness proposal (mainline checkout).**
   Add one dated line to
   `/Users/irelandmcgill/Tithe/.planning/proposals/2026-09-fitness-single-unit.md`
   §"Apply command": `git apply` does **not** apply on `ui-ux-audit-polish`
   (three failures, including a missing `TitheTests/OnboardingRedesignCopyTests.swift`);
   `git cherry-pick 739344ac9699b844f8894dcb9094670945ef79c0` is the real path
   and `onboarding-redesign` still holds it. Verified 2026-09-07. Mirror onto
   the redesign worktree's copy.

4. **MEDIUM-2 — decide the `habitsService` seam and write it down.** Not a code
   fix in this dispatch — a one-paragraph decision recorded in
   `.planning/redesign/` and carried into Part 2's Home plan: either the DEBUG
   router receives `habitsService` (delete the comment at
   `Tithe/TitheApp.swift:594-596`) or `RedesignHomeContent` is built above the
   router. Do **not** change `TitheApp.swift` speculatively.

5. **MEDIUM-3 — restate the preview ruling.** Correct ledger line 68 (dated,
   visibly, per CLAUDE.md) to the narrower true rule: *a `#Preview` that
   references `ScreenFixtures` or any other `#if DEBUG` symbol must itself be
   fenced; an unfenced preview over Release-safe symbols is fine.* After fix 1
   this is exactly what the pin enforces.

6. **MEDIUM-5 — split `scripts/ship-check.sh`.** Move the ~1550-line
   append-only floor history to `scripts/ship-check-history.md`, leaving the
   live script at roughly 130 lines with `MIN_IOS_TESTS` / `MIN_BACKEND_TESTS`
   near the top. Do it on **both** branches in the same shape so the next merge
   of that file is trivial. Re-run `ship-check.sh` once to confirm exit 0.

7. **LOW-1 — name the eight trimmed audit tests.** Extend the note at
   `TitheTests/AuditResultStoreTests.swift:246-253` to list all eight removed
   method names with the `AuditFlowView` symbol each needs, matching
   `HabitsQuizCopyTests.swift:25-64`. Doc-comment only, no floor change.

Items 1, 2 and 7 change test files: re-measure `MIN_IOS_TESTS` on the merged
tree afterward and bump in its own `chore(gate):` commit if the total moves.
Items 3–6 are documentation and script-shape only.

---

## 9. Part 2 entry criteria

Part 2's first wiring plan must **satisfy** or explicitly **carry** every line
below.

### Founder rulings pending — Part 2 cannot resolve these itself

1. **Day-10 `SessionService` proposal.** Until approved, a `FitnessDebt` is
   auto-deleted two days past `endDate`, so `FitnessStandingKind.alert` is
   unreachable end-to-end. Any Part 2 task that renders or tests the Day-10
   carried state must either carry this caveat in writing or wait on the ruling.
2. **Fitness single-unit proposal (`739344a`).** Decides whether the Fitness
   rail is single-unit or compound. Part 2's Branches-wiring task needs the
   answer *before* it writes the goal-config read path. Review **together with**
   #1 — they touch the same rail's lifecycle. Applies by cherry-pick, not by
   `git apply` (fix-list item 3).
3. **Photography.** Visual-verification threshold is 2.0% for photography
   screens vs 1.0% otherwise (`_claude_code/05-VISUAL-VERIFICATION.md`); the
   redesign's photographic surfaces have no founder-approved assets. Every
   photography screen stays fixture-backed until ruled.
4. **"Your Data" claims.** Member-facing data-handling copy is a founder +
   counsel decision under the copy hold. No Part 2 task writes or edits it.

### Engineering preconditions — Part 2 owns these

5. **Sweep widening (HIGH-2)** — `discoverScanTargets` must cover
   `Tithe/Screens/Redesign/CommunityScreen.swift` **before** any commit pipes
   real habit data into a redesign screen. Non-negotiable ordering: the
   tripwire lands first.
6. **Release-boundary pin fix (HIGH-1)** — reorder before adding any new
   `#Preview` in the redesign directories.
7. **Allowlist re-widening** — when the redesign's `habCustom` node
   (`HabitsScreens.swift:917`) gains a `HabitsService` call, re-add
   `makeCustomRecord` and `createCustomHabit` to
   `sanctionedHabitsServiceAccessors` **with their justifying comments restored
   from `6d97832`**, in that same commit. Not speculatively.
8. **`habitsService` reachability (MEDIUM-2)** — decide and record how
   `RedesignHomeContent.boundHabitsCountLabel` gets real data given that
   `TitheApp.swift:597` deliberately withholds `habitsService` from the DEBUG
   router.
9. **`homeContent(for:)` must vary by state** — plus a test asserting two
   distinct `RedesignHomeState` values produce two distinct
   `RedesignHomeContent` values, or the seam silently stays constant.
10. **Tests to restore:**
    - 8 quiz-copy tests, named at `HabitsQuizCopyTests.swift:25-64`, restored
      with the Worthy Habits quiz rework (`QuizViewModel.canProceedFromWhatMatters`,
      `CopyBank.HabitsQuiz`, `QuizScreen4_Results.swap`). Note #8
      (`test_paceRowsCarryHabitCount`) passes on mainline today and can come
      back immediately.
    - 8 audit-store tests, removed at `AuditResultStoreTests.swift:246-253`,
      restored with the `AuditFlowView` port (`notedEchoLine`,
      `normalizedVerdicts`, `AuditVerdict`).
11. **`isPresentingDebtSettle`** (`HomeView`, T6) is set but unconsumed —
    Part 2's Debt Settle deck is its destination.
12. **`setBound`'s detached Firestore `Task`** — address in the
    `isBindingSchemaLive` enable plan, not before.
13. **Firestore rules divergence (MEDIUM-4)** — `sharedMoments` exists on the
    branch and not in production. No Part 2 task may assume a `CommunityFeedService.share()`
    write succeeds against production. Deploy remains a founder action.
14. **Rules-emulator suite (26/26) is not in the ship-check gate** — add it when
    Community wiring makes a rules regression reachable.
15. **`ship-check.sh` shape (MEDIUM-5)** — split before Part 2's first floor
    bump, on both branches identically.
16. **Verification standards inherited:** floors are measured with
    `xcrun xcresulttool get test-results summary` on a pinned bundle and land in
    their own `chore(gate):` commit; 0-px visual claims state the byte-identical
    count **per node** (T8 ruling); `git merge-tree` dry runs are advisory only
    and use `--merge-base=<base> HEAD <commit>`; a diff-vs-base sweep is
    mandatory after any cherry-pick-and-restore split (it is what caught the T7
    restore-list defect); any restricted git op = STOP and report BLOCKED.
17. **Hard gates carry unchanged into Part 2:** the money-path file list, the
    `WitnessConsent`/pledge copy hold, `isBindingSchemaLive == false` until a
    founder-approved migration plan, no deploy, no push, and the redesign
    reachable only through `#if DEBUG` router paths with Release building on
    every commit.

---

## 10. Verification labels for the load-bearing claims

| Claim | Label |
|---|---|
| No gated file in either range, or in the merge | verified-in-code |
| `WitnessConsent` block byte-identical `d518134`→`6e591ff` | measured (md5) |
| `isBindingSchemaLive = false` on both tips | verified-in-code |
| No `firebase deploy` / `git push` in `ship-check.sh` | verified-in-code |
| Nothing pushed; port branches local-only; no redesign remote ref | measured |
| All five floors equal their bundle totals; 1865 = 1809 + 56 exact | measured (8 xcresult bundles) |
| No duplicate `*Tests` class across 163 classes | measured |
| Task 2 interfaces present and wired | verified-in-code |
| `habitsService` withheld from the DEBUG router | verified-in-code |
| Allowlist `{activeHabits}` exact against the merged accessor set | verified-in-code |
| Redesign dirs outside `discoverScanTargets`; `CommunityScreen.swift` unswept | verified-in-code |
| No `.name` in the redesign `CommunityScreen.swift` today (no live leak) | verified-in-code |
| Day-10 patch `git apply --check` clean on `6e591ff` | measured |
| Fitness patch `git apply --check` fails 3 ways on `6e591ff` | measured |
| Day-2 auto-delete caveat present in the Day-10 proposal | verified-in-code |
| 91 `ScreenFixtures` hits outside `Tithe/Debug`, all fenced or comments | measured |
| Release `BUILD SUCCEEDED` on `a0d1b9b` | measured (foreground `xcodebuild`) |
| Pin exempts previews before checking `#if DEBUG`; 40/51 files unfenced | verified-in-code + measured |
| `ship-check.sh` 1682 lines | measured |
| `HomeScreen.swift` 843 lines; 3 other redesign files also >800 | measured |
| `sharedMoments` in rules, absent from `DEPLOYED.md` | verified-in-code |
| Retained baselines at `scratchpad/design-drop-2026-09-02b/build/shots-pre-c4` | measured |
| Backend 104/104 not re-run post-merge (carried from mainline) | not-yet-checked (accepted: redesign range touches no backend file) |
| `--all` comparator "18 not passing" reproduced by the T8 reviewer | asserted-by-others (T8 review; not re-run here) |
