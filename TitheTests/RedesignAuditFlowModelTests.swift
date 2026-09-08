import XCTest
@testable import Tithe

/// Part 2 plan 1, Task 3 (fix round 1, review ruling R11). `RedesignAuditFlowModel` owns the
/// audit sub-flow's state and its single `AuditResult` save. These tests replace
/// `RedesignAuditFlowPinTests` (a source-scan pin, deleted this round) with behavioural coverage
/// that would actually catch a regression in the wiring — swapped arguments, a dropped
/// `store.save`, or a wrong step transition.
@MainActor
final class RedesignAuditFlowModelTests: XCTestCase {
    private func uniqueStore() -> AuditResultStore {
        AuditResultStore(defaults: UserDefaults(suiteName: "RedesignAuditFlowModelTests-\(UUID().uuidString)")!)
    }

    // MARK: - 1. Happy walk

    func test_happyWalkThroughFinishSavesTheExpectedResultAndLandsOnNoted() {
        let store = uniqueStore()
        let fixedDate = Date(timeIntervalSince1970: 500)
        let model = RedesignAuditFlowModel(store: store, now: { fixedDate })

        model.begin()
        model.pickPlatforms(["Instagram", "TikTok"])
        model.rate(["Instagram": .notWorthIt, "TikTok": .notSure])
        model.pickCommitments(["My mornings"])
        model.finish()

        let expected = RedesignAuditMapping.result(platforms: ["Instagram", "TikTok"],
                                                    ratings: ["Instagram": .notWorthIt, "TikTok": .notSure],
                                                    commitments: ["My mornings"], now: fixedDate)
        XCTAssertEqual(store.load(), expected)
        XCTAssertEqual(model.step, .noted)
    }

    // MARK: - 2. Nothing saved before finish()

    func test_nothingIsSavedBeforeFinishIsCalled() {
        let store = uniqueStore()
        let model = RedesignAuditFlowModel(store: store, now: { Date(timeIntervalSince1970: 0) })

        model.begin()
        model.pickPlatforms(["Instagram"])
        model.rate(["Instagram": .worthIt])
        model.pickCommitments(["My mornings"])
        // Reached .noted, but finish() has not been called yet.
        XCTAssertEqual(model.step, .noted)
        XCTAssertNil(store.load(), "the store must stay empty until finish() actually runs")
    }

    // MARK: - 3. finish() called once saves once

    /// A `UserDefaults` subclass that counts every `set(_:forKey:)` call, so "finish() called
    /// once saves once" is proven by an exact call count, not just by the loaded value looking
    /// right. A second `finish()` call (unchanged state) is expected to write again — the model
    /// makes no single-shot promise across repeated calls — but the written record must stay
    /// byte-identical, proving `finish()` is a deterministic pure write of current state, not an
    /// accumulation.
    private final class CountingDefaults: UserDefaults {
        private(set) var setCallCount = 0
        override func set(_ value: Any?, forKey defaultName: String) {
            setCallCount += 1
            super.set(value, forKey: defaultName)
        }
    }

    func test_finishCalledOnceSavesExactlyOnceAndRepeatCallsStayIdentical() {
        let counting = CountingDefaults(suiteName: "RedesignAuditFlowModelTests-\(UUID().uuidString)")!
        let store = AuditResultStore(defaults: counting)
        let fixedDate = Date(timeIntervalSince1970: 42)
        let model = RedesignAuditFlowModel(store: store, now: { fixedDate })

        model.begin()
        model.pickPlatforms(["X"])
        model.rate(["X": .worthIt])
        model.pickCommitments([])

        model.finish()
        XCTAssertEqual(counting.setCallCount, 1, "finish() must write to the store exactly once")
        let firstLoad = store.load()
        XCTAssertNotNil(firstLoad)

        model.finish()
        XCTAssertEqual(counting.setCallCount, 2, "a second finish() call writes again (no dedup), not zero and not more than once per call")
        XCTAssertEqual(store.load(), firstLoad, "the record is deterministic — unchanged state produces a byte-identical write")
    }

    // MARK: - 4. back() transitions

    func test_backTransitionsThroughTheFourInFlowSteps() {
        XCTAssertEqual(step(after: .platforms, back: true), .intro)
        XCTAssertEqual(step(after: .ratings, back: true), .platforms)
        XCTAssertEqual(step(after: .commitments, back: true), .ratings)
        XCTAssertEqual(step(after: .noted, back: true), .commitments)
    }

    private func step(after initial: RedesignAuditFlowModel.Step, back: Bool) -> RedesignAuditFlowModel.Step {
        let model = RedesignAuditFlowModel(initialStep: initial)
        if back { model.back() }
        return model.step
    }

    // MARK: - 5. orderedPlatforms
    //
    // Both tests below default `initialStep` to `.intro` (the model's own default). Since Ruling
    // R24 (F7) added hydration-from-store at `.intro`, these now inject an isolated,
    // guaranteed-empty store rather than the real `AuditResultStore()` default — otherwise a
    // record left in the real App Group suite by an unrelated test or a live device walk would
    // hydrate `platforms` here and make these flaky against real device/simulator state.

    func test_orderedPlatformsIsEmptyWhenNothingPicked() {
        let model = RedesignAuditFlowModel(store: uniqueStore())
        XCTAssertEqual(model.orderedPlatforms, [])
    }

