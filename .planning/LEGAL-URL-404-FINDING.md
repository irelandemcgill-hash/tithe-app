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
