import SwiftUI

// MARK: - ForkScreen
//
// Redesign Phase 2 (`_claude_code/screens/02-onboarding.md`, `fork` row). Router-only this
// phase — see `ThesisScreen.swift`'s header note for the boundary. Selection is LOCAL `@State`
// only; this screen never writes to `OnboardingState`/`selectedMethod` (the phase's own
// router-only constraint).
//
// GROUND TRUTH: `Tithe Prototype.dc.html` node `fork` (statement, photo `woman-lamb-ledge`,
// content top 300, gap 24, "low" framing). `reference/fork.png` is the shipped calibration
// reference (`06-SCREEN-INDEX.md` marks this row `shipped`, not `generate`). Photography:
// `Tithe/Assets.xcassets/forkGround-default.imageset` (verbatim copy, see its `SOURCE.md`).
//
// FRAMING NOTE (interpretation, to be confirmed by the measured diff — see the phase report):
// "low framing" is read here as a top-biased crop (`TitheStatementScreen`'s new
// `photoAlignment` parameter, added this phase) rather than a change to `contentTop`, since
// `TitheStatementScreen` bottom-anchors its content unconditionally and this screen's own
// content stack (headline + sub + 3 path cells + CTA) is tall enough to reach y≈300 on its own
// without an explicit top pin. If the measured diff says otherwise, the phase report records
// the correction — not silently assumed correct here.
//
// SETTLED 2026-09-03 (Phase 8 Task 0b) — `fork` DERIVES `stmt = true`.
//
// Two prior rounds disagreed in writing: `lineheight-round-report.md` §PART A
// set this screen's sub lead to 1.45 and its `headGap` to 11 on the stated
// ground that "`case 'fork'` sets NO `statement` flag"; `phase7-report.md`
// §5 read the shell and said the flag DERIVES true anyway, but changed only the
// measure. The contradiction is settled here by one verified read of the
// derivation, quoted from `Tithe Prototype.dc.html:763-764` (the line-height
// round cited `:754`; the fd14 edit of 2026-09-03 shifted the file by nine
// lines — same two statements, same file):
//
//     const hasBlock = !!(d.choices || d.rateRows || d.amount || d.plans || d.rows || d.carried || d.clock || d.hold || d.figure);
//     const stmt = !!d.statement || (dark && !hasBlock && !!d.headline);
//
// `case 'fork'` (`:1033-1046`) declares: ground, gap, low, photo, headline, sub,
// pathCells, contentTop, cta. NONE of the nine `hasBlock` keys is among them —
// `pathCells` is not in that list — so `hasBlock` is false; `dark` is the
// hardcoded `true` of `:746` ("dark-first policy (Aug 27)"); `d.headline` is
// present. Therefore `stmt = false || (true && true && true)` = **TRUE**, and
// the shell's four `stmt` branches resolve to `subLead: '1.5'`,
// `subMeasure: '30ch'`, `headGap: '16px'`, `ctaPad: '0px'` (`:868-873`).
//
// All four are now applied. `RedesignTokenPinTests.testForkAndFitnessExitDeriveTheStatementFlagFromTheShellsOwnRule`
// pins the derivation against the prototype source itself, so neither reading
// can be re-asserted from memory.
//
// `ctaPad` is 0 here without a code change: `TitheStatementScreen` adds no
// padding above its CTA block, which is the `stmt` branch already.
struct ForkScreen: View {
    var initialSelection: RedesignOnboardingPath? = nil
    var primaryAction: (RedesignOnboardingPath) -> Void = { _ in }

    @State private var selection: RedesignOnboardingPath?

    /// The kill-switch seam (founder ruling 2026-09-19). OBSERVED, not read off the
    /// singleton: in Release `LaunchConfigService` seeds `false` and fetches once per launch
    /// (`LaunchConfigService.swift:36-39, 65-85`), so a member standing here at cold start
    /// must see Future APPEAR when the `true` lands. Same property, same wrapper, as the
    /// shipped chooser this mirrors (`Screen6_Redirect.swift:18`).
    @ObservedObject private var launchConfig = LaunchConfigService.shared

    init(
        initialSelection: RedesignOnboardingPath? = nil,
        primaryAction: @escaping (RedesignOnboardingPath) -> Void = { _ in },
        backAction: @escaping () -> Void = {}
    ) {
        self.initialSelection = initialSelection
        self.primaryAction = primaryAction
        self.backAction = backAction
        _selection = State(initialValue: initialSelection)
    }

    var backAction: () -> Void

