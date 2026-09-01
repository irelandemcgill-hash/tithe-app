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
        return ((try? modelContext.fetch(descriptor)) ?? []).map(Self.record(from:))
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
        return ((try? modelContext.fetch(descriptor))?.isEmpty == false)
    }

    /// The member's persisted binding preference. Inert in Phase 1 — no
    /// screen sets this to true until Task 14 (habBind) ships.
    func isBound() -> Bool {
        guard let modelContext else { return false }
        let descriptor = FetchDescriptor<SchemaV5.UserProfile>()
        return (try? modelContext.fetch(descriptor))?.first?.habitsBound ?? false
    }

    func setBound(_ bound: Bool) {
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
