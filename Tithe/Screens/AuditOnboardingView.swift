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

    // Persist-failure surfacing: completeAudit() can fail (disk pressure,
    // SwiftData conflict) — the answers survive in AuditService for a retry.
    @State private var showPersistError = false
    @State private var pendingRetryCommitments: [SchemaV1.AuditCommitment] = []

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            // Suede wash ground — the audit sits in Act 3 (design reference).
            TitheSuedeBackground(ground: TitheColors.suedeWash)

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
            .alert("Couldn't save your audit", isPresented: $showPersistError) {
                Button("Try again") {
                    finishAudit(selectedCommitments: pendingRetryCommitments)
                }
                Button("Discard", role: .destructive) {
                    auditService.cancelAudit()
                    state.advance()
                }
            } message: {
                Text("Your answers are still here. Retry now, or discard and continue.")
            }

            // Skip button (visible on all sub-steps except the intro, which carries
            // its own Begin + Skip actions; never during the interstitial)
            if !showInterstitial && currentStep != .intro {
                VStack {
                    Spacer()
                    Button(action: skipAudit) {
                        Text(CopyBank.AlgorithmAudit.onboardingSkip)
                            .font(TitheTypography.suedeLink)
                            .foregroundStyle(TitheColors.ink45)
                            .frame(minHeight: 44)
                    }
                    .padding(.bottom, 16)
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

    /// Dedicated entry screen for the audit (founder R2 restructure): the grey
    /// placeholder image card actively hurt the read and the screen didn't
    /// signal "short guided audit" — moment layout now leads with the purpose
    /// and a duration meta-line. (Editorial image returns with real
    /// photography — flag F6.)
    private var auditIntro: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()

            Text(CopyBank.AlgorithmAudit.introTitle)
                .font(TitheTypography.suedeTitleHero)
                .tracking(-0.9)
                .foregroundStyle(TitheColors.espressoDeep)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(CopyBank.AlgorithmAudit.introBody)
                .font(TitheTypography.suedeBody)
                .foregroundStyle(TitheColors.ink70)
                .lineSpacing(8)
                .padding(.top, 18)
                .frame(maxWidth: 320, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            // The "what is this" meta line — clock signals a short, guided pass.
            HStack(spacing: 8) {
                Image(systemName: "clock")
                    .font(.system(size: 13, weight: .medium))
                    .accessibilityHidden(true)
                Text(CopyBank.AlgorithmAudit.introSubtext)
                    .font(TitheTypography.suedeLink)
            }
            .foregroundStyle(TitheColors.ink45)
            .padding(.top, 16)

            Spacer()

            VStack(spacing: 14) {
                TitheSuedeCTA(title: CopyBank.AlgorithmAudit.beginLabel, kind: .red) {
                    withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
                        currentStep = .platformSelection
                    }
                }

                Button(action: skipAudit) {
                    Text(CopyBank.AlgorithmAudit.onboardingSkip)
                        .font(TitheTypography.suedeLink)
                        .foregroundStyle(TitheColors.ink45)
                        .frame(minHeight: 44)
                }
                .accessibilityLabel("Skip the algorithm audit")
            }
            .padding(.bottom, 38)
        }
        .padding(.horizontal, 22)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .contain)
    }

    // MARK: - Interstitial

    private var interstitialView: some View {
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedeWash)
            Text(CopyBank.AlgorithmAudit.auditComplete)
                .font(TitheTypography.suedeTerminal)
                .tracking(-1.4)
                .foregroundStyle(TitheColors.espressoDeep)
                .multilineTextAlignment(.center)
        }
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
        pendingRetryCommitments = selectedCommitments
        guard auditService.completeAudit(selectedCommitments: selectedCommitments) else {
            // Save failed — the audit is intact in AuditService. Offer a retry;
            // "Discard" continues onboarding so a broken disk can't trap the
            // user inside the audit step.
            showPersistError = true
            return
        }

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
