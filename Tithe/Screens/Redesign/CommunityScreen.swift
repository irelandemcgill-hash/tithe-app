import SwiftUI
import UIKit

// MARK: - RedesignCommunityScreen (`commNormal` / `commQuiet`)
//
// Redesign Phase 8 (`_claude_code/screens/08-other-tabs.md`, the Community
// section). Ground truth `Tithe Tabs.dc.html:670-705` — its `isCommunity`
// block. Presence, not performance: nothing here is scored, ranked, reacted to
// with a count, or compared between members. The only number on the surface is
// how many people are reclaiming right now, which is a presence reading and
// not a score.
//
// REPORTED DIVERGENCE. `08-other-tabs.md` puts the presence figure FIRST and
// the "Members, this week." headline after it. The markup is the other way
// round: `:673` eyebrow "THIS WEEK", `:675` the Bold 30 headline, then `:683`
// the presence cell, then the feed. `reference/commNormal.png` shows the
// markup's order. Markup followed, per 07-DECISIONS §1.
//
// *(DATED CORRECTION 2026-09-16 — copy test, Task 2, finding 42.) The markup's eyebrow is now
// CUT (it repeated the headline's own words), so the shipped column opens on the Bold 30
// headline. The divergence above is recorded as it was reported; the order it describes no
// longer has an eyebrow in it, and `reference/commNormal.png` is a BASE reference against which
// this screen is now deliberately one label shorter.*
//
// `commQuiet` is the SAME column with `feed: []` (`:1552`) and the headline
// swapped to "Quiet, so far." (`:1549`), plus one sub line the normal state
// does not carry (`:676-679`). Nothing stands in for the absent feed: the
// share row simply follows the presence cell. The section's own words for why:
// "the feature works, there is simply nothing today."
//
// FD-8 (07-DECISIONS §6): any missing member name renders as "A member",
// sentence-cased at the start of a line. The fixture feed carries three real
// first names, so the fallback is exercised by `Fixture.displayName(_:)` and
// pinned rather than left as an untested branch.
//
// BOUNDARY: router-only visual. Nothing reads `CommunityService` or Firestore.
struct RedesignCommunityScreen: View {

    enum State: String {
        case normal, quiet
    }

    let state: State

    /// Other tabs plan (2026-09-13), Task 1. `.fixture` renders byte-identical to the screen's own
    /// `Fixture` literals below (each item's `byline` filled from `Fixture.displayName`, so the
    /// fixture route carries the same three names it always has); `RedesignCommunityMapping
    /// .items(posts:assetExists:)` supplies the live value, always `byline: nil` (ruling T8).
    var content: RedesignCommunityContent = .fixture
    /// Pushes the shipped `CommunityPieceReaderView` for the tapped piece (Task 2). No-op by
    /// default.
    var openItem: (String) -> Void = { _ in }
    /// Plan 7 Task 2, same shape as plans 4/6's screens.
    var showsTabBar: Bool = true
    var respectsBottomInset: Bool = false

    /// `Tithe Tabs.dc.html:1552` — `feed: quiet ? [] : [...]`. Nothing stands
    /// in for the absent feed. Pure, so the acceptance line is pinned on the
    /// derivation rather than on a rendered tree.
    ///
    /// Final review (Important 4): SINGLE-SOURCED. This took `(_ state:)` and answered off
    /// `Fixture`, which the body stopped rendering when Task 1 introduced `content` — so
    /// `OtherTabsPinTests` pinned a rule nothing drew. It now takes the body's own two inputs and
    /// the body calls it, so the pin and the pixels cannot diverge again.
    static func feedItems(state: State, content: RedesignCommunityContent) -> [RedesignCommunityContent.Item] {
        state == .quiet ? [] : content.items
    }

    /// `:1549` — `communityHeadline: quiet ? 'Quiet, so far.' : ...`.
    static func headline(_ state: State) -> String {
        state == .quiet ? Copy.quietHeadline : Copy.headline
    }

