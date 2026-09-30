import Foundation

// MARK: - TitheAmountPolicy

/// The member's per-session amount range — floor $10 ("sends the right
/// message", Decision #16, 2026-07-15), cap $200 (founder ruling F2a,
/// re-ruled 2026-08-13). Both are product rules enforced at the choose
/// surface and on load.
///
/// NO SERVER SURFACE ENFORCES A CEILING TODAY. The prior comment here claimed
/// the backend enforced the same cap independently via `MAX_TRANSFER_AMOUNT`
/// in backend/functions/index.js. That symbol was deleted with the whole
/// Dwolla integration on 2026-08-06 (`7c93a00`), and no callable accepts an
/// amount as a parameter. Precisely: exactly ONE server surface reads an
/// amount at all — `onConsequenceRecord` (backend/functions/index.js:694-718),
/// a Firestore trigger that validates only POSITIVITY (`> 0`, no upper bound)
/// on a client-written value and feeds the community aggregate
/// `totalRedirectedAllTime`. It gates no money and refuses no stake.
///
/// So this cap is client-side only, and the drift in the comment it replaced
/// is what produced F2a's false premise — which is why this one states the
/// narrow truth rather than a comfortable absolute. The $200 ceiling lands
/// server-side as a requirement of the verified self-transfer rail plan (D1,
/// Decisions #23-#27); until that rail ships there is nothing to mirror.
enum TitheAmountPolicy {
    static let floor: Double = 10
    static let cap: Double = 200

    /// The one clamp for a member CHOOSING an amount: the onboarding dial's
    /// VoiceOver adjust, `OnboardingStore`'s save/load, and the schedule
    /// editor's typed field. The range lives in exactly one place, so the
    /// schedule editor's old `min(max(v, 1), 100)` literal — which is how a
    /// policy change could leave one surface silently truncating — cannot
    /// recur.
    ///
    /// It is deliberately NOT universal: `ScheduleEditorView`'s PREFILL path
    /// clamps the cap only, because raising the floor must not rewrite a stake
    /// a member stored under an older policy. See `clampPrefilledAmount`.
    static func clamp(_ amount: Double) -> Double {
        min(cap, max(floor, amount))
    }
}

// MARK: - FitnessGoalPolicy

/// Fitness earn-back goal ranges — founder ruling 2026-07-20: steps
/// 8,000–30,000, active minutes 30–180. Clamped both directions on save
/// AND load (TitheAmountPolicy pattern) so legacy stored goals ride into
/// range. The calories benchmark is untouched by this ruling.
enum FitnessGoalPolicy {
    static let stepsFloor = 8_000
    static let stepsCap = 30_000
    static let minutesFloor = 30
    static let minutesCap = 180
    // Build 24 (fitness editor) — recommended defaults, founder may veto:
    static let caloriesFloor = 100
    static let caloriesCap = 1_500
    static let workoutsFloor = 1
    static let workoutsCap = 5

    // MARK: - Per-unit range/step/default (Task 10, OB-2)
    //
    // Canonical single-select fitness config table — the counterpart to the
    // per-unit `switch` that already exists three times over
    // (`SessionSetupView.sliderModel(for:)`/`.fitnessUnitNoun`,
    // `Screen6_Redirect`'s private stepRange table). This is a NEW, fourth
    // canonical location, added here (alongside the floor/cap constants it
    // reads) rather than by touching those three existing call sites —
    // consolidating them is a pre-existing DRY opportunity out of this
    // task's scope (task-10-recon.md §4/§8), not something this addition
    // fixes. `Screen11_FitnessConfig`'s fitTarget step is this table's one
    // consumer.
    //
    // The design bundle's fitTarget node shows an ILLUSTRATIVE "500-5,000"
    // example for steps — that is the prototype mockup's placeholder dial,
    // not a policy instruction. This table stays on the founder-ruled band
    // above (steps 8,000-30,000, 2026-07-20) rather than the mockup number;
    // flagged in task-10-report.md rather than silently decided either way.
    static func range(for unit: FitnessGoalType) -> ClosedRange<Double> {
        switch unit {
        case .steps:           return Double(stepsFloor)...Double(stepsCap)
        case .activeCalories:  return Double(caloriesFloor)...Double(caloriesCap)
        case .exerciseMinutes: return Double(minutesFloor)...Double(minutesCap)
        case .specificWorkout: return Double(workoutsFloor)...Double(workoutsCap)
        }
    }

