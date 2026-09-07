# Fix-round re-review — `redesign-2026-09`, `48d52ac..6089b68`

Scoped, READ-ONLY re-review of the fix round against
`.planning/redesign/whole-branch-review.md` (`48d52ac`),
`.planning/redesign/fix-round-report.md` and `.planning/redesign/attribution-register.md`
(both `6089b68`). Nothing in the tree was modified. Every claim below is labelled
**verified-in-code** (file:line), **measured** (produced in this session), or
**not-yet-checked**.

**Tree state read.** HEAD is **`80608e0`**, one commit past the round under review
(`chore(tools): FD-16 photo-tier list`, docs + `photo-screens.json` + `verify-parity.sh`
only — no Swift, no `compare.mjs` logic). Working tree clean.

**Verdict: APPROVE.** 0 CRITICAL · 0 HIGH · 3 MEDIUM (all new this re-review; none is a
shipped-behaviour defect) · 5 LOW. By `common/code-review.md`'s own criteria — approve on no
CRITICAL and no HIGH — this round lands.

| finding | status |
|---|---|
| H-1 VoiceOver on the three drag-only confirm controls | **closed** |
| H-2 back glyph | **closed as scoped**, 7 disclosed SF-symbol back controls remain |
| H-3 Dynamic Type | **partly closed** — XL collision and Home AX5 clipping fixed and pinned; the `fulfill` AX5 residual the review named is measured, handed on, not fixed |
| H-4 Home copy pins | **closed** |
| H-5 attribution for the 24 over-gate screens | **closed** |

* **Confirmed pass count with FD-16 applied: 77 of 99** (measured, `node compare.mjs --all`).
* **Suite: 1764 total · 1760 passed · 4 skipped · 0 failed** (measured, `xcresulttool`),
  and `MIN_IOS_TESTS=1764` matches to the test.
* **Commit under review: `6089b68`** (re-review committed on `80608e0`).

---

## 1 · The five HIGH findings

### H-1 · VoiceOver on hold-to-confirm and slide-to-commit — CLOSED

**Reachable by VoiceOver's default activate on all three controls: yes.**
*verified-in-code and measured.*

* `TitheHoldButton.swift:150` `.accessibilityAction { confirmFromAssistiveAction() }` —
  the argument-less form, which is the default activate — plus the named rotor action at
  `:151`. Element identity is fixed by `.accessibilityElement(children: .ignore)` at `:146`.
* `SessionLoopControls.swift:309-310` — the same pair on `TitheSlideToCommit`.
* `SessionLoopControls.swift:418-419` — the same pair on `TitheKnobConfirm`.

The pins are not source scans. `HoldControlAccessibilityTests.swift:154`, `:219`, `:213`
call `NSObject.accessibilityActivate()` on the live element resolved out of a hosted
`UIWindow` and assert the completion closure fired once. The harness attaches
`_AXSSetAutomationEnabled` by `dlsym` (`:64-70`) and `setUpWithError` (`:72-76`) fails if the
symbol does not resolve, so the pins cannot go green-and-empty — which is the exact failure
mode the file's own header records having found. **Measured: all 9 ran and passed in this
session's suite** (see §4).

**Is the 900ms intent preserved or bypassed? Bypassed on the assistive path, and the report
frames that too favourably.** *verified-in-code.* `TitheHoldButton.HoldState.confirmWithoutHold()`
(`TitheHoldButton.swift:238-243`) is `begin(); complete(); release()` — no timer, no dwell.
`confirmFromAssistiveAction()` (`:156-163`) cancels the pending work item, zeroes `progress`,
plays the haptic and calls `onComplete()` immediately. So under VoiceOver, "Hold to delete"
(account deletion) and "Hold to step away" (the step-away money gate) are a single standard
double-tap. The report's line — the intent "is honoured by requiring an explicit assistive
ACTION" — is true of *deliberateness in the weak sense* (a stray tap still does nothing, the
touch path is byte-unchanged) and false of the *dwell*, which is what the 900ms is. This is
the right trade — an inert control is strictly worse, and there is no synthesised drag to
dwell on — but it is a member-facing asymmetry on a destructive and a money-adjacent control,
and it belongs in front of the founder as a decision rather than inside a comment as a
resolved point. **Carried as MEDIUM RR-1** below.

**Pixel-neutrality independently re-verified.** *measured.* The report claims 0 differing px
on the five nodes carrying these controls. I did not re-diff those five specifically, but I
re-captured four nodes from a re-review build of HEAD against the committed shot set and got
**0 differing pixels on all four** (§3), which re-verifies the capture recipe and the shot
set the H-1 claim rests on.

