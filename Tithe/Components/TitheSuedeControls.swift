import SwiftUI

// MARK: - Suede shared controls
//
// The reusable selection / form / sheet controls of the suede design system.
// Canonical usage rules + per-use-case variation tables:
// .planning/audit-intake/TITHE-DESIGN-SYSTEM.md
//
// HARD RULE: every color in here is a FIXED suede token (ink ramp, faces,
// selection fills) — never an adaptive token (primaryText / surface /
// destructive). Suede grounds are always light; adaptive tokens would flip
// illegible in system dark mode.

// MARK: - SuedeRadioCard
//
// Single-choice option card with descriptions (use case: "pick one path").
// Face .62 unselected → skye fill selected; optional icon chip; 21pt radio
// whose unselected stroke meets the 3:1 UI minimum (inkControl).
// Used by: Choose your path (Screen6_Redirect), Link accounts destination
// choice (Screen9B), Starting Schedule intake options.
struct SuedeRadioCard<Content: View>: View {
    let isSelected: Bool
    var icon: String? = nil
    /// Icon tint when selected (founder R2: the chosen path's icon turns rouge).
    var selectedIconColor: Color? = nil
    /// Equalizes sibling card heights when descriptions wrap unevenly
    /// (founder R2: choose-path spacing). nil = natural height.
    var minContentHeight: CGFloat? = nil
    let action: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        Button {
            TitheHaptics.selection()
            action()
        } label: {
            HStack(spacing: 14) {
                if let icon {
                    ZStack {
                        RoundedRectangle(cornerRadius: 11)
                            .fill(TitheColors.skye.opacity(0.34))
                            .frame(width: 40, height: 40)
                        Image(systemName: icon)
                            .font(.system(size: 17, weight: .medium))
                            .foregroundColor(
                                isSelected ? (selectedIconColor ?? TitheColors.espressoDeep)
                                           : TitheColors.espressoDeep
                            )
                    }
                }

                content()

                Spacer(minLength: 8)

                // Radio indicator (unselected stroke must hit 3:1 — inkControl)
                ZStack {
                    Circle()
                        .strokeBorder(
                            isSelected ? TitheColors.espressoDeep : TitheColors.inkControl,
                            lineWidth: 1.5
                        )
                        .background(Circle().fill(isSelected ? TitheColors.espressoDeep : .clear))
                        .frame(width: 21, height: 21)
                    if isSelected {
                        Circle()
                            .fill(TitheColors.cream)
                            .frame(width: 7, height: 7)
                    }
                }
            }
            .frame(minHeight: minContentHeight)
            .padding(.vertical, 15)
            .padding(.horizontal, 16)
            .background(isSelected ? TitheColors.skye : TitheColors.suedeFace.opacity(0.62))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(
                        isSelected ? TitheColors.espressoDeep.opacity(0.55) : TitheColors.inkLine,
                        lineWidth: 1.5
                    )
            )
            .cornerRadius(16)
            .shadow(
                color: isSelected ? TitheColors.espressoDeep.opacity(0.12) : .clear,
                radius: 3, x: 0, y: 1
            )
        }
        .buttonStyle(.plain)
        .animation(TitheAnimation.default, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint("Double tap to choose this option")
    }
}

extension SuedeRadioCard {
    /// Convenience: the common title + optional subtitle body.
    init(
        title: String,
        subtitle: String? = nil,
        icon: String? = nil,
        selectedIconColor: Color? = nil,
        minContentHeight: CGFloat? = nil,
        isSelected: Bool,
        action: @escaping () -> Void
    ) where Content == SuedeRadioCardLabel {
        self.init(
            isSelected: isSelected,
            icon: icon,
            selectedIconColor: selectedIconColor,
            minContentHeight: minContentHeight,
            action: action
        ) {
            SuedeRadioCardLabel(title: title, subtitle: subtitle)
        }
    }
}

