# Voice v2 — implementation queue (do not forget)

**Status:** SPEC LOCKED ✅ · APP COPY NOT YET UPDATED ⛔

The brand voice was overhauled to v2 (2026-06-03): proper grammar/caps (lowercase
rule retired), warmer + intimate + lightly playful while keeping authority/restraint,
a **two-register model** (warm for brand/onboarding/community; spare + plain for
money/consequence), and productivity/wellness terms moved to "use with intention."

**Canonical source (Desktop, off-repo):**
- `~/Desktop/Tithe/strategy/04_execution_doc.md` §III — full v2 spec + a "voice in
  practice" table of APPROVED example lines (both registers).
- `~/Desktop/Tithe/strategy/03_account_strategy.md` §3 — matching rule updates.

**To implement (bundle into the branding-deck UI audit, today/tomorrow; route via `tithe-cmo`):**
Update the live app strings from the old austere/lowercase copy to v2. Target surfaces:
- Onboarding `Screen1…Screen14` (thesis, subline, tagline, paywall, celebration, etc.)
- `DashboardView` greeting + begin card
- `SessionSetupView` "apps to block" helper line
- Founding-member acknowledgment (switch "we" → founder "I")
- Invite screen ("[Name] thinks you belong here")
- App Store listing draft: `.planning/app-store-listing-draft.md`
- Keep the **clear register** (consequence/$ lines, errors) plain — do NOT warm those.

**Still pending Ireland:** punctuation rules (em dash / exclamation / emoji) preserved
as-is for now; optional Rhode study to refine further.
