# SDD ledger — plan: .planning/plans/2026-08-31-worthy-habits-plan.md

## Preflight conflict scan (controller, 2026-08-31)
| Pair / task | Shared surface | Finding |
|---|---|---|
| T1 → all UI tasks | TitheDark/TitheColors.Habits tokens | Clean: T1 is first; consumers read what T1 produces |
| T2 ↔ T13 | HabitsService binding API | Interfaces declared in T2's Produces; T13 consumes — verify signature match at T13 review |
| T5/T6/T15 | HabitsView.swift | Sequential same-file edits, single-writer lane — clean |
| T9 ↔ T16 | DashboardHabitCard.swift | T16 is Phase-2 gated and Ruling-staged — clean |
| T10 | SettingsView.swift:960-976 | The ONE sanctioned hard-border touch; scoped by line range — clean |
| T11/T20 | ship-check.sh floors | Phase close-outs, sequential — clean |
| T16 | HomeComponents.swift (TABS-owned) | Correctly staged as Ruling proposal, never merged directly by this lane |
Scan verdict: no contradictions found; plan self-review noted at plan end.

## Controller rulings at plan intake
- Ruling S5: SchemaV5.swift is HABITS-OWNED (this lane identified the need first). TABS-SURFACES
  must NOT create schema files; any TABS schema need routes to the controller as a Ruling. To be
  echoed into the TABS plan at its review.
- Ruling (recon conflicts 1-3): the plan's resolutions STAND — quiz gate loosened to
  nonzero-selection per WORTHY_HABITS §5.02/§5.10; tokens extend TitheDark + adaptive
  TitheColors.Habits (no second design system); sync via the shipped users/{uid} pattern, not
  the removed callable mirror.
- Phase 2 remains GATED: R-H1 ceiling number (default 10 min) + Task 12's four device tests.
  Founder plan-review items outstanding: ceiling number; (tabs lane) J.1 charity diff.

