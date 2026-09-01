import SwiftUI
import UIKit

// MARK: - CommunityFeedView (peer-shared-moments feed — J.2 override, spec §6)

/// The Community tab. Task 3 REPLACES the round-3 CMO curated-content
/// rendering (the former `CommunityPieceCard`/`CommunityQuoteCard` feed of
/// Tithe-authored editorial pieces) with the comp's structured peer feed
/// (`Tithe Tabs.dc.html`'s `isCommunity` node — commNormal / commQuiet). The
/// founder's J.2 ruling overrides the round-3 curated model outright (spec
/// `.planning/specs/2026-08-31-tabs-surfaces-redesign-design.md` §6); this is
/// not an addition alongside the editorial feed, it is what the tab shows now.
///
/// `CommunityEditorial`/`CommunityEditorialCopy` below are KEPT, unmodified —
/// `CommunityPieceReaderView.swift` (a separate file, out of this task's
/// scope) still depends on `CommunityEditorial.imageName`/`.imageAspect`, and
/// `CommunityFeedTests.swift` still pins the excerpt/quote-rotation pure
/// derivations. Grepped first (per the plan's explicit instruction) to
/// confirm `CommunityPieceCard`/`CommunityQuoteCard` have no importers
/// outside this file before deleting them — none found; both were private to
/// this file.
///
/// WIRING-FLAG (disclosed, not silently accepted): this view still calls
/// `feedService.load()` because that single call is the ONLY path to
/// `feedService.practicingCount` (the aggregate presence read, Decision #28)
/// — `load()` also fetches the now-unrendered editorial `posts` as a side
/// effect. Splitting presence out of `load()` touches
/// `Tithe/Services/CommunityFeedService.swift`, which is Task 2's owned,
/// already-reviewed surface and outside this task's file list. The extra
/// fetch is a wasted read, not a correctness bug; flagged for a follow-up
/// task to split `load()` into `loadPosts()`/`loadPresence()`.
///
/// Visual system: `TitheTabsTheme` (the web→Swift bridge for this exact
/// comp, `Tithe/Design/TitheTabsTheme.swift`) for every color role, `Space`/
/// `Radius` (`Tithe/Design/AppDesignSystem.swift`) for the general layout
/// scale — TitheTabsTheme's own header names these as the shipped scale the
/// comp's steps already exist in — and `TitheRadius.cardEmphasis` (18) for
/// card corners, an exact literal match to the comp's `border-radius:18px`
/// that neither `Radius` nor `TitheSpacing`'s forwarded radii carry.
/// `TitheTypography` supplies every font (no raw `Font.custom` at a call
/// site, per the design-system rule).
struct CommunityFeedView: View {

    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var onboardingState: OnboardingState

    @StateObject private var feedService = CommunityFeedService()

    /// Guards the failure-state retry button against double-taps while a
    /// re-fetch is in flight (build-16 sweep convention — mirrors the
    /// paywall/editorial-feed retries).
    @State private var isRetrying = false

    /// True once the FIRST `recentMoments` fetch has settled (success or
    /// failure) — gates `commQuiet` so an empty array before the first
    /// response never flashes "Quiet, so far." ahead of real data.
    @State private var hasLoadedMomentsOnce = false

    /// True when the most recent `recentMoments` fetch threw. Distinct from
    /// "empty": a member online with zero shared moments is quiet; a member
    /// whose feed read failed is told so, honestly (Step 4 — matches
    /// Clarity's "We can't read your Tithe history right now." grammar).
    @State private var momentsLoadFailed = false

    /// The completed session `ShareMomentSheet` is about to preview —
    /// presenting the sheet is gated on finding one (see
    /// `presentShareSheet()`); `FocusSession` is already `Identifiable`.
    @State private var shareCandidateSession: FocusSession?

