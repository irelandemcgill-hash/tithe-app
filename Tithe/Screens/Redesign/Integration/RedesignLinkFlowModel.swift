import Foundation

// MARK: - LinkStep / LinkFlowState
//
// Part 2 plan 2, Task 5 (G5 to G11, G17, G19; ruling B2). The link node's own four internally
// managed steps, mirroring `Screen9B_LinkAccounts.LinkStep` in shape (`:18-23`) but named
// separately since that type is private inside a file this plan does not touch.

enum LinkStep: Equatable {
    case choose
    case checking
    case consent
    case complete
}

struct LinkFlowState: Equatable {
    var step: LinkStep
    var destination: RedesignLinkDestination?
    var sourceAccount: LinkedAccount?
    var destinationAccount: LinkedAccount?
    var isRequesting: Bool
}

// MARK: - RedesignLinkMapping
//
// `RedesignLinkDestination` (`BranchContentBlocks.swift:307-317`) is the redesign screen's own
// enum for `linkChoose`'s two options; the shipped state stores `DestinationType`
// (`OnboardingState.swift:9-32`). Same rawValue spelling on both sides (`savings`/
// `investments`), but two distinct enums per ruling B2's bridge discipline — never one type
// standing in for the other.
enum RedesignLinkMapping {
    static func destinationType(for destination: RedesignLinkDestination) -> DestinationType {
        switch destination {
        case .savings: return .savings
        case .investments: return .investments
        }
    }
    static func destination(for type: DestinationType) -> RedesignLinkDestination {
        switch type {
        case .savings: return .savings
        case .investments: return .investments
        }
    }
}

/// Drives `LinkChooseScreen`/`LinkCheckingScreen`/`LinkConsentScreen`/`LinkCompleteScreen` from
/// the shipped link state, over a `LinkAccountsBridge` rather than Plaid/Dwolla directly
/// (ruling B2). `RedesignLinkFlow` owns one of these, publishes `state`, and renders whichever
/// screen `state.step` names.
@MainActor
final class RedesignLinkFlowModel: ObservableObject {
    @Published private(set) var state: LinkFlowState

    /// W-2 / F2 (whole-plan review, 2026-09-19). The line the step that failed shows, taken from
    /// the bridge's own `failureLine` and never written here. Cleared at the start of every
    /// attempt and left nil for `.linked` and `.exited`, so the member reads the outcome in front
    /// of them: a cancel says nothing (the shipped screen's `onExit` shows nothing either,
    /// `Screen9B_LinkAccounts.swift:113-116`) and a link that succeeds does not carry a stale
    /// explanation onto the next step.
    @Published private(set) var failureLine: String?

    private let bridge: LinkAccountsBridge
    private let saveDestination: (DestinationType) -> Void
    private let setLinked: (LinkPurpose, LinkedAccount) -> Void
    private let onComplete: () -> Void
    private let onBack: () -> Void

    init(bridge: LinkAccountsBridge, initial: LinkFlowState, saveDestination: @escaping (DestinationType) -> Void,
         setLinked: @escaping (LinkPurpose, LinkedAccount) -> Void, onComplete: @escaping () -> Void, onBack: @escaping () -> Void) {
        self.bridge = bridge
        self.state = initial
        self.saveDestination = saveDestination
        self.setLinked = setLinked
        self.onComplete = onComplete
        self.onBack = onBack
    }

    /// Exposes the bridge's own verifying flag so `RedesignLinkFlow` can hide "Later" the same
    /// way `skip()`'s own guard already does (shipped `Screen9B_LinkAccounts.swift:470-474`),
    /// ruling S7 (Task 5 fix round 1).
    var isVerifyingDestination: Bool { bridge.isVerifyingDestination }

    // MARK: - intents

    /// `choose`'s Continue: saves the destination type (shipped `state.destinationType`'s own
    /// `didSet`, `OnboardingState.swift:241-243`) and moves to `checking`. Synchronous — no
    /// bridge call, so `isRequesting` never applies to this step.
    func chooseDestination(_ destination: RedesignLinkDestination) {
        state.destination = destination
        saveDestination(RedesignLinkMapping.destinationType(for: destination))
        state.step = .checking
    }

    /// `checking`'s Continue: requests the source (checking) account. A grant moves to
    /// `consent`; an exit or failure leaves the step unchanged with the pill re-enabled
    /// (mermaid `checkingRequesting --> checking : Plaid exit`, plan section 2.1). Guarded
    /// against a second call while a request is already in flight, and against a stale outcome
    /// arriving after `back()` moved the flow off this step in the meantime (plan 1b Q12
    /// pattern, `RedesignPermissionsFlowModel.tapPrimary`'s own doc comment: `isRequesting` is
    /// always cleared once the await returns; the outcome itself is applied only when the step
    /// it answers is still current).
    func linkSource() async {
        guard !state.isRequesting else { return }
        state.isRequesting = true
        failureLine = nil
        let stepAtRequest = state.step
        let outcome = await bridge.requestLink(purpose: .source)
        state.isRequesting = false
        guard state.step == stepAtRequest else { return }
        if case .linked(let account) = outcome {
            state.sourceAccount = account
            setLinked(.source, account)
            state.step = .consent
        } else if case .failed = outcome {
            failureLine = bridge.failureLine
        }
    }

