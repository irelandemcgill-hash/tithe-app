# Phase 4: Focus Enforcement - Context

**Gathered:** 2026-03-24
**Status:** Ready for planning

<domain>
## Phase Boundary

DeviceActivityMonitorExtension applies/removes app shields at session boundaries. ShieldConfigurationExtension renders branded shield. ShieldActionExtension handles shield button taps. Main app handles consequence confirmation. Permission revocation detection with strike system.

</domain>

<decisions>
## Implementation Decisions

### Shield Appearance
- Full-bleed luxury lifestyle photography (architectural details, leather textures, club interiors, coffee on marble)
- 10-15 bundled curated photos shipped in app bundle, rotated randomly per session
- Static consequence text overlay: "If you leave: $25 to savings" (no timer, no countdown)
- Tithe logo wordmark on shield
- Two Apple-standard shield buttons: "Stay Focused" (primary) and "Take My Tithe" (secondary)

### Early Exit Flow (Two-Gate Approach)
- **Gate 1 (Shield):** User taps "Take My Tithe" on shield → ShieldActionExtension writes `earlyExitRequested = true` to App Group → removes shields
- **Gate 2 (Main App):** Tithe app detects flag on foreground → shows 7-second hold + decision screen
- Decision screen offers: "Pay My Tithe" (triggers consequence, ends session) or "Stay Focused" (re-applies shields, continues session)
- If user confirms payment → consequence fires immediately → confirmation screen → return to Dashboard
- The Tithe app's ActiveSessionView shows session progress but NO exit button — exit only through the shield

### Permission Revocation — Strike System
- 3-strike system for Screen Time permission revocation during active sessions
- Strike 1-3: Warning + re-authorization prompt. "You've used X of 3 chances."
- After 3 strikes: Consequence triggers automatically + "membership revoked" messaging
- "Membership revoked" = account locked/restricted until re-authorization + consequence completion
- Strike count persisted in App Group UserDefaults

### Re-Authorization
- Blocking full-screen modal on app launch when permission is revoked
- "Focus requires Screen Time access." Cannot use the app until re-authorized
- Single button: "Enable Access" → triggers AuthorizationCenter.shared.requestAuthorization

### App Selection
- Apple's native FamilyActivityPicker for app selection
- App selection saved as part of presets (duration + blocked apps = one-tap restore)
- FamilyActivitySelection serialized to App Group for extension access

### Claude's Discretion
- Shield photo selection/rotation logic
- Exact animation timing for 7-second hold progress ring
- Strike counter reset policy (per-session, per-day, or lifetime)
- Extension memory optimization within 5MB Jetsam limit
- DeviceActivitySchedule configuration (one-shot vs repeating)

</decisions>

<specifics>
## Specific Ideas

- Shield photos should have a dark overlay/gradient at the bottom for text legibility
- Consequence text uses Royale Couture Sans for body, consequence amount in Romelu Vomelu for emphasis
- "Take My Tithe" button on shield should feel deliberate — not accidental-tap-friendly
- The two-gate approach (shield tap → app confirmation) adds natural friction without feeling broken
- Research confirmed: extensions cannot open the main app — the App Group flag handoff is the only viable pattern

</specifics>

<deferred>
## Deferred Ideas

- Dynamic photos from Unsplash API (network dependency too risky for extensions)
- User-uploaded shield photos from camera roll
- Custom shield animations (Apple restricts shield UI to basic configuration)
- Social accountability features (sharing focus streaks)

</deferred>

---

*Phase: 04-focus-enforcement*
*Context gathered: 2026-03-24 via discuss-phase inline*
