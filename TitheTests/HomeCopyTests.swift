import SwiftUI
import XCTest

@testable import Tithe

// MARK: - HomeCopyTests — the §8.22 component set's pins (Slice B Task B2)
//
// Three families of pin, one file:
//
//   1. COPY. Every member-facing string the Home component set introduced,
//      pinned exactly as extracted from the founder's comp ("Tithe
//      Tabs.dc.html", `homeState` branches) — including the R5 CTA ruling
//      ("Take Your Tithe") and the sentences deliberately REUSED from other
//      banks (`Ledger.unreadable`, `Reclaimed.emptyLine`,
//      `MonthlyStandard.rowLabel`) so a "helpful" rewrite on either surface
//      fails loudly here. Middle dots are swept product-wide by
//      `MiddleDotBanTests`; nothing to re-pin.
//
//   2. TYPE ROLES. The eyebrow and micro-label tiers resolve to the bundled
//      Futura face (founder ruling R6), via the same construction-equality
//      pattern `BrandFontTests` uses — `Font.custom` falls back to the
//      system face silently, so the pin is on the token's construction.
//
//   3. HONESTY SEAMS. The §8.13 standard module's two pure functions:
//      `standardDisplay(for:)` (nil in, nil out — the fabricated-60-hours
//      class stays dead) and `barFill(for:)` (the bar agrees with the
//      PRINTED whole-hour figures, pinned at the 59h59m boundary where the
//      seconds-precise `displayProgress` renders visually full beside
//      "1h remaining" — the §2.3 dishonesty the 2026-08-12 review flagged).
//      Plus the R3 ordering seam in `HomeDestinationOrder`.
final class HomeCopyTests: XCTestCase {

    // MARK: - 1. Copy pins

    func testHomeCopyPinsExactly() {
        let pins: [(actual: String, expected: String, role: String)] = [
            (CopyBank.Home.idleHeadline, "Your time is still yours.", "idle headline (§8.3)"),
            (CopyBank.Home.primaryCTA, "Take Your Tithe", "R5 CTA — the ruling supersedes §8.3's \"Set the terms\""),
            (CopyBank.Home.emptyHeadline, "Start with what your attention is worth.", "empty headline (§8.18)"),
            (CopyBank.Home.remainingCaption, "remaining", "active countdown caption (§8.5)"),
            (CopyBank.Home.viewTermsCTA, "View terms", "active secondary action (§8.5)"),
            (CopyBank.Home.endEarlyCTA, "End early", "active quiet action"),
            (CopyBank.Home.untilBeginsCaption, "until it begins", "starting-soon caption"),
            (CopyBank.Home.startNowCTA, "Start now", "starting-soon CTA"),
            (CopyBank.Home.reclaimedCaption, "reclaimed", "the §8.11 vocabulary word"),
            (CopyBank.Home.doneCTA, "Done", "reclaimed/settled dismissal"),
            (CopyBank.Home.protectMoreCTA, "Protect more time", "reclaimed quiet action"),
            (CopyBank.Home.outstandingInstruction, "Complete the transfer you set.", "outstanding instruction (§8.8)"),
            (CopyBank.Home.pendingEyebrow, "Transfer pending", "the one eyebrow that earns its space (§8.9); uppercased at render via textCase"),
            (CopyBank.Home.pendingWatchingLine, "We\u{2019}ll mark this settled once it\u{2019}s verified.", "hsPending's own sub-line (Task 11 Step 1 — restored from the node; was reading ConseqConfirm's watchingLine)"),
            (CopyBank.Home.viewDetailsCTA, "View details", "pending quiet action"),
            (CopyBank.Home.settledLabel, "Settled", "settled micro-label"),
            (CopyBank.Home.failureEyebrow, "Nothing is shielded", "hsFailure eyebrow (Task 11 Step 1/3)"),
            (CopyBank.Home.failureHeadline, "Screen Time access is off.", "hsFailure headline, node-verbatim (Task 11 Step 3 — corrected from the ScreenTimeFailure buckets)"),
            (CopyBank.Home.failureBody, "Tithe can\u{2019}t shield anything without it.", "hsFailure body, node-verbatim (Task 11 Step 3)"),
            (CopyBank.Home.repairCTA, "Restore access", "shield-failure CTA"),
            (CopyBank.Home.tryAgainCTA, "Try again", "unreadable recovery"),
            (CopyBank.Home.termsAppsFormat, "%@ apps", "terms tile value shape"),
            (CopyBank.Home.shieldedCaption, "shielded", "terms tile caption"),
            (CopyBank.Home.stakeCaption, "Future if ended early", "terms tile caption — no middle dots, hierarchy not punctuation (§8.2)"),
            (CopyBank.Home.metricCaptionFormat, "reclaimed %@", "metric caption; the period word comes from the narrative so the label cannot drift from the window"),
            (CopyBank.Home.deliveredCaption, "delivered", "carried standing caption (§8.7)"),
            (CopyBank.Home.carriedLabel, "Carried", "R2 — the word is \"Carried\", never a red \"Owed\""),
            (CopyBank.Home.redirectsHeading, "Where it redirects", "the §8.14 heading; uppercased at render via textCase"),
            (CopyBank.Home.upcomingStakeCaption, "Future", "upcoming card's stake caption (comp Act III)"),
            (CopyBank.Home.viewScheduleCTA, "View schedule", "upcoming card's quiet action"),
            // Task B3 wiring strings — frames around computed figures only.
            (CopyBank.Home.activeHeadlineFormat, "Protected until %@.", "active headline frame (§8.5) — the comp's member-state sentence has no generator; the clock does"),
            (CopyBank.Home.carriedProgressFormat, "%@ of %@", "carried figures (§8.7); unit rides in via movementPhrase, the one unit source"),
            (CopyBank.Home.carriedWindowFormat, "%@ %@ remaining", "carried window line (§8.7)"),
            (CopyBank.Home.windowDayNoun, "day", "window noun, singular"),
            (CopyBank.Home.windowDaysNoun, "days", "window noun, plural"),
            (CopyBank.Home.destinationTimeframe, "all time", "money destination window label (§8.14: the label must match the figures' window — these are lifetime totals)"),
            (CopyBank.Home.unsettledFormat, "%@ unsettled", "locked CMO copy, relocated verbatim from DashboardView at retirement (Ruling A)"),
            (CopyBank.Home.unsettledAcrossFormat, "%@ unsettled across %@ sessions", "locked CMO copy, relocated verbatim (Ruling A)"),
            (CopyBank.Home.upcomingToday, "Today", "relative-day word (§8.4)"),
            (CopyBank.Home.upcomingTomorrow, "Tomorrow", "relative-day word (§8.4)"),
        ]
        for pin in pins {
            XCTAssertEqual(pin.actual, pin.expected, "Home copy drifted: \(pin.role)")
        }
    }

