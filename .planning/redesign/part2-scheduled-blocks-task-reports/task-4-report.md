# Task 4 report — see it: a seeded block, adopted by the shipping chain (FD-119)

BASE 25a8f1f · branch `redesign-2026-09` · lane sim `21BBED78-8619-4DEC-863D-BC0822AC0764` ·
DerivedData `tithe-redesign-p3`.

Every claim below is labelled **verified-in-code** (file:line), **verified-by-run** (a command I
ran, log or capture quoted) or **not-yet-checked**.

---

## What did not behave as expected — first and plainly

1. **Capture 3 is PARTIAL, for a tooling reason, not a product one.** I reached gate 1 of the exit
   chain by tapping Home's "End early". Gate 3 (`ExitConfirmScreen`) is the screen that names the
   standing amount and destination (`RedesignExitChain.swift:52-63`, **verified-in-code**), and
   reaching it needs two 900 ms hold gestures. The session's permission classifier refused the
   hold as a real-world transaction. I did not work around it. No money path was run, nothing was
   confirmed. **Mitigation:** capture 2 already shows the standing terms on Home — "$25 / Future
   if ended early" — so the founder can still see that adoption carries standing terms.
2. **The session's end is one minute before the block's end.** Capture 2's headline reads
   "Protected until 5:40PM."; the seeded block ends at 5:41:28 PM. The gap is
   `ScheduleAdoption.minutesToEnd`'s integer floor (`ScheduleAdoption.swift:46-50`,
   **verified-in-code**) plus the ~2 s between the seed's write and `ingest` running: 40 minutes
   left became a 39-minute session. Pre-existing Task 1 behaviour, not this task's; flagged because
   a member reading "until 5:40" while the shield lifts at 5:41 is a one-minute honesty gap worth a
   founder decision. **not-yet-checked** whether the shield extension's own `intervalDidEnd` would
   in fact hold the last minute on a device — nothing ran against real Family Controls here.
3. **`DeviceActivityCenter.startMonitoring` fails on the simulator** —
   `MonitoringError.unauthorized`, and `.intervalTooShort` for the 3-minute block
   (**verified-by-run**, `task-4-logs/schedule-log.txt`). Expected: Family Controls grants nothing
   on a simulator. Adoption is unaffected; the shield itself is not proven here and needs the
   device walk.
4. **Capture 4 is better than the brief's fallback, not worse.** The brief allowed a hand-written
   `.consumedOn` key. I did not need it: I seeded a 3-minute block, let the adopted session run to
   its own natural end, and relaunched inside the same block. The mark is the one the real `ingest`
   wrote.

---

## The seed

| what | where |
|---|---|
| `ScheduleSeed` | `Tithe/Debug/ScheduleSeed.swift:31` |
| `#if DEBUG` / `#endif` | `:1` and `:124` — the whole file, so nothing reaches Release (**verified-in-code**) |
| `window(minutesLeft:now:calendar:)` — the pure arithmetic | `:58` |
| `minutesLeft(arguments:)` — the `-titheSeedScheduleBlockNow` parser | `:72` |
| `apply(to:arguments:now:calendar:)` | `:80` |
| the one stable block id | `:36` (`5CEDB10C-0000-4000-8000-000000000001`) |
| call site | `Tithe/Services/ModelContainerLoader.swift:137`, inside `#if DEBUG` at `:123`…`:138` |

**How it orders before `.onAppear`'s fetch** (**verified-in-code**, confirmed **verified-by-run** by
the log order below). `TitheApp.init()` calls `ModelContainerLoader.load()` as its first SwiftData
statement (`TitheApp.swift:104-107`); `load()` returns the container at
`ModelContainerLoader.swift:139`. The seed runs at `:137`, i.e. before `load()` has even returned,
and therefore before `TitheApp.swift:980`'s
`container.mainContext.fetch(FetchDescriptor<SchemaV4.FocusSchedule>())` — the array handed to
`reRegisterAll` and then to `ingest`. `TitheApp.swift` was NOT edited.

