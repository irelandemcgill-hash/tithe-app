# Tithe launch landing page

One self-contained file: `index.html`. Inline CSS, zero JavaScript, zero external
requests. Luxury editorial, not SaaS: the app is never shown, the thesis is stated
once, and the skye blue is used as one flat field of air rather than an accent.

## Structure

| Room | Background | Register |
|---|---|---|
| Masthead | cream `#FFF6D0` | wordmark + "A private membership" |
| Thesis (hero) | skye `#A8C8E6` | the cold-open line, verbatim from `Tithe/Screens/Screen1_Thesis.swift` |
| The intention economy | cream | warm — four-paragraph essay passage |
| The mechanic | espressoDeep `#1E1515` | clear — one paragraph, "Tithe never takes a cut." |
| The membership | cream | pricing stated plainly; invite sentence referenced |
| The list (waitlist) | creamDark `#F1F1EB` | static form UI, `action="#"` |
| Colophon | cream | empty lamb figure slot, privacy, terms |

Palette values are the exact shipped tokens from `Tithe/Design/TitheDesignSystem.swift`,
which match the brand deck (`06_brand_identity_spec.md` §2) on all five bases — no
spec/code discrepancy exists. One token is derived here: `--stone-deep #6B655E`
(stone `#8E8B87` darkened), because raw stone on cream is 3.12:1 and fails AA for
normal text. This mirrors the app's own practice of deriving darkened text grays.
All contrast ratios in use are computed and documented in the comment block at the
top of `index.html`; every pair clears WCAG AA (lowest in use: 4.70:1, cream on
rouge, normal-text threshold 4.5:1).

## Font wiring

The page currently declares brand faces by name with a full system fallback stack,
so it renders correctly with zero requests. To ship the real faces, convert the
`.ttf` files in `Tithe/Fonts/` to woff2 (`pip install fonttools brotli; fonttools
ttLib.woff2 compress <file>.ttf`) and add:

```css
/* Display tier — Neue Haas Display (note: the medium file is literally
   named "Mediu", missing the g — keep the filename as-is or rename) */
@font-face {
  font-family: "Neue Haas Display";
  src: url("fonts/NeueHaasDisplayRoman.woff2") format("woff2");
  font-weight: 400; font-style: normal; font-display: swap;
}
@font-face {
  font-family: "Neue Haas Display";
  src: url("fonts/NeueHaasDisplayMediu.woff2") format("woff2");
  font-weight: 500; font-style: normal; font-display: swap;
}
@font-face {
  font-family: "Neue Haas Display";
  src: url("fonts/NeueHaasDisplayBold.woff2") format("woff2");
  font-weight: 700; font-style: normal; font-display: swap;
}

/* Display fallback tier — Figtree (used if Neue Haas is not licensed for web) */
/* Figtree-Medium.ttf (500), Figtree-SemiBold.ttf (600),
   Figtree-Bold.ttf (700), Figtree-ExtraBold.ttf (800) */

/* Body tier — Inter */
@font-face {
  font-family: "Inter";
  src: url("fonts/Inter_18pt-Regular.woff2") format("woff2");
  font-weight: 400; font-style: normal; font-display: swap;
}
@font-face {
  font-family: "Inter";
  src: url("fonts/Inter_18pt-Medium.woff2") format("woff2");
  font-weight: 500; font-style: normal; font-display: swap;
}
@font-face {
  font-family: "Inter";
  src: url("fonts/Inter_18pt-SemiBold.woff2") format("woff2");
  font-weight: 600; font-style: normal; font-display: swap;
}
```

Preload only the two critical files (display 500 + body 400):

```html
<link rel="preload" href="fonts/NeueHaasDisplayMediu.woff2" as="font" type="font/woff2" crossorigin>
<link rel="preload" href="fonts/Inter_18pt-Regular.woff2" as="font" type="font/woff2" crossorigin>
```

Weights the page actually uses: display 500 (thesis, coda, invitation) and 700
(wordmark); body 400 (prose) and 600 (labels, button). Subset to latin. Do not
wire `ArchivoBlack-Regular.ttf` or `FuturaCyrillicBook.ttf` — they exist in
`Tithe/Fonts/` but are not part of the two-tier brand system.

**Licensing flag:** Neue Haas Display is a licensed Monotype face. Confirm the
license covers self-hosted web use before shipping it; if not, Figtree (OFL) is
the sanctioned display fallback and the stack already degrades to it by name.

## Waitlist wiring

The form is static UI: `action="#" method="post"`, one email field named `email`.
Options, in order of least effort:

1. **Netlify Forms** — add `netlify` and `name="waitlist"` attributes to the
   `<form>`; done if hosting on Netlify.
2. **Buttondown / ConvertKit embed endpoint** — point `action` at the provider's
   form URL; both support double-opt-in, which matches "one email when the door
   opens" (send nothing else).
3. **Formspree** — `action="https://formspree.io/f/<id>"`; no JS required.
4. **Own endpoint** — a single serverless function writing to a table; add a
   honeypot field and rate limiting before launch (see security rules).

Whatever the provider, keep the failure state in clear register: plain words, no
apology theater. The confirmation page/email copy needs writing (tithe-copywriter).

## Deploy notes

- Any static host (Netlify drop, Vercel, Cloudflare Pages, GitHub Pages). It is
  one file; there is no build.
- Local preview: `python3 -m http.server --directory .planning/brand/landing`
  (a `landing` config also exists in `.claude/launch.json`).
- Production headers to set at the host: HSTS, `X-Content-Type-Options: nosniff`,
  `Referrer-Policy: strict-origin-when-cross-origin`, and a CSP. Until fonts are
  wired, `default-src 'none'; style-src 'unsafe-inline'; img-src data:;
  form-action <provider>` is nearly airtight; add `font-src 'self'` after wiring.
- The favicon is an inline data URI (typographic T on skye) — a placeholder until
  the official T-loop icon is exported (spec §5 open gap).
- `/privacy` and `/terms` are placeholder routes; pages do not exist yet.

## Needs founder / Daniel review

1. **Essay + membership copy** — drafted in voice v2 (warm register, standard
   capitalization, no "we"); needs sign-off like any published words.
2. **The invite sentence on a public page** — "[Name] thinks you belong here" is
   shown as a referenced quotation. Confirm the house wants it public pre-launch.
3. **Pricing display** — $9.99 / $79.99 stated in one sentence, no table. Confirm
   against final App Store pricing.
4. **The lamb** — an empty, dimension-reserved `<figure class="lamb-slot">` sits
   above the footer with placement notes in an HTML comment. Drop in the exported
   SVG; keep it uncaptioned and unexplained per the usage guide.
5. **Neue Haas Display web license** (above).
6. **Waitlist provider choice** + the single email it will ever send.
7. **Favicon placeholder** — typographic T until the T-loop icon ships.
8. **Button copy** — "Request an invitation" chosen over "Join the waitlist"
   (waitlists are a tactic; invitations are the brand). Confirm.

---
**Canonical pick (2026-07-06, under founder /goal authorization):** the image-rich
site at `~/Claude Code/tithe-site` is the launch landing canon (it matches the
founder's curated references and carries the elevation pass). This one-pager is
retained as the counsel-safe, zero-request fallback.
