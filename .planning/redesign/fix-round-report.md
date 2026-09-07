# Fix round — whole-branch review findings, `redesign-2026-09`

Work order: `.planning/redesign/whole-branch-review.md` (verdict WARN, 0 CRITICAL · 5 HIGH ·
12 MEDIUM · 9 LOW), read at `48d52ac`. This report is written incrementally, one section per
finding, as each is verified. Every number below was produced in this session unless it is
explicitly labelled *asserted-by-others*.

## Lane

| thing | value |
|---|---|
| worktree | `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09` |
| base | `48d52ac` (the review commit) |
| DerivedData | `~/Library/Developer/Xcode/DerivedData/tithe-redesign-fixR` (new, lane-private) |
| simulator | `tithe-redesign-p10-sim` `23488B64-3DF9-4381-A8D9-678B29E32A29` (iPhone 16 Pro, iOS 26.2), booted |
| bundle id | `com.takeyourtithe.tithe` |
| gate | FD-11 — photo ≤ 4.5%, text ≤ 2.5%; band attribution required above 1.0% |
| suite floor at entry | `MIN_IOS_TESTS=1729` |

**Program pass count at entry: 75 of 99** (`compare.mjs --all` over the existing
`build/shots/` set, no recapture — reproduces the review's own table exactly). The 24 over
gate are listed in §H-5.

---

## H-1 · VoiceOver: hold-to-confirm and slide-to-commit were inert — FIXED

### What was wrong

`TitheHoldButton.swift`, `SessionLoopControls.swift`'s `TitheSlideToCommit` and
`TitheKnobConfirm` each carried exactly one interaction — a `DragGesture` — plus an
`.accessibilityAddTraits(.isButton)` that promised an activation none of them implemented.
VoiceOver synthesises no drag for a double-tap, so a VoiceOver member could not step away
(`exitPending`), could not commit (`commitReview`), could not confirm a shield
(`shieldConfirm`), could not lift a habit hold (`habHold`), and could not delete their
account (`setDelete`).

### What changed

* **`Tithe/Components/Redesign/TitheHoldButton.swift`**
  * New file-scope `TitheConfirmAccessibility` — the assistive vocabulary for all three
    controls in one place (`holdHint`, `slideHint`, `confirmActionName`, `commitActionName`,
    and `progressValue(for:)`). None of these strings has a prototype source: the `.dc.html`
    corpus carries exactly one accessibility string in total (`aria-label="Back"` on the
    onboarding spine), so the copy law has nothing to reproduce here. They are written to the
    voice law and pinned against it.
  * `TitheHoldButton` gains `.accessibilityElement(children: .ignore)`, `.accessibilityHint`,
    `.accessibilityValue` (progress), a default `.accessibilityAction` and a named
    `.accessibilityAction(named: "Confirm")`. `.isButton` is KEPT — the trait is now truthful.
  * `HoldState.confirmWithoutHold()` — the assistive path reuses the SAME one-shot machine
    the timed hold uses, so "completion fires exactly once" is one contract, not two, and an
    assistive confirm cannot strand `isHolding` true and kill the touch path.
  * **No `TapGesture` was added.** The 900ms hold's intent ("a deliberate act, never an
    accident") is honoured by requiring an explicit assistive ACTION. The touch path is
    byte-unchanged and a stray tap still does nothing.
* **`Tithe/Components/Redesign/SessionLoopControls.swift`** — the same treatment for
  `TitheSlideToCommit` (hint `slideHint`, value = slide fraction, actions default +
  "Commit") and `TitheKnobConfirm` (value = `offsetX / travel`, actions default + "Confirm").
  `TitheSlideToCommit`'s own acceptance line ("a tap does nothing") still holds structurally
  for touch: there is still no tap path to guard.

### Evidence

**Pixel-neutral.** Rebuilt (`Tithe.app/Tithe` `shasum 55042153eb6db791d097ef6fecb4d3239bcc0bc7`),
installed, `simctl terminate` before each launch, status bar overridden, the five nodes that
carry these controls re-captured and diffed against the pre-change `build/shots/`:

```
exitPending      0 differing px   (0.0000%)
setDelete        0 differing px   (0.0000%)
commitReview     0 differing px   (0.0000%)
shieldConfirm    0 differing px   (0.0000%)
habHold          0 differing px   (0.0000%)
```

Zero on all five — which also re-verifies the capture recipe reproduces the existing shot set
exactly, landmark for landmark.

**The pin: `TitheTests/HoldControlAccessibilityTests.swift`, 9 tests.** These host the REAL
controls in a `UIHostingController` inside a window and drive the LIVE `UIAccessibility`
surface — they call `accessibilityActivate()` and invoke the named custom action, then assert
the completion closure fired. Nothing in them reads the Swift source, so a modifier that does
not actually reach UIKit fails.

One thing had to be discovered to make that possible, and it is recorded because it is the
kind of thing that makes an accessibility test pass vacuously: **SwiftUI builds no
accessibility tree at all until an assistive technology is attached.** Measured directly — a
freshly hosted `TitheHoldButton`'s `_UIHostingView` reported `accessibilityElements == []`
and `accessibilityElementCount() == 0`, and posting `.screenChanged` / `.layoutChanged` did
not change it. The harness attaches `_AXSSetAutomationEnabled` (resolved by `dlsym` from
`/usr/lib/libAccessibility.dylib`, TEST TARGET ONLY, never linked into the app); after that
the same view reports one `AccessibilityNode` with the label, hint, traits and custom
actions. `setUpWithError` asserts the switch resolved, so a future OS that drops the symbol
turns these pins RED rather than green-and-empty.

**Mutants — 8 killed in three batches, 1 recorded as surviving.** Every file restored and
`shasum`-verified against its pre-mutant value
(`TitheHoldButton.swift` `2aec95821f2791094de3c23d18ed146d401ad70a`,
`SessionLoopControls.swift` `299af8fa435306ac26f0b820378c1d7f4d7c1f5a`).

| batch | mutant | verdict |
|---|---|---|
| A | remove `TitheHoldButton`'s default `.accessibilityAction` | KILLED — `testHoldButtonIsOperableByAssistiveActivation` |
| A | remove `TitheSlideToCommit`'s default `.accessibilityAction` | KILLED — `testSlideToCommitIsOperableByAssistiveActivation` |
| A | remove `TitheKnobConfirm`'s default `.accessibilityAction` | KILLED — `testKnobConfirmIsOperableByAssistiveActivation` |
| A | `progressValue` floor `> progressFloor` → `>= 0` | KILLED — `testProgressValueIsAbsentAtRestAndReportsPercentOnceEngaged` |
| B (alone) | `HoldState.confirmWithoutHold()` → `return false` | KILLED — `testHoldStateAssistiveConfirmFiresExactlyOnceAndLeavesTheMachineIdle` |
| C | remove `TitheHoldButton`'s named `.accessibilityAction` | KILLED — `testHoldButtonCarriesANamedConfirmActionThatFires` |
| C | remove `TitheSlideToCommit`'s named `.accessibilityAction` | KILLED — `testSlideToCommitCarriesANamedCommitActionAndItsOwnHint` |
| C | em dash into `TitheConfirmAccessibility.holdHint` | KILLED — `testAssistiveVocabularyCarriesNoBannedWordOrBannedPunctuation` |
| C | remove `TitheHoldButton`'s `.accessibilityAddTraits(.isButton)` | **SURVIVED** |

Batch B was run **alone** deliberately: `confirmWithoutHold() → false` also blinds batch A's
first detector, so batching them would have masked a result (the Phase 9a batch-E lesson).
Read by WHICH pin failed, not how many.

**The surviving mutant is a real result, not a miss.** SwiftUI's `.accessibilityAction`
confers the button trait itself, so after this fix the explicit
`.accessibilityAddTraits(.isButton)` is belt-and-braces and its removal is a no-op —
`testHoldButtonAnnouncesButtonTraitAndHint` stayed green with the modifier deleted. The
assertion still holds a real invariant (the element announces as a button, which is what a
member hears); it is simply held by the ACTION, whose own mutant is batch A's first row. The
explicit modifier is kept so the intent does not rest on an implicit SwiftUI behaviour. Same
class as Phase 10's `borderWidth > 0` guard, and recorded in the test file's own header.

**Suite:** `xcresulttool test-results summary` → `Passed`, **1738 total · 1734 passed ·
4 skipped · 0 failed** (1729 + the 9 pins added here). Signed simulator build, never
`CODE_SIGNING_ALLOWED=NO`.
