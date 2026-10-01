import SwiftUI

// MARK: - App component kit (Dev Handoff Part 1, §2)
//
// The reusable control layer for the heritage-luxury editorial system. Every
// component consumes ONLY AppColor / AppFont / Space / Radius tokens — no literal
// colors, sizes, or fonts at the call site. Buttons are always Capsules with
// UPPERCASE tracked labels (Hard Rule #3).
//
// PRESS FEEDBACK — the legacy Dev Handoff "Hard Rule #6" mandated opacity-only
// press (`PressOpacityStyle`). The UI 2.0 motion system supersedes that with
// `AppPressStyle` (scale 0.97 + subtle dim + light haptic), per Emil Kowalski's
// "buttons must feel pressed" principle. The primary 2.0 pills (SolidPill,
// GhostPill, CreamPill) all use it. `QuietAction` (borderless tertiary text) and
// the legacy suede/Dev-Handoff controls stay on opacity — scale on a text link
// reads wrong, and legacy controls retire as screens migrate to the 2.0 pills.

// MARK: - Press feedback

/// Opacity-only press feedback (legacy Dev Handoff "Hard Rule #6"). Retained for
/// already-shipped pills until they migrate to `AppPressStyle`.
struct PressOpacityStyle: ButtonStyle {
    var pressedOpacity: Double = 0.85
    /// Fix round 1 (C1, 2026-10-01): a disabled control draws no pressed state.
    @Environment(\.isEnabled) private var isEnabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed && isEnabled ? pressedOpacity : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// UI 2.0 press feedback (Emil-derived): a subtle `scale(0.97)` + dim so a control
/// reads as *pressed*, not merely dimmed. Honors Reduce Motion (drops the scale,
/// keeps opacity). Uses `AppMotion.press` (strong ease-out, 130ms). This is the
/// default for new 2.0 work; it supersedes `PressOpacityStyle` per the file note.
struct AppPressStyle: ButtonStyle {
    var scale: CGFloat = 0.97
    var pressedOpacity: Double = 0.92

    func makeBody(configuration: Configuration) -> some View {
        PressBody(configuration: configuration, scale: scale, pressedOpacity: pressedOpacity)
    }

    /// Nested View so `@Environment` resolves reliably inside a ButtonStyle.
    private struct PressBody: View {
        let configuration: ButtonStyleConfiguration
        let scale: CGFloat
        let pressedOpacity: Double
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        var body: some View {
            configuration.label
                .scaleEffect(reduceMotion ? 1 : (configuration.isPressed ? scale : 1))
                .opacity(configuration.isPressed ? pressedOpacity : 1)
                .animation(AppMotion.press, value: configuration.isPressed)
                // Light haptic on press-DOWN only (not release) — the tactile half
                // of "the UI heard me." Fires on device; silent on the simulator.
                .sensoryFeedback(trigger: configuration.isPressed) { _, isPressed in
                    isPressed ? .impact(weight: .light, intensity: 0.6) : nil
                }
        }
    }
}

// MARK: - Entrance reveal

extension View {
    /// 2.0 entrance: fade + a subtle rise (transform — compositor-friendly, no
    /// reflow), driven by a `shown` flag. Pair with `withAnimation(AppMotion.easeOut(…))`
    /// toggling the flag. Under Reduce Motion, callers set `shown = true` WITHOUT
    /// animation, so this renders fully visible at rest — no movement. "Nothing
    /// appears from nothing": even a small rise reads as a natural entrance, not a cut.
    func appReveal(_ shown: Bool, rise: CGFloat = 10) -> some View {
        self
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : rise)
    }
}

// MARK: - Styled text helpers (display / eyebrow)
//
// Return `Text` so callers can still chain alignment/lineSpacing. Uppercasing +
// tracking are applied here so screens never hand-write them.
enum AppText {
    static func eyebrow(_ s: String, color: Color = AppColor.ink40) -> Text {
        Text(s.uppercased()).font(AppFont.eyebrow).tracking(AppFont.Track.eyebrow).foregroundColor(color)
    }
    static func displayHero(_ s: String, color: Color = AppColor.ink) -> Text {
        Text(s.uppercased()).font(AppFont.displayHero).tracking(AppFont.Track.displayHero).foregroundColor(color)
    }
    static func displayTitle(_ s: String, color: Color = AppColor.ink) -> Text {
        Text(s.uppercased()).font(AppFont.displayTitle).tracking(AppFont.Track.displayTitle).foregroundColor(color)
    }
    static func displaySection(_ s: String, color: Color = AppColor.ink) -> Text {
        Text(s.uppercased()).font(AppFont.displaySection).tracking(AppFont.Track.displaySection).foregroundColor(color)
    }
}

