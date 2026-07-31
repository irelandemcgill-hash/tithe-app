# Tithe website — Canva Sites build spec

> Executable spec for takeyourtithe.com. Derived from a DOM study of duna.com (2026-07-31),
> mapped onto Tithe's palette, photography, and voice.
>
> Read `WEBSITE-HANDOFF.md` first — it carries the corrected copy, the compliance constraints,
> and the mistakes already paid for. This document is the *layout*; that one is the *content*.
>
> **This is a fresh Canva Site, not an edit of "Tithe 2.0".** See §9 for why.

---

## 1. The three moves worth stealing

Everything below follows from these. If a decision is ambiguous, resolve it toward one of these.

1. **One saturated image, then silence.** All colour lives in the hero photograph. Every band
   below it is espresso type on cream or warm-grey. Duna's entire page is near-black, off-white,
   and one illustration. Restraint below the fold is what makes the top of the page land.
2. **Huge type at regular weight.** Duna's hero is 72px at weight 400 with -6% tracking. Nothing
   on their page is bold. Hierarchy comes from *size contrast*, never from weight.
3. **One module, repeated.** Eyebrow → headline → one line of body → link → sub-points. They use
   it four times and it carries most of the page.

---

## 2. The measured gap (why the current design reads flat)

Type contrast, expressed as a multiple of body size:

| Role | Duna | Tithe 2.0 today | Target |
|---|---|---|---|
| Hero headline | **4.5×** body | 1.6× | **4.5×** |
| Section headline | **2.75×** body | 1.9× | **2.75×** |
| Feature headline | **2.5×** body | 1.9× | **2.5×** |
| Body | 1× | 1× | 1× (already right) |

Your body size is correct. Everything above it is undersized, which is why the page reads
uniform rather than composed. The hero headline is the worst offender — it is currently barely
larger than body copy.

Line height is the second gap: body is set at 1.2 today. Duna runs body at **1.5**. Tight
leading on long-form body is the single fastest way to make a page feel cramped.

---

## 3. Tokens

### Colour

| Token | Hex | Use |
|---|---|---|
| Espresso | `#1E1515` | All type. Dark band background. |
| Cream | `#FFFDF3` | Default page background. Type on espresso. |
| Warm grey | `#EDECE7` | Alternating band background. |
| Sky blue | `#A8C8E6` | **Accent only.** One band. Large type exclusively. |

Measured contrast — all pass AAA:

| Pair | Ratio |
|---|---|
| Espresso on cream | **17.34:1** |
| Espresso on warm grey | **15.13:1** |
| Espresso on sky blue | **10.33:1** |
| Cream on espresso | **17.34:1** |

**The blue rule.** Sky blue carries large type only — nothing under 45px, ever. This is not a
style preference. Cream-on-blue has failed twice at 1.71:1 and 1.58:1. Restricting blue to one
band of display type removes the opportunity to make the mistake a third time. Never set body
copy, captions, form labels, or footer text on blue.

### Type

One family, two weights. Neue Haas Display Roman (400) and Medium (500). No bold anywhere.

Sizes are given for a **1366px-wide Canva page**, matching the existing document's scale (where
body = 26.67px). Canva's letter-spacing field takes the em value directly.

| Role | Size | Weight | Tracking | Leading |
|---|---|---|---|---|
| Hero headline | **120px** | 400 | **-0.06** | 1.0 |
| Section headline | **73px** | 400 | -0.05 | 1.1 |
| Feature headline | **67px** | 400 | -0.03 | 1.1 |
| Stat number | **133px** | 500 | -0.045 | 1.0 |
| Pull quote | **53px** | 400 | -0.03 | 1.3 |
| Lead / subhead | **33px** | 400 | -0.02 | 1.4 |
| Body | **27px** | 400 | -0.01 | **1.5** |
| Sub-point heading | **27px** | 500 | -0.02 | 1.3 |
| Eyebrow | **22px** | 400 | **+0.14**, all caps | 1.2 |
| Caption / legal | **23px** | 400 | -0.01 | 1.4 |

