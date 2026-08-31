# Slice Operating Model — the two equal goals (founder ruling, 2026-08-31)

**Quotable:** "clear goals in what our focus should be is equally weighted. Number one, the
cohesive, updated, on-brand front end design… copy, text on screen, photo assets — all of
those can be iterated on later, but we need to focus on the building blocks and ensuring
the foundation is extremely high quality. Secondly… through every screen, there should be
a sub agent auditing, asking questions of what is the screen for, what are the potential
use cases and flows that a user would interact with. Do we have those features and
capabilities cleanly wired — if we don't, flag them clearly… the engineer should be
constantly doing code reviews, flagging any bugs or potential bugs and fixing those in
the moment."

Every plan from this date forward carries this section by reference in its Global
Constraints. It composes with (does not replace) the SDD review loop, TDD, floors,
and the TestFlight embargo (register, 2026-08-31).

## Goal 1 — Design foundation (front-end cohesion)

- Visual/structural fidelity to the 2026-08-31 prototype leads every screen task.
  Copy strings, fine print, and photo assets are ITERATION LAYERS: they ride along when
  cheap, they never block a visual gate, and their later revision must never require
  structural rework (build screens so copy/assets swap cleanly — CopyBank strings,
  ImagerySlot mounts, no hardcoded text layout assumptions).
- Foundation quality bar: shared scaffolds over bespoke layouts (StatementScreen,
  ExitGateBody, FactCell precedents); tokens only; the design-system extension pattern
  from the core-loop slice is the house standard.

## Goal 2 — Plumbing depth (the Screen Interrogation seat)

For EVERY screen a slice touches, a dedicated subagent runs the interrogation BEFORE the
screen's task review closes:

1. **What is this screen for?** — one-sentence purpose, checked against the prototype
   node and TITHE.md.
2. **What would a member actually do here?** — enumerate the realistic flows in AND out:
   every tap target, every state the member can arrive in (incl. empty / unreadable /
   denied / offline / mid-session interruptions), every exit.
3. **Is each of those cleanly wired?** — trace every enumerated flow into the code
   (UI → state → service). Wired = the action does what the screen promises, with
   the failure branch handled.
4. **Flag what isn't.** Findings land in the slice ledger as `WIRING-FLAG: <screen> —
   <gap> — <severity>`; Critical wiring gaps enter the fix loop like review findings;
   the rest surface to the founder at the slice gate. No silent gaps.

## Missing screens protocol

When the interrogation or a build reveals a screen the design doesn't cover:

- **Default — design it in-house** when the screen is derivative of the existing system
  (a state variant, a settings row, an error surface): a design subagent produces it
  following the brand design rules (design-law.md, the token system, the established
  grammars), and it goes through the same founder screenshot gate as everything else.
- **Handoff doc to the founder** when the screen is genuinely novel (a new mechanic,
  a new emotional moment): a one-page doc — what it's for, the flows it must serve,
  the states it needs, constraints — for the founder to take to the designer and
  bring back. Never guess at novel design authorship.

## The standing reviewer

Each slice runs a continuous engineering review cadence, not just end-of-task gates:
the task reviewer's mandate explicitly includes hunting bugs and potential bugs
(silent failures, race conditions, unwired affordances), and confirmed bugs are FIXED
IN THE SLICE — never deferred to a roll-up — via the normal fix-loop with tests.
Pre-existing bugs found in adjacent code get a WIRING-FLAG and a fix task in the same
slice when small, or a tracked chip when structural.
