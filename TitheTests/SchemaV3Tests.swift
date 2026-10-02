import XCTest
import SwiftData
@testable import Tithe

final class SchemaV3Tests: XCTestCase {

    private var container: ModelContainer!
    private var context: ModelContext!

    override func setUpWithError() throws {
        let schema = Schema(versionedSchema: SchemaV3.self)
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(for: schema, configurations: [config])
        context = ModelContext(container)
    }

    override func tearDown() {
        context = nil
        container = nil
    }

    // MARK: - HABIT-02: Model Insert & Fetch

    func test_canInsertAndFetchWorthyHabit() throws {
        let habit = SchemaV3.WorthyHabit(
            name: "Take a walk",
            categoryRawValue: "health_movement"
        )
        context.insert(habit)
        try context.save()

        let descriptor = FetchDescriptor<SchemaV3.WorthyHabit>()
        let fetched = try context.fetch(descriptor)

        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.name, "Take a walk")
        XCTAssertEqual(fetched.first?.categoryRawValue, "health_movement")
        XCTAssertEqual(fetched.first?.isActive, true)
        XCTAssertEqual(fetched.first?.isCustom, false)
    }

    func test_canInsertAndFetchHabitQuizResponse() throws {
        let response = SchemaV3.HabitQuizResponse(
            whatMattersValues: ["health_movement", "learning_growth"],
            stressSources: ["work", "sleep"],
            pacePreference: "gentle"
        )
        context.insert(response)
        try context.save()

        let descriptor = FetchDescriptor<SchemaV3.HabitQuizResponse>()
        let fetched = try context.fetch(descriptor)

        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.whatMattersValues, ["health_movement", "learning_growth"])
        XCTAssertEqual(fetched.first?.pacePreference, "gentle")
        XCTAssertNil(fetched.first?.personaSignal)
    }

    // MARK: - HABIT-06: Progress Tracking (No Streaks)

    func test_daysActiveComputation() throws {
        let habit = SchemaV3.WorthyHabit(name: "Read", categoryRawValue: "learning_growth")
        context.insert(habit)

        // Add completions across 3 different days
        let calendar = Calendar.current
        let today = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let twoDaysAgo = calendar.date(byAdding: .day, value: -2, to: today)!

        let c1 = SchemaV3.HabitCompletion(completedAt: today)
        let c2 = SchemaV3.HabitCompletion(completedAt: today) // same day — should not double-count
        let c3 = SchemaV3.HabitCompletion(completedAt: yesterday)
        let c4 = SchemaV3.HabitCompletion(completedAt: twoDaysAgo)

        c1.habit = habit
        c2.habit = habit
        c3.habit = habit
        c4.habit = habit

        context.insert(c1)
        context.insert(c2)
        context.insert(c3)
        context.insert(c4)
        try context.save()

        XCTAssertEqual(habit.daysActive, 3, "Should count 3 distinct days despite 4 completions")
        XCTAssertEqual(habit.totalCompletions, 4, "Should count all 4 completions")
    }

    func test_isCompletedToday() throws {
        let habit = SchemaV3.WorthyHabit(name: "Meditate", categoryRawValue: "spiritual_reflective")
        context.insert(habit)

        XCTAssertFalse(habit.isCompletedToday, "No completions yet")

        let completion = SchemaV3.HabitCompletion(completedAt: Date())
        completion.habit = habit
        context.insert(completion)
        try context.save()

        XCTAssertTrue(habit.isCompletedToday, "Should be true after today's completion")
    }

    func test_isCompletedToday_yesterdayDoesNotCount() throws {
        let habit = SchemaV3.WorthyHabit(name: "Journal", categoryRawValue: "learning_growth")
        context.insert(habit)

        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        let completion = SchemaV3.HabitCompletion(completedAt: yesterday)
        completion.habit = habit
        context.insert(completion)
        try context.save()

        XCTAssertFalse(habit.isCompletedToday, "Yesterday's completion should not count as today")
    }

    // MARK: - HABIT-07: Curated Library

    func test_curatedLibraryCoversAllCategories() {
        let categoriesInLibrary = Set(CuratedHabit.library.map(\.category))
        let allCategories = Set(HabitCategory.allCases)

        XCTAssertEqual(categoriesInLibrary, allCategories, "Library should have at least one habit per category")
    }

    func test_curatedLibraryHasUniqueIDs() {
        let ids = CuratedHabit.library.map(\.id)
        let uniqueIDs = Set(ids)
        XCTAssertEqual(ids.count, uniqueIDs.count, "All curated habit IDs should be unique")
    }

    func test_curatedLibraryGroupedByCategory() {
        let grouped = CuratedHabit.libraryByCategory
        XCTAssertEqual(grouped.count, HabitCategory.allCases.count)

        for category in HabitCategory.allCases {
            XCTAssertNotNil(grouped[category], "\(category.displayName) should have habits")
            XCTAssertGreaterThan(grouped[category]?.count ?? 0, 0)
        }
    }

    func test_worthyHabitFromCurated() throws {
        let curated = CuratedHabit.library.first!
        let habit = SchemaV3.WorthyHabit(from: curated)

        XCTAssertEqual(habit.name, curated.name)
        XCTAssertEqual(habit.categoryRawValue, curated.categoryRawValue)
        XCTAssertEqual(habit.curatedID, curated.id)
        XCTAssertEqual(habit.habitDescription, curated.description)
        XCTAssertFalse(habit.isCustom)
        XCTAssertTrue(habit.isActive)
        XCTAssertTrue(habit.completions.isEmpty)
    }

    // MARK: - Cascade Delete

    func test_deletingHabitCascadesCompletions() throws {
        let habit = SchemaV3.WorthyHabit(name: "Walk", categoryRawValue: "health_movement")
        context.insert(habit)

        let c1 = SchemaV3.HabitCompletion(completedAt: Date())
        c1.habit = habit
        context.insert(c1)
        try context.save()

        // Verify completion exists
        let beforeCount = try context.fetchCount(FetchDescriptor<SchemaV3.HabitCompletion>())
        XCTAssertEqual(beforeCount, 1)

        // Delete the habit
        context.delete(habit)
        try context.save()

        // Completions should be cascade-deleted
        let afterCount = try context.fetchCount(FetchDescriptor<SchemaV3.HabitCompletion>())
        XCTAssertEqual(afterCount, 0, "Completions should be cascade-deleted with habit")
    }

    // MARK: - Category Enum

    func test_habitCategoryDisplayNames() {
        XCTAssertEqual(HabitCategory.healthAndMovement.displayName, "Health & Movement")
        XCTAssertEqual(HabitCategory.lifeAdmin.displayName, "Life Admin")
        XCTAssertEqual(HabitCategory.spiritualAndReflective.displayName, "Spiritual & Reflective")
    }

    func test_habitCategorySystemImages() {
        for category in HabitCategory.allCases {
            XCTAssertFalse(category.systemImage.isEmpty, "\(category) should have a system image")
        }
    }

    func test_habitCategoryRawValueRoundTrip() {
        for category in HabitCategory.allCases {
            let roundTripped = HabitCategory(rawValue: category.rawValue)
            XCTAssertEqual(roundTripped, category, "\(category) should survive rawValue round-trip")
        }
    }
}

