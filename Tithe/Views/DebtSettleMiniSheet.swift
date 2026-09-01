import SwiftUI

// MARK: - DebtSettleMiniSheet (comp: `settleSheetOpen`, Tabs & Surfaces Task 4)
//
// OWNED BY TASK 4 per the plan's dated correction (controller note,
// 2026-08-31, `e29a142`): the plan as drafted referenced a "Task 2
// Home-side mini-sheet" that no task actually built — Task 2 is the
// Community backend pole. This screen closes that stale cross-reference.
//
// The comp binds ONE `settle` handler to BOTH entry points that carry a
// fitness balance — the Home alert card's tap and Settings' "Fitness
// balance… Settle" row (`Tithe Tabs.dc.html:1393`,
// `settle: () => this.setState({ settleOpen: true })`, verified against
// both onClick sites in that file). Both open THIS same sheet first; only
// "Settle another way" proceeds to `DebtSettleView`'s full deck. "Keep it
// accruing" dismisses with NO state change — the debt already persists
// indefinitely once it exists (Task 1's fix to
// `expireStaleFitnessDebtIfNeeded`), so there is nothing to change; the
// caption states exactly that ("Nothing changes. It stays open.").

/// A reusable presentational component (not private to `HomeView`) because
/// BOTH `HomeView` and `SettingsView` present it — that reuse is what makes
/// it a sibling file with its own pbxproj entry rather than a private
/// nested view, per the plan's own "(or a sibling file… if it exceeds
/// ~80 lines)" allowance.
struct DebtSettleMiniSheet: View {

    /// N in the eyebrow ("Carried N days") — the SAME `HomeView.daysCarried`
    /// arithmetic every settle surface derives from.
    let daysCarried: Int

    /// The movement phrase for the headline template ("{{ carriedRemaining }}
    /// is open.") — the SAME figure `HomeStanding.alert`/
    /// `DebtSettleView.carryForwardValue` render, passed in rather than
    /// recomputed so this view stays a pure presentational component with
    /// no `FitnessDebt` dependency of its own.
    let remainingText: String

    /// Dismisses with no state change (comp: `closeSettleSheet`, bound to
    /// BOTH the scrim tap and this row — same effect, named once here).
    let keepAccruing: () -> Void

    /// Proceeds to `DebtSettleView` (comp: `settleProceed`).
    let settleAnotherWay: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Capsule()
                .fill(TitheColors.divider)
                .frame(width: 38, height: 4)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)

            Spacer().frame(height: 22)

            Text(CopyBank.Home.carriedDaysLabel(daysCarried))
                .font(TitheTypography.captionLarge)
                .textCase(.uppercase)
                .tracking(0.6)
                .foregroundColor(TitheColors.secondaryText)

            Spacer().frame(height: 12)

            Text(CopyBank.DebtSettle.miniSheetHeadline(remaining: remainingText))
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)

            Spacer().frame(height: 20)

            VStack(spacing: 8) {
                row(
                    title: CopyBank.DebtSettle.keepAccruingTitle,
                    caption: CopyBank.DebtSettle.keepAccruingCaption,
                    action: keepAccruing
                )
                row(
                    title: CopyBank.DebtSettle.settleAnotherWayTitle,
                    caption: CopyBank.DebtSettle.settleAnotherWayCaption,
                    action: settleAnotherWay
                )
            }
        }
        .padding(.horizontal, TitheSpacing.xl)
        .padding(.top, 14)
        .padding(.bottom, TitheSpacing.xxl)
        .background(TitheColors.background)
    }

    private func row(title: String, caption: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(TitheTypography.labelLarge)
                    .foregroundColor(TitheColors.primaryText)
                Text(caption)
                    .font(TitheTypography.bodyXSmall)
                    .foregroundColor(TitheColors.secondaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(TitheColors.surface)
            .cornerRadius(TitheRadius.md)
        }
        .buttonStyle(.plain)
        // Same LOW-1 fix Task 3's review flagged for `ShareMomentSheet
        // .optInRow` (Step 0 of this task): without `.combine`, VoiceOver
        // would walk the title and caption `Text`s as two separate, less
        // legible stops instead of one row reading title-then-caption.
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Preview

#Preview {
    DebtSettleMiniSheet(
        daysCarried: 10,
        remainingText: "1,500 steps",
        keepAccruing: {},
        settleAnotherWay: {}
    )
}
