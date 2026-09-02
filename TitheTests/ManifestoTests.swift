import XCTest
import UIKit
import SwiftUI
@testable import Tithe

// MARK: - ManifestoTests
//
// The five-beat manifesto (flow board "Tithe Manifesto", 03 cell), pinned at
// its pure seams: the founder-authored copy exactly as written (with the D3
// closer ruling), the beat sequence with the comp's per-sentence weights and
// `|`/`||` gaps, the navigation decisions (skip-to-last, tap-any-dot,
// clamped advance/previous, chevron hidden at the start), the CTA morph, the
// five R9 slot contracts, and the `.manifestoWash` scrim's folded ramp and
// AA-LARGE legibility guarantee recomputed from the live palette.
//
// The view itself (cross-fade, beat-in rise, layout) is REVIEW-ONLY per the
// house convention — everything it DECIDES lives in `ManifestoFlow` and the
// slot contract, which is what these tests pin.
//
// Mutation-verified (each mutant applied, observed killing the named test,
// reverted by inverse edit — see the lane's report):
//   M1 closer reverted to the comp's typo'd fallback  -> the D3 closer test
//   M2 beat-5 lines shuffled (fitness before future)  -> the method-order test
//   M3 skipTarget 0 instead of the final beat          -> the skip test
//   M4 manifestoWash ramp zeroed (image unguarded)     -> the wash-floor test
//   M5 CTA never fills (morph dropped)                 -> the CTA-morph test
//   M6 a beat slot registered unmounted                -> the contract test
//      (and the registry's mount-inventory literal)
//   M7 closer size reverted to the comp's 17px         -> the D17 size pin
//   M8 `TitheSuedeBackground` reintroduced into the    -> testNoSuedeGroundTokenRemains
//      view's source (Task 19 chrome restyle)             (see ManifestoChromeRestyleTests)

// MARK: - Copy (founder-authored; transcription must be exact)

final class ManifestoCopyTests: XCTestCase {

    /// Every sentence of every beat, verbatim from the comp's BEATS array —
    /// asserted through `ManifestoFlow.beats` so both the `CopyBank` strings
    /// AND their assembly into the sequence are covered by one pin.
    func testBeatCopyIsPinnedVerbatim() {
        let expected: [[String]] = [
            ["For those who know what their attention is worth."],
            ["The apps on your phone were not built for you.",
             "They were built on you."],
            ["Your attention was never free.",
             "It has always created value.",
             "Just rarely for you."],
            ["Tithe changes that.",
             "You name the price.",
             "You decide where the value goes."],
            ["Your future.",
             "Your fitness.",
             "A cause you believe in."],
        ]
        XCTAssertEqual(ManifestoFlow.beats.count, expected.count, "five beats, exactly")
        for (beat, lines) in zip(ManifestoFlow.beats, expected) {
            XCTAssertEqual(
                beat.lines.map(\.text), lines,
                "the manifesto is founder-authored — transcription drift is a copy defect, not a rewrite"
            )
        }
    }

    /// D3 RULED (founder, 2026-08-12): the beat-5 closer is exactly
    /// "You already know what it's worth. Now reclaim it." — superseding the
    /// comp's typo'd fallback ("its" for "it's", comma splice), which is
    /// asserted AGAINST so the mutant that reverts to the comp dies by name.
    func testTheCloserIsTheD3RuledText() {
        let closer = ManifestoFlow.beats[ManifestoFlow.finalIndex].closer
        XCTAssertEqual(closer, "You already know what it's worth. Now reclaim it.")
        XCTAssertNotEqual(
            closer, "You already know what its worth, now reclaim it.",
            "that is the comp's typo'd fallback — D3 explicitly superseded it"
        )
        // Only the final beat carries a closer.
        for (n, beat) in ManifestoFlow.beats.enumerated() where n != ManifestoFlow.finalIndex {
            XCTAssertNil(beat.closer, "beat \(n + 1) must not carry a closer")
        }
    }

