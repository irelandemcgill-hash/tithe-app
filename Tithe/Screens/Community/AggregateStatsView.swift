import SwiftUI

// MARK: - AggregateStatsView

/// Displays four community metrics in a 2×2 grid.
///
/// Each stat card uses `.contentTransition(.numericText())` with a spring animation
/// so counter values animate smoothly when Firestore delivers updates.
///
/// The `liveMemberCount` card has a breathing glow effect — a Court Green shadow
/// that pulses between a soft and vivid state while `liveMemberCount > 0`.
/// The glow stops when no members are active.
struct AggregateStatsView: View {

    let stats: CommunityStats

    // Breathing glow state for live member count card
    @State private var isGlowing = false

    // MARK: - Layout

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            statCard(
                value: "\(stats.totalHoursFocused)",
                label: CopyBank.Community.hoursLabel,
                isLive: false
            )
            statCard(
                value: formattedRedirected,
                label: CopyBank.Community.redirectedLabel,
                isLive: false
            )
            statCard(
                value: "\(stats.activeStreaksCount)",
                label: CopyBank.Community.streaksLabel,
                isLive: false
            )
            liveMemberCard
        }
        .onAppear {
            isGlowing = stats.liveMemberCount > 0
        }
        .onChange(of: stats.liveMemberCount) { _, newCount in
            isGlowing = newCount > 0
        }
    }

    // MARK: - Formatted Redirected Value

    private var formattedRedirected: String {
        let value = stats.totalRedirected
        if value >= 1000 {
            return "$\(Int(value / 1000))k"
        }
        return "$\(Int(value))"
    }

    // MARK: - Standard Stat Card

    private func statCard(value: String, label: String, isLive: Bool) -> some View {
        VStack(alignment: .center, spacing: 6) {
            Text(value)
                .font(TitheTypography.headlineLarge)
                .foregroundColor(TitheColors.primaryText)
                .contentTransition(.numericText())
                .animation(.spring(duration: 0.4), value: value)
                .minimumScaleFactor(0.6)
                .lineLimit(1)

            Text(label)
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .textCase(.uppercase)
                .tracking(0.8)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 12)
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: TitheSpacing.radiusMd))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(value) \(label)")
    }

    // MARK: - Live Member Count Card (breathing glow)

    private var liveMemberCard: some View {
        VStack(alignment: .center, spacing: 6) {
            Text("\(stats.liveMemberCount)")
                .font(TitheTypography.headlineLarge)
                .foregroundColor(isGlowing ? TitheColors.courtGreen : TitheColors.primaryText)
                .contentTransition(.numericText())
                .animation(.spring(duration: 0.4), value: stats.liveMemberCount)
                .minimumScaleFactor(0.6)
                .lineLimit(1)

            Text(CopyBank.Community.liveLabel)
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .textCase(.uppercase)
                .tracking(0.8)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 12)
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: TitheSpacing.radiusMd))
        // Breathing glow shadow — pulses when members are live
        .shadow(
            color: TitheColors.courtGreen.opacity(isGlowing ? 0.8 : 0.2),
            radius: isGlowing ? 16 : 4,
            x: 0,
            y: 0
        )
        .animation(
            isGlowing
                ? .easeInOut(duration: 2.0).repeatForever(autoreverses: true)
                : .easeOut(duration: 0.4),
            value: isGlowing
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(stats.liveMemberCount) \(CopyBank.Community.liveLabel)")
    }

    // MARK: - Card Background

    @ViewBuilder
    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
            .fill(TitheColors.surface.opacity(0.6))
            .overlay(
                RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                    .strokeBorder(TitheColors.border.opacity(0.5), lineWidth: 0.5)
            )
    }
}

// MARK: - Preview

#Preview {
    VStack {
        AggregateStatsView(stats: CommunityStats(from: [
            "totalHoursFocused": 1240,
            "totalRedirected": 3800.0,
            "activeMemberCount": 47,
            "liveMemberCount": 12
        ]))
        .padding()
    }
    .background(TitheColors.background)
    .preferredColorScheme(.dark)
}
