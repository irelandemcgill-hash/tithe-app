import SwiftUI

enum TitheMethod: String, CaseIterable, Identifiable, Codable {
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

    // MARK: - Published State

    @Published var currentScreen: OnboardingScreen = .opening

    @Published var selectedMethod: TitheMethod? {
        didSet { OnboardingStore().saveSelectedMethod(selectedMethod) }
    }

    @Published var isOnboardingComplete: Bool {
        didSet { OnboardingStore().saveIsOnboardingComplete(isOnboardingComplete) }
    }

    @Published var titheAmount: Double {
        didSet { OnboardingStore().saveTitheAmount(titheAmount) }
    }

    @Published var stepsBenchmark: Int {
        didSet { OnboardingStore().saveStepsBenchmark(stepsBenchmark) }
    }

    @Published var caloriesBenchmark: Int {
        didSet { OnboardingStore().saveCaloriesBenchmark(caloriesBenchmark) }
    }

    @Published var linkedAccount: LinkedAccount? {
        didSet {
            let store = LinkedAccountStore()
            if let account = linkedAccount {
                store.save(account)
            } else {
                store.clear()
            }
        }
    }

    @Published var selectedCharity: Charity? {
        didSet {
            if let charity = selectedCharity {
                DonationStore().saveSelectedCharity(charity)
            } else {
                AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedCharity)
            }
        }
    }

    // MARK: - Init

    init() {
        // Migrate legacy UserDefaults.standard data to App Group on first launch.
        // Must run BEFORE restoring properties.
        OnboardingState.migrateLegacyDataIfNeeded()

        let onboardingStore = OnboardingStore()

        // Restore from App Group
        self.isOnboardingComplete = onboardingStore.loadIsOnboardingComplete()
        self.selectedMethod = onboardingStore.loadSelectedMethod()
        self.titheAmount = onboardingStore.loadTitheAmount() ?? 5.0
        self.stepsBenchmark = onboardingStore.loadStepsBenchmark() ?? 5000
        self.caloriesBenchmark = onboardingStore.loadCaloriesBenchmark() ?? 200

        // selectedCharity from App Group via DonationStore
        self.selectedCharity = DonationStore().loadSelectedCharity()

        // linkedAccount from App Group via LinkedAccountStore
        self.linkedAccount = LinkedAccountStore().load()
    }

    // MARK: - Migration

    /// Copies existing UserDefaults.standard values to App Group on first launch.
    /// A sentinel key in UserDefaults.standard prevents this from running more than once.
    static func migrateLegacyDataIfNeeded() {
        guard !UserDefaults.standard.bool(forKey: AppGroup.Keys.didMigrateToAppGroup) else { return }

        let onboardingStore = OnboardingStore()

        // Legacy bare key names used by the old OnboardingState.Keys enum
        let legacyIsOnboardingCompleteKey = "isOnboardingComplete"
        let legacySelectedMethodKey = "selectedMethod"
        let legacyTitheAmountKey = "titheAmount"
        let legacyStepsBenchmarkKey = "stepsBenchmark"
        let legacyCaloriesBenchmarkKey = "caloriesBenchmark"
        let legacySelectedCharityKey = "selectedCharity"

        // isOnboardingComplete — always has a value (defaults false); only migrate if it was explicitly set
        if UserDefaults.standard.object(forKey: legacyIsOnboardingCompleteKey) != nil {
            onboardingStore.saveIsOnboardingComplete(
                UserDefaults.standard.bool(forKey: legacyIsOnboardingCompleteKey)
            )
        }

        // selectedMethod
        if let rawMethod = UserDefaults.standard.string(forKey: legacySelectedMethodKey) {
            onboardingStore.saveSelectedMethod(TitheMethod(rawValue: rawMethod))
        }

        // titheAmount — use object() guard to avoid writing 0.0 when key is absent
        if UserDefaults.standard.object(forKey: legacyTitheAmountKey) != nil {
            onboardingStore.saveTitheAmount(UserDefaults.standard.double(forKey: legacyTitheAmountKey))
        }

        // stepsBenchmark
        if UserDefaults.standard.object(forKey: legacyStepsBenchmarkKey) != nil {
            onboardingStore.saveStepsBenchmark(UserDefaults.standard.integer(forKey: legacyStepsBenchmarkKey))
        }

        // caloriesBenchmark
        if UserDefaults.standard.object(forKey: legacyCaloriesBenchmarkKey) != nil {
            onboardingStore.saveCaloriesBenchmark(UserDefaults.standard.integer(forKey: legacyCaloriesBenchmarkKey))
        }

        // selectedCharity — stored as encoded JSON in UserDefaults.standard
        if let charityData = UserDefaults.standard.data(forKey: legacySelectedCharityKey),
           let charity = try? JSONDecoder().decode(Charity.self, from: charityData) {
            DonationStore().saveSelectedCharity(charity)
        }

        // Set sentinel to prevent re-running migration
        UserDefaults.standard.set(true, forKey: AppGroup.Keys.didMigrateToAppGroup)
    }

    // MARK: - Protected Data

    /// Called when UIApplicationProtectedDataDidBecomeAvailable fires.
    /// Re-reads all App Group values and assigns them to @Published properties.
    /// Safe to call because protected data IS available when this fires — any
    /// didSet write-back is a no-op overwrite of the same value already in the store.
    func handleProtectedDataAvailable() {
        let store = OnboardingStore()
        self.isOnboardingComplete = store.loadIsOnboardingComplete()
        if let method = store.loadSelectedMethod() { self.selectedMethod = method }
        self.titheAmount = store.loadTitheAmount() ?? 5.0
        self.stepsBenchmark = store.loadStepsBenchmark() ?? 5000
        self.caloriesBenchmark = store.loadCaloriesBenchmark() ?? 200
        self.linkedAccount = LinkedAccountStore().load()
        self.selectedCharity = DonationStore().loadSelectedCharity()
    }

    // MARK: - Navigation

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
