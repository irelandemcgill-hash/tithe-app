# Part 2 plan 1a report: appSelection two-state (FD-19, FD-20, FD-21)

Plan: `.planning/plans/2026-09-08-redesign-appselection-two-state.md`. Branch
`redesign-2026-09`, worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, start
HEAD `b872d96`, Task 4 base `62eaf42`.

## 1. Outcome

The `appSelection` onboarding node is now a pure two-state screen, `.choose` before a member
has picked anything and `.set(apps:, categories:)` after, wired to Apple's real
`FamilyActivityPicker` through `RedesignAppSelectionFlow`, with persistence, codec, and the
"only when there is something to shield" gate all identical to the shipped
`Screen8_AppSelection`. Both fixture-route and seeded-route captures for both states pass the
visual gate and are byte-identical to each other, and the shipped predicate for what counts as
"something to shield" (apps and categories, never web domains) now governs the flow's state and
its persistence decision after a controller-ruled fix in Task 3. The full iOS suite passed at
1913 tests (1909 passed, 4 skipped, 0 failed), the floor moved 1907 to 1913, and
`TITHE_SIM=tithe-p2a-sim bash scripts/ship-check.sh` exited 0.

## 2. Two-node table

| node | route point | seeded args | byte-identical (cmp) | compare.mjs % | tier | pass/fail |
|---|---|---|---|---|---|---|
| `appSelection` | choose state | `-titheSeedOnboarding appSelection` | identical | 2.33% | text | pass |
| `appSelectionSet` | set state (4 apps, 1 category) | `-titheSeedOnboarding appSelection -titheSeedAppSelectionSet 4,1` | identical | 1.63% | text | pass |

