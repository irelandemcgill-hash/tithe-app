# Applying the loved-products audit across the Tithe ecosystem (2026-09-15)

Founder question: "how can we apply this audit across the entire Tithe ecosystem?"

The answer has three parts: a rubric (the ten qualities, scored the same way everywhere), a
surface inventory (everything a member or a prospect touches), and an instrument (who scores,
how findings are verified, on what cadence, and what one number tells you it is working).

## 1. The rubric

Ten qualities from `gap-analysis.md` §2, each scored **Ahead / At / Behind / Missing** against
the top-5% bar, with the evidence line cited and the surface's own `file:line`, URL or asset
named. A score with no citation is not a score.

| # | Quality | The question the scorer answers |
|---|---|---|
| Q1 | The cue | Does the surface ask for or show *when*, not only *what*? |
| Q2 | Nothing contingent | Is anything offered that can be withheld, or a status that can be lost? |
| Q3 | The lapse is not a wound | Does absence read as absence (suspend, carry forward), never as a zero or a chain broken? |
| Q4 | Value before the ask | Does the member receive before being asked for identity, money, permission or attention? |
| Q5 | Friction tells the truth | Where the surface slows the member, does it state a true fact about them, or only ritual? |
| Q6 | Timing handed to the member | Is every recurring moment on a stated schedule the member can anticipate? Is any push an invoice? |
| Q7 | Quiet, immediate acknowledgement | Is every act acknowledged at once, in a register that is not speech? |
| Q8 | An artefact | Is there something here the member would mind losing? |
| Q9 | A published refusal | Does the surface say what Tithe never does, flatly? |
| Q10 | The end is the memory | What is the last thing the member sees, and is it the calmest? |

Two rules from the method: code is truth (the app's surfaces are scored from the code, not the
prototype or a plan), and every finding is verified independently before it reaches the report.

## 2. The surface inventory

**Inside the app** (scored from `Tithe/` at HEAD; the redesign under the flag and the shipped
route both, until C7):

1. Cold start and onboarding (manifesto to celebration), the sign-in gate, the paywall.
2. Home in every state (idle, soon, active, obligation, carried, lapsed).
3. The session loop: setup, review, active, unlock, exit, the money gate, the terminals.
4. The OS shield (`ShieldConfigExtension`) and the shield actions.
5. Consequence and obligation: fulfil, ledger, debt, settle.
6. Schedule, Clarity, Community, Settings.
7. Worthy Habits (this plan).
8. Notifications (every string in `NotificationService` and `CopyBank.Notifications`).
9. The widget, the Live Activity, the watch (`TitheWidgets/`, `TitheWatch/`).
10. Empty, unreadable, permission-denied and failure states, everywhere (Q3, Q10).

**Outside the app** (scored from the live asset; owners named):

11. The App Store listing (`.planning/app-store-listing-draft.md`; owner: founder and CMO).
12. takeyourtithe.com (owner: the `tithe-website` agent; never edited from the app lane).
13. The editorial pieces in Community and the Substack drafts (`substack-drafts/`; owner: the
    newsletter voice).
14. Social (reels, posts, carousels; owner: the Tithe post and reel skills).
15. The brand book and `design-law.md` (owner: founder; the audit's copy register is the string
    authority).
16. Support and transactional email, the legal pages, the waitlist (owner: founder / website).
17. The lamb and the physical world (packaging, the "one lamb", any object): the tier-1 finding
    that identity needs an artefact applies here first.

## 3. The instrument

**Who scores.** One scanner per surface, in parallel, each reading only its surface and the
rubric, each writing a scorecard with citations; one verifier per finding (the `tithe-audit`
workflow's Scan → Verify → Synthesize shape, `.claude/workflows/tithe-audit.js`). The existing
weekly sweep scans tokens, voice, accessibility and silent failures; this adds a fifth dimension,
**loved** (the rubric), on the app surfaces, and a separate quarterly pass on the surfaces
outside the app, because those change on a different clock and belong to different owners.

**What comes out.** One page per pass: the ten-by-N scorecard, the gaps ranked by effect against
cost, and the proposed changes routed to their owner (a plan, a P-item, an FD, the website agent,
the CMO). The founder reads the ranked list and the decisions, never the scorecards.

**Cadence.**
- App surfaces: with every plan's close-out (the plan's own nodes) and in the weekly sweep (all).
- Outside the app: quarterly, and before any launch moment (TestFlight, the listing going live, a
  site relaunch).
- The rubric itself: revisited when the evidence moves (the streak-vs-tally trial, NCT07220044,
  is the first scheduled check).

**The one number.** Brand love is operationalised in the literature as *anticipated separation
distress*: "would you mind losing this?" (Batra, Ahuvia & Bagozzi 2012). One question, asked of
members at the thirty-day mark and quarterly, is the ecosystem's north-star measure for this
work; retention and ratings are lagging indicators of it. Until members exist, the proxy is the
artefact count: how many surfaces carry something the member would mind losing (Q8).

## 4. The first pass, if you want it now

The app surfaces can be scored today from the code at HEAD by the workflow (fifteen agents,
under an hour). The outside surfaces need the live assets: the listing draft is in the repo, the
site and the social accounts are read by their owners. Say the word and the app pass runs; the
outside pass is dispatched to the website agent and the CMO with the rubric attached.
