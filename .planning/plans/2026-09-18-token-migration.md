# Token Migration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Every task is test-first (superpowers:test-driven-development): the pin is written, run, and seen to fail before the token or the call site changes.

**Approved by the founder 2026-09-18, verbatim: "approved, run the token plan when the setup-flow plan closes".** The approval covers Tasks 0 to 6 as written. **Order, founder 2026-09-18: "run shield tasks 1-3 first, then the token plan"** — this plan starts after `2026-09-18-shield-way-out.md` Tasks 1 to 3 land. It does not cover Phase D (the Release-reaching proposal), and Tasks C1 to C4 still stop at their founder picture gates before any reference is re-baselined.

**Founder instruction, 2026-09-18, verbatim:** "proceed with a token-migration plan", then "bone = #F1F1EB, drop ivory, ground #1E1515, bodyLarge 20pt".

---

# Gap Audit

The "flow" this plan touches is not a member journey; it is the path a design value takes to a pixel: **token document → `TitheDesignSystem.swift` → a screen's call site → the rendered capture → the founder's eye.** The audit below walks that path end to end. Every claim cites code, read on 2026-09-18 at `46da861`.

## 1 · Gap Audit Checklist

| # | Step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| G1 | Spec → code, architecture | Primitive and component tokens only. No semantic colour token exists: `backgroundPrimary`, `textSecondaryOnDark`, `actionPrimaryFill`, `stateCritical` have zero hits in `TitheDesignSystem.swift` | The spec's middle layer (`02-TOKENS.md` §1, §3.2) is absent; call sites reach for primitives (`TitheColors.creamInk.opacity(TitheOpacity.soft)`) | degrades | Task A1 |
| G2 | Spec → code, names | `cream` (`:36`), `creamDark` (`:48`), `creamInk` (`:521`), `groundTile` (`:518`), `inkLightMode` (`:523`), `statementInk` (`:522`) | Spec names are `butter`, `bone`, `espressoTile`, `espressoInk`; `ivory` dropped by ruling | degrades | A1, B1, C1 |
| G3 | Name collision | `TitheColors.bone = #F4F2EC` (`:432`), 5 uses, all `Tithe/Components/TitheSuedeBackground.swift` (`:112,119,213,221,226`), a SHIPPED file | The ruled `bone = #F1F1EB` cannot be declared while the old `bone` holds the name | blocks the plan | A1 (rename, zero pixel), D (retire) |
| G4 | Two dark systems | `enum TitheDark` (`:1549-1844`): `ground #1A1211` (`:1552`), `ink #F5F1EA` (`:1582`), `ink70` 0.70 (`:1586`), `ink62` 0.62 (`:1588`). 188 uses in redesign files, **118 in eleven SHIPPED core-loop files** (`CommitUnlockView`, `CommitReviewView`, `SessionSetupView`, `CommitPathsView`, `SessionCompleteView`, `ActiveSessionView`, `SessionSetupPeripherals`, `CoreLoopControls`, `AppControls`, `ExitConfirmView`, `EarlyExitDecisionView`) | The rulings (ground `#1E1515`, ink bone, tiers 0.66/0.58) contradict `TitheDark`'s values. Changing `TitheDark` itself repaints Release | blocks launch coherence | C2, C3 (redesign only), D (Release, founder-converted) |
| G5 | Same name, two meanings | `TitheColors.ink70` = espresso @ 0.66 (`:468`, 6 suede/audit uses) and `TitheDark.ink70` = ivory @ 0.70 (`:1586`) | A reader cannot know which "ink70" a screen means | polish | C3 retires the redesign's use; D the rest |
| G6 | Removed colours still pinned | `insightSlate` (`:524`, 1 use), `pendingGold` (`:525`, 0 uses); `RedesignTokenPinTests.swift:41-42` asserts both hexes; `TitheDark.slate` (1 redesign use), `TitheDark.gold` (1) | The suite enforces the opposite of the spec | degrades | B3 (gold), C4 (slate) |
| G7 | Removed layout tokens still pinned | `TitheLayout.contentTopDefault/Centered/Low` = 124/142/583 (`:2633-2637`); 4 redesign uses; pinned at `RedesignTokenPinTests.swift:177-187` and read by `TithePrimitivesPinTests.swift:256` | Spec §5.5 removes them; production layout must be relational | degrades | C5 |
| G8 | Typography names | `displayHeadline`, `statementHeadline`, `headlineBold`, `blockTitle`, `subLarge`, `labelMedium`, `subtitleSmall`, `microLabel`, `ctaLabel` exist under pre-spec names; `TitheTypography.bodyLarge` (`:642`) already means Roman 18, an unrelated role (3 shipped uses) | Spec names collide or are missing; `valueFigure` (Bold 54, −0.035em) exists under no name | degrades | A2 |
| G9 | Tracking under Dynamic Type | Every `RedesignTracking` constant (`:922-975`) is a fixed `CGFloat`; applied ad hoc at each call site (`TithePillButton.swift:153`); no `ScaledMetric` anywhere in the design file | Spec §4.5: tracking must scale with the type. It never does | degrades (accessibility) | A2 |
| G10 | `bodyMedium` tracking | `RedesignTracking.bodyMedium = -0.255` (`:950`) | Spec §4.2 says `0` | polish, pixel-moving | C4 |
| G11 | Button variants | `TithePillButton.Style`: `.outlineDark`, `.outlineLight`, `.outlineHabits`, `.outlineHabitsPaper`, `.destructive`, plus `.cream`, `.gated` (`TithePillButton.swift:36-47`) | Spec §6: one adaptive `Outline`, `Critical`; no separate dark/paper variants | degrades | A3, B2 |
| G12 | Radius naming | `card` 16, `block` 18, `cardLarge` 22, `deck` 24 (`:2238-2251`) | Spec §5.3: `radius16…` primitives with component aliases | polish | A1 |
| G13 | Verification | ~25 ad hoc `scratchpad/lane-tools/capture-*.sh`; nothing sweeps all 100 `ScreenNode` fixtures (`DebugScreenRouter.swift:32`); `compare.mjs` is not called by `ship-check.sh` | A migration across ~500 call sites has no single regression gate | blocks the plan | Task 0 |
| G14 | The linter | `.claude/hooks/tithe-design-linter.sh` documents "Exit 2 = block" (`:6`) and always exits 0 (`:128`) | Advisory only; misdescribes itself | polish | Carried |
| G15 | Release reach | `TitheColors.cream`: 40 shipped uses + 10 in `TitheWidgets/TitheWidgetsBundle.swift` (the one extension that compiles the design file, `project.pbxproj` `C4A692D0F002FCCADB4F0135`) | Any VALUE change to a shared primitive reaches Release and the widget | blocks launch if done by accident | D, gated |

**Happy-path gaps:** G1, G2, G8, G11, G12 (the spec's names and layers do not exist). **Error states:** G3, G5 (a name that means two things is this flow's "validation error"; it must fail at compile time, not at review). **Branch recovery:** G13 (there is no way today to prove a call-site change moved no pixel, so no way to back out safely) and G15 (no fence between a redesign change and a Release change).

## 2 · Interaction model: the life of a renamed token

The only multi-step logic in this plan is the alias lifecycle. A token is never renamed in one move, because 118 shipped call sites and a widget target read the old names.

**Design decision:** canonical name added as the definition; the old name becomes a deprecated alias pointing at it; redesign call sites migrate; the alias is removed only when its use count outside the design file is zero (spec §9, "Removal criteria"). Value changes never ride on a rename: a commit either renames (captures byte-identical) or changes a value (captures move, founder judges), never both.

