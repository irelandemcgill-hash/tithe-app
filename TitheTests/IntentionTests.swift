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

    // MARK: Store

    func testAnEmptyStoreHasNoStandingIntention() {
        let store = IntentionStore(defaults: Self.freshDefaults())
        XCTAssertNil(store.load(),
                     "no intention is nil — never a blank one the UI would render as the member's own words")
        XCTAssertTrue(store.all().isEmpty)
    }

    func testASavedIntentionLoadsBackIdentically() {
        let defaults = Self.freshDefaults()
        let store = IntentionStore(defaults: defaults)
        let intention = Intention.fixture(statement: "I want my mornings back for deep work.",
                                          territory: .deepWork)
        XCTAssertEqual(store.save(intention), .saved, "a valid intention is accepted")
        XCTAssertEqual(store.load(), intention,
                       "every part of what the member wrote survives the trip")
    }

    func testSavingANewIntentionRetiresTheStandingOneAndKeepsIt() {
        let defaults = Self.freshDefaults()
        let store = IntentionStore(defaults: defaults)
        let first = Intention.fixture(statement: "I want my evenings back.",
                                      createdAt: Date(timeIntervalSince1970: 1_000))
        let second = Intention.fixture(statement: "I want my mornings back for deep work.",
                                       territory: .deepWork,
                                       createdAt: Date(timeIntervalSince1970: 2_000))
        store.save(first)
        store.save(second)

        XCTAssertEqual(store.load()?.statement, second.statement,
                       "the newest active intention is the standing one")
        XCTAssertEqual(store.all().count, 2,
                       "the retired intention is KEPT — seeing what you wanted three months ago is part of the self-knowledge")
        XCTAssertEqual(store.all().first?.retiredAt, second.createdAt,
                       "the previous intention was retired at the moment the new one was authored")
    }

    func testAStoreWhoseIntentionsAreAllRetiredHasNoStandingOne() {
        let defaults = Self.freshDefaults()
        let store = IntentionStore(defaults: defaults)
        var retired = Intention.fixture()
        retired.retiredAt = Date(timeIntervalSince1970: 5_000)
        store.save(retired)
        XCTAssertNil(store.load(), "a retired intention is history, not the standing commitment")
        XCTAssertEqual(store.all().count, 1)
    }

    func testAnInvalidIntentionIsRefusedAndNothingIsWritten() {
        let defaults = Self.freshDefaults()
        let store = IntentionStore(defaults: defaults)
        let unmeasurable = Intention.fixture(days: [])

        XCTAssertEqual(store.save(unmeasurable), .refused(.noDays),
                       "the store is the chokepoint — a commitment with no days can never be matched by any window")
        XCTAssertTrue(store.all().isEmpty,
                      "a refused intention leaves nothing behind")
    }

    func testACorruptBlobLeavesNoStandingIntention() {
        let defaults = Self.freshDefaults()
        defaults.set(Data("not json".utf8), forKey: AppGroup.Keys.clarityIntention)
        XCTAssertNil(IntentionStore(defaults: defaults).load(),
                     "a corrupt intention is no intention — never a blank one presented as theirs")
    }

    func testClearRemovesEveryIntention() {
        let defaults = Self.freshDefaults()
        let store = IntentionStore(defaults: defaults)
        store.save(.fixture())
        store.clear()
        XCTAssertTrue(store.all().isEmpty,
                      "clear() is the deletion path — a survivor here is member data left standing")
    }

    func testAnUnreadableHistoryIsNeverOverwritten() {
        let defaults = Self.freshDefaults()
        defaults.set(Data("not json".utf8), forKey: AppGroup.Keys.clarityIntention)
        let store = IntentionStore(defaults: defaults)

        XCTAssertEqual(store.save(.fixture()), .historyUnreadable,
                       "writing over a history we could not read would destroy it — SessionStore.swift:121")
        XCTAssertEqual(defaults.data(forKey: AppGroup.Keys.clarityIntention),
                       Data("not json".utf8),
                       "the unreadable blob is left exactly as found")
    }

    func testAValidSaveReportsSaved() {
        let store = IntentionStore(defaults: Self.freshDefaults())
        XCTAssertEqual(store.save(.fixture()), .saved)
    }

    func testARefusedSaveNamesTheBlocker() {
        let store = IntentionStore(defaults: Self.freshDefaults())
        XCTAssertEqual(store.save(.fixture(days: [])), .refused(.noDays))
    }

    private static func freshDefaults() -> UserDefaults {
        let name = "tithe.tests.intention.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    // MARK: Deletion — task #42

    /// `IntentionStore` and `ScheduledOccurrenceStore` have no defaults-injection
    /// seam invoked here on purpose: `OnboardingState` has none of its own
    /// (every property's `didSet` reaches `AppGroup.defaults` directly), and
    /// every other test in this codebase that exercises `OnboardingState`
    /// (`AuditResultStoreTests.testDeletingTheAccountPurgesTheSavedAudit`,
    /// `OnboardingStoreTests`, `CharityPickerRoutingTests`) already targets the
    /// real App Group suite for the same reason. Threading an injected suite
    /// through every `OnboardingState` property would be out of scope for a
    /// task whose job is purging three keys.
    func testDeletingTheAccountPurgesTheIntentionAndTheRecord() {
        IntentionStore().save(.fixture())
        ScheduledOccurrenceStore().record([
            ScheduledOccurrence(scheduleID: UUID(), date: Date(timeIntervalSince1970: 0),
                                plannedStart: Date(timeIntervalSince1970: 32_400),
                                plannedEnd: Date(timeIntervalSince1970: 39_600),
                                outcome: .kept, evaluatedAt: Date(timeIntervalSince1970: 50_000))
        ])

        // reset() is what SettingsView:436 calls after deleteAccount().
        // clear() has no production callers, so pinning it alone pins nothing.
        OnboardingState().reset()

        XCTAssertNil(IntentionStore().load(),
                     "task #42: Delete Account must leave no intention standing")
        XCTAssertTrue(ScheduledOccurrenceStore().all().isEmpty,
                      "task #42: Delete Account must leave no record of a member's windows standing")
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
