import SwiftUI

// MARK: - FocusHomeProof (THROWAWAY design proof — NOT wired into navigation)
//
// SwiftUI implementation of the locked "Focus Home" dashboard (Claude Design
// option 4a, "Dashboard — locked"), per `.planning/FOCUS-HOME-IMPL-SPEC.md` §2
// modules 1–10 in reading order.
//
// Self-contained: static sample data, no @EnvironmentObject, no store/service
// coupling, no navigation seam, and NO money/session logic. Styling prefers the
// SHIPPED tokens (AppColor / AppFont faces / Space) and falls back to
// `FocusHomePalette` + `FocusHomeMetrics` only where the design specifies a ramp
// or metric the app does not yet carry.
//
// §5 corrections applied on implementation:
//   • Tab 5 reads "Profile" (the app consolidated Settings → Profile), not "Settings".
//   • All money copy uses the SELF-TRANSFER model — the member moves their own
//     money; Tithe never moves it. The design's Dwolla-era "your rate moves from
//     checking to savings" phrasing is not reproduced.
//   • ESPRESSO CONFLICT SETTLED (founder call): the design's `espresso-800 #1E1515`
//     wins over the app's shipped `#271B1B` on this surface. The hero ground, the
//     primary text, and every espresso-derived hairline/border/shadow here resolve
//     to #1E1515 — which is also literally what the spec's `rgba(30,21,21,.10/.14)`
//     border tokens mean. Kept LOCAL to the proof; AppDesignSystem.swift untouched.
//
// ⚠️ THREE DESIGN-SYSTEM TOKENS ARE OVERRIDDEN HERE FOR WCAG 2.1, NOT FOR TASTE.
// `espresso-400` (muted text, 3.00:1), `bone-200` (week-bar "future", 1.13:1) and
// `red-100` (chart redirect series, 1.19:1) all fail on this surface's own ground,
// and `blue-400` (the chart's "today" bar, 2.04:1) fails with them. Replacements are
// derived in OKLCH from the ramps' own published neighbours and documented at their
// definitions in `FocusHomePalette` with every measured ratio. THIS LIST GOES BACK
// TO THE DESIGNER — the tiers are inaccessible as published, and no amount of
// implementation fidelity fixes that.
//
// Copy here is transcribed/corrected from the design spec for layout proofing —
// it is NOT brand-approved. Anything promoted to a shipping surface must enter
// CopyBank marked `// pending review` for tithe-copywriter/CMO.

struct FocusHomeProof: View {

    /// Capture aid: start the scroll pinned to the bottom so the lower modules can
    /// be screenshotted without a synthetic swipe. Proof-only.
    var startScrolledToBottom: Bool = false

    @State private var heroPage: Int = 0
    @State private var rangeIndex: Int = 0
    @State private var progressShown: Bool = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let pages = HeroPage.sample
    private let bottomAnchor = "focusHomeBottom"

