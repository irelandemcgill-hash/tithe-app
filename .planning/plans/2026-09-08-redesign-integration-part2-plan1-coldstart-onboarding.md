# Redesign Integration — Part 2, Plan 1: Cold Start + Onboarding wiring

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Behind a Debug-only compile flag, route the shipped onboarding state machine through the 16 redesign onboarding screens and the cold-start gate through the redesign Screen Time gate, wired to the shipped services, with every wired node captured from real state and diffed against its reference.

**Architecture:** One compile-time flag (`REDESIGN_ENABLED`, in the project's Debug configuration only) switches exactly two route points in `TitheApp.swift`: Gate 1's onboarding root and cover 1's re-authorization gate. A new `RedesignOnboardingContainerView` switches over the shipped `OnboardingState.currentScreen` and renders the redesign screen for each of the 16 Phase-1/2 nodes, falling back to the shipped view for every screen whose section is not yet wired (branches, convergence). Shipped views stay compiled on the `#else` side so Release is unchanged. Mapping is thin: `TitheMethod ↔ RedesignOnboardingPath`, redesign audit answers → the shipped `AuditResult`, permission steps → the three shipped services. A Debug launch argument seeds `OnboardingState` so the diff loop captures each node through the real route.

**Tech Stack:** SwiftUI / Swift 5 (iOS 17+), XCTest, `xcodebuild` + `xcrun xcresulttool`, Playwright-based `compare.mjs` diff loop in the design drop.

**Spec:** `.planning/redesign/2026-09-07-integration-design.md` (approach C, step C5, sections Cold start → Onboarding). Recon: `.planning/redesign/integration-recon.md` §0, §1 (Phases 1–2), §2.2–2.3, §4.4. Entry criteria: `.planning/redesign/integration-part1-review.md` §9 and `.planning/redesign/part2-entry-notes.md`.

## Global Constraints

- Money-path HARD GATE (never modified): `Tithe/Services/SessionService.swift`, `Tithe/Services/ConsequenceService.swift`, `Tithe/Models/ConsequenceRecord.swift`, `Tithe/Views/FitnessExitDecisionView.swift`, `Tithe/Views/ConsequenceConfirmationView.swift`, anything Dwolla/Plaid/StoreKit/settlement. `CopyBank.WitnessConsent` and the pledge untouchable. `HabitsService.isBindingSchemaLive` stays `false`. No Firestore deploy. No push.
- The flag is compile-time and Debug-only: `SWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG REDESIGN_ENABLED $(inherited)"` on the PROJECT-level Debug configuration (`Tithe.xcodeproj/project.pbxproj:2795`, the block ending `name = Debug;` at `:2798`); Release configurations untouched. Every `#if REDESIGN_ENABLED` carries an `#else` branch that is the shipped code, byte-identical to before (pinned).
- Copy is FINAL: the redesign screens already carry their byte-verbatim strings; wiring passes data, never strings it invents. Banned words (failure, punishment, fine, streak, discipline, guilt, owed), "window", em dashes, exclamation points, emoji: none in any new string.
- Redesign screens keep their explicit inputs (Part 1 Task 1): no `ScreenFixtures` outside `Tithe/Debug/` (pinned by `ReleaseFixtureBoundaryPinTests`). Mapping code lives in `Tithe/Screens/Redesign/Integration/` (new directory).
- Visual gate per wired node (FD-11 + FD-16 tiers: photo ≤4.5%, text ≤2.5%; masks + per-reference lip crop in the tool): capture through the REAL route from seeded state, diff with `node compare.mjs <node>` from `/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/_claude_code/tools/`; the seeded-route shot must be byte-identical (0 px) to the same node's fixture-route shot — any difference is a mapping defect. Settle 4.0s before every screenshot; landmark-measure every shot; `shasum` the binary before "after" captures.
- Builds and tests in the FOREGROUND with timeouts; counts from `xcrun xcresulttool get test-results summary --path <bundle>`; a `-only-testing:` typo runs zero tests (check executed count); never `CODE_SIGNING_ALLOWED=NO`. Every pin has a named mutant, run, seen to fail its own pin, restored `shasum`-verified. Floor `MIN_IOS_TESTS` (`scripts/ship-check.sh`, now ~line 20 after the split) equals the measured total exactly, one `chore(gate):` commit per bump; history line appended to `scripts/ship-check-history.md`.
- Lane: worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09` (HEAD `c891075`, floor 1866). DerivedData `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a`; simulator: create `tithe-p2a-sim` (iPhone 16 Pro, iOS 26.2 runtime `com.apple.CoreSimulator.SimRuntime.iOS-26-2`), `-destination "id=<UDID>"`; bundle id `com.takeyourtithe.tithe`. Status-bar override per `_claude_code/05-VISUAL-VERIFICATION.md` §2.
- ANY restricted git op (`reset --hard`, `checkout -- <tracked file you did not edit>`, `stash drop`, `clean`, `push`) = STOP and report BLOCKED. Every commit message ends with `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.

Capture recipe (used by every visual step; `$UDID`, `$DROP` = the drop root above):
```bash
xcrun simctl terminate "$UDID" com.takeyourtithe.tithe 2>/dev/null
xcrun simctl launch "$UDID" com.takeyourtithe.tithe --args <ARGS>
sleep 4
xcrun simctl io "$UDID" screenshot --type=png "$DROP/build/shots/<node>.png"
```
Fixture route: `<ARGS>` = `-titheScreen <node>`. Seeded route (this plan adds it): `<ARGS>` = `-titheSeedOnboarding <OnboardingScreen rawValue name> [-titheSeedMethod future|wellbeing|cause]`.

---

## File structure

| file | responsibility |
|---|---|
| `Tithe.xcodeproj/project.pbxproj` (project Debug config) | adds `REDESIGN_ENABLED` compilation condition (Debug only) |
| `Tithe/TitheApp.swift` | two `#if REDESIGN_ENABLED` route points (Gate 1 root `:454`, cover 1 `:581`); the `#if DEBUG` onboarding seed |
| `Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift` | `TitheMethod ↔ RedesignOnboardingPath` (pure) |
| `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` | the switch over `OnboardingState.currentScreen`; shipped fallbacks |
| `Tithe/Screens/Redesign/Integration/RedesignAuditFlow.swift` | five audit screens as one sub-flow; builds and saves `AuditResult` |
| `Tithe/Screens/Redesign/Integration/RedesignAuditMapping.swift` | redesign answers → `AuditResult` (pure) |
| `Tithe/Screens/Redesign/Integration/RedesignPermissionsBridge.swift` | `PermissionsScreen.Step` → the three shipped services |
| `Tithe/Debug/OnboardingSeed.swift` | `#if DEBUG` launch-arg seeding of `OnboardingState` |
| `TitheTests/RedesignFlagPinTests.swift` | flag-in-Debug-only pin; every `#if REDESIGN_ENABLED` has an `#else` |
| `TitheTests/RedesignPathMappingTests.swift`, `RedesignAuditMappingTests.swift`, `RedesignOnboardingContainerPinTests.swift`, `OnboardingSeedTests.swift` | pins per task |
| `.planning/redesign/part2-plan1-report.md` | section report: per-node table, seeded-vs-fixture 0-px proof, open questions |

---

### Task 1: The flag and its pin

**Files:**
- Modify: `Tithe.xcodeproj/project.pbxproj:2795` (project Debug config only)
- Create: `TitheTests/RedesignFlagPinTests.swift`

**Interfaces:**
- Produces: the compilation condition `REDESIGN_ENABLED`, true in Debug builds only. Later tasks write `#if REDESIGN_ENABLED … #else … #endif` at route points.

- [ ] **Step 1: Write the failing pin**

`TitheTests/RedesignFlagPinTests.swift`:
```swift
import XCTest

/// Part 2 plan 1, Task 1. `REDESIGN_ENABLED` is a compile-time flag that exists ONLY in the
/// project's Debug configuration, so Release ships the untouched path. Two pins:
/// (1) the pbxproj carries the flag in every `name = Debug;` build-settings block that sets
///     `SWIFT_ACTIVE_COMPILATION_CONDITIONS`, and in NO Release block;
/// (2) every `#if REDESIGN_ENABLED` in `Tithe/` is paired with an `#else` before its `#endif`,
///     so the shipped branch always compiles.
final class RedesignFlagPinTests: XCTestCase {
    private var repoRoot: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    }

    func test_flagIsSetInDebugConfigurationsOnly() throws {
        let pbx = try String(contentsOf: repoRoot.appendingPathComponent("Tithe.xcodeproj/project.pbxproj"), encoding: .utf8)
        // Split into build-settings blocks: each `isa = XCBuildConfiguration;` ... `name = X;`
        let blocks = pbx.components(separatedBy: "isa = XCBuildConfiguration;").dropFirst()
        var debugWithConditions = 0, debugWithFlag = 0, releaseWithFlag = 0
        for b in blocks {
            let isDebug = b.contains("name = Debug;"), isRelease = b.contains("name = Release;")
            let hasConditions = b.contains("SWIFT_ACTIVE_COMPILATION_CONDITIONS")
            let hasFlag = b.contains("REDESIGN_ENABLED")
            if isDebug && hasConditions { debugWithConditions += 1; if hasFlag { debugWithFlag += 1 } }
            if isRelease && hasFlag { releaseWithFlag += 1 }
        }
        XCTAssertGreaterThan(debugWithConditions, 0, "sweep guard: expected at least one Debug block with compilation conditions")
        XCTAssertEqual(debugWithFlag, debugWithConditions, "every Debug block that sets conditions must carry REDESIGN_ENABLED")
        XCTAssertEqual(releaseWithFlag, 0, "REDESIGN_ENABLED must never appear in a Release block")
    }

    func test_everyRedesignEnabledIfHasAnElse() throws {
        let root = repoRoot.appendingPathComponent("Tithe")
        let files = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)!
            .compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
        XCTAssertGreaterThan(files.count, 100, "sweep guard")
        var offenders: [String] = []
        var sites = 0
        for f in files {
            let lines = try String(contentsOf: f, encoding: .utf8).components(separatedBy: "\n")
            var depthStack: [(line: Int, isFlag: Bool, sawElse: Bool)] = []
            for (i, raw) in lines.enumerated() {
                let l = raw.trimmingCharacters(in: .whitespaces)
                if l.hasPrefix("#if ") { depthStack.append((i + 1, l.contains("REDESIGN_ENABLED"), false)) }
                else if l.hasPrefix("#else"), !depthStack.isEmpty { depthStack[depthStack.count - 1].sawElse = true }
                else if l.hasPrefix("#endif"), let top = depthStack.popLast() {
                    if top.isFlag { sites += 1; if !top.sawElse { offenders.append("\(f.lastPathComponent):\(top.line)") } }
                }
            }
        }
        XCTAssertEqual(offenders, [], "#if REDESIGN_ENABLED without #else:\n" + offenders.joined(separator: "\n"))
        // Task 1 lands zero sites; later tasks add them. Recorded so the count is visible.
        print("REDESIGN_ENABLED sites: \(sites)")
    }
}
```
Register the file in `project.pbxproj` with four consistent entries in the TitheTests target (copy `ReleaseFixtureBoundaryPinTests.swift`'s four entries with new ids), `plutil -lint` after.

- [ ] **Step 2: Run to verify RED**

```bash
RB="$DD/p2a-t1-red.xcresult"; xcodebuild test -scheme Tithe -destination "id=$UDID" -derivedDataPath "$DD" -resultBundlePath "$RB" -only-testing:TitheTests/RedesignFlagPinTests 2>&1 | grep -E "Executed|error" | tail -3
xcrun xcresulttool get test-results summary --path "$RB" | grep -E '"totalTestCount"|"failedTests"'
```
Expected: 2 executed, 1 failed (`test_flagIsSetInDebugConfigurationsOnly`: debugWithFlag 0 ≠ debugWithConditions).

- [ ] **Step 3: Add the flag**

In `Tithe.xcodeproj/project.pbxproj`, change line 2795 (inside the project-level Debug block that ends `name = Debug;` at `:2798`):
```
SWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG REDESIGN_ENABLED $(inherited)";
```
If other `name = Debug;` blocks set `SWIFT_ACTIVE_COMPILATION_CONDITIONS` (the pin counts them), add the flag to each; add it to NO Release block. `plutil -lint Tithe.xcodeproj/project.pbxproj`.

- [ ] **Step 4: GREEN + both configurations build**

Re-run Step 2's command → 2 executed, 0 failed. Then:
```bash
xcodebuild build -scheme Tithe -configuration Debug -destination "id=$UDID" -derivedDataPath "$DD" -quiet 2>&1 | grep -E "error:|BUILD" | tail -2
xcodebuild build -scheme Tithe -configuration Release -destination "id=$UDID" -derivedDataPath "$DD" -quiet 2>&1 | grep -E "error:|BUILD" | tail -2
```
Expected: both `BUILD SUCCEEDED` (no site uses the flag yet).

- [ ] **Step 5: Mutant, commit**

Mutant: add `REDESIGN_ENABLED` to one Release block's conditions → pin fails (`releaseWithFlag 1 ≠ 0`); restore byte-identical (`git diff --stat` shows only the intended line). Commit:
```bash
git add Tithe.xcodeproj/project.pbxproj TitheTests/RedesignFlagPinTests.swift
git commit -m "feat(redesign): REDESIGN_ENABLED compile flag, Debug configuration only, with structural pins

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

