import SwiftUI

// MARK: - ManifestoView (flow board "Tithe Manifesto", 03 cell)
//
// The five-beat first-run manifesto: full-bleed editorial photography per
// beat (five R9 slots, D12), a flat espresso wash (board override 0.56 —
// see `ImagerySlotContract.Scrim.manifestoWash` for the judgment record),
// ALL-CAPS centered beat copy in the comp's per-sentence weights, a Skip
// that jumps to the final beat, tappable progress dots, and a CTA that
// morphs from outline to filled "Continue" on the last beat (CORRECTED
// 2026-09-02, Task 19: this line previously said "filled cream 'Set the
// terms'" — stale on two counts, independent of the chrome restyle below —
// the final CTA's label has read "Continue" since R-V2-1, 2026-08-30, and
// the fill is now `TitheDark.blue`/`inkOnBlue`, not cream; see "CHROME
// PALETTE" further down). Comp: "Tithe Manifesto.dc.html" (2026-08-12
// intake, register section D). Copy is founder-authored and transcribed
// exactly — `CopyBank.Manifesto`; the beat-5 closer is the D3 RULED text.
//
// FLOW POSITION — WIRED per founder ruling D14 (2026-08-13, flow-resequence
// lane). The flow board sequences Splash → Threshold (sign-in) → Manifesto →
// Permissions → setup, and the onboarding table now matches it: the
// Threshold advances here, and "Set the terms" (onFinish → advance())
// lands on the permissions sequence at `.familyControls`. The surface is a
// ONE-WAY GATE: its chevron is beat-internal (hidden on beat 1) and
// nothing here calls state.goBack(), so the member cannot return to the
// Threshold — the table's manifesto → signIn Back edge is DEFENSIVE-ONLY
// (see the .manifesto arm of previousScreen). The enum seat is unchanged
// — `.manifesto` stays
// tail-appended at rawValue 22 (frozen-rawValue rule); only the routing
// functions moved. The sequence table of record lives above
// `OnboardingState.nextScreen(after:)`.
//
// Divergences from the comp, each deliberate:
//
//  - SCRIM — lives in the slot contract, not here (R9: "legibility scrim
//    and fixed geometry live in the SLOT COMPONENT"). The wash value,
//    color recolor, and the folded bottom gradient are documented at
//    `Scrim.manifestoWash`.
//  - TEXT AS SIBLING, not through `content:` — the same justification as
//    Screen1_Thesis: `.manifestoWash` declares NO photographic band (text
//    sits mid-screen), so there is no band enforcement to bypass. The
//    scrim still comes from the contract.
//  - BEAT SWITCH — the comp flips `display:block/none` (a hard cut) and
//    transitions only the scrim; the intake brief names the intended app
//    behavior a cross-fade, so beats cross-fade at 320ms (the comp's scrim
//    transition duration) and the copy enters with the comp's `beat-in`
//    rise (420ms, cubic-bezier(.2,.7,.3,1)). Reduce Motion: hard cut, no
//    rise — the comp's own prefers-reduced-motion block.
//  - FONTS — the comp asks 'Neue Haas Grotesk Display Pro' 500/400 and
//    'Futura Cyrillic' 500; the app bundles the equivalent faces (D13, no
//    new fonts): NeueHaasDisplay-Mediu / -Roman, and FuturaCyrillicBook
//    (Book is the only bundled Futura weight — the comp's 500 renders at
//    Book, the app-wide eyebrow convention). UNCHANGED by Task 19 — beat
//    copy (text, weights, and the faces that render them) is the HARD KEEP;
//    the restyle below touches chrome only.
//  - GRAIN — RESTYLED (Task 19, 2026-09-02): this view used to paint its
//    own private grain pass (SuedeGrain tile at 180px, opacity 0.15,
//    overlay blend). It now composes the shared `ExitGateGrain()` — the
//    house's own TitheDark grain treatment (0.055 opacity, `.softLight`
//    blend), the same instance `StatementScreen`/`EarlyExitDecisionView`/
//    `ExitConfirmView` already use — rather than a second bespoke pass.
//    `ExitGateGrain` still tiles the bundled "SuedeGrain" texture asset
//    (the actual Assets.xcassets name, shared across every TitheDark
//    screen's grain — a texture file, not a color token, and out of this
//    task's scope to rename); what retires here is this file's OWN
//    reimplementation of the tiling/opacity/blend math, not the asset.
//    Collapses to the flat ground under Reduce Transparency, same as
//    before.
//  - STATUS BAR — the comp draws a fake 9:41 bar; the app's onboarding
//    container hides the real one, and this surface draws none.
//  - CHROME PALETTE — RESTYLED (Task 19, 2026-09-02, founder-flagged: "why
//    is this background treatment still live?"). The comp-cream chrome
//    constant (Skip, prev chevron, progress dots, outline CTA) is
//    retired for `TitheDark.ink` — the statement-world ink-ladder rung
//    every other TitheDark screen already chromes off of. The filled CTA's
//    espresso-on-cream pairing is retired for the primary-pill convention
//    (`TitheType.ctaLabel17` on `TitheDark.blue`/`inkOnBlue` — Task 18(b),
//    the same pairing `StatementContinueCTA`/`EarlyExitDecisionView
//    .controls` hold); the outline state (beats 1-4) takes `TitheDark
//    .hairline` for its border, the house's own outline-pill convention
//    (`SessionSetupView.swift`/`SessionSetupPeripherals.swift`) — a
//    judgment call, since no comp node measures an outline state under the
//    dark restyle. Beat copy and closer ink stay pure white / white 0.84
//    (untouched — not suede, and their AA-large legibility math is pinned
//    against these exact values in `ManifestoSlotContractTests`).
//  - GROUND — the photographic ground was ALREADY the TitheDark family
//    before Task 19: `EditorialImageView`'s own always-espresso floor
//    (`FocusHomePalette.espresso800`, #1E1515 — the same hex as
//    `TitheDark.gateGround`/`inkOnBlue`) paints behind every beat slot
//    structurally, guaranteeing this surface is never suede and never
//    blank. Nothing to restyle here; recorded for the record per the
//    task's "ground per the statement-world grammar" requirement.
//  - SCRIM, Task 19 judgment (dated addendum, 2026-09-02): read against the
//    `bottomUpFade` family before touching anything — NOT changed.
//    `.manifestoWash`'s ramp is already R8-spirit recolored to the
//    canonical espresso anchor #1E1515 (see `Scrim.manifestoWash`'s own
//    doc comment) — it carries no suede color and nothing here needed
//    retiring. It is also contract-owned (`ImagerySlot.swift`, out of this
//    task's file scope) and geometrically incompatible with
//    `.bottomUpFade`: that family's exempt band assumes bottom-weighted
//    content (`photographicBand` opens 0.0...0.49, safe because the
//    headline sits on the lower third), while the manifesto's beat copy is
//    CENTERED mid-screen with chrome top and CTA/dots bottom — declared
//    `nil` (no exempt band) for exactly that reason. Swapping scrims would
//    either reopen a photographic gap behind centered text or require a
//    new ramp shape entirely — a legibility-contract change, not a chrome
//    restyle. `.manifestoWash` stays; `ManifestoSlotContractTests` keeps
//    pinning it unchanged.

