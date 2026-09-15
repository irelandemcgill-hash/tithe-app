# What loved products do, and where Tithe stands: gap analysis (2026-09-15)

Founder brief (2026-09-15): competitive and market research on the qualities that make the best
apps and brands loved, then the gap between Tithe as it stands and the top 5%, for (A) the Worthy
Habits feature alone and (B) the whole app and its interaction mechanics, including how the member
feels on opening it and whether it carries the pride of owning a tier-3 brand. Fresh web research
first. Output: a set of proposed changes for review, not changes made.

Inputs, all in this folder: `tier1-category.md` (Opal, Brick, Forest, one sec),
`tier2-adjacent.md` (Headspace, Calm, Duolingo, Oura, Whoop), `tier3-brands.md` (Rhode, Dairy Boy,
Crown Affair, Miu Miu, Reformation, Westman Atelier, Aman), `psychology.md` (the evidence base).
Every report labels its claims verified, secondary or inferred and dates every source. Tithe-side
facts cite `file:line` on `redesign-2026-09` at `6d39ab9`. Nothing in this document is applied.

**The ruling this document runs under.** The brand law is respected; where the evidence says a
rule costs something, it is flagged in §5 for the founder, never resolved here.

---

## 1. The verdict

Tithe's brand law is closer to the long-run evidence than any competitor's mechanics, and the
tier-3 brands validate it almost line for line: none of the seven praise the customer, six are
defined by a published refusal, all seven retain by handing timing to the customer, and the
psychology literature says contingency (not ornament) is what damages attachment. The ban on
streaks is right on the published data; Duolingo's own lifts from streak ornament are +1.7% and
+0.38%, and the peer-reviewed harm is real.

What the top 5% have that Tithe does not yet have is not a mechanic to add. It is five things:

1. **The cue.** The single largest evidenced lever in the literature (implementation intentions,
   d = 0.65 over 94 tests) is a habit stored as "after X, I will Y". Tithe's quiz asks for values,
   weights and pace, never the cue.
2. **A first open that gives before it asks.** The category's rating and its billing rage both
   track the paywall's position. Tithe asks for identity (Sign in with Apple) and a trial purchase
   before the first session.
3. **A promise that is kept by the code.** Onboarding says "That is all Tithe will ever send you"
   and "No reminders. No encouragement. No streaks." Session reminders default to on
   (`SettingsView.swift:67`) and a weekly summary fires. The refusal is the marketing; today the
   mechanism contradicts it.
4. **Evidence at the friction moment.** The shield says "In session / Shielded until it is back
   on." and nothing true about the member's own session. one sec's breath habituates in two weeks;
   its counter keeps working. Tithe's countdown from persisted `startedAt` is the anxiolytic fact
   the evidence asks for, and the shield does not show it.
5. **An artefact.** Brick's object and Forest's forest are the two multi-year loyalties in the
   category. Tithe's artefacts (money moved into the member's own savings, the reclaimed-time
   tally, the ledger) are real and better than either, and are not yet drawn as a record the
   member would mind losing.

The pride question (B) answers itself once those five are in place: the tier-3 evidence says
restraint *is* the pride signal, and Tithe already refuses the right things. What it lacks is the
arrival beat, the definite article, and the published no-list that turn a private refusal into a
membership.

---

## 2. What the top 5% share (ten qualities, with the evidence)

