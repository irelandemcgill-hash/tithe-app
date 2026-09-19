import XCTest
@testable import Tithe

/// Part 2 plan 2, Task 5 (G5 to G11, G17, G19; ruling B2). `RedesignLinkFlowModel` drives the
/// four link screens over a `LinkAccountsBridge`: a link grants and moves forward, a Plaid exit
/// stays on the step with the pill re-enabled, "I'll do this later" completes the section with
/// whatever is linked so far, a second request while one is in flight is ignored, and a stale
/// outcome that lands after `back()` moved the flow elsewhere is discarded rather than applied.
@MainActor
final class RedesignLinkFlowModelTests: XCTestCase {

    private final class Recorder {
        var calls: [String] = []
    }

    private struct StubBridge: LinkAccountsBridge {
        var outcome: LinkOutcome
        var isVerifyingDestination: Bool = false
        var failureLine: String? = nil
        var onRecordCommitment: (() -> Void)?
        func requestLink(purpose: LinkPurpose) async -> LinkOutcome { outcome }
        func recordCommitment() async { onRecordCommitment?() }
    }

    /// A bridge whose `requestLink` suspends until the test resumes it — same shape as
    /// `RedesignPermissionsFlowModelTests`' own `AsyncStream` gate, used here to land a call
    /// mid-flight so `back()`/`skip()` can run while `isRequesting` is still true.
    ///
    /// `commitmentGate`, when supplied, makes `recordCommitment()` suspend the same way so
    /// `complete()`'s own guards (final review I1) can be exercised mid-flight; nil keeps the
    /// no-op behaviour every other test here already relies on.
    private struct GatedBridge: LinkAccountsBridge {
        let stream: AsyncStream<LinkOutcome>
        var commitmentGate: AsyncStream<Void>? = nil
        var isVerifyingDestination: Bool = false
        var failureLine: String? = nil
        func requestLink(purpose: LinkPurpose) async -> LinkOutcome {
            for await outcome in stream { return outcome }
            return .exited
        }
        func recordCommitment() async {
            guard let commitmentGate else { return }
            for await _ in commitmentGate { return }
        }
    }

    private func fixtureAccount() -> LinkedAccount {
        LinkedAccount(institutionName: "Chase", accountName: "Checking", accountMask: "4289", accountType: "checking")
    }

    private func makeModel(bridge: LinkAccountsBridge, initial: LinkFlowState, recorder: Recorder,
                           onComplete: @escaping () -> Void = {}, onBack: @escaping () -> Void = {}) -> RedesignLinkFlowModel {
        RedesignLinkFlowModel(
            bridge: bridge,
            initial: initial,
            saveDestination: { type in recorder.calls.append("saveDestination(\(type.rawValue))") },
            setLinked: { purpose, account in
                let name = purpose == .source ? "source" : "destination"
                recorder.calls.append("setLinked(\(name), \(account.accountMask))")
            },
            onComplete: onComplete,
            onBack: onBack
        )
    }

    // MARK: - happy path

    func test_happyPathThroughAllFourStepsLinksBothAccountsAndRecordsCommitment() async {
        let recorder = Recorder()
        var completed = false
        let account = fixtureAccount()
        let bridge = StubBridge(outcome: .linked(account), onRecordCommitment: { recorder.calls.append("recordCommitment") })
        let model = makeModel(
            bridge: bridge,
            initial: LinkFlowState(step: .choose, destination: nil, sourceAccount: nil, destinationAccount: nil, isRequesting: false),
            recorder: recorder,
            onComplete: { completed = true }
        )

        model.chooseDestination(.savings)
        XCTAssertEqual(model.state.step, .checking)

        await model.linkSource()
        XCTAssertEqual(model.state.step, .consent)
        XCTAssertEqual(model.state.sourceAccount, account)

        await model.linkDestination()
        XCTAssertEqual(model.state.step, .complete)
        XCTAssertEqual(model.state.destinationAccount, account)

        await model.complete()
        XCTAssertTrue(completed)

        XCTAssertEqual(recorder.calls, [
            "saveDestination(savings)",
            "setLinked(source, 4289)",
            "setLinked(destination, 4289)",
            "recordCommitment",
        ])
    }