Note the eyebrow is the only element with *positive* tracking. Large type gets tight tracking;
small caps-set type gets loose. Getting this backwards is the most common way this system fails.

### Layout

- Content column: **1120px**, centred in the 1366px page.
- Band padding: **144px** top and bottom. Generous and consistent — this is most of the calm.
- Measure: body copy never wider than **62 characters**. Headlines 14–20 characters.

---

## 4. Band-by-band build

Eleven bands, in order. Background alternates cream → warm → cream to give rhythm without colour.

### Band 1 — Hero · photograph

- Full-bleed `hero-lamb-1920.jpg`, height ~58vh, focal point upper third.
- **The photograph must dissolve, not stop.** Overlay a linear gradient, transparent → cream,
  covering the bottom ~62% of the image. The headline sits *inside* that fade. This is Duna's
  signature move and the single most important detail on the page.
- Nav over the image: wordmark left, three links centre, "Request first access" pill right.
  Pill is espresso fill, cream text.

  The three links are section anchors, not pages:

  | Label | Anchors to |
  |---|---|
  | How it works | Band 5 |
  | Where it goes | Bands 6–8 (the three destinations) |
  | Questions | Band 9 (FAQ) |

  Duna runs four links (Product, Customers, Company, Resources) because they have customers and
  a resources library. Tithe has neither yet. Three anchors to real sections beats four links
  where one leads nowhere. Add a fourth only when there is a page behind it.
- Chip above the headline: `All are invited. Not all will stay.` — espresso at 72% opacity,
  cream text, fully rounded.
- Headline, 120px, centred: **Your attention has a price. For once, you get to set it.**
- Lead, 33px, muted, max 34 characters per line.
- Second "Request first access" pill.

### Band 2 — Trust · warm grey

Eyebrow: `BUILT ON INFRASTRUCTURE YOU CAN VERIFY`
Row: Plaid · Apple Health · Screen Time API · Every.org · Apple App Store

### Band 3 — Stats · cream

Headline (73px): **The cost is already being paid.**
Three columns. Number at 133px weight 500, then a 27px line, then a muted 23px line.

⚠️ These three figures are unsourced and now legible for the first time. Source them or cut
them — see `WEBSITE-HANDOFF.md` §4. Legible unsourced claims are a bigger liability than
invisible ones.

### Band 4 — The problem · **sky blue** (the one accent band)

Eyebrow, then two pull quotes at 53px. Large type only, per the blue rule.

### Band 5 — How it works · cream

Eyebrow + 73px headline, then three columns: Set your intention · Hold the line ·
Redirect the value. Column headings 33px, body 27px.

### Bands 6–8 — The three destinations · warm grey

**This is the repeating module — the most valuable thing borrowed from Duna.** Build it once,
duplicate it twice.

Two columns, image and text, **alternating sides** (image left → right → left):

```
[ photograph 4:5 ]   EYEBROW
                     Feature headline (67px)
                     Body, one paragraph (27px)

                     Sub-point A        Sub-point B
                     heading + 2 lines  heading + 2 lines

                     Request first access →
```

| # | Eyebrow | Headline | Image | Side |
|---|---|---|---|---|
| 6 | SAVINGS | Invest in yourself | `card-intention-960.jpg` | left |
| 7 | FITNESS | Commit to your body | `card-holdline-960.jpg` | **right** |
| 8 | GIVING | Support what matters | `card-redirect-960.jpg` | left |

Body copy for each is in `WEBSITE-HANDOFF.md`. **The savings copy is compliance-load-bearing** —
the member moves their own money, Tithe never initiates a transfer. Do not paraphrase it into
Tithe-as-actor.

### Band 9 — FAQ · cream

Eyebrow + 73px headline. All eight questions as an accordion, single column, hairline rules at
`#1E1515` 14% opacity. First item open by default. `+` / `–` affordance right-aligned.

### Band 10 — Close · **espresso**

Only full-dark band on the page. 73px headline, lead, email field + "I'm in", legal line.
Cream on espresso at 17.34:1.

### Band 11 — Footer · espresso

