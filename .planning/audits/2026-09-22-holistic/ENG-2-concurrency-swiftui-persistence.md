# ENG-2 — Swift concurrency, SwiftUI architecture and state ownership, persistence, design-system implementation, code quality

> **Controller's check, 2026-09-22.** Agent report, saved unchanged. Re-opened in code: C-3 CONFIRMED (`OnboardingState.linkedAccount`'s `didSet`, `:245-254`, calls `LinkedAccountStore.clear()` whenever the value is nil; `handleProtectedDataAvailable` re-assigns it from `linkedAccountStore.load()` at `:517`, and `KeychainService.load` returns nil for any non-success status, `:75-80`; so one failed Keychain read at the unlock boundary erases the stored account. Not measured how often such a read fails). C-1 CONFIRMED that no `modelContext.save()` / `context.save()` appears in the three schedule writers (grep: 0); the kill-window consequence rests on SwiftData autosave timing, not measured. Others *asserted-by-others*. `OnboardingState` and `LinkedAccountStore` touch the linked account (money-adjacent): proposal.


Reviewer slice: REVIEW 2, 3, 5, 15, 16 and section F for those areas. Brief: `PROMPT-ENG.md` (same folder).
Repo: `/Users/irelandmcgill/Tithe-lane`, branch `redesign-2026-09`, `REDESIGN_ENABLED` on in Debug and Release
(`Tithe.xcodeproj/project.pbxproj:3258,3314`). Read-only pass: no build, no test run, no simulator. Every claim
is labelled **verified-in-code** (with `file:line`) or **Needs Verification**. Nothing below was measured on
hardware. Already-recorded findings are cited from
`.planning/audits/2026-09-21-launch-bar/performance-audit.md` (hereafter *perf-audit*) rather than re-derived.

Money-path files on the founder-gated list were read freely; any fix recommended inside one is marked
**PROPOSAL** and is not to be made autonomously.

---

## A. Executive assessment (this slice)

1. **Concurrency discipline is real but conventional, not compiled.** Every `ObservableObject` service is
   `@MainActor` or hops with `MainActor.run` (`HealthKitService.swift:225,257,308,380`), continuations resume
   exactly once and are guarded against double-entry (`LinkAccountsLiveBridge.swift:167-185`,
   `HealthKitService.swift:343-360`), stored `Task` handles are cancelled on re-entry
   (`SessionService.swift:1110-1114`, `ConsequenceService.swift:352`). But the project compiles in Swift 5
   language mode with no `SWIFT_STRICT_CONCURRENCY` setting (`project.pbxproj:3051..3542`, verified-in-code),
   so the two `MainActor.assumeIsolated` closures on a non-isolated `ScheduleService`
   (`TitheApp.swift:238,260`; `ScheduleService.swift:41`) and every Firebase/UIKit callback that writes a
   `@Published` are correct by inspection only. The next engineer who calls `unregister` from a `Task` gets a
   runtime trap, not a compile error.

2. **The composition root is a 1,488-line god object with four chained `fullScreenCover`s driven by get-only
   derived bindings.** `TitheApp.swift:586-1013` holds the boot gates, five presentation slots
   (`:824,886,898,942-963,966`), the SwiftData dual-write (`:1287-1330`), schedule adoption (`:1064-1135`,
   `:1211-1274`), the BG-refresh handler (`:358-414`) and the early-exit lookup (`:1423-1488`). The file's own
   comments record that a sixth chained cover "silently never presents" (`:930-941`) and that a cover whose
   binding is already true at a host's first render never presents (`DonationService.swift:60-70`,
   `SessionService.swift:217-219`). The DEBUG hooks work around that with 0.6 s / 2.5 s delays; production has
   no equivalent guard when a boot gate flips identity under a true binding (finding C-6, Needs Verification).

3. **Two persistence truths, deliberately, with the seams mostly documented — and three places where the
   mirror can silently diverge from the canonical store for good.** App Group JSON is canonical for sessions,
   consequences and fitness debt; SwiftData is a mirror for sessions and the only store for schedules and
   audits. (a) The SwiftData migration sentinels live in `UserDefaults.standard`
   (`SwiftDataMigrationService.swift:15-16`) and are never reset when `ModelContainerLoader` quarantines a
   store (`ModelContainerLoader.swift:148-162`), so after a recovery the mirror is permanently missing every
   pre-recovery session while the canonical blob still has them (C-2). (b) `SchemaV4.UserProfile` carries eight
   scalar fields written once by that migration and read by nothing (C-5). (c) Schedules are handed to
   `DeviceActivityCenter` and the App Group before the SwiftData row is ever saved (C-1).

4. **Every JSON store re-derives the same three patterns by hand, and the hardening is uneven.**
   `SessionStore`, `ConsequenceStore`, `IntentionStore`, `ScheduledOccurrenceStore` refuse to write over an
   undecodable blob (`SessionStore.swift:120-123`, `ConsequenceStore.swift:44-47`, `IntentionStore.swift:45-48`,
   `ScheduledOccurrenceStore.swift:50-54`); `GoalStore`, `PresetStore` and `FitnessDebtManager.closeDebt`'s
   history write do not (`GoalStore.swift:34-49`, `PresetStore.swift:8-17` with `HomeView.swift:2022-2024`,
   `FitnessExitDecisionView.swift:708-733`). The `ConsequenceStore` pattern — a stateless struct that decodes
   per call — is the better one and should be the template.

5. **`OnboardingState` write-through `didSet`s turn a restore into a Keychain delete.**
   `handleProtectedDataAvailable()` re-assigns `linkedAccount`/`linkedDestinationAccount` from a fresh Keychain
   read outside `init` (`OnboardingState.swift:517-518`), so the `didSet` fires (`:245-256`); a `nil` read —
   which `KeychainService.load` returns for *any* non-success `OSStatus` (`KeychainService.swift:75-80`) — calls
   `LinkedAccountStore.clear()` and deletes the member's linked account from every store (C-3).

6. **The design system has three token namespaces that each claim to be canonical, plus 824 per-screen
   `Metrics` literals of which ~60 % carry no prototype citation.** `AppDesignSystem.swift:3-8` says it
   "SUPERSEDES" `TitheDesignSystem.swift`; `CLAUDE.md` says `TitheColors`/`TitheTypography` are mandatory;
   usage says the latter won (1,137 + 873 references vs 234 + 124). The same brand hex `1E1515` is declared as
   `TitheColors.espressoDeep` (`TitheDesignSystem.swift:41`), `FocusHomePalette.espresso800`
   (`FocusHome.swift:21`) and six raw literals in `TitheTabsTheme.swift`. The redesign's back-glyph is drawn at
   three different geometries (C-8).

7. **Code quality: the redesign flag is a permanent fork, not a toggle.** 34 `#if REDESIGN_ENABLED` sites in 12
   files, `HomeView.swift` alone carrying 21 of them across 2,058 lines and 27 `@State`s, and an entire shipped
   onboarding/Home UI tree (Screens 1–14, `OnboardingContainerView`, the `#else` Home surface, `AppColor`'s 234
   users) still compiled into Release but unreachable under the flag. The debug capture tooling (135 `#if DEBUG`
   blocks, 48 `ProcessInfo.arguments` reads outside `Tithe/Debug/`) is correctly fenced — every seed type lives
   in a `#if DEBUG` file and every production read I traced sits inside a fence — but it is load-bearing for
   readability in `TitheApp`, `HomeView`, `HealthKitService`.

---

## B. Architecture map (this slice's view)

**Entry point.** `@main struct TitheApp: App` (`TitheApp.swift:9`). `init()` (`:79-415`) configures Firebase,
opens SwiftData through `ModelContainerLoader.load()` (`:107`), constructs and cross-wires 15 services, and
registers the `BGAppRefreshTask` handler. `body` (`:1016-1383`) is `WindowGroup { Group { gatedRootContent } }`
with ~20 modifiers: `.task` (StoreKit setup), `.onAppear` (reconcile, re-register, adopt, sweep, migrate),
`.onChange(scenePhase)` (the foreground pass), two `.onChange(sessionService.phase)` (strike reset + dual-write),
two alerts, the splash overlay and watchdog.