    /// `:676` — only the quiet state carries a sub line.
    static func sub(_ state: State) -> String? {
        state == .quiet ? Copy.quietSub : nil
    }

    /// `Tithe Prototype.dc.html:820` — every `comm*` node is the community tab.
    static let activeTab: TitheTabBar.Tab = .community

    var body: some View {
        TitheTabSurface(activeTab: Self.activeTab, showsTabBar: showsTabBar, respectsBottomInset: respectsBottomInset) {
            VStack(alignment: .leading, spacing: 0) {
                header
                // G19: `nil` hides the whole presence block — never a leftover gap-shaped hole.
                if let presenceCount = content.presenceCount {
                    Spacer().frame(height: Metrics.headerToPresence)
                    presence(presenceCount)
                }
                Spacer().frame(height: Metrics.presenceToFeed)
                feed
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(.top, Metrics.columnTop)
        }
    }

    /// `:672-680` — headline, and (quiet only) one sub line.
    ///
    /// *(DATED CORRECTION 2026-09-16 — copy test, Task 2, finding 42.) This read
    /// `eyebrow, headline, and (quiet only) one sub line`. The eyebrow is CUT: it repeated the
    /// Bold-30 headline two lines below it ("Members, this week.") verbatim, so the member read
    /// the same two words twice inside one header block, and the headline is the type anchor
    /// that names the room. The eyebrow's own `Metrics.headGap` rung is deleted with it; the
    /// rung the quiet sub uses is the same constant and is untouched.*
    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(Self.headline(state))
                .font(TitheTypography.homeTitleHeadline)
                .tracking(TitheTypography.RedesignTracking.homeTitleHeadline)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.homeTitleHeadline)
                .frame(maxWidth: Metrics.headlineMeasure, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            if let sub = Self.sub(state) {
                Spacer().frame(height: Metrics.headGap)
                Text(sub)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheDark.ink70)
                    .titheLineBox(.bodySmall)
                    .frame(maxWidth: Metrics.quietSubMeasure, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, Metrics.gutter)
    }

