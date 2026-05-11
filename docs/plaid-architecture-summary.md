# Tithe — Technical Architecture Summary

**Prepared for:** Plaid Production Review
**Date:** May 2026
**Contact:** Ireland McGill — irelandemcgill@gmail.com
**App:** Tithe (iOS) — com.takeyourtithe.tithe
**Website:** https://app.takeyourtithe.com

---

## What Tithe Does

Tithe is a focus management app for iOS. Users set focus sessions that block distracting apps via Apple Screen Time. If a user ends a session early, a small self-set dollar amount (their "tithe") transfers from their checking account to their own savings or investment account. This is a **me-to-me transfer** — the user's money never leaves their ownership or control.

## How Plaid Is Used

**Product:** Auth only. No Transactions, Balance, Identity, or Income products are used.

**Purpose:** Verify ownership of two bank accounts belonging to the same user — a checking account (source) and a savings/investment account (destination). Plaid Auth provides the account verification necessary to create Dwolla funding sources via processor tokens.

**User Flow:**
1. User selects "Future" (savings) as their tithe method during onboarding
2. User links checking account via Plaid Link (purpose: source)
3. User links savings/investment account via Plaid Link (purpose: destination)
4. When a focus session is broken early, Tithe initiates a Dwolla me-to-me ACH transfer between the two linked accounts

## Data Architecture

### What Tithe Receives from Plaid Link (iOS)

| Field | Example | Purpose |
|-------|---------|---------|
| publicToken | (single-use) | Exchanged server-side for access token |
| institution.name | "Chase" | Display in account confirmation UI |
| account.name | "Total Checking" | Display in account confirmation UI |
| account.mask | "4289" | Display last-4 for account identification |
| account.subtype | "checking" | Distinguish source vs destination |

**Not collected:** Account numbers, routing numbers, balances, transaction history, credentials, SSN, identity data.

### Server-Side Token Flow

```
iOS App                    Cloud Functions (Firebase)           Plaid API
   │                              │                                │
   ├── publicToken ──────────────>│                                │
   │                              ├── exchangePublicToken ────────>│
   │                              │<── accessToken + itemId ───────┤
   │                              │                                │
   │                              │  (accessToken stored in        │
   │                              │   Firestore — NEVER sent       │
   │                              │   back to iOS client)          │
   │                              │                                │
   │── createFundingSource ──────>│                                │
   │                              ├── processorTokenCreate ───────>│
   │                              │<── processor_token ────────────┤
   │                              │                                │
   │                              ├── processor_token ────────────>│ Dwolla
   │                              │<── funding_source_url ─────────┤
   │                              │                                │
   │<── success ──────────────────┤                                │
```

### Storage Locations

| Data | Location | Access Control |
|------|----------|---------------|
| Access tokens | Firestore `users/{uid}/plaidItems/{itemId}` | Cloud Functions only — `allow read, write: if false` |
| Processor tokens | Not stored | Single-use, consumed immediately |
| Account metadata (name, mask) | iOS Keychain | `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` |
| Transfer audit records | Firestore `users/{uid}/transfers/{id}` | Client read-only, Cloud Functions write |
| Dwolla funding source URLs | Firestore (user doc + plaidItem doc) | Cloud Functions only |

### Security Practices

- Access tokens never leave the server (Cloud Functions only)
- Firestore security rules block all client access to `plaidItems` collection
- iOS Keychain storage uses device-locked encryption
- All Cloud Functions require Firebase Auth verification (`request.auth.uid`)
- Processor tokens are single-use and never persisted
- HTTPS/TLS for all client-server communication (Firebase default)

## Account Deletion

Full cascading cleanup compliant with Apple App Store Review Guidelines 5.1.1:

1. **Plaid:** `itemRemove` called for every linked Plaid item (revokes access tokens)
2. **Dwolla:** Customer deactivated (prevents future transfers)
3. **Firestore:** All subcollections deleted (plaidItems, transfers, sessionEvents, connections, consequences)
4. **Firestore:** User document deleted
5. **Firebase Auth:** Authentication record deleted
6. **iOS:** Keychain cleared locally

## Transfer Execution (Dwolla)

Tithe uses Dwolla for ACH transfers. Tithe never holds, custodies, or transmits user funds directly.

- **Customer type:** Unverified (sufficient for me-to-me transfers)
- **Transfer type:** Me-to-me — same person's checking to their own savings
- **Transfer trigger:** User breaks a focus session early (voluntary, user-initiated session)
- **Transfer amount:** User-set during onboarding (stored as `titheAmount`)
- **Authorization:** User accepts POA (pre-authorized debit) language during onboarding

## Infrastructure

| Component | Provider |
|-----------|----------|
| Backend | Firebase Cloud Functions (Node.js 22) |
| Database | Cloud Firestore |
| Auth | Firebase Auth (Sign in with Apple + email) |
| Bank linking | Plaid (Auth product) |
| ACH transfers | Dwolla |
| Donations | Every.org |
| Fitness data | Apple HealthKit (local only) |
| App blocking | Apple Screen Time / Family Controls |

## Regulatory Status

- **Money transmission opinion letter:** In progress with outside counsel
- **Transfer model:** Me-to-me only — user's funds move between their own accounts
- **Tithe does not:** Hold funds, pool funds, transmit funds between different people, or act as a financial intermediary
