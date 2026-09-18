# Tithe — Design Law

**Status:** Canonical working draft  
**Last updated:** September 18, 2026  
**Scope:** Every Tithe product surface and member-facing experience.

This document governs Tithe’s foundational design principles, language, state behavior, trust standards, and interaction philosophy. Screen specifications, component documentation, and implementation tokens may extend these rules, but they may not contradict them.

> **Every choice should make attention feel more valuable, not more demanded.**

---

## 1. Vocabulary

Language is part of the product system. These terms are canonical across product, design, copy, and engineering.

### Member

The person using Tithe is the **Member**, never the user in member-facing language.

### Tithe

The **Tithe** is the value a Member chooses to attach to their attention.

It is never the duration of time being reclaimed.

**You set the Tithe. You reclaim the time.**

Use **Set your Tithe** only when the Member is choosing its value.

Use **Your Tithe** when referring to that chosen value or reviewing its terms.

**Take your Tithe** and **Claim your Tithe** are reserved for brand language. They are not core UX actions.

### Reclaimed

Time returned to the Member is **Reclaimed**.

Never use **held** to describe reclaimed attention or time.

### Carried

An open Fitness obligation is **Carried**.

### Settled

A fulfilled obligation is **Settled**.

Settled states visually recede. They are acknowledged, not celebrated.

### Future / Fitness / Philanthropy

These are Tithe’s three current expressions of where value can be redirected.

They are equal choices and always appear in this order when presented together:

**Future → Fitness → Philanthropy**

The canonical umbrella term for these three categories remains intentionally unresolved.

Do not force a generic productivity term such as **focus, goal, intention, priority,** or **path** until the brand has a term worth owning.

Do not rename them **Giving**, **your body**, **a greater purpose**, or other interpretive substitutes.

### Apps made inaccessible

The canonical member-facing term for apps made inaccessible remains under review.

Favor plain-language constructions when a branded noun is unnecessary.

### Retired language: “window”

**Window is retired from all member-facing language.**

Do not replace it with another universal noun such as *session*, *block*, *period*, *commitment*, or *terms*. Rewrite the sentence around what is actually happening.

Use language according to meaning:

- Choosing duration → **time / time to reclaim**
- Showing a schedule → the **time range itself**
- Beginning → **start reclaiming**
- Active state → **reclaiming**
- Remaining duration → **N left to reclaim**
- Leaving early → **end early / end now**
- Completion → **reclaimed**
- Navigation and records → **Schedule / Upcoming / History**

**Session** may be used only when grammar genuinely requires a noun and no clearer construction exists.

The Member acts. A “window” never starts, ends, closes, or makes a decision on their behalf.

Favor language built around:

**attention, time, reclaim, reclaimed, reclaiming, redirect, choose, decide**

If language sounds like calendar software, compliance software, or rule enforcement, rewrite it.

### Language to avoid

Do not use language that frames the Member morally or turns attention into a game.

Avoid:

**failure, winning, losing, punishment, fines, streaks, discipline, guilt, owed**

---

## 2. Verbal Expression

Tithe’s language follows the canonical **Tithe Verbal Identity**.

Product copy must preserve Member agency, communicate consequence truthfully, and become more literal as the stakes of an interaction increase.

Brand expression may never compromise comprehension, consent, or trust.

At the product layer:

- recognition comes before persuasion
- observation comes before instruction
- Tithe is positioned as a standard, not a solution
- identity is implied, never declared
- clarity rises with consequence

---

## 3. Truth & Data

**The interface must never imply more certainty than the system has.**

Tithe only presents information it can truthfully know, calculate, or verify.

### Show what is known

Do not invent values, averages, standards, conclusions, progress, or completeness to make an interface feel populated.

**Absence is better than false completeness.**

If no meaningful value exists, remove the module rather than filling it with `0`, `—`, fabricated context, or placeholder insight.

### Distinguish absence from uncertainty

**Empty** and **unreadable** are different states.

- **Empty** means the system knows there is nothing to show.
- **Unreadable** means the system cannot currently determine what is there.

Never present an unavailable, delayed, disconnected, or unreadable source as though its value were zero.

### Name the level of certainty

Do not imply verification before verification has occurred.

Information that is Member-provided, inferred, pending, attested, or independently verified must remain distinguishable when that distinction affects meaning.

### Never manufacture a benchmark

Tithe does not invent:

- “healthy” screen-time targets
- expected savings
- normative productivity scores
- average Member behavior
- ideal completion percentages
- conclusions unsupported by the Member’s own data

If Tithe does not have enough information to support a claim, it does not make the claim.