| # | Quality | Strongest evidence | Tithe today |
|---|---|---|---|
| Q1 | **The cue is asked for, not just the value.** "After X, I will Y." | Gollwitzer & Sheeran 2006, 94 tests, d = 0.65 (`psychology.md` §8.1); Headspace's third question "When do you want to meditate?" (`tier2` §1.2) | Absent. Three questions: what matters, what weighs, pace (`HabitsScreens.swift:989-996`) |
| Q2 | **Nothing is contingent.** No reward withheld, no status lost. | Deci, Koestner & Ryan 1999, 128 experiments, d = −0.28 to −0.40 (`psychology.md` §1.3); Silverman & Barasch 2023 on broken streaks (§2.2) | Ahead. No streaks, no badges; the Tithe is a price the member set, never a penalty levied |
| Q3 | **The lapse is not a wound.** Suspend the measure, or carry it forward; never a zero, never a repair to buy. | Oura Rest Mode, Whoop sleep debt (`tier2` §3); repair availability drains motivation (Silverman) | Ahead in law ("Carried"), behind on the habits count (a score; §4 G-A2) |
| Q4 | **Value before the ask.** Lesson before account, tree before paywall. | Brick 4.9★/54K with no paywall; Opal and one sec paywall at 1:48 and 0:45 and own the billing complaints (`tier1` cross-app §1); Duolingo's lesson at screen 10, account at 13 (`tier2` §1.1) | Behind. Sign-in follows the audit and precedes permissions and app selection; the trial sheet follows; all before the first session (`OnboardingState.swift:722-732`, `PaywallScreen.swift:115`). *Corrected 2026-09-15 by ecosystem pass 1 (S1, verified): the first draft cited a stale comment at `TitheApp.swift:490` and placed sign-in after app selection.* |
| Q5 | **Friction that tells the truth.** The durable intervention informs; the ritual habituates. | one sec's counter outlives its breath (`tier1` §4.2); Fitz et al. 2019: bounded and legible beats "off" (`psychology.md` §6.2) | Behind. The OS shield is static copy (`ShieldCopy.swift:36-40`); the countdown lives only in-app |
| Q6 | **Timing handed to the member.** A stated cadence is permission; an unscheduled push is a nag. | Reformation's weekly drop, Aman's postcard, Crown Affair's wash (`tier3` cross-brand §1); Headspace's push is the content, Duolingo's is an invoice (`tier2` §4) | Mixed. The promise is shield-only; the code sends reminders by default and a weekly pointer ("Your session history has the details", `CopyBank.swift:1036`) |
| Q7 | **Quiet, immediate acknowledgement.** The member feels successful; the product never cheers. | Fogg: celebration "does not have to be something you say out loud" (`psychology.md` §4.2) | At the bar on law; unverified on the mark (200ms colour only per `WORTHY_HABITS.md:157`; the shipped card fires `TitheHaptics.tap()`) |
| Q8 | **An artefact the member would mind losing.** | Brick's verb, Forest's forest (`tier1` §5); brand love = anticipated separation distress (Batra et al. 2012, `psychology.md` §7.1) | Behind on draw, ahead on substance: real savings moved, reclaimed-time tally, the ledger |
| Q9 | **A published refusal.** The no-list is the marketing. | Westman's no-list, Aman's no advertising, Crown Affair's "loaded language" (`tier3` cross-brand §2) | Behind on Home, the tabs, the shield and Settings. *Corrected 2026-09-15 by ecosystem pass 1: understated in the first draft; onboarding carries six published refusals and Worthy Habits four (`TheDealScreen.swift:75`, `LinkConsentScreen.swift:342-347`, `HabitsScreens.swift:1016, 1037, 1102, 1123`).* |
| Q10 | **The end is the memory.** Duration barely registers; the last screen is the session. | Peak-end rule, Kahneman et al. 1993 (`psychology.md` §7.3) | Ahead. "Finished on its own. Nothing is due." / "$10 to Future." are calm terminals; one eyebrow to check ("Your Tithe is due", `SessionExitScreens.swift:178`, "due" sits beside the banned "owed") |

---

## 3. Scorecard

Scale: **Ahead** (Tithe exceeds the bar), **At** (meets it), **Behind** (a top-5% product does
this and Tithe does not), **Missing** (no surface exists). Each row cites what was checked.

### A. Worthy Habits

