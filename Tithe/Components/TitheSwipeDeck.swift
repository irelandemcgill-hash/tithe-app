import SwiftUI

// MARK: - TitheSwipeDeckCard

/// One card in a `TitheSwipeDeck`. Two cards is the deck's design range — the
/// comp's `hasSwipeCards` grammar (`Tithe Prototype.dc.html`, the `fitnessExit`
/// and `obDebtSettle` nodes) never shows more, and neither does anything
/// queued to consume this component (Tabs & Surfaces Task 4's obDebtSettle
/// deck).
///
/// Three content slots, matching the comp's `card.name` / `card.value` /
/// `card.line`: `title` (the card's name, shown ONLY as the external
/// selected-name caption below the deck — see `cardView`'s dated comment),
/// an OPTIONAL bold `value` (a big standalone figure — fitnessExit's
/// "1,500 steps" / "3h", or obDebtSettle's likely "$50"), and `subtitle`
/// (the supporting caption sentence). `value` stays optional, not because
/// any current caller omits it (both of `FitnessExitDecisionView`'s cards
/// pass one as of the 2026-09-01 §L.1 correction), but because a future
/// card shape with no standalone figure — prose folded entirely into
/// `subtitle` — is still a legitimate composition this component should
/// support without a caller having to invent a placeholder value.
struct TitheSwipeDeckCard: Identifiable, Equatable {
    let id: Int
    let icon: String
    let title: String
    let value: String?
    let subtitle: String

    /// 2026-09-01, Tabs & Surfaces Task 4 (obDebtSettle). The authority node
    /// for that screen (`node-obDebtSettle.html` dc-tpl 151/157) adds a
    /// delta on top of the otherwise byte-identical card shape Task 6
    /// confirmed at review: EACH card carries its own FIXED icon tint — a
    /// neutral chip for "Carry it forward", a cream chip for "Give
    /// instead" — independent of which card is selected. fitnessExit's two
    /// cards have no such per-card identity; both still use the
    /// SELECTION-driven neutral/skye tinting `cardView` already had. Both
    /// fields default to `nil`, which preserves that existing
    /// selection-driven behavior exactly — fitnessExit's construction of
    /// this type is unmodified by this addition.
    let iconColor: Color?
    let iconChipBackground: Color?

    init(
        id: Int, icon: String, title: String, value: String? = nil, subtitle: String,
        iconColor: Color? = nil, iconChipBackground: Color? = nil
    ) {
        self.id = id
        self.icon = icon
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.iconColor = iconColor
        self.iconChipBackground = iconChipBackground
    }
}

// MARK: - TitheSwipeDeck

/// The comp's swipeable 2-card deck grammar (`hasSwipeCards` in
/// `Tithe Prototype.dc.html`): a horizontal card stack, drag-to-swipe between
/// cards, tap any card to select it directly, and a dot indicator below.
///
/// Built for `FitnessExitDecisionView`'s DECISION state (Tabs & Surfaces
/// Task 6, spec J.1) and designed to be consumed AS-IS by `obDebtSettle`'s
/// Carry-it-forward / Give-instead deck (Task 4) — the two screens share
/// this exact interaction grammar with different card content and different
/// confirm routing, so the cards and the selection binding are ALL this view
/// owns. The confirm CTA — its label, whether it's enabled, and what tapping
/// it does — is the caller's business; this component never fires a
/// completion action on its own, only a selection change.
///
/// DIVERGENCE FROM THE COMP, DELIBERATE AND FLAGGED: the comp's `swipeIndex`
/// defaults to `0` — the first card is pre-selected on arrival and its CTA
/// ("Continue") is live immediately. This component instead takes
/// `selectedIndex: Binding<Int?>` and starts at whatever the caller passes
/// in — `FitnessExitDecisionView` passes `nil`, preserving the outgoing
/// single-card screen's existing safety invariant (confirm disabled,
/// "Select an option") on what is still a consequence-bearing decision even
/// though the deck itself is chrome. A caller that wants the comp's literal
/// auto-selected-first-card behavior seeds the binding with `0` instead;
/// nothing here forces either choice. Per Task 6's plan text this is a
/// plan-time judgment call, not a founder ruling — flagged for gate-walk
/// confirmation, not shipped as settled fact.
///
/// AX5 (accessibility Dynamic Type sizes): the horizontal carousel's cards
/// are a fixed width so neighboring cards can partially peek per the comp's
/// own visual grammar — copy at AX sizes would clip inside that fixed width,
/// the same class of defect `ExitGateBody`'s accessibility fallback exists
/// to prevent (see `EarlyExitDecisionView.swift`). Below
/// `dynamicTypeSize.isAccessibilitySize` this renders the swipeable stack;
/// at or above it, the SAME cards render full-width and stacked vertically —
/// tap-to-select only, no drag needed since nothing is off-screen to swipe
/// to. This is the pre-deck `optionCard` layout this component replaces,
/// in spirit: any host screen's enclosing `ScrollView` (both
/// `FitnessExitDecisionView` and the `obDebtSettle` comp node use one)
/// carries the vertical overflow from there.
///
/// VoiceOver / swipe alternative: both cards stay in the view hierarchy at
/// all times regardless of which is centered (dimmed and scaled down, never
/// removed or `.accessibilityHidden`), so VoiceOver's standard next-element
/// navigation reaches both without needing to perform the drag gesture —
/// double-tapping a focused card selects it, exactly like tapping it
/// visually. The drag gesture is therefore an accelerator, not the only
/// path to any card.
struct TitheSwipeDeck: View {

