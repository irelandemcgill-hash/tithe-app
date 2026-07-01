import XCTest
@testable import Tithe

final class GoalStoreTests: XCTestCase {

    var store: GoalStore!

    override func setUp() {
        super.setUp()
        store = GoalStore(defaults: UserDefaults(suiteName: "test.goal.store")!)
        store.clear()
    }

    override func tearDown() {
        store.clear()
        store = nil
        super.tearDown()
    }

    func testAddAppendsGoal() {
        let goal = Goal(name: "Learn Spanish")
        store.add(goal)

        let loaded = store.loadAll()
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded[0].name, "Learn Spanish")
    }

    func testAddDoesNotOverwritePreviousGoals() {
        store.add(Goal(name: "Learn Spanish"))
        store.add(Goal(name: "Read more"))

        XCTAssertEqual(store.loadAll().count, 2)
    }

    func testRemoveDeletesOnlyMatchingGoal() {
        let keep = Goal(name: "Learn Spanish")
        let remove = Goal(name: "Read more")
        store.save([keep, remove])

        store.remove(id: remove.id)

        let loaded = store.loadAll()
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded[0].id, keep.id)
    }

    func testRemoveNonexistentIdIsNoOp() {
        store.add(Goal(name: "Learn Spanish"))
        store.remove(id: UUID())
        XCTAssertEqual(store.loadAll().count, 1)
    }

    func testClearEmptiesStore() {
        store.add(Goal(name: "Learn Spanish"))
        store.clear()
        XCTAssertEqual(store.loadAll().count, 0)
    }
}
