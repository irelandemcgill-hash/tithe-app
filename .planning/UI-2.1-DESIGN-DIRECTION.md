# Tithe 2.1 — Design Direction (luxury-hospitality pass)

**Author: acting design lead / iOS. 2026-07-24.** Grounded in `06_brand_identity_spec.md`, the shipped `TitheDesignSystem.swift`, and `11_imagery_system.md`. Judged screen-by-screen against an Apple-reviewer bar: excellence, brand continuity, consistency. Supersedes the wordmark/palette notes in `UI-2.1-STAGING.md` where they differ (two corrections logged below).

> **The comps are bones.** In several places they are *behind* the shipped system (cream grounds the founder already retired; the old Dwolla money model; generic stock photography instead of the Tithe imagery world). This pass pulls them up to the system we own and pushes four moves further.

---

## 1. The thesis, translated to an interface

Tithe's world is **a permanent luxury-hotel weekend where the phones were checked at the front desk.** The app is the front desk. Opening it should feel like arriving somewhere calm and expensive — not launching a productivity tool.

Luxury hospitality is three behaviors, and each has a UI translation:

- **Anticipation** → the app has already thought ahead. Calendar-aware sessions, pre-committed stakes chosen "when you were at your clearest," destinations set in advance. The concierge knows your name before you reach the desk.
- **Restraint** → it never performs. No badges, no confetti, no streaks, no points, no celebration. A fulfilled obligation **recedes** (the shipped `settled` token is warm taupe, never green — "green celebrates; a closed chapter is not a win"). The number "42 hours reclaimed" is a quiet statement of fact, like a private-bank balance, not a trophy.
- **Discretion** → it protects you. Faces are obscured in imagery (the archetype law), money is handled with grave calm, copy is declarative and unhurried. Nothing shouts.

**The one-line test for every screen:** *would this feel at home in the lobby of a hotel that costs $1,200 a night, or does it feel like an app trying to get me to come back?* If the latter, it fails.

---

## 2. Open + Headspace — what to take, what to refuse

