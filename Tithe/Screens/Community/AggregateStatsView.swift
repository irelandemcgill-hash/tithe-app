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
            // Decision #18 (founder, 2026-07-15): presence/practice framing,
            // not streak framing — label only; the value still reads the same
            // server activeMemberCount field. Data logic unchanged.
            statCard(
                value: "\(stats.activeStreaksCount)",
                label: CopyBank.Community.practicingLabel,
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
                .foregroundColor(isGlowing ? TitheColors.success : TitheColors.primaryText)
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
        // Breathing glow shadow — phaseAnimator drives the pulse cycle
        // cleanly, stopping at the resting state when isGlowing == false.
        .modifier(BreathingGlowModifier(isActive: isGlowing))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(stats.liveMemberCount) \(CopyBank.Community.liveLabel)")
    }

    // MARK: - Card Background

    @ViewBuilder
    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
            .fill(TitheColors.surface.opacity(TitheOpacity.heavy))
            .overlay(
                RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                    .strokeBorder(TitheColors.border.opacity(TitheOpacity.half), lineWidth: 0.5)
            )
    }
}

// MARK: - Breathing Glow Modifier

/// Uses `phaseAnimator` to pulse a shadow between soft and vivid states.
/// When `isActive` is false, the shadow settles to a resting dim state
/// without an orphaned `.repeatForever` animation continuing in the background.
private struct BreathingGlowModifier: ViewModifier {
    let isActive: Bool

    func body(content: Content) -> some View {
        if isActive {
            content
                .phaseAnimator([false, true]) { view, phase in
                    view.shadow(
                        color: TitheColors.success.opacity(phase ? 0.8 : 0.3),
                        radius: phase ? 16 : 6,
                        x: 0,
                        y: 0
                    )
                } animation: { phase in
                    .easeInOut(duration: 2.0)
                }
        } else {
            content
                .shadow(
                    color: TitheColors.success.opacity(0.1),
                    radius: 2,
                    x: 0,
                    y: 0
                )
                .animation(TitheAnimation.slow, value: isActive)
        }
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