### Zero is a value, not a placeholder

Show `0` only when zero is both **known and meaningful**.

Do not use zero to represent:

- unavailable data
- a destination that cannot accept value
- an unconfigured feature
- an unread permission
- a period with insufficient history

### Precision must match reality

Do not present unnecessary precision that implies certainty the system does not have.

Round, qualify, or omit where appropriate.

### Observation and interpretation are not interchangeable

Show evidence before elevating it into an insight.

A polished interface must never make weak evidence look more authoritative than it is.

---

## 4. Composition

**The interface should feel composed, not assembled.**

Tithe uses hierarchy, proportion, rhythm, and restraint before decoration.

Every element must earn its presence.

### Hierarchy before chrome

Create hierarchy in this order:

**Typography → spacing → composition → surface → iconography**

Do not introduce a card, border, icon, label, or supporting sentence simply because the hierarchy is unclear.

Fix the hierarchy first.

### One idea should dominate

Every screen or major region should have a clear primary idea.

The Member should immediately understand:

- what is happening
- what matters most
- what they can do

Secondary information supports the primary state. It does not compete with it.

### Structure before explanation

Do not use copy to compensate for weak composition.

Before adding another line of text, ask whether the same meaning can be made clear through:

- order
- proximity
- scale
- grouping
- state
- visual emphasis

Functional copy exists to communicate **state, action, consequence, or necessary context**.

### Reduce before adding

When a screen feels unclear, first ask what can disappear.

Tithe should not fill available space simply because space exists.

Empty modules disappear.

Unavailable information does not leave behind dead containers.

**The interface contracts when there is less truth to communicate.**

### Containers represent meaning

A card is not a styling device.

Use a boundary only when the content inside it forms a genuine conceptual unit or requires separation for interaction.

Do not card every module.

Do not create nested cards to manufacture hierarchy.

Prefer spacing and typography whenever grouping alone can communicate the relationship.

### Give visual weight to what accumulates value, not what grades behavior

Hero-worthy measures may include:

- total time reclaimed
- value redirected
- cumulative movement
- other meaningful long-term totals

Do not elevate:

- daily percentages
- completion scores
- missed amounts
- zero-value days
- metrics whose primary effect is to grade the Member

### Negative space is functional

Whitespace is part of the hierarchy.

Do not fill silence.

Dense information should feel intentionally dense; reflective or high-value states should have room to land.

### Repetition creates rhythm

Recurring elements should appear in predictable locations and relationships.

Do not introduce visual novelty merely to make a screen feel designed.

Tithe’s distinctiveness should come from proportion, typography, imagery, language, and behavior — not a constantly changing component vocabulary.

### Micro labels must add information

Use an eyebrow only when it meaningfully establishes category, status, provenance, or context that is not already obvious.

Never add an eyebrow solely to create visual hierarchy.

### Icons accelerate recognition

Icons do not replace language when meaning would become ambiguous.

No decorative icons.

Never rely on an icon alone for a consequential action unless its meaning is universally clear.

---

## 5. Home

**Home is a current-state surface, not a dashboard.**

It should answer three questions in order:

**What is happening now?**  
**What has accumulated?**  
**What is relevant next?**

### State before statistics

If something requires the Member’s attention, that state outranks cumulative metrics, insights, and upcoming information.

Home should never make the Member search through analytics to understand what is happening now.

### Proof before performance

Home may show evidence of accumulated value.

It should not turn today into a scorecard.

Avoid metrics whose primary effect is to grade the Member’s daily performance.

### Relevance determines presence

Home is not a fixed collection of modules.

Surfaces appear when they have something meaningful to communicate and disappear when they do not.

### Context, not clutter

Historical insight and upcoming information may support the current state, but they remain subordinate to it.

Home should feel edited.

It is not the place to expose every capability of the product.

### Reclaimed time

**Reclaimed time is Tithe’s primary cumulative proof of value.**

Exact presentation, comparison logic, and placement belong to the Home screen specification.

---

## 6. Navigation

**Navigation reflects the Member’s mental model, not Tithe’s feature inventory.**

Primary navigation should represent enduring product domains rather than temporary features, campaigns, or implementation details.

The Member should always understand:

- where they are
- what kind of information lives there
- how to return to the primary state of the product

New features should fit into the existing architecture before a new top-level destination is created.

---

## 7. Interaction Behavior

### Once a decision is active, the interface settles

Active reclaiming should feel quieter than setup or interruption.

Do not keep asking for action when the Member has already made the decision.

### Acknowledge the act. Never judge the person.

Describe what occurred.

Do not infer character from behavior.

