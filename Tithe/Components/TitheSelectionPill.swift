import SwiftUI

// MARK: - TitheSelectionPill

/// Reusable selection pill for multi-select and single-select UI patterns.
///
/// Used across onboarding (Intent, Redirect, FitnessConfig), quiz screens,
/// paywall plan cards, and anywhere a user chooses from a list of options.
///
/// Built-in:
/// - Haptic feedback on tap (light)
/// - Selected/deselected visual states with animation
/// - VoiceOver: `.isSelected` trait, contextual hint
/// - Brand-consistent styling (interactive accent on espressoDeep)
///
/// Usage:
/// ```swift
/// TitheSelectionPill(
///     isSelected: selected.contains(item),
///     action: { toggle(item) }
/// ) {
///     Text(item.title)
///         .font(TitheTypography.bodySmall)
/// }
/// ```
struct TitheSelectionPill<Content: View>: View {

    let isSelected: Bool
    let isDisabled: Bool
    let action: () -> Void
    @ViewBuilder let content: () -> Content

    /// Haptic style — `.light` for multi-select pills, `.medium` for single-select cards.
    var hapticStyle: UIImpactFeedbackGenerator.FeedbackStyle = .light

    /// When true, the entire pill fills with `interactive` color when selected.
    /// When false, only the border changes (card-style selection).
    var fillsOnSelect: Bool = true

    /// Optional accessibility hint override. Defaults to "Double tap to select/deselect".
    var accessibilityHintText: String?

    init(
        isSelected: Bool,
        isDisabled: Bool = false,
        hapticStyle: UIImpactFeedbackGenerator.FeedbackStyle = .light,
        fillsOnSelect: Bool = true,
        accessibilityHint: String? = nil,
        action: @escaping () -> Void,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.isSelected = isSelected
        self.isDisabled = isDisabled
        self.hapticStyle = hapticStyle
        self.fillsOnSelect = fillsOnSelect
        self.accessibilityHintText = accessibilityHint
        self.action = action
        self.content = content
    }

    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: hapticStyle).impactOccurred()
            action()
        } label: {
            content()
                // Disabled communication lives on the outer .opacity(0.4) alone.
                // The prior cream.opacity(isDisabled ? 0.4 : 0.7) multiplied
                // with the outer × 0.4 to give 0.16 effective alpha — a 3.6:1
                // contrast that fell below WCAG AA for normal text on a
                // disabled control that still rendered readable text. Keeping
                // foreground at cream.opacity(0.7) and letting the outer
                // opacity carry the disabled signal yields ~5.7:1.
                .foregroundColor(
                    isSelected && fillsOnSelect
                        ? TitheColors.espressoDeep
                        : TitheColors.cream.opacity(TitheOpacity.strong)
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(isSelected && fillsOnSelect ? TitheColors.interactive : .clear)
                .overlay(
                    RoundedRectangle(cornerRadius: TitheRadius.none)
                        .strokeBorder(
                            isSelected ? TitheColors.interactive : TitheColors.cream.opacity(0.25),
                            lineWidth: isSelected ? 1.5 : 1
                        )
                )
        }
        .disabled(isDisabled)
        .opacity(isDisabled ? TitheOpacity.disabled : TitheOpacity.full)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityValue(isDisabled ? "Unavailable" : "")
        .accessibilityHint(accessibilityHintText ?? defaultHint)
        .animation(TitheAnimation.quick, value: isSelected)
    }

    private var defaultHint: String {
        if isDisabled { return "Maximum selections reached" }
        return "Double tap to \(isSelected ? "deselect" : "select")"
    }
}

// MARK: - TitheSelectionCard

/// Card-style selection (used for Redirect, LinkAccounts destination cards).
/// Shows an indicator dot when selected instead of filling the background.
struct TitheSelectionCard<Content: View>: View {

    let isSelected: Bool
    let action: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            content()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(24)
                .background(TitheColors.espressoDeep)
                .overlay(
                    RoundedRectangle(cornerRadius: TitheRadius.none)
                        .strokeBorder(
                            isSelected ? TitheColors.interactive : TitheColors.cream.opacity(TitheOpacity.light),
                            lineWidth: isSelected ? 1.5 : 1
                        )
                )
                .overlay(alignment: .topTrailing) {
                    if isSelected {
                        Circle()
                            .fill(TitheColors.interactive)
                            .frame(width: 8, height: 8)
                            .padding(12)
                            .transition(.scale.combined(with: .opacity))
                            .accessibilityHidden(true)
                    }
                }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint("Double tap to select")
        .animation(TitheAnimation.default, value: isSelected)
    }
}

// MARK: - Preview

#Preview("Selection Pill") {
    ZStack {
        TitheColors.espressoDeep.ignoresSafeArea()
        VStack(spacing: 12) {
            TitheSelectionPill(isSelected: true, action: {}) {
                Text("Selected item")
                    .font(TitheTypography.bodySmall)
            }
            TitheSelectionPill(isSelected: false, action: {}) {
                Text("Unselected item")
                    .font(TitheTypography.bodySmall)
            }
            TitheSelectionPill(isSelected: false, isDisabled: true, action: {}) {
                Text("Disabled item")
                    .font(TitheTypography.bodySmall)
            }
        }
        .padding(32)
    }
}
