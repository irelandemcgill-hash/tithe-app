import SwiftUI

// MARK: - ClarityHomeView (K.1 v1 analytics foundation)
//
// The Clarity tab's landing surface. Extracted from `AuditHistoryView.swift`
// (its temporary file-home) into its own file per the design-implementation
// plan's file-structure recommendation, and rebuilt per the old prototype's
// `clarNormal`/`clarEmpty`/`clarUnread` authority (`Tithe Tabs.dc.html`,
// `isClarity` branch) to replace the prior 54-line static card body — whose
// "Patterns surface after a week of sessions" line rendered unconditionally,
// regardless of how much real history existed.
//
// DATA SOURCE (Step 1 blocker, resolved): the hero reads through
// `LedgerNarrative.compute` — the SAME pure computation layer `HomeView`'s
// own hero, destinations, and insight already read (see
// `LedgerNarrative.fetch`, consumed by HomeView). No second "lifetime
// reclaimed" figure is invented here. The all-time hero and the "Where it
// went" segments both come from `narrative.reclaimed`, which
// `LedgerNarrative` computes DELIBERATELY UNWINDOWED regardless of the
// `period` passed to `compute` (see that type's own doc comment on why a
// windowed lifetime figure was a shipped defect) — so, unlike the old
// prototype's mock data, the splits do NOT change between the "This month"
// and "All time" scope toggle here. That is a disclosed departure from the
// comp's static numbers, not an oversight: re-windowing `reclaimed` would
// reintroduce the exact bug `LedgerNarrative`'s architecture already fixed.
//
// SPLITS RENDER AS A LIST, NOT COMPARATIVE BARS (disclosed departure from
// the comp): `reclaimed.segments` mixes dollars (Future/Philanthropy) with
// fitness goal units (steps, minutes, calories) that share no common
// denominator (`LedgerNarrative`'s own doc: "8,000 steps plus 30 minutes is
// 8,030 of nothing"). A bar's WIDTH is a comparative claim; drawing one
// across incompatible units would fabricate a comparison the underlying
// numbers cannot support (UI spec §2.3). Segments render as a plain list,
// each in its own unit, exactly as `LedgerNarrative` already renders them
// for the Home destinations card.
//
// HARD BORDER: the Worthy Habits card is mounted via the exact parameterless
// `DashboardHabitCard()` call — HABITS-owned content, never edited here.
struct ClarityHomeView: View {

    // MARK: - Environment

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - Scope / view-mode state (UI only — no business logic)

    enum Scope: Equatable { case month, allTime }
    enum ViewMode: Equatable { case record, days }

    @State private var scope: Scope = .month
    @State private var viewMode: ViewMode = .record
    @State private var showAudit = false

    // MARK: - Loaded snapshot (Step 1: one real load per appearance)

    @State private var hasLoaded = false
    @State private var sessions: [FocusSession] = []
    @State private var records: [ConsequenceRecord] = []
    @State private var sessionsUnreadable = false
    @State private var recordsUnreadable = false
    @State private var auditResult: AuditResult?
    @State private var monthlyStandardHours: Double?

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.background.ignoresSafeArea()

