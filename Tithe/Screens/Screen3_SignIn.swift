import SwiftUI

// MARK: - Sign in — the Threshold (comp `Tithe Sign In.dc.html`, flow board 02·Threshold)
//
// RESTYLE of the previous mist setup screen to the founder's threshold comp:
// a full-bleed editorial photograph (the `signinBackdrop` R9 slot — contract,
// scrim and geometry live in `ImagerySlot.swift`), the white wordmark dead-
// centre, and two routes at the foot — "Create an account" (outline pill) and
// "Sign in" (text action). Both open the same bottom panel with their own
// kicker, per the flow board: "Create an account or sign in. Both open the
// same panel with their own copy. The info dot carries the trial terms."
//
// WHAT THE PANEL SHIPS, AND WHAT IT DOES NOT (rulings A8 + D9): the comp
// draws an email+password form with its own CTA under the Apple button. A8
// holds email/password auth as PROPOSED, NOT SHIPPED — the existing Apple
// flow is the only live auth — so the panel renders the Apple path ONLY.
// The pure register below (`SignInThreshold.shippedAuthRoutes`) is the gate:
// the panel renders exactly that list, and a route added without an A8
// reversal dies in `SignInThresholdTests.testTheShippedAuthRoutesAreAppleThenEmail_A8Reversed`
// (A8 itself was REVERSED by the founder on 2026-09-28; register §T addenda 29, 33, 34).
//
// BOARD OVERRIDES (flow board 02·Threshold cell, which wins over comp
// defaults): apple-bg #FFFFFF, wordmark-color #FFFFFF. (cta-bg #A8C8E6 /
// cta-ink #2B1F14→#1E1515 per R8 style the email CTA, which A8 holds — they
// ship with that form, not before.)
//
// INFO DOT (judgment, documented): the comp's DCLogic carries a `toAbout`
// transition and an about view, but its threshold MARKUP renders no control
// that calls it — the affordance exists only in the board caption ("The info
// dot carries the trial terms"). The minimal affordance the caption describes
// is added here: a small circled-i at the trailing edge of the sign-in row,
// opening the about panel (headline + D10-confirmed trial terms + Back).
//
// ESPRESSO-ONLY: the comp draws this surface on the espresso/photo ground in
// both modes (same posture as `EditorialImageView.ground`); the subtree is
// pinned to the dark scheme so system materials cannot flip it paper.
//
// PRESERVED BEHAVIOR (this is a restyle, not an auth change):
//   • Forward-arrival skip for already-authenticated members (`onAppear`).
//   • Advance on successful sign-in (`onChange(of: currentUser)`).
//   • The already-signed-in Apple button becomes "Continue" and advances.
//   • Loading overlay while `authService.isLoading` (espresso wash + cream
//     spinner, was ink-on-mist).
//   • `authService.errorMessage` rendered inline (dark-ground destructive,
//     was oxblood-on-mist) — in the panel, and above the threshold actions
//     if the member backed out mid-error.
//   • The "Why Sign in with Apple?" SuedeInfoSheet, reachable from the trust
//     line inside the panel (was the footnote under the mist button).
//   • Back to the previous onboarding step: the chevron, threshold view only
//     (the panel's own "Back" returns to the threshold instead).
// REMOVED WITH THE MIST SURFACE: its kicker/title/NoteBlock prose ("No
// account needed. Until now." etc.) — the comp threshold carries no prose;
// those strings were pending CMO review and never approved.
//
// KNOWN DEVIATION: the comp's grain layer (line 33 — grain.svg at 180px,
// opacity 0.14, mix-blend overlay) is not reproduced, matching
// Screen1_Thesis, the other live slot surface; grain is a DS-wide texture
// decision, not this lane's.

// MARK: - The threshold register (pure, testable)

/// The comp's DCLogic state machine as a pure value: which pane is up, what
/// the panel says for each route in, and — the load-bearing part — which auth
/// routes exist at all. Extracted from the view so `SignInThresholdTests` can
/// pin it without a render pass (house pattern: `FocusAuthorizationPrompt`).
enum SignInThreshold {

