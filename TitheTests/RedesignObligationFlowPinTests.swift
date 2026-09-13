import XCTest
@testable import Tithe

// MARK: - RedesignObligationFlowPinTests
//
// Obligation plan Task 0 (must-fix 18, walk W2). The in-shell nodes' bottom controls sat under
// the shipped tab bar on the live route (`obPending`'s Done pill hidden behind it, the Day-7
// alert card's last row cut) because each screen's outer `.ignoresSafeArea()` ignores the bottom
// too, which is right on the fixture route (full 874pt frame) and wrong inside the tab shell.
// This pin holds the fix: a `respectsBottomInset` flag on each in-shell node, defaulted `false`
// so the fixture route is byte-identical, and `RedesignHomeFlow` passing `!showsTabBar` at every
// construction site.
final class RedesignObligationFlowPinTests: XCTestCase {
    func test_everyInShellNodeConditionsItsSafeAreaOnTheShippedBar() throws {
        for path in ["Tithe/Screens/Redesign/ObPendingScreen.swift", "Tithe/Screens/Redesign/HomeScreen.swift",
                     "Tithe/Screens/Redesign/HomeCommitFlowScreens.swift", "Tithe/Screens/Redesign/HomeIdleScreen.swift"] {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
            XCTAssertTrue(code.contains("var respectsBottomInset: Bool = false"), "\(path) declares the inset flag")
            XCTAssertTrue(code.contains("respectsBottomInset ? [.top, .horizontal] : .all"), "\(path) conditions its outer ignoresSafeArea")
        }
        let flow = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift"))
        XCTAssertEqual(flow.components(separatedBy: "respectsBottomInset: !showsTabBar").count - 1, 5,
                       "the flow passes the inset at its five construction sites (standard, idle, soon, reclaimed, pending)")
    }
}
