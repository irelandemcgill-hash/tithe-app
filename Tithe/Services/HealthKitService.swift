import Foundation
import HealthKit

// MARK: - HealthKitServiceProtocol

/// Protocol allowing FitnessConsequenceService to be tested with a mock HealthKitService.
protocol HealthKitServiceProtocol: AnyObject {
    var stepsToday: Double { get }
    var exerciseMinutesToday: Double { get }
    var activeCaloriesToday: Double { get }
    /// MUST be declared here, not only in the extension below.
    ///
    /// Swift dispatches extension-only members statically, on the STATIC type of the
    /// reference. `SessionService.healthKitService` is a `HealthKitServiceProtocol?`,
    /// so while this lived only in the extension, every read through that reference
    /// resolved to the extension's optimistic `true` and `HealthKitService`'s real
    /// answer was unreachable. That silently disarmed the lockout guard for the
    /// throw path of `requestAuthorization()`, which leaves the App Group key absent
    /// — audit P0-4 through a second door. Declaring it as a requirement restores
    /// dynamic dispatch.
    var hasVerifiedReadAccess: Bool { get }

    /// Count of workouts logged today — the honest current value for a
    /// `.specificWorkout` goal, which has no published `…Today` property of its own.
    ///
    /// DECLARED HERE FOR THE SAME REASON AS `hasVerifiedReadAccess` ABOVE:
    /// `HealthKitService` implements it, and an extension-only member would be
    /// dispatched statically on the STATIC type of the reference. Every read through
    /// `SessionService.healthKitService` (a `HealthKitServiceProtocol?`) would then
    /// resolve to the extension's `0` and the real count would be unreachable — which
    /// is precisely the shape of the bug this member exists to fix.
    func workoutsCompletedToday() -> Int

    /// Re-runs the read-access probe NOW and applies whatever it finds through this
    /// service's single verdict write point. Returns the verdict it settled on.
    ///
    /// Exists because the verdict used to be written in exactly one situation — the
    /// member answering the Health prompt during onboarding — and nothing ever
    /// re-probed it. See the concrete implementation for the walk that found it.
    ///
    /// DECLARED HERE FOR THE SAME REASON AS THE TWO MEMBERS ABOVE, and this project
    /// has now shipped that bug twice. An extension-only version of this would
    /// dispatch statically on the STATIC type of the reference, so every call through
    /// `SessionService.healthKitService` (a `HealthKitServiceProtocol?`) would resolve
    /// to the default below, the real probe would never run, and the stale verdict
    /// this member exists to refresh would survive untouched — the original defect,
    /// wearing the fix's name and passing for a fix.
    func reverifyReadAccess() async -> Bool

    func refreshAll() async
    func hasFulfilledFitnessGoal(_ goal: FitnessGoal) -> Bool

    /// R10 (founder ruling 2026-09-10): the HealthKit total for one metric over an
    /// arbitrary `[start, end)` range, not just today. What
    /// `SessionService.settleDeliveredFitnessDebtIfNeeded()` compares against a
    /// carried debt's `remainingDeficit` to decide whether the gap has been
    /// delivered since the most recent break.
    ///
    /// DECLARED HERE FOR THE SAME REASON AS `hasVerifiedReadAccess` AND
    /// `workoutsCompletedToday()` ABOVE: `HealthKitService` implements it, and an
    /// extension-only member would be dispatched statically on the STATIC type of
    /// the reference. Every call through `SessionService.healthKitService` (a
    /// `HealthKitServiceProtocol?`) would then resolve to the extension's `0`
    /// default and no carried debt could ever settle early, which is precisely
    /// the shape of the bug this project has shipped twice already.
    func fetchTotal(for type: FitnessGoalType, from start: Date, to end: Date) async -> Double
}

extension HealthKitServiceProtocol {

    /// Whether this service can currently serve reads. This default exists so mocks
    /// that do not care about authorization get the optimistic answer for free; it is
    /// a DEFAULT IMPLEMENTATION of the requirement above, not a substitute for it, and
    /// a conformer's own declaration now genuinely wins through the protocol.
    var hasVerifiedReadAccess: Bool { true }

