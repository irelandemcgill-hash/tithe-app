import SwiftUI

// MARK: - RedesignProfileScreen (`profile`)
//
// Redesign Phase 10 (`_claude_code/screens/10-settings.md`, whose own first
// line hands this node off: "`profile` is the tab root and lives in the tabs
// component (see `08-other-tabs.md` for the tab bar and the profile root)").
// Ground truth is therefore `Tithe Tabs.dc.html:707-780`, the `isProfile`
// branch — NOT the Settings sheet's shell, which the five sub-screens use.
// `Flow - Settings.dc.html:63` imports it as `Tithe Prototype` node `profile`,
// and `Tithe Prototype.dc.html:573` routes that node to `Tithe Tabs`
// (`:820` sets `tabsTab: 'profile'`, `:1299` sets `fitnessStanding: 'carried'`).
//
// SURFACE: `TitheTabSurface` — the same frame Schedule / Clarity / Community
// already render into (`:55`'s `top:62px … bottom:86px` region, the standard
// tab bar as an overlay). Settings is the active tab.
//
// PHOTO TIER: `profile` is on `tools/photo-screens.json`, so FD-11 holds it to
// 4.5%, not 2.5%. It draws exactly one photograph — the 60pt avatar at `:711`,
// `assets/img/journaling-blue-sofa.png`, which is already registered in this
// repo as `communityJournaling-default` (`CommunityScreen.swift:236` draws the
// same source file for Theo's feed card). Reused rather than re-imported: one
// source image, one imageset.
//
// SCROLLING: `:709` is `overflow:auto` and the content is taller than the
// region, so the reference shows the column's TOP with the "Settings" section
// running under the tab bar. Built as a plain top-anchored column inside the
// clipping surface — the same treatment `RedesignCommunityScreen` uses for its
// own overflowing feed — rather than a `ScrollView`, so the captured frame is
// deterministic and the diff measures layout instead of scroll position.
//
// BOUNDARY: router-only visual. No service, no engine, no money path. Every
// row's tap is a local closure the fixture supplies; nothing here unlinks,
// exports, signs out or settles anything.
struct RedesignProfileScreen: View {

    /// `Tithe Prototype.dc.html:1299` — `case 'profile': return
    /// { fitnessStanding: 'carried' }`, and `Tithe Tabs.dc.html:1391` gates the
    /// Open section on `['carried','alert'].includes(fitnessStanding)`. So the
    /// balance row IS shown on this node, and `08-other-tabs.md`'s own
    /// acceptance line ("Profile hides the Fitness balance row when nothing is
    /// carried") is the other half of the same switch.
    var showsBalance: Bool = true
    var settleAction: () -> Void = {}
    var rowAction: (String) -> Void = { _ in }
    var signOutAction: () -> Void = {}

    /// `Tithe Tabs.dc.html:820` (`node === 'profile' ? 'profile' : …`).
    static let activeTab: TitheTabBar.Tab = .settings

