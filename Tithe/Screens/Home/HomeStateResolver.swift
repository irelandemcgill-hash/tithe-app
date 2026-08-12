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
}

/// ENGINE GATE — the self-transfer engine (the real data behind §8.8
/// outstanding action, §8.9 transfer pending, §8.10 transfer settled) is
/// not built. Until it lands, the three transfer inputs are these
/// CONSTANTS, false, and production wiring (HomeView, Task B3) reads them
/// from here and nowhere else. The states exist and are table-tested via
/// the resolver; they are honestly UNREACHABLE in production today. This
/// is absence, not fabrication — do not replace a constant with a store
/// read until the engine actually computes the value.
enum TransferEngineGate {
    /// Member must complete a transfer (§8.8). False constant until the engine lands.
    static let pendingTransferAction = false
    /// Attested, awaiting verification (§8.9). False constant until the engine lands.
    static let transferPending = false
    /// Newly verified (§8.10). False constant until the engine lands.
    static let transferSettled = false
}

struct HomeInputs {
    var shieldFailure = false
    var pendingTransferAction = false   // member must complete a transfer (§8.8)
    var sessionActive = false
    var startingSoonMinutes: Int? = nil
    var justReclaimed = false
    var transferPending = false          // attested, awaiting verification (§8.9)
    var transferSettled = false          // newly verified (§8.10)
    var upcomingSession: UpcomingStub? = nil
    var fitnessStanding: FitnessStandingKind = .none
    var ledgerUnreadable = false
    var noHistory = false
}

enum HomeStateResolver {
    static func resolve(_ i: HomeInputs) -> HomeState {
        if i.shieldFailure { return .shieldFailure }          // 1
        if i.pendingTransferAction { return .outstandingAction } // 2
        if i.sessionActive { return .active }                 // 3
        if i.startingSoonMinutes != nil { return .startingSoon } // 4
        if i.justReclaimed { return .reclaimed }              // 5
        if i.transferPending { return .transferPending }      // 6a
        if i.transferSettled { return .transferSettled }      // 6b
        if i.upcomingSession != nil { return .upcoming }      // 7
        if i.ledgerUnreadable { return .unreadable }          // record trouble
        if i.noHistory { return .empty }                      // record empty
        return .idle                                          // 8
    }
}
