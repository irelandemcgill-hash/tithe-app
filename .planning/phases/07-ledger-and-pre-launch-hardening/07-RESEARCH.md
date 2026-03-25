# Phase 07: Ledger and Pre-Launch Hardening - Research

**Researched:** 2026-03-25
**Domain:** SwiftUI history UI, iOS Keychain Security API, App Store review notes for fintech
**Confidence:** HIGH

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| CONS-06 | User can view consequence history (ledger of all tithes triggered) | ConsequenceStore.loadAll() is ready; needs a SwiftUI view with date-grouped sections following SettingsView card pattern |
| INFRA-03 | Plaid access tokens stored in encrypted Keychain (kSecAttrAccessibleWhenUnlockedThisDeviceOnly) | Audit confirms access_token lives server-side in Firestore only; client stores publicToken in LinkedAccount via App Group UserDefaults; publicToken is low-sensitivity but should be migrated to Keychain for defense-in-depth |
| INFRA-04 | App Store review notes drafted explaining financial consequence mechanism prior to submission | AppStoreMetadata.md exists; needs a ReviewNotes section explaining sandbox-only transfers, Screen Time entitlement, and the "consequence not a loan" framing |

</phase_requirements>

---

## Summary

Phase 07 has three parallel workstreams that do not depend on each other: a ledger UI for CONS-06, a Keychain migration for INFRA-03, and review notes drafting for INFRA-04.

The Plaid access token audit is the most important finding. The Firebase Cloud Functions backend (`index.js`) exchanges public tokens server-side and stores `accessToken` in Firestore — it never sends the token to the client. The iOS client stores a `LinkedAccount` struct that contains `publicToken` (the one-time exchange token, not the access token). This is lower risk than feared, but the `publicToken` field still lives in App Group UserDefaults unencrypted. INFRA-03 requires migrating `LinkedAccount` persistence from App Group UserDefaults to Keychain with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`.

The ledger view is straightforward: `ConsequenceStore.loadAll()` returns `[ConsequenceRecord]` from App Group UserDefaults. The view groups records by calendar date using `Dictionary(grouping:)`, sorts newest-first, and renders each record in a card row using existing SettingsView patterns (surface card, `TitheColors`, `TitheTypography`, `TitheSpacing`). The view is accessed via a `NavigationLink` added to the existing "YOUR TITHE" section in SettingsView.

Review notes for INFRA-04 must clarify: (1) financial transfers are Plaid sandbox only for v1 — no real money moves, (2) Screen Time / Family Controls entitlement is used only for app blocking and is not a parental control product, (3) the consequence is user-consented and not a penalty imposed by the app. These clarifications address the three most likely review flags for this category of app.

**Primary recommendation:** Build LedgerView as a NavigationLink destination off SettingsView, migrate LinkedAccount to Keychain with a one-time migration guard, and add a ReviewNotes.md document alongside AppStoreMetadata.md.

---

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Security.framework | System (iOS 16+) | Keychain read/write/delete via `SecItemAdd`, `SecItemCopyMatching`, `SecItemDelete` | Apple's own API — no dependency, no wrapper needed for a single token |
| SwiftUI | System | LedgerView, LedgerRowView components | Already the entire UI stack for this project |
| Foundation | System | `Calendar.current.startOfDay(for:)`, `Dictionary(grouping:)` for date bucketing | Standard library |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| (none additional) | — | — | This phase adds no new SPM dependencies |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Raw Security.framework | KeychainAccess (kishikawakatsumi) | KeychainAccess is convenient for many keys; for one item (LinkedAccount) the raw API is ~30 lines and avoids an SPM dependency. Use raw API. |
| Dictionary(grouping:) | Manual loop | Dictionary(grouping:) is idiomatic Swift, tested, readable |

**Installation:** No new packages required.

---

## Architecture Patterns

### Recommended Project Structure (additions only)
```
Tithe/
├── Services/
│   ├── KeychainService.swift        # NEW — wraps Security.framework for LinkedAccount
│   └── LinkedAccountStore.swift     # MODIFY — delegate to KeychainService
├── Screens/
│   └── LedgerView.swift             # NEW — consequence history screen
└── AppStoreMetadata.md              # EXISTS
ReviewNotes.md                       # NEW — App Store review notes doc (Tithe/ root)
```

### Pattern 1: Keychain Read/Write for LinkedAccount

**What:** A thin `KeychainService` struct exposes `save(_:)`, `load() -> LinkedAccount?`, and `clear()`. All three use `kSecClassGenericPassword` with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`. `LinkedAccountStore` is updated to call `KeychainService` instead of `AppGroup.defaults`.

