import XCTest
@testable import Tithe

/// Part 2 plan 3, Task 4 (G13; ruling C4). The 24-hour earliest block reads as a bare 12-hour
/// number on the node; nil stays nil so the line drops.
final class RedesignCelebrationMappingTests: XCTestCase {

    /// *** NAMED MUTANT — hardcoding 7 (the frame's literal) dies on the 18 -> 6 assertion. ***
    func test_displayHourMapsMidnightNoonAndAfternoon() {
        XCTAssertEqual(RedesignCelebrationMapping.displayHour(from24: 0), 12)
        XCTAssertEqual(RedesignCelebrationMapping.displayHour(from24: 7), 7)
        XCTAssertEqual(RedesignCelebrationMapping.displayHour(from24: 12), 12)
        XCTAssertEqual(RedesignCelebrationMapping.displayHour(from24: 18), 6)
        XCTAssertEqual(RedesignCelebrationMapping.displayHour(from24: 23), 11)
    }

    func test_nilStaysNilSoTheLineDrops() {
        XCTAssertNil(RedesignCelebrationMapping.displayHour(from24: nil))
    }

    func test_theFixtureHourIsItsOwnDisplayHour() {
        XCTAssertEqual(RedesignCelebrationMapping.displayHour(from24: ScreenFixtures.redesignStartHour), ScreenFixtures.redesignStartHour)
    }
}
