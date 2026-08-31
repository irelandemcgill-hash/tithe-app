# Onboarding Redesign — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development.
> Steps use checkbox (`- [ ]`) syntax.

**Goal:** All 27 ONBOARDING nodes of the coverage matrix flipped to DESIGN-BUILT —
16 beats + 3 branch rails + convergence + cold start, pixel-faithful to the 2026-08-31
prototype, under the two-goal operating model.

**Architecture:** One shared `StatementScreen` scaffold carries the seven photo-statement
screens; 8 new ImagerySlot cases feed every photographic ground; the audit gains the
WANTS question additively; the fitness rail moves to the single-unit model behind its
own engine recon; routing is untouched (spine already matches).

**Spec:** `.planning/specs/2026-08-31-onboarding-redesign-design.md` (founder-approved
2026-08-31) — binding, incl. §2 rulings OB-1..4 and §5a operating model. Per-screen
extraction detail: `scratchpad/onboarding-redesign-recon.md` (normative input; briefs
quote it). Coverage tracking: `.planning/DESIGN-COVERAGE-MATRIX-2026-08-31.md` —
update at the gate.

## Global Constraints

- Operating model (`.planning/SLICE-OPERATING-MODEL-2026-08-31.md`): visual foundation
  first; copy/assets as swap-clean layers; a Screen Interrogation seat runs per screen
  before its review closes (purpose → member flows incl. empty/denied/offline/interrupt →
  wiring trace → WIRING-FLAGs in the ledger); reviewers hunt bugs with fix-in-slice
  mandate; missing screens follow the derivative-in-house / novel-handoff protocol.
- TestFlight embargo in force — merges are plumbing; nothing distributes.
- Vocabulary law + capitalization rule (member-facing "Tithe" the value noun always
  capitalized); brand voice rules; dissolve-only transitions; no celebration motion.
- TDD; named mutants; floors by execution (MIN_IOS_TESTS currently 1321 — re-read, never
  assume); pbxproj 4-entry; never `git checkout --`/`reset --hard`/`clean`.
- Worktree: branch `onboarding-redesign` off `ui-ux-audit-polish`. Do not touch files
  owned by concurrent lanes (Habits: Clarity/Settings/Quiz; Tabs: Home/Ledger/fitnessExit).
- Counsel-locked text is untouchable: `CopyBank.WitnessConsent`, commitment pledge.
- Test command: `xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination
  'platform=iOS Simulator,name=iPhone 17' -only-testing:TitheTests/<Class> -quiet`;
  authoritative counts via xcresulttool with `-resultBundlePath` pinned.

## What already exists / NOT in scope

DESIGN-BUILT already (untouched): manifesto, signIn, permissions, paywall (OB-4; its
only work here is a designer-note, no code). NOT in scope: Home/Ledger/fitness-session
surfaces (Tabs lane), Clarity/Quiz (Habits lane), routing changes, witness engine,
final photography (pipeline gate ~Sept 12; dev defaults ship).

---

### Task 1: theDeal headline — the recorded miss (ships first)

**Files:** the theDeal copy site (`Screen6C_TheDeal.swift:67` "Here's the deal." — route
through CopyBank if not already); Test: new `TitheTests/OnboardingRedesignCopyTests.swift`
(pbxproj 4-entry; this slice's pin home).
- [ ] Failing pin: headline == "Your Tithe." (feedback.md:172 locked revision). RED →
      implement → GREEN. Mutant: revert → dies. Commit
      `fix(onboarding): theDeal headline to the locked "Your Tithe." (recorded miss)`.

### Task 2: Eight imagery slots + dev defaults

**Files:** `Tithe/Models/ImagerySlot.swift`; asset catalog; `ImagerySlotTests` order pin.
**Interfaces:** cases appended in order: `problemBackdrop, taglineBackdrop,
howItWorksBackdrop, forkBackdrop, pathConcreteBackdrop, theDealBackdrop,
auditNotedBackdrop, celebrationBackdrop`; contracts transcribed from each node's scrim
CSS (spec §5); dev defaults from the bundle's assets (convertible-cream,
journaling-blue-sofa, whiskey-cash ×2, woman-lamb-ledge ×2 contracts, lamb-velvet,
bedroom-tithe).
- [ ] Order pin first (RED = compile), contracts per the established ramp pattern,
      assets named per case, GREEN, commit
      `feat(onboarding): eight imagery slots + prototype dev defaults`.

