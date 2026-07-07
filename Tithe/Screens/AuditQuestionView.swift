import SwiftUI

// MARK: - AuditQuestionView

/// One audit question at a time (design step 2, suede): kicker names the
/// platform + position, the question carries the weight, responses are suede
/// pills. Auto-advances after selection (400ms, disabled under Reduce Motion).
/// Swipe right retreats to the previous question / platform selection.
struct AuditQuestionView: View {

    @ObservedObject var auditService: AuditService
    let onAllQuestionsComplete: () -> Void
    let onBackToPlatformSelection: () -> Void

    @State private var selectedResponse: String? = nil
    @State private var isAutoAdvancing = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let platform = auditService.currentPlatform
        let question = auditService.currentQuestion

        VStack(alignment: .leading, spacing: 0) {
            Spacer().frame(height: 96)

            // Internal audit progress — suede treatment.
            AuditProgressBar(progress: auditService.progress)
                .accessibilityLabel("Question \(auditService.answeredQuestions + 1) of \(auditService.totalQuestions)")

            // Kicker: platform · position.
            if let platform = platform {
                Text("\(platform.displayName) · \(auditService.currentQuestionIndex + 1) of \(AuditQuestionBank.questionsPerPlatform)")
                    .font(TitheTypography.suedeKicker)
                    .tracking(3.2)
                    .textCase(.uppercase)
                    .foregroundStyle(TitheColors.ink45)
                    .padding(.top, 20)
            }

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    if let question = question {
                        Text(question.questionText)
                            .font(TitheTypography.suedeQuestionTitle)
                            .tracking(-0.6)
                            .foregroundStyle(TitheColors.espressoDeep)
                            .lineSpacing(3)
                            .padding(.top, 14)
                            .fixedSize(horizontal: false, vertical: true)

                        Text("\(CopyBank.AlgorithmAudit.questionContextPrefix)\(question.context)")
                            .font(TitheTypography.suedeSub)
                            .foregroundStyle(TitheColors.ink70)
                            .lineSpacing(6)
                            .padding(.top, 10)
                            .fixedSize(horizontal: false, vertical: true)

                        VStack(spacing: 8) {
                            ForEach(question.responseOptions, id: \.self) { option in
                                AuditPill(
                                    label: option,
                                    isSelected: selectedResponse == option,
                                    onTap: { selectResponse(option, for: question) }
                                )
                            }
                        }
                        .padding(.top, 18)
                    }

                    // Manual next button (Reduce Motion fallback)
                    if reduceMotion, selectedResponse != nil {
                        TitheSuedeCTA(title: "Next", kind: .red) {
                            advanceManually()
                        }
                        .padding(.top, 16)
                    }
                }
                .padding(.bottom, 90)
            }
        }
        .padding(.horizontal, 22)
        .gesture(
            DragGesture(minimumDistance: 30)
                .onEnded { value in
                    if value.translation.width > 50 {
                        handleBackGesture()
                    }
                }
        )
        .onAppear {
            restorePreviousAnswer()
        }
        .onChange(of: auditService.currentQuestionIndex) { _, _ in
            restorePreviousAnswer()
        }
        .onChange(of: auditService.currentPlatformIndex) { _, _ in
            restorePreviousAnswer()
        }
    }

    // MARK: - Actions

    private func selectResponse(_ option: String, for question: AuditQuestion) {
        guard !isAutoAdvancing else { return }

        TitheHaptics.selection()
        selectedResponse = option
        auditService.recordResponse(questionText: question.questionText, responseText: option)

        if reduceMotion {
            // Reduce Motion: no auto-advance, user taps "Next" manually
            return
        }

        // Auto-advance after 400ms
        isAutoAdvancing = true
        DispatchQueue.main.asyncAfter(deadline: .now() + TitheAnimation.durationSlow) {
            advanceToNext()
            isAutoAdvancing = false
        }
    }

    private func advanceManually() {
        advanceToNext()
    }

    private func advanceToNext() {
        let hasMore = auditService.advanceToNextQuestion()
        if hasMore {
            withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
                selectedResponse = nil
            }
        } else {
            onAllQuestionsComplete()
        }
    }

    private func handleBackGesture() {
        let retreated = auditService.retreatToPreviousQuestion()
        if !retreated {
            onBackToPlatformSelection()
        }
    }

    /// Restores the previous answer when navigating back to an already-answered question.
    private func restorePreviousAnswer() {
        guard let platform = auditService.currentPlatform else {
            selectedResponse = nil
            return
        }
        let responses = auditService.responses[platform] ?? []
        if auditService.currentQuestionIndex < responses.count {
            selectedResponse = responses[auditService.currentQuestionIndex].responseText
        } else {
            selectedResponse = nil
        }
    }
}

// MARK: - AuditProgressBar

private struct AuditProgressBar: View {
    let progress: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(TitheSuedeChrome.progressTrack)
                    .frame(height: 5)

                RoundedRectangle(cornerRadius: 3)
                    .fill(TitheColors.espressoDeep)
                    .frame(width: geometry.size.width * max(0.02, progress), height: 5)
                    .animation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion), value: progress)
            }
        }
        .frame(height: 5)
    }
}
