# The copy test's cuts — plan report

**Plan** `.planning/plans/2026-09-16-copy-test-cuts.md` · **Register** FD-85 · **Branch**
`redesign-2026-09` · **BASE** `104df91` · **Commits** `b5b5439` (Task 1), `7766dbc` (Task 2),
`f4dff71` (Task 3), `0be6073` (fix round 1), plus this close-out.
**Audit** `.planning/audits/2026-09-16-copy-test-pass/` · **Task 4 (the rewrites) is DEFERRED**,
waiting on the founder's word for P-29 to P-36.

Claims are labelled. *verified-in-code* = a `file:line` under `Tithe/` or `TitheTests/` read at
this commit. *verified-by-measurement* = a number produced by a tool run in this plan.
*asserted-by-others* = carried from a task report or a ruling, quarantined as theirs.

---

## 1 · What this plan was, in one paragraph

The three-question copy test read 905 registered strings across seven surfaces and failed 47. The
founder exempted 13, leaving **34 in scope** (`pin-survey.md`: `failures.json` rows 0,1,2,3,6,8,9,
10,11,13,14,15,16,17,25–38,41–46, 0-based). The plan split them: cuts, dedupes and truncations need
no new word and landed in Tasks 1 to 3; rewrites mint member-facing copy and therefore go through
the register as P-items and land in Task 4, which has not run. **Twenty of the 34 landed — 16 cuts, 2 truncations, 1 reuse, 1
recorded keep. Fourteen are open — eleven queued as P-items on the founder's desk, and three (§2c)
in no queue at all.** §2 is the finding-by-finding accounting, and §2c is the part of it that is a
gap in the plan rather than a deferral.

---

## 2 · The 34 findings and their outcomes

Indices are `failures.json`'s own **0-based** row numbers, the numbering Task 0's survey and Tasks 2
and 3 used. (Task 1's report numbered its nine findings 1–9 locally; that local numbering is not
used here.)

### 2a · Landed — 20 findings

| # | string / constant | recommended | what actually happened | task / commit |
|---|---|---|---|---|
| 1 | "How much practice you want to hold." `Copy.paceSub` | CUT | **cut**, with its headline-to-sub rung | 1 `b5b5439` |
| 2 | "Keep what fits. Swap what doesn't." `Copy.proposalSub` | CUT | **cut**, with its rung; `proposalFootnote` untouched | 1 `b5b5439` |
| 3 | "Small, repeatable actions that compound." `Copy.habitsSub` | CUT | **cut**; head block collapsed from two rungs to one | 1 `b5b5439` |
| 6 | `Copy.bindFootnote` | DEDUPE | **cut as a dedupe** — the same fact survives on the same screen as `Copy.bindFacts` row 3, untouched | 1 `b5b5439` |
| 8 | "22 habits, written small on purpose." `Copy.librarySub` | REWRITE | **TRUNCATED to "22 habits."** under Ruling P-1 — clause 1 kept with its own stop, the joining comma dropped, no word minted | 1 `b5b5439` |
| 9 | "Nothing here says it the way you would." `Copy.writeYourOwnLine` | KEEP (marginal) | **kept**, recorded as a graded keep in its own doc comment, equality pin left standing | 1 `b5b5439` |
| 10 | "Your own words" `Copy.customEyebrow` | CUT | **cut**, with its `HabitsEyebrowRow` and `eyebrowGap` | 1 `b5b5439` |
| 11 | "Small enough to do today. Worded however you'd say it." `Copy.customSub` | REWRITE | **TRUNCATED to "Small enough to do today."** under Ruling P-1 | 1 `b5b5439` |
| 13 | "Finished at 21:22." `HomeReclaimedScreen.subLine` default | REWRITE | **defect D-1 fixed** — the fixture literal is no longer the parameter default; the flow passes the record's own end stamp and nothing renders with no stamp | 3 `f4dff71` |
| 14 | "Complete the transfer you set." `completeTransferNote` | REWRITE | **REUSED** under Ruling R-C13 — the card names `CopyBank.Obligation.refusalNotice` and renders its second clause; no literal in the screen file, no word minted | 3 `f4dff71` |
| 15 | "Tithe watches for it to arrive." `FulfillScreen.Copy.sub(for: .linked)` | REWRITE | **CUT** — the accessor returns `String?` and the `.linked` arm returns nil; `.notLinked` untouched | 3 `f4dff71` |
| 17 | "Tithe can't shield anything without it." `Copy.failureSub` | CUT | **cut**, with its headline-to-sub rung | 3 `f4dff71` |
| 31 | "Days" `Copy.subTabs` | CUT while inert | **cut**; the array is now `[Copy.activeSubTab]` and that identity is pinned | 2 `7766dbc` |
| 32 | "August" `Copy.scopes` | CUT while inert | **cut**; `[Copy.activeScope]` | 2 `7766dbc` |
| 33 | "August" in `showsStandardTrack` | CUT with the row above | **cut** — the predicate body became `false`. Behaviour-preserving: the arm was unreachable on both routes already | 2 `7766dbc` |
| 34 | "Sessions" `Copy.lenses` | CUT while inert | **cut**; `[Copy.activeLens]` | 2 `7766dbc` |
| 35 | "Day" `Copy.views` | CUT while inert | **cut** | 2 `7766dbc` |
| 36 | "Month" `Copy.views` | CUT while inert | **cut** | 2 `7766dbc` |
| 42 | "This week" `RedesignCommunityScreen.Copy.eyebrow` | CUT | **cut**, with its `TitheMicroLabel` and `headGap` rung | 2 `7766dbc` |
| 43 | "What members share lands here." | REWRITE | — see §2b, **not landed** | — |
| 46 | "What Tithe holds, and where it sits." `SettingsRecordScreen.sub(.setData)` | CUT | **cut** — the accessor returns nil for every node; the node-generic slot kept because three `XCTAssertNil` pins depend on it | 2 `7766dbc` |