    // MARK: - complete() in-flight and stale-step guards (final review I1)

    /// *** NAMED MUTANT (t) *** removing the `state.isRequesting`/`stepAtRequest` guards from
    /// `complete()` kills this: a second Continue tap while the first `recordCommitment()` is
    /// still in flight would fire `onComplete()` a second time, double-advancing the container
    /// past the paywall.
    func test_completeIgnoredWhileRequesting() async {
        let recorder = Recorder()
        let commitGate = AsyncStream<Void>.makeStream()
        var completeCount = 0
        let account = fixtureAccount()
        let model = makeModel(
            bridge: GatedBridge(stream: AsyncStream<LinkOutcome>.makeStream().stream, commitmentGate: commitGate.stream),
            initial: LinkFlowState(step: .complete, destination: .savings, sourceAccount: account, destinationAccount: account, isRequesting: false),
            recorder: recorder,
            onComplete: { completeCount += 1 }
        )

        let resolved = expectation(description: "second complete() ignored while the first is in flight")
        Task {
            let first = Task { await model.complete() }
            try? await Task.sleep(nanoseconds: 20_000_000)
            XCTAssertTrue(model.state.isRequesting)
            await model.complete()
            XCTAssertEqual(completeCount, 0, "the second call must not proceed while the first is in flight")
            commitGate.continuation.yield(())
            commitGate.continuation.finish()
            await first.value
            resolved.fulfill()
        }
        await fulfillment(of: [resolved], timeout: 2.0)

        XCTAssertEqual(completeCount, 1, "the in-flight call itself must still complete normally")
        XCTAssertFalse(model.state.isRequesting)
    }

    /// *** NAMED MUTANT (t) *** removing the `state.step == stepAtRequest` guard in
    /// `complete()` kills this: a commitment record that resolves after `back()` already moved
    /// the flow to `consent` would otherwise still call `onComplete()` and advance the container
    /// past the paywall from a step the member is no longer on.
    func test_staleCompleteAfterBackDoesNotAdvance() async {
        let recorder = Recorder()
        let commitGate = AsyncStream<Void>.makeStream()
        var completeCount = 0
        let account = fixtureAccount()
        let model = makeModel(
            bridge: GatedBridge(stream: AsyncStream<LinkOutcome>.makeStream().stream, commitmentGate: commitGate.stream),
            initial: LinkFlowState(step: .complete, destination: .savings, sourceAccount: account, destinationAccount: account, isRequesting: false),
            recorder: recorder,
            onComplete: { completeCount += 1 }
        )

        let resolved = expectation(description: "a stale complete() after back() does not advance")
        Task {
            let request = Task { await model.complete() }
            try? await Task.sleep(nanoseconds: 20_000_000)
            XCTAssertTrue(model.state.isRequesting)
            model.back()
            XCTAssertEqual(model.state.step, .consent, "back() moves synchronously even mid-request")
            commitGate.continuation.yield(())
            commitGate.continuation.finish()
            await request.value
            resolved.fulfill()
        }
        await fulfillment(of: [resolved], timeout: 2.0)

        XCTAssertEqual(completeCount, 0, "a stale commitment outcome must not fire onComplete after back() left the step")
        XCTAssertFalse(model.state.isRequesting)
    }

    // MARK: - Plaid exit

    func test_exitStaysOnStepAndReenablesThePill() async {
        let recorder = Recorder()
        let bridge = StubBridge(outcome: .exited)
        let model = makeModel(
            bridge: bridge,
            initial: LinkFlowState(step: .checking, destination: .savings, sourceAccount: nil, destinationAccount: nil, isRequesting: false),
            recorder: recorder
        )

        await model.linkSource()
        XCTAssertEqual(model.state.step, .checking, "a Plaid exit stays on the step")
        XCTAssertNil(model.state.sourceAccount)
        XCTAssertFalse(model.state.isRequesting, "the pill re-enables")
    }

