# The Core Loop Rebuild — design

**Status:** founder-approved design (brainstorm 2026-08-28/29; quality-review REVISE
round + prototype extraction folded in). Target: the **submission build** (Oct 1).
**Source of truth:** the design handoff bundle at
`scratchpad/design-drop-2026-08-28/design_handoff_tithe_app/` — `Tithe Prototype.dc.html`
(P), `Tithe Commit Flow.dc.html` (CF), `SetTermsADark.dc.html` (STD), `design-law.md`,
`feedback.md`, `_ds` tokens. The prototype supersedes all older comps (founder ruling
2026-08-28). Where the bundle's own documents disagree with its built markup, the
rulings in §2 settle it.

---

## 1. What this is

The session loop — set terms → choose path → commit → shield → the three-gate exit
chain → completion — rebuilt pixel-faithful to the prototype, dark-first, on the
existing design system extended (never forked). Eight in-app screens plus the OS
shield overlay approximated within Apple's `ManagedSettingsUI` limits.

Flow (SessionPhase in parentheses):

```
Home "Take Your Tithe" (R5 upheld)
  → sessionSetup (.setup)          — SetTermsADark: slider, time, apps, consequence line
  → commitPaths                    — three full-bleed photo bands (kept; founder ruling)
  → commitReview                   — "Your Tithe" triplet + slide-to-commit
  → shield (.active)               — dial, espresso ground default
      ├─ ends naturally → sessionComplete (.completed) → Home reclaimed
      └─ [Unlock options] → commitUnlock (.earlyExitUnlock)   ← NEW PHASE
            ├─ [Keep reclaiming] → shield (.active)
            └─ [End now] → exitPending (.earlyExitPending)
                  ├─ [Keep going] → shield (.active)
                  └─ [Hold to step away 900ms] → exitConfirm (.earlyExitConfirm)
                        ├─ [Move it and step away] → records .owed → obligation surfaces
                        │     (fitness → .fitnessExitDecision, unchanged)
                        └─ [Go back] → shield (.active)
```

## 2. Founder rulings (this brainstorm)

| # | Ruling |
|---|---|
| CL-1 | Scope: full in-app loop + OS shield approximation, one slice, submission build. |
| CL-2 | Type: **Helvetica Neue single-family** for everything, including tracked-cap micro labels (Futura dropped). Licensed Neue Haas Display later = file swap. |
| CL-3 | `commitUnlock` joins the exit chain (three gates). Home idle CTA stays **"Take Your Tithe"** (R5 upheld; prototype's "Start reclaiming" not adopted for Home — it remains sessionSetup's CTA label). |
| CL-4 | Unlock CTAs: filled **"Keep reclaiming"**, quiet **"End now"** (matches built prototype; stale feedback notes closed). |
| CL-5 | Active screen: **the dial**, time-left framing ("left to reclaim"). Supersedes the 2026-07-19 anti-clock ruling; the `tithe.session.timerStyle` toggle is retired deliberately. |
| CL-6 | `commitPaths` keeps its **three full-bleed photo bands** (the sanctioned exception to the swipe-deck rule). |
| CL-7 | `commitReview` is the **"Your Tithe" triplet** version (vocabulary model), not the built markup's "Two hours. Reclaim them." — see §4.3. |
| CL-8 | Shield ground **defaults to espresso radial**; photograph ground kept behind the `sessionGround` setting. Both wired. |
| CL-9 | Stake cap **$200 stands** (F2a + gate literals). Slider $10–$200, exponential curve exp 2.2. |
| CL-10 | Imagery: every photographic surface through `ImagerySlot` (bundled default + `imagery/current` manifest). Prototype images = dev placeholders; pipeline candidates + founder finals due by the submission build. |

## 3. Controller rulings (recorded, overridable)

- **Hold-to-confirm = 900ms** (the written spec; the prototype's ~1,350ms is drift).
- **Thirds win over drift:** `exitPending`/`exitConfirm` figures at `contentTop 245`
  so the 68px hero's midpoint sits on y=291 (feedback.md's own measured rule; the
  built 170 contradicts its "Applied to" list).
