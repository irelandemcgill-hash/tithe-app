# Glyph-metrics + accessibility-corpus round, `redesign-2026-09`

Work order: the polish round's own open list (`polish-round-report.md` §6, items 3, 4 and 5),
read at `83167a9`. Written incrementally, one section per unit, as each is verified. Every
number is produced in this session unless labelled *asserted-by-others*.

## Lane

| thing | value |
|---|---|
| worktree | `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09` |
| base | `83167a9` (the ledger commit after `78f04bd`) |
| DerivedData | `~/Library/Developer/Xcode/DerivedData/tithe-redesign-polish` (reused) |
| simulator | `tithe-redesign-p10-sim` `23488B64-3DF9-4381-A8D9-678B29E32A29` (iPhone 16 Pro, iOS 26.2), booted, reused |
| bundle id | `com.takeyourtithe.tithe` |
| gate | FD-11 with FD-16's tier list — photo <= 4.5%, text <= 2.5%; band attribution above 1.0% |
| suite floor at entry | `MIN_IOS_TESTS=1773` |

**The entry state was reproduced before anything was changed.** The lane's existing build
product (`Tithe.app/Tithe` `shasum 1466dd15dd0240475de5d93e7513369fe867641a` — the polish
round's own final binary) was reinstalled, the status bar overridden to the documented values,
`simctl terminate` run before every launch, and the seven nodes this round touches captured
into `build/shots-glyph-before/`. Against the committed `build/shots/`:

```
manifesto 0 · shieldConfirm 0 · commitPaths 0 · commitReview 0
commitUnlock 0 · linkConsent 0 · permissions 0        differing pixels
```

All seven passed `p9-landmark.mjs` (real screens, not springboard PNGs).

---

## 1 · Glyph metrics — the polish round's §1 residual, CLOSED

### What each site's markup actually says, read at the line before anything was ported

| Swift site | node | markup | shape | size | stroke | ink |
|---|---|---|---|---|---|---|
| `ManifestoScreen.swift:123` | `manifesto` | `Tithe Manifesto.dc.html:49` (button `:48`) | `m15 18-6-6 6-6` | 19 | 1.6 | `#EDE7D3`, `opacity:{{ prevOpacity }}` (`:121` — `0` at beat 0, else `0.72`) |
| `ShieldPhaseScreens.swift:116` | `shieldConfirm` | `Tithe Shield.dc.html:110` (button `:109`) | `M15 18l-6-6 6-6` | 20 | 1.6 | `rgba(245,241,234,0.82)` |
| `CommitFlowSessionScreens.swift:59` | `commitPaths` | `Tithe Commit Flow.dc.html:146` (button `:145`) | `M15 18l-6-6 6-6` | 20 | 1.6 | `rgba(245,241,234,0.82)` |
| `CommitFlowSessionScreens.swift:250` | `commitReview` | `Tithe Commit Flow.dc.html:172` (button `:171`) | `M15 18l-6-6 6-6` | 20 | 1.6 | `rgba(245,241,234,0.82)` |
| `CommitFlowSessionScreens.swift:488` | `commitUnlock` | `Tithe Commit Flow.dc.html:240` (button `:239`) | `M15 18l-6-6 6-6` | 20 | 1.6 | `rgba(245,241,234,0.82)` |
| `LinkConsentScreen.swift:127` | `linkConsent` | `Tithe Link Account.dc.html:41` (button `:40`) | `M15 18l-6-6 6-6` | 19 | 1.7 | `{{ ink }}` = `#F5F1EA` (`:118`, dark ground) |
| `PermissionsScreen.swift:146` | `permissions` | `Tithe Permissions.dc.html:42` (button `:39`) | `M5 12h14M13 6l6 6-6 6` | 17 | 1.7 | `currentColor` = `{{ inkMuted }}` |

Every one carries `viewBox="0 0 24 24"`, `fill="none"`, `stroke="currentColor"`,
`stroke-linecap="round"`, `stroke-linejoin="round"`. **The stroke width is not one number**:
1.6 on the four session/statement chevrons, 1.7 on `linkConsent` and `permissions`. That is why
the ported view takes it as a per-site parameter rather than a constant.

### What changed

`Tithe/Components/Redesign/TitheArrowGlyph.swift` gains:

* `TitheArrowGlyph.ChevronLeft` — `M15 18l-6-6 6-6` in the SVG's own 0–24 space, scaled by
  `rect.width / 24`, exactly the way `Left` and `TitheTabGlyph` are written. **No shaft**: it
  spans 6 viewBox units where the arrow spans 14, and that single fact is the pin.
* `TitheArrowGlyph.Right` — `M5 12h14M13 6l6 6-6 6`, `Left` mirrored, head at the far end.
* `strokeStyle(forGlyphSize:strokeWidthInViewBox:)`; the existing one-argument form still
  resolves 1.7, so the H-2 sites are byte-unchanged.
* `TitheChevronBackGlyph` and `TitheForwardGlyph` — views, not bare shapes, for the reason
  `TitheBackGlyph`'s own doc comment gives: the defect was a per-call-site choice of symbol.

Seven call sites now draw them at their own source's size, stroke width and ink. Each carries
the `.dc.html` line it was read at, in a comment at the site.

### Measured — ink bounding box, in points

`zzg-probe.mjs` (a new absolute-luminance-threshold probe; `zz-glyphmeasure.mjs`'s
median-ground heuristic mis-grounds where the glyph is absent or the ground is a gradient,
which is exactly what two of these seven nodes turn out to be). Reference at 2x, build at 3x,
same threshold per node.

| node | reference | build BEFORE | build AFTER | source's own geometry |
|---|---|---|---|---|
| `shieldConfirm` | **6.00 x 11.00** @ (41.00, 141.00) | 9.67 x 17.00 | **6.00 x 11.33** @ (41.00, 139.00) | 6.33 x 11.33 |
| `commitPaths` | **6.00 x 11.00** @ (32.00, 81.00) | 9.67 x 17.00 | **6.00 x 11.33** @ (32.00, 79.00) | 6.33 x 11.33 |
| `commitReview` | **6.00 x 11.00** @ (37.00, 89.00) | 9.67 x 17.00 | **6.00 x 11.33** @ (37.00, 87.00) | 6.33 x 11.33 |
| `commitUnlock` | **6.00 x 11.00** @ (37.00, 89.00) | 9.67 x 17.00 | **6.00 x 11.33** @ (37.00, 87.00) | 6.33 x 11.33 |
| `linkConsent` | **6.00 x 11.00** @ (34.50, 89.50) | 8.00 x 14.33 @ (32.67, 26.17) | **6.33 x 11.00** @ (34.17, 26.17) | 6.10 x 10.85 |
| `manifesto` | **no ink** (see below) | 9.67 x 17.00 @ (38.83, 88.17) | **5.67 x 10.33** @ (40.17, 88.17) | 6.02 x 10.77 |
| `permissions` "Later" | **not drawn at the captured step** | 13.67 x 11.00 @ (365.17, 88.17) | **11.00 x 9.67** @ (365.50, 88.17) | 11.12 x 9.70 |

Width matches the reference **to the hundredth of a point** on the four commit/shield chevrons
and to a third of a point on `linkConsent`. The residual third of a point of height is the 3x
capture of a round-capped stroke read against a 2x reference — the same residual H-2's own
table records (it measured 13.00 x 11.33 against a 13.00 x 11.00 reference).

Two honest asterisks:

* `manifesto`'s after-box (5.67 x 10.33) is *smaller* than its source geometry because the ink
  is at 0.72 alpha, so its anti-aliased edge falls below the same absolute threshold the other
  rows use. The before-box was measured at full-opacity white, which is itself the defect.
* `permissions` captures step 1 (`PermissionsScreen.swift:61` starts at `.screenTime`), where
  neither chrome control is drawn — `showsLater` is `step != .screenTime && step != .done`
  (`:163`). Both rows were measured by driving the screen: launched `-titheScreen permissions`,
  tapped "Connect Screen Time" at (201, 746) to reach `.notifications`, and measured there. The
  "before" row required a build with only that hunk reverted; the file was restored afterwards
  and `shasum`-verified (`3fd8788774d138d62f70af8e7e091e06e5579b14`).

The back arrow on the same driven screen measures **13.33 x 11.33** — the polish round's own
recorded value for the H-2 port, reproduced here unchanged.

### Whole-programme pixel check

All 99 nodes re-captured from the final build (`Tithe.app/Tithe`
`shasum 4c128c6a12dd353c0af0e944438e07f698e0216a`), all 99 passing `p9-landmark.mjs`, diffed
against the entry set:

```
92 of 99 nodes: 0 differing pixels
commitPaths   457 px (0.0145%)   commitReview  560 px (0.0177%)
commitUnlock  561 px (0.0177%)   shieldConfirm 547 px (0.0173%)
manifesto     443 px (0.0140%)   linkConsent   325 px (0.0103%)
splash        632 px (0.0200%)  — the documented animation noise on that screen
```

**Exactly the six nodes that draw a ported chevron moved, and nothing else.** `permissions` is
0, because the node captures the step that draws neither control.

`node compare.mjs`, before -> after:

| node | before | after |
|---|---|---|
| `manifesto` | 2.74% | **2.73%** |
| `shieldConfirm` | 2.02% | **2.01%** |
| `commitPaths` | 2.83% | **2.82%** |
| `commitReview` | 2.78% | **2.77%** |
| `commitUnlock` | 3.68% | **3.67%** |
| `linkConsent` | 4.27% | 4.27% |
| `permissions` | 2.26% | 2.26% |

**Program pass count: 77 of 99 — unchanged, and the 22 over gate are unchanged in membership.**
This is the expected result and it is H-2's own finding reproduced: a chevron and an arrow head
occupy nearly the same ink, so a wrong-drawing defect that is obvious at 10x zoom is worth
about a hundredth of a percentage point to the whole-screen diff. That is the argument for the
glyph pins, not against the fix.

`linkConsent` does not move at two decimals because its residual is dominated by a much larger
defect, below.

### THREE findings this round surfaced and did NOT fix

Each is a different defect from glyph metrics, each would move a node in its own right, and
each is recorded at the call site as well as here.

**(a) `linkConsent`'s back/progress row renders under the status bar — 62pt too high.**
*verified-in-code and measured.* `LinkConsentScreen.swift`'s `backAndProgressRow` carries
`.padding(.top, 4)` alone, while the content column immediately above it gets
`.padding(.top, Metrics.statusRowHeight + Metrics.backRowHeight)` (62 + 48). Measured on the
capture: the reference draws the chevron and the two progress bars at y 84..95; the build draws
them at y 20..39, overlapping the real status-bar clock and the dynamic island. Full-width row
scans, ink above luminance 120:

```
reference   rows 0..40 (status)   84..95 (chrome)   142..165   177..200
build       rows 19..39 (status + chrome, overlapping)         139..163   171..195
```

Evidence: `glyph-linkConsent-side-by-side.png` — the reference panel's chevron sits at the
bottom of the crop, both build panels' at the top. This is a plausible large share of
`linkConsent`'s 4.27%, and it is a layout fix with its own capture, not a glyph fix.

**(b) `manifesto` draws its back control on the first beat, where the source hides it.**
*verified-in-code.* `Tithe Manifesto.dc.html:121` is `prevOpacity: i === 0 ? 0 : 0.72`, and
`:48` also sets `disabled="{{ atStart }}"`. `reference/manifesto.png` is beat 0, so the
reference draws **no ink at all** in that region — which is why the reference column of its
side-by-side is bare photograph. The build renders the control on every beat. Its *action*
already no-ops at beat 0 (`if beatIndex > 0`), so this is a visibility question, not a
behaviour one. Ported here: the glyph, its size, its stroke and its ink colour (`#EDE7D3` =
`TitheColors.flowCreamDark`, replacing an off-token `Color.white`) at the source's non-first
value 0.72. **Not** ported: the beat-0 zero.

**(c) `manifesto`'s chrome sits 24pt high and 2pt left of the source.**
*verified-in-code.* `ManifestoScreen.Metrics` carries `chromeTop = 64` / `chromeHorizontal = 16`
with a comment reading "back 48x48 at left16/top64"; `Tithe Manifesto.dc.html:48` says
`left:14px;top:88px`. The measured build glyph centre is (40.17, 88.17); the source would put
it at (38, 112). Unverifiable against the reference because of (b), which is why it is reported
rather than corrected blind.

Related and also unchanged: the four commit/shield chevrons sit **2pt above** their reference
positions (139 vs 141, 79 vs 81, 87 vs 89). That offset is identical before and after this
round — it is a `backTop`/flow-position question, not a glyph one.

### Two SF `arrow.right` sites deliberately left, both cited

Neither is one of the seven controls this round was scoped to; both would move nodes nobody
measured here. Both are now on a two-way allow-list that carries the line each was read at:

* `OnboardingContentBlocks.swift:124` — the spine's Skip affordance, SF `arrow.right` at
  `.system(size: 15)`. `Tithe Prototype.dc.html:102` draws Lucide `arrow-right` at 17 /
  stroke 1.7. Same defect class, 23 spine nodes.
* `SessionLoopControls.swift:273` — the slide-to-commit knob.
  `Tithe Commit Flow.dc.html:193` draws a **different path**, `M5 12h13M13 6l6 6-6 6` — the
  shaft stops one unit short of the head's point — at 19 / stroke 1.7. It is *not*
  `TitheArrowGlyph.Right` and must not be ported to it without reading that line again.

### The pin

`TitheTests/BackGlyphPinTests.swift`, **9 -> 15** tests. The six added:

* `testChevronLeftIsTheLucideChevronAndHasNoShaft` — bounding box x 9…15 (6 units) in the
  24-viewBox, plus the 19pt/20pt scale law. The mirror of the H-2 rule: a box reaching x=5 has
  a shaft and is the arrow.
* `testRightArrowIsTheLucideArrowRightWithItsHeadAtTheFarEnd` — a bounding box cannot tell a
  left arrow from a right one, so the path's `move`/`line` **vertices** are read out and
  compared against both source paths.
* `testStrokeStyleResolvesEitherOfTheSourcesTwoWidths` — 1.6 and 1.7 both resolved through the
  viewBox transform, and the one-argument form still equal to the 1.7 case.
* `testTheSixPortedChevronSitesDrawItAtTheirSourcesOwnMetrics` — per file: the *count* of
  `TitheChevronBackGlyph(` (3 in `CommitFlowSessionScreens`, 1 elsewhere) plus the size and
  stroke constants, each row carrying its citation.
* `testSFArrowRightIsConfinedToTheTwoCitedComponentSites` — a two-way sweep allow-list.
* `testPermissionsLaterDrawsThePortedForwardGlyphAtSeventeen` — the positive claim, so the
  forbidding rule cannot be satisfied by deleting the control.

And `testChevronLeftIsConfinedToTheCitedAllowList`'s allow-list is now **empty**, still asserted
both ways.

**Mutants — 8, all killed, three batches; every file restored and `shasum`-verified.**

| batch | mutant | verdict |
|---|---|---|
| A | `ChevronLeft` turns at x=5 instead of 9 (grows a shaft) | KILLED — `testChevronLeftIsTheLucideChevronAndHasNoShaft` only |
| A | `Right`'s head mirrored to point left | KILLED — `testRightArrowIsTheLucideArrowRight…` only |
| A | `Metrics.chevronStrokeWidthInViewBox` 1.6 -> 1.7 | KILLED — `testStrokeStyleResolvesEitherOfTheSourcesTwoWidths` only |
| A | `ShieldPhaseScreens.Metrics.backGlyphStrokeWidth` 1.6 -> 1.7 | KILLED — `testTheSixPortedChevronSites…` only |
| A | `PermissionsScreen.Metrics.laterGlyphSize` 17 -> 15 | KILLED — `testPermissionsLaterDraws…` only |
| B (alone) | `ShieldPhaseScreens` reverted to `Image(systemName: "chevron.left")` | KILLED — `testChevronLeftIsConfinedToTheCitedAllowList` **and** `testTheSixPortedChevronSites…` |
| C (alone) | `PermissionsScreen`'s "Later" reverted to `Image(systemName: "arrow.right")` | KILLED — `testSFArrowRightIsConfinedTo…` **and** `testPermissionsLaterDraws…` |

Batch A's five mutants share no detector — verified by reading the failing test *names* out of
the result bundle, not the verdict. Executed-case count read from the bundle on every run
(15 of 15 each time). Restored shasums: `TitheArrowGlyph.swift d914cbcc…`,
`ShieldPhaseScreens.swift 05cb7aa0…`, `PermissionsScreen.swift 3fd87887…`.

**Evidence**, in `/Users/irelandmcgill/Tithe/scratchpad/redesign-phase0-evidence/`:
`glyph-shieldConfirm-side-by-side.png`, `glyph-commitPaths-side-by-side.png`,
`glyph-commitReview-side-by-side.png`, `glyph-commitUnlock-side-by-side.png`,
`glyph-manifesto-side-by-side.png`, `glyph-linkConsent-side-by-side.png` — each
**reference | build before | build after**, cropped to the glyph's own region at 10x (5x for
`linkConsent`, whose crop is tall enough to show finding (a)).