    // MARK: - skip ("I'll do this later")

    func test_skipFromChooseAndCheckingCompletesWithNothingLinked() {
        let recorder = Recorder()

        var completedFromChoose = false
        let chooseModel = makeModel(
            bridge: StubBridge(outcome: .exited),
            initial: LinkFlowState(step: .choose, destination: .savings, sourceAccount: nil, destinationAccount: nil, isRequesting: false),
            recorder: recorder,
            onComplete: { completedFromChoose = true }
        )
        chooseModel.skip()
        XCTAssertTrue(completedFromChoose)
        XCTAssertNil(chooseModel.state.sourceAccount)

        var completedFromChecking = false
        let checkingModel = makeModel(
            bridge: StubBridge(outcome: .exited),
            initial: LinkFlowState(step: .checking, destination: .savings, sourceAccount: nil, destinationAccount: nil, isRequesting: false),
            recorder: recorder,
            onComplete: { completedFromChecking = true }
        )
        checkingModel.skip()
        XCTAssertTrue(completedFromChecking)
        XCTAssertNil(checkingModel.state.sourceAccount)
    }

    func test_skipIsIgnoredWhileVerifyingDestination() {
        let recorder = Recorder()
        var completed = false
        struct VerifyingBridge: LinkAccountsBridge {
            var isVerifyingDestination: Bool { true }
            var failureLine: String? { nil }
            func requestLink(purpose: LinkPurpose) async -> LinkOutcome { .exited }
            func recordCommitment() async {}
        }
        let model = makeModel(
            bridge: VerifyingBridge(),
            initial: LinkFlowState(step: .consent, destination: .savings, sourceAccount: fixtureAccount(), destinationAccount: nil, isRequesting: false),
            recorder: recorder,
            onComplete: { completed = true }
        )
        model.skip()
        XCTAssertFalse(completed, "skip() must be ignored while the destination link is verifying")
    }

    /// *** NAMED MUTANT (b) *** — letting `skip()` run while requesting kills this. The double
    /// tap is raced inside one `Task`, fulfilling an `XCTestExpectation` only once the whole
    /// sequence resolves, awaited with a deadline — same controller ruling Q9 shape
    /// `RedesignPermissionsFlowModelTests.test_secondTapWhileRequestingIsIgnored` already
    /// established, so a regressed guard times out instead of hanging the run.
    func test_skipIgnoredWhileRequesting() async {
        let recorder = Recorder()
        let gate = AsyncStream<LinkOutcome>.makeStream()
        let account = fixtureAccount()
        var completed = false
        let model = makeModel(
            bridge: GatedBridge(stream: gate.stream),
            initial: LinkFlowState(step: .checking, destination: .savings, sourceAccount: nil, destinationAccount: nil, isRequesting: false),
            recorder: recorder,
            onComplete: { completed = true }
        )

        let resolved = expectation(description: "skip ignored while requesting resolves before the deadline")
        Task {
            let request = Task { await model.linkSource() }
            try? await Task.sleep(nanoseconds: 20_000_000)
            XCTAssertTrue(model.state.isRequesting)
            model.skip()
            XCTAssertFalse(completed, "skip() must be ignored while a request is in flight, not queued")
            gate.continuation.yield(.linked(account))
            gate.continuation.finish()
            await request.value
            resolved.fulfill()
        }
        await fulfillment(of: [resolved], timeout: 2.0)

        XCTAssertEqual(model.state.step, .consent, "the in-flight request itself must still complete normally")
        XCTAssertFalse(completed)
    }

    // MARK: - stale outcome after back()