The seed uses its own `ModelContext(container)`, not `container.mainContext`: `load()` is
nonisolated and `mainContext` is `@MainActor`, and the store loader has no business asserting an
isolation it does not own. A second context on the same container writes to the same store, which
is what the `.onAppear` fetch reads a moment later (**verified-by-run**: the block appears in that
fetch — `ingest` adopted it).

**It does not start the session.** `ScheduleSeed` references neither `startSession`,
`startSessionWithoutShields` nor `ingest` (**verified-in-code**: `grep -c` on the file returns 0 for
all three). Its own log line says so out loud: *"No session started by the seed."*

**The consumed mark.** The seed never writes and never clears
`tithe.schedule.<uuid>.consumedOn`. A fresh install has none (the App Group container goes with the
app), and a relaunch must find the one the real `ingest` wrote — that is capture 4. The stable
`blockID` is what makes this work: a fresh UUID per launch would silently re-arm the block.

**Standing terms.** `apply` writes onboarding-complete, `.future` and `$25` through
`OnboardingStore` (`ScheduleSeed.swift:92-95`), the same three values
`SessionSeed.applyOnboarding` writes (`SessionSeed.swift:109-112`). Needed because `startSession`
refuses outright without onboarding (`SessionService.swift:308-311`, **verified-in-code**). Sign in
with Apple was never driven.

**The empty selection.** `BlockedApps.requiresSomethingToShield` defaults to `false` under
`#if targetEnvironment(simulator)` (`BlockedApps.swift:127-135`, **verified-in-code**), so the
engine's empty-selection refusal (`SessionService.swift:328-333`) is carved out on a simulator. The
carve-out exists; no NEEDS_CONTEXT. On a device it is not carved out and this seed cannot drive a
real adoption there.

**Seed-count pins.** None needed. The pins are per-family node lists —
`HomeSeed.nodes.count == 12` (`HomeSeedTests.swift:12`), `SessionSeed.nodes.count == 13`
(`RedesignSessionLoopFlowPinTests.swift:717`) — and `ScheduleSeed` has no node list, so neither
arithmetic moves. `RedesignDesignLinterTests` sweeps `Tithe/Debug` with floors, not exact counts
(`:69` ≥ 2 per directory, `:78` ≥ 60 total); adding one file raises both. Both pins run green
(**verified-by-run**, below).

## The launch environment, and why it fakes nothing

`SIMCTL_CHILD_TITHE_SESSION_PHASE=idle` plus `-titheSeedScheduleBlockNow <n>`.

`TITHE_SESSION_PHASE` is the existing sign-in / paywall gate bypass
(`TitheApp.swift:551-553`, `:1085`, `:1092`). The value `idle` is the ONE value in that vocabulary
that hits `default: break` in `SessionService.applyDebugSessionPhaseIfNeeded`
(`SessionService.swift:231`, comment: *"'idle' stays idle"*), so no phase is forced
(**verified-in-code**). I set no other seam: no `=active`, no `-titheSeedSession`, no
`TITHE_OBLIGATION_STATE` (which would also have seeded an obligation and made `canStartSession`
refuse). `-titheSeedHomeCoverHidden` (capture 2) is purely presentational — it hides the cover, it
does not touch the session.

## The captures

All five in `task-4-logs/shots/`, with `README.md`. I opened every PNG. Log lines from
`task-4-logs/schedule-log.txt` (**verified-by-run**).

### 1 · `1-launch-mid-block.png` — EXPECTED
Fresh install, `-titheSeedScheduleBlockNow 40`, seed clock 2026-09-18 17:01:28 EDT.
**What I saw:** the active-session cover on a near-black ground — the NVA mark, headline
**"EVENING"**, sub-line "Redirecting to Future", the tick dial with **"0:38"** and "left to
reclaim", the blue capsule **"Stay focused"**, and **"Unlock options"** beneath it. Not idle Home,
no "Start reclaiming".

