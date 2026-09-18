# FD-111 — Home around a session: design brief before any code

**Asked for by the founder, 2026-09-17:** "think through 4 dimensions: purpose, tone, constraints,
and differentiation. Explicitly avoid standard AI defaults and always use our brand design system.
If you are unsure about a design decision, flag it for my review. Commit to a distinct typographic
pairing and high-contrast palette."

**What FD-111 covers (from the device pass):** Home's "starting soon" state that locked the founder
out for an hour (F-25); where a completed session lands (FD-110); how a scheduled block and a
manual start coexist; and the terms screen's greyed, silent controls (FD-104's contrast complaint).
This brief is about **Home between sessions**. The intake and the terms sequence have their own
briefs to come; this one has to agree with them at the seams.

---

## 1 · Purpose — who is here, and why

Three members arrive on this screen, and today the design serves only one of them.

- **The one who just finished.** They came back through "Continue". They want two things in this
  order: to see the act stated (not praised), and to be free. Today the terminal states it, then
  Continue drops them onto whatever Home happens to be. On the founder's phone that was a countdown
  with no way to start again.
- **The one with a block coming.** A scheduled session is an hour out. They may want it to start
  on time, start it early, move it, or drop it. Today Home offers one link to the Schedule tab.
- **The one who wants to start now.** No schedule in mind. They open Tithe and reach for "Start
  reclaiming". For sixty minutes before any scheduled block, that control does not exist.

The failure is structural, not cosmetic: **Home is a state machine that swaps its whole body by
state** (`HomeStateResolver` picks one of eleven variants and the soon variant has no start
control). Members do not experience states; they experience a day. The rework's purpose is to
make Home serve all three members at once, always.

**The single job:** *Home always states what happened, what is next, and offers the one act, in
that order, without ever taking the act away.*

---

## 2 · Tone — the direction, and the default it refuses

**The AI default this must not become:** the big timer. Every focus app puts a countdown in the
centre of the screen as a hero, dims everything else, and lets the number be the design. It is
what a model reaches for when asked for "a session app", and it is exactly what the current soon
variant is.

**The direction: Home is a timetable, not a countdown.** The organising idea is *the line of the
day*. Home keeps one shape whatever the state:

1. **Stated past.** What has already come back today, as a figure with its caption. A completed
   session lands here as a row, quietly, the moment Continue is tapped: "38 minutes came back to
   you" becomes a line in the record, not a screen that must be dismissed.
2. **Stated future.** The next block as a *row*, not a takeover: its time, its length, its path,
   and its own three quiet acts (start early, move, remove). When it is minutes away the row
   gains weight, it does not replace the screen.
3. **The one act.** "Start reclaiming" is always present, always full strength. Starting early with
   a block twenty minutes out is the normal case, not a collision.

The feeling this should produce is the one the brand already promises elsewhere: *nothing is
performed, everything is stated, and you are never trapped.* A member should feel the way one
feels holding a well-kept diary, not standing in front of a stopwatch. The photography stays,
because it is the one thing on Home that says "you are a person, not a metric", but it stops
being a stage for a state; it is the ground the timetable sits on.

**Bold where it counts:** the day's line is drawn as a literal vertical rule with the rows hung
off it, the hero figure set huge and alone at the top of the sheet, and the future row's time
set in the same Bold at the same tracking as the hero. Two big numbers, the past and the next,
on one line. That is the memorable picture, and no timer app has it.

---

## 3 · Constraints — what this must live inside

**Framework and code.** SwiftUI, iOS 17 or later. Home is the shipped `HomeView` hosting redesign
content under the flag; the rework changes the redesign surfaces (`HomeScreen`, `HomeIdleScreen`,
`HomeSoonScreen`, `RedesignHomeFlow`, `RedesignHomeMapping`) and the *use* of `HomeStateResolver`,
never the money states' precedence: a shield failure and an outstanding obligation must still
win over everything. The session engine (`SessionService`), the schedule engine
(`ScheduleService`, the calendar auto-start), and the nine money-path files are untouched; the
one engine question this raises (what "start now" does to an approaching block) is a staged
proposal, not a lane change.

**Verification.** Eleven Home fixture nodes are byte-identity gated against the prototype. This
rework breaks that by design, so it re-baselines with the founder's picture judgement, the way the
copy cuts did, and the divergence list records each node. Fixture captures still gate *regression*
from that point.

**Performance.** The line of the day is a short list, not a scroll of history; nothing here
fetches more than today's record and the next block. The countdown ticks per second from the
persisted start, which Home already does for the active state; the future row reuses that.

**Accessibility.** Every act is a `Button` with the trait; the future row's three acts are one
adjustable element or three named buttons, never a gesture-only affordance. The texture stops
(FD-86, eleven of twenty-six announced elements on Home) are fixed as part of this, since the
rework touches the ground. Dynamic Type at the two larger sizes must not truncate a row; rows
wrap, the rule extends. Reduce Motion: the row gaining weight is a settle, never a bounce, and is
wrapped in the house motion helper.

