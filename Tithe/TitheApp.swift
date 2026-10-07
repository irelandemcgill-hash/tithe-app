import SwiftUI
import SwiftData
import FamilyControls
import FirebaseCore
import FirebaseCrashlytics
#if DEBUG
import FirebaseAuth
import FirebaseFirestore
#endif
import BackgroundTasks
import os

@main
struct TitheApp: App {
    @StateObject private var onboardingState: OnboardingState
    @StateObject private var authService: AuthService
    @StateObject private var bankService: BankConnectionService
    @StateObject private var healthKitService = HealthKitService()
    @StateObject private var focusAuthService = FocusAuthorizationService()
    @State private var protectedDataAvailable = UIApplication.shared.isProtectedDataAvailable
    @Environment(\.scenePhase) private var scenePhase

    // ConsequenceService, FitnessConsequenceService, and SessionService are initialized together
    // so they can be injected and cross-observe each other at construction time.
    @StateObject private var subscriptionService = SubscriptionService()
    // Built in `init()` like its siblings, no longer at the property (ruling B-8): the background
    // refresh handler registered in `init()` must be able to capture it, and a process iOS launches
    // in the BACKGROUND may never appear a scene for `.onAppear` to wire anything in.
    @StateObject private var scheduleService: ScheduleService
    @StateObject private var calendarService: CalendarService
    @StateObject private var consequenceService: ConsequenceService
    @StateObject private var donationService: DonationService
    @StateObject private var fitnessConsequenceService: FitnessConsequenceService
    @StateObject private var settlementService: SettlementService
    @StateObject private var sessionService: SessionService
    @StateObject private var communityService: CommunityService
    @StateObject private var auditService: AuditService
    @StateObject private var habitsService: HabitsService

    /// The one `ForeignShieldService` (F-26). Not a `@StateObject`: it publishes nothing and holds
    /// no state of its own — every fact it reads lives in the App Group and the shared
    /// `ManagedSettingsStore` — so a `let` built once in `init()` is the whole of it.
    private let foreignShield: ForeignShieldService

    @State private var selectedTab: Int = 0
    @State private var showAuditCheckIn = false
    @State private var auditCheckInTrigger: AuditService.CheckInTrigger = .thirtyDays

    /// Splash handoff (flow board "Tithe Splash"): the crossfade collapses to
    /// a cut under Reduce Motion, mirroring the comp's reduced-motion opt-out.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// True while SplashView covers the root Group. Starts true — the splash
    /// is the first frame — and flips exactly once, when `bootIsReady`.
    @State private var splashVisible = true

    /// The auth-restore watchdog: flips true `SplashHandoff.authRestoreCeiling`
    /// after the splash mounts, releasing `bootIsReady` even if the Firebase
    /// auth-state callback never answers (see SplashHandoff's doc — the wait
    /// is deliberately fail-OPEN, landing on Gate 2's sign-in).
    @State private var authWaitExpired = false

    let container: ModelContainer

    /// How the store above was opened. Read by `body`: `.ephemeral` blocks the
    /// member out of every surface, because nothing written would survive.
    let storeOutcome: StoreLoadOutcome

    /// One-time "some history didn't open" notice. Seeded on appear from the
    /// persisted flag rather than from `storeOutcome`, because the launch AFTER
    /// a recovery reports `.normal` — a member who quit before dismissing must
    /// still be told.
    @State private var showStoreRecoveredNotice = false

    /// Armed when `SessionService.reapplyShields()` could not restore app blocking
    /// and ended the session rather than running it unprotected. Read from the
    /// App Group flag on the resulting phase change.
    @State private var showShieldRestoreFailedNotice = false

