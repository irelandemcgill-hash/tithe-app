# TITHE — Design System

> Every platform profits from where your attention goes. **Tithe** is the first product built to make sure *you* do too.

---

## 1 · Company & product context

**Tithe** reframes attention as something you own and can *redirect*. The premise: the
world already profits from your attention every day — Tithe makes one hour a day profit
*you*. Every Tithe session is attention reclaimed; when you step away from the feed early,
that time isn't lost — it's *redirected* toward something worthy: your Future, your body,
a greater purpose.

The positioning is deliberately **not** productivity, **not** wellness, **not**
self-improvement. It's a *new standard for living with your own attention* — a break from a
digital world engineered to keep it from you. The brand voice is elevated, calm, and
quietly defiant. The aesthetic is **high-fashion, candid, editorial** — closer to a
fragrance or atelier brand than a habit-tracker app.

**Product surfaces (as represented in the brand materials):**
- A **mobile app** — the core Tithe experience: sessions, redirected time, "your Future."
- A **marketing site** — the manifesto-led brand front door.

### Sources provided
- `uploads/TITHE Brand Guidelines.pdf` — the 2026 Brand Guidelines (20 pp): logo & icon
  construction, clear-space/min-size rules, the 5-color palette with exact hex/RGB/HSB/CMYK,
  and the typography system + size guidance. **All visual foundations in this system are
  derived directly from that document.** Logo/icon vectors and the editorial photography were
  extracted from the PDF (see `assets/`).

No codebase or Figma file was provided. UI kits and components here are **brand-faithful
recreations** built from the guidelines' foundations, not copies of an existing product
build — flagged as such where relevant.

---

## 2 · Content fundamentals — how Tithe writes

Tithe's copy reads like a **manifesto cut into short, declarative lines.** It is calm,
certain, and a little reverent. It never sells features; it states a worldview.

- **Voice & person.** Speaks to the reader as **"you,"** and frames the brand collectively
  as the thing that finally serves you. "Tithe is the first product built to make sure *you*
  do too." Second person, present tense, no hedging.
- **Cadence.** Short sentences. Frequent fragments used as full stops for rhythm:
  *"To your body. To a greater purpose. Nothing is lost. Everything goes somewhere worthy."*
  Lines often come in triplets and build to a turn.
- **Rhetoric.** Definition-by-negation is a signature move:
  *"This is not productivity. This is not wellness. This is not self-improvement."* — then
  the reframe. Repetition and parallelism do the emotional work.
- **Casing.** Sentence case in body copy. The brand name is set as the **wordmark** (all-caps
  `TITHE`, wide-tracked) in lockups, but written as "Tithe" in running prose. Eyebrows /
  kickers and small UI labels are **UPPERCASE, tracked out**. Avoid Title Case Headlines.
- **Vocabulary.** "Attention," "reclaimed," "redirected," "your Future," "worthy," "a greater
  purpose," "intentional," "the feed," "the hour." Capitalize **Future** when used as the
  destination noun. Money/value metaphors are core: *profit, tithe, goes somewhere, nothing
  is lost.*
- **Tone guardrails.** Never guilt-trips, never gamifies, never uses streak/grind language.
  No exclamation marks. No hype words ("supercharge," "unlock," "10x"). Confident, not loud.
- **Emoji.** **None.** Emoji are off-brand. Iconography is line-based and restrained (see §5).

**Examples (on-brand):**
- Eyebrow: `THE HOUR THAT PROFITS YOU`
- Hero: *"This is the hour it profits you."*
- Sub: *"Step away early, and it doesn't go back to the feed. It goes somewhere worthy."*
- Button: `Begin a session` · `Redirect my time` · `See where it went`

---

## 3 · Visual foundations

The look is **warm editorial minimalism**: generous warm-white paper, a single cool blue,
deep espresso ink, and candid still-life photography. It should feel like a printed lookbook
that happens to be interactive — *not* a SaaS dashboard.

### Color
Five canonical brand colors (exact hexes from the guidelines):