/// Light page surfaces vs dark/photographic covers — drives token inversion.
enum AppSurface { case light, dark }

// MARK: - Primary CTA (§2.3)

/// Full-width ink Capsule with a cream uppercase label. On dark/photographic
/// covers it inverts to a cream pill with an ink label.
struct SolidPill: View {
    let title: String
    var surface: AppSurface = .light
    var isEnabled: Bool = true
    var isLoading: Bool = false
    /// VoiceOver reads the human sentence, not the uppercased glyph string.
    var voiceOverLabel: String? = nil
    let action: () -> Void

    private var fill: Color {
        switch surface {
        case .light: return isEnabled ? AppColor.ink : AppColor.ink.opacity(0.40)
        case .dark:  return isEnabled ? AppColor.cream : AppColor.cream.opacity(0.40)
        }
    }
    private var labelColor: Color {
        switch surface {
        case .light: return isEnabled ? AppColor.cream : AppColor.cream.opacity(0.60)
        case .dark:  return isEnabled ? AppColor.ink : AppColor.ink.opacity(0.60)
        }
    }

    var body: some View {
        Button {
            guard isEnabled, !isLoading else { return }
            action()
        } label: {
            ZStack {
                if isLoading {
                    ProgressView().tint(labelColor)
                } else {
                    Text(title.uppercased())
                        .font(AppFont.ctaLabel)
                        .tracking(AppFont.Track.ctaLabel)
                        .foregroundColor(labelColor)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 54)
            .padding(.vertical, 17)
            .background(fill)
            .clipShape(Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(AppPressStyle())
        .disabled(!isEnabled || isLoading)
        .accessibilityLabel(voiceOverLabel ?? title)
    }
}

// MARK: - Secondary / Ghost CTA (§2.4)

/// Transparent Capsule with a hairline border. Non-blocking actions
/// ("Step away", "Continue", "Go back"); no loading state.
struct GhostPill: View {
    let title: String
    var surface: AppSurface = .light
    var isEnabled: Bool = true
    var voiceOverLabel: String? = nil
    let action: () -> Void

    private var border: Color {
        switch surface {
        case .light: return isEnabled ? AppColor.ink.opacity(0.40) : AppColor.hair
        case .dark:  return AppColor.cream72
        }
    }
    private var labelColor: Color {
        switch surface {
        case .light: return isEnabled ? AppColor.ink : AppColor.ink40
        case .dark:  return AppColor.cream
        }
    }

    var body: some View {
        Button {
            guard isEnabled else { return }
            action()
        } label: {
            Text(title.uppercased())
                .font(AppFont.ctaLabel)
                .tracking(AppFont.Track.ctaLabel)
                .foregroundColor(labelColor)
                .frame(maxWidth: .infinity, minHeight: 52)
                .padding(.vertical, 15)
                .overlay(Capsule().strokeBorder(border, lineWidth: 1))
                .contentShape(Capsule())
        }
        .buttonStyle(AppPressStyle())
        .disabled(!isEnabled)
        .accessibilityLabel(voiceOverLabel ?? title)
    }
}

// MARK: - Champagne CTA (UI 2.0 — strong primary on dark immersive grounds)

/// Full-width champagne Capsule with an ink label — the strong primary CTA on
/// dark immersive grounds (Paywall "begin the practice", Session "Begin"), where
/// a ghost outline would read as merely secondary. Champagne (the gold-cream)
/// over espresso reads as the one committed action. Mirrors `SolidPill`'s API
/// (isEnabled / isLoading / voiceOverLabel) so the call site is interchangeable.
struct CreamPill: View {
    let title: String
    var isEnabled: Bool = true
    var isLoading: Bool = false
    /// VoiceOver reads the human sentence, not the uppercased glyph string.
    var voiceOverLabel: String? = nil
    let action: () -> Void

    private var fill: Color { isEnabled ? AppColor.champagne : AppColor.champagne.opacity(0.40) }
    private var labelColor: Color { isEnabled ? AppColor.ink : AppColor.ink.opacity(0.55) }

    var body: some View {
        Button {
            guard isEnabled, !isLoading else { return }
            action()
        } label: {
            ZStack {
                if isLoading {
                    ProgressView().tint(labelColor)
                } else {
                    Text(title.uppercased())
                        .font(AppFont.ctaLabel)
                        .tracking(AppFont.Track.ctaLabel)
                        .foregroundColor(labelColor)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 54)
            .padding(.vertical, 17)
            .background(fill)
            .clipShape(Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(AppPressStyle())
        .disabled(!isEnabled || isLoading)
        .accessibilityLabel(voiceOverLabel ?? title)
    }
}

// MARK: - Quiet action (§2.4, third tier)

/// Borderless centered text button — "Go back" / "Skip". ≥44 target via padding.
struct QuietAction: View {
    let title: String
    var surface: AppSurface = .light
    let action: () -> Void

    private var color: Color { surface == .light ? AppColor.ink62 : AppColor.cream72 }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppFont.bodyMedium)
                .foregroundColor(color)
                .frame(minHeight: 44)
                .padding(.horizontal, Space.sm)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
    }
}

// MARK: - Page header (§2.5)

/// Inline navigation chrome drawn at the top of a page — no UINavigationBar, no
/// bar background, divider, or blur. Back chevron is a 44×44 target even though
/// the glyph is small; centered wordmark or eyebrow step label; balanced trailing.
struct PageHeader<Trailing: View>: View {
    var surface: AppSurface = .light
    /// When set, an eyebrow step label is centered instead of the wordmark.
    var stepLabel: String? = nil
    var showsWordmark: Bool = true
    var onBack: (() -> Void)? = nil
    @ViewBuilder var trailing: () -> Trailing

    init(
        surface: AppSurface = .light,
        stepLabel: String? = nil,
        showsWordmark: Bool = true,
        onBack: (() -> Void)? = nil,
        @ViewBuilder trailing: @escaping () -> Trailing = { EmptyView() }
    ) {
        self.surface = surface
        self.stepLabel = stepLabel
        self.showsWordmark = showsWordmark
        self.onBack = onBack
        self.trailing = trailing
    }

    private var tint: Color { surface == .light ? AppColor.ink : AppColor.cream72 }

    var body: some View {
        ZStack {
            // Center — TRULY centered (ZStack), independent of the edge accessories.
            // The old HStack-balance left the wordmark ~22pt right of center because
            // an empty trailing slot didn't counter the 44pt back chevron.
            if let stepLabel {
                AppText.eyebrow(stepLabel, color: tint)
            } else if showsWordmark {
                // TitheLogo (tightly-cropped) renders correctly at small heights;
                // the official Wordmark SVG (LOGO-03) has a 1080² canvas that
                // collapses the strip to nothing at header size — pending a viewBox crop.
                Image("TitheLogo")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 16)
                    .foregroundColor(tint)
                    .accessibilityHidden(true)
            }

            // Edges — leading back chevron, trailing accessory.
            HStack(spacing: 0) {
                if let onBack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .imageScale(.large)
                            .foregroundColor(tint)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                    .accessibilityLabel("Back")
                } else {
                    Color.clear.frame(width: 44, height: 44)
                }
                Spacer(minLength: 0)
                trailing()
            }
        }
        .frame(height: 44)
    }
}

// MARK: - Input field row (§2.8)

/// Hairline-separated label/value row — no boxed field, no focus ring. The value
/// slot holds the screen's actual TextField/value text. Error surfaces as an
/// oxblood helper line below; the separator stays hair (never turn the field red).
struct FieldRow<Value: View>: View {
    let label: String
    var showsTopHair: Bool = true
    var error: String? = nil
    @ViewBuilder var value: () -> Value

    var body: some View {
        VStack(spacing: 0) {
            if showsTopHair {
                Rectangle().fill(AppColor.hair).frame(height: 1)
            }
            HStack(alignment: .firstTextBaseline, spacing: 16) {
                Text(label.uppercased())
                    .font(AppFont.fieldLabel)
                    .tracking(AppFont.Track.fieldLabel)
                    .foregroundColor(AppColor.ink40)
                Spacer(minLength: 16)
                value()
                    .font(AppFont.body)
                    .multilineTextAlignment(.trailing)
            }
            .padding(.vertical, 13)
            .frame(minHeight: 44)

            if let error {
                HStack {
                    Spacer(minLength: 0)
                    Text(error)
                        .font(AppFont.bodySmall)
                        .foregroundColor(AppColor.oxblood)
                        .multilineTextAlignment(.trailing)
                }
                .padding(.bottom, 8)
            }
        }
        // `.contain`, not `.combine`: the value slot holds a live TextField (KYC
        // rows) — combining would collapse it into a static VoiceOver element.
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Note block (radical-transparency hairline rows)

/// A hairline-framed "label / value" block used on the setup + permission
/// screens (what a permission does / can't do; what an account keeps). No
/// decoration — transparency by type and rule. Spec: account-permissions module.
struct NoteBlock: View {
    struct Item: Identifiable {
        let id = UUID()
        let key: String
        let value: String
    }
    let items: [Item]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                if index != 0 {
                    Rectangle().fill(AppColor.hair).frame(height: 1)
                }
                HStack(alignment: .top, spacing: 14) {
                    Text(item.key.uppercased())
                        .font(AppFont.eyebrow)
                        .tracking(AppFont.Track.eyebrow)
                        .foregroundColor(AppColor.ink40)
                        .frame(width: 96, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true) // wrap, never truncate (matches value)
                        .padding(.top, 2)
                    Text(item.value)
                        .font(AppFont.bodySmall)
                        .foregroundColor(AppColor.ink)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 14)
            }
        }
        .overlay(alignment: .top) { Rectangle().fill(AppColor.hair).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(AppColor.hair).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Gradient ground modifier (UI 2.0)

/// Full-bleed background for an immersive 2.0 ground (pearl / slate / sky / etc.).
/// Screens hold no gradient literals — they call `.appGround(AppGradient.pearl)`.
extension View {
    func appGround(_ gradient: LinearGradient) -> some View {
        background(gradient.ignoresSafeArea())
    }
    /// Flat-color ground (paper = `AppColor.mist`, sky, creamWarm as solids).
    func appGround(_ color: Color) -> some View {
        background(color.ignoresSafeArea())
    }
}

// MARK: - Brand marks (UI 2.0 — official SVG assets, template-tinted per ground)

/// The looping monogram glyph alone (LOGO-08). Template-rendered so it tints to
/// the ground: champagne on pearl/espresso, ink on light, faint on Ready.
///
/// Root cause of the F1 fidelity bug (2026-08-30 fix wave): the "Monogram" SVG
/// ships on a 1080×1080 square canvas with the glyph's own ink occupying only
/// a 504×310 box centered within it (mostly transparent padding). `.scaledToFit()`
/// fits that WHOLE square canvas into `frame(height:)`, so at the small heights
/// this component is actually called with (26pt on commitPaths/commitReview/the
/// shield column), the visible glyph shrinks to a barely-legible sliver — it
/// reads as a "broken placeholder" even though the asset itself is intact.
/// `SplashView.CroppedBrandAsset`, `PermissionsVignettes.PermVignetteBrandAsset`,
/// and `ManifestoView.wordmark` all avoid this by cropping to the glyph's own
/// content box instead of the padded canvas — same technique here, at the
/// source, so every caller (including `ActiveSessionView`'s shield column)
/// inherits the fix.
struct Monogram: View {
    var color: Color = AppColor.champagne
    var height: CGFloat = 40

    /// Both official brand-mark SVGs ship on a 1080-square canvas with the
    /// glyph centered inside it.
    private static let assetCanvasSide: CGFloat = 1080
    /// The monogram glyph's own bounding box within that canvas, in SVG units.
    private static let contentSize = CGSize(width: 504, height: 310)

    var body: some View {
        let scale = height / Self.contentSize.height
        let targetWidth = Self.contentSize.width * scale
        let canvas = Self.assetCanvasSide * scale
        Image("Monogram")
            .renderingMode(.template)
            .resizable()
            .frame(width: canvas, height: canvas)
            .frame(width: targetWidth, height: height)
            .clipped()
            .foregroundColor(color)
            .accessibilityHidden(true)
    }
}

/// Glyph + TITHE vertical lockup (LOGO-12) — Welcome / Ready hero mark.
struct WordmarkLockup: View {
    var color: Color = AppColor.champagne
    var height: CGFloat = 72
    var body: some View {
        Image("WordmarkLockup")
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(height: height)
            .foregroundColor(color)
            .accessibilityLabel("Tithe")
    }
}

// MARK: - Silver card (UI 2.0 — §Path picker / How it works)

/// Full-width metallic card: silver gradient, Title-Case champagne name, one-line
/// cream subtitle, glass ↗ affordance. Selected = oxblood "CHOSEN" badge + oxblood
/// border + oxblood check. Replaces the photo `DestinationCard` for the path
/// picker (05) and How-it-works (04). Single selection → one oxblood per screen.
struct SilverCard: View {
    let name: String
    let subtitle: String
    let isSelected: Bool
    /// Fix round 1 (C1/M1, 2026-10-01). False: a disabled control (VoiceOver hears it as dimmed),
    /// no arrow glyph, no hint. The default leaves every other card unchanged.
    var isAvailable: Bool = true
    let action: () -> Void

    private let cardHeight: CGFloat = 156

    /// Fix round 1 (I2): an unavailable card dims its fill and its name (>= 55%), never its
    /// subtitle, so "Coming soon" keeps full ink on the dimmed fill.
    private var dim: Double { isAvailable ? 1 : TitheOpacity.heavy }

    var body: some View {
        Button(action: action) {
            // Name + one-line descriptor, lower-left (Title Case, not UPPER).
            // The text block drives the height: minHeight keeps the 156pt
            // composition at default type, and the card grows instead of
            // clipping when Dynamic Type scales the subtitle. Gradient and the
            // top row live in background/overlay so they never compete for size.
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text(name)
                    .font(.custom(AppFont.blackFace, size: 26))
                    .tracking(AppFont.Track.displaySection)
                    .foregroundColor(AppColor.ink.opacity(dim))        // card is now light → ink title
                Text(subtitle)
                    .font(AppFont.body)
                    // Fix round 1 (I2): an unavailable card is dimmed by its caller, and ink62 under
                    // that dim read 2.4:1; its subtitle is full ink so it clears 4.5:1 after the dim.
                    .foregroundColor(isAvailable ? AppColor.ink62 : AppColor.ink)      // light card → ink body
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Space.md)
            .padding(.top, 34 + Space.md) // stay clear of the badge/affordance row
            .frame(maxWidth: .infinity, minHeight: cardHeight, alignment: .bottomLeading)
            .background(AppGradient.silverCard.opacity(dim))
            // Top row — CHOSEN badge (left) + glass affordance (right).
            .overlay(alignment: .top) {
                HStack(alignment: .top) {
                    if isSelected {
                        Text("Chosen".uppercased())
                            .font(AppFont.eyebrow)
                            .tracking(AppFont.Track.eyebrow)
                            .foregroundColor(AppColor.cream)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(AppColor.oxblood)
                            .clipShape(Capsule())
                    }
                    Spacer(minLength: 0)
                    if isAvailable { affordance }
                }
                .padding(Space.md)
            }
            .clipShape(RoundedRectangle(cornerRadius: Radius.panel, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Radius.panel, style: .continuous)
                    .strokeBorder(isSelected ? AppColor.oxblood : AppColor.cream22,
                                  lineWidth: isSelected ? 2 : 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: Radius.panel, style: .continuous))
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.92))
        .disabled(!isAvailable)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(name). \(subtitle)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint(isAvailable ? "Double tap to choose" : "")
    }

    private var affordance: some View {
        ZStack {
            Circle().fill(isSelected ? AppColor.oxblood : Color.white.opacity(0.24))
            Circle().strokeBorder(isSelected ? Color.clear : Color.white.opacity(0.5), lineWidth: 1)
            Image(systemName: isSelected ? "checkmark" : "arrow.up.right")
                .imageScale(.small)
                .foregroundColor(AppColor.cream)
        }
        .frame(width: 34, height: 34)
        .animation(.easeInOut(duration: 0.4), value: isSelected)
    }
}

// MARK: - Checklist row (UI 2.0 — audit A2 platforms / A4 commitments)

/// Name (+ optional subtitle) on the left, an oxblood rounded checkbox on the
/// right. Hairline-separated by the caller. Toggles on tap; 44pt target.
struct ChecklistRow: View {
    let title: String
    var subtitle: String? = nil
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AppFont.labelStrong)
                        .foregroundColor(AppColor.ink)
                    if let subtitle {
                        Text(subtitle)
                            .font(AppFont.bodySmall)
                            .foregroundColor(AppColor.ink40)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 12)
                checkbox
            }
            .padding(.vertical, 14)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(subtitle.map { "\(title), \($0)" } ?? title)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }

    private var checkbox: some View {
        RoundedRectangle(cornerRadius: Radius.chip, style: .continuous)
            .fill(isOn ? AppColor.oxblood : Color.clear)
            .overlay(
                RoundedRectangle(cornerRadius: Radius.chip, style: .continuous)
                    .strokeBorder(isOn ? Color.clear : AppColor.ink.opacity(0.30), lineWidth: 1.5)
            )
            .overlay(
                Image(systemName: "checkmark")
                    .resizable().scaledToFit()
                    .frame(width: 12, height: 12)
                    .foregroundColor(AppColor.cream)
                    .opacity(isOn ? 1 : 0)
            )
            .frame(width: 24, height: 24)
            .animation(.easeOut(duration: 0.12), value: isOn)
    }
}

