# Tithe — Launch Readiness Spec

**Date:** 2026-08-07 · **Status:** DESIGN APPROVED, awaiting founder spec review
**Origin:** founder called a halt to the fix→build→walk→find-more-bugs loop and asked to
realign on the North Star before writing more code.

> **Location note:** the brainstorming skill defaults specs to `docs/superpowers/specs/`.
> This lives in `.planning/` deliberately — `TITHE.md` is canonical that planning material
> lives here, and today's Dwolla incident was caused by a decision living somewhere the
> people acting on it never read. One place, not two.

---

## 0. Why this exists

Sixteen builds have been cut and four systematically walked. Each walk finds new defects,
including regressions introduced by the previous walk's fixes. That loop is not a discipline
problem — it is missing three things:

1. **No definition of correct behavior** to test against, so bugs are found by inspection.
2. **No automated gate**, so every verification serialises through one human on one device.
3. **A wrong mental model in the code** for one of the three currencies, so each fix reveals
   another place the model leaks.

This spec supplies all three. Its deliverable is **a list of conditions that are each true or
false**, and a rule: **the build ships when they are all true, and not before.**

---

## 1. The North Star (restated, corrected)

The thesis is **not** "breaking focus moves your money." It is:

> **Your attention has value. That value is currently extracted from you without your
> consent — by algorithms, platforms, and the impulses they manufacture. Tithe redirects
> that value to something you deliberately chose.**

Money is one currency of that value. Health is another. **Neither is the point; the
deliberate redirection is the point.**

Three consequences follow, and they are binding on everything below:

- **The three destinations are peers.** Future (savings), Cause (charity), and Wellbeing
  (fitness) are equal expressions of the same act. Someone who values their health above
  their money is making the same trade in a different currency.
- **Fitness is not an on-ramp.** It is not the risk-free option for people unwilling to
  stake cash. Treating it as third-class is why it is the least-finished subsystem.
- **"The consequence makes you richer" is not the differentiator.** The differentiator is
  *reclamation with a number attached*. Beeminder and StickK take your money as punishment.
  Tithe redirects your value to your own chosen end.

---

## 2. Definition of shippable

**Bar:** App Store public launch. Anyone can download it. App Review is a pass/fail gate.
A money bug becomes a refund request and a public review.

**Ship when:** every invariant in §3 is true.
**Do not ship when:** any is false — regardless of how few bugs remain.

The stopping rule is the point. Previous builds were cut when the last *known* bug was
fixed, which is a moving target, and that is why every walk found more.

**Scope inclusion rule** (replaces the earlier, faulty "is it visible to a stranger"):

> An item is in scope if it **causes harm**, **blocks the gate**, or **has already shipped a
> user-visible bug.** Everything else defers.

---

## 3. The five invariant families

Each becomes a numbered, falsifiable checklist at build time. Examples below are
representative, not exhaustive.

### Family 1 — Money correctness (liability)
- No consequence is recorded as settled without evidence the value actually moved.
- Every screen showing a money amount reads it from the recorded ledger entry, never from
  config.
- No obligation can be settled into a state nothing can reconcile (no "pending" without a
  pollable reference).
- Wellbeing records (which store goals, not dollars) are never summed as currency.
- A corrupt ledger reports itself; it never renders as "$0 owed."

### Family 2 — App Review gates (pass/fail with Apple)
- Account deletion removes all member data — verified, not assumed.
- Every data type collected is declared; nothing undeclared is collected. **Transactions-level
  Plaid access must be reflected before submission.**
- Calendar (EventKit) permission has a correct usage string and a graceful denial path.
- HealthKit permission likewise.
- No screen describes or offers a feature the build cannot deliver.

### Family 3 — Three-peer requirements (the thesis, made testable)
- **All three methods have a delivered-value surface.** A member can see what their chosen
  currency received. *(False today for fitness — see §4.)*
- **No method's copy frames the consequence as punishment.** *(False today: "Movement
  unlocks your apps.")*
- The three are reachable and coherent in onboarding without one privileged by structure.
- **Method order is fixed wherever all three appear: Future → Fitness → Philanthropy.**
  *(False today: `Screen6_Redirect` presents Wellbeing → Future → Cause, while Settings was
  corrected to the ruling in `de83869`. Two surfaces, two orders.)*
