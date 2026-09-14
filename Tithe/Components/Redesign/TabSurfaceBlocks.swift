import SwiftUI

// MARK: - Phase 8 shared shell for the Schedule / Clarity / Community surfaces
//
// `_claude_code/screens/08-other-tabs.md`, ground truth `Tithe Tabs.dc.html`
// (which `Flow - Other Tabs.dc.html` imports every one of the nine nodes from —
// the flow sheet itself only lays out frames).
//
// These are the pieces the three tab screens share. They live here rather than
// in each screen file because the markup shares them literally: one frame
// wrapper at `:31`, one content-region clip at `:55`, one tab bar at `:783`,
// and one degraded-state block repeated four times with two parameters
// changed. Not new primitives — the same status as `TitheTabGlyph` and
// `TithePathCell`, shell furniture rather than one of 03-PRIMITIVES' nine.
//
// GROUND: `THEME.espresso` (`Tithe Tabs.dc.html:1018-1030`). These nine nodes
// pass no `mode` prop (`Tithe Prototype.dc.html:1300-1308` returns only the
// state key), and `:1175` reads `p.mode === 'paper' ? paper : espresso`, so
// every one of them is the espresso theme: ground `#1A1211`, card `#241A18`,
// ink `#F5F1EA` at the 1.00 / 0.80 / 0.70 / 0.62 ladder `TitheDark` carries.
//
// BOUNDARY: router-only visual, like every phase before it. Nothing here reads
// live data, and no shipped screen imports it.

// MARK: - TitheTabSurface

/// The frame every non-Home tab renders into: espresso ground, a content
/// region clipped to `top:62px … bottom:86px` (`Tithe Tabs.dc.html:55`), and
/// the standard tab bar pinned to the frame's bottom edge (`:783`).
///
/// The 86 is the tab bar's own height, so the content region is exactly
/// `frameHeight − TitheTabBar.Metrics.height(for: .standard)` — the same
/// arithmetic `RedesignHomeScreen.Metrics.contentRegionHeight` already
/// verified against this markup. The bar is an OVERLAY, not a layout sibling:
/// `:783` positions it `position:absolute;left:0;bottom:0`, which reserves no
/// space, and it carries `.ignoresSafeArea(edges: .bottom)` for the reason
/// `fix6-geometry-report.md` measured — a ZStack child's layout region
/// otherwise ends 10pt above the frame edge and bottom-anchoring cannot reach
/// 874 by construction.
struct TitheTabSurface<Content: View>: View {
    let activeTab: TitheTabBar.Tab
    /// Plan 7 Task 0 prerequisite. Defaulted `true` so the fixture route (every existing capture)
    /// is byte-identical; the Phase-8 in-shell nodes pass `false` where the shipped tab shell
    /// already draws its own bar underneath.
    var showsTabBar: Bool = true
    /// Same shape plan 6 Task 0 gave the Home screens: defaulted `false` so the fixture's full
    /// 402×874 frame is unchanged, `true` on the live route so the shell's own safe areas are
    /// respected instead of the frame ignoring them wholesale.
    var respectsBottomInset: Bool = false
    @ViewBuilder var content: () -> Content

