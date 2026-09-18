import SwiftUI

// MARK: - RedesignHomeScreen
//
// Redesign Phase 5 (`_claude_code/screens/05-home.md`). "Build a single
// `HomeView` driven by `HomeState`... not eleven views" — this is that view.
// It switches on `RedesignHomeState` (see `RedesignHomeState.swift`, the
// pure precedence function the founder's Phase 5 hard stop is meant to see)
// and renders the "standard" variant — `Tithe Tabs.dc.html`'s own `isHome`
// block, ground truth for SEVEN of the 11 screen nodes: `homeFailure`,
// `obOutstanding`, `obDayTen` (`.idle` + `fitnessStanding: .alert`),
// `homeActive`, `obVerified`, `homeEmpty`, `homeUnreadable`.
//
// The remaining four node ids (`homeIdle`, `homeSoon`, `homeReclaimed`,
// `obPending`) render from a DIFFERENT ground-truth source per their own
// reference PNGs — the Commit Flow component's `home`/`soon`/`after` states
// (`Tithe Commit Flow.dc.html`) and its `isMoved` transfer-pending state —
// confirmed by direct pixel inspection of each reference PNG (05-VISUAL-
// VERIFICATION discipline: "never build a screen you have not looked at"),
// not assumed from `05-home.md`'s prose alone. `homeIdle` was already built
// this way in Phase 0 (`HomeIdleScreen.swift`, untouched this phase);
// `homeSoon`/`homeReclaimed` follow the identical pattern in
// `HomeCommitFlowScreens.swift`; `obPending` is `ObPendingScreen.swift`.
// These four are bespoke "own screens" in the same sense `signIn`/
// `permissions`/`linkConsent` already are (no shared shell) — `05-home.md`'s
// own text sanctions this explicitly for `homeIdle`/`homeSoon` ("Both are
// approved... keep one per build") and the `obPending` reference PNG proves
// the same either/or applies there too, even though that section's prose
// does not spell it out as plainly.
//
// BOUNDARY: router-only visual. `Tithe/Screens/Home/HomeView.swift` and
// `HomeStateResolver.swift` (the shipped state machine) are untouched — this
// type and `RedesignHomeState` are a fresh, `Redesign`-prefixed, additive
// pair built for this phase's calibration only, never imported by shipped
// code. Built ONLY from `Tithe/Components/Redesign/` primitives AS THEY
// SHIP TODAY — this file does not edit any file under that directory (a
// parallel read-only diagnosis is examining those primitives this phase);
// every primitive-shape mismatch found while building is reported in the
// phase report, not patched here.
struct RedesignHomeScreen: View {
    let state: RedesignHomeState
    /// Every member-facing VALUE the state blocks below render, in one
    /// required parameter (`RedesignHomeContent.swift`). These were inline
    /// `ScreenFixtures` reads in the body until the Release-compile boundary
    /// work (integration plan Part 1, Task 1): `ScreenFixtures` is `#if DEBUG`
    /// in its entirety, so each one took this file out of the Release build.
    /// The screen renders them and formats none of them.
    let content: RedesignHomeContent
    var fitnessStanding: RedesignFitnessStanding = .none
    let dateLabel: String
    let monogram: String
    /// Phase 9b — `Tithe Tabs.dc.html:98`'s `habitsBound`, which
    /// `Tithe Prototype.dc.html:1315` sets on `homeActiveBound` and nowhere
    /// else. A STATE of the active-session card, not a second card: the two
    /// existing terms cells, "View terms" and "End early" all stay exactly
    /// where they are and a third cell appears below them.
    var habitsBound: Bool = false

    // Plan 4, Task 1 (G4; ruling H1): the actions the shipped Home wires, as parameters with no-op
    // defaults so the fixture route is unchanged. The container passes the shipped closures
    // verbatim (`HomeView.swift`'s own hero call sites); this screen never decides what they do.
    var restoreAccess: () -> Void = {}
    var completeTransfer: () -> Void = {}
    var viewTerms: () -> Void = {}
    var endEarly: () -> Void = {}
    var startReclaiming: () -> Void = {}
    var done: () -> Void = {}
    var tryAgain: () -> Void = {}
    var carriedAlertTap: () -> Void = {}
    // Plan 4, Task 1 (G6; ruling H2): in the shipped tab shell the real bar is the one functional
    // bar, so the drawn one is omitted there and the content region keeps its inset; the fixture
    // route keeps the drawn bar.
    var showsTabBar: Bool = true
    /// Obligation plan Task 0 (must-fix 18): true in the shipped tab shell, where the outer
    /// `.ignoresSafeArea()` below must leave the bottom inset alone so bottom-anchored content
    /// (the Day-7 alert card) clears the real tab bar; false (default) on the fixture route.
    var respectsBottomInset: Bool = false
    /// Fix plan A Task 2 (gap-audit row A3; rulings A-2, R-B). The one-render obligation notice
    /// `HomeView.applyObligationResult` writes for a withdrawn transfer, a bank that needs
    /// relinking, a failed check or a refused start. Under the flag this was written and never
    /// drawn — the member was not told their money had not moved. Empty (the default) draws
    /// nothing, so no fixture node moves; it is a CAPTION, never a modal.
    ///
    /// CORRECTED 2026-09-15 (fix round 1, ruling R-V; refined in fix round 2, ruling R-AF). This
    /// said "`HomeView`'s next `refresh()` clears it" while nothing cleared it at all: the only
    /// assignment to nil was `obligationPrimaryAction`'s, on the way IN to a settlement. The
    /// clear now exists (`HomeView.refresh()`, under the flag, as a latch). The lifetime is
    /// bounded but not uniform: a settle notice lives one refresh, a refusal notice two, because
    /// the refusal observer (`HomeView.swift:860-862`) writes without refreshing while
    /// `applyObligationResult` writes and then refreshes (`:1402`). The count lives in
    /// `refresh()`'s own note; this line no longer claims a number it cannot keep.
    ///
    /// (Line citations re-read at fix round 3, ruling R-AI — round 2's were four lines stale.)
    var notice: String = ""
    /// Fix wave (ruling W-1, 2026-09-16). Called from the caption's own `.onAppear`, inside the
    /// `notice.isEmpty` gate, so it fires when a member can actually see the line and never when
    /// the caption is absent. `HomeView.refresh()` retires a notice only once this has been
    /// reported: retiring on a refresh COUNT meant the fulfill pop's refresh cleared a notice
    /// that had not been drawn. No-op by default, which is every fixture capture.
    var onNoticeShown: () -> Void = {}
    /// F-26, shield way out Task 5 (P-46; ruling R-SH13). The standing line for a shield up that no
    /// live session owns, already composed by `RedesignHomeMapping.foreignShieldLine`. NIL by
    /// default — nil draws no section at all, so every fixture capture stays byte-identical, the
    /// same shape `notice: String = ""` already uses.
    var foreignShieldLine: String? = nil
    /// P-47's act. Default no-op (the fixture route); the flow passes `HomeView`'s own closure,
    /// which plays the haptic and calls `ForeignShieldService.lift`.
    var endForeignShield: () -> Void = {}

    /// `05-home.md:30` — "The state block ... entering with a 380ms rise." Fix plan A Task 2
    /// (row A9): Home's one entrance, and the only motion this screen has. True on the live
    /// route only — see the measured note at the call site in `scrollColumn`. Reduce Motion is
    /// honoured through `TitheAnimation.motion(_:reduceMotion:)`, which returns nil there, so
    /// the block is simply already in place.
    var entranceRise: Bool = false

