import SwiftUI

// MARK: - LinkConsentScreen
//
// Redesign Phase 3 (`_claude_code/screens/03-branches.md`: `linkConsent`). "Not the shared
// shell... own screen" — bespoke chrome, same status as `SignInScreen`/`PermissionsScreen`/
// `ManifestoScreen` (00-SHELL's acceptance checklist exempts all four from the shared shell and
// the 16-step spine progress bar). Router-only — see `LinkCheckingScreen`'s header note for the
// boundary trace; `Tithe/Services/WitnessConsentPrompt.swift` and the real Plaid Link consent
// flow are untouched.
//
// GROUND TRUTH: `Tithe Link Account.dc.html` (imported by `Tithe Prototype.dc.html:483`:
// `['linkConsent','Link — consent','Tithe Link Account']` — a DIFFERENT source file from the
// shared prototype switch, read directly rather than trusting `03-branches.md`'s own summary
// alone, per the "ground truth wins" discipline this program already established). Every
// geometry constant below cites its own markup line in that file.
//
// PALETTE: `TitheDark` (ground `#1A1211`, ink `#F5F1EA` at the four locked alphas 1.0/0.80/
// 0.70/0.62, `blue`/`inkOnBlue` for the CTA) — NOT a new hex literal. The frame's own computed
// values (`bg:'#1A1211'`, `ink` default `'#F5F1EA'` on a dark bg, body text at
// `rgba(inkRgb,0.62)`, icon at `rgba(inkRgb,0.8)`) match `TitheDark`'s four ladder rungs
// exactly — confirmed by reading both, not coincidence-assumed. `TitheDark`'s own header
// comment invites reuse ("extend THIS enum... never start a second dark palette"), and it is
// already a live redesign token namespace (`HomeIdleScreen.swift`, `TitheTabBar.swift`), so
// this screen composes it rather than adding a third near-duplicate espresso-dark palette.
//
// *** CONSENT-STRING DIVERGENCE (report PROMINENTLY, counsel history — see the boundary note
// below) ***
//
// This screen's copy is witness-consent-adjacent. Diffed byte-for-byte against
// `CopyBank.WitnessConsent` (the counsel-locked SHIPPED strings, `Tithe/Utilities/
// CopyBank.swift:1790-1805`, used by the real `Screen9B_LinkAccounts`/`WitnessConsentPrompt`
// flow):
//
//   CopyBank.WitnessConsent.headline  == "Tithe looks. It never touches."                    — MATCHES frame row 1 title, byte-for-byte.
//   CopyBank.WitnessConsent.access    == "Tithe gets read-only access to the financial account you link."  — MATCHES frame row 1 body, byte-for-byte.
//   CopyBank.WitnessConsent.window    == "We look back 30 days to verify your transfer. We cannot move your money, and we do not keep your transaction history." — MATCHES frame row 2 body, byte-for-byte.
//   CopyBank.WitnessConsent.retention == "Once the transfer is matched, we keep that match and discard the rest." — MATCHES frame row 3 body, byte-for-byte.
//   CopyBank.WitnessConsent.cta       == "Link savings or brokerage account"
//     *** DIVERGES *** from the frame's own primary-button label, `Tithe Link Account.dc.html:140`:
//     `ctaLabel: p.ctaLabel ?? 'Link financial account'` — confirmed both by reading the source
//     (not a paraphrase) AND by pixel/text inspection of `reference/linkConsent.png`, which
//     visibly reads "Link financial account".
//
// This build renders the FRAME's own CTA text verbatim ("Link financial account") — this
// screen is a router-only VISUAL rendering of the `.dc.html` ground truth, not a change to the
// shipped consent flow, and `CopyBank.swift` (a counsel-adjacent, money-path-adjacent file) is
// NOT touched by this batch at all, consistent with the money-path hard gate. The divergence
// itself is NOT resolved here either direction — it is surfaced for founder/counsel
// reconciliation (which string is actually current — the frame may be stale, or the shipped
// string may be), per "divergences REPORTED, never self-resolved." See the phase report.
struct LinkConsentScreen: View {
    /// `hasAccount` (`Tithe Link Account.dc.html:87`, default `true` in the component's OWN
    /// prop schema) — but `reference/linkConsent.png` shows NO account row at all. Verified by
    /// direct inspection (not assumed): the calibration capture's own `accountStatus` was
    /// `'none'` for this node, not the component's bare default. Defaulted to `nil` here to
    /// match the reference exactly; the type still exists so a later screen/state (a real
    /// linked account) can pass one through without a second view.
    var account: Account? = nil
    var primaryAction: () -> Void = {}
    var secondaryAction: () -> Void = {}
    var backAction: () -> Void = {}
    /// Ruling S7 (Task 5 fix round 1). The requesting state must show, not only live in the
    /// model: while a bridge request is in flight the pill goes dead. Default keeps every
    /// fixture-route render pixel-identical.
    var isPrimaryEnabled: Bool = true
    /// Ruling S7. Hides "I'll do this later" the same shipped rule already hides it under
    /// (`Screen9B_LinkAccounts.swift:470-474`): while requesting or while a destination link is
    /// still verifying. Default keeps every fixture-route render pixel-identical.
    var showsLater: Bool = true
    /// W-2 / F2 (whole-plan review, 2026-09-19). The member-facing line for a destination link
    /// that did not go through, from `RedesignLinkFlowModel.failureLine` — one of
    /// `CopyBank.LinkFailure`'s three, the same strings the shipped `Screen9B_LinkAccounts`
    /// draws at `:316`. Absent by default, so this node's reference capture is unchanged.
    var failureLine: String? = nil
    /// U-10 (UX audit group 3, PROPOSAL 2026-09-20). True only while `linkDestination()` is in
    /// flight. Default keeps every fixture-route render pixel-identical.
    var isWorking: Bool = false

