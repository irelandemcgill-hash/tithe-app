# Redesign Integration — Part 2, Plan 1a: appSelection as a two-state screen

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the shipped `Screen8_AppSelection` fallback in the redesign onboarding container with the redesign `appSelection` node as ONE screen with two states (before the iOS app picker, and the token-count summary after it), presenting the real `FamilyActivityPicker`, persisting the selection exactly where the shipped app does, with `includeEntireCategory: true`.

**Architecture:** The prototype source gains a second node (`appSelectionSet`) for the post-pick state and its `appSelection` case becomes the pre-pick statement; both references are regenerated and become the visual gate. `AppSelectionScreen` becomes a pure two-state view (`.choose` / `.set(apps:categories:)`) with explicit inputs. A new `RedesignAppSelectionFlow` in `Integration/` owns the `FamilyActivitySelection`, presents the picker with Tithe's header and footer strings, persists on change, and maps the selection to the screen state; the container's `.appSelection` case renders it. A DEBUG seed lets the diff loop capture the post state from real onboarding state without tokens (display counts only).

**Tech Stack:** SwiftUI / Swift 5 (iOS 17+), FamilyControls (`FamilyActivityPicker`, `FamilyActivitySelection`), XCTest, `xcodebuild` + `xcrun xcresulttool`, the design drop's Playwright tools (`capture-references.mjs`, `compare.mjs`).

**Spec:** Founder rulings FD-19 (option B, two-state), FD-20 (approved strings), FD-21 (`includeEntireCategory: true`) in `/Users/irelandmcgill/Tithe/.planning/FOUNDER-OPEN-DECISIONS.md` and register §P in `/Users/irelandmcgill/Tithe/.planning/SPEC-DELTA-REGISTER-2026-08-11.md`. Visual source for the two states: the founder-approved canvas https://claude.ai/code/artifact/08f71215-fffd-4a0b-b745-b2df58fb47ee (working files `/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/part2-plan1/appselection-mock/*.dc.html`). Node row: `$DROP/_claude_code/screens/02-onboarding.md` `appSelection` (:225-233). Shipped behaviour mirrored: `Tithe/Screens/Screen8_AppSelection.swift:15-70`, `Tithe/Services/BlockedApps.swift:101-118`.

## Global Constraints