// MARK: - Segmented rating (UI 2.0 — audit A3 "how often does it do this to you?")

/// A 4-segment frequency control (Never / Rarely / Sometimes / Often). The
/// selected segment fills oxblood with a cream label; the rest are hairline-outlined.
struct SegmentedRating: View {
    let options: [String]
    let selectedIndex: Int?
    let onSelect: (Int) -> Void

    var body: some View {
        HStack(spacing: Space.xs) {
            ForEach(options.indices, id: \.self) { i in
                let on = selectedIndex == i
                Button { onSelect(i) } label: {
                    // 44pt minimum target; no lineLimit so labels wrap and the
                    // segment grows under Dynamic Type instead of truncating.
                    Text(options[i])
                        .font(AppFont.bodySmall)
                        .minimumScaleFactor(0.8)
                        .multilineTextAlignment(.center)
                        .foregroundColor(on ? AppColor.cream : AppColor.ink62)
                        .padding(.vertical, 4)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(on ? AppColor.oxblood : Color.clear,
                                    in: RoundedRectangle(cornerRadius: Radius.chip, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: Radius.chip, style: .continuous)
                                .strokeBorder(on ? Color.clear : AppColor.hair, lineWidth: 1)
                        )
                        .contentShape(RoundedRectangle(cornerRadius: Radius.chip, style: .continuous))
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
                .accessibilityLabel(options[i])
                .accessibilityAddTraits(on ? [.isSelected] : [])
            }
        }
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Slide to act (UI 2.0 — the money-moment safety control, §Exit warning 13)

/// REBUILT 2026-08-03 (build-24 walk cascade): the first design put the
/// "Keep going" label INSIDE the slide track, so sliding read as confirming
/// "Keep going" — but any completed slide fired step-away. Members swiped to
/// stay and exited. Now the track carries a persistent "Slide to step away"
/// label and "Keep going" is a separate, unmistakable button below it. The
/// slide friction stays on the destructive action — you have to *mean* it.
/// VoiceOver: keep-going button + a "Step away" custom action, as before.
struct SlideToAct: View {
    var keepGoingLabel: String = "Keep going"
    var stepAwayLabel: String = "Step away"
    let onKeepGoing: () -> Void
    let onStepAway: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var offset: CGFloat = 0
    @State private var completed = false

    private let trackHeight: CGFloat = 60
    private let knob: CGFloat = 52
    private let pad: CGFloat = 4
    /// Fraction of the track the knob must cross to commit.
    private let threshold: CGFloat = 0.85

    var body: some View {
        GeometryReader { geo in
            let trackWidth = geo.size.width
            let maxOffset = max(0, trackWidth - knob - pad * 2)
            let progress: Double = maxOffset > 0 ? Double(min(offset / maxOffset, 1)) : 0

            ZStack(alignment: .leading) {
                // Frosted track
                Capsule()
                    .fill(Color.white.opacity(0.55))
                    .overlay(Capsule().strokeBorder(AppColor.ink.opacity(0.10), lineWidth: 1))

                // Persistent track label: names what the SLIDE does. Fades as
                // the knob crosses it. Decorative for VoiceOver — the action is
                // exposed as a custom action on the keep-going button below.
                Text("Slide to \(stepAwayLabel.lowercased())")
                    .font(AppFont.bodyMedium)
                    .foregroundColor(AppColor.ink40)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.leading, knob)
                    .opacity(max(0, 1 - progress * 1.8))
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)

                // Draggable white knob — the lone sanctioned shadow.
                Elevation.floatingControl(
                    Circle()
                        .fill(Color.white)
                        .frame(width: knob, height: knob)
                        .overlay(
                            Image(systemName: "arrow.right")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(AppColor.ink)
                                .accessibilityHidden(true)
                        )
                )
                .offset(x: pad + offset)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            guard !completed else { return }
                            offset = max(0, min(value.translation.width, maxOffset))
                        }
                        .onEnded { value in
                            guard !completed else { return }
                            // Commit on distance OR a deliberate flick (momentum) —
                            // a quick swipe shouldn't have to reach the full track.
                            // This only advances to the reversible confirm gate.
                            let flicked = value.velocity.width > 600 && offset > maxOffset * 0.4
                            if offset >= maxOffset * threshold || flicked {
                                completed = true
                                withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.8)) {
                                    offset = maxOffset
                                }
                                TitheHaptics.consequence()
                                onStepAway()
                            } else {
                                // Released short — snap back (springs survive interruption).
                                withAnimation(reduceMotion ? nil : AppMotion.snapBack) {
                                    offset = 0
                                }
                            }
                        }
                )
            }
        }
        .frame(height: trackHeight)
        .accessibilityElement(children: .contain)

        // "Keep going" — the safe default, now unmistakably its own control,
        // clear of the slide track (see the rebuild note above).
        Button {
            guard !completed else { return }
            onKeepGoing()
        } label: {
            Text(keepGoingLabel)
                .font(AppFont.labelStrong)
                .foregroundColor(AppColor.ink)
                .frame(maxWidth: .infinity, minHeight: 52)
                .contentShape(Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.55))
        .overlay(Capsule().strokeBorder(AppColor.ink.opacity(0.22), lineWidth: 1))
        .padding(.top, Space.sm)
        .accessibilityAction(named: Text(stepAwayLabel)) { performStepAway() }
    }

    /// Non-drag "Step away" path, exposed as a VoiceOver custom action on the
    /// "Keep going" button (the element focus actually lands on).
    private func performStepAway() {
        guard !completed else { return }
        completed = true
        TitheHaptics.consequence()
        onStepAway()
    }
}

