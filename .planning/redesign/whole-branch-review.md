# Whole-branch review — `redesign-2026-09` at `ed2ab50`

Reviewer: read-only pass over the whole branch (fork point `16affa5`, HEAD `ed2ab50`,
168 files, ~32k insertions, 99 prototype nodes on a DEBUG router). Every number below was
produced in this session unless it is explicitly labelled *asserted-by-others*.

**Verdict: WARN.** 0 CRITICAL · 5 HIGH · 12 MEDIUM · 9 LOW. Per
`rules/ecc/common/code-review.md` a HIGH-only result is "merge with caution" — the branch
is structurally sound and its hard gates hold, but five findings must close before it can
be called complete even at the router level.

Measured this session:

| thing | result |
|---|---|
| Full iOS suite (`xcresulttool test-results summary`, sim `tithe-redesign-p10-sim`, iOS 26.2) | **1729 total · 1725 passed · 4 skipped · 0 failed** — `TEST SUCCEEDED`, matches `MIN_IOS_TESTS=1729` exactly |
| `compare.mjs --all` on the existing `build/shots/` set (no recapture) | 99 rows · **75 within FD-11** (photo 4.5 / text 2.5) · 24 over |
| Same table against the handoff's own published gate (`05-VISUAL-VERIFICATION §1`, photo 2.0 / text 1.0) | **16 of 99** |
| Floor arithmetic across all 26 `chore(gate)` commits | **clean** — every bump equals the net added `func test` |
| Member-facing string literals extracted and diffed against the prototype corpus | 578 candidates · **0 unexplained misses** |
| Dynamic Type captures (10 screens × L / XL / AX5) | 30 shots; two families clip (§6) |

---

## 1 · Hard gates (path audit) — PASS

`git diff --name-only 16affa5..ed2ab50` touches 168 files. Nothing in the money path,
engine, or copy-locked areas.

**Verified-in-code, all clean:**

* No Dwolla / Plaid / StoreKit / settlement / consequence-execution service file appears in
  the diff. Nothing under `Tithe/Services/`, `backend/`, or Firestore rules is touched.
* `CopyBank`, the pledge, `SessionService`, `SessionPhase`, `HomeStateResolver`,
  `HabitsService`, and the `isBindingSchemaLive` guard are absent from the diff.
* `AppDesignSystem.swift` and `FocusHome.swift` are absent from the diff (frozen, honoured).
* `TitheType` is absent from the diff.
* `Tithe/Screens/Redesign/ConsequenceScreens.swift` imports `SwiftUI` only
  (`ConsequenceScreens.swift:1`) and contains **zero** references to `ConsequenceService`,
  `SettlementService`, `FitnessConsequenceService`, `SessionService`, `SessionPhase`,
  `HabitsService`, `HomeStateResolver`, Dwolla, Plaid, or StoreKit — the single grep hit is
  the word `ConsequenceService` inside its own BOUNDARY comment at `:15`. *verified-in-code*
* Four non-`Redesign/` files are touched and all four are benign:
  * `Tithe/TitheApp.swift` — the 550-line diff is a pure **extraction**: the pre-redesign
    `body` moves verbatim into `private var gatedRootContent` (same four gates, same order,
    same modifiers, same covers), and `body` becomes a `#if DEBUG` two-arm `Group` whose
    `#else` is `gatedRootContent` unconditionally (`TitheApp.swift`, the `#else` arm). The
    `ProcessInfo` read and `DebugScreenRouter` compile out of Release entirely. **No
    production route changed.** *verified-in-code*
  * `Tithe/Screens/Habits/HabitsView.swift` — 5 lines, one call site repointed from
    `TitheOpacity.faint` (repointed to 0.58 by the redesign ladder) to a new
    `.faintPreRedesign` (0.2) so the shipping rendering is unchanged. Correct.
  * `Tithe/Design/TitheDesignSystem.swift` — the sanctioned canonical layer.
  * `CLAUDE.md`, `Tithe.xcodeproj/project.pbxproj`, `scripts/ship-check.sh`.
* **Reachability:** `DebugScreenRouter` exists only under `#if DEBUG` and is reached only via
  `-titheScreen`. Pinned by `DebugScreenRouterPinTests`' two `#if DEBUG` fence source scans.

**One qualification on `ship-check.sh`.** The brief asked me to confirm the change is "only
the floor number." Functionally it is: the single executable change is
`MIN_IOS_TESTS=1321` → `1729`. It arrives with ~200 lines of added comment (the per-phase
floor ledger) and no other executable line. I am recording this precisely rather than
saying "only the number", because the diff is 209 lines. **[LOW L-9]**

---

## 2 · Design-system discipline

There is **no design linter in this repo.** `scripts/` contains only `ship-check.sh`, and
`ship-check.sh` contains no token check (`grep -n "Color(hex\|Font.custom\|design.lint"`
returns nothing). Token discipline is held only by per-phase source-scan pins over
hard-coded file lists (e.g. `SettingsPinTests.swift:374-378` scans exactly two files). That
is the mechanism by which the findings below survived. **[MEDIUM M-7]**

### **[MEDIUM M-2] `Color(hex:)` in a screen file**
`Tithe/Screens/Redesign/PermissionsScreen.swift:450` — `static let groundColor = Color(hex: "2B1F14")`.
*Failure scenario:* the next screen that mints a colour has nothing to stop it, and the
palette silently forks. **verified-in-code.** In fairness this one carries a 14-line dated
DIVERGENCE comment (`:440-449`) explaining that the D11 recolor was never reconciled into
the prototype source and that the reference visibly shows `#2B1F14` — a defensible ruling
under 07-DECISIONS §1. But `#2B1F14` *is* `TitheColors.inkLightMode` in `02-TOKENS §2`; the
literal was unnecessary, and the rule in CLAUDE.md is absolute.