- **Symbol top-center** added to commitPaths / commitReview / commitUnlock
  (feedback.md's "apply to" list; only shield carries it today).
- **Destination strings from live data** (the member's linked account / chosen
  charity / fitness target) — the prototype's two conflicting mock sets
  ("Vanguard brokerage" vs "Chase savings 4021") are both mocks.
- **Live Activity survives the exit chain**: the activity-end seam gates on
  shields-down, not `phase == .active`. It ends only when a session ends.
- **`.earlyExitUnlock` is an active phase**: `isActive == true` (shields are up);
  `isActive`/`isTerminal` switches become exhaustive (no `default:`) so future
  insertions fail to compile rather than misreport.
- **One sanctioned shadow survives** (`Elevation.floatingControl`, the slide knob).
- **Kill-during-unlock resumes `.active`** (existing reconcile behavior; stated,
  accepted).

## 4. The screens — geometry and copy (locked, from extraction)

All on ground `#1A1211`-family radials or flat `#1E1515` as noted; gutters 24px
(setup) / 32–34px (others); grain overlay per node; 402×874 reference frame with
thirds at y=291/583 expressed as safe-area fractions, not hardcoded pixels.
Copy below is verbatim-locked; pins enforce it.

### 4.1 sessionSetup ("Set the terms", SetTermsADark)
Flat token ground, no photo. Header: path pill (name + live destination) over
hairline. Hero: stake figure 62px (−0.035em), body line **"What's your attention
worth?"**, drag slider **$10–$200**, exp 2.2, ends labeled `$10` / `$200`.
Fitness swaps to a 4-up unit row (Steps / Calories / Minutes / Workouts), native
units. Sections: eyebrow **"Time to reclaim"** (Date / Starts / Ends / Length rows),
calendar suggestion block (eyebrow **"From your calendar"**, body from the live
calendar integration, button **"Use this time"**), eyebrow **"Shielded"**
("N apps", "Shield during calendar events"), eyebrow **"Recurring"** ("Repeats" /
"Does not repeat"). Consequence line (money): **"End early and $X redirects to
your {path}."** / (fitness): **"End early and the remaining {unit} carry
forward."** CTA pinned over a bottom fade: **"Start reclaiming"**, 56px.

### 4.2 commitPaths ("Choose the path")
Ground `#100B0A`. 56px status spacer; sole eyebrow **"Where it redirects"**; three
equal full-bleed bands (~253px): FUTURE / FITNESS / PHILANTHROPY at 27px caps,
bottom-left, over a **horizontal 90° scrim** (0.84 → 0.16 left-to-right); selected
dot 9px baby blue; live destination as the band's second line. Tap-a-band selects.
Imagery slots: `commitPathFuture` / `commitPathFitness` / `commitPathPhilanthropy`.
Symbol top-center (added).

### 4.3 commitReview ("Your Tithe") — CL-7
Ground: radial `#342624 → #1A1211 → #0E0908`; bottom photo 340px, mask-fade
(solid to 44%, fade to 0 at top), opacity 0.85 — slot `commitReviewGround`.
Decision-moment layout, measured to the lines. Headline **"Your Tithe"**.
Three FactCells:
- **YOU SET THE VALUE** / `$25`
- **YOU MOVE IT** / `only if you end early`
- **TITHE VERIFIES** / `and never touches your money`
Honesty line above the control: **"Nothing moves unless you end early."**
Control: **SlideToCommit** — 58px pill, track ink 0.12, fill blue 0.32, 50px blue
knob, label **"Slide to commit"** → **"Release to commit"** past 72%; commit
threshold **72%**, snap-back below; haptic on commit. Symbol top-center (added).

### 4.4 shield (the active session) — CL-5, CL-8
Espresso radial default; photograph ground (5-stop scrim) behind `sessionGround`.
Column: symbol (42×26, blue, 0.92) at 126px → 64px gap → session name caps
(member-named, e.g. **"EVENING"**) → **"Redirecting to {path}"** → spring →
**CountdownDial 296×296**: 60 ticks at 6°, 13px every 5th / 8px, elapsed 0.66 /
remaining 0.16, center **"H:MM"** 58px tabular + **"left to reclaim"** → spring →
filled **"Stay focused"** (54px; no-op affirm + soft haptic) → quiet **"Unlock
options"** → 24px. No terms cells (locked). Dial driven by `TimelineView
(.periodic(every: 60))` for the figure (minute precision — "1:12" format) with the
tick ring updated on the same cadence; no per-second full-screen redraws.
Dynamic Island / safe-area: symbol offset derives from safe-area top, never
hardcoded under the island.

### 4.5 commitUnlock ("Ending it early") — NEW, CL-3/CL-4
Radial `#2E2220 → #1A1211 → #0E0908`, no photo. Figure-at-top layout: hero
**elapsed reclaimed** ("38m", 68px tabular) + eyebrow **"Reclaimed so far"** →
headline **"This is what keeping it up looks like."** → two tiles **"A month of
this"** / **"A year of this"** (dur×4wk / ×52wk, `fmtDur`) → line **"{year} a year
is a language begun, an instrument learnt, a body retrained. One evening a week
does that."** → filled **"Keep reclaiming"** → quiet **"End now"**. NO dollar
figure anywhere on this screen (locked: the cost appears after the decision).

### 4.6 exitPending (gate 2)
Flat `#1E1515`, grain 0.055 soft-light. Figure **time left** ("2h 7m" style,
`fmtDur`) + eyebrow **"still yours"** (caps-rendered) at contentTop 245 (§3) →
headline **"What will you spend it on?"** → spring → filled **"Keep going"**
(60px) → **HoldToConfirm**: 52px transparent pill, label **"Hold to step away"**
(sentence case), rouge fill `rgba(211,41,41,0.5)` progress — rouge's only
sanctioned appearance — **900ms** to fire; release resets.

### 4.7 exitConfirm (the money gate)
Flat `#1E1515`. Figure = **the amount** — first appearance in the chain
("$25" / "1,500 steps") + eyebrow **"Your Tithe is due"** at contentTop 245 →
headline by path: future **"Into your savings, moved by you."** · cause **"To
{cause}, given by you."** · wellbeing routes to `.fitnessExitDecision` before this
screen (unchanged). Filled **"Move it and step away"** (58px; distinct money
haptic) → quiet **"Go back"**. Confirm records `.owed` via the existing
ConsequenceService path (witness model untouched).

### 4.8 sessionComplete ("Reclaimed in full")
Full-bleed photo — slot `sessionCompleteGround` — bottom-up scrim 0.95 → 0.66 @44%
→ 0.34, grain 0.055. Editorial-statement rhythm (left-aligned, exempt from
decision layout): headline **"{duration} reclaimed."** (38px, −0.036em, `#F5F1EA`)
starting on the lower third line (y=583), sub **"Finished on its own. Nothing is
due."** (17px, 30ch), CTA **"Done"** → Home reclaimed. Completion stated, never
celebrated.

### 4.9 OS shield overlay (approximation)
`ShieldConfigExtension` restyled within Apple's knobs: espresso-dark material,
Tithe icon, title/subtitle from the Shield comp's register (window-free; e.g.
"…shielded until it is back on."), primary/secondary labels per comp; documented
explicitly as an approximation with the deltas listed.