    /// comp: state.view ∈ threshold / create / form / about ("form" is the
    /// sign-in variant of the same panel).
    enum Pane: Equatable {
        case threshold
        case create
        case signIn
        case about
    }

    /// A8 (email/password PROPOSED, NOT SHIPPED) was REVERSED by the founder on 2026-09-28:
    /// ruling 7 of register §T addendum 29, amended by 33 ("Password, not magic link"),
    /// plan approved at 34. Apple first (guideline 4.8), email second. The panel renders
    /// exactly this list; `testTheShippedAuthRoutesAreAppleThenEmail_A8Reversed` pins it.
    enum AuthRoute: Equatable, Hashable {
        case apple
        case email
    }
    static let shippedAuthRoutes: [AuthRoute] = [.apple, .email]

    /// comp: panelKicker = view === 'create' ? createLabel : signInLabel.
    static func panelKicker(for pane: Pane) -> String? {
        switch pane {
        case .create:            return CopyBank.SignIn.createAccount
        case .signIn:            return CopyBank.SignIn.signInAction
        case .threshold, .about: return nil
        }
    }

    /// The two panels wear DIFFERENT Back treatments, deliberately (comp
    /// lines 70 and 78): the auth panel's Back is CENTRED and quiet (cream
    /// at 0.7, no rule); the about panel's Back is LEADING, full cream,
    /// with a 1px bottom rule at cream 0.4. Registered here so the
    /// differentiation is a pinned fact, not a styling accident.
    enum BackTreatment: Equatable {
        case centeredQuiet
        case leadingUnderlined
    }
    static func backTreatment(for pane: Pane) -> BackTreatment? {
        switch pane {
        case .create, .signIn: return .centeredQuiet
        case .about:           return .leadingUnderlined
        case .threshold:       return nil   // no panel; the chevron goes back instead
        }
    }

    /// comp: appleLabel = view === 'create' ? 'Create with Apple'
    /// : 'Continue with Apple'. The already-signed-in "Continue" path
    /// predates this restyle and survives it (preserved behavior).
    static func appleLabel(for pane: Pane, isSignedIn: Bool) -> String {
        if isSignedIn { return CopyBank.SignIn.continueSignedIn }
        return pane == .create
            ? CopyBank.SignIn.createWithApple
            : CopyBank.SignIn.continueWithApple
    }
}

// MARK: - Palette (named constants; comp + board provenance, contrast noted)

/// Colors this surface adds on top of the slot's own scrim guarantee. Every
/// value is a named constant with its provenance; contrast figures are against
/// the WORST case — the scrim ramp's minimum in the band the element occupies,
/// composited over a pure-white photograph (the same posture as
/// `ImagerySlotContract.Scrim.legibilityFloor`).
private enum ThresholdPalette {

    /// Board override `wordmark-color="#FFFFFF"` (02·Threshold cell — the
    /// board wins over the comp's prop default). A GRAPHIC, not text: WCAG
    /// 1.4.11 asks 3:1, and white over the 0.56 wash on a white photograph
    /// measures ~4.1:1. The only raw white on this surface besides the Apple
    /// button's board-ruled ground.
    static let wordmark = Color(hex: "FFFFFF")

    /// comp outlineInk #EDE7D3 → the house on-dark cream (#FFF6D0). The comp's
    /// web-DS cream has no app constant, and adding a fourth cream family is
    /// the drift R8 exists to forbid. cream over the action band's worst
    /// ground (wash ≥ 0.66 there) ≥ 4.5:1 (the 0.62 floor already clears AA
    /// for this cream — pinned in ImageryScrimTests).
    static let actionInk = AppColor.cream

    /// comp outlineBorder rgba(237,231,211,0.62), same cream mapping, alpha
    /// preserved. Non-text (3:1): ~3.4:1 over the pill band's worst ground.
    static let outlineBorder = AppColor.cream.opacity(0.62)

    /// Board override `apple-bg="#FFFFFF"` — one of Apple's approved button
    /// styles (white). Label/logo ink is the R8 espresso anchor per the comp's
    /// appleInk default (#1E1515): 16.9:1 on white.
    static let appleSurface = Color(hex: "FFFFFF")
    static let appleInk = FocusHomePalette.espresso800

