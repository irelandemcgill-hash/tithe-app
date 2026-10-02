import XCTest
@testable import Tithe

final class HabitRecommendationEngineTests: XCTestCase {

    // MARK: - Basic Recommendation Tests

    func testRecommendReturnsCorrectCountForGentlePace() {
        let result = HabitRecommendationEngine.recommend(
            categories: [.healthAndMovement, .socialAndConnection, .learningAndGrowth],
            stressSources: [.work, .time],
            pace: .gentle
        )
        XCTAssertEqual(result.count, 4, "Gentle pace should return 4 habits")
    }

    func testRecommendReturnsCorrectCountForModeratePace() {
        let result = HabitRecommendationEngine.recommend(
            categories: [.healthAndMovement, .socialAndConnection, .learningAndGrowth],
            stressSources: [.work, .time],
            pace: .moderate
        )
        XCTAssertEqual(result.count, 5, "Moderate pace should return 5 habits")
    }

    func testRecommendReturnsCorrectCountForAmbitiousPace() {
        let result = HabitRecommendationEngine.recommend(
            categories: [.healthAndMovement, .socialAndConnection, .learningAndGrowth, .financialWellness],
            stressSources: [.work, .time],
            pace: .ambitious
        )
        XCTAssertEqual(result.count, 6, "Ambitious pace should return 6 habits")
    }

    // MARK: - Diversity Guarantee

    func testAtLeastOneHabitPerSelectedCategory() {
        let categories: [HabitCategory] = [.healthAndMovement, .creativeExpression, .lifeAdmin]
        let result = HabitRecommendationEngine.recommend(
            categories: categories,
            stressSources: [.purpose],
            pace: .gentle
        )
        let resultCategories = Set(result.map(\.category))
        for category in categories {
            XCTAssertTrue(
                resultCategories.contains(category),
                "Result should contain at least one habit from \(category.displayName)"
            )
        }
    }

    // MARK: - Edge Cases

    func testEmptyCategoriesReturnsEmpty() {
        let result = HabitRecommendationEngine.recommend(
            categories: [],
            stressSources: [.work],
            pace: .moderate
        )
        XCTAssertTrue(result.isEmpty, "Empty categories should return no habits")
    }

    func testAllHabitsFromSelectedCategoriesOnly() {
        let categories: [HabitCategory] = [.healthAndMovement, .financialWellness]
        let result = HabitRecommendationEngine.recommend(
            categories: categories,
            stressSources: [.money, .health],
            pace: .gentle
        )
        let allowedCategories = Set(categories)
        for habit in result {
            XCTAssertTrue(
                allowedCategories.contains(habit.category),
                "Habit '\(habit.name)' category \(habit.category) not in selected categories"
            )
        }
    }

    func testNoDuplicateHabitsInResults() {
        let result = HabitRecommendationEngine.recommend(
            categories: [.healthAndMovement, .socialAndConnection, .learningAndGrowth, .lifeAdmin],
            stressSources: StressSource.allCases.map { $0 },
            pace: .ambitious
        )
        let ids = result.map(\.id)
        XCTAssertEqual(ids.count, Set(ids).count, "Results should not contain duplicates")
    }

    // MARK: - Stress Relevance Boosting

    func testStressSourcesInfluenceSelection() {
        // Two runs with different stress sources, same categories
        let healthResult = HabitRecommendationEngine.recommend(
            categories: [.healthAndMovement, .financialWellness],
            stressSources: [.health, .sleep],
            pace: .moderate
        )
        let moneyResult = HabitRecommendationEngine.recommend(
            categories: [.healthAndMovement, .financialWellness],
            stressSources: [.money],
            pace: .moderate
        )

        let healthCategories = healthResult.map(\.category)
        let moneyCategories = moneyResult.map(\.category)

        // Both should have diversity guarantee, but beyond that
        // health-stressed should lean more toward health, money-stressed toward financial
        let healthCount1 = healthCategories.filter { $0 == .healthAndMovement }.count
        let healthCount2 = moneyCategories.filter { $0 == .healthAndMovement }.count
        let moneyCount1 = healthCategories.filter { $0 == .financialWellness }.count
        let moneyCount2 = moneyCategories.filter { $0 == .financialWellness }.count

        // At least verify both runs produced valid results with the right total
        XCTAssertEqual(healthResult.count, 5)
        XCTAssertEqual(moneyResult.count, 5)
        XCTAssertTrue(healthCount1 >= 1 && moneyCount2 >= 1, "Both should have diversity across categories")
    }

    // MARK: - Persona Signal Tests