    @State private var hasRisen = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .topLeading) {
            TitheDark.homeGround.ignoresSafeArea()

            if showsPhoto {
                photoLayer
                    .ignoresSafeArea()
            }

            // Obligation plan Task 0 fix round 1 (must-fix 18): the column below has no scroll of
            // its own and is clipped to `Metrics.contentRegionHeight` just below — on the fixture
            // route that clip matches the source markup's own `overflow:hidden` region above the
            // drawn bar (verified, see the 2026-09-03 correction below), but on the live route it
            // makes anything past that height (the Day-7 `standingCard`'s third row) permanently
            // unreachable. Wrapped in a non-indicator `ScrollView` so that content is reachable by
            // scrolling once the shipped bar's own inset (not this clip) is what bounds the frame.
            // 2026-09-03 scoped fix round (`scoreboard-after-primitives.md`
            // item 7 / concern 2): the reclaimed record card was peeking
            // into frame from behind the tab bar on `obDayTen` specifically
            // (the only standard-variant state that stacks BOTH the
            // `.alert` standing card and the record card, pushing the
            // record card's top past the tab bar's own top edge).
            //
            // Original diagnosis (this session, before the worktree's
            // handoff-directory access was corrected) inferred a content-
            // region clip from pixel measurement alone, and incorrectly
            // claimed that ruled out a real backdrop blur on the tab bar.
            //
            // 2026-09-03 DATED CORRECTION, verified against the actual
            // source this time (`/Users/irelandmcgill/Tithe/scratchpad/
            // design-drop-2026-09-02b/design_handoff_tithe_app/Tithe
            // Tabs.dc.html`, the file `Tithe Prototype.dc.html`'s own
            // node-catalog resolves `obDayTen` to): BOTH mechanisms are
            // actually present in the markup, not either/or —
            //   1. Line 55: the whole `isHome` content region is wrapped in
            //      `position:absolute;left:0;top:62px;right:0;bottom:86px;
            //      overflow:hidden` — a hard clip ending exactly 86px above
            //      the frame's bottom edge. 86 is exactly the standard tab
            //      bar's own height (`Tithe Tabs.dc.html:783`'s
            //      `height:86px` tab bar div) — i.e. the source's own
            //      content region is `frameHeight - tabBarHeight` tall,
            //      the EXACT arithmetic `Metrics.contentRegionHeight` below
            //      already used from measurement. This is the mechanism
            //      that actually prevents the record card from ever
            //      rendering behind the bar in the static (non-overscroll)
            //      case this screen renders — CONFIRMED, not inferred.
            //   2. Line 783: the tab bar div ALSO carries
            //      `backdrop-filter:blur(14px)` directly in its own style
            //      attribute — real, present, previously wrongly ruled
            //      out. It doesn't do the work item 1 does here (the clip
            //      already prevents any overlap in the steady state this
            //      fix targets), but it is a genuine, verified, currently-
            //      unimplemented divergence from `TitheTabBar.standard`
            //      (still a flat `.opacity()` tint, no blur) — flagged as
            //      a follow-up in the scoreboard addendum, not implemented
            //      here (out of this fix's own named scope: the visible
            //      peeking defect, already closed by mechanism 1).
            //
            // `Metrics.contentRegionHeight` below is therefore VERIFIED
            // against the source, not just self-consistent: `frameHeight -
            // TitheTabBar.Metrics.height(for: .standard)` (874 - 86 = 788)
            // is the same 788 the markup's own `bottom:86px` clip produces.
            //
            // Obligation plan 6 final-review fix (2026-09-13): the fixed 788pt figure above is
            // right ONLY on the fixture route, where the drawn `TitheTabBar` a few lines below
            // always consumes exactly that height on the one 402x874 canvas this was measured
            // against. On the LIVE route the enclosing ZStack already respects the bottom safe
            // area whenever `respectsBottomInset` is true (`.ignoresSafeArea(edges:
            // respectsBottomInset ? [.top, .horizontal] : .all)` at the very end of this body) —
            // the real shipped tab bar, not this clip, is what should bound the column, and 788pt
            // is simply wrong on any device whose safe-area-adjusted content height differs from
            // the one this figure was measured on. So: fixture keeps the fixed frame and the hard
            // clip (the markup's own `overflow:hidden` region, unchanged, byte-identical); live
            // gets an unbounded top-aligned frame with no clip, since the safe-area-respecting
            // parent already bounds it.
            if respectsBottomInset {
                scrollColumn
                    .frame(maxHeight: .infinity, alignment: .top)
            } else {
                scrollColumn
                    .frame(height: Metrics.contentRegionHeight, alignment: .top)
                    .clipped()
            }

            // 2026-09-03 primitive-fix round (`phase5-report.md` §7.1):
            // this screen called no `TitheTabBar` at all before this fix —
            // confirmed by `grep` before writing this comment, a more
            // precise mechanism than "wrong style." `Tithe Tabs.dc.html:783`
            // positions the tab bar `position:absolute;left:0;bottom:0` —
            // an overlay ON the scrolling column, not a layout sibling that
            // reserves space — so this is a `ZStack` overlay, matching that,
            // not an addition to the outer `VStack` above.
            // 2026-09-03 fix6 geometry round. `.frame(maxHeight: .infinity,
            // alignment: .bottom)` did NOT reach the frame's bottom edge:
            // measured on `build/shots/homeEmpty.png` (1206x2622px @3x), the
            // bar's own 1pt top hairline landed at 778.00pt, i.e. 96pt above
            // the frame bottom, where `Tithe Tabs.dc.html:783`
            // (`position:absolute;left:0;bottom:0;width:402px;height:86px`)
            // puts it at 874 - 86 = 788pt — the whole bar, hairline, icons,
            // labels and home indicator, sat 10pt high on all seven
            // standard-variant screens at once. `reference/homeEmpty.png`
            // measures 790.00pt in its own 875pt-tall raster (85pt above its
            // bottom), i.e. the reference matches the markup.
            //
            // MEASURED CAUSE (a runtime probe, not a guess): a temporary
            // `GeometryReader` on this very child, run on the pinned
            // simulator and read off `simctl launch --console-pty`,
            // printed `zstackChildHeight=864.0 safeTop=0.0 safeBottom=10.0
            // globalY=0.0`. The ZStack's `.ignoresSafeArea()` absorbs the
            // top inset (`safeTop=0`, `globalY=0`) but leaves a 10pt BOTTOM
            // inset in place, so every child's layout region ends at 864 —
            // exactly the 10pt measured above. Bottom-anchoring inside that
            // region cannot reach 874 by construction, which is why neither
            // `.frame(maxHeight: .infinity, alignment: .bottom)` nor a plain
            // `VStack { Spacer(minLength: 0); bar }` moved it (both were
            // tried and measured this round; the Spacer form alone left the
            // hairline at 778.00pt still).
            //
            // The fix is therefore on the tab bar's own container, not on
            // its alignment: it ignores the bottom safe area, which is what
            // `position:absolute;bottom:0` means for a bar the source draws
            // flush with the device edge.
            if showsTabBar {
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    TitheTabBar(active: .home, style: .standard)
                }
                .ignoresSafeArea(edges: .bottom)
            }
        }
        .ignoresSafeArea(edges: respectsBottomInset ? [.top, .horizontal] : .all)
        .preferredColorScheme(.dark)
    }

    // MARK: - Layer visibility (`Tithe Tabs.dc.html`'s own `showHomePhoto`/`showRecord`)

    /// "`showHomePhoto: hs !== 'shield failure'`" — every standard state
    /// shows the photo EXCEPT `shieldFailure`, including `empty`/
    /// `unreadable` (confirmed against `reference/homeEmpty.png` and
    /// `reference/homeUnreadable.png`, both of which show the photo).
    private var showsPhoto: Bool { state != .shieldFailure }

    /// F-26, Task 5. The two states this screen draws that must NOT carry the foreign-shield
    /// section: `.sessionActive`, where a live session owns the shield and Home's own active card
    /// already states its end and offers "End early" (and where `ForeignShieldService.standing`
    /// answers nil anyway — this is the second lock, not the first), and `.shieldFailure`, which is
    /// the opposite condition entirely: nothing is shielded, so there is nothing to end.
    ///
    /// *** NAMED MUTANT `s5-section-during-session` — drop `state != .sessionActive`: dies in
    /// `ShieldWayOutTests.testHomeNeverOffersToEndAShieldALiveSessionOwns`. ***
    private var showsForeignShield: Bool {
        state != .sessionActive && state != .shieldFailure
    }

    /// The standing section, directly under the date row and above the hero (plan §3). Absent
    /// unless there is a line to draw, so no fixture node moves.
    @ViewBuilder
    private var foreignShieldSection: some View {
        if let foreignShieldLine, showsForeignShield {
            HomeForeignShieldSection(line: foreignShieldLine, endForeignShield: endForeignShield)
                .padding(.top, HomeForeignShieldSection.Metrics.topGap)
                .padding(.horizontal, Metrics.gutter)
        }
    }

    /// "`showRecord: hs !== 'shield failure' && hs !== 'empty' && hs !== 'unreadable'`".
    private var showsRecord: Bool {
        state != .shieldFailure && state != .empty && state != .unreadable
            && content.hasReclaimedRecord
    }

    /// The scrolling content column, extracted so `body` can apply the fixture's fixed frame +
    /// hard clip or the live route's unbounded frame (`respectsBottomInset`) without duplicating
    /// this content twice. Obligation plan 6 final-review fix (2026-09-13).
    ///
    /// `.scrollBounceBehavior(.basedOnSize)` is the house idiom for a column that should not
    /// bounce when its content already fits the viewport (`TitheAccessibilitySizeFallback.swift`'s
    /// identical call) — most standard-variant states are shorter than one screen.
    private var scrollColumn: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                headerRow
                    .padding(.top, Metrics.headerTop)
                    .padding(.horizontal, Metrics.gutter)

                foreignShieldSection

                // "`min-height:472px;display:flex;flex-direction:column;
                // justify-content:flex-end`" — a FIXED 472pt region with the
                // state block bottom-aligned inside it, not a raw `Spacer`
                // sibling (iteration 1's bug: a bare `Spacer(minLength:472)`
                // sibling in an unbounded outer `VStack` does not bottom-
                // align anything — it just inserts 472pt of empty space
                // ABOVE the block, on top of the block's own natural
                // position, roughly doubling the vertical offset. Confirmed
                // by the iteration-1 diff: `homeEmpty`/`obOutstanding` both
                // showed the headline and CTA at two distinct heights —
                // this component's own geometry once, the reference's own
                // geometry once — the tell that this is a pure Y-offset
                // bug, not literal duplicate content).
                VStack(alignment: .leading, spacing: 0) {
                    // `05-home.md:30`'s 380ms rise, carried as a TRANSITION on the block's own
                    // insertion so nothing is left holding the settled view.
                    //
                    // OFF BY DEFAULT, and that default is load-bearing rather than timid — the
                    // plan's own architecture sentence ("screen-level changes carry a no-op
                    // default so every fixture capture stays byte-identical"). MEASURED this
                    // session on `obOutstanding`: ANY entrance on this block — a held
                    // `.opacity`/`.offset` pair, a `.transition`, or a bare animated `.offset`
                    // with no fade at all — rasterises it into its own layer, and the gradient
                    // dithering where the block's translucent cards meet the PHOTOGRAPH behind
                    // them then lands one least-significant bit differently on 73 of 3.16M
                    // pixels (max channel delta 1; `homeFailure`, the one standard state with no
                    // photograph, stays byte-identical under every variant). Nothing moves and
                    // nothing is visible, but `cmp` is the lane's gate and `cmp` is exact. So the
                    // fixture route (`DebugScreenRouter`, `-titheScreen`) renders the settled
                    // block with no entrance wrapper at all and stays byte-identical to its
                    // reference; the LIVE route turns the rise on (`RedesignHomeFlow`), where
                    // there is no reference PNG to hold and a member actually sees the entrance.
                    if entranceRise {
                        if hasRisen {
                            stateBlock
                                .transition(.opacity.combined(with: .offset(y: Metrics.stateBlockRise)))
                        }
                    } else {
                        stateBlock
                    }
                }
                .frame(height: Metrics.stateBlockMinHeight, alignment: .bottom)
                .padding(.horizontal, Metrics.gutter)
                .onAppear {
                    guard entranceRise else { return }
                    withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.stateBlockRiseDuration),
                                                        reduceMotion: reduceMotion)) {
                        hasRisen = true
                    }
                }

                noticeLine

                emptyBelowBlockSub

                standingCard
                    .padding(.horizontal, Metrics.gutter)

                if showsRecord {
                    reclaimedRecordCard
                        .padding(.horizontal, Metrics.gutter)
                        .padding(.top, Metrics.recordCardGap)
                }

                Spacer(minLength: 0)

                // Fix plan A Task 2, fix round 1 (ruling R-AA). The shipped tab bar FLOATS over
                // this column — it is an overlay, not a layout sibling (see the note in `body`) —
                // so without a bottom inset the last module can be scrolled only until the
                // content's own bottom meets the viewport's, which leaves it sitting under the
                // bar. Measured on `t2fix1carried-standard`: the carried card's lower third was
                // unreachable. The inset is the bar's own height, LIVE ROUTE ONLY, so the fixture
                // column's fixed frame and hard clip are untouched and every reference capture
                // holds.
                if respectsBottomInset {
                    Spacer().frame(height: TitheTabBar.Metrics.height(for: .standard))
                }
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    // MARK: - Act I chrome (photo + scrim + grain + header)

    @ViewBuilder
    private var photoLayer: some View {
        ZStack {
            if UIImage(named: Metrics.photoAssetName) != nil {
                Image(Metrics.photoAssetName)
                    .resizable()
                    .scaledToFill()
                    .containerRelativeFrame(.horizontal)
                    .mask(photoMask)
            }
            scrimLayer
            // `Tithe Tabs.dc.html:33` — whole-screen grain, multiply blend,
            // 0.26 opacity, 150pt tile — a DIFFERENT recipe than
            // `GrainLayer`'s own soft-light/0.055/160pt default (that
            // default matches the Commit-Flow variant's own grain, per
            // `HomeIdleScreen`'s identical-value comment). `GrainLayer`
            // already exposes `blendMode`/`tileSize` as parameters for
            // exactly this kind of per-screen divergence (Phase 2 batch 3's
            // own precedent), so no primitive change is needed here.
            GrainLayer(opacity: 0.26, tileSize: 150, blendMode: .multiply)
        }
        .allowsHitTesting(false)
    }

    /// `-webkit-mask-image:linear-gradient(180deg, #000 0%, #000 50%,
    /// rgba(0,0,0,0.5) 64%, rgba(0,0,0,0) 78%)` — opaque through the top
    /// half, fading to fully transparent by 78% down the frame.
    private var photoMask: some View {
        LinearGradient(
            stops: [
                .init(color: .black, location: 0.0),
                .init(color: .black, location: 0.5),
                .init(color: .black.opacity(0.5), location: 0.64),
                .init(color: .clear, location: 0.78),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    /// `linear-gradient(180deg, rgba(24,17,14,0.72) 0%, ·0.50 14%, ·0.34
    /// 28%, ·0.48 46%, ·0.72 64%, ·0.92 84%, ground 100%)`.
    private var scrimLayer: some View {
        LinearGradient(
            stops: [
                .init(color: TitheColors.scrimBase.opacity(0.72), location: 0.0),
                .init(color: TitheColors.scrimBase.opacity(0.50), location: 0.14),
                .init(color: TitheColors.scrimBase.opacity(0.34), location: 0.28),
                .init(color: TitheColors.scrimBase.opacity(0.48), location: 0.46),
                .init(color: TitheColors.scrimBase.opacity(0.72), location: 0.64),
                .init(color: TitheColors.scrimBase.opacity(0.92), location: 0.84),
                .init(color: TitheDark.homeGround, location: 1.0),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    /// Date (flex:1, Roman 16/1.45, `#F5F1EA`) — Tithe icon (24pt, centred)
    /// — 38pt circular monogram (1pt border at 0.72, Medium 15).
    /// `Tithe Tabs.dc.html:62-68`.
    private var headerRow: some View {
        HStack(spacing: Metrics.headerGap) {
            Text(dateLabel)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.bodySmall)
                .frame(maxWidth: .infinity, alignment: .leading)

            Image("TitheIcon")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(height: Metrics.iconHeight)
                .foregroundStyle(TitheColors.statementInk.opacity(0.92))

            ZStack {
                Circle()
                    .strokeBorder(TitheColors.statementInk.opacity(0.72), lineWidth: 1)
                Text(monogram)
                    .font(TitheTypography.bodyMedium)
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.bodyMedium)
            }
            .frame(width: Metrics.monogramSize, height: Metrics.monogramSize)
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    // MARK: - The per-state block (bottom-aligned in the min-height column)

    @ViewBuilder
    private var stateBlock: some View {
        switch state {
        case .shieldFailure: shieldFailureBlock
        case .actionOutstanding: actionOutstandingBlock
        case .sessionActive: sessionActiveBlock
        case .idle: idleBlock
        case .transferSettled: transferSettledBlock
        case .empty: emptyBlock
        case .unreadable: unreadableBlock
        // Not rendered by this standard view — each has its own bespoke
        // screen (`HomeCommitFlowScreens.swift` / `ObPendingScreen.swift`),
        // per this file's own header note. Falls back to `idleBlock` rather
        // than an empty ZStack so a misrouted call never renders blank.
        case .startingSoon, .justReclaimed, .transferPending:
            idleBlock
        // Fix plan A Task 2 (gap-audit row A5, ruling R-C): `.upcomingRelevant` used to sit in
        // the fallthrough list above, so a scheduled session more than an hour out rendered as
        // plain idle and was invisible. It has a bespoke screen for the IMMINENT case
        // (`HomeSoonScreen`) and none for this one, which is why it fell through; it gets its
        // own block here instead.
        case .upcomingRelevant:
            upcomingBlock
        }
    }

    private var shieldFailureBlock: some View {
        VStack(spacing: 0) {
            // "`NOTHING IS SHIELDED`" is `rgba(245,241,234,0.70)`
            // (`Tithe Tabs.dc.html:196`) — 2026-09-03 primitive-fix round:
            // `TitheMicroLabel.Tone` now carries the `.strongDark` (0.70)
            // rung (`TitheMicroLabel.swift`'s own dated comment); repointed
            // from the `.soft` (0.66) approximation this comment used to
            // document, now that the primitive itself has the exact rung.
            TitheMicroLabel(Copy.failureEyebrow, tone: .strongDark)
            Spacer().frame(height: 16)
            Text(Copy.failureHeadline)
                .font(TitheTypography.headlineBold)
                .tracking(TitheTypography.RedesignTracking.headlineBold)
                .multilineTextAlignment(.center)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.headlineBold)
                .frame(maxWidth: 300)
            // Copy test, Task 3 (FD-85, 2026-09-16). The sub line
            // "Tithe can't shield anything without it." was CUT here, with its
            // headline-to-sub rung (`Spacer().frame(height: 14)`): it stated a
            // third time the fact the eyebrow above ("Nothing is shielded") and
            // the headline ("Screen Time\naccess is off.") already state by
            // being stacked, and the pill below ("Restore access") already
            // answers. Stacking the state on its cause IS the statement of the
            // dependency. The content-to-CTA rung (34) survives, alone.
            Spacer().frame(height: 34)
            TithePillButton(Copy.failureCTA, action: restoreAccess)
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private var actionOutstandingBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Plain body caption, NOT `TitheHeroFigure`'s own `label`
            // parameter — that path always renders through `TitheMicroLabel`
            // (uppercase, tracked), but "reclaimed" here is ordinary
            // sentence-case 16px Roman at 0.78 (`Tithe Tabs.dc.html:131`),
            // a different role than the figure-label micro-caption the
            // primitive's `label` slot is built for (confirmed against
            // `reference/obOutstanding.png`: lowercase, not tracked-caps).
            // Plan 4 (ruling H8): an empty label means the flow found no session to read the
            // reclaimed time from; the figure and its word are absent, never a zero.
            if !content.outstandingReclaimedLabel.isEmpty {
                TitheHeroFigure(content.outstandingReclaimedLabel, variant: .clock, ink: TitheColors.statementInk)
                Spacer().frame(height: 9)
                Text(Copy.reclaimedLabel)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheColors.statementInk.opacity(0.78))
                    .titheLineBox(.bodySmall)
                Spacer().frame(height: 24)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(content.outstandingAmountLabel)
                    .font(TitheTypography.homeTitleHeadline)
                    .tracking(TitheTypography.RedesignTracking.homeTitleHeadline)
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.homeTitleHeadline)
                Spacer().frame(height: 5)
                Text(Copy.toFuture)
                    .font(TitheTypography.bodyMedium)
                    .foregroundStyle(TitheColors.statementInk.opacity(0.76))
                    .titheLineBox(.bodyMedium)
                Spacer().frame(height: 14)
                Text(Copy.completeTransferNote)
                    .font(TitheTypography.bodyMedium)
                    .foregroundStyle(TitheColors.statementInk.opacity(0.66))
                    .titheLineBox(.bodyMedium)
                Spacer().frame(height: 16)
                TithePillButton(Copy.completeTransferCTA, action: completeTransfer)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(TitheColors.espressoDeep.opacity(0.44))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .strokeBorder(TitheColors.statementInk.opacity(0.20), lineWidth: 1)
                    )
            )
        }
    }

    private var sessionActiveBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(content.activeHeadline)
                .font(TitheTypography.homeTitleHeadline)
                .tracking(TitheTypography.RedesignTracking.homeTitleHeadline)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.homeTitleHeadline)
                .frame(maxWidth: 320, alignment: .leading)
            Spacer().frame(height: 26)
            TitheHeroFigure(content.activeRemainingLabel, variant: .clock, ink: TitheColors.statementInk)
            Spacer().frame(height: 9)
            Text(Copy.remainingLabel)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheColors.statementInk.opacity(0.78))
                .titheLineBox(.bodySmall)
            Spacer().frame(height: 26)
            // Plan 4 (ruling H4): an empty value is an absent tile — no countable apps, or a
            // member off the Future path (the shipped `activeAppCount`/`futureStakeText` rules).
            HStack(spacing: 10) {
                if !content.appsShieldedLabel.isEmpty {
                    termsTile(value: content.appsShieldedLabel, label: Copy.shieldedLabel)
                }
                if !content.futureIfEndedLabel.isEmpty {
                    termsTile(value: content.futureIfEndedLabel, label: Copy.futureIfEndedLabel)
                }
            }
            if habitsBound {
                Spacer().frame(height: Metrics.boundCellGap)
                boundHabitsCell
            }
            Spacer().frame(height: 4)
            // 2026-09-03 fix6 geometry round. `Tithe Tabs.dc.html:107-108`
            // draws both quiet links as `<button ... style="...padding:10px
            // 0...">` — 10pt above and 10pt below the 15px line, inside the
            // bottom-aligned `min-height:472px` column. The build had no
            // vertical padding here, so this row was 20pt shorter than the
            // reference's; because the column is bottom-aligned, that 20pt
            // pushed everything ABOVE it down by the same amount. Measured
            // on `reference/homeActive.png` vs `build/shots/homeActive.png`:
            // the distance from the terms-tile value ink to the links ink
            // was 81.50pt in the reference and 61.00pt in the build — a
            // 20.50pt shortfall, this exact padding.
            HStack(spacing: 30) {
                // Row A9. Both are quiet links in every sense but the primitive (they are drawn
                // inline here, over the photo, at this screen's own measured geometry), so they
                // carry the quiet link's own `tap()`. Neither closure plays one of its own:
                // `viewTerms` opens the schedule or lifts the cover, `endEarly` calls
                // `sessionService.requestEarlyExit()` — the exit chain's `moneyConfirm()` is two
                // screens further on and cannot double with this.
                Button {
                    TitheHaptics.tap()
                    viewTerms()
                } label: {
                    Text(Copy.viewTerms)
                        .font(TitheTypography.bodySmall)
                        .foregroundStyle(TitheColors.statementInk.opacity(0.78))
                        .titheLineBox(.bodySmall)
                }
                .buttonStyle(.plain)
                Button {
                    TitheHaptics.tap()
                    endEarly()
                } label: {
                    Text(Copy.endEarly)
                        .font(TitheTypography.bodySmall)
                        .foregroundStyle(TitheColors.statementInk.opacity(0.60))
                        .titheLineBox(.bodySmall)
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, Metrics.quietLinkVerticalPadding)
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    /// `Tithe Tabs.dc.html:99-104` — the third cell. Same glass treatment as
    /// the two above it (1pt ink @ 0.20 border, 16pt radius, `espressoDeep` @
    /// 0.38), but a ROW rather than a stack: a Bold 17 tabular figure and a
    /// 14pt line beside it, gap 12, padding 14/16.
    ///
    /// The count is a count and nothing else. It carries no colour, no
    /// warning, and nothing that reads as owed — `09-worthy-habits.md`'s
    /// second law, applied to the one Home surface habits reach.
    private var boundHabitsCell: some View {
        HStack(spacing: Metrics.boundCellRowGap) {
            Text(content.boundHabitsCountLabel)
                .font(HabitsMetrics.boldTitle17)
                .tracking(HabitsMetrics.boldTitle17Tracking)
                .monospacedDigit()
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.bodyMedium)
            Text(Copy.boundHabitsLine)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheColors.statementInk.opacity(0.74))
                .titheLineBox(.subtitleSmall)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, Metrics.boundCellPadV)
        .padding(.horizontal, Metrics.boundCellPadH)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(TitheColors.espressoDeep.opacity(0.38))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(TitheColors.statementInk.opacity(0.20), lineWidth: 1)
                )
        )
    }

    private func termsTile(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(value)
                .font(TitheTypography.blockTitle)
                .tracking(TitheTypography.RedesignTracking.blockTitle)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.blockTitle)
            Text(label)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheColors.statementInk.opacity(0.74))
                .titheLineBox(.bodySmall)
        }
        .padding(.vertical, 15)
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(TitheColors.espressoDeep.opacity(0.38))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(TitheColors.statementInk.opacity(0.20), lineWidth: 1)
                )
        )
    }

    /// The STANDARD idle rendering — "Your time is still yours." + a single
    /// pill — used by `obDayTen`'s own node id (`fitnessStanding: .alert`
    /// adds the butter card below via `standingCard`). NOT the Commit-Flow
    /// two-line north-star hero `homeIdle`'s own bespoke screen renders —
    /// `05-home.md` §7-8 names both as approved variants of the SAME `idle`
    /// rank; this is the one `Tithe Tabs.dc.html`'s own `hsIdle` block ships.
    private var idleBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(Copy.idleHeadline)
                .font(TitheTypography.homeIdleHeadline)
                .tracking(TitheTypography.RedesignTracking.homeIdleHeadline)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.homeIdleHeadline)
            Spacer().frame(height: 26)
            // Fix round 1 (ruling R-Y). `startReclaiming` is `HomeView.beginSetupFlow`, which
            // plays `TitheHaptics.action()` itself (`HomeView.swift:1411`) — and still must, since
            // the shipped heroes call it too. So the pill defers, exactly as the four Task 1 sites
            // do. The invariant that proves it now reaches this supplier (`RedesignHomeActions`,
            // `HomeView.swift:344`), which is the boundary round 0's one-hop scan could not see.
            TithePillButton(Copy.startReclaimingCTA, haptic: .none, action: startReclaiming)
        }
    }

    private var transferSettledBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(content.settledFigureLabel)
                .font(TitheTypography.clockFigure)
                .tracking(TitheTypography.RedesignTracking.clockFigure)
                .foregroundStyle(TitheColors.statementInk.opacity(0.88))
                .titheLineBox(.clockFigure)
            Spacer().frame(height: 9)
            Text(Copy.reachedFuture)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheColors.statementInk.opacity(0.72))
                .titheLineBox(.bodySmall)
            Spacer().frame(height: 12)
            Text(Copy.settled)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheColors.statementInk.opacity(0.68))
                .titheLineBox(.subtitleSmall)
            Spacer().frame(height: 26)
            // `Tithe Tabs.dc.html:190` — `border:1px solid rgba(245,241,234,0.40)`,
            // NOT the 0.15 hairline `02-TOKENS.md §5` names for the outline pill.
            TithePillButton(Copy.doneCTA, style: .outlineDark,
                            borderAlpha: Metrics.homeOutlineBorderAlpha, action: done)
        }
    }

    /// `Tithe Tabs.dc.html:206-212` (inside the `min-height:472` bottom-
    /// aligned column) vs `:223-226` (a SEPARATE `sc-if value="hsEmpty"`
    /// block, a SIBLING after that column, not nested inside it — "below,
    /// at 64pt of space" (`05-home.md` §"Empty") is measured from the
    /// column's own bottom, not from inside it. Iteration 1 nested the
    /// 64pt-gap subtext INSIDE this block, which is itself bottom-aligned
    /// inside a fixed-height box (`RedesignHomeScreen.stateBlock`'s own
    /// `.frame(height:...,alignment:.bottom)`) — that made the WHOLE
    /// headline+CTA+subtext group bottom-align together, leaving the CTA
    /// sitting well ABOVE the box's true bottom (measured: 82pt short,
    /// the Done-pill-top pixel check). Splitting the subtext out into
    /// `emptyBelowBlockSub` (rendered as a sibling AFTER the box, in
    /// `stateBlock`'s caller) fixes the CTA position without touching the
    /// shared 472pt box value other states already pass with.
    private var emptyBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(Copy.emptyHeadline)
                .font(TitheTypography.homeIdleHeadline)
                .tracking(TitheTypography.RedesignTracking.homeIdleHeadline)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.homeIdleHeadline)
            Spacer().frame(height: 26)
            // Ruling R-Y — see `idleBlock`'s note above; same supplier, same deferral.
            TithePillButton(Copy.startReclaimingCTA, haptic: .none, action: startReclaiming)
        }
    }

    @ViewBuilder
    private var emptyBelowBlockSub: some View {
        if state == .empty {
            Text(Copy.emptySub)
                .font(TitheTypography.bodyMedium)
                .foregroundStyle(TitheColors.statementInk.opacity(0.80))
                .titheLineBox(.bodyMedium)
                .padding(.top, 64)
                .padding(.horizontal, Metrics.gutter)
        }
    }

    private var unreadableBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(Copy.unreadableHeadline)
                .font(TitheTypography.homeTitleHeadline)
                .tracking(TitheTypography.RedesignTracking.homeTitleHeadline)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.homeTitleHeadline)
                .frame(maxWidth: 300, alignment: .leading)
            Spacer().frame(height: 26)
            // `Tithe Tabs.dc.html:218` — the same 0.40 the settled state's "Done"
            // draws at `:190`. The four DEGRADED TAB states are a different pill and
            // stay at 0.15: `:353`/`:450` draw `{{ hairline }}`, which `:1023`
            // resolves to `rgba(245,241,234,0.15)`. See `TabSurfaceBlocks`.
            TithePillButton(Copy.tryAgainCTA, style: .outlineDark,
                            borderAlpha: Metrics.homeOutlineBorderAlpha, action: tryAgain)
        }
    }

    // MARK: - The obligation notice (row A3, ruling R-B)

    /// ONE caption line under the state block, `TitheDark.ink62` / `subtitleSmall` — the plan's
    /// §3 row. Slice 5's own rule: drawn once, cleared on the next refresh, never a modal and
    /// never a control. It states a fact about money that did not move; it does not judge.
    @ViewBuilder
    private var noticeLine: some View {
        if !notice.isEmpty {
            Text(notice)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheDark.ink62)
                .titheLineBox(.subtitleSmall)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Metrics.gutter)
                .padding(.top, Metrics.noticeTopGap)
                .accessibilityLabel(notice)
                // Fix wave (ruling W-1, 2026-09-16). The render half of the latch: the caption
                // reports its own appearance, and only then may `HomeView.refresh()` retire the
                // notice. Inside the gate, so an absent caption reports nothing.
                .onAppear(perform: onNoticeShown)
        }
    }

    // MARK: - The upcoming cell (row A5, ruling R-C)

    /// `.upcomingRelevant` is idle with a scheduled session ahead: the idle statement stands,
    /// and the prototype's own cell states the session under it
    /// (`Tithe Commit Flow.dc.html:113-117`, `05-home.md:56-58`). No second CTA — the cell is
    /// the reach, and Home stays calm.
    private var upcomingBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            idleBlock
            if content.hasUpcoming {
                Spacer().frame(height: Metrics.upcomingCellGap)
                upcomingCell
            }
        }
    }

    /// `border-radius:18px;background:#241A18;padding:15px 17px;gap:14px` with a 3pt column gap,
    /// title Medium 17 at `#F5F1EA`, note 14pt at 0.58, an 18pt chevron at 0.4
    /// (`Tithe Commit Flow.dc.html:114-119`).
    private var upcomingCell: some View {
        Button {
            TitheHaptics.tap()
            viewTerms()
        } label: {
            HStack(spacing: Metrics.upcomingRowGap) {
                VStack(alignment: .leading, spacing: Metrics.upcomingLineGap) {
                    Text(content.upcomingTitle)
                        .font(TitheTypography.bodyMedium)
                        .tracking(TitheTypography.RedesignTracking.bodyMedium)
                        .foregroundStyle(TitheColors.statementInk)
                        .titheLineBox(.bodyMedium)
                        .fixedSize(horizontal: false, vertical: true)
                    // Do-NOT #8: a slot with no dollar stake draws no note at all rather than a
                    // fabricated one. Fitness is native units, never dollars (Do-NOT #12), and
                    // the shipped accessor carries no figure for it — so the title stands alone.
                    if !content.upcomingNote.isEmpty {
                        Text(content.upcomingNote)
                            .font(TitheTypography.subtitleSmall)
                            .foregroundStyle(TitheColors.statementInk.opacity(Metrics.upcomingNoteOpacity))
                            .titheLineBox(.subtitleSmall)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.system(size: Metrics.upcomingChevronSize, weight: .medium))
                    .foregroundStyle(TitheColors.statementInk.opacity(Metrics.upcomingChevronOpacity))
                    .accessibilityHidden(true)
                    // Fix round 1 (ruling R-AB). The chevron is the cell's affordance, drawn for
                    // the eye; the Button already carries the two lines as its label, so leaving
                    // the glyph in the tree makes VoiceOver read a nameless image after them.

            }
            .padding(.vertical, Metrics.upcomingPadV)
            .padding(.horizontal, Metrics.upcomingPadH)
            .background(RoundedRectangle(cornerRadius: Metrics.upcomingRadius).fill(TitheDark.tile))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Carried Fitness standing (a SECTION, not a resolver branch)

    @ViewBuilder
    private var standingCard: some View {
        switch fitnessStanding {
        case .alert:
            Button {
                // Row A9. The one tappable standing card; `carriedAlertTap` itself only opens a
                // destination (`RedesignHomeActions.carriedAlertTap`) and plays nothing, so the
                // acknowledgement lands here and cannot double.
                TitheHaptics.tap()
                carriedAlertTap()
            } label: {
            VStack(alignment: .leading, spacing: 5) {
                Text(content.carriedRemainingLabel)
                    .font(TitheTypography.blockTitle)
                    .tracking(TitheTypography.RedesignTracking.blockTitle)
                    .foregroundStyle(TitheColors.espresso)
                    .titheLineBox(.blockTitle)
                Text(content.carriedWindowLabel)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheColors.espresso.opacity(0.66))
                    .titheLineBox(.bodySmall)
                Spacer().frame(height: 12)
                HStack {
                    Text(Copy.settleAnotherWay)
                        .font(TitheTypography.bodyMedium15)
                        // 2026-09-03 (Phase 7 Task 0d). `lineheight-round-
                        // report.md` §"NOT applied" listed this site as the
                        // one 15pt `Text` in the redesign with no line box,
                        // because 02-TOKENS §3 has no 15pt row. It still has
                        // none — reported — but the markup does:
                        // `Tithe Tabs.dc.html:236` draws this exact row
                        // (`obDayTen`'s butter card, "Keep it open, or settle
                        // it another way") at `font-size:15px;line-height:1.45`.
                        .titheLineBox(.bodyMedium15)
                        .foregroundStyle(TitheColors.espresso)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(TitheColors.espresso.opacity(0.5))
                }
            }
            .padding(18)
            .background(RoundedRectangle(cornerRadius: 18).fill(TitheColors.cream))
            .padding(.top, 26)
            }
            .buttonStyle(.plain)
        // Fix plan A Task 2 (gap-audit row A4, ruling R-D). This arm was `EmptyView()`: Home was
        // silent for the whole earn-back and only spoke on day seven, while the SHIPPED route
        // drew the progress card the entire time (`HomeView.standingCards`, `:575-627`). The
        // card is `Tithe Tabs.dc.html:241-255` / `05-home.md:44-46`, with the shipped strings.
        //
        // CORRECTED 2026-09-15 (fix round 1, ruling R-AA). Round 0 transcribed the card here and
        // routed `.idle` + a carried standing to this variant so it would be seen; the review
        // found the card CUT IN HALF by the shipped tab bar in that variant's own `.empty`
        // capture, which is the symptom the routing was supposed to cure. The card itself now
        // lives in ONE place — `HomeCarriedStandingCard`, below — and the Commit-Flow variant
        // draws it in the record sheet where `05-home.md:44-46` puts it. This variant keeps no
        // second copy: it composes the same view.
        case .carried:
            if content.hasCarriedProgress {
                HomeCarriedStandingCard(
                    progressLabel: content.carriedProgressLabel,
                    deliveredLabel: content.carriedDeliveredLabel,
                    fraction: content.carriedProgressFraction,
                    daysRemainingLabel: content.carriedDaysRemainingLabel,
                    eyebrowLabel: content.carriedEyebrowLabel
                )
                .padding(.top, HomeCarriedStandingCard.Metrics.topGap)
            }
        case .none, .settled:
            EmptyView()
        }
    }

    // MARK: - Act II sliver — the reclaimed record card (translucent, not an
    // opaque sliding sheet — `Tithe Tabs.dc.html`'s own standard variant
    // scrolls this in the SAME column as the state block, unlike the
    // Commit-Flow variant's fixed two-act layout `HomeIdleScreen` uses).

    private var reclaimedRecordCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(content.reclaimedThisMonthLabel)
                .font(TitheTypography.displayHeadline)
                .tracking(TitheTypography.RedesignTracking.displayHeadline)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.displayHeadline)
            Spacer().frame(height: 9)
            Text(Copy.reclaimedThisMonthLabel)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheColors.statementInk.opacity(0.78))
                .titheLineBox(.bodySmall)
            // Plan 4 (ruling H4): the comparison renders only when both months have data
            // (`05-home.md`); the flow passes an empty label otherwise.
            if !content.reclaimedComparisonLabel.isEmpty {
                Spacer().frame(height: 7)
                Text(content.reclaimedComparisonLabel)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheColors.statementInk.opacity(0.62))
                    .titheLineBox(.subtitleSmall)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(TitheColors.espressoDeep.opacity(0.38))
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .strokeBorder(TitheColors.statementInk.opacity(0.16), lineWidth: 1)
                )
        )
    }

    // MARK: - The one derived string, exposed for a by-value pin

    /// `Copy.completeTransferNote`, and nothing else in `Copy`, readable from the test target.
    ///
    /// Copy test, fix round 1 (FD-85, ruling R-C15, 2026-09-16). `Copy` is `private` — the house
    /// pattern for every redesign screen — so Task 3's pins could assert the SOURCE
    /// (`HomeScreen.swift` names `CopyBank.Obligation.refusalNotice`), the NAMING (the clause is
    /// not re-typed as a literal) and the SHAPE of the CopyBank string (`hasSuffix`), but never
    /// the VALUE the member actually reads. Two mutations shipped past all three: changing the
    /// separator from `". "` to `"."` gives the card a leading space, and a future notice whose
    /// FIRST sentence break falls earlier hands the card the wrong clause while `hasSuffix`
    /// stays green. This is the only string in `Copy` that is DERIVED rather than declared, so
    /// it is the only one that needs a window; the rest stay pinned through the source.
    ///
    /// It mints nothing and renders nothing — it forwards. The card still draws
    /// `Copy.completeTransferNote`.
    static var outstandingTransferNote: String { Copy.completeTransferNote }

    // MARK: - Locked copy — byte-verbatim, `Tithe Tabs.dc.html`'s own defaults

    private enum Copy {
        /// `Tithe Tabs.dc.html:102` — Phase 9b's one Home string.
        static let boundHabitsLine = "habits to mark before the shield lifts"
        static let failureEyebrow = "Nothing is shielded"
        /// Break point embedded at the reference's own measured line break
        /// (`Tithe Tabs.dc.html:198`: `font-weight:700;font-size:34px;
        /// line-height:1.1;text-align:center;text-wrap:balance;max-width:
        /// 300px` — Chromium's balanced wrap breaks "Screen Time / access is
        /// off.", confirmed by direct inspection of `reference/homeFailure.
        /// png`; SwiftUI `Text` wraps greedily and, at this font/width,
        /// breaks one word later ("Screen Time access / is off.") without
        /// this `\n` — same fix mechanism as `AuditIntroScreen.Copy.
        /// headline`/`batch1-residual-diagnosis.md` Part 2's precedent: the
        /// break point is embedded directly in the copy string used for
        /// both rendering and any future pin, not held in a separate
        /// display-only variant — there is no separate locked/canonical
        /// source for this string elsewhere in the codebase (confirmed by
        /// `grep -rn "Screen Time access is off"` before this edit), so
        /// embedding the `\n` here changes no byte-for-byte copy pin.
        static let failureHeadline = "Screen Time\naccess is off."
        /// Copy test, Task 3 (FD-85, 2026-09-16). `failureSub` stood here and is CUT — the
        /// third statement of one fact on a four-element screen (see `shieldFailureBlock`).
        /// Nothing replaces it: `failureEyebrow` above and `failureHeadline` beside it carry
        /// the state and its cause, and `failureCTA` below carries the act.
        static let failureCTA = "Restore access"

        static let reclaimedLabel = "reclaimed"
        static let toFuture = "to Future"
        /// Copy test, Task 3 (FD-85, ruling R-C13, 2026-09-16). This read
        /// "Complete the transfer you set." — the pill immediately below it
        /// (`completeTransferCTA`, "Complete transfer") in prose, over a card that
        /// already prints the amount and `toFuture`. What the card did NOT say is
        /// the part a member cannot infer: that reclaiming is blocked until the
        /// money moves. That fact is already shipped, as the second clause of
        /// `CopyBank.Obligation.refusalNotice` ("Your Tithe is due. Reclaiming
        /// starts again once you move it."), so the card NAMES that source and
        /// takes the clause from it rather than re-typing the words. No word is
        /// minted, and the two statements of the blocking rule cannot drift apart.
        static var completeTransferNote: String {
            let notice = CopyBank.Obligation.refusalNotice
            guard let sentenceBreak = notice.range(of: ". ") else { return notice }
            return String(notice[sentenceBreak.upperBound...])
        }
        static let completeTransferCTA = "Complete transfer"

        static let remainingLabel = "remaining"
        static let shieldedLabel = "shielded"
        static let futureIfEndedLabel = "Future if ended early"
        static let viewTerms = "View terms"
        static let endEarly = "End early"

        static let idleHeadline = "Your time is still yours."
        static let startReclaimingCTA = "Start reclaiming"

        static let reachedFuture = "reached Future"
        static let settled = "Settled"
        static let doneCTA = "Done"

        static let emptyHeadline = "Start with what your attention is worth."
        static let emptySub = "Your first session starts the count."

        static let unreadableHeadline = "We can't read your Tithe history right now."
        static let tryAgainCTA = "Try again"

        static let settleAnotherWay = "Keep it open, or settle it another way"

        static let reclaimedThisMonthLabel = "reclaimed this month"

    }

    // MARK: - Metrics

    private enum Metrics {
        // MARK: fix plan A Task 2

        /// `05-home.md:30` — "entering with a 380ms rise". The rise distance is the redesign's
        /// own ≤10pt ceiling for a screen entrance (CLAUDE.md, Animation Rules).
        static let stateBlockRiseDuration: Double = 0.38
        static let stateBlockRise: CGFloat = 10
        /// The notice caption's own gap under the state block — the same 18pt the shipped route
        /// gives it (`HomeView.swift`'s `#else` arm, `.padding(.top, 18)`).
        static let noticeTopGap: CGFloat = 18
        /// `Tithe Commit Flow.dc.html:114-118` — the upcoming cell.
        static let upcomingCellGap: CGFloat = 26
        static let upcomingRadius: CGFloat = 18
        static let upcomingPadV: CGFloat = 15
        static let upcomingPadH: CGFloat = 17
        static let upcomingRowGap: CGFloat = 14
        static let upcomingLineGap: CGFloat = 3
        static let upcomingNoteOpacity: Double = 0.58
        static let upcomingChevronSize: CGFloat = 18
        static let upcomingChevronOpacity: Double = 0.4

        /// `Tithe Tabs.dc.html:99-101` — the bound cell's own `height:10px`
        /// spacer above it, and its `padding:14px 16px` / `gap:12px`.
        static let boundCellGap: CGFloat = 10
        static let boundCellPadV: CGFloat = 14
        static let boundCellPadH: CGFloat = 16
        static let boundCellRowGap: CGFloat = 12
        /// H-3(ii) (whole-branch review, 2026-09-07). This was
        /// `static let frameWidth: CGFloat = 402`, applied as
        /// `.frame(width: frameWidth, ...)` at every layout site in this file
        /// — the layout pinned to one device's width. The width now comes from
        /// the CONTAINER, via `.containerRelativeFrame(.horizontal)`, which is
        /// 402pt on this device: verified 0 differing pixels on every affected
        /// node. `containerRelativeFrame` rather than `maxWidth: .infinity`
        /// deliberately — the flexible-frame form was tried first and moved
        /// ten nodes by 4.5-38.5%, because it changes what is PROPOSED to the
        /// children, not just the reported width.
        /// Reference PNG frame height (`402×874pt`, per this project's
        /// `CLAUDE.md` visual-verification section) — needed here only to
        /// compute `contentRegionHeight` below.
        static let frameHeight: CGFloat = 874
        static let photoAssetName = "homeStandardGround-default"
        static let gutter: CGFloat = 26
        /// `Tithe Tabs.dc.html:190` (`hsSettled` = the `obVerified` node's "Done")
        /// and `:218` (`hsUnreadable` = `homeUnreadable`'s "Try again")
        /// both draw
        /// `border:1px solid rgba(245,241,234,0.40)` — a literal in the markup,
        /// not the sheet's `{{ hairline }}` token, which `:1023` puts at 0.15.
        /// `02-TOKENS.md §5` names only the 0.15; these two nodes say 0.40.
        static let homeOutlineBorderAlpha: Double = 0.40
        /// `Tithe Tabs.dc.html:55,61`: the scrollable content container
        /// itself is `position:absolute;top:62px` (below the status-bar
        /// chrome), THEN a `height:18px` spacer, THEN the header row — 80
        /// total from the real screen top, not 18. Iteration 1 used 18 alone
        /// and the date row collided with the simulator's own status bar
        /// (`.ignoresSafeArea()` renders content behind it); fixed by
        /// including the container's own 62pt base offset.
        static let headerTop: CGFloat = 62 + 18
        static let headerGap: CGFloat = 10
        static let iconHeight: CGFloat = 24
        static let monogramSize: CGFloat = 38
        static let stateBlockMinHeight: CGFloat = 472
        /// `Tithe Tabs.dc.html:265` (`<div style="height:56px"></div>`,
        /// immediately before the reclaimed record card) — iteration 1 used
        /// 26 (the alert/carried/settled card's own PRECEDING gap, `:230`/
        /// `:242`/`:258`) for this different, LATER gap by mistake; the two
        /// are distinct values in the source, not one reused constant.
        static let recordCardGap: CGFloat = 56
        /// `Tithe Tabs.dc.html:107-108` — the `padding:10px 0` both
        /// `sessionActiveBlock` quiet links ("View terms" / "End early")
        /// carry in the source. See that block's own dated comment for the
        /// measurement that found it missing.
        static let quietLinkVerticalPadding: CGFloat = 10
        /// The content column's own bottom clip — flush with `TitheTabBar`'s
        /// `.standard` top edge, reusing that style's own height constant
        /// rather than a second literal, so the two can't drift apart. See
        /// the dated comment on the content `VStack`'s `.frame(height:...)`
        /// call above for the measurement this is based on.
        static let contentRegionHeight: CGFloat = frameHeight - TitheTabBar.Metrics.height(for: .standard)
    }
}

