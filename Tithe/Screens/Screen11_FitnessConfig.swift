import SwiftUI

// MARK: - Screen 11 — Fitness Configuration (suede list screen)
// Conditional: shown if fitness selected.
// Metric picker + threshold. Register-holding copy.
// Design: list-screen template; shared AuditPill component (selectionCream
// selected) in 2-column grids; denim CTA. Fixed suede tokens only.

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
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedeWash)

            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 96)

                Text("Let your body unlock what your mind wants.")
                    .font(TitheTypography.suedeTitle)
                    .tracking(-0.7)
                    .foregroundColor(TitheColors.espressoDeep)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Pick a metric. Set the threshold. Your focus returns when your body earns it.")
                    .font(TitheTypography.suedeSub)
                    .foregroundColor(TitheColors.ink70)
                    .lineSpacing(5)
                    .padding(.top, 9)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Metric")
                            .font(TitheTypography.suedeKicker)
                            .tracking(2.2)
                            .textCase(.uppercase)
                            .foregroundColor(TitheColors.ink45)
                        LazyVGrid(columns: pillColumns, spacing: 8) {
                            ForEach(FitnessMetric.allCases, id: \.self) { metric in
                                AuditPill(
                                    label: metric.rawValue,
                                    isSelected: selectedMetric == metric,
                                    onTap: { selectMetric(metric) }
                                )
                            }
                        }
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel("Fitness metric")
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Threshold")
                            .font(TitheTypography.suedeKicker)
                            .tracking(2.2)
                            .textCase(.uppercase)
                            .foregroundColor(TitheColors.ink45)
                        LazyVGrid(columns: pillColumns, spacing: 8) {
                            ForEach(thresholdOptions, id: \.self) { threshold in
                                AuditPill(
                                    label: thresholdLabel(threshold),
                                    isSelected: selectedThreshold == threshold,
                                    onTap: { selectThreshold(threshold) }
                                )
                            }
                        }
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel("Threshold amount")
                    }
                }
                .padding(.top, 24)

                Text("Changeable in Settings")
                    .font(TitheTypography.suedeMicro)
                    .foregroundColor(TitheColors.ink45)
                    .padding(.top, 18)

                Spacer(minLength: 12)

                TitheSuedeCTA(title: "Continue", kind: .denim) {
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
                .padding(.bottom, 38)
            }
            .padding(.horizontal, 22)
        }
        .onAppear {
            selectedThreshold = thresholdOptions[1] // sensible default (middle option)
        }
        .onChange(of: selectedMetric) { _, _ in
            selectedThreshold = thresholdOptions[1]
        }
    }

    // MARK: - Pills (shared AuditPill, 2-column grid)

    /// Two-column grid keeps the AuditPill rows compact enough that the
    /// screen still fits without scrolling on smaller devices.
    private var pillColumns: [GridItem] {
        [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]
    }

    private func selectMetric(_ metric: FitnessMetric) {
        TitheHaptics.selection()
        selectedMetric = metric
    }

    private func selectThreshold(_ value: Int) {
        TitheHaptics.selection()
        selectedThreshold = value
    }

    private func thresholdLabel(_ value: Int) -> String {
        switch selectedMetric {
        case .steps: return "\(value / 1000)k"
        case .activeCalories: return "\(value) cal"
        case .exerciseMinutes: return "\(value) min"
        }
    }
}

#Preview {
    Screen11_FitnessConfig()
        .environmentObject(OnboardingState())
}
