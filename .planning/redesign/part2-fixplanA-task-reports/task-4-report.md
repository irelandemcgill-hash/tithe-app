# Fix plan A — Task 4 report (rows A14, A15)

**Branch** `redesign-2026-09` · **BASE** `0a33479` · **Commit** `7c9d2c0`
**Date** 2026-09-15 · Implementer session, no subagents dispatched.

Claims below are labelled **verified-in-code** (file:line for THIS commit), **asserted-by-others**
(quarantined as their number), or **not-yet-checked**. Per R-3-F2 every citation names the symbol;
the line is a parenthetical for this commit only.

---

## 1 · What changed, per row

### Row A14 — the OS shield's false session state and false figure

Two defects, both in the shipped `ShieldConfigExtension`, both fixed in one composition.

**(i) The fitness variant was keyed on a key that outlives its session.**
*verified-in-code.* `ShieldConfigurationProvider.makeShieldConfiguration()` chose its subtitle with
`isFitness ? fitnessSubtitleText : ShieldCopy.standardSubtitle`, and `isFitness` read
`tithe.session.titheMMethod` alone. That key is written by `SessionService.startSession` /
`startSessionWithoutShields` (`Tithe/Services/SessionService.swift:380`, `:457`) and is **not**
removed by either teardown path: `SessionService.clearActiveSession()` (`:1812-1826`) and
`SessionService.purgeStaleSessionState(reason:)` (`:1617-1627`) each clear `sessionIsActive` and
seven neighbours, and neither names `titheMethod`. So after any wellbeing session — and on every
shield render inside a scheduled window with no session at all — the provider still took the
fitness branch, under a title that reads "In session".

**(ii) Absent fitness keys composed a real-looking zero.** *verified-in-code.*
`fitnessSubtitleText` read `double(forKey:) ?? 0` for current and target, and `double(forKey:)`
returns `0` for an absent key. A member who had never been set a goal got `"0 / 0 steps."` on the
most-repeated screen in the product.

**The fix.** The decision moved out of the extension (which has no test host) into a pure function.

| symbol | file:line (this commit) | what it now does |
|---|---|---|
| `ShieldCopy.subtitle(isActive:isFitness:progress:target:unit:secondary:)` | `Tithe/ShieldCopy.swift:81-94` | the whole subtitle for one render; three guards (`:89`, `:90`, `:91`), every other case returns `standardSubtitle` |
| `ShieldCopy.progressLine(progress:target:unit:)` | `Tithe/ShieldCopy.swift:100-102` | one "current / target unit" figure, or `nil` — both keys present, target above zero (`:101`) |
| `ShieldConfigurationProvider.isSessionActive` | `ShieldConfigExtension/ShieldConfigurationProvider.swift:86-88` | reads `AppGroup.Keys.sessionIsActive`; absent reads `false` |
| `ShieldConfigurationProvider.isFitness` | `…/ShieldConfigurationProvider.swift:95-98` | unchanged predicate, now via `AppGroup.Keys.titheMethod`, with a doc comment saying it does NOT imply a live session |
| `ShieldConfigurationProvider.fitnessValue(_:)` | `…/ShieldConfigurationProvider.swift:111-113` | `object(forKey:) as? Double` — absent stays distinguishable from zero |
| `ShieldConfigurationProvider.secondaryProgressLine` | `…/ShieldConfigurationProvider.swift:119-126` | the compound-goal metric on the SAME terms; `nil`, never "0 / 0 minutes" |
| `ShieldConfigurationProvider.makeShieldConfiguration()` | `…/ShieldConfigurationProvider.swift:131-138` | the single call site; `isActive: isSessionActive` at `:132` |

Behaviour, stated as the ruling states it (A-7): the fitness line renders **only** when
`isActive && isFitness && progress != nil && target != nil && target > 0`. Everything else is
`standardSubtitle`.

**The title is unchanged** (R-P): `ShieldCopy.title` is still `"In session"`, and the provider
still draws it (`…/ShieldConfigurationProvider.swift:149`). No string exists for the
schedule-window case; P-25 is proposed, not final, and was not invented here. A comment at the
factory says so.

