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
