import SwiftUI

// MARK: - TitheTabGlyph
//
// 2026-09-03 scoped fix round (`fix5-wraps-glyphs-report.md`). `TitheTabBar.standard`
// (the 7-of-11 standard-variant Home states' own tab bar, `TitheTabBar.swift`'s own
// header comment) drew SF Symbol substitutes for all five tabs, per 03-PRIMITIVES.md's
// own sanction ("SF Symbols are acceptable where the shape matches"). `Tithe Tabs.dc.html`
// (the `.standard` style's own ground truth, per `TitheTabBar.swift`'s header) draws four
// of the five tabs — Schedule, Clarity, Community, Settings — as hand-authored 24-viewBox
// stroke SVGs at `Tithe Tabs.dc.html:789/793/797/801` (`fill="none" stroke="currentColor"
// stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"`, drawn 23×23); the
// fifth, Home, already renders the real Tithe mask (`Image("TitheIcon")`) rather than an
// SF Symbol substitute — unaffected by this file, kept exactly as-is.
//
// Every path below is copied point-for-point from those four SVG `<path>`/`<rect>`/
// `<circle>` elements (verified by direct read of `Tithe Tabs.dc.html` immediately before
// writing this file, not from a paraphrase), each `Shape` operating in the SVG's own 0–24
// coordinate space and scaled by `rect.width / 24` so it fills whatever frame it is drawn
// in — `TitheTabBar.Metrics.iconSize(for: .standard)` (23pt) matches the source's own
// `width="23" height="23"` exactly.
//
// 2026-09-03 DATED CORRECTION (fix6 geometry round): the line above originally read
// "`TitheTabBar.Metrics.iconSize` (23pt)". That was WRONG when written — that constant was
// a single style-agnostic `18`, so these paths were being drawn into an 18pt box, five
// points smaller than the source's own. Measured on `reference/homeActive.png` vs
// `build/shots/homeActive.png`: glyph-ink-top to label-ink-top was 27.50pt in the reference
// and 22.30pt in the build, a 5.20pt shortfall. `iconSize` is now a per-style function
// (23 for `.standard`, 18 kept for `.commitFlow`'s SF Symbol substitutes) and the claim
// above is true. See that constant's own comment in `TitheTabBar.swift`.
//
// `Tithe Commit Flow.dc.html`'s own tab bar (lines 467–473, `tabIcon`/`TABS` helpers) draws
// a DIFFERENT, simpler path set at a different scale (20×20 icons, e.g. Schedule's rect is
// `x=3.5 y=5 w=17 h=15 rx=2` with a 3-segment top-tick path, not this file's `h=15.5 rx=3` +
// 3-line calendar) — confirmed by direct comparison before writing this file. `.commitFlow`
// is out of this fix's scope per the dispatch's own instruction (only `.standard` changes
// when the two prototypes disagree); its tab bar keeps its existing SF Symbol substitutes.
enum TitheTabGlyph {

    /// `Tithe Tabs.dc.html:789` — `<rect x="3.5" y="5" width="17" height="15.5" rx="3">`
    /// plus the three interior strokes (top rule + two hangers).
    struct Schedule: Shape {
        func path(in rect: CGRect) -> Path {
            let s = rect.width / 24
            var p = Path()
            p.addRoundedRect(
                in: CGRect(x: 3.5 * s, y: 5 * s, width: 17 * s, height: 15.5 * s),
                cornerSize: CGSize(width: 3 * s, height: 3 * s)
            )
            p.move(to: CGPoint(x: 3.5 * s, y: 9.8 * s))
            p.addLine(to: CGPoint(x: 20.5 * s, y: 9.8 * s))
            p.move(to: CGPoint(x: 8.2 * s, y: 3.5 * s))
            p.addLine(to: CGPoint(x: 8.2 * s, y: 6.5 * s))
            p.move(to: CGPoint(x: 15.8 * s, y: 3.5 * s))
            p.addLine(to: CGPoint(x: 15.8 * s, y: 6.5 * s))
            return p
        }
    }