Commit: `7d8aef1`.

---

## 2 · The accessibility corpus — the polish round's §6 item 3, CLOSED

RR-2 demolished the "the corpus carries exactly one accessibility string" premise and filed
the corpus's own specification as *still-unchecked*. It has now been checked, row by row.

### The inventory — extracted, not recalled

Every `aria-*` and `role` attribute in the 25 `.dc.html` files, with the element it sits on:
**64 occurrences — 54 `aria-*` (51 of them `aria-label`, 25 distinct values) and 10 `role`s.**
That reproduces RR-2's own counts exactly.

Six further accessible names the `aria-*` count does not cover, found while checking the brand
mark and included because they bear directly on it: `<img alt="Tithe">` at
`Tithe Shield.dc.html:55`, `:87`, `:114`, `Tithe Manifesto.dc.html:46`, `Tithe Tabs.dc.html:64`,
and one explicitly-decorative `alt=""` at `Tithe Tabs.dc.html:711`.

| # | file:line | element | attribute | value | build | status |
|---|---|---|---|---|---|---|
| 1 | `SetTermsA:45` | button | aria-label | Back | — | NOT BUILT (`SessionSetupScreen` renders the Close header, `SetTermsADark:89`, not this one) |
| 2 | `SetTermsA:83` | button | aria-label | Close | `SessionSetupScreen.swift:107` | **MET** |
| 3 | `SetTermsA:175` | button | aria-label | Shield during calendar events | — | NOT BUILT |
| 4 | `SetTermsA:222` | button | aria-label | Previous month | — | NOT BUILT |
| 5 | `SetTermsA:225` | button | aria-label | Next month | — | NOT BUILT |
| 6 | `SetTermsA:272` | button | aria-label | Fewer | — | NOT BUILT |
| 7 | `SetTermsA:274` | button | aria-label | More | — | NOT BUILT |
| 8–14 | `SetTermsADark:48/89/181/228/231/278/280` | button | aria-label | (the dark twin of 1–7) | as above | **MET** (Close) · NOT BUILT (6) |
| 15 | `Commit Flow:145` | button | aria-label | Back | `CommitFlowSessionScreens.swift` (commitPaths) | **MET** |
| 16 | `Commit Flow:171` | button | aria-label | Back | (commitReview) | **MET** |
| 17 | `Commit Flow:210` | div | role | img | `CommitFlowSessionScreens.swift` (shield panel mark) | **FIXED** |
| 18 | `Commit Flow:210` | div | aria-label | Tithe | " | **FIXED** |
| 19 | `Commit Flow:239` | button | aria-label | Back | (commitUnlock) | **MET** |
| 20 | `Habits:36` | div | role | img | `HabitsContentBlocks.swift` | **FIXED** |
| 21 | `Habits:36` | div | aria-label | Tithe | " | **FIXED** |
| 22 | `Habits:40` | button | aria-label | Back | `HabitsContentBlocks.swift` | **MET** |
| 23 | `Link Account:40` | button | aria-label | Back | `LinkConsentScreen.swift` | **MET** |
| 24 | `Manifesto:48` | button | aria-label | **Previous** | `ManifestoScreen.swift` | **FIXED** — it announced "Back" |
| 25 | `Manifesto:67` | div | role | tablist | `ManifestoScreen.dots` | **MET** (`.isTabBar` predates this round) |
| 26 | `Manifesto:67` | div | aria-label | Progress | " | **FIXED** — the container had no name |
| 27 | `Manifesto:69` | button | aria-label | `{{ d.label }}` = "Beat N of M" (`:131`) | " | **FIXED** — now the row's VALUE |
| 28 | `Permissions:37` | button | aria-label | Back | `PermissionsScreen.swift` | **MET** |
| 29 | `Permissions:73` | svg | role | img | `TitheWordmark` | **FIXED** |
| 30 | `Permissions:73` | svg | aria-label | Tithe | " | **MET** |
| 31 | `Permissions:120` | div | role | alert | — | NOT BUILT (the `denied` state) |
| 32 | `Prototype:67` | div | aria-hidden | true | — | HARNESS — `showThirds`, the prototype's own rule-of-thirds overlay |
| 33 | `Prototype:91` | div | role | img | `OnboardingContentBlocks.swift` + `SessionLoopControls.swift` | **FIXED** |
| 34 | `Prototype:91` | div | aria-label | Tithe | " | **FIXED** |
| 35 | `Prototype:96` | button | aria-label | Back | `OnboardingContentBlocks.swift` | **MET** |
| 36 | `Prototype:291` | button | aria-label | Less | `BranchContentBlocks.TitheAmountStepper` | **MET** |
| 37 | `Prototype:292` | button | aria-label | More | " | **MET** |
| 38 | `Prototype:430` | button | aria-label | Previous screen | — | HARNESS — the preview chrome's own pager |
| 39 | `Prototype:443` | button | aria-label | Next screen | — | HARNESS |
| 40 | `Shield:109` | button | aria-label | Back | `ShieldPhaseScreens.swift` | **MET** |
| 41 | `Sign In:43` | svg | role | img | `SignInScreen.wordmark` | **FIXED** |
| 42 | `Sign In:43` | svg | aria-label | Tithe | " | **FIXED** — the call site's own `.accessibilityHidden(true)` suppressed `TitheWordmark`'s label |
| 43 | `Sign In:65` | button | aria-label | Show password | `SignInScreen.swift` | **MET** |
| 44 | `Splash:46` | svg | aria-hidden | true | `SplashView` | OUT OF LANE (shipped) |
| 45 | `Splash:47` | svg | role | img | " | OUT OF LANE |
| 46 | `Splash:47` | svg | aria-label | Tithe | " | OUT OF LANE |
| 47 | `Splash:51` | div | role | progressbar | " | OUT OF LANE |
| 48 | `Splash:51` | div | aria-label | Loading | " | OUT OF LANE |
| 49 | `Tabs:393` | button | aria-label | `{{ e.title }}` | `ScheduleScreen.dayColumn` | **FIXED** — the events were unlabelled shapes |
| 50 | `Tabs:454` | div | aria-busy | true | — | NOT BUILT (the Clarity loading skeleton) |
| 51 | `Tabs:454` | div | aria-label | Loading | — | NOT BUILT |
| 52 | `Tabs:660` | button | aria-label | Earlier month | — | NOT BUILT (the Clarity month pager) |
| 53 | `Tabs:665` | button | aria-label | Later month | — | NOT BUILT |
| 54 | `Tabs:692` | div | role | img | `CommunityScreen.swift` | **FIXED** |
| 55 | `Tabs:692` | div | aria-label | `{{ f.alt }}` | " | **MET** |
| 56 | `Tabs:784` | button | aria-label | Home | `TitheTabBar.swift` | **FIXED** |
| 57 | `Tabs:788` | button | aria-label | **Calendar** | " | **FIXED** — see the WCAG note below |
| 58 | `Tabs:792` | button | aria-label | Clarity | " | **FIXED** |
| 59 | `Tabs:796` | button | aria-label | Community | " | **FIXED** |
| 60 | `Tabs:800` | button | aria-label | Settings | " | **FIXED** |
| 61 | `Tabs:808` | button | aria-label | Back | `SessionLoopControls.swift` | **MET** |
| 62 | `Tabs:838` | button | aria-label | Back | " | **MET** |
| 63 | `Tabs:902` | button | aria-label | Back | " | **MET** |
| 64 | `Tabs:975` | button | aria-label | Back | " | **MET** |

