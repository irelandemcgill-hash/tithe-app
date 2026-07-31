# Website handoff — Webflow → Canva

**Prepared 2026-07-30** for the `tithe-website` agent. Everything needed to rebuild takeyourtithe.com without repeating work already paid for.

---

## 1. Migration constraints — smaller than first assessed

Two apex paths are load-bearing for the iOS app. Everything else lives on a different host.

| Host | Paths | Migration impact |
|---|---|---|
| **`takeyourtithe.com`** (apex) | `/privacy`, `/terms` | **Canva must serve pages at exactly these slugs.** Linked from `LegalConsentView`, `PrivacyPolicyView`, `TermsOfServiceView`, and followed by App Review. |
| **`app.takeyourtithe.com`** | `/oauth` (Plaid OAuth redirect), `/invite/{token}`, `/.well-known/apple-app-site-association` | **Not affected by the marketing migration.** Separate host (Firebase). Leave it alone. |

Verified 2026-07-30 by reading the source, after an earlier note in this file wrongly placed the
Plaid OAuth redirect on the apex — a `sed` in the audit had stripped the `app.` prefix. The
redirect is `https://app.takeyourtithe.com/oauth` (`PlaidConfiguration.swift:23`), a Universal
Link, and it does not touch the marketing site.

**So the apex constraint is small: ship `/privacy` and `/terms` at those exact paths.**

**Timing:** App Store submission Aug 1, launch Aug 10. Avoid DNS changes mid-review.

**Also:** grab any Webflow **form submissions** before decommissioning — signups read 0 at last
check, but that data does not migrate itself.

### There is a THIRD site surface, not just Webflow

An earlier hand-built static site for takeyourtithe.com still exists on disk at
`~/Desktop/Tithe/site/` (the strategy repo, branch `main`), with a Netlify config, its own
waitlist wired to **Netlify Forms**, and its own `privacy.html`. There is no `state.json` in
`~/Desktop/Tithe/.netlify/`, so no linked site ID is recorded locally and its deploy status is
**unverified**.

Before the wind-down, confirm all three of these — a stale actor here can take the domain or
swallow signups silently:

1. **Netlify** — does a site exist, does it hold a DNS record or a branch/deploy alias on
   takeyourtithe.com, and are there **Netlify Forms submissions** for `waitlist`? Forms email
   notifications were configured to `hello@takeyourtithe.com`, so signups may have been landing
   there rather than in Webflow. Export before deleting.
2. **Webflow** — form submissions, then decommission.
3. **DNS registrar** — whatever actually holds the apex A/CNAME today. Only one of these three
   can win; know which before pointing anything at Canva.

Note the slug difference: that static site serves **`/privacy.html`**, while the app links
**`/privacy`** with no extension. Canva must serve the extensionless slugs.

---

## 2. Live site content (as published, corrected)

### Hero
> YOUR ATTENTION HAS A PRICE.
> FOR ONCE, YOU GET TO SET IT.
> A commitment device for your attention. For iPhone. Arriving in August.
> **TAKE YOUR TITHE**

### The Problem
> THE WORLD PROFITS FROM YOUR ATTENTION EVERY DAY
>
> Your attention is your currency. Every platform on your phone already knows that.
>
> Every hour spent scrolling, switching, drifting between platforms is an hour that went somewhere. It was not wasted. It was spent. On someone else's terms.
>
> The problem was never distraction. The problem is that your attention keeps going somewhere you never chose.

### The Solution
> TITHE MAKES SURE YOU DO TOO
>
> Before a session begins, you decide what your time is for. If focus holds, the session continues.
>
> If it breaks, the value moves somewhere you already chose: your savings, your health, or something you believe in.

### How It Works
1. **SET YOUR INTENTION** — You decide where your attention goes before anything else does. What your time is for. Where the value moves if focus breaks. The intention is set before the session begins.
2. **HOLD THE LINE** — Tithe protects your time from the apps that take more than they give. It runs quietly in the background. You never have to think about what you are resisting.
3. **REDIRECT THE VALUE** — If the session breaks, the value doesn't disappear into another hour built to profit from your attention. Instead it moves toward your savings, your fitness, your goals.

