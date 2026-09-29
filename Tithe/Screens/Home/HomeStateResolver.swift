import Foundation

/// The §8.21 precedence, as one function. Every Home render starts here.
/// Ten states = the comp's homeState enum; the ORDER below is the ruling.
enum HomeState: Equatable {
    case shieldFailure, outstandingAction, active, startingSoon,
         reclaimed, transferPending, transferSettled, upcoming, idle,
         empty, unreadable
}

/// Presence-only stand-in for the next relevant scheduled session. The
/// resolver cares that one exists (§8.21 rank 7); B3's wiring maps the
/// schedule service's session into it and grows the fields the upcoming
/// card actually renders.
struct UpcomingStub: Equatable {
    static let stub = UpcomingStub()
}

/// Carried fitness standing is a SECTION of the page, not a page state
/// (§8.21: it "should appear high on the page whenever active, but should
/// not displace a more urgent critical system failure"). The resolver
/// receives it so the seam is complete, and deliberately ignores it.
enum FitnessStandingKind: Equatable {
    case none, carried, settled
    /// Day-10 escalation (spec §3 L-tier). The resolver still IGNORES this by
    /// design (§8.21 — standing is a section, not a page state); only HomeView's
    /// rendering layer reads it to choose between HomeStandingCard's carried and
    /// alert presentations.
    case alert
}

// The engine landed (Slice 4): TransferEngineGate's three false constants
// are gone, replaced by the one derived value ObligationSurface.resolve
// computes from the store. Absence became presence the honest way — the
// constants' own comment demanded exactly this replacement.

struct HomeInputs {
    var shieldFailure = false
    var obligation: ObligationSurface = .none   // §8.8–§8.10, the real lifecycle (Slice 5)
    var sessionActive = false
    var startingSoonMinutes: Int? = nil
    var justReclaimed = false
    var upcomingSession: UpcomingStub? = nil
    var fitnessStanding: FitnessStandingKind = .none
    var ledgerUnreadable = false
    var noHistory = false
}

enum HomeStateResolver {
    static func resolve(_ i: HomeInputs) -> HomeState {
        if i.shieldFailure { return .shieldFailure }          // 1
        // 2 — but a gating obligation never displaces the RUNNING session:
        // it gates the NEXT one, and foreground maintenance can lapse a
        // window mid-session. The End-early control must survive (Slice 5).
        switch i.obligation {
        case .outstanding, .lapsed:
            if !i.sessionActive { return .outstandingAction }
        case .pending, .settledRecede, .none:
            break
        }
        if i.sessionActive { return .active }                 // 3
        if i.startingSoonMinutes != nil { return .startingSoon } // 4
        if i.justReclaimed { return .reclaimed }              // 5
        if case .pending = i.obligation { return .transferPending }      // 6a
        // Findings H9: unreadable outranks settled and upcoming; pending stays above it
        if i.ledgerUnreadable { return .unreadable }          // record trouble
        if case .settledRecede = i.obligation { return .transferSettled } // 6b
        if i.upcomingSession != nil { return .upcoming }      // 7
        if i.noHistory { return .empty }                      // record empty
        return .idle                                          // 8
    }
}