**Copy.** Every new line is a P-item in the register before it reaches a surface. The lines this
brief needs are few, because the design's point is that the numbers and the rows carry the state:
the past row's caption, the future row's eyebrow and its three act labels, and one line for the
case when there is nothing past and nothing next. The three-question test gates each.

---

## 4 · Differentiation — what makes it memorable

1. **You are never locked out.** Not by a schedule, not by a countdown, not by a completion
   screen. The act is always there. In a category built on taking control away, Home gives it
   back at every moment that is not a live session.
2. **Completion is a row, not a ceremony.** Every competitor stages an ending. Tithe writes it
   down and moves on. Continue does not lead to a celebration or a summary card; it leads to the
   day's line, one row longer.
3. **Two numbers on one line.** The reclaimed figure and the next block's time, set in the same
   Bold, on the same vertical rule. It is a composition no timer app has, and it is honest: the
   past and the next are the only two facts that matter between sessions.
4. **The schedule is a thing you can touch.** A scheduled block on Home is not a warning; it is a
   row with its own quiet acts. Moving it does not mean opening another tab.

---

## The type pairing and the palette — committed, within the law

The design law fixes the faces, so "a distinct pairing" means committing to *how the system's
own two faces divide the work*, not choosing new ones. Committed:

- **NeueHaasDisplay-Bold** carries exactly two things on this flow: the reclaimed figure and the
  next block's time. Nothing else on the screen is Bold. Hero scale for the figure (60 to 76pt
  per the law), the block's time one rung below, both at the hero's negative tracking, so they
  read as one family of number.
- **NeueHaasDisplay-Roman** for every row label and every act. Medium is not used on this flow at
  all; two weights, not three, is the discipline.
- **FuturaCyrillicBook tracked caps** for the row eyebrows only (RECLAIMED, NEXT, and the past
  row's stamp). This is the pairing: the Bold number and the Futura micro-label, the system's own
  signature, used as the whole screen's structure rather than as decoration on a card.

**Palette, high contrast, from `TitheColors` only.** The warm dark ground and the cream ink at
full strength for everything that states a fact. **One** secondary tier (the 70 percent ink) for
captions, and the 62 percent tier is not used on this flow: the founder called the terms screen
"nearly grayed out and hard to read", and the cause is three ink tiers stacked on a dark ground.
Two tiers, both legible. The blue is reserved for the one act and for the future row when it is
within minutes; it appears nowhere else. No third accent, no success or failure colour, per the
law.

---

## Flagged for the founder's review — the decisions I am not sure of

1. **The sixty-minute window.** This brief removes it as a *state* (the block is a row from the
   moment it is scheduled). Whether the row should gain weight at some threshold, and what that
   threshold is, is your call; I would say fifteen minutes and a settle, not sixty and a takeover.
2. **"Start now" with a block approaching.** Absorb (the running session ends when the block would
   have ended, and the block is consumed) or collide (the block starts on top of the running
   session)? Absorb is the member-friendly answer and it needs an engine change, which is a staged
   proposal. Your ruling decides whether the rework waits on it.
3. **Does the completion row persist?** For the rest of the day, or only until the next act? I
   would keep it for the day; it is the "stated past" that gives the line its meaning.
4. **The hero when there is nothing past and nothing next.** The empty morning. The current empty
   state's headline is one of the lines you asked to edit (FD-96); the brief leaves that slot for
   your words.
5. **Two ink tiers instead of three is a system-wide change if applied everywhere.** This brief
   applies it to Home only; applying it to the whole app is a law amendment for you to make.
6. **The vertical rule.** It is the one visual device this brief adds to the system. If it reads
   as too much structure for the brand's quietness, the rows can hang off spacing alone and the
   composition still holds. I would draw it and let you judge the picture.

---

## What this does not decide

The intake and the terms sequence (FD-93, FD-104) have their own briefs. The shape of the
completion terminal itself (FD-110) is settled here only as far as *where it lands*; whether the
"Continue" screen stays a screen or becomes the row's own arrival animation is a draw for you.

---

**Drawn 2026-09-17.** The flow and the six decisions as phone boards, with A/B options: https://claude.ai/artifact/Cm74xiD5CiF59sxz9Do2Jt. One correction to §2 made on the boards: the hero figure is the month's reclaimed time (design-law.md, Home: "Reclaimed time is the dominant persistent metric"), not today's; today is the rows. All copy on the boards is proposal only (P-items before any surface).

**Corrections 2026-09-18 (verified in code).** (1) The completion screen's button is "Done" (`SessionExitScreens.swift:244`), not "Continue" as this brief says throughout. (2) Flag 2's "collide (the block starts on top of the running session)" is false: a running session makes the schedule's firing a no-op (`DeviceActivityMonitorExtension.swift:50`); and absorb needs no `SessionService` change (the `CalendarService.swift:481-485` pattern). (3) A scheduled block that fires on its own is a shield timer with no session record (FD-113), which the "stated future" section did not know. (4) The row's Move and Remove acts have no per-occurrence engine (FD-114). (5) §3 names `HomeScreen`; the struct is `RedesignHomeScreen` in `HomeScreen.swift`, and a test-only duplicate resolver `RedesignHomeStateResolver` exists beside the live one.
