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
    static let witnessLaunchDate: Date = {
        #if DEBUG
        // Verification-only (the TITHE_START_SCREEN convention): lets the
        // seven-card capture seed states that need history older than the
        // real launch (a lapsed window needs 7 elapsed days). Absent in
        // every test and in release. Removed by the ios-clean pass.
        if let raw = ProcessInfo.processInfo.environment["TITHE_WITNESS_LAUNCH_EPOCH"],
           let epoch = TimeInterval(raw) {
            return Date(timeIntervalSince1970: epoch)
        }
        #endif
        return Date(timeIntervalSince1970: 1_787_482_000) // 2026-08-23T10:46:40Z — the Slice 2+3+4 deploy moment
    }()

    /// ONE clock: the rule's window, measured from the moment incurred. The
    /// member's claim extends nothing.
    static func windowCloses(for record: ConsequenceRecord) -> Date {
        record.triggeredAt.addingTimeInterval(Double(WitnessRule.windowDays) * 86_400)
    }

    /// Whether the witness can no longer see a settling transfer for this
    /// record, at any bank, ever. The backend rule's deadline is the same
    /// arithmetic (`backend/functions/witnessRule.js:95-96`, `incurredAt +
    /// WINDOW_DAYS`), so past this moment a later transfer is refused however
    /// many times the member retries.
    ///
    /// FD-123(b), PROPOSED 2026-09-19 — NOT YET RULED IN CODE BY THE FOUNDER.
    /// Day 7 inclusive is still open, exactly as `state(of:)` reads it.
    static func windowHasPassed(for record: ConsequenceRecord, now: Date) -> Bool {
        now > windowCloses(for: record)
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

    // MARK: - Transitions (each returns a NEW record; slot into
    // ConsequenceStore.update(id:mutate:))

    private static func copy(_ r: ConsequenceRecord,
                             outcome: ConsequenceOutcome? = nil,
                             settledAt: Date?? = nil,
                             claimedAt: Date?? = nil,
                             witnessedTransactionID: String?? = nil,
                             witnessWasPending: Bool?? = nil,
                             attestedAt: Date?? = nil,
                             lapsedAt: Date?? = nil) -> ConsequenceRecord {
        ConsequenceRecord(
            id: r.id, triggeredAt: r.triggeredAt, method: r.method,
            amountOrGoal: r.amountOrGoal, goalType: r.goalType,
            secondaryGoalType: r.secondaryGoalType, secondaryAmountOrGoal: r.secondaryAmountOrGoal,
            outcome: outcome ?? r.outcome,
            transferId: r.transferId, transferStatus: r.transferStatus,
            settledAt: settledAt ?? r.settledAt,
            transferSessionId: r.transferSessionId,
            claimedAt: claimedAt ?? r.claimedAt,
            witnessedTransactionID: witnessedTransactionID ?? r.witnessedTransactionID,
            witnessWasPending: witnessWasPending ?? r.witnessWasPending,
            attestedAt: attestedAt ?? r.attestedAt,
            lapsedAt: lapsedAt ?? r.lapsedAt)
    }

    /// "I've made the transfer." A word — it never settles.
    static func claim(_ record: ConsequenceRecord, now: Date) -> ConsequenceRecord {
        copy(record, claimedAt: .some(now))
    }

    /// A witnessed match settles the obligation.
    static func apply(_ match: WitnessMatch, to record: ConsequenceRecord, now: Date) -> ConsequenceRecord {
        copy(record, outcome: .completed, settledAt: .some(now),
             witnessedTransactionID: .some(match.transactionID),
             witnessWasPending: .some(match.wasPending))
    }

    /// The window closed with nothing seen: back to outstanding, gate re-engaged.
    static func lapse(_ record: ConsequenceRecord, now: Date) -> ConsequenceRecord {
        copy(record, claimedAt: .some(nil), lapsedAt: .some(now))
    }

    /// The posted form contradicted the match: the integrity-bound revert.
    static func withdraw(_ record: ConsequenceRecord) -> ConsequenceRecord {
        copy(record, outcome: .owed, settledAt: .some(nil), claimedAt: .some(nil),
             witnessedTransactionID: .some(nil), witnessWasPending: .some(nil))
    }

    /// C-5 (ENG-3 C-2's client half; founder conversion, register §T addendum 60). What the
    /// witness's answer for an obligation the check was NOT about does to that obligation.
    /// nil leaves the record alone.
    ///
    /// Narrower than the primary's handling on purpose. A withdrawal reverts only a record
    /// settled on a PENDING sighting: the only kind the server can take back. A match settles
    /// only an open record, or moves a pending-held one to a DIFFERENT transaction (its posted
    /// form, `index.js` P1-1). A posted or attested settlement is never touched.
    static func applyOther(_ outcome: WitnessCheckResponse.Outcome,
                           to record: ConsequenceRecord, now: Date) -> ConsequenceRecord? {
        guard record.method == .future else { return nil }
        let current = state(of: record, now: now)
        let heldOnPending = current == .verified && record.witnessWasPending == true
        switch outcome {
        case .withdrawn:
            return heldOnPending ? withdraw(record) : nil
        case .match(let match), .updated(let match):
            guard match.obligationID == record.id.uuidString else { return nil }
            switch current {
            case .outstanding, .pendingWitness, .lapsed:
                return apply(match, to: record, now: now)
            case .verified:
                guard heldOnPending, match.transactionID != record.witnessedTransactionID else { return nil }
                return apply(match, to: record, now: now)
            case .notAnObligation, .attested:
                return nil
            }
        case .noMatch, .notConsented, .unknown:
            return nil
        }
    }

    /// Ruling C. Returns nil — refused — where the witness can operate AND can
    /// still see a transfer.
    ///
    /// FD-123(b), founder 2026-09-19: "Once the 7-day window has passed, the
    /// member may confirm on their word (the existing attest path)." Ruling C
    /// assumed the witness would eventually see the transfer; past the window
    /// it cannot, at any bank, so the word is the only route left and refusing
    /// it locks a paying member out of their own app with no expiry. The
    /// window, not the claim: a member who never tapped "I've made the
    /// transfer" is `.outstanding` rather than `.lapsed` and is just as unable
    /// to be witnessed on day 8.
    static func attest(_ record: ConsequenceRecord, capability: WitnessCapability, now: Date) -> ConsequenceRecord? {
        guard canAttest(capability) || windowHasPassed(for: record, now: now) else { return nil }
        return copy(record, outcome: .completed, settledAt: .some(now), attestedAt: .some(now))
    }
}
