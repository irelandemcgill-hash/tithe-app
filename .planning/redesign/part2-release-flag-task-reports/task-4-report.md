# Task 4 report — gates, registers, the runsheet leg, dated corrections (close-out)

Base: `517e916`. Final commit this task: `697aa8b` (gate/floor) + docs commit(s) that follow it.
Scope: gates and documents only — no Swift source, no test, no pbxproj, no backend code touched.

## A. Gates

### iOS suite (lane sim `21BBED78-8619-4DEC-863D-BC0822AC0764`, erased first, DerivedData
`tithe-redesign-p3`)

**Executed 2568 tests, with 4 tests skipped and 0 failures (0 unexpected) in 43.413 (44.458)
seconds.** `TEST SUCCEEDED`.
Log: `.superpowers/sdd/2026-09-19-redesign-flag-release/task-4-logs/full.log:9105-9106`.
Expected per the brief: 2568. **Measured = expected, first computation, no reconciliation needed.**

### Backend

`cd backend/functions && npm test --silent`: `Test Suites: 9 passed, 9 total` / `Tests: 122 passed,
122 total`. Expected 122/0 — matches.

### Floor arithmetic (base 2548, `d4ed3f8`)

Method: `git grep -c "func test" <rev> -- TitheTests`, summed per revision, diffed against the
previous revision in the commit chain `d4ed3f8..517e916`. This is a `func test` LINE count, not the
xctest executed count — it over-counts slightly in absolute terms (2554 at `d4ed3f8` vs the
executed floor of 2548) because it also matches non-`XCTestCase` helper methods named `testX`; only
the deltas are used.

| commit | grep count | delta | contributor |
|---|---|---|---|
| `d4ed3f8` | 2554 | — | base |
| `e5e2b66` | 2555 | +1 | flag flip |
| `48d2a89` | 2556 | +1 | P-48 shield line |
| `b82c614` | 2563 | +7 | FD-123(a) |
| `e826538` | 2564 | +1 | text ceiling |
| `ef24b7c` | 2568 | +4 | FD-123(c) |
| `47f6f83` | 2575 | +7 | FD-123(b) |
| `819dda5` | 2575 | +0 | P-49 |
| `4093eaf` | 2574 | −1 | sign-in |
| `000d6d4` | 2574 | +0 | docs only |
| `517e916` | 2574 | +0 | docs only |

`2548 + 1 + 1 + 7 + 1 + 4 + 7 + 0 − 1 = 2568.` Matches the measured executed total exactly.

