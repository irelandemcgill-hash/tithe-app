import Foundation

/// Whether a shield that is up should stay up. Pure, and biased to keep: wrongly clearing a live
/// shield breaks the product's promise; wrongly keeping one is what the member's "End now" is for.
enum ShieldOrphanPolicy {
    enum Verdict: Equatable { case keep, clear(reason: String) }

    /// Exhaustive on purpose: a new phase must decide before it compiles.
    ///
    /// `SessionPhase.shieldsUp` (`SessionPhase.swift:140-149`) reaches the same twelve answers
    /// today. This switch states them again rather than delegating, because that property is the
    /// session engine's own (it also gates the Live Activity seam) and a future change to it
    /// must not silently change what the orphan sweep is willing to tear down. Both switches are
    /// exhaustive, so a new phase stops at both. Pinned per phase, with the justifying
    /// `file:line`, in `ShieldWayOutTests.testEveryPhaseDecidesWhetherShieldsAreLegitimatelyUp`.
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

    static func verdict(shieldsUp: Bool, phaseHoldsShields: Bool, sessionIsActiveFlag: Bool, ownerActivity: String?,
                        ownerScheduleInInterval: Bool, calendarEventInProgress: Bool) -> Verdict {
        guard shieldsUp else { return .keep }
        if phaseHoldsShields || sessionIsActiveFlag { return .keep }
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