**Boot chain** `gatedRootContent` (`:586-639`): Gate 0 `storeOutcome == .ephemeral` → `StoreUnavailableView`;
Gate 1 `!isOnboardingComplete` → `RedesignOnboardingContainerView`; Gate 2 `currentUser == nil` → `SignInView`;
Gate 3 `hasResolvedEntitlements && !isSubscribed && phase == .idle` → `PaywallView`; Gate 4 → `TitheTabShell`
with five `NavigationStack` roots, 15 `.environmentObject`s, four chained `fullScreenCover`s + one on a
`Color.clear` background host + one `.sheet`.

**State management.** `ObservableObject` + `@Published` throughout (33 classes; 26 `@MainActor`). No `@Observable`.
Redesign flows use per-flow `@MainActor` view-models built in view `init` via `StateObject(wrappedValue:)`
(`RedesignPaywallFlow.swift:29-33`, `RedesignFitnessFlow.swift:14-36`). Cross-flow state is `OnboardingState`
(904 lines, non-isolated, `@Published` with write-through `didSet`s to the App Group / Keychain).

**Persistence, four layers.** (1) App Group `UserDefaults` (`AppGroup.swift`, 70+ typed keys) — canonical for the
engine: session flags, history JSON, consequence ledger JSON, fitness debt JSON, onboarding prefs, presets,
Clarity records, schedule per-UUID keys, shield ownership, subscription mirror. (2) SwiftData
`SchemaV4` via `TitheMigrationPlan` (V1→V5 lightweight stages) — `UserProfile`, `FocusSchedule`, audits,
habits, and `FocusSession` as a *mirror* of (1). (3) Keychain (`KeychainService`, `WhenUnlockedThisDeviceOnly`)
— linked bank accounts, three key generations. (4) `UserDefaults.standard` — migration sentinels, store-recovery
notice, appearance, audio/haptic prefs, pending invite token.

**Concurrency primitives in use.** `Task {}` (53 in views, 9 `.task`), `Task.detached` ×3 (`ImageryService`),
`withCheckedContinuation` ×8 (HealthKit ×7, Plaid bridge ×1), `Timer.publish` ×2 (`SessionService.swift:1560`
1 s; `FitnessConsequenceService.swift:135` 30 s), `DispatchQueue.main.asyncAfter` ×12 (UI timing, DEBUG hooks),
`OSAllocatedUnfairLock` ×1 (`TitheApp.swift:367`), `MainActor.assumeIsolated` ×2. No actors, no
`nonisolated(unsafe)`, no `@unchecked Sendable`.

**Design system.** `Tithe/Design/TitheDesignSystem.swift` (2,893 lines: `TitheColors`, `TitheTypography`,
`TitheDark`, `TitheType`, `TitheSpacing`, `TitheRadius`, `TitheAnimation`, `TitheHaptics`, `TitheOpacity`,
`TitheShadow`, `TitheLayout`, line-box treatment), `TitheTabsTheme.swift` (752), `FocusHome.swift`
(`FocusHomePalette`, `FocusHomeMetrics`), `AppDesignSystem.swift` (`AppColor`, `AppFont`, `Space`, `Radius`,
`Elevation`, `AppMotion` — the 2026-06 system), `Theme.swift` (`Color(hex:)`, `TitheContinueButton`). Redesign
screens each carry a private `enum Metrics` of prototype-derived literals (99 enums, 824 literals).

**Unclear responsibilities flagged.** `FitnessDebtManager` (a persistence manager for a consequence record)
lives inside `Views/FitnessExitDecisionView.swift:630-745`. `EarlyExitLookup` (a store read) lives in
`TitheApp.swift:1423-1488`. `HomeView` is both the shipped Home and, under the flag, the orchestrator of the
redesign Home (`HomeView.swift:184-320`). `TitheApp` is coordinator, store, migrator and presenter at once.

---

## C. Critical findings

Severity per the brief: P0 security/data loss/financial integrity/enforcement failure; P1 major correctness,
likely user-facing; P2 meaningful maintainability/edge case; P3 cleanup. None of this slice's findings is P0.

### C-1 · Schedule rows reach DeviceActivity and the App Group before SwiftData has saved them

- **SEVERITY:** P2 (the failure shape is P1-class — shielded apps with no visible schedule — but it needs a
  crash or kill inside the autosave window; probability not measured).
- **AREA:** Persistence · Screen Time seam.
- **FILE(S):** `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift:212-226`;
  `Tithe/Screens/Schedules/StartingScheduleFlowView.swift:221-231`;
  `Tithe/Screens/Schedules/ScheduleEditorView.swift:165-179`; `Tithe/Screens/Schedules/ScheduleListView.swift:133-136`;
  `Tithe/Services/ScheduleService.swift:108-125`.
- **CODE-SYMBOL:** `ScheduleWriter` closure, `StartingScheduleFlowView.acceptAll()`, `ScheduleEditorView.save`,
  `ScheduleService.register(_:)`.
- **ISSUE (verified-in-code):** every schedule insert is `modelContext.insert(schedule)` immediately followed by
  `scheduleService.register(schedule)`, which calls `center.startMonitoring(...)` and writes the per-UUID App
  Group keys (`ScheduleService.swift:113,123-125`). No call site anywhere under `Tithe/Screens/Schedules` or
  `Tithe/Screens/Redesign` calls `modelContext.save()` (`grep -rn "modelContext.save()"` returns none). The row's
  durability depends on `mainContext` autosave, whose timing is not specified by Apple.
- **USER IMPACT:** if the process dies between `register` and autosave, the OS keeps a `DeviceActivity` monitor
  and the App Group keeps `appsData` for a schedule the store never held. On the next `intervalDidStart` the
  extension shields the apps; the Schedule tab and `reRegisterAll` (which iterate store rows,
  `TitheApp.swift:1078-1085`) know nothing about it, so there is no toggle to disable it. The block's own
  `intervalDidEnd` lifts it, so the exposure is time-bounded to the block — the same shape TITHE.md records for
  the under-15-minute case (`TITHE.md:217-231`).
- **ENGINEERING IMPACT:** an orphan the app cannot enumerate; the F-26 sweep only helps once the interval has
  ended.
- **WHY IT HAPPENS:** the code treats `insert` as durable. In the delete direction (`ScheduleListView.swift:134-135`,
  `unregister` then `delete`) the failure is self-healing (the row survives, `reRegisterAll` re-registers), so
  only the insert direction is exposed.
- **RECOMMENDED FIX:** in each writer, `try modelContext.save()` *before* `register`, and on a thrown save skip
  registration and surface the error (the Schedules UI already has an error affordance,
  `ScheduleEditorView.swift:160`). Do not touch `ScheduleService`.
- **REGRESSION RISK:** low; the save is what autosave would have done. One behavioural change: an unsaveable
  store now refuses to register rather than registering blindly, which is the correct direction.
- **TESTS REQUIRED:** an in-memory-container test that inserts through the same writer with a context whose
  save throws (wrap `ModelContext` behind the existing test pattern in `ScheduleIngestTests`) and asserts the
  fake `DeviceActivityCenterProtocol` received no `startMonitoring`.

### C-2 · Store recovery leaves the SwiftData session mirror permanently short of history

- **SEVERITY:** P2.
- **AREA:** Persistence · migrations.
- **FILE(S):** `Tithe/Services/SwiftDataMigrationService.swift:15-16,83,90,103`;
  `Tithe/Services/ModelContainerLoader.swift:148-162`; `Tithe/Screens/SessionHistoryView.swift:379-405`.