- Goal floors are enforced at the setup UI, not merely defined as constants:
  **steps ≥ 8,000 · active minutes ≥ 30 · logged workouts ≥ 1 · active calories ≥ 350**
  (calories set by founder 2026-08-07; code currently has 100).
- No live metric-noun defect. *(False today: `LedgerNarrative:416` shows "steps" to a
  workouts member.)*

### Family 4 — Platform integrity (the machinery holds)
- No session charges or locks without the protection it is paying for.
- No lockout the app cannot lift.
- Extensions read App Group keys through `AppGroup.Keys`, never hardcoded strings — a rename
  must not compile clean and break production silently.
- Session state cannot survive into a context that misreads it (stale keys → phantom
  completions).

### Family 5 — Feature honesty
- Every exposed feature works or is removed. Nothing half-present.
- Known instances: the **audit "Patterns" placebo** (`AuditHistoryView:201` — a hardcoded
  promise with no data path), the **parked-but-mounted community layer**, and the **savings
  path promised on the live site** while gated off in-app.

---

## 4. The fitness model correction

**Today fitness is a penalty system:** break a session → owe a debt → walk to get your phone
back. **It must become a peer redirection.** This is the largest single item in the spec and
roughly a third of Family 3 is unsatisfiable until it lands.

### 4.1 The gap is the consequence, and it behaves exactly like money
A money member who owes $10 sends $10 somewhere they committed. A fitness member with a
3,000-step gap sends those 3,000 steps somewhere they committed — **split across the
carry-forward window.** Not punishment for failing: the same redirection mechanic in a
different currency.

**The carried obligation is the GAP, spread over the window** (founder, 2026-08-07 —
clarifying, not reversing, the 2026-08-03 surcharge removal).

Goal 10,000, broke at 7,000 → gap 3,000 → **1,500/day for two days.** No surcharge. Nothing
is added on top of the member's normal goal; the gap *is* the entire consequence, exactly as
$10 owed is the entire consequence on a money path.

**The shipped code matches neither this nor the Aug 3 ruling.**
`FitnessDebt.elevatedDailyGoal` returns `originalGoal` — it carries the **whole 10,000**
forward each day — while `remainingDeficit` computes the gap correctly and is demoted to
"history/analytics only." The Aug 3 change removed the `+ deficit/days` surcharge term and
left `originalGoal` where the deficit should have been.

| | Daily carry target (goal 10,000, hit 7,000) |
|---|---|
| Shipped today | **10,000** — the whole goal repeated (harsher than intended) |
| **Correct** | **1,500** — the 3,000 gap split over `carryForwardDays` |

**Fix:** `elevatedDailyGoal` becomes `remainingDeficit / carryForwardDays`, and
`remainingDeficit` stops being analytics-only. Naming is misleading and should follow —
nothing is "elevated"; it is a carried gap. Every surface reading this value inherits the
correction (the dashboard line, the exit-decision preview, the shield subtitle).

### 4.2 Delivered value is measured against the full day, not the session
The delivered-value surface reads the member's **24-hour HealthKit total against their daily
goal**, not movement logged during Tithe sessions.

*Rationale:* if the goal is 10,000/day and a member gets 2,000 per session, an in-session-only
report makes their real life look like failure when they may have hit 10,000 by evening.

*Accepted tradeoff, recorded deliberately:* the fitness figure is therefore **"movement
against a goal Tithe holds you to,"** not "movement Tithe caused." Honest and encouraging over
strict attribution. This is a choice, not an accident.

### 4.3 Already-met goals discharge the obligation
If a member has already hit their daily goal before breaking a session, there is nothing to
discharge and their apps unlock. The setup floors (§3, Family 3) are what make this
meaningful — even the minimum goal is a real target. Revisit post-launch if feedback shows
active members gaming it.

### 4.4 Two voices, two surfaces
- **Decision surfaces** (the exit screen) keep unlock framing, because unlocking *is* the
  choice being made:
  > You've hit **6,400 of 10,000 steps.**
  > To leave your session:
  > 1. Hit 10,000 and your apps unlock.
  > 2. Roll the remaining 3,600 onto the next two days to unlock now.
- **Reflective surfaces** (dashboard, ledger) use redirection language — what the body
  received, never what the member achieved.

