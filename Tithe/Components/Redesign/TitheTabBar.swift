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
// 2026-09-03 primitive-fix round (`phase5-report.md` §7.1, `cross-screen-
// diagnosis.md`): a SECOND style, `.standard`, added below. Code inspection
// this session found `Tithe/Screens/Redesign/HomeScreen.swift`
// (`RedesignHomeScreen`, the 7-of-11 "standard variant" Home states —
// `homeFailure`, `obOutstanding`, `obDayTen`, `homeActive`, `obVerified`,
// `homeEmpty`, `homeUnreadable`) calls no `TitheTabBar` at all — not "wrong
// style," as the dispatch's own framing put it, but ABSENT entirely, a more
// precise mechanism than reported, confirmed by `grep -rn "TitheTabBar("`
// across `Tithe/Screens/Redesign/` before writing this comment. Ground
// truth for the missing style is `Tithe Tabs.dc.html`'s own `isHome` tab
// bar block (lines 783-801, 1265-1276), read directly (bounded reads, not
// 05-home.md's Act III prose, which gives height 80/padding 13-6-0 — the
// SAME numbers as `.commitFlow` — a stale paraphrase; ground truth wins per
// 07-DECISIONS §1):
//   height 86 (not 80), background `rgba(24,17,14,0.86)` (`TitheDark.
//   tabBarStandard`, translucent, only when the home tab is the active
//   one — `tab === 'home'` gates this in the source, matching this
//   variant's own scope: it is the Home screen's tab bar), 1pt top
//   hairline `rgba(245,241,234,0.14)` (`TitheOpacity.hairline`, already
//   named), padding 10/6/0, icon+label gap 5 (not 6), label sentence-case
//   ("Home", "Schedule", ... — the source span carries NO
//   `text-transform:uppercase`, unlike `.commitFlow`'s own tab bar block in
//   `Tithe Commit Flow.dc.html:129` which does), 12px/500-weight/0.16em
//   tracking (measured: 0.16 x 12 = 1.92pt; NOT `TitheTypography.tabLabel`/
//   `Tracking.tabLabel` — that pre-redesign pair, `TitheDesignSystem.swift`
//   line ~766, is dated 2026-08-12 and its own comment cites 0.06em, a
//   stale value against THIS prototype file), active `#F5F1EA` @ 1.0 (same
//   as `.commitFlow`), inactive `rgba(245,241,234,0.70)` (`Tithe Tabs.dc.
//   html:1207`'s `idle` var when `onHome` — NOT 0.4; `TitheMicroLabel.Tone.
//   strongDark`, added this same round, is reused here directly as a raw
//   opacity rather than through `TitheMicroLabel` — see below for why), and
//   the Home tab's own icon swaps from the house SF Symbol to the real
//   Tithe mask (`Image("TitheIcon")`, `mask-image:url(assets/logo/tithe-
//   icon-cream.svg)` in the source, the SAME asset `HomeScreen.swift`'s
//   header row already uses) — the other four tabs, at the time this round
//   landed, kept their SF Symbol substitutes (03-PRIMITIVES' own "SF Symbols
//   acceptable where the shape matches" sanction), scoped out of THIS
//   round's own bounded read: heights, label size/case, icon, alpha.
//
// CORRECTION, 2026-09-03 (scoped fix round, `fix5-wraps-glyphs-report.md`):
// the "close enough in shape" call above was never actually checked against
// the source's own icon paths — a direct read of `Tithe Tabs.dc.html:789-
// 801` found four hand-authored 23×23 stroke SVGs, ported point-for-point
// to `TitheTabGlyph.swift` and wired into `icon(for:isActive:)` below.
// `.commitFlow` draws a DIFFERENT, simpler path set at a different scale
// (`Tithe Commit Flow.dc.html:467-473`) and is unchanged — see
// `TitheTabGlyph.swift`'s own header for the comparison.
//
// The `.standard` label is a plain `Text`, NOT `TitheMicroLabel` — that
// primitive's own header comment states "`.textCase(.uppercase)` lives
// here and nowhere else" (i.e. it is unconditionally uppercase), which
// would be wrong for this variant's sentence-case labels. Reusing it here
// would either violate that invariant or require adding an escape hatch to
// a primitive whose contract is deliberately closed — a plain `Text` with
// the measured font/tracking is the smaller, correct diff.
struct TitheTabBar: View {

