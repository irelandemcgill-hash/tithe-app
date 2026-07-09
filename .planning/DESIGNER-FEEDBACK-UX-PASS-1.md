# UX Pass 1 — feedback + direction (all 10 boards)

*2026-07-08. From the founder + eng review of the first wireframe pass (Shield, Unlock/Redirect,
Transitions, Unlock 2, Schedule Create, Dashboard, Profile, Paywall/Dialogs, Community, Clarity,
Schedule Active). Send-ready for the designer. Flow-level review of mid-fi wireframes — visual
fidelity is deliberately not critiqued.*

## First: this pass lands

The consequence loop is understood, the register is right, the tab IA matches the locked
5-tab structure, and most of what these boards surface is **already built underneath** (see
"free wins" below). The notes here are the constraints and rulings that make the next pass
land clean — several are things you could not have known.

---

## 1. Platform constraint — the Shield is not a free canvas (must-read)

The block screen that appears over Instagram/TikTok is **rendered by iOS, not by Tithe**.
Apple's `ShieldConfiguration` allows exactly five things: background blur/tint, one icon,
a title, a subtitle, and two buttons. No full-bleed background imagery, no freely placed
wordmark, no custom layouts or sliders on that surface.

The good news: your shield concepts map 1:1 onto that anatomy — quote as title/subtitle,
"Stay Focused" = the primary (dismiss) button, "Unlock Options" = the secondary (opens
Tithe's exit flow) — and a light wash is achievable as a tint. Design the shield within the
five slots. (Your fully custom screens INSIDE the app have no such constraint.)

## 2. Brand-law collisions (locked rulings — please redesign around them)

- **"Earn it back" is retired vocabulary** (founder ruling, research-driven). The fitness
  beat should use the "Return to yourself" family. All member-facing strings live in a
  locked copy bank — please pull from it (or flag placeholders as placeholders) rather
  than hand-authoring; e.g. the audit beat should read "If not, where?" (no em dashes,
  ever — house rule).
- **No discount framing.** "Commit for the year. Get 4 months free." → keep the headline,
  cut the discount. Direction: headline "Commit for the year." · subline "In your trial,
  you reclaimed 14 hours of attention. Imagine a year of that." (your line — it's good) ·
  the annual card's chip becomes **"for the decided"** (existing house language) · both
  full prices always visible. Final wording will come from the CMO.
- **"Rate" vocabulary needs a ruling** — this pass uses it for the dollar amount
  ("$2/session") and for frequency ("redirect rate" chart) simultaneously. Hold off
  standardizing on it; the CMO will rule (current house terms: stake / tithe).

## 3. Founder rulings from this review (fresh)

- **Countdown ring: reopened, with direction.** The original removal targeted scoreboard
  language, not circles. If a shape returns: a QUIET ring — hairline arc, no ticks, muted
  single tone, and no "Time left" label (held-commitment language instead, e.g. "38 minutes
  in"). Also worth prototyping at the visual pass: the session ground slowly lightening
  dark→light over the hour (your own transition metaphor, applied to the session itself).
- **Community tab: reopened for a light V1** — as a Tithe-authored, read-only editorial
  feed (your date-strip + card layout), system share sheet, no likes for V1. The
  "Coming Soon" chip moves onto the member-to-member features (presence, pacts), not the
  whole tab. Nothing member-generated surfaces in V1 (locked privacy posture).
- **Clarity 3-beat audit: directionally welcome; deeper direction next phase.** What must
  be preserved from the shipped audit: commitments feed the actual app-blocking; the
  check-in re-audit cycle (30-day); and method selection currently lives in onboarding and
  gates real financial infrastructure — moving it into the audit is a product decision
  we'll make together, not a wireframe default.

## 4. Money-surface constraints (these screens carry legal/financial weight)

- **Unlock/Redirect confirm (slide-to-confirm): adopted in principle — with two conditions.**
  (a) A designed non-slide alternative for VoiceOver/switch-control users (double-tap
  confirm with explicit announcement). (b) Reserve a small-print slot: counsel may require
  per-debit authorization language at this exact moment (answer expected mid-July).
- **Charity terminal beat must match reality:** charity completes on Every.org's own
  checkout in Safari, and the member can return WITHOUT donating (the obligation records
  as *owed*, re-settled later from the Ledger). "It went somewhere worthy / on its way to
  [Charity]" is only true after settlement. Please design the owed/return state too —
  we'll supply the exact state machine.
- **Profile "Your Redirect → Change ›" is a gated flow, not a settings row.** Switching TO
  Future requires identity verification (KYC) + linking two bank accounts (~5-10 min
  guided flow); switching AWAY raises obligations/authorization questions. Please design
  it as a wizard with gates (settle outstanding → verify → link → confirm) in the next
  phase.
- **Per-schedule redirect method + rate (Schedule Create, last step) is a V2 architecture
  change** — today one method is chosen per member and the entire financial rail hangs off
  it. Keep the screen in the vision; flag it as V2 so V1 build stays coherent.
- **Delete-account dialog: correct as written** ("permanently delete… cannot be undone" —
  matches the real behavior). Possible small retention caveat pending counsel.

## 5. Already built underneath (free wins — design with confidence)

Hours-reclaimed accumulator + "moved to savings" total · projection/witness copy engine ·
session intent capture ("What is this time for?" exists at session level) · per-schedule
app lists · schedule days/times/recurring service · goals ("What are you building
towards?") · behavioral patterns (surface after ~1 week) · audit + commitments + check-in
data · Apple-calendar read integration (the day-timeline with external events is feasible).
The Dashboard "Connect your accounts to activate Future sessions" nudge is **launch-relevant**
(it is exactly the pattern for launching with savings pending activation) — please keep and
refine it.

## 6. Accessibility baseline (new work must meet it — the app just did)

Dynamic Type through the largest accessibility sizes (screens scroll rather than trap),
44pt touch targets, VoiceOver announcements on state changes (settle/complete/kept beats),
selection states not signaled by color alone, reduce-motion variants for any transition
(including slide-to-confirm and the dark→light metaphor).

## 7. New-scope items noted for later phases (not launch)

Four-color appearance themes (single-palette token system today — real refactor) · dark
mode (pending the visual designer's dark palette) · global search · session-completion
vs redirect-rate chart (data exists; chart needs an accessible representation) ·
countdown-ring final call lands at the visual pass.

## Launch note (context for sequencing)

V1 ships Aug 10 on the current UI. From this pass, three items are candidates to adopt
BEFORE launch: slide-to-confirm on the exit moment, shield quote/tint refresh
(configuration-level), and the dashboard Connect nudge. The community light V1 targets the
first post-launch-candidate build with a mid-July go/no-go. Everything else is the V1.1
direction, which the visual designer (Bright Studios) will build on.
