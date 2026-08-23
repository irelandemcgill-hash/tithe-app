import Foundation

/// Slice 5 (spec §4): the single most urgent money-obligation surface,
/// derived — never stored. Pure: no I/O, no clock of its own. Home renders
/// exactly what this returns; the Ledger shows everything regardless.
enum ObligationSurface: Equatable {
    case none
    case outstanding(ConsequenceRecord, othersCount: Int)
    case lapsed(ConsequenceRecord, othersCount: Int)
    case pending(ConsequenceRecord)
    case settledRecede(ConsequenceRecord, attested: Bool)

    /// §8.10's recede: a settled card shows for a day, then Home returns to rest.
    static let recedeWindow: TimeInterval = 86_400

    static func resolve(records: [ConsequenceRecord], now: Date) -> ObligationSurface {
        // Money obligations at/after launch — the gate's own filter (spec §3).
        // A grandfathered record never gates, so it never earns the rank-2
        // hero either; it lives in the Ledger only.
        let eligible = records.filter {
            ($0.method == .future || $0.method == .cause)
                && $0.triggeredAt >= ObligationPolicy.witnessLaunchDate
        }
        let byAge = eligible.sorted { $0.triggeredAt < $1.triggeredAt }

        let gating = byAge.filter {
            let s = ObligationPolicy.state(of: $0, now: now)
            return s == .outstanding || s == .lapsed
        }
        if let first = gating.first {
            let others = gating.count - 1
            return ObligationPolicy.state(of: first, now: now) == .lapsed
                ? .lapsed(first, othersCount: others)
                : .outstanding(first, othersCount: others)
        }
        if let pending = byAge.first(where: { ObligationPolicy.state(of: $0, now: now) == .pendingWitness }) {
            return .pending(pending)
        }
        if let receded = byAge.last(where: { r in
            guard let settled = r.settledAt else { return false }
            return now.timeIntervalSince(settled) < recedeWindow
        }) {
            return .settledRecede(receded, attested: receded.attestedAt != nil)
        }
        return .none
    }
}
