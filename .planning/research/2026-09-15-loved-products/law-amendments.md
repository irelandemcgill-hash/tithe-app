# Four laws re-examined (2026-09-15)

Founder, 2026-09-15: "Regarding the laws that cost, we should re examine these laws because they
no longer serve a benefit here." Registered as FD-67. This document is the re-examination: for
each law, the text as it binds today, what it was protecting, what the evidence says, and the
proposed amended text. Nothing here is applied. `design-law.md`, `CLAUDE.md` and the permissions
copy change only when the founder ratifies the exact wording, dated, in the register.

The evidence citations are in `gap-analysis.md` and the four reports beside it.

---

## 1. The shield-only notification promise

**As it binds.** Member-facing, final copy: "The shield arrives when you reach for the feed." /
"That is all Tithe will ever send you." / "No reminders. No encouragement. No streaks."
(`Tithe/Screens/Redesign/PermissionsScreen.swift:777-781`). Profile row "Notifications: Shield
only" (`ProfileScreen.swift:407`). The law's spirit lives in `design-law.md`'s "Copy only to:
communicate state, enable action, explain terms, show value."

**What it protects.** The member from being nagged, and the brand from becoming Duolingo.

**What the evidence says.** Fitz et al. 2019 (n = 237): notifications off entirely raised anxiety
and FoMO; batching three times a day improved well-being; hourly did nothing. Headspace's pushes
carry the benefit in the notification itself and ask nothing; Aman's postcard withholds its own
subject; Reformation publishes its weekly schedule so the customer sets her own return. The
distinction the law needs is between a **gift on a stated day** and a **reminder**. The first is
compatible with every refusal the brand makes; the second is the nag.

**The cost of the law as written.** One weekly line. And, today, its integrity: the code sends
reminders by default (`SettingsView.swift:67`).

**Proposed amended text** (member-facing, replaces the second permissions step's sub and footnote;
the headline stays):

> "The shield arrives when you reach for the feed."
> "One line on Sundays. Nothing else, ever."
> Footnote: "No reminders. No encouragement. No streaks."

Profile row: "Notifications: Shield, and Sundays". Settings gains the day and an off switch for
the line. Session reminders stay off by default and are never on without the member's hand.

**In code.** PC-2 (FD-58) makes the defaults true to the copy; PC-7 (P-19) makes the weekly line a
postcard. If the founder prefers the original promise unchanged, PC-7 is dropped and the weekly
summary is removed entirely; either way the code matches the words.

---

## 2. "Completion is not celebrated over carrying."

**As it binds.** `design-law.md` Voice law: "Acknowledge the act, never judge the person. … No
cheering, no scolding. Completion is not celebrated over carrying." `CLAUDE.md` Do NOT #7: "Do not
celebrate. No confetti, no 'Great job', no green success color, no red failure color."
`WORTHY_HABITS.md:157`: a mark gets "no animation beyond the 200ms color transitions".

**What it protects.** The equal dignity of carrying and completing; the refusal of performative
reward.

**What the evidence says.** Fogg: habits are wired by the feeling of success immediately after
the act, and celebration "does not have to be something you say out loud or even physically
express". Silence after an act is absence of feedback, not calm. Deci et al. 1999: what damages
motivation is the contingent reward, not the acknowledgement. Amber Case's fifth principle:
"technology can communicate, but doesn't need to speak."

**The cost of the law as written.** None, if every act is acknowledged immediately in a register
that is not speech. A real cost if any mark lands silently, which the 200ms-only rule risks.

**Proposed amended text** (`design-law.md` Voice law):

> "Acknowledge the act, never judge the person. Every act is acknowledged at once and quietly: a
> mark lands, the type settles, a haptic confirms. Nothing cheers, nothing scolds, nothing
> withholds. Completion is acknowledged the same way as carrying, never louder."

