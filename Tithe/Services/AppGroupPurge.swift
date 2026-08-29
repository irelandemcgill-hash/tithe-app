import Foundation

// MARK: - AppGroupPurge

/// Removes every trace of the member from the App Group.
///
/// FOUNDER RULING (2026-08-13): **nothing survives account deletion.** There is
/// no keep-list, deliberately — "the most legally compliant method and protects
/// user info which is always priority."
///
/// Reads the LIVE suite contents rather than any list of keys. Two reasons an
/// enumeration cannot be correct here:
///
/// 1. It drifts. `OnboardingState.reset()` previously cleared ~15 of 68 keys by
///    hand, and its own comment admitted "anything member-typed that is not
///    listed here survives deletion." That is how session history — named
///    verbatim in the deletion dialog — outlived the promise (task #42).
/// 2. It cannot express dynamic keys. `AppGroup.Keys.schedulePrefix` keys are
///    built at runtime from schedule IDs, so no static list can name them and a
///    member's schedules would survive deletion by construction.
///
/// Scoped to the `tithe.` prefix on purpose: a `UserDefaults` suite inherits
/// values from the global domain (system locale, keyboard settings), and
/// deleting those would reach outside this app's own data.
enum AppGroupPurge {

    /// The prefix every Tithe key carries. `AppGroup.Keys` documents the
    /// `tithe.domain.field` pattern; this is the sweep's only knowledge of what
    /// belongs to Tithe.
    static let prefix = "tithe."

    /// Every `tithe.`-prefixed key visible on this suite's full search list —
    /// its own persisted values PLUS whatever falls through from the shared
    /// registration domain (see `remainingTitheKeys` below). Broad and
    /// over-inclusive on purpose: `everything(in:)` uses this for removal, and
    /// calling `removeObject(forKey:)` on a key that was never actually
    /// persisted to this suite is a harmless no-op.
    private static func visibleTitheKeys(in defaults: UserDefaults) -> [String] {
        defaults.dictionaryRepresentation().keys.filter { $0.hasPrefix(prefix) }
    }

    /// Every `tithe.`-prefixed key with data ACTUALLY persisted on this suite —
    /// i.e. `visibleTitheKeys` minus whatever is only visible because it falls
    /// through to `UserDefaults.standard`'s process-wide registered defaults
    /// (`tithe.audio.enabled`, `tithe.haptics.enabled`, four `tithe.notif.*`
    /// toggles — registered by `TitheApp.init()` / `NotificationService`, never
    /// written to the App Group suite, and not member data).
    ///
    /// This distinction is not cosmetic. Per Foundation's own header,
    /// `UserDefaults.registrationDomain` "is automatically included as the
    /// final entry of all search lists" — process-wide, not suite-scoped. A
    /// brand-new suite that has never had anything written to it still
    /// reports those six keys via `dictionaryRepresentation()`, because the
    /// whole process (including XCTest's host app) runs `TitheApp.init()`
    /// once before any code under test executes. Verifying emptiness against
    /// the raw merged view would therefore report a freshly-purged suite as
    /// "not empty" forever — a false completeness failure with no real
    /// member data behind it. Exposed so tests (and any future completeness
    /// gate) can assert real emptiness.
    static func remainingTitheKeys(in defaults: UserDefaults) -> [String] {
        let registeredOnly = Set(defaults.volatileDomain(forName: UserDefaults.registrationDomain).keys)
        return visibleTitheKeys(in: defaults).filter { !registeredOnly.contains($0) }
    }

    /// Removes every Tithe key from the suite.
    ///
    /// Rekeys the legacy unprefixed telemetry keys under the `tithe.`
    /// prefix FIRST (2026-08-29) — `ConsequenceTelemetry`'s July 2026 keys
    /// and `CommunityFeedTelemetry`'s 2026-08-26 counter both shipped
    /// unprefixed, so the prefix sweep alone cannot see them, and the lazy
    /// migrations at their call sites are not guaranteed to have run by the
    /// time a member deletes their account. Migrating here makes the
    /// founder ruling structural — the sweep below then removes them like
    /// any other Tithe key, no matter which features the member ever
    /// touched.
    static func everything(in defaults: UserDefaults = AppGroup.defaults) {
        ConsequenceTelemetry.migrateLegacyKeysIfNeeded(defaults: defaults)
        CommunityFeedTelemetry.migrateLegacyKeyIfNeeded(defaults: defaults)
        for key in visibleTitheKeys(in: defaults) {
            defaults.removeObject(forKey: key)
        }
    }
}
