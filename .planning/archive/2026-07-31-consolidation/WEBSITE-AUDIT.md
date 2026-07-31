# Tithe Website — Design Feedback (prototype review)

*Working feedback doc for the design team, built frame-by-frame with Ireland. Bar: high / founder-taste. Scope: brand consistency · layout & UX · copy/voice (desktop). Grounded in the 2026 brand deck, the creative brief, and brand voice v2.*

Prototype: Figma "TITHE — Client" (desktop frames).
Legend: 🔴 must-fix · 🟠 should-fix · 🟢 keep/strength · ✅ agreed with Ireland · ⏳ open / pending decision.

---

## Frame 1 — Hero (wordmark, nav, tagline card)

### Layout / UX ✅ (agreed)
- 🟠 **No clear path to the app above the fold.** The only top action is the `HELLO@…` email; the "Take Your Tithe" CTA sits lower inside the hero card. Add a visible CTA in the hero/nav so a visitor who doesn't scroll has somewhere to go — and make the primary CTA persistent on scroll.
- 🟠 **Wordmark edge-bleed** (T…E clipped at both edges) reads intentional and bold — keep it, but confirm it holds at every viewport width (no accidental overflow/clipping on smaller screens).

### Copy / voice ✅ (agreed)
- 🔴 **Rename the SaaS-template nav.** `SOLUTION` and `FEATURES` are exactly the startup vocabulary the brand avoids. Move to editorial labels (e.g., *The Idea / How It Works / The App / Questions*).
- 🟠 **Tighten the hero tagline.** "*…always go somewhere worthy. For those who know what their attention is worth*" leans on "worthy/worth" twice and the mildly prescriptive "should." Align with the canonical v2 tagline: *"Your attention has a price. For once, you get to set it."*

### Brand ⏳ (raised — pending Ireland's call)
- **Wordmark inconsistency:** the hero "TITHE" is a *slab/bracketed serif*, while the 2026 deck and the site's own footer use the *geometric sans*. Recommend standardizing on the deck's sans everywhere.
- **T-loop icon absent from the hero** — consider bringing the icon+wordmark lockup up top, not just in the footer.

---

> Frames 2–10 below are my proposed feedback (not yet walked through with Ireland line-by-line). Frame 1's layout/copy items are the ones explicitly agreed so far.

## Frame 2 — Hero lower (tagline card + first CTA + icon porthole)

### Brand
- 🟢 Card-over-full-bleed-photo layering gives real depth — editorial, on-brand.
- 🟢 The T-loop icon appears in the cream circular "porthole" as a section transition — strong device, canonical mark.
- 🟢 `TAKE YOUR TITHE →` in baby blue: on-palette, on-voice naming, good arrow affordance.

### Layout / UX
- 🟠 **Card floats over the woman's torso** — the crop puts the card on a person's midsection; reads slightly awkward rather than composed. Re-check the photo crop / card placement.
- 🟠 **Two full viewports of hero before any substance** — watch the air-to-information ratio; a visitor scrolls a long way still only seeing mood + tagline.
- 🟠 **Card internal spacing** — large empty gap between tagline and CTA; tighten for composure.
- 🟠 Baby-blue CTA is **style #1 of three** for the same action — see "one CTA system" below.

### Copy / voice
- 🟠 The card **repeats the same tagline** as the top of the hero. Let the card carry a different beat (e.g., a one-line "what it is") so the two hero screens earn their length.

---

## Frame 3 — "The Solution" + "How it works" header

### Brand / type
- 🟢 Editorial split layout with the parenthetical `( The Solution )` label — sophisticated, on-brand.
- 🔴 **Type-system inconsistency:** hero wordmark is serif, section headings are sans; casing is mixed (Solution heading ALL CAPS vs "How it works" sentence case). Document one heading face + casing logic.

### Copy / voice
- 🟢 **Body copy is excellent and on-voice:** *"Before a session begins, you decide what your time is for. If focus holds, the session continues. If it breaks, the value moves somewhere you already chose: your savings, your health, or something you believe in."* ("value" is a smart umbrella for the non-money fitness case.)
- 🟠 Heading **"TITHE MAKES SURE YOU DO TOO"** reads as the back-half of a two-part line; out of context it's confusing/colloquial. Confirm the setup line and the phrasing.

