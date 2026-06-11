# Expert Design Audit — Batch 1 Implementation Review

**Purpose:** verify the SwiftUI implementation of the batch-1 design reference ("Tithe — All
Screens") meets the bar before the system is extended to the undesigned tail screens.
**State under review:** branch `ui-ux-audit-polish` @ `a86e49f` (all 13 designed screens built,
build green). **Companion docs:** `DESIGN-REFERENCE-SPEC.md` (the extracted spec),
`ONBOARDING-COPY-V2-RECONCILIATION.md` (copy + flow rulings).

---

## How to review

- **Real device strongly preferred** over simulator — the three things most at risk (suede
  texture density, motion feel, haptics) don't read on a Mac screen. Build from Xcode, or
  simulator as fallback (booted, latest build installed).
- **Fresh install** per pass (delete app) so onboarding starts at Welcome.
- **Walk all three method branches** at "What Do You Value?" — Fitness, Future, Philanthropy.
  The Future path is longest (continues into the not-yet-reskinned KYC/Link screens — expected
  visual cliff, see Scope).
- **Re-walk twice with accessibility on:** (1) Reduce Motion, (2) largest Dynamic Type. Also
  worth one pass with Reduce Transparency (suede collapses to flat ground — intended).
- The Problem screen is **two tap-gated beats** — tap Continue once mid-screen.

## Scope

**IN:** Welcome · Problem (2 beats) · tagline · Reclaim · How it works · What Do You Value? ·
Path made concrete (×3 paths) · The deal (×3) · Algorithm Audit (intro → platforms → questions
→ commitments → "Noted.") · Permission (+ denied recovery) · Select apps (+ "Set." beat) ·
Your tithe (stake dial) · Sign-in (reachable on all paths after Select apps).

**UPDATE 2026-06-11 — the tail is now IN scope.** The suede system was formalized
(`TITHE-DESIGN-SYSTEM.md`) and extended to the entire tail: KYC, Link accounts, Connect
Health, Fitness goals, Notifications, Paywall (layout only — copy verbatim), Starting
schedule, Celebration. The visual cliff is gone; the full Welcome→Celebration flow is one
language. These extend-by-system screens have no designer artboards — grade them against
the design-system doc's patterns rather than canvas fidelity.

**OUT (still):** core loop, app shell / main-app surfaces, Launch screen (lockup pending).

---

## Known deviations & approximations (documented — don't burn time rediscovering)

| # | Area | What differs from the canvas | Why |
|---|------|------------------------------|-----|
| D1 | Suede texture | Noise layers are my pre-rendered seamless tiles, not the canvas's live SVG turbulence (baseFrequency .013/.9). Mottle scale/density may read differently. | SwiftUI has no turbulence primitive; live generation too costly. **Judgment wanted: does the texture read as intended?** |
| D2 | Audit responses | Vertical full-width pills instead of the design's horizontal 4-button segmented control | Segmented crushes at accessibility type sizes |
| D3 | Type metrics | Tracking converted em→pt per size; sub-1.0 line-heights (hero 0.98, stat 0.84) not reproducible in SwiftUI (lineSpacing floor = 0); `text-wrap: balance` unavailable | Platform limits — flag any line that reads loose |
| D4 | CTA pressed state | ~~scale-only press~~ **RESOLVED 2026-06-11:** `SuedePressStyle` — fill darkened 12% + scale .985, clipped to each CTA shape (suede, glass, Welcome, Apple pill) | — |
| D5 | Reveal motion | ~~easeOut approximation~~ **RESOLVED 2026-06-11:** `TitheAnimation.suedeEnter` = the canvas's exact `cubic-bezier(.2,.7,.2,1)` on all staggered reveals (Welcome, Problem, tagline, Sign-in) | — |
| D6 | Header chrome | ~~two-overlay chrome~~ **RESOLVED 2026-06-11:** suede screens use the design's inline header row — back chevron + progress bar on one line at the 22pt gutter; dark screens keep original chrome until reskinned | — |
| D7 | Progress values | **SKIPPED, by design:** the canvas's hand-tuned values (.5→.92) assume its 13-screen flow; our real flow continues past the stake screen (KYC/Link/Notifications/Paywall), so hand-tuning would make progress jump backward or cramp the tail. The computed monotonic values are correct for the shipped flow. | documented decision |
| D8 | Status bar | Hidden during onboarding (app-wide existing behavior) vs canvas mocks showing 9:41 chrome | Pre-existing decision; revisit if wanted |
| D9 | Photography | All four photo slots (Problem, tagline, Sign-in, Audit intro) are the designer's atmospheric placeholders, downscaled | Real photography pending (F6) |
| D10 | Launch screen | Not built — the lockup PNG wasn't in the design bundle | Asset needed from designer |
| D11 | Reclaim pills | Long-form app copy in leading-aligned pills vs the design's short centered pills | Copy ruling (CMO-approved long intents stay); design's short alternates in CMO queue |
| D12 | Welcome hero | Line wrapping differs from artboard (font rendering/width differences) | Expected cross-platform drift |

## Open decisions the audit can settle

1. **Suede texture density** (D1) — keep / regenerate tiles with different parameters / flatten.
2. **Path order** is now Fitness → Future → Philanthropy (founder ruling) — sanity-check the fork reads well in that order.
3. **Photography direction** for the four slots + the audit intro image.
4. **Lockup + official app icon** — assets needed; interim icon is the cream mark on espresso.
5. **Batch 2 scope** — designs for the tail screens (KYC → Ready, core loop, shell), or extend-by-system.
6. **Per-screen polish list** — anything from spacing to motion; file findings per screen against the inventory names in `SCREEN-INVENTORY.md`.

## FIRST AUDIT PASS — automated expert review (ui-ux-pro-max skill, 2026-06-11)

Ran the skill's CRITICAL rule set (a11y contrast, touch targets, reduced motion, Dynamic Type)
against the batch-1 build with computed WCAG ratios. **8 contrast failures + 7 sub-44pt text
links + fixed-height CTAs found and FIXED same-day:**

| Finding | Was | Now |
|---|---|---|
| ink45 micro/kicker/link text (11.5–13.5pt) | 2.69:1 ✗ | alpha .45→.65 → **4.71:1 ✓** (hierarchy via size/weight/case; mirrors dark-theme B1) |
| Bone CTA label on denim | 3.61:1 ✗ | denim #5C82A6→**#4E6E8D** → 4.76:1 ✓ |
| Welcome micro (rouge@50%) | 2.14:1 ✗ | espressoWarm → **10.6:1 ✓** |
| "Edit selection" rouge link (13.5pt) | 3.97:1 ✗ | rougeDark → **9.43:1 ✓** |
| Unselected radio stroke (ink28) | 1.79:1 ✗ | new `inkControl` (.55) → **3.54:1 ✓** |
| Progress track (.14) | 1.32:1 | bumped to .22; **documented exception** (the ink fill carrying the value passes at ~12:1) |
| 7 text links < 44pt (Skip ×2, Why this matters, Not now, Try again, Continue without blocking, Why SIWA, Edit selection) | ~20pt hit areas | **44pt min hit areas** |
| CTAs fixed-height (58/54/56) | clips at huge Dynamic Type | **minHeight** (suede, glass, Welcome, Apple pill) |

Verified passing (no change needed): ink70 body on both grounds (4.8–5.2), all headline pairs
(7.6–11.9), bone-on-rouge CTAs (4.55), photo-screen text over flat base (4.4–14.7), espresso on
cream/bone/skye fills (10–16), back chevron (3.08 UI), reduced-motion handling on every animated
screen, Dynamic Type `relativeTo` on every custom font token.

**REFRAMED 2026-06-11 (founder): the "expert" is the internal UI/UX tooling, not a person.**
The audit therefore runs as two tracks:
- **Track 1 — comprehensive tool audit (agent-driven):** the remaining rule categories beyond
  CRITICAL — style consistency, layout/spacing rhythm, typography, animation, forms/feedback,
  navigation — applied per-screen against the reskinned code and TITHE-DESIGN-SYSTEM.md.
- **Track 2 — founder on-device feel check (TestFlight v2.0(3)):** the judgments that need
  eyes + hands on hardware: ① suede texture density on OLED (D1) ② staggered-reveal motion
  feel (Welcome / Problem / tagline) ③ haptics across pills, dial ticks, CTAs ④ block-screen
  button behavior (shield-action handler's first real load) ⑤ stake-dial drag feel.
  Photography direction + composition taste remain founder/designer calls.

## SECOND AUDIT PASS — comprehensive design-quality review + fixes (2026-06-11)

Track 1 ran: an adversarial cross-screen review of all 24 reskinned screens against the
design system across the remaining rule dimensions (token discipline, layout rhythm,
typography, motion, forms/feedback, navigation). **7 HIGH + ~15 MEDIUM findings — ALL
HIGHs and nearly all MEDIUMs fixed same-day** (foundation inline + 4 parallel fix agents,
build green first try):

- **Chrome:** double progress bars on the audit step killed (chrome bar suppressed;
  internal bar kept); legacy cream bar no longer renders over the sign-in photo
- **Functional:** Paywall auto-advance now back-navigation-guarded (prevents
  Back-from-Celebration re-entering Starting Schedule → duplicate schedule writes)
- **Contrast:** Celebration stake summary rouge→rougeDark (final-screen small-text fix)
- **Component adoption:** SuedeInfoSheet on Screen7 (dark-sheet HIGH); AuditPill on
  Fitness config; SuedeRadioCard on Starting Schedule intake + Paywall plan cards;
  TitheSuedeCTA gains `isLoading:` — both hand-rolled loading CTAs retired (restoring
  9B's missing action haptic); Welcome CTA componentized
- **Tokens minted + adopted:** `suedeBody` (16), `suedeLink` (13.5 link tier),
  `suedeTitleHero` (32), `suedeQuestionTitle` (24), `stakeKnobBorder`
- **Motion:** every remaining bare `withAnimation`/`.animation` Reduce-Motion-gated
  (Screen7, container chrome, both progress bars); entrance-policy unified (suede
  screens appear instantly; photo/brand screens keep staggered reveals)
- **Rhythm:** KYC 88→96; 9B left-aligned, de-`\n`'d, bottom 60→38; Starting Schedule
  gutters 24→22 + footer→38 + double-haptic removed; Paywall headline gutter
- **Haptics:** audit question selection + Apple sign-in button + celebration `.success`
  added; vocabulary now uniform

**Verified-consistent record (from the same review):** suede chrome list exact; tracking
uniform across every token use; gutters 22/30/26/32 per spec; CTA kind mapping 100% per
spec table; Reduce Motion correct on all staggered reveals; error/loading language
identical across KYC + 9B; zero adaptive-token leaks on suede screens.

Remaining LOW/deferred: `configProgress` ramp feel (design's hand-tuned .5→.92 vs
computed — judgment call, documented as D7), raw `.easeInOut(0.65)` Problem crossfade
(matches design value, un-tokenized), skeleton pulse duration un-tokenized.

## How findings come back

Any format works (the intake pipeline normalizes), but per-screen notes tagged
**fix-now / fix-later / taste-call** triage fastest. Implementation turnaround on fix-now items
is typically same-day.
