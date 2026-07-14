# Privacy Policy — Complete Assembled Draft (for Counsel Review)

**Status: DRAFT. NOT PUBLISHED. Not legal advice.** This is a full assembly of the currently
published policy (`backend/public/privacy/index.html`, eff. 2026-05-13) plus the insert-clauses
drafted in `.planning/PRIVACY-POLICY-DRAFT-CLAUSES.md`, plus new sections this exercise identified
as missing (SSN is entirely absent from the live policy; there is no CCPA section — only "New York
residents"; there is no Google Calendar section; there is no explicit children's-data-deletion
mechanic; retention periods are vague in several places). **Do not publish this draft.** It exists
so counsel reviews one coherent document instead of a live page plus five loose clause files.

**Every paragraph below carries a confidence tag:**
- **[STANDARD]** — boilerplate-grade language, unlikely to need substantive rewrite, but still
  counsel's call to confirm.
- **[COUNSEL]** — a legal judgment call this team cannot make: sufficiency under a specific
  statute, classification questions, whether a disclosure is complete.
- **[FACT-CHECK]** — a factual claim about what the code/product actually does. These must be
  verified against the current codebase (cited) before publication, independent of counsel's legal
  review, because if the code changes and the policy doesn't, the policy becomes false.

Where the current live policy already contains acceptable language, it is retained verbatim and
tagged. Where this draft diverges from the live policy, that is called out explicitly.

---

## Assembly notes (read first)

1. **Structure preserved.** This draft keeps the live policy's section order and adds new sections
   in the position a fintech-adjacent iOS app needs them (SSN under "What we collect," a full
   CCPA/CPRA section replacing/supplementing "New York residents," a new "Google Calendar" section
   parallel to the existing HealthKit language, and a tightened "Data retention" section).
2. **The Plaid credential line must match the shipped copy exactly.** The live policy already says:
   *"We never see, store, or have access to your full account numbers, routing numbers, or bank
   login credentials"* (`backend/public/privacy/index.html` line 168) and, separately: *"Plaid
   receives your bank credentials directly through its secure Link interface; we never see or store
   them"* (line 232). This draft preserves both sentences **verbatim** — see §3.2 and §7 below.
   **[FACT-CHECK]** — confirm no in-app or App-Store-facing surface uses different wording (e.g.
   "Tithe does not receive your bank login credentials" is the paraphrase used in the task
   framing — the live copy uses "we never see, store, or have access to... bank login
   credentials," which is the version this draft carries forward as canonical since it is what is
   actually published. If a different exact string is required to be used verbatim, confirm which
   one is authoritative and reconcile.)
3. **This draft does not invent new data flows.** Every data category and third party named below
   traces to a specific file in the codebase, cited inline.

---

## PRIVACY POLICY (draft — full text)

### Preamble

**[STANDARD]**
> Tithe is built on a simple principle: your data is yours. We collect only what the app needs to
> function, we don't sell it, and we don't track you beyond what's necessary. This policy explains
> what we collect, why, and how it's handled.

*(Retained verbatim from the live policy, `backend/public/privacy/index.html` line 151.)*

### Who we are

**[STANDARD]**
> Tithe is operated by Tithe LLC, a New York limited liability company ("we," "us," "our"). If you
> have questions about this policy, reach us at support@takeyourtithe.com.

*(Retained verbatim, line 154.)* **[FACT-CHECK]** — the ToS (`backend/public/terms/index.html` line
151) names the contracting entity as **"Tithe LLC, a New York limited liability company,"** while
`COUNSEL-HANDOFF.md` line 22 and `AppStoreMetadata.md` line 39 both name the entity as **"Take
Your Tithe LLC."** Confirm the correct legal entity name and use it consistently across the ToS,
privacy policy, and App Store copyright line — this is a factual/corporate-records question, not
strictly a legal-judgment one, but the mismatch should be resolved before any document is
finalized.

---

### What we collect

#### Account information

**[FACT-CHECK]**
> - Name and email address, provided during sign-up via Sign in with Apple
> - Account creation date
> - IP address, collected at the time of Dwolla account creation as required by federal regulation,
>   and again each time you accept or revoke an ACH debit authorization, as part of the auditable
>   consent record described under "Dwolla" and "Data retention" below

**Corrected 2026-07-08 (was retained verbatim from the live policy, lines 160-163):**

**Sign-in method.** The live policy says accounts are created "via Sign in with Apple or email and
password." Tithe ships Sign in with Apple only. `Screen3_SignIn.swift` presents a single "Continue
with Apple" control with no email or password fields; `AuthService.swift`'s only sign-in entry point
is `startSignInWithApple()` / `signInToFirebase(with:)`; `Tithe.entitlements` declares
`com.apple.developer.applesignin` with no email/password provider configured. The bullet above is
corrected to remove the email/password reference.

