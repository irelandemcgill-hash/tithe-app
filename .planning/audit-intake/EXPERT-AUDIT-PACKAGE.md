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

**OUT (no designs yet — do not grade):** KYC, Link accounts, Connect Health, Fitness goals,
Notifications, Paywall, Starting schedule, Ready/celebration, core loop, app shell. These are
batch-2 surfaces; the visual cliff after the stake screen is known.

---

## Known deviations & approximations (documented — don't burn time rediscovering)

| # | Area | What differs from the canvas | Why |
|---|------|------------------------------|-----|
| D1 | Suede texture | Noise layers are my pre-rendered seamless tiles, not the canvas's live SVG turbulence (baseFrequency .013/.9). Mottle scale/density may read differently. | SwiftUI has no turbulence primitive; live generation too costly. **Judgment wanted: does the texture read as intended?** |
| D2 | Audit responses | Vertical full-width pills instead of the design's horizontal 4-button segmented control | Segmented crushes at accessibility type sizes |
| D3 | Type metrics | Tracking converted em→pt per size; sub-1.0 line-heights (hero 0.98, stat 0.84) not reproducible in SwiftUI (lineSpacing floor = 0); `text-wrap: balance` unavailable | Platform limits — flag any line that reads loose |
| D4 | CTA pressed state | Scale .97 + opacity (existing app style) vs the design's darken-12% + inset shadow | Shared button style; can build the design's press if it matters |
| D5 | Reveal motion | Stagger delays match the spec; easing is `easeOut` vs the canvas's `cubic-bezier(.2,.7,.2,1)`; durations approximated | Close but not identical — judge feel on device |
| D6 | Header chrome | Back chevron + progress bar are a container overlay at fixed position, not the per-screen inline header row (design: back+bar row, pt 2/12 rhythm) | Architecture; positions approximate the design |
| D7 | Progress values | Computed from screen position, not the design's hand-tuned per-screen values (.5/.55/.6/.65/.7/.82/.88/.92) | Monotonic and close; can hand-tune if wanted |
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

## How findings come back

Any format works (the intake pipeline normalizes), but per-screen notes tagged
**fix-now / fix-later / taste-call** triage fastest. Implementation turnaround on fix-now items
is typically same-day.
