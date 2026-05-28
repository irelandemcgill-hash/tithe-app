import SwiftUI

// MARK: - TitheOnboardingScreen

/// Template wrapper for always-dark onboarding and immersive screens.
///
/// Provides the standard Tithe onboarding layout:
/// - `espressoDeep` full-bleed background
/// - Staggered fade-in animation
/// - No safe area insets (edge-to-edge)
///
/// Usage:
/// ```swift
/// TitheOnboardingScreen {
///     Spacer().frame(height: 120)
///
///     Text("Headline")
///         .font(TitheTypography.headlineMedium)
///         .foregroundColor(TitheColors.cream)
///
///     Spacer()
///
///     TitheContinueButton(title: "Continue") {
///         state.advance()
///     }
///     .padding(.horizontal, 32)
///     .padding(.bottom, 60)
/// }
/// ```
struct TitheOnboardingScreen<Content: View>: View {

    @ViewBuilder let content: () -> Content

    /// Controls fade-in. Toggles to `true` on appear.
    @State private var contentVisible = false

    /// Fade-in delay in seconds. Default 0.2.
    var fadeDelay: Double = 0.2

    /// Fade-in duration in seconds. Default 0.6.
    var fadeDuration: Double = 0.6

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            TitheColors.espressoDeep.ignoresSafeArea()

            VStack(spacing: 0) {
                content()
            }
            .opacity(contentVisible ? 1 : 0)
        }
        .onAppear {
            // Reduce Motion: show content immediately. The fade itself is
            // opacity-only and compositor-safe, but the delay forces a wait
            // that users with vestibular sensitivity or impatience don't
            // benefit from. Honoring the system setting respects both.
            if reduceMotion {
                contentVisible = true
                return
            }
            withAnimation(.easeOut(duration: fadeDuration).delay(fadeDelay)) {
                contentVisible = true
            }
        }
    }
}

// MARK: - View Modifiers

/// Convenience modifier for the standard onboarding fade-in animation.
/// Use when `TitheOnboardingScreen` wrapper isn't appropriate (e.g., modal content).
struct TitheFadeInModifier: ViewModifier {
    @State private var visible = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let delay: Double
    let duration: Double

    func body(content: Content) -> some View {
        content
            .opacity(visible ? 1 : 0)
            .onAppear {
                if reduceMotion {
                    visible = true
                    return
                }
                withAnimation(.easeOut(duration: duration).delay(delay)) {
                    visible = true
                }
            }
    }
}

extension View {
    /// Apply the standard Tithe fade-in animation.
    func titheFadeIn(delay: Double = 0.2, duration: Double = 0.6) -> some View {
        modifier(TitheFadeInModifier(delay: delay, duration: duration))
    }
}

// MARK: - Preview

#Preview {
    TitheOnboardingScreen {
        Spacer().frame(height: 120)

        Text("Screen Title")
            .font(TitheTypography.headlineMedium)
            .foregroundColor(TitheColors.cream)
            .multilineTextAlignment(.center)

        Spacer().frame(height: 12)

        Text("Supporting copy that explains\nwhat this screen is about.")
            .font(TitheTypography.bodySmall)
            .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
            .multilineTextAlignment(.center)

        Spacer()

        TitheContinueButton(title: "Continue") {}
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
    }
}