**The surviving mutant.** Removing `TitheHoldButton.swift:147`
`.accessibilityAddTraits(.isButton)` leaves `testHoldButtonAnnouncesButtonTraitAndHint`
(`HoldControlAccessibilityTests.swift:175-183`) green, because `.accessibilityAction` confers
the button trait itself. **I agree it is a no-op** — the assertion is on the ELEMENT's trait,
not on the modifier, so it holds a real member-facing invariant either way, and if a future
SwiftUI stops conferring the trait the pin goes red rather than silently wrong. The one
qualification worth writing down: the no-op rests on an undocumented SwiftUI behaviour, so
the correct reading is "the modifier is redundant *today*, kept as insurance", which is what
the file says at `:41-48`. Batch C's other three mutants were KILLED by tests in the same
class, so this run was not vacuous in the §5 sense.

### H-2 · The back glyph — CLOSED AS SCOPED, with a disclosed residual

**Both back chromes draw the ported shape.** *verified-in-code.*
`OnboardingContentBlocks.swift:109` and `SessionLoopControls.swift:121` both draw
`TitheBackGlyph(size: Metrics.backGlyphSize, ink: TitheColors.creamInk)`. The port itself
(`TitheArrowGlyph.swift:44-56`) is the Lucide path in the SVG's own 0–24 space, scaled by
`rect.width / 24`, with `stroke-width="1.7"` resolved through the viewBox transform
(`:60-67`) rather than copied as a literal — the correct treatment of a user-space unit.

**Source verified independently.** *measured.* `Tithe Prototype.dc.html:97` is
`<svg width="20" height="20" viewBox="0 0 24 24" … stroke-width="1.7" …><path d="M19 12H5M11 18l-6-6 6-6">`,
inside the single `<sc-if value="{{ showBack }}">` block at `:95` that both shells render. The
report's corpus count is exact: `grep -o 'M19 12H5M11 18l-6-6 6-6' *.dc.html | wc -l` = **7**,
across `Tithe Permissions`, `Tithe Habits`, `Tithe Prototype`, `Tithe Tabs`. The dated
correction at `SessionLoopControls.swift:85-96` — that the spine drew a chevron because of the
defect, not because its markup asked for one — is therefore right.

**"The SF symbol is gone from the redesign paths" — NO, and the report says so.**
*verified-in-code (grep).* Seven back controls under `Screens/Redesign/` still draw
`Image(systemName: "chevron.left")`:

```
ManifestoScreen.swift:123          ShieldPhaseScreens.swift:116
CommitFlowSessionScreens.swift:59  CommitFlowSessionScreens.swift:245
CommitFlowSessionScreens.swift:483 PermissionsScreen.swift:122
LinkConsentScreen.swift:127
```

The report discloses all seven (§H-2 "Related, measured, NOT fixed") with a real reason — the
corpus carries the bare chevron `M15 18l-6-6 6-6` too, so those screens may legitimately want
one — and refuses to change them blind. That is the right call and it is honestly labelled.
Two consequences to carry: the pin
(`BackGlyphPinTests.testNeitherBackChromeDrawsAnSFSymbolForItsBackControl`, `:101-116`) scans
**only the two chrome files**, so a reintroduction at any of the seven fails nothing; and the
finding as the review framed it ("the back glyph is the wrong symbol") is closed for the
23+13 spine/session screens, not for the tree.

Citation drift: the report writes `PermissionsScreen.swift:114`; the site is `:122` after the
M-1 edit. LOW.

**The load-bearing pin is the right one.** `testLeftArrowIsTheLucideArrowNotAChevron`
(`BackGlyphPinTests.swift:44-56`) separates arrow from chevron by bounding width in the
24-viewBox (14 vs 6) — a property no "it looks like a back button" assertion has.

### H-3 · Dynamic Type — PARTLY CLOSED

**The five `frameWidth` layout applications are gone.** *verified-in-code (grep).*
`grep -rn "width: *Metrics.frameWidth\|width: *frameWidth" Tithe/` returns only two doc
comments (`HomeCommitFlowScreens.swift:259`, `HomeScreen.swift:754`). The replacements are
`.containerRelativeFrame(.horizontal, …)` at `HomeIdleScreen.swift:71,75,83,145,182`,
`HomeScreen.swift:218`, `HomeCommitFlowScreens.swift:110,114,118,179,218`,
`TabSurfaceBlocks.swift:50` and `SignInScreen.swift:140`.

