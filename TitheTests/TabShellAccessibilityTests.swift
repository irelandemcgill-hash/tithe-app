import XCTest
@testable import Tithe
import SwiftUI
import UIKit

// MARK: - TabShellAccessibilityTests
//
// The review-C1 pin (2026-08-12), moved onto the DRAWN bar by D1 (2026-09-29). The live shell used to
// carry a native UITabBar whose items needed a VoiceOver-name writer; it now hides the native bar and
// overlays the handoff's `TitheTabBar`. These tests host the REAL `TitheTabShell` (the struct `TitheApp`
// mounts, with stub tab roots) in a window and read the LIVE accessibility surface: all five tabs are
// reachable buttons with their title-case names, the selected one carries `.selected`, each announces its
// position, activating one changes the selection, and the native bar is not drawn.
final class TabShellAccessibilityTests: XCTestCase {

    // MARK: - Harness

    private static let automationEnabled: Bool = {
        guard let handle = dlopen("/usr/lib/libAccessibility.dylib", RTLD_NOW),
              let symbol = dlsym(handle, "_AXSSetAutomationEnabled") else { return false }
        typealias SetAutomationEnabled = @convention(c) (Bool) -> Void
        unsafeBitCast(symbol, to: SetAutomationEnabled.self)(true)
        return true
    }()

    override func setUpWithError() throws {
        try super.setUpWithError()
        XCTAssertTrue(Self.automationEnabled,
                      "could not attach the accessibility automation switch — these pins would pass vacuously")
    }

    private final class SelectionModel: ObservableObject {
        @Published var tab = 0
        /// The bottom safe area the Home tab's content actually sees.
        @Published var homeBottomInset: CGFloat = -1
    }

    private struct Harness: View {
        @ObservedObject var model: SelectionModel
        var hidesBarOnHome = false
        var body: some View {
            TitheTabShell(selectedTab: $model.tab) {
                NavigationStack {
                    GeometryReader { proxy in
                        Color.clear.onChange(of: proxy.safeAreaInsets.bottom, initial: true) { _, new in
                            model.homeBottomInset = new
                        }
                    }
                    .modifier(HideIf(hides: hidesBarOnHome))
                }
            } schedule: {
                Color.clear
            } clarity: {
                Color.clear
            } community: {
                Color.clear
            } profile: {
                Color.clear
            }
        }
    }

    private struct HideIf: ViewModifier {
        let hides: Bool
        @ViewBuilder func body(content: Content) -> some View {
            if hides { content.titheHidesShellTabBar() } else { content }
        }
    }

    /// The five names asserted from CopyBank directly (not from the shell's own array) so a shell that
    /// wires the wrong names cannot certify itself.
    private let expectedNames = ["Home", "Schedule", "Clarity", "Community", "Settings"]

    private var window: UIWindow?

    override func tearDown() {
        window?.isHidden = true
        window = nil
        super.tearDown()
    }

    private func hostShell(hidesBarOnHome: Bool = false) -> SelectionModel {
        let model = SelectionModel()
        let host = UIHostingController(rootView: Harness(model: model, hidesBarOnHome: hidesBarOnHome))
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        self.window = window
        settle()
        return model
    }

    private func settle(_ seconds: TimeInterval = 0.4) {
        RunLoop.current.run(until: Date().addingTimeInterval(seconds))
    }

    private func elements() -> [NSObject] {
        guard let window else { return [] }
        var found: [NSObject] = []
        var seen = Set<ObjectIdentifier>()
        func walk(_ node: NSObject) {
            guard seen.insert(ObjectIdentifier(node)).inserted else { return }
            // A hidden native tab bar still owns `_UITabButton` elements; only what is on screen counts.
            if let view = node as? UIView, view.isHidden || view.alpha < 0.01 { return }
            if node.isAccessibilityElement { found.append(node) }
            if let children = node.accessibilityElements as? [NSObject] { for child in children { walk(child) } }
            let count = node.accessibilityElementCount()
            if count != NSNotFound && count > 0 {
                for index in 0..<count {
                    if let child = node.accessibilityElement(at: index) as? NSObject { walk(child) }
                }
            }
            if let view = node as? UIView { for sub in view.subviews { walk(sub) } }
        }
        walk(window)
        return found
    }

    /// Every node in the accessibility tree that carries the system tab-bar trait.
    private func tabBarContainers() -> [NSObject] {
        guard let window else { return [] }
        var found: [NSObject] = []
        var seen = Set<ObjectIdentifier>()
        func walk(_ node: NSObject) {
            guard seen.insert(ObjectIdentifier(node)).inserted else { return }
            if let view = node as? UIView, view.isHidden || view.alpha < 0.01 { return }
            if node.accessibilityTraits.contains(.tabBar), !(node is UITabBar) { found.append(node) }
            if let children = node.accessibilityElements as? [NSObject] { for child in children { walk(child) } }
            let count = node.accessibilityElementCount()
            if count != NSNotFound && count > 0 {
                for index in 0..<count {
                    if let child = node.accessibilityElement(at: index) as? NSObject { walk(child) }
                }
            }
            if let view = node as? UIView { for sub in view.subviews { walk(sub) } }
        }
        walk(window)
        return found
    }

    private func item(_ name: String) -> NSObject? {
        elements().first { $0.accessibilityLabel == name }
    }

    private func nativeTabBars(in view: UIView) -> [UITabBar] {
        var bars: [UITabBar] = []
        if let bar = view as? UITabBar { bars.append(bar) }
        for sub in view.subviews { bars += nativeTabBars(in: sub) }
        return bars
    }

    // MARK: - The pins

