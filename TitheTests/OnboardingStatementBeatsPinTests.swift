import XCTest
import UIKit
import SwiftUI
@testable import Tithe

// MARK: - OnboardingStatementBeatsPinTests
//
// Redesign Phase 2 (`_claude_code/screens/02-onboarding.md`) — the 8 statement-beat screens:
// `manifesto`, `thesis`, `problem`, `tagline`, `howItWorks`, `fork`, `pathConcrete`, `theDeal`.
// Byte-verbatim copy pins (source-scan, matching `GateScreenTimeScreenPinTests`' convention —
// each screen's `Copy` enum is `private`), the router-resolution pins, the fork path ORDER pin,
// and the `theDeal` fact-cell STRUCTURE mutant this phase's assignment specifically calls for.
final class OnboardingStatementBeatsPinTests: XCTestCase {

    private enum SourceScanError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from): return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    private static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SourceScanError.rootNotFound(filePath)
    }

    // MARK: - 1 · Router resolution (Phase 2's 8 new nodes)

    func testAllEightNodesResolveToTheirOwnCase() {
        XCTAssertEqual(DebugScreenRouter.resolve("manifesto"), .manifesto)
        XCTAssertEqual(DebugScreenRouter.resolve("thesis"), .thesis)
        XCTAssertEqual(DebugScreenRouter.resolve("problem"), .problem)
        XCTAssertEqual(DebugScreenRouter.resolve("tagline"), .tagline)
        XCTAssertEqual(DebugScreenRouter.resolve("howItWorks"), .howItWorks)
        XCTAssertEqual(DebugScreenRouter.resolve("fork"), .fork)
        XCTAssertEqual(DebugScreenRouter.resolve("pathConcrete"), .pathConcrete)
        XCTAssertEqual(DebugScreenRouter.resolve("theDeal"), .theDeal)
    }

    /// Named mutant target: swapping any one of the 8 `case .manifesto: return .manifesto`-style
    /// arms in `DebugScreenRouter.resolve(_:)` for `.notYetRebuilt` fails the corresponding
    /// assertion above. Verified this task for `.theDeal` (reverted, re-verified green) — see
    /// the phase report.

    // MARK: - 2 · thesis / tagline (single headline, no sub)

    func testThesisHeadlineIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/ThesisScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "Your attention has a price.""#))
    }

    func testTaglineHeadlineIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/TaglineScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "With Tithe, you get to set the price.""#))
    }

    // MARK: - 3 · problem (headline + sub)

    /// Retargeted 2026-09-02 (`batch1-residual-diagnosis.md` Part 2): the headline now carries
    /// embedded `\n` at the reference's own measured break points (T6's `heroLine` precedent) —
    /// same words, same order, same punctuation as before, only the wrap is now pinned literally
    /// instead of left to `Text`'s greedy wrap. Named mutant: stripping any one embedded `\n`
    /// (collapsing two lines back into one) fails this pin.
    func testProblemCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/ProblemScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "Every app was\ndesigned by\nsomeone who\nprofits when\nyou stay.""#))
        // 2026-09-03 (Phase 8 Task 0c). The sub gained an embedded break at the
        // reference's own measured wrap point, the same layout treatment this
        // screen's HEADLINE has carried since Phase 2 and for the same measured
        // reason (`text-wrap: pretty`, which SwiftUI has no equivalent for).
        // The WORDS are unchanged, which is what "byte verbatim" protects, so
        // the pin asserts both: the exact literal INCLUDING the break, and the
        // words with the break removed.
        XCTAssertTrue(source.contains(#"static let sub = "They set the price. You have been\npaying it.""#))
        // …and the SENTENCE, read back out of the same source with the escape
        // sequence collapsed, so the words are pinned independently of where
        // the break sits.
        guard let range = source.range(of: #"static let sub = "[^"]*""#, options: .regularExpression) else {
            return XCTFail("ProblemScreen no longer declares `static let sub`")
        }
        let literal = String(source[range])
            .replacingOccurrences(of: #"static let sub = ""#, with: "")
            .replacingOccurrences(of: "\\n", with: " ")
        XCTAssertEqual(String(literal.dropLast()),
                       "They set the price. You have been paying it.",
                       "the break is a wrap decision; the sentence itself must not drift")
    }

    // MARK: - 4 · 09 How it works, her board (register §T addendum 69)
    //
    // Replaces the prototype 09's pin ("How it works." and the three numbered sentences), retired
    // 2026-10-09 by her ruling A1: her board's 09 words, FINAL as P-196 to P-202.

    /// *** NAMED MUTANT `howitworks-old-copy` (the old headline back): dies. ***
    func testHowItWorksIsHerBoardsWordsVerbatim() {
        typealias C = HowItWorksScreen.Copy
        XCTAssertEqual(C.headline, "How Tithe works.")
        XCTAssertEqual(C.steps.map(\.number), ["01", "02", "03"])
        XCTAssertEqual(C.steps.map(\.label), ["SET", "PROTECT", "REDIRECT"])
        XCTAssertEqual(C.steps.map(\.line), [
            "Choose what to protect and what stepping away is worth.",
            "Tithe protects that time from the apps you chose.",
            "Step away early, and your Tithe moves toward what you value.",
        ])
        XCTAssertEqual(C.cta, "Continue")
        XCTAssertNotNil(UIImage(named: C.photo), "her board's 09 photo (t3-09-v2) is in the catalog")
        XCTAssertNotEqual(C.photo, ManifestoScreen.Copy.beats[1].photo, "09 never repeats beat 2's photo")
    }

    /// *** NAMED MUTANTS `howitworks-solid-pill` (style `.primary`) and `howitworks-spine-chrome`
    /// (`TitheOnboardingSpineChrome` back, with its monogram): each dies. ***
    func testHowItWorksDrawsHerBoardsChromeAndPill() throws {
        let src = RedesignSourceScan.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HowItWorksScreen.swift"))
        XCTAssertTrue(src.contains("TithePillButton(Copy.cta, style: .glass, action: primaryAction)"))
        XCTAssertFalse(src.contains("TitheOnboardingSpineChrome("), "her board's 09 draws no monogram")
        XCTAssertFalse(src.contains("TitheStatementScreen("), "the opening's frame, not the flat statement scrim")
        XCTAssertEqual(HowItWorksScreen.progressFraction, 5.0 / 16.0, accuracy: 0.0001,
                       "the spine's own (index + 1) / 16 at index 4: her board's 31%")
    }

    // MARK: - 5 · fork — headline/sub copy AND the path ORDER pin (Future → Fitness → Philanthropy)

    func testForkCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/ForkScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "What do you value?""#))
        XCTAssertTrue(source.contains(#"static let sub = "This sets where your Tithe goes. You can change it later.""#))
    }

    /// "in this order and never another" — `screens/02-onboarding.md`'s own words. Named mutant
    /// (verified this task): reordering `RedesignOnboardingPath`'s cases (e.g. Fitness before
    /// Future) fails this pin, since `ForkScreen`'s `pathCells` renders `allCases` directly —
    /// reverted, re-verified green.
    func testPathOrderIsFutureFitnessPhilanthropy() {
        XCTAssertEqual(RedesignOnboardingPath.allCases, [.future, .fitness, .philanthropy])
    }

    /// Named mutant target (2026-09-02, `batch1-residual-diagnosis.md` Part 3): fork's pathCells
    /// residual was a compounding double-application of two additive nudges —
    /// `ForkScreen.Metrics.gap` (VStack spacing before AND after `pathCells`) plus
    /// `TithePathCell.Metrics.groupTopMargin` stacking ~11pt above the reference. Fixed in one
    /// place: `groupTopMargin` reverted to the literal spec value (8, was 14) since
    /// `ForkScreen.Metrics.gap` already does double duty as the primary spacer. This pin asserts
    /// that value directly — restoring the double-nudge (bumping `groupTopMargin` back to 14)
    /// fails it.
    func testForkPathCellGroupTopMarginIsNotDoubleNudged() throws {
        let source = try Self.sourceFile("Tithe/Components/Redesign/OnboardingContentBlocks.swift")
        XCTAssertTrue(source.contains("static let groupTopMargin: CGFloat = 8"))
    }

    /// Named mutant target (2026-09-03, `cross-screen-diagnosis.md` Part C·1): the OTHER
    /// additive delta `batch1-residual-diagnosis.md` flagged above the pathCells block —
    /// `TithePathCell.Metrics.gap` (inter-cell spacing) — was left at `14` when
    /// `groupTopMargin` was reverted above, a +5pt/gap x 2 gaps = +10pt leftover excess
    /// (measured: `fork`'s own Future-cell-top sat 12.0pt too high, cell height itself
    /// already correct). Reverted to the literal spec value (9, was 14) — the second of the
    /// two named places, fixed here rather than compounding on `groupTopMargin` again.
    /// Restoring the leftover nudge (bumping `gap` back to 14) fails this pin.
    func testPathCellInterCellGapIsNotDoubleNudged() throws {
        let source = try Self.sourceFile("Tithe/Components/Redesign/OnboardingContentBlocks.swift")
        XCTAssertTrue(source.contains("static let gap: CGFloat = 9 "))
    }

    func testPathCellCopyIsByteVerbatim() {
        XCTAssertEqual(RedesignOnboardingPath.future.name, "Future")
        XCTAssertEqual(RedesignOnboardingPath.future.line, "Your Tithe invests into your own financial future.")
        XCTAssertEqual(RedesignOnboardingPath.fitness.name, "Fitness")
        XCTAssertEqual(RedesignOnboardingPath.fitness.line, "Your Tithe is repaid in movement.")
        XCTAssertEqual(RedesignOnboardingPath.philanthropy.name, "Philanthropy")
        XCTAssertEqual(RedesignOnboardingPath.philanthropy.line, "Your Tithe goes to a worthy cause.")
    }

    // MARK: - 6 · pathConcrete — headline + per-path sub table

    func testPathConcreteCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/PathConcreteScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "Nothing is lost.""#))
        XCTAssertTrue(source.contains(#"case .future: return "Twenty-five dollars leaves the feed and lands in your savings.""#))
        XCTAssertTrue(source.contains(#"case .fitness: return "Step away early and the time is repaid in movement.""#))
        XCTAssertTrue(source.contains(#"case .philanthropy: return "Twenty-five dollars goes to the cause you name.""#))
    }

    // MARK: - 7 · theDeal — headline + the fact-cell STRUCTURE mutant

    func testTheDealHeadlineIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/TheDealScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "Your Tithe.""#))
    }

    /// Named mutant target (the assignment's own required one — "theDeal fact-cell structure"):
    /// each path's 3 rows are a fixed table (`Copy.dealCells(for:)`), not per-path duplicated
    /// markup. This pin asserts every row's exact key/value pair for all three paths, so
    /// swapping any one row between paths (e.g. Fitness's own "If you step away early" landing
    /// under Future) fails immediately. Verified this task: swapped Fitness's second row's value
    /// for Future's own ("Only if you end early") — failed `testFitnessDealCellsAreByteVerbatim`
    /// — reverted, re-verified green.
    func testFutureDealCellsAreByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/TheDealScreen.swift")
        XCTAssertTrue(source.contains(#".init(key: "You set the value", value: "$25", style: .money)"#))
        XCTAssertTrue(source.contains(#".init(key: "You move it", value: "Only if you end early", style: .sentence)"#))
        XCTAssertTrue(source.contains(#".init(key: "Tithe verifies", value: "And never touches your money", style: .sentence)"#))
    }

    func testPhilanthropyDealCellsAreByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/TheDealScreen.swift")
        // "(Philanthropy's second key reads 'You give it yourself'.)" — the ONE row that
        // differs from Future's own table.
        XCTAssertTrue(source.contains(#".init(key: "You give it yourself", value: "Only if you end early", style: .sentence)"#))
    }

    func testFitnessDealCellsAreByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/TheDealScreen.swift")
        XCTAssertTrue(source.contains(#".init(key: "You name the movement", value: "Before you start reclaiming", style: .sentence)"#))
        XCTAssertTrue(source.contains(#".init(key: "It is carried", value: "If you step away early", style: .sentence)"#))
        XCTAssertTrue(source.contains(#".init(key: "You deliver it", value: "On your own word", style: .sentence)"#))
    }

    // MARK: - 8 · the opening — her board 01–05 (register §T addenda 30, 67, 68)
    //
    // Replaces the prototype opening's pins (old copy, Skip, segmented weights), retired 2026-10-09:
    // her board supersedes the prototype node they pinned (addendum 30). Plan
    // `.planning/plans/2026-10-09-the-opening-01-05.md`.

    func testTheOpeningIsHerHandoffWordsVerbatim() {
        XCTAssertEqual(ManifestoScreen.Copy.beats.map(\.headline), [
            "Your attention has a price.",
            "The world profits from your attention every day.",
            "Tithe puts the power back in your pocket.",
            "Where your attention goes, its value follows.",
            "Now, you decide.",
        ])
        XCTAssertEqual(ManifestoScreen.Copy.beats.map(\.sub), [
            "For once, you get to set it.",
            "The longer you stay, the more valuable it becomes.",
            "Your attention is one of the most valuable assets you own. Put more of it toward what makes your life richer.",
            "What you give it to gets more of you.",
            "What your time is for, and where the value goes if you step away.",
        ])
        XCTAssertEqual(ManifestoScreen.Copy.continueCTA, "Continue")
        XCTAssertEqual(ManifestoScreen.Copy.finalCTA, "Set the terms")
    }

    func testTheOpeningHasHerFivePhotos() {
        XCTAssertEqual(ManifestoScreen.Copy.beats.map(\.photo), (1...5).map { "onboardingBeat\($0)" })
        for name in ManifestoScreen.Copy.beats.map(\.photo) {
            XCTAssertNotNil(UIImage(named: name), "\(name) is in the asset catalog")
        }
    }

    /// *** NAMED MUTANT `opening-old-chrome` (the wordmark, Skip or grain drawn again): dies. ***
    func testTheOldOpeningIsGone() throws {
        let src = RedesignSourceScan.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/ManifestoScreen.swift"))
        for gone in ["For those who know", "Skip", "TitheWordmark(", "GrainLayer(", "entryRise", ".offset(y:"] {
            XCTAssertFalse(src.contains(gone), "\(gone) left the opening (her ruling, addendum 30)")
        }
    }

    /// *** NAMED MUTANT `opening-cta-style` (beat 5 quiet, or 1–4 glass): dies. ***
    func testTheOpeningsPillsAreTheBoards() throws {
        let src = RedesignSourceScan.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/ManifestoScreen.swift"))
        XCTAssertTrue(src.contains("style: isLastBeat ? .glass : .quietTone"))
    }

    func testTheOpeningsLayoutIsTheBoards() {
        typealias M = ManifestoScreen.Metrics
        // Board 170 and 18, plus the sub's CSS half-leading (19 × 0.38 / 2), review row 15.
        XCTAssertEqual(M.textInset, 28); XCTAssertEqual(M.subHalfLeading, 3.61)
        XCTAssertEqual(M.textBottom, 170 + 3.61, accuracy: 0.001); XCTAssertEqual(M.subGap, 18 + 3.61, accuracy: 0.001)
        // 30ch at 19pt, from the face's own "0" (review row 10). Neue Haas's "0" makes it ~353pt, wider
        // than the 346pt column, so on a 402pt screen the column sets the sub's measure, as on her board.
        let zero = ("0" as NSString).size(withAttributes: [.font: ManifestoScreen.subFont]).width
        XCTAssertEqual(M.subMaxWidth, 30 * zero, accuracy: 0.001)
        XCTAssertGreaterThan(M.subMaxWidth, 313)
        XCTAssertEqual(M.ctaInset, 24); XCTAssertEqual(M.ctaBottom, 34); XCTAssertEqual(M.ctaDotsGap, 14)
        XCTAssertEqual(M.dotActiveWidth, 20); XCTAssertEqual(M.dotSize, 6); XCTAssertEqual(M.dotGap, 8)
        XCTAssertEqual(M.dotInactiveOpacity, 0.34); XCTAssertEqual(M.dotRowHeight, 20)
        XCTAssertEqual(M.topScrimHeight, 140)
        XCTAssertEqual(M.bottomScrimStops.map(\.opacity), [0.92, 0.72, 0])
        XCTAssertEqual(M.bottomScrimStops.map(\.location), [0, 0.38, 0.70])
    }

    // MARK: - 8b · the opening's review round (REVIEW.md rows 3, 4, 6, 9, 13; addendum 69)

    /// *** NAMED MUTANT `opening-entry-beat` (`beatCount - 2`): dies. ***
    func testTheOpeningEntersAtBeatFiveOnlyOnABackAndClampsAnyBeat() throws {
        XCTAssertEqual(ManifestoScreen.entryBeat(afterBack: true), 4)
        XCTAssertEqual(ManifestoScreen.entryBeat(afterBack: false), 0)
        XCTAssertEqual(ManifestoScreen.clampedBeat(-3), 0)
        XCTAssertEqual(ManifestoScreen.clampedBeat(2), 2)
        XCTAssertEqual(ManifestoScreen.clampedBeat(9), 4)
        let container = RedesignSourceScan.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift"))
        XCTAssertTrue(container.contains("initialBeat: ManifestoScreen.entryBeat(afterBack: state.lastNavigationWasBack)"))
    }

    /// Her board pans beat 1 by `view.x = 52.62` (`user-map.json`, `image-slot.js`'s rule).
    /// *** NAMED MUTANT `opening-crop-centred` (beat 1's `focusX` back to 0): dies. ***
    func testBeatOneIsPannedAsHerBoardPansIt() {
        let photo = CGSize(width: 804, height: 536)
        XCTAssertEqual(ManifestoScreen.Copy.beats[0].focusX, 52.62)
        for beat in ManifestoScreen.Copy.beats.dropFirst() { XCTAssertEqual(beat.focusX, 0) }
        XCTAssertEqual(ManifestoScreen.cropOffset(focusX: 52.62, frame: CGSize(width: 402, height: 874), imageSize: photo),
                       211.53, accuracy: 0.1)
        // The board's clamp: never past the photo's edge.
        let se = CGSize(width: 375, height: 667)
        let limit = (photo.width * (se.height / photo.height) - se.width) / 2
        XCTAssertLessThanOrEqual(ManifestoScreen.cropOffset(focusX: 52.62, frame: se, imageSize: photo), limit)
        XCTAssertEqual(ManifestoScreen.cropOffset(focusX: 500, frame: se, imageSize: photo), limit, accuracy: 0.001)
    }

    /// Her board's `text-wrap: pretty`, measured by SwiftUI (the engine that draws it): beat 2 never ends
    /// on "day." alone and keeps its line count; beat 4 already ends on two words and is left alone.
    /// *** NAMED MUTANT `opening-wrap-greedy` (`prettyWidth` returns the measure): dies. ***
    @MainActor
    func testTheOpeningWrapsAsHerBoardDoes() {
        let measure: CGFloat = 402 - 2 * 28
        func heights(_ text: String) -> (Int, CGFloat) -> CGFloat {
            { index, width in
                let shown = index == 0 ? text : PrettyWrap.withoutLastWord(text)
                return UIHostingController(rootView: ManifestoScreen.headline(shown, first: false))
                    .sizeThatFits(in: CGSize(width: width, height: .greatestFiniteMagnitude)).height
            }
        }
        let beat2 = heights(ManifestoScreen.Copy.beats[1].headline)
        let width2 = PrettyWrap.prettyWidth(measure: measure, height: beat2)
        XCTAssertLessThan(width2, measure, "greedy leaves \"day.\" alone at 346pt, so the measure narrows")
        XCTAssertEqual(beat2(0, width2), beat2(0, measure), accuracy: 0.5, "the same number of lines")
        XCTAssertEqual(beat2(0, width2), beat2(1, width2), accuracy: 0.5, "no word alone on the last line")
        let beat4 = heights(ManifestoScreen.Copy.beats[3].headline)
        XCTAssertEqual(PrettyWrap.prettyWidth(measure: measure, height: beat4), measure,
                       "a wrap that already ends on two words is left alone (pretty, not balance)")
    }

    /// Review rows 9 and 13: taps during the dissolve are ignored; the dots do not animate.
    /// *** NAMED MUTANTS `opening-double-tap` (the guard removed from `advance()`) and
    /// `opening-dots-move` (the `.transaction` removed): each dies. ***
    func testTheOpeningIgnoresTapsMidDissolveAndItsDotsDoNotMove() throws {
        let src = RedesignSourceScan.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/ManifestoScreen.swift"))
        let advance = try XCTUnwrap(src.range(of: "private func advance() {"))
        XCTAssertTrue(src[advance.upperBound...].prefix(80).contains("guard dissolveFinished else { return }"))
        XCTAssertTrue(src.contains(".transaction { $0.animation = nil }"))
    }

    // MARK: - 9 · Router-only boundary — none of these 8 files may touch OnboardingState
    //
    // Scoped to CODE, not doc comments: several of these files' own header comments explain the
    // router-only boundary in prose (e.g. "No `OnboardingState` file touched"), which a naive
    // whole-file `.contains(...)` check would flag as a false violation of the very thing it is
    // documenting. Strips `//` line comments first — same technique
    // `DebugScreenRouterPinTests`'s own comment-stripping pins use — so this only catches an
    // actual reference in executable code. Caught for real this task: `ThesisScreen.swift`'s own
    // header comment failed the naive (pre-strip) version of this pin; not a real violation,
    // fixed by scoping the check, not by weakening what it verifies.

    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }

    func testNoScreenFileReferencesOnboardingStateOrSelectedMethod() throws {
        let files = [
            "Tithe/Screens/Redesign/ManifestoScreen.swift",
            "Tithe/Screens/Redesign/ThesisScreen.swift",
            "Tithe/Screens/Redesign/ProblemScreen.swift",
            "Tithe/Screens/Redesign/TaglineScreen.swift",
            "Tithe/Screens/Redesign/HowItWorksScreen.swift",
            "Tithe/Screens/Redesign/ForkScreen.swift",
            "Tithe/Screens/Redesign/PathConcreteScreen.swift",
            "Tithe/Screens/Redesign/TheDealScreen.swift",
        ]
        for file in files {
            let code = Self.codeOnly(try Self.sourceFile(file))
            XCTAssertFalse(code.contains("OnboardingState"), "\(file) must not reference OnboardingState in code")
            XCTAssertFalse(code.contains("selectedMethod"), "\(file) must not reference selectedMethod in code")
        }
    }
}
