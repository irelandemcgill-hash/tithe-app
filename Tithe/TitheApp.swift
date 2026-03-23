import SwiftUI

@main
struct TitheApp: App {
    @StateObject private var onboardingState = OnboardingState()
    @StateObject private var bankService = BankConnectionService()
    @StateObject private var donationService = DonationService()
    @StateObject private var healthKitService = HealthKitService()
    @StateObject private var sessionService = SessionService()
    @State private var protectedDataAvailable = UIApplication.shared.isProtectedDataAvailable
    @Environment(\.scenePhase) private var scenePhase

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
                } else {
                    OnboardingContainerView()
                        .environmentObject(onboardingState)
                        .environmentObject(bankService)
                        .environmentObject(donationService)
                        .environmentObject(sessionService)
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
                }
            }
        }
    }
}