// MARK: - HomeCarriedStandingCard (fix plan A Task 2, row A4; rulings R-D, R-AA, R-AB)

/// The carried Fitness standing, days 0 to 6 — `05-home.md:44-46`, markup
/// `Tithe Tabs.dc.html:241-255`: an outlined card, radius 18, padding 18, 1pt at 0.18, with the
/// figure Bold 22, "delivered", a 5pt track, the window line and a `CARRIED` micro value.
///
/// **ONE implementation, two hosts** (ruling R-AA). `05-home.md` puts this card in the record
/// section, and both Home variants have one: the Commit-Flow variant's record SHEET
/// (`HomeIdleScreen`) and the standard variant's standing section (`RedesignHomeScreen`). Round 0
/// transcribed it into the standard screen alone and routed a carried standing there so it would
/// be seen; the review found it cut in half by the shipped tab bar in that variant's own `.empty`
/// capture. This type is the card, the routing is back to what it was, and neither host keeps a
/// second copy of the drawing.
///
/// **Every string arrives as DATA** (ruling R-AB). "delivered" and "Carried" are
/// `CopyBank.Home.deliveredCaption` / `.carriedLabel`, supplied by `RedesignHomeMapping`; nothing
/// member-facing is minted in a screen file.
struct HomeCarriedStandingCard: View {
    /// "1,100 of 1,500 steps" — the figure line. The card's own presence is gated by the host on
    /// this being non-empty, so it never draws a zeroed placeholder (Do-NOT #8).
    let progressLabel: String
    /// `CopyBank.Home.deliveredCaption`.
    let deliveredLabel: String
    /// delivered / target, clamped at the call below. 0 is the ABSENT fraction.
    let fraction: Double
    /// "1 day remaining" — `CopyBank.Home.carriedWindowFormat`.
    let daysRemainingLabel: String
    /// `CopyBank.Home.carriedLabel`.
    let eyebrowLabel: String

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.lineGap) {
            Text(progressLabel)
                .font(TitheTypography.blockTitle)
                .tracking(TitheTypography.RedesignTracking.blockTitle)
                .monospacedDigit()
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.blockTitle)
            Text(deliveredLabel)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheColors.statementInk.opacity(Metrics.deliveredOpacity))
                .titheLineBox(.bodySmall)
            Spacer().frame(height: Metrics.trackGap)
            // `:247-249` — a 5pt track at 0.16 with a 0.66 fill. It states delivered against
            // owed and nothing else: no colour, no warning, nothing that reads as owed or as
            // failure (law 2, and Do-NOT #7).
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(TitheColors.statementInk.opacity(Metrics.trackOpacity))
                    Capsule()
                        .fill(TitheColors.statementInk.opacity(Metrics.fillOpacity))
                        .frame(width: geo.size.width * min(1, max(0, fraction)))
                }
            }
            .frame(height: Metrics.trackHeight)
            Spacer().frame(height: Metrics.trackGap)
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(daysRemainingLabel)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheColors.statementInk.opacity(Metrics.windowOpacity))
                    .titheLineBox(.subtitleSmall)
                    .frame(maxWidth: .infinity, alignment: .leading)
                // `:253` is `rgba(245,241,234,0.56)` — the same rung
                // `TitheMicroLabel.Tone.surfaceInsightKicker` already names.
                TitheMicroLabel(eyebrowLabel, variant: .value, tone: .surfaceInsightKicker)
            }
        }
        .padding(Metrics.padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Metrics.radius)
                .strokeBorder(TitheColors.statementInk.opacity(Metrics.borderOpacity), lineWidth: 1)
        )
    }

    /// `Tithe Tabs.dc.html:242-254` — a 26pt spacer above the card, `padding:18px`,
    /// `border:1px solid rgba(245,241,234,0.18)`, `border-radius:18px`, column `gap:5px`, two
    /// `height:10px` spacers around a 5pt track (0.16 ground, 0.66 fill), "delivered" at 0.72
    /// and the window line at 0.62. `topGap` is the host's to apply — the two hosts place the
    /// card in different columns.
    enum Metrics {
        static let topGap: CGFloat = 26
        static let padding: CGFloat = 18
        static let radius: CGFloat = 18
        static let borderOpacity: Double = 0.18
        static let lineGap: CGFloat = 5
        static let trackGap: CGFloat = 10
        static let trackHeight: CGFloat = 5
        static let trackOpacity: Double = 0.16
        static let fillOpacity: Double = 0.66
        static let deliveredOpacity: Double = 0.72
        static let windowOpacity: Double = 0.62
    }
}

