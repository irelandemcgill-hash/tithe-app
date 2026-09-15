import SwiftUI

// MARK: - StartingScheduleScreen
//
// Redesign Phase 4 (`_claude_code/screens/04-convergence.md`: `startingSchedule`). Router-only —
// same shape as `CharityPickerScreen`'s boundary trace: this file never imports or calls the
// SHIPPED intake/reveal logic (`StartingScheduleBuilder.build`/`.resolveDays`,
// `StartingScheduleBlock`, `IntakeAnswers`, `AuditSignal`) — pinned by
// `ConvergencePinTests.testNoScreenFileTouchesShippedMoneyPathOrScheduleBuilderFiles`. The
// founder's FD on row grammar is settled by the frame itself — this is a pure reveal VISUAL of
// three fixed rows, not a re-implementation of the real draft-generation algorithm.
//
// GROUND TRUTH: `Tithe Prototype.dc.html:1267` (`case 'startingSchedule'`), read directly.
// `rows` content block = `TitheFactCell(style: .tile, emphasis: .label)`, the exact shape
// `LinkCompleteScreen` (Phase 3) already established — extended here to three cells rather than
// one, no new type. Row `tone` in the markup is `rgba(245,241,234,0.72)`; resolved to the
// nearest ladder rung `.soft` (0.66), same "8% relative difference on a trailing micro-value,
// not a new-tone-worthy gap" judgment `LinkCompleteScreen.Copy.rowValue`'s own doc comment
// already made for the identical literal.
struct StartingScheduleScreen: View {
    /// Three rows by default — the frame's own draft (`04-convergence.md`'s own table, matching
    /// `Tithe Prototype.dc.html:1270-1274` verbatim). An empty array renders no rows and no
    /// scroll content, matching the section's own acceptance line: "'Start from nothing'
    /// produces an empty schedule rather than a zero-filled one" — never a placeholder row.
    var rows: [RedesignScheduleRow] = RedesignScheduleRow.draft
    var primaryAction: () -> Void = {}
    var secondaryAction: () -> Void = {}
    var backAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, contentTop: .standard, gutter: .dense, justify: .top) {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    head
                    VStack(spacing: Metrics.rowGap) {
                        ForEach(rows) { row in
                            TitheFactCell(.init(
                                row.label,
                                row.value,
                                note: row.note,
                                style: .tile,
                                emphasis: .label,
                                tone: .soft
                            ))
                        }
                    }
                }
            }
            TitheOnboardingSpineChrome(index: nil, backAction: backAction)
            bottomCTAs
        }
    }

    private var head: some View {
        VStack(alignment: .leading, spacing: Metrics.headGap) {
            Text(Copy.headline)
                .font(TitheTypography.headlineBold)
                .tracking(TitheTypography.RedesignTracking.headlineBold)
                .foregroundStyle(TitheColors.creamInk)
                .titheLineBox(.headlineBold)
            Text(Copy.sub)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                .titheLineBox(.subLarge)
                // `Tithe Prototype.dc.html:869` gives the sub a measure: `subMeasure: stmt ?
                // '30ch' : (centeredFlow ? '28ch' : '33ch')`. `case 'startingSchedule'` carries
                // `rows` so `stmt` is false; not in `centeredFlow`.
                .frame(maxWidth: TitheSubMeasure.standard.points, alignment: .leading)
        }
    }

    private var bottomCTAs: some View {
        VStack(spacing: Metrics.ctaGap) {
            // Ruling A-3's de-duplication: "Looks right" runs
            // `RedesignStartingScheduleFlowModel.accept()`, whose `ScheduleWriter` already plays
            // `TitheHaptics.commit()` (`RedesignOnboardingContainerView.swift:201`) — the
            // weighty `.heavy` of a real commitment, fired only once the schedule is actually
            // written. The pill's lighter `.action` on top would arrive first and blunt it.
            TithePillButton(Copy.cta, haptic: .none, action: primaryAction)
            Button(action: secondaryAction) {
                Text(Copy.secondary)
                    .font(TitheTypography.bodySmall) // Roman 16 — "16 = brand body minimum" rung
                    .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                    .titheLineBox(.bodySmall)
            }
            .frame(height: Metrics.secondaryHeight)
        }
        .padding(.horizontal, TitheGroundScreen<EmptyView>.Metrics.gutterValue(for: .dense))
        .padding(.bottom, TitheSpacing.contentBottom)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
    }

    private enum Copy {
        static let headline = "Your schedule."
        static let sub = "A draft, based on what you told us. Change anything now or later."
        static let cta = "Looks right"
        static let secondary = "Start from nothing"
    }

    private enum Metrics {
        static let headGap: CGFloat = 11 // non-statement head gap (00-SHELL.md)
        static let gap: CGFloat = 20 // row override — head-to-block gap, "gap 20" (04-convergence.md)
        static let rowGap: CGFloat = 9 // "rows (record cells) — VStack gap 9" (00-SHELL.md)
        static let ctaGap: CGFloat = 8 // "CTA block ... gap 8" (00-SHELL.md)
        static let secondaryHeight: CGFloat = 44 // "secondary: height 44" (00-SHELL.md)
    }
}

/// One `startingSchedule` row. A plain, non-DEBUG value type (same "must compile in Release"
/// reasoning `RedesignOnboardingPath` already established) — `ScreenFixtures` supplies the
/// default VALUE via `StartingScheduleScreen.rows`'s own default, not the type itself.
struct RedesignScheduleRow: Identifiable {
    let id = UUID()
    let label: String
    /// Trailing value ("Mon–Fri" / "Daily") — rendered uppercase by `TitheMicroLabel`'s own
    /// `.value` variant, matching the source markup's `text-transform` (the frame's own string
    /// is title-case; the shell's trailing-value rung applies uppercase at render time, not in
    /// the data).
    let value: String
    let note: String

    /// The frame's own three-row draft, `Tithe Prototype.dc.html:1270-1274` verbatim.
    static let draft: [RedesignScheduleRow] = [
        .init(label: "Morning routine", value: "Mon–Fri", note: "7:00–8:30 AM"),
        .init(label: "Deep work", value: "Mon–Fri", note: "9:00–11:30 AM"),
        .init(label: "Evening wind down", value: "Daily", note: "9:30–11:00 PM"),
    ]
}

#Preview("startingSchedule") {
    StartingScheduleScreen()
}