    init() {
        // Firebase must be configured before any Firebase usage.
        // Called here — before ModelContainer, before any service init.
        FirebaseApp.configure()
        #if DEBUG
        // Plan 2026-09-28-email-sign-in, Task 6. The QA walk of the email path runs against
        // the Firebase Local Emulator Suite so no real account, address or password is ever
        // created or typed. DEBUG only, and only when the launch argument is present, so an
        // ordinary Debug run still talks to the project.
        if CommandLine.arguments.contains("-titheEmulators") {
            Auth.auth().useEmulator(withHost: "127.0.0.1", port: 9099)
            Firestore.firestore().useEmulator(withHost: "127.0.0.1", port: 8080)
        }
        #endif

        // Crashlytics — disabled in DEBUG to avoid polluting reports during development.
        #if DEBUG
        Crashlytics.crashlytics().setCrashlyticsCollectionEnabled(false)
        #endif

        // Register UserDefaults defaults that ship as opt-out. register(defaults:)
        // only seeds keys that have never been written, so this is safe to call
        // on every launch and never overrides an existing user preference.
        UserDefaults.standard.register(defaults: [
            AudioPreferenceKeys.enabled: true,
            HapticPreferenceKeys.enabled: true
        ])

        // SwiftData. `ModelContainerLoader` makes the exact same first attempt
        // this used to make inline, and only engages a recovery ladder when it
        // throws. A store that fails to open (TestFlight downgrade, disk
        // corruption, interrupted migration) used to be an instant launch crash
        // whose only remedy was delete-and-reinstall.
        let (loadedContainer, loadOutcome) = ModelContainerLoader.load()
        container = loadedContainer
        storeOutcome = loadOutcome

        let bankSvc = BankConnectionService()
        _bankService = StateObject(wrappedValue: bankSvc)

        let authSvc = AuthService()
        authSvc.configure(modelContext: container.mainContext)
        _authService = StateObject(wrappedValue: authSvc)

        let onboardingSvc = OnboardingState()
        #if !DEBUG
        // Onboarding funnel telemetry (2026-08-29 failure-states-and-funnel
        // plan, Task 5) — extends ConsequenceTelemetry's shipped pattern
        // (flat best-effort counter fields on the member's own Firestore
        // user doc, no PII) into the onboarding funnel. DEBUG builds — and
        // therefore every unit test AND every SwiftUI preview, both of
        // which compile DEBUG — inject NOTHING: `onScreenTransition` stays
        // nil there, so OnboardingFunnelTests' ~1114-test suite and any
        // preview never attempt a live Firestore write. Release (TestFlight
        // + App Store) is the only channel that mirrors this telemetry.
        //
        // No [weak] capture: the closure captures ONLY `beatClock`, a
        // brand-new object created right here that holds no reference back
        // to `onboardingSvc` (or to `self`) — there is no cycle for a weak
        // capture to break. `beatClock` must in fact be captured STRONGLY:
        // it is the sole owner of the previous-transition timestamp the
        // dwell calculation needs across calls, and nothing else in the app
        // retains it — a weak capture here would let it deallocate the
        // moment `init()` returns, silently zeroing every dwell for the
        // rest of the launch.
        let beatClock = OnboardingFunnelTelemetry.Clock()
        onboardingSvc.onScreenTransition = { [beatClock] _, to, _ in
            // FD-124(g), 2026-09-20. The pre-sign-in funnel's only field trace. The beat NAME is the
            // funnel's own non-personal key (`OnboardingFunnelTelemetry.beatKey`,
            // `ConsequenceTelemetry.swift:321-323`); the member's path, which this closure also
            // receives, is deliberately NOT logged.
            TitheLog.general.notice("onboarding beat: \(OnboardingFunnelTelemetry.beatKey(to), privacy: .public)")
            OnboardingFunnelTelemetry.recordBeat(to: to, dwell: beatClock.dwellSeconds())
        }
        #endif
        _onboardingState = StateObject(wrappedValue: onboardingSvc)

        let healthKitSvc = HealthKitService()
        let donationSvc = DonationService()
        let savingsSvc = SavingsConsequenceService()

        // ONE ConsequenceStore for all three consequence-writing services
        // (2026-07 audit hardening). The store is stateless today, so separate
        // instances happen to be safe — but a single injected instance means a
        // future cache or lock inside the store protects every writer instead
        // of silently fragmenting.
        let consequenceStore = ConsequenceStore()

        let fitnessConsequenceSvc = FitnessConsequenceService(
            healthKitService: healthKitSvc,
            consequenceStore: consequenceStore
        )
        // Model context enables the Attention Ledger's per-redirect fitness
        // delta stamps (fitnessAtRedirectStart/fitnessAtUnlock). Never
        // load-bearing: the consequence flow is unchanged when absent.
        fitnessConsequenceSvc.configure(modelContext: container.mainContext)

        // Wire fitness dispatch closure into ConsequenceService
        let consequenceSvc = ConsequenceService(
            consequenceStore: consequenceStore,
            linkedAccountStore: LinkedAccountStore(),
            savingsService: savingsSvc,
            donationService: donationSvc,
            onTriggerFitness: { [weak fitnessConsequenceSvc] goal, scheduledEnd in
                guard let goal = goal else { return }
                await fitnessConsequenceSvc?.startGoalPolling(
                    goal: goal,
                    scheduledEnd: scheduledEnd,
                    method: .wellbeing
                )
            }
        )
        let sessionSvc = SessionService(
            store: SessionStore(),
            notificationService: NotificationService.shared,
            consequenceService: consequenceSvc
        )

        _healthKitService = StateObject(wrappedValue: healthKitSvc)
        _donationService = StateObject(wrappedValue: donationSvc)
        _fitnessConsequenceService = StateObject(wrappedValue: fitnessConsequenceSvc)
        _consequenceService = StateObject(wrappedValue: consequenceSvc)
        _sessionService = StateObject(wrappedValue: sessionSvc)

        // SettlementService shares the donation rail (donationSvc) with
        // ConsequenceService. They split responsibilities by trigger:
        // ConsequenceService for fresh session-driven consequences,
        // SettlementService for ledger-driven fulfillment of owed obligations.
        // They share the App Group state (settlingRecordId + awaitingDonation
        // timestamps), so the deep-link return path in ConsequenceService can
        // route to settlement. Under Ruling H the savings rail is the witness,
        // not a transfer — SettlementService takes no savings service.
        let settlementSvc = SettlementService(
            consequenceStore: consequenceStore,
            donationService: donationSvc
        )
        _settlementService = StateObject(wrappedValue: settlementSvc)
        // Step 3, B3 fix round (minor): start the reachability reader at launch, so its first path
        // has arrived long before E4 first appears (it starts optimistic, online).
        _ = ReachabilityMonitor.shared

        let calSvc = CalendarService()
        calSvc.configure(sessionService: sessionSvc)
        _calendarService = StateObject(wrappedValue: calSvc)

        // SCHEDULES. Both of this service's injected questions are answered HERE, in `init()`,
        // rather than in `.onAppear` (ruling B-8). `.onAppear` runs when a scene appears, and a
        // process iOS launches in the background to run the refresh task below may never appear
        // one — so wiring there would leave the background path holding both defaults, and the
        // defaults are the refusing ones by design. `init()` is the only place that is true for
        // every launch, and it is where `sessionSvc` exists.
        //
        // Both closures capture the engine WEAKLY and answer conservatively when it is gone:
        // "a session holds the shields" (keep), and "no, do not start" (adopt nothing). Unknown is
        // never the permissive answer on either side.
        let scheduleSvc = ScheduleService()

        // Ruling R-SH6 (shield-way-out). `ScheduleService.unregister` lifts a shield only when no
        // live session holds it, and the `tithe.session.isActive` flag alone does not answer that
        // (the Fitness earn-back lock holds shields with the flag false). The closure defaults to
        // "a session holds them" — unwired KEEPS — so this is the one assignment that lets the
        // F-26 lift ever fire. *(Moved here from `.onAppear` 2026-09-18 under ruling B-8; the
        // body is unchanged.)*
        scheduleSvc.liveSessionHoldsShields = { [weak sessionSvc] in
            // `SessionService` is @MainActor; every `unregister` call site is on the main thread
            // (ScheduleListView's toggle and delete, and `reRegisterAll` from `.onAppear` and the
            // scene-active handler). A released service is unknown, and unknown holds.
            MainActor.assumeIsolated {
                sessionSvc.map { ShieldOrphanPolicy.phaseHoldsShields($0.phase) } ?? true
            }
        }

        // FD-119: a scheduled block IS a session, on the member's STANDING terms. This closure is
        // the whole of adoption's reach into the engine, and it is deliberately one statement:
        // `startSession` — the same chokepoint the dashboard, the presets, the watch and the
        // calendar all funnel through, whose own `canStartSession` refuses while any session
        // lifecycle is in progress and while an obligation is outstanding (ruling B-10 (1), (3)).
        // `TitheApp` adds no gate of its own; a second gate here would be a copy of that judgement
        // that could drift from it. DATED 2026-10-01: one gate, for a stored path that is coming
        // soon (register section T addendum 55); see the closure.
        //
        // It passes a duration and a selection and NOTHING ELSE: the engine writes the member's
        // standing method and amount itself, so adoption never decides what an early exit costs.
        // Never `startSessionWithoutShields` — a scheduled block carries a real consequence, and
        // that entry point would run one with no app blocked.
        //
        // `MainActor.assumeIsolated` for the same reason as the closure above: the only caller is
        // `ScheduleService.ingest`, which is `@MainActor`, so this body only ever runs on the main
        // actor — but the stored closure's type cannot say so.
        scheduleSvc.startScheduledSession = { [weak sessionSvc] minutes, selection in
            MainActor.assumeIsolated {
                // DATED 2026-10-01 (register section T addendum 55): the one gate TitheApp adds here,
                // and it is not the engine's judgement copied: a block adopted on a stored path that
                // is coming soon would run the gift path at an early exit. It starts nothing, and the
                // block is not marked consumed (`ScheduleService.ingest`'s refusal arm), so it is
                // offered again once the member has chosen a live path in the app.
                guard LaunchAvailability.storedMethodMayStartAnHour() else {
                    TitheLog.schedule.notice("Scheduled start refused: the stored path is coming soon")
                    return false
                }
                return sessionSvc?.startSession(durationMinutes: minutes,
                                                activitySelection: selection,
                                                source: .scheduled) ?? false
            }
        }
        _scheduleService = StateObject(wrappedValue: scheduleSvc)

        foreignShield = ForeignShieldService()

        // Kill-switch mirror: fetch the launch flags once at start so
        // onboarding offers (or withholds) the savings path per the server.
        Task { @MainActor in
            await LaunchConfigService.shared.refresh()
            // FD-124(g), 2026-09-20. The ONE fetched value that changes what onboarding offers,
            // recorded from the CALL SITE — `LaunchConfigService.swift` is read-only under the
            // money-path gate and logs only its failure arm (`:83`).
            // LIMIT, stated because the log itself cannot: `savingsEnabled(from:)` (`:49-53`) maps
            // an absent flag, a wrong type and a malformed payload all to `false`, so `false` here
            // means "not enabled", never "the server said no". See Decision 4.
            TitheLog.general.notice("launchConfig fetched: savingsEnabled=\(LaunchConfigService.shared.savingsEnabled, privacy: .public)")
        }

        // Editorial imagery slots (founder ruling R9). `prime()` resolves every
        // MOUNTED slot (today: `welcomeBackdrop` on the welcome surface) from
        // disk cache, falling back to the bundled default, with no network — so
        // there is an image before the first paint asks for one. Registered but
        // unmounted slots (`homeHero`, until Slice B mounts it) cost nothing here.
        // `refresh()` then reads the rotation manifest. Both are off the first
        // paint's path by construction: neither is awaited, and the component
        // renders the ground until a resolution lands.
        Task {
            await ImageryService.shared.prime()
            await ImageryService.shared.refresh()
        }

        // Watch bridge (TitheWatch target): the phone stays the sole session
        // authority — the watch mirrors state and may REQUEST a start, which
        // lands here. A remote start requires a persisted FamilyActivitySelection
        // and nothing else will do: only real tokens can raise shields.
        //
        // Build 27 (audit P0-1) removed a saved-app-NAMES fallback here. Names are
        // display strings, so that branch started a fully-consequenced session with
        // no shields, no monitoring, and no `sessionIsActive` — and it was the
        // branch taken after every completed session, because `clearActiveSession`
        // deletes `blockedAppsData`. Wrist starts ran a real clock against a real
        // stake with zero apps blocked. Refusing is the only safe answer: the watch's
        // Begin is disabled in this state via `canStartRemotely`, which now agrees.
        WatchSessionBridge.shared.activate()
        WatchSessionBridge.shared.onStartRequest = { [weak sessionSvc] minutes in
            guard let sessionSvc else { return }
            // The watch bypasses the UI, so it also bypasses the `.ephemeral`
            // gate in `body`. Refuse remote starts in that state: the phone is
            // showing StoreUnavailableView, and a session begun from the wrist
            // would carry a real consequence against a store that cannot
            // reliably record it. Inert in every other outcome.
            //
            // `WatchSessionBridge.canStartRemotely` has no visibility into this —
            // `loadOutcome` is a launch-scoped local, not App Group state — so
            // Begin can be lit on the watch face while this refuses. That gap is
            // intentional (see canStartRemotely's doc comment); this guard is the
            // sole backstop for it, which is why it logs rather than failing silently.
            guard loadOutcome != .ephemeral else {
                TitheLog.session.error("Watch start refused — store unavailable (.ephemeral); a session begun here could not reliably record its consequence")
                return
            }
            guard let selection = BlockedApps.persistedSelection else {
                TitheLog.session.error("Watch start refused — no persisted app selection; a session without shields must never carry a consequence")
                return
            }
            // Register section T addendum 55: no hour begins on a stored path that is coming soon.
            // `canStartRemotely` dims Begin for the same reason; this is the backstop for a stale
            // watch context.
            guard LaunchAvailability.storedMethodMayStartAnHour() else {
                TitheLog.session.error("Watch start refused: the stored path is coming soon")
                return
            }
            sessionSvc.startSession(durationMinutes: minutes, activitySelection: selection)
        }

        // Wire CommunityService into SessionService so session events
        // can trigger Firestore writes for community stats (matching CalendarService pattern).
        let communitySvc = CommunityService()
        // Model context lets the service read the local UserProfile for the
        // communityOptIn gate — presence writes are refused without opt-in.
        communitySvc.configure(modelContext: container.mainContext)
        sessionSvc.communityService = communitySvc
        // Lets a wellbeing session start from the member's ACTUAL progress today
        // rather than from zero — the shield and the carry-forward deficit both read
        // that value (audit P1).
        sessionSvc.healthKitService = healthKitSvc
        // Step 3, M2 (founder conversion, register section T addendum 45): carrying forward from
        // earn back stops its polling loop first.
        sessionSvc.stopFitnessEarnBack = { [weak fitnessConsequenceSvc] in fitnessConsequenceSvc?.stopPolling() }
        // Her handoff (register addendum 56, P-176): E7 says "Reading your steps." until the
        // poller's first read after a restore. The published progress is read, never edited.
        EarnBackFirstRead.shared.observe(reads: fitnessConsequenceSvc.$currentProgress)
        // Step 3, M4 (founder conversion, register section T addendum 45): after iOS ends the app,
        // `reconcile()` restores earn back and resumes its poller here, not through
        // `ConsequenceService.trigger` (its dedup key would block it).
        sessionSvc.resumeFitnessEarnBack = { [weak fitnessConsequenceSvc] goal, scheduledEnd in
            EarnBackFirstRead.shared.restoreBegan()
            Task { @MainActor in
                await fitnessConsequenceSvc?.resumeGoalPolling(goal: goal, scheduledEnd: scheduledEnd, method: .wellbeing)
            }
        }
        _communityService = StateObject(wrappedValue: communitySvc)

        let auditSvc = AuditService()
        auditSvc.configure(modelContext: container.mainContext)
        _auditService = StateObject(wrappedValue: auditSvc)

        // Worthy Habits value-type register (worthy-habits plan, Task 2). Model
        // context lets the service read/write SchemaV3.WorthyHabit/
        // HabitCompletion and (once wired past Task 2) the habitsBound
        // preference. Attestation-only — see HabitsService.swift's own header.
        let habitsSvc = HabitsService()
        habitsSvc.configure(modelContext: container.mainContext)
        _habitsService = StateObject(wrappedValue: habitsSvc)

        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: CalendarService.rescanTaskIdentifier,
            using: nil
        ) { task in
            // One-shot completion guard: the expiration handler and the work
            // task can both reach setTaskCompleted — whoever arrives second
            // must be a no-op, or BGTaskScheduler raises a double-completion.
            // The expiration handler is installed BEFORE the work is
            // dispatched so a task that expires immediately is still handled.
            let completionLock = OSAllocatedUnfairLock(initialState: false)
            let completeOnce: (Bool) -> Void = { success in
                let shouldComplete = completionLock.withLock { alreadyCompleted -> Bool in
                    guard !alreadyCompleted else { return false }
                    alreadyCompleted = true
                    return true
                }
                if shouldComplete { task.setTaskCompleted(success: success) }
            }
            task.expirationHandler = { completeOnce(false) }
            Task { @MainActor in
                // Re-chain the next rescan first — the 15-minute cadence must
                // survive even if this pass is cut short by expiration. It keeps that place
                // (ruling B-13, fix round 1) because it EARNS it: `scheduleNextRescan` only builds
                // a `BGAppRefreshTaskRequest` and submits it. It starts nothing, reads no session
                // state, and nothing below can change what it submits — so putting the pass's
                // riskier work above it would buy nothing and could cost the whole chain. A wake
                // that never re-chains is a wake that never happens again.
                calSvc.scheduleNextRescan()

                // THEN RECONCILE, above everything that can ADOPT (ruling B-7). This pass can start
                // a session with money attached to it, and the engine's start gate reads the PHASE
                // — but a process iOS launched in the BACKGROUND has `phase == .idle` and has
                // reconciled nothing, while a session may be persisted as running. Without this
                // line the gate answers "idle, go ahead" over a live session. That was already true
                // of the calendar rescan below, which has run this path unreconciled since it
                // shipped (logged as F-27); the same statement closes it for both. Calling the
                // engine's own public method is not editing it — it is the order `.onAppear` and
                // the scene-active handler have always used.
                sessionSvc.reconcile()

                // FD-119 adoption, before the calendar's. Either read failing means we do not know
                // whether the member paid to leave inside a block that is running right now, and a
                // consequenced session is never started on an unknown — so a throw from either
                // fetch adopts NOTHING this pass (ruling B-9) and leaves the calendar path below
                // untouched.
                do {
                    let refreshSchedules = try loadedContainer.mainContext.fetch(FetchDescriptor<SchemaV4.FocusSchedule>())
                    scheduleSvc.ingest(schedules: refreshSchedules,
                                       lastEarlyExit: try EarlyExitLookup.mostRecent(in: loadedContainer.mainContext))
                } catch {
                    TitheLog.schedule.error("Background refresh adopted no scheduled block — the schedule or early-exit read failed, and an unknown paid exit must never be re-shielded: \(error)")
                }

                await calSvc.rescanIfEnabled()
                completeOnce(true)
            }
        }
    }

    /// Whether the boot gates have resolved far enough to show the real root.
    /// The decision itself is pure (`SplashHandoff.isReady`, table-tested);
    /// this just feeds it the three live inputs. Store and onboarding resolve
    /// synchronously in `init()`; the auth restore is the one genuinely async
    /// gate, and only matters once onboarding is behind the member.
    private var bootIsReady: Bool {
        SplashHandoff.isReady(
            storeIsEphemeral: storeOutcome == .ephemeral,
            onboardingComplete: onboardingState.isOnboardingComplete,
            authRestored: authService.hasRestoredInitialAuth,
            authWaitExpired: authWaitExpired
        )
    }

    private func handleUniversalLink(_ url: URL) {
        let components = url.pathComponents

        // Plaid OAuth redirect: https://app.takeyourtithe.com/oauth?oauth_state_id=...
        if components.count >= 2, components[1] == "oauth" {
            bankService.continueFromOAuth(url: url)
            return
        }

        // Invite link: https://app.takeyourtithe.com/invite/{token}
        guard components.count >= 3,
              components[1] == "invite" else { return }
        let token = components[2]

        // V1: community is a coming-soon state, so invite tokens are stored
        // for deferred resolution at the V2 cutover — never resolved now, for
        // any user. The token write is idempotent and survives sign-in.
        UserDefaults.standard.set(token, forKey: "tithe.pendingInviteToken")
    }

    /// Wiring only. Both halves of the deep-link seam live in testable types:
    /// `DeepLinkRoute` decides WHICH handler, `DeepLinkDispatcher` performs the
    /// forwarding — and the dispatcher holds closures, not services, so the
    /// audit P0-2 gate (`where consequenceService.consequencePhase ==
    /// .awaitingDonation`) has no state to read and does not compile there.
    /// Both are pinned by DeepLinkRouterSeamTests.
    ///
    /// P0-2, for context: the donation route used to be gated on
    /// `consequencePhase == .awaitingDonation`, which ONLY `triggerCharity`
    /// ever sets. Settlements are driven by SettlementService, which cannot set
    /// that phase — it is `private(set)` on ConsequenceService — so every ledger
    /// fulfilment took the else branch, ConsequenceService's settlement handler
    /// never ran, `markingSettled` was never called, and the member paid
    /// Every.org while the record stayed `.owed` and the ledger invited them to
    /// pay again. ConsequenceService already routes correctly on its own:
    /// settlement branch first (keyed on `settlingRecordId`), fresh-consequence
    /// branch second, forwarding to DonationService in every case. The phase
    /// enum has no business gating the money-critical path.
    ///
    /// Constructed per call rather than stored: the closures capture
    /// `@StateObject`-owned services, which are not safe to touch from the
    /// `App`'s initializer. The type is a struct of three closures, so this is
    /// not a meaningful allocation, and nothing outlives the call.
    private func handleDeepLink(_ url: URL) {
        DeepLinkDispatcher(
            onDonationComplete: consequenceService.handleDonationComplete,
            onDonationExit: consequenceService.handleDonationExit,
            onPlaidOAuth: bankService.continueFromOAuth(url:)
        ).dispatch(url)
    }

    private var isConsequenceConfirmed: Bool {
        if case .confirmed = consequenceService.consequencePhase { return true }
        return false
    }

    /// The confirmed outcome cover 5 renders; `.completed` under the DEBUG capture seed
    /// (`-titheSeedSession conseqConfirm`, plan 5 ruling L12), which forces the cover without
    /// touching `ConsequenceService`.
    private var confirmedOutcome: ConsequenceOutcome {
        if case .confirmed(let outcome) = consequenceService.consequencePhase { return outcome }
        return .completed
    }

    private var seededConsequenceConfirm: Bool {
        #if DEBUG
        return SessionSeed.forcesConsequenceConfirm(arguments: ProcessInfo.processInfo.arguments)
        #else
        return false
        #endif
    }

    /// Content for the ONE unified exit-chain `fullScreenCover` (core-loop-
    /// rebuild Task 9, spec §5) — switches on phase so commitUnlock /
    /// earlyExitPending / earlyExitConfirm swap IN PLACE while the same
    /// cover stays presented (no dismiss/re-present flicker crossing gates),
    /// mirroring `SessionPhase.isExitChainGate`'s own predicate. Exhaustive
    /// (no `default:`) for the same reason that property is: every other
    /// phase is unreachable here (the cover only presents while
    /// `isExitChainGate` is true), but a future `SessionPhase` case is
    /// reviewed against this switch explicitly rather than silently falling
    /// through to an empty screen. Environment objects match exactly what
    /// each screen's own former standalone cover injected.
    @ViewBuilder
    private var exitChainCover: some View {
        #if REDESIGN_ENABLED
        // Part 2 plan 5 (rulings L1, L2, L7): the three redesign gates over the same phases, each
        // closure the call the shipped gate at this cover makes. The money gate is a pass-through.
        switch sessionService.phase {
        case .earlyExitUnlock:
            RedesignExitChain.unlock(sessionService: sessionService)
        case .earlyExitPending:
            RedesignExitChain.pending(sessionService: sessionService)
        case .earlyExitConfirm:
            RedesignExitChain.confirm(sessionService: sessionService, onboardingState: onboardingState)
        case .idle, .setup, .active, .earlyExit, .fitnessExitDecision, .completed,
             .fitnessConsequenceActive, .fitnessConsequenceCompleted, .fitnessConsequenceExpired:
            EmptyView()
        }
        #else
        switch sessionService.phase {
        case .earlyExitUnlock:
            CommitUnlockView()
                .environmentObject(sessionService)
        case .earlyExitPending:
            EarlyExitDecisionView()
                .environmentObject(sessionService)
                .environmentObject(onboardingState)
                .environmentObject(focusAuthService)
        case .earlyExitConfirm:
            ExitConfirmView()
                .environmentObject(sessionService)
                .environmentObject(onboardingState)
        case .idle, .setup, .active, .earlyExit, .fitnessExitDecision, .completed,
             .fitnessConsequenceActive, .fitnessConsequenceCompleted, .fitnessConsequenceExpired:
            EmptyView()
        }
        #endif
    }

    /// DEBUG only: when driving a session phase via env (core-loop screen
    /// verification), bypass the auth + trial gates so the Dashboard can host the
    /// session cover. Always false in release. Removed by the ios-clean pass.
    private var debugSessionPhaseActive: Bool {
        #if DEBUG
        // TITHE_OBLIGATION_STATE joins TITHE_SESSION_PHASE (Slice 5): both
        // seed real records/state for framebuffer capture; both bypass the
        // sign-in gate the same way. DEBUG-only via the surrounding #if.
        // Obligation plan Task 2: `-titheSeedObligation` (a launch ARGUMENT, not an environment
        // variable — `HomeSeed`'s own convention, not `TITHE_OBLIGATION_STATE`'s) joins the same
        // bypass for the same reason: it seeds real records/accounts for a capture through the
        // real Home push, and needs the same sign-in-gate bypass those two already get.
        return ProcessInfo.processInfo.environment["TITHE_SESSION_PHASE"] != nil
            || ProcessInfo.processInfo.environment["TITHE_OBLIGATION_STATE"] != nil
            || ObligationSeed.node(arguments: ProcessInfo.processInfo.arguments) != nil
            // Apple token revocation fix round (2026-09-30): `-titheSeedSettingsDelete` captures
            // Settings' deletion states with no signed-in user, so it needs the same bypass.
            || SettingsSeed.node(arguments: ProcessInfo.processInfo.arguments) != nil
        #else
        return false
        #endif
    }

    /// The normal four-gate boot chain -- store availability, onboarding, auth,
    /// paywall, then the five-tab shell. Extracted unchanged from the pre-redesign
    /// `body` (same gates, same order, same modifiers) so the `#if DEBUG`
    /// `-titheScreen` router branch in `body` below can sit as a sibling to this
    /// property instead of requiring the whole chain to be duplicated once per
    /// build configuration.
    @ViewBuilder
    private var gatedRootContent: some View {
        if storeOutcome == .ephemeral {
            // Gate 0: no local store could be opened OR created, so the
            // container is in-memory and nothing persists. This sits
            // ahead of onboarding, auth and the paywall deliberately:
            // Tithe is a money app, and a session run against a store
            // that cannot record it can still fire a real consequence.
            // Blocking is the only honest state.
            StoreUnavailableView()
        } else if !onboardingState.isOnboardingComplete {
            // Gate 1: Onboarding (sign-in deferred to after app selection; trial paywall after notifications)
            Group {
                #if REDESIGN_ENABLED
                RedesignOnboardingContainerView()
                #else
                OnboardingContainerView()
                #endif
            }
                .environmentObject(onboardingState)
                .environmentObject(authService)
                .environmentObject(bankService)
                .environmentObject(donationService)
                .environmentObject(sessionService)
                .environmentObject(focusAuthService)
                .environmentObject(subscriptionService)
                .environmentObject(healthKitService)
                .environmentObject(auditService)
                .environmentObject(scheduleService)
        } else if authService.currentUser == nil && !debugSessionPhaseActive {
            // Gate 2: Auth safety net — catches returning users who signed out post-onboarding
            SignInView()
                .environmentObject(authService)
        } else if subscriptionService.hasResolvedEntitlements && !subscriptionService.isSubscribed && sessionService.phase == .idle && !debugSessionPhaseActive {
            // Gate 3: No entitlement — hard paywall for anyone past onboarding
            // who is neither subscribed nor in trial.
            //
            // Was `trialExpired && !isSubscribed`, which failed OPEN: `trialExpired`
            // requires `trialStartDate`, and that key is written ONLY on a successful
            // purchase (see SubscriptionService), so a member who never bought could
            // never trip it. The gate held solely because Screen13_Paywall ships no
            // skip button — one dismiss control away from free access to a paid app.
            // Now it asks the question directly: is there an entitlement?
            //
            // `hasResolvedEntitlements` is what makes failing closed safe — see its
            // doc comment. Without it this would paywall real subscribers on every
            // cold launch until StoreKit answered. A trial member is entitled
            // (`isSubscribed == true` during trial), so trials pass untouched; that
            // also holds on iOS 17.0/17.1, where `isInTrial` is undetectable and
            // testing it instead would have locked trial members out.
            //
            // Deferred while a session is in progress to avoid yanking user mid-focus.
            PaywallView()
                .environmentObject(subscriptionService)
        } else {
            // Gate 4: Authenticated + entitled — the five-tab shell.
            //
            // CHROME, not content: the bar's surface, hairline, item
            // colors and label type come from `TitheTabsTheme`, installed
            // as a `UITabBarAppearance` in `init()`. Slice A restyles no
            // tab-root layout — those are Slices B–F — but the change is
            // NOT fully contained to the bar: `.tint` below propagates
            // through the environment to every descendant (see its
            // comment for the two known off-bar effects).
            //
            // The TabView itself lives in `TitheTabShell` (review C1,
            // 2026-08-12): symbols, R10b conditional titles, tags, and
            // the writer that carries the five VoiceOver names onto the
            // live `UITabBarItem`s — extracted so the accessibility pin
            // in `TabShellAccessibilityTests` hosts the REAL shell.
            // This call site supplies only the five tab roots and the
            // app-level wiring below.
            TitheTabShell(selectedTab: $selectedTab) {
                // Home (Slice B, Task B3): HomeView renders the §8.21
                // resolver's answer — DashboardView retired with it.
                NavigationStack {
                    HomeView(healthKit: healthKitService)
                }
            } schedule: {
                // Schedule tab (designer boards, Schedule Active) —
                // month-view home; ScheduleListView remains the
                // secondary list surface reachable from settings.
                //
                // `isStoreUnreadable` is the §19.2 register's real
                // signal. The `.ephemeral` gate above currently blocks
                // this TabView from ever rendering in that outcome, so
                // the expression is always false when reached — wired
                // anyway so the tab stays truthful if that gate is
                // ever relaxed, rather than silently reading "empty"
                // off a store that never opened.
                NavigationStack {
                    // Other tabs plan (2026-09-13), Task 2 (ruling T1 / R-f). Under the flag the
                    // tab root's CONTENT swaps for the Phase 8 node's container, INSIDE this same
                    // NavigationStack and inside the shipped shell — the bar, the stack and the
                    // gates are untouched, exactly as cover 1 and Home did it.
                    #if REDESIGN_ENABLED
                    RedesignScheduleTab(isStoreUnreadable: storeOutcome == .ephemeral)
                    #else
                    ScheduleMonthView(isStoreUnreadable: storeOutcome == .ephemeral)
                    #endif
                }
            } clarity: {
                // Clarity tab (boards: Clarity home) — audit entry,
                // goals, patterns.
                NavigationStack {
                    // Ruling T5 / R-f: the redesign container takes the shell's own selection
                    // binding, because `clarEmpty`'s "Start reclaiming" is a CROSS-TAB start —
                    // the setup flow lives on Home.
                    #if REDESIGN_ENABLED
                    RedesignClarityTab(selectedTab: $selectedTab)
                    #else
                    ClarityHomeView()
                    #endif
                }
            } community: {
                // Community light V1 (Decision #17, founder GO 2026-07-15):
                // the tab hosts the Tithe-authored editorial feed — day strip,
                // pieces, aggregate module. It replaces the coming-soon state
                // (task #91). The V2 SOCIAL layer stays parked: CommunityView
                // (friends, invites) never mounts in V1; swapping it in
                // remains the V2 cutover. Invite deep links stay parked below.
                NavigationStack {
                    #if REDESIGN_ENABLED
                    RedesignCommunityTab()
                    #else
                    CommunityFeedView()
                    #endif
                }
            } profile: {
                // Profile tab (boards: Profile main) — the single-scroll
                // settings surface; the Dashboard gear route remains as
                // a secondary entry.
                NavigationStack {
                    SettingsView()
                }
            }
            .task {
                // Invite deep links are PARKED for V1: the token stays in
                // UserDefaults ("tithe.pendingInviteToken") unconsumed, so the
                // V2 cutover can resolve it. Resolving it now would exercise
                // the friends/invite backend behind a coming-soon wall.
            }
            // Final review (Minor 5): the `#if DEBUG` wraps the MODIFIER, not its body. With the
            // condition inside the closure, Release still compiled an empty `.onAppear { }` —
            // the one non-byte-identical Release site this plan introduced. Pinned by
            // `RedesignTabsFlowPinTests.test_theSeedHookIsCompiledOnlyInDebug`.
            #if DEBUG
            .onAppear {
                // Other tabs plan, Task 2 (G22, ruling T9). A `-titheSeedTab <node>` launch opens
                // on the node's OWN tab, so a capture run needs no tap to reach it. Nothing else
                // moves the selection: without the argument this is inert, and in Release the
                // whole modifier is absent.
                // `-titheTab <node>` is the same jump with NO seeding at all — the `-live`
                // capture route, which has to show the shipped bar over real device state.
                if let node = TabSeed.node(arguments: ProcessInfo.processInfo.arguments)
                    ?? TabSeed.liveTabNode(arguments: ProcessInfo.processInfo.arguments) {
                    selectedTab = TabSeed.tabIndex(for: node)
                }
                if TabSeed.opensMethodSwitcher(arguments: ProcessInfo.processInfo.arguments) {
                    selectedTab = TabSeed.profileTabIndex
                }
                // Worthy Habits plan (2026-09-14), Task 2. `-titheSeedHabits <node>` is the same
                // jump for the fifteen habits nodes ("fourteen" until 2026-09-16, fix wave ruling
                // R-4b-9(ii): `habViewShort` joined `HabitsSeed.nodes` on 2026-09-15 under
                // R-4b-6 and this count was not moved with it): every one of them is reached THROUGH the
                // Clarity tab (the card is the card; the flow is a push off it), so the tab is
                // named once here rather than three times in the capture script.
                if HabitsSeed.node(arguments: ProcessInfo.processInfo.arguments) != nil {
                    selectedTab = TabSeed.clarityTabIndex
                }
                // Apple token revocation fix round (2026-09-30): the deletion states live on
                // the Profile tab's Settings.
                if SettingsSeed.node(arguments: ProcessInfo.processInfo.arguments) != nil {
                    selectedTab = TabSeed.profileTabIndex
                }
                // Final review (Minor 6): `clarUnread`'s corrupt-blob teardown is LAUNCH-scoped,
                // not Clarity-tab-scoped — a run that never visits Clarity used to leave the
                // sentinel in place. Byte-matched to the sentinel the seed wrote, so a real
                // ledger is never touched; skipped on the one launch that is seeding that node.
                // `RedesignClarityTab.seedIfNeeded()` keeps its own call (idempotent: the key is
                // already gone by then), so the tab route is unchanged.
                if TabSeed.node(arguments: ProcessInfo.processInfo.arguments) != "clarUnread" {
                    TabSeed.restoreSeededLedgerIfPresent()
                }
            }
            #endif
            // The app-wide tint. It no longer colours the tab bar: since D1 (2026-09-29) the shell's
            // bar is the drawn `TitheTabBar`, which takes its inks from `TitheDark` and never reads the
            // tint. What `.tint` still reaches is every default control under the TabView: TextField
            // carets (the save-preset field in HomeView's save-preset sheet, the friends search field,
            // Community/FriendsListView.swift:114) and system controls with no local tint. It is
            // `tabSelected` (#1E1515 light, full cream #F5F1EA dark). Deliberately unchanged.
            //
            // NOT bar-scoped: `.tint` is an environment value and reaches every descendant of the TabView.
            .tint(TitheTabsTheme.tabSelected)
            .environmentObject(onboardingState)
            .environmentObject(authService)
            .environmentObject(bankService)
            .environmentObject(donationService)
            .environmentObject(sessionService)
            .environmentObject(focusAuthService)
            .environmentObject(consequenceService)
            .environmentObject(fitnessConsequenceService)
            .environmentObject(settlementService)
            .environmentObject(subscriptionService)
            .environmentObject(scheduleService)
            .environmentObject(calendarService)
            .environmentObject(communityService)
            .environmentObject(auditService)
            // Attestation-only habits register (C1 port, mainline). Also supplied to
            // the `#if DEBUG` DebugScreenRouter branch below — the same object, one
            // `@StateObject` — because the redesign is reachable ONLY through that
            // router, and `RedesignHomeContent.boundHabitsCountLabel` is a habits
            // value. Part 1 whole-branch review MEDIUM-2 / controller ruling
            // 2026-09-07; Part 2's Home plan builds `RedesignHomeContent` from this
            // service through that seam.
            .environmentObject(habitsService)
            // Re-authorization modal — highest priority, blocks app when unauthorized
            //
            // Cover 1 (recon §0 / Part 2 plan 1 Task 5). The `#if REDESIGN_ENABLED` branch
            // swaps only the CONTENT of this cover for the redesign's `gateScreenTime` node
            // (`01-cold-start.md`) — the binding, its non-dismissable `set: { _ in }`, and
            // `.interactiveDismissDisabled()` are unchanged and shared by both branches, so the
            // four-cover ceiling and this cover's trigger condition are untouched.
            //
            // Ruling R15: the spec row and `GateScreenTimeScreen.Copy` both give this node's
            // primary CTA as "Open Settings" (not "Restore access" / `requestAuthorization()`,
            // which an earlier draft of this task assumed) — wired to open Settings exactly as
            // this same shipped modal's own Open Settings button does two lines below in the
            // `#else` branch. "Not now" is a no-op: this cover's binding cannot be dismissed
            // (`set: { _ in }`, same as the shipped modal, which has no dismiss control at all),
            // so there is nowhere for "Not now" to return to from an app-level cover. The spec
            // actually models this gate as a Home STATE (`HomeState.shieldFailure`), which is
            // the later Home plan's node to wire — recorded as a divergence in the section
            // report, not resolved here.
            .fullScreenCover(isPresented: Binding(
                // Step 2, D3 (2026-09-29): the gate is no longer every off-state. It presents only
                // for a member who never granted access, one whose access went off while a
                // shielded session ran in the background, or a revoked membership (today's
                // behaviour, unchanged). Every other off-state is H1 on Home, with the tab bar.
                // The rule is `ScreenTimeGate.showsFullScreenGate`, pure and pinned.
                get: { focusAuthService.showsFullScreenGate },
                set: { _ in }
            )) {
                Group {
                    #if REDESIGN_ENABLED
                    // Ruling R22 (final-review wave): a REVOKED member (3-strike membership
                    // suspension) has no redesign surface — `ReAuthorizationModalView`'s own
                    // `revokedNotice` and its re-request path (`focusAuthService.requestAuthorization()`
                    // on the button, `ReAuthorizationModalView.swift:47-53,59-66`) have no redesign
                    // equivalent. The flagged branch keeps the SHIPPED modal for that case and only
                    // swaps in `GateScreenTimeScreen` for the plain unauthorized case; both carry the
                    // same modifiers. Recorded in `.planning/redesign/must-fix-before-c7.md` — the
                    // designer needs to draw a revoked-member variant. The seeded gate capture
                    // (`gateScreenTime`, not-revoked) stays byte-identical: this branch only changes
                    // what renders when `isMembershipRevoked` is true, which that capture never sets.
                    if focusAuthService.isMembershipRevoked {
                        ReAuthorizationModalView()
                            .environmentObject(focusAuthService)
                            .interactiveDismissDisabled()
                    } else {
                        GateScreenTimeScreen(
                            primaryAction: {
                                if let url = URL(string: UIApplication.openSettingsURLString) {
                                    UIApplication.shared.open(url)
                                }
                            },
                            secondaryAction: {} // Ruling R15 — no-op; see the comment above.
                        )
                            .environmentObject(focusAuthService)
                            .interactiveDismissDisabled()
                    }
                    #else
                    ReAuthorizationModalView()
                        .environmentObject(focusAuthService)
                        .interactiveDismissDisabled()
                    #endif
                }
                .titheTypeCeiling()
            }
            // The exit chain — commitUnlock (Gate 1, the new leading
            // gate) / earlyExitPending (Gate 2 — hold-to-confirm) /
            // earlyExitConfirm (Gate 3 — the money gate; "Confirm and
            // step away") — as ONE fullScreenCover, switching content
            // on phase (core-loop-rebuild Task 9, spec §5). This
            // REPLACES what used to be two separate covers (Gate
            // 2/Gate 3 each had their own) — `.earlyExitUnlock` had
            // no cover at all before this task, and giving it a
            // THIRD separate slot would have pushed this file to six
            // chained covers, exactly the count the empirical
            // "sixth chained cover silently never presents" finding
            // below (`donationService`'s cover) already forced onto
            // a background node once. Consolidating the three exit-
            // chain screens into one cover instead frees two of what
            // would have been six chained slots (spec §5) — this
            // file now carries FOUR chained covers, not five.
            //
            // `SessionPhase.isExitChainGate` is the exhaustive
            // predicate this presents on; the switch below is
            // exhaustive too (no `default:`), so a future
            // `SessionPhase` case is reviewed against both sites
            // rather than silently falling through either one.
            // `.fitnessExitDecision` is NOT part of this cover —
            // fitness routes around the money chain entirely and
            // keeps its own cover, unchanged, immediately below.
            .fullScreenCover(isPresented: Binding(
                get: { sessionService.phase.isExitChainGate },
                set: { _ in }
            )) {
                exitChainCover
                    .interactiveDismissDisabled()
                    // VoiceOver fix wave 2026-09-21 (G7; register section T addendum 19): the three
                    // gates swap in place in this one cover. Reads the phase, speaks nothing of its
                    // own, decides nothing.
                    .titheAnnouncesScreenChange(on: sessionService.phase) { sessionService.phase.isExitChainGate }
                    .titheTypeCeiling()
            }
            // Fitness exit decision screen (charity or two-day carry-forward)
            .fullScreenCover(isPresented: Binding(
                get: { sessionService.phase == .fitnessExitDecision },
                set: { _ in }
            )) {
                Group {
                    #if REDESIGN_ENABLED
                    // Step 3, M1 (founder conversion, register section T addendum 45): the board's E6
                    // for every fitness break, first or repeat, discharged or not. The `#else` arm keeps
                    // the shipped `FitnessExitDecisionView`, but both build configurations define
                    // REDESIGN_ENABLED (Debug and Release), so that arm is compiled into no build today.
                    RedesignExitChain.fitnessExit(sessionService: sessionService)
                        .interactiveDismissDisabled()
                    #else
                    FitnessExitDecisionView()
                        .environmentObject(sessionService)
                        .environmentObject(consequenceService)
                        .environmentObject(onboardingState)
                        .interactiveDismissDisabled()
                    #endif
                }
                .titheTypeCeiling()
            }
            // Charity donation hand-off — presents Every.org in-app.
            // Fresh consequences AND ledger settlements both funnel
            // through DonationService.startDonation → .donating; this
            // cover is the single presentation point for both. Live
            // mode only: mock mode resolves itself and must not flash
            // a browser. (Restored by the 2026-07 audit — the
            // presentation was dropped in the early-exit overhaul,
            // leaving live charity flows to time out unresolved.)
            //
            // Hosted on a background node, NOT chained: chaining a
            // cover this far down the TabView's own modifier chain
            // silently never presents (binding evaluates true, no
            // presentation — verified empirically against the prior
            // five-chained-cover count, before core-loop-rebuild Task
            // 9 consolidated the exit chain's two covers into one and
            // brought the chained count down to four — see that
            // cover's own comment above for the arithmetic). A
            // Color.clear background provides a separate, always-
            // installed presentation host, unaffected by how many
            // covers precede it in the chain.
            .background(
                Color.clear
                    .fullScreenCover(isPresented: Binding(
                        get: { donationService.mode == .live && donationService.donationState == .donating },
                        set: { _ in }
                    )) {
                        Group {
                            if let charity = donationService.selectedCharity,
                               let url = donationService.donateURL(charity: charity, amount: donationService.pendingAmount) {
                                SafariView(url: url, onFinished: {
                                    // Safari's Close button without completing =
                                    // exit_url semantics. ConsequenceService
                                    // branches internally: settle cleanup, fresh
                                    // consequence → .owed, otherwise no-op.
                                    consequenceService.handleDonationExit()
                                })
                                .ignoresSafeArea()
                            } else {
                                DonationOpenFailedView {
                                    consequenceService.handleDonationExit()
                                }
                            }
                        }
                        .titheTypeCeiling()
                    }
            )
            // Consequence confirmation — shown after consequence resolves
            .fullScreenCover(isPresented: Binding(
                get: { isConsequenceConfirmed || seededConsequenceConfirm },
                set: { _ in }
            ), onDismiss: {
                // Step 3, B3 fix round (controller ruling): E5's "Give now" is started here, once
                // this cover is gone, so the donation cover (its own background host) is asked to
                // present only then. A no-op unless E5 recorded a gift.
                RedesignConsequenceClaimFlow.startPendingGift(service: settlementService,
                                                              userId: authService.currentUser?.uid ?? "")
            }) {
                Group {
                    #if REDESIGN_ENABLED
                    // Plan 5, ruling L11: the node for a Future `.owed` (witness: the member's transfer is
                    // outstanding) and a cause `.completed`; the shipped view otherwise (FD-38).
                    if let node = RedesignExitChain.consequenceConfirm(outcome: confirmedOutcome, consequenceService: consequenceService,
                                                                        sessionService: sessionService, onboardingState: onboardingState) {
                        // Fix plan A Task 3, fix round 1 (ruling R-3-2, 2026-09-15). The redesign
                        // `conseqConfirm` node is the FIFTH consequence terminal the flag route
                        // renders, and R-I's four arms meant every terminal the flag route draws, not
                        // four literals: under Do-NOT #7 as amended (FD-67) silence after an act is a
                        // defect, and leaving this one quiet while its own fallback below plays the
                        // cue was an asymmetry inside a single cover. Same call as the four arms
                        // (`RedesignTerminalFlow.playArrivalCue`), attached at the MOUNT rather than
                        // inside `RedesignExitChain.consequenceConfirm` so the appearance is owned
                        // where the cover presents it, exactly as the fallback arm below owns its own.
                        // Step 3, Tasks 10 and 11: E4's claim and E5's gift reach the rail through
                        // `RedesignConsequenceClaimFlow`, which reads these two from the environment.
                        node.interactiveDismissDisabled()
                            .environmentObject(settlementService)
                            .environmentObject(authService)
                            .onAppear(perform: RedesignTerminalFlow.playArrivalCue)
                    } else {
                        // Fix plan A (2026-09-15), rows A10 and A11 (rulings A-4, A-5, R-H, R-T).
                        // `autoDismisses: false`: on the flag route this cover is the LAST screen of
                        // the exit, not a receipt after one, so it holds until the member's own
                        // Continue (`ConsequenceConfirmationView.autoDismisses` carries the reasoning).
                        // `.onAppear`: the arrival cue's HAPTIC half only — the view's own
                        // `.onAppear` already plays `AudioService.playConsequenceAcknowledged()`, so
                        // firing `RedesignTerminalFlow.playArrivalCue()` here would sound system 1033
                        // twice on one appearance.
                        ConsequenceConfirmationView(autoDismisses: false)
                            .environmentObject(consequenceService)
                            .environmentObject(sessionService)
                            .onAppear { TitheHaptics.tap() }
                            .interactiveDismissDisabled()
                    }
                    #else
                    ConsequenceConfirmationView()
                        .environmentObject(consequenceService)
                        .environmentObject(sessionService)
                        .interactiveDismissDisabled()
                    #endif
                }
                .titheTypeCeiling()
            }
            // Periodic audit check-in — behaviour or 30-day trigger
            .sheet(isPresented: $showAuditCheckIn) {
                AuditCheckInView(triggerReason: auditCheckInTrigger)
                    .environmentObject(auditService)
                    .titheTypeCeiling()
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            Group {
                #if DEBUG
                // Redesign Phase 0 Task 4 (`_claude_code/05-VISUAL-VERIFICATION.md` §2):
                // `-titheScreen <node>` renders exactly one screen via `DebugScreenRouter`,
                // bypassing every boot gate below (store / onboarding / auth / paywall) --
                // the visual-verification loop needs the target screen on frame one, not
                // after walking the flow. Entirely fenced: `DebugScreenRouter` itself does
                // not exist outside DEBUG (see that file), and this whole branch -- including
                // the `ProcessInfo` read -- compiles out of Release entirely: the `#else`
                // mirror below is the ENTIRE release-configuration body of this `Group`,
                // reaching `gatedRootContent` unconditionally with no debug-only code on
                // its path (source-scan pinned by `DebugScreenRouterPinTests`, §5).
                if let node = ProcessInfo.processInfo.arguments.value(after: "-titheScreen") {
                    // Phase 4 (`paywall`) reads `subscriptionService.products` for LIVE price
                    // rendering (`PaywallScreen`'s own header note) — the SAME `@StateObject`
                    // this file's `.task` below calls `setup()`/`fetchProducts()` on
                    // unconditionally for this code path (no `TITHE_SESSION_PHASE` env var set
                    // by a plain `-titheScreen` launch), so the local `Tithe-SK.storekit`
                    // config populates real `Product` objects before the screenshot is taken.
                    // Every other routed screen ignores this environment object; adding it
                    // here is additive, not a boot-gate change.
                    // `habitsService`: the SAME attestation-only register the shipped
                    // tab shell receives (`gatedRootContent`'s modifier chain above).
                    // The router's screens ignore it today — it is the declared seam
                    // Part 2's Home wiring reads `boundHabitsCountLabel` through, so
                    // that plan does not have to improvise a reachability decision
                    // mid-task (Part 1 review MEDIUM-2). Additive: no boot-gate change,
                    // and the whole branch still compiles out of Release.
                    DebugScreenRouter(node: node)
                        .environmentObject(subscriptionService)
                        .environmentObject(habitsService)
                } else {
                    gatedRootContent
                }
                #else
                gatedRootContent
                #endif
            }
            .task {
                #if DEBUG
                // Session-screen verification: skip StoreKit setup, which prompts an
                // Apple Account system alert that dims/blocks the cover. ios-clean removes this.
                if ProcessInfo.processInfo.environment["TITHE_SESSION_PHASE"] != nil { return }
                #endif
                await subscriptionService.setup()
            }
            .onAppear {
                // `scheduleService.liveSessionHoldsShields` used to be assigned here, as the first
                // statement of this block. It moved into `init()` on 2026-09-18 under ruling B-8,
                // beside the `startScheduledSession` wiring it now shares a rationale with: a
                // process iOS launches in the background never reaches this modifier at all.
                sessionService.reconcile()
                // M4F-1 (2026-10-01, T3b re-read P2-1): a background-launched process's first
                // foreground may deliver no scene-phase change, so a resume held while Health was
                // unreadable runs here too. Single-mint safe: `resumeGoalPolling` clears
                // `deferredResume` before its first await.
                Task { await fitnessConsequenceService.resumeDeferredIfNeeded() }
                // COLD LAUNCH (Gap Audit S6). Until this, `reRegisterAll` and the calendar rescan
                // ran ONLY from `.onChange(of: scenePhase)`, which has no `initial:` — so a launch
                // that was never backgrounded and brought forward again re-registered no schedule
                // and rescanned no calendar. Same fetch, same call, same order as that block below.
                //
                // `register` also re-schedules each enabled schedule's reminder notification, so
                // that existing foreground behaviour now arrives one launch earlier. Intended:
                // `NotificationService.scheduleScheduleReminder` replaces by identifier.
                let launchSchedules: [SchemaV4.FocusSchedule]
                do {
                    launchSchedules = try container.mainContext.fetch(FetchDescriptor<SchemaV4.FocusSchedule>())
                } catch {
                    TitheLog.schedule.error("Cold-launch schedule re-registration fetch failed — schedules unmonitored this launch: \(error)")
                    launchSchedules = []
                }
                scheduleService.reRegisterAll(schedules: launchSchedules)
                // FD-119. A block that is running right now becomes a REAL session, for the
                // minutes left to its end, on the member's standing terms — the state a member who
                // opens Tithe mid-block should have been seeing all along instead of idle Home
                // over their own closed apps. After `reRegisterAll` has finished with every
                // schedule (ruling B-10 (4)) and before the sweep below, which would otherwise ask
                // "who owns this shield" about a block that is one statement away from being a
                // session. `ingest` does nothing when no block is in progress.
                //
                // A failed early-exit read adopts NOTHING rather than guessing (ruling B-9): not
                // knowing whether the member paid to leave inside this block is not a reason to
                // shield them again. The schedule fetch above degrades to `[]` on its own throw,
                // which `ingest` reads as "no blocks" — the same refusal by a different door.
                do {
                    scheduleService.ingest(schedules: launchSchedules,
                                           lastEarlyExit: try EarlyExitLookup.mostRecent(in: container.mainContext))
                } catch {
                    TitheLog.schedule.error("Cold launch adopted no scheduled block — the early-exit read failed, and an unknown paid exit must never be re-shielded: \(error)")
                }
                // Step 2, D3. Access off during a shielded hour raises the full-screen gate, not
                // H1: the service latches it if a shielded session is running NOW (read after
                // reconcile and adoption, so a block that started while the app was away counts)
                // or was running when the app last went to the background (`noteBackground`
                // below). Read-only on the phase, and BELOW adoption: it gates nothing there.
                focusAuthService.recordForeground(shieldedSessionRunning: sessionService.phase.isRunningFocusSession)
                // The sweep is LAST, and after `reconcile()` above, on purpose (ruling R-SH9): a
                // relaunch mid-session presents as phase `.idle` over a live shield until
                // `reconcile()` has resumed it, and the rescan may adopt a calendar-owned shield
                // into a real session. Sweeping before either is the cardinal mistake.
                Task {
                    await calendarService.rescanIfEnabled()
                    foreignShield.sweep(phase: sessionService.phase,
                                        calendarEventInProgress: true,
                                        now: Date())
                }
                // Keep the Ledger widget honest even if the last snapshot
                // write was missed (crash, force-quit between record + write).
                SessionLiveActivityController.refreshLedgerSnapshot()
                // Both migrations set a durable sentinel in UserDefaults.standard
                // on completion. Running them against an in-memory context would
                // persist "already migrated" while the migrated rows evaporate,
                // permanently blocking the real migration from ever running on a
                // healthy store. Skip them entirely while ephemeral.
                if storeOutcome != .ephemeral {
                    SwiftDataMigrationService.migrateIfNeeded(
                        context: container.mainContext
                    )
                    SwiftDataMigrationService.migrateFocusSessionsIfNeeded(
                        context: container.mainContext
                    )
                    // Arm the one-time recovery notice if a previous launch (or
                    // this one) quarantined an unreadable store.
                    if ModelContainerLoader.hasPendingRecoveredNotice() {
                        showStoreRecoveredNotice = true
                    }
                }
            }
            // A system alert, not another .fullScreenCover: this file already
            // carries five covers in total (four chained on the TabView plus
            // the background-hosted donation cover — see that cover's own
            // comment above), and chaining one more silently fails to
            // present (documented above). An alert has its own presentation
            // host, is guaranteed to appear, and is accessible for free.
            .alert(
                CopyBank.StoreRecovery.recoveredTitle,
                isPresented: $showStoreRecoveredNotice
            ) {
                Button(CopyBank.StoreRecovery.recoveredDismiss) {
                    ModelContainerLoader.clearRecoveredNotice()
                }
            } message: {
                Text(CopyBank.StoreRecovery.recoveredBody)
            }
            // Armed when a "Stay focused" resume could not restore app blocking:
            // SessionService ends the session and charges nothing, and this is what
            // tells the member so. Step 3, Task 14 (Q19): E9, an in-app sheet in the
            // board's grammar (large detent, tile, radius 28) in place of the system
            // alert, which could not be styled and said "session", "owed" and
            // "charged". Same flag, same dismissal; no engine change.
            .titheShieldRestoreFailedSheet(isPresented: $showShieldRestoreFailedNotice) {
                AppGroup.defaults.removeObject(forKey: AppGroup.Keys.shieldRestoreFailed)
                showShieldRestoreFailedNotice = false
            }
            .onChange(of: sessionService.phase) { _, newPhase in
                // Step 3 (plan REVISION item 11): when Home's terminal cover is up for this phase
                // (a Fitness early exit), that cover draws E9 itself; a second presentation here
                // would collide with it.
                if AppGroup.defaults.bool(forKey: AppGroup.Keys.shieldRestoreFailed),
                   !RedesignTerminalFlow.presentsCover(phase: newPhase, method: onboardingState.selectedMethod) {
                    showShieldRestoreFailedNotice = true
                }
            }
            .onOpenURL { url in
                handleDeepLink(url)
            }
            .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { activity in
                guard let url = activity.webpageURL else { return }
                handleUniversalLink(url)
            }
            .onReceive(
                NotificationCenter.default.publisher(
                    for: UIApplication.protectedDataDidBecomeAvailableNotification
                )
            ) { _ in
                protectedDataAvailable = true
                onboardingState.handleProtectedDataAvailable()
            }
            // Onboarding funnel telemetry — completion counter (Task 5,
            // 2026-08-29 failure-states-and-funnel plan). `completeOnboarding()`
            // (the celebration screen's "done" control) is the single
            // reliable point where `isOnboardingComplete` flips true in
            // production: it sets the flag directly and does NOT run
            // through `onScreenTransition` (that seam only fires from
            // `advance()`/`goBack()`/`skipAlgorithmAudit()`, none of which
            // `completeOnboarding()` calls — see OnboardingState.swift).
            // Watching the already-`@Published` flag from here, rather than
            // adding a second closure to `OnboardingState`, keeps that
            // type's SDK-free observer surface exactly as Task 4 shipped
            // it, and needs no change to that file at all.
            //
            // `initial: false` (the default) means this never fires for a
            // returning member whose flag was already true at launch —
            // only a genuine false-to-true transition during THIS process
            // counts.
            .onChange(of: onboardingState.isOnboardingComplete) { _, isComplete in
                guard isComplete else { return }
                #if !DEBUG
                // DEBUG builds — including every unit test and preview —
                // record nothing, mirroring the onScreenTransition gate above.
                OnboardingFunnelTelemetry.recordCompleteIfNeeded()
                #endif
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    sessionService.reconcile()
                    // T3b, P1-B (register addendum 53): an earn-back restore that ran while Health
                    // could not be read (a locked phone, a background launch) decides now.
                    Task { await fitnessConsequenceService.resumeDeferredIfNeeded() }
                    sessionService.checkEarlyExitFlag()
                    focusAuthService.checkAuthorization()
                    // Recover from a stuck .awaitingDonation phase. Two cases:
                    // (a) iOS suspended our 5-minute timeout Task while backgrounded,
                    // (b) the app was force-quit during the donation flow and relaunched.
                    consequenceService.recoverFromStaleAwaitingDonation()
                    // Reconcile pending Dwolla ACH transfers. The initial request
                    // succeeds quickly but settlement takes hours-to-days; every
                    // foreground polls for terminal status and updates the record.
                    Task { await consequenceService.checkPendingTransfers() }
                    // Witness maintenance (Slice 4): lapse closed windows, then the
                    // free auto-check for live claims. Never bills a Refresh.
                    Task { await settlementService.runWitnessMaintenance() }
                    // Pick up an imagery rotation the founder made in the console
                    // (R9). Debounced inside the service to one manifest read per
                    // 30 minutes, so this is safe on every foreground and is
                    // never a per-render cost.
                    Task { await ImageryService.shared.refresh() }
                    let schedules: [SchemaV4.FocusSchedule]
                    do {
                        schedules = try container.mainContext.fetch(FetchDescriptor<SchemaV4.FocusSchedule>())
                    } catch {
                        // Silent [] here would leave every schedule unmonitored
                        // this foreground with no trace — log before degrading.
                        TitheLog.schedule.error("Schedule re-registration fetch failed — schedules unmonitored this foreground: \(error)")
                        schedules = []
                    }
                    scheduleService.reRegisterAll(schedules: schedules)
                    // FD-119, the same adoption as the cold-launch block above and for the same
                    // reasons: after every schedule is registered, before the sweep, nothing
                    // adopted when the early-exit read fails. This is the path that catches a
                    // block which STARTED while the member had Tithe open or backgrounded.
                    do {
                        scheduleService.ingest(schedules: schedules,
                                               lastEarlyExit: try EarlyExitLookup.mostRecent(in: container.mainContext))
                    } catch {
                        TitheLog.schedule.error("Foreground adopted no scheduled block — the early-exit read failed, and an unknown paid exit must never be re-shielded: \(error)")
                    }
                    // Step 2, D3: the same record as the cold launch's, after `checkAuthorization()`
                    // above and below adoption.
                    focusAuthService.recordForeground(shieldedSessionRunning: sessionService.phase.isRunningFocusSession)
                    NotificationService.shared.refreshScheduledNotifications()
                    Task {
                        await calendarService.rescanIfEnabled()
                        // The orphan sweep (F-26), inside this Task and after its `await` so it
                        // runs behind both `reconcile()` above and the rescan — the same order as
                        // `.onAppear`. Ruling R-SH9.
                        foreignShield.sweep(phase: sessionService.phase,
                                            calendarEventInProgress: true,
                                            now: Date())
                    }
                    // Check if Plaid webhook flagged a bank re-link while app was backgrounded
                    Task { await bankService.checkWebhookRelinkStatus() }
                    // Behaviour-triggered audit check-in (only when no session active)
                    if sessionService.phase == .idle,
                       auditService.shouldPromptBehaviourAudit() {
                        auditCheckInTrigger = auditService.determineTriggerReason()
                        showAuditCheckIn = true
                    }
                }
                if newPhase == .background {
                    calendarService.scheduleNextRescan()
                    // Step 2, D3: remember whether the member left during a shielded hour, so a
                    // revocation made while away raises the gate on return even if the session
                    // has ended by then. Persisted: the process may not survive the background.
                    focusAuthService.noteBackground(shieldedSessionRunning: sessionService.phase.isRunningFocusSession)
                }
            }
            // Observe fitness consequence state — update SessionService phase on terminal states
            // R-M4-1 (step 3, M4): `initial: true`, so a restore that ended before this view existed
            // (the BG refresh task reconciles at launch) still moves the phase on first appearance.
            .onChange(of: fitnessConsequenceService.fitnessState, initial: true) { _, newState in
                switch newState {
                case .completed:
                    sessionService.enterFitnessConsequenceCompleted()
                case .expired:
                    sessionService.enterFitnessConsequenceExpired()
                default:
                    break
                }
            }
            // Her handoff (addendum 56): the wait for a first read belongs to one earn back.
            .onChange(of: sessionService.phase) { _, newPhase in EarnBackFirstRead.shared.phaseChanged(to: newPhase) }
            // U2 (step 3; P-151 "Turn access back on and the shield resumes."; R-U2-3): access back on
            // while an hour runs puts the shield back through the engine's own restore
            // (`reapplyShields()`, called, not edited). If it cannot, the engine ends the hour with
            // nothing charged and E9 says so. Redundant, and harmless, if iOS kept the restrictions.
            .onChange(of: focusAuthService.isAuthorized) { wasAuthorized, isAuthorized in
                if ShieldPause.resumesShield(wasAuthorized: wasAuthorized, isAuthorized: isAuthorized,
                                             phase: sessionService.phase) {
                    sessionService.reapplyShields()
                }
            }
            // Dual-write: when a session completes or early-exits, mirror latest session to SwiftData
            .onChange(of: sessionService.phase) { oldPhase, newPhase in
                // Per-session strike reset. Strike count tracks Family Controls
                // authorization revocations within a single session; carrying them
                // across sessions would cause unrelated authorization flickers
                // (one strike each, over weeks) to accumulate to the 3-strike
                // membership-revoked threshold. Reset on transition into an
                // active session (not when re-entering an already-active state).
                if newPhase.isActive && !oldPhase.isActive {
                    focusAuthService.resetStrikes()
                }
                // Every terminal phase that RECORDS a session must mirror it. The
                // fitness terminals were missing, so earn-back sessions — which are
                // recorded to the App Group in chooseFitnessEarnBack — never reached
                // SwiftData at all, and the member's history silently lost them.
                // (audit P1)
                // Step 3, M6 (2026-10-01): and U2's "End now", which records .interrupted and goes straight to .idle.
                if SessionMirrorPolicy.mirrorsLatestSession(from: oldPhase, to: newPhase) {
                    let store = SessionStore()
                    if let latestSession = store.sessions.last {
                        // Identity check. This inserted `store.sessions.last`
                        // unconditionally — whatever was recorded LAST, possibly days
                        // old — so any terminal transition that recorded nothing (the
                        // shield-restore-failure path clears out with no session)
                        // re-inserted a previous session as a duplicate row.
                        let sessionId = latestSession.id
                        let alreadyMirrored = (try? container.mainContext.fetch(
                            FetchDescriptor<SchemaV4.FocusSession>(
                                predicate: #Predicate { $0.id == sessionId }
                            )
                        ))?.isEmpty == false

                        if !alreadyMirrored {
                            let model = SchemaV4.FocusSession(from: latestSession)
                            container.mainContext.insert(model)
                            do {
                                try container.mainContext.save()
                            } catch {
                                // Dual-write miss: App Group (canonical) still has the
                                // session; SwiftData-backed history will undercount.
                                TitheLog.session.error("SwiftData dual-write save failed — session history may lag App Group: \(error)")
                            }
                        }
                    }
                }
                // U2F, I1 (2026-10-01): the ledger widget after End now (its hours do not count the
                // `.interrupted` record; the snapshot's time and count move).
                if SessionMirrorPolicy.refreshesLedgerSnapshot(from: oldPhase, to: newPhase) {
                    SessionLiveActivityController.refreshLedgerSnapshot(force: true)
                }
            }
            .preferredColorScheme(.dark)
            // Dynamic Type ceiling (founder ruling 2026-09-19: "i want to cap
            // text at 100%"; supersedes the 2026-07-19 `.accessibility1`, ~135%,
            // ceiling after the path screen's headline overprinted the status
            // bar at that size, FD-124(b)). Text renders at the system default
            // size at most; smaller settings still scale down. System dialogs
            // are OS-rendered and unaffected. VoiceOver, contrast, and motion
            // accommodations are untouched. T11 (2026-09-30): the same cap is the shared
            // `titheTypeCeiling()`, which every sheet and cover applies to its own content too,
            // because presented content does not inherit this one.
            .titheTypeCeiling()
            // Splash (flow board "Tithe Splash", espresso instance): covers
            // the root Group from the first frame until the boot gates have
            // resolved, then crossfades out — a cut under Reduce Motion. An
            // overlay rather than a ZStack branch so the Group beneath mounts
            // on frame one and its own gate logic runs undisturbed; the
            // static launch screen is the same #1E1515 ground (LaunchBackground
            // in Info.plist), so launch -> splash -> root is one surface.
            .overlay {
                if splashVisible {
                    SplashView()
                        .zIndex(1)
                        .transition(.opacity)
                }
            }
            // The watchdog clock. Runs from first frame; if the splash has
            // already handed off by the time it fires, flipping the flag is
            // inert (the onChange below guards on `splashVisible`).
            .task {
                try? await Task.sleep(
                    nanoseconds: UInt64(SplashHandoff.authRestoreCeiling * 1_000_000_000)
                )
                // `try?` swallows CancellationError, so an early sleep exit
                // would otherwise flip expiry immediately. Unreachable today
                // (this .task lives for the WindowGroup's lifetime), but a
                // future `id:` or a move onto a shorter-lived view would turn
                // that into a watchdog firing at cancel time, not at 3.4s.
                guard !Task.isCancelled else { return }
                authWaitExpired = true
            }
            // `initial: true` covers the fast launch, where every gate input
            // is already resolved before the first frame and no onChange
            // would otherwise fire — the D2 case where the member never sees
            // an indicator and barely sees the splash.
            .onChange(of: bootIsReady, initial: true) { _, ready in
                guard ready, splashVisible else { return }
                if reduceMotion {
                    splashVisible = false
                } else {
                    withAnimation(.easeInOut(duration: 0.3)) { splashVisible = false }
                }
            }
        }
        .modelContainer(container)
    }
}

