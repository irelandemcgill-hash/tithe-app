import Foundation

// MARK: - ConsequenceServiceProtocol

/// Abstraction for triggering consequences — allows SessionService to depend on this
/// interface without coupling to the concrete ConsequenceService.
protocol ConsequenceServiceProtocol {
    func trigger(method: TitheMethod?, titheAmount: Double, fitnessGoal: FitnessGoal?, sessionScheduledEnd: Date) async
}

// MARK: - ConsequenceService

/// Orchestrates consequence dispatch based on the user's TitheMethod.
///
/// Routes:
///   .future   → savings handler (bank transfer / savings jar)
///   .cause    → charity handler (donation)
///   .wellbeing → fitness handler (workout goal)
///   nil       → records consequence as .owed, no dispatch
///
/// All dispatch callbacks are injected via closures so the service is testable
/// without depending on DonationService, HealthKitService, or external SDKs.
@MainActor
final class ConsequenceService: ObservableObject, ConsequenceServiceProtocol {

    // MARK: - Published State

    @Published private(set) var lastOutcome: ConsequenceOutcome?

    // MARK: - Dependencies

    private let consequenceStore: ConsequenceStore
    private let onTriggerSavings: (Double) async -> Void
    private let onTriggerCharity: (Double) async -> Void
    private let onTriggerFitness: (FitnessGoal?, Date) async -> Void

    // MARK: - Initializer

    init(
        consequenceStore: ConsequenceStore = ConsequenceStore(),
        onTriggerSavings: @escaping (Double) async -> Void = { _ in },
        onTriggerCharity: @escaping (Double) async -> Void = { _ in },
        onTriggerFitness: @escaping (FitnessGoal?, Date) async -> Void = { _, _ in }
    ) {
        self.consequenceStore = consequenceStore
        self.onTriggerSavings = onTriggerSavings
        self.onTriggerCharity = onTriggerCharity
        self.onTriggerFitness = onTriggerFitness
    }

    // MARK: - Trigger

    /// Dispatches the consequence based on the user's TitheMethod and records the outcome.
    ///
    /// - Parameters:
    ///   - method: The TitheMethod selected during onboarding. Nil is handled defensively.
    ///   - titheAmount: The dollar amount configured for savings/charity paths.
    ///   - fitnessGoal: The fitness target for the wellbeing path (ignored for other methods).
    ///   - sessionScheduledEnd: The wall-clock end time of the session (used by fitness path).
    func trigger(method: TitheMethod?, titheAmount: Double, fitnessGoal: FitnessGoal?, sessionScheduledEnd: Date) async {
        guard let method = method else {
            // Nil method — record as owed and return without crashing
            let record = ConsequenceRecord(
                id: UUID(),
                triggeredAt: Date(),
                method: .future,  // fallback — no method selected
                amountOrGoal: titheAmount,
                goalType: nil,
                outcome: .owed
            )
            consequenceStore.append(record)
            lastOutcome = .owed
            return
        }

        switch method {
        case .future:
            await onTriggerSavings(titheAmount)
            let record = ConsequenceRecord(
                id: UUID(),
                triggeredAt: Date(),
                method: .future,
                amountOrGoal: titheAmount,
                goalType: nil,
                outcome: .pending
            )
            consequenceStore.append(record)
            lastOutcome = .pending

        case .cause:
            await onTriggerCharity(titheAmount)
            let record = ConsequenceRecord(
                id: UUID(),
                triggeredAt: Date(),
                method: .cause,
                amountOrGoal: titheAmount,
                goalType: nil,
                outcome: .pending
            )
            consequenceStore.append(record)
            lastOutcome = .pending

        case .wellbeing:
            await onTriggerFitness(fitnessGoal, sessionScheduledEnd)
            let goalTarget = fitnessGoal?.target ?? 0
            let record = ConsequenceRecord(
                id: UUID(),
                triggeredAt: Date(),
                method: .wellbeing,
                amountOrGoal: goalTarget,
                goalType: fitnessGoal?.type,
                outcome: .pending
            )
            consequenceStore.append(record)
            lastOutcome = .pending
        }
    }
}