    /// R3 (Future → Fitness → Philanthropy, every surface): on this
    /// surface the ruling lives in beat 5's three lines. Their ORDER is the
    /// pin — the verbatim test above would pass a shuffled assembly if each
    /// string survived, so the order is asserted separately and by name.
    func testBeatFiveCarriesTheMethodOrderRuling() {
        let lines = ManifestoFlow.beats[ManifestoFlow.finalIndex].lines.map(\.text)
        XCTAssertEqual(
            lines,
            ["Your future.", "Your fitness.", "A cause you believe in."],
            "beat 5 IS the R3 method order (Future → Fitness → Philanthropy) — reordering is a rulings violation"
        )
    }

    /// The chrome strings: Skip, the outline CTA, and the final filled CTA.
    /// R-V2-1 (v2 prototype, founder 2026-08-30): the final beat reads
    /// "Continue" — supersedes D15's "Begin".
    func testChromeStringsArePinned() {
        XCTAssertEqual(CopyBank.Manifesto.skip, "Skip")
        XCTAssertEqual(CopyBank.Manifesto.ctaContinue, "Continue")
        XCTAssertEqual(CopyBank.Manifesto.ctaFinal, "Continue")   // R-V2-1: supersedes D15's "Begin"
    }
}

// MARK: - The sequence and its navigation

final class ManifestoFlowTests: XCTestCase {

    /// The comp's per-sentence weights (`weights: [500, 400]` etc. — 500 =
    /// medium, 400 = roman) and the gaps its `|` / `||` notation opens
    /// (line = 14pt, stanza = 32pt), as one table. This is the typographic
    /// rhythm of the manifesto, not decoration.
    func testTheSequenceCarriesTheCompsWeightsAndGaps() {
        typealias W = ManifestoBeat.Line.Weight
        typealias G = ManifestoBeat.Line.Gap
        let expected: [[(W, G)]] = [
            [(.medium, .none)],
            [(.medium, .none), (.roman, .line)],
            [(.medium, .none), (.roman, .stanza), (.roman, .line)],
            [(.medium, .none), (.roman, .stanza), (.roman, .stanza)],
            [(.medium, .none), (.medium, .line), (.medium, .line)],
        ]
        for (beatIndex, (beat, spec)) in zip(ManifestoFlow.beats, expected).enumerated() {
            XCTAssertEqual(beat.lines.count, spec.count, "beat \(beatIndex + 1) line count")
            for (lineIndex, (line, (weight, gap))) in zip(beat.lines, spec).enumerated() {
                XCTAssertEqual(
                    line.weight, weight,
                    "beat \(beatIndex + 1) line \(lineIndex + 1): the comp's weights array says otherwise"
                )
                XCTAssertEqual(
                    line.gap, gap,
                    "beat \(beatIndex + 1) line \(lineIndex + 1): the comp's | / || notation says otherwise"
                )
            }
        }
    }

    /// Each beat renders over its OWN R9 slot, in beat order — a swapped
    /// slot shows the wrong photograph under founder-authored copy.
    func testEachBeatCarriesItsOwnSlotInOrder() {
        XCTAssertEqual(
            ManifestoFlow.beats.map(\.slot),
            [.manifestoBeat1, .manifestoBeat2, .manifestoBeat3,
             .manifestoBeat4, .manifestoBeat5]
        )
    }

    /// Comp: `skip: () => go(BEATS.length - 1)` — Skip lands on the FINAL
    /// beat (the paths and the closer), never past the sequence and never
    /// back to the start.
    func testSkipJumpsToTheFinalBeat() {
        XCTAssertEqual(ManifestoFlow.skipTarget, 4)
        XCTAssertEqual(ManifestoFlow.skipTarget, ManifestoFlow.finalIndex)
        XCTAssertTrue(ManifestoFlow.isLast(ManifestoFlow.skipTarget))
    }