- **CODE-SYMBOL:** `SwiftDataMigrationService.focusSessionSentinelKey`, `ModelContainerLoader.load()` rung 4,
  `SessionHistoryView.loadPage()`.
- **ISSUE (verified-in-code):** `migrateFocusSessionsIfNeeded` copies the canonical App Group history into
  SwiftData once, gated by `tithe.migration.v2_focussessions` in `UserDefaults.standard`. When the loader
  quarantines an unreadable store and opens a fresh one (`.recoveredFresh`), nothing clears that sentinel
  (`grep -rn "v2_focussessions\|tithe.migration"` outside the service returns only the key constant in
  `AppGroup.swift:158`). The fresh mirror therefore starts empty and stays empty of every session recorded before
  the recovery, while the canonical blob still holds them.
- **USER IMPACT:** `SessionHistoryView` paginates the list from SwiftData (`:397-405`) but computes the summary
  stats from the App Group (`:379-388`): the member sees "N sessions, H hours" over an empty or truncated list.
  The `StoreRecovery` alert (`TitheApp.swift:1142-1151`) tells them history "didn't open" when in fact it is
  intact one layer down.
- **ENGINEERING IMPACT:** `EarlyExitLookup` is unaffected (it takes the later of both sources,
  `TitheApp.swift:1486`), so the paid-exit rule survives; only display surfaces diverge.
- **WHY IT HAPPENS:** the sentinel is keyed on "did the copy run once", not on "does this store contain the
  copy". Sentinel and store live in different containers with different lifetimes.
- **RECOMMENDED FIX:** in `ModelContainerLoader.load()` rung 4, alongside `markRecoveredNoticePending()`, remove
  both sentinels (`tithe.migration.v2_swiftdata`, `tithe.migration.v2_focussessions`) so the next `.onAppear`
  re-runs both copies against the fresh store. `SchemaV4.FocusSession.id` is `@Attribute(.unique)`
  (`SchemaV4.swift:277`), so a re-run is an upsert, not a duplicate. Non-destructive.
- **REGRESSION RISK:** low. The profile migration re-creates a `pending-auth` `UserProfile` only when none
  exists (`SwiftDataMigrationService.swift:30-36`); after recovery none does, which is the correct outcome.
- **TESTS REQUIRED:** `ModelContainerLoaderTests` gains a case: set both sentinels, run the recovery rung
  against a temp directory, assert both are absent. `SessionHistoryTests` gains a case that seeds the App Group
  blob, opens an empty container, runs `migrateFocusSessionsIfNeeded` twice and asserts a single row per id.

### C-3 · A protected-data restore can delete the linked bank account through a `didSet`

- **SEVERITY:** P2 (money-adjacent data loss; trigger is a transient Keychain failure, not measured).
- **AREA:** Persistence · Keychain · SwiftUI state ownership.
- **FILE(S):** `Tithe/OnboardingState.swift:245-269,506-524`; `Tithe/Services/KeychainService.swift:66-83`;
  `Tithe/Services/LinkedAccountStore.swift:78-134`; `Tithe/TitheApp.swift:1178-1185`.
- **CODE-SYMBOL:** `OnboardingState.linkedAccount.didSet`, `OnboardingState.handleProtectedDataAvailable()`,
  `KeychainService.load(key:)`, `LinkedAccountStore.clear()`.
- **ISSUE (verified-in-code):** `handleProtectedDataAvailable()` is called from
  `.onReceive(protectedDataDidBecomeAvailableNotification)` (`TitheApp.swift:1178-1185`) and assigns
  `self.linkedAccount = linkedAccountStore.load()` outside `init`, so the property's `didSet` runs. That `didSet`
  maps `nil` to `store.clear()` (`OnboardingState.swift:248-252`), which deletes the `.source` key, the legacy
  key and the App Group blob (`LinkedAccountStore.swift:131-134`). `KeychainService.load` returns `nil` for every
  `OSStatus` other than `errSecSuccess` (`:75-80`), so a transient `errSecInteractionNotAllowed` /
  `errSecNotAvailable` at the unlock boundary reads as "no account". The same method guards `selectedMethod`
  with `if let` (`:510`) but not the two accounts (`:517-518`).
- **USER IMPACT:** the member's linked account disappears; the Future witness check
  (`WitnessCheckService`) then has nothing to match against and the obligation surface falls to the "link
  instruction" state (`HomeView.swift:1453-1454`).
- **ENGINEERING IMPACT:** the same `didSet` also *writes* every assignment to the **legacy** Keychain key
  (`LinkedAccountStore.save(_:)` → `KeychainService.save(_:)`, `LinkedAccountStore.swift:69-71`), which the next
  `load()` migrates back to `.source` and deletes (`:88-96`). Every Settings re-link round-trips through a key the
  code calls legacy.
- **WHY IT HAPPENS:** one property carries two meanings — "what the member chose" and "what the store holds" —
  and the observer cannot tell a restore from a member action.
- **RECOMMENDED FIX:** (a) in `handleProtectedDataAvailable()`, assign the two accounts only when the read is
  non-nil (mirror `:510`); (b) make `KeychainService.load` distinguish "absent" (`errSecItemNotFound`) from
  "unreadable" (anything else) — return an enum or log-and-nil only on `errSecItemNotFound`; (c) route the
  `didSet` save through `.source`, not the legacy key. (b) and (c) touch `LinkedAccountStore`, which is on the
  gated list — **PROPOSAL**.
- **REGRESSION RISK:** (a) alone is a one-line guard with no behaviour change on the happy path.
- **TESTS REQUIRED:** `DeleteAccountKeychainPurgeTests`/`LinkedAccountStoreTests` gain: "restore with a nil
  read leaves the stored account untouched"; `KeychainServiceTests` gains a status-mapping table test once (b)
  lands.

### C-4 · `HomeView` re-diffs its whole body once per second during any session (already recorded) and holds a stale private copy of session history

- **SEVERITY:** P2 (cited), P3 (the stale copy).
- **AREA:** SwiftUI · state ownership · performance.
- **FILE(S):** `Tithe/Screens/Home/HomeView.swift:102,121,1062,1935-1936`; `Tithe/Services/SessionService.swift:49,1560`.
- **CODE-SYMBOL:** `HomeView.sessionService` (`@EnvironmentObject`), `HomeView.sessionStore` (`@StateObject`),
  `SessionService.remainingSeconds`.
- **ISSUE:** the per-second invalidation is *perf-audit* finding 2 — cite, do not re-find. New here: `HomeView`
  also owns `@StateObject private var sessionStore = SessionStore()` (`:121`), a second, independent decode of
  the canonical history that is loaded once at mount and never refreshed; it feeds only the trial upsell's
  `TrialStats` (`:1935-1936`). After a session records, this copy is stale until the view is torn down (the tab
  root survives tab switches).
- **USER IMPACT:** the upsell's "total hours / sessions" lags by however many sessions were recorded since Home
  mounted. Cosmetic.
- **RECOMMENDED FIX:** drop the `@StateObject`; read `SessionStore().totalFocusMinutes` inside `evaluateUpsell()`
  (`:993`) at call time, or better, the primitives the app already writes for the widget
  (`AppGroup.Keys.ledgerHoursTotal/ledgerSessionsCount`, refreshed by `SessionLiveActivityController.refreshLedgerSnapshot()`).
- **REGRESSION RISK:** nil.
- **TESTS REQUIRED:** none beyond the upsell's existing tests.

### C-5 · `SchemaV4.UserProfile` carries eight frozen-at-migration duplicates of App Group truth

- **SEVERITY:** P2 (maintainability trap; no live reader today).
- **AREA:** Persistence · duplicated source of truth.
- **FILE(S):** `Tithe/Models/SchemaV4.swift:50-61`; `Tithe/Services/SwiftDataMigrationService.swift:40-57`.
- **CODE-SYMBOL:** `UserProfile.{titheMethod, titheAmount, stepsBenchmark, caloriesBenchmark, isOnboardingComplete,
  streakCount, totalSessions, totalFocusMinutes}`.
