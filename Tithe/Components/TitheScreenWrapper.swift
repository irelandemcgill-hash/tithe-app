import SwiftUI

// MARK: - TitheOnboardingScreen

/// Template wrapper for always-dark onboarding and immersive screens.
/// LIVE: used by the three values-quiz screens (QuizScreen1/2/3), reached
/// via Settings → Worthy Habits → "Retake values quiz". (2026-07 audit note:
/// an automated dead-code scan misflagged this — the compiler disagreed.)
///
/// Provides the standard Tithe onboarding layout:
/// - `espressoDeep` full-bleed background
/// - Staggered fade-in animation
/// - No safe area insets (edge-to-edge)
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