    /// Set when "Show where yours went." is tapped and there is nothing to
    /// share yet (no completed session, or no redirect method on record) —
    /// an honest inline word instead of a sheet with nothing real in it
    /// (no dead ends, but also no fabricated preview).
    @State private var noSessionToShareAlertShown = false

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheTabsTheme.ground
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Comp: `padding:30px 0 34px` on the scroll content —
                    // Space.xl (28, "canonical horizontal page margin
                    // (26-30 band)") doubles as the closest token match for
                    // the vertical figure too.
                    Spacer().frame(height: Space.xl)

                    header
                        .padding(.horizontal, Space.xl)

                    Spacer().frame(height: 26)

                    if let practicing = feedService.practicingCount {
                        presenceCard(count: practicing)
                            .padding(.horizontal, Space.xl)
                        Spacer().frame(height: 26)
                    }

                    VStack(alignment: .leading, spacing: 26) {
                        feedBody
                        shareRow
                    }
                    .padding(.horizontal, Space.xl)

                    Spacer().frame(height: Space.xxl)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            feedService.recordAppearance()
        }
        // Presence (Decision #28) rides in on the editorial load — see the
        // WIRING-FLAG note above.
        .task {
            await feedService.load()
        }
        // The peer feed's own fetch — separate from `load()` because
        // `sharedMoments` is a distinct collection with its own honest
        // failure state (Step 4), not tied to the editorial feed's.
        .task {
            await loadMoments()
        }
        .sheet(item: $shareCandidateSession) { session in
            if let method = onboardingState.selectedMethod {
                ShareMomentSheet(
                    session: session,
                    pathLabel: CopyBank.Redesign.Onboarding.redirectLabel(for: method),
                    firstName: CommunityFeedService.deriveFirstName(
                        fromDisplayName: authService.currentUser?.displayName ?? ""
                    ),
                    share: { session, pathLabel, firstName in
                        try await feedService.share(session: session, pathLabel: pathLabel, firstName: firstName)
                    },
                    onShared: {
                        Task { await loadMoments() }
                    }
                )
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
            }
        }
        .alert(CommunityPeerFeedCopy.nothingToShareTitle, isPresented: $noSessionToShareAlertShown) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(CommunityPeerFeedCopy.nothingToShareMessage)
        }
    }

    // MARK: - Header (kicker + headline + quiet subline)

    private var isQuiet: Bool {
        CommunityPeerFeedDisplay.isQuiet(
            hasLoadedOnce: hasLoadedMomentsOnce,
            loadFailed: momentsLoadFailed,
            momentCount: feedService.sharedMoments.count
        )
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(CommunityPeerFeedCopy.kicker)
                .font(TitheTypography.suedeKicker)
                .tracking(CommunityPeerFeedCopy.kickerTracking)
                .textCase(.uppercase)
                .foregroundColor(TitheTabsTheme.inkFaint)

            Spacer().frame(height: 12)

            Text(CommunityPeerFeedDisplay.headline(isQuiet: isQuiet))
                .font(TitheTypography.suedeTitleEmphatic)
                .foregroundColor(TitheTabsTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            if isQuiet {
                Spacer().frame(height: 12)
                Text(CommunityPeerFeedCopy.quietSubline)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheTabsTheme.inkFaint)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - Presence Card (Decision #28 engine, comp copy)

    /// "{{ presenceCount }} reclaiming right now" — the comp's verbatim
    /// label over the SAME opt-in-gated, absent-not-zeroed engine the prior
    /// editorial screen used (`CommunityPresence.displayCount`, spec §2.1/
    /// §2.3): renders only when `feedService.practicingCount` is non-nil —
    /// absent or stale data means this card simply does not exist this
    /// appearance, never a fabricated zero.
    private func presenceCard(count: Int) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.xs) {
            Text("\(count)")
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheTabsTheme.ink)
            Text(CommunityPeerFeedCopy.reclaimingRightNow)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheTabsTheme.inkFaint)
        }
        .padding(.horizontal, Space.md)
        .padding(.vertical, Space.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TitheTabsTheme.cardFill)
        .clipShape(RoundedRectangle(cornerRadius: TitheRadius.cardEmphasis, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(CommunityPeerFeedCopy.reclaimingRightNowAccessibilityLabel(count: count))
    }

    // MARK: - Feed Body

    @ViewBuilder
    private var feedBody: some View {
        if momentsLoadFailed {
            feedUnreachableView
        } else if !feedService.sharedMoments.isEmpty {
            VStack(alignment: .leading, spacing: 26) {
                ForEach(feedService.sharedMoments) { moment in
                    SharedMomentCard(
                        moment: moment,
                        isOwnMoment: SharedMomentDisplay.isOwnMoment(
                            moment: moment,
                            currentUID: authService.currentUser?.uid
                        ),
                        now: Date(),
                        onReport: { Task { await report(moment) } },
                        onHide: { feedService.hideLocally(momentId: moment.id) },
                        onUnshare: { Task { await unshare(moment) } }
                    )
                }
            }
        }
        // Quiet (empty, loaded, not failed) renders NOTHING here — the
        // header already carries "Quiet, so far." + the quiet subline, per
        // the comp (the feed array is simply empty; no separate empty-state
        // graphic).
    }

    private var feedUnreachableView: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            Text(CommunityPeerFeedCopy.feedUnreachable)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheTabsTheme.inkFaint)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                guard !isRetrying else { return }
                Task {
                    isRetrying = true
                    await loadMoments()
                    isRetrying = false
                }
            } label: {
                Text(CopyBank.Community.retryLabel)
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheTabsTheme.ink)
                    .frame(minHeight: TitheLayout.minTapTarget)
            }
            .buttonStyle(.plain)
            .disabled(isRetrying)
        }
    }

    // MARK: - Share Row ("Show where yours went." → Share)

    private var shareRow: some View {
        Button(action: presentShareSheet) {
            HStack(spacing: Space.sm) {
                Text(CommunityPeerFeedCopy.shareRowPrompt)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheTabsTheme.inkFaint)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(CommunityPeerFeedCopy.shareRowLabel)
                    .font(TitheTypography.captionLarge)
                    .tracking(0.8)
                    .textCase(.uppercase)
                    .foregroundColor(TitheTabsTheme.inkFaint)
            }
            .padding(.horizontal, Space.md)
            .padding(.vertical, Space.sm)
            .frame(minHeight: TitheLayout.minTapTarget)
            .background(TitheTabsTheme.segTrack)
            .clipShape(RoundedRectangle(cornerRadius: TitheRadius.cardEmphasis, style: .continuous))
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
        .accessibilityLabel(CommunityPeerFeedCopy.shareRowAccessibilityLabel)
    }

    // MARK: - Actions

    /// One fetch per call — the peer feed's own honest load/fail contract
    /// (Step 4), independent of the editorial feed's `state`.
    private func loadMoments() async {
        do {
            _ = try await feedService.recentMoments(limit: 30)
            momentsLoadFailed = false
        } catch {
            TitheLog.community.error("[CommunityFeedView] recentMoments failed: \(error.localizedDescription)")
            momentsLoadFailed = true
        }
        hasLoadedMomentsOnce = true
    }

    /// "Show where yours went." — per-moment, opt-in (spec §6): finds the
    /// member's most recently completed session and their on-record
    /// redirect method; presents `ShareMomentSheet` only when both exist. No
    /// dead end, but no fabricated preview either — the sheet always
    /// previews a real session and a real path.
    private func presentShareSheet() {
        guard
            let session = CommunityPeerFeedDisplay.mostRecentCompletedSession(in: SessionStore().sessions),
            onboardingState.selectedMethod != nil
        else {
            noSessionToShareAlertShown = true
            return
        }
        shareCandidateSession = session
    }

    /// Report → hidden for the reporter immediately, queued via
    /// `momentReports` for founder review (spec §6). `feedService.report`
    /// already calls `hideLocally` internally, which removes the moment
    /// from `feedService.sharedMoments` — no extra local state to update
    /// here.
    private func report(_ moment: SharedMoment) async {
        do {
            try await feedService.report(momentId: moment.id)
        } catch {
            TitheLog.community.error("[CommunityFeedView] report failed: \(error.localizedDescription)")
            // Report failing is not the feed failing — the moment stays
            // visible and the member can try again from the same row.
        }
    }

    /// Unshare — the author deletes their own moment, effective immediately
    /// for all readers (spec §6). `unshare` performs the delete only; the
    /// view re-fetches so the removal reflects everywhere this member reads
    /// the feed from, matching the "effective immediately" contract.
    private func unshare(_ moment: SharedMoment) async {
        do {
            try await feedService.unshare(momentId: moment.id)
            await loadMoments()
        } catch {
            TitheLog.community.error("[CommunityFeedView] unshare failed: \(error.localizedDescription)")
        }
    }
}

