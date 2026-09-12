# Redesign ledger — plan: .planning/plans/2026-09-02-redesign-phase0.md (branch redesign-2026-09)

> RECONSTRUCTED 2026-09-07. The original SDD ledger and every phase report lived in the
> worktree's git-ignored `.superpowers/sdd/2026-09-02-redesign-phase0/` and were lost when the
> worktree directory `.claude/worktrees/redesign` was removed (fs timestamp 2026-09-05 13:36;
> cause unknown; `git worktree list` no longer carried it, so it was a proper removal, not a
> stray delete). No APFS snapshots existed. The branch and all commits survived; the evidence
> composites in `scratchpad/redesign-phase0-evidence/` (main checkout, 128 files) survived.
> From here on the ledger and every report are TRACKED on the branch in `.planning/redesign/`.
> Sources for this reconstruction: `git log` (commit bodies carry the reasoning), the founder
> register `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §M-§O, `.planning/FOUNDER-OPEN-DECISIONS.md`,
> and the controller's session record.

## Founder gates (all dated 2026-09-03)
- Phase 0 APPROVED (homeIdle side-by-side; island mask approved).
- FD-10 old permissions rulings stand; FD-11 thresholds photo ≤4.5% / text ≤2.5%, band attribution >1.0%;
  FD-14 CTA = Neue Haas Bold 17 (prototype fixed, 99 refs regenerated); FD-15 "Reference Screens
  (standalone).html" is an artifact — prototype authoritative.
- Phase 5 (Home) APPROVED: "phase 5 looks good, proceed".
- Phase 6 (Session loop) APPROVED: "looks great keep progressing" → Phases 7-10 on green diffs.
  Controller rulings under that go-ahead: corner mask in compare.mjs; line-box treatment in
  TitheTypography; photo-tier list UNCHANGED (FD-11 territory).

## Commit chain (branch redesign-2026-09, oldest → newest, floors in chore commits)
0fcce09 CLAUDE.md rules · 79162db tokens · 3daa1cc floor 1321→1338 · 5ee69c5 primitives ·
5c3fee7 →1364 · 3cdb7ab · cf48b73 router · 3a85d1b →1375 · b716a73 homeIdle · b596c24 →1383 ·
e3de296 plan addendum · 0f02d5e Phase 1 · b20ad9c →1394 · fcf2b7e · 5590284 →1395 · 83373e6 beats ·
0ea104d →1413 · cf3b637 · 8be935d →1414 · 9415e1f audit · 1cc8438 →1432 · 46b2193 batch 3 ·
dbe6a6f →1448 · 7ddfdfc signIn crop · 448d5b4 →1449 · 5edfd68 branches · c073e5e →1478 ·
b9d8334 convergence · c7bafcb →1494 · 0e18b5d Home 11 states · c0d64a0 →1521 · 52de1e5 primitive
corrections · a3e9263 →1533 · ddea32b obDayTen clip + RateRow · 617e9e6 →1537 · dbdfca7 comment fix ·
c6833d1 TabBar blur · e80e21e →1538 · da178e1 wraps + glyphs · f6cc1f6 →1541 · 87ee671/b24236a/1d4df8d
obPending geometry + tab bar 10pt + glyph box 23 · 5061f40 →1546 · b725fa3 obPending carry-in ·
73cb645 P6 primitives (shield dial 296/60, slide-to-commit) · 6cabe4b Phase 6 (17 screens) ·
00e7927 →1564 · 2c2eb89 line-box treatment · 6640437 applied · 6e065ba corner mask (record-only) ·
32085f2 →1570 · ac8514c tools tracked (tools/redesign-diff) · 1b346c9 P7 follow-ups · 7d18721 Phase 7
(4 screens) · bccfc28 →1589 · 3492162 Futura 1.282em + fork/fitnessExit + problem wrap · 7af7bc0
Phase 8 (9 screens) · 5295bff →1611 · b16ac85 P9a Task 0 (line-box placement sweep; per-reference
lip crop 71 top / 28 bottom; state variants) · 4367d5f Phase 9a (11 screens, WorthyHabitsPinTests).

## Program state at 4367d5f
- Screens built: Phases 0-8 (71 nodes) + Phase 9a (11) = 82 of 99. Remaining: Phase 9b (11:
  habAll, habEmpty, habUnreadable, habViewLight, habBind, habViewBound, clarHabitsBound,
  homeActiveBound, habHold, habHoldClear, habLifted), Phase 10 Settings (6: profile, setLinked,
  setPresets, setHistory, setData, setDelete).
- Last measured program pass count: 47/71 after Phase 8; Task 0 crop alone moved a fixed 82-shot
  set 54→59 (b16ac85 body). Phase 9a: stalled agent reported "9 of 11 pass" before pins — UNVERIFIED,
  no composites written, no suite run recorded, floor NOT bumped (last floor 1611; 4367d5f added
  WorthyHabitsPinTests).
- Open findings carried: constant tab-bar ~0.58pp floor; ~1pt "everything measures high"
  build-side residual (survives the crop); `text-wrap:pretty` handled per screen by embedded
  breaks; clarNormal 3.05 (no source for a nudge); photo-tier list question for shieldConfirm/
  conseqConfirm/commitPaths/commitReview (founder).
- Spec-vs-markup divergences reported for the designer (markup followed): shield CTA 338 vs 272;
  sessionActive → shield panel; sessionSetup prose; 3h fixture; obDebtSettle gutter 34; fulfill
  footnote order; index Phase 7 table; five Other-tabs prose items; 02-TOKENS §3 gaps
  (bodyMedium15, tabLabel 12, dealSentence 21, caption13).
- Process rules pinned: ABSOLUTE paths to the drop; bundle id com.takeyourtithe.tithe (wrong id
  fails silently); landmark-measure every shot; shasum the binary before "after" captures;
  simctl terminate before launch; collect builds SYNCHRONOUSLY (three agent stalls happened
  while waiting on backgrounded suites); commit early; reports and ledger TRACKED in-branch.

## Log (continues below, dated)
2026-09-07 — worktree re-created from the branch at 4367d5f (`git worktree add`). Ledger
reconstructed here. Next: verify 4367d5f (suite via xcresulttool, floor bump), produce the
Phase 9a composites + report, then Phase 9b.

2026-09-07 — **Phase 9a closed.** Built `4367d5f` in the pinned lane, re-captured all eleven
nodes from a fresh build (binary `shasum 291301cd…`, landmark-measured, 0 failing of 82) and
re-diffed: the eleven reproduce the commit body's numbers to two decimals — nine inside the
2.5 gate, `clarHabits` 3.84 and `clarHabitsUnset` 4.43 over it and band-attributed (§2.1 of
`phase9a-report.md`: geometry on the reference, shift minimum at +0.5pt worth 0.3pp, a 0.53%
tab-bar floor, and a per-glyph set-width residual that is 2.1% narrower on one measured line
and 0.4% wider on another — which CORRECTS `4367d5f`'s "uniformly 2.9-3.7% narrower"). The
82-node scoreboard reads **61 of 82** within gate. The lost Phase 9a report is NOT
RECOVERABLE and nothing from it is restated; the isolated "54 -> 59" crop measurement and the
isolated effect of the 28-site `.fixedSize` sweep are marked not recoverable too.

The suite was RED at `4367d5f`: `caption13` was added to the `LineBox` enum without a row in
`RedesignTokenPinTests.lineBoxTable`, and the adjacency guard caught it. Fixed in `4245655`.
Floor 1611 -> **1645** in `35dfdfb` (+34 = 28 WorthyHabits + 2 LineBoxModifierOrder + 3
NodePairIdentity + 1 RedesignDiffTool; `git diff 5295bff HEAD -- TitheTests/` shows 34 added
`func test` and none removed). All 30 pins in the two named classes re-verified with 30 named
mutants in six batches, every file restored `shasum`- and `diff`-verified.

Two process rules learned the hard way and now pinned:
* **Never build this suite with `CODE_SIGNING_ALLOWED=NO`** — it strips entitlements and eight
  keychain tests fail on `errSecMissingEntitlement`. They are green on an ordinary signed
  simulator build and are not a regression.
* **Mutants that share a detector are not disjoint.** Batch E ran the `obLapsed` modifier-order
  mutant beside the scanner mutant; the scanner mutant blinded the detector and the first read
  as SURVIVING. Re-run alone (batch F) it fails its pin with exactly one failure.

Commits: `4245655` (caption13 table row) · `35dfdfb` (floor) · this report. Next: Phase 9b,
the eleven remaining Worthy Habits nodes.

2026-09-07 — **Phase 9b built; the Worthy Habits section is COMPLETE (22 of 22).**
Two commits, each built, captured, diffed and mutation-verified before the next
started: `54cd91c` the seven view-state nodes (habAll 2.30, habEmpty 0.69,
habUnreadable 1.15, habViewLight 2.85, habBind 3.20 ✗, habViewBound 2.04,
clarHabitsBound 4.01 ✗) and `2962a0e` the four session-ending nodes
(homeActiveBound 6.98 ✗, habHold 3.68 ✗, habHoldClear 1.17, habLifted 0.96).
Seven of eleven inside gate; all four over are band-attributed in
`phase9b-report.md` §2. Floor 1645 -> **1674** in `9182a44` (+29 = 17 + 12).
Program pass count **68 of 93**. Remaining: Phase 10 Settings (6 nodes).

Not one of the eleven is a new screen — every one is a prop on a view that
already existed (`marked`, `mode`, `bound`, `habitsState`, `habitsBound`), and
several pins assert that two nodes are the SAME view because the failure mode
here is a fork.

Three things worth carrying forward:

* **`reference/habHold.png` IS STALE and the cost is measured.** FD-5
  (`07-DECISIONS §5`) adds "The shield lifts in 10 minutes either way." to the
  hold screen; neither the markup nor the reference carries it, because both
  predate the ruling. Built with the line habHold is 3.68; with it suppressed
  and nothing else changed, **1.42**. 2.26pp of that number is the reference.
  ACTION: regenerate that PNG. FD-5's ceiling sub ("Three of five marked, on
  your word.") also has no node of its own in the twenty-two.
* **A real bug the paper ground found.** "Add a habit" used
  `TithePillButton.Style.outlineDark` — permanently CREAM ink, 0.15 border. On
  `#FAF8F0` the pill was INVISIBLE, and `:166` says `rail` (0.30), so it was
  wrong on espresso too. Fixed with two markup-exact styles. The espresso
  correction moves habView/habNone/habAdd by 0.00pp — it was invisible in the
  diff, which is why it survived Phase 9a. EVERY OTHER outline pill in the
  program still draws 0.15; none was measured for it.