## 5. System changes

- **`SessionPhase`**: insert `.earlyExitUnlock` (between `.active` and
  `.earlyExitPending`); `isActive`, `isTerminal`, `isRunningFocusSession` become
  exhaustive switches; `.earlyExitUnlock.isActive == true`.
- **Covers**: the exit chain (`commitUnlock`/`exitPending`/`exitConfirm`) renders
  as ONE `fullScreenCover` switching on phase, hosted where the current exit
  covers live (TitheApp); the consolidation frees two of the six slots.
  sessionSetup/commitPaths/commitReview present from HomeView's existing setup
  cover as one three-step flow view.
- **Design system**: extended in place — dark tokens (`ground #1A1211`,
  `tile #241A18`, ink `#F5F1EA` @ 1.0/0.80/0.70/0.62, hairline 0.15, blue
  `#A8C8E6`/ink `#1E1515`, gold `#E3C87E`, slate `#1F2A31`), type scale on
  Helvetica Neue (display 68 tabular / title 32–34 / statement 38 / body /
  caption / eyebrow 11 medium 0.18em caps), thirds constants as safe-area
  fractions + `showThirds` DEBUG modifier, existing `TitheAnimation.motion` and
  `TitheHaptics` extended (commit / gate-cross / hold-complete / money-confirm
  distinct events). `SlideToAct` ported/extended as SlideToCommit (keeps its
  VoiceOver custom-action pattern); HoldToConfirm, CountdownDial, FactCell,
  ProtoPill, SwipeDeck (built now, used by future slices) join it.
- **Dynamic Type contract**: display figures scale via `relativeTo:` down to a
  defined AX collapse (figure caps at layout-fitting size, eyebrows floor at
  11pt equivalent, fact cells wrap to two lines); every screen verified at AX5.
- **Gestures**: SlideToCommit claims horizontal drag with a high-priority
  gesture on screens with no back-swipe (covers); SwipeDeck reserves vertical
  for scroll.
- **Vocabulary completion** (member-facing "window" purge, this slice):
  Screen Time permission line → **"Tithe needs Screen Time access to protect
  your time."**; SessionComplete expired detail → **"The time closed. The gap
  carries forward."**¹ — ¹controller draft, founder may reword; pins updated.
- **Retired**: `tithe.session.timerStyle` toggle (CL-5); the old
  ActiveSessionView/ExitConfirmView/SessionSetupView bodies replaced (files
  reused, tests retargeted).

## 6. Imagery slots (new this slice)

`commitPathFuture` · `commitPathFitness` · `commitPathPhilanthropy` ·
`commitReviewGround` · `sessionCompleteGround` · `shieldPhotoGround` (behind the
setting). Bundled dev defaults = prototype images; `ImagerySlotTests` order pin
updated; pipeline candidate generation kicks off at spec approval; finals due at
the submission build (~Sept 12–18) — tracked as a dashboard gate.

## 7. Testing

Copy pins for every §4 string (verbatim, incl. banned-vocab tripwires extended to
the new surfaces); phase-machine table tests (full chain, kill-during-unlock,
fitness routing, gate refusals unchanged); component tests — slider curve
($10 floor/$200 cap/exp 2.2 monotonicity), SlideToCommit 72% threshold + snap-back,
HoldToConfirm 900ms ± release-reset, dial tick math (60 ticks, elapsed/remaining
opacity split), Live Activity survives `.earlyExitUnlock`/`.earlyExitPending`;
`TITHE_SESSION_PHASE` gains `earlyExitUnlock`; every screen walked on-simulator
with `showThirds`, screenshots to the founder against the matching prototype node
BEFORE merge; full gate + floors by execution.

## 8. Refusals

Never a second design system · never a shadow beyond the one sanctioned · never a
dollar figure on commitUnlock · never celebrate completion · never let the Live
Activity die while shields are up · never hardcode thirds pixels · never ship a
prototype mock string where live data exists · never touch the witness engine.
