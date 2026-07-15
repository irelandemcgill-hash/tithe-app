import SwiftData
import Foundation

// MARK: - SwiftDataMigrationService

/// One-time migration service that creates a UserProfile in SwiftData from existing
/// onboarding data stored in the App Group UserDefaults, and migrates FocusSession
/// history from App Group to SwiftData.
///
/// Designed for TestFlight users who already have onboarding preferences in UserDefaults.
/// The sentinel guard pattern (matching the v1 App Group migration) ensures idempotency.
/// UserDefaults data is never deleted — dual-read means both sources remain valid.
struct SwiftDataMigrationService {

    private static let sentinelKey = "tithe.migration.v2_swiftdata"
    private static let focusSessionSentinelKey = "tithe.migration.v2_focussessions"

    /// Runs one-time migration of onboarding data from App Group UserDefaults to SwiftData UserProfile.
    /// Guarded by sentinel in UserDefaults.standard (not App Group — matches v1 migration pattern).
    /// Safe to call multiple times — sentinel prevents re-execution.
    static func migrateIfNeeded(context: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: sentinelKey) else { return }

        let store = OnboardingStore()

        // Only migrate if onboarding has been completed (user has data worth migrating)
        guard store.loadIsOnboardingComplete() else { return }

        // Check if a UserProfile already exists (idempotency guard)
        let descriptor = FetchDescriptor<SchemaV4.UserProfile>()
        let existingCount = (try? context.fetchCount(descriptor)) ?? 0
        guard existingCount == 0 else {
            // Profile already exists (created by auth flow) — set sentinel and return
            UserDefaults.standard.set(true, forKey: sentinelKey)
            return
        }

        // Create UserProfile from onboarding data.
        // firebaseUID is "pending-auth" until the user signs in (plan 08-03 will update it).
        let profile = SchemaV4.UserProfile(
            firebaseUID: "pending-auth",
            displayName: "",
            email: ""
        )
        profile.titheMethod = store.loadSelectedMethod()?.rawValue
        profile.titheAmount = store.loadTitheAmount() ?? TitheAmountPolicy.floor
        profile.stepsBenchmark = store.loadStepsBenchmark() ?? 5000
        profile.caloriesBenchmark = store.loadCaloriesBenchmark() ?? 200
        profile.isOnboardingComplete = true

        // Read session stats from App Group UserDefaults for aggregate fields
        if let historyData = AppGroup.defaults.data(forKey: AppGroup.Keys.sessionHistory),
           let sessions = try? JSONDecoder().decode([FocusSession].self, from: historyData) {
            profile.totalSessions = sessions.count
            let totalSeconds = sessions.reduce(0) { $0 + $1.durationSeconds }
            profile.totalFocusMinutes = totalSeconds / 60
        }

        context.insert(profile)

        do {
            try context.save()
            // Set sentinel ONLY after successful save
            UserDefaults.standard.set(true, forKey: sentinelKey)
        } catch {
            // Do NOT set sentinel on failure — migration will retry next launch.
            // UserDefaults data remains untouched.
            // Rollback discards the lingering insert: without it, an unrelated
            // later save() on the shared mainContext could commit this profile
            // while the sentinel stays unset — duplicating it on the retry.
            context.rollback()
            TitheLog.migration.error(" Migration failed, will retry — \(error)")
        }
    }

    // MARK: - FocusSession Migration (App Group → SwiftData)

    /// One-time migration of FocusSession history from App Group UserDefaults to SwiftData.
    /// Guarded by sentinel — safe to call on every app launch.
    ///
    /// Existing App Group data is never deleted so the widget and extension can still read it.
    static func migrateFocusSessionsIfNeeded(context: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: focusSessionSentinelKey) else { return }

        let sessionStore = SessionStore()
        let sessions = sessionStore.sessions

        guard !sessions.isEmpty else {
            // Nothing to migrate — set sentinel so we don't check again on every launch
            UserDefaults.standard.set(true, forKey: focusSessionSentinelKey)
            return
        }

        var migratedCount = 0
        for session in sessions {
            let model = SchemaV4.FocusSession(from: session)
            context.insert(model)
            migratedCount += 1
        }

        do {
            try context.save()
            UserDefaults.standard.set(true, forKey: focusSessionSentinelKey)
            TitheLog.migration.info("Migrated \(migratedCount) focus sessions to SwiftData")
        } catch {
            // Do NOT set sentinel — will retry next launch.
            // Rollback discards the lingering inserts: without it, an unrelated
            // later save() could commit them while the sentinel stays unset,
            // and the next-launch retry would then re-insert every session
            // (duplicated history).
            context.rollback()
            TitheLog.migration.error(" FocusSession migration failed, will retry — \(error)")
        }
    }
}
