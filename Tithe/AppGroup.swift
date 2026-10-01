import Foundation

// MARK: - AppGroup

/// Shared constants for the App Group suite name and typed key constants.
/// Added to Tithe, DeviceActivityMonitorExtension, and ShieldConfigExtension targets.
enum AppGroup {

    // MARK: - Suite Name

    /// The App Group container identifier declared in all three target entitlements.
    static let suiteName = "group.com.takeyourtithe.tithe"

    // MARK: - Shared UserDefaults

    /// Returns the App Group UserDefaults container.
    /// Force-unwraps: a missing entitlement is a configuration error that must be caught at build time.
    static var defaults: UserDefaults {
        guard let suite = UserDefaults(suiteName: suiteName) else {
            fatalError("AppGroup: Unable to create UserDefaults with suiteName '\(suiteName)'. Verify App Group entitlement is configured for this target.")
        }
        return suite
    }

    // MARK: - Shared Container URL

    /// The shared App Group container directory URL (for future file storage use).
    static var containerURL: URL {
        guard let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: suiteName) else {
            fatalError("AppGroup: Unable to resolve container URL for '\(suiteName)'. Verify App Group entitlement is configured for this target.")
        }
        return url
    }

    // MARK: - Keys

    /// Typed constants for all App Group UserDefaults keys.
    /// All keys follow the `tithe.domain.field` prefix pattern.
    enum Keys {

        // MARK: Onboarding

        /// Bool — whether the user has completed onboarding.
        static let isOnboardingComplete = "tithe.onboarding.isComplete"

        /// String (TitheMethod rawValue) — the user's selected tithe method.
        static let selectedMethod = "tithe.onboarding.selectedMethod"

        /// Double — the user's configured tithe amount in dollars.
        static let titheAmount = "tithe.onboarding.titheAmount"

        /// Int — the user's steps-per-session benchmark.
        static let stepsBenchmark = "tithe.onboarding.stepsBenchmark"

        /// Int — the user's calories-per-session benchmark.
        static let caloriesBenchmark = "tithe.onboarding.caloriesBenchmark"
        /// Primary fitness metric (FitnessGoalType rawValue) — build 24, member-editable.
        static let fitnessPrimaryType = "tithe.onboarding.fitnessPrimaryType"
        /// Daily logged-workouts target — build 24.
        static let workoutsBenchmark = "tithe.onboarding.workoutsBenchmark"

        /// Int — the user's active-minutes goal (optional secondary fitness goal).
        static let activeMinutesBenchmark = "tithe.onboarding.activeMinutesBenchmark"

        // MARK: Ledger widget snapshot (primitives only — the widget never
        // decodes app models; the app writes these on session record + launch)

        /// Double — total reclaimed hours across all recorded sessions.
        static let ledgerHoursTotal = "tithe.ledger.hoursTotal"

        /// Int — total recorded sessions.
        static let ledgerSessionsCount = "tithe.ledger.sessionsCount"

        /// Double (TimeInterval since 1970) — when the snapshot was last written.
        static let ledgerUpdatedAt = "tithe.ledger.updatedAt"

        // MARK: Shield attempt instrumentation (#96 — written by
        // ShieldConfigurationProvider, read by ShieldAttemptLedger)

        /// [String: Int] — shield renders per application token
        /// (base64-encoded token data → count, capped at 50 entries).
        static let shieldAttemptCounts = "tithe.shield.attemptCounts"

        /// [String: String] — token key → localized display name, best effort.
        static let shieldAttemptNames = "tithe.shield.attemptNames"

        /// String — the member's own name for the savings destination
        /// ("the house"). STAGED (C2): written/read by OnboardingStore;
        /// no live surface consumes it until the founder greenlights wiring.
        static let destinationName = "tithe.onboarding.destinationName"

        /// Bool — whether the optional active-minutes secondary fitness goal is on.
        static let activeMinutesEnabled = "tithe.onboarding.activeMinutesEnabled"

        /// Data (JSON-encoded [String]) — the user's declared intent statements from onboarding.
        static let declaredIntents = "tithe.onboarding.declaredIntents"

        // MARK: Account

        /// Data (JSON-encoded LinkedAccount) — the linked bank account.
        static let linkedAccount = "tithe.account.linkedAccount"

        /// String (DestinationType rawValue) — where the user's tithe redirects: "savings" or "investments".
        /// Drives UI copy throughout the app (consequence confirmation, early exit preview, settings).
        static let destinationType = "tithe.account.destinationType"

        // MARK: Monthly Standard (founder ruling R7, 2026-08-12)

        /// Double (whole hours) — the member's own monthly reclaimed-hours bar.
        ///
        /// ABSENT MEANS UNSET, and unset is the only state this key has by
        /// default. There is no fallback anywhere in the app: the Home module
        /// that reads it renders nothing at all when the key is missing, per
        /// UI spec §8.13 and §2.3 (absence over false completeness). The app
        /// once shipped a "60-hour standard" progress bar that no setting, no
        /// onboarding step, and no member ever chose; it was deleted in the
        /// reclaimed-hero rebuild, and this key is that module rebuilt honestly.
        ///
        /// Read ONLY through `OnboardingStore.loadMonthlyStandardHours()`.
        /// A bare `AppGroup.defaults.double(forKey:)` returns 0 for an absent
        /// key, and a 0-hour standard is the fabrication in a new costume:
        /// every member would be permanently at 100% of a bar they never set.
        ///
        /// MEMBER DATA — deletion inventory, task #42 (Delete Account blast
        /// radius). Purged by `OnboardingStore.clear()` and by
        /// `OnboardingState.reset()`, which is the live account-deletion path.
        static let monthlyStandardHours = "tithe.standard.monthlyHours"

        // MARK: Algorithm Audit (founder ruling G2, 2026-08-13)

        /// Data (JSON-encoded AuditResult) — the member's saved algorithm-audit
        /// answers (selected platforms, per-statement ratings, chosen
        /// commitments). Written by `AuditFlowView`'s A4→A5 transition via
        /// `AuditResultStore`, the one door between `AuditResult` and disk
        /// (`PresetStore` shape).
        ///
        /// MEMBER DATA — deletion inventory, task #42 (Delete Account blast
        /// radius). Purged by `OnboardingState.reset()`, the LIVE
        /// account-deletion path (`SettingsView.swift:436` calls
        /// `authService.deleteAccount()` then `reset()`), via
        /// `AuditResultStore().clear()`. Mirrored in `OnboardingStore.clear()`,
        /// which has zero production callers but is kept in sync so that
        /// store's own inventory (used by its test suite) stays complete.
        static let auditResult = "tithe.audit.result"

        // MARK: Donation

        /// Data (JSON-encoded DonationResult) — the most recent donation result.
        static let lastDonation = "tithe.donation.lastDonation"

        /// Data (JSON-encoded Charity) — the user's selected charity.
        static let selectedCharity = "tithe.donation.selectedCharity"

        // MARK: Migration

        /// Bool sentinel stored in UserDefaults.standard (not App Group) to prevent re-running migration.
        /// The constant lives here for reference; callers must read/write it via UserDefaults.standard.
        static let didMigrateToAppGroup = "tithe.migration.v1"

        // MARK: Session

        /// Data (JSON-encoded [FocusSession]) — full session history
        static let sessionHistory = "tithe.session.history"

        /// Int — last-used focus duration in minutes
        static let focusDurationMinutes = "tithe.session.focusDurationMinutes"

        /// Data (JSON-encoded [String]) — last-used blocked app names
        static let selectedAppNames = "tithe.session.selectedAppNames"

        // MARK: Presets

        /// Data (JSON-encoded [SessionPreset]) — user-saved presets
        static let presets = "tithe.preset.presets"

        // MARK: Active Session (wall-clock persistence for background survival)

        /// Double (TimeInterval) — the wall-clock end time of the active session.
        /// Written immediately on session start so extensions and relaunches can reconcile.
        static let sessionScheduledEnd = "tithe.session.scheduledEnd"

        /// Double (TimeInterval) — the wall-clock start time of the active session.
        static let sessionStartedAt = "tithe.session.startedAt"

        /// Int — the target duration in seconds for the active session.
        static let sessionActiveTargetSeconds = "tithe.session.activeTargetSeconds"

        /// Data (JSON-encoded [String]) — the blocked app names for the active session.
        static let sessionActiveAppNames = "tithe.session.activeAppNames"

        /// String (SessionSource rawValue) — how the active session was initiated
        /// (adHoc / preset / scheduled / calendar). Written on session start so a
        /// relaunch mid-session still records the correct source (§4B analytics).
        static let sessionActiveSource = "tithe.session.activeSource"

        // MARK: Focus Enforcement (Phase 4)

        /// Data — JSON-encoded FamilyActivitySelection for blocked apps.
        static let blockedAppsData = "tithe.session.blockedAppsData"

        /// Data — JSON-encoded FamilyActivitySelection: the last apps the member chose on the setup
        /// screen (step 3, Task 7; plan Q2). `SessionService.clearActiveSession` removes
        /// `blockedAppsData` after every hour; the redesign setup screen writes this key alongside it
        /// and reads it back when `blockedAppsData` is gone, so the next setup opens on the member's
        /// own apps. Only the setup screen reads or writes it; the shield never does.
        static let setupLastAppSelection = "tithe.setup.lastAppSelection"

        /// Bool — whether a focus session is currently active (read by extensions).
        static let sessionIsActive = "tithe.session.isActive"

        /// Bool — whether the user has requested early exit from the active session.
        static let earlyExitRequested = "tithe.session.earlyExitRequested"

        /// Set when a "Stay focused" resume could not restore app blocking, so the
        /// session was ended WITHOUT a consequence rather than run unprotected.
        /// Read once by TitheApp to explain what happened, then cleared.
        static let shieldRestoreFailed = "tithe.session.shieldRestoreFailed"

        /// Bool — whether app blocking has been confirmed/applied by the extension.
        static let blockingConfirmed = "tithe.session.blockingConfirmed"

        /// Int (0-3) — permission revocation strike count for the current membership period.
        static let strikeCount = "tithe.permission.strikeCount"

        /// Bool — whether membership has been revoked due to reaching 3 strikes.
        static let membershipRevoked = "tithe.permission.membershipRevoked"

        /// Bool — Screen Time access has been observed as approved at least once on this install.
        /// Step 2, D3 (2026-09-29): the full-screen gate shows for a member who never granted it;
        /// a member who granted and later turned it off sees H1 on Home instead.
        static let screenTimeEverAuthorized = "tithe.permission.everAuthorized"

        /// Bool — at a foreground, Screen Time access was off while a shielded session was
        /// running (D3's second gate case). Cleared the moment access is approved again.
        static let screenTimeRevokedMidSession = "tithe.permission.revokedMidSession"

        /// Bool — a shielded session was running when the app last went to the background. Read
        /// and cleared by the next foreground (D3: "revoked while the app was in the background
        /// during a shielded hour").
        static let screenTimeBackgroundedMidSession = "tithe.permission.backgroundedMidSession"

        /// Bool — whether Screen Time access was on when the app last went to the background.
        /// Read and cleared by the next foreground: the D3 gate latches only on access that was
        /// on when the member left and is off on return. Swept by `AppGroupPurge` (`tithe.` prefix).
        static let screenTimeAuthorizedAtBackground = "tithe.permission.authorizedAtBackground"

        // MARK: Shield (Phase 5)
        //
        // `tithe.shield.quote` (the rotating session-start quote) lived here until
        // 2026-08-30: Task 12 of the core-loop rebuild (spec §4.9) moved the shield
        // to fixed copy in `ShieldCopy.swift`, so the key lost its only reader and
        // the SessionService write was removed with it. Any stale value from an
        // older build is swept by `AppGroupPurge` (prefix-based) on deletion.

        /// String (DeviceActivityName rawValue) — which activity applied the current
        /// shields. Written by DeviceActivityMonitorExtension on intervalDidStart when
        /// it applies shields; checked on intervalDidEnd so an unrelated scheduled
        /// window ending cannot tear down another session's shields. Removed after
        /// the owning activity clears. Absent = legacy behavior (clear unconditionally).
        static let shieldOwnerActivity = "tithe.shield.ownerActivity"

        /// String — `"<ISO 8601 date> <reason>"` for the last time the app tore down a
        /// shield no live session owned (F-26): a schedule unregistered while it owned
        /// the shield, or the launch/foreground orphan sweep. The plan's Global
        /// Constraints require every such clear to leave a breadcrumb, because the act
        /// itself is invisible — the member sees apps simply open again, and without this
        /// there is nothing on the device to say why.
        ///
        /// Written by `ScheduleService.unregister` and `ForeignShieldService.lift`; read
        /// by nothing in production today. Diagnostic only, never a gate.
        static let shieldLastForeignClear = "tithe.shield.lastForeignClear"

        // MARK: Fitness Consequence (Phase 6)

        /// Double — current fitness progress toward goal (steps, calories, minutes).
        /// Written by FitnessConsequenceService on each poll tick; read by ShieldConfigExtension.
        static let fitnessGoalCurrent = "tithe.fitness.currentProgress"

        /// Double — fitness goal target value.
        /// Written by FitnessConsequenceService on polling start; read by ShieldConfigExtension.
        static let fitnessGoalTarget = "tithe.fitness.targetGoal"

        /// String (FitnessGoalType rawValue) — the type of fitness goal being tracked.
        /// Written by FitnessConsequenceService on polling start; read by ShieldConfigExtension.
        static let fitnessGoalType = "tithe.fitness.goalType"

        /// Bool — whether HealthKit has been PROVEN to serve reads (a real probe
        /// query returned without an authorization error). Written by
        /// HealthKitService.requestAuthorization; read by SessionService before it
        /// arms an earn-back lock.
        ///
        /// Absent/false means unverified, and unverified must never lock a member
        /// out: `requestAuthorization` does not throw on READ denial, so the app
        /// previously treated "Don't Allow" as a grant and held members behind a
        /// goal it could not observe (audit P0-4).
        static let healthReadsVerified = "tithe.fitness.healthReadsVerified"

        // MARK: Compound Fitness Goal (optional secondary metric — steps AND active minutes)

        /// Double — current progress toward the OPTIONAL secondary fitness metric.
        /// Written alongside the primary current on each poll tick. Absent when the
        /// session is single-goal. Read by ShieldConfigExtension and the exit UI.
        static let fitnessGoalSecondaryCurrent = "tithe.fitness.secondaryCurrentProgress"

        /// Double — target for the OPTIONAL secondary fitness metric. Absent for single-goal.
        static let fitnessGoalSecondaryTarget = "tithe.fitness.secondaryTargetGoal"

        /// Step 3, M2 (founder conversion, register section T addendum 45): the progress on
        /// record when earn back began. `startGoalPolling` zeroes `fitnessGoalCurrent` and its
        /// first tick is 30 s out, so carrying forward from earn back inside that window would mint
        /// the whole target; `chooseFitnessDebt` from earn back reads the larger of the two.
        static let fitnessEarnBackBaselineCurrent = "tithe.fitness.earnBackBaselineCurrent"
        /// The same baseline for the optional secondary metric.
        static let fitnessEarnBackBaselineSecondaryCurrent = "tithe.fitness.earnBackBaselineSecondaryCurrent"
        /// Step 3, M4 (founder conversion, register section T addendum 45): true while an earn-back
        /// window is open. `SessionService.chooseFitnessEarnBack` sets it; every earn-back exit
        /// clears it. After iOS ends the app, `reconcile()` reads it from `.idle` and restores earn
        /// back instead of resuming the broken hour.
        static let fitnessEarnBackActive = "tithe.fitness.earnBackActive"

        /// String (FitnessGoalType rawValue) — the OPTIONAL secondary fitness metric type
        /// (e.g. exerciseMinutes). Absent for single-goal sessions.
        static let fitnessGoalSecondaryType = "tithe.fitness.secondaryGoalType"

        /// String (TitheMethod rawValue) — the tithe method for the current/last session.
        /// Written by SessionService on session start; read by ShieldConfigExtension.
        ///
        /// CORRECTED 2026-09-15 (fix plan A row A14): this line also named ShieldActionExtension,
        /// which reads no App Group key at all. And `ShieldConfigurationProvider` no longer
        /// mirrors the literal — it names THIS constant, so the spelling now lives in one place.
        ///
        /// NOTE, still standing: SessionService writes this key on session START and never
        /// clears it on END, so a non-empty value does NOT mean a session is running. The shield
        /// gates its fitness variant on `sessionIsActive` as well for exactly that reason.
        // NOTE: The key string "tithe.session.titheMMethod" contains a double-M ("titheMMethod").
        // This is an intentional legacy spelling — the typo is baked into persisted UserDefaults
        // data on all existing devices.
        // Do NOT correct the string; doing so would silently break cross-process state for all
        // current installs. If you need to rename it, do so via a keyed migration.
        static let titheMethod = "tithe.session.titheMMethod"

        /// String (UUID) — the session ID for which a consequence has already been triggered.
        /// Used as a dedup guard to prevent double-recording on app restart mid-consequence.
        static let consequenceTriggeredSessionId = "tithe.consequence.triggeredSessionId"

        /// Double (TimeInterval since 1970) — wall-clock time when ConsequenceService entered
        /// .awaitingDonation. Used to recover from app-kill mid-donation: on relaunch, if this
        /// value is present and older than the 5-minute timeout, the consequence is recorded
        /// as .owed during reconcile. Cleared when the donation resolves or times out.
        static let awaitingDonationSince = "tithe.consequence.awaitingDonationSince"

        /// Double — the pending donation amount captured when .awaitingDonation began.
        /// Read on app-kill recovery so the .owed record carries the correct amount.
        static let awaitingDonationAmount = "tithe.consequence.awaitingDonationAmount"

        /// String (UUID) — the id of the ConsequenceRecord currently being settled via
        /// the charity deep-link round trip. Written by `SettlementService.settleCharity`
        /// before opening Every.org; read by `ConsequenceService.handleDonationComplete`
        /// to distinguish "settling an existing owed record" from "completing a fresh
        /// consequence." Cleared on settle completion, settle exit, foreground recovery,
        /// or timeout. The persistence is necessary because the deep link spans app
        /// backgrounding and may even survive a process kill.
        static let settlingRecordId = "tithe.settlement.settlingRecordId"

        // MARK: Fitness Debt (two-day carry-forward after fitness early exit — FitnessDebt.carryForwardDays)

        /// Data (JSON-encoded FitnessDebt) — active fitness debt from a broken wellbeing session.
        /// Written by SessionService when user chooses "Carry Forward"; read by extensions and session start.
        static let activeFitnessDebt = "tithe.fitness.activeDebt"

        /// Data (JSON-encoded [FitnessDebtHistoryEntry]): closed fitness debts, settled or
        /// lapsed. Appended by FitnessDebtManager.closeDebt(outcome:defaults:) whenever the
        /// active debt above is resolved; read by the Ledger and any history surface.
        static let fitnessDebtHistory = "tithe.fitness.debtHistory"

        /// Int — number of fitness session breaks in the current calendar week.
        /// Reset weekly; used for repeat-break messaging.
        static let weeklyFitnessBreakCount = "tithe.fitness.weeklyBreakCount"

        /// Double (TimeInterval) — the Monday of the week when weeklyFitnessBreakCount was last reset.
        /// Used to detect week rollover and reset the counter.
        static let weeklyBreakCountResetDate = "tithe.fitness.weeklyBreakCountResetDate"

        // MARK: Subscription

        /// Bool — whether the user has an active subscription. Written by SubscriptionService after every refresh; read by extension targets.
        static let isSubscribed = "tithe.subscription.isSubscribed"

        /// Double (TimeInterval) — the date when the user's free trial started (sentinel: trial was ever started).
        /// Used to distinguish new users from post-trial users when Transaction.currentEntitlements is empty.
        static let trialStartDate = "tithe.subscription.trialStartDate"

        /// Double (TimeInterval) — the subscription or trial expiration date from the current transaction.
        /// Written by SubscriptionService after every refresh.
        static let subscriptionExpiryDate = "tithe.subscription.expiryDate"

        /// Bool — whether day 11–14 upsell notifications have already been scheduled.
        /// Guards against duplicate scheduling on every app launch.
        static let upsellNotificationsScheduled = "tithe.subscription.upsellNotificationsScheduled"

        // MARK: Schedules (Phase 10)

        /// Prefix for per-schedule keys. Per-schedule keys use UUID as suffix:
        /// "tithe.schedule.{uuid}.appsData", "tithe.schedule.{uuid}.redirectMethod", "tithe.schedule.{uuid}.redirectAmount"
        /// Build these dynamically in ScheduleService — no static constants needed for per-UUID keys.
        static let schedulePrefix = "tithe.schedule."

        /// Suffix for the per-schedule "consumed today" mark (FD-119): the local calendar day on
        /// which this schedule's block was last adopted as a real session, keyed
        /// "tithe.schedule.{uuid}.consumedOn". A member who ends that session early is not
        /// re-shielded by the same block again today.
        static let scheduleConsumedOnSuffix = ".consumedOn"

        /// String (UUID) — set by extension when a scheduled session is active, so the app can identify which schedule triggered it.
        static let scheduleDeferredID = "tithe.schedule.deferredScheduleID"

        /// Double (TimeInterval since 1970) — wall-clock time of the last scheduled-block adoption
        /// `ScheduleService.ingest` refused for an outstanding Tithe. Hunt #13 (2026-09-20): the
        /// closure `ingest` calls (`startScheduledSession`) only returns Bool, so the refusal's
        /// REASON is invisible at that call site; `ingest` asks `ObligationPolicy.gatesNextSession`
        /// independently (the same query `SessionService.obligationGate` runs) and writes this key
        /// only when that is genuinely why. `HomeView`'s redesign-arm re-check reads it, shows
        /// `CopyBank.Obligation.refusalNotice`, then clears it — a block adoption can be refused
        /// while Home is not even in the view hierarchy to catch a live `@Published` edge, so this
        /// is a persisted breadcrumb rather than a second copy of `SessionService.lastStartRefusal`.
        static let lastAdoptionRefusalAt = "tithe.schedule.lastAdoptionRefusalAt"

        // MARK: Calendar (Phase 10)

        /// Bool — whether calendar sync is enabled by the user.
        static let calendarSyncEnabled = "tithe.calendar.syncEnabled"

        /// Data (JSON-encoded CalendarEventProxy) — pending calendar event to start a session for.
        static let calendarPendingEvent = "tithe.calendar.pendingEvent"

        /// Data (JSON-encoded [String]) — user-selected calendar IDs for sync.
        static let calendarSelectedIDs = "tithe.calendar.selectedCalendarIDs"

        // MARK: Clarity (Slice 1)

        /// Every intention the member has authored (Clarity Slice 1), most recent
        /// last, with at most one un-retired. MEMBER DATA — purged on Delete
        /// Account by `OnboardingState.reset()` (task #42, Task 6 of this lane).
        static let clarityIntention = "tithe.clarity.intention"

        /// What happened to each committed window (Clarity Slice 1). MEMBER DATA —
        /// purged on Delete Account by `OnboardingState.reset()` (task #42, Task 6
        /// of this lane).
        static let clarityOccurrences = "tithe.clarity.occurrences"

        /// Last date the occurrence record was evaluated through (Clarity Slice 1).
        /// On first run this is set to TODAY — the record begins when the feature
        /// ships and never backfills. `SchemaV4.FocusSchedule` has no creation date,
        /// and judging windows from before the feature existed would hold a member to
        /// a commitment the app was not yet keeping.
        static let clarityOccurrenceWatermark = "tithe.clarity.occurrenceWatermark"
    }
}

// MARK: - BuildChannel

/// Distribution-channel detection. TestFlight (and dev/simulator) installs
/// carry a sandbox receipt; App Store installs carry a production receipt.
/// Used to gate TestFlight-only affordances (e.g. the session-timer display
/// toggle, founder ruling 2026-07-19) so they never appear in the App Store
/// build without a code change.
enum BuildChannel {
    static var isTestFlight: Bool {
        Bundle.main.appStoreReceiptURL?.lastPathComponent == "sandboxReceipt"
    }
}
