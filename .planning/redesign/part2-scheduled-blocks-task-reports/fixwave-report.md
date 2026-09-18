# Whole-plan review fix wave — report (2026-09-18)

Closes the whole-plan review of `plans/2026-09-18-shield-way-out.md` and
`plans/2026-09-18-scheduled-blocks-are-sessions.md` (opus review, range `8df2d27..23c9eb0`, plus
Task 5's docs review). Rulings B-14 through B-17. Lane `redesign-2026-09`, `~/Tithe`. Simulator
`21BBED78-8619-4DEC-863D-BC0822AC0764` ("tithe-p3-sim"), DerivedData `tithe-redesign-p3`.
BASE `23c9eb0`.

Hard limits observed: `SessionService.swift`, `SessionStore.swift`, `SessionPhase.swift`,
`ShieldEnforcementService.swift`, every `Schema*.swift`, `TitheMigrationPlan.swift`,
`DeviceActivityMonitorExtension/`, `ShieldConfigExtension/`, and every money-path file
(`SettlementService`, `ConsequenceService`, `ConsequenceStore`, `ObligationPolicy`,
`ObligationSurface`, `DonationService`, `LinkedAccountStore`, `FitnessExitDecisionView`,
`ConsequenceRecord`) were READ only — confirmed by `git status --short` after each commit below
listing only the files named in this report, and by the file lists these commits themselves
carry. No member-facing string changed (`ShieldCopy.swift` untouched; no copy-register status
change).

## B-14 — the 15-minute adoption floor (critical)

**Root cause.** DeviceActivity refuses to monitor an interval shorter than 15 minutes
(`CalendarService.swift:326`, `minimumIntervalSeconds`). `ShieldEnforcementService.startMonitoring`
registers an adopted session's interval as a raw `now…now+N` window with the platform, so a block
adopted with under 15 minutes left hands shield ownership to a session whose DeviceActivity
interval never actually gets created — the block's own `intervalDidEnd` then fires expecting to
find nothing to do (the session is meant to own the shield) and clears nothing, because the
session's OWN end (which would clear it) never gets scheduled with the OS either.

**Fix.** `Tithe/Models/ScheduleAdoption.swift`: added
`static let minimumAdoptableMinutes = 15` (doc comment cites `CalendarService.minimumIntervalSeconds`
by file:line) and widened `candidate`'s filter predicate to require
`(minutesToEnd(of: $0, now: now, calendar: calendar) ?? 0) >= minimumAdoptableMinutes`. Gated in
`candidate`, not in `minutesToEnd` — the brief allowed either as long as no caller needed the 1–14
minute range from `minutesToEnd`; confirmed by `grep -rn "minutesToEnd" Tithe TitheTests` (two
production/test callers, both already testing >= 15-minute remainders), but the required tests are
against `candidate` directly ("14 → no candidate, 15 → candidate"), which only gating in
`candidate` satisfies.

**Red** (`fixwave-logs/b14-red.log`):
```
TitheTests/ScheduleAdoptionTests.swift:114: error: -[...ScheduleAdoptionTests testABlockWithFewerThan15MinutesLeftIsNotACandidate] : XCTAssertNil failed: "ScheduleBlock(id: 5E9339CF-..., ...)" - 14 whole minutes left is under DeviceActivity's 15-minute floor...
TitheTests/ScheduleAdoptionTests.swift:354: error: -[...ScheduleIngestTests testABlockWithFewerThan15MinutesLeftIsNotAdopted] : XCTAssertNil failed: "7CF410A2-..." - 14 minutes left is under DeviceActivity's 15-minute floor
TitheTests/ScheduleAdoptionTests.swift:356: error: ... XCTAssertEqual failed: ("1") is not equal to ("0") - the engine is never even asked to start a session that short
TitheTests/ScheduleAdoptionTests.swift:357: error: ... XCTAssertNil failed: "2026-09-18" - not consumed...
TitheTests/ScheduleAdoptionTests.swift:359: error: ... XCTAssertEqual failed: ("Optional(\"tithe.focus.session\")") is not equal to ("nil") - owner key untouched...
```
5 failures across 2 new tests, both for the stated reason (the 14-minute block WAS adopted before
the fix).

**Green** (`fixwave-logs/b14-green.log`): `ScheduleAdoptionTests` + `ScheduleIngestTests` +
`ScheduleSeedTests`, 36 executed / 0 failures.

**Existing tests changed:** none. Every pre-existing `candidate`/`ingest` test already ran a block
with >= 15 minutes remaining by construction (checked all `now` values against each `schedule()`'s
13:00–14:00 default and the two custom-interval tests) — confirmed by re-running the full suite
after the fix with zero regressions.

**ScheduleSeed.swift:** the DEBUG seed `-titheSeedScheduleBlockNow <minutesLeft>` still accepts
1...1440 and is NOT clamped (smaller diff than clamping — clamping would silently show a different
remainder than the one asked for). One doc-comment line added stating that a value under 15 seeds
a block that the real `ingest` will not adopt (a bare shield the block's own `intervalDidEnd`
lifts). No `ScheduleSeedTests` value uses a sub-15 remainder in an adoption-testing context, so no
existing test needed a change.

## B-16 / w1 — the canonical early-exit read now throws on an unreadable record

**Root cause (parked from the whole-plan review, "w1").** `SessionStore.load()` returns `[]` on a
JSON decode failure, behind a `private var loadFailed` this file may not read (Global Constraint:
`SessionStore.swift` is READ only). `EarlyExitLookup.mostRecent`'s injected `canonicalSessions`
closure was `() -> [FocusSession]` — non-throwing — so an unreadable canonical record decoded to
the same `[]` as "never paid to leave," and a member who paid to leave via the Fitness earn-back
path with an undecodable canonical blob could be re-shielded.

**Fix.** `Tithe/TitheApp.swift`: `EarlyExitLookup.mostRecent`'s `canonicalSessions` parameter is
now `() throws -> [FocusSession]`. Added `EarlyExitLookup.CanonicalRecordUnreadable: Error` and
the pure, independently testable `EarlyExitLookup.canonicalReadIsSuspect(blob: Data?, decodedCount:
Int) -> Bool` (true only when `blob` is non-nil, non-empty, AND `decodedCount == 0` — the one
externally visible shape a decode failure leaves, since a legitimate empty history never reaches
`save()` in the first place: `record()` is the only caller of `save()` and it always appends at
least one session first). The default closure reads the raw App Group blob itself
(`AppGroup.defaults.data(forKey: AppGroup.Keys.sessionHistory)`), builds a real `SessionStore()`,
and throws `CanonicalRecordUnreadable` when `canonicalReadIsSuspect` says so; otherwise returns
`store.sessions`. `mostRecent`'s body now calls `try canonicalSessions()` instead of
`canonicalSessions()`. All three `ingest` call sites already sat inside `do { … } catch { … }`
blocks that log and adopt nothing on any throw (verified by reading all three; the w2 pin below
additionally proves none of them defeats this with `try?`).

**Red** (`fixwave-logs/b16-red.log`, compile-time — a type/member-not-found error, the correct
shape for adding a not-yet-implemented API):
```
TitheTests/ScheduleAdoptionTests.swift:777:103: error: invalid conversion from throwing function of type '() throws -> [FocusSession]' to non-throwing function type '() -> [FocusSession]'
TitheTests/ScheduleAdoptionTests.swift:786:39: error: type 'EarlyExitLookup' has no member 'canonicalReadIsSuspect'
TitheTests/ScheduleAdoptionTests.swift:788:40: error: type 'EarlyExitLookup' has no member 'canonicalReadIsSuspect'
TitheTests/ScheduleAdoptionTests.swift:790:40: error: type 'EarlyExitLookup' has no member 'canonicalReadIsSuspect'
TitheTests/ScheduleAdoptionTests.swift:792:40: error: type 'EarlyExitLookup' has no member 'canonicalReadIsSuspect'
```

**Green** (`fixwave-logs/b16-green.log`): `ScheduleWiringTests`, 17 executed / 0 failures.

**Existing test changed, and why:** `testAnUnreadableMirrorIsNotSwallowedByTheCanonicalMerge`
(`ScheduleAdoptionTests.swift`) asserted the OLD literal signature
`"canonicalSessions: () -> [FocusSession] = { SessionStore().sessions }) throws -> Date?"`. Updated
to assert `"canonicalSessions: () throws -> [FocusSession]"` — the test's MEANING (the lookup
still throws; a read failure is never folded into nil) is unchanged, only the signature it quotes.

