import SwiftUI
import FamilyControls

/// Part 2 plan 1a (FD-19/FD-21). One screen, two states, the real picker between them.
/// Persists exactly where `Screen8_AppSelection` does (`AppGroup.Keys.blockedAppsData`, JSON),
/// so every shipped reader (`BlockedApps.persistedSelection`, the session engine) sees the
/// same record. FD-21: every selection that reaches the picker carries `includeEntireCategory
/// == true`; a persisted selection with `false` is re-wrapped first (tokens copied).
struct RedesignAppSelectionFlow: View {
    var onComplete: () -> Void
    var onBack: () -> Void

    @State private var selection: FamilyActivitySelection
    @State private var isPickerPresented = false
    private let defaults: UserDefaults

    init(onComplete: @escaping () -> Void, onBack: @escaping () -> Void, defaults: UserDefaults = AppGroup.defaults) {
        self.onComplete = onComplete
        self.onBack = onBack
        self.defaults = defaults
        let saved = Self.load(from: defaults) ?? FamilyActivitySelection(includeEntireCategory: true)
        _selection = State(initialValue: Self.upgradedToEntireCategory(saved))
    }

    var body: some View {
        AppSelectionScreen(
            state: displayState,
            primaryAction: { if displayState == .choose { isPickerPresented = true } else { onComplete() } },
            secondaryAction: { isPickerPresented = true },
            backAction: onBack
        )
        .familyActivityPicker(headerText: Copy.pickerHeader, footerText: Copy.pickerFooter,
                              isPresented: $isPickerPresented, selection: $selection)
        .onChange(of: selection) { _, new in
            if Self.state(for: new) != .choose { Self.persist(new, into: defaults) }
        }
    }

    // MARK: pure

    static func state(for s: FamilyActivitySelection) -> AppSelectionScreenState {
        let apps = s.applicationTokens.count, categories = s.categoryTokens.count
        return (apps + categories + s.webDomainTokens.count) == 0 ? .choose : .set(apps: apps, categories: categories)
    }

    static func upgradedToEntireCategory(_ s: FamilyActivitySelection) -> FamilyActivitySelection {
        guard !s.includeEntireCategory else { return s }
        var new = FamilyActivitySelection(includeEntireCategory: true)
        new.applicationTokens = s.applicationTokens
        new.categoryTokens = s.categoryTokens
        new.webDomainTokens = s.webDomainTokens
        return new
    }

    static func encode(_ s: FamilyActivitySelection) -> Data? { try? JSONEncoder().encode(s) }

    static func persist(_ s: FamilyActivitySelection, into defaults: UserDefaults) {
        if let data = encode(s) { defaults.set(data, forKey: AppGroup.Keys.blockedAppsData) }
    }

    static func load(from defaults: UserDefaults) -> FamilyActivitySelection? {
        guard let data = defaults.data(forKey: AppGroup.Keys.blockedAppsData) else { return nil }
        return try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
    }

    // MARK: display state, with the DEBUG capture seed

    private var displayState: AppSelectionScreenState {
        #if DEBUG
        if let seeded = OnboardingSeed.appSelectionSet(arguments: ProcessInfo.processInfo.arguments) {
            return .set(apps: seeded.apps, categories: seeded.categories)
        }
        #endif
        return Self.state(for: selection)
    }

    private enum Copy {
        static let pickerHeader = "What gets shielded."
        static let pickerFooter = "Apple shows the list. Tithe only ever sees a count."
    }
}
