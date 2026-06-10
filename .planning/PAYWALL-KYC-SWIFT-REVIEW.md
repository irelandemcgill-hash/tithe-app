# Swift Review — Paywall / KYC / Subscription bundle

**Status:** REPORT ONLY — no fixes applied (founder deferred 2026-06-07).
**Re-verify before acting:** findings are pinned to a commit range; confirm the cited lines still match before fixing.

## Scope
- **Reviewed range:** `90d0282..HEAD` (the 4-commit paywall/KYC/subscription hardening bundle = task #76 + #77)
- **Files:** `Tithe/Services/SubscriptionService.swift`, `Tithe/Screens/Screen13_Paywall.swift`, `Tithe/Screens/Paywall/PaywallView.swift`, `Tithe/Screens/Screen9A_KYCCollection.swift`, `Tithe-SK.storekit`
- **Reviewer:** swift-reviewer agent + manual verification of H1/H2/M2 against source
- **Date:** 2026-06-07 (branch `ui-ux-audit-polish`)
- **Origin:** founder ran `/go-review`; no Go in repo, so ran the Swift analog on the real changes.

## Verdict
**WARN** — 0 CRITICAL · 2 HIGH · 5 MEDIUM · 4 LOW.

The trust-critical parts are clean and were manually confirmed:
- ✅ Trial-window fix correct — just-onboarded users can't hit the false hard-paywall; genuinely-expired users still flip.
- ✅ SSN/KYC privacy sound — `ssnLast4` lives only in local `@State`, snapshotted into the single Dwolla call, never persisted/logged. Consent gate (`canSubmit = isFormValid && hasAcceptedDwollaTerms`) can't be bypassed.
- ✅ Concurrency correct — `@MainActor`-isolated, `[weak self]` in updates listener, no races.

---

## Action-worthy (verified accurate as of 90d0282..HEAD)

### H1 — PaywallView (trial-expired gate) lacks entry refresh — REAL
`Tithe/Screens/Paywall/PaywallView.swift` ~line 99 (`.task`).
Screen13 got `refreshSubscriptionStatus()` in its `.task` else-branch; PaywallView only calls `setup()` when `products.isEmpty`, with no else. A just-renewed subscriber reaching Gate 3 with stale `isSubscribed=false` sees a paywall flash until the `Transaction.updates` listener fires (realistic on foreground-after-background renewal; cold launch is covered by `TitheApp.setup()`).
**Fix:** add an `else { await subscriptionService.refreshSubscriptionStatus() }` branch, mirroring Screen13:163-171.

### M2 — Hardcoded `14` for notification expiry — REAL
`Tithe/Services/SubscriptionService.swift:336` uses `value: 14`, while line 317 uses `Self.trialDurationDays` for the gating `trialEnd`. Diverges if trial length changes in App Store Connect.
**Fix:** `value: Self.trialDurationDays`.

### H2 / L3 — PaywallView.handlePurchase non-exhaustive — BORDERLINE (works today)
`Tithe/Screens/Paywall/PaywallView.swift:305` matches only `.pending`; `.subscribed`/`.cancelled` are implicit. **Correct by design today** — `TitheApp.swift:266-269` Gate 3 is a reactive root conditional, so when `isSubscribed` flips true the gate replaces PaywallView automatically. Risk is future fragility (e.g., if PaywallView is ever embedded in a sheet/NavigationStack) and a future 4th `PurchaseOutcome` case being silently dropped.
**Fix (defensive consistency):** use an exhaustive `switch` like Screen13:296-311.

> Suggested bundle if/when addressed: H1 + M2 + H2-switch together (~10 min, all mirror patterns already merged in Screen13).

---

## Polish (lower priority)

- **M1** `SubscriptionService.swift` ~192-204 — `PurchaseOutcome` enum doc comment is interleaved with the `purchase()` doc comment; Docc will misattribute it. Move enum to its own MARK above `purchase()`.
- **M3** `Screen13_Paywall.swift` ~296-317 — set `isLoading = false` before `advancePastPaywall()` in the `.subscribed` case (ordering; cosmetic given the view is torn down).
- **M4** `PaywallView.swift` ~317-323 — `handleRestore()` gives no feedback when restore finds nothing; add a "No active subscription found for this Apple ID." message.
- **M5** `Screen13_Paywall.swift` ~161-183 — entry `.task` can double-call `setup()` racing `TitheApp`'s own `.task`; harmless (`@MainActor` serializes) but consider a `setupIfNeeded()`.
- **L1** `SubscriptionService.swift:208` — `purchaseError` never set on the throw path (callers fall back to `error.localizedDescription`); either remove the property or set it in catch.
- **L2** `SubscriptionService.swift:259` — `@unknown default: return .cancelled` is fine; add a comment explaining why `.cancelled` over `.pending`.
- **L4** `Screen9A_KYCCollection.swift:137` — the `onDark: true` fix (#77) was needed because `onDark` defaults to `false`. Consider making `onDark` required on `TitheConsentRow`, or add a `#Preview` on the dark onboarding background to catch this class of regression.