// MARK: - ManifestoBeat (pure model)

/// One beat: its sentences (each with the comp's weight and the gap opened
/// by the `|` / `||` notation), the optional sentence-case closer, and the
/// R9 slot behind it. Pure data so the whole sequence is pinnable in XCTest
/// without a render pass.
struct ManifestoBeat: Equatable {
    struct Line: Equatable {
        /// Comp `font-weight`: 500 (medium) or 400 (roman).
        enum Weight: Equatable { case medium, roman }
        /// The separator that PRECEDED this sentence in the comp's notation:
        /// `|` opens a 14pt line gap, `||` a 32pt stanza gap, and the first
        /// sentence of a beat opens none.
        enum Gap: Equatable { case none, line, stanza }
        let text: String
        let weight: Weight
        let gap: Gap
    }
    let lines: [Line]
    /// Beat 5 only: the 17pt sentence-case closer (D3 ruled text).
    let closer: String?
    let slot: ImagerySlot
}

// MARK: - ManifestoFlow (pure decisions)

/// Every decision the surface makes, as pure functions of the beat index —
/// the sequence itself, navigation clamping, the Skip target, the CTA
/// morph, and the dot geometry. The view renders these; it decides nothing.
enum ManifestoFlow {

    /// The five beats, in the founder's order. Copy comes from
    /// `CopyBank.Manifesto` verbatim; weights and gaps are the comp's BEATS
    /// array (`weights: [500,400]` etc.; `|` = line, `||` = stanza).
    static let beats: [ManifestoBeat] = [
        ManifestoBeat(
            lines: [
                .init(text: CopyBank.Manifesto.beat1Line1, weight: .medium, gap: .none),
            ],
            closer: nil,
            slot: .manifestoBeat1
        ),
        ManifestoBeat(
            lines: [
                .init(text: CopyBank.Manifesto.beat2Line1, weight: .medium, gap: .none),
                .init(text: CopyBank.Manifesto.beat2Line2, weight: .roman, gap: .line),
            ],
            closer: nil,
            slot: .manifestoBeat2
        ),
        ManifestoBeat(
            lines: [
                .init(text: CopyBank.Manifesto.beat3Line1, weight: .medium, gap: .none),
                .init(text: CopyBank.Manifesto.beat3Line2, weight: .roman, gap: .stanza),
                .init(text: CopyBank.Manifesto.beat3Line3, weight: .roman, gap: .line),
            ],
            closer: nil,
            slot: .manifestoBeat3
        ),
        ManifestoBeat(
            lines: [
                .init(text: CopyBank.Manifesto.beat4Line1, weight: .medium, gap: .none),
                .init(text: CopyBank.Manifesto.beat4Line2, weight: .roman, gap: .stanza),
                .init(text: CopyBank.Manifesto.beat4Line3, weight: .roman, gap: .stanza),
            ],
            closer: nil,
            slot: .manifestoBeat4
        ),
        // Beat 5's three lines ARE the R3 method order (Future → Fitness →
        // Philanthropy) on this surface — reordering them is a rulings
        // violation. Pinned by ManifestoTests.
        ManifestoBeat(
            lines: [
                .init(text: CopyBank.Manifesto.beat5Line1, weight: .medium, gap: .none),
                .init(text: CopyBank.Manifesto.beat5Line2, weight: .medium, gap: .line),
                .init(text: CopyBank.Manifesto.beat5Line3, weight: .medium, gap: .line),
            ],
            closer: CopyBank.Manifesto.closer,
            slot: .manifestoBeat5
        ),
    ]

