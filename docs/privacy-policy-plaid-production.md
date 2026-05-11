# Tithe — Privacy Policy (Production Draft)

**Effective Date:** [TBD — update before submission]
**Last Updated:** May 11, 2026
**Operator:** Ireland McGill
**Contact:** irelandemcgill@gmail.com
**App:** Tithe (iOS)
**Website:** https://app.takeyourtithe.com

---

## Overview

Tithe is a focus management application that blocks distracting apps during user-initiated focus sessions. If a session ends early, the app redirects the user's attention through one of three methods: a self-directed savings transfer, a charitable donation, or a fitness activity. This policy describes what data Tithe collects, how it is used, stored, and protected, and how users can exercise their rights.

---

## 1. Information We Collect

### 1.1 Account Information
When you create a Tithe account, we collect:
- **Email address** (via Sign in with Apple or email registration)
- **Display name** (from Apple ID or user-provided)

This information is stored in Firebase (Google Cloud) with encryption at rest and in transit.

### 1.2 Focus Session Data
Tithe records the start time, end time, duration, and outcome (completed or exited early) of each focus session. Session data is stored locally on your device and synced to Firebase for cross-session analytics visible only to you.

### 1.3 Bank Account Information (Savings Tithe Method)
If you choose the savings tithe method, Tithe uses **Plaid** to link your bank accounts. During this process:

**What Plaid handles directly (Tithe never sees):**
- Your bank login credentials (username, password, MFA)
- Full account numbers and routing numbers

**What Tithe receives from Plaid:**
- Institution name (e.g., "Chase")
- Account name (e.g., "Total Checking")
- Last four digits of the account number (e.g., "4289")
- Account type (e.g., "checking," "savings")
- A secure access token for server-side operations

**How access tokens are handled:**
- Access tokens are exchanged server-side and stored in Firebase Cloud Firestore
- Access tokens are **never transmitted to or stored on your device**
- Access tokens are **never shared with any party other than Plaid and Dwolla** (our ACH transfer provider)
- Access tokens are revoked and deleted when you disconnect an account or delete your Tithe account

**Processor tokens:**
- Tithe creates Plaid processor tokens to establish Dwolla funding sources
- Processor tokens are single-use and are **not stored** after the funding source is created

### 1.4 Transfer Data (Savings Tithe Method)
When a savings transfer is initiated, Tithe records:
- Transfer amount, status, and timestamp
- Source and destination funding source identifiers (not account numbers)
- Session ID that triggered the transfer
- User's pre-authorized debit authorization text

Transfer records are stored in Firebase and are accessible only to the authenticated user and server-side functions.

### 1.5 Donation Data (Charity Tithe Method)
If you choose the charity tithe method, donations are processed entirely by **Every.org**, a registered 501(c)(3) fiscal sponsor. Tithe records only the donation amount and the selected nonprofit. Payment information is collected and processed by Every.org and is never seen or stored by Tithe.

### 1.6 Health and Fitness Data (Wellbeing Tithe Method)
If you choose the wellbeing tithe method, Tithe requests read access to:
- Active energy burned (from Apple HealthKit)
- Workout session data (from Apple HealthKit)

This data is read locally on your device and is **never transmitted to Tithe's servers, Firebase, or any third party.** HealthKit access can be revoked at any time in iOS Settings.

### 1.7 App Blocking Preferences
The list of apps you choose to block during focus sessions is managed by Apple's Screen Time and Family Controls frameworks. This data is stored locally on your device by Apple and is **never transmitted to Tithe's servers.**

### 1.8 Device and Technical Data
Tithe collects minimal technical data for crash reporting and stability:
- Crash logs (via Firebase Crashlytics, disabled in development builds)
- Anonymous user identifier for crash attribution

Tithe does **not** collect device identifiers, advertising identifiers (IDFA), IP addresses, location data, contacts, photos, browsing history, or any data for advertising or analytics purposes.

---

## 2. How We Use Your Information

| Data | Purpose | Shared With |
|------|---------|-------------|
| Email, display name | Account management, subscription | Firebase (Google Cloud) |
| Session data | Display session history to user | Firebase (Google Cloud) |
| Bank account metadata | Display linked account in app UI | Stored locally (Keychain) |
| Plaid access tokens | Create processor tokens for transfers | Plaid, Dwolla (server-side only) |
| Transfer records | Audit trail, display transfer history | Firebase (Google Cloud) |
| Donation records | Display donation history | Firebase (Google Cloud) |
| Health data | Verify fitness goal completion | Never transmitted — local only |
| Blocked apps list | Enforce focus sessions | Never transmitted — local only |

