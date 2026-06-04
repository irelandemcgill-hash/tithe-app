# Privacy Policy — Draft Insert Clauses

> **DRAFT — requires legal/counsel review before publishing.** Prepared by `tithe-copywriter` from the legal-compliance review (2026-06-03). The live privacy policy is hosted at `takeyourtithe.com/privacy` (loaded in-app via `PrivacyPolicyView.swift`); these clauses must be pasted into the website, not the repo. Do not publish without attorney review.

Closes the legal-readiness gaps: SSN collection undisclosed, incomplete Dwolla data categories for verified customers, no stated retention period, no CCPA section.

---

## Clause 1 — SSN collection

**Social Security Number (Last 4 Digits)**

If you enable the savings consequence (automatic me-to-me ACH transfers between your own bank accounts), Tithe collects the last four digits of your Social Security number. This information is required by our payments partner, Dwolla, Inc., to verify your identity as part of creating a verified customer account.

Your SSN last-4 is transmitted directly to Dwolla over an encrypted connection. Tithe does not store it on our servers or in your account record. It exists only for the duration of that single transmission.

*Counsel: confirm whether to state the TLS standard; confirm "does not store" holds against Firebase Functions log retention.*

## Clause 2 — Information transmitted to Dwolla (verified customers)

**Information Shared with Our Payments Partner (Savings Path)**

For users who enable the savings consequence, Tithe transmits the following personal information to Dwolla, Inc. to create a verified customer account required to process ACH transfers:

- Legal first and last name
- Email address
- Residential address (street, city, state, ZIP code)
- Date of birth
- Last four digits of Social Security number
- IP address at the time of account creation

Dwolla receives and processes this information subject to its own Privacy Policy at dwolla.com/privacy. Tithe retains only a tokenized reference (a Dwolla customer URL and account status) that identifies your Dwolla account without containing the underlying personal data.

For users who use only the charity consequence (one-time donations to a nonprofit), Tithe transmits to Dwolla only: legal name, email address, and IP address.

*Counsel: confirm Dwolla's classification (service provider vs third party) under applicable law; confirm whether a parallel Plaid disclosure is needed.*

## Clause 3 — Data retention

**Retention of Financial and Transfer Records**

Tithe retains records related to financial transactions and ACH transfer authorizations for a minimum of two years following the date of the last transaction or the date the authorization is revoked, whichever is later. This reflects the minimum recordkeeping requirement for ACH authorizations under NACHA Operating Rules.

Records subject to this period include: the text of the ACH authorization you accepted, the timestamp of that acceptance, and the record of transfers initiated under that authorization.

Account-level data (profile, connected account references, session history) is retained for as long as your account is active and for a reasonable period after deletion to allow dispute resolution, fraud investigation, and legal compliance. Request deletion at support@takeyourtithe.com; certain records may be exempt where retention is legally required.

*Counsel: confirm exact NACHA rule citation and entry-type period; define the post-deletion window if CCPA requires it.*

## Clause 4 — CCPA / CPRA rights (California residents)

**Rights for California Residents**

If you are a California resident, the CCPA and CPRA give you these rights:

- **Right to Know** — request the categories and specific pieces of personal information we collected, why, and with whom we share it.
- **Right to Delete** — request deletion of personal information we collected, subject to legal exceptions (completing a transaction, detecting fraud, legal obligations).
- **Right to Correct** — request correction of inaccurate personal information.
- **Right to Opt Out of Sale or Sharing** — Tithe does not sell your personal information and does not share it for cross-context behavioral advertising.
- **Right to Non-Discrimination** — we will not discriminate against you for exercising these rights.

**How to exercise:** contact support@takeyourtithe.com. We respond to verifiable requests within 45 days and may need to verify your identity. Authorized agents may submit requests with written authorization.

*Counsel: confirm CPRA "sharing" specificity for Plaid/Dwolla flows; whether a "Do Not Sell or Share" link is required; whether SSN last-4 triggers the sensitive-PI "right to limit"; the response-window/extension language.*

---

## Cross-clause counsel flags
1. Dwolla classification (service provider/contractor/third party) under CCPA.
2. Parallel Plaid disclosure (Plaid receives bank credentials + account-holder info during linking).
3. Firebase (Cloud Functions, Firestore) as an additional processor requiring disclosure.
4. Other state privacy laws (CO, VA, TX, etc.) that may require their own rights sections.
5. Review the FULL existing policy, not only these inserts, for other missing disclosures.

---

## Terms of Service — additions (DRAFT, pending counsel)

*Belongs in the website Terms of Service (takeyourtithe.com/terms), grouped here as the home for website-bound legal copy.*

### Membership & the Screen Time permission

Tithe's core function requires Apple's Screen Time (Family Controls) permission, which you grant on your device. If you revoke this permission while a focus session is active, it is recorded as a "strike." After three strikes, your Tithe membership is revoked.

*Counsel: define precisely what "membership is revoked" means for billing — whether app access ends immediately, whether the auto-renewing subscription is cancelled, and whether any refund applies — and confirm that conditioning a paid subscription on maintaining an OS-level permission is enforceable under California's auto-renewal law and applicable consumer-protection statutes (counsel hand-off item 8).*
