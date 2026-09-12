import XCTest
@testable import Tithe

/// Part 2 plan 3, Task 3 (G8 to G12; ruling C2). `RedesignStartingScheduleFlowModel` holds the
/// intake's answers and draft, maps the reveal's rows, and performs the shipped acceptance in the
/// shipped order (write, hour handoff, advance) or the empty exit (no write, nil, advance).
@MainActor
final class RedesignStartingScheduleFlowModelTests: XCTestCase {

    private final class Recorder {
        var calls: [String] = []
    }

    private func makeModel(initial: StartingScheduleFlowState = .intake, recorder: Recorder) -> RedesignStartingScheduleFlowModel {
        RedesignStartingScheduleFlowModel(
            initial: initial,
            writer: ScheduleWriter { blocks in recorder.calls.append("write(\(blocks.count))") },
            setEarliestHour: { hour in recorder.calls.append("hour(\(hour.map(String.init) ?? "nil"))") },
            onComplete: { recorder.calls.append("complete") }
        )
    }

    private func draft(timing: AttentionTiming = .morning, amount: FocusAmount = .coupleBlocks) -> (IntakeAnswers, [StartingScheduleBlock]) {
        let answers = IntakeAnswers(timing: timing, amount: amount, days: .weekdays)
        let signal = AuditSignal(selectedPlatformCount: 1, titheMethod: "future", titheAmount: 25, appSelectionData: nil)
        return (answers, StartingScheduleBuilder.build(answers: answers, signal: signal))
    }

    func test_receiveDraftMovesToRevealWithRows() {
        let recorder = Recorder()
        let model = makeModel(recorder: recorder)
        let (answers, blocks) = draft()
        model.receiveDraft(answers: answers, blocks: blocks)
        XCTAssertEqual(model.state.step, .reveal)
        XCTAssertEqual(model.state.draft.count, 10)
        XCTAssertEqual(model.state.rows.count, 2)
        XCTAssertEqual(model.state.rows[0].label, "Mornings")
        XCTAssertTrue(recorder.calls.isEmpty, "nothing is written until the member accepts")
    }

    /// *** NAMED MUTANT (a) — skipping the hour handoff leaves celebration with no line. ***
    func test_acceptWritesBlocksSetsEarliestHourThenAdvances() {
        let recorder = Recorder()
        let model = makeModel(recorder: recorder)
        let (answers, blocks) = draft(timing: .morning, amount: .coupleBlocks)
        model.receiveDraft(answers: answers, blocks: blocks)
        model.accept()
        XCTAssertEqual(recorder.calls, ["write(10)", "hour(8)", "complete"], "the shipped order: write, handoff, advance")
    }

    func test_acceptHandsOffTheEarliestSlotNotTheFirstBlock() {
        let recorder = Recorder()
        let model = makeModel(recorder: recorder)
        let answers = IntakeAnswers(timing: .lateNight, amount: .coupleBlocks, days: .everyDay)
        let blocks = StartingScheduleBuilder.build(answers: answers, signal: AuditSignal(selectedPlatformCount: 0, titheMethod: nil, titheAmount: 0, appSelectionData: nil))
        model.receiveDraft(answers: answers, blocks: blocks)
        model.accept()
        XCTAssertEqual(recorder.calls, ["write(14)", "hour(20)", "complete"])
    }

    func test_startFromNothingWritesNothingSetsNilThenAdvances() {
        let recorder = Recorder()
        let model = makeModel(recorder: recorder)
        let (answers, blocks) = draft()
        model.receiveDraft(answers: answers, blocks: blocks)
        model.startFromNothing()
        XCTAssertEqual(recorder.calls, ["hour(nil)", "complete"])
    }

    /// *** NAMED MUTANT (e) — an empty draft accepted as a schedule would hand off nil AFTER a
    /// write of nothing; the shipped reveal disables accept on an empty draft instead (review M4). ***
    func test_acceptOnAnEmptyDraftIsTheEmptyExit() {
        let recorder = Recorder()
        let model = makeModel(recorder: recorder)
        model.receiveDraft(answers: IntakeAnswers(timing: .morning, amount: .oneShortBlock, days: .custom([])), blocks: [])
        XCTAssertEqual(model.state.step, .reveal)
        model.accept()
        XCTAssertEqual(recorder.calls, ["hour(nil)", "complete"], "nothing written, no hour, advance — never write([])")
    }