---

### Task 2: Path mapping, the onboarding container, Gate 1 route point, and the seed (8 statement nodes)

**Files:**
- Create: `Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift`, `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift`, `Tithe/Debug/OnboardingSeed.swift`, `TitheTests/RedesignPathMappingTests.swift`, `TitheTests/RedesignOnboardingContainerPinTests.swift`, `TitheTests/OnboardingSeedTests.swift`
- Modify: `Tithe/TitheApp.swift:452-454` (Gate 1 root), `Tithe/TitheApp.swift` `#if DEBUG` router region (`:718-753`) for the seed
- Nodes wired: `manifesto`, `thesis`, `problem`, `tagline`, `howItWorks`, `fork`, `pathConcrete`, `theDeal`

**Interfaces:**
- Consumes: `OnboardingState` (`Tithe/OnboardingState.swift`): `@Published var currentScreen: OnboardingScreen` (`:178`), `@Published var selectedMethod: TitheMethod?` (`:210`), `isOnboardingComplete` (`:214`), `func advance()` (`:528`), `func goBack()` (`:543`), `func skipAlgorithmAudit()` (`:583`); `enum TitheMethod { case future, wellbeing, cause }` (`:52-55`); `enum OnboardingScreen` (`:76-118`, 23 cases); the shipped `OnboardingContainerView` (`Tithe/OnboardingContainerView.swift:3-104`) as the fallback and the reference for how each case is constructed; redesign screens: `ManifestoScreen(onComplete:)`, `ThesisScreen/ProblemScreen/TaglineScreen/HowItWorksScreen(primaryAction:backAction:)`, `ForkScreen(initialSelection:primaryAction:backAction:)` (`primaryAction: (RedesignOnboardingPath) -> Void`), `PathConcreteScreen/TheDealScreen(path:primaryAction:backAction:)`; `enum RedesignOnboardingPath { case future, fitness, philanthropy }` (`Tithe/Components/Redesign/OnboardingContentBlocks.swift:25-28`).
- Produces: `RedesignPathMapping.path(for: TitheMethod) -> RedesignOnboardingPath` and `.method(for: RedesignOnboardingPath) -> TitheMethod`; `struct RedesignOnboardingContainerView: View` (reads `OnboardingState` from the environment exactly as the shipped container does — copy its property wrapper line); `OnboardingSeed.apply(to: OnboardingState, arguments: [String]) -> Bool` (`#if DEBUG`); launch args `-titheSeedOnboarding <name>` and `-titheSeedMethod <future|wellbeing|cause>`.