**Counts.** 64 rows. **25 out of scope** — 5 in the shipped `SplashView` (outside this lane's
allowed paths), 3 in the prototype harness's own preview chrome (never app UI), 17 naming
controls this build does not draw. **39 in scope: 20 already met, 19 fixed.**

### What was wrong, and what changed

**(i) The tab bar carried no accessibility semantics at all** — the single largest hole. Five
loose glyph/label pairs, no grouping, no name, no selected state, on every tab-shell node.
`TitheTabBar.tabItem` now groups each item, names it with the source's own `aria-label`, and
gives the active one `.isSelected`.

**Deliberately NOT `.isButton`.** This bar takes no action closure — it renders `active` and
nothing else. A trait that promises an activation the control does not implement is exactly the
H-1 defect, and `TitheHoldButton`'s own dated correction says so. Recorded at the call site with
the condition for adding it (wire the bar to real navigation in the same commit).

**(ii) `Tithe Tabs.dc.html:788` names the Schedule tab "Calendar".** `<button aria-label="Calendar">`
around `<span>Schedule</span>` — the accessible name and the visible name are different strings
**in the ground truth**. Reproduced verbatim, per `07-DECISIONS.md` §1 and this round's own
"byte-identical to the markup's `aria-label`" instruction, and flagged three times (call site,
pin, here): **an accessible name that does not contain the visible label is a WCAG 2.5.3
(Label in Name) failure.** This is a divergence to reconcile in the prototype source, not in
Swift — the same shape as the D6/D8 copy findings `PermissionsScreen.swift`'s header carries.
FOR THE FOUNDER, not resolved here.