| Token | Hex | Name | Role |
|---|---|---|---|
| `--tithe-blue` | `#A8C8E6` | Baby Blue | Primary brand hue — trust, focus, calm. Large fields, the app's signature color. |
| `--tithe-butter` | `#FFF6D0` | Butter Cream | Warm secondary — welcome, comfort. Soft panels, highlights. |
| `--tithe-red` | `#D32929` | Vibrant Red | **Accent only** — CTAs, key moments, alerts. Used sparingly. |
| `--tithe-bone` | `#F1F1EB` | Light Gray | Warm breathing room — sunken surfaces, dividers. |
| `--tithe-espresso` | `#1E1515` | Deep Charcoal | Ink & contrast anchor — text, dark sections. |

- **Backgrounds.** Default canvas is a warm off-white `--paper #FAF8F0` (warmer than pure
  bone). Dark sections use full espresso. Blue and butter appear as **large calm fields**,
  not tints behind text. Red is *never* a background for body text — accent only.
- **Imagery vibe.** Candid editorial lifestyle: real interiors, warm wood / brass / velvet
  textures, shot on baby-blue or bone grounds. Slightly warm, filmic, never oversaturated.
  Recurring motif: a lamb, held or in-frame, alongside tactile human-adjacent subjects
  (tennis, a whiskey glass, poolside towels). Full-bleed or large framed crops.
- **Gradients.** Only soft, photographic blue gradients (see `assets/imagery/blue-gradient.png`)
  used as atmospheric backdrops behind the icon. **No** synthetic UI gradients, no purple,
  no neon.

### Type
- **One family, three weights: Neue Haas Grotesk Display Pro.** Per the 2026 Brand
  Guidelines this single family covers the whole system — **Bold (700)** for headlines, the
  wordmark, and key messaging; **Medium (500)** for subheadings and eyebrows; **Roman (400)**
  for body copy and long-form content. There is no separate body family and no Black/900 cut.
  Swiss grotesque, precise, confident.
- **Scale.** Body never below **16px** in-app (accessibility floor). UI captions 12–14px.
  Titles 32–48px; hero/marketing display 64–120px. Headlines always *significantly* larger
  than body to preserve hierarchy.
- **Tracking.** Large display is set tight (`--ls-tight`/`--ls-tighter`). The wordmark and
  eyebrows are tracked **out** (`0.16em` / `0.22em`). Body is neutral.
- *(Font files were supplied by the brand and are self-hosted from `assets/fonts/` — see
  `tokens/fonts.css`. No CDN, no substitution.)*

### Spacing & layout
- 8pt-rooted scale (`--space-*`) with generous section padding (`--section-pad: 96px`).
  Editorial layouts breathe — lots of negative space, wide margins, asymmetric placement.
- Containers cap at ~1320px; long-form text measures ~640–860px.

### Radii & shape
- Soft, not pill-everything. Cards default to `--radius-lg (22px)`; the guideline's own color
  swatches use ~22px on a ~190px tile. Large feature surfaces go to `--radius-xl/2xl`.
  Avatars and the icon badge are circular. Buttons are `--radius-pill`.

### Elevation, borders & states
- **Shadows** are warm-tinted (espresso alpha), soft and diffuse — `--shadow-md`
  `0 8px 24px rgba(30,21,21,.09)`. Used restrainedly; many surfaces sit on a hairline border
  instead (`--hairline rgba(30,21,21,.14)`) for a printed-paper feel.
- **Cards**: white or bone surface, hairline border, optional soft shadow, 22px radius. Photo
  cards are borderless full-bleed crops.
- **Hover**: gentle — slight darken (accent → `--accent-hover`), a 1–2px rise, or shadow
  bump. **Press**: subtle color deepen + ~1px settle (no aggressive scale).
- **Motion**: calm. `--ease-out` (gentle settle) and `--ease-standard`; durations 140–420ms.
  Fades and short translateY rises; **no bounces, no springs, no infinite loops.** Respect
  `prefers-reduced-motion`.
- **Focus**: blue ring (`--shadow-focus`, baby-blue at 60%).
- **Transparency/blur**: used only for protection scrims over photography (espresso gradient
  bottom-up) so light text stays legible — not as a decorative glass motif.

