import SwiftUI

// MARK: - RedesignClarityScreen (`clarNormal` / `clarEmpty` / `clarUnread`)
//
// Redesign Phase 8 (`_claude_code/screens/08-other-tabs.md`, the Clarity
// section). Ground truth `Tithe Tabs.dc.html:432-668` — its `isClarity` block.
//
// TWO REPORTED DIVERGENCES between `08-other-tabs.md`'s prose and the markup,
// both resolved on the markup per 07-DECISIONS §1, neither resolved in the
// Swift:
//
//  1. The doc describes a `#241A18` header panel 291pt tall with a micro label
//     "RECLAIMED SINCE MARCH", a Bold 54 "312h 40m", and a SIX-MONTH bar row
//     with a blank track for a monthless month. The markup draws none of it.
//     `:494-524` is a 22pt-radius card holding two lens chips, a Bold 38
//     figure with a caption beside it, and a SEVEN-DAY bar row (`recBars`,
//     `:1455-1460`, `'SMTWTFS'`). `reference/clarNormal.png` shows the
//     markup's version. The doc's "month with no data is a blank track, not a
//     zero bar" survives in spirit: `:1456` gives a zero-height bar
//     `fill: t.trackBg` and a 4pt floor, i.e. a track, not a bar.
//  2. The doc says the standard track appears "when the lens is Time and the
//     scope is Month". `:1462` agrees (`showStandard: lens === 'time' &&
//     scope === 'month'`) — and the component's initial `scope` is `'all'`
//     (`:1103`), so the track is ABSENT on `clarNormal`'s capture. That is the
//     acceptance line satisfied, not skipped.
//
// The scroll container is `:433` — `padding:30px 30px 180px`. This screen
// renders it as a static column clipped to the content region, which is what a
// screenshot of an unscrolled surface is; the 180pt bottom inset is carried so
// the column's own length matches the source's.
//
// BOUNDARY: router-only visual. Lens and scope are fixed at the component's
// own initial state; nothing reads a live record.
struct RedesignClarityScreen: View {

    enum State: String {
        case normal, empty, unreadable
    }

    let state: State

    /// `Tithe Tabs.dc.html:1462` — `showStandard: lens === 'time' && scope ===
    /// 'month'`. `:1103-1104`'s initial state is `lens: 'time'`, `scope: 'all'`,
    /// so this is FALSE on `clarNormal`'s capture. Pure, so the acceptance line
    /// is pinned on the derivation rather than on a rendered tree.
    static func showsStandardTrack(lens: String, scope: String) -> Bool {
        lens == "Time" && scope == "August"
    }
    static var showsStandardTrack: Bool {
        showsStandardTrack(lens: Copy.activeLens, scope: Copy.activeScope)
    }

    /// `Tithe Prototype.dc.html:820` — every `clar*` node is the clarity tab.
    static let activeTab: TitheTabBar.Tab = .clarity

    var body: some View {
        TitheTabSurface(activeTab: Self.activeTab) {
            switch state {
            case .normal:
                record
            case .empty:
                TitheDegradedBlock(
                    headline: Copy.emptyHeadline,
                    sub: Copy.emptySub,
                    action: .filled(Copy.emptyCta)
                )
            case .unreadable:
                TitheDegradedBlock(
                    headline: Copy.unreadableHeadline,
                    sub: Copy.unreadableSub,
                    action: .outline(Copy.unreadableCta),
                    anchor: .lowTop
                )
            }
        }
    }

    // MARK: - The record column (`:479-637`, the `clarityReady` branch)

    private var record: some View {
        VStack(alignment: .leading, spacing: 0) {
            subTabs
            Spacer().frame(height: Metrics.subTabsGap)
            scopes
            Spacer().frame(height: Metrics.scopesGap)
            lensCard
            Spacer().frame(height: Metrics.sectionGap)
            whereItWent
            Spacer().frame(height: Metrics.statsGap)
            statTiles
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.top, Metrics.columnTop)
        .padding(.horizontal, Metrics.gutter)
    }

