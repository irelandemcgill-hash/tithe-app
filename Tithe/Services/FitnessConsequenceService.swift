import Foundation
import Combine
import ManagedSettings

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
        fitnessState = .idle
        currentProgress = 0
        currentSecondaryProgress = 0
        targetGoal = 0
        targetSecondaryGoal = 0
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

        // The window closed unmet → the deficit carries forward as a 3-day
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

    /// Writes a compound 3-day carry-forward debt to the App Group when the
    /// earn-back window expires unmet. Uses the injected `defaults` (the real App
    /// Group in production, an isolated suite under test) so the debt is read back
    /// by `FitnessDebtManager.loadActiveDebt()` without polluting global state in
    /// tests. The deficit for each metric is `target − last-known progress`.
    private func persistCarryForwardDebt(goal: CompoundFitnessGoal) {
        let startDate = Calendar.current.startOfDay(for: Date().addingTimeInterval(86_400))
        let weeklyBreakCount = defaults.integer(forKey: AppGroup.Keys.weeklyFitnessBreakCount)

        let debt = FitnessDebt(
            goalType: goal.primary.type,
            originalGoal: goal.primary.target,
            completedProgress: currentProgress,
            secondaryGoalType: goal.secondary?.type,
            secondaryOriginalGoal: goal.secondary?.target,
            secondaryCompletedProgress: goal.secondary == nil ? nil : currentSecondaryProgress,
            startDate: startDate,
            weeklyBreakCount: weeklyBreakCount
        )

        if let data = try? JSONEncoder().encode(debt) {
            defaults.set(data, forKey: AppGroup.Keys.activeFitnessDebt)
        }
    }

    // MARK: - Helpers

    /// Returns the current HealthKit progress value for the given goal type.
    private func progressValue(for goal: FitnessGoal) -> Double {
        switch goal.type {
        case .steps:
            return healthKitService.stepsToday
        case .activeCalories:
            return healthKitService.activeCaloriesToday
        case .exerciseMinutes:
            return healthKitService.exerciseMinutesToday
        case .specificWorkout:
            // Not numeric — return 0 (goal met check uses hasCompletedWorkoutToday)
            return 0
        }
    }
}