    /// *** NAMED MUTANT (a) *** — removing the `state.step == stepAtRequest` guard in
    /// `linkSource()`/`linkDestination()` kills this: a `.linked` outcome that resolves after
    /// `back()` already moved the flow to `choose` would otherwise re-link the source account
    /// and jump the flow back to `consent`, discarding the member's own Back tap.
    func test_staleOutcomeAfterBackIsDiscarded() async {
        let recorder = Recorder()
        let gate = AsyncStream<LinkOutcome>.makeStream()
        let account = fixtureAccount()
        let model = makeModel(
            bridge: GatedBridge(stream: gate.stream),
            initial: LinkFlowState(step: .checking, destination: .savings, sourceAccount: nil, destinationAccount: nil, isRequesting: false),
            recorder: recorder
        )

        let resolved = expectation(description: "stale outcome after back is discarded")
        Task {
            let request = Task { await model.linkSource() }
            try? await Task.sleep(nanoseconds: 20_000_000)
            XCTAssertTrue(model.state.isRequesting)
            model.back()
            XCTAssertEqual(model.state.step, .choose, "back() moves synchronously even mid-request")
            gate.continuation.yield(.linked(account))
            gate.continuation.finish()
            await request.value
            resolved.fulfill()
        }
        await fulfillment(of: [resolved], timeout: 2.0)

        XCTAssertEqual(model.state.step, .choose, "the late outcome must not move the flow a second time")
        XCTAssertNil(model.state.sourceAccount, "the late outcome must not link an account after back() already left the step")
        XCTAssertFalse(model.state.isRequesting)
        XCTAssertFalse(recorder.calls.contains { $0.hasPrefix("setLinked") }, "a discarded outcome must not write through setLinked")
    }

    // MARK: - initialStep (restore-from-facts)

    /// *** NAMED MUTANT (c) *** — swapping this rule (e.g. checking `destinationLinked` first)
    /// kills this pin.
    func test_initialStepFromFacts() {
        XCTAssertEqual(RedesignLinkFlowModel.initialStep(sourceLinked: false, destinationLinked: false), .choose, "none linked")
        XCTAssertEqual(RedesignLinkFlowModel.initialStep(sourceLinked: true, destinationLinked: false), .consent, "source only")
        XCTAssertEqual(RedesignLinkFlowModel.initialStep(sourceLinked: true, destinationLinked: true), .complete, "both linked")
        // Not a shipped-reachable state (the destination is never linked before the source), but
        // the rule reads `sourceLinked` first, matching `:88-93`'s own if/else-if order.
        XCTAssertEqual(RedesignLinkFlowModel.initialStep(sourceLinked: false, destinationLinked: true), .choose)
    }

    // MARK: - back()

    func test_backFromChooseLeavesTheSection() {
        let recorder = Recorder()
        var backCalled = false
        let model = makeModel(
            bridge: StubBridge(outcome: .exited),
            initial: LinkFlowState(step: .choose, destination: .savings, sourceAccount: nil, destinationAccount: nil, isRequesting: false),
            recorder: recorder,
            onBack: { backCalled = true }
        )
        model.back()
        XCTAssertTrue(backCalled)
    }

    func test_backStepsInternallyForLaterSteps() {
        let recorder = Recorder()
        let account = fixtureAccount()

        let checkingModel = makeModel(
            bridge: StubBridge(outcome: .exited),
            initial: LinkFlowState(step: .checking, destination: .savings, sourceAccount: nil, destinationAccount: nil, isRequesting: false),
            recorder: recorder
        )
        checkingModel.back()
        XCTAssertEqual(checkingModel.state.step, .choose)

        let consentModel = makeModel(
            bridge: StubBridge(outcome: .exited),
            initial: LinkFlowState(step: .consent, destination: .savings, sourceAccount: account, destinationAccount: nil, isRequesting: false),
            recorder: recorder
        )
        consentModel.back()
        XCTAssertEqual(consentModel.state.step, .checking)

        let completeModel = makeModel(
            bridge: StubBridge(outcome: .exited),
            initial: LinkFlowState(step: .complete, destination: .savings, sourceAccount: account, destinationAccount: account, isRequesting: false),
            recorder: recorder
        )
        completeModel.back()
        XCTAssertEqual(completeModel.state.step, .consent)
    }

