# Plaid Production Access — Security Questionnaire Responses

**Application:** Tithe (iOS)
**Operator:** Ireland McGill
**Date:** May 12, 2026

---

## Question 2: Information Security Policy

> Does your organization have a documented information security policy and procedures that have been operationalized to identify, mitigate, and monitor information security risks relevant to your business?

**Answer: Yes.**

Tithe operates under a documented security architecture with the following operationalized controls:

**Architecture & Data Isolation:**
- All consumer financial data (Plaid access tokens, transfer records) is stored server-side in Firebase Cloud Firestore with strict security rules that block all client-side access to sensitive collections (`allow read, write: if false` on `plaidItems` and `transfers`)
- On-device data is limited to non-sensitive account metadata (institution name, account name, last 4 digits, account type) stored in the iOS Keychain with hardware-backed encryption
- Banking credentials never touch Tithe's infrastructure — Plaid handles all credential exchanges directly

**Risk Identification & Mitigation:**
- Principle of least privilege: the iOS client receives only the data it needs to display (account mask, institution name). Access tokens, full account numbers, and routing numbers are never transmitted to the client
- Processor tokens (Plaid-to-Dwolla) are single-use and not stored after funding source creation
- Firebase Auth enforces authentication on every Cloud Function call (`request.auth` check)
- Firestore security rules enforce per-user data isolation — users can only access their own documents

**Monitoring:**
- Firebase Cloud Functions emit structured logs for all token exchanges, transfer initiations, and account deletions
- Firebase Crashlytics monitors application stability with anonymous user ID attribution
- Firestore security rules violations are logged by Firebase's built-in audit system

**Evidence:**
- `backend/firestore.rules` — Firestore security rules (lines 27-29: plaidItems blocked from client)
- `backend/functions/index.js` — Cloud Functions with auth checks on every endpoint
- `Tithe/Services/KeychainService.swift` — Keychain storage with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`

---

## Question 3: Access Controls

> What access controls does your organization have in place to limit access to production assets (physical or virtual) and sensitive data?

**Answer:**

**Server-Side Access Controls:**
- **Firebase project access:** Single-owner project (`tithe-app-192e5`). Only the project owner (Ireland McGill) has Firebase Console access. No additional IAM roles have been granted
- **Firestore security rules** enforce strict per-user isolation:
  - User documents: `request.auth.uid == uid` — users can only read/write their own data
  - `plaidItems` collection: `allow read, write: if false` — access tokens are completely inaccessible to any client, including the app itself. Only Cloud Functions (running under the Firebase Admin SDK with service account credentials) can read/write this collection
  - `transfers` collection: client read-only, Cloud Functions write-only — ensures NACHA audit trail integrity
  - `inviteTokens` and `stats`: authenticated read-only, writes by Cloud Functions only
- **Cloud Function authentication:** Every callable Cloud Function verifies `request.auth` before processing. Unauthenticated requests are rejected immediately
- **Environment secrets:** Plaid and Dwolla API credentials are stored in Cloud Functions environment variables, not in client code or version-controlled `.env` files in production

**Client-Side Access Controls:**
- **iOS Keychain:** Linked account metadata stored with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` — data is encrypted by the Secure Enclave, inaccessible until device is unlocked after reboot, and cannot be backed up to iCloud
- **No sensitive data on device:** Access tokens, full account numbers, and routing numbers are never stored on, or transmitted to, the iOS client
- **Sign in with Apple:** 3-step cryptographic nonce flow prevents credential replay attacks

**Evidence:**
- `backend/firestore.rules` — Complete Firestore security rules
- `backend/functions/index.js` — `request.auth` checks on lines 64, 104, 197, 247, 308, 384, 498, 604, 792, 828, 911

---

## Question 4: Consumer MFA Before Plaid Link

> Does your organization provide multi-factor authentication (MFA) for consumers on the mobile and/or web applications before Plaid Link is surfaced?

**Answer: Effectively yes, via Sign in with Apple's built-in biometric/device authentication.**