    /// Dial increment per unit — mirrors `Screen6_Redirect`'s existing
    /// per-metric step table (500 / 50 / 5 / 1) so the two fitness-goal
    /// dials in the app (onboarding, Settings editor) feel the same.
    static func step(for unit: FitnessGoalType) -> Double {
        switch unit {
        case .steps:           return 500
        case .activeCalories:  return 50
        case .exerciseMinutes: return 5
        case .specificWorkout: return 1
        }
    }

    /// The dial's starting value when a member first lands on fitTarget for
    /// a given unit with no prior benchmark saved for it — the range floor,
    /// the same "start conservative, let the member raise it" posture the
    /// original single-goal Screen11 used (`steps = 5000` was its own
    /// floor-adjacent starting point before this table existed).
    static func defaultTarget(for unit: FitnessGoalType) -> Double {
        range(for: unit).lowerBound
    }
}

// MARK: - MonthlyStandardPolicy

/// The member's own monthly reclaimed-hours bar — founder ruling R7
/// (2026-08-12). Clamped on save AND load, the `TitheAmountPolicy` /
/// `FitnessGoalPolicy` pattern, so no surface can render a standard outside
/// the band even if a future write path slips past the dial.
///
/// The bounds exist to exclude exactly two dishonest ends, and nothing else.
/// They are not a judgement about whether a member's bar is worthy — spec §2.2
/// forbids the product having an opinion about the person — so the band is as
/// wide as arithmetic allows:
///
/// **Floor, 1 hour.** Zero is the real hazard. The module divides reclaimed
/// time by the standard to produce its progress fraction and subtracts to
/// produce "18h remaining"; at zero the fraction is undefined and the member
/// is at 100% of nothing before the month begins. That is the fabricated
/// 60-hour bar's arithmetic wearing the opposite sign. One hour is the
/// smallest bar that is still a bar. A member who wants a modest standard is
/// entitled to one.
///
/// **Cap, 300 hours.** A calendar month holds 720 to 744 hours, of which
/// roughly 500 are waking. 300 hours is ten hours of shielded session every
/// single day of a thirty-day month — already the outer edge of reachable.
/// Past it the progress bar is a guaranteed shortfall and "412h remaining" is
/// a number the member can never move, which is a different way of putting an
/// untrue figure on the Home screen.
///
/// Whole hours only. The two rendered figures are whole-hour counts
/// ("42 / 60 hours", "18h remaining"), so a stored 60.5 would be a precision
/// the surface cannot show and the member cannot check.
enum MonthlyStandardPolicy {
    static let floorHours: Double = 1
    static let capHours: Double = 300

    /// The adjuster's increment at a given value. Same idea as
    /// `FitnessGoalPolicy`'s per-metric step (500 for steps, 5 for minutes,
    /// 1 for workouts) one level in: the step matches the scale of the number.
    /// A member picking three hours gets hour resolution; a member picking
    /// sixty is not asked for sixty taps.
    static func step(at hours: Int) -> Int { hours < 24 ? 1 : 5 }

    /// One step up, clamped to the cap. Pure, so the dial's arithmetic is
    /// testable without a view.
    static func increment(_ hours: Int) -> Int {
        min(Int(capHours), hours + step(at: hours))
    }