**When to use:** Any time a credential, token, or private financial identifier must survive app updates but must not sync via iCloud or be included in device backups.

**Migration:** `LinkedAccountStore.load()` must check Keychain first, then fall back to App Group UserDefaults (for existing users), migrate the value on first read, and delete the App Group entry. This is the same belt-and-suspenders migration pattern already used for legacy key migration in this project.

**Example:**
```swift
// Source: Apple Security framework documentation
// https://developer.apple.com/documentation/security/keychain_services

import Security
import Foundation

struct KeychainService {

    private static let service = "com.takeyourtithe.tithe"
    private static let account = "linkedAccount"

    static func save(_ account: LinkedAccount) {
        guard let data = try? JSONEncoder().encode(account) else { return }
        let query: [String: Any] = [
            kSecClass as String           : kSecClassGenericPassword,
            kSecAttrService as String     : service,
            kSecAttrAccount as String     : self.account,
            kSecValueData as String       : data,
            kSecAttrAccessible as String  : kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        SecItemDelete(query as CFDictionary)   // delete before add (upsert pattern)
        SecItemAdd(query as CFDictionary, nil)
    }

    static func load() -> LinkedAccount? {
        let query: [String: Any] = [
            kSecClass as String       : kSecClassGenericPassword,
            kSecAttrService as String : service,
            kSecAttrAccount as String : account,
            kSecReturnData as String  : kCFBooleanTrue!,
            kSecMatchLimit as String  : kSecMatchLimitOne
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return try? JSONDecoder().decode(LinkedAccount.self, from: data)
    }

    static func clear() {
        let query: [String: Any] = [
            kSecClass as String       : kSecClassGenericPassword,
            kSecAttrService as String : service,
            kSecAttrAccount as String : account
        ]
        SecItemDelete(query as CFDictionary)
    }
}
```

### Pattern 2: Date-Grouped Ledger View

**What:** `LedgerView` loads all `ConsequenceRecord` objects from `ConsequenceStore`, groups them by calendar day using `Dictionary(grouping:)`, sorts groups newest-first, and renders each group as a `Section` inside a `List`.

**When to use:** Any time a history list needs temporal grouping (standard iOS pattern for transaction history, call logs, health data).

**Example:**
```swift
// Standard Swift + SwiftUI pattern — no external source needed
// Matches existing SettingsView card pattern

private var groupedRecords: [(String, [ConsequenceRecord])] {
    let all = store.loadAll().sorted { $0.triggeredAt > $1.triggeredAt }
    let grouped = Dictionary(grouping: all) { record -> String in
        Calendar.current.startOfDay(for: record.triggeredAt)
            .formatted(.dateTime.weekday(.wide).month(.wide).day())
    }
    return grouped.sorted { $0.key > $1.key }
}

// In body:
List {
    ForEach(groupedRecords, id: \.0) { dateLabel, records in
        Section(header: sectionHeader(dateLabel)) {
            ForEach(records) { record in
                LedgerRowView(record: record)
            }
        }
    }
}
.listStyle(.insetGrouped)
```

**Rendering per-record:** Each `LedgerRowView` shows:
- Icon or label for method (Future / Cause / Wellbeing) — use TitheColors.secondaryText badge
- Amount or goal (e.g., "$5.00" or "8,000 steps")
- Outcome badge (completed / owed / pending / expired) — color-coded
- Time of day (short time format)

### Pattern 3: NavigationLink Entry Point in SettingsView

**What:** Add a `NavigationLink(destination: LedgerView())` row inside the existing "YOUR TITHE" `settingsGroup`. No new navigation stack is needed — SettingsView is already inside a `NavigationStack` (see DashboardView / HomeView).