    /// Default for conformers that track no range totals. `0` is the SAFE answer,
    /// same reasoning as `workoutsCompletedToday()` below: under-reporting delivery
    /// can only leave a debt open longer, never falsely settle one.
    func fetchTotal(for type: FitnessGoalType, from start: Date, to end: Date) async -> Double { 0 }

    /// Default for conformers that track no workouts. `0` is the SAFE answer and not
    /// merely a convenient one: under-reporting progress can only under-discharge an
    /// obligation (the member stays held to their goal), never falsely discharge one.
    func workoutsCompletedToday() -> Int { 0 }

    /// Default for conformers that have nothing to probe: report the standing verdict
    /// and WRITE NOTHING.
    ///
    /// The silence is the point. A verdict is only ever written on the strength of a
    /// real probe, and the App Group key a write would land in is the one gating a
    /// lockout — so a default that helpfully wrote `true` here would hand every mock,
    /// and anything that ever conforms without implementing this, the power to arm a
    /// lock against no evidence at all. That is audit P0-4's exact shape.
    func reverifyReadAccess() async -> Bool { hasVerifiedReadAccess }

    /// Today's value for one metric, for every metric — including `.specificWorkout`,
    /// whose current value is its completed count.
    ///
    /// This is the mapping a DECISION is entitled to act on (spec §4.2). It differs
    /// from `progress(for:)` below in exactly one case, and the difference is the
    /// whole point of this method existing separately: see there.
    ///
    /// Day-scoping is inherited, not asserted here — every source is already measured
    /// from `startOfDay` (`fetchStepsToday`, `workoutsCompletedToday`, …). What this
    /// mapping does NOT establish is that those sources are fresh; that is the
    /// caller's `refreshAll()`.
    func dayValue(for type: FitnessGoalType) -> Double {
        switch type {
        case .steps:           return stepsToday
        case .activeCalories:  return activeCaloriesToday
        case .exerciseMinutes: return exerciseMinutesToday
        case .specificWorkout: return Double(workoutsCompletedToday())
        }
    }

    /// Today's observed value for one goal's metric, with `.specificWorkout` reported
    /// as 0. Single source for the metric→published-value mapping, which previously
    /// existed twice — now expressed over `dayValue(for:)` so the three numeric
    /// metrics still have exactly one switch between them.
    ///
    /// The `.specificWorkout` zero is DELIBERATE and unchanged: this function's
    /// callers — the session-start seed (`persistFitnessGoalForSessionStart` via
    /// `currentProgress(for:)`) and the earn-back polling display
    /// (`FitnessConsequenceService.progressValue(for:)`) — were written against it,
    /// and changing it here would alter what they persist and render. §4.2's refresh
    /// therefore calls `dayValue(for:)` directly rather than widening this. The
    /// consequence, stated rather than implied: a workout-goal member's App Group
    /// progress is still seeded at 0 at session start and still rendered as 0 by the
    /// polling loop. Only the exit decision reads the real count.
    func progress(for goal: FitnessGoal) -> Double {
        // Not a numeric metric to these callers — completion is a yes/no answered by
        // hasFulfilledFitnessGoal, so there is no partial progress to report.
        guard goal.type != .specificWorkout else { return 0 }
        return dayValue(for: goal.type)
    }

    /// Progress against a compound goal, as the pair `CompoundFitnessGoal.persist`
    /// expects.
    func currentProgress(for goal: CompoundFitnessGoal) -> (primary: Double, secondary: Double) {
        (progress(for: goal.primary), goal.secondary.map { progress(for: $0) } ?? 0)
    }
}

// MARK: - HealthKit Service
// Manages authorization, queries for active energy burned, and workout sessions.
// Supports the "Wellbeing" tithe method.
// In DEBUG builds, returns mock data so the app works in Simulator.

final class HealthKitService: ObservableObject, HealthKitServiceProtocol {

    /// The concrete service's real answer, overriding the protocol default.
    var hasVerifiedReadAccess: Bool { isAuthorized }

    // MARK: - Published State

    @Published var isAuthorized: Bool = false
    @Published var activeCaloriesToday: Double = 0
    @Published var stepsToday: Double = 0
    @Published var exerciseMinutesToday: Double = 0
    @Published var workoutsThisWeek: [WorkoutRecord] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // MARK: - Private

