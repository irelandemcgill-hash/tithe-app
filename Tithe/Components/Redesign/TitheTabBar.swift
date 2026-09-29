import SwiftUI

// MARK: - TitheTabBar
//
// 03-PRIMITIVES.md's "Also needed, not primitives" section (not one of the
// nine, but explicitly required infrastructure): "Home · Schedule · Clarity
// · Community · Settings. Icon + microLabel, active ink primary, inactive
// `.faint`. Lucide-equivalent 1.5pt line icons; SF Symbols are acceptable
// where the shape matches."
//
// Geometry and the active/inactive colors for `.commitFlow` are read off
// `Tithe Commit Flow.dc.html`'s `home` screen state (lines 125-133), the
// source `reference/homeIdle.png` was captured from:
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
//
// HANDOFF TAB BAR (D1 and D2, 2026-09-29, register T addendum 36). The founder's
// ruling: "the handoff's bar replaces R10a and R10b. All five labels show; the
// selected one is full cream, the others dimmed, with no raised tile." and "Apple
// symbols at light weight, with the eye for Clarity." iOS 26's native glass
// UITabBar cannot draw that (it ignores icon and label colours and draws its own
// selection pill), so the live shell (`TitheTabShell`) hides the native bar and
// draws THIS one, bound to the shell's selection (`onSelect`).
//
// The `.standard` style is the handoff bar: five SF Symbols at 24pt light
// (`house`, `calendar`, `eye`, `person.2`, `slider.horizontal.3`), labels in the
// bundled Futura at 11pt tracked 0.12em and UPPERCASE (`.textCase`; the string
// stays "Home" so VoiceOver reads it), the selected item at full cream
// (`TitheDark.ink`) and the rest at 55% (`TitheDark.ink55`), a solid ground, no
// tile, no hairline, no shadow. Height 92 including the home-indicator area, 12pt
// top padding (README 80). The hand-drawn prototype glyphs (`TitheTabGlyph`) and
// the Tithe-mask Home icon that this style used to carry are gone from it; the
// `.commitFlow` style, which the three commit-flow Home fixtures use, is unchanged.
struct TitheTabBar: View {

    /// `.commitFlow` — the original style for `homeIdle`/`homeSoon`/`homeReclaimed`.
    /// `.standard` — the handoff bar (see the header).
    enum Style {
        case commitFlow, standard
    }

    /// Which tab the bar is sitting on. Since D1 the two surfaces draw the same bar;
    /// the parameter survives only for the home-indicator opacity the drawn frame
    /// carries (`Metrics.indicatorOpacity`).
    enum Surface {
        case home, tab
    }

    enum Tab: String, CaseIterable, Identifiable {
        case home, schedule, clarity, community, settings

        var id: String { rawValue }

        var label: String {
            switch self {
            case .home: return CopyBank.Redesign.Navigation.dashboardTab
            case .schedule: return CopyBank.Redesign.Navigation.scheduleTab
            case .clarity: return CopyBank.Redesign.Navigation.clarityTab
            case .community: return CopyBank.Redesign.Navigation.communityTab
            case .settings: return CopyBank.Redesign.Navigation.profileTab
            }
        }

        /// The VoiceOver name. Equal to `label` since 2026-09-29: the prototype's
        /// `aria-label="Calendar"` around a visible "Schedule" was a WCAG 2.5.3
        /// (Label in Name) failure, and the live shell's names have always been the
        /// CopyBank ones (`TitheTabShellNames`).
        var accessibilityLabel: String { label }

        /// D2's SF Symbols; the names are held in `TitheTabsTheme.TabBar` (pinned there).
        var systemImage: String {
            switch self {
            case .home: return TitheTabsTheme.TabBar.homeSymbol
            case .schedule: return TitheTabsTheme.TabBar.scheduleSymbol
            case .clarity: return TitheTabsTheme.TabBar.claritySymbol
            case .community: return TitheTabsTheme.TabBar.communitySymbol
            case .settings: return TitheTabsTheme.TabBar.settingsSymbol
            }
        }
    }

    let active: Tab
    var style: Style = .commitFlow
    var surface: Surface = .home

    /// The live shell's bar: it sits above the real home indicator (so it draws no
    /// fake one), its ground runs under the bottom safe area, and it is `Metrics.shellBarHeight`
    /// tall plus that inset. The fixtures keep the default and draw the whole 92pt frame.
    var isShellBar: Bool = false

    /// When set, each item is a button that calls this with its tab. Fixtures leave it nil
    /// and the bar stays a picture, exactly as before.
    var onSelect: ((Tab) -> Void)? = nil