Wordmark, then four columns: Product · Company · Legal · Follow.
Baseline: `© 2026 Take Your Tithe LLC · New York` and the tagline.

**Legal column is mandatory** — Privacy Policy and Terms of Service. See §6.

---

## 5. Asset placement

Everything needed is already exported on disk at `~/Desktop/Tithe/site/assets/img/`. Upload
these to Canva; do not re-export from Webflow.

| Slot | File |
|---|---|
| Hero | `hero-lamb-1920.jpg` (fallbacks at 1400 / 900) |
| Savings | `card-intention-960.jpg` |
| Fitness | `card-holdline-960.jpg` |
| Giving | `card-redirect-960.jpg` |
| Nav + footer mark | `wordmark.svg` |
| Favicon | `favicon.svg`, `apple-touch-icon.png` |
| Social card | `og-card.jpg` (already 1200×630) |

Alt text for each is written and accessibility-checked in `~/Desktop/Tithe/site/index.html` —
reuse it rather than rewriting.

**Leave behind every template image.** No wallpaper photography, no swatch tiles, no stock
interiors, no pink. If a decorative slot has no real Tithe asset, delete the slot rather than
filling it. Small stock-ish photos are most of what makes a page read as a template.

---

## 6. Non-negotiable: the two legal slugs

The Canva site **must** serve pages at exactly:

- `takeyourtithe.com/privacy`
- `takeyourtithe.com/terms`

No extension, no `/privacy.html`, no `/legal/privacy`. These are linked from `LegalConsentView`,
`PrivacyPolicyView`, and `TermsOfServiceView` in the iOS app, and App Review follows them. A
broken slug here is a rejected submission.

Everything else on `app.takeyourtithe.com` (Plaid `/oauth`, `/invite/{token}`,
apple-app-site-association) is a separate host and is unaffected by this rebuild.

---

## 7. Voice guardrails

No em dashes. No exclamation points. No emoji. No bold — italics only. Standard capitalisation.
Observational and quietly authoritative. No urgency, scarcity, streaks, or discounts. Never the
word "consequence."

Two claims that must never reappear, both previously published and corrected:

- **Money:** never describe Tithe moving a member's money. The member moves it themselves.
- **Privacy:** never claim data does not leave the device. The app runs Firebase Auth,
  Firestore, Cloud Functions and Crashlytics. The approved line is: *we never sell your data,
  and we never share it with advertisers.* Privacy wording is counsel-gated.

---

## 8. Pre-publish checklist

- [ ] `/privacy` and `/terms` resolve at the apex, exact slugs, no extension
- [ ] No text under 45px anywhere on the blue band
- [ ] No template imagery, no pink, no "Nest Wallpapers" or `reallygreatsite.com` remnants
- [ ] Hero headline is ~4.5× body size; section headlines ~2.75×
- [ ] Body leading is 1.5, not 1.2
- [ ] Eyebrows are the only positively-tracked type
- [ ] Stats are sourced or removed
- [ ] Waitlist form collects **email only**
- [ ] Contrast **computed**, not eyeballed — screenshots have misreported state on this project
- [ ] Site-wide password protection is **off** (check before publishing; it 401'd the whole
      domain once, and the setting only takes effect on a subsequent publish)
- [ ] Waitlist submissions exported from **both** Webflow and Netlify before decommissioning

**Publishing requires explicit founder consent for that specific publish.** Staging is not
approval. Blanket approval to "fix the site" is not approval to publish.

---

## 9. Why this is a rebuild, not an edit

"Tithe 2.0" (`DAHQ9mOU14Y`) is a converted wallpaper-company template. Its bones are
three-cards-on-blue, which is the layout this spec moves away from. Beyond that, the Canva API
cannot change page backgrounds, add elements, or delete pages on Sites documents — so the
structural work here cannot be automated against the existing file regardless.

Salvage from it: the corrected hero and Problem/Solution copy, the espresso recolouring, the
three destination blocks, and the footer text. All of it is text, and all of it is reproduced in
`WEBSITE-HANDOFF.md`.