// MARK: - AuditPersonalizationV4Tests

/// V1.1 Social Media Audit personalization: question bank stable keys,
/// block-list commitment generation, and values-fingerprint derivation
/// against a seeded in-memory SchemaV4 container. Pure decision-rule tests
/// live in HabitRecommendationEngineTests.swift (RedirectRecommendationEngineTests).
@MainActor
final class AuditPersonalizationV4Tests: XCTestCase {

    private typealias Universal = AuditQuestionBank.UniversalQuestion

    private var container: ModelContainer!
    private var context: ModelContext!
    private var suite: UserDefaults!
    private let suiteName = "test.audit.personalization"

    override func setUpWithError() throws {
        let schema = Schema(versionedSchema: SchemaV4.self)
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(for: schema, configurations: [config])
        context = ModelContext(container)
        suite = UserDefaults(suiteName: suiteName)
        suite.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        suite.removePersistentDomain(forName: suiteName)
        suite = nil
        context = nil
        container = nil
    }

    // MARK: - Question Bank: 7 Questions Per Platform

    func test_everyPlatformHasSevenQuestions_legacyThenUniversal() {
        for platform in AuditPlatform.allCases {
            let questions = AuditQuestionBank.questions(for: platform)
            XCTAssertEqual(questions.count, 7, "\(platform.rawValue) should have 4 legacy + 3 universal questions")
            XCTAssertEqual(AuditQuestionBank.questionsPerPlatform, questions.count)

            // First four are legacy (no key), last three carry stable keys in order.
            XCTAssertTrue(questions.prefix(4).allSatisfy { $0.key == nil })
            XCTAssertEqual(
                questions.suffix(3).map(\.key),
                [Universal.Key.primaryUseIntent, Universal.Key.emotionalPattern, Universal.Key.valuesDelta]
            )
        }
    }

    func test_universalQuestions_carryCustomResponseOptions() {
        let questions = AuditQuestionBank.questions(for: .instagram)

        let intent = questions.first { $0.key == Universal.Key.primaryUseIntent }
        XCTAssertEqual(intent?.responseOptions, ["Dopamine", "Distraction", "Inspiration", "Connection"])

        let pattern = questions.first { $0.key == Universal.Key.emotionalPattern }
        XCTAssertEqual(pattern?.responseOptions, ["Satisfied", "Neutral", "Emptier than when I started"])

        let delta = questions.first { $0.key == Universal.Key.valuesDelta }
        XCTAssertEqual(delta?.responseOptions, ["Toward", "Neither", "Away"])

        // Legacy questions keep the default frequency scale.
        XCTAssertEqual(questions[0].responseOptions, AuditQuestionBank.defaultResponses)
    }