    /// The three sentences Home REUSES rather than re-minting. If either
    /// surface rewrites its copy, this fails on the Home side too — the
    /// reuse is the point, so the drift is caught where it breaks.
    func testReusedSentencesStayReused() {
        XCTAssertEqual(CopyBank.Ledger.unreadable,
                       "We can't read your Tithe history right now.",
                       "the Home unreadable hero renders Ledger.unreadable verbatim (§8.19/§8.6 — one sentence, two surfaces); capital \"Tithe\" per Task 11's node check (was lowercase)")
        XCTAssertEqual(CopyBank.Reclaimed.emptyLine,
                       "Your first session starts the count.",
                       "the Home empty count line renders Reclaimed.emptyLine verbatim (§8.18)")
        XCTAssertEqual(CopyBank.MonthlyStandard.rowLabel,
                       "Monthly standard",
                       "the standard module's label is the Settings row's label — one copy source (§8.13/R7)")
    }

    // MARK: - 2. Type roles (R6 — Futura eyebrows/micro-labels)

    func testEyebrowAndMicroLabelTiersAreFuturaPerR6() {
        // The construction-equality pattern from BrandFontTests: a token
        // repointed at another face, another size, or Font.system fails here.
        XCTAssertEqual(
            HomeType.eyebrow,
            Font.custom(TitheTypography.Face.accent, size: 12, relativeTo: .caption),
            "R6: the Home eyebrow is Futura Cyrillic @12 — it was repointed or fell back"
        )
        XCTAssertEqual(
            HomeType.microLabel,
            Font.custom(TitheTypography.Face.accent, size: 12, relativeTo: .caption),
            "R6: the standing micro-label (CARRIED/SETTLED) is Futura Cyrillic @12"
        )
        // The parametric accent entry point added for this surface resolves
        // to the bundled accent face on the same size→style curve as its
        // three siblings (16 → .callout on the Focus curve).
        XCTAssertEqual(
            TitheTypography.Focus.accent(16),
            Font.custom(TitheTypography.Face.accent, size: 16, relativeTo: .callout),
            "Focus.accent must ride the same style(for:) curve as display/medium/body"
        )
    }

    // MARK: - 3. Standard module honesty (§8.13, §2.3)

    /// The fabricated-60-hours class is dead and stays dead: no member-set
    /// standard → NO module renderables, not a default, not a placeholder.
    /// Named mutant: `standardDisplay(for:)` fabricates a display for nil →
    /// this dies.
    func testNoStandardModuleWithoutAMemberSetStandard() {
        XCTAssertNil(HomeMetricCard.standardDisplay(for: nil),
                     "§8.13: a nil standard renders NOTHING — the module appeared without a member-set standard")

        // Control: a real standard yields exactly the narrative's own lines.
        let standard = LedgerNarrative.MonthlyStandard.make(
            standardHours: 60, focusSeconds: 42 * 3_600
        )
        let display = HomeMetricCard.standardDisplay(for: standard)
        XCTAssertEqual(display?.figureLine, "42 / 60 hours")
        XCTAssertEqual(display?.remainderLine, "18h remaining")
    }