*(Row 43 appears above only to keep the reader from hunting for it; it is an open rewrite and is
counted in §2b, not in the 20.)* Landed count, excluding row 43: **20** — 16 cuts (rows 1, 2, 3, 6,
10, 13, 15, 17, 31, 32, 33, 34, 35, 36, 42, 46), 2 truncations (8, 11), 1 reuse (14), 1 keep (9). *asserted-by-others*
(the four task reports), each row re-read against the register at Task 5.

**One change nobody asked for, and it is not a finding.** Ruling R-C9, in fix round 1 (`0be6073`),
also removed Schedule's segmented-control **chrome** and its last label, "Week". With Day and Month
gone, "Week" sat alone in a full-width rounded outline that read as an empty text field: a control
offering no choice tells the member nothing, which is the copy test's own logic applied to chrome.
It is recorded as a cut in the register and in the divergence list, attributed to R-C9 and not to a
finding. Wiring Day and Month to real views remains the larger call and the founder's.

### 2b · Open and QUEUED — 11 findings, each with a P-number on the founder's desk

Every row below is in `.planning/FOUNDER-OPEN-DECISIONS.md` and waits on the founder's word. Task 4
lands the ones that go final and skips the rest.

| # | string | queued as |
|---|---|---|
| 0 | "Name it plainly. It shapes what's proposed." | **P-33** (intent only, no draft — this is product, not copy) |
| 16 | "And what it's worth." | **P-36** — and the founder's own 16 Sep exemption may cover it as core brand language, in which case the row closes with no change |
| 27, 28 | `redirected this week`, the fixture and the mapping — one string in two places | **P-29** |
| 29 | `Your attention is clearest before noon.` | **P-30** |
| 37 | the unlock gate's headline | **P-34** (intent only) |
| 38 | "The movement is open." | **P-31** |
| 41 | "Back to shield" on the ended-shield screen | **P-32** |
| 43 | "What members share lands here." | **P-24** under FD-72 — already open before this pass; not re-proposed |
| 44 | `reclaiming right now` | **P-23** under FD-72 — the copy test independently reached the same conclusion |
| 45 | Profile's section label versus the tab's own name | **P-35** (intent only; the alternative is renaming the tab, which is the larger call) |