    var body: some View {
        let column = content()
            .frame(height: respectsBottomInset ? nil : Metrics.contentRegionHeight, alignment: .topLeading)
            .containerRelativeFrame(.horizontal, alignment: .topLeading)

        ZStack(alignment: .topLeading) {
            TitheDark.ground.ignoresSafeArea()

            Group {
                if respectsBottomInset {
                    // Plan 7 Task 2, measured. In-shell the column has no height of its own, so
                    // it sizes to its CONTENT — and a feed taller than the shell overflowed the
                    // ZStack in BOTH directions (`commNormal-live`: the surface started
                    // mid-piece, its header and presence cell off the top of the screen).
                    //
                    // Two fixes were tried and measured before this one. `maxHeight: .infinity`
                    // does nothing: inside a ZStack whose own height is set by its tallest child,
                    // that bound is circular. A `ScrollView` fixed the feed and BROKE the
                    // degraded states — `TitheDegradedBlock` anchors LOW, which needs a definite
                    // height to anchor against, and `clarEmpty-live` came back top-anchored under
                    // the status bar.
                    //
                    // Fix round 1, controller ruling (Important 3). The in-shell arm SCROLLS, and
                    // the two requirements are met by one shape:
                    //
                    //   · `GeometryReader` supplies the height the shell actually has (the
                    //     fixture route's 786pt constant is the DESIGN frame, not this device).
                    //   · `minHeight: proxy.size.height` means a SHORT column fills the viewport,
                    //     so `TitheDegradedBlock` keeps its low anchor, and a LONG column grows
                    //     past it and scrolls — the tail of a real feed is reachable.
                    //
                    // This is `RedesignHomeScreen.scrollColumn`'s own shape (plan 6's final
                    // review), and the source's own container is a scroll container
                    // (`Tithe Tabs.dc.html:433`, `padding:30px 30px 180px`). The bottom clearance
                    // for the shipped bar is the ScrollView's own safe-area inset, which it has
                    // because this arm does not ignore the bottom edge — no magic number.
                    // `.scrollBounceBehavior(.basedOnSize)` is the house idiom for a column that
                    // often fits its viewport. The fixture arm below is untouched.
                    GeometryReader { proxy in
                        ScrollView(.vertical) {
                            column.frame(minHeight: proxy.size.height, alignment: .topLeading)
                        }
                        .scrollIndicators(.hidden)
                        .scrollBounceBehavior(.basedOnSize)
                    }
                } else {
                    column.clipped()
                }
            }
            .padding(.top, Metrics.contentRegionTop)

            if showsTabBar {
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    TitheTabBar(active: activeTab, style: .standard, surface: .tab)
                }
                .ignoresSafeArea(edges: .bottom)
            }
        }
        .ignoresSafeArea(edges: respectsBottomInset ? [.top, .horizontal] : .all)
        .preferredColorScheme(.dark)
    }

    /// `TitheTabSurface` is generic over its content, and a generic type
    /// cannot hold static stored properties — hence the free enum below and
    /// this alias, so call sites still read `TitheTabSurface.Metrics.…`.
    typealias Metrics = TitheTabSurfaceMetrics
}

enum TitheTabSurfaceMetrics {
    /// The 402×874 design frame (`Tithe Tabs.dc.html:31`, 02-TOKENS §4).
    ///
    /// H-3(ii) (whole-branch review, 2026-09-07): this is now a DESIGN-FRAME
    /// REFERENCE, not a layout width. `TitheTabSurface` lays its content out
    /// at the CONTAINER's width (`.containerRelativeFrame(.horizontal)`), not
    /// at this literal. The constant survives for two reasons, both real:
    /// `contentRegionHeight` beside it is derived from `frameHeight`, and
    /// `CommunityScreen.Metrics.photoWidth` needs a FIXED box for
    /// `scaledToFill` to overflow and be clipped against — that one is
    /// measured and documented at its own site, and converting it is a
    /// separate change with its own measurement, deliberately NOT bundled
    /// here.
    static let frameWidth: CGFloat = 402
    static let frameHeight: CGFloat = 874
    /// `top:62px` — the status-bar strip the frame draws above the content
    /// region (`:35`, `height:62px`).
    static let contentRegionTop: CGFloat = 62
    /// `bottom:86px`, which is the standard tab bar's own height, read from
    /// the primitive rather than re-transcribed.
    static let contentRegionHeight: CGFloat =
        frameHeight - contentRegionTop - TitheTabBar.Metrics.height(for: .standard)
}

// MARK: - TitheDegradedBlock