**When to use:** Consistent with the existing Presets navigation pattern in `sessionSection`.

**Anti-Patterns to Avoid**
- **Using a separate tab or modal for the ledger:** SettingsView is the right home — the ledger is account history, not a primary action surface.
- **Storing the Plaid access token on the client:** Confirmed it is not currently stored client-side. Do not add any code that fetches or caches the Firestore `accessToken` on device.
- **Using `kSecAttrAccessibleAlways`:** This makes Keychain items readable when the device is locked — never use for financial data.
- **Using `kSecAttrAccessibleAfterFirstUnlock`:** Intended for background processes; the Tithe app does not need to read the linked account while locked.
- **Skipping the migration guard:** Existing users have `LinkedAccount` in App Group UserDefaults. Without migration, their bank connection will appear disconnected after update.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Keychain CRUD | Custom encryption layer | Security.framework `SecItem*` APIs | Backed by Secure Enclave; hardware-level encryption; only ~30 lines |
| Date bucketing | Manual date comparison loop | `Dictionary(grouping:)` + `Calendar.current.startOfDay` | Swift standard library; zero edge cases around DST, locale, timezone |
| Grouped list | Custom ScrollView with manual sections | `List` + `Section` with `.insetGrouped` | Native iOS scrolling, accessibility, and section headers for free |

**Key insight:** The Security.framework Keychain APIs look verbose but are the correct and complete solution. A wrapper library adds a dependency without adding correctness.

---

## Common Pitfalls

### Pitfall 1: Keychain Item Already Exists Error (errSecDuplicateItem)
**What goes wrong:** `SecItemAdd` returns `-25299` (errSecDuplicateItem) on second save, silently failing.
**Why it happens:** Keychain items are not overwritten by `SecItemAdd` — each call adds a new item unless one already exists.
**How to avoid:** Always call `SecItemDelete` immediately before `SecItemAdd`. This is the upsert pattern shown in the code example above.
**Warning signs:** `linkedAccount` reads `nil` after a second bank connection.

### Pitfall 2: Keychain Not Accessible During App Group / Extension Context
**What goes wrong:** The Keychain item set by the main app is inaccessible from extensions.
**Why it happens:** `kSecAttrAccessGroup` must be explicitly set for cross-target Keychain sharing, otherwise each target gets a different Keychain namespace.
**How to avoid:** The linked account is only read by the main app target (not by ShieldConfigExtension or DeviceActivityMonitorExtension). Do not set `kSecAttrAccessGroup` — single-target Keychain is correct here and simpler.
**Warning signs:** `KeychainService.load()` returns nil in extension contexts.

### Pitfall 3: App Group UserDefaults Migration Regression
**What goes wrong:** Existing users who have a linked account stored in App Group UserDefaults lose their bank connection after the update.
**Why it happens:** `LinkedAccountStore.load()` now checks Keychain first, but existing users have no Keychain entry yet.
**How to avoid:** In `LinkedAccountStore.load()`, fall back to `AppGroup.defaults.data(forKey: AppGroup.Keys.linkedAccount)` if Keychain returns nil, then immediately write to Keychain and clear the App Group entry.
**Warning signs:** QA on device with previously linked account shows "not connected" after build update.

### Pitfall 4: Empty Ledger State Not Handled
**What goes wrong:** First-run users (zero consequences ever triggered) see a blank `List` with no explanation.
**Why it happens:** `ConsequenceStore.loadAll()` returns `[]`, and `ForEach` over empty array renders nothing.
**How to avoid:** Add an empty state view inside `LedgerView`: "Your tithes will appear here." Use `TitheTypography.headlineSmall` + `TitheColors.secondaryText` centered.
**Warning signs:** LedgerView renders a blank white card background.

### Pitfall 5: App Store Review Rejection for Undisclosed Financial Mechanism
**What goes wrong:** Review team flags the app under guideline 3.2.1 (financial services) or 5.1 (privacy) without understanding the consequence model.
**Why it happens:** The description uses "transfer" language without clarifying this is user-initiated and sandbox-only in v1.
**How to avoid:** Review notes must explicitly state: sandbox-only transfers (no real money in v1), user-consented consequence at onboarding, not a loan/lending product, Screen Time API used only for personal focus blocking (not parental controls).
**Warning signs:** Review team asks for financial licensing documentation.