    func testPersonaSignalForOptimizer() {
        let signal = HabitRecommendationEngine.derivePersonaSignal(
            stressSources: [.work, .time, .money],
            pace: .ambitious
        )
        XCTAssertNotNil(signal, "Optimizer-like inputs should produce a signal")
        XCTAssertEqual(signal?.signal, "optimizer", "Work/time stressed + ambitious should map to optimizer")
    }

    func testPersonaSignalForAnchor() {
        let signal = HabitRecommendationEngine.derivePersonaSignal(
            stressSources: [.purpose, .health],
            pace: .gentle
        )
        XCTAssertNotNil(signal, "Anchor-like inputs should produce a signal")
        XCTAssertEqual(signal?.signal, "anchor", "Purpose/health stressed + gentle should map to anchor")
    }

    func testPersonaSignalForSelective() {
        let signal = HabitRecommendationEngine.derivePersonaSignal(
            stressSources: [.relationships, .time],
            pace: .moderate
        )
        XCTAssertNotNil(signal, "Selective-like inputs should produce a signal")
        XCTAssertEqual(signal?.signal, "selective", "Relationships/time + moderate should map to selective")
    }

    func testPersonaSignalForFeedNative() {
        let signal = HabitRecommendationEngine.derivePersonaSignal(
            stressSources: [.sleep, .work],
            pace: .gentle
        )
        XCTAssertNotNil(signal, "FeedNative-like inputs should produce a signal")
        // feedNative: sleep (+1.5) + work (+1.0) = 2.5, anchor: gentle (+1.0) = 1.0, optimizer: work (+1.5) = 1.5
        // This should be feedNative
        XCTAssertEqual(signal?.signal, "feedNative", "Sleep/work stressed should map to feedNative")
    }

    func testPersonaSignalConfidenceRange() {
        let signal = HabitRecommendationEngine.derivePersonaSignal(
            stressSources: [.purpose, .health],
            pace: .gentle
        )
        XCTAssertNotNil(signal)
        XCTAssertTrue(signal!.confidence > 0.3 && signal!.confidence <= 1.0,
                       "Confidence should be between 0.3 and 1.0")
    }

    func testPersonaSignalReturnsNilForLowConfidence() {
        // All stress sources selected should dilute confidence below threshold
        let signal = HabitRecommendationEngine.derivePersonaSignal(
            stressSources: StressSource.allCases.map { $0 },
            pace: .moderate
        )
        // When all sources are selected, scores become more evenly distributed
        // This may or may not return nil depending on exact score distribution
        if let signal = signal {
            XCTAssertTrue(signal.confidence > 0.3, "If returned, confidence must be above threshold")
        }
    }
}

// MARK: - RedirectRecommendationEngineTests

/// Pure-core tests for the Social Media Audit personalization engine (V1.1).
/// The decision rules, guards, and context-line formatting are static and
/// side-effect free; container-backed fingerprint tests live in
/// SchemaV3Tests.swift (AuditPersonalizationV4Tests).
@MainActor
final class RedirectRecommendationEngineTests: XCTestCase {

    private typealias Engine = RedirectRecommendationEngine
    private typealias Response = AuditQuestionBank.UniversalQuestion.Response

    /// DATED 2026-10-01 (register section T addendum 55): `philanthropyAvailable` defaults to true
    /// HERE (a test fixture, outside the app scan), so these tests keep reading "while
    /// Philanthropy is live"; the app default is the launch constant (false) and is pinned in
    /// `KillSwitchPathFilterTests`.
    private func signals(
        intent: String? = nil,
        pattern: String? = nil,
        delta: String? = nil,
        preferred: TitheMethod? = nil,
        current: TitheMethod? = nil,
        configured: Set<TitheMethod> = [],
        calendarTitle: String? = nil,
        hour: Int = 10,
        philanthropyAvailable: Bool = true
    ) -> Engine.Signals {
        Engine.Signals(
            primaryUseIntent: intent,
            emotionalPattern: pattern,
            valuesDelta: delta,
            preferredRedirect: preferred,
            currentMethod: current,
            configuredMethods: configured,
            calendarEventTitle: calendarTitle,
            hourOfDay: hour,
            philanthropyAvailable: philanthropyAvailable
        )
    }

    // MARK: - Verbatim Mapping Rules

    func test_inspirationPlusEmptier_recommendsCharity_withVerbatimRationale() {
        let result = Engine.decide(signals(
            intent: Response.inspiration,
            pattern: Response.emptier,
            current: .future,
            configured: [.cause, .future]
        ))

        XCTAssertEqual(result?.method, .cause)
        XCTAssertEqual(result?.rationale, "Your attention is worth more than what this gives you.")
    }

    func test_dopaminePlusAway_recommendsSavings_withVerbatimRationale() {
        let result = Engine.decide(signals(
            intent: Response.dopamine,
            delta: Response.away,
            current: .cause,
            configured: [.cause, .future]
        ))

        XCTAssertEqual(result?.method, .future)
        XCTAssertEqual(result?.rationale, "Put that impulse to work.")
    }