- [ ] **Step 1: Failing mapping test**

`TitheTests/RedesignPathMappingTests.swift`:
```swift
import XCTest
@testable import Tithe

final class RedesignPathMappingTests: XCTestCase {
    func test_methodToPathIsTotalAndOrdered() {
        XCTAssertEqual(RedesignPathMapping.path(for: .future), .future)
        XCTAssertEqual(RedesignPathMapping.path(for: .wellbeing), .fitness)
        XCTAssertEqual(RedesignPathMapping.path(for: .cause), .philanthropy)
    }
    func test_roundTripsEveryCase() {
        for m in TitheMethod.allCases { XCTAssertEqual(RedesignPathMapping.method(for: RedesignPathMapping.path(for: m)), m) }
        for p in RedesignOnboardingPath.allCases { XCTAssertEqual(RedesignPathMapping.path(for: RedesignPathMapping.method(for: p)), p) }
    }
}
```
Run `-only-testing:TitheTests/RedesignPathMappingTests` → compile error (type missing) = RED.

- [ ] **Step 2: Mapping**

`Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift`:
```swift
import Foundation

/// Part 2 plan 1, Task 2. The shipped onboarding stores `TitheMethod` (`OnboardingState.swift:52`);
/// the redesign screens speak `RedesignOnboardingPath` (`OnboardingContentBlocks.swift:25`).
/// Order is load-bearing on both sides (Future → Fitness → Philanthropy); this is the only bridge.
enum RedesignPathMapping {
    static func path(for method: TitheMethod) -> RedesignOnboardingPath {
        switch method {
        case .future: return .future
        case .wellbeing: return .fitness
        case .cause: return .philanthropy
        }
    }
    static func method(for path: RedesignOnboardingPath) -> TitheMethod {
        switch path {
        case .future: return .future
        case .fitness: return .wellbeing
        case .philanthropy: return .cause
        }
    }
}
```
Register in `project.pbxproj` (app target). Run Step 1 → 2 passed.

- [ ] **Step 3: Failing container pin**

