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
    /// Phase 9b — `Tithe Tabs.dc.html:98`'s `habitsBound`, which
    /// `Tithe Prototype.dc.html:1315` sets on `homeActiveBound` and nowhere
    /// else. A STATE of the active-session card, not a second card: the two
    /// existing terms cells, "View terms" and "End early" all stay exactly
    /// where they are and a third cell appears below them.
    var habitsBound: Bool = false
    /// Step 2, Task 8 (the founder's v2, `H2b Home.jpg`): `.actionOutstanding` is one rank and two
    /// pictures. False draws H2 (the transfer is open), true draws H2b (the 7 days passed): the same
    /// layout, its own photograph, the record as the hero, and the lapsed card's two lines. Carried
    /// here rather than as a state because the resolver ranks the two together.
    var outstandingIsLapsed: Bool = false
    /// Step 2, Task 10 (D4, addendum 36): H7's two forms. False draws the matched form her board
    /// draws ("reached %@" + "Settled"); true, a transfer settled on the member's word with no
    /// match, draws "moved to %@" + "On your word". The container passes
    /// `ObligationSurface.settledRecede`'s own `attested` bool.
    var settledIsAttested: Bool = false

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
    private var showsPhoto: Bool { Self.photoTreatment(for: state) == .fullBleed }

    /// Step 2, Task 6 (the handoff home screenshots and the v2 rulings). How a state carries its
    /// member photograph: not at all (H1), in a 150pt rounded frame under the date on the three
    /// decision states that speak of money or a read that failed (H6, H7, H9; Playbook: "Never
    /// full-bleed behind a question about money"), or full-bleed behind the content (every other
    /// state). H2 and H2b (`.actionOutstanding`) are FULL-BLEED: the founder's v2 screens
    /// `H2 Home.jpg` and `H2b Home.jpg` draw them so, where the handoff board pictures
    /// `H2 Complete transfer.png` and `H2b The 7 days passed.png` had them framed.
    /// 2026-09-29: the pictures were opened one by one before this table was written.
    enum PhotoTreatment: Equatable { case none, framed, fullBleed }

    static func photoTreatment(for state: RedesignHomeState) -> PhotoTreatment {
        switch state {
        case .shieldFailure:
            return .none
        case .transferPending, .transferSettled, .unreadable:
            return .framed
        case .actionOutstanding, .sessionActive, .startingSoon, .justReclaimed,
             .upcomingRelevant, .empty, .idle:
            return .fullBleed
        }
    }

    /// The catalog name of the state's photograph (`homePhoto-<slot>`, imported from the handoff's
    /// `boards/assets/photos/user-<slot>.webp` by `scripts/import-handoff-photos.py`), or nil where
    /// the state carries none. Slots follow the atlas ids: H2 outstanding, H2b lapsed, H3 active,
    /// H4 soon, H5 reclaimed, H6 pending, H7 settled, H8 upcoming, H9 unreadable, H10 empty, H11
    /// idle (`h11f`) and carried (`h11c`), H12 the Day-10 alert (idle + `.alert`).
    static func photoAsset(for state: RedesignHomeState,
                           standing: RedesignFitnessStanding = .none,
                           isLapsed: Bool = false) -> String? {
        let slot: String
        switch state {
        case .shieldFailure: return nil
        case .actionOutstanding: slot = isLapsed ? "h2b" : "h2"
        case .sessionActive: slot = "h3"
        case .startingSoon: slot = "h4"
        case .justReclaimed: slot = "h5"
        case .transferPending: slot = "h6"
        case .transferSettled: slot = "h7"
        case .upcomingRelevant: slot = "h8"
        case .unreadable: slot = "h9"
        case .empty: slot = "h10"
        case .idle:
            slot = standing == .alert ? "h12" : (standing == .carried ? "h11c" : "h11f")
        }
        return "homePhoto-\(slot)"
    }

    /// Where the framed photograph sits in its frame. H9's lamb is low in its tall source
    /// (`user-h9.webp`, 389x692): the board picture `H9 Unreadable.png` matched against the
    /// asset at every offset (2026-09-29) lands 41pt above the centred fit. H6 and H7 match centred.
    /// The map's own `view.y` for h9 (-26.9) is in the board editor's units and did not reproduce
    /// the picture, so the measured figure is used.
    static func framedPhotoOffset(for state: RedesignHomeState) -> CGFloat {
        state == .unreadable ? Metrics.unreadablePhotoOffsetY : 0
    }

    /// Step 2, Task 8. Her v2 H2 and H2b draw the full-bleed photograph at the screen's width,
    /// top-aligned: matched against `rulings-v2/H2b Home.jpg` and `H2 Home.jpg` at every scale and
    /// offset (2026-09-29), the best fit is scale 1.0 of the width at top 0 (correlation 0.99 and
    /// 0.93), where filling the screen's height drew the photograph 1.45x too large. The other
    /// full-bleed states keep their fill until their own tasks measure them.
    static func photoFitsWidth(for state: RedesignHomeState) -> Bool {
        state == .actionOutstanding
    }

    private var photoAssetName: String? {
        Self.photoAsset(for: state, standing: fitnessStanding, isLapsed: outstandingIsLapsed)
    }

    /// The framed photograph's asset, only on the framed states.
    private var framedPhotoAsset: String? {
        Self.photoTreatment(for: state) == .framed ? photoAssetName : nil
    }

    /// "`showRecord: hs !== 'shield failure' && hs !== 'empty' && hs !== 'unreadable'`".
    ///
    /// Step 2, Task 8: `.actionOutstanding` draws its record INSIDE its own column (as the hero, or
    /// as the card under the transfer), so the shared card below the column never draws there.
    /// Step 2, Task 9: H3 (`.sessionActive`) draws no record card; neither her v2 `H3 Active.jpg`
    /// nor the board's H3 has one.
    /// Step 2, Task 10: H7 (`.transferSettled`) draws its record card inside its own column, 32pt
    /// under the Done pill (the board's `gap:22px` plus the card's `margin-top:10px`).
    /// Step 2, Task 11: H8 (`.upcomingRelevant`) draws its record card inside its own column too,
    /// 18pt under the Upcoming card (the board's `gap:18px`).
    /// Step 2, Task 12, fix round 1 (controller ruling): H12 (`.idle` on this screen, always with
    /// the alert standing) draws no record card; the board's `H12 Carried alert.png` has none under
    /// the alert card. With that, no state this screen renders draws the shared card here; the
    /// three bespoke states (`.startingSoon`, `.justReclaimed`, `.transferPending`) draw their own.
    private var showsRecord: Bool {
        state != .shieldFailure && state != .empty && state != .unreadable
            && state != .actionOutstanding && state != .sessionActive && state != .transferSettled
            && state != .upcomingRelevant && state != .idle
            && content.hasReclaimedRecord
    }

    /// Step 2, Tasks 8 and 9. The states whose column is TOP-anchored at a measured height rather
    /// than bottom-aligned in the retired board's 472pt region: H2 and H2b at their hero's line,
    /// H3 at the board's content top. The value is the gap under the date row.
    /// Step 2, Task 10: H7 is top-anchored too, directly under its framed photograph (which the
    /// column draws first), at the board's `gap:22px`; so its value is the gap under the photograph.
    /// Step 2, Task 11: H9 the same way as H7 (framed photograph, then the column at `gap:22px`);
    /// H8 and H10 at the board's column top under their photograph slots (344pt and 404pt).
    /// Step 2, Task 12: H12 (`.idle` here, which this screen draws only with the alert standing)
    /// at the board's column top under its 340pt slot (284pt).
    static func topAnchoredBlockGap(for state: RedesignHomeState) -> CGFloat? {
        switch state {
        case .actionOutstanding: return Metrics.outstandingBlockGap
        case .sessionActive: return Metrics.activeBlockGap
        case .transferSettled, .unreadable: return Metrics.statusModuleGap
        case .upcomingRelevant: return Metrics.upcomingBlockGap
        case .empty: return Metrics.emptyBlockGap
        case .idle: return Metrics.alertIdleBlockGap
        case .shieldFailure, .startingSoon, .justReclaimed, .transferPending:
            return nil
        }
    }

    /// Step 2, Task 9. The height of the board's photograph slot on H3 (`Home Workbench.dc.html`:
    /// `position:relative;height:360px`, the photograph `object-fit:cover`, `user-map.json` view
    /// 0,0: centred), or nil where the state keeps its full-screen masked photograph.
    /// Step 2, Task 11: H8's slot is 400pt and H10's 460pt (same board, same view 0,0).
    static func boardPhotoSlotHeight(for state: RedesignHomeState) -> CGFloat? {
        switch state {
        case .sessionActive: return Metrics.activePhotoSlotHeight
        case .upcomingRelevant: return Metrics.upcomingPhotoSlotHeight
        case .empty: return Metrics.emptyPhotoSlotHeight
        case .idle: return Metrics.alertIdlePhotoSlotHeight
        default: return nil
        }
    }

    /// The state block's region: the source's fixed 472pt, less the framed photograph (and the
    /// gap under it) on a framed state, so the block's bottom edge does not move.
    private var regionHeightForStateBlock: CGFloat {
        framedPhotoAsset == nil
            ? Metrics.stateBlockMinHeight
            : Metrics.stateBlockMinHeight - Metrics.framedPhotoTopGap - TitheFramedPhoto.Metrics.height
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

                // Task 6: the framed photograph sits under the date on H6/H7/H9. It takes its
                // height out of the state block's own region below, so the block keeps its
                // bottom-anchored position and nothing else on the screen moves.
                if let framed = framedPhotoAsset {
                    TitheFramedPhoto(assetName: framed, verticalOffset: Self.framedPhotoOffset(for: state))
                        .padding(.top, Metrics.framedPhotoTopGap)
                        .padding(.horizontal, Metrics.gutter)
                }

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
                // Step 2, Task 7 (H1). The text-led state is TOP-anchored, not bottom-aligned in
                // the 472pt region: the handoff draws its eyebrow at 140pt from the screen top
                // (`Home Workbench.dc.html:56`, `padding:140px 28px 0`), the README's "Content top:
                // 150px on text-led states" rung. Same block and same entrance, other anchor.
                if state == .shieldFailure {
                    VStack(alignment: .leading, spacing: 0) {
                        if entranceRise {
                            if hasRisen {
                                stateBlock
                                    .transition(.opacity.combined(with: .offset(y: Metrics.stateBlockRise)))
                            }
                        } else {
                            stateBlock
                        }
                    }
                    .padding(.top, Metrics.textLedBlockGap)
                    .padding(.horizontal, Metrics.gutter)
                    .onAppear {
                        guard entranceRise else { return }
                        withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.stateBlockRiseDuration),
                                                            reduceMotion: reduceMotion)) {
                            hasRisen = true
                        }
                    }
                } else if let topGap = Self.topAnchoredBlockGap(for: state) {
                    // Step 2, Task 8 (the founder's v2, `H2 Home.jpg` / `H2b Home.jpg`). TOP-anchored
                    // like H1: the hero's line starts at the same height on both pictures (its
                    // figure's ink at 306pt), and the transfer card and the record follow it down.
                    // When there is no hero at all, the card rises to that height.
                    // Step 2, Task 9: H3 the same way, at the board's content top (312pt).
                    VStack(alignment: .leading, spacing: 0) {
                        if entranceRise {
                            if hasRisen {
                                stateBlock
                                    .transition(.opacity.combined(with: .offset(y: Metrics.stateBlockRise)))
                            }
                        } else {
                            stateBlock
                        }
                    }
                    .padding(.top, topGap)
                    .padding(.horizontal, Metrics.gutter)
                    .onAppear {
                        guard entranceRise else { return }
                        withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.stateBlockRiseDuration),
                                                            reduceMotion: reduceMotion)) {
                            hasRisen = true
                        }
                    }
                } else {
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
                .frame(height: regionHeightForStateBlock, alignment: .bottom)
                .padding(.horizontal, Metrics.gutter)
                .onAppear {
                    guard entranceRise else { return }
                    withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.stateBlockRiseDuration),
                                                        reduceMotion: reduceMotion)) {
                        hasRisen = true
                    }
                }
                }

                noticeLine

                standingCard
                    .padding(.horizontal, Metrics.gutter)

                // Step 2, Task 12: the one record card, carrying P-108 (her "Comparison line" rule),
                // where the retired board's translucent card stood. Fix round 1: H12 draws none.
                if showsRecord {
                    HomeRecordCard(figure: content.reclaimedThisMonthLabel, comparison: content.recordComparisonLabel)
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
        if let slotHeight = Self.boardPhotoSlotHeight(for: state) {
            // Step 2, Task 9 (H3): the board's photograph slot and its own gradient, with no
            // full-screen scrim or grain over it (the board draws neither on H3).
            HomeBoardPhoto(assetName: photoAssetName, height: slotHeight)
                .frame(maxHeight: .infinity, alignment: .top)
                .allowsHitTesting(false)
        } else {
            maskedPhotoLayer
        }
    }

    @ViewBuilder
    private var maskedPhotoLayer: some View {
        ZStack {
            if let name = photoAssetName, UIImage(named: name) != nil, Self.photoFitsWidth(for: state) {
                // Step 2, Task 8: H2 and H2b draw the photograph at the screen's width from the
                // top (402 x 603 for the 461 x 692 source), as her v2 pictures do.
                Image(name)
                    .resizable()
                    .scaledToFit()
                    .containerRelativeFrame(.horizontal)
                    .mask(photoMask)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .accessibilityHidden(true)
            } else if let name = photoAssetName, UIImage(named: name) != nil {
                Image(name)
                    .resizable()
                    .scaledToFill()
                    .containerRelativeFrame(.horizontal)
                    .mask(photoMask)
                    // Decorative: the photograph carries no information, and VoiceOver would read
                    // its catalog name ("homePhoto-h3"). Task 6 review, fixed in Task 7.
                    .accessibilityHidden(true)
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

    /// Playbook chrome (Step 2): the header is the date alone, top left. No icon, no monogram.
    private var headerRow: some View {
        RedesignHomeDateHeader(label: dateLabel)
            .frame(maxWidth: .infinity, alignment: .leading)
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

    /// H1, Screen Time off (step 2, Task 7; `H1 Screen Time off.png`, markup
    /// `Home Workbench.dc.html:56`). Four elements, left-aligned, 18pt apart: the eyebrow (Futura
    /// 12, 0.16em, caps, 60%), the statement (Bold 46 / 0.98, -0.03em; the `\n` keeps the board's
    /// "Screen Time / access is off." break), P-96 (Roman 20 / 1.35 at 75%), and "Restore access"
    /// as the glass pill (8pt more above it: `margin-top:8px`). No photograph (`photoTreatment`
    /// `.none`); the tab bar is the screen's own or, live, the shell's.
    ///
    /// The eyebrow stays (the handoff's note: "Eyebrow kept: the state can't be inferred"), and
    /// The body line is the one the handoff added "so the state explains itself" (P-96, step 2
    /// rulings, addendum 36); it supersedes the FD-85 cut of the older sub line, which stays cut.
    private var shieldFailureBlock: some View {
        VStack(alignment: .leading, spacing: Metrics.textLedGap) {
            TitheMicroLabel(Copy.failureEyebrow, variant: .value, tone: .flat, ink: TitheDark.ink60)
            Text(Copy.failureHeadline)
                .font(TitheTypography.homeStatementHeadline)
                .tracking(TitheTypography.RedesignTracking.homeStatementHeadline)
                .foregroundStyle(TitheDark.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(Copy.failureBody)
                .font(TitheTypography.homeStatementBody)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.homeStatementBody)
                .fixedSize(horizontal: false, vertical: true)
            TithePillButton(Copy.failureCTA, style: .glass, action: restoreAccess)
                .padding(.top, Metrics.textLedPillExtraGap)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - H2 and H2b (step 2, Task 8; the founder's v2, rulings 2026-09-29)

    /// What stands at the top of `.actionOutstanding`. Her words (H2): "The hero is the reclaimed
    /// figure ("1h 30m / reclaimed") when a session ended within the last 120 s. Otherwise the
    /// month's record moves up to become the hero, as on H2b." (H2b): "The hero is the month's
    /// record with its comparison line." The 120 s rule is `RedesignHomeMapping
    /// .outstandingHeroSeconds`, which leaves `outstandingReclaimedLabel` empty past it. With no
    /// record either, there is no hero and the card rises to its place.
    enum OutstandingHero: Equatable { case reclaimed, record, none }

    static func outstandingHero(reclaimedLabel: String, recordLabel: String, isLapsed: Bool) -> OutstandingHero {
        if !isLapsed && !reclaimedLabel.isEmpty { return .reclaimed }
        return RedesignHomeContent.showsReclaimedBlock(value: recordLabel) ? .record : .none
    }

    /// H2: "Below it, the record card with its comparison line." Only under the reclaimed hero:
    /// when the record IS the hero it is not stated twice.
    static func showsRecordCardUnderTransfer(hero: OutstandingHero, recordLabel: String) -> Bool {
        hero == .reclaimed && RedesignHomeContent.showsReclaimedBlock(value: recordLabel)
    }

    /// The transfer card's words, per picture. H2: "amount, "to %@" (P-97), "Reclaiming starts
    /// again once you move it." and a "Complete transfer" pill". H2b: "the amount, "to %@", "The 7
    /// days passed." (Medium), the P-99 body and a "Complete transfer" pill". A gift keeps today's
    /// gift CTA and, inside its window, today's gift note (revision "Reading"). CORRECTED in fix
    /// round 1: a gift past its window reads H2b too (P-114 and P-99; "Confirm on my word" is
    /// offered to it there, FD-130(b)) — the earlier "a gift never lapses" was wrong.
    struct TransferCardCopy: Equatable {
        let destinationLine: String
        /// H2b's first line (P-114); nil on H2.
        let firstLine: String?
        let body: String
        let cta: String
    }

    static func transferCardCopy(isLapsed: Bool, isGift: Bool, destination: String) -> TransferCardCopy {
        TransferCardCopy(
            destinationLine: Copy.destinationLine(destination: destination),
            firstLine: isLapsed ? Copy.lapsedFirstLine : nil,
            body: isLapsed ? Copy.lapsedBody : Copy.blockingNote(isGift: isGift),
            cta: Copy.obligationCTA(isGift: isGift)
        )
    }

    /// The column: the hero (or none), ONE transfer card, the notice module when a notice is
    /// open, and the record card under the card only while the reclaimed figure is the hero.
    /// "Start reclaiming" is not here: it does not show while a transfer is open (her H2 rule).
    private var actionOutstandingBlock: some View {
        let hero = Self.outstandingHero(reclaimedLabel: content.outstandingReclaimedLabel,
                                        recordLabel: content.reclaimedThisMonthLabel,
                                        isLapsed: outstandingIsLapsed)
        let words = Self.transferCardCopy(isLapsed: outstandingIsLapsed, isGift: content.obligationIsGift,
                                          destination: content.destination)
        return VStack(alignment: .leading, spacing: 0) {
            switch hero {
            case .reclaimed:
                outstandingHeroFigure(content.outstandingReclaimedLabel, label: Copy.reclaimedLabel, comparison: "")
                Spacer().frame(height: Metrics.outstandingModuleGap)
            case .record:
                outstandingHeroFigure(content.reclaimedThisMonthLabel, label: Copy.reclaimedThisMonthLabel,
                                      comparison: content.recordComparisonLabel)
                Spacer().frame(height: Metrics.outstandingModuleGap)
            case .none:
                EmptyView()
            }
            transferCard(words)
            if !notice.isEmpty {
                outstandingNoticeModule
                    .padding(.top, Metrics.outstandingNoticeGap)
            }
            if Self.showsRecordCardUnderTransfer(hero: hero, recordLabel: content.reclaimedThisMonthLabel) {
                outstandingRecordCard
                    .padding(.top, Metrics.outstandingModuleGap)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The hero: Bold 64 at -0.04em (measured on both v2 pictures: 46pt digit ink, "42h 18m"
    /// 227pt wide), its word at 17 / 75% (the board's `font-size:17px`), and P-108 under the
    /// record at 14 / 60% when both months have data.
    private func outstandingHeroFigure(_ figure: String, label: String, comparison: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(figure)
                .font(TitheTypography.homeHeroFigure)
                .tracking(TitheTypography.RedesignTracking.homeHeroFigure)
                .foregroundStyle(TitheDark.ink)
                .lineLimit(1)
                .minimumScaleFactor(Metrics.heroMinimumScale)
            Spacer().frame(height: Metrics.heroLabelGap)
            Text(label)
                .font(TitheTypography.bodyMedium)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.bodyMedium)
            if RedesignHomeContent.showsComparison(value: comparison) {
                Spacer().frame(height: Metrics.heroComparisonGap)
                Text(comparison)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheDark.ink60)
                    .titheLineBox(.subtitleSmall)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// ONE transfer card on the surface (`TitheDark.tile`, radius 22, padding 22; the board's
    /// `background:#2E1F13;border-radius:22px;padding:22px`). The amount at Bold 30, P-97 at 16 /
    /// 75%, the note (H2, full ink) or P-114 Medium over P-99 at 75% (H2b), then the glass pill.
    /// The U-12 line ("N days left to move it.", P-60, final) keeps its place under the destination
    /// line on H2 when the record carries one (founder, 2026-09-29, T addendum 40, reversing fix
    /// round 1's ruling B); H2b (the seven days have passed) never draws it, and the B4 sheet keeps
    /// its own line.
    private func transferCard(_ words: TransferCardCopy) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(content.outstandingAmountLabel)
                .font(TitheTypography.homeTitleHeadline)
                .tracking(TitheTypography.RedesignTracking.homeTitleHeadline)
                .foregroundStyle(TitheDark.ink)
                .titheLineBox(.homeTitleHeadline)
            Spacer().frame(height: Metrics.cardAmountGap)
            Text(words.destinationLine)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.bodySmall)
                .fixedSize(horizontal: false, vertical: true)
            if !outstandingIsLapsed, !content.outstandingWindowLabel.isEmpty {
                Spacer().frame(height: Metrics.cardLineGap)
                Text(content.outstandingWindowLabel)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheDark.ink75)
                    .titheLineBox(.bodySmall)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer().frame(height: Metrics.cardNoteGap)
            if let firstLine = words.firstLine {
                Text(firstLine)
                    .font(TitheTypography.linkMedium16)
                    .foregroundStyle(TitheDark.ink)
                    .titheLineBox(.bodySmall)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer().frame(height: Metrics.cardLineGap)
            }
            Text(words.body)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(words.firstLine == nil ? TitheDark.ink : TitheDark.ink75)
                .titheLineBox(.bodySmall)
                .fixedSize(horizontal: false, vertical: true)
            Spacer().frame(height: Metrics.cardPillGap)
            // The card's pill opens B4 as a sheet (`HomeView`, `isPresentingFulfill`). The closure
            // plays nothing, so the pill keeps its own `.action` acknowledgement.
            TithePillButton(words.cta, style: .glass, action: completeTransfer)
        }
        .padding(Metrics.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Metrics.cardRadius).fill(TitheDark.tile))
    }

    /// The board's notice module (`H2 Complete transfer`: `background:#2E1F13;border-radius:18px;
    /// padding:18px 20px;font-weight:500;font-size:17px`), holding the one-render notice
    /// `HomeView.applyObligationResult` writes. Shown once, then retired by the latch.
    private var outstandingNoticeModule: some View {
        Text(notice)
            .font(TitheTypography.Handoff.labelStrong)
            .foregroundStyle(TitheDark.ink)
            .titheLineBox(.bodyMedium)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, Metrics.noticeModulePadV)
            .padding(.horizontal, Metrics.noticeModulePadH)
            .background(RoundedRectangle(cornerRadius: Metrics.noticeModuleRadius).fill(TitheDark.tile))
            .accessibilityLabel(notice)
            .onAppear(perform: onNoticeShown)
    }

    /// The record card under H2's card: the one shared `HomeRecordCard` (step 2, Task 9). Task 8
    /// drew its word at 16 / 75% and P-108 at 14 / 60%; her v2 H2 draws both at the board's 17 and
    /// 15 (the two lines measure 145pt and 116pt wide on `H2 Home.jpg`, as on `H4 Starting
    /// soon.png`), so H2 takes the shared card with every other record card.
    private var outstandingRecordCard: some View {
        HomeRecordCard(figure: content.reclaimedThisMonthLabel, comparison: content.recordComparisonLabel)
    }

    /// H3 Active (step 2, Task 9). The build reference is the founder's v2 `rulings-v2/H3
    /// Active.jpg`; the board's H3 markup (`Home Workbench.dc.html`) states the numbers her picture
    /// keeps. Her words: "P-100 sits above the countdown, which reads "1h 27m / left to reclaim".
    /// The two cells are "14 apps / shielded" (the red edge stays) and "$40 / to %@ if ended
    /// early" (P-101). Links: "View terms" and "End early"." The countdown is a DURATION, never a
    /// clock (her durations rule); `activeRemainingLabel` is `LedgerNarrative.formatDuration`, the
    /// same arithmetic as `TitheType.fmtDur`.
    ///
    /// Column (the board's, `gap:22px`): P-100 (Medium 22 at 80%), the figure (Bold 84) with
    /// "left to reclaim" 4pt under it (Roman 18 at 75%), the two cells, the links (Medium 16 at
    /// 70%, 28pt apart). No record card on this state.
    private var sessionActiveBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(content.activeHeadline)
                .font(TitheTypography.homeProtectedLine)
                .foregroundStyle(TitheDark.ink80)
                .titheLineBox(.homeProtectedLine)
                .fixedSize(horizontal: false, vertical: true)
            Spacer().frame(height: Metrics.activeLineToFigure)
            VStack(alignment: .leading, spacing: 0) {
                Text(content.activeRemainingLabel)
                    .font(TitheTypography.homeActiveFigure)
                    .tracking(TitheTypography.RedesignTracking.homeActiveFigure)
                    .foregroundStyle(TitheDark.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Metrics.heroMinimumScale)
                Spacer().frame(height: Metrics.activeFigureToCaption)
                Text(Copy.remainingLabel)
                    .font(TitheTypography.bodyLarge)
                    .foregroundStyle(TitheDark.ink75)
                    .titheLineBox(.homeFigureCaption)
            }
            .accessibilityElement(children: .combine)
            // Plan 4 (ruling H4): an empty value is an absent cell — no countable apps, or a
            // member off the Future path (the shipped `activeAppCount`/`futureStakeText` rules).
            if !content.appsShieldedLabel.isEmpty || !content.futureIfEndedLabel.isEmpty {
                Spacer().frame(height: Metrics.activeModuleGap)
                HStack(alignment: .top, spacing: Metrics.activeCellGap) {
                    if !content.appsShieldedLabel.isEmpty {
                        activeCell(value: content.appsShieldedLabel, label: Copy.shieldedLabel, marksShield: true)
                    }
                    if !content.futureIfEndedLabel.isEmpty {
                        // Her rule, carried from Task 5's review: the stake names the member's
                        // CURRENT path's destination (`stakeDestination`), never the receding
                        // record's.
                        activeCell(value: content.futureIfEndedLabel,
                                   label: Copy.stakeIfEndedLabel(destination: content.stakeDestination),
                                   marksShield: false)
                    }
                }
                // The board's grid stretches both cells to the taller one.
                .fixedSize(horizontal: false, vertical: true)
            }
            if habitsBound {
                Spacer().frame(height: Metrics.boundCellGap)
                boundHabitsCell
            }
            Spacer().frame(height: Metrics.activeModuleGap)
            HStack(spacing: Metrics.activeLinkGap) {
                // Row A9. Both are quiet links; neither closure plays a haptic of its own, so the
                // tap lands in `HomeQuietLink`. `viewTerms` lifts the shield cover (the cover IS the
                // terms); `endEarly` is the shield's own route, `requestUnlockOptions()`, so E1 is
                // the next screen exactly as from the shield's "Unlock options" (her H3 ruling).
                HomeQuietLink(title: Copy.viewTerms, action: viewTerms)
                HomeQuietLink(title: Copy.endEarly, action: endEarly)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// One of H3's two cells (`background:#2E1F13;border-radius:18px;padding:18px;gap:6px`): the
    /// figure at Bold 30 (-0.02em), the line at Roman 15 / 75%. The shielded cell carries the red
    /// edge, which marks the shield and nothing else (her red-edge rule).
    private func activeCell(value: String, label: String, marksShield: Bool) -> some View {
        VStack(alignment: .leading, spacing: Metrics.activeCellLineGap) {
            Text(value)
                .font(TitheTypography.homeTitleHeadline)
                .tracking(TitheTypography.RedesignTracking.homeCellFigure)
                .foregroundStyle(TitheDark.ink)
                .lineLimit(1)
                .minimumScaleFactor(Metrics.heroMinimumScale)
            Text(label)
                .font(TitheTypography.Handoff.body)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.homeCellLabel)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Metrics.activeCellPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: Metrics.activeCellRadius).fill(TitheDark.tile))
        .overlay(alignment: .leading) {
            if marksShield { HomeShieldEdge() }
        }
        .clipShape(RoundedRectangle(cornerRadius: Metrics.activeCellRadius))
        .accessibilityElement(children: .combine)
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

    /// H12, idle with the carried standing past its alert day (step 2, Task 12; the board's
    /// `H12 Carried alert.png`, `Home Workbench.dc.html` H12). This screen draws `.idle` only with
    /// the alert standing (`RedesignHomeFlow`; `obDayTen` on the router); plain idle is
    /// `HomeIdleScreen`. The 340pt photograph slot, then the column at 284pt: the statement (Bold 46,
    /// "Your time is still / yours."), `gap:16px`, the glass "Start reclaiming". The alert card
    /// follows through `standingCard`, and nothing under it (fix round 1: no record card, as drawn).
    private var idleBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            statementHeadline(Copy.idleHeadline)
            Spacer().frame(height: Metrics.idleColumnGap)
            // Fix round 1 (ruling R-Y). `startReclaiming` is `HomeView.beginSetupFlow`, which
            // plays `TitheHaptics.action()` itself (`HomeView.swift:1411`) — and still must, since
            // the shipped heroes call it too. So the pill defers, exactly as the four Task 1 sites
            // do. The invariant that proves it now reaches this supplier (`RedesignHomeActions`,
            // `HomeView.swift:344`), which is the boundary round 0's one-hop scan could not see.
            // Step 2, Task 12: the board's glass tone.
            TithePillButton(Copy.startReclaimingCTA, style: .glass, haptic: .none, action: startReclaiming)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// H7 Settled (step 2, Task 10). The build reference is the founder's v2 `rulings-v2/H7 Settled
    /// matched.jpg`, the numbers the board's H7 markup (`Home Workbench.dc.html`): the framed
    /// photograph, then (`gap:22px`) the figure Bold 64 at -0.03em and 85% ("Recedes: figure at
    /// 85% cream"), 10pt under it the line (Roman 22 at 70%), 14pt under that the small line
    /// (Futura 12 caps at 55%), then the quiet-tone "Done" (cream 8%, no stroke) and the record
    /// card 32pt under the pill.
    ///
    /// D4, her two forms (`settledLines`): matched reads "reached %@" + "Settled"; attested without
    /// a match reads "moved to %@" + "On your word".
    private var transferSettledBlock: some View {
        let lines = Self.settledLines(attested: settledIsAttested, destination: content.destination)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text(content.settledFigureLabel)
                    .font(TitheTypography.homeHeroFigure)
                    .tracking(TitheTypography.RedesignTracking.homeStatusFigure)
                    .foregroundStyle(TitheDark.ink85)
                    .lineLimit(1)
                    .minimumScaleFactor(Metrics.heroMinimumScale)
                Spacer().frame(height: Metrics.statusFigureGap)
                Text(lines.main)
                    .font(TitheTypography.homeSettledLine)
                    .foregroundStyle(TitheDark.ink70)
                    .titheLineBox(.homeSettledLine)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer().frame(height: Metrics.statusFigureGap + Metrics.settledSmallLineMargin)
                TitheMicroLabel(lines.small, variant: .value, tone: .flat, ink: TitheDark.ink55)
            }
            .accessibilityElement(children: .combine)
            Spacer().frame(height: Metrics.statusModuleGap)
            // `Home Workbench.dc.html`, H7: `height:56px;background:rgba(245,241,234,0.08)`, no
            // stroke: the handoff's quiet tone ("step away"), not the retired board's 0.40 outline.
            TithePillButton(Copy.doneCTA, style: .quietTone, action: done)
            if content.hasReclaimedRecord {
                Spacer().frame(height: Metrics.statusModuleGap + Metrics.settledRecordMargin)
                HomeRecordCard(figure: content.reclaimedThisMonthLabel, comparison: content.recordComparisonLabel)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// D4 (addendum 36). Matched: "reached %@" + "Settled". Attested without a match:
    /// "moved to %@" + "On your word". `attested` comes from `ObligationSurface.settledRecede`
    /// (`ObligationSurface.swift:11,43`), read-only.
    static func settledLines(attested: Bool, destination: String) -> (main: String, small: String) {
        attested
            ? (String(format: Copy.movedToFormat, destination), Copy.onYourWord)      // P-115, P-107
            : (String(format: Copy.reachedFormat, destination), Copy.settled)         // P-106, "Settled"
    }

    /// H10 (`Home Workbench.dc.html`, H10; her v2 `rulings-v2/H10 Empty.jpg`). One column under the
    /// 460pt photograph slot at `gap:18px`: the statement, the glass "Start reclaiming", and P-76
    /// (Roman 17 at 60%, `margin-top:48px`). No other module: a member with no record has no record
    /// card, and nothing here is drawn as a zero. D5: P-76 is reworded to "Your first reclaimed
    /// time starts the count." (before this task the sub was a sibling 64pt under a bottom-aligned
    /// box, the retired board's layout).
    private var emptyBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            statementHeadline(Copy.emptyHeadline)
            Spacer().frame(height: Metrics.statementGap)
            // Ruling R-Y: see `idleBlock`. The board's pill is the glass tone (`rgba(168,200,230,
            // 0.2)` with a 1.5pt stroke at 0.7), as H1's "Restore access".
            TithePillButton(Copy.startReclaimingCTA, style: .glass, haptic: .none, action: startReclaiming)
            Spacer().frame(height: Metrics.statementGap + Metrics.emptySubMargin)
            Text(Copy.emptySub)
                .font(TitheTypography.bodyMedium)
                .foregroundStyle(TitheDark.ink60)
                .titheLineBox(.homeRecordLabel)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// H9 (`Home Workbench.dc.html`, H9; the board picture `H9 Unreadable.png`). The framed
    /// photograph, then the column at `gap:22px`: the headline (Bold 44 at -0.03em), the sub (Roman
    /// 20 / 1.35 at 75%) and "Try again" as the quiet-tone pill (cream 8%, no stroke, as H7's
    /// "Done"). Her ruling: H9 ranks above Upcoming and Settled, so history that cannot be read is
    /// never drawn as empty: the sub is Clarity's L3 line, reused (`RedesignClarityScreen.Copy
    /// .unreadableSub`), and there is no record card and no zero.
    private var unreadableBlock: some View {
        VStack(alignment: .leading, spacing: Metrics.statusModuleGap) {
            Text(Copy.unreadableHeadline)
                .font(TitheTypography.displayHeadline)
                .tracking(TitheTypography.RedesignTracking.homeSoonHeadline)
                .foregroundStyle(TitheDark.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(Copy.unreadableSub)
                .font(TitheTypography.homeStatementBody)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.homeStatementBody)
                .fixedSize(horizontal: false, vertical: true)
            TithePillButton(Copy.tryAgainCTA, style: .quietTone, action: tryAgain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - The obligation notice (row A3, ruling R-B)

    /// ONE caption line under the state block, `TitheDark.ink62` / `subtitleSmall` — the plan's
    /// §3 row. Slice 5's own rule: drawn once, cleared on the next refresh, never a modal and
    /// never a control. It states a fact about money that did not move; it does not judge.
    ///
    /// Step 2, Task 8: `.actionOutstanding` draws its notice as the board's solid module inside its
    /// own column (`outstandingNoticeModule`), so the caption stays out of that state.
    @ViewBuilder
    private var noticeLine: some View {
        if !notice.isEmpty && state != .actionOutstanding {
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

    // MARK: - H8 Upcoming (row A5, ruling R-C; rebuilt to the board and her v2 in step 2, Task 11)

    /// H8 (`Home Workbench.dc.html`, H8; her v2 `rulings-v2/H8 Upcoming.jpg`): idle with a
    /// scheduled session ahead. The statement, the glass "Start reclaiming", the Upcoming card and
    /// the record card, one column at `gap:18px` (the Upcoming card's own `margin-top:10px` on
    /// top). The record card carries P-108 whenever both months have data (her "Comparison line"
    /// rule and her H8 ruling). No session ahead, no card (Do-NOT #8).
    private var upcomingBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            statementHeadline(Copy.idleHeadline)
            Spacer().frame(height: Metrics.statementGap)
            // Ruling R-Y: see `idleBlock`. The board's pill is the glass tone (`rgba(168,200,230,
            // 0.2)` with a 1.5pt stroke at 0.7), as H1's "Restore access".
            TithePillButton(Copy.startReclaimingCTA, style: .glass, haptic: .none, action: startReclaiming)
            if content.hasUpcoming {
                Spacer().frame(height: Metrics.statementGap + Metrics.upcomingCardMargin)
                upcomingCell
            }
            if content.hasReclaimedRecord {
                Spacer().frame(height: Metrics.statementGap)
                HomeRecordCard(figure: content.reclaimedThisMonthLabel, comparison: content.recordComparisonLabel)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The board's statement (H1, H5, H8, H10: Bold 46 at -0.03em, `line-height:0.98`, drawn at the
    /// face's natural line as `homeStatementHeadline` says).
    private func statementHeadline(_ text: String) -> some View {
        Text(text)
            .font(TitheTypography.homeStatementHeadline)
            .tracking(TitheTypography.RedesignTracking.homeStatementHeadline)
            .foregroundStyle(TitheDark.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// The Upcoming card, the one shared drawing (`HomeScheduledCard`, below; H8 here, H11 in
    /// `HomeIdleScreen`). It is the reach to the Schedule tab: it calls `viewTerms`, which the
    /// container answers by selecting Schedule when no session runs (`HomeView.redesignActions`),
    /// her Task 9 ruling after H4's "View terms".
    private var upcomingCell: some View {
        HomeScheduledCard(title: content.upcomingTitle, action: { viewTerms() })
    }

    // MARK: - Carried Fitness standing (a SECTION, not a resolver branch)

    @ViewBuilder
    private var standingCard: some View {
        switch fitnessStanding {
        case .alert:
            // Step 2, Task 12 (H12, the board's `H12 Carried alert.png`): the solid surface, the
            // figure in its own unit with "carried N days" beside it, and the row that opens B8
            // (FD-6: what it opens stays as ruled). The butter card is retired with the old board.
            HomeCarriedAlertCard(
                remainingLabel: content.carriedRemainingLabel,
                windowLabel: content.carriedWindowLabel,
                rowLabel: Copy.settleAnotherWay,
                action: {
                    // Row A9. The one tappable standing card; `carriedAlertTap` itself only opens a
                    // destination (`RedesignHomeActions.carriedAlertTap`) and plays nothing, so the
                    // acknowledgement lands here and cannot double.
                    TitheHaptics.tap()
                    carriedAlertTap()
                }
            )
            .padding(.top, Metrics.alertCardTopGap)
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

    // MARK: - The one derived string, exposed for a by-value pin

    /// `Copy.completeTransferNote`, and nothing else in `Copy`, readable from the test target.
    /// (CORRECTED 2026-09-21: "nothing else" held until the Home gift card's four selectors were
    /// given the same kind of window, directly below this one. STAGED, unlanded.)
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

    // MARK: - The four path-aware selectors, exposed for a by-value pin
    //
    // Home gift card (plan 2026-09-21-home-gift-card, Task 1; STAGED, unlanded). The plan's pin
    // reads `Copy.destinationLine(isGift:)` and its three siblings directly; `Copy` is `private`
    // (the house pattern, see above), so these forward them at internal visibility exactly as
    // `outstandingTransferNote` does. They mint nothing and render nothing. The cards still draw
    // `Copy`'s own functions.
    //
    // Step 2 (2026-09-29, rulings addendum 36): `destinationLine` and `settledLine` take the one
    // resolved destination instead of `isGift`, and `stakeIfEndedLabel` (P-101) joins them.
    static func destinationLine(destination: String) -> String { Copy.destinationLine(destination: destination) }
    static func stakeIfEndedLabel(destination: String) -> String { Copy.stakeIfEndedLabel(destination: destination) }
    static func obligationCTA(isGift: Bool) -> String { Copy.obligationCTA(isGift: isGift) }
    static func blockingNote(isGift: Bool) -> String { Copy.blockingNote(isGift: isGift) }
    static func settledLine(destination: String) -> String { Copy.settledLine(destination: destination) }
    /// "reclaimed this month", the record card's word, for `HomeRecordCard` (step 2, Task 9).
    static var reclaimedThisMonthLabel: String { Copy.reclaimedThisMonthLabel }
    /// "View terms", for H4's link in `HomeCommitFlowLayout` (step 2, Task 9).
    static var viewTermsTitle: String { Copy.viewTerms }
    /// "End early" (P-79), for S5's link, which takes the same route (step 3, Task 3).
    static var endEarlyTitle: String { Copy.endEarly }
    /// P-97's "to %@", for S5's stake line (step 3, Task 3): one destination form on both screens.
    static func destinationLine(_ destination: String) -> String { String(format: Copy.toDestinationFormat, destination) }
    /// The record card's comparison line (P-108), forwarded for `RedesignHomeMapping
    /// .recordComparisonLine` (the one composer) and its pin.
    static func recordComparisonLine(duration: String, month: String) -> String {
        String(format: Copy.recordMonthFormat, duration, month)
    }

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
        /// P-96 (step 2 rulings, addendum 36; H1 body). Drawn by `shieldFailureBlock` since step 2
        /// Task 7, at 75%. The same words are FINAL on `GateScreenTimeScreen.Copy.sub`.
        static let failureBody = "Tithe needs Screen Time access to shield your time. Nothing is shielded until it is back on."

        static let reclaimedLabel = "reclaimed"
        /// P-97 (step 2 rulings, addendum 36; H2, H2b card): the destination line, filled by
        /// `DestinationNaming.destination` through `RedesignHomeContent.destination`. Replaces
        /// "to Future" (and the unlanded P-64a "to Philanthropy": a gift's destination is its
        /// cause name, from the same resolver).
        static let toDestinationFormat = "to %@"
        /// P-114 (step 2 rulings, addendum 36; H2b card, first line, Medium). Drawn by
        /// `transferCard` since step 2 Task 8.
        static let lapsedFirstLine = "The 7 days passed."
        /// P-99 (step 2 rulings, addendum 36; H2b card): "P-99 replaces P-49". Moved here from the
        /// retired `ObLapsedScreen.Copy.sub` in Task 8, when H2b became this screen's card.
        static let lapsedBody = "It stays open until you move it or confirm on your word. Reclaiming starts again once it does."
        /// Copy test, Task 3 (FD-85, ruling R-C13, 2026-09-16). This read
        /// "Complete the transfer you set." — the pill immediately below it
        /// (`completeTransferCTA`, "Complete transfer") in prose, over a card that
        /// already prints the amount and `toDestinationFormat` (P-97; `toFuture` until step 2). What the card did NOT say is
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

        /// Step 2, Task 9 (H3): her words, "the countdown, which reads "1h 27m / left to
        /// reclaim"". The existing shield string (`CopyBank.Shield.dialSubtitle`, the S5 dial's
        /// caption), named rather than re-typed; it replaces the retired board's "remaining".
        static var remainingLabel: String { CopyBank.Shield.dialSubtitle }
        static let shieldedLabel = "shielded"
        /// P-101 (step 2 rulings, addendum 36; H3 stake cell). Replaces "Future if ended early".
        static let stakeIfEndedFormat = "to %@ if ended early"
        static let viewTerms = "View terms"
        static let endEarly = "End early"

        /// Step 2, Task 12 (Task 11 review): the board's and her v2's wrap, "Your time is still /
        /// yours.", embedded as `failureHeadline`'s is. Not a width cap: `statementHeadline` has
        /// none and the column is 346pt, where "Your time is still" fits (about 300pt at Bold 46).
        /// SwiftUI's `Text` avoids a one-word last line (the system's standard line-break strategy
        /// pushes a word down so "yours." is not alone), which drew "Your time is / still
        /// yours.". The copy pins normalise `\n` to a space, so the words are unchanged.
        static let idleHeadline = "Your time is still\nyours."
        static let startReclaimingCTA = "Start reclaiming"

        /// P-106 (step 2 rulings, addendum 36; H7 matched). Replaces "reached Future" (and the
        /// unlanded P-66a "reached Philanthropy").
        static let reachedFormat = "reached %@"
        /// P-115, her P-106b (step 2 rulings, addendum 36; D4; H7 attested). Drawn by
        /// `transferSettledBlock` through `settledLines` since step 2 Task 10.
        static let movedToFormat = "moved to %@"
        /// P-107 (step 2 rulings, addendum 36; D4; H7 attested, small line). Drawn since Task 10.
        static let onYourWord = "On your word"
        static let settled = "Settled"
        static let doneCTA = "Done"

        static let emptyHeadline = "Start with what your attention is worth."
        /// P-76 (step 2 rulings, addendum 36; D5; H10): "P-76 stays, reworded". Replaces
        /// "Your first session starts the count."
        static let emptySub = "Your first reclaimed time starts the count."

        /// Step 2, Task 11: the board's own wrap ("We can't read / your Tithe history / right
        /// now.", `text-wrap:pretty` in the markup, which SwiftUI's greedy wrap does not do: it
        /// breaks after "your" and strands "now."). The break is embedded, as `failureHeadline`'s
        /// is; the copy pins normalise `\n` to a space, so the words are unchanged.
        static let unreadableHeadline = "We can't read\nyour Tithe history\nright now."
        /// Clarity's L3 line, reused (her H9 ruling: "so unreadable never reads as empty"). One
        /// source: `RedesignClarityScreen.Copy.unreadableSub`, not a second copy of the words.
        static var unreadableSub: String { RedesignClarityScreen.Copy.unreadableSub }
        static let tryAgainCTA = "Try again"

        static let settleAnotherWay = "Keep it open, or settle it another way"

        static let reclaimedThisMonthLabel = "reclaimed this month"
        /// P-108 (step 2 rulings, addendum 36; the record card, on every record card whenever
        /// both months have data). Composed by `RedesignHomeMapping.recordComparisonLine` into
        /// `RedesignHomeContent.recordComparisonLabel`; drawn on H2 and H2b since Task 8, and by
        /// Tasks 9 to 12 on their states' cards.
        static let recordMonthFormat = "%@ in %@"

        // Step 2 rulings (addendum 36): every destination line takes the ONE resolved destination
        // (`DestinationNaming.destination`, a gift's cause name included), which supersedes the
        // unlanded P-64a / P-66a gift words. P-65a (the gift's note) and the gift CTA are unchanged
        // here: her table does not cover them.
        static func destinationLine(destination: String) -> String { String(format: toDestinationFormat, destination) }
        static func stakeIfEndedLabel(destination: String) -> String { String(format: stakeIfEndedFormat, destination) }
        static func obligationCTA(isGift: Bool) -> String { isGift ? CopyBank.Obligation.giveCTA : completeTransferCTA }
        static func blockingNote(isGift: Bool) -> String {
            isGift ? "Reclaiming starts again once you give it." : completeTransferNote
        }
        static func settledLine(destination: String) -> String { String(format: reachedFormat, destination) }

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
        // MARK: step 2, Task 11 (H8, H9, H10; `Home Workbench.dc.html`, measured against her v2
        // pictures at 402pt)

        /// H8's Upcoming card's own `margin-top:10px` on the column's `gap:18px`. The card's own
        /// numbers live on `HomeScheduledCard.Metrics` since Task 12 (one drawing for H8 and H11).
        static let upcomingCardMargin: CGFloat = 10
        /// The column's `gap:18px` on H8 and H10.
        static let statementGap: CGFloat = 18
        /// H8's photograph slot (`height:400px`) and its column's `margin-top:-56px`: the column
        /// starts at 344pt. H10's slot is 460pt, its column at 404pt. The block gap is measured
        /// under the date row, as H2's and H3's are.
        static let upcomingPhotoSlotHeight: CGFloat = 400
        static let upcomingContentTop: CGFloat = upcomingPhotoSlotHeight - 56
        static let upcomingBlockGap: CGFloat = upcomingContentTop - headerTop
            - TitheTypography.LineBox.microValue.height
        static let emptyPhotoSlotHeight: CGFloat = 460
        static let emptyContentTop: CGFloat = emptyPhotoSlotHeight - 56
        static let emptyBlockGap: CGFloat = emptyContentTop - headerTop
            - TitheTypography.LineBox.microValue.height
        /// P-76's own `margin-top:48px` on H10, on top of the column's `gap:18px`.
        static let emptySubMargin: CGFloat = 48

        // MARK: step 2, Task 12 (H12; `Home Workbench.dc.html`, H12)

        /// H12's photograph slot (`height:340px`) and its column's `margin-top:-56px`: 284pt.
        static let alertIdlePhotoSlotHeight: CGFloat = 340
        static let alertIdleContentTop: CGFloat = alertIdlePhotoSlotHeight - 56
        static let alertIdleBlockGap: CGFloat = alertIdleContentTop - headerTop
            - TitheTypography.LineBox.microValue.height
        /// The column's `gap:16px` (statement to pill).
        static let idleColumnGap: CGFloat = 16
        /// The alert card under the pill: the column's `gap:16px` plus its own `margin-top:8px`.
        static let alertCardTopGap: CGFloat = 16 + 8

        // MARK: step 2, Task 9 (H3; the board's H3 markup, measured against her v2 picture
        // `rulings-v2/H3 Active.jpg` at 402pt, 2026-09-29)

        /// The board's photograph slot (`height:360px`) and its column's `margin-top:-48px`: the
        /// column starts at 312pt, where P-100's line box starts (its cap at 316pt on her picture).
        static let activePhotoSlotHeight: CGFloat = 360
        static let activeContentTop: CGFloat = 312
        static let activeBlockGap: CGFloat = activeContentTop - headerTop
            - TitheTypography.LineBox.microValue.height
        /// The column's `gap:22px` between P-100, the figure, the cells and the links.
        static let activeModuleGap: CGFloat = 22
        /// P-100 to the figure, and the figure to "left to reclaim". The board's `gap:22px` and
        /// `gap:4px` around a `line-height:0.95` figure; measured on her v2 picture instead, where
        /// the figure's digits sit 2pt higher than those two gaps put them (capture 1: "2" ink at
        /// 367pt against her 365.3, "left to reclaim" already at her 448). So 2pt moves from above
        /// the figure to below it, and nothing else moves.
        static let activeLineToFigure: CGFloat = 18
        static let activeFigureToCaption: CGFloat = 4
        /// The two cells: `grid-template-columns:1fr 1fr;gap:12px`, `border-radius:18px;
        /// padding:18px;gap:6px`.
        static let activeCellGap: CGFloat = 12
        static let activeCellRadius: CGFloat = 18
        static let activeCellPadding: CGFloat = 18
        static let activeCellLineGap: CGFloat = 6
        /// The links: `gap:28px`.
        static let activeLinkGap: CGFloat = 28

        // MARK: step 2, Task 10 (H7; the board's H7 markup, `Home Workbench.dc.html`)

        /// The column's `gap:22px` (photograph, figure group, pill, record card).
        static let statusModuleGap: CGFloat = 22
        /// The figure group's `gap:10px`.
        static let statusFigureGap: CGFloat = 10
        /// The small line's own `margin-top:4px`.
        static let settledSmallLineMargin: CGFloat = 4
        /// The record card's own `margin-top:10px`.
        static let settledRecordMargin: CGFloat = 10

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
        /// Step 2, Task 6: the gap under the date before a framed photo. The board draws the frame
        /// 24pt under the date row (`H7 Settled.png`: date line box ends at 72pt, frame top at 96pt).
        static let framedPhotoTopGap: CGFloat = 24
        /// Measured against `H9 Unreadable.png` at 402pt width, 2026-09-29.
        static let unreadablePhotoOffsetY: CGFloat = -41
        /// Step 2, Task 8: 28, the handoff's column (`Home Workbench.dc.html`: the date at
        /// `left:28px`, every state's column `padding:0 28px`; the v2 pictures draw the date's and
        /// the hero's ink from 29.3pt). Was 26, 2pt left of the board on every standard state
        /// (Task 7's review). One shared figure, so the header and every standard column move
        /// together.
        static let gutter: CGFloat = 28

        // MARK: step 2, Task 8 (H2 and H2b, the founder's v2; measured at 402pt on `H2 Home.jpg`
        // and `H2b Home.jpg`, 2026-09-29, the board's markup where it states a number)

        /// The hero's line top from the screen top: its figure's ink starts at 306pt on both
        /// pictures, 0.12em (7.7pt) under the line top of a Bold 64.
        static let outstandingContentTop: CGFloat = 298
        static let outstandingBlockGap: CGFloat = outstandingContentTop - headerTop
            - TitheTypography.LineBox.microValue.height
        /// The figure's word, 6pt under the figure's line (ink at 372.7pt).
        static let heroLabelGap: CGFloat = 6
        /// The comparison line (P-108) under the hero's word (ink at 403.3pt on H2b).
        static let heroComparisonGap: CGFloat = 8
        /// At accessibility sizes the one-line figure scales down rather than wrap.
        static let heroMinimumScale: CGFloat = 0.5
        /// Hero to card, card to record: 20 (H2 card 411 to 619, record 640 to 766).
        static let outstandingModuleGap: CGFloat = 20
        static let outstandingNoticeGap: CGFloat = 12
        /// The transfer card: `border-radius:22px;padding:22px` (board), the amount's line to
        /// P-97's 2pt, P-97 to the note 12pt, the lapsed card's two lines 6pt, the note to the pill 20.
        static let cardRadius: CGFloat = 22
        static let cardPadding: CGFloat = 22
        static let cardAmountGap: CGFloat = 2
        static let cardLineGap: CGFloat = 6
        static let cardNoteGap: CGFloat = 12
        static let cardPillGap: CGFloat = 20
        /// The notice module: `border-radius:18px;padding:18px 20px` (board).
        static let noticeModuleRadius: CGFloat = 18
        static let noticeModulePadV: CGFloat = 18
        static let noticeModulePadH: CGFloat = 20
        /// The date row's top, from the real screen top (`.ignoresSafeArea()` renders the column
        /// behind the status bar). Was `62 + 18` (`Tithe Tabs.dc.html:55,61`, the retired board):
        /// the step 2 handoff draws the date at `top:58px` on every Home state
        /// (`Home Workbench.dc.html`, `left:28px;top:58px`), and the old 80 put every standard
        /// state's content 22pt low (Task 6: frames at 118pt against the board's 96pt). Step 2,
        /// Task 7: the one shared figure, `RedesignHomeDateHeader.top`.
        static let headerTop: CGFloat = RedesignHomeDateHeader.top
        static let stateBlockMinHeight: CGFloat = 472
        /// Step 2, Task 7 (H1): the text-led content top, 140pt from the screen top
        /// (`Home Workbench.dc.html:56`, `padding:140px 28px 0`), less the date row above it.
        static let textLedContentTop: CGFloat = 140
        static let textLedBlockGap: CGFloat = textLedContentTop - headerTop
            - TitheTypography.LineBox.microValue.height
        /// `gap:18px` between H1's four elements, and the pill's own `margin-top:8px` on top.
        static let textLedGap: CGFloat = 18
        static let textLedPillExtraGap: CGFloat = 8
        /// The gap above the record card on H12. Step 2, Task 12 (DATED CORRECTION, 2026-09-29):
        /// 40, H11's record section (`Home Workbench.dc.html`, H11: `padding:40px 28px 0`); it was
        /// 56, the retired board's spacer (`Tithe Tabs.dc.html:265`).
        static let recordCardGap: CGFloat = 40
        /// The content column's own bottom clip — flush with `TitheTabBar`'s
        /// `.standard` top edge, reusing that style's own height constant
        /// rather than a second literal, so the two can't drift apart. See
        /// the dated comment on the content `VStack`'s `.frame(height:...)`
        /// call above for the measurement this is based on.
        static let contentRegionHeight: CGFloat = frameHeight - TitheTabBar.Metrics.height(for: .standard)
    }
}

// MARK: - HomeCarriedStandingCard (fix plan A Task 2, row A4; rulings R-D, R-AA, R-AB)

/// The carried Fitness standing, days 0 to 6. Step 2, Task 12 (DATED CORRECTION, 2026-09-29):
/// rebuilt to the handoff board's H11 Carried (`Home Workbench.dc.html`; `H11 Carried.png`): the
/// solid surface (`TitheDark.tile`, radius 22, `padding:20px 22px`, `gap:10px`, no stroke), the
/// figure "7,000" Bold 30 with "of 10,000" Roman 20 at 70% beside it and "CARRIED" at 60% on the
/// right, "steps delivered" Roman 15 at 75%, the 5pt track in glass blue on cream 15% ("Blue track,
/// native units, no colour judgement"), and "2 days remaining" Roman 15 at 60%. It was the retired
/// board's outlined card (`Tithe Tabs.dc.html:241-255`).
///
/// **ONE implementation, two hosts** (ruling R-AA): `HomeIdleScreen` (H11 carried, under the pill)
/// and the standard screen's standing section. **Every string arrives as DATA** (ruling R-AB):
/// `RedesignHomeMapping` composes them from `CopyBank.Home`; nothing member-facing is minted here.
struct HomeCarriedStandingCard: View {
    /// "7,000 of 10,000": today's delivered count and the daily obligation
    /// (`CopyBank.Home.carriedProgressFormat`). The host gates the card on this being non-empty, so
    /// it never draws a zeroed placeholder (Do-NOT #8). Its leading figure is drawn Bold.
    let progressLabel: String
    /// "steps delivered": the unit (`LedgerNarrative.movementUnit`) and `CopyBank.Home.deliveredCaption`.
    let deliveredLabel: String
    /// delivered / target, clamped at the call below. 0 is the ABSENT fraction.
    let fraction: Double
    /// "1 day remaining" — `CopyBank.Home.carriedWindowFormat`.
    let daysRemainingLabel: String
    /// `CopyBank.Home.carriedLabel`.
    let eyebrowLabel: String

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.lineGap) {
            HStack(alignment: .firstTextBaseline, spacing: Metrics.rowGap) {
                HomeStandingFigure.text(progressLabel)
                    .frame(maxWidth: .infinity, alignment: .leading)
                HomeMicroCaption(text: eyebrowLabel)
            }
            Text(deliveredLabel)
                .font(TitheTypography.Handoff.body)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.homeCellLabel)
            // A 5pt track: delivered against owed and nothing else. No colour judgement, nothing
            // that reads as owed or as failure (law 2, Do-NOT #7); the fill is glass blue, "yours".
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(TitheDark.ink.opacity(Metrics.trackOpacity))
                    Capsule()
                        .fill(TitheColors.skye)
                        .frame(width: geo.size.width * min(1, max(0, fraction)))
                }
            }
            .frame(height: Metrics.trackHeight)
            .accessibilityHidden(true)
            Text(daysRemainingLabel)
                .font(TitheTypography.Handoff.body)
                .foregroundStyle(TitheDark.ink60)
                .titheLineBox(.homeCellLabel)
        }
        .padding(.vertical, Metrics.padV)
        .padding(.horizontal, Metrics.padH)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Metrics.radius).fill(TitheDark.tile))
        .accessibilityElement(children: .combine)
    }

    /// `Home Workbench.dc.html`, H11 Carried. `topGap` is the host's to apply: the column's
    /// `gap:16px` plus the card's own `margin-top:8px`.
    enum Metrics {
        static let topGap: CGFloat = 16 + 8
        static let padV: CGFloat = 20
        static let padH: CGFloat = 22
        static let radius: CGFloat = 22
        static let lineGap: CGFloat = 10
        static let rowGap: CGFloat = 12
        static let trackHeight: CGFloat = 5
        static let trackOpacity: Double = 0.15
    }
}

// MARK: - HomeCarriedAlertCard (step 2, Task 12; H12)

/// The carried standing past its alert day, H12 (`H12 Carried alert.png`; `Home Workbench.dc.html`
/// H12): the solid surface, radius 22, `padding:20px 22px`, `gap:14px`. Row one: the figure in its
/// own unit ("3,000" Bold 30, "steps" Roman 20 at 70%) and "carried 10 days" (Futura 12 caps at 60%).
/// Row two: "Keep it open, or settle it another way" (Medium 17) and the chevron. The whole card is
/// one button; it opens B8 as ruled (FD-6), which this view does not decide.
struct HomeCarriedAlertCard: View {
    /// "3,000 steps" (`LedgerNarrative.movementPhrase` over the remaining deficit).
    let remainingLabel: String
    /// "carried 10 days" (`CopyBank.Home.carriedDaysLabel`).
    let windowLabel: String
    /// "Keep it open, or settle it another way".
    let rowLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Metrics.rowGap) {
                HStack(alignment: .firstTextBaseline, spacing: Metrics.inlineGap) {
                    HomeStandingFigure.text(remainingLabel)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    HomeMicroCaption(text: windowLabel)
                }
                HStack(spacing: Metrics.inlineGap) {
                    Text(rowLabel)
                        .font(TitheTypography.Handoff.labelStrong)
                        .foregroundStyle(TitheDark.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    // The row's affordance, for the eye; the Button's label already reads the row.
                    Image(systemName: "chevron.right")
                        .font(.system(size: Metrics.chevronSize, weight: .regular))
                        .foregroundStyle(TitheDark.ink60)
                        .accessibilityHidden(true)
                }
            }
            .padding(.vertical, Metrics.padV)
            .padding(.horizontal, Metrics.padH)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Metrics.radius).fill(TitheDark.tile))
            .contentShape(RoundedRectangle(cornerRadius: Metrics.radius))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    enum Metrics {
        static let padV: CGFloat = 20
        static let padH: CGFloat = 22
        static let radius: CGFloat = 22
        static let rowGap: CGFloat = 14
        static let inlineGap: CGFloat = 12
        /// Fix round 1: sized by GLYPH height, not box. The board's chevron is a 12/24 path in a 20pt
        /// box at stroke 1.5, 11pt of ink on `H12 Carried alert.png` and `H11 Idle full.png`; SF
        /// `chevron.right` draws 0.85pt of ink per point (17pt at 20, measured), so 13 draws 11.
        static let chevronSize: CGFloat = 13
    }
}

// MARK: - HomeStandingFigure / HomeMicroCaption (step 2, Task 12)

/// A standing figure as the board draws it: the leading figure Bold 30 at -0.02em and the rest of
/// the same string Roman 20 at 70% ("7,000" + " of 10,000"; "3,000" + " steps"). The label is one
/// string from the mapping; this only splits it at its first space, so the words are unchanged and
/// VoiceOver reads the whole line.
enum HomeStandingFigure {
    static func parts(_ label: String) -> (figure: String, rest: String) {
        guard let space = label.firstIndex(of: " ") else { return (label, "") }
        return (String(label[..<space]), String(label[space...]))
    }

    static func text(_ label: String) -> Text {
        let (figure, rest) = parts(label)
        return Text(figure)
            .font(TitheTypography.homeTitleHeadline)
            .tracking(TitheTypography.RedesignTracking.homeCellFigure)
            .foregroundStyle(TitheDark.ink)
            + Text(rest)
            .font(TitheTypography.homeStatementBody)
            .foregroundStyle(TitheDark.ink70)
    }
}

/// Home's small tracked caps at 60% (Futura 12, 0.16em): "WHERE IT REDIRECTS", "CARRIED",
/// "CARRIED 10 DAYS" (`Home Workbench.dc.html`: `font-size:12px;letter-spacing:0.16em;
/// text-transform:uppercase;color:rgba(245,241,234,0.6)`). Stored sentence case, drawn uppercase
/// by the one micro-label primitive (`TitheMicroLabel`, the app's only uppercase voice).
struct HomeMicroCaption: View {
    let text: String

    var body: some View {
        TitheMicroLabel(text, variant: .value, tone: .flat, ink: TitheDark.ink60)
    }
}

// MARK: - HomeScheduledCard (step 2, Tasks 11 and 12)

/// The Upcoming card (`Home Workbench.dc.html`, H8 and H11: `background:#2E1F13;border-radius:18px;
/// padding:18px 20px;gap:12px`, "Upcoming" Roman 14 at 60%, the slot Medium 18, a 20pt chevron at
/// 60%, the two lines 4pt apart) with the 3pt red edge, which marks scheduled time and nothing else
/// (her red-edge rule). One drawing for H8 (`RedesignHomeScreen`) and H11 (`HomeIdleScreen`).
struct HomeScheduledCard: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button {
            TitheHaptics.tap()
            action()
        } label: {
            HStack(spacing: Metrics.rowGap) {
                VStack(alignment: .leading, spacing: Metrics.lineGap) {
                    Text(Copy.upcomingLabel)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheDark.ink60)
                        .titheLineBox(.homeStatusCellLabel)
                    Text(title)
                        .font(TitheTypography.labelMedium)
                        .foregroundStyle(TitheDark.ink)
                        .titheLineBox(.homeStatusCellValue)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                // Row R-AB: the chevron is the cell's affordance, drawn for the eye; the Button
                // already carries the lines as its label, so VoiceOver must not read a nameless
                // image after them.
                Image(systemName: "chevron.right")
                    .font(.system(size: Metrics.chevronSize, weight: .regular))
                    .foregroundStyle(TitheDark.ink60)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, Metrics.padV)
            .padding(.horizontal, Metrics.padH)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Metrics.radius).fill(TitheDark.tile))
            .overlay(alignment: .leading) { HomeShieldEdge() }
            .clipShape(RoundedRectangle(cornerRadius: Metrics.radius))
            .contentShape(RoundedRectangle(cornerRadius: Metrics.radius))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    enum Copy {
        /// P-116, FINAL (founder 2026-09-29, "2. 'upcoming' approved", register T addendum 39).
        /// The card's label as both the board and her v2 `H8 Upcoming.jpg` and `H11 Idle.jpg`
        /// draw it.
        static let upcomingLabel = "Upcoming"
    }

    enum Metrics {
        static let radius: CGFloat = 18
        static let padV: CGFloat = 18
        static let padH: CGFloat = 20
        static let rowGap: CGFloat = 12
        static let lineGap: CGFloat = 4
        /// Fix round 1: sized by GLYPH height, not box. The board's chevron is a 12/24 path in a 20pt
        /// box at stroke 1.5, 11pt of ink on `H12 Carried alert.png` and `H11 Idle full.png`; SF
        /// `chevron.right` draws 0.85pt of ink per point (17pt at 20, measured), so 13 draws 11.
        static let chevronSize: CGFloat = 13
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
                       dateLabel: ScreenFixtures.homeStandardDateLabel)
}

#Preview("obDayTen") {
    RedesignHomeScreen(state: .idle,
                       content: ScreenFixtures.homeContent(for: .idle),
                       fitnessStanding: .alert,
                       dateLabel: ScreenFixtures.homeStandardDateLabel)
}
#endif

/// The one Home header (Playbook chrome, Step 2): the date, tracked uppercase, and nothing else.
/// Futura 12 at 0.16em (`TitheTypography.microValue`), 85% ink. Every Home surface that draws its
/// own header (`RedesignHomeScreen`, `HomeIdleScreen`, `HomeCommitFlowLayout`) draws this.
struct RedesignHomeDateHeader: View {
    let label: String

    /// Where the date row starts, from the real screen top: 58pt, the handoff's `top:58px`
    /// (`design_handoff_tithe_launch/boards/Home Workbench.dc.html`, every Home state). Its
    /// Futura 12 / 1.20 line box then centres at 65pt, where `H1 Screen Time off.png`,
    /// `H7 Settled.png` and `H9 Unreadable.png` draw it. Step 2, Task 7: one figure for the
    /// standard column and `ObPendingScreen`.
    static let top: CGFloat = 58

    var body: some View {
        Text(label)
            .font(TitheTypography.microValue)
            .tracking(TitheTypography.RedesignTracking.microValue)
            .textCase(.uppercase)
            .foregroundStyle(TitheColors.statementInk.opacity(Metrics.inkOpacity))
            .titheLineBox(.microValue)
            .accessibilityAddTraits(.isHeader)
    }

    private enum Metrics {
        static let inkOpacity: Double = 0.85
    }
}

// MARK: - HomeRecordCard (step 2, Task 9)

/// The one record card: every Home state that draws the month's record as a card draws this one
/// (H2 under the transfer card, H4, H5; the later states' tasks move to it). The handoff board's
/// markup, identical on H4, H5, H7 and H11 (`Home Workbench.dc.html`):
/// `background:rgba(168,200,230,0.2);border:1.5px solid rgba(168,200,230,0.7);border-radius:22px;
/// padding:22px 22px 20px;gap:4px`, the figure Bold 30 at -0.03em on a 1.0 line, "reclaimed this
/// month" Roman 17 at 75%, and P-108 Roman 15 at 55% with `margin-top:10px`. Measured: 131.4pt
/// tall on `H4 Starting soon.png` with all three lines.
///
/// CSS lays the 1.5pt border OUTSIDE the padding (`content-box`), and `strokeBorder` draws inside
/// the shape, so the content is inset by the padding plus the stroke.
///
/// Her rule ("Comparison line"): "Whenever both months have data, P-108 ("%@ in %@") shows on the
/// record card, on every Home state that has one." An empty `comparison` is the "not both months"
/// answer, and then no line is drawn.
struct HomeRecordCard: View {
    let figure: String
    var comparison: String = ""
    /// Step 2, Task 12: H11 draws the record as its one display number, Bold 52 at -0.03em (the
    /// board's H11 markup; her v2). Every other state's card keeps Bold 30.
    var isDisplay: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(figure)
                .font(isDisplay ? TitheTypography.homeRecordDisplayFigure : TitheTypography.homeTitleHeadline)
                .tracking(isDisplay ? TitheTypography.RedesignTracking.homeRecordDisplayFigure
                                    : TitheTypography.RedesignTracking.homeTitleHeadline)
                .foregroundStyle(TitheDark.ink)
                .lineLimit(1)
                .minimumScaleFactor(Metrics.figureMinimumScale)
            Spacer().frame(height: Metrics.lineGap)
            Text(RedesignHomeScreen.reclaimedThisMonthLabel)
                .font(TitheTypography.bodyMedium)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.homeRecordLabel)
            if RedesignHomeContent.showsComparison(value: comparison) {
                Spacer().frame(height: Metrics.lineGap + Metrics.comparisonTopMargin)
                Text(comparison)
                    .font(TitheTypography.Handoff.body)
                    .foregroundStyle(TitheDark.ink55)
                    .titheLineBox(.homeCellLabel)
            }
        }
        .padding(.top, Metrics.topInset)
        .padding(.horizontal, Metrics.sideInset)
        .padding(.bottom, Metrics.bottomInset)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Metrics.radius)
                .fill(TitheDark.glassFill)
                .overlay(
                    RoundedRectangle(cornerRadius: Metrics.radius)
                        .strokeBorder(TitheDark.glassStroke, lineWidth: TitheDark.glassStrokeWidth)
                )
        )
        .accessibilityElement(children: .combine)
    }

    enum Metrics {
        static let radius: CGFloat = 22
        static let topInset: CGFloat = 22 + TitheDark.glassStrokeWidth
        static let sideInset: CGFloat = 22 + TitheDark.glassStrokeWidth
        static let bottomInset: CGFloat = 20 + TitheDark.glassStrokeWidth
        static let lineGap: CGFloat = 4
        static let comparisonTopMargin: CGFloat = 10
        /// At accessibility sizes the one-line figure scales down rather than wrap.
        static let figureMinimumScale: CGFloat = 0.5
    }
}