    static var finalIndex: Int { beats.count - 1 }

    static func isLast(_ index: Int) -> Bool { index == finalIndex }

    /// Any dot is tappable (comp: tap-any-dot-to-jump); the target clamps
    /// into the sequence so a stray index can never strand the view.
    static func jump(to target: Int) -> Int {
        min(max(target, 0), finalIndex)
    }

    /// Continue from a beat. On the final beat the CTA hands off instead
    /// (`isLast` gates that in the view); advancing still clamps.
    static func advanced(from index: Int) -> Int { jump(to: index + 1) }

    static func preceded(from index: Int) -> Int { jump(to: index - 1) }

    /// Skip goes to the LAST beat (comp: `skip: () => go(BEATS.length - 1)`)
    /// — the member lands on the paths and the closer, never past them.
    static var skipTarget: Int { finalIndex }

    /// The back chevron does not exist on the first beat (comp:
    /// `prevOpacity: i === 0 ? 0 : 0.72`, plus `disabled`).
    static func isPrevHidden(at index: Int) -> Bool { index == 0 }

    /// D17 (founder ruling, delta register second round): the closer renders
    /// at the BEAT copy size — 28pt — keeping sentence case and weight 400.
    /// Supersedes the comp's 17px. At 28pt the closer is WCAG LARGE text,
    /// which is what the wash's legibility tripwire classifies it as (see
    /// ManifestoTests). Lives here, not in the private metrics, so the pin
    /// can reach it; the line-height ratio stays the comp's 1.5.
    static let closerPointSize: CGFloat = 28

    // MARK: CTA morph

    struct CTA: Equatable {
        let label: String
        /// false = outline on transparent; true = filled (the final beat
        /// only). This pure flag decides only WHICH state renders — the
        /// view (`ManifestoView.ctaButton`) owns the actual colors, and
        /// carries them as of the Task 19 chrome restyle (was outline
        /// cream / filled cream+espresso; now outline ink / filled
        /// `TitheDark.blue`+`inkOnBlue`, the primary-pill convention).
        let filled: Bool
    }

