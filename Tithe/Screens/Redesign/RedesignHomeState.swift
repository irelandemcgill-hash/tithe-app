import Foundation

// MARK: - RedesignHomeState
//
// Redesign Phase 5 (`_claude_code/screens/05-home.md` precedence line,
// `_claude_code/04-STATE-MODEL.md §3`). A pure, renderer-independent mirror of
// the SHIPPED `HomeStateResolver` (`Tithe/Screens/Home/HomeStateResolver.swift`)
// — same precedence order, same tie rule — built fresh under a `Redesign`-
// prefixed name so this router-only visual phase never touches the shipped
// resolver or the shipped `HomeView` (BOUNDARY, matching every prior phase's
// screen files: `05-home.md` itself says "HomeStateResolver and the shipped
// HomeView are untouched"). This is the type the founder's Phase 5 hard stop
// is meant to see: the whole Home logic, as one function, pinned by a table
// test over every one of the 11 screen states plus the tie cases.
//
// PRECEDENCE (`05-home.md`, top wins):
//   shieldFailure > actionOutstanding > sessionActive > startingSoon >
//   justReclaimed > transferStatus (pending|settled) > upcomingRelevant >
//   idle          (+ empty, unreadable)
//
// Carried Fitness standing (`obDayTen`) is NOT a 12th precedence rank. Per
// `05-home.md` §2b — "`obDayTen` — Day-10 alert: `homeIdle` plus the butter
// carried-alert card (`fitnessStanding: alert`)" — it is the `idle` state's
// own record sheet with one added card, matching the shipped resolver's own
// `FitnessStandingKind`: "a SECTION of the page, not a page state... the
// resolver receives it and deliberately ignores it." `obDayTen` earns its
// own `DebugScreenRouter.ScreenNode` case purely so the fixture can show the
// idle+alert combination directly — it resolves to `.idle` here, same as
// `homeIdle`, distinguished only by `RedesignHomeInputs.fitnessStanding`.
enum RedesignHomeState: Equatable {
    case shieldFailure          // 1 — highest; outranks a carried obligation
    case actionOutstanding      // 2 — outstanding/lapsed member action
    case sessionActive          // 3 — variant: habits bound -> homeActiveBound
    case startingSoon           // 4
    case justReclaimed          // 5
    case transferPending        // 6a
    case transferSettled        // 6b
    case upcomingRelevant       // 7
    case idle                   // 8 — default entry
    case empty                  // nothing has happened yet — NOT unreadable
    case unreadable             // a data read threw or returned unknown — NOT empty
}

/// Obligation lifecycle (`04-STATE-MODEL.md §2`). `.outstanding`/`.lapsed`
/// gate the home state (rank 2); `.pending`/`.settled` render at rank 6 only
/// once nothing higher-ranked pre-empts them. `.pending` and `.settled` are
/// never merged into one figure or one cell — kept as distinct cases here for
/// exactly that reason, mirroring the shipped `ObligationSurface`'s own split.
enum RedesignObligation: Equatable {
    case none, outstanding, lapsed, pending, settled
}

/// Carried Fitness standing — a record-sheet SECTION, not a resolver branch.
/// `.alert` is the ten-day butter-card state (`obDayTen`); see the type's own
/// doc comment above for why this never changes which top-level state wins.
enum RedesignFitnessStanding: Equatable {
    case none, carried, alert, settled
}

struct RedesignHomeInputs: Equatable {
    var shieldFailure = false
    var obligation: RedesignObligation = .none
    var sessionActive = false
    var startingSoonMinutes: Int? = nil
    var justReclaimed = false
    var upcomingSession = false
    var fitnessStanding: RedesignFitnessStanding = .none
    var ledgerUnreadable = false
    var noHistory = false
}

enum RedesignHomeStateResolver {
    /// The whole Home logic, top-down, first match wins — `05-home.md`'s own
    /// framing ("Precedence, top wins"). Mirrors the shipped
    /// `HomeStateResolver.resolve`'s one documented TIE RULE exactly: a
    /// gating obligation (`.outstanding`/`.lapsed`) never displaces a
    /// RUNNING session — it gates the NEXT one. A session can start while an
    /// obligation from a PRIOR session is still outstanding (nothing in
    /// `04-STATE-MODEL.md §2` blocks starting a new session with an old
    /// obligation open), and once that new session is active the End-early
    /// control must stay reachable — so `sessionActive` is checked FIRST
    /// inside the obligation branch, not after it.
    static func resolve(_ i: RedesignHomeInputs) -> RedesignHomeState {
        if i.shieldFailure { return .shieldFailure }                  // 1
        switch i.obligation {
        case .outstanding, .lapsed:
            if !i.sessionActive { return .actionOutstanding }         // 2
        case .pending, .settled, .none:
            break
        }
        if i.sessionActive { return .sessionActive }                  // 3
        if i.startingSoonMinutes != nil { return .startingSoon }      // 4
        if i.justReclaimed { return .justReclaimed }                  // 5
        if i.obligation == .pending { return .transferPending }       // 6a
        // Findings H9: unreadable outranks settled and upcoming; pending stays above it
        if i.ledgerUnreadable { return .unreadable }
        if i.obligation == .settled { return .transferSettled }       // 6b
        if i.upcomingSession { return .upcomingRelevant }              // 7
        if i.noHistory { return .empty }
        return .idle                                                   // 8
    }
}
