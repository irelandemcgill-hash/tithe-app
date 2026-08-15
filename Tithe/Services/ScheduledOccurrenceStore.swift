import Foundation

// MARK: - OccurrenceMerge

enum OccurrenceMerge {

    /// Existing records always win. An occurrence is identified by its schedule
    /// AND its date, so two windows on one day are two records.
    ///
    /// THIS IS THE LOAD-BEARING INVARIANT OF THE SLICE. This codebase has
    /// already shipped a bug where the foreground reconcile destroyed live
    /// state (P0-3, `reconcile()` wiping the fitness earn-back phase on every
    /// foreground). A record of what a member did must never acquire the
    /// ability to rewrite their history.
    static func merged(existing: [ScheduledOccurrence],
                       incoming: [ScheduledOccurrence]) -> [ScheduledOccurrence] {
        var result = existing
        for candidate in incoming {
            let alreadyRecorded = result.contains {
                $0.scheduleID == candidate.scheduleID && $0.date == candidate.date
            }
            if !alreadyRecorded { result.append(candidate) }
        }
        return result
    }
}

// MARK: - ScheduledOccurrenceStore

/// The one door between the occurrence record and disk.
///
/// Reads an unreadable blob as EMPTY (unlike `IntentionStore.load()`, because
/// no history is a valid state here) but then REFUSES TO WRITE, so a decode
/// failure can never become silent data loss — the guard
/// `SessionStore.swift:121` already carries for the same reason.
struct ScheduledOccurrenceStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = AppGroup.defaults) {
        self.defaults = defaults
    }

    func all() -> [ScheduledOccurrence] {
        guard let data = defaults.data(forKey: AppGroup.Keys.clarityOccurrences) else { return [] }
        return (try? JSONDecoder().decode([ScheduledOccurrence].self, from: data)) ?? []
    }

    func record(_ incoming: [ScheduledOccurrence]) {
        let existing: [ScheduledOccurrence]
        if let data = defaults.data(forKey: AppGroup.Keys.clarityOccurrences) {
            guard let decoded = try? JSONDecoder().decode([ScheduledOccurrence].self, from: data) else {
                TitheLog.general.error("ScheduledOccurrenceStore.record refused — persisted occurrence record (\(data.count) bytes) failed to decode; writing would destroy it")
                return
            }
            existing = decoded
        } else {
            existing = []
        }
        let merged = OccurrenceMerge.merged(existing: existing, incoming: incoming)
        // Same invariant as IntentionStore.save: this struct graph (UUID, Date,
        // an enum with a String raw value) cannot fail to encode. The one way to
        // break it: add a Double/Float field that can hold NaN or infinity —
        // JSONEncoder's default nonConformingFloatEncodingStrategy is .throw.
        // If you add a floating-point field here, revisit this try!.
        defaults.set(try! JSONEncoder().encode(merged), forKey: AppGroup.Keys.clarityOccurrences)
    }

    func clear() {
        defaults.removeObject(forKey: AppGroup.Keys.clarityOccurrences)
    }
}
