import SwiftUI

// MARK: - AuditQuestionView

/// Displays one audit question at a time with response options.
/// Auto-advances after selection (400ms delay, disabled if Reduce Motion is on).
/// Supports back navigation to re-answer previous questions.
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

        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Progress bar
                AuditProgressBar(progress: auditService.progress)
                    .padding(.top, 60)
                    .accessibilityLabel("Question \(auditService.answeredQuestions + 1) of \(auditService.totalQuestions)")

                // Platform header
                if let platform = platform {
                    Text(platform.displayName)
                        .font(TitheTypography.subtitleMedium)
                        .foregroundStyle(TitheColors.secondaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                // Question number
                Text("\(auditService.currentQuestionIndex + 1) of 4")
                    .font(TitheTypography.captionLarge)
                    .foregroundStyle(TitheColors.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)

                // Question text
                if let question = question {
                    Text(question.questionText)
                        .font(TitheTypography.headlineSmall)
                        .foregroundStyle(TitheColors.primaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)

                    // Context
                    Text("\(CopyBank.AlgorithmAudit.questionContextPrefix)\(question.context)")
                        .font(TitheTypography.bodySmall)
                        .foregroundStyle(TitheColors.secondaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 4)

                    // Response options
                    VStack(spacing: 8) {
                        ForEach(question.responseOptions, id: \.self) { option in
                            ResponseOptionRow(
                                text: option,
                                isSelected: selectedResponse == option,
                                onTap: { selectResponse(option, for: question) }
                            )
                        }
                    }
                    .padding(.top, 16)
                }

                // Manual next button (Reduce Motion fallback)
                if reduceMotion, selectedResponse != nil {
                    Button(action: advanceManually) {
                        Text("Next")
                            .font(TitheTypography.bodyMedium)
                            .foregroundStyle(TitheColors.interactive)
                    }
                    .padding(.top, 8)
                }

                Spacer(minLength: 80)
            }
            .padding(.horizontal, 24)
        }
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
            withAnimation(reduceMotion ? .none : TitheAnimation.standard) {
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

// MARK: - ResponseOptionRow

private struct ResponseOptionRow: View {
    let text: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(text)
                .font(TitheTypography.bodyMedium)
                .foregroundStyle(isSelected ? TitheColors.interactive : TitheColors.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .background(
                    RoundedRectangle(cornerRadius: TitheRadius.sm)
                        .fill(isSelected ? TitheColors.interactive.opacity(0.08) : TitheColors.surface)
                )
        }
        .accessibilityLabel(text)
        .accessibilityHint("Double tap to select")
        .accessibilityValue(isSelected ? "Selected" : "")
    }
}

// MARK: - AuditProgressBar

private struct AuditProgressBar: View {
    let progress: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(TitheColors.surface)
                    .frame(height: 2)

                RoundedRectangle(cornerRadius: 1.5)
                    .fill(TitheColors.interactive)
                    .frame(width: geometry.size.width * max(0.02, progress), height: 2)
                    .animation(.easeInOut(duration: 0.3), value: progress)
            }
        }
        .frame(height: 2)
    }
}
