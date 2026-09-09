import SwiftUI

/// Part 2 plan 1. Same state machine as `OnboardingContainerView` (`OnboardingState.currentScreen`),
/// redesign screens for the nodes this plan wires, the SHIPPED view for every other case
/// (fallback parity pinned by `RedesignOnboardingContainerPinTests`). Reached only behind
/// `REDESIGN_ENABLED` (Gate 1, `TitheApp.swift`).
struct RedesignOnboardingContainerView: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var authService: AuthService
    // Task 4: the three permission services `PermissionsSequenceView` reaches
    // (`Tithe/Screens/PermissionsSequenceView.swift:390-392`), injected by Gate 1's modifier
    // chain (`TitheApp.swift` ~:461-471) under the same names.
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @EnvironmentObject var healthKitService: HealthKitService

    /// Task 4. `RedesignPermissionsBridge.live(...)` — the same three calls
    /// `PermissionsSequenceView` makes, built from the environment objects above.
    ///
    /// Ruling R18 (final-review wave): `includesHealth` mirrors the shipped
    /// `PermissionsSequence.steps(includesFitness:)` gate (Health only on the Fitness path) —
    /// `state.selectedMethod == .wellbeing` is the same condition `RedesignPathMapping` and the
    /// rest of this container already use for "on the Fitness path".
    private var permissionsBridge: RedesignPermissionsBridge {
        RedesignPermissionsBridge.live(focus: focusAuthService, notifications: NotificationService.shared, health: healthKitService,
                                       includesHealth: state.selectedMethod == .wellbeing)
    }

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
                // Plan 1b (2026-09-09): `PermissionsScreen` is now a pure view over
                // `PermissionsScreenState` — it no longer drives its own step or fires the
                // permission bridge itself (see `PermissionsScreen.swift`'s own type-level doc
                // comment). This is a TEMPORARY placeholder that keeps the flag build walking
                // through the node between this task and Task 3, which rewires
                // `permissionsBridge` into a real request/advance/deny model (state carrying
                // `step`, `isRequesting`, `deniedLine`, `checklist`) and replaces this case body.
                PermissionsScreen(state: .init(includesHealth: state.selectedMethod == .wellbeing),
                                  primaryAction: { state.advance() })
            case .appSelection:
                RedesignAppSelectionFlow(onComplete: { state.advance() }, onBack: { state.goBack() })
            case .signIn:
                // R14 (task-4 controller ruling): `SignInScreen` invokes only
                // `toSignInWithApple` (`SignInScreen.swift:290`) — `toCreateAccount` is
                // declared (`:52`) but never called by the screen body, and the email/password
                // fields are cosmetic (A8/D9: email auth is proposed, not shipped). Wired here
                // to exactly what the shipped `Screen3_SignIn` does, verbatim:
                // `Screen3_SignIn.swift:444` (`if isSignedIn { state.advance() } else {
                // authService.startSignInWithApple() }`) and the success-path `.onChange` at
                // `Screen3_SignIn.swift:313-314`. `toCreateAccount` is left at its `{}`
                // default; no email sheet is presented.
                // Ruling R19 (final-review wave): the forward-arrival skip from
                // `Screen3_SignIn.swift:306-311` verbatim — an already-signed-in member who
                // arrives here going FORWARD is advanced past the node without seeing it; a
                // member who navigated BACK to it (`state.lastNavigationWasBack`) still sees it,
                // exactly as the shipped screen does.
                SignInScreen(toSignInWithApple: {
                    if authService.currentUser != nil { state.advance() } else { authService.startSignInWithApple() }
                })
                .onAppear {
                    if authService.currentUser != nil && !state.lastNavigationWasBack {
                        state.advance()
                    }
                }
                .onChange(of: authService.currentUser) { _, newUser in
                    if newUser != nil { state.advance() }
                }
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
