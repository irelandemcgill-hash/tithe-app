import SwiftUI

/// Part 2 plan 1, Task 3. Five redesign audit screens as the one `.algorithmAudit` step of
/// `OnboardingState`. State and the single `AuditResult` save live in `RedesignAuditFlowModel`
/// (fix round 1, review ruling R11) — this view is a thin renderer that wires each screen's
/// primary/back action to the model's matching intent.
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

    @StateObject private var model: RedesignAuditFlowModel

    init(onComplete: @escaping () -> Void, onSkip: @escaping () -> Void, onBack: @escaping () -> Void) {
        self.onComplete = onComplete
        self.onSkip = onSkip
        self.onBack = onBack
        _model = StateObject(wrappedValue: RedesignAuditFlow.seededModel())
    }

    var body: some View {
        // The `Group` exists only to give the step switch one container to hang the VoiceOver
        // announcement on (G8; STAGED, not granted); it draws nothing and lays out nothing.
        Group {
            switch model.step {
            case .intro:
                AuditIntroScreen(primaryAction: model.begin, skipAction: onSkip, backAction: onBack)
            case .platforms:
                AuditPlatformsScreen(initialSelection: model.platforms,
                                     primaryAction: model.pickPlatforms,
                                     skipAction: onSkip, backAction: model.back)
            case .ratings:
                ratingsScreen
            case .commitments:
                AuditCommitmentsScreen(initialSelection: model.commitments,
                                       primaryAction: model.pickCommitments,
                                       backAction: model.back)
            case .noted:
                AuditNotedScreen(commitments: model.notedCommitments,
                                 primaryAction: { model.finish(); onComplete() },
                                 backAction: model.back)
            }
        }
        .titheAnnouncesScreenChange(on: model.step)
    }

    /// Ruling R9 (ordering) + R10 (empty-pick fallback): when nothing was picked on
    /// `auditPlatforms`, `AuditRatingsScreen` is constructed WITHOUT its `platforms:` argument
    /// so the screen's own `fallbackPlatforms` (Instagram, TikTok, X) applies — matching both the
    /// spec's "fallback: the first three" and the fixture route
    /// (`DebugScreenRouter.swift`: `AuditRatingsScreen()`). Otherwise the picks are passed in
    /// `RedesignAuditPlatform.allCases` order, never `.sorted()`.
    @ViewBuilder
    private var ratingsScreen: some View {
        let ordered = model.orderedPlatforms
        if ordered.isEmpty {
            AuditRatingsScreen(primaryAction: model.rate, backAction: model.back)
        } else {
            AuditRatingsScreen(platforms: ordered, primaryAction: model.rate, backAction: model.back)
        }
    }

    /// `-titheSeedAuditStep`/`-titheSeedAuditPlatforms` (`OnboardingSeed`, Task 3) let the
    /// visual-verification loop capture any of this sub-flow's five nodes through the real
    /// route, not just the fixture router. `#if DEBUG`-fenced so the Release build never
    /// references `OnboardingSeed` — see `ReleaseFixtureBoundaryPinTests`.
    #if DEBUG
    private static func seededModel() -> RedesignAuditFlowModel {
        let arguments = ProcessInfo.processInfo.arguments
        guard let name = OnboardingSeed.auditStep(arguments: arguments), let step = step(named: name) else {
            return RedesignAuditFlowModel()
        }
        let seededPlatforms = OnboardingSeed.auditPlatforms(arguments: arguments) ?? []
        return RedesignAuditFlowModel(initialStep: step, initialPlatforms: seededPlatforms)
    }

    private static func step(named name: String) -> RedesignAuditFlowModel.Step? {
        switch name {
        case "intro": return .intro
        case "platforms": return .platforms
        case "ratings": return .ratings
        case "commitments": return .commitments
        case "noted": return .noted
        default: return nil
        }
    }
    #else
    private static func seededModel() -> RedesignAuditFlowModel {
        RedesignAuditFlowModel()
    }
    #endif
}

#Preview {
    RedesignAuditFlow(onComplete: {}, onSkip: {}, onBack: {})
}
