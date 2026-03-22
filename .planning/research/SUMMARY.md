# Project Research Summary

**Project:** Tithe iOS App — Session Persistence, Focus Enforcement, Financial Flows
**Domain:** iOS focus/productivity app with financial consequences (Family Controls + Plaid + HealthKit)
**Researched:** 2026-03-22
**Confidence:** MEDIUM-HIGH

## Executive Summary

Tithe is a native SwiftUI/MVVM app that uses Apple's Screen Time API (FamilyControls, ManagedSettings, DeviceActivity) to enforce focus sessions with genuine financial or physical consequences on early exit. The architectural challenge is not building a focus timer — it's coordinating three separate OS extension processes (main app, ShieldConfigurationExtension, DeviceActivityMonitorExtension) through a shared App Group container while keeping consequence logic (Plaid transfers, Every.org donations, HealthKit checks) entirely in the main app. Research confirms the existing technology choices are sound; the milestone work is wiring those components into a functional end-to-end loop.

The recommended approach is to build from the infrastructure outward: App Group container and typed key constants first, then CoreData session history, then the main app's session management service, then the extension targets, and finally the consequence execution flows. This ordering respects hard data dependencies — the extensions cannot function without App Group, and consequence flows cannot fire without a session state machine to define what constitutes an early exit. The architecture document provides an explicit six-phase build order that the roadmap should follow closely.

The key risks are not product risks but API risks. Apple's Screen Time API has documented production instability: ApplicationTokens invalidate silently after iOS updates, DeviceActivityMonitor callbacks have delivery delays, UserDefaults reads crash inside extensions on iOS 17, and the entire Family Controls authorization can be revoked by users in Settings with a Face ID prompt. These are not theoretical concerns — they are confirmed in production apps (ScreenZen, Opal, one sec, Jomo). Each has a known mitigation, and those mitigations must be built in from the start, not added as hotfixes. The biggest strategic risk is the Family Controls entitlement (submitted ~March 5) which is still awaiting Apple approval and blocks shipping the core feature.

## Key Findings

### Recommended Stack

The app's existing stack (SwiftUI, MVVM with ObservableObject, Firebase, Plaid, HealthKit, Every.org) is settled and not revisited here. The additive stack for this milestone is minimal: UserDefaults in a shared App Group container for cross-target session state, CoreData for durable session history and transaction records, native iOS Keychain (via KeychainAccess 4.2.2 or a custom 50-line wrapper) for Plaid access tokens, and the three Screen Time frameworks already in the project.

SwiftData was explicitly evaluated and rejected for this milestone. It has documented production race conditions when multiple extension targets share a ModelContainer in the same App Group — the exact configuration Tithe requires. UserDefaults (App Group) handles Tithe's session data (scalar values and one encoded selection blob) without the migration risk or extension complexity.

**Core technologies:**
- UserDefaults (App Group): cross-target session state and blocking configuration — already in use for onboarding; extend, don't replace
- CoreData: session history, TitheTransaction records, DonationRecord records — queryable, durable, scales; not SwiftData due to extension race conditions
- FamilyControls / ManagedSettings / DeviceActivity: system frameworks, no SPM packages; the only Apple-supported blocking mechanism on non-MDM devices
- iOS Keychain (KeychainAccess 4.2.2): Plaid access token storage — hardware-backed AES-256-GCM; verify that Plaid tokens are not currently stored client-side in Firestore
- ManagedSettingsUI (ShieldConfigurationDataSource): branded shield overlay — limited to ShieldConfiguration properties, no full SwiftUI layout

### Expected Features

Research surveyed Forest, Opal, One Sec, ScreenZen, Freedom, Focus Lock, FocusBubble, FocuTime, BUSY, and Lock In. The project scope in PROJECT.md is validated as correct for this milestone.

**Must have (table stakes):**
- Real app blocking via Family Controls — the core promise; absence is fatal to the product
- Session timer with visual indicator — countdown ring exists, needs live session data wired in
- Saved session preferences (blocked apps, duration) — absence breaks every repeat use
- Session history (streaks, totals) — currently mock data; users need real persistence for retention
- Consequence enforcement on early exit — the product's entire thesis; must fire reliably
- Shield UI with Tithe brand styling — users see Tithe identity during blocked state, not generic system screen

**Should have (competitive):**
- Session presets (named configurations) — low complexity, meaningful daily-use friction reduction; Forest and FocusBubble do this well
- Tithe history ledger (consequence log) — unique to Tithe; "You've donated $47 to clean water" compounds emotional investment
- Live Activity / Dynamic Island — session progress on Lock Screen; signals app quality; all serious competitors have it

