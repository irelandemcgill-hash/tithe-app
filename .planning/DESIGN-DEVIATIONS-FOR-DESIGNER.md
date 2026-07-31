# Focus Home implementation — deviations from the imported design

**For the designer. Prepared 2026-07-26.** Source: Claude Design project `abf92f6c-36d1-42fc-90d0-843fa6a06544`, `Focus Home.dc.html`, option **4a "Dashboard — locked."**

The design imported cleanly and the structure held — reading order, module hierarchy, and the editorial voice all survived implementation intact. This document lists **only where the build departs from what was drawn**, and why. Nothing here was changed silently; every item is either an accessibility defect, a product-truth correction, a founder ruling, or an asset we could not obtain.

Grouped by whether it needs your decision or is already settled.

---

## A. Accessibility defects — changed on implementation, please absorb into the design system

These fail WCAG AA as drawn. Measured on the rendered screen (sRGB → linear → contrast ratio), against the locked `blue-50 #EEF6FD` ground (relative luminance 0.9118).

| # | Element | As drawn | Measured | Changed to | Now |
|---|---|---|---|---|---|
| A1 | **Muted text tier** (`espresso-400`) — carries the Shield subtitle and week caption | `#9C8A8A` | **3.00:1 FAIL** (needs 4.5) | `#766868` | **4.87:1 PASS** |
| A2 | **Week-bar "future" segments** (`bone-200`) — encode which days haven't elapsed | `#E7E6DC` | **1.15:1 FAIL** (needs 3:1, non-text UI) | strengthened | passes |
| A3 | **Chart redirect series** (`red-100`) — the series the card's own caption references | `#F7D9D5` | **1.21:1 FAIL** | strengthened | legible |

**On A1:** `#766868` is deliberately the *lightest* espresso-family value that clears 4.5:1 with margin. We did **not** jump to `espresso-600 #514040` (8.92:1) because that would collapse the visual distinction between the muted and secondary text tiers. The warm R>G=B cast of the original is preserved.

**On A2/A3:** these are non-text UI, so the bar is 3:1 rather than 4.5:1 — but at ~1.2:1 both were effectively invisible. A2 is the more serious of the two: an element that encodes *state* must be perceivable, and "future" days were indistinguishable from the card surface.

**Also noted:** `"Lock in →"` (`vibrantRed #D32929`) measures **4.67:1** — it passes, but with almost no margin. Left as drawn; flagging so it doesn't get lightened later.

## B. Product truth — the design describes a retired architecture

**B1. Money copy.** The design reads *"Your rate moves from checking to savings"* and, on the unlock screen, *"$25 is moving to savings."* This is the **Dwolla model**, which Tithe retired in July. Under the ratified self-transfer architecture the **member moves their own money and Tithe never touches it** — so the drawn copy is not merely off-voice, it is factually false and would be a compliance problem in a shipped build.

Corrected throughout to member-as-actor: **"You move it from your checking to your savings."** All accessibility labels and hints were written the same way from the start.

**B2. Tab 5 label.** Design says **"Settings"**; the app consolidated Settings into **"Profile"** some time ago. Changed.

## C. Founder rulings (settled — recorded so the design file can be updated)

| # | Item | Design drew | Ruled | Basis |
|---|---|---|---|---|
| C1 | Dashboard ground | `blue-50` + veil | **`blue-50` — design wins** | A/B rendered; founder chose it over the app's `skye`. Note: skye remains the brand color but is no longer the daily *ground*, so the other daily surfaces should follow blue-50 for coherence. |
| C2 | Espresso value | `#1E1515` | **`#1E1515` — design wins** | Adopted over the app's `#271B1B`. Pending promotion into the shipped token. |
| C3 | **Unlock ground** | full rouge `red-700 #8E1818` | **espresso `#1E1515` + cream focal** | A/B rendered. On rouge the amount is swamped and the screen reads as a system alarm; on espresso the cream amount becomes the focal by scale and the screen stays continuous with the dark session it interrupts. **Zero rouge on that screen now.** |

## D. Composition — one structural change, one open question

**D1. The unlock screen's vertical distribution (changed).** As drawn, two unbounded spacers split the slack evenly, producing **317pt of an 874pt screen (36%) in two dead voids** with the image row marooned between them. On a 6.3" phone it read as three disconnected events rather than one composition. Very likely an artifact of authoring at a shorter viewport, where those spacers resolve to a reasonable ~50pt.

Fixed by capping the spacers so surplus falls *below* the focal, lifting it toward the optical upper-middle. General rule we've adopted: **never let two unbounded spacers divide the same slack.**

