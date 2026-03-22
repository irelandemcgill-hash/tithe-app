# Technology Stack

**Project:** Tithe iOS App — Milestone: Session Persistence, Focus Enforcement, Financial Flows
**Researched:** 2026-03-22
**Scope:** Additive research for existing SwiftUI/MVVM app. Does not re-research SwiftUI, Firebase, Plaid, HealthKit, or Every.org — those are settled.

---

## Recommended Stack

### Session Data Persistence

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| UserDefaults (App Group) | Native (iOS 17+) | Session preferences (blocked apps, focus duration, streak, session count, focus hours) | Already used for onboarding state. Sufficient for the data volume Tithe requires — streak integers, session counts, duration totals. No migration headaches. No new dependencies. |

**Verdict: Stay on UserDefaults. Do not adopt SwiftData or CoreData for this milestone.**

Rationale: Tithe's session data is structurally simple — scalar values (streak count, total sessions, total focus hours, last session date) and a serialized `FamilyActivitySelection` blob for blocked apps. SwiftData carries documented production instability in the iOS 17/18 range that is directly relevant here: silent migration breaks on minor OS updates, race conditions when extensions and main app open the same store simultaneously, and crashes in Release builds that don't appear in Debug. The DeviceActivityMonitor extension already touches shared state; adding a SwiftData ModelContainer across the main app and two extensions (ShieldConfigExtension, DeviceActivityMonitorExtension) in the same App Group creates the exact race condition Apple hasn't resolved. CoreData is mature but adds 200+ lines of boilerplate for no meaningful gain over UserDefaults at this data volume.

The existing `UserDefaults(suiteName: "group.com.takeyourtithe.tithe")` shared container is the right call. It already works for onboarding state. Extend it for session stats.

**Confidence: HIGH** — Based on documented SwiftData bugs in Apple Developer Forums and multiple developer post-mortems (2024-2025), plus the specific extension race condition risk confirmed in official Apple forums.

---

### Focus Enforcement (Screen Time API)

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| FamilyControls | Native (iOS 17+) | Authorization to apply Screen Time restrictions | Required entrypoint for all Screen Time API access. Already in the project — entitlement submitted, awaiting Apple approval. |
| ManagedSettings | Native (iOS 17+) | Applying the app shield (blocking selected apps) | The only Apple-supported mechanism to block apps on a non-MDM device. Use `ManagedSettingsStore` with `.shield.applications`. |
| DeviceActivity | Native (iOS 17+) | Scheduling a monitoring window for the focus session duration | Triggers `intervalDidStart` and `intervalDidEnd` on the DeviceActivityMonitorExtension to start/stop blocking. |
| ManagedSettingsUI (ShieldConfigurationDataSource) | Native (iOS 17+) | Custom shield appearance matching Tithe brand | Required for the premium shield UI. Already stubbed as `ShieldConfigExtension` target. |

**Architecture for the blocking loop:**

```
User taps "Start Session"
  → Main app writes FamilyActivitySelection + duration to App Group UserDefaults
  → Main app calls DeviceActivityCenter.startMonitoring(schedule, events)
  → DeviceActivityMonitorExtension.intervalDidStart fires
      → Reads selection from App Group UserDefaults
      → Calls ManagedSettingsStore().shield.applications = selectedTokens
  → Apps are blocked, ShieldConfigExtension renders brand shield UI
  → On session end (timer) OR early exit:
      → Main app calls DeviceActivityCenter.stopMonitoring
      → DeviceActivityMonitorExtension.intervalDidEnd fires
          → Calls ManagedSettingsStore().shield.applications = nil (unblock)
          → On early exit: writes "broke_session = true" flag to App Group UserDefaults
      → Main app reads flag, triggers consequence flow (Plaid/Every.org/HealthKit)
```

**Critical constraint on extension-to-app communication:**