    /// One step down, clamped to the floor. The step is measured just BELOW
    /// the current value so the lattice is symmetric: 24 steps down to 23
    /// (hour resolution under 24), 29 steps down to 24.
    static func decrement(_ hours: Int) -> Int {
        max(Int(floorHours), hours - step(at: hours - 1))
    }

    /// Where the editor's dial starts for a member who has never set a
    /// standard. This is an EDITOR STARTING POSITION, never a stored or read
    /// default: nothing persists until the member taps Save, and
    /// `loadMonthlyStandardHours()` returns nil for an absent key regardless
    /// of this value. Do not read it anywhere outside the editor.
    /// BOTH adjust buttons enter the range at this value — minus included, so
    /// a first tap on minus lands the dial at 20 rather than below it — which
    /// is harmless for the same reason: nothing persists without Save.
    static let editorStartHours = 20
}

// MARK: - OnboardingStore

/// Persists extension-relevant onboarding state to the App Group shared container.
/// Accessible from the main app. Extensions read raw values via AppGroup.Keys directly.
///
/// Follows the same save/load/clear shape as LinkedAccountStore.
struct OnboardingStore {

    // MARK: - isOnboardingComplete

    func saveIsOnboardingComplete(_ value: Bool) {
        AppGroup.defaults.set(value, forKey: AppGroup.Keys.isOnboardingComplete)
    }

    func loadIsOnboardingComplete() -> Bool {
        AppGroup.defaults.bool(forKey: AppGroup.Keys.isOnboardingComplete)
    }

    // MARK: - selectedMethod

