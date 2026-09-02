import SwiftUI

// MARK: - Quiz Screen 3 — Pace (habQuizPace, WORTHY_HABITS.md §5.04)
// Single-select: gentle / moderate / ambitious. Never gated — pace has a
// default (`.moderate`, `QuizViewModel.pacePreference`'s initial value), and
// `Tithe Habits.dc.html` line 459/499-501's own `quizBlocked`/`ctaBg` logic
// is scoped to `isValues` only: habQuizPace's CTA is never inert, matching
// WORTHY_HABITS.md §5.10 ("pace has a default"). Same "node's own gating
// logic wins" precedent as Task 3's habQuizWeighs fix round.
// Pattern: Screen11_FitnessConfig pill pattern. Voice: calm, permissive.

struct QuizScreen3_Pace: View {
    @ObservedObject var viewModel: QuizViewModel
    var onContinue: () -> Void

    var body: some View {
        TitheOnboardingScreen {
            // Progress
            quizProgress(step: 3, of: 4)

            Spacer().frame(height: 100)

            // Headline (habQuizPace §5.04, verbatim). AX5 fix (Task 11 gate
            // walk finding, same root cause as habQuizValues's headline):
            // fixedSize prevents truncation and lets the headline wrap at
            // accessibility-XXXL instead.
            Text(CopyBank.HabitsQuiz.paceHeadline)
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: 8)

            // Subtitle (habQuizPace §5.04, verbatim)
            Text(CopyBank.HabitsQuiz.paceSub)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.half))

            Spacer().frame(height: 48)

            // Pace rows — name / sub / right-aligned habit count (§5.04).
            //
            // Built bespoke rather than via the shared `TitheSelectionPill`
            // (Components/, outside this plan's HABITS/Quiz hard file
            // border — worthy-habits plan §8): the pill exposes no color
            // override, so honoring habQuizPace's exact selected-row fill
            // (`#A8C8E6` / `#1E1515`) without touching that shared file
            // requires a bespoke row. Retinted using `TitheDark.blue`/
            // `.inkOnBlue` (2026-09-01, dated plan correction — the same
            // fixed-dark-chrome precedent Task 3 established for this
            // screen's footnote): `TitheOnboardingScreen`'s ground is the
            // literal `TitheColors.espressoDeep`, never adaptive, so a
            // fixed `TitheDark` token is correct here, not the adaptive
            // `TitheColors.Habits` namespace the plan's own Task 4 text
            // named — `TitheDark.blue`/`.inkOnBlue` are the exact same hex
            // pair (`#A8C8E6`/`#1E1515`, Task 1's own cross-reference notes)
            // so the rendered color is unchanged, only the correct fixed
            // token family is used.
            VStack(spacing: 10) {
                ForEach(PacePreference.allCases) { pace in
                    paceRow(pace)
                }
            }
            .padding(.horizontal, 32)

            Spacer()

            // CTA — never gated on this node (see header note).
            TitheContinueButton(title: "Continue") {
                onContinue()
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
        .navigationBarBackButtonHidden(false)
    }

    // MARK: - Pace Row

    private func paceRow(_ pace: PacePreference) -> some View {
        let isSelected = viewModel.pacePreference == pace
        return Button {
            TitheHaptics.play(.selection)
            viewModel.pacePreference = pace
        } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(pace.displayLabel)
                        .font(TitheTypography.bodyMedium)
                        .foregroundColor(isSelected ? TitheDark.inkOnBlue : TitheDark.ink)
                    Text(pace.subtitle)
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(isSelected ? TitheDark.inkOnBlue.opacity(0.72) : TitheDark.ink62)
                }

                Spacer(minLength: 0)

                Text("\(pace.habitCount) habits")
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(isSelected ? TitheDark.inkOnBlue.opacity(0.72) : TitheDark.ink62)
                    .monospacedDigit()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(isSelected ? TitheDark.blue : TitheDark.cellBg)
            .clipShape(RoundedRectangle(cornerRadius: TitheRadius.cardEmphasis))
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(pace.displayLabel). \(pace.subtitle) \(pace.habitCount) habits.")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint("Double tap to select")
        .animation(TitheAnimation.quick, value: isSelected)
    }
}
