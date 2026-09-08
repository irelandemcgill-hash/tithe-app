# Final-fix-wave report: appSelection two-state (Part 2 plan 1a)

Whole-branch final review (fable) against `b872d96..3a0a84f` found 2 Critical, 5 Important, 7
Minor. This is the single fix wave that addressed all of them, in the worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09`, starting
HEAD `3a0a84f`. Lane: `UDID=A4A9C095-2498-4583-8DB7-53A7713106F0`,
`DD=$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a`,
`DROP=/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`.

## C1 (Critical) — state-dependent footnote clearance and head metrics

**File:** `Tithe/Screens/Redesign/AppSelectionScreen.swift`.

**Root cause.** `Tithe Prototype.dc.html:766`'s `stmt` derivation
(`!!d.statement || (dark && !hasBlock && !!d.headline)`) computes TRUE for the `.choose` case
(no `choices`/`rows`/any of the nine `hasBlock` blocks) and FALSE for `.set` (its two `rows`
make `hasBlock` true). `:868-873` gates four things on that flag: `headGap` (16/11), the sub's
line-box (`.subLargeStatement`/`.subLarge`, 1.5/1.45 lead), the sub's measure
(`.statement`/`.standard`, 30ch/33ch), and — not previously implemented — the headline's own
font/color (`isStatement`/`isTitle` at `:127-132`: 38pt `statementHeadline`/`statementInk` vs
34pt `headlineBold`/`creamInk`). The screen used the non-statement branch for BOTH states. The
CTA-clearance constant (`Metrics.footnoteToCTA`, was a single 130pt value) also needed to be
state-dependent: `.choose`'s CTA block is one 58pt pill; `.set`'s is a 58pt pill + 8pt gap + a
44pt quiet button (110pt), plus `ctaPad` (0 vs 20) from the same `stmt` flag.

**Fix.** `head` is now `@ViewBuilder` and branches on `state == .choose`: `.choose` gets
`headGapStatement` (16), `TitheTypography.statementHeadline`/`TitheColors.statementInk`/
`.titheLineBox(.statementHeadline)` for the headline, and `.titheLineBox(.subLargeStatement)` +
`TitheSubMeasure.statement.points` for the sub; `.set` keeps the prior `headGap` (11),
`headlineBold`/`creamInk`, `.subLarge`, `.standard`. `Metrics.footnoteToCTA(for:)` returns 79
(`.choose`) / 152 (`.set`), replacing the single 130 constant.

**Landmark measurements** (row-band pixel scan: footnote-text-bottom to pill-top; PIL,
`python3 -c "from PIL import Image"`; reference PNGs @2x native, build PNGs @3x, both converted
to points):

| node | reference gap | build BEFORE fix | build AFTER fix | Δ after fix |
|---|---|---|---|---|
| `appSelection` (.choose) | 25.0pt | 75.33pt | 24.33pt | 0.67pt |
| `appSelectionSet` (.set) | 47.5pt | 25.33pt | 47.33pt | 0.17pt |

(The review's own numbers, 24.5pt/47pt reference and 75pt/25pt build, match these within the
scan's own ±0.5pt granularity — same methodology, independently reproduced.)

**Headline size** (row-band ink-height, same string "What gets shielded." in both states):
reference `appSelection` (choose) 33pt vs `appSelectionSet` (set) 29pt — a ~14% difference
tracking 38pt/34pt; build BEFORE fix measured 29.33pt for `.choose` (wrong, matched `.set`'s
34pt treatment); build AFTER fix measures 34pt (statement treatment engaged) — see the
type-level doc comment in `AppSelectionScreen.swift` for the full citation trail.

**Captures re-run, both nodes, both routes, on the rebuilt Debug binary**
(`SHA256(Tithe.app/Tithe) = 614919e14292223ec739f39dc4f684a1cdd93d82b364205184a817ef0948ab1f`):

| node | fixture % (compare.mjs) | fixture vs seeded (`cmp`) |
|---|---|---|
| `appSelection` | 2.33% → **1.47%** | byte-identical |
| `appSelectionSet` | 1.63% → **1.62%** | byte-identical |

Both diff images (`build/diff/appSelection.png`, `build/diff/appSelectionSet.png`) re-inspected
after the fix: only per-glyph kerning/antialiasing drift widening toward the end of each text
run remains; solid shapes (pill, record cells, quiet button, progress bar) align cleanly; no
isolated layout band. `part2-plan1a-report.md` §2 and `task-2-report.md` (outside git, dated
correction appended) both corrected — the original "uniform glyph-edge antialiasing … no
isolated layout band" sentence was wrong; a real, isolated, measured footnote displacement
existed and is now closed.

**Founder-packet composites** (side-by-side reference | build, and a before/after of the choose
state), built with PIL:
- `/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/part2-plan1a/appSelection-ref-vs-build.png`
- `/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/part2-plan1a/appSelectionSet-ref-vs-build.png`
- `/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/part2-plan1a/appSelection-footnote-before-after.png`
  (BEFORE captured from the pre-fix binary before any code changed this session, copied aside
  first; AFTER from the final rebuilt binary.)

## C2 (Critical) — persist-gate parity claim corrected

**Files:** `.planning/redesign/part2-plan1a-report.md` §1, §6.

`Screen8_AppSelection.appCount` (`Screen8_AppSelection.swift:49-53`) counts
`applicationTokens.count + categoryTokens.count + webDomainTokens.count` and shows its
post-picker state on any non-zero total. `RedesignAppSelectionFlow.state(for:)` keys `.set` off
`BlockedApps.hasSomethingToShield(_:)` (application/category tokens only, web domains
deliberately excluded — ruling P4, unchanged by this wave) — the SAME predicate the shipped
reader `BlockedApps.persistedSelection` and the session-start gate use. §1 and §6 now state this
exact divergence, citing both files, instead of claiming parity.

## I1 (Important) — mutants for three previously mutant-free pins

**File:** `TitheTests/RedesignAppSelectionFlowTests.swift`. Baseline SHA256 of
`RedesignAppSelectionFlow.swift` before/after every mutant:
`ffdc6817d64593f367b4270f7740e11b509dd5c0cf504431743e15bd6f9afcb0` (unchanged — every mutant
below was applied, tested, and reverted with the shasum re-verified before moving to the next).

1. **`test_emptySelectionIsTheChooseState`.** Mutant: flipped `guard
   BlockedApps.hasSomethingToShield(s) else { return .choose }` to
   `guard !BlockedApps.hasSomethingToShield(s) else { return .choose }`. Result: FAILED as
   expected — `XCTAssertEqual failed: ("set(apps: 0, categories: 0)") is not equal to
   ("choose")`. Restored, shasum-verified.
2. **`test_upgradeIsIdentityWhenAlreadyTrue`.** Mutant: removed the early-return guard from
   `upgradedToEntireCategory` so it always rebuilds. Result: **did NOT fail** —
   `FamilyActivitySelection` has structural `Equatable`, and a fresh rebuild from an
   already-true, empty-token input is structurally equal to the original, so the runtime
   assertion cannot distinguish "returned the same instance" from "built an equal one anyway"
   (the same "tokens cannot be minted in a test" limitation
   `test_setStateUsesTheShippedShieldPredicate` already documents for a different function).
   **Closed with a new source pin**, `test_upgradeIsIdentityGuardIsPresentInSource`, asserting
   the literal guard text is present in the source; re-ran the same mutant against the new pin
   — FAILED as expected (`could not... ` no — actual message: `XCTAssertTrue failed -
   upgradedToEntireCategory must early-return the SAME instance when includeEntireCategory is
   already true`). Restored, shasum-verified.
3. **`test_encodeRoundTripsThroughTheShippedCodecAndKeepsTheFlag`.** Mutant: swapped
   `JSONEncoder()` for `PropertyListEncoder()` in `encode`. Result: FAILED as expected — decode
   threw `dataCorrupted(... "The given data was not valid JSON.")`. `test_persistsUnderTheShippedKeyOnly`
   (unaffected by `encode`) correctly still passed in the same run. Restored, shasum-verified.

## I2 (Important, ruling P6) — simulator escape hatch

**Files:** `Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift`,
`TitheTests/RedesignAppSelectionFlowTests.swift`.

Added `#if targetEnvironment(simulator) ... .onChange(of: isPickerPresented) { _, isShowing in
if !isShowing && Self.state(for: selection) == .choose { onComplete() } } #endif`, mirroring
`Screen8_AppSelection.swift:36-48`'s own pattern. Nothing is persisted (persistence only runs
from the pre-existing `onChange(of: selection)`, which never fires for an unchanged selection)
and no fake counts are shown (`displayState` still reads the real `.choose` state up to the
moment `onComplete()` navigates away).