---

## Code Examples

Verified patterns from official sources and existing codebase:

### Keychain Upsert (save with overwrite)
```swift
// Source: Apple Security framework — kSecAttrAccessibleWhenUnlockedThisDeviceOnly
// https://developer.apple.com/documentation/security/ksecattraccessiblewhenunlockedthisdeviceonly
static func save(_ account: LinkedAccount) {
    guard let data = try? JSONEncoder().encode(account) else { return }
    let query: [String: Any] = [
        kSecClass as String           : kSecClassGenericPassword,
        kSecAttrService as String     : "com.takeyourtithe.tithe",
        kSecAttrAccount as String     : "linkedAccount",
        kSecValueData as String       : data,
        kSecAttrAccessible as String  : kSecAttrAccessibleWhenUnlockedThisDeviceOnly
    ]
    SecItemDelete(query as CFDictionary)
    SecItemAdd(query as CFDictionary, nil)
}
```

### Keychain Load with Migration Fallback
```swift
// Migrates existing App Group UserDefaults value to Keychain on first load
func load() -> LinkedAccount? {
    // 1. Try Keychain (new path)
    if let account = KeychainService.load() { return account }

    // 2. Fall back to App Group (legacy path — migrates on first read)
    if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.linkedAccount),
       let account = try? JSONDecoder().decode(LinkedAccount.self, from: data) {
        KeychainService.save(account)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.linkedAccount)
        return account
    }

    return nil
}
```

### Date-Grouped ConsequenceRecord Array
```swift
// Groups [ConsequenceRecord] newest-first by calendar day
// Source: Standard Swift Dictionary(grouping:) pattern
private var groupedRecords: [(String, [ConsequenceRecord])] {
    let all = store.loadAll().sorted { $0.triggeredAt > $1.triggeredAt }
    let grouped = Dictionary(grouping: all) { record in
        Calendar.current.startOfDay(for: record.triggeredAt)
    }
    return grouped
        .sorted { $0.key > $1.key }
        .map { (key, records) in
            (key.formatted(.dateTime.weekday(.wide).month(.wide).day()), records)
        }
}
```

### LedgerView Entry Point in SettingsView
```swift
// Add to titheSection inside the existing VStack(spacing: 0):
sectionDivider

NavigationLink(destination: LedgerView()) {
    settingsNavRow(label: "Tithe History")
}
```

### Consequence Method Display String
```swift
// ConsequenceRecord.method is TitheMethod — use rawValue with capitalization
extension TitheMethod {
    var ledgerLabel: String {
        switch self {
        case .future:    return "Savings"
        case .cause:     return "Charity"
        case .wellbeing: return "Fitness"
        }
    }
}
```

### Outcome Badge Color
```swift
// Color-code outcome for quick scanning
extension ConsequenceOutcome {
    var ledgerColor: Color {
        switch self {
        case .completed: return TitheColors.chartreuse
        case .owed:      return TitheColors.cognac
        case .expired:   return TitheColors.secondaryText
        case .pending:   return TitheColors.secondaryText
        }
    }
}
```

---

## Plaid Token Audit Findings

**Audit result:** The Plaid `access_token` is NEVER stored on the client device.

The flow confirmed by reading `index.js` and `BankConnectionService.swift`:

1. `BankConnectionService.handleSuccess(publicToken:...)` receives a Plaid `publicToken` (one-time exchange token, valid for a short window).
2. In live mode, `exchangePublicToken` is called server-side via the Firebase Cloud Function.
3. The server exchanges `publicToken` → `accessToken` and stores `accessToken` in Firestore under `users/{userId}/plaidItems/{itemId}`.
4. The server returns `{ success: true }` — the `accessToken` is never sent back to the client.
5. The client stores a `LinkedAccount` struct containing: `institutionName`, `accountName`, `accountMask`, `accountType`, and `publicToken`.

