import Foundation
import FirebaseAuth
import FirebaseFirestore

/// Write-once activation timestamps — the launch cohort's D1/D7 and
/// funnel-drop measurement seam (2026-07-06 growth review G1: the three
/// deciding metrics were unmeasurable; ASC aggregates can't see steps).
///
/// Design constraints, deliberately:
/// - WRITE-ONCE: first occurrence only; later calls are no-ops, so call
///   sites never need their own guards.
/// - No PII: uid-keyed timestamps only, mirrored to the member's own
///   Firestore user doc (merge) when signed in; local UserDefaults is the
///   source of truth for the once-guard so offline first-runs still count.
/// - Zero UI, zero behavior: purely observational. Removing this file
///   changes nothing a member can see.
enum ActivationMilestones {

    enum Milestone: String, CaseIterable {
        case onboardingCompleted = "milestone.onboardingCompletedAt"
        case firstSessionRecorded = "milestone.firstSessionRecordedAt"
        case firstSessionCompleted = "milestone.firstSessionCompletedAt"
        case firstConsequenceRecorded = "milestone.firstConsequenceRecordedAt"

        /// Field name on users/{uid} in Firestore.
        var firestoreField: String {
            switch self {
            case .onboardingCompleted: return "onboardingCompletedAt"
            case .firstSessionRecorded: return "firstSessionRecordedAt"
            case .firstSessionCompleted: return "firstSessionCompletedAt"
            case .firstConsequenceRecorded: return "firstConsequenceRecordedAt"
            }
        }
    }

    /// Records the milestone if it has never been recorded. Safe to call
    /// from any code path, any number of times.
    static func record(_ milestone: Milestone, defaults: UserDefaults = .standard) {
        guard defaults.object(forKey: milestone.rawValue) == nil else { return }
        let now = Date()
        defaults.set(now, forKey: milestone.rawValue)
        mirrorToFirestore(milestone, at: now)
    }

    /// Test seam: has the milestone fired locally?
    static func hasFired(_ milestone: Milestone, defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: milestone.rawValue) != nil
    }

    private static func mirrorToFirestore(_ milestone: Milestone, at date: Date) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        // Best-effort merge — the local once-guard already fired, so a lost
        // mirror is a gap in the dashboard, never a correctness problem.
        Firestore.firestore().collection("users").document(uid).setData(
            [milestone.firestoreField: Timestamp(date: date)],
            merge: true
        ) { error in
            if let error {
                TitheLog.general.error("Milestone mirror failed: \(error.localizedDescription)")
            }
        }
    }
}