**(iii) Every brand mark was hidden where the source names it.** Six sites, all
`.accessibilityHidden(true)`, against seven `role="img" aria-label="Tithe"` elements and five
`<img alt="Tithe">`. The corpus marks its genuinely decorative elements differently
(`aria-hidden="true"` at `Tithe Prototype.dc.html:67` and `Tithe Splash.dc.html:46`, and
`alt=""` at `Tithe Tabs.dc.html:711`), so it is drawing the distinction per element and the
build was collapsing it. New `Tithe/Components/Redesign/TitheMarkAccessibility.swift` gives
the six one definition and one string.

`SignInScreen`'s was doubly wrong: `TitheWordmark` already carried the label and the call
site's own `.accessibilityHidden(true)` suppressed it.

**(iv) The manifesto's two rows.** Its back control is the one in the corpus that is not
`aria-label="Back"` — `:48` says "Previous", because it steps between beats. And its progress
row was labelled with the current beat, which lost the container's own name; the container's
`aria-label` ("Progress") is now the label and the current dot's ("Beat N of M", `:131`
verbatim) the value.

**(v) The week grid.** `Tabs:393` gives every event `aria-label="{{ e.title }}"`. The build drew
sixteen unlabelled rounded rectangles, so the densest screen in the app read as nothing. The
`title` was already in the fixture.