struct SuedeRadioCardLabel: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(TitheTypography.suedeCardTitle)
                .foregroundColor(TitheColors.espressoDeep)
            if let subtitle {
                Text(subtitle)
                    .font(Font.custom("Inter18pt-Regular", size: 13.8, relativeTo: .footnote))
                    .foregroundColor(TitheColors.ink70)
                    .lineSpacing(4)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: - SuedeField
//
// Form field for suede grounds (use case: identity / money forms): tracked
// kicker label above a face-surfaced input. Content slot carries the actual
// TextField/SecureField/DatePicker so behavior stays with the screen.
struct SuedeField<Content: View>: View {
    let label: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(label)
                .font(TitheTypography.suedeKicker)
                .tracking(2.2)
                .textCase(.uppercase)
                .foregroundColor(TitheColors.ink45)

            content()
                .font(TitheTypography.suedeSub)
                .foregroundColor(TitheColors.espressoDeep)
                .tint(TitheColors.espressoDeep)
                .padding(.vertical, 13)
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(TitheColors.suedeFace.opacity(0.62))
                .overlay(
                    RoundedRectangle(cornerRadius: TitheRadius.md)
                        .strokeBorder(TitheColors.inkLine, lineWidth: 1)
                )
                .cornerRadius(TitheRadius.md)
        }
    }
}

// MARK: - SuedeInfoSheet
//
// Light twin of TitheInfoSheet (which is dark-legacy): explainer sheet on the
// suede wash ground. Same API shape — title + bullet list.
struct SuedeInfoSheet: View {
    let title: String
    let bullets: [String]

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedeWash)

            VStack(spacing: 0) {
                Text(title)
                    .font(Font.custom("Figtree-ExtraBold", size: 24, relativeTo: .title2))
                    .tracking(-0.6)
                    .foregroundColor(TitheColors.espressoDeep)
                    .multilineTextAlignment(.center)
                    .padding(.top, 40)

                VStack(alignment: .leading, spacing: 16) {
                    ForEach(bullets, id: \.self) { bullet in
                        HStack(alignment: .top, spacing: 12) {
                            Circle()
                                .fill(TitheColors.rouge)
                                .frame(width: 6, height: 6)
                                .padding(.top, 7)
                            Text(bullet)
                                .font(TitheTypography.suedeSub)
                                .foregroundColor(TitheColors.ink70)
                                .lineSpacing(5)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(.horizontal, 32)
                .padding(.top, 28)

                Spacer()

                Button(action: { dismiss() }) {
                    Text("Close")
                        .font(Font.custom("Inter18pt-Medium", size: 14.5, relativeTo: .callout))
                        .foregroundColor(TitheColors.ink70)
                        .frame(minHeight: 44)
                }
                .padding(.bottom, 28)
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview("SuedeRadioCard") {
    ZStack {
        TitheSuedeBackground()
        VStack(spacing: 10) {
            SuedeRadioCard(title: "Fitness", subtitle: "Your attention protects your health goals.", icon: "figure.run", isSelected: true) {}
            SuedeRadioCard(title: "Future", subtitle: "Every distraction becomes a deposit.", icon: "building.columns.fill", isSelected: false) {}
        }
        .padding(.horizontal, 22)
    }
}

#Preview("SuedeField") {
    ZStack {
        TitheSuedeBackground(ground: TitheColors.suedeWash)
        VStack(spacing: 16) {
            SuedeField(label: "Legal address") { TextField("123 Main St", text: .constant("")) }
            SuedeField(label: "City") { TextField("Brooklyn", text: .constant("Brooklyn")) }
        }
        .padding(.horizontal, 22)
    }
}

#Preview("SuedeInfoSheet") {
    SuedeInfoSheet(title: "What Tithe reads", bullets: [
        "Step count during active sessions.",
        "Active calories during active sessions.",
        "Nothing else. No heart rate, no sleep, no location.",
    ])
}