| Dimension | Score | Evidence on Tithe's side |
|---|---|---|
| The questions (value, threat, pace) | At | Three questions, seven options each; not a choice-overload risk (Scheibehenne 2010); threat named beside value is the affirmation configuration that works (`psychology.md` §8.1, §8.3) |
| The cue | Missing | No "when" or "after what" anywhere in the flow; `SchemaV3.WorthyHabit.habitDescription` (`SchemaV3.swift:23`) is nullable and empty today. *Corrected 2026-09-15 (pass 1, S8 F3, verified): the field is not unused; `WorthyHabit(from:)` writes it from the library entry's description (`SchemaV3.swift:69`, pinned `SchemaV3Tests.swift:151`), and all 22 entries pass nil. A cue stored there needs the pin plan 8 §4 names.* |
| The answer returns | Ahead | The proposal is the member's own values as tomorrow's habits, the structural advantage Oura's quiz lacks (`tier2` §1.4, §1.6) |
| Proposal ownership | Behind | The library proposes; the member can swap but not reword. IKEA effect requires labour on the object (`psychology.md` §4.3) |
| Day-one completion | Behind | "Keep these" lands on the habits view at "0 of 5"; the IKEA boundary says unfinished labour earns nothing (§4.3) |
| Acknowledgement on a mark | At (unverified) | Design: colour transition only; the shipped card adds a haptic; plan 8 H5 toggles today only |
| The count as a score | Behind | "2 of 5 today" on the card, "N of M marked today" as the habits-view hero; one in three trackers screens positive for score fixation despite careful copy (`tier2` §2.2) |
| Lapse treatment | Ahead | No streak, no repair, no zero-day chain; tenure is a monotone tally ("12 days") |
| Attested, unverified | Ahead | "Marked on your word. Never verified."; HealthKit never counts habits (`WORTHY_HABITS.md:312`); the design sits at the effective low-monitoring end (`psychology.md` §5) |
| The bound session's end | At (staged) | `habLifted` ends on the reclaimed figure, the right last note; the hold is a proposal (plan 8 §2.3) |
| Voice | Ahead | Body-as-subject and act-not-person already the law; matches Oura, Whoop, and all seven brands (`tier2` §5, `tier3` cross-brand §3) |

### B. The whole app

