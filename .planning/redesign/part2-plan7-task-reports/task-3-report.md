# Task 3 report — Suite, floor, ship check, the walk, the report, the registers

Other tabs plan (`.planning/plans/2026-09-13-redesign-other-tabs.md`), Part 2 plan 7, Task 3.
Branch `redesign-2026-09`, BASE `ea9a1fa`. Lane simulator `tithe-p3-sim`
(`21BBED78-8619-4DEC-863D-BC0822AC0764`), gate device `iPhone 17`
(`EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`), DerivedData `tithe-redesign-p3`.

## 1 · Full suite

`xcrun simctl shutdown all` then `xcrun simctl erase 21BBED78-…` first, then in the background:

```
xcodebuild test -project Tithe.xcodeproj -scheme Tithe \
  -destination 'id=21BBED78-8619-4DEC-863D-BC0822AC0764' \
  -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p3" \
  COMPILATION_CACHE_ENABLE_CACHING=NO \
  -resultBundlePath .../task-3-logs/full-suite.xcresult > .../task-3-logs/full-suite.log 2>&1
```

`xcrun xcresulttool get test-results summary --path
/Users/irelandmcgill/Tithe/.superpowers/sdd/2026-09-13-redesign-other-tabs/task-3-logs/full-suite.xcresult`:

| field | value |
|---|---|
| `result` | `Passed` |
| total | **2251** (2247 passed + 4 skipped) |
| `failedTests` | **0** |
| `expectedFailures` | 0 |
| device | `tithe-p3-sim`, iPhone 16 Pro, iOS 26.5, arm64 |

`** TEST SUCCEEDED **` in the log. No failure, so nothing had to be escalated and no test was
edited. `MoneyPathDigestPinTests` is green — the money-path gate's first automated proof on this
lane.

Logs (gitignored, they stay in the workspace):
`/Users/irelandmcgill/Tithe/.superpowers/sdd/2026-09-13-redesign-other-tabs/task-3-logs/full-suite.log`
and `.../task-3-logs/full-suite.xcresult`. Task 2's own logs stay at `.../task-2-logs/`.

## 2 · Floor

`scripts/ship-check.sh:74`, `MIN_IOS_TESTS=2207` → **`2251`**. Arithmetic, measured file by file
(`grep -c '    func test'` at `46204a7` vs the final tree):

| file | before | after | delta |
|---|---|---|---|
| `TitheTests/MoneyPathDigestPinTests.swift` | (absent) | 1 | +1 |
| `TitheTests/RedesignObligationFlowPinTests.swift` | 11 | 13 | +2 |
| `TitheTests/RedesignTabsMappingTests.swift` | (absent) | 28 | +28 |
| `TitheTests/RedesignTabsFlowPinTests.swift` | (absent) | 13 | +13 |
| `TitheTests/RedesignHomeFlowPinTests.swift` | 3 | 3 | 0 (a count literal changed, no function) |

2207 + 44 = **2251**, matching the measured total exactly. History entry appended to
`scripts/ship-check-history.md` in the same commit, as that file's own rule requires.

## 3 · Ship check

`xcrun simctl shutdown all` + `xcrun simctl erase EA1F7DA0-…` (the default gate device), then
`bash scripts/ship-check.sh` with no environment overrides, in the background with a log at
`.../task-3-logs/ship-check.log`.

**VERDICT: PASS — automated invariants hold.**

- iOS, verbatim: `Executed 2251 tests, with 4 tests skipped and 0 failures (0 unexpected) in
  28.522 (29.400) seconds`
- Backend: `Test Suites: 9 passed, 9 total` / `Tests: 104 passed, 104 total`
- Release build: clean
- Amount-clamp literals: verified