// MARK: - SessionMirrorPolicy

/// Step 3, M6 (founder conversion, register section T addendum 45). Which phase changes mirror
/// the latest recorded session to SwiftData: every terminal, and U2's "End now", the one
/// transition from a running hour straight to `.idle` (`SessionService.endHourAccessRevoked`).
enum SessionMirrorPolicy {
    static func mirrorsLatestSession(from oldPhase: SessionPhase, to newPhase: SessionPhase) -> Bool {
        newPhase.isTerminal || (oldPhase.isRunningFocusSession && newPhase == .idle)
    }

    /// U2F, I1 (2026-10-01): End now's move to `.idle` refreshes the ledger widget's snapshot.
    /// The engine refreshes it on `.completed` and `.earlyExit` only (`SessionService
    /// .syncPlatformSurfaces`, gated, not edited), so its own terminals are not repeated here.
    static func refreshesLedgerSnapshot(from oldPhase: SessionPhase, to newPhase: SessionPhase) -> Bool {
        oldPhase.isRunningFocusSession && newPhase == .idle
    }
}

// MARK: - EarlyExitLookup

/// The member's most recent PAID exit (ruling B-9 as amended by ruling B-12, serving ruling B-6):
/// the LATER of the most recent `earlyExit` in the SwiftData MIRROR and the most recent one in the
/// CANONICAL App Group record.
///
/// `ScheduleService.ingest` needs it to answer one question — did the member buy their way out of
/// a session inside a block that is running right now? If they did, that block is not adopted, and
/// it is spent for the day. Re-shielding somebody who has just paid to leave is the one thing this
/// whole feature must never do.
///
/// TWO SOURCES, because neither one is complete (ruling B-12, fix round 1; the first version read
/// the mirror alone). `SchemaV4.FocusSession` is a mirror: it is written by `TitheApp`'s dual-write,
/// only on a TERMINAL phase, and only from `store.sessions.last`. The canonical record is the App
/// Group `SessionStore` — this file's own dual-write comment calls it canonical — which
/// `SessionService` writes at the moment the member commits. The gap between them is real and
/// reachable: on the Fitness EARN-BACK path the early-exit row goes into the canonical store at
/// choose-time (`SessionService.swift:1311-1314`) while the phase HOLDS at
/// `.fitnessConsequenceActive`, which is not terminal. If iOS terminates the app during that
/// window — routine, it can last hours — the next launch reconciles, auto-completes, and mirrors a
/// NEW `.completed` row. The early exit is never mirrored. A mirror-only read would then tell a
/// member who paid to leave at 09:30 that they have never paid to leave, and re-shield them at
/// 10:00 for the rest of the block they bought their way out of.
///
/// Taking the LATER of the two, rather than preferring either, is the conservative merge: each
/// source can be missing a record the other holds, and a later paid exit must never be masked by an
/// earlier one.
///
/// STILL THROWS on a mirror read failure, unchanged by B-12, and the distinction is the point: "no
/// row" means the member has never paid to leave and adoption proceeds; "could not read" means we
/// do not know, and every caller skips adoption entirely. A readable canonical store does not turn
/// an unreadable mirror into an answer — which is why the mirror fetch happens FIRST, before the
/// merge can swallow its error.
///
/// A free type rather than a method on `TitheApp` so it can be tested against a real in-memory
/// `ModelContainer` without instantiating an `App`. `SessionService` and `SessionStore` are READ,
/// never edited (Global Constraints), so the read lives here, on the app's side of the seam.
enum EarlyExitLookup {