    /// Continue walks 0 → 1 → 2 → 3 → 4 and CLAMPS at the last beat — the
    /// view hands off there instead (`isLast` gates the CTA), but the pure
    /// function must never index past the sequence regardless.
    func testAdvanceWalksTheBeatsAndClampsAtTheEnd() {
        var index = 0
        var visited = [index]
        for _ in 0..<4 {
            index = ManifestoFlow.advanced(from: index)
            visited.append(index)
        }
        XCTAssertEqual(visited, [0, 1, 2, 3, 4])
        XCTAssertEqual(ManifestoFlow.advanced(from: 4), 4, "advance clamps at the final beat")
        XCTAssertFalse(ManifestoFlow.isLast(3))
        XCTAssertTrue(ManifestoFlow.isLast(4))
    }

    /// The back chevron steps back one beat, clamps at the first, and does
    /// not EXIST on the first (comp: opacity 0 + disabled at the start).
    func testPreviousClampsAtTheFirstBeatWhereTheChevronHides() {
        XCTAssertEqual(ManifestoFlow.preceded(from: 3), 2)
        XCTAssertEqual(ManifestoFlow.preceded(from: 0), 0, "previous clamps at the first beat")
        XCTAssertTrue(ManifestoFlow.isPrevHidden(at: 0), "no back chevron on beat 1")
        for index in 1...4 {
            XCTAssertFalse(ManifestoFlow.isPrevHidden(at: index), "chevron shows on beat \(index + 1)")
        }
    }

    /// Comp: tap ANY dot to jump. The target clamps into the sequence so a
    /// stray index can never strand the view.
    func testAnyDotJumpsAnywhereAndClamps() {
        for target in 0...4 {
            XCTAssertEqual(ManifestoFlow.jump(to: target), target)
        }
        XCTAssertEqual(ManifestoFlow.jump(to: -1), 0)
        XCTAssertEqual(ManifestoFlow.jump(to: 99), 4)
    }

    /// The CTA morph (R-V2-1, v2 prototype: `final-label="Continue"`): the
    /// label is constant "Continue" on every beat — outline on beats 1–4,
    /// filled cream ONLY on the final beat. The morph is fill-only.
    func testTheCTAMorphsOnlyOnTheFinalBeat() {
        for index in 0...3 {
            let cta = ManifestoFlow.cta(at: index)
            XCTAssertEqual(cta.label, "Continue", "beat \(index + 1)")
            XCTAssertFalse(cta.filled, "beat \(index + 1) is the outline CTA")
        }
        let final = ManifestoFlow.cta(at: 4)
        XCTAssertEqual(final.label, "Continue", "R-V2-1: label stays Continue on the final beat")
        XCTAssertTrue(final.filled, "the final beat's CTA fills cream")
    }

    /// The dots: active is a 22x5 pill at full opacity, the rest 5x5 at
    /// 0.34, each labeled "Beat N of 5" for VoiceOver (comp aria-labels).
    func testDotGeometryAndLabelsMatchTheComp() {
        for current in 0...4 {
            for n in 0...4 {
                let dot = ManifestoFlow.dot(n, current: current)
                XCTAssertEqual(dot.label, "Beat \(n + 1) of 5")
                if n == current {
                    XCTAssertEqual(dot.width, 22)
                    XCTAssertEqual(dot.opacity, 1.0)
                } else {
                    XCTAssertEqual(dot.width, 5)
                    XCTAssertEqual(dot.opacity, 0.34)
                }
            }
        }
    }
}

// MARK: - The five slot contracts and the wash

final class ManifestoSlotContractTests: XCTestCase {

    private let beatSlots: [ImagerySlot] = [
        .manifestoBeat1, .manifestoBeat2, .manifestoBeat3,
        .manifestoBeat4, .manifestoBeat5,
    ]

