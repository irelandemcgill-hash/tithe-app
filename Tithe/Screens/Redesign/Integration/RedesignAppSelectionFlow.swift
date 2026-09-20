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
            // Rendering uses `displayState` (DEBUG-seedable, for capture). `primaryAction`
            // below branches on the real `Self.state(for: selection)` instead: the DEBUG
            // capture seed changes what the screen SHOWS, never what the CTA DOES
            // (review Minor 4).
            state: displayState,
            primaryAction: { if Self.state(for: selection) == .choose { isPickerPresented = true } else { onComplete() } },
            secondaryAction: { isPickerPresented = true },
            backAction: onBack
        )
        .familyActivityPicker(headerText: Copy.pickerHeader, footerText: Copy.pickerFooter,
                              isPresented: $isPickerPresented, selection: $selection)
        .onChange(of: selection) { _, new in
            // Hunt #23 (2026-09-20). Persisting only when the new selection had something to
            // shield left the OLD selection on file when a member deselected every app: the
            // screen said "choose" while a session still shielded yesterday's apps. An empty
            // selection is a decision too, and is persisted like any other.
            //
            // Downstream of an empty persisted selection: `BlockedApps.hasSomethingToShield`
            // reads false, so `BlockedApps.persistedSelection` already answers nil for it (the
            // same answer as nothing on file) and the watch's `WatchSessionBridge.canStartRemotely`
            // is unaffected. `SessionSetupView.loadStateOnAppear` decodes this key directly into
            // `activitySelection`, so `hasApps` goes false and `canStart` (`:130-136`) refuses the
            // start on device — the fix, not a new defect: no session starts shielding nothing.
            // `ScheduleService.ingest` reads a PER-BLOCK `appSelectionData`, not this key, so
            // scheduled-block adoption is untouched. This screen's own `primaryAction` already
            // requires `state(for:)` to have left the choose state before calling `onComplete()`,
            // so an empty selection could never finish onboarding before this change and still
            // cannot after it. Once the FD-103 plan lands, `startTapAction` answers the tap with
            // the picker instead of a dead grey button.
            Self.persist(new, into: defaults)
        }
#if targetEnvironment(simulator)
        // Ruling P6 (2026-09-08 final-review wave), mirroring the shipped screen's own
        // simulator-only escape hatch (`Screen8_AppSelection.swift:36-48`): the simulator's
        // FamilyActivityPicker is an out-of-process Screen Time surface whose daemon never
        // grants on a simulator, so taps inside it don't register and the picker always
        // dismisses with an unchanged (empty) selection — real device walks are unaffected,
        // but on a simulator `Self.state(for: selection)` can never leave `.choose`, which
        // would strand every simulator-driven walk of this node with no way past it. When the
        // picker closes on a simulator with nothing shielded, advance anyway. Nothing is
        // persisted (`persist` only runs from the `onChange(of: selection)` above, which never
        // fires for an unchanged selection) and no fake counts are shown (`displayState` still
        // reads the real `.choose` state up to the moment `onComplete()` navigates away).
        .onChange(of: isPickerPresented) { _, isShowing in
            if !isShowing && Self.state(for: selection) == .choose { onComplete() }
        }
#endif
    }

    // MARK: pure

    /// `.set` only when `BlockedApps.hasSomethingToShield` (`BlockedApps.swift:45-56`) is true —
    /// i.e. at least one application or category token. Web domains are deliberately excluded:
    /// `ShieldEnforcementService.applyShields` does not shield them, and the shipped reader
    /// `BlockedApps.persistedSelection` already applies this same predicate. A web-only pick
    /// therefore shows the choose state (review Important 1) because nothing would be shielded;
    /// this is not a display bug, it is the persisted-selection seam's one definition of
    /// "is there something to shield?" reused here instead of re-diverging from it.
    static func state(for s: FamilyActivitySelection) -> AppSelectionScreenState {
        guard BlockedApps.hasSomethingToShield(s) else { return .choose }
        return .set(apps: s.applicationTokens.count, categories: s.categoryTokens.count)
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

    // These are the same approved strings as `AppSelectionScreen.Copy.headline` and
    // `AppSelectionScreen.Copy.chooseFootnote`, reused for the system picker sheet rather
    // than the on-screen state. Keep byte-identical to those (cited by symbol, not line,
    // 2026-09-08 final-review wave — a line-number citation drifts the moment either file
    // is edited above the cited line).
    private enum Copy {
        static let pickerHeader = "What gets shielded."
        static let pickerFooter = "Apple shows the list. Tithe only ever sees a count."
    }
}