    /// Thrown by the DEFAULT `canonicalSessions` closure — never by an injected one, which throws
    /// whatever it throws. `SessionStore.load()` returns `[]` on a decode failure, behind a
    /// PRIVATE flag this file may not read (Global Constraints: `SessionStore.swift` is not
    /// edited), so a genuinely empty history and an unreadable one decode to the same `[]`. The
    /// only externally visible difference is the raw bytes: a blob that EXISTS and has LENGTH but
    /// decoded to nothing is the shape a decode failure leaves (parked w1, whole-plan review).
    ///
    /// Does NOT catch a blob that decodes PARTIALLY — some sessions read back, some silently
    /// dropped. `JSONDecoder` does not leave that signature behind for `[FocusSession]`, and
    /// closing it would mean parsing the blob a second way here. Recorded as a known gap, not
    /// fixed by this wave.
    struct CanonicalRecordUnreadable: Error {}

    /// Pure, and testable without the real App Group (ruling B-2): `blob` is the raw persisted
    /// bytes for `AppGroup.Keys.sessionHistory` (nil when the key was never written — the ordinary
    /// first-launch case); `decodedCount` is how many sessions the SAME read decoded.
    static func canonicalReadIsSuspect(blob: Data?, decodedCount: Int) -> Bool {
        guard let blob, !blob.isEmpty else { return false }
        return decodedCount == 0
    }

