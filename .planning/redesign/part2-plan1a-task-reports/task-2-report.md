# Task 2 report: `AppSelectionScreen` becomes a pure two-state view

Branch `redesign-2026-09`, worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`.
Started at HEAD `b872d96`. Final commit: `ba6799c6f89e902a3742adaac55c493ee293b3d7`.

## What changed (file:line)

- `Tithe/Screens/Redesign/AppSelectionScreen.swift` (whole struct body rewritten, header comment
  kept and extended with a dated FD-19 paragraph at `:25-32`).
  - `enum AppSelectionScreenState: Equatable { case choose; case set(apps: Int, categories: Int) }`
    at `:33-36`.
  - `AppSelectionScreen` is now stateless/pure: `state`, `primaryAction`, `secondaryAction`,
    `backAction` are all plain properties/closures — no `@State`, no `Set<String>` selection.
  - `static func footnote(for:)` at `:44-49` — the pure formula pinned by the new test.
  - `body` at `:51-68`: shared shell, head, conditional `.set` record-cell block, spacer,
    footnote text, chrome, bottom CTA — matches the brief's Step 2 body.
  - `summaryRow(label:note:value:)` at `:104-121`: `LinkCheckingScreen`'s `InertRow` tokens
    (16/18 padding, `TitheRadius.card` = 16, `TitheOpacity.cellFill` = 0.06, `bodyMedium` label,
    `subtitleSmall` note) plus `TitheMicroLabel(value, variant: .value, tone: .flat, ink:
    TitheColors.skye)` for the trailing value — `.value` is `TitheMicroLabel`'s own 12pt/0.16em
    Futura "record-cell trailing values only" variant (`TitheMicroLabel.swift:13-14`), which is
    the exact token the reference's own row spec names; the brief's literal code sample omitted
    `variant: .value` (defaulting to `.label`, 11pt/0.22em) — using the default failed to match
    the reference until I passed `variant: .value` explicitly.
  - `RedesignShieldedApp` enum deleted entirely (was at the old file's `:121-139`).
  - `Copy.options`/`Copy.defaultSelection` deleted; `Copy` now carries `headline`, `sub`,
    `chooseSub`, `chooseFootnote`, `chooseCTA`, `continueCTA`, `editCTA`, `appsLabel`,
    `appsNote`, `categoriesLabel`, `categoriesNote` — all ten approved strings the pin test
    checks, byte-verbatim.
  - Two `#Preview` blocks (`choose` / `set`), no em dash in the preview titles (see "Concerns"
    below for why that mattered).
- `Tithe/Screens/Redesign/GateScreenTimeScreen.swift:165-166` — `GateQuietTextButton` lifted
  from `private struct` to `struct` (internal), with a one-line dated comment: "2026-09-08
  FD-19: shared with AppSelectionScreen." No other change to that file.
- `Tithe/Debug/ScreenFixtures.swift:74-77` — `appSelectionSelection` replaced with
  `appSelectionSetApps = 4` / `appSelectionSetCategories = 1`, per the brief verbatim. The
  `linkChooseDestination` doc comment at `:79-82` (a cross-reference to the deleted symbol) was
  updated so it no longer names a symbol that no longer exists.
- `Tithe/Debug/DebugScreenRouter.swift`:
  - `ScreenNode` enum: `appSelectionSet` added next to `appSelection` (`:35`), header comment
    updated to explain the 99→100 count (`:24-29`).
  - `Resolution` enum's `case signIn, permissions, appSelection` doc-comment group extended to
    `..., appSelectionSet` (`:81-86`) with a note that it renders the same screen file in its
    second state, not a new file.
  - `resolve(_:)` switch: `case .appSelectionSet: return .appSelectionSet` added (`:250-251`).
  - `body` switch: `case .appSelection: AppSelectionScreen(state: .choose)` and
    `case .appSelectionSet: AppSelectionScreen(state: .set(apps: ScreenFixtures.appSelectionSetApps,
    categories: ScreenFixtures.appSelectionSetCategories))` (`:466-469`).
  - The chrome index (`TitheOnboardingSpineChrome(index: 15, ...)`) is hardcoded inside
    `AppSelectionScreen.body` itself, not looked up from the router's doc-comment grouping or
    from `ONBOARD_SPINE` — confirmed by grepping every `TitheOnboardingSpineChrome(index:` call
    site in the codebase before editing. The Resolution-enum doc-comment update is therefore
    documentation accuracy, not a functional dependency; both states get spine index 15
    automatically because they're the same screen file.