// MARK: - Slide to commit (UI 2.0 core-loop — commitReview's decision control, §4.3)

/// The commitReview money-moment slider. PORTS `SlideToAct`'s drag/velocity/
/// VoiceOver-custom-action machinery above wholesale — same commit-on-
/// distance-OR-flick logic, same snap-back spring, same reduce-motion
/// handling — rather than reinventing it; `SlideToAct` itself is left
/// untouched for its existing Exit Warning consumers. Renders on `TitheDark`
/// grounds (ink-on-dark track, blue fill/knob) rather than the light
/// `AppColor` system `SlideToAct` uses, since commitReview is one of the new
/// dark core-loop screens.
///
/// Threshold/commit state lives in `SlideCommitModel`
/// (Tithe/Components/CoreLoopControls.swift) so `CoreLoopControlsTests` can
/// pin the 72% commit threshold and label swap directly, with no view
/// involved. Claims the drag with a HIGH-PRIORITY gesture per spec §5 — this
/// screen (a cover) has no back-swipe to compete with, unlike `SlideToAct`'s
/// plain `.gesture`.
struct SlideToCommit: View {
    var label: String = "Slide to commit"
    var releaseLabel: String = "Release to commit"
    let onCommit: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var model = SlideCommitModel()
    @State private var offset: CGFloat = 0

