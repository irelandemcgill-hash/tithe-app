import SwiftUI
import SwiftData

// MARK: - SessionHistoryView

/// Displays paginated, date-grouped session history with a summary banner.
/// Satisfies DATA-04: paginated session history with per-session details.
struct SessionHistoryView: View {

    // MARK: - Environment

    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - State

    @State private var sections: [(header: String, sessions: [SchemaV4.FocusSession])] = []
    @State private var page = 0
    @State private var hasMore = true
    @State private var expandedSessionId: UUID? = nil
    @State private var isLoading = false

    /// A SwiftData fetch threw. Distinct from "no sessions": a failed fetch
    /// previously fell through to the empty state, telling users with real
    /// history "No sessions yet."
    @State private var fetchFailed = false

    // Summary stats (computed from SessionStore — all sessions, not just current page)
    @State private var totalSessions = 0
    @State private var focusHoursFormatted = "0m"
    @State private var completionRate = 0
    @State private var sessionsLast30Days = 0

    private let pageSize = 25

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if fetchFailed && sections.isEmpty {
                    errorState
                } else if sections.isEmpty && !isLoading {
                    emptyState
                } else {
                    summaryBanner
                        .padding(.horizontal, TitheSpacing.xxl)
                        .padding(.top, TitheSpacing.lg)
                        .padding(.bottom, TitheSpacing.xl)

                    sessionsList

                    if hasMore {
                        loadMoreButton
                            .padding(.horizontal, TitheSpacing.xxl)
                            .padding(.bottom, TitheSpacing.xxl)
                    }
                }
            }
            .padding(.bottom, TitheSpacing.bottom)
        }
        .background(TitheColors.background.ignoresSafeArea())
        .navigationTitle("Session History")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadStats()
            loadPage()
        }
    }

    // MARK: - Error State

    /// Shown when the SwiftData fetch itself failed (distinct from empty).
    private var errorState: some View {
        VStack(spacing: TitheSpacing.lg) {
            Spacer().frame(height: 60)

            Image(systemName: "exclamationmark.circle")
                .font(TitheTypography.iconHero)
                .foregroundColor(TitheColors.secondaryText)

            Text("Couldn't load your history.")
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)

            Text("Your sessions are safe. Try again in a moment.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
                .multilineTextAlignment(.center)

            Button {
                fetchFailed = false
                loadPage()
            } label: {
                Text("Try again")
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.primaryText)
                    .frame(minWidth: 44, minHeight: 44)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, TitheSpacing.bottom)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Summary Banner

    private var summaryBanner: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                statCell(title: "SESSIONS", value: "\(totalSessions)")
                dividerV
                statCell(title: "HOURS", value: focusHoursFormatted)
            }

            Divider()
                .background(TitheColors.divider)

            HStack(spacing: 0) {
                statCell(title: "COMPLETION", value: "\(completionRate)%")
                dividerV
                statCell(title: "LAST 30 DAYS", value: "\(sessionsLast30Days) of 30")
            }
        }
        .background(TitheColors.surface)
        .cornerRadius(TitheRadius.md)
    }

    private func statCell(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)
            Text(title)
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .tracking(0.5)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
    }

    private var dividerV: some View {
        Rectangle()
            .fill(TitheColors.divider)
            .frame(width: 1)
            .padding(.vertical, 12)
            .accessibilityHidden(true)
    }

    // MARK: - Sessions List

    private var sessionsList: some View {
        VStack(alignment: .leading, spacing: 20) {
            ForEach(sections, id: \.header) { section in
                sectionView(header: section.header, sessions: section.sessions)
            }
        }
        .padding(.horizontal, TitheSpacing.xxl)
    }

    private func sectionView(header: String, sessions: [SchemaV4.FocusSession]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(header.uppercased())
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .tracking(1.0)
                .padding(.horizontal, 4)

            VStack(spacing: 0) {
                ForEach(Array(sessions.enumerated()), id: \.element.id) { index, session in
                    sessionRow(session)

                    if index < sessions.count - 1 {
                        Divider()
                            .background(TitheColors.divider)
                            .padding(.horizontal, 16)
                    }
                }
            }
            .background(TitheColors.surface)
            .cornerRadius(TitheRadius.md)
        }
    }

    // MARK: - Session Row

    private func sessionRow(_ session: SchemaV4.FocusSession) -> some View {
        VStack(spacing: 0) {
            // Compact row
            Button(action: {
                withAnimation(TitheAnimation.motion(TitheAnimation.default, reduceMotion: reduceMotion)) {
                    if expandedSessionId == session.id {
                        expandedSessionId = nil
                    } else {
                        expandedSessionId = session.id
                    }
                }
            }) {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(formatDuration(session.durationSeconds))
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.primaryText)

                        Text(session.startedAt.formatted(date: .abbreviated, time: .shortened))
                            .font(TitheTypography.captionLarge)
                            .foregroundColor(TitheColors.secondaryText)
                    }

                    Spacer()

                    // Quiet source indicator — calendar-triggered sessions only.
                    // The expanded detail carries the words; this just marks the row.
                    if session.sessionSource == .calendar {
                        Image(systemName: "calendar")
                            .font(TitheTypography.iconBadge)
                            .foregroundColor(TitheColors.secondaryText)
                            .accessibilityHidden(true)
                    }

                    outcomeBadge(for: session.sessionOutcome)

                    Image(systemName: expandedSessionId == session.id ? "chevron.up" : "chevron.down")
                        .font(TitheTypography.iconChevron)
                        .foregroundColor(TitheColors.secondaryText)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(
                "\(formatDuration(session.durationSeconds)) session, \(outcomeName(session.sessionOutcome))"
                + (session.sessionSource == .calendar ? ", started from your calendar" : "")
            )
            .accessibilityHint(expandedSessionId == session.id ? "Collapse details" : "Show details")

            // Expanded detail
            if expandedSessionId == session.id {
                Divider()
                    .background(TitheColors.divider)
                    .padding(.horizontal, 16)

                expandedDetail(session)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private func outcomeBadge(for outcome: SessionOutcome) -> some View {
        HStack(spacing: TitheSpacing.xs) {
            Image(systemName: outcome == .completed ? "checkmark.circle.fill" : "arrow.right.circle.fill")
                .font(TitheTypography.iconBadge)
            Text(outcomeName(outcome))
                .font(TitheTypography.captionLarge)
        }
        .foregroundColor(outcome == .completed ? TitheColors.success : TitheColors.destructive)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            (outcome == .completed ? TitheColors.success : TitheColors.destructive).opacity(0.12)
        )
        .cornerRadius(TitheRadius.xs)
    }

    private func outcomeName(_ outcome: SessionOutcome) -> String {
        switch outcome {
        case .completed: return "Completed"
        case .earlyExit: return "Redirected"
        case .interrupted: return "Interrupted"
        }
    }

    // MARK: - Expanded Detail

    private func expandedDetail(_ session: SchemaV4.FocusSession) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            // Timestamps
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("STARTED")
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.secondaryText)
                        .tracking(0.5)
                    Text(session.startedAt.formatted(date: .abbreviated, time: .standard))
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.primaryText)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 3) {
                    Text("ENDED")
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.secondaryText)
                        .tracking(0.5)
                    Text(session.endedAt.formatted(date: .abbreviated, time: .standard))
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.primaryText)
                }
            }

            // Target vs actual
            if session.targetDurationSeconds != session.durationSeconds {
                HStack {
                    Text("Target")
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.secondaryText)
                    Spacer()
                    Text(formatDuration(session.targetDurationSeconds))
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.primaryText)
                }
            }

            // Source — calendar-triggered sessions only. One line, witness register.
            if session.sessionSource == .calendar {
                Text(CopyBank.CalendarSync.historySourceLine)
                    .font(TitheTypography.bodyXSmall)
                    .foregroundColor(TitheColors.secondaryText)
            }

            // Apps
            if !session.selectedAppNames.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("APPS BLOCKED")
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.secondaryText)
                        .tracking(0.5)

                    Text(session.selectedAppNames.joined(separator: ", "))
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.primaryText)
                        .lineLimit(3)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    // MARK: - Load More

    private var loadMoreButton: some View {
        Button(action: loadPage) {
            Text("Load More")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.primaryText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(TitheColors.surface)
                .cornerRadius(TitheRadius.md)
        }
        .buttonStyle(.plain)
        .padding(.top, 12)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack {
            Spacer(minLength: 80)
            Text("No sessions yet. Start your first focus session from the Dashboard.")
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer(minLength: 80)
        }
    }

    // MARK: - Data Loading

    /// Load summary stats from SessionStore (all sessions, not paginated)
    private func loadStats() {
        let store = SessionStore()
        totalSessions = store.totalSessions
        focusHoursFormatted = store.focusHoursFormatted
        sessionsLast30Days = store.sessionsLast30Days
        if store.totalSessions > 0 {
            let completed = store.sessions.filter { $0.outcome == .completed }.count
            completionRate = Int(Double(completed) / Double(store.totalSessions) * 100)
        }
    }

    /// Load next page of sessions from SwiftData using FetchDescriptor pagination
    private func loadPage() {
        guard !isLoading else { return }
        isLoading = true

        var descriptor = FetchDescriptor<SchemaV4.FocusSession>(
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        descriptor.fetchLimit = pageSize
        descriptor.fetchOffset = page * pageSize

        let fetched: [SchemaV4.FocusSession]
        do {
            fetched = try context.fetch(descriptor)
            fetchFailed = false
        } catch {
            TitheLog.session.error("Session history fetch failed — \(error)")
            fetchFailed = true
            isLoading = false
            return
        }

        if fetched.count < pageSize {
            hasMore = false
        }

        if !fetched.isEmpty {
            // Merge new sessions into sections
            let allSessions: [SchemaV4.FocusSession]
            if sections.isEmpty {
                allSessions = fetched
            } else {
                let existing = sections.flatMap { $0.sessions }
                allSessions = existing + fetched
            }
            sections = Self.groupByDate(allSessions)
            page += 1
        }

        isLoading = false
    }

    // MARK: - Date Grouping (static for testability)

    /// Groups sessions into named sections: Today, Yesterday, This Week, Earlier.
    /// Returns sections sorted newest-first.
    static func groupByDate(_ sessions: [SchemaV4.FocusSession]) -> [(header: String, sessions: [SchemaV4.FocusSession])] {
        guard !sessions.isEmpty else { return [] }

        let calendar = Calendar.current
        let now = Date()
        let todayStart = calendar.startOfDay(for: now)
        let yesterdayStart = calendar.date(byAdding: .day, value: -1, to: todayStart)!
        let weekStart = calendar.date(byAdding: .day, value: -6, to: todayStart)!

        var today: [SchemaV4.FocusSession] = []
        var yesterday: [SchemaV4.FocusSession] = []
        var thisWeek: [SchemaV4.FocusSession] = []
        var earlier: [SchemaV4.FocusSession] = []

        for session in sessions {
            let dayStart = calendar.startOfDay(for: session.startedAt)
            if dayStart >= todayStart {
                today.append(session)
            } else if dayStart >= yesterdayStart {
                yesterday.append(session)
            } else if dayStart >= weekStart {
                thisWeek.append(session)
            } else {
                earlier.append(session)
            }
        }

        var result: [(header: String, sessions: [SchemaV4.FocusSession])] = []
        if !today.isEmpty { result.append((header: "Today", sessions: today)) }
        if !yesterday.isEmpty { result.append((header: "Yesterday", sessions: yesterday)) }
        if !thisWeek.isEmpty { result.append((header: "This Week", sessions: thisWeek)) }
        if !earlier.isEmpty { result.append((header: "Earlier", sessions: earlier)) }
        return result
    }

    // MARK: - Formatting Helpers

    private func formatDuration(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        if hours > 0 && minutes > 0 { return "\(hours)h \(minutes) min" }
        if hours > 0 { return "\(hours)h" }
        return "\(minutes) min"
    }
}
