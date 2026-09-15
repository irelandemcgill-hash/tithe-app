import SwiftUI

// MARK: - RedesignClarityContent / RedesignClarityResolver / RedesignClarityMapping
//
// Other tabs plan (2026-09-13), Task 1 (G8, G10-G16; rulings T4, T6, T7). Same shape as
// `RedesignScheduleMapping`: `RedesignClarityScreen` stays router-only visual, and this file is
// where its `Fixture`/`Copy` shapes meet `LedgerNarrative`, `PatternsEngine`, `AuditResult` and
// Worthy Habits — none of which this file imports or names; every function below takes plain
// values, so the screen keeps naming no service. `RedesignClarityContent.fixture` is built FROM
// the screen's own `Fixture`/`Copy` field for field.
struct RedesignClarityContent: Equatable {
    struct Bar: Equatable {
        let height: CGFloat
        let day: String
    }

    struct Split: Equatable {
        let label: String
        let value: String
        let fraction: CGFloat
        let fill: Color
    }

    struct Stat: Equatable {
        let value: String
        let label: String
    }

    struct Insight: Equatable {
        let line: String
        /// G14: the shipped `PatternsEngine.weekdayPatternCopy()` yields one line only — the
        /// engine has no second line — so `sub` is optional here even though every fixture
        /// insight carries one (P-9 is not yet founder-ruled).
        let sub: String?
    }

    struct AuditRow: Equatable {
        let key: String
        let value: String
    }

    let figure: String
    let figureCaption: String
    let scope: String
    let lens: String
    let bars: [Bar]
    /// G12, ruling T7: `FocusSession` carries no path, so a live member has no per-path hours to
    /// show — empty, not zero-filled. The fixture keeps its three rows.
    let splits: [Split]
    let stats: [Stat]
    let standardFraction: CGFloat?
    let standardLabel: String?
    /// G14: absent (empty array), never zero-filled, when the engine has nothing to say.
    let insights: [Insight]
    /// G15: rows omit any empty source list; "Most vulnerable" has no live source and is never
    /// synthesized here.
    let auditRows: [AuditRow]
    let auditTaken: String?
    let habitsCount: String
    /// Worthy Habits plan (2026-09-14), Task 0. The card's own rows — the same four facts
    /// `RedesignHabitsScreen` draws, so the card and the tab cannot disagree about what is
    /// marked. Defaulted to the fixture rows so the Task 2 container's call site is
    /// unchanged and `clarHabits` / `clarHabitsBound` are byte-identical.
    var habitRows: [RedesignHabitRowContent] = RedesignHabitsContent.fixture.habits

    /// Exactly `RedesignClarityScreen.Fixture`'s (and `.Copy`'s) own values, transcribed field for
    /// field. `Fixture`/`Copy` stay untouched (pins read them); this is built FROM them.
    static let fixture = RedesignClarityContent(
        figure: RedesignClarityScreen.Copy.figure,
        figureCaption: RedesignClarityScreen.Copy.figureCaption,
        scope: RedesignClarityScreen.Copy.activeScope,
        lens: RedesignClarityScreen.Copy.activeLens,
        bars: RedesignClarityScreen.Fixture.bars.map { Bar(height: $0.height, day: $0.day) },
        splits: RedesignClarityScreen.Fixture.splits.map { Split(label: $0.label, value: $0.value, fraction: $0.fraction, fill: $0.fill) },
        stats: RedesignClarityScreen.Fixture.stats.map { Stat(value: $0.value, label: $0.label) },
        standardFraction: RedesignClarityScreen.Fixture.standardFraction,
        standardLabel: RedesignClarityScreen.Copy.standardLabel,
        insights: RedesignClarityScreen.Fixture.insights.map { Insight(line: $0.line, sub: $0.sub) },
        auditRows: RedesignClarityScreen.Fixture.auditRows.map { AuditRow(key: $0.key, value: $0.value) },
        auditTaken: RedesignClarityScreen.Copy.auditTaken,
        habitsCount: RedesignClarityScreen.Copy.habitsCount
    )
}

/// G8, ruling T4: unreadable (the ledger store) beats empty (no session has ever ended) beats
/// normal — Home's own two rules (`ConsequenceStore().isUnreadable`, `ledgerNarrative.reclaimed
/// .isEmpty`) applied to the tab, same precedence order as `RedesignScheduleResolver`.
enum RedesignClarityResolver {
    static func resolve(isLedgerUnreadable: Bool, hasAnySession: Bool) -> RedesignClarityScreen.State {
        if isLedgerUnreadable { return .unreadable }
        if !hasAnySession { return .empty }
        return .normal
    }
}

