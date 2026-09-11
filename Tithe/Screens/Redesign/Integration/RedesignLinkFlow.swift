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
struct RedesignLinkFlow: View {
    @StateObject private var model: RedesignLinkFlowModel

    init(bridge: LinkAccountsBridge, initial: LinkFlowState, saveDestination: @escaping (DestinationType) -> Void,
         setLinked: @escaping (LinkPurpose, LinkedAccount) -> Void, onComplete: @escaping () -> Void, onBack: @escaping () -> Void) {
        _model = StateObject(wrappedValue: RedesignLinkFlowModel(bridge: bridge, initial: initial, saveDestination: saveDestination,
                                                                  setLinked: setLinked, onComplete: onComplete, onBack: onBack))
    }

    var body: some View {
        switch model.state.step {
        case .choose:
            LinkChooseScreen(
                initialSelection: model.state.destination,
                primaryAction: { destination in
                    guard let destination else { return }
                    model.chooseDestination(destination)
                },
                secondaryAction: { model.skip() },
                backAction: { model.back() },
                isPrimaryEnabled: !model.state.isRequesting,
                showsLater: !(model.state.isRequesting || model.isVerifyingDestination)
            )
        case .checking:
            LinkCheckingScreen(
                primaryAction: { Task { await model.linkSource() } },
                secondaryAction: { model.skip() },
                backAction: { model.back() },
                isPrimaryEnabled: !model.state.isRequesting,
                showsLater: !(model.state.isRequesting || model.isVerifyingDestination)
            )
        case .consent:
            LinkConsentScreen(
                primaryAction: { Task { await model.linkDestination() } },
                secondaryAction: { model.skip() },
                backAction: { model.back() },
                isPrimaryEnabled: !model.state.isRequesting,
                showsLater: !(model.state.isRequesting || model.isVerifyingDestination)
            )
        case .complete:
            LinkCompleteScreen(
                primaryAction: { Task { await model.complete() } },
                backAction: { model.back() },
                isPrimaryEnabled: !model.state.isRequesting
            )
        }
    }
}