New source pin: `test_simulatorEscapeHatchStaysInsideTheSimulatorFence` — asserts the text
between the `#if targetEnvironment(simulator)` / `#endif` fence contains both
`.onChange(of: isPickerPresented)` and `onComplete()`, and that exactly one
`.onChange(of: isPickerPresented)` exists in the file. Mutant: moved the entire hatch (fence and
all) outside the `#if`/`#endif`. Result: FAILED as expected — `could not locate the #if
targetEnvironment(simulator) / #endif fence in RedesignAppSelectionFlow.swift`. Restored,
shasum-verified.

## I4 (Important) — comment-fragile banned-token scan

**File:** `TitheTests/AppSelectionScreenPinTests.swift`. Added a `codeOnly(_:)` helper (same
technique `OnboardingFinalScreensPinTests.codeOnly` already established: strip everything from
the first `//` on each line) and run the banned-token split against `codeOnly(s)` instead of the
raw file. Verified both directions:
- Mutant (a): added `// mutant probe (I4, temporary): an unbalanced quote in a comment — say "hi`
  after the file's last `#Preview`. Result: PASSED (correctly ignored — the unbalanced quote and
  the em dash are both inside a stripped comment). Restored, shasum-verified
  (`4407835d19100c95f6b068fa5110eebf58266bf757e4da36e6150346e9765301`).
