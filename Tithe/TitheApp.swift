import SwiftUI

@main
struct TitheApp: App {
    @StateObject private var onboardingState = OnboardingState()

    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "tithe" else { return }

        switch url.host {
        case "donation-complete":
            // TODO: Handle Every.org donation callback
            // Parse query params for donation confirmation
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
                } else {
                    OnboardingContainerView()
                        .environmentObject(onboardingState)
                }
            }
            .onOpenURL { url in
                handleDeepLink(url)
            }
        }
    }
}
