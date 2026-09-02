import Foundation
import SwiftData
import FirebaseAuth
import FirebaseFirestore

/// Value-type snapshot of `SchemaV3.WorthyHabit` — Sendable, Codable, safe to
/// pass across the SessionService/binding-hook boundary without a
/// `ModelContext`.
struct HabitRecord: Identifiable, Equatable, Codable, Sendable {
    let id: UUID
    let name: String
    let categoryRawValue: String
    let curatedID: String?
    let isCustom: Bool
    let isActive: Bool
    let createdAt: Date

    var category: HabitCategory { HabitCategory(rawValue: categoryRawValue) ?? .healthAndMovement }
}

struct HabitCompletionRecord: Identifiable, Equatable, Codable, Sendable {
    let id: UUID
    let habitId: UUID
    let completedAt: Date
}

/// Attestation-only register. NO verification API, NO measurement, NO scoring —
/// pinned by `HabitsServiceTests.test_noVerificationAPISurface` (Global
/// Constraints, worthy-habits plan).
@MainActor
final class HabitsService: ObservableObject {
    private var modelContext: ModelContext?

    /// True when the last `activeHabits()` call's underlying SwiftData fetch
    /// threw — a real, if rare, failure mode (a corrupted or momentarily
    /// unreadable persistent store), same category `ConsequenceStore`/
    /// `SessionStore` already guard their own registers against. Distinct
    /// from an empty register: zero rows because nothing was ever chosen is
    /// `habEmpty`, not this flag — `HabitsView.displayState` checks this
    /// FIRST for exactly that reason (Task 6, worthy-habits plan).
    ///
    /// Recomputed fresh on every call rather than sticky (`SessionStore`'s
    /// `loadFailed` requires an explicit `clear()`) — `activeHabits()` is
    /// itself a pull-based, no-cache read (see `HabitsView.swift`'s own
    /// header note), so there is no separate reload step for a sticky flag
    /// to survive between; each call answers the question fresh, same as
    /// `ConsequenceStore.loadAllWithStatus()`'s per-call `isUnreadable`.
    ///
    /// Deliberately NOT `@Published` (review HIGH, Task 6 fix round 1):
    /// `HabitsView.body` calls `activeHabits()` unconditionally on every
    /// render (not gated behind `.onAppear`), so a `@Published` property
    /// reassigned as a side effect of that call republishes on every single
    /// render — SwiftUI's documented "publishing changes from within view
    /// updates" hazard, self-re-arming for as long as the view is on
    /// screen. `SessionStore.loadFailed` (`SessionStore.swift:16`) is a
    /// plain `private var` for the identical reason: nothing needs Combine
    /// to announce this value separately, because the one reader
    /// (`HabitsView.swift`) already reads it synchronously, same actor,
    /// immediately after the very call that just set it — `body` is
    /// already re-rendering on real `HabitsService` changes (toggles bump
    /// `completionTick`) via `@EnvironmentObject`, which does not require
    /// this specific property to publish.
    private(set) var loadFailed = false