---

## 4 · Logo & icon

- **Wordmark**: `TITHE` in Neue Haas Grotesk Display Black, all-caps, wide tracking (~0.16em).
- **Icon**: a custom **one-line calligraphic "T"** — a continuous, mirrored loop symbolizing
  flow, connection, and consistency. Never redraw or restyle it; use the supplied asset.
- **Lockups**: full (icon + wordmark horizontal), icon-above-wordmark (stacked), and
  wordmark-only. Maintain clear space of **1×T** (the width of the icon's stem) on all sides.
- **Min size**: full logo ≥ 24px tall digital / 12mm print; icon ≥ 18–20px digital / 6mm print.
- Place on clean backgrounds or the approved blue gradient with sufficient contrast.

Assets in `assets/logos/` are vector SVGs (espresso for light backgrounds, blue & cream for dark):
`tithe-icon-*`, `tithe-wordmark-*`, `tithe-lockup-*`, plus `tithe-icon-red` for accent use.

---

## 5 · Iconography

The brand ships **no custom UI icon set** in the guidelines — its only proprietary mark is
the calligraphic Tithe icon (treated as a logo, not a UI glyph). For interface icons this
system standardizes on **[Lucide](https://lucide.dev)** (CDN), chosen to match the brand:
thin, even **1.5–1.75px strokes**, round caps/joins, geometric and quiet. This is a
**documented substitution** (no source icon set existed) — swap for a licensed set if one is
later provided.

- **Style**: line icons only, espresso ink, ~`1.5px` stroke, 20–24px box. No filled/duotone
  icons, no multicolor.
- **Emoji**: never. Unicode symbols are not used as icons.
- **Usage**: sparing and functional (nav, controls, metadata). Pair an icon with a label
  rather than relying on icon-only controls except for universal actions.
- Reference Lucide via `<script src="https://unpkg.com/lucide@latest"></script>` then
  `lucide.createIcons()`, or copy individual SVGs inline.

---

## 6 · Index / manifest

**Root**
- `styles.css` — global entry (import this). `@import`s only.
- `readme.md` — this guide.
- `SKILL.md` — Agent-Skill front-matter for download/Claude Code use.

**`tokens/`** — `fonts.css` · `colors.css` · `typography.css` · `spacing.css` · `base.css`

**`assets/`**
- `logos/` — icon / wordmark / lockup SVGs in espresso, blue, cream (+ red icon).
- `imagery/` — candid editorial lifestyle photography (lambs, still-life, warm interiors)
  plus `blue-gradient` (atmospheric backdrop).

**`guidelines/`** — foundation specimen cards (Design System tab): colors, type, spacing,
brand/logo.

**`components/`** — reusable React primitives (each with `.jsx` + `.d.ts` + `.prompt.md`):
- `forms/` — Button, IconButton, Input, Textarea, Select, Checkbox, Radio, Switch
- `display/` — Card, Badge, Tag, Avatar, Stat, ProgressRing
- `navigation/` — Tabs
- `feedback/` — Banner, Tooltip, Dialog

Import in `@dsCard` HTML via `const { Button } = window.TitheDesignSystem_dd83cb` after
`<script src=".../_ds_bundle.js">`. Starting points: **Button**, **Card**, **Tithe App**,
**Marketing Site**.

**`ui_kits/`** — full-screen brand-faithful recreations:
- `app/` — interactive mobile app (welcome → session → redirect → ledger → you).
- `site/` — desktop editorial manifesto landing page.

> Namespace for `@dsCard` mounts: **`window.TitheDesignSystem_dd83cb`**.

---

## 7 · Caveats
- Logo/icon were vector-extracted and re-thresholded from the PDF; they're crisp at the sizes
  used here but the *original* vector source should be substituted for production print.
- No product codebase/Figma was supplied — UI kits are foundations-faithful interpretations,
  not pixel copies of a shipped build.
- Lucide is a substitute icon set (see §5). Fonts load from Google Fonts (open-source).
