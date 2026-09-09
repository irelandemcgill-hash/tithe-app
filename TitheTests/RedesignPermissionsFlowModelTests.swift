import XCTest
@testable import Tithe

/// Plan 1b, Task 3. `RedesignPermissionsFlowModel` drives `PermissionsScreen` from real
/// permission outcomes: a grant advances, a denial stays on the step and shows its line, Health
/// is skipped off the Fitness path, Done's checklist is derived from the services' own facts at
/// the moment the flow ARRIVES at Done (never from the request's return value), and a second
/// tap while a request is in flight is ignored.
///
/// Ruling Q3: the recorder is a small reference type (`Calls`) captured by the bridge's
/// closures, not `withUnsafeMutablePointer` — the pointer would dangle across the `await`
/// suspension points these closures cross.
@MainActor
final class RedesignPermissionsFlowModelTests: XCTestCase {
    private final class Calls {
        var list: [String] = []
    }

    private func model(st: PermissionOutcome = .granted, no: PermissionOutcome = .granted, he: PermissionOutcome = .granted,
                       includesHealth: Bool = true, facts: (Bool, Bool, Bool) = (true, true, true), calls: Calls? = nil) -> RedesignPermissionsFlowModel {
        let bridge = RedesignPermissionsBridge(requestScreenTime: { calls?.list.append("st"); return st },
                                               requestNotifications: { calls?.list.append("no"); return no },
                                               requestHealth: { calls?.list.append("he"); return he })
        return RedesignPermissionsFlowModel(bridge: bridge, includesHealth: includesHealth, facts: { facts })
    }

    func test_grantedWalksScreenTimeNotificationsHealthDone() async {
        let m = model()
        XCTAssertEqual(m.screen.step, .screenTime)
        _ = await m.tapPrimary(); XCTAssertEqual(m.screen.step, .notifications)
        _ = await m.tapPrimary(); XCTAssertEqual(m.screen.step, .health)
        _ = await m.tapPrimary(); XCTAssertEqual(m.screen.step, .done)
        XCTAssertEqual(m.screen.checklist.map(\.state), ["On", "Shield only", "On"])
        let completed = await m.tapPrimary(); XCTAssertTrue(completed)
    }

    func test_offTheFitnessPathHealthIsNeverAskedAndHasNoRow() async {
        let calls = Calls()
        let m = model(includesHealth: false, facts: (true, true, false), calls: calls)
        _ = await m.tapPrimary(); _ = await m.tapPrimary()
        XCTAssertEqual(m.screen.step, .done)
        XCTAssertEqual(calls.list, ["st", "no"])
        XCTAssertEqual(m.screen.checklist.map(\.name), ["Screen Time", "Notifications"])
    }

    func test_screenTimeDenialStaysOnTheStepWithTheLineThenRetries() async {
        var st: PermissionOutcome = .denied(line: "denied line")
        let bridge = RedesignPermissionsBridge(requestScreenTime: { st }, requestNotifications: { .granted }, requestHealth: { .granted })
        let m = RedesignPermissionsFlowModel(bridge: bridge, includesHealth: true, facts: { (false, false, false) })
        _ = await m.tapPrimary()
        XCTAssertEqual(m.screen.step, .screenTime)
        XCTAssertEqual(m.screen.deniedLine, "denied line")
        XCTAssertFalse(m.screen.isRequesting)
        st = .granted
        _ = await m.tapPrimary()
        XCTAssertEqual(m.screen.step, .notifications)
        XCTAssertNil(m.screen.deniedLine, "a grant clears the line")
    }

    func test_notNowSkipsADeniedStepAndDoneRowReadsOff() async {
        let m = model(no: .denied(line: "no line"), includesHealth: false, facts: (true, false, false))
        _ = await m.tapPrimary()               // screen time granted
        _ = await m.tapPrimary()               // notifications denied
        XCTAssertEqual(m.screen.deniedLine, "no line")
        m.skip()
        XCTAssertEqual(m.screen.step, .done)
        XCTAssertEqual(m.screen.checklist.map(\.state), ["On", "Off"])
        XCTAssertEqual(m.screen.checklist.map(\.granted), [true, false])
    }

    /// Mutant (d): `skip()` allowed on `.screenTime` (or on `.done`) would advance a step that
    /// has nothing to skip past. Screen Time is the one requirement (no skip exists on it,
    /// comp + B10, `PermissionsSequenceView.swift`'s own C1 note); Done has no next step.
    func test_skipIsANoOpOnScreenTimeAndOnDone() async {
        let m = model()
        m.skip()
        XCTAssertEqual(m.screen.step, .screenTime, "skip() must not move off step 1")

        _ = await m.tapPrimary(); _ = await m.tapPrimary(); _ = await m.tapPrimary()
        XCTAssertEqual(m.screen.step, .done)
        m.skip()
        XCTAssertEqual(m.screen.step, .done, "skip() must not move past Done")
    }