// MARK: - HomeBoardPhoto (step 2, Task 9)

/// The handoff board's photograph slot on the Home states it draws that way (H3 at 360pt, H4 and
/// H5 at 400pt): the member's photograph `object-fit:cover` at the screen's width, centred (the
/// slot map `user-map.json` gives h3, h4 and h5 the view 0,0), under the board's own gradient
/// `linear-gradient(180deg, rgba(34,22,12,0.6) 0%, rgba(34,22,12,0) 28%, rgba(34,22,12,0) 55%,
/// #22160C 100%)`, which is the ground at those four alphas. Decorative: hidden from VoiceOver.
struct HomeBoardPhoto: View {
    let assetName: String?
    let height: CGFloat
    /// Step 2, Task 12: where the photograph sits in its slot, from its centred fill. 0 for every
    /// slot except H11 carried's (`HomeIdleScreen.Metrics.carriedPhotoOffsetY`, measured).
    var verticalOffset: CGFloat = 0

    var body: some View {
        Color.clear
            .frame(height: height)
            .containerRelativeFrame(.horizontal)
            .overlay {
                if let assetName, UIImage(named: assetName) != nil {
                    Image(assetName)
                        .resizable()
                        .scaledToFill()
                        .offset(y: verticalOffset)
                        .accessibilityHidden(true)
                } else {
                    TitheDark.ground
                }
            }
            .overlay {
                LinearGradient(stops: Self.gradientStops, startPoint: .top, endPoint: .bottom)
            }
            .clipped()
            .accessibilityHidden(true)
    }

