# Tithe Weekly Quality Audit — 2026-07-20

All findings below labeled **CONFIRMED** were verified against source code before inclusion. Rejected candidates are listed at the end as **FALSE POSITIVE** with rejection rationale so future scans can tune them out. Findings that could not be verified this week are counted under "unverified overflow" per dimension and are not reported as violations.

## Summary

| Dimension | Scanned | Confirmed | High | Medium | Low | Rejected (FP) | Unverified Overflow |
|---|---|---|---|---|---|---|---|
| Tokens | 12 | 10 | 1 | 9 | 0 | 2 | 0 |
| Voice | 7 | 4 | 3 | 0 | 1 | 3 | 0 |
| Accessibility | 18 | 10 | 3 | 7 | 0 | 2 | 6 |
| Silent Failures | 23 | 11 | 6 | 5 | 0 | 1 | 11 |
| **Total** | **60** | **35** | **13** | **21** | **1** | **8** | **17** |

---

## 1. Design Tokens (10 confirmed)

Rule basis: Tithe CLAUDE.md — all colors via `TitheColors.*` tokens, never `Color(hex:)` in Screens/, Views/, Components/; all fonts via `TitheTypography.*`, never `.custom("fontName")` directly.

1. **[HIGH — CONFIRMED]** `Tithe/Screens/AuditFlowView.swift:315` — `Color(hex: "#DDE7F4")` mixed with `AppColor.mist` in the AuditMistGround gradient; no token backs #DDE7F4 and the code is not DEBUG-gated (only DEBUG block is lines 263-275). Fix: mint a token (or map to the nearest existing mist-family token) and reference it.
2. **[MEDIUM — CONFIRMED]** `Tithe/Components/TitheSuedeControls.swift:60` — `Font.custom("NeueHaasDisplay-Mediu", size: 14.5, relativeTo: .callout)` exactly duplicates `TitheTypography.suedeCTA` (TitheDesignSystem.swift:391). Fix: replace with the token. (Note: "Mediu" is the font's real PostScript name, not a typo.)
3. **[MEDIUM — CONFIRMED]** `Tithe/Components/TitheSuedeControls.swift:32` — `Font.custom("NeueHaasDisplay-Bold", size: 24, relativeTo: .title2)` on the SuedeInfoSheet title. Fix: use or add a `TitheTypography.*` sheet-title token.
4. **[MEDIUM — CONFIRMED]** `Tithe/Screens/AuditPlatformSelectionView.swift:91` — `Font.custom("NeueHaasDisplay-Bold", size: 17.5, relativeTo: .body)` on the platform row label; 17.5pt is an off-scale one-off. Fix: replace with an on-scale typography token.
5. **[MEDIUM — CONFIRMED]** `Tithe/Components/TemperatureWash.swift:20` — `Color(hex: "#271B1B")` in the live CommitmentCover gradient duplicates `AppColor.deepEspresso`. Fix: reference the token so palette edits propagate.
6. **[MEDIUM — CONFIRMED]** `Tithe/Components/TemperatureWash.swift:19` — `Color(hex: "#34251F")` gradient stop, no backing token. Fix: mint a token for the CommitmentCover gradient stops.
7. **[MEDIUM — CONFIRMED]** `Tithe/Components/TemperatureWash.swift:21` — `Color(hex: "#1D1413")` gradient stop, no backing token; same view already uses `AppColor.cream`, so the token layer exists and is bypassed here. Fix: tokenize alongside item 6.
8. **[MEDIUM — CONFIRMED]** `Tithe/Components/TitheSuedeBackground.swift:244` — `TitheSuedeChrome.progressTrack = Color(hex: "1E1515").opacity(0.22)` duplicates `TitheColors.espressoDeep`; adjacent lines 239/245 already use the token. Fix: `TitheColors.espressoDeep.opacity(0.22)`.
9. **[MEDIUM — CONFIRMED]** `Tithe/Components/TitheSuedeBackground.swift:45` — `Color(hex: "141E2D").opacity(0.32)` sheen gradient stop in the production body; no token, no documented exception. Fix: tokenize.
10. **[MEDIUM — CONFIRMED]** `Tithe/Components/TitheSuedeBackground.swift:57` — `Color(hex: "2C3C52").opacity(0.55)` vignette gradient stop; no backing token, no exception comment. Fix: tokenize.

Suggested batch: items 5-7 and 8-10 are two small tokenization passes (TemperatureWash and TitheSuedeBackground) that can each land as a single commit.

---

## 2. Brand Voice (4 confirmed)

Rule basis: CopyBank.swift voice header and CLAUDE.md — the app notices, it does not coach; no motivational cliches; no em dashes, exclamation points, or emoji in user-facing text; notification copy centralized in the locked Copy bank.

1. **[HIGH — CONFIRMED]** `Tithe/Services/NotificationService.swift:290` — schedule-reminder push ends with "Time to show up." — coaching register, and the string is hardcoded outside the CMO-locked Copy enum. Fix: drop the coaching sentence, move the string into the Copy bank.
2. **[HIGH — CONFIRMED]** `Tithe/Services/NotificationService.swift:353` — weekly summary body: "Another week of showing up. Check your session history to see how far you've come." Stacked motivational cliche, fires every Sunday 7pm. Fix: rewrite in observational register (state the fact, point to history) and source from the Copy bank.
3. **[HIGH — CONFIRMED]** `Tithe/Screens/SettingsView.swift:516` — em dash in live confirmationDialog body copy ("...linking accounts — a few guided minutes."). Only live-surface em-dash violation in the app. Fix: rewrite as two sentences or use a period.
4. **[LOW — CONFIRMED]** `Tithe/Views/FitnessRingPrototypeView.swift:33` (also line 20) — em dashes in rendered Text; prototype not user-reachable today but compiled without a DEBUG gate, and line 33's copy is the likely carry-forward for the real fitness unlock screen (task #88). Fix: correct the string now so it does not ship verbatim.

---

## 3. Accessibility (10 confirmed)

1. **[HIGH — CONFIRMED]** `Tithe/Components/AppControls.swift:378` — FieldRow's `.accessibilityElement(children: .combine)` collapses live TextFields into static VoiceOver elements; used across the KYC onboarding fields (Screen9A_KYCCollection.swift:91-134), blocking screen-reader editing of required fields. Fix: use `.contain` (or label the TextField directly) when the value slot is interactive.
2. **[HIGH — CONFIRMED]** `Tithe/Components/AppControls.swift:751` — SlideToAct's "Step away" custom accessibilityAction is attached to a `.contain` container, not a focusable element; VoiceOver focus lands on "Keep going" which lacks the action, so the consequence-confirm path can be unreachable, and the drag gesture has no Voice Control/Switch Control fallback. Fix: attach the action to a focusable element (single-element container with label, or `.isAdjustable` knob).
3. **[HIGH — CONFIRMED]** `Tithe/Components/AppControls.swift:525` — SilverCard pins to a fixed 156pt height and clips while its subtitle scales with Dynamic Type, so accessibility text sizes get clipped on the Screen6_Redirect path picker. (Verification note: the 26pt title at line 514 also scales by default, worsening clipping, and separately violates the no-direct-`.custom` rule.) Fix: replace the fixed frame with `minHeight` and let the card grow.
4. **[MEDIUM — CONFIRMED]** `Tithe/Screens/DashboardView.swift:510` — the only Settings route from the dashboard is a bare 20pt `person.circle` NavigationLink label, ~20-24pt hit target vs the 44pt minimum. Fix: add `.frame(width: 44, height: 44)` + `.contentShape`.
5. **[MEDIUM — CONFIRMED]** `Tithe/Components/AppControls.swift:629` — SegmentedRating segments use `minHeight: 36` (under 44pt) on the audit frequency control; `lineLimit(1)` + `minimumScaleFactor(0.8)` shrink labels under Dynamic Type. Fix: raise to `minHeight: 44` and allow wrapping/growth.
6. **[MEDIUM — CONFIRMED]** `Tithe/Screens/SessionSetupView.swift:309` — recommendation-card dismiss xmark has a 28x28pt frame + matching contentShape. Fix: expand frame/contentShape to 44x44 (sibling control at line 273 already uses minHeight: 44).
7. **[MEDIUM — CONFIRMED]** `Tithe/Screens/Screen9_Amount.swift:69` — StakeDial's entire drag/tap surface is `.frame(height: 24)` on the money-amount onboarding screen; the adjustable action covers VoiceOver but not motor-impaired direct touch. Fix: grow the hit area to >= 44pt (pad before contentShape) while keeping the 24pt visual.
8. **[MEDIUM — CONFIRMED]** `Tithe/Screens/Quiz/QuizScreen1_WhatMatters.swift:81` — `quizProgress(step:of:)` renders bare Rectangles with no accessibilityLabel/Value or accessibilityHidden; used on all four quiz screens, so VoiceOver never hears "step X of 4". Fix: mark the bar as a single element with label "Step X of 4".
9. **[MEDIUM — CONFIRMED]** `Tithe/Screens/Auth/SignInView.swift:53` — auth error appears with no AccessibilityNotification announcement, and the full-screen loading overlay (lines 65-70) shows an unlabeled ProgressView. Fix: post an announcement on error, add "Signing in" accessibilityLabel to the overlay.
10. **[MEDIUM — CONFIRMED]** `Tithe/Components/AppControls.swift:715` — SlideToAct knob's `arrow.right` symbol lacks `.accessibilityHidden(true)` (reads as meaningless "Arrow Right"), and the "Step away" label at lines 684-690 stays in the accessibility tree at opacity 0. Fix: hide both decorative elements from VoiceOver.

**Unverified overflow:** 6 additional a11y candidates were scanned but not verified this week; they are excluded from the counts above and carry no verdict. They should be re-queued for next week's verification pass.

---

## 4. Silent Failures (11 confirmed)

Rule basis: ECC common/coding-style.md — handle errors explicitly at every level, never silently swallow errors. Findings marked "proposal only" touch money paths; per audit policy they are reported with a fix direction but no code change was made.

1. **[HIGH — CONFIRMED, money-path, proposal only]** `Tithe/Services/ConsequenceStore.swift:50` — `loadAll()` maps decode failure to `[]` via `try?`; `append()`/`update()` write that back, so one transient decode failure lets the next append overwrite the entire money-obligation ledger and `outstandingTotal()` reads 0. Fix: distinguish "no data" from "decode failed", log loudly, refuse to write over a store that failed to decode.
2. **[HIGH — CONFIRMED, money-path, proposal only]** `Tithe/Services/KeychainService.swift:55` (also 99) — `SecItemAdd` OSStatus discarded after the preceding delete already ran; a failed add leaves no linked bank account persisted with zero logging and a Void return. Fix: capture status, log on != errSecSuccess, return Bool or throw.
3. **[HIGH — CONFIRMED, money-path, proposal only]** `Tithe/Services/LinkedAccountStore.swift:65` — migration saves via the unverified KeychainService.save then immediately deletes the legacy copy (lines 66/74/83); a silent save failure destroys the only copy of the linked account. Fix: clear legacy storage only after the new keyed entry reads back successfully.
4. **[HIGH — CONFIRMED, money-path, proposal only]** `Tithe/Services/BankConnectionService.swift:276` — `exchangePublicToken()` catches backend failure, logs, and returns Void with no state change; user believes bank is linked, but no Plaid access token exists and every future debit fails as a much-later `needsRelink`. Fix: set a published error/relink state (mirroring `linkState = .error` at line 245) so Screen9B can surface a retry.
5. **[HIGH — CONFIRMED, money-path, proposal only]** `Tithe/Services/SubscriptionService.swift:289` — `restore()` swallows `AppStore.sync()` failure with `try?`; the App-Store-required Restore Purchases button becomes a silent dead-end tap. Fix: catch and set the existing published `purchaseError` so the paywall shows a retry.
6. **[HIGH — CONFIRMED]** `Tithe/Services/ShieldEnforcementService.swift:88` — `reapplyShields()` bare-returns when blockedAppsData is missing or fails `try?` decode; after "Stay Focused" in Gate 2 the user believes blocking resumed but apps stay unshielded for the rest of the session. Fix: log (matching startMonitoring's convention) and signal the caller so session UI can react.
7. **[MEDIUM — CONFIRMED, money-path, proposal only]** `Tithe/Services/DonationService.swift:176` (also 181) — `saveLastDonation()`/`saveSelectedCharity()` silently return on encode failure; a completed donation record or the charity selection the settle flow requires is dropped without a trace. Fix: log both failures at minimum.
8. **[MEDIUM — CONFIRMED]** `Tithe/Services/SessionStore.swift:112` — `save()` silently returns on encode failure; compounding, `load()` (line 118) maps decode failure to `[]`, after which the next save overwrites the blob and permanently erases full session history (streaks, stats, ledger inputs). Fix: log encode failures; on decode failure, preserve the blob rather than treating it as empty.
9. **[MEDIUM — CONFIRMED]** `Tithe/Services/SessionService.swift:207` — FamilyActivitySelection is written to the App Group only inside `if let encoded = try? ...` with no else/log; on failure the session starts anyway and the shield extension, Gate 2 reapply, calendar sessions, and watch check read stale/missing data. Fix: log and abort or surface the failure before starting the session.
10. **[MEDIUM — CONFIRMED]** `Tithe/Services/FitnessConsequenceService.swift:289` — `persistCarryForwardDebt()` writes only inside `if let data = try? encode` with no else/log; an owed fitness debt silently evaporates and is never enforced. Fix: add the do/catch + log pattern the same file already uses for Attention Ledger stamps.
11. **[MEDIUM — CONFIRMED]** `Tithe/Services/CalendarService.swift:188` — `try? taskScheduler.submit(request)` swallows BGTaskScheduler errors; since the rescan chain reschedules itself from the BG task handler, one failed submit permanently kills calendar-triggered sessions until relaunch. Fix: log the thrown error and add a foreground-resubmit fallback.

**Unverified overflow:** 11 additional silent-failure candidates were scanned but not verified this week; excluded from counts, no verdict assigned. Re-queue for next week.

---

## Rejected as False Positives (8)

Listed so future scans tune out these patterns.

| # | Status | Dimension | Location | Why rejected |
|---|---|---|---|---|
| 1 | FALSE POSITIVE | tokens | `Tithe/Screens/Screen3_SignIn.swift:155` | Lines 141-142 document black + system font as the sanctioned exception for the Apple sign-in surface (HIG styling); line 151 is SF Symbol sizing, which is allowed. |
| 2 | FALSE POSITIVE | tokens | `Tithe/Design/AppDesignSystem.swift:39` | Raw hexes in Design/ are outside the restricted directories (rule covers Screens/, Views/, Components/); file header documents it as the sanctioned successor design system in a deliberate migration state. Dual-token-file drift is a hygiene observation, not a violation. |
| 3 | FALSE POSITIVE | voice | `Tithe/Screens/Screen3_SignIn.swift:155` | Same sanctioned Apple sign-in exception, documented in-code. Optional follow-up: add one line to CLAUDE.md codifying the exception to remove ambiguity. |
| 4 | FALSE POSITIVE | voice | `Tithe/Components/AppControls.swift:656` | "Keep going" is a functional action label paired with "Step away", not a motivational cliche of the banned class; swapping to "Stay" is polish, not a rule fix. |
| 5 | FALSE POSITIVE | voice | `Tithe/RedesignRootTabView.swift:126` | Em dashes exist but the view is explicitly staged/not-live, unreferenced, and the strings are developer-facing placeholder scaffolding no user can reach. |
| 6 | FALSE POSITIVE | a11y | `Tithe/Design/AppDesignSystem.swift:140` | Display/numeral tiers deliberately omit `relativeTo` (hand-tuned tracking/leading, two-tier scheme with body tokens scaling); no repo rule mandates Dynamic Type on display type. Worth raising to a11y-architect as an observation, not a violation. |
| 7 | FALSE POSITIVE | a11y | `Tithe/Screens/Habits/WorthyHabitPrompt.swift:72` | Mechanism claim wrong: SwiftUI Buttons auto-combine label children, so the SF Symbol is not a separate VoiceOver element; completed state is announced via `.disabled`; no codified 44pt rule breach as described. Minor polish only (explicit `.accessibilityValue("completed")`). |
| 8 | FALSE POSITIVE | silent-failures | `Tithe/Services/AuditService.swift:409` | The `try?` encode cannot realistically fail: encoded value is a pure `[String: [[String: String]]]` with no non-conforming floats or throwing Encodable paths, and restore falls back gracefully. Style-only concern; claimed data loss cannot occur. |

---

## Recommended fix order

1. Silent-failure HIGHs on money paths (items 1-5) plus ShieldEnforcementService — these are trust-critical and mostly small logging/state-surfacing changes; money-path items remain proposal-only pending owner sign-off.
2. Voice HIGHs — three one-line copy fixes; also move the two NotificationService strings into the locked Copy bank.
3. A11y HIGHs — FieldRow `.combine`, SlideToAct action attachment, SilverCard fixed height; all in AppControls.swift so they can land as one reviewed pass.
4. Token MEDIUMs — two batch tokenization commits (TemperatureWash, TitheSuedeBackground) plus the four one-off font/color fixes.
5. Re-queue the 17 unverified overflow candidates (6 a11y, 11 silent-failures) for next week's verification pass.

---

## Deferred to next week's review (2026-07-27)

- **CMO review of `CopyBank.Notifications`** — the two strings added in commit 9b3221a (`scheduleReminderBody`, `weeklySummaryBody`) carry `// pending review` markers and ship-block on CMO sign-off. Founder deferred the review on 2026-07-20 ("skip the copybank review for now and mark as a review for next week").
- **17 unverified-overflow candidates** (6 a11y, 11 silent-failures) from this run's Scan phase — re-verify in the next `/tithe-audit` pass.
- **UpsellModalView has no Restore Purchases affordance** (found 2026-07-21 while wiring restore-error display; the other two paywall surfaces have it). SubscriptionService's own comments cite Guideline 3.1.1 on always exposing Restore. Triage whether this surface needs one — new UI, so founder/design call, routed through tithe-product-designer if pursued.
