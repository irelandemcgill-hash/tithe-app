# Dwolla Me-to-Me Integration Roadmap

> Created 2026-05-07. Updated 2026-05-07.
> Plaid (bank linking) + Dwolla (money movement) for "Your Future" savings/investments redirect.

## Confirmed Plan

**V1 (Launch):** User chooses "Savings" or "Investments" as their destination framing during onboarding, then links any account they want via Plaid Link (savings, cash management, brokerage cash account — all work the same). Dwolla me-to-me ACH handles the transfer. The choice is cosmetic — same API, same flow, different copy throughout the app.

**Post-Launch (Path 3):** Direct brokerage API integrations (Robinhood, Alpaca, etc.) for programmatic deposits. Separate integration, separate regulatory analysis. Builds on the V1 foundation.

## Key Decision: DestinationType Enum
User picks "Savings" or "Investments" on Screen 9B. Stored as `OnboardingState.destinationType`. Used only for UI copy throughout the app (consequence confirmation, early exit preview, settings). Does NOT change the transfer flow — Plaid Link + Dwolla me-to-me is identical regardless of choice.

## Architecture Overview

```
CURRENT STATE
─────────────
User links checking → Plaid Link → accessToken stored in Firestore
On early exit → Cloud Function "initiateTransfer" → Plaid ACH debit from checking
Money goes: User's Checking → Tithe's Plaid Ledger (stops here)

TARGET STATE
────────────
User links checking + savings → Both via Plaid Link → tokens in Firestore
On early exit → Cloud Function "initiateSavingsTransfer" → Dwolla me-to-me
Money goes: User's Checking → Dwolla → User's Savings (complete loop)
```

## What Changes vs. What Stays

### STAYS THE SAME (no changes)
- Plaid Link for bank account authentication (proven, already built)
- PlaidLinkView.swift (reused for second account)
- Screen6_Redirect.swift (method selection unchanged)
- EarlyExitDecisionView.swift (consequence preview unchanged)
- ConsequenceService.swift trigger routing (.future → triggerSavings)
- TitheMethod enum, OnboardingScreen enum
- All .cause and .wellbeing paths (charity + fitness untouched)
- Firebase Auth, Firestore structure (additive only)
- KeychainService encryption (reused for savings account)

### CHANGES (modifications to existing code)
- LinkedAccount.swift — add account role (checking vs savings)
- LinkedAccountStore.swift — support two accounts
- OnboardingState.swift — add linkedSavingsAccount property
- BankConnectionService.swift — support second account linking flow
- SavingsConsequenceService.swift — call Dwolla instead of Plaid Transfer
- ConsequenceService.swift — pass savings account context to triggerSavings
- Screen9_Amount.swift — add savings account linking step after amount selection
- ConsequenceConfirmationView.swift — update copy for complete savings loop
- SettingsView.swift — show both linked accounts
- TitheApp.swift — add DwollaTransferService to dependency graph
- backend/functions/index.js — add Dwolla Cloud Functions
- backend/functions/package.json — add dwolla-v2 dependency

### NEW FILES
- iOS: DwollaTransferService.swift (or rename SavingsConsequenceService)
- iOS: SavingsAccountLinkingView.swift (onboarding screen for savings)
- Backend: Dwolla webhook handler Cloud Function
- Backend: Dwolla customer/funding-source management Cloud Functions

---

## Phase 0: Legal + Vendor Setup (Week 1-3, parallel)

### 0A: Attorney Consult (~$500-1,500)
Questions to answer:
1. Does facilitating ACH transfers between a user's own accounts (checking → savings) via Dwolla require Tithe to hold a Money Transmitter License?
2. Does Dwolla's compliance infrastructure (they are a registered MSB) provide sufficient regulatory cover for Tithe as the platform?
3. What disclosures/agreements does the user need to accept? (NACHA authorization, terms)
4. Any state-specific restrictions for this model?