    /// Panel/about sheet ground: comp rgba(24,18,18,0.72)/(0.82) + blur(22).
    /// R8-spirit recolor to the espresso anchor rgb(30,21,21), alphas
    /// preserved (judgment at site, imagery-lane precedent — R8's letter
    /// names only #2B1F14). The blur is the system material underneath.
    static let panelWash = FocusHomePalette.espresso800.opacity(0.72)
    static let aboutWash = FocusHomePalette.espresso800.opacity(0.82)

    /// comp: the full-frame scrim deepens 0.56 → 0.66 while a panel is up.
    /// The slot contract is static, so the difference is this view-level
    /// wash: 1 − (1−0.56)(1−x) = 0.66 → x = 0.10/0.44.
    static let panelDim = FocusHomePalette.espresso800.opacity(0.10 / 0.44)

    /// Kicker: comp cream at 0.50 raised to the house cream72 token —
    /// 0.50 lands ~3.9:1 over the panel's worst ground, under AA for its
    /// 11pt caps; cream72 measures ~6.5:1. (Same raise-to-floor posture as
    /// the editorialFade stops.)
    static let kicker = AppColor.cream72

    /// Secondary panel text (trust line, auth-panel Back, about body): comp
    /// alphas 0.62–0.70 unified on the cream72 token, ~6.5:1 over the
    /// panel's worst ground.
    static let secondary = AppColor.cream72

    /// The about-panel Back's bottom rule: comp border-bottom 1px
    /// rgba(237,231,211,0.4) — house cream, comp alpha preserved.
    /// Decorative rule under full-cream text; not a contrast carrier.
    static let backRule = AppColor.cream.opacity(0.40)

    /// Inline auth errors on the espresso panel. `TitheColors.rougeWarm`
    /// (~5:1 on flat espresso) drops under AA over the panel's worst
    /// composite; the immersive dark-ground destructive (#E8908F) holds
    /// ~5.1:1 there.
    static let error = TitheColors.immersiveDestructive

    /// Loading overlay: espresso wash + cream spinner (was ink-on-mist).
    static let loadingWash = FocusHomePalette.espresso800.opacity(0.44)
}

// MARK: - Geometry (comp literals, named)

private enum ThresholdLayout {
    static let wordmarkWidth: CGFloat = 236   // comp: width 236 at dead centre
    static let actionHPad: CGFloat = 48       // comp: padding 0 48px 34px
    static let actionBottomPad: CGFloat = 34
    static let actionGap: CGFloat = 22
    static let pillHeight: CGFloat = 58
    static let appleHeight: CGFloat = 56
    static let panelHPad: CGFloat = 32        // comp: padding 28px 32px 34px
    static let panelTopPad: CGFloat = 28
    static let panelBottomPad: CGFloat = 34
    static let panelGap: CGFloat = 18
    static let aboutPad: CGFloat = 36         // comp: padding 34px 36px
    static let aboutVPad: CGFloat = 34
    /// AX guard (house F1 posture): panels scroll inside this fraction of the
    /// screen at accessibility sizes instead of growing past the top edge.
    static let panelMaxHeightFraction: CGFloat = 0.72
}

// MARK: - Screen