Each is *verified-in-code* as unchanged at HEAD; spot-checks: `ClarityScreen.swift:786`,
`RedesignClarityMapping.swift:119`, `HomeIdleScreen.swift:326`.

### 2c · NOT LANDED AND IN NOBODY'S QUEUE — three findings that fell through

Three of the 34 are landed by no task **and** queued as no P-item. They are not founder-gated; they
are simply not done, and nothing currently tracks them.

| # | string | constant · file:line at HEAD | recommended | why it fell through |
|---|---|---|---|---|
| 25 | `reclaimed all time` (the stat tile and its figure) | `RedesignClarityScreen.Fixture.stats`, `ClarityScreen.swift:805`; also `Copy.figureCaption`, `:704` | **CUT** — the tile duplicates the tile above it; its figure goes with it | Task 2's step names the segment labels, the Community eyebrow, the `setData` sub and the standard track — not the stat tiles. Ruling R-C3 then (correctly) told Task 2 to leave the tiles alone, which closed the door without anyone opening another |
| 26 | `reclaimed all time` (the live mapping) | `RedesignClarityMapping.swift:119` | **CUT** | same |
| 30 | `Your mornings stay yours more often than your evenings.` | `RedesignClarityScreen.Fixture.insights`, `ClarityScreen.swift:786` | **CUT**, but its shape is founder-gated: "whether its sub is promoted to the line or cut with it" | a cut that needs one ruling is neither a Task 1-to-3 cut nor a Task 4 rewrite, and no P-number was filed for it, so it belongs to no queue |

**This is stated as the plan's error, not the implementers'.** Every task did what its step said; the
steps did not cover these three. Rows 25 and 26 are one cut across a fixture and its mapping and
need no founder word. Row 30 needs one sentence of ruling and then belongs with them. The correct
next move is a short plan of their own — **not** a quiet addition to Task 4, whose gate is the
founder's word on new words rows 25 and 26 do not need. *verified-in-code* at HEAD.

## 3 · Which of these a member cannot see today

The plan expected "roughly a third" invisible. **It is not a third. It is two of twenty**, and
the reason the expectation was wrong is worth more than the number: the invisible-surface findings
(Profile's section label, the ended-shield screen's quiet CTA, Community's empty state, the Clarity
insight lines) are all **rewrites**, so they all sit in the deferred Task 4. Deferring Task 4
removed almost all of the invisible work along with it.

| finding | visible to a member today? | why |
|---|---|---|
| 33, the Clarity standard track | **No** | the month arm was dead on BOTH routes before the cut — the fixture resolves `scope` to `Copy.activeScope` ("All time") and the live tab passes the same constant. Behaviour-preserving: **no picture changes at all**. Verified by pin and by reading the branch, never by capture |
| 46, the `setData` sub | **No** | `SettingsRecordScreen` has no production call site. The live Profile tab root is `NavigationStack { SettingsView() }`, the LEGACY surface, with no `#if REDESIGN_ENABLED` gate. The `setData` capture in the divergence list is the debug route's picture, not a member's |
| 15, the fulfill `.linked` sub | **Yes for a member with a linked destination — but never on any capture route** | `RedesignFulfillFlow.swift:29` computes `linkState` from `settlementService.hasLinkedDestination`, a real signal. The `fulfill` debug node hard-codes `.notLinked`, so **there is no picture of this change and none is implied** (Ruling R-C5) |
| 13, D-1's fabricated time | **It was invisible to the eye and AUDIBLE to VoiceOver** | occluded by the record sheet, and in the accessibility tree regardless — §6 |
| the other 16 | **Yes**, on the `REDESIGN_ENABLED` build | that flag is set in Debug configurations only (`RedesignFlagPinTests.test_flagIsSetInDebugConfigurationsOnly`), so "visible today" throughout this report means the redesign lane's build — the build on which these screens exist at all. A Release build still draws the pre-redesign views through the bare `#else` |

