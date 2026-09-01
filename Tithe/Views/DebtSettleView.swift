import SwiftUI

// MARK: - DebtSettleView (obDebtSettle — the Day-10 destination, Tabs & Surfaces Task 4)
//
// Every settle path converges here: the Home alert card's mini settle-sheet
// ("Settle another way", `HomeView`), Settings' "Fitness balance… Settle"
// row (`SettingsView`), and — per J.1's ruling — this is also where "Give
// instead" now lives, since it was never reachable on fitnessExit in the
// shipped app (build-23 removed it before this task existed; Task 5's
// recon). No second copy of the deck exists anywhere else.
//
// AUTHORITY: `node-obDebtSettle.html` (register §L, supersedes the old
// prototype node for this screen). Card SHAPE reuses `TitheSwipeDeck`
// AS-IS — Task 6's review confirmed it byte-identical to fitnessExit's
// (icon / value / caption, habit name below the deck). The ONE delta this
// task adopts on top of that: each card carries its own FIXED icon tint
// (neutral clock chip / cream heart chip) rather than the selection-driven
// tinting fitnessExit's cards use — see `TitheSwipeDeckCard`'s own dated
// comment for the two new optional fields this required.
//
// HARD BOUNDARY (money-path gate, CLAUDE.md): "Give instead" is PRESENTED
// only. Its real execution is Task 5's J.1 proposal — FOUNDER-APPROVAL-
// GATED, not wired. Selecting it here can NEVER move money; it routes to
// an honest, dated interim notice (`CopyBank.DebtSettle
// .giveInsteadInterimNotice`) that states the truth and hands back a
// working "Carry it forward" in the same breath (no dead end).
//
// "Carry it forward" is REAL and complete on its own: the debt already
// persists indefinitely once it exists (Task 1's fix to
// `expireStaleFitnessDebtIfNeeded`), so this option's entire job is to
// dismiss without touching the store — `performCarryForward` is a named,
// deliberately empty seam so that stays true and testable, not merely "the
// absence of a call to `FitnessDebtManager.clearDebt`".
// DEVIATION FROM THE PLAN'S SKETCH INTERFACE, disclosed: the plan's own
// `struct DebtSettleView` outline lists `@EnvironmentObject var
// sessionService: SessionService`. Nothing this screen actually does reads
// it — "Carry it forward" is a no-op dismiss over `FitnessDebtManager`
// (App Group state, not `SessionService`), and "Give instead" routes to a
// static interim notice (Task 5, unimplemented). Declaring an unused
// `@EnvironmentObject` would force `SettingsView` (which has no
// `SessionService` in its own environment — see its own env-object list)
// to fabricate one just to satisfy this screen, which is worse than
// dropping the dependency this task never needed. If Task 5 lands and
// needs it, it is added back with a real read, not a placeholder.
struct DebtSettleView: View {

    let debt: FitnessDebt

    /// Only for the "Give instead" card's presented value — see
    /// `giveInsteadValueLive`'s doc comment for why it stays OUT of the
    /// testable `deckCards(giveInsteadValue:)` builder.
    @EnvironmentObject var onboardingState: OnboardingState

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Which card the member has chosen — index 0 is "Carry it forward",
    /// index 1 is "Give instead". `nil` until an explicit choice, same
    /// safety invariant `FitnessExitDecisionView`/`TitheSwipeDeck` use for
    /// every consequence-bearing deck in this app.
    @State private var selectedCardIndex: Int?

    /// Swaps the deck for the honest interim notice — an in-place state on
    /// THIS screen (not a further presentation) so both live on the same
    /// immersive ground, matching `FitnessExitDecisionView`'s own
    /// state-switch idiom rather than nesting another cover.
    @State private var showGiveInsteadNotice = false

    private var selectedOption: DebtSettleOption? {
        guard let selectedCardIndex else { return nil }
        return selectedCardIndex == 0 ? .carryForward : .giveInstead
    }

