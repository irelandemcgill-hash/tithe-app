import SwiftUI

@main
struct TitheApp: App {
    @StateObject private var onboardingState = OnboardingState()
    @StateObject private var bankService = BankConnectionService()
    @StateObject private var donationService = DonationService()
    @StateObject private var healthKitService = HealthKitService()
    @StateObject private var sessionService = SessionService()
    @StateObject private var focusAuthService = FocusAuthorizationService()
    @State private var protectedDataAvailable = UIApplication.shared.isProtectedDataAvailable
    @Environment(\.scenePhase) private var scenePhase

    /// 0 = System, 1 = Light, 2 = Dark — mirrors SettingsView
    @AppStorage("appearance_mode") private var appearanceMode: Int = 0

    private var colorSchemeOverride: ColorScheme? {
        switch appearanceMode {
        case 1: return .light
        case 2: return .dark
        default: return nil  // follow system
        }
    }

    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "tithe" else { return }

        switch url.host {
        case "donation-complete":
            donationService.handleDonationComplete()
        case "donation-exit":
            donationService.handleDonationExit()
        case "plaid-oauth":
            // TODO: Handle Plaid OAuth redirect when live SDK is integrated
            // Requires: LinkKit handler reference to call .continue(from: url)
            break
        default:
            break
        }
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if onboardingState.isOnboardingComplete {
                    NavigationStack {
                        DashboardView(healthKit: healthKitService)
                    }
                    .environmentObject(onboardingState)
                    .environmentObject(bankService)
                    .environmentObject(donationService)
                    .environmentObject(sessionService)
                    .environmentObject(focusAuthService)
                    // Re-authorization modal — highest priority, blocks app when unauthorized
                    .fullScreenCover(isPresented: Binding(
                        get: { focusAuthService.isMembershipRevoked || !focusAuthService.isAuthorized },
                        set: { _ in }
                    )) {
                        ReAuthorizationModalView()
                            .environmentObject(focusAuthService)
                            .interactiveDismissDisabled()
                    }
                    // Gate 2 — early exit decision screen
                    .fullScreenCover(isPresented: Binding(
                        get: { sessionService.phase == .earlyExitPending },
                        set: { _ in }
                    )) {
                        EarlyExitDecisionView()
                            .environmentObject(sessionService)
                            .environmentObject(onboardingState)
                            .environmentObject(focusAuthService)
                            .interactiveDismissDisabled()
                    }
                } else {
                    OnboardingContainerView()
                        .environmentObject(onboardingState)
                        .environmentObject(bankService)
                        .environmentObject(donationService)
                        .environmentObject(sessionService)
                        .environmentObject(focusAuthService)
                }
            }
            .onAppear {
                sessionService.reconcile()
            }
            .onOpenURL { url in
                handleDeepLink(url)
            }
            .onReceive(
                NotificationCenter.default.publisher(
                    for: UIApplication.protectedDataDidBecomeAvailableNotification
                )
            ) { _ in
                protectedDataAvailable = true
                onboardingState.handleProtectedDataAvailable()
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    sessionService.reconcile()
                    sessionService.checkEarlyExitFlag()
                    focusAuthService.checkAuthorization()
                }
            }
            .preferredColorScheme(colorSchemeOverride)
        }
    }
}