### 0B: Dwolla Account Setup
1. Apply at dwolla.com (business account)
2. Provide: LLC docs, EIN, business description, expected volume
3. Sandbox access typically immediate
4. Production approval: 2-4 weeks
5. Get API key + secret for sandbox

### 0C: Plaid Auth Product Verification  
Verify current Plaid setup returns account + routing numbers (needed to create Dwolla funding sources). Current createLinkToken requests `products: ["auth"]` — this should already return account/routing numbers via the Auth endpoint.

**Phase 0 is non-blocking for development** — build everything in Phase 1-4 against Dwolla sandbox while approvals process.

---

## Phase 1: Data Model + Storage (3-4 days)

### 1A: LinkedAccount.swift — Add account role

```swift
// CURRENT
struct LinkedAccount: Codable, Equatable {
    let institutionName: String
    let accountName: String
    let accountMask: String
    let accountType: String // "checking", "savings"
}

// NEW — add role to distinguish source vs destination
struct LinkedAccount: Codable, Equatable {
    let institutionName: String
    let accountName: String
    let accountMask: String
    let accountType: String
    let role: AccountRole  // NEW
    
    enum AccountRole: String, Codable {
        case source      // checking — where money is debited
        case destination // savings — where money is credited
    }
}
```

### 1B: LinkedAccountStore.swift — Support two accounts

```swift
// CURRENT: single account via KeychainService
// NEW: two keyed accounts

struct LinkedAccountStore {
    func save(_ account: LinkedAccount, role: LinkedAccount.AccountRole)
    func load(role: LinkedAccount.AccountRole) -> LinkedAccount?
    func loadSource() -> LinkedAccount?      // convenience
    func loadDestination() -> LinkedAccount?  // convenience
    func clear(role: LinkedAccount.AccountRole)
    func clearAll()
}
```

KeychainService needs two keys: `tithe.linkedAccount.source` and `tithe.linkedAccount.destination`

### 1C: OnboardingState.swift — Add destination account + destination type

```swift
// ADD: destination type (cosmetic — drives UI copy only)
enum DestinationType: String, Codable, CaseIterable {
    case savings     // "Build your safety net."
    case investments // "Grow your future."
}

@Published var destinationType: DestinationType = .savings {
    didSet { OnboardingStore().saveDestinationType(destinationType) }
}

// ADD: destination account (savings, cash management, brokerage cash — whatever they link)
@Published var linkedDestinationAccount: LinkedAccount? {
    didSet {
        let store = LinkedAccountStore()
        if let account = linkedDestinationAccount {
            store.save(account, role: .destination)
        } else {
            store.clear(role: .destination)
        }
    }
}
```

### 1D: Firestore Schema — Add Dwolla fields

```
users/{uid}/
  dwolla/
    customerId: "dwolla-customer-id"
    createdAt: timestamp
  plaidItems/{itemId}         ← existing (checking)
    accessToken: "..."
    accountId: "..."
    role: "source"            ← NEW field
  plaidItems/{itemId2}        ← NEW (savings)
    accessToken: "..."
    accountId: "..."
    role: "destination"       ← NEW field
  dwollaFundingSources/{id}   ← NEW collection
    dwollaFundingSourceId: "..."
    role: "source" | "destination"
    plaidItemId: "..."        ← links back to plaidItems doc
    createdAt: timestamp
```

---

## Phase 2: Onboarding Flow (4-5 days)

### 2A: New Onboarding Screen — Link Savings Account

Insert AFTER Screen9_Amount, BEFORE Screen12_Notifications.
Only shown when `selectedMethod == .future`.

**Screen flow update:**
```
CURRENT (savings path):
  Screen6 (redirect) → Screen7 (family controls) → Screen8 (app selection) 
  → Screen9 (amount) → Screen12 (notifications) → Screen13 (paywall) → Screen14

NEW (savings path):
  Screen6 (redirect) → Screen7 (family controls) → Screen8 (app selection)
  → Screen9 (amount) → Screen9B (link accounts) → Screen12 (notifications) → ...
```

