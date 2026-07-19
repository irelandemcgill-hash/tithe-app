import SwiftUI

// MARK: - PresetPillsRow
// Displays the 3 most recently used presets as tappable horizontal pills.
// Shows a "New Preset" button when no presets exist.

struct PresetPillsRow: View {
    let presets: [SessionPreset]
    let onSelect: (SessionPreset) -> Void
    var onCreate: (() -> Void)? = nil

    private var recentPresets: [SessionPreset] {
        presets
            .sorted { ($0.lastUsedAt ?? .distantPast) > ($1.lastUsedAt ?? .distantPast) }
            .prefix(3)
            .map { $0 }
    }

    var body: some View {
        if recentPresets.isEmpty {
            // Empty state: single "New Preset" pill as entry point
            Button {
                onCreate?()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus")
                        .font(TitheTypography.iconBadge)
                    Text("New Preset")
                        .font(TitheTypography.labelXSmall)
                }
                .foregroundColor(TitheColors.primaryText)
                .padding(.horizontal, TitheSpacing.lg)
                .padding(.vertical, TitheSpacing.sm)
                .background(TitheColors.surface)
                .cornerRadius(TitheRadius.pill)
                .overlay(RoundedRectangle(cornerRadius: TitheRadius.lg).strokeBorder(TitheColors.border, lineWidth: 1))
            }
            .buttonStyle(.plain)
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(recentPresets) { preset in
                        Button {
                            onSelect(preset)
                        } label: {
                            Text(preset.name)
                                .font(TitheTypography.labelXSmall)
                                .foregroundColor(TitheColors.primaryText)
                                .padding(.horizontal, TitheSpacing.lg)
                                .padding(.vertical, TitheSpacing.sm)
                                .background(TitheColors.surface)
                                .cornerRadius(TitheRadius.pill)
                                .overlay(RoundedRectangle(cornerRadius: TitheRadius.lg).strokeBorder(TitheColors.border, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