**No new member-facing string.** *verified-in-code.* The composition uses only
`ShieldCopy.standardSubtitle` (`:40`, shipped) and `ShieldCopy.fitnessSubtitle(primaryProgress:
secondaryProgress:)` (`:50-55`, shipped), and the figure format `"\(Int) / \(Int) \(unit)"` is the
one the old `fitnessSubtitleText` already composed, moved verbatim. The net effect on copy is
**fewer** strings reaching the member, never a new one.

**Doc correction carried with it.** *verified-in-code.* `AppGroup.Keys.titheMethod`'s note
(`Tithe/AppGroup.swift:275-290`) said the key is "read by ShieldConfigExtension and
ShieldActionExtension" and "mirrored verbatim in ShieldConfigurationProvider". Both halves were
false or became false: `ShieldActionExtension` reads no App Group key at all, and the provider now
names the constant rather than mirroring the literal. Corrected, dated, with the standing
"written on start, never cleared on end" fact added — that is the fact row A14 rests on.

### Row A15 — `ShieldActionExtension`'s comments described behaviour the code does not have

*verified-in-code.* The header (`ShieldActionExtension/ShieldActionExtension.swift:6-12` at BASE)
described Gate 1 of a two-gate early exit: a secondary button "Take My Tithe" writing
`earlyExitRequested` to the App Group, clearing shields through the named store, the app picking
the flag up on next foreground. The handler does none of it — both arms call
`completionHandler(.close)` and nothing else. The inline comment at `:61-62` also called the
primary button "Close"; the button is labelled "Stay focused" (`ShieldCopy.primaryButtonLabel`),
and `.close` is the *response*, not the label.

One correction to my own first draft of that comment, made before commit: I wrote "none of that
has ever been in this file". `git log -S"earlyExitRequested"` says otherwise — the write and the
`ManagedSettingsStore(named: .titheSession).clearAllSettings()` were real and were deleted on
**2026-04-22 by 3740648** ("early exit overhaul"), which left the comment standing for five
months. The shipped comment now says that, with the hash.

| symbol | file:line (this commit) | change |
|---|---|---|
| `TitheShieldActionExtension` header | `ShieldActionExtension/ShieldActionExtension.swift:6-33` | corrected and dated; names 3740648 as the removal; records that `AppGroup.swift` is NOT in this target, so `suiteName` (`:38`) is a hand-kept mirror of `AppGroup.suiteName` (N-7) |
| `TitheShieldActionExtension.handleAction(_:completionHandler:)` | `…/ShieldActionExtension.swift:78-90` | both arms' comments corrected; the secondary arm is marked unreachable, with why |

**No code changed in `ShieldActionExtension.swift`** — comments only. Confirmed by
`git diff -w --ignore-blank-lines` showing no non-comment hunk (*verified-in-code*).

---

## 2 · Extension-target membership, verified before assuming anything (R-N, R-Q)

Read out of `Tithe.xcodeproj/project.pbxproj`, by build phase, not by assumption:

| target | Sources phase | members |
|---|---|---|
| `Tithe` (app) | `FFF00002` | …, `AppGroup.swift` (`AAA00050`), `ShieldCopy.swift` (`AAA00099`) |
| **`ShieldConfigExtension`** | `FFF20002` | `ShieldConfigurationProvider.swift`, **`AppGroup.swift`** (`AAA20050`), **`ShieldCopy.swift`** (`AAA20099`) — three files, nothing else |
| **`ShieldActionExtension`** | `1605037EDF3318AC350029DA` | `ShieldActionExtension.swift`, `ManagedSettingsStore+Tithe.swift` — **no `AppGroup.swift`, no `ShieldCopy.swift`** |
| `DeviceActivityMonitorExtension` | `FFF30002` | its own file, `AppGroup.swift`, `ManagedSettingsStore+Tithe.swift` |