    /// `:481-485` — "The record" / "Days", Bold 22 / 1.24 / −0.02em, the
    /// active one at full ink and the other at `inkFaintest`.
    private var subTabs: some View {
        HStack(spacing: Metrics.subTabGap) {
            ForEach(Copy.subTabs, id: \.self) { name in
                Text(name)
                    .font(TitheTypography.blockTitle)
                    .tracking(TitheTypography.RedesignTracking.blockTitle)
                    .foregroundStyle(name == Copy.activeSubTab ? TitheColors.statementInk : TitheDark.ink62)
                    .titheLineBox(.blockTitle)
            }
        }
    }

    /// `:488-492` — AUGUST / ALL TIME. Neue Haas Medium 11 / 0.22em (`:490`
    /// names no family), NOT Futura; the lens chips two rows below it ARE
    /// Futura, and the reference shows both faces. `:1103`'s initial `scope`
    /// is `'all'`, so ALL TIME is the active one.
    private var scopes: some View {
        HStack(spacing: Metrics.subTabGap) {
            ForEach(Copy.scopes, id: \.self) { name in
                TitheMicroLabel(name, variant: .surfaceEyebrow,
                                tone: name == Copy.activeScope ? .flat : .surfaceFaintest,
                                ink: TitheColors.statementInk)
            }
        }
    }

