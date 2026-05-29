import Foundation

// MARK: - ConsequenceOutcome

/// Describes the outcome of a triggered consequence.
enum ConsequenceOutcome: String, Codable, CaseIterable {
    /// The consequence was successfully executed (payment processed, donation made, fitness goal met).
    case completed
    /// The consequence is owed but has not been processed yet (e.g., nil method or deferred execution).
    case owed
    /// The consequence window expired without the user fulfilling the fitness goal.
    case expired
    /// The consequence has been triggered but is awaiting execution (in progress).
    case pending
}

// MARK: - FitnessGoalType

/// Identifies which fitness metric is tracked for a wellbeing-method consequence.
enum FitnessGoalType: String, Codable, CaseIterable {
    case steps
    case activeCalories
    case exerciseMinutes
    case specificWorkout
}

// MARK: - FitnessGoal

/// A specific fitness target with a metric type and numeric goal.
struct FitnessGoal: Codable, Equatable {
    let type: FitnessGoalType
    let target: Double
}

// MARK: - ConsequenceRecord

/// Records a single triggered consequence event.
/// Append-only — consequences are never mutated after recording, only accumulated.
struct ConsequenceRecord: Codable, Identifiable, Equatable {
    let id: UUID
    let triggeredAt: Date
    let method: TitheMethod
    let amountOrGoal: Double
    let goalType: FitnessGoalType?
    let outcome: ConsequenceOutcome
    /// ACH transfer ID from Plaid/backend — nil for non-savings consequences or pre-Phase 12 records.
    let transferId: String?
    /// ACH transfer status — "pending", "completed", "failed". Nil for non-savings or pre-Phase 12.
    let transferStatus: String?
    /// Timestamp the obligation was settled (an `.owed` record fulfilled via the
    /// Settlement flow). Nil = never settled / not applicable. A record is
    /// "outstanding" when `outcome == .owed && settledAt == nil`. Backward-compatible
    /// optional — pre-Settlement records decode with nil.
    let settledAt: Date?

    // MARK: - CodingKeys (backward-compatible — new fields use decodeIfPresent)

    enum CodingKeys: String, CodingKey {
        case id
        case triggeredAt
        case method
        case amountOrGoal
        case goalType
        case outcome
        case transferId
        case transferStatus
        case settledAt
    }

    // MARK: - Decodable (backward compatible)

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        triggeredAt = try container.decode(Date.self, forKey: .triggeredAt)
        method = try container.decode(TitheMethod.self, forKey: .method)
        amountOrGoal = try container.decode(Double.self, forKey: .amountOrGoal)
        goalType = try container.decodeIfPresent(FitnessGoalType.self, forKey: .goalType)
        outcome = try container.decode(ConsequenceOutcome.self, forKey: .outcome)
        transferId = try container.decodeIfPresent(String.self, forKey: .transferId)
        transferStatus = try container.decodeIfPresent(String.self, forKey: .transferStatus)
        settledAt = try container.decodeIfPresent(Date.self, forKey: .settledAt)
    }

    // MARK: - Memberwise init

    init(
        id: UUID,
        triggeredAt: Date,
        method: TitheMethod,
        amountOrGoal: Double,
        goalType: FitnessGoalType?,
        outcome: ConsequenceOutcome,
        transferId: String? = nil,
        transferStatus: String? = nil,
        settledAt: Date? = nil
    ) {
        self.id = id
        self.triggeredAt = triggeredAt
        self.method = method
        self.amountOrGoal = amountOrGoal
        self.goalType = goalType
        self.outcome = outcome
        self.transferId = transferId
        self.transferStatus = transferStatus
        self.settledAt = settledAt
    }

    // MARK: - Outstanding

    /// True when this record represents an unfulfilled obligation: it was owed
    /// and has not been settled. Fitness consequences never produce a money-owed
    /// state, so in practice this is only savings/charity. The Settlement flow
    /// reads this to surface and clear standing obligations.
    var isOutstanding: Bool {
        outcome == .owed && settledAt == nil
    }

    // MARK: - Copy with Updated Transfer Status

    /// Returns a new ConsequenceRecord with `transferStatus` and `outcome` replaced.
    /// Preserves immutability — the original record is unchanged. Used by
    /// `ConsequenceService.checkPendingTransfers()` on app foreground to reconcile
    /// a Dwolla transfer's terminal state into a previously-pending record.
    ///
    /// `clearSettled` is set when a previously-settled obligation's underlying
    /// transfer later fails on the rail (Dwolla cancels / returns a failed status).
    /// In that case the obligation isn't actually fulfilled — settlement is
    /// integrity-bound to the money moving — and the record must revert to
    /// outstanding. Default `false` preserves the existing fresh-tithe reconcile
    /// behavior (never sets settledAt in the first place).
    func updatingTransferStatus(_ newStatus: String, outcome newOutcome: ConsequenceOutcome, clearSettled: Bool = false) -> ConsequenceRecord {
        ConsequenceRecord(
            id: id,
            triggeredAt: triggeredAt,
            method: method,
            amountOrGoal: amountOrGoal,
            goalType: goalType,
            outcome: newOutcome,
            transferId: transferId,
            transferStatus: newStatus,
            settledAt: clearSettled ? nil : settledAt
        )
    }

    // MARK: - Copy as Settled

    /// Returns a new ConsequenceRecord marking this owed obligation as fulfilled.
    /// Outcome flips to `.completed` and `settledAt` is stamped. Transfer fields
    /// are updated for the savings path (a fresh transfer ran); charity settlement
    /// passes them through nil. `at` is injected rather than read from `Date()`
    /// inline so the marking method stays pure and testable.
    func markingSettled(at date: Date, transferId newTransferId: String? = nil, transferStatus newStatus: String? = nil) -> ConsequenceRecord {
        ConsequenceRecord(
            id: id,
            triggeredAt: triggeredAt,
            method: method,
            amountOrGoal: amountOrGoal,
            goalType: goalType,
            outcome: .completed,
            transferId: newTransferId ?? transferId,
            transferStatus: newStatus ?? transferStatus,
            settledAt: date
        )
    }
}