**FD-123(a) verification (brief's specific ask):** `git show --stat b82c614` shows
`TitheTests/WitnessRuleTests.swift | 81 +++++++++++++++++++++++++++++++++++++-- ... 78 insertions,
3 deletions`. `grep -c "func test"` on that one file: before (`48d2a89`) 21, after (`b82c614`) 28,
delta +7. `git diff 48d2a89 b82c614 -- TitheTests/WitnessRuleTests.swift | grep -E "^[+-].*func
test"` shows exactly 8 added functions and 1 removed function
(`testACreditBeforeTheObligationExistedNeverSettles` → superseded by
`testACreditDatedBeforeTheGraceFloorNeverSettles` and seven siblings), matching "8 added, 1
replaced" verbatim.

**FD-123(c) / FD-123(b) split:** `git diff e826538 ef24b7c -- TitheTests` shows 4 new functions in
`WitnessCheckServiceTests.swift` (FD-123(c)); `git diff ef24b7c 47f6f83 -- TitheTests` shows 7 new
functions in `ObligationPolicyTests.swift` (FD-123(b)). Together +11, as the brief expected.

**Sign-in −1 net:** `git diff 819dda5 4093eaf -- TitheTests` touches
`OnboardingFinalScreensPinTests.swift` (net 0: `testSignInPanelPrimaryCTAIsStillANoOp` removed,
`test_theSignInPanelDrawsNoControlThatDoesNothing` added, 1-for-1) and
`RedesignDesignLinterTests.swift` (net −1: `testTheOnlySub44InteractiveControlCarriesAnExpandedHitRegion`
removed, Rule 6's only subject, nothing added). Net across both files: −1.

Committed: `697aa8b` (`chore(gate): floor 2548 → 2568 …`), touching `scripts/ship-check.sh`
(`MIN_IOS_TESTS=2568`) and `scripts/ship-check-history.md` (full table, in the same commit).

### Ship check

`xcrun simctl shutdown all`; erased `EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`; `bash
scripts/ship-check.sh`, teed to
`.superpowers/sdd/2026-09-19-redesign-flag-release/task-4-logs/ship-check.log`.

```
=== iOS tests (iPhone 17) ===
	 Executed 2568 tests, with 4 tests skipped and 0 failures (0 unexpected) in 43.567 (44.679) seconds
=== Backend tests ===
Tests:       122 passed, 122 total
=== Release build ===
(no error: lines)
=== Amount clamp literals ===
(no hits)
=== VERDICT ===
PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.
```

## B. Documents — every edit, with location and what changed

1. **`.planning/plans/2026-09-19-redesign-flag-release.md`** — added a dated correction block
   after the "Decisions this plan needs from the founder" table. First sentence: "**CORRECTED
   2026-09-19, Task 4 close-out.**" Last sentence: "The kill-switch's filter reaching the redesign
   choosers remains open, carried in `FOUNDER-OPEN-DECISIONS.md`'s new 'Carried from the
   Release-flag plan' row." Content: D-R1(a)'s premise ("the two choosers become correct by the
   value they were always meant to read") is false — verified by `grep -rn "savingsEnabled"
   Tithe/`, which returns only `LaunchConfigService.swift`, `Screen6_Redirect.swift:35`,
   `Screen6_Redirect.swift:280`.

2. **`.planning/audits/2026-09-18-launch-critical-path.md`** — two row-level appends.
   - Flag-sites row (`:11`): appended the brief's verbatim correction text plus a re-verification
     note. Grep: `grep -c "#if REDESIGN_ENABLED" Tithe/TitheApp.swift` = 9 (raw source, includes the
     comment at `:794`); `grep -n "#if REDESIGN_ENABLED" Tithe/TitheApp.swift` shows 8 real
     directives (`510, 584, 666, 679, 693, 814, 884, 952`) plus the comment line 794; HomeView.swift
     = 21; SessionSetupView.swift = 3; total 32.
   - §1 correction row (`:12`): confirmed by reading `RedesignOnboardingContainerView.swift:144-146,
     175-177` — found STALE, not merely re-quoted. Current code: lines 158-162 and 187-191 render
     `liveLinkAccountsFlow`/`livePaywall` unconditionally outside `#if DEBUG`, not
     `Screen9B_LinkAccounts()`/`Screen13_Paywall()` as the row claims (those names now appear only
     in comments at `:23, :40, :174`). Marked stale, dated 2026-09-19, in place.

3. **`.planning/redesign/must-fix-before-c7.md`** — one dated note block added at the top, first
   sentence "**DATED NOTE, 2026-09-19 (Release-flag plan Task 4 close-out).**", last sentence
   states the other 12 open items are unchanged by this plan (not re-walked this session). No other
   line in the file touched — items 4/6-9/12-16/21-22 are exactly as they were.

4. **`.planning/QA-RUNSHEET-BUILD29.md`** — appended Leg I after Leg H, before "What to send back".
   Built richer than the brief's own short draft, per the controller's explicit instructions in
   this session: preconditions as five checkboxes (Release scheme, `savingsEnabled=true`, backend
   deploy state with the "expected no match until deployed" caveat, harmless shielded app, Plaid
   production), 15 numbered steps each with "what success looks like," sourced from
   `.planning/redesign/release-flag-walk/MANIFEST.md`'s "For the founder's hardware walk" section
   (17 steps) folded together with the five same-day money-path landings (P-48's shield line,
   FD-123's transfer flow, the text ceiling, the sign-in fix, Settings re-link). Every citation
   verified: `Transfer pending` at `CopyBank.swift:423`/`ObPendingScreen.swift:147`; "only a Savings
   card offered" at `LinkAccountsPolicy.swift:21-22`; the shield line at `ShieldCopy.swift:92-94`.

5. **`.planning/SPEC-DELTA-REGISTER-2026-08-11.md`** — appended §T addendum 9 after addendum 8.
   First sentence: "The flag flip itself landed at `e5e2b66`…" Last sentence: "None of the
   backend-side fixes (`b82c614`, `ef24b7c`, `47f6f83`) are deployed; the backend a member's app
   talks to today still runs the pre-fix `witnessRule.js`." Records D-R1 (RULED and CONVERTED, with
   the same false-premise correction as item 1), D-R2 (FOLLOWED), D-R3 (UNCHANGED), D-R4 (NOT
   ACTED ON, still open).

6. **`TITHE.md`** — two blockquote corrections inside "The three destinations" section (kept the
   original "Dark at launch"/"does not exist yet" text, per CLAUDE.md's never-silent-edit rule).
   First correction block starts "**CORRECTED 2026-09-19 (Release-flag plan Task 4 close-out).**",
   covers three reasons Future is now live (the flag flip, the live link/paywall bridges, the
   witness-rule fixes), each cited: `ForkScreen.swift:109-121`, `RedesignOnboardingContainerView.swift:141-162,177-191`,
   `RedesignFulfillFlow.swift:94-111`, `ConsequenceService.swift:191-207`,
   `Tithe/Services/WitnessCheckService.swift`, `backend/functions/witnessRule.js:29,48,88-89`,
   `Tithe/Services/ObligationPolicy.swift:104`. Second block adds the text-ceiling fact
   (`TitheApp.swift:1321`) and ends with "What is still true, stated plainly" — the kill-switch's
   real scope, the sandbox/not-deployed state, and "the App Store build has never been walked past
   sign-in."

7. **`.planning/STATUS.md`** — edited in place (no new doc). New top blockquote paragraph marked
   "2026-09-19, LATEST"; `Last updated` line updated; four-facts table's Build/Backend/Tests/Feature
   state rows rewritten with the flip, floor, deploy state, and the §1 R14/R15 unreachability
   correction (`TitheApp.swift:573`, `HabitsService.swift:125`, `RedesignHabitsMapping.swift`
   resolver); gates table row 1 prefixed with the B-reduced/flag-on state and what remains inside
   it; "Do next" section given a new item 0 with the founder's queue verbatim from this session's
   instructions, old item 0 renumbered to item 1 and marked unchanged.

8. **`.planning/.continue-here.md`** — frontmatter updated (`task: 4`, `total_tasks: 4`,
   `last_updated`, `as_of: 697aa8b`); new top paragraph marked "2026-09-19, LAST" with the same
   content as the STATUS.md entry, condensed for the handoff format, ending with "Not yet true
   anywhere but this Mac."

9. **`.planning/FOUNDER-OPEN-DECISIONS.md`** — five edits:
   - FD-121(a): verified already CLOSED (commit `cbf7584`, P-48) — no edit needed, confirmed by
     reading the existing row text.
   - FD-122: appended an "UPDATED 2026-09-19 (later)" note recording "drop Identity" and the staged,
     not-converted proposal.
   - FD-123: prefixed a "STATUS, 2026-09-19, Task 4 close-out" block marking (a)/(b)/(c) CONVERTED,
     NONE DEPLOYED, and naming the three still-open items (kill-switch filter, `WitnessRule.swift`
     digest pin, "Confirm on my word" placement).
   - FD-124: (a) corrected in place — the commit reference was the worktree commit (`aa9e7ac`), now
     corrected to the lane commits that actually landed (`4093eaf`+`000d6d4`+`517e916`); (b) marked
     CLOSED with commit `e826538` (was unmarked before this close-out).
   - New row **FD-125**, "Carried from the Release-flag plan, 2026-09-19" — six lettered items, each
     grep-verified: (a) Rule 6 deleted (`RedesignDesignLinterTests.swift:308-313`, comment only
     remains); (b) `TitheAccessibilitySizeFallback.swift`'s `isAccessibilitySize` branches
     unreachable under the `.large` ceiling; (c) `createDwollaFundingSource` zero callers
     (`BankConnectionService.swift:432-435`, confirmed by `grep -rn` outside `TitheTests`); (d) the
     Release app's silent subsystem log, re-confirmed from the MANIFEST's own capture; (e) the D-B2
     plan and FD-D-B2-a; (f) the token-migration plan's paused/re-capture state.

10. **`.planning/redesign/part2-release-flag-report.md`** — new founder-facing report, modelled on
    `part2-scheduled-blocks-report.md`'s structure (What landed / Gates / What the reviews caught /
    Carried to the founder / Not yet true on hardware / Next).

11. **Archive** — `progress.md`, `task-1-report.md`, `task-2-report.md`, `conversion-gates-report.md`
    copied from the workspace into `.planning/redesign/part2-release-flag-task-reports/`, stated
    as-of `697aa8b` (no `task-3-report.md` exists in the workspace; Task 3's record is
    `.planning/redesign/release-flag-walk/MANIFEST.md`, already tracked, not duplicated here).

## What I could not do / did not do

- Did not re-walk or re-verify the 12 still-open items in `must-fix-before-c7.md` — out of scope
  per the brief's own instruction ("unchanged by this plan").
- Did not build an App Store-signed archive — outside this task's gates/documents-only scope, and
  outside a controlled release-signing step an agent should not take unattended.
- Did not deploy anything, touch money-path logic, or run/simulate money movement.
- Did not push the branch (explicit instruction: never push).