// MARK: - HomeForeignShieldSection (F-26, shield way out Task 5; P-46, P-47)

/// ONE line and ONE act for a shield that is up which no live session owns.
///
/// F-26: the founder's Messages app was shielded by a weekly block, Home showed idle with "Start
/// reclaiming", and the only remedy anything on the device offered was deleting the app. This is
/// the way out. It is drawn on every Home surface a member can reach while such a shield stands
/// (every surface except the active-session one, where a live session owns the shield, and the
/// shield-authorisation failure, which is the opposite condition).
///
/// ONE type, six hosts — the `HomeCarriedStandingCard` precedent: the drawing lives once so the
/// standard variant and the five bespoke variants cannot drift. Every host gates it on
/// `foreignShieldLine != nil` and applies its own gutter and top gap, exactly as each host already
/// places its own `noticeLine`.
///
/// NOT a card, no icon, no eyebrow, no rouge (plan §3): this is a standing, not a failure. The act
/// is a plain TAP, not a hold — D-S1 (founder, 2026-09-18): ending a schedule's shield from Home is
/// free, because there is no session and no terms, so nothing is being forfeited.
///
/// `haptic: .none` because the acknowledgement is played by the closure the flow hands in
/// (`HomeView.redesignActions`'s `endForeignShield`, `TitheHaptics.selection()`), beside the lift
/// itself — the same shape `startReclaiming` takes (ruling R-Y). Without the opt-out the tap would
/// buzz twice.
struct HomeForeignShieldSection: View {
    /// P-46, composed by `RedesignHomeMapping.foreignShieldLine(kind:endsAt:)`. The screen mints
    /// no string but its own act's label, and decides nothing about which shields are named.
    let line: String
    var endForeignShield: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.gap) {
            Text(line)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .foregroundStyle(TitheColors.creamInk)
                .titheLineBox(.subLarge)
                // `Tithe Prototype.dc.html:869` — the shell gives every 19pt Roman sub a measure,
                // and `RedesignShellMeasurePinTests` sweeps for one. The STANDARD branch (33ch):
                // this is not a statement screen's sub and not a centered flow's, so it takes the
                // shell's default. On a 402pt frame inside a 26pt gutter the available 350pt is
                // narrower than 33ch anyway, so the cap never bites here — it is the rule being
                // followed, not a width being chosen.
                .frame(maxWidth: TitheSubMeasure.standard.points, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            TithePillButton(Copy.endNow, style: .outlineDark, haptic: .none, action: endForeignShield)
        }
        // Plan §3's VoiceOver rule: the line and the act are ONE container whose label is the line
        // itself, with the act still reachable as a button inside it. No hint is minted — the
        // button's own label says what it does.
        .accessibilityElement(children: .contain)
        .accessibilityLabel(line)
        // The section leaves with a fade when the member ends it; the host's state change carries
        // the animation (`TitheAnimation.motion`, Reduce Motion aware, at the call site).
        .transition(.opacity)
    }

    /// P-47, FINAL 2026-09-18 (founder, verbatim: "strings approved as proposed").
    enum Copy {
        static let endNow = "End now"
    }

    enum Metrics {
        /// The line-to-act rung. `topGap` is the host's to apply — the six hosts place the section
        /// in six different columns, exactly as `HomeCarriedStandingCard.Metrics.topGap` is.
        static let gap: CGFloat = 14
        static let topGap: CGFloat = 18
        /// The fade the section leaves with — inside the house 140–420ms band (CLAUDE.md,
        /// Animation Rules). Named here, next to the drawing, and used by the hosts' callers.
        static let fadeDuration: Double = 0.28
    }
}