    /// N in the eyebrow ("Carried N days") — `HomeView`'s own days-carried
    /// arithmetic, the single source of truth (plan's own interface note:
    /// "N = HomeView.daysCarried"). Non-private so `DebtSettleViewTests`
    /// can assert it directly.
    var daysCarried: Int {
        HomeView.daysCarried(debt, now: Date())
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.immersiveBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    HStack {
                        backButton
                        Spacer()
                    }

                    Spacer().frame(height: 40)

                    if showGiveInsteadNotice {
                        giveInsteadNoticeContent
                    } else {
                        header

                        Spacer().frame(height: 40)

                        optionCards

                        Spacer().frame(height: 40)

                        confirmButton
                    }

                    Spacer().frame(height: 60)
                }
                .padding(.horizontal, TitheSpacing.xxxl)
            }
        }
    }

    // MARK: - Back

    private var backButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(TitheColors.immersiveText)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Back")
    }

    // MARK: - Header (eyebrow + headline)

    private var header: some View {
        VStack(spacing: 12) {
            Text(CopyBank.Home.carriedDaysLabel(daysCarried))
                .font(TitheTypography.captionLarge)
                .textCase(.uppercase)
                .tracking(0.6)
                .foregroundColor(TitheColors.immersiveSubtle)

            Text(CopyBank.DebtSettle.headline)
                .font(TitheTypography.headlineLarge)
                .foregroundColor(TitheColors.immersiveText)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Option Cards

    private var optionCards: some View {
        TitheSwipeDeck(cards: deckCards(giveInsteadValue: giveInsteadValueLive), selectedIndex: $selectedCardIndex)
    }

    /// Live read kept OUT of `deckCards` itself — same rationale
    /// `FitnessExitDecisionView.earnBackValueLive` documents: `deckCards`
    /// is exercised in `DebtSettleViewTests` on a bare
    /// `DebtSettleView(debt:)` with no environment injected, and
    /// `@EnvironmentObject` traps on any access without one. `optionCards`
    /// is the only call site.
    ///
    /// 2026-09-01, dated per the plan's own instruction ("no dollar figure
    /// hardcoded anywhere… render whatever the plan/node specify… with a
    /// dated comment naming the open question"). Task 5's recon flags this
    /// EXACT reading as its least-invented candidate (a): reuse the
    /// member's own onboarding stake, unconverted. That reading is NOT a
    /// founder-approved settlement figure — it is a live, non-fabricated
    /// number to show on a card whose CTA never executes a settlement
    /// (routes to the interim notice below instead). The open question
    /// (fixed stake vs a steps-to-dollars rate) stays open; nothing here
    /// answers it.
    private var giveInsteadValueLive: String {
        LedgerNarrative.formatDollars(onboardingState.titheAmount)
    }

    /// The deck's two cards. Icons + per-card tint transcribed from the
    /// authority node (`node-obDebtSettle.html` dc-tpl 151/157): card 0 a
    /// neutral clock chip, card 1 a cream heart chip — see
    /// `TitheSwipeDeckCard`'s own dated comment for why these are fixed
    /// per card rather than selection-driven. One value only per card
    /// (primary metric) — same rule `HomeView.alertStanding` already
    /// applies for the Day-10 card: the node shows a single
    /// `carriedRemaining`-shaped figure, not a per-metric list.
    func deckCards(giveInsteadValue: String) -> [TitheSwipeDeckCard] {
        [
            TitheSwipeDeckCard(
                id: 0,
                icon: "clock",
                title: CopyBank.DebtSettle.carryItForwardCardTitle,
                value: carryForwardValue,
                subtitle: CopyBank.DebtSettle.carryItForwardCardCaption,
                iconColor: TitheColors.flowCream.opacity(0.7),
                iconChipBackground: TitheColors.flowCream.opacity(0.1)
            ),
            TitheSwipeDeckCard(
                id: 1,
                icon: "heart.fill",
                title: CopyBank.DebtSettle.giveInsteadCardTitle,
                value: giveInsteadValue,
                subtitle: CopyBank.DebtSettle.giveInsteadCardCaption,
                iconColor: TitheColors.cream,
                iconChipBackground: TitheColors.cream.opacity(0.16)
            )
        ]
    }

    /// Card 0's value — the per-day carried figure, matching `FitnessDebt`'s
    /// own worked example ("10K goal broken at 7K → 1,500/day") and
    /// fitnessExit's card 0, which shows the same figure for the same
    /// reason: this IS what "Carry it forward" carries.
    private var carryForwardValue: String {
        LedgerNarrative.movementPhrase(goalType: debt.goalType, amount: debt.carriedDailyGap)
    }

    // MARK: - Confirm

    private var confirmButton: some View {
        Button {
            confirmSelection()
        } label: {
            Text(CopyBank.DebtSettle.continueCTA)
                .font(TitheTypography.ctaMedium)
                .foregroundColor(selectedOption != nil ? TitheColors.espressoDeep : TitheColors.immersiveSubtle)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                        .fill(selectedOption != nil ? TitheColors.cream : TitheColors.immersiveSurface)
                )
        }
        .disabled(selectedOption == nil)
        .accessibilityHint(selectedOption == nil ? "Select an option first" : "")
    }

    private func confirmSelection() {
        guard let selectedOption else { return }
        TitheHaptics.action()
        switch Self.route(for: selectedOption) {
        case .dismiss:
            Self.performCarryForward()
            dismiss()
        case .giveInsteadNotice:
            showGiveInsteadNotice = true
        }
    }

    /// The one place `.carryForward` and `.giveInstead` diverge in EFFECT —
    /// pure and static so it is directly testable without hosting a view,
    /// same idiom as `FitnessExitDecisionView.confirmAction(for:)`. This is
    /// the plan's own named seam ("the interim 'Give instead' route").
    static func route(for option: DebtSettleOption) -> DebtSettleRoute {
        switch option {
        case .carryForward: return .dismiss
        case .giveInstead:  return .giveInsteadNotice
        }
    }

    /// "Carry it forward" performs NO mutation — the debt already persists
    /// indefinitely once it exists (Task 1's fix to
    /// `expireStaleFitnessDebtIfNeeded`); this option's entire job is to
    /// dismiss without touching the store. Named and callable (rather than
    /// left as "the absence of a call to `FitnessDebtManager.clearDebt`")
    /// so a future edit that adds a mutation here has a concrete seam to
    /// change, and `DebtSettleViewTests` has something to observe.
    static func performCarryForward(defaults: UserDefaults = AppGroup.defaults) {
        // Intentionally empty — see doc comment above.
    }

    // MARK: - Give-instead interim notice (J.1: no dead end)

    private var giveInsteadNoticeContent: some View {
        VStack(spacing: 24) {
            Text(CopyBank.DebtSettle.giveInsteadInterimNotice)
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.immersiveText)
                .multilineTextAlignment(.center)

            Button {
                TitheHaptics.action()
                Self.performCarryForward()
                dismiss()
            } label: {
                Text(CopyBank.DebtSettle.carryItForwardFromNoticeCTA)
                    .font(TitheTypography.ctaMedium)
                    .foregroundColor(TitheColors.espressoDeep)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                            .fill(TitheColors.cream)
                    )
            }
            .accessibilityHint("Keeps the balance open with no deadline change")
        }
    }
}

// MARK: - DebtSettleOption / DebtSettleRoute

/// Which card the member picked. Bridges the deck's index-based selection
/// back to a named vocabulary, same idiom as `FitnessExitOption`.
enum DebtSettleOption: Equatable {
    case carryForward
    case giveInstead
}

/// What confirming that choice DOES — `.dismiss` (real, complete) or
/// `.giveInsteadNotice` (the honest interim state, Task 5 pending).
enum DebtSettleRoute: Equatable {
    case dismiss
    case giveInsteadNotice
}

// MARK: - Preview

#Preview {
    DebtSettleView(debt: FitnessDebt(
        goalType: .steps,
        originalGoal: 10_000,
        completedProgress: 7_000,
        startDate: Calendar.current.date(byAdding: .day, value: -10, to: Date()) ?? Date(),
        weeklyBreakCount: 0
    ))
    .environmentObject(OnboardingState())
    .preferredColorScheme(.dark)
}
