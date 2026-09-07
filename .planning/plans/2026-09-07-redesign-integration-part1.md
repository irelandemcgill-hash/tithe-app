# Redesign Integration — Part 1 (C0–C4) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the redesign Release-compilable, port the three old lanes' non-visual work onto the ship branch behind their guards, and merge the updated ship branch into the redesign branch — so section-by-section wiring (Part 2) starts on an engine that exists and is tested.

**Architecture:** Two branches, one writer each. `ui-ux-audit-polish` (mainline, ships) receives three cherry-picked ports on short-lived `port/*` branches that fast-forward into it after review. `redesign-2026-09` receives one Release-compile cleanup, then one merge FROM the updated mainline. Money-path hunks are never applied; they become written proposals with patch files. Every step ends with a measured test count and a floor that equals it.

**Tech Stack:** Swift 5 / SwiftUI / SwiftData (iOS 17+), XCTest, `xcodebuild` + `xcrun xcresulttool`, Firebase Cloud Functions (Node, Jest), Firestore rules emulator (`@firebase/rules-unit-testing`), git cherry-pick / merge.

**Spec:** `.planning/redesign/2026-09-07-integration-design.md` (approach C, FD-17). Reconnaissance: `.planning/redesign/integration-recon.md`.

## Global Constraints

- Money path is a HARD GATE: `Tithe/Services/SessionService.swift`, `Tithe/Services/ConsequenceService.swift`, `Tithe/Models/ConsequenceRecord.swift`, `Tithe/Views/FitnessExitDecisionView.swift`, `Tithe/Views/ConsequenceConfirmationView.swift`, anything Dwolla/Plaid/StoreKit/settlement — NEVER modified by a task; hunks touching them are written to a proposal + `.patch` and left unapplied.
- `CopyBank.WitnessConsent` and the pledge are untouchable.
- Schema V5 lands but stays inert: `HabitsService.isBindingSchemaLive` remains `false` (`Tithe/Services/HabitsService.swift:258` on the lane). Enabling it is a separate founder ruling.
- Firestore rules land in the repo; NO deploy (`firebase deploy` is never run).
- Nothing to TestFlight. No push to a shared remote without the founder's word; merges into `ui-ux-audit-polish` are local fast-forwards after the review gate.
- One writer per branch; never `git reset --hard`, `git checkout -- <file>` on tracked edits you did not make, `git stash drop`, `git clean`.
- Builds and tests run in the FOREGROUND with a timeout; counts are read from the xcresult bundle (`xcrun xcresulttool get test-results summary --path <bundle>`), never from a grep on a verdict. A `-only-testing:` typo runs zero tests and reports success: always check the executed count.
- Floors: `scripts/ship-check.sh:1185` `MIN_IOS_TESTS`, `:1186` `MIN_BACKEND_TESTS`. A floor bump equals the measured total, exactly, in its own `chore(gate):` commit. Mainline is 1321/99 today; redesign branch is 1791/99.
- Every commit message ends with `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.
- Simulator: create a lane simulator once (`xcrun simctl create tithe-int-sim "iPhone 16 Pro" <iOS 26.2 runtime id>`), use `-destination "id=<UDID>"`, lane-private `-derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-int`.
- Bundle id `com.takeyourtithe.tithe`. Never build with `CODE_SIGNING_ALLOWED=NO` (strips entitlements; keychain tests fail spuriously).
- Design-linter rule (redesign branch): no `Color(hex:)` / `Font.custom` outside `Tithe/Design/TitheDesignSystem.swift`.

Common command fragments used below:

```bash
DEST="id=$INT_SIM_UDID"
DD=~/Library/Developer/Xcode/DerivedData/tithe-int
XCB=(-derivedDataPath "$DD" -resultBundlePath "$RB")
# full iOS suite, foreground, counted from the bundle
RB="$DD/results-$(date +%s).xcresult"
xcodebuild test -scheme Tithe -destination "$DEST" -derivedDataPath "$DD" -resultBundlePath "$RB" 2>&1 | tail -3
xcrun xcresulttool get test-results summary --path "$RB" | grep -E '"totalTestCount"|"passedTests"|"failedTests"|"skippedTests"'
```

---

## File structure

| area | files | responsibility |
|---|---|---|
| Redesign branch, C0 | 12 screen files under `Tithe/Screens/Redesign/` (listed in Task 1), `Tithe/Debug/DebugScreenRouter.swift`, new `TitheTests/ReleaseFixtureBoundaryPinTests.swift` | screens take explicit inputs; fixtures live only under `Tithe/Debug/` |
| Mainline, C1 | `Tithe/Services/HabitsService.swift` (new), `Tithe/Models/SchemaV5.swift` (new), `Tithe/Models/TitheMigrationPlan.swift`, `Tithe/TitheApp.swift`, `Tithe/Models/HabitCategory.swift`, tests `HabitsIsolationTests`, `HabitsServiceTests`, `SchemaV5Tests`, `HabitsQuizCopyTests` | habits engine + inert V5 |
| Mainline, C2 | `backend/firestore.rules`, `backend/firestore-rules-tests/*` (new), `backend/functions/index.js`, `backend/functions/__tests__/deleteAccount.test.js`, `backend/package.json`, `Tithe/Models/SharedMoment.swift` (new), `Tithe/Services/CommunityFeedService.swift` (new), `TitheTests/SharedMomentTests.swift` | community rules + model, no deploy |
| Mainline, C3 | `Tithe/Models/FitnessDebt.swift`, `Tithe/Screens/Home/HomeStateResolver.swift`, `HomeComponents.swift`, `HomeView.swift`, `Tithe/Utilities/CopyBank.swift`, tests; `Tithe/Models/AuditResult.swift`, `Tithe/OnboardingState.swift`, `Tithe/Services/StartingScheduleBuilder.swift`; proposals under `.planning/proposals/` | Day-10 engine half; onboarding non-visual; money hunks as proposals |
| Redesign branch, C4 | merge commit; `scripts/ship-check.sh`, `Tithe.xcodeproj/project.pbxproj`, `Tithe/TitheApp.swift`, `Tithe/Screens/Habits/HabitsView.swift` | one merge, four known conflicts |

---

### Task 1: C0 — Release-compile cleanup on the redesign branch

**Files:**
- Create: `TitheTests/ReleaseFixtureBoundaryPinTests.swift`
- Modify (remove every `= ScreenFixtures.` default; the 45 sites):
  `Tithe/Screens/Redesign/ConsequenceScreens.swift:38-41,154,236` ·
  `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:46,175,328-330,437-439` ·
  `Tithe/Screens/Redesign/HomeCommitFlowScreens.swift:25-29,46-47,51-54` ·
  `Tithe/Screens/Redesign/ObPendingScreen.swift:27-29` ·
  `Tithe/Screens/Redesign/HomeScreen.swift:43-44` ·
  `Tithe/Screens/Redesign/ObligationScreens.swift:155-156,290` ·
  `Tithe/Screens/Redesign/SessionSetupScreen.swift:73` ·
  `Tithe/Screens/Redesign/ShieldPhaseScreens.swift:58,224-225` ·
  `Tithe/Screens/Redesign/SessionExitScreens.swift:36,132-133,201,269-270` ·
  plus `AmountFutureScreen.swift`, `AppSelectionScreen.swift`, `FitTargetScreen.swift` (recon §2.4 lists them; confirm with the grep in Step 1 — if a site uses a fixture inside a `#Preview` or under `#if DEBUG`, it is allowed and stays)
- Modify: `Tithe/Debug/DebugScreenRouter.swift` (pass the fixture values explicitly at every construction site)
- Modify: `TitheTests/RedesignTokenPinTests.swift` is NOT touched; the new pin is its own file.

**Interfaces:**
- Consumes: nothing from earlier tasks.
- Produces: every redesign screen `struct` has explicit, non-defaulted inputs for member data (e.g. `ObPendingScreen(figureLabel: String, headline: String, attestedValue: String)`); `DebugScreenRouter` remains the only consumer of `ScreenFixtures`. Part 2's mapping layers construct these initializers.

- [ ] **Step 1: Enumerate the sites**

Run:
```bash
cd /Users/irelandmcgill/Tithe/.claude/worktrees/redesign
grep -n "= ScreenFixtures\." Tithe/Screens/Redesign/*.swift Tithe/Components/Redesign/*.swift | wc -l
grep -n "= ScreenFixtures\." Tithe/Screens/Redesign/*.swift Tithe/Components/Redesign/*.swift > /tmp/c0-sites.txt; cat /tmp/c0-sites.txt
```
Expected: 45 lines (the list in **Files**). If a line is inside `#Preview { … }` or a `#if DEBUG` block, note it as allowed.

- [ ] **Step 2: Write the failing pin**

`TitheTests/ReleaseFixtureBoundaryPinTests.swift`:
```swift
import XCTest

/// Release-compile boundary (integration plan Part 1, Task 1). `ScreenFixtures` is
/// `#if DEBUG` in its entirety (`Tithe/Debug/ScreenFixtures.swift`). A redesign screen
/// that uses it as a DEFAULT property value cannot compile in Release. This sweep reads
/// the source tree from disk and fails on any `= ScreenFixtures.` outside `Tithe/Debug/`
/// that is not inside a `#Preview` block or a `#if DEBUG` region.
final class ReleaseFixtureBoundaryPinTests: XCTestCase {

    private var repoRoot: URL {
        // TitheTests/ReleaseFixtureBoundaryPinTests.swift → repo root
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    }

    private func swiftFiles(under dir: String) throws -> [URL] {
        let root = repoRoot.appendingPathComponent(dir)
        let e = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)!
        return e.compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
    }

    /// Lines that are inside `#Preview { … }` or between `#if DEBUG` and `#endif` are exempt.
    private func offendingLines(in file: URL) throws -> [Int] {
        let lines = try String(contentsOf: file, encoding: .utf8).components(separatedBy: "\n")
        var offenders: [Int] = []
        var debugDepth = 0
        var previewBraceDepth = 0
        var inPreview = false
        for (i, raw) in lines.enumerated() {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("#if DEBUG") { debugDepth += 1 }
            if line.hasPrefix("#endif") && debugDepth > 0 { debugDepth -= 1 }
            if line.hasPrefix("#Preview") { inPreview = true; previewBraceDepth = 0 }
            if inPreview {
                previewBraceDepth += line.filter { $0 == "{" }.count
                previewBraceDepth -= line.filter { $0 == "}" }.count
                if previewBraceDepth <= 0 && line.contains("}") { inPreview = false }
                continue
            }
            if debugDepth > 0 { continue }
            if line.contains("= ScreenFixtures.") { offenders.append(i + 1) }
        }
        return offenders
    }

    func test_noScreenFixturesDefaultsOutsideDebug() throws {
        let files = try swiftFiles(under: "Tithe/Screens/Redesign") + swiftFiles(under: "Tithe/Components/Redesign")
        XCTAssertGreaterThan(files.count, 40, "sweep guard: the redesign dirs should hold >40 files")
        var report: [String] = []
        for f in files {
            for line in try offendingLines(in: f) { report.append("\(f.lastPathComponent):\(line)") }
        }
        XCTAssertEqual(report, [], "Release-compile boundary breached:\n" + report.joined(separator: "\n"))
    }

    func test_sweepDetectsAPlantedOffender() throws {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("planted-\(UUID()).swift")
        try "struct X { var a: String = ScreenFixtures.dateLabel }\n".write(to: tmp, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tmp) }
        XCTAssertEqual(try offendingLines(in: tmp), [1])
    }
}
```
Register the file in `Tithe.xcodeproj/project.pbxproj` the way `TitheTests/OutlinePillBorderAlphaPinTests.swift` is (PBXBuildFile, PBXFileReference, group entry, Sources build phase — copy those four entries and change the name/UUIDs).

- [ ] **Step 3: Run the pin to verify it fails**

```bash
RB="$DD/c0-red.xcresult"
xcodebuild test -scheme Tithe -destination "$DEST" -derivedDataPath "$DD" -resultBundlePath "$RB" -only-testing:TitheTests/ReleaseFixtureBoundaryPinTests 2>&1 | grep -E "Executed|error|failed" | tail -5
xcrun xcresulttool get test-results summary --path "$RB" | grep -E '"totalTestCount"|"failedTests"'
```
Expected: 2 executed, 1 failed (`test_noScreenFixturesDefaultsOutsideDebug` lists ~45 sites), `test_sweepDetectsAPlantedOffender` passes.

- [ ] **Step 4: Remove the defaults, screen by screen**

Pattern for every site (example `ObPendingScreen.swift:27-29`):
```swift
// before
var figureLabel: String = ScreenFixtures.obPendingFigureLabel
var headline: String = ScreenFixtures.obPendingHeadline
var attestedValue: String = ScreenFixtures.obPendingAttestedValue
// after
let figureLabel: String
let headline: String
let attestedValue: String
```
If the struct has no explicit `init`, the memberwise initializer now requires the values. Where a property must stay `var` (it is `@State`-driven or mutated), keep `var` and just delete the default. Fixture TYPES referenced in signatures (e.g. `[ScreenFixtures.TermsCell]` at `CommitFlowSessionScreens.swift:175`) must move out of `ScreenFixtures`: create `Tithe/Components/Redesign/TermsCell.swift` holding `struct TermsCell: Identifiable, Equatable { let id: String; let label: String; let value: String; let note: String? }` (copy the fields from the fixture's definition exactly), change the signature to `[TermsCell]`, and make `ScreenFixtures.commitReviewCells` return `[TermsCell]`.

Then update every construction in `Tithe/Debug/DebugScreenRouter.swift` to pass the fixture value explicitly, e.g.:
```swift
case "obPending":
    ObPendingScreen(figureLabel: ScreenFixtures.obPendingFigureLabel,
                    headline: ScreenFixtures.obPendingHeadline,
                    attestedValue: ScreenFixtures.obPendingAttestedValue)
```
`#Preview` blocks inside the screen files may keep using `ScreenFixtures` (they compile only in DEBUG).

- [ ] **Step 5: Build Release and Debug, run the pin and the full suite**

```bash
xcodebuild build -scheme Tithe -configuration Release -destination "$DEST" -derivedDataPath "$DD" -quiet 2>&1 | grep -E "error:|BUILD" | tail -3
RB="$DD/c0-green.xcresult"
xcodebuild test -scheme Tithe -destination "$DEST" -derivedDataPath "$DD" -resultBundlePath "$RB" 2>&1 | tail -2
xcrun xcresulttool get test-results summary --path "$RB" | grep -E '"totalTestCount"|"failedTests"|"skippedTests"'
```
Expected: `** BUILD SUCCEEDED **` for Release; suite total 1793 (1791 + 2), 0 failed, 4 skipped. If Release fails on a `ScreenFixtures` reference the sweep missed, the sweep's exemption logic is too generous — fix the sweep first, then the site.

- [ ] **Step 6: Visual regression check (0 change)**

Rebuild Debug, re-capture all 99 nodes and re-diff (recipe in `.planning/redesign/progress.md` process rules; tools in `/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/_claude_code/tools/`):
```bash
cd /Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/_claude_code/tools && node compare.mjs --all | tail -3
```
Expected: `22 screen(s) not passing.` — identical to the pre-task table (77/99). Any node that moved means a fixture value was dropped or changed in the router; fix it.

- [ ] **Step 7: Mutant, then commit**

Mutant: re-add `= ScreenFixtures.homeMonogram` to `HomeScreen.swift:44`; run `-only-testing:TitheTests/ReleaseFixtureBoundaryPinTests`; expect 1 failure naming `HomeScreen.swift:44`; revert the line (byte-identical: `git diff --stat Tithe/Screens/Redesign/HomeScreen.swift` shows the intended diff only).
```bash
git add Tithe/Screens/Redesign Tithe/Components/Redesign Tithe/Debug/DebugScreenRouter.swift TitheTests/ReleaseFixtureBoundaryPinTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "refactor(redesign): explicit screen inputs — no ScreenFixtures defaults outside Tithe/Debug (Release-compile boundary pinned)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
sed -i '' 's/^MIN_IOS_TESTS=1791$/MIN_IOS_TESTS=1793/' scripts/ship-check.sh
git add scripts/ship-check.sh && git commit -m "chore(gate): bump iOS test floor 1791 -> 1793 (Release fixture-boundary pins, +2)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

---

### Task 2: C1a — Port `HabitsService` + inert `SchemaV5` onto mainline

**Files:**
- Branch: `port/habits-engine` from `ui-ux-audit-polish` (main checkout `/Users/irelandmcgill/Tithe`; it is the only writer on mainline for this task)
- Cherry-pick (no edits): `2aa42d6` (adds `Tithe/Models/SchemaV5.swift`, `Tithe/Services/HabitsService.swift`, tests `HabitsIsolationTests.swift`, `HabitsServiceTests.swift`, `SchemaV5Tests.swift`; modifies `TitheMigrationPlan.swift`, `TitheApp.swift`, `project.pbxproj`), then `982b25f` (`isBindingSchemaLive` no-op guard).

**Interfaces:**
- Consumes: nothing.
- Produces: `@MainActor final class HabitsService: ObservableObject` with `configure(modelContext:)`, value types `HabitRecord`, `HabitCompletionRecord`; `SchemaV5` with `habitsBound`; `HabitsService.isBindingSchemaLive == false`. Injected as `.environmentObject(habitsService)` from `TitheApp`. Part 2's Worthy Habits mapping reads `HabitRecord`.

- [ ] **Step 1: Branch and dry-run**

```bash
git status --short | wc -l   # expect 0 (clean) — if not, stop and report
git switch -c port/habits-engine ui-ux-audit-polish
git merge-tree --write-tree --name-only $(git merge-base ui-ux-audit-polish worthy-habits) HEAD 2aa42d6 | head -3
```
Expected: exit 0 / no conflicted files (recon §3.4: clean).

- [ ] **Step 2: Cherry-pick the two commits**

```bash
git cherry-pick 2aa42d6 982b25f
git log --oneline -3
grep -n "isBindingSchemaLive = false" Tithe/Services/HabitsService.swift
```
Expected: two new commits; the guard line present (`private let isBindingSchemaLive = false`).

- [ ] **Step 3: Verify the Xcode project still parses and the app builds**

```bash
xcodebuild -list -project Tithe.xcodeproj | head -12
xcodebuild build -scheme Tithe -destination "$DEST" -derivedDataPath "$DD" -quiet 2>&1 | grep -E "error:|BUILD" | tail -3
```
Expected: scheme `Tithe` listed; `BUILD SUCCEEDED`. If `pbxproj` fails to parse, the textual merge corrupted it: re-register the three new files by hand (copy the four-entry pattern from an existing test file) and re-run.

- [ ] **Step 4: Run the habits tests and the full suite**

```bash
RB="$DD/c1a.xcresult"
xcodebuild test -scheme Tithe -destination "$DEST" -derivedDataPath "$DD" -resultBundlePath "$RB" 2>&1 | tail -2
xcrun xcresulttool get test-results summary --path "$RB" | grep -E '"totalTestCount"|"failedTests"|"skippedTests"'
xcrun xcresulttool get test-results tests --path "$RB" | grep -c "HabitsIsolationTests\|HabitsServiceTests\|SchemaV5Tests"
```
Expected: 0 failed; total ≥ 1321 + the three classes' methods (record the exact number N₁); the three classes present. **Do not bump the floor yet** (Task 4 bumps once for C1).

- [ ] **Step 5: Prove the schema is inert**

```bash
grep -n "guard isBindingSchemaLive" Tithe/Services/HabitsService.swift | wc -l   # expect ≥ 2
grep -rn "SchemaV5" Tithe/Models/TitheMigrationPlan.swift | head -3
```
Expected: the binding accessors guard on the false constant; `TitheMigrationPlan` lists V5 as a stage but the guard keeps every write inert. Record both citations in the task report.

---

### Task 3: C1b — Port the habits isolation sweep and library copy

**Files:**
- Same branch `port/habits-engine`. Cherry-pick `6d97832` (`TitheTests/HabitsIsolationTests.swift` — extension-target sweep + service-accessor allowlist) and `0f78232` (`Tithe/Models/HabitCategory.swift` copy, `TitheTests/HabitsQuizCopyTests.swift`, plus a planning doc).

**Interfaces:**
- Consumes: `HabitsService` from Task 2.
- Produces: `HabitsIsolationTests` green on mainline (habits never leak into money/session paths) — Part 2 relies on this pin staying green while wiring.

- [ ] **Step 1: Cherry-pick**

```bash
git cherry-pick 6d97832 0f78232
git log --oneline -5
```
Expected: two commits; no conflict (recon §3.4). If `HabitCategory.swift` conflicts (mainline already has the file), take the lane's version of the copy strings only — they are the brand-locked node LIB per the commit — and keep mainline's other members.

- [ ] **Step 2: Run the isolation and copy tests**

```bash
RB="$DD/c1b.xcresult"
xcodebuild test -scheme Tithe -destination "$DEST" -derivedDataPath "$DD" -resultBundlePath "$RB" -only-testing:TitheTests/HabitsIsolationTests -only-testing:TitheTests/HabitsQuizCopyTests 2>&1 | tail -2
xcrun xcresulttool get test-results summary --path "$RB" | grep -E '"totalTestCount"|"failedTests"'
```
Expected: executed > 0 (check!), 0 failed.

---

### Task 4: C1 — Floor, review package, fast-forward into mainline

**Files:**
- Modify: `scripts/ship-check.sh:1185` (`MIN_IOS_TESTS`)
- Create: `.planning/redesign/port-c1-habits-report.md` (on the port branch; travels into mainline)

- [ ] **Step 1: Full suite and floor**

```bash
RB="$DD/c1-final.xcresult"
xcodebuild test -scheme Tithe -destination "$DEST" -derivedDataPath "$DD" -resultBundlePath "$RB" 2>&1 | tail -2
N=$(xcrun xcresulttool get test-results summary --path "$RB" | sed -nE 's/.*"totalTestCount" *: *([0-9]+).*/\1/p' | head -1); echo "total=$N"
sed -i '' "s/^MIN_IOS_TESTS=1321$/MIN_IOS_TESTS=$N/" scripts/ship-check.sh && grep -n "^MIN_IOS_TESTS=" scripts/ship-check.sh
```
Expected: 0 failed; `N` ≥ 1345 (recon estimate); the floor line now equals `N`. Add a dated comment line above it in the style of the existing `#` history block (`# 2026-09-XX: worthy-habits non-visual port (HabitsService, SchemaV5 inert, isolation sweep, library copy) — xcresulttool total N`).

