import SwiftUI
import UIKit

// MARK: - TitheTabShell — the five-tab TabView
//
// This is the app's ONE tab shell, moved out of `TitheApp.body` (review C1,
// 2026-08-12) so a test can host the REAL construction. The five tab roots are
// injected; the tab bar (D1, 2026-09-29: the handoff's drawn `TitheTabBar`), the
// tags and the bar's visibility live here. `TitheApp` supplies the content and
// keeps the `.tint`/`.task`/environment wiring at its call site.
//
// Five FIXED tabs, by design. There is no tab reordering, editing, or "more"
// overflow anywhere in this app, so tab order is a compile-time fact and the
// arrays below are safe to index positionally.

/// The five tab names, in tab order: the native items' titles and the accessibility pins'
/// expectation of what the drawn bar's items are called.
enum TitheTabShellNames {
    static let inTabOrder: [String] = [
        CopyBank.Redesign.Navigation.dashboardTab,
        CopyBank.Redesign.Navigation.scheduleTab,
        CopyBank.Redesign.Navigation.clarityTab,
        CopyBank.Redesign.Navigation.communityTab,
        CopyBank.Redesign.Navigation.profileTab,
    ]
}

// MARK: - The shell bar's visibility (D1)

/// Counts the screens that want the shell's drawn bar out of the way: a push that draws its own
/// chrome (`titheRedesignPush()`), or a seeded fixture that draws its own bar
/// (`titheHidesShellTabBar()`). The native UITabBar is always hidden in the shell (see
/// `TitheTabShell`), so this is what replaces the old per-screen `.toolbar(.hidden, for: .tabBar)`
/// for the DRAWN bar. A count rather than a flag so a push opening while another closes cannot
/// leave the bar in the wrong state.
final class TitheTabBarVisibility: ObservableObject {
    @Published private(set) var hiders = 0
    var isHidden: Bool { hiders > 0 }
    func hide() { hiders += 1 }
    func show() { hiders = max(0, hiders - 1) }
}

private struct TitheTabBarVisibilityKey: EnvironmentKey {
    static let defaultValue: TitheTabBarVisibility? = nil
}

extension EnvironmentValues {
    /// Nil outside the shell (tests, previews, fixture routes): hiding is then a no-op.
    var titheTabBarVisibility: TitheTabBarVisibility? {
        get { self[TitheTabBarVisibilityKey.self] }
        set { self[TitheTabBarVisibilityKey.self] = newValue }
    }
}

private struct HidesShellTabBar: ViewModifier {
    @Environment(\.titheTabBarVisibility) private var visibility
    @State private var isHiding = false

    func body(content: Content) -> some View {
        content
            .toolbar(.hidden, for: .tabBar)
            .onAppear {
                guard !isHiding else { return }
                isHiding = true
                visibility?.hide()
            }
            .onDisappear {
                guard isHiding else { return }
                isHiding = false
                visibility?.show()
            }
    }
}

extension View {
    /// Take the shell's drawn tab bar away for as long as this view is on screen. The native
    /// bar is hidden by the shell already; the `.toolbar` line here keeps a view hosted outside
    /// the shell honest too.
    func titheHidesShellTabBar() -> some View {
        modifier(HidesShellTabBar())
    }
}

/// D1 (2026-09-29): the handoff's tab bar. The shell keeps `TabView(selection:)` for state and
/// navigation, hides the native bar (iOS 26's glass bar cannot draw the handoff's dimmed idle
/// items or drop its selection pill), and overlays the drawn `TitheTabBar` bound to
/// `selectedTab`. Tab content is inset by the bar's height, so nothing sits under it.
struct TitheTabShell<Home: View, Schedule: View, Clarity: View, Community: View, Profile: View>: View {
    @Binding var selectedTab: Int
    @ViewBuilder var home: () -> Home
    @ViewBuilder var schedule: () -> Schedule
    @ViewBuilder var clarity: () -> Clarity
    @ViewBuilder var community: () -> Community
    @ViewBuilder var profile: () -> Profile

    @StateObject private var visibility = TitheTabBarVisibility()

    private var activeTab: TitheTabBar.Tab {
        let tabs = TitheTabBar.Tab.allCases
        return tabs.indices.contains(selectedTab) ? tabs[selectedTab] : .home
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            tabRoot(home(), index: 0)
            tabRoot(schedule(), index: 1)
            tabRoot(clarity(), index: 2)
            tabRoot(community(), index: 3)
            tabRoot(profile(), index: 4)
        }
        .environment(\.titheTabBarVisibility, visibility)
        // An inset, not an overlay: it hands the tab content the bar's height as a bottom safe
        // area, so nothing sits under the bar, and it collapses to nothing when a screen hides it.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !visibility.isHidden {
                TitheTabBar(active: activeTab, style: .standard, surface: .tab, isShellBar: true) { tab in
                    if let index = TitheTabBar.Tab.allCases.firstIndex(of: tab) { selectedTab = index }
                }
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .transition(.opacity)
            }
        }
    }

    /// One tab: the native item stays (it carries the tag and the name, and is never drawn), the
    /// native bar is hidden.
    private func tabRoot<Root: View>(_ root: Root, index: Int) -> some View {
        root
            .toolbar(.hidden, for: .tabBar)
            .tabItem {
                Text(TitheTabsTheme.TabBar.title(TitheTabShellNames.inTabOrder[index],
                                                 isSelected: selectedTab == index))
            }
            .tag(index)
    }
}