* **Mutants that fail the wrong pin prove nothing.** K3 ("Well done" on the
  lifted CTA) was aimed at the session-end copy law and tripped Phase 9a's
  acceptance-6 scan instead; L1 was run alone to actually cover it. Same class
  as Phase 9a's batch-E masking, found the same way — by reading WHICH pin
  failed, not by counting how many did.

`homeActiveBound` 6.98 is `homeActive`'s carried photography difference, not the
new cell: homeActive is 7.14 on the same tree, and the 660-770pt band is 13,481px
on both nodes to the pixel. The `HabitsTheme` refactor rewrote every colour
reference in both habits files and moved no Phase 9a number by 0.01pp.
2026-09-07 — Phase 9 CLOSED (22/22 built): 4245655 (suite was RED at 4367d5f: caption13 had no
table row — fixed), 35dfdfb floor→1645, 410ff12 P9a report, 54cd91c + 2962a0e Phase 9b,
9182a44 floor→1674, 734792d P9b report. Program 68/93. 9a: 9/11 pass (clarHabits 3.84,
clarHabitsUnset 4.43 — Clarity-family residual). 9b: 7/11 pass; habHold 3.68 because
`reference/habHold.png` PREDATES FD-5 (1.42% with the bound line suppressed); habBind 3.20 (0.5pt
program-wide offset); clarHabitsBound 4.01; homeActiveBound 6.98 (homeActive's photography
residual). Divergences: FD-5's ceiling sub ("Three of five marked, on your word.") has NO node
in the 22 (designer gap); `.outlineDark` border 0.15 vs markup rail 0.30 (fixed for Habits only;
program-wide unmeasured); Roman-15 rung missing; WORTHY_HABITS.md §4 disagrees with markup
twice. RULING (controller, under the Phase 6 go-ahead, precedent FD-10/FD-14): apply FD-5's
final copy to the prototype source (`Tithe Habits.dc.html`, habHold node, .pre-fd5.bak kept) and
regenerate `habHold.png` only → Phase 10 Task 0. Outline-border alphas: drive from each node's
markup value, measured program-wide → Phase 10 Task 0. Next: Phase 10 Settings (6), then the
whole-branch review + coverage matrix + engine port-forward plan.

2026-09-07 — **Phase 10 Task 0(a): FD-5 applied to the `habHold` prototype node; `habHold.png`
regenerated.** Sanctioned source edit under the controller ruling recorded above (precedent
FD-14, `07-DECISIONS §1` reconcile-in-the-source rule). `Tithe Habits.dc.html` backed up to
`Tithe Habits.dc.html.pre-fd5.bak` (`shasum f7b841db0084e0e7a5887f986fde1d8f6b6d0405`, the
pre-edit file). Two edits, both inside the `isHold` node:

```
  after :209 (the caption line)
      <sc-if value="{{ holdHasCeiling }}" hint-placeholder-val="{{ false }}">
        <div style="height:10px"></div>
        <div style="font-size:14px;line-height:1.4;color:{{ inkQuiet }};text-wrap:pretty">The shield lifts in 10 minutes either way.</div>
      </sc-if>
  after `holdCount: String(holdLeft),`
      holdHasCeiling: holdLeft > 0,
```

