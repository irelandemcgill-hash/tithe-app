# Phase 12: Plaid ACH + Settings + Notifications + Session History - Context

**Gathered:** 2026-04-09
**Status:** Ready for planning

<domain>
## Phase Boundary

Real ACH transfer Cloud Function for savings consequences with NACHA POA, complete Settings screen, full notification implementation across all event types, and paginated session history view. Phase 11 (Algorithm Audit + Onboarding) is deferred — audit check-in triggers are out of scope.

</domain>

<decisions>
## Implementation Decisions

### ACH transfer flow
- **Immediate transfer** on early exit confirmation — Cloud Function fires instantly, user sees spinner → success/failure
- **Destination: user's own savings account** — checking → savings transfer via Plaid. "Your Future" framing = forced saving, not a penalty
- **Inline POA acknowledgment** — during account linking (not per-transfer). User sees authorization text ("I authorize Tithe to transfer up to $X per session from [account]") and taps Accept. POA stored in Firestore with user UID, session ID, amount, timestamp, authorization text
- **Sandbox only for v2.0 launch** — transfers are simulated via Plaid sandbox. Ledger shows entries but no real money moves. Go live in a point release after Plaid production approval
- Transfer recorded in Firestore with status tracking (pending → completed → failed)
- Ledger view (already exists) should show ACH transfer status alongside consequence records

### Session History screen
- **Date-grouped list** — sections: Today, Yesterday, This Week, Earlier. Consistent with existing LedgerView pattern
- **Compact summary rows** — each row: duration ("25 min"), outcome badge (✓ Completed / ↻ Redirected), redirect method + amount if applicable. Tap to expand for app list + timestamps
- **Summary banner at top** — total sessions, total hours, completion rate, current streak. Reinforces progress narrative
- **Navigation: Settings row** — "Session History" row in Session section (alongside Presets). Keeps Dashboard clean
- Pagination via SwiftData FetchDescriptor with limit/offset

### Notification completeness
- **New types to add:**
  - Schedule reminders ("Your 9am focus session starts in 5 minutes")
  - Calendar session alerts ("Focus session starting for 'Team Standup' in 5 minutes")
  - Weekly summary (end-of-week push with session count, hours, completion rate)
  - Claude audits existing types and fills any remaining gaps
- **Tone: identity-framed** across all notifications — speaks to who they're becoming, consistent with subscription notification copy. "You showed up 8 times this week. That's discipline."
- **Category toggles in Settings** — replace master notification toggle with per-category toggles: Reminders, Streaks, Summaries, Subscription. User can disable categories they don't want
- Audit check-in triggers (AUDIT-03) are deferred with Phase 11

### Settings polish
- **No accent color picker** — Court Green is the brand. No customization that dilutes the heritage luxury aesthetic
- **No in-app appearance toggle** — follow iOS system appearance. Cream/Ink palette adapts to both modes automatically
- **Add Session History row** in Session section alongside existing Presets
- **Replace master notification toggle** with category toggles (Reminders, Streaks, Summaries, Subscription)
- Otherwise keep current 8-section structure — no major reorganization needed
- Schedule CRUD already complete from Phase 10

### Claude's Discretion
- Exact Cloud Function implementation details (Plaid SDK calls, error handling, retry logic)
- Session History empty state design
- Notification category toggle UI layout
- Weekly summary notification scheduling (which day/time)
- POA authorization text wording (within NACHA compliance)
- Transfer status polling/update mechanism
- How tap-to-expand works in Session History rows (animation, detail layout)

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- **SavingsConsequenceService** (Services/SavingsConsequenceService.swift): @MainActor ObservableObject with TransferState enum (idle/initiating/completed/failed) and mock/live Mode toggle. Wire to real Cloud Function
- **PlaidConfiguration** (Services/PlaidConfiguration.swift): Endpoints pointing to Firebase Cloud Functions. Already has createLinkToken/exchangePublicToken endpoints
- **LinkedAccountStore** (Services/LinkedAccountStore.swift): Keychain persistence with migration from UserDefaults. Has access token storage
- **KeychainService** (Services/KeychainService.swift): Secure storage with kSecAttrAccessibleWhenUnlockedThisDeviceOnly
- **ConsequenceStore** (Services/ConsequenceStore.swift): Append-only JSON persistence in App Group UserDefaults. ConsequenceRecord has outcome enum (pending/completed/owed/expired)
- **SessionStore** (Services/SessionStore.swift): Full [FocusSession] history with computed stats (totalSessions, totalFocusMinutes, streak())
- **LedgerView**: Existing consequence history view with date-grouped layout — pattern to follow for Session History
- **NotificationService** (Services/NotificationService.swift): 5 event types + 8 subscription notifications. CopyBank.SubscriptionCopy for copy centralization
- **Cloud Functions** (backend/functions/index.js): Node.js Firebase Functions with Plaid SDK. createLinkToken + exchangePublicToken implemented. ACH transfer stub present

### Established Patterns
- **Service injection**: @StateObject in TitheApp.init(), injected via .environmentObject()
- **App Group for extensions**: Extensions read booleans from UserDefaults suite
- **CopyBank**: Centralized copy — new notification copy should use CopyBank pattern
- **LedgerView date grouping**: Existing pattern for date-sectioned lists — reuse for Session History

### Integration Points
- **backend/functions/index.js**: Add transferCreate Cloud Function using Plaid transfer/create endpoint
- **SavingsConsequenceService**: Wire initiateTransfer() to call transferCreate Cloud Function instead of mock
- **ConsequenceConfirmationView**: Add POA acknowledgment UI during account linking flow
- **SettingsView.swift**: Add Session History NavigationLink, replace notification master toggle with category toggles
- **NotificationService.swift**: Add schedule reminders, calendar alerts, weekly summary notification types
- **SessionStore or SwiftData**: Session History pagination source

</code_context>

<specifics>
## Specific Ideas

- ACH transfers in sandbox for v2.0 launch — same approach as v1.0 App Store review notes. Go live post-launch in a point release
- POA inline during linking (not per-transfer) keeps the automatic consequence feel intact — "you agreed once, now it just happens"
- Session History summary banner reinforces the same progress narrative as Dashboard but in a historical context
- Compact rows with tap-to-expand follows the understated brand aesthetic — information is there when you want it, not overwhelming
- Identity-framed notifications across ALL types — consistent voice. Never transactional, always aspirational

</specifics>

<deferred>
## Deferred Ideas

- Audit check-in notification triggers — deferred with Phase 11 to post-launch
- Live Plaid production transfers — ship sandbox for v2.0, go live in point release
- Transfer receipt/confirmation email — future enhancement

</deferred>

---

*Phase: 12-plaid-ach-settings-notifications-session-history*
*Context gathered: 2026-04-09*