// MARK: - SharedMomentCard

/// One peer-shared moment: the comp's `f.line` + `f.meta` pair, plus a
/// decorative path icon replacing the comp's per-item photo. No real photo
/// exists per moment (the four-field public enumeration carries no image
/// reference — spec §6's "nothing else" is binding) — inventing one would be
/// a fabricated depiction of a session that never happened, so the image
/// slot degrades to a plain path-keyed icon tile instead (the same
/// "swap-clean layer, never a fabrication" posture `CommunityEditorial`
/// documents for missing editorial art), keeping the card's own surface
/// (`cardFill`/hairline) as the visual weight the comp's photo would
/// otherwise carry.
private struct SharedMomentCard: View {

    let moment: SharedMoment
    let isOwnMoment: Bool
    let now: Date
    let onReport: () -> Void
    let onHide: () -> Void
    let onUnshare: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Space.sm) {
            pathIconTile

            VStack(alignment: .leading, spacing: 7) {
                Text(SharedMomentDisplay.line(for: moment))
                    .font(TitheTypography.labelLarge)
                    .foregroundColor(TitheTabsTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)

                Text(SharedMomentDisplay.meta(for: moment, now: now))
                    .font(TitheTypography.captionLarge)
                    .tracking(0.6)
                    .textCase(.uppercase)
                    .foregroundColor(TitheTabsTheme.inkFaint)
            }
        }
        .padding(Space.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TitheTabsTheme.cardFill)
        .overlay(
            RoundedRectangle(cornerRadius: TitheRadius.cardEmphasis, style: .continuous)
                .strokeBorder(TitheTabsTheme.hairline, lineWidth: TitheLayout.hairline)
        )
        .clipShape(RoundedRectangle(cornerRadius: TitheRadius.cardEmphasis, style: .continuous))
        .contextMenu { menuItems }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(SharedMomentDisplay.accessibilityLabel(for: moment, now: now))
        .accessibilityActions { accessibilityMenuActions }
    }

    private var pathIconTile: some View {
        Circle()
            .fill(TitheTabsTheme.segTrack)
            .frame(width: 40, height: 40)
            .overlay(
                Image(systemName: SharedMomentDisplay.iconName(forPathLabel: moment.pathLabel))
                    .font(TitheTypography.iconInline)
                    .foregroundColor(TitheTabsTheme.inkFaint)
            )
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var menuItems: some View {
        if isOwnMoment {
            Button(role: .destructive, action: onUnshare) {
                Label(CommunityPeerFeedCopy.unshareAction, systemImage: "arrow.uturn.backward")
            }
        } else {
            Button(action: onReport) {
                Label(CommunityPeerFeedCopy.reportAction, systemImage: "flag")
            }
            Button(action: onHide) {
                Label(CommunityPeerFeedCopy.hideAction, systemImage: "eye.slash")
            }
        }
    }

    @ViewBuilder
    private var accessibilityMenuActions: some View {
        if isOwnMoment {
            Button(CommunityPeerFeedCopy.unshareAction, action: onUnshare)
        } else {
            Button(CommunityPeerFeedCopy.reportAction, action: onReport)
            Button(CommunityPeerFeedCopy.hideAction, action: onHide)
        }
    }
}