Both percentages are unchanged from Task 2's fixture-route capture (`-titheScreen
appSelection`/`appSelectionSet`) through Task 3's seeded route and its Task-3-review fix round,
because neither round touched `AppSelectionScreen.swift`'s rendered pixels: `cmp` against the
Task 2 fixture shot reported silent (exit 0, byte-identical) for both nodes at every checkpoint.
Both percentages sit under the 2.5% text-tier gate with margin (0.17 and 0.87 points) but above
the 1.0% general floor that triggers `compare.mjs`'s FD-11 band-attribution notice; Task 2's
report attributes the residual to uniform glyph-edge antialiasing across every text run in both
frames, with no isolated layout band, no color mismatch, and no missing element, and Task 3
confirmed the same attribution is unchanged, not a new regression.

## 3. Functional checks

**Picker sheet, controller-driven.** From the seeded `appSelection` choose state on the
installed build (commit `23b2890`), the controller tapped "Choose apps." The iOS
`FamilyActivityPicker` sheet appeared, system-titled "Choose Activities," carrying the Tithe
header "What gets shielded." Evidence:
`/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/part2-plan1a/appSelection-picker-sheet-live.png`.
The simulator mints no tokens, so dismissing the sheet correctly left the screen in the choose
state; this is expected, not a defect.

**FD-21 proof (fresh and decoded selections both carry `includeEntireCategory: true`).**
`TitheTests/RedesignAppSelectionFlowTests.swift`:
- `test_upgradeSetsIncludeEntireCategoryAndKeepsTokens` and
  `test_upgradeIsIdentityWhenAlreadyTrue` pin `upgradedToEntireCategory(_:)`, the pure helper
  every selection (fresh or decoded) is routed through inside `init`, before the picker's
  `$selection` binding is constructed (`RedesignAppSelectionFlow.swift:14-21`), closing the
  "a decoded `false` selection reaches the picker" case.
- `test_encodeRoundTripsThroughTheShippedCodecAndKeepsTheFlag` pins that the flag survives
  `encode`/decode through the same codec the shipped screen uses.
- `test_persistsUnderTheShippedKeyOnly` (rewritten in the Task 3 review fix round, ruling P5)
  asserts a fresh `UserDefaults` suite's `tithe.session.`-prefixed keys equal exactly
  `[AppGroup.Keys.blockedAppsData]` after `persist`, closing a gap in the round-0 diff-based
  assertion the reviewer flagged as proving less than "no new keys."
- `test_setStateUsesTheShippedShieldPredicate` (added in the fix round, ruling P4) is a source
  pin, not a runtime test (tokens cannot be minted on a simulator), asserting
  `RedesignAppSelectionFlow.swift` calls `BlockedApps.hasSomethingToShield(` and that
  `state(for:)`'s body does not reference `webDomainTokens`.
- `test_emptySelectionIsTheChooseState` pins the empty case directly.

The on-device pick (real tokens minted, counts shown on `appSelectionSet`, persisted with
`includeEntireCategory: true` and read back from the App Group) is **PENDING**: simulators
mint no tokens, so this cannot be proven in this environment. Recorded in
`.planning/redesign/must-fix-before-c7.md`.

## 4. Designer-file edits

All edits are under `DROP = /Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`,
outside the app repo. No git operations were run against `DROP` beyond read-only diagnosis.

Edited drop files, each backed up to `<name>.pre-fd19.bak` before editing:
- `Tithe Prototype.dc.html.pre-fd19.bak`: the `FLOW` registry (new `appSelectionSet` entry,
  required or node resolution silently falls back to `splash`), the `appSelection` case block
  rewritten to the choose-state copy, a new `appSelectionSet` case block for the set state, the
  `spineNode` alias in the render function (`appSelectionSet` shares `appSelection`'s
  `ONBOARD_SPINE` position so progress bar, back arrow, and mark match), the dead `APPS`
  constant removed, and (fix round 1) `nextId`/`prevId` chained so the interactive
  click-through visits `appSelectionSet` between `appSelection` and the fitness/amount branch
  in both directions.
- `_claude_code/screen-index.json.pre-fd19.bak`: `appSelectionSet` entries added to both the
  `Flow - All Flows.dc.html` and `Flow - Onboarding.dc.html` lists.
- `Flow - Onboarding.dc.html.pre-fd19.bak`: a `data-screen-label="App selection, set"` block
  added; not in the brief's file list, but load-bearing: `capture-references.mjs` locates a
  node by this DOM attribute, and without it the capture loop finds nothing to screenshot for
  `appSelectionSet`.
- `Flow - All Flows.dc.html.pre-fd19.bak`: the matching block added for consistency (this
  sheet is skipped by the capture tool, so the edit was not strictly required for regeneration,
  but leaving it out would mean a designer opening that sheet directly sees `appSelectionSet`
  listed nowhere despite it being in the index).
- `_claude_code/06-SCREEN-INDEX.md.pre-fd19.bak`: the `appSelectionSet` row added, plus the
  two count headers (99 screens to 100, Phase 2 16 screens to 17).
- `_claude_code/07-DECISIONS.md.pre-fd19.bak`: recreated in fix round 1 (missing in round 0);
  the new `## 8 · FD-19` section records the split, the spine alias, the registry and Flow-file
  edits, and, after the round-1 fix, the click-through chain.

**Regenerated references, both 804x1750:**
- `reference/appSelection.png`: shasum `6d786582505cba171865917cc76b3d3645349ab0`
- `reference/appSelectionSet.png` (new): shasum `8ae9273fb41f39606b98e9fd9935fd85bf7d2f70`

Both shasums held identical across every regeneration this task ran, including the fix-round-1
full 100-file capture.

**Why the FLOW registry and Flow-file edits were load-bearing.** `capture-references.mjs`
renders a node by locating `[data-screen-label="<label>"]` in the DOM of the sheet named in
`screen-index.json`, then reading the `<dc-import node="...">` inside it. `FLOW` is the master
node registry that builds `BY_ID`; without an entry, `appSelectionSet` is absent from `BY_ID`,
and the prototype's render function falls back to `'splash'`, meaning
`capture-references.mjs` would have screenshotted the splash screen under the
`appSelectionSet` name with no error. Neither edit was in the task's stated file list; both
were required for the second reference to render at all.

**The spine alias.** `appSelectionSet` is deliberately not added to `ONBOARD_SPINE` (still 16
entries). Instead, the render function computes `spineNode = node === 'appSelectionSet' ?
'appSelection' : node` before indexing into `ONBOARD_SPINE`, so both states resolve to spine
position 16 of 16 and the progress bar, back arrow, and mark render identically between them.

**The click-through chain.** Round 0 left the prototype's `nextId`/`prevId` unchanged (per the
brief's literal case-block code, which still calls `self.step(1)`), so a human clicking through
the live prototype jumped straight from `appSelection` to the fitness/amount branch, skipping
`appSelectionSet`. The review caught this as an Important finding; fix round 1 added
`if (id === 'appSelection') { return 'appSelectionSet'; }` and the matching `prevId` case, so
the interactive prototype now visits `appSelectionSet` in both directions. Verified by
re-implementing the new `nextId`/`prevId` bodies in a standalone script and walking all three
paths (future, wellbeing, cause).

## 5. Reference regeneration

98 of the 99 pre-existing reference PNGs changed shasum on the first post-edit regeneration
(only `habHold.png`, a screen with no text content, matched byte-for-byte). This did not match
the brief's expectation of "only the two nodes may change." A controlled determinism check
(capturing twice in a row with zero further source edits) found the capture tool deterministic
to a negligible noise floor within this environment: only `splash.png` differed between two
back-to-back captures (0.0003% of pixels, sub-pixel antialiasing noise), and every other file,
including both `appSelection`/`appSelectionSet`, was pixel-identical between runs. The
divergence between the pre-edit baseline and the first post-edit capture is attributed to
environment drift in the capture tool's rendering (most likely a Chromium version difference
in font hinting) between whatever produced the shipped baseline and this session's environment,
not to the FD-19 source edits. The original baseline PNG bytes could not be recovered for a
direct pixel comparison (they were overwritten in place and `scratchpad/` is git-ignored), which
the implementer flagged as a process gap.