    /// `:682-687` — the presence cell. A count of people, not a leaderboard.
    private func presence(_ presenceCount: String) -> some View {
        HStack(alignment: .lastTextBaseline, spacing: Metrics.presenceGap) {
            Text(presenceCount)
                .font(Metrics.boldPresence)
                .tracking(Metrics.boldPresenceTracking)
                .monospacedDigit()
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.statTile)
            Text(Copy.presenceCaption)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheDark.ink70)
                .titheLineBox(.bodySmall)
            Spacer(minLength: 0)
        }
        .padding(.vertical, Metrics.presencePadV)
        .padding(.horizontal, Metrics.presencePadH)
        .background(
            RoundedRectangle(cornerRadius: Metrics.cellRadius)
                .fill(TitheDark.tile)
        )
        .padding(.horizontal, Metrics.gutter)
    }

    /// `:689-703` — the feed, then the share row. On `commQuiet` the feed is
    /// empty and nothing replaces it.
    private var feed: some View {
        VStack(alignment: .leading, spacing: Metrics.feedGap) {
            ForEach(Self.feedItems(state: state, content: content)) { item in
                // Final review (Important 3). The cell pushes the shipped
                // `CommunityPieceReaderView` and was a bare `.onTapGesture`: its contents
                // announced as unactivatable static text and a named image.
                //
                // MEASURED, and NOT a `Button`. A `Button` here collapses the cell into ONE
                // accessibility element with a combined label, which deletes the photograph's own
                // element — and `Tithe Tabs.dc.html:692` declares it `role="img"
                // aria-label="{{ f.alt }}"`, pinned by
                // `RedesignCorpusAccessibilityTests.testTheCommunityFeedPhotographsAnnounceAsNamedImages`
                // (it went RED on the Button build; the label the Button produced was
                // "A player walking off a clay court, Six mornings off the feed, …, Nadia").
                // The trait plus an explicit action gives the same activation and the same Full
                // Keyboard Access focus WITHOUT combining, so the corpus row survives. The drawn
                // cell is untouched, so no capture moves.
                feedCell(item)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { openItem(item.id) }
                    .onTapGesture { openItem(item.id) }
            }
            shareRow
        }
        .padding(.horizontal, Metrics.gutter)
    }

    private func feedCell(_ item: RedesignCommunityContent.Item) -> some View {
        VStack(alignment: .leading, spacing: Metrics.feedItemGap) {
            photo(item)
            VStack(alignment: .leading, spacing: Metrics.feedTextGap) {
                // PLACEMENT (iteration 3 -> 4): `.fixedSize` sits AFTER
                // the box, not before it. `lineheight-round-report.md`
                // §"Placement is load-bearing" fixed the box's position
                // relative to frames once already; the same rule applies
                // to `.fixedSize`, which is a sizing modifier. With it
                // inside, this two-line feed line measured 4.2pt short
                // of its own 2 x 22.44 box and pulled the member label
                // and the second photograph up with it.
                Text(item.line)
                    .font(TitheTypography.bodyMedium)
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.bodyMedium)
                    .fixedSize(horizontal: false, vertical: true)
                // Ruling T8: `nil` omits the micro label entirely — the live editorial
                // feed carries no author, and "A member" would mislabel it (FD-51).
                if let byline = item.byline {
                    TitheMicroLabel(byline, variant: .surfaceValue,
                                    tone: .strongDark, ink: TitheColors.statementInk)
                }
            }
        }
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func photo(_ item: RedesignCommunityContent.Item) -> some View {
        // `:692` — a 20pt-radius block over `trackBg`, with the photograph
        // cover-cropped on top. The placeholder ground shows through where the
        // asset is not in the catalog yet (03-PRIMITIVES §7's own rule for
        // founder-supplied photography).
        // CROP, measured (iteration 1 -> 2). The first build put the Image's
        // own `.frame(height:)` + `.clipShape` INSIDE the overlay, which clips
        // to the image's overflowing frame rather than to the cell — the photo
        // ran to x=395 where the source's 30pt gutter puts its right edge at
        // 372, i.e. 23pt of bleed on `commNormal`. The clip belongs on the
        // CONTAINER: the overlay is proposed the cell's own 342x`height` box,
        // `scaledToFill` overflows it, and the outer `clipShape` trims — which
        // is what `background-size:cover;background-position:center` (`:692`)
        // does.
        ZStack {
            TitheDark.track
            if UIImage(named: item.asset) != nil {
                Image(item.asset)
                    .resizable()
                    .scaledToFill()
            }
        }
        .frame(width: Metrics.photoWidth, height: item.height)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: Metrics.photoRadius))
        // A11y-corpus round, 2026-09-07: the label was here already; the
        // `role="img"` half of `Tithe Tabs.dc.html:692` was not, so the feed
        // photograph announced its alt text without saying it was an image.
        .accessibilityLabel(item.alt)
        .accessibilityAddTraits(.isImage)
    }

    /// `:699-702`. No count, no reaction — one line and a verb.
    private var shareRow: some View {
        HStack(alignment: .center, spacing: Metrics.shareGap) {
            Text(Copy.shareLine)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheDark.ink70)
                .titheLineBox(.bodySmall)
                .frame(maxWidth: .infinity, alignment: .leading)
            TitheMicroLabel(Copy.shareTag, variant: .surfaceValue, tone: .strongDark,
                            ink: TitheColors.statementInk)
                .fixedSize()
        }
        .padding(.vertical, Metrics.sharePadV)
        .padding(.horizontal, Metrics.sharePadH)
        .background(
            RoundedRectangle(cornerRadius: Metrics.cellRadius)
                .fill(TitheDark.segTrack)
        )
    }

    // MARK: - Copy (verbatim — `Tithe Tabs.dc.html`)

    enum Copy {
        // *(DATED CORRECTION 2026-09-16 — copy test, Task 2, finding 42.) `eyebrow` stood here
        // and is DELETED, not emptied: it carried the screen's own headline's words verbatim.
        // The header draws the headline first now (`:93-101`).*
        /// `:1549` — `quiet ? 'Quiet, so far.' : 'Members, this week.'`.
        static let headline = "Members, this week."
        static let quietHeadline = "Quiet, so far."
        static let quietSub = "What members share lands here."
        static let presenceCaption = "reclaiming right now"
        static let shareLine = "Show where yours went."
        static let shareTag = "Share"
    }

    // MARK: - Fixture (the prototype's own `feed` / `presenceCount`)

    enum Fixture {
        /// `:1551`.
        static let presenceCount = "3"

        struct Item: Identifiable {
            let id: String
            let asset: String
            let alt: String
            let height: CGFloat
            let line: String
            let member: String?
        }

        /// `:1552-1556`, in the source's own order.
        static let items: [Item] = [
            .init(id: "nadia", asset: "communityTennis-default",
                  alt: "A player walking off a clay court", height: 210,
                  line: "Six mornings off the feed, and the court by seven.", member: "Nadia"),
            .init(id: "theo", asset: "communityJournaling-default",
                  alt: "Someone writing on a blue sofa", height: 250,
                  line: "The hour before anyone else is awake goes to the page now.", member: "Theo"),
            .init(id: "ines", asset: "communityLamb-default",
                  alt: "A lamb resting on velvet", height: 210,
                  line: "Kept every session this week. Not one of them was easy.", member: "Ines"),
        ]

        /// FD-8, 07-DECISIONS §6: **"A member"** is the confirmed fallback for
        /// a missing first name — sentence-cased at the start of a line, which
        /// is the only position this surface uses it in. No handle, no
        /// initial, no "Anonymous", no avatar placeholder glyph.
        ///
        /// The label is uppercased for display by `TitheMicroLabel`; the
        /// STRING stays sentence case here so the ruling's own casing rule is
        /// what the code carries and what a pin can assert.
        static let nameFallback = "A member"

        static func displayName(_ member: String?) -> String {
            guard let member, !member.isEmpty else { return nameFallback }
            return member
        }
    }

    enum Metrics {
        /// `:671` — `padding:30px 0 34px`; the gutter is applied per-block at
        /// `:672`/`:682`/`:689` rather than on the scroll container.
        static let columnTop: CGFloat = 30
        static let gutter: CGFloat = 30
        static let headGap: CGFloat = 12
        static let headlineMeasure: CGFloat = 300
        static let quietSubMeasure: CGFloat = 280
        static let headerToPresence: CGFloat = 26
        static let presenceToFeed: CGFloat = 26
        // Presence cell (`:683-686`)
        static let presenceGap: CGFloat = 12
        static let presencePadV: CGFloat = 16
        static let presencePadH: CGFloat = 18
        static let cellRadius: CGFloat = 18
        // Feed (`:689-698`)
        static let feedGap: CGFloat = 26
        static let feedItemGap: CGFloat = 14
        static let feedTextGap: CGFloat = 7
        static let photoRadius: CGFloat = 20
        /// `width:100%` inside the feed's own 30pt gutters (`:689`), i.e. the
        /// 402pt frame less two gutters. Named through
        /// `TitheTabSurfaceMetrics` rather than `TitheTabSurface.Metrics`
        /// because the latter is a typealias inside a generic type and cannot
        /// be reached without binding its `Content`. Given explicitly because the photo
        /// needs a FIXED box for `scaledToFill` to overflow and be clipped
        /// against — MEASURED (iteration 2 -> 3): sizing the cell by
        /// `.frame(height:)` alone and clipping afterwards left `commNormal`'s
        /// first photo running 267.7 -> 490.3pt, 223.6pt tall against the
        /// source's 210, which pushed the second photo 14.2pt high and put 63%
        /// of that screen's residual in the 549-849pt bands.
        static let photoWidth: CGFloat =
            TitheTabSurfaceMetrics.frameWidth - 2 * gutter
        // Share row (`:699-702`)
        static let shareGap: CGFloat = 10
        static let sharePadV: CGFloat = 16
        static let sharePadH: CGFloat = 18

        /// Bold 28 / 1.16 / −0.026em (`:684`) — the same rung Clarity's stat
        /// tiles use, and the same reported 02-TOKENS §3 table gap.
        static let boldPresence = Font.custom(TitheTypography.Face.bold, size: 28, relativeTo: .title)
        static let boldPresenceTracking: CGFloat = -0.728 // 28 × -0.026
    }
}

