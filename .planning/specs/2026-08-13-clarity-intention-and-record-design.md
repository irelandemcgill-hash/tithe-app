# Clarity, Slice 1 — Intention and the Kept Record

**Status:** design, awaiting founder review
**Founder rulings this encodes:** Clarity is the self-knowledge and behaviour-design layer, not a mirror (2026-08-13) · goal representation = **free text plus a structured commitment underneath** (option B) · sequencing = **keystone and plumbing first** (option A) · three brand-review revisions folded in

---

## Goal

Give a member one sentence about the life they want their attention to build, a structured commitment underneath it that a later Review stage can compare against, and start recording — from this slice forward — whether the windows they committed to actually happened.

## Why this slice, and why now

Clarity today is a hallway: two of its three cards are doors to other screens, and the third promises that "patterns surface after a week of sessions" with nothing behind it. Meanwhile the app computes reclaimed time, session outcomes, a time-of-day pattern, weekly recap sentences and a full redirect history, and renders almost none of it.

The founder's framing replaces the tab's purpose entirely: **Clarity decides the life, Schedule gives it structure, Home shows it happening.** The loop is Diagnose → Define → Design → Act → Review, and it repeats.

This slice builds **Define** and the data **Review** will need, for one reason that forces the order:

> **Nothing currently records whether a scheduled window was kept.** `FocusSchedule` stores when a window *should* happen; `SessionStore` records what *did*. Nothing joins them. Whenever that plumbing ships it begins accumulating from zero — so if it ships last, Review launches showing a member nothing about themselves, which is the exact failure the current tab already has.

Ship the record early and quietly, and by the time Review lands a member opens it to real history.

## Scope

**In:** the `Intention` value and its store; a minimal capture surface in Clarity; the `ScheduledOccurrence` record, its evaluation rule, and the reconcile that settles it; deletion coverage for both on the live account-deletion path.

**Out, deliberately:** the Review UI · the intention → Terms translation handoff · the audit expansion (triggers, contexts, what-gets-lost) · multiple simultaneous intentions · any change to the consequence engine.

**Explicitly not a consequence.** Nothing in this slice charges, carries, notifies, or nudges. A window that was not started produces a record entry and nothing else. The consequence engine is founder-gated and untouched.

---

## The boundary: Intention holds *when*, Terms holds *how*

An intention says: *"I want my evenings back so I can be present with my family"* — evenings, 6–8 PM, weekdays.

It does **not** hold the shielded apps or the stake. Those belong to Terms, and a member changing which apps they shield, or moving from $25 to $40, has not changed their intention. Keeping them separate means Review compares a member's commitment against their record rather than against implementation details they tuned along the way.

---

## Unit 1 — `Intention`

```swift
struct Intention: Codable, Equatable {
    /// The member's own sentence. Primary wherever an intention appears;
    /// never paraphrased, never truncated in a comparison. The structured
    /// fields below exist so Review has something to measure — they do not
    /// replace this.
    var statement: String
    var territory: Territory
    /// The commitment Review compares against: a time-of-day window and the
    /// weekdays it applies to.
    var windowStart: Date
    var windowEnd: Date
    /// Calendar/`DateComponents.weekday` convention, 1 = Sunday … 7 = Saturday,
    /// matching `StartingSchedule`, `HomeView`, `ScheduleEditorView` and
    /// `TermsDraft.repeatDays`. A 0 is not a weekday `Calendar` can produce.
    var days: Set<Int>
    var createdAt: Date
    /// Retired intentions are kept. Seeing what you wanted three months ago is
    /// part of the self-knowledge; deleting it would make the tab amnesiac.
    var retiredAt: Date?
}

enum Territory: String, Codable, CaseIterable {
    case presence, deepWork, fitness, relationships
    case followThrough, wealth, creativity, rest
}
```

**Not to be confused with `FocusSession.sessionIntent`, which already exists.** `FocusSession` carries an optional member-typed `sessionIntent` — "What is this time for?" — captured per session, and its own doc comment says it is *"deliberately never defaults to a prior value, so typing one stays an intentional beat rather than a rote autofill"* and that it feeds "Clarity/Goals session attribution."

These are two different things and must not be merged:

| | `sessionIntent` | `Intention.statement` |
|---|---|---|
| Scope | one session | standing, until retired |
| Lifetime | fresh every time, never carried forward | persists across sessions |
| Purpose | what *this* hour is for | what my attention is *for* |

