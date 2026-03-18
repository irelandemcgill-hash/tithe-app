import SwiftUI

@main
struct TitheApp: App {
    @StateObject private var onboardingState = OnboardingState()

    var body: some Scene {
        WindowGroup {
            if onboardingState.isOnboardingComplete {
                HomeView()
                    .environmentObject(onboardingState)
            } else {
                OnboardingContainerView()
                    .environmentObject(onboardingState)
            }
        }
    }
}