### Completion is a state, not a victory

No confetti.

No exaggerated success language.

No badges for obedience.

### Carrying is a state, not defeat

Do not visually or verbally punish unresolved behavior.

### Consequence should retain weight

Do not soften every outcome with reassurance.

State what happened clearly and let reality carry the gravity.

### Feedback confirms; it does not perform emotion

A mark may land.

Type may settle.

A haptic may confirm.

The state may visibly change.

Nothing cheers. Nothing scolds. Nothing withholds.

---

## 8. Permissions & Trust

**Ask only when the value of the permission is clear.**

Before requesting access, explain:

- what Tithe needs
- why it needs it
- what the permission enables
- what Tithe does not do, when that distinction matters

Permission copy should describe function, not manufacture urgency.

Never imply that access is required for parts of the product that can function without it.

If permission is denied, explain the resulting limitation without pressure or judgment.

### Transparency should be available before it is requested

The Member should never have to wonder what Tithe knows, stores, or can access.

The product should make it possible to understand:

- what is connected
- what Tithe can read
- what Tithe cannot read
- what is stored
- what is discarded
- current permission state
- how to disconnect or change access

---

## 9. Universal States

**Every component and screen must be designed beyond its ideal state.**

At minimum, consider:

- default
- loading
- empty
- unavailable / unreadable
- permission denied
- error
- offline or delayed, where applicable
- active
- completed
- disabled

Domain-specific states must be documented separately.

Do not collapse technically different states into one visual treatment merely because they look similar.

For example, these are distinct:

- there is no history
- history cannot currently be read
- permission was removed
- sync is delayed

---

## 10. Community

**Community should create belonging without creating rank.**

Community may create:

- recognition
- shared context
- collective participation
- evidence that others are choosing similarly

Community should not create:

- leaderboards
- public performance scores
- follower counts as status
- competitive streaks
- visible ranking of Member behavior

Status comes from identity and belonging, not from ranking behavior inside the product.

---

## 11. Accessibility

**Accessibility is part of the design, not an alternate version of it.**

Every core experience must remain understandable and operable with:

- Dynamic Type
- VoiceOver
- Reduce Motion
- increased contrast needs
- color vision differences
- one-handed interaction

Meaning must never depend on:

- color alone
- motion alone
- spatial position alone
- an unlabeled icon

The system may adapt composition to preserve comprehension.

Brand fidelity does not justify inaccessible behavior.

### The hierarchy must survive accessibility settings

If a display number shrinks into irrelevance, a CTA disappears below the fold, a label clips, or the reading order breaks at larger text sizes, the implementation has failed even if the reference frame looks correct.

---

## 12. Imagery

**Photography depicts the life attention returns to, not the act of being productive.**

Avoid generic productivity and digital-wellness clichés:

- laptop-at-café imagery
- staged concentration
- timers
- phone-lock imagery
- generic “digital detox” visuals
- visual shorthand for discipline or self-optimization

Photography should show the world that becomes possible when attention is somewhere else.

The visual world should feel lived, aspirational, culturally aware, and specific.

---

## 13. Visual Principles

### Typography carries hierarchy before decoration

Type scale, weight, rhythm, and spacing should do more work than containers or ornament.

### Accent typography is functional

Tracked-cap micro labels exist to communicate useful metadata, category, status, or provenance.

They are not decorative identity filler.

### Color communicates brand and state, never morality

Do not automatically map:

- red → bad
- green → good

A decrease is not automatically failure.

Completion is not automatically success.

Color may reinforce state, but meaning must remain available without color.

### Represent value in its native unit

Do not flatten fundamentally different forms of value into a universal score.

Money should remain money.

Steps should remain steps.

Minutes should remain minutes.

Workouts should remain workouts.

### Visual modes may differ when the state meaningfully differs

Setup, active reclaiming, reflection, and utility surfaces may use different visual intensity when that distinction helps the Member understand the mode they are in.

Visual distinction should reinforce behavior, not become decoration.

---

## 14. Implementation Boundary

This document defines **why Tithe behaves and looks the way it does**.

It does not define every current screen, component, or implementation value.

Those belong to:

- **Screen specifications** — exact state logic, copy, hierarchy, module presence, and flow behavior
- **Component specifications** — buttons, cards, selectors, controls, variants, and states
- **Tokens** — type values, color values, spacing, radii, opacity, sizing, and other implementation constants
- **Verbal Identity** — full brand voice, messaging principles, verbal assets, and language system

When these documents conflict, **Design Law governs the principle** and the most recent canonical implementation specification governs the execution, unless the implementation would violate this law.
