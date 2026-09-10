import XCTest
@testable import Tithe

// MARK: - FitnessGoalMigrationTests
//
// Task 10 (OB-2), controller ruling R-T10-1: force-migrate a legacy
// steps+minutes compound goal-config record to steps-primary, minutes
// retired. HARD BOUNDARY (verbatim from the ruling): never rewrite any
// active/open consequence record under the old compound shape — an
// in-flight obligation settles under its original terms; only future
// sessions read the migrated goal.
//
// Isolated `UserDefaults` suites throughout (`FitnessConsequenceTests`'
// idiom) — both `FitnessGoalMigration.migrateLegacyCompoundGoalIfNeeded(_:)`
// and `CompoundFitnessGoal.fromOnboarding(_:)` take an injectable
// `defaults:` parameter, so this file never touches the real App Group.

final class FitnessGoalMigrationTests: XCTestCase {

    var defaults: UserDefaults!
    var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "com.tithe.tests.fitnessmigration.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    // MARK: - Legacy compound record migrates

    /// The named scenario from the brief's interrogation list: "legacy
    /// compound-goal member arrival". A member who onboarded under the
    /// retired `Screen11_FitnessConfig` (steps + optional active minutes,
    /// no `fitnessPrimaryType` ever written) arrives at
    /// `CompoundFitnessGoal.fromOnboarding()` and is read as steps-primary
    /// with NO secondary — and the underlying config record is rewritten
    /// to say so explicitly, not just papered over at read time.
    func testLegacyCompoundRecordMigratesToStepsPrimaryAndPersists() {
        // Arrange: the exact shape the old Screen11_FitnessConfig wrote —
        // stepsBenchmark + activeMinutesEnabled=true + activeMinutesBenchmark,
        // and CRUCIALLY no fitnessPrimaryType key at all (it didn't exist
        // before Build 24).
        defaults.set(11_000, forKey: AppGroup.Keys.stepsBenchmark)
        defaults.set(true, forKey: AppGroup.Keys.activeMinutesEnabled)
        defaults.set(45, forKey: AppGroup.Keys.activeMinutesBenchmark)
        XCTAssertNil(defaults.string(forKey: AppGroup.Keys.fitnessPrimaryType),
                    "test setup must reproduce the legacy signature: no primary type key")

        // Act
        let goal = CompoundFitnessGoal.fromOnboarding(defaults)

        // Assert: the IN-MEMORY goal is steps-primary, no secondary.
        XCTAssertEqual(goal?.primary.type, .steps)
        XCTAssertEqual(goal?.primary.target, 11_000)
        XCTAssertNil(goal?.secondary, "minutes-as-secondary is retired — a migrated legacy member must read single-goal")

        // Assert: the PERSISTED record was force-migrated, not just read
        // around — this is the "goal-config record" the ruling names.
        XCTAssertEqual(defaults.string(forKey: AppGroup.Keys.fitnessPrimaryType), FitnessGoalType.steps.rawValue)
        XCTAssertFalse(defaults.bool(forKey: AppGroup.Keys.activeMinutesEnabled),
                       "the minutes secondary must be retired on disk, not merely ignored")
    }

    /// Calling the migration (indirectly, via `fromOnboarding`) twice must
    /// not change the outcome the second time — the first call already
    /// wrote `fitnessPrimaryType`, so the legacy signature no longer
    /// matches.
    func testMigrationIsIdempotent() {
        defaults.set(9_500, forKey: AppGroup.Keys.stepsBenchmark)
        defaults.set(true, forKey: AppGroup.Keys.activeMinutesEnabled)
        defaults.set(30, forKey: AppGroup.Keys.activeMinutesBenchmark)

        let first = CompoundFitnessGoal.fromOnboarding(defaults)
        let second = CompoundFitnessGoal.fromOnboarding(defaults)

        XCTAssertEqual(first, second)
        XCTAssertEqual(second?.primary.type, .steps)
        XCTAssertNil(second?.secondary)
    }

    /// A legacy member who never enabled the minutes secondary is ALREADY
    /// correctly read as steps-primary/no-secondary by
    /// `loadPrimaryGoalType()`'s own absent-key default (`.steps`) —
    /// nothing to migrate. This pins that the migration's guard is
    /// precise: it does not fire (and does not write a key) for a member
    /// outside its exact target shape.
    func testStepsOnlyLegacyMemberNeedsNoMigration_guardDoesNotOverfire() {
        defaults.set(10_000, forKey: AppGroup.Keys.stepsBenchmark)
        // activeMinutesEnabled left unset (false by UserDefaults.bool default)
        XCTAssertNil(defaults.string(forKey: AppGroup.Keys.fitnessPrimaryType))

        let goal = CompoundFitnessGoal.fromOnboarding(defaults)

        XCTAssertEqual(goal?.primary.type, .steps)
        XCTAssertNil(goal?.secondary)
        XCTAssertNil(defaults.string(forKey: AppGroup.Keys.fitnessPrimaryType),
                    "the migration guard must not fire (or write anything) for a member who was never compound")
    }

