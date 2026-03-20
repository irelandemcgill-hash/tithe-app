import SwiftUI

enum TitheMethod: String, CaseIterable, Identifiable {
    case future = "Your Future"
    case cause = "A Worthy Cause"
    case wellbeing = "Your Wellbeing"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .future: return "A deposit into the life you're building."
        case .cause: return "A contribution to something greater than this moment."
        case .wellbeing: return "An investment in the body that carries you."
        }
    }

    var iconName: String {
        switch self {
        case .future: return "building.columns.fill"
        case .cause: return "heart.fill"
        case .wellbeing: return "figure.run"
        }
    }
}

enum OnboardingScreen: Int, CaseIterable {
    case opening = 0
    case problem
    case promise
    case chooseTithe
    case methodSetup
    case firstSession
    case welcome
}

class OnboardingState: ObservableObject {
    @Published var currentScreen: OnboardingScreen = .opening
    @Published var selectedMethod: TitheMethod?
    @Published var isOnboardingComplete = false
    @Published var titheAmount: Double = 5.0
    @Published var stepsBenchmark: Int = 5000
    @Published var caloriesBenchmark: Int = 200
    @Published var linkedAccount: LinkedAccount?
    @Published var selectedCharity: Charity?

    init() {
        // Restore any previously linked bank account from shared container
        self.linkedAccount = LinkedAccountStore().load()
    }

    var totalScreens: Int { OnboardingScreen.allCases.count }

    var progress: Double {
        Double(currentScreen.rawValue) / Double(totalScreens - 1)
    }

    func advance() {
        guard let next = OnboardingScreen(rawValue: currentScreen.rawValue + 1) else {
            isOnboardingComplete = true
            return
        }
        withAnimation(.easeInOut(duration: 0.5)) {
            currentScreen = next
        }
    }

    func skipToWelcome() {
        withAnimation(.easeInOut(duration: 0.5)) {
            currentScreen = .welcome
        }
    }

    func completeOnboarding() {
        withAnimation(.easeInOut(duration: 0.5)) {
            isOnboardingComplete = true
        }
    }
}
