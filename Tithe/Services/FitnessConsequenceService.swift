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
        case tracking(goal: FitnessGoal, scheduledEnd: Date)
        case completed
        case expired

        static func == (lhs: FitnessState, rhs: FitnessState) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle): return true
            case (.completed, .completed): return true
            case (.expired, .expired): return true
            case (.tracking(let g1, let s1), .tracking(let g2, let s2)):
                return g1.type == g2.type && g1.target == g2.target && s1 == s2
            default: return false
            }
        }
    }

    // MARK: - Published State

    @Published private(set) var fitnessState: FitnessState = .idle
    @Published private(set) var currentProgress: Double = 0
    @Published private(set) var targetGoal: Double = 0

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
    ///   - goal: The FitnessGoal the user must meet to clear shields.
    ///   - scheduledEnd: The session's original end time — shields clear at this time if goal unmet.
    ///   - method: The TitheMethod (expected .wellbeing) for ConsequenceRecord tagging.
    func startGoalPolling(goal: FitnessGoal, scheduledEnd: Date, method: TitheMethod) {
        // Cancel any existing polling
        pollingCancellable?.cancel()
        pollingCancellable = nil

        currentMethod = method
        fitnessState = .tracking(goal: goal, scheduledEnd: scheduledEnd)
        targetGoal = goal.target
        isPollingActive = true

        // Write initial App Group fitness keys immediately (before first tick)
        defaults.set(0.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        defaults.set(goal.target, forKey: AppGroup.Keys.fitnessGoalTarget)
        defaults.set(goal.type.rawValue, forKey: AppGroup.Keys.fitnessGoalType)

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
        targetGoal = 0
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

    private func performPollTick(goal: FitnessGoal, scheduledEnd: Date) async {
        guard isPollingActive else { return }

        // 1. Check expiry first — scheduledEnd takes priority
        if Date() >= scheduledEnd {
            await handleExpired(goal: goal, method: currentMethod)
            return
        }

        // 2. Refresh HealthKit data
        await healthKitService.refreshAll()

        // 3. Update currentProgress based on goal type
        let progress = progressValue(for: goal)
        currentProgress = progress

        // 4. Write progress to App Group for ShieldConfigExtension
        defaults.set(progress, forKey: AppGroup.Keys.fitnessGoalCurrent)

        // 5. Check if goal is met
        if healthKitService.hasFulfilledFitnessGoal(goal) {
            await handleGoalMet(goal: goal, method: currentMethod)
        }
    }

    // MARK: - Terminal Handlers

    private func handleGoalMet(goal: FitnessGoal, method: TitheMethod) async {
        guard isPollingActive else { return }  // guard against double-firing

        isPollingActive = false
        pollingCancellable?.cancel()
        pollingCancellable = nil

        // Clear shields — user earned their way out
        ManagedSettingsStore(named: .titheSession).clearAllSettings()

        // Record consequence with .completed outcome
        let record = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: method,
            amountOrGoal: goal.target,
            goalType: goal.type,
            outcome: .completed
        )
        consequenceStore.append(record)

        // Clear App Group fitness keys
        clearFitnessAppGroupKeys()

        fitnessState = .completed
    }

    private func handleExpired(goal: FitnessGoal, method: TitheMethod) async {
        guard isPollingActive else { return }  // guard against double-firing

        isPollingActive = false
        pollingCancellable?.cancel()
        pollingCancellable = nil

        // Note: DeviceActivityMonitorExtension.intervalDidEnd may have already cleared shields.
        // We do NOT double-clear here to avoid interfering with extension lifecycle.
        // If shields are still up for any reason, caller (TitheApp) handles the transition.

        // Record consequence with .expired outcome
        let record = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: method,
            amountOrGoal: goal.target,
            goalType: goal.type,
            outcome: .expired
        )
        consequenceStore.append(record)

        // Clear App Group fitness keys
        clearFitnessAppGroupKeys()

        fitnessState = .expired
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

    /// Removes fitness tracking keys from App Group after polling ends.
    private func clearFitnessAppGroupKeys() {
        defaults.removeObject(forKey: AppGroup.Keys.fitnessGoalCurrent)
        defaults.removeObject(forKey: AppGroup.Keys.fitnessGoalTarget)
        defaults.removeObject(forKey: AppGroup.Keys.fitnessGoalType)
    }
}
