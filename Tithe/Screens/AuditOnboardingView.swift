import SwiftUI

// MARK: - AuditOnboardingView

/// Container view for the Algorithm Audit during onboarding.
/// Manages the multi-step flow: platform selection → questions → commitments.
///
/// The audit occupies a single slot in the OnboardingContainerView screen enum.
/// Internal sub-step navigation is handled here, not by OnboardingState.
/// The user can skip the entire audit at any point.
struct AuditOnboardingView: View {

    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var auditService: AuditService

    @State private var currentStep: AuditStep = .intro
    @State private var selectedPlatforms: Set<AuditPlatform> = []
    @State private var showInterstitial = false

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            // Sub-step content
            Group {
                switch currentStep {
                case .intro:
                    auditIntro

                case .platformSelection:
                    AuditPlatformSelectionView(
                        selectedPlatforms: $selectedPlatforms,
                        onContinue: beginQuestions
                    )

                case .questions:
                    AuditQuestionView(
                        auditService: auditService,
                        onAllQuestionsComplete: moveToCommitments,
                        onBackToPlatformSelection: returnToPlatformSelection
                    )

                case .commitments:
                    AuditCommitmentView(
                        auditService: auditService,
                        onComplete: finishAudit
                    )
                }
            }
            .transition(.opacity)
            .id(currentStep)

            // Skip button (visible on all sub-steps except the intro, which carries
            // its own Begin + Skip actions; never during the interstitial)
            if !showInterstitial && currentStep != .intro {
                VStack {
                    Spacer()
                    Button(action: skipAudit) {
                        Text(CopyBank.AlgorithmAudit.onboardingSkip)
                            .font(TitheTypography.captionLarge)
                            .foregroundStyle(TitheColors.secondaryText)
                    }
                    .padding(.bottom, 32)
                    .accessibilityLabel("Skip the algorithm audit")
                }
            }

            // Interstitial: "Noted."
            if showInterstitial {
                interstitialView
                    .transition(.opacity)
            }
        }
        .animation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion), value: currentStep)
        .animation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion), value: showInterstitial)
        .onChange(of: scenePhase) { _, newPhase in
            handleScenePhaseChange(newPhase)
        }
        .onAppear {
            restoreIfNeeded()
        }
    }

    // MARK: - Intro

    /// Dedicated entry screen for the audit — gives the flow a calm, observational
    /// opening before platform selection. Carries its own Begin + Skip actions.
    private var auditIntro: some View {
        VStack(spacing: TitheSpacing.xl) {
            Spacer()

            VStack(spacing: TitheSpacing.lg) {
                Text(CopyBank.AlgorithmAudit.introTitle)
                    .font(TitheTypography.displayLarge)
                    .foregroundStyle(TitheColors.primaryText)
                    .multilineTextAlignment(.center)

                Text(CopyBank.AlgorithmAudit.introBody)
                    .font(TitheTypography.bodyLarge)
                    .foregroundStyle(TitheColors.secondaryText)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Text(CopyBank.AlgorithmAudit.introSubtext)
                    .font(TitheTypography.captionLarge)
                    .foregroundStyle(TitheColors.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, TitheSpacing.xl)

            Spacer()

            VStack(spacing: TitheSpacing.md) {
                TitheContinueButton(title: CopyBank.AlgorithmAudit.beginLabel) {
                    withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
                        currentStep = .platformSelection
                    }
                }

                Button(action: skipAudit) {
                    Text(CopyBank.AlgorithmAudit.onboardingSkip)
                        .font(TitheTypography.captionLarge)
                        .foregroundStyle(TitheColors.secondaryText)
                }
                .accessibilityLabel("Skip the algorithm audit")
            }
            .padding(.horizontal, TitheSpacing.xl)
            .padding(.bottom, TitheSpacing.xxl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .contain)
    }

    // MARK: - Interstitial

    private var interstitialView: some View {
        VStack {
            Spacer()
            Text(CopyBank.AlgorithmAudit.auditComplete)
                .font(TitheTypography.headlineLarge)
                .foregroundStyle(TitheColors.primaryText)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityLabel("Audit complete")
    }

    // MARK: - Navigation

    private func beginQuestions() {
        let platforms = Array(selectedPlatforms).sorted(by: { $0.rawValue < $1.rawValue })
        auditService.startAudit(platforms: platforms)
        withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
            currentStep = .questions
        }
    }

    private func moveToCommitments() {
        withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
            currentStep = .commitments
        }
    }

    private func returnToPlatformSelection() {
        auditService.cancelAudit()
        withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
            currentStep = .platformSelection
        }
    }

    private func finishAudit(selectedCommitments: [SchemaV1.AuditCommitment]) {
        auditService.completeAudit(selectedCommitments: selectedCommitments)

        // Show "Noted." interstitial
        withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
            showInterstitial = true
        }

        // Hold for 1.5 seconds, then advance to sign-in
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
                showInterstitial = false
            }
            state.advance()
        }
    }

    private func skipAudit() {
        if auditService.isAuditInProgress {
            auditService.cancelAudit()
        }
        state.skipAlgorithmAudit()
    }

    // MARK: - Interruption Recovery

    private func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .background, .inactive:
            auditService.persistAuditState()
        case .active:
            break
        @unknown default:
            break
        }
    }

    private func restoreIfNeeded() {
        guard auditService.restoreAuditState() else { return }
        // Restored mid-questions: jump to questions step
        selectedPlatforms = Set(auditService.selectedPlatforms)
        currentStep = .questions
    }
}

// MARK: - AuditStep

private enum AuditStep: Int, CaseIterable {
    case intro
    case platformSelection
    case questions
    case commitments
}