```mermaid
sequenceDiagram
    participant Spec as 02-TOKENS.md
    participant DS as TitheDesignSystem.swift
    participant Pin as RedesignTokenPinTests
    participant Site as Call sites (redesign)
    participant Sweep as capture-sweep (100 nodes)
    participant F as Founder
    Spec->>Pin: pin written first (canonical name == value): RED, name missing
    Pin->>DS: canonical token added; old name = deprecated alias: GREEN
    DS->>Sweep: sweep vs BASE
    Sweep-->>DS: 100/100 byte-identical (Phase A, B gate)
    Site->>Site: codemod old name → canonical (redesign files only)
    Site->>Sweep: sweep vs BASE
    Sweep-->>Site: 100/100 byte-identical
    Note over DS,F: Phase C only: a VALUE changes
    DS->>Sweep: sweep vs BASE → diffs expected
    Sweep->>F: contact sheet, before / after, per node
    F-->>Sweep: picture judgement → references re-baselined, divergence list updated
```

```mermaid
stateDiagram-v2
    [*] --> LegacyOnly: old name is the definition
    LegacyOnly --> Aliased: Phase A (canonical defined, old = @available(deprecated) alias)
    Aliased --> RedesignMigrated: Phase B (redesign uses == 0, sweep identical)
    RedesignMigrated --> ValueRuled: Phase C (redesign reads the ruled value, founder judged)
    RedesignMigrated --> RedesignMigrated: shipped + widget still read the alias (Release untouched)
    ValueRuled --> Retired: Phase D, founder-converted (shipped uses == 0, alias deleted)
    Retired --> [*]
```

## 3 · Component and state specification

**State matrix: which value each surface reads, by phase.**

| Value | Today (redesign) | Today (shipped core loop) | After C (redesign) | After C (shipped) | After D |
|---|---|---|---|---|---|
| Dark ground | `TitheDark.ground #1A1211` | same | `backgroundPrimary` → `espressoDeep #1E1515` | `#1A1211` unchanged | `#1E1515` |
| Primary ink on dark | `statementInk`/`TitheDark.ink #F5F1EA`, `creamInk #F1F1EB` | `TitheDark.ink #F5F1EA` | `textPrimaryOnDark` → `bone #F1F1EB` | unchanged | bone |
| Secondary ink | `TitheDark.ink70` 0.70 | same | `textSecondaryOnDark` bone @ 0.66 | unchanged | 0.66 |
| Tertiary ink | `TitheDark.ink62` 0.62 | same | `textTertiaryOnDark` bone @ 0.58 | unchanged | 0.58 |
| Tile | `TitheDark.tile` / `groundTile #241A18` | `TitheDark.tile` | `surfaceSubtleDark` → `espressoTile` | unchanged | same hex, no pixel change |

**Hierarchy with tokens (the new layer, colour):** `skye` → `actionPrimaryFill` → `TithePillButton.primary.fill`; `bone` → `textPrimaryOnDark` / `textSecondaryOnDark` (0.66) / `textTertiaryOnDark` (0.58) / `textStatementSubOnDark` (0.76); `espressoInk` → `textPrimaryOnLight` / `textSecondaryOnLight` (0.70) / `textTertiaryOnLight` (0.68); `espressoDeep` → `backgroundPrimary`, `actionPrimaryInk`; `espressoDeepest` → `backgroundImmersive`; `paper` → `backgroundPaper`; `bone` → `backgroundUtility`; `espressoTile` → `surfaceSubtleDark`; `rouge` → `stateCritical`, `financialAccent`, `actionCritical`; `butter` → `stateCarriedSurface`, `stateSettlementSurface`.

**Interaction rules:** none change. No animation, navigation trigger or member-facing string is touched by this plan.

