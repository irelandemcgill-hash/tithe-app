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

    /// What happened to a save attempt. Three outcomes, because `nil` cannot
    /// honestly express "I refused for a reason that is not the member's fault".
    enum SaveOutcome: Equatable {
        case saved
        /// The intention itself cannot be measured — see `Intention.Blocker`.
        case refused(Intention.Blocker)
        /// The stored history could not be decoded, so writing would destroy it.
        /// Following `SessionStore.swift:121`: a decode failure must never become
        /// silent data loss.
        case historyUnreadable
    }

    /// Refuses a blocked intention and reports why. THE STORE IS THE
    /// CHOKEPOINT, the way `startSession` is for Terms: `Intention` is the
    /// persisted record, so an unguarded save writes a commitment no window can
    /// ever match, with no error anywhere.
    ///
    /// No `@discardableResult`: every caller must look. A struct holds no
    /// mutable state, so an unreadable blob is detected fresh on every call —
    /// there is nowhere to cache a `loadFailed` flag, and no need to.
    func save(_ intention: Intention) -> SaveOutcome {
        if let blocker = intention.blocker { return .refused(blocker) }

        let existing: [Intention]
        if let data = defaults.data(forKey: AppGroup.Keys.clarityIntention) {
            guard let decoded = try? JSONDecoder().decode([Intention].self, from: data) else {
                TitheLog.general.error("IntentionStore.save refused — persisted intention history (\(data.count) bytes) failed to decode; writing would overwrite it with a single intention (SessionStore.swift:121 precedent)")
                return .historyUnreadable
            }
            existing = decoded
        } else {
            existing = []
        }

        var kept = existing.map { existingIntention -> Intention in
            guard intention.isActive, existingIntention.isActive else { return existingIntention }
            var retired = existingIntention
            retired.retiredAt = intention.createdAt
            return retired
        }
        kept.append(intention)
        // Encoding this struct graph (String, Date, Set<Int>, a String-raw-value
        // enum, an optional Date) cannot fail — there is no NaN, no cycle, no
        // non-encodable type anywhere in it. Unlike decoding, which reads bytes
        // that may have been corrupted by anything, this is an invariant. The
        // one way to break it: add a Double/Float field that can hold NaN or
        // infinity — JSONEncoder's default nonConformingFloatEncodingStrategy
        // is .throw. If you add a floating-point field here, revisit this try!.
        let data = try! JSONEncoder().encode(kept)
        defaults.set(data, forKey: AppGroup.Keys.clarityIntention)
        return .saved
    }

    /// Every intention the member has ever authored, oldest first. An
    /// unreadable blob reads as empty rather than crashing. (`save` performs
    /// its own, stricter decode check — reading "empty" here must never
    /// license writing empty back over a blob that only failed to decode.)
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