- **ISSUE (verified-in-code):** these are written exactly once, by `migrateIfNeeded` from the App Group
  snapshot of that moment, and read by no production code (`grep` for `profile.<field>` reads across
  `Tithe/` returns nothing; the only writer outside `init` is the migration). The live values are
  `OnboardingStore`/`OnboardingState` (App Group) and `SessionStore`. A reader added in six months gets the
  member's onboarding-day rate and a session count from before the migration.
- **RECOMMENDED FIX:** do not drop the columns (never destructive by default). Mark each with a `///` deprecation
  pointing at the live accessor, and add a source-scan pin (the house pattern, e.g. `MoneyPathDigestPinTests`)
  that fails if any file outside `Schema*.swift` and `SwiftDataMigrationService.swift` references them.
  `Schema*.swift` are on the gated list — **PROPOSAL** for the comment edit; the pin test is ungated.
- **REGRESSION RISK:** nil.
- **TESTS REQUIRED:** the pin above.

### C-6 · A boot-gate identity flip under an already-true cover binding can strand a consequence confirmation

- **SEVERITY:** P2 — **Needs Verification** (mechanism asserted by the codebase's own comments, scenario not
  reproduced).
- **AREA:** SwiftUI · sheet/fullScreenCover coordination.
- **FILE(S):** `Tithe/TitheApp.swift:586-639,966-1007`; `Tithe/Services/DonationService.swift:60-70`;
  `Tithe/Services/SessionService.swift:217-219`; `Tithe/Services/ConsequenceService.swift:421-445,569-585`;
  `Tithe/Views/ConsequenceConfirmationView.swift:191-200`.
- **CODE-SYMBOL:** `gatedRootContent`, `isConsequenceConfirmed`, `ConsequenceService.recoverFromStaleAwaitingDonation()`,
  `ConsequenceConfirmationView.acknowledge(consequenceService:sessionService:)`.
- **ISSUE:** the codebase records two framework behaviours as measured: a cover whose binding is already true
  when its host first renders never presents (`DonationService.swift:63-68`, `SessionService.swift:217-219`),
  and a gate flicker "recreates the Gate-4 TabView" (`DonationService.swift:64-66`). Gates 2 and 3 can replace
  the tab shell after launch (`authService.currentUser == nil`; `hasResolvedEntitlements && !isSubscribed &&
  phase == .idle`). `recoverFromStaleAwaitingDonation()` runs on every foreground (`TitheApp.swift:1219`) and can
  set `consequencePhase = .confirmed(.owed)` (`ConsequenceService.swift:431-433` via `recordDonationOwed`) while
  the member is on Gate 3's `PaywallView` (session idle, subscription lapsed, a donation left hanging five
  minutes ago). When they subscribe, Gate 4 mounts with `isConsequenceConfirmed` already true. The only reset is
  the confirmation view's own Continue (`ConsequenceConfirmationView.swift:191-200`); if the cover never presents,
  `consequencePhase` stays `.confirmed` and `resetForNewSession()` (`:569-585`) never runs.
- **USER IMPACT (if confirmed):** the `.owed` record is on the ledger (correct), but the member never sees the
  confirmation, and any logic keyed on `consequencePhase` being `.idle` is stuck for the process lifetime.
- **WHY IT HAPPENS:** presentation state is derived from four services' `@Published` values through get-only
  bindings (`set: { _ in }`) attached to a host whose identity is itself a function of other services.
- **RECOMMENDED FIX:** first, verify (H-4). If confirmed: hoist the five presentation slots out of the
  `if/else` chain onto a stable host (the root `Group` at `:1018`) so a gate flip cannot recreate them, and give
  each slot a real `@State` that is *set* from `.onChange(of:)` of the driving value (a false→true transition
  the framework sees) rather than a computed `get`. Anything that changes when `consequencePhase` resets is
  money-path — **PROPOSAL** for the `ConsequenceService` side.
- **REGRESSION RISK:** medium — the cover chain is the most empirically-tuned code in the file
  (`:861-964`); moving it must re-walk every cover.
- **TESTS REQUIRED:** none possible in XCTest for presentation; a simulator walk (H-4) plus a pin that no
  `fullScreenCover` binding in `TitheApp.swift` is a bare `Binding(get:set:{ _ in })`.

### C-7 · The V4→V5 stage is declared in the migration plan while the live container opens at V4, and the only guard against the fatal fetch is a `let false`

- **SEVERITY:** P2 (latent crash, physically guarded; a test gap).
- **AREA:** Persistence · schema evolution.
- **FILE(S):** `Tithe/Models/TitheMigrationPlan.swift:4,16-22`; `Tithe/Services/ModelContainerLoader.swift:115,194,218`;
  `Tithe/Services/HabitsService.swift:99-146`; `Tithe/Models/SchemaV5.swift:1-56`.
- **CODE-SYMBOL:** `TitheMigrationPlan.schemas`, `HabitsService.isBindingSchemaLive`, `HabitsService.isBound()/setBound(_:)`.
- **ISSUE (verified-in-code):** `TitheMigrationPlan.schemas` lists `SchemaV5`, `stages` includes V4→V5, and
  `ModelContainerLoader` opens `Schema(versionedSchema: SchemaV4.self)`. `HabitsService` fetches
  `FetchDescriptor<SchemaV5.UserProfile>` against that V4 context — documented as an uncatchable `fatalError`
  reproduced during Task 2 (`HabitsService.swift:99-110`) — behind `private let isBindingSchemaLive = false`.
  No test exercises `TitheMigrationPlan` against any on-disk store at any version (`grep -rln TitheMigrationPlan
  TitheTests` → `SchemaV5Tests.swift` only, which builds an ad-hoc V5 in-memory container, `:14-17`). The
  behaviour of a V1/V2/V3 TestFlight store opening through the plan today is untested in the suite.
- **USER IMPACT:** none today. The moment someone flips the constant without the lockstep migration the header
  describes, every Habits screen crashes on the real store.
- **RECOMMENDED FIX:** (a) a source-scan pin that `isBindingSchemaLive` is `false` *unless*
  `ModelContainerLoader` opens `SchemaV5` — one test that ties the two files together; (b) a real migration test:
  copy a V3-shaped store fixture into a temp directory, open it with `ModelContainer(for: Schema(versionedSchema:
  SchemaV4.self), migrationPlan: TitheMigrationPlan.self, configurations: ModelConfiguration(url:))`, assert
  rows survive. `Schema*.swift`/`TitheMigrationPlan` are gated — the tests are not.
- **REGRESSION RISK:** nil (tests only).
- **TESTS REQUIRED:** as above; this is also the answer to the brief's "what happens on a model change".

### C-8 · Design system: three canonical claims, one brand hex in three namespaces, one glyph at three geometries

- **SEVERITY:** P2.
- **AREA:** Design-system implementation.
- **FILE(S):** `Tithe/Design/AppDesignSystem.swift:3-8`; `Tithe/Design/TitheDesignSystem.swift:12-13,20,41`;
  `Tithe/Design/FocusHome.swift:21,38,42`; `Tithe/Design/TitheTabsTheme.swift:87,140,145,152,163,202,226,330-342`;
  `Tithe/Screens/Redesign/ManifestoScreen.swift:460-461`; `Tithe/Screens/Redesign/LinkConsentScreen.swift:401-402`;
  `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:164-166,350-352,640-642`;
  `Tithe/Screens/Redesign/ShieldPhaseScreens.swift:214-216`; `Tithe/Components/Redesign/OnboardingContentBlocks.swift:176`;
  `Tithe/Components/Redesign/SessionLoopControls.swift:154`.
