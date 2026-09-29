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

// MARK: - Selecting a tab from inside one (step 2, Task 9)

private struct TitheSelectTabKey: EnvironmentKey {
    static let defaultValue: ((TitheTabBar.Tab) -> Void)? = nil
}

extension EnvironmentValues {
    /// The shell's own tab selection, for a screen that sends the member to another tab (her H4
    /// ruling: ""View terms" opens the Schedule tab"). Set by `TitheTabShell`; nil outside it, where
    /// there is no tab to select.
    var titheSelectTab: ((TitheTabBar.Tab) -> Void)? {
        get { self[TitheSelectTabKey.self] }
        set { self[TitheSelectTabKey.self] = newValue }
    }
}

extension TitheTabBar.Tab {
    /// The tab's position in `TitheTabShell`: the order of `allCases`, which is the order the five
    /// roots are tagged in (home 0, schedule 1, clarity 2, community 3, profile 4).
    var shellIndex: Int { Self.allCases.firstIndex(of: self) ?? 0 }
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
        .environment(\.titheSelectTab) { tab in selectedTab = tab.shellIndex }
        // The content's inset is written onto the UITabBarController itself. A SwiftUI
        // `.safeAreaInset` / `.safeAreaPadding` around the TabView never reaches the tab pages
        // (they, and their NavigationStacks, are UIKit-hosted and take their safe area from the
        // controller chain; measured on iOS 26.2: Clarity's pill sat under the bar). The native
        // bar did exactly this, so nothing in a tab needs to know the bar is drawn.
        .background(TabBarInsetWriter(inset: visibility.isHidden ? 0 : TitheTabBar.Metrics.shellBarHeight))
        .overlay(alignment: .bottom) {
            if !visibility.isHidden {
                TitheTabBar(active: activeTab, style: .standard, surface: .tab, isShellBar: true) { tab in
                    selectedTab = tab.shellIndex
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

// MARK: - The content inset (D1)

/// Sets the hidden native bar's slot on the shell's `UITabBarController` to the drawn bar's height,
/// as `additionalSafeAreaInsets.bottom`, so every tab page (and every push inside it) gets the same
/// bottom safe area the native bar used to give. Zero while a screen hides the drawn bar.
///
/// MECHANISM. A zero-size view in the TabView's background. Once in a window it walks the window's
/// tree to the `UITabBar` SwiftUI's TabView is backed by (hidden, but present), climbs the responder
/// chain to its `UITabBarController`, and writes the inset; it re-applies after each SwiftUI update
/// and retries briefly after joining a window because the bar is built around, not before, it.
///
/// FRAGILITY, stated honestly: this is introspection (SwiftUI backs TabView with a UITabBarController
/// on iOS 17 to 26). If that ever changes it finds nothing and does nothing, and
/// `TabShellAccessibilityTests.testTabContentIsInsetByTheDrawnBarsHeight` is what fails.
struct TabBarInsetWriter: UIViewRepresentable {
    let inset: CGFloat

    func makeUIView(context: Context) -> TabBarInsetView {
        let view = TabBarInsetView()
        view.inset = inset
        view.isUserInteractionEnabled = false
        view.isAccessibilityElement = false
        return view
    }

    func updateUIView(_ view: TabBarInsetView, context: Context) {
        view.inset = inset
        DispatchQueue.main.async { [weak view] in view?.apply() }
    }
}

final class TabBarInsetView: UIView {
    var inset: CGFloat = 0
    private var retriesRemaining = 0
    /// Final review fix (2026-09-29): the controller, found once and held weakly, so an
    /// `updateUIView` (every SwiftUI update of the shell) writes the inset without walking the
    /// window's whole tree again. Re-found only when nil: never found yet, released, or dropped
    /// because this view moved to another window.
    private(set) weak var cachedController: UITabBarController?
    /// How many times the window's tree has been walked. Read by the pin that holds the cache.
    private(set) var treeWalks = 0

    override func didMoveToWindow() {
        super.didMoveToWindow()
        cachedController = nil
        guard window != nil else { return }
        retriesRemaining = 20
        applyWhenReady()
    }

    private func applyWhenReady() {
        guard !apply(), retriesRemaining > 0 else { return }
        retriesRemaining -= 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in self?.applyWhenReady() }
    }

    /// One write. Returns false when the controller does not exist yet.
    @discardableResult
    func apply() -> Bool {
        guard let controller = cachedController ?? findController() else { return false }
        cachedController = controller
        var insets = controller.additionalSafeAreaInsets
        if insets.bottom != inset {
            insets.bottom = inset
            controller.additionalSafeAreaInsets = insets
        }
        return true
    }

    /// The one tree walk: the window's tab bar, then its controller up the responder chain.
    private func findController() -> UITabBarController? {
        guard let window else { return nil }
        treeWalks += 1
        guard let bar = Self.firstTabBar(in: window) else { return nil }
        return Self.tabBarController(of: bar)
    }

    /// Depth-first search for the window's tab bar. The app has exactly one TabView.
    static func firstTabBar(in view: UIView) -> UITabBar? {
        if let bar = view as? UITabBar { return bar }
        for subview in view.subviews {
            if let bar = firstTabBar(in: subview) { return bar }
        }
        return nil
    }

    static func tabBarController(of bar: UITabBar) -> UITabBarController? {
        var responder: UIResponder? = bar
        while let next = responder {
            if let controller = next as? UITabBarController { return controller }
            responder = next.next
        }
        return nil
    }
}