**IP address.** The live policy's "collected at the time of Dwolla account creation" line is true
but incomplete. `backend/functions/index.js`'s `recordConsent` function (lines 1714-1725) writes the
caller's IP address into every `users/{uid}/consents` document created when a member accepts the
Dwolla ToS or the ACH debit authorization, and `revokeBankAuthorization` (lines 1773-1781) does the
same on every revocation. This is additional collection the draft did not previously disclose. It is
also a compliance positive worth framing as such to counsel: capturing IP and a timestamp on both
the authorization event and the revocation event strengthens the auditable-record evidence Nacha and
Dwolla's Platform Agreement expect for ACH authorizations. See the Data retention section's
authorization-record discussion below.

#### Identity information for verified (savings) customers — NEW SECTION

**[FACT-CHECK] [COUNSEL]**
> If you enable the savings redirect, Tithe collects the following identity information so that
> our payments partner, Dwolla, Inc., can create a "verified customer" account, which federal
> anti-money-laundering rules require before Dwolla can process a transfer between your own bank
> accounts:
>
> - Legal first and last name
> - Residential address (street, city, state, ZIP code)
> - Date of birth
> - The last four digits of your Social Security number
>
> This information is entered directly into the Tithe app and transmitted to Dwolla in a single
> request. **Tithe does not store your Social Security number.** It exists in the app's memory only
> for the duration of that request and is never written to Tithe's database, to your device's local
> storage, to any file Tithe retains, or to Tithe's own application logs. The full address and date
> of birth you provide are also not retained by Tithe after the request completes; Tithe retains
> only a reference to your Dwolla customer account (a URL and a verification status), not the
> underlying identity data.

**Evidence for [FACT-CHECK]:** `Tithe/Screens/Screen9A_KYCCollection.swift` lines 25-33 (SSN and
identity fields held only in local `@State`), lines 12-14 (doc comment: "the SSN lives only in this
view's local `@State`. It is never written to `OnboardingState`, SwiftData, or any persistent
store"), and line 139 (`ssnLast4 = String(newValue.filter(\.isNumber).prefix(4))` truncates input to
4 digits as it is typed, so nothing beyond the last 4 digits is ever held). `BankConnectionService.swift`
line 410 (doc comment: "SSN is passed through to Dwolla, never persisted by us") and lines 411-420
(KYC fields are attached to the Dwolla payload only when all six are present, i.e. only on the
savings path; the charity and wellbeing paths never populate or send this data). `backend/functions/
index.js` lines 440-443 (the `createDwollaCustomer` function receives `address1, city, state,
postalCode, dateOfBirth, ssn` from the request) and line 453 (these fields are placed in the
`verifiedBody` object sent to Dwolla in a single `dwollaClient.post` call) — the function's
`persist()` helper, lines 461-465, writes only `dwollaCustomerUrl`, `dwollaCustomerStatus`,
`dwollaCustomerType` to Firestore, never the KYC fields themselves. `LEGAL-READINESS.md` line 28
separately confirms a log audit: "`createDwollaCustomer` logs only `uid` / `status` /
`error.message`; SSN is never written to `console.log`/`console.error`" — independently re-verified
2026-07-08 against the current file: the function's five `console.log`/`console.error` call sites
(lines 478, 491, 494, 508, 515) log only `uid`, `customerUrl`, `status`, and `error.message`, never
`ssn`, `address1`, or `dateOfBirth`.

**Strengthened 2026-07-08:** added "or to Tithe's own application logs" to the paragraph above,
scoped narrowly to Tithe's own `console.log`/`console.error` calls per the re-verified evidence
above. This does not resolve COUNSEL open item 1 below, which concerns platform-level (Google Cloud
infrastructure) logging outside Tithe's own code — a separate, still-open question.

**[COUNSEL] open items on this paragraph:**
1. Confirm whether stating the specific claim "Tithe does not store your Social Security number"
   is defensible given Cloud Functions request logging, Google Cloud's infrastructure-level request
   logs, and any error-tracking tooling that could capture request bodies on an unhandled exception
   path. The code-level log audit (cited above) covers explicit `console.log`/`console.error`
   calls; it does not necessarily cover platform-level request logging Tithe does not directly
   control. `COUNSEL-HANDOFF.md` item #4(d) raises this same question for the whole SSN-transit
   architecture.
2. Confirm whether the TLS/encryption standard should be named explicitly (the draft clause in
   `PRIVACY-POLICY-DRAFT-CLAUSES.md` Clause 1 flags this as open).
3. Confirm whether SSN last-4 is "sensitive personal information" under CPRA triggering a
   right-to-limit disclosure (carried into the CCPA section below and into
   `04-COUNSEL-QUESTIONS.md` Q7).

#### Bank account information

**[STANDARD] [FACT-CHECK]**
> - Institution name, account name, masked account number (last 4 digits), and account type
> - We never see, store, or have access to your full account numbers, routing numbers, or bank
>   login credentials

*(Retained verbatim, lines 165-169. This is the exact sentence referenced in the assembly note
above — carry forward unchanged.)*

#### Focus session data

**[STANDARD]**
> - Session start and end times, stored both locally and on our servers
> - Which apps you chose to block (stored locally on your device only — we never see this data)
> - Redirect outcomes including transfer amounts, donation records, and fitness goal results
> - Session events are used to compute aggregated community statistics (total hours focused, total
>   members in session). These statistics are anonymous and contain no personally identifiable
>   information

