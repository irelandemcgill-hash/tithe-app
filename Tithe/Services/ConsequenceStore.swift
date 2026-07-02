import Foundation

// MARK: - ConsequenceStore

/// Append-only persistence layer for ConsequenceRecord objects.
/// Stores records as a JSON-encoded array in UserDefaults (App Group by default).
///
/// Mirrors the SessionStore pattern exactly — init takes an injectable UserDefaults
/// so unit tests can use an isolated suite without touching the real App Group.
struct ConsequenceStore {

    // MARK: - Storage Key

    private static let key = "tithe.consequence.records"

    // MARK: - Private

    private let defaults: UserDefaults

    // MARK: - Initializer

    /// - Parameter defaults: Defaults suite to use. Defaults to `AppGroup.defaults`.
    ///   Pass `UserDefaults(suiteName: "test.consequence.store")` in unit tests.
    init(defaults: UserDefaults = AppGroup.defaults) {
        self.defaults = defaults
    }

    // MARK: - Write

    /// Appends a new consequence record to the persisted array.
    /// Does not overwrite existing records — strictly additive.
    func append(_ record: ConsequenceRecord) {
        var records = loadAll()
        records.append(record)
        guard let data = try? JSONEncoder().encode(records) else {
            // Callers proceed to set "confirmed" UI state after this returns —
            // a silent drop here would diverge UI from the ledger. Loud log so
            // the divergence is at least diagnosable.
            TitheLog.general.error("ConsequenceStore.append: encode failed — record \(record.id) NOT persisted")
            return
        }
        defaults.set(data, forKey: Self.key)
    }

    // MARK: - Read

    /// Returns all persisted consequence records, or an empty array if none exist.
    func loadAll() -> [ConsequenceRecord] {
        guard let data = defaults.data(forKey: Self.key),
              let decoded = try? JSONDecoder().decode([ConsequenceRecord].self, from: data)
        else { return [] }
        return decoded
    }

    // MARK: - Update

    /// Locates a record by id and replaces it with the result of `mutate(existing)`.
    /// The store is otherwise append-only — this is the single supported mutation,
    /// reserved for reconciling a transfer's terminal status after the initial
    /// .pending record was written. Records are immutable structs, so callers
    /// produce a new instance via `ConsequenceRecord.updatingTransferStatus(_:outcome:)`.
    /// No-op if the id is not found.
    func update(id: UUID, mutate: (ConsequenceRecord) -> ConsequenceRecord) {
        var records = loadAll()
        guard let idx = records.firstIndex(where: { $0.id == id }) else { return }
        records[idx] = mutate(records[idx])
        guard let data = try? JSONEncoder().encode(records) else {
            TitheLog.general.error("ConsequenceStore.update: encode failed — record \(id) NOT updated (transfer status may be stale)")
            return
        }
        defaults.set(data, forKey: Self.key)
    }

    // MARK: - Settlement Queries

    /// Records representing unfulfilled obligations: owed and not yet settled.
    /// In practice only savings/charity produce these — fitness never resolves
    /// to a money-owed state. Sorted oldest-first so the ledger and settle flow
    /// surface the longest-standing obligation at the top.
    func outstandingOwed() -> [ConsequenceRecord] {
        loadAll()
            .filter(\.isOutstanding)
            .sorted { $0.triggeredAt < $1.triggeredAt }
    }

    /// Sum of `amountOrGoal` across all outstanding owed records. Drives the
    /// dashboard "unsettled" indicator and the ledger aggregate. Returns 0 when
    /// nothing is outstanding (the indicator hides on zero).
    func outstandingTotal() -> Double {
        outstandingOwed().reduce(0) { $0 + $1.amountOrGoal }
    }

    // MARK: - Clear

    /// Removes all consequence records from the store.
    func clear() {
        defaults.removeObject(forKey: Self.key)
    }
}