(The log also carries CoreData "Sandbox access to file-write-create denied" lines from the app
group container on the freshly erased gate device — pre-existing noise on this gate, not a failure;
the run's own summary lines are the ones above.)

## 4 · The live walk — the retake cover, and the audit card by scroll

The review asked for it: the retake cover had never been exercised on a device. Build from
`$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p3/Build/Products/Debug-iphonesimulator/Tithe.app`,
fresh install on the lane simulator (terminate → uninstall → install), status bar overridden to
9:41, `SIMCTL_CHILD_TITHE_SESSION_PHASE=idle` throughout — the launch shape
`scratchpad/lane-tools/capture-tabs.sh` uses. Shots in
`$DROP/build/shots/` (`$DROP` =
`/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`).

**Two launches, because the seeded arm does not scroll.** `-titheSeedTab clarNormal` renders
`seededScreen()` (`showsTabBar: true, respectsBottomInset: false`) — the fixture-shaped, clipped
arm, so the audit card is below its fold, exactly as Task 2 reported (`_walk-seeded-clarNormal.png`:
the record card, the two stat tiles, the Worthy Habits card, then the node's own bar). The seeded
rows are written on that launch and persist; launching again on the same install with
`-titheTab clarNormal` (no seed; `TabSeed.restoreSeededLedgerIfPresent()` touches only
`clarUnread`'s sentinel) renders the **in-shell arm**, which has scrolled since fix round 1.

| capture | what it shows |
|---|---|
| `_walk-seeded-clarNormal.png` | the seeded, clipped arm — audit card below the fold (the state Task 2 described) |
| `_walk-live-clarNormal-top.png` | the live in-shell arm at rest under the shipped iOS 26 floating bar; the insight line is already visible behind the bar, so there is content below the fold |
| `clarNormal-live-scrolled.png` | **scrolled with two drags:** the weekday bars (S and M real, five blank tracks), the two stat tiles, the Worthy Habits card, the live insight **"Sundays are your most focused day."** (`PatternsEngine.weekdayPatternCopy()` — not a fixture string), and **The Audit** card complete: "Retake", "Where it goes — Instagram, TikTok", "What matters — More sleep, Less scrolling", "Taken 15 August". The card rests fully above the shipped bar. Closes Task 2's concern 1 as evidence. |
| `clarNormal-retake-cover.png` | tapping "Retake" presents the SHIPPED `AuditRetakeView` full-screen cover (G21): "Which platforms compete for your attention?", "Select the ones you use most.", eight platform pills, a disabled CONTINUE, an X. Shipped light-blue chrome inside an otherwise redesigned dark surface, and **nothing pre-selected** although the stored audit names Instagram and TikTok (the shipped retake's own behaviour). |
| `clarNormal-retake-dismissed.png` | X returns to the same scrolled position, audit card intact, "Taken 15 August" unchanged — the cover's `onDisappear { reload() }` re-read the store and found the same result. |

Nothing was submitted. The Sign in with Apple gate was never driven; no money surface was touched.
The scrolled shots also show the **top edge**: content passes under the status bar and the Dynamic
Island with no scrim — FD-44's posture, now extended to the tabs in the register.

## 5 · Documents edited

| file | change |
|---|---|
| `.planning/redesign/part2-plan7-report.md` | **NEW.** Plan 6's eight sections: Outcome; the nine-node table (fixture-vs-reference, seeded-vs-fixture, what the seeded shot shows); Live walks (Task 2's four plus §4's); Gap Audit disposition G1 to G23; Rulings, session rulings (R-a to R-f, the scroll ruling, the model-availability ruling, the top-edge ruling) and every pin with its named mutant; Suite, floor, ship check; Commits on the lane; Carried items with owners. |
| `.planning/FOUNDER-OPEN-DECISIONS.md` | FD-45 to FD-52 appended in the file's row format from the plan's own proposal text, each evidence column naming a file or a capture; **FD-53** added (the AUGUST scope chip and the Time lens are node literals now on a live surface — ruling T6 was made for a fixture); a dated extension added to FD-44's row (the tabs share the posture). Also a dated **filing correction**: FD-34 to FD-53 are OPEN but sit under the "Resolved (dated)" heading, appended there by successive sessions — recorded, not silently re-sorted. |
| `.planning/redesign/must-fix-before-c7.md` | item 23 → **DONE (commit `2259fc2`, plan 7 Task 0)** in the file's DONE format (items 17 to 20's shape), naming the pin `MoneyPathDigestPinTests.test_everyMoneyPathFileMatchesItsPinnedDigest`, its mutant, and where the digests are regenerated. |
| `.planning/STATUS.md` | stamp line dated 2026-09-14; a "What changed on 2026-09-14" paragraph; Tests row floor 2207 → **2251**; Feature state **59 of 100 wired** (50 + 9) with Other tabs dropped from "Sections left to wire" (Worthy Habits (22), Settings (6) remain); gate 1's plan 7 sentence carries the outcome (report path, suite 2251/0, floor, FD-45 to FD-53, must-fix 23 closed); "Do next" 1 carries FD-45 to FD-53, "Eng, next" → **Worthy Habits**; the must-fix open count corrected 10 → **12**, dated and visible. |
| `.planning/.continue-here.md` | a new stamp block at the top: plan 7 closed, what landed task by task, the numbers, the walk, the registers, Worthy Habits next (plan to write). |
| `scripts/ship-check.sh` | `MIN_IOS_TESTS` 2207 → 2251 (`:74`). |
| `scripts/ship-check-history.md` | the 2026-09-14 entry with the per-file arithmetic and both measurements. |
| `TitheTests/RedesignTabsFlowPinTests.swift` | `:39-41` doc comment corrected: it said "six … nine" (raw-match numbers) while the pin has asserted **8** since fix round 1 moved the count onto comment-stripped source. Dated correction note kept beside it. |
| `.superpowers/…/task-2-report.md` | dated correction (2026-09-14, from the re-review): the `TabSeed.sessionFixtures()` `firstWeekday` override is **inert** — that fixture was already Sunday-anchored — so the report's claim that it changes the seeded week on a Monday-first device overstated it; the load-bearing override is `RedesignClarityTab.weekTotals`, which is what the pin covers. |
| `.superpowers/…/progress.md` | four Task 3 lines (suite, walk, registers, complete). |

## 6 · Archive

`.planning/redesign/part2-plan7-task-reports/` (plan 6's layout):

- `sdd-ledger.md` (a copy of `progress.md`)
- `task-0-report.md`, `task-1-report.md`, `task-2-report.md`, `task-3-report.md`

`task-2-logs/` and `task-3-logs/` stay in the SDD workspace (gitignored); their paths are named in
§1, §3 and in the plan report's §6.

## 7 · Concerns

1. **The shipped retake cover is shipped chrome inside a redesigned surface** (§4). Same class as
   must-fix 4's revoked-member gate. Recorded in the plan report's §8 rather than registered as a
   new FD, because G21 routes to the shipped surface deliberately and the retake flow sits in
   Worthy Habits' neighbourhood — worth a founder look when that plan is written.
2. **The seeded arm cannot show anything below the fold.** Every at-rest capture of `clarNormal`
   (fixture, seeded, and the reference PNG) stops above the audit card; only a driven scroll on the
   live arm reaches it. Any future acceptance that depends on the card's content needs a scrolled
   capture, not a seeded one.
3. **The FOUNDER-OPEN-DECISIONS filing defect** (§5) is recorded, not fixed: twenty open rows sit
   under a "Resolved" heading. A reader who trusts the headings would read FD-34 to FD-53 as
   settled. A tidy pass is owed.
4. **FD-11 band attribution** remains outstanding on eight fixture shots, unchanged by this plan
   and not introduced by it.