// MARK: - CommunityPeerFeedDisplay (pure derivations — table-tested)

/// Display-layer decisions for the peer feed, kept pure so
/// `CommunityFeedViewTests` can table-test them without rendering — same
/// convention `CommunityEditorial` established for the editorial feed.
enum CommunityPeerFeedDisplay {

    /// commNormal vs commQuiet (the plan's Step 1/Test scope). Quiet
    /// requires: the first fetch has settled, it did NOT fail (a failure is
    /// its own honest state, never relabeled "quiet"), and the result was
    /// genuinely empty. Never quiet before the first response — an
    /// unloaded feed is not evidence of an empty one.
    static func isQuiet(hasLoadedOnce: Bool, loadFailed: Bool, momentCount: Int) -> Bool {
        hasLoadedOnce && !loadFailed && momentCount == 0
    }

    /// Comp-verbatim headline pair (Step 1): "Members, this week." /
    /// "Quiet, so far."
    static func headline(isQuiet: Bool) -> String {
        isQuiet ? CommunityPeerFeedCopy.quietHeadline : CommunityPeerFeedCopy.normalHeadline
    }

    /// The session "Show where yours went." previews — the most recently
    /// COMPLETED session only (spec §6: "a completed-session moment"; an
    /// early exit or interruption is not a moment to show off). `sessions`
    /// is append-only (`SessionStore.record`), so the last completed entry
    /// is the most recent one chronologically.
    static func mostRecentCompletedSession(in sessions: [FocusSession]) -> FocusSession? {
        sessions.last { $0.outcome == .completed }
    }
}