Tithe does **not** sell, rent, license, or share your personal data with advertisers, data brokers, or any third party for marketing purposes.

---

## 3. Third-Party Services

Tithe integrates with the following services, each governed by its own privacy policy:

| Service | Purpose | Data Shared |
|---------|---------|-------------|
| **Plaid** ([plaid.com/legal](https://plaid.com/legal)) | Bank account verification | Access tokens (server-side only) |
| **Dwolla** ([dwolla.com/legal/privacy](https://www.dwolla.com/legal/privacy)) | ACH transfer execution | Processor tokens, funding source names |
| **Every.org** ([every.org/privacy](https://www.every.org/privacy)) | Charitable donation processing | Donation amount, nonprofit selection |
| **Firebase / Google Cloud** ([firebase.google.com/support/privacy](https://firebase.google.com/support/privacy)) | Backend infrastructure, auth, database | Account data, session data, transfer records |
| **Apple HealthKit** | Fitness data for wellbeing tithe | None — data stays on device |
| **Apple Screen Time** | App blocking during sessions | None — data stays on device |

---

## 4. Data Storage and Security

### 4.1 Server-Side (Firebase / Google Cloud)
- All data in transit is encrypted via TLS
- All data at rest is encrypted using Google Cloud's default encryption
- Firestore security rules enforce per-user data isolation
- Plaid access tokens are stored in a Firestore collection that **blocks all client-side access** — only server-side Cloud Functions can read or write this data

### 4.2 On-Device (iOS)
- Linked account metadata is stored in the iOS Keychain with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` protection
- Health data and blocked app lists remain on-device and are never synced to any server
- Focus session data is stored locally via SwiftData (SQLite with Apple's data protection)

### 4.3 Access Controls
- All server-side operations require Firebase Authentication
- Cloud Functions verify `request.auth.uid` before processing any request
- Users can only access their own data — no cross-user data access is possible

---

## 5. Data Retention and Deletion

### 5.1 Active Accounts
Data is retained for the duration of your active Tithe account. You may disconnect bank accounts at any time within the app, which revokes the associated Plaid access token.

### 5.2 Account Deletion
You may delete your Tithe account at any time from the Settings screen. Deletion is permanent and includes:

1. **Plaid items:** All access tokens are revoked via Plaid's `itemRemove` API
2. **Dwolla customer:** Customer account is deactivated
3. **Firestore data:** All user data and subcollections are deleted (plaidItems, transfers, session events, connections, consequences, user document)
4. **Firebase Auth:** Authentication record is permanently deleted
5. **On-device data:** iOS Keychain entries are cleared

Account deletion is irreversible. There is no recovery period.

### 5.3 Subscription Cancellation
Canceling your subscription does not delete your account or data. To delete your data, use the account deletion option in Settings.

---

## 6. Your Rights and Choices

- **Disconnect bank accounts** at any time within the app
- **Revoke HealthKit access** in iOS Settings > Privacy > Health
- **Disable notifications** in iOS Settings
- **Delete your account** and all associated data from Settings within the app
- **Request data export** by contacting irelandemcgill@gmail.com
- **Opt out of crash reporting** — Crashlytics is disabled in development; production crash data contains no personally identifiable information beyond an anonymous user ID

---

## 7. Children's Privacy

Tithe is not directed at children under 13. We do not knowingly collect personal information from children under 13. If we learn that we have collected information from a child under 13, we will delete that information promptly.

---

## 8. California Privacy Rights (CCPA)

If you are a California resident, you have the right to:
- Know what personal information we collect and how it is used
- Request deletion of your personal information
- Not be discriminated against for exercising your privacy rights

Tithe does not sell personal information. To exercise your rights, contact irelandemcgill@gmail.com.

---

## 9. Changes to This Policy

We may update this policy from time to time. Material changes will be communicated through the app or via email. Continued use of Tithe after changes constitutes acceptance of the updated policy.

---

## 10. Contact

For questions, concerns, or data requests:

**Ireland McGill**
Email: irelandemcgill@gmail.com
Website: https://app.takeyourtithe.com