### 2B: Screen9B_LinkAccounts.swift (NEW FILE)

Three-part screen:

**Part 1 — Destination type choice:**
"Where does your tithe go?"
  - Savings — "Build your safety net."
  - Investments — "Grow your future."
Stores `destinationType` on OnboardingState. Purely cosmetic — drives copy throughout the app.

**Part 2 — Link checking account:**
"Link your checking account" — Plaid Link (source of funds).
Uses existing PlaidLinkView. Same flow as today.

**Part 3 — Link destination account:**
"Link your [savings/investment] account" — Plaid Link (destination).
Copy adapts based on destinationType. User picks ANY account (savings, cash management, brokerage cash — all work). Second Plaid Link session.

If both accounts are at the same bank, Plaid Link may return both in one session. UI should handle this gracefully.

**Skip option**: "I'll do this later" — consequences recorded as .owed until accounts linked. Same pattern as current "no linked account" fallback in ConsequenceService.

### 2C: OnboardingState.swift — Update routing

```swift
// In nextScreen(after:)
case .amount:
    if selectedMethod == .future {
        return .linkAccounts  // NEW — savings path gets account linking
    }
    return .notifications

// In previousScreen(before:)  
case .linkAccounts:
    return .amount
case .notifications:
    if selectedMethod == .future {
        return .linkAccounts
    } else if selectedMethod == .wellbeing {
        return .fitnessConfig
    } else {
        return .amount
    }
```

### 2D: OnboardingScreen enum — Add .linkAccounts case

```swift
enum OnboardingScreen: Int, CaseIterable {
    // ... existing cases ...
    case amount
    case linkAccounts      // NEW — conditional: savings only
    case healthKitPriming
    // ...
}
```

Note: inserting a new case in the middle of a RawValue Int enum requires careful handling — either renumber or use explicit raw values.

### 2E: BankConnectionService.swift — Support dual linking

```swift
// ADD: track which account is being linked
enum LinkingPurpose {
    case source      // checking
    case destination // savings
}

@Published var linkingPurpose: LinkingPurpose = .source

// Modify handleSuccess to store with correct role
func handleSuccess(publicToken: String, institutionName: String, 
                   accountName: String, accountMask: String, accountType: String) {
    let role: LinkedAccount.AccountRole = 
        linkingPurpose == .source ? .source : .destination
    let account = LinkedAccount(
        institutionName: institutionName,
        accountName: accountName, 
        accountMask: accountMask,
        accountType: accountType,
        role: role
    )
    // Store and exchange token with role context
    // ...
}
```

---

## Phase 3: Backend — Dwolla Integration (5-7 days)

### 3A: Dependencies

```json
// backend/functions/package.json — add:
"dwolla-v2": "^4.0.0"
```

### 3B: Dwolla Client Setup

```javascript
// backend/functions/index.js — add alongside Plaid client
const { Client: DwollaClient } = require("dwolla-v2");

const dwollaClient = new DwollaClient({
  environment: process.env.DWOLLA_ENV === "production" ? "production" : "sandbox",
  key: process.env.DWOLLA_KEY,
  secret: process.env.DWOLLA_SECRET,
});
```

### 3C: New Cloud Functions

**createDwollaCustomer** — Called once per user after they link their first account
```javascript
exports.createDwollaCustomer = onCall(async (request) => {
  // 1. Verify Firebase Auth
  // 2. Check if Dwolla customer already exists in Firestore
  // 3. Create "receive-only" Dwolla customer (lightest KYC — name + email only)
  //    OR "unverified" customer if more control needed
  // 4. Store customerId in Firestore: users/{uid}/dwolla/customerId
  // 5. Return { customerId }
});
```