    /// The forward-note boundary (review 2026-08-12): at 59h59m of a 60h
    /// standard the seconds-precise `displayProgress` is 0.9997 — a bar drawn
    /// from it renders visually full beside "1h remaining", which reads as
    /// met (the §2.3 dishonesty class). The bar must agree with the PRINTED
    /// whole-hour figures instead. Named mutant: `barFill(for:)` returns
    /// `displayProgress` → this dies on the accuracy assertion.
    func testStandardBarAgreesWithThePrintedFiguresAtTheBoundary() throws {
        let boundary = try XCTUnwrap(LedgerNarrative.MonthlyStandard.make(
            standardHours: 60, focusSeconds: 59 * 3_600 + 59 * 60  // 59h 59m
        ))

        // The printed truth at the boundary.
        XCTAssertEqual(boundary.figureLine, "59 / 60 hours")
        XCTAssertEqual(boundary.remainderLine, "1h remaining")
        // The seconds-precise fraction really is visually full here — the
        // premise of the rule, asserted so the test cannot rot into theatre.
        XCTAssertGreaterThan(boundary.displayProgress, 0.999)

        // The bar the component draws: the SAME whole hours the text prints.
        let fill = HomeMetricCard.barFill(for: boundary)
        XCTAssertEqual(fill, 59.0 / 60.0, accuracy: 0.000_1,
                       "bar fill must be reclaimedHours / standardHours — the figures the member can subtract")
        XCTAssertEqual(fill,
                       Double(boundary.reclaimedHours) / Double(boundary.standardHours),
                       accuracy: 0.000_1,
                       "bar and printed figures must be the same arithmetic")
        XCTAssertLessThanOrEqual(fill, 59.0 / 60.0 + 0.000_1,
                                 "a visible sliver must remain while the copy says \"remaining\"")

        // And a met standard still fills exactly, no further.
        let met = try XCTUnwrap(LedgerNarrative.MonthlyStandard.make(
            standardHours: 60, focusSeconds: 61 * 3_600
        ))
        XCTAssertEqual(HomeMetricCard.barFill(for: met), 1.0,
                       "past the standard the bar clamps at full — the over case lives in the remainder line")
    }

    // MARK: - 4. Destinations (R3 / §8.14)

    /// R3 as a property of the SECTION, not a hope about the caller: a
    /// shuffled input renders Future → Fitness → Philanthropy. Named mutant:
    /// `ordered(_:)` returns its input unsorted → this dies.
    func testDestinationsRenderInTheR3OrderRegardlessOfInputOrder() {
        let shuffled = [
            HomeDestination(method: .cause, value: "$90", unit: "this month"),
            HomeDestination(method: .wellbeing, value: "8,000", unit: "steps"),
            HomeDestination(method: .future, value: "$225", unit: "this month"),
        ]
        let ordered = HomeDestinationOrder.ordered(shuffled)
        XCTAssertEqual(ordered.map(\.method), [.future, .wellbeing, .cause],
                       "R3: Future → Fitness → Philanthropy on every surface, whatever order the caller assembled")
        XCTAssertEqual(ordered.count, shuffled.count, "ordering must drop nothing — only used paths were passed in")

        // A subset keeps the ruling's relative order (§8.14: only used paths).
        let subset = HomeDestinationOrder.ordered([
            HomeDestination(method: .cause, value: "$90", unit: nil),
            HomeDestination(method: .future, value: "$225", unit: nil),
        ])
        XCTAssertEqual(subset.map(\.method), [.future, .cause])
    }

    /// The card's display name comes from the ONE label source, so "Fitness"
    /// and "Philanthropy" cannot drift from the labels the rest of the app
    /// renders for the frozen enum cases.
    func testDestinationNamesComeFromTheOneLabelSource() {
        for method in TitheMethod.allCases {
            let destination = HomeDestination(method: method, value: "", unit: nil)
            XCTAssertEqual(destination.name, CopyBank.Redesign.Onboarding.redirectLabel(for: method),
                           "HomeDestination.name must derive from CopyBank.Redesign.Onboarding.redirectLabel(for:)")
        }
    }

    // MARK: - 5. Format joins

    /// The two format strings, exercised through the same joins the views
    /// perform, so a placeholder change cannot render "%@ apps" literally.
    func testFormatStringsJoinTheWayTheViewsRenderThem() {
        XCTAssertEqual(String(format: CopyBank.Home.termsAppsFormat, "14"), "14 apps")
        XCTAssertEqual(String(format: CopyBank.Home.metricCaptionFormat, "this month"),
                       "reclaimed this month")
    }
}
