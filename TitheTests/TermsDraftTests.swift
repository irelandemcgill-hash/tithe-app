import XCTest
@testable import Tithe

/// SEAM: the whole screen edits ONE value. If the draft can hold a state the
/// engine cannot honor — a method with no destination, a window that ends
/// before it starts, an empty app selection — the screen can offer a session
/// that fails at the chokepoint. These pins make those states unrepresentable
/// or refused, in the draft, before any view exists.
final class TermsDraftTests: XCTestCase {

    func testAWindowThatEndsBeforeItStartsIsNotCommittable() {
        let start = Date(timeIntervalSince1970: 36_000)
        let draft = TermsDraft.fixture(start: start, end: start.addingTimeInterval(-60))
        XCTAssertEqual(draft.commitBlocker, .windowInverted,
                       "a window that ends before it starts must be refused, not silently reordered")
    }

    func testAnEmptySelectionBlocksTheBeginAction() {
        let draft = TermsDraft.fixture(hasShieldableApps: false)
        XCTAssertEqual(draft.commitBlocker, .noAppsSelected,
                       "starting with nothing shielded is the P0-1 class — the draft refuses it")
    }

    func testDurationIsDerivedFromTheWindowNeverStored() {
        let start = Date(timeIntervalSince1970: 36_000)
        let draft = TermsDraft.fixture(start: start, end: start.addingTimeInterval(90 * 60))
        XCTAssertEqual(draft.durationMinutes, 90,
                       "duration is a function of the window; storing both invites disagreement")
    }

    func testAValidDraftHasNoBlocker() {
        XCTAssertNil(TermsDraft.fixture().commitBlocker)
    }

    func testTheMethodOrderIsTheRuledOrder() {
        XCTAssertEqual(TermsDraft.selectableMethods, TitheMethod.allCases,
                       "R3/§2.1: Future -> Fitness -> Philanthropy, one source (TitheMethod.allCases)")
    }
}

private extension TermsDraft {
    static func fixture(
        method: TitheMethod = .future,
        start: Date = Date(timeIntervalSince1970: 36_000),
        end: Date = Date(timeIntervalSince1970: 36_000 + 5_400),
        hasShieldableApps: Bool = true
    ) -> TermsDraft {
        TermsDraft(method: method, amount: 25, fitnessGoal: nil,
                   windowStart: start, windowEnd: end,
                   hasShieldableApps: hasShieldableApps,
                   shieldDuringCalendarEvents: true, repeatDays: [])
    }
}
