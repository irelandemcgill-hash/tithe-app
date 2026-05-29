import SwiftUI

// MARK: - FoundingAcknowledgmentView
//
// Full-screen interstitial shown once to founding-member users when they
// first reach the authenticated TabView. Per locked CMO surface design:
//
//   - Deep espresso canvas (weight, not welcome — skye blue reads as
//     welcoming; espresso reads as acknowledging)
//   - Single line of display typography, centered
//   - Canonical string: "you're here early. we'll remember that."
//     (contracted form, per `04_execution_doc.md` line 102; the spelled-out
//     variant in `01_first_90_days.md` line 219 was a draft variation
//     that did not get harmonized)
//   - Gesture-initiated dismiss only — tap anywhere on the canvas OR
//     a slow upward swipe. NO timed auto-dismiss (the brand refuses the
//     micro-notification pattern). NO "Continue" button (instructional
//     copy is the wrong register).
//   - The user controls the duration. They can sit with it as long as
//     they want or move through in two seconds. The restraint is the
//     luxury.
//
// VoiceOver consideration: VoiceOver users cannot perceive the swipe-up
// gesture the same way sighted users can. The view exposes the dismiss
// action via `.accessibilityAction(.escape)` (the standard two-finger
// Z gesture in VoiceOver) and a named custom action so the dismiss is
// discoverable through the rotor. The full container reads as a single
// element so the user hears the string as one phrase, not navigates
// through children.

struct FoundingAcknowledgmentView: View {

    /// Closure fired when the user dismisses the acknowledgment via tap,
    /// swipe, or accessibility action. The caller is responsible for
    /// flipping `FoundingMemberKeys.hasSeenAcknowledgment` to `true` and
    /// dismissing the cover.
    let onDismiss: () -> Void

    /// The canonical string. Held as a constant property rather than a
    /// `Text` literal at the call site so it remains the single source of
    /// truth referenced by both the visual render and the accessibility
    /// label.
    private static let canonicalString = "you're here early. we'll remember that."

    var body: some View {
        ZStack {
            // Espresso canvas — weight, not welcome
            TitheColors.espressoDeep
                .ignoresSafeArea()

            // The line itself. Display typography, centered.
            Text(Self.canonicalString)
                .font(TitheTypography.displaySmall)
                .foregroundColor(TitheColors.warmWhite)
                .multilineTextAlignment(.center)
                .padding(.horizontal, TitheSpacing.xxxl)
                .accessibilityHidden(true)
        }
        // Tap anywhere on the canvas dismisses. `.contentShape(Rectangle())`
        // on the ZStack ensures the entire canvas (not just the text frame)
        // is hit-testable.
        .contentShape(Rectangle())
        .onTapGesture(perform: onDismiss)
        // Slow upward swipe (>50pt vertical translation) also dismisses,
        // providing a second affordance for users who instinctively reach
        // for a swipe-up motion before tapping. The 50pt threshold matches
        // iOS's typical drag-confirmation distance.
        .gesture(
            DragGesture(minimumDistance: 20)
                .onEnded { value in
                    if value.translation.height < -50 {
                        onDismiss()
                    }
                }
        )
        // Accessibility: collapse children into a single element so VoiceOver
        // hears the canonical string as one utterance, not as separate text
        // and canvas elements. The string itself is exposed via the label,
        // not the inner Text element (which is `accessibilityHidden`).
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.canonicalString)
        .accessibilityHint("Tap or swipe up to continue.")
        // `.escape` is the standard VoiceOver dismiss gesture (two-finger Z).
        // The named action makes the dismiss discoverable through the
        // VoiceOver rotor for users who do not know the Z gesture.
        .accessibilityAction(.escape, onDismiss)
        .accessibilityAction(named: "Continue", onDismiss)
        .accessibilityAddTraits(.isButton)
    }
}

#Preview {
    FoundingAcknowledgmentView(onDismiss: {})
}