#Preview("commNormal") { RedesignCommunityScreen(state: .normal) }
#Preview("commQuiet") { RedesignCommunityScreen(state: .quiet) }

// MARK: - RedesignCommunityPlaceholder (launch; register T addendum 25, 2026-09-23)
//
// Founder, walking build 30: "I want to keep the community tab on for now, but I want the contents
// to be hidden ... say something along the lines of "Community coming soon" and then also have a
// CTA area for them to invite a friend to join them." The words were revised against her verbal
// identity document and ruled with "Community with P-69 to P-72". The tab keeps its place in the
// bar; the editorial feed (`RedesignCommunityScreen`, Decision #17) is not drawn or fetched in the
// shell. The CTA hands P-72 to the system share sheet: no invite token, no cap, no callable — the
// parked V2 invite layer stays parked (`TitheApp.swift`, "Invite deep links are PARKED for V1").
//
// Same surface, same header type and gutters as the feed screen, so the tab does not change
// character between this and the day the feed returns.
struct RedesignCommunityPlaceholder: View {

    enum Copy {
        /// P-69, final 2026-09-23.
        static let headline = "An hour is easier to keep with company."
        /// P-70, final 2026-09-23.
        static let sub = "This space opens in a later update."
        /// P-71, final 2026-09-23.
        static let cta = "Bring someone."
        /// P-72, final 2026-09-23. The Member can edit it in the sheet before sending.
        static let shareText = "Decide where your attention goes, and what it's worth. I'm on Tithe. takeyourtithe.com"
    }