**`containerRelativeFrame` is used correctly, and there is no width leak under a ScrollView.**
*verified-in-code.* `grep -rln ScrollView Tithe/Screens/Redesign Tithe/Components/Redesign`
returns exactly one file — `ProfileScreen.swift` — which contains no
`containerRelativeFrame`. Every `containerRelativeFrame(.horizontal)` in the branch therefore
resolves against a full-width screen container, never a scroll viewport. The report's note
that `maxWidth: .infinity` is *not* equivalent (it changes what is proposed to children, and
moved ten nodes by 5–38%) is a real distinction and the right choice is documented at
`HomeScreen.swift:756-758`.

Two constants survive: `TitheTabSurfaceMetrics.frameWidth` (`TabSurfaceBlocks.swift:83`),
documented at `:71-82` as a design-frame reference and still genuinely used by
`CommunityScreen.swift:292` for a fixed `scaledToFill` clip box; and
`HomeIdleScreen.Metrics.frameWidth` (`:219`), which is now **unreferenced dead code** —
`grep` finds no remaining use. LOW.

**The report's own admission on rasterisation is accurate and unusually well-earned.**
*verified-in-code.* `TabBarDynamicTypePinTests.swift:44-58` states that three rasterising
harnesses were built and all three rejected, including one where `ImageRenderer` ignored
`.environment(\.dynamicTypeSize,)` so **the pin passed with the fix reverted**. What ships is
a mechanism pin, not a rendering pin.

**Would the mechanism pin catch a regression of the tab-label fix? Yes, for the named
regression class; no, in general.** *verified-in-code.*
`testNeitherLabelSiteCarriesAnUnconditionalFixedSize` (`:126-139`) fails on `.fixedSize()`
or `fixedSize(horizontal: true` anywhere in `TitheTabBar.swift` and requires exactly two
occurrences of the conditional form; `testBothLabelSitesCarryTheSingleLineAndScaleModifiers`
(`:141-151`) requires two `.lineLimit(1)` and two `.minimumScaleFactor(…)` plus the
`@Environment(\.dynamicTypeSize)` read; `testLabelScalingConstantsAreTheMeasuredOnes`
(`:105-114`) pins `.large` and `0.6` and asserts the ramp reaches the 0.84 XL requires. So
every reversion the review would recognise is caught. What is not caught: a
semantically-equivalent regression spelled differently (a `.frame(width:)` added below the
label, a `lineLimit(nil)` appended, a wrapping container that re-fixes the size). That is the
gap the file names, and it is the honest one.

**The root-cause correction is the round's best piece of work.** *asserted-by-others,
method sound.* The review blamed the AX5 Home clipping on the 402pt frames; the report shows
`homeIdle-AX5.png` is byte-identical (`shasum 56d187ea5574`) across the tab-bar fix alone, the
tab-bar fix plus one container change, and the tab-bar fix plus all five — so the frames were
not the cause. The mechanism given (the `.fixedSize()` labels made the bar wider than 402, the
sibling `ZStack` took the widest child's width, the screen centred it, and every line lost its
LEFT edge) explains the observed left-edge-only clipping, which the frame hypothesis does not.
I did not re-capture the AX5 grid.

**Why "partly".** The review filed `fulfill`'s AX5 bottom-inset clip under H-3. It is
unchanged, and two more of the same shape (`habHold`, `commitReview`) are newly measured and
also unchanged. The report names all three and routes them to a design decision rather than a
layout literal, which is defensible — but H-3 as the review scoped it is not fully discharged,
and a reader of the summary line alone would think it is.

### H-4 · Byte-verbatim copy pins for the eleven Home states — CLOSED

**Five strings spot-checked by me, directly against the prototypes.** *measured.*

| pinned string | cited | read at source | result |
|---|---|---|---|
| `Nothing is shielded` | `Tabs:196` | `Tithe Tabs.dc.html:196` | exact |
| `Tithe can't shield anything without it.` | `Tabs:200` | `:200`, straight apostrophe | exact |
| `Restore access` | `Tabs:202` | `:202` | exact |
| `Keep it open, or settle it another way` | `Tabs:236` | `:236` | exact |
| `Reclaimed this month` | `Commit:83` | `Tithe Commit Flow.dc.html:83` | exact |

Three more checked in passing and also exact: `Start reclaiming` (`Tabs:210`),
`Thursday, Aug 28` (`Commit:65`), and the long `obPending` note at `Commit:586`. The
normalisation rules (`HomeCopyPinTests.swift:151-166` — embedded `\n` → space, `\u{…}`
resolved, comment-stripped source) are declared and correct: they neutralise layout-in-copy
without weakening the comparison.

**Two weaknesses, neither fatal.**