    func saveSelectedMethod(_ method: TitheMethod?) {
        if let method {
            AppGroup.defaults.set(method.rawValue, forKey: AppGroup.Keys.selectedMethod)
        } else {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod)
        }
    }

    func loadSelectedMethod() -> TitheMethod? {
        guard let raw = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod) else { return nil }
        return TitheMethod(rawValue: raw)
    }

    // MARK: - titheAmount

    /// Clamped to policy range on write AND read (build-16 sweep, security
    /// P1): the pair guarantees no surface can display or dispatch an
    /// out-of-range amount even if a future write path slips past the dial.
    func saveTitheAmount(_ amount: Double) {
        AppGroup.defaults.set(TitheAmountPolicy.clamp(amount), forKey: AppGroup.Keys.titheAmount)
    }

    /// Returns nil if never set — callers should supply
    /// `TitheAmountPolicy.floor` as the default. Stored out-of-range values
    /// clamp on read: Decision #16 raised the floor $1 → $10 after installs
    /// existed with lower saved amounts. The cap guard mirrors nothing on the
    /// server (see `TitheAmountPolicy` — there is no server ceiling today);
    /// it is the client's own last line before an amount reaches a surface.
    func loadTitheAmount() -> Double? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.titheAmount) != nil else { return nil }
        let stored = AppGroup.defaults.double(forKey: AppGroup.Keys.titheAmount)
        return TitheAmountPolicy.clamp(stored)
    }

    // MARK: - stepsBenchmark

    func saveStepsBenchmark(_ steps: Int) {
        let clamped = min(FitnessGoalPolicy.stepsCap, max(FitnessGoalPolicy.stepsFloor, steps))
        AppGroup.defaults.set(clamped, forKey: AppGroup.Keys.stepsBenchmark)
    }

    /// Returns nil if never set — callers should supply a default (the policy
    /// floor). Stored values clamp into policy range on the way out too, so
    /// legacy goals saved under the old 2,000–15,000 range ride up.
    func loadStepsBenchmark() -> Int? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.stepsBenchmark) != nil else { return nil }
        let stored = AppGroup.defaults.integer(forKey: AppGroup.Keys.stepsBenchmark)
        return min(FitnessGoalPolicy.stepsCap, max(FitnessGoalPolicy.stepsFloor, stored))
    }

    // MARK: - caloriesBenchmark

    func saveCaloriesBenchmark(_ calories: Int) {
        AppGroup.defaults.set(calories, forKey: AppGroup.Keys.caloriesBenchmark)
    }

    /// Returns nil if never set — callers should supply a default (e.g. 200).
    func loadCaloriesBenchmark() -> Int? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.caloriesBenchmark) != nil else { return nil }
        return AppGroup.defaults.integer(forKey: AppGroup.Keys.caloriesBenchmark)
    }

    // MARK: - activeMinutesBenchmark (optional secondary fitness goal)

    func saveActiveMinutesBenchmark(_ minutes: Int) {
        let clamped = min(FitnessGoalPolicy.minutesCap, max(FitnessGoalPolicy.minutesFloor, minutes))
        AppGroup.defaults.set(clamped, forKey: AppGroup.Keys.activeMinutesBenchmark)
    }

    /// Returns nil if never set — callers should supply a default (the policy
    /// floor). Clamps stored values into policy range on load (legacy 10–90).
    func loadActiveMinutesBenchmark() -> Int? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.activeMinutesBenchmark) != nil else { return nil }
        let stored = AppGroup.defaults.integer(forKey: AppGroup.Keys.activeMinutesBenchmark)
        return min(FitnessGoalPolicy.minutesCap, max(FitnessGoalPolicy.minutesFloor, stored))
    }

    /// Build 24 — member-selectable primary metric. Unknown/absent → .steps.
    func savePrimaryGoalType(_ type: FitnessGoalType) {
        AppGroup.defaults.set(type.rawValue, forKey: AppGroup.Keys.fitnessPrimaryType)
    }

    func loadPrimaryGoalType() -> FitnessGoalType {
        FitnessGoalType(rawValue: AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessPrimaryType) ?? "") ?? .steps
    }

    func saveWorkoutsBenchmark(_ workouts: Int) {
        AppGroup.defaults.set(min(max(workouts, FitnessGoalPolicy.workoutsFloor), FitnessGoalPolicy.workoutsCap),
                              forKey: AppGroup.Keys.workoutsBenchmark)
    }

    func loadWorkoutsBenchmark() -> Int? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.workoutsBenchmark) != nil else { return nil }
        return min(max(AppGroup.defaults.integer(forKey: AppGroup.Keys.workoutsBenchmark),
                       FitnessGoalPolicy.workoutsFloor), FitnessGoalPolicy.workoutsCap)
    }

    func saveActiveMinutesEnabled(_ enabled: Bool) {
        AppGroup.defaults.set(enabled, forKey: AppGroup.Keys.activeMinutesEnabled)
    }

    /// Defaults to false (off) when never set.
    func loadActiveMinutesEnabled() -> Bool {
        AppGroup.defaults.bool(forKey: AppGroup.Keys.activeMinutesEnabled)
    }

    // MARK: - Single-unit fitness goal write path (Task 10, OB-2)

    /// THE one write path for the new `fitGoal`/`fitTarget` onboarding
    /// screens (`Screen11_FitnessConfig`). Writes the chosen unit as the
    /// primary type, writes the target into THAT unit's own benchmark key
    /// (steps/calories/minutes/workouts — never a mismatched key), and
    /// explicitly sets `activeMinutesEnabled = false`.
    ///
    /// That last write is deliberate, not incidental: OB-2 retires the
    /// steps+minutes compound model from onboarding going forward (spec §2,
    /// "supersedes the shipped compound steps+active-minutes model"). Every
    /// write through this function is therefore single-unit by construction
    /// — it is impossible for a member who goes through the new onboarding
    /// screens to land with a live secondary goal. `activeMinutesBenchmark`
    /// itself is left alone (untouched, not cleared) when the chosen unit
    /// is exerciseMinutes, since in that case it IS the benchmark being
    /// written by the switch below — clearing it after would erase the
    /// value this same call just saved.
    ///
    /// The compound-secondary capability is NOT deleted from the app by
    /// this function — `SessionSetupView`/`Screen6_Redirect` (the in-app
    /// Settings fitness editor) may still explicitly opt a member into a
    /// secondary goal after onboarding; that is a distinct, still-supported
    /// path this function does not touch (task-10-recon.md §6, R1).
    func saveSingleUnitFitnessGoal(type: FitnessGoalType, target: Int) {
        savePrimaryGoalType(type)
        switch type {
        case .steps:           saveStepsBenchmark(target)
        case .activeCalories:  saveCaloriesBenchmark(target)
        case .exerciseMinutes: saveActiveMinutesBenchmark(target)
        case .specificWorkout: saveWorkoutsBenchmark(target)
        }
        saveActiveMinutesEnabled(false)
    }

    // MARK: - destinationType

    func saveDestinationType(_ type: DestinationType) {
        AppGroup.defaults.set(type.rawValue, forKey: AppGroup.Keys.destinationType)
    }

    /// Returns nil if never set — callers should supply a default (e.g. .savings).
    func loadDestinationType() -> DestinationType? {
        guard let raw = AppGroup.defaults.string(forKey: AppGroup.Keys.destinationType) else { return nil }
        return DestinationType(rawValue: raw)
    }

    // MARK: - destinationName (STAGED — C2, no live wiring)

    /// The member's own name for where the money goes ("the house").
    /// Behavioral grounding (CONSUMER-BEHAVIOR.md): labeled earmarking
    /// measurably hardens the mental account — the strongest sting-preserver
    /// available within brand law for the me-to-me consequence. Stored
    /// sanitized; nil/empty writes clear the key.
    func saveDestinationName(_ name: String?) {
        if let cleaned = DestinationNaming.sanitize(name) {
            AppGroup.defaults.set(cleaned, forKey: AppGroup.Keys.destinationName)
        } else {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.destinationName)
        }
    }

    /// Returns nil if the member never named the destination.
    func loadDestinationName() -> String? {
        AppGroup.defaults.string(forKey: AppGroup.Keys.destinationName)
    }

    // MARK: - monthlyStandardHours (founder ruling R7)

    /// Saves the member's monthly reclaimed-hours bar, rounded to whole hours
    /// and clamped into `MonthlyStandardPolicy`'s band.
    ///
    /// Passing nil CLEARS the key, which is what "remove my standard" means:
    /// the member returns to unset, and the Home module returns to absent.
    /// Clearing is a first-class outcome here, not an error path — a member
    /// who no longer wants a bar must be able to have no bar, rather than the
    /// smallest one the dial can express.
    func saveMonthlyStandardHours(_ hours: Double?) {
        guard let hours else {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.monthlyStandardHours)
            return
        }
        let clamped = min(MonthlyStandardPolicy.capHours,
                          max(MonthlyStandardPolicy.floorHours, hours.rounded()))
        AppGroup.defaults.set(clamped, forKey: AppGroup.Keys.monthlyStandardHours)
    }

    /// Returns nil when the member has never set a standard. There is NO
    /// caller-supplied default for this one, unlike every load above it: the
    /// absence is the product behaviour, not a gap for a caller to fill.
    ///
    /// The `object(forKey:)` guard is load-bearing rather than stylistic.
    /// `double(forKey:)` returns 0 for an absent key, and a 0-hour standard
    /// puts every member permanently at 100% of a bar nobody set — the
    /// fabricated 60-hour progress bar this feature exists to replace,
    /// reintroduced by a silent zero.
    func loadMonthlyStandardHours() -> Double? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.monthlyStandardHours) != nil else { return nil }
        let stored = AppGroup.defaults.double(forKey: AppGroup.Keys.monthlyStandardHours)
        return min(MonthlyStandardPolicy.capHours,
                   max(MonthlyStandardPolicy.floorHours, stored.rounded()))
    }

    // MARK: - clear

    /// Removes all onboarding fields from the App Group container.
    func clear() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.isOnboardingComplete)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.titheAmount)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.stepsBenchmark)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.caloriesBenchmark)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeMinutesBenchmark)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeMinutesEnabled)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.destinationType)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.destinationName)
        // MEMBER DATA — deletion inventory, task #42 (Delete Account blast
        // radius). The monthly standard is a figure the member typed; it goes
        // out with the account. The live deletion path is
        // `OnboardingState.reset()`, which removes the same key via
        // `saveMonthlyStandardHours(nil)`; both must stay listed.
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.monthlyStandardHours)

        // MEMBER DATA — deletion inventory, task #42 (Delete Account blast
        // radius). The saved algorithm audit (founder ruling G2). THIS
        // METHOD HAS ZERO PRODUCTION CALLERS — the live deletion path is
        // `OnboardingState.reset()`, which purges the same data via
        // `AuditResultStore().clear()`. Kept here anyway so this store's own
        // inventory stays complete for its own test suite (this file's
        // setUp/tearDown rely on `clear()` leaving a genuinely clean suite).
        AuditResultStore().clear()

        // MEMBER DATA — deletion inventory, task #42 (Delete Account blast
        // radius). Clarity Slice 1: the member's standing intention and the
        // record of what happened to their committed windows. THIS METHOD HAS
        // ZERO PRODUCTION CALLERS — the live deletion path is
        // `OnboardingState.reset()`, which purges the same data via
        // `IntentionStore().clear()` and `ScheduledOccurrenceStore().clear()`.
        // Kept here anyway so this store's own inventory stays complete for
        // its own test suite.
        IntentionStore().clear()
        ScheduledOccurrenceStore().clear()
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.clarityOccurrenceWatermark)
    }
}

