import SwiftUI

/// Part 2 plan 3, Task 3 (G8 to G12; rulings C2, C3). Renders the hybrid OB-1 ruled: the SHIPPED
/// `StartingScheduleFlowView` for the intake step, with its `onDraft` hook set so "Build it"
/// hands the answers and draft to `RedesignStartingScheduleFlowModel` instead of showing the
/// shipped reveal, and `StartingScheduleScreen` (the node) for the reveal step over the model's
/// mapped rows. The intake stays mounted underneath the reveal (opacity, not removal) so Back
/// from the reveal returns to the member's own answers rather than an emptied form; it is hidden
/// from hit testing and from VoiceOver while the reveal is up.
///
/// Live route: the writer, signal, hour handoff and advance come from the container. DEBUG
/// seeds (`-titheSeedSchedule intake|reveal [-titheSeedScheduleRows spec]
/// [-titheSeedScheduleAnswers <timing>,<amount>,<days>]`, `OnboardingSeed.schedule(arguments:)`):
/// `reveal` with `spec` rows renders `RedesignScheduleRow.draft`, the frame's three literal
/// rows, so a seeded capture matches the fixture route byte for byte (ruling C3); `reveal` with
/// seeded answers builds a REAL draft through `StartingScheduleBuilder.build` over the
/// container's signal, the live-route capture the report shows beside it. `seed()` returns nil
/// unconditionally in Release.
struct RedesignStartingScheduleFlow: View {
    @StateObject private var model: RedesignStartingScheduleFlowModel
    private let onComplete: () -> Void

    init(writer: ScheduleWriter, makeSignal: @escaping () -> AuditSignal,
         setEarliestHour: @escaping (Int?) -> Void, onComplete: @escaping () -> Void) {
        self.onComplete = onComplete
        let initial = Self.initialState(seed: Self.seed(), makeSignal: makeSignal)
        _model = StateObject(wrappedValue: RedesignStartingScheduleFlowModel(initial: initial, writer: writer,
                                                                              setEarliestHour: setEarliestHour, onComplete: onComplete))
    }

    var body: some View {
        ZStack {
            StartingScheduleFlowView(onSuede: true, onFinish: onComplete, onDraft: { answers, blocks in
                model.receiveDraft(answers: answers, blocks: blocks)
            })
            .opacity(model.state.step == .intake ? 1 : 0)
            .allowsHitTesting(model.state.step == .intake)
            .accessibilityHidden(model.state.step != .intake)

            if model.state.step == .reveal {
                StartingScheduleScreen(
                    rows: model.state.rows,
                    primaryAction: { model.accept() },
                    secondaryAction: { model.startFromNothing() },
                    backAction: { model.back() }
                )
            }
        }
    }

    // MARK: DEBUG state seed

    typealias Seed = (step: StartingScheduleStep, specRows: Bool, answers: IntakeAnswers?)

    private static func seed() -> Seed? {
        #if DEBUG
        return OnboardingSeed.schedule(arguments: ProcessInfo.processInfo.arguments)
        #else
        return nil
        #endif
    }

    /// Internal, not private, so `RedesignStartingScheduleFlowTests` can pin the seed-to-state
    /// rule directly: `spec` rows win over seeded answers; seeded answers build a real draft; a
    /// `reveal` seed with neither lands on an empty reveal; no seed is the intake.
    static func initialState(seed: Seed?, makeSignal: () -> AuditSignal) -> StartingScheduleFlowState {
        #if DEBUG
        guard let seed, seed.step == .reveal else { return .intake }
        if seed.specRows {
            return StartingScheduleFlowState(step: .reveal, answers: seed.answers, draft: [], rows: RedesignScheduleRow.draft)
        }
        if let answers = seed.answers {
            let draft = StartingScheduleBuilder.build(answers: answers, signal: makeSignal())
            return StartingScheduleFlowState(step: .reveal, answers: answers, draft: draft,
                                             rows: RedesignScheduleRowMapping.rows(answers: answers, blocks: draft))
        }
        return StartingScheduleFlowState(step: .reveal, answers: nil, draft: [], rows: [])
        #else
        return .intake
        #endif
    }
}