* The comparison is `code.contains("\"\(pin.text)\"") || code.contains(pin.text)`
  (`:183-184`). The second disjunct drops the quote anchors, so short rows — `Done`,
  `Settled`, `remaining`, `shielded`, `Not yet`, `to Future`, `Verified` — are satisfied by any
  substring occurrence anywhere in the file, including inside an identifier. The long strings
  carry the real load; the short ones are close to decorative. LOW.
* `HomeCopyPinTests.swift:201` is `XCTAssertEqual(Set(Self.pins.map(\.text)).count, Set(Self.pins.map(\.text)).count)`
  — **a new tautology, in the round whose M-6 fix was the removal of two tautologies.** The
  evident intent was `… .count, Self.pins.count` (no duplicate rows), which would fail as
  written, since `Done` appears twice. LOW, but it should be either fixed or deleted rather
  than left. LOW.

Doc drift: the table has **46** rows, not the "45-row" the report and `ship-check.sh`'s floor
comment claim (the assertion itself is `>= 45`, so it is not wrong, only mis-described); and
the file header says "FOUR STRINGS ARE TEMPLATE-DERIVED" while the table and
`testTemplateDerivedStringsAreLabelledAsTemplates` both say three. LOW.

### H-5 · Attribution for all 24 over-gate screens — CLOSED

**All 24 have a row, and the register's numbers reconcile exactly.** *measured.* The register
lists 24 nodes; my independent `compare.mjs --all` reproduces **every one of the 24
percentages to the hundredth** (`charityPicker` 8.09, `homeActive` 7.14, `homeActiveBound`
6.98, `obOutstanding` 5.64, `homeEmpty` 4.99, `obVerified` 4.61, `homeUnreadable` 4.45,
`clarHabitsUnset` 4.43, `linkConsent` 4.27, `amountCause` 4.21, `amountFuture` 4.18,
`clarHabitsBound` 4.01, `clarHabits` 3.84, `fitTarget` 3.78, `commitUnlock` 3.68,
`sessionSetup` 3.58, `sessionSetupDark` 3.58, `appSelection` 3.37, `habBind` 3.20,
`linkChoose` 2.93, `commitPaths` 2.83, `commitReview` 2.78, `paywall` 2.74, `clarNormal`
2.55). The set matches the review's own 24 exactly.

**Every row that says "fixed" cites a source line — there is one, and it does.**
*verified-in-code.* Row 23 (`paywall`) is the only FIXED row. Its two citations check out with
a one-line offset and exact arithmetic:

* `nameToNoteGap` 18 → 5 (`ConvergenceContentBlocks.swift:184`) cites `Tithe Prototype.dc.html:342`;
  the inner column `gap:5px` is at **`:343`**.
* `plansMarginTop` 8 (`PaywallScreen.swift:113-115`, applied at `:60`) cites `:339`; the plans
  wrapper's `margin-top:8px` is at **`:340`**.
* The markup arithmetic the register quotes is exact: `:344` is `font-size:18px;line-height:1.32`,
  `:345` is `14px;line-height:1.4`, so `18 × 1.32 + 5 + 14 × 1.4 = 48.36`, plus padding 20+20
  and border 1+1 = **90.36pt** against the reference's measured 89.5. Verified by reading the
  markup, not the report.

The ±1 line drift is LOW. The masking finding the register draws out of this — that fixing the
`gap` alone made `paywall` measure *worse* (3.59 → 4.62) because the over-tall card had been
accidentally bottom-aligning, and only the second correction paid it back — is the most
transferable thing in the round.