    var body: some View {
        TitheTabSurface(activeTab: Self.activeTab) {
            VStack(alignment: .leading, spacing: 0) {
                header
                Spacer().frame(height: Metrics.sectionGap)
                futureCard
                Spacer().frame(height: Metrics.sectionGap)

                sectionLabel(Copy.connectedLabel)
                Spacer().frame(height: Metrics.labelToRows)
                VStack(spacing: Metrics.rowGap) {
                    ForEach(Fixture.connections, id: \.name) { connection in
                        connectionRow(connection)
                    }
                }

                if showsBalance {
                    // `:733` and `:745` are `height:24px`, not the 26 above —
                    // the two gaps around the future card are the only 26s.
                    Spacer().frame(height: Metrics.laterSectionGap)
                    sectionLabel(Copy.openLabel)
                    Spacer().frame(height: Metrics.labelToRows)
                    balanceRow
                }

                Spacer().frame(height: Metrics.laterSectionGap)
                sectionLabel(Copy.settingsLabel)
                Spacer().frame(height: Metrics.labelToRows)
                VStack(spacing: Metrics.rowGap) {
                    ForEach(Fixture.settingsRows, id: \.name) { row in
                        settingsRow(row)
                    }
                }

                // BELOW THE CAPTURED FRAME, and built anyway. The content
                // region is 726pt and the column runs past 880; the reference
                // stops inside the Settings list. These two sections are what
                // `:761-778` draws next, and leaving them out would make the
                // screen a crop of itself rather than the screen.
                Spacer().frame(height: Metrics.laterSectionGap)
                sectionLabel(Copy.yourDataLabel)
                Spacer().frame(height: Metrics.labelToRows)
                VStack(spacing: Metrics.rowGap) {
                    ForEach(Fixture.dataRows, id: \.name) { row in
                        dataRow(row)
                    }
                    exportOrDeleteRow
                }
                Spacer().frame(height: Metrics.signOutGap)
                // `:777` — `border:1px solid {{ hairline }}`, which `:1023`
                // resolves to `rgba(245,241,234,0.15)`. That IS 02-TOKENS §5's
                // own outline-on-dark alpha, so this pill takes no
                // `borderAlpha:` override (Phase 10 Task 0(b)); its INK is
                // `inkSoft` (0.80), which `.outlineDark` does not carry —
                // reported below.
                TithePillButton(Copy.signOut, style: .outlineDark, action: signOutAction)

            }
            // THE COLUMN IS TALLER THAN ITS REGION, AND MUST BE ALLOWED TO BE.
            // `:709` is `overflow:auto` over a 726pt region and the content runs
            // to ~880pt. Without `.fixedSize(vertical:)` SwiftUI treats the
            // over-height column as a compression problem and squeezes whatever
            // is flexible: measured, the Fitness-balance row (the one row with
            // `min-height` rather than a fixed height) came out **56pt against
            // the reference's 65**, and everything below it rode 9pt high.
            // `.fixedSize` makes the column take its ideal height; the surface's
            // own `.clipped()` then cuts it, which is what `overflow` does.
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .padding(.horizontal, Metrics.gutter)
            .padding(.top, Metrics.columnTop)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    // MARK: - Header — avatar, name, meta (`:710-717`)

    private var header: some View {
        HStack(alignment: .center, spacing: Metrics.headerGap) {
            Image(Metrics.avatarAsset)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: Metrics.avatarSize, height: Metrics.avatarSize)
                .clipShape(Circle())
                // `:710`'s own `background:{{ trackBg }}` behind the image —
                // visible only while the asset is absent, kept because the
                // markup draws it.
                .background(Circle().fill(TitheDark.track))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                Text(Fixture.name)
                    .font(TitheTypography.blockTitle)
                    .tracking(TitheTypography.RedesignTracking.blockTitle)
                    .foregroundStyle(TitheDark.ink)
                    .titheLineBox(.blockTitle)
                // `:715`'s `margin-top:4px` — a MARGIN, not a column gap: the
                // column itself declares none.
                Spacer().frame(height: Metrics.nameToMeta)
                Text(Fixture.meta)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheDark.ink70)
                    .titheLineBox(.subtitleSmall)
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: - "Your Future" card (`:719-722`)

    private var futureCard: some View {
        VStack(alignment: .leading, spacing: Metrics.futureCardGap) {
            TitheMicroLabel(Copy.futureKicker, variant: .surfaceEyebrow,
                            tone: .surfaceInsightKicker, ink: TitheDark.ink)
            Text(Fixture.futureLine)
                // TYPE-RAMP GAP, REPORTED: `:721` is `font-weight:700;
                // font-size:19px;line-height:1.32;letter-spacing:-0.015em`.
                // 02-TOKENS §3's only 19pt rows are Roman (`subLarge`) and
                // Medium (`labelLarge`) — there is no BOLD 19 rung. The
                // nearest Bold rung is `blockTitle` at 22, which is 3pt too
                // large on a two-line card line; `TitheSwipeDeck` took that
                // rounding for its own Bold 19 and reported it, and this one
                // does NOT, because here the size is what sets the card's
                // height. Direct `.custom` on the ramp's own Bold face — the
                // escape hatch `SignInScreen.signInTextButton` and
                // `TitheRateRow.name` already establish for a between-tokens
                // size — with the LINE BOX and TRACKING taken from the table's
                // own 19/1.32/−0.015em row rather than re-derived.
                .font(Metrics.futureLineFont)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .foregroundStyle(TitheDark.ink)
                .titheLineBox(.labelLarge)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Metrics.futureCardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Metrics.futureCardRadius)
                .fill(TitheDark.slate)
        )
    }

    // MARK: - Section label (`:724`, `:736`, `:747`, `:762` — one grammar)

    private func sectionLabel(_ text: String) -> some View {
        TitheMicroLabel(text, variant: .surfaceEyebrow, tone: .strongDark, ink: TitheDark.ink)
    }

    // MARK: - Connection row (`:726-729`)

    private func connectionRow(_ connection: Fixture.Connection) -> some View {
        HStack(spacing: Metrics.rowInnerGap) {
            Text(connection.name)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheDark.ink)
                .titheLineBox(.bodySmall)
            Spacer(minLength: 0)
            TitheMicroLabel(
                connection.state,
                variant: .surfaceValue,
                tone: connection.isConnected ? .flat : .surfaceFaintest,
                // `:1561-1564` — the two live rows take `t.shieldText`
                // (`#A8C8E6`, `:1029`); "Connect" takes `t.inkFaintest`. A HUE
                // against an ALPHA, exactly the split `TitheFactCell.valueInk`
                // already carries for `ledger`'s pending row.
                ink: connection.isConnected ? TitheDark.blue : TitheDark.ink
            )
        }
        .padding(.horizontal, Metrics.rowPaddingHorizontal)
        .frame(height: Metrics.connectionRowHeight)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: Metrics.rowRadius).fill(TitheDark.tile)
        )
    }

    // MARK: - Fitness balance row (`:737-744`)

    private var balanceRow: some View {
        Button(action: settleAction) {
            HStack(spacing: Metrics.rowInnerGap) {
                VStack(alignment: .leading, spacing: Metrics.stackedRowGap) {
                    Text(Copy.balanceName)
                        .font(TitheTypography.bodySmall)
                        .foregroundStyle(TitheDark.ink)
                        .titheLineBox(.bodySmall)
                    Text(Copy.balanceCarried)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheDark.ink62)
                        .titheLineBox(.subtitleSmall)
                }
                Spacer(minLength: 0)
                TitheMicroLabel(Copy.settle, variant: .surfaceValue,
                                tone: .strongDark, ink: TitheDark.ink)
                ProfileChevron()
            }
            .padding(.horizontal, Metrics.rowPaddingHorizontal)
            .padding(.vertical, Metrics.balanceRowPaddingVertical)
            .frame(maxWidth: .infinity, minHeight: Metrics.balanceRowMinHeight)
            .background(
                RoundedRectangle(cornerRadius: Metrics.rowRadius).fill(TitheDark.tile)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Settings row (`:751-760`)

    private func settingsRow(_ row: Fixture.SettingsRow) -> some View {
        Button(action: { rowAction(row.name) }) {
            HStack(spacing: Metrics.rowInnerGap) {
                VStack(alignment: .leading, spacing: Metrics.stackedRowGap) {
                    Text(row.name)
                        .font(TitheTypography.bodySmall)
                        .foregroundStyle(TitheDark.ink)
                        .titheLineBox(.bodySmall)
                    Text(row.value)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheDark.ink62)
                        .titheLineBox(.subtitleSmall)
                        // `:755`'s `white-space:nowrap;overflow:hidden;
                        // text-overflow:ellipsis`.
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                Spacer(minLength: 0)
                ProfileChevron()
            }
            .padding(.horizontal, Metrics.rowPaddingHorizontal)
            .frame(height: Metrics.settingsRowHeight)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: Metrics.rowRadius).fill(TitheDark.tile)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Your-data row (`:765-769`) and its tail row (`:770-775`)

    /// A stacked cell, not a trailing-value row: `:766` is
    /// `flex-direction:column;gap:3px;padding:14px 16px` with the value at
    /// `inkFaint` (0.70) rather than the settings rows' `inkFaintest` (0.62).
    /// Three differences from `settingsRow`, so it is its own function.
    private func dataRow(_ row: Fixture.DataRow) -> some View {
        VStack(alignment: .leading, spacing: Metrics.dataRowGap) {
            Text(row.name)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheDark.ink)
                .titheLineBox(.bodySmall)
            Text(row.value)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheDark.ink70)
                .titheLineBox(.subtitleSmall)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Metrics.rowPaddingHorizontal)
        .padding(.vertical, Metrics.dataRowPaddingVertical)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Metrics.rowRadius).fill(TitheDark.tile)
        )
    }

    private var exportOrDeleteRow: some View {
        Button(action: { rowAction(Copy.exportOrDelete) }) {
            HStack(spacing: Metrics.rowInnerGap) {
                Text(Copy.exportOrDelete)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheDark.ink)
                    .titheLineBox(.bodySmall)
                Spacer(minLength: 0)
                ProfileChevron()
            }
            .padding(.horizontal, Metrics.rowPaddingHorizontal)
            .frame(height: Metrics.connectionRowHeight)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: Metrics.rowRadius).fill(TitheDark.tile)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Copy (verbatim — `Tithe Tabs.dc.html`)

    enum Copy {
        /// `:724` / `:736` / `:747` / `:762`. Sentence case in the source;
        /// `TitheMicroLabel` is the one place `.textCase(.uppercase)` lives.
        static let connectedLabel = "Connected"
        static let openLabel = "Open"
        static let settingsLabel = "Settings"
        static let yourDataLabel = "Your data"
        /// `:720`.
        static let futureKicker = "Your Future"
        /// `:740` / `:742`.
        static let balanceName = "Fitness balance"
        static let settle = "Settle"
        /// `:741` — `{{ carriedRemaining }} carried`, and `:1392` resolves
        /// `carriedRemaining` to `'1,500 steps'`. Native units for a Fitness
        /// standing, never a dollar amount (CLAUDE.md Do-NOT #12).
        static let balanceCarried = "1,500 steps carried"
        /// `:777` — the tail pill. Present in the markup, BELOW the captured
        /// frame (see this file's header note on scrolling); the constant is
        /// kept so the copy is pinned even though the reference cannot show it.
        static let signOut = "Sign out"
        /// `:770` — the tail row of the "Your data" section.
        static let exportOrDelete = "Export or delete your record"
    }

    // MARK: - Fixture (`Tithe Tabs.dc.html:1558-1578`, verbatim and in order)

    enum Fixture {
        struct Connection {
            let name: String
            let state: String
            let isConnected: Bool
        }

        struct SettingsRow {
            let name: String
            let value: String
        }

        struct DataRow {
            let name: String
            let value: String
        }

        /// `:1558` / `:1559`.
        static let name = "Ireland"
        /// NOTE the prototype's editor DEFAULT for this prop is "Redirecting
        /// since March 2026" (`:1006`'s props blob), but the component's own
        /// fallback at `:1559` — which is what renders, since no node passes
        /// the prop — is "Reclaiming since March 2026", and that is what
        /// `reference/profile.png` shows. The fallback wins.
        static let meta = "Reclaiming since March 2026"
        /// `:1560`.
        static let futureLine = "A quiet place to write, and the hours to fill it."

        /// `:1561-1565`.
        static let connections: [Connection] = [
            .init(name: "Screen Time", state: "On", isConnected: true),
            .init(name: "Google Calendar", state: "On", isConnected: true),
            .init(name: "Apple Health", state: "Connect", isConnected: false),
        ]

        /// `:1572-1578`.
        static let settingsRows: [SettingsRow] = [
            .init(name: "Redirect destinations", value: "Future, Fitness, Philanthropy"),
            .init(name: "Defaults", value: "60 min, 6 apps"),
            .init(name: "Shield rules", value: "3 recurring events"),
            // `10-settings.md` §"Also in Settings": "A 'Worthy habits' row sits
            // in the profile root and reads out the current standing."
            .init(name: "Worthy habits", value: "5 chosen, in the terms"),
            .init(name: "Notifications", value: "Shield only"),
        ]

        /// `:1566-1571`. Below the captured frame; kept so the section's copy
        /// is pinned and the row set cannot silently drift.
        static let dataRows: [DataRow] = [
            .init(name: "Screen Time", value: "Read on this device. It never leaves it."),
            .init(name: "Calendar", value: "Event names and times. Read only."),
            .init(name: "Health", value: "Steps, calories, minutes and workouts, read from Apple Health."),
            .init(name: "Transfers", value: "Attested by you. Verified through Plaid."),
        ]
    }

    // MARK: - Metrics (`Tithe Tabs.dc.html:709-780`)

    enum Metrics {
        /// `:709`'s `padding:30px 30px 34px` — the horizontal half.
        static let gutter: CGFloat = 30
        /// The same padding's top half. The 62pt the content region already
        /// sits at is `TitheTabSurface`'s, not this column's.
        static let columnTop: CGFloat = 30
        /// `:710`'s `gap:16px`.
        static let headerGap: CGFloat = 16
        /// `:711`'s `width:60px;height:60px;border-radius:50%`.
        static let avatarSize: CGFloat = 60
        /// The repo's own registration of `assets/img/journaling-blue-sofa.png`
        /// (`:711`) — the same imageset `CommunityScreen` draws for Theo.
        static let avatarAsset = "communityJournaling-default"
        /// `:715`'s `margin-top:4px`.
        static let nameToMeta: CGFloat = 4
        /// `:718` / `:723` / `:734` / `:745` / `:761` — every section break is
        /// one `<div style="height:26px">` or `height:24px`. They are NOT the
        /// same number, so they are not one constant: 26 above and below the
        /// future card, 24 between the later sections.
        static let sectionGap: CGFloat = 26
        static let laterSectionGap: CGFloat = 24
        /// `:725` / `:737` / `:748` / `:763` — `height:12px`.
        static let labelToRows: CGFloat = 12
        /// `:719`'s `gap:8px` / `padding:20px` / `border-radius:20px`.
        static let futureCardGap: CGFloat = 8
        static let futureCardPadding: CGFloat = 20
        static let futureCardRadius: CGFloat = TitheRadius.lg // 20
        /// `:726` / `:751` / `:765` — every row column is `gap:2px`.
        static let rowGap: CGFloat = 2
        /// `:727`'s `gap:12px` / `padding:0 16px` / `border-radius:14px`.
        static let rowInnerGap: CGFloat = 12
        static let rowPaddingHorizontal: CGFloat = 16
        /// 14pt. 02-TOKENS §4's radius table has 16 / 18 / 22 / 24 and no 14 —
        /// REPORTED as a metric gap and taken from the markup rather than
        /// snapped to `TitheRadius.card` (16), which would round every one of
        /// the nine rows on this screen by 2pt.
        static let rowRadius: CGFloat = 14
        /// `:727`'s `height:52px`.
        static let connectionRowHeight: CGFloat = 52
        /// `:752`'s `height:56px`.
        static let settingsRowHeight: CGFloat = 56
        /// `:738`'s `min-height:56px;padding:10px 16px` — a MINIMUM with its
        /// own vertical padding, not a fixed height like the other two.
        static let balanceRowMinHeight: CGFloat = 56
        static let balanceRowPaddingVertical: CGFloat = 10
        /// `:739` / `:753` — the stacked label/value column's own `gap:2px`.
        static let stackedRowGap: CGFloat = 2
        /// `:766`'s `gap:3px;padding:14px 16px` — a THIRD row shape, distinct
        /// from the 52pt connection row and the 56pt settings row.
        static let dataRowGap: CGFloat = 3
        static let dataRowPaddingVertical: CGFloat = 14
        /// `:776`'s `height:22px` above the tail pill.
        static let signOutGap: CGFloat = 22
        /// `:721`'s Bold 19 — see the type-ramp note at the call site.
        static let futureLineFont = Font.custom(TitheTypography.Face.bold, size: 19, relativeTo: .body)
    }
}