- **CODE-SYMBOL:** `AppColor`, `TitheColors.espressoDeep`, `FocusHomePalette.espresso800`, `Metrics.backGlyphSize`,
  `Metrics.backGlyphStrokeWidth`, `Metrics.headGap`.
- **ISSUE (verified-in-code):**
  1. `AppDesignSystem.swift:5-8` states it "SUPERSEDES the prior 'suede' tokens (TitheDesignSystem.swift)";
     `CLAUDE.md` mandates `TitheColors`/`TitheTypography`; the redesign uses neither `AppColor` nor `AppFont`
     (zero references under `Screens/Redesign` and `Components/Redesign`). The header is a doc-vs-code
     contradiction and the 234 + 124 `AppColor`/`AppFont` references sit almost entirely in the shipped screens
     Release no longer reaches (top users: `AppControls.swift` 53, `Screen9B_LinkAccounts` 23, `Screen6_Redirect` 23).
     Live exceptions: `StartingScheduleFlowView` (10, the intake the redesign still hosts), `AuditFlowView` (19),
     `ReceiptView` (9).
  2. `1E1515` is `TitheColors.espressoDeep`, `FocusHomePalette.espresso800`, and six raw `Color(hex: "1E1515")`
     in `TitheTabsTheme`; `A8C8E6` is `TitheColors.skye` plus six raw literals in the same file; `FFF6D0` and
     `F1F1EB` likewise (aliases `cream`/`creamDark` were added 2026-09-18, `TitheDesignSystem.swift:36,48`, so
     the migration is in progress, not absent).
  3. The redesign back glyph: `backGlyphSize` 19 / stroke 1.6 (`ManifestoScreen`), 20 / 1.6 (`CommitFlowSessionScreens`
     ×3, `ShieldPhaseScreens`, `OnboardingContentBlocks`, `SessionLoopControls`, `PermissionsScreen`), 19 / 1.7
     (`LinkConsentScreen`). `BackGlyphPinTests` and `NavChromeGeometryPinTests` exist to pin this chrome, yet the
     fact is re-typed in eight places.
  4. The shell's derived rule `headGap: stmt ? 16 : 11` (`ForkScreen.swift:171-178` quotes the prototype line) is
     re-typed as a literal in 28 `Metrics` enums (12 × 16, 11 × 11, plus variants). Of 824 `static let` literals
     in `Metrics` enums, 495 have no `//` citation on the same or preceding line (heuristic count; a header-block
     citation would be missed — treat the ratio, not the integer, as the finding). The divergence policy permits
     literals; its intent — one prototype fact, one Swift fact, cited — is followed in `ForkScreen`, `ProblemScreen`
     and the pinned tokens, and not followed in the bulk of `CommitFlowSessionScreens` (63 uncited),
     `HabitsScreens` (43), `ClarityScreen` (42), `SessionSetupScreen` (40).
- **USER IMPACT:** visible only as the glyph drift (item 3) and whatever the next uncoordinated edit causes.
- **RECOMMENDED FIX (no abstraction for its own sake):** (i) correct the `AppDesignSystem.swift` header to
  "retired; live only in shipped screens listed here" — a comment, and (ii) a pin that no file under
  `Screens/Redesign`/`Components/Redesign` references `AppColor`/`AppFont` (the current zero is by discipline);
  (iii) replace the raw `1E1515`/`A8C8E6`/`FFF6D0`/`F1F1EB` in `TitheTabsTheme` with the `TitheColors` tokens
  that already exist; (iv) one `TitheBackGlyph` metrics block in `OnboardingContentBlocks` (it already owns
  `backGlyphSize`) referenced by the other seven, with the two 19/1.7 outliers either justified against the
  prototype line or corrected; (v) a `headGap(stmt:)` helper beside `titheLineBox` for the 28 copies. Do not
  chase the remaining ~460 uncited literals now; add the citation on touch.
- **REGRESSION RISK:** (iii) and (iv) change nothing if the values are identical; the two outliers are a
  deliberate visual decision that needs the designer, not this review.
- **TESTS REQUIRED:** the pins in (ii); `BackGlyphPinTests` re-pointed at the single source.

### C-9 · `ScheduleService` is not `@MainActor` but its two injected closures assume it

- **SEVERITY:** P3 (correct today by inspection; a trap under Swift 6 and under any future off-main call).
- **AREA:** Swift concurrency.
- **FILE(S):** `Tithe/Services/ScheduleService.swift:41,58,70,176,257-258`; `Tithe/TitheApp.swift:234-241,259-265`.
- **CODE-SYMBOL:** `ScheduleService.liveSessionHoldsShields`, `ScheduleService.startScheduledSession`,
  `ScheduleService.unregister(_:)`.
- **ISSUE (verified-in-code):** only `ingest` is `@MainActor` (`:257`); `register`/`unregister`/`reRegisterAll`
  are non-isolated. `unregister` calls `liveSessionHoldsShields()`, whose body is `MainActor.assumeIsolated`
  (`TitheApp.swift:238`), a runtime trap off main. All 11 current call sites are views or `TitheApp` on main
  (`grep -rn "scheduleService\.\(ingest\|unregister\|reRegisterAll\|register\)"`), and the comment at
  `TitheApp.swift:235-237` enumerates them — the invariant is maintained by a comment.
- **RECOMMENDED FIX:** mark `ScheduleService` `@MainActor` (like the 26 sibling services); the two closures then
  drop `assumeIsolated`. `ScheduleService.swift` is not on the gated list. `ScheduleIngestTests` will need
  `@MainActor` on the test class.
- **REGRESSION RISK:** low; it is a compile-time tightening of what is already true.
- **TESTS REQUIRED:** existing `ScheduleIngestTests` compile under the new isolation.

### C-10 · Three App Group JSON stores overwrite the blob on a decode failure

- **SEVERITY:** P3 (`GoalStore` has no production caller; presets are low-value; the fitness-debt *history* is
  display-only).
- **AREA:** Persistence · corruption/recovery.
- **FILE(S):** `Tithe/Services/GoalStore.swift:22-49`; `Tithe/Services/PresetStore.swift:8-17` with
  `Tithe/Screens/Home/HomeView.swift:2022-2024` and `Tithe/Screens/PresetsManagementView.swift:29,106,118`;
  `Tithe/Views/FitnessExitDecisionView.swift:708-733`.
- **CODE-SYMBOL:** `GoalStore.add(_:)`, `PresetStore.load()/save(_:)`, `FitnessDebtManager.loadHistory/closeDebt`.
- **ISSUE (verified-in-code):** each reads with `try? … ?? []`, appends, and writes the result back. An
  undecodable blob (after any `Codable` change) is replaced by a one-element array on the next write. The four
  hardened stores refuse in that case (`SessionStore.swift:120-123`, `ConsequenceStore.swift:44-47`,
  `IntentionStore.swift:45-48`, `ScheduledOccurrenceStore.swift:50-54`). `GoalStore` has zero callers outside
  its test (`grep -rn "GoalStore" Tithe` → `Goal.swift:10` comment only).
- **RECOMMENDED FIX:** delete `GoalStore` (dead) or leave it; give `PresetStore` the `ConsequenceStore` shape
  (`decoded() -> (records, isUnreadable)` and refuse on unreadable); `closeDebt` is inside a gated file —
  **PROPOSAL**: refuse to close the active debt when the history blob is unreadable, matching its own R4 comment.
- **TESTS REQUIRED:** `PresetStoreTests` gains "corrupt blob is preserved by save"; the analogous case for
  `FitnessDebtManager` once converted.

### C-11 · `TitheApp` and `HomeView` are god objects carrying a permanent two-way fork

- **SEVERITY:** P2 (before scale), P3 (today).
- **AREA:** Code quality · SwiftUI architecture.
- **FILE(S):** `Tithe/TitheApp.swift` (1,488 lines, 9 flag sites); `Tithe/Screens/Home/HomeView.swift` (2,058 lines,
  27 `@State`, 9 `@EnvironmentObject`, 21 flag sites); `Tithe/Screens/SettingsView.swift` (1,415, 23 `@State`).