    private let healthStore = HKHealthStore()

    private let readTypes: Set<HKObjectType> = [
        HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!,
        HKQuantityType.quantityType(forIdentifier: .stepCount)!,
        HKQuantityType.quantityType(forIdentifier: .appleExerciseTime)!,
        HKObjectType.workoutType()
    ]

    // MARK: - Authorization

    /// Reads the verdict HealthKit actually reports out of one probe query's error.
    ///
    /// `HKHealthStore.requestAuthorization` does not throw when a member denies READ
    /// access — Apple hides read status deliberately — so the error handed to a real
    /// query's callback is the only channel that tells a denial apart from a grant.
    /// Treating the silent `requestAuthorization` as a grant is audit P0-4.
    ///
    /// Deliberately NOT a classification: a recognized denial
    /// (`HKError.errorAuthorizationDenied` / `.errorAuthorizationNotDetermined`) and
    /// an error this code has never seen reach the same verdict, so the body is one
    /// nil-check rather than a switch that pretends to distinguish them. Spelling
    /// that out is the point. This verdict gates a lockout, and the edit it is most
    /// likely to attract is "an unrecognized error probably isn't a denial, so let it
    /// through" — which is exactly the guess P0-4 was. Ambiguity fails safe.
    ///
    /// Lives outside `#if DEBUG` on purpose. The device half of `probeReadAccess()`
    /// exists in no binary the test target can execute, so the decision it used to
    /// contain is hoisted here where a Debug test can reach it.
    static func healthReadsAreVerified(probeError error: Error?) -> Bool {
        error == nil
    }

    /// Applies a read-access verdict everywhere it has to land.
    ///
    /// Three writes, one definition: `isAuthorized`, which is the answer
    /// `hasVerifiedReadAccess` hands to anyone who asks this service directly; the App
    /// Group key `SessionService.chooseFitnessEarnBack` consults before it will arm an
    /// earn-back lock (it holds no reference to this service); and `errorMessage`.
    ///
    /// Both the DEBUG and the device path route through here so that "what a verified
    /// state looks like" has exactly one definition and cannot drift between
    /// simulator and device — the shape of audit P0-1 through P0-3.
    ///
    /// Known limit, stated rather than implied: a `true` verdict does not CLEAR a
    /// message left by an earlier `false` one. That matches the behaviour before this
    /// refactor and is left alone here.
    @MainActor
    func applyReadVerification(_ verified: Bool) {
        isAuthorized = verified
        AppGroup.defaults.set(verified, forKey: AppGroup.Keys.healthReadsVerified)
        if !verified {
            errorMessage = "Tithe can't read your health data, so it can't hold you to a movement goal. You can grant access in Settings › Health › Data Access."
        }
    }

    func requestAuthorization() async {
        #if DEBUG
        await MainActor.run {
            // Simulator returns nothing usable from HealthKit, so the device I/O is
            // skipped — but the STATE it produces is written by the same function the
            // device path uses. Setting these inline is what let DEBUG diverge before:
            // the App Group key was missed here, so the simulator behaved like a
            // DENIED device and "Move to unlock now" fell straight through to
            // "Carried." — the failure terminal — on every DEBUG build.
            self.applyReadVerification(true)
            self.loadMockData()
        }
        return
        #else
        guard HKHealthStore.isHealthDataAvailable() else {
            await MainActor.run {
                self.errorMessage = "Health data is not available on this device."
            }
            return
        }

        do {
            try await healthStore.requestAuthorization(toShare: [], read: readTypes)
            // requestAuthorization does NOT throw when the member denies READ
            // access — Apple hides read status deliberately, so a denial is
            // indistinguishable from a grant at this call site. Setting
            // isAuthorized here was therefore a guess, and when it guessed wrong
            // the member was locked behind a goal we could never observe: every
            // fetch resolved `?? 0`, the goal could never be met, and the window
            // closed into an undeserved carry-forward debt (audit P0-4).
            //
            // Probe with a real query instead and read the error HealthKit
            // actually reports.
            let verified = await probeReadAccess()
            await MainActor.run { self.applyReadVerification(verified) }
            if verified { await refreshAll() }
        } catch {
            await MainActor.run {
                self.isAuthorized = false
                self.errorMessage = "Unable to access health data. You can update this in Settings."
            }
        }
        #endif
    }