    var body: some View {
        ZStack(alignment: .top) {
            TitheStatementScreen(photo: "forkGround-default", photoAlignment: .top) {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    VStack(alignment: .leading, spacing: Metrics.headGap) {
                        Text(Copy.headline)
                            .font(TitheTypography.statementHeadline)
                            .tracking(TitheTypography.RedesignTracking.statementHeadline)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(TitheColors.statementInk)
                            .titheLineBox(.statementHeadline)
                        Text(Copy.sub)
                            .font(TitheTypography.subLarge)
                            .tracking(TitheTypography.RedesignTracking.subLarge)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                            // `subLead: stmt ? '1.5' : '1.45'` (`Tithe Prototype.dc.html:868`)
                            // and `subMeasure: stmt ? '30ch' : …` (`:869`). DERIVED, not
                            // flagged: `case 'fork'` sets no `statement` key, but `:763`'s
                            // `hasBlock` list
                            // (choices/rateRows/amount/plans/rows/carried/clock/hold/figure)
                            // does NOT include `pathCells`, so `stmt` is TRUE for this node.
                            // CORRECTED 2026-09-03 (Phase 8 Task 0b) from `.subLarge` (1.45),
                            // which the line-height round set on the opposite reading of the
                            // same two lines — see this screen's header note.
                            .titheLineBox(.subLargeStatement)
                            .frame(maxWidth: TitheSubMeasure.statement.points, alignment: .leading)
                    }
                    pathCells
                    TithePillButton(Copy.cta,
                                    enabled: Self.canContinue(selection: selection,
                                                              savingsEnabled: launchConfig.savingsEnabled)) {
                        if let selection { primaryAction(selection) }
                    }
                }
            }
            // Chrome bug fix (iteration 1 → 2, measured 12.53% on this exact screen — the
            // clearest case this phase's loop caught; see `TitheOnboardingSpineChrome`'s own
            // doc comment). Spine index 5 (`manifesto`=0).
            TitheOnboardingSpineChrome(index: 5, backAction: backAction)
        }
    }

    /// Whether the CTA may commit what is currently selected.
    ///
    /// FOUND BY LOOKING AT THE SWITCH-OFF CAPTURE, not by reading the code. This screen is
    /// seeded with `initialSelection` — the member's stored method
    /// (`RedesignOnboardingContainerView.swift:70`) — and that seed survives the list filter,
    /// so a member whose stored method is `.future` arriving here while savings is dark saw
    /// NO cell marked and a LIVE Continue that would have committed `.future` anyway. An
    /// invisible selection is not a choice, and that is the one route by which the filter
    /// could still have put someone on the withdrawn path.
    ///
    /// This does NOT disturb a stored `.future` member's method: nothing here writes or
    /// clears it, and `primaryAction` only ever runs on a path the member tapped in the list
    /// this screen actually drew. It is also not the Settings switcher's case — that sheet
    /// keeps Future VISIBLE while dark (`Screen6_Redirect.swift:266-281`), so its preselected
    /// Future is something the member can see and re-save. Here it is not drawn at all.
    static func canContinue(selection: RedesignOnboardingPath?, savingsEnabled: Bool,
                            philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> Bool {
        guard let selection else { return false }
        // DATED 2026-10-01 (register section T addendum 55): the SELECTABLE list, not the drawn
        // one, so a resumed `.cause` seed (drawn, coming soon) commits nothing.
        return RedesignPathMapping.selectablePaths(savingsEnabled: savingsEnabled,
                                                   philanthropyAvailable: philanthropyAvailable).contains(selection)
    }

    // MARK: - pathCells — "in this order and never another": Future, Fitness, Philanthropy.
    //
    // The list is the kill-switch's, not `allCases` (founder ruling 2026-09-19). The order
    // is unchanged — `offeredPaths` filters and never reorders — and with savings dark the
    // member sees Fitness and Philanthropy as equal peers, with no placeholder cell and no
    // line explaining the absence.
    // Register section T addendum 55: Philanthropy is drawn as "Coming soon" and is not a button.
    private var pathCells: some View {
        VStack(spacing: TithePathCell.Metrics.gap) {
            ForEach(RedesignPathMapping.offeredPaths(savingsEnabled: launchConfig.savingsEnabled), id: \.self) { path in
                let option = RedesignPathMapping.optionState(path, availableLine: path.line, selected: selection)
                TithePathCell(
                    name: path.name,
                    line: option.line,
                    isSelected: option.isSelected,
                    isAvailable: option.isAvailable
                ) {
                    selection = path
                }
            }
        }
        .padding(.top, TithePathCell.Metrics.groupTopMargin)
    }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'fork'`)
    private enum Copy {
        static let headline = "What do you value?"
        static let sub = "This sets where your Tithe goes. You can change it later."
        static let cta = "Continue"
    }

    /// Internal (not `private`) so `RedesignTokenPinTests` can pin `headGap`
    /// against the shell's derived `stmt` branch — Phase 8 Task 0b.
    enum Metrics {
        static let gap: CGFloat = 24 // `Tithe Prototype.dc.html` `case 'fork'`: `gap: '24px'`.  // REVERTED 2026-09-03 (line-height round) to the prototype's own literal value: the earlier nudge existed only to make up the line-box height the type ramp was missing, and `.titheLineBox(_:)` now supplies that at the source — keeping both double-counts it.
        // `headGap: stmt ? '16px' : '11px'` (`Tithe Prototype.dc.html:870`).
        // CORRECTED 2026-09-03 (Phase 8 Task 0b) 11 -> 16: `fork` sets no
        // `statement` key but DERIVES `stmt = true` at `:763-764`, because
        // `pathCells` is not one of the nine `hasBlock` keys. The 11 came from
        // the line-height round reading the key instead of the derivation; the
        // screen's header note carries the full quote and the settling read.
        static let headGap: CGFloat = 16
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
    }
}

#Preview("fork") {
    ForkScreen(initialSelection: .future)
}

#Preview("fork — nothing selected") {
    ForkScreen()
}