Tithe requires Sign in with Apple before Plaid Link is accessible. Sign in with Apple provides device-level authentication that inherently includes:
- **Biometric verification** (Face ID or Touch ID) as part of the Apple ID sign-in flow
- **Device passcode** as fallback
- **Cryptographic nonce verification** — Tithe generates a secure random nonce, sends its SHA256 hash to Apple, and verifies the raw nonce with Firebase, preventing credential replay

The onboarding flow enforces this sequence:
1. Screen 3: User must complete Sign in with Apple (biometric + Apple ID = two factors)
2. Screens 4-8: User configures tithe method and amount
3. Screen 9B: Plaid Link is presented — only reachable after successful authentication

All Cloud Functions (including `createLinkToken`) independently verify Firebase Auth before processing, so Plaid Link cannot be invoked without a valid authenticated session.

**Note:** Tithe does not implement a separate app-level MFA flow (e.g., SMS OTP) beyond Sign in with Apple's built-in biometric authentication. If Plaid requires explicit app-level MFA independent of Apple's device authentication, this can be implemented using Firebase Auth's phone verification.

**Evidence:**
- `Tithe/Services/AuthService.swift` — Sign in with Apple nonce flow (lines 78-88)
- `Tithe/Screens/Screen3_SignIn.swift` — Auth gate before Plaid Link
- `backend/functions/index.js` — `createLinkToken` requires `request.auth` (line 64)

---

## Question 5: MFA for Critical Systems

> Is multi-factor authentication (MFA) in place for access to critical systems that store or process consumer financial data?

**Answer: Yes.**

**Firebase Console (production infrastructure):**
- Access requires Google Account authentication with MFA enforced by Google's security policies
- Single-owner project — no additional users have access to the Firebase Console, Firestore data, or Cloud Functions

**Apple Developer Account:**
- Protected by Apple ID with two-factor authentication (mandatory for all Apple Developer accounts)

**Plaid Dashboard:**
- Protected by Plaid's own authentication with MFA

**Dwolla Dashboard:**
- Protected by Dwolla's own authentication requirements

**Source Code:**
- GitHub repository with two-factor authentication enabled on the owner's account

---

## Question 6: TLS 1.2+ Encryption in Transit

> Does your organization encrypt data in-transit between clients and servers using TLS 1.2 or better?

**Answer: Yes.**

**All data in transit is encrypted with TLS 1.2 or higher:**

- **iOS to Firebase Cloud Functions:** All API calls use Firebase SDK's `httpsCallable()` which enforces HTTPS. Apple's App Transport Security (ATS) — enabled by default and not overridden in Tithe — requires TLS 1.2 minimum for all network connections
- **Cloud Functions to Plaid API:** The Plaid Node.js SDK communicates over HTTPS (TLS 1.2+) to Plaid's API endpoints
- **Cloud Functions to Dwolla API:** The Dwolla Node.js SDK communicates over HTTPS (TLS 1.2+) to Dwolla's API endpoints
- **Cloud Functions to Firestore:** Internal Google Cloud communication uses Google's authenticated, encrypted internal transport
- **OAuth redirect:** The Plaid OAuth redirect URI (`https://app.takeyourtithe.com/oauth`) uses HTTPS exclusively
- **No plaintext HTTP endpoints:** The application does not expose or connect to any non-HTTPS endpoints

**iOS ATS Enforcement:**
- Tithe's `Info.plist` does not contain `NSAppTransportSecurity` exceptions — ATS is fully enforced, requiring TLS 1.2+ for all connections
- This is verified at the OS level by iOS and cannot be bypassed by the application

**Evidence:**
- `backend/functions/index.js` — All endpoints use `onCall` (HTTPS callable)
- Firebase SDK enforces HTTPS for all `httpsCallable()` calls
- iOS ATS documentation: all connections require TLS 1.2 minimum by default

---

## Question 7: Encryption at Rest

> Does your organization encrypt consumer data you receive from the Plaid API at-rest?

**Answer: Yes, at all storage layers.**

