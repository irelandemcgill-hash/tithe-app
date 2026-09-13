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

// MARK: - CompoundFitnessGoal

/// A fitness consequence goal that is always a required `primary` metric and may
/// also carry an optional `secondary` metric. When `secondary` is present the
/// shields clear only when BOTH are met (compound AND) — see
/// `FitnessConsequenceService.startGoalPolling`.
///
/// Steps is always the primary goal; active minutes (HealthKit exercise minutes)
/// is the optional secondary, configured on Screen11_FitnessConfig and persisted
/// via OnboardingStore. `FitnessGoal` cannot nest itself (value types can't
/// recursively contain themselves), so the compound shape lives in this wrapper
/// rather than as a `FitnessGoal.secondary` field.
struct CompoundFitnessGoal: Codable, Equatable {
    let primary: FitnessGoal
    /// Optional second metric that must ALSO be met. nil = single-goal session.
    let secondary: FitnessGoal?

    /// All configured goals, primary first. One element when single-goal.
    var goals: [FitnessGoal] {
        secondary.map { [primary, $0] } ?? [primary]
    }

    init(primary: FitnessGoal, secondary: FitnessGoal? = nil) {
        self.primary = primary
        self.secondary = secondary
    }

    // MARK: - Onboarding Factory

    /// Builds the per-session compound goal from the member's config in the App
    /// Group. Build 24 (founder ruling, build-23 walk): the primary metric is
    /// MEMBER-CHOSEN — steps, calories, workouts, or minutes — no longer
    /// hardcoded to steps. Targets clamp to FitnessGoalPolicy bands. Active
    /// minutes stays available as the optional secondary (skipped when it IS
    /// the primary). Absent keys fall back to each band's floor.
    static func fromOnboarding(_ defaults: UserDefaults = AppGroup.defaults) -> CompoundFitnessGoal? {
        // Task 10 (OB-2, controller ruling R-T10-1) — force-migrate a legacy
        // steps+minutes compound goal-config record to steps-primary before
        // reading it. See `FitnessGoalMigration`'s doc comment for the exact
        // signature it targets and the hard boundary it respects (goal
        // CONFIG only — never the consequence ledger or an in-flight
        // obligation). A no-op for every member who is not that exact
        // legacy shape, so this is safe on every call.
        FitnessGoalMigration.migrateLegacyCompoundGoalIfNeeded(defaults)

        func clamped(_ key: String, _ floor: Int, _ cap: Int) -> Int {
            let v = defaults.object(forKey: key) != nil ? defaults.integer(forKey: key) : floor
            return min(max(v, floor), cap)
        }
        let primaryType = FitnessGoalType(
            rawValue: defaults.string(forKey: AppGroup.Keys.fitnessPrimaryType) ?? ""
        ) ?? .steps
        let target: Int
        switch primaryType {
        case .steps:
            target = clamped(AppGroup.Keys.stepsBenchmark, FitnessGoalPolicy.stepsFloor, FitnessGoalPolicy.stepsCap)
        case .activeCalories:
            target = clamped(AppGroup.Keys.caloriesBenchmark, FitnessGoalPolicy.caloriesFloor, FitnessGoalPolicy.caloriesCap)
        case .exerciseMinutes:
            target = clamped(AppGroup.Keys.activeMinutesBenchmark, FitnessGoalPolicy.minutesFloor, FitnessGoalPolicy.minutesCap)
        case .specificWorkout:
            target = clamped(AppGroup.Keys.workoutsBenchmark, FitnessGoalPolicy.workoutsFloor, FitnessGoalPolicy.workoutsCap)
        }
        guard target > 0 else { return nil }
        let primary = FitnessGoal(type: primaryType, target: Double(target))

        guard primaryType != .exerciseMinutes,
              defaults.bool(forKey: AppGroup.Keys.activeMinutesEnabled) else {
            return CompoundFitnessGoal(primary: primary, secondary: nil)
        }
        let minutes = clamped(AppGroup.Keys.activeMinutesBenchmark, FitnessGoalPolicy.minutesFloor, FitnessGoalPolicy.minutesCap)
        return CompoundFitnessGoal(primary: primary, secondary: FitnessGoal(type: .exerciseMinutes, target: Double(minutes)))
    }

    // MARK: - App Group Persistence