    func test_orderedPlatformsIsCanonicallyOrderedWhenPlatformsArePicked() {
        let model = RedesignAuditFlowModel(store: uniqueStore(), initialPlatforms: ["Reddit", "Instagram", "YouTube"])
        XCTAssertEqual(model.orderedPlatforms, ["Instagram", "YouTube", "Reddit"])
    }

    // MARK: - 6. Seeding

    func test_seedingSetsInitialStepAndCanonicallyOrdersInitialPlatforms() {
        let model = RedesignAuditFlowModel(store: uniqueStore(), initialStep: .ratings, initialPlatforms: ["X", "Instagram"])
        XCTAssertEqual(model.step, .ratings)
        XCTAssertEqual(model.orderedPlatforms, ["Instagram", "X"])
    }

    // MARK: - 7. F3 / Ruling R20 — empty platform pick at finish()

    func test_finishWithEmptyPickAdoptsTheRatedPlatformsAndKeepsTheirVerdicts() {
        let store = uniqueStore()
        let fixedDate = Date(timeIntervalSince1970: 7)
        let model = RedesignAuditFlowModel(store: store, now: { fixedDate })

        model.begin()
        model.pickPlatforms([])   // empty pick — AuditRatingsScreen falls back to its own three
        model.rate(["Instagram": .worthIt, "TikTok": .notSure, "X": .notWorthIt])
        model.pickCommitments([])
        model.finish()

        let loaded = store.load()
        XCTAssertEqual(loaded?.selectedPlatforms, ["Instagram", "TikTok", "X"], "the rated platforms become the selection")
        XCTAssertEqual(loaded?.platformVerdicts, ["Instagram": "worthIt", "TikTok": "notSure", "X": "notWorthIt"], "all three verdicts are kept — every rated platform is in the final selection")
    }

    func test_finishDropsAStrayVerdictForAPlatformNotInTheFinalSelection() {
        let store = uniqueStore()
        let fixedDate = Date(timeIntervalSince1970: 8)
        let model = RedesignAuditFlowModel(store: store, now: { fixedDate })

        model.begin()
        model.pickPlatforms(["Instagram"])
        model.rate(["Instagram": .worthIt, "TikTok": .notSure])   // TikTok rated but never picked
        model.pickCommitments([])
        model.finish()

        let loaded = store.load()
        XCTAssertEqual(loaded?.selectedPlatforms, ["Instagram"])
        XCTAssertEqual(loaded?.platformVerdicts, ["Instagram": "worthIt"], "TikTok's verdict is dropped — its key is not in the final selection")
    }

    // MARK: - 8. F7 / Ruling R24 — hydration from a previously saved record

    func test_initHydratesPlatformsRatingsAndCommitmentsFromARestorableRecord() {
        let store = uniqueStore()
        let saved = AuditResult(selectedPlatforms: ["Instagram", "TikTok"],
                                ratings: [:],
                                commitments: ["My mornings"],
                                wants: ["My mornings"],
                                platformVerdicts: ["Instagram": "notWorthIt", "TikTok": "notSure", "X": "not-a-real-value"],
                                completedAt: Date(timeIntervalSince1970: 10))
        store.save(saved)

        let model = RedesignAuditFlowModel(store: store)

        XCTAssertEqual(model.step, .intro, "hydration does not change the starting step")
        XCTAssertEqual(model.platforms, ["Instagram", "TikTok"])
        XCTAssertEqual(model.ratings, ["Instagram": .notWorthIt, "TikTok": .notSure], "an unrecognized rawValue (\"X\": \"not-a-real-value\") is dropped, not decoded as nil/garbage")
        XCTAssertEqual(model.commitments, ["My mornings"])
    }

    func test_initDoesNotHydrateFromANonRestorableRecord() {
        let store = uniqueStore()
        // isRestorable requires non-empty selectedPlatforms (AuditResult.swift:86); an
        // empty-platforms record is not restorable, mirroring AuditFlowView.shouldRestore.
        let notRestorable = AuditResult(selectedPlatforms: [], ratings: [:], commitments: ["stale"],
                                        wants: [], platformVerdicts: [:], completedAt: Date(timeIntervalSince1970: 0))
        store.save(notRestorable)

        let model = RedesignAuditFlowModel(store: store)

        XCTAssertEqual(model.platforms, [])
        XCTAssertEqual(model.ratings, [:])
        XCTAssertEqual(model.commitments, [], "a non-restorable record must not hydrate any field, including commitments")
    }

    func test_initDoesNotHydrateWhenStartingStepIsNotIntro() {
        let store = uniqueStore()
        let saved = AuditResult(selectedPlatforms: ["Instagram"], ratings: [:], commitments: [],
                                wants: [], platformVerdicts: ["Instagram": "worthIt"], completedAt: Date(timeIntervalSince1970: 1))
        store.save(saved)

        // A DEBUG seed landing on a later step must stay exactly what it seeded, never silently
        // overwritten by a stale saved record.
        let model = RedesignAuditFlowModel(store: store, initialStep: .ratings, initialPlatforms: ["TikTok"])

        XCTAssertEqual(model.step, .ratings)
        XCTAssertEqual(model.platforms, ["TikTok"], "initialPlatforms wins when initialStep is not .intro")
    }
}