- [ ] **Step 2: Mutant on the isolation pin**

Add one line `import HabitsService` is not possible in Swift; instead plant a reference: in `Tithe/Services/SessionService.swift`?? — NO (money path). Use the sweep's own planted-offender test if it has one (`grep -n "planted\|func test_sweep" TitheTests/HabitsIsolationTests.swift`); if it has none, add to `HabitsIsolationTests` a test that writes a temp file containing `habitsService.` into a temp dir and asserts the sweep function flags it (mirror Task 1's `test_sweepDetectsAPlantedOffender`). Run, see it pass; then break the sweep (comment its `XCTAssertEqual`) and see it fail; restore byte-identical.

- [ ] **Step 3: Commit floor + report, then fast-forward**

```bash
git add scripts/ship-check.sh && git commit -m "chore(gate): bump iOS test floor 1321 -> $N (worthy-habits non-visual port, +$((N-1321)))

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
# report: list the four cherry-picked hashes, the xcresult totals, the inertness citations, the pbxproj check
git add .planning/redesign/port-c1-habits-report.md && git commit -m "docs(redesign): port C1 report (habits engine, inert SchemaV5)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```
REVIEW GATE: the controller dispatches the task reviewer on `git diff ui-ux-audit-polish..port/habits-engine` before the next command runs. After approval:
```bash
git switch ui-ux-audit-polish && git merge --ff-only port/habits-engine && git log --oneline -1
```
Expected: fast-forward (no merge commit). Do NOT push.

