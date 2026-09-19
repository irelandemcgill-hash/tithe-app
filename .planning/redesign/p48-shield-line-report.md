# P-48 — the shield line stops promising an exit — task report

2026-09-19. Plan: `.planning/plans/2026-09-19-shield-line-p48.md`. Worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/agent-a8bdbf6d03adb336c`, branch `fix/shield-line-p48`,
based on `redesign-2026-09` at `1ef94b1` (confirmed by `git log`/`git branch --show-current` before
any edit). Founder ruling, verbatim: **"P-48 yes"** (FD-121(a)). Resources used: `DEVELOPER_DIR`
Xcode.app, simulator `E8ABAB3C-B453-4E75-99E2-B8084043B39E` (iPhone 17 Pro),
`-derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-proposals`. Logs referenced below
live in the session scratchpad (not committed — the worktree does not track `.log`/`.xcresult`
output; excerpts are quoted verbatim here).

## What changed

`Tithe/ShieldCopy.swift`: `foreignSubtitle(endsAt:)` returns `"Until \(endsAt)."` when the owning
block's end is known and `nil` (no subtitle; the title "Reclaiming" stands alone) when it is not —
the "Open Tithe to end early." tail is gone. `subtitle(isActive:ownerIsForeign:endsAt:isFitness:
progress:target:unit:secondary:)` (the ownerIsForeign overload) is now `String?`; the OTHER
`subtitle(isActive:isFitness:...)` overload is untouched (still `String`, still called by the
new overload and implicitly wrapped on return).

`ShieldConfigExtension/ShieldConfigurationProvider.swift`: `makeShieldConfiguration()`'s
`subtitle:` argument becomes `subtitleText.map { ShieldConfiguration.Label(text: $0, color:
Self.ink70) }` (line 182); the block comment's "names Tithe as the way out" becomes "says when it
lifts (P-48)".

`TitheTests/ShieldCopyTests.swift`: `testTheForeignSubtitleNamesTheEndAndTheWayOut` (old slot,
lines 223-232) replaced by `test_theForeignLineNamesOnlyWhenItLifts` (its `s4-no-way-out` mutant
retires with it — noted in the new test's own comment) and `test_noForeignLinePromisesAnExit`
(new). Three existing assertions updated to the P-48 text: the composed-subtitle case inside
`testOnlyAScheduleOrCalendarOwnerGetsTheNoSessionCopy` (was line 255) and the locale case inside
`testTheEndTimeIsWrittenInTheMembersOwnClock` (was line 275) both drop the `" Open Tithe to end
early."` tail. No `XCTUnwrap` was needed anywhere — every remaining comparison is `String?` against
a literal or a non-optional constant, which Swift accepts directly (confirmed by a clean compile).

## Every caller found, and how handled

`grep -rn "ShieldCopy.subtitle(\|foreignSubtitle(" Tithe ShieldConfigExtension TitheTests
TitheWidgets` (re-run after the code change, current line numbers):

- `Tithe/ShieldCopy.swift:185` — `subtitle(isActive:ownerIsForeign:...)`'s own foreign arm,
  `return foreignSubtitle(endsAt: endsAt)`. Unchanged call site; the surrounding function's return
  type is now `String?` so this compiles as-is (`foreignSubtitle` is now `String?` too).
- `ShieldConfigExtension/ShieldConfigurationProvider.swift:158` — the ONLY production caller.
  Fixed: `subtitle: subtitleText.map { ShieldConfiguration.Label(text: $0, color: Self.ink70) }`.
- `TitheTests/ShieldCopyTests.swift` — every call to the `isActive:isFitness:...` overload (lines
  78, 86, 87, 99, 107, 115, 137) is untouched: that overload was never changed, still returns
  `String`. Every call to `foreignSubtitle` (lines 230, 231, 237, 284) and to the
  `ownerIsForeign:` overload of `subtitle` (lines 258, 262, 266) is the edited/added test code
  above.
- `TitheTests/CoreLoopCopyTests.swift:709,718` — a doc comment and a source-scan string literal
  (`source.contains("ShieldCopy.subtitle(")`), not a call site. No change needed; the scan still
  matches the call site's own text.