            switch ClarityHomeView.displayState(
                hasLoaded: hasLoaded,
                isUnreadable: sessionsUnreadable || recordsUnreadable,
                sessionCount: sessions.count
            ) {
            case .loading:     loadingSkeleton
            case .unreadable:  unreadableState
            case .empty:       emptyState
            case .ready:       readyContent
            }
        }
        .navigationTitle(CopyBank.Redesign.Navigation.clarityTab)
        .navigationBarTitleDisplayMode(.inline)
        .task { load() }
        .fullScreenCover(isPresented: $showAudit) {
            AuditRetakeView()
        }
    }

    // MARK: - Display State (static for testability)

    /// Which of the four honest states this screen is in. Static — "loading
    /// gates everything, unreadable outranks empty" is a rule, not a
    /// rendering detail (mirrors `LedgerView.displayState`, this screen's
    /// closest existing precedent, extended with the loading gate this
    /// screen also needs).
    enum DisplayState: Equatable {
        case loading, unreadable, empty, ready
    }

    static func displayState(hasLoaded: Bool, isUnreadable: Bool, sessionCount: Int) -> DisplayState {
        guard hasLoaded else { return .loading }
        if isUnreadable { return .unreadable }
        return sessionCount == 0 ? .empty : .ready
    }

    // MARK: - Load

    /// One synchronous local read (UserDefaults-backed stores — no network).
    /// Wrapped in `.task` so the very first frame can render the skeleton
    /// rather than a flash of the wrong state while `@State` populates.
    private func load() {
        let sessionStore = SessionStore()
        let consequenceStore = ConsequenceStore()
        let (loadedRecords, unreadableRecords) = consequenceStore.loadAllWithStatus()

        sessions = sessionStore.sessions
        sessionsUnreadable = sessionStore.isUnreadable
        records = loadedRecords
        recordsUnreadable = unreadableRecords
        auditResult = AuditResultStore().load()
        monthlyStandardHours = OnboardingStore().loadMonthlyStandardHours()
        hasLoaded = true
    }

    // MARK: - Loading Skeleton

    /// House pattern per `CommunityView.communityLoadingShimmer`:
    /// `.redacted(reason: .placeholder)` blocks, no third-party chart/shimmer
    /// library. A gentle opacity pulse approximates the comp's wave/pulse
    /// motion on compositor-friendly `opacity` only; reduced motion drops
    /// the pulse and holds a static placeholder.
    private var loadingSkeleton: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.xxl) {
            skeletonBlock(width: 96, height: 12)
            skeletonBlock(width: 206, height: 44)
            skeletonBlock(width: 180, height: 16)
            skeletonBlock(width: .infinity, height: 140)
            HStack(spacing: TitheSpacing.md) {
                skeletonBlock(width: .infinity, height: 88)
                skeletonBlock(width: .infinity, height: 88)
            }
        }
        .padding(TitheSpacing.xxl)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading")
        .accessibilityAddTraits(.updatesFrequently)
    }

    @State private var skeletonPulsed = false

    private func skeletonBlock(width: CGFloat, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: TitheRadius.sm)
            .fill(TitheColors.surface)
            .frame(maxWidth: width == .infinity ? .infinity : nil, minHeight: height, maxHeight: height)
            .frame(width: width == .infinity ? nil : width)
            .redacted(reason: .placeholder)
            .opacity(reduceMotion ? TitheOpacity.strong : (skeletonPulsed ? TitheOpacity.strong : TitheOpacity.heavy))
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(TitheAnimation.standard.repeatForever(autoreverses: true)) {
                    skeletonPulsed = true
                }
            }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.md) {
            Spacer()
            Text(CopyBank.Clarity.emptyHeadline)
                .font(TitheTypography.headlineLarge)
                .foregroundColor(TitheColors.primaryText)
                .fixedSize(horizontal: false, vertical: true)
            Text(CopyBank.Clarity.emptyBody)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
            // Disclosed departure from the node's "Start reclaiming" CTA
            // (which starts a session — no session-start affordance reaches
            // this tab without new cross-tab wiring outside this task's
            // scope). "Begin the Audit" is the truthful local action this
            // screen can honor: the same fullScreenCover the ready state's
            // Audit card opens.
            SolidPill(title: "Begin the Audit") { showAudit = true }
                .padding(.top, TitheSpacing.sm)
        }
        .padding(TitheSpacing.xxl)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
    }

    // MARK: - Unreadable State

    /// Sentence, no action — the Ledger/Schedule house precedent for a
    /// store-level decode failure: there is no in-view retry that could
    /// truthfully do anything (`ScheduleMonthView.unreadableState`'s own
    /// doc makes the same call for the same reason). The node draws a "Try
    /// again" button; omitted deliberately, same as those two surfaces.
    private var unreadableState: some View {
        VStack(spacing: TitheSpacing.md) {
            Spacer()
            Text(CopyBank.Clarity.unreadable)
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)
                .multilineTextAlignment(.center)
            Text(CopyBank.Clarity.unreadableBody)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(.horizontal, TitheSpacing.xxl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Ready Content

    private var readyContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: TitheSpacing.xxl) {
                viewModeToggle

                if viewMode == .record {
                    recordSection
                } else {
                    daysSection
                }

                DashboardHabitCard()

                auditCard

                historySection
            }
            .padding(.horizontal, TitheSpacing.xxl)
            .padding(.top, TitheSpacing.md)
            .padding(.bottom, TitheSpacing.bottom)
        }
        .transition(.opacity)
    }

    private var viewModeToggle: some View {
        HStack(spacing: TitheSpacing.xl) {
            toggleLabel(CopyBank.Clarity.viewRecord, isOn: viewMode == .record) { viewMode = .record }
            toggleLabel(CopyBank.Clarity.viewDays, isOn: viewMode == .days) { viewMode = .days }
        }
    }

    private func toggleLabel(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(TitheTypography.headlineSmall)
                .foregroundColor(isOn ? TitheColors.primaryText : TitheColors.secondaryText)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Record Section

    private var monthNarrative: LedgerNarrative {
        LedgerNarrative.compute(
            period: .month, sessions: sessions, records: records,
            selectedCharity: nil, monthlyStandardHours: monthlyStandardHours
        )
    }

    private var weekNarrative: LedgerNarrative {
        LedgerNarrative.compute(
            period: .week, sessions: sessions, records: records, selectedCharity: nil
        )
    }

    private var recordSection: some View {
        let narrative = monthNarrative
        return VStack(alignment: .leading, spacing: TitheSpacing.xxl) {
            scopeToggle
            heroCard(narrative: narrative)
            whereItWent(narrative: narrative)
            subStats(narrative: narrative)
        }
    }

    private var scopeToggle: some View {
        HStack(spacing: TitheSpacing.lg) {
            toggleLabel(CopyBank.Clarity.scopeMonth, isOn: scope == .month) { scope = .month }
            toggleLabel(CopyBank.Clarity.scopeAllTime, isOn: scope == .allTime) { scope = .allTime }
        }
    }

    private func heroCard(narrative: LedgerNarrative) -> some View {
        let allTimeSeconds = narrative.reclaimed.focusSeconds
        let value = scope == .allTime
            ? LedgerNarrative.formatDuration(seconds: allTimeSeconds)
            : LedgerNarrative.formatDuration(seconds: narrative.focusSeconds)
        let caption = scope == .allTime ? "reclaimed since you started" : "reclaimed this month"

        return VStack(alignment: .leading, spacing: TitheSpacing.lg) {
            HStack(alignment: .lastTextBaseline, spacing: TitheSpacing.sm) {
                Text(value)
                    .font(TitheTypography.displaySmall)
                    .foregroundColor(TitheColors.primaryText)
                Text(caption)
                    .font(TitheTypography.bodyXSmall)
                    .foregroundColor(TitheColors.secondaryText)
            }

            dailyBarChart

            if scope == .month, let standard = narrative.monthlyStandard {
                monthlyStandardModule(standard)
            }
        }
        .padding(TitheSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TitheColors.surface)
        .cornerRadius(TitheRadius.card)
    }

    /// Last 7 calendar days ending today, one bar per day.
    private var dailyBarChart: some View {
        let bars = ClarityHomeView.dailyBars(sessions: sessions, endingOn: Date())
        let maxMinutes = max(bars.map(\.minutes).max() ?? 0, 1)

        return HStack(alignment: .bottom, spacing: TitheSpacing.xs) {
            ForEach(Array(bars.enumerated()), id: \.offset) { _, bar in
                VStack(spacing: TitheSpacing.xs) {
                    RoundedRectangle(cornerRadius: TitheRadius.xxs)
                        .fill(bar.minutes > 0 ? TitheColors.accent : TitheColors.border.opacity(TitheOpacity.medium))
                        .frame(height: max(4, CGFloat(bar.minutes) / CGFloat(maxMinutes) * 96))
                    Text(bar.weekdayLetter)
                        .font(TitheTypography.captionSmall)
                        .foregroundColor(TitheColors.secondaryText)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 116, alignment: .bottom)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Last 7 days, \(bars.reduce(0) { $0 + $1.minutes }) minutes reclaimed")
    }

    private func monthlyStandardModule(_ standard: LedgerNarrative.MonthlyStandard) -> some View {
        VStack(alignment: .leading, spacing: TitheSpacing.sm) {
            ProgressView(value: standard.displayProgress)
                .tint(TitheColors.accent)
            HStack {
                Text(standard.figureLine)
                    .font(TitheTypography.bodyXSmall)
                    .foregroundColor(TitheColors.secondaryText)
                Spacer()
                Text(standard.remainderLine)
                    .font(TitheTypography.bodyXSmall)
                    .foregroundColor(TitheColors.primaryText)
            }
        }
    }

    private func whereItWent(narrative: LedgerNarrative) -> some View {
        let segments = narrative.reclaimed.segments
        return VStack(alignment: .leading, spacing: TitheSpacing.md) {
            Text(CopyBank.Clarity.whereItWentHeading.uppercased())
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .tracking(0.5)

            if segments.isEmpty {
                // Reached only when every segment is zero-value while
                // sessions exist (e.g. a member whose sessions all held
                // their full window with no redirect yet) — absence over a
                // fabricated "$0 to every path" row (§2.3).
                EmptyView()
            } else {
                VStack(alignment: .leading, spacing: TitheSpacing.sm) {
                    ForEach(segments, id: \.self) { segment in
                        Text(segment)
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.primaryText)
                    }
                }
            }
        }
    }

    private func subStats(narrative: LedgerNarrative) -> some View {
        HStack(spacing: TitheSpacing.md) {
            statCard(
                value: LedgerNarrative.formatDuration(seconds: weekNarrative.focusSeconds),
                label: "reclaimed this week"
            )
            statCard(
                value: LedgerNarrative.formatDuration(seconds: narrative.reclaimed.focusSeconds),
                label: "reclaimed all time"
            )
        }
    }

    private func statCard(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: TitheSpacing.xs) {
            Text(value)
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)
            Text(label)
                .font(TitheTypography.bodyXSmall)
                .foregroundColor(TitheColors.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(TitheSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(
            RoundedRectangle(cornerRadius: TitheRadius.card)
                .strokeBorder(TitheColors.border, lineWidth: 1)
        )
    }

    // MARK: - Days Section

    private var daysSection: some View {
        let now = Date()
        let calendar = Calendar.current
        let days = ClarityHomeView.daysWithSessions(sessions: sessions, containing: now, calendar: calendar)
        let monthName = ClarityHomeView.monthFormatter.string(from: now)
        let range = calendar.range(of: .day, in: .month, for: now) ?? 1..<29

        return VStack(alignment: .leading, spacing: TitheSpacing.lg) {
            Text(monthName)
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.primaryText)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: TitheSpacing.md) {
                ForEach(Array(range), id: \.self) { day in
                    let reclaimed = days.contains(day)
                    Circle()
                        .fill(reclaimed ? TitheColors.accent : Color.clear)
                        .overlay(Circle().strokeBorder(TitheColors.border, lineWidth: reclaimed ? 0 : 1))
                        .frame(width: 28, height: 28)
                        .overlay(
                            Text("\(day)")
                                .font(TitheTypography.captionSmall)
                                .foregroundColor(reclaimed ? TitheColors.accentForeground : TitheColors.secondaryText)
                        )
                }
            }

            Text("\(days.count) \(CopyBank.Clarity.daysCaption)")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
        }
    }

    // MARK: - Audit Card

    private var auditCard: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.md) {
            HStack(alignment: .firstTextBaseline) {
                Text(CopyBank.Clarity.auditCardTitle)
                    .font(TitheTypography.headlineSmall)
                    .foregroundColor(TitheColors.primaryText)
                Spacer()
                Button(CopyBank.Clarity.auditRetakeCTA) { showAudit = true }
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.accentForeground)
            }

            if let audit = auditResult, audit.isRestorable {
                auditRows(audit)
                Text(CopyBank.Clarity.auditTakenPrefix + audit.completedAt.formatted(date: .abbreviated, time: .omitted))
                    .font(TitheTypography.bodyXSmall)
                    .foregroundColor(TitheColors.secondaryText)
            } else {
                Text(CopyBank.Clarity.auditNotYetTaken)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.secondaryText)
            }
        }
        .padding(TitheSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TitheColors.surface)
        .cornerRadius(TitheRadius.card)
    }

    private func auditRows(_ audit: AuditResult) -> some View {
        VStack(alignment: .leading, spacing: TitheSpacing.sm) {
            if let mostVulnerable = ClarityHomeView.mostVulnerablePlatform(ratings: audit.ratings) {
                auditRow(CopyBank.Clarity.auditMostVulnerableLabel, mostVulnerable)
            }
            if !audit.selectedPlatforms.isEmpty {
                auditRow(CopyBank.Clarity.auditWhereItGoesLabel, audit.selectedPlatforms.sorted().joined(separator: ", "))
            }
            if !audit.commitments.isEmpty {
                auditRow(CopyBank.Clarity.auditWhatMattersLabel, audit.commitments.sorted().joined(separator: ", "))
            }
        }
    }

    private func auditRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: TitheSpacing.md) {
            Text(label)
                .font(TitheTypography.bodyXSmall)
                .foregroundColor(TitheColors.secondaryText)
                .frame(width: 110, alignment: .leading)
            Text(value)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.primaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - History Section

    /// The last five real sessions, newest first. Tapping through reaches
    /// `SessionHistoryView` — the existing paginated, per-session-detail
    /// surface (DATA-04) — rather than a new sheet, per the plan's "existing
    /// session-detail sheet pattern" instruction.
    private var historySection: some View {
        let rows = ClarityHomeView.recentHistoryRows(sessions: sessions, limit: 5)
        return VStack(alignment: .leading, spacing: TitheSpacing.md) {
            Text(CopyBank.Clarity.historyHeading.uppercased())
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .tracking(0.5)

            NavigationLink {
                SessionHistoryView()
            } label: {
                VStack(spacing: 0) {
                    ForEach(Array(rows.enumerated()), id: \.element.id) { index, session in
                        historyRow(session)
                        if index < rows.count - 1 {
                            Divider().background(TitheColors.divider)
                        }
                    }
                    HStack {
                        Spacer()
                        Text(CopyBank.Clarity.viewAllHistory)
                            .font(TitheTypography.labelMedium)
                            .foregroundColor(TitheColors.accentForeground)
                        Spacer()
                    }
                    .padding(.vertical, TitheSpacing.md)
                }
                .background(TitheColors.surface)
                .cornerRadius(TitheRadius.card)
            }
            .buttonStyle(.plain)
        }
    }

    private func historyRow(_ session: FocusSession) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: TitheSpacing.xs) {
                Text(LedgerNarrative.formatDuration(seconds: session.durationSeconds))
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.primaryText)
                Text(session.endedAt.formatted(date: .abbreviated, time: .shortened))
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.secondaryText)
            }
            Spacer()
            Text(ClarityHomeView.outcomeLabel(session.outcome))
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
        }
        .padding(.horizontal, TitheSpacing.lg)
        .padding(.vertical, TitheSpacing.md)
    }

    // MARK: - Pure functions (static for testability — the mutants live here)

    private static let monthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter
    }()

    struct DayBar: Equatable {
        let weekdayLetter: String
        let minutes: Int
    }

    /// One bar per calendar day, the 6 days before `endingOn` through
    /// `endingOn` itself (7 total), oldest first. Minutes are summed over
    /// sessions whose time was actually spent (`.completed`/`.earlyExit`,
    /// the same rule `LedgerNarrative` uses) and that fall on that calendar
    /// day by `endedAt`.
    static func dailyBars(sessions: [FocusSession], endingOn: Date, calendar: Calendar = .current) -> [DayBar] {
        let counted = sessions.filter { $0.outcome == .completed || $0.outcome == .earlyExit }
        let todayStart = calendar.startOfDay(for: endingOn)
        return (0..<7).map { offset -> DayBar in
            let dayStart = calendar.date(byAdding: .day, value: -(6 - offset), to: todayStart) ?? todayStart
            let seconds = counted
                .filter { calendar.isDate($0.endedAt, inSameDayAs: dayStart) }
                .reduce(0) { $0 + $1.durationSeconds }
            let weekdayIndex = calendar.component(.weekday, from: dayStart) - 1  // 0 = Sunday
            let letters = ["S", "M", "T", "W", "T", "F", "S"]
            let letter = letters.indices.contains(weekdayIndex) ? letters[weekdayIndex] : "?"
            return DayBar(weekdayLetter: letter, minutes: seconds / 60)
        }
    }

    /// Calendar days (day-of-month) in the month containing `containing`
    /// that hold at least one session with actually-spent time.
    static func daysWithSessions(sessions: [FocusSession], containing date: Date, calendar: Calendar = .current) -> Set<Int> {
        let counted = sessions.filter { $0.outcome == .completed || $0.outcome == .earlyExit }
        let window = LedgerNarrative.window(for: .month, containing: date, calendar: calendar)
        let daysInWindow = counted.filter { window.contains($0.endedAt) }
        return Set(daysInWindow.map { calendar.component(.day, from: $0.endedAt) })
    }

    /// Newest-first sessions, capped at `limit`.
    static func recentHistoryRows(sessions: [FocusSession], limit: Int) -> [FocusSession] {
        Array(sessions.sorted { $0.endedAt > $1.endedAt }.prefix(limit))
    }

    /// The platform with the highest average rating across its answered
    /// statements (`AuditContent.ratingOptions` — "Never"...0 to "Often"...3
    /// — a higher index describes a MORE frequent manipulative pattern, so
    /// the highest average is the platform the member rated most
    /// vulnerable). `-1` (unanswered) entries are excluded from the average.
    /// nil when no platform has any answered statement.
    static func mostVulnerablePlatform(ratings: [String: [Int]]) -> String? {
        let averages: [(platform: String, average: Double)] = ratings.compactMap { platform, values in
            let answered = values.filter { $0 >= 0 }
            guard !answered.isEmpty else { return nil }
            return (platform, Double(answered.reduce(0, +)) / Double(answered.count))
        }
        // Deterministic tie-break: alphabetical, so the pin is not flaky.
        // `max(by:)` picks the element for which the predicate never says
        // "ordered before" anything else, so the tie-break arm must read as
        // an ordinary ascending comparison (smaller name = "less than") for
        // the alphabetically LATER name to come out as the max.
        return averages.max(by: { $0.average == $1.average ? $0.platform < $1.platform : $0.average < $1.average })?.platform
    }

    static func outcomeLabel(_ outcome: SessionOutcome) -> String {
        switch outcome {
        case .completed:   return "Reclaimed"
        case .earlyExit:   return "Redirected"
        case .interrupted: return "Interrupted"
        }
    }
}