    /// `:494-524` — the 22pt-radius card.
    private var lensCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Metrics.lensGap) {
                ForEach(Copy.lenses, id: \.self) { name in
                    let isOn = name == Copy.activeLens
                    // FUTURA, explicitly: `:497` names
                    // `font-family:'Futura Cyrillic'` on this chip.
                    TitheMicroLabel(name, tone: isOn ? .flat : .strongDark,
                                    ink: isOn ? TitheDark.ground : TitheColors.statementInk)
                        .padding(.vertical, Metrics.lensPadV)
                        .padding(.horizontal, Metrics.lensPadH)
                        .background(
                            Capsule().fill(isOn ? TitheColors.statementInk : TitheDark.segTrack)
                        )
                }
            }

            Spacer().frame(height: Metrics.lensToFigureGap)

            HStack(alignment: .lastTextBaseline, spacing: Metrics.figureGap) {
                Text(Copy.figure)
                    .font(TitheTypography.statementHeadline)
                    .tracking(TitheTypography.RedesignTracking.statementHeadline)
                    .monospacedDigit()
                    .lineLimit(1)
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.statementHeadline)
                Text(Copy.figureCaption)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheDark.ink62)
                    .titheLineBox(.subtitleSmall)
            }

            Spacer().frame(height: Metrics.figureToBarsGap)

            barRow
            if Self.showsStandardTrack { standardTrack }
        }
        .padding(Metrics.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Metrics.cardRadius)
                .fill(TitheDark.tile)
        )
    }

    /// `:506-513` — `height:104px; align-items:flex-end`, 14pt-wide bars with
    /// a 7pt radius, each over a Futura 11 / 0.22em day letter (`:510` names
    /// the face). A zero day is a 4pt TRACK, not a zero bar — the acceptance
    /// line's own rule, in the source's own `Math.max(h, 4)` and its
    /// `fill: h ? accent : trackBg`.
    private var barRow: some View {
        HStack(alignment: .bottom, spacing: Metrics.barGap) {
            ForEach(Array(Fixture.bars.enumerated()), id: \.offset) { _, bar in
                VStack(spacing: Metrics.barLabelGap) {
                    Spacer(minLength: 0)
                    Capsule()
                        .fill(bar.height > 0 ? TitheDark.blue : TitheDark.track)
                        .frame(width: Metrics.barWidth, height: max(bar.height, Metrics.barMinHeight))
                    TitheMicroLabel(bar.day, tone: .surfaceFaintest, ink: TitheColors.statementInk)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: Metrics.barRowHeight, alignment: .bottom)
    }

    /// `:514-523` — a 6pt track at `standardPct` with `standardLabel` on the
    /// left and the value on the right. Rendered only under Time + Month; on
    /// `clarNormal` the scope is All time, so it is absent.
    @ViewBuilder
    private var standardTrack: some View {
        Spacer().frame(height: Metrics.standardGap)
        VStack(alignment: .leading, spacing: Metrics.standardRowGap) {
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(TitheDark.track)
                    Capsule().fill(TitheDark.blue)
                        .frame(width: proxy.size.width * Fixture.standardFraction)
                }
            }
            .frame(height: Metrics.standardTrackHeight)
            HStack(spacing: 0) {
                Text(Copy.standardLabel)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheDark.ink62)
                    .titheLineBox(.subtitleSmall)
                Spacer(minLength: 0)
                Text(Copy.standardPct)
                    .font(TitheTypography.subtitleSmall)
                    .monospacedDigit()
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.subtitleSmall)
            }
        }
    }

    /// `:526-540` — the eyebrow, then Future / Fitness / Philanthropy in that
    /// order and never another, each a label/value row over an 8pt track.
    private var whereItWent: some View {
        VStack(alignment: .leading, spacing: 0) {
            TitheMicroLabel(Copy.whereItWent, variant: .surfaceEyebrow, tone: .strongDark,
                            ink: TitheColors.statementInk)
            Spacer().frame(height: Metrics.whereHeadGap)
            VStack(alignment: .leading, spacing: Metrics.splitGap) {
                ForEach(Fixture.splits, id: \.label) { split in
                    VStack(alignment: .leading, spacing: Metrics.splitRowGap) {
                        HStack(alignment: .lastTextBaseline, spacing: 0) {
                            Text(split.label)
                                .font(Metrics.mediumBody)
                                .foregroundStyle(TitheColors.statementInk)
                                .titheLineBox(.bodySmall)
                            Spacer(minLength: 0)
                            Text(split.value)
                                .font(TitheTypography.bodySmall)
                                .foregroundStyle(TitheDark.ink70)
                                .titheLineBox(.bodySmall)
                        }
                        GeometryReader { proxy in
                            ZStack(alignment: .leading) {
                                Capsule().fill(TitheDark.track)
                                Capsule().fill(split.fill)
                                    .frame(width: proxy.size.width * split.fraction)
                            }
                        }
                        .frame(height: Metrics.trackHeight)
                    }
                }
            }
        }
    }

    /// `:542-549` — two 18pt-radius tiles with a 1pt hairline border.
    private var statTiles: some View {
        HStack(spacing: Metrics.tileGap) {
            ForEach(Fixture.stats, id: \.label) { stat in
                VStack(alignment: .leading, spacing: Metrics.tileTextGap) {
                    Text(stat.value)
                        .font(Metrics.boldTile)
                        .tracking(Metrics.boldTileTracking)
                        .foregroundStyle(TitheColors.statementInk)
                        .titheLineBox(.statTile)
                    Text(stat.label)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheDark.ink70)
                        .titheLineBox(.subtitleSmall)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, Metrics.tilePadV)
                .padding(.horizontal, Metrics.tilePadH)
                .background(
                    RoundedRectangle(cornerRadius: Metrics.tileRadius)
                        .fill(TitheDark.tile)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Metrics.tileRadius)
                        .strokeBorder(TitheDark.hairline, lineWidth: Metrics.hairlineWidth)
                )
            }
        }
    }

    // MARK: - Copy (verbatim — `Tithe Tabs.dc.html`)

    enum Copy {
        /// `:1433` — the two sub-tabs, `record` active by initial state (`:1105`).
        static let subTabs = ["The record", "Days"]
        static let activeSubTab = "The record"
        /// `:1483` — the two scopes; `:1103`'s initial `scope` is `'all'`.
        static let scopes = ["August", "All time"]
        static let activeScope = "All time"
        /// `:1442` — the two lenses; `:1104`'s initial `lens` is `'time'`.
        static let lenses = ["Time", "Sessions"]
        static let activeLens = "Time"
        /// `:1447-1453` — Time lens at the all-time scope.
        static let figure = "186h 40m"
        static let figureCaption = "reclaimed all time"
        static let whereItWent = "Where it went"
        /// `:1463-1464` — the standard track's own label and value.
        static let standardLabel = "of your 50h standard"
        static let standardPct = "84%"

        static let emptyHeadline = "Your first session starts the record."
        static let emptySub = "What you reclaim, and where it goes, will show here."
        static let emptyCta = "Start reclaiming"

        static let unreadableHeadline = "We can't read your Tithe history right now."
        static let unreadableSub = "Nothing is lost. It just can't be shown yet."
        static let unreadableCta = "Try again"
    }

    // MARK: - Fixture (the prototype's own `recBars` / `splits` / `subStats`)

    enum Fixture {
        struct Bar {
            let height: CGFloat
            let day: String
        }

        /// `:1455-1460` — the Time lens's own seven heights over `'SMTWTFS'`.
        static let bars: [Bar] = zip([26, 0, 54, 38, 0, 88, 62], Array("SMTWTFS")).map {
            Bar(height: CGFloat($0.0), day: String($0.1))
        }

        struct Split {
            let label: String
            let value: String
            let fraction: CGFloat
            let fill: Color
        }

        /// `:1489-1493` — the all-time scope's own three rows, in the
        /// Future -> Fitness -> Philanthropy order the brand law fixes.
        /// `fill` is `accent` / `A(inkBase, 0.62)` / `A(inkBase, 0.30)`.
        static let splits: [Split] = [
            .init(label: "Future", value: "54h", fraction: 0.43, fill: TitheDark.blue),
            .init(label: "Fitness", value: "41h", fraction: 0.33, fill: TitheDark.ink62),
            .init(label: "Philanthropy", value: "31h", fraction: 0.24, fill: TitheDark.plainRail),
        ]

        struct Stat {
            let value: String
            let label: String
        }

        /// `:1463`'s `standardPct: '84%'` as a fraction.
        static let standardFraction: CGFloat = 0.84

        /// `:1544-1547`.
        static let stats: [Stat] = [
            .init(value: "6h 10m", label: "redirected this week"),
            .init(value: "112h 40m", label: "reclaimed all time"),
        ]
    }

    enum Metrics {
        /// `:433` — `padding:30px 30px 180px`.
        static let columnTop: CGFloat = 30
        static let gutter: CGFloat = 30
        static let subTabGap: CGFloat = 20
        static let subTabsGap: CGFloat = 24
        static let scopesGap: CGFloat = 28
        // Lens card (`:494-524`)
        static let cardRadius: CGFloat = 22
        static let cardPadding: CGFloat = 20
        static let lensGap: CGFloat = 6
        static let lensPadV: CGFloat = 8
        static let lensPadH: CGFloat = 14
        static let lensToFigureGap: CGFloat = 24
        static let figureGap: CGFloat = 10
        static let figureToBarsGap: CGFloat = 18
        // Bar row (`:506-512`)
        static let barRowHeight: CGFloat = 104
        static let barGap: CGFloat = 4
        static let barWidth: CGFloat = 14
        static let barLabelGap: CGFloat = 8
        /// `Math.max(h, 4)` — a monthless day is a 4pt track, never a zero bar.
        static let barMinHeight: CGFloat = 4
        /// `:515-517` — a 22pt spacer, then an 8pt column over a 6pt track.
        static let standardGap: CGFloat = 22
        static let standardRowGap: CGFloat = 8
        static let standardTrackHeight: CGFloat = 6
        // Where it went (`:525-540`)
        static let sectionGap: CGFloat = 44
        static let whereHeadGap: CGFloat = 18
        static let splitGap: CGFloat = 18
        static let splitRowGap: CGFloat = 9
        static let trackHeight: CGFloat = 8
        // Stat tiles (`:541-548`)
        static let statsGap: CGFloat = 34
        static let tileGap: CGFloat = 10
        static let tileRadius: CGFloat = 18
        static let tilePadV: CGFloat = 18
        static let tilePadH: CGFloat = 16
        static let tileTextGap: CGFloat = 6
        static let hairlineWidth: CGFloat = 1

        /// Medium 16 / 1.45 (`:532`) — see `RedesignScheduleScreen.Metrics
        /// .mediumBody` for the same reported §3 table gap.
        static let mediumBody = Font.custom(TitheTypography.Face.medium, size: 16, relativeTo: .subheadline)
        /// Bold 28 / 1.16 / −0.026em (`:545`). 02-TOKENS §3's nearest rung is
        /// `priceFigure` at 26; 28 is a reported table gap, so the font is
        /// inline through §3's own escape hatch and the box is named.
        static let boldTile = Font.custom(TitheTypography.Face.bold, size: 28, relativeTo: .title)
        static let boldTileTracking: CGFloat = -0.728 // 28 × -0.026
    }
}

#Preview("clarNormal") { RedesignClarityScreen(state: .normal) }
#Preview("clarEmpty") { RedesignClarityScreen(state: .empty) }
#Preview("clarUnread") { RedesignClarityScreen(state: .unreadable) }