/// The takeover the degraded tab states share. Four instances in the markup:
/// `Tithe Tabs.dc.html:339` (Schedule, permission), `:348` (Schedule,
/// unreadable), `:436` (Clarity, empty), `:445` (Clarity, unreadable).
///
/// They share the 30pt side gutter, the 12pt head gap, the 28pt CTA gap, the
/// 300pt headline measure, the 290pt sub measure and the 58pt pill. They
/// differ in exactly three ways, all of which are parameters here:
///
/// | | permission / empty | unreadable |
/// |---|---|---|
/// | anchor | `justify-content:flex-end`, `padding:0 30px 48px` | `flex-start`, `padding:583px 30px 0` |
/// | headline | Bold **32** | Bold **30** |
/// | pill | filled `ctaBg` | outline, 1pt hairline |
///
/// `screens/08-other-tabs.md` describes all three degraded states as ONE
/// bottom-aligned block at 32pt. The markup bottom-anchors only two of them
/// and sizes the unreadable pair at 30. REPORTED divergence; markup followed,
/// per 07-DECISIONS §1.
///
/// FD-9 / J.3: the Schedule permission takeover stands as drawn (founder
/// ruling), and so does the unreadable one — its 583pt top pin puts the pill's
/// lower edge past the content region's own 726pt clip, so the reference shows
/// it cut by the tab bar. That is the markup, reproduced, not a layout defect
/// introduced here.
struct TitheDegradedBlock: View {
    enum Anchor {
        /// `justify-content:flex-end; padding:0 30px 48px`.
        case bottom
        /// `justify-content:flex-start; padding:583px 30px 0`.
        case lowTop
    }

    enum Action {
        /// A filled `skye` pill — the permission and empty states.
        case filled(String)
        /// A 1pt hairline outline pill — the unreadable states only. Never
        /// merged with the filled one: 08-other-tabs' own acceptance list
        /// requires the unreadable variant to read differently.
        case outline(String)
    }

    let headline: String
    let sub: String
    let action: Action
    var anchor: Anchor = .bottom
    var tap: () -> Void = {}