    // MARK: - source-scan: the funding-source gate is out of onboarding entirely (witness model)

    /// Part 2 plan 2, Task 6 v2 (witness model re-base, founder rulings 2026-09-11).
    /// `LinkAccountsHandoff.linkSource`/`linkDestination` no longer call
    /// `createDwollaFundingSource` at all: the witness model links an account when Plaid
    /// returns it and the token exchange succeeds, with no funding source anywhere in the
    /// onboarding path. This DATED CORRECTION replaces the prior Task 6 version of this test
    /// (which asserted the call legitimately appeared in exactly `LinkAccountsHandoff.swift`,
    /// under the retired Dwolla design): under the witness model the offenders list must be
    /// EMPTY across all of `Tithe/Screens/` and `Tithe/Components/Redesign/`, except the one
    /// carried, disclosed exception: `SettingsView.swift`'s bank-linking section, which still
    /// calls the honest-refusal stub and is a product follow-up outside this task's scope (see
    /// the proposal doc on the lane).
    ///
    /// DATED CORRECTION (2026-09-19, `proposal/settings-relink-witness`): the carried exception
    /// is gone. `SettingsView`'s two re-link paths now run the same witness sequence the
    /// converted onboarding screen runs (`LinkAccountsHandoff.linkSource`/`linkDestination`), so
    /// the offenders list is EMPTY. The two surfaces can no longer disagree about whether the
    /// same bank account linked. The service method itself is deliberately NOT deleted in that
    /// proposal (one kind of change per proposal); it simply has no caller under either root.
    ///
    /// Dated correction (M3, 2026-09-11): the v1 sweep enumerated both `Tithe/Screens` and
    /// `Tithe/Components/Redesign`; this v2 version had narrowed to `Tithe/Screens` only. A
    /// component calling the service directly would be odd, but the old scope existed for a
    /// reason, so both roots are swept again here. A regression that reintroduces the
    /// funding-source gate anywhere under either root (onboarding included) fails this pin.
    func test_noOnboardingSurfaceCallsCreateDwollaFundingSource() throws {
        let root = try Self.repoRoot()
        var offenders: [String] = []
        for relativeDirectory in ["Tithe/Screens", "Tithe/Components/Redesign"] {
            let dirURL = root.appendingPathComponent(relativeDirectory)
            let enumerator = try XCTUnwrap(FileManager.default.enumerator(at: dirURL, includingPropertiesForKeys: nil))
            for case let fileURL as URL in enumerator where fileURL.pathExtension == "swift" {
                let code = Self.codeOnly(try String(contentsOf: fileURL, encoding: .utf8))
                if code.contains("createDwollaFundingSource") { offenders.append(fileURL.lastPathComponent) }
            }
        }
        XCTAssertEqual(offenders, [], "expected the witness model to have removed every "
                       + "createDwollaFundingSource call from Tithe/Screens/ and Tithe/Components/Redesign/, "
                       + "SettingsView.swift's two re-link paths included: \(offenders)")
    }

    // MARK: - W-2 / F2 (whole-plan review, 2026-09-19): the step says WHY a link failed
    //
    // Until this round the redesign link route swallowed every failure: the live bridge computed
    // `BankConnectionService.memberLine(...)` and only logged it (`LinkAccountsLiveBridge.swift`
    // `:88-90`), the model acted on `.linked` alone, and neither screen took an error. A member
    // whose token fetch or public-token exchange failed tapped Continue, the pill came back, and
    // nothing on the screen said anything — the exact silent-failure class the SHIPPED screen
    // fixed for itself (`Screen9B_LinkAccounts.swift:222,310,577,621`) and Settings fixed again
    // (`SettingsView.swift:908,944`). No new string: the model carries the bridge's line, which
    // is the same `CopyBank.LinkFailure` mapper output both shipped surfaces already draw.