    /// Writes the primary and (when present) secondary goal to the App Group fitness
    /// keys so the shield extension and exit decision UI can read both. Secondary
    /// keys are removed when there is no secondary goal, so stale values from a
    /// previous compound session never leak into a later single-goal session.
    func persist(
        to defaults: UserDefaults = AppGroup.defaults,
        primaryCurrent: Double = 0,
        secondaryCurrent: Double = 0
    ) {
        defaults.set(primaryCurrent, forKey: AppGroup.Keys.fitnessGoalCurrent)
        defaults.set(primary.target, forKey: AppGroup.Keys.fitnessGoalTarget)
        defaults.set(primary.type.rawValue, forKey: AppGroup.Keys.fitnessGoalType)

        if let secondary {
            defaults.set(secondaryCurrent, forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent)
            defaults.set(secondary.target, forKey: AppGroup.Keys.fitnessGoalSecondaryTarget)
            defaults.set(secondary.type.rawValue, forKey: AppGroup.Keys.fitnessGoalSecondaryType)
        } else {
            CompoundFitnessGoal.clearSecondaryKeys(from: defaults)
        }
    }

    /// Removes every fitness tracking key (primary + secondary) from the App Group.
    static func clearKeys(from defaults: UserDefaults = AppGroup.defaults) {
        defaults.removeObject(forKey: AppGroup.Keys.fitnessGoalCurrent)
        defaults.removeObject(forKey: AppGroup.Keys.fitnessGoalTarget)
        defaults.removeObject(forKey: AppGroup.Keys.fitnessGoalType)
        clearSecondaryKeys(from: defaults)
    }

    /// Removes only the secondary fitness keys.
    static func clearSecondaryKeys(from defaults: UserDefaults) {
        defaults.removeObject(forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent)
        defaults.removeObject(forKey: AppGroup.Keys.fitnessGoalSecondaryTarget)
        defaults.removeObject(forKey: AppGroup.Keys.fitnessGoalSecondaryType)
    }
}

// MARK: - ConsequenceRecord

/// Records a single triggered consequence event.
/// Append-only — consequences are never mutated after recording, only accumulated.
///
/// `Hashable` (obligation plan Task 2): `RedesignFulfillFlow`'s push uses SwiftUI's
/// `navigationDestination(item:)`, which requires `Hashable`, not only `Identifiable`.
/// Synthesized — every stored field below is itself `Hashable` (`UUID`, `Date`, the three
/// raw-value enums, `Double`/`String`/`Bool` and their optionals) — so this adds no custom
/// `hash(into:)` and changes no existing behavior (`==` was already synthesized the same way).
struct ConsequenceRecord: Codable, Identifiable, Equatable, Hashable {
    let id: UUID
    let triggeredAt: Date
    let method: TitheMethod
    let amountOrGoal: Double
    let goalType: FitnessGoalType?
    /// Optional secondary fitness metric for a compound wellbeing goal (e.g. active
    /// minutes alongside steps). Nil for money consequences, single-goal fitness,
    /// or pre-compound records. Backward-compatible — decoded with decodeIfPresent.
    let secondaryGoalType: FitnessGoalType?
    /// Target for the secondary fitness metric. Nil whenever `secondaryGoalType` is nil.
    let secondaryAmountOrGoal: Double?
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
    /// The sessionId used for the Dwolla initiate attempt (2026-07, task #1).
    /// When a response is lost after a successful POST, the record is saved
    /// `.owed` with a nil `transferId` — this field lets Settlement retry with
    /// the SAME Dwolla Idempotency-Key instead of minting a new one, so the
    /// retry replays the original transfer rather than double-debiting.
    /// Nil for non-savings records, records where no initiate was attempted,
    /// and pre-task-#1 records (backward-compatible decodeIfPresent).
    let transferSessionId: String?

    // MARK: - Witness facts (Slice 4). State is DERIVED from these by
    // ObligationPolicy; there is no stored state enum, so a record can never
    // be in a state its facts do not support. All optional, all
    // decodeIfPresent — the settledAt discipline.
    /// The member's "I've made the transfer". Lifts the gate provisionally.
    let claimedAt: Date?
    /// The witnessed credit that settled this obligation.
    let witnessedTransactionID: String?
    /// Whether that credit was still pending when matched — a posted form can
    /// later contradict it (withdraw).
    let witnessWasPending: Bool?
    /// Ruling C: self-reported where the witness could not operate. Permanent.
    let attestedAt: Date?
    /// The last window close that found nothing. Gate re-engaged.
    let lapsedAt: Date?

    // MARK: - CodingKeys (backward-compatible — new fields use decodeIfPresent)

