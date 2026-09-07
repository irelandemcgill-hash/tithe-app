import SwiftUI

// MARK: - TitheArrowGlyph
//
// H-2 (whole-branch review, 2026-09-07). `TitheOnboardingSpineChrome` drew
// `Image(systemName: "chevron.left")` for the back control on all 23 spine
// screens. The ground truth draws a **Lucide `arrow-left`** — an arrow with a
// shaft, not a bare chevron. The `appSelection` and `charityPicker`
// side-by-sides show it plainly: reference `←`, build `‹`.
//
// Source, read directly before writing this file (not from a paraphrase),
// `Tithe Prototype.dc.html:97`, inside the spine chrome's own
// `<sc-if value="{{ showBack }}">` back button:
//
//     <svg width="20" height="20" viewBox="0 0 24 24" fill="none"
//          stroke="currentColor" stroke-width="1.7"
//          stroke-linecap="round" stroke-linejoin="round">
//       <path d="M19 12H5M11 18l-6-6 6-6"/>
//     </svg>
//
// The same 24-box path appears seven times across the corpus
// (`Tithe Habits.dc.html:41`, `Tithe Permissions.dc.html:38`,
// `Tithe Prototype.dc.html:97`, `Tithe Tabs.dc.html:809/839/903/976` — the
// Tabs occurrences render it at 21 rather than 20), so the shape is written
// once here in the SVG's own 0–24 coordinate space and scaled by
// `rect.width / 24`, exactly the way `TitheTabGlyph` ports the four tab SVGs.
//
// **Stroke width is SCALED, and that is a deliberate difference from
// `TitheTabBar.Metrics.glyphStrokeWidth`.** An SVG `stroke-width` is in
// user-space units, so a `stroke-width="1.7"` inside a 24-unit viewBox drawn
// into a 20pt viewport renders at `1.7 × 20/24 = 1.4167pt`, not 1.7pt.
// `TitheTabBar` passes its own `1.5` through unscaled (its 23pt box would give
// 1.4375) — a pre-existing ~0.06pt divergence in that file, REPORTED here and
// deliberately not changed under this finding, since touching it would move
// every tab-bar screen for a reason unrelated to H-2.
enum TitheArrowGlyph {

    /// The Lucide `arrow-left` path `M19 12H5M11 18l-6-6 6-6`, in the SVG's own
    /// 0–24 space:
    /// * `M19 12 H5` — the shaft, right to left along the vertical centre.
    /// * `M11 18 l-6 -6 l6 -6` — the head: down-right point, up-left to the
    ///   shaft's tip at (5, 12), then up-right. Drawn as a single open
    ///   two-segment subpath so `lineJoin: .round` rounds the point, which is
    ///   what `stroke-linejoin="round"` does in the source.
    struct Left: Shape {
        func path(in rect: CGRect) -> Path {
            let s = rect.width / 24
            var p = Path()
            p.move(to: CGPoint(x: 19 * s, y: 12 * s))
            p.addLine(to: CGPoint(x: 5 * s, y: 12 * s))
            p.move(to: CGPoint(x: 11 * s, y: 18 * s))
            p.addLine(to: CGPoint(x: 5 * s, y: 12 * s))
            p.addLine(to: CGPoint(x: 11 * s, y: 6 * s))
            return p
        }
    }

    /// The Lucide `chevron-left` path `M15 18l-6-6 6-6` (the corpus also writes
    /// it lowercase, `m15 18-6-6 6-6` — the same curve), in the SVG's own 0–24
    /// space: a bare two-segment open polyline from (15, 18) to the point at
    /// (9, 12) and back up to (15, 6). **No shaft** — that single fact is what
    /// separates it from `Left` above, and is what `BackGlyphPinTests` measures
    /// (6 viewBox units of width against the arrow's 14).
    ///
    /// Ported 2026-09-07 (glyph-metrics round) for the six back controls whose
    /// own markup draws this shape rather than the arrow — each cited at its
    /// call site and in `BackGlyphPinTests.chevronSites`. They previously drew
    /// SF Symbols' `chevron.left`, which is the right family and the wrong
    /// metrics: measured at 20pt it draws a 9.67 × 17.00pt ink box where these
    /// sources want 6.33 × 11.33.
    struct ChevronLeft: Shape {
        func path(in rect: CGRect) -> Path {
            let s = rect.width / 24
            var p = Path()
            p.move(to: CGPoint(x: 15 * s, y: 18 * s))
            p.addLine(to: CGPoint(x: 9 * s, y: 12 * s))
            p.addLine(to: CGPoint(x: 15 * s, y: 6 * s))
            return p
        }
    }

