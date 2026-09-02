import SwiftUI

// MARK: - TitheTabBar
//
// 03-PRIMITIVES.md's "Also needed, not primitives" section (not one of the
// nine, but explicitly required infrastructure): "Home · Schedule · Clarity
// · Community · Settings. Icon + microLabel, active ink primary, inactive
// `.faint`. Lucide-equivalent 1.5pt line icons; SF Symbols are acceptable
// where the shape matches."
//
// Geometry and the active/inactive colors are read off `Tithe Commit
// Flow.dc.html`'s `home` screen state (lines 125-133), the source
// `reference/homeIdle.png` was captured from:
//   height 80, fill `#1A1211` (`TitheDark.ground`), padding 13/6/0, five
//   `flex:1` items each icon 20×20 + Futura 11pt/0.22em uppercase label,
//   active `#F5F1EA` @ 1.0, inactive `rgba(245,241,234,0.4)`.
//
// DIVERGENCE (reported, not resolved): 03-PRIMITIVES' own prose says the
// inactive tone is `.faint` (0.58); the shipped markup and reference PNG
// use 0.4 (`TitheMicroLabel.Tone.tabInactive`, added Task 6) for both the
// icon and the label — icon and label share the exact same CSS `color`
// value in the source (`tab.color`, applied via `currentColor` on the SVG
// stroke), so they must stay in lock-step here too.
struct TitheTabBar: View {

    enum Tab: String, CaseIterable, Identifiable {
        case home, schedule, clarity, community, settings

        var id: String { rawValue }

        var label: String {
            switch self {
            case .home: return "Home"
            case .schedule: return "Schedule"
            case .clarity: return "Clarity"
            case .community: return "Community"
            case .settings: return "Settings"
            }
        }

        /// SF Symbol standing in for the prototype's hand-drawn Lucide-style
        /// glyph, per 03-PRIMITIVES' own sanction ("SF Symbols are
        /// acceptable where the shape matches").
        var systemImage: String {
            switch self {
            case .home: return "house"
            case .schedule: return "calendar"
            case .clarity: return "chart.line.uptrend.xyaxis"
            case .community: return "person.2"
            case .settings: return "slider.horizontal.3"
            }
        }
    }

    let active: Tab

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(Tab.allCases) { tab in
                    tabItem(tab)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, Metrics.paddingTop)
            .padding(.horizontal, Metrics.paddingHorizontal)
            Spacer(minLength: 0)
        }
        .frame(height: Metrics.height)
        .background(TitheDark.ground)
        .overlay(alignment: .bottom) {
            // Home indicator — 00-SHELL.md Chrome table geometry (left 131,
            // bottom 9, 140×5, radius 3); opacity per the ground truth
            // (`rgba(245,241,234,0.3)`, `TitheOpacity.medium`) — 00-SHELL's
            // own Chrome table says 0.5, another reported divergence.
            RoundedRectangle(cornerRadius: Metrics.indicatorRadius)
                .fill(TitheColors.statementInk.opacity(TitheOpacity.medium))
                .frame(width: Metrics.indicatorWidth, height: Metrics.indicatorHeight)
                .padding(.bottom, Metrics.indicatorBottom)
        }
    }

    @ViewBuilder
    private func tabItem(_ tab: Tab) -> some View {
        let isActive = tab == active
        VStack(spacing: Metrics.iconLabelGap) {
            Image(systemName: tab.systemImage)
                .font(.system(size: Metrics.iconSize, weight: .light))
                .foregroundStyle(TitheColors.statementInk.opacity(isActive ? TitheOpacity.full : TitheOpacity.disabled))
            // The source lays the label in an unconstrained-width flex column
            // (overflow visible, never wraps) — `.fixedSize()` mirrors that;
            // without it SwiftUI wraps "COMMUNITY" inside its 78pt column.
            TitheMicroLabel(tab.label, tone: isActive ? .tabActive : .tabInactive, ink: TitheColors.statementInk)
                .fixedSize()
        }
    }

    enum Metrics {
        static let height: CGFloat = 80
        static let paddingTop: CGFloat = 13
        static let paddingHorizontal: CGFloat = 6
        // 05-home.md's own text says 20pt, but the SF Symbol substitute at
        // that size/weight reads visibly heavier than the reference's thin
        // 1.5pt-stroke line icons — nudged down + to `.light` weight
        // (iteration 7) to approximate the reference's visual weight, per
        // 03-PRIMITIVES' own sanction that SF Symbols only need to match
        // "where the shape matches", not be byte-identical.
        static let iconSize: CGFloat = 18
        static let iconLabelGap: CGFloat = 6
        static let indicatorWidth: CGFloat = 140
        static let indicatorHeight: CGFloat = 5
        static let indicatorRadius: CGFloat = 3
        static let indicatorBottom: CGFloat = 9
    }
}

#Preview("Dark") {
    TitheTabBar(active: .home)
}