    /// `@MainActor` because every caller is — `ingest` is `@MainActor`, and the context handed in
    /// is `container.mainContext`. An off-main call is then a compile error, not a data race.
    ///
    /// `canonicalSessions` is injected so a test can supply a canonical record — readable or
    /// throwing — without touching the shared App Group (ruling B-2). The default builds the real
    /// store, which loads and decodes the history on init (the same cost `TitheApp`'s dual-write
    /// already pays per terminal phase, borne here at most once per launch, foreground or
    /// background refresh), reads the raw blob itself to run `canonicalReadIsSuspect`, and throws
    /// rather than silently answering "never paid to leave" for a canonical record it could not
    /// actually read (ruling B-16, this fix wave).
    @MainActor
    static func mostRecent(in context: ModelContext,
                           canonicalSessions: () throws -> [FocusSession] = {
        let blob = AppGroup.defaults.data(forKey: AppGroup.Keys.sessionHistory)
        let store = SessionStore()
        guard !canonicalReadIsSuspect(blob: blob, decodedCount: store.sessions.count) else {
            throw CanonicalRecordUnreadable()
        }
        return store.sessions
    }) throws -> Date? {
        // THE MIRROR, first and with `try`: an unreadable mirror is "we do not know", and that
        // answer must escape before anything below can turn it into a date.
        //
        // Bound first: `#Predicate` builds an expression tree and cannot evaluate
        // `SessionOutcome.earlyExit.rawValue` inside its body — a captured `let` it can.
        let early = SessionOutcome.earlyExit.rawValue
        var descriptor = FetchDescriptor<SchemaV4.FocusSession>(
            predicate: #Predicate { $0.outcome == early },
            sortBy: [SortDescriptor(\.endedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        let mirrored = try context.fetch(descriptor).first?.endedAt

        // THE CANONICAL RECORD. No sort available and none needed: the history is a plain array and
        // `max()` over the matching ends is the same question the descriptor above asks.
        let recorded = try canonicalSessions()
            .filter { $0.outcome == .earlyExit }
            .map(\.endedAt)
            .max()

        return [mirrored, recorded].compactMap { $0 }.max()
    }
}