**Two new tests added** (`ScheduleWiringTests`): `testAThrowingCanonicalSourceMakesMostRecentThrow`
(an injected throwing closure propagates through `mostRecent`) and
`testCanonicalReadIsSuspectOnlyWhenABlobExistsHasBytesAndDecodedToNothing` (the pure helper, four
cases: suspect only when blob present+non-empty+decodedCount==0; not suspect for nil blob, empty
blob, or a non-zero decode).

**Documented gap, not fixed:** a canonical blob that decodes PARTIALLY (some sessions read back,
some silently dropped) leaves no signature `canonicalReadIsSuspect` can see. Stated in code
comments and in `/TITHE.md`'s correction.

## w2 / w3 / F7 — pins widened, no fixed-length scan left in this file

- **w2**: `testEveryAdoptionCallSitePassesTheMembersLastPaidExit` now also asserts
  `XCTAssertFalse(arguments.contains("try?"))` for each of the three `ingest(` call sites — a site
  that spells the read `lastEarlyExit: try? EarlyExitLookup.mostRecent(…)` would compile, never
  throw, and silently turn B-6/B-9/B-12 off; nothing previously caught that.
- **w3**: new test `testEarlyExitLookupsBodyHasNoCatchThatReturnsNil` slices `mostRecent`'s own
  function BODY (from `}) throws -> Date? {` to its brace-matched closing `}`, a unique anchor
  confirmed by `grep -n "throws -> Date? {" Tithe/TitheApp.swift`) and asserts it contains no
  `catch` at all — the function needs none today, so the assertion is simply that none exists. This
  catches a `do/catch { return nil }` written INSIDE the lookup itself, which the w2 pin (call
  sites only) cannot see.
