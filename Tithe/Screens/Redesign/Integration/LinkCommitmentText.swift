import Foundation

// MARK: - LinkCommitmentText
//
// Part 2 plan 2, Task 6 (staged proposal; money-path HARD GATE). The complete step's commitment
// string was a private computed var on `Screen9B_LinkAccounts` (shipped `:331-333`): `CopyBank
// .Commitment.statement(amount:destination:)`, called with `Int(state.titheAmount)` and `state
// .destinationType.label`. Moved here, unchanged, so both the shipped screen (display) and the
// live bridge's `recordCommitment()` write (through `LinkAccountsHandoff.recordCommitment`)
// compute the exact same string from the exact same formula: one copy, not two independently
// maintained call sites that could drift.

enum LinkCommitmentText {
    /// Identical output to the shipped `Screen9B_LinkAccounts.commitmentText` computed var:
    /// `CopyBank.Commitment.statement` unchanged, called with the same two inputs under new
    /// parameter names.
    static func text(amount: Int, destinationLabel: String) -> String {
        CopyBank.Commitment.statement(amount: amount, destination: destinationLabel)
    }
}