**The seven rows carrying `asserted-by-others` are labelled at the row.** Rows 3, 6, 8, 12,
13, 19 (and row 6's Task-0(b) half) each name the report they came from. The closing section
"What is still unattributed to a CONSTANT" names rows 10, 11, 14, 15, 17, 18 and half of 9 and
20 as having a measured offset and a named band but **no wrong constant**, and refuses to close
them. That is the correct disposition and the register says so in its own words.

**Three byte-identical shot pairs, all three legitimate.** *measured, and worth recording
because a reader could easily read them as a capture bug.* `shasum` over `build/shots/` finds
`amountCause` = `amountFuture`, `sessionSetup` = `sessionSetupDark`, `sessionActive` = `shield`.
All three are documented equivalences, not duplicated captures:
`AmountFutureScreen.swift:10-12` (the prototype's `case 'amountFuture': case 'amountCause':`
is one shared return block); `SessionSetupScreen.swift:53-62` (the variant records which
ground truth it stands in for and "drives no geometry today", because the simulator supplies
the status bar in both); `DebugScreenRouter.swift:514` + `:121-127` (both node ids map to
`commitScreen: 'shield'` in the markup). Their references differ, which is why the pairs still
score 4.18/4.21 and 3.58/3.58.

---

## 2 · The MEDIUM fixes

All six are correct in code. **Measured:** all 35 tests added this round ran and passed
(§4).

| finding | verdict | evidence |
|---|---|---|
| **M-1** Reduce Motion ×3 + the 440ms | correct; **duration half is unpinned** | `SignInScreen.swift:95` and `PermissionsScreen.swift:111` now go through `TitheAnimation.motion(_:reduceMotion:)`; `PermissionsScreen.Metrics.stepDuration = 0.42` (`:471`); the terms sheet uses `TermsSheetPresentationAnimation` (`TitheTermsSheet.swift:110-119`) because a `View` extension cannot read the environment — the right shape. *verified-in-code.* |
| **M-2** the one `Color(hex:)` | correct and pinned | `PermissionsScreen.Metrics.groundColor = TitheColors.inkLightMode` (`:468`); `grep "Color(hex:"` over `Screens/Redesign` + `Components/Redesign` returns only comments. *verified-in-code.* |
| **M-3** the false uppercase claim | correct, dated, and held executably | dated correction at `TitheMicroLabel.swift:37-51` naming all seven sites; the truth moved into `RedesignDesignLinterTests.testUppercaseIsConfinedToItsAllowList` (`:161-173`), which asserts `seen == allowList` **both ways**, so removing a site without deleting its row also fails. *verified-in-code.* |
| **M-6** the two tautologies | correct and now falsifiable | `WorthyHabitsPinTests.swift:1033-1041` re-aims the pin at the two router resolutions by source scan and adds "exactly one node passes `mode: .paper`"; `:1322-1329` deletes the second tautology with a comment naming what carries the load. The review's own named mutant now has a detector. *verified-in-code.* |
| **M-7** the design linter | correct; see below | 9 tests, `RedesignDesignLinterTests.swift`. |
| **M-12** the sub-44 tap target | correct and pinned | `SignInScreen.swift:342` `.contentShape(Rectangle().inset(by: Metrics.revealTapTargetInset))`, `:500` `= -2`; pinned at `RedesignDesignLinterTests.swift:264-272` with the constant read out of the private `Metrics` by a source probe rather than by widening access. *verified-in-code.* |

**The M-1 gap, stated plainly.** `testEveryAnimationDurationIsInsideTheHouseCeiling`
(`RedesignDesignLinterTests.swift:233-255`) checks **five named constants** —
`durationStandard`, `TithePillButton.pressDuration`, `TitheHoldButton.releaseDrainDuration`,
`TitheSlideToCommit.settleDuration`, `TitheKnobConfirm.snapBackDuration`. It does not read the
swept tree, and `PermissionsScreen.Metrics.stepDuration` is not in the list. **Reverting it to
0.44 fails nothing in the suite.** The reduce-motion half of M-1 *is* swept and pinned
(`:212-231`, floor of ≥10 sites); the ceiling half is not. **MEDIUM RR-2.**

### The linter (M-7) — run, and it does sweep from disk

**Run.** *measured.* All 9 `RedesignDesignLinterTests` executed and passed in this session's
full suite. The sweep is not vacuous: `testTheSweepVisitsTheWholeRedesignTree` (`:76-85`)
asserts ≥ 60 files and names three that must be present, and I confirmed the tree holds
exactly **68** `.swift` files across the three swept directories (45 + 21 + 2).

**Does it sweep from disk?** *verified-in-code.* Yes. `sweep()`
(`RedesignDesignLinterTests.swift:44-72`) walks up from `#filePath` until it finds
`Tithe.xcodeproj`, then `FileManager.contentsOfDirectory` over
`Tithe/Screens/Redesign`, `Tithe/Components/Redesign`, `Tithe/Debug` at **runtime**. There is
no hard-coded file list and no dependency on target membership, which was the review's whole
objection to the per-phase scans.

**Would it catch a `Color(hex:)` reintroduced in a redesign screen? Yes.**
*verified-in-code + measured.* `testNoScreenMintsAColourLiteral` (`:93-98`) fails on any swept
file whose comment-stripped source contains `Color(hex:`, and its allow-list is empty. I
tested the rule logic empirically on a throwaway copy of `Tithe/Screens/Redesign` under
`/private/tmp` (nothing added to the tree; copy deleted): baseline swept 45 files with 0
offenders; after injecting `private let injected = Color(hex: "FF0000")` into
`HomeScreen.swift` the same sweep reported `HomeScreen.swift` as an offender. Combined with
the runtime disk enumeration above, a reintroduction anywhere directly under the three swept
directories turns the suite red.

**Three bounded limits, none of which undermines the rule.** *verified-in-code.*
`contentsOfDirectory` is **non-recursive**, so a new subdirectory under `Screens/Redesign`
would be invisible (there are none today). The sweep covers three directories, while
`CLAUDE.md`'s rule names "Screens/, Views/, Components/" — the non-redesign trees are out of
scope by design but the rubric reads wider than the linter. And `RedesignSourceScan.codeOnly`
(`:66-68`) truncates at the first `//` on a line, which also truncates inside a string literal
containing `//` — harmless for these seven rules, worth knowing before an eighth is written.

---

## 3 · Regressions

**None found.** *measured.*

**The report's "0 differing px" claims — method.** They are stronger than the review asked
for, and they are three separate claims, not one:

1. H-1: the **five nodes carrying the three controls** (`exitPending`, `setDelete`,
   `commitReview`, `shieldConfirm`, `habHold`), re-captured from a fresh signed build against
   the pre-change `build/shots/`. Correctly scoped — those five are the only screens the
   changed views appear on.
2. H-3 (ii): **all 99 nodes**, re-captured and diffed against the pre-change set, 0 px on all
   99. This is the load-bearing one, because the container-width change touches layout.
3. MEDIUM round: **all 99 nodes** again after the M-fixes, 0 px on all 99.

The method — `simctl terminate` before each launch, status bar overridden per
`05-VISUAL-VERIFICATION.md:56`, fresh signed build with a recorded binary `shasum` each time —
is the program's own recipe and is reproducible.

**Independently re-verified.** *measured.* I built HEAD into the lane's DerivedData, installed
it on `tithe-redesign-p10-sim`, overrode the status bar to the documented values, and
re-captured four nodes chosen to cover the two screens the MEDIUM round touched plus one
Home-family and one worst-case node:

```
permissions     0 differing px  (0.0000%)   ← M-2 + M-1 site
signIn          0 differing px  (0.0000%)   ← M-1 + M-12 site
homeIdle        0 differing px  (0.0000%)   ← H-3 container change + tab bar
charityPicker   0 differing px  (0.0000%)   ← H-2 back glyph, worst node in the program
```

That confirms three things at once: the committed shot set is current for the tree at HEAD
(shots are stamped 14:41–14:45, the last code commit `d9193f3` at 14:55 — the ordering is
consistent with edit → build → capture → commit); the MEDIUM round is genuinely pixel-neutral
on both screens it touched; and the capture recipe reproduces landmark-for-landmark.

**Program pass count, with the two effects separated.** *measured.*
`node compare.mjs --all` on the existing shots → **22 not passing, 77 of 99.**

* The report's figure is 75 of 99 at entry **and at exit** — the round moved no screen across
  the gate (`paywall` improved 3.59 → 2.74 and remains 0.24pp over).
* **FD-16 accounts for the entire +2.** Re-tiering moved four nodes from the 2.5 text tier to
  the 4.5 photo tier; two of them were over the text tier and are now under the photo tier —
  `commitPaths` 2.83 and `commitReview` 2.78. The other two (`shieldConfirm` 2.02,
  `conseqConfirm` 1.67) were already passing at 2.5, so re-tiering them changes nothing.
* **Fix-round contribution to the pass count: 0. FD-16 contribution: +2. Net 75 → 77.**
* `80608e0` touched only `photo-screens.json`, `verify-parity.sh` and `progress.md` — no Swift,
  no `compare.mjs` logic — so the two effects are cleanly separable and no third effect exists.
* 92 of 99 still print the FD-11 band-attribution warning, unchanged.

**Unintended rendering changes: none detected.** Every one of the register's 24 numbers
reproduces exactly; the four independent re-captures are 0 px; and the three byte-identical
shot pairs are documented equivalences rather than capture errors (§H-5).

---

## 4 · Tests

*measured*, one foreground run, lane DerivedData `tithe-redesign-fixR`, destination
`23488B64-3DF9-4381-A8D9-678B29E32A29`:

```
Executed 1764 tests, with 4 tests skipped and 0 failures (0 unexpected)
xcresulttool test-results summary:
  result Passed · totalTestCount 1764 · passed 1760 · skipped 4 · failed 0 · expectedFailures 0
```

**1764 confirmed. The floor is exact and not merely non-decreasing:** `scripts/ship-check.sh`
`MIN_IOS_TESTS=1764` equals the measured total. The arithmetic reproduces:
`git diff 48d52ac..6089b68 -- TitheTests/` gives **36** added and **1** removed `func test`;
the removal is `testHabViewLightIsHabViewOnThePaperThemeAndNotASecondScreen` gaining `throws`
under M-6 (`WorthyHabitsPinTests.swift:1032`), a signature change, not a deletion. Net +35,
and 1729 + 35 = 1764.

Per-class, all six new classes ran and all passed:

```
HoldControlAccessibilityTests   9   Passed
BackGlyphPinTests               6   Passed
TabBarDynamicTypePinTests       4   Passed
HomeCopyPinTests                4   Passed
PlanCardGeometryPinTests        3   Passed
RedesignDesignLinterTests       9   Passed
```

**The one surviving mutant: I agree it is a no-op.** See §H-1. The reasoning is measured
rather than asserted (batch C ran the mutant and the test stayed green), the invariant is held
by the element's actual trait rather than by the modifier, and the modifier is kept as
insurance against a future SwiftUI that stops conferring it. The only thing I would add to the
record is that the no-op is **version-dependent** — it is an undocumented SwiftUI behaviour —
which is precisely why keeping the explicit modifier is correct rather than redundant.

---

## 5 · Concern 2 — the vacuous `-only-testing:` run

**The guard, one line.** After any `-only-testing:` run, assert the count from the result
bundle rather than reading the verdict:

```sh
N=$(xcrun xcresulttool get test-results summary --path "$R" --format json | /usr/bin/python3 -c 'import json,sys;print(json.load(sys.stdin)["totalTestCount"])'); [ "${N:-0}" -gt 0 ] || { echo "VACUOUS: -only-testing matched nothing"; exit 1; }
```

**But `> 0` would not have caught this round's own incident, and the report's §"One process
note" already says why.** The M-6 mutant was run against `TitheTests/WorthyHabitsPinTests`,
which is a **valid class** — the file holds three — so 28 tests executed and a `> 0` guard
passes. What was wrong is that the *pin* was in `WorthyHabitsPhase9bPinTests` and never ran.
So `> 0` is the floor and the name is the real guard:

```sh
xcrun xcresulttool get test-results tests --path "$R" --format json | grep -q "\"$EXPECTED_TEST()\"" || { echo "VACUOUS: $EXPECTED_TEST never ran"; exit 1; }
```

A mutation runner should require both: a non-zero executed count, and the named detector
present in the run. Recommend they go into the mutation recipe in
`.planning/plans/2026-08-12-design-implementation.md`'s verification standard, not just into a
report paragraph.

**Could any pin run in this round have been vacuous the same way? No — measured, and the
structure rules it out.** *verified-in-code + measured.*

* A vacuous run can only produce a **false SURVIVED**; a KILLED verdict is self-proving,
  because a test had to run and fail to produce it. 28 of the 29 mutants are KILLED, so 28 are
  immune to this failure mode by construction.
* The single **SURVIVED** verdict (H-1, `.accessibilityAddTraits(.isButton)`) was run in
  batch C alongside three mutants that were KILLED **by tests in the same class**
  (`HoldControlAccessibilityTests`). A run that executed zero tests in that class could not
  have produced those kills. So the surviving verdict rests on a run that demonstrably
  executed the class.
* Independently, I ran the **whole suite** rather than a filtered subset (§4), and all 35 new
  tests are accounted for by name and count. Nothing in this round's pin set is green-and-empty.

One related vacuity was found and self-reported rather than shipped: three
`TabBarDynamicTypePinTests` rasterising harnesses, one of which **passed with its own fix
reverted**. None shipped, and `TabBarDynamicTypePinTests.swift:44-58` records all three with
their measured reasons. That is the behaviour the standard wants.

---

## 6 · New findings from this re-review

### **[MEDIUM RR-1] The 900ms dwell is bypassed for assistive users on a destructive and a money-adjacent control, and the record says the intent is preserved**

*verified-in-code.* `TitheHoldButton.swift:238-243` / `:156-163`. Under VoiceOver,
"Hold to delete" (account deletion) and "Hold to step away" (the step-away gate) fire on a
single standard double-tap with no dwell. The fix is right — an inert control is worse, and
there is no drag to synthesise — but `TitheHoldButton.swift:134-144` and the report's §H-1
both frame this as the 900ms intent being *honoured*, and it is not: what is honoured is
"a stray tap does nothing". **This is a founder decision, not a resolved point.** The options,
if the founder wants the dwell back: a two-step assistive confirm (a named action that arms,
a second that fires), or an `.accessibilityAction` that runs the real 900ms timer and
announces progress. Neither should be chosen by an agent. Filed for the register, not fixed.

### **[MEDIUM RR-2] The claim that the prototype corpus carries one accessibility string is false, and it is in shipped source**

*measured.* `TitheHoldButton.swift:8-11` states, and the fix-round report §H-1 repeats, that
"the `.dc.html` corpus carries exactly one accessibility string in total (`aria-label="Back"`
on the onboarding spine)". Counted over
`scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/*.dc.html`: **54 `aria-*`
occurrences carrying 27 distinct `aria-label` values**, plus `role="progressbar"`,
`role="tablist"`, `role="alert"` and seven `role="img"`. Among them: `Home`, `Clarity`,
`Community`, `Settings`, `Calendar`, `Close`, `More`, `Fewer`, `Less`, `Previous screen`,
`Next screen`, `Shield during calendar events`, `Show password`.