    static func cta(at index: Int) -> CTA {
        isLast(index)
            ? CTA(label: CopyBank.Manifesto.ctaFinal, filled: true)
            : CTA(label: CopyBank.Manifesto.ctaContinue, filled: false)
    }

    // MARK: Progress dots

    struct Dot: Equatable {
        let width: CGFloat
        let opacity: Double
        let label: String
    }

    /// Comp: active 22x5 pill at full opacity, others 5x5 at 0.34; each in
    /// a 44pt tap target; labeled "Beat N of 5".
    static func dot(_ n: Int, current: Int) -> Dot {
        Dot(
            width: n == current ? 22 : 5,
            opacity: n == current ? 1.0 : 0.34,
            label: "Beat \(n + 1) of \(beats.count)"
        )
    }
}

// MARK: - Palette

/// Manifesto-only color roles. Like the splash, this surface is ALWAYS
/// espresso regardless of appearance mode, so these are fixed values.
///
/// RESTYLED (Task 19, 2026-09-02): the comp's cream chrome constant this
/// enum used to carry (chrome, dots, CTA) is RETIRED — see the file
/// header's "CHROME PALETTE" note, and `ManifestoChromeRestyleTests` (which
/// pins its absence — the retired hex is intentionally not repeated
/// anywhere in this file, only in that test's own comments, so the pin
/// cannot match its own documentation). `chromeInk` replaces it with
/// `TitheDark.ink`, the statement-world ink-ladder rung. `TitheColors.cream`
/// (#FFF6D0) was never the source here either, before or after this
/// restyle.
private enum ManifestoPalette {
    /// Chrome ink — Skip, prev chevron, progress dots, outline CTA border
    /// and label. Replaces the retired comp-cream constant (see the file
    /// header's "CHROME PALETTE" note).
    static let chromeInk = TitheDark.ink
    /// Beat copy is pure white in the comp (`color:#FFFFFF`) — UNCHANGED by
    /// this restyle (not suede; see the file header note).
    static let beatInk = Color.white
    /// The closer: white at 0.84 (comp `rgba(255,255,255,0.84)`) — UNCHANGED.
    static let closerInk = Color.white.opacity(0.84)
    static let skipInk = chromeInk.opacity(0.72)
    static let prevShownOpacity = 0.72
    /// Filled CTA (final beat only) — the primary-pill convention (Task
    /// 18(b)): `TitheDark.blue` fill, `TitheDark.inkOnBlue` label. Replaces
    /// the retired espresso-on-cream pairing.
    static let ctaFilledFill = TitheDark.blue
    static let ctaFilledInk = TitheDark.inkOnBlue
    /// Outline CTA (beats 1-4) — `TitheDark.hairline`, the house's own
    /// outline-pill border convention. Replaces the retired
    /// `cream.opacity(0.55)`.
    static let ctaOutline = TitheDark.hairline
}

// MARK: - Metrics

/// Comp geometry (402x874 canvas), transcribed.
private enum ManifestoMetrics {
    // Top chrome (comp: prev at left 14 / top 88, 48pt square; Skip mirrored
    // right at 48pt tall; wordmark centered, 92pt wide at top 106).
    static let chromeTop: CGFloat = 88
    static let chromeSideInset: CGFloat = 14
    static let chromeControl: CGFloat = 48
    static let wordmarkTop: CGFloat = 106
    static let wordmarkWidth: CGFloat = 92
    static let wordmarkOpacity = 0.9

    // Official Wordmark SVG (LOGO-03): 1080-square canvas, glyph 597x75
    // centered (the splash lane's measured crop of the same asset).
    static let wordmarkCanvasSide: CGFloat = 1080
    static let wordmarkContentSize = CGSize(width: 597, height: 75)

    // Beat copy (comp: 28px, line-height 1.32, 312pt column; gaps 14/32).
    static let beatSize: CGFloat = 28
    static let beatLineHeightFactor: CGFloat = 0.32
    static let beatColumnWidth: CGFloat = 312
    static let lineGap: CGFloat = 14
    static let stanzaGap: CGFloat = 32

    // Closer (comp: 17px, line-height 1.5, 32pt above — the SIZE is
    // superseded by D17's 28pt, which lives in `ManifestoFlow.closerPointSize`
    // so the pin can reach it; the ratio and gap remain the comp's).
    static let closerLineHeightFactor: CGFloat = 0.5
    static let closerGap: CGFloat = 32

