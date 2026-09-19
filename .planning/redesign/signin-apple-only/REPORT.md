# FD-124(a) -- the sign-in panel draws only what works

**Plan:** `.planning/plans/2026-09-19-signin-apple-only.md`. **Founder ruling, verbatim:**
"FD-124 a yes". **Branch:** `fix/signin-apple-only`, worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/agent-accea90b9394a9010`. **Commits:** `aa9e7ac`
(fix), this doc's commit (docs close-out).

## Base measurement

Full suite run at `HEAD` `2f03eff` (before any edit in this task), simulator iPhone 17 Pro
`E8ABAB3C-B453-4E75-99E2-B8084043B39E`, DerivedData `tithe-proposals`:

```
Executed 2558 tests, with 4 tests skipped and 0 failures (0 unexpected) in 40.135s
```

**Discrepancy, stated rather than smoothed over:** the plan's brief expected 2559 at `2f03eff`
(2550 measured + 8 witness pins + 1 text-ceiling pin, *asserted-by-others*, not itself a measured
run). My own full run at the same commit measured **2558**, *verified-in-code* -- one test short
of the plan's figure. Not re-investigated further (out of this task's scope; flagged here so it
isn't silently absorbed into the after-number).

## RED

Added `test_theSignInPanelDrawsNoControlThatDoesNothing` to
`TitheTests/OnboardingFinalScreensPinTests.swift` against the UNMODIFIED
`SignInScreen.swift`. Ran `OnboardingFinalScreensPinTests` alone:

```
OnboardingFinalScreensPinTests.swift:97: error: ... XCTAssertFalse failed - a button with an
  empty action is a control that does nothing