This slice **does not couple them.** A future Review stage may well want to show session intents underneath a standing intention, and that is a good idea — but auto-filling `sessionIntent` from `Intention.statement` would destroy the property its own comment protects. Recorded here so nobody wires them together by accident.

**One active intention at a time.** Retired ones persist as history. Multiple simultaneous intentions dilute the reckoning — "you said four things, here are four comparisons" is a dashboard, and the force of the format comes from one sentence held against one record. Adding more later is additive; starting with many and narrowing is not.

**Validation** (pure, refuses before any store is touched):

| Rule | Why |
|---|---|
| `statement` non-empty after trimming | An intention with no sentence is not member-authored |
| `days` non-empty | A commitment to no days is not a commitment |
| `windowEnd > windowStart` | Same refusal `TermsDraft` already makes |
| every day in `1...7` | Out-of-band days produce comparisons that can never match |

**Territory copy is act-level, never identity-level** (brand review, §2.2 *acknowledge the act, never judge the person*):

| Territory | Member-facing line |
|---|---|
| Presence | Be more available to the people around me. |
| Deep work | Create hours where I can think without interruption. |
| Fitness | Make movement part of the day rather than something squeezed around the feed. |
| Relationships | Keep dinners, mornings, weekends, or evenings present. |
| **Follow-through** | **Do the things I said I would do.** |
| Wealth | Spend less impulsively and direct more toward my future. |
| Creativity | Keep enough quiet to make something. |
| Rest | Stop carrying the feed into bed. |

> **Revision 1 of 3, from the brand review.** This list originally carried a *Discipline* territory reading "Become someone who does what they said they would do." §3 bans language built around discipline scores, and §2.2 bans judging the person — "become someone who…" is Tithe proposing an identity. **Follow-through** is the same territory at act level. A member may describe themselves however they like in `statement`; the product describes acts.

**Storage.** `IntentionStore` — App Group JSON, injectable defaults, following `AuditResultStore` exactly: `load()` returns nil for both absent **and** corrupt data, because a half-decoded intention rendered as a member's own words is worse than none.

**Territory raw values are persistence keys.** Freeze them in a test, the way the audit's platform and commitment strings are frozen. Renaming a case silently orphans a member's intention.

---

## Unit 2 — `ScheduledOccurrence`

One record per scheduled window per date.

```swift
struct ScheduledOccurrence: Codable, Equatable {
    var scheduleID: UUID
    /// The calendar day this occurrence belongs to.
    var date: Date
    var plannedStart: Date
    var plannedEnd: Date
    var outcome: Outcome
    var evaluatedAt: Date?
}

enum Outcome: String, Codable {
    case pending
    case kept
    case endedEarly
    case notStarted
}
```

> **Revision 2 of 3, from the brand review.** This enum's fourth case was `missed`. §3 bans language built around **failure**, and §2.2's own example is exactly this shape — *"7,000 of 10,000 steps delivered"*, never *"you only completed 7,000."* "Missed" names a shortfall; `notStarted` names what happened. The rename applies to internal names too, because internal names leak into strings.

### The evaluation rule

Pure. Given an occurrence, the sessions of that day, and the current time:

1. `now < plannedEnd` → **`.pending`**. A window is not judgeable until it has passed.
2. No session overlapping `plannedStart...plannedEnd` → **`.notStarted`**.
3. Any overlapping session that **completed or was interrupted** → **`.kept`**.
4. Otherwise (overlapped, but every overlapping session was ended early by the member) → **`.endedEarly`**.

**`SessionOutcome` has three cases, not two** — `completed`, `earlyExit`, and **`interrupted`** ("system interruption (crash, call, restart)"). Found during planning; the rule above originally ignored it and would have folded `interrupted` into `.endedEarly`.

That would have been a §2.2 violation of the plainest kind: recording a member as having ended their window early **because the app crashed or a phone call arrived**. They did the thing; the system failed. `interrupted` therefore resolves to `.kept`, and this is consistent with the threshold-free rule elsewhere — a member who showed up gets credit for showing up.

Nothing is lost by summarising it this way: the underlying `FocusSession` still carries the true outcome, so if Review later wants to distinguish an interrupted window it can. The occurrence is the summary; the session is the detail.