### Task 3: StatementScreen scaffold

**Files:** create `Tithe/Components/StatementScreen.swift` (pbxproj 4-entry); Test:
extend CoreLoopControlsTests or new scaffold test class.
**Interfaces:** `StatementScreen(slot:content:cta:)` — full-bleed EditorialImageView
ground, bottom-anchored content column (headline TitheType statement role / optional
sub / optional numbered-steps list), bottom CTA per node metrics, safe-area-fraction
anchors (never pixels), AX5 reachability per the ExitGateBody convention, grain reuse.
Node metrics injectable per screen (contentGap, anchor fraction) with defaults from the
statement nodes' shared values.
- [ ] Failing tests: anchor-fraction pins, AX branch source-scan, steps-list ordering.
      RED → implement → GREEN. Mutant: AX branch removed → dies. Commit
      `feat(onboarding): StatementScreen scaffold (photo-statement grammar, AX5-safe)`.

### Task 4: thesis · problem · tagline (statement trio)

**Files:** `Screen1_Thesis.swift`, `Screen2_Problem.swift`, `Screen4_Tagline.swift`
(bodies replaced via scaffold; routing/advance wiring kept); CopyBank; pins.
Copy per spec §3 (thesis drops extra sub/eyebrow; problem gains its sub; tagline headline
already matches). Slots: welcomeBackdrop re-pointed / problemBackdrop / taglineBackdrop.
- [ ] Pins RED → build all three through the scaffold → GREEN → retarget old pins.
      Screen Interrogation runs on each (advance/back/skip arrivals). Mutant: problem's
      sub dropped → pin dies. Commit
      `feat(onboarding): thesis/problem/tagline on the statement scaffold`.

### Task 5: howItWorks · pathConcrete · theDeal (content-model corrections)

**Files:** `Screen5B_HowItWorks.swift` (drops the Save/Move/Give path cards — grep the
card components for other consumers before deletion; path-agnostic numbered steps per
node), `Screen6B_PathConcrete.swift` ("Nothing is lost." + method-aware sub),
`Screen6C_TheDeal.swift` (fact-cell triplet grammar per the commitReview row-cell
precedent — reuse that cell treatment); CopyBank; pins incl. banned-vocab sweeps.
- [ ] Pins RED → rebuild via scaffold (+ FactRow reuse on theDeal) → GREEN. Interrogation
      per screen (esp. method-awareness on pathConcrete/theDeal for all three paths).
      Mutant: howItWorks re-adds a path name → the path-agnostic sweep dies. Commit
      `feat(onboarding): howItWorks/pathConcrete/theDeal to node grammar`.

### Task 6: The fork — cells over photograph (OB-3)

**Files:** `Screen6_Redirect.swift` (fork portion; charity picker untouched — Tabs-safe);
CopyBank; pins. forkBackdrop ground; locked sub + three one-line cells in order; scrim
text-safety proven on-simulator per the commit-screens precedent; selectedMethod write
path unchanged.
- [ ] Pins (incl. order pin) RED → implement → GREEN → simulator text-safety check.
      Mutant: cell order swapped → dies. Commit
      `feat(onboarding): the fork — cells over photograph (OB-3)`.

### Task 7: Audit flow — restyle + the WANTS question

**Files:** `AuditFlowView.swift`, `AuditPlatformSelectionView.swift`,
`AuditCommitmentView.swift`, `AuditQuestionView.swift`, `Tithe/Models/AuditResult.swift`
(+ its store), CopyBank; pins + model tests.
Steps: (a) plan-recon the exact RATE_OPTS vs shipped ratings diff (spec §8 open item —
read the node, decide adopt-or-keep with a ledger ruling); (b) intro/platforms/ratings
restyle + locked copy incl. "All that apply."; (c) `commitmentsStep` becomes WANTS
("What do you want back?", WANTS options from the node) — `AuditResult.wants: [String]`
ADDITIVE (old `commitments` retained; migration-safe decode test for legacy records);
(d) auditNoted echo-builder (pure function: wants → line; skip → neutral) +
auditNotedBackdrop ground; (e) retake flow follows.
- [ ] Model/echo tests + copy pins RED → implement → GREEN. Interrogation: skip paths,
      partial answers, legacy-record arrival. Mutants: echo ignores wants → dies;
      legacy decode drops commitments → dies. Commit
      `feat(onboarding): audit restyle + the WANTS question and echo (additive model)`.