    static var gradientStops: [Gradient.Stop] {
        [
            .init(color: TitheDark.ground.opacity(0.6), location: 0),
            .init(color: TitheDark.ground.opacity(0), location: 0.28),
            .init(color: TitheDark.ground.opacity(0), location: 0.55),
            .init(color: TitheDark.ground, location: 1),
        ]
    }
}

// MARK: - HomeShieldEdge (step 2, Task 9)

/// The 3pt red edge. Her rule ("Red edge"): "the 3px red edge marks the shield: shielded apps and
/// scheduled time (the H3 shielded cell, the H8 and H11 Upcoming cards, Schedule). It never marks
/// money, state or a warning." The board: `position:absolute;left:0;top:14px;bottom:14px;
/// width:3px;border-radius:3px;background:#D32929`. Draw it as a leading overlay on the cell it
/// marks. Decorative: the cell's own words say "shielded".
struct HomeShieldEdge: View {
    var body: some View {
        RoundedRectangle(cornerRadius: Metrics.radius)
            .fill(TitheDark.red)
            .frame(width: Metrics.width)
            .padding(.vertical, Metrics.inset)
            .accessibilityHidden(true)
    }

    enum Metrics {
        static let width: CGFloat = 3
        static let radius: CGFloat = 3
        static let inset: CGFloat = 14
    }
}

// MARK: - HomeQuietLink (step 2, Task 9)

/// Home's quiet text link: "View terms" and "End early" on H3, "View terms" on H4. The board:
/// `font-weight:500;font-size:16px;color:rgba(245,241,234,0.7)` in a `normal` line box. Row A9:
/// the link plays the quiet tap itself; the closures it calls play nothing of their own.
///
/// U-3 (UX audit 2026-09-20): the drawn box is 19.2pt, so the tap and VoiceOver region grows by
/// `hitInset` above and below and cancels to net zero before layout (the house idiom,
/// `AuditContentBlocks.ratingPill`): 19.2 + 2 x 12.5 = 44.2pt, and nothing on screen moves.
struct HomeQuietLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button {
            TitheHaptics.tap()
            action()
        } label: {
            Text(title)
                .font(TitheTypography.linkMedium16)
                .foregroundStyle(TitheDark.ink70)
                .titheLineBox(.homeLink)
                .padding(.vertical, Metrics.hitInset)
                .contentShape(Rectangle())
                .contentShape(.accessibility, Rectangle())
                .padding(.vertical, -Metrics.hitInset)
        }
        .buttonStyle(.plain)
    }

    enum Metrics {
        static let hitInset: CGFloat = 12.5
    }
}
