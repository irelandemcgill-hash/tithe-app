import SwiftUI
import SwiftData

// MARK: - Values Quiz Container
// Standalone NavigationStack presented via .fullScreenCover from Settings.
// Owns the QuizViewModel and path. Completely isolated from OnboardingState.

enum QuizStep: Hashable {
    case stressSources
    case pace
    case results
}

struct ValuesQuizContainerView: View {
    @StateObject private var viewModel = QuizViewModel()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var path: [QuizStep] = []

    var body: some View {
        NavigationStack(path: $path) {
            QuizScreen1_WhatMatters(viewModel: viewModel) {
                path.append(.stressSources)
            }
            .navigationDestination(for: QuizStep.self) { step in
                switch step {
                case .stressSources:
                    QuizScreen2_StressSources(viewModel: viewModel) {
                        path.append(.pace)
                    }
                case .pace:
                    QuizScreen3_Pace(viewModel: viewModel) {
                        viewModel.generateRecommendations()
                        path.append(.results)
                    }
                case .results:
                    QuizScreen4_Results(viewModel: viewModel) {
                        viewModel.saveResults(context: modelContext)
                        dismiss()
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                    }
                    .accessibilityLabel("Close")
                }
            }
        }
        .interactiveDismissDisabled()
    }
}