    struct Account {
        let name: String
        let tail: String
        var isUnreadable: Bool = false
    }

    // MEASURED CORRECTION: `statusRow`/`backAndProgressRow` are each self-contained absolute
    // overlays (`.frame(maxWidth:.infinity, maxHeight:.infinity, alignment:.top).
    // ignoresSafeArea()`, matching `TitheOnboardingSpineChrome`'s own ZStack-sibling shape) —
    // iteration 1 placed them as ordinary IN-FLOW `VStack` children instead, which made each of
    // them claim the VStack's entire remaining height (a maxHeight:.infinity child inside a
    // VStack still reserves unbounded flow space even though its own content aligns to the
    // frame's top), pushing every sibling after them far down the screen — confirmed by a
    // side-by-side diff showing the title duplicated ~900pt apart, not a subtle misread. Fixed
    // by making them true ZStack overlay siblings and giving the real content column a single
    // fixed top offset instead.
    var body: some View {
        ZStack(alignment: .top) {
            TitheDark.ground.ignoresSafeArea()
            GrainLayer(opacity: 0.055)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                head
                rows
                if let account {
                    accountRow(account)
                }
                Spacer(minLength: 0)
            }
            // Content starts below the status row (62pt) + back/progress row (padding-top 4 +
            // the 44pt back button) — `head`'s own 26pt top padding is additional, on top of
            // this, matching the flow position the CSS source actually reaches it at.
            .padding(.top, Metrics.statusRowHeight + Metrics.backRowHeight)
            .ignoresSafeArea()

            backAndProgressRow
            bottomBlock
            homeIndicator
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Chrome (bespoke — NOT TitheOnboardingSpineChrome, see the type doc comment)
    //
    // No hand-drawn clock/signal/wifi/battery row: every screen in this program leaves that
    // region to the REAL simulator status bar (`xcrun simctl status_bar override --time 9:41
    // ...`, `05-VISUAL-VERIFICATION.md` §2) rather than redrawing it in SwiftUI —
    // `TitheOnboardingSpineChrome` (the shared shell's own chrome) draws only the mark/back/
    // progress row, never a clock. MEASURED CORRECTION: iteration 1 hand-drew a second "9:41" +
    // icon row here, which rendered ON TOP OF the real status bar (both occupying the true
    // screen top) as a visibly doubled/overlapping clock — confirmed on the actual capture, not
    // assumed. `Metrics.statusRowHeight` is kept as a pure LAYOUT offset (62pt of reserved top
    // space, matching the frame's own box model) with nothing drawn into it.

    /// Back button (44×44, margin-left −12) + a bespoke 2-segment step indicator — NOT the
    /// shared shell's 16-step onboarding spine (`Tithe Link Account.dc.html:39-47`: two
    /// `flex:1` bars, gap 8, first solid ink, second ink at 0.16 — read directly, this screen's
    /// own local progress language, unrelated to `ONBOARD_SPINE`).
    private var backAndProgressRow: some View {
        HStack(spacing: 14) {
            Button(action: backAction) {
                // Glyph-metrics round, 2026-09-07 — SF `chevron.left` at 17pt
                // replaced by the ported Lucide `chevron-left` at the source's
                // own nineteen. `Tithe Link Account.dc.html:41`: `width="19"
                // height="19" viewBox="0 0 24 24" stroke-width="1.7"` round
                // cap/join, `d="M15 18l-6-6 6-6"`, in the `width:44px;height:44px;
                // margin-left:-12px` button at `:40` whose `color` is `{{ ink }}`
                // = `#F5F1EA` on this screen's dark ground (`:118`,
                // `p.inkColor || (bgIsDark ? '#F5F1EA' : '#1E1515')`).
                //
                // Nav-geometry round, 2026-09-07 — FIXED. This whole row used
                // to render at y ~4, under the real status bar and the dynamic
                // island, because it carried `.padding(.top, 4)` alone where
                // the content column below it already got `statusRowHeight +
                // backRowHeight`. The row is the SECOND child of the frame's
                // own flex column (`Tithe Link Account.dc.html:28`), so its own
                // top edge is the 62pt status row (`:30`,
                // `height:62px;flex:none`) plus the row's `padding:4px 24px 0`
                // (`:39`) — `Metrics.backRowTop`. Measured: the glyph's ink
                // centre moved 26.17pt -> 88.00pt against the reference PNG's
                // 89.50pt; the residual is the reference's own 1pt frame
                // border, which offsets every element on all 99 references
                // equally (nav-geometry round report §1).
                TitheChevronBackGlyph(
                    size: Metrics.backGlyphSize,
                    strokeWidthInViewBox: Metrics.backGlyphStrokeWidth,
                    ink: TitheDark.ink
                )
                .frame(width: Metrics.backButtonSize, height: Metrics.backButtonSize)
            }
            .buttonStyle(.plain)
            .padding(.leading, -12)
            .accessibilityLabel("Back")

            HStack(spacing: 8) {
                Capsule().fill(TitheDark.ink).frame(height: 3)
                Capsule().fill(TitheDark.ink.opacity(0.16)).frame(height: 3)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, Metrics.backRowTop)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
    }

    // MARK: - Head

    private var head: some View {
        VStack(spacing: 12) {
            Text(Copy.title)
                .font(Font.custom(TitheTypography.Face.bold, size: 32, relativeTo: .title))
                .tracking(32 * -0.03) // "-0.03em" — Tithe Link Account.dc.html:50
                .multilineTextAlignment(.center)
                .foregroundStyle(TitheDark.ink)
                // Registration round, 2026-09-07 — the head carried NO line box, so
                // its two lines rendered at the face's natural 32.00pt pitch against
                // the source's `line-height:1.1` (`Tithe Link Account.dc.html:50`,
                // `font-weight:700;font-size:32px;line-height:1.1`) = 35.20pt. The
                // reference's own pitch measures 35.00. `.takeoverHeadline` IS Bold
                // 32 / 1.10 — same size, same multiplier, same face — so the box is
                // this markup line's exactly; the case is named for the Tabs
                // takeovers it was first read off (`Tithe Tabs.dc.html:340`) and is
                // reused here rather than minting a numerically identical twin.
                .titheLineBox(.takeoverHeadline)
            Text(Copy.subtitle)
                .font(TitheTypography.bodySmall) // Roman 16, line 1.45
                .multilineTextAlignment(.center)
                .foregroundStyle(TitheDark.ink62)
                .titheLineBox(.bodySmall)
        }
        .padding(.top, 26)
        .padding(.horizontal, 34)
    }

    // MARK: - Rows

    private var rows: some View {
        VStack(spacing: 24) {
            row(systemImage: "eye", title: Copy.eyeTitle, body: Copy.eyeBody)
            row(systemImage: "arrow.counterclockwise", title: Copy.rewindTitle, body: Copy.rewindBody)
            row(systemImage: "checkmark", title: Copy.checkTitle, body: Copy.checkBody)
        }
        .padding(.top, 34)
        .padding(.horizontal, 24)
    }

    private func row(systemImage: String, title: String, body: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .regular))
                .frame(width: 22, height: 22)
                .foregroundStyle(TitheDark.ink80)
                .padding(.top, 1)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(Font.custom(TitheTypography.Face.medium, size: 17, relativeTo: .body))
                    .foregroundStyle(TitheDark.ink)
                    // `Tithe Link Account.dc.html:61`/`:71`/`:81` —
                    // `font-weight:500;font-size:17px;line-height:1.32`, so the
                    // title's own box is 22.44pt and the `gap:4px` below it
                    // (`:60`) starts from the BOX's bottom, not the glyphs'. With
                    // no box the title measured 17.00 and pulled the body 5.44pt
                    // up inside every row. `.bodyMedium` is 17 / 1.32; its `face`
                    // field reads Roman where this rung is Medium, and that field
                    // is consulted only for the natural em — measured 1.000 for
                    // ALL THREE Neue Haas faces in this file's own CoreText table
                    // — so the resulting box is identical to the point. A
                    // numerically- and metrically-identical second case would be
                    // the redundancy `testOnlyTheHeroFiguresAndTheFuturaMicroRungs
                    // CarryACompressedLineBox` exists to disprove for `tabLabel`,
                    // and here there is no such difference to prove.
                    .titheLineBox(.bodyMedium)
                Text(body)
                    // "font-size:15px;line-height:1.45" (`Tithe Link Account.dc.html:62/72/82`)
                    // — no 15pt rung exists on the central ramp (`02-TOKENS §3`'s table has 14
                    // and 16, not 15); a direct `.custom` call is the documented escape hatch
                    // for a between-tokens size, same precedent `TitheRateRow`'s own 17pt name
                    // rung already established.
                    .font(Font.custom(TitheTypography.Face.roman, size: 15, relativeTo: .subheadline))
                    .foregroundStyle(TitheDark.ink62)
                    // Registration round, 2026-09-07 — this `Text` carried no line
                    // box at all, so it rendered at the face's natural 15.00pt
                    // pitch against the source's 15 x 1.45 = 21.75
                    // (`Tithe Link Account.dc.html:62`/`:72`/`:82`,
                    // `font-size:15px;line-height:1.45`). The reference's own row-1
                    // body pitch measures 22.00. Row 2 wraps to three lines here,
                    // so the shortfall compounded down the column to 54.67pt by row
                    // 3 (nav-geometry round report §5 item 1). `.bodyMedium15` is
                    // the 15 / 1.45 rung this file already carries — see the
                    // title's note above for why its Medium `face` label does not
                    // change the box for a Roman run.
                    .titheLineBox(.bodyMedium15)
            }
        }
    }

    // MARK: - Account row (hidden by default — see `account`'s own doc comment)

    private func accountRow(_ account: Account) -> some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 9)
                .fill(TitheDark.blue)
                .frame(width: 34, height: 34)
                .overlay(
                    Image(systemName: "building.columns")
                        .font(.system(size: 15))
                        .foregroundStyle(TitheDark.inkOnBlue)
                )
            Text(account.name)
                .font(TitheTypography.bodyMedium)
                .foregroundStyle(TitheDark.ink)
                .titheLineBox(.bodyMedium)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(account.tail)
                .font(TitheTypography.bodySmall)
                .monospacedDigit()
                .foregroundStyle(account.isUnreadable ? TitheColors.rouge : TitheDark.ink62)
                .titheLineBox(.bodySmall)
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 18)
        .background(TitheDark.tile)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.top, 30)
        .padding(.horizontal, 24)
    }

    // MARK: - Bottom block

    private var bottomBlock: some View {
        VStack(spacing: 2) {
            noticeLine
            TithePillButton(Copy.cta, enabled: isPrimaryEnabled, isWorking: isWorking, action: primaryAction)
            // D13 (UX audit 2026-09-20): the control used to disappear from the tree while
            // requesting, jumping the CTA above it. It now stays and disables instead — D12
            // (landed) makes a disabled TitheQuietTextButton visibly dim.
            TitheQuietTextButton(title: Copy.secondary, action: secondaryAction)
                .disabled(!showsLater)
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .padding(.bottom, 26)
        .background(
            LinearGradient(
                colors: [TitheDark.ground.opacity(0), TitheDark.ground],
                startPoint: .top, endPoint: .bottom
            )
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
    }

    /// W-2 / F2. ONE caption line above the CTA — the house notice recipe, in this screen's own
    /// `TitheDark` palette (`bodySmall` / `ink62`, the rung its own subtitle and row bodies use
    /// at `:198` and `:243`), centred to match this screen's centred head. Never the permissions
    /// denial's rouge alert: no failure colour (`CLAUDE.md` Do-NOT 7). Announced for the same
    /// reason `SignInView.swift:74-79` announces its inline error line.
    @ViewBuilder
    private var noticeLine: some View {
        if let failureLine {
            Text(failureLine)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheDark.ink62)
                .titheLineBox(.bodySmall)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 10)
                .accessibilityLabel(failureLine)
                .onAppear { TitheAccessibility.announce(failureLine) }
        }
    }

    private var homeIndicator: some View {
        Capsule()
            .fill(TitheDark.ink.opacity(0.28))
            .frame(width: 140, height: 5)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, 9)
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }

    // MARK: - Copy (verbatim from `Tithe Link Account.dc.html` — see the CONSENT-STRING
    // DIVERGENCE note above for the one field that does NOT match `CopyBank.WitnessConsent`)
    private enum Copy {
        // Embedded `\n` at the reference's own observed break — see `AmountFutureScreen.Copy.
        // sub`'s doc comment for why (SwiftUI greedy wrap vs `text-wrap:pretty`; this string
        // also carries `text-wrap:balance`, a related but distinct CSS balancing mode, on the
        // source div — same net effect for this fix's purposes).
        static let title = "Link Your\nFinancial Account"
        static let subtitle = "This is where your tithe lands when you break focus early."
        static let eyeTitle = "Tithe looks. It never touches."
        static let eyeBody = "Tithe gets read-only access to the financial account you link."
        static let rewindTitle = "A 30 day look back"
        static let rewindBody = "We look back 30 days to verify your transfer. We cannot move your money, and we do not keep your transaction history."
        static let checkTitle = "The match is all we keep"
        static let checkBody = "Once the transfer is matched, we keep that match and discard the rest."
        /// Frame-verbatim — see the CONSENT-STRING DIVERGENCE note above.
        static let cta = "Link financial account"
        static let secondary = "I'll do this later"
    }

    private enum Metrics {
        /// `Tithe Link Account.dc.html:30` — the frame's first column child is
        /// `height:62px;flex:none`. Nothing is drawn into it (the real
        /// simulator status bar occupies it); it is a pure layout offset.
        static let statusRowHeight: CGFloat = 62
        /// `Tithe Link Account.dc.html:39` — the back/progress row's own
        /// `padding:4px 24px 0`.
        static let backRowPaddingTop: CGFloat = 4
        /// `Tithe Link Account.dc.html:40` — `width:44px;height:44px`.
        static let backButtonSize: CGFloat = 44
        /// The row's own top edge inside the frame's column: it is the SECOND
        /// child, so it starts below the status row. The nav-geometry round's
        /// defect was that the row's overlay was offset by
        /// `backRowPaddingTop` alone, 62pt short.
        static let backRowTop: CGFloat = statusRowHeight + backRowPaddingTop
        /// The whole row's height — what the content column below it clears.
        static let backRowHeight: CGFloat = backRowPaddingTop + backButtonSize
        /// `Tithe Link Account.dc.html:41` — `width="19" height="19"`,
        /// `stroke-width="1.7"`.
        static let backGlyphSize: CGFloat = 19
        static let backGlyphStrokeWidth: CGFloat = 1.7
    }
}

#Preview("linkConsent") {
    LinkConsentScreen()
}

#Preview("linkConsent — with account") {
    LinkConsentScreen(account: .init(name: "Chase Checking", tail: "Ending 4289"))
}