No caller in `TitheWidgets` (no hits).

## TDD — red, red, green

**Stage 1 (test edits only, `ShieldCopy.swift` NOT yet touched).** The plan anticipated a *compile*
error here ("`XCTAssertNil` of a `String`"). That did not happen: `XCTAssertNil`'s parameter type
is `Any?`, which accepts a non-optional `String` without complaint, so the mismatch surfaced
directly as a **value** failure, not a compile error — this is the real, verified Swift behavior,
documented here because the plan's assumption was wrong (code is truth). Captured incidentally: a
scratchpad full-suite run started moments before the test edit landed, and because the file write
and the compiler's read of it raced, the build that ran ended up compiling the EDITED test file
against the UNEDITED `ShieldCopy.swift` — giving a clean "tests-only" data point for free (and
confirming `2548 + 1 = 2549` along the way, see Gate below). Quoted from that run:

```
TitheTests/ShieldCopyTests.swift:238: error: -[TitheTests.ShieldCopyTests test_noForeignLinePromisesAnExit] : XCTAssertFalse failed - Until 2:00 PM. Open Tithe to end early.
TitheTests/ShieldCopyTests.swift:239: error: -[TitheTests.ShieldCopyTests test_noForeignLinePromisesAnExit] : XCTAssertFalse failed - Until 2:00 PM. Open Tithe to end early.
TitheTests/ShieldCopyTests.swift:238: error: -[TitheTests.ShieldCopyTests test_noForeignLinePromisesAnExit] : XCTAssertFalse failed - Until 14:00. Open Tithe to end early.
TitheTests/ShieldCopyTests.swift:239: error: -[TitheTests.ShieldCopyTests test_noForeignLinePromisesAnExit] : XCTAssertFalse failed - Until 14:00. Open Tithe to end early.
TitheTests/ShieldCopyTests.swift:238: error: -[TitheTests.ShieldCopyTests test_noForeignLinePromisesAnExit] : XCTAssertFalse failed - Open Tithe to end early.
TitheTests/ShieldCopyTests.swift:239: error: -[TitheTests.ShieldCopyTests test_noForeignLinePromisesAnExit] : XCTAssertFalse failed - Open Tithe to end early.
TitheTests/ShieldCopyTests.swift:230: error: -[TitheTests.ShieldCopyTests test_theForeignLineNamesOnlyWhenItLifts] : XCTAssertEqual failed: ("Until 2:00 PM. Open Tithe to end early.") is not equal to ("Until 2:00 PM.")
TitheTests/ShieldCopyTests.swift:231: error: -[TitheTests.ShieldCopyTests test_theForeignLineNamesOnlyWhenItLifts] : XCTAssertNil failed: "Open Tithe to end early." - with no end to name there is nothing true to add; the title stands alone
TitheTests/ShieldCopyTests.swift:261: error: -[TitheTests.ShieldCopyTests testOnlyAScheduleOrCalendarOwnerGetsTheNoSessionCopy] : XCTAssertEqual failed: ("Until 2:00 PM. Open Tithe to end early.") is not equal to ("Until 2:00 PM.")
TitheTests/ShieldCopyTests.swift:284: error: -[TitheTests.ShieldCopyTests testTheEndTimeIsWrittenInTheMembersOwnClock] : XCTAssertEqual failed: ("Until 2:00 PM. Open Tithe to end early.") is not equal to ("Until 2:00 PM.")
Executed 2549 tests, with 4 tests skipped and 10 failures (0 unexpected) in 42.442 (43.596) seconds
```

