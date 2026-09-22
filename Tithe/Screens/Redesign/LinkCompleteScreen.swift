import SwiftUI

// MARK: - LinkCompleteScreen
//
// Redesign Phase 3 (`_claude_code/screens/03-branches.md`: `linkComplete`). Router-only — see
// `LinkCheckingScreen`'s header note for the boundary trace, same shape.
//
// FD-2 (resolved per this batch's dispatch): one account + the "I will move the money myself"
// agreement row, per the frame — `Tithe Prototype.dc.html`'s `case 'linkComplete'`: `headline:
// 'Chase Checking, ending 4289.', sub: 'Tithe looks. It never touches.', footnoteTight: true,
// rows: [{ label: 'I will move the money myself when a Tithe is due.', value: 'Agreed', hasNote:
// false, tone: 'rgba(245,241,234,0.72)' }], footnote: 'Tithe watches for the transfer and
// records it when it arrives. It cannot move money on your behalf.', cta: 'Continue'` (routes to
// `paywall`, `linked = true`). ONE row, ONE account — not a list of accounts, matching FD-2.
//
// Layout: `rows` is `flex:1, min-height:0` (`Tithe Prototype.dc.html:354`) — it fills all
// remaining vertical space and top-aligns its (single) row inside that space, so the footnote
// (immediately following it in the DOM, `footnoteTight` giving it `margin-top:0` rather than
// the default auto-push) ends up visually LOW on screen — pushed down by the rows container's
// own trailing empty space, not by its own margin. Reproduced here with an explicit
// `Spacer(minLength: 0)` between the row and the footnote rather than relying on `footnoteTight`
// alone (SwiftUI has no flex `margin-top:auto` primitive to invert).
struct LinkCompleteScreen: View {
    var primaryAction: () -> Void = {}
    var backAction: () -> Void = {}
    /// Ruling S7 (Task 5 fix round 1). The requesting state must show, not only live in the
    /// model: while a bridge request is in flight the pill goes dead. Default keeps every
    /// fixture-route render pixel-identical. No `showsLater` here: this screen never had a
    /// Later action.
    var isPrimaryEnabled: Bool = true
    /// Audit A1 (2026-09-22, STAGED, unlanded). The account the live route just linked, drawn in
    /// the headline slot through `headline(institution:type:mask:)` (PROPOSED P-68). Default `nil`
    /// keeps the fixture route (`DebugScreenRouter`'s bare `LinkCompleteScreen()`) on `Copy.headline`
    /// so the `linkComplete` capture stays byte-identical. The live route decides what it passes:
    /// an account, or `nil` when none is on record, in which case it renders the sub-line alone
    /// with an empty headline slot (absence over fabrication) — see `RedesignLinkFlow.swift`.
    var account: LinkedAccount? = nil
    /// Live-route signal (`RedesignLinkFlow` passes `true` when it holds a live bridge). With
    /// `account == nil` on the live route the headline slot is left EMPTY rather than drawing the
    /// fixture bank; on the fixture route (`false`, the default) `Copy.headline` still draws.
    var isLiveRoute: Bool = false
    /// U-10 (UX audit group 3, PROPOSAL 2026-09-20). True only while `complete()` is in flight.
    /// Default keeps every fixture-route render pixel-identical.
    var isWorking: Bool = false

    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, contentTop: .standard, gutter: .dense, justify: .top) {
                VStack(alignment: .leading, spacing: 0) {
                    head
                    Spacer().frame(height: Metrics.gap)
                    TitheFactCell(label: Copy.rowLabel, value: Copy.rowValue, style: .tile, emphasis: .label, tone: .soft)
                    Spacer(minLength: 0)
                    Text(Copy.footnote)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                        .titheLineBox(.subtitleSmall)
                }
            }
            TitheOnboardingSpineChrome(index: nil, backAction: backAction)
            bottomCTA
        }
    }

    /// PROPOSED P-68 (audit A1, 2026-09-22; pending review, not brand-locked). The headline
    /// template "<Institution> <Type>, ending <mask>." built from the linked account's own facts,
    /// the exact shape the fixture literal `Copy.headline` already has. Reuses
    /// `RedesignObligationMapping.accountLabel(institution:type:)` for the "Chase Checking" pair.
    static func headline(institution: String, type: String, mask: String) -> String {
        RedesignObligationMapping.accountLabel(institution: institution, type: type) + ", ending " + mask + "."
    }

    /// Fixture route: the fixture literal. Live route: the member's own account, or nothing
    /// (`nil` leaves the headline slot empty). Pure, so the fallback is pinned directly.
    static func resolvedHeadline(account: LinkedAccount?, isLiveRoute: Bool, fixture: String) -> String? {
        if let account {
            return headline(institution: account.institutionName, type: account.accountType, mask: account.accountMask)
        }
        return isLiveRoute ? nil : fixture
    }

    private var headlineText: String? {
        Self.resolvedHeadline(account: account, isLiveRoute: isLiveRoute, fixture: Copy.headline)
    }

    private var head: some View {
        VStack(alignment: .leading, spacing: Metrics.headGap) {
            if let headlineText {
                Text(headlineText)
                    .font(TitheTypography.headlineBold)
                    .tracking(TitheTypography.RedesignTracking.headlineBold)
                    .foregroundStyle(TitheColors.creamInk)
                    .titheLineBox(.headlineBold)
            }
            Text(Copy.sub)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                .titheLineBox(.subLarge)
                // `Tithe Prototype.dc.html:869` gives the sub a measure: `subMeasure: stmt ?
                // '30ch' : (centeredFlow ? '28ch' : '33ch')`. `case 'linkComplete'` carries
                // `rows` so `stmt` is false; not in `centeredFlow`.
                .frame(maxWidth: TitheSubMeasure.standard.points, alignment: .leading)
        }
    }

    private var bottomCTA: some View {
        TithePillButton(Copy.cta, enabled: isPrimaryEnabled, isWorking: isWorking, action: primaryAction)
            .padding(.horizontal, TitheGroundScreen<EmptyView>.Metrics.gutterValue(for: .dense))
            .padding(.bottom, TitheSpacing.contentBottom)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea()
    }

    private enum Copy {
        static let headline = "Chase Checking, ending 4289."
        static let sub = "Tithe looks. It never touches."
        // Embedded `\n` at the reference's own observed break — see `AmountFutureScreen.Copy.
        // sub`'s doc comment for why (SwiftUI greedy wrap vs `text-wrap:pretty`).
        static let rowLabel = "I will move the money myself when\na Tithe is due."
        /// "Agreed" — `TitheMicroLabel(.value)` rung (Futura 12/0.16em uppercase), matching
        /// `TitheFactCell(emphasis: .label)`'s own trailing-value treatment. Tone `.soft`
        /// (0.66) resolves the spec's literal `rgba(245,241,234,0.72)` to the nearest ladder
        /// rung — same "reuse the named tone unless the literal is materially different"
        /// judgment `TitheStepsList`'s own `.tabActive` reuse already made (0.66 vs 0.72 is an
        /// 8% relative difference on a trailing micro-value, not a new-tone-worthy gap).
        static let rowValue = "Agreed"
        static let footnote = "Tithe watches for the transfer and records it when it arrives. It cannot move money on your behalf."
        static let cta = "Continue"
    }

    private enum Metrics {
        static let headGap: CGFloat = 11
        static let gap: CGFloat = 28
    }
}

#Preview("linkComplete") {
    LinkCompleteScreen()
}
