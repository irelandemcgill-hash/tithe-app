import SwiftUI

// MARK: - AuditPlatformSelectionView

/// First sub-step of the audit: platform selection.
/// Displays all 7 platforms as a selectable grid. The user must select at least one
/// platform before the continue action appears.
struct AuditPlatformSelectionView: View {

    @Binding var selectedPlatforms: Set<AuditPlatform>
    let onContinue: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 32) {
                // Title
                VStack(spacing: 12) {
                    Text(CopyBank.AlgorithmAudit.onboardingIntro)
                        .font(TitheTypography.headlineMedium)
                        .foregroundStyle(TitheColors.primaryText)
                        .multilineTextAlignment(.center)
                        .accessibilityElement(children: .combine)

                    Text(CopyBank.AlgorithmAudit.selectPlatformsSubtitle)
                        .font(TitheTypography.bodyMedium)
                        .foregroundStyle(TitheColors.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 80)

                // Platform grid
                let columns = usesSingleColumn
                    ? [GridItem(.flexible())]
                    : [GridItem(.flexible()), GridItem(.flexible())]

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(AuditPlatform.allCases) { platform in
                        PlatformChip(
                            platform: platform,
                            isSelected: selectedPlatforms.contains(platform),
                            onTap: { togglePlatform(platform) }
                        )
                    }
                }
                .padding(.horizontal, 4)

                Spacer(minLength: 40)

                // Continue action (visible when >= 1 platform selected)
                if !selectedPlatforms.isEmpty {
                    Button(action: onContinue) {
                        Text("Continue")
                            .font(TitheTypography.bodyMedium)
                            .foregroundStyle(TitheColors.interactive)
                    }
                    .transition(.opacity)
                    .accessibilityLabel("Continue to audit questions")
                }

                Spacer(minLength: 60)
            }
            .padding(.horizontal, 24)
        }
    }

    // MARK: - Private

    /// Switch to single-column at accessibility text sizes.
    private var usesSingleColumn: Bool {
        dynamicTypeSize >= .accessibility1
    }

    private func togglePlatform(_ platform: AuditPlatform) {
        if selectedPlatforms.contains(platform) {
            selectedPlatforms.remove(platform)
        } else {
            selectedPlatforms.insert(platform)
        }
    }
}

// MARK: - PlatformChip

private struct PlatformChip: View {
    let platform: AuditPlatform
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                Image(systemName: platform.iconName)
                    .font(.system(size: 16))
                    .foregroundStyle(isSelected ? TitheColors.interactive : TitheColors.secondaryText)

                Text(platform.displayName)
                    .font(TitheTypography.labelMedium)
                    .foregroundStyle(isSelected ? TitheColors.primaryText : TitheColors.secondaryText)

                Spacer()
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 44)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? TitheColors.interactive.opacity(0.12) : TitheColors.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(
                        isSelected ? TitheColors.interactive.opacity(TitheOpacity.disabled) : TitheColors.parchment.opacity(TitheOpacity.medium),
                        lineWidth: 1
                    )
            )
        }
        .accessibilityLabel(platform.displayName)
        .accessibilityAddTraits(.isButton)
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
    }
}
