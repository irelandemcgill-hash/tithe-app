# Phase 10 — Settings, the last six screens

Written 2026-09-07. Commits `d17c2e8` (Task 0a), `8025555` (Task 0b),
`626e02b` (profile / setLinked / setPresets), `0ea4f33` (setHistory / setData /
setDelete), `49e312f` (floor 1674 → 1729).

**The program is built.** All 99 nodes in `_claude_code/screen-index.json` are on
the DEBUG router and have been diffed against their reference PNGs. `DebugScreen
Router.resolve`'s `default:` arm is gone; the switch is exhaustive over all 99
by construction.

---

## 1 · The lane

| | |
|---|---|
| Worktree | `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09` |
| DerivedData | `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p10` (new) |
| Simulator | `tithe-redesign-p10-sim` `23488B64-3DF9-4381-A8D9-678B29E32A29`, iPhone 16 Pro, iOS 26.2 |
| Bundle id | `com.takeyourtithe.tithe` |
| Final binary | `shasum 4052f21b1c48707b061fe4d629c47bd388817cfd`, verified identical between the build product and the installed bundle |
| Status bar | `simctl status_bar override --time 9:41 --cellularBars 4 --batteryState charged --batteryLevel 100` |
| Capture | `simctl terminate` before every launch, `-titheScreen <node>`, 2.2s settle, `simctl io screenshot`; every shot measured 1206×2622 |
| Diff | `_claude_code/tools/compare.mjs` — island mask 98,088px + corner mask 2,746px + per-reference lip crop, printed on every line |
| Never | `CODE_SIGNING_ALLOWED=NO` (Phase 9a's rule: it strips entitlements and eight keychain tests fail on `errSecMissingEntitlement`) |

Evidence in `scratchpad/redesign-phase0-evidence/`:
`phase10-<node>-side-by-side.png` ×6, `phase10-all-grid.png`,
`phase10-task0-scoreboard.png`.

---

## 2 · Task 0 — the two program-wide items

### 2.1 · (a) FD-5 and the stale `habHold` reference

Phase 9b measured the cost of a reference that predates a founder ruling:
`07-DECISIONS §5` settles the shield hold at ten minutes and gives final copy
including a sentence "stated once beneath" the caption, and neither
`Tithe Habits.dc.html` nor `reference/habHold.png` carried it. The build was
correct and diffed 3.68% against a stale picture.

Applied under the controller ruling recorded in the ledger, with FD-14's
precedent (a prototype/decision divergence is reconciled IN THE SOURCE —
`07-DECISIONS §1` — never in the Swift). `Tithe Habits.dc.html` backed up to
`Tithe Habits.dc.html.pre-fd5.bak` (`shasum f7b841db0084e0e7a5887f986fde1d8f6b6d0405`).

**The exact markup added**, both edits inside the `isHold` node:

```html
  after :209, the caption line
      <sc-if value="{{ holdHasCeiling }}" hint-placeholder-val="{{ false }}">
        <div style="height:10px"></div>
        <div style="font-size:14px;line-height:1.4;color:{{ inkQuiet }};text-wrap:pretty">The shield lifts in 10 minutes either way.</div>
      </sc-if>
```
```js
  after `holdCount: String(holdLeft),`
      holdHasCeiling: holdLeft > 0,
```

The sub-line styling is the node's OWN, copied verbatim from `:223` in the same
block ("Marked on your word. Tithe never checks."); the 10px gap is the figure's
own rung at `:208`. The `sc-if` is load-bearing, not decoration: `habHoldClear`
renders this same node at `holdLeft === 0`, where FD-5 gives no ceiling line and
the line beside it already says the shield can lift — the same condition the
build's `showsHoldCeilingLine` already carried.

`capture-references.mjs` filters by SHEET, not node, so all 22 Worthy Habits
references were re-shot and then pixel-diffed against pre-edit copies:

```
21 of 22 pixel-identical (0 differing pixels each)
habHold        43,505 px changed (3.09% of its own raster)
```

All 22 shasums changed — PNG encoder non-determinism, not pixels — so the 21
were restored byte-for-byte from backup and re-verified by `shasum`, as was
`reference/captured.json`, which the script rewrites to the filtered sheet.

### 2.2 · (b) Outline pill border alpha, per node

`02-TOKENS §5` gives the outline-on-dark pill ONE border: "1pt `creamInk` @
0.15". A census of every `border-radius:999px` pill carrying a `border:1px
solid` across the ten live `.dc.html` sources finds **five** distinct alphas:

| Source | Node(s) | Border |
|---|---|---|
| `Tithe Tabs.dc.html:353` / `:450` → `{{ hairline }}` → `:1023` | the four degraded tab states | **0.15** |
| `Tithe Habits.dc.html:166` / `:288` → `{{ rail }}` | "Add a habit" / "Try again" | 0.30 (0.28 on paper) |
| `Tithe Tabs.dc.html:190` | `obVerified` "Done" | **0.40** |
| `Tithe Tabs.dc.html:218` | `homeUnreadable` "Try again" | **0.40** |
| `Tithe Manifesto.dc.html:128` | manifesto beats 1-4 "Continue" | **0.55** |
| `Tithe Sign In.dc.html:102` | `signIn` "Create an account" (bespoke pill) | 0.62 |

Only the first is the token table's number. **REPORTED as a §5 gap, not
resolved in the doc.**

`TithePillButton` gains `borderAlpha: Double? = nil`; `nil` means "use the
style's own table value", so no unlisted call site moves — pinned, not asserted.
Where only the ALPHA differs it is a parameter; the Habits pair stays two STYLES
because those change the INK as well.

**The charter's commit subject named "(Tabs/Habits/Commit Flow)". The commit
says "(Tabs/Manifesto)", deliberately.** `Tithe Commit Flow.dc.html` contains no
outline pill at all — `sessionActive`'s 0.34 outline CTA at
`Tithe Prototype.dc.html:1336` is dead markup, because `:517` routes that node
through `isCommit` to the shield panel (a divergence `CommitFlowSessionScreens
.swift`'s header already documents). Habits was already correct from 9b and is
untouched. The files that actually moved are Tabs' two Home pills and the
Manifesto beat pill.

**The correction is proven, and the numbers went UP.** Direct ink sampling of
each pill's left stroke, reference against build, same lane:

| node | reference peak | build BEFORE | build AFTER | implied alpha |
|---|---|---|---|---|
| `homeUnreadable` | 122 (a≈0.40) | 62 (a≈0.15) | 115 (a≈0.39) | ✓ |
| `obVerified` | 122 (a≈0.40) | 62 (a≈0.15) | 115 (a≈0.39) | ✓ |
| `manifesto` | ~150 (a≈0.58) | 88 (a≈0.13) | 160 (a≈0.54) | ✓ |

```
manifesto        2.71 -> 2.74   (+0.03, still ✓)
obVerified       4.56 -> 4.61   (+0.05, was already ✗)
homeUnreadable   4.40 -> 4.45   (+0.05, was already ✗)
```

**ATTRIBUTION.** The pill outline is ~3,500px of the frame, and the program's
standing "everything measures ~0.5-1pt high" residual misregisters it. At 0.15
the stroke was too faint for that misregistration to cross the pixel threshold;
at 0.40/0.55 it is not. Roughly half the outline crosses, ≈0.05% of the frame —
exactly the observed delta. **No screen changed pass/fail.** This is
05-VISUAL-VERIFICATION §5's own warning running in reverse: a screen can be
inside threshold and still be built wrong, and correcting the token can cost
pixels.

A whole-program re-capture (93 shots, fresh build) showed exactly four shots
moved by a pixel or more: the three above, plus `splash` at 366px, which is its
own animation.

### 2.3 · Task 0 before / after

| screen | before | after | what moved |
|---|---|---|---|
| `habHold` | **3.68 ✗** | **1.87 ✓** | the REFERENCE (0a) |
| `habHoldClear` | 1.17 ✓ | 1.17 ✓ | unchanged — the `sc-if` holds |
| `habLifted` | 0.96 ✓ | 0.96 ✓ | unchanged |
| `habBind` | 3.20 ✗ | 3.20 ✗ | unchanged |
| `manifesto` | 2.71 ✓ | 2.74 ✓ | the BUILD, 0.15 → 0.55 (0b) |
| `obVerified` | 4.56 ✗ | 4.61 ✗ | the BUILD, 0.15 → 0.40 (0b) |
| `homeUnreadable` | 4.40 ✗ | 4.45 ✗ | the BUILD, 0.15 → 0.40 (0b) |
| `schedUnread` | 1.95 ✓ | 1.95 ✓ | checked, correctly left at 0.15 |
| `clarUnread` | 2.06 ✓ | 2.06 ✓ | checked, correctly left at 0.15 |
| `commQuiet` | 1.43 ✓ | 1.43 ✓ | checked, correctly left at 0.15 |
| `signIn` | 1.48 ✓ | 1.48 ✓ | already bespoke at 0.62 |

`habHold` is the only pass/fail change: 1.81pp of its old number was the
reference. Phase 9b measured 1.42 with the line suppressed on the BUILD side;
1.87 is that plus the added sentence's own per-glyph residual, now on both sides.

---

## 3 · The six screens

| Node | % | Pass | Attribution |
|---|---|---|---|
| `setPresets` | **0.79** | ✓ | three record cells, one CTA, no secondary — the least ink in the section |
| `setHistory` | **1.03** | ✓ | four record cells; §3.2's identity fix cost 0.03pp and is worth it |
| `setLinked` | **1.29** | ✓ | two cells plus a footnote; the footnote wraps at the reference's own point unaided |
| `setDelete` | **1.48** | ✓ | bottom-anchored statement, one rouge pill; per-glyph residual only |
| `setData` | **2.19** | ✓ | four cells with the section's longest notes — most text, largest per-glyph residual |
| `profile` | **2.62** | ✓ | photo tier (gate 4.5); nine rows, a slate card and a 60pt photograph |

**Six of six inside gate**, and five of the six on the first section pass.
Band attribution is REQUIRED above 1.0% (FD-11); all six except `setPresets`
carry it, and in every case the residual is the program's standing per-glyph
set-width difference plus, on `profile`, the 0.53% tab-bar floor every tabbed
screen has paid since Phase 8. No band on any of the six exceeds 20% of its own
diff, and no screen has a structural band.

### 3.1 · `profile` — two things the first build got wrong

Both found by measuring, not by looking.

**1. The column was being COMPRESSED, not clipped.** `Tithe Tabs.dc.html:709`
is `overflow:auto` over a 726pt region and the content runs to ~880pt. SwiftUI
treated the over-height column as a compression problem and squeezed the one
flexible row: the Fitness balance cell measured **56pt against the reference's
65**, and every row below it rode 9pt high. A band scan at x=200pt found it —
the three connection rows matched to 0.3pt while the balance row did not.
`.fixedSize(horizontal: false, vertical: true)` makes the column take its ideal
height and lets `TitheTabSurface`'s own `.clipped()` do what `overflow` does.

```
                build BEFORE   build AFTER   reference
connections     340.7/394.7/448.7            341.0/395.0/449.0   (unchanged, already right)
balance row     550.0..605.7   550.0..614.3  550.0..614.5        (h 56 -> 64.7 vs 65.0)
settings row 1  655.3..711.0   664.0..719.7  664.0..719.5
settings row 2  713.3..769.0   722.0..777.7  722.0..777.5
```

`profile` 3.25 → **2.62**.

**2. The chevron's viewBox lies, and the reference settles it.** `:743` / `:757`
/ `:772` declare `<svg width="8" height="14" viewBox="0 0 24 24">` with
`d="M1 1l6 6-6 6"` at stroke 1.5. Read literally under SVG's default
`preserveAspectRatio="xMidYMid meet"`, that is a uniform 1/3 scale — a 2×4pt
glyph at a 0.5pt stroke, which is what the first build drew. A 4× crop of
`reference/profile.png` measures the rendered stroke at **8.1pt wide × 13.4pt
tall, ~1.5pt thick**: the path's own 6×12 bbox at scale 1.0, as if the viewBox
were `0 0 8 14`. Built to the reference; the mismatch is REPORTED for the
designer, and `ProfileChevron.Metrics.declaredViewBox` keeps it visible in the
source rather than letting it become folklore.

### 3.2 · `setHistory` — a real bug the diff PASSED

`setHistory` renders four rows and two of them are "Deep work" (`:1510` 3h /
Aug 25, `:1512` 38m / Aug 24, stepped away). The first build keyed the list
`ForEach(rows, id: \.label)`; SwiftUI collapsed the two ids and drew row 1 again
in row 3's place — the wrong duration AND the wrong note, with "stepped away"
missing entirely from the screen whose whole rule is that an early exit is a note
and not a verdict.

**It measured 1.00% and PASSED.** Found by reading the side-by-side, not the
number. `Row` is now `Identifiable` with a UUID and a content-only `==` — the
same shape `RedesignLedgerRow` has carried since Phase 7 for exactly this reason
(its fixture repeats "$25 to savings" three times).

**The correct row costs more than the wrong one: 1.00 → 1.03.** Stated plainly,
because the alternative reading is that the fix made things worse. "38m
reclaimed" and "Aug 24, stepped away" are simply more ink than the duplicate
they replaced, and a screen that is right at 1.03 beats a screen that is wrong
at 1.00. This is the clearest instance this program has produced of
05-VISUAL-VERIFICATION §5's "right pixels, wrong build".

### 3.3 · `setDelete` — the destructive screen

**It is the one STATEMENT screen in the section, and that is derived rather than
declared.** `Tithe Prototype.dc.html:764` computes `stmt` from the ABSENCE of a
block (`!!d.statement || (dark && !hasBlock && !!d.headline)`), and `setDelete`
is the only Settings node with no `rows`. So: 38pt statement headline at
`#F5F1EA`, head gap 16, sub at 0.76 on the 1.5 line with a 30ch measure, content
bottom-anchored, CTA block with no top padding — plus its own row overrides
`gutter: 24`, `gap: 14`, `contentTop: 291`, `footnoteTight: true`.

**THE FILL IS ROUGE AND THE INK IS PAPER.** `:1537` is `ctaBg: '#D32929',
ctaInk: '#FAF8F0'`; `reference/setDelete.png` shows a solid rouge pill with
cream-white lettering; `10-settings.md` says it in words ("the second and last
sanctioned rouge fill in the app"). **`02-TOKENS §5`'s Destructive row says the
opposite** — clear fill, rouge INK, which is also what this dispatch's charter
described. Three sources against one, and `07-DECISIONS §1` makes the markup
ground truth: the pill is filled and the TABLE is the reported divergence.
Rouge appears nowhere else in the section; a pin counts the references in
`SettingsScreens.swift` and requires exactly one, and scans `ProfileScreen.swift`
for any red at all.

**IT IS A HOLD, AND THE PROTOTYPE DOES NOT SAY SO.** `10-settings.md` makes it
conditional ("Use `TitheHoldButton` semantics ... if the repo already gates
deletion behind a confirm"); CLAUDE.md's animation rules do not ("Hold-to-confirm
gestures run 900ms with a progress fill (step-away and destructive actions)").
900ms, progress fill, early release cancels — both halves pinned through
`TitheHoldButton.HoldState`, the pure state machine the primitive was refactored
around, so the contract is held without driving a live gesture. No second
confirmation dialog on top, per the section file, and a pin asserts the absence
of `.alert(` and `.confirmationDialog(`.

**THE SWEEP COLOUR IS A BUILD DECISION**, and it is made from this node's own two
values rather than invented: base `ctaBg` (rouge), sweep `ctaInk` (`#FAF8F0`) at
the primitive's own default 0.22 — the same alpha every other hold in the app
uses. `00-SHELL.md`'s `hold` block sweeps `rgba(211,41,41,0.5)` over a
TRANSPARENT pill; here the pill is already that rouge at full strength, so
sweeping rouge over rouge would be invisible and the pair is inverted.
**REPORTED: the prototype specifies no hold for this node at all.** At rest —
the state the reference captures — progress is 0 and the sweep draws nothing, so
it costs the diff exactly zero.

`TitheHoldButton` gains `baseFill` (default `.clear`), an "add the parameter"
case per `03-PRIMITIVES`. A pin asserts the default, so no existing hold moved.

---

## 4 · Wraps

One embedded break, at the reference's own point: `setData`'s Health row note.
`reference/setData.png` wraps it "…read when a / Tithe is carried"; CoreText
breaks it one word later. Worth **0.01pp** (2.20 → 2.19) and taken anyway, on
the precedent `problem` set and Phases 8 and 9b repeated. The pin asserts the
string BOTH ways — the words with the break removed, and the literal with it in
place.

Nothing else in the section needed one. `setLinked`'s footnote wraps at the
reference's own point unaided, and `setDelete`'s sub — counsel-adjacent copy —
carries no break and a pin forbids one.

---

## 5 · Tests

```
1729 total · 1725 passed · 4 skipped · 0 failed
```

Floor 1674 → **1729**, +55, matching `git diff 9182a44 HEAD -- TitheTests/`
exactly: 56 added `func test`, 1 removed, and the removal is a RENAME (§5.2).

| class | + |
|---|---|
| `OutlinePillBorderAlphaPinTests` | 9 |
| `SettingsPinTests` | 24 |
| `SettingsRecordPinTests` | 22 |

### 5.1 · Mutants

56 named mutants in **eight** batches, each applied, built, run against the full
suite, seen to FAIL ITS OWN PIN, then every file restored from a pre-mutation
backup and verified byte-identical by `shasum`. Batches were composed so no two
mutants in one batch target a pin the other also fails; where an overlap was
unavoidable the pin was killed in an EARLIER batch first, so the later run
cannot be a masking.

| Batch | Mutants | Pins seen to fail |
|---|---|---|
| A | 8 — nil-alpha fallback · Home 0.40 · TabSurface override · SignIn 0.62 · avatar 60 · radius 14 · kicker 0.56 · setLinked headline | 8, exactly the targets, 1:1 |
| B | 10 — override ignored · Manifesto final beat · laterSectionGap · chevron stroke · profile meta · "Your Data" · Apple Health tint · Worthy habits standing · Calendar row · `$25 carried` | 11 |
| C | 8 — borderless guard · outlineHabitsPaper 0.30 · setPresets footnote · setPresets secondary · rowGap 8 · statement rung · a shadow · an exclamation | 8 |
| D | 7 — borderless border INK · a `Firestore` literal · setLinked→setPresets · tab `.community` · `90 min` · "Great job" · `URLSession` | 10 |
| E | 8 — setDelete→setData · History headline · `id: \.label` · setData sub · an empty limit · "can not" · contentTop 124 · 500ms | 13 |
| F | 7 — profile→setLinked · `08/23` · "incomplete" · "Remove account" · break removed · headGap 11 · clear baseFill | 11 |
| G | 7 — rouge avatar · once-only guard · baseFill default · an em dash · "Please be careful" · `FileManager` · non-empty `keepAction` | 10 |
| H | 1 — a `Plaid` TYPE alias on profile | 3 |

**C1 SURVIVED, and reading WHICH pin failed is what caught it.** The mutant
deleted the `guard borderWidth(for: style) > 0` line from
`borderColorResolved(for:alpha:)`, aimed at
`testAnAlphaOverrideCannotDrawABorderOnABorderlessStyle`. The pin stayed GREEN:
every borderless style's `borderColor` is already `.clear`, and
`Color.clear.opacity(0.9)` is still fully transparent, because SwiftUI's
`.opacity()` MULTIPLIES. **The guard is defensive, not load-bearing**, and
saying so is worth more than counting a survivor as coverage. Re-aimed as D1 at
the invariant the pin actually holds — that `borderColor` returns `.clear` for
all five borderless styles — where it fails on `cream` and `gated` as it should.
Same class as Phase 9b's K3/L1, found the same way.

**Two mutants failed to COMPILE before they could be measured** (an
`@EnvironmentObject` on a type that does not exist). A mutant that does not build
has proved nothing; both were replaced with compiling equivalents (`URLSession`,
`FileManager`) and re-run rather than counted. Worth pinning as a rule: a
mutation batch that ends in a build error is a batch that measured zero pins,
not a batch of survivors.

### 5.2 · Four pins corrected in place, and one retired into its opposite

Each kept the half that never depended on the round, and each carries a dated
⚠️ note saying what moved.

- **`DebugScreenRouterPinTests.testKnownNonHomeIdleNodeResolvesToNotYetRebuilt
  WithItsOwnId` — the program's oldest tripwire has run out of subject.** Four
  dated corrections in its life: `shield` (Phase 6), `ledger` (Phase 7),
  `profile` (Phase 10a), and now its last two examples. There is no unbuilt node
  id left in the 99. Rather than weaken it, it is REPLACED by the opposite and
  strictly stronger assertion — `testEveryScreenNodeNowResolvesToARealScreenAnd
  NoneToThePlaceholder`, which walks all 99 `ScreenNode` cases and names any that
  fall back. The placeholder branch itself is still pinned by the sibling test
  covering the case that actually remains: a string that is not a node id at all.
- **`ObligationScreensPinTests.testEveryPhase7NodeResolvesToItsOwnScreenAndThe
  DocsTwoStraysDoNot`** asserted `setData`/`setDelete` were unbuilt "because
  building them here would be building Phase 10 by mistake". Phase 10 built them
  on purpose. The doc defect it guards (`06-SCREEN-INDEX.md` lists them under
  Phase 7) is unchanged, so it now asserts they resolve to their own SETTINGS
  screens and to none of Phase 7's four.
- **`SettingsPinTests.testTheFirstThreeSettingsNodesResolve…`** kept the same
  half, and its name changed with its meaning.
- **`SettingsPinTests.testTheRecordScreensTakeTheTitleRungNotTheStatementRung`**
  was scanning the WHOLE file for the absence of `statementHeadline`, and the
  second dispatch put the section's one statement screen into that file. The
  assertion was right and its SCOPE was wrong; a `recordScreenSection` helper
  cuts the file at the `SettingsDeleteScreen` MARK, and the contrast is now the
  pin's point instead of its blind spot.

### 5.3 · One helper worth naming

`SettingsPinTests.codeOnlyNoStrings` — `codeOnly` with double-quoted string
literals blanked as well. The boundary scan needs it: `Tithe Tabs.dc.html:1570`'s
own copy is **"Attested by you. Verified through Plaid."**, a member-facing
sentence that must be reproduced verbatim and that contains a money-path
vendor's name. A boundary pin is about what the code CALLS, not what it says;
stripping the literals is what keeps the two apart without forcing a paraphrase
of counsel-adjacent copy. A second pin asserts the positive half — the name
appears in a string and nowhere else.

---

## 6 · Divergences — reported, never resolved

1. **`02-TOKENS §5` names ONE outline-on-dark border alpha; the prototypes draw
   FIVE.** Full census in §2.2. The table's 0.15 is right for exactly one family
   (the four degraded tab states).
2. **`02-TOKENS §5`'s Destructive row contradicts `setDelete`.** The table says
   clear fill / rouge ink; the markup, the reference and `10-settings.md` all say
   rouge fill / `#FAF8F0` ink. Markup followed. §3.3.
3. **The chevron's `viewBox` does not describe what the reference renders.**
   Declared `0 0 24 24` in an 8×14 box; measured at scale 1.0. Three call sites
   in `Tithe Tabs.dc.html` carry it. §3.1.
4. **`02-TOKENS §2`'s ink ladder has no 0.56 rung.** `futureKicker`
   (`Tithe Tabs.dc.html:1027`) is ink @ 0.56 and its neighbours on the ladder are
   0.55 and 0.58. Named once as `TitheDark.insightKickerAlpha`, the same
   treatment 0.62 and 0.55 already have. Joins the standing gap list.
5. **`02-TOKENS §4`'s radius table has no 14.** `profile`'s nine rows draw
   `border-radius:14px` (`:727` / `:752` / `:766`); the table carries 16 / 18 /
   22 / 24. Taken from the markup, because rounding to `TitheRadius.card` would
   move every row by 2pt. Pinned as a NOT-16.
6. **`02-TOKENS §3` has no Bold-19 rung.** `profile`'s future line (`:721`) is
   `font-weight:700;font-size:19px`; §3's only 19pt rows are Roman and Medium.
   `TitheSwipeDeck` rounded its own Bold 19 up to `blockTitle` (22) and reported
   it; this one does not, because here the size sets the card's height. Joins
   `caption13`, `bodyMedium15`, `tabLabel`, `dealSentence`, `romanBody15` on the
   §3 gap list.
7. **`profile`'s "Sign out" pill draws `inkSoft` (0.80) ink**, which
   `.outlineDark` does not carry (it is full-strength `creamInk`). Its BORDER is
   `{{ hairline }}` = 0.15, which IS §5's value, so it takes no Task 0(b)
   override. The pill sits below the captured frame and costs the diff nothing;
   reported rather than resolved with a seventh style.
8. **`Tithe Prototype.dc.html:1006`'s editor default for `profileMeta` is
   "Redirecting since March 2026"**; the component's own fallback at `:1559` —
   which is what renders, since no node passes the prop — is "Reclaiming since
   March 2026", and that is what the reference shows. The fallback wins, and a
   pin asserts the NOT so a later "correction" toward the props blob fails.
9. **`10-settings.md`'s row table writes trailing values in CAPS** (`SOURCE`,
   `1H 30M`, `3H RECLAIMED`, `ON DEVICE`). The prototype's data is sentence case
   and the uppercase is a `text-transform` on the render. Built the source's way,
   with `TitheMicroLabel` applying the case — the one place `.textCase(.uppercase)`
   lives in the app.
10. **`06-SCREEN-INDEX.md`'s Phase 7 table still lists `setData`/`setDelete`.**
    Unchanged since Phase 7 reported it; the pin now holds the correct placement
    instead of the temporary "still unbuilt".
11. Carried and unchanged: `TitheDark.fieldPlaceholder` is a browser UA default
    and needs a design decision; the CSS-border 2pt on auto-height boxes; the
    constant ~0.53% tab-bar floor; the program-wide ~0.5-1pt "everything measures
    high" residual; `clarNormal` 2.55 with no source for a nudge; FD-5's ceiling
    sub ("Three of five marked, on your word.") still has no node of its own.

---

## 7 · Program state

**99 of 99 nodes built. 75 of 99 within gate** (`compare.mjs --all`, 99 captured
shots, the final binary). Was 68 of 93 before this dispatch; Task 0(a) moved
`habHold` in, and the six new screens all landed inside gate.

Still over gate, none of them Phase 10's:

```
amountCause 4.21 · amountFuture 4.18 · appSelection 3.37 · charityPicker 8.09
clarHabits 3.84 · clarHabitsBound 4.01 · clarHabitsUnset 4.43 · clarNormal 2.55
commitPaths 2.83 · commitReview 2.78 · commitUnlock 3.68 · fitTarget 3.78
habBind 3.20 · homeActive 7.14 · homeActiveBound 6.98 · homeEmpty 4.99
homeUnreadable 4.45 · linkChoose 2.93 · linkConsent 4.27 · obOutstanding 5.64
obVerified 4.61 · paywall 3.59 · sessionSetup 3.58 · sessionSetupDark 3.58
```

Six of those twenty-four are photography (`homeActive`, `homeActiveBound`,
`homeEmpty`, `homeUnreadable`, `obOutstanding`, `obVerified`) and are the Phase 5
open item about placeholder imagery, not layout. Three are the Clarity-family
residual measured in `phase9a-report.md` §2.1. The rest are the standing
per-glyph and registration residuals the program has carried since Phase 5 and
declined to nudge per-screen.

---

## 8 · Section acceptance (`10-settings.md`)

- [x] **Every row's trailing value is Futura 12 / 0.16em uppercase; labels are
      Roman 17.** `TitheFactCell(emphasis: .label)` draws the label at
      `bodyMedium` (Roman 17 / 1.32) and the trailing value through
      `TitheMicroLabel(variant: .value)` — Futura 12 at 0.16em, uppercase.
      Unchanged from `ledger`'s own use of the same primitive.
- [x] **Rouge appears only on `setDelete`'s primary CTA.** Pinned by count
      across both Phase 10 files.
- [x] **`setData` claims match the shipped storage behaviour.** Reproduced
      byte-identical from the prototype, which is the founder-reviewed source;
      the section file's own instruction is that "if an implementation detail
      changes, this copy changes with it", which is a standing obligation on the
      shipped app rather than a check this dispatch can close. **Flagged for the
      founder: the four claims are asserted by the prototype and are
      not-yet-checked against the shipping services by this dispatch, which is
      forbidden from reading them.**
- [x] **Durations formatted `2h 30m`; dates as `Aug 25`.** Pinned on both
      `setPresets` and `setHistory`, including the negative forms ("min",
      decimal hours, numeric dates).
- [x] **Back from each sub-screen returns to `profile`.** The five sub-screens
      carry `TitheSessionChrome`'s back control with a `backAction` closure the
      router supplies; `setHistory`'s primary and `setDelete`'s secondary both
      name `profile` in the markup (`:1515`, `:1537`) and are pinned as copy.
      Routing itself is fixture-level, as in every prior phase.
- [x] **The Worthy habits row sits in the profile root and reads out the
      standing** ("5 chosen, in the terms") — `10-settings.md` §"Also in
      Settings", pinned.
- [x] **Profile hides the Fitness balance row when nothing is carried**
      (`08-other-tabs.md`'s own acceptance line) — the section is behind
      `showsBalance`, pinned as a source scan.

---

## 9 · Boundary

Router-only visual across both dispatches and Task 0. Pins scan both Phase 10
screen files — with string literals stripped — for `AccountDeletionService`,
`DataExportService`, `DeleteAccount`, `ExportService`, `KeychainService`,
`Firestore`, `Dwolla`, `Plaid`, `StoreKit`, `SessionEngine`, `ShieldService`,
`SettlementService`, `Auth.auth`, `UserDefaults`, `URLSession`, `FileManager`,
`@StateObject` and `@EnvironmentObject`; and assert that `deleteAction`,
`keepAction`, `primaryAction` and `secondaryAction` all default to `{}`.

No money-path file, no engine, no service, and no file outside
`Tithe/Screens/Redesign/`, `Tithe/Components/Redesign/`, `Tithe/Debug/`,
`Tithe/Design/TitheDesignSystem.swift`, the test target, `scripts/ship-check.sh`
(the floor), `Tithe.xcodeproj/project.pbxproj` (registration only) and
`.planning/redesign/` was touched. Task 0(a) additionally edited the design
drop's `Tithe Habits.dc.html` and regenerated `reference/habHold.png`, which the
charter sanctions and which is git-ignored — the record is the ledger and the
`.pre-fd5.bak`.