The `publicToken` in `LinkedAccount` is the one-time Plaid public token. Once exchanged server-side, it has no further use and cannot be used to initiate transfers. However, it is currently stored in App Group UserDefaults as JSON, which is accessible to all app targets and potentially visible in device backups.

INFRA-03 should migrate `LinkedAccount` persistence to Keychain. The migration does not need to be urgent from a security standpoint (publicToken is already spent after exchange), but it satisfies the requirement and represents correct defensive hygiene.

---

## App Store Review Notes Guidance

**Context:** The review team will likely flag Tithe for three reasons: (1) Screen Time / Family Controls entitlement, (2) Plaid bank connection, (3) transfer language in the description. Review notes must preemptively address all three.

### Key Points to Cover in Review Notes

**About the consequence mechanism:**
- Consequences are user-configured during onboarding — the user chooses their method (savings, charity, or fitness) and consents explicitly.
- This is not a loan, not a penalty, and not a product that charges the user without consent.
- The savings transfer (Plaid) is Plaid Sandbox only in v1 — no real ACH transfers occur. The backend initiates sandbox mock transfers only.

**About Screen Time / Family Controls:**
- Family Controls entitlement is used solely for the user's own device focus sessions.
- The user blocks their own apps for their own sessions. No child accounts, no parental monitoring, no MDM.
- The app is designed for adults who want self-imposed focus accountability.

**About Plaid:**
- Plaid is used to display the user's linked bank account name and mask. No account balances are read.
- In v1, the Plaid transfer product is sandbox only — the app requires the Plaid Auth product (for account linking UI), not the Transfer product in production.
- The backend Cloud Function that performs token exchange is hosted on Firebase and never returns the access token to the client.

**About Screen Time permission:**
- The app requests Family Controls authorization once, with a clear explanation to the user.
- The `FamilyActivitySelection` picker is only shown to the user to let them select apps to block for their own sessions.

---

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | XCTest (native) |
| Config file | Tithe.xcodeproj (scheme: TitheTests) |
| Quick run command | `xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,name=iPhone 16" -only-testing:TitheTests/KeychainServiceTests 2>&1 | tail -20` |
| Full suite command | `xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,name=iPhone 16" 2>&1 | tail -40` |

### Phase Requirements to Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| CONS-06 | LedgerView shows all ConsequenceRecords grouped by date | unit (view model logic) | `xcodebuild test ... -only-testing:TitheTests/LedgerViewTests` | Wave 0 |
| INFRA-03 | KeychainService save/load/clear cycle | unit | `xcodebuild test ... -only-testing:TitheTests/KeychainServiceTests` | Wave 0 |
| INFRA-03 | LinkedAccountStore migrates from App Group to Keychain on first load | unit | `xcodebuild test ... -only-testing:TitheTests/LinkedAccountStoreTests` | Wave 0 |
| INFRA-04 | Review notes document exists and contains required sections | manual | n/a — document review | N/A |

### Sampling Rate
- **Per task commit:** `xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,name=iPhone 16" -only-testing:TitheTests/KeychainServiceTests -only-testing:TitheTests/LinkedAccountStoreTests 2>&1 | tail -20`
- **Per wave merge:** Full suite
- **Phase gate:** Full suite green before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] `TitheTests/KeychainServiceTests.swift` — covers INFRA-03 save/load/clear/overwrite
- [ ] `TitheTests/LinkedAccountStoreTests.swift` — covers INFRA-03 migration (App Group → Keychain) and clear on Keychain path
- [ ] `TitheTests/LedgerViewTests.swift` — covers CONS-06 grouping logic (groupedRecords computed property), empty state, and row formatting helpers

Note: `ConsequenceStoreTests.swift` already exists and covers `ConsequenceStore` — `LedgerView` tests only need to cover the grouping/formatting logic, not persistence.

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| UserDefaults for any credential | Keychain for anything sensitive | iOS 2+ / always | UserDefaults is plaintext; Keychain is hardware-encrypted |
| Manual date grouping | `Dictionary(grouping:)` + `Calendar` | Swift 4+ | Idiomatic, tested, locale-safe |
| App Store review without notes | Review notes mandatory for non-obvious features | Always required | Prevents rejection for undisclosed mechanics |