    var body: some View {
        ZStack(alignment: .bottom) {
            groundLayer

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: FocusHomeMetrics.moduleGap) {
                        headerRow          // 1
                        heroCard           // 2
                        milestoneRule      // 3
                        confirmationBanner // 4
                        shieldCard         // 5
                        carriedStepsCard   // 6
                        completionCard     // 7
                        savingsRow         // 8
                        quickSessionCard   // 9
                        // Bottom inset carried INSIDE the scrolled content and tagged
                        // as the scroll anchor, so scrollTo(.bottom) leaves the last
                        // module clear of the pinned tab bar instead of behind it.
                        Color.clear
                            .frame(height: FocusHomeMetrics.scrollBottomPad + FocusHomeMetrics.tabBarHeight)
                            .id(bottomAnchor)
                    }
                    .padding(.top, FocusHomeMetrics.scrollTopPad)
                    .padding(.horizontal, FocusHomeMetrics.scrollHPad)
                }
                .onAppear {
                    guard startScrolledToBottom else { return }
                    // Proof capture only — jump (never animate) to the last module.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        proxy.scrollTo(bottomAnchor, anchor: .bottom)
                    }
                }
            }

            tabBar // 10
        }
        .onAppear {
            // Progress fill animates in once; Reduce Motion renders it settled.
            if reduceMotion {
                progressShown = true
            } else {
                withAnimation(.timingCurve(0.22, 0.7, 0.3, 1, duration: 0.4)) {
                    progressShown = true
                }
            }
        }
    }

    // MARK: - Ground — LOCKED: `blue-50` + veil
    //
    // Founder ruling: blue-50 + the veil is the single ground for Focus Home.
    // The skye alternative was rendered, measured and rejected; it is gone, not
    // branched. `--dash-veil` itself is still undefined in the design system —
    // this soft vertical wash is the derivation flagged in spec §1 for
    // ratification, not a shipped token.

    private var groundLayer: some View {
        ZStack {
            FocusHomePalette.blue50
            LinearGradient(
                colors: [
                    Color.white.opacity(0.55),
                    Color.clear,
                    FocusHomePalette.blue100.opacity(0.45)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
    }

    // MARK: - 1. Header row

    private var headerRow: some View {
        HStack(alignment: .center) {
            Text("Thursday, Nov 6")
                .font(FocusHomeType.body(14))
                .foregroundColor(FocusHomePalette.espresso600)
            Spacer()
            Text("I")
                .font(FocusHomeType.display(14))
                // Ceiling: a monogram inside a 36pt circle. The circle is a fixed
                // ornament, not a text container — past xxxLarge the initial simply
                // outgrows it, and growing the circle would push the whole header row.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .foregroundColor(FocusHomePalette.textPrimary)
                .frame(width: 36, height: 36)
                .background(Circle().fill(Color.white.opacity(0.5)))
                .overlay(Circle().strokeBorder(FocusHomePalette.espresso800.opacity(0.16), lineWidth: 1))
                // 36pt visual, 44pt touch target (a11y minimum).
                .frame(width: 44, height: 44)
                .contentShape(Circle())
                .accessibilityAddTraits(.isButton)
                .accessibilityLabel("Your profile")
                .accessibilityHint("Opens profile and settings")
        }
    }

    // MARK: - 2. Hero balance card (tap to page: hours → dollars → steps)

    private var heroCard: some View {
        let page = pages[heroPage]
        return VStack(alignment: .leading, spacing: 0) {

            HStack(alignment: .center) {
                Text(page.label)
                    .font(FocusHomeType.body(14))
                    .foregroundColor(FocusHomePalette.espresso300)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Text(page.chip)
                    .font(FocusHomeType.body(12.5))
                    .foregroundColor(FocusHomePalette.paper)
                    .lineLimit(1)
                    .padding(.vertical, 5)
                    .padding(.horizontal, 11)
                    .background(Capsule().fill(Color.white.opacity(0.14)))
            }

            // Hero numeral — display bold 72, tracking -.045em, line-height .86.
            //
            // The shipped `AppFont.numeralHero` carries NO `relativeTo:` — it never
            // moves. Rebound here to `.largeTitle` (the style that scales least, 1.76×
            // at AX5) so the number does respond, then CEILED at accessibility1.
            // Why a ceiling: largeTitle at AX1 is 44/34 = 1.29×, so 72 → 93pt, and the
            // widest page ("$150", four glyphs at ~0.55em) lands ~220pt inside the
            // card's 314pt measure. One step further (AX2, 48/34) overflows it. This is
            // the standard treatment for a display numeral, and no INFORMATION is
            // capped — the same value is read verbatim by VoiceOver from the card's
            // combined label, at whatever size the member has set.
            HStack(alignment: .lastTextBaseline, spacing: 7) {
                Text(page.value)
                    .font(FocusHomeType.display(72))                 // blackFace, relativeTo .largeTitle
                    .tracking(FocusHomeMetrics.heroTracking)         // -.045em × 72
                    .monospacedDigit()
                    .foregroundColor(FocusHomePalette.paper)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .fixedSize(horizontal: false, vertical: true)
                if !page.unit.isEmpty {
                    Text(page.unit)
                        .font(FocusHomeType.body(15))
                        .foregroundColor(FocusHomePalette.espresso300)
                        .lineLimit(1)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.top, 14)
            // line-height .86 on a single-line numeral → tighten the box.
            .padding(.bottom, -6)

            // Progress — 6pt bar, white 16% track, tithe-blue fill.
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.16))
                    Capsule()
                        .fill(AppColor.babyBlue)
                        .frame(width: geo.size.width * (progressShown ? page.progress : 0))
                }
            }
            .frame(height: 6)
            .padding(.top, 18)
            .accessibilityHidden(true)

            // Foot / target. At accessibility sizes these two can no longer share a
            // line at 402pt, so the row becomes a stack rather than truncating either.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    Text(page.foot)
                    Spacer(minLength: 0)
                    Text(page.target)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(page.foot)
                    Text(page.target)
                }
            }
            .font(FocusHomeType.body(13))
            .foregroundColor(FocusHomePalette.espresso300)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 12)

            // 3-dot page indicator (7pt).
            HStack(spacing: 6) {
                ForEach(0..<pages.count, id: \.self) { i in
                    Circle()
                        .fill(i == heroPage ? FocusHomePalette.paper : Color.white.opacity(0.28))
                        .frame(width: 7, height: 7)
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.top, 18)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Page \(heroPage + 1) of \(pages.count)")
        }
        .padding(FocusHomeMetrics.heroPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: FocusHomeMetrics.heroRadius, style: .continuous)
                .fill(FocusHomePalette.espresso800)
        )
        .contentShape(RoundedRectangle(cornerRadius: FocusHomeMetrics.heroRadius, style: .continuous))
        .onTapGesture { advanceHeroPage() }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel("\(page.label): \(page.value) \(page.unit). \(page.foot), \(page.target).")
        .accessibilityHint("Double tap to show the next measure")
    }

    private func advanceHeroPage() {
        let next = (heroPage + 1) % pages.count
        if reduceMotion {
            heroPage = next
        } else {
            withAnimation(.timingCurve(0.16, 1, 0.3, 1, duration: 0.22)) { heroPage = next }
        }
    }

    // MARK: - 3. Milestone rule (a quiet rule — not a second ink block)

    private var milestoneRule: some View {
        Text("Ten hours back. Twelve days worthy of attention.")
            .font(FocusHomeType.display(18))
            .tracking(FocusHomeMetrics.milestoneTracking)
            .foregroundColor(FocusHomePalette.espresso800)
            .lineSpacing(2)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, 14)
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(AppColor.vibrantRed)
                    .frame(width: 2)
                    .accessibilityHidden(true)
            }
    }

    // MARK: - 4. Confirmation banner (conditional)

    private var confirmationBanner: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(FocusHomePalette.espresso700)
                .accessibilityHidden(true)
            Text("Your schedule is set. Deep Work Mornings starts at 9:00.")
                .font(FocusHomeType.body(14))
                .foregroundColor(FocusHomePalette.espresso700)
                .lineSpacing(3.5)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 13)
        .padding(.horizontal, 15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppColor.butterCream)
        )
    }

    // MARK: - 5. Shield card

    private var shieldCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(FocusHomePalette.blue600)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(FocusHomePalette.blue100))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 3) {
                    Text("Shield holding — 14 apps locked")
                        .font(FocusHomeType.medium(16))
                        .foregroundColor(FocusHomePalette.espresso800)
                    Text("Deep Work Mornings · until 11:00 · $25/session")
                        .font(FocusHomeType.body(13))
                        .foregroundColor(FocusHomePalette.textMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }

            // 7-segment week bar.
            //
            // ⚠️ A11Y DEVIATION: the design draws "future" as a flat `bone-200` fill,
            // which measures **1.13:1 against the card** — the two days that have not
            // happened yet are not dim, they are ABSENT, and the bar silently becomes
            // a 5-segment bar. Fixed as an OUTLINED EMPTY SLOT rather than by darkening
            // the fill: no bone value reaches 1.4.11's 3:1 on a near-white card without
            // turning into a mid-grey that reads as a *state*, and an outline is what an
            // empty slot should look like anyway. The 1pt espresso-500 stroke measures
            // **5.01:1** against the card. The three states stay unambiguous — held is a
            // solid near-black fill, redirect a solid red fill, future an empty outline.
            HStack(spacing: 5) {
                ForEach(Array(WeekSegment.sample.enumerated()), id: \.offset) { _, seg in
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(seg.fill)
                        .overlay {
                            if seg.isOutlined {
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .strokeBorder(FocusHomePalette.espresso500, lineWidth: 1)
                            }
                        }
                        .frame(height: 6)
                }
            }
            .padding(.top, 16)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("This week: four days held, one redirect, two days ahead")

            Text("Four held, one redirect this week.")
                .font(FocusHomeType.body(13))
                .foregroundColor(FocusHomePalette.textMuted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(GlassCard())
    }

    // MARK: - 6. Carried-steps card

    private var carriedStepsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Numeral + pill share a line until the type outgrows the card, then stack.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 10) {
                    carriedNumeral
                    carriedPill
                    Spacer(minLength: 0)
                }
                VStack(alignment: .leading, spacing: 8) {
                    carriedNumeral
                    carriedPill
                }
            }

            Text("Yesterday's goal came up short, so the balance carried into today. Clear it with a walk.")
                .font(FocusHomeType.body(14))
                .foregroundColor(FocusHomePalette.espresso600)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)

            // `vibrantRed` on the glass card measures 4.57:1 (4.54:1 on the lower cards,
            // where the derived veil darkens the ground) — it PASSES 1.4.3 at 15pt, but
            // with under 2% margin. Deliberately NOT darkened: a second red 3% off the
            // brand accent is a worse defect than a thin margin. The margin is a function
            // of `--card-bg`, which the design system never defines (spec §1) — flagged
            // to the designer: if the ratified card face lands darker than the derived
            // white-45%, this link drops below AA and the accent must move with it.
            Button {
                // Proof: no navigation seam.
            } label: {
                Text("Lock in →")
                    .font(FocusHomeType.medium(15))
                    .foregroundColor(AppColor.vibrantRed)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.55))
            .accessibilityLabel("Lock in")
            .accessibilityHint("Starts a session to clear the carried steps")
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(GlassCard())
    }

    private var carriedNumeral: some View {
        Text("600 steps")
            .font(FocusHomeType.display(20))
            .tracking(FocusHomeMetrics.carriedTracking)
            .textCase(.uppercase)
            .foregroundColor(FocusHomePalette.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var carriedPill: some View {
        Text("carried forward")
            .font(FocusHomeType.body(12.5))
            .foregroundColor(FocusHomePalette.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 4)
            .padding(.horizontal, 10)
            .background(Capsule().fill(AppColor.lightGray))
    }

    // MARK: - 7. Completion-vs-redirect card

    private var completionCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Title + range switch, until the two stop fitting side by side.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top) {
                    completionTitle
                    Spacer(minLength: 12)
                    rangeTabs
                }
                VStack(alignment: .leading, spacing: 12) {
                    completionTitle
                    rangeTabs
                }
            }

            chart
                .padding(.top, 16)

            Rectangle()
                .fill(FocusHomePalette.borderSubtle)
                .frame(height: 1)
                .padding(.top, 14)
                .accessibilityHidden(true)

            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    completionNote
                    Spacer(minLength: 10)
                    completionStat
                }
                VStack(alignment: .leading, spacing: 4) {
                    completionNote
                    completionStat
                }
            }
            .padding(.top, 12)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(GlassCard())
    }

    private var completionTitle: some View {
        Text("Completion\nvs. redirect")
            .font(FocusHomeType.medium(15))
            .foregroundColor(FocusHomePalette.textPrimary)
            .lineSpacing(2)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var completionNote: some View {
        Text("You held six of seven days.")
            .font(FocusHomeType.body(14))
            .foregroundColor(FocusHomePalette.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var completionStat: some View {
        Text("86%")
            .font(FocusHomeType.display(15))
            .foregroundColor(FocusHomePalette.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Pill-variant range switch, 34pt tall (minimum — it grows with Dynamic Type).
    ///
    /// ⚠️ A11Y DEVIATION: the unselected label is NOT the muted tier. The switch sits on
    /// its own `espresso-800 @5%` track, which is the darkest ground the muted tier would
    /// touch anywhere on this surface — espresso-500 measures only 4.53:1 there, and the
    /// original espresso-400 just 2.66:1. An unselected segment is an operable control,
    /// not a caption, so it takes the SECONDARY tier (8.31:1 on the track). Selection is
    /// still carried primarily by the white pill, exactly as the design draws it — which
    /// is also how UIKit's own segmented control reads.
    private var rangeTabs: some View {
        HStack(spacing: 2) {
            ForEach(Array(["Week", "Month"].enumerated()), id: \.offset) { i, title in
                Button {
                    if reduceMotion { rangeIndex = i }
                    else { withAnimation(.timingCurve(0.16, 1, 0.3, 1, duration: 0.22)) { rangeIndex = i } }
                } label: {
                    Text(title)
                        .font(FocusHomeType.medium(12.5))
                        .foregroundColor(i == rangeIndex ? FocusHomePalette.textPrimary : FocusHomePalette.textSecondary)
                        // `.lineLimit(1)` alone let AX5 render "Week" as "We…" — a
                        // truncating Text reports a small ideal width, so the enclosing
                        // ViewThatFits believed the row still fitted and never fell
                        // through to the stacked variant. `.fixedSize` makes the label
                        // report its TRUE width, so the switch drops below the title
                        // instead of eating its own copy.
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .frame(minHeight: 28)
                        .background(
                            Capsule().fill(i == rangeIndex ? Color.white.opacity(0.85) : Color.clear)
                        )
                        .contentShape(Capsule())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                .accessibilityAddTraits(i == rangeIndex ? [.isButton, .isSelected] : .isButton)
            }
        }
        .padding(3)
        .frame(minHeight: 34)
        .background(Capsule().fill(FocusHomePalette.espresso800.opacity(0.05)))
    }

    /// 96pt chart — 7 day-pairs, gap 9 between days / 2 within a pair.
    ///
    /// The plot area stays a fixed 96pt at every text size: it is a measured graphic,
    /// not type, and scaling it would misreport the data. The day letters beneath DO
    /// scale.
    private var chart: some View {
        HStack(alignment: .bottom, spacing: 9) {
            ForEach(Array(ChartDay.sample.enumerated()), id: \.offset) { _, day in
                VStack(spacing: 6) {
                    HStack(alignment: .bottom, spacing: 2) {
                        bar(height: day.heldFraction * 96,
                            color: day.isToday ? FocusHomePalette.blue500 : FocusHomePalette.espresso700)
                        bar(height: day.redirectFraction * 96,
                            color: day.notableRedirect ? AppColor.vibrantRed : FocusHomePalette.red300)
                    }
                    .frame(height: 96, alignment: .bottom)

                    Text(day.letter)
                        .font(FocusHomeType.body(11))
                        .foregroundColor(FocusHomePalette.textMuted)
                        .lineLimit(1)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Completion versus redirect, seven days. Six held, one redirect.")
    }

    /// Bar with a 3pt radius on the TOP corners only.
    private func bar(height: CGFloat, color: Color) -> some View {
        UnevenRoundedRectangle(
            topLeadingRadius: 3, bottomLeadingRadius: 0,
            bottomTrailingRadius: 0, topTrailingRadius: 3,
            style: .continuous
        )
        .fill(color)
        .frame(maxWidth: .infinity)
        .frame(height: max(3, height))
    }

    // MARK: - 8. Savings row (self-transfer copy — the member moves the money)

    private var savingsRow: some View {
        Button {
            // Proof: no navigation seam.
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("You moved $150 to savings this month")
                        .font(FocusHomeType.medium(16))
                        .foregroundColor(FocusHomePalette.espresso800)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Checking •••• 4821 · $25 per session")
                        .font(FocusHomeType.body(13))
                        .foregroundColor(FocusHomePalette.espresso600)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(FocusHomePalette.textMuted)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: FocusHomeMetrics.cardRadius, style: .continuous)
                    .fill(AppColor.butterCream)
            )
            .contentShape(RoundedRectangle(cornerRadius: FocusHomeMetrics.cardRadius, style: .continuous))
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.75))
        .accessibilityLabel("You moved $150 to savings this month. Checking ending 4821, $25 per session.")
        .accessibilityHint("Opens your savings detail")
    }

    // MARK: - 9. Quick-session card

    private var quickSessionCard: some View {
        VStack(spacing: 0) {
            Text("Lock in, start a quick focus session")
                .font(FocusHomeType.display(17))
                .tracking(FocusHomeMetrics.quickTracking)
                .textCase(.uppercase)
                .foregroundColor(FocusHomePalette.espresso800)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text("Twenty-five minutes, redirecting to Future.")
                .font(FocusHomeType.body(14))
                .foregroundColor(FocusHomePalette.espresso600)
                .lineSpacing(3.5)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)

            Button {
                // Proof: no session logic.
            } label: {
                Text("Stay focused")
                    .font(FocusHomeType.medium(15))
                    .foregroundColor(FocusHomePalette.textPrimary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    // Minimum, not fixed — the label grows the pill instead of clipping.
                    .frame(minHeight: 44)
                    .background(Capsule().fill(AppColor.babyBlue))
                    .contentShape(Capsule())
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.75))
            .padding(.top, 16)
            .accessibilityLabel("Stay focused")
            .accessibilityHint("Starts a twenty-five minute session")
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .modifier(GlassCard())
    }

    // MARK: - 10. Tab bar (tab 5 = "Profile" per §5 correction)

    private var tabBar: some View {
        HStack(spacing: 0) {
            tabItem("house", "Dashboard", active: true)
            tabItem("calendar", "Schedule", active: false)
            tabItem("sparkles", "Clarity", active: false)
            tabItem("person.2", "Community", active: false)
            tabItem("person.crop.circle", "Profile", active: false)
        }
        .padding(.top, 8)
        .frame(maxWidth: .infinity)
        // Minimum, not fixed: the bar grows if the (capped) labels need it.
        .frame(minHeight: FocusHomeMetrics.tabBarHeight, alignment: .top)
        // ⚠️ DOCUMENTED DYNAMIC TYPE CEILING. Five labels across 402pt cannot grow to
        // accessibility sizes without truncating to nonsense; UIKit's own UITabBar caps
        // item titles for the same reason and surfaces the full string through the large
        // content viewer. The cap is on the TAB BAR ONLY — every other tier on this
        // screen scales to AX5 — and the untruncated label is always available to
        // VoiceOver via `.accessibilityLabel`.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .background(
            FocusHomePalette.paper
                .overlay(alignment: .top) {
                    Rectangle().fill(FocusHomePalette.hairline).frame(height: 1)
                }
                .ignoresSafeArea(edges: .bottom)
        )
    }

    private func tabItem(_ icon: String, _ label: String, active: Bool) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: active ? .semibold : .regular))
            Text(label)
                .font(FocusHomeType.medium(10.5))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        // espresso-400 measured 3.08:1 on `paper` — an inactive tab is still an operable
        // control, so it takes the muted tier's 5.25:1 instead.
        .foregroundColor(active ? FocusHomePalette.textPrimary : FocusHomePalette.textMuted)
        .padding(.horizontal, 2)
        .padding(.bottom, 6)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityAddTraits(active ? [.isButton, .isSelected] : .isButton)
        .accessibilityLabel(label)
    }
}

// MARK: - Sample data (static — the spec's reference state)

private struct HeroPage {
    let label: String
    let chip: String
    let value: String
    let unit: String
    let progress: CGFloat
    let foot: String
    let target: String

    static let sample: [HeroPage] = [
        .init(label: "Hours focused", chip: "This month", value: "42", unit: "hrs",
              progress: 0.68, foot: "Nov 1 – Nov 6", target: "of 62 hr goal"),
        // Self-transfer: the member moved it.
        .init(label: "You moved to savings", chip: "This month", value: "$150", unit: "",
              progress: 0.50, foot: "6 sessions", target: "of $300 goal"),
        .init(label: "Steps carried", chip: "This week", value: "600", unit: "steps",
              progress: 0.30, foot: "Carried forward", target: "of 2,000 goal")
    ]
}

private struct WeekSegment {
    let fill: Color
    /// Future days are drawn as an empty slot: light fill + a 3:1-clearing hairline.
    var isOutlined: Bool = false

    static let sample: [WeekSegment] = [
        .init(fill: FocusHomePalette.espresso800),                     // held
        .init(fill: FocusHomePalette.espresso800),                     // held
        .init(fill: AppColor.vibrantRed),                              // redirect
        .init(fill: FocusHomePalette.espresso800),                     // held
        .init(fill: FocusHomePalette.espresso800),                     // held (today)
        .init(fill: FocusHomePalette.bone200, isOutlined: true),       // future
        .init(fill: FocusHomePalette.bone200, isOutlined: true)        // future
    ]
}

private struct ChartDay {
    let letter: String
    let heldFraction: CGFloat
    let redirectFraction: CGFloat
    let isToday: Bool
    let notableRedirect: Bool

    static let sample: [ChartDay] = [
        .init(letter: "M", heldFraction: 0.72, redirectFraction: 0.10, isToday: false, notableRedirect: false),
        .init(letter: "T", heldFraction: 0.88, redirectFraction: 0.08, isToday: false, notableRedirect: false),
        .init(letter: "W", heldFraction: 0.45, redirectFraction: 0.55, isToday: false, notableRedirect: true),
        .init(letter: "T", heldFraction: 0.95, redirectFraction: 0.07, isToday: true,  notableRedirect: false),
        .init(letter: "F", heldFraction: 0.60, redirectFraction: 0.12, isToday: false, notableRedirect: false),
        .init(letter: "S", heldFraction: 0.35, redirectFraction: 0.06, isToday: false, notableRedirect: false),
        .init(letter: "S", heldFraction: 0.50, redirectFraction: 0.09, isToday: false, notableRedirect: false)
    ]
}

// MARK: - Glass card (spec §1 derivation — card-bg/border/blur/shadow are UNDEFINED
// in the design system and were derived; flagged there for designer ratification)

private struct GlassCard: ViewModifier {
    var radius: CGFloat = FocusHomeMetrics.cardRadius
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .fill(Color.white.opacity(0.45))
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(FocusHomePalette.borderSubtle, lineWidth: 1)
            )
            // shadow-sm: 0 2px 6px rgba(30,21,21,.07)
            .shadow(color: FocusHomePalette.espresso800.opacity(0.07), radius: 3, x: 0, y: 2)
    }
}

