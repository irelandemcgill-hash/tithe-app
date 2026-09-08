import Foundation

/// Part 2 plan 1, Task 3. The redesign audit asks one verdict per platform; the shipped model
/// stores that in `AuditResult.platformVerdicts` (added by the onboarding lane's additive model,
/// ported in Part 1 Task 7). `ratings` (the legacy per-question integers) stays empty and
/// `wants` carries the commitments — see the fields' own doc comments in `AuditResult.swift:49`
/// for why: `wants` must be in `AuditContentBlocks.swift`'s `AuditCommitmentOption.allCases`
/// canonical order, NEVER `Set` (tap/insertion) order (Ruling R5).
enum RedesignAuditMapping {
    static func result(platforms: Set<String>, ratings: [String: AuditRatingValue], commitments: Set<String>, now: Date) -> AuditResult {
        AuditResult(selectedPlatforms: platforms,
                    ratings: [:],
                    commitments: commitments,
                    wants: wants(for: commitments),
                    platformVerdicts: ratings.mapValues { $0.rawValue },
                    completedAt: now)
    }

    /// The commitment labels in `AuditCommitmentOption.allCases` canonical order (Ruling R5).
    /// A label that matches no option — never produced by the real UI, which only ever emits
    /// option labels via `AuditCommitmentsScreen`'s `primaryAction`, but this stays total for
    /// any caller — is appended afterward, sorted.
    static func wants(for commitments: Set<String>) -> [String] {
        let matched = AuditCommitmentOption.options(forLabels: commitments)
        let matchedLabels = Set(matched.map(\.label))
        let unmatched = commitments.subtracting(matchedLabels).sorted()
        return matched.map(\.label) + unmatched
    }

    /// The picked platform labels in `RedesignAuditPlatform.allCases` canonical order (Ruling
    /// R9) — never `.sorted()`. Feeds `AuditRatingsScreen(platforms:)` so the per-platform rows
    /// render in the same order the platforms were offered on `auditPlatforms`. A label matching
    /// no case is appended afterward, sorted, for the same totality reason as `wants(for:)`.
    static func orderedPlatforms(_ picked: Set<String>) -> [String] {
        let matched = RedesignAuditPlatform.allCases.map(\.label).filter { picked.contains($0) }
        let unmatched = picked.subtracting(matched).sorted()
        return matched + unmatched
    }
}