    /// D12: five R9 slots, one per beat — full-bleed fill, center crop,
    /// each with its own bundled default, all guarded by `.manifestoWash`,
    /// and MOUNTED (ManifestoView renders all five). A beat slot without
    /// the wash is a beat whose photograph can wash out founder copy — the
    /// unguarded-image failure this contract exists to prevent.
    func testAllFiveBeatSlotsShareTheManifestoContract() {
        for (n, slot) in beatSlots.enumerated() {
            let contract = slot.contract
            XCTAssertEqual(contract.geometry, .fill, "\(slot.rawValue)")
            XCTAssertEqual(contract.focalX, 0.50, accuracy: 0.0001, "\(slot.rawValue): the comp's image-slot has no background-position — plain center")
            XCTAssertEqual(contract.focalY, 0.50, accuracy: 0.0001, "\(slot.rawValue)")
            XCTAssertEqual(contract.scrim, .manifestoWash, "\(slot.rawValue): a beat rendering without the wash is an unguarded image")
            XCTAssertEqual(contract.defaultAssetName, "manifestoBeat\(n + 1)-default")
            XCTAssertTrue(contract.mounted, "\(slot.rawValue) is live on ManifestoView")
        }
    }

    /// The wash may never thin below the board's 0.56 anywhere on the
    /// image — sampled densely, same posture as the AA-floor sweep. This is
    /// the contract half of "no beat renders unguarded": zeroing or removing
    /// the ramp dies here.
    func testTheWashNeverDropsBelowTheBoardsValueAnywhere() {
        let wash = ImagerySlotContract.Scrim.manifestoWash
        for step in 0...1000 {
            let y = CGFloat(step) / 1000.0
            XCTAssertGreaterThanOrEqual(
                wash.alpha(at: y), 0.56 - 1e-9,
                "the wash thins to \(wash.alpha(at: y)) at y=\(y) — below the board's 0.56"
            )
        }
        // And it is FLAT at exactly 0.56 through the copy field — the board
        // override is a value, not a floor to creep away from. (Comp default
        // 0.46 loses to the board instance's scrim-opacity=0.56.)
        for y: CGFloat in [0.0, 0.2, 0.4, 0.6, 0.804] {
            XCTAssertEqual(wash.alpha(at: y), 0.56, accuracy: 1e-9, "flat wash through y=\(y)")
        }
    }

    /// The ramp's bottom is the comp's SEPARATE bottom gradient folded into
    /// the single espresso wash — an exact fold, not an approximation: the
    /// gradient runs 0 → 0.55 linearly over the last 171/874 of the canvas
    /// (from y = 0.804), and over-compositing same-color layers is linear:
    /// 1 − (1−0.56)(1−0.55·t) = 0.56 + 0.242·t → 0.802 at the bottom edge.
    /// (Same-color is judgment 2 at the ramp: both comp families are
    /// unenumerated near-espressos, R8-spirit recolored to #1E1515 with
    /// alphas preserved.)
    func testTheWashFoldsTheCompsBottomGradientExactly() {
        let wash = ImagerySlotContract.Scrim.manifestoWash
        XCTAssertEqual(wash.alpha(at: 1.0), 0.802, accuracy: 1e-9,
                       "bottom edge: 1 − 0.44 × 0.45")
        XCTAssertEqual(wash.alpha(at: 0.902), 0.681, accuracy: 1e-9,
                       "halfway down the gradient band the composite is linear — 0.56 + 0.242/2")
        XCTAssertEqual(wash.alpha(at: 0.804), 0.56, accuracy: 1e-9,
                       "the gradient band begins where the comp's 171px overlay begins (703/874)")
    }

