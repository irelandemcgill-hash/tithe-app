import SwiftUI

// MARK: - Screen 11 — Fitness Configuration
// Conditional: shown if fitness selected.
// Metric picker + threshold. Register-holding copy.

struct Screen11_FitnessConfig: View {
    @EnvironmentObject var state: OnboardingState

    @State private var selectedMetric: FitnessMetric = .steps

    enum FitnessMetric: String, CaseIterable {
        case steps = "Steps"
        case activeCalories = "Active calories"
        case exerciseMinutes = "Exercise minutes"
    }

    private var thresholdOptions: [Int] {
        switch selectedMetric {
        case .steps: return [2000, 5000, 10000]
        case .activeCalories: return [100, 200, 500]
        case .exerciseMinutes: return [15, 30, 60]
        }
    }

    @State private var selectedThreshold: Int = 5000

    var body: some View {
        TitheOnboardingScreen {
            Spacer().frame(height: 120)

            // Headline
            Text("Let your body unlock what\nyour mind wants.")
                .font(TitheTypography.titleLarge)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)

            Spacer().frame(height: 12)

            // Subtext
            Text("Pick a metric. Set the threshold.\nYour focus returns when your body earns it.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Spacer().frame(height: 40)

            // Metric picker
            VStack(spacing: 24) {
                // Metric buttons
                HStack(spacing: 12) {
                    ForEach(FitnessMetric.allCases, id: \.self) { metric in
                        metricPill(metric)
                    }
                }
                .padding(.horizontal, 32)
                .accessibilityElement(children: .contain)
                .accessibilityLabel("Fitness metric")

                // Threshold buttons
                HStack(spacing: 12) {
                    ForEach(thresholdOptions, id: \.self) { threshold in
                        thresholdPill(threshold)
                    }
                }
                .padding(.horizontal, 32)
                .accessibilityElement(children: .contain)
                .accessibilityLabel("Threshold amount")
            }

            Spacer().frame(height: 16)

            // Changeable note
            Text("Changeable in Settings")
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.muted))

            Spacer()

            TitheContinueButton(title: "Continue") {
                // Persist selections
                switch selectedMetric {
                case .steps:
                    state.stepsBenchmark = selectedThreshold
                case .activeCalories:
                    state.caloriesBenchmark = selectedThreshold
                case .exerciseMinutes:
                    // Store in App Group for now
                    AppGroup.defaults.set(selectedThreshold, forKey: "tithe.fitness.exerciseMinutes")
                }
                state.advance()
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
        .onAppear {
            selectedThreshold = thresholdOptions[1] // sensible default (middle option)
        }
        .onChange(of: selectedMetric) { _, _ in
            selectedThreshold = thresholdOptions[1]
        }
    }

    // MARK: - Metric Pill

    private func metricPill(_ metric: FitnessMetric) -> some View {
        let isSelected = selectedMetric == metric
        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            selectedMetric = metric
        } label: {
            Text(metric.rawValue)
                .font(TitheTypography.labelXSmall)
                .foregroundColor(isSelected ? TitheColors.espressoDeep : TitheColors.cream.opacity(TitheOpacity.heavy))
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(isSelected ? TitheColors.interactive : .clear)
                .overlay(
                    Rectangle()
                        .strokeBorder(
                            isSelected ? TitheColors.interactive : TitheColors.cream.opacity(TitheOpacity.faint),
                            lineWidth: 1
                        )
                )
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(TitheAnimation.quick, value: isSelected)
    }

    // MARK: - Threshold Pill

    private func thresholdPill(_ value: Int) -> some View {
        let isSelected = selectedThreshold == value
        let label: String = {
            switch selectedMetric {
            case .steps: return "\(value / 1000)k"
            case .activeCalories: return "\(value) cal"
            case .exerciseMinutes: return "\(value) min"
            }
        }()

        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            selectedThreshold = value
        } label: {
            Text(label)
                .font(TitheTypography.bodySmall)
                .foregroundColor(isSelected ? TitheColors.espressoDeep : TitheColors.cream.opacity(TitheOpacity.heavy))
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity)
                .background(isSelected ? TitheColors.cream : .clear)
                .overlay(
                    Rectangle()
                        .strokeBorder(
                            isSelected ? TitheColors.cream : TitheColors.cream.opacity(TitheOpacity.faint),
                            lineWidth: 1
                        )
                )
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(TitheAnimation.quick, value: isSelected)
    }
}

#Preview {
    Screen11_FitnessConfig()
        .environmentObject(OnboardingState())
}