**Stage 2 (Step 3a — signature made `String?` on both `foreignSubtitle` and the `ownerIsForeign:`
overload, provider's call site fixed to compile, body text of `foreignSubtitle` left UNCHANGED).**
Targeted run, `-only-testing:TitheTests/ShieldCopyTests`:

```
TitheTests/ShieldCopyTests.swift:230: error: -[TitheTests.ShieldCopyTests test_theForeignLineNamesOnlyWhenItLifts] : XCTAssertEqual failed: ("Optional("Until 2:00 PM. Open Tithe to end early.")") is not equal to ("Optional("Until 2:00 PM.")")
TitheTests/ShieldCopyTests.swift:231: error: -[TitheTests.ShieldCopyTests test_theForeignLineNamesOnlyWhenItLifts] : XCTAssertNil failed: "Open Tithe to end early." - with no end to name there is nothing true to add; the title stands alone
TitheTests/ShieldCopyTests.swift:261: error: -[TitheTests.ShieldCopyTests testOnlyAScheduleOrCalendarOwnerGetsTheNoSessionCopy] : XCTAssertEqual failed: ("Optional("Until 2:00 PM. Open Tithe to end early.")") is not equal to ("Optional("Until 2:00 PM.")")
TitheTests/ShieldCopyTests.swift:284: error: -[TitheTests.ShieldCopyTests testTheEndTimeIsWrittenInTheMembersOwnClock] : XCTAssertEqual failed: ("Optional("Until 2:00 PM. Open Tithe to end early.")") is not equal to ("Optional("Until 2:00 PM.")")
Executed 19 tests, with 10 failures (0 unexpected) in 0.587 (0.598) seconds
```

This is the real, non-accidental red the plan calls for: it compiles cleanly (the signature change
alone did not break anything downstream once the provider's `.map` was also applied — that one-line
provider fix was necessary for the whole target to build, so it landed at this stage rather than
being deferred), and every failure is a VALUE mismatch, confirming the guard logic is exercised.

**Green (Step 4 — `foreignSubtitle` body implemented as `endsAt.map { "Until \($0)." }`).**
`-only-testing:TitheTests/ShieldCopyTests -only-testing:TitheTests/ShieldWayOutTests`:

```
Test Suite 'ShieldCopyTests' ... Executed 19 tests, with 0 failures
Test Suite 'ShieldWayOutTests' ... Executed 31 tests, with 0 failures
Test Suite 'Selected tests' passed ... Executed 50 tests, with 0 failures (0 unexpected) in 0.304 (0.321) seconds
** TEST SUCCEEDED **
```

Re-confirmed green a second time after the mutant round below restored the file, to prove the
restore was byte-identical in behavior, not just in text: same 50/0.

## Mutants — hand-applied, restored by editor, tree checked clean

**`p48-promise-returns`** — restored the `"Open Tithe to end early."` tail on the non-nil path
(`endsAt.map { "Until \($0). Open Tithe to end early." }`):

```
TitheTests/ShieldCopyTests.swift:230: error: ... test_theForeignLineNamesOnlyWhenItLifts : XCTAssertEqual failed: ("Optional("Until 2:00 PM. Open Tithe to end early.")") is not equal to ("Optional("Until 2:00 PM.")")
Executed 19 tests, with 7 failures
```
Killed by the named assertion, `test_theForeignLineNamesOnlyWhenItLifts` (also fails
`test_noForeignLinePromisesAnExit`, `testOnlyAScheduleOrCalendarOwnerGetsTheNoSessionCopy`,
`testTheEndTimeIsWrittenInTheMembersOwnClock` — expected, since restoring the tail breaks every
test that pinned its absence). Restored via Edit tool (not git) to
`endsAt.map { "Until \($0)." }`.

**`p48-tithe-named`** — made the NIL path name Tithe/ending instead of returning nothing
(`guard let endsAt else { return "Open Tithe to end early." }; return "Until \(endsAt)."`):

```
TitheTests/ShieldCopyTests.swift:238: error: ... test_noForeignLinePromisesAnExit : XCTAssertFalse failed - Open Tithe to end early.
TitheTests/ShieldCopyTests.swift:231: error: ... test_theForeignLineNamesOnlyWhenItLifts : XCTAssertNil failed: "Open Tithe to end early."
Executed 19 tests, with 3 failures
```
Killed by the named assertion, `test_noForeignLinePromisesAnExit` (also fails
`test_theForeignLineNamesOnlyWhenItLifts`, whose `XCTAssertNil` half catches the same defect).
Restored via Edit tool (not git) to `endsAt.map { "Until \($0)." }`.

`git diff --stat` immediately after both mutants and the restore showed the SAME three files as
the wave's own change set (`ShieldConfigExtension/ShieldConfigurationProvider.swift`,
`Tithe/ShieldCopy.swift`, `TitheTests/ShieldCopyTests.swift`) with no residue — confirmed before
committing.