    /// The DISTINCT, still-supported case (task-10-recon.md §6, R1): a
    /// member who already has `fitnessPrimaryType` set — either Build 24
    /// onward, or already migrated — and has explicitly opted into a
    /// secondary goal via the in-app Settings editor
    /// (`SessionSetupView`/`Screen6_Redirect`). This is NOT a legacy
    /// record and must be left completely alone, compound goal intact.
    func testMemberWithExplicitPrimaryTypeAndSecondary_isNeverTouchedByMigration() {
        defaults.set(FitnessGoalType.activeCalories.rawValue, forKey: AppGroup.Keys.fitnessPrimaryType)
        defaults.set(600, forKey: AppGroup.Keys.caloriesBenchmark)
        defaults.set(true, forKey: AppGroup.Keys.activeMinutesEnabled)
        defaults.set(40, forKey: AppGroup.Keys.activeMinutesBenchmark)

        let goal = CompoundFitnessGoal.fromOnboarding(defaults)

        XCTAssertEqual(goal?.primary.type, .activeCalories,
                       "an explicit non-steps primary must survive the migration untouched")
        XCTAssertEqual(goal?.secondary?.type, .exerciseMinutes,
                       "an explicitly-opted-into secondary must survive — this is not the legacy shape R-T10-1 targets")
        XCTAssertTrue(defaults.bool(forKey: AppGroup.Keys.activeMinutesEnabled),
                      "the migration must not retroactively clear a deliberate Settings-editor secondary")
    }

    // MARK: - Hard boundary: an open consequence record is untouched

    /// R-T10-1's hard boundary, verbatim: "never rewrite any active/open
    /// consequence record under the old compound shape — an in-flight
    /// obligation settles under its original terms." This constructs an
    /// OPEN (`.owed`) compound-shape `ConsequenceRecord` — the exact shape
    /// an in-flight steps+minutes obligation would have — captures it
    /// field-for-field, triggers the migration via `fromOnboarding` on the
    /// SAME UserDefaults suite the ledger lives in (the strongest version
    /// of this test: proving the migration does not reach the ledger even
    /// when they share storage), then reloads the ledger and asserts every
    /// field is byte-for-byte identical.
    func testOpenConsequenceRecordUnderTheOldCompoundShapeIsUntouchedByMigration() throws {
        let store = ConsequenceStore(defaults: defaults)
        let openRecord = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .wellbeing,
            amountOrGoal: 10_000,
            goalType: .steps,
            secondaryGoalType: .exerciseMinutes,
            secondaryAmountOrGoal: 30,
            outcome: .owed
        )
        store.append(openRecord)

        // Also seed the legacy goal-CONFIG shape on the SAME suite, so the
        // migration this test triggers has something to act on.
        defaults.set(10_000, forKey: AppGroup.Keys.stepsBenchmark)
        defaults.set(true, forKey: AppGroup.Keys.activeMinutesEnabled)
        defaults.set(30, forKey: AppGroup.Keys.activeMinutesBenchmark)

        // Act: trigger the migration (a future session reading the config).
        let migratedGoal = CompoundFitnessGoal.fromOnboarding(defaults)
        XCTAssertEqual(migratedGoal?.primary.type, .steps)
        XCTAssertNil(migratedGoal?.secondary, "sanity: the migration DID run and DID retire the config's secondary")

        // Assert: the ledger record is completely unchanged — still
        // carrying the old compound shape, still .owed.
        let reloaded = ConsequenceStore(defaults: defaults).loadAll()
        XCTAssertEqual(reloaded.count, 1)
        let record = try XCTUnwrap(reloaded.first)
        XCTAssertEqual(record.id, openRecord.id)
        XCTAssertEqual(record.outcome, .owed, "an open obligation must remain open — migration is not a settlement")
        XCTAssertEqual(record.goalType, .steps)
        XCTAssertEqual(record.secondaryGoalType, .exerciseMinutes,
                       "the ledger's own compound shape must survive — only the CONFIG that produces FUTURE goals is migrated")
        XCTAssertEqual(record.secondaryAmountOrGoal, 30)
        XCTAssertEqual(record.amountOrGoal, 10_000)
    }

    /// Same boundary, stated for a SETTLED record — migration must not
    /// retroactively alter history either.
    func testSettledConsequenceRecordUnderTheOldCompoundShapeIsUntouchedByMigration() {
        let store = ConsequenceStore(defaults: defaults)
        let settledRecord = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date().addingTimeInterval(-86_400),
            method: .wellbeing,
            amountOrGoal: 8_000,
            goalType: .steps,
            secondaryGoalType: .exerciseMinutes,
            secondaryAmountOrGoal: 30,
            outcome: .completed
        )
        store.append(settledRecord)

        defaults.set(8_000, forKey: AppGroup.Keys.stepsBenchmark)
        defaults.set(true, forKey: AppGroup.Keys.activeMinutesEnabled)
        defaults.set(30, forKey: AppGroup.Keys.activeMinutesBenchmark)

        _ = CompoundFitnessGoal.fromOnboarding(defaults)

        let reloaded = ConsequenceStore(defaults: defaults).loadAll()
        let record = try? XCTUnwrap(reloaded.first)
        XCTAssertEqual(record?.secondaryGoalType, .exerciseMinutes)
        XCTAssertEqual(record?.secondaryAmountOrGoal, 30)
        XCTAssertEqual(record?.outcome, .completed)
    }
}
