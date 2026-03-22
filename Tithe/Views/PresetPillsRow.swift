import SwiftUI

// MARK: - PresetPillsRow
// Displays the 3 most recently used presets as tappable horizontal pills.
// Shows a "New Preset" button when no presets exist.

struct PresetPillsRow: View {
    let presets: [SessionPreset]
    let onSelect: (SessionPreset) -> Void
    var onCreate: (() -> Void)? = nil
    @Environment(\.colorScheme) var colorScheme

    private var recentPresets: [SessionPreset] {
        presets
            .sorted { ($0.lastUsedAt ?? .distantPast) > ($1.lastUsedAt ?? .distantPast) }
            .prefix(3)
            .map { $0 }
    }

    private var surfaceColor: Color {
        colorScheme == .dark ? DashboardColors.oliveSurface : Color.white
    }

    private var primaryText: Color {
        colorScheme == .dark ? DashboardColors.warmWhite : DashboardColors.ink
    }

    var body: some View {
        if recentPresets.isEmpty {
            // Empty state: single "New Preset" pill as entry point
            Button {
                onCreate?()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .medium))
                    Text("New Preset")
                        .font(.custom("Inter-Medium", size: 13))
                }
                .foregroundColor(primaryText)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(surfaceColor)
                .cornerRadius(24)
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
                                .font(.custom("Inter-Medium", size: 13))
                                .foregroundColor(primaryText)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(surfaceColor)
                                .cornerRadius(24)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