// MARK: - SharedMomentDisplay (pure derivations — table-tested)

/// Rendering decisions for one `SharedMoment`, pure and table-tested. Reads
/// ONLY the four public fields (`firstName`, `durationMinutes`, `pathLabel`,
/// `sharedAt`) plus the owner-scoped `authorUID` for the author-view check —
/// never `sourceSessionID`/`reportCount`/`isHidden` (spec §6: those are
/// never rendered).
enum SharedMomentDisplay {

    /// "{firstName} reclaimed {duration} toward {pathLabel}." — the house
    /// "reclaimed" verb (`SessionCompleteView`'s own headline vocabulary),
    /// applied to a peer's moment instead of the member's own.
    static func line(for moment: SharedMoment) -> String {
        let duration = LedgerNarrative.formatDuration(seconds: moment.durationMinutes * 60)
        return "\(moment.firstName) reclaimed \(duration) toward \(moment.pathLabel)."
    }

    /// Relative-time meta line, hand-bucketed (not `RelativeDateTimeFormatter`)
    /// so it stays deterministic and table-testable: "just now" under a
    /// minute, "Nm ago" under an hour, "Nh ago" under a day, else the
    /// abbreviated date. Rendered uppercase at the call site (comp's
    /// tracked-caps meta idiom).
    static func meta(for moment: SharedMoment, now: Date) -> String {
        let elapsed = now.timeIntervalSince(moment.sharedAt)
        if elapsed < 60 { return "just now" }
        if elapsed < 3600 { return "\(Int(elapsed / 60))m ago" }
        if elapsed < 86400 { return "\(Int(elapsed / 3600))h ago" }
        return moment.sharedAt.formatted(date: .abbreviated, time: .omitted)
    }

    /// One combined VoiceOver utterance instead of two disconnected stops
    /// (LedgerRowView convention).
    static func accessibilityLabel(for moment: SharedMoment, now: Date) -> String {
        "\(line(for: moment)) \(meta(for: moment, now: now))"
    }

    /// True when the signed-in member authored this moment — drives the
    /// context menu's Unshare-vs-Report/Hide branch (Step 3, author view).
    /// A nil `currentUID` (signed out mid-appearance) never matches.
    static func isOwnMoment(moment: SharedMoment, currentUID: String?) -> Bool {
        guard let currentUID else { return false }
        return moment.authorUID == currentUID
    }

