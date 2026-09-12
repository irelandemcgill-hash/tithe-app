import Foundation

// MARK: - StartingScheduleStep / StartingScheduleFlowState / RedesignStartingScheduleFlowModel
//
// Part 2 plan 3, Task 3 (G8 to G12; rulings C2, C3). OB-1 (founder, 2026-08-31) is the hybrid:
// the shipped intake survives and the reveal renders in the node grammar. The shipped
// `StartingScheduleFlowView` hands its answers and draft out through its additive `onDraft`
// hook instead of switching to its own reveal; this model holds them, maps the draft to the
// reveal's rows, and on "Looks right" performs the shipped acceptance (`acceptAll`,
// `StartingScheduleFlowView.swift:207-226`) through a `ScheduleWriter` the container supplies,
// then hands the draft's earliest hour to `OnboardingState.startingScheduleEarliestHour` (the
// OB-1 celebration handoff, whose writer the C3 port left behind) and advances. "Start from
// nothing" writes nothing, hands nil, advances (the section's acceptance line: an empty
// schedule, never a zero-filled one).

enum StartingScheduleStep: Equatable {
    case intake
    case reveal
}

struct StartingScheduleFlowState {
    var step: StartingScheduleStep
    var answers: IntakeAnswers?
    var draft: [StartingScheduleBlock]
    var rows: [RedesignScheduleRow]

    static let intake = StartingScheduleFlowState(step: .intake, answers: nil, draft: [], rows: [])
}

/// The shipped acceptance's side effects, supplied by the container over its own
/// `modelContext` and `scheduleService`, so the model (and its tests) never touch SwiftData.
struct ScheduleWriter {
    let write: ([StartingScheduleBlock]) -> Void
}

@MainActor
final class RedesignStartingScheduleFlowModel: ObservableObject {
    @Published private(set) var state: StartingScheduleFlowState

    private let writer: ScheduleWriter
    private let setEarliestHour: (Int?) -> Void
    private let onComplete: () -> Void
    private var hasCompleted = false

    init(initial: StartingScheduleFlowState, writer: ScheduleWriter,
         setEarliestHour: @escaping (Int?) -> Void, onComplete: @escaping () -> Void) {
        self.state = initial
        self.writer = writer
        self.setEarliestHour = setEarliestHour
        self.onComplete = onComplete
    }

    // MARK: - intents

    /// The intake's "Build it" (`buildDraft`, `StartingScheduleFlowView.swift:190-206`) arriving
    /// through the `onDraft` hook: keep the answers and draft, map the rows, show the reveal.
    func receiveDraft(answers: IntakeAnswers, blocks: [StartingScheduleBlock]) {
        state.answers = answers
        state.draft = blocks
        state.rows = RedesignScheduleRowMapping.rows(answers: answers, blocks: blocks)
        state.step = .reveal
    }

    /// "Looks right": the shipped writes, then the hour handoff, then advance — in that order,
    /// so a crash mid-write can never leave a handed-off hour without its schedule. An empty
    /// draft (unreachable from the shipped intake, whose three day choices are never empty;
    /// reachable on a DEBUG seeded reveal) is the empty exit, never an accepted schedule: the
    /// shipped reveal disables accept on an empty draft (`StartingScheduleFlowView.swift`,
    /// `isEnabled: !draft.isEmpty`), review M4.
    func accept() {
        guard state.step == .reveal, !hasCompleted else { return }
        guard !state.draft.isEmpty else { startFromNothing(); return }
        hasCompleted = true
        writer.write(state.draft)
        setEarliestHour(StartingScheduleBuilder.earliestStartHour(in: state.draft))
        onComplete()
    }

    /// "Start from nothing": nothing written, no hour, advance.
    func startFromNothing() {
        guard state.step == .reveal, !hasCompleted else { return }
        hasCompleted = true
        setEarliestHour(nil)
        onComplete()
    }

    /// Back on the reveal returns to the intake (G12); the intake itself draws no back
    /// (`OnboardingState.swift:137`), so there is nothing to do on `.intake`.
    func back() {
        guard state.step == .reveal else { return }
        state.step = .intake
    }
}
