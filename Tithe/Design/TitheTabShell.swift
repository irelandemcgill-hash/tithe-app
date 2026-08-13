import SwiftUI
import UIKit

// MARK: - TitheTabShell — the five-tab TabView, extracted so it can be pinned
//
// This is the app's ONE tab shell, moved out of `TitheApp.body` (review C1,
// 2026-08-12) so a test can host the REAL construction in a
// `UIHostingController` and assert what the live `UITabBarItem`s expose to
// VoiceOver. The five tab roots are injected; everything tab-shaped — the
// symbols, the R10b conditional titles, the tags, and the VoiceOver-name
// writer below — lives here. `TitheApp` supplies the content and keeps the
// `.tint`/`.task`/environment wiring at its call site.
//
// Five FIXED tabs, by design. There is no tab reordering, editing, or "more"
// overflow anywhere in this app, so tab order is a compile-time fact and the
// arrays below are safe to index positionally.

/// The five VoiceOver names, in tab order. One source for the shell's belt
/// labels, the writer's item labels, and the accessibility pin.
enum TitheTabShellNames {
    static let inTabOrder: [String] = [
        CopyBank.Redesign.Navigation.dashboardTab,
        CopyBank.Redesign.Navigation.scheduleTab,
        CopyBank.Redesign.Navigation.clarityTab,
        CopyBank.Redesign.Navigation.communityTab,
        CopyBank.Redesign.Navigation.profileTab,
    ]
}

struct TitheTabShell<Home: View, Schedule: View, Clarity: View, Community: View, Profile: View>: View {
    @Binding var selectedTab: Int
    @ViewBuilder var home: () -> Home
    @ViewBuilder var schedule: () -> Schedule
    @ViewBuilder var clarity: () -> Clarity
    @ViewBuilder var community: () -> Community
    @ViewBuilder var profile: () -> Profile

    // R10b (option C): each title goes through `TabBar.title(_:isSelected:)`,
    // so only the ACTIVE tab has a title at all — the SwiftUI half of the
    // ruling, and the only half iOS 26's glass bar renders (it ignores the
    // appearance's clear idle-title color; see the iOS 26 register on
    // `makeTabBarAppearance()`).
    //
    // The `.accessibilityLabel`s on the tab roots are BELT-ONLY: review C1
    // (2026-08-12) probed five placements of the modifier on iOS 26.2 and
    // none reaches the `UITabBarItem`, so they carry NOTHING on the OS
    // members run today. The VoiceOver names are carried by
    // `TabBarItemAccessibilityWriter` below, which writes the live items
    // directly and is pinned by `TabShellAccessibilityTests`. The modifiers
    // stay as a belt for OS members this Mac cannot probe (iOS 17/18 — see
    // the verification-gap note in the iOS 26 register).
    var body: some View {
        TabView(selection: $selectedTab) {
            home()
                .tabItem {
                    Image(systemName: TitheTabsTheme.TabBar.homeSymbol)
                    Text(TitheTabsTheme.TabBar.title(
                        TitheTabShellNames.inTabOrder[0],
                        isSelected: selectedTab == 0))
                }
                .accessibilityLabel(TitheTabShellNames.inTabOrder[0])
                .tag(0)

            schedule()
                .tabItem {
                    Image(systemName: TitheTabsTheme.TabBar.scheduleSymbol)
                    Text(TitheTabsTheme.TabBar.title(
                        TitheTabShellNames.inTabOrder[1],
                        isSelected: selectedTab == 1))
                }
                .accessibilityLabel(TitheTabShellNames.inTabOrder[1])
                .tag(1)

            clarity()
                .tabItem {
                    Image(systemName: TitheTabsTheme.TabBar.claritySymbol)
                    Text(TitheTabsTheme.TabBar.title(
                        TitheTabShellNames.inTabOrder[2],
                        isSelected: selectedTab == 2))
                }
                .accessibilityLabel(TitheTabShellNames.inTabOrder[2])
                .tag(2)

            community()
                .tabItem {
                    Image(systemName: TitheTabsTheme.TabBar.communitySymbol)
                    Text(TitheTabsTheme.TabBar.title(
                        TitheTabShellNames.inTabOrder[3],
                        isSelected: selectedTab == 3))
                }
                .accessibilityLabel(TitheTabShellNames.inTabOrder[3])
                .tag(3)

            profile()
                .tabItem {
                    Image(systemName: TitheTabsTheme.TabBar.settingsSymbol)
                    Text(TitheTabsTheme.TabBar.title(
                        TitheTabShellNames.inTabOrder[4],
                        isSelected: selectedTab == 4))
                }
                .accessibilityLabel(TitheTabShellNames.inTabOrder[4])
                .tag(4)
        }
        // The writer rides in the TabView's background so it shares the
        // TabView's window. `selectionStamp` makes SwiftUI call its update on
        // every selection change — the moment R10b flips titles and UIKit
        // would otherwise re-derive VoiceOver names from the new (empty)
        // strings.
        .background(TabBarItemAccessibilityWriter(
            labels: TitheTabShellNames.inTabOrder,
            selectionStamp: selectedTab
        ))
    }
}