    /// Decorative-only path icon — mirrors `TitheMethod.iconName`'s three
    /// glyphs so the same visual vocabulary the onboarding path cards use
    /// reappears here, without importing `TitheMethod` itself (the feed
    /// only ever sees the STRING label, per the rules' closed enum).
    static func iconName(forPathLabel pathLabel: String) -> String {
        switch pathLabel {
        case "Fitness": return "figure.run"
        case "Philanthropy": return "heart.fill"
        default: return "building.columns.fill"  // "Future" and any unknown label
        }
    }
}

// MARK: - CommunityPeerFeedCopy (staged strings — CopyBank candidates)

/// New peer-feed strings staged locally, same convention
/// `CommunityEditorialCopy` established: CopyBank is not edited from this
/// surface (redesign contract) — every entry here is queued for
/// tithe-copywriter/CMO review before promotion. Headline/subline/presence/
/// share-row strings are comp-verbatim (Step 1); the rest (failure notice,
/// report/hide/unshare labels) follow the house register (lowercase where
/// the comp itself uses lowercase, no exclamations, no "window").
enum CommunityPeerFeedCopy {

    // Comp-verbatim (Step 1)
    static let kicker = "This week"
    /// 0.22em at the comp's 11px kicker size.
    static let kickerTracking: CGFloat = 2.42
    static let normalHeadline = "Members, this week."
    static let quietHeadline = "Quiet, so far."
    static let quietSubline = "What members share lands here."
    static let reclaimingRightNow = "reclaiming right now"
    static let shareRowPrompt = "Show where yours went."
    static let shareRowLabel = "Share"

    /// VoiceOver: reads as a natural sentence, not a bare figure + label
    /// pair (mirrors `CopyBank.Community.practicingAccessibilityLabel`'s
    /// spelled-out-count convention, applied to this card's new copy).
    static func reclaimingRightNowAccessibilityLabel(count: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .spellOut
        formatter.locale = Locale(identifier: "en_US")
        let spelled = formatter.string(from: NSNumber(value: count)) ?? "\(count)"
        let capitalized = spelled.prefix(1).uppercased() + spelled.dropFirst()
        let noun = count == 1 ? "person" : "people"
        return "\(capitalized) \(noun) reclaiming right now"
    }

    static let shareRowAccessibilityLabel = "Show where yours went. Share a completed session."

    // Honest failure state (Step 4) — matches Clarity's
    // "We can't read your Tithe history right now." grammar exactly.
    static let feedUnreachable = "We can't read the feed right now."

    // Row actions (Step 3)
    static let reportAction = "Report"
    static let hideAction = "Hide"
    static let unshareAction = "Unshare"

    // "Show where yours went." tapped with nothing real to share.
    static let nothingToShareTitle = "Nothing to show yet."
    static let nothingToShareMessage = "Complete a session first, then come back to share it."
}

// MARK: - CommunityEditorial (pure derivations — table-tested)
//
// UNCHANGED by Task 3. Kept because CommunityPieceReaderView.swift (a
// separate file, out of this task's scope) still resolves imagery through
// `imageName`/`imageAspect`, and CommunityFeedTests.swift still pins
// `excerpt`/the weekly-quote rotation. This screen no longer calls into it —
// the editorial cards it used to feed are gone — but the type stays alive
// for its other callers.

/// Display-layer derivations for the editorial surfaces, kept pure so
/// CommunityFeedTests can table-test them without rendering: the card
/// excerpt, the weekly quote rotation, and the imagery naming contract.
/// No store coupling, no Date.now inside — callers pass the date.
enum CommunityEditorial {

    /// Imagery contract: imagesets are generated into Assets.xcassets as
    /// `community-<piece id>` (id == slug). Card and reader both resolve
    /// through here so the convention cannot drift between surfaces.
    static func imageName(for piece: CommunityPost) -> String {
        "community-\(piece.id)"
    }