---

### Task 5: C2 — Port the Firestore rules, emulator suite, and `SharedMoment` model (no deploy)

**Files:**
- Branch: `port/community-rules` from `ui-ux-audit-polish` (after Task 4's fast-forward)
- Cherry-pick `9d262d5` then `0b94355` (adds `backend/firestore.rules`, `backend/firestore-rules-tests/{jest.config.js,package.json,package-lock.json,sharedMoments.rules.test.js}`, `Tithe/Models/SharedMoment.swift`, `Tithe/Services/CommunityFeedService.swift`, `TitheTests/SharedMomentTests.swift`, `backend/functions/__tests__/deleteAccount.test.js`; modifies `backend/functions/index.js`, `backend/package.json`, `.gitignore`, `project.pbxproj`)
- Modify: `scripts/ship-check.sh:1186` (`MIN_BACKEND_TESTS` 99 → measured)

**Interfaces:**
- Consumes: nothing from C1.
- Produces: `SharedMoment` model + `CommunityFeedService` (write path for peer moments); rules in repo. Part 2's Community screens read `CommunityFeedService`.

- [ ] **Step 1: Branch, dry-run, cherry-pick**

```bash
git switch -c port/community-rules ui-ux-audit-polish
git cherry-pick 9d262d5 0b94355 && git log --oneline -3
```
Expected: clean (recon §3.4).

- [ ] **Step 2: Backend unit tests + rules emulator suite (local only)**

```bash
cd backend/functions && npm ci --no-audit --no-fund 2>&1 | tail -1 && npm test 2>&1 | grep -E "Tests:|Suites:" | tail -2; cd ../..
cd backend/firestore-rules-tests && npm ci --no-audit --no-fund 2>&1 | tail -1 && npx firebase emulators:exec --only firestore "npx jest --ci" 2>&1 | grep -E "Tests:|Suites:|error" | tail -3; cd ../..
```
Expected: functions tests `Tests: N passed`; rules suite passes under the emulator (`firebase-tools` must be installed: `npm ls -g firebase-tools || npm i -g firebase-tools`). Record the backend total `B` printed by the ship-check style summary (`scripts/ship-check.sh:1239` parses `"<n> total"` from the functions run; check whether the rules-tests count is folded in by the lane's `ship-check.sh` change — `git show 9d262d5 -- scripts/ship-check.sh` — and mirror exactly that).
**NEVER run `firebase deploy`.**

- [ ] **Step 3: iOS side — build, suite, floor**

```bash
xcodebuild -list -project Tithe.xcodeproj | head -5
RB="$DD/c2.xcresult"
xcodebuild test -scheme Tithe -destination "$DEST" -derivedDataPath "$DD" -resultBundlePath "$RB" 2>&1 | tail -2
N2=$(xcrun xcresulttool get test-results summary --path "$RB" | sed -nE 's/.*"totalTestCount" *: *([0-9]+).*/\1/p' | head -1); echo "$N2"
```
Expected: 0 failed; `N2` = Task 4's `N` + `SharedMomentTests` methods. Set both floors:
```bash
sed -i '' "s/^MIN_IOS_TESTS=.*/MIN_IOS_TESTS=$N2/; s/^MIN_BACKEND_TESTS=99$/MIN_BACKEND_TESTS=$B/" scripts/ship-check.sh
git add scripts/ship-check.sh && git commit -m "chore(gate): floors iOS -> $N2, backend 99 -> $B (community rules + SharedMoment port)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

- [ ] **Step 4: Report, review gate, fast-forward**

Write `.planning/redesign/port-c2-community-report.md` (hashes, both totals, emulator run output lines, the sentence "rules NOT deployed — founder item"). Commit `docs(redesign): port C2 report (community rules, no deploy)`. REVIEW GATE on `git diff ui-ux-audit-polish..port/community-rules`. Then `git switch ui-ux-audit-polish && git merge --ff-only port/community-rules`.

---

### Task 6: C3a — Day-10 engine half; money-path hunks become a proposal

**Files:**
- Branch: `port/day10-engine` from `ui-ux-audit-polish`
- Apply from `9e47053` ONLY: `Tithe/Models/FitnessDebt.swift`, `Tithe/Screens/Home/HomeStateResolver.swift` (adds `case alert` to `FitnessStandingKind`, `:24` on mainline), `Tithe/Screens/Home/HomeComponents.swift`, `Tithe/Screens/Home/HomeView.swift`, `Tithe/Utilities/CopyBank.swift`, `Tithe.xcodeproj/project.pbxproj`, tests `FitnessDebtDayTenTests.swift`, `HomeStateResolverTests.swift`, `HomeViewTests.swift`
- NEVER apply: `Tithe/Services/SessionService.swift` (45 lines), `Tithe/Views/FitnessExitDecisionView.swift` (11 lines), `TitheTests/SessionServiceTests.swift` (32 lines, tests the money hunk)
- Create: `.planning/proposals/2026-09-day10-session-service.md` + `.planning/proposals/2026-09-day10-session-service.patch`

**Interfaces:**
- Consumes: nothing.
- Produces: `FitnessStandingKind.alert`; `FitnessDebt` Day-10 arithmetic. Part 2's `obDayTen` mapping reads `.alert`; the redesign's `RedesignHomeStateTests` `.alert` case gets a shipped counterpart.

- [ ] **Step 1: Split the commit**

```bash
git switch -c port/day10-engine ui-ux-audit-polish
git cherry-pick -n 9e47053
git restore --staged --worktree Tithe/Services/SessionService.swift Tithe/Views/FitnessExitDecisionView.swift TitheTests/SessionServiceTests.swift
git status --short
```
Expected: the three money-path files show NO change (`git diff --stat -- Tithe/Services/SessionService.swift` is empty); the nine others are staged.

- [ ] **Step 2: Write the proposal + patch**

```bash
mkdir -p .planning/proposals
git show 9e47053 -- Tithe/Services/SessionService.swift Tithe/Views/FitnessExitDecisionView.swift TitheTests/SessionServiceTests.swift > .planning/proposals/2026-09-day10-session-service.patch
```
`.planning/proposals/2026-09-day10-session-service.md` must contain: the three files and line counts; what the `SessionService` hunk does (read the patch and describe it in one paragraph, verified-in-code, e.g. "on session end with a carried Fitness standing at day 10 it …"); why it is money-path (consequence execution); the exact command the founder's converter runs (`git apply .planning/proposals/2026-09-day10-session-service.patch`); and the statement that `.alert` renders on Home without it (the resolver reads the standing; the hunk changes what the engine writes).

- [ ] **Step 3: Build, run the three test classes, full suite**

```bash
xcodebuild build -scheme Tithe -destination "$DEST" -derivedDataPath "$DD" -quiet 2>&1 | grep -E "error:|BUILD" | tail -3
RB="$DD/c3a.xcresult"
xcodebuild test -scheme Tithe -destination "$DEST" -derivedDataPath "$DD" -resultBundlePath "$RB" 2>&1 | tail -2
xcrun xcresulttool get test-results summary --path "$RB" | grep -E '"totalTestCount"|"failedTests"'
```
Expected: BUILD SUCCEEDED (if `HomeView.swift`'s hunk references something only the `SessionService` hunk adds, the build tells you — move that reference into the proposal too and say so in the report); 0 failed; total `N3` = `N2` + the added test methods minus the 32-line `SessionServiceTests` hunk's methods.

- [ ] **Step 4: Commit**

```bash
git add -A Tithe TitheTests Tithe.xcodeproj .planning/proposals
git commit -m "feat(home): Day-10 fitness-debt engine half + FitnessStandingKind.alert (money-path hunks staged as proposal, not applied)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

---

### Task 7: C3b — Onboarding-lane non-visual pieces; fitness single-unit becomes a proposal

**Files:**
- Same branch `port/day10-engine`
- Apply: `Tithe/Models/AuditResult.swift` + `TitheTests/AuditResultStoreTests.swift` from `493195b` and `32af1e7`; `Tithe/OnboardingState.swift`, `Tithe/Services/StartingScheduleBuilder.swift`, `TitheTests/StartingScheduleBuilderTests.swift` hunks from `e322721`
- NEVER apply: `739344a` (touches `Tithe/Models/ConsequenceRecord.swift` — money-adjacent) → proposal `.planning/proposals/2026-09-fitness-single-unit.md` + `.patch`
- Skip the register conflict: `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` hunks from the lane are NOT applied (mainline's register is the live one).

- [ ] **Step 1: Read `e322721`'s non-visual hunks before applying**

```bash
git show e322721 -- Tithe/OnboardingState.swift Tithe/Services/StartingScheduleBuilder.swift | head -80
```
Decide per hunk: pure model/builder logic → apply; anything that changes a shipped view's behaviour → leave and list. Record the decision in the report (recon §6 flagged this as not-yet-read).

- [ ] **Step 2: Apply the chosen hunks**

```bash
git cherry-pick -n 493195b 32af1e7 e322721
git restore --staged --worktree .planning/SPEC-DELTA-REGISTER-2026-08-11.md Tithe/Screens/Screen14_Celebration.swift Tithe/Screens/Schedules/StartingScheduleFlowView.swift Tithe/Models/ImagerySlot.swift TitheTests/ImagerySlotTests.swift TitheTests/OnboardingRedesignCopyTests.swift Tithe/Utilities/CopyBank.swift .planning/DESIGNER-NOTES-2026-08-31.md 2>/dev/null
git status --short
```
Expected staged: `AuditResult.swift`, `AuditResultStoreTests.swift`, `OnboardingState.swift`, `StartingScheduleBuilder.swift`, `StartingScheduleBuilderTests.swift`, `project.pbxproj`. If `CopyBank.swift`'s hunk is needed by `StartingScheduleBuilder` (compile tells you), apply ONLY the strings the builder reads and cite them; never touch `WitnessConsent`.

- [ ] **Step 3: Fitness single-unit proposal**

```bash
git show 739344a > .planning/proposals/2026-09-fitness-single-unit.patch
```
Write `.planning/proposals/2026-09-fitness-single-unit.md`: what OB-2 changes (one unit instead of steps+minutes, with a migration in `ConsequenceRecord`), why it is money-adjacent, the apply command, and the note that the redesign's Fitness screens render native units from fixtures today and need this model at wiring time (Part 2, Branches section) — so the founder's decision is on the Part 2 critical path.

- [ ] **Step 4: Build, suite, floor, commit, report, gate, fast-forward**

```bash
RB="$DD/c3.xcresult"
xcodebuild test -scheme Tithe -destination "$DEST" -derivedDataPath "$DD" -resultBundlePath "$RB" 2>&1 | tail -2
N3=$(xcrun xcresulttool get test-results summary --path "$RB" | sed -nE 's/.*"totalTestCount" *: *([0-9]+).*/\1/p' | head -1); echo "$N3"
sed -i '' "s/^MIN_IOS_TESTS=.*/MIN_IOS_TESTS=$N3/" scripts/ship-check.sh
git add -A Tithe TitheTests Tithe.xcodeproj .planning/proposals && git commit -m "feat(onboarding): AuditResult additive model, OnboardingState + StartingScheduleBuilder (non-visual port; fitness single-unit staged as proposal)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
git add scripts/ship-check.sh && git commit -m "chore(gate): bump iOS test floor -> $N3 (Day-10 engine half + onboarding non-visual port)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```
Report `.planning/redesign/port-c3-engines-report.md` (hashes, hunk-by-hunk table applied/proposed, totals, the two proposal paths). REVIEW GATE on `git diff ui-ux-audit-polish..port/day10-engine`. Then `git switch ui-ux-audit-polish && git merge --ff-only port/day10-engine`. Run `scripts/ship-check.sh` once on mainline end-to-end (it runs the iOS suite, backend tests, and a Release build): expect all green with the new floors.

---

### Task 8: C4 — Merge the updated mainline into the redesign branch

**Files:**
- Worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09`
- Expected conflicts (recon §3.4): `scripts/ship-check.sh`, `Tithe.xcodeproj/project.pbxproj`, `Tithe/TitheApp.swift`, `Tithe/Screens/Habits/HabitsView.swift`

**Interfaces:**
- Consumes: mainline at the Task 7 fast-forward.
- Produces: `redesign-2026-09` contains `HabitsService`, `SchemaV5` (inert), `SharedMoment`/`CommunityFeedService`, `FitnessStandingKind.alert`, `AuditResult`, `StartingScheduleBuilder` — every engine Part 2 wires against.

- [ ] **Step 1: Merge**

```bash
cd /Users/irelandmcgill/Tithe/.claude/worktrees/redesign && git status --short | wc -l   # 0
git merge --no-ff ui-ux-audit-polish 2>&1 | tail -8
git diff --name-only --diff-filter=U
```
Expected: conflicts only in the four named files.

- [ ] **Step 2: Resolve each conflict deliberately**

- `scripts/ship-check.sh`: keep the redesign branch's comment history AND mainline's new history lines; set `MIN_IOS_TESTS` to a PLACEHOLDER of the redesign value for now — it is re-measured in Step 4 — and `MIN_BACKEND_TESTS` to mainline's `B`.
- `Tithe/TitheApp.swift`: mainline adds `@StateObject private var habitsService: HabitsService`, the `HabitsService()` + `configure(modelContext:)` setup in `init`, and `.environmentObject(habitsService)` on the root. The redesign extracted the root into `gatedRootContent` (`TitheApp.swift:434` on the redesign branch): put `.environmentObject(habitsService)` on the view `gatedRootContent` returns, keep the redesign's DEBUG router branch above it untouched.
- `Tithe/Screens/Habits/HabitsView.swift`: keep the redesign's `.faintPreRedesign` call-site patch; take mainline's other changes.
- `Tithe.xcodeproj/project.pbxproj`: take BOTH sides' file registrations (new test files from the ports + the redesign's); then verify with `xcodebuild -list -project Tithe.xcodeproj` and a Debug build. If the project fails to parse, open the conflict hunks and ensure every PBXBuildFile has a matching PBXFileReference and Sources entry; do not "resolve" by dropping one side.
```bash
git add scripts/ship-check.sh Tithe/TitheApp.swift Tithe/Screens/Habits/HabitsView.swift Tithe.xcodeproj/project.pbxproj
xcodebuild -list -project Tithe.xcodeproj | head -5
xcodebuild build -scheme Tithe -destination "$DEST" -derivedDataPath "$DD" -quiet 2>&1 | grep -E "error:|BUILD" | tail -3
```

- [ ] **Step 3: Full suite, Release build, visual 0-change**

```bash
RB="$DD/c4.xcresult"
xcodebuild test -scheme Tithe -destination "$DEST" -derivedDataPath "$DD" -resultBundlePath "$RB" 2>&1 | tail -2
N4=$(xcrun xcresulttool get test-results summary --path "$RB" | sed -nE 's/.*"totalTestCount" *: *([0-9]+).*/\1/p' | head -1); echo "$N4"
xcodebuild build -scheme Tithe -configuration Release -destination "$DEST" -derivedDataPath "$DD" -quiet 2>&1 | grep -E "error:|BUILD" | tail -2
```
Expected: 0 failed; `N4` ≈ 1793 + (N3 − 1321) (redesign pins + all ported tests; any double-counted class would show as a duplicate-symbol build error first). Release builds. Then re-capture all 99 nodes and:
```bash
cd /Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/_claude_code/tools && node compare.mjs --all | tail -2
```
Expected: `22 screen(s) not passing.` (77/99) — the ports are non-visual; any movement is a defect to diagnose before committing.

- [ ] **Step 4: Floor and commit the merge**

```bash
sed -i '' "s/^MIN_IOS_TESTS=.*/MIN_IOS_TESTS=$N4/" scripts/ship-check.sh && git add scripts/ship-check.sh
git commit -m "merge: ui-ux-audit-polish (habits engine, community rules, Day-10 engine half, onboarding models) into redesign-2026-09; floor -> $N4

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
git log --oneline -1 && git status --short | wc -l
```
Append a dated paragraph to `.planning/redesign/progress.md` (merge hash, N4, 77/99 unchanged, the four conflict resolutions in one line each) and commit `docs(redesign): ledger — C4 merge landed; Part 2 wiring plans next`.

---

## Self-review

**Spec coverage.** C0 → Task 1. C1 → Tasks 2–4 (schema inert: Task 2 Step 5). C2 → Task 5 (no deploy stated). C3 → Tasks 6–7 (money hunks → proposals; `e322721` read-before-port honoured). C4 → Task 8 (four conflicts named; 0-change visual proof). Hard stops preserved: schema enable (never), rules deploy (never), money proposals (Tasks 6–7), merge to ship branch (review gates before each fast-forward; the C7 merge and TestFlight are Part 2). Spec §4 verification standard: floors exact, xcresulttool counts, foreground, reports tracked — in every task. Spec §6 open items are carried, not settled (the fitness single-unit proposal is flagged as Part 2 critical path).

**Gaps:** C5–C7 are NOT in this plan by design (one plan per section follows once C4 lands, because the mapping layers depend on the merged symbols). `739344a`'s fitness model decision must be ruled before the Branches section of Part 2.

**Placeholders scanned:** the only unfixed values are measured test totals (`N`, `N2`, `N3`, `N4`, `B`) — each is read from a result bundle in its own step, never guessed.

**Type consistency:** `HabitsService` / `HabitRecord` / `isBindingSchemaLive` as on the lane (Task 2); `FitnessStandingKind.alert` (Task 6); `TermsCell` introduced in Task 1 and named identically where Part 2 will consume it.