    /// Every one of the five tabs is reachable: one element each, carrying its title-case name (not the
    /// uppercase the bar draws) and the button trait; the container carries the system tab-bar trait, so
    /// VoiceOver announces "Tab, 1 of 5" in its own words (no string of ours).
    ///
    /// Mutation-verified: dropping the `Button` wrapper (the `onSelect` branch) in `TitheTabBar.tabItem`
    /// fails the button-trait row; dropping `.isTabBar` fails the container test below.
    func testAllFiveTabsAreReachableButtonsWithTheirNames() throws {
        _ = hostShell()
        for name in expectedNames {
            let element = try XCTUnwrap(item(name), "no accessibility element named \"\(name)\" — VoiceOver cannot reach it")
            XCTAssertTrue(element.accessibilityTraits.contains(.button), "\(name) is not a button")
        }
        XCTAssertFalse(elements().contains { $0.accessibilityLabel == "HOME" },
                       "the name must stay title case; uppercase is display only")
    }

    /// The five items sit in ONE container that carries the tab-bar trait: that trait is what makes
    /// VoiceOver say each item's position on its own.
    func testTheItemsSitInOneContainerWithTheSystemTabBarTrait() throws {
        _ = hostShell()
        XCTAssertEqual(tabBarContainers().count, 1, "exactly one drawn tab-bar container must be on screen")
    }

    /// The tab pages get the drawn bar's height as bottom safe area, written onto the
    /// UITabBarController (a SwiftUI inset around the TabView never reaches the UIKit-hosted pages;
    /// that is how Clarity's pill ended up under the bar). Both the mechanism and its effect are read.
    ///
    /// Mutation-verified: an inset of 0 in `TitheTabShell`'s `TabBarInsetWriter` fails both rows.
    func testTabContentIsInsetByTheDrawnBarsHeight() throws {
        let model = hostShell()
        settle(0.8)
        let window = try XCTUnwrap(self.window)
        window.layoutIfNeeded()
        settle(0.5)
        let bar = try XCTUnwrap(nativeTabBars(in: window).first)
        let controller = try XCTUnwrap(TabBarInsetView.tabBarController(of: bar))
        XCTAssertEqual(controller.additionalSafeAreaInsets.bottom, TitheTabBar.Metrics.shellBarHeight)
        XCTAssertGreaterThanOrEqual(model.homeBottomInset, TitheTabBar.Metrics.shellBarHeight,
                                    "the Home page's own bottom safe area does not include the bar's height")
    }

    /// A screen that hides the drawn bar gets the inset back (full-bleed), and the count restores it.
    func testAHidingScreenGivesTheInsetBack() throws {
        let model = hostShell(hidesBarOnHome: true)
        settle(0.8)
        let window = try XCTUnwrap(self.window)
        let bar = try XCTUnwrap(nativeTabBars(in: window).first)
        let controller = try XCTUnwrap(TabBarInsetView.tabBarController(of: bar))
        XCTAssertEqual(controller.additionalSafeAreaInsets.bottom, 0)
        XCTAssertLessThan(model.homeBottomInset, TitheTabBar.Metrics.shellBarHeight)
    }

    /// `.selected` sits on the active tab and only there, and it MOVES when the selection flips.
    func testTheSelectedTraitFollowsTheSelection() throws {
        let model = hostShell()
        for selected in 0..<5 {
            model.tab = selected
            settle()
            for (index, name) in expectedNames.enumerated() {
                let element = try XCTUnwrap(item(name))
                XCTAssertEqual(element.accessibilityTraits.contains(.selected), index == selected,
                               "\(name) selected trait wrong while tab \(selected) is active")
            }
        }
    }

    /// Activating an item (VoiceOver double-tap) selects its tab through the shell's binding.
    ///
    /// Mutation-verified: an `onSelect` that ignores the tab fails here.
    func testActivatingATabSelectsIt() throws {
        let model = hostShell()
        for target in [3, 1, 4, 0, 2] {
            let element = try XCTUnwrap(item(expectedNames[target]))
            XCTAssertTrue(element.accessibilityActivate(), "\(expectedNames[target]) did not activate")
            settle()
            XCTAssertEqual(model.tab, target, "activating \(expectedNames[target]) did not select tab \(target)")
        }
    }

    /// The native bar is not drawn: two bars would double the tab stops for VoiceOver and the sight.
    func testTheNativeTabBarIsHiddenInTheShell() throws {
        _ = hostShell()
        let window = try XCTUnwrap(self.window)
        for bar in nativeTabBars(in: window) {
            XCTAssertTrue(bar.isHidden || bar.alpha == 0 || bar.window == nil || bar.frame.height == 0,
                          "the native UITabBar is visible under the drawn bar")
        }
    }

    /// A screen that draws its own chrome (a push, a seeded fixture) takes the shell's drawn bar away, and
    /// the bar comes back when it goes. With nothing hiding, all five items are present.
    ///
    /// Mutation-verified: making `titheHidesShellTabBar()` a no-op leaves the five items and dies here.
    func testAHidingScreenRemovesTheDrawnBar() throws {
        _ = hostShell(hidesBarOnHome: true)
        for name in expectedNames {
            XCTAssertNil(item(name), "\(name) is still on screen while a screen hides the shell's bar")
        }
    }

    func testTheVisibilityCountNeverGoesNegativeAndRestoresTheBar() {
        let visibility = TitheTabBarVisibility()
        visibility.show()
        XCTAssertFalse(visibility.isHidden)
        visibility.hide(); visibility.hide()
        visibility.show()
        XCTAssertTrue(visibility.isHidden, "two hiders, one gone: still hidden")
        visibility.show()
        XCTAssertFalse(visibility.isHidden)
    }
}