The DeviceActivityMonitor extension cannot reliably read `UserDefaults` in iOS 17 — reading `@AppStorage` / `UserDefaults(suiteName:)` inside the extension causes crashes ("Couldn't read values in CFPrefsPlistSource"). Writing appears stable. The correct pattern: extension writes minimal flags (booleans, timestamps) to the App Group container; main app reads on foreground. Do not attempt bidirectional UserDefaults communication from inside the extension.

Use Darwin Notification Center as a trigger for the main app to check the flag, not to carry data.

**Confidence: MEDIUM** — FamilyControls/ManagedSettings API shape is HIGH confidence (Apple docs + multiple implementation guides). The extension communication constraints are HIGH confidence (confirmed by Apple DTS). The specific early-exit consequence trigger pattern is MEDIUM — untested in Tithe's exact setup.

---

### Shield UI

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| ManagedSettingsUI (ShieldConfiguration) | Native (iOS 17+) | Branded shield overlay when blocked app is opened | Only official mechanism. Supports custom title, subtitle, body, and background color. Cannot render full SwiftUI views — limited to `ShieldConfiguration` properties. |

**What you can configure:** `title` (AttributedString), `subtitle` (AttributedString), `primaryButtonLabel`, `primaryButtonBackgroundColor`, `backgroundColor`, `icon` (UIImage).

**What you cannot do:** Full custom SwiftUI layout, second navigation button, web links. The shield is a system overlay with Apple-controlled layout.

**Known token mismatch bug:** `ShieldConfigurationDataSource` intermittently receives tokens that don't match the tokens stored from `FamilyActivityPicker`. This is a documented iOS bug, not a Tithe implementation error. Mitigation: do not attempt to look up app name/metadata from the token in the shield extension. Render a generic branded shield with Tithe copy regardless of which app is being blocked. This avoids the mismatch failure mode entirely.

**Confidence: HIGH** — Limitations are documented in Apple's own developer forums and confirmed by multiple Screen Time API developers.

---

### Secure Financial Token Storage

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| iOS Keychain (native Security framework) | Native (iOS 17+) | Storing Plaid access tokens | Hardware-backed AES-256-GCM encryption. Survives app reinstalls by default (configure `.thisDeviceOnly` to prevent). Cannot be extracted from backups. The only appropriate storage for financial credentials. |
| KeychainAccess (kishikawakatsumi) | 4.2.2 | Swift wrapper over Security framework C API | More actively maintained than KeychainSwift (evgenyneu/keychain-swift). Supports SPM. Simple API. No known nil-return reliability issues. Works on iOS 13+. |

**What to store in Keychain:**
- Plaid `access_token` (currently stored where? — verify it is NOT in UserDefaults or Firestore client-side)
- Any future OAuth tokens

**What NOT to store in Keychain:** Session stats, preferences, blocked app selections — Keychain is for secrets, not app state.

**Accessibility level:** Use `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` for Plaid tokens. This requires the device to be unlocked (appropriate for a financial app), does not sync to iCloud, and cannot be migrated to another device. This is the correct level for financial credentials.

**Alternative if no SPM wrapper desired:** Write a 50-line `KeychainService.swift` directly against the Security framework. For the two Keychain operations Tithe needs (store/retrieve Plaid access token), a third-party wrapper is optional — not required.

**Confidence: HIGH** — Keychain API is stable, well-documented, and the correct mechanism is unambiguous. KeychainAccess wrapper is verified active on GitHub with recent commits.

---

## Alternatives Considered