enum RedesignClarityMapping {

    /// `:1456`'s own rule — a zero day is a 4pt TRACK (`RedesignClarityScreen.Metrics
    /// .barMinHeight`), never a zero-height bar: this returns height `0` for a silent day, and the
    /// screen's own `max(bar.height, barMinHeight)` floors it at render time, exactly as the
    /// fixture's own zero bars do.
    static func bars(sessionSeconds byWeekday: [Int], maxHeight: CGFloat = 88) -> [RedesignClarityContent.Bar] {
        let letters = Array("SMTWTFS").map(String.init)
        let maxSeconds = byWeekday.max() ?? 0
        return byWeekday.enumerated().map { index, seconds in
            let day = index < letters.count ? letters[index] : ""
            guard seconds > 0, maxSeconds > 0 else { return RedesignClarityContent.Bar(height: 0, day: day) }
            return RedesignClarityContent.Bar(height: CGFloat(seconds) / CGFloat(maxSeconds) * maxHeight, day: day)
        }
    }

    static func figure(allTimeFocusSeconds: Int) -> String {
        LedgerNarrative.formatDuration(seconds: allTimeFocusSeconds)
    }

    static func stats(weekFocusSeconds: Int, allTimeFocusSeconds: Int) -> [RedesignClarityContent.Stat] {
        [
            .init(value: LedgerNarrative.formatDuration(seconds: weekFocusSeconds), label: "redirected this week"),
            .init(value: LedgerNarrative.formatDuration(seconds: allTimeFocusSeconds), label: "reclaimed all time"),
        ]
    }

    /// G14: one insight when the engine gives a line, none when it does not — never a placeholder
    /// and never more than the "one insight maximum" the section's acceptance line names. `sub` is
    /// absent (P-9 is proposed, not ruled).
    static func insights(patternLine: String?) -> [RedesignClarityContent.Insight] {
        guard let patternLine, !patternLine.isEmpty else { return [] }
        return [RedesignClarityContent.Insight(line: patternLine, sub: nil)]
    }

    /// G15: "Where it goes" from the audit's platforms, "What matters" from its wants; "Most
    /// vulnerable" has no live source and is never rendered. Either list being empty omits its
    /// own row rather than showing an empty value.
    static func auditRows(platforms: [String], wants: [String]) -> [RedesignClarityContent.AuditRow] {
        var rows: [RedesignClarityContent.AuditRow] = []
        if !platforms.isEmpty {
            rows.append(.init(key: "Where it goes", value: platforms.joined(separator: ", ")))
        }
        if !wants.isEmpty {
            rows.append(.init(key: "What matters", value: wants.joined(separator: ", ")))
        }
        return rows
    }

    /// "Taken 12 July" (P-12) from the audit's own `completedAt`; nil (no audit) reads nil.
    static func auditTaken(completedAt: Date?, locale: Locale) -> String? {
        guard let completedAt else { return nil }
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateFormat = "d MMMM"
        return "Taken \(formatter.string(from: completedAt))"
    }

    /// "2 of 5 today" (P-11) — the fixture's own grammar, generalized: `total` habits, `total -
    /// unmarkedToday` marked so far today.
    static func habitsCount(total: Int, unmarkedToday: Int) -> String {
        "\(total - unmarkedToday) of \(total) today"
    }

    /// Worthy Habits plan (2026-09-14), Task 0. The card's rows, from the member's own active
    /// habits — `(id, name, isCompletedToday)` triples rather than a model type, so this file
    /// still names no service and still imports nothing.
    ///
    /// R-1 (FD-57): a cue reaches the row BY ID, so a habit with no cue is a row with no
    /// sub-line rather than a row with an empty one (Do-NOT #8). No tenure: the card's row is
    /// the label and the mark, and `Tithe Tabs.dc.html:576` gives it no tenure column.
    static func habitRows(records: [(id: String, name: String, isCompletedToday: Bool)],
                          cues: [String: String] = [:]) -> [RedesignHabitRowContent] {
        records.map { record in
            RedesignHabitRowContent(
                id: record.id,
                label: record.name,
                cue: cues[record.id] ?? "",
                tenure: "",
                marked: record.isCompletedToday
            )
        }
    }

    /// `:1500-1508` — `unset` when the member has chosen no habits, `bound` when the shield holds
    /// past the time until all are marked, else `chosen`.
    static func habitsState(activeCount: Int, isBound: Bool) -> RedesignClarityScreen.HabitsState {
        if activeCount == 0 { return .unset }
        return isBound ? .bound : .chosen
    }
}
