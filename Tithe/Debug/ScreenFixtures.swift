import Foundation

// MARK: - ScreenFixtures
//
// Redesign Phase 0 Task 4 (`_claude_code/05-VISUAL-VERIFICATION.md` §2). The fixture numbers
// the section specifies VERBATIM — the same numbers the prototypes show, so a diff between a
// simulator capture and `reference/<nodeId>.png` is a design difference, never a data
// difference:
//
//   fixed date `Thursday, Aug 28`, time `9:41`, `42h 18m` reclaimed this month, `$25` Tithe
//   into Future, 14 apps shielded, `2h 30m` duration, `1,500 steps` Fitness target.
//
// Entirely `#if DEBUG`: these are launch-arg-driven calibration values, never real member
// data, and must have zero release-path footprint. `DebugScreenRouter`'s Phase 0 placeholders
// consume `dateLabel`/`timeLabel` today; screens rebuilt from Task 6 onward read the rest of
// this file when driven by `-titheScreen`.
#if DEBUG
enum ScreenFixtures {

    /// "Thursday, Aug 28" — the fixed date every fixture-driven screen shows.
    static let dateLabel = "Thursday, Aug 28"

    /// "9:41" — the in-screen clock reads this; the runbook additionally sets the simulator's
    /// OWN status bar to match via `simctl status_bar override`, so the status bar is never
    /// the thing a pixel diff reports.
    static let timeLabel = "9:41"

    /// 42h 18m reclaimed this month.
    static let reclaimedThisMonth = HoursMinutes(hours: 42, minutes: 18)

    /// "+8h 12m from July" — `homeIdle`'s month-over-month comparison line
    /// (`Tithe Commit Flow.dc.html:84`, a literal string in the source, not
    /// itself computed from another fixture). Added Task 6.
    static let reclaimedComparisonLabel = "+8h 12m from July"

    /// $25 Tithe into Future.
    static let futureAmount = Decimal(25)
    static let futureAmountLabel = "$25"

    /// 14 apps shielded.
    static let shieldedAppCount = 14

    /// 2h 30m session / consequence duration.
    static let sessionDuration = HoursMinutes(hours: 2, minutes: 30)

    /// 1,500 steps Fitness target.
    static let fitnessStepTarget = 1_500
    static let fitnessStepTargetLabel = "1,500 steps"

    /// The `fork`-chosen path, for `pathConcrete`/`theDeal`'s own router-only calibration
    /// builds (Phase 2). Defaults to `.future`, consistent with `futureAmountLabel` ("$25") above
    /// — the same path the rest of this fixture file already assumes.
    static let redesignPath: RedesignOnboardingPath = .future

    /// Phase 2 batch 2 (audit screens) — `auditPlatforms`'s initial selection. Empty: every one
    /// of this batch's 5 reference PNGs shows an unselected/nothing-chosen state (verified by
    /// direct inspection, not assumed — see `AuditContentBlocks.swift`'s header note), unlike
    /// `redesignPath` above, whose reference DOES show a pre-selected state.
    static let auditPlatformSelection: Set<String> = []

    /// `auditCommitments`'s initial selection. Same empty-state reasoning as
    /// `auditPlatformSelection` above.
    static let auditCommitmentSelection: [AuditCommitmentOption] = []

    /// Phase 2 batch 3 — `appSelection`'s initial selection: "the first four selected by
    /// default" (`screens/02-onboarding.md`), matching `Tithe Prototype.dc.html`'s own
    /// `case 'appSelection'` default `s.apps`. UNLIKE `auditPlatformSelection`/
    /// `auditCommitmentSelection` above, this screen's reference PNG shows a PRE-SELECTED
    /// state (looked at before writing `AppSelectionScreen.swift`) — same "verified against
    /// the reference, not assumed" discipline, opposite conclusion for this particular screen.
    static let appSelectionSelection: Set<String> = Set(RedesignShieldedApp.defaultSelection.map(\.label))

    /// Phase 3 (`_claude_code/screens/03-branches.md`) — `linkChoose`'s initial selection.
    /// Reference (`reference/linkChoose.png`) shows Savings pre-selected, verified by direct
    /// inspection (not assumed) — same discipline `appSelectionSelection` above established.
    static let linkChooseDestination: RedesignLinkDestination? = .savings

    /// `fitGoal`'s initial selection / `fitTarget`'s unit — `s.unit` defaults to `'steps'`
    /// (`Tithe Prototype.dc.html`), matching `fitnessStepTargetLabel`'s own "1,500 steps"
    /// fixture above (same unit, verified consistent, not two independent guesses).
    static let redesignFitnessUnit: RedesignFitnessUnit = .steps

    /// `charityPicker`'s initial selection. "No cause is preselected" (`03-branches.md`'s own
    /// acceptance line) — `nil`, matching the reference's own nothing-chosen state.
    static let redesignCauseSelection: RedesignCause? = nil

    /// Phase 4 (`_claude_code/screens/04-convergence.md`) — `paywall`'s initial plan selection.
    /// "Annual is selected by default" (the section's own acceptance line), matching
    /// `reference/paywall.png`'s own pre-selected Annual card.
    static let redesignPlanSelection: RedesignPlan = .annual

    /// `celebration`'s start hour — "You start reclaiming tomorrow at 7" (`Tithe Prototype.
    /// dc.html:1284`, literal), matching this batch's own `startingSchedule` fixture rows
    /// above ("Morning routine", 7:00–8:30 AM starts at 7). `nil` would drop the sub line
    /// entirely (`CelebrationScreen`'s own no-draft-variant doc comment) — the calibration
    /// capture always exercises the drafted-schedule state, matching the reference PNG.
    static let redesignStartHour: Int? = 7

    /// An hours+minutes pair with the prototypes' literal "NNh NNm" formatting, shared by the
    /// two duration fixtures above rather than each carrying its own raw Int pair.
    struct HoursMinutes: Equatable {
        let hours: Int
        let minutes: Int

        /// "42h 18m" / "2h 30m" — matches the prototypes' formatting byte for byte.
        var label: String { "\(hours)h \(minutes)m" }
    }
}
#endif
