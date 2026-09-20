import SwiftUI

// MARK: - TitheGroundScreen
//
// Redesign primitive #6 (`_claude_code/03-PRIMITIVES.md` §6). Screen
// scaffold — owns the ground, the gutters, and the bottom safe gap. Full
// layer/metric geometry is `screens/00-SHELL.md` (cited per Task 3's brief as
// this primitive's spec for layers and content-region metrics).
//
// Grain asset note (dated 2026-09-02): `00-SHELL.md` calls for
// `assets/grain.svg` (a procedural `feTurbulence` SVG filter) tiled at 160pt,
// blend soft-light, opacity 0.055 dark / 0.035 light. SwiftUI cannot render an
// SVG filter primitive natively, and this environment has no SVG rasterizer
// (`rsvg-convert`/`cairosvg`/`inkscape`/ImageMagick `convert` all absent) to
// pre-render an accurate tile. The repo already carries a grain-family
// texture — `Assets.xcassets/SuedeGrain.imageset/SuedeGrain.png` (220×220) —
// registered from prior work; it is reused here at the spec's tile size,
// blend mode, and opacity rather than left unimplemented. It is NOT a
// byte-accurate reproduction of the handoff's fractal-noise SVG (different
// generation, different visual grain) — flagged for founder/design review:
// either accept the substitution or have design pre-render `grain.svg` to a
// PNG tile so an exact asset can be dropped in.
struct TitheGroundScreen<Content: View>: View {

    enum Ground {
        case dark, immersive, paper, bone, insight
        /// Phase 9 — the Worthy Habits ground. `Tithe Habits.dc.html:392`'s
        /// `THEME.espresso.ground` is `#1A1211`, one step darker than the
        /// onboarding/session `#1E1515` that `.dark` carries, and
        /// `screens/09-worthy-habits.md` §2 makes it explicit ("Habits screens
        /// use `#1A1211` (the deeper habits ground) rather than the onboarding
        /// `#1E1515` ... That is deliberate; keep it"). Its own case rather
        /// than a re-pointed `.dark`, so no existing screen moves.
        case habits
    }

    /// Content region top inset: 124 default / 142 centered / 583 low.
    ///
    /// Phase 6 adds `.custom` — `exitPending`/`exitConfirm` both set
    /// `contentTop: '170px'` on their own node definitions
    /// (`Tithe Prototype.dc.html:1346`, `:1358`), a row override 00-SHELL's own
    /// content-region table explicitly allows ("row override wins"). "Add the
    /// parameter" per 03-PRIMITIVES' own guidance, not a second scaffold.
    enum ContentTop: Equatable {
        case standard, centered, low
        case custom(CGFloat)
    }

    /// Screen gutter: 34 default / 24 dense-utility.
    enum Gutter {
        case standard, dense
        /// Phase 9 — `Tithe Habits.dc.html:50` gives the Habits content column
        /// `padding:0 32px`, which is neither 34 nor 24. "Add the parameter"
        /// per 03-PRIMITIVES' own guidance, and REPORTED as a 02-TOKENS §4
        /// metric the table does not carry, rather than snapped to the nearest
        /// rung: a 2pt gutter error moves every row on the screen.
        case custom(CGFloat)
    }

    /// `top` / `bottom` mirror CSS `justify-content: flex-start` / `flex-end`.
    ///
    /// Phase 6 adds `fill`: the content column claims the WHOLE region and
    /// distributes its own free space. Needed because several session-loop
    /// nodes place `margin-top:auto` on an inner block (00-SHELL's `hold`
    /// block, the `footnote` row, the CTA block) — and when two of those
    /// appear on one screen CSS splits the free space EQUALLY between them
    /// (`conseqActive`/`conseqExpired` do exactly this: footnote and CTA both
    /// carry an auto margin). SwiftUI `Spacer`s already distribute that way,
    /// so the faithful shape is "no scaffold spacer at all, the content owns
    /// the column" — with `.top`'s own trailing spacer in place, the scaffold
    /// would compete with the content's spacers and the split would be wrong.
    enum Justify {
        case top, bottom, fill
    }

