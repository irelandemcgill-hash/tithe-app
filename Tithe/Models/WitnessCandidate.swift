import Foundation

// MARK: - WitnessCandidate

/// A credit observed in the member's linked destination account, reduced to
/// only what the matching rule needs.
///
/// Tithe WITNESSES transfers; it never makes them (founder ruling H). This type
/// describes something that already happened at the member's own bank.
struct WitnessCandidate: Codable, Equatable {
    let transactionID: String
    /// Set when this is the POSTED form of a sighting already seen while
    /// pending. Plaid populates it as `pending_transaction_id`. Without
    /// honouring it, a single transfer is witnessed twice.
    let pendingTransactionID: String?
    let accountID: String
    /// **Plaid's sign convention, preserved exactly as received: POSITIVE is
    /// money OUT of the account, NEGATIVE is money IN.** A credit into savings
    /// is negative. Do not normalise this at the boundary — the raw convention
    /// is what the source of truth uses, and quietly flipping it here would
    /// hide the error rather than prevent it.
    let amount: Double
    let date: Date
    /// Pending transactions are returned by `/transactions/sync` and are what
    /// make the witness fast — the credit is visible as soon as the bank
    /// records it, rather than 1–5 business days later when it posts. Their
    /// name and amount can still change before settling.
    let isPending: Bool

    /// True only for money arriving. A withdrawal of the right size must never
    /// settle an obligation.
    var isMoneyIn: Bool { amount < 0 }

    /// The size of the movement, sign discarded.
    var magnitude: Double { abs(amount) }
}

// MARK: - WitnessMatch

/// The finding that one observed credit settles one outstanding obligation.
struct WitnessMatch: Codable, Equatable {
    let obligationID: String
    let transactionID: String
    /// The magnitude witnessed, always positive.
    let amount: Double
    /// True when the sighting was still pending. A provisional match: the
    /// posted form can still contradict it, and then the match is withdrawn
    /// and the obligation re-surfaces (the integrity-bound settlement pattern
    /// `SettlementService` already uses).
    let wasPending: Bool
}
