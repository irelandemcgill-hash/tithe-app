import XCTest
@testable import Tithe

// MARK: - NodePairIdentityPinTests
//
// Phase 9a Task 0(c). `phase8-report.md` §6.3 reported three node PAIRS that
// "render identically in the build while their references differ", and filed
// them as state-variant defects to be fixed by driving the real difference from
// state. Phase 9a MEASURED all three, and the finding does not survive contact
// with the pixels: in every case the two references are the SAME PICTURE, and
// the build is right to render them the same.
//
// THE MEASUREMENTS (each reference cropped to its own frame border box first —
// see `compare.mjs`'s crop block, since two of these six references carry their
// capture lip on opposite ends):
//
//   sessionActive / shield
//       ZERO differing pixels. Not "close": the two cropped references are
//       pixel-identical over all 804 x 1748. Their PNG files hash differently
//       only because the encoder wrote different metadata.
//       The build's two shots DO differ, by 0.192%, and that difference is
//       confined entirely to the 860-880pt band — it is the iOS home indicator
//       caught at two stages of its own auto-fade, not app content. Both nodes
//       still score the identical 1.66% against the identical reference.
//
//   sessionSetup / sessionSetupDark
//       Pixel-identical from 40pt to 836pt — 796 of the frame's 874 points.
//       The only differing bands are 0-40pt and 840-880pt: the system status
//       bar and the home indicator, offset by about 1pt between the two
//       captures. No app content differs anywhere.
//
//   amountCause / amountFuture
//       1.08% differing, and every differing band was cropped and read: the
//       headline, the sub, the $10/$200 rail labels and the -/+ controls are
//       the same glyphs at the same positions, offset by about 1pt. No band
//       contains different content. This is what the ground truth says too:
//       `Tithe Prototype.dc.html:1162-1176` is a SINGLE
//       `case 'amountFuture': case 'amountCause': return { … }` block with no
//       per-node branch in it at all.
//
// So the pins below hold the pairs TOGETHER rather than pulling them apart.
// They exist because the Phase 8 finding is written down in the ledger, and the
// obvious way to act on it — fork the view so the two nodes can differ — would
// be a regression that the diff numbers would not obviously catch (both nodes
// would still be near their references).
//
// Named mutant (Phase 9a): `case .sessionActive, .shield:` in
// `DebugScreenRouter.swift` split into two cases with different fixtures —
// verified to fail `testSessionActiveAndShieldAreOneRouterCaseAndNotAFork`,
// then restored byte-identical (`diff` recorded in the Phase 9a report).
final class NodePairIdentityPinTests: XCTestCase {

    private enum SourceError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from):
                return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    private static func repositoryFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SourceError.rootNotFound(filePath)
    }

    // MARK: - 1 · sessionActive / shield are ONE router case

    /// Their references are pixel-identical, so there is nothing for a second
    /// case to express. One case, one construction: a fork here could only add
    /// a difference the ground truth does not have.
    func testSessionActiveAndShieldAreOneRouterCaseAndNotAFork() throws {
        let router = try Self.repositoryFile("Tithe/Debug/DebugScreenRouter.swift")

        XCTAssertTrue(
            router.contains("case .sessionActive, .shield:"),
            "sessionActive and shield share one router case — their references are "
            + "pixel-identical (0 differing px over 804x1748), so any per-node branch would "
            + "invent a difference the ground truth does not have"
        )
        XCTAssertEqual(
            router.components(separatedBy: "ShieldScreen(").count - 1, 1,
            "exactly one ShieldScreen construction serves both nodes"
        )
    }

    // MARK: - 2 · sessionSetup / sessionSetupDark are one view driven by state

    /// `06-SCREEN-INDEX.md`'s cross-section rule: build the base surface once
    /// and drive the variant from state. The measurement above is why the
    /// variant carries no visual difference to drive — 796 of 874 points are
    /// pixel-identical and the rest is system chrome.
    func testSessionSetupVariantsAreOneViewAndAgreeOnEveryStringTheyDrive() {
        let variants = SessionSetupScreen.Variant.allCases
        XCTAssertEqual(variants.count, 2, "sessionSetup and sessionSetupDark, and nothing else")

        let labels = Set(variants.map(\.ctaLabel))
        XCTAssertEqual(
            labels, ["Start reclaiming"],
            "`Tithe Commit Flow.dc.html:137` and `SetTermsADark.dc.html:533` pass the same "
            + "cta label; the references agree, so the two variants must not diverge on it"
        )
    }

    // MARK: - 3 · amountFuture / amountCause go through one picker

    /// The prototype has no per-node branch at all
    /// (`Tithe Prototype.dc.html:1162-1163`, two `case` labels falling into one
    /// object), and the references show one picture. Both screens must
    /// therefore be thin call sites of the SHARED `AmountPickerScreen`, never
    /// two hand-built pickers that could drift apart silently.
    func testBothAmountScreensAreCallSitesOfTheOneSharedPicker() throws {
        let source = try Self.repositoryFile("Tithe/Screens/Redesign/AmountFutureScreen.swift")

        XCTAssertEqual(
            source.components(separatedBy: "AmountPickerScreen(").count - 1, 2,
            "amountFuture and amountCause are two call sites of one picker"
        )
        // Exactly two public screens plus the one private picker they share.
        // A fourth `struct Amount…` in this file would be a fork.
        XCTAssertEqual(
            source.components(separatedBy: "\nstruct Amount").count - 1, 2,
            "exactly two screen types — a third would be a fork"
        )
        XCTAssertEqual(
            source.components(separatedBy: "\nprivate struct AmountPickerScreen").count - 1, 1,
            "and exactly one private picker behind them both"
        )
        // The four values that make the picture. If a later edit gives either
        // node its own range or step, the two nodes stop being one picture.
        // Ruling B1 (plan `2026-09-10-redesign-branches.md`, Task 2) unified the amount clamp:
        // both call sites now read their bounds from `RedesignAmountPolicy.titheBounds` (itself
        // derived from `TitheAmountPolicy.floor`/`cap`) instead of the literal `10`/`200`.
        // Ruling S4 narrows this pin to the bounds expression actually in the file, rather than
        // dropping it, so it still proves both screens are call sites of the one shared picker
        // with identical bounds.
        for shared in [
            "min: RedesignAmountPolicy.titheBounds.min, max: RedesignAmountPolicy.titheBounds.max, step: 5",
            "minLabel: \"$10\", maxLabel: \"$200\"",
        ] {
            XCTAssertEqual(
                source.components(separatedBy: shared).count - 1, 2,
                "both nodes carry the same `\(shared)` — the reference pair shows one rail"
            )
        }
    }
}