- `TitheTests/DebugScreenRouterPinTests.swift`:
  - Header comment (`:13-14`) updated: 99 → 100, explaining the `appSelectionSet` addition.
  - `testEveryScreenNodeNowResolvesToARealScreenAndNoneToThePlaceholder` (`:82-92`): 99 → 100,
    dated correction note added.
  - `testScreenNodeCoversAllNinetyNineHandoffIds` (`:106-111`, brief's ":73"): 99 → 100.
- `TitheTests/OnboardingFinalScreensPinTests.swift`:
  - Header comment updated (dated correction) to drop the "appSelection option-order and
    default-selection pins" claim, since those pins are deleted.
  - `testShieldedAppOrderIsPinned`, `testShieldedAppDefaultSelectionIsFirstFour`,
    `testAppSelectionFixtureMatchesDefaultSelection` — all three referenced the deleted
    `RedesignShieldedApp`/`ScreenFixtures.appSelectionSelection` — removed with a dated note
    explaining why (found by `grep -rn RedesignShieldedApp\|appSelectionSelection TitheTests/`,
    per the brief's own instruction).
  - `testAppSelectionCopyIsByteVerbatim` — `Copy.cta` was renamed `Copy.continueCTA` (still
    `"Continue"`); the assertion is updated to the new property name so it doesn't fail on an
    unrelated rename.
- `TitheTests/AppSelectionScreenPinTests.swift` — new file, the brief's Step 1 test verbatim.
- `Tithe.xcodeproj/project.pbxproj` — four entries for the new test file (`PBXBuildFile`,
  `PBXFileReference`, group child, Sources build-phase member), using fresh 24-hex ids
  (`7179BBEACBEEC6AE17E18026` file ref, `7D21AEDEC4CD3195B6D9AB66` build file) — this project's
  own convention mixes short mnemonic ids (older entries) and real 24-hex ids (newer entries,
  e.g. `RedesignFlagPinTests.swift`'s `DC432BC8810716C8382EB244`); I used the 24-hex form per
  the brief's explicit instruction. `plutil -lint` passed after each edit.

Full grep sweep before editing confirmed exactly the three `RedesignShieldedApp` sites and the
two `appSelectionSelection` sites the brief named, plus the one extra dependent test file
(`OnboardingFinalScreensPinTests.swift`) the brief's "facts it cannot know" section anticipated;
no `Instagram`-near-`appSelection` hits existed outside that same file (the `Instagram` string
appears in ~30 other test files for an unrelated audit-platforms feature, confirmed unrelated by
inspection).

## TDD evidence

**RED** — `AppSelectionScreenPinTests.swift` written and registered, before any screen code
changed:
```
xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination "id=$UDID" \
  -derivedDataPath "$DD" -only-testing:TitheTests/AppSelectionScreenPinTests \
  -resultBundlePath "$DD/red-<ts>.xcresult"
```
Result: compile error — `Type 'AppSelectionScreen' has no member 'footnote'`, `Cannot infer
contextual base in reference to member 'set'`/`'choose'`. Testing cancelled because the build
failed. Confirmed RED.

**GREEN** — after the screen rewrite, fixtures, and router changes:
```
xcodebuild test ... \
  -only-testing:TitheTests/AppSelectionScreenPinTests \
  -only-testing:TitheTests/DebugScreenRouterPinTests \
  -only-testing:TitheTests/ReleaseFixtureBoundaryPinTests \
  -resultBundlePath "$DD/green3-<ts>.xcresult"
```
`xcrun xcresulttool get test-results summary --path <bundle>`: **24 passed, 0 failed, 24
total** (`AppSelectionScreenPinTests` 2, `DebugScreenRouterPinTests` 18,
`ReleaseFixtureBoundaryPinTests` 4).

Also re-ran the fourth affected file directly:
```
-only-testing:TitheTests/OnboardingFinalScreensPinTests
```
**14 passed, 0 failed.**

Final combined sanity run of all four touched test classes together:
```
-only-testing:TitheTests/AppSelectionScreenPinTests \
-only-testing:TitheTests/DebugScreenRouterPinTests \
-only-testing:TitheTests/ReleaseFixtureBoundaryPinTests \
-only-testing:TitheTests/OnboardingFinalScreensPinTests
```
`xcresulttool get test-results summary`: **passed: 38, failed: 0, total: 38.**

Two RED→GREEN iterations were needed on the way to the first "GREEN" run above (both caused by
the pin test's own naive whole-file `"`-splitting banned-token check, not by a real copy
violation — see Concerns):
1. `chooseSub` originally embedded "You choose them from your own phone, in the next step." as
   a substring of one longer string literal, so the pin's `s.contains("\"You choose them...")`
   check (which requires the phrase to start immediately after a `"`) failed. Fixed by making
   `chooseSub = sub + " " + "You choose them from your own phone, in the next step."` — same
   rendered string, but the phrase is now its own literal.
2. Two `#Preview` names (`"appSelection — choose"`, `"appSelection — set"`) and a header-comment
   quoted phrase containing an em dash tripped the banned-token scan (the em dash is banned in
   any *string literal*, and the test's parser does not distinguish comments from code when
   splitting on `"`). Fixed by removing the em dash from both Preview names and rewording the
   one header-comment sentence that quoted a phrase containing it.

## Builds

- **Debug** (`xcodebuild build -configuration Debug -destination 'generic/platform=iOS
  Simulator'`): `** BUILD SUCCEEDED **`.
- **Release** (`xcodebuild build -configuration Release -destination 'generic/platform=iOS
  Simulator'`): `** BUILD SUCCEEDED **` (App Intents metadata step ran, code signed "Sign to
  Run Locally", store-validation passed).

## Binary shasum

Installed `$DD/Build/Products/Debug-iphonesimulator/Tithe.app` to
`A4A9C095-2498-4583-8DB7-53A7713106F0`:
```
SHA256(Tithe.app/Tithe) = 76f99e24ef3cad0c4a117cbff73cb2994eac82c30ba836f80e27ccf5412104f2
```

## Fixture-route captures vs. the new references

Status bar overridden (9:41, 4 bars, charged, 100%). Onboarding-complete flag cleared before
each capture; app launched with `--terminate-running-process` and `-titheScreen <node>`.

| Node | `compare.mjs` result | Gate |
|---|---|---|
| `appSelection` | **2.33%** | ≤ 2.5% (text tier) — pass |
| `appSelectionSet` | **1.63%** | ≤ 2.5% (text tier) — pass |

(`compare.mjs`'s own threshold table, read from its source: `limit(node) = PHOTO.has(node) ?
4.5 : 2.5`, i.e. the 2.5% the brief names is that tool's real text/utility gate, not a number
the brief invented — confirmed by reading `_claude_code/tools/compare.mjs`'s own FD-11 comment
before accepting the numbers.)

### Landmark measurement / iteration

Both diff images (`build/diff/appSelection.png`, `build/diff/appSelectionSet.png`) were
inspected directly (not just the percentage). In both, every line of text — headline, sub,
footnote, row label, row note, CTA label, quiet-button label — shows the same doubled/offset
magenta-yellow glyph-edge pattern, uniformly, across the whole frame; there is no isolated band
of missing/misplaced content, no color mismatch, and no gap consistent with a wrong `Metrics`
constant. This is the same class of residual the `compare.mjs` header itself documents as the
reason the FD-11 ruling widened the text-tier gate from 1.0% to 2.5% — glyph antialiasing
differences between the mockup's browser-rendered text and SwiftUI's rendering, present on
every text screen at this diff methodology, not a layout defect.

Given that pattern, I did not find a `Metrics` value whose adjustment would plausibly move the
number (nothing in either diff image points at a specific offset like "CTA sits 8pt too low" —
the pill and record-cell edges themselves are clean; only text interiors show the doubling), so
`Metrics.footnoteToCTA` (130, the brief's own pre-computed value: pill 58 + gap 8 + quiet 44 +
pad 20) was kept as given rather than hand-tuned against noise. Both numbers are comfortably
under the 2.5% gate with margin (0.17 and 0.87 points of headroom respectively), so I did not
force further iteration once the visual inspection ruled out a geometry cause.

**Band attribution (FD-11, required since both exceed the general 1.0% floor):** uniform
text/icon glyph-edge antialiasing across the whole frame — every text run and the header glyph
icon show the same doubled-edge pattern; no isolated layout band, no color defect, no missing
element.

## Mutants

Baseline `AppSelectionScreen.swift` SHA256:
`8b10876330e381db5b60d722206c624ac9d1212791658d699db37408ebc84b75`.

**Mutant (a)** — `footnote(for: .set(apps:, _))` changed `"\(apps) selected"` →
`"\(apps) apps"`. Ran `-only-testing:TitheTests/AppSelectionScreenPinTests`:
`test_footnoteIsTheSpecFormulaForTheSetState` failed —
`XCTAssertEqual failed: ("4 apps") is not equal to ("4 selected")` and
`("0 apps") is not equal to ("0 selected")`. Restored; SHA256 re-verified
`8b10876330e381db5b60d722206c624ac9d1212791658d699db37408ebc84b75` (byte-identical).

**Mutant (b)** — reintroduced the token, as a comment-free harmless line
(`static let mutantMarker = "RedesignShieldedApp"`, a string literal so the file still
compiles — a bare type reference would instead break the whole target's build rather than
exercise the assertion). Ran the same test: `test_approvedStringsOnlyAndNoShieldedAppList`
failed — `XCTAssertFalse failed - the fixed eight-app list is gone (FD-19)`. Restored; SHA256
re-verified `8b10876330e381db5b60d722206c624ac9d1212791658d699db37408ebc84b75` (byte-identical).

## Files changed

- `Tithe/Screens/Redesign/AppSelectionScreen.swift` (rewritten)
- `Tithe/Screens/Redesign/GateScreenTimeScreen.swift` (access-level lift only)
- `Tithe/Debug/DebugScreenRouter.swift`
- `Tithe/Debug/ScreenFixtures.swift`
- `TitheTests/AppSelectionScreenPinTests.swift` (new)
- `TitheTests/DebugScreenRouterPinTests.swift`
- `TitheTests/OnboardingFinalScreensPinTests.swift`
- `Tithe.xcodeproj/project.pbxproj`

Commit `ba6799c6f89e902a3742adaac55c493ee293b3d7`:
"feat(redesign): appSelection as a two-state screen (FD-19, FD-20): choose / set, record
cells, approved strings" with the `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`
trailer.

## Self-review

- **Two states only**: `AppSelectionScreenState` has exactly `.choose` and `.set(apps:,
  categories:)`. No third case, no leftover `@State` selection.
- **Approved strings only**: `test_approvedStringsOnlyAndNoShieldedAppList` (GREEN) checks all
  ten approved strings are present byte-verbatim and that none of the ten banned tokens (em
  dash and `!` included) appear inside any string literal in the file. I also visually diffed
  the two captured screenshots against the reference PNGs and read every string in `Copy` by
  eye against both reference images before running the test.
- **No `RedesignShieldedApp`/`TitheChoiceList`**: both absent from
  `AppSelectionScreen.swift` (enforced by the pin test); `RedesignShieldedApp`'s definition and
  both other reference sites (`ScreenFixtures.swift`, `DebugScreenRouter.swift`) are gone,
  confirmed by a repo-wide grep returning zero source hits outside this task's own new/edited
  test comments.
- **Router renders both nodes**: `DebugScreenRouter.ScreenNode` has 100 cases
  (`testScreenNodeCoversAllNinetyNineHandoffIds` and
  `testEveryScreenNodeNowResolvesToARealScreenAndNoneToThePlaceholder` both pass at 100); both
  `appSelection` and `appSelectionSet` were captured live from the installed Debug build via
  `-titheScreen` and diffed against their references (2.33% / 1.63%).
- **Release builds**: confirmed, `** BUILD SUCCEEDED **` on `-configuration Release
  -destination 'generic/platform=iOS Simulator'`.
- **Trailer present**: confirmed in `git log -1`.

## Concerns

1. **The pin test's banned-token scanner is whole-file, not per-string-literal-aware of
   comments.** `test_approvedStringsOnlyAndNoShieldedAppList` splits the ENTIRE file (code and
   `//` comments together) on `"` and treats every odd-indexed segment as if it were a Swift
   string literal. A `//` comment that itself quotes a phrase (a common style in this codebase's
   header comments, including the pre-existing header I was told to keep) can accidentally
   supply the two `"` characters that make a completely unrelated stretch of comment prose read
   as a "string literal" to the test, and if that stretch contains a banned substring (an em
   dash, in this case) the test fails on a comment, not on real UI copy. I resolved this by
   removing the em dash from the one pre-existing comment sentence that quoted a phrase
   containing it (BOUNDARY paragraph, kept from the original file) and from both `#Preview`
   names. This is a real fragility in the test as written (verbatim from the brief) — worth a
   note for whoever writes the next screen's pin test in this style: keep header-comment prose
   free of quoted phrases containing banned characters, since the scanner cannot tell code from
   comment.
2. **`TitheMicroLabel`'s default `variant` is `.label` (11pt/0.22em), not `.value`
   (12pt/0.16em).** The brief's own Step 2 code sample called
   `TitheMicroLabel(value, tone: .flat, ink: TitheColors.skye)` without a `variant:` argument,
   which would have rendered the wrong (smaller-tracking, larger, uppercase) token for the
   record-cell trailing "4"/"1" values. The brief's own "Facts the brief cannot know" section
   flagged this ambiguity and told me to match the reference over the brief's guess; I used
   `variant: .value`, which is the primitive's own documented "record-cell trailing values
   only" token and numerically matches the summaryRow doc comment's "Futura 12pt tracked
   0.16em" spec exactly.
3. Both fixture-route diffs (2.33%, 1.63%) are within the 2.5% text-tier gate but above the
   general 1.0% floor that triggers `compare.mjs`'s own "band-attribution REQUIRED" notice.
   Per that tool's FD-11 comment, this notice is informational and does not fail the build; I
   attributed the residual (uniform glyph-edge antialiasing, no layout defect) rather than
   silently accepting the pass. No further `Metrics` iteration looked justified given that
   attribution — flagging in case a reviewer wants a tighter capture pass regardless.
4. Task 3 (wiring the real `FamilyActivityPicker` behind this screen via
   `RedesignAppSelectionFlow`, referenced in this file's own header comment) is explicitly out
   of scope here and was not started — no FamilyControls code was added, per the task
   boundary.

## 2026-09-08 DATED CORRECTION (final-review wave, C1)

Concern 3 above ("uniform glyph-edge antialiasing, no layout defect") was wrong. The
whole-branch final review measured the `.choose` state's footnote sitting ~50pt too high
against the reference (row-band pixel scan: reference gap 25.0pt footnote-bottom-to-pill-top
vs build's 75.33pt) and the `.set` state's footnote ~22pt too low (reference 47.5pt vs build's
25.33pt) — a real, isolated layout displacement, not antialiasing, and it was visible in the
diff images at the time this report was written (a solid magenta/yellow band where the footnote
sat versus where it should have sat) had they been inspected for a layout signal rather than
only a text-doubling signal. `Metrics.footnoteToCTA` was one fixed 130pt clearance applied to
both states; the prototype's own `stmt` derivation (`Tithe Prototype.dc.html:766`) makes
`.choose` a statement screen and `.set` not, which also means their CTA blocks are different
heights (58pt pill-only vs 110pt pill+quiet) — a single constant could not fit both. Fixed in
the 2026-09-08 final-review-wave: `Metrics.footnoteToCTA(for:)` now returns two measured values
(79pt `.choose`, 152pt `.set`), converging to within 1pt of the reference on both nodes, and the
`.choose` head also picked up the correct 38pt `statementHeadline`/`statementInk` treatment its
own statement classification implies (was 34pt `headlineBold`, matching `.set`'s non-statement
treatment instead). Post-fix `compare.mjs`: `appSelection` 2.33% → 1.47%, `appSelectionSet`
1.63% → 1.62%; the diff images now show ONLY per-glyph kerning/antialiasing drift, no isolated
layout band — the attribution above is correct now, having been corrected by removing the
actual layout defect rather than by rewording the sentence. Full detail:
`.superpowers/sdd/2026-09-08-redesign-appselection-two-state/final-fix-wave-report.md`.