- Money-path HARD GATE (never modified): `Tithe/Services/SessionService.swift`, `Tithe/Services/ConsequenceService.swift`, `Tithe/Models/ConsequenceRecord.swift`, `Tithe/Views/FitnessExitDecisionView.swift`, `Tithe/Views/ConsequenceConfirmationView.swift`, anything Dwolla/Plaid/StoreKit/settlement. `ShieldEnforcementService.swift` is NOT modified either (it already shields `categoryTokens`). `Screen8_AppSelection.swift` stays untouched (it is the Release path).
- The flag is compile-time and Debug-only: `REDESIGN_ENABLED`; this plan adds NO new `#if REDESIGN_ENABLED` site (the container is already behind Gate 1's flag). Release stays byte-identical in behaviour.
- Copy is FINAL. The strings this plan may use are exactly, byte for byte: `What gets shielded.` · `These apps close while you reclaim.` · `These apps close while you reclaim. You choose them from your own phone, in the next step.` · `Apple shows the list. Tithe only ever sees a count.` · `Choose apps` · `Continue` · `Edit selection` · `Apps` · `Categories` · `Chosen one by one in the picker.` · `Every app in the category, including ones you install later.` · the footnote formula `"\(count) selected"`. Nothing else. Banned words (failure, punishment, fine, streak, discipline, guilt, owed), "window", em dashes, exclamation points, emoji: none.
- Persistence: the selection is JSON-encoded to `AppGroup.defaults` under `AppGroup.Keys.blockedAppsData` (`Tithe/AppGroup.swift:199`) exactly as `Screen8_AppSelection.swift:49-57` does; read back through `BlockedApps.persistedSelection` semantics (`BlockedApps.swift:101-118`) or the same decode. No new keys.
- FD-21: every `FamilyActivitySelection` this plan constructs is `FamilyActivitySelection(includeEntireCategory: true)`; a decoded selection with the flag `false` is re-wrapped (tokens copied) before the picker binds to it. Pinned.
- Visual gate per node (text tier, ≤ 2.5% by `node compare.mjs <node>` from `$DROP/_claude_code/tools/`; masks and lip crop in the tool); seeded-route shot byte-identical (`cmp`) to the fixture-route shot for both nodes. Settle 4.0 s before every screenshot; `shasum` the binary before captures.
- No `ScreenFixtures` outside `Tithe/Debug/` (pinned by `ReleaseFixtureBoundaryPinTests`, which also sweeps `OnboardingSeed.`). Mapping code lives in `Tithe/Screens/Redesign/Integration/`.
- Builds and tests FOREGROUND with timeouts; counts only from `xcrun xcresulttool get test-results summary --path <bundle>`; unique `-resultBundlePath` per run; never `CODE_SIGNING_ALLOWED=NO`. Every pin has a named mutant, run, seen to fail, restored `shasum`-verified. Floor `MIN_IOS_TESTS` (`scripts/ship-check.sh:74`, currently 1907) equals the measured total exactly, one `chore(gate):` commit, history line in `scripts/ship-check-history.md`.
- Lane: worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09` (HEAD `ac682c0`). DerivedData `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a`; simulator `tithe-p2a-sim` `A4A9C095-2498-4583-8DB7-53A7713106F0`; bundle id `com.takeyourtithe.tithe`; `DROP=/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`. Status-bar override per `$DROP/_claude_code/05-VISUAL-VERIFICATION.md` §2.
- Capture recipe (every shot): `xcrun simctl spawn "$UDID" defaults write group.com.takeyourtithe.tithe tithe.onboarding.isComplete -bool false; xcrun simctl launch --terminate-running-process "$UDID" com.takeyourtithe.tithe --args <ARGS>; sleep 4; xcrun simctl io "$UDID" screenshot --type=png "$DROP/build/shots/<node>.png"` (the defaults reset is ruling R26 from Part 2 plan 1: it defeats the protected-data reload race).
- ANY restricted git op (`reset --hard`, `checkout -- <tracked file you did not edit>`, `stash drop`, `clean`, `push`) = STOP and report BLOCKED. Every commit ends with `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.
- The designer's files under `$DROP` are edited ONLY as Task 1 specifies (founder-authorised under FD-19; precedent FD-14). Keep a `.pre-fd19.bak` copy of each edited drop file beside it, as FD-5 did (`Tithe Habits.dc.html.pre-fd5.bak`).

---

## File structure

| file | responsibility |
|---|---|
| `$DROP/Tithe Prototype.dc.html` (`case 'appSelection'` at ~:1152, new `case 'appSelectionSet'`, spine-index mapping near `:859`) | ground truth for the two states |
| `$DROP/_claude_code/screen-index.json` (+ `06-SCREEN-INDEX.md` row) | the 100th node `appSelectionSet` |
| `$DROP/_claude_code/reference/appSelection.png`, `appSelectionSet.png` | regenerated references (804×1750) |
| `Tithe/Screens/Redesign/AppSelectionScreen.swift` | pure two-state view, explicit inputs, approved strings |
| `Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift` | owns `FamilyActivitySelection`, picker presentation, persistence, state mapping, FD-21 wrap |
| `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` (`.appSelection` case) | renders the flow |
| `Tithe/Debug/DebugScreenRouter.swift`, `Tithe/Debug/ScreenFixtures.swift`, `Tithe/Debug/OnboardingSeed.swift` | fixture route for both nodes; `-titheSeedAppSelectionSet <apps>,<categories>` display seed |
| `TitheTests/AppSelectionScreenPinTests.swift` (new), `TitheTests/RedesignAppSelectionFlowTests.swift` (new), `TitheTests/OnboardingSeedTests.swift`, `TitheTests/DebugScreenRouterPinTests.swift`, `TitheTests/RedesignOnboardingContainerPinTests.swift` | pins |
| `.planning/redesign/part2-plan1a-report.md` | two-node table, picker sheet evidence, FD-21 proof, designer notes |

---

### Task 1: Prototype source, screen index, references (designer files, FD-19)

**Files:**
- Modify: `$DROP/Tithe Prototype.dc.html` (`case 'appSelection'` block starting at the line matching `case 'appSelection': return {`, and the `onbIdx` computation whose result feeds `progressPct` near `:859`)
- Modify: `$DROP/_claude_code/screen-index.json` (both lists that carry `"node": "appSelection"`, at ~:73 and ~:583), `$DROP/_claude_code/06-SCREEN-INDEX.md` (row after `appSelection`)
- Regenerate: `$DROP/_claude_code/reference/appSelection.png`, `$DROP/_claude_code/reference/appSelectionSet.png`

**Interfaces:**
- Produces: node ids `appSelection` (pre-pick statement) and `appSelectionSet` (post-pick summary), both 804×1750 references; the spine stays 16 steps.

- [ ] **Step 1: Back up the two drop files**

```bash
cd "$DROP" && cp "Tithe Prototype.dc.html" "Tithe Prototype.dc.html.pre-fd19.bak" && cp _claude_code/screen-index.json _claude_code/screen-index.json.pre-fd19.bak && shasum "Tithe Prototype.dc.html" _claude_code/screen-index.json
```

- [ ] **Step 2: Replace the `appSelection` case and add `appSelectionSet`**

The existing block (verbatim today):
```js
      case 'appSelection': return {
        gutter: '24px', gap: '20px',
        headline: 'What gets shielded.',
        sub: 'These apps close while you reclaim.',
        choices: choiceList(APPS, 'apps', false),
        footnote: s.apps.length + ' selected',
        cta: 'Continue',
        primary: function () { self.step(1); }
      };
```
becomes:
```js
      case 'appSelection': return {
        gutter: '24px', gap: '20px',
        headline: 'What gets shielded.',
        sub: 'These apps close while you reclaim. You choose them from your own phone, in the next step.',
        footnote: 'Apple shows the list. Tithe only ever sees a count.',
        cta: 'Choose apps',
        primary: function () { self.step(1); }
      };

      case 'appSelectionSet': return {
        gutter: '24px', gap: '20px',
        headline: 'What gets shielded.',
        sub: 'These apps close while you reclaim.',
        rows: [
          { label: 'Apps', note: 'Chosen one by one in the picker.', hasNote: true, value: '4', tone: '#A8C8E6' },
          { label: 'Categories', note: 'Every app in the category, including ones you install later.', hasNote: true, value: '1', tone: '#A8C8E6' }
        ],
        footnote: '4 selected',
        cta: 'Continue', secondaryLabel: 'Edit selection',
        primary: function () { self.step(1); }
      };
```
The `rows` grammar already exists in the shell (`hasRows: !!d.rows` at `:908`; row markup `:355-370`: 16/18 padding, radius 16, `rgba(245,241,234,0.06)` fill, 17px label, 14px note in `inkFaint`, Futura 12px value with 0.16em tracking in `tone`). `secondaryLabel` already renders the 44px quiet button (`hasSecondary: !!d.secondaryLabel` at `:961`). Leave `APPS` (`:588`) in place if anything else references it; remove it only if `grep -n "APPS" "Tithe Prototype.dc.html"` shows no other use.

- [ ] **Step 3: Keep the spine at sixteen steps**

Find the line that computes `onbIdx` (`ONBOARD_SPINE.indexOf(node)` or equivalent, feeding `progressPct` at `:859`) and make `appSelectionSet` resolve to `appSelection`'s index:
```js
const spineNode = node === 'appSelectionSet' ? 'appSelection' : node;
```
and use `spineNode` in that `indexOf`. Do NOT add `appSelectionSet` to `ONBOARD_SPINE` (`:594`): that would change every onboarding reference's progress fraction. Also make sure `showBack`/`showProgress` for `appSelectionSet` equal `appSelection`'s (read how those are derived; if they key off the spine index, the mapping above covers them; if they key off `node`, add the same alias).

- [ ] **Step 4: Screen index**

In `screen-index.json`, after each `{ "label": "App selection", "node": "appSelection" }` entry (both lists), add `{ "label": "App selection, set", "node": "appSelectionSet" }`. In `06-SCREEN-INDEX.md` add the row `| \`appSelectionSet\` | App selection, set | generate | text tier; post-pick state of appSelection (FD-19) |` after the `appSelection` row. `python3 -c "import json;json.load(open('$DROP/_claude_code/screen-index.json'))"` must succeed.

- [ ] **Step 5: Regenerate the two references**

```bash
cd "$DROP/_claude_code/tools" && node capture-references.mjs appSelection appSelectionSet 2>&1 | tail -5
sips -g pixelWidth -g pixelHeight ../reference/appSelection.png ../reference/appSelectionSet.png
```
(If the tool takes no node filter, run it fully and confirm the other 98 references are byte-identical to before: `shasum` the `reference/` directory before and after and diff the lists; only the two nodes may change.) Expected: both PNGs 804×1750; open both and confirm against the canvas artboards 1 and 2: state 1 has no list and the pill reads "Choose apps"; state 2 has two record cells, the "4 selected" footnote, "Continue" and "Edit selection".

- [ ] **Step 6: Record and hand to the designer**

Append to `$DROP/_claude_code/07-DECISIONS.md` (or its divergence log if one exists, read the file's own convention) a dated entry: "2026-09-08 FD-19: `appSelection` split into two states by founder ruling; source edited, references regenerated; backups `*.pre-fd19.bak`." Nothing is committed to the app repo in this task (the drop lives in scratchpad); the report in Task 4 carries the paths.

---

### Task 2: `AppSelectionScreen` becomes a pure two-state view

**Files:**
- Modify: `Tithe/Screens/Redesign/AppSelectionScreen.swift` (whole struct body; keep the header comment, update it)
- Modify: `Tithe/Debug/DebugScreenRouter.swift` (`case .appSelection` render at ~:458; add `appSelectionSet` to `ScreenNode` and its render), `Tithe/Debug/ScreenFixtures.swift` (replace `appSelectionSelection` with the set-state counts)
- Modify: `TitheTests/DebugScreenRouterPinTests.swift` (99 → 100 at `:90-91` and the header comment `:13`, `:73`)
- Create: `TitheTests/AppSelectionScreenPinTests.swift`

**Interfaces:**
- Produces: `enum AppSelectionScreenState: Equatable { case choose; case set(apps: Int, categories: Int) }`; `AppSelectionScreen(state: AppSelectionScreenState, primaryAction: () -> Void, secondaryAction: () -> Void, backAction: () -> Void)`; `AppSelectionScreen.footnote(for: AppSelectionScreenState) -> String` (pure); `RedesignShieldedApp` and `Copy.options` DELETED; `ScreenFixtures.appSelectionSetApps = 4`, `ScreenFixtures.appSelectionSetCategories = 1`; `DebugScreenRouter.ScreenNode.appSelectionSet`.

- [ ] **Step 1: Failing pins**

`TitheTests/AppSelectionScreenPinTests.swift`:
```swift
import XCTest
@testable import Tithe

/// Part 2 plan 1a (FD-19/FD-20). The screen is pure: two states, approved strings only.
final class AppSelectionScreenPinTests: XCTestCase {
    func test_footnoteIsTheSpecFormulaForTheSetState() {
        XCTAssertEqual(AppSelectionScreen.footnote(for: .set(apps: 4, categories: 1)), "4 selected")
        XCTAssertEqual(AppSelectionScreen.footnote(for: .set(apps: 0, categories: 3)), "0 selected",
                       "the footnote counts apps only; categories are their own row")
        XCTAssertEqual(AppSelectionScreen.footnote(for: .choose), "Apple shows the list. Tithe only ever sees a count.")
    }

    func test_approvedStringsOnlyAndNoShieldedAppList() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let s = try String(contentsOf: root.appendingPathComponent("Tithe/Screens/Redesign/AppSelectionScreen.swift"), encoding: .utf8)
        for approved in ["What gets shielded.", "These apps close while you reclaim.", "You choose them from your own phone, in the next step.",
                         "Apple shows the list. Tithe only ever sees a count.", "Choose apps", "Continue", "Edit selection",
                         "Apps", "Categories", "Chosen one by one in the picker.", "Every app in the category, including ones you install later."] {
            XCTAssertTrue(s.contains("\"\(approved)"), "missing approved string: \(approved)")
        }
        XCTAssertFalse(s.contains("RedesignShieldedApp"), "the fixed eight-app list is gone (FD-19)")
        XCTAssertFalse(s.contains("TitheChoiceList"), "no checkable list before the picker (FD-19)")
        for banned in ["failure", "punishment", "fine", "streak", "discipline", "guilt", "owed", "window", "—", "!"] {
            let strings = s.components(separatedBy: "\"").enumerated().filter { $0.offset % 2 == 1 }.map(\.element)
            XCTAssertFalse(strings.contains { $0.localizedCaseInsensitiveContains(banned) }, "banned token in a string literal: \(banned)")
        }
    }
}
```
Register in the TitheTests target (four pbxproj entries, `plutil -lint`). Run `-only-testing:TitheTests/AppSelectionScreenPinTests` → compile error (type missing) = RED.

- [ ] **Step 2: The screen**

Replace the struct in `Tithe/Screens/Redesign/AppSelectionScreen.swift` (keep the file's header comment, then append a dated paragraph: "2026-09-08 FD-19: two states; the fixed list is gone; the real picker is presented by `RedesignAppSelectionFlow`"). Body:
```swift
enum AppSelectionScreenState: Equatable {
    case choose
    case set(apps: Int, categories: Int)
}

struct AppSelectionScreen: View {
    var state: AppSelectionScreenState = .choose
    var primaryAction: () -> Void = {}
    var secondaryAction: () -> Void = {}
    var backAction: () -> Void = {}

    static func footnote(for state: AppSelectionScreenState) -> String {
        switch state {
        case .choose: return Copy.chooseFootnote
        case .set(let apps, _): return "\(apps) selected"
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, contentTop: .standard, gutter: .dense, justify: .top) {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    head
                    if case .set(let apps, let categories) = state {
                        VStack(spacing: Metrics.rowGap) {
                            summaryRow(label: Copy.appsLabel, note: Copy.appsNote, value: "\(apps)")
                            summaryRow(label: Copy.categoriesLabel, note: Copy.categoriesNote, value: "\(categories)")
                        }
                    }
                    Spacer(minLength: 0)
                    Text(Self.footnote(for: state))
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                        .titheLineBox(.subtitleSmall)
                        .padding(.bottom, Metrics.footnoteToCTA)
                }
            }
            TitheOnboardingSpineChrome(index: 15, backAction: backAction)
            bottomCTA
        }
    }

    private var bottomCTA: some View {
        VStack(spacing: Metrics.ctaGap) {
            TithePillButton(state == .choose ? Copy.chooseCTA : Copy.continueCTA, action: primaryAction)
            if state != .choose {
                GateQuietTextButton(title: Copy.editCTA, action: secondaryAction)
            }
        }
        .padding(.horizontal, TitheGroundScreen<EmptyView>.Metrics.gutterValue(for: .dense))
        .padding(.bottom, TitheSpacing.contentBottom)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
    }

    private var head: some View {
        VStack(alignment: .leading, spacing: Metrics.headGap) {
            Text(Copy.headline)
                .font(TitheTypography.headlineBold)
                .tracking(TitheTypography.RedesignTracking.headlineBold)
                .foregroundStyle(TitheColors.creamInk)
                .titheLineBox(.headlineBold)
            Text(state == .choose ? Copy.chooseSub : Copy.sub)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                .titheLineBox(.subLarge)
                .frame(maxWidth: TitheSubMeasure.standard.points, alignment: .leading)
        }
    }

    /// `Tithe Prototype.dc.html` rows grammar (:355-370): 16pt vertical / 18pt horizontal padding,
    /// radius 16, `rgba(245,241,234,0.06)` fill, 17pt label, 14pt faint note, Futura 12pt value
    /// tracked 0.16em in skye, baseline-aligned.
    private func summaryRow(label: String, note: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(TitheTypography.bodyMedium)
                    .foregroundStyle(TitheColors.creamInk)
                    .titheLineBox(.bodyMedium)
                Text(note)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                    .titheLineBox(.subtitleSmall)
            }
            Spacer(minLength: 0)
            TitheMicroLabel(value, tone: .flat, ink: TitheColors.skye)
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 18)
        .background(RoundedRectangle(cornerRadius: 16).fill(TitheColors.creamInk.opacity(TitheOpacity.cellFill)))
    }

    private enum Copy {
        static let headline = "What gets shielded."
        static let sub = "These apps close while you reclaim."
        static let chooseSub = "These apps close while you reclaim. You choose them from your own phone, in the next step."
        static let chooseFootnote = "Apple shows the list. Tithe only ever sees a count."
        static let chooseCTA = "Choose apps"
        static let continueCTA = "Continue"
        static let editCTA = "Edit selection"
        static let appsLabel = "Apps"
        static let appsNote = "Chosen one by one in the picker."
        static let categoriesLabel = "Categories"
        static let categoriesNote = "Every app in the category, including ones you install later."
    }

    enum Metrics {
        static let gap: CGFloat = 20
        static let headGap: CGFloat = 11
        static let rowGap: CGFloat = 9
        static let ctaGap: CGFloat = 8
        static let footnoteToCTA: CGFloat = 130 // pill 58 + gap 8 + quiet 44 + pad 20; measured against the reference in Step 5
    }
}
```
Read before compiling: `GateQuietTextButton` is defined in `GateScreenTimeScreen.swift:170` (if `private`, lift it to internal in that file with a one-line dated comment, or copy its exact body under a new name `TitheQuietTextButton` in `Tithe/Components/Redesign/TithePillButton.swift`; do not restyle it). `TitheMicroLabel(_, tone: .flat, ink:)` exists (`ObPendingScreen.swift:45` uses it); check its size is 12pt with 0.16em tracking for this row (the prototype value cell) and, if `TitheMicroLabel` is 11pt/0.22em, use `Text(value).font(TitheTypography.microLabel12).tracking(...)` with whichever existing token the shell's `hasRows` value uses (grep `TitheTypography` for a 12pt Futura token; `linkChecking`'s rows were built in Phase 3, so `LinkCheckingScreen.swift` shows the exact row implementation: copy it). `TitheOpacity.cellFill` exists (02-TOKENS §3). Delete the `RedesignShieldedApp` enum from this file and fix its two remaining references (`Tithe/Debug/ScreenFixtures.swift:80`, `Tithe/Debug/DebugScreenRouter.swift` around `:458`; grep `RedesignShieldedApp` for any other).

- [ ] **Step 3: Fixtures and router**

`Tithe/Debug/ScreenFixtures.swift`: replace `appSelectionSelection` with
```swift
    /// FD-19 (2026-09-08): the post-pick state's sample counts, matching the regenerated
    /// `reference/appSelectionSet.png` ("Apps 4", "Categories 1", footnote "4 selected").
    static let appSelectionSetApps = 4
    static let appSelectionSetCategories = 1
```
`Tithe/Debug/DebugScreenRouter.swift`: add `appSelectionSet` to `ScreenNode` next to `appSelection` (both in the enum and the spine-membership list at `:80-81` if that list drives chrome), and render:
```swift
        case .appSelection:
            AppSelectionScreen(state: .choose)
        case .appSelectionSet:
            AppSelectionScreen(state: .set(apps: ScreenFixtures.appSelectionSetApps, categories: ScreenFixtures.appSelectionSetCategories))
```
`TitheTests/DebugScreenRouterPinTests.swift`: 99 → 100 at `:90-91` with a dated comment (FD-19 added `appSelectionSet`); update the `:13` and `:73` comments. If any other test pins the 8 app labels or `RedesignShieldedApp` (grep `TitheTests` for `Instagram` near `appSelection`, and for `RedesignShieldedApp`), delete those assertions with a dated note.

- [ ] **Step 4: GREEN, both builds**

Run `-only-testing:TitheTests/AppSelectionScreenPinTests -only-testing:TitheTests/DebugScreenRouterPinTests -only-testing:TitheTests/ReleaseFixtureBoundaryPinTests` → all pass. Debug and Release builds succeed.

- [ ] **Step 5: Fixture-route captures against the new references**

Install the Debug build; `shasum` the binary. Capture `-titheScreen appSelection` and `-titheScreen appSelectionSet`; `node compare.mjs appSelection` and `node compare.mjs appSelectionSet` ≤ 2.5% each. Iterate `Metrics` (never copy) until both pass; landmark-measure the pill top and the first cell top against the reference. Record both percentages.

- [ ] **Step 6: Mutants, commit**

Mutants: (a) `footnote(for: .set(apps: 4, …))` returns `"4 apps"` → test 1 fails; (b) reintroduce the token `RedesignShieldedApp` in a comment-free line → test 2 fails; restore both `shasum`-verified.
```bash
git add Tithe/Screens/Redesign/AppSelectionScreen.swift Tithe/Debug/DebugScreenRouter.swift Tithe/Debug/ScreenFixtures.swift TitheTests/AppSelectionScreenPinTests.swift TitheTests/DebugScreenRouterPinTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(redesign): appSelection as a two-state screen (FD-19, FD-20): choose / set, record cells, approved strings

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

---

### Task 3: `RedesignAppSelectionFlow` — the picker, persistence, FD-21

**Files:**
- Create: `Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift`, `TitheTests/RedesignAppSelectionFlowTests.swift`
- Modify: `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` (`.appSelection` case at `:74-75`), `Tithe/Debug/OnboardingSeed.swift`, `TitheTests/OnboardingSeedTests.swift`, `TitheTests/RedesignOnboardingContainerPinTests.swift` (the wired set gains `appSelection`)

**Interfaces:**
- Consumes: `AppSelectionScreen(state:primaryAction:secondaryAction:backAction:)` (Task 2); `FamilyActivitySelection(includeEntireCategory:)` (FamilyControls, iOS 15.2+); `.familyActivityPicker(headerText:footerText:isPresented:selection:)` (verified in the iOS SDK swiftinterface); `AppGroup.defaults`, `AppGroup.Keys.blockedAppsData`; `OnboardingState.advance()`, `.goBack()`.
- Produces: `struct RedesignAppSelectionFlow: View` (`onComplete: () -> Void`, `onBack: () -> Void`); pure helpers `RedesignAppSelectionFlow.state(for: FamilyActivitySelection) -> AppSelectionScreenState`, `RedesignAppSelectionFlow.upgradedToEntireCategory(_:) -> FamilyActivitySelection`, `RedesignAppSelectionFlow.encode(_:) -> Data?`; `OnboardingSeed.appSelectionSet(arguments:) -> (apps: Int, categories: Int)?`.

- [ ] **Step 1: Failing tests**

`TitheTests/RedesignAppSelectionFlowTests.swift`:
```swift
import XCTest
import FamilyControls
@testable import Tithe

final class RedesignAppSelectionFlowTests: XCTestCase {
    func test_emptySelectionIsTheChooseState() {
        XCTAssertEqual(RedesignAppSelectionFlow.state(for: FamilyActivitySelection(includeEntireCategory: true)), .choose)
    }

    func test_upgradeSetsIncludeEntireCategoryAndKeepsTokens() {
        // Tokens cannot be minted in a test; empty sets prove the flag flips and the sets are copied.
        let old = FamilyActivitySelection(includeEntireCategory: false)
        let new = RedesignAppSelectionFlow.upgradedToEntireCategory(old)
        XCTAssertTrue(new.includeEntireCategory)
        XCTAssertEqual(new.applicationTokens, old.applicationTokens)
        XCTAssertEqual(new.categoryTokens, old.categoryTokens)
        XCTAssertEqual(new.webDomainTokens, old.webDomainTokens)
    }

    func test_upgradeIsIdentityWhenAlreadyTrue() {
        let s = FamilyActivitySelection(includeEntireCategory: true)
        XCTAssertEqual(RedesignAppSelectionFlow.upgradedToEntireCategory(s), s)
    }

    func test_encodeRoundTripsThroughTheShippedCodecAndKeepsTheFlag() throws {
        let s = FamilyActivitySelection(includeEntireCategory: true)
        let data = try XCTUnwrap(RedesignAppSelectionFlow.encode(s))
        let back = try JSONDecoder().decode(FamilyActivitySelection.self, from: data)
        XCTAssertEqual(back, s)
        XCTAssertTrue(back.includeEntireCategory)
    }

    func test_persistsUnderTheShippedKeyOnly() {
        let suite = UserDefaults(suiteName: "RedesignAppSelectionFlowTests-\(UUID().uuidString)")!
        RedesignAppSelectionFlow.persist(FamilyActivitySelection(includeEntireCategory: true), into: suite)
        XCTAssertNotNil(suite.data(forKey: AppGroup.Keys.blockedAppsData))
        XCTAssertEqual(suite.dictionaryRepresentation().keys.filter { $0.hasPrefix("tithe.") }, [AppGroup.Keys.blockedAppsData])
    }
}
```
Add to `TitheTests/OnboardingSeedTests.swift`:
```swift
    func test_appSelectionSetSeedParsesCounts() {
        XCTAssertEqual(OnboardingSeed.appSelectionSet(arguments: ["x", "-titheSeedAppSelectionSet", "4,1"]).map { [$0.apps, $0.categories] }, [4, 1])
        XCTAssertNil(OnboardingSeed.appSelectionSet(arguments: ["x"]))
        XCTAssertNil(OnboardingSeed.appSelectionSet(arguments: ["x", "-titheSeedAppSelectionSet", "four"]))
    }
```
RED (types missing).

- [ ] **Step 2: The flow**

`Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift`:
```swift
import SwiftUI
import FamilyControls

/// Part 2 plan 1a (FD-19/FD-21). One screen, two states, the real picker between them.
/// Persists exactly where `Screen8_AppSelection` does (`AppGroup.Keys.blockedAppsData`, JSON),
/// so every shipped reader (`BlockedApps.persistedSelection`, the session engine) sees the
/// same record. FD-21: every selection that reaches the picker carries `includeEntireCategory
/// == true`; a persisted selection with `false` is re-wrapped first (tokens copied).
struct RedesignAppSelectionFlow: View {
    var onComplete: () -> Void
    var onBack: () -> Void

    @State private var selection: FamilyActivitySelection
    @State private var isPickerPresented = false
    private let defaults: UserDefaults

    init(onComplete: @escaping () -> Void, onBack: @escaping () -> Void, defaults: UserDefaults = AppGroup.defaults) {
        self.onComplete = onComplete
        self.onBack = onBack
        self.defaults = defaults
        let saved = Self.load(from: defaults) ?? FamilyActivitySelection(includeEntireCategory: true)
        _selection = State(initialValue: Self.upgradedToEntireCategory(saved))
    }

    var body: some View {
        AppSelectionScreen(
            state: displayState,
            primaryAction: { if displayState == .choose { isPickerPresented = true } else { onComplete() } },
            secondaryAction: { isPickerPresented = true },
            backAction: onBack
        )
        .familyActivityPicker(headerText: Copy.pickerHeader, footerText: Copy.pickerFooter,
                              isPresented: $isPickerPresented, selection: $selection)
        .onChange(of: selection) { _, new in
            if Self.state(for: new) != .choose { Self.persist(new, into: defaults) }
        }
    }

    // MARK: pure

    static func state(for s: FamilyActivitySelection) -> AppSelectionScreenState {
        let apps = s.applicationTokens.count, categories = s.categoryTokens.count
        return (apps + categories + s.webDomainTokens.count) == 0 ? .choose : .set(apps: apps, categories: categories)
    }

    static func upgradedToEntireCategory(_ s: FamilyActivitySelection) -> FamilyActivitySelection {
        guard !s.includeEntireCategory else { return s }
        var new = FamilyActivitySelection(includeEntireCategory: true)
        new.applicationTokens = s.applicationTokens
        new.categoryTokens = s.categoryTokens
        new.webDomainTokens = s.webDomainTokens
        return new
    }

    static func encode(_ s: FamilyActivitySelection) -> Data? { try? JSONEncoder().encode(s) }

    static func persist(_ s: FamilyActivitySelection, into defaults: UserDefaults) {
        if let data = encode(s) { defaults.set(data, forKey: AppGroup.Keys.blockedAppsData) }
    }

    static func load(from defaults: UserDefaults) -> FamilyActivitySelection? {
        guard let data = defaults.data(forKey: AppGroup.Keys.blockedAppsData) else { return nil }
        return try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
    }

    // MARK: display state, with the DEBUG capture seed

    private var displayState: AppSelectionScreenState {
        #if DEBUG
        if let seeded = OnboardingSeed.appSelectionSet(arguments: ProcessInfo.processInfo.arguments) {
            return .set(apps: seeded.apps, categories: seeded.categories)
        }
        #endif
        return Self.state(for: selection)
    }

    private enum Copy {
        static let pickerHeader = "What gets shielded."
        static let pickerFooter = "Apple shows the list. Tithe only ever sees a count."
    }
}
```
`Tithe/Debug/OnboardingSeed.swift` (inside its `#if DEBUG`):
```swift
    /// `-titheSeedAppSelectionSet <apps>,<categories>`: display counts for the post-pick
    /// capture. Tokens cannot be minted on a simulator; this seeds what the screen SHOWS,
    /// never what is persisted.
    static func appSelectionSet(arguments: [String]) -> (apps: Int, categories: Int)? {
        guard let raw = arguments.value(after: "-titheSeedAppSelectionSet") else { return nil }
        let parts = raw.split(separator: ",").map { Int($0.trimmingCharacters(in: .whitespaces)) }
        guard parts.count == 2, let a = parts[0], let c = parts[1] else { return nil }
        return (a, c)
    }
```
Container `.appSelection` case:
```swift
            case .appSelection:
                RedesignAppSelectionFlow(onComplete: { state.advance() }, onBack: { state.goBack() })
```
`RedesignOnboardingContainerPinTests`: add `appSelection` to the wired set so the fallback-parity pin no longer expects `Screen8_AppSelection()` there (dated comment: FD-19). Register the new files (app target / TitheTests target). GREEN on the three test files; Debug and Release build.

- [ ] **Step 3: Seeded captures, both nodes, byte-identical**

Recipe per Global Constraints. `appSelection`: seeded `-titheSeedOnboarding appSelection` vs fixture `-titheScreen appSelection` (the App Group must hold no usable selection: `xcrun simctl spawn "$UDID" defaults delete group.com.takeyourtithe.tithe tithe.session.blockedAppsData` first). `appSelectionSet`: seeded `-titheSeedOnboarding appSelection -titheSeedAppSelectionSet 4,1` vs fixture `-titheScreen appSelectionSet`. Both `cmp` silent; both `compare.mjs` ≤ 2.5%.

- [ ] **Step 4: Functional check (controller-assisted)**

The controller drives the simulator (the simulator tool's screenshots are scaled; taps are in points, 402×874): from the seeded `appSelection` launch, tap the "Choose apps" pill → the iOS FamilyActivityPicker sheet appears with the header "What gets shielded." and the footer string; screenshot it into `scratchpad/redesign-phase0-evidence/part2-plan1a/`. The simulator grants no tokens, so dismissing the sheet leaves the screen in `.choose` (this is correct; record it). On device the same tap fills the selection and the screen shows the counts; that device check is listed as pending in the report.

- [ ] **Step 5: Mutants, commit**

Mutants: (a) `upgradedToEntireCategory` returns `s` unchanged → test 2 fails; (b) `persist` writes under `"tithe.session.blockedApps"` → test 5 fails; (c) the seed parser accepts `"4"` alone → the seed test fails. Restore each `shasum`-verified. No unit mutant exists for `state(for:)`'s non-empty branch: tokens cannot be minted in a test or on a simulator, so that branch is proven by the seeded `appSelectionSet` capture (display seed) and the pending on-device pick; say so in the report.
```bash
git commit -m "feat(redesign): appSelection wired — FamilyActivityPicker behind the two-state screen, shipped persistence, includeEntireCategory true (FD-19, FD-21)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

---

### Task 4: Suite, floor, report

**Files:**
- Modify: `scripts/ship-check.sh:74`, `scripts/ship-check-history.md`
- Create: `.planning/redesign/part2-plan1a-report.md`
- Modify: `.planning/redesign/must-fix-before-c7.md` (remove nothing; add the device check as a pending line), `.planning/redesign/part2-plan1-founder-questions.md` (item 1 already marked decided; add the report path)

- [ ] **Step 1: Full suite, floor, ship check**

One full-suite run (FOREGROUND); `MIN_IOS_TESTS` set to the exact total (expect 1907 + the new tests); history line for lane `tithe-redesign-p2a`; `TITHE_SIM=tithe-p2a-sim bash scripts/ship-check.sh` → exit 0.
```bash
git add scripts/ship-check.sh scripts/ship-check-history.md
git commit -m "chore(gate): bump iOS test floor 1907 -> <N> (Part 2 plan 1a pins, +<N-1907>)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

- [ ] **Step 2: Report**

`.planning/redesign/part2-plan1a-report.md`: the two-node table (node · route · seeded args · cmp · compare.mjs % · tier · pass/fail); the picker-sheet screenshot path; the FD-21 proof (test names + the persisted JSON's `includeEntireCategory: true` read back from the App Group after a device pick, or "pending device" if only simulator); the prototype edits with backup paths and the designer note; the four shipped picker sites still constructing `FamilyActivitySelection()` (register §P follow-up); the 99 → 100 universe change. No em dashes, exclamation points, emoji.
```bash
git add .planning/redesign/part2-plan1a-report.md .planning/redesign/must-fix-before-c7.md .planning/redesign/part2-plan1-founder-questions.md
git commit -m "docs(redesign): Part 2 plan 1a report (appSelection two-state)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

---

## Self-review

**Spec coverage.** FD-19 two states: Task 1 (source and references), Task 2 (view), Task 3 (picker between them, `Edit selection` reopens with the saved selection bound). FD-20 strings: Task 2's `Copy` and Task 3's picker header/footer are the approved list and nothing else; pinned by `test_approvedStringsOnlyAndNoShieldedAppList`. FD-21: `upgradedToEntireCategory` + fresh construction with `true`, pinned by two tests; scope note (four shipped sites) carried to the report and register §P. Persistence parity with `Screen8_AppSelection.swift:49-57`: same key, same codec, pinned. Visual gate: two nodes, fixture and seeded routes.

**Gaps stated.** Tokens cannot be minted on a simulator, so the counts state is proven visually through the display seed and behaviourally only for the flag/persistence helpers; the on-device pick is a pending check in the report. The `hasRows` value typography in Swift is matched to the reference by iteration (Task 2 Step 5), with `LinkCheckingScreen.swift` as the existing implementation to copy.

**Type consistency.** `AppSelectionScreenState { choose, set(apps:categories:) }` used identically in Tasks 2 and 3; `RedesignAppSelectionFlow.state(for:)`, `upgradedToEntireCategory(_:)`, `encode(_:)`, `persist(_:into:)`, `load(from:)` named the same in the tests and the implementation; `OnboardingSeed.appSelectionSet(arguments:)` returns `(apps: Int, categories: Int)?` in both places; `ScreenFixtures.appSelectionSetApps/Categories` used by the router only.