// MARK: - FocusHomePalette
//
// Design-system RAMP values the shipped AppColor does not yet carry. These are
// PENDING PROMOTION into AppDesignSystem.swift — defined locally so this proof
// never edits the production token file. The oklch blue ramp is converted to sRGB.
//
// Internal (not `private`) so the unlock-overlay proof shares ONE source of truth
// for these values — the A/B is worthless if #1E1515 is typed twice and drifts.
enum FocusHomePalette {
    static let espresso900 = Color(hex: "#120C0C")
    static let espresso800 = Color(hex: "#1E1515") // design espresso-800 (app ships #271B1B as AppColor.ink)
    static let espresso700 = Color(hex: "#332525")
    static let espresso600 = Color(hex: "#514040")
    /// ⛔️ RETIRED ON THIS SURFACE — 3.00:1 on blue-50 / 2.94:1 on the card. Use `textMuted`.
    static let espresso400 = Color(hex: "#9C8A8A")
    static let espresso300 = Color(hex: "#C2B6B2")
    static let blue50      = Color(hex: "#EEF6FD") // oklch(.97 .012 240)
    static let blue100     = Color(hex: "#D7EBFA") // oklch(.93 .03 240)
    /// ⛔️ RETIRED as a chart series — 2.04:1 on the card. Use `blue500`.
    static let blue400     = Color(hex: "#82B1D7") // oklch(.74 .075 244)
    static let blue600     = Color(hex: "#3E709D") // oklch(.53 .09 248)
    static let butter100   = Color(hex: "#FFFBEC")
    static let butter200   = Color(hex: "#FFF6D0") // == AppColor.butterCream / cream
    /// ⛔️ RETIRED as a chart series — 1.19:1 on the card. Use `red300`.
    static let red100      = Color(hex: "#F7D9D5")
    static let bone100     = Color(hex: "#F1F1EB")
    static let bone200     = Color(hex: "#E7E6DC")
    static let paper       = Color(hex: "#FAF8F0")