    /// Card/hero art aspect (width:height). 3:2, filled and clipped.
    static let imageAspect: CGFloat = 3.0 / 2.0

    /// An opener under this length borrows the second sentence so the
    /// excerpt reliably fills its two lines instead of dangling.
    static let shortOpenerCharacterCount = 60

    /// The card excerpt: the body's first sentence, plus the second when the
    /// opener is short. The view clamps to two lines — this derivation only
    /// decides which sentence(s) feed those lines. Foundation's sentence
    /// enumeration handles abbreviation-safe boundaries; a body with no
    /// terminal punctuation passes through whole (the line clamp still
    /// governs).
    static func excerpt(from body: String) -> String {
        let text = body.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return "" }

        var sentences: [String] = []
        text.enumerateSubstrings(in: text.startIndex..., options: .bySentences) { substring, _, _, stop in
            let trimmed = substring?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if !trimmed.isEmpty {
                sentences.append(trimmed)
            }
            if sentences.count == 2 { stop = true }
        }

        guard let first = sentences.first else { return text }
        if first.count < shortOpenerCharacterCount, sentences.count > 1 {
            return first + " " + sentences[1]
        }
        return first
    }

    /// ISO-8601 calendar in the member's timezone — "this week" as the
    /// member lives it, deterministic within it.
    static var isoWeekCalendar: Calendar {
        Calendar(identifier: .iso8601)
    }

    /// Pure index math for the weekly rotation, split out for table tests:
    /// week 1 → index 0, ascending, wrapping at the pool size.
    static func weeklyQuoteIndex(week: Int, poolCount: Int) -> Int {
        guard poolCount > 0 else { return 0 }
        return (max(week, 1) - 1) % poolCount
    }

    /// The week's quote from the locked shield pool
    /// (CopyBank.Redesign.Shield.quotePool — six approved lines; this
    /// surface writes NO quote copy of its own). Deterministic by ISO
    /// week-of-year: same week, same quote, every member, no randomness.
    static func weeklyQuote(
        for date: Date,
        calendar: Calendar = isoWeekCalendar,
        pool: [String] = CopyBank.Redesign.Shield.quotePool
    ) -> String? {
        guard !pool.isEmpty else { return nil }
        let week = calendar.component(.weekOfYear, from: date)
        return pool[weeklyQuoteIndex(week: week, poolCount: pool.count)]
    }
}

// MARK: - CommunityEditorialCopy (staged strings — CopyBank candidates)
//
// UNCHANGED by Task 3 — kept for the same reason as CommunityEditorial
// above (CommunityPieceReaderView.swift still references
// `sharePieceLabel`-adjacent VoiceOver conventions via CopyBank.Community
// directly; these two helpers exist for a card format this screen no longer
// renders, but nothing else in the tree calls them, so they are inert
// rather than load-bearing — kept rather than deleted since deleting an
// unused-but-harmless local enum is a separate cleanup, not this task's).

/// New editorial-discovery strings staged locally per the redesign contract
/// (CopyBank is not edited from this surface). Every entry is queued for
/// tithe-copywriter/CMO review before promotion into the bank.
enum CommunityEditorialCopy {

    /// VoiceOver label for a piece card — "<title>, article".
    /// CopyBank candidate
    static func articleCardLabel(title: String) -> String {
        "\(title), article"
    }

    /// VoiceOver label for the quote card — "Quote: <text>".
    /// CopyBank candidate
    static func quoteCardLabel(text: String) -> String {
        "Quote: \(text)"
    }

    /// VoiceOver label for the quote card's share affordance.
    /// CopyBank candidate
    static let shareQuoteLabel = "Share this quote"
}

// MARK: - Preview

#Preview {
    NavigationStack {
        CommunityFeedView()
            .environmentObject(AuthService())
            .environmentObject(OnboardingState())
    }
}
