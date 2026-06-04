# Real-Money Go-Live — Legal/Compliance Readiness Tracker

> From the `tithe-legal-compliance` assessment, 2026-06-03. **Not legal advice** — items in "Needs qualified counsel" must be reviewed by a licensed attorney / payments compliance professional / Dwolla's compliance team before real money moves.

**Overall: NO-GO** until the blockers below clear. Hard external gate: **Dwolla production approval not yet issued** — no real money can move without it.

## Domain verdicts
| Domain | Call | Core blockers |
|---|---|---|
| Dwolla / Nacha | NO-GO | prod approval (gate) · ACH auth gaps · no server-side acceptance record |
| App Store | NO-GO (prod-rails build) | Guideline 3.2.1(viii) submission-entity · 4.10 Screen Time monetization · listing accuracy |
| Privacy / ToS | NO-GO | SSN undisclosed · incomplete Dwolla categories · no CCPA · revocation promise unmet |
| Family Controls | CONDITIONAL | undisclosed 3-strike subscription-termination · prod entitlement unconfirmed |

## Fixed this session (committed)
- [x] **Hard-fail on missing ACH authorization** — removed the generic fallback string in `SettlementService` (→ `.needsRelink`) and `ConsequenceService` (→ records `.owed`). No debit ever proceeds on boilerplate auth text.
- [x] **ACH authorization text** now names a real revocation contact (support@takeyourtithe.com) instead of promising a Settings action that doesn't exist (`Screen9B_LinkAccounts.swift`).
- [x] **App Store description** corrected — no longer claims transfers happen "via Plaid" (Dwolla moves money; Plaid verifies) (`AppStoreMetadata.md`).
- [x] **Privacy-policy clauses drafted** for the website (SSN, Dwolla data, retention, CCPA) — see `PRIVACY-POLICY-DRAFT-CLAUSES.md`. Founder publishes after counsel review.

## Remaining engineering / product (founder-actionable, sequenced)
- [x] **Server-side acceptance records (L1, done — commit 9f61202)** — `recordConsent` Cloud Function writes `users/{uid}/consents` with IP + server timestamp; Screen9A records `dwolla_tos`, Screen9B records `ach_authorization`. Deployed to sandbox. (Device-local copies + per-transfer `authorizationText` retained as fallbacks.)
- [x] **Revoke / remove-account action in Settings (L2, done — commit 6ab9372)** — `revokeBankAuthorization` Cloud Function removes both Dwolla funding sources + clears stored URLs + writes an `ach_revocation` record; Settings has a destructive "Remove linked accounts" action that also clears POA. Auth text updated to cite the Settings path. Deployed to sandbox. Already-owed obligations left intact.
- [x] **L3 — 3-strike disclosure (done)** — `Screen7_FamilyControlsPriming` "Why this matters" sheet now discloses that revoking the permission during an active session = a strike, and three strikes revokes membership. ToS clause drafted for the website in `PRIVACY-POLICY-DRAFT-CLAUSES.md` (pending counsel on the billing consequence).
- [x] **L4 — KYC status handling (done)** — `BankConnectionService.createDwollaCustomer` now returns a `DwollaCustomerResult` (verified/unverified/retry/needsDocument/suspended/failed); `Screen9A` only advances on `.verified` and surfaces each state with distinct copy.
- [x] **L5.1 — tightened FC disclosure (done)** — Screen7 "no data leaves your device" scoped to app-selection data ("Your app selections stay on your device — Tithe never sees them").
- [ ] **L5.2 — production provisioning profile** — entitlement `com.apple.developer.family-controls` is declared in all four `.entitlements` files ✅; **manual check still needed**: confirm the App Store *distribution* provisioning profile grants it (Apple Developer portal / Xcode signing).
- [x] **L5.3 — Cloud Functions log audit (PASS, no change)** — `createDwollaCustomer` logs only `uid` / `status` / `error.message`; SSN is never written to `console.log`/`console.error`.
- [x] **L5.4 — ToS/privacy URL unified (done)** — App Store metadata changed `app.takeyourtithe.com/{terms,privacy}` → `takeyourtithe.com/{terms,privacy}` to match the in-app links (`TermsOfServiceView`/`PrivacyPolicyView`/`LegalConsentView`). *Team: confirm the pages actually resolve at `takeyourtithe.com`.*
- [x] **L6 — App Store review notes (done)** — added Guideline 4.10 (Screen Time not monetized; subscription = whole service) and 3.2.1(viii) (Tithe is a tech platform; Dwolla moves money; me-to-me ACH) responses to `AppStoreMetadata.md`.

## Needs qualified counsel (external track — founder)
1. **State money-transmitter licensing** — does Tithe itself need a license even with Dwolla as the licensed mover? (the big one)
2. GLBA Safeguards Rule applicability.
3. Regulation E applicability + enforceability of the ToS liability waiver.
4. Dwolla Platform Agreement: consent language, "auditable manner" record, ToS version-tracking, SSN-transit security.
5. App Store Guideline 3.2.1(viii) submission-entity risk (+ engage Apple Developer Relations).
6. CCPA / multi-state privacy-policy authorship (the drafted clauses need legal sign-off).
7. Nacha WEB authorization sufficiency (ODFI may have its own template).
8. Legality of the 3-strike subscription-termination tied to an OS permission (auto-renewal / consumer-protection law).