- **ISSUE (verified-in-code):** `HomeView` under the flag is an orchestrator that builds `RedesignHomeMapping.Sources`
  inside a function called from `body` (`:184-320`), while its `#else` arm is a complete second Home surface
  (`:1078-…`). Both compile; one is unreachable in Release. The same is true of `OnboardingContainerView`,
  Screens 1–14, `DashboardView`'s successors and `TitheTabBar`'s drawn bar (`showsTabBar` is false on every
  live route, `RedesignHomeFlow.swift:79,132,166,185`). Twenty-one files exceed the 800-line house limit
  (`.claude/rules/ecc/common/coding-style.md`); the four largest non-data files are the ones a new engineer
  must read first.
- **USER IMPACT:** none directly; binary weight and review cost.
- **RECOMMENDED FIX:** not a refactor now. Before scale: (1) decide the flag's fate — if the redesign is the
  product, delete the `#else` arms and the shipped screens they reach in one commit per surface, with the pin
  tests (`RedesignHomeFlowPinTests`, `RedesignOnboardingContainerPinTests`) rewritten to pin the single arm; (2)
  extract `EarlyExitLookup` and the dual-write into a `SessionMirror` type beside `SwiftDataMigrationService`;
  (3) extract the five presentation slots into a `RootPresentationHost` view (also the fix vehicle for C-6).
- **REGRESSION RISK:** each step is mechanical but wide; sequence after C-1/C-2/C-3.

### C-12 · Smaller items (P3, one line each)

- `TitheApp.swift:16,1183` — `@State protectedDataAvailable` is written and never read.
- `SessionStore.swift:70-115` — `streak`/`computeStreak` are dead (product decision "no streak counter",
  `TITHE.md:174`) and carry a force-unwrap at `:109`; the comment says "remove in the next schema migration",
  which never came.
- `AppGroup.swift:18-23` — `defaults` is a computed property that calls `UserDefaults(suiteName:)` on every
  access; it is read inside loops (`ScheduleService.swift:119-125`) and per body evaluation
  (`HomeView.swift:1436`). A `static let` is the same object without the lookup.
- `HomeView.swift:1640-1646` — four full decodes of the consequence ledger per refresh (`isUnreadable`,
  `outstandingTotal()`, `outstandingDollarCount()`, `loadAll()`); `loadAllWithStatus()` exists
  (`ConsequenceStore.swift:71-73`) for exactly this.
- `SessionService.swift:174` — `activeFitnessDebt` decodes the App Group blob on every access and is read from
  view bodies (`RedesignExitChain.swift:75`, `FitnessExitDecisionView.swift:43`). Gated — **PROPOSAL** to cache.
- `RedesignOnboardingContainerView.swift:50,322-332` — `LinkAccountsLiveBridgeBox` in `@State` is a correct
  identity cache; note that `@State` initial-value expressions run on every struct `init`, so a box is allocated
  and discarded per re-init. Harmless.
- `RedesignPaywallFlow.swift:29-33` etc. — `StateObject(wrappedValue:)` built from `init` parameters keeps the
  *first* `bridge`/closures for the view's lifetime; every current caller passes app-lifetime objects, so it is
  correct, but it is the well-known trap and deserves one comment at the pattern's first use.
- `FitnessExitDecisionView.swift:630-745` — `FitnessDebtManager` (a persistence manager) lives in a View file.
  Gated — **PROPOSAL** to move to `Services/` unchanged.
- `TitheApp.swift:1287-1330` — the dual-write constructs a fresh `SessionStore()` (full decode) on every terminal
  phase, on the main thread. Same cost class as *perf-audit* finding 3.
- `AuthService.swift:55-60` — `addStateDidChangeListener`'s block writes `@MainActor` properties from a
  non-isolated closure; Firebase delivers on main, and Swift 5 mode does not check. Swift 6 will.

---

## D. Severity legend

As in the brief. P0 none in this slice. P1 none in this slice (C-1's *outcome* is P1-shaped; its likelihood is
unmeasured and the fix is a one-line save, so it is filed P2 and not inflated).

## E. State-machine audit

Not this slice (engine / Screen Time reviewer). Two observations handed over in the last section.

---

## State ownership (REVIEW 3)