### 4.5 The unified reclaimed ledger
One lifetime figure across all three currencies — dollars to your future, dollars to causes,
movement to your body, plus hours of focus held — so a member sees one accounting of
reclaimed attention regardless of which currency they chose.

### 4.6 Voice law (governs all of the above)
**Acknowledge the act, never judge the person; let an accumulating record carry the weight
instead of words.** Partial progress is stated as delivered value, not as failure. This
preserves "the app notices, it never congratulates" while removing "your body is a paywall."

---

## 5. The audit → values → patterns → schedule loop

**Launch requirement.** Four organs of one animal already exist and were never connected:

| Piece | State |
|---|---|
| Platform diagnostic (audit) | Built — real questions targeting specific mechanisms |
| Values capture | Built — `Quiz/` flow producing `valuesFingerprint` |
| Slip-time question | Built — *"When does your attention slip most?"* |
| Recommended schedule | Built — `StartingSchedule` generator |

Each shipped as its own island. Assembling them **is** the fix for the Patterns placebo: the
data pipeline was never connected, so the promise could never be kept.

### 5.1 The hard constraint that shapes everything
**iOS does not permit reading real usage.** `StartingSchedule.swift:12` already records it:
*"Apple's Screen Time model makes real usage unreadable by app."* Family Controls lets us
shield apps and be told a threshold was crossed; per-app minutes, timestamps, and pickup
counts never reach our code. A `DeviceActivityReport` extension can *display* usage, but the
numbers stay sealed in its sandbox.

**This constraint aligns with the thesis.** A patterns summary built from surveillance would
contradict everything Tithe stands for. One built from what the member *told us* is honest,
on-brand, and buildable.

### 5.2 What ships
**Self-report now, observed-breaks later.**
- **Launch:** the mirror is the member's own answers, organised and stated back — platforms
  named, slip-times named, values named — and the schedule is generated from the slip-times
  they gave. Zero inference, zero surveillance.
- **Accruing:** Tithe's *own* legitimate signals (which sessions held, which broke, when
  breaks cluster) deepen the mirror over time, giving the 30-day retake something new to say.

### 5.3 Audit intent (settled)
A **diagnostic with a retake cadence** whose tangible output is: a summary of the member's own
reported patterns (which apps, what times), plus **an optional recommended schedule** pointed
at their stated values. The audit must also capture **personal values and goals**, which feed
that recommendation.

---

## 6. Savings — verified self-transfer, in launch scope

**Counsel cleared this to build on 2026-08-07** (full clearance; no immediate concerns on
money transmission, consumer protection including the session gate, or verification
asymmetry). Standing instruction: **personal information protection at the forefront.**

**Why it is in launch scope:** the critical path flipped. Legal was the blocker and is now ~a
few weeks out; this engine is a larger body of work than that. Engineering now sets the date.
This **supersedes the 2026-08-06 P4 ruling** ("build after 30 days of telemetry"); the
telemetry still runs and still feeds the kill criterion.

**Design of record:** [`PLAN-SELF-TRANSFER-ENGINE.md`](PLAN-SELF-TRANSFER-ENGINE.md), whose 18
review defects are closed. Not restated here.

**Two constraints this spec adds:**
- **Reversibility is a design requirement.** Counsel delivers disclosure language *after* the
  build and will review nuances in depth. Anything they might revise stays **server-supplied
  and versioned** — the attestation copy already is (plan §5.3); any new disclosure surface
  follows that pattern.
- **Submission remains gated** on the privacy policy, ToS, and App Store data declarations,
  which are external deliverables tracked on the checklist but not built by us.

---

## 7. Design coherence

Promoted from "don't touch what works" — at App Store scale a stranger's first impression **is**
the product. Bounded by a testable rule rather than "make it nice":

> **One design system per surface. No screen shows a state the member cannot perceive. No two
> surfaces for the same job disagree.**

Known violations: three coexisting token systems (`TitheColors` / `AppColor` /
`FocusHomePalette`); two unrelated paywalls a lapsed member can see back-to-back; six
empty-state patterns; the exit-decision screen's selection state (was 1.5:1 until 2026-08-07).

Founder is supplying a design starting-place; it shapes this section rather than arriving after.