    /// The wash's legibility guarantee, recomputed from the LIVE palette
    /// (the imagery lane's posture — never trusted from a comment): the
    /// manifesto's beat copy is 28pt white uppercase, WCAG LARGE text, and
    /// it must clear AA-large (3:1) over the worst possible photograph — a
    /// pure white one — under the founder's 0.56 wash.
    ///
    /// The closer renders at the SAME 28pt (founder ruling D17 — beat size,
    /// sentence case, weight 400), so it is WCAG LARGE text too, and its
    /// guarantee is the large-text threshold: at 0.84 white it measures
    /// 3.426:1 over the worst case — AA-large PASSES. The tripwire stays
    /// two-sided: if it ever falls below 3.0, the wash no longer clears
    /// AA-large for the closer and D17's classification record at
    /// `.manifestoWash` breaks; if it ever reaches 4.5, the closer clears
    /// AA-normal outright and that record (plus the lane report) is stale
    /// in the other direction.
    func testTheBeatCopyClearsAALargeOverTheWorstPhotograph() {
        func rgb(_ color: UIColor) -> (r: CGFloat, g: CGFloat, b: CGFloat) {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            XCTAssertTrue(color.getRed(&r, green: &g, blue: &b, alpha: &a),
                          "palette constant did not resolve to RGBA")
            return (r, g, b)
        }
        func luminance(_ c: (r: CGFloat, g: CGFloat, b: CGFloat)) -> Double {
            func lin(_ v: CGFloat) -> Double {
                let v = Double(v)
                return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b)
        }
        func contrast(_ a: Double, _ b: Double) -> Double {
            (max(a, b) + 0.05) / (min(a, b) + 0.05)
        }
        func over(_ top: (r: CGFloat, g: CGFloat, b: CGFloat), alpha: Double,
                  base: (r: CGFloat, g: CGFloat, b: CGFloat)) -> (r: CGFloat, g: CGFloat, b: CGFloat) {
            let a = CGFloat(alpha)
            return (top.r * a + base.r * (1 - a),
                    top.g * a + base.g * (1 - a),
                    top.b * a + base.b * (1 - a))
        }

        let espresso = rgb(UIColor(FocusHomePalette.espresso800))
        let white: (CGFloat, CGFloat, CGFloat) = (1, 1, 1)
        // The wash at its thinnest (the flat copy field) over pure white.
        let washAlpha = ImagerySlotContract.Scrim.manifestoWash.alpha(at: 0.4)
        let worstGround = over(espresso, alpha: washAlpha, base: white)
        let groundLuminance = luminance(worstGround)

        // Beat copy: pure white, 28pt — WCAG large text, 3:1.
        let beatContrast = contrast(luminance(white), groundLuminance)
        XCTAssertGreaterThanOrEqual(
            beatContrast, 3.0,
            "28pt white beat copy fails AA-large over the worst photograph at wash \(washAlpha)"
        )

        // The closer: white at 0.84 composites over the ground before it
        // contrasts against it. 28pt per D17 = WCAG large text, so 3:1 is
        // its AA line — and both sides of the band stay pinned.
        let closerInk = over(white, alpha: 0.84, base: worstGround)
        let closerContrast = contrast(luminance(closerInk), groundLuminance)
        XCTAssertGreaterThanOrEqual(
            closerContrast, 3.0,
            "the D17 closer (28pt, large text) fails its AA-large line over the worst photograph — the wash no longer delivers the classification recorded at .manifestoWash"
        )
        XCTAssertLessThan(
            closerContrast, 4.5,
            "the closer now CLEARS AA-normal over the worst case — good news, but the D17 classification record at .manifestoWash and in the lane report is stale; update both"
        )
    }

    /// D17 (founder ruling, delta register second round): the closer renders
    /// at the BEAT copy size. The size is contract, not styling — it is what
    /// makes the closer WCAG LARGE text, which is what the legibility test
    /// above classifies it as; a quiet revert to the comp's 17px would make
    /// that classification false while every contrast number still passed.
    func testTheCloserRendersAtTheBeatSizePerD17() {
        XCTAssertEqual(
            ManifestoFlow.closerPointSize, 28,
            "D17: the closer renders at the beat copy size (28pt) — the comp's 17px is superseded, and below 24pt the closer stops being WCAG large text"
        )
    }
}

// MARK: - The onboarding enum seat

final class ManifestoOnboardingScreenTests: XCTestCase {