    var ground: Ground
    var contentTop: ContentTop = .standard
    var gutter: Gutter = .standard
    var justify: Justify = .top
    /// Obligation plan Task 2 fix round 1 (F2, controller-confirmed): true in the shipped tab
    /// shell, where the outer `.ignoresSafeArea()` below must leave the bottom inset alone so
    /// bottom-anchored content clears the real tab bar — same flag, same default, same shape as
    /// `RedesignHomeScreen`/`ObPendingScreen`'s own `respectsBottomInset` (Task 0, must-fix 18).
    /// Defaulted `false` so every existing call site (none of which passes this parameter) is
    /// byte-identical to before.
    var respectsBottomInset: Bool = false
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack(alignment: .top) {
            Metrics.groundColor(for: ground)
                .ignoresSafeArea()

            GrainLayer(opacity: Metrics.grainOpacity(for: ground))
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer().frame(height: Metrics.topInset(for: contentTop))
                if justify == .bottom { Spacer(minLength: 0) }
                content()
                if justify == .top { Spacer(minLength: 0) }
                // `.fill` adds neither — see `Justify`'s own doc comment.
                Spacer().frame(height: TitheSpacing.contentBottom)
            }
            .padding(.horizontal, Metrics.gutterValue(for: gutter))
            // BUG FIX (Phase 2 batch 2, `auditPlatforms`' own loop — measured, not guessed: the
            // reference's headline top sits at 131pt from the true screen top, matching
            // `contentTop: .standard`'s own 124pt spec value almost exactly; this VStack, lacking
            // its own `.ignoresSafeArea()` unlike its `groundColor`/`GrainLayer` siblings above,
            // was laid out inside the SAFE AREA instead — every `topInset` value landed ~58pt
            // further down than intended (measured shot: 189.5pt, ≈124 + the ~59-65pt status-bar/
            // Dynamic Island safe-area inset on an iPhone 16 Pro-class simulator). SAME bug class
            // already fixed at its own call site for `TitheOnboardingSpineChrome` (batch 1's BUG
            // 3) and diagnosed for `GateScreenTimeScreen`'s `Monogram` overlay (Phase 1) — this is
            // the first screen to actually exercise the PLAIN top-anchored `justify: .top` path
            // with real content filling the top region against a captured reference (every prior
            // call site either used `justify: .bottom`, whose leading FLEXIBLE spacer masks a
            // fixed-spacer offset, per `GateScreenTimeScreen.swift`'s own header note, or has not
            // yet been built against a reference at all — `TitheDecisionScreen`, Phase 6). Fixed
            // once, at the primitive, covering every current and future `justify: .top` call site.
            //
            // F2 (fix round 1): conditioned on `respectsBottomInset` so an in-shell node
            // (`ObLapsedScreen`, so far the only caller that passes `true`) can leave the bottom
            // inset for the shipped tab bar while every other call site — which never passes this
            // parameter — keeps the exact unconditional `.ignoresSafeArea()` this comment
            // documents (`respectsBottomInset`'s default `false` resolves the ternary to `.all`,
            // the same edge set `.ignoresSafeArea()` used alone already meant).
            .ignoresSafeArea(edges: respectsBottomInset ? [.top, .horizontal] : .all)
        }
        .preferredColorScheme(Metrics.isDark(ground) ? .dark : .light)
    }

    // MARK: - Metrics
    enum Metrics {
        static func groundColor(for ground: Ground) -> Color {
            switch ground {
            case .dark: return TitheColors.ground
            case .habits: return TitheDark.ground
            case .immersive: return TitheColors.espressoDeepest
            case .paper: return TitheColors.paper
            case .bone: return TitheColors.creamDark
            case .insight: return TitheColors.insightSlate
            }
        }

        /// Status bar style follows the ground — dark grounds get light
        /// (system `.dark` color scheme) content, paper/bone get dark content.
        static func isDark(_ ground: Ground) -> Bool {
            switch ground {
            case .dark, .immersive, .insight, .habits: return true
            case .paper, .bone: return false
            }
        }

        static func topInset(for contentTop: ContentTop) -> CGFloat {
            switch contentTop {
            case .standard: return TitheLayout.contentTopDefault  // 124
            case .centered: return TitheLayout.contentTopCentered // 142
            case .low: return TitheLayout.contentTopLow           // 583
            case .custom(let value): return value
            }
        }

        static func gutterValue(for gutter: Gutter) -> CGFloat {
            switch gutter {
            case .standard: return TitheSpacing.gutter      // 34
            case .dense: return TitheSpacing.gutterDense     // 24
            case .custom(let value): return value
            }
        }

        /// "0.055 on dark (0.035 on light)."
        static func grainOpacity(for ground: Ground) -> Double {
            isDark(ground) ? 0.055 : 0.035
        }

        /// "tiled at 160pt" — grain tile edge length. `static var` (not `let`)
        /// — Swift disallows static STORED properties on a type nested
        /// inside a generic type (`TitheGroundScreen<Content>`); a computed
        /// property has no such restriction.
        static var grainTileSize: CGFloat { 160 }
    }
}

