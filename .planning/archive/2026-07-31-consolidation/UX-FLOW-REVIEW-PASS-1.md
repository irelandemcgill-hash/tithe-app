# UX Flow Review — Pass 1 (prototype-grounded)

*2026-07-09. Founder + eng review of the interactive prototype (46 frames, "Foundations"
flow), walked end to end. This is the flow-level feedback you asked for — experience and
sequence only; visual direction deliberately untouched. Frame numbers refer to the
prototype's stepper order.*

## Verdict: the loop is right — commit to it. Onboarding is the missing half.

Three things in this pass are genuinely better than what the app ships today, and we want
them: (1) the **friction asymmetry** — one tap to stay, a deliberate slide + transition +
terminal beat to break; that's the product's philosophy as interaction design. (2) The
**audit → recommended-apps-to-block thread** (frames 37–41) — configuration earned from
self-diagnosis instead of picked from a menu. (3) The **intent thread** — "What is this
time for?" → "Deep work. Redirecting to Future" — surviving from setup to active session.
The empty states you designed for Schedules (28) and Clarity (43) are also exactly right.

## First: wire the core loop

Every frame in the prototype is currently a dead end (no hotspots anywhere — verified).
For the next pass, wiring just the core loop — shield → unlock options → confirm →
terminal beat, plus the tab bar — would let everyone *walk* the flow instead of inferring
it. That's the single highest-leverage change for review quality.

## The five flow gaps (all confirmed in the prototype)

1. **The confirmation screen never shows the concrete stake before the member commits.**
   The redirect-confirm screen ("Your attention is about to redirect") is one screen shown
   across a few visual treatments and the three methods; every version shows only
   qualitative copy ("Your rate moves from checking to savings"). The concrete stake —
   **$2.00** for savings/philanthropy, or the step goal for fitness — appears only on the
   terminal beat *after* the money has moved (frame 13). Surface the exact stake on the
   confirmation itself: it's the informed-consent moment, and it's where required
   payment-authorization copy will need to live (please reserve a small-print slot). Because
   it's one screen, this is a single-template change all variants inherit, not a per-screen fix.
2. **There is no completion beat.** All three terminal beats (13–15) are break outcomes.
   The moment the product exists to create — the member holds the full hour — has no
   frame anywhere in the 46. If the loop celebrates only its failure modes, the emotional
   ledger is upside down. This is the most important missing screen in the file.
3. **Fitness needs its persistent state.** For savings/charity the slide resolves
   instantly; for fitness it creates an ongoing obligation ("apps unlock at 2,000 steps",
   frame 15) — and no frame shows where that obligation lives afterward: re-opening a
   blocked app mid-debt, the dashboard during debt, or the end-of-day unmet-goal case
   (the app carries unmet fitness debt forward). Same gesture, different shape of
   consequence — the persistent branch needs its own short flow.
4. **Charity has two endings; the flow draws one.** The member completes the donation on
   the partner's checkout — or returns *without* donating, and the obligation records as
   unsettled, re-settled later from the Ledger. That second ending (the awkward, human
   one) is the branch that most needs design. We'll supply the exact state machine.
5. **The dashboard needs a "begin now," a day-zero state, and its tab bar.** Frame 16's
   only CTA is the bank-connect nudge; there's no way to start a session from the
   dashboard, no empty variant ("42 hours reclaimed" is a great day-30 hero and an empty
   room on day 0), and the 5-tab bar appears only on schedule frames (35–36). Your own
   note (frame 26) says the dashboard needs flow work — agreed, and these three are the
   specific gaps. Direction: **ad-hoc "Begin" stays primary on the dashboard; schedules
   are the retention layer**, introduced right after the first completed session.

## Onboarding — the direct answer

There is no onboarding in the prototype (confirmed; the audit is framed as the Clarity
tab, not first-run). Our direction: **make your 3-beat audit the onboarding spine.**
Diagnosis → evaluation → "If not, where?" → the member's path emerging from their own
answers is a stronger commitment moment than a menu pick, and it chains perfectly into
your recommended-blocks → app-selection sequence. Three rails so it locks buildable:

- **Sign-in stays deferred** until just before the money/stake setup (value before account).
- **"The deal" stays its own explicit moment** — stake amount + exactly what happens on a
  break is the consent beat of the product; it can't be a card inside the audit.
- **The path fork is a real fork** — three branches with different lengths: Future carries
  identity verification + linking two bank accounts (~5–10 min, with its own progress
  states); Fitness carries health permission + goal config; Philanthropy is the short
  path. All three need skeletons, plus the "path available later" variant for Future
  (activation-pending: the path can be absent at first run and activate from the
  dashboard Connect nudge — please keep and refine that nudge; it's launch-relevant).

Target shape: **~12 screens for the longest path, ~9 for the shortest**, ending
notifications → paywall → starting schedule → arrival, as today.

## Notes on the new material in the prototype

- **Trial-ended paywall (45): keep the copy.** "Your trial has ended. Your history is
  yours." is exactly the house voice. Swap the "4 mo free" badge for conviction framing
  (both full prices shown) — same rule as the annual sheet (19/46).
- **The cause-carousel on the charity confirm (9) re-opens a closed decision.** The
  member chose their cause before this moment; browsing causes at the exit weakens the
  commitment device and adds dwell to a screen that should be short and grave. Selection
  belongs in setup/settings; the confirm shows the already-chosen destination.
- **"Unlock Options" must exist on every shield variant.** It appears only on the dark
  shield (1); the four light variants (2–5) have no exit affordance. The system shield
  renders two buttons always — and the mechanic's honesty requires the exit to be
  present, quiet, on every variant.
- **Pick one schedule-overview presentation** — list rows (35) or image cards (36); two
  competing patterns for the same content will fight at structural lock.
- **The external-event conflict badge (34, "Yoga Class") is a good instinct** — define
  the rule it implies: what happens when a Tithe schedule overlaps a calendar event
  (block anyway / defer / ask at create time?). Happy to work that rule out together.
- Copy note: pull strings from the copy bank export we sent (e.g. the audit beat reads
  "If not, where?" — no em dashes, house-wide).

## In one line

Wire the loop, put the amount on the confirm, add the completion beat, give fitness and
charity their second acts, make the dashboard startable — then build onboarding on your
audit spine. The flow thesis is right; these make it whole.
