import SwiftUI

/// Part 2 plan 2, Task 5 (G5 to G11, G17, G19; ruling B2). Thin renderer over
/// `RedesignLinkFlowModel` — wires the model's published `state` and its intents to
/// `LinkChooseScreen`/`LinkCheckingScreen`/`LinkConsentScreen`/`LinkCompleteScreen`. Rendered by
/// the container's `.linkAccounts` case ONLY on a DEBUG `-titheSeedLink` launch, alongside the
/// shipped `Screen9B_LinkAccounts()` fallback (`RedesignOnboardingContainerView.swift`); the live
/// bridge that would let this render on every launch is Task 6's staged proposal.
///
/// `LinkConsentScreen`'s own `account` parameter is left at its default (`nil`) here rather than
/// mapped from `state.sourceAccount`: the screen's header note records that its ONE reference
/// capture shows no account row (`accountStatus` was `'none'` on the calibration capture), and
/// this task's hard visual gate is that the seeded `linkConsent` shot is byte-identical to that
/// same fixture capture. Final review M1: this row is not populated on EITHER route today, and
/// Task 6's live bridge does not pass it either (its patch has no `RedesignLinkFlow` call site
/// adding it): populating it from a real linked source account is a Designer/Founder item
/// (carried), not work a later task has already picked up.
///
/// Part 2 plan 2, Task 6 (staged proposal on `proposal/link-accounts-live-bridge`, this branch
/// only, now re-based on the witness model: see `LinkAccountsHandoff.swift`): the optional
/// `liveBridge` parameter lets this view attach the `.sheet` that presents `PlaidLinkView` the
/// way `Screen9B_LinkAccounts` does (`:95-114`), forwarding Plaid's own `onSuccess`/`onExit` to
/// `LinkAccountsLiveBridge.resolvePresentation(_:)`. `nil` (the default, and the lane's own
/// DEBUG-seeded route) attaches no sheet: `SeededLinkAccountsBridge` never sets a pending token,
/// so there is nothing to present.
struct RedesignLinkFlow: View {
    @StateObject private var model: RedesignLinkFlowModel
    private let liveBridge: LinkAccountsLiveBridge?

    init(bridge: LinkAccountsBridge, liveBridge: LinkAccountsLiveBridge? = nil, initial: LinkFlowState, saveDestination: @escaping (DestinationType) -> Void,
         setLinked: @escaping (LinkPurpose, LinkedAccount) -> Void, onComplete: @escaping () -> Void, onBack: @escaping () -> Void) {
        _model = StateObject(wrappedValue: RedesignLinkFlowModel(bridge: bridge, initial: initial, saveDestination: saveDestination,
                                                                  setLinked: setLinked, onComplete: onComplete, onBack: onBack))
        self.liveBridge = liveBridge
    }

    var body: some View {
        Group {
            if let liveBridge {
                content.modifier(LinkAccountsPlaidSheetModifier(bridge: liveBridge))
            } else {
                content
            }
        }
        // VoiceOver second wave (G8; STAGED, not granted): the four steps swap in place. Reads
        // the step, speaks nothing of its own, decides nothing.
        .titheAnnouncesScreenChange(on: model.state.step)
    }

    /// The `LinkChooseScreen` options for this route: the fixture and DEBUG-seeded routes
    /// (`liveBridge == nil`) keep every case, matching the reference capture; the live route
    /// narrows to `LinkAccountsPolicy.destinations` (founder ruling 2026-09-11, savings-only
    /// at V1).
    private var chooseOptions: [RedesignLinkDestination] {
        liveBridge != nil ? LinkAccountsPolicy.destinations : RedesignLinkDestination.allCases
    }

    /// Task 6 fix round 2 (review I1). `model.state.destination` can be `.investments` on the
    /// live route for a member whose stored `destinationType` predates this ruling (or came
    /// from a flip and un-flip): passing that value straight through as `initialSelection` while
    /// `options` has narrowed to `[.savings]` left the weighted-choice block with nothing
    /// highlighted, and an enabled Continue that saved `.investments` anyway. Clamping here means
    /// `LinkChooseScreen` never sees a selection outside its own `options`, so a member always
    /// sees a selected card and Continue always saves what is shown. `static` (not `private`) so
    /// `RedesignLinkFlowModelTests` can pin the clamp directly, without hosting the view.
    static func clampedInitialSelection(stored: RedesignLinkDestination?, options: [RedesignLinkDestination]) -> RedesignLinkDestination? {
        if let stored, options.contains(stored) { return stored }
        return options.first
    }

    private var chooseInitialSelection: RedesignLinkDestination? {
        Self.clampedInitialSelection(stored: model.state.destination, options: chooseOptions)
    }

