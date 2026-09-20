import SwiftUI

// MARK: - Convergence content blocks
//
// Redesign Phase 4 (`_claude_code/screens/04-convergence.md`): `paywall`, `startingSchedule`,
// `celebration`. `00-SHELL.md` names `plans` as a content-block GRAMMAR this batch is the first
// to use — not among Task 3's 9 named primitives, same promotion-candidate status as
// `TitheAmountBlock`/`TitheWeightedChoiceBlock` (Phase 3). `startingSchedule`'s `rows` block
// needs no new type at all — it is `TitheFactCell(style: .tile, emphasis: .label)`, the exact
// shape `LinkCompleteScreen` (Phase 3) already established for a single record row, just three
// of them; not duplicated here.
//
// GROUND TRUTH: `Tithe Prototype.dc.html:1246` (`case 'paywall'`) — read directly, not just
// `04-convergence.md`'s own paraphrase (house precedent: `batch1-residual-diagnosis.md`/
// `gate-width-diagnosis.md`'s "never trust a summary over the source it summarizes").

// MARK: - RedesignPlan (paywall)

enum RedesignPlan: String, CaseIterable, Identifiable {
    /// Order pinned — `Tithe Prototype.dc.html:1249`'s own array order: Annual first (and
    /// preselected, `04-convergence.md`'s own acceptance line), Monthly second.
    case annual, monthly

    var id: String { rawValue }

    var name: String {
        switch self {
        case .annual: return "Annual"
        case .monthly: return "Monthly"
        }
    }

    /// The static descriptive note ("$6.67 a month, billed yearly" / "Billed every month") —
    /// frame-verbatim. NOT recomputed from a live price: the Annual note's own "$6.67" is a
    /// monthly-equivalent breakdown of the $79.99 figure, and this batch does not parse
    /// StoreKit's locale-formatted `displayPrice` string back into a `Decimal` to re-derive it
    /// (a real risk of a wrong-rounding or wrong-currency-symbol bug on a money-adjacent
    /// surface, for a sub-caption line, under this batch's router-only/no-purchase-logic
    /// scope). Flagged in the phase report: if the live annual price ever diverges from the
    /// $79.99 fallback, this note's own "$6.67" could read stale relative to the live headline
    /// price above it.
    var note: String {
        switch self {
        case .annual: return "$6.67 a month, billed yearly"
        case .monthly: return "Billed every month"
        }
    }

    // `@MainActor` — `SubscriptionService`'s product-id/fallback-price constants live on a
    // `@MainActor final class` (money-path file, not edited by this batch). Reading them from
    // a nonisolated context is a warning today (`SWIFT_VERSION=5.0`) and an error under Swift 6
    // strict concurrency; isolating the two accessors that actually touch them is the fix that
    // needs no change to `SubscriptionService.swift` itself. Every real call site (`PaywallScreen`,
    // a `View`) is already `@MainActor` by default.
    @MainActor var productID: String {
        switch self {
        case .annual: return SubscriptionService.annualProductID
        case .monthly: return SubscriptionService.monthlyProductID
        }
    }

    @MainActor var fallbackPrice: String {
        switch self {
        case .annual: return SubscriptionService.fallbackAnnualPrice
        case .monthly: return SubscriptionService.fallbackMonthlyPrice
        }
    }

    // MARK: - FD-129(a) — the App Store returns only one of the two subscriptions
    //
    // Realistic while one is still "Waiting for Review"/"Missing Metadata": the product list
    // is non-empty, so the paywall is not in its store-unreachable state, but a card drawn for
    // the plan that did NOT load quoted `fallbackPrice` (a constant, not a price the App Store
    // gave us) and its CTA silently returned `.cancelled` (`PaywallLiveBridge.purchase`'s
    // `guard let product = ... else { return .cancelled }`). Fix: a card is drawn — and can be
    // selected — only for a plan whose product has actually loaded.

    /// `allCases`, filtered to the plans a live product backs, in the pinned order.
    @MainActor static func visiblePlans(loadedProductIDs: Set<String>) -> [RedesignPlan] {
        allCases.filter { loadedProductIDs.contains($0.productID) }
    }

    /// Keeps `current` if it is still visible; otherwise moves to the first visible plan (never
    /// leaves selection pointed at a plan with no card and no product to buy). `visible.isEmpty`
    /// (nothing loaded yet, or the store really is unreachable) keeps `current` — there is
    /// nothing to move to, and no card is drawn either way.
    static func resolvedSelection(current: RedesignPlan, visible: [RedesignPlan]) -> RedesignPlan {
        visible.contains(current) ? current : (visible.first ?? current)
    }
}

// MARK: - TithePlansBlock / TithePlanCard

struct TithePlansBlock: View {
    let plans: [RedesignPlan]
    @Binding var selection: RedesignPlan
    let priceLabel: (RedesignPlan) -> String

    var body: some View {
        VStack(spacing: Metrics.gap) {
            ForEach(plans) { plan in
                TithePlanCard(
                    name: plan.name,
                    note: plan.note,
                    price: priceLabel(plan),
                    isSelected: selection == plan
                ) {
                    selection = plan
                }
            }
        }
    }

