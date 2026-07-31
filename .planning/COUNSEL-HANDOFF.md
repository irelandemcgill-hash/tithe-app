# Tithe — Legal & Compliance Review Request (Counsel Hand-off)

> **SUPERSEDED (2026-07-06) — do not send to counsel.** The assembled, corrected packet is
> `.planning/risk/COUNSEL-PACK/` (start at `00-INDEX.md`). In particular, this document's
> charity description below ("a transfer to a nonprofit") reflects a superseded June
> architecture: charity rides **Every.org's own checkout** and never touches Dwolla — Tithe is
> not in the flow of funds (code-verified trace: `.planning/risk/CHARITY-RAIL-PRE-DECISION-MEMO.md`).
> Kept for the historical question numbering (#1–#10) that other docs reference.

*Prepared 2026-06-03. For review by qualified legal counsel and/or a payments-compliance professional before Tithe enables real-money movement for users. This document was assembled by the founder's team (not by an attorney) to scope the engagement.*

---

## 1. What Tithe is (context for cold review)

Tithe is a paid consumer **iOS app** ($9.99/month or $79.99/year, billed via Apple In-App Purchase). It helps a user hold focus commitments by attaching a **real consequence** when they break one. Three consequence types:

- **Savings ("future"):** a **me-to-me ACH transfer between the user's *own* two bank accounts** (checking → savings).
- **Charity ("cause"):** a transfer to a nonprofit (501c3) recipient.
- **Fitness ("wellbeing"):** no money — an Apple HealthKit-verified activity. (Out of scope for payments review.)

The app also uses Apple **Family Controls / Screen Time APIs** to redirect the user's chosen apps during a focus session.

**Money-movement architecture:**
- **Dwolla, Inc.** is the licensed money-transfer provider that executes the ACH transfers. Tithe creates Dwolla "verified personal Customers" (for savings) or "unverified Customers" (charity-only).
- **Plaid** links and verifies the user's bank account (institution, masked number, ownership signal, balance check) and supplies a processor token to Dwolla. Plaid does not move money.
- Tithe itself does **not** hold customer funds; money moves between the user's own accounts (or to a charity) on Dwolla's rails.

**Entity:** Take Your Tithe LLC (solo founder). Pre-revenue; targeting a soft public App Store arrival around July 1, 2026. Dwolla **production** approval is in progress and is a hard prerequisite — no real money moves until it is issued.

**KYC handling:** for savings users, the app collects legal name, residential address, date of birth, and **SSN last-4**, and transmits them to Dwolla to create a verified Customer. SSN last-4 is held only transiently in app memory and is **not** stored by Tithe.

---

## 2. Questions for counsel (in priority order)

### 1. State money-transmitter licensing (highest priority)
Does Tithe (Take Your Tithe LLC) need to hold a **money transmitter license** in any state, given that it *facilitates* ACH transfers — even me-to-me transfers between a user's own accounts, plus charity sends — while Dwolla is the licensed mover? Does Dwolla's licensing shield Tithe, or does Tithe have independent licensing obligations? This gates public launch.

### 2. GLBA Safeguards Rule applicability
Does Tithe qualify as a "financial institution" under the Gramm-Leach-Bliley Act? If so, what Safeguards Rule obligations (written information-security program, etc.) apply?

### 3. Regulation E / liability-waiver enforceability
Does the Electronic Fund Transfer Act / Regulation E apply to the ACH debits Tithe facilitates? Is the current Terms-of-Service clause disclaiming liability for failed transfers enforceable, or does it improperly waive consumer rights Reg E protects?

### 4. Dwolla Platform Agreement compliance (coordinate with Dwolla's compliance team)
Confirm: (a) our end-user consent language and checkbox mechanism meet Dwolla's "express consent" standard; (b) a server-side acceptance record meets the "auditable manner" / federal e-signature requirement; (c) any obligation to track and force re-acceptance on Dwolla ToS version changes; (d) whether our SSN-transit architecture (Apple device → Firebase Cloud Function over HTTPS → Dwolla API) meets Dwolla's security requirements.

### 5. Apple App Store Guideline 3.2.1(viii) — submission entity
Guideline 3.2.1(viii) says money-management/financial apps "should be submitted by the financial institution performing such services." Does Tithe's structure (technology platform; Dwolla performs the regulated money movement) satisfy this, or is there rejection risk? Recommend whether to engage Apple Developer Relations pre-submission. (Related: Guideline 4.10 on monetizing Screen Time APIs — is our framing, that the subscription pays for the whole service rather than API access, defensible?)

### 6. Privacy-policy authorship (CCPA/CPRA + multi-state)
Review/finalize the updated privacy policy. Draft insert-clauses exist for SSN collection, full Dwolla data categories for verified customers, data retention, and a CCPA/CPRA rights section (available on request). Confirm sufficiency under California law and whether other state privacy laws (CO, VA, TX, etc.) require their own sections. Confirm whether SSN last-4 is "sensitive personal information" triggering the CPRA right-to-limit.

### 7. Nacha WEB authorization sufficiency
Confirm our ACH debit authorization text (it names the source account, amount, trigger, and a revocation contact) satisfies Nacha WEB entry-class requirements, including the two-year retention rule and any authorization-template requirements imposed by Dwolla's ODFI bank partner.

### 8. 3-strike subscription-termination legality
The app terminates a user's paid subscription if they revoke the Family Controls (OS-level) permission three times during active sessions. Is conditioning a paid subscription on maintaining an OS permission — and terminating it on revocation — permissible under California's auto-renewal law, New York consumer-protection statutes, and general consumer-protection principles?

### 9. Google Calendar data handling + Google "Limited Use" disclosure (NEW)
Tithe will add a two-way Google Calendar integration (direct Google Calendar API; a dedicated "Tithe" calendar whose events become committed focus sessions). To pass Google OAuth verification for sensitive Calendar scopes, the published privacy policy must (a) disclose what Google Calendar data Tithe accesses, stores, and transmits, and (b) include a **Google API Services "Limited Use" disclosure** (Calendar data not sold, not used for ads, not used to train generalized models, accessed only to provide the user-facing feature, with deletion on disconnect). Please: review/author the Calendar privacy clause + Limited Use statement; confirm our data handling (server-side refresh-token storage in Firestore; synced event metadata) is accurately and adequately disclosed; and confirm the connect/disconnect data-deletion flow meets Limited Use deletion expectations. Spec: `.planning/specs/google-calendar-integration.md`. Draft clause forthcoming in `PRIVACY-POLICY-DRAFT-CLAUSES.md`.

### 10. Investment/brokerage account as a tithe destination (NEW — verbal OK received, confirming in writing)
Tithe lets a user redirect funds, on early focus-exit, from their own checking account to their own **brokerage/investment account** via me-to-me ACH (same beneficial owner, same Dwolla verified-customer + Plaid-linked rail as the existing savings destination). Tithe does **not** select securities, recommend funds, provide investment advice, or direct how the money is invested once it lands — the user and their brokerage control that entirely; Tithe only moves cash to the user's own account. Counsel (Ireland's attorney) gave a verbal OK on 2026-06-05 on the condition that Tithe does not advise on stock picks or invest into specific funds. Please **confirm this in writing** and identify any disclosure, registration (e.g., investment-adviser/broker-dealer status), or marketing-claim implications, and whether any destination-specific ToS/privacy language is needed. Note: product copy currently includes the destination tagline "Grow your future." — flag if that brushes against implying investment returns/advice.

