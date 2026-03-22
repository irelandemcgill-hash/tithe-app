# External Integrations

**Analysis Date:** 2026-03-22

## APIs & External Services

**Banking & Financial:**
- Plaid - Bank account linking and authentication
  - SDK: LinkKit (iOS)
  - Backend SDK: plaid v26.0.0 (Node.js)
  - Auth: PLAID_CLIENT_ID, PLAID_SECRET (stored in Firebase function environment)
  - Environment: Sandbox (DEBUG) and Production modes configured in `PlaidConfiguration.isSandbox`
  - Implementation files:
    - iOS: `Tithe/Services/PlaidConfiguration.swift`, `Tithe/Views/PlaidLinkView.swift`, `Tithe/Services/BankConnectionService.swift`
    - Backend: `backend/functions/index.js` (createLinkToken, exchangePublicToken functions)

**Charitable Donations:**
- Every.org - Charity donation and payment processing
  - Integration type: Browser-based redirect flow (Safari)
  - URL scheme: `https://www.every.org/[charitySlug]`
  - Query parameters: `amount`, `frequency`, `success_url`, `exit_url`, `no_exit`
  - Success callback: `tithe://donation-complete`
  - Exit callback: `tithe://donation-exit`
  - Implementation: `Tithe/Services/DonationService.swift`, `Tithe/Models/Charity.swift`
  - Supported charities: Doctors Without Borders, Khan Academy, The Nature Conservancy, Feeding America, St. Jude Children's

## Data Storage

**Databases:**
- Firestore (Firebase Cloud Database)
  - Purpose: Persists Plaid access tokens securely server-side (never sent to client)
  - Structure: `users/{userId}/plaidItems/{itemId}`
  - Stored fields: `accessToken`, `itemId`, `createdAt`
  - Client: firebase-admin SDK (backend only)
  - Connection: Automatic via Firebase project ID `tithe-app-192e5`

**File Storage:**
- Local filesystem only
  - App Groups container: `group.com.takeyourtithe.tithe` for inter-process data
  - Persistent storage: UserDefaults with app group suite
  - Data stored locally: Last donation, selected charity, linked account info
  - Implementation: `Tithe/Services/LinkedAccountStore.swift`, `Tithe/Services/DonationService.swift` (DonationStore struct)

**Caching:**
- UserDefaults - Local user preferences and recent state
  - Shared across main app and extensions via app groups

## Authentication & Identity

**Auth Provider:**
- Custom/Manual - No centralized auth system detected
  - Current state: Temp user ID used in backend (`"temp-user-id"`)
  - TODO locations: `BankConnectionService.swift` line 141, 173
  - Pattern: User ID required for Plaid link token creation and public token exchange
  - Session management: Not yet implemented
  - Notes: App lacks user registration/login flow; intended for future implementation

**Security Notes:**
- Plaid public tokens exchanged on backend only (never stored on client)
- Plaid access tokens stored in Firestore (never sent to client)
- Deep link validation: Basic scheme check in `TitheApp.swift` handleDeepLink method

## Monitoring & Observability

**Error Tracking:**
- Not detected - No Sentry, Crashlytics, or similar integration

**Logs:**
```bash
# View Firebase function logs
firebase functions:log
```

**Logging Approach:**
- Print statements for debugging
- Examples: `BankConnectionService.swift` lines 183, 187, 190; `PlaidLinkView.swift` lines 34, 47

## CI/CD & Deployment

**Hosting:**
- Google Cloud Platform (Firebase)
  - Functions deployed to: us-central1
  - Firebase project: tithe-app-192e5

**CI Pipeline:**
- Not detected - Manual deployment likely
  - Backend deploy: `firebase deploy --only functions`

**App Distribution:**
- iOS: Apple App Store (target platform)
- Bundle ID: `com.takeyourtithe.tithe`

## Environment Configuration

**Required env vars (Backend):**
- `PLAID_CLIENT_ID` - Plaid API client ID
- `PLAID_SECRET` - Plaid API secret
- `PLAID_ENV` - Environment: "sandbox" or "production"
- `PLAID_REDIRECT_URI` (optional) - OAuth redirect URI if using Plaid OAuth flow

**Optional env vars:**
- `GCLOUD_PROJECT` - For local Firebase emulator (not needed when deployed)

**Secrets location:**
- Firebase Cloud Functions environment variables (project config)
- Local dev: `backend/functions/.env` (template: `backend/functions/.env.example`)

**Note:** `.env` file contents not visible per security policy; assumed to contain Plaid credentials

## Webhooks & Callbacks

**Incoming:**
- Donation callbacks via deep links:
  - `tithe://donation-complete` - Success redirect from Every.org
  - `tithe://donation-exit` - User exit redirect from Every.org
  - `tithe://plaid-oauth` - Plaid OAuth redirect (future, not yet implemented)
- Deep link handler: `TitheApp.swift` lines 10-24

**Outgoing:**
- Bank connection callbacks to Plaid Link UI:
  - Success: Pass public token to `BankConnectionService.handleSuccess()`
  - Exit: Call `BankConnectionService.handleExit()`
  - Handled in: `PlaidLinkView.swift` lines 20-37

## Data Flow Summary

**Bank Connection:**
1. App requests link token from Firebase Cloud Function (`/createlinktoken` endpoint)
2. Function calls Plaid `linkTokenCreate` with user ID
3. App presents Plaid Link UI with received token
4. User authorizes bank account in Plaid Link
5. Plaid returns public token to app
6. App exchanges public token via Firebase Cloud Function (`/exchangepublictoken` endpoint)
7. Function exchanges to access token via Plaid API
8. Access token stored in Firestore under user document (never sent to client)

**Donation:**
1. User selects charity and amount in app
2. App generates Every.org URL with amount, charity slug, and callbacks
3. App opens Safari with donation URL
4. User completes donation on Every.org
5. Every.org redirects to `tithe://donation-complete`
6. App handles deep link, marks donation as complete
7. Donation result cached in UserDefaults

**Health Data:**
1. App requests HealthKit permission on launch
2. Reads active energy burned (calories) via HKQuantityType
3. Fetches workouts from HKWorkoutType
4. Compares against tithe goals (set by user)
5. All processing local; no sync to backend

---

*Integration audit: 2026-03-22*
