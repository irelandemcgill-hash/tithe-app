import XCTest
@testable import Tithe

final class PresetStoreTests: XCTestCase {

    var store: PresetStore!

    override func setUp() {
        super.setUp()
        store = PresetStore()
        store.clear()
    }

    override func tearDown() {
        store.clear()
        store = nil
        super.tearDown()
    }

    // MARK: - Helpers

    private func makePreset(
        name: String = "Deep Work",
        durationMinutes: Int = 60,
        selectedAppNames: [String] = ["Instagram"],
        lastUsedAt: Date? = nil
    ) -> SessionPreset {
        SessionPreset(
            id: UUID(),
            name: name,
            durationMinutes: durationMinutes,
            selectedAppNames: selectedAppNames,
            lastUsedAt: lastUsedAt
        )
    }

    // MARK: - Tests

    func testRoundTrip() throws {
        let preset = makePreset(name: "Deep Work", durationMinutes: 90, selectedAppNames: ["Instagram", "TikTok"])
        store.save([preset])

        let loaded = store.load()
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded[0].id, preset.id)
        XCTAssertEqual(loaded[0].name, preset.name)
        XCTAssertEqual(loaded[0].durationMinutes, preset.durationMinutes)
        XCTAssertEqual(loaded[0].selectedAppNames, preset.selectedAppNames)
    }

    func testRecentPresetOrdering() {
        let now = Date()
        let oldest = makePreset(name: "Oldest", lastUsedAt: now.addingTimeInterval(-7200))
        let newest = makePreset(name: "Newest", lastUsedAt: now)
        let middle = makePreset(name: "Middle", lastUsedAt: now.addingTimeInterval(-3600))

        store.save([oldest, newest, middle])

        let loaded = store.load()
            .sorted { ($0.lastUsedAt ?? .distantPast) > ($1.lastUsedAt ?? .distantPast) }

        XCTAssertEqual(loaded[0].name, "Newest")
        XCTAssertEqual(loaded[1].name, "Middle")
        XCTAssertEqual(loaded[2].name, "Oldest")
    }

    func testClear() {
        store.save([makePreset()])
        store.clear()
        XCTAssertEqual(store.load().count, 0)
    }
}
