# Technology Stack

**Analysis Date:** 2026-03-22

## Languages

**Primary:**
- Swift - iOS app and extensions, native SwiftUI development
- JavaScript - Firebase Cloud Functions backend

**Secondary:**
- XML/Plist - Configuration files (Info.plist, entitlements)

## Runtime

**Environment:**
- iOS 17+ (implied by FamilyControls, ManagedSettings frameworks)
- Node.js 20 - Backend functions

**Package Manager:**
- SPM (Swift Package Manager) - For LinkKit dependency
- npm - Node.js dependencies

## Frameworks

**Core UI:**
- SwiftUI - All screens and views (`Tithe/Screens/`, `Tithe/Views/`)
- UIViewController - Legacy presentation for Plaid Link integration

**Health & Wellness:**
- HealthKit - Reading active energy burned and workout data
  - Implementation: `Tithe/Services/HealthKitService.swift`
  - Permissions defined in `Tithe/Info.plist`

**Device Management (Screen Time):**
- FamilyControls - Parental control capabilities
- ManagedSettings - Configuration of managed settings
- ManagedSettingsUI - UI for managed settings
- DeviceActivity - Monitoring device activity
- Extensions: `ShieldConfigExtension/`, `DeviceActivityMonitorExtension/`

**Notifications:**
- UserNotifications - Local push notifications
  - Implementation: `Tithe/Services/NotificationService.swift`

**Banking Integration:**
- LinkKit - Plaid Link UI for bank account connection
  - Version: Latest (imported as SPM dependency)
  - Implementation: `Tithe/Views/PlaidLinkView.swift`

**Backend:**
- Firebase Functions v5.0.0 - Serverless HTTP endpoints
  - Runtime: Node.js 20
  - Regions: us-central1
  - Configuration: `backend/firebase.json`
- Firebase Admin SDK v12.0.0 - Firestore database access
- Plaid SDK v26.0.0 - Bank API client
- dotenv v16.4.0 - Environment configuration

## Key Dependencies

**Critical:**
- LinkKit - Plaid's SDK for iOS bank linking; no version pinning observed
- firebase-functions v5.0.0 - Critical for Plaid token operations
- firebase-admin v12.0.0 - Firestore access for storing Plaid tokens
- plaid v26.0.0 - Node.js SDK for Plaid API calls

**Infrastructure:**
- URLSession - Native networking for Firebase endpoints
- Firestore - Cloud database for persisting Plaid access tokens and user data

## Configuration

**Environment:**
- Debug/Release builds control service modes
  - DEBUG: Mock services (simulated Plaid, simulated HealthKit)
  - RELEASE: Live API calls to Firebase Cloud Functions
- `.env.example` template in `backend/functions/.env.example`

**Build:**
- Xcode project: `Tithe.xcodeproj`
- Embedded app extensions: ShieldConfigExtension, DeviceActivityMonitorExtension
- App groups enabled for data sharing between main app and extensions
  - Group identifier: `group.com.takeyourtithe.tithe`

**Firebase:**
- Project ID: `tithe-app-192e5`
- Configuration file: `backend/.firebaserc`
- Cloud Functions endpoints:
  - Create link token: `https://createlinktoken-yxm26wpi7a-uc.a.run.app` (`PlaidConfiguration.linkTokenURL`)
  - Exchange public token: `https://exchangepublictoken-yxm26wpi7a-uc.a.run.app` (`PlaidConfiguration.tokenExchangeURL`)

## Platform Requirements

**Development:**
- macOS with Xcode 15+
- iOS 17+ simulator or device
- Node.js 20 (for backend local development with Firebase emulator)
- Firebase CLI for deploying Cloud Functions

**Production:**
- iOS deployment target: iOS 17+
- Firebase hosting: Cloud Functions deployed to Google Cloud Platform (us-central1)
- Apple App Store distribution

**Entitlements:**
- HealthKit access (`com.apple.developer.healthkit`)
- Family Controls (`com.apple.developer.family-controls`)
- App Groups for inter-process communication (`group.com.takeyourtithe.tithe`)

## Local Development

**Run commands:**
```bash
# iOS app
xcode Tithe.xcodeproj

# Backend functions
cd backend/functions
npm install
npm run serve        # Local emulator
npm run deploy       # Deploy to Firebase
npm run logs         # View function logs
```

**Deep link support:**
- Custom URL scheme: `tithe://`
- Registered routes in `Tithe/TitheApp.swift`:
  - `tithe://donation-complete` - Every.org donation success
  - `tithe://donation-exit` - Every.org user exit
  - `tithe://plaid-oauth` - Plaid OAuth redirect (not yet implemented)

---

*Stack analysis: 2026-03-22*