### Task 8: Cold start + appSelection

**Files:** `SplashView.swift`, `ReAuthorizationModalView.swift` (restyle to nodes —
gateScreenTime is Tabs-adjacent but assigned here by the matrix; keep its service wiring
exactly), `Screen8_AppSelection.swift` (copy + chrome to node; FamilyActivityPicker
interaction stands); CopyBank; pins.
- [ ] Pins RED → implement → GREEN. Interrogation: revoked-grant arrival paths, picker
      cancel/deny flows. Commit `feat(onboarding): cold start + app selection to node`.

### Task 9: Future + Philanthropy rails

**Files:** `Screen9_Amount.swift` ("Set your Tithe." treatment; TitheAmountPolicy
untouched), `Screen9B_LinkAccounts.swift` (restyle to nodes; §7 refusal: WitnessConsent
strings and the commitment checkbox UNTOUCHED verbatim; fix the two lowercase-"tithe"
violations), charity picker in `Screen6_Redirect.swift` ("Which cause?"); CopyBank; pins
incl. capitalization sweep.
- [ ] Pins RED → implement → GREEN. Interrogation: Plaid failure/exit paths (the
      token-fetch error arms from 62fc293 must survive the restyle — regression pin),
      "I'll do this later" exits, unlinked arrival. Mutant: consent string touched →
      the counsel-lock pin dies. Commit
      `feat(onboarding): Future + Philanthropy rails to node grammar`.

### Task 10: Fitness rail — engine recon, then single-unit rebuild (OB-2)

**Files:** recon first: `FitnessConsequenceService`, `HealthKitService`, goal
persistence, carried-goal copy — a written recon report in the workspace BEFORE any
edit; then `Screen11_FitnessConfig.swift` → two screens (fitGoal single-select of
steps/calories/minutes/workouts; fitTarget unit-appropriate ranges), goal model gains
the unit dimension (additive migration; existing steps+minutes members map to steps
primary, minutes goal retired with a ledger note), consequence/carried copy speaks the
chosen unit (it already templates "{unit}").
- [ ] Recon report → controller reviews it before step 2 proceeds. Model tests + pins
      RED → implement → GREEN. Interrogation: mid-session unit integrity, HealthKit
      denied, legacy compound-goal member arrival. Mutants: unit dropped from
      consequence record → dies; range floor wrong per unit → dies. Commit
      `feat(onboarding): fitness rail single-unit model (OB-2) + engine migration`.

### Task 11: startingSchedule hybrid + celebration (OB-1)

**Files:** `Schedules/StartingScheduleFlowView.swift` (intake quiz kept; REVEAL
re-skinned to node grammar — fact rows + "Looks right"/"Start from nothing" CTAs;
reveal copy resolved at this task's review per OB-1's three-way note),
`Screen14_Celebration.swift` (celebrationBackdrop statement; "Your time is your own
again."; dynamic "You start reclaiming tomorrow at {hour}." derived from the draft's
earliest block — pure function + test incl. no-draft fallback; CTA "Enter Tithe";
brand-reserved line removed); CopyBank; pins. Also: write the OB-4 designer note to
`.planning/DESIGNER-NOTES-2026-08-31.md` (paywall rulings; no code).
- [ ] Derivation tests + pins RED → implement → GREEN. Interrogation: "Start from
      nothing" path, draft-edit path, completeOnboarding handoff. Mutant: hour
      derivation hardcoded to 7 → dies on a non-7 draft. Commit
      `feat(onboarding): schedule reveal hybrid + celebration statement (OB-1)`.

### Task 12: Gate

- [ ] Full suite (pinned xcresult), floors re-read + bumped in `chore(gate)` commit,
      ship-check PASS.
- [ ] Screenshot walk: every rebuilt screen, standard + AX5, showThirds; per-screen
      WIRING-FLAG roll-up from the interrogation seats; matrix updated (27 ONBOARDING
      nodes → DESIGN-BUILT).
- [ ] **STOP — founder gate before merge.**

## Failure modes