    // MARK: - ⚠️ ACCESSIBILITY DEVIATIONS FROM THE IMPORTED DESIGN SYSTEM
    //
    // Three rungs the design system does not publish. Each replaces a token that
    // MEASURABLY fails WCAG 2.1 on this surface's own ground. These are deviations
    // on purpose — they go back to the designer as spec bugs, not as taste notes.
    //
    // Ground truth used for every ratio below is MEASURED from the rendered proof,
    // not assumed: `blue-50 #EEF6FD` L=0.9118 · glass card face `#F0F3F5` L=0.8922
    // (the derived veil darkens it toward the bottom of the scroll; the lower cards
    // measure `#EFF2F5`) · `paper #FAF8F0` L=0.9375 · `butter-200 #FFF6D0` L=0.9173.
    // Method: sRGB → linear (0.04045 knee) → 0.2126/0.7152/0.0722 → (L₁+.05)/(L₂+.05).

    /// **espresso-500 — replaces `espresso-400` as the MUTED TEXT tier.**
    /// `espresso-400 #9C8A8A` measures **3.00:1 on blue-50 / 2.94:1 on the card** —
    /// it fails 1.4.3 (needs 4.5:1) while carrying two of the most-read lines on the
    /// dashboard (the shield subtitle and the week caption).
    ///
    /// This value is the ramp's MISSING 500 RUNG, derived by OKLCH interpolation of
    /// the two published neighbours rather than eyeballed: espresso-600 is
    /// oklch(.3896 .0237 18.2), espresso-400 is oklch(.6495 .0218 17.7); their
    /// midpoint is oklch(.5196 .0227 18.0) → **#756464** (oklch .5195 .0218 17.9).
    /// Chroma and hue land between the neighbours, so it is in-family by construction.
    ///
    /// Measured: blue-50 **5.11:1** · card **5.01:1** (lower card 4.97:1) ·
    /// paper **5.25:1** · butter-200 **5.14:1**. All ≥4.8, so rounding cannot push
    /// it under. Hierarchy is preserved, not flattened: primary 16.06:1 →
    /// secondary (espresso-600) 8.74:1 → muted (this) 5.01:1.
    static let espresso500 = Color(hex: "#756464")