/// Tiled soft-light grain overlay. See the type-level doc comment above for
/// the asset-substitution note. Internal (not `private`) — `TitheStatementScreen`
/// shares this same grain layer per `00-SHELL.md`'s shared layer stack.
struct GrainLayer: View {
    let opacity: Double
    /// Tile edge length. Default 160pt matches 00-SHELL's general grain layer; `manifesto`
    /// (Phase 2, its own bespoke screen) specifies 180pt for this exact same asset — added as a
    /// parameter (default preserves every existing call site's behavior) rather than a second
    /// copy of this view, per the "add the parameter" guidance `03-PRIMITIVES.md` already
    /// established for `TitheHeroFigure`'s `labelGap`.
    var tileSize: CGFloat = TitheGroundScreen<EmptyView>.Metrics.grainTileSize
    /// Blend mode for the tiled grain. Default `.softLight` matches every existing call site
    /// (00-SHELL's shared grain layer) unchanged. Added Phase 2 batch 3 (Onboarding
    /// signIn/permissions/appSelection) — `Tithe Permissions.dc.html`'s own THEME.espresso
    /// specifies `mix-blend-mode: overlay` at `opacity: 0.16` for its grain layer, a DIFFERENT
    /// recipe than 00-SHELL's shared soft-light/0.055 default (permissions is a bespoke "own
    /// screen" per `screens/02-onboarding.md`, not built from `TitheGroundScreen`, so its own
    /// component's literal spec value governs). "Add the parameter" per `03-PRIMITIVES.md`'s
    /// own guidance (same precedent `tileSize` above already established for manifesto's 180pt
    /// grain), not a second grain view.
    var blendMode: BlendMode = .softLight

    var body: some View {
        GeometryReader { geo in
            let columns = max(1, Int(ceil(geo.size.width / tileSize)))
            let rows = max(1, Int(ceil(geo.size.height / tileSize)))
            VStack(spacing: 0) {
                ForEach(0..<rows, id: \.self) { _ in
                    HStack(spacing: 0) {
                        ForEach(0..<columns, id: \.self) { _ in
                            Image("SuedeGrain")
                                .resizable()
                                .frame(width: tileSize, height: tileSize)
                        }
                    }
                }
            }
            .blendMode(blendMode)
            .opacity(opacity)
        }
        // Decoration only: without this VoiceOver stops on every grain tile (FD-86).
        .accessibilityHidden(true)
    }
}

#Preview("Dark") {
    TitheGroundScreen(ground: .dark) {
        Text("Content")
            .font(TitheTypography.headlineBold)
            .foregroundStyle(TitheColors.creamInk)
            .titheLineBox(.headlineBold)
    }
}

#Preview("Paper") {
    TitheGroundScreen(ground: .paper, gutter: .dense) {
        Text("Content")
            .font(TitheTypography.headlineBold)
            .foregroundStyle(TitheColors.inkLightMode)
            .titheLineBox(.headlineBold)
    }
}
