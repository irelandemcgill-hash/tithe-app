# Task 5 report — gates, truth documents, hardware leg — closes both plans

Base: `10dd7dc` (blocks Task 3 fix round 1). As-of this report: `9d22979` plus this commit and the
final reports commit. No Swift source changed; no edit under `Tithe/`, `TitheTests/` or any
extension directory. Gates and documents only, as scoped.

## A. Gates

**Full suite, erased lane simulator** (`export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`;
`xcrun simctl erase 21BBED78-8619-4DEC-863D-BC0822AC0764`; DerivedData `tithe-redesign-p3`):

```
Executed 2499 tests, with 4 tests skipped and 0 failures (0 unexpected) in 29.509 (30.306) seconds
Test Suite 'All tests' passed at 2026-09-18 17:44:41.793.
```

`task-5-logs/full.log:8213-8215`. **Measured 2499, matches the expected 2499 exactly.**

**Floor arithmetic** (`2416 + 83 = 2499`), full breakdown in `scripts/ship-check-history.md`'s new
2026-09-18 entry:

- Shield way out (base 2416): T1 `f77ae74` +8 → 2424; T2 `56e50d1` +6 → 2430; T2 fix round 1
  `fe7d6f8` +3 → 2433; T3 `5d5f18d` +13 → 2446; T4 `7cddf02`+`bdcf75e` +6 → 2452; T5 `b3f5a05`+`cbdbfee`
  +6 → 2458, then **−6 reverted** by blocks Task 0 → **2452**.
- Scheduled blocks are sessions (base 2452): T1 `ed389d6` +10 → 2462; T2 `d7d6e78` +16 → 2478; T3
  `25a8f1f` +11 → 2489; T3 fix round 1 `10dd7dc` +4 → 2493 (measured order landed T4 between T3 and
  its fix round: T4 `ff63cb2` +6 → 2495, then the fix round +4 → **2499**; commutative either way).

Sum: 8+6+3+13+6+6−6+10+16+11+4+6 = 83. 2416+83 = **2499** — matches the measured total exactly.

`MIN_IOS_TESTS` bumped 2416 → 2499 in `scripts/ship-check.sh`; history entry added in the same
commit (`9ba58d8`, `chore(gate):`).

**Ship check**, erased default `iPhone 17` (`EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`), script
defaults:

```
=== VERDICT ===
PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.
```

`task-5-logs/ship-check.log`. iOS: `Executed 2499 tests, with 4 tests skipped and 0 failures (0
unexpected)` (log lines 3-4). Backend: `Tests: 104 passed, 104 total`. Release build: clean (no
`error:` lines). Amount-clamp literal sweep: clean (no output).

## B–H. Documents

All edits quoted before/after where short; heading plus first/last sentence for long additions.

### B. Plan corrections

**Shield plan** (`.planning/plans/2026-09-18-shield-way-out.md`):
- S7 row: added a `> **CORRECTED 2026-09-18 (Task 3 review, ruling R-SH10).**` block after the row,
  stating S7 is CARRIED not closed (`CalendarService` keeps no scanned-event set).
- §3 OS-shield state matrix: added a `> **CORRECTED 2026-09-18 (Task 4, ruling R-SH12)...**` block
  after the table, stating the no-session copy shows only for schedule/calendar owners with the
  flag false.
- Task 5 heading: added a `> **SUPERSEDED 2026-09-18 (FD-119).**` block — built, rejected, reverted;
  left verbatim for the record.
- Task 6 heading: added a `> **SUPERSEDED 2026-09-18 (FD-119).**` block — folded into this plan's
  Task 5.

**Blocks plan** (`.planning/plans/2026-09-18-scheduled-blocks-are-sessions.md`):
- Gap Audit table: new row B12, "**ADDED 2026-09-18 (Task 3's recon, ruling B-7): the
  background-launch hazard, F-27.**" `Happy-path/Error states` line updated to add B12.
- New `## What execution changed (added 2026-09-18, Task 5 close-out)` section, four bullets:
  B-6 (early exit during a block spends it), B-7/B-13 (BG order), B-8 (init wiring), B-12 (the
  dual-source lookup).

### C. `QA-FINDINGS-BUILD29.md`