    /// The Lucide `arrow-right` path `M5 12h14M13 6l6 6-6 6`, in the SVG's own
    /// 0–24 space — `Left` mirrored: the shaft left-to-right along the vertical
    /// centre, then the head as a single open two-segment subpath so
    /// `stroke-linejoin="round"` rounds its point.
    ///
    /// Ported 2026-09-07 (glyph-metrics round) for `PermissionsScreen`'s
    /// "Later" affordance (`Tithe Permissions.dc.html:42`), which drew SF
    /// `arrow.right` at `.system(size: 15)`.
    struct Right: Shape {
        func path(in rect: CGRect) -> Path {
            let s = rect.width / 24
            var p = Path()
            p.move(to: CGPoint(x: 5 * s, y: 12 * s))
            p.addLine(to: CGPoint(x: 19 * s, y: 12 * s))
            p.move(to: CGPoint(x: 13 * s, y: 6 * s))
            p.addLine(to: CGPoint(x: 19 * s, y: 12 * s))
            p.addLine(to: CGPoint(x: 13 * s, y: 18 * s))
            return p
        }
    }

    /// `stroke-width="1.7"` in the 24-unit viewBox, resolved for a glyph drawn
    /// into a `size`-point box, with the source's own round cap and join.
    static func strokeStyle(forGlyphSize size: CGFloat) -> StrokeStyle {
        strokeStyle(forGlyphSize: size, strokeWidthInViewBox: Metrics.strokeWidthInViewBox)
    }

    /// The same resolution for a source whose own `stroke-width` is not 1.7.
    /// The corpus's chevron back controls are drawn at **1.6** on four of the
    /// six sites and 1.7 on the other two, so the width is a per-site value
    /// read at the source rather than a constant — see `Metrics`' two named
    /// widths and each call site's citation.
    static func strokeStyle(forGlyphSize size: CGFloat,
                            strokeWidthInViewBox width: CGFloat) -> StrokeStyle {
        StrokeStyle(
            lineWidth: width * size / Metrics.viewBox,
            lineCap: .round,
            lineJoin: .round
        )
    }

    enum Metrics {
        static let viewBox: CGFloat = 24
        static let strokeWidthInViewBox: CGFloat = 1.7
        /// `stroke-width="1.6"` — the width the four session/statement chevron
        /// back controls are drawn at (`Tithe Manifesto.dc.html:49`,
        /// `Tithe Shield.dc.html:110`, `Tithe Commit Flow.dc.html:146/172/240`).
        static let chevronStrokeWidthInViewBox: CGFloat = 1.6
    }
}

// MARK: - TitheBackGlyph

/// The back control's glyph, ready to drop into a tap target. Kept as a view
/// rather than left as a bare `Shape` so no call site can pick its own stroke
/// width — the H-2 defect was exactly a per-call-site choice of symbol.
struct TitheBackGlyph: View {
    var size: CGFloat
    var ink: Color

    var body: some View {
        TitheArrowGlyph.Left()
            .stroke(style: TitheArrowGlyph.strokeStyle(forGlyphSize: size))
            .foregroundStyle(ink)
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

// MARK: - TitheChevronBackGlyph

/// The bare-chevron back control's glyph — the six sites whose own markup draws
/// Lucide `chevron-left` rather than `arrow-left`. Same reasoning as
/// `TitheBackGlyph`: a view, not a bare `Shape`, so no call site can pick its
/// own stroke width or substitute an SF Symbol. `strokeWidthInViewBox` is a
/// parameter because the corpus genuinely draws this glyph at two widths (1.6
/// and 1.7) — each call site passes its own source's value.
struct TitheChevronBackGlyph: View {
    var size: CGFloat
    var strokeWidthInViewBox: CGFloat
    var ink: Color

    var body: some View {
        TitheArrowGlyph.ChevronLeft()
            .stroke(style: TitheArrowGlyph.strokeStyle(forGlyphSize: size,
                                                       strokeWidthInViewBox: strokeWidthInViewBox))
            .foregroundStyle(ink)
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

// MARK: - TitheForwardGlyph

/// The forward affordance's glyph (Lucide `arrow-right`). Same construction as
/// `TitheBackGlyph` — see that type for why this is a view rather than a shape.
struct TitheForwardGlyph: View {
    var size: CGFloat
    var strokeWidthInViewBox: CGFloat = TitheArrowGlyph.Metrics.strokeWidthInViewBox
    var ink: Color

    var body: some View {
        TitheArrowGlyph.Right()
            .stroke(style: TitheArrowGlyph.strokeStyle(forGlyphSize: size,
                                                       strokeWidthInViewBox: strokeWidthInViewBox))
            .foregroundStyle(ink)
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

#Preview("Back glyph") {
    VStack(spacing: 24) {
        TitheBackGlyph(size: 20, ink: TitheColors.creamInk)
        TitheBackGlyph(size: 21, ink: TitheColors.creamInk)
        TitheChevronBackGlyph(size: 20,
                              strokeWidthInViewBox: TitheArrowGlyph.Metrics.chevronStrokeWidthInViewBox,
                              ink: TitheColors.creamInk)
        TitheChevronBackGlyph(size: 19,
                              strokeWidthInViewBox: TitheArrowGlyph.Metrics.strokeWidthInViewBox,
                              ink: TitheColors.creamInk)
        TitheForwardGlyph(size: 17, ink: TitheColors.creamInk)
    }
    .padding(40)
    .background(TitheColors.ground)
}