- **F7**: added a reusable `closureBody(after:in:)` brace-matching helper (mirrors the file's
  existing paren-matching `prefixThroughCall`) and replaced BOTH `prefix(400)` scans
  (`testTheAppWiresTheSessionEngineIntoAdoptionInsideInit`,
  `testAdoptionNeverStartsASessionWithoutShields`) with it — a body that outgrows 400 characters no
  longer silently stops being checked.

**Green** (`fixwave-logs/w2w3f7-green.log`): `ScheduleWiringTests`, 18 executed / 0 failures (all
current behaviour already correct; these are structural improvements to the pins themselves, not
bug fixes — verified as real checks by the m3 mutant below).

## B-15 — dead `standing`/`Standing` deleted

**Verification before deleting**, `grep -rn "\.standing(\|Standing" Tithe TitheTests`:
```
Tithe/Services/ForeignShieldService.swift:66:    struct Standing: Equatable { let endsAt: Date? }
Tithe/Services/ForeignShieldService.swift:115:    func standing(phase: SessionPhase, now: Date) -> Standing? {
Tithe/Services/ForeignShieldService.swift:120:        return Standing(endsAt: ownerInterval()?.endDate(onOrAfter: now, calendar: calendar))
TitheTests/ShieldWayOutTests.swift: [8 call sites, listed below]
```
plus ~40 unrelated `HomeStanding`/`FitnessStanding`/`carriedStanding` hits (a different concept,
Home's fitness-carry card — confirmed by name and by reading each hit's file, none in
`ForeignShieldService` or referencing its `Standing` type).

**Deleted** in `Tithe/Services/ForeignShieldService.swift`: `struct Standing` and
`func standing(phase:now:)`. `sweep` and `lift` untouched — `sweep` never called `standing`
internally (verified by reading both bodies), and `ownerInterval()` (the piece `standing` shared
with `ownerScheduleInInterval`, which `sweep` DOES need) was left in place.