    private let trackHeight: CGFloat = 58
    private let knob: CGFloat = 50
    private let pad: CGFloat = 4

    var body: some View {
        GeometryReader { geo in
            let trackWidth = geo.size.width
            let maxOffset = max(0, trackWidth - knob - pad * 2)

            ZStack(alignment: .leading) {
                // Track — ink at 12% on the dark ground.
                Capsule()
                    .fill(TitheDark.ink.opacity(0.12))

                // Fill trailing the knob — blue at 32%, reads as "how far
                // you've committed."
                Capsule()
                    .fill(TitheDark.blue.opacity(0.32))
                    .frame(width: max(knob, offset + knob + pad))
                    .allowsHitTesting(false)

                // Persistent track label, swapping past 72% (spec §4.3).
                // Decorative for VoiceOver — the control's accessible name
                // and custom action (below) carry the real semantics.
                Text(model.label(default: label, release: releaseLabel))
                    .font(TitheType.body17)
                    .foregroundColor(TitheDark.ink70)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.leading, knob)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)

                // Draggable blue knob — the ONE Elevation.floatingControl
                // shadow this control wears.
                Elevation.floatingControl(
                    Circle()
                        .fill(TitheDark.blue)
                        .frame(width: knob, height: knob)
                        .overlay(
                            Image(systemName: "arrow.right")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(TitheDark.inkOnBlue)
                                .accessibilityHidden(true)
                        )
                )
                .offset(x: pad + offset)
                .highPriorityGesture(
                    DragGesture()
                        .onChanged { value in
                            guard !model.committed else { return }
                            offset = max(0, min(value.translation.width, maxOffset))
                            model.update(fraction: maxOffset > 0 ? Double(offset / maxOffset) : 0)
                        }
                        .onEnded { value in
                            guard !model.committed else { return }
                            // Commit on distance OR a deliberate flick
                            // (momentum) — ported verbatim from SlideToAct.
                            let flicked = value.velocity.width > 600 && offset > maxOffset * 0.4
                            if model.pastThreshold || flicked {
                                model.update(fraction: 1)
                                model.release()
                                withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.8)) {
                                    offset = maxOffset
                                }
                                TitheHaptics.commit()
                                onCommit()
                            } else {
                                // Released short — snap back.
                                model.release()
                                withAnimation(reduceMotion ? nil : AppMotion.snapBack) {
                                    offset = 0
                                }
                            }
                        }
                )
            }
        }
        .frame(height: trackHeight)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(label))
        .accessibilityAddTraits(.isButton)
        // Non-drag commit path, exposed both as the default VoiceOver
        // activation (double-tap) and as a named custom action — the same
        // pattern SlideToAct establishes with its "Step away" custom action.
        .accessibilityAction { performCommit() }
        .accessibilityAction(named: Text(label)) { performCommit() }
    }

    /// Non-drag "commit" path, exposed as a VoiceOver action since a timed
    /// drag gesture has no accessible equivalent.
    private func performCommit() {
        guard !model.committed else { return }
        model.update(fraction: 1)
        model.release()
        TitheHaptics.commit()
        onCommit()
    }
}