    /// `.commitFlow` — the original, still-correct style for `homeIdle`/
    /// `homeSoon`/`homeReclaimed` (all pass or sit within 0.5% of
    /// threshold per `phase5-report.md` §3). `.standard` — the eight other
    /// Home states' own reference PNGs (`phase5-report.md` §7.1).
    enum Style {
        case commitFlow, standard
    }

    /// Which tab the bar is currently sitting on. NOT a second style — the
    /// geometry, glyphs, label font and height are identical. The shell tints
    /// the bar itself differently on Home than on the other four tabs, and
    /// 03-PRIMITIVES' own rule for this ("if a screen seems to need a tenth
    /// primitive, it is usually one of these with a parameter missing — add
    /// the parameter") makes that a parameter rather than a new `Style`.
    ///
    /// `Tithe Tabs.dc.html`, four ternaries, all keyed on the same `tab ===
    /// 'home'` / `onHome`:
    ///
    /// | | `.home` | `.tab` | source |
    /// |---|---|---|---|
    /// | bar fill | `rgba(24,17,14,0.86)` | `t.tabBarBg` = `rgba(26,18,17,0.94)` | `:1275`, `:1021` |
    /// | top hairline | `rgba(245,241,234,0.14)` | `t.hairline` = `…,0.15` | `:1276`, `:1023` |
    /// | inactive item | `rgba(245,241,234,0.70)` | `t.tabIdle` = `…,0.66` | `:1207`, `:1022` |
    /// | home indicator | `rgba(245,241,234,0.42)` | `t.homeBarBg` = `…,0.36` | `:1277`, `:1026` |
    ///
    /// (`t` is `THEME.espresso`, `:1018-1030`: these nine nodes pass no `mode`
    /// prop, and `:1175` reads `p.mode === 'paper' ? paper : espresso`.)
    ///
    /// REPORTED, NOT CHANGED: `.home`'s indicator ships at `TitheOpacity.medium`
    /// (0.30), which is `.commitFlow`'s own ground truth, not the 0.42 the line
    /// above gives it on this variant. Correcting it would move all seven
    /// standard-variant Home screens, which is a Phase 5 re-diff, not a
    /// parameter addition — named in `phase8-report.md` instead.
    enum Surface {
        case home, tab
    }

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

        /// The source's own `aria-label` for this item
        /// (`Tithe Tabs.dc.html:784/788/792/796/800`), byte for byte.
        ///
        /// **`.schedule` is the one that differs from `label`, and it differs in
        /// the SOURCE.** `:788` is `<button aria-label="Calendar">` around a
        /// `<span>Schedule</span>` — the accessible name and the visible name
        /// are different strings in the ground truth. Reproduced verbatim per
        /// the redesign's own "ground truth wins" rule (`07-DECISIONS.md` §1),
        /// and REPORTED: an accessible name that does not contain the visible
        /// label is a WCAG 2.5.3 (Label in Name) failure, so this is a
        /// divergence to reconcile in the prototype source, not in Swift.
        var accessibilityLabel: String {
            switch self {
            case .home: return "Home"
            case .schedule: return "Calendar"
            case .clarity: return "Clarity"
            case .community: return "Community"
            case .settings: return "Settings"
            }
        }