    @ViewBuilder
    private var content: some View {
        switch model.state.step {
        case .choose:
            LinkChooseScreen(
                initialSelection: chooseInitialSelection,
                primaryAction: { destination in
                    guard let destination else { return }
                    model.chooseDestination(destination)
                },
                secondaryAction: { model.skip() },
                backAction: { model.back() },
                isPrimaryEnabled: !model.state.isRequesting,
                showsLater: !(model.state.isRequesting || model.isVerifyingDestination),
                // Founder ruling 2026-09-11 (savings-only at V1). `liveBridge` is non-nil only
                // on the live route (the DEBUG-seeded route always passes `nil`, its own
                // default): the same signal this file already uses to decide whether to
                // attach the Plaid sheet, reused here so the seeded capture stays byte-identical
                // to the fixture while the live route actually narrows to the policy.
                options: chooseOptions
            )
        case .checking:
            LinkCheckingScreen(
                primaryAction: { Task { await model.linkSource() } },
                secondaryAction: { model.skip() },
                backAction: { model.back() },
                // CORRECTED 2026-09-20 (fix round 1, reviewer, U-10). This read
                // `!model.state.isRequesting`, the ONLY condition that ever gated this screen's
                // primary — so once `isWorking` below took over signalling "a request is in
                // flight," `enabled: false` and `isWorking: true` fired together and `enabled`
                // won (`TithePillButton.body`'s `.disabled(!enabled)` still dims regardless of
                // `isWorking`). `isRequesting` on `.checking` means exactly one thing —
                // `linkSource()` — which `isWorking` already covers in full, so nothing else is
                // left to gate `isPrimaryEnabled` on.
                isPrimaryEnabled: true,
                showsLater: !(model.state.isRequesting || model.isVerifyingDestination),
                failureLine: model.failureLine,
                // U-10 (UX audit group 3, PROPOSAL 2026-09-20).
                isWorking: model.state.isRequesting
            )
        case .consent:
            LinkConsentScreen(
                primaryAction: { Task { await model.linkDestination() } },
                secondaryAction: { model.skip() },
                backAction: { model.back() },
                // CORRECTED 2026-09-20 (fix round 1, reviewer, U-10) — same reasoning as
                // `.checking` above: `isRequesting` here means exactly `linkDestination()`, which
                // `isWorking` already covers.
                isPrimaryEnabled: true,
                showsLater: !(model.state.isRequesting || model.isVerifyingDestination),
                failureLine: model.failureLine,
                isWorking: model.state.isRequesting
            )
        case .complete:
            // Audit A1 (2026-09-22, STAGED, unlanded; PROPOSED P-68). The live route draws the
            // member's own account. `.complete` follows the DESTINATION slot: it is reached from
            // `linkDestination()`'s `.linked` outcome (`RedesignLinkFlowModel.swift:129-132`,
            // `setLinked(.destination, …)` → `OnboardingState.linkedDestinationAccount.didSet` →
            // `LinkedAccountStore.save(_:role: .destination)`) or on restore only when BOTH are
            // linked (`initialStep`, `:190-194`, with `destinationAccount: state
            // .linkedDestinationAccount`, itself `LinkedAccountStore().loadDestination()` at
            // `OnboardingState.swift:322`). Read from the model's own state rather than a fresh
            // Keychain hit per body: it is the same record (`RedesignOnboardingContainerView.swift:
            // 297-303`), plus the account just linked on this visit. Source is the fallback for
            // the one-role-missing disagreement F5a already measured (`RedesignObligationMapping
            // .fulfillSourceLabel`'s doc comment). Neither present: `nil` on the live route draws
            // NO headline, never the fixture bank. The seeded DEBUG route (`liveBridge == nil`)
            // passes nothing, keeping its capture byte-identical to the fixture.
            LinkCompleteScreen(
                primaryAction: { Task { await model.complete() } },
                backAction: { model.back() },
                // CORRECTED 2026-09-20 (fix round 1, reviewer, U-10) — same reasoning: `isRequesting`
                // here means exactly `complete()`, which `isWorking` already covers.
                isPrimaryEnabled: true,
                account: liveBridge != nil ? (model.state.destinationAccount ?? model.state.sourceAccount) : nil,
                isLiveRoute: liveBridge != nil,
                isWorking: model.state.isRequesting
            )
        }
    }
}

// MARK: - LinkAccountsPlaidSheetModifier
//
// Part 2 plan 2, Task 6 (staged proposal, this branch only). `@ObservedObject` needs a
// non-Optional wrapped value, so this modifier (applied only when `RedesignLinkFlow` was handed
// a live bridge) is the seam that observes `bridge.pendingLinkToken` and presents `PlaidLinkView`
// exactly as `Screen9B_LinkAccounts` does (`:95-114`), routing `onSuccess`/`onExit` back through
// `resolvePresentation(_:)`.
//
// Task 6 fix round 1 (review I1): `.onDisappear` calls `bridge.abandonPresentation()`. The
// bridge outlives this modifier (cached on the container for its lifetime), but the flow this
// modifier is attached to does not: without this, a request left in flight when the flow is torn
// down (a member navigating back mid-fetch) can present Plaid unbidden on the NEXT visit to
// `.linkAccounts`, driven by a bridge nobody is watching for that purpose anymore.
private struct LinkAccountsPlaidSheetModifier: ViewModifier {
    @ObservedObject var bridge: LinkAccountsLiveBridge

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: Binding(
                get: { bridge.pendingLinkToken != nil },
                set: { isPresented in
                    if !isPresented { bridge.resolvePresentation(.exited) }
                }
            )) {
                if let token = bridge.pendingLinkToken {
                    PlaidLinkView(
                        linkToken: token,
                        bankService: bankServiceForSheet,
                        onSuccess: { publicToken, institution, accountName, mask, type, accountId in
                            bridge.resolvePresentation(.success(
                                publicToken: publicToken, institutionName: institution, accountName: accountName,
                                accountMask: mask, accountType: type, accountId: accountId
                            ))
                        },
                        onExit: { bridge.resolvePresentation(.exited) }
                    )
                    .titheTypeCeiling()
                }
            }
            .onDisappear { bridge.abandonPresentation() }
    }

    /// `PlaidLinkView` needs a `BankConnectionService` to stash its active handler
    /// (`activeHandler`, shipped `PlaidLinkView.swift:52`) for the OAuth-redirect resume path.
    /// The live bridge already owns the one the flow is driving; this reaches it the same way
    /// `Screen9B_LinkAccounts` reaches its own `@EnvironmentObject var bankService`, through the
    /// environment, since the bridge itself does not expose its private `bankService` reference.
    @EnvironmentObject private var bankServiceForSheet: BankConnectionService
}
