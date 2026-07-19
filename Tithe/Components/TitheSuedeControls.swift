import SwiftUI

// MARK: - Suede shared controls
//
// HARD RULE: every color in here is a FIXED suede token (ink ramp, faces,
// selection fills) — never an adaptive token (primaryText / surface /
// destructive). Suede grounds are always light; adaptive tokens would flip
// illegible in system dark mode.
//
// NOTE (2026-07 audit): SuedeRadioCard, SuedeRadioCardLabel, and SuedeField
// were built for the superseded suede tail-reskin plan and never adopted by
// any screen (Screen6 uses SilverCard; Screen9B uses a private radio row).
// Removed as dead code — recover from git if the redesign wiring wants them.
// Only SuedeInfoSheet below is live (Screen3, Screen7, Screen12).

// MARK: - SuedeInfoSheet
//
// Light twin of TitheInfoSheet (which is dark-legacy): explainer sheet on the
// suede wash ground. Same API shape — title + bullet list.
struct SuedeInfoSheet: View {
    let title: String
    let bullets: [String]

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedeWash)

            VStack(spacing: 0) {
                Text(title)
                    .font(Font.custom("NeueHaasDisplay-Bold", size: 24, relativeTo: .title2))
                    .tracking(-0.6)
                    .foregroundColor(TitheColors.espressoDeep)
                    .multilineTextAlignment(.center)
                    .padding(.top, 40)

                VStack(alignment: .leading, spacing: 16) {
                    ForEach(bullets, id: \.self) { bullet in
                        HStack(alignment: .top, spacing: 12) {
                            Circle()
                                .fill(TitheColors.rouge)
                                .frame(width: 6, height: 6)
                                .padding(.top, 7)
                            Text(bullet)
                                .font(TitheTypography.suedeSub)
                                .foregroundColor(TitheColors.ink70)
                                .lineSpacing(5)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(.horizontal, 32)
                .padding(.top, 28)

                Spacer()

                Button(action: { dismiss() }) {
                    Text("Close")
                        .font(Font.custom("NeueHaasDisplay-Mediu", size: 14.5, relativeTo: .callout))
                        .foregroundColor(TitheColors.ink70)
                        .frame(minHeight: 44)
                }
                .padding(.bottom, 28)
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview("SuedeInfoSheet") {
    SuedeInfoSheet(title: "What Tithe reads", bullets: [
        "Step count during active sessions.",
        "Active calories during active sessions.",
        "Nothing else. No heart rate, no sleep, no location.",
    ])
}