`TitheTests/RedesignOnboardingContainerPinTests.swift`:
```swift
import XCTest

/// The redesign container must switch over EVERY `OnboardingScreen` case (exhaustive switch, no
/// `default:`), and every case not yet wired must render the SAME shipped view the shipped
/// container renders (fallback parity), so nothing disappears behind the flag.
final class RedesignOnboardingContainerPinTests: XCTestCase {
    private var repoRoot: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }
    private func source(_ rel: String) throws -> String { try String(contentsOf: repoRoot.appendingPathComponent(rel), encoding: .utf8) }

    func test_switchIsExhaustiveWithNoDefault() throws {
        let s = try source("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift")
        XCTAssertTrue(s.contains("switch state.currentScreen {"))
        XCTAssertFalse(s.contains("default:"), "exhaustive switch required — a new OnboardingScreen case must be routed deliberately")
        let enumSrc = try source("Tithe/OnboardingState.swift")
        let cases = enumSrc.components(separatedBy: "\n").filter { $0.trimmingCharacters(in: .whitespaces).hasPrefix("case ") && $0.contains("//") == false || $0.contains("case ") }
            .compactMap { line -> String? in
                let t = line.trimmingCharacters(in: .whitespaces)
                guard t.hasPrefix("case ") else { return nil }
                let name = t.dropFirst(5).split(whereSeparator: { $0 == " " || $0 == "=" || $0 == "/" }).first.map(String.init)
                return name
            }
        // Only OnboardingScreen's cases (the enum starts at `enum OnboardingScreen` and ends at its first `}` line)
        let start = enumSrc.range(of: "enum OnboardingScreen")!.lowerBound
        let body = enumSrc[start...]
        let bodyEnd = body.range(of: "\n}")!.lowerBound
        let enumBody = String(body[..<bodyEnd])
        let screenCases = enumBody.components(separatedBy: "\n").compactMap { line -> String? in
            let t = line.trimmingCharacters(in: .whitespaces)
            guard t.hasPrefix("case ") else { return nil }
            return String(t.dropFirst(5).prefix { $0.isLetter || $0.isNumber })
        }
        XCTAssertGreaterThan(screenCases.count, 20, "sweep guard")
        for c in screenCases { XCTAssertTrue(s.contains("case .\(c):"), "container is missing `case .\(c):`") }
        _ = cases
    }

    func test_unwiredCasesFallBackToTheShippedViews() throws {
        let s = try source("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift")
        // Plan 1 wires 16 nodes; these stay on the shipped views until their plans land:
        for shipped in ["Screen9_Amount()", "Screen13_Paywall()", "StartingScheduleFlowView(", "Screen14_Celebration()", "Screen9C_CharityPicker()", "Screen8_AppSelection()"] {
            XCTAssertTrue(s.contains(shipped), "fallback missing: \(shipped)")
        }
    }
}
```
Run → RED (file missing).

- [ ] **Step 4: The container**

`Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` — copy the shipped container's environment/state declaration (`Tithe/OnboardingContainerView.swift:3-7`: the `@EnvironmentObject`/`@ObservedObject` line for `state`, verbatim), then:
```swift
import SwiftUI

/// Part 2 plan 1. Same state machine as `OnboardingContainerView` (`OnboardingState.currentScreen`),
/// redesign screens for the nodes this plan wires, the SHIPPED view for every other case
/// (fallback parity pinned by `RedesignOnboardingContainerPinTests`). Reached only behind
/// `REDESIGN_ENABLED` (Gate 1, `TitheApp.swift`).
struct RedesignOnboardingContainerView: View {
    // <copy the shipped container's `state` declaration line here, verbatim>

    var body: some View {
        Group {
            switch state.currentScreen {
            case .manifesto:
                ManifestoScreen(onComplete: { state.advance() })
            case .thesis:
                ThesisScreen(primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .problem:
                ProblemScreen(primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .tagline:
                TaglineScreen(primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .intent:
                Screen5_Intent()                                   // orphaned in the shipped flow; parity
            case .howItWorks:
                HowItWorksScreen(primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .redirect:
                ForkScreen(initialSelection: state.selectedMethod.map(RedesignPathMapping.path(for:)),
                           primaryAction: { path in state.selectedMethod = RedesignPathMapping.method(for: path); state.advance() },
                           backAction: { state.goBack() })
            case .pathConcrete:
                PathConcreteScreen(path: RedesignPathMapping.path(for: state.selectedMethod ?? .future),
                                   primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .theDeal:
                TheDealScreen(path: RedesignPathMapping.path(for: state.selectedMethod ?? .future),
                              primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .algorithmAudit:
                AuditFlowView(onComplete: { state.advance() }, onSkip: { state.skipAlgorithmAudit() })   // Task 3 replaces
            case .familyControls:
                PermissionsSequenceView()                          // Task 4 replaces
            case .appSelection:
                Screen8_AppSelection()                             // Task 5: stays shipped (founder question)
            case .signIn:
                Screen3_SignIn()                                   // Task 4 replaces
            case .amount: Screen9_Amount()
            case .kycCollection: Color.clear.onAppear { state.advance() }      // parity with the shipped container
            case .linkAccounts: Screen11_LinkAccounts()            // <use the exact view the shipped container uses at its `.linkAccounts` case>
            case .healthKitPriming: Color.clear.onAppear { state.advance() }
            case .fitnessConfig: Screen10B_FitnessConfig()         // <exact shipped view per the shipped container>
            case .notifications: Color.clear.onAppear { state.advance() }
            case .paywall: Screen13_Paywall()
            case .startingSchedule: StartingScheduleFlowView(onSuede: true, onFinish: { state.advance() })
            case .celebration: Screen14_Celebration()
            case .charityPicker: Screen9C_CharityPicker()
            }
        }
    }
}
```
For every fallback case, the view expression must be the EXACT expression the shipped container uses for that case (read `Tithe/OnboardingContainerView.swift:12-102` and copy; the two `<…>` placeholders above are to be replaced by those exact expressions — they are visible in that file). Register the file (app target). The `ForkScreen` `initialSelection` type is `RedesignOnboardingPath?` (`ForkScreen.swift:52`).

- [ ] **Step 5: Gate 1 route point**

`Tithe/TitheApp.swift:452-454` currently:
```swift
        } else if !onboardingState.isOnboardingComplete {
            OnboardingContainerView()
```
becomes:
```swift
        } else if !onboardingState.isOnboardingComplete {
            #if REDESIGN_ENABLED
            RedesignOnboardingContainerView()
            #else
            OnboardingContainerView()
            #endif
```
(keep whatever modifiers follow the shipped call, applied to both branches identically — if the shipped line carries modifiers, wrap the `#if` inside a `Group { … }` and apply the modifiers to the Group).

- [ ] **Step 6: The seed (DEBUG only) and its test**

