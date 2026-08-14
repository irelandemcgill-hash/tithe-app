import XCTest
@testable import Tithe

final class IntentionTests: XCTestCase {

    // MARK: Validation

    func testAnIntentionWithNoSentenceIsRefused() {
        var draft = Intention.fixture()
        draft.statement = "   \n  "
        XCTAssertEqual(draft.blocker, .statementEmpty,
                       "the statement is the member's own words — an intention without one is not member-authored")
    }

    func testAWindowThatEndsBeforeItStartsIsRefused() {
        let start = Date(timeIntervalSince1970: 36_000)
        let draft = Intention.fixture(windowStart: start, windowEnd: start.addingTimeInterval(-60))
        XCTAssertEqual(draft.blocker, .windowInverted)
    }

    func testACommitmentToNoDaysIsRefused() {
        let draft = Intention.fixture(days: [])
        XCTAssertEqual(draft.blocker, .noDays,
                       "a commitment to no days is not a commitment")
    }

    func testADayOutsideTheCalendarBandIsRefused() {
        let draft = Intention.fixture(days: [0, 3])
        XCTAssertEqual(draft.blocker, .dayOutOfBand,
                       "0 is not a weekday Calendar can produce; such a commitment could never be matched")
    }

    func testAValidIntentionHasNoBlocker() {
        XCTAssertNil(Intention.fixture().blocker)
    }

    // MARK: Precedence
    // The order decides which copy a disabled control shows. Nothing else
    // pins it. (`noDays` and `dayOutOfBand` are mutually exclusive — an empty
    // set contains nothing — so their relative order is unobservable and has
    // no test.)

    func testTheStatementRefusalOutranksTheWindowRefusal() {
        let start = Date(timeIntervalSince1970: 36_000)
        var draft = Intention.fixture(windowStart: start, windowEnd: start.addingTimeInterval(-60))
        draft.statement = "  "
        XCTAssertEqual(draft.blocker, .statementEmpty,
                       "the member's sentence is reported first — reorder past .windowInverted and this fails")
    }

    func testTheWindowRefusalOutranksTheDayRefusals() {
        let start = Date(timeIntervalSince1970: 36_000)
        let draft = Intention.fixture(windowStart: start,
                                      windowEnd: start.addingTimeInterval(-60), days: [])
        XCTAssertEqual(draft.blocker, .windowInverted)
    }

    // MARK: Lifecycle

    func testARetiredIntentionIsNotActive() {
        var intention = Intention.fixture()
        XCTAssertTrue(intention.isActive)
        intention.retiredAt = Date(timeIntervalSince1970: 1)
        XCTAssertFalse(intention.isActive,
                       "retired intentions are kept as history but are not the standing one")
    }

    // MARK: Territory is a persistence key

    func testTerritoryRawValuesAreFrozenPersistenceKeys() {
        // These strings are persisted inside a member's Intention. Renaming a
        // case silently orphans their intention — change this list only
        // alongside a migration.
        XCTAssertEqual(Territory.allCases.map(\.rawValue),
                       ["presence", "deepWork", "fitness", "relationships",
                        "followThrough", "wealth", "creativity", "rest"])
    }

    func testTerritoryOrderIsTheDeclarationOrder() {
        XCTAssertEqual(Territory.allCases.first, .presence)
        XCTAssertEqual(Territory.allCases.last, .rest,
                       "declaration order is the single source for display order (the TitheMethod.allCases precedent)")
    }
}

extension Intention {
    static func fixture(
        statement: String = "I want my evenings back so I can be present with my family.",
        territory: Territory = .presence,
        windowStart: Date = Date(timeIntervalSince1970: 64_800),
        windowEnd: Date = Date(timeIntervalSince1970: 72_000),
        days: Set<Int> = [2, 3, 4, 5, 6],
        createdAt: Date = Date(timeIntervalSince1970: 1_760_000_000),
        retiredAt: Date? = nil
    ) -> Intention {
        Intention(statement: statement, territory: territory,
                  windowStart: windowStart, windowEnd: windowEnd,
                  days: days, createdAt: createdAt, retiredAt: retiredAt)
    }
}
