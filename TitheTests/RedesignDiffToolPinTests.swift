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
}