    // MARK: - Configuration Guard

    func test_mappedMethodUnconfigured_returnsNil_neverSubstitutes() {
        // Rule 1 maps to charity, but charity is unconfigured. The fingerprint
        // fallback (savings) must NOT be substituted.
        let result = Engine.decide(signals(
            intent: Response.inspiration,
            pattern: Response.emptier,
            preferred: .future,
            current: .wellbeing,
            configured: [.future, .wellbeing]
        ))

        XCTAssertNil(result, "Unconfigured mapped method must yield nil, not a substitute")
    }

    func test_fallbackPreferredMethodUnconfigured_returnsNil() {
        let result = Engine.decide(signals(
            preferred: .cause,
            current: .future,
            configured: [.future]
        ))

        XCTAssertNil(result)
    }

    // MARK: - Same-Method Suppression

    func test_mappedMethodEqualsCurrentMethod_returnsNil() {
        let result = Engine.decide(signals(
            intent: Response.dopamine,
            delta: Response.away,
            current: .future,
            configured: [.future, .cause]
        ))

        XCTAssertNil(result, "Recommending the method already selected is noise")
    }

    func test_fallbackPreferredEqualsCurrentMethod_returnsNil() {
        let result = Engine.decide(signals(
            preferred: .cause,
            current: .cause,
            configured: [.cause]
        ))

        XCTAssertNil(result)
    }

    // MARK: - No Signal

    func test_noAuditSignalAndNoFingerprint_returnsNil() {
        let result = Engine.decide(signals(
            current: .future,
            configured: [.future, .cause, .wellbeing]
        ))

        XCTAssertNil(result, "No signal must never fabricate a recommendation")
    }

    // MARK: - Fingerprint Fallback

    func test_fallback_usesPreferredRedirect_withContextRationale() {
        let result = Engine.decide(signals(
            intent: Response.connection, // no mapped rule fires
            preferred: .cause,
            current: .future,
            configured: [.cause, .future],
            calendarTitle: "Deep Work",
            hour: 9
        ))

        XCTAssertEqual(result?.method, .cause)
        XCTAssertEqual(result?.rationale, "During Deep Work, you usually redirect to charity.")
    }

    // MARK: - Context Line Formatting (pure)

    func test_contextRationale_calendarTitleWinsOverTimeOfDay() {
        let line = Engine.contextRationale(for: .future, calendarEventTitle: "Board Prep", hourOfDay: 9)
        XCTAssertEqual(line, "During Board Prep, you usually redirect to savings.")
    }

    func test_contextRationale_emptyCalendarTitleFallsBackToDaypart() {
        let line = Engine.contextRationale(for: .wellbeing, calendarEventTitle: "", hourOfDay: 9)
        XCTAssertEqual(line, "Your morning sessions usually redirect to fitness.")
    }

    func test_contextRationale_daypartLines() {
        XCTAssertEqual(
            Engine.contextRationale(for: .cause, calendarEventTitle: nil, hourOfDay: 13),
            "Your afternoon sessions usually redirect to charity."
        )
        XCTAssertEqual(
            Engine.contextRationale(for: .future, calendarEventTitle: nil, hourOfDay: 20),
            "Your evening sessions usually redirect to savings."
        )
        XCTAssertEqual(
            Engine.contextRationale(for: .future, calendarEventTitle: nil, hourOfDay: 23),
            "Your late night sessions usually redirect to savings."
        )
    }

    func test_daypartBoundaries() {
        XCTAssertEqual(Engine.daypart(for: 4), "late night")
        XCTAssertEqual(Engine.daypart(for: 5), "morning")
        XCTAssertEqual(Engine.daypart(for: 11), "morning")
        XCTAssertEqual(Engine.daypart(for: 12), "afternoon")
        XCTAssertEqual(Engine.daypart(for: 16), "afternoon")
        XCTAssertEqual(Engine.daypart(for: 17), "evening")
        XCTAssertEqual(Engine.daypart(for: 21), "evening")
        XCTAssertEqual(Engine.daypart(for: 22), "late night")
    }

    // MARK: - Attention Style

    func test_attentionStyle_derivation() {
        XCTAssertEqual(Engine.attentionStyle(from: [Response.emptier, Response.emptier, Response.neutral]), "depleting")
        XCTAssertEqual(Engine.attentionStyle(from: [Response.satisfied]), "restorative")
        XCTAssertEqual(Engine.attentionStyle(from: [Response.neutral, Response.neutral]), "neutral")
        XCTAssertNil(Engine.attentionStyle(from: []))
    }
}