**One member-visible improvement nobody set out to make**, found by Task 1's reviewer and not by
its implementer: at BASE the live seeded habits column **clipped the "Add a habit" pill at the
screen edge**; at HEAD the column fits and the pill is whole. The cut resolved a real overflow.
*asserted-by-others* (Task 1's review), recorded because a removal that fixes a clip is not a
removal the founder should read as pure subtraction.

---

## 4 · Cut versus truncated versus reused — and why the distinction is the whole governance point

- **Cut (16 register rows).** The string reaches no surface. The constant is deleted, or an
  accessor returns nil, or a predicate arm is `false`.
- **Truncated (2).** A clause is dropped from a final string; the surviving clause is
  **byte-verbatim**, keeps its own terminal stop, and no word is minted. Allowed without a P-number
  under Ruling P-1, because minting a word — not shortening a sentence — is what the register gates.
  Ruling R-C8 held the line on the other side: making the survivor "22 habits." into a sentence
  would mint words, and that stays a P-item.
- **Reused (1).** The obligation card names `CopyBank.Obligation.refusalNotice` and renders its
  second clause rather than carrying a literal. Ruling R-C13 allowed it on two conditions, both
  pinned: the screen must NAME the source rather than re-type the words, and Task 5 must file a
  register row recording that the clause now appears in a **second place**, so the founder can veto
  the **placement** without re-litigating the **words**. That row is filed
  (`final (placement proposed 2026-09-16)`).

**No word was minted anywhere in this plan.** *verified-in-code* across the four commits: every
added literal is either an existing string re-used, a `Bool`, a `nil`, or a format string whose
words are the prototype's own.

---

## 5 · Pins and mutants

Pins that cited a cut string were **re-cited in the same commit, never deleted and never weakened**.
The house pattern, established in Task 1 and approved in review: where the constant survives, its
NEW value **plus** the cut word's absence from that screen's comment-stripped code, in the same test
function; where the constant is gone, the pair of absence assertions alone — the identifier, and the
sentence. Scans are comment-stripped because every cut is documented at its old site in prose that
quotes the cut words verbatim, and each stripper carries its own tripwire (a size floor and a marker
declaration from the file it claims to read) plus, in `OtherTabsPinTests`, a test that pins the
stripper itself by example.

| round | tests added | tests deleted | mutants | all killed by the NAMED pin? |
|---|---|---|---|---|
| Task 1 `b5b5439` | 0 | 0 | 8 (`t1-pace-sub`, `t1-proposal-sub`, `t1-habits-sub`, `t1-library-sub`, `t1-custom-eyebrow`, `t1-custom-sub`, `t1-bind-footnote`, `t1-head-rung`) | 8/8, zero build failures |
| Task 2 `7766dbc` | 1 | 0 | 8 (`t2-clarity-subtab`, `t2-clarity-scope`, `t2-clarity-lens`, `t2-standard-track`, `t2-schedule-day`, `t2-schedule-month`, `t2-community-eyebrow`, `t2-settings-sub`) | 8/8 |
| Task 3 `f4dff71` | 3 | 0 | 7 (`t3-failure-sub`, `t3-transfer-note`, `t3-reclaimed-default`, `t3-reclaimed-callsite`, `t3-reclaimed-nostamp`, `t3-fulfill-sub`, `t3-floor-third-row`) | 7/7 |
| fix round 1 `0be6073` | 3 | 0 | 7 (`f1-sched-label`, `f1-sched-selection`, `f1-sched-view`, `f1-sched-track`, `f1-transfer-separator`, `f1-reclaimed-a11y-default`, `f1-reclaimed-a11y-hidden`) | 7/7 |
| Task 5 (this commit) | 0 | 0 | 1 (`t5-a11y-nameless-element`) | 1/1 — §7 |

**31 mutants, 31 kills, zero build failures, every revert byte-identical.**

**The count pin moved on purpose, and its message moved with it (Rulings R-C1 and R-C14).**
`HomeCopyPinTests.testTheTableCoversAllElevenHomeStatesAndDidNotShrink` asserted `pins.count >= 46`
and sat at exactly 46; Task 3's two cuts drop it to 44. The floor moved to 44 **in the same commit
as the cuts**, the two rows were DELETED from the table rather than left as dead entries, and the
message was rewritten from *"the Home copy table shrank — rows were deleted rather than corrected"*
to say what it now guards: the two sanctioned deletions of 2026-09-16 under FD-85, named. Mutant
`t3-floor-third-row` deletes a THIRD row — a different node's, so it cannot be confused with either
sanctioned deletion — and the pin still fails. A number moved without its message rewritten is a
weakened pin; this one was not.

**Three harness defects this plan's mutants exposed, all fixed, all worth carrying:**

1. **The kill classifier could not name a test class containing a digit** (Ruling R-C6). The regex
   was `[A-Za-z_]+`; `WorthyHabitsPhase9bPinTests` has a `9`, so a real kill was reported as "not by
   the named test". It erred **safe** — no kill was ever banked wrongly — but every mutant aimed at
   a Phase-9b pin in the lane's history was mis-classified, which means those pins are proven by a
   run whose verdict line was wrong, not unproven. Widened to `[A-Za-z0-9_]+`.
2. **A pin on a parameter default has to stop naming that parameter.** `f1-reclaimed-a11y-default`
   SURVIVED on its first run, because the probe helper passed `subLine: ""` explicitly and an
   explicit argument never reads a default. The helper was split in two and the mutant then died.
   Nothing but the mutant would have said so.
3. **The harness printed its `verify`/`clean` verdicts to the console, not into each mutant's log**,
   so "byte-identical after revert" had no artifact a later reader could check. Teed into the logs
   from fix round 1 on.

---

## 6 · The five defects, and where each one stands

| defect | what it was | state at this commit |
|---|---|---|
| **D-1** | `HomeReclaimedScreen.subLine` defaulted to the fixture literal "Finished at 21:22." and the flow passed no argument, so a fabricated clock reached live members | **FIXED** (Task 3) and **SETTLED** (fix round 1). The route now reads the record's own newest `endedAt`; with no stamp the mapping returns nil and the screen draws nothing. Two corrections were made along the way and both are recorded below |
| **D-2** | eight shipped strings have no register row at all | **OPEN.** Not this plan's work. It is the hole under the brand rule: "member-facing copy is FINAL once it is in the register" cannot hold while code can ship a string the register never saw. The fix is a regeneration after every copy-adding plan, or a pin that fails when a redesign `Copy` literal has no row. Neither exists |
| **D-3** | `TithePathPanel` announces selected and unselected commit paths identically — `isSelected` exists and drives the fill, but no `.accessibilityAddTraits`; its onboarding sibling does it correctly | **OPEN**, owed to plan 9's Task 0. One line, and the property it needs already exists |
| **D-4** | the live Clarity insight a member reads comes from `CopyBank`, is still `// pending review` in code, and is in nobody's audit | **OPEN.** Same root cause as D-2 |
| **D-5** | the Health footnote "Tithe reads step count and active minutes. Nothing else." is false — the code requests four HealthKit types — and the founder ALREADY ruled it false under D8 | **OPEN, and it is the pass's most serious finding.** The ruling has no route into the prototype, the lane's rule says corrections happen at source, so a known-false disclosure ships. Recorded in full in `.planning/redesign/copy-divergence-from-prototype.md` §2a |

**D-1's two corrections, in order, because the sequence is the lesson.**

1. The controller told the founder *"every member is told their session finished at 21:22."* Task 3
   **corrected that against the controller**: `homeReclaimed`'s BASE and HEAD captures are
   byte-identical at zero differing pixels, which is only possible if the line sat entirely behind
   the record sheet (its box at y 561–584; the sheet rests from y 540). No sighted member read it.
2. The reviewer then established that the sheet occludes by **z-order alone** and that the burden
   was on showing the line was silent. Fix round 1 answered it: **the fabricated time WAS
   announced.** So correction (1) was itself too broad. The defect was real, invisible to every
   capture, and audible to anyone using VoiceOver. That is the population it harmed.

**Two qualifications on D-1's fix, carried rather than buried.** The reclaimed stamp can be one
session stale (Ruling R-C18): `TitheApp` inserts the App Group mirror and `HomeView.refresh()`
fetches it from two observers on the same publisher, which SwiftUI does not order. It can only
produce a plausible-but-wrong time on a line nothing draws, so it is a qualification — "usually the
session that just ended", not "always" — carried to plan 9's Task 0. And the sub line's **line box
is deliberately kept** rather than collapsed (Task 3, Deviation 1): collapsing it slides Act I's
bottom-anchored hero down by one line box plus `heroGap` and the sheet then covers the hero's last
line — measured, with the intermediate capture on disk. Absent beats fabricated; a headline that
moves under a sheet is neither.

---

## 7 · R-C22 — correcting fix round 1's §4, and what the harness can and cannot prove

Fix round 1's §4 reached the right conclusion on evidence that was described more strongly than it
was. Both halves are corrected here; **the corrected evidence is stronger than the original.**

**Correction 1 — "in reading order".** §4 says the announced sub line sits *"in reading order
between the hero line and the reclaimed figure"*. **The harness does not measure reading order.**
`announceTree` emits elements in the order its recursive walk reaches them
(`accessibilityElements` → `accessibilityElementCount()` → `subviews`), which is walk order, not
VoiceOver's traversal order; the probe's own output interleaves a different `ZStack` child between
two siblings, which is exactly what walk order does and traversal order would not. The correct claim
is **presence and multiplicity**: the element exists in the tree, exactly once, with the mapping's
own output as its label. Nothing about ordering is established, and nothing needs to be.

**Correction 2 — the occluder.** §4 argues occlusion from a 4 pt bounding-box overlap between the
sub line at `(26,564,114,16)` and the sheet's `"42h 56m"` at `(26,576,199,54)`. That is the weakest
available form of the argument. **The real occluder is the sheet's own opaque background, which
starts at y = 540 (`sheetTopRestingAfter`) and covers the sub line's box at 564–580 entirely** — not
a 4 pt clip, a complete cover. Same conclusion, from the geometry that actually produces it.

**What the harness is, stated as a proxy.** It walks `UIAccessibility` directly and collects every
node whose `isAccessibilityElement` is true. That **over-collects** relative to VoiceOver's
reachable set: VoiceOver applies its own container, modality and hit-testing rules on top, so the
harness can see a node VoiceOver would never stop on. The consequence is asymmetric, and it is the
reason the result is trustworthy:

- **"Nothing is announced where the fabricated time used to be" is CONSERVATIVE and ROBUST.** A
  superset came back empty; a subset of an empty set is empty. This half needs no further evidence.
- **"It WAS announced" rests on source semantics, not on the tree print.** The supporting facts are
  all *verified-in-code*: no `accessibilityHidden`, no `accessibilityViewIsModal`, no clip on the
  sheet or its ancestors, and an opaque sheet background from y = 540. The mutant
  `f1-reclaimed-a11y-default` reproduces the pre-Task-3 build and the pin goes red, which shows the
  element is in the tree — it does not by itself prove VoiceOver would have stopped on it.

The honest summary: **the fix is proven, the historical harm is established to the standard of the
source semantics rather than of a VoiceOver recording**, and the simulator's accessibility inspector
was not reachable from the session that did the work, which the implementer said rather than guessed.

---

## 8 · R-C19 — Task 3's commit subject overstates its own finding

Task 3's commit `f4dff71` carries the subject:

> `fix(redesign): Home stops restating its own button and telling every member their session finished at 21:22 (copy test, Task 3)`

**"telling every member" is false, and Task 3's own report is what corrects it.** No sighted member
ever read that line; it was occluded by the record sheet, proven by byte-identical BASE and HEAD
captures at zero differing pixels. VoiceOver members did hear it, which is a real and serious harm,
but it is not "every member".

The subject **stands** — history is not rewritten (Ruling R-C19) — and this paragraph exists so the
log line is never read as the result. **The finding is: a fabricated finish time was composed and
handed to a `Text` on the live route; it was invisible to the eye and audible to VoiceOver; it is
fixed.** Anyone reading `git log` alone will read something stronger than that. They should read
this section instead.

---

## 9 · Captures and the visual gate

Every affected fixture node was re-captured at each task's committed tree on the erased lane sim
`21BBED78-8619-4DEC-863D-BC0822AC0764`, with every differing band attributed to its own cut line and
nothing else. **No node showed movement its cut did not explain**, in any task.

| task | nodes | byte-identical | differing and attributed |
|---|---|---|---|
| 1 | 22 habits nodes | 12 | 10 |
| 2 | 9 tab nodes | 3 | 6 |
| 3 | 16 Home / obligation nodes | 14 | 2 |
| fix round 1 | 4 | 2 (`setData`, `homeReclaimed`) | 2 (`schedNormal` 21.78%, `schedEmpty` 4.95%) |

All under `scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/build/shots/`, suffixed
`-t1base`/`-t1head`, `-t2base`/`-t2head`, `-t3base`/`-t3head2`, `-f1base`/`-f1head`.

**Three results that needed an extra check and got one.** `habBind`, where the first differing band
is ABOVE the cut — settled by a run-height comparison showing no run changed size or content and
only the footnote's two runs vanished, the upstream movement being the flex column returning ~46 pt
it had been compressing. `homeSoon`, where one pixel differed — settled by an A/B/A showing capture
noise on one launch. `homeReclaimed`, where **byte-identity was the surprising answer** and the
geometry explains it (§6).

**One ruling was reversed by measurement, against the controller (R-C17b).** The controller ordered
`setData`'s 38.67 pt of freed space closed. Measurement showed the cut **converged** that column on
its three siblings — the first row card now sits at 181.33, exactly where `setLinked`, `setPresets`
and `setHistory` place theirs, with the smallest dead space of the four — so restoring the gap would
have made `setData` the only node in its section that does not line up. No code changed; the
reviewer re-measured and reproduced the table to the hundredth.

**The references were re-baselined, and that is a bigger act than it sounds.** Eighteen reference
PNGs described screens the app has deliberately stopped being, so the gate would have reported
correct screens as failures. All eighteen were re-baselined from the post-cut captures, each
prototype original preserved alongside. The full table, the before/after numbers, two corrections to
the numbers this task was briefed with, and the warning about what a re-baseline **forgives** are in
`.planning/redesign/copy-divergence-from-prototype.md` §3. The one-line version: **on those eighteen
nodes the visual gate is now a regression gate, not a conformance gate**, and `obOutstanding`'s
pre-existing 5.28% failure was absorbed into the new baseline rather than fixed.

---

## 10 · Accessibility (Gap Audit item 2, Ruling R-C4)

**Checked in every task, and clean each time — stated rather than omitted.** Task 0's survey found
zero `accessibilityLabel` / `Hint` / `Value` references to any of the 34 strings, and each
implementer re-read every such call in the files it changed rather than trusting the survey. Not one
referenced a cut string or wrapped a `Text` that carried one. No label needed correcting as a side
effect of any cut.

**What this plan RAISED rather than closed** is `R-C20`, filed as **FD-86**: the ground texture and
the hero photo are **named, non-decorative accessibility elements**. `Image("SuedeGrain")`
(`TitheGroundScreen.swift:216`) and `Image(Metrics.photoAssetName)` (`HomeCommitFlowScreens.swift:210`,
asset `"homeIdleGround-default"`) carry no `decorative:` initialiser and no
`.accessibilityHidden(true)`; `.allowsHitTesting(false)` does not remove them from the tree. Fix
round 1's own probe printed the consequence: **11 of the 26 announced elements on `homeReclaimed`
are texture** — ten `SuedeGrain` stops plus the ground asset. `GrainLayer(` has **15 call sites
across 11 files**. A VoiceOver member swiping Home hits ten stops named after a texture file. It is
pre-existing, it is not this plan's regression, and it is routed to plan 9's accessibility work with
the probe log as evidence.

---

## 11 · Gates

| gate | result |
|---|---|
| Full iOS suite, erased lane sim `21BBED78-…`, DerivedData `tithe-redesign-p3` | **Executed 2401 tests, with 4 tests skipped and 0 failures.** `xcresulttool`: totalTestCount 2401, passed 2397, failed 0, skipped 4, result Passed |
| `MIN_IOS_TESTS` | **2394 → 2401** (`scripts/ship-check.sh:84`), with the per-task arithmetic appended to `scripts/ship-check-history.md` |
| Ship check, erased `iPhone 17` `EA1F7DA0-…`, script defaults | **PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.** iOS 2401/4 skipped/0 failures, backend 104 of 104, Release build clean, amount-clamp guard clean |
| Visual gate, the 18 re-baselined nodes | 0.00% each, against references rebuilt from the post-cut captures — read §9's caveat before reading that as conformance |

**The floor is the measured `executed` total, not the 2397 passed.** `xctest` counts the four
XCTSkips in the "Executed N tests" line the gate reads (`scripts/ship-check.sh:95`), so the passed
count would leave four tests deletable without the gate noticing. `2394 + 0 + 1 + 3 + 3 + 0 = 2401`
— the per-round breakdown is in the history file.

---

## 12 · What this plan proved about the rule, not just about 34 strings

The copy test was pointed at strings and it found a governance gap instead.

- The prototype is the lane's ground truth for copy. A founder ruling that a string is **false**
  (D8, the Health footnote) has **no route into the prototype**, so the lane faithfully reproduces
  it. A lock built to stop agents inventing copy also stops them fixing a disclosure the founder has
  already ruled against. **Both known-false strings are shipping today.**
- The register is a snapshot, so code can ship a string the register never saw (D-2, eight of them;
  D-4, the live Clarity insight). "Final once it is in the register" cannot hold until something
  fails when a `Copy` literal has no row.
- This plan then made the divergence **physical**: 19 strings now differ from their cited nodes, and
  18 visual references had to be re-baselined away from the prototype to keep the gate honest.

**The founder's choice between correcting the prototype at source and making the register the copy
authority is now the blocking decision**, and it is not made. `.planning/redesign/copy-divergence-from-prototype.md`
is the record either way — under (b) the authority's changelog, under (a) the punch list handed to
Bright Studios.

---

## 13 · Concerns

1. **§2c: three findings fell through the plan's own steps and are in no queue.** Rows 25 and 26
   (one cut across a Clarity fixture and its mapping) need no founder word and were carried by no
   task; row 30 needs one sentence of ruling and has no P-number. They should be a short plan of
   their own, not a quiet addition to Task 4.
2. **Clarity's three one-option controls are inconsistent with Schedule's.** R-C9 took Schedule's
   control away for looking like an empty field; Clarity's sub-tab, scope and lens controls now have
   the same shape and were left. Either both go or both stay.
3. **`Copy.standardLabel` and `Copy.standardPct` are now drawn by nothing on any route** (Ruling
   R-C10). The implementer was right not to cut ungraded strings. They belong to FD-83's area — wire
   a scope control, or cut the module — and were deliberately left out of this plan.
4. **The re-baseline forgives more than it fixes** (§9, and the divergence list's warning).
   `obOutstanding` was failing at 5.28% before this plan and now reads 0.00%. `habView.png` was one
   of the nine shipped calibration references.
5. **The references live in a gitignored directory.** `_claude_code/reference/` does not exist at the
   repo root; the real baseline is under `scratchpad/design-drop-2026-09-02b/…`, which `.gitignore:45`
   excludes. The re-baseline is therefore a working-tree fact this commit cannot carry, and a fresh
   clone has no references at all.
6. **Finding numbering is ambiguous across the task reports.** Task 0, Task 2 and Task 3 use
   `failures.json`'s 0-based index; Task 1 numbered its nine findings 1–9 locally. This report uses
   the 0-based index throughout and says so, but anyone reading Task 1's report beside this one will
   see two different "#3".
7. **Task 4 is deferred, and deferring it moved the plan's character.** What landed is 16 cuts, 2 truncations
   and one reuse — the plan's subtractive half, plus one recorded keep. The rewrites that would give some of those surfaces
   a better line instead of no line are all still open.