### **[MEDIUM M-3] Uppercase outside micro labels — six sites, and the code's own claim is false**
`TitheMicroLabel.swift:8` states `.textCase(.uppercase)` "lives here and nowhere else";
`TitheMicroLabel.swift:33-34` restates it. It is not true. *verified-in-code:*

| site | face / size | in `02-TOKENS §3`? |
|---|---|---|
| `ShieldPhaseScreens.swift:85` | Bold 30 `homeTitleHeadline` | no rung |
| `CommitFlowSessionScreens.swift:182` | Bold 30 | no rung |
| `CommitFlowSessionScreens.swift:327` | Bold 30 (for a 29pt role — file says REPORTED) | no rung |
| `SessionLoopContentBlocks.swift:412` | Bold 26 (for a 27pt role — REPORTED) | `priceFigure` |
| `SignInScreen.swift:226-228` | **Neue Haas Medium 13 / 0.16em** | no rung |
| `SignInScreen.swift:234-236` | **Neue Haas Medium 13 / 0.16em** | no rung |
| `PermissionsScreen.swift:293-295` | **`.system(size: 12)` / 0.16em uppercase** | not a Tithe face at all |

The four display-type ones follow the markup and are defensible under "ground truth wins".
The last three are new uppercase rungs. *Failure scenario:* a reviewer trusts
`TitheMicroLabel.swift:8`, greps only that file for uppercase, and misses seven sites.
No pin holds the claim.

### **[MEDIUM M-4] 32 `Font.custom` sites in Screens/ and Components/ mint off-table type rungs**
`03-PRIMITIVES`' Phase-0 checklist says "No `Color(hex:)` or `.custom(` outside
`TitheDesignSystem.swift`"; `02-TOKENS §3` says "The sizes below are the exact set the
prototype uses. **Do not interpolate new ones.**" There are 32 `Font.custom(...)` call
sites under `Tithe/Screens/Redesign/` and `Tithe/Components/Redesign/`. They pass the
letter of the checklist (they take `TitheTypography.Face.*` constants, not string
literals), but they mint ~15 sizes that §3 does not list — Bold 19 (`ProfileScreen.swift:476`),
Bold 18/20/24/28/32, Medium 13/14/15/16/17, Roman 15. Several are already on the reported
divergence list (bodyMedium15, tabLabel 12, dealSentence 21, caption13, "no Bold-19 rung"),
which is the right instinct — but the *mechanism* is wrong: they are declared in screen
files rather than added to the canonical layer, so the type scale now lives in 12 places.
*Failure scenario:* two screens independently mint Medium 15 with different tracking and
nothing notices. **verified-in-code.**

### **[MEDIUM M-5] Hand-rolled buttons and fields in `SignInScreen`**
`SignInScreen.swift:269-285` (Apple pill), `:288-300` (email field), `:303-332`
(password field), and the outline pill at `:195-205` are hand-built Capsules, not
`TithePillButton`. The file's own comment at `:266-268` says so: "No `TithePillButton`
style matches this exact fill/ink pair — **bespoke button**, same divergence class as
`outlinePill` above." `03-PRIMITIVES` gives the sanctioned answer explicitly: "if a screen
seems to need a tenth, it is usually one of these with a parameter missing — **add the
parameter**." Phase 10 Task 0(b) later did exactly that (`borderAlpha:`), proving the
mechanism was available. *Failure scenario:* the press treatment, disabled semantics and
58pt geometry drift on the one screen a member sees before they have an account.
**verified-in-code.**

### **[MEDIUM M-8] Eleven screens mint their own gutter**
`02-TOKENS §4` names `TitheSpacing.gutter` 34 and `gutterDense` 24. Eleven files under
`Screens/Redesign/` and `Components/Redesign/` declare a local `Metrics.gutter`, at five
values: **32 (×5), 30 (×3), 26 (×2), 34 (×1), 24 (×1)**. Only two of the eleven use a
token value. These probably follow their own markup (the same "ground truth wins" pattern
as the type rungs), which makes them a *reported divergence class*, not a bug — but nobody
reported them, and `TitheSpacing.gutter` is now decorative. **measured.**

### **[MEDIUM M-9] The sanctioned-shadow exception is in the wrong place in the rubric**
Exactly one `.shadow(` exists in the redesign tree:
`Components/Redesign/SessionLoopContentBlocks.swift:264`, on the **exit-deck card**, with
the comment "the one sanctioned shadow in the app — 00-SHELL's own words". That is correct:
`_claude_code/screens/00-SHELL.md:152` says the `swipeCards` `box-shadow: 0 20px 44px
rgba(10,7,6,0.4)` is "**this is the one sanctioned shadow in the app**". But
`CLAUDE.md` — the rubric this review is scored against — says "Single sanctioned exception:
**the Shield panel**", and the Shield panel draws no shadow. The code followed ground truth
and the rubric is stale. *Failure scenario:* a future reviewer reads CLAUDE.md, "fixes" the
deck card, and adds a shadow to the Shield panel. **verified-in-code.**

### **[MEDIUM M-12] Tap target below 44pt**
`SignInScreen.swift:322-329` — the password reveal `Button` is `.frame(width: 40, height: 40)`
with no larger `contentShape`. `05-VISUAL-VERIFICATION §5` requires ≥44.
The only other sub-44 frames found (`LinkConsentScreen.swift:207`, 34×34) are
non-interactive row icons. **measured.**

### Clean on this dimension
* `.system(size:)` — 33 sites; **28 are on `Image(systemName:)`** and legitimate. The five
  that are not are all inside `PermissionsScreen`'s **mock iOS notification / Health
  dialog** (`:232`, `:235`, `:246`, `:249`, `:293`), which deliberately depict the OS's own
  chrome. Only `:293` is a Tithe-voice string; folded into M-3.
* **No drop shadow** anywhere else. **No `print(`. No TODO/FIXME. One force-unwrap** in view
  code (`AuditContentBlocks.swift:414`, `phrases.last!`, guarded by the branch above it).
