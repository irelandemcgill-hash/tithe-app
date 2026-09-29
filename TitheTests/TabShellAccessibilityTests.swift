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
        /// The bottom safe area the Home tab's content actually sees; nil until it reports, so a
        /// row that reads it cannot pass before the page has laid out.
        @Published var homeBottomInset: CGFloat?
        /// Whether the Home page currently hides the shell's bar (as a push or a seeded fixture does).
        @Published var hidesBar = false
        /// Step 2, Task 9: the shell's select-tab action as the Home page reads it from its
        /// environment; nil until the page appears.
        var selectTab: ((TitheTabBar.Tab) -> Void)?
    }

    /// Reads `titheSelectTab` where a tab's content reads it (inside the tab's NavigationStack).
    private struct SelectTabProbe: View {
        let model: SelectionModel
        @Environment(\.titheSelectTab) private var selectTab
        var body: some View {
            Color.clear.onAppear { model.selectTab = selectTab }
        }
    }

    private struct Harness: View {
        @ObservedObject var model: SelectionModel
        var body: some View {
            TitheTabShell(selectedTab: $model.tab) {
                NavigationStack {
                    GeometryReader { proxy in
                        Color.clear.onChange(of: proxy.safeAreaInsets.bottom, initial: true) { _, new in
                            model.homeBottomInset = new
                        }
                    }
                    .modifier(HideIf(hides: model.hidesBar))
                    .background(SelectTabProbe(model: model))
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

    /// The five names as literals (not read from the shell's own array or CopyBank) so a shell that
    /// wires the wrong names cannot certify itself.
    private let expectedNames = ["Home", "Schedule", "Clarity", "Community", "Settings"]

    private var window: UIWindow?

    override func tearDown() {
        window?.isHidden = true
        window = nil
        super.tearDown()
    }

    /// Hosts the real shell and returns once the drawn bar's five items are on screen.
    private func hostShell(file: StaticString = #filePath, line: UInt = #line) -> SelectionModel {
        let model = SelectionModel()
        let host = UIHostingController(rootView: Harness(model: model))
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        self.window = window
        XCTAssertTrue(pump { self.allItemsPresent() }, "the drawn bar never appeared", file: file, line: line)
        return model
    }

    /// Pumps the main run loop until `condition` holds or the deadline passes (no fixed sleeps: the
    /// house rule). Returns whether the condition held.
    @discardableResult
    private func pump(timeout: TimeInterval = 5, until condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() && Date() < deadline {
            window?.layoutIfNeeded()
            RunLoop.current.run(until: Date().addingTimeInterval(0.02))
        }
        return condition()
    }

    private func allItemsPresent() -> Bool { expectedNames.allSatisfy { item($0) != nil } }
    private func noItemsPresent() -> Bool { expectedNames.allSatisfy { item($0) == nil } }

    /// The shell's UITabBarController, found the way the inset writer finds it.
    private func shellController() -> UITabBarController? {
        guard let window, let bar = nativeTabBars(in: window).first else { return nil }
        return TabBarInsetView.tabBarController(of: bar)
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
        let bar = TitheTabBar.Metrics.shellBarHeight
        XCTAssertTrue(pump { self.shellController()?.additionalSafeAreaInsets.bottom == bar
            && (model.homeBottomInset ?? 0) >= bar },
                      "the tab page never received the bar's height as bottom safe area "
                      + "(controller \(String(describing: shellController()?.additionalSafeAreaInsets.bottom)), "
                      + "page \(String(describing: model.homeBottomInset)))")
        XCTAssertEqual(try XCTUnwrap(shellController()).additionalSafeAreaInsets.bottom, bar)
        XCTAssertGreaterThanOrEqual(try XCTUnwrap(model.homeBottomInset), bar,
                                    "the Home page's own bottom safe area does not include the bar's height")
    }

    /// A screen that hides the drawn bar (a push, a seeded fixture) takes the bar AND its inset away, and
    /// when it goes both come back. Driven through the model in three steps: shown (5 items, inset 58),
    /// hidden (no items, inset 0, the page reports a smaller inset), shown again (5 items, inset 58).
    /// The page's reported inset is reset to nil before each flip so it can only pass on a fresh report.
    ///
    /// Mutation-verified: `TitheTabBarVisibility.show()` that does not decrement fails the last step;
    /// `titheHidesShellTabBar()` made a no-op fails the middle step; the writer not re-applying on a
    /// value change fails the inset rows.
    func testAHidingScreenRemovesTheBarAndInsetAndItsReturnRestoresBoth() throws {
        let model = hostShell()
        let bar = TitheTabBar.Metrics.shellBarHeight

        // 1 · shown
        XCTAssertTrue(pump { self.shellController()?.additionalSafeAreaInsets.bottom == bar
            && (model.homeBottomInset ?? 0) >= bar }, "step 1: bar and inset present")
        XCTAssertTrue(allItemsPresent(), "step 1: all five items")

        // 2 · hidden
        model.homeBottomInset = nil
        model.hidesBar = true
        XCTAssertTrue(pump { self.noItemsPresent() }, "step 2: the drawn bar is still on screen while a screen hides it")
        XCTAssertTrue(pump { self.shellController()?.additionalSafeAreaInsets.bottom == 0 },
                      "step 2: the inset was not given back")
        XCTAssertTrue(pump { (model.homeBottomInset ?? bar) < bar },
                      "step 2: the page never reported an inset smaller than the bar's height "
                      + "(last report \(String(describing: model.homeBottomInset)))")

        // 3 · shown again
        model.homeBottomInset = nil
        model.hidesBar = false
        XCTAssertTrue(pump { self.allItemsPresent() }, "step 3: the bar did not come back")
        XCTAssertTrue(pump { self.shellController()?.additionalSafeAreaInsets.bottom == bar },
                      "step 3: the inset did not come back")
        XCTAssertTrue(pump { (model.homeBottomInset ?? 0) >= bar },
                      "step 3: the page does not see the bar's height again (\(String(describing: model.homeBottomInset)))")
    }

    /// `.selected` sits on the active tab and only there, and it MOVES when the selection flips.
    func testTheSelectedTraitFollowsTheSelection() throws {
        let model = hostShell()
        for selected in 0..<5 {
            model.tab = selected
            XCTAssertTrue(pump { self.item(self.expectedNames[selected])?.accessibilityTraits.contains(.selected) == true },
                          "\(expectedNames[selected]) never became selected")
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
            // Activation is idempotent (selecting the selected tab), so it is retried until the bar
            // has finished laying out and the binding has moved.
            XCTAssertTrue(pump { _ = self.item(self.expectedNames[target])?.accessibilityActivate(); return model.tab == target },
                          "activating \(expectedNames[target]) did not select tab \(target)")
        }
    }

    /// Step 2, Task 9 (her H4 ruling: ""View terms" opens the Schedule tab"). A tab's content reaches
    /// the shell's selection through `titheSelectTab`, and selecting `.schedule` moves the shell's
    /// binding to the Schedule tab (1), as a tap on the bar's own item does.
    ///
    /// *** NAMED MUTANT `9-select-tab-noop`: the shell's `.environment(\.titheSelectTab)` closure
    /// ignores its tab; dies on the binding assertion. ***
    func testATabsContentSelectsTheScheduleTabThroughTheShell() throws {
        let model = hostShell()
        XCTAssertTrue(pump { model.selectTab != nil }, "the shell hands its tab content no select-tab action")
        XCTAssertEqual(TitheTabBar.Tab.schedule.shellIndex, 1)
        XCTAssertEqual(TitheTabBar.Tab.home.shellIndex, 0)
        model.selectTab?(.schedule)
        XCTAssertTrue(pump { model.tab == 1 }, "selecting .schedule did not move the shell to the Schedule tab")
        model.selectTab?(.home)
        XCTAssertTrue(pump { model.tab == 0 }, "selecting .home did not move the shell back")
    }

    /// The native bar is not drawn: two bars would double the tab stops for VoiceOver and the sight.
    func testTheNativeTabBarIsHiddenInTheShell() throws {
        _ = hostShell()
        let window = try XCTUnwrap(self.window)
        let bars = nativeTabBars(in: window)
        XCTAssertFalse(bars.isEmpty, "no native UITabBar found: the probe would pass vacuously")
        XCTAssertTrue(pump { bars.allSatisfy { $0.isHidden || $0.alpha == 0 || $0.window == nil || $0.frame.height == 0 } },
                      "the native UITabBar is visible under the drawn bar")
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
