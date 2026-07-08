import SwiftUI

// MARK: - AuditRetakeView

/// Full-screen cover for retaking the Algorithm Audit outside of onboarding.
/// Reuses AuditPlatformSelectionView, AuditQuestionView, and AuditCommitmentView.
///
/// Differences from onboarding flow:
/// - Close button (top-trailing X) instead of skip
/// - Dismisses on completion instead of advancing to sign-in
/// - No onboarding progress bar
struct AuditRetakeView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject var auditService: AuditService

    @State private var currentStep: RetakeStep = .platformSelection
    @State private var selectedPlatforms: Set<AuditPlatform> = []
    @State private var showInterstitial = false

    // Persist-failure surfacing: completeAudit() can fail (disk pressure,
    // SwiftData conflict) — the answers survive in AuditService for a retry.
    @State private var showPersistError = false
    @State private var pendingRetryCommitments: [SchemaV4.AuditCommitment] = []

    var body: some View {
        ZStack {
            TitheColors.background.ignoresSafeArea()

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
            .alert("Couldn't save your audit", isPresented: $showPersistError) {
                Button("Try again") {
                    finishAudit(selectedCommitments: pendingRetryCommitments)
                }
                Button("Discard", role: .destructive) {
                    auditService.cancelAudit()
                    dismiss()
                }
            } message: {
                Text("Your answers are still here. Retry now, or discard this audit.")
            }

            // Close button (top-trailing)
            if !showInterstitial {
                VStack {
                    HStack {
                        Spacer()
                        Button(action: closeRetake) {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(TitheColors.secondaryText)
                                .frame(width: 44, height: 44)
                        }
                        .accessibilityLabel("Close audit")
                    }
                    .padding(.top, 8)
                    .padding(.trailing, 16)

                    Spacer()
                }
            }

            // Interstitial: "Noted."
            if showInterstitial {
                VStack {
                    Spacer()
                    Text(CopyBank.AlgorithmAudit.auditComplete)
                        .font(TitheTypography.headlineLarge)
                        .foregroundStyle(TitheColors.primaryText)
                        .multilineTextAlignment(.center)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(TitheColors.background)
                .transition(.opacity)
                .accessibilityLabel("Audit complete")
            }
        }
        .animation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion), value: currentStep)
        .animation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion), value: showInterstitial)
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

    private func finishAudit(selectedCommitments: [SchemaV4.AuditCommitment]) {
        pendingRetryCommitments = selectedCommitments
        guard auditService.completeAudit(selectedCommitments: selectedCommitments) else {
            // Save failed — the audit is intact in AuditService. Offer a retry
            // instead of showing the success interstitial over silently
            // discarded work.
            showPersistError = true
            return
        }

        withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
            showInterstitial = true
        }
        // The interstitial takes the whole screen and dismisses itself —
        // without an announcement a VoiceOver member never hears "Noted."
        // before the cover vanishes (a11y batch item 9).
        TitheAccessibility.announce(CopyBank.AlgorithmAudit.auditComplete)

        // Double the beat under VoiceOver so the announcement finishes before
        // the dismissal; sighted timing unchanged (item 9).
        let baseDelay = 1.5
        let dismissDelay = UIAccessibility.isVoiceOverRunning
            ? baseDelay * TitheAccessibility.voiceOverDwellMultiplier
            : baseDelay
        DispatchQueue.main.asyncAfter(deadline: .now() + dismissDelay) {
            dismiss()
        }
    }

    private func closeRetake() {
        if auditService.isAuditInProgress {
            auditService.cancelAudit()
        }
        dismiss()
    }
}

// MARK: - RetakeStep

private enum RetakeStep: Int, CaseIterable {
    case platformSelection
    case questions
    case commitments
}