*(Retained verbatim, lines 172-176.)* **[FACT-CHECK]** — confirm against `firestore.rules` lines
21-24 (`sessionEvents` subcollection: owner can read/write) and the `onConsequenceRecord` trigger
(`backend/functions/index.js` line 981) that this description remains accurate.

#### Fitness data (optional)

**[STANDARD]**
> - If you choose the fitness redirect, we read step count, active calories, and exercise minutes
>   from Apple HealthKit
> - This data is read-only and used solely to verify your fitness goals
> - We do not store your fitness data on our servers

*(Retained verbatim, lines 179-183.)*

#### Calendar data (optional) — Apple Calendar (read-only, existing)

**[STANDARD] [FACT-CHECK]**
> - If you enable calendar sync, we read confirmed calendar events to auto-start focus sessions
> - Calendar data is processed locally on your device and is not transmitted to our servers

*(Retained verbatim, lines 186-189.)* **[FACT-CHECK]** — confirm this section describes the
existing **Apple** Calendar (EventKit, read-only, local) integration and is kept distinct from the
new **Google Calendar** integration below, which is a materially different architecture (two-way
sync, server-side token storage). Do not let a reader conflate the two — see the new section below.

#### Google Calendar data (optional) — NEW SECTION

**[FACT-CHECK] [COUNSEL]**
> If you connect your Google account, Tithe requests access to your Google Calendar through the
> Google Calendar API, limited to the `calendar.app.created` scope. This scope limits Tithe to
> calendars that Tithe itself creates. Tithe cannot read, access, or modify any other calendar in
> your Google account. Your personal, work, and any other pre-existing calendars remain entirely
> inaccessible to Tithe.
>
> Upon connecting, Tithe creates a single dedicated calendar named "Tithe" in your Google Calendar
> account and stores the identifier for that calendar.
>
> **What Tithe does with that calendar today:** Tithe creates the "Tithe" calendar and keeps the
> connection active so that calendar-based scheduling features can be built in a future release.
> Tithe does not currently read, create, update, or delete any events on the Tithe calendar or on
> any other calendar, and does not sync focus sessions with Google Calendar in either direction. If
> and when event sync ships, this section will be rewritten to describe it before that release goes
> out, consistent with "Changes to this policy" below.
>
> **What Tithe stores:**
> - An OAuth refresh token, used to keep the connection to your Google account active between app
>   sessions. This token is stored server-side in Tithe's secure database (Google Cloud Firestore,
>   hosted in the United States) and is never transmitted to or stored on your device. It is
>   accessible only to Tithe's backend services, under rules that deny all direct client read or
>   write access.
> - The identifier of the "Tithe" calendar created in your Google account, and the date you
>   connected.
>
> **Retention:** The refresh token and calendar identifier are retained for as long as your Tithe
> account exists, or until you delete your account, whichever is sooner.
>
> **Disconnection and deletion:** You can disconnect Google Calendar at any time from Settings.
> Disconnecting revokes Tithe's access with Google and deletes Tithe's stored copy of the refresh
> token and the calendar identifier. The "Tithe" calendar itself remains in your Google account,
> and you may delete it from within Google Calendar. You can also remove Tithe's access at any time
> from your Google Account's third-party access settings (myaccount.google.com/permissions).
> Deleting your Tithe account likewise deletes Tithe's stored copy.
> [COUNSEL FLAG — status updated 2026-07-14: the disconnect control is LIVE end to end. The
> `disconnectGoogleCalendar` callable deployed to production 2026-07-09 (verified); it POSTs the
> token to Google's revocation endpoint (oauth2.googleapis.com/revoke) and deletes the server-side
> copy; covered by 6 backend tests (backend suite 48/48). The in-app Settings control (row →
> confirmation dialog → disconnect) shipped in TestFlight build 2.0 (14), uploaded 2026-07-11, and
> was founder-verified on hardware 2026-07-13 (disconnect → revoke + delete → reconnect round
> trip). This paragraph now describes shipped, verified behavior with no publication precondition
> beyond counsel's review. The earlier flags (promised-but-unbuilt control; built-pending-deploy)
> are fully resolved.]

