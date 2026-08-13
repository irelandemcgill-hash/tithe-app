import XCTest
@testable import Tithe
import SwiftUI
import UIKit

// MARK: - TabShellAccessibilityTests
//
// The review-C1 pin (2026-08-12). R10b empties idle tab titles, UIKit derives
// a tab's VoiceOver name from its title, and SwiftUI's `.accessibilityLabel`
// after `.tabItem` was PROVED in review never to reach the `UITabBarItem`
// (five placements, all inert) — so for one commit, four of five tabs had no
// accessible name at all: a WCAG 4.1.2 regression on primary navigation.
//
// The fix is `TabBarItemAccessibilityWriter` (TitheTabShell.swift), which
// writes the live items directly. These tests host the REAL `TitheTabShell` —
// the same struct `TitheApp` mounts, with stub tab roots — in a
// `UIHostingController` inside a window (the review probe's own shape) and
// assert what the live `UITabBarItem`s actually expose.
//
// Mutation contract (the review's key demand): remove the label-setting walk
// in `TabBarItemLabelerView.apply()` and
// testEveryTabBarItemExposesANonEmptyAccessibleNameInBothSelectionStates dies.
final class TabShellAccessibilityTests: XCTestCase {

    // MARK: - Harness

    /// Selection lives outside the view so the test can drive tab flips the
    /// way the app does — through the binding, which is what makes R10b flip
    /// the titles.
    private final class SelectionModel: ObservableObject {
        @Published var tab = 0
    }

    private struct Harness: View {
        @ObservedObject var model: SelectionModel
        var body: some View {
            TitheTabShell(selectedTab: $model.tab) {
                Color.clear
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

    /// The five names asserted from CopyBank directly (not from the shell's
    /// own array) so a shell that wires the wrong names cannot certify itself.
    private let expectedNames = [
        CopyBank.Redesign.Navigation.dashboardTab,
        CopyBank.Redesign.Navigation.scheduleTab,
        CopyBank.Redesign.Navigation.clarityTab,
        CopyBank.Redesign.Navigation.communityTab,
        CopyBank.Redesign.Navigation.profileTab,
    ]

    private var window: UIWindow?

    override func tearDown() {
        window?.isHidden = true
        window = nil
        super.tearDown()
    }

    /// Hosts the real shell in a window and returns the model driving it.
    private func hostShell() -> SelectionModel {
        let model = SelectionModel()
        let host = UIHostingController(rootView: Harness(model: model))
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        self.window = window
        return model
    }

    /// Pumps the main run loop until `condition` holds or `timeout` passes.
    /// The writer applies labels on the runloop turn AFTER SwiftUI's update
    /// pass (by design — see its doc), so assertions poll rather than assume
    /// a fixed number of turns.
    private func pump(timeout: TimeInterval = 5, until condition: () -> Bool) {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() && Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        }
    }

    private func tabBarItems() -> [UITabBarItem] {
        guard let window,
              let bar = TabBarItemLabelerView.firstTabBar(in: window) else { return [] }
        return bar.items ?? []
    }

    private func allItemsCarryExpectedLabels() -> Bool {
        let items = tabBarItems()
        return items.count == expectedNames.count
            && zip(items, expectedNames).allSatisfy { $0.accessibilityLabel == $1 }
    }

    // MARK: - The C1 pin

    /// EVERY `UITabBarItem` exposes a non-empty accessible name — in BOTH
    /// selection states of an idle→active flip (tab 1 goes idle→active, tab 0
    /// active→idle; R10b flips both titles in the same pass, which is exactly
    /// when UIKit would re-derive names from the new, empty strings).
    ///
    /// Mutation-verified: removing the label-setting loop in
    /// `TabBarItemLabelerView.apply()` fails both halves of this test.
    func testEveryTabBarItemExposesANonEmptyAccessibleNameInBothSelectionStates() throws {
        let model = hostShell()

        for (state, selection) in [("initial (tab 0 active)", 0), ("after flip (tab 1 active)", 1)] {
            model.tab = selection
            pump { allItemsCarryExpectedLabels() }

            let items = tabBarItems()
            XCTAssertEqual(items.count, 5, "\(state): the hosted shell did not produce five UITabBarItems")

            for (index, item) in items.enumerated() {
                // The review's exact demand: an accessible NAME, from
                // accessibilityLabel or title, never empty.
                let name = item.accessibilityLabel ?? item.title ?? ""
                XCTAssertFalse(name.isEmpty,
                               "\(state): tab \(index) has NO accessible name — WCAG 4.1.2 on primary navigation")
                // And the stronger pin: the writer's label, verbatim.
                XCTAssertEqual(item.accessibilityLabel, expectedNames[index],
                               "\(state): tab \(index) lost its CopyBank VoiceOver name")
            }
        }
    }

    // MARK: - M3: tag / isSelected agreement

    /// Each `.tabItem`'s `.tag(n)` and its `isSelected: selectedTab == n`
    /// check are written independently in the shell; a swapped index would
    /// title the WRONG tab (or none) under R10b. Table-tested by selecting
    /// every tab in turn against the live bar: the title must land on exactly
    /// the selected item.
    func testTagAndIsSelectedIndexAgreeOnEveryTab() throws {
        let model = hostShell()

        for selected in 0..<5 {
            model.tab = selected
            pump {
                let items = tabBarItems()
                return items.count == 5 && items[selected].title == expectedNames[selected]
            }

            let items = tabBarItems()
            XCTAssertEqual(items.count, 5, "the hosted shell did not produce five UITabBarItems")
            for (index, item) in items.enumerated() {
                if index == selected {
                    XCTAssertEqual(item.title, expectedNames[index],
                                   "tab \(index) is selected but does not carry its title — its tag and isSelected index disagree")
                } else {
                    XCTAssertEqual(item.title ?? "", "",
                                   "tab \(index) is idle but shows a title while \(selected) is selected — a tag/isSelected index points at the wrong tab")
                }
            }
        }
    }
}