**`ShieldWayOutTests.swift`:** none of the eight call sites belonged to a test that existed ONLY
for `standing`/`Standing` — every one of the six affected tests also asserted `sweep(...)` /
`store.clears`, which must keep working. So no whole test function was deleted; the eight now
uncompilable `standing()`/`Standing(...)` assertion lines were stripped from
`testAScheduleShieldInsideItsOwnBlockIsStandingTheSweepNeverTouches`,
`testAScheduleShieldPastItsBlocksEndIsSweptExactlyOnce`,
`testALiveSessionPhaseHidesTheStandingAndIsNeverSwept`,
`testNoShieldMeansNoStandingAndNothingToSweep`, `testAShieldNobodyOwnsIsStandingAndIsSwept`,
`testTheFitnessEarnBackLockIsNeverSweptThoughItsBlockHasEndedAndTheFlagIsFalse`,
`testAFlagLeftTrueByThePreviousProcessKeepsUntilReconcileHasRun`,
`testAScheduleRegisteredByAnOlderBuildHasNoIntervalAndIsNeverSwept` — the `sweep`/`store.clears`
assertions in each stayed.

**Green** (`fixwave-logs/b15-green.log`): `ShieldWayOutTests`, 31 executed / 0 failures.

## Mutants — all three killed by name

Harness `scratchpad/lane-tools/scheduledblocks-fixwave-mutants.sh` (house `mutant-harness.sh`:
dry-run both directions before writing, exact-one-match substitution, revert is the inverse
substitution never a file copy, tree checked clean between mutants).