F-26 gained a `**CORRECTED 2026-09-18 ...**` block: fixed in logic and on a seeded simulator
(commits named, capture folder `task-4-logs/shots/` named), NOT yet seen on hardware, Leg A2
pending a reinstall. New `## F-27 · The background refresh path never reconciled...` section in
the file's existing five-heading format (What happened / Status / Closed for.../ Side effect),
labelled "verified-in-code by two agents, not reproduced", citing `Tithe/TitheApp.swift:371,382,391,397`
verified against `git show HEAD:Tithe/TitheApp.swift | grep -n`.

### D. `FOUNDER-OPEN-DECISIONS.md`

FD-113, FD-117, FD-119 each gained a dated `**CLOSED 2026-09-18** with commits ...` prefix ahead of
"Was:" and their original text, kept verbatim. New row (in place, after FD-119): D-B2/D-B3/D-B4/D-S4
combined, restated **STILL OPEN**, each recommendation worded as its plan states it. New row
**FD-120**, "findings from the shield and scheduled-blocks work", items (a)–(m) — (a)–(k) map the
carry list's n1–n11, (l) is `SessionStore.sessions`'s missing bound, (m) is the parked w1–w3
minors. Highest existing FD before this session was FD-119 (verified: `grep -n "^| FD-12[0-9]"` on
the file returned nothing before this edit).

### E. Copy register

`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv` rows 348, 368, 618 — the fifth
column (`shipped counterpart`) changed from `Tithe/ShieldCopy.swift:40` to `Tithe/ShieldCopy.swift:110`.
Edited with Python's `csv` module, `lineterminator='\n'` explicitly. `git diff --stat` confirmed:
`1 file changed, 3 insertions(+), 3 deletions(-)` — only the three intended rows changed.

### F. `/TITHE.md`

New section `## Weekly scheduled blocks (added 2026-09-18, ...)` before `## Precedence`, covering:
the monitor extension's shield application and ownership-key write; adoption through
`SessionService.startSession(... source: .scheduled)` on launch/foreground/BG refresh, on standing
terms; the once-per-day consumed mark; the paid-to-leave rule's two sources
(`EarlyExitLookup.mostRecent`); the orphan sweep and the one `mayLift` rule; the OS shield's copy
rule; the calendar auto-start as the older sibling; a closing "not yet true on hardware" paragraph.
Every sentence carries a `file:line` citation verified with `grep -n` against `HEAD` (list below).
The file's single "Last verified against source: 2026-07-31" line at the top was left as-is (the
house convention this file uses for one whole-file date); the new section carries its own dated
heading instead, per the brief's instruction for a file with one date for the whole file.

### G. `QA-RUNSHEET-BUILD29.md`

New `## Leg A2 — A scheduled block is a session, and you can always end it (10 min) · added
2026-09-18, closes F-26` inserted after Leg A, before Leg B, in the file's existing leg format
(bold opener, numbered steps, ✅ checks, a "What to send back" closer). Bold first line: build 29 is
gone, start from a fresh install, harmless app only, never Messages or Phone. Seven steps carrying
the blocks plan's Task 5 hardware-leg checklist.

### H. Reports and status

`.planning/redesign/part2-shield-way-out-report.md` and `.planning/redesign/part2-scheduled-blocks-report.md`
written, modelled on `part2-setup-flow-fixes-report.md`'s structure (What landed / Gates / What the
reviews caught / Carried to the founder / Next). Both name the controller's own errors: the shield
plan's Task 2 code block that could have cleared a live session's shield (caught by the review, not
by the plan writer); the Home state built from prose and rejected by the founder with no picture
shown first; the mislabelled "largest accessibility size" capture (it was the app's 135% ceiling,
not the true largest OS size); and, in the blocks report, ruling B-9's choice to read only the
SwiftData mirror (later amended by B-12 to read both sources). Both name what is carried to the
founder (D-B2/D-B3/D-B4/D-S4, FD-120) and what is not yet true on hardware (everything — Leg A2).

Archived: `progress.md` and every `task-N-report.md` from both workspaces, copied into
`.planning/redesign/part2-shield-way-out-task-reports/` and
`.planning/redesign/part2-scheduled-blocks-task-reports/` (this file, `task-5-report.md`, copied in
after being written). As-of commit hash stated in both plan reports: `9d22979` (the docs commit
before this one).

`STATUS.md` and `.planning/.continue-here.md` stamped in place (no new status doc): both plans
closed pending the whole-plan review and its one fix wave; floor 2416 → 2499; F-26/FD-117/FD-113
closed with commits; hardware verification (Leg A2) still owed; next in the founder's order — the
whole-plan review, then the token migration (`.planning/plans/2026-09-18-token-migration.md`,
approved), then the Home plan for FD-111 (not yet written).