    enum Metrics {
        static let gap: CGFloat = 10 // "plans — VStack gap 10" (00-SHELL.md)
    }
}

/// One plan card. `Tithe Prototype.dc.html:1249-1262`: padding 20, radius 22, 1pt border;
/// selected fill `#F1F1EB` / ink `#1E1515` / note `rgba(43,31,20,0.66)`; unselected
/// transparent / ink `#F1F1EB` / border `rgba(245,241,234,0.24)` / note
/// `rgba(245,241,234,0.6)`.
struct TithePlanCard: View {
    let name: String
    let note: String
    let price: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: Metrics.gap) {
                VStack(alignment: .leading, spacing: Metrics.nameToNoteGap) {
                    Text(name)
                        .font(TitheTypography.labelMedium) // Medium 18
                        .foregroundStyle(ink)
                        .titheLineBox(.labelMedium)
                    Text(note)
                        .font(TitheTypography.subtitleSmall) // Roman 14
                        .foregroundStyle(noteInk)
                        .titheLineBox(.subtitleSmall)
                }
                Spacer(minLength: Metrics.gap)
                Text(price)
                    .font(TitheTypography.priceFigure) // Bold 26
                    .tracking(TitheTypography.RedesignTracking.priceFigure)
                    .foregroundStyle(ink)
                    .titheLineBox(.priceFigure)
            }
            .padding(Metrics.padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isSelected ? TitheColors.creamInk : Color.clear)
            .overlay(
                RoundedRectangle(cornerRadius: Metrics.radius)
                    .stroke(border, lineWidth: Metrics.borderWidth)
            )
            .clipShape(RoundedRectangle(cornerRadius: Metrics.radius))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private var ink: Color {
        isSelected ? TitheColors.ground : TitheColors.creamInk
    }

    private var noteInk: Color {
        isSelected
            ? TitheColors.inkLightMode.opacity(Metrics.selectedNoteOpacity)
            : TitheColors.creamInk.opacity(TitheOpacity.heavy) // 0.6 — exact match
    }

    private var border: Color {
        isSelected ? TitheColors.creamInk : TitheColors.creamInk.opacity(Metrics.unselectedBorderOpacity)
    }

    enum Metrics {
        static let padding: CGFloat = 20
        static let radius: CGFloat = 22 // new literal — not on the TitheRadius ladder (lg 20 / pill 24 neighbor it)
        static let borderWidth: CGFloat = 1
        static let gap: CGFloat = 8
        /// `Tithe Prototype.dc.html:342` — the plan card's own inner column is
        /// `gap:5px`.
        ///
        /// 2026-09-07 DATED CORRECTION (H-5, the attribution register). This
        /// stood at **18** — a measured nudge from iterations 1→3, when the
        /// build's card came out 76pt against the reference's 90 because the
        /// type had no line boxes and SwiftUI's default stacking rendered
        /// tighter than the reference's own row height. That nudge was
        /// correct for its moment and is SUPERSEDED: the 2026-09-03
        /// line-height round gave every rung its own `.titheLineBox(_:)` from
        /// 02-TOKENS §3's Line column, and `PaywallScreen`'s own `Metrics`
        /// block had its ad-hoc nudges removed then with exactly that
        /// reasoning. This one was missed, because it lives here rather than
        /// in the screen file.
        ///
        /// MEASURED, `reference/paywall.png` vs the build at 2x, cream-run
        /// scan at x=44pt with the gate's own crop: the reference's Annual
        /// card is **228.0..317.5 — 89.5pt**; the build's was
        /// **219.5..319.5 — 100.0pt**, 10.5pt too tall, and that overshoot is
        /// 32.3% of `paywall`'s whole diff (the 175-262pt band). The markup's
        /// own arithmetic agrees with the reference to within measurement:
        /// padding 20+20, border 1+1, and a left column of
        /// `18 x 1.32 + 5 + 14 x 1.4 = 48.36` gives 90.36pt.
        static let nameToNoteGap: CGFloat = 5
        /// `rgba(43,31,20,0.66)` — 0.66 matches `TitheOpacity.soft`'s numeric value, but that
        /// token's own doc comment scopes it to `creamInk`; applied here to `inkLightMode`
        /// instead (a different ink), so shipped as its own named literal rather than reusing
        /// `.soft` under a mismatched semantic, per the same "don't borrow a nearby token whose
        /// own contract doesn't match" discipline `gate-width-diagnosis.md` established.
        static let selectedNoteOpacity: Double = 0.66
        /// `rgba(245,241,234,0.24)` — new value, not on the central ladder (nearest named rungs
        /// `.hairline` 0.14 / `.hairlineStrong` 0.30, neither matches); ships as the measured
        /// literal, same reasoning `TitheWeightedChoiceBlock.Metrics.selectedLineOpacity`
        /// already used for its own off-ladder value.
        static let unselectedBorderOpacity: Double = 0.24
    }
}

#Preview("plans") {
    struct Demo: View {
        @State var selection: RedesignPlan = .annual
        var body: some View {
            TitheGroundScreen(ground: .dark, gutter: .dense) {
                TithePlansBlock(plans: RedesignPlan.allCases, selection: $selection) { $0.fallbackPrice }
            }
        }
    }
    return Demo()
}