    /// The frozen-rawValue rule (navigation uses rawValue ± 1): new cases
    /// append at the tail only. `.manifesto` sits at 22, after
    /// `.charityPicker` (21) — and STAYS there through D14: the re-sequencing
    /// moved its FLOW position (sign-in → manifesto → permissions) entirely
    /// inside nextScreen/previousScreen, which is exactly why the seat and
    /// the wiring must not be conflated. The wiring pins live in
    /// ResequenceRoutingTests below.
    func testManifestoIsFrozenAtTheTailAndSelfChromes() {
        XCTAssertEqual(OnboardingScreen.manifesto.rawValue, 22,
                       "tail append after charityPicker (21) — rawValues are frozen; D14 changed routing, never numbering")
        XCTAssertTrue(OnboardingScreen.manifesto.usesAppChrome,
                      "the surface draws its own chrome (chevron, Skip, dots) — a container overlay would double it")
        XCTAssertFalse(OnboardingScreen.manifesto.showsProgressBar,
                       "the manifesto's progress is its dots, not the config bar")
    }
}

// MARK: - The D14 spine (founder ruling, 2026-08-13 — flow-resequence lane)
//
// Onboarding re-sequenced to the flow board's 01→05 order: Splash (boot
// overlay, not a flow screen) → Threshold (sign-in) → Manifesto →
// Permissions → setup. What is being defended, by name:
//
//   - The WHOLE SPINE, forward and Back, for all three method paths — as
//     walked tables, so any single re-routed edge dies with the screen
//     names in the failure.
//   - The UN-ORPHANING: signIn advances to the manifesto (never straight
//     to permissions — the manifesto-skipped mutant), and the manifesto
//     advances to .familyControls (never holds in place — the re-orphan
//     mutant) and Backs to the threshold (never nil).
//   - Back from the permissions slot lands on the manifesto, not the
//     pre-D14 .theDeal.
//   - Both audit exits (Continue → advance(), Skip → skipAlgorithmAudit())
//     land on the threshold, in lockstep.
//
// The paywall-is-never-skipped pin stays where it has always lived:
// PermissionsRoutingTests.testEveryPathLandsOnThePaywallPastTheOrphaned-
// Notifications. Mutation table in the lane report; every kill was run.
@MainActor
final class ResequenceRoutingTests: XCTestCase {

    /// The forward spine, walked with advance() from the entry, per path.
    /// (signIn's advance is what fires on auth success / the signed-in
    /// forward skip; algorithmAudit's is its Continue.) The walk stops at
    /// .celebration, whose exit is completeOnboarding(), not advance().
    func testForwardWalkFollowsTheD14SpineForEveryPath() {
        // D15 (founder ruling, 2026-08-29): the manifesto is the COLD OPEN —
        // Splash → Manifesto → thesis spine; sign-in advances straight into
        // the permissions sequence.
        let shared: [OnboardingScreen] = [
            .manifesto, .thesis, .problem, .tagline, .howItWorks, .redirect,
            .pathConcrete, .theDeal, .algorithmAudit, .signIn,
            .familyControls, .appSelection,
        ]
        let table: [(TitheMethod, [OnboardingScreen])] = [
            (.future,    shared + [.amount, .linkAccounts, .paywall, .startingSchedule, .celebration]),
            (.wellbeing, shared + [.fitnessConfig, .paywall, .startingSchedule, .celebration]),
            (.cause,     shared + [.amount, .charityPicker, .paywall, .startingSchedule, .celebration]),
        ]
        for (method, expected) in table {
            let state = OnboardingState()
            state.selectedMethod = method
            state.currentScreen = .manifesto
            var walked: [OnboardingScreen] = [state.currentScreen]
            while state.currentScreen != .celebration && walked.count <= expected.count {
                state.advance()
                walked.append(state.currentScreen)
            }
            XCTAssertEqual(walked, expected,
                           "\(method): the forward spine must be the D14 board order")
        }
    }

