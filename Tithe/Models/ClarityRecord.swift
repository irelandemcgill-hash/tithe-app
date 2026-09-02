import Foundation

// MARK: - ClarityRecord (K.1 reserved planning-loop seams)
//
// Named, real protocol stubs for the future planning loop Task 13's plan
// describes: patterns -> goals -> change decisions -> action plans -> future
// Tithes. v1 (this file's only shipping consumer, ClarityHomeView) implements
// ONLY the metrics/chart/splits/history layer that sits BELOW these
// protocols — the record card, the splits, the history list, all computed
// from real session and consequence data via LedgerNarrative and SessionStore.
//
// Nothing below is wired to UI yet. These are ARCHITECTURE seams, not
// features: a future Clarity plan implements against them (a concrete
// PatternObservation from LedgerNarrative.Insight, a UI that lets a member
// attach a GoalLinkage to one, a ChangeDecision recorded against that
// linkage, an ActionPlan that feeds a future Tithe) without touching this
// slice's screen, data-model, or routing decisions again.
//
// `ClarityHomeViewTests.testReservedSeamProtocolsExistAndAreUnwired` is the
// source-scan pin that keeps this file honest on both halves of that claim:
// the four protocol names must exist here, and must NOT appear in
// `Tithe/Screens/` (the seam stays reserved, not silently half-adopted).

// MARK: - PatternObservation

/// A surfaced pattern in the member's session history — the v1 FOUNDATION
/// (the record card, the splits, the sub-stats in ClarityHomeView) already
/// computes the real numbers a pattern would cite; this protocol is the seam
/// a future task hangs "connect to a life goal" on. `LedgerNarrative.Insight`
/// (the before-noon pattern Home already renders) is the natural first
/// concrete conformer — not adopted here, so v1 stays exactly the
/// metrics/chart/splits/history layer the plan asks for.
protocol PatternObservation {
    var id: UUID { get }
    var headline: String { get }      // e.g. "Your attention is clearest before noon."
    var evidenceLine: String { get }  // e.g. "18h 34m reclaimed before noon this month."
}

// MARK: - GoalLinkage

/// Reserved — a future "what matters to you" linkage between a
/// PatternObservation and a member-authored goal. NOT implemented in this
/// slice (no UI reads or writes this type yet); its presence documents where
/// the loop's second stage attaches.
protocol GoalLinkage {
    var observationID: UUID { get }
    var goalStatement: String { get }
}

// MARK: - ChangeDecision

/// Reserved — the "change decision" stage. Same non-implementation status.
protocol ChangeDecision {
    var linkageID: UUID { get }
    var decision: String { get }
    var decidedAt: Date { get }
}

// MARK: - ActionPlan

/// Reserved — the "action plan feeding future Tithes" stage. Same status.
protocol ActionPlan {
    var decisionID: UUID { get }
    var planText: String { get }
}
