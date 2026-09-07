import SwiftUI

// MARK: - TitheMarkAccessibility
//
// A11y-corpus round, 2026-09-07. The prototype corpus declares the brand mark a
// CONTENT image, not a decorative one, at every place it draws it — seven
// `role="img" aria-label="Tithe"` elements plus five `<img alt="Tithe">`:
//
//   role="img" aria-label="Tithe"
//     `Tithe Prototype.dc.html:91`    the shared shell's mark (spine + session)
//     `Tithe Habits.dc.html:36`       the Habits shell's mark
//     `Tithe Commit Flow.dc.html:210` the shield panel's symbol
//     `Tithe Permissions.dc.html:73`  the device mock's wordmark
//     `Tithe Sign In.dc.html:43`      the threshold wordmark
//     `Tithe Splash.dc.html:47`       the splash lockup (SHIPPED `SplashView`,
//                                     outside this lane — reported, not changed)
//   <img alt="Tithe">
//     `Tithe Shield.dc.html:55`, `:87`, `:114`   the two Shield phases
//     `Tithe Manifesto.dc.html:46`               the manifesto wordmark
//     `Tithe Tabs.dc.html:64`                    the tab shell's mark
//
// The build hid every one of them with `.accessibilityHidden(true)`. That is a
// defensible *default* for a decorative logo and it is NOT what the ground truth
// says: a `role="img"` with a name is announced. The corpus's own decorative
// elements are marked as such and look different — `aria-hidden="true"` at
// `Tithe Prototype.dc.html:67` and `Tithe Splash.dc.html:46` — so the corpus is
// making the distinction deliberately, per element, and the build was collapsing
// it.
//
// One modifier rather than a dozen call-site pairs, for the reason
// `TitheBackGlyph` is a view rather than a shape: the defect this fixes was a
// per-call-site choice, and a per-call-site fix can drift the same way. The
// label is a constant here so no site can spell it differently.
extension View {

    /// Announce this view as the brand mark, per the corpus's own
    /// `role="img" aria-label="Tithe"` / `alt="Tithe"`. Purely semantic: it
    /// draws nothing and changes no layout.
    func titheMarkAccessibility() -> some View {
        self
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(TitheMarkAccessibility.label)
            .accessibilityAddTraits(.isImage)
    }
}

enum TitheMarkAccessibility {
    /// Byte-identical to the corpus's own `aria-label` / `alt` value.
    static let label = "Tithe"
}