    /// The Back spine, walked with goBack() from the paywall to the entry,
    /// per path. Asserts the audit is skipped over (signIn → theDeal), the
    /// cut .intent is skipped (howItWorks → tagline), and no dead branch
    /// (.notifications, .healthKitPriming, .kycCollection) is ever visited.
    /// This pins the TABLE, not the UI: it includes defensive edges no UI
    /// walks — the manifesto is a one-way gate (nothing on the surface
    /// calls goBack()), so its manifesto → signIn row is exercised here
    /// only programmatically.
    func testBackWalkMirrorsTheD14SpineForEveryPath() {
        // D15: the manifesto is a one-way gate at the very top — Back stops
        // at .thesis and never re-enters it.
        let sharedTail: [OnboardingScreen] = [
            .appSelection, .familyControls, .signIn, .theDeal,
            .pathConcrete, .redirect, .howItWorks, .tagline, .problem, .thesis,
        ]
        let table: [(TitheMethod, [OnboardingScreen])] = [
            (.future,    [.paywall, .linkAccounts, .amount] + sharedTail),
            (.wellbeing, [.paywall, .fitnessConfig] + sharedTail),
            (.cause,     [.paywall, .charityPicker, .amount] + sharedTail),
        ]
        for (method, expected) in table {
            let state = OnboardingState()
            state.selectedMethod = method
            state.currentScreen = .paywall
            var walked: [OnboardingScreen] = [state.currentScreen]
            while state.currentScreen != .thesis && walked.count <= expected.count {
                state.goBack()
                walked.append(state.currentScreen)
            }
            XCTAssertEqual(walked, expected,
                           "\(method): the Back spine must mirror the D14 board order")
            state.goBack()
            XCTAssertEqual(state.currentScreen, .thesis,
                           "\(method): .thesis is the entry — goBack() there is a no-op")
        }
    }

    /// D15: sign-in advances straight into the permissions sequence — the
    /// manifesto already happened at the cold open. The pre-D15 signIn →
    /// manifesto edge is the mutant now.
    func testSignInAdvancesStraightToPermissions() {
        for method in TitheMethod.allCases {
            let state = OnboardingState()
            state.selectedMethod = method
            state.currentScreen = .signIn
            state.advance()
            XCTAssertEqual(state.currentScreen, .familyControls,
                           "\(method): the threshold advances into the permissions sequence (D15)")
            XCTAssertNotEqual(state.currentScreen, .manifesto,
                              "\(method): re-entering the manifesto after sign-in is the mutant D15 forbids")
        }
    }

    /// D15: the manifesto is the cold open — advance() lands on the thesis
    /// (never holds in place, never the pre-D15 .familyControls), and Back
    /// is a no-op (nothing precedes the open).
    func testManifestoAdvancesToTheThesisAndBackIsANoOp() {
        let state = OnboardingState()
        state.currentScreen = .manifesto
        state.advance()
        XCTAssertEqual(state.currentScreen, .thesis,
                       "the manifesto opens the app and hands off to the thesis (D15)")
        XCTAssertNotEqual(state.currentScreen, .familyControls,
                          "the pre-D15 manifesto → permissions edge is the mutant now")
        let atOpen = OnboardingState()
        atOpen.currentScreen = .manifesto
        atOpen.goBack()
        XCTAssertEqual(atOpen.currentScreen, .manifesto,
                       "nothing precedes the cold open — goBack() is a no-op")
    }

    func testBackFromThePermissionsSlotLandsOnTheThreshold() {
        let state = OnboardingState()
        state.currentScreen = .familyControls
        state.goBack()
        XCTAssertEqual(state.currentScreen, .signIn,
                       "Back from the permissions slot is the Threshold (D15) — .manifesto is the pre-D15 mapping, .theDeal the pre-D14 one")
    }

    /// Both audit exits land on the threshold, in lockstep: Continue routes
    /// through advance() (the nextScreen table), Skip through
    /// skipAlgorithmAudit() (a direct assignment that bypasses it). A
    /// re-sequencing that updates one and not the other dies here.
    func testBothAuditExitsLandOnTheThreshold() {
        let continued = OnboardingState()
        continued.currentScreen = .algorithmAudit
        continued.advance()
        XCTAssertEqual(continued.currentScreen, .signIn,
                       "the audit's Continue lands on the threshold — sign-in now precedes manifesto and permissions")

        let skipped = OnboardingState()
        skipped.currentScreen = .algorithmAudit
        skipped.skipAlgorithmAudit()
        XCTAssertEqual(skipped.currentScreen, .signIn,
                       "the audit's Skip lands on the same screen as its Continue — the two exits must never diverge")
    }
}

