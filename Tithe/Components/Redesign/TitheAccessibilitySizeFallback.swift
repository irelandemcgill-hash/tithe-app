import SwiftUI

// MARK: - TitheAccessibilitySizeFallback
//
// H-3 residual (fix-round re-review, 2026-09-07). Three redesign screens
// measured as clipping at AX5 and were handed on as design decisions:
//
//   `fulfill`       "Confirm on my word" — the secondary CTA — cut off by the
//                   bottom frame edge; 5,359px of ink in the 836..874pt inset,
//                   first row 845.3pt.
//   `habHold`       12,920px in the same inset; the primary CTA and "End now"
//                   entirely below the frame.
//   `commitReview`  the slide control pushed to the frame's bottom edge.
//
// The binding rule is `05-VISUAL-VERIFICATION.md` §5's "Dynamic Type one step
// up does not clip" — all three are clean at XL and that line is met. AX5 is
// best-effort, and the house already has an answer for it, written after a
// 2026-07-06 QA finding on the money screen ("at AX5 the fixed layout clipped
// BOTH actions off-screen — a member at the largest type size could neither
// confirm nor decline"): `ExitGateBody` in `Tithe/Views/EarlyExitDecisionView.swift`
// keeps the designed layout at standard sizes and swaps to a
// `ScrollView` + `minHeight: geo.size.height` + `.scrollBounceBehavior(.basedOnSize)`
// at accessibility sizes, so the content becomes REACHABLE rather than
// truncated.
//
// This is that same shape, factored as a modifier because the three screens
// here are structurally unlike each other (a `TitheGroundScreen` content
// column, a `HabitsFlexColumn` Layout, and a bare `VStack` in a `ZStack`) and
// share no scaffold to put it in. The shipped `ExitGateBody` is NOT touched:
// it owns its own hero/headline/controls spacing and is on the money path.
//
// **The default rendering is unchanged by construction, not by measurement.**
// Below `isAccessibilitySize` the modifier returns `content` with nothing
// wrapped around it — no `ScrollView`, no `GeometryReader`, no frame. Every
// captured node in the programme renders at `.large`, so the pixel-neutrality
// of this change is a property of the code path, and the 0.00% diffs recorded
// in the polish-round report are a confirmation of it rather than the argument
// for it.
//
// Applied at exactly three sites, each named in
// `AccessibilitySizeFallbackPinTests`.

/// Keeps the designed layout at standard Dynamic Type sizes; at ACCESSIBILITY
/// sizes wraps the content in a scroll view that still fills the viewport when
/// the content happens to be short, so nothing is clipped and everything stays
/// reachable.
struct TitheAccessibilitySizeFallback: ViewModifier {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// The gate, as a named pure function rather than an inline condition, so
    /// the rule can be pinned without a view tree — and so the pin has
    /// something to mutate.
    ///
    /// It must stay `isAccessibilitySize`, i.e. `.accessibility1` and above.
    /// `05-VISUAL-VERIFICATION.md` §5's binding line is "Dynamic Type one step
    /// up does not clip" — one step up from `.large` is `.xLarge`, and the
    /// DESIGNED layout has to survive it. A gate that fired at `.xLarge` would
    /// swap the layout on the very size the checklist judges, and every
    /// XL rendering in the programme would move.
    enum Gate {
        static func usesFallback(_ size: DynamicTypeSize) -> Bool {
            size.isAccessibilitySize
        }
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        if Gate.usesFallback(dynamicTypeSize) {
            GeometryReader { geo in
                ScrollView(showsIndicators: false) {
                    content
                        // Mirrors `ExitGateBody.accessibilityLayout`: pin the
                        // content to the viewport when it fits, let it scroll
                        // past when it does not. Without this a short AX
                        // layout collapses to its natural height and the
                        // screen's own bottom-anchored blocks jump up.
                        .frame(minHeight: geo.size.height, alignment: .top)
                }
                // A layout that happens to fit should not bounce like a much
                // longer one — same call, same reason, as the exit gates.
                .scrollBounceBehavior(.basedOnSize)
            }
        } else {
            content
        }
    }
}

extension View {
    /// See `TitheAccessibilitySizeFallback`. No-op below
    /// `DynamicTypeSize.isAccessibilitySize`.
    func titheAccessibilitySizeFallback() -> some View {
        modifier(TitheAccessibilitySizeFallback())
    }
}