The gate recheck confirms this does not represent an actual regression in the gate: `compare.mjs`
was re-run over all 99 pre-existing build shots against the regenerated references, giving an
identical pass set (81/99, unchanged) to the pre-registration baseline, and the 16 nodes with a
post-registration recorded percentage in `part2-plan1-report.md` reproduce to the hundredth
against the regenerated references (max delta 0.00 across all 16). Evidence:
`/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/part2-plan1a/gate-recheck.txt`
and `gate-recheck-vs-plan1-reports.txt`.

**Residual risk, stated honestly.** The regenerated reference set is accepted as gate-equivalent
because the pass set and the reproducible percentages are identical, but a byte-exact comparison
against the true shipped baseline is not possible (those bytes are gone), so a sub-threshold
pixel drift on some node that no current shot happens to exercise cannot be fully ruled out. This
costs a false sense of security only in that specific, narrow case; the 99-node recheck is the
mitigation on record.

Ruling P2 and P3 verbatim:

```text
Ruling P2: the regenerated reference set is accepted as gate-equivalent (identical pass set and
identical percentages where prior numbers exist); the shasum drift is PNG-encoding/renderer-level,
not pixel-level in any way the gate measures — costs a false sense of security if a sub-threshold
pixel drift exists that no current shot exercises; mitigated by the 99-node recheck.
Ruling P3: the Critical is adjudicated by evidence, not a fix: the coverage matrix the reviewer
compared against predates the registration round and FD-16; against the post-registration
numbers in part2-plan1-report.md all 16 nodes reproduce to the hundredth (Δ 0.00 each; evidence
part2-plan1a/gate-recheck-vs-plan1-reports.txt) and the pass set is identical (81/99). The
regenerated references stand (P2 confirmed); the brief's byte-identity bar was the wrong bar for
a renderer-level PNG re-encode — costs nothing measurable; the residual risk (a sub-threshold
drift no shot exercises) is recorded, and the founder is told.
```

## 6. The behavioural rule from ruling P4

`RedesignAppSelectionFlow.state(for:)` keys the `.set` state off the shipped predicate
`BlockedApps.hasSomethingToShield(_:)` (`BlockedApps.swift:45-56`: true only when a selection
has at least one application or category token) rather than counting all three token sets
including web domains. A member who picks only websites in the system picker therefore still
sees the choose state, because Tithe shields apps and categories only; `applyShields` does not
act on web domains, and this is a pre-existing shipped fact (`BlockedApps.swift:49-53`), not a
new restriction introduced by this plan. The same predicate now governs whether
`RedesignAppSelectionFlow` persists the selection, matching the shipped reader
(`BlockedApps.persistedSelection`) and the shipped enforcement path exactly.

## 7. Universe change

The screen-index and the app's own `DebugScreenRouter.ScreenNode` enum both moved from 99 to
100 nodes: `appSelectionSet` is a new, distinct node id sharing `appSelection`'s onboarding
spine position, rendering the same `AppSelectionScreen.swift` file in its second
(`.set(apps:categories:)`) state rather than a separate screen file.
`DebugScreenRouterPinTests` (`testEveryScreenNodeNowResolvesToARealScreenAndNoneToThePlaceholder`,
`testScreenNodeCoversAllNinetyNineHandoffIds`) were both updated to assert the new count of 100
and pass.

## 8. Shipped picker sites still constructing `FamilyActivitySelection()`

Register §P follow-up: four shipped, non-onboarding surfaces still construct a fresh
`FamilyActivitySelection()` directly rather than loading a saved selection or routing through
this task's helpers, unaffected by this plan and out of its scope:
- `Tithe/Screens/AuditDetailView.swift:220` (`@State private var blockSelection =
  FamilyActivitySelection()`)
- `Tithe/Screens/SessionSetupView.swift:63` (`@State var activitySelection =
  FamilyActivitySelection()`)