The branch's own code refutes the claim: `SignInScreen.swift:346` is
`.accessibilityLabel("Show password")`, sourced verbatim from `Tithe Sign In.dc.html:65`'s
`aria-label="Show password"` — on the very control M-12 touched in this round.

**The H-1 conclusion survives** — I checked all 27 and none names a hold, slide, commit or
confirm control (`aria-label="Progress"` is the Manifesto `role="tablist"` at
`Tithe Manifesto.dc.html:67`; `"Loading"` is the splash progressbar at
`Tithe Splash.dc.html:51`), so the three hint strings genuinely have no prototype source and
writing them to the voice law was correct. But the *premise* is false, it is asserted as
measured, and it is the kind of claim a later round will trust instead of re-checking — which
is exactly the failure `CLAUDE.md`'s sourcing rule exists to prevent. It also leaves a real
question unasked: the corpus specifies accessibility for the tab bar, the spine, the splash
progressbar and the manifesto tablist, and nobody has checked the build against it. **The
comment needs a dated correction and the corpus's a11y specification deserves its own pass.**

### **[MEDIUM RR-3] M-1's duration ceiling has no pin**

*verified-in-code.* See §2. `PermissionsScreen.Metrics.stepDuration` 0.44 → 0.42 is the
correction, and no test reads it. Add it (and `SignInScreen.Metrics.viewSwapDuration`) to
`RedesignDesignLinterTests.swift:237-243`'s list, or better, make the rule sweep
`static let …Duration: Double =` out of the tree the way the reduce-motion rule sweeps
`.animation(`.

