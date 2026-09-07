import SwiftUI

// MARK: - SignInScreen
//
// Redesign Phase 2 batch 3 (`_claude_code/screens/02-onboarding.md`, `signIn` row — "The
// Threshold", "own screen", same status as `manifesto`/`permissions`: bespoke, not the shared
// `TitheGroundScreen`/`TitheStatementScreen` shell). Router-only — no auth call is made from
// here; every button below is visual-only.
//
// BOUNDARY (per this batch's dispatch — "the shipped threshold/Apple-auth flow is behavior"):
// the app's REAL sign-in surface is `Tithe/Screens/Auth/SignInView.swift`
// (`authService.startSignInWithApple()`, `SignInView.swift:36`) and
// `Tithe/Screens/Screen3_SignIn.swift`. This screen does not call, wrap, or replace either —
// it is a second, side-effect-free call site reachable only via `-titheScreen signIn`, the
// same reasoning `GateScreenTimeScreen.swift`'s own header note already established for its
// boundary. Every action closure here defaults to `{}`.
//
// GROUND TRUTH: `Tithe Prototype.dc.html` node `signIn` -> `<dc-import name="Tithe Sign In"
// cta-bg="#A8C8E6" cta-ink="#2B1F14" apple-bg="#FFFFFF" wordmark-color="#FFFFFF"
// on-complete="{{ stepNext }}">` (`Tithe Prototype.dc.html:36`) — three props override that
// component's own defaults (ctaBg/ctaInk/appleBg/wordmarkColor); everything else (copy, the
// outline pill, the panel/about layouts) renders `Tithe Sign In.dc.html`'s own literal
// defaults, read directly from that file (looked at before writing this screen, not the
// `screens/02-onboarding.md` summary alone — that doc's own prose omits the three prop
// overrides, so the raw `.dc.html` is the actual ground truth per 07-DECISIONS §1).
//
// DIVERGENCE (reported, not resolved) — the imported component's OWN default `ctaBg`/`ctaInk`
// are `#D32929`/`#FAF8F0` (rouge fill, per `screens/02-onboarding.md`: "This is one of the only
// two places rouge is used as a fill"), but `Tithe Prototype.dc.html`'s call site OVERRIDES
// those two props to `#A8C8E6`/`#2B1F14` (skye fill, espressoDeep ink — the standard primary
// CTA recipe used everywhere else in the app). The prototype's own screen-index caption
// ("The Threshold") and the section doc both describe the rouge recipe; the actual render is
// skye. Ground truth (07-DECISIONS §1) is the literal call site, so this screen renders the
// PANEL PRIMARY CTA in skye/espressoDeep, matching what a capture of the real prototype
// actually shows — not the section doc's rouge description. Flagged for prototype-source
// reconciliation (either the call site's override is stale, or the section doc needs updating).
//
// A8 / D9 (`.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §A, §D) — dated 2026-09-02: A8 ruled
// email/password auth PROPOSED, NOT SHIPPED ("designs may show it labeled as proposed");
// D9 records the same finding for this exact node ("Sign In: email+password panel with
// 'Create account' — A8 ruled email/password auth is PROPOSED, not shipped. Implementation
// ships threshold + Apple path; email panel held behind A8 until auth ships"). Per this batch's
// dispatch instruction, the panel below IS rendered as the frame draws it (visual fidelity —
// the frame's own markup includes the full email/password panel, `Tithe Sign In.dc.html:61-68`)
// but the email/password fields and their "Create account"/"Sign in" primary button are
// COSMETIC ONLY: `primaryAction` is a no-op stub (mirrors the frame's own `noop: () => {
// if (p2.onComplete) p2.onComplete(); }` — a callback that is never wired to a real submit in
// this prototype either). REPORTED, not silently resolved: shipping this panel pixel-for-pixel
// risks reading as a working email/password flow when A8/D9 say that flow does not exist yet.
// The real gate belongs in `SignInView.swift`/`Screen3_SignIn.swift` when/if A8 is superseded.
struct SignInScreen: View {
    var toCreateAccount: () -> Void = {}
    var toSignInWithApple: () -> Void = {}