## `grep` verifications behind every `file:line` cited in `/TITHE.md` and the registers

- `grep -n "static let standardSubtitle" Tithe/ShieldCopy.swift` → `:110`
- `grep -n "func ingest\|func unregister\|func register\|sessionActivityName\|startScheduledSession\|scheduleConsumedOnSuffix" Tithe/Services/ScheduleService.swift`
- `grep -n "schedulePrefix\|scheduleConsumedOnSuffix\|shieldOwnerActivity" Tithe/AppGroup.swift`
- `sed -n '255,300p' Tithe/Services/ScheduleService.swift` (the `ingest` body — spend loop :264-270, start :280, owner write :286)
- `sed -n '108,150p' Tithe/Services/ScheduleService.swift` (`register` never clears `.consumedOn`)
- `sed -n '195,215p' Tithe/Services/ScheduleService.swift` (`unregister`'s `mayLift` call, :203-211)
- `grep -n "calSvc.scheduleNextRescan()\|sessionSvc.reconcile()\|scheduleSvc.ingest(schedules: refreshSchedules\|await calSvc.rescanIfEnabled()" Tithe/TitheApp.swift` → `:371,382,391,397`, cross-checked with `git show HEAD:Tithe/TitheApp.swift | grep -n` (identical)
- `sed -n '220,270p' Tithe/TitheApp.swift` (the `init()` wiring, :229-259)
- `sed -n '1040,1100p' Tithe/TitheApp.swift` (`.onAppear` order, :1067,1081,1092)
- `grep -n "scheduleService.reRegisterAll(schedules: schedules)\|scheduleService.ingest(schedules: schedules" Tithe/TitheApp.swift` → `:1223,1229`
- `grep -n "mayLift\|unregisterClears\|func unregister" Tithe/Services/ScheduleService.swift Tithe/Models/ShieldOrphanPolicy.swift` → `mayLift` def at `ShieldOrphanPolicy.swift:67`
- `grep -n "func standing\|func lift\|func sweep\|class ForeignShieldService" Tithe/Services/ForeignShieldService.swift`
- `grep -n "shield.applications\|ownerActivity" DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.swift` → `:82,86`; `grep -n "func intervalDidStart\|func intervalDidEnd"` → `:34,90`
- `grep -n "func makeShieldConfiguration\|foreignTitle\|foreignSubtitle\|func title(isActive\|isSessionActive" ShieldConfigExtension/ShieldConfigurationProvider.swift Tithe/ShieldCopy.swift`
- `grep -n "func triggerIfAllowed\|case scheduled\|enum SessionSource\|case calendar" Tithe/Services/CalendarService.swift Tithe/Services/ScheduleService.swift` → `CalendarService.swift:459`; `SessionSource` at `ScheduleService.swift:8-12`
- `sed -n '224,242p' Tithe/Screens/Schedules/ScheduleEditorView.swift` → the Method picker at `:238`
- `grep -n "var sessions\|func record\|class SessionStore" Tithe/Services/SessionStore.swift` → `:8,10,24`
- `sed -n '50,66p' Tithe/Services/ShieldEnforcementService.swift` → `clearShields` at `:54`
- `sed -n '695,740p' Tithe/Services/SessionService.swift` → `:704,733`
- `grep -rn "\.shieldsUp\b" Tithe --include=*.swift` → `SessionPhase.shieldsUp` def at `SessionPhase.swift:140`, zero production callers (only a doc-comment reference and `ForeignShieldService`'s unrelated `store.shieldsUp`)
- `grep -n "struct EarlyExitLookup\|func mostRecent" Tithe/TitheApp.swift` → `:1404`
- `grep -rn "RECLAIMED THIS MONTH\|reclaimedThisMonth" Tithe/Screens/Redesign/HomeScreen.swift` → `:966-972`
- `grep -rn "dateTime.hour().minute()" Tithe/ShieldCopy.swift` → `:102`
- `ls Tithe/Models/ScheduleAdoption.swift`; `grep -n "leftEarly\|func candidate" Tithe/Models/ScheduleAdoption.swift`

## Carry list items NOT done, and why

None. Every lettered/numbered item in the Task 5 brief's carry list (sections A–H, the PARKED
w1–w3 items) is either implemented in this task or explicitly recorded as PARKED/CARRIED in the
carry list itself, which this task reproduces rather than resolves (w1–w3, S7).

## `git status --short`

Empty after the final commit (verified below in this session's own report to the caller).
