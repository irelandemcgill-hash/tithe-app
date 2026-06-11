import SwiftUI

// MARK: - TitheInfoSheet

/// LEGACY dark-surface bottom sheet (espressoDeep ground, cream text).
///
/// ⚠️ Suede (light) screens must use `SuedeInfoSheet` instead — all onboarding
/// priming surfaces have migrated. This component remains only for
/// not-yet-reskinned dark surfaces (main app, session views).
///
/// Built-in:
/// - espressoDeep background with cream text
/// - Bullet list with interactive-colored dots
/// - Close button
/// - `.presentationDetents([.medium])`
///
/// Usage:
/// ```swift
/// .sheet(isPresented: $showInfo) {
///     TitheInfoSheet(
///         title: "What Tithe reads",
///         bullets: [
///             "Step count during active sessions.",
///             "Active calories during active sessions.",
///             "Nothing else."
///         ]
///     )
/// }
/// ```
struct TitheInfoSheet: View {

    let title: String
    let bullets: [String]
    var onDismiss: (() -> Void)?

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            TitheColors.espressoDeep.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer().frame(height: 40)

                Text(title)
                    .font(TitheTypography.headlineSmall)
                    .foregroundColor(TitheColors.cream)

                VStack(alignment: .leading, spacing: 16) {
                    ForEach(bullets, id: \.self) { bullet in
                        bulletRow(bullet)
                    }
                }
                .padding(.horizontal, 32)

                Spacer()

                Button(action: {
                    onDismiss?()
                    dismiss()
                }) {
                    Text("Close")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                }
                .padding(.bottom, 40)
            }
        }
        .presentationDetents([.medium])
    }

    private func bulletRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(TitheColors.interactive)
                .frame(width: 6, height: 6)
                .padding(.top, 7)
                .accessibilityHidden(true)

            Text(text)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.intense))
                .lineSpacing(4)
        }
    }
}

// MARK: - Preview

#Preview {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            TitheInfoSheet(
                title: "What Tithe reads",
                bullets: [
                    "Step count during active sessions.",
                    "Active calories during active sessions.",
                    "Exercise minutes during active sessions.",
                    "Nothing else. No heart rate, no sleep, no location."
                ]
            )
        }
}