// MARK: - FitnessGoalMigration (Task 10, OB-2 — controller ruling R-T10-1)

/// Force-migrates the fitness GOAL-CONFIG record (the App Group scalar keys
/// `OnboardingStore` owns) for a member who onboarded under the retired
/// steps+minutes compound model, before this task's single-unit rebuild
/// existed. Existing steps+minutes members map to steps primary; the
/// minutes-as-secondary shape is retired. This is the "ledger note":
/// task-10-report.md documents this migration as the record of what
/// happened to those members' config, per controller ruling R-T10-1 — no
/// persisted ledger field is written, only this report.
///
/// HARD BOUNDARY (R-T10-1, verbatim): this migrates goal CONFIG only. It
/// never touches `ConsequenceStore`, any `ConsequenceRecord` (open or
/// settled), `FitnessConsequenceService.handleGoalMet`/`handleExpired`, or
/// `SessionService.chooseFitnessEarnBack`. An in-flight obligation (a
/// member mid-carry-forward, or a session currently polling under
/// `FitnessConsequenceService.startGoalPolling`) settles under its
/// original terms — that goal was already captured by VALUE into
/// `FitnessConsequenceService.fitnessState`/`FitnessConsequenceService
/// .startGoalPolling`'s `goal` parameter before this migration could ever
/// run again, and nothing in this migration reaches backward to rewrite
/// it. Only a FUTURE call to `CompoundFitnessGoal.fromOnboarding(_:)` —
/// i.e. a session that has not yet started — reads the migrated goal.
enum FitnessGoalMigration {

