---
gsd_state_version: 1.0
milestone: v2.0
milestone_name: — Full V1 Product
status: ⚠️ GSD RETIRED AS WORKING MODEL — the single source of truth is now `.planning/STATUS.md`. GSD phases were reconciled to 100% on 2026-07-07 (04-01 + 11-01..04 summaries back-filled, 14/15 retroactive markers added) so `/gsd:progress` stops emitting phantom routes, but do not resume the GSD plan/execute loop. Current reality: V1 feature-complete, build 2.0(12) uploaded, backend deployed to production, suite 475/0/4, in launch hardening toward Aug 10. Read STATUS.md.
stopped_at: RESUMED 2026-06-10 — design-reference batch 1 (13 screens) fully implemented + WCAG-audited on ui-ux-audit-polish @ 590eef4 (suede retheme, real brand assets, audit fixes). 15 commits ahead, UNPUSHED. Live checkpoint = HANDOFF.json + phases/03.1-*/.continue-here.md. CEO priority outline delivered; next = external gates (Dwolla prod, Apple FC) + device Phase 8/9 + tail-screens decision.
last_updated: "2026-06-10T18:20:00.000Z"
last_activity: 2026-06-05 — GCal P1 hardening (idempotent connect + getGoogleCalendarStatus, sandbox); investments destination graceful failure (#69/#74, independent review caught a re-link race); investment legal+copy review + ToS draft; Starting Schedule P1 (flow + Settings + onboarding beat)
progress:
  total_phases: 15
  completed_phases: 14
  total_plans: 48
  completed_plans: 47
  percent: 96
---

# Project State

> **2026-07-01: See `COMPREHENSIVE-ROADMAP-CHECKLIST.md` for current source of
> truth.** Bright Studios (Daniel) kicked off a full-app redesign this same day;
> the roadmap below (and `LAUNCH-ROADMAP.md`) predates that and needs the new
> doc's context to read correctly — the design timeline superseded the July 1
> arrival target this file still assumes.

## Project Reference

See: .planning/archive/2026-07-31-consolidation/PROJECT.md (updated 2026-04-01)

**Core value:** Users can start a focus session that blocks selected apps, with real financial or physical consequences for breaking focus early.
**Current focus:** LAUNCH HARDENING toward ~July 1 soft arrival. All feature work shipped; remaining is hardening + one new launch feature (Google Calendar) + external gates.

> **NOTE (2026-06-04): GSD phase tracker is intentionally behind reality.** The Algorithm Audit (GSD phase 11) and Focus Enforcement (phase 04) shipped in-app; their SUMMARY.md files were never backfilled, so `/gsd:progress` mis-reports them as unstarted. We steer by the `.planning/` ROOT docs + the task tracker, not the GSD phase folders. SUMMARY backfill was deliberately skipped as low-value this close to launch.

## Current Position

**Source of truth:** `.planning/LAUNCH-ROADMAP.md` (3 external gates + tracks), `.planning/HANDOFF.json` + `.continue-here.md` (live checkpoint), and the task tracker (#44–#61).

Launch-hardening status (the real work):
- **Compliance L1–L6 done** (server-side consent, Settings revoke, 3-strike disclosure, KYC states, hygiene, App Store review notes; sandbox-deployed). L7 = counsel-gated (#58).
- **2026 brand alignment:** palette + type scale aligned to official guidelines; brand identity spec recorded. Logo/fonts blocked on design-team exports.
- **Google Calendar two-way integration:** speced (direct Google API, launch must-have, verify before launch) — `.planning/specs/google-calendar-integration.md` + OAuth verification assets. Tasks #59 (eng), #60 (OAuth verification, Ireland), #61 (privacy clause).
- **Money rail:** Plaid prod approved; Dwolla sandbox e2e 7/0; Dwolla PRODUCTION approval still pending (gate 1).
- All earlier feature phases (audit, community, worthy habits, paywall, savings) shipped in-app.

Recent eng (2026-06-05, all build-green on ui-ux-audit-polish, UNPUSHED — 14 ahead): GCal **Phase 1 shipped** (#71/#72) + review-hardened (#73, sandbox-deployed: connectGoogleCalendar idempotent + getGoogleCalendarStatus); **investments destination** graceful failure across all 4 bank-link paths (#69 onboarding source/dest, #74 Settings source, #65 Settings dest); **Starting Schedule Phase 1** built (#50: flow + Settings + end-of-onboarding beat). Investment copy + ToS drafted, counsel-gated (#70).

Next: founder pushes the branch → routes ToS + investment-copy drafts to counsel → runs DEVICE_TEST_CHECKLIST Phase 8 (money destinations) + 9 (Starting Schedule). In-repo autonomous: GCal Phase 2 (needs go-ahead — Phase 1 only was scoped), apply blessed copy (#70/#75), #49 listing, or #51 Inter font. OAuth gate (#60/#61) + Dwolla prod run in parallel.

Last activity: 2026-06-05 — GCal P1 hardening + sandbox deploy; investments graceful failure; investment legal/copy + ToS; Starting Schedule P1.

Progress: [█████████░] ~95% feature-complete (v2.0) — launch hardening + Google Calendar + 3 external gates remain.

## Recent Changes (2026-05-18)

### Phase 15: Worthy Habits — CODE COMPLETE (4/5 plans)

| Plan | Name | Status | Commit |
|------|------|--------|--------|
| 15-01 | SwiftData SchemaV3 | Done | 6e73d50 |
| 15-02 | Values Quiz | Done | 47eb2d1 |
| 15-03 | Habits Tracker Views | Done | ab67c2e |
| 15-04 | Session Integration | Done | 7b78f8c |
| 15-05 | Visual QA + Brand Audit | Deferred | — |

**New files (11):**
- Quiz: QuizViewModel, ValuesQuizContainerView, QuizScreen1-4, HabitRecommendationEngine
- Habits: HabitsView, AddHabitSheet, DashboardHabitCard, WorthyHabitPrompt
- Tests: HabitRecommendationEngineTests (14 tests), QuizViewModelTests (12 tests)

**Modified files:**
- SettingsView: Habits section (manage + retake quiz)
- DashboardView: DashboardHabitCard between stats and quote
- SessionCompleteView: WorthyHabitPrompt between outcome and return button
- project.pbxproj: 11 new source files, 2 new groups (Quiz, Habits)

## Recent Changes (2026-05-04 / 2026-05-05)

### Security Hardening — COMPLETE

| # | Severity | Finding | Status |
|---|----------|---------|--------|
| 1 | CRITICAL | 4 Plaid Cloud Functions unauthenticated (onRequest) | ✅ Converted to onCall |
| 2 | CRITICAL | 17 npm vulnerabilities (1 critical protobufjs) | ✅ Critical/high fixed (11 moderate/low remain — upstream) |
| 3 | HIGH | No Firestore rules for plaidItems subcollection | ✅ Rules deployed |
| 4 | HIGH | No account deletion flow | ✅ deleteAccount Cloud Function + Settings UI |
| 5 | HIGH | Node.js 20 runtime deprecated | ✅ Upgraded to Node.js 22 |
| 6 | MEDIUM | Email/password MFA gap | ⬜ Policy decision (consider Apple-only auth) |
| 7 | MEDIUM | publicToken persisted in LinkedAccount | ✅ Removed from model |
| 8 | LOW | No formal policy documents | ⬜ Draft before Plaid review |

**Files changed (2026-05-05):**
- `backend/functions/index.js` — 4 onRequest→onCall, deleteAccount function added, onRequest import removed
- `backend/functions/package.json` — Node 22, firebase-admin ^13, firebase-functions ^6
- `backend/firebase.json` — nodejs22 runtime
- `backend/firestore.rules` — plaidItems deny-all, transfers scoped to owner
- `backend/public/oauth/index.html` — blank OAuth landing page (NEW)
- `backend/public/.well-known/apple-app-site-association` — added /oauth path
- `Tithe/Services/BankConnectionService.swift` — URLSession→httpsCallable, FirebaseFunctions import
- `Tithe/Services/SavingsConsequenceService.swift` — URLSession→httpsCallable
- `Tithe/Services/PlaidConfiguration.swift` — removed 4 dead URL properties
- `Tithe/Services/AuthService.swift` — deleteAccount() method, FirebaseFunctions import
- `Tithe/Models/LinkedAccount.swift` — removed publicToken field
- `Tithe/Screens/SettingsView.swift` — Delete Account button + confirmation dialog
- `Tithe/OnboardingState.swift` — reset() method for account deletion cleanup
- `Tithe/TitheApp.swift` — Plaid OAuth Universal Link routing

**Commits:**
- `ffbc343` — security: harden Plaid Cloud Functions + add account deletion (14 files)
- `1dd1287` — feat: route Plaid OAuth Universal Link to bank service

**Deployed:**
- All 11 Cloud Functions on Node.js 22 (createLinkToken, exchangePublicToken, initiateTransfer, createRelinkToken, onSessionEvent, onConsequenceRecord, rollupStats, generateInviteToken, resolveInviteToken, keepAliveReviewer, deleteAccount)
- Firestore rules (plaidItems + transfers locked down)
- Firebase Hosting (AASA + OAuth landing page)

### Plaid Production Onboarding — SUBMITTED
- OAuth redirect URI registered: https://app.takeyourtithe.com/oauth
- MSA signed
- Security questionnaire completed
- Application submitted for production approval

### Infrastructure
- Xcode project consolidated from ~/Desktop/Tithe/ to ~/Tithe/Tithe.xcodeproj
- Build verified — 0 errors, 2 warnings (cosmetic)
- Delete Account UI verified on simulator

## Performance Metrics

**Velocity (v1.0 baseline):**
- Total plans completed: 22
- Average duration: 12 min
- Total execution time: ~4.4 hours

**By Phase (v1.0):**

| Phase | Plans | Total | Avg/Plan |
|-------|-------|-------|----------|
| 01-app-group-infrastructure | 2 | ~20 min | 10 min |
| 02-session-data-persistence | 4 | ~55 min | 14 min |
| 03-session-management-service | 3 | ~22 min | 7 min |
| 03.1-ui-design-audit-polish | 4 | ~20 min | 5 min |
| 04-focus-enforcement | 3 | ~24 min | 8 min |
| 05-shield-ui-branding | 1 | 6 min | 6 min |
| 06-consequence-execution | 3 | ~28 min | 9 min |
| 07-ledger-pre-launch-hardening | 2 | ~55 min | 28 min |
| 08-auth-swiftdata-foundation | 4 | 71 min | 18 min |
| 09-storekit-2-paywall | 3 | 25 min | 8 min |
| 12-plaid-ach-settings-notifications | 4 | 97 min | 24 min |
| 13-community-tab | 3 | 33 min | 11 min |

## Accumulated Context

### Pending Todos

- 1 pending — /gsd:check-todos to review
- **Comprehensive UI UX audit and improvement** (ui) — multi-pass audit of all screens against NVA brand identity, UX best practices, design system compliance, copy voice, and accessibility

### Blockers/Concerns (2026-06-04)

Three external launch gates (see LAUNCH-ROADMAP.md):
- **Dwolla PRODUCTION approval** (gate 1) — the hard gate for real money.
- **Apple Family Controls distribution approval** (gate 2, #44) — blocks TestFlight upload.
- **Google OAuth verification** (gate 3, NEW) — blocks Google Calendar at launch; itself blocked on the website going live + the Calendar privacy clause (#60/#61).
- **8 counsel items** unresolved (.planning/COUNSEL-HANDOFF.md; state money-transmitter licensing is #1).
- **Logo/icon/font assets** from the design team — blocks brand logo/font implementation.
- ~~Plaid production approval~~ APPROVED. ~~Branding deliverables for color/type~~ done (logo/fonts still pending).

## Session Continuity

Last session: 2026-06-05 (resumed same day)
Stopped at: PAUSED after GCal Phase 1 hardening + sandbox deploy, investments graceful failure (all 4 link paths), investment copy/ToS drafts (counsel-gated), and Starting Schedule Phase 1 (flow + Settings + end-of-onboarding placement). Branch ui-ux-audit-polish 14 commits ahead of origin, UNPUSHED.
Resume file: .planning/HANDOFF.json + .planning/.continue-here.md (both refreshed 2026-06-05)
Next: founder pushes; routes ToS+copy to counsel; runs DEVICE_TEST_CHECKLIST Phase 8 (money) + 9 (Starting Schedule). In-repo: GCal Phase 2 (needs go-ahead), apply blessed copy (#70/#75), #49, or #51.