    /// `Tithe Tabs.dc.html:793` — three vertical bars of different heights:
    /// `M4.5 20V13M12 20V4.5M19.5 20v-4.5`.
    struct Clarity: Shape {
        func path(in rect: CGRect) -> Path {
            let s = rect.width / 24
            var p = Path()
            p.move(to: CGPoint(x: 4.5 * s, y: 20 * s))
            p.addLine(to: CGPoint(x: 4.5 * s, y: 13 * s))
            p.move(to: CGPoint(x: 12 * s, y: 20 * s))
            p.addLine(to: CGPoint(x: 12 * s, y: 4.5 * s))
            p.move(to: CGPoint(x: 19.5 * s, y: 20 * s))
            p.addLine(to: CGPoint(x: 19.5 * s, y: 15.5 * s))
            return p
        }
    }

    /// `Tithe Tabs.dc.html:797` — a filled-outline head circle, a shoulders arc beneath it,
    /// and a second person's shoulder (arc) + arm (curve) to the right:
    /// `<circle cx="9.2" cy="8.4" r="3.2">`
    /// `M3.6 19.5c0-3 2.5-5.2 5.6-5.2s5.6 2.2 5.6 5.2`
    /// `M16.2 6.2a3 3 0 0 1 0 5.8M17.4 14.6c1.8.6 3 2.4 3 4.4`
    ///
    /// The SVG `c`/`s` (relative + smooth cubic) and `a` (elliptical arc) commands are
    /// resolved to absolute control points and an equivalent `addArc` by hand (endpoint-to-
    /// center arc parameterization, rx=ry=3, large-arc-flag 0, sweep-flag 1 — center
    /// ≈(15.43, 9.1), start ≈−75.15°, end ≈75.15°), not approximated.
    struct Community: Shape {
        func path(in rect: CGRect) -> Path {
            let s = rect.width / 24
            var p = Path()
            p.addEllipse(in: CGRect(x: (9.2 - 3.2) * s, y: (8.4 - 3.2) * s, width: 6.4 * s, height: 6.4 * s))

            p.move(to: CGPoint(x: 3.6 * s, y: 19.5 * s))
            p.addCurve(
                to: CGPoint(x: 9.2 * s, y: 14.3 * s),
                control1: CGPoint(x: 3.6 * s, y: 16.5 * s),
                control2: CGPoint(x: 6.1 * s, y: 14.3 * s)
            )
            p.addCurve(
                to: CGPoint(x: 14.8 * s, y: 19.5 * s),
                control1: CGPoint(x: 12.3 * s, y: 14.3 * s),
                control2: CGPoint(x: 14.8 * s, y: 16.5 * s)
            )

            p.move(to: CGPoint(x: 16.2 * s, y: 6.2 * s))
            p.addArc(
                center: CGPoint(x: 15.43 * s, y: 9.1 * s),
                radius: 3 * s,
                startAngle: .degrees(-75.15),
                endAngle: .degrees(75.15),
                clockwise: false
            )

            p.move(to: CGPoint(x: 17.4 * s, y: 14.6 * s))
            p.addCurve(
                to: CGPoint(x: 20.4 * s, y: 19 * s),
                control1: CGPoint(x: 19.2 * s, y: 15.2 * s),
                control2: CGPoint(x: 20.4 * s, y: 17 * s)
            )
            return p
        }
    }

    /// `Tithe Tabs.dc.html:801` — two horizontal sliders with a knob circle on each:
    /// `M4 7.5h16M4 16.5h16` + `<circle cx="9.5" cy="7.5" r="2.3">` +
    /// `<circle cx="15" cy="16.5" r="2.3">`.
    struct Settings: Shape {
        func path(in rect: CGRect) -> Path {
            let s = rect.width / 24
            var p = Path()
            p.move(to: CGPoint(x: 4 * s, y: 7.5 * s))
            p.addLine(to: CGPoint(x: 20 * s, y: 7.5 * s))
            p.move(to: CGPoint(x: 4 * s, y: 16.5 * s))
            p.addLine(to: CGPoint(x: 20 * s, y: 16.5 * s))
            p.addEllipse(in: CGRect(x: (9.5 - 2.3) * s, y: (7.5 - 2.3) * s, width: 4.6 * s, height: 4.6 * s))
            p.addEllipse(in: CGRect(x: (15 - 2.3) * s, y: (16.5 - 2.3) * s, width: 4.6 * s, height: 4.6 * s))
            return p
        }
    }
}