`Tithe/Debug/OnboardingSeed.swift`:
```swift
#if DEBUG
import Foundation

/// Part 2 plan 1. `-titheSeedOnboarding <OnboardingScreen case name>` puts the shipped state
/// machine on that screen (and `-titheSeedMethod future|wellbeing|cause` sets the path) so the
/// diff loop can capture a node THROUGH THE REAL ROUTE instead of the fixture router.
enum OnboardingSeed {
    static func screen(named name: String) -> OnboardingScreen? {
        OnboardingScreen.allCases.first { "\($0)" == name }
    }
    static func method(named name: String) -> TitheMethod? {
        switch name { case "future": return .future; case "wellbeing": return .wellbeing; case "cause": return .cause; default: return nil }
    }
    /// Returns true when a seed was applied.
    @discardableResult
    static func apply(to state: OnboardingState, arguments: [String]) -> Bool {
        guard let name = arguments.value(after: "-titheSeedOnboarding"), let screen = screen(named: name) else { return false }
        state.isOnboardingComplete = false
        if let m = arguments.value(after: "-titheSeedMethod").flatMap(method(named:)) { state.selectedMethod = m }
        state.currentScreen = screen
        return true
    }
}
#endif
```
(`arguments.value(after:)` already exists — it is what `TitheApp.swift:729` uses; reuse it.) In `TitheApp.swift`, inside the existing `#if DEBUG` region of `body` (`:718-753`), BEFORE the `-titheScreen` check, add:
```swift
                let _ = OnboardingSeed.apply(to: onboardingState, arguments: ProcessInfo.processInfo.arguments)
```
(or the equivalent in `init`/`onAppear` if `body` cannot host it — the seed must run before Gate 1 evaluates `isOnboardingComplete`; read how `onboardingState` is created at `TitheApp.swift` `init` and place the call right after it under `#if DEBUG`).

`TitheTests/OnboardingSeedTests.swift`:
```swift
import XCTest
@testable import Tithe

final class OnboardingSeedTests: XCTestCase {
    func test_seedSetsScreenAndMethod() {
        let state = OnboardingState()   // if the initializer needs dependencies, use the same test constructor other OnboardingState tests use (grep TitheTests for "OnboardingState(")
        let applied = OnboardingSeed.apply(to: state, arguments: ["x", "-titheSeedOnboarding", "theDeal", "-titheSeedMethod", "cause"])
        XCTAssertTrue(applied)
        XCTAssertEqual(state.currentScreen, .theDeal)
        XCTAssertEqual(state.selectedMethod, .cause)
        XCTAssertFalse(state.isOnboardingComplete)
    }
    func test_noArgumentIsNoOp() {
        let state = OnboardingState()
        let before = state.currentScreen
        XCTAssertFalse(OnboardingSeed.apply(to: state, arguments: ["x"]))
        XCTAssertEqual(state.currentScreen, before)
    }
    func test_everyScreenNameResolves() {
        for s in OnboardingScreen.allCases { XCTAssertEqual(OnboardingSeed.screen(named: "\(s)"), s) }
    }
}
```
Register both files. Run `-only-testing:TitheTests/OnboardingSeedTests -only-testing:TitheTests/RedesignOnboardingContainerPinTests -only-testing:TitheTests/RedesignFlagPinTests` → all pass (flag pin now counts 1 site with an `#else`).

- [ ] **Step 7: Build both configurations; suite**

Debug and Release builds both `BUILD SUCCEEDED`. Full suite → record total (expect 1866 + 7).

- [ ] **Step 8: Visual proof through the real route (8 nodes)**

For each of `manifesto thesis problem tagline howItWorks fork pathConcrete theDeal`, with the OnboardingScreen names `manifesto thesis problem tagline howItWorks redirect pathConcrete theDeal` (note `fork` = `.redirect`):
```bash
# fixture route (baseline)
<capture with -titheScreen <node>>  → $DROP/build/shots/<node>.png ; cp to $DROP/build/shots-fixture/<node>.png
# seeded route
<capture with -titheSeedOnboarding <screenName> -titheSeedMethod future> → $DROP/build/shots/<node>.png
cmp $DROP/build/shots-fixture/<node>.png $DROP/build/shots/<node>.png && echo "<node> 0 px"
cd $DROP/_claude_code/tools && node compare.mjs <node>
```
Expected: `cmp` silent (byte-identical) for all 8; `compare.mjs` numbers equal the current table (manifesto 1.13, thesis, problem 3.79 …). `fork` seeded with `-titheSeedMethod future` must show Future selected exactly as the fixture does; if the fixture shows no selection, seed without the method arg. Any non-identical pair: the mapping passed something different from the fixture — fix the mapping, never the screen.

- [ ] **Step 9: Mutants, commits**

Mutants: (a) in `RedesignPathMapping.method(for:)` swap `.fitness → .cause` → mapping test fails; (b) delete the `#else` at Gate 1 → flag pin fails; (c) in the container replace `case .celebration: Screen14_Celebration()` with `EmptyView()` → fallback pin fails. Restore each byte-identical.
```bash
git add Tithe/Screens/Redesign/Integration Tithe/Debug/OnboardingSeed.swift Tithe/TitheApp.swift TitheTests/RedesignPathMappingTests.swift TitheTests/RedesignOnboardingContainerPinTests.swift TitheTests/OnboardingSeedTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(redesign): onboarding container behind REDESIGN_ENABLED — 8 statement nodes on OnboardingState, path mapping, DEBUG seed

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

---

### Task 3: The audit sub-flow (5 nodes) → `AuditResult`

**Files:**
- Create: `Tithe/Screens/Redesign/Integration/RedesignAuditMapping.swift`, `Tithe/Screens/Redesign/Integration/RedesignAuditFlow.swift`, `TitheTests/RedesignAuditMappingTests.swift`
- Modify: `RedesignOnboardingContainerView.swift` (`.algorithmAudit` case)
- Nodes: `auditIntro`, `auditPlatforms`, `auditRatings`, `auditCommitments`, `auditNoted`

**Interfaces:**
- Consumes: `AuditIntroScreen(primaryAction:skipAction:backAction:)`; `AuditPlatformsScreen(initialSelection: Set<String>, primaryAction: (Set<String>) -> Void, skipAction:, backAction:)`; `AuditRatingsScreen(platforms: [String], primaryAction: ([String: AuditRatingValue]) -> Void, backAction:)` with `enum AuditRatingValue: String { case worthIt, notSure, notWorthIt }` (`AuditContentBlocks.swift:220`); `AuditCommitmentsScreen(initialSelection: Set<String>, primaryAction: (Set<String>) -> Void, backAction:)`; `AuditNotedScreen(commitments: [AuditCommitmentOption], primaryAction:, backAction:)`; shipped `struct AuditResult` (`Tithe/Models/AuditResult.swift:11-70`: `selectedPlatforms: Set<String>`, `ratings: [String: [Int]]`, `commitments: Set<String>`, `wants: [String]`, `platformVerdicts: [String: String]`, `completedAt: Date`, `init(...)` at `:49` — read the full parameter list); `AuditResultStore().save(_:)` (`Tithe/Services/AuditResultStore.swift:15`), `.load()` (`:22`); shipped `AuditFlowView.Step` order `intro, platforms, ratings, commitments, noted` (`Tithe/Screens/AuditFlowView.swift:22`).
- Produces: `RedesignAuditMapping.result(platforms: Set<String>, ratings: [String: AuditRatingValue], commitments: Set<String>, now: Date) -> AuditResult` (pure); `struct RedesignAuditFlow: View` (`onComplete: () -> Void`, `onSkip: () -> Void`).

- [ ] **Step 1: Failing mapping test**

```swift
import XCTest
@testable import Tithe