    /// **blue-500 — replaces `blue-400` for the chart's "today" held bar.**
    /// `blue-400 #82B1D7` measures **2.04:1 on the card** — it fails 1.4.11 (needs
    /// 3:1 for a graphic that carries meaning) on the TALLEST bar in the series.
    /// Positioned at 0.60 of the published blue-400 → blue-600 interval in OKLCH
    /// (L .741→.530, C .075→.090, H 243→247) — the lightest point on the ramp line
    /// that clears 3:1 with margin.
    /// Measured: card **3.30:1**, and **3.99:1 against the neighbouring espresso-700
    /// held bars**, so it separates from BOTH the card and its own series.
    static let blue500 = Color(hex: "#588AB4")

    /// **red-300 — replaces `red-100` for the chart's ordinary redirect series.**
    /// `red-100 #F7D9D5` measures **1.19:1 on the card**: the card promises
    /// "Completion vs. redirect" and one of the two series is invisible.
    /// No value light enough to still read as red-100 can reach 3:1 on a near-white
    /// card (the ceiling is L≤0.264), so this holds the accent's HUE and drops its
    /// CHROMA instead: oklch(.62 .092 26.9) vs the accent's oklch(.563 .205 26.9).
    /// Measured: card **3.41:1**, blue-50 3.48:1 — a real series, and still visibly
    /// quieter than the accent (less than half its chroma), so `tithe-red` stays
    /// reserved for a *notable* redirect exactly as the design intends. The notable
    /// day is redundantly encoded by height (0.55 vs ~0.08), satisfying 1.4.1.
    static let red300 = Color(hex: "#B77068")