struct Screen3_SignIn: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var authService: AuthService
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var pane: SignInThreshold.Pane = Screen3_SignIn.initialPane
    @State private var showWhyModal = false
    @State private var showEmailSheet = false

    /// Verification-only (same convention as `TITHE_START_SCREEN`, and
    /// removed by the same ios-clean pass): jump to a pane via simctl launch
    /// env — `SIMCTL_CHILD_TITHE_SIGNIN_PANE=create|signin|about` — so each
    /// pane is framebuffer-capturable without driving taps.
    private static var initialPane: SignInThreshold.Pane {
        #if DEBUG
        switch ProcessInfo.processInfo.environment["TITHE_SIGNIN_PANE"] {
        case "create": return .create
        case "signin": return .signIn
        case "about":  return .about
        default:       return .threshold
        }
        #else
        return .threshold
        #endif
    }

    private var isSignedIn: Bool { authService.currentUser != nil }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                // 1. The R9 slot — photograph, wash and the 300pt bottom
                //    gradient all come from the `signinBackdrop` contract.
                EditorialImageView(slot: .signinBackdrop)
                    .ignoresSafeArea()

                // 2. comp: the scrim deepens while a panel is up.
                if pane != .threshold {
                    ThresholdPalette.panelDim
                        .ignoresSafeArea()
                        .transition(.opacity)
                        .accessibilityHidden(true)
                }

                // 3. Wordmark, dead-centre of the frame (comp: top 422 +
                //    29.65/2 = 436.8 ≈ 874/2). Persists across every pane.
                Image("Wordmark")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: ThresholdLayout.wordmarkWidth)
                    .foregroundColor(ThresholdPalette.wordmark)
                    .opacity(0.96)   // comp: opacity 0.96
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    .accessibilityLabel("Tithe")

                // 4. Back to the previous onboarding step — threshold only;
                //    a panel's own Back returns to the threshold instead.
                if pane == .threshold {
                    backChevron
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }

                // 5. The foot: threshold actions, or the panel that replaced
                //    them.
                switch pane {
                case .threshold:
                    thresholdActions
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                case .create, .signIn:
                    authPanel(maxHeight: geo.size.height * ThresholdLayout.panelMaxHeightFraction)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                case .about:
                    aboutPanel(maxHeight: geo.size.height * ThresholdLayout.panelMaxHeightFraction)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                // 6. Loading, above everything (preserved behavior).
                if authService.isLoading {
                    ThresholdPalette.loadingWash
                        .ignoresSafeArea()
                        .accessibilityHidden(true)
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: AppColor.cream))
                        .scaleEffect(1.4)
                        .accessibilityLabel("Signing in")
                }
            }
        }
        // Espresso-only surface — see the header note.
        .environment(\.colorScheme, .dark)
        .animation(reduceMotion ? nil : AppMotion.easeOut(0.3), value: pane)
        .onAppear {
            // Skip only on FORWARD arrival for already-authenticated members
            // (preserved behavior).
            if isSignedIn && !state.lastNavigationWasBack {
                state.advance()
            }
        }
        .onChange(of: authService.currentUser) { _, newUser in
            if newUser != nil { state.advance() }
        }
        .sheet(isPresented: $showWhyModal) {
            SuedeInfoSheet(
                title: "Why Sign in with Apple?",
                bullets: [
                    "No passwords to remember or manage.",
                    "No tracking. No data shared with third parties.",
                    "Your email stays private unless you choose to share it.",
                    "Built into every Apple device you own."
                ]
            )
            .titheTypeCeiling()
        }
    }

    // MARK: Threshold

    private var backChevron: some View {
        Button { state.goBack() } label: {
            Image(systemName: "chevron.left")
                .imageScale(.large)
                .foregroundColor(ThresholdPalette.secondary)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
        .accessibilityLabel("Back")
        .padding(.horizontal, Space.md)
        .padding(.top, Space.md)
    }

    private var thresholdActions: some View {
        VStack(spacing: ThresholdLayout.actionGap) {
            if let errorMsg = authService.errorMessage {
                errorLine(errorMsg)
            }

            Button { pane = .create } label: {
                Text(CopyBank.SignIn.createAccount)
                    .font(AppFont.thresholdAction)
                    .foregroundColor(ThresholdPalette.actionInk)
                    .frame(maxWidth: .infinity, minHeight: ThresholdLayout.pillHeight)
                    .background(
                        Capsule().stroke(ThresholdPalette.outlineBorder, lineWidth: 1)
                    )
                    .contentShape(Capsule())
            }
            .buttonStyle(PressOpacityStyle())
            .accessibilityHint("Opens account creation with Apple")

            // The sign-in row: text action centred, the info dot trailing —
            // the board caption's "info dot carries the trial terms".
            ZStack {
                Button { pane = .signIn } label: {
                    Text(CopyBank.SignIn.signInAction)
                        .font(AppFont.thresholdAction)
                        .foregroundColor(ThresholdPalette.actionInk)
                        .padding(.horizontal, 16)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle())
                .accessibilityHint("Opens sign in with Apple")

                HStack {
                    Spacer()
                    Button { pane = .about } label: {
                        Image(systemName: "info.circle")
                            .font(.system(size: 19))   // sizes an SF Symbol, not text (icon-token posture)
                            .foregroundColor(ThresholdPalette.secondary)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressOpacityStyle())
                    .accessibilityLabel(CopyBank.SignIn.aboutAccessibilityLabel)
                    .accessibilityHint("Shows what Tithe is and the trial terms")
                }
            }
        }
        .padding(.horizontal, ThresholdLayout.actionHPad)
        .padding(.bottom, ThresholdLayout.actionBottomPad)
    }

    // MARK: Panel (create / sign in — Apple path only, ruling A8)

    private func authPanel(maxHeight: CGFloat) -> some View {
        panelShell(maxHeight: maxHeight, wash: ThresholdPalette.panelWash) {
            VStack(alignment: .leading, spacing: ThresholdLayout.panelGap) {
                if let kicker = SignInThreshold.panelKicker(for: pane) {
                    AppText.eyebrow(kicker, color: ThresholdPalette.kicker)
                }

                // The panel renders EXACTLY the shipped routes — the comp's
                // email+password form is held behind ruling A8 (see the
                // header note and `SignInThreshold.shippedAuthRoutes`).
                ForEach(SignInThreshold.shippedAuthRoutes, id: \.self) { route in
                    switch route {
                    case .apple: appleButton
                    case .email: emailButton
                    }
                }

                if let errorMsg = authService.errorMessage {
                    errorLine(errorMsg)
                }

                Button { showWhyModal = true } label: {
                    Text("Apple won't share your name or email unless you choose to.")
                        .font(AppFont.bodySmall)
                        .foregroundColor(ThresholdPalette.secondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }

                backButton(.centeredQuiet)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, ThresholdLayout.panelHPad)
            .padding(.top, ThresholdLayout.panelTopPad)
            .padding(.bottom, ThresholdLayout.panelBottomPad)
        }
    }

    // The OS sign-in surface. The white ground is the board's override
    // (`apple-bg="#FFFFFF"`) and one of Apple's approved Sign in with Apple
    // styles; the system font remains Apple's sanctioned exception to the
    // brand-face rule (unchanged from the previous surface — restyling the
    // FACE is the App Store review risk, not the approved white style).
    private var appleButton: some View {
        Button {
            TitheHaptics.action()
            if isSignedIn { state.advance() } else { authService.startSignInWithApple() }
        } label: {
            HStack(spacing: 9) {
                if !isSignedIn {
                    Image(systemName: "apple.logo")
                        .font(.system(size: 17, weight: .medium))
                        .accessibilityHidden(true)
                }
                Text(SignInThreshold.appleLabel(for: pane, isSignedIn: isSignedIn))
                    .font(.system(size: 17, weight: .semibold))
            }
            .foregroundColor(ThresholdPalette.appleInk)
            .frame(maxWidth: .infinity, minHeight: ThresholdLayout.appleHeight)
            .background(Capsule().fill(ThresholdPalette.appleSurface))
        }
        .buttonStyle(PressOpacityStyle())
        .accessibilityLabel(SignInThreshold.appleLabel(for: pane, isSignedIn: isSignedIn))
        .accessibilityHint(isSignedIn
            ? "You are already signed in. Proceeds to the next step"
            : "Creates or signs into your Tithe account using Apple ID")
    }

    // Ruling 7 (2026-09-28): email beside Apple. This pre-redesign threshold is compiled but
    // is not the launch route (both configurations compile REDESIGN_ENABLED); it offers the
    // same sheet so the shared register stays truthful wherever it is drawn.
    private var emailButton: some View {
        TithePillButton(pane == .create ? CopyBank.SignIn.createWithEmail : CopyBank.SignIn.continueWithEmail,
                        style: .quietTone) {
            showEmailSheet = true
        }
        .sheet(isPresented: $showEmailSheet) {
            EmailAuthSheet(mode: pane == .create ? .create : .signIn)
                .environmentObject(authService)
                .titheTypeCeiling()
        }
    }

    // MARK: About (the info dot's panel — D10-confirmed trial terms)

    private func aboutPanel(maxHeight: CGFloat) -> some View {
        panelShell(maxHeight: maxHeight, wash: ThresholdPalette.aboutWash) {
            VStack(alignment: .leading, spacing: ThresholdLayout.panelGap) {
                Text(CopyBank.SignIn.aboutHeadline)
                    .font(.custom(AppFont.blackFace, size: 24))   // comp: 700 / 24
                    .tracking(AppFont.Track.displaySection)       // comp −0.02em ≈ −0.48; nearest house track
                    .foregroundColor(ThresholdPalette.actionInk)
                    .fixedSize(horizontal: false, vertical: true)

                Text(CopyBank.SignIn.aboutBody)
                    .font(AppFont.thresholdMinor)
                    .foregroundColor(ThresholdPalette.secondary)
                    .lineSpacing(9)   // comp: 17px × 1.55 line-height
                    .fixedSize(horizontal: false, vertical: true)

                backButton(.leadingUnderlined)
            }
            .padding(.horizontal, ThresholdLayout.aboutPad)
            .padding(.vertical, ThresholdLayout.aboutVPad)
        }
    }

    // MARK: Shared pieces

    /// The bottom sheet both panels share: hugs its content at standard type
    /// sizes, and at accessibility sizes scrolls inside `maxHeight` instead
    /// of growing past the top edge (house F1 posture — `ViewThatFits` picks
    /// the plain stack whenever it fits the bounded proposal, so today's
    /// composition is untouched; the ScrollView arm exists only for the
    /// sizes that outgrow it).
    ///
    /// Ground: comp backdrop-filter blur(22) under the espresso wash. The
    /// material resolves in the dark scheme (this subtree is pinned espresso)
    /// so it darkens rather than frosts.
    private func panelShell<Content: View>(
        maxHeight: CGFloat,
        wash: Color,
        @ViewBuilder content: () -> Content
    ) -> some View {
        let body = content()
        return ViewThatFits(in: .vertical) {
            // Content-sized arm: chosen whenever the stack fits the screen,
            // so the sheet HUGS its content (a `maxHeight` frame here would
            // stretch to the cap — that is the greedy-sheet bug, not a hug).
            body
            // Overflow arm: greedy by nature, capped so the sheet never
            // swallows the whole frame while it scrolls.
            ScrollView(showsIndicators: false) { body }
                .scrollBounceBehavior(.basedOnSize)
                .frame(maxHeight: maxHeight)
        }
        .frame(maxWidth: .infinity, alignment: .bottomLeading)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(wash)
                .ignoresSafeArea(edges: .bottom)
                .accessibilityHidden(true)
        )
    }

    /// The two Back treatments the register names (`SignInThreshold
    /// .backTreatment(for:)`, pinned in SignInThresholdTests): the auth
    /// panel's is centred and quiet (comp line 70 — cream 0.7 → house
    /// cream72); the about panel's is leading, FULL cream, with the comp's
    /// 1px bottom rule at cream 0.4 (comp line 78 — its weight-500 unifies
    /// on the bundled Book, same judgment as the threshold actions).
    private func backButton(_ treatment: SignInThreshold.BackTreatment) -> some View {
        Button { pane = .threshold } label: {
            switch treatment {
            case .centeredQuiet:
                Text(CopyBank.SignIn.back)
                    .font(AppFont.thresholdMinor)
                    .foregroundColor(ThresholdPalette.secondary)
                    .padding(.vertical, 6)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            case .leadingUnderlined:
                Text(CopyBank.SignIn.back)
                    .font(AppFont.thresholdMinor)
                    .foregroundColor(ThresholdPalette.actionInk)
                    .padding(.vertical, 6)
                    .overlay(alignment: .bottom) {
                        Rectangle()
                            .fill(ThresholdPalette.backRule)
                            .frame(height: 1)
                    }
                    .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
        }
        .buttonStyle(PressOpacityStyle())
        .accessibilityLabel("Back to sign-in options")
    }

    private func errorLine(_ message: String) -> some View {
        Text(message)
            .font(AppFont.bodySmall)
            .foregroundColor(ThresholdPalette.error)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel("Error: \(message)")
    }
}

#Preview {
    Screen3_SignIn()
        .environmentObject(OnboardingState())
        .environmentObject(AuthService())
}