- Mutant (b): added `private enum I4MutantProbe { static let bannedWordInARealStringLiteral =
  "streak" }` as real code. Result: FAILED as expected — `XCTAssertFalse failed - banned token
  in a string literal: streak`. Restored, shasum-verified (same hash as above).

## I5 (Important) — ruling wording and rulings block

`.planning/redesign/part2-plan1a-report.md` §5's two-mechanism claim ("Chromium font hinting"
vs "PNG-encoding, not pixel-level") replaced with the amended ruling P2's wording (change not
measurable by the gate as configured; pre-edit bytes unrecoverable; `reference/` backed up
before future regeneration). Both fenced ruling blocks in the report (§5's "Ruling P2 and P3"
block and §10's full rulings block) now carry the amended P2 plus P6/P7/P8 verbatim from the
ledger (`.superpowers/sdd/2026-09-08-redesign-appselection-two-state/progress.md`); P1/P3/P4/P5
kept byte-identical.

## Minors folded in

- `TitheTests/DebugScreenRouterPinTests.swift:111,116`: MARK header and
  `testScreenNodeCoversAllNinetyNineHandoffIds` renamed to `testScreenNodeCoversAllOneHundredHandoffIds`
  with a dated correction note. No assertion changed.
- `RedesignAppSelectionFlow.swift:104-105`: picker-copy cross-reference now cites
  `AppSelectionScreen.Copy.headline` / `AppSelectionScreen.Copy.chooseFootnote` by symbol, not
  by line number.
- `part2-plan1a-report.md` §3: added the picker-footer-not-verified note (below the fold in the
  simulator screenshot cited there).
- `part2-plan1a-report.md` §9: added the back-navigation-order divergence (prototype's own
  `appSelectionSet` → `appSelection` back-arrow vs the app's one-screen `permissions` back) and
  the dead `s.apps`/`appsCount`/`appsLabel` designer note.
- `part2-plan1a-report.md` §8: relabeled "for register §P", naming I3 (emptied picker leaves
  the stale record — founder decision) and I2 (hatch added under P6, named here per the
  assignment's own framing even though the code already landed).

## Verification

**Focused runs** (unique `-resultBundlePath` each, `xcresulttool get test-results summary`):
`AppSelectionScreenPinTests` + `RedesignAppSelectionFlowTests` + `DebugScreenRouterPinTests` —
**27 passed, 0 failed, 27 total**.

**Builds.** Debug (`xcodebuild build -configuration Debug -destination "id=$UDID"`):
`** BUILD SUCCEEDED **`. Release (`xcodebuild build -configuration Release -destination
'generic/platform=iOS Simulator'`): `** BUILD SUCCEEDED **`.

**Binary shasum.** Installed Debug build to `A4A9C095-2498-4583-8DB7-53A7713106F0`:
`SHA256(Tithe.app/Tithe) = 614919e14292223ec739f39dc4f684a1cdd93d82b364205184a817ef0948ab1f`.

**Captures.** Status bar overridden (9:41, wifi 3 bars, cellular 4 bars, charged, 100%).
Onboarding-complete flag cleared and `tithe.session.blockedAppsData` deleted before the seeded
choose-state capture. Fixture route (`-titheScreen appSelection|appSelectionSet`) vs seeded
route (`-titheSeedOnboarding appSelection` / `-titheSeedOnboarding appSelection
-titheSeedAppSelectionSet 4,1`): `cmp` reported byte-identical for both nodes (exit 0).
`compare.mjs`: `appSelection` 1.47%, `appSelectionSet` 1.62%, both pass (≤ 2.5% text tier);
both re-attributed to per-glyph kerning drift only, no layout band (see C1 above).

**Full suite.** `xcodebuild test -scheme Tithe -destination
id=A4A9C095-2498-4583-8DB7-53A7713106F0`, DerivedData `tithe-redesign-p2a`:
**1915 total (1911 passed, 4 skipped, 0 failed)**. Floor `scripts/ship-check.sh`
`MIN_IOS_TESTS`: 1913 → 1915 (+2: `test_simulatorEscapeHatchStaysInsideTheSimulatorFence`,
`test_upgradeIsIdentityGuardIsPresentInSource`), history entry appended to
`scripts/ship-check-history.md` in the same lane format.

**Ship-check.** `TITHE_SIM=tithe-p2a-sim bash scripts/ship-check.sh`: real exit code **0**
(iOS 1915/4/0, backend 104/104, Release build OK, amount-clamp literals OK, VERDICT PASS).

## Commits

1. `f105c32`: `fix(redesign): appSelection final-review wave — state-dependent footnote
   clearance, simulator hatch (P6), pin hardening, missing mutants` — code and tests.
2. `0af6eb4`: `chore(gate): bump iOS test floor 1913 -> 1915 (Part 2 plan 1a final-review
   wave, +2)` — `scripts/ship-check.sh` and `scripts/ship-check-history.md` only.
3. This report's own commit: `docs(redesign): Part 2 plan 1a report after the final-review
   wave` — the report.

## Concerns

- I1's second mutant (`upgradedToEntireCategory` "always rebuild") did not fail the original
  runtime test — a real, inherent limitation of testing a structurally-`Equatable` value type
  with only empty-token fixtures (this environment cannot mint real `FamilyActivityToken`
  values). Closed with a source pin instead of a stronger runtime assertion, since no stronger
  runtime assertion is possible here. Flagged for whoever next touches this file: the same
  limitation will recur for any future pure helper on `FamilyActivitySelection` whose only
  test-visible inputs are empty.
- The `.choose` headline font/color fix (38pt `statementHeadline`/`statementInk`) was not named
  in C1's own three-item list (headGap/subLead/subMeasure) — added under "apply exactly what
  the prototype computes for each state" on the strength of a direct pixel measurement (same
  headline string, two different reference ink-heights). If this reads as scope creep, the
  measurement transcript is in this report's C1 section for the founder/controller to check
  independently.
- Sub color (`subInk`) is left un-reconciled between `.soft` (0.66, this screen and two other
  shipped statement screens) and `.statementSub` (0.76, `ObLapsedScreen`) — a pre-existing
  inconsistency, not touched, not this wave's to resolve.