extension TitheTypography {
    /// Local alias so `sessionActiveBlock`'s "View terms"/"End early" quiet
    /// text can cite the exact 15px Medium role `Tithe Tabs.dc.html:107-108`
    /// specifies (`font-weight:500;font-size:15px`) without inventing a new
    /// named token for two call sites — reuses the already-registered
    /// `Handoff.bodyMedium` (15pt Medium) 03-PRIMITIVES-adjacent token rather
    /// than a raw `.system(size:15)`.
    static var bodyMedium15: Font { Handoff.bodyMedium }
}

// `#Preview` is NOT implicitly DEBUG-only — it expands in Release too, so a preview
// that names the `#if DEBUG` `ScreenFixtures` breaks the Release build exactly the way
// a property default did. The previews stay fixture-driven; the fence is what keeps
// them out of Release (integration plan Part 1, Task 1).
#if DEBUG
#Preview("homeFailure") {
    RedesignHomeScreen(state: .shieldFailure,
                       content: ScreenFixtures.homeContent(for: .shieldFailure),
                       dateLabel: ScreenFixtures.homeStandardDateLabel,
                       monogram: ScreenFixtures.homeMonogram)
}

#Preview("obDayTen") {
    RedesignHomeScreen(state: .idle,
                       content: ScreenFixtures.homeContent(for: .idle),
                       fitnessStanding: .alert,
                       dateLabel: ScreenFixtures.homeStandardDateLabel,
                       monogram: ScreenFixtures.homeMonogram)
}
#endif
