# Milestones: Tithe

## v1.0 — Core Blocking Loop (COMPLETE)

**Completed:** 2026-04-01
**Phases:** 8 (1-7 + 3.1 inserted)
**Plans:** 22
**Duration:** 2026-03-22 to 2026-04-01

**What shipped:**
- App Group infrastructure + protected data guard
- Session data persistence (real dashboard stats, presets, preferences)
- Session management state machine (full lifecycle with wall-clock persistence)
- UI Design Audit (TitheDesignSystem unified tokens across all 13 screens)
- Focus enforcement (FamilyActivityPicker, ManagedSettingsStore, DeviceActivityMonitor, two-gate early exit)
- Shield UI branding (Court Green, rotating quotes, fitness variant, defensive fallback)
- Consequence execution (savings via Plaid mock, charity via Every.org, fitness via HealthKit polling)
- Ledger view, Keychain migration, App Store review notes

**Key decisions:**
- UserDefaults (App Group) for cross-target session state (not SwiftData — extension race conditions)
- Two-gate early exit flow (shield button → Gate 2 hold-to-confirm in main app)
- 3-strike FocusAuthorizationService for permission revocation
- Protocol-based services for testability (SessionStoreProtocol, NotificationServiceProtocol, HealthKitServiceProtocol)
- Belt-and-suspenders shield application (main app + extension both apply)

**Last phase number:** 7 (plus 3.1 inserted)