* CTA geometry is correct and pinned: `TithePillButton.Metrics.height = TitheLayout.ctaHeight`
  (58), `Capsule()` (`:180`), `TitheTypography.ctaLabel` Bold 17 (`:106`),
  `RedesignTracking.ctaLabel` = 0.02em (`:165`), sentence case, single line.

---

## 3 · Copy law — near-clean, one structural hole

I extracted every string literal from `Screens/Redesign/`, `Components/Redesign/` and
`Debug/` (1,194 literals), filtered to 578 member-facing candidates, normalised embedded
`\n`, and matched against a concatenated corpus of all `.dc.html` prototypes plus the
handoff `.md` sources (807 KB).

**Result: 77 candidates did not match verbatim; every one is explained. Zero unexplained
misses.**

* 42 were noise from my extractor (quoted text inside trailing `//` comments, `#Preview`
  names, `accessibilityLabel`s, and primitive `#Preview` bodies).
* 26 are interpolated and match the prototype's own **template** rather than a literal —
  I re-matched them fragment-wise and against the JS that builds them. Examples, all
  confirmed: `ScreenFixtures.swift:154` "14 apps will be shielded until 22:00." ←
  `'14 apps will be shielded until ' + end + ':00.'`; `ScreenFixtures.swift:253`
  "$25 to American Red Cross." ← `'$' + s.stake + ' to ' + (s.cause || 'American Red Cross') + '.'`;
  `ScreenFixtures.swift:237` "To American Red Cross, given by you." ←
  `'To ' + (s.cause || 'your cause') + ', given by you.'`;
  `SessionSetupScreen.swift:343` ← `` `End early and ${bigValue} redirects to your ${path}.` ``;
  `HabitsScreens.swift:1030` "60 left" ← `(60 - (this.state.customText || '').length) + ' left'`;
  `ScreenFixtures.swift:266` "20:00 to 22:00" ← `'20:00 to ' + end + ':00'`.
* `PaywallScreen.swift:88` is correctly and deliberately **not** from the prototype — it is
  `07-DECISIONS §7`'s compliance footnote, and it is pinned as such.
* One residual: `ScreenFixtures.swift:248` `carriedShortfallLabel = "400 steps"` has no
  template in the corpus (the corpus carries 1,500 / 7,000 / 10,000 / 930 / 20,000 / 2,000).
  It is arithmetically consistent (1,500 target − 1,100 delivered), so it is almost certainly
  a correct derivation, but it is a fixture number with no cited source. **[LOW L-8]**

**Banned words:** one hit, `PermissionsScreen.swift:408` — "No reminders. No encouragement.
No streaks." It is byte-verbatim prototype copy and uses the word in negation, which is the
brand's own move. **[LOW L-3]** — flagged only because any future automated banned-word gate
will trip on it and needs an allow-list entry.

**"Window":** zero occurrences in member-facing strings. It does appear in three code
comments in `ConsequenceScreens.swift:21,31,33` ("the window is still running"). Not a copy
violation; worth a sweep so the vocabulary does not creep back in through comments. **[LOW L-4]**

**Em dashes / exclamation points / emoji:** 21 U+2014 occurrences, **all** in `#Preview`
names and comments — zero in member-facing copy. Zero exclamation points. Zero emoji. Six
U+2013 (en dash), all the schedule time-range separator `fmt(start) + ' – ' + fmt(end)`,
byte-identical to `Flow - Other Tabs.dc.html`'s own `fmt(e.s) + ' – ' + fmt(e.e)`. Clean.

**"A member" fallback:** `CommunityScreen.swift:252` `nameFallback = "A member"` — correct
per FD-8 / `07-DECISIONS §6`.

**Path order:** `RedesignOnboardingPath` (`OnboardingContentBlocks.swift:29`) declares
`case future, fitness, philanthropy` with a load-bearing-order comment, and every
`allCases` iteration inherits it (`ForkScreen.swift:112`, `CommitFlowSessionScreens.swift:78`).
The two hand-written lists are also in order: `ClarityScreen.swift:621-623`
(Future 54h / Fitness 41h / Philanthropy 31h) and `ProfileScreen.swift:401`
("Future, Fitness, Philanthropy"). Clean.

### **[HIGH H-4] The eleven Home states have no copy pin**
Of the 99 node ids, 89 appear in at least one assertion. The ten that do not are **all of
Phase 5 except `homeIdle`**: `homeFailure`, `obOutstanding`, `obDayTen`, `homeActive`,
`homeSoon`, `homeReclaimed`, `obPending`, `obVerified`, `homeEmpty`, `homeUnreadable`.

Phase 5 is not untested — it carries 37 pins (23 in `RedesignHomeStateTests`, 14 in
`HomeScreensPinTests`) — but every one of them is a **state-machine, geometry or
token** pin. Every other phase's floor commit lists "byte-verbatim copy pins per screen";
`c0d64a0` (Phase 5, +27) does not, and there is no `testXCopyIsByteVerbatim` for any Home
state. *Failure scenario:* someone rewrites `homeFailure`'s headline or `obPending`'s
sub-line and nothing fails — the only tripwire is the pixel diff, and **5 of these 11
screens are already over gate**, where the diff is not a reliable signal. This is the
founder-gated section and the one that carries the state machine.
**verified-in-code** (grep over the whole suite for each node id).

---

## 4 · Test integrity

**Suite: green, and the floor is exact.** `xcodebuild test` on `tithe-redesign-p10-sim`
(iPhone 16 Pro, iOS 26.2) → `Executed 1729 tests, with 4 tests skipped and 0 failures`;
`xcresulttool test-results summary` confirms `1725 passed / 4 skipped / 0 failed / result:
Passed`. `MIN_IOS_TESTS=1729`. **measured.**

**Floor arithmetic: clean across all 26 `chore(gate)` commits.** I diffed `TitheTests/`
between consecutive floor commits and counted added/removed `func test`. Every bump equals
the net. The one apparent discrepancy — `c7bafcb` claiming +16 against a measured +15 — is
my regex missing `@MainActor func testPaywallPlanOrderAndCopyIsPinned()`; the real count is
16. Two removals exist (`b596c24`, `49e312f`) and both are documented **renames**, which the
diffs confirm. **measured.**