final class RedesignAuditMappingTests: XCTestCase {
    func test_verdictsLandInPlatformVerdictsAndPlatformsAreKept() {
        let r = RedesignAuditMapping.result(platforms: ["Instagram", "TikTok"],
                                            ratings: ["Instagram": .notWorthIt, "TikTok": .notSure],
                                            commitments: ["mornings"], now: Date(timeIntervalSince1970: 0))
        XCTAssertEqual(r.selectedPlatforms, ["Instagram", "TikTok"])
        XCTAssertEqual(r.platformVerdicts, ["Instagram": "notWorthIt", "TikTok": "notSure"])
        XCTAssertEqual(r.commitments, ["mornings"])
        XCTAssertEqual(r.ratings, [:], "the redesign has no per-question integer ratings; the legacy field stays empty")
        XCTAssertEqual(r.completedAt, Date(timeIntervalSince1970: 0))
        XCTAssertTrue(r.isRestorable)
    }
    func test_roundTripsThroughTheStoreCodec() throws {
        let r = RedesignAuditMapping.result(platforms: ["X"], ratings: ["X": .worthIt], commitments: [], now: Date(timeIntervalSince1970: 1))
        let data = try JSONEncoder().encode(r); let back = try JSONDecoder().decode(AuditResult.self, from: data)
        XCTAssertEqual(back, r)
    }
}
```
RED (type missing).

- [ ] **Step 2: Mapping**

```swift
import Foundation

/// Part 2 plan 1, Task 3. The redesign audit asks one verdict per platform; the shipped model
/// stores that in `AuditResult.platformVerdicts` (added by the onboarding lane's additive model,
/// ported in Part 1 Task 7). `ratings` (the legacy per-question integers) stays empty and
/// `wants` carries the commitments in selection order — read `AuditResult.swift:49` for the
/// init's exact parameters and defaults and fill any not named here with their defaults.
enum RedesignAuditMapping {
    static func result(platforms: Set<String>, ratings: [String: AuditRatingValue], commitments: Set<String>, now: Date) -> AuditResult {
        AuditResult(selectedPlatforms: platforms,
                    ratings: [:],
                    commitments: commitments,
                    wants: commitments.sorted(),
                    platformVerdicts: ratings.mapValues { $0.rawValue },
                    completedAt: now)
    }
}
```
If `AuditResult.init` orders or names parameters differently, match it exactly (the test defines the fields' values, not the init's shape). GREEN.

- [ ] **Step 3: The sub-flow view**

```swift
import SwiftUI

/// Five redesign audit screens as the one `.algorithmAudit` step of `OnboardingState`.
/// Step order mirrors the shipped `AuditFlowView.Step` (intro → platforms → ratings →
/// commitments → noted). Saves ONE `AuditResult` on the noted screen's primary action.
struct RedesignAuditFlow: View {
    var onComplete: () -> Void
    var onSkip: () -> Void
    private enum Step { case intro, platforms, ratings, commitments, noted }
    @State private var step: Step = .intro
    @State private var platforms: Set<String> = []
    @State private var ratings: [String: AuditRatingValue] = [:]
    @State private var commitments: Set<String> = []
    private let store = AuditResultStore()

    var body: some View {
        switch step {
        case .intro:
            AuditIntroScreen(primaryAction: { step = .platforms }, skipAction: onSkip, backAction: onSkip)
        case .platforms:
            AuditPlatformsScreen(initialSelection: platforms,
                                 primaryAction: { platforms = $0; step = .ratings },
                                 skipAction: onSkip, backAction: { step = .intro })
        case .ratings:
            AuditRatingsScreen(platforms: platforms.sorted(),
                               primaryAction: { ratings = $0; step = .commitments },
                               backAction: { step = .platforms })
        case .commitments:
            AuditCommitmentsScreen(initialSelection: commitments,
                                   primaryAction: { commitments = $0; step = .noted },
                                   backAction: { step = .ratings })
        case .noted:
            AuditNotedScreen(commitments: AuditCommitmentOption.options(for: commitments),   // read AuditCommitmentOption in AuditContentBlocks.swift for the real lookup; if none exists, add a static `func options(for ids: Set<String>) -> [AuditCommitmentOption]` beside it
                             primaryAction: { store.save(RedesignAuditMapping.result(platforms: platforms, ratings: ratings, commitments: commitments, now: Date())); onComplete() },
                             backAction: { step = .commitments })
        }
    }
}
```
`AuditRatingsScreen.platforms` is `[String]` ordered as the fixture orders them (`AuditRatingsScreen.fallbackPlatforms`, `:24`); use the SAME ordering rule as the fixture (read it) so the seeded capture matches. `backAction` on intro = `onSkip`? No — read the spec row `screens/02-onboarding.md` `auditIntro`: if the intro has a back control that returns to `theDeal`, pass `{ state.goBack() }` through a new `onBack` parameter instead; the container decides. Then in the container: `case .algorithmAudit: RedesignAuditFlow(onComplete: { state.advance() }, onSkip: { state.skipAlgorithmAudit() })` (+ `onBack` if added).

- [ ] **Step 4: Seed support for sub-steps**

Extend `OnboardingSeed` with `-titheSeedAuditStep intro|platforms|ratings|commitments|noted` and `-titheSeedAuditPlatforms "Instagram,TikTok"` read by `RedesignAuditFlow` (`#if DEBUG` initial values via `ProcessInfo`), so each of the five nodes captures through the real route. Extend `OnboardingSeedTests` with one test per new arg.

- [ ] **Step 5: Build, suite, visual proof (5 nodes)**

