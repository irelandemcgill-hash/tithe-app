import XCTest

// MARK: - RedesignDiffToolPinTests
//
// Phase 7 Task 0(a). `tools/redesign-diff/` is the TRACKED mirror of the
// redesign visual gate's two scripts; the canonical copies live in the design
// drop (`_claude_code/tools/`), which `.gitignore:42` excludes from this
// repository. `lineheight-round-report.md` §Concerns 5 flagged that the
// program's own gate tool was untracked, so a reported percentage could not be
// reproduced from anything in git.
//
// These pins read ONLY files inside this repository. They cannot see the drop —
// byte-parity with the drop is `tools/redesign-diff/verify-parity.sh`'s job,
// and the README says so. What they CAN do, and what they exist for, is stop
// the tracked mirror from quietly becoming a different tool: every constant
// below is load-bearing on the numbers in every phase report, and changing one
// changes what "passes the gate" means.
//
// Named mutant (Phase 7 plan): `MASK_TOP_FRACTION = 0.07` -> `0.08` in
// `tools/redesign-diff/compare.mjs` — verified to fail
// `testTrackedCompareToolCarriesTheGateConstantsEveryReportedNumberDependsOn`,
// then restored byte-identical (`shasum -a 256` recorded in the Phase 7
// report).
final class RedesignDiffToolPinTests: XCTestCase {

    // MARK: - Source access

    private enum SourceScanError: Error, CustomStringConvertible {
        case rootNotFound(String)