Consequences actually applied:
- `ShieldConfigExtension` **can** see `AppGroup.Keys` and `ShieldCopy`, so the provider uses the
  key constants (the brief's Step 3 branch), and `AppGroup.swift` was **not** added to any target.
- `ShieldActionExtension` **cannot**, so its `suiteName` literal stays and the header names the
  mirror (R-Q / N-7). No target membership was changed by this task.

All three targets build (§5).

---

## 3 · Byte identity (R-R)

`scratchpad/lane-tools/capture-fixplanA-t4.sh`, fixture route `-titheScreen <node>`, fresh install
per launch, lane sim `21BBED78-…`, status bar pinned. BASE captures were taken **before the first
edit**, on the BASE build of `0a33479`.

| node | files | `cmp` |
|---|---|---|
| `shield` | `shield-t4base.png` vs `shield-t4after.png` | **IDENTICAL** |
| `shieldConfirm` | `shieldConfirm-t4base.png` vs `shieldConfirm-t4after.png` | **IDENTICAL** |

(Shots under `scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/build/shots/`.)

Expected: those two nodes are the **in-app** redesign shield screens (`CommitFlowSessionScreens`,
`ShieldPhaseScreens`), which read `CopyBank.Shield`, not `ShieldCopy`; this task touches no
redesign screen file.

**The OS shield itself was not walked, and cannot be.** It has no fixture route, and
`ManagedSettingsUI` renders it only when the OS blocks a real shielded app during a real Family
Controls session — which the simulator does not do. Stated plainly rather than faked: the
verification for A14 is the pure tests plus the source pins, and nothing in this report claims a
screenshot of the OS shield.

---

## 4 · Tests

Device `tithe-p3-sim` (`21BBED78-8619-4DEC-863D-BC0822AC0764`), DerivedData `tithe-redesign-p3`.
`TitheTests/ShieldCopyTests.swift` did not exist; it was created and registered with anchor
`RedesignTabsFlowPinTests.swift` via `scratchpad/lane-tools/pbxadd.py` (R-O), which minted the two
24-hex ids `87467A33B6ED1ABB0C0DAD14` (PBXBuildFile) and `0B1CF355A092AB2D559E13CB`
(PBXFileReference) and cloned the anchor's four lines.

**Red (Step 2)** — `task-4-logs/red-1.log`. Run with the source pins only, so the target links and
the red is an ASSERTION red rather than a compile red:

```
Executed 7 tests, with 6 failures (2 unexpected)
```

Failing: `testProviderComposesTheSubtitleThroughShieldCopyGatedOnTheLiveSessionFlag` (4
assertions), `testProviderReadsTheSessionActiveKeyForTheLiveFlag`,
`testProviderReadsTheFitnessFiguresAsOptionalsNotZeroDefaultedDoubles`. Passing at red, correctly:
the two A15 pins (they hold code that was already right — A15 is a comment defect, and mutants g
and h prove those pins can still die) and `testTheShieldTitleIsUnchanged` (R-P: the title is
pinned as *unchanged*, so a red there would have meant the pin was wrong).

The five pure tests could not exist before the symbol did; they were added with the
implementation, and the mutants (a, b, i, j) are their red.

**Green (Step 4), focused set** — `task-4-logs/green-focused.log`. `ShieldCopyTests`,
`RedesignFixPlanAPinTests`, `RedesignTabsFlowPinTests`, `MoneyPathDigestPinTests`,
`WorthyHabitsPinTests`, `HomeCopyPinTests`, `ObligationScreensPinTests`, `OtherTabsPinTests`:

```
Executed 120 tests, with 0 failures (0 unexpected)
```

`MoneyPathDigestPinTests` green: the nine money-path files are untouched, as are
`SessionService.swift`, `SessionPhase.swift` and `ShieldEnforcementService.swift` (this task edited
none of them — `git diff --name-only` is the five files in §6).

**Full iOS suite, run 1** — lane sim erased first, `full.xcresult`. **It caught a failure the
focused set could not**, which is the point of running it:

```
result Failed   passed 2382   failed 1   skipped 0→4   expectedFailures 0
  CoreLoopCopyTests/testShieldConfigurationProviderConsumesShieldCopy()  (:707, :708)
```

*verified-in-code.* That pre-existing pin asserted the provider's source contains
`ShieldCopy.standardSubtitle` **and** `ShieldCopy.fitnessSubtitle` as literal tokens. Row A14 moved
the choice between those two into `ShieldCopy.subtitle`, which calls both — so the provider
legitimately stopped naming them and a correct change turned the pin red. Not a regression: the
behaviour the pin exists to guard (the provider hardcoding a string instead of consuming
`ShieldCopy`) is unchanged and now more tightly held.

Corrected, dated, in place (`TitheTests/CoreLoopCopyTests.swift:704-724`): the pin now asserts
`ShieldCopy.title`, `ShieldCopy.subtitle(`, `ShieldCopy.unitLabel(for:`,
`ShieldCopy.primaryButtonLabel`, **and** that the standard-subtitle literal appears nowhere in the
provider — strictly stronger than the three names it replaced. Mutant **(k)** proves it still bites.
Its comment block above it carries the same dated note. This is a sixth file in the diff and it is
named as such in §7.

**Full iOS suite, run 2** — sim erased again, `full2.xcresult`, after the correction:

```
result Passed   passed 2383   failed 0   skipped 4   expectedFailures 0
```

Arithmetic: **2383 = 2371 + 12.** The 12 are `ShieldCopyTests` (5 pure + 7 source pins); the
`CoreLoopCopyTests` correction changes assertions inside one existing test, not the count. The 2371
is *asserted-by-others-plus-inference*: `progress.md` records **2370** for Task 3 round 0
(`c79da52`) and then a focused-only round 1 that landed BASE `0a33479` and moved
`RedesignFixPlanAPinTests` 29 → 30 (its "focused 148/0" line) — so BASE is 2371 and no full suite
was run at BASE to confirm it directly. Run 1's executed total (2382 + 1) equals run 2's (2383),
which is consistent. The 4 skips are unchanged in count; *not-yet-checked* that they are the same 4
by name.

Run in full because a test file was registered in the project (the brief's rule), and with all
three targets built because the change lands in two shipped extensions.

---

## 5 · Builds

`task-4-logs/build-three-targets.log`, Debug, lane sim destination, lane DerivedData:

```
########## SCHEME Tithe                   ** BUILD SUCCEEDED **
########## SCHEME ShieldConfigExtension   ** BUILD SUCCEEDED **
########## SCHEME ShieldActionExtension   ** BUILD SUCCEEDED **
```

(`-target` cannot be combined with `-derivedDataPath`; the per-target schemes were used instead.)

---

## 6 · Mutants — 11 applied, 11 killed

`scratchpad/lane-tools/fixplanA-task4-mutants.sh`; logs `task-4-logs/mutant-<letter>.log`. Each is
an exact string substitution reverted by its inverse (no `git checkout --`, no stash, no reset);
one mutant touches one file; both directions are dry-run for a unique match before either is
written (R-3-F3's carry from Task 3). *(Corrected 2026-09-16, whole-plan fix wave, ruling R-4-2:
the runner SCRIPT in `scratchpad/lane-tools/` post-dates the dry-run log it is cited beside — the
script was edited again after that log was written, so the log is evidence of the dry run that
ran, not of the file as it stands today. The house runner's harness now lives in one place
(`mutant-harness.sh`) precisely so a cited log and the code that produced it cannot drift apart
per task.)* **R-3-F1 applied strictly:** a kill is the NAMED pin failing
by assertion, and every log was checked for `BUILD FAILED` (0) and for compile errors other than
the assertion lines themselves (0 in all ten).

| # | file | mutation | pin that died |
|---|---|---|---|
| a | `ShieldCopy.swift` | drop the `isActive` guard *(the ruling's first named mutant)* | `test_subtitleIsStandardWhenNoSessionIsActive` |
| b | `ShieldCopy.swift` | drop `target > 0` in `progressLine` *(the ruling's second)* | `test_subtitleIsStandardWhenTheFitnessKeysAreAbsentOrZero` + `test_subtitleCarriesTheSecondaryGoalLineForACompoundSession` |
| c | `ShieldConfigurationProvider.swift` | pass `isActive: true` at the call site | `testProviderComposesTheSubtitleThroughShieldCopyGatedOnTheLiveSessionFlag` |
| d | `ShieldConfigurationProvider.swift` | read `blockingConfirmed` instead (also a Bool, also engine-written) | `testProviderReadsTheSessionActiveKeyForTheLiveFlag` |
| e | `AppGroup.swift` | the key constant drifts from the string SessionService writes | `testTheSessionActiveKeyStillSpellsTheSharedString` |
| f | `ShieldConfigurationProvider.swift` | back to `double(forKey:)` (absent collapses to zero) | `testProviderReadsTheFitnessFiguresAsOptionalsNotZeroDefaultedDoubles` |
| g | `ShieldActionExtension.swift` | the secondary arm writes `earlyExitRequested` — the behaviour the old header claimed | `testShieldActionExtensionOnlyDismissesAndWritesNothing` |
| h | `ShieldConfigurationProvider.swift` | ship a secondary button label | `testTheProviderShipsNoSecondaryButton` |
| i | `ShieldCopy.swift` | drop the `isFitness` guard (a money-path session draws a fitness figure) | `test_subtitleIsStandardForALiveSessionThatIsNotWellbeing` |
| j | `ShieldCopy.swift` | change `ShieldCopy.title` | `testTheShieldTitleIsUnchanged` |
| k | `ShieldConfigurationProvider.swift` | the provider hardcodes the subtitle literal again | `CoreLoopCopyTests/testShieldConfigurationProviderConsumesShieldCopy` (the pin this task corrected) |

Mutants c, d and f are the reason the pins are call-site pins (R-3-F3): each leaves
`ShieldCopy.subtitle`'s own guards intact and lies to them from the provider, which a token-level
pin on the declaration would not see. e is hop two of the two-hop pin on the key string.

**One tooling note, not a result.** The run printed `DRY-RUN FAIL Tithe/ShieldCopy.swift:
forward=1 inverse=6346` before mutant (i). (i) is a *deletion* mutant, so its replacement is the
empty string and the helper counted occurrences of `""` — the file's length, not an ambiguity. The
forward direction was unique, the mutant applied and was killed by assertion, and (i)'s revert uses
a different anchor (the surviving neighbour line) which `sub` verified unique. The helper has since
been taught to skip the inverse count when the replacement is empty; the recorded result stands
on the log, not on the helper.

**A second tooling note, recorded rather than buried.** Mutant (k)'s first attempt reported
`TEST FAILED` with **zero** assertion failures — `Tithe (22235) encountered an error (The test
runner hung before establishing connection.)`. Under R-3-F1 that is a tooling result, not a kill,
so it is **not** counted: the log is kept as `mutant-k-attempt1-runnerhang.log`. The sim was
shut down, rebooted, and (k) re-run clean: 65 executed, 1 failure, by name, at
`CoreLoopCopyTests.swift:723`. (The same flake is on record in this plan from Task 3 fix round 1.)

Tree after the runs: the six task files plus the new test file, nothing else. *(Corrected
2026-09-16, whole-plan fix wave, ruling R-4-2: this said `git status --porcelain` "was confirmed
empty" between mutants, which it never was and never should have been — the task's own change set
was uncommitted throughout. The check the script actually makes, and the one the house runner now
makes explicitly, is that the MODIFIED SET EQUALS THE TASK'S OWN CHANGE SET, i.e. no mutant
residue and no new file; "empty" was the wrong invariant stated for the right check.)*

---

## 7 · Constraints

| constraint | state |
|---|---|
| Money-path nine + `SessionService` + `SessionPhase` + `ShieldEnforcementService` untouched | **held.** `MoneyPathDigestPinTests` green in both the focused and full runs |
| No new member-facing string | **held.** Composition only, from `standardSubtitle` and `fitnessSubtitle`; net fewer strings reach the member |
| `#if REDESIGN_ENABLED` carries a bare `#else` | **n/a** — this task adds no conditional compilation |
| Release behaviour of the **app target** unchanged | **held.** The app target's only change is `ShieldCopy.swift` gaining two new static functions with no app-target caller (`grep -rn "ShieldCopy.subtitle\|ShieldCopy.progressLine" Tithe/` → nothing) and comments in `AppGroup.swift` |
| Files in this commit | six + one new: `Tithe/ShieldCopy.swift`, `Tithe/AppGroup.swift` (comments), `ShieldConfigExtension/ShieldConfigurationProvider.swift`, `ShieldActionExtension/ShieldActionExtension.swift` (comments), `TitheTests/CoreLoopCopyTests.swift` (stale pin corrected), `Tithe.xcodeproj/project.pbxproj` (the new test file registered), plus new `TitheTests/ShieldCopyTests.swift` |
| The **extensions** are shipped code and do change | **intended**, per A-7 / row A14: the false subtitle the shipped shield draws is the defect |
| `shield` / `shieldConfirm` `cmp` byte-identical | **held** (§3) |
| Restricted git | **held.** No push, reset, stash, clean, or `checkout --` at any point, mutants included |

---

## 8 · Concerns

1. **A14's fix is verified by pure tests and source pins, not by looking at the OS shield.**
   Nobody in this lane can look at it on a simulator. The first real-device session after this
   lands is the first time a human sees the corrected subtitle. Worth one line in a device-test
   pass: start a wellbeing session, open a shielded app (expect the figure), end the session, open
   it again inside a schedule window (expect `"Shielded until it is back on."`, not a figure).
2. **The title still says "In session" when there is no session.** R-P ruled that, and this task
   obeyed it: the subtitle no longer lies, the title still can. That is the honest state — P-25
   remains proposed. Until it is ruled, a member in a scheduled window with no session sees a true
   subtitle under a title that is not.
3. **The stale method key is tolerated, not cleared.** Global Constraint 2 forbids touching the
   session engine, so `tithe.session.titheMMethod` still outlives its session and the extension
   compensates. Any future reader of that key that is not the shield inherits the same trap. The
   fact is now recorded at the key's declaration (`AppGroup.swift:282-284`) rather than only in a
   plan row.
4. **`ShieldActionExtension`'s `suiteName` (`:38`) is dead code, and has been since `3740648`
   (2026-04-22)** — nothing in the file reads defaults. *(Corrected 2026-09-16, whole-plan fix
   wave, ruling R-4-2: "now dead code" read as though this task had killed it. This task changed
   no behaviour there at all; the commit that removed the reader is the one the corrected header
   comment names.)* It was left in place because the brief scoped this task to "the subtitle composition
   and the comments, nothing else"; the header says what it is. A later cleanup could delete it,
   and mutant (g) shows what it would cost to bring it back to life by accident.
5. **`Int(progress)` would trap on a NaN or out-of-range Double** from the App Group. Pre-existing
   (the old `fitnessSubtitleText` had the identical expression), not introduced here, and no writer
   produces one (all four writers set Doubles: `ConsequenceRecord.persist(to:primaryCurrent:
   secondaryCurrent:)`, `FitnessConsequenceService`, `SessionSeed`). Flagged, **not fixed** — it
   would be a behaviour change outside the row.
6. **Task 4b (Worthy Habits residuals) is in the same brief file and is NOT in this commit.** My
   assignment named rows A14 and A15 only, and 4b carries its own commit subject. It remains open.
7. *not-yet-checked:* whether any reader other than the shield keys behaviour on
   `tithe.session.titheMMethod` outliving its session. I grepped the writers, not every reader.
8. **The focused set named in the dispatch did not contain the one pin this change could break.**
   `CoreLoopCopyTests` is where the shield's wiring pin lives and it is not in the eight classes the
   brief names; only the full suite caught it. Worth carrying forward: a task that edits an
   extension provider should run `CoreLoopCopyTests` in its focused set, not only at the end.