    enum Metrics {
        /// The feed screen's own rungs, reused by name so the two states share one rhythm.
        static let columnTop = RedesignCommunityScreen.Metrics.columnTop
        static let gutter = RedesignCommunityScreen.Metrics.gutter
        static let headGap = RedesignCommunityScreen.Metrics.headGap
        static let headlineMeasure = RedesignCommunityScreen.Metrics.headlineMeasure
        static let subMeasure = RedesignCommunityScreen.Metrics.quietSubMeasure
        static let subToCTA = RedesignCommunityScreen.Metrics.headerToPresence
    }

    var showsTabBar: Bool = true
    var respectsBottomInset: Bool = false

    @State private var isSharing = false

    var body: some View {
        TitheTabSurface(activeTab: RedesignCommunityScreen.activeTab,
                        showsTabBar: showsTabBar,
                        respectsBottomInset: respectsBottomInset) {
            VStack(alignment: .leading, spacing: 0) {
                Text(Copy.headline)
                    .font(TitheTypography.homeTitleHeadline)
                    .tracking(TitheTypography.RedesignTracking.homeTitleHeadline)
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.homeTitleHeadline)
                    .frame(maxWidth: Metrics.headlineMeasure, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer().frame(height: Metrics.headGap)
                Text(Copy.sub)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheDark.ink70)
                    .titheLineBox(.bodySmall)
                    .frame(maxWidth: Metrics.subMeasure, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer().frame(height: Metrics.subToCTA)
                TithePillButton(Copy.cta) { isSharing = true }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(.horizontal, Metrics.gutter)
            .padding(.top, Metrics.columnTop)
        }
        .sheet(isPresented: $isSharing) {
            RedesignShareSheet(activityItems: [Copy.shareText])
                .titheTypeCeiling()
        }
    }
}

/// The system share sheet, as `InviteLinkView`'s private bridge draws it; nothing branded is added
/// so the Member's own apps decide where the line goes.
private struct RedesignShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