**Defer (v2+):**
- Apple Watch target — high effort, not blocking, clear v2 feature
- Ambient focus sounds — nice but not core to the consequence model
- Scheduled / recurring sessions — significant UX and data modelling; wait for post-launch feedback
- Website blocking — out of scope for the app-blocking approach
- Social / leaderboard / gamification features — contradict Tithe's private-club brand ethos

### Architecture Approach

The app is a three-target system coordinated through a shared App Group container. The main app owns all UI, session orchestration, and consequence execution. The DeviceActivityMonitorExtension applies and removes shields at session boundaries and writes minimal state flags back to App Group. The ShieldConfigurationExtension renders Tithe brand identity on the system shield overlay. Data flow is strictly one-directional from extension perspective: main app writes configuration into App Group before starting monitoring; extension reads configuration and writes only small lifecycle flags; main app reads those flags on foreground and handles all heavy processing. No financial logic runs in extension context.

**Major components:**
1. Main App (Tithe) — session UI, SessionService orchestrator, DeviceActivityCenter start/stop, consequence execution flows, CoreData writes
2. DeviceActivityMonitorExtension — reads blocked app tokens from App Group, applies ManagedSettingsStore shields at intervalDidStart, clears shields at intervalDidEnd, writes session state flag
3. ShieldConfigurationExtension — reads quote pool and brand config from App Group, renders ShieldConfiguration with Tithe styling (Cormorant Garamond, Court Green palette)
4. App Group Container (UserDefaults + FileManager) — shared state bus; typed via AppGroupContainer enum and AppGroupKey constants
5. CoreData Stack — SessionRecord, TitheTransaction, DonationRecord entities; persistent container in App Group container URL for potential future extension access

### Critical Pitfalls

1. **ApplicationToken invalidation (silent blocking failure)** — iOS periodically regenerates ApplicationToken values after OS updates or reboots. Stored tokens become stale; shields show wrong UI or fail silently. Prevention: never assert token identity in ShieldConfigurationExtension. Always return a valid branded ShieldConfiguration for unknown tokens. Implement a re-authorize flow that prompts the user to re-open FamilyActivityPicker when mismatch is detected.

2. **Family Controls authorization is user-revocable** — any user can disable Tithe's Screen Time permission in Settings with Face ID, dropping all shields immediately and bypassing the consequence. Prevention: observe AuthorizationCenter.shared.authorizationStatus via Combine; treat authorization revocation during an active session as an early exit and trigger the consequence. Set clear user expectations in onboarding: "Disabling Tithe during a session activates your tithe immediately."

3. **DeviceActivityMonitor extension cannot reliably read UserDefaults (iOS 17)** — reading @AppStorage or UserDefaults(suiteName:) inside the extension crashes with a CFPrefsPlistSource error. Writes are stable; reads are not. Prevention: design data flow so extension only reads App Group values written by the main app before the session starts. Extension never reads values it wrote itself. Never use @AppStorage inside extension targets.

4. **UserDefaults prewarming data loss** — iOS prelaunches apps after reboot before first unlock, returning default values (zeros, nils) from encrypted UserDefaults. If the app writes these defaults back as authoritative data, user streaks and session counts are permanently destroyed. Prevention: guard all UserDefaults reads at launch with UIApplication.shared.isProtectedDataAvailable. Defer reads until UIApplicationProtectedDataDidBecomeAvailable fires.

5. **OnboardingState god object cascade failures** — OnboardingState currently manages screen navigation and tithe configuration. Adding session data, streak counts, and Family Controls auth state to this object creates unbounded blast radius. Prevention: extract a dedicated SessionStore ObservableObject before writing any new session persistence in this milestone.

## Implications for Roadmap

Architecture research provides a clear six-phase build order with explicit dependency rationale. The roadmap should follow this structure.

### Phase 1: App Group Infrastructure

**Rationale:** Every subsequent phase depends on cross-target shared state. This is a zero-risk infrastructure phase with no API instability — just entitlements and Swift enums. Building it first allows extension targets to be tested in isolation.
**Delivers:** AppGroupContainer enum, AppGroupKey typed constants, FocusSessionState enum with rawValue serialization, verified App Group reads from main app and extension
**Addresses:** Prerequisite for all blocking and persistence work
**Avoids:** Anti-pattern of writing FamilyActivitySelection to UserDefaults.standard (which extensions cannot read)

### Phase 2: Session Data Persistence

