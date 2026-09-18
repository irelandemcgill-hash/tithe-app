import Foundation
import SwiftData
import os
import FirebaseCrashlytics

// MARK: - ModelContainerLoader
//
// WHY THIS EXISTS
//
// Opening the SwiftData store used to be a `do / catch` around one call whose
// catch branch was `fatalError`. That is correct only if the store can never
// fail to open, and it can: a TestFlight tester who installs an older build
// lands a newer store on an older schema ("Cannot use staged migration with an
// unknown model version"), a disk can corrupt, and a migration can be
// interrupted by a kill or a low-storage condition. In every one of those
// cases the member got an instant, silent launch crash whose only remedy was
// delete-and-reinstall, which destroys all local history.
//
// This loader keeps the exact same first attempt and adds a ladder underneath
// it, so a store failure degrades instead of terminating.
//
// THE ONE RULE THAT GOVERNS THIS FILE
//
// The first attempt is frozen. It is the same
// `ModelContainer(for: schema, migrationPlan: TitheMigrationPlan.self)` call
// that shipped, with NO `ModelConfiguration` supplied. SwiftData resolves the
// store location itself from the app's entitlements (for Tithe that resolves
// into the App Group container, not the app sandbox). Passing a configuration
// we believe is equivalent would risk relocating every existing member's store
// by a path they never had data at, which reads to them as total data loss.
// A configuration is constructed in this file exactly once, and only to READ
// `.url` for quarantine; it is never handed to a container.
//
// AND THE SECOND RULE
//
// Nothing here deletes. The unreadable store is renamed aside so it stays on
// disk, recoverable by hand and diagnosable in support. Every file operation
// is guarded independently: a quarantine that half-fails must never cascade
// into a worse state than the one it was trying to repair.

// MARK: - Outcome

/// How the local SwiftData store was opened at launch.
///
/// This is a UI-relevant fact, not just a logging detail. `.ephemeral` means
/// nothing written this launch survives, and Tithe is a money app: a session
/// run against a store that cannot record it is a real consequence with an
/// unreliable local record. `TitheApp` gates its `body` on this before every
/// other gate.
enum StoreLoadOutcome: Equatable {

    /// The store opened on the first attempt. The overwhelmingly common case,
    /// and the only one that reaches the member without a notice.
    case normal

    /// The existing store could not be opened. It was moved aside (never
    /// deleted) and a fresh, empty store was created in its place. The app is
    /// fully functional; local SwiftData history starts over.
    case recoveredFresh

    /// Neither the existing store nor a fresh one could be opened. The
    /// container is in-memory only and NOTHING persists through it.
    case ephemeral
}

// MARK: - Defaults keys

/// `UserDefaults.standard` keys owned by the store-recovery path.
enum StoreRecoveryKeys {

    /// Set when a launch recovered by quarantining an unreadable store;
    /// cleared when the member dismisses the notice.
    ///
    /// The flag, not the launch's outcome, is what drives the notice. The
    /// launch AFTER a recovery reports `.normal` because the fresh store opens
    /// cleanly, so a member who force-quits before dismissing would otherwise
    /// never be told their history changed under them.
    ///
    /// Standard defaults rather than the App Group: this is a one-time UI gate
    /// and no extension reads it.
    static let pendingRecoveredNotice = "tithe.store.pendingRecoveredNotice"
}

// MARK: - Loader

enum ModelContainerLoader {

    /// Crashlytics breadcrumb keys. A field occurrence should say which failure
    /// happened and what was attempted about it, not just "container init threw".
    private enum CrashKey {
        static let error = "store_load_error"
        static let attempting = "store_load_attempting"
        static let schemaVersion = "store_schema_version"
        static let quarantinedFiles = "store_quarantined_files"
    }

    /// SQLite write-ahead-log sidecars. These must travel with the store:
    /// leaving a `-wal` or `-shm` beside a freshly created store is how a
    /// recoverable failure becomes a corrupt one.
    static let sidecarSuffixes = ["-shm", "-wal"]

    // MARK: - Entry point

