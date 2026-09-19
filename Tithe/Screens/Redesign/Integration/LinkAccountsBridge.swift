import Foundation

// MARK: - LinkAccountsBridge
//
// Part 2 plan 2, Task 5 (G5 to G11, G17, G19; ruling B2). `Screen9B_LinkAccounts` reaches Plaid
// and Dwolla through its own private `handleLinkSuccess` (`:515-613`) — money-path code this
// plan's HARD GATE forbids touching. `LinkAccountsBridge` is the seam `RedesignLinkFlowModel`
// calls through instead of that private handler: a live conformer (Task 6, staged as a proposal
// on a throwaway branch, founder converts) will move the shipped success handler into a shared
// type conforming to this protocol. THIS task ships only the DEBUG seeded conformer below, so
// every link node renders and captures through the real container on a seeded launch while the
// flag still shows the shipped screens to a real member (ruling B2: "until conversion the
// flagged build shows the shipped link screens").

/// Which of the two accounts a request is for — mirrors the shipped `BankConnectionService
/// .LinkingPurpose` (`:523`, `:573`) without depending on that type directly.
enum LinkPurpose: Equatable {
    case source
    case destination
}

/// `.failed` exists for the live conformer's own error paths (`Screen9B_LinkAccounts.swift`'s
/// `sourceLinkError`/`destinationLinkError`, `:543-560`, `:583-600`, when Dwolla funding-source
/// creation fails) — the seeded conformer below never returns it.
enum LinkOutcome: Equatable {
    case linked(LinkedAccount)
    case exited
    case failed
}

protocol LinkAccountsBridge {
    /// Presents Plaid in the live conformer (Task 6); the seeded conformer below returns the
    /// seeded outcome immediately, with no sheet.
    func requestLink(purpose: LinkPurpose) async -> LinkOutcome
    /// `bankService.recordConsent(type: "commitment", …)` in the live conformer (shipped
    /// `Screen9B_LinkAccounts.swift:483`); a no-op on the seeded conformer.
    func recordCommitment() async
    /// Hides "I'll do this later" while true (shipped `:470-474`) — the live conformer mirrors
    /// `Screen9B_LinkAccounts`'s own `isVerifyingDestination`. Always false on the seeded
    /// conformer, which never holds an intermediate verifying state.
    var isVerifyingDestination: Bool { get }
    /// W-2 / F2 (whole-plan review, 2026-09-19). The member-facing line for the outcome
    /// `requestLink` JUST returned, read by `RedesignLinkFlowModel` immediately after the await
    /// and only for a `.failed`. Always one of `CopyBank.LinkFailure`'s three lines, through
    /// `BankConnectionService.memberLine(for:purpose:)` — the same mapper the shipped
    /// `Screen9B_LinkAccounts` (`:222`, `:310`, `:577`, `:621`) and `SettingsView` (`:908`,
    /// `:944`) already draw, so this route introduces no new string.
    ///
    /// nil for `.linked` and for `.exited`: a member who closed Plaid Link chose to, and the
    /// shipped screen's own `onExit` shows nothing either (`Screen9B_LinkAccounts.swift:113-116`
    /// calls `handleExit()` and dismisses, and its `.failed, .exited` arm is inside
    /// `handleLinkSuccess`, which a cancel never reaches).
    var failureLine: String? { get }
}

#if DEBUG
/// `-titheSeedLinkOutcome linked|exited|failed` (default `linked`, `OnboardingSeed.link(arguments:)`).
/// `requestLink` returns the seeded outcome for either purpose — this task seeds one outcome per
/// launch, not one per purpose, matching the seed's own shape. `account` is the fixture the
/// caller supplies (`ScreenFixtures.linkedSourceAccount`); this type does not read
/// `ScreenFixtures` itself so it stays usable from a plain unit test with its own fixture value.
struct SeededLinkAccountsBridge: LinkAccountsBridge {
    let outcomeLinked: Bool
    let account: LinkedAccount
    /// W-2 (`-titheSeedLinkOutcome failed`). Non-nil makes every `requestLink` answer `.failed`
    /// carrying this line, so the failed state of both link steps is capturable through the real
    /// route without a production hook. `OnboardingSeed.link` only ever puts one of
    /// `CopyBank.LinkFailure`'s own lines here.
    var failureLine: String? = nil

    func requestLink(purpose: LinkPurpose) async -> LinkOutcome {
        if failureLine != nil { return .failed }
        return outcomeLinked ? .linked(account) : .exited
    }
    func recordCommitment() async {}
    var isVerifyingDestination: Bool { false }
}
#endif