**Deliberately threshold-free.** No "counts as kept if ≥70% overlap." Any threshold is a number we would invent, sitting inside the one feature whose entire purpose is telling a member the truth about themselves (§2.3, *no number appears unless Tithe can truthfully compute it*). These three outcomes are directly observable.

**Verified against the real record:** `FocusSession` (`Tithe/Models/FocusSession.swift`) stores `startedAt`, `endedAt`, `durationSeconds`, `outcome: SessionOutcome`, and `source: String?` (adHoc / preset / scheduled / calendar). Completion-versus-early-exit is therefore already recorded and needs no new capture — the rule above reads a field that exists.

**An ad-hoc session covering the window counts as kept.** `source` is *not* part of the rule. The member committed to protecting that time, not to pressing a particular button; someone who opens the app and starts a session over their committed window has kept it. Overlap and outcome decide, and nothing else.

### The invariant that matters most

**A settled occurrence is never recomputed.** Once `outcome != .pending` and `evaluatedAt != nil`, the store refuses to overwrite it.

This is not a nicety. This codebase has already shipped a bug where the foreground reconcile destroyed live state (P0-3, `reconcile()` wiping the fitness earn-back phase on every foreground). A record of what a member did must never acquire the ability to rewrite their history. Mutation-test this harder than anything else in the slice.

### Materialisation

Backward, on foreground, not forward at schedule-creation time. Forward materialisation drifts the moment a schedule changes and leaves orphans when one is deleted.

**Corrected during self-review — the original rule was unimplementable.** This spec first said "never enumerate before a schedule's creation date." **`SchemaV4.FocusSchedule` has no creation date** (`id`, `dayOfWeek`, `startTime`, `endTime`, `appSelectionData`, `redirectMethod`, `redirectAmount`, `isEnabled`, `userProfile` — verified). Adding one means a SwiftData migration to SchemaV5, which is far more than this slice should carry.

**The rule instead: the record begins the day the plumbing ships, and never looks back.** On first run the watermark is set to today and no history is fabricated. This is also the fairer rule — judging windows from before the feature existed would hold a member to a commitment the app was not yet keeping track of.

- A watermark stores the last date evaluated through. On first run it is **today**; there is no backfill.
- **One `FocusSchedule` is one weekday** (`dayOfWeek: Int`, singular). Enumeration walks dates from the watermark through yesterday and builds an occurrence only on dates whose weekday matches that schedule's `dayOfWeek`.
- **A schedule with `isEnabled == false` produces no occurrences.** A member who switched a schedule off has not committed to that window.
- Deleting a schedule stops new occurrences; already-settled ones remain, because they are history.
- Editing a schedule's time does not disturb settled occurrences.

### Daylight saving

Planned times are times-of-day resolved in the member's current calendar, so twice a year a window is ambiguous or does not exist.

- **Spring forward** (the time does not exist): **produce no occurrence for that date.** §2.3 — absence over invention. A window that could not have happened is not a window a member failed to keep.
- **Fall back** (the time occurs twice): take the first occurrence. Documented at the site with its reasoning.

---

## The capture surface

One card in Clarity, sitting alongside the existing cards — this slice does not restructure the tab.

- Heading: **What do you want your attention to build?**
- The statement field first and largest — it is the member's sentence, not a form label.
- Territory selection, in `Territory.allCases` order (declaration order is the single source, the same rule `TitheMethod` follows after this repo shipped three different method orders on three consecutive screens).
- Window and days.
- When an active intention exists, the card shows it — statement primary — with an affordance to revise or retire.

> **Revision 3 of 3, from the brand review.** Any affordance to change a plan is **present unconditionally**, never surfaced only when a member's record looks short. A button that appears only when someone is falling behind *is* the judgment — the app says "you are not meeting your goal" without using the words. Always present, it is an invitation. This rule is written here because Review inherits it.

---

## Voice and vocabulary constraints

Binding on every string this slice produces.

- **No failure vocabulary.** Not `missed`, not "failed", not "only", not "streak". §3 avoid-list.
- **"Reclaimed" is the record term** (§3 vocabulary table). Do not introduce "protected" as a synonym for completed time; member-facing territory copy may use ordinary English, but the record says reclaimed.
- **No number that cannot be truthfully computed** (§2.3). This slice renders almost none — that is intentional; Review is where numbers appear, and it must not inherit a habit of estimating.
- **Never paraphrase the member's statement.** It appears verbatim or not at all.
- **The record is observational.** It describes what happened to a window, never what a member is.