**Server-Side (Firebase Cloud Firestore):**
- All Firestore data is encrypted at rest using Google Cloud's default encryption (AES-256)
- This includes Plaid access tokens stored in the `plaidItems` collection
- Encryption is managed automatically by Google Cloud — keys are rotated per Google's key management policies
- Data is encrypted at the storage layer, in transit between storage systems, and in backups

**On-Device (iOS Keychain):**
- The only Plaid-sourced data stored on-device is non-sensitive account metadata: institution name, account name, last 4 digits, and account type
- This metadata is stored in the iOS Keychain with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` protection class:
  - Encrypted by the device's Secure Enclave using hardware-backed keys
  - Accessible only when the device is unlocked
  - Cannot be extracted from device backups
  - Cannot be synced to iCloud Keychain (device-only flag)

**What is NOT stored:**
- Full account numbers and routing numbers — never received by Tithe
- Banking credentials — handled entirely by Plaid
- Processor tokens — single-use, not persisted after funding source creation

**Evidence:**
- `Tithe/Services/KeychainService.swift` — `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` (lines 50, 91)
- `backend/functions/index.js` — access tokens stored in Firestore `plaidItems` collection (line 220)
- Google Cloud encryption at rest documentation: all Firestore data encrypted with AES-256

---

## Question 8: Vulnerability Scanning

> Do you actively perform vulnerability scans against your employee and contractor machines (e.g., laptops) and production assets (e.g., server instances) to detect and patch vulnerabilities?

**Answer: Partially — production infrastructure is managed; endpoint scanning is not formalized.**

**Production Assets (Managed by Google Cloud / Firebase):**
- Tithe's backend runs entirely on Firebase Cloud Functions (serverless). There are no self-managed servers, VMs, or containers to scan
- Google Cloud manages all underlying infrastructure security, including OS patching, network security, and vulnerability scanning for the serverless runtime
- Firebase/Google Cloud provides built-in DDoS protection, network isolation, and automatic security updates

**Dependencies:**
- Node.js dependencies (`plaid`, `dwolla-v2`, `firebase-admin`, `firebase-functions`) are monitored for known vulnerabilities via `npm audit`
- iOS dependencies are managed via Swift Package Manager with version pinning

**Development Machines:**
- Development is conducted on macOS with FileVault disk encryption enabled and automatic security updates
- No formalized endpoint vulnerability scanning tool (e.g., CrowdStrike, Carbon Black) is currently deployed
- This is a solo-developer project; there are no contractor machines

**If required for production approval**, we can implement:
- Automated `npm audit` as part of the deployment pipeline
- GitHub Dependabot for automated dependency vulnerability alerts
- A formalized endpoint protection solution for development machines

---

## Question 9: Privacy Policy

> Does your organization have a privacy policy for the application where Plaid Link will be deployed? Please provide a link to the policy, if available.

**Answer: Yes.**

Tithe has a comprehensive privacy policy that is:

1. **Displayed in-app** via `PrivacyPolicyView.swift` — accessible from the onboarding flow and Settings screen
2. **Available on the web** at: **https://app.takeyourtithe.com/privacy-policy.html**
3. **Production draft** with expanded Plaid-specific detail at: `docs/privacy-policy-plaid-production.md` (ready to deploy)

**Plaid-specific coverage in the privacy policy includes:**
- What Plaid handles directly (credentials, full account numbers — Tithe never sees these)
- What Tithe receives from Plaid (institution name, account name, last 4 digits, account type, access token)
- How access tokens are handled (server-side only, never on device, never shared beyond Plaid/Dwolla)
- Processor token lifecycle (single-use, not stored)
- How to disconnect bank accounts and what happens to tokens (revoked via `itemRemove`)
- Full account deletion flow including Plaid token revocation

**Evidence:**
- `Tithe/Views/PrivacyPolicyView.swift` — In-app privacy policy
- `docs/privacy-policy-plaid-production.md` — Production draft with full Plaid detail
- Web URL: https://app.takeyourtithe.com/privacy-policy.html

---

## Question 10: Consumer Consent

> Does your organization obtain consent from consumers for the collection, processing, and storage of their data?

**Answer: Yes.**

**Consent is obtained at multiple points in the user journey:**

1. **Sign in with Apple (Screen 3):** Users explicitly authenticate and authorize account creation. A disclosure states: "Your name and email stay on your device unless you say otherwise"

2. **Privacy Policy Disclosure:** The privacy policy is accessible during onboarding and from the Settings screen. It details all data collection, processing, storage, and third-party sharing practices

3. **Plaid Link Consent (Screen 9B):** When users tap to link a bank account, Plaid's own Link module presents its own consent flow. Users must explicitly authorize the connection within Plaid's UI before any data is shared with Tithe

4. **HealthKit Authorization (Screen 10-11, Wellbeing method only):** iOS presents a native system permission dialog. Users choose exactly which health data categories to share. This can be revoked at any time in iOS Settings

5. **Screen Time / Family Controls (Screen 6-7):** iOS presents a native system authorization dialog before Tithe can manage app blocking. The priming screen explicitly states: "This permission stays on your device. It is never shared with Tithe or any third party"

6. **Notification Permission (Screen 12):** Standard iOS notification authorization dialog

7. **ACH Transfer Authorization:** Before any fund transfer, users provide explicit pre-authorized debit consent text, which is recorded as part of the NACHA-compliant audit trail in Firestore

**No data collection occurs before user consent at each stage.** Each permission is independently revocable.

**Evidence:**
- `Tithe/Screens/Screen3_SignIn.swift` — Auth + disclosure
- `Tithe/Views/PlaidLinkView.swift` — Plaid's built-in consent flow
- `Tithe/Screens/Screen7_FamilyControlsPriming.swift` — Privacy-first messaging
- `docs/privacy-policy-plaid-production.md` — Full privacy disclosures

---

## Question 11: Data Deletion and Retention Policy

> Does your organization have a defined and enforced data deletion and retention policy that is in compliance with applicable data privacy laws, and is this policy reviewed periodically?

**Answer: Yes.**

**Documented Policy:**
The privacy policy (Section 5: Data Retention and Deletion) defines:
- **Active accounts:** Data retained for the duration of the account
- **Bank disconnection:** Users can disconnect bank accounts at any time, which revokes the Plaid access token immediately
- **Subscription cancellation:** Does not delete data (users must use account deletion)
- **Account deletion:** Permanent and irreversible

**Enforced Deletion Pipeline (Cloud Function: `deleteAccount`):**
The `deleteAccount` Cloud Function executes a comprehensive, automated 5-step deletion:

1. **Plaid token revocation:** Iterates all `plaidItems` documents, calls `plaidClient.itemRemove()` for each access token — ensures Plaid can no longer access the user's bank data
2. **Dwolla customer deactivation:** Calls Dwolla API to deactivate the customer account — prevents further ACH transfers
3. **Firestore subcollection deletion:** Batch-deletes all documents in `plaidItems`, `transfers`, `sessionEvents`, `connections`, and `consequences`
4. **User document deletion:** Deletes the root user document from Firestore
5. **Firebase Auth deletion:** Permanently deletes the authentication record via `admin.auth().deleteUser(uid)`

On-device, the iOS client clears all Keychain entries when the auth state listener detects the user has been deleted.

**Compliance:**
- CCPA: Section 8 of the privacy policy covers California residents' rights (right to know, right to delete, right to non-discrimination)
- Apple App Store Guidelines 5.1.1: Account deletion requirement satisfied
- The policy includes contact information (irelandemcgill@gmail.com) for data subject requests

**Evidence:**
- `backend/functions/index.js` — `deleteAccount` Cloud Function (lines 908-981)
- `docs/privacy-policy-plaid-production.md` — Sections 5 (Retention/Deletion), 6 (User Rights), 8 (CCPA)
- `Tithe/Services/AuthService.swift` — Client-side deletion trigger + Keychain cleanup
