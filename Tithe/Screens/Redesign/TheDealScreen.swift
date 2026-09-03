import SwiftUI

// MARK: - TheDealScreen
//
// Redesign Phase 2 (`_claude_code/screens/02-onboarding.md`, `theDeal` row). Router-only this
// phase — see `ThesisScreen.swift`'s header note for the boundary. Reads the path chosen at
// `fork` (`RedesignOnboardingPath`), same fixture-type reasoning as `PathConcreteScreen`.
//
// GROUND TRUTH: `Tithe Prototype.dc.html` node `theDeal` (statement + `dealCells`, photo
// `whiskey-cash`, gap 30). `reference/theDeal.png` is the shipped calibration reference
// (`06-SCREEN-INDEX.md` marks this row `shipped`, not `generate`), captured with the Future path
// (`ScreenFixtures.redesignPath` default). Photography:
// `Tithe/Assets.xcassets/theDealGround-default.imageset` (verbatim copy, see its `SOURCE.md`).
// `dealCells`: `Tithe/Components/Redesign/OnboardingContentBlocks.swift`'s `TitheDealCell`.
//
// STRUCTURAL NOTE (named mutant target, per the assignment's own instruction — "theDeal
// fact-cell structure" is one of this phase's required named mutants): each path's cell SET is a
// fixed 3-tuple of (key, value, style) driven entirely by `Copy.dealCells(for:)` — a table
// lookup, not cell-by-cell conditionals scattered through `body`. Swapping Fitness's own middle
// row for Future's ("Only if you end early" instead of "If you step away early") is a live,
// pin-catchable mutant precisely because the table is the single source, not duplicated markup.
struct TheDealScreen: View {
    var path: RedesignOnboardingPath = .future
    var primaryAction: () -> Void = {}

    var backAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .top) {
            TitheStatementScreen(photo: "theDealGround-default") {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    Text(Copy.headline)
                        .font(TitheTypography.statementHeadline)
                        .tracking(TitheTypography.RedesignTracking.statementHeadline)
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(TitheColors.statementInk)
                        .titheLineBox(.statementHeadline)
                    dealCells
                    TithePillButton(Copy.cta, action: primaryAction)
                }
            }
            // Chrome bug fix (iteration 1 → 2) — spine index 7 (`manifesto`=0).
            TitheOnboardingSpineChrome(index: 7, backAction: backAction)
        }
    }

    private var dealCells: some View {
        VStack(alignment: .leading, spacing: TitheDealCell.Metrics.gap) {
            ForEach(Array(Copy.dealCells(for: path).enumerated()), id: \.offset) { _, cell in
                TitheDealCell(key: cell.key, value: cell.value, style: cell.style)
            }
        }
        .padding(.top, TitheDealCell.Metrics.groupTopMargin)
    }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'theDeal'`)
    private enum Copy {
        static let headline = "Your Tithe."
        static let cta = "Continue"

        struct Cell {
            let key: String
            let value: String
            let style: TitheDealCell.ValueStyle
        }

        /// Future/Philanthropy share the same key set except the second row's key text
        /// ("You give it yourself" for Philanthropy) — `screens/02-onboarding.md`'s own
        /// parenthetical: "(Philanthropy's second key reads 'You give it yourself'.)"
        static func dealCells(for path: RedesignOnboardingPath) -> [Cell] {
            switch path {
            case .future:
                return [
                    .init(key: "You set the value", value: "$25", style: .money),
                    .init(key: "You move it", value: "Only if you end early", style: .sentence),
                    .init(key: "Tithe verifies", value: "And never touches your money", style: .sentence),
                ]
            case .philanthropy:
                return [
                    .init(key: "You set the value", value: "$25", style: .money),
                    .init(key: "You give it yourself", value: "Only if you end early", style: .sentence),
                    .init(key: "Tithe verifies", value: "And never touches your money", style: .sentence),
                ]
            case .fitness:
                return [
                    .init(key: "You name the movement", value: "Before you start reclaiming", style: .sentence),
                    .init(key: "It is carried", value: "If you step away early", style: .sentence),
                    .init(key: "You deliver it", value: "On your own word", style: .sentence),
                ]
            }
        }
    }

    private enum Metrics {
        static let gap: CGFloat = 28 // `case 'theDeal'` sets NEITHER `gap` nor `statement`, so it takes the shell default's non-statement branch: `contentGap: d.gap || (stmt ? '30px' : '28px')` (`Tithe Prototype.dc.html:855`).  // REVERTED 2026-09-03 (line-height round) to the prototype's own literal value: the earlier nudge existed only to make up the line-box height the type ramp was missing, and `.titheLineBox(_:)` now supplies that at the source — keeping both double-counts it.
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
    }
}

#Preview("theDeal — Future") {
    TheDealScreen(path: .future)
}

#Preview("theDeal — Fitness") {
    TheDealScreen(path: .fitness)
}