    /// Re-probes read access at a moment that is NOT onboarding, and applies whatever
    /// it finds through `applyReadVerification(_:)` — the same single write point
    /// `requestAuthorization()` uses. No second definition of "verified" is created
    /// here; only a second occasion to reach the existing one.
    ///
    /// WHY THIS EXISTS. `AppGroup.Keys.healthReadsVerified` was written by
    /// `applyReadVerification(_:)`, which was called only by `requestAuthorization()`,
    /// which was called only by `Screen10_HealthKitPriming` during onboarding. Nothing
    /// re-probed, ever. So a member who denied Health once and granted it later in iOS
    /// Settings carried a stale `false` for the life of the install, and every guard
    /// downstream then behaved CORRECTLY against a fact that had stopped being true:
    /// `SessionService.chooseFitnessEarnBack` refused to arm the lock, the §4.2
    /// decision-entry refresh declined to write, the session-start seed read 0 from a
    /// service that looked unauthorized — and the member was silently locked out of the
    /// entire fitness path with no explanation offered anywhere. Found on a device
    /// walk, Leg 2, 2026-08-09: "Move to unlock now" just ended the session.
    ///
    /// THE FAILURE DIRECTION, STATED HONESTLY. `true` is written only on the strength
    /// of a clean probe — there is no path through this function that promotes an
    /// unverified member without HealthKit's own say-so. An unavailable health store
    /// teaches us nothing, so it leaves the stored verdict exactly as it was and
    /// reports the standing answer. A probe that errors is a `false` by
    /// `healthReadsAreVerified(probeError:)`, which is the fail-safe verdict this
    /// codebase already commits to for every unrecognized error. And a recognized
    /// denial is that same `false`, by the same function. In all three cases — store
    /// unavailable, probe errored, access denied — the member clears out rather than
    /// being held behind a goal we cannot read.
    ///
    /// WHAT IT DELIBERATELY DOES NOT DO. It does not call `refreshAll()` on success,
    /// unlike `requestAuthorization()`. Its only caller is the §4.2 decision refresh,
    /// which calls `refreshAll()` on the very next line; doing it here would buy a
    /// second HealthKit round trip and nothing else.
    func reverifyReadAccess() async -> Bool {
        #if DEBUG
        // Mirrors `requestAuthorization()`'s DEBUG branch, and for its reason rather
        // than for symmetry: the Simulator returns nothing usable from HealthKit, so
        // the device I/O is skipped while the STATE still goes through the one
        // function the device path uses. Setting it inline is what let DEBUG diverge
        // before (audit P0-1..P0-3) — a simulator behaving like a DENIED device, where
        // "Move to unlock now" fell through to "Carried." on every DEBUG build.
        await MainActor.run {
            self.applyReadVerification(true)
            self.loadMockData()
        }
        return true
        #else
        guard HKHealthStore.isHealthDataAvailable() else {
            // Nothing was probed, so nothing was learned. A verdict written without
            // evidence is precisely the guess P0-4 was; leave the record alone.
            TitheLog.session.error("health re-verification: health data unavailable on this device — leaving the stored verdict untouched")
            return isAuthorized
        }

        let verified = await probeReadAccess()
        await MainActor.run { self.applyReadVerification(verified) }
        return verified
        #endif
    }

