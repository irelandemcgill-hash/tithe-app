import ManagedSettings

// MARK: - ShieldStore

/// The one seam between this lane's code and `ManagedSettingsStore`.
///
/// It exists because Family Controls does not ENFORCE on a simulator: nothing above this
/// protocol can be proven by running the real store, so everything above it is exercised
/// against a double and the implementation below is kept small enough to read.
protocol ShieldStore {
    /// Whether the tithe session store is currently shielding anything.
    var shieldsUp: Bool { get }
    /// Tears the store down completely — the same call `SessionService` makes when a session ends.
    func clearAll()
}

// MARK: - ManagedShieldStore

/// The real store. VERIFIED-IN-CODE ONLY: a simulator run exercises neither branch, because
/// `ManagedSettingsStore` accepts writes there and enforces nothing.
struct ManagedShieldStore: ShieldStore {
    private var store: ManagedSettingsStore { ManagedSettingsStore(named: .titheSession) }

    var shieldsUp: Bool {
        let shield = store.shield
        if let apps = shield.applications, !apps.isEmpty { return true }
        // `ShieldSettings.ActivityCategoryPolicy` is `.none` / `.specific(_, except:)` /
        // `.all(except:)`. `default:` covers BOTH its own `.none` and a nil policy — spelling
        // `case .none` here would collide with `Optional.none` and read as "no policy set".
        switch shield.applicationCategories {
        case .all:
            return true
        case .specific(let categories, _):
            return !categories.isEmpty
        default:
            return false
        }
    }

    func clearAll() { store.clearAllSettings() }
}