### Layout / UX
- 🟠 "How it works" opens as three mood images + numbers — **form-over-function risk** if the steps don't teach the mechanic (resolved in Frame 4, where the step copy appears).

---

## Frame 4 — "How it works" steps 01–03 + repeated CTA

### Copy / voice
- 🟢 Strong, on-voice step names with real explanatory bodies: **01 Set Your Intention · 02 Hold the Line · 03 Redirect the Value.**
- 🟠 **Grammar (brand = standard grammar):** step 03 has a comma splice ("…profit from your attention, instead it moves…" → needs ";"/period). Step 02's "what you are resisting" is a touch abstract.

### Layout / UX
- 🟢 CTA repeats here (good for persistence).
- 🔴 **Two different primary-button styles** (charcoal bar here vs baby-blue bar in hero) for the same label. Standardize one primary-CTA treatment + hover/active states.
- 🟠 **Loose image→concept mapping** — beautiful photos, but the link to each step's meaning is tenuous (03 "Redirect the Value" = a luxury flatlay?). Tighten the logic or commit to "pure mood" deliberately.

---

## Frame 5 — "Worthy Habits" (red umbrellas)

### Brand
- 🟢 Stunning, on-palette photo (red + blue + cream in one frame) — peak "feel" pillar.

### Copy / voice
- 🟢 **Highlight copy:** *"…No streaks. No scores. Just a record of consistency that never resets and never punishes you for missing a day."* — perfectly on-philosophy (anti-gamification). And *"Tithe asks one question: what will you do with this time?"* is warm/intimate.

### Layout / UX
- 🟠 **Text-over-photo legibility:** cream text sits over varied red. Set a rule (always over a dark-enough region, or a subtle scrim) so it never drifts toward the bright sky/edges.
- 🟠 **Floating inset photo** (legs/red socks, lower-left) reads decorative and a little arbitrary — make it intentional, not filler.

---

## Frame 6 — Stats band + "The system behind the standard" (tabs)

### Copy / voice
- 🟢 Stats are specific + observational (`$71B` impulse purchases · `$754`/person/yr · `23 MIN` to refocus · `730 DAYS` phone time) — exactly the voice's "specific stat beats vague claim" instinct.
- 🔴 **No sources.** Uncited big numbers read as startup chest-thumping and are a credibility risk at this bar. Add small footnote citations.
- 🟠 Heading **"The system behind the standard"** — *which* standard? Slightly grand/abstract; consider a more concrete line.

### Layout / UX
- 🟢 SAVINGS / FITNESS / GIVING tabs — smart pattern to surface the three consequence types. Clean 4-up stats rhythm.
- 🟠 **Active-tab state is subtle** (underline only) — reinforce with weight/color, and make the tabs real, **keyboard-accessible** controls in the build (not hover-only art).

---

## Frame 7 — SAVINGS tab content: "Invest in yourself"