**Evidence (updated 2026-07-14 to the shipped state):** `backend/functions/index.js` line 2095:
`exports.disconnectGoogleCalendar` — auth-gated callable, idempotent when no connection exists
(line 2107 returns `{ success: true, revoked: false }`); POSTs the stored refresh token to
Google's revocation endpoint (`oauth2.googleapis.com/revoke`) and deletes
`users/{uid}/integrations/googleCalendar` regardless of revocation outcome. Deployed to
production 2026-07-09 (surgical deploy, verified live; ledger row in
`backend/functions/DEPLOYED.md`). Covered by 6 tests in
`backend/functions/__tests__/disconnectGoogleCalendar.test.js`; backend suite 48/48.
`Tithe/Services/GoogleCalendarService.swift` line 65: `disconnect()` (re-entry guarded by
`isDisconnecting`, line 59) invokes the callable and clears local connected state.
`Tithe/Screens/SettingsView.swift` lines 162-188: when connected, the Google Calendar row opens a
destructive confirmation dialog ("Tithe removes its access and deletes its stored connection. The
Tithe calendar stays in your Google account."), then calls `disconnect()`. The control shipped in
TestFlight build 2.0 (14), uploaded 2026-07-11; the disconnect → reconnect round trip was
founder-verified on hardware 2026-07-13. `connectGoogleCalendar` (PKCE code exchange; token
stored server-side only) and `getGoogleCalendarStatus` (read-only check) are unchanged, no
function reads or edits calendar events, and `backend/firestore.rules` still denies all client
read/write on `integrations/{integrationId}`, consistent with the token never being transmitted
to or stored on the device.

**[FACT-CHECK] — RESOLVED 2026-07-06/07, kept for the record:** an earlier version of this section
flagged that `deleteAccount`'s Firestore subcollection purge list omitted `integrations`, so the
stored Google Calendar refresh token survived account deletion. As of the current
`backend/functions/index.js` (subcollection list at lines 1835-1838), `integrations` is included in
the purge, so account deletion does now delete the stored token. The separate gap this note used to
flag — that routine disconnection required an in-app Settings control which did not exist — has
since been closed by the shipped control (see the 2026-07-14 flag above). Both deletion paths now
exist and are live: routine disconnect from Settings, and full purge on account deletion.

**[COUNSEL] open items on this section:**
1. Confirm whether Firestore's role as a data processor requires explicit disclosure or a
   data-processing agreement under GDPR or equivalent law (if Tithe has or anticipates any
   EU/UK/other-jurisdiction users — confirm current user base scope).
2. Confirm whether shipping with account deletion as the only way to remove a stored Google Calendar
   token, with no standalone in-app disconnect control, is sufficient for Google API Services User
   Data Policy (Limited Use) verification, or whether Google's review requires a dedicated
   disconnect control before Calendar-scope verification can pass. Building the control is an
   engineering decision, not a counsel one; whether its absence blocks verification is counsel's
   question to answer.
3. Confirm whether the "no log exposure" representation about the refresh token needs to be an
   affirmative statement in the policy or is adequately covered by the general security section
   below.

### What we don't collect

**[FACT-CHECK] — CORRECTED 2026-07-08**
> - Location data
> - Contacts, photos, or camera access
> - Browsing history
> - Advertising identifiers
>
> We do not use third-party analytics or advertising SDKs, and we never track you across other apps
> or websites. We do record first-party product events tied to your account (for example, when you
> complete onboarding or a focus session, and counts of consequence outcomes) to understand and
> improve how Tithe works.

**Corrected 2026-07-08.** The live policy (lines 193-199) lists "Usage analytics or behavioral
tracking" as a fifth bullet under "What we don't collect," and this draft previously retained that
bullet verbatim. It is false against shipped code and against the App Privacy label being submitted
for App Store review (Usage Data, Product Interaction category, linked to identity, used for
Analytics). `Tithe/Services/ActivationMilestones.swift` writes onboarding and first-session funnel
timestamps to `users/{uid}` (write-once, uid-keyed). `Tithe/Services/ConsequenceTelemetry.swift`
writes armed/fired/rearmed counters by consequence (stake) method to `users/{uid}` as
`telemetry_<event>_<method>` fields. `Tithe/Services/CommunityService.swift` lines 350-364
(`writeSessionEvent`) writes a session start/end event to `users/{uid}/sessionEvents` for every
signed-in user on every session, with no community-opt-in gate (contrast `writePresence` just below
it in the same file, which is gated on `communityOptIn`). None of this is third-party analytics,
advertising, or cross-app tracking, but it is first-party usage/behavioral data collection, and the
"Usage analytics or behavioral tracking" bullet cannot be retained as written. Do not restore it
without a corresponding product change that removes this instrumentation.

**[COUNSEL]** — confirm the replacement paragraph above is sufficient disclosure for the first-party
event collection described, and whether it should also appear as its own bullet or subsection
elsewhere in "What we collect" rather than only as a qualification of "What we don't collect."

#### Community data (optional)

**[STANDARD]**
> - If you opt in to community features, your display name and active session status are visible to
>   friends you connect with via invite link
> - Friend connections are created through invite tokens that expire after 48 hours
> - No individual session details, financial data, or redirect outcomes are shared with other users

*(Retained verbatim, lines 202-206.)*

#### Transaction records

**[STANDARD] [FACT-CHECK]**
> - For savings and investment redirects: transfer amount, status, timestamp, and authorization text
>   are stored on our servers for audit and compliance purposes
> - For charity redirects: donation amount, selected organization, and outcome are stored locally on
>   your device
> - For fitness redirects: goal type, target value, and completion status are stored locally on
>   your device

*(Adapted from lines 209-213 — "savings redirects" changed to "savings and investment redirects" to
match the two destination sub-types now offered; see `Tithe/Screens/Screen9B_LinkAccounts.swift`
lines 147-159, `DestinationType.savings` / `.investments`. **This edit is provisional on the
investment-destination written sign-off** — see `04-COUNSEL-QUESTIONS.md` Q3-Q4; if that sign-off
does not issue, revert to "savings redirects" only.)

**[FACT-CHECK]** — confirm `authorizationText` retention against `backend/functions/index.js` line
785 (`initiateDwollaTransfer` writes `authorizationText: authorizationText || ""` on every
transfer record) and against the **deletion** behavior: `deleteAccount`'s subcollection list (line
1334) **does** include `"transfers"` and `"consents"`, so per-transfer authorization text and the
consent record are both purged on account deletion. Flag this against the retention promise below
— see the Data Retention section's `[COUNSEL]` note.