| Category | Recommended | Alternative | Why Not |
|----------|-------------|-------------|---------|
| Session persistence | UserDefaults (App Group) | SwiftData | SwiftData has documented race conditions when multiple extensions share a ModelContainer. iOS minor update breaking changes reported in 2025. Overkill for scalar session stats. |
| Session persistence | UserDefaults (App Group) | CoreData | Mature but 200+ lines of boilerplate for integer/date storage. No meaningful gain. |
| Session persistence | UserDefaults (App Group) | GRDB v7.10.0 | GRDB is excellent for relational data. Tithe's session data is not relational. GRDB requires Swift 6.1+ / Xcode 16.3+ per v7 requirements — a toolchain upgrade risk mid-milestone. Revisit if data model grows substantially. |
| Keychain wrapper | KeychainAccess | KeychainSwift (evgenyneu) | KeychainSwift v24 has a documented intermittent nil-return bug. KeychainAccess is more actively maintained and has no known reliability issues. |
| Keychain wrapper | KeychainAccess | SwiftKeychainWrapper | Explicitly deprecated by maintainer. Do not use. |
| App blocking | ManagedSettings | None / third-party | ManagedSettings is the only Apple-supported non-MDM blocking mechanism. No alternative exists on iOS. |

---

## Installation

```bash
# KeychainAccess via SPM
# In Xcode: File > Add Package Dependencies
# URL: https://github.com/kishikawakatsumi/KeychainAccess
# Version: 4.2.2 or latest

# No other new dependencies needed for this milestone.
# FamilyControls, ManagedSettings, DeviceActivity are system frameworks — no SPM packages.
```

---

## Known Risks

| Risk | Severity | Mitigation |
|------|----------|------------|
| Family Controls entitlement not yet approved | Blocking | Entitlement submitted ~March 5. Continue building extension stubs. Cannot ship blocking without approval. |
| ShieldConfigurationDataSource token mismatch bug | High | Do not attempt token lookup in shield extension. Render generic branded shield always. |
| DeviceActivityMonitor extension crashing on UserDefaults reads (iOS 17) | High | Extension writes only. Main app reads only. Never read UserDefaults inside the extension. |
| TestFlight external build: shields apply but nothing is blocked | Medium | Confirmed Apple bug. Affects external TestFlight only. Internal distribution works correctly. Document this for QA. |
| iOS 26 Screen Time permission loss bug | Medium | Confirmed iOS 26 regression. Implement re-authorization prompt if `AuthorizationCenter.shared.authorizationStatus != .approved`. |
| Plaid access token currently stored in Firestore | High | Verify whether the Firebase backend stores the access token server-side (acceptable) or if it's ever written to the iOS client (not acceptable). Move to Keychain if client-side. |

---

## Sources

- [Apple Developer Documentation — FamilyControls](https://developer.apple.com/documentation/familycontrols)
- [Apple Developer Documentation — Screen Time Frameworks](https://developer.apple.com/documentation/screentimeapidocumentation)
- [Apple Developer Documentation — ShieldConfigurationDataSource](https://developer.apple.com/documentation/ManagedSettingsUI/ShieldConfigurationDataSource)
- [Apple Developer Forums — Family Controls](https://developer.apple.com/forums/tags/family-controls)
- [Apple Developer Forums — UserDefaults in DeviceActivityMonitor crashes (iOS 17)](https://developer.apple.com/forums/thread/728044)
- [State of the Screen Time API 2024 — riedel.wtf](https://riedel.wtf/state-of-the-screen-time-api-2024/) (HIGH confidence: independent developer audit)
- [Key Considerations Before Using SwiftData — fatbobman.com](https://fatbobman.com/en/posts/key-considerations-before-using-swiftdata/) (HIGH confidence: detailed technical analysis)
- [Returning to Core Data — Michael Tsai](https://mjtsai.com/blog/2024/10/16/returning-to-core-data/) (MEDIUM confidence: aggregated developer reports)
- [GRDB.swift GitHub — v7.10.0 release, iOS 13+ requirement](https://github.com/groue/GRDB.swift)
- [KeychainAccess GitHub — kishikawakatsumi](https://github.com/kishikawakatsumi/KeychainAccess)
- [Keychain Best Practices — iOS Development (Medium)](https://medium.com/@ios-interview/keychain-best-practices-for-storing-sensitive-data-ios-development-a27d2d3ed34b)
- [SwiftData Issues in macOS 14 and iOS 17 — Michael Tsai](https://mjtsai.com/blog/2024/06/04/swiftdata-issues-in-macos-14-and-ios-17/)