| Codepath | Failure | Guard |
|---|---|---|
| Scaffold | AX5 CTA unreachable | AX branch + walk |
| WANTS migration | legacy AuditResult decode fails | decode test on fixture |
| Fitness migration | compound-goal member loses goal | mapping test + recon gate |
| Hour derivation | empty draft | fallback test |
| Link restyle | silent-failure arms regress | regression pin (62fc293) |
| Slots | manifest/order drift | order pin |

## Parallelization

Sequential within this lane (shared CopyBank/pins/scaffold). Lanes HABITS and
TABS-SURFACES run in their own worktrees concurrently per the founder's parallel ruling;
this lane owns onboarding screens + StatementScreen + ImagerySlot exclusively.

---

### Task 13: Ratings screen to the node's single-pick UI (register K.5, added 2026-08-31)

**Files:** Modify `AuditFlowView.swift` (ratings step only), `Tithe/Models/AuditResult.swift`
(ADDITIVE `platformVerdicts: [String: String]` keyed by platform rawValue, values
`worthIt`/`notSure`/`notWorthIt`; the 4-statement `ratings` field RETAINED — it moves to the
future Clarity diagnostic, never deleted), CopyBank (node's ratings headline + 3 capsule labels
verbatim from `Tithe Prototype.dc.html` case 'auditRatings'), pins.
**Interfaces:** echo-builder and downstream readers keep working off existing fields; nothing
consumes platformVerdicts yet except persistence (decode test: legacy record without the key).
- [ ] Pins RED (capsule labels verbatim; one-screen-all-platforms structure pin; legacy decode)
      → implement single-pick UI per node → GREEN. Mutant: verdict write dropped → pin dies.
      Commit `feat(onboarding): ratings to the node's single-pick model (K.5, model preserved)`.

### Task 14: Retire "TheDeal" internal naming (register K.2, added 2026-08-31)

**Files:** Rename `Screen6C_TheDeal.swift` → `Screen6C_YourTithe.swift` (pbxproj 4-entry
update, not addition), `CopyBank.TheDeal` → `CopyBank.YourTithe` (+ its Task-5 extension),
all references (grep `TheDeal` exhaustively; test names included), doc comments reworded to
avoid institutionalizing "the deal" (the designer's node id `theDeal` in the prototype registry
is theirs — cite it as `node 'theDeal'` only where provenance requires).
- [ ] Compile-driven rename (no behavior change; zero user-facing string changes — the T1
      "Your Tithe." pin must survive untouched). Full suite green at the existing floor
      (no new tests, floor unchanged). Commit
      `refactor(onboarding): retire TheDeal internal naming for YourTithe (K.2)`.

### Task 15: Retire "suedeDeal" typography token naming (register K.2 follow-up, added 2026-08-31)

Same K.2 ruling, second surface — the one Task 14's report flagged as out of its file
list (its grep was case-sensitive `TheDeal`; these are `suedeDeal*`). No new register
entry: no new ruling occurred.

**Files:** `Tithe/Design/TitheDesignSystem.swift` — `suedeDealTerms` → `suedeYourTitheTerms`,
`suedeDealClose` → `suedeYourTitheClose` (definitions ~666-669, doc comments "The Deal terms" /
"The Deal close line" → "Your Tithe terms" / "Your Tithe close line", token-list array
~803-804); `TitheTests/BrandFontTests.swift` name-string pins ~115-116 (identifier + name
string only — asserted face/size/style values unchanged: Face.bold 24 .title2 / Face.bold 26
.title2); `.planning/audit-intake/TITHE-DESIGN-SYSTEM.md` token-table row (canonical living
mirror of the code). Names follow the Task 14 TheDeal→YourTithe mapping and the suede
family's screen-scoped precedent (`suedeMoment*`, `suedeAuditPill`); screen is
`Screen6C_YourTithe`. Correction to the dispatch brief, verified-in-code: `CommitmentCover`
(TemperatureWash.swift) does NOT reference these tokens — it uses no `TitheTypography.*`
at all; the only live references are the definitions, the token-list array, and the test pins.
- [ ] Compile-driven rename, zero behavior change, zero user-facing strings. Pin: the
      BrandFontTests tuple values stay literal-identical. Mutant: the rename itself —
      any missed reference fails to compile. Full suite green at floor 1523. Commit
      `refactor(onboarding): retire suedeDeal naming from typography tokens (K.2)`.