**addDwollaFundingSource** — Called for each linked bank account
```javascript
exports.addDwollaFundingSource = onCall(async (request) => {
  // 1. Verify Firebase Auth
  // 2. Load Plaid accessToken from Firestore
  // 3. Call Plaid's /processor/token/create to get a Plaid processor token for Dwolla
  // 4. Use processor token to create Dwolla funding source
  //    (Plaid-Dwolla integration — avoids manual account/routing entry)
  // 5. Store funding source ID in Firestore with role (source/destination)
  // 6. Return { fundingSourceId, role }
});
```

**initiateSavingsTransfer** — Replaces initiateTransfer for savings path
```javascript
exports.initiateSavingsTransfer = onCall(async (request) => {
  // 1. Verify Firebase Auth
  // 2. Load source + destination funding source IDs from Firestore
  // 3. Create Dwolla transfer: source → destination
  //    POST https://api.dwolla.com/transfers
  //    { _links: { source: {href: sourceFunding}, destination: {href: destFunding} },
  //      amount: { currency: "USD", value: "5.00" } }
  // 4. Store transfer record in Firestore (audit trail)
  // 5. Return { success, transferId }
});
```

**dwollaWebhook** — HTTP endpoint for Dwolla status callbacks
```javascript
exports.dwollaWebhook = onRequest(async (req, res) => {
  // 1. Verify Dwolla webhook signature
  // 2. Handle events: transfer_completed, transfer_failed, transfer_cancelled
  // 3. Update Firestore transfer record status
  // 4. (Future) Send push notification to user
});
```

### 3D: Plaid Processor Token

Key integration point: Plaid has a direct partnership with Dwolla. Instead of manually extracting account/routing numbers, you create a "processor token" that Dwolla can use directly:

```javascript
// In addDwollaFundingSource:
const processorToken = await plaidClient.processorTokenCreate({
  access_token: accessToken,
  account_id: accountId,
  processor: "dwolla",
});
// processorToken.data.processor_token → pass to Dwolla
```

This requires enabling the Dwolla processor in your Plaid dashboard (Settings → Integrations).

### 3E: Keep Existing initiateTransfer

Don't delete the current Plaid debit function. Keep it as fallback for:
- Users who haven't linked a savings account yet
- The .cause (charity) path if it ever needs ACH

---

## Phase 4: iOS Service Layer (3-4 days)

### 4A: SavingsConsequenceService.swift — Modify to use Dwolla

```swift
// CURRENT: calls "initiateTransfer" (Plaid debit)
// NEW: calls "initiateSavingsTransfer" (Dwolla me-to-me)

private func liveTransfer(...) async -> Bool {
    do {
        // Check if savings account is linked
        guard LinkedAccountStore().loadDestination() != nil else {
            // No savings account — fall back to recording as .owed
            transferState = .failed(error: "noSavingsAccount")
            return false
        }
        
        let callable = Functions.functions().httpsCallable("initiateSavingsTransfer")
        let result = try await callable.call([
            "amount": amount,
            "sessionId": sessionId,
            "authorizationText": authorizationText
        ])
        // ... handle response (same pattern as current)
    }
}
```

### 4B: ConsequenceService.swift — Minor update

```swift
// In triggerSavings(): 
// Currently checks linkedAccountStore.load() for ANY linked account
// Update to check for BOTH source AND destination accounts

guard linkedAccountStore.loadSource() != nil,
      linkedAccountStore.loadDestination() != nil else {
    // Missing one or both accounts — record as .owed
    // ...
}
```

### 4C: Backend Account Setup Flow

After user links accounts via Plaid Link in onboarding:
```swift
// In BankConnectionService or a new DwollaSetupService:
func setupDwollaForUser() async {
    // 1. Call createDwollaCustomer (if not already created)
    // 2. Call addDwollaFundingSource for source (checking)
    // 3. Call addDwollaFundingSource for destination (savings)
}
```

This runs once during onboarding, after both accounts are linked.

---