| Dimension | Score | Evidence on Tithe's side |
|---|---|---|
| The promise | Ahead | "Your attention has a price." / "You set the price. It holds." is the category's only non-restriction thesis (`ThesisScreen.swift:41`, listing draft §2) |
| First open, value before the ask | Behind | Manifesto → thesis → deal → problem → how it works → fork → paths → the audit → sign-in → permissions → app selection → money → the trial sheet → first session (*order corrected 2026-09-15, pass 1 S1*). Brick and Forest reach value in two minutes with no sheet |
| The arrival beat | At | Home idle: photograph, "Decide where your attention goes.", one CTA (`HomeIdleScreen.swift:224-227`); Aman's arrival is a beat of nothing before any transaction (`tier3` §7.6) |
| The friction moment | Behind | Shield: "In session" / "Shielded until it is back on." (`ShieldCopy.swift:36-40`); no minutes-left, no session name; the attempt count is recorded but honest-by-design never shown (`ShieldConfigurationProvider.swift` #96) |
| The escape hatch | Ahead | "Take my Tithe" / "End now" / "Move it and step away": priced, self-chosen, the product never profits (`psychology.md` §3.4); Brick's "Back to living." is the only peer |
| The consequence's framing | Ahead | Self-transfer default has the best take-up-to-effect ratio in the literature (SEED 28.4%, `psychology.md` §3.3); "$10 to Future." states a transfer, never a loss |
| Cadence and notifications | Behind (integrity) | Promise: shield only (`PermissionsScreen.swift:777-781`, Profile row "Shield only" `ProfileScreen.swift:407`). Code: reminders default on (`SettingsView.swift:67`), weekly summary pointer, audit check-in |
| Continuity without a chain | Ahead | "Reclaimed this month" is a monotone tally; Clarity bars are a week grid, no chain (`psychology.md` §2.4) |
| The insight line | At | One sentence, no count; lacks the affordance clause and hedge Oura uses; a tie flips the weekday between launches (task filed) |
| The artefact | Behind | The ledger is a list; the reclaimed record is a figure; no "with Tithe since"; nothing drawn as an autobiography of attention (Forest) |
| Refusals published | Behind | Only on the permissions footnote; not in Settings, not in the listing |
| Tenure (Evergreen) | Missing | Nothing changes for a long-term member except Home getting shorter; no rule strips explanatory subtitles after familiarity (`tier3` §2.6, §4.6) |
| Craft signals | Ahead | Neue Haas hierarchy, no shadows, 140–420ms ease-out, Member vocabulary (Oura/Whoop precedent) |
| Community | Ahead | Presence not performance; editorial pieces are Miu Miu's gift-not-product cadence (`tier3` §4.3) |

---

## 4. The gaps, ranked by effect against cost

Effect: what the evidence says it buys. Cost: engineering plus the decision it needs. Ranked by
effect first, then cost.

| # | Gap | Effect | Cost | Owner |
|---|---|---|---|---|
| G-A1 | **No cue on a habit** | High (d = 0.65) | Medium: one proposal-step affordance, stored in `habitDescription`, no schema change; new copy (founder) | Founder copy, plan 8 amendment |
| G-B1 | **Notifications contradict the promise** | High (integrity of the central refusal) | Low: default `remindersEnabled` to false under the flag; weekly summary opt-in; copy unchanged | Eng, plan 9 (Settings) |
| G-B2 | **Sign-in and paywall before the first session** | High (category evidence) | High: an app-managed first session before the sheet touches StoreKit gating, a money-path proposal; sign-in order is FD-19's | Founder (FD-29/30), staged proposal |
| G-B3 | **The shield shows nothing true** | High (Fitz: bounded beats off; one sec: evidence outlives ritual) | Low-medium: the extension already reads the app group; minutes-left and the session name are there; copy is founder's | Founder copy, small plan |
| G-A2 | **The habits count is a score** | Medium | Medium: tenure-first hero or a rest-day state (Oura); a founder draw | Founder decision |
| G-A3 | **Day one ends without a mark** | Medium (IKEA boundary) | Low: after "Keep these", land on the habits view with the first row in reach; no copy needed, or one line (founder) | Plan 8 amendment |
| G-B4 | **The weekly moment is an invoice** | Medium | Low: rewrite one string as a postcard, no pointer, no count; publish the cadence in Settings | Founder copy |
| G-B5 | **The no-list is unpublished** | Medium (brand) | Low: a Settings "What Tithe never does" row set and the listing | Founder copy, plan 9 |
| G-A4 | **Proposed habits cannot be reworded** | Medium | Medium: "Write your own" pre-filled from a proposal row | Plan 8 amendment or later |
| G-A5 | **Acknowledgement on a mark unverified** | Medium (Fogg) | Trivial: `TitheHaptics.tap()` on the toggle, as the shipped card does | Plan 8 Task 1 |
| G-B6 | **No artefact the member would mind losing** | Medium-high | Medium-high: the ledger as a day grid of reclaimed time (no chain), "with Tithe since" on Profile | Later plan (Clarity or Settings) |
| G-B7 | **No Evergreen tier** | Medium (tier 3) | Medium: a familiarity rule stripping subtitles after the second view; C7-adjacent | Founder decision, C7 |
| G-B8 | **Insight line lacks the affordance and flips on ties** | Low-medium | Low: the shape "observation + affordance", hedged; the tie fix is filed | Eng |
| G-B9 | **"Your Tithe is due"** | Low | Trivial: one eyebrow, copy audit already flags the class | Founder copy |

---

## 5. Where the law costs you (flagged, not decided)

- **"That is all Tithe will ever send you."** The evidence says off-with-no-exit is its own anxiety
  and a scheduled gift is the only push compatible with a no-nagging law (Fitz 2019; Headspace's
  content-as-notification). A single stated weekly line is consistent with the refusal; a session
  reminder defaulted on is not. The cost of the law as written is one weekly postcard; the cost of
  the code as written is the promise.
- **"Completion is not celebrated over carrying."** Fogg's mechanism requires the member to feel
  successful immediately; silence after an act is absence of feedback, not calm. A haptic and a
  200ms settle satisfy both. No cost if acknowledgement is immediate; a real cost if any mark lands
  silently.
- **"Numbers carry the display weight."** True for reclaimed time (a tally). For a daily habits
  count it collides with the orthosomnia evidence: a number a member can score badly on will be
  scored on regardless of copy. The law's own answer exists (empty modules disappear; Carried, not
  lost); the habits hero may need to be tenure, with the day's count subordinate.