```
17:01:29.884 [schedule] -titheSeedScheduleBlockNow 40: block 5CEDB10C-…-000000000001 seeded, weekday 6, in progress, 40m left. No session started by the seed.
17:01:30.310 [schedule] Scheduled block 5CEDB10C-…-000000000001 adopted as a session for 39m
```

### 2 · `2-home-beneath-cover.png` — EXPECTED
Relaunch, same seed, `-titheSeedHomeCoverHidden`; capture 1's session resumed by `reconcile()`.
**What I saw:** Home's active state over the editorial photograph — "Friday, Sep 18", monogram "T",
headline **"Protected until 5:40PM."**, hero **"38m"** with "remaining", a hairline cell reading
**"$25"** / "Future if ended early", then **"View terms"** and **"End early"**, and the five-tab bar.
**The two times:** session end **5:40 PM** (adopted 17:01:30 for 39m); seeded block end
**5:41:28 PM** (17:01:28 + 40m). One minute apart — concern 2 above.

### 3 · `3-end-early-unlock.png` — PARTIAL, a tooling finding
Reached by tapping "End early" at (251, 568) pt on the capture-2 state.
**What I saw:** gate 1 of the exit chain — hero **"37m"**, tracked micro label **"STILL YOURS"**,
headline **"What will you spend it on?"**, blue capsule **"Keep going"**, and **"Hold to step away"**.
The standing amount is named one gate further on (gate 3, `ExitConfirmScreen`); the hold needed to
advance was refused by the permission classifier. Nothing was confirmed and no consequence ran.

### 4 · `4-relaunch-after-block-consumed.png` — EXPECTED
Fresh install → `-titheSeedScheduleBlockNow 3` at 17:04:31 → adopted for 2m → left to complete
naturally → relaunch at 17:08:30 with the SAME argument, inside the same block.
**What I saw:** idle Home — "Friday, Sep 18", headline **"Decide where your attention goes."**,
sub-line "And what it's worth.", the blue capsule **"Start reclaiming"**, and beneath it **"2m"** /
"RECLAIMED THIS MONTH". The adopted scheduled session is on the record; the block was not adopted
a second time.

```
17:04:32.518 [schedule] -titheSeedScheduleBlockNow 3: block 5CEDB10C-…-000000000001 seeded, weekday 6, in progress, 3m left. No session started by the seed.
17:04:32.911 [schedule] Scheduled block 5CEDB10C-…-000000000001 adopted as a session for 2m
17:08:32.279 [schedule] -titheSeedScheduleBlockNow 3: block 5CEDB10C-…-000000000001 seeded, weekday 6, in progress, 3m left. No session started by the seed.
                        ← no "adopted as a session" line after this one
```
and the App Group, read out of the container's own plist:
`"tithe.schedule.5CEDB10C-0000-4000-8000-000000000001.consumedOn" => "2026-09-18"`.
**This is a real early-exit-equivalent, not a hand-set state:** the mark was written by `ingest`.
The session ended NATURALLY rather than early, which under the plan's own rule
(ledger B-6 / `ScheduleAdoption.leftEarly`) is the weaker of the two skips — the consumed-today mark
alone is what holds here, and that is exactly the rule the capture shows.

### 5 · `5-launch-mid-block-135.png` — EXPECTED
Fresh install, same seed, `xcrun simctl ui … content_size accessibility-extra-extra-extra-large`;
the app caps Dynamic Type at `.accessibility1` (≈135%).
**What I saw:** the same cover at the ceiling — **"EVENING"** nearly edge to edge, "Redirecting to
Future" wrapping to two lines, **"0:38"** and "left to reclaim" inside the dial, **"Stay focused"**
filling its capsule, **"Unlock options"** still on screen. Nothing clipped, nothing truncated.
Content size reset to `medium` afterwards (**verified-by-run**).

