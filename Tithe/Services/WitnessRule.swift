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
        guard candidate.date >= incurredAt else { return false }
        let deadline = incurredAt.addingTimeInterval(Double(windowDays) * 86_400)
        return candidate.date <= deadline
    }
}
