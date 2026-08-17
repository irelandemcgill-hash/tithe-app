import Foundation

/// The gate that decides whether an existing member is asked for the
/// Transactions consent — witness Slice 2, Task 4.
///
/// Ruling D1 (2026-08-16): the prompt surfaces **at the member's next
/// obligation** — the moment consent has a visible purpose — never at app
/// open, never from nowhere. And a member who said yes is never asked again.
///
/// Pure by design: the rule is a function of its inputs, so every branch is
/// pinnable without SwiftData, a store, or a view (WitnessConsentPromptTests).
/// Slice 5 wires the real obligation query and the presentation; this is
/// everything the surface DECIDES.
enum WitnessConsentPrompt {

    /// Whether the consent prompt should be offered.
    ///
    /// - Parameters:
    ///   - account: The member's linked destination account, if any. `nil`
    ///     means there is nothing to re-link — the new-member path gathers
    ///     consent inside Link itself.
    ///   - hasOutstandingObligation: Whether an obligation currently needs
    ///     witnessing (D1's "visible purpose").
    static func shouldPrompt(account: LinkedAccount?,
                             hasOutstandingObligation: Bool) -> Bool {
        guard let account else { return false }
        guard !account.witnessConsentGranted else { return false }
        return hasOutstandingObligation
    }
}
