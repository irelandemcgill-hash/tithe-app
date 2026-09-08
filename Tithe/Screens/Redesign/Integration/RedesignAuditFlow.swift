import SwiftUI

/// Part 2 plan 1, Task 3. Five redesign audit screens as the one `.algorithmAudit` step of
/// `OnboardingState`. Step order mirrors the shipped `AuditFlowView.Step` (intro → platforms →
/// ratings → commitments → noted). Saves ONE `AuditResult` on the noted screen's primary action
/// (`RedesignAuditMapping.result(...)`, via `AuditResultStore`).
///
/// Ruling R8: the intro screen's back control returns to the PREVIOUS onboarding step
/// (`theDeal`), not a skip — so this takes its own `onBack`, distinct from `onSkip`. `onSkip`
/// covers the audit's own "skip the audit" affordances (intro's secondary CTA, platforms' chrome
/// "Later" skip), both of which route past the whole audit to `signIn`
/// (`OnboardingState.skipAlgorithmAudit()`).
struct RedesignAuditFlow: View {
    var onComplete: () -> Void
    var onSkip: () -> Void
    var onBack: () -> Void

    private enum Step { case intro, platforms, ratings, commitments, noted }
    @State private var step: Step = .intro
    @State private var platforms: Set<String> = []
    @State private var ratings: [String: AuditRatingValue] = [:]
    @State private var commitments: Set<String> = []
    private let store = AuditResultStore()

    var body: some View {
        Group {
            switch step {
            case .intro:
                AuditIntroScreen(primaryAction: { step = .platforms }, skipAction: onSkip, backAction: onBack)
            case .platforms:
                AuditPlatformsScreen(initialSelection: platforms,
                                     primaryAction: { platforms = $0; step = .ratings },
                                     skipAction: onSkip, backAction: { step = .intro })
            case .ratings:
                ratingsScreen
            case .commitments:
                AuditCommitmentsScreen(initialSelection: commitments,
                                       primaryAction: { commitments = $0; step = .noted },
                                       backAction: { step = .ratings })
            case .noted:
                AuditNotedScreen(commitments: AuditCommitmentOption.options(forLabels: commitments),
                                 primaryAction: {
                                     store.save(RedesignAuditMapping.result(platforms: platforms, ratings: ratings, commitments: commitments, now: Date()))
                                     onComplete()
                                 },
                                 backAction: { step = .commitments })
            }
        }
        .onAppear(perform: applyDebugSeedIfNeeded)
    }

    /// Ruling R9 (ordering) + R10 (empty-pick fallback): when nothing was picked on
    /// `auditPlatforms`, `AuditRatingsScreen` is constructed WITHOUT its `platforms:` argument
    /// so the screen's own `fallbackPlatforms` (Instagram, TikTok, X) applies — matching both the
    /// spec's "fallback: the first three" and the fixture route
    /// (`DebugScreenRouter.swift`: `AuditRatingsScreen()`). Otherwise the picks are passed in
    /// `RedesignAuditPlatform.allCases` order, never `.sorted()`.
    @ViewBuilder
    private var ratingsScreen: some View {
        let ordered = RedesignAuditMapping.orderedPlatforms(platforms)
        if ordered.isEmpty {
            AuditRatingsScreen(primaryAction: { ratings = $0; step = .commitments }, backAction: { step = .platforms })
        } else {
            AuditRatingsScreen(platforms: ordered,
                               primaryAction: { ratings = $0; step = .commitments },
                               backAction: { step = .platforms })
        }
    }

    /// `-titheSeedAuditStep`/`-titheSeedAuditPlatforms` (`OnboardingSeed`, Task 3) let the
    /// visual-verification loop capture any of this sub-flow's five nodes through the real
    /// route, not just the fixture router. `#if DEBUG`-fenced so the Release build never
    /// references `OnboardingSeed` — see `ReleaseFixtureBoundaryPinTests`.
    private func applyDebugSeedIfNeeded() {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        guard let name = OnboardingSeed.auditStep(arguments: arguments), let seeded = Self.step(named: name) else { return }
        if let seededPlatforms = OnboardingSeed.auditPlatforms(arguments: arguments) {
            platforms = seededPlatforms
        }
        step = seeded
        #endif
    }

    #if DEBUG
    private static func step(named name: String) -> Step? {
        switch name {
        case "intro": return .intro
        case "platforms": return .platforms
        case "ratings": return .ratings
        case "commitments": return .commitments
        case "noted": return .noted
        default: return nil
        }
    }
    #endif
}

#Preview {
    RedesignAuditFlow(onComplete: {}, onSkip: {}, onBack: {})
}