- **Copy is FINAL.** Five of the fourteen proposals need a string the prototype does not carry
  (the cue, the postcard, the no-list rows, the shield line, the day-one line). They are routed as
  P-items and FDs, not written here.

---

## 6. Proposed changes for review

Each proposal names what changes, why, where, the cost, and the decision it needs. None is applied.

**PC-1 · Ask for the cue (G-A1).** On `habProposal`, each row gains a quiet "When?" affordance
offering a short list of cues drawn from the member's own day (after coffee, after the session
ends, before bed, after lunch) plus "in my own words"; the chosen cue is stored in
`SchemaV3.WorthyHabit.habitDescription` and shown under the habit label on the habits view and the
Clarity card as a sub-line. No schema change; a screen state and copy. Evidence: `psychology.md`
§8.1, principle 1. Decision: **FD-57** (the cue as part of the proposal; the cue list is founder
copy, P-16). Plan 8 amendment: Task 0 gains the sub-line, Task 1 the store.

**PC-2 · Keep the notification promise (G-B1).** Under the flag, `tithe.notif.remindersEnabled`
defaults to false, the weekly summary is opt-in from Settings, and the audit check-in is removed
from the default set; the Profile row "Notifications: Shield only" becomes true. Copy unchanged.
Evidence: the promise at `PermissionsScreen.swift:777-781`; `tier3` cross-brand §1. Decision:
controller-level (it makes the code match final copy); recorded as **FD-58** so the founder can
choose the opposite (rewrite the promise) instead. Plan 9 (Settings) Task.

**PC-3 · The shield states the session (G-B3).** The OS shield's subtitle carries the true facts the
extension can read from the app group: the session name (Morning, or the schedule block's label,
plan 5 L6) and the minutes left to reclaim; the attempt count stays unshown (an upper bound, not an
honest number). One line, founder copy (P-17), in the shape "41 minutes left to reclaim." Evidence:
`psychology.md` §6.2 principle 9; `tier1` §4.2. Decision: **FD-59**. Small plan; the extension is
not money-path.

**PC-4 · The first session before the sheet (G-B2).** The member runs one session inside
onboarding, before Sign in with Apple (which today follows the audit; *order corrected 2026-09-15*) and before the trial sheet, with the Tithe held locally and
the money gate deferred until the account exists (a first session with no destination linked
cannot move money anyway). Evidence: `tier1` cross-app §1; `tier2` §1.1. Cost: onboarding order
(FD-19 territory), the paywall gate (StoreKit, money path) staged as a proposal
(`.planning/proposals/2026-09-15-first-session-before-the-sheet.md`, to write on the founder's
word). Decision: **FD-60**, alongside FD-29/30.

**PC-5 · Day one ends with a mark (G-A3).** After "Keep these", the habits view opens with the
first row offered rather than the whole list at rest: the same screen, the first row's mark circle
drawn in the accent outline (no new copy), so one tap completes the IKEA box. Evidence:
`psychology.md` §4.3, principle 8. Decision: a design draw (**FD-61**); plan 8 Task 0 if approved.