    /// H-3(i) (whole-branch review, 2026-09-07). See `labelFixedSizeCeiling`.
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(Tab.allCases) { tab in
                    tabItem(tab)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, Metrics.paddingTop(for: style))
            .padding(.horizontal, Metrics.paddingHorizontal)
            Spacer(minLength: 0)
        }
        .frame(height: isShellBar ? Metrics.shellBarHeight : Metrics.height(for: style))
        .background(background)
        .modifier(TabBarContainer(isInteractive: onSelect != nil))
        .overlay(alignment: .bottom) {
            if !isShellBar {
                // Home indicator — 00-SHELL.md Chrome table geometry (left 131,
                // bottom 9, 140×5, radius 3), drawn only inside a fixture frame; the
                // live shell has the real one.
                RoundedRectangle(cornerRadius: Metrics.indicatorRadius)
                    .fill(TitheColors.statementInk.opacity(Metrics.indicatorOpacity(for: style, surface: surface)))
                    .frame(width: Metrics.indicatorWidth, height: Metrics.indicatorHeight)
                    .padding(.bottom, Metrics.indicatorBottom)
            }
        }
    }

    /// The interactive bar is a tab bar to VoiceOver: the container carries the system's tab-bar
    /// trait, so VoiceOver announces each item's position ("Tab, 1 of 5") in its own words, with
    /// no string of ours. A picture of the bar (fixtures) stays a plain group.
    private struct TabBarContainer: ViewModifier {
        let isInteractive: Bool
        @ViewBuilder func body(content: Content) -> some View {
            if isInteractive {
                content
                    .accessibilityElement(children: .contain)
                    .accessibilityAddTraits(.isTabBar)
            } else {
                content
            }
        }
    }

    /// Solid ground for both styles. The shell bar's ground runs under the home-indicator
    /// inset (tab content never sits under the bar, so nothing needs to show through it).
    private var background: some View {
        Rectangle()
            .fill(TitheDark.ground)
            .ignoresSafeArea(edges: isShellBar ? .bottom : [])
    }

    @ViewBuilder
    private func tabItem(_ tab: Tab) -> some View {
        let isActive = tab == active
        let content = VStack(spacing: Metrics.iconLabelGap) {
            icon(for: tab, isActive: isActive)
            label(for: tab, isActive: isActive)
        }
        if let onSelect {
            Button { onSelect(tab) } label: {
                content
                    .frame(maxWidth: .infinity, minHeight: Metrics.minimumTouchTarget, alignment: .top)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(tab.accessibilityLabel)
            .accessibilityAddTraits(isActive ? [.isButton, .isSelected] : [.isButton])
            .accessibilityAction { onSelect(tab) }
            .modifier(LargeContentViewer(tab: tab))
        } else {
            // A11y-corpus round, 2026-09-07: a picture of the bar still names each item and
            // carries `.isSelected` on the active one; it takes no action, so no `.isButton`.
            content
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(tab.accessibilityLabel)
                .accessibilityAddTraits(isActive ? [.isSelected] : [])
                .modifier(LargeContentViewer(tab: tab))
        }
    }

    /// Final review fix (2026-09-29, accessibility). The app caps text at 100%, so the bar's 11pt
    /// labels never grow; the native bar answered that with the Large Content Viewer (touch and
    /// hold shows the item's symbol and name, large). The drawn bar gives the same: each item's
    /// symbol and title, the item's own two, no new string.
    private struct LargeContentViewer: ViewModifier {
        let tab: Tab
        func body(content: Content) -> some View {
            content.accessibilityShowsLargeContentViewer {
                Image(systemName: tab.systemImage)
                Text(tab.label)
            }
        }
    }

    @ViewBuilder
    private func icon(for tab: Tab, isActive: Bool) -> some View {
        switch style {
        case .standard:
            Image(systemName: tab.systemImage)
                .font(.system(size: Metrics.iconSize(for: style), weight: Metrics.standardIconWeight))
                .foregroundStyle(itemInk(isActive: isActive))
        case .commitFlow:
            Image(systemName: tab.systemImage)
                .font(.system(size: Metrics.iconSize(for: style), weight: .light))
                .foregroundStyle(TitheColors.statementInk.opacity(isActive ? TitheOpacity.full : TitheOpacity.disabled))
        }
    }

    /// Selected: full cream. Idle: 55% (Playbook: "Nothing below 55%").
    private func itemInk(isActive: Bool) -> Color {
        isActive ? TitheDark.ink : TitheDark.ink55
    }

    @ViewBuilder
    private func label(for tab: Tab, isActive: Bool) -> some View {
        switch style {
        case .commitFlow:
            // The source lays the label in an unconstrained-width flex
            // column (overflow visible, never wraps) — `.fixedSize()`
            // mirrors that; without it SwiftUI wraps "COMMUNITY" inside its
            // 78pt column.
            TitheMicroLabel(tab.label, tone: isActive ? .tabActive : .tabInactive, ink: TitheColors.statementInk)
                .lineLimit(1)
                .minimumScaleFactor(Metrics.labelMinimumScaleFactor)
                .fixedSize(horizontal: dynamicTypeSize <= Metrics.labelFixedSizeCeiling, vertical: true)
        case .standard:
            // A plain `Text`, not `TitheMicroLabel` (that primitive's tones are its own).
            Text(tab.label)
                .textCase(.uppercase)
                .font(Metrics.standardLabelFont)
                .tracking(Metrics.standardLabelTracking)
                .titheLineBox(.microLabel)
                .foregroundStyle(itemInk(isActive: isActive))
                .lineLimit(1)
                .minimumScaleFactor(Metrics.labelMinimumScaleFactor)
                .fixedSize(horizontal: dynamicTypeSize <= Metrics.labelFixedSizeCeiling, vertical: true)
        }
    }

    enum Metrics {
        /// `.standard` is the handoff's 92 (README 80: "tab bar 92px tall"), which includes the
        /// home-indicator area. `.commitFlow` stays 80.
        static func height(for style: Style) -> CGFloat {
            style == .standard ? 92 : 80
        }
        /// The live shell bar's own height: the 92 frame less the 34pt home-indicator area the
        /// system provides on the device the handoff is drawn for.
        static let shellBarHeight: CGFloat = 58
        /// Handoff: 12px top padding. `.commitFlow` keeps 13.
        static func paddingTop(for style: Style) -> CGFloat {
            style == .standard ? 12 : 13
        }
        /// Icon-to-label gap; the same in both styles.
        static let iconLabelGap: CGFloat = 6
        static let paddingHorizontal: CGFloat = 6
        /// HIG minimum touch target.
        static let minimumTouchTarget: CGFloat = 44
        /// H-3(i) (whole-branch review, 2026-09-07). Both label sites carried a
        /// bare `.fixedSize()`, which makes a `Text` ignore the width it is
        /// offered. At Dynamic Type XL the five labels grew past their slots and
        /// collided. The fix makes `fixedSize` CONDITIONAL: at or below `.large`
        /// it is what a bare `.fixedSize()` means, so the default rendering is
        /// unchanged; above `.large` the label accepts its slot and shrinks into it.
        static let labelFixedSizeCeiling: DynamicTypeSize = .large
        /// One step up (XL) needs about 0.84 for the widest label; anything at or below
        /// that clears the collision. At AX5 the label truncates inside its own slot.
        static let labelMinimumScaleFactor: CGFloat = 0.6
        /// `.standard`: the handoff's 24pt symbol. `.commitFlow` keeps 18.
        static func iconSize(for style: Style) -> CGFloat {
            style == .standard ? 24 : 18
        }
        /// D2: "Apple symbols at light weight" (Lucide's 1.5px stroke, nearest).
        static let standardIconWeight: Font.Weight = .light
        static let indicatorWidth: CGFloat = 140
        static let indicatorHeight: CGFloat = 5
        static let indicatorRadius: CGFloat = 3
        static let indicatorBottom: CGFloat = 9
        /// Idle icon and label: 55% cream (`TitheDark.inkQuietAlpha`).
        static let standardInactiveOpacity: Double = TitheDark.inkQuietAlpha
        /// `.commitFlow` keeps its own `rgba(245,241,234,0.3)`. On `.standard` the frame's
        /// indicator is 0.36 on the tab surface and 0.30 on Home.
        static func indicatorOpacity(for style: Style, surface: Surface) -> Double {
            guard style == .standard, surface == .tab else { return TitheOpacity.medium }
            return 0.36
        }
        /// Handoff: 0.12em at 11pt.
        static let standardLabelTracking: CGFloat = 0.12 * 11
        /// Futura 11 (`Face.accent`), the face the tracked-caps eyebrows use.
        static let standardLabelFont = TitheTypography.microLabel
    }
}

#Preview("Commit Flow") {
    TitheTabBar(active: .home)
}

#Preview("Standard") {
    TitheTabBar(active: .home, style: .standard)
}