### The App
- **( 01 ) CALENDAR-AWARE SESSIONS** — Your schedule already reflects your priorities. Tithe reads your calendar and builds sessions around the hours that matter most, so the structure is already there before you open the app.
- **( 02 ) COMMUNITY** — ⚠️ see §4, this description is disputed
- **( 03 ) WORTHY HABITS** — ⚠️ see §4, feature was folded into Clarity

### The three destinations — CORRECTED COPY (do not revert)
**Savings — "Invest in yourself"**
> Connect your checking and savings accounts through Plaid. Set your rate. When a session breaks early, **you move that amount** from your checking to your savings. Your money never touches Tithe. It goes from one account you own to another, building the kind of consistency that compounds over time.

**Fitness — "Commit to your body"**
> Connect Apple Health and choose your metric: steps, calories, or active minutes. Set your threshold. When a session breaks early, you owe yourself that number. Tithe tracks your progress in the background and only during active sessions. The goal is yours to define, Tithe just holds you to it.

**Giving — "Support what matters"**
> Choose a cause you believe in through Every.org. When a session breaks early, your set donation amount goes directly to that cause. Your attention was going to be spent somewhere. Now it funds something worthy.

### CTA
> For Those Who Know What Their Attention Is Worth ⚠️ *(stale — see §4)*
> **ALL ARE INVITED. NOT ALL WILL STAY.**
> You already have the standards. You already have the discipline. You just never had a system that respected your time the way you already do, until now.
> Tithe arrives in August. Leave your email and be first.

### FAQ (8 questions — corrected ones marked)
- **What does Tithe cost?** — Free for fourteen days. Full access. No commitment. After that, $9.99 per month or $79.99 per year. The annual plan works out to four months free.
- **Is my money safe?** ✅ CORRECTED — *Tithe never holds your money. You move it yourself, from your checking account to your savings account. Your funds never pass through us, and we never see your credentials.*
- **What data does Tithe access?** ✅ CORRECTED — *Only what it needs to run your session. The apps you selected, your calendar if you opt in, and the fitness metric you chose. We never sell your data, and we never share it with advertisers.*
- **Can I override a session?** — Yes. You can always exit early. Tithe does not trap you. But if you leave, the value redirects where you already decided it should.
- **What happens if I cancel?** — Your session history stays on your device. No data is deleted. You can resubscribe anytime and pick up where you left off.
- **Is Tithe available on Android?** — Not yet. iPhone only.
- **Do I have to connect a bank account?** — No. Linking your bank is one of three redirect paths. You can also redirect value toward fitness goals or a cause you believe in.
- **Is Tithe available outside the United States?** — Not at this time. US only.

### Footer
> Your attention should always go somewhere worthy.
> hello@takeyourtithe.com · Instagram
> © 2026 TAKE YOUR TITHE LLC · NEW YORK
> PRIVACY POLICY · TERMS OF SERVICE

---

## 3. `/join` waitlist page — in good shape, port as-is

Zero contrast failures. Copy is founder-approved:

> Leave your email. We will write you once, the day Tithe opens.
> **ALL ARE INVITED. NOT ALL WILL STAY.**
> **YOUR ATTENTION IS CAPITAL. THE QUESTION IS WHO IT'S FUNDING.**
> Right now it funds platforms built to keep you scrolling. Tithe was built so it could fund you instead.
> You set the price before a session begins, while you are at your clearest, not your weakest.
> Every session you hold is attention you have reclaimed. Step away early and it still does not go back to the feed. It goes where you sent it: your future…

SEO title: *Join Tithe*. Description: *Tithe is a commitment device for your attention, arriving on iOS in August. Leave your email and we will write you once, the day it opens.*

⚠️ **Waitlist signups were 0 as of the last check.** Confirm whether any submissions exist in Webflow's form data before decommissioning — that data does not migrate itself.

---

## 4. Open founder decisions (unresolved, do not guess)