**D2. The 3-up image row (open — founder deciding).** We built two versions and rendered both:
- **as drawn** — the 3-up photographic row, with real photography, void fixed
- **editorial** — no images: a masthead (wordmark + status + hairline rule), then the amount as the focal

The concern with the drawn version is *tone*: three lifestyle photographs at the moment a member is about to lose $25 read as aspirational rather than grave, and the floating row is much of what created the void. The editorial version is closer to the "private banking at midnight" register the brand is after. **Founder is judging on rendered pixels, not argument.**

## E. Asset gaps — blocking, need you

**E1. `--dash-veil` is still undelivered.** It's referenced by 4a but defined nowhere — not in the doc, not in any of the five token files, not in `styles.css`. We checked `assets/blue-gradient.png` on the assumption it might be the veil: **it is not.** It's a dark, saturated, defocused blue blur; washing it over the near-white ground would destroy it. It may have been authored as a background for one of the dark screens. **Please supply the veil, or confirm the derived soft-gradient stand-in.**

**E2. The design's photography could not be retrieved.** `still-life-blue.png`, `tennis-balls-trim.png`, and `coffee-silk-trim.png` all exceed the design API's **256 KiB per-file read cap** and come back truncated. We did not substitute stock imagery. Instead we used **founder-approved frames from Tithe's own brand archive**, selected for a calm daylight still-life register (deliberately avoiding the flash/fitness frames, which are tonally wrong for a consequence moment). **If the drawn photography is important, please export those three files directly.**

**E3. Other undefined tokens, still derived.** `--card-bg`, `--card-border`, `--card-blur`, `--card-shadow` are referenced by 4a but defined nowhere. Derivations are documented in the implementation spec §1 and need your ratification.

## F. Engineering additions the design did not specify

**F1. Dynamic Type.** The design carries fixed type sizes only. As implemented, **nothing scaled with the user's text size** — an automatic accessibility failure and an App Review risk. Every type token now carries `relativeTo:`; display numerals are *capped* rather than frozen; fixed heights near scalable text became minimums. Verified by rendering at an accessibility text size with nothing clipped.

**F2. Session-screen ground — RESOLVED 2026-07-27: the session stays DARK.** The design's `dInSession` is full-bleed `blue-50` (**light**). The shipped app renders the active session **dark** (`ActiveSessionView.swift:62` → `AppGradient.slate` → flat `deepEspresso`). We built it dark; the founder ruled on rendered pixels and confirmed dark.

The ruling was not a preference call. We built the light version properly — dimensionally identical, palette rebuilt for a light ground, not a background swap — and it surfaced a hard constraint the drawn screen does not survive:

> **The design's blue arc cannot ship on `blue-50`.** The dial encodes state twice: the arc is elapsed, the track is what remains. Both carry meaning, so WCAG 1.4.11 requires the track to clear 3:1 against the ground *and* the arc to clear 3:1 against the track — they are adjacent and mean different things. On espresso-800 that system has a window (the built proof sits at track alpha 36%: track 3.17:1, arc 3.25:1). On `blue-50` there is **no window for any blue**, searched across every track alpha from 4% to 88%:
>
> | Arc candidate | Result |
> |---|---|
> | babyBlue | no window — best simultaneous pair 1.23:1 / 2.74:1 |
> | blue-500 | solves only at track alpha ≥86% — a near-black ring on a near-white ground |
> | blue-700 | no window at any alpha (best 2.52 / 2.57) |
>
> The near-white ground is the cause: it forces the track dark to stay perceivable, and any blue dark enough to then separate from that track has stopped being blue. The only accessible light dial is **monochrome** — track espresso-800 @ 56% (`#79777B`, 4.06:1), arc espresso-800 (4.04:1 on track). That renders as a grey-and-black ring, which is what every system stopwatch looks like.

So the light ground costs the brand accent on the one screen a member stares at for 45 minutes. The dark ground keeps the baby-blue arc and butter numeral.

Secondary, and still true: the espresso unlock was chosen partly *for* continuity with a dark session, so light would have reopened the settled U2 decision.

Both builds are preserved for the record — `SessionProofs.swift` (host case `S`, dark, shipped direction) and `SessionGroundLightProof.swift` (host case `SL`, light, built only for this comparison). The contrast math is in the latter's header.

---

## What we did NOT change
The module order and reading order (it is the design's argument, and it works), the type scale and hierarchy, the hero card treatment, the milestone rule with its red left border, the glass-card language, the butter savings row, the tab-bar structure, and the editorial voice of the headlines. Where the design and the app's shipped tokens disagreed on something that was purely a matter of taste rather than accessibility or truth, **the design won.**
