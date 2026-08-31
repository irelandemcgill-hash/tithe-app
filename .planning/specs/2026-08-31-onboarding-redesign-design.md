# The Onboarding Redesign — design spec

**Status:** drafted for founder review (2026-08-31). Brainstorm ran as: recon inventory
(`scratchpad/onboarding-redesign-recon.md`, verified-in-code) + founder rulings OB-1..4
(spec-delta register, 2026-08-31) + the standing D14/D15 routing rulings + the Aug 30
audit's locked onboarding strings (routed here by the audit-deltas plan).
**Target:** the submission build (Oct 1; submit ~Sept 18).
**Source of truth:** the 2026-08-31 bundle at
`scratchpad/design-drop-2026-08-31/design_handoff_tithe_app/` — `Tithe Prototype.dc.html`
onboarding nodes (+ `Tithe Manifesto/Sign In/Permissions.dc.html`), `Flow - Onboarding` /
`Flow - Cold Start` / branch / convergence flow sheets, `design-law.md`, `feedback.md`.
Where bundle documents disagree with built node markup, recorded rulings settle it;
otherwise node markup wins.

## 1. What this is

All 16 onboarding beats + the three branch rails + convergence rebuilt pixel-faithful to
the prototype. **Routing does not change** — the shipped spine already matches the
prototype beat-for-beat (D15 manifesto cold open; D14 signIn → permissions; verified in
`OnboardingState.swift:581,689-757`). The work is per-screen content, structure, and
imagery. Rebuild sizes from recon: **S=6, M=8, L=8** (per-screen table in the recon doc —
its rows are normative input to the plan).

## 2. Rulings (binding)

| # | Ruling |
|---|---|
| OB-1 | startingSchedule = HYBRID: the shipped personalized intake quiz survives; the REVEAL renders in the node's grammar (fact rows, CTAs "Looks right" / "Start from nothing"); celebration's "You start reclaiming tomorrow at 7." derives from the draft's real earliest block (dynamic hour). Reveal copy: founder/CMO/designer three-way reconciliation happens AT PLAN REVIEW of this slice — both existing locks are on the table. |
| OB-2 | Fitness rail = the prototype's SINGLE-UNIT model: fitGoal "How do you want it measured?" (steps / calories / minutes / workouts, single-select) → fitTarget "How much?" (unit-appropriate range; prototype shows 500–5,000 for steps). Supersedes the shipped compound steps+active-minutes model. HealthKit read rails for all four units already exist (`HealthKitService.readTypes`, per permissions footnote ruling D8). FitnessConsequenceService/goal handling gets its own reconnaissance task in the plan BEFORE any screen work touches it — engine change, not restyle. |
| OB-3 | Fork = cells OVER photograph (`woman-lamb-ledge`), scrim discipline per the commit-screens precedent (text-safe zones proven on-simulator). |
| OB-4 | Paywall keeps the shipped documented rulings (CTA "begin the practice", no discount framing, full compliance fine print); plan order Annual-first already matches. A one-line note goes to the designer so the next bundle reflects them. celebration's "Take your Tithe." line is REPLACED (brand-reserved phrase per feedback.md:171) — replacement drawn from the node ("Enter Tithe" CTA; the line above the CTA drops or uses the node's own copy). |
| (carried) | D15: manifesto cold open; final CTA "Continue" (R-V2-1, already shipped by audit-deltas). D14: signIn → permissions. Permissions screen's shipped deviations (D18 kicker drop, D8 code-true footnote, D15 sub trim, A6 "Settings") STAND — they are corrections, not gaps. appSelection keeps the real FamilyActivityPicker (platform-correct divergence). |

## 3. Locked copy adoption (the Aug 30 audit strings, routed here)

Verbatim, pins enforce; full per-screen copy in the recon doc §"Key per-screen locked copy":

- howItWorks: "How it works." + the three numbered steps (…"02 Step away early and your
  Tithe moves."…) — replaces the shipped path-naming card list (the fork owns the path
  reveal; howItWorks stays path-agnostic).
- fork: locked sub + the three one-line cells (Future "Your Tithe invests into your own
  financial future." / Fitness "Your Tithe is repaid in movement." / Philanthropy "Your
  Tithe goes to a worthy cause."), order Future→Fitness→Philanthropy.
- pathConcrete: "Nothing is lost." + method-aware single sub.
- theDeal: headline "Your Tithe." (the shipped "Here's the deal." is a recorded miss —
  ships in the FIRST task of the plan) + the fact-cell triplet grammar.
- audit: intro "Before you set your Tithe, an audit." / platforms "Which of these takes
  the most?" + "All that apply." / ratings "What did it give back?" (exact RATE_OPTS vs
  shipped options diff is a plan-recon item) / NEW commitments question "What do you want
  back?" + "All that apply." (WANTS: mornings · evenings at home · focus at work · time
  with people) / noted "Noted." + the echo-back of the member's own wants ("You want your
  mornings back. Nothing is set yet. You set your own Tithe."; neutral line on skip).