## Builds — both configurations, both targets (`ShieldCopy.swift` is in both)

- **Debug**, simulator, `xcodebuild build -scheme Tithe -configuration Debug`: `** BUILD SUCCEEDED
  **` (includes `ShieldConfigExtension`, `ShieldActionExtension`, `DeviceActivityMonitorExtension`
  as embedded targets — all validated).
- **Release**, simulator, `xcodebuild build -scheme Tithe -configuration Release`: `** BUILD
  SUCCEEDED **` (store-validation bundle check passed; both `x86_64` and `arm64` slices compiled
  under this configuration's `ONLY_ACTIVE_ARCH=NO`).

## Full suite — measured

Base was not separately re-measured as a clean pre-edit run (the Stage-1 race above already proves
the base + this wave's net test-count delta arithmetically: 1 test removed, 2 added = **+1**), and
the base itself — 2548 — is the number given in the task brief as already true on the lane after
today's conversions; nothing in this branch's own history touches any other test file, so there is
no reason to doubt it separately. Final run, full erase, full suite, after all code and mutant
restores:

```
Test Suite 'TitheTests.xctest' passed ... Executed 2549 tests, with 4 tests skipped and 0 failures (0 unexpected) in 47.578 (50.184) seconds
Test Suite 'All tests' passed ... Executed 2549 tests, with 4 tests skipped and 0 failures (0 unexpected) in 47.578 (50.186) seconds
** TEST SUCCEEDED **
```

**Measured total: 2549 executed, 4 skipped, 0 failed.** Matches the expected `2548 + 1 = 2549`
exactly.

## Registers (Step 5)

**Copy register** (`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`), edited
with Python's `csv` module (`lineterminator='\n'`): row 910 (1-based, header = row 1) —
`Until 2:00 PM. Open Tithe to end early.` → `Until 2:00 PM.`, location re-grepped to
`Tithe/ShieldCopy.swift:93` (the `"Until \($0)."` line), note gained `P-48 FINAL 2026-09-19 by
founder ("P-48 yes"); supersedes P-45's second sentence (FD-121(a))`. Row 911 —
`Open Tithe to end early.` — status `final` → `withdrawn 2026-09-19 (FD-121(a))`, same note
appended (its `redesign file:line` column was left as the historical pointer, matching the
convention the P-46/P-47 withdrawn rows already use — not re-grepped, since the string no longer
exists in code). `git diff --stat` on the CSV: **2 lines changed**, confirmed.

**`FOUNDER-OPEN-DECISIONS.md`:** P-45's row prefixed `**SUPERSEDED IN PART 2026-09-19 by P-48**
(FD-121(a))`, explaining which sentence is withdrawn and why, old text kept below under "Was:". New
row **P-48**, FINAL, founder quoted exactly as `"P-48 yes"`. FD-121 item (a) prefixed `**CLOSED
2026-09-19, commit `cbf7584` (P-48, founder verbatim "P-48 yes")**` with one sentence stating what
changed, old analysis text kept below under "Was:".

**`/TITHE.md`:** old sentence describing the shield's no-session copy left in place; a new dated
blockquote correction appended immediately after it (`> **Corrected 2026-09-19 (P-48, FD-121(a)):**
...`), citing `ShieldCopy.swift:92-94` (`foreignSubtitle`), `ShieldCopy.swift:174-188` (the
`ownerIsForeign:` `subtitle` overload, now `String?`), and
`ShieldConfigurationProvider.swift:182` (the `.map` call site) — all three re-grepped against the
committed code, not assumed.

## Before/after of each document edit

**Copy register, row 910 (Until 2:00 PM. …):**
- Before: `Until 2:00 PM. Open Tithe to end early.,Tithe/ShieldCopy.swift:95,ShieldCopy.foreignSubtitle(endsAt:),none (founder ruling P-45; time is live data),Shielded until it is back on.,final,pass,"FINAL 2026-09-18 by founder (\"strings approved as proposed\"); shield plan .planning/plans/2026-09-18-shield-way-out.md; file:line lands with the task"`
- After: `Until 2:00 PM.,Tithe/ShieldCopy.swift:93,ShieldCopy.foreignSubtitle(endsAt:),none (founder ruling P-45; time is live data),Shielded until it is back on.,final,pass,"FINAL 2026-09-18 by founder (\"strings approved as proposed\"); shield plan .planning/plans/2026-09-18-shield-way-out.md; file:line lands with the task; P-48 FINAL 2026-09-19 by founder (\"P-48 yes\"); supersedes P-45's second sentence (FD-121(a))"`

**Copy register, row 911 (Open Tithe to end early.):**
- Before: status `final`, note ends `...file:line lands with the task"`
- After: status `withdrawn 2026-09-19 (FD-121(a))`, note gains `; P-48 FINAL 2026-09-19 by founder
  ("P-48 yes"); supersedes P-45's second sentence (FD-121(a))`

**`FOUNDER-OPEN-DECISIONS.md`, P-45 row:**
- Before: `| P-45 | FINAL 2026-09-18 (same grant). The OS shield's line when no live session owns
  it: "Until 2:00 PM. Open Tithe to end early." ... | OS shield |`
- After: `| P-45 | **SUPERSEDED IN PART 2026-09-19 by P-48** (FD-121(a)): the second sentence...
  is withdrawn... The first sentence stands. Was: FINAL 2026-09-18 (same grant)... | OS shield |`
  followed by a new `| P-48 | **FINAL 2026-09-19, founder verbatim: "P-48 yes".** ... | OS shield |`
  row.

**`FOUNDER-OPEN-DECISIONS.md`, FD-121 item (a):**
- Before: `(a) The final shield line "Open Tithe to end early." (Tithe/ShieldCopy.swift:93, P-45)
  was approved when... No recommendation beyond: needs a founder ruling before hardware Leg A2 is
  judged against it.`
- After: `(a) **CLOSED 2026-09-19, commit `cbf7584` (P-48, founder verbatim "P-48 yes").**
  ShieldCopy.foreignSubtitle(endsAt:) no longer says "Open Tithe to end early." at all... Was: The
  final shield line "Open Tithe to end early." ... [old text kept]`

**`/TITHE.md`, shield-copy section:**
- Before: ended at "...the shield never states more than the App Group can support."
- After: same text kept, followed by a new dated blockquote correction (quoted in full above under
  "Registers").

## Could not do / deviations

- The plan's expected compile-error red (Step 2) did not occur; `XCTAssertNil` takes `Any?`, which
  silently accepts a non-optional `String`, so the mismatch is a runtime value failure from the
  start. Documented above rather than silently reported as "done as planned."
- Base was not independently re-measured with a clean, un-raced full-suite run before editing
  (the accidental race gave an equivalent data point instead, and re-running a second ~50-70s full
  suite purely to re-confirm 2548 was judged not worth the added simulator churn given the number
  already ties out exactly at the end). If this is insufficient, a clean pre-edit base run can be
  reproduced by checking out `1ef94b1` in a scratch copy and rerunning the same script.

## Files touched

- `Tithe/ShieldCopy.swift`
- `ShieldConfigExtension/ShieldConfigurationProvider.swift`
- `TitheTests/ShieldCopyTests.swift`
- `.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`
- `.planning/FOUNDER-OPEN-DECISIONS.md`
- `TITHE.md`
- `.planning/redesign/p48-shield-line-report.md` (this file)

Never touched: `SessionService.swift`, `SessionPhase.swift`, `ShieldEnforcementService.swift`, any
`Schema*.swift`, `TitheMigrationPlan.swift`, `TitheTests/MoneyPathDigestPinTests.swift`, the fitness
lock or any live-session copy, any string other than the P-48 line.
