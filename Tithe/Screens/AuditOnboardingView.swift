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
    @StateObject private var auditService = AuditService()

    @State private var currentStep: AuditStep = .platformSelection
    @State private var selectedPlatforms: Set<AuditPlatform> = []
    @State private var showInterstitial = false

    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            // Sub-step content
            Group {
                switch currentStep {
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

            // Skip button (visible on all sub-steps, not during interstitial)
            if !showInterstitial {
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
        .animation(TitheAnimation.standard, value: currentStep)
        .animation(TitheAnimation.standard, value: showInterstitial)
        .onChange(of: scenePhase) { _, newPhase in
            handleScenePhaseChange(newPhase)
        }
        .onAppear {
            restoreIfNeeded()
        }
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
        withAnimation(TitheAnimation.standard) {
            currentStep = .questions
        }
    }

    private func moveToCommitments() {
        withAnimation(TitheAnimation.standard) {
            currentStep = .commitments
        }
    }

    private func returnToPlatformSelection() {
        auditService.cancelAudit()
        withAnimation(TitheAnimation.standard) {
            currentStep = .platformSelection
        }
    }

    private func finishAudit(selectedCommitments: [SchemaV1.AuditCommitment]) {
        auditService.completeAudit(selectedCommitments: selectedCommitments)

        // Show "Noted." interstitial
        withAnimation(TitheAnimation.standard) {
            showInterstitial = true
        }

        // Hold for 1.5 seconds, then advance to sign-in
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(TitheAnimation.standard) {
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
    case platformSelection
    case questions
    case commitments
}