```
=== (m1-minimum-one)
(m1-minimum-one) KILLED by testABlockWithFewerThan15MinutesLeftIsNotACandidate -> 1 assertion failure(s)
   restored (byte-identical to the pre-mutation copy)
   tree clean (modified set == the run's own change set)
=== (m2-never-suspect)
(m2-never-suspect) KILLED by testCanonicalReadIsSuspectOnlyWhenABlobExistsHasBytesAndDecodedToNothing -> 1 assertion failure(s)
   restored (byte-identical to the pre-mutation copy)
   tree clean (modified set == the run's own change set)
=== (m3-try-optional)
(m3-try-optional) KILLED by testEveryAdoptionCallSitePassesTheMembersLastPaidExit -> 1 assertion failure(s)
   restored (byte-identical to the pre-mutation copy)
   tree clean (modified set == the run's own change set)
--- git status after the run ---
 M Tithe/Debug/ScheduleSeed.swift
 M Tithe/Models/ScheduleAdoption.swift
 M Tithe/Services/ForeignShieldService.swift
 M Tithe/TitheApp.swift
 M TitheTests/ScheduleAdoptionTests.swift
 M TitheTests/ShieldWayOutTests.swift
```
(That trailing `git status` is the wave's OWN in-progress change set at the time the mutants ran —
the tree-clean check compares against it, not against empty, per the harness's own rule.)

- **m1** (`static let minimumAdoptableMinutes = 15` → `= 1`): KILLED by
  `testABlockWithFewerThan15MinutesLeftIsNotACandidate`.
- **m2** (`canonicalReadIsSuspect`'s `return decodedCount == 0` → `return false`): KILLED by
  `testCanonicalReadIsSuspectOnlyWhenABlobExistsHasBytesAndDecodedToNothing`.
- **m3** (`try` → `try?` at the background-refresh `ingest` call site): KILLED by
  `testEveryAdoptionCallSitePassesTheMembersLastPaidExit` (the w2 pin).

## Commits

1. `d3395b7` — `fix(schedule): adoption floor at 15 minutes; the early-exit lookup throws on an
   unreadable canonical record (B-14, B-16/w1, w2, w3, F7)`. Files:
   `Tithe/Debug/ScheduleSeed.swift`, `Tithe/Models/ScheduleAdoption.swift`, `Tithe/TitheApp.swift`,
   `TitheTests/ScheduleAdoptionTests.swift`.
2. `f30a28e` — `refactor(shield): remove the standing read left without a caller by the Home
   revert (B-15)`. Files: `Tithe/Services/ForeignShieldService.swift`,
   `TitheTests/ShieldWayOutTests.swift`.
3. `94a1706` — `docs: whole-plan review fix wave — /TITHE.md corrected, FD-121 filed, Leg A2
   widened, ledger re-copied`.
4. `ae2c623` — `chore(gate): floor 2499 → 2506 (whole-plan review fix wave, measured)`.

## Document fixes (all dated 2026-09-18, old text kept where a claim is corrected)

1. `TITHE.md`: the scheduled-blocks section corrected — the sentence claiming adoption "adopts
   nothing rather than guess" if EITHER read fails overstated the canonical side as it shipped;
   dated correction states what B-16 actually made true (mirror throws on read failure; canonical
   read now ALSO throws when the blob is present, non-empty, and decoded to nothing; a PARTIAL
   decode remains undetected). Same correction in
   `.planning/redesign/part2-scheduled-blocks-report.md` item 1.
2. `TITHE.md`: cited `ShieldConfigurationProvider.swift:157-181` +
   `Tithe/ShieldCopy.swift:65-79` for the OS shield's copy rule; cited
   `Tithe/TitheApp.swift:1092`/`:1240` for the sweep's two call sites.
3. `TITHE.md`: corrected the implication that the background-refresh handler precedes an orphan
   sweep — it does not sweep at all (only cold launch and scene-active foreground do); verified
   with `grep -n "sweep(" Tithe/TitheApp.swift` returning exactly those two lines, cited
   `TitheApp.swift:360-399` for the BG handler's own extent.
4. `TITHE.md`: added the 15-minute adoption minimum with citation and what a member under it
   experiences (bare shield, OS-lifted at the block's own end, no session record).
5. `.planning/STATUS.md` / `.planning/.continue-here.md`: "eleven findings" corrected to "thirteen
   findings, lettered (a)-(m)" (matching the actual FD-120 row); both re-stamped with the fix
   wave's landing, the new floor, and the as-of commits.
6. `.planning/FOUNDER-OPEN-DECISIONS.md`: FD-120(m) w1–w3 marked FIXED with commit `d3395b7`. New
   row **FD-121** (five items a–e, in the order given) added, each with `file:line` citations
   verified against `HEAD` by `grep -n`/`sed -n` at write time.
7. `.planning/QA-RUNSHEET-BUILD29.md` Leg A2: three steps appended (8: pay-to-leave then
   background/foreground twice; 9: open Tithe in a block's last 10 minutes; 10: never open Tithe,
   read the shield text only).
8. Both plan files (`2026-09-18-scheduled-blocks-are-sessions.md`,
   `2026-09-18-shield-way-out.md`): one dated line each under their existing corrections sections
   ("What execution changed" / "Carried, not settled") naming the fix wave's commits and rulings.
9. Blocks ledger (`progress.md`) and this report re-copied into
   `.planning/redesign/part2-scheduled-blocks-task-reports/` at this close-out.

## Gates

- Full suite, erased lane sim `21BBED78-…`: **2506 executed / 4 skipped / 0 failed**
  (`fixwave-logs/full.log`).
- Floor arithmetic: 2499 (prior floor) + 4 (B-14: 2 `ScheduleAdoptionTests` + 2
  `ScheduleIngestTests`) + 2 (B-16/w1: 2 `ScheduleWiringTests`) + 1 (w3: 1 `ScheduleWiringTests`) =
  **2506**. w2/F7 widened existing tests, added none. B-15 deleted production code only; every
  affected test function was kept (assertions stripped, not the test). Floor
  `scripts/ship-check.sh` `MIN_IOS_TESTS` 2499 → 2506; history entry in
  `scripts/ship-check-history.md`.
- Ship check, erased default `iPhone 17` (`EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`)
  (`fixwave-logs/ship-check.log`): **VERDICT: PASS** — iOS 2506/2506 executed, 0 failed, 4
  skipped; backend 104/104; Release build clean; amount-clamp sweep clean.

## Could not do / deviations

- None. Every item in the brief (B-14, B-15, B-16/w1, w2, w3, F7, the doc corrections, the gates)
  was completed. The one documented, deliberate NON-fix: a canonical record that decodes PARTIALLY
  is still undetected by `canonicalReadIsSuspect` — stated as a known gap in code and in
  `/TITHE.md`, not silently left out.