// MARK: - ProfileChevron

/// `:743` / `:757` / `:772` — `<svg width="8" height="14" viewBox="0 0 24 24">`
/// with `d="M1 1l6 6-6 6"`, `stroke-width="1.5"` and `color:{{ inkFaintest }}`.
/// Drawn rather than approximated with `chevron.right`, which would come out at
/// the system's own aspect and weight; this one is deliberately narrow.
///
/// THE VIEWBOX IS NOT WHAT THE RENDERED PIXELS SAY, and the reference wins.
/// Read literally, a 24-unit viewBox in an 8×14 box under SVG's default
/// `preserveAspectRatio="xMidYMid meet"` is a UNIFORM 1/3 scale — a 2×4pt glyph
/// stroked at 0.5pt. `reference/profile.png` draws something else: a 4x crop of
/// the Fitness-balance row's chevron measures the stroke's own extent at
/// **8.1pt wide × 13.4pt tall with a ~1.5pt stroke**, i.e. the path's own
/// 6×12 bbox at scale 1.0 inside its 8×14 box, exactly as if the viewBox were
/// `0 0 8 14`. Built to the reference (05-VISUAL-VERIFICATION §1: look at the
/// reference first), and the viewBox/size mismatch is REPORTED for the
/// designer — three call sites in `Tithe Tabs.dc.html` carry it.
///
/// The first build DID take the literal reading and drew the 2×4pt glyph; the
/// crop above is what corrected it.
struct ProfileChevron: View {
    var body: some View {
        Path { path in
            // `M1 1l6 6-6 6`, in the 8×14 box the reference actually resolves.
            path.move(to: CGPoint(x: 1, y: 1))
            path.addLine(to: CGPoint(x: 7, y: 7))
            path.addLine(to: CGPoint(x: 1, y: 13))
        }
        .stroke(
            TitheDark.ink62,
            style: StrokeStyle(lineWidth: Metrics.strokeWidth, lineCap: .round, lineJoin: .round)
        )
        .frame(width: Metrics.width, height: Metrics.height)
        .accessibilityHidden(true)
    }

    enum Metrics {
        /// `width="8" height="14"` — the element's own box.
        static let width: CGFloat = 8
        static let height: CGFloat = 14
        /// The declared `viewBox="0 0 24 24"`, kept as a named constant so the
        /// divergence above stays visible rather than becoming folklore.
        static let declaredViewBox: CGFloat = 24
        static let strokeWidth: CGFloat = 1.5
    }
}

#Preview("profile") { RedesignProfileScreen() }