OnboardingFinalScreensPinTests.swift:100: error: ... XCTAssertFalse failed - TextField( belongs
  to the removed email form
OnboardingFinalScreensPinTests.swift:100: error: ... XCTAssertFalse failed - SecureField( belongs
  to the removed email form
OnboardingFinalScreensPinTests.swift:100: error: ... XCTAssertFalse failed - Copy.orEmail belongs
  to the removed email form
OnboardingFinalScreensPinTests.swift:100: error: ... XCTAssertFalse failed - Copy.emailPlaceholder
  belongs to the removed email form
OnboardingFinalScreensPinTests.swift:100: error: ... XCTAssertFalse failed -
  Copy.passwordPlaceholder belongs to the removed email form
OnboardingFinalScreensPinTests.swift:100: error: ... XCTAssertFalse failed -
  Copy.createAccountCTA belongs to the removed email form
OnboardingFinalScreensPinTests.swift:100: error: ... XCTAssertFalse failed - Copy.signInCTA
  belongs to the removed email form
Executed 15 tests, with 8 failures (0 unexpected)
```

All 8 assertions in the new pin failed, as expected; the other 14 tests in the file passed
(`testSignInPanelCopyIsByteVerbatim` was narrowed in the same edit, before the red run, to stop
asserting the strings this task withdraws -- see "Collateral test updates" below).

## Implementation

`Tithe/Screens/Redesign/SignInScreen.swift`: deleted `emailField`, `passwordField`,
`primaryPanelCTA`, the "Or use your email" divider `Text`, `placeholderText(_:)`,
`fieldBorder(isFocused:)`, `@State private var email/password/revealPassword/focusedField`,
`private enum Field`, and the `Copy`/`Metrics` constants only they read (`Copy.orEmail`,
`.emailPlaceholder`, `.passwordPlaceholder`, `.createAccountCTA`, `.signInCTA`;
`Metrics.dividerOpacity`, `.fieldHeight`, `.fieldFillOpacity`, `.fieldBorderOpacity`,
`.placeholderOpacity`, `.revealIconOpacity`, `.revealTapTargetInset`). `backTextButton`'s action
dropped `focusedField = nil`. `panelBlock` now composes kicker -> `appleButton` -> `backTextButton`
only. Added a dated FD-124(a) header note and marked the now-moot DIVERGENCE (skye/rouge CTA
color) and A8/D9 (cosmetic-stub) notes as superseded by it, kept for iteration history.

### Zero-readers grep, every deleted symbol (`grep -rn -- "<symbol>" Tithe/`)

| symbol | live hits outside this file's own history comment |
|---|---|
| `emailField` | 0 |
| `passwordField` | 0 |
| `primaryPanelCTA` | 0 |
| `placeholderText` | 0 |
| `fieldBorder(` | 0 |
| `Copy.orEmail` | 0 |
| `Copy.emailPlaceholder` | 0 |
| `Copy.passwordPlaceholder` | 0 |
| `Copy.createAccountCTA` | 0 |
| `Copy.signInCTA` | 0 |
| `focusedField` | 0 |
| `revealPassword` | 0 |
| `Metrics.dividerOpacity` | 0 |
| `Metrics.fieldHeight` | 0 |
| `Metrics.fieldFillOpacity` | 0 |
| `Metrics.fieldBorderOpacity` | 0 |
| `Metrics.placeholderOpacity` | 0 |
| `Metrics.revealIconOpacity` | 0 |
| `Metrics.revealTapTargetInset` | 0 |

(The only remaining textual occurrences of `emailField`/`passwordField`/`primaryPanelCTA` are the
symbol names spelled out inside the new FD-124(a) header prose, for the reader -- not code.)

## Collateral test updates (tests that expected the removed controls)

- **`OnboardingFinalScreensPinTests.testSignInPanelCopyIsByteVerbatim`** -- narrowed to drop its
  assertions on `orEmail`/`createAccountCTA`/`signInCTA` (withdrawn strings); still asserts
  `createWithApple`/`continueWithApple`/`back`.
- **`OnboardingFinalScreensPinTests.testSignInPanelPrimaryCTAIsStillANoOp`** -- removed. It pinned
  `primaryPanelCTA` as a no-op stub under the A8/D9 boundary; FD-124(a) supersedes that boundary
  for this exact control (a button that does nothing is now the defect the pin holds, via
  `test_theSignInPanelDrawsNoControlThatDoesNothing`), and `primaryPanelCTA` itself is deleted.
- **`RedesignDesignLinterTests` Rule 6 (`testTheOnlySub44InteractiveControlCarriesAnExpandedHitRegion`
  + its `SignInTapTargetProbe` helper)** -- removed. This rule had exactly one subject in the whole
  swept corpus: the password reveal's 40x40 box with its M-12 expanded hit region
  (`Metrics.revealTapTargetInset`). That control is deleted with `passwordField`, so the rule has
  no remaining subject. No other sub-44 interactive control was found in the swept directories
  when this was checked.

No other test in the suite references a symbol this task removed (confirmed by the zero-readers
grep above, which covers `TitheTests/` as well as `Tithe/`).

## GREEN

Targeted run (`OnboardingFinalScreensPinTests`, `RedesignDesignLinterTests`,
`RedesignCorpusAccessibilityTests`, `OutlinePillBorderAlphaPinTests`), implementation in place:

```
Executed 49 tests, with 0 failures (0 unexpected) in 3.175s
```

### Named mutants, explicitly re-verified against the post-implementation file, then reverted byte-identical

- **`signin-dead-cta`** -- added a throwaway `Button(action: {}) { EmptyView() }` back into the
  file. `test_theSignInPanelDrawsNoControlThatDoesNothing` failed on exactly the first assertion
  (`OnboardingFinalScreensPinTests.swift:97`, "a button with an empty action is a control that
  does nothing"). 1 test, 1 failure.
- **`signin-email-field`** -- added a throwaway `TextField("", text: .constant(""))` back in.
  Failed on exactly the second assertion (`OnboardingFinalScreensPinTests.swift:100`, "TextField(
  belongs to the removed email form"). 1 test, 1 failure.
- Reverted to the implementation commit's exact text (`diff` against the pre-mutant copy showed
  only the probe's own 4 lines; file restored from that copy, confirmed clean).

### Debug and Release builds, simulator iPhone 17 Pro (`E8ABAB3C`)

- `xcodebuild build -scheme Tithe -configuration Debug` -- **BUILD SUCCEEDED**
- `xcodebuild build -scheme Tithe -configuration Release` -- **BUILD SUCCEEDED**

### Full suite, once, implementation in place

```
Executed 2557 tests, with 4 tests skipped and 0 failures (0 unexpected) in 40.201s
```

**Arithmetic against the measured base (2558):** -1 (`testSignInPanelPrimaryCTAIsStillANoOp`,
removed) -1 (`testTheOnlySub44InteractiveControlCarriesAnExpandedHitRegion`, removed) +1
(`test_theSignInPanelDrawsNoControlThatDoesNothing`, added) = **-1 net**, so 2558 - 1 = **2557**.
Matches the measured after-total exactly. (This is a net -1, not the +1 a plan written against
only the new pin would expect -- the difference is the two collateral pins this task also had to
retire; see "Collateral test updates" above.)

## Captures

All captures: simulator iPhone 17 Pro (`E8ABAB3C-B453-4E75-99E2-B8084043B39E`), Debug, text size
100% (default), fixture route (`-titheScreen signIn`), status bar overridden to 9:41/full
signal/charging 100%, cleared after. Debug build only -- Release was compiled but not installed
for captures (no fixture router in Release; not needed for this defect, which is UI structure, not
Release-only config).

- `.planning/redesign/signin-apple-only/signin-create-before.png` -- BEFORE, "Create an account"
  panel state, unmodified code.
- `.planning/redesign/signin-apple-only/signin-form-before.png` -- BEFORE, "Sign in" panel state
  (fresh launch, tapped "Sign in" from threshold), unmodified code.
- `.planning/redesign/signin-apple-only/signin-create-after.png` -- AFTER, "Create an account"
  panel state, implementation in place.
- `.planning/redesign/signin-apple-only/signin-form-after.png` -- AFTER, "Sign in" panel state,
  implementation in place.
- `.planning/redesign/signin-apple-only/signin-threshold-before.png` /
  `signin-threshold-after.png` -- added beyond the plan's named two, to support the required
  threshold `cmp`; the threshold view's own code is untouched by this task.

**Looked at all four (plus the two threshold captures) with the Read tool.**

**Before:** both `-create` and `-form` states draw the full email/password panel -- kicker, Apple
button, "Or use your email" divider, Email field, Password field (with reveal icon), a filled
skye "Create account"/"Sign in" CTA, Back. The panel's top edge visibly crosses through the middle
of the TITHE wordmark on the photo above it in both states.

**After:** both states draw only the kicker, the Apple button (`Create with Apple` /
`Continue with Apple`), and Back. The panel is markedly shorter (bottom-anchored, so it lost the
five rows' worth of height rather than leaving a gap), and **the TITHE wordmark is now fully
visible, no longer crossed by the panel's top edge**, in both states. No other visual change: same
photo, scrim, grain, lift gradient, kicker copy/position, Apple button styling, and Back position
as before.

**Threshold `cmp` result:**

```
cmp signin-threshold-before.png signin-threshold-after.png
```
-> **no output, exit 0 -- byte-identical.** The threshold view's own code was not touched by this
task, and the screenshot confirms it renders unchanged.

## Registers (Step 7)

`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`, edited with Python's `csv`
module, `lineterminator='\n'`:

```
git diff --stat .planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv
 1 file changed, 6 insertions(+), 6 deletions(-)
```

6 rows moved to `status = withdrawn 2026-09-19 (FD-124(a))` (the house convention already used
elsewhere in this register, e.g. `withdrawn 2026-09-19 (FD-121(a))`), each with a notes-column
addendum quoting `"FD-124 a yes"` verbatim -- row content verified before editing, not by the
plan's cited line numbers (which matched exactly, but were re-verified by string match per the
plan's own instruction):

- `Or use your email` (`Copy.orEmail`)
- `Email` (`Copy.emailPlaceholder`)
- `Password` (`Copy.passwordPlaceholder`)
- `Create account` (`Copy.createAccountCTA`)
- `Sign in` (`Copy.signInCTA`, the CTA -- disambiguated from the kicker row by its `Copy` constant
  column, not by string alone, since both rows read "Sign in")
- **`Show password`** (the VoiceOver label on the deleted password-reveal button) -- **one row
  beyond the plan's literal list of five.** Added because the control it labels (`passwordField`'s
  reveal button) is deleted in this same task; leaving that row `final` would have the register
  assert a VoiceOver string that no longer ships. Flagged here as a scope addition, not a silent
  one.

Row 726 (`Sign in` kicker, `SignInScreen.Copy.signIn`) re-verified by content: still `final`,
untouched -- the kicker text is unaffected by this task.

**Not touched, flagged rather than fixed:** the register rows for `Back`, the about-screen
headline and the about-screen body (`SignInScreen.Copy.back`/`.aboutHeadline`/`.aboutBody`) cite
`SignInScreen.swift:445`/`:446`/`:447`. After this task's deletions those constants now sit at
`:360`/`:361`/`:362` (an 85-line shift: +12 lines of new header comment, -97 lines of deleted
panel code). The strings, constant names and `final` status are still correct; only the line
number is stale. Left as-is -- outside this task's explicit register scope (five rows +
kicker-verification) and updating it would have grown the register diff beyond "a handful of
changed lines." Recommend a follow-up register line-number sweep.

`.planning/redesign/copy-divergence-from-prototype.md` -- a new section 1a block (6 rows, the same
six strings, cross-referenced to FD-124(a) and commit `aa9e7ac`) plus a dated paragraph explaining
these six are a blocking-defect fix, not a copy judgement, and that `SignInScreen.swift`'s own
header note carries the full trace.

`FOUNDER-OPEN-DECISIONS.md` -- FD-124 item (a) prefixed `CLOSED 2026-09-19, commits aa9e7ac (fix) +
this close-out (docs), founder verbatim "FD-124 a yes"`, original defect text kept (marked `Was:`
per the register's own convention), items (b)-(h) untouched.

## Out of scope, not touched

Per the plan's Global Constraints: `AuthService`, money-path files, `SessionService.swift`,
`Schema*.swift` untouched. `Tithe/Components/Redesign/TitheHoldButton.swift` carries a dated
header comment (H-1, 2026-09-07) that cites `SignInScreen.swift:346` for the "Show password"
VoiceOver label as evidence in a historical audit of the `.dc.html` corpus's accessibility
strings; that line number and the control it describes are now gone. Flagged, not fixed -- it is
historical record of a 2026-09-07 finding, not a current-tense claim about the screen, and the
file is outside this task's explicit scope (only `SignInScreen.swift`, its tests, the copy
register, the divergence doc and `FOUNDER-OPEN-DECISIONS.md`).