---

## What Review will need later

Recorded here so this slice does not foreclose it:

- The join this slice creates: *for the days an intention covers, what happened to those windows.*
- The comparison sentence the founder wants — **"You scheduled five evening windows. You kept two."** — becomes computable once occurrences exist. Today's fallback ("2 of your last 7 sessions were in the evening") conflates two opposite stories: a member who kept both evening commitments and ran five bonus sessions, and a member who skipped five evenings they promised. Review must never ship the ambiguous version.
- Reclaimed time is already computed, per month and lifetime, with one canonical definition.

---

## Testing strategy

Every pin mutation-verified, the mutant named before it is applied.

| Area | Pins |
|---|---|
| Intention validation | each of the four refusals, each independently |
| Territory freeze | raw values pinned; renaming a case fails a named test |
| Store | save/load round-trip; absent → nil; **corrupt → nil, not an empty intention**, with the decode arm mutated separately from the guard arm |
| Outcome rule | all four outcomes, each mutated independently |
| **Idempotence** | a settled occurrence survives re-evaluation; mutant removes the guard |
| Materialisation | watermark advances; no enumeration before schedule creation; deleted schedule leaves settled history intact |
| DST | spring-forward date yields no occurrence; fall-back yields one |
| Deletion | intention and occurrences purged by `OnboardingState.reset()` — **the live account-deletion path**, not `OnboardingStore.clear()`, which has zero production callers |

**Two hazards this repo has hit today, both binding here:**

1. **Time-zone-dependent fixtures.** Any date fixture asserting a weekday, day boundary, or calendar component pins its zone explicitly. A test that passes only where it was written is not a pin.
2. **The silent green.** A test file absent from the target's Sources build phase compiles nothing and runs nothing while every command reports success. Confirm new test names appear in the run log before trusting a pass.

---

## Deferred, with reasons

| Deferred | Why |
|---|---|
| Review UI | Needs history this slice starts collecting |
| Intention → Terms translation | Needs the intention shape settled first — this slice settles it |
| Audit expansion (triggers, contexts, losses) | Largest content project of the five, and **gated on compliance**: it collects emotional-state data (anxiety, loneliness, avoidance) that is behavioural-health-adjacent, and Delete Account currently leaves member data standing (task #42). Settle deletion and the privacy disclosure first |
| Multiple simultaneous intentions | Additive later; narrowing later is not |

---

## Self-review

**Four corrections were made during this review, all from checking the spec's assertions against the actual models rather than trusting them:**

1. **"Never enumerate before a schedule's creation date" was unimplementable.** `FocusSchedule` has no creation date. Replaced with: the record starts today and never backfills — simpler, needs no schema migration, and fairer to the member.
2. **`FocusSchedule.dayOfWeek` is a single `Int`, not a set.** One schedule is one weekday; enumeration must filter on it. The original wording implied a schedule spanned several days.
3. **`isEnabled` was unaddressed.** A switched-off schedule now explicitly produces no occurrences.
4. **`FocusSession.sessionIntent` already exists** and is described in its own comment as feeding "Clarity/Goals session attribution." Without naming it, this slice would have introduced a second, overlapping member-authored intent. The two are now explicitly distinguished and explicitly not coupled.

The evaluation rule survived contact: `FocusSession.outcome` already records completion versus early exit, so the rule reads a field that exists.

**Placeholders:** none. Every type, rule and refusal is specified.

**Internal consistency:** the weekday convention matches `TermsDraft` and the four existing surfaces. The store shape matches `AuditResultStore` including the corrupt-decode behaviour. The deletion path matches what Task 4 of the audit lane established. Territory ordering follows the `TitheMethod.allCases` precedent.

**Scope:** two units plus one card — one implementation plan. The four deferrals keep it there.

**Ambiguity:** two readings existed and are now pinned explicitly. *"Kept"* means an overlapping session ran to completion, not a percentage of the window. *"One active intention"* means one un-retired at a time, not one ever.

**Known cost of a choice:** threshold-free outcomes mean a member who ran a five-minute session inside a two-hour window records `.kept`. That is honest but coarse. Preferred anyway, because the alternative is a fabricated threshold in the feature least able to afford one — and Review can show duration alongside the outcome without inventing a rule.