1. **Community.** Records conflict: task #104 says "feed-only per Decision #19"; the YC draft says "no feed, no profiles, nothing user-generated." Site currently says "Not a feed." **One sentence from the founder settles it.**
2. **Worthy Habits.** Presented as a standalone feature; folded into Clarity (task #79). Needs a public name or removal.
3. **Three unsourced stats** — `$71B` (impulse purchases from social), `23MIN` (refocus after interruption), `730DAYS` (phone time this decade). Source or cut.
4. **Stale CTA headline** — "For Those Who Know What Their Attention Is Worth" was replaced in-app on 2026-07-30 for repetition. In-app replacement: *"For those who notice their attention slipping."*

---

## 5. Imagery

**Real brand assets in the Webflow library** (download before decommissioning):
`Lamb Blue Dress.png` · `Tithe Hotel Shot.png` · `burl and tiger.png` · `1 copy.png` · `2 copy.png` · `9.png` · `LOGO-05.png` · `logo-letter.svg` · `footer-logo.svg`

Newer uploads seen live: `tithe-lamb-hero`, plus a swapped background on The App section.

**Template stock still on the page — do not carry over:**
`figures1/2/3.avif` · `promo-img1/2.avif` · `adv-img1/2/3.avif` · `card-3-img.avif` · `img-1.avif` · `img-2.avif` · `full-img.avif` · `full-img2.avif`

**Recommendation:** most of the small decorative slots should be **removed**, not replaced. Small stock-ish photos are most of what makes a page read as a template.

> **Layout lives in `WEBSITE-BUILD-SPEC.md`.** This document is the content of record — copy,
> FAQs, claims, assets, open decisions. The build spec is the structure: bands, type scale,
> tracking, and which asset goes in which slot. Read both before building.

**Already prepped and on disk — use these before re-downloading anything from Webflow.**
`~/Desktop/Tithe/site/assets/img/` holds the brand photography already exported at multiple
widths, plus vector marks:

- Hero: `hero-lamb-900.jpg` · `hero-lamb-1400.jpg` · `hero-lamb-1920.jpg`
- How-It-Works trio: `card-intention-` · `card-holdline-` · `card-redirect-` (each at 640 and 960)
- Marks: `wordmark.svg` · `icon.svg` · `favicon.svg` · `apple-touch-icon.png`
- Social: `og-card.jpg` (1200×630, already sized)

Alt text for each is written and accessibility-checked in `~/Desktop/Tithe/site/index.html` —
reuse it rather than rewriting.

**Fonts:** Neue Haas Display (Bold / Medium / Roman) + Futura Cyrillic Book — all in the Webflow
asset library as TTFs. *(The static site in `~/Desktop/Tithe/site/assets/fonts/` ships Figtree +
Inter instead. That was a substitution, not the brand stack — do not carry it into Canva.)*

**Brand colors:** espresso `#1E1515` · sky blue ground `#A8C8E6` · cream `#FFFDF3`

---

## 6. Mistakes already made and paid for — do not repeat

1. **Cream text on the sky-blue ground measured 1.71:1.** Twelve elements, including a 127px headline, were effectively invisible. Espresso `#1E1515` on `#A8C8E6` is 10.29:1. **Compute contrast; never eyeball it.**
2. **A publish took a staged password-protection setting live** — every page 401'd while the domain was linked from a submitted YC application. Check publishing settings before any publish.
3. **Disabling that protection did nothing until a further publish.** Settings apply at publish time.
4. **Swapping an image by replacing the element dropped its classes** (`how-it-works-img tn-atom parallax__image`), breaking the section's parallax and leaving a malformed asset that then 400'd Webflow's own assets endpoint. Use *Replace Image* on the existing element.
5. **Webflow strips CSS comments on minify.** Verifying injected CSS by grepping for your own comment gives a false negative — verify by computed style.
6. **The browser preview pane returned screenshots that did not match the DOM.** Probe the live DOM before concluding a page is broken.
7. **Programmatic `scrollTo` does not drive Lenis smooth-scroll**, so scroll-linked animations read as frozen when they are not. Test motion with real input.

---

## 7. Design bar

Founder's reference set: **Apple, The Row, Aesop.** Still type, no marquee, no scroll-jacking, real photography only, generous vertical rhythm, one editorial idea per screen.

The Webflow site was a purchased template whose scroll effects, stock imagery and slider mechanics fought the brand. **Canva's constraints may be an advantage here** — fewer ways to add motion is fewer ways to look generic.
