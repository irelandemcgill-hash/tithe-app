# FINDING: live legal URLs 404 — apex domain is Webflow, not Firebase
**Found 2026-07-24 while deploying the interim policy/terms. Founder action required.**

## What's true right now
- The rewritten, code-true **privacy policy and terms ARE live and correct** on Firebase
  Hosting: `https://tithe-app-192e5.web.app/privacy/` and `.../terms/`
  (verified: "Effective July 24, 2026", zero Dwolla references, savings-not-enabled clause).
- **`https://takeyourtithe.com/privacy` and `/terms` return HTTP 404** — served by
  **Webflow** (apex domain), which has no such pages. This predates today's work; the
  May-13 policy was equally unreachable at that URL.
- Firebase serves these paths **with a trailing slash** (`/privacy/`); the no-slash form
  301-redirects, which is fine for browsers.

## Why it matters
`takeyourtithe.com/privacy` + `/terms` are referenced in:
- `Tithe/Views/LegalConsentView.swift:8-9` (in-app consent links)
- `Tithe/Views/PrivacyPolicyView.swift:10`, `Tithe/Views/TermsOfServiceView.swift:10`
- `AppStoreMetadata.md` (App Store listing Privacy Policy URL + description footer)
- The Google OAuth consent screen (per GOOGLE-OAUTH-VERIFICATION-RUNBOOK)
**App Review checks the privacy-policy URL.** A 404 there is a rejection risk on Aug 1,
and members tapping Privacy/Terms in-app currently reach a 404.

## Options (founder call — DNS/hosting is yours)
- **A. Point the paths at Firebase (recommended).** In Webflow, add 301 redirects
  `/privacy → https://tithe-app-192e5.web.app/privacy/` and `/terms → .../terms/`.
  Fastest; keeps one source of truth (the repo). Downside: visible redirect to a
  firebaseapp domain.
- **B. Add the custom domain to Firebase Hosting** for a subdomain (e.g.
  `legal.takeyourtithe.com`), then update the four code references + metadata to it.
  Cleanest branding; needs a DNS record and ~1h propagation.
- **C. Republish the pages inside Webflow.** Keeps the apex clean but forks the source of
  truth away from git — NOT recommended (drift is exactly how the May-13 pages went stale).

## If A or B is chosen, also update
`LegalConsentView.swift:8-9`, `PrivacyPolicyView.swift:10`, `TermsOfServiceView.swift:10`,
AppStoreMetadata.md URLs, and the Google OAuth consent-screen links. (Code change is
trivial; it must ride a build, so decide before the RC cut Jul 28-29.)

---

## RESOLVED 2026-07-24 — Webflow build, live

**Root cause confirmed:** Webflow had a page at slug `privacy-policy` that was
**completely blank** (created Jul 6, never filled — 0 chars of body text), and **no terms
page at all**. The app/listing/OAuth all reference `/privacy` and `/terms`, which did not
exist. Firebase pages were fine but unreachable from the marketing domain.

**Actions taken (founder-authorized "do the webflow build"):**
1. Renamed the blank page's slug `privacy-policy` → `privacy` (page id 6a4b785238ee8b25aa5b3da2).
2. Created a new `terms` page (id 6a6386ce1248dcc6e005b101).
3. Inserted full policy + terms content into both via the Webflow WHTML builder, with
   per-element classes (`tl-wrap/h1/h2/p/ul/li/b/i/a/eff`) — Webflow's style parser
   rejects descendant selectors, so single-class selectors only.
4. Styled to the marketing site's own typography (Figtree headings / Inter body) and
   brand colors, 46rem measure.
5. Published to takeyourtithe.com + www.

**Verified live:** /privacy 200 (8,530 chars), /terms 200 (8,512 chars); both carry
"Take Your Tithe LLC", the Jul 24 effective date, and the savings-dark disclosure.
/privacy-policy now 404s (slug moved) — nothing linked to it.

**No app code change was required** — the six in-app/listing references already pointed
at the correct URLs.

## SYNC PROCEDURE (for Evan's revisions and every future edit)

Webflow is now **canonical for the public legal pages**. The repo copies
(`backend/public/privacy|terms/index.html`) remain the drafting source and the Firebase
mirror. When the text changes:
1. Edit the repo copy; `firebase deploy --only hosting` keeps the mirror true.
2. Re-run the Webflow insertion: extract body inner HTML, add the `tl-*` classes,
   delete the existing `tl-wrap` element on the page, insert the new one, publish.
   (Webflow site id 6a281c55bd8ef21adef7e3c9; page ids above.)
3. Verify both live URLs return the new effective date.

Do NOT edit one and not the other — divergence here is exactly what produced the stale
May-13 policy that described a Dwolla architecture the product had abandoned.