    /// Semantic derivations. The spec writes these as `rgba(30,21,21,…)` —
    /// which IS espresso-800, so they follow the founder's #1E1515 call.
    static let borderSubtle = espresso800.opacity(0.10)
    static let hairline     = espresso800.opacity(0.14)

    /// Text tiers, named by role so the surfaces stop reaching for ramp rungs directly.
    static let textPrimary   = espresso800   // 16.06:1 on the card
    static let textSecondary = espresso600   //  8.74:1 on the card
    static let textMuted     = espresso500   //  5.01:1 on the card  (was espresso-400, 2.94:1)

    // MARK: - On-espresso tiers (the unlock / ritual ground)
    //
    // ⚠️ A11Y DEVIATION: the shipped `AppColor.cream40` (cream @40%) measures
    // **3.61:1 on espresso-800** — fine as a hairline, a FAIL as text, and the
    // validated editorial masthead sets both its eyebrow and its status label in it.
    // These are the accessible tiers; the alpha is the only thing that moves.
    static let creamMuted = butter200.opacity(0.55)  // 5.71:1 — eyebrow, status label
    static let creamBody  = butter200.opacity(0.72)  // 8.94:1 — supporting body
    static let creamRule  = butter200.opacity(0.14)  // decorative hairline only

    /// The settled ground is `espresso-700`, one rung lighter, so the same alphas
    /// resolve differently. Re-measured rather than reused: 7.72:1 and 5.15:1.
    static let creamOnSettledBody  = butter200.opacity(0.72)  // 7.72:1 on espresso-700
    static let creamOnSettledMuted = butter200.opacity(0.55)  // 5.15:1 on espresso-700
}