| State | Owner (in memory) | Who may modify | Persisted where | Expires / cleared | Source of truth | Notes |
|---|---|---|---|---|---|---|
| Session phase | `SessionService.phase` (`@Published`, `SessionService.swift:36-49`) | `SessionService` only (`private(set)` implied by call sites; `TitheApp` calls `enterFitnessConsequence*` at `:1279,1281`) | App Group: `sessionIsActive`, `sessionScheduledEnd`, `sessionStartedAt`, `sessionActiveTargetSeconds`, `sessionActiveAppNames`, `sessionActiveSource`, `blockedAppsData` (`AppGroup.swift:176-205`) | `clearActiveSession` on terminal (`SessionService.swift:1600-1601,1708-1709`) | App Group; `reconcile()` rebuilds phase from it (`:655-720`) | Multi-key write is non-atomic but synchronous (`:357-384`); `isActive` is written before `scheduledEnd` (`:367` vs `:384`). |
| Session history | `SessionStore.sessions` inside `SessionService` (`TitheApp.swift:187`) | `SessionService` via `store.record` (6 sites) | App Group JSON `tithe.session.history`; **mirror** `SchemaV4.FocusSession` via `TitheApp.swift:1287-1330` and `SwiftDataMigrationService` | never trimmed (append-only, `SessionStore.swift:24-32`) | App Group (`TitheApp.swift:1388-1408` says so) | 9 independent `SessionStore()` instances exist (`TitheApp` ×3, `HomeView`, `SessionHistoryView`, `ReviewPromptGate`, `SessionLiveActivityController`, `SwiftDataMigrationService`, `SessionService` default); one writer, so no lost update; readers may be stale (C-4). Mirror can be permanently short (C-2). |
| Consequence ledger | none (stateless `ConsequenceStore` struct, `ConsequenceStore.swift:10`) | `ConsequenceService`, `SettlementService`, `FitnessConsequenceService` (one shared instance, `TitheApp.swift:160`) | App Group JSON `tithe.consequence.records` | never; `clear()` on delete-account | App Group | Refuses writes on unreadable blob (`:44-47,100-104`). `HomeView.obligationRecords` is a per-refresh `@State` snapshot (`HomeView.swift:168,1646`). |
| Consequence phase | `ConsequenceService.consequencePhase` (`@Published private(set)`) | `ConsequenceService` | App Group `awaitingDonationSince/Amount`, `settlingRecordId`, `consequenceTriggeredSessionId` (`AppGroup.swift:303-324`) | `resetForNewSession()` from the confirmation view only (`ConsequenceService.swift:569-585`) | in-memory phase + App Group recovery keys | Drives the confirmation cover (C-6). |
| Fitness debt | none; `SessionService.activeFitnessDebt` is a computed decode (`SessionService.swift:174`) | `SessionService.chooseFitnessDebt` via `FitnessDebtManager.saveDebt`; `closeDebt` from settle paths and the day-14 sweep | App Group JSON `tithe.fitness.activeDebt`, history `tithe.fitness.debtHistory` | closed at settle or day 14 (`FitnessDebt.swift:296-302`) | App Group | `HomeView.storedDebt` is a per-refresh `@State` copy (`HomeView.swift:1648`). Manager lives in a View file (C-12). |
| Onboarding prefs (method, amount, benchmarks, destination, intents) | `OnboardingState` `@Published` (`OnboardingState.swift:210-241,528`) | any view holding the environment object | App Group via `OnboardingStore` (`didSet` write-through) | `reset()` on delete-account (`:627`) | App Group (`OnboardingState.init` restores from it, `:302-323`) | Frozen duplicates in `SchemaV4.UserProfile` (C-5). `handleProtectedDataAvailable` re-restores and re-fires every `didSet` (C-3). |
| Onboarding completion | `OnboardingState.isOnboardingComplete` | `completeOnboarding()`; DEBUG overrides | App Group `tithe.onboarding.isComplete` | `reset()` | App Group | Gate 1 reads the in-memory flag; `SessionService.reconcile` reads the store directly (`SessionService.swift:689`). Two readers, one value, consistent by write-through. |
| Onboarding position | `OnboardingState.currentScreen` | `advance/goBack/skipAlgorithmAudit` | not persisted; derived on launch from `selectedMethod` (`:333-336`) | process lifetime | in-memory | Correct choice (order lives in `nextScreen(after:)`). |
| Linked accounts | `OnboardingState.linkedAccount/linkedDestinationAccount` (`@Published`) | Settings, Screen9B, redesign link bridge, `reset()` | Keychain `.source`/`.destination`, plus legacy Keychain key and two App Group fallbacks read by `LinkedAccountStore.load()` (`:78-126`) | `clear()` | Keychain `.source`/`.destination` | `didSet` writes the **legacy** key and maps nil → `clear()` (C-3). `KeychainService.load` folds every error into nil (`:75-80`). |
| Schedules (what blocks exist) | SwiftUI `@Query` / fetches | `ScheduleEditorView`, `StartingScheduleFlowView`, redesign `ScheduleWriter`, `ScheduleListView` | SwiftData `SchemaV4.FocusSchedule` (autosave only, C-1) | delete in `ScheduleListView` | SwiftData | `redirectMethod/redirectAmount` still written (`RedesignOnboardingContainerView.swift:219-220`, `StartingScheduleFlowView.swift:227-228`, `ScheduleService.swift:124-125`) and displayed only by the shipped `#else` Home (`HomeView.swift:772-774`); the redesign Home passes `amount: nil` by ruling (`:296-304`). Dead-but-written columns. |
| Schedules (is a block running / consumed) | none | `DeviceActivityMonitorExtension`, `ScheduleService.ingest` | OS `DeviceActivityCenter` + App Group per-UUID keys (`AppGroup.swift:362-387`) | `unregister` removes keys; `consumedOn` is per-day | OS + App Group | Three copies of one schedule; the OS copy can outlive the row (C-1). |
| Shield ownership | none | extension `intervalDidStart`, `ScheduleService`, `ForeignShieldService`, `ShieldEnforcementService` | App Group `tithe.shield.ownerActivity` + `ManagedSettingsStore` | on clear | `ManagedSettingsStore` (the shield) with the App Group key as the label | Engine slice owns the rules (`ShieldOrphanPolicy`). |
| Subscription | `SubscriptionService.isSubscribed/isInTrial/hasResolvedEntitlements` | `SubscriptionService` | App Group mirror `tithe.subscription.*` (`AppGroup.swift:345-360`) for extensions | refreshed by `Transaction.updates` | StoreKit `Transaction.currentEntitlements` | Gate 3 reads the in-memory triple; money slice audits the resolution. |
| Auth | `AuthService.currentUser`, `hasRestoredInitialAuth` | Firebase listener (`AuthService.swift:55-60`) | Firebase keychain (SDK-owned) | sign-out / delete | Firebase Auth | Gate 2 and the splash watchdog (`TitheApp.swift:1357-1368`) read it. |
| Focus authorization + strikes | `FocusAuthorizationService.isAuthorized/isMembershipRevoked` | the service; `resetStrikes()` from `TitheApp.swift:1295` | App Group `strikeCount`, `membershipRevoked` | strikes reset per session | `AuthorizationCenter` for the grant; App Group for the count | Cover 1 reads both flags. |
| Root presentation | `TitheApp` derived bindings (`:824-827,886-889,898-901,944-947,966-969`), `showAuditCheckIn` | nobody directly — derived from four services | not persisted | with the driving value | the driving `@Published` values | Fragile host (C-6). |
| Tab selection | `TitheApp.selectedTab` `@State` (`:41`) | shell, `RedesignClarityTab` cross-tab start, DEBUG seeds | none | process | in-memory | Not URL/route state; fine for a 5-tab app. |
| Migration sentinels | none | `SwiftDataMigrationService`, `OnboardingState.migrateLegacyDataIfNeeded` | `UserDefaults.standard` `tithe.migration.v1/v2_swiftdata/v2_focussessions` | never | standard defaults | Outlive the store they describe (C-2). |
| Store load outcome | `TitheApp.storeOutcome` `let` (`:66`) | launch only | `UserDefaults.standard` `tithe.store.pendingRecoveredNotice` (notice only) | notice cleared on dismiss | the launch's `ModelContainerLoader.load()` result | Watch bridge cannot see it (`TitheApp.swift:317-321`, documented). |
| HealthKit day values / fitness progress | `HealthKitService.stepsToday…` (`@Published`, written via `MainActor.run`) | `refreshAll()` callers | App Group `fitnessGoalCurrent/Target/Type` (+ secondary) written by `FitnessConsequenceService` per tick (`:183-192`) and `SessionService.refreshFitnessProgressForDecision` (`:1254-1256`) for the shield extension | cleared at goal met / expiry | HealthKit; the App Group pair is the decision-time snapshot by design (`SessionService.swift:1117-1140`) | Correctly single-write-point per the engine's own invariant. |
| Imagery resolutions | `ImageryService.shared.resolutions` | the singleton | disk cache under the app container | 30-minute refresh debounce | remote manifest → cache → bundle | *perf-audit* finding 4 (decode on main). |
| Launch config | `LaunchConfigService.shared.savingsEnabled` | the singleton, once per launch (`TitheApp.swift:272-281`) | none | process | server flag | Read only by the shipped chooser (`Screen6_Redirect.swift:35,280`), dead under the flag (`TITHE.md:82-85`). |

---

## F. Cross-cutting architecture issues (this slice)

1. **Isolation by convention.** Swift 5 mode, no strict-concurrency flag. The codebase is *ready* for
   `SWIFT_STRICT_CONCURRENCY = complete` in spirit (services `@MainActor`, hops explicit) but has never been
   compiled under it. Turning it on in Debug only, as warnings, is the cheapest way to convert C-9 and the
   `AuthService` listener into compiler facts. Expect noise from Firebase/FamilyControls types; triage, do not
   suppress.

2. **Presentation derived from service state through get-only bindings on a host whose identity is itself
   derived.** Five slots, four services, one `if/else` chain. The code's own empirical notes (`TitheApp.swift:861-964`,
   `DonationService.swift:60-70`) are the design's bug report. The durable shape is a stable host with owned
   `@State` set on transitions (C-6). This is also the only place in the app where "the interface tells a member
   something has happened" depends on framework presentation timing rather than on persisted state.

3. **Canonical-plus-mirror without a reconciliation step.** The App Group → SwiftData mirror is written at
   terminal phases and by a one-shot migration; nothing ever compares the two. `EarlyExitLookup` papers over the
   gap by taking the later of both (`TitheApp.swift:1410-1412`). A single idempotent `SessionMirror.reconcile()`
   (upsert every canonical session by unique id) run at the same `.onAppear` would close C-2 and the fitness
   earn-back gap the file documents (`:1402-1408`) with one mechanism.

4. **Write-through observers as persistence.** `OnboardingState`'s `didSet`s make every assignment a disk
   write, including restores (C-3). The pattern also means a `@Published` set inside an animation block or a
   `Binding` round-trip writes to the App Group/Keychain on every keystroke of the amount field. Separate
   "member chose" (a method) from "restore" (assignment with observers suppressed, or a non-published backing
   field).

