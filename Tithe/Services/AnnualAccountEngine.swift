import Foundation
import SwiftUI

// MARK: - AnnualAccountEngine (C1 — STAGED)

/// The Annual Account: a member's year, aggregated on-device for the
/// typeset year-page — the private inverse of Wrapped (NET-NEW #8,
/// NORTH-STAR-SYNTHESIS item 8). Reclaimed hours, sessions kept, the
/// consequences that fired stated plainly, and the intentions the member
/// kept naming (vision §6's "intention memory" made visible once a year).
///
/// Pure over provided data — no store coupling, fully testable, nothing
/// leaves the device. No live surface consumes this yet; the render view
/// below is a labeled prototype, unreferenced by any screen.
///
/// Register note: the page STATES, it never celebrates and never shames
/// (CONSUMER-BEHAVIOR: attribute to events, not the self; no confetti —
/// vision §4's "felt, never celebrated").
struct AnnualAccountEngine {

    let year: Int
    private let sessions: [FocusSession]
    private let consequences: [ConsequenceRecord]
    private let calendar: Calendar

    /// Sessions and consequence records are filtered to `year` on init so
    /// every computed value below is already year-scoped.
    init(
        sessions: [FocusSession],
        consequences: [ConsequenceRecord],
        year: Int,
        calendar: Calendar = .current
    ) {
        self.year = year
        self.calendar = calendar
        self.sessions = sessions.filter { calendar.component(.year, from: $0.startedAt) == year }
        self.consequences = consequences.filter { calendar.component(.year, from: $0.triggeredAt) == year }
    }

    // MARK: - The numbers

    /// Hours from COMPLETED sessions only — reclaimed means kept.
    var hoursReclaimed: Double {
        Double(sessions.filter { $0.outcome == .completed }
            .reduce(0) { $0 + $1.durationSeconds }) / 3600.0
    }

    var sessionsKept: Int { sessions.filter { $0.outcome == .completed }.count }
    var sessionsTotal: Int { sessions.count }

    /// Every consequence that fired this year, whatever its method or
    /// resolution — the year stated plainly includes the word kept late.
    var consequencesFired: Int { consequences.count }

    /// Dollars that actually moved (completed money consequences).
    var totalRedirected: Double {
        consequences
            .filter { $0.method != .wellbeing && $0.outcome == .completed }
            .reduce(0) { $0 + $1.amountOrGoal }
    }

    /// Month (1-12) with the most completed focus hours, nil with no
    /// completed sessions.
    var strongestMonth: Int? {
        let completed = sessions.filter { $0.outcome == .completed }
        guard !completed.isEmpty else { return nil }
        let byMonth = Dictionary(grouping: completed) {
            calendar.component(.month, from: $0.startedAt)
        }.mapValues { $0.reduce(0) { $0 + $1.durationSeconds } }
        return byMonth.max { $0.value < $1.value }?.key
    }

    var firstSessionDate: Date? { sessions.map(\.startedAt).min() }

    var longestSessionMinutes: Int? {
        sessions.filter { $0.outcome == .completed }
            .map { $0.durationSeconds / 60 }
            .max()
    }

    // MARK: - Intention memory

    /// The intentions the member kept naming, ranked by how often they
    /// named them — "the gap between your stated and lived priorities"
    /// surfaced gently. Case-insensitive dedupe keeps "Writing" and
    /// "writing" one intention; the display form is the first-seen casing.
    var namedIntentions: [(text: String, count: Int)] {
        var counts: [String: (display: String, count: Int)] = [:]
        for session in sessions {
            guard let intent = session.sessionIntent?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !intent.isEmpty else { continue }
            let key = intent.lowercased()
            if let existing = counts[key] {
                counts[key] = (existing.display, existing.count + 1)
            } else {
                counts[key] = (intent, 1)
            }
        }
        return counts.values
            .map { (text: $0.display, count: $0.count) }
            .sorted { $0.count != $1.count ? $0.count > $1.count : $0.text < $1.text }
    }

    /// Top intentions for the typeset page (the page has room for five).
    var pageIntentions: [String] {
        Array(namedIntentions.prefix(5).map(\.text))
    }

    /// True when there is enough of a year to typeset at all.
    var hasAccount: Bool { !sessions.isEmpty }
}

// MARK: - AnnualAccountPageView (STAGED PROTOTYPE — unreferenced)

/// Typeset render of the Annual Account. Prototype in the
/// FitnessRingPrototypeView tradition: compiles, previewable, consumed by
/// no live screen. Final typography direction is Daniel's; this proves the
/// composition with the shipped tokens. Copy routes through CopyBank's
/// draft builders (flagged for CMO like every staged Clarity string).
struct AnnualAccountPageView: View {

    let engine: AnnualAccountEngine

    private var hoursText: String {
        engine.hoursReclaimed < 100
            ? String(format: "%.1f", engine.hoursReclaimed)
            : String(format: "%.0f", engine.hoursReclaimed)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.xl) {
            Text(CopyBank.Redesign.AnnualAccount.title(year: engine.year))
                .font(TitheTypography.captionLarge)
                .tracking(3)
                .textCase(.uppercase)
                .foregroundColor(TitheColors.secondaryText)

            VStack(alignment: .leading, spacing: TitheSpacing.xs) {
                Text(hoursText)
                    .font(TitheTypography.displayLarge)
                    .monospacedDigit()
                    .foregroundColor(TitheColors.primaryText)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text(CopyBank.Redesign.AnnualAccount.hoursLine)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.secondaryText)
            }

            Text(CopyBank.Redesign.AnnualAccount.sessionsLine(
                kept: engine.sessionsKept, total: engine.sessionsTotal
            ))
            .font(TitheTypography.bodyMedium)
            .foregroundColor(TitheColors.primaryText)

            if engine.consequencesFired > 0 {
                Text(CopyBank.Redesign.AnnualAccount.consequencesLine(count: engine.consequencesFired))
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.primaryText)
            }

            if !engine.pageIntentions.isEmpty {
                VStack(alignment: .leading, spacing: TitheSpacing.sm) {
                    Text(CopyBank.Redesign.AnnualAccount.intentionsHeading)
                        .font(TitheTypography.captionLarge)
                        .tracking(2)
                        .textCase(.uppercase)
                        .foregroundColor(TitheColors.secondaryText)
                    ForEach(engine.pageIntentions, id: \.self) { intention in
                        Text(intention)
                            .font(TitheTypography.headlineSmall)
                            .foregroundColor(TitheColors.primaryText)
                    }
                }
            }

            Spacer()
        }
        .padding(TitheSpacing.xxl)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(TitheColors.background.ignoresSafeArea())
        .accessibilityElement(children: .contain)
    }
}

#Preview("Annual Account — populated") {
    AnnualAccountPageView(engine: AnnualAccountEngine(
        sessions: [],
        consequences: [],
        year: 2026
    ))
}