    /// Opens the app's model container, degrading rather than crashing.
    ///
    /// The ladder, in order:
    /// 1. the original call, unchanged  → `.normal`
    /// 2. record the failure (Crashlytics + os_log)
    /// 3. quarantine the unreadable store and its WAL sidecars, best effort
    /// 4. the original call again       → `.recoveredFresh`
    /// 5. an in-memory container        → `.ephemeral`
    /// 6. `fatalError`, legitimately: an in-memory store that cannot be created
    ///    means the process has nothing left to try.
    static func load() -> (ModelContainer, StoreLoadOutcome) {
        let schema = Schema(versionedSchema: SchemaV4.self)

        // 1 — The frozen happy path. Do not add a ModelConfiguration here.
        do {
            let container = try ModelContainer(
                for: schema,
                migrationPlan: TitheMigrationPlan.self
            )
            #if DEBUG
            // FD-119 Task 4. `-titheSeedScheduleBlockNow <minutesLeft>` puts one in-progress
            // weekly block in the store so the shipping adoption chain can be photographed
            // running on it. HERE and not in `TitheApp` because the seed has to be on file
            // BEFORE `.onAppear`'s `fetch(FetchDescriptor<SchemaV4.FocusSchedule>())`, which is
            // what `reRegisterAll` and `ingest` are handed — and this is the first moment in the
            // process at which a context exists at all. It returns immediately without the
            // argument, writes nothing else, and compiles out of Release with the seed itself.
            //
            // Its own `ModelContext`, not `container.mainContext`: this function is nonisolated
            // (it is called from `TitheApp.init()`), `mainContext` is `@MainActor`, and the seed
            // has no business forcing an isolation assumption on the store loader. A second
            // context on the SAME container saves to the same store, which is what `.onAppear`'s
            // fetch reads a moment later.
            ScheduleSeed.apply(to: ModelContext(container), arguments: ProcessInfo.processInfo.arguments)
            #endif
            return (container, .normal)
        } catch {
            // 2
            record(error, attempting: .recoveredFresh)
        }

        // 3 — Best effort. A nil URL or a failed move simply means the retry
        // below will fail the same way the first attempt did, and we fall
        // through to the in-memory rung. Nothing here can make things worse.
        let quarantined = quarantineStore(schema: schema)
        Crashlytics.crashlytics().setCustomValue(quarantined, forKey: CrashKey.quarantinedFiles)

        // 4 — Identical call. With the old files renamed aside, SwiftData
        // creates a clean store at the same location it always used.
        do {
            let container = try ModelContainer(
                for: schema,
                migrationPlan: TitheMigrationPlan.self
            )
            markRecoveredNoticePending()
            TitheLog.storage.error(
                "SwiftData store recovered: \(quarantined, privacy: .public) file(s) quarantined, fresh store created. Local history reset."
            )
            return (container, .recoveredFresh)
        } catch {
            record(error, attempting: .ephemeral)
        }

        // 5 — Last usable rung. The app runs, but `TitheApp` blocks the member
        // out of every surface because nothing written here would survive.
        do {
            let container = try makeEphemeralContainer(schema: schema)
            TitheLog.storage.error(
                "SwiftData store unavailable: running in-memory only. Nothing will persist this launch."
            )
            return (container, .ephemeral)
        } catch {
            // 6 — Genuinely unrecoverable: even a store with no disk behind it
            // refused to open. There is no degraded mode left to offer.
            record(error, attempting: .ephemeral)
            fatalError(
                "SwiftData: no container could be created, including in-memory — \(error)"
            )
        }
    }

    // MARK: - Ephemeral container