        /// SF Symbol standing in for the prototype's hand-drawn Lucide-style
        /// glyph, per 03-PRIMITIVES' own sanction ("SF Symbols are
        /// acceptable where the shape matches"). `.standard`'s Home item
        /// overrides this with the real Tithe mask instead — see `tabItem`.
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
    var style: Style = .commitFlow
    /// Only consulted by `.standard`; `.commitFlow` renders Home and nothing
    /// else, so its own fill/hairline/indicator are unconditional.
    var surface: Surface = .home

    /// Reduce Transparency: `.standard`'s blur (added below) falls back to an
    /// opaque fill when this is on, per this file's own `background` comment.
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    /// H-3(i) (whole-branch review, 2026-09-07). See `labelFixedSizeCeiling`.
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(Tab.allCases) { tab in
                    tabItem(tab)
                        .padding(.top, Metrics.itemPaddingTop(for: style))
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, Metrics.paddingTop(for: style))
            .padding(.horizontal, Metrics.paddingHorizontal)
            Spacer(minLength: 0)
        }
        .frame(height: Metrics.height(for: style))
        .background(background)
        .overlay(alignment: .top) {
            if style == .standard {
                Rectangle()
                    .fill(TitheColors.creamInk.opacity(Metrics.hairlineOpacity(for: surface)))
                    .frame(height: Metrics.hairlineWidth)
            }
        }
        .overlay(alignment: .bottom) {
            // Home indicator — 00-SHELL.md Chrome table geometry (left 131,
            // bottom 9, 140×5, radius 3); opacity per the ground truth
            // (`rgba(245,241,234,0.3)`, `TitheOpacity.medium`) — 00-SHELL's
            // own Chrome table says 0.5, another reported divergence.
            // Unchanged between styles — the source's own `home-indicator`
            // geometry does not branch on `isHome`.
            RoundedRectangle(cornerRadius: Metrics.indicatorRadius)
                .fill(TitheColors.statementInk.opacity(Metrics.indicatorOpacity(for: style, surface: surface)))
                .frame(width: Metrics.indicatorWidth, height: Metrics.indicatorHeight)
                .padding(.bottom, Metrics.indicatorBottom)
        }
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .commitFlow:
            TitheDark.ground
        case .standard:
            // 2026-09-03 (scoped fix, `scoreboard-after-primitives.md`
            // "Concerns" §1): `Tithe Tabs.dc.html:783`'s `isHome` tab bar
            // carries `backdrop-filter:blur(14px)` UNDER its translucent
            // `rgba(24,17,14,0.86)` fill (`TitheDark.tabBarStandard.opacity
            // (standardBackgroundOpacity)` below) — `.standard` had the
            // tint alone, no blur, the exact gap that same section named
            // and left unimplemented pending a named mechanism. The
            // mechanism is now this comment's own citation.
            //
            // FIDELITY TRADE-OFF (documented, not silently approximated):
            // `.ultraThinMaterial` is a system vibrancy/blur material, not
            // a literal 14pt-radius Gaussian blur of the layer behind this
            // bar — SwiftUI exposes no arbitrary-radius backdrop-blur
            // modifier for a plain overlay view (a `UIVisualEffectView`
            // representable would have the same limitation: UIKit's own
            // blur styles are named intensities, not a `px` radius either).
            // The shipped, pre-redesign `TitheTabBar`-equivalent bar in
            // `TitheTabsTheme.swift` (`makeTabBarAppearance()`) hits this
            // identical wall and documents it the same way: "the exact
            // blur radius — `.systemChromeMaterial` is UIKit's, not 14px."
            // `.ultraThinMaterial` is chosen as the closest system
            // intensity to a thin 14pt blur (over `.thinMaterial`/
            // `.regularMaterial`, both visibly heavier in a side-by-side
            // simulator check this round). The tint is layered OVER the
            // material below, matching the source's own recipe order
            // (blur first, translucent color second) rather than
            // replacing it.
            //
            // Reduce Transparency falls back to an opaque fill — no
            // material, no translucency — so a member who has that setting
            // on never gets scrolled content swimming through the bar.
            if reduceTransparency {
                Metrics.standardBackgroundBase(for: surface)
            } else {
                ZStack {
                    Rectangle().fill(.ultraThinMaterial)
                    Metrics.standardBackgroundBase(for: surface)
                        .opacity(Metrics.standardBackgroundOpacity(for: surface))
                }
            }
        }
    }

    @ViewBuilder
    private func tabItem(_ tab: Tab) -> some View {
        let isActive = tab == active
        VStack(spacing: Metrics.iconLabelGap(for: style)) {
            icon(for: tab, isActive: isActive)
            label(for: tab, isActive: isActive)
        }
        // A11y-corpus round, 2026-09-07. The bar carried NO accessibility
        // semantics at all: VoiceOver read five loose glyph/label pairs with no
        // grouping, no name and no selected state, on every tab-shell node.
        // `Tithe Tabs.dc.html:784/788/792/796/800` draws each item as a
        // `<button aria-label="…">`, so each is grouped and named here, and the
        // active one carries `.isSelected` for the source's own active tint.
        //
        // NOT `.isButton`, deliberately. This bar takes no action closure — it
        // renders `active` and nothing else — and a trait that promises an
        // activation the control does not have is exactly the defect
        // `TitheHoldButton`'s own dated correction records. When the bar is
        // wired to real navigation, add the trait in the same commit.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(tab.accessibilityLabel)
        .accessibilityAddTraits(isActive ? [.isSelected] : [])
    }

    @ViewBuilder
    private func icon(for tab: Tab, isActive: Bool) -> some View {
        if style == .standard, tab == .home {
            Image("TitheIcon")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(height: Metrics.iconSize(for: style))
                .foregroundStyle(TitheColors.statementInk.opacity(isActive ? TitheOpacity.full : Metrics.standardInactiveOpacity(for: surface)))
        } else if style == .standard {
            // 2026-09-03 (scoped fix, `fix5-wraps-glyphs-report.md`): `Tithe
            // Tabs.dc.html:789-801` — the `.standard` style's own ground
            // truth — draws these four tabs as hand-authored 23×23 stroke
            // SVGs, not SF Symbols. `TitheTabGlyph.swift` ports each path
            // point-for-point; see that file's own header for why
            // `.commitFlow` (a different, simpler path set at a different
            // scale, `Tithe Commit Flow.dc.html:467-473`) is unchanged.
            standardGlyph(for: tab)
                .stroke(style: StrokeStyle(lineWidth: Metrics.glyphStrokeWidth, lineCap: .round, lineJoin: .round))
                .frame(width: Metrics.iconSize(for: style), height: Metrics.iconSize(for: style))
                .foregroundStyle(TitheColors.statementInk.opacity(isActive ? TitheOpacity.full : Metrics.standardInactiveOpacity(for: surface)))
        } else {
            Image(systemName: tab.systemImage)
                .font(.system(size: Metrics.iconSize(for: style), weight: .light))
                .foregroundStyle(TitheColors.statementInk.opacity(isActive ? TitheOpacity.full : inactiveOpacity))
        }
    }

    /// `AnyShape` (iOS 17+, this project's deployment floor per `CLAUDE.md`) type-erases
    /// across the four distinct `TitheTabGlyph` shape types so this can return `some View`
    /// via `.stroke(...)` below without a per-tab `@ViewBuilder` branch explosion. `.home`
    /// is unreachable here — `icon(for:isActive:)` routes it to the Tithe mask above — the
    /// case exists only so the switch stays exhaustive.
    private func standardGlyph(for tab: Tab) -> AnyShape {
        switch tab {
        case .home: AnyShape(TitheTabGlyph.Schedule()) // unreachable, see doc comment
        case .schedule: AnyShape(TitheTabGlyph.Schedule())
        case .clarity: AnyShape(TitheTabGlyph.Clarity())
        case .community: AnyShape(TitheTabGlyph.Community())
        case .settings: AnyShape(TitheTabGlyph.Settings())
        }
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
            // Sentence case, NOT `TitheMicroLabel` — see this file's own
            // header comment for why. `Metrics.standardLabelTracking` below
            // is this session's own measured constant (0.16em x 12pt), not
            // the pre-redesign `TitheTypography.Tracking.tabLabel` (0.06em),
            // which is a different, stale value against this prototype.
            Text(tab.label)
                .font(Metrics.standardLabelFont)
                .tracking(Metrics.standardLabelTracking)
                // 2026-09-03 (Phase 7 Task 0d). `lineheight-round-report.md`
                // §"NOT applied" left this site boxless because 02-TOKENS §3
                // has no 12pt Medium tab-label row, and attributed ~1.2pt of
                // `fix6-geometry-report.md` §Mechanism 3's residual glyph/label
                // offset to the omission. §3 still has no row — reported — but
                // `Tithe Tabs.dc.html:786` (and `:790`/`:794`/`:798`/`:802`)
                // draws every one of these labels at
                // `font-size:12px;line-height:1.2`. Placement: BEFORE
                // `.fixedSize()` so the box shapes the text, and the label
                // sits inside the bar's own fixed 86pt height, which dominates
                // it — the same ordering rule the line-height round's
                // mid-round catch established.
                .titheLineBox(.tabLabel)
                .foregroundStyle(TitheColors.statementInk.opacity(isActive ? TitheOpacity.full : Metrics.standardInactiveOpacity(for: surface)))
                .lineLimit(1)
                .minimumScaleFactor(Metrics.labelMinimumScaleFactor)
                .fixedSize(horizontal: dynamicTypeSize <= Metrics.labelFixedSizeCeiling, vertical: true)
        }
    }

    private var inactiveOpacity: Double {
        style == .standard ? Metrics.standardInactiveOpacity(for: surface) : TitheOpacity.disabled
    }

    enum Metrics {
        static func height(for style: Style) -> CGFloat {
            style == .standard ? 86 : 80
        }
        static func paddingTop(for style: Style) -> CGFloat {
            style == .standard ? 10 : 13
        }
        static func iconLabelGap(for style: Style) -> CGFloat {
            style == .standard ? 5 : 6
        }
        static let paddingHorizontal: CGFloat = 6
        /// H-3(i) (whole-branch review, 2026-09-07). Both label sites carried a
        /// bare `.fixedSize()`, which makes a `Text` ignore the width it is
        /// offered. At Dynamic Type XL the five labels grew past their 78pt
        /// slots and collided — measured on `homeIdle-XL.png`:
        /// `COMMUNITY` and `SETTINGS` touched, and `SETTINGS` ran to the right
        /// edge of the frame.
        ///
        /// MEASURED FIRST, on `reference/homeIdle.png` at 2x, the reference's
        /// own tab-label ink boxes and the build's, in points:
        ///
        ///     tab         reference        build          slot centre
        ///     Home        37.00 @ 42.75    37.00 @ 42.67   45
        ///     Schedule    64.50 @ 119.00   64.33 @ 118.67  123
        ///     Clarity     50.50 @ 195.00   51.00 @ 195.00  201
        ///     Community   83.00 @ 275.75   82.67 @ 275.83  279
        ///     Settings    61.00 @ 356.25   61.67 @ 356.67  357
        ///
        /// That measurement is what rules out the obvious fix. The slot is
        /// `(402 - 2 x 6) / 5 = 78pt`, and **the reference's own `Community`
        /// label is 83pt** — it already overflows its slot by 5pt at the
        /// default size, by design. So `lineLimit(1)` plus a
        /// `minimumScaleFactor` against the slot would shrink `Community` at
        /// the DEFAULT size and move the 402pt rendering, which is not
        /// allowed.
        ///
        /// The fix therefore makes `fixedSize` CONDITIONAL. At or below
        /// `.large` (the default) the modifier is exactly what it was —
        /// `.fixedSize(horizontal: true, vertical: true)` is what a bare
        /// `.fixedSize()` means — so the default rendering is unchanged by
        /// construction, not by a measurement that happened to come out even.
        /// Above `.large` the label accepts its 78pt slot and shrinks into it.
        static let labelFixedSizeCeiling: DynamicTypeSize = .large
        /// Chosen against the measurement, not by taste. One step up (XL) needs
        /// `78 / 92.8 = 0.84` for `Community`; anything at or below that clears
        /// the collision `05-VISUAL-VERIFICATION §5` actually forbids. At AX5
        /// the label would need `~0.30` to fit, which would draw the tab bar at
        /// an unreadable 3pt, so the ramp stops here and AX5 truncates inside
        /// its own slot instead — no collision, nothing off the frame edge.
        static let labelMinimumScaleFactor: CGFloat = 0.6
        /// 2026-09-03 fix6 geometry round — the per-item `padding:6px 0 0`
        /// every `.standard` tab `<button>` carries in `Tithe Tabs.dc.html:
        /// 784-801`, on top of the bar's own `padding:10px 6px 0` (`:783`).
        /// It was absent, so every glyph and label in the bar sat 6pt high.
        /// `.commitFlow`'s own buttons (`Tithe Commit Flow.dc.html:125-133`)
        /// carry no such padding, so that style stays at 0 and is unchanged
        /// by this fix.
        static func itemPaddingTop(for style: Style) -> CGFloat {
            style == .standard ? 6 : 0
        }
        /// 2026-09-03 fix6 geometry round — DATED CORRECTION to the comment
        /// that stood here, which shared one 18pt icon box across both
        /// styles as an SF-Symbol visual-weight nudge and noted, without
        /// acting on it, that "the source's own icon box is ... ~23-28pt for
        /// `.standard`". That nudge is a real, defensible call for an SF
        /// Symbol standing in for a hand-drawn glyph, but it stopped being
        /// applicable to `.standard` the moment `fix5` replaced those
        /// symbols with `TitheTabGlyph`'s point-for-point ports of the
        /// source's own 1.5pt-stroke paths: a vector path traced from the
        /// prototype needs the prototype's box, not a substitute's nudge.
        ///
        /// `Tithe Tabs.dc.html:789/793/797/801` draw those four glyphs as
        /// `<svg width="23" height="23" viewBox="0 0 24 24">`, and `:785`
        /// draws the Home mask in a `width:28px;height:23px` box — 23pt tall
        /// in every case, not 18. Measured on `reference/homeActive.png`
        /// (804x1750px @2x) vs `build/shots/homeActive.png` (1206x2622px
        /// @3x): the gap from the glyph's top ink row to the label's top ink
        /// row was 27.50pt in the reference and 22.30pt in the build — a
        /// 5.20pt shortfall, exactly this 23 - 18.
        ///
        /// `.commitFlow` keeps 18 and its own documented nudge: its icons
        /// are still the SF Symbol substitutes (`Tithe Commit Flow.dc.html:
        /// 467-473` is a different path set at 20x20 and was deliberately
        /// not ported), and `homeIdle`/`homeSoon`/`homeReclaimed` are the
        /// three Home screens already at or near threshold with them.
        static func iconSize(for style: Style) -> CGFloat {
            style == .standard ? 23 : 18
        }
        /// `Tithe Tabs.dc.html:789-801`'s own `stroke-width="1.5"` on every `.standard`
        /// tab glyph (`TitheTabGlyph.swift`'s shapes) — unrelated to `iconSize`'s own
        /// SF-Symbol visual-weight nudge above, which does not apply to these vector paths.
        static let glyphStrokeWidth: CGFloat = 1.5
        static let indicatorWidth: CGFloat = 140
        static let indicatorHeight: CGFloat = 5
        static let indicatorRadius: CGFloat = 3
        static let indicatorBottom: CGFloat = 9
        static let hairlineWidth: CGFloat = 1
        /// `.home` — `rgba(24,17,14,0.86)` (`Tithe Tabs.dc.html:1275`), the
        /// base `TitheDark.tabBarStandard` already carries.
        /// `.tab` — `t.tabBarBg` = `rgba(26,18,17,0.94)` (`:1021`), i.e. the
        /// espresso page ground itself at 0.94, which is why it resolves to
        /// `TitheDark.ground` rather than a new hex.
        static func standardBackgroundBase(for surface: Surface) -> Color {
            switch surface {
            case .home: return TitheDark.tabBarStandard
            case .tab: return TitheDark.ground
            }
        }
        static func standardBackgroundOpacity(for surface: Surface) -> Double {
            switch surface {
            case .home: return 0.86
            case .tab: return 0.94
            }
        }
        /// `.home` — `rgba(245,241,234,0.14)` (`Tithe Tabs.dc.html:1276`).
        /// `.tab` — was `t.hairline` = `rgba(245,241,234,0.15)` (`:1023`); the handoff
        /// has no hairlines (D1, 2026-09-29), so it is zero, as `TitheTabsTheme.hairline`.
        static func hairlineOpacity(for surface: Surface) -> Double {
            switch surface {
            case .home: return TitheOpacity.hairline
            case .tab: return 0
            }
        }
        /// `.home` — `rgba(245,241,234,0.70)` (`Tithe Tabs.dc.html:1207`),
        /// reused directly rather than through `TitheMicroLabel.Tone
        /// .strongDark` since the icon here is a plain `Image`, not a
        /// `TitheMicroLabel`. Same numeric value, same measured source.
        /// `.tab` — `t.tabIdle` = `rgba(245,241,234,0.66)` (`:1022`).
        static func standardInactiveOpacity(for surface: Surface) -> Double {
            switch surface {
            case .home: return TitheOpacity.strong
            case .tab: return TitheOpacity.soft
            }
        }
        /// `.commitFlow` keeps its own `rgba(245,241,234,0.3)`. On `.standard`,
        /// `Tithe Tabs.dc.html:1277` gives the indicator `rgba(245,241,234,
        /// 0.42)` on Home and `t.homeBarBg` = `rgba(245,241,234,0.36)` (`:1026`)
        /// on the other four tabs.
        ///
        /// REPORTED, NOT CHANGED: `.standard` + `.home` stays at 0.30 rather
        /// than taking the 0.42 above, because moving it re-diffs all seven
        /// standard-variant Home screens and this round's charter is the nine
        /// Phase 8 nodes. See `Surface`'s own doc comment.
        static func indicatorOpacity(for style: Style, surface: Surface) -> Double {
            guard style == .standard, surface == .tab else { return TitheOpacity.medium }
            return 0.36
        }
        /// 0.16em x 12pt, measured from `Tithe Tabs.dc.html`'s own tab
        /// label span (`letter-spacing:0.16em`) — see this file's header
        /// comment for why this is a new constant, not the pre-redesign
        /// `TitheTypography.Tracking.tabLabel` (0.06em).
        static let standardLabelTracking: CGFloat = 0.16 * 12
        /// Medium 12pt, sentence case — `Tithe Tabs.dc.html`'s own tab
        /// label span (`font-weight:500;font-size:12px`, no `text-
        /// transform`). Reuses the existing pre-redesign
        /// `TitheTypography.tabLabel` FONT (same 12pt/Medium role) but
        /// overrides its tracking here via `standardLabelTracking` above,
        /// rather than touching that token's own registered
        /// `Tracking.tabLabel` (0.06em) and its other call sites.
        static let standardLabelFont = TitheTypography.tabLabel
    }
}

#Preview("Commit Flow") {
    TitheTabBar(active: .home)
}

#Preview("Standard") {
    TitheTabBar(active: .home, style: .standard)
}
