# While you were away — 2026-06-05

Safe, sandbox-only work. No production deploys, no pushes, no device-dependent steps.
Everything below builds green and is committed to `ui-ux-audit-polish` (now **6 commits
ahead of origin** — you push when ready; agent stays push-blocked on the money repo).

---

## What landed (5 commits + 1 sandbox deploy)

### 1. Consolidated GCal Phase 1 + investment review fixes — `2f7baa3`
From the security-reviewer + swift-reviewer passes on today's code. No CRITICALs in either;
PKCE, server-only refresh token, and the deny-all `integrations` rule were confirmed correct.

- **Backend** (`connectGoogleCalendar` / `getGoogleAccessToken`):
  - H1 — stop leaking raw Google OAuth error from token refresh (log detail server-side, throw opaque message)
  - H2 — `connectGoogleCalendar` is now **idempotent**: a reconnect reuses the existing Tithe calendar instead of orphaning a duplicate
  - new — `getGoogleCalendarStatus` callable (lets the client hydrate connect state)
  - M1 — documented `GOOGLE_OAUTH_*` vars in `.env.example`; M2 — uid-from-auth JSDoc; L2 — dropped calendar id from log
- **iOS** (`GoogleCalendarService` / `SettingsView` / `Screen9B` / `TitheLogger`):
  - H1 — domain-guard the user-cancel check; H2 — main-actor callback + release `authSession` in every path + cancel any prior session on reconnect + robust presentation anchor
  - H3 — `refreshStatus()` + a Settings `.task` hydrate the connect row after an app restart
  - M2 — OAuth failures logged via new `TitheLog.calendar`
  - M4 — **Screen9B**: live-mode no longer links the destination optimistically; commits `linkedDestinationAccount` only after the Dwolla funding source succeeds, with a "Setting up transfers…" indicator so Continue can't appear mid-flight

### 2. Settings destination re-link graceful failure — `20c34ed`
Settings re-link was setting the account optimistically and discarding the funding-source
result — a non-ACH-routable account would silently leave the UI showing the new account while
`dwollaDestFundingUrl` still pointed at the old one. Now reverts to the prior account + surfaces
an error on failure, so the displayed destination always matches the real rail.

### 3. Concurrent re-link race + skip-during-verify — `335bfa3`
An **independent swift-reviewer pass on my own fixes** caught a real money-invariant race I'd
introduced: `bankService.reset()` re-enabled the Change button immediately, so two re-link Tasks
could run concurrently and leave UI/rail out of sync. Fixed with an `isDestinationLinking`
in-flight guard (disables the destination Change control until the first resolves). Also hid the
Screen9B skip button during verification (H2) and clear the re-link error on revoke (L2).
*Money-safety note: no transfer fires without the separate ACH consent step — this was a
UI/rail-consistency class of bug, not a money-movement bug.*

### 4 & 5. Review docs — `(this commit)`
- `.planning/INVESTMENT-COPY-COMPLIANCE-REVIEW.md` — tithe-legal-compliance memo
- `.planning/INVESTMENT-COPY-REWRITES.md` — tithe-copywriter compliant rewrite spec

### Sandbox deploy
`connectGoogleCalendar` (updated) + `getGoogleCalendarStatus` (new) deployed to
`tithe-app-192e5`, us-central1, nodejs22. Confirmed live via `firebase functions:list`.

---

## Needs you (or counsel)

1. **Push** the branch (6 commits ahead) — `git push` on `ui-ux-audit-polish`.
2. **Investment copy — counsel + copywriter blessing (#70).** Two HIGH compliance flags found:
   - `OnboardingState.swift` `DestinationType.investments.subtitle` = **"Grow your future."** (implies returns)
   - `UpsellModalView.swift` paywall = **"That's $X invested in your future."** (dollar + "invested" = highest-risk string)
   - Plus "savings"-hardcoded strings that mis-describe an investments destination (LedgerView, Screen6, Screen9A).
   - "Funding your future" = **likely OK** but counsel must confirm in writing; rule: don't place it next to a dollar amount, always pair with transfer framing. 3 alt taglines proposed.
   - The exact compliant replacement strings are in `INVESTMENT-COPY-REWRITES.md`, ready to paste once counsel signs off. **I did not change any app copy** — that's yours + the copywriter's + counsel's call.
3. **On-device sandbox tests** (can't run without your device) — per `DEVICE_TEST_CHECKLIST.md` Phase 8:
   - Savings destination links + advances; investment (brokerage cash) account links;
     a non-ACH-routable brokerage account fails gracefully (error shown, no false "linked" state, Continue stays hidden).
   - Settings destination re-link: change to a bad account → reverts + error; change to a good one → updates.
   - Google Calendar connect from Settings → consent → "Connected"; relaunch app → row still shows Connected (hydration).
4. **Google OAuth verification (#60)** — console config + submission (you).
5. **Counsel pieces in flight** — `COUNSEL-HANDOFF.md` #9 (GCal Limited Use) + #10 (investment destination, get the 2026-06-05 verbal OK in writing).

---

## Deliberately deferred (with reasons)

- **Screen9B SOURCE-path block-on-failure** — the checking-account source still advances even if
  its funding source fails. Lower risk (checking accounts are ~always ACH-routable) and it needs a
  verifying state on the `.linkChecking` step; logged under #69(a). Do during device testing.
- **`@preconcurrency` on the OAuth presentation-anchor conformance (review M1)** — correct for a
  future Swift 6 strict-concurrency toolchain, but the build is currently clean of concurrency
  warnings, so adding it now risks a "no-effect" warning. Revisit when the toolchain moves.
- **GCal Phases 2–7** (two-way sync, in-flight lock, stakes, disconnect/data-deletion) — you
  scoped Phase 1 only. Phases 4 + 7 must land before the #61 privacy clause publishes.

---

## State of the named tasks

- #69 Investments destination — onboarding + Settings graceful failure **done**; remaining = source-path block + device verification.
- #70 Investment copy — legal memo + rewrite spec **done**; remaining = counsel/copywriter blessing, then apply blessed strings + destination-aware Ledger/Screen6/Screen9A text.
- #59 GCal — Phase 1 done (backend + iOS, deployed sandbox); Phases 2–7 remaining.
- #49 App Store listing — draft done; investment framing now has the compliance memo to resolve against.
