import Foundation

// MARK: - ObligationState

/// The lifecycle of a money obligation under Ruling H, DERIVED from a
/// record's facts — never stored. Spec: witness Slice 4 §4.
enum ObligationState: Equatable {
    /// Fitness, expired, or a fresh completed record — nothing is owed.
    case notAnObligation
    /// Owed, unclaimed. GATES the next session.
    case outstanding
    /// The member said "I've made the transfer"; the window is open; the
    /// witness keeps looking. Gate lifted.
    case pendingWitness
    /// Settled by a witnessed match (or, for charity, by its own round trip).
    case verified
    /// The claim's window closed with nothing seen. GATES again.
    case lapsed
    /// Ruling C: self-reported where the witness could not operate. Settled
    /// for the member; unverified forever; never counted publicly.
    case attested
}

// MARK: - WitnessCapability

/// Whether the witness can structurally operate on the member's item —
/// computed SERVER-SIDE from facts and returned by witnessCheck. The client
/// never infers it. Attestation is offered only when this is not .available.
enum WitnessCapability: String, Codable, Equatable {
    case available
    case notConsented
    case refreshUnsupported
    case noDestination
    case itemDisconnected
}

// MARK: - ObligationPolicy

/// Pure. No I/O, no clock of its own. Every decision the consequence moment
/// makes lives here and is table-tested + mutation-verified
/// (ObligationPolicyTests), the WitnessRule discipline.
enum ObligationPolicy {

    /// Obligations incurred before the witness shipped never gate (spec §10).
    /// Set to the merge day of this slice; a surprise lockout on upgrade is
    /// the wrong first impression of the mechanic.
    static let witnessLaunchDate = Date(timeIntervalSince1970: 1_787_400_000) // 2026-08-22T12:00:00Z

    /// ONE clock: the rule's window, measured from the moment incurred. The
    /// member's claim extends nothing.
    static func windowCloses(for record: ConsequenceRecord) -> Date {
        record.triggeredAt.addingTimeInterval(Double(WitnessRule.windowDays) * 86_400)
    }

    static func state(of record: ConsequenceRecord, now: Date) -> ObligationState {
        // Fitness never owes money; expired and fresh-completed owe nothing.
        guard record.method != .wellbeing, record.outcome != .expired else { return .notAnObligation }
        if record.settledAt != nil {
            return record.attestedAt != nil ? .attested : .verified
        }
        guard record.outcome == .owed else { return .notAnObligation }
        guard record.claimedAt != nil else { return .outstanding }
        return now <= windowCloses(for: record) ? .pendingWitness : .lapsed
    }

    /// The teeth (S4-1): any money obligation outstanding or lapsed blocks the
    /// next session — except those incurred before the witness shipped.
    static func gatesNextSession(records: [ConsequenceRecord], now: Date) -> Bool {
        records.contains { record in
            guard record.triggeredAt >= witnessLaunchDate else { return false }
            switch state(of: record, now: now) {
            case .outstanding, .lapsed: return true
            case .notAnObligation, .pendingWitness, .verified, .attested: return false
            }
        }
    }

    /// Ruling C as code: attestation only where the witness structurally
    /// cannot operate.
    static func canAttest(_ capability: WitnessCapability) -> Bool {
        switch capability {
        case .available: return false
        case .notConsented, .refreshUnsupported, .noDestination, .itemDisconnected: return true
        }
    }

    /// Only a witnessed settlement reaches a number shown to everyone.
    static func countsTowardPublicTotal(_ record: ConsequenceRecord, now: Date) -> Bool {
        state(of: record, now: now) == .verified && record.witnessedTransactionID != nil
    }
}