The styling is the node's OWN sub-line rung, copied from `:223` in the same block
(`font-size:14px;line-height:1.4;color:{{ inkQuiet }};text-wrap:pretty` — "Marked on your
word. Tithe never checks."), and the 10px gap is the figure's own rung at `:208`. The
`sc-if` is required, not decorative: `habHoldClear` renders the same node at `holdLeft === 0`
where FD-5 gives no ceiling line and the line beside it already says the shield can lift —
the same condition the build's `showsHoldCeilingLine` carries.

`node capture-references.mjs "Worthy Habits"` regenerates the whole sheet, so all 22 were
re-shot and then pixel-diffed against pre-edit copies: **21 of 22 are pixel-identical
(0 differing pixels each)** and only `habHold` moved (43,505 px, 3.09% of its own raster).
The 22 shasums all changed — PNG encoder non-determinism, not pixels — so the 21 were
RESTORED byte-for-byte from the backup and re-verified by `shasum`, along with
`reference/captured.json`, which the script rewrites to the filtered sheet.

Measured, same build (binary `shasum b5a82dda2225144e69747650b1803f24fffb1af9`), same lane:

```
habHold       3.68  ✗   ->   1.87  ✓      (habHoldClear 1.17, habLifted 0.96, habBind 3.20 — all unchanged)
```

1.81pp of the old number was the stale reference. The residual 0.45pp over Phase 9b's
line-suppressed 1.42 is the added sentence's own per-glyph residual, now present on both
sides.

2026-09-07 — **Phase 10 CLOSED, and the program is built: 99 of 99 nodes on the
router, 75 of 99 within gate.** Task 0(b) `8025555` (outline pill border alpha
per node — 02-TOKENS §5 names one value where the markup draws five: 0.15 for
the four degraded tab states, 0.30/0.28 Habits, 0.40 `obVerified`/`homeUnreadable`,
0.55 Manifesto beats, 0.62 signIn; `borderAlpha:` parameter, `nil` = the table).
`626e02b` profile 2.62 / setLinked 1.29 / setPresets 0.79, `0ea4f33` setHistory
1.03 / setData 2.19 / setDelete 1.48 — **six of six inside gate**. Floor
1674 -> **1729** in `49e312f` (+55 = 9 + 24 + 22), 56 mutants in eight batches.
Full account in `phase10-report.md`.

Three findings worth carrying past the program:

* **Correcting a token can COST pixels, and that is not a regression.** Task
  0(b)'s three corrected pills each measured WORSE after the fix (manifesto
  2.71 -> 2.74, obVerified 4.56 -> 4.61, homeUnreadable 4.40 -> 4.45) while
  direct ink sampling proves the fix right (reference stroke peak 122 vs a build
  that went 62 -> 115). A 0.15 stroke is too faint for the program's standing
  ~0.5-1pt registration residual to register as a differing pixel; a 0.40 one is
  not. No screen changed pass/fail.
* **A 1.00% screen can be plainly wrong.** `setHistory` repeats the label "Deep
  work" and the first build keyed its list on the label, so SwiftUI drew row 1
  twice — wrong duration, wrong date, "stepped away" absent — at a PASSING 1.00%.
  Caught by reading the side-by-side. The fix costs 0.03pp and is worth it.
  `RedesignLedgerRow` had carried a UUID for this exact reason since Phase 7.
* **A mutant that does not compile has proved nothing.** Two of the 56 failed to
  build and were replaced rather than counted, and one (the `borderWidth > 0`
  guard) SURVIVED because `Color.clear.opacity(0.9)` is still clear — the guard
  is defensive, not load-bearing, and the pin was re-aimed at the invariant it
  actually holds. Same class as 9b's K3/L1.

The program's oldest tripwire — `DebugScreenRouterPinTests`' "a known node still
resolves to the placeholder" — took its fourth and last dated correction and was
retired into its opposite: every one of the 99 `ScreenNode` cases now resolves to
a real screen, and `DebugScreenRouter.resolve`'s `default:` arm is gone, so the
switch is exhaustive by construction.

Divergences added to the standing list: 02-TOKENS §5's single outline alpha and
its Destructive row (rouge FILL, paper ink, per markup + reference +
10-settings.md); the profile chevron's `viewBox` (declared 24-unit, rendered at
scale 1.0 in its 8x14 box); no 0.56 ink rung; no 14pt radius; no Bold-19 rung;
the "Sign out" pill's 0.80 ink; `profileMeta`'s props-blob default vs its
component fallback; 10-settings.md's CAPS row values vs the source's sentence
case; and `06-SCREEN-INDEX.md`'s Phase 7 table still listing setData/setDelete.
FLAGGED FOR THE FOUNDER: `setData`'s four storage claims are reproduced from the
prototype and are NOT-YET-CHECKED against the shipping services, which this lane
is forbidden to read.

Next: the whole-branch review + coverage matrix + engine port-forward plan, and
the 24 screens still over gate (six of them the Phase 5 placeholder-photography
item, three the Clarity-family residual, the rest the standing per-glyph and
registration residuals).

2026-09-07 — **Fix round on the whole-branch review (`48d52ac`).** Five HIGH closed, six
MEDIUM fixed, five MEDIUM stated as decisions, one out of bounds. Commits: `5f396c6` H-1
(VoiceOver actions on the three drag-only confirm controls; pixel-neutral, 0 differing px on
all five affected nodes) · `b0a530d` H-2 (Lucide `arrow-left` ported as a `Shape`, on BOTH back
chromes — the review named one; reference ink box 13.00 x 11.00pt, build was 9.67 x 17.00
(spine chevron) and 18.00 x 14.67 (session SF arrow), now 13.00 x 11.33) · `d15316d` H-3
(conditional `fixedSize` on the tab labels; five `frameWidth = 402` literals to
`containerRelativeFrame`) · `cca6f16` H-4 (45-row byte-verbatim Home copy table) · `20254aa`
H-5 (the attribution register + two measured paywall fixes) · `d9193f3` MEDIUM · `c67ea29`
floor 1729 -> **1764**.

Program **75 of 99 at entry and at exit** — `paywall` 3.59 -> 2.74 is the only material move
and it remains 0.24pp over. Nothing regressed.

Four corrections to the review itself, each measured:

* **H-2 does NOT move the numbers.** `charityPicker` stays 8.09 and `appSelection` stays 3.37;
  in the glyph region each went 134 -> 124 differing pixels. A chevron and an arrow's head
  occupy nearly the same ink, so a defect obvious to the eye is worth ~0.01pp. That is the
  strongest argument in the round for H-4's copy pins.
* **The AX5 Home clipping was the TAB BAR, not the 402pt frames.** `homeIdle-AX5.png` is
  byte-identical (`shasum 56d187ea55`) with the tab-bar fix alone, with it plus one container
  change, and with it plus all five. `TitheTabBar` is a sibling of the Home content in the
  root `ZStack`; its `.fixedSize()` labels made the BAR wider than 402, the ZStack took that
  width, and the screen centred the lot — which is why every line lost its LEFT edge.
* **`maxWidth: .infinity` is NOT equivalent to `frame(width:)`.** Tried first for H-3(ii), it
  moved ten nodes by 4.5-38.5% because it changes what is PROPOSED to children.
  `containerRelativeFrame(.horizontal)` is 0 differing px on all 99.
* **The ledger's residual class summary was incomplete.** Photography is 8 of 24, not six, and
  three classes it did not contain account for 8 more. Full table in
  `.planning/redesign/attribution-register.md`.

Two process rules learned the hard way and now pinned:

* **A rasterising pin can pass with its own fix reverted.** Three Dynamic Type harnesses were
  built and all three rejected as vacuous — one read the glyph row, one ignored
  `.environment(\.dynamicTypeSize,)` for font scaling and passed with the fix OFF, one returned
  the same number for every size category. What shipped pins the mechanism; the rendering is
  verified by the capture loop.
