import Foundation

// MARK: - WitnessRule

/// Decides whether an observed credit is the transfer that settles a given
/// obligation. Pure: no network, no persistence, no clock of its own.
///
/// Tithe never initiates, transmits, holds, or instructs (founder ruling H).
/// This rule reads a movement the member already made at their own bank.
enum WitnessRule {

    /// How long after incurring an obligation a settling transfer will be
    /// recognised. FOUNDER-TUNABLE — change this one number.
    ///
    /// Seven days covers "I'll do it this weekend" without widening the
    /// collision surface: stakes are $10–$200 in $5 steps, so an unrelated
    /// transfer of the identical amount is plausible rather than theoretical,
    /// and every extra day admits more of them.
    static let windowDays = 7

    /// How far BEFORE the obligation a candidate may be dated and still settle
    /// it. FOUNDER-TUNABLE — change this one number, IN BOTH LANGUAGES.
    ///
    /// PROPOSED (FD-123(a), 2026-09-19) — NOT YET RULED BY THE FOUNDER.
    ///
    /// Why a whole day rather than flooring `incurredAt` to its own UTC day:
    /// Plaid's `date` is the BANK's local posting date, and an exit at 9 PM
    /// Eastern is already the NEXT UTC day, so flooring alone still rejects the
    /// transfer the member made that same evening. One day covers every US zone.
    ///
    /// THE COST, stated plainly: a credit of the identical amount into the
    /// destination account dated the day BEFORE the exit can now settle it.
    /// What still holds it down — exact-amount match in $5 steps,
    /// destination-account match, and the persisted `alreadySpent` set so one
    /// transfer settles one obligation.
    static let graceDays = 1

    /// UTC midnight of the day containing `date`.
    ///
    /// Plaid candidates are ALREADY on this grid (their `date` is a date-only
    /// string parsed to UTC midnight). `incurredAt` is a full timestamp.
    /// Putting both on one grid is the whole fix: without it the comparison is
    /// a timestamp against a midnight and every same-day transfer loses.
    static func startOfUTCDay(_ date: Date) -> Date {
        Date(timeIntervalSince1970:
                (date.timeIntervalSince1970 / 86_400).rounded(.down) * 86_400)
    }

    /// Whether one candidate settles one obligation.
    ///
    /// Deliberately NOT matched on merchant name, category or description:
    /// those are institution-dependent, unstable between pending and posted,
    /// and matching on them would make the rule work at some banks and fail
    /// silently at others.
    static func settles(
        candidate: WitnessCandidate,
        destinationAccountID: String,
        obligationAmount: Double,
        incurredAt: Date
    ) -> Bool {
        // Plaid returns transactions for EVERY account on the Item. A member
        // whose checking and savings are at the same bank has both here, so a
        // credit arriving in CHECKING of the right amount would otherwise
        // settle an obligation the member never paid into savings.
        guard candidate.accountID == destinationAccountID else { return false }
        guard candidate.isMoneyIn else { return false }
        guard abs(candidate.magnitude - obligationAmount) < 0.005 else { return false }
        // By CALENDAR DAY, with grace — not by timestamp. See `graceDays`.
        let earliestAllowed = startOfUTCDay(incurredAt)
            .addingTimeInterval(-Double(graceDays) * 86_400)
        guard candidate.date >= earliestAllowed else { return false }
        // The deadline is deliberately NOT floored: candidates arrive at UTC
        // midnight, so `incurredAt + 7d` already admits exactly the seventh UTC
        // day whatever hour the exit happened, and flooring it would change no
        // real candidate's verdict.
        let deadline = incurredAt.addingTimeInterval(Double(windowDays) * 86_400)
        return candidate.date <= deadline
    }

    /// What a posted transaction does to an existing match.
    enum Reconciliation: Equatable {
        /// The same transfer, now settled. Replaces the provisional match.
        case updated(WitnessMatch)
        /// The posted form contradicts the sighting — the obligation
        /// re-surfaces.
        case withdrawn
        /// Unrelated to this match.
        case unchanged
    }

    /// The earliest qualifying credit, or nil.
    ///
    /// `alreadySpent` carries the transaction ids that have settled other
    /// obligations. One transfer settles one obligation — without this, a
    /// single $25 movement would clear an entire backlog of $25 stakes.
    static func firstMatch(
        among candidates: [WitnessCandidate],
        destinationAccountID: String,
        obligationID: String,
        obligationAmount: Double,
        incurredAt: Date,
        alreadySpent: Set<String>
    ) -> WitnessMatch? {
        candidates
            .filter { candidate in
                // BOTH ids, not just one. When a PENDING sighting settled an
                // obligation and its POSTED form arrives, the posted row carries
                // a different transactionID — checking only that id would let the
                // same transfer settle a second obligation.
                if alreadySpent.contains(candidate.transactionID) { return false }
                if let pendingID = candidate.pendingTransactionID,
                   alreadySpent.contains(pendingID) { return false }
                return true
            }
            .filter { settles(candidate: $0,
                              destinationAccountID: destinationAccountID,
                              obligationAmount: obligationAmount,
                              incurredAt: incurredAt) }
            .min(by: { $0.date < $1.date })
            .map {
                WitnessMatch(obligationID: obligationID,
                             transactionID: $0.transactionID,
                             amount: $0.magnitude,
                             wasPending: $0.isPending)
            }
    }

    /// Resolves a posted transaction against a match made while it was pending.
    ///
    /// Plaid sets `pending_transaction_id` on the posted form. Ignoring it
    /// would witness one transfer twice: once pending, once posted.
    static func reconcile(existing: WitnessMatch, posted: WitnessCandidate) -> Reconciliation {
        guard posted.pendingTransactionID == existing.transactionID else { return .unchanged }
        guard posted.isMoneyIn,
              abs(posted.magnitude - existing.amount) < 0.005 else { return .withdrawn }
        return .updated(WitnessMatch(obligationID: existing.obligationID,
                                     transactionID: posted.transactionID,
                                     amount: posted.magnitude,
                                     wasPending: false))
    }
}