5. **Stateless value-type stores vs. cached `ObservableObject` stores.** `ConsequenceStore`, `IntentionStore`,
   `ScheduledOccurrenceStore`, `AuditResultStore`, `PresetStore`, `GoalStore` are stateless structs that decode
   per call; `SessionStore` is a cached class with nine independent instances. Pick one: the struct shape is
   simpler and already carries the unreadable-blob guard where it matters; the cached shape needs a single
   instance to be honest. Today the app has both and the cached one is the outlier (*perf-audit* finding 3 agrees).

6. **The redesign flag is a fork.** With `REDESIGN_ENABLED` on in Release, the `#else` arms are dead code with
   live tests, and the shipped screens are a second UI tree with its own token system. Every fix now costs two
   arms or a documented "Release behaviour is not this plan's to change" (`HomeView.swift:1629-1638`), which is
   the sound of a flag that should be a decision.

7. **Debug capture tooling is inside production types.** Correctly fenced (verified: every seed type is in a
   `#if DEBUG` file under `Tithe/Debug/`; every `ProcessInfo` read I traced in production files sits inside a
   fence), but `HealthKitService` has 12 fences, `TitheApp` 9, `HomeView` 7, and the DEBUG branches carry their
   own timing hacks (`SessionService.swift:217-233`). A `#if DEBUG` extension file per type (`HomeView+Seeds.swift`)
   keeps the production body readable without changing what compiles.

---

## G. Technical debt

**Necessary before launch**
- C-1 (save before register) — one line per writer, four writers.
- C-3(a) (guard the restore) — one `if let` per account.
- C-2 (reset sentinels on recovery) — two `removeObject` calls.

**Necessary before scale**
- C-6 verification and, if confirmed, the stable presentation host.
- C-7 tests: a real on-disk migration test and the V5 lockstep pin.
- C-9 `@MainActor` on `ScheduleService`; strict-concurrency warnings on in Debug (F-1).
- C-11 flag resolution and the two extractions (`SessionMirror`, `RootPresentationHost`).
- C-8 (i)–(v).
- *perf-audit* 2 and 3 (Home per-second re-render; eager history decode) as already filed.

**Safe to defer**
- C-4 stale upsell copy, C-5 comments and pin, C-10 `PresetStore` hardening, everything in C-12.

---

## H. Test plan (this slice)

1. **Schedule durability** — writer with a throwing save registers nothing (C-1).
2. **Recovery re-mirrors** — sentinels cleared by the recovery rung; re-run is an upsert by unique id (C-2).
3. **Restore never clears** — `OnboardingState.handleProtectedDataAvailable` with a nil Keychain read leaves
   the stored account in place (C-3). Needs the `LinkedAccountStore` seam the tests already use
   (`LinkedAccountStoreTests`).
4. **Cover presentation under gate flip** — simulator walk, not XCTest: sign out on Gate 4 with a session's
   consequence pending, sign back in, assert the confirmation presents; lapse the subscription with an
   `.awaitingDonation` older than 300 s persisted, foreground on the paywall, subscribe, assert the cover
   presents (C-6).
5. **On-disk migration** — V3-shaped fixture store opened through `TitheMigrationPlan` at V4; rows survive; then
   the same fixture opened at V5 once that lockstep lands (C-7).
6. **Isolation pin** — `ScheduleService` compiles as `@MainActor`; `ScheduleIngestTests` still pass (C-9).
7. **Design-system pins** — no `AppColor`/`AppFont` under `Redesign/`; `TitheTabsTheme` carries no raw brand
   hex; one back-glyph source (C-8).
8. **Corrupt-blob preservation** — `PresetStoreTests` and (post-proposal) `FitnessDebtManager` history (C-10).
9. **Timing-pressure probes (concurrency)** — `FitnessConsequenceService.simulatePollTick()` called twice
   without awaiting the first (the 30 s tick overlapping a slow `refreshAll`), asserting exactly one
   `handleGoalMet` record; `LinkAccountsLiveBridge.presentPlaidLink` re-entered while pending returns `.failed`
   and the first continuation still resolves (both guards exist in code, `FitnessConsequenceService.swift:200,224`,
   `LinkAccountsLiveBridge.swift:166-167`; neither has a test that I found by name — **Needs Verification**
   against `FitnessConsequenceServiceTests` / `LinkAccountsLiveBridgeTests` if they exist).

---

## I. Remediation sequence (dependency-ordered, incremental)

1. C-1, C-3(a), C-2 — three small, independent, ungated edits with their tests (H-1, H-3, H-2).
2. C-9 — `@MainActor` on `ScheduleService`; then enable strict-concurrency warnings in Debug and file what it
   finds (F-1).
3. C-7 tests (H-5) — before anyone touches the schema again.
4. C-6 verification walk (H-4). If confirmed, build `RootPresentationHost` (C-11 step 3) and move the five slots
   onto it; the `ConsequenceService` reset stays where it is (gated).
5. C-8 (i)–(iii) — comments and token repointing, no visual change; (iv)–(v) with the designer's answer on the
   two outlier glyphs.
6. C-11 steps 1–2 — flag resolution surface by surface, then the `SessionMirror` extraction (which also carries
   the F-3 reconcile).
7. C-3(b)(c), C-10 `closeDebt`, C-12 `activeFitnessDebt` cache, `FitnessDebtManager` move — as **PROPOSALS** for
   founder conversion.

---

## Needs Verification

- **C-6:** whether a `fullScreenCover` on Gate 4's shell with an already-true get-only binding fails to present
  when the shell is recreated after a Gate 2/3 flip (the codebase asserts the mechanism; the production scenario
  is not reproduced).
- **C-1:** the real autosave latency of `mainContext` after `insert` in this app (bounds the exposure window).
- **C-3:** whether `protectedDataDidBecomeAvailable` can fire while a `WhenUnlockedThisDeviceOnly` read still
  returns a non-`errSecItemNotFound` failure on device (the delete path is verified; the trigger frequency is not).
- **C-7:** that a V1/V2/V3 on-disk store migrates cleanly through the plan with `SchemaV5` declared but the
  container opened at V4 (no test exists; the code's own header says the stage is "not yet exercised by a real
  store migration").
- **C-8 item 4:** the 495/824 uncited-literal count is a same-line/previous-line heuristic; header-block
  citations would lower it.
- **H-9:** whether tests already cover the two re-entrancy guards named there.
- *perf-audit* finding 2's "tab root survives tab switches" premise, as that audit itself flagged.

## Handed to another slice (one line each)

- Engine/Screen Time: the earn-back lock's 30 s `Timer.publish` (`FitnessConsequenceService.swift:135`) does not
  run while suspended; whether `reconcile()` restarts polling after a kill is that slice's state-machine question.
- Engine/Screen Time: `sessionIsActive` is written before `sessionScheduledEnd` (`SessionService.swift:367` vs
  `:384`, synchronous); a kill in between leaves flag-true/no-end, which `reconcile()` reads as idle over a live
  shield. Negligible window; noting the order.
- Engine: the BG-refresh handler can start a consequenced session (`TitheApp.swift:403-406`) — ordering is
  documented; the expiration-vs-adoption race is theirs.
- Money/security: `KeychainService.save` is delete-then-add (`:47-63`) — a failed add after a successful delete
  loses the only copy; `SecItemUpdate`-first is the safer shape.
- Money/security: `KeychainService.load` folds every `OSStatus` into nil (`:75-80`) — feeds C-3, and any
  money-path read that treats nil as "not linked".
- Error handling: HealthKit query errors are dropped to `0` (`HealthKitService.swift:398-409,522-533`).
- Performance: `AppGroup.defaults` computed property (C-12) and the four-decode Home refresh (C-12) are small;
  the eager `SessionStore` decode and Home re-render are *perf-audit* 2/3.
- Testing/observability: no test opens a real store through `TitheMigrationPlan` (C-7); no structured log
  fires when a cover binding is true but nothing presents (C-6 is invisible in the field today).
