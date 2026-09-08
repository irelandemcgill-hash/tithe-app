import SwiftUI

/// Part 2 plan 1. Same state machine as `OnboardingContainerView` (`OnboardingState.currentScreen`),
/// redesign screens for the nodes this plan wires, the SHIPPED view for every other case
/// (fallback parity pinned by `RedesignOnboardingContainerPinTests`). Reached only behind
/// `REDESIGN_ENABLED` (Gate 1, `TitheApp.swift`).
struct RedesignOnboardingContainerView: View {
    @EnvironmentObject var state: OnboardingState

    var body: some View {
        Group {
            switch state.currentScreen {
            case .manifesto:
                ManifestoScreen(onComplete: { state.advance() })
            case .thesis:
                ThesisScreen(primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .problem:
                ProblemScreen(primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .tagline:
                TaglineScreen(primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .intent:
                Screen5_Intent()                                   // orphaned in the shipped flow; parity
            case .howItWorks:
                HowItWorksScreen(primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .redirect:
                // ForkScreen has no `backAction` parameter (`ForkScreen.swift:57-59`:
                // `init(initialSelection:primaryAction:)` only) — called without one.
                ForkScreen(initialSelection: state.selectedMethod.map(RedesignPathMapping.path(for:)),
                           primaryAction: { path in state.selectedMethod = RedesignPathMapping.method(for: path); state.advance() })
            case .pathConcrete:
                PathConcreteScreen(path: RedesignPathMapping.path(for: state.selectedMethod ?? .future),
                                   primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .theDeal:
                TheDealScreen(path: RedesignPathMapping.path(for: state.selectedMethod ?? .future),
                              primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .algorithmAudit:
                RedesignAuditFlow(onComplete: { state.advance() }, onSkip: { state.skipAlgorithmAudit() }, onBack: { state.goBack() })
            case .familyControls:
                PermissionsSequenceView()                          // Task 4 replaces
            case .appSelection:
                Screen8_AppSelection()                             // Task 5: stays shipped (founder question)
            case .signIn:
                Screen3_SignIn()                                   // Task 4 replaces
            case .amount: Screen9_Amount()
            case .kycCollection: Color.clear.onAppear { state.advance() }      // parity with the shipped container
            case .linkAccounts: Screen9B_LinkAccounts()
            case .healthKitPriming: Color.clear.onAppear { state.advance() }
            case .fitnessConfig: Screen11_FitnessConfig()
            case .notifications: Color.clear.onAppear { state.advance() }
            case .paywall: Screen13_Paywall()
            case .startingSchedule: StartingScheduleFlowView(onSuede: true, onFinish: { state.advance() })
            case .celebration: Screen14_Celebration()
            case .charityPicker: Screen9C_CharityPicker()
            }
        }
    }
}
