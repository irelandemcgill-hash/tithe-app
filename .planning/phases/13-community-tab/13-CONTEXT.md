# Phase 13: Community Tab - Context

**Gathered:** 2026-04-09
**Status:** Ready for planning

<domain>
## Phase Boundary

Real-time community features: aggregate focus stats from Firestore distributed counters, friends layer with live session status (isInSession written only by Cloud Functions), invite links via Universal Links (tithe.app/invite/[token]), and App Store review account setup. Introduces a bottom tab bar to the app.

</domain>

<decisions>
## Implementation Decisions

### Community tab navigation
- **Bottom tab bar with 2 tabs** — Dashboard (home icon) and Community (people icon). Settings stays as a NavigationLink within Dashboard. Refactor TitheApp root to use TabView
- **Minimal brand-styled tab bar** — icons only, no text labels. Court Green tint on active tab. Thin, understated bar matching heritage luxury aesthetic
- **Subtle dot indicator on Community tab** — small Court Green dot when 1+ friends are currently in session. Disappears when no friends are active
- **Session tab bar behavior** — Claude's discretion (active sessions already use fullScreenCover which covers the tab bar)

### Aggregate stats presentation
- **Four key metrics** — total hours focused (all users), total redirected amount (all consequences), active streaks count, live member count (users with session in last 7 days)
- **Breathing glow effect** — slow-pulsing Court Green glow behind the live member count that breathes in/out. Indicates real-time activity. Stops pulsing if no one is active
- **Animated counter transitions** — when Firestore listener fires, stats animate from old value to new (slot-machine style). Updates only while Community tab is visible
- **Update frequency** — Claude's discretion (balance cost vs responsiveness; 5-min rollup for aggregate totals, potentially more frequent for live member count)

### Friends layer experience
- **Name + status dot rows** — display name (Cormorant Garamond), small green dot if in session / gray if not. Sorted: active friends first, then alphabetical. Minimal, like a private members list
- **Connection method: invite link + username search** — generate tithe.app/invite links to share, plus ability to search by display name within the app
- **Always visible to friends** — if you accept a connection, your session status is always visible to that friend. The connection IS the opt-in. Want privacy? Don't connect. Accountability is the point
- **Empty state: brand-styled invite CTA** — "This is a members' table. Invite someone worth sitting with." Big button to generate and share an invite link. Exclusivity framing

### Invite link + onboarding flow
- **New user flow: App Store → onboarding → auto-connect** — link goes to App Store if app isn't installed. After install + onboarding + sign-in, the invite token is resolved and connection created automatically
- **Existing user flow: auto-accept + navigate to Community** — app opens directly to Community tab with a toast: "Connected with [Name]." Mutual and immediate — no pending state for existing users
- **AASA hosting: Firebase Hosting** — serve AASA file at tithe.app/.well-known/apple-app-site-association via Firebase Hosting config. Firebase already hosts Cloud Functions
- **Sharing: iOS share sheet** — tap "Invite" → generate unique link → iOS share sheet opens. User picks Messages, AirDrop, email, etc.

### Claude's Discretion
- Tab bar behavior during active sessions (fullScreenCover already covers it)
- Update frequency strategy for aggregate stats vs live member count
- Distributed counter shard count and rollup scheduling
- Username search UI and Firestore query strategy
- Invite token format and expiration policy
- Connection request notification copy
- Cloud Function implementation details (onSessionStart/onSessionEnd)
- Firestore security rules structure
- AASA file content and Firebase Hosting config
- App Store review account setup details
- Breathing glow animation implementation (SwiftUI animation modifiers)
- Toast design for "Connected with [Name]"

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- **AuthService** (Services/AuthService.swift): Firestore `users/{uid}` document already created on sign-in. Non-fatal write pattern established. Extend with community fields (isInSession, displayName for search)
- **TitheApp.swift**: Gate-based routing (onboarding → auth → paywall → dashboard). Refactor dashboard gate to TabView containing Dashboard + Community
- **UserProfile** (Models/SchemaV1.swift): SwiftData @Model with firebaseUID, displayName, email — provides local display name for community features
- **URL scheme handler**: TitheApp handles `tithe://` URLs via onOpenURL. Extend with Universal Links via onContinueUserActivity
- **Cloud Functions** (backend/functions/index.js): Firebase Admin SDK initialized, Firestore reads/writes established. Add onSessionStart/onSessionEnd/rollup functions
- **NotificationService**: Existing notification infrastructure for connection request notifications
- **SessionService**: Has sessionPhase state machine — Cloud Functions trigger on phase transitions
- **TitheDesignSystem**: Court Green, Cormorant Garamond, Inter — all tokens for community UI

### Established Patterns
- **Service injection**: @StateObject in TitheApp.init(), injected via .environmentObject()
- **Non-fatal Firestore writes**: AuthService pattern — Firestore errors logged but don't block user flow
- **App Group for extensions**: Session state written to App Group. Cloud Functions read from Firestore, not App Group
- **CopyBank**: Centralized copy — community copy should use CopyBank pattern

### Integration Points
- **TitheApp.swift**: Refactor gate 4 from NavigationStack to TabView(Dashboard, Community). Add CommunityService as @StateObject
- **SessionService.swift**: On session start/end, write to Firestore `users/{uid}/isInSession` (or trigger Cloud Function)
- **backend/functions/index.js**: Add onSessionStart, onSessionEnd, rollupStats Cloud Functions
- **Tithe.entitlements**: Add Associated Domains capability for tithe.app
- **firebase.json**: Add hosting config for AASA file
- **SettingsView.swift**: No changes needed — stays within Dashboard NavigationStack

</code_context>

<specifics>
## Specific Ideas

- "This is a members' table. Invite someone worth sitting with." — empty state copy reinforces the private club brand identity
- Breathing glow effect on live member count — the community feels alive, not static
- Tab bar is icons-only, no labels — understated, lets the content speak
- Auto-accept for existing users tapping invite links — no friction, the tap IS the acceptance
- Invite token persists through App Store install + onboarding — deferred deep linking pattern
- Friend rows feel like a private members list — display names in Cormorant Garamond, sorted by activity

</specifics>

<deferred>
## Deferred Ideas

- Username search / contacts import for friends (SOCL-02) — noted as future v3.0+ requirement, but basic username search included in Phase 13 scope per user decision
- Friends activity feed / session history visible to others (SOCL-03) — future phase
- Per-friend visibility toggles — rejected in favor of "connection IS the opt-in"

</deferred>

---

*Phase: 13-community-tab*
*Context gathered: 2026-04-09*
