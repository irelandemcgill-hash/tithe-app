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

> **Extended 2026-09-01 (§L.1):** this gate re-runs a second time after Tasks 16-18 (the
> All-Flows corrections wave) land — see "Gate re-walk (extends Task 12)" below for the added
> screens and matrix delta. The checklist below still governs the first pass after Task 11.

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

---

## All-Flows corrections wave, 2026-09-01 (§L.1)

**Source:** register `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §L.1 (controller's
allocation ruling, 2026-09-01), drafted from `scratchpad/all-flows-delta-onboarding.md` and
`scratchpad/all-flows-delta-sessionloop.md`. Node authority: `scratchpad/all-flows-unpacked/
node-<id>.html` (+ `styles.css`).

**Numbering correction:** §L.1 names this wave "plan tasks 15-17." Task 15 in this file was
already occupied (suedeDeal rename, landed 2026-08-31, one day before §L.1 was ruled) — the
register's numbering was written against a plan state that had since moved. Renumbered to
**Tasks 16-18** below; no task content changes, only the numbers. Flagged for the controller
(register-vs-file numbering drift, not a ruling conflict).

### Task 16: Paywall to the node's two-card grammar

**Files:** `Screen13_Paywall.swift` (full rebuild); `CopyBank.swift` (new
`OnboardingRedesignPaywall` enum near the Task 9-15 blocks — NOT `CopyBank.Paywall` at
line 1637, which sits inside the separate, unshipped "Bright Studios Redesign — DEFERRED"
section and is out of scope); pins in `TitheTests/OnboardingRedesignCopyTests.swift`.

**Ground-truth read (`node-paywall.html`):** dark ground (matches `TitheDark.gateGround`
`#1E1515`, confirmed against `EarlyExitDecisionView`/`ExitConfirmView`'s identical ground —
no dedicated grain evidence for this node, so `ExitGateGrain()` reuse is a judgment call,
same posture that view's own header already documents for exitPending/exitConfirm), back
chevron present (`onBack: { state.goBack() }`, kept), headline "Fourteen days, then you
decide." (34px/700, LEFT-aligned per `data-dc-tpl="71"` `text-align: left` — not centered
like amountFuture/amountCause/fitTarget), no sub line. Two flat cards: Annual (selected
style: bg `rgb(241,241,235)` ≈ `TitheDark.ink` `#F5F1EA`, text `rgb(30,21,21)` =
`TitheDark.inkOnBlue`/`gateGround` `#1E1515` exactly, "Annual" 18px medium + "$6.67 a month,
billed yearly" 14px + price "$79.99" 26px/700/-0.026em) and Monthly (unselected style:
transparent bg, border `rgba(245,241,234,0.24)` = `TitheDark.ink.opacity(0.24)`, "Monthly" +
"Billed every month" + "$9.99"). Footnote "Nothing is charged for fourteen days. Cancel any
time before then." Filled CTA "Start the trial" — bg `rgb(168,200,230)` = `TitheDark.blue`
`#A8C8E6` EXACTLY, text `TitheDark.inkOnBlue`, 17px/700/0.02em/58pt height (Task 18(b)'s new
`ctaLabel17` token — this screen is a fifth consumer to add to that task's retarget list).

**CONSTRAINT (money-path, hard gate):** `SubscriptionService`/StoreKit product loading,
`handlePurchase()`, `purchase()`, `restore()`, the `.task`/`.onChange` entitlement wiring, the
DEBUG bypass, and the products-unavailable retry state are UNTOUCHED — this is a presentation
re-skin only. The node's card prices ("$79.99"/"$9.99"/"$6.67 a month") are LITERAL PLACEHOLDER
TEXT in the export tool, not a pricing ruling — the rebuild renders `annualProduct?.displayPrice
?? SubscriptionService.fallbackAnnualPrice` / `monthlyProduct?.displayPrice ?? ...`
exactly as today, live StoreKit pricing wherever the node draws a price string. Do not hardcode
"$79.99"/"$9.99" as literals anywhere in the rebuilt view.

**Two flagged interpretation calls (register §L.1 — FOUNDER VETO PENDING, build tentatively to
the node per "ensure only those designs are used," but do not treat as silently settled):**
1. CTA label — the node says "Start the trial"; OB-4 (register, 2026-08-31) ruled the shipped
   "begin the practice" STANDS as a documented exception. §L.1 reads the 2026-09-01 corrections
   drop as superseding that exception since it re-confirms this exact node with no carve-out.
   Build "Start the trial" (`CopyBank.OnboardingRedesignPaywall.startTrialCTA`); flag both
   strings in the task's own pin comment so a founder veto is a one-line revert, not a re-dig.
2. Footnote — the node's short footnote replaces the shipped dynamic compliance disclosure
   (`finePrintText`: "after 14 days, $X.XX/period moves. cancel before then in settings.").
   OB-4 separately protects "compliance fine print" as a standing, shipped ruling — the node's
   own footnote line states neither the price nor the recurring period, which reads as
   placeholder/editorial copy from the export tool rather than a considered compliance
   substitution. **Judgment call, made here and documented:** KEEP the existing dynamic
   `finePrintText` computed property verbatim (same string, same logic) rather than adopt the
   node's shorter line — this is a deliberate non-adoption for the same class of reason
   `appSelection`/`linkChecking` already document (a money/compliance-adjacent surface where the
   node's literal text is not the controlling source). Do not silently swap this one.

**Rebuild scope:** migrate the screen off the deprecated `AppColor`/`AppFont`/`CreamPill`/
`CommitmentCover` system (this is the one remaining onboarding screen on it — the delta report's
own finding that no `Onboarding Redesign Task N` header exists on this file, unlike every
sibling) onto `TitheDark`/`TitheType`, matching the two-card layout to the node's metrics above.
`planCard(...)`'s existing selection logic (`selectedProduct` drives which card renders filled)
is kept — only its color/type tokens and copy move.

- [ ] Failing pins (headline verbatim, footnote KEPT verbatim as the dynamic string not the
      node's literal, CTA label verbatim, card copy verbatim, no hardcoded price literal —
      source-scan for `"$79.99"`/`"$9.99"` as bare string literals must fail the pin if found)
      RED → rebuild onto `TitheDark`/`TitheType` → GREEN. Mutant: card order swapped
      (Monthly-then-Annual) → the order pin dies. Commit
      `feat(onboarding): paywall rebuild to node's two-card grammar (§L.1, founder-veto pending)`.

### Task 17: Copy corrections batch

**Files:** `Screen9_Amount.swift:73,85`; `CopyBank.swift:2580-2592` (the "AMOUNT SCREEN,
DELIBERATELY NOT HERE" comment block — retarget, do not delete, since it is the record of the
prior ruling this task supersedes); `Screen11_FitnessConfig.swift:222-263` +
`CopyBank.swift:2640-2645` (`FitnessConfig`); `Screen9B_LinkAccounts.swift:189-211` +
`CopyBank.swift:2604-2612` (`FutureRail`); `EarlyExitDecisionView.swift:94-124`; pins in
`OnboardingRedesignCopyTests.swift`/`CoreLoopCopyTests.swift` as appropriate per existing pin
home per screen.

(a) **Amount headline** (`node-amountFuture.html`/`node-amountCause.html`, byte-identical,
`data-dc-tpl="79"`/`"81"`): "Set your Tithe." / "What is this time worth to you? Choose the
amount that moves if you end early." — retarget `Screen9_Amount.swift:73` ("What's it worth?")
and `:85` ("This is the first time you're setting the value.") to the node's verbatim pair. This
supersedes the 2026-07-31 founder ruling recorded in that file's own header (lines 15-47) and in
`CopyBank.swift:2580-2592` — the 2026-09-01 corrections drop re-confirms this exact node with no
carve-out, closing the "flagged for founder review, not silently decided" loop those comments
left open. Rewrite both comment blocks in place (dated correction, not a silent edit) to record
that the question-framing ruling is superseded, citing this task. Move the two literals into a
new `CopyBank.OnboardingRedesignAmount` enum (`headline`/`sub`) so the screen stops carrying raw
string literals, matching every sibling screen's convention.

(b) **fitTarget sub** (`node-fitTarget.html`, `data-dc-tpl="81"`): "This is what is carried if
you step away early." — `Screen11_FitnessConfig.swift:260` currently renders
`CopyBank.FitnessConfig.changeableNote` ("Changeable in Settings.") in the sub's position; the
node's sub text renders nowhere on this screen today (an oversight per the delta report, no
dated ruling covers it). Add `CopyBank.FitnessConfig.targetSub = "This is what is carried if you
step away early."` and render it at `:222-224` immediately under the headline (matching the
node's layout position, `data-dc-tpl="71"` block, BEFORE the big-figure dial) — `changeableNote`
stays where it already renders (`:260`, below the dial) since it serves a real, distinct
functional purpose (telling the member the target is editable later) that the node's sub does
not cover; the two are not interchangeable, and dropping `changeableNote` would silently remove
a fact the screen states nowhere else.

(c) **linkChecking sub** (`node-linkChecking.html`, `data-dc-tpl="81"`): "You will sign in with
your bank. Tithe never sees your credentials." — retarget `CopyBank.FutureRail.sourceSub`
(currently "This is where your Tithe is drawn from when you break focus early.",
`CopyBank.swift:2609`) to the node's verbatim credentials-reassurance line. Real Plaid Link
(money-path, hard gate) stays exactly as-is — this is a `sourceSub` string swap only, nothing
else on `Screen9B_LinkAccounts.swift:189-211` changes.

(d) **exitPending's "Keep going" sentence-case fix**: `EarlyExitDecisionView.swift:100-106`
currently renders `.textCase(.uppercase)` + `.tracking(TitheType.Tracking.ctaLabel15)` +
`minHeight: 60` — the one CTA in the exit-chain family the 2026-08-30 sentence-case fix-wave
missed (`ExitConfirmView.swift:110-133`'s own doc comment names the wave; `EarlyExitDecisionView`
carries no equivalent comment, confirming the miss). Match `ExitConfirmView.controls`'s primary
button exactly: drop `.textCase(.uppercase)` and `.tracking(...)` entirely, `minHeight: 60` →
`58`. No `CopyBank` string changes — `CopyBank.ExitPending.keepGoingCTA` ("Keep going") is
already correct; this is rendering-only, same class of fix as `ExitConfirmView`'s own.

*Known, related, OUT of this task's scope (flagged, not silently dropped):* CC-3 in the
session-loop delta report (exitPending/exitConfirm headlines render at `TitheType.statement38`
= 38px; the node specifies 34px = `TitheType.title34`, already defined and unused at this call
site) is a real, cited finding on files this task touches, but §L.1's allocation does not list
it in this wave. Not fixed here — surfaced for the controller to assign explicitly (Tasks 16-18
here, or folded into a later exit-chain pass).

- [ ] One failing pin per sub-item (headline/sub pair verbatim on amountFuture+amountCause,
      fitTarget sub renders + changeableNote still renders, linkChecking sourceSub verbatim,
      exitPending button source-scan for absence of `.textCase`/`.tracking`/`minHeight: 60`) RED
      → implement (a)-(d) → GREEN. One named mutant for the batch: fitTarget's `targetSub` and
      `changeableNote` collapsed into one string → the two-strings-both-present pin dies. Commit
      `fix(onboarding): copy corrections batch — amount/fitTarget/linkChecking/exitPending (§L.1)`.

### Task 18: sessionComplete photo layer + CTA typography wave

**Files:** (a) `SessionCompleteView.swift:58-61`, `Tithe/Models/ImagerySlot.swift` (the
`sessionCompleteGround` case, line 166); (b) `TitheDesignSystem.swift:1202` (`ctaLabel15`),
`:1260-1261` (`Tracking.ctaLabel15`), plus new `ctaLabel17`/`Tracking.ctaLabel17` declarations
near them; call sites in `SessionCompleteView.swift:407`, `Screen6C_YourTithe.swift:127`,
`StatementChrome.swift:110`, `EarlyExitDecisionView.swift:101-102`, `ExitConfirmView.swift:128`
(this lane's files — see the ownership note below); pins in `TitheTests/BrandFontTests.swift`
and `CoreLoopCopyTests.swift`/`OnboardingRedesignCopyTests.swift`.

**(a) Photo layer — CONFLICT FOUND, do not execute the delta report's directive as written.**
The session-loop delta report (`scratchpad/all-flows-delta-sessionloop.md:151-184`) states
`node-sessionComplete.html` has "no photo/image element anywhere in the DOM… confirmed by grep."
**This is false as verified directly against the file on disk**, `node-sessionComplete.html:4`:
```
<div data-dc-tpl="36" ...><image-slot data-dc-tpl="37" id="onb-sessionComplete" shape="rect"
  src="data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQAB…"></image-slot></div>
```
— a real embedded JPEG (the base64 payload alone is ~106KB, a valid JPEG SOI header, not a stub
or 1×1 placeholder), immediately followed at `:5` by the exact scrim gradient the delta report
quotes (`linear-gradient(to top, rgba(20,14,12,0.95) 0%, rgba(20,14,12,0.66) 44%, rgba(20,14,12,
0.34) 100%)`). The report's own grep evidently missed this — the image is a single ~106,000-
character line, which a length-limited or path-pattern grep (e.g. searching for `assets/img` or
a `.png` extension, the OLD authority's convention) would not match against a `data:` URI. Per
the house rule (code is truth; documents are claims — the node file outranks the report's claim
about it), **this task does NOT remove `EditorialImageView(slot: .sessionCompleteGround)`.** The
delta report's own caveat (same file, lines 179-184) already recommended a founder visual check
before pulling the mount for exactly this reason — that check is now overdue, not optional.
Action taken here: leave `SessionCompleteView.swift:58-61` and the `sessionCompleteGround`
`ImagerySlot` case untouched; file a dated correction in the delta report's own doc (see
Self-review below) rather than act on its HIGH-severity photo-removal finding. No code change,
no test change, no commit for part (a) — this sub-task closes as "verified against source,
finding reversed," not as a build step.

**(b) CTA typography — token is overloaded across TWO roles; do not redefine `ctaLabel15` in
place.** `TitheType.ctaLabel15` is used at 10 call sites across 7 files, but not uniformly as a
primary filled-pill role: `CommitUnlockView.swift:246` ("End now"), `ActiveSessionView.
swift:246` ("Unlock options"), and `ExitConfirmView.swift:141` ("Go back") are QUIET SECONDARY
text buttons reusing the same token purely for size convenience — the NEW node's CC-1 finding
(17px/700/0.02em) is scoped to primary FILLED pills only (`data-dc-tpl="261"` across every node
sampled); the node's quiet secondary actions (e.g. `node-linkChecking.html`'s "I'll do this
later", `data-dc-tpl="263"`) render smaller and unbolded. Redefining `ctaLabel15`'s value in
place — the mechanism the §L.1 border ruling's "TABS inherits by merge order" language implies —
would incorrectly bold-and-enlarge those three quiet secondary buttons too, which the node does
not specify. **Correction to the border ruling's premise, flagged for the controller:** a
token-only, zero-call-site-edit fix is not available here; the primary and secondary roles must
be split.

Add `TitheType.ctaLabel17 = Font.custom("HelveticaNeue-Bold", size: 17, relativeTo:
.subheadline)` (17pt/700, matching the literal-string-bold convention `title27`/`title29`/
`terminalWord52` already use in this same nested `Face` scale, which carries no `Face.bold`
alias) and `Tracking.ctaLabel17: CGFloat = 0.02 * 17` next to the existing `ctaLabel15`/
`Tracking.ctaLabel15` declarations (`TitheDesignSystem.swift:1202`, `:1260-1261`) — dated doc
comment citing §L.1 and this task. Retarget to `ctaLabel17` (font + add `.tracking(TitheType.
Tracking.ctaLabel17)`) at every PRIMARY-filled-pill site this lane owns: `SessionCompleteView.
swift:407` ("Done"), `Screen6C_YourTithe.swift:127` ("Continue"), `StatementChrome.
swift:110` (`StatementContinueCTA`, the shared onboarding-statement CTA this lane created in
Task 6 — its reuse across Thesis/Problem/Tagline/HowItWorks/PathConcrete/the fork means this one
retarget fixes six screens at once), `EarlyExitDecisionView.swift:101-102` ("Keep going" — same
button Task 17(d) also touches; land Task 17 first so this diffs cleanly against its output),
`ExitConfirmView.swift:128` ("Move it and step away").

**Explicitly NOT touched — file-ownership border (`CommitUnlockView.swift`, `ActiveSessionView.
swift` — Home/session-loop surfaces, Tabs-owned per this plan's Global Constraints):** their
primary CTAs ("Keep reclaiming", "Stay focused") stay on `ctaLabel15` (15pt/500/uppercase) in
this wave. Because the fix is NOT token-only (per the finding above), these two files do NOT
"inherit by merge order" as §L.1 framed it — they need their own explicit retarget to
`ctaLabel17`, which is Tabs' pickup, not automatic. Flag this correction to the controller before
closing §L.1's border ruling as satisfied.

- [ ] `BrandFontTests` pin: `ctaLabel17`'s face/size/tracking values, and `ctaLabel15`'s
      unchanged 15/medium/untracked values (regression pin — proves the split, not a merge).
      Copy-adjacent pins: source-scan confirming `EarlyExitDecisionView`/`ExitConfirmView`/
      `SessionCompleteView`/`Screen6C_YourTithe`/`StatementChrome` reference `ctaLabel17`, and
      `CommitUnlockView`/`ActiveSessionView` still reference `ctaLabel15` (documents the
      boundary, not an oversight). RED → implement → GREEN. Mutant: `ctaLabel17`'s weight
      reverted to `Face.medium` → the `BrandFontTests` face-string pin dies. Commit
      `fix(onboarding): split ctaLabel17 (primary pills) from ctaLabel15 (secondary text), §L.1`.

## Gate re-walk (extends Task 12)

Task 12's gate re-runs after Tasks 16-18 land, in addition to Tasks 1-15: re-screenshot
`Screen13_Paywall`, `Screen9_Amount` (both rails), `Screen11_FitnessConfig`'s `fitTarget` step,
`Screen9B_LinkAccounts`'s `linkChecking` step, `EarlyExitDecisionView`, and every
`ctaLabel17`-retargeted screen (`SessionCompleteView`, `Screen6C_YourTithe`, and the five
`StatementChrome`-scaffolded screens) — standard + AX5, `showThirds` where applicable. Matrix
update: `paywall` flips DB (was the sole non-DB onboarding node per the delta report); no other
matrix row changes (all 24 remaining nodes were already correctly scored UNCHANGED/DB before this
wave). Founder-gate items carried into this re-walk, not resolved by it: the two Task 16
interpretation flags (CTA label, footnote), the Task 18(a) photo-layer founder visual check, and
the pre-existing open items in §L.1's FOUNDER DECISIONS OPEN list (ledger wording, linkComplete's
two-account structure, fitnessExit's escape hatch — none of which this lane's files touch).

## Self-review (house standard)

**Spec coverage against the delta reports:** every onboarding-delta finding rated MEDIUM or
higher (amountFuture/amountCause HIGH, linkChecking MEDIUM, fitTarget MEDIUM-HIGH, paywall HIGH)
is assigned to Task 16 or 17. LOW-severity un-sourced sub-lines (`linkChoose.destinationSub`,
`fitGoal.goalSub`, `charityPicker.sub`) are correctly NOT included — §L.1's allocation did not
list them, and this session's task instructions did not either; not silently dropped, just
out of this wave's scope (they are LOW/no-founder-flag items with reasoned code comments already
in place). Every session-loop finding this lane's files touch is covered: CC-2 (Task 17d), the
sessionComplete photo finding (Task 18a — reversed on verification, not silently skipped), CC-1
(Task 18b, corrected in scope from "all consumers" to "primary-pill consumers this lane owns").
CC-3 is explicitly flagged out-of-scope rather than silently dropped (Task 17, closing note).
fitnessExit and conseq* are Tabs-owned per §L.1's own allocation table — correctly absent here.

**Placeholder scan:** no `TODO`, no invented copy — every string above is either the node's
verbatim text (quoted from the read files) or an existing `CopyBank` constant being retargeted
to it. Task 16's price literals are explicitly named as forbidden (the "never hardcode a price"
constraint is written into the pin requirement, not just the prose).

**Type consistency:** `ctaLabel17` follows the existing numeral-suffix convention
(`title34`/`statement38`/`stakeFigure62`) rather than reusing/renaming `ctaLabel15` in a way that
would desync its name from its rendered size — the alternative (redefine in place) was
considered and rejected in Task 18(b) once the mixed-role finding surfaced, not left ambiguous.

**Corrections filed against source documents (dated, visible, per the engineering method — not
silent edits):**
1. `scratchpad/all-flows-delta-sessionloop.md:151-184` — the "no photo/image element" claim for
   `node-sessionComplete.html` is WRONG; the node carries a real embedded photo at line 4. Task
   18(a) reverses the report's HIGH-severity recommendation on this evidence.
2. `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §L.1 — "plan tasks 15-17" renumbered to 16-18
   (numbering drift against this file's own state, not a ruling change).
3. §L.1's border-ruling framing ("shared-token change… TABS inherits by merge order") assumed a
   single-role token; Task 18(b) documents that `ctaLabel15` is actually two roles and a
   token-only fix is not available — `CommitUnlockView`/`ActiveSessionView` need their own
   explicit Tabs-side retarget, not automatic inheritance.

**Commit:** `docs(plan): all-flows corrections wave — tasks 16-18 (§L.1)`.

> **Dated scope addition to Task 18 (controller, 2026-09-01, from Task 16's review):** Task 18(b)'s
> typography wave also resolves the display-weight gap: the node draws 34px/700 headlines but
> TitheType.title34 renders regular (systemic — Screen13_Paywall.swift:190-197 and
> CommitReviewView.swift:107-109 share it). Add a bold display token per the node and retarget
> consumers per-consumer against each consumer's OWN node (verify weight in the node before
> changing any call site; some nodes may draw regular). Also: Task 18 explicitly retargets the
> paywall CTA to ctaLabel17 (it rides interim ctaLabel15 today).

### Task 19: Manifesto off the June suede (§L follow-up, added 2026-09-01)

> Provenance: the founder flagged the live blue-suede manifesto ("why is this background
> treatment still live?"). ManifestoView was rebuilt to the then-authoritative comp (suede
> manifestoWash, ALL-CAPS beats) and passed the core-loop gate; no later authority included a
> manifesto node, so the June-2026 suede direction survived by omission. Missing-screens
> protocol: derivative → in-house restyle under design law. FOUNDER MAY FLIP to a handoff doc.

**Files:** Modify `Tithe/Screens/ManifestoView.swift` (ground + chrome restyle ONLY: TitheDark
ground per the statement-world grammar; beat imagery slots KEPT — EditorialImageView(slot:
beat.slot) stays, founder finals drop in; SuedeGrain → the house grain treatment; the comp-cream
#EDE7D3 chrome color → TitheDark ink ladder equivalents, dated). KEEP byte-identical: all beat
copy (CopyBank.Manifesto — counsel-adjacent manifesto text untouched), beat sequencing, Skip
target, dot behavior, the "Continue" ctaFinal (R-V2-1 pin). Do NOT restyle to uppercase removal
or copy edits — chrome only.
**Test:** extend ManifestoTests — ground-token source-scan pin (no suede tokens remain in the
file), chrome-token pin; retarget any pin asserting suede/cream values. Mutant: reintroduce
TitheSuedeBackground → the source-scan pin dies → revert.
- [ ] Pins RED → restyle → GREEN → full suite xcresulttool, floor bumped by exact net-new in its
      own chore(gate) commit. Screenshot at 402x874 for the re-gate set. Commit
      `feat(onboarding): manifesto to the dark statement world (suede retired, Task 19)`.