    /// Called from `TitheApp.init()` after the ModelContainer is ready — same
    /// convention as `AuditService.configure(modelContext:)`.
    func configure(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    /// All active habits as value-type snapshots, sorted by category.
    ///
    /// `modelContext == nil` (not yet configured) is NOT the unreadable
    /// state — that is a startup-ordering fact, not a data-corruption fact —
    /// so it returns `[]` without touching `loadFailed`, same as before this
    /// task.
    func activeHabits() -> [HabitRecord] {
        guard let modelContext else { return [] }
        let descriptor = FetchDescriptor<SchemaV3.WorthyHabit>(
            predicate: #Predicate { $0.isActive == true },
            sortBy: [SortDescriptor(\.categoryRawValue)]
        )
        do {
            let habits = try modelContext.fetch(descriptor)
            loadFailed = false
            return habits.map(Self.record(from:))
        } catch {
            loadFailed = true
            TitheLog.general.error("HabitsService: activeHabits fetch failed — \(error.localizedDescription)")
            return []
        }
    }

    /// Habits still unmarked today — the exact predicate the (gated) binding
    /// hook needs: `sessionHoldActive = bound && time elapsed && unmarked > 0`
    /// (spec state table). Built now so Task 13 only wires it in, never
    /// reasons about SwiftData directly.
    func unmarkedTodayCount() -> Int {
        activeHabits().filter { !isCompletedToday($0.id) }.count
    }

    func isCompletedToday(_ habitId: UUID) -> Bool {
        todaysCompletion(for: habitId) != nil
    }

    /// `habView` row tenure ("12 days") — passthrough to
    /// `SchemaV3.WorthyHabit.daysActive` (`SchemaV3.swift:81-85`), the count
    /// of distinct calendar days with at least one completion. Value-type
    /// boundary: the view never touches `SchemaV3.WorthyHabit` directly.
    func daysActive(habitId: UUID) -> Int {
        guard let modelContext else { return 0 }
        let descriptor = FetchDescriptor<SchemaV3.WorthyHabit>(predicate: #Predicate { $0.id == habitId })
        return ((try? modelContext.fetch(descriptor))?.first)?.daysActive ?? 0
    }

    /// `habView` row tap (WORTHY_HABITS.md §5.06/§5.01: "Tapping a row toggles
    /// today's mark in place"). Attestation-only — one dated record per
    /// calendar day, freely revisable both ways, no confirmation. Deletes
    /// today's completion if one exists, otherwise creates one.
    func toggleCompletionToday(_ habitId: UUID) {
        guard let modelContext else { return }
        if let existing = todaysCompletion(for: habitId) {
            modelContext.delete(existing)
        } else {
            let habitDescriptor = FetchDescriptor<SchemaV3.WorthyHabit>(predicate: #Predicate { $0.id == habitId })
            guard let habit = (try? modelContext.fetch(habitDescriptor))?.first else { return }
            let completion = SchemaV3.HabitCompletion()
            completion.habit = habit
            modelContext.insert(completion)
        }
        do {
            try modelContext.save()
        } catch {
            TitheLog.general.error("HabitsService: toggle completion save failed — \(error.localizedDescription)")
        }
    }

    /// `habAdd` row tap (WORTHY_HABITS.md §5.07: "Tapping toggles membership
    /// immediately" — the node's own `libAdded` state toggle,
    /// `Tithe Habits.dc.html` line 553). Adds a curated habit to the active
    /// register, or removes it if already present. A "remove" here is a
    /// soft deactivation (`isActive = false`) on the SAME row, never a
    /// delete and never a second insert for the same `curatedID` — this
    /// task 7's addition, keeps at most one `WorthyHabit` per curated entry
    /// for the lifetime of the app, so re-adding after a remove restores
    /// the original row (and its completion history) instead of leaving a
    /// duplicate behind. `AddHabitSheet` is the only caller; it holds no
    /// SwiftData code of its own, the same value-type boundary every other
    /// Habits screen already keeps (see `HabitsView.swift`'s header note).
    func toggleLibraryMembership(_ curated: CuratedHabit) {
        guard let modelContext else { return }
        let curatedID = curated.id
        let descriptor = FetchDescriptor<SchemaV3.WorthyHabit>(
            predicate: #Predicate { $0.curatedID == curatedID }
        )
        if let existing = (try? modelContext.fetch(descriptor))?.first {
            existing.isActive.toggle()
        } else {
            modelContext.insert(SchemaV3.WorthyHabit(from: curated))
        }
        do {
            try modelContext.save()
        } catch {
            TitheLog.general.error("HabitsService: library toggle save failed — \(error.localizedDescription)")
        }
    }

    /// `habCustom` §5.08 hard cap — the field's own `maxLength` (node
    /// `Tithe Habits.dc.html`:252). Declared independently of
    /// `HabitCustomView.characterLimit` (same number, same design authority)
    /// so this service holds no dependency on a View type — the value-type
    /// boundary this file's own header describes runs both directions.
    private static let customHabitCharacterLimit = 60

    /// Pure, testable derivation of a custom habit record from raw
    /// entry-field text. Trims whitespace, caps at
    /// `customHabitCharacterLimit`, and returns `nil` for whitespace-only
    /// input — mirrors the node's own `customOk` gate
    /// (`Tithe Habits.dc.html`:446) so an invalid submission never reaches
    /// SwiftData at all. Static and side-effect-free so it can be pinned
    /// directly, same convention as `HabitsView.todayCountText`.
    static func makeCustomRecord(rawText: String, category: HabitCategory) -> HabitRecord? {
        let trimmed = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let capped = String(trimmed.prefix(customHabitCharacterLimit))
        return HabitRecord(
            id: UUID(), name: capped, categoryRawValue: category.rawValue,
            curatedID: nil, isCustom: true, isActive: true, createdAt: Date()
        )
    }

    /// `habCustom` CTA (WORTHY_HABITS.md §5.08). Wraps `SchemaV3.WorthyHabit`
    /// the same way `toggleLibraryMembership` wraps it for curated habits —
    /// `curatedID: nil, isCustom: true` is what marks this row exempt from
    /// the library-membership toggle path (it has no curated identity to
    /// re-toggle against). Silently no-ops on whitespace-only `name`
    /// (mirrors `makeCustomRecord`'s own guard): `HabitCustomView`'s CTA is
    /// already inert in that case (`HabitCustomView.canSubmit`), so reaching
    /// here with invalid input would only happen from a non-UI caller.
    ///
    /// Save-error handling follows THIS file's own established pattern
    /// (`toggleLibraryMembership`/`toggleCompletionToday` above) rather than
    /// the plan's citation of `AddHabitSheet.swift:233-239` — Task 7 rebuilt
    /// that file to the node's single-scroll grammar and it no longer
    /// contains SwiftData code at all (see its own header note); the plan's
    /// line reference predates that rebuild and is corrected here, visibly,
    /// per this repo's engineering method.
    func createCustomHabit(name: String, category: HabitCategory) {
        guard let record = Self.makeCustomRecord(rawText: name, category: category) else { return }
        guard let modelContext else { return }
        let habit = SchemaV3.WorthyHabit(
            id: record.id, name: record.name, categoryRawValue: record.categoryRawValue,
            curatedID: nil, isCustom: true, isActive: true, createdAt: record.createdAt
        )
        modelContext.insert(habit)
        do {
            try modelContext.save()
        } catch {
            TitheLog.general.error("HabitsService: createCustomHabit save failed — \(error.localizedDescription)")
        }
    }

    private func todaysCompletion(for habitId: UUID) -> SchemaV3.HabitCompletion? {
        guard let modelContext else { return nil }
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let descriptor = FetchDescriptor<SchemaV3.HabitCompletion>(
            predicate: #Predicate { $0.habit?.id == habitId && $0.completedAt >= startOfDay }
        )
        return (try? modelContext.fetch(descriptor))?.first
    }

    /// Physical guard against the live container hazard (review HIGH, Task 2
    /// fix round 1). `TitheApp.swift` already hands this service the REAL
    /// app container's `mainContext` (`habitsSvc.configure(modelContext:
    /// container.mainContext)`), and that container is still opened at
    /// `SchemaV4` — `ModelContainerLoader.swift` is not yet migrated (see
    /// `SchemaV5.swift`'s header). `isBound()`/`setBound()` below fetch
    /// `FetchDescriptor<SchemaV5.UserProfile>`; running that fetch against a
    /// SchemaV4-versioned context is an **uncatchable `fatalError`**
    /// (empirically reproduced — see the Task 2 report's CRITICAL finding 2),
    /// not a throwable `Error`, so no `try?` anywhere protects against it.
    /// Before this fix, the only things preventing that crash were two doc
    /// comments and a ledger entry — nothing the compiler or a test enforced.
    ///
    /// This flag makes the boundary physical: both accessors below check it
    /// FIRST, before `modelContext` is touched at all, so the hazardous fetch
    /// is literally unreachable while it is `false`.
    ///
    /// Flips to `true` ONLY in the same commit that migrates
    /// `ModelContainerLoader.swift`'s schema pointer (3 `Schema(versionedSchema:)`
    /// sites + 1 Crashlytics breadcrumb) AND the 17 other production
    /// `SchemaV4.UserProfile` call sites (`AuthService`, `AuditService`,
    /// `CommunityService`, `RedirectRecommendationEngine`,
    /// `SwiftDataMigrationService`, `CommunityModels`) to `SchemaV5` — the
    /// lockstep migration `SchemaV5.swift`'s header already describes, and the
    /// controller has gated as Task 12b. Never flip this independently of
    /// that migration landing in the same commit.
    private let isBindingSchemaLive = false

    /// The member's persisted binding preference. Inert in Phase 1 — no
    /// screen sets this to true until Task 14 (habBind) ships. Physically
    /// safe even against the real container today: returns the safe default
    /// without touching `modelContext` while `isBindingSchemaLive` is false.
    func isBound() -> Bool {
        guard isBindingSchemaLive else { return false }
        guard let modelContext else { return false }
        let descriptor = FetchDescriptor<SchemaV5.UserProfile>()
        return (try? modelContext.fetch(descriptor))?.first?.habitsBound ?? false
    }

    /// Physically safe even against the real container today: no-ops without
    /// touching `modelContext` (and never reaches the Firestore sync) while
    /// `isBindingSchemaLive` is false.
    func setBound(_ bound: Bool) {
        guard isBindingSchemaLive else { return }
        guard let modelContext else { return }
        let descriptor = FetchDescriptor<SchemaV5.UserProfile>()
        guard let profile = try? modelContext.fetch(descriptor).first else { return }
        profile.habitsBound = bound
        try? modelContext.save()
        syncBindingPreferenceIfSignedIn(bound: bound)
    }

    private static func record(from habit: SchemaV3.WorthyHabit) -> HabitRecord {
        HabitRecord(
            id: habit.id, name: habit.name, categoryRawValue: habit.categoryRawValue,
            curatedID: habit.curatedID, isCustom: habit.isCustom, isActive: habit.isActive,
            createdAt: habit.createdAt
        )
    }

    // MARK: - Additive Firestore sync (member-scoped, §3/§6)
    //
    // Writes to the EXISTING users/{uid} document — the shipped, real path
    // AuthService.swift:352-360 already uses — NOT a new callable/collection.
    // AuditService's Firestore mirror (AuditService.swift:276-282) was REMOVED
    // 2026-07-08 because it targeted a `recordAuditCompletion` callable that
    // was never shipped server-side: an undocumented data flow the App
    // Privacy label doesn't cover. This sync does not repeat that: it writes
    // additive fields to a collection/document that already exists and is
    // already reviewed. It NEVER writes `name` for isCustom == true habits —
    // only curatedID/category/completion dates — satisfying §3's isolation
    // guarantee at the sync boundary, not just the UI boundary.
    private func syncBindingPreferenceIfSignedIn(bound: Bool) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let ref = Firestore.firestore().collection("users").document(uid)
        Task {
            do {
                try await ref.setData(["habitsBound": bound], merge: true)
            } catch {
                TitheLog.general.error("HabitsService: Firestore habitsBound sync failed — \(error)")
            }
        }
    }
}