**(vi) The Community feed.** The alt text reached UIKit; the `role="img"` half did not.

### Build exceeds markup, cited

| build | markup | why |
|---|---|---|
| `TitheTabBar` gives the active item `.isSelected` | `Tabs:784-800` express active state as **colour only** (`{{ tabHome }}` vs the faded rest) | a colour is not an accessible state; without this the five items are indistinguishable to VoiceOver |
| `TitheHoldButton` / `TitheSlideToCommit` / `TitheKnobConfirm` carry a hint, a progress value and a named custom action | the corpus names **no** hold, slide, commit or confirm control (RR-2 read all 25 distinct `aria-label` values and confirmed it) | pre-existing, from H-1; recorded here for completeness rather than re-fixed |

Also checked and found already correct by equivalence, not counted as either: `ProfileScreen`'s
avatar is `.accessibilityHidden(true)` where `Tabs:711` is `alt=""` — an explicitly decorative
image, and the build agrees; the "Later" and "Skip" affordances take their names from their own
text content, which is what an HTML button with no `aria-label` does; the Habits bind switch is
hidden while its row's own visible copy states the bound/unbound state in words.

### Pixel-neutral — proved, not asserted

All 99 nodes re-captured from the a11y build (`Tithe.app/Tithe`
`shasum c2b0e59da65bf06850fcadbc3c616b517445802a`), all 99 passing `p9-landmark.mjs`, diffed
against the glyph-round set:

```
99 of 99 nodes: 0 differing pixels
```

Zero on every node, `splash` included — the one screen whose animation noise usually shows.
Nothing in this unit draws.

### The pin

`TitheTests/RedesignCorpusAccessibilityTests.swift`, **12** tests, on the H-1 template: the real
views hosted in a `UIHostingController` inside a key window, the automation switch attached by
`dlsym` (asserted in `setUp`, so a future OS that drops the symbol turns these RED rather than
vacuously green), and the **live `UIAccessibility` surface** walked. Nothing asserts against
Swift source, so a modifier that does not reach UIKit fails.

**Mutants — 11, four batches, ALL KILLED; every file restored and `shasum`-verified.**

| batch | mutant | verdict |
|---|---|---|
| D | `.accessibilityAddTraits(isActive ? [.isSelected] : [])` -> `[]` | KILLED — `testOnlyTheActiveTabCarriesTheSelectedTrait` only |
| D | `A11y.previousLabel` "Previous" -> "Back" | KILLED — `testTheManifestoBackControlAnnouncesPreviousNotBack` only |
| D | `.accessibilityValue(...)` deleted from the manifesto dots | KILLED — `testTheManifestoProgressRow…` only |
| D | `.accessibilityLabel(event.title)` deleted from the week grid | KILLED — `testTheWeekGridNamesEveryEventWithItsOwnTitle` only |
| D | `SignInScreen`'s wordmark back to `.accessibilityHidden(true)` | KILLED — `testTheSignInWordmarkIsNotHidden…` only |
| E | `.accessibilityLabel(item.alt)` deleted from the Community feed | KILLED — `testTheCommunityFeedPhotographs…` only |
| E | Habits chrome mark back to `.accessibilityHidden(true)` | KILLED — `testTheHabitsChromeAnnouncesTheMark…` only |
| E | Session chrome mark back to `.accessibilityHidden(true)` | KILLED — `testBothSharedShellChromes…` only |
| F | `.accessibilityElement(children: .ignore)` deleted from `tabItem` | KILLED — `testTheTabBarNamesEveryItem…` and `testOnlyTheActiveTab…` |
| F | `A11y.beatLabel` off by one (`index` for `index + 1`) | KILLED — `testTheBeatLabelIsTheSourcesOwnOneBasedFormat` and `testTheManifestoProgressRow…` |
| G (alone) | `TitheMarkAccessibility.label` "Tithe" -> "Logo" | KILLED — all four mark tests |