---

### How we use your data

**[STANDARD]**
> Your data is used for one purpose: making Tithe work.
> - **Account management** — authenticating you and maintaining your settings
> - **Financial redirects** — initiating ACH transfers between your own accounts when you break
>   focus
> - **Identity verification** — confirming you are the authorized holder of linked bank accounts,
>   using Plaid Identity Match to compare your name and email against bank records, and, for the
>   savings redirect, confirming your identity with Dwolla as a verified customer using the address,
>   date of birth, and SSN last-4 you provide
> - **Fitness verification** — checking whether you met your fitness goal
> - **Google Calendar connection:** creating a dedicated "Tithe" calendar in your Google account
>   and keeping the connection active, if you connect that integration. Tithe does not yet sync
>   focus sessions with Google Calendar; see "Google Calendar data" above
> - **Community statistics** — computing anonymous, aggregated metrics (total hours focused, total
>   amount redirected, members currently in session) from session events. No individual data is
>   exposed
> - **Friend connections** — showing your display name and session status to users you've connected
>   with via invite link
> - **Crash reporting** — diagnosing app crashes to improve stability. Crash reports include an
>   anonymized user identifier and device information but no personal or financial data

*(Adapted from lines 217-225 — the "Identity verification" bullet is extended to name the Dwolla
verified-customer step explicitly, which the live policy currently omits entirely, consistent with
the SSN gap noted at the top of this document. A "Google Calendar connection" bullet is added,
corrected 2026-07-08 from an earlier "Calendar sync" bullet that described unshipped two-way sync as
a current data use. See "Google Calendar data" above for the full correction.)*

---

### Third-party services

**[STANDARD] [FACT-CHECK]**
> Tithe uses the following third-party services to operate. Each receives only the minimum data
> required for its function.

*(Retained verbatim opening line, 228.)*

#### Plaid

**[STANDARD] [FACT-CHECK]**
> Tithe uses Plaid Inc. ("Plaid") to link your bank accounts and verify account ownership. By using
> Tithe, you grant Tithe the right, power, and authority to act on your behalf to access and
> transmit your personal and financial information from your relevant financial institution. You
> agree to your personal and financial information being transferred, stored, and processed by
> Plaid in accordance with the Plaid End User Privacy Policy.
>
> **Plaid receives your bank credentials directly through its secure Link interface; we never see or
> store them.** Plaid also receives your name and email for identity verification (Plaid Identity
> Match), comparing them against your bank's records to confirm you are the authorized account
> holder. Plaid may collect identifiers, financial account data, transaction history, and device
> information as described in its privacy policy. You may review the data Plaid has collected about
> you and request deletion by visiting the Plaid Portal.

*(Retained verbatim, lines 230-232 — this is the canonical Plaid-credentials sentence, bolded here
for visibility. This exact wording must not be altered without also checking any App-Store-facing
or in-app paraphrase for consistency, per the assembly note at the top of this document.)*

#### Dwolla

**[FACT-CHECK] [COUNSEL]**
> Dwolla, Inc. processes ACH transfers between your own accounts. Dwolla is used only for the
> savings and investment redirect — if you choose the charity or wellbeing paths, no information
> about you is shared with Dwolla. When you set up the savings or investment redirect, you are
> created as an individual Dwolla customer, verified using the identity information described
> above (legal name, address, date of birth, SSN last-4). At that point Dwolla receives your first
> name, last name, email address, and IP address, plus your residential address, date of birth,
> and SSN last-4, and tokenized bank account references (processor tokens) for each linked
> account. No funds are pooled — all savings and investment transfers move directly between your
> own checking and destination accounts. Dwolla's privacy policy:
> dwolla.com/legal/privacy.

*(Expanded from lines 234 to include the SSN/KYC data actually transmitted — the live policy
currently states only "first name, last name, email address, and IP address," which under-discloses
relative to what `backend/functions/index.js` lines 397-401 (`verifiedBody`) actually sends for
verified customers. This expansion closes that gap. **Corrected 2026-07-06:** the prior draft said
charity-redirect members are created as unverified Dwolla customers with name and email — that
described eager at-sign-up customer creation, which was removed from `AuthService.swift` the same
day. Dwolla customer creation now happens only on the savings path
(`Screen9A_KYCCollection.swift`); charity members interact solely with Every.org.)*

