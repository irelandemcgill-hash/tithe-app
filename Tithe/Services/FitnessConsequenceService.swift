import Foundation
import Combine
import ManagedSettings
import SwiftData
import UIKit

// MARK: - FitnessConsequenceService

/// Manages the fitness consequence flow after a .wellbeing early exit.
///
/// Responsibilities:
/// - Polls HealthKit every 30 seconds via a Combine timer
/// - Writes fitness progress to App Group for the ShieldConfigExtension to read
/// - Handles two terminal paths: goal met (.completed) or session timer expired (.expired)
/// - Records a ConsequenceRecord on each terminal path
///
/// This service holds shields up — the session clock keeps ticking until scheduledEnd.
/// Only this service (or DeviceActivityMonitorExtension on intervalDidEnd) clears shields.
@MainActor
final class FitnessConsequenceService: ObservableObject {

    // MARK: - FitnessState

    enum FitnessState: Equatable {
        case idle
        case tracking(goal: CompoundFitnessGoal, scheduledEnd: Date)
        case completed
        case expired

        static func == (lhs: FitnessState, rhs: FitnessState) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle): return true
            case (.completed, .completed): return true
            case (.expired, .expired): return true
            case (.tracking(let g1, let s1), .tracking(let g2, let s2)):
                return g1 == g2 && s1 == s2
            default: return false
            }
        }
    }

    // MARK: - Published State

    @Published private(set) var fitnessState: FitnessState = .idle
    @Published private(set) var currentProgress: Double = 0
    @Published private(set) var targetGoal: Double = 0
    /// Secondary metric's live progress/target (e.g. active minutes alongside
    /// a steps primary). Promoted from a private var to published state for
    /// task #88 — until now, only the Shield extension (reading raw App Group
    /// keys) could see compound-goal progress; the main app had no in-app way
    /// to show it live. Nil target means no secondary metric is configured
    /// this session.
    @Published private(set) var currentSecondaryProgress: Double = 0
    @Published private(set) var targetSecondaryGoal: Double = 0

    // MARK: - Dependencies

    private let healthKitService: HealthKitServiceProtocol
    private let consequenceStore: ConsequenceStore
    private let defaults: UserDefaults

    // MARK: - Private

    private var pollingCancellable: AnyCancellable?
    private var currentMethod: TitheMethod = .wellbeing
    private var isPollingActive: Bool = false

    /// SwiftData context for the Attention Ledger's fitness-delta stamps
    /// (fitnessAtRedirectStart / fitnessAtUnlock on SchemaV4.FocusSession).
    /// Injected via configure(modelContext:) from TitheApp, following the
    /// AuditService pattern. Optional and never load-bearing — when nil,
    /// stamps silently no-op and the consequence flow is untouched.
    private var modelContext: ModelContext?

    /// Primary-metric value captured at startGoalPolling. Held so the
    /// unlock-time stamp can backfill fitnessAtRedirectStart if the SwiftData
    /// dual-write of the earlyExit session had not landed yet when polling
    /// began (the dual-write and the consequence trigger race on early exit).
    private var redirectStartSnapshot: Double?

    /// T3b, P1-B (register addendum 53). A resume that arrived while Health could not be read
    /// (a locked phone during a background launch, where `HealthKitService` reads errors as 0),
    /// held until the scene goes active (`resumeDeferredIfNeeded`). Read-only outside for tests.
    private(set) var deferredResume: (CompoundFitnessGoal, Date, TitheMethod)?

    /// T3b, P1-B. Whether Health can be read now: protected data is available and the app is not
    /// in the background. Injected in tests; production reads `UIApplication` through
    /// `healthReadable(protectedDataAvailable:state:)` (M4F-2, 2026-10-01, T3b re-read P2-2).
    var healthReadableNow: @MainActor () -> Bool = {
        FitnessConsequenceService.healthReadable(protectedDataAvailable: UIApplication.shared.isProtectedDataAvailable,
                                                 state: UIApplication.shared.applicationState)
    }

    /// M4F-2 (2026-10-01, T3b re-read P2-2). The rule behind `healthReadableNow`, pure so it is
    /// tested: protected data is available and the app is not in the background.
    static func healthReadable(protectedDataAvailable: Bool, state: UIApplication.State) -> Bool {
        protectedDataAvailable && state != .background
    }

    // MARK: - Initializer

    init(
        healthKitService: HealthKitServiceProtocol,
        consequenceStore: ConsequenceStore = ConsequenceStore(),
        defaults: UserDefaults = AppGroup.defaults
    ) {
        self.healthKitService = healthKitService
        self.consequenceStore = consequenceStore
        self.defaults = defaults
    }

    // MARK: - Configuration

    /// Called from TitheApp after the ModelContainer is ready (AuditService
    /// pattern). Enables the Attention Ledger fitness-delta stamps; without
    /// it the service runs exactly as before — stamps are strictly additive.
    func configure(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Public API

    /// Starts the 30-second HealthKit polling loop for fitness consequence tracking.
    ///
    /// - Parameters:
    ///   - goal: The compound goal the user must meet to clear shields. When the goal
    ///     carries a secondary metric, BOTH must be met (compound AND).
    ///   - scheduledEnd: The session's original end time — shields clear at this time if goal unmet.
    ///   - method: The TitheMethod (expected .wellbeing) for ConsequenceRecord tagging.
    func startGoalPolling(goal: CompoundFitnessGoal, scheduledEnd: Date, method: TitheMethod) {
        // Cancel any existing polling
        pollingCancellable?.cancel()
        pollingCancellable = nil

        currentMethod = method
        fitnessState = .tracking(goal: goal, scheduledEnd: scheduledEnd)
        targetGoal = goal.primary.target
        currentSecondaryProgress = 0
        targetSecondaryGoal = goal.secondary?.target ?? 0
        isPollingActive = true

        // Write initial App Group fitness keys immediately (before first tick).
        // Persist clears any stale secondary keys when this session is single-goal.
        goal.persist(to: defaults, primaryCurrent: 0, secondaryCurrent: 0)

        // Attention Ledger delta stamp (additive; no-op without modelContext).
        // Snapshot the primary metric's current value as the redirect-window
        // baseline. Uses the service's existing HealthKit read path — values
        // may be a refresh behind, which is the same staleness the polling
        // loop itself starts from.
        redirectStartSnapshot = progressValue(for: goal.primary)
        stampRedirectStart()

        // Start 30-second Combine timer
        pollingCancellable = Timer.publish(every: 30, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, self.isPollingActive else { return }
                Task { @MainActor in
                    await self.performPollTick(goal: goal, scheduledEnd: scheduledEnd)
                }
            }
    }

    /// Stops the polling timer and resets service state to idle.
    func stopPolling() {
        pollingCancellable?.cancel()
        pollingCancellable = nil
        isPollingActive = false
        redirectStartSnapshot = nil
        deferredResume = nil   // T3b, P1-B: a stop drops a held resume
        fitnessState = .idle
        currentProgress = 0
        currentSecondaryProgress = 0
        targetGoal = 0
        targetSecondaryGoal = 0
    }

    /// Step 3, M4 (founder conversion, register section T addendum 45). Resumes earn back after iOS
    /// ended the app. Unlike `startGoalPolling` it does not zero the progress, and it runs one tick
    /// at once that refreshes HealthKit and checks the goal BEFORE the end time: a goal met after
    /// iOS ended the app counts as met, even when the end time has also passed (addendum 51). Only
    /// an unmet goal past the end reaches the expiry path, which mints the debt from the fresh
    /// progress. Before the end, the 30-second loop carries on as `startGoalPolling`'s does.
    /// Reached through `SessionService.resumeFitnessEarnBack`, never through
    /// `ConsequenceService.trigger`, whose dedup key would block it.
    func resumeGoalPolling(goal: CompoundFitnessGoal, scheduledEnd: Date, method: TitheMethod) async {
        pollingCancellable?.cancel()
        pollingCancellable = nil

        currentMethod = method
        fitnessState = .tracking(goal: goal, scheduledEnd: scheduledEnd)
        targetGoal = goal.primary.target
        targetSecondaryGoal = goal.secondary?.target ?? 0
        // T3b, P1-B (addendum 53): Health unreadable reads as 0, so nothing is decided until it can
        // be read; the scene going active runs it (`resumeDeferredIfNeeded`).
        guard healthReadableNow() else { deferredResume = (goal, scheduledEnd, method); isPollingActive = false; return }
        deferredResume = nil
        isPollingActive = true

        await performResumeTick(goal: goal, scheduledEnd: scheduledEnd)
        guard isPollingActive else { return }   // the tick reached met or carried

        pollingCancellable = Timer.publish(every: 30, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, self.isPollingActive else { return }
                Task { @MainActor in
                    await self.performPollTick(goal: goal, scheduledEnd: scheduledEnd)
                }
            }
    }

    /// T3b, P1-B (register addendum 53). Runs the resume held by `resumeGoalPolling` while Health
    /// was unreadable; called when the scene becomes active. Does nothing when none is held.
    func resumeDeferredIfNeeded() async {
        guard let deferred = deferredResume else { return }
        await resumeGoalPolling(goal: deferred.0, scheduledEnd: deferred.1, method: deferred.2)
    }

    /// M4's first tick: refresh, record the fresh progress, then goal met before expiry (addendum 51).
    ///
    /// C-4 (plan section 5, corrected 2026-10-01; controller decision under addendum 51): HealthKit
    /// can read 0 when it cannot read at all (a locked device during a background launch). The
    /// progress on record when earn back began (M2's baseline) is the floor, read the way
    /// `SessionService.chooseFitnessDebt` reads it from earn back, so an unreadable total never
    /// carries more than the gap seen before iOS ended the app. The goal-met check still reads
    /// HealthKit itself, so the floor never releases a goal.
    private func performResumeTick(goal: CompoundFitnessGoal, scheduledEnd: Date) async {
        guard isPollingActive else { return }
        await healthKitService.refreshAll()
        guard isPollingActive else { return }   // T3b, review P3-1: stopped during the read

        let primaryProgress = max(progressValue(for: goal.primary),
                                  defaults.double(forKey: AppGroup.Keys.fitnessEarnBackBaselineCurrent))
        currentProgress = primaryProgress
        defaults.set(primaryProgress, forKey: AppGroup.Keys.fitnessGoalCurrent)
        if let secondary = goal.secondary {
            let secondaryProgress = max(progressValue(for: secondary),
                                        defaults.double(forKey: AppGroup.Keys.fitnessEarnBackBaselineSecondaryCurrent))
            currentSecondaryProgress = secondaryProgress
            defaults.set(secondaryProgress, forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent)
        }

        if goal.goals.allSatisfy({ healthKitService.hasFulfilledFitnessGoal($0) }) {
            await handleGoalMet(goal: goal, method: currentMethod)
            return
        }
        if Date() >= scheduledEnd {
            await handleExpired(goal: goal, method: currentMethod)
        }
    }

    /// Test hook: executes a single poll tick immediately (bypasses 30-second timer).
    /// Not part of public production API — used by unit tests only.
    func simulatePollTick() async {
        guard isPollingActive,
              case .tracking(let goal, let scheduledEnd) = fitnessState
        else { return }
        await performPollTick(goal: goal, scheduledEnd: scheduledEnd)
    }

    // MARK: - Poll Tick

    private func performPollTick(goal: CompoundFitnessGoal, scheduledEnd: Date) async {
        guard isPollingActive else { return }

        // 1. Check expiry first — scheduledEnd takes priority
        if Date() >= scheduledEnd {
            await handleExpired(goal: goal, method: currentMethod)
            return
        }

        // 2. Refresh HealthKit data
        await healthKitService.refreshAll()

        // 3. Update primary progress + write to App Group for the shield extension
        let primaryProgress = progressValue(for: goal.primary)
        currentProgress = primaryProgress
        defaults.set(primaryProgress, forKey: AppGroup.Keys.fitnessGoalCurrent)

        // 4. Update secondary progress when the goal is compound
        if let secondary = goal.secondary {
            let secondaryProgress = progressValue(for: secondary)
            currentSecondaryProgress = secondaryProgress
            defaults.set(secondaryProgress, forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent)
        }

        // 5. Clear shields only when EVERY configured goal is met (compound AND).
        let allMet = goal.goals.allSatisfy { healthKitService.hasFulfilledFitnessGoal($0) }
        if allMet {
            await handleGoalMet(goal: goal, method: currentMethod)
        }
    }

    // MARK: - Terminal Handlers

    private func handleGoalMet(goal: CompoundFitnessGoal, method: TitheMethod) async {
        guard isPollingActive else { return }  // guard against double-firing

        isPollingActive = false
        pollingCancellable?.cancel()
        pollingCancellable = nil

        // Clear shields — user earned their way out
        ManagedSettingsStore(named: .titheSession).clearAllSettings()

        // Record consequence with .completed outcome (primary + optional secondary)
        consequenceStore.append(makeRecord(goal: goal, method: method, outcome: .completed))

        // Clear App Group fitness keys (primary + secondary)
        CompoundFitnessGoal.clearKeys(from: defaults)

        // Attention Ledger delta stamp (additive; no-op without modelContext).
        // The tick that reached this handler just refreshed HealthKit, so the
        // primary metric's value IS the unlock-moment reading.
        stampUnlock(value: progressValue(for: goal.primary))

        fitnessState = .completed
    }

    private func handleExpired(goal: CompoundFitnessGoal, method: TitheMethod) async {
        guard isPollingActive else { return }  // guard against double-firing

        isPollingActive = false
        pollingCancellable?.cancel()
        pollingCancellable = nil

        // Safety-critical: clear shields ourselves. The earn-back window runs the
        // polling timer (not a fresh DeviceActivity interval), so we cannot rely on
        // intervalDidEnd to drop shields here — failing to clear would leave the
        // user permanently locked out. clearAllSettings is idempotent, so a
        // double-clear (if the extension also fired) is harmless.
        ManagedSettingsStore(named: .titheSession).clearAllSettings()

        // The window closed unmet → the deficit carries forward as a two-day
        // elevated debt ("Carried." in SessionCompleteView). Each configured
        // metric carries its own deficit.
        persistCarryForwardDebt(goal: goal)

        // Record consequence with .expired outcome (primary + optional secondary)
        consequenceStore.append(makeRecord(goal: goal, method: method, outcome: .expired))

        // Clear App Group fitness keys (primary + secondary)
        CompoundFitnessGoal.clearKeys(from: defaults)

        fitnessState = .expired
    }

    /// Builds a ConsequenceRecord that records the primary metric as the headline
    /// goal and captures the optional secondary alongside it.
    private func makeRecord(goal: CompoundFitnessGoal, method: TitheMethod, outcome: ConsequenceOutcome) -> ConsequenceRecord {
        ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: method,
            amountOrGoal: goal.primary.target,
            goalType: goal.primary.type,
            secondaryGoalType: goal.secondary?.type,
            secondaryAmountOrGoal: goal.secondary?.target,
            outcome: outcome
        )
    }

    /// Writes a compound two-day carry-forward debt to the App Group when the
    /// earn-back window expires unmet. Uses the injected `defaults` (the real App
    /// Group in production, an isolated suite under test) so the debt is read back
    /// by `FitnessDebtManager.loadActiveDebt()` without polluting global state in
    /// tests. The deficit for each metric is `target − last-known progress`.
    private func persistCarryForwardDebt(goal: CompoundFitnessGoal) {
        let startDate = Calendar.current.startOfDay(for: Date().addingTimeInterval(86_400))
        let weeklyBreakCount = defaults.integer(forKey: AppGroup.Keys.weeklyFitnessBreakCount)

        // `latestBreakDate` is the break INSTANT, not the midnight `startDate`
        // holds (founder ruling 2026-09-10, R11): the 48-hour earn-back window
        // runs from right now, when the earn-back window expired unmet, not
        // from tomorrow's midnight. `startDate` is unaffected.
        let debt = FitnessDebt(
            goalType: goal.primary.type,
            originalGoal: goal.primary.target,
            completedProgress: currentProgress,
            secondaryGoalType: goal.secondary?.type,
            secondaryOriginalGoal: goal.secondary?.target,
            secondaryCompletedProgress: goal.secondary == nil ? nil : currentSecondaryProgress,
            startDate: startDate,
            weeklyBreakCount: weeklyBreakCount,
            latestBreakDate: Date()
        )

        // Route through FitnessDebtManager rather than writing the key directly:
        // this path bypassed the single storage slot's only guard, so an expiring
        // earn-back erased a still-open carry-forward debt — the exact case the
        // "the debt extends" copy promises it will not. (audit P1)
        FitnessDebtManager.saveDebt(debt, defaults: defaults)
    }

    // MARK: - Attention Ledger Delta Stamps
    //
    // Additive writes to the two SchemaV4.FocusSession fields reserved for
    // the Attention Ledger (fitnessAtRedirectStart / fitnessAtUnlock).
    // Record-matching rules:
    //   start:  newest session by endedAt with outcome .earlyExit, ended
    //           within the last 6 hours, fitnessAtRedirectStart == nil.
    //   unlock: same criteria but fitnessAtUnlock == nil; if the matched
    //           record is missing its start stamp (the dual-write landed
    //           after startGoalPolling ran), it is backfilled from the
    //           snapshot taken at polling start so the pair stays coherent.
    // Every stamp is wrapped in its own do/catch with a log on failure —
    // a stamp miss NEVER touches the consequence flow.

    /// Seconds of lookback when matching the earlyExit session record.
    private static let stampLookbackSeconds: TimeInterval = 6 * 60 * 60

    /// Stamps `fitnessAtRedirectStart` on the session that opened this
    /// redirect-earned unlock window. No-op without a configured context or
    /// when no record matches (the dual-write may not have landed yet — the
    /// unlock stamp backfills from `redirectStartSnapshot` in that case).
    private func stampRedirectStart() {
        guard modelContext != nil, let snapshot = redirectStartSnapshot else { return }
        do {
            guard let session = try fetchStampCandidate(requireStartStamped: false) else { return }
            session.fitnessAtRedirectStart = snapshot
            try modelContext?.save()
        } catch {
            TitheLog.session.error("FitnessConsequenceService: redirect-start stamp failed — ledger fitness delta unavailable for this session: \(error)")
        }
    }

    /// Stamps `fitnessAtUnlock` on the same session when the goal is met.
    private func stampUnlock(value: Double) {
        guard modelContext != nil else { return }
        do {
            guard let session = try fetchStampCandidate(requireStartStamped: true)
                ?? fetchStampCandidate(requireStartStamped: false) else { return }
            if session.fitnessAtRedirectStart == nil {
                // Start stamp missed its window (dual-write race) — backfill
                // from the polling-start snapshot so the delta stays honest.
                guard let snapshot = redirectStartSnapshot else { return }
                session.fitnessAtRedirectStart = snapshot
            }
            session.fitnessAtUnlock = value
            try modelContext?.save()
        } catch {
            TitheLog.session.error("FitnessConsequenceService: unlock stamp failed — ledger fitness delta unavailable for this session: \(error)")
        }
    }

    /// Fetches the newest recent earlyExit session eligible for stamping.
    /// `requireStartStamped` selects between the unlock-stamp shape
    /// (start != nil, unlock == nil) and the start-stamp shape (start == nil).
    private func fetchStampCandidate(requireStartStamped: Bool) throws -> SchemaV4.FocusSession? {
        guard let context = modelContext else { return nil }
        let cutoff = Date().addingTimeInterval(-Self.stampLookbackSeconds)
        let earlyExitRaw = SessionOutcome.earlyExit.rawValue

        let predicate: Predicate<SchemaV4.FocusSession>
        if requireStartStamped {
            predicate = #Predicate<SchemaV4.FocusSession> {
                $0.outcome == earlyExitRaw
                    && $0.endedAt >= cutoff
                    && $0.fitnessAtRedirectStart != nil
                    && $0.fitnessAtUnlock == nil
            }
        } else {
            predicate = #Predicate<SchemaV4.FocusSession> {
                $0.outcome == earlyExitRaw
                    && $0.endedAt >= cutoff
                    && $0.fitnessAtRedirectStart == nil
                    && $0.fitnessAtUnlock == nil
            }
        }

        var descriptor = FetchDescriptor<SchemaV4.FocusSession>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.endedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    // MARK: - Helpers

    /// Returns the current HealthKit progress value for the given goal type.
    /// Delegates to the shared mapping on `HealthKitServiceProtocol` — the same
    /// metric→value switch used when seeding progress at session start.
    private func progressValue(for goal: FitnessGoal) -> Double {
        healthKitService.progress(for: goal)
    }
}