        var description: String {
            switch self {
            case .rootNotFound(let from): return "could not locate Tithe.xcodeproj walking up from \(from)"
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
        throw SourceScanError.rootNotFound(filePath)
    }

    // MARK: - 1 · the gate constants

    /// Every diff percentage this program has ever reported was produced with
    /// these exact values. They are pinned as literal source substrings rather
    /// than by hashing the whole file, so a comment or a doc edit does not fail
    /// the suite but a change to what the gate MEANS does.
    ///
    ///   * `MASK_TOP_FRACTION = 0.07` — the founder-approved Dynamic Island /
    ///     status-bar band (2026-09-02).
    ///   * `FRAME_PT = { width: 402, height: 874, radius: 40 }` — the
    ///     rounded-frame geometry measured in `lineheight-round-report.md`
    ///     §PART B (radius fitted to the reference profile, not guessed).
    ///   * `limit = node => (PHOTO.has(node) ? 4.5 : 2.5)` — FD-11's thresholds.
    ///   * `BAND_ATTRIBUTION_FLOOR = 1.0` — FD-11's "a widened threshold is
    ///     never read as stop looking" rule.
    func testTrackedCompareToolCarriesTheGateConstantsEveryReportedNumberDependsOn() throws {
        let source = try Self.repositoryFile("tools/redesign-diff/compare.mjs")

        XCTAssertTrue(
            source.contains("const MASK_TOP_FRACTION = 0.07"),
            "the island/status-bar mask band is the founder-approved 0.07 of frame height"
        )
        XCTAssertTrue(
            source.contains("const FRAME_PT = { width: 402, height: 874, radius: 40 }"),
            "the rounded-frame corner mask geometry was measured, not guessed — 402x874pt, 40pt radius"
        )
        XCTAssertTrue(
            source.contains("const limit = node => (PHOTO.has(node) ? 4.5 : 2.5)"),
            "FD-11 thresholds: photo/statement 4.5%, text/utility 2.5%"
        )
        XCTAssertTrue(
            source.contains("const BAND_ATTRIBUTION_FLOOR = 1.0"),
            "band attribution stays mandatory over the OLD 1.0% floor, pass or fail"
        )
        XCTAssertTrue(
            source.contains("threshold: 0.1"),
            "pixelmatch threshold 0.1 — 05-VISUAL-VERIFICATION.md §4"
        )
    }

    // MARK: - 2 · the mirror is complete and says where the original lives

    /// The whole point of the directory: both scripts present, and a README
    /// that names the canonical runtime location and the keep-byte-identical
    /// rule. A mirror with no provenance note is how a fork starts.
    func testTrackedMirrorCarriesBothToolsAndNamesTheCanonicalLocation() throws {
        let capture = try Self.repositoryFile("tools/redesign-diff/capture-references.mjs")
        XCTAssertTrue(
            capture.contains("data-screen-label"),
            "capture-references.mjs captures each [data-screen-label] frame"
        )

        let readme = try Self.repositoryFile("tools/redesign-diff/README.md")
        XCTAssertTrue(
            readme.contains("_claude_code/tools/"),
            "the README names the canonical runtime location in the design drop"
        )
        XCTAssertTrue(
            readme.contains("byte-identical"),
            "the README states the keep-byte-identical rule the two copies are held to"
        )

        let parity = try Self.repositoryFile("tools/redesign-diff/verify-parity.sh")
        XCTAssertTrue(
            parity.contains("exit 2"),
            "verify-parity.sh reports a missing drop as its own outcome, never as a pass"
        )
    }

    // MARK: - 3 · the reference crop measures each reference, it does not assume

    /// Phase 9a Task 0(b). Every reference PNG is 804 x 1750px where the design
    /// frame is 402 x 874pt = 804 x 1748px, so two rows are a capture lip that
    /// has to come off before any percentage means anything.
    ///
    /// THE FACT THIS PIN EXISTS TO HOLD: the lip is NOT always on the same end.
    /// A census of all 99 references (centre column, first and last row of the
    /// frame's own border ink) splits them 71 top-lip / 28 bottom-lip, and all
    /// 99 measure exactly 1748 rows of frame. A fixed top crop — which both the
    /// Phase 9a charter and this tool's own first draft specified — is wrong on
    /// 28 references including nearly every Worthy Habits node, and is worse
    /// there than not cropping at all: it drops two rows of real frame AND
    /// keeps two rows of page ground.
    ///
    /// So the pin is on the MECHANISM, not on a number: the tool must locate
    /// the frame by measuring, must crop both ends, and must fail loudly rather
    /// than diff an unaligned pair.
    func testReferenceCropIsMeasuredPerReferenceAndNeverAssumesTheLipsEnd() throws {
        let source = try Self.repositoryFile("tools/redesign-diff/compare.mjs")

        XCTAssertTrue(
            source.contains("const FRAME_BORDER_INK = [29, 21, 21]"),
            "the frame is located by its own border ink — a page-ground colour test cannot do "
            + "this job, because the ground is rgb(240,238,230) on some sheets and "
            + "rgb(250,248,240) on others and eight references carry both within one row"
        )
        XCTAssertTrue(
            source.contains("function measureFrameRows(img)"),
            "the crop MEASURES where the frame sits in each reference"
        )
        XCTAssertTrue(
            source.contains("function cropRows(img, top, bottom)"),
            "the crop takes rows off BOTH ends — a top-only crop is wrong on 28 of the 99 references"
        )
        XCTAssertTrue(
            source.contains("registerReferenceToScreen(refRaw)"),
            "`one()` crops the reference through the measured path, not a constant"
        )
        XCTAssertTrue(
            source.contains("cannot align"),
            "a reference whose frame cannot be located, or does not measure the expected "
            + "height, is reported as an ERROR — never silently diffed against a shot it is "
            + "not aligned to, which is the failure mode this whole block exists to stop"
        )
        XCTAssertTrue(
            source.contains("const scale = img.width / FRAME_PT.width")
            && source.contains("const frameRows = Math.round(FRAME_PT.height * scale)"),
            "the expected frame height is derived from FRAME_PT and the reference's own scale, "
            + "not hardcoded to 1748"
        )

        // The crop is printed on every row for the same reason the mask is: a
        // silent reference edit is the failure mode the two columns stop.
        XCTAssertTrue(
            source.contains("crop ${r.cropTop}t/${r.cropBottom}b"),
            "every result row prints the crop that was applied to its reference"
        )

        // A crop is a row slice. The moment it becomes a resample, every
        // percentage in every phase report since Phase 1 changes meaning.
        XCTAssertTrue(
            source.contains("img.data.copy(out.data, 0, top * stride, (img.height - bottom) * stride)"),
            "the crop copies rows verbatim — it must never resample, filter or scale a reference"
        )
    }

    // MARK: - 4 · the crop lands on the SCREEN's origin, not the frame's border box

    /// Registration round (2026-09-07). The crop above used to stop at the
    /// frame's BORDER BOX. Measured three ways — the live DOM, the raster's own
    /// row/column profile, and two geometric landmarks — the imported screen
    /// starts ONE CSS px below that edge (`[data-screen-label]` is
    /// `border-box` 402x874 with a 1px border and a 400x872 content box, and
    /// the screen inside it measures `top 1, left 0, 402 x 874`). Cropping to
    /// the border box therefore compared every one of the 99 nodes ~1pt
    /// misregistered in the vertical.
    ///
    /// The two facts this pin holds, because reverting either one silently
    /// re-introduces that error on every screen at once:
    ///
    ///   * the crop starts `borderPx` rows BELOW the first border-ink row, and
    ///   * it keeps `frameRows - 2 * borderPx` rows — the 872pt the reference
    ///     actually carries, the frame's own bottom border stroke excluded.
    ///
    /// And the negative: the HORIZONTAL axis is NOT cropped. The side borders
    /// overpaint the screen's own edge columns instead of displacing them (the
    /// screen is `left: 0` and its full 402pt wide inside a 400-wide content
    /// box), and a column-shift sweep put the minimum at shift 0 on every
    /// unambiguous node — so a column crop would CREATE a horizontal error
    /// where none exists. `cropRows` is the only slicing primitive in the file.
    func testReferenceIsRegisteredOntoTheScreensOwnOriginNotTheFrameBorderBox() throws {
        let source = try Self.repositoryFile("tools/redesign-diff/compare.mjs")

        XCTAssertTrue(
            source.contains("const borderPx = Math.round(scale)"),
            "the 1 CSS px frame border is expressed in device rows at the reference's own scale"
        )
        XCTAssertTrue(
            source.contains("const top = rows.top + borderPx"),
            "the screen starts one CSS px below the frame's border-box top — cropping to "
            + "`rows.top` is the ~1pt program-wide misregistration this round measured and fixed"
        )
        XCTAssertTrue(
            source.contains("const height = frameRows - 2 * borderPx"),
            "the reference carries 872pt of screen, not 874: the frame clips at its border box "
            + "and its bottom border stroke overpaints the last 1pt"
        )
        XCTAssertFalse(
            source.contains("cropCols"),
            "no column is cropped — the side borders overpaint the screen rather than "
            + "displacing it, so a horizontal crop would create an error that does not exist"
        )
    }

    // MARK: - 5 · the shot is sliced at an exact scale, never stretched to fit

    /// The reference is now 1744 rows where the build frame is 874pt = 1748
    /// rows at 2x. Sampling the shot straight to 1744 would stretch 874pt of
    /// build over 872pt of grid — a 2 device-row drift accumulating down the
    /// screen, which is a worse error than the one the crop removes and would
    /// be invisible at the top of every node.
    ///
    /// So the shot is sampled to the frame's FULL height at the exact integer
    /// ratio and only then row-sliced to the reference's height.
    func testShotIsSampledAtTheFramesFullHeightThenSlicedNotStretched() throws {
        let source = try Self.repositoryFile("tools/redesign-diff/compare.mjs")

        XCTAssertTrue(
            source.contains("if (shot.width !== ref.width || shot.height !== frameRows) shot = resampleTo(shot, ref.width, frameRows)"),
            "the shot is sampled to the FRAME's height (1748 rows), never to the cropped "
            + "reference's — sampling to ref.height would rescale the build by 872/874"
        )
        XCTAssertTrue(
            source.contains("if (shot.height !== ref.height) shot = cropRows(shot, 0, shot.height - ref.height)"),
            "and is then row-sliced to the reference's rows, so both sides hold screen points "
            + "0..872 at the same scale from the same origin"
        )
    }

}