    // Bottom stack (comp: 35pt side padding, 40pt bottom, 24pt gap; CTA
    // 56pt tall, fully rounded; Skip 16). CTA label size is no longer a
    // local metric — Task 19 retargets the CTA font to `TitheType
    // .ctaLabel17`, which bakes its own 17pt (the comp's own CTA size, so
    // no visible change); `ctaSize` retired as dead once nothing reads it.
    static let bottomSideInset: CGFloat = 35
    static let bottomInset: CGFloat = 40
    static let bottomGap: CGFloat = 24
    static let ctaHeight: CGFloat = 56
    static let skipSize: CGFloat = 16

    // Dots (comp: 44pt targets around a 5pt-tall, radius-3 pill).
    static let dotTarget: CGFloat = 44
    static let dotHeight: CGFloat = 5
    static let dotRadius: CGFloat = 3

    // Motion (comp: beat-in 420ms cubic-bezier(.2,.7,.3,1) with a 10pt
    // rise; scrim/image transition 320ms).
    static let beatInDuration: TimeInterval = 0.42
    static let beatInRise: CGFloat = 10
    static let crossfadeDuration: TimeInterval = 0.32

    // Grain metrics RETIRED (Task 19, 2026-09-02): this view's own
    // grainTile/grainTileNative/grainOpacity drove a private tiling pass
    // that is now the shared `ExitGateGrain()` instead — see the file
    // header's "GRAIN" note. `ExitGateGrain` owns its own tile/opacity/
    // blend constants privately.
}

// MARK: - View

struct ManifestoView: View {
    /// Fired by the final beat's "Set the terms". The container routes it
    /// through `state.advance()`, which lands on the permissions sequence
    /// at `.familyControls` (D14 — see the file header).
    var onFinish: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    @State private var index = ManifestoView.debugStartBeat

    /// Verification-only (the TITHE_START_SCREEN precedent, OnboardingState):
    /// `SIMCTL_CHILD_TITHE_MANIFESTO_START_BEAT=5` opens the surface on beat
    /// 5 for focus-independent framebuffer capture — the shared simulator's
    /// lane contention makes multi-step tap choreography flaky. 1-based to
    /// match the founder's beat numbering; clamped like every other jump.
    /// Removed by the ios-clean pass before release.
    private static var debugStartBeat: Int {
        #if DEBUG
        if let raw = ProcessInfo.processInfo.environment["TITHE_MANIFESTO_START_BEAT"],
           let beat = Int(raw) {
            return ManifestoFlow.jump(to: beat - 1)
        }
        #endif
        return 0
    }

    var body: some View {
        ZStack {
            beatImages

            if !reduceTransparency {
                ExitGateGrain()
            }

            beatCopy

            chrome
        }
        .ignoresSafeArea()
    }

    /// Every navigation goes through here: clamp via the pure flow, animate
    /// unless Reduce Motion asks for the comp's hard cut.
    private func go(to target: Int) {
        let next = ManifestoFlow.jump(to: target)
        guard next != index else { return }
        if reduceMotion {
            index = next
        } else {
            withAnimation(.easeInOut(duration: ManifestoMetrics.crossfadeDuration)) {
                index = next
            }
        }
    }

    // MARK: Layers