    let cards: [TitheSwipeDeckCard]
    @Binding var selectedIndex: Int?

    /// Fired whenever selection changes, whether by a settled swipe or a
    /// direct tap — callers never need to distinguish how the member
    /// arrived at a choice.
    var onSelect: ((Int) -> Void)?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @GestureState private var dragTranslation: CGFloat = 0
    @State private var isDragging = false

    private let cardWidth: CGFloat = 230
    private let cardHeight: CGFloat = 210
    private let swipeThreshold: CGFloat = 60

    init(cards: [TitheSwipeDeckCard], selectedIndex: Binding<Int?>, onSelect: ((Int) -> Void)? = nil) {
        self.cards = cards
        self._selectedIndex = selectedIndex
        self.onSelect = onSelect
    }

    /// The card currently centered in the stack — the selection if one has
    /// been made, otherwise the first card, matching the comp's initial
    /// `swipeIndex: 0` for POSITION purposes only (see the type doc: this is
    /// NOT treated as an implicit selection).
    private var centeredIndex: Int {
        selectedIndex ?? 0
    }

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            accessibilityStack
        } else {
            VStack(spacing: 18) {
                swipeableStack
                selectedNameCaption
                indicatorRow
            }
        }
    }

    // MARK: - Standard: swipeable horizontal stack

    private var swipeableStack: some View {
        ZStack {
            ForEach(cards) { card in
                cardView(card, isCentered: card.id == centeredIndex)
                    .offset(x: offsetX(for: card))
                    .scaleEffect(scale(for: card))
                    .opacity(opacity(for: card))
                    .animation(isDragging ? nil : TitheAnimation.motion(.easeOut(duration: 0.26), reduceMotion: reduceMotion), value: selectedIndex)
                    .onTapGesture { select(card.id) }
            }
        }
        .frame(height: cardHeight)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 10)
                .updating($dragTranslation) { value, state, _ in
                    state = value.translation.width
                }
                .onChanged { _ in isDragging = true }
                .onEnded { value in
                    isDragging = false
                    settle(dragWidth: value.translation.width)
                }
        )
    }

    private func offsetX(for card: TitheSwipeDeckCard) -> CGFloat {
        let rel = relativePosition(for: card)
        return rel * cardWidth
    }

    private func scale(for card: TitheSwipeDeckCard) -> CGFloat {
        max(0.82, 1 - abs(relativePosition(for: card)) * 0.16)
    }

    private func opacity(for card: TitheSwipeDeckCard) -> Double {
        max(0.32, 1 - abs(relativePosition(for: card)) * 0.62)
    }

    private func relativePosition(for card: TitheSwipeDeckCard) -> CGFloat {
        let liveDrag = isDragging ? dragTranslation / cardWidth : 0
        return CGFloat(card.id - centeredIndex) - liveDrag
    }

    private func settle(dragWidth: CGFloat) {
        select(Self.settledIndex(
            current: centeredIndex,
            dragWidth: dragWidth,
            cardCount: cards.count,
            threshold: swipeThreshold
        ))
    }

    /// Pure threshold logic for where a drag lands, hoisted static (same
    /// rationale as `FitnessExitDecisionView.carriedDailyGap`) so the 60pt
    /// swipe threshold — matching the comp's `swipeUp` handler verbatim
    /// (`Tithe Prototype.dc.html`) — is pinned by a plain unit test without
    /// hosting a view or simulating a drag gesture.
    static func settledIndex(current: Int, dragWidth: CGFloat, cardCount: Int, threshold: CGFloat) -> Int {
        guard cardCount > 0 else { return current }
        let maxIndex = cardCount - 1
        if dragWidth < -threshold {
            return min(maxIndex, current + 1)
        } else if dragWidth > threshold {
            return max(0, current - 1)
        }
        return current
    }

    private func select(_ id: Int) {
        withAnimation(TitheAnimation.motion(.easeOut(duration: 0.26), reduceMotion: reduceMotion)) {
            selectedIndex = id
        }
        onSelect?(id)
    }

    // MARK: - Card content (shared between both layouts)

    /// 2026-09-01 §L.1 CORRECTION (Tabs & Surfaces Task 6 fix round): no
    /// longer prints `card.title` as a visible line inside the card box.
    /// The All-Flows authority node's own DOM (`node-fitnessExit.html`
    /// dc-tpl 150) has exactly icon + big value + one caption line inside
    /// each card — the card's NAME appears only once, below the deck, as
    /// the selected-card caption (`selectedNameCaption`, unchanged by this
    /// correction). This affects both consumers of this shared component
    /// identically (fitnessExit today, `obDebtSettle` per Task 4), which is
    /// the point of fixing it here rather than only in the caller.
    ///
    /// VoiceOver stays whole: `.accessibilityElement(children: .combine)`
    /// would have silently DROPPED the title from the accessible content
    /// the moment its `Text` stopped being a visible child — sighted users
    /// can still infer a card's identity from its icon/value/caption plus
    /// the (visually adjacent, if accessibility-hidden) caption below, but
    /// a VoiceOver user landing directly on a card via swipe-navigation has
    /// no such adjacent context. Replaced with an explicit, hand-composed
    /// `.accessibilityLabel` that states the title FIRST regardless of
    /// what's visually drawn — native accessibility behavior outranking
    /// the node's literal (accessibility-silent) markup, per K.10.
    private func cardView(_ card: TitheSwipeDeckCard, isCentered: Bool) -> some View {
        let isSelected = selectedIndex == card.id
        return VStack(alignment: .leading, spacing: 6) {
            Image(systemName: card.icon)
                .font(.system(size: 18))
                .foregroundColor(card.iconColor ?? (isSelected ? TitheColors.immersiveInteractive : TitheColors.immersiveSubtle))
                .frame(width: 36, height: 36)
                .background(Circle().fill(card.iconChipBackground ?? TitheColors.immersiveBackground.opacity(0.4)))

            Spacer(minLength: 12)

            if let value = card.value {
                Text(value)
                    .font(TitheTypography.headlineLarge)
                    .foregroundColor(TitheColors.immersiveText)
            }

            Text(card.subtitle)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.immersiveSubtle)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(width: cardWidth, height: cardHeight, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: TitheSpacing.radiusLg)
                .fill(TitheColors.immersiveSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: TitheSpacing.radiusLg)
                        .stroke(isSelected ? TitheColors.immersiveInteractive : Color.clear, lineWidth: 1.5)
                )
                .shadow(color: Color.black.opacity(isCentered ? 0.3 : 0), radius: 20, y: 12)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.accessibilityLabel(for: card))
        .accessibilityAddTraits(.isButton)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint("Double tap to select this option")
    }

    /// The composed VoiceOver label for a card whose `title` is no longer a
    /// visible child of `cardView` — see that function's dated comment.
    /// Static and pure so it's directly testable without hosting a view.
    static func accessibilityLabel(for card: TitheSwipeDeckCard) -> String {
        if let value = card.value {
            return "\(card.title). \(value). \(card.subtitle)"
        }
        return "\(card.title). \(card.subtitle)"
    }

    // MARK: - Selected-name caption (comp's `swipeSelectedName`)

    private var selectedNameCaption: some View {
        Text(selectedIndex != nil ? cards[safe: centeredIndex]?.title ?? "" : " ")
            .font(TitheTypography.labelLarge)
            .foregroundColor(TitheColors.immersiveText)
            .opacity(selectedIndex != nil ? 1 : 0)
            .accessibilityHidden(true)
    }

    // MARK: - Dot indicator

    private var indicatorRow: some View {
        HStack(spacing: 7) {
            ForEach(cards) { card in
                RoundedRectangle(cornerRadius: 3)
                    .fill(card.id == centeredIndex ? TitheColors.immersiveInteractive : TitheColors.immersiveSubtle.opacity(0.4))
                    .frame(width: card.id == centeredIndex ? 20 : 6, height: 6)
                    .animation(TitheAnimation.motion(.easeOut(duration: 0.2), reduceMotion: reduceMotion), value: selectedIndex)
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: - AX5 fallback: full-width vertical stack, tap-to-select only

    private var accessibilityStack: some View {
        VStack(spacing: 16) {
            ForEach(cards) { card in
                accessibilityCard(card)
            }
        }
    }

    private func accessibilityCard(_ card: TitheSwipeDeckCard) -> some View {
        let isSelected = selectedIndex == card.id
        return Button {
            select(card.id)
        } label: {
            HStack(alignment: .top, spacing: 16) {
                Image(systemName: card.icon)
                    .font(.system(size: 22))
                    .foregroundColor(card.iconColor ?? (isSelected ? TitheColors.immersiveInteractive : TitheColors.immersiveSubtle))
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 6) {
                    if let value = card.value {
                        Text(value)
                            .font(TitheTypography.headlineLarge)
                            .foregroundColor(TitheColors.immersiveText)
                    }

                    Text(card.title)
                        .font(TitheTypography.labelLarge)
                        .foregroundColor(TitheColors.immersiveText)

                    Text(card.subtitle)
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.immersiveSubtle)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                    .fill(TitheColors.immersiveSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                            .stroke(isSelected ? TitheColors.immersiveInteractive : Color.clear, lineWidth: 1.5)
                    )
            )
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint("Double tap to select this option")
    }
}

// MARK: - Safe subscript

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