    /// A bridge that answers a different outcome per call, and publishes its member line the way
    /// `LinkAccountsLiveBridge` does: set immediately before a `.failed` return, nil otherwise.
    private final class SequenceBridge: LinkAccountsBridge {
        private let answers: [(LinkOutcome, String?)]
        private(set) var calls = 0
        private(set) var failureLine: String?
        var isVerifyingDestination: Bool = false

        init(_ answers: [(LinkOutcome, String?)]) { self.answers = answers }

        func requestLink(purpose: LinkPurpose) async -> LinkOutcome {
            let answer = answers[min(calls, answers.count - 1)]
            calls += 1
            failureLine = answer.1
            return answer.0
        }
        func recordCommitment() async {}
    }

    private func checkingState() -> LinkFlowState {
        LinkFlowState(step: .checking, destination: .savings, sourceAccount: nil, destinationAccount: nil, isRequesting: false)
    }

    func test_aFailedSourceLinkPutsTheBridgesLineOnTheStepAndStaysOnTheStep() async {
        let recorder = Recorder()
        let bridge = SequenceBridge([(.failed, CopyBank.LinkFailure.tokenFetchSource)])
        let model = makeModel(bridge: bridge, initial: checkingState(), recorder: recorder)

        await model.linkSource()

        XCTAssertEqual(model.failureLine, CopyBank.LinkFailure.tokenFetchSource,
                       "a failed source link must say what the shipped screen says; logging it is not telling the member")
        XCTAssertEqual(model.state.step, .checking, "a failed link does not advance")
        XCTAssertFalse(model.state.isRequesting, "the pill comes back so the member can retry")
    }

    func test_aFailedDestinationLinkPutsTheBridgesLineOnTheStep() async {
        let recorder = Recorder()
        let bridge = SequenceBridge([(.failed, CopyBank.LinkFailure.tokenFetchDestination)])
        let model = makeModel(
            bridge: bridge,
            initial: LinkFlowState(step: .consent, destination: .savings, sourceAccount: fixtureAccount(),
                                   destinationAccount: nil, isRequesting: false),
            recorder: recorder)

        await model.linkDestination()

        XCTAssertEqual(model.failureLine, CopyBank.LinkFailure.tokenFetchDestination)
        XCTAssertEqual(model.state.step, .consent)
    }

    func test_aRetryClearsTheLineBeforeTheNextOutcomeLands() async {
        let recorder = Recorder()
        // Second answer is a plain Plaid cancel, which carries no line of its own: if the model
        // did not clear at the START of each attempt, the first attempt's line would survive it.
        let bridge = SequenceBridge([(.failed, CopyBank.LinkFailure.exchangeFailed), (.exited, nil)])
        let model = makeModel(bridge: bridge, initial: checkingState(), recorder: recorder)

        await model.linkSource()
        XCTAssertEqual(model.failureLine, CopyBank.LinkFailure.exchangeFailed)

        await model.linkSource()
        XCTAssertNil(model.failureLine, "the retry's own outcome is what the member reads, never the previous attempt's")
    }

    /// The bridge here answers `.exited` WITH a line sitting on it — a hostile shape the live
    /// bridge does not produce today (it clears at the start of each attempt), used deliberately
    /// so the rule is pinned on the MODEL rather than on the bridge happening to be nil. A cancel
    /// is never explained: the member closed Plaid Link on purpose, and the shipped screen's own
    /// `onExit` calls `handleExit()` and shows nothing (`Screen9B_LinkAccounts.swift:113-116`).
    ///
    /// Named mutant: widening the model's `else if case .failed` to a bare `else` puts that line
    /// on the screen after a deliberate cancel, which is the app scolding a member for a choice.
    func test_aCancelledPlaidLinkSaysNothing() async {
        let recorder = Recorder()
        let bridge = SequenceBridge([(.exited, CopyBank.LinkFailure.exchangeFailed)])
        let model = makeModel(bridge: bridge, initial: checkingState(), recorder: recorder)

        await model.linkSource()

        XCTAssertNil(model.failureLine,
                     "a member who closed Plaid Link chose to; only a .failed outcome earns a line")
        XCTAssertEqual(model.state.step, .checking)
    }

