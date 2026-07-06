# Privacy Policy — Draft Insert Clauses

> **SUPERSEDED (2026-07-06) — do not send to counsel.** These clauses were consolidated into
> the assembled, publish-ready draft at `.planning/risk/COUNSEL-PACK/01-PRIVACY-POLICY-DRAFT.md`
> (with same-day charity-rail corrections). Use the pack; this file is kept as drafting history.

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

## Clause 5 — Google Calendar Information

**Google Calendar Information**

If you connect your Google account, Tithe accesses your Google Calendar through the Google Calendar API. Tithe requests only the `calendar.app.created` scope, which limits access to calendars that Tithe itself creates. Tithe does not read, access, or modify any other calendars in your Google account -- your personal, work, or any other pre-existing calendars remain entirely inaccessible to Tithe.

Upon connecting, Tithe creates a single dedicated secondary calendar named "Tithe" in your Google Calendar account and stores the identifier for that calendar.

**What Tithe accesses on that calendar:**

- Events you create on the Tithe calendar, so that each becomes a scheduled focus session in the app
- Events Tithe creates, updates, or removes on the Tithe calendar to reflect focus sessions you schedule, edit, or cancel inside the app

**What Tithe stores:**

- An OAuth refresh token, used to maintain the integration between sessions. This token is stored server-side in Tithe's secure database (Google Cloud Firestore, hosted in the United States) and is never transmitted to or stored on your device. It is accessible only to Tithe's backend services, under access-controlled rules, and is not exposed in application logs.
- Metadata associated with synced events: event identifiers, start and end times, and the mapping between a Google Calendar event and its corresponding focus session record in Tithe. Tithe does not store the full text of event titles or descriptions entered in Google Calendar beyond what is necessary to operate the sync.

**How the sync works:**

Changes flow in both directions. When you add, edit, or delete an event on the Tithe calendar, Tithe receives a notification from Google and updates the corresponding focus session. When you schedule, edit, or cancel a focus session inside Tithe, Tithe creates, updates, or deletes the corresponding event on the Tithe calendar. A focus session that is currently in progress cannot be modified or deleted via Google Calendar; any such attempt is rejected and your commitment is preserved.

**Retention:**

Synced event metadata is retained for as long as your Google Calendar integration remains connected and for a reasonable period thereafter to allow dispute resolution. The OAuth refresh token is deleted immediately upon disconnection or account deletion.

**Disconnection and deletion:**

You may disconnect the Google Calendar integration at any time in Settings. Upon disconnection, Tithe immediately revokes its access, stops all sync activity, and deletes the stored OAuth refresh token. Synced event metadata associated with the integration is purged from Tithe's systems. You may also be given the option to delete the Tithe calendar from your Google account at the time of disconnection. If you delete your Tithe account, the same deletion steps are performed automatically.

*Counsel: confirm the exact retention period for synced event metadata post-disconnection; confirm whether Firestore's role as a data processor requires explicit disclosure or a data-processing agreement under GDPR or equivalent law; confirm whether the connect/disconnect deletion flow described above satisfies the deletion requirements under the Google API Services User Data Policy (Limited Use); confirm whether the "no log exposure" representation about the refresh token is verifiable against Firebase Cloud Functions logging defaults and whether a specific logging-hygiene statement is needed.*

---

## Clause 6 — Google API Services Limited Use Disclosure

**Google API Services -- Limited Use**

Tithe's use of information received from Google APIs adheres to the Google API Services User Data Policy, including the Limited Use requirements, available at [https://developers.google.com/terms/api-services-user-data-policy](https://developers.google.com/terms/api-services-user-data-policy).

Specifically, Tithe's use of Google Calendar data is subject to the following restrictions:

(a) **Use is limited to providing the in-app feature.** Google Calendar data is accessed and used solely to provide and improve the Google Calendar integration feature within Tithe, which enables you to plan and manage your focus sessions from your calendar. The data is not used for any purpose unrelated to this feature.

(b) **No transfer or sale to third parties.** Google Calendar data, including your OAuth tokens, is not transferred, sold, or disclosed to third parties, except as strictly necessary to deliver the integration (for example, the Google Calendar API itself), or as required by applicable law, regulation, or a valid legal process.

(c) **No use for advertising.** Google Calendar data is not used to serve advertisements, to build advertising profiles, or for any advertising-related purpose.

(d) **No use to train generalized AI or ML models.** Google Calendar data is not used to train generalized artificial intelligence or machine learning models.

(e) **No human access except in limited circumstances.** Tithe employees and contractors do not read Google Calendar data, except: (i) with your explicit consent; (ii) as necessary to investigate a specific security incident, abuse report, or legal compliance matter; or (iii) on data that has been aggregated and anonymized such that it cannot reasonably be associated with any individual.

*Counsel: confirm that subsections (b) through (e) fully satisfy the current version of the Google API Services User Data Policy Limited Use requirements and that no additional representations are required; confirm the treatment of Firebase and Google Cloud as processors under this policy given that data is stored in Firestore on the same Google Cloud project; confirm whether the userinfo.email scope (if requested) requires a parallel Limited Use disclosure or whether this clause covers all requested scopes.*

---

## Cross-clause counsel flags
1. Dwolla classification (service provider/contractor/third party) under CCPA.
2. Parallel Plaid disclosure (Plaid receives bank credentials + account-holder info during linking).
3. Firebase (Cloud Functions, Firestore) as an additional processor requiring disclosure.
4. Other state privacy laws (CO, VA, TX, etc.) that may require their own rights sections.
5. Review the FULL existing policy, not only these inserts, for other missing disclosures.
6. Google Calendar -- confirm Firestore-as-processor disclosure requirement and whether a DPA is needed (Clause 5).
7. Google Calendar -- confirm the connect/disconnect deletion flow satisfies Limited Use deletion requirements (Clause 5).
8. Google Calendar -- confirm Firebase Cloud Functions logging defaults do not expose the refresh token; assess whether an affirmative log-hygiene statement is warranted (Clause 5).
9. Google API Services Limited Use -- confirm all five subsections in Clause 6 satisfy the current policy version and cover all scopes requested (calendar.app.created and, if requested, userinfo.email).
10. Google API Services Limited Use -- confirm treatment of Firebase/Google Cloud infrastructure as processors under the Limited Use policy given data is stored in Firestore within the same Google Cloud project.

---

## Terms of Service — additions (DRAFT, pending counsel)

*Belongs in the website Terms of Service (takeyourtithe.com/terms), grouped here as the home for website-bound legal copy.*

### Membership & the Screen Time permission

Tithe's core function requires Apple's Screen Time (Family Controls) permission, which you grant on your device. If you revoke this permission while a focus session is active, it is recorded as a "strike." After three strikes, your Tithe membership is revoked.

*Counsel: define precisely what "membership is revoked" means for billing — whether app access ends immediately, whether the auto-renewing subscription is cancelled, and whether any refund applies — and confirm that conditioning a paid subscription on maintaining an OS-level permission is enforceable under California's auto-renewal law and applicable consumer-protection statutes (counsel hand-off item 8).*