    enum CodingKeys: String, CodingKey {
        case id
        case triggeredAt
        case method
        case amountOrGoal
        case goalType
        case secondaryGoalType
        case secondaryAmountOrGoal
        case outcome
        case transferId
        case transferStatus
        case settledAt
        case transferSessionId
        case claimedAt
        case witnessedTransactionID
        case witnessWasPending
        case attestedAt
        case lapsedAt
    }

    // MARK: - Decodable (backward compatible)

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        triggeredAt = try container.decode(Date.self, forKey: .triggeredAt)
        method = try container.decode(TitheMethod.self, forKey: .method)
        amountOrGoal = try container.decode(Double.self, forKey: .amountOrGoal)
        goalType = try container.decodeIfPresent(FitnessGoalType.self, forKey: .goalType)
        secondaryGoalType = try container.decodeIfPresent(FitnessGoalType.self, forKey: .secondaryGoalType)
        secondaryAmountOrGoal = try container.decodeIfPresent(Double.self, forKey: .secondaryAmountOrGoal)
        outcome = try container.decode(ConsequenceOutcome.self, forKey: .outcome)
        transferId = try container.decodeIfPresent(String.self, forKey: .transferId)
        transferStatus = try container.decodeIfPresent(String.self, forKey: .transferStatus)
        settledAt = try container.decodeIfPresent(Date.self, forKey: .settledAt)
        transferSessionId = try container.decodeIfPresent(String.self, forKey: .transferSessionId)
        claimedAt = try container.decodeIfPresent(Date.self, forKey: .claimedAt)
        witnessedTransactionID = try container.decodeIfPresent(String.self, forKey: .witnessedTransactionID)
        witnessWasPending = try container.decodeIfPresent(Bool.self, forKey: .witnessWasPending)
        attestedAt = try container.decodeIfPresent(Date.self, forKey: .attestedAt)
        lapsedAt = try container.decodeIfPresent(Date.self, forKey: .lapsedAt)
    }

    // MARK: - Memberwise init

    init(
        id: UUID,
        triggeredAt: Date,
        method: TitheMethod,
        amountOrGoal: Double,
        goalType: FitnessGoalType?,
        secondaryGoalType: FitnessGoalType? = nil,
        secondaryAmountOrGoal: Double? = nil,
        outcome: ConsequenceOutcome,
        transferId: String? = nil,
        transferStatus: String? = nil,
        settledAt: Date? = nil,
        transferSessionId: String? = nil,
        claimedAt: Date? = nil,
        witnessedTransactionID: String? = nil,
        witnessWasPending: Bool? = nil,
        attestedAt: Date? = nil,
        lapsedAt: Date? = nil
    ) {
        self.id = id
        self.triggeredAt = triggeredAt
        self.method = method
        self.amountOrGoal = amountOrGoal
        self.goalType = goalType
        self.secondaryGoalType = secondaryGoalType
        self.secondaryAmountOrGoal = secondaryAmountOrGoal
        self.outcome = outcome
        self.transferId = transferId
        self.transferStatus = transferStatus
        self.settledAt = settledAt
        self.transferSessionId = transferSessionId
        self.claimedAt = claimedAt
        self.witnessedTransactionID = witnessedTransactionID
        self.witnessWasPending = witnessWasPending
        self.attestedAt = attestedAt
        self.lapsedAt = lapsedAt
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
            secondaryGoalType: secondaryGoalType,
            secondaryAmountOrGoal: secondaryAmountOrGoal,
            outcome: newOutcome,
            transferId: transferId,
            transferStatus: newStatus,
            settledAt: clearSettled ? nil : settledAt,
            transferSessionId: transferSessionId,
            claimedAt: claimedAt,
            witnessedTransactionID: witnessedTransactionID,
            witnessWasPending: witnessWasPending,
            attestedAt: attestedAt,
            lapsedAt: lapsedAt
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
            secondaryGoalType: secondaryGoalType,
            secondaryAmountOrGoal: secondaryAmountOrGoal,
            outcome: .completed,
            transferId: newTransferId ?? transferId,
            transferStatus: newStatus ?? transferStatus,
            settledAt: date,
            transferSessionId: transferSessionId,
            claimedAt: claimedAt,
            witnessedTransactionID: witnessedTransactionID,
            witnessWasPending: witnessWasPending,
            attestedAt: attestedAt,
            lapsedAt: lapsedAt
        )
    }
}