- appSelection: "What gets shielded." + "These apps close while you reclaim."
- Future rail: "Set your Tithe." / "Where does your Tithe go?" / "Which account does it
  leave from?" — and the two shipped lowercase-"tithe" capitalization violations fixed.
- Philanthropy: "Which cause?".
- celebration: "Your time is your own again." + dynamic "You start reclaiming tomorrow
  at {hour}." + CTA "Enter Tithe".
- thesis/problem/tagline: the statement-grammar headlines per node (thesis drops the
  shipped extra sub/eyebrow; problem gains its sub line).

## 4. Structure changes (the L items)

1. **problem / tagline / howItWorks / pathConcrete / theDeal / auditNoted / celebration →
   full-bleed photo statement grammar** (per node), replacing red-gradient / flat / mist
   grounds. Statement layout skeleton is shared — build ONE `StatementScreen` scaffold
   (photo slot + headline/sub/steps + bottom CTA per node metrics) and express each
   screen through it rather than seven bespoke layouts.
2. **Audit "wants" model:** `commitmentsStep` becomes the WANTS question — new state +
   persisted field (extend `AuditResult` with `wants: [String]`; existing `commitments`
   field retained for stored history, no destructive migration), `auditNoted` builds the
   echo line from it. The retake flow (`AuditPlatformSelectionView` etc.) follows the
   same question change.
3. **Fitness rail rebuild** per OB-2 (two screens; engine recon first).
4. **startingSchedule hybrid** per OB-1 (quiz kept; reveal re-skinned to node grammar;
   celebration hour wired from the draft).

## 5. Imagery slots (new this slice)

Eight new `ImagerySlot` cases appended in declaration order, contracts per node scrims:
`problemBackdrop` · `taglineBackdrop` · `howItWorksBackdrop` · `forkBackdrop` ·
`pathConcreteBackdrop` · `theDealBackdrop` · `auditNotedBackdrop` · `celebrationBackdrop`.
Bundled dev defaults from the bundle's assets (all present, incl. `woman-lamb-ledge` and
`bedroom-tithe`); `forkBackdrop`/`celebrationBackdrop` reference the same image under two
contracts. Order pin updated first, per the established ImagerySlot pattern. Final
photography rides the existing imagery-pipeline gate (~Sept 12) — candidates for the two
genuinely new scenes kick off at spec approval.

## 5a. Operating model (binding, 2026-08-31)

Every screen task in this slice runs under `.planning/SLICE-OPERATING-MODEL-2026-08-31.md`:
Goal-1 visual-foundation-first (copy/assets are swap-clean iteration layers, never gate
blockers), Goal-2 Screen Interrogation seat per screen (purpose → member flows → wiring
trace → WIRING-FLAGs), missing-screens protocol (derivative = in-house design subagent
under design-law; novel = founder handoff doc), standing bug-hunting reviewer with
fix-in-slice mandate. The TestFlight embargo (register, 2026-08-31) holds until the
full-app coverage matrix reads design-built.

## 6. Testing

Copy pins for every §3 string (verbatim + banned-vocab sweeps + the capitalization rule:
member-facing "Tithe" the value noun is always capitalized); routing pins unchanged
(ResequenceRoutingTests stays green untouched — any routing diff is a defect); audit WANTS
model tests (state, persistence round-trip, echo-line builder incl. skip-neutral and
multi-want composition); StatementScreen scaffold snapshot-free layout tests where
extractable (anchor fractions, not pixels); fitness single-unit engine tests per its recon;
schedule-reveal derivation test (earliest block → celebration hour); every rebuilt screen
walked on-simulator at standard + AX5 with showThirds; founder screenshot gate BEFORE
merge; floors by execution.

## 7. Refusals

Never touch routing (the spine is done) · never a second statement scaffold · imagery
through slots only, never direct assets · the witness/link consent surfaces
(`CopyBank.WitnessConsent`) keep their counsel-reviewed text — the Future rail restyle
must not reword them · permissions' code-true footnotes never regress to prototype fiction
· no screen teaches path names before the fork.

## 8. Open items resolved at plan time

- RATE_OPTS exact content diff (recon follow-up flagged).
- OB-1 reveal copy three-way reconciliation.
- Whether `Screen5B_HowItWorks`'s Save/Move/Give card components are reused anywhere
  (grep before deletion).