    /// A "legacy compound record" is identified by the ABSENCE of
    /// `fitnessPrimaryType` (a key that did not exist before Build 24's
    /// member-selectable primary metric, and that the OLD
    /// `Screen11_FitnessConfig` never wrote) combined with
    /// `activeMinutesEnabled == true` (the old screen's compound-secondary
    /// toggle). A legacy member who never enabled the secondary is already
    /// correctly read as steps-primary, no-secondary by
    /// `OnboardingStore.loadPrimaryGoalType()`'s own absent-key default —
    /// nothing to migrate, so this function is a no-op for them.
    ///
    /// A member who already has `fitnessPrimaryType` set (Build 24 onward,
    /// or already migrated) is NEVER touched here even if
    /// `activeMinutesEnabled == true` for them — that is the distinct,
    /// still-supported "explicitly opted into a secondary via the Settings
    /// editor" case (task-10-recon.md §6, R1), not a legacy record.
    ///
    /// Idempotent: the first call writes `fitnessPrimaryType`, so the
    /// legacy signature no longer matches on any subsequent call — safe to
    /// call from every `CompoundFitnessGoal.fromOnboarding(_:)` invocation.
    static func migrateLegacyCompoundGoalIfNeeded(_ defaults: UserDefaults = AppGroup.defaults) {
        let hasPrimaryType = defaults.object(forKey: AppGroup.Keys.fitnessPrimaryType) != nil
        let minutesEnabled = defaults.bool(forKey: AppGroup.Keys.activeMinutesEnabled)
        guard !hasPrimaryType, minutesEnabled else { return }

        defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessPrimaryType)
        defaults.set(false, forKey: AppGroup.Keys.activeMinutesEnabled)
    }
}