// MARK: - Task 19: chrome restyle off the June suede (2026-09-02)
//
// ManifestoView.swift moved off its suede-era chrome (the comp-cream
// #EDE7D3 constant; a private per-file grain-tiling pass) onto the
// statement-world TitheDark grammar (`ExitGateGrain`, `TitheDark.ink`, the
// `ctaLabel17` primary-pill convention) — chrome only. Beat copy,
// sequencing, the Skip target, dot behavior, and the R-V2-1 "Continue"
// ctaFinal pin are untouched, and remain covered by
// `ManifestoCopyTests`/`ManifestoFlowTests` above without modification.
// The `.manifestoWash` scrim contract is untouched too (a judgment call,
// documented at `ManifestoView.swift`'s own file header) and stays pinned
// exactly as before by `ManifestoSlotContractTests`.
//
// Source-scanned rather than render-tested, per the house convention
// (`CoreLoopCopySupport.sourceFile`, `CoreLoopCopyTests.swift`) — reused
// directly rather than re-declared (no test-utilities target, but this
// helper is already `internal` and lives in the same test target).
final class ManifestoChromeRestyleTests: XCTestCase {

    private func source() throws -> String {
        try CoreLoopCopySupport.sourceFile("Tithe/Screens/ManifestoView.swift")
    }

    /// Ground/chrome-token source-scan: no suede color token survives the
    /// restyle. `"SuedeGrain"` (the bundled texture ASSET name, not a color
    /// token) is deliberately excluded from the banned list — `ExitGateGrain`
    /// still tiles that asset, the same as every other TitheDark screen's
    /// grain (see the file header's GRAIN note); banning the asset name
    /// would fail against the house's own shared grain component, not catch
    /// a suede regression.
    ///
    /// M8 (mutation-verified, see the file-header mutant table above):
    /// reintroducing `TitheSuedeBackground` into `ManifestoView.swift` kills
    /// this test; reverted immediately after the observed failure.
    func testNoSuedeGroundTokenRemains() throws {
        let src = try source()
        let bannedTokens = [
            "TitheSuedeBackground",
            "TitheColors.suedePowder",
            "TitheColors.suedeWash",
            "EDE7D3",
        ]
        for token in bannedTokens {
            XCTAssertFalse(
                src.contains(token),
                "ManifestoView.swift must carry no suede ground/chrome token — found \"\(token)\""
            )
        }
    }

    /// Chrome-token pin: the restyled chrome actually reads off the
    /// statement-world tokens the plan names, not merely the absence of the
    /// retired ones.
    func testChromeReadsTheStatementWorldTokens() throws {
        let src = try source()
        let requiredTokens = [
            "TitheDark.ink",        // chromeInk: Skip, prev chevron, dots, outline CTA
            "TitheDark.blue",       // filled CTA fill
            "TitheDark.inkOnBlue",  // filled CTA ink
            "TitheDark.hairline",   // outline CTA border
            "TitheType.ctaLabel17",
            "TitheType.Tracking.ctaLabel17",
            "ExitGateGrain()",
        ]
        for token in requiredTokens {
            XCTAssertTrue(
                src.contains(token),
                "ManifestoView.swift must chrome through \"\(token)\" per the Task 19 restyle"
            )
        }
    }

    /// The private per-file grain reimplementation is gone — `body` composes
    /// the shared component instead of re-tiling the texture itself.
    func testThePrivateGrainPassIsRetired() throws {
        let src = try source()
        XCTAssertFalse(
            src.contains("private var grain:"),
            "the bespoke grain pass should be gone — body composes ExitGateGrain() directly"
        )
    }
}
