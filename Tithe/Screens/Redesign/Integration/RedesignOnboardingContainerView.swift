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
                // R12 (task-4 controller ruling): `PermissionsScreen` drives its own `step`
                // internally — its primary pill is `Button(action: { primaryAction(step);
                // advance() })` (`PermissionsScreen.swift:376`), and its Later/Back controls
                // call the screen's own `advance`/`goBack` directly (`:143`, its chrome), never
                // the `laterAction`/`backAction` init parameters (declared at `:54-55` but not
                // invoked anywhere in the screen body). So only `primaryAction` is wired here;
                // `laterAction`/`backAction` are left at their `{}` defaults.
                //
                // R13 (fire-and-advance): the bridge's request is fired on the tap without
                // being awaited by the screen (the screen has already moved its own `step`
                // forward by the time the `Task` body runs) — this container only advances the
                // SHIPPED state machine when the screen's own final step (`.done`) is reached.
                // Screen Time denial is not handled at this node; the shipped sequence blocks
                // and routes to the gate screen — that app-level gate cover is a later task.
                PermissionsScreen(primaryAction: { step in
                    Task { await permissionsBridge.request(step); if step == .done { state.advance() } }
                })
            case .appSelection:
                Screen8_AppSelection()                             // Task 5: stays shipped (founder question)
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