    // MARK: - Question Bank: Stable-Key Round-Trip

    func test_keyForQuestionText_roundTripsForAllThreeKeys() throws {
        let keys = [
            Universal.Key.primaryUseIntent,
            Universal.Key.emotionalPattern,
            Universal.Key.valuesDelta,
        ]
        for key in keys {
            let text = try XCTUnwrap(AuditQuestionBank.questionText(for: key), "Missing canonical text for \(key)")
            XCTAssertEqual(AuditQuestionBank.key(forQuestionText: text), key)
        }
        XCTAssertNil(AuditQuestionBank.questionText(for: "unknown_key"))
        XCTAssertNil(AuditQuestionBank.key(forQuestionText: "Not a bank question"))
    }

    func test_platformForQuestionText_resolvesLegacyOnly() {
        for platform in AuditPlatform.allCases {
            for question in AuditQuestionBank.legacyQuestions(for: platform) {
                XCTAssertEqual(AuditQuestionBank.platform(forQuestionText: question.questionText), platform)
            }
        }
        // Universal questions are shared across platforms — no platform identity.
        let universalText = AuditQuestionBank.questionText(for: Universal.Key.valuesDelta)!
        XCTAssertNil(AuditQuestionBank.platform(forQuestionText: universalText))
    }

    // MARK: - Block-List Commitment Generation

    func test_valuesDeltaAway_generatesBlockListCommitmentFirst() {
        let legacy = AuditQuestionBank.legacyQuestions(for: .instagram)
        let responses = [
            SchemaV4.AuditResponse(questionText: legacy[0].questionText, responseText: "Sometimes"),
            SchemaV4.AuditResponse(
                questionText: AuditQuestionBank.questionText(for: Universal.Key.valuesDelta)!,
                responseText: Universal.Response.away
            ),
        ]

        let commitments = CommitmentGeneratorService.generateCommitments(for: .instagram, responses: responses)

        XCTAssertEqual(commitments.first?.actionDescription, "Add Instagram to your Tithe block list")
        XCTAssertTrue(commitments.count <= 3, "Restraint cap must hold")
        XCTAssertTrue(CommitmentGeneratorService.isBlockListCommitment(commitments.first!))
        XCTAssertFalse(commitments.dropFirst().contains { CommitmentGeneratorService.isBlockListCommitment($0) })
    }

    func test_noAwayAnswer_generatesNoBlockListCommitment() {
        let legacy = AuditQuestionBank.legacyQuestions(for: .tiktok)
        let responses = [
            SchemaV4.AuditResponse(questionText: legacy[0].questionText, responseText: "Often"),
            SchemaV4.AuditResponse(
                questionText: AuditQuestionBank.questionText(for: Universal.Key.valuesDelta)!,
                responseText: Universal.Response.toward
            ),
        ]

        let commitments = CommitmentGeneratorService.generateCommitments(for: .tiktok, responses: responses)

        XCTAssertFalse(commitments.contains { CommitmentGeneratorService.isBlockListCommitment($0) })
    }

    // MARK: - Fingerprint Derivation (seeded in-memory SchemaV4 container)

