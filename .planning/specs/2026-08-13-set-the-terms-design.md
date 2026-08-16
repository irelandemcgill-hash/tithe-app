# Set the terms — design

**Status:** design, founder-approved on the core interaction; awaiting review of the whole
**Supersedes:** Tasks 3–7 of `.planning/plans/2026-08-13-session-setup-terms.md`. Tasks 1 and 2 shipped and stand.

---

## What this screen is

The commitment moment. A member is about to put something at stake against a window of their own attention. Everything else in the product is downstream of what they decide here — the shield that stops them, the obligation if they quit early, the record Clarity later holds up against what they said mattered.

It is used briefly and rarely per session, and it is the highest-consequence surface in the app: the only one where a member is *choosing to be bound*.

---

## What was wrong with designing it from the comp alone

The comp shows the screen empty — every decision live, nothing known. Evaluated against usability heuristics it scores about **6/10**, and the gaps are structural rather than cosmetic:

| Finding | Severity |
|---|---|
| **Eight decisions on one screen** — method, amount, start, end, calendar-shielding, apps, recurring, days — with a 62pt figure pinned above competing for attention. Working memory holds roughly seven items; this sits at the ceiling. | 3 |
| **Three things asking to be tapped**: two pinned CTAs ("Begin the session", "Save for later") plus an inline "Use this window". Minimalist design wants one primary action. | 2 |
| **It optimises the rarest case.** The empty state is the *first* session. Every session after it, the member wants roughly what they had last time. The exception was designed; the rule was left to fall out of it. | 3 |

That last finding is what reshaped the design.

---

## The design

**One screen, two densities. Which one a member lands in is decided by what the app already knows.**

### Returning member — the common case

The screen opens as *their terms*: method, window, apps and days rendered as **settled text**, each line tappable to change. No form, no scroll through eight controls. The member recognises their commitment rather than re-deriving it.

### First-ever session

Nothing is known, so the screen opens **expanded** — and expanded is the comp, unchanged. The path step and the full terms step exist exactly as designed; they are simply the state a member reaches when there is nothing to remember, or when they choose to change something.

### Arriving from Clarity

A member's intention supplies the window and the days; those appear as settled terms. **An intention says what you want protected. It never says what you are willing to lose** — so the stake is not carried across from it.

---

## The stake is re-affirmed every time. Founder ruling.

**Every other decision may be remembered. The stake may not be silently carried forward.**

The stake sits as the one live control on the returning-member screen, its slider **already positioned at last session's value** — recognition, not recall; the member is never made to remember a number. But it arrives **unarmed**: a tap or a drag is required before the session can begin.

One deliberate gesture, impossible to perform by accident.

The primary action states what is outstanding rather than sitting dead and unexplained:

> **Set the stake to begin** → once touched → **Begin · $25 to Future**

Two things this buys. Visibility of system status does the work a disabled button cannot — the control says *why* it is not ready. And the figure rides on the commit control itself, so a session cannot start without the amount in front of the member's eyes.

**Why this exists at all:** every usability heuristic says reduce friction, and for the window, the apps and the days that is right. But this is the one screen where a member binds themselves to a consequence. A one-tap Begin over a tidy summary makes it easy to commit without quite looking — and worse, quietly re-commits someone to a stake they might have reconsidered if asked fresh. Usability is deliberately overruled here, once, on purpose.

---

## Where the rule is enforced

`TermsDraft` — the pure value the entire screen edits — already refuses to commit on four conditions: `windowInverted`, `windowTooShort`, `noAppsSelected`, `methodMissingDestination`. The blocker order is pinned by test, because it decides which message a disabled control shows.

**The stake affirmation becomes a fifth case in that same list**, not view state:

```swift
enum CommitBlocker: Equatable {
    case windowInverted
    case windowTooShort
    case noAppsSelected
    case methodMissingDestination
    case stakeNotAffirmed
}
```

with a corresponding field the caller sets:

```swift
/// Whether the member has touched the stake control THIS session.
/// Every other decision may be remembered; the stake may not be silently
/// carried forward (founder ruling). Pre-positioning the slider at the
/// remembered value is recognition — arming it is consent, and consent does
/// not survive from last time.
var stakeAffirmed: Bool
```

Putting it here rather than in a view means: the refusal is a property of the value, it gets a mutation-verified pin like every other blocker, and **no view can route around it**. A future screen that forgets to check gets refused by the draft.

**Blocker precedence** must be decided explicitly and pinned. Recommended position: **last**. A member should be told their window is inverted or nothing is shielded *before* being told to touch the stake — those are configuration errors; the stake is the final act.

**Wellbeing path:** the fitness goal is the stake. The same rule applies — the goal control arrives pre-positioned and unarmed. `stakeAffirmed` covers both; the money paths and the fitness path differ in what the control *is*, not in whether consent carries forward.

---

## What the two CTAs become

The comp's pinned pair — "Begin the session" and "Save for later" — compete. Under this design:

- **Begin** is the single primary action, and it carries the stake.
- **Save for later** is the secondary path, and it is the existing preset feature renamed to **Saved terms** (ruling F7). It is demoted visually, not removed.

A saved set of terms is the same object as "your last terms". The returning-member summary *is* a saved terms record being offered back. That is why this design needs no new persistence concept — F7's rename already named it.

---

## What still holds from the existing plan

**Tasks 1 and 2 shipped and are unchanged.** `TermsDraft` (the value, four blockers, weekday convention, fixture) and `TermsAmountCurve` (the F2 exponential slider, bounded by `TitheAmountPolicy`, cap-agnostic and verified at both $100 and $200) both stand. `TermsPathCard.destination` — which never invents a destination — stands.

**Tasks 3–7 are superseded** and re-slice as below.

---

## Decomposition

**Slice 1 — the draft learns about consent.** `stakeAffirmed` + the fifth blocker + precedence pinned. Pure, no UI, mutation-verified. Everything else depends on it.

**Slice 2 — the settled-terms summary.** The returning-member density: settled text, tappable lines, the armed/unarmed stake control, and the CTA that states what is outstanding.

**Slice 3 — the expanded state.** The path step and the full terms step from the comp, reached on first run or by tapping any settled line.

**Slice 4 — recurrence and Saved terms.** Day chips through the existing `ScheduleService` (ruling F8, secondary path — the schedule editor stays primary), and the preset→Saved terms rename (ruling F7).

**Slice 5 — wire and retire.** Present from Home, retire `SessionSetupView`, gate.

---

## Open, and deliberately not decided here

**What the returning-member summary shows when the remembered terms are no longer valid** — the linked account was unlinked, the charity cleared, the shielded apps revoked. The settled text would be describing a commitment that can no longer be committed. §2.3 says absence over invention, so the affected line must show its absence rather than a stale value, and `methodMissingDestination` already refuses the commit. But what the member *reads* in that moment is copy that does not exist yet.

---

## Self-review

**Placeholders:** none. The one genuinely open item is named above as open, with the constraint it must satisfy, rather than left as a TBD inside a slice.

**Internal consistency:** the blocker addition matches `TermsDraft`'s existing shape and its pinned-precedence discipline. The Saved terms claim matches ruling F7. The first-run expanded state is the comp, so nothing in the comp is discarded.

**Scope:** five slices, each independently testable. Slice 1 is pure and small; it is the keystone and it is first.

**Ambiguity check:** "re-affirmed" resolved explicitly to *pre-positioned but unarmed, requiring one deliberate gesture* — not "blank every time" (which would burden recall) and not "shown and confirmed by the Begin tap alone" (which would not be an act).