No two mutants in a batch share a detector. Executed-case count and the failing tests' own
**names** read out of the result bundle on every run (12 of 12 each time), never the verdict.

**Three tests were STRENGTHENED because a mutant survived them first, and that is recorded
rather than hidden:**

* `testTheCommunityFeedPhotographs…` first asserted "at least three named images anywhere on
  the screen"; deleting the feed's alt label left it GREEN. It now asserts the three fixture
  alt strings by name.
* `testTheManifestoProgressRow…` computed its expected value from `A11y.beatLabel` — the
  function under test — so an off-by-one agreed with itself. It now asserts the literal.
* The three hosted mark tests expected `TitheMarkAccessibility.label`, so renaming that
  constant left them GREEN. They now assert the literal `"Tithe"`.

**ONE MUTANT SURVIVED AND IS RECORDED RATHER THAN COUNTED.** Removing
`.accessibilityAddTraits(.isImage)` from the Community feed photograph leaves its pin GREEN —
measured, twice, before and after the pin was strengthened. SwiftUI's `Image` confers the image
trait itself, so the explicit modifier is belt-and-braces. The assertion still holds a real
invariant (the photograph announces as a named image, which is what a member hears); it is held
by the LABEL, whose own mutant is batch E's first row. The explicit modifier is kept so the
intent does not depend on an implicit SwiftUI behaviour. Same class as H-1's own recorded
survivor and Phase 10's `borderWidth > 0` guard.

Restored shasums: `TitheTabBar.swift 471090f5…`, `TitheMarkAccessibility.swift 42cb39e0…`,
`HabitsContentBlocks.swift eab0c290…`, `SessionLoopControls.swift 418a08b9…`,
`ManifestoScreen.swift 207bc7ab…`, `ScheduleScreen.swift a2ea48c3…`,
`CommunityScreen.swift 71446510…`, `SignInScreen.swift 0f9c259f…`.