Seeded captures: `auditIntro` (`-titheSeedOnboarding algorithmAudit`), `auditPlatforms` (`… -titheSeedAuditStep platforms`), `auditRatings` (`… -titheSeedAuditStep ratings -titheSeedAuditPlatforms "<the fixture's platform list, exact strings from ScreenFixtures>"`), `auditCommitments`, `auditNoted` (`… -titheSeedAuditStep noted` with the fixture's commitments). Each byte-identical to its fixture-route shot; `compare.mjs` numbers unchanged. Then a functional check on the simulator: drive intro → platforms (pick two) → ratings → commitments → noted → primary, then read the saved result: `xcrun simctl get_app_container "$UDID" com.takeyourtithe.tithe data` and inspect the store's file (read `AuditResultStore.swift` for where it saves) — `selectedPlatforms` has the two picks and `platformVerdicts` the two verdicts. Record the JSON in the report.

- [ ] **Step 6: Mutants, commit**

Mutants: mapping drops `platformVerdicts` → test 1 fails; flow's noted `primaryAction` omits `store.save` → the functional check (Step 5) shows no file — record as a manual mutant with the observation. Commit `feat(redesign): audit sub-flow behind REDESIGN_ENABLED — five nodes on OnboardingState, AuditResult mapping`.

---

### Task 4: Sign-in and permissions (2 nodes)

**Files:**
- Create: `Tithe/Screens/Redesign/Integration/RedesignPermissionsBridge.swift`, `TitheTests/RedesignPermissionsBridgeTests.swift`
- Modify: `RedesignOnboardingContainerView.swift` (`.signIn`, `.familyControls`)
- Nodes: `signIn`, `permissions`

**Interfaces:**
- Consumes: `SignInScreen(toCreateAccount:toSignInWithApple:)` (`SignInScreen.swift:51-53`); the shipped `Screen3_SignIn.swift` (read it: the exact `AuthService` calls for Sign in with Apple and for the email path, and what it does on success — usually `state.advance()`); `PermissionsScreen(primaryAction: (Step) -> Void, laterAction:, backAction:)` with `enum Step { case screenTime, notifications, health, done }` (`PermissionsScreen.swift:57-58`); shipped `PermissionsSequenceView.swift` (read it: how it reaches `FocusAuthorizationService.requestAuthorization()` (`:277`), `NotificationService.requestAuthorization()` (`:104`), `HealthKitService.requestAuthorization()` (`:203`) — which are `@EnvironmentObject`s and which are singletons — and what it does at the end: `state.advance()`).
- Produces: `RedesignPermissionsBridge` — `@MainActor func request(_ step: PermissionsScreen.Step) async` dispatching to the three services exactly as the shipped sequence does; `SignInScreen` wired to the same `AuthService` entry points as `Screen3_SignIn`.

- [ ] **Step 1: Failing bridge test**

```swift
import XCTest
@testable import Tithe

final class RedesignPermissionsBridgeTests: XCTestCase {
    /// The bridge is a pure dispatcher; test it with recording fakes conforming to the same
    /// protocols the shipped sequence uses (FocusAuthorizationServiceProtocol exists at
    /// FocusAuthorizationService.swift:132; if the other two have no protocol, inject closures).
    func test_eachStepCallsExactlyItsService() async {
        var calls: [String] = []
        let bridge = RedesignPermissionsBridge(requestScreenTime: { calls.append("screenTime") },
                                               requestNotifications: { calls.append("notifications") },
                                               requestHealth: { calls.append("health") })
        await bridge.request(.screenTime); await bridge.request(.notifications); await bridge.request(.health); await bridge.request(.done)
        XCTAssertEqual(calls, ["screenTime", "notifications", "health"], ".done requests nothing")
    }
}
```
RED.

- [ ] **Step 2: Bridge**

```swift
import Foundation

/// Part 2 plan 1, Task 4. `PermissionsScreen` asks one permission per step; the shipped
/// `PermissionsSequenceView` reaches three services. This is the only place they meet.
struct RedesignPermissionsBridge {
    var requestScreenTime: () async -> Void
    var requestNotifications: () async -> Void
    var requestHealth: () async -> Void

    @MainActor
    func request(_ step: PermissionsScreen.Step) async {
        switch step {
        case .screenTime: await requestScreenTime()
        case .notifications: await requestNotifications()
        case .health: await requestHealth()
        case .done: break
        }
    }

    /// Production wiring — the same calls `PermissionsSequenceView` makes (cite its lines in a comment).
    static func live(focus: FocusAuthorizationService, notifications: NotificationService, health: HealthKitService) -> RedesignPermissionsBridge {
        RedesignPermissionsBridge(requestScreenTime: { await focus.requestAuthorization() },
                                  requestNotifications: { await notifications.requestAuthorization() },
                                  requestHealth: { await health.requestAuthorization() })
    }
}
```
GREEN. In the container:
```swift
case .familyControls:
    PermissionsScreen(primaryAction: { step in
        Task { await bridge.request(step); if step == .done { state.advance() } }
    }, laterAction: { state.advance() }, backAction: { state.goBack() })
```
where `bridge` = `RedesignPermissionsBridge.live(...)` built from the same environment objects / singletons the shipped sequence uses (declare them on the container exactly as `PermissionsSequenceView` declares them). Confirm from `screens/02-onboarding.md` `permissions` row whether "Later" advances or skips — use `state.advance()` unless the row says otherwise (report the citation). If `PermissionsScreen`'s `primaryAction(.done)` is what the screen fires on its final CTA, the `.done` branch advances; if the screen advances its own `step` internally after each grant, the bridge's request is awaited BEFORE the screen moves on — read `PermissionsScreen.swift:65-160` and wire so the OS prompt appears on the tap.

- [ ] **Step 3: Sign-in**

In the container, `case .signIn:` → `SignInScreen(toCreateAccount: { … }, toSignInWithApple: { … })` with the two closures calling exactly what `Screen3_SignIn.swift` calls (read it; copy the `AuthService` invocations verbatim, including any presentation of the email form — if the shipped screen presents `SignInView` as a sheet for email, present the same sheet from the container via `@State private var isPresentingEmailSignIn`). On success the shipped code advances the state — keep that. If the shipped flow's success path depends on `authService.currentUser` changing rather than a callback, wire the same `.onChange`.

- [ ] **Step 4: Build, suite, visual proof (2 nodes), functional check**

Seeded captures: `signIn` (`-titheSeedOnboarding signIn`), `permissions` (`-titheSeedOnboarding familyControls`): byte-identical to fixture-route shots. Functional: on the simulator, tap the Screen Time ask → the FamilyControls system sheet appears (screenshot it into the report); tap Later → the flow advances to `.appSelection`. Sign in with Apple cannot complete on a simulator without an account — record that the tap invokes the `AuthService` entry point (add a `#if DEBUG` log line only if one already exists in the shipped path; otherwise cite the call).

- [ ] **Step 5: Mutants, commit**

Mutants: bridge `.health` → calls notifications → test fails; container `.familyControls` `laterAction` → `{}` → a new pin `test_laterAdvances` (source-scan for `laterAction: { state.advance() }`) fails. Commit `feat(redesign): signIn and permissions behind REDESIGN_ENABLED — AuthService and the three permission services`.

---

### Task 5: Cold-start gate, appSelection decision, section report, floor

**Files:**
- Modify: `Tithe/TitheApp.swift:581` (cover 1), `scripts/ship-check.sh` (floor), `scripts/ship-check-history.md`
- Create: `.planning/redesign/part2-plan1-report.md`, `.planning/redesign/part2-plan1-founder-questions.md`
- Nodes: `gateScreenTime` (wired), `appSelection` (decision recorded, stays shipped), `splash` (shipped view reused — no change; recorded)

**Interfaces:**
- Consumes: `GateScreenTimeScreen(primaryAction:secondaryAction:)` (`GateScreenTimeScreen.swift:36-38`); cover 1 at `TitheApp.swift:581` presents `ReAuthorizationModalView` when `focusAuthService.isMembershipRevoked || !isAuthorized` (recon §0); the spec row `screens/01-cold-start.md` `gateScreenTime` (primary CTA "Restore access" → `requestAuthorization()`; the secondary control's action per that row — read it; if it opens Settings use `UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)` exactly as the shipped modal does if it does).

- [ ] **Step 1: Cover 1 route point**

At `TitheApp.swift:581` (read the shipped cover's content closure), wrap the content:
```swift
#if REDESIGN_ENABLED
GateScreenTimeScreen(primaryAction: { Task { await focusAuthService.requestAuthorization() } },
                     secondaryAction: { /* per 01-cold-start.md gateScreenTime row — same action the shipped modal's secondary control performs */ })
#else
ReAuthorizationModalView()   // <exact shipped expression at :581>
#endif
```
Both branches receive the same modifiers. Flag pin still passes (site 3 with `#else`).

- [ ] **Step 2: Visual proof for `gateScreenTime` through the real route**

Seeding the revoked state: read `FocusAuthorizationService` for a `#if DEBUG` override (grep `isMembershipRevoked`/`debug`); if none exists, add `-titheSeedRevokedScreenTime` handled in `#if DEBUG` in `TitheApp` that sets the published flag the cover reads (the smallest possible seam, pinned like `OnboardingSeed`). Capture → byte-identical to the fixture-route `gateScreenTime` shot; `compare.mjs gateScreenTime` unchanged (1.81 today).

- [ ] **Step 3: appSelection — record the decision, do not invent**

`.planning/redesign/part2-plan1-founder-questions.md`: (1) **appSelection**: the prototype draws a label list (`RedesignShieldedApp` — Instagram, TikTok, X, YouTube, Reddit, News, Safari, Mail; `AppSelectionScreen.swift:121-122`) but iOS only allows app selection through `FamilyActivityPicker`, whose tokens are opaque (`BlockedApps`, recon §2.2). Options: (A) keep the shipped picker screen (as this plan does); (B) the redesign screen becomes a preface whose CTA presents the system picker; (C) the designer re-draws the node around the system picker. Recommend B, with the mock before/after. (2) **permissions Later semantics** if the spec row was ambiguous (Task 4). (3) **Sign-in email path** if the shipped sheet's visual differs from the redesign (it will — the sheet is a shipped view; note it as a Part 2 Convergence item or a designer frame).

- [ ] **Step 4: Full suite, Release, floor, report**

Full suite total N; Release build; `sed -i '' "s/^MIN_IOS_TESTS=.*/MIN_IOS_TESTS=$N/" scripts/ship-check.sh`; append the history line to `scripts/ship-check-history.md` in its format; run `bash scripts/ship-check.sh` once with `TITHE_SIM=tithe-p2a-sim` → exit 0. Report `.planning/redesign/part2-plan1-report.md`: a 18-row table (node · route point · seeded args · byte-identical to fixture y/n · `compare.mjs` % · tier · pass/fail), the functional checks (audit save JSON, permissions sheet screenshot, sign-in entry point), the flag sites list (3) with their `#else`, the founder questions, and what Plan 2 (Branches) needs: the fitness single-unit ruling, the amount screens' clamp unification (`RedesignAmountPolicy` → `TitheAmountPolicy.clamp`, recon §2.2), the charity slug mapping, the link-account screens.

- [ ] **Step 5: Commits**

`feat(redesign): Screen Time gate behind REDESIGN_ENABLED (cover 1)`; `chore(gate): bump iOS test floor 1866 -> <N> (Part 2 plan 1 pins, +K)`; `docs(redesign): Part 2 plan 1 report + founder questions`.

---

## Self-review

**Spec coverage.** Spec C5 (section-by-section wiring behind a build-config switch, Release OFF; mapping layers per recon §2.2; DEBUG seeding so the loop captures wired nodes from real state; shipped views stay compiled; the four-cover ceiling untouched — this plan adds NO cover, it switches the content of cover 1 and Gate 1's root): Tasks 1–5. Cold start (2 nodes): `splash` reuses the shipped view (recon Phase 1 row), `gateScreenTime` Task 5. Onboarding (16 nodes): 8 statements Task 2, 5 audit Task 3, 2 auth/permissions Task 4, `appSelection` Task 5 (deliberately shipped, founder question — the recon's "design answer needed" row). Hard stops: none in this plan (Home and Session loop are later plans).

**Gaps stated:** `appSelection` is not wired (platform constraint, founder question). Sign-in's email sheet is a shipped view behind the redesign screen. `fork`'s seeded selection must match the fixture (Task 2 Step 8 says how). `AuditResult.init`'s exact parameter list is read at Task 3 Step 2, not assumed.

**Type consistency:** `RedesignOnboardingPath { future, fitness, philanthropy }` and `TitheMethod { future, wellbeing, cause }` as read from source; `PermissionsScreen.Step { screenTime, notifications, health, done }`; `AuditRatingValue { worthIt, notSure, notWorthIt }`; `OnboardingScreen` case names used in seeds are the enum's own (`redirect`, `algorithmAudit`, `familyControls`, `signIn`).