**[COUNSEL]** — confirm Dwolla's classification (service provider vs. third party) under CCPA/CPRA
and whether that changes the disclosure language required here (carried from
`PRIVACY-POLICY-DRAFT-CLAUSES.md` cross-clause flag #1).

#### Every.org

**[STANDARD]**
> Every.org processes charitable donations when you choose the charity redirect. You interact with
> Every.org directly through an in-app browser. Tithe passes only the donation amount and app
> callback URLs to Every.org — we do not transmit your name, email, or any personal information.
> Your interaction with Every.org is governed by their own privacy policy: every.org/privacy.

*(Retained verbatim, line 236.)*

#### Firebase (Google)

**[STANDARD] [FACT-CHECK]**
> Firebase provides authentication, cloud database, serverless backend functions, and crash
> reporting. Your account data and transaction records are stored in Google Cloud infrastructure
> (Firebase Firestore), encrypted at rest and in transit. Firebase also powers Sign in with Apple,
> and stores the OAuth refresh token for the optional Google Calendar integration described above.
> Firebase's privacy documentation: firebase.google.com/support/privacy.

*(Expanded from line 238 to reference the Google Calendar refresh-token storage, so this section
and the new Google Calendar section above are cross-consistent. Corrected 2026-07-08: removed "and
email/password authentication flows" — Tithe ships Sign in with Apple only. See the "Account
information" correction above for the evidence.)*

#### Apple (App Store, HealthKit, Family Controls)

**[STANDARD] [FACT-CHECK]**
> Subscriptions are billed and managed through Apple's App Store. Fitness data is read locally on
> your device via Apple HealthKit and is never transmitted to our servers or any third party. App
> blocking is managed entirely on your device through Apple's Family Controls (Screen Time)
> framework — we do not receive data about which apps you block.

*(Retained substantively from line 240, "FamilyControls" corrected to "Family Controls" to match
Apple's own naming and the entitlement name used in-app.)* **[FACT-CHECK]** — confirm against
`LEGAL-READINESS.md` line 26: *"Screen7 'no data leaves your device' scoped to app-selection data
('Your app selections stay on your device — Tithe never sees them')"* — ensure the privacy
policy's Family Controls claim and the in-app Screen7 disclosure say the same thing.

---

### Data storage and security

**[STANDARD] [FACT-CHECK]**
> **Server-side (Firebase Firestore, Google Cloud):** Account profile, Dwolla customer references
> (not the underlying KYC data — see above), transfer records, session events, friend connections,
> and the Google Calendar OAuth refresh token (if connected). All data is encrypted at rest and in
> transit. Plaid access tokens and Dwolla references are stored server-side only and are never
> accessible from your device.
>
> **On your device:** Session preferences, blocked app selections, fitness goals and progress,
> schedule configurations, charity selections, and subscription status. This data is stored in your
> device's local database and shared app group container. Linked account display information
> (institution name, last 4 digits) is stored in the iOS Keychain.
>
> All communication between the app and our servers uses TLS encryption. Financial operations are
> processed through Plaid and Dwolla's bank-grade, SOC 2-compliant infrastructure. We do not operate
> our own payment processing systems.

*(Expanded from lines 243-247 to name the Google Calendar refresh token explicitly in the
server-side list, and to clarify that Dwolla customer references — not underlying KYC data — are
what's stored, consistent with the SSN section above.)*

### Organizational security practices

**[STANDARD]** *(Retained verbatim from the live policy, lines 250-265 — access control and
de-provisioning, zero trust architecture, periodic access reviews, end-of-life software
management, vulnerability scanning. No changes proposed; these are operational representations
the team should confirm remain accurate as written, independent of counsel's legal review.)*

---

### Data retention

**[COUNSEL] [FACT-CHECK] — this section needs the most counsel attention of any section in the
draft.**

> We retain your account data and transaction history for as long as your account is active.
>
> **ACH authorization and transfer records.** Tithe retains the text of the ACH authorization you
> accepted, the timestamp of your acceptance, and the record of transfers initiated under that
> authorization for a minimum of two years following the date of the last transaction or the date
> the authorization is revoked, whichever is later. This reflects the minimum recordkeeping period
> Nacha Operating Rules require for ACH authorizations.
>
> **If you delete your account**, we remove your account profile and the data described above from
> our active systems, revoke your Plaid bank connections, deactivate your Dwolla customer account,
> and disconnect your Google Calendar integration. Certain records — specifically the ACH
> authorization and transfer records described above — may be retained for the compliance period
> stated above notwithstanding account deletion, where retention is required by Nacha rules or
> other applicable law. Local data on your device is cleared when you uninstall the app.
> Subscription cancellation is managed separately through Apple — deleting your Tithe account does
> not automatically cancel your App Store subscription.

**[FACT-CHECK] — CRITICAL, DOES NOT MATCH CURRENT CODE:** The paragraph above describes a policy
where ACH authorization/transfer records **survive** account deletion for the stated compliance
period. **The current `deleteAccount` implementation does not do this.**
`backend/functions/index.js` line 1334 purges `"transfers"` and `"consents"` (which holds the
`dwolla_tos` and `ach_authorization` consent records — see `recordConsent`, lines 1202-1231)
unconditionally, with no retention hold. This means:
- Every ACH authorization text and acceptance timestamp is deleted the moment a user deletes their
  account, with **no two-year retention** as the drafted privacy clause and this section claim.
- Every transfer record (amount, status, timestamp) is deleted the same way.

This is a direct conflict between (a) what `PRIVACY-POLICY-DRAFT-CLAUSES.md` Clause 3 says the
policy should promise, (b) what `LEGAL-READINESS.md` line 39 lists as an open counsel question
("Nacha WEB authorization sufficiency... including the two-year retention rule"), and (c) what the
shipped `deleteAccount` function actually does. **This is not a wording decision — it is a choice
between two mutually exclusive positions:**
1. Change the code so `deleteAccount` retains (or exports before purging) transfer/consent records
   for the Nacha-required period, and the policy text above becomes accurate; or
2. Change the policy text to disclose that these records are deleted immediately upon account
   deletion, and separately confirm with counsel whether that is permissible under Nacha rules
   (i.e., does Nacha require retention **regardless of user deletion request**, or does it only set
   a minimum retention period assuming the business chooses to keep operating records at all?).

**Do not publish a retention section until this is resolved — the wrong choice creates a compliance
gap (deleting records Nacha requires you to keep) or a false statement in the privacy policy
(promising retention that doesn't happen), and only counsel can tell the team which of the two
paths above is required vs. optional.** Flagged as `04-COUNSEL-QUESTIONS.md` Q2 (paired with the
Google Calendar `integrations` gap, since both are instances of the same root issue: `deleteAccount`
purges unconditionally with no compliance-hold logic).

**[COUNSEL]** — confirm the exact Nacha rule citation and entry-type period referenced above
(carried from `PRIVACY-POLICY-DRAFT-CLAUSES.md` Clause 3's open flag); confirm whether a
post-deletion retention window is itself something CCPA requires Tithe to disclose as an exception
to the right-to-delete.

---

### Your rights

**[STANDARD] [FACT-CHECK]**
> You can:
> - **Access your data** — view your session history, transaction records, and account details
>   within the app
> - **Delete your account** — permanently remove your data from our servers through the app's
>   settings, subject to the compliance-retention exception described above
> - **Disconnect bank accounts** — unlink your bank at any time through the app; this stops future
>   ACH debits (it does not reverse transfers already initiated)
> - **Google Calendar:** there is currently no standalone control to disconnect Google Calendar.
>   Deleting your account removes Tithe's stored copy of your Google Calendar connection. See
>   "Google Calendar data" above
> - **Revoke permissions** — disable HealthKit, calendar, or notification access through your
>   device settings at any time
>
> For data access requests or questions, contact support@takeyourtithe.com.

*(Expanded from lines 274-278 to qualify the delete-account bullet against the retention exception
above, and to clarify that disconnecting a bank account is prospective-only — consistent with
`revokeBankAuthorization`'s doc comment, `backend/functions/index.js` line 1737: "revocation stops
FUTURE debits only." The Google Calendar bullet is corrected 2026-07-08: it previously promised a
Settings disconnect control that does not exist in the shipped app. See the "Google Calendar data"
section above for the full correction and its counsel flag.)*

---

### California and CCPA/CPRA rights — REPLACES "New York residents" section (expanded, not
removed)

**[COUNSEL] — this entire section is new. The live policy has no CCPA section at all.**

> If you are a California resident, the California Consumer Privacy Act (CCPA) and California
> Privacy Rights Act (CPRA) give you these rights:
>
> - **Right to Know** — request the categories and specific pieces of personal information we
>   collected, why, and with whom we share it.
> - **Right to Delete** — request deletion of personal information we collected, subject to legal
>   exceptions (completing a transaction, detecting fraud, legal and regulatory recordkeeping
>   obligations, including the ACH-authorization retention period described above).
> - **Right to Correct** — request correction of inaccurate personal information.
> - **Right to Opt Out of Sale or Sharing** — Tithe does not sell your personal information and does
>   not share it for cross-context behavioral advertising.
> - **Right to Limit Use of Sensitive Personal Information** — [PLACEHOLDER — see counsel flag
>   below].
> - **Right to Non-Discrimination** — we will not discriminate against you for exercising these
>   rights.
>
> **How to exercise:** contact support@takeyourtithe.com. We respond to verifiable requests within
> 45 days and may need to verify your identity. Authorized agents may submit requests with written
> authorization.

*(This is substantively `PRIVACY-POLICY-DRAFT-CLAUSES.md` Clause 4, integrated. The live policy's
existing "New York residents" section, lines 288-289, should be retained as its own subsection
immediately following this one — it is not superseded, just supplemented.)*

**[COUNSEL] open items:**
1. Confirm whether SSN last-4 qualifies as "sensitive personal information" under CPRA, which would
   require completing the placeholder right-to-limit bullet above and potentially a "Limit the Use
   of My Sensitive Personal Information" link.
2. Confirm whether a "Do Not Sell or Share My Personal Information" link is required given the
   "does not sell/share" representation, or whether CPRA requires the link regardless of the
   underlying practice.
3. Confirm whether other state privacy laws (Colorado, Virginia, Texas, and others as applicable)
   require their own dedicated sections given Tithe's national U.S. availability (the ToS
   eligibility clause requires U.S. residency but does not restrict by state,
   `backend/public/terms/index.html` line 158).
4. Confirm the CPRA "sharing" classification specifically for the Plaid and Dwolla data flows
   (carried from `PRIVACY-POLICY-DRAFT-CLAUSES.md` cross-clause flag #1-2).

### New York residents

**[STANDARD]** *(Retained verbatim from the live policy, line 289 — "If you are a New York
resident, you have the right to request disclosure...")*

---

### Analytics and tracking / Do Not Track

**[STANDARD]** *(Retained verbatim, lines 282-286 — no third-party analytics, no ad SDKs, only
Firebase Crashlytics; no DNT response because no tracking occurs.)*

---

### Children's privacy

**[STANDARD] [COUNSEL]**
> Tithe is not intended for users under 18. We do not knowingly collect data from minors. If you
> believe a minor has created an account, contact us and we will delete it, including any Social
> Security number, bank information, or Google Calendar data associated with that account.

*(Expanded from line 292 to reference the specific sensitive-data categories this app collects, so
the deletion commitment is explicit rather than generic.)* **[COUNSEL]** — confirm this
representation is sufficient given the payments/KYC nature of the app; confirm whether COPPA
analysis is needed at all given the stated 18+ eligibility requirement in the ToS (an app that
requires 18+ eligibility and does not knowingly serve minors generally has a lower COPPA exposure
profile, but this is counsel's determination, not this team's).

---

### Changes to this policy

**[STANDARD]** *(Retained verbatim, line 295.)*

### Contact

**[STANDARD]** *(Retained verbatim, line 298.)*

---

## Cross-reference: does this draft match what the app actually presents at consent time?

This draft privacy policy is loaded in-app via `PrivacyPolicyView.swift`
(`Tithe/Views/PrivacyPolicyView.swift`), which loads `https://takeyourtithe.com/privacy` in a
`WKWebView` (`Tithe/Views/LegalWebView.swift`). The in-app **consent capture** (checkbox
acceptance) happens on two separate screens and does **not** itself display this policy text — it
links out to it:

- `Screen9A_KYCCollection.swift` — the Dwolla ToS/Privacy checkbox links to `LegalLinks.dwollaTerms`
  and `LegalLinks.dwollaPrivacy` (Dwolla's own pages, not Tithe's), per
  `Tithe/Views/LegalConsentView.swift` lines 8-11.
- `Screen9B_LinkAccounts.swift` — the ACH authorization checkbox shows the authorization text
  inline (line 313-318, `achAuthorizationText`) but does not itself link to Tithe's privacy policy.

**[FACT-CHECK]** — confirm this is the intended architecture: Tithe's own privacy policy is
available generally (Settings, onboarding footer links) but is not itself gated behind a
checkbox at the KYC/linking screens — only Dwolla's ToS/Privacy and the ACH authorization text are
checkbox-gated. If a specific disclosure (e.g., the SSN paragraph) is legally required to be
affirmatively acknowledged rather than merely published, that would require a product change, not
just a policy-text change — flag to counsel and engineering together.

---

## Needs licensed counsel

1. Whether this draft, once finalized, is sufficient to publish as the operative privacy policy for
   a fintech-adjacent iOS app moving real ACH money — overall sufficiency call.
2. The Data Retention section's core conflict: does Nacha require ACH authorization/transfer
   records to survive a user's account-deletion request, or does account deletion take priority?
   This determines whether `deleteAccount` needs an engineering fix or the retention paragraph
   needs to be rewritten to disclose immediate deletion. See detailed flag above.
3. Whether SSN last-4 is CPRA "sensitive personal information" triggering the right-to-limit.
4. Dwolla's and Plaid's classification (service provider / contractor / third party) under
   CCPA/CPRA, and whether that changes required disclosure language.
5. Whether other state privacy laws (CO, VA, TX, etc.) require dedicated sections.
6. Whether shipping Google Calendar with account deletion as the only way to remove a stored token
   (the `deleteAccount`/`integrations` code gap is already fixed), and no standalone in-app
   disconnect control (still missing as of 2026-07-08), satisfies Google API Services User Data
   Policy (Limited Use) verification requirements.
7. Whether Firestore/Google Cloud's role warrants explicit processor disclosure or a
   data-processing agreement under GDPR or equivalent, depending on actual/anticipated user
   geography.
8. Confirmation of the correct contracting entity name (Tithe LLC vs. Take Your Tithe LLC) across
   all documents — likely a corporate-records fact, but should be resolved with counsel's
   knowledge of how the entity is actually formed and how it should appear in consumer-facing
   legal documents.
9. Whether the TLS/encryption standard should be named explicitly in the SSN paragraph.
10. Sufficiency of the "Tithe does not store your Social Security number" claim against Cloud
    Functions / Google Cloud platform-level logging outside the team's direct log-statement
    control.