*(Mobbin is login-gated; I couldn't pull the boards directly. This is distilled from working knowledge of both apps — verify specific frames against the links when building.)*

| Reference | TAKE | REFUSE |
|---|---|---|
| **Open** (breathwork — the restraint north star) | One idea per screen; type *is* the composition; enormous negative space. Motion as **breath** — slow, continuous, ambient (the hold-to-begin, the progress ring). Gesture as ritual (hold / slide as deliberate commitment). No score, no numbers-as-competition. | Almost nothing — Open is closest to Tithe's soul. Its only risk is *coldness*; Tithe stays warm via photography and voice. |
| **Headspace** (the pacing & warmth reference) | Onboarding **pacing**: one emotional beat per screen, a clear arc, a warm subline under a big quiet headline. Generous vertical rhythm — content never crammed. Calm progress **rings**, not bars. Beautifully composed empty states. | The mascot/illustration playfulness, the **streaks, buddies, and journey-map gamification**, the confetti. Tithe is adult, not friendly-cartoon. Take Headspace's *pre-account calm*; drop its game entirely. |

The synthesis: **Open's restraint, Headspace's pacing, Tithe's photographic world.** That triangulation is the whole aesthetic.

---

## 3. Cross-cutting laws (grounded in the shipped tokens)

1. **Grounds: skye (daily) + espresso (ritual/session) only.** Cream is retired as a ground — this is already law in code (`TitheColors.background` comment, founder ruling 2026-07-19). Every cream screen in the comps → espresso. This *is* the founder's "light browns → espresso, otherwise skye" instruction, and it was already half-shipped.
2. **Rouge is an accent, never a ground.** `#D32929` fails AA as text on skye; the system uses `rougeDark` for legible red and keeps rouge "as a FILL/large-graphic token." A full-bleed rouge screen reads as alarm, not luxury. **The consequence/redirect moment lives on espresso with rouge as the single accent** (the amount, the confirm control, one hairline). Correction to `UI-2.1-STAGING.md`, which kept a rouge ground.
3. **The wordmark is geometric sans + the T-loop icon** — from the exported set (`imagery/Logos/`), never a serif, never the text "TITHE" placeholder the comps use. Small T-loop as the in-app watermark; the full sans lockup for brand moments. Correction to `UI-2.1-STAGING.md`, which said "serif wordmark."
4. **Type carries authority through scale + air.** Display tier (Neue Haas Bold) for big quiet numbers and headlines; text tier for body. The felt-cost amount at the consequence moment is **large and calm** (the Suede ramp already defines 92pt for exactly this), set like a bank statement, not a small anxious figure. Body never < 16px (shipped floor).
5. **Motion is breath.** Use the shipped `TitheAnimation` tokens — entrances slow (`entrance` 0.6 easeOut), springs *gentle*, `reduceMotion` honored everywhere. Nothing bounces. The hold-to-begin and the progress ring are the two signature ambient motions. **No confetti or celebratory motion exists anywhere in this app.**
6. **Materiality over ornament.** Hairline dividers (`0.5`), card radius 16, pill CTAs, shadows tinted to espresso at low alpha (never black gloss). Glass/blur only where it earns depth (an inner border), not as a default skin.
7. **Iconography: SF Symbols, one weight family, no emoji** (already tokenized: `iconHero` ultraLight, `iconInline`, `iconChevron`). Consistency here is what an Apple reviewer scans for first.
8. **Imagery is the biggest luxury lever, and the comps waste it.** They use generic editorial stock (a handbag, a tennis court). Tithe owns a specific photographic world with a kill-criterion twist test, film grain, obscured faces, and the lamb appearing **exactly once in-product.** Replacing stock with the real Tithe imagery frames (the app-set already exists: welcome, shield-on-a-silver-tray, paywall-bellhop-cart, session-breakfast-beside-a-face-down-phone) is the single largest jump to luxury available. Every full-bleed frame includes a person or a hand (the presence rule).
9. **Anti-gamification is a hard law, not a preference.** No streaks (ruled out, #95), no badges, no points, no leaderboards, no confetti, no green "win" states. Progress is calm and private. This is the line between Tithe and every focus app it competes with — hold it on every screen.

---

## 4. Screen-by-screen (the Apple-reviewer pass)

### A. Onboarding
The comps' 5-panel manifesto (editorial photo + progressive bolded statements) is the **strongest thing in the set** and closest to Open. Keep the structure; three moves elevate it:
- **Real imagery, faces obscured.** Swap the generic handbag stock for a Tithe app-set frame (hand hanging the Do-Not-Disturb card is the canonical welcome). One frame, held across the sequence, copy revealing over it. The archetype law (no clear frontal face) is both on-brand and more inclusive.
- **Contrast scrim.** White display type over photography needs a bottom-up espresso gradient to hold ≥4.5:1 — several panels currently float text over busy mid-tones. This is an Apple-reviewer reject if unfixed.
- **The setup flow (choose apps → path → rate/goal → priming) moves to the shipped Suede treatment** (textured powder-blue grounds, not the comps' cream). It already exists in code; the comps diverged from it. One idea per screen, `onboardingHorizontal` 40 margins, big Suede headline + warm subline.
- **Fixes folded in:** path-select "Future / Philanthropy / **Philanthropy**" → **Fitness**; fitness "Active Minutes 20" → respect the **30-min floor**; all money copy → self-transfer (§5 of the staging doc).

### B. Dashboard (the daily retention surface — gets the most scrutiny)
Skye ground (resolved). The comp stacks a lot; luxury wants **more air and a clearer hierarchy**.
- **"42 hours reclaimed" is the hero, and it must read as a private statement, not a scoreboard.** Big display number, generous space above and below, the projection line ("Ten hours back. Twelve days worthy of attention") as a quiet subline. Kill the placeholder "subtitle text goes here."
- **One primary action.** The concierge offers one thing: *begin a session.* The "Lock in / Stay Focused" CTA is the single primary; everything else (carried-forward steps, the completion-vs-redirect chart) is secondary and visually subordinate. The comp gives several elements equal weight — resolve the hierarchy.
- **The chart is data, not decoration** — hairline grid, one skye series, an emphasized endpoint; no heavy card chrome. It must look like part of the system, not a widget dropped in.
- **Empty state ("00 hours reclaimed / your first session starts the count")** is a chance for the Headspace-grade composed empty state + the one permitted lamb, if this is its home. Calm, inviting, never nagging.
- **Active-session card ("Deep Work / 18:42")**: the dial is the ambient-motion signature (Open). Prefer the espresso/photographic variant over the flat skye one — the session is the app's dark ritual moment.

### C. Active session + Shield
Always-dark (shipped `immersive` tokens — espressoDeepest). This is correct; keep it.
- **Shield** (the intercept when a blocked app is opened): espresso ground, T-loop watermark, one quote from the locked pool, "Stay Focused" primary / "Unlock Options" quiet secondary. The comps are close. Make the quote the hero with real air around it (Open-style), and the imagery, if any, is the shield-on-a-silver-tray app-set frame — the phone *presented*, not alarming.
- Haptic: `.tap` is barely there on Stay Focused; the weight is reserved for the consequence. (Already in the semantic haptic vocabulary — honor it.)

### D. The consequence — redirect → settlement (the brand's defining moment)
This is where luxury is won or lost, and where the comps are most wrong (old money model + full-rouge alarm ground).
- **Ground: espresso, not rouge.** Rouge is the single accent — the amount and the confirm control. Grave and quiet.
- **The amount is large and calm** (Suede 92pt), set like a statement. "$25" (respect the $10 floor; the comps' "$2" is below it).
- **The interaction is member-executed** (self-transfer): "Move your rate from your checking to your savings, then confirm here." Primary **[Open my bank]** (opens the bank app to home — cannot pre-fill). The slide-to-confirm gesture survives, but as **attestation** ("slide to confirm you moved it"), not authorization. This gesture-as-ritual is pure Open, and it fits Tithe perfectly.
- **Settlement recedes.** "On its way → It landed" and the pending/unverified states use the `settled` taupe, never green, never a checkmark celebration. "Logged — no fee, nothing owed to us" (never "you owe Tithe"). A closed chapter, closed quietly.
- Accessibility: the slide gate needs a VoiceOver-operable alternative and a ≥44pt target (preserve the shipped A5 consequence-VoiceOver work).

### E. Clarity (the Audit + Goals + Patterns)
The Audit ritual (Beat 1 Diagnosis → 2 Evaluation → 3 Redirection) is a genuinely elegant flow. Cream → **espresso** (it's a reflective, set-apart ritual — espresso suits it better than the daily skye anyway). Goals + Patterns home → skye (daily surface).
- Patterns ("your attention moves in the late afternoon," "Instagram is 60% of your redirect attempts") is the app's most *hospitable* feature — it notices things about you the way a good concierge does. Keep it observational and calm; never rank, never score.
- Real imagery in the audit intro (obscured face), not stock.

### F. Schedule
Skye, calendar-based — this is the one place a calendar treatment is *correct* (it's literally the schedule). Fix the placeholder year (2025 → 2026). The day-view timeline is strong; keep it restrained (hairlines, one accent for active blocks).

### G. Community (must-fix — breaks locked brand law)
- **Remove the like/heart** (Decision #19: no likes, no leaderboard, no profiles). A heart is the single most anti-Tithe control possible — it's the attention economy in miniature.
- **Remove the calendar week-strip** (your standing note: Community is not a calendar — that's the Schedule tab). Replace lorem ipsum + "Coming Soon" with the real seeded editorial feed (8 pieces exist, feed-only, already built server-side).
- What Community *is*: quiet editorial + the honest aggregate "N practicing this week." Presence, not performance. "You'll never see what someone else is doing — only that they showed up."

### H. Profile
Skye, single-scroll (correct, matches the consolidation). Two corrections:
- **"Switching to Future requires identity verification"** → deleted. KYC was eliminated in the self-transfer pivot; the line is *false*, not just off-brand.
- Tab bar "Settings" → **"Profile"**; amounts → $10 floor.
- **Dark mode + 4 accent themes** (Blue/Green/Purple/Orange): this is net-new scope and currently gated (#98). Recommend **holding accent-theming for 2.1** — four themes dilutes the brand's disciplined palette (a luxury brand does not offer four accent colors; it has one point of view). Dark mode yes eventually; four themes, no.

### I. Paywall
The strongest-converting screen in the set and nearly ready. Editorial photo + "Your attention is still worth something," Monthly/Annual with annual = 4 months free — matches live pricing. Real imagery (obscured face), contrast scrim, and the no-free-tier framing as "the first real stake" (from the narrative). Keep the calm; a paywall that doesn't beg is itself a luxury signal.

---

## 5. The three moves that matter most (if energy is limited)
1. **Swap stock photography for the real Tithe imagery world.** Biggest luxury jump, lowest logic risk. The app-set frames already exist.
2. **Re-ground the consequence moment: espresso + rouge accent + large calm amount + self-transfer copy.** This is the brand's defining screen; the comp has it as a red alarm describing the wrong product.
3. **Hold the anti-gamification line everywhere** — settled recedes, no green wins, no badges, the numbers stay private-statement. This is the difference the founder is asking for in one sentence: luxury hospitality, not a gamified app.

## Decisions this still needs from the founder
- **Accent themes**: my recommendation is one palette, no four-way theme picker (hold for 2.1+). Confirm.
- **The lamb's single in-product home**: empty-state dashboard vs. a completion moment. One place only.
- **Rouge**: confirmed as accent-only (not a ground) — flagging since it revises the earlier staging note.

## Clock
This is the 2.1 direction and it is clock-safe as a **spec** — no launch-build code changes. The SwiftUI build still rides the post-Aug-1 lane. Handing §4 + §5 to Daniel now means the next Figma pass is drawn against the real system instead of inheriting the comps' errors.