    var body: some View {
        // ANCHORING, measured (iteration 1 -> 2). The first build gave this
        // VStack `maxHeight: .infinity` and let a `Spacer(minLength: 0)` do the
        // anchoring. On `schedUnread`/`clarUnread` the block's natural height
        // (210pt) exceeds the 143pt the 583pt top inset leaves inside the
        // 726pt content region, and a VStack that overflows its proposal
        // CENTRES the excess: the headline measured **17.4pt high** on both
        // screens and the sub drew over the headline's second line. CSS does
        // not centre an overflowing `flex-start` column, it lets it run past
        // the bottom edge — which is exactly what `reference/schedUnread.png`
        // shows, the pill cut by the tab bar.
        //
        // So the block keeps its NATURAL height and the anchoring is an
        // alignment on the enclosing frame: `.topLeading` for `flex-start`,
        // `.bottomLeading` for `flex-end`. Overflow then runs off the anchored
        // edge's opposite side, as the source's own overflow does.
        switch anchor {
        case .bottom:
            block
                .padding(.horizontal, Metrics.gutter)
                .padding(.bottom, Metrics.bottomInset)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        case .lowTop:
            // `.offset`, not `.padding(.top, 583)`. MEASURED (iterations 1 and
            // 2, two different formulations): a 583pt top padding inside the
            // 726pt content region leaves 143pt for a block whose natural
            // height is 210pt, and BOTH a trailing `Spacer(minLength: 0)` and
            // an outer `.frame(maxHeight: .infinity, alignment: .topLeading)`
            // put the headline's ink 17.4pt and 18.8pt HIGH respectively —
            // SwiftUI resolves the overflow by moving the block up, where CSS
            // `padding-top:583px` on an `overflow:hidden` box simply lets it
            // run off the bottom.
            //
            // `.offset` is a render-time translation with no layout
            // negotiation, which is exactly what `padding` means here and what
            // the reference shows: the pill's lower edge past the region's own
            // clip, cut by the tab bar. Bottom-anchored blocks keep the
            // padding form above, which measures within 0.4pt on `clarEmpty`.
            ZStack(alignment: .topLeading) {
                Color.clear
                block
                    .padding(.horizontal, Metrics.gutter)
                    .offset(y: Metrics.lowTopInset)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    private var block: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(headline)
                .font(headlineFont)
                .tracking(headlineTracking)
                .multilineTextAlignment(.leading)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(headlineBox)
                .frame(maxWidth: Metrics.headlineMeasure, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: Metrics.headGap)

            Text(sub)
                .font(TitheTypography.bodySmall)
                .multilineTextAlignment(.leading)
                .foregroundStyle(TitheDark.ink70)
                .titheLineBox(.bodySmall)
                .frame(maxWidth: Metrics.subMeasure, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: Metrics.ctaGap)

            switch action {
            case .filled(let title):
                TithePillButton(title, style: .primary, action: tap)
            case .outline(let title):
                // NO `borderAlpha:` OVERRIDE, AND THAT IS THE MEASURED ANSWER.
                // Phase 10 Task 0(b) drove every outline pill's border off its own
                // node's markup. These four degraded tab states are the one family
                // where `02-TOKENS.md §5`'s 0.15 is already right: `Tithe Tabs
                // .dc.html:353` (`calUnreadable`) and `:450` (`clarUnreadable`) draw
                // `border:1px solid {{ hairline }}`, and the sheet's own theme puts
                // `hairline` at `rgba(245,241,234,0.15)` (`:1023`, dark) /
                // `rgba(43,31,20,0.14)` (`:1011`, light). Home's two outline pills
                // (`obVerified` `:190`, `homeUnreadable` `:218`) draw a 0.40 LITERAL
                // instead — same shape, twice
                // the stroke, different node. Checked, not assumed.
                TithePillButton(title, style: .outlineDark, action: tap)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// `:340`/`:437` draw 32; `:349`/`:446` draw 30. Keyed on the ACTION
    /// rather than the anchor because the two travel together in all four
    /// instances and the pill is the state's own visible signature.
    private var isUnreadable: Bool {
        if case .outline = action { return true }
        return false
    }
    private var headlineFont: Font {
        isUnreadable ? TitheTypography.homeTitleHeadline : TitheTypography.takeoverHeadline
    }
    private var headlineBox: TitheTypography.LineBox {
        isUnreadable ? .homeTitleHeadline : .takeoverHeadline
    }
    private var headlineTracking: CGFloat {
        isUnreadable
            ? TitheTypography.RedesignTracking.homeTitleHeadline
            : TitheTypography.RedesignTracking.takeoverHeadline
    }

    enum Metrics {
        /// `padding:0 30px 48px` / `padding:583px 30px 0`.
        static let gutter: CGFloat = 30
        static let bottomInset: CGFloat = 48
        static let lowTopInset: CGFloat = 583
        /// The two spacer divs the markup writes literally between the three
        /// elements (`:341`/`:343` and their three siblings).
        static let headGap: CGFloat = 12
        static let ctaGap: CGFloat = 28
        /// `max-width:300px` on the headline, `max-width:290px` on the sub.
        static let headlineMeasure: CGFloat = 300
        static let subMeasure: CGFloat = 290
    }
}

#Preview("Schedule — permission needed") {
    TitheTabSurface(activeTab: .schedule) {
        TitheDegradedBlock(
            headline: "Calendar access is off.",
            sub: "Tithe needs calendar access to shield your events.",
            action: .filled("Allow access")
        )
    }
}

#Preview("Schedule — unreadable") {
    TitheTabSurface(activeTab: .schedule) {
        TitheDegradedBlock(
            headline: "We can't read your calendar right now.",
            sub: "Your events aren't shown. Nothing is changed.",
            action: .outline("Try again"),
            anchor: .lowTop
        )
    }
}