    /// Runs one real query so `healthReadsAreVerified(probeError:)` has an error to
    /// read. A successful query means reads work even when it returns no samples (a
    /// member who simply hasn't walked yet).
    ///
    /// Only the device I/O lives behind `#if DEBUG`; the verdict does not. What the
    /// DEBUG stub returns is therefore the simulator's *query result*, not a second
    /// opinion about what an error means.
    private func probeReadAccess() async -> Bool {
        #if DEBUG
        return true
        #else
        let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
        let now = Date()
        let startOfDay = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: stepType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, _, error in
                let verified = Self.healthReadsAreVerified(probeError: error)
                if let error, !verified {
                    // Message selection ONLY — the verdict above is already decided
                    // and does not depend on this code. Both branches are unverified.
                    let code = (error as? HKError)?.code
                    if code == .errorAuthorizationDenied || code == .errorAuthorizationNotDetermined {
                        TitheLog.session.error("HealthKit read access denied — fitness consequences must not be armed")
                    } else {
                        TitheLog.session.error("HealthKit probe failed (\(error.localizedDescription)) — treating as unverified")
                    }
                }
                continuation.resume(returning: verified)
            }
            healthStore.execute(query)
        }
        #endif
    }

    // MARK: - Refresh All Data

    func refreshAll() async {
        #if DEBUG
        await MainActor.run { self.loadMockData() }
        return
        #else
        await MainActor.run { self.isLoading = true }
        async let calories = fetchActiveCaloriesToday()
        async let steps = fetchStepsToday()
        async let exerciseMinutes = fetchExerciseMinutesToday()
        async let workouts = fetchWorkoutsThisWeek()
        let (cal, s, em, wk) = await (calories, steps, exerciseMinutes, workouts)
        await MainActor.run {
            self.activeCaloriesToday = cal
            self.stepsToday = s
            self.exerciseMinutesToday = em
            self.workoutsThisWeek = wk
            self.isLoading = false
        }
        #endif
    }

    // MARK: - Active Energy Burned (Today)

    func fetchActiveCaloriesToday() async -> Double {
        let calorieType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!
        let now = Date()
        let startOfDay = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: calorieType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, statistics, _ in
                let total = statistics?.sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0
                continuation.resume(returning: total)
            }
            healthStore.execute(query)
        }
    }

    // MARK: - Step Count (Today)

    func fetchStepsToday() async -> Double {
        #if DEBUG
        return 4500
        #else
        let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
        let now = Date()
        let startOfDay = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: stepType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, statistics, _ in
                let total = statistics?.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0
                continuation.resume(returning: total)
            }
            healthStore.execute(query)
        }
        #endif
    }

    // MARK: - Exercise Minutes (Today)

    func fetchExerciseMinutesToday() async -> Double {
        #if DEBUG
        return 22
        #else
        let exerciseType = HKQuantityType.quantityType(forIdentifier: .appleExerciseTime)!
        let now = Date()
        let startOfDay = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: exerciseType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, statistics, _ in
                let total = statistics?.sumQuantity()?.doubleValue(for: HKUnit.minute()) ?? 0
                continuation.resume(returning: total)
            }
            healthStore.execute(query)
        }
        #endif
    }

    // MARK: - Workouts (This Week)

    func fetchWorkoutsThisWeek() async -> [WorkoutRecord] {
        let calendar = Calendar.current
        let now = Date()
        guard let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)) else {
            return []
        }
        let predicate = HKQuery.predicateForSamples(withStart: startOfWeek, end: now, options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: HKObjectType.workoutType(),
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sortDescriptor]
            ) { _, samples, _ in
                let workouts = (samples as? [HKWorkout]) ?? []
                let records = workouts.map { workout in
                    WorkoutRecord(
                        activityType: workout.workoutActivityType.displayName,
                        duration: workout.duration,
                        calories: workout.totalEnergyBurned?.doubleValue(for: .kilocalorie()) ?? 0,
                        date: workout.startDate
                    )
                }
                continuation.resume(returning: records)
            }
            healthStore.execute(query)
        }
    }

    // MARK: - Range Total (R10, 2026-09-10 amendment)

    /// The HealthKit total for one metric over `[start, end)`, generalising the
    /// three today-queries above (`fetchStepsToday`, `fetchActiveCaloriesToday`,
    /// `fetchExerciseMinutesToday`) over an arbitrary range instead of
    /// `[startOfDay, now)`. `.specificWorkout` returns the COUNT of qualifying
    /// workouts in the range (`workoutCount(from:to:)`, same ≥10-minute floor as
    /// `workoutsCompletedToday()`), not a duration or calorie sum.
    ///
    /// DEBUG builds do NOT stub this the way the today-fetches do (4500 steps, 22
    /// minutes, see above): stubbing a non-zero total here would let every Debug
    /// carried debt settle itself the instant
    /// `SessionService.settleDeliveredFitnessDebtIfNeeded()` ran, since this is the
    /// one read that decision depends on. It returns 0 unless the launch argument
    /// `-titheDebugDeliveredTotal <double>` is present (e.g.
    /// `-titheDebugDeliveredTotal 5000`), in which case it returns that value for
    /// every metric, a deliberate DEBUG-only test seam, parsed by the pure
    /// `debugDeliveredOverride(arguments:)` below so it is testable without
    /// touching `ProcessInfo` itself.
    func fetchTotal(for type: FitnessGoalType, from start: Date, to end: Date) async -> Double {
        #if DEBUG
        return Self.debugDeliveredOverride(arguments: ProcessInfo.processInfo.arguments) ?? 0
        #else
        if type == .specificWorkout {
            return Double(await workoutCount(from: start, to: end))
        }
        guard let quantityType = Self.quantityType(for: type) else { return 0 }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: quantityType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, statistics, _ in
                let total = statistics?.sumQuantity()?.doubleValue(for: Self.unit(for: type)) ?? 0
                continuation.resume(returning: total)
            }
            healthStore.execute(query)
        }
        #endif
    }

    /// Workout count in `[start, end)`, same ≥10-minute floor as
    /// `workoutsCompletedToday()`. Shares `fetchWorkoutsThisWeek`'s `HKSampleQuery`
    /// shape over the given range instead of the current calendar week.
    private func workoutCount(from start: Date, to end: Date) async -> Int {
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: HKObjectType.workoutType(),
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sortDescriptor]
            ) { _, samples, _ in
                let workouts = (samples as? [HKWorkout]) ?? []
                let count = workouts.filter { $0.duration >= 600 }.count
                continuation.resume(returning: count)
            }
            healthStore.execute(query)
        }
    }

    /// Metric → `HKQuantityType` mapping for the numeric metrics. `nil` for
    /// `.specificWorkout`, which is not a quantity sample at all.
    private static func quantityType(for type: FitnessGoalType) -> HKQuantityType? {
        switch type {
        case .steps:           return HKQuantityType.quantityType(forIdentifier: .stepCount)
        case .activeCalories:  return HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)
        case .exerciseMinutes: return HKQuantityType.quantityType(forIdentifier: .appleExerciseTime)
        case .specificWorkout: return nil
        }
    }

    /// Metric → unit mapping, mirroring the units each today-query already reads
    /// its statistic in (`fetchStepsToday`, `fetchActiveCaloriesToday`,
    /// `fetchExerciseMinutesToday`).
    private static func unit(for type: FitnessGoalType) -> HKUnit {
        switch type {
        case .steps:           return HKUnit.count()
        case .activeCalories:  return .kilocalorie()
        case .exerciseMinutes: return .minute()
        case .specificWorkout: return .count()
        }
    }

    #if DEBUG
    /// Parses the DEBUG-only override launch argument `-titheDebugDeliveredTotal
    /// <double>` (Xcode launch-argument convention: a bare flag followed by its
    /// value as the next array element). Returns nil when the flag is absent or
    /// its value does not parse as a `Double`, so `fetchTotal(for:from:to:)`'s
    /// `#if DEBUG` branch falls back to its safe default (0). A pure function so
    /// it is unit-testable without touching `ProcessInfo` or HealthKit.
    ///
    /// Wrapped in `#if DEBUG`, like its only caller above: it has no Release
    /// purpose, and the test target builds DEBUG, so the tests still see it.
    static func debugDeliveredOverride(arguments: [String]) -> Double? {
        guard let flagIndex = arguments.firstIndex(of: "-titheDebugDeliveredTotal"),
              arguments.indices.contains(flagIndex + 1) else { return nil }
        return Double(arguments[flagIndex + 1])
    }
    #endif

    // MARK: - Tithe Fulfillment Check

    /// Returns true if the user has met the calorie target for the current tithe.
    func hasFulfilledTithe(targetCalories: Double) -> Bool {
        return activeCaloriesToday >= targetCalories
    }

    /// Returns true if the user has completed at least one workout today.
    func hasCompletedWorkoutToday() -> Bool {
        workoutsCompletedToday() >= 1
    }

    /// Count of workouts logged today (any HealthKit workout ≥10 min — the
    /// duration floor keeps 30-second "workouts" from gaming the unlock).
    /// Build 24: .specificWorkout goals are target-aware counts, not binary.
    func workoutsCompletedToday() -> Int {
        let startOfDay = Calendar.current.startOfDay(for: Date())
        return workoutsThisWeek.filter { $0.date >= startOfDay && $0.duration >= 600 }.count
    }

    /// Evaluates whether the user has fulfilled a FitnessGoal based on current HealthKit data.
    /// - Returns true when the relevant metric meets or exceeds goal.target.
    func hasFulfilledFitnessGoal(_ goal: FitnessGoal) -> Bool {
        switch goal.type {
        case .steps:
            return stepsToday >= goal.target
        case .activeCalories:
            return activeCaloriesToday >= goal.target
        case .exerciseMinutes:
            return exerciseMinutesToday >= goal.target
        case .specificWorkout:
            return workoutsCompletedToday() >= Int(max(1, goal.target))
        }
    }

    // MARK: - Mock Data (DEBUG)

    /// Counts `loadMockData()` calls so repeated calls climb instead of
    /// resetting to the same frozen numbers forever. Added for task #88 (the
    /// fitness unlock screen's live progress ring) — a simulator can't
    /// produce real HealthKit motion the way a physical device does, so this
    /// fakes forward progress instead, letting a DEBUG prototype actually
    /// show a ring filling over repeated polls. The FIRST call (tickCount
    /// starts at 0) still returns the original baseline values — existing
    /// tests assert those exactly and are unaffected.
    private var mockTickCount = 0

    private func loadMockData() {
        let stepIncrement = min(mockTickCount * 400, 5500)
        let exerciseIncrement = min(mockTickCount * 3, 40)
        let calorieIncrement = min(mockTickCount * 30, 400)
        mockTickCount += 1

        self.activeCaloriesToday = 347 + Double(calorieIncrement)
        self.stepsToday = 4500 + Double(stepIncrement)
        self.exerciseMinutesToday = 22 + Double(exerciseIncrement)
        self.workoutsThisWeek = [
            WorkoutRecord(
                activityType: "Running",
                duration: 1920,
                calories: 210,
                date: Date().addingTimeInterval(-86400)
            ),
            WorkoutRecord(
                activityType: "Strength Training",
                duration: 2700,
                calories: 185,
                date: Date().addingTimeInterval(-172800)
            ),
            WorkoutRecord(
                activityType: "Yoga",
                duration: 3600,
                calories: 120,
                date: Date().addingTimeInterval(-259200)
            )
        ]
    }
}