**Source-scan pins are properly guarded.** The shared `sourceFile(_:from:)` helper walks up
to `Tithe.xcodeproj` and `throw`s `SourceScanError.rootNotFound` if it cannot find it, and
`String(contentsOf:)` throws on a missing path — so a typo fails loudly, not vacuously. The
one dynamically-enumerated sweep,
`RedesignShellMeasurePinTests.testEveryRedesignShellSubCarriesTheShellsOwnMeasure`, carries
**both** guards this class needs: `XCTAssertGreaterThan(names.count, 30)` and
`XCTAssertGreaterThanOrEqual(sitesChecked, 18)`. That is the right shape.

**`RedesignTokenPinTests.swift:288-292` explicitly documents and fixes the self-referential
comparison Phase 8 caught** ("an earlier draft compared `rawValue` SETS on both sides, which
made the assertion self-referential — a renamed raw value moved both sides together and the
mutant survived"). That is exactly the correction the finding called for.

### **[MEDIUM M-6] Two tautologies survive, and one of them is load-bearing**
A scan for `XCTAssert(Not)Equal(x, x)` over the branch's 24 test files returns two hits,
both in `WorthyHabitsPinTests.swift`:

* `:1306` — `XCTAssertEqual(H.Screen.hold(marked: .all), H.Screen.hold(marked: .all))`.
  Harmless: the line above it (`XCTAssertNotEqual(hold(.none), hold(.all))`) carries the
  test's actual load.
* `:1024` — `XCTAssertEqual(H.Screen.habits(marked: .some), H.Screen.habits(marked: .some))`,
  inside `testHabViewLightIsHabViewOnThePaperThemeAndNotASecondScreen`. The doc comment says
  the pin exists so "the router cannot fork it by accident." It does not hold that.
  `Screen` is an `Equatable` enum, so `case(a) == case(a)` is true by synthesis and no
  mutant can fail it. *Named mutant that would survive:* change
  `DebugScreenRouter.swift:632` from
  `RedesignHabitsScreen(screen: .habits(marked: .some), mode: .paper)` to
  `.habits(marked: .all), mode: .paper` — `habViewLight` would draw five ticks instead of
  two and **this pin stays green**. The falsifiable form is to compare the two *router*
  resolutions, which is what `NodePairIdentityPinTests` does correctly for its three pairs.
  **verified-in-code.**

### Five pins spot-checked for mutant-killability

| pin | verdict |
|---|---|
| `SettingsRecordPinTests.testSetHistoryRepeatsALabelSoTheListCannotBeKeyedOnIt` (`:71-81`) | **Kills its mutant.** Reverting `Row.id = UUID()` to `var id: String { label }` collapses `Set(rows.map(\.id)).count` from 4 to 3 → fails; and the source scan `XCTAssertFalse(body.contains("id: \\.label"))` catches the ForEach form directly. Best pin on the branch. |
| `DebugScreenRouterPinTests.testEveryScreenNodeNowResolvesToARealScreenAndNoneToThePlaceholder` (`:82-92`) | **Kills its mutant.** Repointing any case to `.notYetRebuilt` fails the first assertion; changing the enum's population fails the `== 99`. Note the switch is now exhaustive (no `default:`), so a *deleted* case would not compile — the pin covers the reachable mutation. |
| `RedesignTokenPinTests.testEveryLineBoxEqualsItsSizeTimesTheTableLineHeight` (`:272-281`) + its adjacency guard | **Kills its mutant.** Changing any `LineBox` size or line-height fails on the transcribed table; adding a case without a row fails the adjacency guard (which is why `caption13` went RED at `4367d5f` and was fixed in `4245655`). |
| `OutlinePillBorderAlphaPinTests.testNilBorderAlphaResolvesToTheStyleTableValueOnEveryBorderedStyle` (`:93-113`) | **Kills its mutant.** Changing a table alpha fails on `accuracy: 0.001`; the second assertion pins the no-arg overload to the `nil` overload, so a divergent default fails too. |
| `WorthyHabitsPinTests.testHabViewLightIsHabViewOnThePaperThemeAndNotASecondScreen` (`:1020-1027`) | **Does NOT kill its named mutant** — see M-6. The theme assertions below it are falsifiable; the identity claim in the doc comment is not held. |

### **[LOW L-6] Helper duplication**
`private static func sourceFile(_:from:)` is copy-pasted into **13** test files and a
`codeOnly`/`code` comment-stripper into **11**. Four subtly different implementations of the
comment stripper exist (`OutlinePillBorderAlphaPinTests.swift:55-81` handles block comments;
`ConvergencePinTests.swift:40+` does not). *Failure scenario:* a pin passes because its local
stripper ate a line another one keeps.

---

## 5 · Correctness the diff cannot see

### `ForEach` identity — clean
I enumerated all **60** `ForEach` sites in `Screens/Redesign/`, `Components/Redesign/` and
`Debug/`, and checked every identity key against its fixture for repeatable values.
**No repeatable-identity list survives.** Specifically:

* `SettingsScreens.Row.id = UUID()` (`:146`) — the Phase-10 fix, and I confirmed the
  rendering visually (below).
* `ObligationScreens.RedesignLedgerRow.id = UUID()` (`:512`), `StartingScheduleScreen.RedesignScheduleRow.id = UUID()` (`:110`).
* `ScheduleScreen.Event` (`:398`) carries **explicit unique ids** (`a1`…`g1`) even though
  three events share the title "Deep work" — exactly the trap Phase 10 fell into on
  `setHistory`, avoided here. `AgendaRow` re-uses `event.id`.
* `HabitsFixture.Habit` (`HabitsContentBlocks.swift:78-89`) carries explicit ids
  (`walk`/`write`/`expense`/`text`/`silence`); every habits list keys on `\.id`.
* `CommunityScreen.Item.id` (`:223`) — `nadia`/`theo`/`ines`, unique.
* `ScreenFixtures.TermsCell.id { key }` — `Time`/`Shielded`/`Tithe`/`Redirects to`, unique.
* The only fixture with duplicate values (`ScheduleScreen.Fixture.days` = M T W T F S S,
  duplicate `T` and `S`) is consumed at `:151` and `:195` via
  `ForEach(Array(...enumerated()), id: \.offset)` — correct.

### Twenty side-by-sides read
Read from `/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/`, weighted to
the densest record and list screens (every list screen in the program is in this set):
`setLinked`, `setData`, `setHistory` (from a live AX5 capture), `ledger`, `fulfill`,
`clarNormal`, `schedNormal`, `habView`, `habAdd`, `appSelection`, `charityPicker`,
`obDebtSettle`, `profile`, `setPresets`, `setDelete`, `commNormal`, `linkChecking`,
`auditPlatforms`, `habAll`, `habCustom`.

**Content correctness: no wrong value, no missing row, no duplicated row, no wrong tab
highlighted, no wrong date found.** Row counts, values, dates, states and selection counts
match the reference on every one. `clarNormal` highlights Clarity; `schedNormal` highlights
Schedule. `ledger` draws all five rows with the right five states
(PENDING/VERIFIED/SETTLED/ON YOUR WORD/LAPSED) and dates. `schedNormal` reports "3 of 4
shielded" and the fixture has exactly 4 events on day 2 with 3 shielded. `habAdd` says "22
habits" and the library holds 22. `appSelection` says "4 selected" with exactly 4 ticks.

Four **non-content** divergences the pixel numbers do not name:

### **[HIGH H-2] The back glyph is the wrong symbol on 23 screens**
`Components/Redesign/OnboardingContentBlocks.swift:101` draws
`Image(systemName: "chevron.left")`. The ground truth draws a **Lucide `arrow-left`** — the
prototype corpus contains 7 occurrences of
`<svg width="20" height="20" viewBox="0 0 24 24" … stroke-width="1.7" …><path d="M19 12H5M11 18l-6-6 6-6"`,
which is an arrow with a shaft, not a bare chevron. Both the `appSelection` and
`charityPicker` side-by-sides show it plainly: reference `←`, build `‹`.

`TitheOnboardingSpineChrome` is used by **23 screens** (`ThesisScreen`, `ProblemScreen`,
`TaglineScreen`, `HowItWorksScreen`, `ForkScreen`, `PathConcreteScreen`, `TheDealScreen`,
`AuditIntroScreen`, `AuditPlatformsScreen`, `AuditRatingsScreen`, `AuditCommitmentsScreen`,
`AuditNotedScreen`, `AppSelectionScreen`, `AmountFutureScreen`, `LinkChooseScreen`,
`LinkCheckingScreen`, `LinkCompleteScreen`, `FitGoalScreen`, `FitTargetScreen`,
`CharityPickerScreen`, `PaywallScreen`, `StartingScheduleScreen`, `CelebrationScreen`).
Six of them are in the failing 24. This is the same class of defect commit `da178e1`
already fixed once for the **tab bar** ("port `Tithe Tabs.dc.html:789-801`'s four custom
23×23 stroke SVGs … replacing the SF Symbol substitutes"); the back glyph never got the
same treatment, and no pin holds the symbol name. **verified-in-code and against ground truth.**

### **[MEDIUM M-11] `charityPicker` (8.09%, the worst number in the program) has an unattributed state divergence**
`phase3-charityPicker-side-by-side.png`: the reference renders an **enabled blue
`Continue`**; the build renders a **disabled grey** one. The build is deliberate —
`CharityPickerScreen.swift:11` cites "No cause is preselected, and a Philanthropy path with
no cause chosen must not reach the …". So either the reference was captured with a
selection, or the inert-CTA rule contradicts the reference. Either way, a full-width 58pt
pill changing colour is a large fraction of 8.09%, and the ledger's residual classes
(photography / registration / per-glyph / tab-bar floor / Clarity family) do not contain it.
**measured.**

### **[LOW L-1] `habAdd` renders an extra line in the dimmed context**
`phase9a-habAdd-side-by-side.png`: above the sheet's top edge the build shows "2 of 5"
peeking through; the reference's underlying screen stops at the sub line. A background-layer
scroll/offset difference, not a data error.

### **[LOW L-2] Two wrap-point divergences**
`ledger`: reference breaks "$10 to American Red / Cross", build breaks "$10 to American /
Red Cross". `habView`: reference "Text a friend you haven't talked / to", build "Text a
friend you haven't / talked to". Same class as the embedded-`\n` fixes already applied to
`homeFailure` and `obPending` (`da178e1`), just never applied here.

---

## 6 · Accessibility and motion

Ten screens captured from a fresh signed build on `tithe-redesign-p10-sim` at Dynamic Type
**L**, **XL** (one step up) and **AX5** (`UICTContentSizeCategoryAccessibilityXXXL`) via
`-UIPreferredContentSizeCategoryName` — the router honours it (L→XL moves 1.28–8.12% of
pixels, L→AX5 2.87–28.99%). Screens: `setHistory` (record), `commitReview` (decision),
`sessionComplete` (statement), `fulfill` (sheet), `habHold` (takeover), `homeIdle`,
`homeActive`, `shield`, `exitConfirm`, `setDelete`. 30 shots, read individually.

### **[HIGH H-3] Dynamic Type one step up already clips, and AX5 breaks the Home family**
`05-VISUAL-VERIFICATION §5` requires "Dynamic Type one step up does not clip". It does.

* **At XL** (`homeIdle-XL.png`): the standard tab bar's five labels collide and truncate —
  they render as `HOME  SCHEDULE CLARITY COMMUNITYSETTINGS` with SETTINGS running off the
  right edge. Root cause: `TitheTabBar.swift:161-167` lays each item out as
  `.frame(maxWidth: .infinity)` with no `lineLimit`, `minimumScaleFactor` or truncation, so
  the labels simply grow past their slot. Affects every `.standard`-variant screen
  (Home, Schedule, Clarity, Community, Settings roots). **measured.**
* **At AX5** (`homeIdle-AX5.png`): catastrophic. Every line is clipped on the **left**
  edge — "hursday, Aug 28", "ecide / where your / attention / goes.", "nd what it's
  worth.", "ECLAIMED THIS MONTH" — and the `Start reclaiming` pill is cut off. Root cause:
  the Home family lays out inside a hard-coded design frame,
  `HomeIdleScreen.swift:214` / `HomeScreen.swift:752` / `TabSurfaceBlocks.swift:71`
  `static let frameWidth: CGFloat = 402`, applied at `HomeIdleScreen.swift:141,177`,
  `HomeScreen.swift:218` and `TabSurfaceBlocks.swift:49`. `SignInScreen.swift:124` does the
  same for the whole screen (`.frame(width: 402, height: 874, alignment: .topLeading)`).
  At AX5 the content exceeds 402 and is centred-and-clipped rather than reflowed.
* **At AX5, `fulfill`** clips its secondary CTA ("Confirm on my word") against the bottom
  edge, overlapping the home indicator — the 38pt content-bottom inset is consumed.
* **`commitReview` at AX5** pushes the slide-to-commit control onto the home indicator and
  drops "Nothing moves unless you end early." onto the unscrimmed part of the photograph.

**Good news, and it matters for the fix:** `setHistory`, `setDelete`, `sessionComplete`,
`shield` and `exitConfirm` all reflow **correctly** at AX5 with no clipping. The defect is
not systemic — it is confined to the fixed-`402pt` Home/TabSurface family and the tab bar.

### **[HIGH H-1] Hold-to-confirm and slide-to-commit are not operable with VoiceOver**
* `TitheHoldButton.swift:92-99`: the only interaction is
  `.gesture(DragGesture(minimumDistance: 0).onChanged { beginHold() }.onEnded { endHold() })`,
  and the element is then labelled `.accessibilityAddTraits(.isButton)` +
  `.accessibilityLabel(title)`. There is **no `.accessibilityAction`**. A VoiceOver user
  double-taps, no drag is synthesised, `beginHold()` never fires, and nothing happens. This
  is the control on **`exitPending` ("Hold to step away"), `setDelete` ("Hold to delete")
  and the `habHold` variants** — the step-away money gate and account deletion.
* `SessionLoopControls.swift:266-285` (`TitheSlideToCommit`) and `:360-373`
  (`TitheKnobConfirm`) have the identical shape: `DragGesture` only, `.isButton` trait, no
  `.accessibilityAction`. `commitReview`'s "Slide to commit" is therefore unreachable.
* Secondary: announcing a drag-only control with `.isButton` is misleading semantics
  regardless — the trait promises an activation the control does not implement.

*Failure scenario:* a VoiceOver member cannot end a session early and cannot delete their
account. **verified-in-code.**

### **[MEDIUM M-1] Reduce Motion is honoured at 8 of 11 animation sites**
CLAUDE.md: "wrap imperative animation in `TitheAnimation.motion(_:reduceMotion:)`."
`TitheAnimation.motion` is `reduceMotion ? nil : base` (`TitheDesignSystem.swift:2302-2304`).

Honoured (6 via `.motion`, 1 via an equivalent ternary):
`TitheHoldButton.swift:106,123` · `SessionLoopControls.swift:276,366` ·
`TithePillButton.swift:148` · `SessionLoopContentBlocks.swift:203` ·
`ManifestoScreen.swift:49` (`reduceMotion ? nil : .easeOut(...)` — correct, but hand-rolled
rather than the named helper).

**Not honoured — three sites:**
* `SignInScreen.swift:88` — `.animation(.easeOut(duration: 0.22), value: view)`, unguarded.
* `PermissionsScreen.swift:105` — `.animation(.easeOut(duration: 0.44), value: step)`,
  unguarded **and 440ms exceeds the 140–420ms ceiling** in the Animation Rules.
* `TitheTermsSheet.swift:94` — `.animation(TitheAnimation.standard, value:)`.
  `TitheAnimation.standard` is a plain `Animation` (`TitheDesignSystem.swift:2261`), not the
  reduce-motion-aware helper, so the sheet animates regardless of the setting.

### Clean on this dimension
**Reduce Transparency is correctly honoured** on the blurred tab bar:
`TitheTabBar.swift:229-240` branches to an opaque `standardBackgroundBase(for: surface)`
when `@Environment(\.accessibilityReduceTransparency)` is on, and only otherwise stacks
`Rectangle().fill(.ultraThinMaterial)` under the tint. It is pinned by
`TithePrimitivesPinTests.testTabBarStandardBackgroundCarriesBlurUnlessReduceTransparency`
with a run-and-reverted mutant on record (`e80e21e`). *verified-in-code.*

Back buttons, close buttons, path selectors, steppers, and the Manifesto beat rail all carry
`accessibilityLabel`s; selection state is exposed via `.accessibilityAddTraits(.isSelected)`
on the four selectable row types; decorative marks are `.accessibilityHidden(true)`.

---

## 7 · Code quality

### **[MEDIUM M-10] Six files exceed the repo's own 800-line maximum**

| file | lines |
|---|---|
| `Tithe/Design/TitheDesignSystem.swift` | **2,799** |
| `TitheTests/WorthyHabitsPinTests.swift` | **1,497** |
| `Tithe/Screens/Redesign/HabitsScreens.swift` | **1,263** |
| `Tithe/Components/Redesign/HabitsContentBlocks.swift` | **947** |
| `Tithe/Screens/Redesign/ClarityScreen.swift` | **826** |
| `Tithe/Screens/Redesign/HomeScreen.swift` | **814** |

`rules/ecc/common/coding-style.md`: "200-400 lines typical, **800 max**". The branch also
ships a `PreToolUse` guard recommendation that blocks writes over 800 lines. `HabitsScreens`
and `HabitsContentBlocks` between them are 2,210 lines for one section.

### Functions
Exactly **one** non-view-body function exceeds 50 lines: `DebugScreenRouter.resolve` at
`DebugScreenRouter.swift:206`, **205 lines**. It is a 99-case `switch` with no `default:`
(exhaustive by construction, which is the point — the `default:` arm was deliberately
removed in Phase 10), DEBUG-only, and mechanically uniform. Acceptable; naming it for the
record. **[LOW L-5]** Twenty view bodies exceed 50 lines, led by
`DebugScreenRouter.swift:412` (264, the 99-arm `@ViewBuilder`) and `HomeScreen.swift:52`
(143) — expected for SwiftUI and not flagged.

### Custom `Layout` conformances — three, one well justified
* **`HabitsFlexColumn`** (`HabitsContentBlocks.swift:879`) — **justified and pinned.** It
  implements CSS flex semantics SwiftUI's stacks cannot express: positive free space goes to
  `margin-top:auto` items, negative free space is taken back from spacers *in proportion to
  their base*, and **content never shrinks**. The header records the measurement it was
  built from (`reference/habView.png`: five 86pt spacers → ≈21.5pt, habit-row pitch
  unchanged at 68pt). The whole rule is extracted into a pure
  `static func resolvedHeights(roles:natural:containerHeight:)` precisely so it can be
  pinned without a view tree, and `WorthyHabitsPinTests.swift:527,539,547` exercises the
  tight / crushed / loose cases. This is the right way to do it.
* **`HabitsFlowLayout`** (`HabitsContentBlocks.swift:516`) and **`FocusScrollColumn`**
  (`ClarityScreen.swift:791`) carry **no pin at all**. **[LOW L-7]**

### Other
* No `print(`, no TODO/FIXME, one guarded force-unwrap (see §2).
* Duplication: the test-helper duplication in §4 (L-6); and the `Metrics` scaffolding
  (`contentTop` / `gutter` / `contentBottom`) is re-declared per screen file rather than
  inherited from `TitheGroundScreen` (M-8).

---

## 8 · Residual risk register — the 24 over-gate screens

Two things must be said before the classes.

**First: the gate has moved, and the matrix records both numbers.** The design drop's own
published gate (`05-VISUAL-VERIFICATION §1`) is **< 1.0% text / < 2.0% photo**. FD-11
relaxed it to **2.5 / 4.5**. Against FD-11, 75 of 99 pass. **Against the handoff's own
threshold, 16 of 99 pass**, and `compare.mjs` itself prints
"⚠ band-attribution REQUIRED (FD-11) — diff exceeds 1.0%" on **92 of 99 rows**. That is not
a criticism of the relaxation — the founder made it on 2026-09-03 with reasons — but the
program's headline number is "75 of 99" against a threshold that was widened 2.5×, and any
summary to the founder should carry both.

**Second — and this is the material risk:**

### **[HIGH H-5] Seventeen of the 24 over-gate screens have no surviving band attribution**
FD-11's own rule is that a >1.0% screen is accepted only with its residual band *named*.
The Phase 9a, 9b and 10 reports do that properly for their seven failing nodes
(`clarHabits`, `clarHabitsUnset`, `clarHabitsBound`, `habBind`, `homeActiveBound`, plus the
`obVerified` / `homeUnreadable` Task-0(b) stroke effect). **The reports for Phases 1–8 were
lost with the worktree** — `progress.md` says so explicitly and marks two specific
measurements "NOT RECOVERABLE". Grepping the surviving reports for the other seventeen
failing node ids returns nothing.

So the ledger's class summary — "six the Phase 5 placeholder-photography item, three the
Clarity-family residual, the rest the standing per-glyph and registration residuals" — is a
**reconstruction from commit bodies**, not a citable measurement, for everything before
Phase 9. It should be labelled *asserted-by-others* wherever it is repeated, and H-2 above
is direct evidence that at least one real, fixable, Swift-side defect is hiding inside "the
rest".

### The classes, and where each can be fixed

| class | nodes | fixable where |
|---|---|---|
| **Photography placeholders** | `homeActive` 7.14, `homeActiveBound` 6.98, `obOutstanding` 5.64 (+ `obDayTen` 4.46 and `homeSoon` 4.09 inside gate on the same mechanism) | **Design-side.** Not a Swift defect. `homeActiveBound` is `homeActive`'s residual carried — the 660-770pt band is 13,481px on both nodes to the pixel. Closes when the founder supplies final imagery. |
| **~0.5–1pt registration** ("everything measures high") | contributes to nearly every row; named for `habBind` 3.20 | **Tooling.** Survives the Task-0 crop. The measured shift minimum at +0.5pt is worth ~0.3pp. |
| **Per-glyph rasterisation / set-width** | Clarity family and most text screens | **Tooling.** Phase 9a measured it as 2.1% narrower on one line and 0.4% *wider* on another — it is not a uniform scale, so it cannot be nudged away in Swift. This corrects `4367d5f`'s "uniformly 2.9-3.7% narrower". |
| **Tab-bar floor** | constant **0.53%** on every tab-bar screen | **Tooling/design.** A fixed floor, not a per-screen defect. |
| **Clarity family** | `clarHabits` 3.84, `clarHabitsUnset` 4.43, `clarHabitsBound` 4.01, `clarNormal` 2.55 | **Mixed.** Attributed for the three habits cards (geometry on the reference + shift minimum + tab-bar floor + set-width). `clarNormal` is explicitly recorded as having "no source for a nudge" — genuinely unexplained. |
| **Task 0(b) stroke now registering** | `obVerified` 4.61, `homeUnreadable` 4.45, `manifesto` 2.74 | **Not a regression.** Correcting the outline alpha 0.15→0.40 made these measure *worse* (4.56→4.61, 4.40→4.45, 2.71→2.74) while direct ink sampling proves the fix right. Accept and record. |
| **OTHER — genuinely unattributed, Swift-side** | `charityPicker` 8.09 (M-11 + H-2), `appSelection` 3.37 (H-2), and every `TitheOnboardingSpineChrome` screen (H-2) | **Swift.** Fixable today. |
| **Unknown** | `homeEmpty` 4.99, `linkConsent` 4.27, `amountFuture` 4.18, `amountCause` 4.21, `fitTarget` 3.78, `commitUnlock` 3.68, `paywall` 3.59, `sessionSetup` / `sessionSetupDark` 3.58, `linkChoose` 2.93, `commitPaths` 2.83, `commitReview` 2.78, `fulfill` 2.50 | **Unknown — must be re-measured.** H-5. |

One reference is known-stale and one already fixed: `reference/habHold.png` predated FD-5
and cost 1.81pp until `d17c2e8` regenerated it (3.68 → 1.87). That is the pattern to look
for in the seventeen unknowns.

---

## What a follow-up round must do, in order

1. **Give `TitheHoldButton`, `TitheSlideToCommit` and `TitheKnobConfirm` an
   `.accessibilityAction`** (and drop or correct the `.isButton` trait). H-1. Highest
   priority: it is the destructive and money-adjacent controls, and it is a ten-line fix.
2. **Replace `chevron.left` with the markup's Lucide `arrow-left`** in
   `OnboardingContentBlocks.swift:101`, port it as a shape the way `TitheTabGlyph` ported the
   tab glyphs, add a pin on the symbol, and re-measure the 23 affected screens. H-2. Expect
   `charityPicker` and `appSelection` to move materially.
3. **Fix Dynamic Type.** Give the tab bar `minimumScaleFactor` / `lineLimit(1)` or a
   size-category-driven label drop; make the Home/TabSurface family's `402pt` a *maximum*
   rather than a fixed width. Then re-run the L/XL/AX5 sweep across all 99, not 10. H-3.
4. **Add byte-verbatim copy pins for the eleven Home states.** H-4.
5. **Re-measure and band-attribute the seventeen unknown over-gate screens**, and label the
   reconstructed class summary *asserted-by-others* wherever it is repeated. H-5.
6. Re-aim `WorthyHabitsPinTests:1024` at the two router resolutions and delete the tautology
   at `:1306`. M-6.
7. Wrap the three unguarded animations in `TitheAnimation.motion(_:reduceMotion:)` and bring
   `PermissionsScreen`'s 440ms inside the 420ms ceiling. M-1.
8. **Write the program-wide design linter** the process has been assuming exists: one script
   over `Screens/Redesign` + `Components/Redesign` + `Debug` for `Color(hex:`, `Font.custom`
   with an off-table size, `.system(size:` not on `Image(systemName:)`, `.textCase(.uppercase)`
   outside `TitheMicroLabel`, `.shadow(` outside the deck card, and tap targets < 44 — wired
   into `ship-check.sh`. It would have caught M-2, M-3, M-4, M-9 and M-12 as they landed. M-7.
9. Resolve the `charityPicker` CTA state against the reference. M-11.
10. Correct `CLAUDE.md`'s sanctioned-shadow line from "the Shield panel" to the exit-deck
    card, citing `00-SHELL.md:152`. M-9. (Rubric fix — do it before the next reviewer.)
11. Split the six over-800-line files. M-10.
12. Extract the duplicated test `sourceFile`/`codeOnly` helpers into one shared fixture. L-6.

---

## Three questions for the founder before integration

1. **Photography.** Three screens are over gate purely on placeholder imagery
   (`homeActive` 7.14, `homeActiveBound` 6.98, `obOutstanding` 5.64) and three more sit just
   inside it on the same mechanism (`obDayTen` 4.46, `homeSoon` 4.09, `homeReclaimed` 2.56 —
   all against a 4.5 photo bound). No amount of Swift closes any of the six.
   **When does final photography land, and should these six be re-baselined against the
   placeholder in the meantime so a real regression there is still visible?** Related, and
   still open from Phase 9: the **photo-tier list** — `shieldConfirm`, `conseqConfirm`,
   `commitPaths` and `commitReview` sit on photography but are scored at the text tier
   (2.5), and three of those four are in the failing 24. That list is FD-11 territory and
   the lane was told not to change it.

2. **`setData`'s four storage claims.** `setData` renders "Never leaves your iPhone" /
   "So your record survives a new phone" / "Balances and transfers in, nothing out" /
   "Steps and workouts, read when a Tithe is carried". These are reproduced verbatim from
   the prototype and are **NOT-YET-CHECKED** against the shipping services — this lane is
   forbidden to read them. They are privacy representations on a "Your Data" screen and will
   be read as commitments. **Who verifies each of the four against the real
   Plaid/Dwolla/HealthKit/Firestore behaviour before this screen ships, and what happens to
   the copy if one is wrong?**

3. **The gate the program should be judged against.** 75 of 99 pass FD-11 (2.5 / 4.5);
   **16 of 99** pass the handoff's own published gate (1.0 / 2.0), and the tool prints a
   band-attribution requirement on 92 of 99 rows. Seventeen of the 24 failures have no
   surviving attribution because the pre-Phase-9 reports were lost. **Is FD-11 the standing
   gate for sign-off, or a working tolerance during the build — and do you want the
   seventeen unknowns re-measured before the branch is called complete, or accepted on the
   reconstructed class summary?**

---

*Method note.* Every number in this document was produced in this session on the tree at
`ed2ab50`: one full suite run (`review-suite.xcresult`), one `compare.mjs --all` over the
existing shots, 30 fresh Dynamic Type captures from a signed build, a string-extraction diff
against the prototype corpus, a 60-site `ForEach` identity audit, and 20 side-by-sides read
by eye. Claims taken from the phase reports rather than measured are labelled
*asserted-by-others* at the point of use. Nothing in the tree was modified except the two
files this review was asked to write.