// MARK: - Account card (UI 2.0 — linked bank / destination account, §Link 09b)

/// A linked-account confirmation row: a bank-glyph tile, the account name and
/// its masked number, and the one sanctioned oxblood check (the "secured"
/// focal). Hairline-framed on Paper, no shadow — elevation is tone + rule, never
/// a drop shadow. Used on Link accounts (09b) once a source/destination account
/// is connected, and re-usable anywhere a linked account is summarized.
struct AccountCard: View {
    let name: String
    var detail: String? = nil
    var systemIcon: String = "building.columns.fill"
    /// The oxblood check is the screen's lone accent; suppress it where a row is
    /// a plain summary line rather than a "secured" confirmation.
    var showsCheck: Bool = true

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: Radius.icon, style: .continuous)
                    .fill(AppColor.ink.opacity(0.06))
                Image(systemName: systemIcon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(AppColor.ink62)
            }
            .frame(width: 38, height: 38)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(AppFont.labelStrong)
                    .foregroundColor(AppColor.ink)
                if let detail {
                    Text(detail)
                        .font(AppFont.bodySmall)
                        .foregroundColor(AppColor.ink40)
                }
            }

            Spacer(minLength: 12)

            if showsCheck {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(AppColor.oxblood)
                    .accessibilityHidden(true)
            }
        }
        .padding(Space.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(
            RoundedRectangle(cornerRadius: Radius.panel, style: .continuous)
                .strokeBorder(AppColor.hair, lineWidth: 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: Radius.panel, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(detail.map { "\(name), \($0), connected" } ?? "\(name), connected")
    }
}