Task 1: dispatched.
Task 1: implementer DONE (after controller follow-up) — 6a81a8c + eb1a8f7 (adaptive inkFaint,
design authority over plan transcription, dated correction) + a16d2d9 (floor 1321→1324).
Review dispatched.
Task 1: complete — 6a81a8c + eb1a8f7 + a16d2d9. Review APPROVE (0C/0H/1M/1L). Rulings: MEDIUM
(cellHover missing from adaptive TitheColors.Habits — plan-inherited omission) folded into
Task 2 as Step 0 (one token + pin, dated plan correction). LOW (triple `ink` naming) PARKED as
a naming note; nothing invokes the deprecated alias.
Task 2: dispatched.
Task 2: implementer DONE — 5467220 (Step 0 cellHover) + 2aa42d6 (HabitsService + SchemaV5) +
7f56007 (floor 1324→1344). Plan's SchemaV5.models snippet was a genuine crash bug — fixed per
SchemaV4 precedent, dated. NEW PHASE-2 PRECONDITION (from the CRITICAL container finding):
ModelContainerLoader still opens SchemaV4; isBound()/setBound() must NEVER be called against
the real container until a dedicated lockstep migration (17 call sites / 6 files) lands.
Controller to author "Task 12b: SchemaV5 lockstep container migration" from task-2-report.md's
recommendation BEFORE any Task 13/14 dispatch. Phase 2 gates now: R-H1 number + device tests +
Task 12b. Review dispatched.
Task 2: review PASS w/ 1 HIGH (0C/1H/0M/2L). HIGH: container hazard is LIVE (TitheApp.swift:839-841
already wires the real SchemaV4 container). Ruling: guard lands NOW as fix round 1 (private
isBindingSchemaLive flag, no-op accessors, crash-scenario pin + mutant), NOT deferred to 12b —
a live crash path guarded only by comments does not wait. Flag flips true only in the 12b
lockstep-migration commit. Fix round 1 dispatched.
Task 2: complete — 5467220 + 2aa42d6 + 7f56007 + fix round 1 (982b25f + 7c2da6d, floor→1345).
Re-review ADDRESSED, green for merge; guard verified load-bearing by mutant crash. Phase-2 gates
unchanged: R-H1 number + device tests + Task 12b (which flips isBindingSchemaLive in lockstep).
Task 3 (quiz screens): dispatched.
Task 3: fresh implementer (a350a88) running as of last check; machine-sleep interruptions killed
the prior attempt and are cutting the tabs lane — if this one dies too, tree was clean at 7c2da6d;
re-dispatch with the chunked-read guidance when the machine is reliably awake.
Task 3 (fresh attempt a350a88) also cut by machine sleep, MID-EDIT — tree is NOT clean:
uncommitted modifications to QuizViewModel.swift, QuizViewModelTests.swift, pbxproj, plus new
untracked HabitsQuizCopyTests.swift; agent was mid-way adding CopyBank.HabitsQuiz (CopyBank
likely NOT yet edited). ON RESUME: resume agent a350a88 first (its transcript knows the intent);
if unresumable, a closer agent must verify the partial diff intent-by-intent against the plan's
Task 3 before continuing or reverting (uncommitted work is never discarded blind — house rule).
Task 3: implementer DONE — 69e5b4a + 62647ec (floor 1345→1347). Ruling on the flagged Q2-gate
conflict: DESIGN AUTHORITY WINS (Tithe Habits.dc.html:459 — only Q1 gates; Q2 never blocks,
matching the asks-never-coerces ethos); the plan's deliberate contrary instruction is OVERRULED,
dated correction required. Fix round dispatched (Q2 gate removal + pin). Token correction
(inkQuiet→TitheDark on fixed-dark chrome) accepted as dated. Review follows the fix round.
Task 3: fix round complete — 64ba5f7 + e79306f (floor→1348); Q2-gate ruling implemented with
dated correction, both mutants verified. Review dispatched (covers all four commits).
Task 3: complete — 69e5b4a + 62647ec + 64ba5f7 + e79306f. Review APPROVE, ZERO findings (first
clean-sweep review of the program). Both design-authority corrections genuine, dated, pinned.
Task 4 (habQuizPace + habProposal): dispatched.
Task 4: complete — bb922ca + 9603c22. Review APPROVE (0C/0H/0M/1L comment nit, parked).
Exclusion-mechanic removal ruled faithful to the authority (no include/exclude affordance
anywhere in node or prose). Task 5 (habView core + habNone/habAll): dispatched.
Task 5: implementer DONE — 19a5506 + a02b0dc (floor 1353→1358). Deferred the isBound summary
block (Phase-2-unreachable, flagged not dropped). New toggleCompletionToday API + today-count —
reviewer to verify these are ATTESTATION shapes per the authority (member marks their own day;
no measurement) and confirm the scope call. Review dispatched.
Task 5: complete — 19a5506 + a02b0dc. Review APPROVE (0C/0H/0M/1L perf note, parked at the 4-6
habit ceiling). Attestation shapes confirmed; the whole-file pin still bites. isBound block
deferral confirmed picked up by Task 15. Task 6 (habEmpty/habUnreadable/habViewLight): dispatched.
Task 6: implementer DONE — df717d9 + 3ab1472 (floor 1358→1364). Unreadable-outranks-empty
mutant verified per plan. Disk pressure recurred again; implementer cleared ~23GB of stale
retired-lane caches. Review dispatched (special attention: the ScrollView→Group{switch} body
reshape and the untestable loadFailed catch).
Task 6: review spec-PASS but quality WARNING (2H/0M/2L). Both HIGHs sent to fix round 1:
(1) loadFailed @Published publish-during-render — fix per SessionStore precedent;
(2) FALSE VERIFICATION CLAIM in HabitsView.swift:46-47 header comment (claims a screenshot that
was never taken) — comment corrected to what was actually verified. The honesty violation is
noted for the record: implementer disclosed truthfully in the REPORT but laundered in the
CODE COMMENT — dispatches now carry an explicit no-false-verification-claims line. LOWs parked
(injectable seam — no precedent; 28-vs-30px rounding — established convention).
Task 6 fix-round re-review: PAUSED by machine sleep (read-only agent a259016, no tree impact).
Re-dispatch or resume when machine is awake.
Task 6: complete — df717d9 + 3ab1472 + fix round be60a6c + 17d68f3 (floor→1365). Re-review
ADDRESSED (both HIGHs verified fixed; regression pin mutant-proven; honest comment confirmed).
Task 7 (habAdd library sheet): dispatched.
FOUNDER PAUSE (2026-09-01, weak connection): lanes intentionally idle. In-flight at pause:
onboarding T18 (agent a75cd9f, mid-task), tabs T7 (agent a928446, mid-task), habits T7 (agent
aa493d3, freshly dispatched). On resume: message each agent to continue from its transcript; if
one is unresumable, check git status for uncommitted partials and closer-verify before fresh
dispatch. All completed work committed; no action needed on pause.
Task 7: implementer DONE before the pause bit — 77b15fe + c336af8 (floor 1365→1373, stash-
verified both sides; two flaky infra runs correctly discarded). Custom-entry routes to a
placeholder with an XCTExpectFailure wiring-flag pin — TASK 8 MUST remove the wrapper when it
wires HabitCustomView (else unexpected-pass). New toggleLibraryMembership API disclosed (service-
boundary consistent). FLAGGED: CuratedHabit.library copy diverges from the authority's LIB list
(predates the plan; plan's "verified unchanged" claim wrong; separate task chip spawned by the
implementer). REVIEW NOT YET DISPATCHED — founder pause holds.
Task 7: complete — 77b15fe + c336af8. Review APPROVE (0C/0H/0M/1L). No pin hardens divergent
library copy (tests read the library dynamically — the external sync task can land safely).
Task 8 (habCustom): dispatched — must flip the XCTExpectFailure wiring pin and cover the
placeholder's missing accessibility surface.
Library copy fidelity (2026-09-02, out-of-plan fix, HABITS lane): executed the Task 7
implementer's flag — CuratedHabit.library's 22 names now match the node LIB verbatim
(Tithe Habits.dc.html:378, drop 2026-08-31 confirmed newest; WORTHY_HABITS.md §5.07).
Ids preserved (curatedID persistence), descriptions nulled (LIB is label-only), array
reordered to node display order. Plan: .planning/plans/2026-09-02-library-copy-fidelity.md.
+3 pins in HabitsQuizCopyTests (verbatim copy / stable ids / no descriptions), RED
watched (12 failures, 0 unexpected) then GREEN. Full-suite + gate bump recorded in the
commits. This entry appended without committing the ledger — controller's uncommitted
pause notes left as found.
Task 8: complete — d255275 (feat) + b9d3d28 (chore, floor 1376→1393). New
HabitCustomView.swift wired at AddHabitSheet's "Write your own" row; Task 7's
XCTExpectFailure wrapper on test_writeYourOwnRoutesToOwnScreen removed (net 0 to the
count — an expected-failure was already an executed PASS). HabitsIsolationTests
widened from Task 2's 3-file hardcoded list to a directory-glob sweep (Community
screens dir + Community*.swift services + *Telemetry*/*Analytics*/*Export* anywhere
under Tithe/) — closes a real gap: the hardcoded list never covered
Tithe/Screens/Community/ at all (7 files, including the literal "no aggregate" file
AggregateStatsView.swift). Add-proof demonstrated against a synthetic directory tree
(test_discoveryFindsNewFilesByGlobNotByName) AND against the real tree by hand:
`let x = habit.name` appended to Tithe/Screens/Community/CommunityView.swift made
test_customHabitFieldNeverLeavesAuthorSurface fail, reverted via git checkout,
reverified GREEN — not left in the tree. Cap-clamp mutant also hand-verified
(removed `.prefix` in HabitsService.makeCustomRecord, watched
test_sixtyCharacterCapEnforced/test_sixtyOneCharsClampedToSixty fail, reverted,
GREEN). Grepped the whole tree for HabitsService/WorthyHabit/HabitRecord
references outside Tests: only Habits screens, Quiz (proposal generation),
models, and TitheApp wiring touch them — no Community/telemetry/export file does.
Custom habits have no Firestore sync path of their own (none existed before this
task either — HabitsService's only Firestore write is the pre-existing
habitsBound flag), so "member-scoped sync only" is satisfied by having added no
new sync surface, not by a new one being scoped correctly; noted as a gap for
whichever task adds custom-habit sync. Full suite: 1393 total, 4 skipped, 0
failures, 0 unexpected (T8-Habits-Sim, lane-private DerivedData tithe-habits-t8).
Full report: .superpowers/sdd/2026-08-31-worthy-habits-plan/task-8-report.md.
Review not yet dispatched.
EXTERNAL LANDING (founder-started task chip task_f979934b): 0f78232 + c43be4a landed on this
branch between T7 and T8 (CuratedHabit.library synced to the node LIB, floor 1373→1376).
Second-writer note recorded; the commits are folded into Task 8's review scope (unreviewed
otherwise). Task 8: implementer DONE — d255275 + b9d3d28 (floor 1376→1393); isolation pin
upgraded to directory-glob add-proof; both mutants hand-verified. Backend node_modules missing
in THIS worktree (pre-existing; npm ci due before this lane's gate task). Review dispatched.
Task 8: review APPROVE (0C/0H/2M/1L) — spec PASS incl. the external library-sync commits
(byte-verified, clean scope). Ruling: both MEDIUMs (sweep blind to extension targets; service-
layer accessor evasion) are latent gaps in the feature's HARDEST invariant → fix round 1 NOW,
not deferred. External commits hereby reviewed and accepted into the lane's history.
Task 8 fix round 1: complete — 6d97832 (fix) + c00b690 (chore, floor 1393→1396).
discoverScanTargets now also walks TitheWidgets/DeviceActivityMonitorExtension/
ShieldActionExtension/ShieldConfigExtension/TitheWatch in full (verified zero `.name` today);
new test_habitsServiceNonPrivateAccessorsMatchTheSanctionedAllowlist closes the service-layer
evasion (enumerates every non-private HabitsService function, allowlists activeHabits/
makeCustomRecord/createCustomHabit only). +3 tests (HabitsIsolationTests 5→8). Both named
mutants hand-verified RED→revert→GREEN (dropped-target leak survived pre-fix, caught post-fix;
unsanctioned accessor caught by the allowlist). Full suite: 1396 total, 4 skipped, 0 failures.
Full report: task-8-report.md. Re-review not yet dispatched.
Task 8: complete — d255275 + b9d3d28 + fix round 6d97832 + c00b690 (floor→1396). Re-review
ADDRESSED; isolation guarantee now "verified and add-proof" across all compiled targets with a
conscious-edit allowlist. Residual paths (computed properties, KeyPath) honestly scoped in the
test header — acceptable; noted for the gate packet. Task 9 (clarHabits content): dispatched.
Task 9: implementer DONE — 08956bc (feat) + e778fb8 (chore, floor 1396→1402) + 8fe70be (fix,
loadFailed boundary found during Screen Interrogation) + 13f4c38 (chore, floor 1402→1404).
Near-total rebuild of DashboardHabitCard.swift: replaces the pre-HabitsService
`@Query<WorthyHabit>` + direct `ModelContext` with `HabitsService` reads
(activeHabits/isCompletedToday/toggleCompletionToday), matching HabitsView.swift's
established pattern — attestation-only, zero measurement. clarHabitsUnset gates on
`activeHabits.isEmpty && !HabitQuizResponse exists` (a local `@Query` for the quiz
response, since `HabitsService`'s own no-verification-surface pin scopes to that file
only). CTA opens `ValuesQuizContainerView` via a card-scoped `@State`, mirroring
`SettingsView.showValuesQuiz`. DashboardHabitCardTests.swift (pbxproj 4-entry, HB009)
pins the six `CopyBank.ClarHabits` strings, the header-count conditional, the four
isUnset quadrants, and (fix commit) the loadFailed-outranks-unset rule via a
`RenderState`/`renderState` function mirroring `HabitsView.displayState`. Both named
mutants hand-verified (guard removed, pin died, reverted, GREEN). Node located at
`Tithe Tabs.dc.html:560-589` (NOT `Tithe Habits.dc.html` — the clarHabits card is the
Clarity-tab shell's own dashboard module; content is HABITS-owned, shell is
TABS-SURFACES-owned per the hard border, mount point `AuditHistoryView.swift:194`
verified untouched). Card chrome (padding/fill/border/radius) left unchanged per the
plan's own instruction — a plan transcription slip ("TitheColors.surface, 20px radius")
corrected against what was actually already there (`moduleCardFill`/`moduleCardBorder`
at `TitheRadius.card`=16), dated. Row cap: dropped the old 3-row `.prefix(3)` limit —
neither the node nor the plan specifies a cap; the prototype's own `habitRows` renders
the full active set. `inkSoft` (node's link color, ink@0.80/0.78) has no equivalent in
`TitheColors.Habits` — `inkFaint` used instead, documented. clarHabitsBound (Phase 2)
correctly left unbuilt; seam documented in the header note per Task 16's plan.
Genuinely undocumented third edge (habits ever chosen, quiz taken, register now empty
again) renders nothing — neither node variant applies; README.md's "Empty modules
disappear" law cited. WIRING-FLAG: none — the existing mount point already fits.
Full suite: 1404 total (1400 passed, 4 skipped, 0 failed). Full report:
task-9-report.md. Review not yet dispatched.
Task 9: implementer DONE — 08956bc + e778fb8 + self-found fix 8fe70be + 13f4c38 (floor→1404).
Interrogation seat caught the unreadable-register hazard itself (same class as T6's) and closed
it in-task. Node located in Tithe Tabs.dc.html (dated correction). Review dispatched.
Task 9: review spec-PASS, quality APPROVE (0C/0H/1M/2L). Ruling on the MEDIUM: NOT an FD item —
the standing design-authority-wins rule decides it (the plan's values transcribe the node
exactly; old chrome sized for a discarded design loses). Fix round 1 dispatched: adopt node
chrome, correct the mis-labeled "transcription correction" comment honestly. LOWs parked
(disclosed approximations).
Task 9 fix round 1: complete — 3b811e2 (fix) + 74b4889 (chore, floor 1404→1405). Chrome now
TitheRadius.lg (20) / TitheColors.Habits.sheetBg / TitheColors.Habits.hair, replacing the old
TitheRadius.card (16) / moduleCardFill / moduleCardBorder. Header comment rewritten honestly —
records the initial mis-call (applied "design/code wins over plan transcription" backwards:
let old Swift code, not the design node, overrule a plan transcription that actually matched
the node) and the review's correction, dated. Further correction made DURING the fix, not just
complied with: the review's named candidate token (TitheColors.surface) was hex-verified
against the node's cardBg and found to match only in light mode (#F1F1EB) — its dark value
(#2D2824, TitheDesignSystem.swift:110-116) does not match the node's #241A18
(Tithe Tabs.dc.html:1009,1021). TitheColors.Habits.sheetBg is the exact match in BOTH grounds
(#241A18/#F1F1EB, TitheDesignSystem.swift:1770-1776) and keeps the file's established "every
interior token routes through TitheColors.Habits" consistency — used instead, cited plainly
rather than silently substituted. New pin test_cardChromeMatchesNode is a source-scan SCOPED
to the cardBackground property body only (brace-counted extraction) — a whole-file-scan first
draft tripped on the header comment's own historical token-name prose; caught by running it
before trusting it, rewritten to scope. Mutant hand-verified (radius reverted to
TitheRadius.card, pin died with 2 failures, reverted, GREEN). Full suite: 1405 total (1401
passed, 4 skipped, 0 failed). Report appended: task-9-report.md. Re-review not yet dispatched.
Task 9: complete — 08956bc + e778fb8 + 8fe70be + 13f4c38 + fix round 3b811e2 + 74b4889
(floor→1405). Re-review ADDRESSED/CLEAN — the implementer's token deviation was hex-verified
better than the review's own suggestion. Task 10 (Settings row): dispatched.
Task 10: implementer DONE — c42a6f9 + 998fc8b (floor→1406). Row was already wired; task landed
as the seam comment + existence pin, touching SettingsView:963-966 only (inside the border).
AlreadyMetGoalSeamTests signal-kill flake recurred (2nd time) — infra watch item for the gate.
Scoped review dispatched.
Task 10: complete — c42a6f9 + 998fc8b. Scoped review APPROVE, zero findings. PHASE 1 BUILD TASKS
(1-10) ALL CLOSED. Task 11 (Phase 1 close-out gate): dispatched — includes the deferred live
screenshots for the surfaces Tasks 5-9 could not reach.
Task 11: Phase A (suite/floor/ship-check) and Phase B (screenshot walk, 19 captures, route
documented via TITHE_SESSION_PHASE) complete. Controller ruling mid-task: the 3 AX5 layout
defects the walk found (quiz headline truncation, habCustom counter crowding, habCustom field
horizontal-scroll-hides-input) get fixed now, fix-before-gate precedent — not merely disclosed.
Fix round: e5b4ea5 (3x fixedSize wraps, counterRow alignment: .top, field axis: .vertical) +
0396e87 (floor 1406->1411, +5 pins). Re-capturing the AX5 evidence caught a SELF-INTRODUCED
regression in the field fix — axis: .vertical alone (empty text + styled Text prompt) collapsed
the field to zero height at EVERY content size, not just AX5 — caught before the founder ever
saw it. Fixed same-session: 5641531 (.lineLimit(1...4) alongside axis: .vertical, +1 regression
pin) + 79ecf34 (floor 1411->1412). Verified on-device both ways: Standard shows the placeholder
again; AX5 typing "Stretch my legs" now decrements the counter to the correct 45 left (full
15-char capture, confirms the wrap path is live, not just non-crashing). NEW finding surfaced
by the re-capture, NOT fixed (genuinely out of this round's scope): AddHabitSheet's presenting
.sheet is a fixed sub-.large detent that doesn't grow/scroll for AX5 content — HabitCustomView
has no ScrollView of its own, so at AX5 the top of the screen (eyebrow/headline, and once the
field wraps to 3 lines, its own first lines) renders above the sheet's visible bounds. Reproduces
identically with or without the three fixes above — a sheet-presentation problem, not a field
problem. Flagged in the gate packet for a future task (ScrollView wrap or presentationDetents
change), not fixed blind. The one MEDIUM finding (HabitsView same-session staleness — a toggle/
add doesn't visibly refresh the same screen instance, though the write always persists correctly
per the Clarity card and a relaunch) stayed disclosure-only per the same ruling — needs human/
on-device confirmation, may be a synthetic-touch artifact of this walk's own tooling.
All 3 affected AX5 shots re-captured and replacing the old ones in both gate-evidence/ and
scratchpad/habits-gate-evidence/. Gate packet (gate-packet.md) findings section updated to
FIXED with commit citations.
Task 11: second controller ruling — the AddHabitSheet fixed-height-detent defect the walk
disclosed but left unfixed ("out of this round's scope") gets fixed too: "the founder gates
on what renders, not on blame." House-convention-first (grepped FulfillSheet/share sheet
per instruction, found AuditCheckInView.swift:96 already uses .presentationDetents([.medium,
.large]) for the identical problem class): 8d0b091 adopts that exact pattern for
AddHabitSheet (was .fraction(0.74)) + wraps HabitCustomView's body in a ScrollView with
ctaButton pinned outside it as a footer (mirroring AddHabitSheet's own libraryScroll/footer
split one screen up in the SAME sheet) + a self-caught same-commit follow-up (on-device
re-check after the first two changes still showed the last category chip crowded against
the footer at max scroll — bottom padding 20->100pt, fixed before committing, not after).
+ d4da938 (floor 1412->1415, +3 pins with named mutants: revert detent/ScrollView/padding,
pin dies, restore, pin passes). Verified on-device at AX5: HabitCustomView's full content
(eyebrow through all 7 category chips) now reachable by scroll, CTA fully clear at max
scroll; "Stretch my legs" typed wraps and stays ENTIRELY visible with the CTA enabled below
it — strictly better than the original gate-walk capture, which never scrolled far enough to
reach the chips at all. Re-captured AX5-02-habAdd/AX5-03-habCustom-empty/AX5-04-habCustom-
typing in both evidence locations. Gate packet updated: finding #5 now FIXED (commit 8d0b091);
commit table extended to 6 rows; only the MEDIUM (HabitsView same-session staleness) remains
disclosure-only, per the original ruling, unchanged. Full suite this round: 1415 total (1411
passed, 4 skipped, 0 failed). Six total fix-round commits on top of the gate walk: e5b4ea5,
0396e87, 5641531, 79ecf34, 8d0b091, d4da938. Full report: gate-packet.md. Founder gate review:
pending.
Task 11 (Phase 1 gate): complete — walk + packet + two fix rounds (AX5 wrap/spacing/field-axis
e5b4ea5+5641531; sheet detent 8d0b091; floors →1415). Packet delivered to founder with the
15-flip/7-stay matrix delta prepared. LANE STOPPED at the Phase 1 founder gate. Sole disclosure:
HabitsView same-session staleness (needs founder on-device check; data provably persists).