**UPDATE 2026-06-05:** Counsel verbally approved the **"Fund Your Future"** copy **conditioned on Tithe having clear Terms of Service covering the investment destination.** Gap found: the live ToS (`backend/public/terms/index.html`, eff. 2026-05-13) describes only the *savings* redirect — the investment destination is not covered in any operative section (only the generic "Financial disclaimer" mentions broker-dealer/advice). Draft ToS terms closing this gap are in **`.planning/TOS-INVESTMENT-DRAFT-CLAUSES.md`** — please review/approve so the condition is met. Separately, the two HIGH-risk in-app strings ("Grow your future." and the paywall "$X invested in your future.") have compliant rewrites ready in `.planning/INVESTMENT-COPY-REWRITES.md` (independent of the tagline). Still need the written confirmation of this verbal OK.

---

## 3. What is already in place (so counsel can review actuals, not assumptions)

- End-user consent is captured in-app: a Dwolla ToS/Privacy acceptance checkbox at identity collection, and a separate ACH debit authorization at account linking (names account, amount, trigger, revocation contact).
- Each ACH transfer records its authorization text server-side (Firestore) at transfer time.
- The app's own Terms of Service and Privacy Policy are published at takeyourtithe.com/terms and /privacy.
- A consequence will **not** debit without a valid stored authorization (the app hard-fails / records the obligation as owed instead).

**Engineering remediation already scoped/underway (not blocking counsel):** server-side consent-time acceptance records, an in-Settings revocation action, KYC adjudication-state handling, and disclosure of the 3-strike behavior. Counsel's answers to #4, #7, and #8 should inform the final wording of these.

---

*Internal references (not for external counsel): `.planning/archive/2026-07-31-consolidation/LEGAL-READINESS.md` (full readiness tracker), `.planning/PRIVACY-POLICY-DRAFT-CLAUSES.md` (draft privacy clauses).*
