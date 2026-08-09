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

    // MARK: - Load-Failure Guard

    /// True when a persisted blob exists but cannot be decoded. While true,
    /// writes must refuse to run — append()/update() would otherwise re-encode
    /// the empty loadAll() result over the blob and permanently erase the
    /// money-obligation ledger (and outstandingTotal() would read 0).
    ///
    /// Mirrors SessionStore.loadFailed; recomputed per call because
    /// ConsequenceStore is a stateless value type re-instantiated at every
    /// call site, so a stored flag would not survive between operations.
    /// Cleared only by clear() removing the blob (the user intentionally
    /// discarding it) — writing is safe again once the blob is gone.
    private var loadFailed: Bool { decoded().isUnreadable }

    // MARK: - Write

    /// Appends a new consequence record to the persisted array.
    /// Does not overwrite existing records — strictly additive.
    func append(_ record: ConsequenceRecord) {
        guard !loadFailed else {
            TitheLog.general.error("ConsequenceStore.append refused — persisted ledger failed to decode; record \(record.id) NOT persisted (writing would overwrite the ledger blob)")
            return
        }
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
        decoded().records
    }

    /// The records AND whether the blob was unreadable, from ONE decode.
    ///
    /// `loadAll()` and `isUnreadable` ask the same blob the same question, so a
    /// caller that needs both (LedgerView, which must tell "you owe nothing"
    /// apart from "we cannot read it") used to pay two decodes for one answer.
    /// This restores the single-decode reload documented in the 2026-07
    /// hardening pass.
    func loadAllWithStatus() -> (records: [ConsequenceRecord], isUnreadable: Bool) {
        decoded()
    }

    /// The one decode. No data at all is the normal first-launch case, and is
    /// deliberately distinct from a blob that exists but cannot be decoded.
    private func decoded() -> (records: [ConsequenceRecord], isUnreadable: Bool) {
        guard let data = defaults.data(forKey: Self.key) else { return ([], false) }
        do {
            return (try JSONDecoder().decode([ConsequenceRecord].self, from: data), false)
        } catch {
            TitheLog.general.error("ConsequenceStore.loadAll: decode failed (\(data.count) bytes) — returning empty in-memory only; persisted ledger blob preserved: \(error)")
            return ([], true)
        }
    }

    // MARK: - Update

    /// Locates a record by id and replaces it with the result of `mutate(existing)`.
    /// The store is otherwise append-only — this is the single supported mutation,
    /// reserved for reconciling a transfer's terminal status after the initial
    /// .pending record was written. Records are immutable structs, so callers
    /// produce a new instance via `ConsequenceRecord.updatingTransferStatus(_:outcome:)`.
    /// No-op if the id is not found.
    func update(id: UUID, mutate: (ConsequenceRecord) -> ConsequenceRecord) {
        guard !loadFailed else {
            TitheLog.general.error("ConsequenceStore.update refused — persisted ledger failed to decode; record \(id) NOT updated (writing would overwrite the ledger blob)")
            return
        }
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
    ///
    /// Method-filtered like `settledTotal`: `.wellbeing` records store STEP GOALS in
    /// `amountOrGoal`, so summing them here would render "8,000" as dollars on the
    /// unsettled line. No current writer produces an `.owed` wellbeing record, which
    /// makes this latent rather than live — but the guard costs nothing and the
    /// sibling already has it (audit P1).
    func outstandingTotal() -> Double {
        Self.outstandingTotal(in: loadAll())
    }

    /// Count of the records `outstandingTotal()` sums — NOT of every outstanding
    /// record. Both unsettled surfaces render the two figures inside one sentence
    /// ("$30 unsettled across 2 sessions"), so a count taken from the unfiltered
    /// `outstandingOwed()` would attribute the dollar figure to sessions that never
    /// owed dollars. Owed `.wellbeing` obligations are real obligations; they are
    /// surfaced on their own ledger rows, not on the money line.
    func outstandingDollarCount() -> Int {
        Self.outstandingDollarCount(in: loadAll())
    }

    // MARK: - Shared Predicate (pure, static)
    //
    // The wellbeing exclusion is the guard that keeps a STEP GOAL from being
    // rendered as dollars — the "$10,000 unsettled" defect. It has to be
    // available to callers that already hold the decoded records, or those
    // callers reimplement it (drift) or re-decode to reach it (waste). These
    // statics are the single implementation; the instance methods above are thin
    // wrappers that supply `loadAll()`.

    /// The outstanding records that carry a DOLLAR obligation, oldest first.
    /// Single source for the unsettled total and its count so the two can never
    /// disagree about the population they describe.
    ///
    /// `.wellbeing` records store a fitness GOAL in `amountOrGoal`, so summing
    /// them as money is not a rounding error — it is a different unit printed
    /// with a dollar sign. Removing this filter must fail a test.
    static func outstandingDollarOwed(in records: [ConsequenceRecord]) -> [ConsequenceRecord] {
        records
            .filter(\.isOutstanding)
            .filter { $0.method != .wellbeing }
            .sorted { $0.triggeredAt < $1.triggeredAt }
    }

    /// Sum of `amountOrGoal` across the dollar-bearing outstanding records.
    static func outstandingTotal(in records: [ConsequenceRecord]) -> Double {
        outstandingDollarOwed(in: records).reduce(0) { $0 + $1.amountOrGoal }
    }

    /// Count of exactly the records `outstandingTotal(in:)` sums.
    static func outstandingDollarCount(in records: [ConsequenceRecord]) -> Int {
        outstandingDollarOwed(in: records).count
    }

    /// True when a persisted ledger exists but cannot be decoded.
    ///
    /// `loadAll()` returns `[]` in that case, so every money surface renders an empty
    /// ledger and "$0 unsettled" while real obligations sit on disk — the member is
    /// shown a clean slate they do not have. Callers that display totals should use
    /// this to say "we can't read your ledger right now" instead of "you owe
    /// nothing". Writes are already refused while this is true. (audit P1)
    var isUnreadable: Bool { loadFailed }

    /// Sum of FULFILLED money obligations for one method. `.completed` covers
    /// both fresh consequences that resolved in-flow and `.owed` records later
    /// flipped by `markingSettled`. Drives the dashboard "given"/"redirected"
    /// context values — those previously read `outstandingTotal()`, so a
    /// settled $10 donation rendered "$0 given" (build-25 walk, finding 4).
    /// Method-scoped on purpose: `.wellbeing` records store step goals in
    /// `amountOrGoal`, which must never be summed as dollars (audit 2026-07-31).
    func settledTotal(for method: TitheMethod) -> Double {
        loadAll()
            .filter { $0.method == method && $0.outcome == .completed }
            .reduce(0) { $0 + $1.amountOrGoal }
    }

    // MARK: - Clear

    /// Removes all consequence records from the store.
    /// Also the only reset for the load-failure write guard: once the
    /// (possibly undecodable) blob is intentionally gone, writing is safe again.
    func clear() {
        defaults.removeObject(forKey: Self.key)
    }
}