## Fixture byte-identity

Thirteen Home fixture nodes captured through `-titheScreen <node>` from the 25a8f1f build (a
detached worktree with its own DerivedData, removed afterwards — `git worktree list` now shows only
the repo and the pre-existing `.claude/worktrees` entry) and from this build, fresh install per
node. `task-4-logs/cmp.log`:

```
homeIdle: identical        homeFailure: identical     obOutstanding: identical
obDayTen: identical        homeActive: identical      homeSoon: identical
homeReclaimed: identical   obPending: identical       obVerified: identical
homeEmpty: identical       homeUnreadable: identical  homeActiveBound: identical
obLapsed: identical
```
13 / 13 byte-identical (**verified-by-run**).

## Test

`TitheTests/ScheduleSeedTests.swift` — 6 tests over the pure `window(minutesLeft:now:calendar:)`,
fixed gregorian calendar in America/New_York and fixed dates (2026-09-18, a Friday, weekday 6):
the weekday, start = now − 10m, end = now + minutesLeft, both ends on today, a window that would
start yesterday refused (00:05 and 00:09:59 nil, 00:10 not nil), a window that would end tomorrow
refused (23:40 + 40m nil, 23:40 + 19m not nil), a non-positive or > 1440 `minutesLeft` refused, and
the seeded window round-tripped through `ScheduleAdoption.candidate` / `.minutesToEnd` to prove the
seed and the shipping policy agree.

**Red-first, stated honestly:** the test file was written before `ScheduleSeed.swift` existed and
did not compile (no such symbol) — that is the red I have, and it is a compile failure rather than
a run failure. I did not additionally run a mutant; Task 4's brief asks for the one unit test, not
for the plan's per-pin mutant discipline, and the seed carries no production pin.

**Clamping, restated:** the brief said "say so and clamp". I refuse instead of clamping, and say so
in the log and in the seed's doc comment. A clamped window still produces a block, and a block that
is quietly not the one the argument asked for would have been photographed as if it were.

## Gates

- Whole scheme builds: **BUILD SUCCEEDED** (`task-4-logs/build.log`). Three warnings, all
  pre-existing and none in the files this task touched: `EditorialImageView.swift:57` (main-actor,
  Swift 6), the Crashlytics dSYM notice, and the Crashlytics run-script notice. **No new warnings.**
- Focused: `ScheduleSeedTests` + `ScheduleAdoptionTests` + `RedesignDesignLinterTests` +
  `HomeSeedTests` + `ModelContainerLoaderTests` — **52 executed, 0 failures**
  (`task-4-logs/focused.log`).
- Full iOS suite on an erased lane simulator: see the line below.

**Full suite** (`xcrun simctl erase` first, then `xcodebuild test`, whole scheme):
**2495 executed / 2491 passed / 0 failed / 4 skipped**, `** TEST SUCCEEDED **`.
`task-4-logs/full-suite.log:8043` (counts) and `:8053` (result).
Arithmetic: Task 3 closed at 2489; this task adds `ScheduleSeedTests`' 6; 2489 + 6 = **2495**.
The 4 skipped are the suite's standing four (unchanged since Task 0).

## Constraints held

- None of the never-edited files changed. `git status` at commit time:
  `Tithe.xcodeproj/project.pbxproj`, `Tithe/Services/ModelContainerLoader.swift` (modified),
  `Tithe/Debug/ScheduleSeed.swift`, `TitheTests/ScheduleSeedTests.swift` (new). `TitheApp.swift`
  untouched.
- No member-facing string, no production UI change, no `#if REDESIGN_ENABLED` site.
- No money moved, staged or simulated; the exit chain was stopped at gate 1. Sign in with Apple was
  never driven.
- `shots/` lives under the git-ignored `.superpowers/` and is not committed.