Commit: `893c798`.

---

## 3 · Gate, floor, tests, parity

**Suite: 1791 total · 1787 passed · 4 skipped · 0 failed.** *measured*, one foreground run,
lane DerivedData `tithe-redesign-polish`, destination `23488B64-3DF9-4381-A8D9-678B29E32A29`,
`xcrun xcresulttool get test-results summary` on a pinned result bundle. Per-class, every new
and changed class accounted for by name and count:

```
BackGlyphPinTests                    15   (9 -> 15)
RedesignCorpusAccessibilityTests     12   (new)
```

**Floor 1773 -> 1791 (+18), exact.** `git diff 83167a9 HEAD -- TitheTests/` gives 6 added
`func test` in the amended `BackGlyphPinTests` and 0 removed; the new
`RedesignCorpusAccessibilityTests` carries 12. 1773 + 18 = 1791, and `MIN_IOS_TESTS` equals the
measured total rather than merely not exceeding it. Commit `51836d4`.

**Mutants: 19 across the round (8 glyph + 11 a11y), in 7 batches, ALL KILLED, plus one
recorded survivor** (§2). No two mutants in a batch share a detector; every mutated file was
restored and `shasum`-verified; on every run the executed-case count and the failing tests'
own names were read out of the result bundle, never the verdict.

**Program pass count: 77 of 99 — unchanged**, and the 22 over gate are unchanged in membership
and to the hundredth on 20 of 22; `commitUnlock` 3.68 -> 3.67 and `linkConsent` 4.27 -> 4.27
are the two the glyph port touched. 92 still print the FD-11 band-attribution notice.

**Parity.** `tools/redesign-diff/verify-parity.sh` — OK on all three tracked files
(`compare.mjs 3224b42c16fcc438`, `capture-references.mjs 956b1a94432b8466`,
`photo-screens.json de2e830df9132114`). Nothing in `tools/redesign-diff/` was touched. The two
new probes this round needed (`zzg-probe.mjs`, `zzg-rows.mjs`, `zzg-stats.mjs`, `zzg-sbs.mjs`)
live in `_claude_code/tools/` beside the round's other `zz*` probes and are not parity-tracked.

**Project registration.** `Tithe.xcodeproj/project.pbxproj` gained exactly two files —
`TitheMarkAccessibility.swift` and `RedesignCorpusAccessibilityTests.swift` — as
`PBXBuildFile` + `PBXFileReference` + group + Sources entries, following the pattern the
previous round's own two files use. No target, phase, or setting changed.

---

## 4 · What is still open

Carried forward from the polish round, unchanged by this one:

1. **RR-1, the assistive dwell** — a founder decision, filed with its three options in
   `polish-round-report.md` §4.
2. **`commitReview`'s AX5 contrast** — the note on the unscrimmed photograph; a scrim decision.
3. **The 22 screens over gate**, and the fix round's own "what a next round should take first"
   list (charityPicker's CTA state, the `amount` block's +13.5pt offset, M-4/M-8, M-9).

New from this round, each measured and each with its citation:

4. **`linkConsent`'s back/progress row renders 62pt too high**, under the status bar and the
   dynamic island, where the reference draws it at y 84..95. §1(a). A layout fix with its own
   capture; plausibly a large share of that node's 4.27%.
5. **`manifesto` draws its back control on every beat**, where `Tithe Manifesto.dc.html:121`
   sets `prevOpacity` to 0 on the first — the beat the reference captures. §1(b).
6. **`manifesto`'s chrome sits 24pt high and 2pt left of the source** (`chromeTop`/`chromeHorizontal`
   64/16 against `:48`'s `top:88px;left:14px`). §1(c).
7. **The four commit/shield chevrons sit 2pt above their reference positions** — identical
   before and after this round, so a `backTop` question, not a glyph one. §1.
8. **Two SF `arrow.right` sites remain**, both allow-listed with the line each was read at: the
   spine's Skip (`Tithe Prototype.dc.html:102`, 23 nodes) and the slide-to-commit knob, whose
   markup draws a **different** path (`Tithe Commit Flow.dc.html:193`, `M5 12h13...`). §1.
9. **FOR THE FOUNDER — `Tithe Tabs.dc.html:788` names the Schedule tab "Calendar".** The
   accessible name and the visible label are different strings in the ground truth, which is a
   WCAG 2.5.3 failure. Reproduced verbatim per "ground truth wins"; the reconciliation belongs
   in the prototype source. §2(ii).
10. **The shipped `SplashView` carries the corpus's only `role="progressbar"`
    (`Tithe Splash.dc.html:51`, `aria-label="Loading"`) and a `role="img" aria-label="Tithe"`
    lockup, and implements neither.** Outside this lane's allowed paths, so reported rather
    than fixed. It is the one remaining in-app row of the inventory that is a genuine miss.