// MARK: - DestinationNaming (STAGED layer — C2)

/// Pure sanitation + display composition for the member-named savings
/// destination. STAGED: no live surface consumes this yet (no greenlight
/// note in .planning as of 2026-07-06 — see NORTH-STAR-SYNTHESIS §4).
/// When wired, the fork, the Live Activity, and settlement copy compose
/// their consequence lines through `consequenceLine` so the member's own
/// words appear everywhere the stake is spoken.
enum DestinationNaming {

    /// Trim + collapse inner whitespace runs + hard cap. 24 characters keeps
    /// the possessive line renderable at the fork's display size (the fork's
    /// amount line is the most important line in the app; a name that wraps
    /// it is a name that broke it).
    static let maxLength = 24

    static func sanitize(_ raw: String?) -> String? {
        guard let raw else { return nil }
        let collapsed = raw
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        guard !collapsed.isEmpty else { return nil }
        return String(collapsed.prefix(maxLength))
    }

    /// "$5 to the house if you break early" — the Dashboard's shipped
    /// consequence wording with the member's words in place of the generic
    /// label. Falls back to the exact shipped line when no name is set, so
    /// wiring this in changes nothing for members who never name.
    static func consequenceLine(amount: Int, fallbackLabel: String, customName: String?) -> String {
        let destination = sanitize(customName) ?? fallbackLabel
        return "$\(amount) to \(destination) if you break early"
    }

    /// Step 2 rulings, 2026-09-29 (addendum 36): "Every destination string uses the account name
    /// on record … Philanthropy uses the cause name. When no account name is on record, use
    /// 'your financial future'. Never hard-code 'Future' or 'your savings'." Order per D6.
    static let noAccountFallback = "your financial future"

    /// Step 3 (controller ruling, 2026-09-30, on the b1 report's concern 1): a `.cause` record
    /// with no cause name on record reads "your cause", the string the shipped Home
    /// (`HomeView.obligationNote`) and the B4 gift arm already use, never the money fallback.
    static let noCauseFallback = "your cause"

    /// The one source of every destination string on Home and in the B4 sheet. D6 (taken as
    /// recommended, addendum 37): the linked Plaid destination account's name first, then the
    /// member's own name for the destination, then `noAccountFallback`. A `.cause` record reads
    /// the cause name and never an account's, else `noCauseFallback`. Every input goes through `sanitize`, so a blank
    /// name is no name and a long one is capped at `maxLength`.
    static func destination(method: TitheMethod?, causeName: String?,
                            linkedAccountName: String?, memberName: String?) -> String {
        if method == .cause { return sanitize(causeName) ?? noCauseFallback }
        return sanitize(linkedAccountName) ?? sanitize(memberName) ?? noAccountFallback
    }
}
