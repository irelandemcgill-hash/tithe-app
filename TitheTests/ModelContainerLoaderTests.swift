import XCTest
import SwiftData
@testable import Tithe

/// Tests for the launch-time store recovery ladder.
///
/// Deliberately absent: any test that calls `ModelContainerLoader.load()`, or
/// that writes to / deletes the real store. `load()` touches the live App Group
/// store, and a test that corrupted it would destroy a developer's local
/// history to prove a point. Everything below either works on a throwaway
/// temporary directory or on an in-memory container.
final class ModelContainerLoaderTests: XCTestCase {

    private var tempDirectory: URL!
    private var defaults: UserDefaults!
    private let suiteName = "test.store.recovery"

    override func setUpWithError() throws {
        try super.setUpWithError()
        tempDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("ModelContainerLoaderTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(
            at: tempDirectory,
            withIntermediateDirectories: true
        )
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDownWithError() throws {
        if FileManager.default.fileExists(atPath: tempDirectory.path) {
            try FileManager.default.removeItem(at: tempDirectory)
        }
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        tempDirectory = nil
        try super.tearDownWithError()
    }

    // MARK: - Helpers

    @discardableResult
    private func writeFile(named name: String, contents: String) throws -> URL {
        let url = tempDirectory.appendingPathComponent(name)
        try contents.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    private func exists(_ name: String) -> Bool {
        FileManager.default.fileExists(atPath: tempDirectory.appendingPathComponent(name).path)
    }

    private var directoryContents: [String] {
        (try? FileManager.default.contentsOfDirectory(atPath: tempDirectory.path)) ?? []
    }

    // MARK: - Ephemeral container

    /// The last rung has to be genuinely usable, not merely constructible —
    /// otherwise `.ephemeral` would crash the moment a view touched the context.
    func test_ephemeralContainer_isUsableForInsertAndFetch() throws {
        let container = try ModelContainerLoader.makeEphemeralContainer()
        let context = ModelContext(container)

        context.insert(SchemaV3.WorthyHabit(name: "Take a walk", categoryRawValue: "health_movement"))
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<SchemaV3.WorthyHabit>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.name, "Take a walk")
    }

    /// The whole reason `.ephemeral` blocks the member: writes evaporate.
    func test_ephemeralContainer_doesNotPersistBeyondItsOwnLifetime() throws {
        let first = try ModelContainerLoader.makeEphemeralContainer()
        let firstContext = ModelContext(first)
        firstContext.insert(SchemaV3.WorthyHabit(name: "Read", categoryRawValue: "mind"))
        try firstContext.save()

        let second = try ModelContainerLoader.makeEphemeralContainer()
        let secondContext = ModelContext(second)
        let fetched = try secondContext.fetch(FetchDescriptor<SchemaV3.WorthyHabit>())

        XCTAssertTrue(
            fetched.isEmpty,
            "An in-memory container must not see another container's writes — if it did, .ephemeral would be silently persisting"
        )
    }

    // MARK: - Outcome

    func test_outcomes_areDistinct() {
        XCTAssertNotEqual(StoreLoadOutcome.normal, .recoveredFresh)
        XCTAssertNotEqual(StoreLoadOutcome.normal, .ephemeral)
        XCTAssertNotEqual(StoreLoadOutcome.recoveredFresh, .ephemeral)
        XCTAssertEqual(StoreLoadOutcome.normal, .normal)
    }

    /// `String(describing:)` is what gets shipped as the Crashlytics breadcrumb,
    /// so a field report is only readable if these stay distinct and named.
    func test_outcomeDescriptions_areDistinctAndReadable() {
        let descriptions = [
            String(describing: StoreLoadOutcome.normal),
            String(describing: StoreLoadOutcome.recoveredFresh),
            String(describing: StoreLoadOutcome.ephemeral)
        ]
        XCTAssertEqual(Set(descriptions).count, 3)
        XCTAssertEqual(descriptions[1], "recoveredFresh")
        XCTAssertEqual(descriptions[2], "ephemeral")
    }

    // MARK: - Quarantine naming

    func test_quarantineDestination_isASiblingWithAStampedSuffix() {
        let store = URL(fileURLWithPath: "/tmp/Application Support/default.store")
        let destination = ModelContainerLoader.quarantineDestination(for: store, timestamp: Date())

        XCTAssertEqual(
            destination.deletingLastPathComponent().path,
            store.deletingLastPathComponent().path,
            "Quarantined files must stay beside the store, not in a directory we might fail to create"
        )
        XCTAssertTrue(destination.lastPathComponent.hasPrefix("default.store.quarantined-"))
    }

    func test_quarantineDestination_preservesSidecarIdentity() {
        let timestamp = Date()
        let wal = URL(fileURLWithPath: "/tmp/default.store-wal")
        let destination = ModelContainerLoader.quarantineDestination(for: wal, timestamp: timestamp)

        XCTAssertTrue(
            destination.lastPathComponent.hasPrefix("default.store-wal.quarantined-"),
            "A quarantined sidecar must remain identifiable as the -wal of its store"
        )
    }

    /// A member on a non-Gregorian calendar or a locale with non-ASCII digits
    /// must still get a sortable, readable filename.
    func test_stamp_isFixedWidthASCII() {
        let stamp = ModelContainerLoader.stamp(Date(timeIntervalSince1970: 1_785_000_000))

        XCTAssertEqual(stamp.count, 15, "Expected yyyyMMdd-HHmmss")
        XCTAssertNotNil(
            stamp.range(of: "^[0-9]{8}-[0-9]{6}$", options: .regularExpression),
            "Stamp must be ASCII digits with a single separator, got \(stamp)"
        )
    }

    // MARK: - Quarantine mechanics (temporary directory only)

    func test_quarantine_movesStoreAndBothSidecars_andDeletesNothing() throws {
        try writeFile(named: "default.store", contents: "store")
        try writeFile(named: "default.store-shm", contents: "shm")
        try writeFile(named: "default.store-wal", contents: "wal")

        let moved = ModelContainerLoader.quarantineStoreFiles(
            storeURL: tempDirectory.appendingPathComponent("default.store"),
            timestamp: Date()
        )

        XCTAssertEqual(moved, 3)
        XCTAssertFalse(exists("default.store"), "The live path must be clear so a fresh store can be created")
        XCTAssertFalse(exists("default.store-shm"))
        XCTAssertFalse(exists("default.store-wal"))

        let quarantined = directoryContents.filter { $0.contains(".quarantined-") }
        XCTAssertEqual(quarantined.count, 3, "Nothing may be deleted — every file must still be on disk")

        // Contents survive the move; this is a rename, not a rewrite.
        let storeCopy = try XCTUnwrap(quarantined.first { $0.hasPrefix("default.store.quarantined-") })
        let recovered = try String(contentsOf: tempDirectory.appendingPathComponent(storeCopy), encoding: .utf8)
        XCTAssertEqual(recovered, "store")
    }

    func test_quarantine_skipsSidecarsThatDoNotExist() throws {
        try writeFile(named: "default.store", contents: "store")

        let moved = ModelContainerLoader.quarantineStoreFiles(
            storeURL: tempDirectory.appendingPathComponent("default.store"),
            timestamp: Date()
        )

        XCTAssertEqual(moved, 1)
        XCTAssertEqual(directoryContents.count, 1)
    }

    func test_quarantine_returnsZeroWhenThereIsNothingToMove() {
        let moved = ModelContainerLoader.quarantineStoreFiles(
            storeURL: tempDirectory.appendingPathComponent("default.store"),
            timestamp: Date()
        )

        XCTAssertEqual(moved, 0)
        XCTAssertTrue(directoryContents.isEmpty)
    }

    /// One failed move must not abort the others, and must never escalate into
    /// a delete. Forced by pre-occupying the store's destination path.
    func test_quarantine_isolatesAFailedMove() throws {
        let timestamp = Date()
        let storeURL = tempDirectory.appendingPathComponent("default.store")

        try writeFile(named: "default.store", contents: "store")
        try writeFile(named: "default.store-shm", contents: "shm")
        try writeFile(named: "default.store-wal", contents: "wal")

        // Occupy exactly where the store file wants to go, so its move throws.
        let blocked = ModelContainerLoader.quarantineDestination(for: storeURL, timestamp: timestamp)
        try "occupied".write(to: blocked, atomically: true, encoding: .utf8)

        let moved = ModelContainerLoader.quarantineStoreFiles(storeURL: storeURL, timestamp: timestamp)

        XCTAssertEqual(moved, 2, "Both sidecars must still move after the store's move fails")
        XCTAssertTrue(exists("default.store"), "A failed move must leave the original in place, never remove it")
        XCTAssertFalse(exists("default.store-shm"))
        XCTAssertFalse(exists("default.store-wal"))

        let blockedContents = try String(contentsOf: blocked, encoding: .utf8)
        XCTAssertEqual(blockedContents, "occupied", "An existing quarantine must never be overwritten")
    }

    // MARK: - Store URL derivation

    /// Read-only: derives the path without opening or modifying anything.
    func test_defaultStoreURL_resolvesToAFileURL() throws {
        let url = try XCTUnwrap(
            ModelContainerLoader.defaultStoreURL(),
            "Without a derivable URL there is nothing to quarantine and recovery degrades to .ephemeral"
        )
        XCTAssertTrue(url.isFileURL)
        XCTAssertEqual(url.pathExtension, "store")
    }

    // MARK: - One-time notice flag

    func test_recoveredNotice_isOffByDefault() {
        XCTAssertFalse(ModelContainerLoader.hasPendingRecoveredNotice(defaults: defaults))
    }

    func test_recoveredNotice_survivesUntilExplicitlyCleared() {
        ModelContainerLoader.markRecoveredNoticePending(defaults: defaults)
        XCTAssertTrue(ModelContainerLoader.hasPendingRecoveredNotice(defaults: defaults))

        // The launch after a recovery reports .normal, so the flag — not the
        // outcome — is what must still be standing.
        XCTAssertTrue(ModelContainerLoader.hasPendingRecoveredNotice(defaults: defaults))

        ModelContainerLoader.clearRecoveredNotice(defaults: defaults)
        XCTAssertFalse(ModelContainerLoader.hasPendingRecoveredNotice(defaults: defaults))
    }

    func test_recoveredNotice_clearLeavesNoResidue() {
        ModelContainerLoader.markRecoveredNoticePending(defaults: defaults)
        ModelContainerLoader.clearRecoveredNotice(defaults: defaults)

        XCTAssertNil(
            defaults.object(forKey: StoreRecoveryKeys.pendingRecoveredNotice),
            "Clearing should remove the key, not write false"
        )
    }
}