* **A mistyped `-only-testing:` class name runs ZERO tests and reports `TEST SUCCEEDED`.** The
  M-6 mutant first read as surviving for exactly that reason, and was caught by reading the
  executed-test count, not the verdict.
2026-09-07 — Whole-branch review 48d52ac: WARN (0 CRITICAL, 5 HIGH, 12 MEDIUM, 9 LOW). Fix round
5f396c6..6089b68: all 5 HIGH closed (VoiceOver actions on hold/slide; Lucide arrow-left back glyph;
Dynamic Type tab labels + containerRelativeFrame; 45 Home copy pins; attribution register for all 24
over-gate nodes), 6 MEDIUM fixed, 5 deferred as named decisions (M-4 type rungs, M-5 pill row, M-8
gutters, M-10 file split, M-11 charityPicker CTA = FD-13), M-9 CLAUDE.md correction filed. Floor
1729→1764 (+35; 28/29 mutants killed, 1 recorded no-op). Program 75/99 unchanged by the round
(paywall 3.59→2.74). AX5 NOT fixed on fulfill, habHold, commitReview (bottom inset / unscrimmed
photo) — open. FD-16 APPLIED (founder 2026-09-07 "re-tier the four"): photo-screens.json +
shieldConfirm/conseqConfirm/commitPaths/commitReview; tracked copy added to tools/redesign-diff and
to verify-parity.sh. compare.mjs --all on existing shots: 22 not passing → 77/99. Your Data claims
check memo (main checkout .planning/redesign-setdata-claims-check.md): 1 FALSE, 3 PARTLY TRUE; counsel
flags (privacy manifest vs "on device"; delete leaves history + billing; Export has no implementation)
— founder + engineering cross-check in progress; copy locked, untouched. Scoped re-review dispatched.
2026-09-07 — Scoped re-review 61c9585: APPROVE (0 CRITICAL / 0 HIGH; 3 new MEDIUM, 5 LOW).
H-1 closed (note: the 900ms dwell is bypassed on the assistive path — `confirmWithoutHold()` —
FOUNDER DECISION filed); H-2 closed as scoped (7 `chevron.left` back controls remain outside the
pin → polish round); H-3 partly (fulfill/habHold/commitReview AX5 residuals handed on); H-4, H-5
closed. 77/99 with FD-16. ROUTER-LEVEL VISUAL LAYER COMPLETE. Next: integration reconnaissance
(read-only) → founder proposal (approaches + recommendation) → spec → plan. Polish round items:
7 chevrons, 3 AX5 residuals, 3 new MEDIUM, 5 LOW.
2026-09-07 — Polish round `5dd7515..HEAD`: every re-review residual closed or filed.
**H-2 back glyphs — the review's premise was wrong and the markup says so.** The corpus carries
BOTH Lucide shapes, so only ONE of the seven surviving `chevron.left` back controls was the
defect: `Tithe Permissions.dc.html:38` draws `arrow-left` (ported to `TitheBackGlyph`); the other
six draw `chevron-left` at `Tithe Manifesto.dc.html:49`, `Tithe Shield.dc.html:110`,
`Tithe Commit Flow.dc.html:146/172/240` and `Tithe Link Account.dc.html:41`, each now on a CITED,
two-way allow-list in `BackGlyphPinTests`' new disk sweep. The `permissions` node captures at
`step == .screenTime` where the back control is not drawn, so no reference pictures the fix; it
was verified by driving the screen to step 2 — ink box 13.33x11.33pt against an expected
13.08x11.42, centred at (39.83, 87.83) against (40, 88).
**H-3 AX5 residuals — reachable.** New `TitheAccessibilitySizeFallback` (the house `ExitGateBody`
pattern) on `fulfill`, `habHold`, `commitReview`. Bottom-inset ink at AX5: fulfill 5,359→0,
habHold 12,920→0. L and XL are 0.0000% before vs after on all three — the modifier returns its
content untouched below `isAccessibilitySize`, so the default is unchanged BY CONSTRUCTION.
Reachability driven on the simulator, not inferred; `TitheSlideToCommit`'s DragGesture confirmed
still live inside the AX5 ScrollView. **`commitReview` is NOT clipped at any size** — measured;
its residual is the note's contrast on the unscrimmed photograph, a SCRIM DECISION, filed.
**RR-1 the assistive dwell: behaviour untouched, record corrected, FOUNDER DECISION written up
with three options** (polish-round-report §4). **RR-2** the "corpus carries exactly one
accessibility string" claim was false in shipped source — dated correction with a fresh count
(54 `aria-*`, 25 distinct `aria-label`); H-1's conclusion survives, checked not assumed; the
corpus's own a11y spec is now a named open pass. **RR-3** the duration ceiling now SWEEPS the
tree (9 constants) instead of reading five named ones — the gap was demonstrated, not asserted:
reverting `stepDuration` 0.42→0.44 left the old rule green. LOW 1-5 all fixed, including four
citation drifts each re-read at the source and corrected with a dated, visible note (LOW-4 also
corrects the "45-row" copy table to 46 in the report, in `ship-check.sh` and in the assertion).
Floor 1764→1773 (+9, exact: 9 added `func test`, 0 removed). 10 mutants in 6 batches, ALL KILLED,
no shared detectors, every file restored shasum-verified, executed-count + detector name read out
of the result bundle on every run. Suite 1773 · 1769 passed · 4 skipped · 0 failed.
**Program 77/99 unchanged — no node moved at the captured size** (all 99 re-captured; 93 at 0px
first pass, five more at 0 on re-capture, `splash` the documented animation noise, `shieldConfirm`
1px). `verify-parity.sh` OK on all three tracked files. Evidence:
`polish-dynamic-type-grid.png`, `polish-ax5-reachability-fulfill-habHold.png`,
`polish-permissions-back-glyph.png`. Still open: the assistive dwell (founder),
`commitReview`'s scrim, the corpus a11y pass, the six SF-vs-Lucide chevrons, Permissions' "Later"
`arrow.right`, and the 22 screens over gate.
2026-09-07 — Polish round 4dca549..78f04bd (floor→1773, +9, 10/10 mutants killed). Back glyphs:
review premise wrong — corpus draws BOTH Lucide arrow-left and chevron-left; only PermissionsScreen
was a defect (ported); six chevron sites kept with citations, two-way allow-listed pin. AX5 fallback
(shipped ExitGateBody pattern) on fulfill/habHold → reachable, 0.0000% at L/XL; commitReview's AX5
"residual" is contrast on the unscrimmed photo (scrim = design decision), not clipping. RR-1 founder
decision written (3 options; controller put option 1 to the founder). 77/99 unchanged; all 99
re-captured at 0 px. Integration recon 0c7e14d: 83 shipped counterparts / 16 new surfaces; old lanes
123 commits (70 non-visual / 16 mixed / 37 visual); mainline merge = 1 docs conflict; recommendation
(C) mainline-first put to the founder — AWAITING APPROACH RULING. TITHE.md amount range corrected on
mainline (9c64b30). Follow-ups in scope: port Lucide chevron-left metrics on the six kept sites +
Permissions "Later" arrow-right; accessibility pass against the corpus's aria-* spec (tab bar, spine,
splash progressbar, manifesto tablist) — never checked.
2026-09-07 — Glyph-metrics + a11y-corpus round 83167a9..HEAD (floor 1773→1791, +18; 19 mutants in 7
batches ALL KILLED + 1 recorded survivor). **Glyphs:** the six kept chevrons and Permissions' "Later"
arrow-right ported as Shapes at each site's own cited size/stroke (1.6 on four, 1.7 on three — the
corpus draws two widths); ink boxes go 9.67×17.00 → 6.00×11.33 against a 6.00×11.00 reference on the
four commit/shield sites, 8.00×14.33 → 6.33×11.00 on linkConsent, 13.67×11.00 → 11.00×9.67 on the
forward glyph (measured by driving Permissions to step 2, since the node captures step 1 and draws
neither control). Six nodes moved 325–561 px each (0.010–0.018%); compare.mjs moves 0.01pp on five
and 0.00 on two — H-2's "the percentage is a poor detector for a wrong drawing" reproduced. Pass
count **77/99 unchanged**, 22-over-gate membership unchanged. Chevron allow-list now EMPTY, still
two-way; a second two-way list confines SF `arrow.right` to the two cited component sites (spine
Skip, slide knob — the knob's markup is a DIFFERENT path, `M5 12h13…`). **A11y:** the corpus's own
spec extracted (64 semantic attributes: 54 aria-* / 51 aria-label / 25 distinct values / 10 roles,
reproducing RR-2's counts) and checked row by row — 25 out of scope (5 shipped SplashView, 3
prototype harness, 17 controls not built), 39 in scope: **20 already met, 19 fixed**. Biggest hole:
the tab bar carried NO semantics at all on every tab-shell node (now grouped + named + `.isSelected`;
deliberately NOT `.isButton`, since the bar has no action closure). Also fixed: manifesto's back is
"Previous" not "Back" (`:48`), its progress row's container name "Progress" + per-beat value; every
brand mark was `.accessibilityHidden` where the source declares `role="img" aria-label="Tithe"` (new
`TitheMarkAccessibility`, 6 sites — SignIn's was doubly wrong); the week grid's 16 event blocks were
unlabelled shapes; the Community feed lacked the image trait. **Pixel-neutral proved: 99/99 at 0 px,
splash included.** FOR THE FOUNDER: `Tithe Tabs.dc.html:788` names the Schedule tab "Calendar" — the
accessible and visible names differ IN THE SOURCE, a WCAG 2.5.3 failure, reproduced verbatim per
"ground truth wins" and flagged for reconciliation in the prototype, not in Swift. New residuals,
each measured: linkConsent's back/progress row renders 62pt too high (under the status bar) where the
reference draws it at y 84..95; manifesto draws its back control on beat 0 where the source sets
`prevOpacity: 0`; manifesto's chrome sits 24pt high / 2pt left of `:48`; the four commit/shield
chevrons sit 2pt above their reference positions (unchanged by this round); the shipped SplashView
implements neither the corpus's only `role="progressbar"` nor its lockup's `role="img"` — outside
this lane's allowed paths. Report: `.planning/redesign/glyph-a11y-round-report.md`.
2026-09-07 — Glyph-metrics + a11y-corpus round 7d8aef1..ecf9d32 (floor→1791, +18; 19/19 mutants
killed). Six nav chevrons + Permissions "Later" arrow now match source geometry (ink boxes within
0.33pt); six nodes moved 0.01–0.02%. Corpus a11y: 64 rows, 39 in scope, 20 met, 19 fixed, 1
build-exceeds-markup (.isSelected on active tab); 99/99 pixel-neutral. FOUNDER/DESIGNER: Tabs:788
`aria-label="Calendar"` around visible "Schedule" = WCAG 2.5.3 failure in ground truth; reproduced,
flagged. Shipped SplashView lacks the corpus's progressbar/img roles (outside lane). Measured
defects handed on → geometry round: linkConsent back/progress row 62pt high (padding.top 4 vs
statusRowHeight+backRowHeight); manifesto back control shown on beat 0 (source hides) and chrome
24pt high / 2pt left of :48; four commit/shield chevrons 2pt above reference (backTop). Two SF
arrow.right sites allow-listed (spine Skip; slide knob draws a different path — do not port blind).
2026-09-07 — Nav-chrome geometry round 8469842..47bde1e (floor→1798, +7; 7/7 mutants killed;
77/99 program pass count unchanged, 22-over-gate membership unchanged). Three defects handed on
by the glyph round: TWO were real and are closed, ONE was a measurement artifact and is
disproved. (1) `linkConsent`'s back/progress row is the frame column's SECOND child
(`Tithe Link Account.dc.html:28`), so its top edge is the 62pt status row (`:30`) plus its own
`padding:4px` (`:39`) — it carried the 4 alone; chevron ink centre 26.17pt → 88.17pt, out from
under the real status bar and the dynamic island (which was painting over progress bar 1);
node 4.27% → 4.09%, the 50-100pt band 3,598 → 1,179 px with every other band byte-identical.
`grep` finds no sibling screen with the same row. (2) `manifesto`'s chrome was at 64/16 out of
`02-onboarding.md`'s row (which gives one row two origins); `:48`/`:52` say 88/14 and the node
outranks the section doc — Skip's ink centre 88.50pt → 112.50pt; and `:121`'s
`prevOpacity: i === 0 ? 0 : 0.72` now hides the back control on beat 0, the beat the reference
captures and where it draws no ink at all; node 2.73% → 2.67%. `manifesto` is the only manifesto
node the router exposes. (3) The four commit/shield chevrons are NOT 2pt high: measured in both
axes they are their markup's exactly (139.00/79.00/87.00/87.00 against a markup 139/79/87/87)
and the horizontal column agrees to the hundredth. The 2pt is the REFERENCE PNG's own frame
offset — a 1pt page-ground lip plus the `[data-screen-label]` element's 1px border — measured
three ways: the live DOM through the same Playwright path `capture-references.mjs` uses (every
back button's border-box top is its markup top + 1), the reference's own pixel structure (rows
0-1 page ground, rows 2-3 border ink), and every other top-anchored element on those screens
(shieldConfirm's wordmark: ref 134..147 vs build 132..145). Nothing changed; the constants are
pinned to their source lines so a later round cannot "fix" the phantom. `compare.mjs` crops the
lip and keeps the border, so a 1pt vertical misregistration is program-wide and belongs to
`tools/redesign-diff/` (parity-tracked, untouched, OK on all three files). 96/99 nodes 0 px;
`splash`'s 1,639 px located to `x 151.3..250.3, y 816.0..817.7` — the progress bar's
elapsed-time fill, not code. NEW measured residuals handed on: linkConsent's type leading is the
whole of its 4.09% (head 32.00pt pitch vs 35.2; row bodies 15.00 vs 21.75 — no `.titheLineBox`
on the 15pt `.custom` Text — accumulating to 54.67pt by row 3); manifesto's dots row is missing
`:69`'s 44pt button height, putting the dots 18.00pt and the CTA 37.83pt low (13,165 px, 35% of
that node's residual, and a tap-target question too); manifesto draws no Tithe wordmark where
`:46` puts one at 155/106, 92 x 11.56. PROCESS: a second writer committed `f1b8949` onto
`redesign-2026-09` while this round was running — disjoint files, but a one-writer-per-branch
exception, recorded. Report: `.planning/redesign/nav-geometry-round-report.md`.
2026-09-07 — Nav-chrome geometry round 8469842..17f171b (floor→1798, +7, 7/7 mutants killed).
linkConsent back/progress row 26→88pt (ref 89.5), 4.27→4.09; manifesto beat-0 back hidden + Skip
chrome to :48, 2.73→2.67. Defect 3 DISPROVED: the four chevrons match markup exactly; the 2pt is the
reference's own frame offset. PROGRAM-WIDE TOOL FINDING: compare.mjs crops the 2-row page lip but
keeps the frame's 1px border rows → every node compares ~1pt misregistered vertically (the "~1pt
high" residual carried since Phase 5). Controller ruling (same class as island/corner/lip masks):
crop the border rows too, isolate before/after on existing shots, re-diff — next visual round.
Measured follow-ups: linkConsent row Text lacks .titheLineBox (15 vs 21.75pt pitch, 54.67pt by
row 3); manifesto dots row missing :69's 44pt button height (dots 18pt / CTA 37.8pt low; tap-target
issue); manifesto missing the Tithe wordmark at :46 (155/106, 92×11.56). One-writer exception on
record: controller docs commits f1b8949/48885fe landed during the round (disjoint files).
2026-09-07 — Registration round 128941c..70ee319 (floor→1807, +9, 10/10 mutants killed).
PART A, compare.mjs, program-wide: measured three ways (live DOM through capture-references.mjs's
own path; the raster's row/column profile; two geometric landmarks) that the `[data-screen-label]`
frame is border-box 402x874 with a 400x872 content box, and the IMPORTED SCREEN inside it sits at
`top 1, left 0, 402 x 874` — full width, offset height. So the old border-box crop landed every one
of the 99 nodes ~1pt low in the vertical, and NO column crop is correct (the side borders overpaint
the screen instead of displacing it; a column-shift sweep minimises at 0 on every unambiguous node).
No scale misfit exists: 804 = 402pt and 1748 = 874pt at exactly 2 px/pt, so no resample. The crop
now takes the 1744 rows starting 2 device rows below the border-box top (4t/2b top-lip, 2t/4b
bottom-lip); the shot is sampled to the frame's full 1748 rows and then sliced. Given up, stated:
the screen's last 2pt, which the frame clips and its bottom border overpaints. Isolated on the
EXISTING shots: pass 77/99 → 81/99 (photo 29→30, text 48→51), 89 improved, 10 worse by ≤0.16pp,
mean −0.371pp, four flips to PASS (clarNormal habBind obVerified paywall), none to FAIL.
PART B: linkConsent's head/row-title/row-body line boxes per :50/:61-81/:62-82 — the head's pitch
32.00→35.33 (ref 35.00), the row bodies 15.00→22.00 (ref 22.00), and row 3's accumulated 54.67pt
error closed to 1.67; 3.76→2.69 (still over the 2.5% gate). manifesto's dots row per :69/:67 — 44pt
buttons at gap 0, which is the row's height, its 44pt pitch AND the WCAG 2.5.8 tap target the bars
never were: dots 20.00pt low → 0.67, CTA label 39.00pt low → 0.83, centres within 0.33pt; and the
wordmark at :46 that the build drew nowhere, now 106.00..117.67 at x 155.00..247.00 against a
reference 106.00..117.00 at 155.00..247.00, drawn with the existing TitheWordmark (11.56 × 597/75 =
92.02pt, :46's 92) — no asset minted. manifesto 1.74→1.13. Band attribution on both: every band
outside the touched elements byte-identical. 99 nodes recaptured, 94 at 0 px; only linkConsent,
manifesto and splash's known progress fill move in the whole programme; pass count 81/99.
NEW measured residual handed on: a ~0.7–1.7pt build-side offset on top-anchored TEXT that three
independent SVG landmarks (shieldConfirm/setHistory/manifesto wordmarks and chevron) do NOT carry —
it is the type layer placing glyphs lower in the line box than CSS, worth ~1pt of edge on every text
run, and the largest single remaining term. Also: the 1.6s capture settle used by earlier loops
catches linkConsent mid-fade (98.66% between two captures of one binary); 4.0s reproduces at 0 px.
PROCESS: RedesignDiffToolPinTests pins compare.mjs by source substring, so the Part A rename broke
it; the pin update was folded into the Part A commit by amend rather than left red in history.
Report: `.planning/redesign/registration-round-report.md`.
2026-09-07 — Registration round 128941c..22a385e (floor→1807, +9; 10/10 mutants). MEASURED: the
reference frame is border-box 402×874 with the imported screen at top 1/left 0 → crop 1744 rows
from the screen origin (4t/2b or 2t/4b per lip side), NO column crop (left border overpaints, does
not displace; shift sweep minimises at 0). Isolated on existing shots: 77/99 → 81/99 (photo 29→30,
text 48→51; 89 improved / 10 worsened ≤0.16pp; four flips to pass: clarNormal, habBind, obVerified,
paywall). SVG landmarks now 0.00pt; TEXT landmarks +0.83..+1.67pt program-wide → SwiftUI glyph
placement in the line box vs CSS — belongs to TitheLineBoxModifier; measure against CoreText ascent
before nudging (next visual item, Part 2). Part B: linkConsent 4.09→2.69 (over; text-wrap:pretty on
row 2 next); manifesto 2.67→1.13 (dots 44pt = WCAG 2.5.8 tap target; TitheWordmark restored).
Given up: the screen's last 2pt (frame clips them) — recovering needs capture-references to shoot
the imported screen (founder-scoped). Capture settle must be 4.0s (1.6s caught a mid-fade).
INTEGRATION PART 1 (SDD ledger mirrored): Task 2 complete c5ad04d/920316f; Task 3 complete 97574d4/
7f3ee96 (rulings R1/R2: sweep adapted, library copy + 3 pins, 8 quiz tests deferred); Task 4 complete
5a0e81e/b90b2b3; C1 FAST-FORWARDED into ui-ux-audit-polish (d518134→b90b2b3, floor 1349, no push).
Task 5 (community rules) running on port/community-rules. Task 1 (Release boundary) starting on
this branch now that the registration writer is done.
2026-09-07 — INTEGRATION PART 1, Task 8 (C4): mainline merged INTO the redesign branch. Merge
commit 8632f99 (parents 2eb3caf redesign, 6e591ff ui-ux-audit-polish), `--no-ff`, floor 1809→1865.
Every engine the Part 2 wiring consumes now exists on redesign-2026-09: HabitsService + SchemaV5
(inert — `isBindingSchemaLive = false`, HabitsService.swift:93), the isolation sweep, HabitCategory
library copy + HabitsQuizCopyTests, SharedMoment + CommunityFeedService + Firestore rules/emulator
suite, FitnessStandingKind.alert + the FitnessDebt Day-10 half + FitnessDebtDayTenTests, AuditResult,
and the OnboardingState/StartingScheduleBuilder hunks; plus the C1–C3 port reports and the two
money-path proposals, carried as proposals and NOT applied. TWO conflicts only — the recon's four
over-predicted: HabitsView.swift never conflicted (mainline does not touch it, so the redesign's
`.faintPreRedesign` call-site patch stands untouched) and project.pbxproj auto-merged. RESOLUTIONS:
`scripts/ship-check.sh` — kept BOTH lanes' history blocks verbatim (redesign registration/polish
rounds above, mainline habits/community/Day-10 block below), one pair of assignments, MIN_BACKEND_TESTS
takes mainline's 104, MIN_IOS_TESTS re-measured on the merged tree. `Tithe/TitheApp.swift` — took the
redesign's extracted `gatedRootContent` for the conflicted gate-4 branch and applied mainline's
`.environmentObject(habitsService)` to the tab shell inside `gatedRootContent` (TitheApp.swift:594);
mainline's `@StateObject habitsService` and its `HabitsService()` + `configure(modelContext:)` init
setup auto-merged; the `#if DEBUG` DebugScreenRouter branch is untouched and deliberately does NOT
receive the environment object, so no router screen may depend on it (verified: the router still
launches every node). `Tithe.xcodeproj/project.pbxproj` — auto-merge verified by set comparison, not
by eye: 399 (ours) + 9 new from theirs = 408 Sources registrations, nothing missing from either
parent, nothing invented, and the six intentional multi-target duplicates unchanged; plutil -lint OK,
`xcodebuild -list` parses. `.planning/redesign/progress.md` did not conflict (mainline has no copy).
No money-path file was touched by the merge (SessionService, ConsequenceService, ConsequenceRecord,
FitnessExitDecisionView, ConsequenceConfirmationView all absent from the merge delta), as expected.
VERIFICATION: Debug build SUCCEEDED, Release build SUCCEEDED, full suite `xcrun xcresulttool get
test-results summary` = 1865 total, 1861 passed, 4 skipped, 0 failed — exactly 1809 + (1377 − 1321),
so no test class was double-counted (a duplicate-symbol build error would have surfaced first) and
none was lost. VISUAL 0-CHANGE: all 99 nodes recaptured at the 4.0s settle against a pre-merge
baseline captured from the same binary lane at 2eb3caf (`build/shots-pre-c4/`); 99/99 at 0 differing
pixels, and `node compare.mjs --all` is byte-for-byte identical to the pre-merge table — still
`18 screen(s) not passing.`, 81/99, every percentage unchanged. The 0-px harness was sensitivity-
checked against a synthetic single-flipped-pixel copy and reported exactly 1 px, so the null result
is a measurement and not a silent no-op. Next: Part 2 wiring plans (C5–C7), which map these merged
symbols onto the redesign screens.

## CORRECTION 2026-09-07 — the `#Preview` fencing house rule (Part 1 review MEDIUM-3)

The Part 1 Task 1 ruling recorded in the SDD ledger
(`.superpowers/sdd/2026-09-07-redesign-integration-part1/progress.md`) read:
"house style — `#Preview` blocks in redesign screen files are fenced
`#if DEBUG … #endif`". That line is **superseded, not deleted** — it does not describe
the tree. Measured on the merged tree: 51 files under `Tithe/Screens/Redesign/` and
`Tithe/Components/Redesign/` carry `#Preview` blocks and **11** are fenced — precisely
the 11 that had to be, because they reference `ScreenFixtures` and Release would not
otherwise compile. Read literally, the old line tells a future engineer that the
40-file majority is in violation. It is not.

**The rule, restated as the narrower true one (per CLAUDE.md's dated-visible-correction
requirement):**

> A `#Preview` that references `ScreenFixtures` — or any other `#if DEBUG`-only symbol —
> must itself be fenced in `#if DEBUG … #endif`. An unfenced `#Preview` over
> Release-safe symbols is fine.

Why it must be stated this way and not the broader way: `#Preview` bodies **do** compile
in Release. Task 1's own discovery disproved the brief's premise ("previews compile only
in DEBUG" was FALSE — Release failed with ~20 errors until the 11 files were wrapped).
So the fence is not a style preference; it is the compile boundary, and it binds exactly
when a preview reaches a DEBUG-only symbol.

This is now enforced, not merely written down: as of `6d3c8c5`,
`TitheTests/ReleaseFixtureBoundaryPinTests.swift` no longer exempts `#Preview` blocks
from its `ScreenFixtures.` sweep (Part 1 review HIGH-1). The pin's exemptions are the
`#if DEBUG` region and the comment — the two things that genuinely cannot reach the
Release compiler — which is precisely the rule above.
2026-09-07 — INTEGRATION PART 1 (C0–C4) COMPLETE. Final review 01f6a0d WARN → fix wave 6d3c8c5..7373215
(+ mainline port/ship-check-split 40680b3, 91b8775) → scoped re-review: all 7 findings ADDRESSED, no new
breakage. Ship branch ui-ux-audit-polish: d518134 → 91b8775 (three engine ports + ship-check split;
floors 1377/104; ship-check exit 0; NOT pushed; 50+ ahead of origin). Redesign branch: → 7373215
(Release boundary, merge of mainline @ 6e591ff, fix wave; floor 1866; ship-check exit 0; 81/99 at the
diff gate, 18 not passing). Founder-gated and unapplied: Day-10 SessionService proposal; fitness
single-unit proposal (apply by `git cherry-pick 739344a`); schema V5 enable; rules deploy; any push.
Part 2 entry criteria: `.planning/redesign/integration-part1-review.md` §9 + `part2-entry-notes.md`.
The SDD workspace's task reports are archived in `.planning/redesign/part1-task-reports/` (the
git-ignored workspace is deleted at closeout). Next: Part 2 plan 1 — Cold start + Onboarding wiring.

## 2026-09-08 — Part 2 plan 1 (Cold start + Onboarding wiring) COMPLETE

Commits a16f8f7..a136c69 on redesign-2026-09 (13 commits). Behind `REDESIGN_ENABLED` (Debug configuration only; Release byte-identical; two `#if` sites, Gate 1 and cover 1, each with a bare `#else`): 17 of 18 nodes wired on the shipped `OnboardingState` machine (appSelection deliberately stays shipped, founder question). 16 seeded-route captures byte-identical to their fixture-route captures. Suite 1907, floor 1907, ship-check green. Section report `part2-plan1-report.md`; founder questions `part2-plan1-founder-questions.md`; `must-fix-before-c7.md` started. SDD ledger (rulings R1–R26) and all task reports archived in `part2-plan1-task-reports/`. Live-walk evidence in `scratchpad/redesign-phase0-evidence/part2-plan1/`. Carry-ins for Plan 2 Task 1: R25 (hydration guard) and R26 (seed vs protected-data reload).

## 2026-09-08 — Part 2 plan 1a (appSelection two-state) COMPLETE

Commits b872d96..28ed3bb plus closeout on redesign-2026-09. FD-19/20/21 applied: appSelection is one screen with two states around the real FamilyActivityPicker; persistence on the shipped key with includeEntireCategory true; set state keyed off BlockedApps.hasSomethingToShield (P4). Prototype gained appSelectionSet (100 nodes); both references regenerated (98 other hashes changed; gate-equivalent by the 16-node recheck, P2 amended). Suite 1915, floor 1915, ship-check green. Report part2-plan1a-report.md; ledger (rulings P1–P9) and task reports in part2-plan1a-task-reports/. Pending: on-device pick; register §P follow-ups (emptied picker record; simulator hatch P6; back up reference/ before regenerating).

## 2026-09-09 — Part 2 plan 1b (permissions node completion) COMPLETE

Commits c22c647..6c65d3b plus closeout on redesign-2026-09 (12 commits from fc49cf8). The permissions node now runs as a pure view with state input (step, denied line, derived Done checklist, Health step only on the Fitness path) driven by a bridge, model and flow over the real services, with DEBUG seeds for every state (`-titheSeedPermissions <step> [-titheSeedPermissionsDenied] [-titheSeedPermissionsGrants a,b,c]`). Four more reference nodes in the drop (PR-4; 104 nodes; backups `.pre-plan1b.bak`, `reference.pre-plan1b/`). Five seeded-route captures byte-identical to their fixture-route captures; three under the 2.5% text gate, two attributed residuals (permissionsNotifications 3.23%, permissionsHealth 2.79%, ruling Q7). Live walk on the simulator proved the requesting state, the whole step-2 headline, Not now, Health on Fitness, derived Done rows, the hand-off to app selection, and the inline denied alert with re-request (PR-1); PR-2's settled line on the real route is verified in code only (a simulator never denies Screen Time). Full suite found two design-lint pins tripped by the rebuilt mocks (allow-lists widened, ruling Q10). Suite 1931, floor 1931, ship-check green. Report `part2-plan1b-report.md`; ledger (rulings Q1–Q19 and PR-1..PR-4), task reports, the final whole-branch review and its fix-wave report in `part2-plan1b-task-reports/`. Evidence in `scratchpad/redesign-phase0-evidence/part2-plan1b/`. must-fix-before-c7: items 1, 2, 3, 5 closed; 4 (revoked gate variant) and 6 (device pick) remain. Founder: G14 (which permission strings are final), G15, G17, P7, device QA.

## 2026-09-10 — Part 2 plan 2 (Branches, nine nodes) COMPLETE

Commits e56c23b..149a110 on redesign-2026-09 (33 commits including the C4 merge of mainline db476ac, which brought the founder's FD-22 and FD-23 conversions). Behind `REDESIGN_ENABLED`: the amount screen for both paths over one clamp (B1), the two-step fitness flow on the founder-ruled bands with a unit mapping and the single-unit save (B3), the charity picker rendering the shipped catalogue with the two shipped writes (B5), and a four-step link flow over `LinkAccountsBridge` with a DEBUG seeded conformer (B2, B6, S7); the live Plaid/Dwolla conformer is staged as a proposal (`proposals/2026-09-10-link-accounts-live-bridge.{md,patch}`, branch proposal/link-accounts-live-bridge at 13c12cd, reviewed) for the founder to convert, so `.linkAccounts` still shows the shipped screen by default. Nine seeded-route captures byte-identical to their fixture captures; live-route captures for fitTarget (policy band) and charityPicker (shipped names) labelled. Suite 2073, floor 2073, ship-check green. Report `part2-plan2-report.md`; ledger (rulings B1–B6, S1–S10), task reports, the final whole-branch review and its fix-wave report in `part2-plan2-task-reports/`. Founder: FD-24 (which five causes ship), FD-25 (linkComplete commitment act), the Task 6 conversion, FD-12, FD-13; the shipped `createDwollaFundingSource` returns false until gate 5. Next: Convergence (3 nodes), then Home (hard stop).

## 2026-09-12 — Part 2 plan 3 (Convergence, three nodes) COMPLETE

First session on the new Mac (Xcode 26.6, iOS and watchOS 26.5 simulators, the drop restored from the migration zip; the pre-work ship check was green at 2073). Commits f9e823f..HEAD on redesign-2026-09 (not pushed). Behind `REDESIGN_ENABLED`: `startingSchedule` as OB-1's hybrid (the shipped intake with one additive `onDraft` hook handing its draft to the node-grammar reveal; `RedesignScheduleRowMapping` for rows; the shipped `acceptAll` writes and the OB-1 earliest-hour handoff on "Looks right"; nothing on "Start from nothing"), `celebration` over that hour (`RedesignCelebrationMapping`, 12-hour bare number) with "Enter Tithe" completing onboarding, and `paywall` as `RedesignPaywallFlow` over a `PaywallBridge` (entry, once-only advance, in-flight and stale-after-Back guards, the shipped alert) with only the DEBUG seeded conformer on the lane; the live StoreKit conformer is staged as a proposal (`proposals/2026-09-12-paywall-live-bridge.{md,patch}`, branch proposal/paywall-live-bridge at 27f9b87, patch applies clean). Three seeded-route captures byte-identical to their fixture captures; compare.mjs 2.38 / 1.54 / 1.33, the registration-round values; live-route reveal and the shipped intake captured beside them. Independent review: 2 Important, 5 Minor, all addressed (pin for the shipped call site, fade on the step change, published advance flag, empty-draft accept, seed build inside the state-object closure, comment, nil hour on "Not now"). Suite 2124, floor 2124, ship-check green. Report `part2-plan3-report.md`; ledger (rulings C1–C6, S1–S5) and task reports in `part2-plan3-task-reports/`. must-fix-before-c7: items 8 (intake in shipped chrome) and 9 (paywall live bridge) added. Founder: FD-28 (intake source), FD-29 (restore control), FD-30 (store-unreachable state), the two bridge conversions, the developer-directory switch on the new Mac. Deferred: the interactive live walk of the hybrid. Next: Home (11 nodes, founder hard stop).

## 2026-09-12 — Part 2 plan 4 (Home, eleven states) WIRED, founder hard stop open

Commits 3e99c6c..HEAD on redesign-2026-09 (not pushed). Behind `REDESIGN_ENABLED`, inside the shipped `HomeView` (ruling H1: the orchestrator, its covers, refresh and money-path actions untouched; three flag sites): `RedesignHomeMapping` renames the shipped resolver's answer case for case and builds the eleven content strings through the shipped formatters (empty = absent module; the outstanding figure joined to the session that ended at the record's trigger, H8); `RedesignHomeFlow` renders one redesign view per state with the shipped closures on the screens' new additive action parameters; the shipped tab bar stays the functional one (H2, `showsTabBar`). `HomeSeed` captures: `-titheSeedHome <node>` (fixture values on the real route), `-titheSeedHomeUpcoming`, `-titheSeedHomeDebtDays`, `-titheSeedHomeCoverHidden`. Nine states captured through Gate 4 (fixture / seeded / live each); `obPending` byte-identical, the other eight 76 to 127 px on glyph edges (fixture-vs-fixture 0; the tab shell's sub-pixel text phase, FD-33); no compare.mjs value worse than recorded. Two states masked by shipped covers (`homeFailure` by cover 1, `homeReclaimed` by the terminal cover, FD-33). Suite 2151, floor 2151, ship-check green (script defaults). Report `part2-plan4-report.md`; review packet `part2-plan4-review-packet.md` (published). must-fix items 10 and 11 added. Founder: H1, H2, FD-31, FD-32, FD-33, the "T" monogram; live walks pending the developer-directory switch. Session finding: `simctl spawn defaults write group.X` does not reach the app-group container (S3). Next, after the ruling: Session loop (17 nodes, the second hard stop).
