import Foundation

// MARK: - IntentionStore

/// The one door between `Intention` and disk. App Group defaults, JSON, no
/// observation, injectable defaults so tests never touch the real suite —
/// the `AuditResultStore` shape.
///
/// Holds the member's whole history, most recent last, with at most one
/// un-retired. A single slot would overwrite a retired intention the moment a
/// new one was authored, destroying exactly the history `Intention.retiredAt`
/// promises to keep.
struct IntentionStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = AppGroup.defaults) {
        self.defaults = defaults
    }

    /// Refuses a blocked intention and reports why. THE STORE IS THE
    /// CHOKEPOINT, the way `startSession` is for Terms: `Intention` is the
    /// persisted record, so an unguarded save writes a commitment no window can
    /// ever match, with no error anywhere.
    @discardableResult
    func save(_ intention: Intention) -> Intention.Blocker? {
        if let blocker = intention.blocker { return blocker }
        var kept = all().map { existing -> Intention in
            guard intention.isActive, existing.isActive else { return existing }
            var retired = existing
            retired.retiredAt = intention.createdAt
            return retired
        }
        kept.append(intention)
        guard let data = try? JSONEncoder().encode(kept) else { return nil }
        defaults.set(data, forKey: AppGroup.Keys.clarityIntention)
        return nil
    }

    /// Every intention the member has ever authored, oldest first. An
    /// unreadable blob reads as empty rather than crashing.
    func all() -> [Intention] {
        guard let data = defaults.data(forKey: AppGroup.Keys.clarityIntention) else { return [] }
        return (try? JSONDecoder().decode([Intention].self, from: data)) ?? []
    }

    /// The standing intention: nil when none was saved, when the blob cannot be
    /// decoded, and when every stored intention is retired. §2.3 — absence over
    /// false completeness.
    func load() -> Intention? {
        all().last(where: { $0.isActive })
    }

    func clear() {
        defaults.removeObject(forKey: AppGroup.Keys.clarityIntention)
    }
}