// MARK: - The VoiceOver-name writer (review C1)

/// Writes the five tab names onto the LIVE `UITabBarItem`s.
///
/// WHY THIS EXISTS (review C1, 2026-08-12): SwiftUI's `.accessibilityLabel`
/// after `.tabItem` never reaches the `UITabBarItem` — probed in review on
/// iOS 26.2, five placements, all inert. R10b empties idle titles, and UIKit
/// derives a tab's VoiceOver name from its title, so without this writer four
/// of five tabs had NO accessible name — a WCAG 4.1.2 regression on primary
/// navigation. The only hook that provably works is the item itself:
/// `UITabBarItem.accessibilityLabel` set directly.
///
/// MECHANISM. A zero-size view in the TabView's background. Once in a window
/// it walks the window's view tree to the `UITabBar` that SwiftUI's TabView
/// is backed by and writes `accessibilityLabel` on each item, in tab order.
/// It re-applies after every SwiftUI update pass that changes the selection
/// (titles flip with selection under R10b, and SwiftUI may touch or replace
/// the items during that pass — hence the async hop to land AFTER the pass),
/// and retries briefly after joining a window because the bar and its items
/// are built around, not before, the background view.
///
/// FRAGILITY, stated honestly: this is introspection. It assumes (a) SwiftUI
/// backs TabView with a UIKit `UITabBar` in the same window, and (b)
/// `UITabBar.items` is in tab order. Both hold on every OS this app targets
/// (17–26) today; if either ever breaks, the writer finds nothing and does
/// nothing — and the pin in `TabShellAccessibilityTests`, which hosts the
/// real shell and asserts every item's accessible name in both selection
/// states, is what fails loudly. No custom tab bar, per the C1 constraint.
struct TabBarItemAccessibilityWriter: UIViewRepresentable {
    /// VoiceOver names, in tab order.
    let labels: [String]

    /// Never read. Its presence in the representable's value makes SwiftUI
    /// call `updateUIView` whenever the selection changes.
    let selectionStamp: Int

    func makeUIView(context: Context) -> TabBarItemLabelerView {
        let view = TabBarItemLabelerView()
        view.labels = labels
        view.isUserInteractionEnabled = false
        view.isAccessibilityElement = false
        return view
    }

    func updateUIView(_ view: TabBarItemLabelerView, context: Context) {
        view.labels = labels
        // After the CURRENT update pass: SwiftUI mutates the tab bar items in
        // this same pass, and a write landing before it would be overwritten.
        DispatchQueue.main.async { [weak view] in
            view?.apply()
        }
    }
}

/// The writer's UIView half. Separate class (not a nested type) so the test
/// target can exercise `firstTabBar(in:)` against its own hierarchy.
final class TabBarItemLabelerView: UIView {
    var labels: [String] = []

    /// Bounded retry budget for the just-joined-a-window case; see
    /// `didMoveToWindow`. 20 × 50ms ≈ one second of patience, then the
    /// selection-change re-applies are the safety net.
    private var retriesRemaining = 0

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil else { return }
        retriesRemaining = 20
        applyWhenReady()
    }

    private func applyWhenReady() {
        guard !apply(), retriesRemaining > 0 else { return }
        retriesRemaining -= 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            self?.applyWhenReady()
        }
    }

    /// One write of the labels onto the live items. Returns false when the
    /// bar (or its items) does not exist yet.
    @discardableResult
    func apply() -> Bool {
        guard let window,
              let items = Self.firstTabBar(in: window)?.items,
              !items.isEmpty else { return false }
        for (index, item) in items.enumerated() where index < labels.count {
            item.accessibilityLabel = labels[index]
        }
        return true
    }

    /// Depth-first search for the window's tab bar. The app has exactly one
    /// TabView, so "first" is "the" — a second TabView in the same window
    /// would need this to scope to its own ancestry instead.
    static func firstTabBar(in view: UIView) -> UITabBar? {
        if let bar = view as? UITabBar { return bar }
        for subview in view.subviews {
            if let bar = firstTabBar(in: subview) { return bar }
        }
        return nil
    }
}