`CLAUDE.md` Do NOT #7 keeps its list and gains: "Acknowledgement is not celebration; a haptic and
a settle are required, confetti and praise are banned."

**In code.** PC-9: `TitheHaptics.tap()` on every mark (the shipped card's own behaviour). The
200ms colour transition stays.

---

## 3. "Numbers carry the display weight."

**As it binds.** `design-law.md` UI composition laws: "Typography > spacing > widget boundaries >
icons > copy for hierarchy. Numbers carry the display weight." and "Reclaimed time is the
dominant persistent metric."

**What it protects.** A product whose truth is quantities (hours reclaimed, dollars moved), not
adjectives.

**What the evidence says.** The rule is right for a **tally**: reclaimed time only rises, and
Silverman & Barasch's harm runs through a log that can show a break. It is wrong for a **daily
count a member can fail**: one in three sleep-tracker users screen positive for score fixation
despite Oura's and Whoop's careful writing, and a habits count ("0 of 5") is a number of that
kind. The distinction the law needs is between numbers that accumulate and numbers that judge
a day.

**The cost of the law as written.** The habits view's hero is "N of M marked today"; on a bad day
the largest thing on the screen is the shortfall.

**Proposed amended text**:

> "Numbers carry the display weight when they accumulate: reclaimed time, dollars moved, days
> practised. A number that can fail a day (today's count, a percentage, a score) is never the hero;
> it sits beneath the tally in the caption rung, and a day the member sets aside is not counted
> rather than counted as zero."

**In code.** PC-6 (FD-62, FD-63): tenure as the habits hero, the count subordinate, a rest day.

---

## 4. "Copy is FINAL."

**As it binds.** `CLAUDE.md` Brand Voice Rules: "Copy in the prototypes is FINAL and
founder-reviewed. Reproduce it verbatim. Do not rewrite, shorten, or regenerate a member-facing
string; a copy change is a founder decision." Every plan's global constraint 3.

**What it protects.** The founder's authorship of every word the member reads, against drift by
engineers and agents.

**What the evidence says.** The audit found the rule working as intended (740 of 874 strings final
and byte-identical) and also found its cost: the prototype cannot carry a string for a state it
never drew, so every live state the code reaches and the prototype did not becomes a P-item
decided one at a time inside an engineering plan (twenty-one so far). The tier-3 brands are all
authored by one voice and all publish a mechanism for new words (Westman's no-list, Crown Affair's
"Take Your Time", Rhode's "one of everything really good"). The rule needs a register, not a
relaxation.

**The cost of the law as written.** Copy decisions made in the slowest place; a prototype line
number as the only authority; the "Calendar" label shipped unrouted.

**Proposed amended text**:

> "Member-facing copy is FINAL once it is in the copy register
> (`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`) with status `final`.
> The prototype is the register's first source, not its only one. A string the prototype does not
> carry is proposed with a P-number, in the register, before it reaches a live surface, and is
> final when the founder marks it so. Engineers and agents never write a member-facing string
> outside that path. Rewriting, shortening or regenerating a final string remains a founder
> decision."

**In process.** The audit's D-20 mechanism: every plan's constraint 3 cites the register; the
register is regenerated by the audit's script; P-items are batched to the founder per plan, not
per task.

---

## Ratified 2026-09-15

The founder ratified all four wordings as proposed ("approved.", in reply to the three asks). Laws 2, 3 and 4 were applied the same day to `CLAUDE.md` and to the local `design-law.md` (the design drop is outside git on this Mac, so the amended lines are the ones quoted above). Law 1's member-facing wording is P-22 and lands with plan 9 beside FD-58, with its pins.

## What ratification looks like

One line per law in the register under FD-67, dated, with the wording as ratified or as edited;
then a docs commit that applies the words to `design-law.md`, `CLAUDE.md` and (for law 1) the
permissions copy with its pins updated in the same commit. Law 1's copy change is a founder
string and goes through the register as P-22.
