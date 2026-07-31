# Site design direction — what Origin and Duna actually do

**2026-07-27.** Extracted from the live sites, not impressions. Both are exactly the tier the founder is aiming at, and they reach it by *opposite* routes — which is what makes the comparison useful.

---

## The two systems, measured

| | **Origin** (useorigin.com) | **Duna** (duna.com) |
|---|---|---|
| Display face | Lyon Display — **serif**, weight **300**, italic emphasis | GT America — **grotesk**, weight **400** |
| Display size | 40–55px | **72–80px**, letter-spacing **-4.32px** (-0.06em) |
| Body face | Suisse Intl | GT America (same family, heavier weight) |
| Utility face | **Roboto Mono**, tracked caps | same family, small sizes |
| Type roles | **three** (serif / grotesk / mono) | **one** family, differentiated by weight + size |
| Size scale | 10, 12, 14, 16 **… 38, 40, 55** | 12,14,16,17,18,20,24,32,40,44,72,80 |
| Page ground | dark, photographic | **white** |
| Hero | full-bleed sky photograph, dark gradient | full-bleed painterly illustration **fading to white** |
| Social proof | Forbes / Fast Company laurels, in-hero | "Duna raises $35mn Series A" ribbon above the h1 |
| CTA | single translucent pill | single black pill |
| Doc height | 14,772px | 9,730px |

---

## What they share — these are the invariants

1. **The hero image is owned and specific.** A commissioned illustration or an art-directed photograph. Never stock, never abstract gradient filler.
2. **Display type is LIGHT and LARGE with negative tracking.** Origin: serif at weight 300. Duna: grotesk at weight 400 and −0.06em. Neither uses bold. This is the single most reliable premium signal in current web design — heavy display weight reads as SaaS, light-and-large reads as luxury.
3. **The page ground is neutral or the image itself.** White, or dark, or the photograph. Never a saturated mid-tone.
4. **Colour comes from the imagery, not the chrome.** The UI is near-monochrome; the picture supplies every hue.
5. **One high-contrast CTA.** A single pill. No competing buttons.
6. **Social proof sits in the first screen** — awards or a funding line, stated flatly.
7. **One idea per screen, with real emptiness around it.**
8. **Utility text is small tracked caps** — labels, eyebrows, buttons.

## Where they deliberately differ

- **Type-role count.** Origin runs three families and gets editorial richness. Duna runs one and gets severity. Both work; mixing halfway is what looks amateur.
- **Origin's size scale has a hole in it** — 16px then nothing until 38px. That void is intentional: utility sizes and display sizes, with no mushy middle. Duna instead runs a full continuous scale. Origin's approach is the more distinctive.

---

## How Tithe compares right now

**Already right:**
- Hero is an owned, art-directed photograph (as of tonight) ✓
- Single strong CTA ✓
- Utility text in tracked caps ✓
- Neue Haas + Futura is a real pairing, not a default stack ✓

**The gap — one thing dominates:**

> **The sky-blue page ground (`#A8C8E6`) is the main reason the site reads template rather than premium.**

Neither reference uses a saturated mid-tone as the page background, and for a concrete reason: a mid-tone ground fights every piece of text placed on it. That is not an aesthetic opinion — it is exactly the defect measured last night. Cream on that blue was **1.71:1**; twelve elements were effectively invisible. On white or on espresso, that failure is impossible.

The blue is also doing brand work it does not need to do. The lamb photograph already carries a blue (the Mary Jane) and the CTA button picks it up. **Skye can stay the accent and stop being the ground.**

**Secondary gaps:**
- Display type is **Bold uppercase**. Both references use light weight. Tithe's headline at weight 400–500 with tighter tracking would gain a great deal and lose nothing.
- No social proof anywhere in the first screen.
- Three unsourced statistics where a funding/award line would do more work.

---

## Recommended changes, ranked by impact-per-risk

| # | Change | Risk | Founder call? |
|---|---|---|---|
| **1** | **Page ground: sky-blue → warm white or bone.** Skye becomes accent only. | medium — site-wide visual change | **YES — this is the big one** |
| **2** | Display headline: Bold → Medium/Regular, tighten tracking to ~-0.03em | low, reversible CSS | recommended |
| **3** | Add a proof line in the first screen (App Store launch date, or a real credential) | low | needs a true claim |
| **4** | Replace the 11 template stock images with the 5 unused brand photographs | low, mechanical | needs pairings |
| **5** | Open up vertical rhythm between sections | low | — |
| **6** | Cut the mid-range type sizes; widen the gap between utility and display | low | — |

**#1 is the decision that matters.** Everything else is refinement on top of it. It is also the change I will not make unilaterally: it alters the entire site's character and the blue is a brand colour, so it is a founder call rather than an engineering one.

**Worth knowing:** if the ground goes white or bone, the contrast override shipped last night (`.hiw-title` etc. forced to espresso) becomes unnecessary but harmless — espresso on white is ~16:1. Nothing breaks. If the ground goes white, we should re-audit the whole page rather than assume.
