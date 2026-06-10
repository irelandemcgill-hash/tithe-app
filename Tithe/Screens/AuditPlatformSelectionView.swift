import SwiftUI

// MARK: - AuditPlatformSelectionView

/// First sub-step of the audit: platform selection (design step 1, suede).
/// Full-width selectable pills; red Continue with a live count, gated on >= 1.
/// Copy: CopyBank.AlgorithmAudit (approved) — title + subtitle.
struct AuditPlatformSelectionView: View {

    @Binding var selectedPlatforms: Set<AuditPlatform>
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer().frame(height: 96)

            Text(CopyBank.AlgorithmAudit.selectPlatformsTitle)
                .font(Font.custom("Figtree-ExtraBold", size: 27, relativeTo: .title))
                .tracking(-0.7)
                .foregroundStyle(TitheColors.espressoDeep)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            Text(CopyBank.AlgorithmAudit.selectPlatformsSubtitle)
                .font(TitheTypography.suedeSub)
                .foregroundStyle(TitheColors.ink70)
                .padding(.top, 8)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 8) {
                    ForEach(AuditPlatform.allCases) { platform in
                        AuditPill(
                            label: platform.displayName,
                            icon: platform.iconName,
                            isSelected: selectedPlatforms.contains(platform),
                            onTap: { togglePlatform(platform) }
                        )
                    }
                }
                .padding(.vertical, 2)
            }
            .padding(.top, 18)

            Spacer(minLength: 12)

            TitheSuedeCTA(
                title: selectedPlatforms.isEmpty ? "Continue" : "Continue (\(selectedPlatforms.count))",
                kind: .red,
                isEnabled: !selectedPlatforms.isEmpty
            ) {
                onContinue()
            }
            .animation(TitheAnimation.default, value: selectedPlatforms.isEmpty)
            .accessibilityLabel("Continue to audit questions")
            // Leaves room for the parent's "Skip for now" link below.
            .padding(.bottom, 72)
        }
        .padding(.horizontal, 22)
    }

    private func togglePlatform(_ platform: AuditPlatform) {
        TitheHaptics.selection()
        if selectedPlatforms.contains(platform) {
            selectedPlatforms.remove(platform)
        } else {
            selectedPlatforms.insert(platform)
        }
    }
}

// MARK: - AuditPill

/// Suede selection pill (design AudPill): full-width, minH 50, r25; selected
/// fills with the cream selection surface and shows a trailing check.
struct AuditPill: View {
    let label: String
    var icon: String? = nil
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(TitheColors.espressoDeep.opacity(isSelected ? 1 : 0.6))
                }
                Text(label)
                    .font(Font.custom("Figtree-SemiBold", size: 17.5, relativeTo: .body))
                    .foregroundStyle(TitheColors.espressoDeep)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(TitheColors.espressoDeep)
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 18)
            .frame(minHeight: 50)
            .background(isSelected ? TitheColors.selectionCream : TitheColors.suedeFace.opacity(0.62))
            .overlay(
                RoundedRectangle(cornerRadius: 25)
                    .strokeBorder(
                        isSelected ? TitheColors.espressoDeep.opacity(0.4) : TitheColors.inkLine,
                        lineWidth: 1
                    )
            )
            .cornerRadius(25)
        }
        .buttonStyle(.plain)
        .animation(TitheAnimation.default, value: isSelected)
        .accessibilityLabel(label)
        .accessibilityAddTraits(.isButton)
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
    }
}