    /// Review round 1, Important 1. The original body's only defense against a regressed
    /// `isRequesting` guard was an indefinite hang: with the guard gone, a second tap re-enters
    /// the gated `requestScreenTime` closure and deadlocks on the single-consumer `AsyncStream`
    /// gate, so the whole test run would sit rather than fail. Controller ruling Q9: run the
    /// race (first tap starts, `isRequesting` observed true, second tap fired and must return
    /// promptly, gate released, first tap completes) inside an unstructured `Task`, fulfill an
    /// `XCTestExpectation` only once that whole sequence finishes, and await it with a 2-second
    /// deadline. A regressed guard never reaches the fulfill, so `fulfillment(of:timeout:)`
    /// times out in 2 seconds with the expectation's own name in the failure message, instead of
    /// hanging the run.
    func test_secondTapWhileRequestingIsIgnored() async {
        let calls = Calls()
        let gate = AsyncStream<Void>.makeStream()
        let bridge = RedesignPermissionsBridge(requestScreenTime: { calls.list.append("st"); for await _ in gate.stream { break }; return .granted },
                                               requestNotifications: { .granted }, requestHealth: { .granted })
        let m = RedesignPermissionsFlowModel(bridge: bridge, includesHealth: true, facts: { (true, true, true) })

        let raceResolved = expectation(description: "double-tap race resolves before the deadline")
        Task {
            let first = Task { await m.tapPrimary() }
            try? await Task.sleep(nanoseconds: 20_000_000)
            XCTAssertTrue(m.screen.isRequesting)
            let secondCompleted = await m.tapPrimary()     // must return false promptly, not block
            XCTAssertFalse(secondCompleted, "a second tap while requesting must be ignored, not queued")
            gate.continuation.yield(()); gate.continuation.finish()
            _ = await first.value
            raceResolved.fulfill()
        }
        await fulfillment(of: [raceResolved], timeout: 2.0)

        XCTAssertEqual(calls.list, ["st"])
        XCTAssertEqual(m.screen.step, .notifications)
    }

    func test_backFollowsTheSequence() async {
        let m = model(includesHealth: false)
        _ = await m.tapPrimary(); _ = await m.tapPrimary()   // done
        m.back(); XCTAssertEqual(m.screen.step, .notifications)
        m.back(); XCTAssertEqual(m.screen.step, .screenTime)
        m.back(); XCTAssertEqual(m.screen.step, .screenTime, "no back from step 1")
    }

    func test_seededInitialStateRendersWithoutRequesting() {
        let m = RedesignPermissionsFlowModel(bridge: .init(requestScreenTime: { .granted }, requestNotifications: { .granted }, requestHealth: { .granted }),
                                             includesHealth: true, facts: { (true, true, true) }, initialStep: .health, initialDeniedLine: "seeded")
        XCTAssertEqual(m.screen.step, .health); XCTAssertEqual(m.screen.deniedLine, "seeded")
    }

    /// Final review I-2. A grant that resolves after the member already tapped Later must not
    /// move the sequence a second time. Mutant (f): deleting the `next.step == step` guard in
    /// `tapPrimary()` applies the stale outcome regardless of what `skip()`/`back()` did meanwhile.
    func test_staleOutcomeAfterSkipDoesNotMoveTheSequence() async {
        let gate = AsyncStream<Void>.makeStream()
        let bridge = RedesignPermissionsBridge(requestScreenTime: { .granted },
                                               requestNotifications: { for await _ in gate.stream { break }; return .granted },
                                               requestHealth: { .granted })
        let m = RedesignPermissionsFlowModel(bridge: bridge, includesHealth: true, facts: { (true, true, true) }, initialStep: .notifications)

        let resolved = expectation(description: "stale grant after skip is discarded")
        Task {
            let tap = Task { await m.tapPrimary() }
            try? await Task.sleep(nanoseconds: 20_000_000)
            XCTAssertTrue(m.screen.isRequesting)
            m.skip()
            gate.continuation.yield(()); gate.continuation.finish()
            let completed = await tap.value
            XCTAssertFalse(completed)
            resolved.fulfill()
        }
        await fulfillment(of: [resolved], timeout: 2.0)

        XCTAssertEqual(m.screen.step, .health, "skip() put the flow on Health; the late grant must not move it again")
        XCTAssertFalse(m.screen.isRequesting)
        XCTAssertNil(m.screen.deniedLine)
    }

    /// Final review I-2. A denial that resolves after the member already tapped Back must not
    /// pin its line onto the earlier step. Same mutant (f) as above.
    func test_staleDenialAfterBackDoesNotPinTheLineOnTheEarlierStep() async {
        let gate = AsyncStream<Void>.makeStream()
        let bridge = RedesignPermissionsBridge(requestScreenTime: { .granted },
                                               requestNotifications: { for await _ in gate.stream { break }; return .denied(line: "x") },
                                               requestHealth: { .granted })
        let m = RedesignPermissionsFlowModel(bridge: bridge, includesHealth: true, facts: { (true, true, true) }, initialStep: .notifications)

        let resolved = expectation(description: "stale denial after back is discarded")
        Task {
            let tap = Task { await m.tapPrimary() }
            try? await Task.sleep(nanoseconds: 20_000_000)
            XCTAssertTrue(m.screen.isRequesting)
            m.back()
            gate.continuation.yield(()); gate.continuation.finish()
            let completed = await tap.value
            XCTAssertFalse(completed)
            resolved.fulfill()
        }
        await fulfillment(of: [resolved], timeout: 2.0)

        XCTAssertEqual(m.screen.step, .screenTime, "back() put the flow on Screen Time; the late denial must not pin its line there")
        XCTAssertNil(m.screen.deniedLine)
    }

    /// M-6. Two Done taps that both fire before the container advances must complete the flow
    /// exactly once. Mutant (g): deleting the `hasCompleted` guard makes the second tap return
    /// true as well.
    func test_doneCompletesExactlyOnce() async {
        let m = RedesignPermissionsFlowModel(bridge: .init(requestScreenTime: { .granted }, requestNotifications: { .granted }, requestHealth: { .granted }),
                                             includesHealth: true, facts: { (true, true, true) }, initialStep: .done)
        let first = await m.tapPrimary()
        let second = await m.tapPrimary()
        XCTAssertTrue(first)
        XCTAssertFalse(second, "a second Done tap must not complete the flow again")
    }
}