## Phase 5: UI Polish (2-3 days)

### 5A: ConsequenceConfirmationView.swift — Destination-aware copy

```swift
// Read destinationType from OnboardingState
let label = onboardingState.destinationType == .investments ? "investments" : "savings"

// CURRENT: "Your savings transfer is on its way."
// NEW (linked): "$5 is moving to your Fidelity Cash ···7891"
// NEW (no dest): "We've recorded this. Link your \(label) account to automate."
```

### 5B: EarlyExitDecisionView.swift — Destination-aware preview

```swift
// CURRENT: "$5 moves to your savings."
// NEW: adapts based on destinationType
case .future:
    let label = onboardingState.destinationType == .investments ? "investments" : "savings"
    return "\(amount) moves to your \(label)."
```

### 5C: SettingsView.swift — Show both accounts with destination type

```swift
// In titheSection:
if let source = onboardingState.linkedAccount {
    settingsRow(label: "Checking", value: source.displayName)
}
let destLabel = onboardingState.destinationType == .investments ? "Investment account" : "Savings account"
if let destination = onboardingState.linkedDestinationAccount {
    settingsRow(label: destLabel, value: destination.displayName)
}
```

### 5D: Transfer Status Tracking (nice-to-have)

LedgerView could show transfer status from Dwolla webhooks:
- "Processing" → "Completed" with timestamps
- Pull from Firestore transfers collection

---

## Post-Launch: Path 3 — Direct Brokerage Integrations

Once V1 is live and generating revenue/users, explore direct API integrations with brokerages:
- **Robinhood** — has a deposits API
- **Alpaca** — has a funding API for programmatic deposits
- **Plaid Investments** — could read brokerage balances/holdings for a richer UI

This would allow Tithe to deposit directly into a brokerage account without needing a cash management intermediary. Requires separate regulatory analysis, brokerage partnership approvals, and likely a more complex KYC flow. Estimated 2-3 months of work. Build only when user demand justifies the investment.

---

## Timeline Summary

| Phase | Work | Duration | Depends On |
|-------|------|----------|------------|
| 0A | Attorney consult | 1-2 weeks | Nothing (start immediately) |
| 0B | Dwolla account setup | 2-4 weeks | LLC docs |
| 0C | Plaid processor verification | 1 day | Nothing |
| 1 | Data models + storage | 3-4 days | Nothing (can start now) |
| 2 | Onboarding flow | 4-5 days | Phase 1 |
| 3 | Backend Dwolla integration | 5-7 days | Phase 1, Dwolla sandbox access |
| 4 | iOS service layer | 3-4 days | Phase 2, Phase 3 |
| 5 | UI polish | 2-3 days | Phase 4 |
| QA | End-to-end testing | 3-5 days | All phases |

**Total development time: ~3-4 weeks**
**Total calendar time: ~5-7 weeks** (attorney + Dwolla approval run parallel with dev)

## Cost Summary

| Item | One-time | Monthly | Per-transfer |
|------|----------|---------|-------------|
| Attorney consult | $500-1,500 | — | — |
| Dwolla account | $0 | TBD (was $0 on Start plan) | ~$0.25-0.50 |
| Plaid (existing) | $0 | Existing plan | Existing auth fee |
| **Total per early exit** | — | — | **~$0.25-0.50** |

## Risk Mitigation

1. **Attorney says MTL needed**: Pause Dwolla. Ship v1 with Plaid debit-only (current model). Revisit when revenue justifies licensing.
2. **Dwolla approval denied**: Fall back to Plaid Transfer credits (same architecture, swap backend).
3. **User doesn't link savings**: Consequence recorded as .owed. Prompt to link savings in Settings. No crash, no broken flow.
4. **Transfer fails**: Already handled — SavingsConsequenceService records .owed, user sees "Noted. We've recorded this."
5. **Dwolla goes down**: Fallback to Plaid debit-only. Record savings credit as .owed for retry.