### Copy / voice
- 🟢 **Outstanding trust copy:** *"Your money never touches Tithe. It moves from one account you own to another, building the kind of consistency that compounds over time."* — exactly the me-to-me ACH + trust framing the money surface needs.
- 🟠 **"…through Plaid"** names a vendor that means nothing to the audience and lightly breaks the spell (brand avoids tech jargon). Consider "connect your accounts securely." *(Factually fine here — copy correctly doesn't say Plaid moves the money.)*

### Layout / UX
- 🟢 Photo (red velvet chair + rotary phone) carries the "presence/analog" motif from the brief/deck — nice through-line.
- 🟠 **Composition imbalance** — the left copy block is small/stranded under empty cream while the photo dominates. Give the copy more presence or tighten the asymmetry.

### Verify
- 🔎 **FITNESS / GIVING tab states not seen** (only SAVINGS rendered statically). Review their copy — especially charity/HealthKit accuracy.

---

## Frame 8 — "( IOS APP )" section

### Layout / UX
- 🔴 **The product is never shown** — two empty gray placeholders where app screenshots belong. Highest-priority content gap. Fill with real app screens, **exported in the new brand palette** (the app now matches the deck — don't ship old-palette screenshots here).
- ⏳ Whitespace judgment deferred until the screens are placed.

---

## Frame 9 — Invite card (blue satin) + FAQ start

### Copy / voice
- 🟢 **Superb invite-card copy:** *"You already have the standards. You already have the discipline. You just never had a system that respected your time the way you already do."* and *"ALL ARE INVITED. NOT ALL WILL STAY."* — on-voice, speaks to the aspiration layer; confident exclusivity (invite-only ethos).
- 🟠 **"standard(s)" is recurring** (here + "the system behind the standard"). Decide if it's deliberate brand vocabulary (then make it consistent) or trim the repetition.
- 🟠 **"(4) Can I provide a session?"** reads odd ("provide"? gift? pause?) — check that label/copy.

### Layout / UX + accuracy
- 🟢 Strong FAQ pattern + exactly the right trust/logistics questions (cost, money safety, data, sessions, Android, bank connection, international). Cost answer is accurate + clear-register. Numbered `(n)` motif + filled-vs-outline arrow signals expanded state.
- 🔴 **Verify the money/data FAQ answers are accurate + counsel-aligned** — "Is my money safe?" and "What data does Tithe access?" are *public claims* that must match reality (money never touches Tithe; Plaid/Dwolla; SSN-last-4) and the privacy/legal work.
- 🟠 Confirm accordion is keyboard-accessible with a defined open/close behavior.

---

## Frame 10 — Footer (+ FAQ 6–8)

### Brand
- 🔴 **Logotype inconsistency CONFIRMED:** footer uses the geometric **sans** "TITHE" + the T-loop icon (matches the deck); the **hero used a serif**. Lock the deck's sans everywhere; bring the icon+wordmark lockup up to the hero/nav, not just the footer.
- 🟢 Footer is on-brand: icon+wordmark lockup, tagline echo, email, **Instagram + Substack only** (perfect restraint; Substack ties the content pillar), `© 2026 TAKE YOUR TITHE LLC · NEW YORK`, Privacy + Terms links present.

### Layout / UX
- 🟠 **Third CTA treatment** — footer "Take Your Tithe" is a plain underlined text link (so blue bar / charcoal bar / text link = 3 styles for one action). Define one primary-CTA system.
- 🟠 Confirm Privacy/Terms point to **canonical URLs** (app-side audit flagged a ToS-URL inconsistency — keep the site consistent).

---

## Cross-frame themes / priorities (for the team brief)

### Must-fix
1. **Lock one wordmark** — hero serif ≠ footer/deck sans. Use the deck's geometric sans everywhere; bring the icon+wordmark lockup into the hero.
2. **Show the product** — fill the `( IOS APP )` placeholders with real app screenshots in the new brand palette.
3. **One CTA system** — single primary style + hover/active states, persistent on scroll, with a confirmed destination (App Store / waitlist).
4. **Substantiate public claims** — source the stats; make the FAQ money/data answers accurate + counsel-aligned.

### Should-fix
5. **Type system** — document one heading face + casing logic (kill the stray serif; resolve ALL-CAPS vs sentence case).
6. **Copy polish** — editorial nav labels (not SOLUTION/FEATURES); align + de-duplicate the tagline; fix the step-03 comma splice; check "Can I provide a session?"; reconsider naming "Plaid"; decide if "the standard(s)" is deliberate vocabulary.
7. **Text-over-photo legibility** — scrim/safe-zone rule so cream text never sits over bright photo regions.

### Verify / open
- **FITNESS / GIVING** tab states (only SAVINGS seen statically).
- The two-part **Solution** heading ("…YOU DO TOO") setup line.
- **Wordmark decision** (Frame 1 ⏳) — pending Ireland.

### Protect (genuine strengths)
- Photography + palette (red/blue/cream, tactile, editorial — Reformation/Rhode energy).
- The long-form copy: Solution body, Worthy Habits, "Invest in yourself" trust framing, the invite card.
- FAQ coverage, footer lockup, IG + Substack restraint.

### Biggest gap
- **No mobile/responsive design.** This is the marketing site for an iOS app — most visitors are on phones. Request **mobile-first frames** (375 / 390).