    /// The destination step's own cancel, same rule — the two intents are separate code paths.
    func test_aCancelledDestinationLinkSaysNothing() async {
        let recorder = Recorder()
        let bridge = SequenceBridge([(.exited, CopyBank.LinkFailure.tokenFetchDestination)])
        let model = makeModel(
            bridge: bridge,
            initial: LinkFlowState(step: .consent, destination: .savings, sourceAccount: fixtureAccount(),
                                   destinationAccount: nil, isRequesting: false),
            recorder: recorder)

        await model.linkDestination()

        XCTAssertNil(model.failureLine)
        XCTAssertEqual(model.state.step, .consent)
    }

    func test_aSuccessfulLinkClearsTheLineAndAdvances() async {
        let recorder = Recorder()
        let account = fixtureAccount()
        let bridge = SequenceBridge([(.failed, CopyBank.LinkFailure.exchangeFailed), (.linked(account), nil)])
        let model = makeModel(bridge: bridge, initial: checkingState(), recorder: recorder)

        await model.linkSource()
        XCTAssertEqual(model.failureLine, CopyBank.LinkFailure.exchangeFailed)

        await model.linkSource()
        XCTAssertNil(model.failureLine, "the line must not follow the member onto the step they just reached")
        XCTAssertEqual(model.state.step, .consent)
    }

    // MARK: - Wave re-review: a line never follows the member to another step
    //
    // `failureLine` was cleared at the start of every ATTEMPT, which covers a retry on the same
    // step and nothing else. `back()` changes the step with no attempt at all, so a destination
    // failure on `consent` survived a Back and was drawn on `checking` — the SOURCE step,
    // explaining something that did not happen there, in the destination's words. The same
    // staleness reappears on a Back-then-forward with no attempt in between.

    func test_aFailureOnConsentDoesNotFollowTheMemberBackToChecking() async {
        let recorder = Recorder()
        let bridge = SequenceBridge([(.failed, CopyBank.LinkFailure.tokenFetchDestination)])
        let model = makeModel(
            bridge: bridge,
            initial: LinkFlowState(step: .consent, destination: .savings, sourceAccount: fixtureAccount(),
                                   destinationAccount: nil, isRequesting: false),
            recorder: recorder)

        await model.linkDestination()
        XCTAssertEqual(model.failureLine, CopyBank.LinkFailure.tokenFetchDestination)

        model.back()

        XCTAssertEqual(model.state.step, .checking)
        XCTAssertNil(model.failureLine,
                     "the destination step's line must not be drawn on the source step: it would explain, in the destination's words, something that never happened there")
    }

    func test_aFailureOnCheckingSurvivesNeitherBackNorTheWayForwardAgain() async {
        let recorder = Recorder()
        let bridge = SequenceBridge([(.failed, CopyBank.LinkFailure.tokenFetchSource)])
        let model = makeModel(bridge: bridge, initial: checkingState(), recorder: recorder)

        await model.linkSource()
        XCTAssertEqual(model.failureLine, CopyBank.LinkFailure.tokenFetchSource)

        model.back()
        XCTAssertEqual(model.state.step, .choose)
        XCTAssertNil(model.failureLine, "a step the member stepped away from takes its line with it")

        // Forward again with NO attempt: the line must not reappear under a live pill.
        model.chooseDestination(.savings)
        XCTAssertEqual(model.state.step, .checking)
        XCTAssertNil(model.failureLine,
                     "arriving on a step afresh, having attempted nothing, must say nothing")
    }

