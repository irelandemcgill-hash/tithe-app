import SwiftUI

@main
struct TitheApp: App {
    @StateObject private var onboardingState = OnboardingState()
    @StateObject private var bankService = BankConnectionService()
    @StateObject private var donationService = DonationService()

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
                    HomeView()
                        .environmentObject(onboardingState)
                        .environmentObject(bankService)
                        .environmentObject(donationService)
                } else {
                    OnboardingContainerView()
                        .environmentObject(onboardingState)
                        .environmentObject(bankService)
                        .environmentObject(donationService)
                }
            }
            .onOpenURL { url in
                handleDeepLink(url)
            }
        }
    }
}