**No deprecated patterns in scope for this phase.**

---

## Open Questions

1. **Should `LinkedAccount.publicToken` be preserved at all after exchange?**
   - What we know: The publicToken is spent after the server-side exchange. It has no function after that point.
   - What's unclear: Whether any code path reads `linkedAccount.publicToken` after initial connection.
   - Recommendation: Audit usages of `linkedAccount.publicToken` in the codebase before migration. If unused post-exchange, consider storing an empty string or removing the field entirely rather than migrating a spent credential.

2. **Does LedgerView need to be accessible from DashboardView as well?**
   - What we know: CONS-06 says "user can view consequence history" without specifying entry point. SettingsView is natural. Dashboard already shows streak/session stats.
   - What's unclear: Whether the product wants one entry point or two.
   - Recommendation: Single entry point in SettingsView "YOUR TITHE" section is sufficient for v1. Adding a dashboard shortcut is a v2 consideration.

3. **What happens to LedgerView when ConsequenceRecord.outcome is `.pending` (fitness in-progress)?**
   - What we know: Fitness consequences remain `.pending` until goal is met or expires. The ledger could show a live pending entry.
   - What's unclear: Whether a pending record should display differently (e.g., "In progress") vs. a completed one.
   - Recommendation: Show `.pending` as "In progress" with `TitheColors.secondaryText` color. The fitness consequence service updates the record when it resolves — the ledger will reflect this on next load since `ConsequenceStore.loadAll()` reads fresh from UserDefaults each time.

---

## Sources

### Primary (HIGH confidence)
- Apple Security framework documentation — `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`, `SecItemAdd`, `SecItemCopyMatching`, `SecItemDelete`
- `/Users/irelandmcgill/Tithe/Tithe/Services/ConsequenceStore.swift` — confirmed API shape, UserDefaults key, JSON encoding
- `/Users/irelandmcgill/Tithe/Tithe/Models/ConsequenceRecord.swift` — confirmed field names: id, triggeredAt, method, amountOrGoal, goalType, outcome
- `/Users/irelandmcgill/Tithe/backend/functions/index.js` — confirmed access_token is server-side only, never sent to client
- `/Users/irelandmcgill/Tithe/Tithe/Services/BankConnectionService.swift` — confirmed publicToken stored in LinkedAccount, not accessToken
- `/Users/irelandmcgill/Tithe/Tithe/Screens/SettingsView.swift` — confirmed navigation pattern, settingsNavRow component, settingsGroup component
- `/Users/irelandmcgill/Tithe/Tithe/Design/TitheDesignSystem.swift` — confirmed TitheColors, TitheTypography, TitheSpacing tokens
- [Apple App Store Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) — guideline 3.2.1 (financial services), 5.1 (privacy), 2.1 (demo accounts / review notes)

### Secondary (MEDIUM confidence)
- [How to Use Keychain for Secure Storage in Swift](https://oneuptime.com/blog/post/2026-02-02-swift-keychain-secure-storage/view) — cross-verified against Apple documentation
- [SwiftUI List date-grouped sections pattern](https://www.hackingwithswift.com/forums/swiftui/list-with-dynamic-sections-by-date/7516) — cross-verified against Apple Developer Forums

### Tertiary (LOW confidence)
- [Fintech App Store navigation guidance](https://natlawreview.com/article/long-and-winding-road-navigating-fintech-and-crypto-app-approvals-apple-store) — general advice, not Apple-official

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — no new dependencies, all APIs are native iOS
- Architecture: HIGH — LedgerView follows existing patterns exactly; Keychain pattern is well-documented
- Plaid token audit: HIGH — confirmed by direct code reading of both client and server
- Pitfalls: HIGH — three pitfalls (errSecDuplicateItem, migration regression, empty state) are known-common iOS patterns
- Review notes: MEDIUM — App Store review is non-deterministic; guidance is based on official guidelines, not prior Tithe submission history

**Research date:** 2026-03-25
**Valid until:** 2026-04-25 (stable Apple APIs and Plaid sandbox)