### **[LOW] Five smaller items**

1. `HomeCopyPinTests.swift:201` — a new tautology (`X == X`); intent was almost certainly
   `Set(...).count == pins.count`, which would fail as written (`Done` appears twice). Fix or
   delete.
2. `HomeIdleScreen.swift:219` `Metrics.frameWidth` is now dead — no remaining reference.
3. `TitheTermsSheet.swift:17` `@Environment(\.accessibilityReduceMotion) private var reduceMotion`
   is unused; the live one is the modifier's at `:112`.
4. Citation drift, four instances: report `PermissionsScreen.swift:114` → `:122`; register
   `Tithe Prototype.dc.html:339` → `:340` and `:342` → `:343`; report and `ship-check.sh`
   "45-row" copy table → 46 rows; `HomeCopyPinTests` header "FOUR template strings" → three.
5. `BackGlyphPinTests`' source scan covers only the two chrome files, so the seven remaining
   `chevron.left` back controls have no tripwire at all. If they are deliberate, one
   allow-list in the design linter (the shape M-3's uppercase rule already uses) would make
   that deliberate in code rather than only in a report paragraph.

---

## 7 · Verdict

**APPROVE.** 0 CRITICAL, **0 HIGH remaining.** Three MEDIUM (RR-1 a founder decision, RR-2 a
false premise to correct in a dated comment, RR-3 a missing pin) and five LOW.

The round did what the review asked, in the order the review asked, and — the thing that
matters most for a program where the pixel diff has been the primary detector — it twice
caught itself producing a claim that would have shipped as false (a pin that passed with its
own fix reverted; a mutant that read as surviving because the test never ran) and wrote both
mechanisms down. It also **corrected the review** on two points where the review was wrong:
H-3's root cause was the tab bar, not the 402pt frames, and H-2's expected pixel movement did
not materialise, which is itself the strongest available argument for the copy and glyph pins
this round added.

What it did not do, and says so: it closed no screen against the gate, it left three AX5
residuals and eight measured-but-unattributed offsets to a design decision, and its Dynamic
Type pin holds the mechanism rather than the rendering.

**Confirmed pass count with FD-16 applied: 77 of 99** (fix round +0, FD-16 +2).
**Suite: 1764.** **Commit under review: `6089b68`** (HEAD `80608e0`).
