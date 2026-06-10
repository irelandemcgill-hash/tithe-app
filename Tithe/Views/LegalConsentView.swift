import SwiftUI

/// Central legal-document URLs. Kept in one place so consent surfaces and the
/// Settings/Paywall legal links can't drift. Tithe's own docs mirror the values
/// hardcoded in `TermsOfServiceView`/`PrivacyPolicyView`; Dwolla's are the
/// processor's canonical legal pages (verify current before each release).
enum LegalLinks {
    static let titheTerms = URL(string: "https://takeyourtithe.com/terms")!
    static let tithePrivacy = URL(string: "https://takeyourtithe.com/privacy")!
    static let dwollaTerms = URL(string: "https://www.dwolla.com/legal/tos/")!
    static let dwollaPrivacy = URL(string: "https://www.dwolla.com/legal/privacy/")!
}

/// A checkbox-gated consent row: a tappable checkbox beside a free-form
/// disclosure (which may contain its own tappable legal links). Used to capture
/// the two end-user consents Dwolla/Nacha require for money movement —
/// Customer ToS acceptance (KYC screen) and ACH debit authorization (link-accounts
/// screen). The whole row is NOT a single Button so that inline link buttons in
/// `content` remain independently tappable.
///
/// `onDark` switches the checkbox palette for immersive dark backgrounds;
/// `onSuede` (takes precedence) switches it for the fixed-light suede grounds,
/// where adaptive colorScheme colors would flip illegible in system dark mode.
/// Palette table: TITHE-DESIGN-SYSTEM.md § Consent row.
struct TitheConsentRow<Content: View>: View {
    @Binding var isOn: Bool
    /// Plain-text version of the disclosure, read by VoiceOver as the toggle's label.
    let accessibilityLabel: String
    var onDark: Bool = false
    var onSuede: Bool = false
    @ViewBuilder var content: () -> Content

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(alignment: .top, spacing: TitheSpacing.sm) {
            Button { isOn.toggle() } label: { checkbox }
                .buttonStyle(.plain)
                .accessibilityLabel(accessibilityLabel)
                .accessibilityValue(isOn ? "Checked" : "Not checked")
                .accessibilityAddTraits(.isToggle)

            content()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var checkbox: some View {
        ZStack {
            RoundedRectangle(cornerRadius: TitheRadius.xs)
                .strokeBorder(isOn ? Color.clear : boxBorder, lineWidth: 1.5)
                .frame(width: 22, height: 22)

            if isOn {
                RoundedRectangle(cornerRadius: TitheRadius.xs)
                    .fill(boxFill)
                    .frame(width: 22, height: 22)
                    .overlay(
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(checkColor)
                    )
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .frame(width: TitheLayout.minTapTarget, height: TitheLayout.minTapTarget)
        .contentShape(Rectangle())
        .animation(TitheAnimation.motion(TitheAnimation.default, reduceMotion: reduceMotion), value: isOn)
    }

    // MARK: - Palette

    private var boxFill: Color {
        if onSuede { return TitheColors.espressoDeep }
        if onDark { return TitheColors.interactive }
        return colorScheme == .dark ? TitheColors.skye : TitheColors.rouge
    }

    private var boxBorder: Color {
        // Unselected checkbox stroke is a UI control — must hit 3:1 on suede.
        if onSuede { return TitheColors.inkControl }
        if onDark { return TitheColors.cream.opacity(TitheOpacity.light) }
        return colorScheme == .dark
            ? TitheColors.skye.opacity(TitheOpacity.faint)
            : Color.black.opacity(TitheOpacity.light)
    }

    private var checkColor: Color {
        if onSuede { return TitheColors.cream }
        if onDark { return TitheColors.espressoDeep }
        return colorScheme == .dark ? TitheColors.espressoDeep : .white
    }
}