    /// Local view-state only — mirrors `Tithe Sign In.dc.html`'s own `state = { view:
    /// 'threshold', ... }`. Never written to `OnboardingState`/`AuthService`, same "router-only,
    /// local @State" reasoning `AuditPlatformsScreen.swift`'s own header note establishes.
    private enum View_: Equatable {
        case threshold, create, form, about
    }

    @State private var view: View_ = .threshold
    @State private var email = ""
    @State private var password = ""
    @State private var revealPassword = false
    @State private var focusedField: Field?

    private enum Field { case email, password }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .bottom) {
            photoLayer
            scrimLayer
            GrainLayer(opacity: Metrics.grainOpacity, tileSize: Metrics.grainTileSize)
                .allowsHitTesting(false)
            liftLayer

            wordmark

            switch view {
            case .threshold: thresholdBlock
            case .create, .form: panelBlock
            case .about: aboutBlock
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
        // M-1 (whole-branch review, 2026-09-07): was unguarded. CLAUDE.md's
        // Animation Rules require imperative animation to be wrapped in
        // `TitheAnimation.motion(_:reduceMotion:)`, which returns `nil` when
        // Reduce Motion is on — and `.animation(nil, value:)` is the correct
        // way to say "no animation" to SwiftUI.
        .animation(TitheAnimation.motion(.easeOut(duration: Metrics.viewSwapDuration),
                                         reduceMotion: reduceMotion),
                   value: view)
    }

    // MARK: - Layers

    /// CROP DIVERGENCE — RESOLVED 2026-09-02 (dated correction; this block previously said the
    /// crop was empirical and unresolved — that was true when written, is no longer true, and
    /// is corrected here rather than silently edited, per this repo's code-is-truth rule). The
    /// prior text below is kept for the iteration history; the crop itself is no longer
    /// empirical — see `Metrics.photoDisplayWidth/Height/OffsetX/OffsetY` above and
    /// `.superpowers/sdd/2026-09-02-redesign-phase0/signin-crop-diagnosis.md`.
    ///
    /// This is NOT a plain center-cropped `.scaledToFill()`. The prototype's `image-slot`
    /// custom element persists a per-slot PAN/ZOOM state in a sidecar
    /// (`.image-slots.state.json`, key `"signin-bleed"`:
    /// `{"s":1,"x":49.41218597822196,"y":-1.1102230246251565e-14}`) that the tool applies on
    /// top of its own base fit. That runtime's transform math (`image-slot.js`'s `_geom()`/
    /// `_applyView()`) has now been read directly and is a plain CSS cover-fit + percent-pan
    /// formula — fully derivable, not guessed (diagnosis §1-2).
    ///
    /// PRIOR ITERATION HISTORY (kept, not hidden): 38.33% -> 30.21% (Wordmark/Monogram
    /// canvas-padding bug fixed, see `TitheWordmark` below) -> 28.42% (crop nudged toward the
    /// reference by eye, EMPIRICAL) -> 31.22% (a landmark-based nudge using the lamb's darkest
    /// pixel as a proxy for its eye — REGRESSED, reverted to 28.42%). That empirical 28.42% was
    /// flagged MUST-DIAGNOSE (>2.5% on a photo screen) because a whole-band mean-color check
    /// found the AGGREGATE color already correct (ref/shot channel means within ~1.5 of each
    /// other) — meaning the residual was a POSITION offset, not a scrim/color bug, and the
    /// empirical scale/offset pair turned out to be ~41% over-zoomed vs. the prototype's actual
    /// cover-fit (`s=1`, no extra zoom). The diagnosis recovered the exact formula from the
    /// sidecar + runtime (no founder photography needed) and this fix applies it — see the
    /// re-measured percentage in `phase2c-report.md`'s signIn follow-up section.
    private var photoLayer: some View {
        Image(Metrics.photo)
            .resizable()
            .frame(width: Metrics.photoDisplayWidth, height: Metrics.photoDisplayHeight)
            .offset(x: -Metrics.photoOffsetX, y: -Metrics.photoOffsetY)
            // H-3(ii) (whole-branch review, 2026-09-07): was
            // `.frame(width: 402, height: 874, alignment: .topLeading)` — the
            // photo's crop box pinned to one device's frame. The width now
            // comes from the container; the 874 stays, because it is the
            // design frame's HEIGHT and the crop depends on it (a separate
            // measurement, not bundled here).
            .frame(height: 874, alignment: .topLeading)
            .containerRelativeFrame(.horizontal, alignment: .topLeading)
            .clipped()
    }

    /// "Scrim `rgba(20,14,14,0.56)` (0.66 behind a panel)."
    private var scrimLayer: some View {
        Color(red: 20 / 255, green: 14 / 255, blue: 14 / 255)
            .opacity(view == .threshold ? Metrics.scrimThreshold : Metrics.scrimPanel)
            .allowsHitTesting(false)
    }

    /// "Bottom lift: 402 × 300, linear-gradient(0deg, rgba(24,18,18,0.62), rgba(24,18,18,0))."
    private var liftLayer: some View {
        LinearGradient(
            colors: [Metrics.liftColor.opacity(0.62), Metrics.liftColor.opacity(0)],
            startPoint: .bottom,
            endPoint: .top
        )
        .frame(height: Metrics.liftHeight)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .allowsHitTesting(false)
    }

    /// "236 × 29.65 at left 83, top 422, #FFFFFF, opacity 0.96."
    ///
    /// BUG FIX (iteration 1 -> 2, measured against `reference/signIn.png`): naive
    /// `Image("Wordmark").resizable().scaledToFit().frame(width: 236, height: 29.65)` rendered
    /// a wordmark a fraction of the intended size. `Wordmark.imageset/LOGO-03.svg`'s content
    /// (the same glyph path `Tithe Sign In.dc.html` draws inline with `viewBox="241 502 597
    /// 75"`) sits centered inside a padded 1080×1080 square canvas — the SAME layout
    /// `Monogram`'s own doc comment already documents for the mark glyph
    /// (`Tithe/Components/AppControls.swift:462-480`), just with a different content box.
    /// `scaledToFit` fits the WHOLE 1080-square canvas into the 236×29.65 frame, shrinking the
    /// actual glyph to a sliver. Fixed with `Monogram`'s own technique: scale by content
    /// height, size the canvas at that scale, then frame/clip down to the target box — a
    /// second call site for the same fix, not a shared component (no promotion attempted this
    /// batch; `WordmarkLockup`'s own sibling component in `AppControls.swift` does not need
    /// this fix because it uses `scaledToFit` at content-driven full width, never a fixed
    /// content-box frame).
    private var wordmark: some View {
        // A11y-corpus round, 2026-09-07: this `.accessibilityHidden(true)`
        // overrode `TitheWordmark`'s own label, so the threshold's wordmark was
        // silent. `Tithe Sign In.dc.html:43` is
        // `<svg role="img" aria-label="Tithe">`.
        TitheWordmark(height: Metrics.wordmarkHeight)
            .foregroundStyle(Color.white.opacity(Metrics.wordmarkOpacity))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(.leading, Metrics.wordmarkLeft)
            .padding(.top, Metrics.wordmarkTop)
            .titheMarkAccessibility()
    }

    // MARK: - Threshold view (default)

    private var thresholdBlock: some View {
        VStack(spacing: Metrics.thresholdGap) {
            outlinePill
            signInTextButton
        }
        .padding(.horizontal, Metrics.thresholdHorizontalPadding)
        .padding(.bottom, Metrics.thresholdBottomPadding)
    }

    /// "Outline pill 58pt, 1pt rgba(237,231,211,0.62), ink #EDE7D3, label 'Create an account'."
    /// Not `TithePillButton.Style.outlineDark` — that style's border is `creamInk` (`#F1F1EB`)
    /// at `TitheOpacity.light` (0.15), not this exact `flowCreamDark`/0.62 pair (same class of
    /// divergence `ManifestoScreen.swift`'s own CTA note already flags for its outline pill —
    /// not resolved here either, a bespoke button matching the measured spec instead).
    private var outlinePill: some View {
        Button(action: { view = .create }) {
            Text(Copy.createAccount)
                .font(TitheTypography.ctaLabel)
                .tracking(TitheTypography.RedesignTracking.ctaLabel)
                .foregroundStyle(TitheColors.flowCreamDark)
                // Inside the pill's fixed `Metrics.pillHeight`, which dominates
                // this 17 x 1.20 = 20.4pt box. Placed BEFORE the frame — see
                // TithePillButton's own note on why placement is load-bearing.
                .titheLineBox(.ctaLabel)
                .frame(maxWidth: .infinity)
                .frame(height: Metrics.pillHeight)
                .overlay(
                    Capsule().stroke(TitheColors.flowCreamDark.opacity(Metrics.outlineBorderOpacity), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    /// "Text button 'Sign in', Medium 18, #EDE7D3, padding 8/16." No named 18pt/Medium token —
    /// direct `.custom` call site, same escape hatch `TitheRateRow.name`'s own doc comment
    /// establishes for its own between-tokens size.
    private var signInTextButton: some View {
        Button(action: { view = .form }) {
            Text(Copy.signIn)
                .font(Font.custom(TitheTypography.Face.medium, size: 18, relativeTo: .body))
                .foregroundStyle(TitheColors.flowCreamDark)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Panel view (create / sign in)

    private var panelBlock: some View {
        VStack(alignment: .leading, spacing: Metrics.panelGap) {
            Text(panelKicker)
                .font(Font.custom(TitheTypography.Face.medium, size: 13, relativeTo: .caption))
                .tracking(13 * 0.16)
                .textCase(.uppercase)
                .foregroundStyle(TitheColors.flowCreamDark.opacity(Metrics.kickerOpacity))

            appleButton

            Text(Copy.orEmail)
                .font(Font.custom(TitheTypography.Face.medium, size: 13, relativeTo: .caption))
                .tracking(13 * 0.16)
                .textCase(.uppercase)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .foregroundStyle(TitheColors.flowCreamDark.opacity(Metrics.dividerOpacity))

            emailField
            passwordField
            primaryPanelCTA
            backTextButton
        }
        .padding(.horizontal, Metrics.panelHorizontalPadding)
        .padding(.top, Metrics.panelTopPadding)
        .padding(.bottom, Metrics.panelBottomPadding)
        .frame(maxWidth: .infinity)
        .background(panelBackground)
    }

    /// "background rgba(24,18,18,0.72) with a 22pt blur." SwiftUI has no exact `backdrop-
    /// filter: blur(22px)` equivalent — `.ultraThinMaterial` approximates the blur, tinted to
    /// the spec's own rgba on top (same "not byte-accurate, flagged" reasoning
    /// `TitheGroundScreen`'s own `GrainLayer` doc comment already established for its SVG
    /// substitution).
    private var panelBackground: some View {
        Color(red: 24 / 255, green: 18 / 255, blue: 18 / 255)
            .opacity(0.72)
            .background(.ultraThinMaterial)
    }

    private var panelKicker: String { view == .create ? Copy.createAccount : Copy.signIn }

    /// "Apple button 58pt pill, #EDE7D3 fill, #1E1515 ink, glyph 16×19 + label." No
    /// `TithePillButton` style matches this exact fill/ink pair — bespoke button, same
    /// divergence class as `outlinePill` above.
    private var appleButton: some View {
        Button(action: toSignInWithApple) {
            HStack(spacing: 9) {
                Image(systemName: "apple.logo")
                    .font(.system(size: 16, weight: .medium))
                Text(view == .create ? Copy.createWithApple : Copy.continueWithApple)
                    .font(TitheTypography.ctaLabel)
                    .tracking(TitheTypography.RedesignTracking.ctaLabel)
                    .titheLineBox(.ctaLabel)
            }
            .foregroundStyle(TitheColors.espressoDeep)
            .frame(maxWidth: .infinity)
            .frame(height: Metrics.pillHeight)
            .background(TitheColors.flowCreamDark)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    /// "Fields: height 54, radius 999, fill rgba(237,231,211,0.10), 1.5pt border
    /// rgba(237,231,211,0.24) -> skye on focus, text 19pt #EDE7D3, placeholder at 0.38."
    private var emailField: some View {
        TextField("", text: $email, prompt: placeholderText(Copy.emailPlaceholder))
            .font(Font.custom(TitheTypography.Face.medium, size: 19, relativeTo: .body))
            .foregroundStyle(TitheColors.flowCreamDark)
            .padding(.horizontal, 20)
            .frame(height: Metrics.fieldHeight)
            .background(TitheColors.flowCreamDark.opacity(Metrics.fieldFillOpacity))
            .overlay(fieldBorder(isFocused: focusedField == .email))
            .clipShape(Capsule())
            .textInputAutocapitalization(.never)
            .keyboardType(.emailAddress)
            .onTapGesture { focusedField = .email }
    }

    /// "Password field has a 40pt reveal button inset right 8, top 7."
    private var passwordField: some View {
        ZStack(alignment: .trailing) {
            Group {
                if revealPassword {
                    TextField("", text: $password, prompt: placeholderText(Copy.passwordPlaceholder))
                } else {
                    SecureField("", text: $password, prompt: placeholderText(Copy.passwordPlaceholder))
                }
            }
            .font(Font.custom(TitheTypography.Face.medium, size: 19, relativeTo: .body))
            .foregroundStyle(TitheColors.flowCreamDark)
            .padding(.leading, 20)
            .padding(.trailing, 58)
            .frame(height: Metrics.fieldHeight)
            .onTapGesture { focusedField = .password }

            Button(action: { revealPassword.toggle() }) {
                Image(systemName: revealPassword ? "eye.slash" : "eye")
                    .foregroundStyle(TitheColors.flowCreamDark.opacity(Metrics.revealIconOpacity))
                    .frame(width: 40, height: 40)
                    // M-12: 44pt hit region without moving the 40pt visual box.
                    .contentShape(Rectangle().inset(by: Metrics.revealTapTargetInset))
            }
            .buttonStyle(.plain)
            .padding(.trailing, 8)
            .accessibilityLabel("Show password")
        }
        .background(TitheColors.flowCreamDark.opacity(Metrics.fieldFillOpacity))
        .overlay(fieldBorder(isFocused: focusedField == .password))
        .clipShape(Capsule())
    }

    private func placeholderText(_ text: String) -> Text {
        Text(text).foregroundStyle(TitheColors.flowCreamDark.opacity(Metrics.placeholderOpacity))
    }

    private func fieldBorder(isFocused: Bool) -> some View {
        Capsule().stroke(
            isFocused ? TitheColors.skye : TitheColors.flowCreamDark.opacity(Metrics.fieldBorderOpacity),
            lineWidth: 1.5
        )
    }

    /// See the type-level DIVERGENCE note: ground truth (`Tithe Prototype.dc.html:36`'s
    /// `cta-bg="#A8C8E6" cta-ink="#2B1F14"` props) overrides the imported component's own
    /// rouge default — this is what actually renders.
    private var primaryPanelCTA: some View {
        Button(action: {}) {
            Text(view == .create ? Copy.createAccountCTA : Copy.signInCTA)
                .font(TitheTypography.ctaLabel)
                .tracking(TitheTypography.RedesignTracking.ctaLabel)
                .foregroundStyle(TitheColors.espressoDeep)
                .titheLineBox(.ctaLabel)
                .frame(maxWidth: .infinity)
                .frame(height: Metrics.pillHeight)
                .background(TitheColors.skye)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private var backTextButton: some View {
        Button(action: { view = .threshold; focusedField = nil }) {
            Text(Copy.back)
                .font(TitheTypography.bodyMedium)
                .foregroundStyle(TitheColors.flowCreamDark.opacity(0.7))
                .titheLineBox(.bodyMedium)
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, alignment: .center)
    }

    // MARK: - About view (reachable only via internal state — the frame itself wires no
    // visible trigger to it either, `Tithe Sign In.dc.html`'s own `renderVals()` defines
    // `toAbout` but no button in that file's markup calls it; kept here for completeness/pin
    // coverage, not exposed through any tap target on this screen, matching ground truth).

    private var aboutBlock: some View {
        VStack(alignment: .leading, spacing: Metrics.panelGap) {
            Text(Copy.aboutHeadline)
                .font(Font.custom(TitheTypography.Face.bold, size: 24, relativeTo: .title2))
                .tracking(24 * -0.026)
                .lineSpacing(4)
                .foregroundStyle(TitheColors.flowCreamDark)
            Text(Copy.aboutBody)
                .font(TitheTypography.bodyMedium)
                .foregroundStyle(TitheColors.flowCreamDark.opacity(0.62))
                .titheLineBox(.bodyMedium)
            Button(action: { view = .threshold }) {
                Text(Copy.back)
                    .font(TitheTypography.bodyMedium)
                    .foregroundStyle(TitheColors.flowCreamDark)
                    .titheLineBox(.bodyMedium)
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(TitheColors.flowCreamDark.opacity(0.4)).frame(height: 1)
                    }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 36)
        .padding(.vertical, 34)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color(red: 24 / 255, green: 18 / 255, blue: 18 / 255)
                .opacity(0.82)
                .background(.ultraThinMaterial)
        )
    }

    // MARK: - Copy (verbatim — `Tithe Sign In.dc.html`'s own literal defaults)
    private enum Copy {
        static let createAccount = "Create an account"
        static let signIn = "Sign in"
        static let createWithApple = "Create with Apple"
        static let continueWithApple = "Continue with Apple"
        static let orEmail = "Or use your email"
        static let emailPlaceholder = "Email"
        static let passwordPlaceholder = "Password"
        static let createAccountCTA = "Create account"
        static let signInCTA = "Sign in"
        static let back = "Back"
        static let aboutHeadline = "The world profits from your attention. It is time you did too."
        static let aboutBody = "Fourteen days, then $9.99 a month or $79.99 a year. All are invited. Not all will stay."
    }

    private enum Metrics {
        static let photo = "signInGround-default"
        /// 2026-09-02 fix: replaces the empirical (eyeballed, ~41% over-zoomed) values with
        /// the prototype's own recovered pan-tool formula for slot key "signin-bleed" — see
        /// `.superpowers/sdd/2026-09-02-redesign-phase0/signin-crop-diagnosis.md` §2. Source
        /// asset is 1206×798pt; `.image-slots.state.json`'s `"signin-bleed"` entry is
        /// `{"s":1,"x":49.41218597822196,"y":≈0}`, and `image-slot.js`'s own `_geom()`/
        /// `_applyView()` cover-fit + percent-pan math (base = max(fw/iw, fh/ih), k = base*s)
        /// derives these four constants exactly — not re-eyeballed.
        static let photoDisplayWidth: CGFloat = 1206 * 874.0 / 798.0   // 1320.857142857143
        static let photoDisplayHeight: CGFloat = 874                    // exact — cover-fit
                                                                          // baseline, s=1, no
                                                                          // extra zoom
        static let photoOffsetX: CGFloat = 260.791583797                // was 235
        static let photoOffsetY: CGFloat = 0                             // was -20 (y-pan is
                                                                          // float noise for 0)
        static let grainOpacity: Double = 0.14
        static let grainTileSize: CGFloat = 180
        static let scrimThreshold: Double = 0.56
        static let scrimPanel: Double = 0.66
        static let liftColor = Color(red: 24 / 255, green: 18 / 255, blue: 18 / 255)
        static let liftHeight: CGFloat = 300
        // "236 × 29.65" — width falls out of `TitheWordmark`'s own content-aspect math given
        // this height; not passed separately (see `TitheWordmark`, below the screen struct).
        static let wordmarkHeight: CGFloat = 29.65
        static let wordmarkLeft: CGFloat = 83
        static let wordmarkTop: CGFloat = 422
        static let wordmarkOpacity: Double = 0.96
        static let pillHeight: CGFloat = 58
        static let thresholdGap: CGFloat = 22
        static let thresholdHorizontalPadding: CGFloat = 48
        static let thresholdBottomPadding: CGFloat = 34
        static let outlineBorderOpacity: Double = 0.62
        static let panelGap: CGFloat = 18
        static let panelHorizontalPadding: CGFloat = 32
        static let panelTopPadding: CGFloat = 28
        static let panelBottomPadding: CGFloat = 34
        static let kickerOpacity: Double = 0.5
        static let dividerOpacity: Double = 0.45
        static let fieldHeight: CGFloat = 54
        static let fieldFillOpacity: Double = 0.10
        static let fieldBorderOpacity: Double = 0.24
        static let placeholderOpacity: Double = 0.38
        static let revealIconOpacity: Double = 0.55
        /// The cross-fade between the two sign-in views. Unchanged value; it
        /// is named here so M-1's `TitheAnimation.motion(_:)` wrap reads as a
        /// wrap and not as a retune.
        static let viewSwapDuration: Double = 0.22
        /// M-12 (whole-branch review, 2026-09-07). The reveal control's VISUAL
        /// box is 40pt, which `05-VISUAL-VERIFICATION §5` fails at ≥44. The
        /// box is not grown — that would move the icon 2pt in its
        /// trailing-aligned slot — the HIT REGION is, by insetting the content
        /// shape negatively: 40 + 2 x 2 = 44. Zero layout change by
        /// construction.
        static let revealTapTargetInset: CGFloat = -2
    }
}

// MARK: - TitheWordmark
//
// See `SignInScreen.wordmark`'s BUG FIX doc comment for why this exists — `Image("Wordmark")`
// needs the same content-box/canvas math `Monogram` already applies for the mark glyph
// (`Tithe/Components/AppControls.swift:458-481`), and a second call site
// (`PermissionsScreen`'s Screen Time device mock) needed it too, so it is promoted here rather
// than duplicated a third time. Internal, not `private` — shared across this batch's two files.
struct TitheWordmark: View {
    var height: CGFloat = 29.65

    /// `LOGO-03.svg`'s content box within its own 1080-square canvas, matching `Tithe Sign
    /// In.dc.html`'s inline `viewBox="241 502 597 75"` (the same glyph path, tight-cropped).
    private static let contentSize = CGSize(width: 597, height: 75)
    private static let canvasSide: CGFloat = 1080

    var body: some View {
        let scale = height / Self.contentSize.height
        let width = Self.contentSize.width * scale
        let canvas = Self.canvasSide * scale
        Image("Wordmark")
            .renderingMode(.template)
            .resizable()
            .frame(width: canvas, height: canvas)
            .frame(width: width, height: height)
            .clipped()
            // A11y-corpus round, 2026-09-07: the label was here already; the
            // `role="img"` half of `Tithe Sign In.dc.html:43` /
            // `Tithe Permissions.dc.html:73` / `Tithe Shield.dc.html:55` was not.
            .titheMarkAccessibility()
    }
}

#Preview("signIn — threshold") {
    SignInScreen()
}