// MARK: - Workout Record Model

struct WorkoutRecord: Identifiable {
    let id = UUID()
    let activityType: String
    let duration: TimeInterval
    let calories: Double
    let date: Date

    var formattedDuration: String {
        let minutes = Int(duration / 60)
        if minutes >= 60 {
            let hours = minutes / 60
            let remaining = minutes % 60
            return remaining > 0 ? "\(hours)h \(remaining)m" : "\(hours)h"
        }
        return "\(minutes)m"
    }

    var formattedCalories: String {
        return "\(Int(calories)) cal"
    }
}

// MARK: - HKWorkoutActivityType Display Name

extension HKWorkoutActivityType {
    var displayName: String {
        switch self {
        case .running:              return "Running"
        case .cycling:              return "Cycling"
        case .walking:              return "Walking"
        case .swimming:             return "Swimming"
        case .yoga:                 return "Yoga"
        case .functionalStrengthTraining: return "Strength Training"
        case .traditionalStrengthTraining: return "Strength Training"
        case .highIntensityIntervalTraining: return "HIIT"
        case .pilates:              return "Pilates"
        case .elliptical:           return "Elliptical"
        case .rowing:               return "Rowing"
        case .stairClimbing:        return "Stair Climbing"
        case .hiking:               return "Hiking"
        case .dance:                return "Dance"
        case .cooldown:             return "Cooldown"
        case .coreTraining:         return "Core Training"
        case .crossTraining:        return "Cross Training"
        default:                    return "Workout"
        }
    }
}
