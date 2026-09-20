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

    /// R-11 (ecosystem pass 1, S10 F3). Whether the register could be READ on the last pass.
    /// Both fetches below were `try?`, which turns a store that cannot be opened into a member
    /// who has chosen no habits — the empty state and the unreadable state are different
    /// screens with different copy (Do-NOT #9), and a `try?` collapsed them. `true` until a
    /// fetch says otherwise, so an unconfigured service (which reads as empty by design, and
    /// has its own pin) is not reported as broken.
    ///
    /// Deliberately NOT `@Published`, and the reason is a real hazard rather than a preference:
    /// `HomeView.redesignLiveSurface` calls `unmarkedTodayCount()` — and so `activeHabits()` —
    /// from inside `body` (`HomeView.swift:262`), so a publish here would be SwiftUI's
    /// "Publishing changes from within view updates" defect. It is unreachable today only
    /// because that call is gated on `isBound()`, which is hard-false behind
    /// `isBindingSchemaLive` in this very file: a flag, not a guarantee. Every consumer reads
    /// this flag in the same pass as the fetch that sets it.
    private(set) var isReadable = true

    /// Called from `TitheApp.init()` after the ModelContainer is ready — same
    /// convention as `AuditService.configure(modelContext:)`.
    func configure(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    /// All active habits as value-type snapshots, sorted by category.
    func activeHabits() -> [HabitRecord] {
        guard let modelContext else { return [] }
        let descriptor = FetchDescriptor<SchemaV3.WorthyHabit>(
            predicate: #Predicate { $0.isActive == true },
            sortBy: [SortDescriptor(\.categoryRawValue)]
        )
        do {
            let habits = try modelContext.fetch(descriptor)
            isReadable = true
            return habits.map(Self.record(from:))
        } catch {
            // NO habit text in this line (§3 isolation): the failure is reported, the row that
            // caused it is not.
            TitheLog.general.error("HabitsService: the habits fetch failed — the register is unreadable, not empty")
            isReadable = false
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
        guard let modelContext else { return false }
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let descriptor = FetchDescriptor<SchemaV3.HabitCompletion>(
            predicate: #Predicate { $0.habit?.id == habitId && $0.completedAt >= startOfDay }
        )
        do {
            return try !modelContext.fetch(descriptor).isEmpty
        } catch {
            TitheLog.general.error("HabitsService: the completion fetch failed — the register is unreadable, not empty")
            isReadable = false
            return false
        }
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

    /// U-8 (2026-09-20 UX heuristic audit, evaluator A finding 2, controller-verified): a
    /// read-only mirror of `isBindingSchemaLive` for call sites that need to hide the binding
    /// entry point while the feature is off, without exposing the fetch-guard flag itself for
    /// write access or fetch-triggering purposes.
    var isBindingAvailable: Bool { isBindingSchemaLive }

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
