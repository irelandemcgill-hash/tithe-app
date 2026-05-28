import SwiftUI

// MARK: - AmbientPresenceModifier

/// Warm color wash overlaid on the CommunityView background to communicate
/// the felt presence of friends in active sessions. Intensity scales with
/// the fraction of friends currently in session — zero active friends
/// leaves the background neutral; many active friends produces a barely
/// perceptible warmth on the canvas edge.
///
/// Design intent (the "social exit" pillar of the 2026 brand framework):
/// presence as ambient, not announced. No badges, no avatar rings, no
/// live-dot indicators on individual rows — those mechanics are exactly
/// what the Algorithm Audit critiques on competing platforms. Instead the
/// surface itself warms, the way a room warms when someone you know is
/// in the next chair.
///
/// Implementation:
/// - Single skye-tinted Color layer at 0.04 + intensity × 0.04 opacity
/// - Composited above the base TitheColors.background fill
/// - .ignoresSafeArea so the warmth reaches the edges
/// - 1.5s ease-in-out transition for the intensity change so the shift
///   reads as atmospheric rather than UI feedback
/// - Reduce Motion: instant change, no fade. Color-only changes are not
///   vestibular triggers, but honoring the system preference keeps the
///   ambient effect from feeling like animation at all.
struct AmbientPresenceModifier: ViewModifier {

    let isActive: Bool
    /// 0.0 (no friends in session) to 1.0 (all friends in session).
    /// Caller clamps; this modifier assumes valid input.
    let intensity: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                TitheColors.skye
                    .opacity(isActive ? warmthOpacity : 0)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                    .animation(
                        reduceMotion ? .none : .easeInOut(duration: 1.5),
                        value: isActive
                    )
                    .animation(
                        reduceMotion ? .none : .easeInOut(duration: 1.5),
                        value: intensity
                    )
            }
    }

    /// Opacity range chosen empirically against espressoDeep (dark) and
    /// cream (light) backgrounds: 0.04 is just below the visual threshold,
    /// 0.08 reads as a perceptible warmth without crossing into "tinted
    /// screen" territory. Cap matters — a runaway intensity would make
    /// the presence indicator louder than the content it sits behind.
    private var warmthOpacity: Double {
        let clamped = max(0, min(intensity, 1))
        return 0.04 + clamped * 0.04
    }
}

extension View {
    /// Apply the ambient presence warmth. See `AmbientPresenceModifier`.
    func ambientPresence(isActive: Bool, intensity: Double) -> some View {
        modifier(AmbientPresenceModifier(isActive: isActive, intensity: intensity))
    }
}