**Rationale:** Dashboard stats currently show mock data. Replacing mocks with real CoreData queries can be done entirely in the main app, unblocked by Family Controls entitlement approval. This phase also forces the architectural refactor (SessionStore extraction from OnboardingState) before new data is written to the god object.
**Delivers:** CoreData stack with SessionRecord entity, real streak calculation, dashboard unblocked from mock stats, DonationRecord migration, isProtectedDataAvailable guard on launch
**Addresses:** Session history, streaks/totals (table stakes), tithe history ledger (differentiator)
**Avoids:** Pitfall 4 (prewarming data loss), Pitfall 8 (god object cascade failures)
**Uses:** CoreData in App Group container URL; UserDefaults.standard for scalar streak values

### Phase 3: Session Management Service

**Rationale:** With App Group infrastructure and CoreData in place, the SessionService orchestrator can be built and tested without requiring the extensions to be functional. The main app can write session configuration, start monitoring, and handle scenePhase transitions.
**Delivers:** SessionService @MainActor ObservableObject, DeviceActivityCenter start/stop with write-before-start pattern, FocusSessionState machine transitions, DashboardView countdown timer wired to live session data
**Addresses:** Session timer with visual indicator (table stakes), quick session start (table stakes)
**Avoids:** Pitfall 7 (schedule precision); use in-app timer as UI, not DeviceActivitySchedule delivery timing

### Phase 4: Focus Enforcement (DeviceActivityMonitorExtension)

**Rationale:** Highest-risk phase due to Screen Time API instability. Isolated to Phase 4 so it doesn't destabilize Phase 2/3 work. Requires physical device for all meaningful testing — Simulator cannot run extensions.
**Delivers:** intervalDidStart applies ManagedSettingsStore shields, intervalDidEnd clears shields and writes session state flag, extension verified within 5 MB memory budget, named ManagedSettingsStore pattern implemented
**Addresses:** Real app blocking (table stakes — core product feature)
**Avoids:** Pitfall 1 (token invalidation — defensive unknown-token fallback), Pitfall 3 (extension data sandboxing — write-only in extension), Pitfall 9 (@AppStorage crash — use raw UserDefaults(suiteName:) in extension), Pitfall 6 (foreground app not shielded — force home screen on session start)

### Phase 5: Shield UI Branding (ShieldConfigurationExtension)

**Rationale:** Lower risk than the monitor extension. Mostly cosmetic but important for brand coherence. Depends on App Group structure from Phase 1. Can be developed in parallel with Phase 4 by a separate workstream if available.
**Delivers:** Cormorant Garamond typography, Court Green palette on shield, rotating on-brand quote pool, valid branded ShieldConfiguration returned for all token values including unknown tokens
**Addresses:** Shield UI with Tithe brand styling (table stakes)
**Avoids:** Pitfall 1 (always return valid ShieldConfiguration regardless of token identity)

### Phase 6: Consequence Execution Flows

**Rationale:** Highest-stakes user-facing flow. Built last because it requires a functioning session state machine (Phase 3) and the early-exit trigger point to be established. Financial consequence logic runs entirely in the main app — no extension dependency.
**Delivers:** Consequence idempotency guard, Plaid TransactionStateMachine wired to BankConnectionService, Every.org DonationStateMachine wired to DonationService, HealthKit WellbeingStateMachine, early-exit confirmation modal in DashboardView, full loop test (start → break early → consequence executes → CoreData record)
**Addresses:** Consequence enforcement on early exit (table stakes), tithe history ledger (differentiator)
**Avoids:** Pitfall 2 (authorization revocation — observe auth status, trigger consequence on revoke), Pitfall 6 (consequence idempotency guard prevents double-triggers)

### Phase Ordering Rationale

- App Group infrastructure must precede all extension work — this is a hard dependency.
- CoreData persistence is deliberately separated from and precedes extension work — it can be built, tested, and merged while awaiting Family Controls entitlement approval, maintaining development momentum.
- SessionService precedes extension implementation because the service defines the data contracts that extensions read.
- Shield branding (Phase 5) could technically run in parallel with Phase 4 since both depend only on Phase 1. Treat Phase 5 as concurrent if team capacity allows.
- Consequence flows are last because they depend on knowing what constitutes an "early exit" (established in Phase 3) and on having a reliable blocking mechanism to break (Phase 4).

### Research Flags

