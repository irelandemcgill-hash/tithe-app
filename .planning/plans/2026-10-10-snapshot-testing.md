# Snapshot testing setup — plan

**Status: APPROVED in principle 2026-10-10** (founder: "Approved", DEC-058). Not started.
Executes on its own branch cut from the lane head, never on `mods/setup`: it adds a
dependency and edits `Tithe.xcodeproj/project.pbxproj` and `Package.resolved`.

**Not yet done in this plan:** the Gap Audit preface (`.planning/plans/_GAP-AUDIT-TEMPLATE.md`,
standing rule 2026-09-09) and the exact pbxproj edits, which need reconnaissance of the
project file on the execution branch. Write both before Task 1.

## What it is for

A fast, automatic check that a screen still draws the way the founder last approved it. It
complements, and does not replace, the frame-vs-build side-by-sides she approves by eye
(`docs/audits/compare/`).

**Limit (DEC-045):** it renders views from fixtures. It proves a view's layout did not change;
it proves nothing about what the live flow wires. A passing snapshot is never evidence that a
member sees that screen.

## Decisions that govern

- DEC-058: package, target and file layout as below.
- DEC-049, DEC-054, DEC-055: the confirmed palette, type and spacing the references are
  judged against.
- DEC-026: the handoff frames are the reference for approval.
- DEC-042: no money-path logic is touched; money-path screens are rendered from fixtures only.
- DEC-044: own branch and worktree; no push, reset, stash, clean or rebase.

## Shape

| Item | Choice |
|---|---|
| Package | `https://github.com/pointfreeco/swift-snapshot-testing`, pinned to an exact version chosen at execution time (check the current release and its minimum Swift and Xcode) |
| Linked to | the new test target only; never the app, extensions, widget or watch |
| Target | `TitheSnapshotTests` (unit-test bundle, host app Tithe), with its own scheme test action so the main gate (`scripts/ship-check.sh`, floor 3099) is unchanged in speed and count |
| Device | iPhone 17 simulator, dark, text size fixed at 100% (DEC-033), status bar excluded from the image |
| Fixtures | reuse `Tithe/Debug/ScreenFixtures.swift` and the `DebugScreenRouter` nodes; add no parallel fixtures |
| References | `TitheSnapshotTests/__Snapshots__/`, committed; recorded only on the founder's approval of the matching side-by-side |

## Files (new)

- `TitheSnapshotTests/SnapshotSupport.swift`: device config, the dark trait, the fixture
  lookup, one `assertScreen(_:named:)` helper.
- `TitheSnapshotTests/HomeSnapshotTests.swift` (H1 to H12)
- `TitheSnapshotTests/SessionSnapshotTests.swift` (S, E and B frames)
- `TitheSnapshotTests/OnboardingSnapshotTests.swift` (01 to 39)
- `TitheSnapshotTests/ScheduleClaritySnapshotTests.swift` (D, L, K)
- `TitheSnapshotTests/SettingsCommunitySnapshotTests.swift` (M, T)
- `TitheSnapshotTests/SystemSnapshotTests.swift` (G; widget and watch views only if they can
  be hosted from this target, otherwise listed as not covered)

Frame-to-view pairs come from `docs/FRAME-MAP.md`. Start with screens whose live view is the
redesign (RD); a LEGACY screen gets a snapshot only after its redesign lands.

## Tasks

1. Reconnaissance on the execution branch: how `TitheTests` is defined in `project.pbxproj`,
   which fixtures exist per frame, whether photo-backed and clock-driven screens render
   deterministically (the unstable list in `scripts/capture-sweep.unstable` names known ones).
   Fill in the Gap Audit. Stop and show the founder the exact project changes before making
   them.
2. Add the package and the target. Build every scheme; `regression-guard` must PASS with the
   project file in the declared scope.
3. `SnapshotSupport.swift` and one board (Home). Record nothing yet: produce the images and
   the side-by-sides against the frames for her approval.
4. On her approval per screen, record that screen's reference. Screens she has not approved
   have no reference and are skipped with a stated reason, never auto-recorded.
5. Remaining boards, one per task, same approval step.
6. Decide with the founder whether the snapshot scheme joins `scripts/ship-check.sh` or stays
   a separate run. Until then it does not gate a build.

## Risks

- Hand-editing `project.pbxproj` for a new target is error-prone. If two attempts fail to
  produce a building project, stop and report (loop guard); the fallback is for the founder
  to add the empty target in Xcode and the agent to fill it.
- Text rendering can differ between Xcode or simulator versions, which fails every snapshot
  at once. Record the Xcode and runtime versions beside the references.
- Screens with live clocks, photography that loads asynchronously, or motion need fixed
  inputs or a perceptual tolerance; each tolerance is stated in the test, never global.