    /// The shipped container must never set the hook: ruling C2's "Release behaviour identical
    /// when nil" rests on `OnboardingContainerView.swift`'s call site staying as shipped
    /// (review I1). Comment-stripped source scan, house convention.
    func test_shippedContainerNeverSetsOnDraft() throws {
        var directory = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        while directory.path != "/" && !FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
            directory = directory.deletingLastPathComponent()
        }
        let source = try String(contentsOf: directory.appendingPathComponent("Tithe/OnboardingContainerView.swift"), encoding: .utf8)
        let code = source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
        XCTAssertFalse(code.contains("onDraft"), "the shipped container must call StartingScheduleFlowView without the redesign hook")
        XCTAssertTrue(code.contains("StartingScheduleFlowView(onSuede: true, onFinish: { state.advance() })"), "the shipped call site is the one ruling C2 cites")
    }

    func test_acceptAndStartFromNothingAreIgnoredOnTheIntakeStep() {
        let recorder = Recorder()
        let model = makeModel(recorder: recorder)
        model.accept()
        model.startFromNothing()
        XCTAssertTrue(recorder.calls.isEmpty)
    }

    func test_completionFiresOnce() {
        let recorder = Recorder()
        let model = makeModel(recorder: recorder)
        let (answers, blocks) = draft()
        model.receiveDraft(answers: answers, blocks: blocks)
        model.accept()
        model.accept()
        model.startFromNothing()
        XCTAssertEqual(recorder.calls.filter { $0 == "complete" }.count, 1)
    }

    func test_backFromRevealReturnsToIntakeAndKeepsTheDraft() {
        let recorder = Recorder()
        let model = makeModel(recorder: recorder)
        let (answers, blocks) = draft()
        model.receiveDraft(answers: answers, blocks: blocks)
        model.back()
        XCTAssertEqual(model.state.step, .intake)
        XCTAssertEqual(model.state.draft.count, 10, "back does not discard; the intake re-hands a fresh draft on Build it")
        model.back()
        XCTAssertEqual(model.state.step, .intake)
    }

    // MARK: - seed-to-state rule (DEBUG)

    func test_specRowsSeedRendersTheFrameRowsWithAnEmptyDraft() {
        let state = RedesignStartingScheduleFlow.initialState(seed: (step: .reveal, specRows: true, answers: nil),
                                                              makeSignal: { AuditSignal(selectedPlatformCount: 0, titheMethod: nil, titheAmount: 0, appSelectionData: nil) })
        XCTAssertEqual(state.step, .reveal)
        XCTAssertTrue(state.draft.isEmpty)
        XCTAssertEqual(state.rows.map(\.label), RedesignScheduleRow.draft.map(\.label))
        XCTAssertEqual(state.rows.map(\.note), RedesignScheduleRow.draft.map(\.note))
    }

    func test_seededAnswersBuildARealDraft() {
        let answers = IntakeAnswers(timing: .morning, amount: .coupleBlocks, days: .weekdays)
        let state = RedesignStartingScheduleFlow.initialState(seed: (step: .reveal, specRows: false, answers: answers),
                                                              makeSignal: { AuditSignal(selectedPlatformCount: 0, titheMethod: "future", titheAmount: 25, appSelectionData: nil) })
        XCTAssertEqual(state.step, .reveal)
        XCTAssertEqual(state.draft.count, 10)
        XCTAssertEqual(state.rows.count, 2)
        XCTAssertEqual(state.draft.first?.redirectAmount, 25)
    }

    func test_noSeedIsTheIntake() {
        let state = RedesignStartingScheduleFlow.initialState(seed: nil, makeSignal: { AuditSignal(selectedPlatformCount: 0, titheMethod: nil, titheAmount: 0, appSelectionData: nil) })
        XCTAssertEqual(state.step, .intake)
        XCTAssertTrue(state.rows.isEmpty)
    }
}