**The seam this creates, stated plainly (decision D-T1, founder's):** the shipped terms screen (`SessionSetupView`) is hosted inside the redesign's setup flow on both routes. After Phase C its neighbours sit on `#1E1515` with bone ink while it stays on `#1A1211` with ivory, a difference of 4/3/4 in RGB on the ground. Phase D removes the seam by changing `TitheDark`'s values, which repaints eleven shipped files on Release. This plan stops before Phase D and asks.

## Carried, not settled

- **G14** the hook linter's false "blocks" header: one-line doc fix, carried to the register triage.
- **`scrimBase` vs `espressoDeepest`**, **line heights**, **the 272pt shield CTA**, **press-state value** (`TitheButtonMotion.pressBrightness`, spec §6.6 says confirm by visual QA): the token document's own open decisions; untouched here.
- **`AppDesignSystem.swift`**: 27 non-frozen files still read it (`AppControls.swift` 83 hits). Out of scope; it retires with the legacy screens.
- **FD-111's "two ink tiers on Home"**: Home consumes `textPrimaryOnDark` and `textSecondaryOnDark` only; the tertiary token exists for other surfaces. No conflict.
- **Text over photography and scrims** (FD-116 c): not a token-ladder problem; measured in the Home plan.

---

**Goal:** Bring `TitheDesignSystem.swift` and every redesign call site onto the token architecture, names and ruled values of `.planning/design/02-TOKENS.md`, without changing one Release pixel.

**Architecture:** Four phases with different gates. **A** adds the canonical and semantic tokens as definitions and turns old names into deprecated aliases (zero pixel change). **B** migrates redesign call sites by codemod (zero pixel change). **C** applies the founder's four ruled values to the redesign only (captures move; founder judges; references re-baseline). **D** (not executed by this plan) is the Release-reaching remainder, staged as a proposal.

**Tech Stack:** Swift 5.9, SwiftUI, XCTest, `xcrun simctl`, `cmp`, the drop's `pixelmatch` tooling (`_claude_code/tools/compare.mjs`).

**Spec:** `.planning/design/02-TOKENS.md` (tokens), `.planning/design/design-law.md` (law), rulings in `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §S.

## Global Constraints

- **Release byte-identity.** No VALUE read by a file outside `Tithe/Screens/Redesign`, `Tithe/Components/Redesign` and `Tithe/Debug` changes in Phases A to C. `enum TitheDark`'s values, `TitheColors.cream`'s value, the old `bone #F4F2EC` value and every `TitheTypography` static read by a shipped file keep their values. Renaming a DEFINITION while leaving a same-valued alias under the old name is allowed; editing a shipped call site is not (except Task A1's five-site `bone` → `suedeBone` rename in `TitheSuedeBackground.swift`, which is rename-only).
- **One kind of change per commit.** A commit either renames/aliases (sweep: 100/100 byte-identical or self-unstable) or changes a value (sweep: diffs listed per node). Never both.
- **Ruled values, verbatim:** `bone = #F1F1EB`; `ivory` dropped; dark ground `#1E1515`; `bodyLarge` 20pt. Secondary/tertiary on dark 0.66/0.58, on light 0.70/0.68, statement sub 0.76 (`02-TOKENS.md` §3.3).
- **Untouched:** the nine money-path files; `SessionService.swift`, `SessionPhase.swift`, `ShieldEnforcementService.swift`, `Schema*.swift`, `TitheMigrationPlan.swift`, `QuizViewModel.swift`, `HabitRecommendationEngine.swift`; `AppDesignSystem.swift`, `FocusHome.swift` (frozen); every `#if REDESIGN_ENABLED` site and its bare `#else`.
- **No member-facing string changes.** No new token or component name encodes "path", "shield" or "session" (`02-TOKENS.md` §10, design law §1).
- **Registries are append-only:** `TitheTypography.allTextTokens` (`:1356-1398`) gains entries, never loses them, in this plan (`BrandFontTests` walks it by name).
- **Pins and mutants:** every pin names the token it guards; one named mutant per pin, killed by that pin's assertion with zero build failures, one file per mutant, tree clean between, harness verify/clean lines teed into the task's log (`scratchpad/lane-tools/mutant-harness.sh`).
- **Gates per task:** focused classes (`RedesignTokenPinTests`, `TithePrimitivesPinTests`, `CoreLoopDesignTokenTests`, `BrandFontTests`, `RedesignDesignLinterTests`) plus, for any task that edits a Redesign screen file, `HomeCopyPinTests`, `ObligationScreensPinTests`, `OtherTabsPinTests`, `WorthyHabitsPinTests`, `CoreLoopCopyTests`; then the full suite once on an erased lane simulator. Lane: `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`; simulator `21BBED78-8619-4DEC-863D-BC0822AC0764`; DerivedData `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3`.
- **Git:** commits end `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`; never push, reset, stash, clean or `checkout --`.
- **Runs after** the setup-flow truth-fixes plan closes (one writer per branch).

## File structure

| File | Responsibility in this plan |
|---|---|
| `scripts/capture-sweep.sh` (create) | Capture all 100 fixture nodes into a directory |
| `scripts/cmp-sweep.sh` (create) | Compare two sweep directories; honour the unstable list |
| `scripts/capture-sweep.unstable` (create) | Nodes that differ from themselves on one binary |
| `Tithe/Design/TitheDesignSystem.swift` | All token definitions and aliases |
| `Tithe/Design/TitheTextStyle.swift` (create) | `TitheTextStyle` + `.titheText(_:)`: font and proportional tracking in one call |
| `Tithe/Components/Redesign/TithePillButton.swift` | `.outline` (adaptive), `.critical`; old cases deprecated |
| `Tithe/Components/Redesign/TitheSurface.swift` (create) | `TitheSurface` environment value (`.dark` / `.paper`) |
| `Tithe/Components/TitheSuedeBackground.swift` | five-site `bone` → `suedeBone` rename only |
| `TitheTests/RedesignTokenPinTests.swift` | the pins |
| `TitheTests/TokenMigrationPinTests.swift` (create, registered in `project.pbxproj`) | source-scan pins: zero old names in redesign files; zero `TitheDark.` in redesign files after C |

---

### Task 0: the sweep, because nothing else can prove "no pixel moved"

**Files:** Create `scripts/capture-sweep.sh`, `scripts/cmp-sweep.sh`, `scripts/capture-sweep.unstable`.

**Interfaces:** Produces `capture-sweep.sh <outdir>` and `cmp-sweep.sh <baseDir> <headDir>` (exit 0 when every stable node is byte-identical; prints one line per node).

- [ ] **Step 1: write `scripts/capture-sweep.sh`**

```bash
#!/bin/bash
# Capture every DebugScreenRouter fixture node (-titheScreen <node>) into <outdir>.
# usage: scripts/capture-sweep.sh <outdir>
set -u
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
UDID=21BBED78-8619-4DEC-863D-BC0822AC0764
BUNDLE=com.takeyourtithe.tithe
APP="$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p3/Build/Products/Debug-iphonesimulator/Tithe.app"
OUT=${1:?outdir}; mkdir -p "$OUT"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
NODES=$(python3 - "$ROOT/Tithe/Debug/DebugScreenRouter.swift" <<'PY'
import re,sys
src=open(sys.argv[1]).read()
m=re.search(r'enum ScreenNode: String, CaseIterable \{(.*?)\n\s*(?:var|static|func|init|//\s*MARK|\})', src, re.S)
names=re.findall(r'\b([a-z][A-Za-z0-9]*)\b', ' '.join(l for l in m.group(1).splitlines() if not l.strip().startswith('//')))
names=[n for n in names if n!='case']
assert len(names)==len(set(names)), "duplicate node"
print('\n'.join(names))
PY
)
COUNT=$(echo "$NODES" | wc -l | tr -d ' ')
[ "$COUNT" -eq 100 ] || { echo "expected 100 ScreenNode cases, parsed $COUNT — update this number only if the enum really changed"; exit 2; }
xcrun simctl boot $UDID 2>/dev/null
xcrun simctl status_bar $UDID override --time 9:41 --cellularBars 4 --batteryState charged --batteryLevel 100
xcrun simctl terminate $UDID $BUNDLE 2>/dev/null; xcrun simctl uninstall $UDID $BUNDLE 2>/dev/null
xcrun simctl install $UDID "$APP"
for n in $NODES; do
  SIMCTL_CHILD_TITHE_SESSION_PHASE=idle xcrun simctl launch --terminate-running-process $UDID $BUNDLE --args -titheScreen "$n" >/dev/null
  sleep 5
  xcrun simctl io $UDID screenshot --type=png "$OUT/$n.png" >/dev/null 2>&1 && echo "captured $n" || echo "FAILED $n"
done
```

- [ ] **Step 2: write `scripts/cmp-sweep.sh`**

```bash
#!/bin/bash
# usage: scripts/cmp-sweep.sh <baseDir> <headDir>   exit 0 iff every stable node is byte-identical
set -u
B=${1:?base}; H=${2:?head}; HERE="$(cd "$(dirname "$0")" && pwd)"
fail=0; same=0; unstable=0
for f in "$B"/*.png; do
  n=$(basename "$f" .png)
  if grep -qx "$n" "$HERE/capture-sweep.unstable" 2>/dev/null; then echo "UNSTABLE  $n (judge by diff bands)"; unstable=$((unstable+1)); continue; fi
  if cmp -s "$f" "$H/$n.png"; then echo "IDENTICAL $n"; same=$((same+1)); else echo "DIFFERS   $n"; fail=$((fail+1)); fi
done
echo "identical $same · differs $fail · unstable $unstable"
[ $fail -eq 0 ]
```

- [ ] **Step 3: find the self-unstable nodes.** Build HEAD once, run `scripts/capture-sweep.sh /tmp/sweep-a` then `scripts/capture-sweep.sh /tmp/sweep-b` on the SAME binary, then `scripts/cmp-sweep.sh /tmp/sweep-a /tmp/sweep-b`. Every `DIFFERS` node goes into `scripts/capture-sweep.unstable`, one per line, with the differing pixel rows noted in the task report (`scratchpad/lane-tools/exactdiff.mjs`). Expected: a small number (live clocks; the seeded `sessionSetup` precedent was rows 496–509pt). Re-run `cmp-sweep.sh`: exit 0.
- [ ] **Step 4: capture the plan's BASE.** `scripts/capture-sweep.sh scratchpad/token-migration/base` on the commit this plan starts from. This directory is the reference for every Phase A and B gate.
- [ ] **Step 5: commit** `tooling: capture-sweep and cmp-sweep — all 100 fixture nodes, self-unstable nodes listed`.

### Task A1: colour primitives, semantic colours, radii — definitions and aliases only

**Files:** Modify `Tithe/Design/TitheDesignSystem.swift` (`TitheColors` `:7-526`, `TitheRadius` `:2216-2258`, `TitheLayout` `:2612-2649`); Modify `Tithe/Components/TitheSuedeBackground.swift:112,119,213,221,226`; Test `TitheTests/RedesignTokenPinTests.swift`.

**Interfaces — Produces:** `TitheColors.butter`, `.bone` (`#F1F1EB`), `.suedeBone` (`#F4F2EC`), `.espressoTile`, `.espressoInk`; semantic `TitheColors.backgroundPrimary`, `.backgroundImmersive`, `.backgroundPaper`, `.backgroundUtility`, `.surfaceSubtleDark`, `.textPrimaryOnDark`, `.textSecondaryOnDark`, `.textTertiaryOnDark`, `.textStatementSubOnDark`, `.textPrimaryOnLight`, `.textSecondaryOnLight`, `.textTertiaryOnLight`, `.actionPrimaryFill`, `.actionPrimaryInk`, `.actionCritical`, `.stateCritical`, `.financialAccent`, `.stateCarriedSurface`, `.stateSettlementSurface`, `.dividerSubtleOnDark`, `.dividerSubtleOnLight`, `.borderStrongOnDark`, `.borderStrongOnLight`; `TitheRadius.radius16/18/22/24/radiusCapsule` and `.recordCell/.choiceBlock/.planCard/.exitDeck/.cta`; `TitheLayout.hairlineWidth`.

- [ ] **Step 1: write the failing pins** (append to `RedesignTokenPinTests`)

```swift
func testCanonicalPrimitivesPinTheRuledHexes() {
    XCTAssertEqual(TitheColors.butter.hexString, "#FFF6D0")
    XCTAssertEqual(TitheColors.bone.hexString, "#F1F1EB", "founder ruling 2026-09-18: bone = #F1F1EB")
    XCTAssertEqual(TitheColors.suedeBone.hexString, "#F4F2EC", "the pre-ruling bone, kept for the shipped suede CTAs until Phase D")
    XCTAssertEqual(TitheColors.espressoTile.hexString, "#241A18")
    XCTAssertEqual(TitheColors.espressoInk.hexString, "#2B1F14")
}

func testSemanticColoursResolveToTheirPrimitives() {
    XCTAssertEqual(TitheColors.backgroundPrimary.hexString, "#1E1515", "founder ruling 2026-09-18: ground #1E1515")
    XCTAssertEqual(TitheColors.backgroundImmersive.hexString, "#151210")
    XCTAssertEqual(TitheColors.backgroundPaper.hexString, "#FAF8F0")
    XCTAssertEqual(TitheColors.backgroundUtility.hexString, "#F1F1EB")
    XCTAssertEqual(TitheColors.surfaceSubtleDark.hexString, "#241A18")
    XCTAssertEqual(TitheColors.actionPrimaryFill.hexString, "#A8C8E6")
    XCTAssertEqual(TitheColors.actionPrimaryInk.hexString, "#1E1515")
    for c in [TitheColors.actionCritical, TitheColors.stateCritical, TitheColors.financialAccent] {
        XCTAssertEqual(c.hexString, "#D32929")
    }
    for c in [TitheColors.stateCarriedSurface, TitheColors.stateSettlementSurface] {
        XCTAssertEqual(c.hexString, "#FFF6D0")
    }
}

func testTextTiersPinTheAsymmetricLadder() {
    let dark: [(Color, Double)] = [(TitheColors.textPrimaryOnDark, 1.00), (TitheColors.textSecondaryOnDark, 0.66),
                                   (TitheColors.textTertiaryOnDark, 0.58), (TitheColors.textStatementSubOnDark, 0.76)]
    for (c, a) in dark { XCTAssertEqual(c.hexString, "#F1F1EB"); XCTAssertEqual(c.alphaComponent, a, accuracy: 0.001) }
    let light: [(Color, Double)] = [(TitheColors.textPrimaryOnLight, 1.00), (TitheColors.textSecondaryOnLight, 0.70),
                                    (TitheColors.textTertiaryOnLight, 0.68)]
    for (c, a) in light { XCTAssertEqual(c.hexString, "#2B1F14"); XCTAssertEqual(c.alphaComponent, a, accuracy: 0.001) }
}

func testOldColourNamesAreSameValuedAliases() {
    XCTAssertEqual(TitheColors.cream.hexString, TitheColors.butter.hexString)
    XCTAssertEqual(TitheColors.creamDark.hexString, TitheColors.bone.hexString)
    XCTAssertEqual(TitheColors.creamInk.hexString, TitheColors.bone.hexString)
    XCTAssertEqual(TitheColors.groundTile.hexString, TitheColors.espressoTile.hexString)
    XCTAssertEqual(TitheColors.inkLightMode.hexString, TitheColors.espressoInk.hexString)
    XCTAssertEqual(TitheColors.ground.hexString, TitheColors.espressoDeep.hexString)
}

func testRadiusPrimitivesAndComponentAliases() {
    XCTAssertEqual(TitheRadius.radius16, 16); XCTAssertEqual(TitheRadius.radius18, 18)
    XCTAssertEqual(TitheRadius.radius22, 22); XCTAssertEqual(TitheRadius.radius24, 24)
    XCTAssertEqual(TitheRadius.recordCell, TitheRadius.radius16); XCTAssertEqual(TitheRadius.choiceBlock, TitheRadius.radius18)
    XCTAssertEqual(TitheRadius.planCard, TitheRadius.radius22);   XCTAssertEqual(TitheRadius.exitDeck, TitheRadius.radius24)
    XCTAssertEqual(TitheRadius.card, TitheRadius.recordCell);     XCTAssertEqual(TitheRadius.block, TitheRadius.choiceBlock)
    XCTAssertEqual(TitheRadius.cardLarge, TitheRadius.planCard);  XCTAssertEqual(TitheRadius.deck, TitheRadius.exitDeck)
    XCTAssertEqual(TitheLayout.hairlineWidth, 1)
}
```

(`hexString` / `alphaComponent` are the helpers `CoreLoopDesignTokenTests.swift:109-110` already uses.)

- [ ] **Step 2: run and see red.** `xcodebuild test -only-testing:TitheTests/RedesignTokenPinTests …` — expected: compile errors naming `butter`, `suedeBone`, `backgroundPrimary` (a compile red is the honest red for a missing symbol; the mutants in Step 6 supply the assertion reds).
- [ ] **Step 3: rename the old `bone`** in `TitheDesignSystem.swift:432`: `static let suedeBone = Color(hex: "F4F2EC")  // pre-2026-09-18 "bone"; the shipped suede CTA label. Retires into bone in Phase D.` and replace `TitheColors.bone` → `TitheColors.suedeBone` at the five `TitheSuedeBackground.swift` sites. No other file reads it.
- [ ] **Step 4: add the canonical primitives and turn old names into aliases.** In the redesign block (`:517-525`), definitions move to the canonical names:

```swift
// MARK: - Canonical primitives (02-TOKENS.md §3.1, 2026-09-18)
static let butter       = Color(hex: "FFF6D0")
static let bone         = Color(hex: "F1F1EB")  // founder ruling 2026-09-18
static let espressoTile = Color(hex: "241A18")
static let espressoInk  = Color(hex: "2B1F14")

// MARK: - Deprecated aliases — same value, old name. Removed when uses outside this file reach zero (§9).
@available(*, deprecated, renamed: "bone")         static let creamInk     = bone
@available(*, deprecated, renamed: "espressoTile") static let groundTile   = espressoTile
@available(*, deprecated, renamed: "espressoInk")  static let inkLightMode = espressoInk
@available(*, deprecated, renamed: "espressoDeep") static let ground       = espressoDeep
```

`cream` (`:36`) and `creamDark` (`:48`) are read by shipped files and the widget; they become plain aliases WITHOUT the deprecation attribute, so Release builds gain no warnings: `static let cream = butter`, `static let creamDark = bone`. `statementInk`, `scrimBase`, `paper`, `insightSlate`, `pendingGold` are untouched in this task. If the deprecation attribute makes `RedesignDesignLinterTests` or the build's warning budget fail, drop the attribute and rely on `TokenMigrationPinTests` (Task B1) instead, and say so in the report.

- [ ] **Step 5: add the semantic layer** directly below:

```swift
// MARK: - Semantic colours (02-TOKENS.md §3.2) — what a colour DOES
static let backgroundPrimary        = espressoDeep
static let backgroundImmersive      = espressoDeepest
static let backgroundPaper          = paper
static let backgroundUtility        = bone
static let surfaceSubtleDark        = espressoTile
static let textPrimaryOnDark        = bone
static let textSecondaryOnDark      = bone.opacity(TitheOpacity.soft)          // 0.66
static let textTertiaryOnDark       = bone.opacity(TitheOpacity.faint)         // 0.58
static let textStatementSubOnDark   = bone.opacity(TitheOpacity.statementSub)  // 0.76
static let textPrimaryOnLight       = espressoInk
static let textSecondaryOnLight     = espressoInk.opacity(TitheOpacity.softLight)   // 0.70
static let textTertiaryOnLight      = espressoInk.opacity(TitheOpacity.faintLight)  // 0.68
static let dividerSubtleOnDark      = bone.opacity(TitheOpacity.hairline)           // 0.14
static let dividerSubtleOnLight     = espressoInk.opacity(0.12)
static let borderStrongOnDark       = bone.opacity(TitheOpacity.hairlineStrong)     // 0.30
static let borderStrongOnLight      = espressoInk.opacity(0.24)
static let actionPrimaryFill        = skye
static let actionPrimaryInk         = espressoDeep
static let actionCritical           = rouge
static let stateCritical            = rouge   // a critical state and a financial moment share a colour, not a meaning
static let financialAccent          = rouge
static let stateCarriedSurface      = butter
static let stateSettlementSurface   = butter
```

and in `TitheRadius`: `static let radius16: CGFloat = 16`, `radius18 = 18`, `radius22 = 22`, `radius24 = 24`, `radiusCapsule: CGFloat = 9999`; `static let recordCell = radius16`, `choiceBlock = radius18`, `planCard = radius22`, `exitDeck = radius24`, `cta = radiusCapsule`; then `static let card = recordCell`, `block = choiceBlock`, `cardLarge = planCard`, `deck = exitDeck` replacing their literal definitions. In `TitheLayout`: `static let hairlineWidth: CGFloat = 1` (the existing `hairline = 0.5` is read by shipped files and stays).

- [ ] **Step 6: green, then mutants.** Focused classes green. Mutants, one file each: `a1-bone-hex` (`bone` → `F4F2EC`; killed by `testCanonicalPrimitivesPinTheRuledHexes`), `a1-secondary-alpha` (`textSecondaryOnDark` → `TitheOpacity.strong`; killed by `testTextTiersPinTheAsymmetricLadder`), `a1-alias-drift` (`creamInk` → `Color(hex: "F5F1EA")`; killed by `testOldColourNamesAreSameValuedAliases`), `a1-radius-alias` (`card` → `18`; killed by `testRadiusPrimitivesAndComponentAliases`).
- [ ] **Step 7: sweep.** Build, `scripts/capture-sweep.sh scratchpad/token-migration/a1`, `scripts/cmp-sweep.sh scratchpad/token-migration/base scratchpad/token-migration/a1 | tee <task log>`: exit 0. Additionally capture the five suede surfaces on the SHIPPED route (the audit screens that draw `TitheSuedeBackground`) before and after and `cmp` them: rename-only must be identical.
- [ ] **Step 8: full suite, commit** `tokens: canonical primitives, semantic colours and radius aliases (definitions only; old names alias them; zero pixel change)`.

### Task A2: `TitheTextStyle` — semantic text styles with tracking that scales

**Files:** Create `Tithe/Design/TitheTextStyle.swift` (register in `project.pbxproj`, app target AND `TitheWidgets` is NOT needed); Modify `TitheDesignSystem.swift` (`TitheTypography` registry `:1356-1398`, add `valueFigure`); Test `TitheTests/RedesignTokenPinTests.swift`.

**Interfaces — Produces:** `struct TitheTextStyle { let face: String; let size: CGFloat; let em: CGFloat; let relativeTo: Font.TextStyle }`, the statics `.display .statement .title .sectionTitle .bodyLarge .body .labelLarge .label .bodyMedium .bodySmall .caption .micro .microValue .cta .amountFigure .clockFigure .heroFigure .valueFigure .priceFigure .cellFigure`, and `View.titheText(_ style: TitheTextStyle) -> some View`.

Why a new type rather than renaming `TitheTypography` statics: `TitheTypography.bodyLarge` already means Roman 18 (three shipped uses), and the old statics are read by shipped files. A separate type carries the spec's names with no collision and no shipped edit, and it is the one place tracking can be made proportional (G9).

- [ ] **Step 1: failing pins**

```swift
func testSemanticTextStylesPinTheSpecTable() {
    let t: [(TitheTextStyle, String, CGFloat, CGFloat)] = [
        (.display, "NeueHaasDisplay-Bold", 44, -0.038), (.statement, "NeueHaasDisplay-Bold", 38, -0.038),
        (.title, "NeueHaasDisplay-Bold", 34, -0.030),   (.sectionTitle, "NeueHaasDisplay-Bold", 22, -0.020),
        (.bodyLarge, "NeueHaasDisplay-Mediu", 20, -0.020), (.body, "NeueHaasDisplay-Roman", 19, -0.015),
        (.labelLarge, "NeueHaasDisplay-Mediu", 19, -0.015), (.label, "NeueHaasDisplay-Mediu", 18, -0.015),
        (.bodySmall, "NeueHaasDisplay-Roman", 16, 0),   (.caption, "NeueHaasDisplay-Roman", 14, 0),
        (.micro, "FuturaCyrillicBook", 11, 0.22),       (.microValue, "FuturaCyrillicBook", 12, 0.16),
        (.cta, "NeueHaasDisplay-Bold", 17, 0.02),
        (.amountFigure, "NeueHaasDisplay-Bold", 88, -0.045), (.clockFigure, "NeueHaasDisplay-Bold", 76, -0.045),
        (.heroFigure, "NeueHaasDisplay-Bold", 68, -0.045),   (.valueFigure, "NeueHaasDisplay-Bold", 54, -0.035),
        (.priceFigure, "NeueHaasDisplay-Bold", 26, -0.026),  (.cellFigure, "NeueHaasDisplay-Mediu", 24, -0.026)]
    for (s, face, size, em) in t {
        XCTAssertEqual(s.face, face); XCTAssertEqual(s.size, size); XCTAssertEqual(s.em, em, accuracy: 0.0001)
    }
    XCTAssertEqual(TitheTextStyle.bodyLarge.size, 20, "founder ruling 2026-09-18: bodyLarge 20pt")
}

/// Phase A keeps today's pixels: `bodyMedium` carries the SHIPPED tracking (-0.015em); the spec's 0 lands in Task C4.
func testBodyMediumKeepsItsShippedTrackingUntilPhaseC() {
    XCTAssertEqual(TitheTextStyle.bodyMedium.em, -0.015, accuracy: 0.0001)
}

func testTrackingIsProportionalToTheScaledSize() {
    XCTAssertEqual(TitheTextStyle.statement.tracking(atScaledSize: 38), -1.444, accuracy: 0.001)
    XCTAssertEqual(TitheTextStyle.statement.tracking(atScaledSize: 57), -2.166, accuracy: 0.001,
                   "02-TOKENS §4.5: tracking scales with the type, it is not frozen at the reference size")
}
```

- [ ] **Step 2: red** (compile: `TitheTextStyle` missing).
- [ ] **Step 3: implement `Tithe/Design/TitheTextStyle.swift`**

```swift
import SwiftUI

/// A semantic text style from `02-TOKENS.md` §4.2–4.3: face, reference size and PROPORTIONAL tracking.
struct TitheTextStyle: Equatable {
    let face: String
    let size: CGFloat
    let em: CGFloat
    let relativeTo: Font.TextStyle

    var font: Font { .custom(face, size: size, relativeTo: relativeTo) }
    func tracking(atScaledSize scaled: CGFloat) -> CGFloat { scaled * em }

    private static let bold = "NeueHaasDisplay-Bold", medium = "NeueHaasDisplay-Mediu"
    private static let roman = "NeueHaasDisplay-Roman", futura = "FuturaCyrillicBook"

    static let display      = TitheTextStyle(face: bold,   size: 44, em: -0.038, relativeTo: .title)
    static let statement    = TitheTextStyle(face: bold,   size: 38, em: -0.038, relativeTo: .title)
    static let title        = TitheTextStyle(face: bold,   size: 34, em: -0.030, relativeTo: .title)
    static let sectionTitle = TitheTextStyle(face: bold,   size: 22, em: -0.020, relativeTo: .title3)
    static let bodyLarge    = TitheTextStyle(face: medium, size: 20, em: -0.020, relativeTo: .title3)
    static let body         = TitheTextStyle(face: roman,  size: 19, em: -0.015, relativeTo: .body)
    static let labelLarge   = TitheTextStyle(face: medium, size: 19, em: -0.015, relativeTo: .callout)
    static let label        = TitheTextStyle(face: medium, size: 18, em: -0.015, relativeTo: .subheadline)
    static let bodyMedium   = TitheTextStyle(face: roman,  size: 17, em: -0.015, relativeTo: .body) // spec says 0: Task C4
    static let bodySmall    = TitheTextStyle(face: roman,  size: 16, em: 0,      relativeTo: .subheadline)
    static let caption      = TitheTextStyle(face: roman,  size: 14, em: 0,      relativeTo: .footnote)
    static let micro        = TitheTextStyle(face: futura, size: 11, em: 0.22,   relativeTo: .caption)
    static let microValue   = TitheTextStyle(face: futura, size: 12, em: 0.16,   relativeTo: .caption)
    static let cta          = TitheTextStyle(face: bold,   size: 17, em: 0.02,   relativeTo: .body)
    static let amountFigure = TitheTextStyle(face: bold,   size: 88, em: -0.045, relativeTo: .largeTitle)
    static let clockFigure  = TitheTextStyle(face: bold,   size: 76, em: -0.045, relativeTo: .largeTitle)
    static let heroFigure   = TitheTextStyle(face: bold,   size: 68, em: -0.045, relativeTo: .largeTitle)
    static let valueFigure  = TitheTextStyle(face: bold,   size: 54, em: -0.035, relativeTo: .largeTitle)
    static let priceFigure  = TitheTextStyle(face: bold,   size: 26, em: -0.026, relativeTo: .title2)
    static let cellFigure   = TitheTextStyle(face: medium, size: 24, em: -0.026, relativeTo: .title2)
}

private struct TitheTextModifier: ViewModifier {
    let style: TitheTextStyle
    @ScaledMetric private var scaled: CGFloat
    init(_ style: TitheTextStyle) {
        self.style = style
        _scaled = ScaledMetric(wrappedValue: style.size, relativeTo: style.relativeTo)
    }
    func body(content: Content) -> some View {
        content.font(style.font).tracking(style.tracking(atScaledSize: scaled))
    }
}

extension View {
    /// Font and proportional tracking in one call. At the default size this equals today's
    /// `.font(TitheTypography.x).tracking(RedesignTracking.x)` exactly.
    func titheText(_ style: TitheTextStyle) -> some View { modifier(TitheTextModifier(style)) }
}
```

Before relying on the `relativeTo` values above, read each matching `TitheTypography` static (`:828-855`) and copy ITS `relativeTo`; where they differ from this listing, the code wins and the listing is corrected in the report. The `.custom(…)` literal lives in `Tithe/Design/`, which the linter rules (`RedesignDesignLinterTests:106-110`) do not scan.

- [ ] **Step 4: green; mutants** `a2-bodylarge-21` (size 21 → killed by `testSemanticTextStylesPinTheSpecTable`), `a2-frozen-tracking` (`tracking(atScaledSize:)` returns `size * em` → killed by `testTrackingIsProportionalToTheScaledSize`).
- [ ] **Step 5: sweep** vs `base`: exit 0 (nothing calls the new type yet). Full suite. Commit `tokens: TitheTextStyle — the spec's text styles with tracking that scales with Dynamic Type (definitions only)`.

### Task A3: one adaptive Outline, and Critical

**Files:** Create `Tithe/Components/Redesign/TitheSurface.swift`; Modify `Tithe/Components/Redesign/TithePillButton.swift:36-47` and its metrics; Test `TitheTests/TithePrimitivesPinTests.swift`.

**Interfaces — Produces:** `enum TitheSurface { case dark, paper }`, `EnvironmentValues.titheSurface` (default `.dark`), `View.titheSurface(_:)`; `TithePillButton.Style.outline`, `.critical`.

- [ ] **Step 1: failing pins** (append to `TithePrimitivesPinTests`)

```swift
func testOutlineAdaptsToItsSurfaceInsteadOfShippingTwoVariants() {
    let dark = TithePillButton.Metrics.resolved(.outline, surface: .dark)
    let paper = TithePillButton.Metrics.resolved(.outline, surface: .paper)
    XCTAssertEqual(dark, TithePillButton.Metrics.resolved(.outlineDark, surface: .dark))
    XCTAssertEqual(paper, TithePillButton.Metrics.resolved(.outlineLight, surface: .paper))
}
func testCriticalIsDestructiveUnderItsSpecName() {
    XCTAssertEqual(TithePillButton.Metrics.resolved(.critical, surface: .dark),
                   TithePillButton.Metrics.resolved(.destructive, surface: .dark))
}
```

- [ ] **Step 2: red.** Then read `TithePillButton.Metrics` as it stands: if it already exposes a per-style value type (fill, ink, inkAlpha, border, borderAlpha), add `static func resolved(_ style: Style, surface: TitheSurface) -> Resolved` returning that type as an `Equatable` struct; if the values are computed inline in `body`, extract them into `Resolved` first with the existing pins green (a refactor commit on its own, sweep identical), then add the two cases.
- [ ] **Step 3: implement.** `TitheSurface.swift`:

```swift
import SwiftUI
/// The ground a control sits on. Buttons resolve their foreground and border from it (02-TOKENS §6.3).
enum TitheSurface { case dark, paper }
private struct TitheSurfaceKey: EnvironmentKey { static let defaultValue: TitheSurface = .dark }
extension EnvironmentValues {
    var titheSurface: TitheSurface { get { self[TitheSurfaceKey.self] } set { self[TitheSurfaceKey.self] = newValue } }
}
extension View { func titheSurface(_ s: TitheSurface) -> some View { environment(\.titheSurface, s) } }
```

In `TithePillButton`: `@Environment(\.titheSurface) private var surface`; `.outline` resolves to the `.outlineDark` values on `.dark` and the `.outlineLight` values on `.paper`; `.critical` resolves to `.destructive`'s. Old cases stay (Phase B migrates call sites). `.cream`, `.gated`, `.outlineHabits`, `.outlineHabitsPaper` are untouched and listed in the report as spec gaps for the founder (they are not in `02-TOKENS.md` §6).
- [ ] **Step 4: green; mutants** `a3-outline-paper-ink` (paper branch returns the dark ink → `testOutlineAdapts…`), `a3-critical-fill` (`.critical` gets a skye fill → `testCriticalIs…`). Sweep exit 0. Full suite. Commit `primitives: one adaptive Outline and Critical on TithePillButton (old cases kept; zero pixel change)`.

### Task B1: redesign call sites onto canonical and semantic colours (codemod, zero pixel)

**Files:** every `.swift` under `Tithe/Screens/Redesign`, `Tithe/Components/Redesign`, `Tithe/Debug`; Create `TitheTests/TokenMigrationPinTests.swift` (register in `project.pbxproj` beside `RedesignTokenPinTests.swift`).

- [ ] **Step 1: failing source-scan pin**

```swift
import XCTest
final class TokenMigrationPinTests: XCTestCase {
    private static let roots = ["Tithe/Screens/Redesign", "Tithe/Components/Redesign", "Tithe/Debug"]
    private func redesignSources() throws -> [(String, String)] {
        let repo = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        var out: [(String, String)] = []
        for r in Self.roots {
            let e = FileManager.default.enumerator(at: repo.appendingPathComponent(r), includingPropertiesForKeys: nil)!
            for case let u as URL in e where u.pathExtension == "swift" { out.append((u.lastPathComponent, try String(contentsOf: u))) }
        }
        XCTAssertGreaterThanOrEqual(out.count, 60, "the sweep must see the redesign files")
        return out
    }
    func testNoRedesignFileReadsARetiredColourName() throws {
        let retired = ["TitheColors.creamInk", "TitheColors.creamDark", "TitheColors.groundTile",
                       "TitheColors.inkLightMode", "TitheColors.ground\\b", "TitheColors.cream\\b"]
        for (file, src) in try redesignSources() { for name in retired {
            XCTAssertNil(src.range(of: name, options: .regularExpression), "\(file) still reads \(name)")
        } }
    }
}
```

- [ ] **Step 2: red** (it lists every offending file). Record the counts in the log: expected `creamInk` 127, `ground` 17, `inkLightMode` 8, `cream` 4, `creamDark` 2, `groundTile` 2.
- [ ] **Step 3: the codemod** `scripts/tokens-codemod-b1.sh`, committed with the task:

```bash
#!/bin/bash
set -eu
FILES=$(grep -rlE 'TitheColors\.(creamInk|creamDark|groundTile|inkLightMode|ground|cream)\b' Tithe/Screens/Redesign Tithe/Components/Redesign Tithe/Debug --include='*.swift')
for f in $FILES; do
  perl -0pi -e '
    s/TitheColors\.creamInk\.opacity\(TitheOpacity\.soft\)/TitheColors.textSecondaryOnDark/g;
    s/TitheColors\.creamInk\.opacity\(TitheOpacity\.faint\)/TitheColors.textTertiaryOnDark/g;
    s/TitheColors\.creamInk\.opacity\(TitheOpacity\.statementSub\)/TitheColors.textStatementSubOnDark/g;
    s/TitheColors\.creamInk\.opacity\(TitheOpacity\.hairline\)/TitheColors.dividerSubtleOnDark/g;
    s/TitheColors\.creamInk\.opacity\(TitheOpacity\.hairlineStrong\)/TitheColors.borderStrongOnDark/g;
    s/TitheColors\.inkLightMode\.opacity\(TitheOpacity\.softLight\)/TitheColors.textSecondaryOnLight/g;
    s/TitheColors\.inkLightMode\.opacity\(TitheOpacity\.faintLight\)/TitheColors.textTertiaryOnLight/g;
    s/TitheColors\.creamInk\b/TitheColors.bone/g;
    s/TitheColors\.creamDark\b/TitheColors.bone/g;
    s/TitheColors\.groundTile\b/TitheColors.espressoTile/g;
    s/TitheColors\.inkLightMode\b/TitheColors.espressoInk/g;
    s/TitheColors\.ground\b/TitheColors.backgroundPrimary/g;
    s/TitheColors\.cream\b/TitheColors.butter/g;
  ' "$f"
done
```

The exact-pattern lines run first so an opacity pair becomes ONE semantic token; whatever remains becomes the same-valued primitive. `TitheColors.bone` where it is plainly primary text may be hand-promoted to `textPrimaryOnDark` only where the diff is one token for one token. Pins that source-scan screen files for an old NAME (the recon found none beyond this plan's own) are updated in the same commit if the full suite names one.
- [ ] **Step 4: green** (`testNoRedesignFileReadsARetiredColourName`), mutant `b1-revert-one` (restore `TitheColors.creamInk` in `TithePillButton.swift` → killed by that pin). Update `RedesignTokenPinTests.testRedesignGroundAndInkColorsPinTheirHex` (`:33-43`) to assert the canonical names, keeping the alias assertions from A1.
- [ ] **Step 5: sweep** vs `base`: exit 0. Screen-file focused classes, full suite. Commit `tokens: redesign call sites read canonical and semantic colours (codemod; 100/100 captures byte-identical)`.

### Task B2: redesign call sites onto `TitheTextStyle`, the adaptive buttons and the radius aliases

**Files:** the same three roots; `TokenMigrationPinTests.swift`.

- [ ] **Step 1: failing pins** added to `TokenMigrationPinTests`: no redesign file contains `RedesignTracking.` (every tracked style goes through `.titheText`), none contains `.outlineDark`, `.outlineLight` or `.destructive` as a `TithePillButton` style, none contains `TitheRadius.card\b|TitheRadius.block\b|TitheRadius.cardLarge\b|TitheRadius.deck\b`. `Tithe/Components/Redesign/TithePillButton.swift` itself is exempt from the style scan (it defines them).
- [ ] **Step 2: red, with counts logged.**
- [ ] **Step 3: migrate in four batches, one commit each, sweep after each:** (i) `Tithe/Components/Redesign` primitives; (ii) onboarding and permissions screens; (iii) session loop and obligation screens; (iv) Home, tabs, habits, settings. The mapping is fixed: `displayHeadline→.display`, `statementHeadline→.statement`, `headlineBold→.title`, `blockTitle→.sectionTitle`, `stepBody→.bodyLarge`, `subLarge→.body`, `labelLarge→.labelLarge`, `labelMedium→.label`, `bodyMedium→.bodyMedium`, `bodySmall→.bodySmall`, `subtitleSmall→.caption`, `microLabel→.micro`, `microValue→.microValue`, `ctaLabel→.cta`, the figures by name, `recordFigure` stays (it is not `valueFigure`: same size, different tracking; listed for the founder). A site is migrated only when it has BOTH `.font(TitheTypography.x)` and the matching `.tracking(…RedesignTracking.x)`: the pair becomes `.titheText(.y)`. A `.font` with no tracking call stays as it is and is counted in the report (migrating it would ADD tracking and move pixels; that is Phase C's kind of change). `stepBody` sites drawn at 21pt, if any exist as local overrides, are listed, not changed (Task C4).
   Buttons: `.outlineDark→.outline` (surface defaults to `.dark`), `.outlineLight→.outline` with `.titheSurface(.paper)` applied on that screen's paper ground container, `.destructive→.critical`. Radii: `card→recordCell`, `block→choiceBlock`, `cardLarge→planCard`, `deck→exitDeck`.
- [ ] **Step 4: green; mutants** `b2-raw-tracking` (reintroduce one `RedesignTracking.` use), `b2-old-outline` (one `.outlineDark`), each killed by its pin. Sweep exit 0 after every batch. One extra gate for this task: capture `homeIdle`, `commitReview`, `sessionSetup` and `clarNormal` at the two largest Dynamic Type sizes before and after (`xcrun simctl ui $UDID content_size extra-extra-extra-large`, then `accessibility-extra-extra-extra-large`); these WILL differ (tracking now scales); attach the pairs to the report for the founder's eye; nothing clips or truncates that did not before.
- [ ] **Step 5: full suite; commit per batch** `tokens: <batch> reads TitheTextStyle, adaptive buttons and radius aliases (captures byte-identical at the default size)`.

### Task B3: remove what nothing reads

- [ ] `pendingGold` (`:525`, 0 uses) and its assertion (`RedesignTokenPinTests.swift:42`) are deleted; a new pin asserts the design file's source contains neither `pendingGold` nor `E3C87E` inside `TitheColors` (`TitheDark.gold` is a shipped-palette static with one redesign use and is handled in C4). Mutant `b3-gold-returns`. Sweep exit 0. Commit `tokens: pendingGold removed (no proprietary pending hue)`.

### Task C1: drop ivory — the redesign's statement ink becomes bone  *(captures move)*

**Files:** the three redesign roots; `TitheDesignSystem.swift:522`; pins.

- [ ] **Step 1: failing pin** in `TokenMigrationPinTests`: no redesign file reads `TitheColors.statementInk`, `TitheColors.flowCream` or `TitheDark.ink\b`. Red: expected 190 + 12 + 21.
- [ ] **Step 2: codemod** `statementInk→textPrimaryOnDark`, `flowCream→textPrimaryOnDark`, `TitheDark.ink\b→TitheColors.textPrimaryOnDark` in the redesign roots only. `TithePillButton.Style.cream`'s fill (`statementInk`) becomes `TitheColors.bone`. `statementInk` and `flowCream` stay DEFINED (shipped files read `flowCream` six times; `TitheDark.ink` 45 times) and are not deprecated here.
- [ ] **Step 3: green; mutant** `c1-ivory-returns`. Update the `statementInk` hex pin to say it is a shipped-only value.
- [ ] **Step 4: sweep** into `scratchpad/token-migration/c1`; `cmp-sweep.sh base c1` now reports DIFFERS on most nodes. For every differing node run `_claude_code/tools/compare.mjs`-style pixelmatch and `scratchpad/lane-tools/diffbands.mjs`; the report tabulates node, % differing, bands. Expected character: every headline glyph shifts by (4, 0, 1) in RGB; no layout row moves. A node whose bands include a non-text row is a defect, not a consequence.
- [ ] **Step 5: founder gate.** Build the before/after contact sheet (one page, all differing nodes) and STOP: the references re-baseline only on the founder's word (FD-87 precedent). On approval, copy `c1` over the reference directory, append each node to `.planning/redesign/copy-divergence-from-prototype.md` under a new "Token rulings, 2026-09-18" heading, make `c1` the new BASE.
- [ ] **Step 6: commit** `tokens: ivory dropped — the redesign's primary ink is bone (founder ruling 2026-09-18; N nodes re-baselined)`.

### Task C2: the redesign's dark ground is `#1E1515`  *(captures move)*

- [ ] Same shape as C1. Pin: no redesign file reads `TitheDark.ground`, `TitheDark.radialMid` or `TitheDark.tile` (expected 18 + n + 15). Codemod: `TitheDark.ground→TitheColors.backgroundPrimary`, `TitheDark.tile→TitheColors.surfaceSubtleDark` (same hex, no pixel change on its own). `TitheDark.radialMid` sites are read first: a radial gradient whose mid stop was `#1A1211` between `radialTopEspresso #342624` and `radialBase #0E0908` becomes `backgroundPrimary`; capture those nodes individually and show them on the contact sheet, since a gradient's character can change more than a flat ground's. `TitheDark.homeGround #241A16`, `tabBarStandard #18110E`, `sessionFrame`, `termsGround`, `photoGround` are NOT in the founder's ruling and are not touched; they are listed in the report as grounds outside the palette for a later ruling. Mutant `c2-old-ground`. Sweep, bands, contact sheet, founder gate, re-baseline, commit `tokens: the redesign's dark ground is espressoDeep #1E1515 (founder ruling 2026-09-18)`.

### Task C3: the redesign's ink tiers are 0.66 and 0.58  *(captures move)*

- [ ] Pin: no redesign file reads `TitheDark.ink80`, `ink70`, `ink62`, `ink55`, `TitheDark.hairline`. Codemod: `ink70→TitheColors.textSecondaryOnDark`, `ink62→TitheColors.textTertiaryOnDark`, `TitheDark.hairline→TitheColors.dividerSubtleOnDark` (0.15 → 0.14). `ink80` (4 sites) and `ink55` (2 sites, the `.gated` button and one habit line) have no rung in `02-TOKENS.md` §3.3: `ink80→textStatementSubOnDark` (0.76) and `ink55→textTertiaryOnDark` (0.58) are PROPOSED, shown separately on the contact sheet, and revert to their old values if the founder prefers. The literal `.opacity(0.62)` at `HomeScreen.swift:982` and `Metrics.windowOpacity = 0.62` at `HomeScreen.swift:1231` become `TitheOpacity.faint`. Contrast is reported per token from the measured blend on `#1E1515` (secondary 7.40:1, tertiary 5.99:1, both above 4.5:1). Mutant `c3-old-tier`. Founder gate, re-baseline, commit.

### Task C4: the small ruled values  *(captures move, few nodes)*

- [ ] `TitheTextStyle.bodyMedium.em` −0.015 → 0 (spec §4.2); the Phase A pin `testBodyMediumKeepsItsShippedTrackingUntilPhaseC` is REPLACED by one asserting 0, first, red. Any redesign site drawing `stepBody` at 21 becomes 20 (`bodyLarge`, ruled). `TitheColors.insightSlate` (1 use) and `TitheDark.slate` (1 redesign use): the Clarity insight surface becomes `surfaceSubtleDark`; `insightSlate` is deleted with its pin (`:41`); `TitheDark.gold`'s one redesign use (the pending eyebrow) becomes `textSecondaryOnDark`, since pending is carried by language and hierarchy, not hue. These two are the most visible single-node changes in the plan and get their own before/after pair. Founder gate, re-baseline, commit.

### Task C5: `contentTop*` leaves the token set

- [ ] The four redesign uses (`contentTopDefault` 1, `Centered` 2, `Low` 1) live in `TitheGroundScreen` / `TitheStatementScreen` / `TitheDecisionScreen`. Read each: the value is a top inset from the frame's top edge in a 874pt reference. Replace with a relation that reproduces it at the reference frame and adapts elsewhere: `GeometryReader`-free where possible: `.padding(.top, max(safeAreaTop + k, …))` is NOT acceptable guesswork; the implementer measures the safe-area top on the lane simulator (the reference device) and expresses each inset as `safeArea.top + delta`, with `contentTopLow` re-expressed as bottom anchoring (content pinned above the CTA region with `Spacer(minLength:)`), which is what "low" means. Private, documented constants inside each grammar file replace the global tokens. Pins: `RedesignTokenPinTests.swift:177-187` loses the three lines; `TithePrimitivesPinTests.swift:256` is rewritten to assert the relation (inset == safe-area top + delta at the reference size). Gate: sweep byte-identical on the reference device (this task moves NO pixel at 402×874), PLUS captures of `manifesto`, `commitReview`, `celebration` on a second simulator size (iPhone SE-class) before and after, attached for the founder; a statement that was clipped before and is not now is the point of the task. Mutant `c5-hardcoded-inset`. Commit `layout: contentTop prototype coordinates leave the token set; the three grammars position by relation`.

### Task 6: gates, registers, close-out

- [ ] Full suite on an erased lane simulator; floor arithmetic in `scripts/ship-check.sh:84` (`MIN_IOS_TESTS`): starting floor + every pin this plan added − every pin it deleted, each named in the report. `bash scripts/ship-check.sh` after `xcrun simctl shutdown all` and an erase of iPhone 17 `EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`.
- [ ] Final sweep vs the last re-baselined BASE: exit 0.
- [ ] `.planning/design/02-TOKENS.md` §10: strike the four decisions the founder closed, dated. `FOUNDER-OPEN-DECISIONS.md`: FD-116 updated with what landed; new rows for the spec gaps this plan found and did not settle (`.cream`, `.gated`, `.outlineHabits*` button styles; `recordFigure` vs `valueFigure`; `ink80`/`ink55` rungs; the five `TitheDark` grounds outside the palette). `STATUS.md` and `.continue-here.md` updated in place.
- [ ] Write `.planning/proposals/2026-09-18-token-migration-phase-d.md` (Phase D, NOT executed): change `enum TitheDark`'s values to the ruled ones (ground, ink, 0.66/0.58), retire `suedeBone` into `bone`, rename `cream→butter` at the 40 shipped and 10 widget sites, delete the aliases. It lists the eleven shipped files and the widget, the Release captures it would need (Release configuration, shipped route), and the decision it waits on (D-T1).
- [ ] Report `.planning/redesign/part2-token-migration-report.md`; task reports archived with the commit hash.

## Decisions this plan needs from the founder, none of which blocks Phase A or B

- **D-T1 (the seam).** After Phase C the shipped terms screen inside the redesign flow still sits on `#1A1211` with ivory while its neighbours are on `#1E1515` with bone. Accept the seam until the shipped route retires, or convert Phase D (which repaints eleven shipped files on Release).
- **D-T2.** `ink80` → 0.76 and `ink55` → 0.58 (Task C3): approve on the contact sheet or keep the old rungs.
- **D-T3.** The button styles outside the spec (`.cream`, `.gated`, `.outlineHabits`, `.outlineHabitsPaper`): add them to `02-TOKENS.md` §6 or design them out.

## Self-review (done at write time)

- **Spec coverage:** §1 architecture → A1; §3.1 primitives → A1, C1; §3.1 removed → B3, C4; §3.2 semantics → A1, B1; §3.3 ladder → A1, C3; §4.2/4.3 → A2, B2; §4.5 tracking → A2; §4.6 Dynamic Type → B2's large-size captures (the seven `minimumScaleFactor` sites are listed in the close-out as carried: removing them is per-component design work); §5.2 → unchanged values, pinned; §5.3 → A1, B2; §5.4 → A1; §5.5 → C5; §6 → A3, B2 (§6.6 press value carried); §7 grammars → C5; §8 formatting → carried (its own spec); §9 migration constraints → Global Constraints, Phase D proposal; §10 → Task 6.
- **Placeholders:** none; two steps (A3 Step 2, C5) instruct the implementer to read a symbol before choosing between two stated constructions, because the right one depends on code shape not yet read, and both constructions are given.
- **Type consistency:** `TitheTextStyle` statics in A2 are the names B2 maps to; `TitheSurface`/`titheSurface(_:)` in A3 are what B2 applies; `TokenMigrationPinTests` created in B1 is extended in B2, C1–C3; `scripts/capture-sweep.sh` and `cmp-sweep.sh` from Task 0 are the gate in every later task.
