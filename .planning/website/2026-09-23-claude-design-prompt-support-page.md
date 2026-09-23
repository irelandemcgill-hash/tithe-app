# Prompt for Claude Design: the Tithe support page

Paste everything below the line into Claude Design. Attach `TITHE Brand Guidleines.pdf` (Desktop/Tithe) if it accepts a file; the prompt already carries the values from it.

---

Design a single support page for Tithe, an iOS app, at `takeyourtithe.com/support`. It is linked from the App Store listing, so an Apple reviewer and new members will land on it cold. It must feel unmistakably like the Tithe brand, not like a help centre.

**What Tithe is.** A commitment device for attention. A member shields chosen apps for a block of time and sets a dollar rate. If they leave early, the money goes where they decided beforehand: their own savings (Future), a fitness goal (Fitness), or a charity (Philanthropy). Tithe never holds money and takes no cut. The brand should feel calm, intelligent, elevated, restrained, trustworthy, and culturally sophisticated: closer to a premium fashion, financial, or editorial product than a productivity app. Luxury here means restraint, confidence, excellent typography, deliberate whitespace, and very little on the page.

**The copy is final. Use these words exactly, nothing added.**

- Heading: `support`  (lowercase, as written)
- Line 1: `Write to support@takeyourtithe.com.`  (the address is a mailto link)
- Line 2: `You can delete your account from Profile in the app. The data tied to it is removed.`
- Line 3: `Read the Privacy Policy and the Terms of Service.`  (two links: `/privacy` and `/terms`)
- Wordmark `TITHE` may appear once, small, as a quiet return to the home page; nothing else.

Do not add a headline, subheading, tagline, FAQ, form, search, icons, illustrations, cards, dividers, buttons, or a footer beyond the wordmark. Three sentences and a heading is the whole page.

**Brand system (from the 2026 brand guidelines).**

Colours, use only these:
- Deep Charcoal `#1E1515` (primary contrast colour; the app's screens are dark)
- Baby Blue `#A8C8E6` (the foundation blue; accent on dark, links, the wordmark on dark)
- Warm Butter Cream `#FFF6D0` (warm neutral)
- Light Gray `#F1F1EB` (breathing room, light surfaces)
- Vibrant Red `#D32929` (accent for key moments only; do not use it on this page)

Typography: Neue Haas Grotesk Display Pro. Bold (75) for the heading, Roman for body. If the face is unavailable, fall back to Helvetica Neue, then Inter; never a serif, never a rounded face. Sizes from the brand's web scale: heading 32 to 48 px; body 16 to 18 px; nothing under 16 px. Tight, confident tracking on the heading; the body set with generous line height (about 1.5).

Layout: one column, left-aligned, a wide left margin, a maximum measure of about 36 em for the body, and a lot of space above the heading. Nothing centred. No box around the content.

Two directions to show me, both using only the colours above:
1. **Dark.** Ground `#1E1515`, body text `#F1F1EB` at full strength, the heading in `#F1F1EB`, links in `#A8C8E6` with a thin underline that appears on hover, wordmark `TITHE` in `#A8C8E6` at the top left, tracked wide like the brand's wordmark. This matches the app itself.
2. **Cream.** Ground `#FFF6D0`, text and heading `#1E1515`, links `#1E1515` with a `#A8C8E6` underline, wordmark in `#1E1515`. This matches the site's warmer print feel.

Motion: none, except a 150 ms colour ease on link hover. No animation on load.

Accessibility: text contrast at least 4.5:1 (both directions above clear it), links distinguishable without colour alone (the underline), a real `<h1>`, a visible focus ring on links, and the whole page readable at a 320 px wide viewport with 16 px side gutters and no horizontal scroll.

Voice rules the page must obey: no exclamation points, no em dashes, no emoji, no bold emphasis inside sentences, standard capitalisation except the lowercase heading, no motivational or urgency language.

**Deliverable.** A single self-contained HTML file per direction, with the CSS inline in a `<style>` block and no external dependencies except a font link if one is needed. It has to drop into a Webflow HTML Embed, so keep every style scoped under one wrapper class (for example `.tithe-support`) and avoid global resets that would touch the rest of the site. Show both directions side by side first, then give me the files.