- `Tithe/Screens/SetupFlowView.swift:111` (`var activitySelection = FamilyActivitySelection()`,
  immediately overwritten with the saved App Group selection when one exists)
- `Tithe/Screens/Schedules/ScheduleEditorView.swift:74` (`@State private var activitySelection =
  FamilyActivitySelection()`)

`Tithe/Services/SessionService.swift:54` (`@Published private(set) var activitySelection =
FamilyActivitySelection()`) is money-path (session start) and is untouched, deliberately, per
the engineering method's hard gate.

## 9. Designer notes

- `screens/02-onboarding.md` has no `appSelectionSet` row yet. `06-SCREEN-INDEX.md` was updated
  by this plan; `02-onboarding.md` was not, and was flagged by Task 1 as outside its stated
  scope.
- `splash.png` regenerates non-deterministically between consecutive capture runs (0.0003% of
  pixels, sub-pixel antialiasing noise), consistent across two independent determinism checks
  in Tasks 1 and its fix round. Not touched by this plan; a pre-existing property of the
  capture tool/environment.
- The sample data on `appSelectionSet` reads "Apps 4 / Categories 1 / 4 selected." The footnote
  formula counts apps only (pinned by
  `AppSelectionScreenPinTests.test_footnoteIsTheSpecFormulaForTheSetState`), and the canvas
  mock carried the same sample, so this is a designer-note item, not a defect: a reader taking
  "4 selected" to include the category as well as the four apps would be misled by the sample
  numbers chosen, not by the formula.

## 10. Rulings

```text
Ruling P1: Task 1's review package is not a git diff (the drop is outside the repo): the
controller builds `review-task1-drop.diff` from `diff -u` of each edited drop file against its
`.pre-fd19.bak` plus `shasum`/`sips` of the two references and hands that file to the reviewer —
costs nothing; keeps the review gate real for designer-file edits.
Ruling P2: the regenerated reference set is accepted as gate-equivalent (identical pass set and
identical percentages where prior numbers exist); the shasum drift is PNG-encoding/renderer-level,
not pixel-level in any way the gate measures — costs a false sense of security if a sub-threshold
pixel drift exists that no current shot exercises; mitigated by the 99-node recheck.
Ruling P3: the Critical is adjudicated by evidence, not a fix: the coverage matrix the reviewer
compared against predates the registration round and FD-16; against the post-registration
numbers in part2-plan1-report.md all 16 nodes reproduce to the hundredth (Δ 0.00 each; evidence
part2-plan1a/gate-recheck-vs-plan1-reports.txt) and the pass set is identical (81/99). The
regenerated references stand (P2 confirmed); the brief's byte-identity bar was the wrong bar for
a renderer-level PNG re-encode — costs nothing measurable; the residual risk (a sub-threshold
drift no shot exercises) is recorded, and the founder is told.
Ruling P4: the flow's `state(for:)` keys off the SHIPPED predicate
`BlockedApps.hasSomethingToShield(_:)` (BlockedApps.swift:54-56: apps or categories, web domains
excluded) instead of counting all three token sets, and persists only when that predicate
holds — this matches the reader (`persistedSelection`), the enforcement (`applyShields` shields
apps and categories only), and the honest-numbers rule: a web-only pick shows the choose state
because Tithe shields nothing for it. Web domains not being shielded is a pre-existing shipped
fact, documented at BlockedApps.swift:49-53; recorded for the founder in the report — costs a
member who picks only websites having to pick an app or category before Continue lights, which
is the truthful outcome.
Ruling P5: `test_persistsUnderTheShippedKeyOnly` filters `dictionaryRepresentation().keys` to
the `tithe.session.` prefix and asserts exact equality with `[blockedAppsData]` (the reviewer's
stronger fix); the primary action branches on the REAL `state(for: selection)`, the DEBUG seed
drives the rendered state only; a one-line cross-reference comment ties the picker header/footer
literals to `AppSelectionScreen.Copy` — costs nothing.
```

## 11. Commits

- `ba6799c`: `feat(redesign): appSelection as a two-state screen (FD-19, FD-20): choose / set,
  record cells, approved strings` (Task 2)
- `23b2890`: `feat(redesign): appSelection wired, FamilyActivityPicker behind the two-state
  screen, shipped persistence, includeEntireCategory true (FD-19, FD-21)` (Task 3)
- `62eaf42`: `fix(redesign): appSelection flow keys the set state off
  BlockedApps.hasSomethingToShield; exact-key persist test (Task 3 review)` (Task 3, fix round 1)
- `a0aee90`: `chore(gate): bump iOS test floor 1907 -> 1913 (Part 2 plan 1a pins, +6)` (Task 4)
- this report's commit (Task 4)