    /// The render half. A model that sets `failureLine` and two screens that never draw it is
    /// the same silent failure with more state, so both screens are pinned to take it and pass
    /// it to their own notice caption.
    func test_bothLinkStepsDrawTheModelsFailureLine() throws {
        let flow = Self.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift"))
        XCTAssertEqual(flow.components(separatedBy: "failureLine: model.failureLine").count - 1, 2,
                       "both the checking step and the consent step must be handed the model's line")

        for screen in ["LinkCheckingScreen", "LinkConsentScreen"] {
            let code = Self.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/\(screen).swift"))
            XCTAssertTrue(code.contains("var failureLine: String? = nil"),
                          "\(screen) must take the line, defaulted to absent so every fixture capture is unchanged")
            XCTAssertTrue(code.contains("if let failureLine {"),
                          "\(screen) must draw the line only when there is one — an empty notice is a layout shift with nothing in it")
            XCTAssertTrue(code.contains("TitheAccessibility.announce(failureLine)"),
                          "\(screen) must announce the line: a caption a member cannot see is the silent failure again")
        }
    }

    /// The bridge half. The live bridge already computed the member line and threw it away; this
    /// pins that it PUBLISHES it on every failing return, and clears it when an attempt starts.
    func test_theLiveBridgePublishesTheMemberLineItUsedToOnlyLog() throws {
        let code = Self.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/LinkAccountsLiveBridge.swift"))
        XCTAssertTrue(code.contains("@Published private(set) var failureLine: String?"),
                      "the line must be published state, not a log argument")
        XCTAssertTrue(code.contains("failureLine = nil"),
                      "each attempt must start with no line, so a stale one never explains a new outcome")
        XCTAssertTrue(code.contains("failureLine = memberLine"),
                      "the token-fetch arm must keep the mapper's line rather than only logging it")
        XCTAssertTrue(code.contains("BankConnectionService.memberLine(for:"),
                      "every line on this route comes from the shipped mapper — no string is written here")
    }

    // MARK: - I1 (fix round 2): a stored Investments choice clamps to the savings-only policy

    /// Review v2 I1. On the live route, a member whose stored `destinationType` is already
    /// `.investments` (from before this ruling, or a flip and un-flip) must not reach
    /// `LinkChooseScreen` with a selection outside its own `options`: `RedesignLinkFlow
    /// .clampedInitialSelection` is the pure function behind `chooseInitialSelection` that
    /// enforces this, pinned here directly so the test does not need to host the view. Named
    /// mutant (z): remove the clamp (return `stored` unconditionally) and this test fails,
    /// since `stored` (`.investments`) is not in `options` (`[.savings]`).
    func test_clampedInitialSelectionFallsBackToTheFirstPolicyOptionWhenStoredDestinationIsExcluded() {
        XCTAssertEqual(
            RedesignLinkFlow.clampedInitialSelection(stored: .investments, options: [.savings]),
            .savings,
            "a stored Investments choice must clamp to the savings-only policy's own first option"
        )
    }

    /// The companion path: a stored selection that IS among the options passes through
    /// unchanged, so a member who legitimately picked Savings (or Investments, once the policy
    /// allows it again) is not disturbed by the clamp.
    func test_clampedInitialSelectionPassesThroughAStoredDestinationThatIsInOptions() {
        XCTAssertEqual(RedesignLinkFlow.clampedInitialSelection(stored: .savings, options: [.savings]), .savings)
        XCTAssertEqual(
            RedesignLinkFlow.clampedInitialSelection(stored: .investments, options: [.savings, .investments]),
            .investments
        )
    }

    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }

    private static func repoRoot(from filePath: String = #filePath) throws -> URL {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return directory
            }
            directory = directory.deletingLastPathComponent()
        }
        struct RootNotFound: Error {}
        throw RootNotFound()
    }
}