    /// `consent`'s primary: requests the destination (savings/investment) account. Same shape as
    /// `linkSource()` above, one step further along.
    func linkDestination() async {
        guard !state.isRequesting else { return }
        state.isRequesting = true
        failureLine = nil
        let stepAtRequest = state.step
        let outcome = await bridge.requestLink(purpose: .destination)
        state.isRequesting = false
        guard state.step == stepAtRequest else { return }
        if case .linked(let account) = outcome {
            state.destinationAccount = account
            setLinked(.destination, account)
            state.step = .complete
        } else if case .failed = outcome {
            failureLine = bridge.failureLine
        }
    }

    /// "I'll do this later" (shipped `skipButton`, `:492-495`): completes the section with
    /// whatever is linked so far left as-is — the shipped button never unwinds an
    /// already-linked account either. Ignored while a request is in flight or the destination
    /// link is still verifying (shipped `:470-474`), the same two guards the state matrix names.
    func skip() {
        guard !state.isRequesting, !bridge.isVerifyingDestination else { return }
        onComplete()
    }

    /// `complete`'s Continue: records the commitment consent (shipped `:481-484`, the write the
    /// live conformer performs) before advancing. Same shape as `linkSource()`/`linkDestination()`
    /// above: guarded against a second tap while the record is in flight (so the pill's
    /// `isPrimaryEnabled: !isRequesting` wiring, ruling S7, has something to disable), and against
    /// a stale outcome that lands after `back()` already moved the flow off `complete` (final
    /// review I1: the seeded conformer's `recordCommitment()` is a synchronous no-op today, but
    /// the protocol declares it `async`, and a suspending live conformer needs this guard).
    func complete() async {
        guard !state.isRequesting else { return }
        state.isRequesting = true
        let stepAtRequest = state.step
        await bridge.recordCommitment()
        state.isRequesting = false
        guard state.step == stepAtRequest else { return }
        onComplete()
    }

    /// `checking`/`consent`/`complete` step back internally; `choose` leaves the section
    /// (mermaid `choose --> appSelection : Back (state.goBack)`, plan section 2.1). Callable
    /// regardless of `isRequesting` — a stale in-flight outcome that lands after a `back()` is
    /// what the stale-step guards above discard, not something `back()` itself must prevent.
    ///
    /// Wave re-review (2026-09-19). `failureLine` was cleared at the start of every ATTEMPT,
    /// which covers a retry on the same step and nothing else. This is the ONE place the step
    /// changes with no attempt behind it, so without the clear a destination failure on `consent`
    /// followed by Back drew the DESTINATION line on `checking` — the source step, explaining in
    /// the wrong words something that never happened there — and a Back-then-forward redrew it
    /// under a live pill. `chooseDestination()` needs no clear of its own: it is reachable only
    /// from `choose`, a step no attempt can fail on, and any line that existed downstream passed
    /// through here first. `skip()` and `complete()` leave the section entirely.
    func back() {
        failureLine = nil
        switch state.step {
        case .choose: onBack()
        case .checking: state.step = .choose
        case .consent: state.step = .checking
        case .complete: state.step = .consent
        }
    }

    /// Shipped restore-from-facts rule (`Screen9B_LinkAccounts.swift:88-93`): both linked lands
    /// on `complete`; source only lands on `consent` (ready to link the destination); neither —
    /// or destination alone, which the shipped rule never reaches either — lands on `choose`.
    static func initialStep(sourceLinked: Bool, destinationLinked: Bool) -> LinkStep {
        if sourceLinked && destinationLinked { return .complete }
        if sourceLinked { return .consent }
        return .choose
    }
}

#if DEBUG
extension RedesignLinkFlowModel {
    /// The seeded initial state per step (Task 5 brief): `choose` starts with nothing linked;
    /// `checking` with the destination already saved; `consent` with the source linked (the
    /// caller's `account`); `complete` with both linked. Neither screen this task wires renders
    /// the destination account's own details (`LinkCompleteScreen`'s copy is a static literal,
    /// not account-driven), so `complete` reuses the same `account` for both sides rather than
    /// inventing a second fixture nothing on screen would show.
    static func seededState(step: LinkStep, destination: RedesignLinkDestination, account: LinkedAccount) -> LinkFlowState {
        switch step {
        case .choose:
            return LinkFlowState(step: .choose, destination: destination, sourceAccount: nil, destinationAccount: nil, isRequesting: false)
        case .checking:
            return LinkFlowState(step: .checking, destination: destination, sourceAccount: nil, destinationAccount: nil, isRequesting: false)
        case .consent:
            return LinkFlowState(step: .consent, destination: destination, sourceAccount: account, destinationAccount: nil, isRequesting: false)
        case .complete:
            return LinkFlowState(step: .complete, destination: destination, sourceAccount: account, destinationAccount: account, isRequesting: false)
        }
    }
}
#endif