// MARK: - FocusHomeMetrics / FocusHomeType
//
// Spec metrics + type sizes the shipped Space/Radius/AppFont scales do not carry.
// Type is built on the SHIPPED face constants (AppFont.blackFace / mediumFace /
// bodyFace) — no Font.system for content type, no raw family strings.

private enum FocusHomeMetrics {
    static let scrollTopPad: CGFloat = 2
    static let scrollHPad: CGFloat = 22
    static let scrollBottomPad: CGFloat = 24
    static let moduleGap: CGFloat = 14
    static let heroRadius: CGFloat = 26
    static let cardRadius: CGFloat = 22
    static let heroPadding: CGFloat = 22
    static let tabBarHeight: CGFloat = 64
    // Tracking: em × size.
    static let heroTracking: CGFloat = -3.24      // -.045em × 72
    static let milestoneTracking: CGFloat = -0.27 // -.015em × 18
    static let carriedTracking: CGFloat = -0.40   // -.02em  × 20
    static let quickTracking: CGFloat = -0.17     // -.01em  × 17
}

// Internal for the same reason as the palette: the unlock overlay must be set in
// the identical faces, or "type held constant" is a claim and not a fact.
//
// DYNAMIC TYPE — every tier scales. This was a hard gap and is now closed.
//
// Each token binds to the `Font.TextStyle` whose DEFAULT SIZE is closest to the
// design's px value, so `UIFontMetrics` scales it on the curve its neighbours use
// (Apple's styles do not share one multiplier: at AX5 `.largeTitle` grows 1.76×,
// `.body` 3.12×, `.caption2` 3.64× — the small tiers climb hardest to reach a
// legible floor). Binding 13pt copy to `.footnote` therefore yields a sane 44pt at
// AX5, where binding it to `.body` would have produced 40pt from a 17pt baseline
// and thrown the whole ramp out of proportion.
//
// The shipped `AppFont` leaves its DISPLAY tier (`numeralHero`, `displayHero`,
// `numeralLedger`) with no `relativeTo:` at all — those tiers simply do not move.
// This is deliberately stricter: the display tiers scale too, and where a fixed
// container genuinely cannot absorb the growth the CEILING is applied at the point
// of use with a comment saying why. Ceilings live at exactly four places on these
// two surfaces — the hero numeral, the avatar initial, the tab bar, and the unlock
// rate + slide label — and nowhere else.
enum FocusHomeType {
    static func display(_ size: CGFloat) -> Font {
        .custom(AppFont.blackFace, size: size, relativeTo: style(for: size))
    }
    static func medium(_ size: CGFloat) -> Font {
        .custom(AppFont.mediumFace, size: size, relativeTo: style(for: size))
    }
    static func body(_ size: CGFloat) -> Font {
        .custom(AppFont.bodyFace, size: size, relativeTo: style(for: size))
    }

    /// The text style whose default point size is nearest `size`.
    /// (caption2 11 · caption 12 · footnote 13 · subheadline 15 · callout 16 ·
    ///  body 17 · title3 20 · title2 22 · title 28 · largeTitle 34)
    ///
    /// TIES RESOLVE UPWARD — 12.5 → `.footnote`, 14 → `.subheadline`, 16.5 → `.body`.
    /// The design's half-point sizes sit exactly between two styles more often than
    /// not, and the larger style always carries the GENTLER curve (at AX5 `.footnote`
    /// grows 3.38× where `.caption` grows 3.58×), so rounding up keeps the half-steps
    /// from out-scaling the whole-point sizes around them.
    static func style(for size: CGFloat) -> Font.TextStyle {
        switch size {
        case ..<11.5:  return .caption2
        case ..<12.5:  return .caption
        case ..<14.0:  return .footnote
        case ..<15.5:  return .subheadline
        case ..<16.5:  return .callout
        case ..<18.5:  return .body
        case ..<21.0:  return .title3
        case ..<25.0:  return .title2
        case ..<31.0:  return .title
        default:       return .largeTitle
        }
    }
}

// MARK: - Preview

#Preview {
    FocusHomeProof()
}