    /// The in-memory last resort.
    ///
    /// No migration plan: an in-memory store is created empty at the current
    /// version, so there is nothing to migrate. Exposed rather than private so
    /// tests can prove this container is genuinely usable, not merely
    /// constructible, without touching a real store.
    static func makeEphemeralContainer(
        schema: Schema = Schema(versionedSchema: SchemaV4.self)
    ) throws -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: configuration)
    }

    // MARK: - Store location

    /// The on-disk location SwiftData would use for the no-configuration
    /// container above.
    ///
    /// `ModelConfiguration(schema:)` defaults `groupContainer` to `.automatic`,
    /// which performs the same App Group redirect the real container performs.
    /// Hand-building `Application Support/default.store` inside the app sandbox
    /// would point at a directory the store has never lived in and quarantine
    /// nothing.
    ///
    /// This configuration is read-only. It is never passed to a `ModelContainer`,
    /// so it cannot influence where the store is opened.
    ///
    /// Returns `nil` — skipping quarantine entirely — if the result is anything
    /// other than a plain file URL. Renaming an unexpected path is worse than
    /// not recovering.
    static func defaultStoreURL(
        schema: Schema = Schema(versionedSchema: SchemaV4.self)
    ) -> URL? {
        let url = ModelConfiguration(schema: schema).url
        guard url.isFileURL, !url.lastPathComponent.isEmpty else { return nil }
        return url
    }

    // MARK: - Quarantine

    /// Derives the store URL and moves it aside. Returns the number of files moved.
    @discardableResult
    private static func quarantineStore(schema: Schema) -> Int {
        guard let storeURL = defaultStoreURL(schema: schema) else {
            TitheLog.storage.error("Store URL could not be derived; skipping quarantine.")
            return 0
        }
        return quarantineStoreFiles(storeURL: storeURL, timestamp: Date())
    }

    /// Moves a store and its WAL sidecars aside, one guarded move at a time.
    ///
    /// Never deletes. A move that throws is logged and skipped so the remaining
    /// files still get their chance; a store left half-quarantined simply fails
    /// the retry and falls through to the in-memory rung, which is a safe state.
    ///
    /// - Returns: how many files were actually moved (0 is a valid outcome).
    @discardableResult
    static func quarantineStoreFiles(
        storeURL: URL,
        timestamp: Date,
        fileManager: FileManager = .default
    ) -> Int {
        let directory = storeURL.deletingLastPathComponent()
        let targets = [storeURL] + sidecarSuffixes.map { suffix in
            directory.appendingPathComponent(storeURL.lastPathComponent + suffix)
        }

        var moved = 0
        for url in targets {
            guard fileManager.fileExists(atPath: url.path) else { continue }
            let destination = quarantineDestination(for: url, timestamp: timestamp)
            do {
                try fileManager.moveItem(at: url, to: destination)
                moved += 1
                TitheLog.storage.error(
                    "Quarantined \(url.lastPathComponent, privacy: .public) to \(destination.lastPathComponent, privacy: .public)"
                )
            } catch {
                TitheLog.storage.error(
                    "Quarantine move failed for \(url.lastPathComponent, privacy: .public): \(String(describing: error), privacy: .public)"
                )
            }
        }
        return moved
    }

    /// The sibling path a quarantined file is renamed to. Pure; no filesystem access.
    ///
    /// Sibling rather than a subdirectory so recovery never depends on being
    /// able to create a directory, and so support can see the file sitting
    /// beside the live store.
    static func quarantineDestination(for url: URL, timestamp: Date) -> URL {
        url.deletingLastPathComponent()
            .appendingPathComponent("\(url.lastPathComponent).quarantined-\(stamp(timestamp))")
    }

    /// `yyyyMMdd-HHmmss` in local time.
    ///
    /// Pinned to POSIX locale and the Gregorian calendar deliberately: a member
    /// on a Buddhist or Japanese calendar, or a locale with non-ASCII digits,
    /// would otherwise get an unreadable and unsortable filename. Seconds are
    /// included so two failures inside the same minute cannot collide.
    static func stamp(_ date: Date) -> String {
        stampFormatter.string(from: date)
    }

    private static let stampFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = .current
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        return formatter
    }()

    // MARK: - One-time recovery notice

    /// Arms the one-time "some history didn't open" notice.
    static func markRecoveredNoticePending(defaults: UserDefaults = .standard) {
        defaults.set(true, forKey: StoreRecoveryKeys.pendingRecoveredNotice)
    }

    static func hasPendingRecoveredNotice(defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: StoreRecoveryKeys.pendingRecoveredNotice)
    }

    /// Called when the member dismisses the notice. Removes rather than writes
    /// `false` so the key leaves no residue.
    static func clearRecoveredNotice(defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: StoreRecoveryKeys.pendingRecoveredNotice)
    }

    // MARK: - Diagnostics

    /// os_log first: it is the only channel that still reports when Crashlytics
    /// collection is disabled (DEBUG) or the device is offline.
    private static func record(_ error: Error, attempting outcome: StoreLoadOutcome) {
        let description = String(describing: error)
        let attempting = String(describing: outcome)

        TitheLog.storage.error(
            "SwiftData store load failed, attempting \(attempting, privacy: .public): \(description, privacy: .public)"
        )

        let crashlytics = Crashlytics.crashlytics()
        crashlytics.setCustomValue(description, forKey: CrashKey.error)
        crashlytics.setCustomValue(attempting, forKey: CrashKey.attempting)
        crashlytics.setCustomValue(
            String(describing: SchemaV4.versionIdentifier),
            forKey: CrashKey.schemaVersion
        )
        crashlytics.record(error: error)
    }
}
