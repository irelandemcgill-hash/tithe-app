import Foundation

/// Whether a shield that is up should stay up. Pure, and biased to keep: wrongly clearing a live
/// shield breaks the product's promise; wrongly keeping one is what the member's "End now" is for.
enum ShieldOrphanPolicy {
    enum Verdict: Equatable { case keep, clear(reason: String) }

    /// Exhaustive on purpose: a new phase must decide before it compiles.
    ///
    /// `SessionPhase.shieldsUp` (`SessionPhase.swift:140-149`) reaches the same twelve answers
    /// today. This switch states them again rather than delegating — and the reason is NOT that
    /// the property gates anything: it has ZERO production callers, and the Live Activity seam
    /// its own doc names gates on `carriesLiveActivity` instead (`SessionService.swift:1869`).
    /// *(Corrected 2026-09-18 under ruling R-SH5; the prior sentence claimed the Live Activity
    /// seam, which is false.)* The reason is the other way round: precisely because nothing in
    /// production depends on that property, a change to it would go unnoticed — and the orphan
    /// sweep's teardown decision is the most dangerous act in this lane to leave hanging on
    /// something nobody would notice changing. Both switches are exhaustive, so a new phase stops
    /// at both, and the two are asserted EQUAL case for case in
    /// `ShieldWayOutTests.testThePolicyAndTheEnginesOwnPropertyStillAgreeOnEveryPhase`, so any
    /// divergence is a decision someone takes rather than a drift. Pinned per phase, with the
    /// justifying `file:line`, in `…testEveryPhaseDecidesWhetherShieldsAreLegitimatelyUp`.
    static func phaseHoldsShields(_ phase: SessionPhase) -> Bool {
        switch phase {
        // Shields are legitimately up.
        case .active(_):
            return true
        case .earlyExitUnlock:
            return true
        case .earlyExitPending:
            return true
        case .earlyExitConfirm:
            return true
        case .fitnessConsequenceActive(_):
            return true
        // Shields are already down, or were never raised.
        case .idle:
            return false
        case .setup:
            return false
        case .earlyExit:
            return false
        case .fitnessExitDecision:
            return false
        case .completed:
            return false
        case .fitnessConsequenceCompleted:
            return false
        case .fitnessConsequenceExpired:
            return false
        }
    }

    /// THE one rule for whether ANY shield may be torn down, whatever the caller's other reasons
    /// (ruling R-SH8). Both questions must answer no:
    ///
    /// - `sessionIsActiveFlag` — `tithe.session.isActive`, the engine's own flag. It survives the
    ///   process, so a cold launch reads it TRUE with the phase still `.idle` until
    ///   `SessionService.reconcile()` has run.
    /// - `phaseHoldsShields` — the phase. The flag is not enough on its own: the Fitness earn-back
    ///   lock holds shields with the flag FALSE (`SessionService.swift:525` then `:1431`).
    ///
    /// It exists as one function because it previously existed as two spellings — this and the
    /// first branch of `verdict` below — and two spellings of a rule this dangerous is one edit
    /// away from being two rules. `ScheduleService.unregister` and `ForeignShieldService` both
    /// call it, and a mutant (`s3-maylift-or`) holds the `&&`.
    static func mayLift(sessionIsActiveFlag: Bool, phaseHoldsShields: Bool) -> Bool {
        !sessionIsActiveFlag && !phaseHoldsShields
    }

    static func verdict(shieldsUp: Bool, phaseHoldsShields: Bool, sessionIsActiveFlag: Bool, ownerActivity: String?,
                        ownerScheduleInInterval: Bool, calendarEventInProgress: Bool) -> Verdict {
        guard shieldsUp else { return .keep }
        if !mayLift(sessionIsActiveFlag: sessionIsActiveFlag, phaseHoldsShields: phaseHoldsShields) { return .keep }
        guard let owner = ownerActivity else { return .clear(reason: "no owner, no live session") }
        if owner.hasPrefix(AppGroup.Keys.schedulePrefix) {
            return ownerScheduleInInterval ? .keep : .clear(reason: "schedule owner outside its interval")
        }
        if owner.hasPrefix(CalendarService.startActivityPrefix) {
            return calendarEventInProgress ? .keep : .clear(reason: "calendar owner with no event in progress")
        }
        return .clear(reason: "session-owned shield with no live session")
    }
}