    /// All five slots stay mounted and stacked; the current beat's is opaque
    /// and the switch cross-fades (Reduce Motion: cuts). Each slot paints its
    /// own ground and contract scrim (`.manifestoWash`), so no beat can ever
    /// render its photograph unguarded — the guarantee lives in the
    /// contract, not in this stack.
    private var beatImages: some View {
        ZStack {
            ForEach(Array(ManifestoFlow.beats.enumerated()), id: \.offset) { n, beat in
                EditorialImageView(slot: beat.slot)
                    .opacity(n == index ? 1 : 0)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    // The private `grain` pass RETIRED (Task 19, 2026-09-02): `body` now
    // composes the shared `ExitGateGrain()` directly — see the file
    // header's "GRAIN" note.

    // MARK: Beat copy

    private var beatCopy: some View {
        VStack(spacing: 0) {
            // Hold the copy clear of the top chrome and the bottom stack;
            // it centers in the field between them (comp: a 600pt centered
            // box on the 874 canvas).
            Spacer().frame(height: ManifestoMetrics.chromeTop + ManifestoMetrics.chromeControl)

            beatText(ManifestoFlow.beats[index])
                .id(index)
                .transition(beatTransition)
                .frame(maxHeight: .infinity)

            Spacer().frame(height: bottomStackHeight)
        }
    }

    /// The comp's `beat-in`: rise + fade on entry, instant removal (the comp
    /// re-renders the block). Reduce Motion: no entrance at all.
    private var beatTransition: AnyTransition {
        guard !reduceMotion else { return .identity }
        return .asymmetric(
            insertion: AnyTransition.opacity
                .combined(with: .offset(y: ManifestoMetrics.beatInRise))
                .animation(.timingCurve(0.2, 0.7, 0.3, 1.0, duration: ManifestoMetrics.beatInDuration)),
            removal: .identity
        )
    }

    private func beatText(_ beat: ManifestoBeat) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(beat.lines.enumerated()), id: \.offset) { _, line in
                Text(line.text)
                    .font(.custom(face(for: line.weight), size: ManifestoMetrics.beatSize, relativeTo: .title2))
                    .textCase(.uppercase)
                    .foregroundColor(ManifestoPalette.beatInk)
                    .multilineTextAlignment(.center)
                    .lineSpacing(ManifestoMetrics.beatSize * ManifestoMetrics.beatLineHeightFactor)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, gap(line.gap))
            }

            if let closer = beat.closer {
                // D17: beat size (28pt), sentence case, weight 400 (roman).
                Text(closer)
                    .font(.custom(TitheTypography.Face.roman, size: ManifestoFlow.closerPointSize, relativeTo: .title2))
                    .foregroundColor(ManifestoPalette.closerInk)
                    .multilineTextAlignment(.center)
                    .lineSpacing(ManifestoFlow.closerPointSize * ManifestoMetrics.closerLineHeightFactor)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, ManifestoMetrics.closerGap)
            }
        }
        .frame(width: ManifestoMetrics.beatColumnWidth)
        // One element per beat: VoiceOver reads the sentences (and the
        // closer) in written order as a single passage, instead of five
        // stray fragments interleaved with chrome.
        .accessibilityElement(children: .combine)
    }

    private func face(for weight: ManifestoBeat.Line.Weight) -> String {
        switch weight {
        case .medium: return TitheTypography.Face.medium
        case .roman: return TitheTypography.Face.roman
        }
    }

    private func gap(_ gap: ManifestoBeat.Line.Gap) -> CGFloat {
        switch gap {
        case .none: return 0
        case .line: return ManifestoMetrics.lineGap
        case .stanza: return ManifestoMetrics.stanzaGap
        }
    }

    // MARK: Chrome

    private var chrome: some View {
        ZStack(alignment: .top) {
            wordmark

            HStack(spacing: 0) {
                prevButton
                Spacer()
                skipButton
            }
            .padding(.top, ManifestoMetrics.chromeTop)
            .padding(.horizontal, ManifestoMetrics.chromeSideInset)

            VStack {
                Spacer()
                bottomStack
            }
        }
    }

    /// The official Wordmark SVG (1080-square canvas, glyph centered)
    /// rendered so the GLYPH sits at the comp's 92pt width, clipped to the
    /// glyph's own box — the splash lane's cropping technique for the same
    /// asset.
    private var wordmark: some View {
        let scale = ManifestoMetrics.wordmarkWidth / ManifestoMetrics.wordmarkContentSize.width
        let canvas = ManifestoMetrics.wordmarkCanvasSide * scale
        return Image("Wordmark")
            .renderingMode(.template)
            .resizable()
            .frame(width: canvas, height: canvas)
            .frame(
                width: ManifestoMetrics.wordmarkWidth,
                height: ManifestoMetrics.wordmarkContentSize.height * scale
            )
            .clipped()
            .foregroundColor(.white)
            .opacity(ManifestoMetrics.wordmarkOpacity)
            .padding(.top, ManifestoMetrics.wordmarkTop)
            .accessibilityLabel("Tithe")
    }

    private var prevButton: some View {
        let hidden = ManifestoFlow.isPrevHidden(at: index)
        return Button {
            go(to: ManifestoFlow.preceded(from: index))
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(ManifestoPalette.chromeInk)
                .frame(
                    width: ManifestoMetrics.chromeControl,
                    height: ManifestoMetrics.chromeControl
                )
                // 17pt glyph in a 48pt frame — the frame is the target only
                // with an explicit shape (SettingsView:1235 precedent).
                .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle())
        .opacity(hidden ? 0 : ManifestoPalette.prevShownOpacity)
        .disabled(hidden)
        .accessibilityLabel("Previous")
        .accessibilityHidden(hidden)
    }

    private var skipButton: some View {
        Button {
            go(to: ManifestoFlow.skipTarget)
        } label: {
            Text(CopyBank.Manifesto.skip)
                .font(.custom(TitheTypography.Face.accent, size: ManifestoMetrics.skipSize, relativeTo: .callout))
                .foregroundColor(ManifestoPalette.skipInk)
                .padding(.horizontal, ManifestoMetrics.chromeSideInset)
                .frame(height: ManifestoMetrics.chromeControl)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle())
    }

    // MARK: Bottom stack (CTA + dots)

    /// Reserved so the centered beat copy cannot drift under the controls.
    private var bottomStackHeight: CGFloat {
        ManifestoMetrics.ctaHeight + ManifestoMetrics.bottomGap
            + ManifestoMetrics.dotTarget + ManifestoMetrics.bottomInset
    }

    private var bottomStack: some View {
        VStack(spacing: ManifestoMetrics.bottomGap) {
            ctaButton
            dots
        }
        .padding(.horizontal, ManifestoMetrics.bottomSideInset)
        .padding(.bottom, ManifestoMetrics.bottomInset)
    }

    // CTA retargeted to the primary-pill convention (Task 19, 2026-09-02,
    // per Task 18(b) §L.1/§L.2): `TitheType.ctaLabel17` replaces the
    // Futura-accent face; the FILLED state (final beat) takes
    // `TitheDark.blue`/`inkOnBlue`, the same pairing
    // `StatementContinueCTA`/`EarlyExitDecisionView.controls` hold. The
    // fill-only morph itself (R-V2-1: label always "Continue", filled ONLY
    // on the final beat) is untouched — that decision lives in
    // `ManifestoFlow.cta(at:)`, pinned by `testTheCTAMorphsOnlyOnTheFinalBeat`.
    private var ctaButton: some View {
        let cta = ManifestoFlow.cta(at: index)
        return Button {
            if ManifestoFlow.isLast(index) {
                onFinish()
            } else {
                go(to: ManifestoFlow.advanced(from: index))
            }
        } label: {
            Text(cta.label)
                .font(TitheType.ctaLabel17)
                .tracking(TitheType.Tracking.ctaLabel17)
                .foregroundColor(cta.filled ? ManifestoPalette.ctaFilledInk : ManifestoPalette.chromeInk)
                .frame(maxWidth: .infinity)
                .frame(height: ManifestoMetrics.ctaHeight)
                .background(
                    Capsule().fill(cta.filled ? ManifestoPalette.ctaFilledFill : Color.clear)
                )
                .overlay(
                    Capsule().strokeBorder(
                        cta.filled ? Color.clear : ManifestoPalette.ctaOutline,
                        lineWidth: 1
                    )
                )
        }
        .buttonStyle(PressOpacityStyle())
    }

    private var dots: some View {
        HStack(spacing: 0) {
            ForEach(0..<ManifestoFlow.beats.count, id: \.self) { n in
                let dot = ManifestoFlow.dot(n, current: index)
                Button {
                    go(to: n)
                } label: {
                    RoundedRectangle(cornerRadius: ManifestoMetrics.dotRadius)
                        .fill(ManifestoPalette.chromeInk)
                        .opacity(dot.opacity)
                        .frame(width: dot.width, height: ManifestoMetrics.dotHeight)
                        .frame(
                            width: ManifestoMetrics.dotTarget,
                            height: ManifestoMetrics.dotTarget
                        )
                        // The 44pt frame is only a hit region if the shape
                        // says so — without this the tappable area is the
                        // drawn 5pt pill (SettingsView:1235 precedent).
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle())
                .accessibilityLabel(dot.label)
                .accessibilityAddTraits(n == index ? .isSelected : [])
            }
        }
    }
}

#Preview {
    ManifestoView()
}