**PC-6 · Tenure first, the count second (G-A2).** On the habits view the hero becomes the practice's
tenure ("47 days practised", a tally that cannot break) with "2 of 5 today" as the subordinate line;
the Clarity card keeps its count. A member-invoked rest day (Oura's Rest Mode) is drawn as an
option: the count is not computed, not shown, for that day. Evidence: `tier2` §2.2, §3, §7;
`psychology.md` §2.4. Decision: **FD-62** (the hero) and **FD-63** (the rest day); copy P-18.

**PC-7 · The weekly postcard (G-B4).** `weeklySummaryBody` becomes one true line with no pointer and
no count, in the register of Headspace's pushes and Aman's postcard, sent on a stated day; Settings
names the day. Evidence: `tier2` §4; `tier3` §7.6. Decision: founder copy (P-19); plan 9.

**PC-8 · Publish the no-list (G-B5).** A Settings section, "What Tithe never does", carrying the
refusals as flat rows (no streaks, no reminders, no celebration, no selling of attention, never
verified), and the same list in the App Store description. Evidence: `tier3` cross-brand §2, §6.6.
Decision: founder copy (P-20); plan 9 and the listing draft.

**PC-9 · A haptic on every mark (G-A5).** `TitheHaptics.tap()` in `RedesignHabitsWrites.toggleTodayMark`
callers, as the shipped card does (`DashboardHabitCard.swift:86`). Evidence: `psychology.md` §4.2.
Decision: none; plan 8 Task 1.

**PC-10 · Reword a proposed habit (G-A4).** Long-press or a quiet "Edit" on a proposal row opens
`habCustom` pre-filled with the row's label and category. Evidence: IKEA effect (§4.3). Decision:
**FD-64**; plan 8 or the next.

**PC-11 · The ledger as a record (G-B6).** The reclaimed-time record drawn as a twelve-week day grid
(density, no chain, misses as absence), and "with Tithe since March" on the Profile root.
Evidence: `psychology.md` §2.4; `tier1` §3.8. Decision: a design draw (**FD-65**); a later plan.

**PC-12 · The Evergreen rule (G-B7).** After a screen's second view, explanatory sub-lines are
removed (the noun stands alone), the way Home already shortens. Evidence: `tier3` §2.6, §4.6.
Decision: **FD-66**, ruled at C7 when the shipped screens go.

**PC-13 · The insight sentence (G-B8).** "observation + affordance, hedged": the patterns engine's
line gains the affordance clause drawn from the member's own quiz value; the tie flip is fixed
(task filed). Evidence: `tier2` §7. Decision: copy P-21.

**PC-14 · "Your Tithe is due" (G-B9).** Reviewed in the copy audit's next pass against the "owed"
ban; the alternative is the prototype's own register ("Your Tithe moves"). Decision: founder copy.

---

## 7. What this does not settle, and what was not verified

- The researchers installed none of the apps; onboarding orders are secondhand and dated.
- No retention number exists for Headspace, Calm, Oura or Whoop; the only causal streak evidence is
  Duolingo's own small lifts and one 2025 field trial; the streak-vs-tally RCT (NCT07220044,
  n = 7,004) completed 2026-01-21 with results unposted; check it before FD-62.
- "Duolingo 12% → 55% from streaks" is folklore; do not carry it into any Tithe document.
- The pride question has no measurement yet. The literature's operational definition is
  anticipated separation distress ("would you mind losing this?"); PC-11 is the surface that would
  make it measurable.
- Tithe-side facts were read from source at `6d39ab9`; the notification default was verified at
  `SettingsView.swift:67`, the shield copy at `ShieldCopy.swift:36-40`, the gate order at
  `TitheApp.swift:486-530`.