---

## 8. The gate

**Purpose:** make "shippable" a fact rather than a judgment call, and make regressions visible
before the founder finds them.

- **Seam tests.** Integration tests at the boundaries where all seven P0s lived — the watch
  bridge, the deep-link router, the scene-phase reconcile, the earn-back resume. Tests exercise
  the **entry point**, not the unit. *Rationale: 577 unit tests caught none of the seven P0s,
  nor the regression introduced on 2026-08-07.*
- **Automated path-walking (XCUITest).** Drives the real app through each redirect path.
  Catches *broken* — dead controls, screens that never appear, states that never resolve.
- **Persona review (subagent).** An agent adopts a member persona, traces that path through
  code and copy, and reports friction. Catches *wrong meaning* — this is how "Movement unlocks
  your apps" was found, which no test would ever fail on.
- **One command.** Runs the full iOS suite, the backend suite, and a build; prints pass or fail.
- **Human checklist.** The invariants that cannot be automated — "no screen promises what the
  build can't deliver," "the privacy label matches what's collected" — as a short list of
  yes/no facts walked once per release candidate.

**Honest limit:** none of this judges whether the app *feels* good. Timing, weight, and whether
a transition lands remain human. The gate covers correctness, not taste.

---

## 9. Scope boundary

**In:** three currencies including savings · the fitness model correction · the
audit→values→patterns→schedule loop · the five invariant families · the gate · design
coherence (bounded per §7).

**In, reclassified from P2** — these met the harm/gate/already-shipped rule:
- **CI** — it is the gate; it was never P2.
- **Unit-label extraction** — has a **live** bug (`LedgerNarrative:416`), and extraction is the
  correct fix rather than patching a fourth call site. The switch exists six times and has
  shipped the same user-visible bug three times.
- **`SwiftDataMigrationService` tests** — **zero** test files reference it; untested migration
  is how v1.1 destroys v1.0 data. Deferred harm is still harm.
- **Extension App Group key strings** — hardcoded in extensions, including the double-M key
  whose own comment warns never to change it. A rename compiles clean and breaks production
  silently.
- **Design token consolidation** — only where it serves §7.

**Out, deliberately:**
- **Community** — deferred, not broken. Written down so it is not re-litigated mid-build.
- **Dollar-formatting duplication** (six copies) — real DRY debt, no live defect, no harm.
- **`SettingsView` god-file** (1,290 lines) — works; no user-visible consequence.
- **Remaining consequence-line renderings** — the two that mattered were unified in build 26.
- **Dead code** — `Screen5_Intent`, dead App Group keys, CopyBank's false DEFERRED banner.
  Dangerous to a maintainer, invisible to a member.

**Gated externally:** privacy policy, ToS, App Store data declarations.

---

## 10. Implementation isolation

Four largely independent workstreams → **worktree per lane**, using the native worktree tool.

| Lane | Touches | Depends on |
|---|---|---|
| **A — Savings engine** | `backend/functions/`, new collections, iOS consequence surfaces | Counsel clearance ✅; Plaid Transactions ✅ |
| **B — Fitness correction** | `SessionService`, `FitnessDebt`, HealthKit, dashboard/ledger | — |
| **C — Gate + CI** | `.github/workflows`, new test targets | — |
| **D — Audit loop + design coherence** | audit, quiz, schedule, design tokens | Founder's design starting-place |

**Conflict flags:** B and D both touch dashboard/ledger surfaces — sequence D's ledger work
after B's delivered-value surface lands. A and B both touch `ConsequenceRecord`/ledger
semantics — A extends, B changes fitness display; coordinate on the shared model.

**C first** — the gate should exist before the largest changes land, so A, B, and D are
verified by it rather than retrofitted into it.

---

## 11. Open items carried, not resolved here

- **Hosting deploy** (task #19) — the repo's privacy page contains SSN/Dwolla text the live
  page does not; deploying hosting would regress a counsel-reviewed document. Reconcile first.
- **`tithe-site` line 298** — *"KYC data goes to Dwolla on the savings path"* is now doubly
  wrong (no Dwolla; KYC stripped).
- **Ledger amount fidelity** — records what Tithe *asked for*, not what the member typed at
  Every.org. Structural to the hosted-donation model; documented, not fixed.