Phases likely needing deeper research during planning:
- **Phase 4 (Focus Enforcement):** DeviceActivityMonitor API has documented instability and three open questions from architecture research: (1) whether DeviceActivityCenter.stopMonitoring() reliably fires intervalDidEnd in the extension; (2) correct behavior when device is restarted mid-session; (3) FamilyActivitySelection JSON serialization reliability vs. NSKeyedArchiver round-trips. Run a spike on physical device before committing to the session start/stop implementation.
- **Phase 6 (Consequence Flows):** Plaid token storage location needs verification before this phase. If the Plaid access token is currently stored client-side in Firestore, it must be migrated to Keychain before consequence flows are wired. This is flagged as a HIGH severity known risk in STACK.md.

Phases with standard patterns (skip research-phase):
- **Phase 1 (App Group Infrastructure):** Well-documented Apple pattern. AppGroupContainer enum is canonical and stable across iOS versions.
- **Phase 2 (Session Data Persistence):** CoreData with App Group container URL is a mature, documented pattern. Streak calculation logic is straightforward.
- **Phase 3 (Session Management Service):** ObservableObject + @MainActor is standard SwiftUI architecture. No novel API surface.
- **Phase 5 (Shield UI Branding):** ShieldConfiguration API is well-documented. Constraints (no full SwiftUI layout) are known.

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | Additive choices (UserDefaults, CoreData, Keychain) are settled iOS patterns. SwiftData rejection is backed by documented production bugs. KeychainAccess wrapper verified active on GitHub. |
| Features | HIGH | Competitor survey covers the major category players. Table stakes validated against App Store reviews and multiple 2025 roundups. Anti-features rationale is grounded in Tithe's documented brand constraints. |
| Architecture | MEDIUM-HIGH | Official Apple docs for all core patterns. Three-target system design is confirmed by WWDC22 content and practitioner post-mortems. Extension data sandboxing limitations confirmed by Apple DTS. Three open questions remain for Phase 4. |
| Pitfalls | HIGH | Critical pitfalls 1-4 are all confirmed by Apple Developer Forum threads and/or Apple DTS responses. Pitfall 5 (App Store review risk) is MEDIUM — based on guideline interpretation, not confirmed rejections. |

**Overall confidence:** MEDIUM-HIGH

### Gaps to Address

- **FamilyActivitySelection serialization:** Architecture research notes uncertainty about whether JSON encoding or NSKeyedArchiver is the correct serialization path. Needs a spike on physical device in Phase 4 planning.
- **stopMonitoring + intervalDidEnd timing:** Whether stopping monitoring programmatically (early exit path) reliably fires the extension callback needs physical device verification before the consequence trigger is finalized.
- **Plaid access token storage location:** Architecture research flags this as HIGH severity but it is currently unresolved. Verify in codebase (BankConnectionService, Firebase Cloud Functions) before Phase 6 begins. If tokens are stored client-side, migrate to Keychain as a prerequisite.
- **Family Controls entitlement coverage for extensions:** Entitlement was submitted ~March 5. Upon approval, immediately verify that ShieldConfigurationExtension and DeviceActivityMonitorExtension bundle IDs are also listed — do not wait for a TestFlight rejection to discover gaps.
- **iOS 26 Screen Time permission loss bug:** Confirmed regression. Implement AuthorizationCenter.shared.authorizationStatus re-authorization prompt. Needs attention before any external distribution.

## Sources

### Primary (HIGH confidence)
- Apple Developer Documentation — FamilyControls, ManagedSettings, DeviceActivity, ShieldConfigurationDataSource, startMonitoring, containerURL, ShieldAction
- Apple WWDC22 — What's New in Screen Time API
- Apple Developer Forums — UserDefaults in DeviceActivityMonitor crashes (thread/728044), Open parent app from ShieldAction extension (thread/719905), Screen time API revocation (thread/727291), @AppStorage crashes (thread/743175), Extension data sandboxing (thread/805859)
- Plaid Documentation — Transaction states, Link iOS SDK

### Secondary (MEDIUM confidence)
- Frederik Riedel: State of the Screen Time API 2024 (riedel.wtf) — practitioner post-mortem from "one sec" app developer; token invalidation, callback reliability
- Julius Brussee, Medium: Developer's Guide to Apple's Screen Time APIs (April 2025) — implementation guide verified against Apple docs
- fatbobman.com: Key Considerations Before Using SwiftData — SwiftData production instability analysis
- Michael Tsai: Returning to Core Data (2024) — aggregated developer reports on SwiftData regression
- Christian Selig: Beware UserDefaults (2024) — prewarming data loss documentation
- SwiftLee: Core Data and App Extensions — App Group CoreData pattern

### Tertiary (LOW confidence)
- App Store review rejection threads — financial services guideline interpretation; outcome varies by reviewer and is not deterministic

---
*Research completed: 2026-03-22*
*Ready for roadmap: yes*