    func test_refreshValuesFingerprint_derivesAllKeysFromSeededAudit() throws {
        // Profile
        let profile = SchemaV4.UserProfile(firebaseUID: "test-uid", displayName: "Test", email: "test@example.com")
        context.insert(profile)

        // Latest audit: instagram + tiktok, universal answers dominant
        // Inspiration / Emptier, instagram carrying the most "Often" answers.
        let audit = SchemaV4.AlgorithmAudit(completedAt: Date())
        let instagramLegacy = AuditQuestionBank.legacyQuestions(for: .instagram)
        let tiktokLegacy = AuditQuestionBank.legacyQuestions(for: .tiktok)
        let intentText = AuditQuestionBank.questionText(for: Universal.Key.primaryUseIntent)!
        let patternText = AuditQuestionBank.questionText(for: Universal.Key.emotionalPattern)!

        let seededResponses = [
            SchemaV4.AuditResponse(questionText: instagramLegacy[0].questionText, responseText: "Often"),
            SchemaV4.AuditResponse(questionText: instagramLegacy[1].questionText, responseText: "Often"),
            SchemaV4.AuditResponse(questionText: tiktokLegacy[0].questionText, responseText: "Often"),
            SchemaV4.AuditResponse(questionText: intentText, responseText: Universal.Response.inspiration),
            SchemaV4.AuditResponse(questionText: intentText, responseText: Universal.Response.inspiration),
            SchemaV4.AuditResponse(questionText: patternText, responseText: Universal.Response.emptier),
            SchemaV4.AuditResponse(questionText: patternText, responseText: Universal.Response.emptier),
        ]
        for response in seededResponses {
            response.audit = audit
            audit.responses.append(response)
        }
        audit.userProfile = profile
        profile.audits.append(audit)
        context.insert(audit)
        try context.save()

        // App Group surrogate: charity + fitness configured, savings selected.
        let charity = Charity(name: "Test Charity", category: "Other", everyOrgSlug: "test-charity")
        suite.set(try JSONEncoder().encode(charity), forKey: AppGroup.Keys.selectedCharity)
        suite.set(5000, forKey: AppGroup.Keys.stepsBenchmark)
        suite.set(TitheMethod.future.rawValue, forKey: AppGroup.Keys.selectedMethod)

        // Redirect history: charity is the most-used configured method.
        let store = ConsequenceStore(defaults: suite)
        store.append(ConsequenceRecord(id: UUID(), triggeredAt: Date(), method: .cause, amountOrGoal: 5, goalType: nil, outcome: .completed))
        store.append(ConsequenceRecord(id: UUID(), triggeredAt: Date(), method: .cause, amountOrGoal: 5, goalType: nil, outcome: .completed))
        store.append(ConsequenceRecord(id: UUID(), triggeredAt: Date(), method: .wellbeing, amountOrGoal: 5000, goalType: .steps, outcome: .completed))

        let engine = RedirectRecommendationEngine(
            modelContext: context,
            appGroupDefaults: suite,
            consequenceStore: store
        )
        engine.refreshValuesFingerprint()

        let fetched = try XCTUnwrap(context.fetch(FetchDescriptor<SchemaV4.UserProfile>()).first)
        let fingerprint = fetched.valuesFingerprint
        typealias Key = SchemaV4.UserProfile.ValuesFingerprintKey

        XCTAssertEqual(fingerprint[Key.preferredRedirect], TitheMethod.cause.rawValue)
        XCTAssertEqual(fingerprint[Key.primaryMotivation], "Inspiration")
        XCTAssertEqual(fingerprint[Key.topTrigger], AuditPlatform.instagram.rawValue)
        XCTAssertEqual(fingerprint[Key.attentionStyle], "depleting")
        XCTAssertEqual(fingerprint[Key.topCause], "test-charity")
    }

    func test_recommendation_endToEnd_inspirationEmptierYieldsCharity() throws {
        // Same seeding shape as above: rule 1 should fire against the live
        // container + surrogate App Group.
        let profile = SchemaV4.UserProfile(firebaseUID: "test-uid-2", displayName: "Test", email: "test@example.com")
        context.insert(profile)

        let audit = SchemaV4.AlgorithmAudit(completedAt: Date())
        let intentText = AuditQuestionBank.questionText(for: Universal.Key.primaryUseIntent)!
        let patternText = AuditQuestionBank.questionText(for: Universal.Key.emotionalPattern)!
        let seededResponses = [
            SchemaV4.AuditResponse(questionText: intentText, responseText: Universal.Response.inspiration),
            SchemaV4.AuditResponse(questionText: patternText, responseText: Universal.Response.emptier),
        ]
        for response in seededResponses {
            response.audit = audit
            audit.responses.append(response)
        }
        context.insert(audit)
        try context.save()

        let charity = Charity(name: "Test Charity", category: "Other", everyOrgSlug: "test-charity")
        suite.set(try JSONEncoder().encode(charity), forKey: AppGroup.Keys.selectedCharity)
        suite.set(TitheMethod.future.rawValue, forKey: AppGroup.Keys.selectedMethod)

        let engine = RedirectRecommendationEngine(
            modelContext: context,
            appGroupDefaults: suite,
            consequenceStore: ConsequenceStore(defaults: suite)
        )
        let recommendation = engine.recommendation()

        // DATED CORRECTION 2026-10-01 (register section T addendum 55): the shell now feeds
        // `LaunchAvailability.philanthropy` into the engine, so while Philanthropy is coming soon
        // the inspiration/emptier rule proposes nothing. The rule itself (verbatim rationale) is
        // pinned on the pure engine in `RedirectRecommendationEngineTests`; this test keeps the
        // end-to-end path honest in both states of the constant.
        if LaunchAvailability.philanthropy {
            XCTAssertEqual(recommendation?.method, .cause)
            XCTAssertEqual(recommendation?.rationale, "Your attention is worth more than what this gives you.")
        } else {
            XCTAssertNil(recommendation, "Philanthropy is coming soon: the card must not propose it")
        }
    }
}
